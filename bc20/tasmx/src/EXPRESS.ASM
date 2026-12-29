; EXPRESS.ASM: the parser of expressions. PARSE_OPERAND takes an operand from the line, by Ideal
; mode's rules (the EXPR_..._LEVEL and TERM_ routines, one for each level of precedence) or MASM's
; (PARSE_EXPR_MASM); the values are worked out in OPERANDS.ASM.
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
; what this module gives the others
	public	RESOLVE_OPERAND, TRY_EXPRESSION, PARSE_OPERAND_RAW, PARSE_OPERAND, PARSE_ST, TYPE_OR_NAME
	public	TYPE_PREFIX_TOKEN, OP_EQ, OP_NE, OP_LT, OP_LE, OP_GT, OP_GE, OP_MUL, OP_DIV, OP_MOD, OP_SHR
	public	OP_SHL, TERM_OFFSET, TERM_SEG, TERM_SIZE, TERM_LENGTH, TERM_MASK, TERM_WIDTH, TERM_THIS
	public	TERM_BRACKET, TERM_PAREN, UNARY_HIGH, UNARY_LOW, UNARY_OFFSET, UNARY_SEG, UNARY_THIS
	public	UNARY_TYPE, OP_BRACKET, OP_PAREN, OP_LENGTH, OP_WIDTH, OP_SIZE, OP_MASK
; routines of the other modules
	extrn	CHECK_UNDEFINED_OPERAND:near, CONVERT_TO_MEMORY:near, ERROR_REPORT:near, EVAL_DOT_TYPE:near
	extrn	EVAL_LENGTH:near, EVAL_MASK:near, EVAL_OFFSET:near, EVAL_SEG:near, EVAL_SIZE:near
	extrn	EVAL_SYMTYPE:near, EVAL_TYPE:near, EVAL_WIDTH:near, EXPR_ADD:near, EXPR_AND:near
	extrn	EXPR_DIV:near, EXPR_EQ:near, EXPR_GE:near, EXPR_GT:near, EXPR_LE:near, EXPR_LT:near
	extrn	EXPR_MOD:near, EXPR_MUL:near, EXPR_NE:near, EXPR_NOT:near, EXPR_OR:near, EXPR_SHL:near
	extrn	EXPR_SHR:near, EXPR_SUB:near, EXPR_XOR:near, HANDLE_ADDRESS:near, HIGH_BODY:near
	extrn	HIGH_OPERAND:near, IS_RECORD:near, IS_RECORD_OR_STRUC:near, LOW_BODY:near, LOW_OPERAND:near
	extrn	NEGATE_OPERAND:near, NEW_MEMORY_OPERAND:near, NEW_OPERAND:near, NEXT_TOKEN:near
	extrn	NOT_A_NAME:near, NUMBER_VALUE_BUFFER:near, OFFSET_OPERAND:near, OPERAND_DOT_MEMBER:near
	extrn	OPERAND_LARGE:near, OPERAND_SHORT:near, OPERAND_MARK_BRACKETED:near
	extrn	OPERAND_MEMBER_ACCESS:near, OPERAND_PTR_MASM:near, OPERAND_PTR_MEMORY:near
	extrn	OPERAND_RESOLVE:near, OPERAND_SIZED_TYPE:near, OPERAND_SMALL:near, OPERAND_STRUC_TYPE:near
	extrn	OPERAND_TYPE_HIGH:near, OPERAND_TYPE_LOW:near, OPERAND_UNDEFINED_TYPE:near
	extrn	RESOLVE_REGISTER_OPERAND:near, RESOLVE_TYPE_ONLY:near, SEG_OPERAND:near, SYMBOL_NAME:near
	extrn	TERM_DOLLAR:near, TERM_LOCATION:near, TERM_SYMBOL:near, THIS_TYPE:near
	extrn	EXPR_SEGMENT_OVERRIDE:near
; the variables and tables of DATA.ASM this module uses
	extrn	ERRORS_HELD_OFF:abs, EXPR_STACK_LIMIT:abs, KW_AND:abs, KW_COLON:abs, KW_COMMA:abs
	extrn	KW_DOLLAR:abs, KW_DOT:abs, KW_DOT_TYPE:abs, KW_HIGH:abs, KW_LARGE:abs, KW_LBRACKET:abs
	extrn	KW_LOW:abs, KW_LPAREN:abs, KW_MINUS:abs, KW_NOT:abs, KW_NOTHING:abs, KW_OFFSET:abs
	extrn	KW_OR:abs, KW_PLUS:abs, KW_PTR:abs, KW_RBRACKET:abs, KW_RPAREN:abs, KW_SHORT:abs
	extrn	KW_SMALL:abs, KW_ST:abs, KW_SYMTYPE:abs, KW_TYPE:abs, KW_XOR:abs, LINE_STATUS_FLAGS:abs
	extrn	MEMBER_CHAIN_HANDLERS:abs, MODE_FLAGS:abs, MULTIPLY_SLOTS:abs, MUL_OP_HANDLERS:abs
	extrn	RELATIONAL_OP_HANDLERS:abs, RELATION_SLOTS:abs, TERM_OP_HANDLERS:abs, TRIAL_PARSE_ACTIVE:abs
	extrn	TRIAL_PARSE_SP:abs, TYPE_PREFIX_HANDLERS:abs, TYPE_SLOTS:abs, UNARY_OP_HANDLERS:abs
SEG1	segment byte public 'CODE'
	assume	cs:SEG1
