; MACROS.ASM: macros and the text of a line: the bodies of REPT, IRP and IRPC (EXPAND_), the
; arguments of a macro call (MACRO_CALL_ARGS, MACRO_ARGUMENT, %expression in PERCENT_ARGUMENT) and
; their place in a body line (SUBSTITUTE_LINE); reading the next line and joining continued ones
; (READ_SOURCE_LINE, CONTINUE_LINE); text arguments and file names (TEXT_ARGUMENT, FILE_NAME_TEXT).
	.286
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	ADD_MACRO_ARG, ARG_COPY_CHAR, ARG_COPY_CLOSE, ARG_COPY_CLOSED, ARG_COPY_DONE
	public	ARG_COPY_LOOP, ARG_COPY_OPEN, ARG_COPY_OPEN_STORE, ARG_COPY_QUOTED, ARG_COPY_TEXT
	public	BIND_MACRO_PARAMS, COMMENT_DELIMITER, CONTINUE_LINE, COPY_ARGUMENT_TEXT
	public	DECORATE_PUBLIC_NAME, DEFINE_MACRO_WITH_BODY, EMIT_PROLOG, EMIT_STARTUP
	public	EXPAND_MACRO_CALL, FILE_NAME_TEXT, L_CODE0_23FD, L_CODE0_2403, L_CODE0_240B
	public	L_CODE0_2418, L_CODE0_2501, L_CODE0_2530, L_CODE0_270B, MACRO_ARGUMENT
	public	MACRO_STORE_LINE, MAKE_NUMBERED_NAME, NEXT_TOKEN_DOTTED, NEXT_TOKEN_RAW
	public	NEXT_TOKEN_RAW_BACKSLASH, NEXT_TOKEN_REAL, PARSE_IRPC, PASS_STATE_INIT
	public	PERCENT_ARGUMENT, READ_SOURCE_LINE, RESTART_LINE, REST_OF_LINE, SET_SOURCE_LINE
	public	SKIP_REST_OF_LINE, TEXT_ARGUMENT, TOKEN_POSITION, sub_CODE0_1EEA, sub_CODE0_215E
	public	sub_CODE0_2229, sub_CODE0_2456, sub_CODE0_259C, sub_CODE0_26D0, sub_CODE0_26F6
	public	sub_CODE0_2776
	extrn	ERROR_REPORT:near, L_CODE0_07D2:near, L_CODE0_082D:near, NEW_OPERAND:near
	extrn	NEXT_TOKEN:near, OPERAND_VALUE:near, PARSE_OPERAND:near, SYMBOL_DATA:near
	extrn	sub_CODE0_07C8:near
CODE0	segment byte public 'CODE'
CODE0	ends
C0F9B	segment byte public 'CODE'
	extrn	ADDRESS_HANDLE:far, ALLOC_HANDLE:far, FAR_READ_CURRENT_LINE:far
	extrn	FAR_READ_SOURCE_LINE:far, FIND_OR_ADD_SYMBOL:far, HANDLE_ADDRESS:far, LIST_TEXT:far
	extrn	sub_C0F9B_1E6B:far, sub_C0F9B_1EA5:far, sub_C0F9B_1EE0:far, sub_C0F9B_1F42:far
	extrn	sub_C0F9B_1F46:far, sub_C0F9B_1F4D:far, sub_C0F9B_1F54:far, sub_C0F9B_1F5B:far
	extrn	sub_C0F9B_1F62:far
C0F9B	ends
	extrn	CHAR_CLASSES:abs, LEXER_FLAGS:abs, LINE_BUFFER:abs, LINE_FULLY_TOKENIZED:abs
	extrn	LINE_SCAN_POS:abs, LINE_STATUS_FLAGS:abs, MACRO_ARGS_LENGTH:abs
	extrn	MODEL_AND_LANGUAGE:abs, MODE_FLAGS:abs, NAME_BUFFER:abs, OPTION_FLAGS:abs
	extrn	PASS_FLAGS:abs, RADIX_AND_STACK_FLAGS:abs, TEXT_BUFFER:abs, TOKENS_END:abs, V_07CE:abs
	extrn	V_5712:abs, V_5714:abs
CODE0	segment byte public 'CODE'
	assume	cs:CODE0
; TOKENS_RESET: no tokens, the line not yet tokenized.
PASS_STATE_INIT:	xor	ax, ax
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al
	mov	word ptr ds:[TOKENS_END], ax
	ret
