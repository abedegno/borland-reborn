; MACROS.ASM: macros and the text of a line: the bodies and calls of macros, REPT, WHILE, IRP and
; IRPC (EXPAND_), the arguments of a macro call (NEXT_MACRO_ARGUMENT, %expression in
; PERCENT_ARGUMENT); reading the next line and joining continued ones (READ_SOURCE_LINE,
; CONTINUE_LINE); text arguments and file names (TEXT_ARGUMENT, FILE_NAME_TEXT).
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	ADD_MACRO_ARG, ARG_COPY_CHAR, ARG_COPY_CLOSE, ARG_COPY_CLOSED, ARG_COPY_DONE
	public	ARG_COPY_LOOP, ARG_COPY_OPEN, ARG_COPY_OPEN_STORE, ARG_COPY_QUOTED, ARG_COPY_TEXT
	public	BEGIN_MACRO_BODY, BEGIN_QUEUED_SOURCE, COMMENT_DELIMITER, CONTINUE_LINE
	public	COPY_ARGUMENT_TEXT, COPY_BRACKETED_ARGUMENT, COPY_REST_OF_LINE, DECORATE_PUBLIC_NAME
	public	EXPAND_IRP, EXPAND_IRPC, EXPAND_IRP_ITEMS, EXPAND_MACRO_CALL, EXPAND_PERCENT_LINE
	public	EXPAND_REPT, EXPAND_WHILE, FILE_NAME_TEXT, MACRO_ARGUMENT, MACRO_ARGUMENT_BRACKETS
	public	MACRO_STORE_LINE, MAKE_NUMBERED_NAME, NEXT_MACRO_ARGUMENT, NEXT_TOKEN_DOTTED
	public	NEXT_TOKEN_RAW, NEXT_TOKEN_RAW_BACKSLASH, NEXT_TOKEN_REAL, PARSE_IRP, PARSE_IRPC
	public	PERCENT_ARGUMENT, PUT_DECIMAL_DIGIT, PUT_DIGIT_CHAR, PUT_NUMBER_IN_RADIX
	public	PUT_RADIX_DIGIT, READ_QUEUED_SOURCE, READ_SOURCE_LINE, RESTART_LINE, REST_OF_LINE
	public	SET_SOURCE_LINE, SKIP_REST_OF_LINE, SKIP_TO_LINE_END, TEXT_ARGUMENT, TOKENS_RESET
	public	TOKEN_POSITION
	extrn	ADD_MACRO_LINE:near, ADD_MACRO_NAME:near, DEFINE_MACRO_WITH_BODY:near
	extrn	ERROR_REPORT:near, NEW_OPERAND:near, NEXT_TOKEN:near, OPERAND_VALUE:near
	extrn	PARSE_OPERAND:near, SYMBOL_DATA:near
SEG1	segment byte public 'CODE'
SEG1	ends
SEG2	segment byte public 'CODE'
	extrn	ADDRESS_HANDLE:far, ALLOC_HANDLE:far, BEGIN_QUEUED_TEXT:far, FAR_READ_CURRENT_LINE:far
	extrn	FAR_READ_SOURCE_LINE:far, FIND_OR_ADD_SYMBOL:far, HANDLE_ADDRESS:far, LIST_TEXT:far
	extrn	QUEUE_REPEAT_ITEM:far, QUEUE_TEXT_LINE:far, QUEUE_TEXT_PARAM:far
	extrn	SMALL_ADDRESS_HANDLE:far, SMALL_HANDLE_ADDRESS:far, START_IRP_TEXT:far
	extrn	START_MACRO_TEXT:far, START_PERCENT_TEXT:far, START_REPT_TEXT:far
	extrn	START_WHILE_TEXT:far