; RESOLVE_OPERAND: an operand whose number is still text (OPNDF_NUMBER_IS_TEXT, OPND_NUMBER_NAME the
; kind 0Bh symbol named by the number) gets its value: NUMBER_VALUE_BUFFER (AH = OPNDF_NEGATIVE)
; converts the text into OPND_VALUE, OPND_VALUE_HIGH and OPND_VALUE_TOP, and OPND_NUMBER_NAME and
; the flag are cleared; any other operand is left as it is.
RESOLVE_OPERAND:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@1
	mov	ah, byte ptr es:[bp+OPND_FLAGS]
	and	ah, OPNDF_NEGATIVE
	push	es
	push	bp
	push	ax
	mov	ax, word ptr es:[bp+8]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	SYMBOL_NAME
	call	NUMBER_VALUE_BUFFER
	pop	bp
	pop	es
	mov	ax, word ptr [bx]
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	al, byte ptr [bx+4]
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al
	mov	ax, word ptr [bx+2]
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax
	mov	word ptr es:[bp+OPND_NUMBER_NAME], 0
	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_NUMBER_IS_TEXT
@@1:	ret
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)

; TRY_EXPRESSION: parse a MASM expression on trial (TRIAL_PARSE_ACTIVE set, SP saved in
; TRIAL_PARSE_SP, so an error gives the parse up with carry instead of being reported); it must give
; an operand that RESOLVE_REGISTER_OPERAND accepts and leave no token on the line. Success: AL 0
; with zero flag, CHECK_UNDEFINED_OPERAND done. Failure: SI restored, LINEF_FORWARD_REF
; cleared, AL FFh with zero flag clear.
TRY_EXPRESSION:	mov	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0FFh
	push	si
	call	@@2
	jb	@@1
	jne	@@1
	call	RESOLVE_REGISTER_OPERAND
	jb	@@1
	jne	@@1
	call	NEXT_TOKEN
	je	@@1
	mov	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0
	call	CHECK_UNDEFINED_OPERAND
	xor	al, al
	pop	dx
	ret
@@1:	and	byte ptr ds:[LINE_STATUS_FLAGS], not LINEF_FORWARD_REF
	pop	si
	xor	al, al
	mov	byte ptr ds:[TRIAL_PARSE_ACTIVE], al
	dec	al
	ret
@@2:	mov	word ptr ds:[TRIAL_PARSE_SP], sp
	jmp	PARSE_EXPR_MASM

; PARSE_OPERAND_RAW: see the comment at PARSE_OPERAND, below.
PARSE_OPERAND_RAW:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	PARSE_EXPR_IDEAL
	call	PARSE_EXPR_MASM
	jne	PARSE_OPERAND_RET
	jmp	RESOLVE_TYPE_ONLY

; PARSE_OPERAND: an instruction's or directive's operand, from the token at SI: an expression by the
; rules of the mode (PARSE_EXPR_IDEAL or PARSE_EXPR_MASM). Zero flag set and ES the operand record
; when there is one; zero flag clear when the line has none here. In MASM mode the operand found is
; then worked out (OPERAND_RESOLVE); PARSE_OPERAND_RAW, above, only turns a type-only operand into a
; value (RESOLVE_TYPE_ONLY). In Ideal mode the two are the same.
PARSE_OPERAND:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	PARSE_EXPR_IDEAL
	call	PARSE_EXPR_MASM
	jne	PARSE_OPERAND_RET
	jmp	OPERAND_RESOLVE
; PARSE_OPERAND_RET: the return of PARSE_OPERAND and PARSE_OPERAND_RAW when PARSE_EXPR_MASM found no
; operand (zero flag clear).
PARSE_OPERAND_RET:	ret

; PARSE_EXPR_IDEAL, PARSE_EXPR_MASM: an expression, by the grammar of the mode.
PARSE_EXPR_IDEAL:	call	NEXT_TOKEN
	jne	@@9
	and	ah, ah
	je	@@3
	add	si, 2
	push	ax
	push	dx
	call	NEXT_TOKEN
	jne	@@1
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@1
	cmp	ax, word ptr ds:[KW_RBRACKET]
	je	@@1
	cmp	ax, word ptr ds:[KW_RPAREN]
	jne	@@2
@@1:	sub	si, 2
	pop	dx
	pop	ax
	jmp	EXPR_TERM
@@2:	sub	si, 2
	pop	dx
	pop	ax
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	cmp	ax, word ptr ds:[KW_SMALL]
	je	@@5
	cmp	ax, word ptr ds:[KW_LARGE]
	je	@@7
@@4:	call	EXPR_TYPE_PREFIX
	je	@@10
	jmp	EXPR_DOT_CHAIN
@@5:	add	si, 2
	call	PARSE_EXPR_IDEAL
	je	@@6
	call	ERROR_NEED_EXPRESSION
@@6:	jmp	OPERAND_SMALL
@@7:	add	si, 2
	call	PARSE_EXPR_IDEAL
	je	@@8
	call	ERROR_NEED_EXPRESSION
@@8:	jmp	OPERAND_LARGE
@@9:	ret
@@10:	call	NEXT_TOKEN
	jne	@@11
	cmp	ax, word ptr ds:[KW_PTR]
	jne	@@13
	add	si, 2
@@11:	push	es
	push	bp
	call	PARSE_EXPR_IDEAL
	pop	di
	pop	ax
	je	@@12
	call	ERROR_NEED_POINTER_EXPR
@@12:	jmp	OPERAND_PTR_MEMORY
@@13:	cmp	ax, word ptr ds:[KW_HIGH]
	jne	@@15
	add	si, 2
	push	es
	push	bp
	call	PARSE_EXPR_IDEAL
	pop	di
	pop	ax
	je	@@14
	call	ERROR_NEED_POINTER_EXPR
@@14:	jmp	OPERAND_TYPE_HIGH
@@15:	cmp	ax, word ptr ds:[KW_LOW]
	jne	@@11
	add	si, 2
	push	es
	push	bp
	call	PARSE_EXPR_IDEAL
	pop	di
	pop	ax
	je	@@16
	call	ERROR_NEED_POINTER_EXPR
@@16:	jmp	OPERAND_TYPE_LOW

; PARSE_ST: a coprocessor stack operand: ST or ST(i).
PARSE_ST:	call	NEXT_TOKEN
	jne	@@1
	cmp	ax, word ptr ds:[KW_ST]
	jne	@@1
	add	si, 2
	call	PARSE_OPERAND_RAW
	jne	@@2
