; TEXTOUT.ASM: text for the map file and the console: characters, numbers and names (C++ names demangled).
	include	LINKER.INC

PFS_STRING	equ	4	; argument: far pointer to the ASCIZ string, e.g. the formatted message at MESSAGE_LINE

PDS_STRING	equ	4	; argument of PRINT_DOS_STRING: offset of the string

CODE_BEGIN
ifndef	IDE
; PRINT_DOS_STRING: print the '$'-terminated string at DS:PDS_STRING. Only GP_FAULT_HANDLER calls it, with 2.
PRINT_DOS_STRING:	push	bp
	mov	bp, sp
	mov	dx, word ptr [bp+PDS_STRING]
	mov	ah, 9
	int	21h
	mov	sp, bp
	pop	bp
	ret	2
endif
; WRITE_OUT_OUTPUT: write the output buffer (OUTPUT_BUFFER up to DI) to the map file (handle at
; [MAP_FILE_HANDLE], unless FFFFh) and, when [CONSOLE_COPY_FLAG] is 1, to the console too; at most
; OUTPUT_BUFFER_SIZE bytes at a time; whatever went past OUTPUT_BUFFER_END is moved back to the start.  DI is left
; at the next free byte, also kept in [OUTPUT_POINTER].
WRITE_OUT_OUTPUT:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	es
	mov	cx, di
	mov	dx, OUTPUT_BUFFER
	sub	cx, dx
	cmp	cx, OUTPUT_BUFFER_SIZE
	jb	@@1
	mov	cx, OUTPUT_BUFFER_SIZE
@@1:	mov	ah, 40h
	mov	bx, word ptr ds:[MAP_FILE_HANDLE]
	cmp	bx, -1
	je	@@2
ifdef	IDE
	call	FILE_WRITE
else
	call	DOS_CALL
endif
@@2:
ifndef	IDE
	cmp	byte ptr ds:[CONSOLE_COPY_FLAG], 1
	jne	@@3
	mov	ah, 40h
	mov	bx, 1
	call	DOS_CALL
endif
@@3:	mov	si, OUTPUT_BUFFER_END
	mov	cx, di
	mov	di, OUTPUT_BUFFER
	sub	cx, si
	jbe	@@4
	push	ds
	pop	es
	cld
	rep	movsb
@@4:	mov	word ptr ds:[OUTPUT_POINTER], di
	pop	es
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
; EMIT_CHAR: AL to the output buffer at DI, flushing when it fills.
EMIT_CHAR:	mov	byte ptr [di], al
	inc	di
	cmp	di, OUTPUT_BUFFER_END
	jae	@@1
	ret
@@1:	call	WRITE_OUT_OUTPUT
	ret
; HEX_DIGITS: the digits PUT_HEX_DIGIT prints.
HEX_DIGITS	db	'0123456789ABCDEF'
; PUT_HEX_DIGIT: the low hex digit of AL to the output buffer.
PUT_HEX_DIGIT:	push	bx
	mov	bx, offset HEX_DIGITS
	and	al, 0Fh
	xlat	byte ptr cs:[bx]
	mov	byte ptr [di], al
	inc	di
	pop	bx
	cmp	di, OUTPUT_BUFFER_END
	jae	@@1
	ret
@@1:	call	WRITE_OUT_OUTPUT
	ret
; BYTE_IN_HEX: AL as two hex digits at DI (no flush).
BYTE_IN_HEX:	push	ax
	push	bx
	mov	bx, offset HEX_DIGITS
	mov	ah, al
	and	al, 0Fh
	xlat	byte ptr cs:[bx]
	xchg	al, ah
	shr	al, 1
	shr	al, 1
	shr	al, 1
	shr	al, 1
	xlat	byte ptr cs:[bx]
	mov	word ptr [di], ax
	inc	di
	inc	di
	pop	bx
	pop	ax
	ret
; PUT_HEX_PAIR: AL as two hex digits to the output buffer.
PUT_HEX_PAIR:	call	BYTE_IN_HEX
	cmp	di, OUTPUT_BUFFER_END
	jae	@@1
	ret
@@1:	call	WRITE_OUT_OUTPUT
	ret
