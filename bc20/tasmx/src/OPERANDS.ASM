; OPERANDS.ASM: operands and expressions as values. An operand record (NEW_OPERAND; OPND_ in
; RECORDS.INC) holds a value, its type and the registers and segment of an address. The TERM_
; routines make one from a name, a register or a number, the EXPR_ and EVAL_ routines work out an
; operator, the others compare types and give errors. The parser that calls them is EXPRESS.ASM.
; ASSUME's state is kept here too.
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
; what this module gives the others
	public	OPERANDS_INIT, REGISTERS_INIT, FREE_KEPT_OPERANDS, RESET_OPERANDS, CS_ASSUMED_SEGMENT
	public	WRITE_OPERAND_TEXT, WRITE_SEGMENT_OPERAND, WRITE_OFFSET_OPERAND, WRITE_NAME_PLUS_OFFSET
	public	DEFAULT_SEG_ES, DEFAULT_SEG_DS, NEW_OPERAND, NEW_MEMORY_OPERAND, NEW_OPERAND_AX_DX
	public	SAME_VALUE, STORE_VALUE_INDIRECT, VALUE_SYMBOL, CLEAR_VALUE_SYMBOL, STORE_VALUE, LOAD_VALUE
	public	REGISTER_INDEX, RESOLVE_REGISTER_OPERAND, CHECK_UNDEFINED_OPERAND, EVAL_TYPE
	public	OPERAND_MARK_BRACKETED, OPERAND_RESOLVE, RESOLVE_TYPE_ONLY, CONVERT_TO_MEMORY
	public	MAKE_MEMORY_OPERAND, OPERAND_SMALL, OPERAND_LARGE, OPERAND_SHORT, OPERAND_MEMBER_ACCESS
	public	OPERAND_PTR_MASM, OPERAND_PTR_MEMORY, OPERAND_TYPE_HIGH, OPERAND_TYPE_LOW, TYPE_UNKNOWN
	public	TYPE_BYTE, TYPE_CODEPTR, TYPE_DATAPTR, TYPE_WORD, TYPE_DWORD, TYPE_QWORD, TYPE_PWORD
	public	TYPE_TBYTE, TYPE_SHORT, TYPE_PROC, TYPE_NEAR, TYPE_FAR, OPERAND_STRUC_TYPE
	public	OPERAND_SIZED_TYPE, OPERAND_UNDEFINED_TYPE, OPERAND_DOT_MEMBER, EXPR_SEGMENT_OVERRIDE
	public	EVAL_SYMTYPE, EVAL_DOT_TYPE, EXPR_OR, EXPR_XOR, EXPR_AND, EXPR_NOT, EXPR_EQ, EXPR_NE
	public	EXPR_LT, EXPR_LE, EXPR_GT, EXPR_GE, EXPR_ADD, EXPR_SUB, EXPR_MUL, EXPR_DIV, EXPR_MOD
	public	EXPR_SHR, EXPR_SHL, NEGATE_OPERAND, HIGH_OPERAND, HIGH_BODY, LOW_OPERAND, LOW_BODY
	public	EVAL_OFFSET, OFFSET_OPERAND, OPERAND_VALUE_FORM, SEG_OPERAND, EVAL_SEG, EVAL_SIZE
	public	EVAL_LENGTH, EVAL_MASK, EVAL_WIDTH, THIS_TYPE, TERM_DOLLAR, TERM_LOCATION, TERM_SYMBOL
	public	TERM_NEAR_LABEL, TERM_TYPE_OR_MACRO_NAME, TERM_UNDEFINED, TERM_STRUCTURE, TERM_STRUC_MEMBER
	public	TERM_SEGMENT_OR_GROUP, TERM_SEGMENT_NAME, TERM_EQU_VALUE, TERM_EQUALS_VALUE, TERM_EXTERNAL
	public	TERM_RECORD, TERM_RECORD_FIELD, TERM_DIGIT_NAME, CHECK_POINTER_KIND, NEED_SCALAR
	public	OPERAND_AS_POINTER, NOTE_UNDEFINED, PUSH_ARGUMENT_SIZE, ASSUME_NOTHING_FS_GS
	public	ASSUME_NOTHING_ALL
; routines of the other modules
	extrn	CHECK_NO_REGISTERS:near, CHECK_OPERAND_SIZE:near, CHECK_RANGE_32:near
	extrn	CHECK_REGISTER_NAME:near, CHECK_SIGNED_16:near, CHECK_UNSIGNED_16:near
	extrn	CHECK_VALUE_SIGN:near, DEFINE_EQUALS_VALUE:near, DEFINE_SEGREG_ASSUME:near
	extrn	DOLLAR_LOCATION:near, ERROR_NOT_SCALAR:near, ERROR_REPORT:near, ERROR_REPORT_CLEAR:near
	extrn	FIND_KEYWORDS:near, FIND_OR_ADD_SYMBOL:near, FIND_STRUC_MEMBER:near, GLOBAL_TYPE:near
	extrn	IS_ADDRESS_SYMBOL:near, IS_EXTERNAL_SYMBOL:near, IS_REGISTER_SYMBOL:near
	extrn	LABEL_DEFINED_HERE:near, LABEL_LOCATION:near, LOAD_EQUATE_VALUE:near, LOAD_KEYWORDS:near
	extrn	MAKE_NUMBERED_NAME:near, NEED_ABSOLUTE:near, NEED_PLAIN_VALUE:near, NEED_POINTER_SIZE:near
	extrn	NOTE_UNDEFINED_VALUE:near, OPERAND_BASE_SEGMENT:near, OPERAND_FRAME:near
	extrn	OUTERMOST_SEGMENT:near, PUSH_OPERAND_SIZE:near, RECORD_FIELD_SHIFT:near
	extrn	RECORD_INIT_VALUE:near, RECORD_TYPE_INFO:near, RESOLVE_OPERAND:near, SAME_SIZE_IF_KNOWN:near
	extrn	SEGMENT_FRAME:near, SEGMENT_FRAME_SYMBOL:near, SEGMENT_USE32_FLAG:near, SIGNED_DIV:near
	extrn	SIGNED_MOD:near, SIGNED_MUL:near, SIZE_FROM_TYPE:near, STRUC_MEMBER_FIELDS:near
	extrn	SYMBOL_CURRENT_VALUE:near, SYMBOL_KIND:near, SYMBOL_LENGTH:near, SYMBOL_MASK:near
	extrn	SYMBOL_NAME:near, SYMBOL_SIZE:near, SYMBOL_WIDTH:near, TYPE_SIZE:near, VALUE_ERROR:near
	extrn	WARN_NEEDS_BRACKETS:near, XREF_NOTE_USE:near
	extrn	ADDRESS_HANDLE:far, ALLOC_BLOCK:far, FREE_BLOCK:far, HANDLE_ADDRESS:far, LIST_CODE_TEXT:far
	extrn	LIST_NUMBER:far, PUT_CODE_CHAR:far
; the variables and tables of DATA.ASM this module uses
	extrn	ANON_LABEL_COUNTER:abs, CURRENT_SEGMENT:abs, CURRENT_STRUCTURE:abs, DEFAULT_SEGMENT_REG:abs
	extrn	DOT_TYPE_NAME:abs, ERRORS_HELD_OFF:abs, FIRST_REGISTER_SYMBOL:abs, FIRST_TYPE_SYMBOL:abs
	extrn	HEAP_SEGMENTS:abs, KEPT_OPERAND_LEFT:abs, KEPT_OPERAND_NEXT:abs, KW_CODEPTR:abs
	extrn	KW_DATAPTR:abs, KW_DOT:abs, KW_OFFSET:abs, KW_PROC:abs, LABEL_LOCATION_BP:abs
	extrn	LEFT_OPERAND:abs, LINE_STATUS_FLAGS:abs, LOCATION_CHANGED:abs, MIDDLE_OPERAND:abs
	extrn	MODEL_AND_LANGUAGE:abs, MODE_FLAGS:abs, OPERAND_BLOCK_LIST:abs, OPERAND_POOL_LEFT:abs
	extrn	OPERAND_POOL_NEXT:abs, OPERAND_TEXT_HANDLERS:abs, PASS_FLAGS:abs, RADIX_AND_STACK_FLAGS:abs
	extrn	REGISTER_NAMES:abs, REGISTER_SYMBOLS:abs, REG_CS:abs, REG_DS:abs, REG_ES:abs
	extrn	RIGHT_OPERAND:abs, SEGMENT_SYMBOLS:abs, SEGREG_AND_FPU_NAMES:abs, SYMBOLS_CLEARED:abs
	extrn	SYM_AT_AT:abs, SYM_AT_B:abs, SYM_AT_F:abs, TERM_KIND_HANDLERS:abs, TRIAL_PARSE_ACTIVE:abs
	extrn	TRIAL_PARSE_SP:abs, TYPE_NAMES:abs, TYPE_NAME_VALUES:abs, WARNING_FLAGS:abs
SEG1	segment byte public 'CODE'
	assume	cs:SEG1
; OPERANDS_INIT, REGISTERS_INIT: from ASSEMBLE_INIT, when assembling starts (not per pass).
; OPERANDS_INIT empties the kept-operand pool (KEPT_OPERAND_LEFT := 0). REGISTERS_INIT empties the
; operand pool (OPERAND_BLOCK_LIST, OPERAND_POOL_LEFT), clears the 0Dh words at SYMBOLS_CLEARED,
; loads the register and type keyword symbols (FIRST_REGISTER_SYMBOL, FIRST_TYPE_SYMBOL), fills the
; register symbol table at REGISTER_SYMBOLS and the segment register, emulator fixup and instruction
; symbol table at SEGMENT_SYMBOLS, assumes NOTHING for every segment register, defines the symbol
; .TYPE as 0 and makes DS the default segment register.
OPERANDS_INIT:	xor	ax, ax
	mov	word ptr ds:[KEPT_OPERAND_LEFT], ax
	ret
REGISTERS_INIT:	xor	ax, ax
	mov	word ptr ds:[OPERAND_BLOCK_LIST], ax
	mov	word ptr ds:[OPERAND_POOL_LEFT], ax
	mov	di, SYMBOLS_CLEARED
	push	ds
	pop	es
	mov	cx, 0Dh
	rep stosw
	mov	bx, REGISTER_NAMES
	mov	cx, 2Ch
	call	LOAD_KEYWORDS
	mov	word ptr ds:[FIRST_REGISTER_SYMBOL], ax
	mov	bx, TYPE_NAMES
	mov	cx, 0Ah
	call	LOAD_KEYWORDS
	mov	word ptr ds:[FIRST_TYPE_SYMBOL], ax
	mov	di, REGISTER_SYMBOLS
	mov	bx, REGISTER_NAMES
	mov	cx, 2Ch
	xor	al, al
	call	FIND_KEYWORDS
	mov	di, SEGMENT_SYMBOLS
	mov	bx, SEGREG_AND_FPU_NAMES
	mov	cx, 1Bh
	xor	al, al
	call	FIND_KEYWORDS
	call	ASSUME_NOTHING_ALL
	mov	si, DOT_TYPE_NAME+06h
	mov	bx, DOT_TYPE_NAME
	mov	cx, 1
@@1:	push	cx
	mov	cl, byte ptr [bx]
	inc	bx
	push	bx
	xor	ch, ch
	push	cx
	call	FIND_OR_ADD_SYMBOL
	pop	cx
	pop	bx
	add	bx, cx
	push	ax
	call	NEW_OPERAND
	pop	dx
	lodsb
	cbw
	mov	word ptr es:[bp+OPND_VALUE], ax
	call	far ptr ADDRESS_HANDLE
	push	ax
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	push	si
	push	bx
	call	DEFINE_EQUALS_VALUE
	pop	bx
	pop	si
	pop	cx
	loop	@@1
	mov	ax, word ptr ds:[REG_DS]
	mov	word ptr ds:[DEFAULT_SEGMENT_REG], ax
	ret

; FREE_KEPT_OPERANDS: give back the unused paragraphs of the kept-operand pool (KEPT_OPERAND_NEXT,
; KEPT_OPERAND_LEFT: the operands STORE_VALUE keeps in symbol values), so the next STORE_VALUE
; starts a new block; carry clear when something was freed, set when nothing was left.
FREE_KEPT_OPERANDS:	mov	dx, word ptr ds:[KEPT_OPERAND_LEFT]
	and	dx, dx
	je	@@1
	mov	word ptr ds:[KEPT_OPERAND_LEFT], 0
	mov	ax, word ptr ds:[KEPT_OPERAND_NEXT]
	call	far ptr FREE_BLOCK
	clc
	ret
@@1:	stc
	ret

; RESET_OPERANDS: start the operand pool again from its first (oldest) block: the newer blocks
; chained before it on OPERAND_BLOCK_LIST are freed, and OPERAND_POOL_NEXT and OPERAND_POOL_LEFT
; are set to that block's space after its one-paragraph header.
RESET_OPERANDS:	mov	cx, word ptr ds:[OPERAND_BLOCK_LIST]
	jcxz	@@1
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+OPOOL_NEXT]
	and	ax, ax
	jne	@@2
	mov	ax, cx
	inc	ax
	mov	word ptr ds:[OPERAND_POOL_NEXT], ax
	mov	ax, word ptr es:[bp+OPOOL_PARAS]
	dec	ax
	mov	word ptr ds:[OPERAND_POOL_LEFT], ax
@@1:	ret
@@2:	mov	word ptr ds:[OPERAND_BLOCK_LIST], ax
	mov	ax, cx
	mov	dx, word ptr es:[bp+OPOOL_PARAS]
	call	far ptr FREE_BLOCK
	jmp	RESET_OPERANDS

; CS_ASSUMED_SEGMENT: the segment CS is assumed to, checked against the current one.
CS_ASSUMED_SEGMENT:	mov	ax, word ptr ds:[REG_CS]
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_CURRENT_VALUE
	call	far ptr HANDLE_ADDRESS
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@3
	mov	al, byte ptr es:[bp+OPND_RELOC]
	cmp	al, 4
	jne	@@3
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@2
	cmp	ax, word ptr es:[bp+OPND_SEGMENT]
	je	@@2
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	OUTERMOST_SEGMENT
	pop	bp
	pop	es
	cmp	ax, word ptr es:[bp+OPND_SEGMENT]
	je	@@2
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_FRAME_SYMBOL
	pop	bp
	pop	es
	cmp	ax, word ptr es:[bp+OPND_SEGMENT]
	jmp	short @@2
@@1:	xor	al, al
@@2:	mov	ax, word ptr es:[bp+OPND_SEGMENT]
	mov	bx, word ptr es:[bp+OPND_SEGMENT_VALUE]
	ret
@@3:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	xor	bx, bx
	ret

; WRITE_OPERAND_TEXT: the operand ES:BP written as text to the listing (OFFSET, a [ ] address,
; names and offsets).
WRITE_OPERAND_TEXT:	test	byte ptr es:[bp+OPND_STATE], OPSTF_OFFSET
	je	@@1
	push	es
	push	bp
	mov	ax, word ptr ds:[KW_OFFSET]
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	call	far ptr LIST_CODE_TEXT
	mov	al, ' '
	call	far ptr PUT_CODE_CHAR
	pop	bp
	pop	es
@@1:	test	word ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY+OPSTF_BRACKETS*256
	je	@@2
	push	es
	push	bp
	mov	al, '['
	call	far ptr PUT_CODE_CHAR
	pop	bp
	pop	es
	call	@@2
	push	es
	push	bp
	mov	al, ']'
	call	far ptr PUT_CODE_CHAR
	pop	bp
	pop	es
	ret
@@2:	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	xor	ah, ah
	shl	ax, 1
	mov	bx, ax
	jmp	word ptr [bx+OPERAND_TEXT_HANDLERS]

; WRITE_SEGMENT_OPERAND, WRITE_BASE_NAMES, WRITE_FRAME_NAME: WRITE_OPERAND_TEXT's parts: a
; "segment:offset" operand, its base and index registers' names (and "*n"), its frame or group's
; name.
WRITE_SEGMENT_OPERAND:	call	WRITE_FRAME_NAME
	push	es
	push	bp
	mov	al, ':'
	call	far ptr PUT_CODE_CHAR
	pop	bp
	pop	es
WRITE_OFFSET_OPERAND	label	near
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	je	@@3
	call	WRITE_BASE_NAMES
	mov	ax, word ptr es:[bp+OPND_VALUE]
	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	je	@@4
	cmp	byte ptr es:[OPND_VALUE_TOP], 0
	jne	@@3
	push	es
	push	bp
	mov	al, '+'
	call	far ptr PUT_CODE_CHAR
	pop	bp
	pop	es
@@3:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	jne	@@5
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	dx, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	cl, byte ptr es:[bp+OPND_VALUE_TOP]
	mov	ch, byte ptr es:[bp+OPND_RELOC]
	push	es
	push	bp
	call	far ptr LIST_NUMBER
	pop	bp
	pop	es
@@4:	ret
@@5:	push	es
	push	bp
	mov	ax, word ptr es:[bp+OPND_NUMBER_NAME]
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	call	far ptr LIST_CODE_TEXT
	pop	bp
	pop	es
	ret
; WRITE_NAME_PLUS_OFFSET: for address kind 4 (a segment value; OPERAND_TEXT_HANDLERS entry 4): the
; name of the operand's frame (OPND_FRAME) and "+n" for a nonzero value, written as text.
WRITE_NAME_PLUS_OFFSET	label	near
	mov	ax, word ptr es:[bp+OPND_FRAME]
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	call	far ptr LIST_CODE_TEXT
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+OPND_VALUE]
	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	je	@@6
	push	es
	push	bp
	mov	al, '+'
	call	far ptr PUT_CODE_CHAR
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	dx, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	cl, byte ptr es:[bp+OPND_VALUE_TOP]
	push	es
	push	bp
	call	far ptr LIST_NUMBER
	pop	bp
	pop	es