; MAKE_NUMBERED_NAME: the name "@" and the number AX in decimal (no leading zeros) built at
; NAME_BUFFER and looked up with FIND_OR_ADD_SYMBOL (DX the symbol, made when new; AX its
; token, SYM_TOKEN): the names of the anonymous @@ labels (ANON_LABEL_COUNTER).
MAKE_NUMBERED_NAME:	mov	di, NAME_BUFFER
	push	ss
	pop	es
	mov	cx, ax
	mov	al, '@'
	stosb
	mov	dx, 2710h
	mov	ah, '0'
	call	sub_CODE0_1EEA
	mov	dx, 3E8h
	call	sub_CODE0_1EEA
	mov	dx, 64h
	call	sub_CODE0_1EEA
	mov	dx, 0Ah
	call	sub_CODE0_1EEA
	mov	dx, 1
	mov	ah, 0FFh
	call	sub_CODE0_1EEA
	mov	cx, di
	mov	bx, NAME_BUFFER
	sub	cx, bx
	call	far ptr FIND_OR_ADD_SYMBOL
	ret
sub_CODE0_1EEA:	mov	al, '0'-1
@@1:	inc	al
	sub	cx, dx
	jae	@@1
	add	cx, dx
	cmp	al, ah
	je	@@2
	stosb
	mov	ah, 0FFh
@@2:	ret
; REST_OF_LINE: the rest of the line as text (blanks before and after left off): BX its start,
; CX its length.
REST_OF_LINE:	push	si
	mov	bx, CHAR_CLASSES
	mov	si, word ptr ds:[LINE_SCAN_POS]
@@1:	lodsb
	xlat
	test	al, 2
	jne	@@1
	dec	si
	test	al, 1
	jne	@@4
	mov	dx, si
@@2:	test	al, 1
	jne	@@5
	mov	cx, si
@@3:	inc	si
	mov	al, byte ptr [si]
	xlat
	test	al, 2
	jne	@@3
	jmp	@@2
@@4:	mov	word ptr ds:[LINE_SCAN_POS], si
	xor	cx, cx
	pop	si
	stc
	ret
@@5:	inc	cx
	mov	word ptr ds:[LINE_SCAN_POS], si
	pop	si
	mov	bx, dx
	sub	cx, bx
	ret