@@1:	ret
@@2:	call	NEW_OPERAND
	xor	al, al
	ret

; TYPE_OR_NAME: the next token as a type: a type prefix (EXPR_TYPE_PREFIX: a type keyword, a
; record or a structure name), or else any other name made an operand that refers to it as an
; undefined symbol (OPERAND_UNDEFINED_TYPE: OPND_SYMBOL set, LINEF_FORWARD_REF set unless
; PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND); AL FFh with zero flag clear when the token is no name
; (NOT_A_NAME); zero flag clear (AL not set) when there is no token.
TYPE_OR_NAME:	call	NEXT_TOKEN
	jne	TYPE_OR_NAME_RET
	call	EXPR_TYPE_PREFIX
	jne	@@1
	ret
@@1:	call	NOT_A_NAME
	je	@@2
	add	si, 2
	jmp	OPERAND_UNDEFINED_TYPE
@@2:	xor	al, al
	dec	al
; TYPE_OR_NAME_RET: the return shared by TYPE_OR_NAME and TYPE_PREFIX_TOKEN (the flags as they are:
; zero flag clear when there is no token or no type).
TYPE_OR_NAME_RET:	ret

; TYPE_PREFIX_TOKEN: EXPR_TYPE_PREFIX on the next token.
TYPE_PREFIX_TOKEN:	call	NEXT_TOKEN
	jne	TYPE_OR_NAME_RET

; EXPR_TYPE_PREFIX: a type before an operand: a type keyword (BYTE, WORD, ... the 14 keywords at
; KW_OR, handlers in TYPE_PREFIX_HANDLERS), in Ideal mode TYPE followed by an
; expression, or a record name (OPERAND_SIZED_TYPE) or structure name (OPERAND_STRUC_TYPE); zero
; flag clear when the token is none of these.
EXPR_TYPE_PREFIX:	push	ss
	pop	es
	mov	di, TYPE_SLOTS
	mov	cx, 0Eh
	repne scasw
	jne	@@1
	add	si, 2
	mov	bx, 0Dh
	sub	bx, cx
	shl	bx, 1
	jmp	word ptr [bx+TYPE_PREFIX_HANDLERS]
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@3
	cmp	ax, word ptr ds:[KW_TYPE]
	jne	@@3
	add	si, 2
	call	PARSE_EXPR_IDEAL
	je	@@2
	call	ERROR_NEED_POINTER_EXPR
@@2:	xor	al, al
	ret
@@3:	and	dh, dh
	je	@@5
	mov	ax, dx
	call	IS_RECORD_OR_STRUC
	jne	@@6
	add	si, 2
	call	IS_RECORD
	je	@@4
	jmp	OPERAND_STRUC_TYPE
@@4:	jmp	OPERAND_SIZED_TYPE
@@5:	xor	al, al
	dec	al
@@6:	ret