@@6:	ret
WRITE_BASE_NAMES	label	near
@@7:	push	es
	push	bp
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	call	far ptr LIST_CODE_TEXT
	pop	bp
	pop	es
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_SCALE
	je	@@8
	push	es
	push	bp
	mov	al, '*'
	call	far ptr PUT_CODE_CHAR
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+OPND_SCALE]
	xor	dx, dx
	mov	cx, dx
	push	es
	push	bp
	call	far ptr LIST_NUMBER
	pop	bp
	pop	es
@@8:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_INDEX
	je	@@9
	push	es
	push	bp
	mov	al, '+'
	call	far ptr PUT_CODE_CHAR
	pop	bp
	pop	es	; (*1)
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OPND_INDEX]
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	call	far ptr LIST_CODE_TEXT
	pop	bp
	pop	es
@@9:	ret
; WRITE_FRAME_NAME: the name of the operand's override (OPND_OVERRIDE), else of its frame
; (OPND_FRAME), written, then "+n" for a nonzero segment part OPND_SEGMENT_VALUE.
WRITE_FRAME_NAME	label	near
@@10:	mov	ax, word ptr es:[bp+OPND_OVERRIDE]
	and	ax, ax
	jne	@@11
	mov	ax, word ptr es:[bp+OPND_FRAME]
@@11:	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	call	far ptr LIST_CODE_TEXT
	pop	bp
	pop	es
	cmp	word ptr es:[bp+OPND_SEGMENT_VALUE], 0
	je	@@12
	push	es
	push	bp
	mov	al, '+'
	call	far ptr PUT_CODE_CHAR
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+OPND_SEGMENT_VALUE]
	cwd
	mov	cl, dl
	push	es
	push	bp
	call	far ptr LIST_NUMBER
	pop	bp
	pop	es
@@12:	ret

; DEFAULT_SEG_ES, DEFAULT_SEG_DS: the default segment register for the operand
; ([DEFAULT_SEGMENT_REG]).
DEFAULT_SEG_ES:	mov	ax, word ptr ds:[REG_ES]
	mov	word ptr ds:[DEFAULT_SEGMENT_REG], ax
	ret
DEFAULT_SEG_DS:	mov	ax, word ptr ds:[REG_DS]
	mov	word ptr ds:[DEFAULT_SEGMENT_REG], ax
	ret

; NEW_OPERAND: ES:BP = a cleared operand record (3 paragraphs) from the operand pool
; ([OPERAND_POOL_NEXT], [OPERAND_POOL_LEFT] left), refilled 61h paragraphs at a time.
NEW_OPERAND:	cmp	word ptr ds:[OPERAND_POOL_LEFT], 0
	je	OPERAND_POOL_REFILL
; NEW_OPERAND_TAKE: NEW_OPERAND with the pool not empty: ES:BP = the next 3-paragraph record,
; cleared.
NEW_OPERAND_TAKE:	mov	ax, word ptr ds:[OPERAND_POOL_NEXT]
	call	far ptr HANDLE_ADDRESS
	mov	ax, 3
	add	word ptr ds:[OPERAND_POOL_NEXT], ax
	sub	word ptr ds:[OPERAND_POOL_LEFT], ax
; CLEAR_OPERAND: clear the operand record at ES:BP (14h words), its OPND_SCALE set to 1.
CLEAR_OPERAND:	xor	ax, ax
	mov	di, bp
	mov	cx, 14h
	rep stosw
	mov	byte ptr es:[bp+OPND_SCALE], 1
	ret
; OPERAND_POOL_REFILL: refill the operand pool with a new 61h-paragraph block (chained on
; OPERAND_BLOCK_LIST), then go back to NEW_OPERAND_TAKE.
OPERAND_POOL_REFILL:	mov	ax, 61h
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	call	far ptr HANDLE_ADDRESS
	mov	word ptr es:[bp+OPOOL_PARAS], cx
	dec	cx
	mov	word ptr ds:[OPERAND_POOL_LEFT], cx
	mov	cx, word ptr ds:[OPERAND_BLOCK_LIST]
	mov	word ptr es:[bp+OPOOL_NEXT], cx
	mov	word ptr ds:[OPERAND_BLOCK_LIST], ax
	inc	ax
	mov	word ptr ds:[OPERAND_POOL_NEXT], ax
	jmp	NEW_OPERAND_TAKE

; NEW_MEMORY_OPERAND: a stand-in operand after a missing type or pointer expression (THIS and
; LABEL after "Missing or illegal type specifier", ERROR_NEED_POINTER_EXPR): a new operand passed
; through CHECK_POINTER_KIND and OPERAND_AS_POINTER; AL = 0.
NEW_MEMORY_OPERAND:	call	NEW_OPERAND
	call	CHECK_POINTER_KIND
	call	OPERAND_AS_POINTER
	xor	al, al
	ret
; NEW_OPERAND_AX_DX: ES:BP = a new operand (NEW_OPERAND) with the value DX:AX (OPND_VALUE,
; OPND_VALUE_HIGH).
NEW_OPERAND_AX_DX:	mov	bx, ax
	call	NEW_OPERAND
	mov	word ptr es:[bp+OPND_VALUE], bx
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx
	ret

; SAME_VALUE: zero flag when the operand AX has the value of the record at ES:DI (an EQU's value
; checked again in a later pass). A short record compares OPND_VALUE, OPND_VALUE_HIGH and
; OPND_VALUE_TOP (an operand with OPND_FLAGS set differs); a kept-operand record compares all 28h
; bytes. The zero flag is also returned, without comparing, when the operand or the record refers
; to an undefined symbol (OPND_SYMBOL, VALUE_UNDEF, or the kept operand's OPND_SYMBOL).
SAME_VALUE:	mov	dx, si
	push	es
	call	far ptr HANDLE_ADDRESS
	mov	si, bp
	push	es
	pop	ds
	pop	es
	cmp	word ptr [si+OPND_SYMBOL], 0
	jne	@@2
	cmp	byte ptr es:[di], 0
	je	@@1
	cmp	word ptr es:[di+VALUE_UNDEF], 0
	jne	@@2
	cmp	word ptr [si+OPND_FLAGS], 0
	jne	@@3
	mov	ax, word ptr [si+OPND_VALUE]
	cmp	ax, word ptr es:[di+VALUE_LOW]
	jne	@@3
	mov	ax, word ptr [si+OPND_VALUE_HIGH]
	cmp	ax, word ptr es:[di+VALUE_HIGH]
	jne	@@3
	mov	al, byte ptr [si+OPND_VALUE_TOP]
	cmp	al, byte ptr es:[di+VALUE_TOP]
	jmp	short @@3
@@1:	mov	ax, word ptr es:[di+VALUE_LOW]
	call	far ptr HANDLE_ADDRESS
	mov	di, bp
	cmp	word ptr es:[di+OPND_SYMBOL], 0
	jne	@@2
	mov	cx, 28h
	repe cmpsb
	mov	si, dx
	mov	ax, ss
	mov	ds, ax
	ret
@@2:	xor	al, al
@@3:	mov	si, dx
	push	ss
	pop	ds
	ret
; STORE_VALUE_INDIRECT: the value record at ES:DI made the operand AX again in a later pass: a short
; record through STORE_VALUE, a whole one by copying AX over its kept operand.
STORE_VALUE_INDIRECT:	cmp	byte ptr es:[di], 0
	jne	STORE_VALUE
	push	ax
	mov	ax, word ptr es:[di+VALUE_LOW]
	call	far ptr HANDLE_ADDRESS
	mov	di, bp
	pop	ax

; COPY_OPERAND: copy the operand AX (14h words) to ES:0.
COPY_OPERAND:	mov	dx, si
	push	es
	call	far ptr HANDLE_ADDRESS
	mov	si, bp
	push	es
	pop	ds
	pop	es
	mov	cx, 14h
	rep movsw
	mov	si, dx
	push	ss
	pop	ds
	ret

; VALUE_SYMBOL, CLEAR_VALUE_SYMBOL: a value record's symbol (OPND_SYMBOL, or its operand's), and
; clearing it.
VALUE_SYMBOL:	cmp	byte ptr es:[di], 0
	je	@@1
	mov	ax, word ptr es:[di+VALUE_UNDEF]
	ret
@@1:	push	es
	push	bp
	mov	ax, word ptr es:[di+VALUE_LOW]
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+OPND_SYMBOL]
	pop	bp
	pop	es
	ret
CLEAR_VALUE_SYMBOL:	cmp	byte ptr es:[di], 0
	je	@@1
	mov	word ptr es:[di+VALUE_UNDEF], 0
	ret
@@1:	push	es
	push	bp
	mov	ax, word ptr es:[di+VALUE_LOW]
	call	far ptr HANDLE_ADDRESS
	mov	word ptr es:[bp+OPND_SYMBOL], 0
	pop	bp
	pop	es
	ret
; STORE_VALUE: keep the operand AX's value at ES:DI: a short record (flag 1, overflow byte, value,
; symbol) when its +4 is 0, else flag 0 and a copy in the kept-operand pool.
STORE_VALUE:	push	es
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	pop	es
	cmp	word ptr ds:[bp+OPND_FLAGS], 0
	jne	@@1
	mov	ax, word ptr ds:[bp+OPND_SYMBOL]
	mov	word ptr es:[di+VALUE_UNDEF], ax
	mov	ax, word ptr ds:[bp+OPND_VALUE]
	mov	word ptr es:[di+VALUE_LOW], ax
	mov	ax, word ptr ds:[bp+OPND_VALUE_HIGH]
	mov	word ptr es:[di+VALUE_HIGH], ax
	mov	al, byte ptr ds:[bp+OPND_VALUE_TOP]
	mov	byte ptr es:[di+VALUE_TOP], al
	mov	byte ptr es:[di+VALUE_FORM], 1
	push	ss
	pop	ds
	ret
@@1:	push	ss
	pop	ds
	mov	dx, ax
	cmp	word ptr ds:[KEPT_OPERAND_LEFT], 0
	jne	@@2
	mov	ax, 3
	mov	cx, 0C0h
	call	far ptr ALLOC_BLOCK
	mov	word ptr ds:[KEPT_OPERAND_LEFT], cx
	mov	word ptr ds:[KEPT_OPERAND_NEXT], ax
@@2:	push	es
	push	di
	mov	ax, word ptr ds:[KEPT_OPERAND_NEXT]
	push	ax
	call	far ptr HANDLE_ADDRESS
	mov	di, bp
	mov	ax, 3
	add	word ptr ds:[KEPT_OPERAND_NEXT], ax
	sub	word ptr ds:[KEPT_OPERAND_LEFT], ax
	mov	ax, dx
	call	COPY_OPERAND
	pop	ax
	pop	di
	pop	es
	mov	word ptr es:[di+VALUE_LOW], ax
	mov	byte ptr es:[di+VALUE_FORM], 0
	ret

; STORE_VALUE, LOAD_VALUE: an operand's value kept in a symbol's data as a short record at ES:DI
; (a flag, the overflow byte, the value, its symbol), or a new operand made from one; a
; record with flag 0 points at a whole operand instead.
LOAD_VALUE:	mov	dx, si
	push	es
	push	di
	call	NEW_OPERAND
	pop	si
	pop	ds
	cmp	byte ptr [si], 0
	je	@@1
	mov	ax, word ptr [si+VALUE_UNDEF]
	mov	word ptr es:[bp+OPND_SYMBOL], ax
	mov	ax, word ptr [si+VALUE_LOW]
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	ax, word ptr [si+VALUE_HIGH]
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax
	mov	al, byte ptr [si+VALUE_TOP]
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al
	jmp	short @@2
@@1:	mov	di, bp
	push	bp
	push	es
	mov	ax, word ptr [si+VALUE_LOW]
	call	far ptr HANDLE_ADDRESS
	mov	si, bp
	push	es
	pop	ds
	pop	es
	pop	bp
	mov	cx, 14h
	rep movsw
@@2:	push	ss
	pop	ds
	call	far ptr ADDRESS_HANDLE
	mov	si, dx
	ret

; REGISTER_INDEX: the register symbol AX as twice its number in the register table (carry when
; it is no register, or a 386 one without .386).
REGISTER_INDEX:	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	jb	@@1
	cmp	ax, 58h
	jae	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@3
	cmp	ax, 3Ch
	jb	@@2
	cmp	ax, 54h
	jb	@@3
@@1:	stc
	ret
@@2:	cmp	ax, 10h
	jae	@@1
@@3:	clc
	ret
; RESOLVE_REGISTER_OPERAND: RESOLVE_OPERAND, then zero flag clear when the operand ES:BP is a memory
; reference or uses registers (OPNDF_MEMORY, OPNDF_REGISTER), set when it is a plain value;
; TRY_EXPRESSION takes only the latter.
RESOLVE_REGISTER_OPERAND:	call	RESOLVE_OPERAND
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER+OPNDF_MEMORY
	ret
; CHECK_UNDEFINED_OPERAND: an operand at ES:BP that refers to an undefined symbol (OPND_SYMBOL not
; 0, a forward reference) goes to NOTE_UNDEFINED; else nothing.
CHECK_UNDEFINED_OPERAND:	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@1
	ret
@@1:	jmp	NOTE_UNDEFINED
TYPE_OF_DISTANCE	db	0FFh, 0FFh, 0FEh
; EVAL_TYPE: the value of TYPE: the operand's size (TYPE_SIZE of its kind and type, or of its PTR
; type when OPND_SIZE is 80h and OPSTF_PTR_TYPE is set); the kinds SHORT, NEAR and FAR (TC_SHORT,
; TC_NEAR, TC_FAR, with TC_TYPED) give 0FFFFh, 0FFFFh and 0FFFEh (TYPE_OF_DISTANCE), but only as the
; operand's own kind: a PTR type of SHORT, NEAR or FAR goes to TYPE_SIZE (1, 2, 4). The operand
; becomes a plain constant (size, flags, type, frame, segment, address kind, override and PTR type
; cleared).
EVAL_TYPE:	call	SET_LEFT_OPERAND
	call	CHECK_POINTER_KIND
	call	OPERAND_AS_POINTER
	mov	bl, byte ptr es:[bp+OPND_SIZE]
	mov	cx, word ptr es:[bp+OPND_TYPE]
	cmp	bl, TC_TYPED
	jne	@@1
	test	byte ptr es:[bp+OPND_STATE], OPSTF_PTR_TYPE
	je	@@1
	mov	bl, byte ptr es:[bp+OPND_PTR_SIZE]
	and	bl, 7Fh
	or	bl, 20h
	mov	cx, word ptr es:[bp+OPND_PTR_TYPE]
@@1:	sub	bl, 60h
	cmp	bl, 27h
	jb	@@2
	cmp	bl, 2Ah
	jae	@@2
	sub	bl, 27h
	xor	bh, bh
	mov	al, byte ptr cs:[bx+TYPE_OF_DISTANCE]
	cbw
	cwd
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx
	mov	byte ptr es:[bp+OPND_VALUE_TOP], ah
	xor	ax, ax
	jmp	short @@3
@@2:	call	TYPE_SIZE
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx
	xor	ax, ax
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al
@@3:	mov	byte ptr es:[bp+OPND_SIZE], TC_NONE
	mov	word ptr es:[bp+OPND_FLAGS], ax
	mov	word ptr es:[bp+OPND_TYPE], ax
	mov	word ptr es:[bp+OPND_FRAME], ax
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	mov	byte ptr es:[bp+OPND_RELOC], al
	mov	word ptr es:[bp+OPND_OVERRIDE], ax
	mov	byte ptr es:[bp+OPND_PTR_SIZE], al
	mov	word ptr es:[bp+OPND_PTR_TYPE], ax
	jmp	LEFT_OPERAND_OK
; OPERAND_MARK_BRACKETED: the operand ES:BP marked as written in square brackets (OPSTF_BRACKETS),
; after OP_BRACKET's "[...]"; AL = 0, zero flag. The bit makes SMALL and LARGE convert it to memory
; and draws the "Constant assumed to mean immediate constant" warning.
OPERAND_MARK_BRACKETED:	or	byte ptr es:[bp+OPND_STATE], OPSTF_BRACKETS
	xor	al, al
	ret
; OPERAND_RESOLVE: PARSE_OPERAND's end for MASM mode: an offset, bracketed or type-only operand at
; ES:BP made a value or a memory reference.
OPERAND_RESOLVE:	mov	al, byte ptr es:[bp+OPND_STATE]
	test	al, OPSTF_OFFSET
	jne	@@5
	test	al, OPSTF_SEGMENT_PART
	jne	@@6
@@1:	mov	ax, word ptr es:[bp+OPND_FLAGS]
@@2:	and	ax, OPNDF_REGISTER+OPSTF_BRACKETS*256
	cmp	ax, OPNDF_REGISTER+OPSTF_BRACKETS*256
	jne	@@3
	call	CONVERT_TO_MEMORY
	test	byte ptr es:[bp+OPND_STATE], OPSTF_PTR_TYPE
	je	@@4
	and	byte ptr es:[bp+OPND_STATE], not OPSTF_PTR_TYPE
	mov	al, byte ptr es:[bp+OPND_PTR_SIZE]
	and	al, 7Fh
	mov	byte ptr es:[bp+OPND_SIZE], al
	mov	ax, word ptr es:[bp+OPND_PTR_TYPE]
	mov	word ptr es:[bp+OPND_TYPE], ax
@@3:	xor	al, al
@@4:	ret
@@5:	call	OPERAND_VALUE_FORM
	xor	ax, ax
	mov	word ptr es:[bp+OPND_PTR_TYPE], ax
	mov	byte ptr es:[bp+OPND_PTR_SIZE], al
	mov	ax, word ptr es:[bp+OPND_FLAGS]
	and	byte ptr es:[bp+OPND_STATE], not (OPSTF_OFFSET+OPSTF_PTR_TYPE+OPSTF_BRACKETS)
	jmp	@@2
