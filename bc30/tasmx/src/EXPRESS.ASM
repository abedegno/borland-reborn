; EXPRESS.ASM: the parser of expressions. PARSE_OPERAND takes an operand from the line, by Ideal
; mode's rules (the EXPR_..._LEVEL and TERM_ routines, one for each level of precedence) or MASM's
; (PARSE_EXPR_MASM); the values are worked out in OPERANDS.ASM.
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	ERROR_NEED_BRACKET, ERROR_NEED_EXPRESSION, ERROR_NEED_PAREN, ERROR_NEED_POINTER_EXPR
	public	EXPR_ADD_LEVEL, EXPR_ADD_LOOP, EXPR_ADD_LOOP_RET, EXPR_AND_LEVEL, EXPR_AND_NEXT
	public	EXPR_AND_RET, EXPR_COLON_CHAIN, EXPR_COLON_LEVEL, EXPR_DOT_CHAIN, EXPR_HIGH_LOW
	public	EXPR_HIGH_LOW_NEXT, EXPR_HIGH_LOW_RET, EXPR_MEMBER_CHAIN, EXPR_MUL_LEVEL
	public	EXPR_MUL_LEVEL_RET, EXPR_MUL_NEXT, EXPR_MUL_OP, EXPR_MUL_TERM, EXPR_NOT_LEVEL
	public	EXPR_NOT_NEXT, EXPR_NOT_RET, EXPR_OR_LEVEL, EXPR_RELATIONAL, EXPR_RELATIONAL_LEVEL
	public	EXPR_RELATIONAL_OP, EXPR_RELATIONAL_RET, EXPR_SIGNED, EXPR_SYMTYPE_LEVEL
	public	EXPR_SYMTYPE_NEXT, EXPR_SYMTYPE_RET, EXPR_TERM, EXPR_TERM_LEVEL, EXPR_TERM_OP
	public	EXPR_TYPE_PREFIX, EXPR_UNARY, EXPR_UNARY_MINUS, EXPR_UNARY_OPS, EXPR_UNARY_OPS_TOKEN
	public	EXPR_UNARY_OPS_TOKEN_RET, EXPR_UNARY_PLUS, EXPR_UNARY_TOKEN, EXPR_UNARY_TOKEN_RET
	public	IDEAL_EXPR_TOO_COMPLEX, MASM_TERM, NOT_A_TYPE, OP_BRACKET, OP_DIV, OP_EQ, OP_GE, OP_GT
	public	OP_LE, OP_LENGTH, OP_LT, OP_MASK, OP_MOD, OP_MUL, OP_NE, OP_PAREN, OP_SHL, OP_SHR
	public	OP_SIZE, OP_WIDTH, PARSE_ERROR, PARSE_EXPR_IDEAL, PARSE_EXPR_MASM, PARSE_OPERAND
	public	PARSE_OPERAND_RAW, PARSE_OPERAND_RET, PARSE_ST, PTR_OPERAND, RESOLVE_OPERAND
	public	TERM_BRACKET, TERM_LENGTH, TERM_MASK, TERM_OFFSET, TERM_PAREN, TERM_RETRY_SYMBOL
	public	TERM_RETRY_SYMBOL_OP, TERM_SEG, TERM_SIZE, TERM_THIS, TERM_WIDTH, TRIAL_PARSE
	public	TRY_EXPRESSION, TYPE_OR_NAME, TYPE_OR_NAME_RET, TYPE_PREFIX_RET, TYPE_PREFIX_TOKEN
	public	UNARY_HIGH, UNARY_LOW, UNARY_OFFSET, UNARY_OPERAND, UNARY_OP_DISPATCH, UNARY_SEG
	public	UNARY_THIS, UNARY_TYPE
	extrn	CHECK_UNDEFINED_OPERAND:near, CONVERT_TO_MEMORY:near, ERROR_REPORT:near
	extrn	EVAL_DOT_TYPE:near, EVAL_LENGTH:near, EVAL_MASK:near, EVAL_OFFSET:near, EVAL_SEG:near
	extrn	EVAL_SIZE:near, EVAL_SYMTYPE:near, EVAL_TYPE:near, EVAL_WIDTH:near, EXPR_ADD:near
	extrn	EXPR_AND:near, EXPR_DIV:near, EXPR_EQ:near, EXPR_GE:near, EXPR_GT:near, EXPR_LE:near
	extrn	EXPR_LT:near, EXPR_MOD:near, EXPR_MUL:near, EXPR_NE:near, EXPR_NOT:near, EXPR_OR:near
	extrn	EXPR_SEGMENT_OVERRIDE:near, EXPR_SHL:near, EXPR_SHR:near, EXPR_SUB:near, EXPR_XOR:near
	extrn	HIGH_BODY:near, HIGH_OPERAND:near, IS_RECORD_OR_STRUC:near, LOW_BODY:near
	extrn	LOW_OPERAND:near, NEGATE_OPERAND:near, NEW_MEMORY_OPERAND:near, NEW_OPERAND:near
	extrn	NEXT_TOKEN:near, NOT_A_NAME:near, NUMBER_TEXT_ANY:near, OFFSET_OPERAND:near
	extrn	OPERAND_DOT_MEMBER:near, OPERAND_LARGE:near, OPERAND_MARK_BRACKETED:near
	extrn	OPERAND_MEMBER_ACCESS:near, OPERAND_PTR_MASM:near, OPERAND_PTR_MEMORY:near
	extrn	OPERAND_RESOLVE:near, OPERAND_SHORT:near, OPERAND_SMALL:near, OPERAND_STRUC_TYPE:near
	extrn	OPERAND_TYPE_HIGH:near, OPERAND_TYPE_LOW:near, OPERAND_UNDEFINED_TYPE:near
	extrn	RESOLVE_REGISTER_OPERAND:near, RESOLVE_TYPE_ONLY:near, SEG_OPERAND:near
	extrn	TERM_DOLLAR:near, TERM_LOCATION:near, TERM_SYMBOL:near, THIS_TYPE:near
SEG1	segment byte public 'CODE'
SEG1	ends
SEG2	segment byte public 'CODE'
	extrn	NUMBER_VALUE_BUFFER:far