SEG2	ends
SEG3	segment byte public 'CODE'
SEG3	ends
	extrn	CHAR_CLASSES:abs, LEXER_FLAGS:abs, LINE_BUFFER:abs, LINE_FULLY_TOKENIZED:abs
	extrn	LINE_SCAN_POS:abs, LINE_STATUS_FLAGS:abs, MACRO_ARGS_LENGTH:abs, MACRO_BODY_BLOCK:abs
	extrn	MODEL_AND_LANGUAGE:abs, MODE_FLAGS:abs, NAME_BUFFER:abs, OPTION_FLAGS:abs
	extrn	PASS_FLAGS:abs, RADIX_AND_STACK_FLAGS:abs, RADIX_POWERS:abs, STORING_MACRO_BODY:abs
	extrn	TEXT_BUFFER:abs, TOKENS_END:abs
SEG1	segment byte public 'CODE'
	assume	cs:SEG1
; TOKENS_RESET: no tokens (TOKENS_END 0), the line not yet tokenized.
TOKENS_RESET:	xor	ax, ax
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al
	mov	word ptr ds:[TOKENS_END], ax
	ret
; MAKE_NUMBERED_NAME: the name "@" and the number AX in decimal (no leading zeros) built at
; NAME_BUFFER and looked up with FIND_OR_ADD_SYMBOL (DX the symbol, made when new; AX its token,
; SYM_TOKEN): the names of the anonymous @@ labels (ANON_LABEL_COUNTER).
MAKE_NUMBERED_NAME:	mov	di, NAME_BUFFER
	push	ss
	pop	es
	mov	cx, ax
	mov	al, '@'
	stosb
	mov	dx, 2710h
	mov	ah, '0'
	call	PUT_DECIMAL_DIGIT
	mov	dx, 3E8h
	call	PUT_DECIMAL_DIGIT
	mov	dx, 64h
	call	PUT_DECIMAL_DIGIT
	mov	dx, 0Ah
	call	PUT_DECIMAL_DIGIT
	mov	dx, 1
	mov	ah, 0FFh
	call	PUT_DECIMAL_DIGIT
	mov	cx, di
	mov	bx, NAME_BUFFER
	sub	cx, bx
	call	far ptr FIND_OR_ADD_SYMBOL
	ret
; PUT_DECIMAL_DIGIT: one decimal digit of CX, how often DX goes into it, written at ES:DI; CX the
; rest. A digit equal to AH is left out: AH is '0' until the first digit is written, then FFh.
PUT_DECIMAL_DIGIT:	mov	al, '0'-1
@@1:	inc	al
	sub	cx, dx
	jae	@@1
	add	cx, dx
	cmp	al, ah
	je	@@2
	stosb
	mov	ah, 0FFh