@@6:	call	OPERAND_TO_TYPE
	jmp	@@1
; RESOLVE_TYPE_ONLY: PARSE_OPERAND_RAW's end: only a type-only operand (+5 bit 5) is made its type
; (OPERAND_TO_TYPE); zero flag.
RESOLVE_TYPE_ONLY:	test	byte ptr es:[bp+OPND_STATE], OPSTF_SEGMENT_PART
	jne	@@1
	ret
@@1:	call	OPERAND_TO_TYPE
	xor	al, al
	ret

; CONVERT_TO_MEMORY: the operand ES:BP (the left operand) checked as a pointer and memory reference,
; then made a memory operand (MAKE_MEMORY_OPERAND).
CONVERT_TO_MEMORY:	call	SET_LEFT_OPERAND
	call	CHECK_POINTER_KIND
	call	OPERAND_AS_POINTER
	call	MAKE_MEMORY_OPERAND
	jmp	LEFT_OPERAND_OK
; MAKE_MEMORY_OPERAND: make the operand ES:BP a memory operand: OPND_SIZE bit 7 cleared,
; OPNDF_MEMORY set, and the address size bits of OPND_STATE (bits 0-1: 1 for 16-bit or SMALL,
; 2 for 32-bit or LARGE) moved to bits 2-3, bits 0-1 cleared.
MAKE_MEMORY_OPERAND:	and	byte ptr es:[bp+OPND_SIZE], not TC_TYPED
	or	byte ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY
	mov	al, byte ptr es:[bp+OPND_STATE]
	and	al, OPSTF_ADDR16+OPSTF_ADDR32
	shl	al, 1
	shl	al, 1
	and	byte ptr es:[bp+OPND_STATE], OPSTF_OFFSET+OPSTF_SEGMENT_PART+OPSTF_PTR_TYPE+OPSTF_BRACKETS
	or	byte ptr es:[bp+OPND_STATE], al
	ret
; OPERAND_SMALL: the operator SMALL (under .386, both modes): the operand ES:BP gets the 16-bit
; address size (1) in OPND_STATE bits 0-1, made a memory operand first (CONVERT_TO_MEMORY) when it
; was written in brackets (OPSTF_BRACKETS); AL = 0, zero flag.
OPERAND_SMALL:	test	byte ptr es:[bp+OPND_STATE], OPSTF_BRACKETS
	je	@@1
	call	CONVERT_TO_MEMORY
@@1:	and	byte ptr es:[bp+OPND_STATE], not (OPSTF_ADDR16+OPSTF_ADDR32)
	or	byte ptr es:[bp+OPND_STATE], OPSTF_ADDR16
	xor	al, al
	ret
; OPERAND_LARGE: LARGE's operand: as OPERAND_SMALL with +5 low bits := 2.
OPERAND_LARGE:	test	byte ptr es:[bp+OPND_STATE], OPSTF_BRACKETS
	je	@@1
	call	CONVERT_TO_MEMORY
@@1:	and	byte ptr es:[bp+OPND_STATE], not (OPSTF_ADDR16+OPSTF_ADDR32)
	or	byte ptr es:[bp+OPND_STATE], OPSTF_ADDR32
	xor	al, al
	ret
; OPERAND_SHORT: MASM mode's SHORT operator: the operand made final as the left operand
; (SET_LEFT_OPERAND) and its kind (OPND_SIZE) set to the type SHORT (TC_TYPED+TC_SHORT).
OPERAND_SHORT:	call	SET_LEFT_OPERAND
	mov	byte ptr es:[bp+OPND_SIZE], TC_TYPED+TC_SHORT
	jmp	LEFT_OPERAND_OK
; OPERAND_MEMBER_ACCESS: MASM's "term.member", after EXPR_ADD has added the member: when the left
; operand is a type (OPND_SIZE bit 7), or a bracketed relocatable address with a register
; (OPNDF_REGISTER and OPNDF_RELOCATABLE, OPSTF_BRACKETS), and has a PTR type (OPSTF_PTR_TYPE), that
; PTR type (OPERAND_TYPE_KIND of OPND_PTR_SIZE and OPND_PTR_TYPE) becomes its kind and type and the
; PTR type is cleared.
OPERAND_MEMBER_ACCESS:	call	SET_LEFT_OPERAND
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@1
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	je	@@2
	test	byte ptr es:[bp+OPND_STATE], OPSTF_BRACKETS
	je	@@2
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@2
@@1:	test	byte ptr es:[bp+OPND_STATE], OPSTF_PTR_TYPE
	je	@@2
	call	CHECK_POINTER_KIND
	call	OPERAND_AS_POINTER
	test	byte ptr es:[bp+OPND_STATE], OPSTF_PTR_TYPE
	je	@@2
	mov	al, byte ptr es:[bp+OPND_PTR_SIZE]
	mov	di, word ptr es:[bp+OPND_PTR_TYPE]
	call	OPERAND_TYPE_KIND
	mov	byte ptr es:[bp+OPND_SIZE], al
	mov	word ptr es:[bp+OPND_TYPE], di
	xor	ax, ax
	mov	word ptr es:[bp+OPND_PTR_TYPE], ax
	mov	byte ptr es:[bp+OPND_PTR_SIZE], al
	and	byte ptr es:[bp+OPND_STATE], not OPSTF_PTR_TYPE
@@2:	jmp	LEFT_OPERAND_OK

; OPERAND_TYPE_KIND: the kind AL and type DI of a type, returned in AL and DI: in MASM mode a
; structure (AL = TC_TYPED+TC_STRUC) whose size has a plain size code (TYPE_SIZE, then
; SIZE_FROM_TYPE) becomes that size kind (code + TC_TYPED) with DI 0; otherwise they are unchanged.
; bug (seen by running): with a size of 64K or more, the branch after TYPE_SIZE jumps past the pop
; and the return goes to the pushed BX: after "q label big", "mov ax, type big ptr q" gives "Need
; address or register" and garbage output.
OPERAND_TYPE_KIND:	cmp	al, TC_TYPED+TC_STRUC
	jne	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@2
	push	bx
	mov	bl, al
	mov	cx, di
	push	bx
	push	di
	call	TYPE_SIZE
	pop	di
	pop	bx
	and	dx, dx
	jne	@@1
	call	SIZE_FROM_TYPE
	pop	bx
	and	al, al
	je	@@1
	or	al, 80h
	xor	di, di
	jmp	short @@2
@@1:	mov	al, TC_TYPED+TC_STRUC
@@2:	ret
; OPERAND_PTR_MASM: MASM's "type PTR expression" (from PTR_OPERAND, reached when PTR follows a
; term): the size type of the left operand given to the right one (a structure's size, overrides
; kept). In a trial parse, unless MODEF_NOQUIRKS is set, the trial is given up at once
; (carry, SP from TRIAL_PARSE_SP).
OPERAND_PTR_MASM:	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0
	je	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	jne	@@1
	stc
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]
	ret
@@1:	call	SET_OPERANDS
	and	byte ptr es:[bp+OPND_STATE], not OPSTF_OFFSET
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@3
	call	INHERIT_OVERRIDE_CHECK
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	cx, word ptr es:[bp+OPND_FLAGS]
	and	cx, OPNDF_REGISTER+OPSTF_BRACKETS*256
	cmp	cx, OPNDF_REGISTER
	je	@@2
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr es:[bp+OPND_VALUE]
	call	SIZE_FROM_TYPE
	or	al, 80h
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	or	byte ptr es:[bp+OPND_STATE], OPSTF_PTR_TYPE
	mov	byte ptr es:[bp+OPND_PTR_SIZE], al
	mov	word ptr es:[bp+OPND_PTR_TYPE], 0
@@2:	jmp	RIGHT_OPERAND_OK
@@3:	test	byte ptr es:[bp+OPND_STATE], OPSTF_SEGMENT_PART
	je	@@4
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_TYPED+TC_SHORT
	jb	@@4
	cmp	al, TC_TYPED+TC_STRUC
	jae	@@4
	les	bp, dword ptr ds:[LEFT_OPERAND]
	test	word ptr es:[bp+OPND_VALUE], 8000h
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	jne	@@4
	and	byte ptr es:[bp+OPND_STATE], not OPSTF_SEGMENT_PART
	xor	ax, ax
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], ax
	mov	word ptr es:[bp+OPND_ASSUME_REG], ax
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], ax
@@4:	call	INHERIT_OVERRIDE_CHECK
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr es:[bp+OPND_VALUE]
	call	SIZE_FROM_TYPE
	or	al, 80h
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	xor	ax, ax
	mov	byte ptr es:[bp+OPND_PTR_SIZE], al
	mov	word ptr es:[bp+OPND_PTR_TYPE], ax
	mov	word ptr es:[bp+OPND_TYPE], ax
	and	byte ptr es:[bp+OPND_STATE], not OPSTF_PTR_TYPE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@5
	jmp	RIGHT_OPERAND_OK
@@5:	mov	ax, word ptr es:[bp+OPND_OVERRIDE]
	mov	cx, word ptr es:[bp+OPND_FRAME]
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	word ptr es:[bp+OPND_OVERRIDE], ax
	mov	word ptr es:[bp+OPND_FRAME], cx
	jmp	RIGHT_OPERAND_OK
; OPERAND_PTR_MEMORY: Ideal mode's "type PTR expression" (also a type directly followed by an
; expression): the left operand is the type, the right the expression, which is first checked as
; a pointer and memory reference (CHECK_POINTER_KIND, OPERAND_AS_POINTER); on to OPERAND_PTR_DONE.
OPERAND_PTR_MEMORY:	call	SET_OPERANDS
	call	CHECK_POINTER_KIND
	call	OPERAND_AS_POINTER
; OPERAND_PTR_DONE: the left operand's kind and type (+0, +2) given to the right one,
; whose +25h and +1Ch are cleared.
OPERAND_PTR_DONE:	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_SIZE]
	mov	cx, word ptr es:[bp+OPND_TYPE]
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	mov	word ptr es:[bp+OPND_TYPE], cx
	xor	ax, ax
	mov	byte ptr es:[bp+OPND_PTR_SIZE], al
	mov	word ptr es:[bp+OPND_PTR_TYPE], ax
	jmp	RIGHT_OPERAND_OK
; OPERAND_TYPE_HIGH: Ideal's "type HIGH expression": the right operand's offset moved up by its
; size less the type's, then OPERAND_PTR_DONE.
OPERAND_TYPE_HIGH:	call	SET_OPERANDS
	call	NEED_DATA_TYPE
	call	OPERAND_AS_POINTER
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_DATA_TYPE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	bl, byte ptr es:[bp+OPND_SIZE]
	sub	bl, 80h
	mov	cx, word ptr es:[bp+OPND_TYPE]
	call	TYPE_SIZE
	push	ax
	push	dx
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	bl, byte ptr es:[bp+OPND_SIZE]
	sub	bl, 80h
	mov	cx, word ptr es:[bp+OPND_TYPE]
	call	TYPE_SIZE
	pop	cx
	pop	bx
	sub	ax, bx
	sbb	dx, cx
	jb	@@1
	add	word ptr es:[bp+OPND_VALUE], ax
	adc	word ptr es:[bp+OPND_VALUE_HIGH], dx
	adc	byte ptr es:[bp+OPND_VALUE_TOP], 0
	call	CHECK_VALUE_SIGN
@@1:	jmp	OPERAND_PTR_DONE
; OPERAND_TYPE_LOW: Ideal's "type LOW expression": both checked as types; OPERAND_PTR_DONE.
OPERAND_TYPE_LOW:	call	SET_OPERANDS
	call	NEED_DATA_TYPE
	call	OPERAND_AS_POINTER
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_DATA_TYPE
	jmp	OPERAND_PTR_DONE

; TYPE_UNKNOWN: the type keyword UNKNOWN as an expression term (before an operand, as in UNKNOWN
; PTR): a new operand of kind 80h (NEW_OPERAND_KIND).
TYPE_UNKNOWN:	mov	bl, TC_TYPED
	jmp	short NEW_OPERAND_KIND

; TYPE_BYTE: the type keyword BYTE as an expression term (before an operand, as in BYTE PTR): a
; new operand of kind 81h (NEW_OPERAND_KIND).
TYPE_BYTE:	mov	bl, TC_TYPED+TC_BYTE
	jmp	short NEW_OPERAND_KIND

; TYPE_CODEPTR: the type keyword CODEPTR as an expression term (before an operand): DWORD (kind
; 83h) when MODELF_FAR_CODE (far code) is set, else WORD.
TYPE_CODEPTR:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_FAR_CODE
	jne	TYPE_DWORD
	jmp	short TYPE_WORD

; TYPE_DATAPTR: the type keyword DATAPTR as an expression term (before an operand): DWORD (kind
; 83h) when MODELF_FAR_DATA (far data) is set, else WORD.
TYPE_DATAPTR:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_FAR_DATA
	jne	TYPE_DWORD

; TYPE_WORD: the type keyword WORD as an expression term (before an operand, as in WORD PTR): a
; new operand of kind 82h (NEW_OPERAND_KIND).
TYPE_WORD:	mov	bl, TC_TYPED+TC_WORD
	jmp	short NEW_OPERAND_KIND

; TYPE_DWORD: the type keyword DWORD as an expression term (before an operand, as in DWORD PTR): a
; new operand of kind 83h (NEW_OPERAND_KIND).
TYPE_DWORD:	mov	bl, TC_TYPED+TC_DWORD
	jmp	short NEW_OPERAND_KIND

; TYPE_QWORD: the type keyword QWORD as an expression term (before an operand, as in QWORD PTR): a
; new operand of kind 84h (NEW_OPERAND_KIND).
TYPE_QWORD:	mov	bl, TC_TYPED+TC_QWORD
	jmp	short NEW_OPERAND_KIND

; TYPE_PWORD: the type keywords PWORD and FWORD as expression terms (before an operand, as in
; PWORD PTR): a new operand of kind 85h (NEW_OPERAND_KIND).
TYPE_PWORD:	mov	bl, TC_TYPED+TC_PWORD
	jmp	short NEW_OPERAND_KIND

; TYPE_TBYTE: the type keyword TBYTE as an expression term (before an operand, as in TBYTE PTR): a
; new operand of kind 86h (NEW_OPERAND_KIND).
TYPE_TBYTE:	mov	bl, TC_TYPED+TC_TBYTE
	jmp	short NEW_OPERAND_KIND

; TYPE_SHORT: the type keyword SHORT as an expression term (before an operand): a new operand of
; kind 87h (NEW_OPERAND_KIND).
TYPE_SHORT:	mov	bl, TC_TYPED+TC_SHORT
	jmp	short NEW_OPERAND_KIND

; TYPE_PROC: the type keyword PROC as an expression term (before an operand): FAR (TC_TYPED+TC_FAR)
; when MODELF_FAR_CODE (far code) is set, else NEAR (TC_TYPED+TC_NEAR); also the default distance of
; a PROC statement without a type (COMM_ITEM).
TYPE_PROC:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_FAR_CODE
	jne	@@1
TYPE_NEAR	label	near
	mov	bl, TC_TYPED+TC_NEAR
	jmp	short NEW_OPERAND_KIND
TYPE_FAR	label	near
@@1:	mov	bl, TC_TYPED+TC_FAR
; NEW_OPERAND_KIND: the type keywords' shared tail: ES:BP = a new operand of the kind BL; zero flag.
NEW_OPERAND_KIND:	call	NEW_OPERAND
	mov	byte ptr es:[bp+OPND_SIZE], bl
	xor	al, al
	ret
; OPERAND_STRUC_TYPE: from EXPR_TYPE_PREFIX, a structure name as a type: ES:BP = a new operand of
; kind 8Ah with the structure AX in OPND_TYPE (+2), its use noted for the cross-reference.
OPERAND_STRUC_TYPE:	push	ax
	call	NEW_OPERAND
	pop	ax
	mov	byte ptr es:[bp+OPND_SIZE], TC_TYPED+TC_STRUC
	mov	word ptr es:[bp+OPND_TYPE], ax
	mov	bx, ax
	call	XREF_NOTE_USE
	xor	al, al
	ret