SEG2	ends
SEG3	segment byte public 'CODE'
SEG3	ends
	extrn	ERRORS_HELD_OFF:abs, EXPR_STACK_LIMIT:abs, KW_AND:abs, KW_COLON:abs, KW_COMMA:abs
	extrn	KW_DOLLAR:abs, KW_DOT:abs, KW_DOT_TYPE:abs, KW_HIGH:abs, KW_LARGE:abs, KW_LBRACKET:abs
	extrn	KW_LOW:abs, KW_LPAREN:abs, KW_MINUS:abs, KW_NOT:abs, KW_NOTHING:abs, KW_OFFSET:abs
	extrn	KW_OR:abs, KW_PLUS:abs, KW_PTR:abs, KW_RBRACKET:abs, KW_RPAREN:abs, KW_SHORT:abs
	extrn	KW_SMALL:abs, KW_ST:abs, KW_SYMTYPE:abs, KW_TYPE:abs, KW_XOR:abs
	extrn	LINE_STATUS_FLAGS:abs, MASM_TERM_HANDLERS:abs, MODE_FLAGS:abs, MULTIPLY_SLOTS:abs
	extrn	MUL_OP_HANDLERS:abs, RELATIONAL_OP_HANDLERS:abs, RELATION_SLOTS:abs
	extrn	TERM_OP_HANDLERS:abs, TRIAL_PARSE_ACTIVE:abs, TRIAL_PARSE_SP:abs
	extrn	TYPE_PREFIX_HANDLERS:abs, TYPE_SLOTS:abs, UNARY_OP_HANDLERS:abs
SEG1	segment byte public 'CODE'
	assume	cs:SEG1
; RESOLVE_OPERAND: an operand whose number is still text (OPNDF_NUMBER_IS_TEXT, OPND_NUMBER_NAME the
; kind 0Bh symbol named by the number) gets its value: NUMBER_VALUE_BUFFER (AH = OPNDF_NEGATIVE)
; converts the text into OPND_VALUE, OPND_VALUE_HIGH and OPND_VALUE_TOP, and OPND_NUMBER_NAME and
; the flag are cleared; any other operand is left as it is.
RESOLVE_OPERAND:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@1
	push	es
	push	bp
	call	NUMBER_TEXT_ANY
	call	far ptr NUMBER_VALUE_BUFFER
	pop	bp
	pop	es
	mov	ax, word ptr [bx]
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	al, byte ptr [bx+4]
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al
	mov	ax, word ptr [bx+2]
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax
	mov	word ptr es:[bp+OPND_NUMBER_NAME], 0
	and	byte ptr es:[bp+OPND_FLAGS], 0FCh
@@1:	ret
; TRY_EXPRESSION: parse a MASM expression on trial (TRIAL_PARSE_ACTIVE set, SP saved in
; TRIAL_PARSE_SP, so an error gives the parse up with carry instead of being reported); it must give
; an operand that RESOLVE_REGISTER_OPERAND accepts and leave no token on the line. Success: carry
; clear, CHECK_UNDEFINED_OPERAND done. Failure: carry set, SI restored, LINEF_FORWARD_REF cleared.
TRY_EXPRESSION:	mov	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0FFh
	push	si
	call	TRIAL_PARSE
	jb	@@1
	call	RESOLVE_REGISTER_OPERAND
	jb	@@1
	jne	@@1
	call	NEXT_TOKEN
	jae	@@1
	mov	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0
	call	CHECK_UNDEFINED_OPERAND
	pop	dx
	clc
	ret
@@1:	and	byte ptr ds:[LINE_STATUS_FLAGS], not LINEF_FORWARD_REF
	pop	si
	mov	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0
	stc
	ret
; TRIAL_PARSE: TRY_EXPRESSION's parse: SP kept in TRIAL_PARSE_SP, then PARSE_EXPR_MASM.
TRIAL_PARSE:	mov	word ptr ds:[TRIAL_PARSE_SP], sp
	jmp	PARSE_EXPR_MASM
; PARSE_OPERAND_RAW: PARSE_OPERAND that only turns a type-only operand into a value at the end
; (RESOLVE_TYPE_ONLY).
PARSE_OPERAND_RAW:	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	PARSE_EXPR_IDEAL
	call	PARSE_EXPR_MASM
	jb	PARSE_OPERAND_RET
	jmp	RESOLVE_TYPE_ONLY
; PARSE_OPERAND_RET: the return of PARSE_OPERAND and PARSE_OPERAND_RAW when PARSE_EXPR_MASM found no
; operand (zero flag clear).
PARSE_OPERAND_RET:	ret
; PARSE_OPERAND: an instruction's or directive's operand, from the token at SI: an expression by the
; rules of the mode (PARSE_EXPR_IDEAL or PARSE_EXPR_MASM). Carry clear and ES:BP the operand record
; when there is one; carry set when the line has none here. In MASM mode the operand found is then
; worked out (OPERAND_RESOLVE); PARSE_OPERAND_RAW, above, only turns a type-only operand into a
; value (RESOLVE_TYPE_ONLY). In Ideal mode the two are the same.
PARSE_OPERAND:	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	PARSE_EXPR_IDEAL
	call	PARSE_EXPR_MASM
	jb	PARSE_OPERAND_RET
	jmp	OPERAND_RESOLVE
; PARSE_EXPR_IDEAL: an expression by Ideal mode's grammar: SMALL and LARGE (.386), a type before an
; operand (PTR may follow it), HIGH and LOW after a type, else EXPR_DOT_CHAIN. ES:BP the operand;
; carry when there is none.
PARSE_EXPR_IDEAL:	call	NEXT_TOKEN
	jb	@@10
	and	ah, ah
	je	@@3
	add	si, 2
	push	ax
	push	dx
	call	NEXT_TOKEN
	jb	@@1
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	je	@@1
	cmp	ax, word ptr ds:[KW_RBRACKET]	; "]"
	je	@@1
	cmp	ax, word ptr ds:[KW_RPAREN]	; ")"
	jne	@@2
@@1:	sub	si, 2
	pop	dx
	pop	ax
	jmp	EXPR_TERM
