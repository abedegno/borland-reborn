; MACROS.ASM: macros and the text of a line: the bodies of REPT, IRP and IRPC (EXPAND_), the
; arguments of a macro call (MACRO_CALL_ARGS, MACRO_ARGUMENT, %expression in PERCENT_ARGUMENT) and
; their place in a body line (SUBSTITUTE_LINE); reading the next line and joining continued ones
; (READ_SOURCE_LINE, CONTINUE_LINE); text arguments and file names (TEXT_ARGUMENT, FILE_NAME_TEXT).
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
; what this module gives the others
	public	TOKENS_RESET, MAKE_NUMBERED_NAME, REST_OF_LINE, COMMENT_DELIMITER, TEXT_ARGUMENT
	public	FILE_NAME_TEXT, TOKEN_POSITION, NEXT_TOKEN_RAW_BACKSLASH, NEXT_TOKEN_RAW, NEXT_TOKEN_DOTTED
	public	NEXT_TOKEN_REAL, DECORATE_PUBLIC_NAME, RESTART_LINE, EXPAND_MACRO_CALL, EXPAND_PCT_LINE
	public	EXPAND_REPT, PARSE_IRP, PARSE_IRPC, EXPAND_IRP, EXPAND_IRPC, SET_SOURCE_LINE
	public	READ_SOURCE_LINE, SKIP_REST_OF_LINE, CONTINUE_LINE
; routines of the other modules
	extrn	FIND_OR_ADD_SYMBOL:near, NEW_OPERAND:near, NEXT_TOKEN:near, OPERAND_VALUE:near
	extrn	PARSE_OPERAND:near, SYMBOL_DATA:near
	extrn	ADDRESS_HANDLE:far, ALLOC_HANDLE:far, FAR_READ_CURRENT_LINE:far, FAR_READ_SOURCE_LINE:far
	extrn	FREE_HANDLE:far, HANDLE_ADDRESS:far, LIST_TEXT:far, PUSH_SOURCE:far, QUEUE_TEXT_LINE:far
	extrn	SMALL_ADDRESS_HANDLE:far, SMALL_HANDLE_ADDRESS:far, START_QUEUED_TEXT:far
; the variables and tables of DATA.ASM this module uses
	extrn	CHAR_CLASSES:abs, CURRENT_MACRO_BLOCK:abs, LEXER_FLAGS:abs, LINE_BUFFER:abs
	extrn	LINE_FULLY_TOKENIZED:abs, LINE_SCAN_POS:abs, LINE_STATUS_FLAGS:abs, LOCAL_NAME_COUNTER:abs
	extrn	LOCAL_PREFIX:abs, MACRO_ARGS_LENGTH:abs, MODEL_AND_LANGUAGE:abs, MODE_FLAGS:abs
	extrn	NAME_BUFFER:abs, OPTION_FLAGS:abs, PASS_FLAGS:abs, POWERS_OF_16:abs, POWERS_OF_2:abs
	extrn	POWERS_OF_8:abs, POWERS_OF_TEN:abs, RADIX_AND_STACK_FLAGS:abs, SUBST_FIND_ROUTINE:abs
	extrn	SUBST_TEXT_ROUTINE:abs, TEXT_BUFFER:abs, TOKENS_END:abs
SEG1	segment word public 'CODE'
	assume	cs:SEG1
; TOKENS_RESET: no tokens, the line not yet tokenized.
TOKENS_RESET:	xor	ax, ax
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al
	mov	word ptr ds:[TOKENS_END], ax
	ret

; MAKE_NUMBERED_NAME: the name "@" and the number AX in decimal (no leading zeros) built at
; NAME_BUFFER and looked up with FIND_OR_ADD_SYMBOL (DX the symbol's handle, ES:BP its
; address, made when new; AX its token, SYM_TOKEN): the names of the anonymous @@ labels
; (ANON_LABEL_COUNTER).
MAKE_NUMBERED_NAME:	mov	di, NAME_BUFFER
	push	ss
	pop	es
	mov	cx, ax
	mov	al, '@'
	stosb
	mov	dx, 2710h
	mov	ah, '0'
	call	@@1
	mov	dx, 3E8h
	call	@@1
	mov	dx, 64h
	call	@@1
	mov	dx, 0Ah
	call	@@1
	mov	dx, 1
	mov	ah, 0FFh
	call	@@1
	mov	cx, di
	mov	bx, NAME_BUFFER
	sub	cx, bx
	jmp	FIND_OR_ADD_SYMBOL
@@1:	mov	al, '0'-1
@@2:	inc	al
	sub	cx, dx
	jae	@@2
	add	cx, dx
	cmp	al, ah
	je	@@3
	stosb
	mov	ah, 0FFh
@@3:	ret

; REST_OF_LINE: the rest of the line as text (blanks before and after left off): BX its start,
; CX its length.
REST_OF_LINE:	push	si
	mov	bx, CHAR_CLASSES
	mov	si, word ptr ds:[LINE_SCAN_POS]
@@1:	mov	al, byte ptr [si]
	xlat
	test	al, 2
	je	@@2
	inc	si
	jmp	@@1
@@2:	test	al, 1
	jne	@@5
	mov	dx, si
@@3:	test	al, 1
	jne	@@6
	mov	cx, si
@@4:	inc	si
	mov	al, byte ptr [si]
	xlat
	test	al, 2
	jne	@@4
	jmp	@@3
@@5:	mov	word ptr ds:[LINE_SCAN_POS], si
	mov	cx, 0
	pop	si
	ret
@@6:	inc	cx
	mov	word ptr ds:[LINE_SCAN_POS], si
	pop	si
	mov	bx, dx
	sub	cx, bx
	xor	al, al
	ret