@@2:	ret
; REST_OF_LINE: the rest of the line as text (blanks before and after left off): BX its start, CX
; its length; carry set, CX 0, when nothing is left.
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
; COMMENT's first line, the delimiter), CX its length; LINE_SCAN_POS moved to the line's end. Called
; again for each following line while the delimiter is looked for.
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
; TEXT_ARGUMENT: a text argument after the blanks, carry clear with BX its start and CX its length:
; <text> (to the next >, a ";" or the line's end; LINE_SCAN_POS moved on past it), a text macro's
; name (its text copied to TEXT_BUFFER; CX 0 when the macro is undefined), or %expr
; (PERCENT_ARGUMENT's text at TEXT_BUFFER); a "\" before it joins the next line (CONTINUE_LINE).
; Anything else: carry set (an undefined name is marked UNDEF_FLAGS 2).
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
	ret
@@7:	pop	si
	push	word ptr ds:[LINE_SCAN_POS]
	call	NEXT_TOKEN_RAW
	pop	cx
	push	es
	push	bp
	jb	@@8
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
	stc
	ret
@@12:	cmp	al, KIND_TEXT_MACRO
	jne	@@8
	add	si, 2
	call	SYMBOL_DATA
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
	clc
	pop	bp
	pop	es
	ret
; FILE_NAME_TEXT: a file name in the line: after the blanks, the characters up to a blank, a comma,
; a ";" or the line's end (BX its start, CX its length, LINE_SCAN_POS moved past it); carry set when
; there are none.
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
NEXT_TOKEN_DOTTED	label	near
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
; COPY_REST_OF_LINE: the rest of the line, up to its carriage return or ";", copied to TEXT_BUFFER,
; its length in MACRO_ARGS_LENGTH; LINE_SCAN_POS moved to its end. WHILE keeps its expression so.
COPY_REST_OF_LINE:	push	si
	mov	si, word ptr ds:[LINE_SCAN_POS]
	call	SKIP_TO_LINE_END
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
; PARSE_IRP: IRP's list copied to TEXT_BUFFER, its length in MACRO_ARGS_LENGTH: in < > (nested; "!"
; keeps the next character; quoted strings whole), or up to a blank or the line's end; LINE_SCAN_POS
; is moved past it only in the < > form.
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
; BEGIN_QUEUED_SOURCE: start a text source named like the symbol AX (the statement or macro that
; makes it): QUEUE_BUFFER_LINE, MACRO_STORE_LINE and ADD_MACRO_ARG now put their lines and arguments
; there; READ_QUEUED_SOURCE or an EXPAND_ routine ends it.
BEGIN_QUEUED_SOURCE:	call	far ptr HANDLE_ADDRESS
	mov	cl, byte ptr es:[bp+SYM_NAME_LENGTH]
	xor	ch, ch
	les	di, dword ptr es:[bp+SYM_NAME]
	call	far ptr BEGIN_QUEUED_TEXT
	mov	byte ptr ds:[STORING_MACRO_BODY], 0
	ret
; BEGIN_MACRO_BODY: MACRO: the symbol ES:BP defined as a macro (DEFINE_MACRO_WITH_BODY);
; MACRO_STORE_LINE and ADD_MACRO_ARG now add to its data block (MACRO_BODY_BLOCK,
; STORING_MACRO_BODY).
BEGIN_MACRO_BODY:	call	DEFINE_MACRO_WITH_BODY
	mov	word ptr ds:[MACRO_BODY_BLOCK], bp
	mov	word ptr ds:[MACRO_BODY_BLOCK+2], es
	mov	byte ptr ds:[STORING_MACRO_BODY], 0FFh
	ret
; MACRO_STORE_LINE: keep the line at SI (up to its carriage return) in the macro being defined
; (ADD_MACRO_LINE), or in the queued text for REPT, WHILE, IRP and IRPC. A line that begins with
; ";;" after its blanks is left out; a ";;" later in a line is kept.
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
@@3:	cmp	byte ptr ds:[STORING_MACRO_BODY], 0
	je	@@4
	les	bp, dword ptr ds:[MACRO_BODY_BLOCK]
	jmp	ADD_MACRO_LINE
@@4:	push	ds
	pop	es
	mov	di, bx
	call	far ptr QUEUE_TEXT_LINE
@@5:	ret
; ADD_MACRO_ARG: add the dummy argument or LOCAL name AX, flags BL (MPARF_*), default text at DX, CX
; characters, to the macro being defined (ADD_MACRO_NAME) or to the queued text.
ADD_MACRO_ARG:	cmp	byte ptr ds:[STORING_MACRO_BODY], 0
	je	@@1
	les	bp, dword ptr ds:[MACRO_BODY_BLOCK]
	jmp	ADD_MACRO_NAME
@@1:	xchg	bx, dx
	call	far ptr QUEUE_TEXT_PARAM
	ret
; EXPAND_MACRO_CALL: the macro AX, data block ES:BP, called: its body's lines queued as a text
; source, then for each dummy argument its text read from the line (NEXT_MACRO_ARGUMENT; the rest of
; the line for MPARF_REST, or argument by argument with MPARF_VARARG) or its default, and none for a
; LOCAL name, and added to that source. An empty MPARF_REQUIRED argument is "Macro argument
; required". Then READ_QUEUED_SOURCE.
EXPAND_MACRO_CALL	label	near
	push	es
	push	bp
	call	BEGIN_QUEUED_SOURCE
	pop	bp
	pop	es
	push	es
	push	bp
	mov	cx, word ptr es:[bp+MAC_BODY]
@@2:	jcxz	@@5
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	cl, byte ptr es:[bp+MBODY_COUNT]
	xor	ch, ch
	mov	di, bp
	add	di, 4
@@3:	push	cx
	push	di
	push	es
	push	bp
	mov	ax, word ptr es:[di]
	call	far ptr SMALL_HANDLE_ADDRESS
	mov	cx, 0FFFFh
	push	di
	mov	al, CR
	repne scasb
	pop	di
	neg	cx
	call	far ptr QUEUE_TEXT_LINE
	pop	bp
	pop	es
	pop	di
	pop	cx
	add	di, 3
	loop	@@3
	mov	cx, word ptr es:[bp+MBODY_NEXT]
	jmp	@@2
@@4:	jmp	READ_QUEUED_SOURCE
@@5:	pop	bp
	pop	es
	mov	cx, word ptr es:[bp+MAC_PARAMS]
@@6:	jcxz	@@4
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	xor	cx, cx
	test	byte ptr es:[bp+MPARAM_FLAGS], MPARF_LOCAL
	jne	@@11
	test	byte ptr es:[bp+MPARAM_FLAGS], MPARF_REST
	je	@@9
	test	byte ptr es:[bp+MPARAM_FLAGS], MPARF_VARARG
	jne	@@7
	push	es
	push	bp
	call	REST_OF_LINE
	pop	bp
	pop	es
	mov	si, bx
	jmp	short @@11
@@7:	push	es
	push	bp
	mov	di, TEXT_BUFFER
	call	NEXT_MACRO_ARGUMENT
	jb	@@10
@@8:	mov	byte ptr [di], ','
	inc	di
	call	NEXT_MACRO_ARGUMENT
	jae	@@8
	dec	di
	jmp	short @@10
@@9:	push	es
	push	bp
	mov	di, TEXT_BUFFER
	call	NEXT_MACRO_ARGUMENT
@@10:	mov	si, TEXT_BUFFER
	sub	di, si
	mov	cx, di
	pop	bp
	pop	es
@@11:	and	cx, cx
	jne	@@13
	mov	ax, word ptr es:[bp+MPARAM_DEFAULT]
	mov	cx, word ptr es:[bp+MPARAM_DEFAULT_LENGTH]
	jcxz	@@12
	push	ds
	push	es
	push	cx
	call	far ptr SMALL_HANDLE_ADDRESS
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
@@12:	test	byte ptr es:[bp+MPARAM_FLAGS], MPARF_REQUIRED
	je	@@13
	push	cx
	mov	cx, E_MACRO_ARGUMENT_REQUIRED
	call	ERROR_REPORT
	pop	cx
@@13:	mov	ax, word ptr es:[bp+MPARAM_SYMBOL]
	mov	bx, si
	mov	dl, byte ptr es:[bp+MPARAM_FLAGS]
	push	es
	push	bp
	call	far ptr QUEUE_TEXT_PARAM
	pop	bp
	pop	es
	mov	cx, word ptr es:[bp+MPARAM_NEXT]
	jmp	@@6
; READ_QUEUED_SOURCE: end the text begun by BEGIN_QUEUED_SOURCE and read the source lines from it,
; once.
READ_QUEUED_SOURCE:	call	far ptr START_MACRO_TEXT
	ret
; EXPAND_PERCENT_LINE: READ_QUEUED_SOURCE for the line of the % directive (bit 40h of the source's
; kind).
EXPAND_PERCENT_LINE:	call	far ptr START_PERCENT_TEXT
	ret
; EXPAND_REPT: the same for REPT, the queued body read DX:BX times.
EXPAND_REPT:	mov	ax, bx
	call	far ptr START_REPT_TEXT
	ret
; EXPAND_WHILE: the same for WHILE, the body read as long as the expression that COPY_REST_OF_LINE
; kept in TEXT_BUFFER is not 0.
EXPAND_WHILE:	mov	si, TEXT_BUFFER
	mov	cx, word ptr ds:[MACRO_ARGS_LENGTH]
	call	far ptr START_WHILE_TEXT
	ret
; EXPAND_IRP: the same for IRP: its list in TEXT_BUFFER made again in LINE_BUFFER with "<" and ">"
; round each item (an item that begins with "<" or "!" as it is), then EXPAND_IRP_ITEMS.
EXPAND_IRP:	push	ss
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
@@5:	call	COPY_BRACKETED_ARGUMENT
	jmp	@@4
@@6:	mov	al, CR
	stosb
	jmp	EXPAND_IRP_ITEMS
; COPY_BRACKETED_ARGUMENT: the argument at SI (CX characters left) copied to DI with its < > kept,
; up to the comma after it.
COPY_BRACKETED_ARGUMENT:	jcxz	@@1
	xor	dl, dl
	call	ARG_COPY_TEXT
	jb	COPY_BRACKETED_ARGUMENT
@@1:	ret
; ARG_COPY_TEXT, ARG_COPY_DONE, ARG_COPY_CHAR, ARG_COPY_OPEN, ARG_COPY_CLOSE, ARG_COPY_CLOSED,
; ARG_COPY_QUOTED: an argument's text copied from SI to DI, CX characters at most, DL the depth of <
; > brackets: a comma at depth 0 ends it (not copied); "!" is copied with the character after it;
; "<" goes a level deeper; a ">" that closes the outermost bracket is copied and returns with carry
; set; a quoted string is copied whole. Carry clear at the comma or when CX runs out.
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
; ARG_COPY_OPEN_STORE: the rest of ARG_COPY_OPEN: on to ARG_COPY_LOOP to store the "<".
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
; characters, with one level of < > taken off (a stray > dropped), "!" kept with the character after
; it and quoted strings kept whole.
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
; EXPAND_IRPC: the same for IRPC: each character of its list in TEXT_BUFFER put in LINE_BUFFER as an
; argument (a "!" before it, a comma after; "<" and ">" left out), then EXPAND_IRP_ITEMS.
EXPAND_IRPC:	mov	si, TEXT_BUFFER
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
; EXPAND_IRP_ITEMS: each argument from LINE_SCAN_POS on (NEXT_MACRO_ARGUMENT) kept as an item of the
; queued source, which is then read once for each.
EXPAND_IRP_ITEMS:	mov	si, word ptr ds:[LINE_SCAN_POS]
	mov	bx, CHAR_CLASSES
@@1:	lodsb
	xlat
	test	al, 2
	jne	@@1
	test	al, 1
	jne	@@2
	mov	di, TEXT_BUFFER
	call	NEXT_MACRO_ARGUMENT
	mov	cx, di
	mov	bx, TEXT_BUFFER
	sub	cx, bx
	call	far ptr QUEUE_REPEAT_ITEM
	jmp	EXPAND_IRP_ITEMS
@@2:	call	far ptr START_IRP_TEXT
	ret
; NEXT_MACRO_ARGUMENT: the next argument of the line written at DI, DI moved past it, its outer < >
; taken off; LINE_SCAN_POS moved past it, the blanks and one comma. Carry when the line has ended.
NEXT_MACRO_ARGUMENT:	mov	si, word ptr ds:[LINE_SCAN_POS]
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
	cmp	al, '<'
	jne	@@3
	call	MACRO_ARGUMENT_BRACKETS
	lodsb
	cmp	al, '>'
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
; MACRO_ARGUMENT_BRACKETS: the inside of a < > argument at SI written at DI up to its ">": blanks,
; commas and ";" as they are, inner < > kept. A line that ends first ends it too.
MACRO_ARGUMENT_BRACKETS:	lodsb
	cmp	al, '<'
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
	jmp	MACRO_ARGUMENT_BRACKETS
@@3:	mov	byte ptr [di], al
	inc	di
	jmp	@@1
@@4:	mov	byte ptr [di], al
	inc	di
	call	MACRO_ARGUMENT_BRACKETS
	lodsb
	cmp	al, '>'
	jne	@@2
	mov	byte ptr [di], al
	inc	di
	jmp	MACRO_ARGUMENT_BRACKETS
@@5:	dec	si
	ret
; MACRO_ARGUMENT: a piece of an argument at SI written at DI, up to a blank, comma, ";", "<", ">" or
; the line's end: quoted strings whole, the character after "!" as it is, %expr by PERCENT_ARGUMENT.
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
; PERCENT_ARGUMENT: the text of a %expr argument (after the %, from LINE_SCAN_POS) written at DI, DI
; moved past it: a text macro's name gives its text (leading blanks dropped when MODEF_NOMASM51 is
; set); anything else is evaluated as an expression (PARSE_OPERAND, OPERAND_VALUE) and its value
; written as a number in the current radix (no leading zeros; a 0 before a first digit that is a
; letter); then LINE_SCAN_POS is moved on to the next blank, comma, ";" or the line's end.
PERCENT_ARGUMENT:	push	es
	push	bx
	push	di
	call	NEXT_TOKEN_RAW
	jb	@@5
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
	mov	ax, word ptr es:[bp+TEXT_HANDLE]
	mov	cx, word ptr es:[bp+TEXT_LENGTH]
	call	far ptr SMALL_HANDLE_ADDRESS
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
	call	PUT_NUMBER_IN_RADIX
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
; PUT_NUMBER_IN_RADIX: CX:AX written at DI in the current radix (RADIX_POWERS), without leading
; zeros, a 0 before a first digit that is a letter.
PUT_NUMBER_IN_RADIX:	mov	bl, byte ptr ds:[RADIX_AND_STACK_FLAGS]
	and	bl, RSF_RADIX
	xor	bh, bh
	shl	bx, 1
	mov	bx, word ptr [bx+RADIX_POWERS]
	xor	dl, dl