@@2:	sub	si, 2
	pop	dx
	pop	ax
@@3:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	cmp	ax, word ptr ds:[KW_SMALL]	; "SMALL"
	je	@@5
	cmp	ax, word ptr ds:[KW_LARGE]	; "LARGE"
	je	@@7
@@4:	call	EXPR_TYPE_PREFIX
	jae	@@11
	jmp	EXPR_DOT_CHAIN
@@5:	add	si, 2
	call	PARSE_EXPR_IDEAL
	jae	@@6
	call	ERROR_NEED_EXPRESSION
@@6:	jmp	OPERAND_SMALL
@@7:	add	si, 2
	call	PARSE_EXPR_IDEAL
	jae	@@8
	call	ERROR_NEED_EXPRESSION
@@8:	jmp	OPERAND_LARGE
@@9:	push	es
	push	bp
	call	PARSE_EXPR_IDEAL
	pop	di
	pop	ax
	jae	@@12
	mov	es, ax
	mov	bp, di
	clc
@@10:	ret
@@11:	call	NEXT_TOKEN
	jb	@@9
	cmp	ax, word ptr ds:[KW_PTR]	; "PTR"
	jne	@@13
	add	si, 2
	push	es
	push	bp
	call	PARSE_EXPR_IDEAL
	pop	di
	pop	ax
	jae	@@12
	call	ERROR_NEED_POINTER_EXPR
@@12:	jmp	OPERAND_PTR_MEMORY
@@13:	cmp	ax, word ptr ds:[KW_HIGH]	; "HIGH"
	jne	@@15
	add	si, 2
	push	es
	push	bp
	call	PARSE_EXPR_IDEAL
	pop	di
	pop	ax
	jae	@@14
	call	ERROR_NEED_POINTER_EXPR
@@14:	jmp	OPERAND_TYPE_HIGH
@@15:	cmp	ax, word ptr ds:[KW_LOW]	; "LOW"
	jne	@@9
	add	si, 2
	push	es
	push	bp
	call	PARSE_EXPR_IDEAL
	pop	di
	pop	ax
	jae	@@16
	call	ERROR_NEED_POINTER_EXPR
@@16:	jmp	OPERAND_TYPE_LOW
; PARSE_ST: a coprocessor stack operand: ST or ST(i): ES:BP the operand, an empty one for ST alone;
; carry when the token is not ST.
PARSE_ST:	call	NEXT_TOKEN
	jb	@@1
	cmp	ax, word ptr ds:[KW_ST]	; "ST"
	jne	@@1
	add	si, 2
	call	PARSE_OPERAND_RAW
	jb	@@2
	ret
@@1:	stc
	ret
