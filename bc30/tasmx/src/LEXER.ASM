; LEXER.ASM: the lexer. NEXT_TOKEN gives the next token of the line as a symbol; the LEX_ routines
; take a token by its first character, with short cuts for the registers and a few words, and
; HASH_LOOKUP finds or makes its symbol. A text macro or alias is replaced here (EXPAND_TEXT_MACRO).
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286p
	locals
	jumps
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	CHECK_RESERVED_WORD, ERROR_SYMBOL_KIND, EXPAND_TEXT_MACRO, FAR_HASH_LOOKUP
	public	FAR_NEW_SYMBOL, HASH_LOOKUP, HASH_NEW_ENTRY, HASH_NEXT_BUCKET, HASH_NEXT_ENTRY
	public	HASH_TOKEN_DONE, LEX_BACKSLASH, LEX_BACK_ONE, LEX_BH, LEX_BL, LEX_BP, LEX_BX, LEX_CH
	public	LEX_CH_TO_LEX_NAME, LEX_CL, LEX_CMP, LEX_CS, LEX_CX, LEX_DH, LEX_DI, LEX_DIGITS
	public	LEX_DIGITS_NEXT, LEX_DI_TO_LEX_NAME, LEX_DI_TO_LEX_NOT_FAST, LEX_DL, LEX_DOT, LEX_DS
	public	LEX_DX, LEX_D_NOT_FAST, LEX_END_OF_LINE, LEX_EXPONENT, LEX_FAST_NAME, LEX_FRACTION
	public	LEX_HASH_LOOKUP, LEX_LETTER_A, LEX_LETTER_B, LEX_LETTER_C
	public	LEX_LETTER_C_TO_LEX_NOT_FAST, LEX_LETTER_D, LEX_LETTER_E, LEX_LETTER_E_TO_LEX_NAME
	public	LEX_LETTER_E_TO_LEX_NOT_FAST, LEX_LETTER_J, LEX_LETTER_M, LEX_LETTER_M_TO_LEX_NAME
	public	LEX_LETTER_M_TO_LEX_NOT_FAST, LEX_LETTER_P, LEX_LETTER_S, LEX_LOOKUP, LEX_NAME
	public	LEX_NAME_CHARS, LEX_NAME_END, LEX_NAME_MORE, LEX_NAME_SCOPE, LEX_NAME_TO_REHASH_NAME
	public	LEX_NEXT, LEX_NOT_FAST, LEX_NUMBER, LEX_PUNCTUATION, LEX_STRING, LEX_UPPER_A
	public	LEX_UPPER_B, LEX_UPPER_C, LEX_UPPER_D, LEX_UPPER_E, LEX_UPPER_J, LEX_UPPER_M
	public	LEX_UPPER_P, LEX_UPPER_S, NEW_SYMBOL, NEXT_TOKEN, NEXT_TOKEN_AGAIN, NEXT_TOKEN_NONE
	public	NOTE_PASS_DEPENDENT, REHASH_NAME, RESTORE_LINE_TEXT, SAVE_LINE_TEXT, TOKEN_ALIAS
	public	TOKEN_ALIAS_IF, TOKEN_SYMBOL, TOKEN_SYMBOL_DONE, TOKEN_TEXT_MACRO, TOKEN_TEXT_MACRO_IF
	extrn	CONTINUE_LINE:near, ERROR_REPORT:near, SYMBOL_DATA:near, XREF_NOTE_USE:near
SEG1	segment byte public 'CODE'
SEG1	ends
SEG2	segment byte public 'CODE'
	extrn	ADDRESS_HANDLE:far, ALLOC_BLOCK:far, ALLOC_HANDLE:far, HANDLE_ADDRESS:far
	extrn	SMALL_HANDLE_ADDRESS:far
SEG2	ends
SEG3	segment byte public 'CODE'
SEG3	ends
	extrn	ANOTHER_PASS_NEEDED:abs, CHAR_CLASSES:abs, FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs
	extrn	HASH_SLOTS_LEFT:abs, HASH_SLOT_MASK:abs, HASH_TABLE_SEG:abs, HEAP_SEGMENTS:abs
	extrn	KW_DB:abs, KW_DD:abs, KW_DW:abs, LEXER_FLAGS:abs, LEX_CHAR_HANDLERS:abs
	extrn	LINE_BUFFER:abs, LINE_FULLY_TOKENIZED:abs, LINE_SCAN_POS:abs, LINE_STATUS_FLAGS:abs
	extrn	LOCAL_PREFIX:abs, LOCAL_SCOPE_PROC:abs, MACRO_ARGS_LENGTH:abs, MODE_FLAGS:abs
	extrn	NAME_BUFFER:abs, OPTION_FLAGS:abs, PASSES_LEFT:abs, PASS_FLAGS:abs
	extrn	REGISTER_SYMBOLS:abs, REG_AH:abs, REG_AX:abs, REG_BH:abs, REG_BL:abs, REG_BP:abs
	extrn	REG_BX:abs, REG_CH:abs, REG_CL:abs, REG_CS:abs, REG_CX:abs, REG_DH:abs, REG_DI:abs
	extrn	REG_DL:abs, REG_DS:abs, REG_DX:abs, REG_EBP:abs, REG_EBX:abs, REG_ECX:abs, REG_ES:abs
	extrn	REG_SI:abs, REG_SP:abs, REG_SS:abs, SIGNIFICANT_LENGTH:abs, SIGNIFICANT_NAME_END:abs
	extrn	SYMBOL_ADD:abs, SYMBOL_CALL:abs, SYMBOL_CMP:abs, SYMBOL_JMP:abs, SYMBOL_MOV:abs
	extrn	SYMBOL_POOL_LEFT:abs, SYMBOL_POOL_NEXT:abs, SYMBOL_POP:abs, SYMBOL_PUSH:abs
	extrn	SYMBOL_SUB:abs, TEXT_MACROS_LEFT:abs, TOKENS_END:abs, TOKEN_TABLE:abs
	extrn	WARNING_FLAGS:abs
SEG1	segment byte public 'CODE'
	assume	cs:SEG1