; EXPR_DOT_CHAIN: Ideal mode's expression below the type prefixes: an expression from
; EXPR_OR_LEVEL down, with any SYMTYPE in front (EVAL_SYMTYPE) and any "segment:"
; override (EXPR_SEGMENT_OVERRIDE), followed by any ".member" names (OPERAND_DOT_MEMBER; "Need
; structure member name" when no name follows the dot).
EXPR_DOT_CHAIN:	call	NEXT_TOKEN
	jne	@@4
	call	@@6
	jne	@@4
@@1:	call	NEXT_TOKEN
	jne	@@3
	cmp	ax, word ptr ds:[KW_DOT]
	jne	@@3
	add	si, 2
	call	NEXT_TOKEN
	jne	@@2
	mov	ax, dx
	call	NOT_A_NAME
	je	@@2
	add	si, 2
	call	OPERAND_DOT_MEMBER
	jmp	@@1
@@2:	mov	cx, E_NEED_STRUCTURE_MEMBER_NAME
	call	ERROR_REPORT
@@3:	xor	al, al
@@4:	ret
@@5:	call	NEXT_TOKEN
	jne	@@9
@@6:	call	@@11
	jne	@@9
	call	NEXT_TOKEN
	jne	@@8
	cmp	ax, word ptr ds:[KW_COLON]
	jne	@@8
	add	si, 2
	push	es
	push	bp
	call	@@5
	pop	di
	pop	ax
	je	@@7
	call	ERROR_NEED_POINTER_EXPR
@@7:	jmp	EXPR_SEGMENT_OVERRIDE
@@8:	xor	al, al
@@9:	ret
@@10:	call	NEXT_TOKEN
	jne	@@13
@@11:	cmp	ax, word ptr ds:[KW_SYMTYPE]
	jne	EXPR_OR_LEVEL
	add	si, 2
	call	@@10
	je	@@12
	call	ERROR_NEED_EXPRESSION
@@12:	jmp	EVAL_SYMTYPE
@@13:	ret
; EXPR_OR_LEVEL: an expression at the lowest precedence, for both modes: terms joined by OR and XOR
; (EXPR_OR, EXPR_XOR); its local labels parse the levels below it: terms joined by AND (EXPR_AND), a
; NOT prefix (EXPR_NOT), and an EXPR_ADD_LOOP expression with any relational operators
; (EXPR_RELATIONAL). A missing operand after an operator is "Need expression"
; (ERROR_NEED_EXPRESSION).
EXPR_OR_LEVEL:	call	@@8
	jne	@@6
@@1:	call	NEXT_TOKEN
	jne	@@5
	cmp	ax, word ptr ds:[KW_OR]
	jne	@@3
	add	si, 2
	push	es
	push	bp
	call	@@7
	pop	di
	pop	ax
	je	@@2
	call	ERROR_NEED_EXPRESSION
@@2:	call	EXPR_OR
	jmp	@@1
@@3:	cmp	ax, word ptr ds:[KW_XOR]
	jne	@@5
	add	si, 2
	push	es
	push	bp
	call	@@7
	pop	di
	pop	ax
	je	@@4
	call	ERROR_NEED_EXPRESSION
@@4:	call	EXPR_XOR
	jmp	@@1
@@5:	xor	al, al
@@6:	ret
@@7:	call	NEXT_TOKEN
	jne	@@12
@@8:	call	@@14
	jne	@@12
@@9:	call	NEXT_TOKEN
	jne	@@11
	cmp	ax, word ptr ds:[KW_AND]
	jne	@@11
	add	si, 2
	push	es
	push	bp
	call	@@13
	pop	di
	pop	ax
	je	@@10
	call	ERROR_NEED_EXPRESSION
@@10:	call	EXPR_AND
	jmp	@@9
@@11:	xor	al, al
@@12:	ret
@@13:	call	NEXT_TOKEN
	jne	@@16
@@14:	cmp	ax, word ptr ds:[KW_NOT]
	jne	@@17
	add	si, 2
	call	@@13
	je	@@15
	call	ERROR_NEED_EXPRESSION
@@15:	jmp	EXPR_NOT
@@16:	ret
@@17:	call	EXPR_ADD_LOOP
	jne	EXPR_RELATIONAL_RET
; EXPR_RELATIONAL, EXPR_RELATIONAL_OP: a relational operator (EQ .. GE) and its right operand, by
; RELATIONAL_OP_HANDLERS.
EXPR_RELATIONAL	label	near
@@18:	call	NEXT_TOKEN
	jne	@@19
	mov	bx, es
	push	ss
	pop	es
	mov	di, RELATION_SLOTS
	mov	cx, 6
	repne scasw
	mov	es, bx
	je	EXPR_RELATIONAL_OP
@@19:	xor	al, al
; EXPR_RELATIONAL_RET: return: a jump island placed after EXPR_RELATIONAL.
EXPR_RELATIONAL_RET	label	near
@@20:	ret
EXPR_RELATIONAL_OP	label	near
@@21:	add	si, 2
	mov	bx, 5
	sub	bx, cx
	shl	bx, 1
	jmp	word ptr [bx+RELATIONAL_OP_HANDLERS]
OP_EQ	label	near
	push	es
	push	bp
	call	EXPR_ADD_LEVEL
	pop	di
	pop	ax
	je	@@22
	call	ERROR_NEED_EXPRESSION
@@22:	call	EXPR_EQ
	jmp	EXPR_RELATIONAL
OP_NE	label	near
	push	es
	push	bp
	call	EXPR_ADD_LEVEL
	pop	di
	pop	ax
	je	@@23
	call	ERROR_NEED_EXPRESSION
@@23:	call	EXPR_NE
	jmp	EXPR_RELATIONAL
OP_LT	label	near
	push	es
	push	bp
	call	EXPR_ADD_LEVEL
	pop	di
	pop	ax
	je	@@24
	call	ERROR_NEED_EXPRESSION
@@24:	call	EXPR_LT
	jmp	EXPR_RELATIONAL
OP_LE	label	near
	push	es
	push	bp
	call	EXPR_ADD_LEVEL
	pop	di
	pop	ax
	je	@@25
	call	ERROR_NEED_EXPRESSION
@@25:	call	EXPR_LE
	jmp	EXPR_RELATIONAL
OP_GT	label	near
	push	es
	push	bp
	call	EXPR_ADD_LEVEL
	pop	di
	pop	ax
	je	@@26
	call	ERROR_NEED_EXPRESSION
@@26:	call	EXPR_GT
	jmp	EXPR_RELATIONAL
OP_GE	label	near
	push	es
	push	bp
	call	EXPR_ADD_LEVEL
	pop	di
	pop	ax
	je	@@27
	call	ERROR_NEED_EXPRESSION
@@27:	call	EXPR_GE
	jmp	EXPR_RELATIONAL
; EXPR_ADD_LEVEL: terms joined by + and -.
EXPR_ADD_LEVEL	label	near
@@28:	call	NEXT_TOKEN
	jne	EXPR_ADD_LOOP_RET
; EXPR_ADD_LOOP: terms at the multiplication level joined by + and - (EXPR_ADD, EXPR_SUB), from the
; current token.
EXPR_ADD_LOOP	label	near
@@29:	call	EXPR_MUL_TERM
	jne	EXPR_ADD_LOOP_RET
@@30:	call	NEXT_TOKEN
	jne	@@34
	cmp	ax, word ptr ds:[KW_PLUS]
	jne	@@32
	add	si, 2
	push	es
	push	bp
	call	EXPR_MUL_NEXT
	pop	di
	pop	ax
	je	@@31
	call	ERROR_NEED_EXPRESSION
@@31:	call	EXPR_ADD
	jmp	@@30
@@32:	cmp	ax, word ptr ds:[KW_MINUS]
	jne	@@34
	add	si, 2
	push	es
	push	bp
	call	EXPR_MUL_NEXT
	pop	di
	pop	ax
	je	@@33
	call	ERROR_NEED_EXPRESSION
@@33:	call	EXPR_SUB
	jmp	@@30
@@34:	xor	al, al
; EXPR_ADD_LOOP_RET: return: a jump island placed after EXPR_ADD_LOOP.
EXPR_ADD_LOOP_RET	label	near
@@35:	ret

; EXPR_MUL_NEXT, EXPR_MUL_TERM: EXPR_ADD_LOOP's next operand: a token, then a term at the
; multiplication level.
EXPR_MUL_NEXT:	call	NEXT_TOKEN
	jne	EXPR_MUL_LEVEL_RET
EXPR_MUL_TERM:	call	EXPR_UNARY_TOKEN
	jne	OP_DIV_RET
; EXPR_MUL_LEVEL: the multiplication level after a term: while the next token is *, /, MOD, SHL
; or SHR (the 5 words at TASM_VERSION), its handler (MUL_OP_HANDLERS).
EXPR_MUL_LEVEL:	call	NEXT_TOKEN
	jne	@@1
	mov	bx, es
	push	ss
	pop	es
	mov	di, MULTIPLY_SLOTS
	mov	cx, 5
	repne scasw
	mov	es, bx
	je	EXPR_MUL_OP
@@1:	xor	al, al
; EXPR_MUL_LEVEL_RET: the return shared by EXPR_MUL_NEXT and EXPR_MUL_LEVEL (zero flag when done).
EXPR_MUL_LEVEL_RET:	ret
; EXPR_MUL_OP: the operator token found: past it, then a jump to its handler (MUL_OP_HANDLERS)
; by its place in the table.
EXPR_MUL_OP:	add	si, 2
	mov	bx, 4
	sub	bx, cx
	shl	bx, 1
	jmp	word ptr [bx+MUL_OP_HANDLERS]

; OP_MUL: the operator *.
OP_MUL:	push	es
	push	bp
	call	EXPR_UNARY
	pop	di
	pop	ax
	je	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	call	EXPR_MUL
	jmp	EXPR_MUL_LEVEL

; OP_DIV: the operator /.
OP_DIV:	push	es
	push	bp
	call	EXPR_UNARY
	pop	di
	pop	ax
	je	@@2
	call	ERROR_NEED_EXPRESSION
@@2:	call	EXPR_DIV
	jmp	EXPR_MUL_LEVEL
; OP_DIV_RET: a return placed after OP_DIV: EXPR_MUL_TERM's exit when no term was parsed.
OP_DIV_RET:	ret

; OP_MOD: the operator MOD.
OP_MOD:	push	es
	push	bp
	call	EXPR_UNARY
	pop	di
	pop	ax
	je	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	call	EXPR_MOD
	jmp	EXPR_MUL_LEVEL

; OP_SHR: the operator SHR.
OP_SHR:	push	es
	push	bp
	call	EXPR_UNARY
	pop	di
	pop	ax
	je	@@2
	call	ERROR_NEED_EXPRESSION
@@2:	call	EXPR_SHR
	jmp	EXPR_MUL_LEVEL

; OP_SHL: the operator SHL.
OP_SHL:	push	es
	push	bp
	call	EXPR_UNARY
	pop	di
	pop	ax
	je	@@3
	call	ERROR_NEED_EXPRESSION
@@3:	call	EXPR_SHL
	jmp	EXPR_MUL_LEVEL

; EXPR_UNARY, EXPR_UNARY_TOKEN: a term at the unary level: in Ideal mode one with any leading + and
; - signs (EXPR_SIGNED, EXPR_UNARY_PLUS), in MASM mode one with the unary operators TYPE, HIGH, LOW,
; OFFSET, SEG and THIS (EXPR_UNARY_OPS, EXPR_UNARY_OPS_TOKEN); EXPR_UNARY reads the next token
; first, EXPR_UNARY_TOKEN starts from the token in AX.
EXPR_UNARY:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	EXPR_SIGNED
	jmp	EXPR_UNARY_OPS
EXPR_UNARY_TOKEN:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	EXPR_UNARY_PLUS
	jmp	EXPR_UNARY_OPS_TOKEN

; EXPR_SIGNED, EXPR_UNARY_PLUS, EXPR_UNARY_MINUS: a term with any leading unary + and - signs (-
; through NEGATE_OPERAND; "Need expression" when nothing follows a sign); EXPR_UNARY_PLUS and
; EXPR_UNARY_MINUS start with the token already in AX. After the signs, in Ideal mode (MODEF_IDEAL)
; HIGH and LOW (HIGH_BODY, LOW_BODY), the keyword operators OFFSET, SEG, THIS, "[", "(", LENGTH,
; SIZE, MASK and WIDTH (EXPR_TERM_OP), else EXPR_TERM; in MASM mode EXPR_MEMBER_CHAIN. NZ when there
; is no term.
EXPR_SIGNED:	call	NEXT_TOKEN
	jne	EXPR_UNARY_TOKEN_RET
EXPR_UNARY_PLUS:	cmp	ax, word ptr ds:[KW_PLUS]
	jne	EXPR_UNARY_MINUS
	add	si, 2
	call	EXPR_SIGNED
	je	EXPR_UNARY_TOKEN_RET
	jmp	ERROR_NEED_EXPRESSION
; EXPR_UNARY_TOKEN_RET: the return shared by EXPR_SIGNED and EXPR_UNARY_PLUS (no token, or a + term
; parsed).
EXPR_UNARY_TOKEN_RET:	ret
EXPR_UNARY_MINUS:	cmp	ax, word ptr ds:[KW_MINUS]
	jne	@@2
	add	si, 2
	call	EXPR_SIGNED
	je	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	jmp	NEGATE_OPERAND
@@2:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@4
	jmp	EXPR_MEMBER_CHAIN
@@3:	call	NEXT_TOKEN
	jne	@@8
@@4:	cmp	ax, word ptr ds:[KW_HIGH]
	jne	@@6
	add	si, 2
	call	@@3
	je	@@5
	call	ERROR_NEED_EXPRESSION
@@5:	jmp	HIGH_BODY
@@6:	cmp	ax, word ptr ds:[KW_LOW]
	jne	@@9
	add	si, 2
	call	@@3
	je	@@7
	call	ERROR_NEED_EXPRESSION
@@7:	jmp	LOW_BODY
@@8:	ret
@@9:	push	ss
	pop	es
	mov	di, KW_OFFSET
	mov	cx, 9
	repne scasw
	je	EXPR_TERM_OP

; EXPR_TERM: a term's symbol: $, NOTHING, or a symbol's value.
EXPR_TERM:	and	ah, ah
	je	@@3
	add	si, 2
	cmp	ax, word ptr ds:[KW_DOLLAR]
	je	@@1
	cmp	ax, word ptr ds:[KW_NOTHING]
	je	@@2
	jmp	TERM_SYMBOL
@@1:	jmp	TERM_DOLLAR
@@2:	jmp	NEW_OPERAND
@@3:	xor	al, al
	dec	al
	ret

; EXPR_TERM_OP: a term's keyword operator (TERM_OP_HANDLERS).
EXPR_TERM_OP:	add	si, 2
	mov	bx, 8
	sub	bx, cx
	shl	bx, 1
	jmp	word ptr [bx+TERM_OP_HANDLERS]

; TERM_OFFSET, TERM_SEG, TERM_THIS, TERM_LENGTH, TERM_SIZE, TERM_MASK, TERM_WIDTH: a term's
; operator (TERM_OP_HANDLERS, by the keywords at KW_OFFSET): its operand parsed, then its value.
TERM_OFFSET:	call	PARSE_EXPR_IDEAL
	je	@@1
	call	ERROR_NEED_POINTER_EXPR
@@1:	jmp	EVAL_OFFSET
TERM_SEG:	call	PARSE_EXPR_IDEAL
	je	@@1
	call	ERROR_NEED_POINTER_EXPR
@@1:	jmp	EVAL_SEG
TERM_SIZE:	call	NEXT_TOKEN
	jne	TERM_RETRY_SYMBOL
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL
	add	si, 2
	jmp	EVAL_SIZE
TERM_LENGTH:	call	NEXT_TOKEN
	jne	TERM_RETRY_SYMBOL
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL
	add	si, 2
	jmp	EVAL_LENGTH

; TERM_RETRY_SYMBOL, TERM_RETRY_SYMBOL_OP: back up a token and take it as a plain symbol term.
TERM_RETRY_SYMBOL:	sub	si, 2
	call	NEXT_TOKEN
	add	si, 2
	jmp	TERM_SYMBOL
TERM_MASK:	call	NEXT_TOKEN
	jne	TERM_RETRY_SYMBOL
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL
	add	si, 2
	jmp	EVAL_MASK
TERM_WIDTH:	call	NEXT_TOKEN
	jne	TERM_RETRY_SYMBOL
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL
	add	si, 2
	jmp	EVAL_WIDTH
TERM_THIS:	call	TYPE_PREFIX_TOKEN
	je	@@1
	mov	cx, E_BAD_TYPE
	call	PARSE_ERROR
	call	NEW_MEMORY_OPERAND
@@1:	jmp	TERM_LOCATION

; TERM_BRACKET: the term "[...]".
TERM_BRACKET:	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]
	jb	IDEAL_EXPR_TOO_COMPLEX
	call	PARSE_EXPR_IDEAL
	je	@@2
	call	ERROR_NEED_POINTER_EXPR
