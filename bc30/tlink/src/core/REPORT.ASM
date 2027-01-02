; REPORT.ASM: the messages: FATAL, ERROR and WARNING with a message number and arguments.
	include	LINKER.INC

FMT_RETURN_IP	equ	-6	; return offset popped on entry, pushed back for the retf
FMT_RETURN_CS	equ	-4	; return segment popped on entry
FMT_ARG_OFFSET	equ	-2	; BP-relative offset of the next argument, from 0Ah; +4 after %s, +2 after %d/%x; gives the new SP at the end
FMT_DEST	equ	2	; argument: far pointer to the output buffer (MESSAGE_LINE)
FMT_FORMAT	equ	6	; argument: far pointer to the format string (MESSAGE_TEXT's result)
MT_NUMBER	equ	4	; argument: the message number
RPT_SEVERITY	equ	-6	; AX on entry: 4 fatal, 1 error, 0 warning
RPT_RETURN	equ	-8	; the return address popped on entry, pushed back at the end
RPT_TEXT_SEG	equ	-0Ah	; segment of the message text (MESSAGE_TEXT)
RPT_TEXT_OFF	equ	-0Ch	; offset of the message text
RPT_MESSAGE	equ	2	; argument: message number (pushed last by the caller)
RPT_ARG_BYTES	equ	4	; argument: byte count of the arguments that follow
RPT_ARGS	equ	6	; arguments for the message's format, copied to the stack for FORMAT_TEXT

CODE_BEGIN
FORMAT_TEXT:	pop	ax
	pop	dx
	push	bp
	mov	bp, sp
	sub	sp, 6
	push	ds
	mov	word ptr [bp+FMT_RETURN_IP], ax
	mov	word ptr [bp+FMT_RETURN_CS], dx
	mov	word ptr [bp+FMT_ARG_OFFSET], 0Ah
	les	di, dword ptr [bp+FMT_DEST]
	lds	si, dword ptr [bp+FMT_FORMAT]
@@1:	lodsb
	cmp	al, 0
	je	@@9
	cmp	al, 25h
	je	@@2
	stosb
	jmp	@@1
@@2:	lodsb
	cmp	al, 73h
	je	@@3
	cmp	al, 64h
	je	@@6
	cmp	al, 78h
	je	@@7
	cmp	al, 6Dh
	je	@@8
	jmp	@@1
@@3:	push	ds
	push	si
	mov	si, word ptr [bp+FMT_ARG_OFFSET]
	mov	ax, word ptr [bp+si+2]
	mov	ds, ax
	mov	si, word ptr [bp+si]
@@4:	lodsb
	cmp	al, 0
	je	@@5
	stosb
	jmp	@@4
@@5:	pop	si
	pop	ds
	add	word ptr [bp+FMT_ARG_OFFSET], 4
	jmp	@@1
@@6:	push	ds
	push	si
	mov	si, word ptr [bp+FMT_ARG_OFFSET]
	mov	si, word ptr [bp+si]
	push	ds
	push	es
	pop	ds
	call	PRINT_DECIMAL
	pop	ds
	pop	si
	pop	ds
	add	word ptr [bp+FMT_ARG_OFFSET], 2
	jmp	@@1
@@7:	push	ds
	push	si
	mov	si, word ptr [bp+FMT_ARG_OFFSET]
	mov	ax, word ptr [bp+si]
	push	ds
	push	es
	pop	ds
	call	FOUR_HEX_DIGITS
	pop	ds
	pop	si
	pop	ds
	add	word ptr [bp+FMT_ARG_OFFSET], 2
	jmp	@@1
@@8:	push	ds
	push	si
	mov	si, word ptr [bp+FMT_ARG_OFFSET]
	mov	si, word ptr [bp+si]
	push	es
	pop	ds
	call	TAKE_READABLE_NAME
	pop	si
	pop	ds
	add	word ptr [bp+FMT_ARG_OFFSET], 2
	jmp	@@1
@@9:	mov	al, 0
	stosb
	mov	bx, word ptr [bp+FMT_RETURN_IP]
	mov	cx, word ptr [bp+FMT_RETURN_CS]
	mov	ax, word ptr [bp+FMT_ARG_OFFSET]
	add	ax, bp
	pop	ds
	mov	sp, bp
	pop	bp
	mov	sp, ax
	push	cx
	push	bx
	retf
; MESSAGE_TEXT: the far address (DX:AX) of message number [bp+MT_NUMBER] in MESSAGE_TABLE.
MESSAGE_TEXT:	push	bp
	mov	bp, sp
	push	es
	push	bx
ifdef	IDE
	mov	ax, seg MESSAGE_TABLE
	push	ax
	mov	ax, offset MESSAGE_TABLE
	push	ax
	OUTCALL	OVR_ENSURE_IMAGE_LOADED
	mov	ds, TABLES_SEGMENT
else
	mov	dx, seg MESSAGE_TABLE
	mov	ax, offset MESSAGE_TABLE
endif
	mov	es, dx
	mov	bx, word ptr [bp+MT_NUMBER]
	shl	bx, 1
	add	bx, ax
	mov	ax, word ptr es:[bx]
	pop	bx
	pop	es
	pop	bp
	ret	2
; FATAL, ERROR, WARNING: report message number [sp+2] as "Fatal:", "Error:" or "Warning:", formatted with
; the arguments after [sp+4] (their byte count), which the call removes; " in module ..." is added when
; MESSAGE_IN_MODULE is 1. An error sets the exit code to 1, and a fatal error ends the link (END_FAILED).
ifndef	IDE
; FATAL_BREAK: the message of Ctrl-Break: printed as a fatal one, and END_FAILED gets 100h.
FATAL_BREAK:	mov	ax, 2
	jmp	REPORT
endif
; FATAL: report the message and end the link.
FATAL:	mov	ax, 4
	jmp	REPORT
; ERROR: report the message and go on; the exit code becomes 1.
ERROR:	mov	ax, 1
	jmp	REPORT
; WARNING: report the message as a warning.
WARNING:	mov	ax, 0
	jmp	REPORT
; REPORT: the common part of FATAL, ERROR and WARNING (AX: 4, 1 or 0, and 2 for FATAL_BREAK).
REPORT:	pop	dx
	push	bp
	mov	bp, sp
	sub	sp, 0Ch
	push	ds
	push	bx
	push	si
	push	di
	mov	word ptr [bp+RPT_SEVERITY], ax
	mov	word ptr [bp+RPT_RETURN], dx
	call	BEGIN_CONSOLE_COPY
ifdef	IDE
	mov	word ptr ds:[MESSAGE_KIND], 0
endif
	cmp	word ptr [bp+RPT_SEVERITY], 1
	jne	@@1
	mov	byte ptr ds:[EXIT_CODE], 1
	call	PUT_INLINE
	db	7, 'Error: '
	jmp	@@3
@@1:	cmp	word ptr [bp+RPT_SEVERITY], 0
	jne	@@2
ifdef	IDE
	mov	word ptr ds:[MESSAGE_KIND], 1
endif
	call	PUT_INLINE
	db	9, 'Warning: '
	jmp	@@3
@@2:	call	PUT_INLINE
	db	7, 'Fatal: '
@@3:	mov	word ptr ds:[OUTPUT_POINTER], di
	mov	ax, word ptr [bp+RPT_MESSAGE]
	push	ax
	call	MESSAGE_TEXT
	mov	word ptr [bp+RPT_TEXT_OFF], ax
	mov	word ptr [bp+RPT_TEXT_SEG], dx
	sub	sp, word ptr [bp+RPT_ARG_BYTES]
	lea	si, [bp+RPT_ARGS]
	mov	di, sp
	mov	ax, ss
	mov	ds, ax
	mov	es, ax
	mov	cx, word ptr [bp+RPT_ARG_BYTES]
	rep	movsb
	mov	ds, word ptr TABLES_SEGMENT
	push	word ptr [bp+RPT_TEXT_SEG]
	push	word ptr [bp+RPT_TEXT_OFF]
	push	ds
	mov	ax, MESSAGE_LINE
	push	ax
	push	cs
	call	FORMAT_TEXT
	push	ds
	mov	ax, MESSAGE_LINE
	push	ax
	call	WRITE_FAR_STRING
	mov	di, word ptr ds:[OUTPUT_POINTER]
	cmp	word ptr ds:[MESSAGE_IN_MODULE], -1
	je	@@8
	cmp	word ptr ds:[MESSAGE_IN_MODULE], 3
	je	@@5
	cmp	word ptr ds:[MODULE_LIBRARY_PAGE], 0
	je	@@4
	call	PUT_INLINE
	db	11h, ' in library file '
	call	WRITE_PATH_NAME
@@4:	cmp	word ptr ds:[MODULE_NAME], -1
	je	@@5
	call	PUT_INLINE
	db	0Bh, ' in module '
	call	WRITE_NAME_OF_MODULE
	mov	word ptr ds:[OUTPUT_POINTER], di
	jmp	@@6
@@5:	call	PUT_INLINE
	db	4, ' in '
	call	WRITE_PATH_NAME
	jmp	@@7
@@6:	cmp	word ptr ds:[MESSAGE_IN_MODULE], 2
	jne	@@8
@@7:	call	PUT_INLINE
	db	1Bh, ' near module file offset 0x'
	call	WRITE_MODULE_OFFSET
@@8:	mov	word ptr ds:[OUTPUT_POINTER], di
	call	CLOSE_LINE
ifdef	IDE
	sub	sp, word ptr [bp+4]
	lea	si, [bp+6]
	mov	di, sp
	mov	ax, ss
	mov	ds, ax
	mov	es, ax
	mov	cx, word ptr [bp+4]
	rep	movsb
	mov	ds, TABLES_SEGMENT
	mov	ax, word ptr [bp+2]
	mov	cx, word ptr [bp+4]
	call	DISPLAY_MESSAGE
endif
	mov	word ptr ds:[MESSAGE_IN_MODULE], 0FFFFh
ifndef	IDE
	cmp	word ptr [bp+RPT_SEVERITY], 2
	jne	@@9
	PUSH_CONSTANT	<100h>
	call	END_FAILED
	add	sp, 2
	jmp	@@10
endif
@@9:	cmp	word ptr [bp+RPT_SEVERITY], 4
	jne	@@10
	PUSH_CONSTANT	<2>
	call	END_FAILED
	add	sp, 2
@@10:	pop	di
	pop	si
	pop	bx
	pop	ds
	mov	dx, word ptr [bp+RPT_RETURN]
	mov	ax, word ptr [bp+RPT_ARG_BYTES]
	add	ax, 6
	add	ax, bp
	mov	sp, bp
	pop	bp
	mov	sp, ax
	push	dx
	ret
CODE_END
	end