; NEXT_TOKEN: the token at index SI of the line's tokens (TOKEN_TABLE, up to TOKENS_END); when they
; are used up and the line is not all tokenized (LINE_FULLY_TOKENIZED) the lexer (LEX_NEXT) makes
; the next one from LINE_SCAN_POS. Carry set at the end of the line; else carry clear, DX the token
; (a symbol, or a character when DH is 0) and AX the symbol's SYM_TOKEN or the character. A text
; macro or alias is replaced (TOKEN_TEXT_MACRO, TOKEN_ALIAS) unless LEXF_RAW is set, at most 1000
; text macros for one token (TEXT_MACROS_LEFT).
NEXT_TOKEN:	mov	word ptr ds:[TEXT_MACROS_LEFT], 1000
; NEXT_TOKEN_AGAIN: NEXT_TOKEN after a text macro was put in, the count of them going on.
NEXT_TOKEN_AGAIN:	cmp	si, word ptr ds:[TOKENS_END]
	jae	@@5
	mov	dx, word ptr [si+TOKEN_TABLE]
	and	dh, dh
	je	@@2
	push	es
	push	bp
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	mov	al, byte ptr es:[bp+SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_TEXT_MACRO
	je	@@3
	cmp	al, KIND_ALIAS
	je	@@4
@@1:	mov	ax, word ptr es:[bp+SYM_TOKEN]
	pop	bp
	pop	es
	clc
	ret
@@2:	mov	ax, dx
	ret
@@3:	test	byte ptr ss:[LEXER_FLAGS], LEXF_RAW
	jne	@@1
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	push	ss
	pop	ds
	jmp	TOKEN_TEXT_MACRO
@@4:	test	byte ptr ss:[LEXER_FLAGS], LEXF_RAW
	jne	@@1
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	push	ss
	pop	ds
	jmp	TOKEN_ALIAS
@@5:	cmp	byte ptr ds:[LINE_FULLY_TOKENIZED], 0
	jne	NEXT_TOKEN_NONE
	mov	di, si
	mov	si, word ptr ds:[LINE_SCAN_POS]
; LEX_NEXT: the lexer: the next character of the line (SI) picks its handler from LEX_CHAR_HANDLERS,
; one word per character (blanks and controls come back here).
LEX_NEXT:	lodsb
	xor	ah, ah
	mov	bx, ax
	shl	bx, 1
	jmp	word ptr [bx+LEX_CHAR_HANDLERS]
; LEX_END_OF_LINE, NEXT_TOKEN_NONE: a carriage return or ";" ends the line's tokens: carry set.
LEX_END_OF_LINE:	dec	si
	mov	word ptr ds:[LINE_SCAN_POS], si
	mov	si, di
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0FFh
NEXT_TOKEN_NONE:	stc
	ret
; LEX_PUNCTUATION: a punctuation character is a token by itself (stored at TOKEN_TABLE on).
LEX_PUNCTUATION:	mov	dx, ax
	mov	word ptr ds:[LINE_SCAN_POS], si
	mov	si, di
	mov	word ptr [si+TOKEN_TABLE], ax
	add	word ptr ds:[TOKENS_END], 2
	ret
; LEX_BACKSLASH: a "\" is a punctuation token (LEX_PUNCTUATION) when LEXF_BACKSLASH (8) is set,
; which STORE_TEXT_MACRO does while it tokenizes a text macro's text (LEXF_RAW+LEXF_BACKSLASH at
; STORE_TEXT_MACRO (*1)) and NEXT_TOKEN_RAW_BACKSLASH does for one token (NEXT_TOKEN_RAW_BACKSLASH;
; called by DIR_PCT and the macro body readers in DIRECTIV.ASM); otherwise it continues the line
; (CONTINUE_LINE reads the next line onto this one) and lexing goes on at LEX_NEXT.
LEX_BACKSLASH:	test	byte ptr ds:[LEXER_FLAGS], LEXF_BACKSLASH
	jne	LEX_PUNCTUATION
	dec	si
	push	si
	push	di
	push	es
	push	bp
	call	CONTINUE_LINE
	pop	bp
	pop	es
	pop	di
	pop	si
	jmp	LEX_NEXT
; LEX_DOT: a ".". In Ideal mode (MODEF_IDEAL), or when no name character or digit follows, the
; one-character name "." (looked up through LEX_NAME_END). Followed by a digit with reals allowed
; (LEXF_REAL), a real number 0.ddd (LEX_FRACTION). Otherwise ".name" is lexed as one name
; (LEX_NAME), kept when LEXF_DOTTED_NAME is set (NEXT_TOKEN_RAW) or the name or its SYM_TOKEN symbol
; is defined (kind not 0) or the name is declared GLOBAL (UNDEF_FLAGS 40h); else its token is taken
; back and "." is lexed alone, the name after it coming as the next token.
LEX_DOT:	dec	si
	push	es
	push	bp
	mov	bx, CHAR_CLASSES
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@2
	mov	al, byte ptr [si+1]
	xlat
	test	al, 90h
	je	@@2
	test	al, 10h
	je	@@1
	test	byte ptr ds:[LEXER_FLAGS], LEXF_REAL
	je	@@1
	push	ss
	pop	es
	mov	di, NAME_BUFFER
	mov	cl, 5
	mov	ax, '0'
	stosb
	mov	bp, ax
	mov	al, '.'
	jmp	LEX_FRACTION
@@1:	push	si
	lodsb
	call	LEX_NAME
	pop	di
	test	byte ptr ds:[LEXER_FLAGS], LEXF_DOTTED_NAME
	jne	@@3
	push	ax
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	test	byte ptr es:[bp+SYM_KIND], KIND_MASK
	jne	@@3
	test	byte ptr es:[bp+UNDEF_FLAGS], 40h
	jne	@@3
	call	far ptr HANDLE_ADDRESS
	test	byte ptr es:[bp+SYM_KIND], KIND_MASK
	jne	@@3
	mov	si, di
	mov	word ptr ds:[LINE_SCAN_POS], si
	sub	word ptr ds:[TOKENS_END], 2
@@2:	inc	si
	mov	di, NAME_BUFFER
	push	ss
	pop	es
	mov	ax, '.'
	stosb
	mov	bp, ax
	jmp	LEX_NAME_END
@@3:	pop	bp
	pop	es
	clc
	ret
; LEX_STRING: a quoted string, to NAME_BUFFER, hashed as it is copied.
LEX_STRING:	push	es
	push	bp
	push	ss
	pop	es
	mov	di, NAME_BUFFER
	xor	bp, bp
	stosb
	mov	cl, 5
	mov	ch, al
@@1:	lodsb
	cmp	al, CR
	je	@@2
	stosb
	cbw
	rol	bp, cl
	xor	bp, ax
	cmp	al, ch
	jne	@@1
	lodsb
	cmp	al, ch
	jne	@@2
	stosb
	jmp	@@1
@@2:	dec	si
	jmp	short LEX_LOOKUP
; LEX_NUMBER: a number (with a fraction or exponent, a real), to NAME_BUFFER.
LEX_NUMBER:	push	es
	push	bp
	push	ss
	pop	es
	mov	bx, CHAR_CLASSES
	mov	di, NAME_BUFFER
	xor	bp, bp
	mov	cl, 5
	call	LEX_DIGITS
	cmp	al, '.'
	je	LEX_FRACTION
	test	byte ptr ds:[LEXER_FLAGS], LEXF_REAL
	je	@@1
	cmp	al, 'E'
	je	@@2
	cmp	al, 'e'
	je	@@2
@@1:	call	LEX_NAME_CHARS
	jmp	short LEX_LOOKUP
@@2:	mov	al, '.'
	stosb
	rol	bp, cl
	add	bp, 2Eh
	call	LEX_EXPONENT
@@3:	lodsb
	xlat
	test	al, 2
	jne	@@3
	dec	si
	test	al, 1
	jne	LEX_LOOKUP
	cmp	byte ptr [si], ','
	je	LEX_LOOKUP
	and	byte ptr ds:[LEXER_FLAGS], not LEXF_REAL
	mov	si, word ptr ds:[TOKENS_END]
	pop	bp
	pop	es
	jmp	NEXT_TOKEN_AGAIN
; LEX_FRACTION: the digits after a number's ".", then its exponent.
LEX_FRACTION:	inc	si
	call	LEX_DIGITS
	call	LEX_EXPONENT
; LEX_LOOKUP: the number or quoted string at NAME_BUFFER (up to DI, cut at 255 bytes; its hash in
; BP) looked up in the symbol hash table; when it is not there, a new symbol of kind KIND_DIGIT_NAME
; is made for it (fatal error 0Bh when the table is full); on to HASH_TOKEN_DONE with DX the symbol.
LEX_LOOKUP:	mov	word ptr ds:[LINE_SCAN_POS], si
	cmp	di, NAME_BUFFER+0FFh
	jae	@@3
@@1:	mov	si, NAME_BUFFER
	shl	bp, 1
@@2:	mov	es, word ptr ds:[HASH_TABLE_SEG]
	and	bp, word ptr ds:[HASH_SLOT_MASK]
	mov	cx, word ptr es:[bp]
	jcxz	@@6
	push	cx
	push	bp
	push	bx
	mov	bx, cx
	rol	bx, 4
	mov	bp, bx
	and	bp, -10h
	and	bx, 0Fh
	shl	bx, 1
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]
	pop	bx
	mov	cx, di
	sub	cx, si
	cmp	cl, byte ptr es:[bp+SYM_NAME_LENGTH]
	jne	@@5
	cmp	word ptr es:[bp+SYM_SCOPE], 0
	jne	@@5
	mov	ax, si
	mov	bx, di
	les	di, dword ptr es:[bp+SYM_NAME]
	push	cx
	shr	cx, 1
	repe cmpsw
	pop	cx
	jne	@@4
	and	cx, 1
	repe cmpsb
	jne	@@4
	pop	bp
	pop	ax
	mov	dx, ax
	jmp	HASH_TOKEN_DONE