@@2:	jmp	NEW_OPERAND
; TYPE_OR_NAME: the next token as a type: a type prefix (EXPR_TYPE_PREFIX: a type keyword or a
; type's name), or else any other name made an operand that refers to it as an undefined symbol
; (OPERAND_UNDEFINED_TYPE: OPND_SYMBOL set, LINEF_FORWARD_REF set unless
; PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND). Carry when the token is no name (NOT_A_NAME) or there
; is none.
TYPE_OR_NAME:	call	NEXT_TOKEN
	jb	@@2
	call	EXPR_TYPE_PREFIX
	jb	@@1
	ret
@@1:	call	NOT_A_NAME
	je	@@2
	add	si, 2
	jmp	OPERAND_UNDEFINED_TYPE
@@2:	stc
; TYPE_OR_NAME_RET: the return of TYPE_OR_NAME, carry as it is.
TYPE_OR_NAME_RET:	ret
; TYPE_PREFIX_TOKEN: EXPR_TYPE_PREFIX on the next token.
TYPE_PREFIX_TOKEN:	call	NEXT_TOKEN
	jb	NOT_A_TYPE
; EXPR_TYPE_PREFIX: a type before an operand: a type keyword (BYTE, WORD, ... the 14 keywords at
; TYPE_SLOTS, handlers in TYPE_PREFIX_HANDLERS), in Ideal mode TYPE followed by an expression, or
; the name of a record, structure, TABLE, ENUM or TYPEDEF (IS_RECORD_OR_STRUC, OPERAND_STRUC_TYPE);
; carry when the token is none of these.
EXPR_TYPE_PREFIX:	push	ss
	pop	es
	mov	di, TYPE_SLOTS
	mov	cx, 0Eh
	repne scasw
	jne	@@1
	add	si, 2
	sub	di, TYPE_SLOTS+2
	jmp	word ptr [di+TYPE_PREFIX_HANDLERS]
@@1:	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@2
	cmp	ax, word ptr ds:[KW_TYPE]	; "TYPE"
	jne	@@2
	add	si, 2
	call	PARSE_EXPR_IDEAL
	jae	TYPE_PREFIX_RET
	jmp	ERROR_NEED_POINTER_EXPR
@@2:	and	dh, dh
	je	NOT_A_TYPE
	mov	ax, dx
	call	IS_RECORD_OR_STRUC
	jne	NOT_A_TYPE
	add	si, 2
	jmp	OPERAND_STRUC_TYPE
NOT_A_TYPE:	stc
TYPE_PREFIX_RET:	ret
; EXPR_DOT_CHAIN: Ideal mode's expression below the type prefixes: an expression from EXPR_OR_LEVEL
; down, with any SYMTYPE in front (EVAL_SYMTYPE) and any "segment:" override
; (EXPR_SEGMENT_OVERRIDE), followed by any ".member" names (OPERAND_DOT_MEMBER; "Need structure
; member name" when no name follows the dot).
EXPR_DOT_CHAIN:	call	EXPR_COLON_LEVEL
	jb	@@4
@@1:	call	NEXT_TOKEN
	jb	@@3
	cmp	ax, word ptr ds:[KW_DOT]	; "."
	jne	@@3
	add	si, 2
	call	NEXT_TOKEN
	jb	@@2
	mov	ax, dx
	call	NOT_A_NAME
	je	@@2
	add	si, 2
	call	OPERAND_DOT_MEMBER
	jmp	@@1
@@2:	mov	cx, E_NEED_STRUCTURE_MEMBER_NAME
	call	ERROR_REPORT
@@3:	clc
@@4:	ret
; EXPR_COLON_LEVEL: Ideal mode's expression with any "segment:" override (EXPR_SEGMENT_OVERRIDE).
EXPR_COLON_LEVEL:	call	NEXT_TOKEN
	jb	@@3
	call	EXPR_SYMTYPE_LEVEL
	jb	@@3
	call	NEXT_TOKEN
	jb	@@2
	cmp	ax, word ptr ds:[KW_COLON]	; ":"
	jne	@@2
	add	si, 2
	push	es
	push	bp
	call	EXPR_COLON_LEVEL
	pop	di
	pop	ax
	jae	@@1
	call	ERROR_NEED_POINTER_EXPR
@@1:	jmp	EXPR_SEGMENT_OVERRIDE
@@2:	clc
@@3:	ret
; EXPR_SYMTYPE_NEXT, EXPR_SYMTYPE_LEVEL: SYMTYPE and its operand (EVAL_SYMTYPE), else EXPR_OR_LEVEL,
; from the next token or the one in AX.
EXPR_SYMTYPE_NEXT:	call	NEXT_TOKEN
	jb	EXPR_SYMTYPE_RET
EXPR_SYMTYPE_LEVEL:	cmp	ax, word ptr ds:[KW_SYMTYPE]	; "SYMTYPE"
	jne	EXPR_OR_LEVEL
	add	si, 2
	call	EXPR_SYMTYPE_NEXT
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	jmp	EVAL_SYMTYPE
EXPR_SYMTYPE_RET:	ret
; EXPR_OR_LEVEL: an expression at the lowest precedence, for both modes: terms joined by OR and XOR
; (EXPR_OR, EXPR_XOR). Here and at the levels below ES:BP is the operand, and carry means there is
; none.
EXPR_OR_LEVEL:	call	EXPR_AND_LEVEL
	jb	@@6
@@1:	call	NEXT_TOKEN
	jb	@@5
	cmp	ax, word ptr ds:[KW_OR]	; "OR"
	jne	@@3
	add	si, 2
	push	es
	push	bp
	call	EXPR_AND_NEXT
	pop	di
	pop	ax
	jae	@@2
	call	ERROR_NEED_EXPRESSION
@@2:	call	EXPR_OR
	jmp	@@1
@@3:	cmp	ax, word ptr ds:[KW_XOR]	; "XOR"
	jne	@@5
	add	si, 2
	push	es
	push	bp
	call	EXPR_AND_NEXT
	pop	di
	pop	ax
	jae	@@4
	call	ERROR_NEED_EXPRESSION
@@4:	call	EXPR_XOR
	jmp	@@1
@@5:	clc
@@6:	ret
; EXPR_AND_NEXT, EXPR_AND_LEVEL: terms joined by AND (EXPR_AND), from the next token or the one in
; AX.
EXPR_AND_NEXT:	call	NEXT_TOKEN
	jb	EXPR_AND_RET
EXPR_AND_LEVEL:	call	EXPR_NOT_LEVEL
	jb	EXPR_AND_RET
@@1:	call	NEXT_TOKEN
	jb	@@3
	cmp	ax, word ptr ds:[KW_AND]	; "AND"
	jne	@@3
	add	si, 2
	push	es
	push	bp
	call	EXPR_NOT_NEXT
	pop	di
	pop	ax
	jae	@@2
	call	ERROR_NEED_EXPRESSION
@@2:	call	EXPR_AND
	jmp	@@1
@@3:	clc
EXPR_AND_RET:	ret
; EXPR_NOT_NEXT, EXPR_NOT_LEVEL: NOT and its operand (EXPR_NOT), else EXPR_RELATIONAL_LEVEL, from
; the next token or the one in AX.
EXPR_NOT_NEXT:	call	NEXT_TOKEN
	jb	EXPR_NOT_RET
EXPR_NOT_LEVEL:	cmp	ax, word ptr ds:[KW_NOT]	; "NOT"
	jne	EXPR_RELATIONAL_LEVEL
	add	si, 2
	call	EXPR_NOT_NEXT
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	jmp	EXPR_NOT
EXPR_NOT_RET:	ret
; EXPR_RELATIONAL_LEVEL: an EXPR_ADD_LOOP expression with any relational operators.
EXPR_RELATIONAL_LEVEL:	call	EXPR_ADD_LOOP
	jb	EXPR_RELATIONAL_RET
; EXPR_RELATIONAL, EXPR_RELATIONAL_OP: a relational operator (EQ .. GE) and its right operand, by
; RELATIONAL_OP_HANDLERS.
EXPR_RELATIONAL:	call	NEXT_TOKEN
	jb	@@1
	mov	bx, es
	push	ss
	pop	es
	mov	di, RELATION_SLOTS
	mov	cx, 6
	repne scasw
	mov	es, bx
	je	EXPR_RELATIONAL_OP
@@1:	clc
; EXPR_RELATIONAL_RET: return: a jump island placed after EXPR_RELATIONAL.
EXPR_RELATIONAL_RET:	ret
EXPR_RELATIONAL_OP:	add	si, 2
	sub	di, RELATION_SLOTS+2
	jmp	word ptr [di+RELATIONAL_OP_HANDLERS]
; OP_EQ: the relational operator EQ.
OP_EQ:	push	es
	push	bp
	call	EXPR_ADD_LEVEL
	pop	di
	pop	ax
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	call	EXPR_EQ
	jmp	EXPR_RELATIONAL
; OP_NE: the relational operator NE.
OP_NE:	push	es
	push	bp
	call	EXPR_ADD_LEVEL
	pop	di
	pop	ax
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	call	EXPR_NE
	jmp	EXPR_RELATIONAL
; OP_LT: the relational operator LT.
OP_LT:	push	es
	push	bp
	call	EXPR_ADD_LEVEL
	pop	di
	pop	ax
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	call	EXPR_LT
	jmp	EXPR_RELATIONAL
; OP_LE: the relational operator LE.
OP_LE:	push	es
	push	bp
	call	EXPR_ADD_LEVEL
	pop	di
	pop	ax
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	call	EXPR_LE
	jmp	EXPR_RELATIONAL
; OP_GT: the relational operator GT.
OP_GT:	push	es
	push	bp
	call	EXPR_ADD_LEVEL
	pop	di
	pop	ax
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	call	EXPR_GT
	jmp	EXPR_RELATIONAL
; OP_GE: the relational operator GE.
OP_GE:	push	es
	push	bp
	call	EXPR_ADD_LEVEL
	pop	di
	pop	ax
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	call	EXPR_GE
	jmp	EXPR_RELATIONAL
; EXPR_ADD_LEVEL: terms joined by + and -.
EXPR_ADD_LEVEL:	call	NEXT_TOKEN
	jb	EXPR_ADD_LOOP_RET
; EXPR_ADD_LOOP: terms at the multiplication level joined by + and - (EXPR_ADD, EXPR_SUB), from the
; current token.
EXPR_ADD_LOOP:	call	EXPR_MUL_TERM
	jb	EXPR_ADD_LOOP_RET
@@1:	call	NEXT_TOKEN
	jb	@@5
	cmp	ax, word ptr ds:[KW_PLUS]	; "+"
	jne	@@3
	add	si, 2
	push	es
	push	bp
	call	EXPR_MUL_NEXT
	pop	di
	pop	ax
	jae	@@2
	call	ERROR_NEED_EXPRESSION
@@2:	call	EXPR_ADD
	jmp	@@1
@@3:	cmp	ax, word ptr ds:[KW_MINUS]	; "-"
	jne	@@5
	add	si, 2
	push	es
	push	bp
	call	EXPR_MUL_NEXT
	pop	di
	pop	ax
	jae	@@4
	call	ERROR_NEED_EXPRESSION
@@4:	call	EXPR_SUB
	jmp	@@1
@@5:	clc
; EXPR_ADD_LOOP_RET: return: a jump island placed after EXPR_ADD_LOOP.
EXPR_ADD_LOOP_RET:	ret
; EXPR_MUL_NEXT, EXPR_MUL_TERM: EXPR_ADD_LOOP's next operand: a token, then a term at the
; multiplication level.
EXPR_MUL_NEXT:	call	NEXT_TOKEN
	jb	EXPR_MUL_LEVEL_RET
EXPR_MUL_TERM:	call	EXPR_UNARY_TOKEN
	jb	EXPR_MUL_LEVEL_RET
; EXPR_MUL_LEVEL, EXPR_MUL_OP: terms joined by *, /, MOD, SHL and SHR (MUL_OP_HANDLERS).
EXPR_MUL_LEVEL:	call	NEXT_TOKEN
	jb	@@1
	mov	bx, es
	push	ss
	pop	es
	mov	di, MULTIPLY_SLOTS
	mov	cx, 5
	repne scasw
	mov	es, bx
	je	EXPR_MUL_OP
@@1:	clc
; EXPR_MUL_LEVEL_RET: return: a jump island placed after EXPR_MUL_LEVEL.
EXPR_MUL_LEVEL_RET:	ret
EXPR_MUL_OP:	add	si, 2
	sub	di, MULTIPLY_SLOTS+2
	jmp	word ptr [di+MUL_OP_HANDLERS]
; OP_MUL: the operator *.
OP_MUL:	push	es
	push	bp
	call	EXPR_UNARY
	pop	di
	pop	ax
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	call	EXPR_MUL
	jmp	EXPR_MUL_LEVEL
; OP_DIV: the operator /.
OP_DIV:	push	es
	push	bp
	call	EXPR_UNARY
	pop	di
	pop	ax
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	call	EXPR_DIV
	jmp	EXPR_MUL_LEVEL
; OP_MOD: the operator MOD.
OP_MOD:	push	es
	push	bp
	call	EXPR_UNARY
	pop	di
	pop	ax
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	call	EXPR_MOD
	jmp	EXPR_MUL_LEVEL
; OP_SHR: the operator SHR.
OP_SHR:	push	es
	push	bp
	call	EXPR_UNARY
	pop	di
	pop	ax
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	call	EXPR_SHR
	jmp	EXPR_MUL_LEVEL
; OP_SHL: the operator SHL.
OP_SHL:	push	es
	push	bp
	call	EXPR_UNARY
	pop	di
	pop	ax
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	call	EXPR_SHL
	jmp	EXPR_MUL_LEVEL
; EXPR_UNARY, EXPR_UNARY_TOKEN: a term at the unary level: in Ideal mode one with any leading + and
; - signs (EXPR_SIGNED, EXPR_UNARY_PLUS), in MASM mode one with the unary operators TYPE, HIGH, LOW,
; OFFSET, SEG and THIS (EXPR_UNARY_OPS, EXPR_UNARY_OPS_TOKEN); EXPR_UNARY reads the next token
; first, EXPR_UNARY_TOKEN starts from the token in AX.
EXPR_UNARY:	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	EXPR_SIGNED
	jmp	EXPR_UNARY_OPS
EXPR_UNARY_TOKEN:	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	EXPR_UNARY_PLUS
	jmp	EXPR_UNARY_OPS_TOKEN
; EXPR_SIGNED, EXPR_UNARY_PLUS, EXPR_UNARY_MINUS: a term with any leading unary + and - signs (-
; through NEGATE_OPERAND; "Need expression" when nothing follows a sign); EXPR_UNARY_PLUS and
; EXPR_UNARY_MINUS start with the token already in AX. After the signs, in Ideal mode (MODEF_IDEAL)
; HIGH and LOW (HIGH_BODY, LOW_BODY), the keyword operators OFFSET, SEG, THIS, "[", "(", LENGTH,
; SIZE, MASK and WIDTH (EXPR_TERM_OP), else EXPR_TERM; in MASM mode EXPR_MEMBER_CHAIN. Carry when
; there is no term.
EXPR_SIGNED:	call	NEXT_TOKEN
	jb	EXPR_UNARY_TOKEN_RET
EXPR_UNARY_PLUS:	cmp	ax, word ptr ds:[KW_PLUS]	; "+"
	jne	EXPR_UNARY_MINUS
	add	si, 2
	call	EXPR_SIGNED
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	clc
; EXPR_UNARY_TOKEN_RET: return: a jump island placed after EXPR_UNARY_TOKEN.
EXPR_UNARY_TOKEN_RET:	ret
EXPR_UNARY_MINUS:	cmp	ax, word ptr ds:[KW_MINUS]	; "-"
	jne	@@2
	add	si, 2
	call	EXPR_SIGNED
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	jmp	NEGATE_OPERAND
@@2:	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	EXPR_HIGH_LOW
	jmp	EXPR_MEMBER_CHAIN
; EXPR_HIGH_LOW_NEXT, EXPR_HIGH_LOW: Ideal mode's HIGH and LOW before a term (HIGH_BODY, LOW_BODY),
; else EXPR_TERM_LEVEL, from the next token or the one in AX.
EXPR_HIGH_LOW_NEXT:	call	NEXT_TOKEN
	jb	EXPR_HIGH_LOW_RET
EXPR_HIGH_LOW:	cmp	ax, word ptr ds:[KW_HIGH]	; "HIGH"
	jne	@@2
	add	si, 2
	call	EXPR_HIGH_LOW_NEXT
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	jmp	HIGH_BODY
@@2:	cmp	ax, word ptr ds:[KW_LOW]	; "LOW"
	jne	EXPR_TERM_LEVEL
	add	si, 2
	call	EXPR_HIGH_LOW_NEXT
	jae	@@3
	call	ERROR_NEED_EXPRESSION
@@3:	jmp	LOW_BODY
EXPR_HIGH_LOW_RET:	ret
; EXPR_TERM_LEVEL: Ideal mode's term: a keyword operator (EXPR_TERM_OP) or EXPR_TERM.
EXPR_TERM_LEVEL:	push	ss
	pop	es
	mov	di, KW_OFFSET
	mov	cx, 9
	repne scasw
	je	EXPR_TERM_OP
; EXPR_TERM: a term's symbol: $, NOTHING, or a symbol's value; carry when the token is a character.
EXPR_TERM:	and	ah, ah
	je	@@3
	add	si, 2
	cmp	ax, word ptr ds:[KW_DOLLAR]	; "$"
	je	@@1
	cmp	ax, word ptr ds:[KW_NOTHING]	; "NOTHING"
	je	@@2
	jmp	TERM_SYMBOL
@@1:	jmp	TERM_DOLLAR
@@2:	jmp	NEW_OPERAND
@@3:	stc
	ret
; EXPR_TERM_OP: a term's keyword operator (TERM_OP_HANDLERS).
EXPR_TERM_OP:	add	si, 2
	sub	di, KW_OFFSET+2
	jmp	word ptr [di+TERM_OP_HANDLERS]
; TERM_OFFSET, TERM_SEG, TERM_THIS, TERM_LENGTH, TERM_SIZE, TERM_MASK, TERM_WIDTH: a term's operator
; (TERM_OP_HANDLERS, by the keywords at KW_OFFSET): its operand parsed, then its value.
TERM_OFFSET:	call	PARSE_EXPR_IDEAL
	jae	@@1
	call	ERROR_NEED_POINTER_EXPR
@@1:	jmp	EVAL_OFFSET
TERM_SEG:	call	PARSE_EXPR_IDEAL
	jae	@@1
	call	ERROR_NEED_POINTER_EXPR
@@1:	jmp	EVAL_SEG
TERM_SIZE:	call	NEXT_TOKEN
	jb	TERM_RETRY_SYMBOL
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL
	add	si, 2
	jmp	EVAL_SIZE
TERM_LENGTH:	call	NEXT_TOKEN
	jb	TERM_RETRY_SYMBOL
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL
	add	si, 2
	jmp	EVAL_LENGTH
; TERM_RETRY_SYMBOL: back up a token and take it as a plain symbol term (for SIZE, LENGTH, MASK,
; WIDTH without a name).
TERM_RETRY_SYMBOL:	sub	si, 2
	call	NEXT_TOKEN
	add	si, 2
	jmp	TERM_SYMBOL
TERM_MASK:	call	NEXT_TOKEN
	jb	TERM_RETRY_SYMBOL
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL
	add	si, 2
	jmp	EVAL_MASK
TERM_WIDTH:	call	NEXT_TOKEN
	jb	TERM_RETRY_SYMBOL
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL
	add	si, 2
	jmp	EVAL_WIDTH
TERM_THIS:	call	TYPE_PREFIX_TOKEN
	jae	@@1
	mov	cx, E_BAD_TYPE
	call	PARSE_ERROR
	call	NEW_MEMORY_OPERAND
@@1:	jmp	TERM_LOCATION
; TERM_BRACKET: Ideal mode's term "[...]": the expression up to "]", made a memory operand
; (CONVERT_TO_MEMORY). "Expression too complex" past EXPR_STACK_LIMIT.
TERM_BRACKET:	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]
	jb	IDEAL_EXPR_TOO_COMPLEX
	call	PARSE_EXPR_IDEAL
	jae	@@1
	call	ERROR_NEED_POINTER_EXPR
@@1:	call	NEXT_TOKEN
	jb	@@2
	cmp	ax, word ptr ds:[KW_RBRACKET]
	jne	@@2
	add	si, 2
	jmp	short @@3
@@2:	call	ERROR_NEED_BRACKET
@@3:	jmp	CONVERT_TO_MEMORY
; TERM_PAREN: Ideal mode's term "(...)": the expression up to ")" (PARSE_EXPR_IDEAL; "Need
; expression", "Need right parenthesis"); carry clear.
TERM_PAREN	label	near
	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]
	jb	IDEAL_EXPR_TOO_COMPLEX
	call	PARSE_EXPR_IDEAL
	jae	@@4
	call	ERROR_NEED_EXPRESSION