; WRITE_HEXWORD: AX as four hex digits to the output buffer.
WRITE_HEXWORD:	push	ax
	mov	al, ah
	call	PUT_HEX_PAIR
	pop	ax
	call	PUT_HEX_PAIR
	ret
FOUR_HEX_DIGITS:	push	ax
	mov	al, ah
	call	BYTE_IN_HEX
	pop	ax
	call	BYTE_IN_HEX
	ret
; END_LINE: CR LF to the output buffer.
END_LINE:	mov	al, 0Dh
	call	EMIT_CHAR
	mov	al, 0Ah
	jmp	EMIT_CHAR
; PUT_PSTRING: the counted string at ES:SI to the output buffer at DI; its length
; is kept in [LAST_NAME_LENGTH] (for column alignment).
PUT_PSTRING:	push	ax
	push	cx
	mov	cx, 0FFh
; PUT_PSTRING_MASKED: as PUT_PSTRING with CX the mask for the length byte.
PUT_PSTRING_MASKED:	push	es
	push	ds
	pop	es
	pop	ds
	lodsb
	and	cx, ax
	push	cx
	je	@@1
	rep	movsb
@@1:	push	es
	push	ds
	pop	es
	pop	ds
	pop	word ptr ds:[LAST_NAME_LENGTH]
	pop	cx
	pop	ax
	cmp	di, OUTPUT_BUFFER_END
	jae	@@2
	ret
@@2:	call	WRITE_OUT_OUTPUT
	ret
; PRINT_PASCAL_STRING: a name record's counted string (length in the low 6 bits).
PRINT_PASCAL_STRING:	push	ax
	push	cx
	mov	cx, 3Fh
	jmp	PUT_PSTRING_MASKED
; PUT_ZERO_STRING: copy the zero-ended string at SI to the output buffer, flushing it when full.
PUT_ZERO_STRING:	push	ds
	push	es
	mov	es, word ptr TABLES_SEGMENT
	cld
	jmp	@@2
@@1:	stosb
@@2:	lodsb
	cmp	al, 0
	jne	@@1
	pop	es
	pop	ds
	cmp	di, OUTPUT_BUFFER_END
	jae	@@3
	ret
@@3:	push	ds
	mov	ds, word ptr TABLES_SEGMENT
	call	WRITE_OUT_OUTPUT
	pop	ds
	ret
; PUT_INLINE: print the counted string that follows the call, and return after it.
; Most messages are written this way: call PUT_INLINE / db length, 'text'.
PUT_INLINE:	pop	si
	push	cs
	pop	es
	call	PUT_PSTRING
	jmp	si