@@3:	mov	di, NAME_BUFFER+0FFh
	jmp	@@1
@@4:	mov	si, ax
	mov	di, bx
@@5:	pop	bp
	pop	cx
	add	bp, 16h
	jmp	@@2
@@6:	cmp	word ptr ds:[SYMBOL_POOL_LEFT], 0
	jne	@@7
	mov	ax, 2
	mov	cx, 200h
	call	far ptr ALLOC_BLOCK
	mov	word ptr ds:[SYMBOL_POOL_LEFT], cx
	mov	word ptr ds:[SYMBOL_POOL_NEXT], ax
@@7:	mov	ax, word ptr ds:[SYMBOL_POOL_NEXT]
	add	word ptr ds:[SYMBOL_POOL_NEXT], 2
	sub	word ptr ds:[SYMBOL_POOL_LEFT], 2
	mov	word ptr es:[bp], ax
	push	bx
	mov	bx, ax
	rol	bx, 4
	mov	bp, bx
	and	bp, -10h
	and	bx, 0Fh
	shl	bx, 1
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]
	pop	bx
	push	es
	push	bp
	xor	ax, ax
	mov	byte ptr es:[bp+SYM_KIND], KIND_DIGIT_NAME
	mov	word ptr es:[bp+SYM_SCOPE], ax
	mov	word ptr es:[bp+SYM_DEBUG_TYPE], ax
	mov	cx, di
	sub	cx, si
	mov	ax, cx
	mov	byte ptr es:[bp+SYM_NAME_LENGTH], al
	call	far ptr ALLOC_HANDLE
	mov	dx, di
	inc	cx
	shr	cx, 1
	rep movsw
	mov	cx, es
	pop	bp
	pop	es
	mov	word ptr es:[bp+SYM_NAME_HANDLE], ax
	mov	word ptr es:[bp+SYM_NAME], dx
	mov	word ptr es:[bp+SYM_NAME_SEG], cx
	dec	word ptr ds:[HASH_SLOTS_LEFT]
	je	@@8
	call	far ptr ADDRESS_HANDLE
	mov	dx, ax
	mov	word ptr es:[bp+SYM_TOKEN], ax
	jmp	HASH_TOKEN_DONE
@@8:	mov	byte ptr ds:[FATAL_ERROR_CODE], 0Bh
	stc
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf
; LEX_NAME_CHARS: copy a name's characters (upper case, by the character classes at CHAR_CLASSES),
; hashing them.
LEX_NAME_CHARS:	lodsb
	mov	ah, al
	xlat
	test	al, 90h
	je	@@1
	and	al, 20h
	xchg	al, ah
	sub	al, ah
	cbw
	stosb
	rol	bp, cl
	xor	bp, ax
	jmp	LEX_NAME_CHARS
@@1:	dec	si
	ret
; LEX_EXPONENT: an exponent ("E", a sign, digits) after a real number.
LEX_EXPONENT:	lodsb
	cmp	al, 'E'
	je	@@1
	cmp	al, 'e'
	je	@@1
	dec	si
	ret
@@1:	mov	al, 'E'
	stosb
	lodsb
	cmp	al, '-'
	je	LEX_DIGITS
	cmp	al, '+'
	je	LEX_DIGITS
; LEX_DIGITS_NEXT, LEX_DIGITS: copy and hash digits while they last.
LEX_DIGITS_NEXT:	mov	ah, al
	xlat
	test	al, 10h
	xchg	al, ah
	je	LEX_BACK_ONE
LEX_DIGITS:	stosb
	cbw
	rol	bp, cl
	xor	bp, ax
	lodsb
	jmp	LEX_DIGITS_NEXT