@@4:	call	NEXT_TOKEN
	jb	@@5
	cmp	ax, word ptr ds:[KW_RPAREN]
	jne	@@5
	add	si, 2
	jmp	short @@6
@@5:	call	ERROR_NEED_PAREN
@@6:	clc
	ret
; IDEAL_EXPR_TOO_COMPLEX: fatal error "Expression too complex", for TERM_BRACKET and TERM_PAREN.
IDEAL_EXPR_TOO_COMPLEX:	mov	cx, E_EXPRESSION_TOO_COMPLEX+ERRF_FATAL
	jmp	ERROR_REPORT
; PARSE_EXPR_MASM: an expression by MASM's grammar: SHORT, .TYPE (errors held off, ERRORS_HELD_OFF),
; SMALL and LARGE (.386), else EXPR_OR_LEVEL. ES:BP the operand; carry when there is none.
PARSE_EXPR_MASM:	call	NEXT_TOKEN
	jb	@@5
	and	ah, ah
	je	@@3
	add	si, 2
	push	ax
	push	dx
	call	NEXT_TOKEN
	jb	@@1
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	je	@@1
	cmp	ax, word ptr ds:[KW_RBRACKET]	; "]"
	je	@@1
	cmp	ax, word ptr ds:[KW_RPAREN]	; ")"
	jne	@@2