@@2:	call	NEXT_TOKEN
	jne	@@3
	cmp	ax, word ptr ds:[KW_RBRACKET]
	jne	@@3
	add	si, 2
	jmp	short @@4
@@3:	call	ERROR_NEED_BRACKET
@@4:	jmp	CONVERT_TO_MEMORY
TERM_PAREN	label	near
	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]
	jb	IDEAL_EXPR_TOO_COMPLEX
	call	PARSE_EXPR_IDEAL
	je	@@5
	call	ERROR_NEED_EXPRESSION
@@5:	call	NEXT_TOKEN
	jne	@@6
	cmp	ax, word ptr ds:[KW_RPAREN]
	jne	@@6
	add	si, 2
	jmp	short @@7
@@6:	call	ERROR_NEED_PAREN
@@7:	xor	al, al
	ret
; IDEAL_EXPR_TOO_COMPLEX: "Expression too complex" (error E_EXPRESSION_TOO_COMPLEX), when the Ideal
; expression parser would run past EXPR_STACK_LIMIT.
IDEAL_EXPR_TOO_COMPLEX	label	near
@@8:	mov	cx, E_EXPRESSION_TOO_COMPLEX+ERRF_FATAL
	jmp	ERROR_REPORT

; PARSE_EXPR_MASM: see the comment at PARSE_EXPR_IDEAL, above.
PARSE_EXPR_MASM:	call	NEXT_TOKEN
	jne	@@5
	and	ah, ah
	je	@@3
	add	si, 2
	push	ax
	push	dx
	call	NEXT_TOKEN
	jne	@@1
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@1
	cmp	ax, word ptr ds:[KW_RBRACKET]
	je	@@1
	cmp	ax, word ptr ds:[KW_RPAREN]
	jne	@@2