; UNMANGLE_NAME: copy the name at ES:SI+2 (a counted string) to DEMANGLED_NAME as ASCIZ,
; lower-case it unless names are case sensitive ([CASE_SENSITIVE]), and demangle it with
; UNMANGLE (DGROUP's C code) into the output buffer at DI.
UNMANGLE_NAME:	push	es
	pop	ds
	mov	es, word ptr TABLES_SEGMENT
	inc	si
	inc	si
	push	di
	mov	di, DEMANGLED_NAME
	cld
	lodsb
	and	ax, 3Fh
	stosb
	xchg	ax, cx
	rep	movsb
	mov	al, 0
	stosb
	push	es
	pop	ds
	mov	si, DEMANGLED_NAME
	cmp	byte ptr ds:[CASE_SENSITIVE], 0
	jne	@@3
	inc	si
@@1:	lodsb
	cmp	al, 5Ah
	ja	@@1
	cmp	al, 41h
	jae	@@2
	or	al, al
	jne	@@1
	jmp	@@3
@@2:	add	byte ptr [si-1], 20h
	jmp	@@1
@@3:	pop	di
	mov	si, DEMANGLED_NAME+1
	push	ds
	push	si
	push	ds
	push	di
	mov	ax, 6Eh
	push	ax
	xor	ax, ax
	push	ax
	push	ax
	push	ax
	push	ax
	inc	ax
	push	ax
ifndef	IDE
	mov	ax, _DATA
	mov	ds, ax
endif
	OUTCALL	UNMANGLE
	mov	ds, word ptr TABLES_SEGMENT
	push	ds
	pop	es
	ret
; PUT_SYMBOL_NAME: a symbol's name (SI = its name handle, FFFFh for none), demangled
; when it is a C++ name (starts with '@').
PUT_SYMBOL_NAME:	push	cx
	cmp	si, -1
	je	@@1
	push	si
	and	si, 7
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>
	pop	si
	cmp	byte ptr es:[si+NM_TEXT], 40h
	je	@@2
	push	si
	inc	si
	inc	si
	call	PRINT_PASCAL_STRING
	pop	si
	pop	cx
	ret
@@1:	call	PUT_INLINE
	db	6, '(none)'
	pop	cx
	ret
@@2:	push	ax
	push	bx
	push	dx
	push	si
	push	di
	call	UNMANGLE_NAME
	pop	di
	mov	bx, di
	mov	cx, 6Eh
	cld
	mov	al, 0
	repne	scasb
	dec	di
	sub	bx, di
	neg	bx
	mov	word ptr ds:[LAST_NAME_LENGTH], bx
	pop	si
	pop	dx
	pop	bx
	pop	ax
	pop	cx
	cmp	di, OUTPUT_BUFFER_END
	jae	@@3
	ret
@@3:	push	ds
	mov	ds, word ptr TABLES_SEGMENT
	call	WRITE_OUT_OUTPUT
	pop	ds
	ret
; WRITE_ENTRYS_NAME: as PUT_SYMBOL_NAME, never demangled.
WRITE_ENTRYS_NAME:	push	cx
	cmp	si, -1
	je	@@1
	push	si
	and	si, 7
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>
	pop	si
	push	si
	inc	si
	inc	si
	call	PRINT_PASCAL_STRING
	pop	si
	pop	cx
	ret
@@1:	call	PUT_INLINE
	db	6, '(none)'
	pop	cx
	ret
; PRINT_DECIMAL: SI as a decimal number (no leading zeros) at DI.
PRINT_DECIMAL:	push	ax
	push	bx
	push	cx
	mov	bx, 0Ah
	mov	cx, 5
	mov	ax, 2710h
	cwd
@@1:	cmp	ax, si
	jbe	@@2
	div	bx
	loop	@@1
	mov	al, 30h
	mov	byte ptr [di], al
	inc	di
	jmp	@@3
@@2:	xchg	ax, si
	div	si
	push	dx
	push	si
	add	al, 30h
	push	bx
	push	cx
	mov	byte ptr [di], al
	inc	di
	pop	cx
	pop	bx
	pop	ax
	cwd
	div	bx
	pop	si
	loop	@@2
@@3:	pop	cx
	pop	bx
	pop	ax
	ret
; PUT_DECIMAL_WORD_FLUSH: PRINT_DECIMAL, flushing the output buffer when full (nothing calls this
; entry).
PUT_DECIMAL_WORD_FLUSH:	call	PRINT_DECIMAL
	cmp	di, OUTPUT_BUFFER_END
	jae	@@1
	ret
@@1:	call	WRITE_OUT_OUTPUT
	ret
; WRITE_PATH_NAME: PUT_ZERO_STRING of the name of the input file (INPUT_FILE_NAME).
WRITE_PATH_NAME:	push	ds
	push	bx
	mov	si, INPUT_FILE_NAME
	call	PUT_ZERO_STRING
	pop	bx
	pop	ds
	ret
; BEGIN_CONSOLE_COPY: flush, then copy all further output to the console.
BEGIN_CONSOLE_COPY:	mov	ds, word ptr TABLES_SEGMENT
	mov	di, word ptr ds:[OUTPUT_POINTER]
	call	WRITE_OUT_OUTPUT
	mov	byte ptr ds:[CONSOLE_COPY_FLAG], 1
	ret
; END_CONSOLE: flush, then stop copying output to the console.
END_CONSOLE:	call	WRITE_OUT_OUTPUT
	mov	byte ptr ds:[CONSOLE_COPY_FLAG], 0FFh
	ret
ifdef	IDE
; DISPLAY_MESSAGE: give message AX, with CX bytes of arguments on the stack, to the message window of the IDE, with the module
; that is being read; MESSAGE_KIND says whether it is a warning. It takes the arguments off the stack.
DISPLAY_MESSAGE:	mov	ds, TABLES_SEGMENT
	pop	word ptr ds:[MESSAGE_RETURN]
	add	cx, 2
	mov	word ptr ds:[MESSAGE_ARGUMENT_BYTES], cx
	xor	bx, bx
	mov	cx, bx
	cmp	word ptr ds:[MESSAGE_IN_MODULE], 0FFFFh
	je	@@1
	cmp	word ptr ds:[MESSAGE_IN_MODULE], 2
	mov	word ptr ds:[MESSAGE_IN_MODULE], 0FFFFh
	je	@@2
	mov	si, word ptr ds:[MODULE_NAME]
	mov	di, MODULE_NAME_TEXT
	push	di
	push	ax
	call	TAKE_NAME
	pop	ax
	pop	bx
	mov	cx, ds
@@1:	mov	word ptr ss:LINKMODULE, bx
	mov	word ptr ss:LINKMODULE+2, cx
@@2:	mov	word ptr ss:MESSAGE_FILE, 0
	mov	word ptr ss:MESSAGE_FILE+2, 0
	push	ax
	cmp	word ptr ds:[MESSAGE_KIND], 1
	push	ss
	pop	ds
	je	@@3
	OUTCALL	_REPORT_ERROR
@@4:	mov	ds, TABLES_SEGMENT
	mov	word ptr ds:[MESSAGE_KIND], 0FFFFh
	add	sp, word ptr ds:[MESSAGE_ARGUMENT_BYTES]
	jmp	word ptr ds:[MESSAGE_RETURN]
@@3:	OUTCALL	_REPORT_WARNING
	jmp	short @@4
endif
; TAKE_NAME: the name of name entry SI to DI in TLINK's tables (ES is set here) as an ASCIZ string.
TAKE_NAME:	push	ds
	mov	es, word ptr TABLES_SEGMENT
	push	si
	and	si, 7
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	ds, <si+NAME_POOL_SEGMENTS>
	pop	si
	lodsw
	lodsb
	cmp	byte ptr [si], 40h
	je	@@1
	and	ax, 3Fh
	mov	cx, ax
	rep	movsb
	xor	al, al
	stosb
	jmp	@@2
@@1:	push	si
	sub	si, 3
	push	ds
	pop	es
	call	UNMANGLE_NAME
	pop	si
@@2:	pop	ds
	ret
; TAKE_READABLE_NAME: (%m in a message) append name entry SI at ES:DI, demangled when it starts with @; nothing for
; FFFFh.
TAKE_READABLE_NAME:	push	ax
	push	cx
	cmp	si, -1
	je	@@2
	push	si
	and	si, 7
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>
	pop	si
	cmp	byte ptr es:[si+NM_TEXT], 40h
	je	@@1
	push	si
	inc	si
	inc	si
	xor	ax, ax
	lodsb
	mov	cx, ax
	push	ds
	push	ds
	mov	ax, es
	pop	es
	mov	ds, ax
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	pop	ds
	pop	si
	jmp	@@2
@@1:	push	ax
	push	bx
	push	dx
	push	si
	call	UNMANGLE_NAME
	mov	al, 0
	push	ds
	pop	es
	mov	cx, 40h
	repne	scasb
	dec	di
	pop	si
	pop	dx
	pop	bx
	pop	ax
@@2:	pop	ax
	pop	cx
	ret
WRITE_FAR_STRING:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	lds	si, dword ptr [bp+PFS_STRING]
	mov	es, word ptr TABLES_SEGMENT
; DS is still the string's segment here: OUTPUT_POINTER is read through it, which works only
; because the one caller (REPORT) passes a string in TLINK's tables.
	mov	di, word ptr ds:[OUTPUT_POINTER]
	cld
	jmp	@@2
@@1:	stosb
@@2:	lodsb
	cmp	al, 0
	jne	@@1
	mov	ds, word ptr TABLES_SEGMENT
	cmp	di, OUTPUT_BUFFER_END
	jb	@@3
	call	WRITE_OUT_OUTPUT
@@3:	mov	word ptr ds:[OUTPUT_POINTER], di
	pop	di
	pop	si
	pop	es
	pop	ds
	pop	bp
	ret	4
CODE_END
	end