; OPERAND_SIZED_TYPE: a record name as a type: ES:BP = a new operand of the record AX's default type
; kind (RECORD_TYPE_INFO's BL less 0A0h).
OPERAND_SIZED_TYPE:	call	far ptr HANDLE_ADDRESS
	call	RECORD_TYPE_INFO
	push	bx
	call	NEW_OPERAND
	pop	bx
	sub	bl, 0A0h
	mov	byte ptr es:[bp+OPND_SIZE], bl
	xor	al, al
	ret
; OPERAND_UNDEFINED_TYPE: a name as a type not yet known: ES:BP = a new operand with the symbol AX
; at +6 (a forward reference; the line marked in pass 1).
OPERAND_UNDEFINED_TYPE:	mov	bx, ax
	call	NEW_OPERAND
	mov	word ptr es:[bp+OPND_SYMBOL], bx
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	@@1
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
@@1:	xor	al, al
	ret

; OPERAND_DOT_MEMBER: a ".member" applied to the left operand (its structure's member found).
OPERAND_DOT_MEMBER:	mov	word ptr ds:[MIDDLE_OPERAND], ax
	call	SET_LEFT_OPERAND
	call	NEED_TYPE_KIND
	call	OPERAND_AS_POINTER
	cmp	byte ptr es:[bp+OPND_SIZE], TC_TYPED+TC_STRUC
	jne	@@1
	mov	ax, word ptr es:[bp+OPND_TYPE]
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[MIDDLE_OPERAND]
	call	FIND_STRUC_MEMBER
	je	@@2
	les	bp, dword ptr ds:[LEFT_OPERAND]
	sub	bl, 0A0h
	mov	byte ptr es:[bp+OPND_SIZE], bl
	mov	word ptr es:[bp+OPND_TYPE], cx
	add	word ptr es:[bp+OPND_VALUE], ax
	adc	word ptr es:[bp+OPND_VALUE_HIGH], dx
	call	CHECK_VALUE_SIGN
@@1:	jmp	LEFT_OPERAND_OK
@@2:	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr es:[bp+OPND_TYPE]
	mov	word ptr es:[bp+OPND_SYMBOL], ax
	call	NOTE_UNDEFINED
	jmp	LEFT_OPERAND_OK

; EXPR_SEGMENT_OVERRIDE: the "segment:" override operator (Ideal and MASM); in a trial parse, unless
; MODEF_NOQUIRKS is set, the trial is given up at once (carry, SP from TRIAL_PARSE_SP).
EXPR_SEGMENT_OVERRIDE:	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0
	je	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	jne	@@1
	stc
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]
	ret
@@1:	call	SET_OPERANDS
	test	byte ptr es:[bp+OPND_STATE], OPSTF_OFFSET
	je	@@2
	call	OPERAND_VALUE_FORM
	and	byte ptr es:[bp+OPND_STATE], not OPSTF_OFFSET
@@2:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_SCALAR
	call	CHECK_OVERRIDE_OPERAND
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@3
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@3
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	jne	@@3
	call	@@3
	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_RELOCATABLE
	and	byte ptr es:[bp+OPND_SIZE], not TC_TYPED
	xor	ax, ax
	mov	word ptr es:[bp+OPND_OVERRIDE], ax
	mov	word ptr es:[bp+OPND_FRAME], ax
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	mov	byte ptr es:[bp+OPND_RELOC], al
	ret
@@3:	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	test	al, OPNDF_RELOCATABLE
	je	@@4
	test	al, OPNDF_REGISTER
	jne	@@5
	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 4
	jne	@@5
@@4:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@6
	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 4
	jb	@@6
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@7
@@5:	mov	cx, E_NEED_SEGMENT_OR_GROUP
	call	ERROR_REPORT_CLEAR
@@6:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	CHECK_POINTER_KIND
	les	bp, dword ptr ds:[LEFT_OPERAND]
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	je	@@8
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	IS_REGISTER_SYMBOL
	je	@@9
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	word ptr es:[bp+OPND_OVERRIDE], 0
	mov	cx, E_ILLEGAL_OVERRIDE_REGISTER
	call	ERROR_REPORT_IF
@@7:	jmp	RIGHT_OPERAND_OK
@@8:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	word ptr es:[bp+OPND_OVERRIDE], 0
	jmp	short @@11
@@9:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	word ptr es:[bp+OPND_OVERRIDE], ax
	mov	word ptr es:[bp+OPND_ASSUME_REG], ax
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_CURRENT_VALUE
	call	far ptr HANDLE_ADDRESS
	mov	di, bp
	push	es
	pop	ds
	les	bp, dword ptr ss:[LEFT_OPERAND]
	mov	ax, word ptr [di+OPND_SYMBOL]
	mov	word ptr es:[bp+OPND_SYMBOL], ax
	and	ax, ax
	je	@@10
	push	ds
	push	di
	push	ss
	pop	ds
	call	NOTE_UNDEFINED
	pop	di
	pop	ds
@@10:	mov	ax, word ptr [di+OPND_VALUE]
	add	word ptr es:[bp+OPND_VALUE], ax
	mov	ax, word ptr [di+OPND_VALUE_HIGH]
	adc	word ptr es:[bp+OPND_VALUE_HIGH], ax
	mov	al, byte ptr [di+OPND_VALUE_TOP]
	adc	byte ptr es:[bp+OPND_VALUE_TOP], al
	mov	al, byte ptr [di+OPND_FLAGS]
	and	al, OPNDF_RELOCATABLE
	or	byte ptr es:[bp+OPND_FLAGS], al
	mov	al, byte ptr [di+OPND_RELOC]
	mov	byte ptr es:[bp+OPND_RELOC], al
	mov	ax, word ptr [di+OPND_FAR_LABEL]
	mov	word ptr es:[bp+OPND_FAR_LABEL], ax
	mov	ax, word ptr [di+OPND_FRAME]
	mov	word ptr es:[bp+OPND_FRAME], ax
	mov	ax, word ptr [di+OPND_SEGMENT]
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	push	ss
	pop	ds
	call	CHECK_VALUE_SIGN
@@11:	mov	di, word ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr ds:[LEFT_OPERAND+2]
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	OPERAND_TO_POINTER
	call	OPERAND_FRAME
	jmp	RIGHT_OPERAND_OK
; EVAL_SYMTYPE: SYMTYPE's value: SYMTYPE_BITS on the left operand, its OPND_SYMBOL (the
; forward-reference mark) kept.
EVAL_SYMTYPE:	call	SET_LEFT_OPERAND
	push	word ptr es:[bp+OPND_SYMBOL]
	call	SYMTYPE_BITS
	pop	word ptr es:[bp+OPND_SYMBOL]
	jmp	LEFT_OPERAND_OK
; EVAL_DOT_TYPE: .TYPE's value: SYMTYPE_BITS on the left operand (its .TYPE bits).
EVAL_DOT_TYPE:	call	SET_LEFT_OPERAND
	call	SYMTYPE_BITS
	jmp	LEFT_OPERAND_OK

; SYMTYPE_BITS: the SYMTYPE/.TYPE attribute byte of the operand ES:BP (the left operand) made its
; value (callers EVAL_SYMTYPE and EVAL_DOT_TYPE): 0 while it names an undefined symbol
; (OPND_SYMBOL); else the MASM bits 20h defined, 1 code (a SHORT, NEAR or FAR type, 87h-89h),
; 2 data, 4 constant, 8 direct address, 10h register, and 80h for an address in an external
; symbol (IS_EXTERNAL_SYMBOL).
SYMTYPE_BITS:	xor	cl, cl
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@9
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@1
	mov	ax, word ptr es:[bp+OPND_SEGMENT]
	call	IS_EXTERNAL_SYMBOL
	je	@@1
	or	cl, 80h
@@1:	mov	al, byte ptr es:[bp+OPND_SIZE]
	test	al, TC_TYPED
	je	@@5
	cmp	al, TC_TYPED+TC_SHORT
	jb	@@3
	cmp	al, TC_TYPED+TC_STRUC
	jae	@@3
	test	byte ptr es:[bp+OPND_STATE], OPSTF_OFFSET
	je	@@2
	or	cl, 4
@@2:	or	cl, 21h
	jmp	short @@9
@@3:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	jne	@@6
	test	byte ptr es:[bp+OPND_STATE], OPSTF_OFFSET
	jne	@@4
	or	cl, 2Ah
	jmp	short @@9
@@4:	or	cl, 26h
	jmp	short @@9
@@5:	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 4
	jne	@@7
@@6:	or	cl, 20h
	jmp	short @@9
@@7:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	jne	@@8
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	jne	@@9
	or	cl, 24h
	jmp	short @@9
@@8:	test	word ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY+OPSTF_BRACKETS*256
	jne	@@6
	or	cl, 30h
@@9:	push	cx
	call	CLEAR_OPERAND
	pop	cx
	mov	byte ptr es:[bp+OPND_VALUE], cl
	jmp	LEFT_OPERAND_OK

; EXPR_OR, EXPR_XOR, EXPR_AND, EXPR_NOT: the bitwise operators on the operands at [LEFT_OPERAND] and
; [RIGHT_OPERAND] (NOT: on one).
EXPR_OR:	call	SCALAR_OPERANDS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	dl, byte ptr es:[bp+OPND_VALUE_TOP]
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	or	word ptr es:[bp+OPND_VALUE], ax
	or	word ptr es:[bp+OPND_VALUE_HIGH], bx
	or	byte ptr es:[bp+OPND_VALUE_TOP], dl
	jmp	INHERIT_TYPE_JUMP
EXPR_XOR:	call	SCALAR_OPERANDS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	dl, byte ptr es:[bp+OPND_VALUE_TOP]
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	xor	word ptr es:[bp+OPND_VALUE], ax
	xor	word ptr es:[bp+OPND_VALUE_HIGH], bx
	xor	byte ptr es:[bp+OPND_VALUE_TOP], dl
	jmp	INHERIT_TYPE_JUMP
EXPR_AND:	call	SCALAR_OPERANDS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	dl, byte ptr es:[bp+OPND_VALUE_TOP]
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	and	word ptr es:[bp+OPND_VALUE], ax
	and	word ptr es:[bp+OPND_VALUE_HIGH], bx
	and	byte ptr es:[bp+OPND_VALUE_TOP], dl
	jmp	INHERIT_TYPE_JUMP
; EXPR_NOT: NOT on the left operand (a scalar, absolute value): its bits inverted.
EXPR_NOT:	call	SET_LEFT_OPERAND
	call	NEED_SCALAR
	call	CHECK_OPERAND_SIZE
	call	NEED_ABSOLUTE
	not	word ptr es:[bp+OPND_VALUE]
	not	word ptr es:[bp+OPND_VALUE_HIGH]
	not	byte ptr es:[bp+OPND_VALUE_TOP]
	jmp	LEFT_OPERAND_OK

; EXPR_EQ, EXPR_NE, EXPR_LT, EXPR_LE, EXPR_GT, EXPR_GE: compare the operands at [LEFT_OPERAND] and
; [RIGHT_OPERAND] (their difference, through EXPR_SUB): true is FFFFFFFFh, false 0 (SET_TRUTH).
EXPR_EQ:	call	EXPR_SUB
	call	SCALAR_LEFT_OR_REGISTER
	call	DIFFERENCE_FLAGS
	mov	ax, 0FFFFh
	je	@@1
	xor	ax, ax
@@1:	jmp	short SET_TRUTH
EXPR_NE:	call	EXPR_SUB
	call	SCALAR_LEFT_OR_REGISTER
	call	DIFFERENCE_FLAGS
	mov	ax, 0FFFFh
	jne	@@1
	xor	ax, ax
@@1:	jmp	short SET_TRUTH
EXPR_LT:	call	EXPR_SUB
	call	SCALAR_LEFT
	call	DIFFERENCE_FLAGS
	mov	ax, 0FFFFh
	jb	@@1
	xor	ax, ax
@@1:	jmp	short SET_TRUTH
EXPR_LE:	call	EXPR_SUB
	call	SCALAR_LEFT_OR_REGISTER
	call	DIFFERENCE_FLAGS
	mov	ax, 0FFFFh
	jbe	@@1
	xor	ax, ax
@@1:	jmp	short SET_TRUTH
EXPR_GT:	call	EXPR_SUB
	call	SCALAR_LEFT
	call	DIFFERENCE_FLAGS
	mov	ax, 0FFFFh
	ja	@@1
	xor	ax, ax
@@1:	jmp	short SET_TRUTH
EXPR_GE:	call	EXPR_SUB
	call	SCALAR_LEFT_OR_REGISTER
	call	DIFFERENCE_FLAGS
	mov	ax, 0FFFFh
	jae	@@1
	xor	ax, ax
@@1:	jmp	short SET_TRUTH
; SET_TRUTH: the comparisons' shared tail: the left operand's value := AX (FFFFFFFFh
; true, 0 false), its sign byte AL.
SET_TRUTH:	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al
	jmp	LEFT_OPERAND_OK

; DIFFERENCE_FLAGS: the flags of the difference EXPR_SUB left in the operand ES:BP, for the
; comparisons. A nonzero difference (only the low word is tested unless Ideal mode or .386,
; MODEF_P386+MODEF_IDEAL) gives ZF clear and CF = the sign (bit 0 of OPND_VALUE_TOP). A zero one
; clears OPND_FLAGS bits 4-6 and the registers decide, CF clear: none, ZF set; a scaled one (bit 5)
; or a base without an index, ZF clear; a base and an index, ZF from comparing OPND_BASE with
; OPND_INDEX.
DIFFERENCE_FLAGS:	mov	ax, word ptr es:[bp+OPND_VALUE]
	test	word ptr ds:[MODE_FLAGS], MODEF_P386+MODEF_IDEAL
	jne	@@1
	and	ax, ax
	jmp	short @@2
@@1:	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]
@@2:	je	@@3
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	rcr	al, 1
	ret
@@3:	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	byte ptr es:[bp+OPND_FLAGS], not (OPNDF_INDEX+OPNDF_SCALE+OPNDF_REGISTER)
	test	al, OPNDF_SCALE
	jne	@@5
	test	al, OPNDF_REGISTER
	je	@@5
	test	al, OPNDF_INDEX
	je	@@4
	mov	ax, word ptr es:[bp+OPND_BASE]
	cmp	ax, word ptr es:[bp+OPND_INDEX]
	clc
	ret
@@4:	xor	al, al
	dec	al
@@5:	clc
	ret

; EXPR_ADD: the sum of the operands at [LEFT_OPERAND] and [RIGHT_OPERAND]: two relocatable
; quantities cannot be added.
EXPR_ADD:	call	SET_OPERANDS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@1
	call	NEED_SCALAR
	call	ERROR_IF_MEMORY
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@4
	call	NEED_SCALAR
	call	ERROR_IF_MEMORY
	call	SAME_SIZE_IF_KNOWN
	jmp	short @@5
@@1:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@3
@@2:	call	NEED_SCALAR
	call	CHECK_OPERAND_SIZE
	call	ERROR_IF_MEMORY
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_SIZE]
	mov	dx, word ptr es:[bp+OPND_TYPE]
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	mov	word ptr es:[bp+OPND_TYPE], dx
	call	INHERIT_OVERRIDE
	call	INHERIT_TYPE
	jmp	short @@6
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@2
	jmp	short @@5
@@4:	call	ERROR_IF_MEMORY
@@5:	call	INHERIT_OVERRIDE_CHECK
	call	INHERIT_TYPE_CHECK
@@6:	call	ADD_REGISTERS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	je	@@7
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@7
	mov	cx, E_CANT_ADD_RELATIVE
	call	ERROR_REPORT_CLEAR
@@7:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	lds	di, dword ptr ds:[LEFT_OPERAND]
	test	byte ptr [di+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@8
	or	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	mov	al, byte ptr [di+OPND_RELOC]
	mov	byte ptr es:[bp+OPND_RELOC], al
	mov	ax, word ptr [di+OPND_FAR_LABEL]
	mov	word ptr es:[bp+OPND_FAR_LABEL], ax
	mov	ax, word ptr [di+OPND_FRAME]
	mov	word ptr es:[bp+OPND_FRAME], ax
	mov	ax, word ptr [di+OPND_SEGMENT]
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	mov	ax, word ptr [di+OPND_SEGMENT_VALUE]
	mov	word ptr es:[bp+OPND_SEGMENT_VALUE], ax
@@8:	mov	ax, word ptr [di+OPND_OVERRIDE]
	and	ax, ax
	je	@@9
	mov	word ptr es:[bp+OPND_OVERRIDE], ax
@@9:	mov	ax, word ptr [di+OPND_VALUE]
	add	word ptr es:[bp+OPND_VALUE], ax
	mov	ax, word ptr [di+OPND_VALUE_HIGH]
	adc	word ptr es:[bp+OPND_VALUE_HIGH], ax
	mov	al, byte ptr [di+OPND_VALUE_TOP]
	adc	byte ptr es:[bp+OPND_VALUE_TOP], al
	mov	al, byte ptr [di+OPND_STATE]
	and	al, OPSTF_ADDR16+OPSTF_ADDR32
	or	byte ptr es:[bp+OPND_STATE], al
	mov	ax, ss
	mov	ds, ax
	call	CHECK_VALUE_SIGN
	jmp	RIGHT_OPERAND_OK

; EXPR_SUB: the difference of the operands at [LEFT_OPERAND] and [RIGHT_OPERAND]: relocatable
; quantities must be in the same segment.
EXPR_SUB:	call	SET_OPERANDS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@3
	call	NEED_SCALAR
	call	CHECK_OPERAND_SIZE
	call	ERROR_IF_MEMORY
	call	INHERIT_OVERRIDE_CHECK
	call	INHERIT_TYPE_CHECK
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@6
@@1:	call	NEED_SCALAR
	call	CHECK_OPERAND_SIZE
	call	ERROR_IF_MEMORY
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@2
	call	NEED_PLAIN_VALUE
	call	SAME_SIZE_IF_KNOWN
@@2:	jmp	short @@7
@@3:	call	ERROR_IF_MEMORY
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@5
	call	NEED_SCALAR
	call	CHECK_OPERAND_SIZE
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@4
	call	NEED_PLAIN_VALUE
@@4:	call	INHERIT_OVERRIDE
	call	INHERIT_TYPE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_SIZE]
	mov	dx, word ptr es:[bp+OPND_TYPE]
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	mov	word ptr es:[bp+OPND_TYPE], dx
	jmp	short @@7
@@5:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@6
	mov	al, byte ptr es:[bp+OPND_SIZE]
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	call	CHECK_NO_REGISTERS
@@6:	and	byte ptr es:[bp+OPND_STATE], not OPSTF_SEGMENT_PART
	xor	ax, ax
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], ax
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], ax
	mov	word ptr es:[bp+OPND_ASSUME_REG], ax
	mov	word ptr es:[bp+OPND_TYPE], ax
	mov	byte ptr es:[bp+OPND_SIZE], TC_NONE
@@7:	call	ADD_REGISTERS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	je	@@10
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@8
	mov	bx, word ptr es:[bp+OPND_SEGMENT]
	mov	cx, word ptr es:[bp+OPND_FRAME]
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	ah, byte ptr es:[bp+OPND_RELOC]
	and	ah, 7
	je	@@9
	cmp	cx, word ptr es:[bp+OPND_FRAME]
	jne	@@9
	cmp	bx, word ptr es:[bp+OPND_SEGMENT]
	jne	@@11
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@8
	cmp	al, ah
	je	@@8
	cmp	ah, 3
	jne	@@9
	cmp	al, 1
	jne	@@9
	call	@@16
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	@@16
	and	byte ptr es:[bp+OPND_RELOC], 0F8h
	or	byte ptr es:[bp+OPND_RELOC], 2