@@1:	sub	si, 2
	pop	dx
	pop	ax
	jmp	EXPR_TERM
@@2:	sub	si, 2
	pop	dx
	pop	ax
@@3:	cmp	ax, word ptr ds:[KW_SHORT]
	je	@@6
	cmp	ax, word ptr ds:[KW_DOT_TYPE]
	je	@@8
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	cmp	ax, word ptr ds:[KW_SMALL]
	je	@@10
	cmp	ax, word ptr ds:[KW_LARGE]
	je	@@12
@@4:	jmp	EXPR_OR_LEVEL
@@5:	ret
@@6:	add	si, 2
	call	PARSE_EXPR_MASM
	je	@@7
	call	ERROR_NEED_EXPRESSION
@@7:	jmp	OPERAND_SHORT
@@8:	add	si, 2
	mov	al, byte ptr ds:[ERRORS_HELD_OFF]
	push	ax
	mov	byte ptr ds:[ERRORS_HELD_OFF], 0FFh
	call	PARSE_EXPR_MASM
	pop	ax
	mov	byte ptr ds:[ERRORS_HELD_OFF], 0
	je	@@9
	call	ERROR_NEED_EXPRESSION
@@9:	jmp	EVAL_DOT_TYPE
@@10:	add	si, 2
	call	PARSE_EXPR_MASM
	je	@@11
	call	ERROR_NEED_EXPRESSION
@@11:	jmp	OPERAND_SMALL
@@12:	add	si, 2
	call	PARSE_EXPR_MASM
	je	@@13
	call	ERROR_NEED_EXPRESSION
@@13:	jmp	OPERAND_LARGE