; COMMENT_DELIMITER: the rest of the line after the blanks, semicolons included: BX its start (on
; COMMENT's first line, the delimiter), CX its length; LINE_SCAN_POS moved to the line's end.
; Called again for each following line while the delimiter is looked for.
COMMENT_DELIMITER:	push	si
	mov	bx, CHAR_CLASSES
	mov	si, word ptr ds:[LINE_SCAN_POS]
@@1:	mov	al, byte ptr [si]
	xlat
	test	al, 2
	je	@@2
	inc	si
	jmp	@@1
@@2:	mov	dx, si
@@3:	test	al, 1
	jne	@@5
@@4:	inc	si
	mov	al, byte ptr [si]
	xlat
	jmp	@@3
@@5:	cmp	byte ptr [si], ';'
	je	@@4
	mov	word ptr ds:[LINE_SCAN_POS], si
	mov	cx, si
	pop	si
	mov	bx, dx
	sub	cx, bx
	ret

; TEXT_ARGUMENT: a text argument after the blanks, zero flag set with BX its start and CX its
; length: <text> (to the next >, a ";" or the line's end; LINE_SCAN_POS moved on past it), a text
; macro's name (its text copied to TEXT_BUFFER; CX 0 when the macro is undefined), or %expr
; (PERCENT_ARGUMENT's text at TEXT_BUFFER); a "\" before it joins the next line (CONTINUE_LINE).
; Anything else: zero flag clear (an undefined name is marked UNDEF_FLAGS 2).
TEXT_ARGUMENT:	push	si
@@1:	mov	bx, CHAR_CLASSES
	mov	si, word ptr ds:[LINE_SCAN_POS]
@@2:	lodsb
	xlat
	test	al, 2
	jne	@@2
	dec	si
	and	al, al
	je	@@4
	mov	dx, si
	cmp	byte ptr [si], '<'
	jne	@@7
	inc	dx
@@3:	inc	si
	mov	al, byte ptr [si]
	cmp	al, '>'
	je	@@5
	xlat
	test	al, 1
	je	@@3
	mov	cx, si
	mov	word ptr ds:[LINE_SCAN_POS], si
	jmp	short @@6
@@4:	push	es
	push	bp
	call	CONTINUE_LINE
	pop	bp
	pop	es
	jmp	@@1
@@5:	mov	cx, si
	inc	si
	mov	word ptr ds:[LINE_SCAN_POS], si
@@6:	pop	si
	mov	bx, dx
	sub	cx, bx
	xor	al, al
	ret
@@7:	pop	si
	push	word ptr ds:[LINE_SCAN_POS]
	call	NEXT_TOKEN_RAW
	pop	cx
	push	es
	push	bp
	jne	@@8
	and	ah, ah
	je	@@8
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	mov	al, byte ptr es:[bp+SYM_KIND]
	and	al, KIND_MASK
	jne	@@12
	or	byte ptr es:[bp+UNDEF_FLAGS], 2
@@8:	pop	bp
	pop	es
	mov	word ptr ds:[LINE_SCAN_POS], cx
	mov	word ptr ds:[TOKENS_END], si
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0
	push	si
	mov	si, cx
	mov	bx, CHAR_CLASSES
@@9:	mov	al, byte ptr [si]
	xlat
	test	al, 2
	je	@@10
	inc	si
	jmp	@@9
@@10:	cmp	byte ptr [si], '%'
	jne	@@11
	inc	si
	mov	word ptr ds:[LINE_SCAN_POS], si
	pop	si
	mov	di, TEXT_BUFFER
	push	di
	call	PERCENT_ARGUMENT
	pop	bx
	mov	cx, di
	sub	cx, bx
	xor	al, al
	mov	word ptr ds:[TOKENS_END], si
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al
	ret
@@11:	pop	si
	ret
@@12:	cmp	al, 1
	jne	@@8
	add	si, 2
	call	SYMBOL_DATA
	call	far ptr HANDLE_ADDRESS
	xor	cx, cx
	test	byte ptr es:[bp+DATA_FLAGS], 1
	je	@@13
	mov	ax, word ptr es:[bp+TEXT_HANDLE]
	mov	cx, word ptr es:[bp+TEXT_LENGTH]
	call	far ptr SMALL_HANDLE_ADDRESS
	push	ds
	push	si
	push	es
	push	ds
	pop	es
	pop	ds
	mov	si, di
	mov	di, TEXT_BUFFER
	mov	bx, di
	push	cx
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	pop	cx
	pop	si
	pop	ds
	xor	al, al
@@13:	pop	bp
	pop	es
	ret

; FILE_NAME_TEXT: a file name in the line: after the blanks, the characters up to a blank, a
; comma, a ";" or the line's end (BX its start, CX its length, LINE_SCAN_POS moved past it); zero
; flag clear (AL FFh) when there are none.
FILE_NAME_TEXT:	push	si
	mov	bx, CHAR_CLASSES
	mov	si, word ptr ds:[LINE_SCAN_POS]
@@1:	mov	al, byte ptr [si]
	xlat
	test	al, 2
	je	@@2
	inc	si
	jmp	@@1
@@2:	mov	dx, si
@@3:	mov	al, byte ptr [si]
	cmp	al, ','
	je	@@4
	xlat
	test	al, 3
	jne	@@4
	inc	si
	jmp	@@3
@@4:	mov	cx, si
	mov	word ptr ds:[LINE_SCAN_POS], si
	pop	si
	mov	bx, dx
	sub	cx, bx
	je	@@5
	xor	al, al
	ret
@@5:	xor	al, al
	dec	al
	ret

; TOKEN_POSITION: CX = where the lexer is in the line ([LINE_SCAN_POS]).
TOKEN_POSITION:	mov	cx, word ptr ds:[LINE_SCAN_POS]
	ret

; NEXT_TOKEN_RAW_BACKSLASH: NEXT_TOKEN_RAW, into which it falls, with LEXF_BACKSLASH too (a
; backslash is a token).
NEXT_TOKEN_RAW_BACKSLASH:	or	byte ptr ds:[LEXER_FLAGS], LEXF_BACKSLASH

; NEXT_TOKEN_RAW: NEXT_TOKEN with LEXF_RAW set in LEXER_FLAGS for the one token (text macros are not
; expanded); it falls into NEXT_TOKEN_DOTTED, so LEXF_DOTTED_NAME is set as well. The flags are
; cleared after the token. NEXT_TOKEN_REAL, below, is the same with LEXF_REAL alone (a number may be
; a real one).
NEXT_TOKEN_RAW:	or	byte ptr ds:[LEXER_FLAGS], LEXF_RAW
NEXT_TOKEN_DOTTED	label	near	; NEXT_TOKEN with LEXF_DOTTED_NAME only (PARSE_LANG_MODIFIERS's routine DI)
	or	byte ptr ds:[LEXER_FLAGS], LEXF_DOTTED_NAME
	call	NEXT_TOKEN
	mov	byte ptr ds:[LEXER_FLAGS], 0
	ret
NEXT_TOKEN_REAL:	mov	byte ptr ds:[LEXER_FLAGS], LEXF_REAL
	call	NEXT_TOKEN
	mov	byte ptr ds:[LEXER_FLAGS], 0
	ret

; DECORATE_PUBLIC_NAME: the public name of the symbol DX made again from its text in the line at CX,
; into a new handle (SYM_NAME_HANDLE). Not in the listing-only and replay passes (PASSF_LISTONLY,
; PASSF_REPLAY), and only with OPTF_CASE_GLOBALS (/mx) or MODELF_UNDERSCORE; skipped for a name that
; begins with a digit (KIND_DIGIT_NAME) and when SYM_NAME_HANDLE no longer holds SYM_NAME (so it is
; done once). With MODELF_UNDERSCORE an underscore is put before the name (SYMN_UNDERSCORE in
; SYM_DEBUG_TYPE says so). The text is kept as written when one of OPTF_CASE_GLOBALS and
; OPTF_CASE_ALL is set, or both with MODELF_UNDERSCORE set or MODELF_LANGUAGE_GIVEN clear; otherwise
; it is put in upper case. AX and SI are kept.
DECORATE_PUBLIC_NAME:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_GLOBALS
	jne	@@2
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_UNDERSCORE
	jne	@@2
@@1:	ret
@@2:	and	dh, dh
	je	@@1
	push	ax
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	cmp	byte ptr es:[bp+SYM_KIND], KIND_DIGIT_NAME
	je	@@1
	push	ax
	push	si
	mov	si, cx
	mov	bx, CHAR_CLASSES
@@3:	lodsb
	xlat
	test	al, 2
	jne	@@3
	dec	si
	push	es
	push	bp
	les	di, dword ptr es:[bp+SYM_NAME]
	call	far ptr SMALL_ADDRESS_HANDLE
	pop	bp
	pop	es
	cmp	ax, word ptr es:[bp+SYM_NAME_HANDLE]
	jne	@@10
	call	far ptr ADDRESS_HANDLE
	mov	bx, ax
	mov	al, byte ptr es:[bp+SYM_NAME_LENGTH]
	xor	ah, ah
	mov	cx, ax
	and	byte ptr es:[bp+SYM_DEBUG_TYPE+1], not (SYMN_UNDERSCORE shr 8)
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_UNDERSCORE
	je	@@4
	inc	al
	or	byte ptr es:[bp+SYM_DEBUG_TYPE+1], SYMN_UNDERSCORE shr 8
	call	far ptr ALLOC_HANDLE
	mov	byte ptr es:[di], '_'
	inc	di
	jmp	short @@5
@@4:	call	far ptr ALLOC_HANDLE
@@5:	push	es
	push	bp
	push	ax
	mov	ax, bx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	mov	word ptr es:[bp+SYM_NAME_HANDLE], ax
	pop	bp
	pop	es
	mov	dx, bx
	mov	ax, word ptr ds:[OPTION_FLAGS]
	and	ax, OPTF_CASE_GLOBALS+OPTF_CASE_ALL
	cmp	ax, OPTF_CASE_GLOBALS+OPTF_CASE_ALL
	je	@@7
	and	ax, ax
	je	@@8
@@6:	rep movsb
	jmp	short @@10
@@7:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_UNDERSCORE
	jne	@@6
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_LANGUAGE_GIVEN
	je	@@6
@@8:	mov	bx, CHAR_CLASSES
@@9:	lodsb
	mov	ah, al
	xlat
	and	al, 20h
	sub	ah, al
	mov	al, ah
	stosb
	loop	@@9
@@10:	pop	si
	pop	ax
	ret

; RESTART_LINE: tokenize again from the text at AX (token SI), after a substitution.
RESTART_LINE:	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@1
	mov	word ptr ds:[LINE_SCAN_POS], ax
	mov	word ptr ds:[TOKENS_END], si
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0
@@1:	ret
; EXPAND_MACRO_CALL: a macro call from a statement: the call bound (MACRO_CALL_START), the macro
; AX's parameters bound (BIND_MACRO_PARAMS: its dummy arguments and LOCAL names), the body
; substituted (SUBSTITUTE_LINE), the parameters' texts freed, and the body queued as source lines
; (START_QUEUED_TEXT).
EXPAND_MACRO_CALL:	call	MACRO_CALL_START
	call	BIND_MACRO_PARAMS
	call	SUBSTITUTE_LINE
	call	FREE_PARAM_TEXTS
	call	far ptr START_QUEUED_TEXT
	ret

; EXPAND_PCT_LINE: the % directive's line (DIR_PCT keeps it as the one body line of the block
; ES:BP; AX the MACRO keyword names the source level): an expansion begun (MACRO_CALL_START) with
; SUBST_FIND_ROUTINE 2646h and SUBST_TEXT_ROUTINE 267Bh, so SUBSTITUTE_LINE replaces each text
; macro's name by its text (no dummy arguments), and the line queued (START_QUEUED_TEXT).
EXPAND_PCT_LINE:	call	MACRO_CALL_START
	mov	word ptr ds:[SUBST_FIND_ROUTINE], offset SUBST_FIND_TEXT_MACRO
	mov	word ptr ds:[SUBST_TEXT_ROUTINE], offset SUBST_TEXT_MACRO_TEXT
	call	SUBSTITUTE_LINE
	call	far ptr START_QUEUED_TEXT
	ret

; EXPAND_REPT: REPT's body queued again and again, the count in DX:BX.
EXPAND_REPT:	push	bx
	push	dx
	call	MACRO_CALL_START
	pop	dx
	pop	bx
@@1:	mov	ax, bx
	or	ax, dx
	je	@@2
	push	bx
	push	dx
	call	BIND_MACRO_PARAMS
	call	SUBSTITUTE_LINE
	call	FREE_PARAM_TEXTS
	pop	dx
	pop	bx
	sub	bx, 1
	sbb	dx, 0
	jmp	@@1
@@2:	call	far ptr START_QUEUED_TEXT
	ret

; PARSE_IRP, PARSE_IRPC, EXPAND_IRP, EXPAND_IRPC: IRP's and IRPC's list (the dummy argument is
; already added by DIR_IRP, DIR_IRPC), then the body queued once per item (per character for
; IRPC). PARSE_IRP: IRP's list copied to TEXT_BUFFER, its length in MACRO_ARGS_LENGTH: in < >
; (nested; "!" keeps the next character; quoted strings whole), or up to a blank or the line's end;
; LINE_SCAN_POS is moved past it only in the < > form.
PARSE_IRP:	push	si
	push	es
	push	ss
	pop	es
	mov	di, TEXT_BUFFER
	mov	si, word ptr ds:[LINE_SCAN_POS]
	mov	bx, CHAR_CLASSES
@@1:	lodsb
	xlat
	test	al, 2
	jne	@@1
	dec	si
	cmp	byte ptr [si], '<'
	jne	@@11
	mov	dx, si
	inc	dx
	mov	ah, 1
@@2:	inc	si
@@3:	mov	al, byte ptr [si]
	cmp	al, '<'
	je	@@4
	cmp	al, '>'
	je	@@9
	cmp	al, '!'
	je	@@5
	cmp	al, '"'
	je	@@6
	cmp	al, "'"
	je	@@6
	xlat
	test	al, 1
	je	@@2
	mov	cx, si
	mov	word ptr ds:[LINE_SCAN_POS], si
	jmp	short @@10
@@4:	inc	ah
	jmp	@@2
@@5:	inc	si
	mov	al, byte ptr [si]
	cmp	al, CR
	jne	@@2
	jmp	@@3
@@6:	mov	ch, al
	inc	si
@@7:	lodsb
	cmp	al, CR
	je	@@8
	cmp	al, ch
	jne	@@7
	cmp	byte ptr [si], ch
	jne	@@3
	inc	si
	jmp	@@7
@@8:	dec	si
	mov	cx, si
	mov	word ptr ds:[LINE_SCAN_POS], si
	jmp	short @@10
@@9:	dec	ah
	jne	@@2
	mov	cx, si
	inc	si
	mov	word ptr ds:[LINE_SCAN_POS], si
@@10:	mov	bx, dx
	sub	cx, bx
	mov	word ptr ds:[MACRO_ARGS_LENGTH], cx
	mov	si, bx
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	pop	es
	pop	si
	ret
@@11:	inc	si
	xor	cx, cx
@@12:	test	al, 1
	jne	@@13
	mov	al, byte ptr [si-1]
	stosb
	inc	cx
	lodsb
	xlat
	test	al, 2
	je	@@12
@@13:	mov	word ptr ds:[MACRO_ARGS_LENGTH], cx
	pop	es
	pop	si
	ret

; PARSE_IRPC: IRPC's character list (in < >, nested, or up to a blank or the line's end) copied to
; TEXT_BUFFER, its length in MACRO_ARGS_LENGTH; LINE_SCAN_POS is moved past it only in the < > form.
PARSE_IRPC:	push	si
	push	es
	push	ss
	pop	es
	mov	di, TEXT_BUFFER
	mov	si, word ptr ds:[LINE_SCAN_POS]
	mov	bx, CHAR_CLASSES
@@1:	lodsb
	xlat
	test	al, 2
	jne	@@1
	dec	si
	cmp	byte ptr [si], '<'
	jne	@@6
	mov	dx, si
	inc	dx
	mov	ah, 1
@@2:	inc	si
	mov	al, byte ptr [si]
	cmp	al, '<'
	je	@@3
	cmp	al, '>'
	je	@@4
	xlat
	test	al, 1
	je	@@2
	mov	cx, si
	mov	word ptr ds:[LINE_SCAN_POS], si
	jmp	short @@5
@@3:	inc	ah
	jmp	@@2
@@4:	dec	ah
	jne	@@2
	mov	cx, si
	inc	si
	mov	word ptr ds:[LINE_SCAN_POS], si
@@5:	mov	bx, dx
	sub	cx, bx
	mov	word ptr ds:[MACRO_ARGS_LENGTH], cx
	mov	si, bx
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	pop	es
	pop	si
	ret
@@6:	inc	si
	xor	cx, cx
@@7:	test	al, 1
	jne	@@8
	mov	al, byte ptr [si-1]
	stosb
	inc	cx
	lodsb
	xlat
	test	al, 2
	je	@@7
@@8:	mov	word ptr ds:[MACRO_ARGS_LENGTH], cx
	pop	es
	pop	si
	ret

; EXPAND_IRP: see the comment at PARSE_IRP, above.
EXPAND_IRP:	call	MACRO_CALL_START
	push	ss
	pop	es
	mov	si, TEXT_BUFFER
	mov	di, LINE_BUFFER
	mov	cx, word ptr ds:[MACRO_ARGS_LENGTH]
	mov	word ptr ds:[LINE_SCAN_POS], di
@@1:	jcxz	@@7
@@2:	lodsb
	cmp	al, ' '
	ja	@@4
	loop	@@2
	jmp	short @@7
@@3:	call	far ptr START_QUEUED_TEXT
	ret
@@4:	dec	si
	cmp	al, '<'
	je	@@6
	cmp	al, '!'
	je	@@6
	mov	al, '<'
	stosb
	call	COPY_ARGUMENT_TEXT
	mov	al, '>'
	stosb
@@5:	jcxz	@@7
	lodsb
	stosb
	dec	cx
	jmp	@@1
@@6:	call	@@10
	jmp	@@5
@@7:	mov	al, CR
	stosb
@@8:	mov	si, word ptr ds:[LINE_SCAN_POS]
	mov	bx, CHAR_CLASSES
@@9:	lodsb
	xlat
	test	al, 2
	jne	@@9
	test	al, 1
	jne	@@3
	dec	si
	call	BIND_MACRO_PARAMS
	call	SUBSTITUTE_LINE
	call	FREE_PARAM_TEXTS
	jmp	@@8
@@10:	jcxz	@@11
	xor	dl, dl
	call	ARG_COPY_TEXT
	jb	@@10
@@11:	ret

; ARG_COPY_TEXT, ARG_COPY_DONE, ARG_COPY_CHAR, ARG_COPY_OPEN, ARG_COPY_CLOSE, ARG_COPY_CLOSED,
; ARG_COPY_QUOTED: an argument's text copied from SI to DI, CX characters at most, DL the depth of
; < > brackets: a comma at depth 0 ends it (not copied); "!" is copied with the character after
; it; "<" goes a level deeper; a ">" that closes the outermost bracket is copied and returns with
; carry set; a quoted string is copied whole. Carry clear at the comma or when CX runs out.
ARG_COPY_TEXT:	and	dl, dl
	jne	@@1
	cmp	byte ptr [si], ','
	je	ARG_COPY_DONE
@@1:	lodsb
	cmp	al, '"'
	je	ARG_COPY_QUOTED
	cmp	al, "'"
	je	ARG_COPY_QUOTED
	cmp	al, '!'
	je	ARG_COPY_CHAR
	cmp	al, '<'
	je	ARG_COPY_OPEN
	cmp	al, '>'
	je	ARG_COPY_CLOSE
; ARG_COPY_LOOP: store the character AL at DI; on to the next (ARG_COPY_TEXT) while CX lasts.
ARG_COPY_LOOP:	stosb
	loop	ARG_COPY_TEXT
ARG_COPY_DONE:	clc
	ret
ARG_COPY_CHAR:	stosb
	dec	cx
	je	ARG_COPY_DONE
	lodsb
	jmp	ARG_COPY_LOOP
ARG_COPY_OPEN:	inc	dl

; ARG_COPY_OPEN_STORE: the rest of ARG_COPY_OPEN (which falls into it; nothing jumps here): on to
; ARG_COPY_LOOP to store the "<".
ARG_COPY_OPEN_STORE:	jmp	ARG_COPY_LOOP
ARG_COPY_CLOSE:	and	dl, dl
	je	ARG_COPY_LOOP
	dec	dl
ARG_COPY_CLOSED:	jne	ARG_COPY_LOOP
	stosb
	dec	cx
	stc
	ret
ARG_COPY_QUOTED:	stosb
	dec	cx
	je	ARG_COPY_DONE
	mov	ah, al
@@1:	lodsb
	cmp	al, ah
	je	@@2
	stosb
	loop	@@1
	clc
	ret
@@2:	stosb
	dec	cx
	je	ARG_COPY_DONE
	cmp	byte ptr [si], al
	jne	ARG_COPY_TEXT
	jmp	@@1

; COPY_ARGUMENT_TEXT: copy an argument's text from SI to DI up to its comma (not copied) or CX
; characters, with one level of < > taken off (a stray > dropped), "!" kept with the character
; after it and quoted strings kept whole.
COPY_ARGUMENT_TEXT:	jcxz	@@4
@@1:	cmp	byte ptr [si], ','
	je	@@4
	lodsb
	cmp	al, '"'
	je	@@7
	cmp	al, "'"
	je	@@7
	cmp	al, '!'
	je	@@5
	cmp	al, '<'
	je	@@6
	cmp	al, '>'
	je	@@3
@@2:	stosb
@@3:	loop	@@1
@@4:	ret
@@5:	stosb
	dec	cx
	je	@@4
	lodsb
	jmp	@@2
@@6:	dec	cx
	jcxz	@@4
	mov	dl, 1
	call	ARG_COPY_TEXT
	jae	COPY_ARGUMENT_TEXT
	dec	di
	jmp	COPY_ARGUMENT_TEXT
@@7:	stosb
	dec	cx
	je	@@4
	mov	ah, al
@@8:	lodsb
	cmp	al, ah
	je	@@9
	stosb
	loop	@@8
	ret
@@9:	stosb
	dec	cx
	je	@@4
	cmp	byte ptr [si], al
	jne	COPY_ARGUMENT_TEXT
	jmp	@@8

; EXPAND_IRPC: see the comment at PARSE_IRP, above.
EXPAND_IRPC:	call	MACRO_CALL_START
	mov	si, TEXT_BUFFER
	mov	di, LINE_BUFFER
	mov	cx, word ptr ds:[MACRO_ARGS_LENGTH]
	mov	word ptr ds:[LINE_SCAN_POS], di
	mov	bx, CHAR_CLASSES
	jcxz	@@3
@@1:	lodsb
	cmp	al, '<'
	je	@@2
	cmp	al, '>'
	je	@@2
	mov	byte ptr [di], '!'
	mov	byte ptr [di+1], al
	mov	byte ptr [di+2], ','
	add	di, 3
@@2:	loop	@@1
	dec	di
@@3:	mov	byte ptr [di], CR
@@4:	mov	si, word ptr ds:[LINE_SCAN_POS]
	mov	bx, CHAR_CLASSES
@@5:	mov	al, byte ptr [si]
	xlat
	test	al, 2
	je	@@6
	inc	si
	jmp	@@5
@@6:	test	al, 1
	jne	@@7
	call	BIND_MACRO_PARAMS
	call	SUBSTITUTE_LINE
	call	FREE_PARAM_TEXTS
	jmp	@@4
@@7:	call	far ptr START_QUEUED_TEXT
	ret

; MACRO_CALL_ARGS: the macro call's next argument (MACRO_ARGUMENT) copied to TEXT_BUFFER, its length
; in MACRO_ARGS_LENGTH; the blanks and one comma after it are passed over (LINE_SCAN_POS).
MACRO_CALL_ARGS:	mov	di, TEXT_BUFFER
	mov	si, word ptr ds:[LINE_SCAN_POS]
	mov	bx, CHAR_CLASSES
@@1:	lodsb
	xlat
	test	al, 2
	jne	@@1
	dec	si
	call	MACRO_ARGUMENT
	mov	bx, CHAR_CLASSES
@@2:	lodsb
	xlat
	test	al, 2
	jne	@@2
	dec	si
	test	al, 1
	jne	@@3
	cmp	byte ptr [si], ','
	jne	@@3
	inc	si
@@3:	mov	word ptr ds:[LINE_SCAN_POS], si
	sub	di, TEXT_BUFFER
	mov	word ptr ds:[MACRO_ARGS_LENGTH], di
	ret

; MACRO_CALL_START: begin an expansion of the macro, REPT, IRP, IRPC or % block ES:BP (its address
; kept in CURRENT_MACRO_BLOCK): SUBST_FIND_ROUTINE and SUBST_TEXT_ROUTINE set to the dummy argument
; search (SUBST_FIND_PARAM) and text (SUBST_PARAM_TEXT), and a source level pushed (PUSH_SOURCE)
; named by the symbol AX (the macro or the keyword).
MACRO_CALL_START:	mov	word ptr ds:[SUBST_FIND_ROUTINE], offset SUBST_FIND_PARAM
	mov	word ptr ds:[SUBST_TEXT_ROUTINE], offset SUBST_PARAM_TEXT
	mov	word ptr ds:[CURRENT_MACRO_BLOCK], bp
	mov	word ptr ds:[CURRENT_MACRO_BLOCK+2], es
	call	far ptr HANDLE_ADDRESS
	mov	cl, byte ptr es:[bp+SYM_NAME_LENGTH]
	xor	ch, ch
	les	di, dword ptr es:[bp+SYM_NAME]
	call	far ptr PUSH_SOURCE
	ret

; BIND_MACRO_PARAMS, FREE_PARAM_TEXTS: each parameter of the expansion (MAC_PARAMS list) given its
; text (MPARAM_TEXT, MPARAM_TEXT_LENGTH): a dummy argument the call's next argument
; (MACRO_CALL_ARGS), a LOCAL name a unique "??nnnn" (four hex digits; LOCAL_NAME_COUNTER counts
; them; with LOCALS on and the name beginning with the local prefix, that prefix instead of "??");
; and those texts freed again.
BIND_MACRO_PARAMS:	les	bp, dword ptr ds:[CURRENT_MACRO_BLOCK]
	mov	cx, word ptr es:[bp+MAC_PARAMS]
@@1:	jcxz	@@4
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	cmp	byte ptr es:[bp+MPARAM_LOCAL], 0
	je	@@5
	mov	ax, '??'
	test	word ptr ds:[MODE_FLAGS], MODEF_LOCALS
	je	@@3
	push	es
	push	bp
	push	ax
	mov	ax, word ptr es:[bp+MPARAM_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	cmp	byte ptr es:[bp+SYM_NAME_LENGTH], 1
	jbe	@@2
	les	di, dword ptr es:[bp+SYM_NAME]
	mov	cx, word ptr ds:[LOCAL_PREFIX]
	cmp	cx, word ptr es:[di]
	jne	@@2
	mov	ax, cx
@@2:	pop	bp
	pop	es
@@3:	mov	di, TEXT_BUFFER
	mov	word ptr [di], ax
	add	di, 2
	mov	ax, word ptr ds:[LOCAL_NAME_COUNTER]
	call	PUT_HEX_WORD_MACRO
	inc	word ptr ds:[LOCAL_NAME_COUNTER]
	mov	cx, di
	mov	si, TEXT_BUFFER
	sub	cx, si
	jmp	short @@6
@@4:	ret
@@5:	push	es
	push	bp
	call	MACRO_CALL_ARGS
	pop	bp
	pop	es
	mov	cx, word ptr ds:[MACRO_ARGS_LENGTH]
	mov	si, TEXT_BUFFER
@@6:	mov	word ptr es:[bp+MPARAM_TEXT_LENGTH], cx
	jcxz	@@7
	mov	ax, cx
	push	es
	push	bp
	call	far ptr ALLOC_HANDLE
	inc	cx
	shr	cx, 1
	rep movsw
	pop	bp
	pop	es
	mov	word ptr es:[bp+MPARAM_TEXT], ax
@@7:	mov	cx, word ptr es:[bp+MPARAM_NEXT]
	jmp	@@1
FREE_PARAM_TEXTS:	les	bp, dword ptr ds:[CURRENT_MACRO_BLOCK]
	mov	cx, word ptr es:[bp+MAC_PARAMS]
@@1:	jcxz	@@2
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	cx, word ptr es:[bp+MPARAM_NEXT]
	mov	dx, word ptr es:[bp+MPARAM_TEXT_LENGTH]
	and	dx, dx
	je	@@1
	mov	ax, word ptr es:[bp+MPARAM_TEXT]
	call	far ptr FREE_HANDLE
	jmp	@@1
@@2:	ret

; SUBSTITUTE_LINE: every line of the expansion's body (CURRENT_MACRO_BLOCK's MAC_BODY) copied to
; TEXT_BUFFER with each name that SUBST_FIND_ROUTINE finds replaced by the text SUBST_TEXT_ROUTINE
; gives (& joins a name to its neighbours; in a quoted string only a name after an & is replaced;
; the text after ";;" is left out), and queued as a source line (QUEUE_TEXT_LINE).
SUBSTITUTE_LINE:	les	bp, dword ptr ds:[CURRENT_MACRO_BLOCK]
	mov	cx, word ptr es:[bp+MAC_BODY]
@@1:	jcxz	@@3
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	cl, byte ptr es:[bp+MBODY_COUNT]
	xor	ch, ch
	mov	di, bp
	add	di, 4
@@2:	push	cx
	push	di
	push	es
	push	bp
	mov	ax, word ptr es:[di]
	call	far ptr SMALL_HANDLE_ADDRESS
	push	es
	pop	ds
	mov	si, di
	push	ss
	pop	es
	mov	di, TEXT_BUFFER
	call	@@4
	push	ss
	pop	ds
	mov	bx, TEXT_BUFFER
	call	far ptr QUEUE_TEXT_LINE
	pop	bp
	pop	es
	pop	di
	pop	cx
	add	di, 3
	loop	@@2
	mov	cx, word ptr es:[bp+MBODY_NEXT]
	jmp	@@1
@@3:	ret
@@4:	mov	bx, CHAR_CLASSES
@@5:	lodsb
@@6:	stosb
	xlat	byte ptr ss:[bx]
	test	al, 2
	jne	@@5
	dec	di
	test	al, 80h
	jne	@@12
	test	al, 40h
	jne	@@15
	test	al, 10h
	jne	@@9
	test	al, 4
	jne	@@11
	test	al, 1
	jne	@@18
@@7:	inc	di
	jmp	@@5
@@8:	lodsb
	cmp	al, '&'
	jne	@@6
	stosb
	jmp	@@8
@@9:	dec	si
@@10:	lodsb
	cmp	al, '&'
	je	@@6
	stosb
	xlat	byte ptr ss:[bx]
	test	al, 90h
	jne	@@10
	dec	si
	dec	di
	jmp	@@5
@@11:	test	word ptr ss:[MODE_FLAGS], MODEF_IDEAL
	jne	@@7
@@12:	cmp	byte ptr [si-1], '&'
	je	@@8
	dec	si
	push	di
	call	@@24
	pop	ax
	jcxz	@@5
	mov	di, ax
	call	@@27
	jmp	@@5
@@13:	mov	al, CR
@@14:	stosb
	ret
@@15:	dec	si
	lodsb
	stosb
	mov	ah, al
@@16:	lodsb
	cmp	al, CR
	je	@@14
	stosb
	cmp	al, '&'
	je	@@17
	cmp	al, ah
	jne	@@16
	lodsb
	cmp	al, ah
	jne	@@6
	stosb
	jmp	@@16
@@17:	push	ax
	call	@@21
	pop	ax
	jmp	@@16
@@18:	dec	si
	lodsb
	cmp	al, CR
	je	@@14
	stosb
	lodsb
	cmp	al, ';'
	je	@@13
	test	word ptr ss:[MODE_FLAGS], MODEF_IDEAL
	jne	@@19
	jmp	@@6
@@19:	stosb
@@20:	lodsb
	cmp	al, CR
	je	@@14
	stosb
	cmp	al, '&'
	jne	@@20
	call	@@21
	jmp	@@20
@@21:	mov	al, byte ptr [si]
	xlat	byte ptr ss:[bx]
	test	al, 80h
	je	@@23
	push	di
	call	@@24
	pop	dx
	jcxz	@@23
	mov	di, dx
	cmp	di, TEXT_BUFFER
	je	@@22
	cmp	byte ptr es:[di-1], '&'
	jne	@@22
	dec	di
@@22:	call	@@27
	cmp	byte ptr [si], '&'
	jne	@@23
	inc	si
@@23:	ret
@@24:	mov	bp, di
	lodsb
	stosb
@@25:	lodsb
	cmp	al, '&'
	je	@@26
	stosb
	xlat	byte ptr ss:[bx]
	test	al, 90h
	jne	@@25
	dec	di
@@26:	dec	si
	push	ds
	push	si
	push	es
	push	di
	mov	cx, di
	mov	si, bp
	sub	cx, si
	push	ss
	pop	ds
	call	word ptr ds:[SUBST_FIND_ROUTINE]
	pop	di
	pop	es
	pop	si
	pop	ds
	ret
@@27:	push	ds
	push	si
	push	es
	push	di
	push	ss
	pop	ds
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	call	word ptr ds:[SUBST_TEXT_ROUTINE]
	push	es
	pop	ds
	mov	si, di
	pop	di
	pop	es
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	pop	si
	pop	ds
	ret
SUBST_FIND_PARAM	label	near	; a macro call's dummy argument search (SUBST_FIND_ROUTINE, MACRO_CALL_START)
	les	bp, dword ptr ds:[CURRENT_MACRO_BLOCK]
	mov	dx, cx
	mov	cx, word ptr es:[bp+MAC_PARAMS]
; SUBST_NEXT_ARG, SUBST_SKIP_ARG, SUBST_COMPARE, SUBST_DONE: the rest of SUBSTITUTE_LINE's dummy
; argument search (SUBST_FIND_ROUTINE SUBST_FIND_PARAM, which starts just above): the parameters of
; CURRENT_MACRO_BLOCK (MAC_PARAMS) searched for the name at SI, CX long: the same length, then the
; text compared (exactly with OPTF_CASE_ALL, else upper-cased); CX = the parameter's block, 0 when
; none. After SUBST_DONE follow the other substitution routines: SUBST_FIND_TEXT_MACRO
; (EXPAND_PCT_LINE's search: CX = the name's symbol when it is a text macro, else 0, an undefined
; one marked UNDEF_FLAGS 2), SUBST_PARAM_TEXT (a parameter's text, MPARAM_TEXT and
; MPARAM_TEXT_LENGTH) and SUBST_TEXT_MACRO_TEXT (a text macro's text, CX 0 when undefined).
SUBST_NEXT_ARG	label	near
@@28:	jcxz	SUBST_DONE
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	word ptr es:[bp+MPARAM_NEXT]
	mov	ax, word ptr es:[bp+MPARAM_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	cmp	dl, byte ptr es:[bp+SYM_NAME_LENGTH]
	je	SUBST_COMPARE
SUBST_SKIP_ARG	label	near
@@29:	pop	cx
	jmp	SUBST_NEXT_ARG
SUBST_COMPARE	label	near
@@30:	push	cx
	mov	cx, dx
	les	di, dword ptr es:[bp+SYM_NAME]
	push	si
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	je	@@31
	repe cmpsb
	jmp	short @@32
@@31:	lodsb
	mov	ah, al
	xlat
	and	al, 20h
	sub	ah, al
	mov	al, byte ptr es:[di]
	inc	di
	cmp	ah, al
	loope	@@31
@@32:	pop	si
	pop	cx
	jne	SUBST_SKIP_ARG
	pop	ax
SUBST_DONE	label	near
@@33:	ret
SUBST_FIND_TEXT_MACRO	label	near	; EXPAND_PCT_LINE's search, for a text macro (SUBST_FIND_ROUTINE)
	mov	bx, si
	call	FIND_OR_ADD_SYMBOL
	mov	bx, CHAR_CLASSES
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	xor	cx, cx
	mov	al, byte ptr es:[bp+SYM_KIND]
	and	al, KIND_MASK
	jne	@@34
	or	byte ptr es:[bp+UNDEF_FLAGS], 2
	ret
@@34:	cmp	al, 1
	je	@@35
	ret
@@35:	mov	cx, dx
	ret
SUBST_PARAM_TEXT	label	near	; a dummy argument's text (SUBST_TEXT_ROUTINE, MACRO_CALL_START)
	mov	ax, word ptr es:[bp+MPARAM_TEXT]
	mov	cx, word ptr es:[bp+MPARAM_TEXT_LENGTH]
	call	far ptr SMALL_HANDLE_ADDRESS
	ret
SUBST_TEXT_MACRO_TEXT	label	near	; a text macro's text (SUBST_TEXT_ROUTINE, EXPAND_PCT_LINE)
	push	bx
	call	SYMBOL_DATA
	pop	bx
	call	far ptr HANDLE_ADDRESS
	test	byte ptr es:[bp+DATA_FLAGS], 1
	je	@@36
	mov	ax, word ptr es:[bp+TEXT_HANDLE]
	mov	cx, word ptr es:[bp+TEXT_LENGTH]
	call	far ptr SMALL_HANDLE_ADDRESS
	ret
@@36:	xor	cx, cx
	ret

; PUT_HEX_WORD_MACRO: AX in four hex digits (another copy).
PUT_HEX_WORD_MACRO:	push	ax
	mov	al, ah
	call	@@1
	pop	ax
@@1:	mov	ah, al
	mov	cl, 4
	shr	al, cl
	call	@@2
	mov	al, ah
	and	al, 0Fh
@@2:	cmp	al, 0Ah
	jae	@@3
	add	al, '0'
	mov	byte ptr [di], al
	inc	di
	ret
@@3:	add	al, 'A'-10
	mov	byte ptr [di], al
	inc	di
	ret

; MACRO_ARGUMENT: one actual argument of a macro call (<...> nesting, quotes, %expr).
MACRO_ARGUMENT:	call	@@7
	mov	al, byte ptr [si]
	cmp	al, '<'
	jne	@@1
	inc	si
	call	@@2
	mov	al, byte ptr [si]
	cmp	al, '>'
	jne	MACRO_ARGUMENT
	inc	si
	jmp	MACRO_ARGUMENT
@@1:	ret
@@2:	mov	al, byte ptr [si]
	cmp	al, '<'
	je	@@5
	call	@@7
@@3:	mov	al, byte ptr [si]
	cmp	al, CR
	je	@@6
	cmp	al, '>'
	je	@@6
	cmp	al, '!'
	jb	@@4
	cmp	al, ','
	je	@@4
	cmp	al, ';'
	jne	@@2
@@4:	inc	si
	mov	byte ptr [di], al
	inc	di
	jmp	@@3
@@5:	mov	byte ptr [di], al
	inc	si
	inc	di
	call	@@2
	mov	al, byte ptr [si]
	cmp	al, '>'
	jne	@@2
	mov	byte ptr [di], al
	inc	di
	inc	si
	jmp	@@2
@@6:	ret
@@7:	mov	al, byte ptr [si]
	cmp	al, '"'
	je	@@9
	cmp	al, "'"
	je	@@9
	cmp	al, '%'
	je	@@12
	cmp	al, '!'
	je	@@11
	cmp	al, ';'
	je	@@8
	cmp	al, ','
	je	@@8
	cmp	al, '!'
	cmc
	jae	@@8
	cmp	al, '<'
	je	@@8
	cmp	al, '>'
	je	@@8
	mov	byte ptr [di], al
	inc	di
	inc	si
	jmp	@@7
@@8:	ret
@@9:	mov	ah, al
	mov	byte ptr [di], al
	inc	di
	inc	si
@@10:	mov	al, byte ptr [si]
	cmp	al, CR
	je	@@8
	inc	si
	mov	byte ptr [di], al
	inc	di
	cmp	al, ah
	jne	@@10
	mov	al, byte ptr [si]
	cmp	al, ah
	jne	@@7
	inc	si
	mov	byte ptr [di], al
	inc	di
	jmp	@@10
@@11:	inc	si
	mov	al, byte ptr [si]
	cmp	al, CR
	je	@@8
	mov	byte ptr [di], al
	inc	si
	inc	di
	jmp	@@7
@@12:	xor	ax, ax
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al
	mov	word ptr ds:[TOKENS_END], ax
	inc	si
	mov	word ptr ds:[LINE_SCAN_POS], si
	mov	si, ax
	call	PERCENT_ARGUMENT
	mov	si, word ptr ds:[LINE_SCAN_POS]
	ret

; PERCENT_ARGUMENT: the text of a %expr argument (after the %, from LINE_SCAN_POS) written at DI,
; DI moved past it: a text macro's name gives its text (leading blanks dropped when MODEF_NOMASM51
; is set); anything else is evaluated as an expression (PARSE_OPERAND, OPERAND_VALUE) and its value
; written as a number in the current radix (no leading zeros; a 0 before a first digit that is a
; letter); then LINE_SCAN_POS is moved on to the next blank, comma, ";" or the line's end.
PERCENT_ARGUMENT:	push	es
	push	bx
	push	di
	call	NEXT_TOKEN_RAW
	jne	@@5
	and	dh, dh
	je	@@4
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	mov	al, byte ptr es:[bp+SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_TEXT_MACRO
	jne	@@4
	add	si, 2
	call	SYMBOL_DATA
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+TEXT_HANDLE]
	mov	cx, word ptr es:[bp+TEXT_LENGTH]
	call	far ptr SMALL_HANDLE_ADDRESS
	jcxz	@@7
	test	word ptr ds:[MODE_FLAGS], MODEF_NOMASM51
	je	@@2
@@1:	mov	al, byte ptr es:[di]
	cmp	al, ' '
	ja	@@2
	inc	di
	loop	@@1
	jmp	short @@7
@@2:	pop	bx
@@3:	mov	al, byte ptr es:[di]
	inc	di
	mov	byte ptr [bx], al
	inc	bx
	loop	@@3
	push	bx
	jmp	short @@7
@@4:	call	PARSE_OPERAND
	je	@@6
@@5:	call	NEW_OPERAND
@@6:	call	OPERAND_VALUE
	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0
	pop	di
	call	@@10
	push	di
@@7:	call	NEXT_TOKEN
	pop	di
	pop	bx
	pop	es
	push	si
	mov	si, word ptr ds:[LINE_SCAN_POS]
	cmp	al, '!'
	jb	@@9
	dec	si
@@8:	mov	al, byte ptr [si]
	cmp	al, '!'
	jb	@@9
	cmp	al, ','
	je	@@9
	cmp	al, ';'
	je	@@9
	inc	si
	jmp	@@8
@@9:	mov	word ptr ds:[LINE_SCAN_POS], si
	pop	si
	ret
@@10:	mov	bl, byte ptr ds:[RADIX_AND_STACK_FLAGS]
	and	bl, RSF_RADIX
	je	@@13
	inc	bl
	cmp	bl, 2
	je	@@11
	cmp	bl, 8
	je	@@12
	cmp	bl, 0Ah
	je	@@13
	mov	bx, POWERS_OF_16
	jmp	short @@14
@@11:	mov	bx, POWERS_OF_2
	jmp	short @@14
@@12:	mov	bx, POWERS_OF_8
	jmp	short @@14
@@13:	mov	bx, POWERS_OF_TEN
@@14:	xor	dl, dl
@@15:	call	@@16
	add	bx, 4
	cmp	word ptr [bx], 1
	jne	@@15
	cmp	word ptr [bx+2], 0
	jne	@@15
	mov	dh, al
	jmp	short @@18
@@16:	mov	dh, 0FFh
@@17:	inc	dh
	sub	ax, word ptr [bx]
	sbb	cx, word ptr [bx+2]
	jae	@@17
	add	ax, word ptr [bx]
	adc	cx, word ptr [bx+2]
	cmp	dl, dh
	jne	@@18
	ret
@@18:	cmp	dh, 0Ah
	jae	@@19
	mov	dl, 0FFh
	add	dh, '0'
	mov	byte ptr [di], dh
	inc	di
	ret
@@19:	and	dl, dl
	jne	@@20
	mov	byte ptr [di], '0'
	inc	di
@@20:	mov	dl, 0FFh
	add	dh, 'A'-10
	mov	byte ptr [di], dh
	inc	di
	ret

; SET_SOURCE_LINE: copy the line at ES:DI (to its carriage return) into the line buffer.
SET_SOURCE_LINE:	mov	si, LINE_BUFFER
@@1:	mov	al, byte ptr es:[di]
	mov	byte ptr [si], al
	inc	si
	inc	di
	cmp	al, CR
	jne	@@1
	mov	si, LINE_BUFFER
	mov	word ptr ds:[LINE_SCAN_POS], si
	xor	ax, ax
	mov	word ptr ds:[TOKENS_END], ax
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al
	ret

; READ_SOURCE_LINE: the next source line into the line buffer at LINE_BUFFER, and start tokenizing
; it.
READ_SOURCE_LINE:	mov	di, LINE_BUFFER
	mov	cx, 400h
	call	far ptr FAR_READ_SOURCE_LINE
	mov	si, LINE_BUFFER
	mov	word ptr ds:[LINE_SCAN_POS], si
	xor	ax, ax
	mov	word ptr ds:[TOKENS_END], ax
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al
	ret
	even

; SKIP_REST_OF_LINE: pass over the rest of the line, unless it is all tokenized
; (LINE_FULLY_TOKENIZED): from LINE_SCAN_POS to its carriage return or ";", quoted strings skipped
; whole and a "\" joining the next line (CONTINUE_LINE); no tokens are made and LINE_SCAN_POS is
; left as it is.
SKIP_REST_OF_LINE:	cmp	byte ptr ds:[LINE_FULLY_TOKENIZED], 0
	je	@@1
	ret
@@1:	push	si
	mov	si, word ptr ds:[LINE_SCAN_POS]
@@2:	mov	bx, CHAR_CLASSES
@@3:	lodsb
	xlat
	test	al, 1
	jne	@@6
	test	al, 40h
	jne	@@4
	and	al, al
	jne	@@3
	dec	si
	push	si
	call	CONTINUE_LINE
	pop	si
	jmp	@@2
@@4:	mov	ah, byte ptr [si-1]
@@5:	lodsb
	cmp	al, ah
	je	@@7
	cmp	al, CR
	jne	@@5
@@6:	pop	si
	ret
@@7:	cmp	byte ptr [si], ah
	jne	@@3
	inc	si
	jmp	@@5

; CONTINUE_LINE: a "\" at a line's end (in MASM mode): the next line is read onto this one.
CONTINUE_LINE:	mov	di, si
	push	ss
	pop	es
	mov	al, ' '
	stosb
	mov	cx, LINE_SCAN_POS
	sub	cx, di
	push	di
	call	far ptr FAR_READ_CURRENT_LINE
	pop	bx
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@1
	ret
@@1:	call	far ptr LIST_TEXT
	ret
SEG1	ends

	end