; TASM loaded DS with the left operand's segment here; TASMX loads its offset word (LEFT_OPERAND,
; not LEFT_OPERAND+2), and @@14 then reads DS:DI: apparently a slip of the port.
	mov	ds, word ptr ds:[LEFT_OPERAND]
	jmp	@@14
@@8:	jmp	short @@12
@@9:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	cx, E_CANT_SUBTRACT_RELATIVE
	call	ERROR_REPORT_CLEAR
	jmp	short @@13
@@10:	lds	di, dword ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr [di+OPND_FLAGS]
	and	al, OPNDF_RELOCATABLE
	or	byte ptr es:[bp+OPND_FLAGS], al
	mov	al, byte ptr [di+OPND_RELOC]
	mov	byte ptr es:[bp+OPND_RELOC], al
	mov	ax, word ptr [di+OPND_FAR_LABEL]
	mov	word ptr es:[bp+OPND_FAR_LABEL], ax
	mov	ax, word ptr [di+OPND_SEGMENT]
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	mov	ax, word ptr [di+OPND_FRAME]
	mov	word ptr es:[bp+OPND_FRAME], ax
	mov	ax, word ptr [di+OPND_SEGMENT_VALUE]
	mov	word ptr es:[bp+OPND_SEGMENT_VALUE], ax
	jmp	short @@14
@@11:	cmp	al, ah
	jne	@@9
	mov	ax, bx
	call	IS_EXTERNAL_SYMBOL
	jne	@@9
	mov	ax, word ptr es:[bp+OPND_SEGMENT]
	call	IS_EXTERNAL_SYMBOL
	je	@@9
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	word ptr es:[bp+OPND_FRAME], ax
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	mov	byte ptr es:[bp+OPND_SIZE], TC_NONE
	mov	word ptr es:[bp+OPND_TYPE], 0
	lds	di, dword ptr ds:[LEFT_OPERAND]
	jmp	short @@14
@@12:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_NONE
	mov	word ptr es:[bp+OPND_TYPE], 0
@@13:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	@@16
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	@@16
	xor	ax, ax
	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_RELOCATABLE
	mov	byte ptr es:[bp+OPND_RELOC], al
	mov	word ptr es:[bp+OPND_FRAME], ax
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	lds	di, dword ptr ds:[LEFT_OPERAND]
@@14:	mov	ax, word ptr [di+OPND_OVERRIDE]
	and	ax, ax
	je	@@15
	mov	word ptr es:[bp+OPND_OVERRIDE], ax
@@15:	mov	ax, word ptr [di+OPND_VALUE]
	sub	ax, word ptr es:[bp+OPND_VALUE]
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	ax, word ptr [di+OPND_VALUE_HIGH]
	sbb	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax
	mov	al, byte ptr [di+OPND_VALUE_TOP]
	sbb	al, byte ptr es:[bp+OPND_VALUE_TOP]
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al
	mov	al, byte ptr [di+OPND_STATE]
	and	al, OPSTF_ADDR16+OPSTF_ADDR32
	or	byte ptr es:[bp+OPND_STATE], al
	mov	ax, ss
	mov	ds, ax
	call	CHECK_VALUE_SIGN
	jmp	RIGHT_OPERAND_OK
@@16:	mov	ax, word ptr es:[bp+OPND_SEGMENT_VALUE]
	cwd
	mov	cl, dl
	shl	ax, 1
	rcl	dx, 1
	shl	ax, 1
	rcl	dx, 1
	shl	ax, 1
	rcl	dx, 1
	shl	ax, 1
	rcl	dx, 1
	add	word ptr es:[bp+OPND_VALUE], ax
	adc	word ptr es:[bp+OPND_VALUE_HIGH], dx
	adc	byte ptr es:[bp+OPND_VALUE_TOP], cl
	mov	word ptr es:[bp+OPND_SEGMENT_VALUE], 0
	jmp	CHECK_VALUE_SIGN

; EXPR_MUL, EXPR_DIV, EXPR_MOD: the product, quotient or remainder of the operands at
; [LEFT_OPERAND] and [RIGHT_OPERAND], the result in the right operand. EXPR_DIV and EXPR_MOD take
; plain numbers only. EXPR_MUL also takes a register operand (OPNDF_REGISTER) times a number,
; for a scaled index: the result keeps the register (OPND_BASE) and its OPND_SCALE is multiplied
; by the number (not when the right operand is bracketed, OPSTF_BRACKETS); a scale that does not
; fit a signed word is "Arithmetic overflow" and becomes 1, and OPNDF_SCALE marks a scale
; other than 1. Without Ideal mode or .386 EXPR_MUL's values must fit 16 signed bits
; (CHECK_SIGNED_16), else 32 (CHECK_RANGE_32). When the register is the right operand, the
; number's top byte is read after DI was overwritten with its high word ((*1)-(*2)), so
; SIGNED_MUL gets a wrong byte as the number's sign (BL) and the scale can come out negated, with
; its overflow test on the wrong product (an original bug; TASM reads the byte right).
EXPR_MUL:	call	SET_OPERANDS
	call	INHERIT_OVERRIDE_CHECK
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_SCALAR
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_SCALAR
	call	SAME_SIZE_IF_KNOWN
	les	bp, dword ptr ds:[LEFT_OPERAND]
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	je	@@1
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_ABSOLUTE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	jmp	short @@2
@@1:	call	NEED_ABSOLUTE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
@@2:	call	CHECK_MUL_OPERANDS
	test	word ptr ds:[MODE_FLAGS], MODEF_P386+MODEF_IDEAL
	jne	@@4
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	CHECK_SIGNED_16
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	CHECK_SIGNED_16
@@3:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	lds	di, dword ptr ds:[LEFT_OPERAND]
	test	byte ptr [di+OPND_FLAGS], OPNDF_REGISTER
	je	@@5
	mov	ax, word ptr [di+OPND_BASE]
	mov	word ptr es:[bp+OPND_BASE], ax
	or	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	mov	ax, word ptr [di+OPND_SCALE]
	mov	cx, word ptr es:[bp+OPND_VALUE]
	mov	di, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	bl, byte ptr es:[bp+OPND_VALUE_TOP]
	jmp	short @@6
@@4:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	CHECK_RANGE_32
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	CHECK_RANGE_32
	jmp	@@3
@@5:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	je	@@10
	mov	ax, word ptr es:[bp+OPND_SCALE]
	mov	cx, word ptr [di+OPND_VALUE]
	mov	di, word ptr [di+OPND_VALUE_HIGH]	; (*1)
	mov	bl, byte ptr [di+OPND_VALUE_TOP]	; (*2)
@@6:	cwd
	mov	bh, dl
	push	ss
	pop	ds
	test	byte ptr es:[bp+OPND_STATE], OPSTF_BRACKETS
	jne	@@8
	call	SIGNED_MUL
	mov	al, byte ptr [bx+4]
	cbw
	cmp	ax, word ptr [bx+2]
	jne	@@7
	xor	al, byte ptr [bx+1]
	and	al, 80h
	mov	ax, word ptr [bx]
	je	@@8
@@7:	mov	cx, E_ARITHMETIC_OVERFLOW
	call	ERROR_REPORT_IF
	mov	ax, 1
@@8:	mov	word ptr es:[bp+OPND_SCALE], ax
	cmp	ax, 1
	je	@@9
	or	byte ptr es:[bp+OPND_FLAGS], OPNDF_SCALE
@@9:	lds	di, dword ptr ds:[LEFT_OPERAND]
@@10:	mov	al, byte ptr [di+OPND_STATE]
	and	al, OPSTF_ADDR16+OPSTF_ADDR32
	or	byte ptr es:[bp+OPND_STATE], al
	mov	ax, word ptr [di+OPND_VALUE]
	mov	dx, word ptr [di+OPND_VALUE_HIGH]
	mov	bh, byte ptr [di+OPND_VALUE_TOP]
	mov	cx, word ptr es:[bp+OPND_VALUE]
	mov	di, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	bl, byte ptr es:[bp+OPND_VALUE_TOP]
	push	ss
	pop	ds
	call	SIGNED_MUL
	jmp	short SET_RIGHT_VALUE
EXPR_DIV:	call	SCALAR_OPERANDS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	CHECK_RANGE_32
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	CHECK_RANGE_32
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	dx, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	bh, byte ptr es:[bp+OPND_VALUE_TOP]
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	cx, word ptr es:[bp+OPND_VALUE]
	mov	di, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	bl, byte ptr es:[bp+OPND_VALUE_TOP]
	call	SIGNED_DIV
	jmp	short SET_RIGHT_VALUE
EXPR_MOD:	call	SCALAR_OPERANDS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	CHECK_RANGE_32
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	CHECK_RANGE_32
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	dx, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	bh, byte ptr es:[bp+OPND_VALUE_TOP]
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	cx, word ptr es:[bp+OPND_VALUE]
	mov	di, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	bl, byte ptr es:[bp+OPND_VALUE_TOP]
	call	SIGNED_MOD
; SET_RIGHT_VALUE: EXPR_MUL's, EXPR_DIV's and EXPR_MOD's shared tail: the right operand's value :=
; the 5-byte result at BX, its sign checked.
SET_RIGHT_VALUE:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	ax, word ptr [bx]
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	ax, word ptr [bx+2]
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax
	mov	al, byte ptr [bx+4]
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al
	call	CHECK_VALUE_SIGN
	jmp	INHERIT_TYPE_JUMP

; EXPR_SHR: SHR: the left operand shifted right by the right one; a negative count shifts left
; instead.
EXPR_SHR:	call	SCALAR_OPERANDS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[bp+OPND_VALUE_TOP], 1
	je	SHIFT_RIGHT
	xor	ax, ax
	not	word ptr es:[bp+OPND_VALUE]
	not	word ptr es:[bp+OPND_VALUE_HIGH]
	add	word ptr es:[bp+OPND_VALUE], 1
	adc	word ptr es:[bp+OPND_VALUE_HIGH], ax
	adc	byte ptr es:[bp+OPND_VALUE_TOP], al
	jmp	short SHIFT_LEFT
; SHIFT_RIGHT: the left operand shifted right by the right one's value (sign bits
; shifted in; a count from 32 leaves only the sign), into the right operand.
SHIFT_RIGHT:	cmp	word ptr es:[bp+OPND_VALUE_HIGH], 0
	jne	@@2
	mov	cx, word ptr es:[bp+OPND_VALUE]
	cmp	cx, 20h
	jae	@@2
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]
@@1:	jcxz	@@3
	mov	dh, byte ptr es:[bp+OPND_VALUE_TOP]
	shr	dh, 1
	rcr	bx, 1
	rcr	ax, 1
	dec	cx
	jmp	@@1
@@2:	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	mov	ah, al
	mov	bx, ax
@@3:	mov	cl, byte ptr es:[bp+OPND_VALUE_TOP]
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], bx
	mov	byte ptr es:[bp+OPND_VALUE_TOP], cl
	jmp	INHERIT_TYPE_JUMP
; EXPR_SHL, EXPR_SHR: shift the left operand by the right one, the result in the right operand (a
; negative count, bit 0 of OPND_VALUE_TOP, is negated and shifts the other way; SHIFT_LEFT and
; SHIFT_RIGHT do the work). SHIFT_RIGHT gives the sign fill for a count past 31. SHIFT_LEFT shifts
; the low 32 bits, 0 for a count past 31; without Ideal mode or .386 (MODEF_P386+MODEF_IDEAL) its
; result's high word is the left operand's own, unshifted; then unless MODEF_NOQUIRKS is set
; its top byte is cleared, and without .386 its high word too.
EXPR_SHL:	call	SCALAR_OPERANDS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[bp+OPND_VALUE_TOP], 1
	je	SHIFT_LEFT
	xor	ax, ax
	not	word ptr es:[bp+OPND_VALUE]
	not	word ptr es:[bp+OPND_VALUE_HIGH]
	add	word ptr es:[bp+OPND_VALUE], 1
	adc	word ptr es:[bp+OPND_VALUE_HIGH], ax
	adc	byte ptr es:[bp+OPND_VALUE_TOP], al
	jmp	SHIFT_RIGHT
; SHIFT_LEFT: the left operand's low 32 bits shifted left by the right one's value (0 for a count
; from 32), into the right operand; the high word and top byte then trimmed by
; MODEF_P386+MODEF_IDEAL, 2000h and 8 as the EXPR_SHL comment above says.
SHIFT_LEFT:	cmp	word ptr es:[bp+OPND_VALUE_HIGH], 0
	jne	@@2
	mov	cx, word ptr es:[bp+OPND_VALUE]
	cmp	cx, 20h
	jae	@@2
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]
@@1:	jcxz	@@3
	shl	ax, 1
	rcl	bx, 1
	dec	cx
	jmp	@@1
@@2:	les	bp, dword ptr ds:[LEFT_OPERAND]
	xor	ax, ax
	mov	bx, ax
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_P386+MODEF_IDEAL
	jne	@@4
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]
@@4:	mov	cl, byte ptr es:[bp+OPND_VALUE_TOP]
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	word ptr es:[bp+OPND_VALUE], ax
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	jne	@@5
	xor	cl, cl
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@5
	xor	bx, bx
@@5:	mov	word ptr es:[bp+OPND_VALUE_HIGH], bx
	mov	byte ptr es:[bp+OPND_VALUE_TOP], cl
	jmp	INHERIT_TYPE_JUMP
; NEGATE_OPERAND: unary minus on the operand ES:BP (made the left one): a
; register-relative one flips its +4 bit 1, else its value is negated.
NEGATE_OPERAND:	mov	word ptr ds:[LEFT_OPERAND], bp
	mov	word ptr ds:[LEFT_OPERAND+2], es
	call	NEED_SCALAR
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@1
	call	NEED_ABSOLUTE
	mov	byte ptr es:[bp+OPND_SIZE], TC_NONE
@@1:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@2
	xor	byte ptr es:[bp+OPND_FLAGS], OPNDF_NEGATIVE
	jmp	LEFT_OPERAND_OK
@@2:	not	word ptr es:[bp+OPND_VALUE]
	not	word ptr es:[bp+OPND_VALUE_HIGH]
	add	word ptr es:[bp+OPND_VALUE], 1
	adc	word ptr es:[bp+OPND_VALUE_HIGH], 0
	not	byte ptr es:[bp+OPND_VALUE_TOP]
	call	CHECK_VALUE_SIGN
	jmp	LEFT_OPERAND_OK
; HIGH_OPERAND: the operand put in its value form, then HIGH_BODY.
HIGH_OPERAND:	call	OPERAND_VALUE_FORM
; HIGH_BODY: the operand's value := its bits 8-15; a relocatable one gets a high-byte
; fixup (+1 += 5; error E_ILLEGAL_USE_OF_CONSTANT for a nonzero offset).
HIGH_BODY:	call	SCALAR_LEFT_CHECK
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@2
	mov	ax, word ptr es:[bp+OPND_VALUE]
	or	al, byte ptr es:[bp+OPND_VALUE_TOP]
	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	je	@@1
	mov	cx, E_ILLEGAL_USE_OF_CONSTANT
	call	VALUE_ERROR
@@1:	add	byte ptr es:[bp+OPND_RELOC], 5
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	je	@@2
	test	word ptr ds:[WARNING_FLAGS], WARNF_TPI
	je	@@2
	mov	cx, E_IGNORED_IN_TPASCAL+ERRF_WARNING
	call	ERROR_REPORT_IF
@@2:	mov	al, byte ptr es:[bp+OPND_VALUE+1h]
	xor	ah, ah
	mov	word ptr es:[bp+OPND_VALUE], ax
	xor	ax, ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax
	mov	byte ptr es:[bp+OPND_VALUE_TOP], ah
	jmp	LEFT_OPERAND_OK
; LOW_OPERAND: the operand put in its value form, then LOW_BODY.
LOW_OPERAND:	call	OPERAND_VALUE_FORM
; LOW_BODY: the operand's value := its low byte; a relocatable one gets a low-byte fixup (+1 += 4).
LOW_BODY:	call	SCALAR_LEFT_CHECK
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@1
	add	byte ptr es:[bp+OPND_RELOC], 4
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	je	@@1
	test	word ptr ds:[WARNING_FLAGS], WARNF_TPI
	je	@@1
	mov	cx, E_IGNORED_IN_TPASCAL+ERRF_WARNING
	call	ERROR_REPORT_IF
@@1:	xor	ax, ax
	mov	byte ptr es:[bp+OPND_VALUE+1h], al
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al
	jmp	LEFT_OPERAND_OK
; EVAL_OFFSET: OFFSET's value: the left operand as a pointer, its type cleared.
EVAL_OFFSET:	call	POINTER_LEFT
	call	OFFSET_BODY
	jmp	LEFT_OPERAND_OK
; OFFSET_OPERAND: the unary OFFSET: OPSTF_OFFSET set, OFFSET itself applied later by
; OPERAND_RESOLVE; in a trial parse, unless MODEF_NOQUIRKS is set, the trial is given up at
; once (carry, SP from TRIAL_PARSE_SP); else AL = 0.
OFFSET_OPERAND:	or	byte ptr es:[bp+OPND_STATE], OPSTF_OFFSET
	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0
	je	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	jne	@@1
	stc
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]
	ret
@@1:	xor	al, al
	ret