; EXPR_UNARY_OPS, EXPR_UNARY_OPS_TOKEN: MASM mode's unary level: the unary operators TYPE, HIGH,
; LOW, OFFSET, SEG and THIS (the keywords at KW_TYPE on; the handlers in UNARY_OP_HANDLERS,
; the table at UNARY_OP_HANDLERS, UNARY_OP_DISPATCH); otherwise a term with its ":" overrides
; (EXPR_COLON_CHAIN), and when PTR follows it, "type PTR expression" (PTR_OPERAND).
; EXPR_UNARY_OPS_TOKEN starts with the token already in AX. NZ when there is no term.
EXPR_UNARY_OPS:	call	NEXT_TOKEN
	jne	EXPR_UNARY_OPS_TOKEN_RET
EXPR_UNARY_OPS_TOKEN:	push	ss
	pop	es
	mov	di, KW_TYPE
	mov	cx, 6
	repne scasw
	je	UNARY_OP_DISPATCH
	call	EXPR_COLON_CHAIN
	jne	EXPR_UNARY_OPS_TOKEN_RET
	call	NEXT_TOKEN
	jne	@@1
	cmp	ax, word ptr ds:[KW_PTR]
	je	PTR_OPERAND
@@1:	xor	al, al
; EXPR_UNARY_OPS_TOKEN_RET: the return shared by EXPR_UNARY_OPS and EXPR_UNARY_OPS_TOKEN (zero flag
; when a term was parsed).
EXPR_UNARY_OPS_TOKEN_RET:	ret
; UNARY_OP_DISPATCH: a unary operator keyword found: past it, then a jump to its handler
; (UNARY_OP_HANDLERS) by its place in the table.
UNARY_OP_DISPATCH:	add	si, 2
	mov	bx, 5
	sub	bx, cx
	shl	bx, 1
	jmp	word ptr [bx+UNARY_OP_HANDLERS]
; PTR_OPERAND: MASM's "type PTR expression", reached from EXPR_UNARY_OPS_TOKEN when PTR follows the
; left
; term: PTR stepped over, the right operand parsed (UNARY_OPERAND; "Need expression" when missing),
; then OPERAND_PTR_MASM gives it the left operand's size.
PTR_OPERAND:	add	si, 2
	push	es
	push	bp
	call	UNARY_OPERAND
	pop	di
	pop	ax
	je	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	jmp	OPERAND_PTR_MASM

; UNARY_HIGH: see the comment at UNARY_TYPE, below.
UNARY_HIGH:	call	UNARY_OPERAND
	je	@@2
	call	ERROR_NEED_EXPRESSION
@@2:	jmp	HIGH_OPERAND

; UNARY_LOW: see the comment at UNARY_TYPE, below.
UNARY_LOW:	call	UNARY_OPERAND
	je	@@3
	call	ERROR_NEED_EXPRESSION
@@3:	jmp	LOW_OPERAND

; UNARY_OFFSET: see the comment at UNARY_TYPE, below.
UNARY_OFFSET:	call	UNARY_OPERAND
	je	@@4
	call	ERROR_NEED_EXPRESSION
@@4:	jmp	OFFSET_OPERAND

; UNARY_SEG: see the comment at UNARY_TYPE, below.
UNARY_SEG:	call	UNARY_OPERAND
	je	@@5
	call	ERROR_NEED_EXPRESSION
@@5:	jmp	SEG_OPERAND

; UNARY_THIS: see the comment at UNARY_TYPE, below.
UNARY_THIS:	call	UNARY_OPERAND
	je	@@6
	call	ERROR_NEED_EXPRESSION
@@6:	jmp	THIS_TYPE

; UNARY_TYPE, UNARY_HIGH, UNARY_LOW, UNARY_OFFSET, UNARY_SEG, UNARY_THIS: each unary operator's
; operand parsed, then its value.
UNARY_TYPE:	call	UNARY_OPERAND
	je	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	jmp	EVAL_TYPE

; UNARY_OPERAND: an operand in MASM mode: a unary operator's operand (UNARY_TYPE . UNARY_THIS),
; the right side of PTR (PTR_OPERAND) and a member after "." (EXPR_MEMBER_CHAIN): a name followed
; by ",", "]" or ")" is a plain term (EXPR_TERM); anything else goes through EXPR_UNARY_OPS_TOKEN,
; so unary operators nest. NZ when there is no token.
UNARY_OPERAND:	call	NEXT_TOKEN
	jne	@@4
	and	ah, ah
	je	@@3
	add	si, 2
	push	ax
	push	dx
	call	NEXT_TOKEN
	jne	@@1
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@1
	cmp	ax, word ptr ds:[KW_RBRACKET]
	je	@@1
	cmp	ax, word ptr ds:[KW_RPAREN]
	jne	@@2
@@1:	sub	si, 2
	pop	dx
	pop	ax
	jmp	EXPR_TERM
@@2:	sub	si, 2
	pop	dx
	pop	ax
@@3:	jmp	EXPR_UNARY_OPS_TOKEN
@@4:	ret

; EXPR_COLON_CHAIN: a term and any "segment:" overrides after it.
EXPR_COLON_CHAIN:	call	EXPR_UNARY_PLUS
	jne	@@5
@@1:	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_COLON]
	je	@@3
@@2:	xor	al, al
	ret
@@3:	add	si, 2
	push	es
	push	bp
	call	EXPR_SIGNED
	pop	di
	pop	ax
	je	@@4
	call	ERROR_NEED_EXPRESSION
@@4:	call	EXPR_SEGMENT_OVERRIDE
	jmp	@@1
@@5:	ret

; EXPR_MEMBER_CHAIN: a term and any "." members or "[...]" indexes after it.
EXPR_MEMBER_CHAIN:	call	@@8
	jne	@@7
@@1:	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_DOT]
	je	@@5
	cmp	ax, word ptr ds:[KW_LBRACKET]
	je	@@3
	cmp	ax, word ptr ds:[KW_LPAREN]
	je	@@3