; LEX_BACK_ONE: step SI back over the character just read (the end of a number's digits).
LEX_BACK_ONE:	dec	si
	ret
; LEX_LETTER_A, LEX_LETTER_B, LEX_LETTER_C, LEX_LETTER_D, LEX_LETTER_E, LEX_LETTER_J, LEX_LETTER_M,
; LEX_LETTER_P, LEX_LETTER_S: fast paths for the names that begin with these letters most often:
; registers (AL, AX, CX, CS, DS, ...) and MOV, JMP, CMP, PUSH, POP; each goes to LEX_FAST_NAME with
; its symbol, or to LEX_NAME for any other name. LEX_LETTER_x is the lower case letter's entry in
; LEX_CHAR_HANDLERS: with OPTF_CASE_ALL set it goes to LEX_NAME; the upper case letter enters at
; LEX_UPPER_x, past that test.
LEX_LETTER_A:	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@6
; LEX_UPPER_A: the lexer's fast path for a name that begins with "A": AX, AL, AH, ADD.
LEX_UPPER_A	label	near
	mov	cx, si
	lodsb
	cmp	al, 'X'
	je	@@3
	cmp	al, 'L'
	je	@@4
	cmp	al, 'H'
	je	@@5
	cmp	al, 'D'
	je	@@1
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@7
	cmp	al, 'x'
	je	@@3
	cmp	al, 'l'
	je	@@4
	cmp	al, 'h'
	je	@@5
	cmp	al, 'd'
	jne	@@7
@@1:	lodsb
	cmp	al, 'D'
	je	@@2
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@7
	cmp	al, 'd'
	jne	@@7
@@2:	mov	dx, word ptr ds:[SYMBOL_ADD]	; "ADD"
	jmp	LEX_FAST_NAME
@@3:	mov	dx, word ptr ds:[REG_AX]	; "AX"
	jmp	LEX_FAST_NAME
@@4:	mov	dx, word ptr ds:[REGISTER_SYMBOLS]	; "AL"
	jmp	LEX_FAST_NAME
@@5:	mov	dx, word ptr ds:[REG_AH]	; "AH"
	jmp	LEX_FAST_NAME
@@6:	jmp	LEX_NAME
@@7:	jmp	LEX_NOT_FAST
LEX_LETTER_B	label	near
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@6
; LEX_UPPER_B: the lexer's fast path for a name that begins with "B": BX, BP, BL, BH.
LEX_UPPER_B	label	near
	mov	cx, si
	lodsb
	cmp	al, 'X'
	je	LEX_BX
	cmp	al, 'P'
	je	LEX_BP
	cmp	al, 'L'
	je	LEX_BL
	cmp	al, 'H'
	je	LEX_BH
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@7
	cmp	al, 'x'
	je	LEX_BX
	cmp	al, 'p'
	je	LEX_BP
	cmp	al, 'l'
	je	LEX_BL
	cmp	al, 'h'
	jne	@@7
; LEX_BH: the lexer's fast path for BH.
LEX_BH:	mov	dx, word ptr ds:[REG_BH]	; "BH"
	jmp	LEX_FAST_NAME
; LEX_BL, LEX_BP, LEX_BX: the lexer's fast paths for BL, BP and BX.
LEX_BL:	mov	dx, word ptr ds:[REG_BL]	; "BL"
	jmp	LEX_FAST_NAME
LEX_BP:	mov	dx, word ptr ds:[REG_BP]	; "BP"
	jmp	LEX_FAST_NAME
LEX_BX:	mov	dx, word ptr ds:[REG_BX]	; "BX"
	jmp	LEX_FAST_NAME
; LEX_CMP: the lexer's fast path for CMP, after "CM".
LEX_CMP:	lodsb
	cmp	al, 'P'
	je	@@1
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST
	cmp	al, 'p'
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST
@@1:	mov	dx, word ptr ds:[SYMBOL_CMP]	; "CMP"
	jmp	LEX_FAST_NAME
LEX_LETTER_C:	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@4
; LEX_UPPER_C: the lexer's fast path for a name that begins with "C": CX, CL, CH, CS, CMP, CALL.
LEX_UPPER_C	label	near
	mov	cx, si
	lodsb
	cmp	al, 'X'
	je	LEX_CX
	cmp	al, 'L'
	je	LEX_CL
	cmp	al, 'H'
	je	LEX_CH
	cmp	al, 'M'
	je	LEX_CMP
	cmp	al, 'S'
	je	LEX_CS
	cmp	al, 'A'
	je	@@1
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST
	cmp	al, 'x'
	je	LEX_CX
	cmp	al, 'l'
	je	LEX_CL
	cmp	al, 'h'
	je	LEX_CH
	cmp	al, 'm'
	je	LEX_CMP
	cmp	al, 's'
	je	LEX_CS
	cmp	al, 'a'
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST
@@1:	lodsb
	cmp	al, 'L'
	je	@@2
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST
	cmp	al, 'l'
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST
@@2:	lodsb
	cmp	al, 'L'
	je	@@3
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST
	cmp	al, 'l'
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST
@@3:	mov	dx, word ptr ds:[SYMBOL_CALL]	; "CALL"
	jmp	LEX_FAST_NAME
@@4:	jmp	LEX_NAME
; LEX_LETTER_C_TO_LEX_NOT_FAST: go on at LEX_NOT_FAST: a jump island placed after LEX_LETTER_C.
LEX_LETTER_C_TO_LEX_NOT_FAST:	jmp	LEX_NOT_FAST
; LEX_CS: the lexer's fast path for CS.
LEX_CS:	mov	dx, word ptr ds:[REG_CS]	; "CS"
	jmp	LEX_FAST_NAME
; LEX_CX: the lexer's fast path for CX.
LEX_CX:	mov	dx, word ptr ds:[REG_CX]	; "CX"
	jmp	LEX_FAST_NAME
; LEX_CL: the lexer's fast path for CL.
LEX_CL:	mov	dx, word ptr ds:[REG_CL]	; "CL"
	jmp	LEX_FAST_NAME
; LEX_CH: the lexer's fast path for CH.
LEX_CH:	mov	dx, word ptr ds:[REG_CH]	; "CH"
	jmp	LEX_FAST_NAME
; LEX_CH_TO_LEX_NAME: go on at LEX_NAME: a jump island placed after LEX_CH.
LEX_CH_TO_LEX_NAME:	jmp	LEX_NAME
LEX_LETTER_D:	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_CH_TO_LEX_NAME
; LEX_UPPER_D: the lexer's fast path for a name that begins with "D": DX, DI, DL, DH, DS, DW, DB,
; DD.
LEX_UPPER_D:	mov	cx, si
	lodsb
	cmp	al, 'X'
	je	LEX_DX
	cmp	al, 'I'
	je	LEX_DI
	cmp	al, 'L'
	je	LEX_DL
	cmp	al, 'H'
	je	LEX_DH
	cmp	al, 'S'
	je	LEX_DS
	cmp	al, 'W'
	je	@@3
	cmp	al, 'B'
	je	@@2
	cmp	al, 'D'
	je	@@1
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_D_NOT_FAST
	cmp	al, 'x'
	je	LEX_DX
	cmp	al, 'i'
	je	LEX_DI
	cmp	al, 'l'
	je	LEX_DL
	cmp	al, 'h'
	je	LEX_DH
	cmp	al, 's'
	je	LEX_DS
	cmp	al, 'w'
	je	@@3
	cmp	al, 'b'
	je	@@2
	cmp	al, 'd'
	jne	LEX_D_NOT_FAST
@@1:	mov	dx, word ptr ds:[KW_DD]	; "DD"
	jmp	LEX_FAST_NAME
@@2:	mov	dx, word ptr ds:[KW_DB]	; "DB"
	jmp	LEX_FAST_NAME
@@3:	mov	dx, word ptr ds:[KW_DW]	; "DW"
	jmp	LEX_FAST_NAME
; LEX_DS: the lexer's fast path for DS.
LEX_DS:	mov	dx, word ptr ds:[REG_DS]	; "DS"
	jmp	LEX_FAST_NAME
; LEX_DX: the lexer's fast path for DX.
LEX_DX:	mov	dx, word ptr ds:[REG_DX]	; "DX"
	jmp	LEX_FAST_NAME
; LEX_DL: the lexer's fast path for DL.
LEX_DL:	mov	dx, word ptr ds:[REG_DL]	; "DL"
	jmp	LEX_FAST_NAME
; LEX_DH: the lexer's fast path for DH.
LEX_DH:	mov	dx, word ptr ds:[REG_DH]	; "DH"
	jmp	LEX_FAST_NAME
; LEX_DI: the lexer's fast path for DI.
LEX_DI:	mov	dx, word ptr ds:[REG_DI]	; "DI"
	jmp	LEX_FAST_NAME
; LEX_D_NOT_FAST: a jump island on to LEX_NOT_FAST for the D names' fast path.
LEX_D_NOT_FAST:	jmp	LEX_NOT_FAST
; Dead code up to LEX_DI_TO_LEX_NAME: fast paths for EBP, EBX and ECX that nothing jumps to.
	lodsb
	cmp	al, 'X'
	je	@@2
	cmp	al, 'P'
	je	@@1
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_DI_TO_LEX_NOT_FAST
	cmp	al, 'x'
	je	@@2
	cmp	al, 'p'
	jne	LEX_DI_TO_LEX_NOT_FAST
@@1:	mov	dx, word ptr ds:[REG_EBP]	; "EBP"
	jmp	LEX_FAST_NAME
@@2:	mov	dx, word ptr ds:[REG_EBX]	; "EBX"
	jmp	LEX_FAST_NAME
	lodsb
	cmp	al, 'X'
	je	@@3
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_DI_TO_LEX_NOT_FAST
	cmp	al, 'x'
	jne	LEX_DI_TO_LEX_NOT_FAST
@@3:	mov	dx, word ptr ds:[REG_ECX]	; "ECX"
	jmp	LEX_FAST_NAME
; LEX_DI_TO_LEX_NAME: go on at LEX_NAME: a jump island placed after LEX_DI.
LEX_DI_TO_LEX_NAME:	jmp	LEX_NAME
; LEX_DI_TO_LEX_NOT_FAST: go on at LEX_NOT_FAST: a jump island placed after LEX_DI.
LEX_DI_TO_LEX_NOT_FAST:	jmp	LEX_NOT_FAST
LEX_LETTER_E:	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_DI_TO_LEX_NAME
; LEX_UPPER_E: the lexer's fast path for a name that begins with "E": only ES:BP.
LEX_UPPER_E:	mov	cx, si
	lodsb
	cmp	al, 'S'
	je	@@1
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_DI_TO_LEX_NOT_FAST
	cmp	al, 's'
	jne	LEX_DI_TO_LEX_NOT_FAST
@@1:	mov	dx, word ptr ds:[REG_ES]	; "ES"
	jmp	LEX_FAST_NAME
; LEX_LETTER_E_TO_LEX_NOT_FAST: go on at LEX_NOT_FAST: a jump island placed after LEX_LETTER_E.
LEX_LETTER_E_TO_LEX_NOT_FAST:	jmp	LEX_NOT_FAST
; LEX_LETTER_E_TO_LEX_NAME: go on at LEX_NAME: a jump island placed after LEX_LETTER_E.
LEX_LETTER_E_TO_LEX_NAME:	jmp	LEX_NAME
LEX_LETTER_J:	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_E_TO_LEX_NAME
; LEX_UPPER_J: the lexer's fast path for a name that begins with "J": only JMP.
LEX_UPPER_J:	mov	cx, si
	lodsb
	cmp	al, 'M'
	je	@@1
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_E_TO_LEX_NOT_FAST
	cmp	al, 'm'
	jne	LEX_LETTER_E_TO_LEX_NOT_FAST
@@1:	lodsb
	cmp	al, 'P'
	je	@@2
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_E_TO_LEX_NOT_FAST
	cmp	al, 'p'
	jne	LEX_LETTER_E_TO_LEX_NOT_FAST
@@2:	mov	dx, word ptr ds:[SYMBOL_JMP]	; "JMP"
	jmp	LEX_FAST_NAME
LEX_LETTER_M:	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_M_TO_LEX_NAME
; LEX_UPPER_M: the lexer's fast path for a name that begins with "M": only MOV.
LEX_UPPER_M:	mov	cx, si
	lodsb
	cmp	al, 'O'
	je	@@1
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST
	cmp	al, 'o'
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST
@@1:	lodsb
	cmp	al, 'V'
	je	@@2
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST
	cmp	al, 'v'
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST
@@2:	mov	dx, word ptr ds:[SYMBOL_MOV]	; "MOV"
	jmp	LEX_FAST_NAME
; LEX_LETTER_M_TO_LEX_NOT_FAST: go on at LEX_NOT_FAST: a jump island placed after LEX_LETTER_M.
LEX_LETTER_M_TO_LEX_NOT_FAST:	jmp	LEX_NOT_FAST
; LEX_LETTER_M_TO_LEX_NAME: go on at LEX_NAME: a jump island placed after LEX_LETTER_M.
LEX_LETTER_M_TO_LEX_NAME:	jmp	LEX_NAME
LEX_LETTER_P:	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@4
; LEX_UPPER_P: the lexer's fast path for a name that begins with "P": PUSH, POP.
LEX_UPPER_P	label	near
	mov	cx, si
	lodsb
	cmp	al, 'U'
	je	@@5
	cmp	al, 'O'
	je	@@1
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@3
	cmp	al, 'u'
	je	@@5
	cmp	al, 'o'
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST
@@1:	lodsb
	cmp	al, 'P'
	je	@@2
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@3
	cmp	al, 'p'
	jne	@@3
@@2:	mov	dx, word ptr ds:[SYMBOL_POP]	; "POP"
	jmp	LEX_FAST_NAME
@@3:	jmp	LEX_NOT_FAST
@@4:	jmp	LEX_NAME
@@5:	lodsb
	cmp	al, 'S'
	je	@@6
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@3
	cmp	al, 's'
	jne	@@3
@@6:	lodsb
	cmp	al, 'H'
	je	@@7
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@3
	cmp	al, 'h'
	jne	@@3
@@7:	mov	dx, word ptr ds:[SYMBOL_PUSH]	; "PUSH"
	jmp	short LEX_FAST_NAME
LEX_LETTER_S:	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@5
; LEX_UPPER_S: the lexer's fast path for a name that begins with "S": SI, SP, SS, SUB.
LEX_UPPER_S	label	near
	mov	cx, si
	lodsb
	cmp	al, 'I'
	je	@@3
	cmp	al, 'P'
	je	@@4
	cmp	al, 'S'
	je	@@7
	cmp	al, 'U'
	je	@@1
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@6
	cmp	al, 'i'
	je	@@3
	cmp	al, 'p'
	je	@@4
	cmp	al, 's'
	je	@@7
	cmp	al, 'u'
	jne	@@6
@@1:	lodsb
	cmp	al, 'B'
	je	@@2
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@6
	cmp	al, 'b'
	jne	@@6
@@2:	mov	dx, word ptr ds:[SYMBOL_SUB]	; "SUB"
	jmp	short LEX_FAST_NAME
@@3:	mov	dx, word ptr ds:[REG_SI]	; "SI"
	jmp	short LEX_FAST_NAME
@@4:	mov	dx, word ptr ds:[REG_SP]	; "SP"
	jmp	short LEX_FAST_NAME
@@5:	jmp	short LEX_NAME
@@6:	jmp	short LEX_NOT_FAST
@@7:	mov	dx, word ptr ds:[REG_SS]	; "SS"
; LEX_FAST_NAME: a fast-path name (its symbol in DX) is taken when no name character follows; else
; LEX_NOT_FAST starts it again as a name.
LEX_FAST_NAME:	mov	bx, CHAR_CLASSES
	mov	al, byte ptr [si]
	xlat
	test	al, 90h
	jne	LEX_NOT_FAST
	push	es
	push	bp
	mov	word ptr ds:[LINE_SCAN_POS], si
	jmp	TOKEN_SYMBOL
; LEX_NOT_FAST: back to the name's start (CX) to lex it as a plain name (LEX_NAME).
LEX_NOT_FAST:	mov	si, cx
	mov	al, byte ptr [si-1]
; LEX_NAME: a name: copied to NAME_BUFFER in upper case (unless case matters), hashed, and looked
; up.
LEX_NAME:	push	es
	push	bp
	xor	ah, ah
	dec	si
	mov	bx, CHAR_CLASSES
	xlat
	push	ss
	pop	es
	mov	di, NAME_BUFFER
	xor	bp, bp
	mov	cl, 5
	mov	dh, 90h
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	je	LEX_NAME_MORE
@@1:	lodsb
	stosb
	rol	bp, cl
	xor	bp, ax
	mov	al, byte ptr [si]
	xlat
	test	al, dh
	je	LEX_NAME_END
	lodsb
	stosb
	rol	bp, cl
	xor	bp, ax
	mov	al, byte ptr [si]
	xlat
	test	al, dh
	jne	@@1
	jmp	short LEX_NAME_END
; LEX_NAME_TO_REHASH_NAME: go on at REHASH_NAME: a jump island placed after LEX_NAME.
LEX_NAME_TO_REHASH_NAME:	jmp	REHASH_NAME
	nop
; LEX_NAME_MORE, LEX_NAME_END: LEX_NAME_MORE copies and hashes a name's characters upper-cased (the
; path when case does not matter; LEX_NAME copies them as they are otherwise). LEX_NAME_END notes
; the name's end in LINE_SCAN_POS; a name reaching SIGNIFICANT_NAME_END (the /mv length) goes to
; REHASH_NAME to be cut and hashed again, others fall through to the scope and hash lookup below.
LEX_NAME_MORE:	mov	dl, al
	lodsb
	and	dl, 20h
	sub	al, dl
	stosb
	rol	bp, cl
	xor	bp, ax
	mov	al, byte ptr [si]
	xlat
	test	al, dh
	je	LEX_NAME_END
	mov	dl, al
	lodsb
	and	dl, 20h
	sub	al, dl
	stosb
	rol	bp, cl
	xor	bp, ax
	mov	al, byte ptr [si]
	xlat
	test	al, dh
	jne	LEX_NAME_MORE