@@1:	sub	si, 2
	pop	dx
	pop	ax
	jmp	EXPR_TERM
@@2:	sub	si, 2
	pop	dx
	pop	ax
@@3:	cmp	ax, word ptr ds:[KW_SHORT]	; "SHORT"
	je	@@6
	cmp	ax, word ptr ds:[KW_DOT_TYPE]	; ".TYPE"
	je	@@8
	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	cmp	ax, word ptr ds:[KW_SMALL]	; "SMALL"
	je	@@10
	cmp	ax, word ptr ds:[KW_LARGE]	; "LARGE"
	je	@@12
@@4:	jmp	EXPR_OR_LEVEL
@@5:	ret
@@6:	add	si, 2
	call	PARSE_EXPR_MASM
	jae	@@7
	call	ERROR_NEED_EXPRESSION
@@7:	jmp	OPERAND_SHORT
@@8:	add	si, 2
	mov	al, byte ptr ds:[ERRORS_HELD_OFF]
	push	ax
	mov	byte ptr ds:[ERRORS_HELD_OFF], 0FFh
	call	PARSE_EXPR_MASM
	jae	@@9
	call	ERROR_NEED_EXPRESSION
@@9:	call	EVAL_DOT_TYPE
	pop	ax
	mov	byte ptr ds:[ERRORS_HELD_OFF], al
	ret