@@2:	xor	al, al
	ret
@@3:	push	es
	push	bp
	call	@@8
	pop	di
	pop	ax
	je	@@4
	mov	es, ax
	mov	bp, di
	jmp	@@2
@@4:	call	EXPR_ADD
	jmp	@@1
@@5:	add	si, 2
	push	es
	push	bp
	call	UNARY_OPERAND
	pop	di
	pop	ax
	je	@@6
	call	ERROR_NEED_EXPRESSION
@@6:	call	EXPR_ADD
	jmp	OPERAND_MEMBER_ACCESS
@@7:	ret
@@8:	push	ss
	pop	es
	mov	di, KW_LBRACKET
	mov	cx, 6
	repne scasw
	je	@@9
	jmp	EXPR_TERM
@@9:	add	si, 2
	mov	bx, 5
	sub	bx, cx
	shl	bx, 1
	jmp	word ptr [bx+MEMBER_CHAIN_HANDLERS]

; OP_BRACKET: MASM's "[...]", as a term or after one (MEMBER_CHAIN_HANDLERS, from
; EXPR_MEMBER_CHAIN, which adds it to the term before it with EXPR_ADD): the expression up to "]"
; (PARSE_EXPR_MASM; "Need expression", "Need right square bracket"; "Expression too complex" past
; EXPR_STACK_LIMIT), then OPERAND_MARK_BRACKETED.
OP_BRACKET:	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]
	jb	MASM_EXPR_TOO_COMPLEX
	call	PARSE_EXPR_MASM
	je	@@10
	call	ERROR_NEED_EXPRESSION
@@10:	call	NEXT_TOKEN
	jne	@@11
	cmp	ax, word ptr ds:[KW_RBRACKET]
	jne	@@11
	add	si, 2
	jmp	short @@12
@@11:	call	ERROR_NEED_BRACKET
@@12:	jmp	OPERAND_MARK_BRACKETED
; MASM_EXPR_TOO_COMPLEX: "Expression too complex" (error E_EXPRESSION_TOO_COMPLEX), when the MASM
; expression parser would run past EXPR_STACK_LIMIT.
MASM_EXPR_TOO_COMPLEX	label	near
@@13:	mov	cx, E_EXPRESSION_TOO_COMPLEX+ERRF_FATAL
	jmp	ERROR_REPORT
; OP_PAREN: MASM's "(...)", as a term or after one (as OP_BRACKET): the expression up to ")"
; (PARSE_EXPR_MASM; "Need expression", "Need right parenthesis"; "Expression too complex" past
; EXPR_STACK_LIMIT); zero flag.
OP_PAREN	label	near
	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]
	jb	MASM_EXPR_TOO_COMPLEX
	call	PARSE_EXPR_MASM
	je	@@14
	call	ERROR_NEED_EXPRESSION
@@14:	call	NEXT_TOKEN
	jne	@@15
	cmp	ax, word ptr ds:[KW_RPAREN]
	jne	@@15
	add	si, 2
	jmp	short @@16
@@15:	call	ERROR_NEED_PAREN
@@16:	xor	al, al
	ret

; OP_LENGTH: the operator LENGTH.
OP_LENGTH:	call	NEXT_TOKEN
	jne	TERM_RETRY_SYMBOL_OP
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL_OP
	add	si, 2
	jmp	EVAL_LENGTH
; TERM_RETRY_SYMBOL_OP: LENGTH, WIDTH, SIZE ... with no name after them: the operator keyword itself
; taken as the term (TERM_SYMBOL).
TERM_RETRY_SYMBOL_OP:	sub	si, 2
	call	NEXT_TOKEN
	add	si, 2
	jmp	TERM_SYMBOL

; OP_WIDTH: the operator WIDTH.
OP_WIDTH:	call	NEXT_TOKEN
	jne	TERM_RETRY_SYMBOL_OP
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL_OP
	add	si, 2
	jmp	EVAL_WIDTH

; OP_SIZE: the operator SIZE.
OP_SIZE:	call	NEXT_TOKEN
	jne	TERM_RETRY_SYMBOL_OP
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL_OP
	add	si, 2
	jmp	EVAL_SIZE	; (*1)

; OP_MASK: the operator MASK.
OP_MASK:	call	NEXT_TOKEN
	jne	TERM_RETRY_SYMBOL_OP
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL_OP
	add	si, 2
	jmp	EVAL_MASK

; ERROR_NEED_EXPRESSION, ERROR_NEED_POINTER_EXPR: "Need expression" or "Need pointer expression",
; and an empty operand in its place.
ERROR_NEED_EXPRESSION:	mov	cx, E_NEED_EXPRESSION
	call	PARSE_ERROR
	push	ax
	push	di
	call	NEW_OPERAND
	pop	di
	pop	ax
	ret
ERROR_NEED_POINTER_EXPR:	mov	cx, E_NEED_POINTER_EXPRESSION
	call	PARSE_ERROR
	push	ax
	push	di
	call	NEW_MEMORY_OPERAND
	pop	di
	pop	ax
	ret

; ERROR_NEED_BRACKET, ERROR_NEED_PAREN: "Need right square bracket", "Need right parenthesis"
; (quietly failing an expression parsed on trial).
ERROR_NEED_BRACKET:	mov	cx, E_NEED_RIGHT_SQUARE_BRACKET
	jmp	short PARSE_ERROR
ERROR_NEED_PAREN:	mov	cx, E_NEED_RIGHT_PARENTHESIS

; PARSE_ERROR: the expression error CX: reported, or (in a trial parse, [TRIAL_PARSE_ACTIVE]) the
; parse given up back to its start.
PARSE_ERROR:	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0
	jne	@@1
	jmp	ERROR_REPORT
@@1:	and	byte ptr ds:[LINE_STATUS_FLAGS], not LINEF_FORWARD_REF
	stc
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]
	ret
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)
SEG1	ends

	end