; OPERAND_VALUE_FORM: an operand turned into its value form. One with a type kind (OPND_SIZE bit
; 7) has its kind and type moved to the PTR type (OPND_PTR_SIZE, OPND_PTR_TYPE, OPSTF_PTR_TYPE)
; and cleared, then goes on to OFFSET_BODY; otherwise a segment value (address kind 4) gets the
; frame of its segment (SEGMENT_FRAME) and address kind 1.
OPERAND_VALUE_FORM:	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@2
	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 4
	jne	@@1
	mov	ax, word ptr es:[bp+OPND_FRAME]
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_FRAME
	pop	bp
	pop	es
	mov	word ptr es:[bp+OPND_FRAME], cx
	and	byte ptr es:[bp+OPND_RELOC], 0F8h
	or	byte ptr es:[bp+OPND_RELOC], 1
@@1:	ret
@@2:	mov	al, byte ptr es:[bp+OPND_SIZE]
	mov	cx, word ptr es:[bp+OPND_TYPE]
	mov	byte ptr es:[bp+OPND_PTR_SIZE], al
	mov	word ptr es:[bp+OPND_PTR_TYPE], cx
	or	byte ptr es:[bp+OPND_STATE], OPSTF_PTR_TYPE
	mov	byte ptr es:[bp+OPND_SIZE], TC_NONE
	mov	word ptr es:[bp+OPND_TYPE], 0

; OFFSET_BODY: OFFSET's operand: its segment association dropped (OPSTF_SEGMENT_PART cleared;
; OPND_ASSUME_SEGMENT, OPND_ASSUME_REG, OPND_ASSUME_FRAME, OPND_OVERRIDE and OPND_SEGMENT_VALUE
; zeroed), its value, kind and type kept; AX = 0. The tests of AL for 2 and 3 come after "xor ax,
; ax", so the address-kind changes they guard never run.
OFFSET_BODY:	and	byte ptr es:[bp+OPND_STATE], not OPSTF_SEGMENT_PART
	xor	ax, ax
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], ax
	mov	word ptr es:[bp+OPND_ASSUME_REG], ax
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], ax
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@2
	cmp	al, 2
	jne	@@1
	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_RELOCATABLE
	xor	ax, ax
	mov	byte ptr es:[bp+OPND_RELOC], al
	mov	word ptr es:[bp+OPND_FRAME], ax
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	jmp	short @@2
@@1:	cmp	al, 3
	jne	@@2
	sub	byte ptr es:[bp+OPND_RELOC], 2
	call	OPERAND_FRAME
@@2:	xor	ax, ax
	mov	word ptr es:[bp+OPND_OVERRIDE], ax
	mov	word ptr es:[bp+OPND_SEGMENT_VALUE], ax
	ret
; SEG_OPERAND: SEG applied; a segment value already is one (returns), else EVAL_SEG.
SEG_OPERAND:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	EVAL_SEG
	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 4
	jne	EVAL_SEG
	ret
; EVAL_SEG: SEG's value: the operand's value becomes its segment word (OPND_SEGMENT_VALUE,
; sign-extended), and a relocatable operand gets address kind 4 (a segment value) and stays
; relocatable; the override, the segment word, the register flags, base and index, the assumes and
; the PTR type are cleared, OPND_SCALE set to 1 and the address size (OPND_STATE bits 0-1) to
; 16-bit.
EVAL_SEG:	call	POINTER_LEFT
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@1
	and	byte ptr es:[bp+OPND_RELOC], 0F8h
	or	byte ptr es:[bp+OPND_RELOC], 4
@@1:	mov	ax, word ptr es:[bp+OPND_SEGMENT_VALUE]
	cwd
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx
	mov	byte ptr es:[bp+OPND_VALUE_TOP], dl
	xor	ax, ax
	mov	word ptr es:[bp+OPND_OVERRIDE], ax
	mov	word ptr es:[bp+OPND_SEGMENT_VALUE], ax
	and	byte ptr es:[bp+OPND_FLAGS], not (OPNDF_INDEX+OPNDF_SCALE+OPNDF_REGISTER)
	and	byte ptr es:[bp+OPND_STATE], 9Ch
	or	byte ptr es:[bp+OPND_STATE], OPSTF_ADDR16
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], ax
	mov	word ptr es:[bp+OPND_ASSUME_REG], ax
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], ax
	mov	word ptr es:[bp+OPND_BASE], ax
	mov	word ptr es:[bp+OPND_INDEX], ax
	mov	word ptr es:[bp+OPND_SCALE], 1
	mov	byte ptr es:[bp+OPND_PTR_SIZE], al
	mov	word ptr es:[bp+OPND_PTR_TYPE], ax
	jmp	LEFT_OPERAND_OK
; EVAL_SIZE: SIZE: ES:BP = a new operand holding the symbol AX's size (SYMBOL_SIZE); an undefined
; symbol is noted.
EVAL_SIZE:	mov	bx, ax
	call	NEW_OPERAND
	call	XREF_NOTE_USE
	push	es
	push	bp
	mov	ax, bx
	call	far ptr HANDLE_ADDRESS
; SIZE_OF_SYMBOL: SIZE's value for the symbol (undefined noted).
SIZE_OF_SYMBOL	label	near
	push	bx
	call	SYMBOL_SIZE
	pop	bx
	pop	bp
	pop	es
	je	@@2
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx
@@1:	xor	al, al
	ret
@@2:	mov	word ptr es:[bp+OPND_SYMBOL], bx
	call	NOTE_UNDEFINED
	jmp	@@1
; EVAL_LENGTH: LENGTH: ES:BP = a new operand holding the symbol AX's length; an
; undefined symbol is noted and gives 1.
EVAL_LENGTH:	mov	bx, ax
	call	NEW_OPERAND
	call	XREF_NOTE_USE
	push	es
	push	bp
	mov	ax, bx
	call	far ptr HANDLE_ADDRESS
	push	bx
	call	SYMBOL_LENGTH
	pop	bx
	pop	bp
	pop	es
	je	@@2
@@1:	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx
	xor	al, al
	ret
@@2:	mov	word ptr es:[bp+OPND_SYMBOL], bx
	call	NOTE_UNDEFINED
	mov	ax, 1
	xor	dx, dx
	jmp	@@1
; EVAL_MASK: MASK: ES:BP = a new operand holding the record or field AX's mask;
; undefined is noted and gives 0.
EVAL_MASK:	mov	bx, ax
	call	NEW_OPERAND
	call	XREF_NOTE_USE
	push	es
	push	bp
	mov	ax, bx
	call	far ptr HANDLE_ADDRESS
	push	bx
	call	SYMBOL_MASK
	pop	bx
	pop	bp
	pop	es
	je	@@2
@@1:	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx
	xor	al, al
	ret
@@2:	mov	word ptr es:[bp+OPND_SYMBOL], bx
	call	NOTE_UNDEFINED
	xor	ax, ax
	mov	dx, ax
	jmp	@@1
; EVAL_WIDTH: WIDTH: ES:BP = a new operand holding the record or field AX's width;
; undefined is noted and gives 0.
EVAL_WIDTH:	mov	bx, ax
	call	NEW_OPERAND
	call	XREF_NOTE_USE
	push	es
	push	bp
	mov	ax, bx
	call	far ptr HANDLE_ADDRESS
	push	bx
	call	SYMBOL_WIDTH
	pop	bx
	pop	bp
	pop	es
	je	@@2
@@1:	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx
	xor	al, al
	ret
@@2:	mov	word ptr es:[bp+OPND_SYMBOL], bx
	call	NOTE_UNDEFINED
	xor	ax, ax
	mov	dx, ax
	jmp	@@1
; THIS_TYPE: THIS type: the type operand ES:BP must be an absolute number (NEED_SCALAR,
; NEED_ABSOLUTE); its value becomes a size code (SIZE_FROM_TYPE) with 80h set, its type and value
; are cleared, and TERM_LOCATION makes it the current location with that size (size 0 inside a
; structure, CURRENT_STRUCTURE).
THIS_TYPE:	call	NEED_SCALAR
	call	NEED_ABSOLUTE
	mov	ax, word ptr es:[bp+OPND_VALUE]
	call	SIZE_FROM_TYPE
	or	al, 80h
	mov	byte ptr es:[bp+OPND_SIZE], al
	xor	ax, ax
	mov	word ptr es:[bp+OPND_TYPE], ax
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al
	jmp	short TERM_LOCATION
; TERM_DOLLAR: the term $: ES:BP = a new operand of kind 88h at the current location.
TERM_DOLLAR:	call	NEW_OPERAND
	mov	byte ptr es:[bp+OPND_SIZE], TC_TYPED+TC_NEAR
; TERM_LOCATION: the operand ES:BP given the current location (DOLLAR_LOCATION): a plain number in a
; structure or outside segments, else relative to the segment and its frame.
TERM_LOCATION:	push	es
	push	bp
	call	DOLLAR_LOCATION
	pop	bp
	pop	es
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	@@2
@@1:	mov	byte ptr es:[bp+OPND_SIZE], TC_NONE
	jmp	short @@4
@@2:	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	jcxz	@@1
	mov	byte ptr es:[bp+OPND_RELOC], 3
	mov	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	push	es
	push	bp
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_FRAME
	pop	bp
	pop	es
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	mov	word ptr es:[bp+OPND_FRAME], cx
	call	SEGMENT_USE32_FLAG
	mov	dl, 1
	je	@@3
	mov	dl, 2
@@3:	or	byte ptr es:[bp+OPND_STATE], dl
	cmp	ax, cx
	jne	@@4
	mov	ax, cx
	call	IS_ADDRESS_SYMBOL
	jne	@@4
	sub	byte ptr es:[bp+OPND_RELOC], 1
@@4:	xor	al, al
	ret
; OPERAND_POOL_BLOCK: TERM_SYMBOL's pool refill: a new 61h-paragraph block on
; OPERAND_BLOCK_LIST, then back to OPERAND_ALLOC.
OPERAND_POOL_BLOCK:	mov	ax, 61h
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	call	far ptr HANDLE_ADDRESS
	mov	word ptr es:[bp+OPOOL_PARAS], cx
	dec	cx
	mov	word ptr ds:[OPERAND_POOL_LEFT], cx
	mov	cx, word ptr ds:[OPERAND_BLOCK_LIST]
	mov	word ptr es:[bp+OPOOL_NEXT], cx
	mov	word ptr ds:[OPERAND_BLOCK_LIST], ax
	inc	ax
	mov	word ptr ds:[OPERAND_POOL_NEXT], ax
	jmp	OPERAND_ALLOC

; TERM_SYMBOL: the term that is the symbol AX: a new operand, then its value by the symbol's kind.
TERM_SYMBOL:	mov	bx, ax
	cmp	word ptr ds:[OPERAND_POOL_LEFT], 0
	je	OPERAND_POOL_BLOCK
; OPERAND_ALLOC: TERM_SYMBOL with room in the operand pool: a new zeroed operand at ES:BP, then on.
OPERAND_ALLOC:	push	bx
	mov	bx, word ptr ds:[OPERAND_POOL_NEXT]
	rol	bx, 4
	mov	bp, bx
	and	bp, -10h
	and	bx, 0Fh
	shl	bx, 1
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]
	pop	bx
	mov	ax, 3
	add	word ptr ds:[OPERAND_POOL_NEXT], ax
	sub	word ptr ds:[OPERAND_POOL_LEFT], ax
	xor	ax, ax
	mov	di, bp
	mov	cx, 14h
	rep stosw
	mov	byte ptr es:[bp+OPND_SCALE], 1
; TERM_REGISTER: the term that is the symbol BX into the operand at ES:BP: a register, else by kind.
TERM_REGISTER:	mov	ax, bx
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	jb	TERM_KIND_AGAIN
	cmp	ax, 58h
	jae	TERM_KIND_AGAIN
	mov	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	mov	word ptr es:[bp+OPND_BASE], bx
	cmp	ax, 3Ch
	jb	TERM_DWORD_REG
	cmp	ax, 54h
	jae	TERM_REG_386
; TERM_WORD_REG, TERM_DWORD_REG, TERM_REG_386, TERM_NOT_REG, TERM_BYTE_REG, TERM_KIND_AGAIN,
; TERM_KIND_OF_AX: TERM_REGISTER's cases: a word register (size 2, OPSTF_ADDR16; FS and GS
; only under .386), a 32-bit one under .386 (3, OPSTF_ADDR32), a byte one (1), or a name that
; is no register here: TERM_KIND_AGAIN (after TERM_BY_KIND) then takes the symbol DX by its kind
; (SYMBOL_KIND): a label or variable (KIND_LABEL) becomes an address operand (size code from
; OPERAND_TYPE_KIND, OPND_TYPE its type, OPND_RELOC 3, and for a far one (TC_TYPED+TC_FAR) also
; OPND_RELOC bit 4 with the label in OPND_FAR_LABEL; its location, segment and frame from
; LABEL_LOCATION, and for a code label (types 7 to 9) in MASM mode its CS assumption in
; OPND_ASSUME_SEGMENT and OPND_ASSUME_FRAME with OPSTF_SEGMENT_PART); any other kind goes to
; TERM_BY_KIND.
TERM_WORD_REG	label	near
@@1:	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	or	byte ptr es:[bp+OPND_STATE], OPSTF_ADDR16
	xor	al, al
	ret
TERM_DWORD_REG	label	near
@@2:	cmp	ax, 10h
	jb	TERM_BYTE_REG
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	TERM_NOT_REG
	mov	byte ptr es:[bp+OPND_SIZE], TC_DWORD
	or	byte ptr es:[bp+OPND_STATE], OPSTF_ADDR32
	xor	al, al
	ret
TERM_REG_386	label	near
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	TERM_WORD_REG
TERM_NOT_REG	label	near
@@4:	xor	ax, ax
	mov	byte ptr es:[bp+OPND_FLAGS], al
	mov	word ptr es:[bp+OPND_BASE], ax
	jmp	short TERM_KIND_AGAIN
TERM_BYTE_REG	label	near
@@5:	mov	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	xor	al, al
	ret

; TERM_BY_KIND: the term's value by the symbol's kind (TERM_KIND_HANDLERS).
TERM_BY_KIND:	mov	cx, bx
	mov	bx, dx
	mov	dh, al
	and	ax, 1Fh
	shl	ax, 1
	mov	di, ax
	jmp	word ptr [di+TERM_KIND_HANDLERS]
; TERM_KIND_AGAIN: the symbol DX by kind: a type symbol (KIND_LABEL) made a typed operand, else
; TERM_BY_KIND.
TERM_KIND_AGAIN:	mov	ax, dx
TERM_KIND_OF_AX	label	near
	push	es
	push	bp
	call	SYMBOL_KIND
	pop	bp
	pop	es
	test	al, 20h
	je	TERM_BY_KIND
	mov	bx, dx
	and	al, 0Fh
	sub	al, 80h
	call	OPERAND_TYPE_KIND
	mov	byte ptr es:[bp+OPND_SIZE], al
	mov	word ptr es:[bp+OPND_TYPE], di
	mov	byte ptr es:[bp+OPND_RELOC], 3
	mov	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	cmp	al, TC_TYPED+TC_FAR
	jne	@@1
	or	byte ptr es:[bp+OPND_RELOC], 10h
	mov	word ptr es:[bp+OPND_FAR_LABEL], bx
@@1:	call	XREF_NOTE_USE
	push	si
	push	es
	push	bp
	push	bx
	rol	bx, 4
	mov	bp, bx
	and	bp, -10h
	and	bx, 0Fh
	shl	bx, 1
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]
	pop	bx
	call	LABEL_LOCATION
	mov	word ptr ds:[LABEL_LOCATION_BP], bp
	pop	bp
	pop	es
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx
	mov	word ptr es:[bp+OPND_SEGMENT], si
	mov	word ptr es:[bp+OPND_FRAME], di
	jb	@@2
	mov	byte ptr es:[bp+OPND_STATE], OPSTF_SEGMENT_PART
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], cx
	mov	ax, word ptr ds:[LABEL_LOCATION_BP]
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], ax
@@2:	or	byte ptr es:[bp+OPND_STATE], bl
	mov	ax, si
	pop	si
	cmp	ax, di
	jne	@@3
	and	ax, ax
	je	@@3
	call	IS_ADDRESS_SYMBOL
	jne	@@3
	sub	byte ptr es:[bp+OPND_RELOC], 1
@@3:	xor	al, al
	ret

; TERM_NEAR_LABEL: see the comment at TERM_STRUCTURE, below.
TERM_NEAR_LABEL:	call	XREF_NOTE_USE
	push	si
	push	bx
	push	es
	push	bp
	mov	ax, bx
	call	far ptr HANDLE_ADDRESS
	call	LABEL_DEFINED_HERE
	mov	word ptr ds:[LABEL_LOCATION_BP], bp
	pop	bp
	pop	es
	je	@@4
	pop	bx
	pop	si
	mov	word ptr es:[bp+OPND_SYMBOL], bx
	jmp	TERM_UNDEFINED_ADDRESS
@@4:	mov	byte ptr es:[bp+OPND_SIZE], TC_TYPED+TC_NEAR
	mov	byte ptr es:[bp+OPND_RELOC], 3
	mov	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx
	mov	word ptr es:[bp+OPND_SEGMENT], si
	mov	word ptr es:[bp+OPND_FRAME], di
	or	bl, 20h
	mov	byte ptr es:[bp+OPND_STATE], bl
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], cx
	mov	ax, word ptr ds:[LABEL_LOCATION_BP]
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], ax
	mov	ax, si
	pop	bx
	pop	si
	cmp	ax, di
	jne	@@5
	and	ax, ax
	je	@@5
	call	IS_ADDRESS_SYMBOL
	jne	@@5
	sub	byte ptr es:[bp+OPND_RELOC], 1
@@5:	xor	al, al
	ret