LEX_NAME_END:	mov	word ptr ds:[LINE_SCAN_POS], si
	cmp	di, word ptr ds:[SIGNIFICANT_NAME_END]
	jae	LEX_NAME_TO_REHASH_NAME
; LEX_NAME_SCOPE: the common tail for every name the lexer copied to NAME_BUFFER (from LEX_NAME_END,
; or from REHASH_NAME after cutting it): a 0Dh put at its end (DI), and DX its scope:
; LOCAL_SCOPE_PROC when LOCALS is on (MODEF_LOCALS) and the name starts with LOCAL_PREFIX (@@), else
; 0; the scope is added to the hash BP, which is doubled into a slot offset; AX = NAME_BUFFER, BX =
; the length; on to LEX_HASH_LOOKUP.
LEX_NAME_SCOPE:	mov	byte ptr [di], CR
	mov	si, NAME_BUFFER
	mov	dx, word ptr ds:[MODE_FLAGS]
	and	dx, MODEF_LOCALS
	je	@@1
	xor	dx, dx
	mov	ax, word ptr [si]
	cmp	ax, word ptr ds:[LOCAL_PREFIX]
	jne	@@1
	mov	dx, word ptr ds:[LOCAL_SCOPE_PROC]
	add	bp, dx
@@1:	shl	bp, 1
	mov	ax, si
	mov	bx, di
	sub	bx, ax