@@1:	call	PUT_RADIX_DIGIT
	add	bx, 4
	cmp	word ptr [bx], 1
	jne	@@1
	cmp	word ptr [bx+2], 0
	jne	@@1
	mov	dh, al
	jmp	short PUT_DIGIT_CHAR
; PUT_RADIX_DIGIT: how often the power at BX goes into CX:AX written as a digit (PUT_DIGIT_CHAR);
; CX:AX the rest. DL is 0 until a digit is written, then FFh: a leading 0 is left out.
PUT_RADIX_DIGIT:	mov	dh, 0FFh
@@1:	inc	dh
	sub	ax, word ptr [bx]
	sbb	cx, word ptr [bx+2]
	jae	@@1
	add	ax, word ptr [bx]
	adc	cx, word ptr [bx+2]
	cmp	dl, dh
	jne	PUT_DIGIT_CHAR
	ret
; PUT_DIGIT_CHAR: the digit DH (0 to 15) written at DI, a 0 before it when it is a letter and the
; first digit (DL 0).
PUT_DIGIT_CHAR:	cmp	dh, 0Ah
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
	call	SKIP_TO_LINE_END
	pop	si
	ret
; SKIP_TO_LINE_END: SI moved past the line's carriage return or ";" (quoted strings skipped whole; a
; "\" joins the next line, CONTINUE_LINE).
SKIP_TO_LINE_END:	mov	bx, CHAR_CLASSES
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
	jmp	SKIP_TO_LINE_END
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
SEG1	ends
	end