; TERM_TYPE_OR_MACRO_NAME: TERM_BY_KIND for KIND_TEXT_MACRO, KIND_MACRO, KIND_REGISTER and
; KIND_ALIAS: a type keyword (BYTE, WORD, .. NEAR, FAR, from FIRST_TYPE_SYMBOL) gives its value from
; TYPE_NAME_VALUES (1, 2, 4, 8, 6, 6, 10, 0FFFFh, 0FFFEh); any other text macro, macro, register
; name or alias is "Can't use macro name in expression".
TERM_TYPE_OR_MACRO_NAME:	mov	ax, cx
	sub	ax, word ptr ds:[FIRST_TYPE_SYMBOL]
	jb	@@6
	cmp	ax, 14h
	jae	@@6
	mov	bx, ax
	mov	ax, word ptr [bx+TYPE_NAME_VALUES]
	mov	word ptr es:[bp+OPND_VALUE], ax
	xor	al, al
	ret
@@6:	call	XREF_NOTE_USE
	mov	di, bx
	mov	cx, E_CANT_USE_MACRO_NAME+ERRF_SYMBOL
	call	ERROR_REPORT_IF
	xor	al, al
	ret

; TERM_UNDEFINED: a symbol not yet defined (kind 0) as a term: with a model (MODELF_GIVEN) PROC,
; DATAPTR and CODEPTR give their distance or size by the model (0FFFFh/0FFFEh, 2/4); a type keyword
; its value from TYPE_NAME_VALUES; @F and @B (MODEF_NOQUIRKS+MODEF_NOMASM51 clear) the next or last
; numbered @@ label, taken again as a term; anything else is a forward reference (OPND_SYMBOL): an
; address of its type and segment when GLOBAL declared it with a type (TERM_UNDEFINED_ADDRESS), else
; a value (TERM_UNDEFINED_VALUE).
TERM_UNDEFINED:	mov	ax, cx
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	@@1
	cmp	ax, word ptr ds:[KW_PROC]
	je	@@3
	cmp	ax, word ptr ds:[KW_DATAPTR]
	je	@@4
	cmp	ax, word ptr ds:[KW_CODEPTR]
	je	@@5
@@1:	sub	ax, word ptr ds:[FIRST_TYPE_SYMBOL]
	jb	@@6
	cmp	ax, 14h
	jae	@@6
	mov	bx, ax
	mov	ax, word ptr [bx+TYPE_NAME_VALUES]
@@2:	mov	word ptr es:[bp+OPND_VALUE], ax
	xor	al, al
	ret
@@3:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_FAR_CODE
	mov	ax, 0FFFFh
	je	@@2
	mov	ax, 0FFFEh
	jmp	@@2
@@4:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_FAR_DATA
	mov	ax, 2
	je	@@2
	mov	ax, 4
	jmp	@@2
@@5:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_FAR_CODE
	mov	ax, 2
	je	@@2
	mov	ax, 4
	jmp	@@2
@@6:	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS+MODEF_NOMASM51
	jne	@@7
	cmp	cx, word ptr ds:[SYM_AT_F]
	je	@@10
	cmp	cx, word ptr ds:[SYM_AT_B]
	je	@@11
@@7:	call	XREF_NOTE_USE
	mov	word ptr es:[bp+OPND_SYMBOL], bx
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@8
	cmp	bx, word ptr ds:[KW_DOT]
	jne	@@8
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_KEEP_TEXT
@@8:	push	es
	push	bp
	push	bx
	rol	bx, 4
	mov	bp, bx
	and	bp, -10h
	and	bx, 0Fh
	shl	bx, 1
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]
	pop	bx
	call	GLOBAL_TYPE
	pop	bp
	pop	es
	test	bl, 20h
	je	TERM_UNDEFINED_VALUE
	sub	bl, 0A0h
	push	ax
	push	bx
	push	cx
	call	TERM_UNDEFINED_ADDRESS
	pop	cx
	pop	bx
	mov	byte ptr es:[bp+OPND_SIZE], bl
	mov	byte ptr es:[bp+OPND_STATE], bh
	jcxz	@@9
	mov	word ptr es:[bp+OPND_SEGMENT], cx
	mov	word ptr es:[bp+OPND_FRAME], cx
	mov	byte ptr es:[bp+OPND_RELOC], 3
	mov	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
@@9:	pop	word ptr es:[bp+OPND_TYPE]
	ret
@@10:	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]
	jmp	short @@12
@@11:	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]
	and	ax, ax
	je	@@13
	dec	ax
@@12:	push	si
	push	es
	push	bp
	call	MAKE_NUMBERED_NAME
	pop	bp
	pop	es
	pop	si
	mov	bx, ax
	jmp	TERM_REGISTER
@@13:	mov	bx, word ptr ds:[SYM_AT_AT]
	mov	dx, bx
	jmp	TERM_REGISTER

; TERM_UNDEFINED_ADDRESS, TERM_UNDEFINED_VALUE: an undefined name noted, as an address or a value.
TERM_UNDEFINED_ADDRESS:	call	NOTE_UNDEFINED
	call	OPERAND_AS_POINTER
	and	byte ptr es:[bp+OPND_STATE], not OPSTF_SEGMENT_PART
	xor	ax, ax
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], ax
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], ax
	ret
; TERM_UNDEFINED_VALUE: an undefined name noted as a value (NOTE_UNDEFINED); AL = 0.
TERM_UNDEFINED_VALUE:	call	NOTE_UNDEFINED
	xor	al, al
	ret

; TERM_STRUCTURE, TERM_STRUC_MEMBER, TERM_SEGMENT_OR_GROUP, TERM_EQUALS_VALUE, TERM_EQU_VALUE,
; TERM_EXTERNAL, TERM_DIGIT_NAME, TERM_NEAR_LABEL, TERM_SEGMENT_NAME: TERM_BY_KIND's handlers for
; kinds 3, 4, 5 and 6, 8, 0Ch, 9, 0Bh, 0Fh and 10h: a structure is a type (Ideal: OPND_TYPE and size
; 8Ah; MASM: the PTR type, OPSTF_PTR_TYPE); a member its offset typed by the member (PTR type,
; OPSTF_PTR_TYPE); a segment or group a segment quantity (OPND_RELOC 4, frame and segment itself);
; an = or EQU equate its stored value (an undefined part, OPND_SYMBOL, noted); an external an offset
; fixup to itself (OPND_RELOC 1); a segment named only in a GROUP so far an undefined symbol
; (NOTE_UNDEFINED). TERM_DIGIT_NAME (kind 0Bh, after TERM_RECORD) sets OPND_FLAGS to 1 and keeps the
; symbol BX in OPND_NUMBER_NAME; TERM_NEAR_LABEL (kind 0Fh, above) makes a label an address operand
; of its location DX:AX, segment SI and frame DI, one not yet defined here going to
; TERM_UNDEFINED_ADDRESS.
TERM_STRUCTURE:	call	XREF_NOTE_USE
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@1
	mov	word ptr es:[bp+OPND_TYPE], bx
	mov	byte ptr es:[bp+OPND_SIZE], TC_TYPED+TC_STRUC
	xor	al, al
	ret
@@1:	mov	byte ptr es:[bp+OPND_PTR_SIZE], TC_TYPED+TC_STRUC
	mov	word ptr es:[bp+OPND_PTR_TYPE], bx
	mov	byte ptr es:[bp+OPND_STATE], OPSTF_PTR_TYPE
	ret
TERM_STRUC_MEMBER:	call	XREF_NOTE_USE
	push	es
	push	bp
	mov	ax, bx
	call	far ptr HANDLE_ADDRESS
	call	STRUC_MEMBER_FIELDS
	pop	bp
	pop	es
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx
	sub	bl, 0A0h
	mov	byte ptr es:[bp+OPND_PTR_SIZE], bl
	mov	word ptr es:[bp+OPND_PTR_TYPE], cx
	mov	byte ptr es:[bp+OPND_STATE], OPSTF_PTR_TYPE
	xor	al, al
	ret
TERM_SEGMENT_OR_GROUP:	call	XREF_NOTE_USE
	mov	byte ptr es:[bp+OPND_RELOC], 4
	mov	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	mov	byte ptr es:[bp+OPND_STATE], OPSTF_ADDR16
	mov	word ptr es:[bp+OPND_FRAME], bx
	mov	word ptr es:[bp+OPND_SEGMENT], bx
	xor	al, al
	ret
TERM_SEGMENT_NAME:	call	XREF_NOTE_USE
	mov	word ptr es:[bp+OPND_SYMBOL], bx
	call	NOTE_UNDEFINED
	xor	al, al
	ret
TERM_EQU_VALUE:	call	XREF_NOTE_USE
	mov	ax, bx
	call	far ptr HANDLE_ADDRESS
	call	LOAD_EQUATE_VALUE
	jmp	short @@2
TERM_EQUALS_VALUE	label	near
	call	XREF_NOTE_USE
	mov	ax, bx
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_CURRENT_VALUE
@@2:	call	far ptr HANDLE_ADDRESS
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	je	@@3
	call	NOTE_UNDEFINED
@@3:	xor	al, al
	ret
TERM_EXTERNAL:	call	XREF_NOTE_USE
	mov	byte ptr es:[bp+OPND_RELOC], 1
	mov	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	mov	word ptr es:[bp+OPND_FRAME], bx
	mov	word ptr es:[bp+OPND_SEGMENT], bx
	xor	al, al
	ret

; TERM_RECORD, TERM_RECORD_FIELD: a record (KIND_RECORD) as a term: followed by "<...>" its initial
; value with those field values (RECORD_INIT_VALUE), else its mask; a record field
; (KIND_RECORD_FIELD) is its shift count.
TERM_RECORD:	call	XREF_NOTE_USE
	mov	ax, bx
	push	es
	push	bp
	push	bx
	call	RECORD_INIT_VALUE
	pop	bx
	je	@@4
	mov	ax, bx
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_MASK
@@4:	pop	bp
	pop	es
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx
	xor	al, al
	ret
TERM_RECORD_FIELD:	call	XREF_NOTE_USE
	push	es
	push	bp
	mov	ax, bx
	call	far ptr HANDLE_ADDRESS
; TERM_FIELD_SHIFT: a record field's term: its shift.
TERM_FIELD_SHIFT	label	near
	call	RECORD_FIELD_SHIFT
	pop	bp
	pop	es
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx
	xor	al, al
	ret