; COMMENT_DELIMITER: the rest of the line after the blanks, semicolons included: BX its start (on
; COMMENT's first line, the delimiter), CX its length; LINE_SCAN_POS moved to the line's end.
; Called again for each following line while the delimiter is looked for.
COMMENT_DELIMITER:	push	si
	mov	bx, CHAR_CLASSES
	mov	si, word ptr ds:[LINE_SCAN_POS]
@@1:	lodsb
	xlat
	test	al, 2
	jne	@@1
	dec	si
	mov	dx, si
@@2:	test	al, 1
	jne	@@4
@@3:	inc	si
	mov	al, byte ptr [si]
	xlat
	jmp	@@2
@@4:	cmp	byte ptr [si], ';'
	je	@@3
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
	call	CONTINUE_LINE
	pop	es
	jmp	@@1
@@5:	mov	cx, si
	inc	si
	mov	word ptr ds:[LINE_SCAN_POS], si
@@6:	pop	si
	mov	bx, dx
	sub	cx, bx
	ret
@@7:	pop	si
	push	word ptr ds:[LINE_SCAN_POS]
	call	NEXT_TOKEN_RAW
	pop	cx
	push	es
	jb	@@8
	and	ah, ah
	je	@@8
	mov	es, dx
	mov	al, byte ptr es:[SYM_KIND]
	and	al, KIND_MASK
	jne	@@12
	or	byte ptr es:[UNDEF_FLAGS], 2
@@8:	pop	es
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
	stc
	ret
@@12:	cmp	al, 1
	jne	@@8
	add	si, 2
	call	SYMBOL_DATA
	mov	ax, word ptr es:[TEXT_HANDLE]
	mov	cx, word ptr es:[TEXT_LENGTH]
	call	far ptr HANDLE_ADDRESS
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
	clc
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
	ret
@@5:	stc
	ret
; TOKEN_POSITION: CX = where the lexer is in the line (LINE_SCAN_POS).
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
; NEXT_TOKEN_DOTTED: NEXT_TOKEN with LEXF_DOTTED_NAME (a name goes on after a dot), LEXER_FLAGS
; cleared after the token; also a token routine that PARSE_LANG_MODIFIERS passes in DI.
NEXT_TOKEN_DOTTED	equ	$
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
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_GLOBALS
	jne	@@2
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_UNDERSCORE
	jne	@@2
@@1:	ret
@@2:	and	dh, dh
	je	@@1
	mov	es, dx
	cmp	byte ptr es:[SYM_KIND], KIND_DIGIT_NAME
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
	les	di, dword ptr es:[SYM_NAME]
	call	far ptr ADDRESS_HANDLE
	pop	es
	cmp	ax, word ptr es:[SYM_NAME_HANDLE]
	jne	@@10
	mov	bx, es
	mov	al, byte ptr es:[SYM_NAME_LENGTH]
	xor	ah, ah
	mov	cx, ax
	and	byte ptr es:[SYM_DEBUG_TYPE+1], not (SYMN_UNDERSCORE shr 8)
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_UNDERSCORE
	je	@@4
	inc	al
	or	byte ptr es:[SYM_DEBUG_TYPE+1], SYMN_UNDERSCORE shr 8
	call	far ptr ALLOC_HANDLE
	mov	byte ptr es:[di], '_'
	inc	di
	jmp	short @@5
@@4:	call	far ptr ALLOC_HANDLE
@@5:	push	es
	mov	es, bx
	mov	word ptr es:[SYM_NAME_HANDLE], ax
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
sub_CODE0_215E:	push	si
	mov	si, word ptr ds:[LINE_SCAN_POS]
; EXPAND_MACRO_CALL: a macro call from a statement: the call bound (MACRO_CALL_START), the macro
; AX's parameters bound (BIND_MACRO_PARAMS: its dummy arguments and LOCAL names), the body
; substituted (SUBSTITUTE_LINE), the parameters' texts freed, and the body queued as source lines
; (START_QUEUED_TEXT).
	call	sub_CODE0_2776
	dec	si
	mov	di, TEXT_BUFFER
	mov	cx, si
	sub	cx, word ptr ds:[LINE_SCAN_POS]
	xchg	word ptr ds:[LINE_SCAN_POS], si
	mov	word ptr ds:[MACRO_ARGS_LENGTH], cx
	push	ss
	pop	es
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	pop	si
	ret
; PARSE_IRP, PARSE_IRPC, EXPAND_IRP, EXPAND_IRPC: IRP's and IRPC's list (the dummy argument is
; already added by DIR_GOTO, DIR_WHILE), then the body queued once per item (per character for
; IRPC). PARSE_IRP: IRP's list copied to TEXT_BUFFER, its length in MACRO_ARGS_LENGTH: in < >
; (nested; "!" keeps the next character; quoted strings whole), or up to a blank or the line's end;
; LINE_SCAN_POS is moved past it only in the < > form.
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
	cmp	al, 27h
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
sub_CODE0_2229:	push	si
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
EMIT_STARTUP:	mov	es, ax
	mov	cl, byte ptr es:[6]
	xor	ch, ch
	les	di, dword ptr es:[0]
	call	far ptr sub_C0F9B_1E6B
	mov	byte ptr ds:[V_5714], 0
	ret
; EXPAND_IRP: IRP's list rebuilt in LINE_BUFFER with each item in < > (a <...> or ! item kept), then
; the body substituted and queued for each item, and START_QUEUED_TEXT.
DEFINE_MACRO_WITH_BODY:	call	sub_CODE0_07C8
	mov	word ptr ds:[V_5712], es
	mov	byte ptr ds:[V_5714], 0FFh
	ret
; MACRO_STORE_LINE: keep the line at SI (to its carriage return, which is kept) in a new handle
; and append the handle and length to the body list (MAC_BODY, four lines to a block) of the macro
; data block ES; a line whose first non-blank characters are ";;" is left out whole (a ";;" later
; in a line is kept).
MACRO_STORE_LINE:	mov	bx, si
	xor	cx, cx
@@1:	inc	cx
	lodsb
	cmp	al, CR
	je	@@3
	cmp	al, ' '
	jbe	@@1
	cmp	word ptr [si-1], 3B3Bh
	je	@@5
@@2:	inc	cx
	lodsb
	cmp	al, CR
	jne	@@2
@@3:	cmp	byte ptr ds:[V_5714], 0
	je	@@4
	mov	es, word ptr ds:[V_5712]
	jmp	L_CODE0_082D
@@4:	push	ds
	pop	es
	mov	di, bx
	call	far ptr sub_C0F9B_1EE0
@@5:	ret
ADD_MACRO_ARG:	cmp	byte ptr ds:[V_5714], 0
	je	@@1
	mov	es, word ptr ds:[V_5712]
	jmp	L_CODE0_07D2
@@1:	xchg	bx, dx
	call	far ptr sub_C0F9B_1F42
	ret
EXPAND_MACRO_CALL	label	near
	push	es
	call	EMIT_STARTUP
	pop	es
	push	es
	mov	cx, word ptr es:[MAC_BODY]
@@2:	jcxz	@@5
	mov	es, cx
	mov	cl, byte ptr es:[MBODY_COUNT]
	xor	ch, ch
	mov	di, 4
@@3:	push	cx
	push	di
	push	es
	mov	ax, word ptr es:[di]
	call	far ptr HANDLE_ADDRESS
	mov	cx, 0FFFFh
	push	di
	mov	al, 0Dh
	repne scasb
	pop	di
	neg	cx
	call	far ptr sub_C0F9B_1EE0
	pop	es
	pop	di
	pop	cx
	add	di, 3
	loop	@@3
	mov	cx, word ptr es:[MBODY_NEXT]
	jmp	@@2
@@4:	jmp	EMIT_PROLOG
@@5:	pop	es
	mov	cx, word ptr es:[0Ah]
@@6:	jcxz	@@4
	mov	es, cx
	xor	cx, cx
	test	byte ptr es:[8], 8
	jne	@@11
	test	byte ptr es:[8], 1
	je	@@9
	test	byte ptr es:[8], 2
	jne	@@7
	push	es
	call	REST_OF_LINE
	pop	es
	mov	si, bx
	jmp	short @@11
@@7:	push	es
	mov	di, TEXT_BUFFER
	call	BIND_MACRO_PARAMS
	jb	@@10
@@8:	mov	byte ptr [di], 2Ch
	inc	di
	call	BIND_MACRO_PARAMS
	jae	@@8
	dec	di
	jmp	short @@10
@@9:	push	es
	mov	di, TEXT_BUFFER
	call	BIND_MACRO_PARAMS
@@10:	mov	si, TEXT_BUFFER
	sub	di, si
	mov	cx, di
	pop	es
@@11:	and	cx, cx
	jne	@@13
	mov	ax, word ptr es:[4]
	mov	cx, word ptr es:[6]
	jcxz	@@12
	push	ds
	push	es
	push	cx
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	si, di
	mov	di, TEXT_BUFFER
	push	ss
	pop	es
	rep movsb
	pop	cx
	pop	es
	pop	ds
	mov	si, TEXT_BUFFER
	jmp	short @@13
@@12:	test	byte ptr es:[8], 4
	je	@@13
	push	cx
	mov	cx, E_MACRO_ARGUMENT_REQUIRED
	call	ERROR_REPORT
	pop	cx
@@13:	mov	ax, word ptr es:[2]
	mov	bx, si
	mov	dl, byte ptr es:[8]
	push	es
	call	far ptr sub_C0F9B_1F42
	pop	es
	mov	cx, word ptr es:[0]
	jmp	@@6
EMIT_PROLOG:	call	far ptr sub_C0F9B_1F46
	ret
L_CODE0_23FD:	call	far ptr sub_C0F9B_1F62
	ret
L_CODE0_2403:	mov	ax, bx
	call	far ptr sub_C0F9B_1F4D
	ret
L_CODE0_240B:	mov	si, TEXT_BUFFER
	mov	cx, word ptr ds:[MACRO_ARGS_LENGTH]
	call	far ptr sub_C0F9B_1F5B
	ret
L_CODE0_2418:	push	ss
	pop	es
	mov	si, TEXT_BUFFER
	mov	di, LINE_BUFFER
	mov	cx, word ptr ds:[MACRO_ARGS_LENGTH]
	mov	word ptr ds:[LINE_SCAN_POS], di
@@1:	jcxz	@@6
@@2:	lodsb
	cmp	al, ' '
	ja	@@3
	loop	@@2
	jmp	short @@6
@@3:	dec	si
	cmp	al, '<'
	je	@@5
	cmp	al, '!'
	je	@@5
	mov	al, '<'
	stosb
	call	COPY_ARGUMENT_TEXT
	mov	al, '>'
	stosb
@@4:	jcxz	@@6
	movsb
	dec	cx
	jmp	@@1
@@5:	call	sub_CODE0_2456
	jmp	@@4
@@6:	mov	al, CR
	stosb
	jmp	L_CODE0_2530
sub_CODE0_2456:	jcxz	@@1
	xor	dl, dl
	call	ARG_COPY_TEXT
	jb	sub_CODE0_2456
@@1:	ret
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
	cmp	al, 27h
	je	ARG_COPY_QUOTED
	cmp	al, '!'
	je	ARG_COPY_CHAR
	cmp	al, '<'
	je	ARG_COPY_OPEN
	cmp	al, '>'
	je	ARG_COPY_CLOSE
; ARG_COPY_LOOP: store the character AL and go on with ARG_COPY_TEXT while CX lasts.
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
	cmp	al, 27h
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
L_CODE0_2501:	mov	si, TEXT_BUFFER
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
L_CODE0_2530:	mov	si, word ptr ds:[LINE_SCAN_POS]
	mov	bx, CHAR_CLASSES
@@1:	lodsb
	xlat
	test	al, 2
	jne	@@1
	test	al, 1
	jne	@@2
	mov	di, TEXT_BUFFER
	call	BIND_MACRO_PARAMS
	mov	cx, di
	mov	bx, TEXT_BUFFER
	sub	cx, bx
	call	far ptr sub_C0F9B_1EA5
	jmp	L_CODE0_2530
@@2:	call	far ptr sub_C0F9B_1F54
	ret
BIND_MACRO_PARAMS:	mov	si, word ptr ds:[LINE_SCAN_POS]
	mov	bx, CHAR_CLASSES
@@1:	lodsb
	xlat
	test	al, 2
	jne	@@1
	dec	si
	test	al, 1
	stc
	jne	@@6
@@2:	call	MACRO_ARGUMENT
	lodsb
	cmp	al, 3Ch
	jne	@@3
	call	sub_CODE0_259C
	lodsb
	cmp	al, 3Eh
	je	@@2
	dec	si
	jmp	@@2
@@3:	dec	si
	mov	bx, CHAR_CLASSES
@@4:	lodsb
	xlat
	test	al, 2
	jne	@@4
	dec	si
	test	al, 1
	jne	@@5
	cmp	byte ptr [si], ','
	jne	@@5
	inc	si
@@5:	clc
@@6:	mov	word ptr ds:[LINE_SCAN_POS], si
	ret
sub_CODE0_259C:	lodsb
	cmp	al, 3Ch
	je	@@4
	dec	si
	call	MACRO_ARGUMENT
@@1:	lodsb
	cmp	al, CR
	je	@@5
	cmp	al, '>'
	je	@@5
	cmp	al, '!'
	jb	@@3
	cmp	al, ','
	je	@@3
	cmp	al, ';'
	je	@@3
@@2:	dec	si
	jmp	sub_CODE0_259C
@@3:	mov	byte ptr [di], al
	inc	di
	jmp	@@1
@@4:	mov	byte ptr [di], al
	inc	di
	call	sub_CODE0_259C
	lodsb
	cmp	al, '>'
	jne	@@2
	mov	byte ptr [di], al
	inc	di
	jmp	sub_CODE0_259C
@@5:	dec	si
	ret
MACRO_ARGUMENT:	mov	al, byte ptr [si]
	cmp	al, '"'
	je	@@2
	cmp	al, 27h
	je	@@2
	cmp	al, '%'
	je	@@5
	cmp	al, '!'
	je	@@4
	cmp	al, ';'
	je	@@1
	cmp	al, ','
	je	@@1
	cmp	al, '!'
	cmc
	jae	@@1
	cmp	al, '<'
	je	@@1
	cmp	al, '>'
	je	@@1
	mov	byte ptr [di], al
	inc	di
	inc	si
	jmp	MACRO_ARGUMENT
@@1:	ret
@@2:	mov	ah, al
	mov	byte ptr [di], al
	inc	di
	inc	si
@@3:	mov	al, byte ptr [si]
	cmp	al, CR
	je	@@1
	inc	si
	mov	byte ptr [di], al
	inc	di
	cmp	al, ah
	jne	@@3
	mov	al, byte ptr [si]
	cmp	al, ah
	jne	MACRO_ARGUMENT
	inc	si
	mov	byte ptr [di], al
	inc	di
	jmp	@@3
@@4:	inc	si
	mov	al, byte ptr [si]
	cmp	al, CR
	je	@@1
	mov	byte ptr [di], al
	inc	si
	inc	di
	jmp	MACRO_ARGUMENT
@@5:	xor	ax, ax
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
	jb	@@5
	and	dh, dh
	je	@@4
	mov	es, dx
	mov	al, byte ptr es:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_TEXT_MACRO
	jne	@@4
	add	si, 2
	call	SYMBOL_DATA
	mov	ax, word ptr es:[TEXT_HANDLE]
	mov	cx, word ptr es:[TEXT_LENGTH]
	call	far ptr HANDLE_ADDRESS
	jcxz	@@7
	testflag	word ptr ds:[MODE_FLAGS], MODEF_NOMASM51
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
	jae	@@6
@@5:	call	NEW_OPERAND
@@6:	call	OPERAND_VALUE
	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0
	pop	di
	call	sub_CODE0_26D0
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
sub_CODE0_26D0:	mov	bl, byte ptr ds:[RADIX_AND_STACK_FLAGS]
	and	bl, RSF_RADIX
	xor	bh, bh
	shl	bx, 1
	mov	bx, word ptr [bx+V_07CE]
	xor	dl, dl
@@1:	call	sub_CODE0_26F6
	add	bx, 4
	cmp	word ptr [bx], 1
	jne	@@1
	cmp	word ptr [bx+2], 0
	jne	@@1
	mov	dh, al
	jmp	short L_CODE0_270B
sub_CODE0_26F6:	mov	dh, 0FFh
@@1:	inc	dh
	sub	ax, word ptr [bx]
	sbb	cx, word ptr [bx+2]
	jae	@@1
	add	ax, word ptr [bx]
	adc	cx, word ptr [bx+2]
	cmp	dl, dh
	jne	L_CODE0_270B
	ret
L_CODE0_270B:	cmp	dh, 0Ah
	jae	@@1
	mov	dl, 0FFh
	add	dh, '0'
	mov	byte ptr [di], dh
	inc	di
	ret
@@1:	and	dl, dl
	jne	@@2
	mov	byte ptr [di], '0'
	inc	di
@@2:	mov	dl, 0FFh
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
	nop
; SKIP_REST_OF_LINE: pass over the rest of the line, unless it is all tokenized
; (LINE_FULLY_TOKENIZED): from LINE_SCAN_POS to its carriage return or ";", quoted strings skipped
; whole and a "\" joining the next line (CONTINUE_LINE); no tokens are made and LINE_SCAN_POS is
; left as it is.
SKIP_REST_OF_LINE:	cmp	byte ptr ds:[LINE_FULLY_TOKENIZED], 0
	je	@@1
	ret
@@1:	push	si
	mov	si, word ptr ds:[LINE_SCAN_POS]
	call	sub_CODE0_2776
	pop	si
	ret
sub_CODE0_2776:	mov	bx, CHAR_CLASSES
@@1:	lodsb
	xlat
	test	al, 1
	jne	@@4
	test	al, 40h
	jne	@@2
	and	al, al
	jne	@@1
	dec	si
	push	si
	call	CONTINUE_LINE
	pop	si
	jmp	sub_CODE0_2776
@@2:	mov	ah, byte ptr [si-1]
@@3:	lodsb
	cmp	al, ah
	je	@@5
	cmp	al, CR
	jne	@@3
@@4:	ret
@@5:	cmp	byte ptr [si], ah
	jne	@@1
	inc	si
	jmp	@@3
; CONTINUE_LINE: a "\" at a line's end (in MASM mode): the next line is read onto this one.
CONTINUE_LINE:	mov	di, si
	push	ss
	pop	es
	mov	al, ' '
	stosb
	mov	cx, NAME_BUFFER
	sub	cx, di
	push	di
	call	far ptr FAR_READ_CURRENT_LINE
	pop	bx
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@1
	ret
@@1:	call	far ptr LIST_TEXT
	ret
CODE0	ends
	end