@@10:	add	si, 2
	call	PARSE_EXPR_MASM
	jae	@@11
	call	ERROR_NEED_EXPRESSION
@@11:	jmp	OPERAND_SMALL
@@12:	add	si, 2
	call	PARSE_EXPR_MASM
	jae	@@13
	call	ERROR_NEED_EXPRESSION
@@13:	jmp	OPERAND_LARGE
; EXPR_UNARY_OPS, EXPR_UNARY_OPS_TOKEN: MASM mode's unary level: the unary operators TYPE, HIGH,
; LOW, OFFSET, SEG and THIS (the keywords at KW_TYPE, the handlers in UNARY_OP_HANDLERS,
; UNARY_OP_DISPATCH); otherwise a term with its ":" overrides (EXPR_COLON_CHAIN), and when PTR
; follows it, "type PTR expression" (PTR_OPERAND). EXPR_UNARY_OPS_TOKEN starts with the token
; already in AX. Carry when there is no term.
EXPR_UNARY_OPS:	call	NEXT_TOKEN
	jb	EXPR_UNARY_OPS_TOKEN_RET
EXPR_UNARY_OPS_TOKEN:	push	ss
	pop	es
	mov	di, KW_TYPE
	mov	cx, 6
	repne scasw
	je	UNARY_OP_DISPATCH
	call	EXPR_COLON_CHAIN
	jb	EXPR_UNARY_OPS_TOKEN_RET
	call	NEXT_TOKEN
	jb	@@1
	cmp	ax, word ptr ds:[KW_PTR]	; "PTR"
	je	PTR_OPERAND
@@1:	clc
; EXPR_UNARY_OPS_TOKEN_RET: return: a jump island placed after EXPR_UNARY_OPS_TOKEN.
EXPR_UNARY_OPS_TOKEN_RET:	ret
; UNARY_OP_DISPATCH: a unary operator (CX its place in the list) through UNARY_OP_HANDLERS.
UNARY_OP_DISPATCH:	add	si, 2
	sub	di, KW_TYPE+2
	jmp	word ptr [di+UNARY_OP_HANDLERS]
; PTR_OPERAND: MASM's "type PTR expression", reached from EXPR_UNARY_OPS_TOKEN when PTR follows the
; left term: PTR stepped over, the right operand parsed (UNARY_OPERAND; "Need expression" when
; missing), then OPERAND_PTR_MASM gives it the left operand's size.
PTR_OPERAND:	add	si, 2
	push	es
	push	bp
	call	UNARY_OPERAND
	pop	di
	pop	ax
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	jmp	OPERAND_PTR_MASM
; UNARY_HIGH: HIGH's operand parsed ("Need expression" when missing), then HIGH_OPERAND.
UNARY_HIGH:	call	UNARY_OPERAND
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	jmp	HIGH_OPERAND
; UNARY_LOW: LOW's operand parsed ("Need expression" when missing), then LOW_OPERAND.
UNARY_LOW:	call	UNARY_OPERAND
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	jmp	LOW_OPERAND
; UNARY_OFFSET: OFFSET's operand parsed ("Need expression" when missing), then OFFSET_OPERAND.
UNARY_OFFSET:	call	UNARY_OPERAND
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	jmp	OFFSET_OPERAND
; UNARY_SEG: SEG's operand parsed ("Need expression" when missing), then SEG_OPERAND.
UNARY_SEG:	call	UNARY_OPERAND
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	jmp	SEG_OPERAND
; UNARY_THIS: THIS's operand parsed ("Need expression" when missing), then THIS_TYPE.
UNARY_THIS:	call	UNARY_OPERAND
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	jmp	THIS_TYPE
; UNARY_TYPE: TYPE's operand parsed ("Need expression" when missing), then EVAL_TYPE.
UNARY_TYPE:	call	UNARY_OPERAND
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	jmp	EVAL_TYPE
; UNARY_OPERAND: an operand in MASM mode: a unary operator's operand (UNARY_TYPE . UNARY_THIS), the
; right side of PTR (PTR_OPERAND) and a member after "." (EXPR_MEMBER_CHAIN): a name followed by
; ",", "]" or ")" is a plain term (EXPR_TERM); anything else goes through EXPR_UNARY_OPS_TOKEN, so
; unary operators nest. Carry when there is no token.
UNARY_OPERAND:	call	NEXT_TOKEN
	jb	@@4
	and	ah, ah
	je	@@3
	add	si, 2
	push	ax
	push	dx
	call	NEXT_TOKEN
	jb	@@1
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	je	@@1
	cmp	ax, word ptr ds:[KW_RBRACKET]	; "]"
	je	@@1
	cmp	ax, word ptr ds:[KW_RPAREN]	; ")"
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
	jb	@@3