; TERM_DIGIT_NAME: TERM_BY_KIND's handler for a name that begins with a digit (KIND_DIGIT_NAME), a
; number: the operand ES:BP is marked as a number still in digits (OPNDF_NUMBER_IS_TEXT) and keeps
; the symbol BX whose name is the digits (OPND_NUMBER_NAME), for RESOLVE_OPERAND to convert; AL 0,
; zero flag set.
TERM_DIGIT_NAME:	mov	byte ptr es:[bp+OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	mov	word ptr es:[bp+OPND_NUMBER_NAME], bx
	xor	al, al
	ret

; SET_LEFT_OPERAND, LEFT_OPERAND_OK, SET_OPERANDS, RIGHT_OPERAND_OK: an operator's operands kept
; and made final (RESOLVE_OPERAND): SET_LEFT_OPERAND the one operand ES:BP, kept at
; [LEFT_OPERAND]; SET_OPERANDS the left operand AX:DI and the right ES:BP, kept at [LEFT_OPERAND]
; and [RIGHT_OPERAND], the left's undefined symbol (OPND_SYMBOL) and OPSTF_BRACKETS and OPSTF_OFFSET
; passed on to the right, ES:BP the right on return; LEFT_OPERAND_OK and RIGHT_OPERAND_OK return
; with ES:BP = that operand and AL = 0.
SET_LEFT_OPERAND:	mov	word ptr ds:[LEFT_OPERAND], bp
	mov	word ptr ds:[LEFT_OPERAND+2], es
	jmp	RESOLVE_OPERAND
; LEFT_OPERAND_OK: return with ES:BP = the left operand ([LEFT_OPERAND]), AL = 0.
LEFT_OPERAND_OK:	les	bp, dword ptr ds:[LEFT_OPERAND]
	xor	al, al
	ret
SET_OPERANDS:	mov	word ptr ds:[LEFT_OPERAND], di
	mov	word ptr ds:[LEFT_OPERAND+2], ax
	mov	word ptr ds:[RIGHT_OPERAND], bp
	mov	word ptr ds:[RIGHT_OPERAND+2], es
	mov	es, ax
	mov	bp, di
	call	RESOLVE_OPERAND
	mov	ax, word ptr es:[bp+OPND_SYMBOL]
	mov	bl, byte ptr es:[bp+OPND_STATE]
	and	bl, OPSTF_OFFSET+OPSTF_BRACKETS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	or	byte ptr es:[bp+OPND_STATE], bl
	and	ax, ax
	je	@@1
	mov	word ptr es:[bp+OPND_SYMBOL], ax
@@1:	jmp	RESOLVE_OPERAND
; INHERIT_TYPE_JUMP: INHERIT_TYPE_CHECK, then return with the right operand (RIGHT_OPERAND_OK).
INHERIT_TYPE_JUMP:	call	INHERIT_TYPE_CHECK
; RIGHT_OPERAND_OK: return with ES:BP = the right operand ([RIGHT_OPERAND]), AL = 0.
RIGHT_OPERAND_OK:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	xor	al, al
	ret

; SCALAR_OPERANDS, SCALAR_LEFT, SCALAR_LEFT_OR_REGISTER: both operands (or the left one) must be
; absolute plain numbers of at most a doubleword (NEED_SCALAR, CHECK_OPERAND_SIZE, NEED_ABSOLUTE);
; SCALAR_OPERANDS first takes the left's segment override (INHERIT_OVERRIDE_CHECK) and passes its
; OPND_STATE bits 0-1 to the right; SCALAR_LEFT_OR_REGISTER lets a register operand (OPNDF_REGISTER)
; through without the absolute check.
SCALAR_OPERANDS:	call	SET_OPERANDS
	call	INHERIT_OVERRIDE_CHECK
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_SCALAR
	call	CHECK_OPERAND_SIZE
	call	NEED_ABSOLUTE
	mov	al, byte ptr es:[bp+OPND_STATE]
	and	al, OPSTF_ADDR16+OPSTF_ADDR32
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	or	byte ptr es:[bp+OPND_STATE], al
	call	NEED_SCALAR
	call	CHECK_OPERAND_SIZE
	jmp	NEED_ABSOLUTE
SCALAR_LEFT:	call	SET_LEFT_OPERAND
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_SCALAR
	call	CHECK_OPERAND_SIZE
	jmp	NEED_ABSOLUTE
SCALAR_LEFT_OR_REGISTER:	call	SET_LEFT_OPERAND
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_SCALAR
	call	CHECK_OPERAND_SIZE
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	jne	@@1
	jmp	NEED_ABSOLUTE
@@1:	ret

; SCALAR_LEFT_CHECK: HIGH's and LOW's operand: made final (SET_LEFT_OPERAND), a plain number of at
; most a doubleword with no registers, made a byte (OPND_SIZE 1); a relocatable one must be an
; offset (OPND_RELOC kind 1), else "Expecting offset quantity" and its fixup dropped.
SCALAR_LEFT_CHECK:	call	SET_LEFT_OPERAND
	call	NEED_SCALAR
	call	CHECK_OPERAND_SIZE
	call	NEED_PLAIN_VALUE
	mov	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@1
	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 1
	jne	@@2
@@1:	ret
@@2:	mov	cx, E_NEED_OFFSET
	jmp	ERROR_REPORT_CLEAR

; POINTER_LEFT: the left operand checked as an address (for OFFSET, SEG).
POINTER_LEFT:	call	SET_LEFT_OPERAND
	call	CHECK_POINTER_KIND
	call	OPERAND_AS_POINTER
	mov	byte ptr es:[bp+OPND_SIZE], TC_NONE
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@1
	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 4
	jae	@@2
@@1:	ret
@@2:	mov	cx, E_NEED_OFFSET_OR_POINTER
	jmp	ERROR_REPORT_CLEAR

; CHECK_POINTER_KIND: a non-pointer operand must be convertible to one (else "Can't convert to
; pointer").
CHECK_POINTER_KIND:	mov	al, byte ptr es:[bp+OPND_SIZE]
	test	al, TC_TYPED
	je	CHECK_POINTER_CONVERT
	ret

; CHECK_POINTER_CONVERT: "Can't convert to pointer" unless the operand's size code AL is 0, 2 or 3
; (none, word, doubleword); the size is then cleared (OPND_SIZE 0).
CHECK_POINTER_CONVERT:	cmp	al, 2
	je	@@1
	cmp	al, 3
	je	@@1
	cmp	al, 0
	je	@@1
	mov	cx, E_CANT_CONVERT_TO_POINTER
	call	ERROR_REPORT_IF
@@1:	mov	byte ptr es:[bp+OPND_SIZE], TC_NONE
	ret

; NEED_TYPE_KIND, NEED_DATA_TYPE: the operand must be a type (TC_STRUC, or TC_NONE to TC_TBYTE, with
; TC_TYPED), else "Argument to operation or instruction has illegal size".
NEED_TYPE_KIND:	mov	al, byte ptr es:[bp+OPND_SIZE]
	test	al, TC_TYPED
	je	@@2
@@1:	cmp	al, TC_TYPED+TC_STRUC
	jne	@@3
	ret
@@2:	call	CHECK_POINTER_CONVERT
	jmp	@@1
@@3:	mov	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	mov	cx, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_REPORT_IF
NEED_DATA_TYPE:	mov	al, byte ptr es:[bp+OPND_SIZE]
	test	al, TC_TYPED
	je	@@2
@@1:	cmp	al, TC_TYPED+TC_SHORT
	jae	@@3
	ret
@@2:	call	CHECK_POINTER_CONVERT
	jmp	@@1
@@3:	mov	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	mov	cx, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_REPORT_IF

; NEED_SCALAR: the operand ES:BP must be a plain number: an OFFSET operand (OPSTF_OFFSET) is
; turned into its value form (OPERAND_VALUE_FORM); a typed address (OPND_SIZE bit 7) is "Expecting
; scalar type" and loses its address parts (size bit 7, fixup, OPND_RELOC, segment, frame,
; override), its value kept.
NEED_SCALAR:	test	byte ptr es:[bp+OPND_STATE], OPSTF_OFFSET
	jne	@@1
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@2
	ret
@@1:	jmp	OPERAND_VALUE_FORM
@@2:	and	byte ptr es:[bp+OPND_SIZE], not TC_TYPED
	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_RELOCATABLE
	xor	ax, ax
	mov	byte ptr es:[bp+OPND_RELOC], al
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	mov	word ptr es:[bp+OPND_FRAME], ax
	mov	word ptr es:[bp+OPND_OVERRIDE], ax
	mov	cx, E_NEED_SCALAR_TYPE
	jmp	ERROR_REPORT_IF

; OPERAND_AS_POINTER: the operand ES:BP made a pointer (OPND_SIZE bit 7) unless it is one: in
; Ideal mode a [] memory reference (OPNDF_MEMORY) is "Illegal memory reference" and the bit
; dropped; in MASM mode an operand with a pending segment part (OPSTF_SEGMENT_PART) goes to
; OPERAND_TO_TYPE; otherwise it goes through the segment register its base register implies
; (OPERAND_BASE_SEGMENT), with that register's assumption as its segment (OPERAND_TO_POINTER).
OPERAND_AS_POINTER:	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	je	@@1
	ret
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@2
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY
	je	@@3
	mov	cx, E_ILLEGAL_MEMORY_REFERENCE
	call	ERROR_REPORT_IF
	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_MEMORY
	jmp	short @@3
@@2:	test	byte ptr es:[bp+OPND_STATE], OPSTF_SEGMENT_PART
	je	@@3
	jmp	OPERAND_TO_TYPE
@@3:	call	OPERAND_BASE_SEGMENT
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_CURRENT_VALUE
	call	far ptr HANDLE_ADDRESS
	mov	di, bp
	mov	ax, es
	pop	bp
	pop	es
	jmp	OPERAND_TO_POINTER

; CHECK_MUL_OPERANDS, CHECK_OVERRIDE_OPERAND: an operand checked, each fault reported and its part
; dropped: for * (CHECK_MUL_OPERANDS) no memory reference, no index register (one register only)
; and no relocatable quantity ("Relative quantity illegal"); for the segment part left of ":"
; (CHECK_OVERRIDE_OPERAND) no memory reference, no index register and no register multiplier
; ("Illegal register multiplier").
CHECK_MUL_OPERANDS:	mov	al, byte ptr es:[bp+OPND_FLAGS]
	test	al, OPNDF_RELOCATABLE+OPNDF_INDEX+OPNDF_MEMORY
	jne	@@1
	ret
@@1:	test	al, 80h
	je	@@2
	mov	cx, E_ILLEGAL_MEMORY_REFERENCE
	call	ERROR_REPORT_IF
	and	al, 7Fh
@@2:	test	al, 10h
	je	@@3
	mov	cx, E_TOO_MANY_REGISTERS
	call	ERROR_REPORT_IF
	and	al, 0EFh
	mov	word ptr es:[bp+OPND_INDEX], 0
@@3:	test	al, 4
	je	@@4
	mov	byte ptr es:[bp+OPND_FLAGS], al
	mov	cx, E_RELATIVE_ILLEGAL
	jmp	ERROR_REPORT_CLEAR
@@4:	mov	byte ptr es:[bp+OPND_FLAGS], al
	ret

; ERROR_IF_MEMORY: "Illegal memory reference" when the operand ES:BP is one.
ERROR_IF_MEMORY:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY
	jne	@@1
	ret
@@1:	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_MEMORY
	mov	cx, E_ILLEGAL_MEMORY_REFERENCE
	jmp	ERROR_REPORT_IF
CHECK_OVERRIDE_OPERAND:	mov	al, byte ptr es:[bp+OPND_FLAGS]
	test	al, OPNDF_INDEX+OPNDF_SCALE+OPNDF_MEMORY
	jne	@@1
	ret
@@1:	test	al, 80h
	je	@@2
	mov	cx, E_ILLEGAL_MEMORY_REFERENCE
	call	ERROR_REPORT_IF
	and	al, 7Fh
@@2:	test	al, 10h
	je	@@3
	mov	cx, E_TOO_MANY_REGISTERS
	call	ERROR_REPORT_IF
	and	al, 0EFh
	mov	word ptr es:[bp+OPND_INDEX], 0
@@3:	test	al, 20h
	je	@@4
	mov	cx, E_ILLEGAL_REGISTER_MULTIPLIER
	call	ERROR_REPORT_IF
	and	al, 0DFh
	mov	word ptr es:[bp+OPND_SCALE], 1
@@4:	mov	byte ptr es:[bp+OPND_FLAGS], al
	ret

; NOTE_UNDEFINED, NOTE_UNDEFINED_NAME: an undefined symbol, for NOTE_UNDEFINED the one in the
; operand ES:BP (OPND_SYMBOL): in the first pass (PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND clear)
; the line is marked as a forward reference ([LINE_STATUS_FLAGS] bit 0), or, while errors are held
; off, the symbol itself (NOTE_UNDEFINED_VALUE); in a later pass "Undefined symbol"
; (ERROR_REPORT_IF), but not during a trial parse, nor while PASSF_SECOND is clear and locations
; have changed (LOCATION_CHANGED). NOTE_UNDEFINED_NAME (DIRECTIV.ASM), for the symbol DX, only marks
; the line in the first pass and otherwise always reports "Undefined symbol" (ERROR_REPORT), without
; those exceptions.
NOTE_UNDEFINED:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	@@3
	cmp	byte ptr ds:[ERRORS_HELD_OFF], 0
	jne	@@2
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
@@1:	ret
@@2:	push	es
	push	bp
	mov	ax, word ptr es:[bp+OPND_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	NOTE_UNDEFINED_VALUE
	pop	bp
	pop	es
	ret
@@3:	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	jne	@@4
	cmp	byte ptr ds:[LOCATION_CHANGED], 0
	jne	@@1
@@4:	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0
	jne	@@1
	mov	cx, E_UNDEFINED_SYMBOL+ERRF_SYMBOL
	mov	di, word ptr es:[bp+OPND_SYMBOL]
	jmp	ERROR_REPORT_IF

; ADD_REGISTERS: the registers of two operands added together (base and index): "Too many
; registers in expression", "Too many register multipliers in expression".
ADD_REGISTERS:	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	ah, byte ptr es:[bp+OPND_FLAGS]
	test	al, OPNDF_REGISTER
	je	@@3
	test	ah, OPNDF_REGISTER
	je	@@3
	test	al, OPNDF_SCALE
	je	@@1
	test	ah, OPNDF_SCALE
	je	@@1
	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_SCALE
	mov	word ptr es:[bp+OPND_SCALE], 1
	mov	cx, E_TOO_MANY_MULTIPLIERS
	call	ERROR_REPORT_IF
@@1:	test	al, 10h
	jne	@@2
	test	ah, 10h
	je	@@3
@@2:	xor	cx, cx
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	word ptr es:[bp+OPND_INDEX], cx
	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_INDEX
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	word ptr es:[bp+OPND_INDEX], cx
	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_INDEX
	mov	cx, E_TOO_MANY_REGISTERS
	call	ERROR_REPORT_IF
@@3:	lds	di, dword ptr ds:[LEFT_OPERAND]
	test	byte ptr [di+OPND_FLAGS], OPNDF_SCALE
	je	@@5
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	je	@@4
	or	byte ptr es:[bp+OPND_FLAGS], OPNDF_INDEX
	mov	ax, word ptr es:[bp+OPND_BASE]
	mov	word ptr es:[bp+OPND_INDEX], ax
@@4:	or	byte ptr es:[bp+OPND_FLAGS], OPNDF_SCALE+OPNDF_REGISTER
	mov	ax, word ptr [di+OPND_BASE]
	mov	word ptr es:[bp+OPND_BASE], ax
	mov	ax, word ptr [di+OPND_SCALE]
	mov	word ptr es:[bp+OPND_SCALE], ax
	test	byte ptr [di+OPND_FLAGS], OPNDF_INDEX
	je	@@7
	or	byte ptr es:[bp+OPND_FLAGS], OPNDF_INDEX
	mov	ax, word ptr [di+OPND_INDEX]
	mov	word ptr es:[bp+OPND_INDEX], ax
	jmp	short @@7
@@5:	test	byte ptr [di+OPND_FLAGS], OPNDF_REGISTER
	je	@@7
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	jne	@@6
	mov	al, byte ptr [di+OPND_FLAGS]
	and	al, OPNDF_INDEX+OPNDF_SCALE+OPNDF_REGISTER
	or	byte ptr es:[bp+OPND_FLAGS], al
	mov	ax, word ptr [di+OPND_BASE]
	mov	word ptr es:[bp+OPND_BASE], ax
	mov	ax, word ptr [di+OPND_INDEX]
	mov	word ptr es:[bp+OPND_INDEX], ax
	mov	word ptr es:[bp+OPND_SCALE], 1
	jmp	short @@7
@@6:	or	byte ptr es:[bp+OPND_FLAGS], OPNDF_INDEX
	mov	ax, word ptr [di+OPND_BASE]
	mov	word ptr es:[bp+OPND_INDEX], ax
@@7:	mov	ax, ss
	mov	ds, ax
	ret

; INHERIT_TYPE_CHECK, INHERIT_TYPE: a binary operator's result takes the left operand's type
; (OPND_PTR_TYPE, OPND_PTR_SIZE) when the right one has none.
INHERIT_TYPE_CHECK:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	INHERIT_TYPE_RET
	test	byte ptr es:[bp+OPND_STATE], OPSTF_PTR_TYPE
	je	INHERIT_TYPE
	ret
INHERIT_TYPE:	les	bp, dword ptr ds:[LEFT_OPERAND]
	test	byte ptr es:[bp+OPND_STATE], OPSTF_PTR_TYPE
	je	INHERIT_TYPE_RET
	mov	bl, byte ptr es:[bp+OPND_PTR_SIZE]
	mov	ax, word ptr es:[bp+OPND_PTR_TYPE]
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	word ptr es:[bp+OPND_PTR_TYPE], ax
	mov	byte ptr es:[bp+OPND_PTR_SIZE], bl
	or	byte ptr es:[bp+OPND_STATE], OPSTF_PTR_TYPE
; INHERIT_TYPE_RET: INHERIT_TYPE's return, also taken by INHERIT_TYPE_CHECK and INHERIT_TYPE when
; there is nothing to pass on.
INHERIT_TYPE_RET:	ret

; INHERIT_OVERRIDE_CHECK, INHERIT_OVERRIDE: the same for a segment override (OPND_ASSUME_REG,
; OPND_ASSUME_FRAME, OPND_ASSUME_SEGMENT).
INHERIT_OVERRIDE_CHECK:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[bp+OPND_STATE], OPSTF_SEGMENT_PART
	je	INHERIT_OVERRIDE
	ret
INHERIT_OVERRIDE:	les	bp, dword ptr ds:[LEFT_OPERAND]
	test	byte ptr es:[bp+OPND_STATE], OPSTF_SEGMENT_PART
	je	@@1
	mov	ax, word ptr es:[bp+OPND_ASSUME_REG]
	mov	bx, word ptr es:[bp+OPND_ASSUME_FRAME]
	mov	dx, word ptr es:[bp+OPND_ASSUME_SEGMENT]
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	or	byte ptr es:[bp+OPND_STATE], OPSTF_SEGMENT_PART
	mov	word ptr es:[bp+OPND_ASSUME_REG], ax
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], bx
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], dx
@@1:	ret

; OPERAND_TO_TYPE: the operand made a typed address (OPND_SIZE set to 80h unless its bit 7 is
; already set) from its pending segment part: OPND_ASSUME_REG becomes its override (OPND_OVERRIDE),
; OPND_ASSUME_FRAME its segment word (OPND_SEGMENT_VALUE), and OPND_ASSUME_SEGMENT, when set, its
; frame (and its segment if it had no fixup), with a fixup (OPNDF_RELOCATABLE; OPND_RELOC kind below
; 2 raised by 2).
OPERAND_TO_TYPE:	mov	ax, word ptr es:[bp+OPND_ASSUME_REG]
	mov	word ptr es:[bp+OPND_OVERRIDE], ax
	mov	ax, word ptr es:[bp+OPND_ASSUME_FRAME]
	mov	word ptr es:[bp+OPND_SEGMENT_VALUE], ax
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@1
	mov	byte ptr es:[bp+OPND_SIZE], TC_TYPED
@@1:	mov	ax, word ptr es:[bp+OPND_ASSUME_SEGMENT]
	and	ax, ax
	je	@@4
	mov	word ptr es:[bp+OPND_FRAME], ax
	mov	bx, ax
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	jne	@@2
	mov	word ptr es:[bp+OPND_SEGMENT], bx
@@2:	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 2
	jae	@@3
	add	byte ptr es:[bp+OPND_RELOC], 2
@@3:	or	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
@@4:	ret

; OPERAND_TO_POINTER: the operand ES:BP made a pointer (OPND_SIZE bit 7) reached through the segment
; operand AX:DI (the left side of "segment:", or the value a segment register is assumed to): in
; Ideal mode a segment or group quantity in ES:BP is "Expecting offset or pointer quantity"; when
; AX:DI is a defined relocatable value its segment becomes ES:BP's frame and OPND_ASSUME_SEGMENT
; (and ES:BP's segment if ES:BP had no fixup) and ES:BP gets a fixup; AX:DI's value (unsigned 16
; bits) goes to OPND_SEGMENT_VALUE and OPND_ASSUME_FRAME, and OPSTF_SEGMENT_PART is set.
OPERAND_TO_POINTER:	mov	bx, ax
	or	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@1
	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 4
	jb	@@1
	push	bx
	mov	cx, E_NEED_OFFSET_OR_POINTER
	call	ERROR_REPORT_CLEAR
	pop	bx
@@1:	mov	ds, bx
	test	byte ptr [di+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@4
	cmp	word ptr [di+OPND_SYMBOL], 0
	jne	@@4
	mov	bx, word ptr [di+OPND_SEGMENT]
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	jne	@@2
	mov	word ptr es:[bp+OPND_SEGMENT], bx
@@2:	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 2
	jae	@@3
	add	byte ptr es:[bp+OPND_RELOC], 2
@@3:	mov	word ptr es:[bp+OPND_FRAME], bx
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], bx
	or	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
@@4:	push	es
	push	bp
	mov	ax, ds
	mov	es, ax
	mov	bp, di
	push	ss
	pop	ds
	call	CHECK_UNSIGNED_16
	mov	ax, word ptr es:[bp+OPND_VALUE]
	pop	bp
	pop	es
	mov	word ptr es:[bp+OPND_SEGMENT_VALUE], ax
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], ax
	or	byte ptr es:[bp+OPND_STATE], OPSTF_SEGMENT_PART
	ret

; ERROR_REPORT_IF: ERROR_REPORT, unless errors are held off ([ERRORS_HELD_OFF]).
ERROR_REPORT_IF:	cmp	byte ptr ds:[ERRORS_HELD_OFF], 0
	jne	@@1
	jmp	ERROR_REPORT
@@1:	ret

; PUSH_ARGUMENT_SIZE: a CALL argument's size: a memory or register operand must be a word or
; doubleword, or under .386 also six bytes (NEED_POINTER_SIZE), an immediate takes PUSH's size
; (PUSH_OPERAND_SIZE); AX = the bytes it pushes (2, 4 or 6; 0 for any other size), added to
; FRAME_OFFSET by CALL_PUSH_ARGUMENT.
PUSH_ARGUMENT_SIZE:	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@1
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER+OPNDF_MEMORY
	je	@@2
@@1:	call	WARN_NEEDS_BRACKETS
	call	NEED_POINTER_SIZE
	jmp	short @@3
@@2:	call	ERROR_NOT_SCALAR
	call	PUSH_OPERAND_SIZE
@@3:	mov	bl, byte ptr es:[bp+OPND_SIZE]
	and	bl, not TC_TYPED
	mov	ax, 2
	cmp	bl, TC_WORD
	je	@@4
	mov	ax, 4
	cmp	bl, TC_DWORD
	je	@@4
	mov	ax, 6
	cmp	bl, TC_PWORD
	je	@@4
	xor	ax, ax
@@4:	ret

; ASSUME_NOTHING_FS_GS: .386 adds FS and GS, assumed to nothing.
ASSUME_NOTHING_FS_GS:	mov	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	add	ax, 54h
	mov	cx, 2
@@1:	call	IS_REGISTER_SYMBOL
	je	@@2
	call	ASSUME_NOTHING_REG
@@2:	add	ax, 2
	loop	@@1
	ret

; ASSUME_NOTHING_ALL, ASSUME_NOTHING_REG: every segment register (four, or six under .386)
; assumed to nothing; one (AX) assumed to nothing.
ASSUME_NOTHING_ALL:	mov	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	add	ax, 4Ch
	mov	cx, 6
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@1
	sub	cx, 2
@@1:	call	ASSUME_NOTHING_REG
	add	ax, 2
	loop	@@1
	ret
ASSUME_NOTHING_REG:	push	cx
	push	ax
	call	NEW_OPERAND
	call	far ptr ADDRESS_HANDLE
	mov	cx, ax
	pop	ax
	push	ax
	call	far ptr HANDLE_ADDRESS
	mov	ax, cx
	call	CHECK_REGISTER_NAME
	jne	@@1
	call	DEFINE_SEGREG_ASSUME
@@1:	pop	ax
	pop	cx
	ret
SEG1	ends

	end