; LEX_HASH_LOOKUP: the lexer's name looked up in the hash table; a new name gets its symbol.
LEX_HASH_LOOKUP:	mov	es, word ptr ds:[HASH_TABLE_SEG]
	and	bp, word ptr ds:[HASH_SLOT_MASK]
	mov	cx, word ptr es:[bp]
	jcxz	HASH_NEW_ENTRY
	push	cx
	push	bp
	push	bx
	mov	bx, cx
	rol	bx, 4
	mov	bp, bx
	and	bp, -10h
	and	bx, 0Fh
	shl	bx, 1
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]
	pop	bx
	mov	cx, bx
	cmp	cl, byte ptr es:[bp+SYM_NAME_LENGTH]
	jne	HASH_NEXT_BUCKET
	cmp	dx, word ptr es:[bp+SYM_SCOPE]
	jne	HASH_NEXT_BUCKET
	les	di, dword ptr es:[bp+SYM_NAME]
	shr	cx, 1
	repe cmpsw
	jne	HASH_NEXT_ENTRY
	mov	cx, bx
	and	cx, 1
	repe cmpsb
	jne	HASH_NEXT_ENTRY
	pop	bp
	pop	dx
; TOKEN_SYMBOL: store the symbol DX as the next token (TOKEN_TABLE at TOKENS_END, SI its index) and
; return AX = its SYM_TOKEN, carry clear, popping the ES:BP the caller pushed (TOKEN_SYMBOL_DONE); a
; text macro (KIND_TEXT_MACRO) or an alias (KIND_ALIAS) goes to TOKEN_TEXT_MACRO_IF or
; TOKEN_ALIAS_IF instead. Entered from LEX_FAST_NAME and from LEX_HASH_LOOKUP when the name is
; found.
TOKEN_SYMBOL:	push	bx
	mov	bx, dx
	rol	bx, 4
	mov	bp, bx
	and	bp, -10h
	and	bx, 0Fh
	shl	bx, 1
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]
	pop	bx
	mov	si, word ptr ds:[TOKENS_END]
	mov	word ptr [si+TOKEN_TABLE], dx
	add	word ptr ds:[TOKENS_END], 2
	mov	al, byte ptr es:[bp+SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_TEXT_MACRO
	je	TOKEN_TEXT_MACRO_IF
	cmp	al, KIND_ALIAS
	je	TOKEN_ALIAS_IF
; TOKEN_SYMBOL_DONE: AX = the token of the symbol ES:BP (SYM_TOKEN), carry clear; the ES:BP pushed
; before is taken back.
TOKEN_SYMBOL_DONE:	mov	ax, word ptr es:[bp+SYM_TOKEN]
	pop	bp
	pop	es
	clc
	ret
; HASH_NEXT_ENTRY, HASH_NEXT_BUCKET, HASH_NEW_ENTRY, HASH_TOKEN_DONE: the hash lookup's next entry,
; a later bucket, a new symbol made (the name's block allocated), the token stored.
HASH_NEXT_ENTRY:	mov	si, ax
HASH_NEXT_BUCKET:	pop	bp
	pop	cx
	add	bp, 16h
	jmp	LEX_HASH_LOOKUP
HASH_NEW_ENTRY:	mov	di, bx
	add	di, ax
	cmp	word ptr ds:[SYMBOL_POOL_LEFT], 0
	jne	@@1
	mov	ax, 2
	mov	cx, 200h
	call	far ptr ALLOC_BLOCK
	mov	word ptr ds:[SYMBOL_POOL_LEFT], cx
	mov	word ptr ds:[SYMBOL_POOL_NEXT], ax
@@1:	mov	ax, word ptr ds:[SYMBOL_POOL_NEXT]
	add	word ptr ds:[SYMBOL_POOL_NEXT], 2
	sub	word ptr ds:[SYMBOL_POOL_LEFT], 2
	call	NEW_SYMBOL
HASH_TOKEN_DONE:	mov	si, word ptr ds:[TOKENS_END]
	mov	word ptr [si+TOKEN_TABLE], dx
	add	word ptr ds:[TOKENS_END], 2
	pop	bp
	pop	es
	ret
; REHASH_NAME: hash the name at NAME_BUFFER again, to the significant length (/mv,
; SIGNIFICANT_LENGTH).
REHASH_NAME:	mov	si, NAME_BUFFER
	mov	cx, word ptr ds:[SIGNIFICANT_LENGTH]
	xor	bp, bp
@@1:	push	cx
	mov	cl, 5
	rol	bp, cl
	pop	cx
	lodsb
	cbw
	xor	bp, ax
	loop	@@1
	mov	di, si
	jmp	LEX_NAME_SCOPE
; TOKEN_TEXT_MACRO_IF, TOKEN_ALIAS_IF: a text macro or an alias, taken as itself when LEXER_FLAGS
; says not to expand it.
TOKEN_TEXT_MACRO_IF:	test	byte ptr ds:[LEXER_FLAGS], LEXF_RAW
	jne	TOKEN_SYMBOL_DONE
	jmp	short TOKEN_TEXT_MACRO
TOKEN_ALIAS_IF:	test	byte ptr ds:[LEXER_FLAGS], LEXF_RAW
	jne	TOKEN_SYMBOL_DONE
	jmp	short TOKEN_ALIAS
; TOKEN_TEXT_MACRO, TOKEN_ALIAS: the lexer met a text macro (expanded unless LEXER_FLAGS says not)
; or an alias (its target's symbol taken).
TOKEN_TEXT_MACRO:	call	far ptr ADDRESS_HANDLE
	mov	bx, ax
	call	XREF_NOTE_USE
	push	si
	call	EXPAND_TEXT_MACRO
	pop	si
	pop	bp
	pop	es
	jmp	NEXT_TOKEN_AGAIN
TOKEN_ALIAS:	call	far ptr ADDRESS_HANDLE
	mov	bx, ax
	call	XREF_NOTE_USE
	call	SYMBOL_DATA
	mov	dx, word ptr es:[bp+ALIAS_SYMBOL]
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+SYM_TOKEN]
	pop	bp
	pop	es
	clc
	ret
; EXPAND_TEXT_MACRO: the text macro ES:BP, whose token is at index SI, replaced. In the end-of-pass
; replay (PASSF_REPLAY), or when tokens follow it already, its token is replaced in TOKEN_TABLE by
; the macro's stored tokens (TEXT_TOKENS handle, TEXT_TOKENS_SIZE bytes) and TOKENS_END moved.
; Otherwise, its token being the last, the token is dropped, the macro's text (TEXT_HANDLE,
; TEXT_LENGTH bytes) is put in the line text in place of its name (LINE_SCAN_POS moved back to it),
; and LINE_FULLY_TOKENIZED is cleared so the lexer reads that text next. E_TEXT_MACRO_TOO_LONG when
; the result does not fit (the token table ends at MACRO_ARGS_LENGTH, the line buffer at
; NAME_BUFFER); E_RECURSIVE_TEXT_MACRO when TEXT_MACROS_LEFT counts down to 0. Called by
; TOKEN_TEXT_MACRO.
EXPAND_TEXT_MACRO:	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	je	@@5
@@1:	call	SYMBOL_DATA
	mov	ax, word ptr es:[bp+TEXT_TOKENS]
	mov	cx, word ptr es:[bp+TEXT_TOKENS_SIZE]
	call	far ptr SMALL_HANDLE_ADDRESS
	add	si, TOKEN_TABLE
	push	es
	push	di
	push	ss
	pop	es
	mov	ax, cx
	mov	cx, word ptr ds:[TOKENS_END]
	add	cx, TOKEN_TABLE
	sub	cx, si
	shr	cx, 1
	dec	cx
	sub	word ptr ds:[TOKENS_END], 2
	jcxz	@@2
	mov	dx, cx
	mov	di, si
	add	si, 2
	rep movsw
	sub	di, 2
	mov	si, di
	add	di, ax
	cmp	di, MACRO_ARGS_LENGTH
	ja	@@4
	dec	word ptr ds:[TEXT_MACROS_LEFT]
	je	@@3
	mov	cx, dx
	std
	jcxz	@@2
	rep movsw
	add	si, 2
@@2:	cld
	add	word ptr ds:[TOKENS_END], ax
	mov	di, si
	pop	si
	pop	ds
	shr	ax, 1
	mov	cx, ax
	rep movsw
	push	ss
	pop	ds
	ret
@@3:	mov	cx, E_RECURSIVE_TEXT_MACRO
	jmp	short @@7
@@4:	mov	cx, E_TEXT_MACRO_TOO_LONG
	jmp	short @@7
@@5:	mov	ax, si
	add	ax, 2
	cmp	ax, word ptr ds:[TOKENS_END]
	jne	@@1
	mov	word ptr ds:[TOKENS_END], si
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0
	mov	cl, byte ptr es:[bp+SYM_NAME_LENGTH]
	xor	ch, ch
	push	cx
	call	SYMBOL_DATA
	pop	cx
	mov	ax, word ptr es:[bp+TEXT_HANDLE]
	mov	dx, word ptr es:[bp+TEXT_LENGTH]
	call	far ptr SMALL_HANDLE_ADDRESS
	push	es
	push	di
	mov	di, word ptr ds:[LINE_SCAN_POS]
	mov	si, di
	sub	di, cx
	mov	word ptr ds:[LINE_SCAN_POS], di
	push	ds
	pop	es
@@6:	lodsb
	stosb
	cmp	al, CR
	jne	@@6
	mov	ax, dx
	mov	dx, di
	sub	dx, word ptr ds:[LINE_SCAN_POS]
	dec	di
	mov	si, di
	add	di, ax
	cmp	di, NAME_BUFFER
	ja	@@4
	dec	word ptr ds:[TEXT_MACROS_LEFT]
	je	@@3
	mov	cx, dx
	std
	rep movsb
	inc	si
	cld
	mov	di, si
	pop	si
	pop	ds
	mov	cx, ax
	rep movsb
	push	ss
	pop	ds
	ret
@@7:	pop	si
	pop	ds
	push	ss
	pop	ds
	jmp	ERROR_REPORT
; SAVE_LINE_TEXT, RESTORE_LINE_TEXT: the line kept for the later passes. SAVE_LINE_TEXT copies its
; tokens, or with LINEF_KEEP_TEXT its text, to a new handle AX of CX bytes. RESTORE_LINE_TEXT takes
; the handle AX, CX bytes, back: DL 0 the tokens (LINE_FULLY_TOKENIZED set), else the text into
; LINE_BUFFER, to be tokenized again; the text is left alone in the listing pass (PASSF_LISTONLY).
SAVE_LINE_TEXT:	test	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_KEEP_TEXT
	jne	@@1
	mov	si, TOKEN_TABLE
	mov	ax, word ptr ds:[TOKENS_END]
	jmp	short @@3
@@1:	mov	si, word ptr ds:[LINE_SCAN_POS]
	mov	bx, CHAR_CLASSES
@@2:	lodsb
	xlat
	test	al, 1
	je	@@2
	mov	ax, si
	dec	ax
	mov	si, LINE_BUFFER
	sub	ax, si
@@3:	mov	cx, ax
	call	far ptr ALLOC_HANDLE
	push	cx
	inc	cx
	shr	cx, 1
	rep movsw
	pop	cx
	ret
RESTORE_LINE_TEXT:	push	dx
	call	far ptr SMALL_HANDLE_ADDRESS
	pop	dx
	push	es
	pop	ds
	push	ss
	pop	es
	mov	si, di
	and	dl, dl
	jne	@@1
	mov	word ptr ss:[TOKENS_END], cx
	shr	cx, 1
	mov	di, TOKEN_TABLE
	rep movsw
	push	ss
	pop	ds
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0FFh
	ret
@@1:	test	byte ptr ss:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@2
	mov	di, LINE_BUFFER
	mov	word ptr ss:[LINE_SCAN_POS], di
	rep movsb
	mov	al, CR
	stosb
	push	ss
	pop	ds
	xor	ax, ax
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al
	mov	word ptr ds:[TOKENS_END], ax
	ret
@@2:	push	ss
	pop	ds
	ret
; FAR_HASH_LOOKUP: a far entry (call and RETF) to HASH_LOOKUP.
FAR_HASH_LOOKUP:	call	HASH_LOOKUP
	retf
; HASH_LOOKUP: copy the name at BX (CX bytes) to NAME_BUFFER (upper-cased unless case matters,
; OPTF_CASE_ALL), hash it, and look it up in the symbol hash table (segment HASH_TABLE_SEG) among
; global names only (SYM_SCOPE 0). Found: carry clear, ES = HASH_TABLE_SEG and ES:BP:[BP] the
; symbol. Not found: carry set, ES:BP the free slot, SI = NAME_BUFFER and DI the name's end, ready
; for NEW_SYMBOL. Used by FIND_OR_ADD_SYMBOL and LOAD_KEYWORDS.
HASH_LOOKUP:	mov	si, bx
	mov	dx, cx
	mov	bx, CHAR_CLASSES
	push	ss
	pop	es
	mov	di, NAME_BUFFER
	xor	bp, bp
	mov	cl, 5
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	je	@@2
@@1:	lodsb
	stosb
	cbw
	rol	bp, cl
	xor	bp, ax
	dec	dx
	jne	@@1
	jmp	short @@3
@@2:	mov	al, byte ptr [si]
	xlat
	mov	ah, al
	lodsb
	and	ah, 20h
	sub	al, ah
	stosb
	cbw
	rol	bp, cl
	xor	bp, ax
	dec	dx
	jne	@@2
@@3:	mov	si, NAME_BUFFER
	shl	bp, 1
@@4:	mov	es, word ptr ds:[HASH_TABLE_SEG]
	and	bp, word ptr ds:[HASH_SLOT_MASK]
	mov	cx, word ptr es:[bp]
	jcxz	@@7
	push	bp
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	cx, di
	sub	cx, si
	cmp	cl, byte ptr es:[bp+SYM_NAME_LENGTH]
	jne	@@6
	cmp	word ptr es:[bp+SYM_SCOPE], 0
	jne	@@6
	mov	ax, si
	mov	bx, di
	les	di, dword ptr es:[bp+SYM_NAME]
	push	cx
	shr	cx, 1
	repe cmpsw
	pop	cx
	jne	@@5
	and	cx, 1
	repe cmpsb
	jne	@@5
	pop	bp
	mov	es, word ptr ds:[HASH_TABLE_SEG]
	ret
@@5:	mov	si, ax
	mov	di, bx
@@6:	pop	bp
	add	bp, 16h
	jmp	@@4
@@7:	stc
	ret
; FAR_NEW_SYMBOL: a far entry (call and RETF) to NEW_SYMBOL.
FAR_NEW_SYMBOL:	call	NEW_SYMBOL
	retf
; NEW_SYMBOL: make the symbol AX (a fresh 2-paragraph block) in the hash slot ES:BP, for the name at
; SI (NAME_BUFFER) up to DI (a 0Dh put at DI): SYM_KIND, UNDEF_FLAGS, UNDEF_TYPE, UNDEF_SEGMENT and
; SYM_DEBUG_TYPE cleared, UNDEF_KIND 20h, SYM_SCOPE = DX, the name's length, and a copy of the name
; in a new handle (SYM_NAME_HANDLE, SYM_NAME, SYM_NAME_SEG). Fatal error 0Bh when HASH_SLOTS_LEFT
; counts down to 0. Returns DX = the new symbol and AX = its SYM_TOKEN: the symbol itself; but when
; case matters (OPTF_CASE_ALL) the name at NAME_BUFFER is upper-cased in place and looked up again,
; in the scope the lexer gives it (LOCAL_SCOPE_PROC for an @@ name under LOCALS, else 0, worked out
; anew rather than DX), and SYM_TOKEN is the symbol of the upper-case spelling when there is one
; (so, for example, mov gets MOV's token).
NEW_SYMBOL:	mov	word ptr es:[bp], ax
	mov	byte ptr [di], CR
	call	far ptr HANDLE_ADDRESS
	mov	bx, ax
	xor	ax, ax
	mov	byte ptr es:[bp+SYM_KIND], al
	mov	byte ptr es:[bp+UNDEF_FLAGS], al
	mov	byte ptr es:[bp+UNDEF_KIND], 20h
	mov	word ptr es:[bp+UNDEF_TYPE], ax
	mov	word ptr es:[bp+UNDEF_SEGMENT], ax
	mov	word ptr es:[bp+SYM_DEBUG_TYPE], ax
	mov	word ptr es:[bp+SYM_SCOPE], dx
	mov	cx, di
	sub	cx, si
	mov	ax, cx
	mov	byte ptr es:[bp+SYM_NAME_LENGTH], al
	call	far ptr ALLOC_HANDLE
	mov	dx, di
	inc	cx
	shr	cx, 1
	rep movsw
	mov	cx, es
	push	ax
	mov	ax, bx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	mov	word ptr es:[bp+SYM_NAME_HANDLE], ax
	mov	word ptr es:[bp+SYM_NAME], dx
	mov	word ptr es:[bp+SYM_NAME_SEG], cx
	dec	word ptr ds:[HASH_SLOTS_LEFT]
	je	@@1
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@2
	mov	ax, bx
	mov	dx, ax
	mov	word ptr es:[bp+SYM_TOKEN], ax
	ret
@@1:	mov	byte ptr ds:[FATAL_ERROR_CODE], 0Bh
	stc
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf
@@2:	push	bx
	push	es
	push	bp
	mov	si, NAME_BUFFER
	mov	bx, CHAR_CLASSES
	mov	cl, 5
	xor	bp, bp
	mov	al, byte ptr [si]
	xlat
@@3:	mov	ah, al
	lodsb
	and	ah, 20h
	sub	al, ah
	cbw
	mov	byte ptr [si-1], al
	rol	bp, cl
	xor	bp, ax
	mov	al, byte ptr [si]
	xlat
	test	al, 90h
	jne	@@3
	mov	di, si
	mov	si, NAME_BUFFER
	xor	dx, dx
	testflag	word ptr ds:[MODE_FLAGS], MODEF_LOCALS
	je	@@4
	mov	ax, word ptr [si]
	cmp	ax, word ptr ds:[LOCAL_PREFIX]
	jne	@@4
	mov	dx, word ptr ds:[LOCAL_SCOPE_PROC]
	add	bp, dx
@@4:	shl	bp, 1
@@5:	mov	es, word ptr ds:[HASH_TABLE_SEG]
	and	bp, word ptr ds:[HASH_SLOT_MASK]
	mov	cx, word ptr es:[bp]
	jcxz	@@8
	push	cx
	push	bp
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	cx, di
	sub	cx, si
	cmp	cl, byte ptr es:[bp+SYM_NAME_LENGTH]
	jne	@@7
	cmp	dx, word ptr es:[bp+SYM_SCOPE]
	jne	@@7
	mov	ax, si
	mov	bx, di
	les	di, dword ptr es:[bp+SYM_NAME]
	push	cx
	shr	cx, 1
	repe cmpsw
	pop	cx
	jne	@@6
	and	cx, 1
	repe cmpsb
	jne	@@6
	pop	bp
	pop	ax
	pop	bp
	pop	es
	mov	word ptr es:[bp+SYM_TOKEN], ax
	pop	dx
	ret
@@6:	mov	si, ax
	mov	di, bx
@@7:	pop	bp
	pop	cx
	add	bp, 16h
	jmp	@@5
@@8:	pop	bp
	pop	es
	pop	ax
	mov	dx, ax
	mov	word ptr es:[bp+SYM_TOKEN], ax
	ret
; ERROR_SYMBOL_KIND: the symbol ES:BP cannot be used so: "Symbol already different kind" (for a
; number, "Labels can't start with numeric characters"); DI = FFFFh.
ERROR_SYMBOL_KIND:	call	far ptr ADDRESS_HANDLE
	mov	di, ax
	mov	al, byte ptr es:[bp+SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_DIGIT_NAME
	mov	cx, E_SYMBOL_OTHER_KIND+ERRF_SYMBOL
	jne	@@1
	mov	cx, E_LABEL_STARTS_WITH_DIGIT+ERRF_SYMBOL
@@1:	call	ERROR_REPORT
	xor	di, di
	dec	di
	ret
; CHECK_RESERVED_WORD: the checks for a name about to be defined (ES:BP, still undefined): when it
; was already used in a way named by the UNDEF_FLAGS bits in BH (a forward reference),
; NOTE_PASS_DEPENDENT; then warning "Reserved word used as symbol" when ES:BP is a reserved word
; (SYMF_RESERVED) and the warning is on (WARNF_RES). DI, CX, BX, DX kept; returns with the zero flag
; set.
CHECK_RESERVED_WORD:	test	byte ptr es:[bp+UNDEF_FLAGS], bh
	jne	@@4
@@1:	test	byte ptr es:[bp+SYM_DEBUG_TYPE+1], SYMF_RESERVED
	jne	@@3
@@2:	ret
@@3:	test	word ptr ds:[WARNING_FLAGS], WARNF_RES
	je	@@2
	push	di
	push	cx
	push	bx
	push	dx
	mov	cx, E_RESERVED_WORD_AS_SYMBOL+ERRF_WARNING+ERRF_SYMBOL
	push	ax
	call	far ptr ADDRESS_HANDLE
	mov	di, ax
	pop	ax
	call	ERROR_REPORT
	xor	di, di
	pop	dx
	pop	bx
	pop	cx
	pop	di
	ret
@@4:	call	NOTE_PASS_DEPENDENT
	jmp	@@1
; NOTE_PASS_DEPENDENT: a construction whose result can change between passes: when passes are left
; (PASSES_LEFT not 0), another pass is asked for (ANOTHER_PASS_NEEDED, FFh), except in the pass run
; because another pass was asked for (PASSF_SECOND, set at ASSEMBLE (*1); IF1 is false there); with
; no passes left, warning "Pass-dependent construction encountered" for the symbol ES:BP when the
; warning is on (WARNF_PDC). DI, CX, BX, DX kept. NOTE_PASS_DEPENDENT_IF (DIRECTIV.ASM) is a
; separate copy without the PASSF_SECOND test.
NOTE_PASS_DEPENDENT:	cmp	word ptr ds:[PASSES_LEFT], 0
	je	@@1
	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	jne	@@2
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED], 0FFh
	jmp	short @@2
@@1:	test	word ptr ds:[WARNING_FLAGS], WARNF_PDC
	je	@@2
	push	di
	push	cx
	push	bx
	push	dx
	mov	cx, E_PASS_DEPENDENT+ERRF_WARNING+ERRF_SYMBOL
	push	ax
	call	far ptr ADDRESS_HANDLE
	mov	di, ax
	pop	ax
	call	ERROR_REPORT
	pop	dx
	pop	bx
	pop	cx
	pop	di
@@2:	ret
SEG1	ends
	end
