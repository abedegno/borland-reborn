; /* target: ovr323 */ /* place: CODE0 ovr323:B5F6 */ /* bcx place: CODE0 ovr323:B469 */ /* opts: /ml /m2 /dIDE */ (for BC.EXE: bc20/bc/tools/ideasm.py, for BCX.OVY: bc20/bcx/tools/ovycheck.py)
; REPORT.ASM: the messages: FATAL, ERROR and WARNING with a message number and arguments.
	include	LINKER.INC
	extrn	MESSAGE_TABLE:word	; TLDATA.ASM. match: "global" instead would put the relocation of its segment behind the next one

CODE_BEGIN
; FORMAT_TEXT: a small printf: format string and arguments into a buffer.
; FORMAT_TEXT frame: pops its far return address into AX:DX before push bp / mov bp,sp / sub sp,6, so the arguments start at [bp+2]; called as far (push cs / call) from REPORT @0BF15-@0BF20; frees its variable arguments itself (mov sp,ax at @0BE6F).
FMT_RETURN_IP	equ	-6	; return offset popped on entry (@0BDE9), pushed back for the retf (@0BE60)
FMT_RETURN_CS	equ	-4	; return segment popped on entry (@0BDEC, @0BE63)
FMT_ARG_OFFSET	equ	-2	; BP-relative offset of the next argument, from 0Ah; +4 after %s, +2 after %d/%x (@0BDEF, @0BE2B); gives the new SP at the end (@0BE66)
FMT_DEST	equ	2	; argument: far pointer to the output buffer (76C0h, @0BDF4)
FMT_FORMAT	equ	6	; argument: far pointer to the format string (MESSAGE_TEXT's result, @0BDF7)
ifdef	IDE
FORMAT_TEXT:	pop	ax	;+B5F6
	pop	dx	;+B5F7
	push	bp	;+B5F8
	mov	bp, sp	;+B5F9
else
FORMAT_TEXT:	pop	ax	;@0BDE0
	pop	dx	;@0BDE1
	push	bp	;@0BDE2
	mov	bp, sp	;@0BDE3
endif
	sub	sp, 6	;@0BDE5
	push	ds	;@0BDE8
	mov	word ptr [bp+FMT_RETURN_IP], ax	;@0BDE9
	mov	word ptr [bp+FMT_RETURN_CS], dx	;@0BDEC
	mov	word ptr [bp+FMT_ARG_OFFSET], 0Ah	;@0BDEF
	les	di, dword ptr [bp+FMT_DEST]	;@0BDF4
	lds	si, dword ptr [bp+FMT_FORMAT]	;@0BDF7
@@1:	lodsb	;@0BDFA
	cmp	al, 0	;@0BDFB
	je	@@8	;@0BDFD
	cmp	al, 25h	;@0BDFF
	je	@@2	;@0BE01
	stosb	;@0BE03
	jmp	@@1	;@0BE04
@@2:	lodsb	;@0BE06
	cmp	al, 73h	;@0BE07
	je	@@3	;@0BE09
	cmp	al, 64h	;@0BE0B
	je	@@6	;@0BE0D
	cmp	al, 78h	;@0BE0F
	je	@@7	;@0BE11
	jmp	@@1	;@0BE13
@@3:	push	ds	;@0BE15
	push	si	;@0BE16
	mov	si, word ptr [bp+FMT_ARG_OFFSET]	;@0BE17
	mov	ax, word ptr [bp+si+2]	;@0BE1A
	mov	ds, ax	;@0BE1D
	mov	si, word ptr [bp+si]	;@0BE1F
@@4:	lodsb	;@0BE21
	cmp	al, 0	;@0BE22
	je	@@5	;@0BE24
	stosb	;@0BE26
	jmp	@@4	;@0BE27
@@5:	pop	si	;@0BE29
	pop	ds	;@0BE2A
	add	word ptr [bp+FMT_ARG_OFFSET], 4	;@0BE2B
	jmp	@@1	;@0BE2F
@@6:	push	ds	;@0BE31
	push	si	;@0BE32
	mov	si, word ptr [bp+FMT_ARG_OFFSET]	;@0BE33
	mov	si, word ptr [bp+si]	;@0BE36
	push	ds	;@0BE38
	push	es	;@0BE39
	pop	ds	;@0BE3A
	call	PRINT_DECIMAL	;@0BE3B
	pop	ds	;@0BE3E
	pop	si	;@0BE3F
	pop	ds	;@0BE40
	add	word ptr [bp+FMT_ARG_OFFSET], 2	;@0BE41
	jmp	@@1	;@0BE45
@@7:	push	ds	;@0BE47
	push	si	;@0BE48
	mov	si, word ptr [bp+FMT_ARG_OFFSET]	;@0BE49
	mov	ax, word ptr [bp+si]	;@0BE4C
	push	ds	;@0BE4E
	push	es	;@0BE4F
	pop	ds	;@0BE50
	call	FOUR_HEX_DIGITS	;@0BE51
	pop	ds	;@0BE54
	pop	si	;@0BE55
	pop	ds	;@0BE56
	add	word ptr [bp+FMT_ARG_OFFSET], 2	;@0BE57
	jmp	@@1	;@0BE5B
@@8:	mov	al, 0	;@0BE5D
	stosb	;@0BE5F
	mov	bx, word ptr [bp+FMT_RETURN_IP]	;@0BE60
	mov	cx, word ptr [bp+FMT_RETURN_CS]	;@0BE63
	mov	ax, word ptr [bp+FMT_ARG_OFFSET]	;@0BE66
	add	ax, bp	;@0BE69
	pop	ds	;@0BE6B
	mov	sp, bp	;@0BE6C
	pop	bp	;@0BE6E
	mov	sp, ax	;@0BE6F
	push	cx	;@0BE71
	push	bx	;@0BE72
	retf	;@0BE73
; MESSAGE_TEXT frame: push bp / mov bp,sp, no locals; ret 2. REPORT pushes the number (@0BEF0-@0BEF4).
MT_NUMBER	equ	4	; argument: the message number (@0BE81)
; MESSAGE_TEXT: the far address (DX:AX) of message number [bp+MT_NUMBER] in TLDATA's table.
MESSAGE_TEXT:	push	bp	;@0BE74
	mov	bp, sp	;@0BE75
	push	es	;@0BE77
	push	bx	;@0BE78
ifndef	IDE
ifdef	TLINKX
	mov	dx, 0E7h	; TLDATA's selector	;=0BB89
else
	mov	dx, seg MESSAGE_TABLE	;@0BE79
endif
endif
ifdef	IDE
	mov	ax, seg MESSAGE_TABLE	;+B68F
else
	mov	ax, offset MESSAGE_TABLE	;@0BE7C
endif
ifdef	IDE
	push	ax	;+B692
	mov	ax, offset MESSAGE_TABLE	;+B693
	push	ax	;+B696
	OUTCALL	OVR_ENSURE_IMAGE_LOADED	;+B697
	mov	ds, TABLES_SEGMENT	;+B6AD
endif
	mov	es, dx	;@0BE7F
	mov	bx, word ptr [bp+MT_NUMBER]	;@0BE81
	shl	bx, 1	;@0BE84
	add	bx, ax	;@0BE86
	mov	ax, word ptr es:[bx]	;@0BE88
	pop	bx	;@0BE8B
	pop	es	;@0BE8C
	pop	bp	;@0BE8D
	ret	2	;@0BE8E
; FATAL, ERROR, WARNING: report message number [sp+2] as "Fatal:", "Error:" or "Warning:", formatted with
; the arguments after [sp+4] (their byte count), which the call removes; " in module ..." is added when
; MESSAGE_IN_MODULE is 1. An error sets the exit code to 1, and a fatal error ends the link (END_FAILED).
FATAL:	mov	ax, 4	;@0BE91
	jmp	short REPORT	;@0BE94
; ERROR: report the message as an error.
ERROR:	mov	ax, 1	;@0BE96
	jmp	short REPORT	;@0BE99
; WARNING: report the message as a warning.
WARNING:	mov	ax, 0	;@0BE9B
	jmp	short REPORT	;@0BE9E
; REPORT frame: pops its near return address into DX before push bp / mov bp,sp / sub sp,0Ch, so [bp+2] is the first argument; frees the caller's arguments itself (@0BF67-@0BF74); [bp-2], [bp-4] unused.
RPT_SEVERITY	equ	-6	; AX on entry: 4 fatal, 1 error, 0 warning (@0BEAB, @0BEB4, @0BF5A)
RPT_RETURN	equ	-8	; the return address popped on entry (@0BEAE), pushed back at the end (@0BF67)
RPT_TEXT_SEG	equ	-0Ah	; segment of the message text (MESSAGE_TEXT, @0BEFA)
RPT_TEXT_OFF	equ	-0Ch	; offset of the message text (@0BEF7)
RPT_MESSAGE	equ	2	; argument: message number (pushed last by the caller, e.g. @008D7-@008DE) (@0BEF0)
RPT_ARG_BYTES	equ	4	; argument: byte count of the arguments that follow (@0BEFD, @0BF0B, @0BF6A)
RPT_ARGS	equ	6	; arguments for the message's format, copied to the stack for FORMAT_TEXT (@0BF00)
; REPORT: the common part of FATAL, ERROR and WARNING (AX: 4, 1 or 0).
REPORT:	pop	dx	;@0BEA0
	push	bp	;@0BEA1
	mov	bp, sp	;@0BEA2
	sub	sp, 0Ch	;@0BEA4
	push	ds	;@0BEA7
	push	bx	;@0BEA8
	push	si	;@0BEA9
	push	di	;@0BEAA
	mov	word ptr [bp+RPT_SEVERITY], ax	;@0BEAB
	mov	word ptr [bp+RPT_RETURN], dx	;@0BEAE
	call	BEGIN_CONSOLE_COPY	;@0BEB1
ifdef	IDE
	mov	word ptr ds:[MESSAGE_KIND], 0	;+B6E7
endif
	cmp	word ptr [bp+RPT_SEVERITY], 1	;@0BEB4
	jne	@@1	;@0BEB8
	mov	byte ptr ds:[EXIT_CODE], 1	;@0BEBA
	call	PUT_INLINE	;@0BEBF
	db	7, 'Error: '	;@0BEC2
	jmp	short @@3	;@0BECA
@@1:	cmp	word ptr [bp+RPT_SEVERITY], 0	;@0BECC
	jne	@@2	;@0BED0
ifdef	IDE
	mov	word ptr ds:[MESSAGE_KIND], 1	;+B70B
endif
	call	PUT_INLINE	;@0BED2
	db	9, 'Warning: '	;@0BED5
	jmp	short @@3	;@0BEDF
@@2:	call	PUT_INLINE	;@0BEE1
	db	7, 'Fatal: '	;@0BEE4
@@3:	mov	word ptr ds:[OUTPUT_POINTER], di	;@0BEEC
	mov	ax, word ptr [bp+RPT_MESSAGE]	;@0BEF0
	push	ax	;@0BEF3
	call	MESSAGE_TEXT	;@0BEF4
	mov	word ptr [bp+RPT_TEXT_OFF], ax	;@0BEF7
	mov	word ptr [bp+RPT_TEXT_SEG], dx	;@0BEFA
	sub	sp, word ptr [bp+RPT_ARG_BYTES]	;@0BEFD
	lea	si, [bp+RPT_ARGS]	;@0BF00
	mov	di, sp	;@0BF03
	mov	ax, ss	;@0BF05
	mov	ds, ax	;@0BF07
	mov	es, ax	;@0BF09
	mov	cx, word ptr [bp+RPT_ARG_BYTES]	;@0BF0B
	rep movsb	;@0BF0E
	mov	ds, word ptr TABLES_SEGMENT	;@0BF10
	push	word ptr [bp+RPT_TEXT_SEG]	;@0BF15
	push	word ptr [bp+RPT_TEXT_OFF]	;@0BF18
	push	ds	;@0BF1B
	mov	ax, MESSAGE_LINE	;@0BF1C
	push	ax	;@0BF1F
	push	cs	;@0BF20
	call	FORMAT_TEXT	;@0BF21
	push	ds	;@0BF24
	mov	ax, MESSAGE_LINE	;@0BF25
	push	ax	;@0BF28
	call	WRITE_FAR_STRING	;@0BF29
	cmp	word ptr ds:[MESSAGE_IN_MODULE], 1	;@0BF2C
	jne	@@4	;@0BF31
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@0BF33
	call	PUT_INLINE	;@0BF37
	db	0Bh, ' in module '	;@0BF3A
	call	WRITE_NAME_OF_MODULE	;@0BF46
	mov	word ptr ds:[OUTPUT_POINTER], di	;@0BF49
@@4:	mov	di, word ptr ds:[OUTPUT_POINTER]	;@0BF4D
	call	CLOSE_LINE	;@0BF51
ifdef	IDE
	sub	sp, word ptr [bp+4]	;+B793
	lea	si, [bp+6]	;+B796
	mov	di, sp	;+B799
	mov	ax, ss	;+B79B
	mov	ds, ax	;+B79D
	mov	es, ax	;+B79F
	mov	cx, word ptr [bp+4]	;+B7A1
	rep	movsb	;+B7A4
	mov	ds, TABLES_SEGMENT	;+B7A6
	mov	ax, word ptr [bp+2]	;+B7AB
	mov	cx, word ptr [bp+4]	;+B7AE
	call	DISPLAY_MESSAGE	;+B7B1
endif
	mov	word ptr ds:[MESSAGE_IN_MODULE], 0FFFFh	;@0BF54
	cmp	word ptr [bp+RPT_SEVERITY], 4	;@0BF5A
	jne	@@5	;@0BF5E
	call	END_FAILED	;@0BF60
@@5:	pop	di	;@0BF63
	pop	si	;@0BF64
	pop	bx	;@0BF65
	pop	ds	;@0BF66
	mov	dx, word ptr [bp+RPT_RETURN]	;@0BF67
	mov	ax, word ptr [bp+RPT_ARG_BYTES]	;@0BF6A
	add	ax, 6	;@0BF6D
	add	ax, bp	;@0BF70
	mov	sp, bp	;@0BF72
	pop	bp	;@0BF74
	mov	sp, ax	;@0BF75
	push	dx	;@0BF77
	ret	;@0BF78
CODE_END
	end