@@1:	call	NEXT_TOKEN
	jb	@@2
	cmp	ax, word ptr ds:[KW_COLON]
	je	@@4
@@2:	clc
@@3:	ret
@@4:	add	si, 2
	push	es
	push	bp
	call	EXPR_SIGNED
	pop	di
	pop	ax
	jae	@@5
	call	ERROR_NEED_EXPRESSION
@@5:	call	EXPR_SEGMENT_OVERRIDE
	jmp	@@1
; EXPR_MEMBER_CHAIN: MASM's term (MASM_TERM) with any "[...]" or "(...)" after it added (EXPR_ADD),
; and a ".member" (EXPR_ADD, OPERAND_MEMBER_ACCESS), which ends it; carry when there is no term.
EXPR_MEMBER_CHAIN:	call	MASM_TERM
	jb	@@3
@@1:	call	NEXT_TOKEN
	jb	@@2
	cmp	ax, word ptr ds:[KW_DOT]
	je	@@6
	cmp	ax, word ptr ds:[KW_LBRACKET]
	je	@@4
	cmp	ax, word ptr ds:[KW_LPAREN]
	je	@@4
@@2:	clc
@@3:	ret
@@4:	push	es
	push	bp
	call	MASM_TERM
	pop	di
	pop	ax
	jae	@@5
	mov	es, ax
	mov	bp, di
	jmp	@@2
@@5:	call	EXPR_ADD
	jmp	@@1
@@6:	add	si, 2
	push	es
	push	bp
	call	UNARY_OPERAND
	pop	di
	pop	ax
	jae	@@7
	call	ERROR_NEED_EXPRESSION
@@7:	call	EXPR_ADD
	jmp	OPERAND_MEMBER_ACCESS
; MASM_TERM: MASM's "[", "(", LENGTH, SIZE, MASK and WIDTH through MASM_TERM_HANDLERS (the keywords
; at KW_LBRACKET), else EXPR_TERM.
MASM_TERM:	push	ss
	pop	es
	mov	di, KW_LBRACKET
	mov	cx, 6
	repne scasw
	je	@@1
	jmp	EXPR_TERM
@@1:	add	si, 2
	sub	di, KW_LBRACKET+2
	jmp	word ptr [di+MASM_TERM_HANDLERS]
; OP_BRACKET: MASM's "[...]": the expression up to "]" (PARSE_EXPR_MASM; "Need right square
; bracket"), marked as bracketed.
OP_BRACKET:	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]
	jb	@@7
	call	PARSE_EXPR_MASM
	jae	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	call	NEXT_TOKEN
	jb	@@2
	cmp	ax, word ptr ds:[KW_RBRACKET]	; "]"
	jne	@@2
	add	si, 2
	jmp	short @@3
@@2:	call	ERROR_NEED_BRACKET
@@3:	jmp	OPERAND_MARK_BRACKETED
; OP_PAREN: MASM's "(...)", as a term or after one: the expression up to ")" (PARSE_EXPR_MASM; "Need
; expression", "Need right parenthesis"; "Expression too complex" past EXPR_STACK_LIMIT); carry
; clear.
OP_PAREN	label	near
	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]
	jb	@@7
	call	PARSE_EXPR_MASM
	jae	@@4
	call	ERROR_NEED_EXPRESSION
@@4:	call	NEXT_TOKEN
	jb	@@5
	cmp	ax, word ptr ds:[KW_RPAREN]
	jne	@@5
	add	si, 2
	jmp	short @@6
@@5:	call	ERROR_NEED_PAREN
@@6:	clc
	ret
@@7:	mov	cx, E_EXPRESSION_TOO_COMPLEX+ERRF_FATAL
	jmp	ERROR_REPORT
; OP_LENGTH: the operator LENGTH.
OP_LENGTH:	call	NEXT_TOKEN
	jb	TERM_RETRY_SYMBOL_OP
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL_OP
	add	si, 2
	jmp	EVAL_LENGTH
; TERM_RETRY_SYMBOL_OP: back up a token and take it as a plain symbol term (for LENGTH, WIDTH, SIZE,
; MASK without a name).
TERM_RETRY_SYMBOL_OP:	sub	si, 2
	call	NEXT_TOKEN
	add	si, 2
	jmp	TERM_SYMBOL
; OP_WIDTH: the operator WIDTH.
OP_WIDTH:	call	NEXT_TOKEN
	jb	TERM_RETRY_SYMBOL_OP
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL_OP
	add	si, 2
	jmp	EVAL_WIDTH
; OP_SIZE: the operator SIZE.
OP_SIZE:	call	NEXT_TOKEN
	jb	TERM_RETRY_SYMBOL_OP
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL_OP
	add	si, 2
	jmp	EVAL_SIZE
; OP_MASK: the operator MASK.
OP_MASK:	call	NEXT_TOKEN
	jb	TERM_RETRY_SYMBOL_OP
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
; PARSE_ERROR: the expression error CX: reported, or (in a trial parse, TRIAL_PARSE_ACTIVE) the
; parse given up back to its start.
PARSE_ERROR:	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0
	jne	@@1
	jmp	ERROR_REPORT
@@1:	and	byte ptr ds:[LINE_STATUS_FLAGS], not LINEF_FORWARD_REF
	stc
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]
	ret
SEG1	ends
	end
