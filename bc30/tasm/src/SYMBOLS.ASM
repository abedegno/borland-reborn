; SYMBOLS.ASM: what TASM knows of each name. The CHECK_ routines say whether a name can be defined
; as what a statement wants, the DEFINE_ routines make it that: label, segment, group, macro,
; structure, record, equate, text macro. The others give a symbol's size, type, place or value
; (LABEL_LOCATION, SEGMENT_FIELDS, SYMBOL_CURRENT_VALUE), or take its object item (SYMBOL_OBJ_ITEM).
; FIND_OR_ADD_SYMBOL finds a name, LOAD_KEYWORDS puts the reserved words in the table.
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	ADD_MACRO_NAME_SEARCH, ADD_OBJ_PUBLIC, ADD_OBJ_PUBLICDLL, ADD_OBJ_PUBLIC_REF
	public	ADD_RECORD_FIELD, ADD_TO_GROUP, ALIAS_TARGET, ALLOC_SYMBOL_DATA, CHECK_ALIAS_NAME
	public	CHECK_EQUATE_NAME, CHECK_EXTERN_NAME, CHECK_FIELD_NAME, CHECK_GROUP_NAME
	public	CHECK_LABEL_NAME, CHECK_MACRO_NAME, CHECK_NUMERIC_EQUATE_NAME, CHECK_PLACE_LABEL_NAME
	public	CHECK_TABLE_NAME, CHECK_REGISTER_NAME, CHECK_SEGMENT_NAME, CHECK_STRUC_MEMBER_NAME
	public	CHECK_STRUC_NAME, CHECK_TEXT_NAME, FORMAT_TEXT, COPY_SYMBOL_NAME
	public	DEBUG_PROC_TYPE, DEBUG_STRUC_TYPE, DEBUG_TYPE, DEBUG_TYPE_FAR, DEFINE_COMM_SYMBOL
	public	DEFINE_EQU, DEFINE_EQUALS_VALUE, DEFINE_EXTERN_SYMBOL, DEFINE_EXTRN_LABEL
	public	DEFINE_FIELD_SYMBOL, DEFINE_GROUP_SYMBOL, DEFINE_HERE, DEFINE_HERE_RET
	public	DEFINE_MACRO_SYMBOL, DEFINE_NUMERIC_EQUATE, DEFINE_PLACE_LABEL, DEFINE_SEGMENT
	public	DEFINE_SEGREG_ASSUME, DEFINE_STRUC_MEMBER, DEFINE_TEXT_SYMBOL, DEFINE_TABLE_SYMBOL
	public	QUEUE_BUFFER_LINE, END_PASS_DATA_CALLBACK, END_PASS_DATA_CHAINS, ERROR_ALREADY_DEFINED
	public	ERROR_CS_UNREACHABLE, ERROR_EXTRN_ALREADY_DEFINED, FIND_STRUC_MEMBER, FOR_EACH_PUBLIC
	public	FOR_EACH_REFERENCED, FOR_EACH_REFERENCED_RET, FOR_EACH_SYMBOL, FREE_MACRO_BODY
	public	GLOBAL_TYPE, GLOBAL_WAS_USED, IS_ADDRESS_SYMBOL, IS_DEFINED_BODY, IS_EXTERNAL_SYMBOL
	public	IS_SYMBOL_OF_KIND, IS_MACRO_WITH_BODY, IS_RECORD_OR_STRUC, IS_REGISTER_SYMBOL
	public	IS_RESERVED_WORD, IS_SCOPED_SYMBOL, IS_TEXT_OR_ALIAS, LABEL_DEFINED_HERE
	public	LABEL_LOCATION, LINE_END_OR_DIGIT_NAME, LOAD_EQUATE_VALUE, SIZE_TIMES_LENGTH
	public	SYMBOL_SIZE_IDEAL
	public	SIZE_OF_TYPE, ALIGN_TEST_DWORD, ALIGN_TEST_WORD, ALIGN_TEST_BYTE, ALIGN_TEST_RET
	public	ADD_MACRO_NAME
	public	ADD_MACRO_LINE, SET_RECORD_WIDTH_RET, DEFINE_TABLE_SYMBOL_RET
	public	DEFINE_PLACE_LABEL_AGAIN, FORMAT_TEXT_NEXT, MAKE_GLOBAL
	public	MARK_PUBLIC, MARK_PUBLICDLL, MARK_REFERENCED, MARK_SEGMENT_USED, NAME_SYMBOL
	public	NOTE_UNDEFINED_REF, NOTE_UNDEFINED_REF_UNUSED, NOTE_UNDEFINED_VALUE, NOT_A_NAME
	public	OBJ_PUBLIC_CALLBACK, OBJ_REFERENCED_CALLBACK, OUTERMOST_SEGMENT, BEGIN_TEXT_BUFFER
	public	RECORD_FIELD_SHIFT, RECORD_TYPE_INFO, REFERENCED_SYMBOL_JUMP, RESET_DATA_CALLBACK
	public	RESET_DATA_CHAINS, RETURN_NOT_ZERO_DS, WALK_SYMBOLS_CALLBACK, SYMBOL_SIZE, SIZE_ZERO
	public	SIZE_STORED, SIZE_UNDEFINED, SIZE_TYPEDEF, SIZE_MEMBER, SIZE_SEGMENT, SIZE_RECORD
	public	SIZE_ENUM, SIZE_STRUC, SIZE_TYPEDEF_IDEAL, SIZE_STRUC_IDEAL, SIZE_ENUM_IDEAL
	public	SIZE_RECORD_IDEAL
	public	SYMBOL_WIDTH, SEGMENT_AT_MOST_BYTE, SEGMENT_AT_MOST_WORD, SEGMENT_AT_MOST_DWORD
	public	SEGMENT_AT_MOST_PARA, FORMAT_SYMBOL_NAME
	public	FORMAT_HEX_WORD, FORMAT_HEX_BYTE, FORMAT_PUSH_VALUE, FORMAT_PUSH_VARIABLE
	public	FORMAT_TOKENS, FORMAT_END
	public	SEGMENT_AND_GROUP, SEGMENT_FIELDS, SEGMENT_FRAME, SEGMENT_FRAME_SYMBOL
	public	SEGMENT_LOCATION, SEGMENT_SAVE_LOCATION, SEGMENT_USE32_FLAG, SEGMENT_USED
	public	SET_RECORD_WIDTH, SET_SYMBOL_DEBUG_TYPE, SET_SYMBOL_FRAME, SET_SYMBOL_LOCATION
	public	SET_SYMBOL_SIZE_LENGTH, STORE_EQUATE_VALUE, STORE_TEXT_MACRO, STRUC_DATA_ITEM
	public	STRUC_MEMBER_FIELDS, STRUC_TYPE_ITEM, SYMBOL_CURRENT_VALUE, SYMBOL_DATA
	public	SYMBOL_ITEM_ARGS, SYMBOL_KIND, SYMBOL_LENGTH, SYMBOL_MASK, SYMBOL_NAME
	public	SYMBOL_OBJ_ITEM, SYMBOL_POOL_ALLOC, SYMBOL_SEGMENT, SYMBOL_SIZE_BY_KIND, TEXT_MACRO_VALUE
	public	TYPE_SIZE, VALUE_BLOCK_AGAIN, VALUE_BLOCK_ALLOC, VALUE_BLOCK_FIND, VALUE_BLOCK_INIT
	public	VALUE_BLOCK_IN_SYMBOL, VALUE_BLOCK_LINK, VALUE_BLOCK_NEW, PUT_HEX_WORD
	public	FAR_WALK_SYMBOLS, FAR_LOAD_VALUE, FAR_DECORATE_PUBLIC_NAME, MEMBER_DEFAULT_OPERAND
	public	SYMBOL_NAME_HANDLE
	public	SYMBOL_NAME_TEXT, IS_TABLE_OR_STRUC, IS_PUBLIC_SYMBOL, DEFINE_MACRO_WITH_BODY
	public	CHECK_RECORD_NAME
	public	DEFINE_RECORD_SYMBOL, NEW_RECORD_FIELD_ITEMS, FIND_RECORD_FIELD
	public	RECORD_DEFAULT_VALUE, CHECK_TYPEDEF_NAME
	public	DEFINE_TYPEDEF, TYPEDEF_FIELDS, CHECK_ENUM_NAME, DEFINE_ENUM_SYMBOL, SET_ENUM_WIDTH
	public	ENUM_TYPE_INFO, SET_DATA_DEBUG_TYPE, FINISH_TABLE, FOR_EACH_TABLE_MEMBER, TABLE_SIZE
	public	ADD_TABLE_MEMBER, TABLE_MEMBER_OFFSET, TABLE_MEMBER_STATIC, NEED_TABLE_MEMBER
	public	FIND_TABLE_MEMBER
	public	NEW_STRUC_DEBUG_ITEM, ADD_NESTED_STRUC_MEMBERS, REPLACE_MEMBER_DATA_LIST
	public	ADD_STRUC_MEMBER, ADD_STRUC_MEMBER_AT
	public	SET_MEMBER_DATA_LIST, MEMBER_DATA_LIST, FIND_MEMBER_NODE, FIND_MEMBER_NODE_DI
	public	NEED_STRUC_MEMBER
	public	SET_PLACE_INSTANCE, DEFINE_DATA_BLOCK, FAR_SYMBOL_DATA, FAR_SYMBOL_POOL_ALLOC, EVAL_TEXT
	public	QUEUE_FORMATTED_LINE, FIND_FORMATTED_NAME, FIND_BUFFER_NAME, PUT_BYTE_HEX, PUT_HEX_DIGIT
	public	COPY_TOKENS_TEXT, FORMAT_PUSH, FORMAT_POP
	extrn	CHECK_RESERVED_WORD:near, CLEAR_VALUE_SYMBOL:near, CS_ASSUMED_SEGMENT:near
	extrn	DECORATE_PUBLIC_NAME:near, ERROR_REPORT:near, ERROR_SYMBOL_KIND:near, LOAD_VALUE:near
	extrn	NEW_OPERAND:near, NEXT_TOKEN:near, NOTE_PASS_DEPENDENT:near
	extrn	NOTE_STRUC_DEBUG_NAME:near, OPERAND_VALUE:near, PARSE_OPERAND:near
	extrn	PUBLICDLL_SYMBOL_ITEM:near, PUBLIC_SYMBOL_ITEM:near, REFERENCED_SYMBOL_ITEM:near
	extrn	REGISTER_INDEX:near, SAME_VALUE:near, STORE_VALUE:near, STORE_VALUE_INDIRECT:near
	extrn	STRUCTURE_SIZE:near, VALUE_SYMBOL:near
CODE0	segment byte public 'CODE'
CODE0	ends
C0F9B	segment byte public 'CODE'
	extrn	ADDRESS_HANDLE:far, ALLOC_BLOCK:far, ALLOC_HANDLE:far, COMPARE_SOURCE_POSITIONS:far
	extrn	FAR_FREE_OBJ_CHILDREN:far, FIND_SYMBOL_OR_NUMBER:far, FREE_BLOCK:far, FREE_HANDLE:far
	extrn	GROUP_ADD_SEGMENT:far, HANDLE_ADDRESS:far, NEW_DATA_ENTRY:far, NEW_OBJ_COMM:far
	extrn	NEW_OBJ_EXTERN:far, NEW_OBJ_GROUP:far, NEW_OBJ_PUBLIC:far, NEW_OBJ_PUBLICDLL:far
	extrn	NEW_OBJ_PUBLIC_REF:far, NEW_OBJ_RECORD_FIELD:far, NEW_OBJ_SEGMENT:far
	extrn	NEW_OBJ_STRUC_MEMBER:far, NEW_OBJ_STRUC_TYPE:far, NEW_OBJ_UNION_TYPE:far
	extrn	NEW_TYPE_INDEXES:far, CALL_WALK_ROUTINE:far, QUEUE_TEXT_LINE:far, MUL_CHECKED:far
C0F9B	ends
	extrn	ANOTHER_PASS_NEEDED:abs, CURRENT_DATA_LIST:abs, CURRENT_SEGMENT:abs
	extrn	DEBUG_PASCAL_PROC_TYPE_INDEXES:abs, DEBUG_PROC_TYPE_INDEXES:abs
	extrn	DEBUG_TYPE_INDEXES:abs, FOR_EACH_SYMBOL_ROUTINE:abs, HASH_TABLE_SEG:abs
	extrn	HASH_TABLE_SLOTS:abs, LEXER_FLAGS:abs, LINE_FULLY_TOKENIZED:abs, LINE_SCAN_POS:abs
	extrn	LINE_SOURCE:abs, LOCATION_COUNTER:abs, MODEL_AND_LANGUAGE:abs, MODE_FLAGS:abs
	extrn	OPTION_FLAGS:abs, PASS_FLAGS:abs, PROC_LANGUAGE_FLAGS:abs, RESPONSE_STACK_END:abs
	extrn	SCOPE_START_LINE:abs, SCOPE_START_SOURCE:abs, SOURCE_LINE_NUMBER:abs
	extrn	STRUC_IS_UNION:abs, STRUC_SIZE_SO_FAR:abs, SYMBOL_DATA_POOL_LEFT:abs
	extrn	SYMBOL_DATA_POOL_NEXT:abs, SYMBOL_POOL_LEFT:abs, SYMBOL_POOL_NEXT:abs, TEXT_BUFFER:abs
	extrn	TOKENS_END:abs, TOKEN_TABLE:abs, TYPE_SIZE_TABLE:abs, SYMBOL_SIZE_HANDLERS:abs
	extrn	SYMBOL_SIZE_IDEAL_HANDLERS:abs
	extrn	FORMAT_TEXT_HANDLERS:abs, TABLE_VALUE_OPERAND:abs, NEW_MEMBER_OFFSET:abs
	extrn	NEW_MEMBER_OFFSET_HIGH:abs, FORMAT_STACK:abs, FORMAT_STACK_PTR:abs, LOCATION_COUNTER_HIGH:abs
CODE0	segment byte public 'CODE'
	assume	cs:CODE0
; FAR_WALK_SYMBOLS, WALK_SYMBOLS_CALLBACK: FOR_EACH_SYMBOL for a routine of the other code segment
; (WALK_SYMBOLS): the callback calls it through CALL_WALK_ROUTINE. Far.
FAR_WALK_SYMBOLS:	mov	si, offset WALK_SYMBOLS_CALLBACK
	call	FOR_EACH_SYMBOL
	retf
WALK_SYMBOLS_CALLBACK:	call	far ptr CALL_WALK_ROUTINE
	ret
; FAR_LOAD_VALUE: a far entry (call and RETF) to LOAD_VALUE.
FAR_LOAD_VALUE:	call	LOAD_VALUE
	retf
; FAR_DECORATE_PUBLIC_NAME: a far entry (call and RETF) to DECORATE_PUBLIC_NAME.
FAR_DECORATE_PUBLIC_NAME:	call	DECORATE_PUBLIC_NAME
	retf
; TYPE_SIZE: DX:AX = the size of the type BL (its low 4 bits; TYPE_SIZE_TABLE), or for the type
; TC_STRUC the size of the structure or table CX (STRUCTURE_SIZE, TABD_SIZE).
TYPE_SIZE:	and	bl, TC_MASK
	cmp	bl, TC_STRUC
	je	@@1
	xor	bh, bh
	mov	al, byte ptr [bx+TYPE_SIZE_TABLE]
	xor	ah, ah
	xor	dx, dx
	ret
@@1:	push	es
	mov	es, cx
	mov	al, byte ptr es:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_STRUCTURE
	je	@@2
	call	SYMBOL_DATA
	mov	ax, word ptr es:[TABD_SIZE]
	mov	dx, word ptr es:[TABD_SIZE+2]
	jmp	short @@3
@@2:	call	SYMBOL_DATA
	mov	ax, word ptr es:[STRUCD_ITEM]
	push	si
	call	STRUCTURE_SIZE
	pop	si
@@3:	pop	es
	ret
; MEMBER_DEFAULT_OPERAND: AX = a new operand with the value the member AX has in the TABLE ES; an
; empty operand when it has none, when the name is not a member (reported) and for a structure ES,
; whose member name is only checked.
MEMBER_DEFAULT_OPERAND:	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_MASK
	cmp	bl, KIND_STRUCTURE
	je	@@3
	call	NEED_TABLE_MEMBER
	jb	@@1
	mov	di, TNODE_VALUE
	call	LOAD_VALUE
	and	ax, ax
	jne	@@2
@@1:	call	NEW_OPERAND
	mov	ax, es
@@2:	ret
@@3:	call	NEED_STRUC_MEMBER
	jmp	@@1
; FIND_STRUC_MEMBER: the member AX of the structure or table ES: DX:AX its offset, BL its type code,
; CX its type symbol. BL 20h and offset 0 after an error: not a member (NEED_STRUC_MEMBER,
; NEED_TABLE_MEMBER), or a static member of a table, which has no offset.
FIND_STRUC_MEMBER:	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_MASK
	cmp	bl, KIND_STRUCTURE
	je	@@3
	call	NEED_TABLE_MEMBER
	jb	@@2
	cmp	byte ptr es:[TNODE_STATIC], 0
	jne	@@1
	mov	ax, word ptr es:[TNODE_OFFSET]
	mov	dx, word ptr es:[TNODE_OFFSET+2]
	mov	bl, byte ptr es:[TNODE_KIND]
	mov	cx, word ptr es:[TNODE_TYPE_SYMBOL]
	ret
@@1:	mov	cx, E_ILLEGAL_WITH_STATIC_MEMBER
	call	ERROR_REPORT
@@2:	mov	bl, TC_TYPED
	xor	ax, ax
	xor	dx, dx
	ret
@@3:	call	NEED_STRUC_MEMBER
	jb	@@2
	mov	bl, byte ptr es:[SMNODE_KIND]
	mov	cx, word ptr es:[SMNODE_TYPE_SYMBOL]
	mov	ax, word ptr es:[SMNODE_OFFSET]
	mov	dx, word ptr es:[SMNODE_OFFSET+2]
	ret
; SYMBOL_LENGTH: DX:AX = LENGTH's value for the symbol ES: a label's or member's element count
; (LABEL_LENGTH), 1 for other kinds. Carry for an undefined symbol, which is marked used (UNDEF_FLAGS
; 80h).
; EVAL_SYMBOL_CALL takes it as undefined.
SYMBOL_LENGTH:	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_MASK
	je	@@2
	test	bl, KIND_LABEL
	jne	@@1
	cmp	bl, KIND_MEMBER
	je	@@1
	xor	dx, dx
	mov	ax, 1
	ret
@@1:	mov	ax, word ptr es:[LABEL_LENGTH]
	mov	dx, word ptr es:[LABEL_LENGTH_HIGH]
	clc
	ret
@@2:	or	byte ptr es:[UNDEF_FLAGS], 80h
	stc
	ret
; SYMBOL_SIZE, SYMBOL_SIZE_BY_KIND: DX:AX = SIZE's value for the symbol ES (SYMBOL_SIZE_BY_KIND with
; its SYM_KIND in BL). In MASM mode the size of its type times its LENGTH, by SYMBOL_SIZE_HANDLERS;
; in Ideal mode SYMBOL_SIZE_IDEAL. Carry for an undefined symbol and one only named in a GROUP
; (KIND_NEW_SEGMENT).
SYMBOL_SIZE:	mov	bl, byte ptr es:[SYM_KIND]
SYMBOL_SIZE_BY_KIND:	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	SYMBOL_SIZE_IDEAL
	test	bl, KIND_LABEL
	jne	@@1
	and	bl, KIND_MASK
	xor	bh, bh
	shl	bx, 1
	jmp	word ptr [bx+SYMBOL_SIZE_HANDLERS]
@@1:	mov	cx, word ptr es:[LABEL_TYPE]
; SIZE_TIMES_LENGTH: DX:AX = the size of the type BL (CX its structure) times the LENGTH of the
; symbol ES; carry clear.
SIZE_TIMES_LENGTH:	call	TYPE_SIZE
	push	ax
	push	dx
	call	SYMBOL_LENGTH
	pop	di
	pop	cx
	mov	bx, ax
	call	far ptr MUL_CHECKED
	mov	ax, word ptr [bx]
	mov	dx, word ptr [bx+2]
	clc
	ret
; SYMBOL_SIZE_IDEAL: SYMBOL_SIZE in Ideal mode: a data label's LABEL_SIZE, 0 for a code label, other
; kinds by SYMBOL_SIZE_IDEAL_HANDLERS.
SYMBOL_SIZE_IDEAL:	test	bl, KIND_LABEL
	jne	@@1
	and	bl, KIND_MASK
	xor	bh, bh
	shl	bx, 1
	jmp	word ptr [bx+SYMBOL_SIZE_IDEAL_HANDLERS]
@@1:	and	bl, KIND_LABEL_TYPE
	je	SIZE_STORED
	cmp	bl, TC_SHORT
	jb	SIZE_STORED
	cmp	bl, TC_STRUC
	je	SIZE_STORED
; SIZE_ZERO: 0, for a kind that has no size.
SIZE_ZERO:	xor	dx, dx
	xor	ax, ax
	ret
; SIZE_STORED: the size kept with the label or member ES (LABEL_SIZE).
SIZE_STORED:	mov	ax, word ptr es:[LABEL_SIZE]
	mov	dx, word ptr es:[LABEL_SIZE_HIGH]
	clc
	ret
; SIZE_UNDEFINED: carry, for an undefined symbol.
SIZE_UNDEFINED:	stc
	ret
; SIZE_TYPEDEF: MASM's SIZE of a TYPEDEF name (its type, TYPED_KIND and TYPED_SYMBOL).
SIZE_TYPEDEF:	push	es
	call	SYMBOL_DATA
	mov	bl, byte ptr es:[TYPED_KIND]
	mov	cx, word ptr es:[TYPED_SYMBOL]
	pop	es
	jmp	SIZE_TIMES_LENGTH
; SIZE_MEMBER: MASM's SIZE of a structure's member.
SIZE_MEMBER:	mov	bl, byte ptr es:[MEMBER_KIND]
	mov	cx, word ptr es:[MEMBER_TYPE]
	jmp	SIZE_TIMES_LENGTH
; SIZE_SEGMENT: a segment's size so far: LOCATION_COUNTER for the open one, else SEG_LOCATION.
SIZE_SEGMENT:	mov	ax, es
	cmp	ax, word ptr ds:[CURRENT_SEGMENT]
	jne	@@1
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER_HIGH]
	ret
@@1:	mov	ax, word ptr es:[SEG_LOCATION]
	mov	dx, word ptr es:[SEG_LOCATION_HIGH]
	clc
	ret
; SIZE_RECORD, SIZE_ENUM, SIZE_STRUC: MASM's SIZE of a record, an ENUM, and a structure or TABLE.
SIZE_RECORD:	push	es
	call	SYMBOL_DATA
	mov	bl, byte ptr es:[REC_TYPE]
	pop	es
	jmp	SIZE_TIMES_LENGTH
SIZE_ENUM:	push	es
	call	SYMBOL_DATA
	mov	bl, byte ptr es:[ENUMD_TYPE]
	pop	es
	jmp	SIZE_TIMES_LENGTH
SIZE_STRUC:	mov	cx, es
	mov	bl, TC_STRUC
	jmp	SIZE_TIMES_LENGTH
; SIZE_TYPEDEF_IDEAL, SIZE_STRUC_IDEAL, SIZE_ENUM_IDEAL, SIZE_RECORD_IDEAL: Ideal mode's SIZE of a
; TYPEDEF, a structure or TABLE, an ENUM and a record: SIZE_OF_TYPE for its type.
SIZE_TYPEDEF_IDEAL:	push	es
	call	SYMBOL_DATA
	mov	bl, byte ptr es:[TYPED_KIND]
	mov	cx, word ptr es:[TYPED_SYMBOL]
	pop	es
	jmp	short SIZE_OF_TYPE
SIZE_STRUC_IDEAL:	mov	cx, es
	mov	bl, TC_STRUC
; SIZE_OF_TYPE: DX:AX = the size of the type BL (CX its structure), carry clear.
SIZE_OF_TYPE:	call	TYPE_SIZE
	clc
	ret
SIZE_ENUM_IDEAL:	call	SYMBOL_DATA
	mov	bl, byte ptr es:[ENUMD_TYPE]
	jmp	SIZE_OF_TYPE
SIZE_RECORD_IDEAL:	call	SYMBOL_DATA
	mov	bl, byte ptr es:[REC_TYPE]
	jmp	SIZE_OF_TYPE
; SYMBOL_MASK: DX:AX = MASK's value for the symbol ES: a record or an ENUM (KIND_ENUM; ones for its
; whole width) or a record field (ones where it lies). Carry for an undefined symbol; anything else
; is "Symbol has no width or mask", and 0.
SYMBOL_MASK:	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_MASK
	stc
	je	@@8
	cmp	bl, KIND_RECORD
	je	@@2
	cmp	bl, KIND_RECORD_FIELD
	je	@@4
	cmp	bl, KIND_ENUM
	je	@@1
	mov	cx, E_SYMBOL_HAS_NO_WIDTH+ERRF_SYMBOL
	mov	di, es
	call	ERROR_REPORT
	xor	ax, ax
	mov	dx, ax
	ret
@@1:	call	SYMBOL_DATA
	mov	cx, word ptr es:[ENUMD_WIDTH]
	jmp	short @@3
@@2:	call	SYMBOL_DATA
	mov	cx, word ptr es:[REC_WIDTH]
@@3:	xor	bl, bl
	jmp	short @@5
@@4:	mov	cl, byte ptr es:[FIELD_WIDTH]
	xor	ch, ch
	push	es
	mov	es, word ptr es:[FIELD_RECORD]
	mov	bl, byte ptr es:[REC_WIDTH]
	pop	es
	sub	bl, byte ptr es:[FIELD_WIDTH]
	sub	bl, byte ptr es:[FIELD_START]
@@5:	xor	ax, ax
	xor	dx, dx
	jcxz	@@8
@@6:	stc
	rcl	ax, 1
	rcl	dx, 1
	loop	@@6
	and	bl, bl
	je	@@8
@@7:	shl	ax, 1
	rcl	dx, 1
	dec	bl
	jne	@@7
@@8:	ret
; SYMBOL_WIDTH: DX:AX = WIDTH's value for the symbol ES: the bits of a record, an ENUM or a record
; field; carry and errors as SYMBOL_MASK.
SYMBOL_WIDTH:	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_MASK
	stc
	je	@@5
	cmp	bl, KIND_RECORD
	je	@@2
	cmp	bl, KIND_RECORD_FIELD
	je	@@3
	cmp	bl, KIND_ENUM
	je	@@1
	mov	cx, E_SYMBOL_HAS_NO_WIDTH+ERRF_SYMBOL
	mov	di, es
	call	ERROR_REPORT
	xor	ax, ax
	jmp	short @@4
@@1:	call	SYMBOL_DATA
	mov	ax, word ptr es:[ENUMD_WIDTH]
	jmp	short @@4
@@2:	call	SYMBOL_DATA
	mov	ax, word ptr es:[REC_WIDTH]
	jmp	short @@4
@@3:	mov	al, byte ptr es:[FIELD_WIDTH]
	xor	ah, ah
@@4:	xor	dx, dx
@@5:	ret
; MARK_PUBLICDLL: flag the symbol ES public for a DLL (SYM_DEBUG_TYPE, SYMN_PUBLICDLL), then public
; (into MARK_PUBLIC).
MARK_PUBLICDLL:	or	byte ptr es:[SYM_DEBUG_TYPE+1], SYMN_PUBLICDLL shr 8
; MARK_PUBLIC, MARK_PUBLICDLL, MARK_REFERENCED: flag the symbol ES public (SYM_KIND, SYMF_PUBLIC),
; public for a DLL (SYMN_PUBLICDLL in SYM_DEBUG_TYPE too), or referenced by a fixup
; (SYMN_REFERENCED).
MARK_PUBLIC:	or	byte ptr es:[SYM_KIND], SYMF_PUBLIC
	ret
MARK_REFERENCED:	or	byte ptr es:[SYM_DEBUG_TYPE+1], SYMN_REFERENCED shr 8
	ret
; ADD_OBJ_PUBLIC, ADD_OBJ_PUBLICDLL, ADD_OBJ_PUBLIC_REF: the symbol ES's object item of that kind,
; from its name, number and address (DX:AX at BX:CX).
ADD_OBJ_PUBLIC:	push	si
	call	SYMBOL_ITEM_ARGS
	mov	bp, word ptr es:[SYM_DEBUG_TYPE]
	and	bp, SYMN_DEBUG_TYPE
	call	far ptr NEW_OBJ_PUBLIC
	pop	si
	ret
ADD_OBJ_PUBLICDLL:	push	si
	call	SYMBOL_ITEM_ARGS
	mov	bp, word ptr es:[SYM_DEBUG_TYPE]
	and	bp, SYMN_DEBUG_TYPE
	call	far ptr NEW_OBJ_PUBLICDLL
	pop	si
	ret
ADD_OBJ_PUBLIC_REF:	push	si
	call	SYMBOL_ITEM_ARGS
	call	far ptr NEW_OBJ_PUBLIC_REF
	pop	si
	ret
; SYMBOL_ITEM_ARGS: the registers a NEW_OBJ_PUBLIC call takes, from the symbol ES and its address.
SYMBOL_ITEM_ARGS:	mov	di, dx
	mov	dx, bx
	mov	bx, cx
	mov	si, ax
; SYMBOL_NAME_HANDLE: AX = the handle of the symbol ES's public name (SYM_NAME_HANDLE), CX its
; length, one more than SYM_NAME_LENGTH when an underscore was put before it (SYMN_UNDERSCORE).
SYMBOL_NAME_HANDLE:	mov	ax, word ptr es:[SYM_NAME_HANDLE]
	mov	cl, byte ptr es:[SYM_DEBUG_TYPE+1]
	rol	cl, 1
	and	cx, 1
	add	cl, byte ptr es:[SYM_NAME_LENGTH]
	ret
; FOR_EACH_PUBLIC, RESET_DATA_CHAINS, END_PASS_DATA_CHAINS: FOR_EACH_SYMBOL's walk of the symbols
; with the callback OBJ_PUBLIC_CALLBACK, RESET_DATA_CALLBACK or
; END_PASS_DATA_CALLBACK.
FOR_EACH_PUBLIC:	mov	si, offset OBJ_PUBLIC_CALLBACK
	jmp	FOR_EACH_SYMBOL
OBJ_PUBLIC_CALLBACK:	test	byte ptr es:[SYM_KIND], SYMF_PUBLIC
	jne	@@1
	ret
@@1:	mov	dx, ax
	mov	ax, word ptr es:[SYM_TOKEN]
	test	byte ptr es:[SYM_DEBUG_TYPE+1], SYMN_PUBLICDLL shr 8
	jne	@@2
	jmp	PUBLIC_SYMBOL_ITEM
@@2:	jmp	PUBLICDLL_SYMBOL_ITEM
; FOR_EACH_REFERENCED: with OPTF_OVERLAY_CODE, FOR_EACH_SYMBOL's walk with OBJ_REFERENCED_CALLBACK:
; the object items of the symbols fixups refer to; after the last pass, next to
; FOR_EACH_PUBLIC.
FOR_EACH_REFERENCED:	testflag	word ptr ds:[OPTION_FLAGS], OPTF_OVERLAY_CODE
	je	FOR_EACH_REFERENCED_RET
	mov	si, offset OBJ_REFERENCED_CALLBACK
	jmp	FOR_EACH_SYMBOL
OBJ_REFERENCED_CALLBACK:	test	byte ptr es:[SYM_KIND], SYMF_PUBLIC+KIND_LABEL_EXTERNAL
	jne	FOR_EACH_REFERENCED_RET
	test	byte ptr es:[SYM_DEBUG_TYPE+1], SYMN_REFERENCED shr 8
	jne	REFERENCED_SYMBOL_JUMP
; FOR_EACH_REFERENCED_RET: return: a jump island placed after FOR_EACH_REFERENCED, also
; OBJ_REFERENCED_CALLBACK's return.
FOR_EACH_REFERENCED_RET:	ret
; REFERENCED_SYMBOL_JUMP: on to REFERENCED_SYMBOL_ITEM for the symbol AX.
REFERENCED_SYMBOL_JUMP:	mov	dx, ax
	mov	ax, word ptr es:[SYM_TOKEN]
	jmp	REFERENCED_SYMBOL_ITEM
RESET_DATA_CHAINS:	mov	si, offset RESET_DATA_CALLBACK
	jmp	FOR_EACH_SYMBOL
RESET_DATA_CALLBACK:	mov	al, byte ptr es:[SYM_KIND]
	test	al, KIND_LABEL
	je	@@1
	ret
@@1:	and	al, KIND_MASK
	cmp	al, KIND_TEXT_MACRO
	je	@@2
	cmp	al, KIND_MACRO
	je	@@2
	cmp	al, KIND_STRUCTURE
	je	@@2
	cmp	al, KIND_RECORD
	je	@@2
	cmp	al, KIND_TABLE
	je	@@2
	cmp	al, KIND_TYPEDEF
	je	@@2
	cmp	al, KIND_REGISTER
	je	@@2
	cmp	al, KIND_EQUATE
	je	@@2
	cmp	al, KIND_ALIAS
	je	@@2
	ret
@@2:	mov	word ptr es:[SYM_DATA_BLOCK], 0
	ret
END_PASS_DATA_CHAINS:	mov	si, offset END_PASS_DATA_CALLBACK
	jmp	short FOR_EACH_SYMBOL
END_PASS_DATA_CALLBACK:	mov	dx, ax
	mov	al, byte ptr es:[SYM_KIND]
	test	al, KIND_LABEL
	je	@@1
	ret
@@1:	and	al, KIND_MASK
	cmp	al, KIND_TEXT_MACRO
	je	@@4
	cmp	al, KIND_MACRO
	je	@@4
	cmp	al, KIND_RECORD
	je	@@4
	cmp	al, KIND_STRUCTURE
	je	@@4
	cmp	al, KIND_TABLE
	je	@@4
	cmp	al, KIND_TYPEDEF
	je	@@4
	cmp	al, KIND_REGISTER
	je	@@4
	cmp	al, KIND_EQUATE
	je	@@2
	cmp	al, KIND_ALIAS
	je	@@4
	ret
@@2:	mov	cx, word ptr es:[SYM_DATA_BLOCK]
	jcxz	@@4
	push	es
	mov	es, cx
	mov	di, 8
	call	VALUE_SYMBOL
	cmp	ax, dx
	jne	@@3
	call	CLEAR_VALUE_SYMBOL
	pop	es
	call	NOTE_PASS_DEPENDENT
	jmp	short @@4
@@3:	pop	es
@@4:	mov	word ptr es:[SYM_DATA_BLOCK], 0
	ret
; FOR_EACH_SYMBOL: the routine SI (FOR_EACH_SYMBOL_ROUTINE) called for every symbol in the hash
; table (HASH_TABLE_SEG).
FOR_EACH_SYMBOL:	mov	word ptr ds:[FOR_EACH_SYMBOL_ROUTINE], si
	mov	es, word ptr ds:[HASH_TABLE_SEG]
	xor	si, si
	mov	cx, word ptr ds:[HASH_TABLE_SLOTS]
@@1:	db	26h, 0ADh	; lods word ptr es:[si]
	and	ax, ax
	jne	@@3
@@2:	loop	@@1
	ret
@@3:	push	si
	push	cx
	mov	es, ax
	call	word ptr ds:[FOR_EACH_SYMBOL_ROUTINE]
	pop	cx
	pop	si
	mov	es, word ptr ds:[HASH_TABLE_SEG]
	jmp	@@2
; SET_SYMBOL_DEBUG_TYPE: the symbol ES's debug type index (SYM_DEBUG_TYPE's SYMN_DEBUG_TYPE bits) :=
; BX.
SET_SYMBOL_DEBUG_TYPE:	and	word ptr es:[SYM_DEBUG_TYPE], not SYMN_DEBUG_TYPE
	or	word ptr es:[SYM_DEBUG_TYPE], bx
	ret
; SYMBOL_NAME: the name of the symbol ES: ES:DI its characters, CX its length.
SYMBOL_NAME:	mov	cl, byte ptr es:[SYM_NAME_LENGTH]
	les	di, dword ptr es:[SYM_NAME]
	xor	ch, ch
	ret
; SYMBOL_NAME_TEXT: the text of the symbol ES's public name: ES:DI its characters, CX its length.
SYMBOL_NAME_TEXT:	call	SYMBOL_NAME_HANDLE
	call	far ptr HANDLE_ADDRESS
	ret
; SYMBOL_KIND: ES = the symbol AX, AL its kind byte, DI its word at +1Ch (a label's, member's or
; GLOBAL name's type; a segment's defining source record).
SYMBOL_KIND:	mov	es, ax
	mov	al, byte ptr es:[SYM_KIND]
	and	al, KIND_MASK
	mov	di, word ptr es:[LABEL_TYPE]
	ret
; DEBUG_TYPE: with debug information (/zi, OPTF_SYMBOLS), BX = the type index of the type BL
; (DEBUG_TYPE_INDEXES; AX the structure for a structure type, DEBUG_STRUC_TYPE); 0 without, and for a
; type code without TC_TYPED.
DEBUG_TYPE:	testflag	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@2
@@1:	xor	bx, bx
	ret
@@2:	test	bl, TC_TYPED
	je	@@1
	and	bx, TC_MASK
	cmp	bx, TC_STRUC
	je	DEBUG_STRUC_TYPE
	shl	bx, 1
	mov	bx, word ptr [bx+DEBUG_TYPE_INDEXES]
	ret
; DEBUG_STRUC_TYPE: the type index of the structure AX.
DEBUG_STRUC_TYPE:	push	es
	push	si
	mov	es, ax
	call	SYMBOL_DATA
	mov	bx, word ptr es:[STRUCD_DEBUG_TYPE]
	pop	si
	pop	es
	ret
; DEBUG_PROC_TYPE, DEBUG_TYPE_FAR: DEBUG_TYPE for a procedure's label, through the table
; DEBUG_PROC_TYPE_INDEXES, or DEBUG_PASCAL_PROC_TYPE_INDEXES when the procedure's language pops its
; arguments (PROCF_CALLEE_POPS); DEBUG_TYPE_FAR the same with bit 12 set, which the label code
; (NOTE_PROC_LABEL (*1)) uses for a procedure with arguments or locals under PROCF_LANGUAGE_GIVEN.
DEBUG_PROC_TYPE:	testflag	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@2
@@1:	xor	bx, bx
	ret
@@2:	test	bl, TC_TYPED
	je	@@1
	and	bx, TC_MASK
	cmp	bx, TC_STRUC
	je	DEBUG_STRUC_TYPE
	shl	bx, 1
	mov	di, DEBUG_PROC_TYPE_INDEXES
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_CALLEE_POPS
	je	@@3
	mov	di, DEBUG_PASCAL_PROC_TYPE_INDEXES
@@3:	mov	bx, word ptr [bx+di]
	ret
DEBUG_TYPE_FAR:	call	DEBUG_PROC_TYPE
	or	bh, 10h
	ret
; NOTE_UNDEFINED_REF, NOTE_UNDEFINED_REF_UNUSED, NOTE_UNDEFINED_VALUE: how the symbol ES is used
; while it is still undefined, set in UNDEF_FLAGS: 0Ah (unless the byte after ANOTHER_PASS_NEEDED is
; set), 6 or 1. A defined symbol is left alone.
NOTE_UNDEFINED_REF:	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	cmp	byte ptr ds:[ANOTHER_PASS_NEEDED+1], 0
	jne	@@1
	or	byte ptr es:[UNDEF_FLAGS], 0Ah
@@1:	ret
NOTE_UNDEFINED_REF_UNUSED:	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[UNDEF_FLAGS], 6
@@1:	ret
NOTE_UNDEFINED_VALUE:	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[UNDEF_FLAGS], 1
@@1:	ret
; IS_RECORD_OR_STRUC: zero flag when the symbol AX is a type name: a record, TABLE, structure, ENUM
; or TYPEDEF. AX kept, BP used.
IS_RECORD_OR_STRUC:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_RECORD
	je	@@1
	cmp	al, KIND_TABLE
	je	@@1
	cmp	al, KIND_STRUCTURE
	je	@@1
	cmp	al, KIND_ENUM
	je	@@1
	cmp	al, KIND_TYPEDEF
@@1:	mov	ax, ds
	mov	ds, bp
	ret
; IS_TABLE_OR_STRUC: zero flag when the symbol AX is a TABLE or a structure (an object's type). AX
; and ES kept.
IS_TABLE_OR_STRUC:	push	ax
	push	es
	mov	es, ax
	mov	al, byte ptr es:[SYM_KIND]
	pop	es
	and	al, KIND_MASK
	cmp	al, KIND_TABLE
	je	@@1
	cmp	al, KIND_STRUCTURE
@@1:	pop	ax
	ret
; NOT_A_NAME, LINE_END_OR_DIGIT_NAME: zero flag when the token AX is no name: punctuation (AH 0; for
; LINE_END_OR_DIGIT_NAME only the end of the line, AL 0 too), or a symbol of kind 0Bh, a word that
; begins with a digit.
NOT_A_NAME:	and	ah, ah
	jne	@@1
	ret
@@1:	mov	bp, ds
	mov	ds, ax
	cmp	byte ptr ds:[SYM_KIND], KIND_DIGIT_NAME
	mov	ds, bp
	ret
LINE_END_OR_DIGIT_NAME:	and	ah, ah
	je	@@1
	mov	bp, ds
	mov	ds, ax
	cmp	byte ptr ds:[SYM_KIND], KIND_DIGIT_NAME
	mov	ds, bp
	ret
@@1:	and	al, al
	ret
; NAME_SYMBOL: AX = the symbol the name DX stands for (a text macro whose text is a symbol's name
; gives that symbol).
NAME_SYMBOL:	mov	es, dx
	mov	al, byte ptr es:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_TEXT_MACRO
	je	@@2
@@1:	mov	es, dx
	mov	ax, word ptr es:[SYM_TOKEN]
	ret
@@2:	push	dx
	call	SYMBOL_DATA
	pop	dx
	cmp	word ptr es:[TEXT_TOKENS_SIZE], 0
	je	@@1
	mov	ax, word ptr es:[TEXT_TOKENS]
	call	far ptr HANDLE_ADDRESS
	mov	dx, word ptr es:[di]
	jmp	@@1
; GLOBAL_WAS_USED: zero flag clear when the undefined symbol AX has been used: its type or LENGTH
; asked for (UNDEF_FLAGS 80h, set by GLOBAL_TYPE and SYMBOL_LENGTH); a GLOBAL name so used becomes
; an external.
GLOBAL_WAS_USED:	mov	bp, ds
	mov	ds, ax
	test	byte ptr ds:[UNDEF_FLAGS], 80h
	mov	ds, bp
	ret
; MARK_SEGMENT_USED, SEGMENT_USED: a segment's has-code flag (+19h): set, and tested.
MARK_SEGMENT_USED:	mov	byte ptr es:[SEG_USED], 1
	ret
SEGMENT_USED:	cmp	byte ptr es:[SEG_USED], 0
	ret
; SEGMENT_AT_MOST_BYTE, SEGMENT_AT_MOST_WORD, SEGMENT_AT_MOST_DWORD, SEGMENT_AT_MOST_PARA: ALIGN's
; tests of the segment ES's alignment (SEG_ATTR): zero flag when it is byte; byte or word; byte, word
; or dword; or one of these or para. ALIGN 2, 4, 8 and 16 use them for "Segment alignment not strict
; enough", so ALIGN 16 warns in a PARA segment too.
SEGMENT_AT_MOST_BYTE:	mov	al, byte ptr es:[SEG_ATTR]
	and	al, SEGF_ALIGN
	jmp	short ALIGN_TEST_BYTE
SEGMENT_AT_MOST_WORD:	mov	al, byte ptr es:[SEG_ATTR]
	and	al, SEGF_ALIGN
	jmp	short ALIGN_TEST_WORD
SEGMENT_AT_MOST_DWORD:	mov	al, byte ptr es:[SEG_ATTR]
	and	al, SEGF_ALIGN
	jmp	short ALIGN_TEST_DWORD
SEGMENT_AT_MOST_PARA:	mov	al, byte ptr es:[SEG_ATTR]
	and	al, SEGF_ALIGN
	cmp	al, SEGA_PARA
	je	ALIGN_TEST_RET
ALIGN_TEST_DWORD:	cmp	al, SEGA_DWORD
	je	ALIGN_TEST_RET
ALIGN_TEST_WORD:	cmp	al, SEGA_WORD
	je	ALIGN_TEST_RET
ALIGN_TEST_BYTE:	cmp	al, SEGA_BYTE
ALIGN_TEST_RET:	ret
; IS_EXTERNAL_SYMBOL: zero flag clear when the symbol AX is external: KIND_EXTERNAL (an external
; value, ABS) or a label of an external or communal kind (KIND_LABEL with KIND_LABEL_EXTERNAL); AX
; kept, BP used.
IS_EXTERNAL_SYMBOL:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	test	al, KIND_LABEL
	je	@@1
	test	al, KIND_LABEL_EXTERNAL
	mov	ax, ds
	mov	ds, bp
	ret
@@1:	cmp	al, KIND_EXTERNAL
	je	RETURN_NOT_ZERO_DS
	xor	al, al
	mov	ax, ds
	mov	ds, bp
	ret
; RETURN_NOT_ZERO_DS: zero flag clear, AX the symbol, DS restored.
RETURN_NOT_ZERO_DS:	xor	al, al
	dec	al
	mov	ax, ds
	mov	ds, bp
	ret
; IS_PUBLIC_SYMBOL: zero flag clear when the symbol AX is public (SYMF_PUBLIC). ES kept.
IS_PUBLIC_SYMBOL:	push	es
	mov	es, ax
	test	byte ptr es:[SYM_KIND], SYMF_PUBLIC
	pop	es
	ret
; SEGMENT_USE32_FLAG: zero flag clear when the segment AX is USE32.
SEGMENT_USE32_FLAG:	mov	bp, ds
	mov	ds, ax
	test	byte ptr ds:[SEG_ATTR], SEGF_USE32
	mov	ds, bp
	ret
; IS_ADDRESS_SYMBOL: zero flag clear when the symbol AX stands for an address: any symbol but a
; segment, and a segment in MASM mode; in Ideal mode (MODEF_IDEAL) an AT segment (alignment
; 0, always private) or a private or common segment aligned PARA or PAGE gives zero flag set.
IS_ADDRESS_SYMBOL:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_SEGMENT
	jne	@@2
	testflag	word ptr ss:[MODE_FLAGS], MODEF_IDEAL
	je	RETURN_NOT_ZERO_DS
	mov	al, byte ptr ds:[SEG_ATTR]
	and	al, SEGF_COMBINE
	je	@@1
	cmp	al, SEGC_COMMON
	jne	@@2
@@1:	mov	al, byte ptr ds:[SEG_ATTR]
	and	al, SEGF_ALIGN
	je	@@2
	cmp	al, SEGA_PARA
	je	@@2
	cmp	al, SEGA_PAGE
@@2:	mov	ax, ds
	mov	ds, bp
	ret
; IS_DEFINED_BODY: IS_DEFINED_NAME's test by the symbol AX's kind: zero flag clear when defined: a
; label, or a text macro, macro, structure, TABLE, register, = equate or alias whose data block is
; defined (DATA_FLAGS bit 0), or any other kind but KIND_DIGIT_NAME and KIND_NEW_SEGMENT; an
; undefined symbol gives zero flag and gets UNDEF_FLAGS 1 (bit 0, as NOTE_UNDEFINED_VALUE gives it).
; AX and ES kept.
IS_DEFINED_BODY:	push	ax
	push	es
	mov	es, ax
	mov	al, byte ptr es:[SYM_KIND]
	and	al, KIND_MASK
	test	al, KIND_LABEL
	jne	@@4
	cmp	al, KIND_UNDEFINED
	je	@@2
	cmp	al, KIND_NEW_SEGMENT
	je	@@3
	cmp	al, KIND_DIGIT_NAME
	je	@@3
	cmp	al, KIND_MACRO
	je	@@1
	cmp	al, KIND_REGISTER
	je	@@1
	cmp	al, KIND_STRUCTURE
	je	@@1
	cmp	al, KIND_TABLE
	je	@@1
	cmp	al, KIND_TEXT_MACRO
	je	@@1
	cmp	al, KIND_ALIAS
	je	@@1
	cmp	al, KIND_EQUATE
	jne	@@4
@@1:	push	es
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	call	SYMBOL_DATA
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	test	byte ptr es:[DATA_FLAGS], 1
	pop	es
	jmp	short @@4
@@2:	or	byte ptr es:[UNDEF_FLAGS], 1
@@3:	xor	al, al
@@4:	pop	es
	pop	ax
	ret
; IS_SCOPED_SYMBOL: zero flag when the symbol AX has no local scope (SYM_SCOPE 0, a global name);
; clear when it belongs to a procedure's @@ scope.
IS_SCOPED_SYMBOL:	mov	bp, ds
	mov	ds, ax
	cmp	word ptr ds:[SYM_SCOPE], 0
	mov	ds, bp
	ret
; IS_RESERVED_WORD: zero flag clear when the symbol AX is a reserved word (SYMF_RESERVED, the mark
; LOAD_KEYWORDS and FIND_KEYWORDS give a keyword). NAMED_EQU asks it: "name EQU keyword" is a text
; equate, not an alias. BP is used; AX kept.
IS_RESERVED_WORD:	mov	bp, ds
	mov	ds, ax
	test	byte ptr ds:[SYM_DEBUG_TYPE+1], SYMF_RESERVED
	mov	ds, bp
	ret
; IS_REGISTER_SYMBOL: zero flag when the symbol AX is a register (kind 7).
IS_REGISTER_SYMBOL:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_REGISTER
	mov	ax, ds
	mov	ds, bp
	ret
; IS_TEXT_OR_ALIAS: zero flag when the symbol AX is of kind 1 or 0Eh (a text macro or an alias).
IS_TEXT_OR_ALIAS	label	near
	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_TEXT_MACRO
	je	@@1
	cmp	al, KIND_ALIAS
@@1:	mov	ax, ds
	mov	ds, bp
	ret
; IS_SYMBOL_OF_KIND: zero flag when the symbol AX is of the kind BL (KIND_*). AX kept, BP used.
IS_SYMBOL_OF_KIND:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, bl
	mov	ax, ds
	mov	ds, bp
	ret
; IS_MACRO_WITH_BODY: zero flag when the symbol AX is a macro (KIND_MACRO) whose data block is
; defined (DATA_FLAGS bit 0: its body is there). AX kept; BP changed, and ES for a macro.
IS_MACRO_WITH_BODY:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_MACRO
	mov	ax, ds
	mov	ds, bp
	je	@@1
	ret
@@1:	mov	es, ax
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	call	SYMBOL_DATA
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@2
	xor	al, al
	pop	ax
	ret
@@2:	xor	al, al
	dec	al
	pop	ax
	ret
; MAKE_GLOBAL: the symbol ES declared GLOBAL with the kind BL and type AX, in the current segment.
MAKE_GLOBAL:	mov	byte ptr es:[UNDEF_KIND], bl
	mov	word ptr es:[UNDEF_TYPE], ax
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	mov	word ptr es:[UNDEF_SEGMENT], ax
	or	byte ptr es:[UNDEF_FLAGS], 40h
	ret
; GLOBAL_TYPE: the kind and type a GLOBAL declaration gave the undefined symbol ES (BL =
; UNDEF_KIND, AX = UNDEF_TYPE), BH its segment's size (0 none, 1 16-bit, 2 USE32); the symbol is
; marked used (UNDEF_FLAGS 80h).
GLOBAL_TYPE:	xor	bh, bh
	mov	cx, word ptr es:[UNDEF_SEGMENT]
	jcxz	@@2
	push	es
	mov	es, cx
	inc	bh
	test	byte ptr es:[SEG_ATTR], SEGF_USE32
	je	@@1
	inc	bh
@@1:	pop	es
@@2:	mov	bl, byte ptr es:[UNDEF_KIND]
	mov	ax, word ptr es:[UNDEF_TYPE]
	or	byte ptr es:[UNDEF_FLAGS], 80h
	ret
; CHECK_MACRO_NAME, CHECK_FIELD_NAME, CHECK_RECORD_NAME, CHECK_STRUC_NAME, CHECK_TABLE_NAME,
; CHECK_ENUM_NAME, CHECK_TYPEDEF_NAME: the name ES being declared must be new or already of that kind
; (KIND_MACRO, KIND_RECORD_FIELD, KIND_RECORD, KIND_STRUCTURE, KIND_TABLE, KIND_ENUM, KIND_TYPEDEF):
; zero flag set; else ERROR_SYMBOL_KIND, zero flag clear. A new name that is a reserved word only
; gets the warning of CHECK_RESERVED_WORD.
CHECK_MACRO_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_MACRO
	jne	@@2
	ret
@@1:	mov	bh, 9
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
; DEFINE_MACRO_SYMBOL: make the symbol ES a macro and set ES to its data block for this definition: a
; new symbol gets its first block, the symbol entry's own second paragraph (VALUE_BLOCK_IN_SYMBOL);
; one already defined gets a new block in the first pass or the block of this source place in later
; passes (VALUE_BLOCK_AGAIN). The block is then emptied (FREE_MACRO_BODY).
DEFINE_MACRO_SYMBOL:	mov	bx, offset VALUE_BLOCK_AGAIN
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[SYM_KIND], KIND_MACRO
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL
@@1:	call	bx
	mov	es, ax
	jmp	FREE_MACRO_BODY
; DEFINE_MACRO_WITH_BODY: DEFINE_MACRO_SYMBOL, then its data block marked defined (DATA_FLAGS bit 0).
DEFINE_MACRO_WITH_BODY:	call	DEFINE_MACRO_SYMBOL
	or	byte ptr es:[DATA_FLAGS], 1
	ret
; ADD_MACRO_NAME: add the dummy argument or LOCAL name AX to the end of the list MAC_PARAMS of the
; macro data block ES, with the flags BL (MPARF_*) and the default text at DX, CX characters (kept in
; a handle). "Duplicate dummy argument" when the list has the name already.
ADD_MACRO_NAME:	push	dx
	push	cx
ADD_MACRO_NAME_SEARCH:	mov	dx, ax
	mov	di, MAC_PARAMS
@@1:	mov	cx, word ptr es:[di]
	jcxz	@@2
	mov	es, cx
	cmp	word ptr es:[MPARAM_SYMBOL], dx
	je	@@4
	mov	di, MPARAM_NEXT
	jmp	@@1
@@2:	call	ALLOC_SYMBOL_DATA
	mov	word ptr es:[di], ax
	mov	es, ax
	xor	ax, ax
	mov	word ptr es:[MPARAM_NEXT], ax
	mov	word ptr es:[MPARAM_SYMBOL], dx
	mov	byte ptr es:[MPARAM_FLAGS], bl
	pop	cx
	pop	bx
	jcxz	@@3
	mov	ax, cx
	push	es
	push	si
	call	far ptr ALLOC_HANDLE
	mov	si, bx
	push	cx
	rep movsb
	pop	cx
	pop	si
	pop	es
	mov	word ptr es:[MPARAM_DEFAULT], ax
@@3:	mov	word ptr es:[MPARAM_DEFAULT_LENGTH], cx
	ret
@@4:	mov	di, dx
	pop	cx
	pop	dx
	mov	cx, E_DUPLICATE_DUMMY_ARGUMENT+ERRF_SYMBOL
	jmp	ERROR_REPORT
; ADD_MACRO_LINE: keep the line at BX, CX characters, in a new handle and add it to the body of the
; macro data block ES: to the block MAC_BODY_LAST, or to a new one when that holds 4 lines.
ADD_MACRO_LINE:	mov	ax, cx
	push	es
	call	far ptr ALLOC_HANDLE
	mov	dl, cl
	inc	cx
	shr	cx, 1
	mov	si, bx
	rep movsw
	mov	bx, ax
	pop	es
	mov	di, MAC_BODY
	push	es
	mov	cx, word ptr es:[MAC_BODY_LAST]
	jcxz	@@3
	mov	es, cx
	cmp	byte ptr es:[MBODY_COUNT], 4
	je	@@2
	pop	ax
@@1:	mov	al, byte ptr es:[MBODY_COUNT]
	mov	ah, al
	shl	al, 1
	add	al, ah
	cbw
	add	ax, MBODY_LINES
	inc	byte ptr es:[MBODY_COUNT]
	mov	di, ax
	mov	word ptr es:[di], bx
	mov	byte ptr es:[di+2], dl
	ret
@@2:	mov	di, MBODY_NEXT
@@3:	call	ALLOC_SYMBOL_DATA
	mov	word ptr es:[di], ax
	pop	es
	mov	word ptr es:[MAC_BODY_LAST], ax
	mov	es, ax
	xor	ax, ax
	mov	word ptr es:[MBODY_NEXT], ax
	mov	byte ptr es:[MBODY_COUNT], al
	jmp	@@1
; CHECK_STRUC_MEMBER_NAME, DEFINE_STRUC_MEMBER: a structure member's name must be new
; (CHECK_RESERVED_WORD) or a member (kind 4); make the symbol ES a member of type code BL (20h
; added, MEMBER_KIND) and type CX (MEMBER_TYPE) at the location counter (MEMBER_OFFSET). A member
; already defined is checked to be the same ("Symbol already defined elsewhere" when not), unless
; PASSF_MOVED or PASSF_SECOND is set, then its type and offset are stored again.
CHECK_STRUC_MEMBER_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_MEMBER
	jne	@@2
	ret
@@1:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
DEFINE_STRUC_MEMBER:	or	bl, 20h
	test	byte ptr es:[SYM_KIND], KIND_MASK
	je	@@2
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@3
	cmp	bl, byte ptr es:[MEMBER_KIND]
	jne	@@1
	cmp	cx, word ptr es:[MEMBER_TYPE]
	jne	@@1
	cmp	ax, word ptr es:[MEMBER_OFFSET]
	jne	@@1
	cmp	dx, word ptr es:[MEMBER_OFFSET_HIGH]
	jne	@@1
	ret
@@1:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	mov	di, es
	jmp	ERROR_REPORT
@@2:	or	byte ptr es:[SYM_KIND], KIND_MEMBER
	mov	byte ptr es:[MEMBER_KIND], bl
@@3:	mov	word ptr es:[MEMBER_TYPE], cx
	mov	word ptr es:[MEMBER_OFFSET], ax
	mov	word ptr es:[MEMBER_OFFSET_HIGH], dx
	ret
; STRUC_MEMBER_FIELDS: the member ES's offset DX:AX, kind BL, type CX.
STRUC_MEMBER_FIELDS:	mov	ax, word ptr es:[MEMBER_OFFSET]
	mov	dx, word ptr es:[MEMBER_OFFSET_HIGH]
	mov	bl, byte ptr es:[MEMBER_KIND]
	mov	cx, word ptr es:[MEMBER_TYPE]
	ret
; CHECK_FIELD_NAME: a record field's name must be new (CHECK_RESERVED_WORD) or a field (kind 0Ah);
; else ERROR_SYMBOL_KIND.
CHECK_FIELD_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_RECORD_FIELD
	jne	@@2
	ret
@@1:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
; DEFINE_FIELD_SYMBOL: make the symbol ES a record field (kind 0Ah) of the record whose data
; block is AX (FIELD_RECORD), DH bits wide (FIELD_WIDTH), DL the width of the fields before it
; (FIELD_START; its shift is computed by RECORD_FIELD_SHIFT); a field already defined is checked
; to be the same ("Symbol already defined elsewhere" when not), unless PASSF_MOVED or PASSF_SECOND
; is set, then stored again.
DEFINE_FIELD_SYMBOL:	test	byte ptr es:[SYM_KIND], KIND_MASK
	je	@@2
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@3
	cmp	dl, byte ptr es:[FIELD_START]
	jne	@@1
	cmp	dh, byte ptr es:[FIELD_WIDTH]
	jne	@@1
	cmp	ax, word ptr es:[FIELD_RECORD]
	jne	@@1
	ret
@@1:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	mov	di, es
	jmp	ERROR_REPORT
@@2:	or	byte ptr es:[SYM_KIND], KIND_RECORD_FIELD
@@3:	mov	byte ptr es:[FIELD_START], dl
	mov	byte ptr es:[FIELD_WIDTH], dh
	mov	word ptr es:[FIELD_RECORD], ax
	ret
; RECORD_FIELD_SHIFT: DX:AX = the field ES's shift within its record.
RECORD_FIELD_SHIFT:	push	es
	mov	es, word ptr es:[FIELD_RECORD]
	mov	al, byte ptr es:[REC_WIDTH]
	pop	es
	sub	al, byte ptr es:[FIELD_START]
	sub	al, byte ptr es:[FIELD_WIDTH]
	xor	ah, ah
	xor	dx, dx
	ret
; CHECK_RECORD_NAME: a RECORD's name must be new (CHECK_RESERVED_WORD) or a record (kind 0Dh); else
; ERROR_SYMBOL_KIND.
CHECK_RECORD_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_RECORD
	jne	@@2
	ret
@@1:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
; DEFINE_RECORD_SYMBOL: make the symbol ES a record: ES = its data block (DEFINE_DATA_BLOCK). Zero
; flag when this definition is new: no fields and width 0 yet.
DEFINE_RECORD_SYMBOL:	mov	al, KIND_RECORD
	call	DEFINE_DATA_BLOCK
	jne	@@1
	xor	ax, ax
	mov	word ptr es:[REC_FIELDS], ax
	mov	word ptr es:[REC_WIDTH], ax
@@1:	ret
; SET_RECORD_WIDTH: a record's width AX bits (+8): its type byte, word or doubleword (21h, 22h,
; 23h; +0Ch); with debug information (OPTF_SYMBOLS: /zi, or the undocumented /zz), when
; PASS_FLAGS bits 0-1 are clear, the debug type records of its fields and of the record itself
; (NEW_OBJ_RECORD_FIELD, NEW_OBJ_STRUC_TYPE).
SET_RECORD_WIDTH:	mov	bl, 21h
	cmp	ax, 8
	jbe	@@1
	mov	bl, 22h
	cmp	ax, 10h
	jbe	@@1
	mov	bl, 23h
@@1:	mov	word ptr es:[REC_WIDTH], ax
	mov	byte ptr es:[REC_TYPE], bl
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@2
	ret
@@2:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	SET_RECORD_WIDTH_RET
	mov	cx, word ptr es:[REC_FIELDS]
	push	dx
	push	es
	call	NEW_RECORD_FIELD_ITEMS
	call	far ptr NEW_TYPE_INDEXES
	pop	es
	mov	dx, bx
	mov	word ptr es:[REC_DEBUG_TYPE], dx
	mov	bl, byte ptr es:[REC_TYPE]
	pop	ax
	mov	es, ax
	and	bl, 0DFh
	xor	bh, bh
	mov	bl, byte ptr [bx+TYPE_SIZE_TABLE]
	push	si
	mov	si, bx
	push	es
	push	dx
	call	SYMBOL_NAME
	call	far ptr ADDRESS_HANDLE
	xor	di, di
	pop	bp
	push	bp
	call	far ptr NEW_OBJ_STRUC_TYPE
	pop	bx
	pop	es
	call	NOTE_STRUC_DEBUG_NAME
	pop	si
SET_RECORD_WIDTH_RET:	ret
; NEW_RECORD_FIELD_ITEMS: the object items (NEW_OBJ_RECORD_FIELD) of the record fields in the list
; CX, the last one first; a field 0 bits wide gets none.
NEW_RECORD_FIELD_ITEMS:	jcxz	SET_RECORD_WIDTH_RET
	mov	es, cx
	mov	cx, word ptr es:[RFNODE_NEXT]
	push	es
	call	NEW_RECORD_FIELD_ITEMS
	pop	es
	mov	bl, byte ptr es:[RFNODE_WIDTH]
	and	bl, bl
	je	SET_RECORD_WIDTH_RET
	mov	es, word ptr es:[RFNODE_FIELD]
	push	si
	call	SYMBOL_NAME
	call	far ptr ADDRESS_HANDLE
	mov	bp, word ptr ds:[DEBUG_TYPE_INDEXES+6]
	call	far ptr NEW_OBJ_RECORD_FIELD
	pop	si
	ret
; FIND_RECORD_FIELD: ES = the list entry (RFNODE_*) of the field AX in the record ES; "Record member
; not found" when it has none.
FIND_RECORD_FIELD:	push	ax
	call	SYMBOL_DATA
	pop	di
	mov	cx, word ptr es:[REC_FIELDS]
@@1:	jcxz	@@2
	mov	es, cx
	cmp	di, word ptr es:[RFNODE_FIELD]
	je	@@3
	mov	cx, word ptr es:[RFNODE_NEXT]
	jmp	@@1
@@2:	mov	cx, E_RECORD_MEMBER_NOT_FOUND+ERRF_SYMBOL
	jmp	ERROR_REPORT
@@3:	ret
; RECORD_DEFAULT_VALUE: DX:AX = a value of the record ES, its fields' values packed together (the
; first field highest): for each field the routine SI is called with BX the field and DX:AX its
; default (RFNODE_DEFAULT) and returns the value to use in DX:AX, which is cut to the field's width.
RECORD_DEFAULT_VALUE:	call	SYMBOL_DATA
	xor	ax, ax
	xor	dx, dx
	mov	cx, word ptr es:[REC_FIELDS]
@@1:	jcxz	@@4
	mov	es, cx
	xor	di, di
	xor	cx, cx
	mov	bl, byte ptr es:[RFNODE_WIDTH]
	and	bl, bl
	je	@@3
@@2:	shl	ax, 1
	rcl	dx, 1
	stc
	rcl	cx, 1
	rcl	di, 1
	dec	bl
	jne	@@2
@@3:	push	word ptr es:[RFNODE_NEXT]
	push	ax
	push	dx
	push	cx
	push	di
	push	si
	mov	ax, word ptr es:[RFNODE_DEFAULT]
	mov	dx, word ptr es:[RFNODE_DEFAULT+2]
	mov	bx, word ptr es:[RFNODE_FIELD]
	call	si
	pop	si
	pop	di
	pop	cx
	and	cx, ax
	and	di, dx
	pop	dx
	pop	ax
	or	ax, cx
	or	dx, di
	pop	cx
	jmp	@@1
@@4:	ret
; RECORD_TYPE_INFO: the width (AX), type code BL (21h..23h) and debug type index BP of the record ES,
; from its data block.
RECORD_TYPE_INFO:	call	SYMBOL_DATA
	mov	ax, word ptr es:[REC_WIDTH]
	mov	bl, byte ptr es:[REC_TYPE]
	mov	bp, word ptr es:[REC_DEBUG_TYPE]
	ret
; CHECK_TYPEDEF_NAME: a TYPEDEF's name ES must be new (CHECK_RESERVED_WORD) or a TYPEDEF; else
; ERROR_SYMBOL_KIND.
CHECK_TYPEDEF_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_TYPEDEF
	jne	@@2
	ret
@@1:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
; DEFINE_TYPEDEF: make the symbol ES a TYPEDEF for the type code BL, type symbol AX and debug type
; CX, when this definition is new. A block already defined is kept as it is, without a check.
DEFINE_TYPEDEF:	push	ax
	push	bx
	push	cx
	mov	dx, es
	push	dx
	mov	al, KIND_TYPEDEF
	call	DEFINE_DATA_BLOCK
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	jne	@@1
	mov	byte ptr es:[TYPED_KIND], bl
	mov	word ptr es:[TYPED_SYMBOL], ax
	mov	word ptr es:[TYPED_DEBUG_TYPE], cx
@@1:	ret
; TYPEDEF_FIELDS: what the TYPEDEF ES stands for: BL its type code, CX its type symbol (0 for none),
; BP its debug type.
TYPEDEF_FIELDS:	call	SYMBOL_DATA
	mov	bl, byte ptr es:[TYPED_KIND]
	mov	cx, word ptr es:[TYPED_SYMBOL]
	mov	bp, word ptr es:[TYPED_DEBUG_TYPE]
	ret
; CHECK_ENUM_NAME: an ENUM's name ES must be new (CHECK_RESERVED_WORD) or an ENUM; else
; ERROR_SYMBOL_KIND.
CHECK_ENUM_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_ENUM
	jne	@@2
	ret
@@1:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
; DEFINE_ENUM_SYMBOL: make the symbol ES an ENUM: ES = its data block, its width 0 when this
; definition is new.
DEFINE_ENUM_SYMBOL:	mov	al, KIND_ENUM
	call	DEFINE_DATA_BLOCK
	jne	@@1
	mov	word ptr es:[ENUMD_WIDTH], 0
@@1:	ret
; SET_ENUM_WIDTH: the width AX bits of the ENUM data block ES, its type code (21h byte, 22h word, 23h
; doubleword) and the debug type of that.
SET_ENUM_WIDTH:	mov	bl, 21h
	cmp	ax, 8
	jbe	@@1
	mov	bl, 22h
	cmp	ax, 10h
	jbe	@@1
	mov	bl, 23h
@@1:	mov	word ptr es:[ENUMD_WIDTH], ax
	mov	byte ptr es:[ENUMD_TYPE], bl
	call	DEBUG_TYPE
	mov	word ptr es:[ENUMD_DEBUG_TYPE], bx
	ret
; ENUM_TYPE_INFO: the ENUM ES's width (AX), type code (BL) and debug type (BP).
ENUM_TYPE_INFO:	call	SYMBOL_DATA
	mov	ax, word ptr es:[ENUMD_WIDTH]
	mov	bl, byte ptr es:[ENUMD_TYPE]
	mov	bp, word ptr es:[ENUMD_DEBUG_TYPE]
	ret
; CHECK_TABLE_NAME: a TABLE's name ES must be new (CHECK_RESERVED_WORD) or a TABLE; else
; ERROR_SYMBOL_KIND.
CHECK_TABLE_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_TABLE
	jne	@@2
	ret
@@1:	mov	bh, 9
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
; DEFINE_TABLE_SYMBOL: make the symbol ES a TABLE: ES = its data block; when this definition is new,
; with no members, size 0 and a debug type of its own.
DEFINE_TABLE_SYMBOL:	mov	al, KIND_TABLE
	call	DEFINE_DATA_BLOCK
	jne	DEFINE_TABLE_SYMBOL_RET
	xor	ax, ax
	mov	word ptr es:[TABD_MEMBERS], ax
	mov	word ptr es:[TABD_SIZE], ax
	mov	word ptr es:[TABD_SIZE+2], ax
; SET_DATA_DEBUG_TYPE: a new debug type index (NEW_TYPE_INDEXES) for the structure or TABLE data
; block ES.
SET_DATA_DEBUG_TYPE:	call	far ptr NEW_TYPE_INDEXES
	mov	word ptr es:[TABD_DEBUG_TYPE], bx
DEFINE_TABLE_SYMBOL_RET:	ret
; FINISH_TABLE: with debug information (OPTF_SYMBOLS), except in the listing and replay passes, the
; object items of the TABLE DX, data block ES: one for each member that is not static
; (NEW_OBJ_STRUC_MEMBER) and one for the table (NEW_OBJ_STRUC_TYPE).
FINISH_TABLE:	push	dx
	mov	cx, word ptr es:[TABD_MEMBERS]
	push	es
@@1:	jcxz	@@3
	mov	es, cx
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	je	@@2
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@2
	cmp	byte ptr es:[TNODE_STATIC], 0
	jne	@@2
	push	si
	mov	si, word ptr es:[TNODE_OFFSET]
	mov	di, word ptr es:[TNODE_OFFSET+2]
	push	di
	push	es
	mov	es, word ptr es:[TNODE_MEMBER]
	call	SYMBOL_NAME
	call	far ptr ADDRESS_HANDLE
	pop	es
	pop	di
	push	es
	mov	bp, word ptr es:[TNODE_DEBUG_TYPE]
	call	far ptr NEW_OBJ_STRUC_MEMBER
	pop	es
	pop	si
@@2:	mov	cx, word ptr es:[TNODE_NEXT]
	jmp	@@1
@@3:	pop	es
	pop	dx
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@5
@@4:	ret
@@5:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@4
	push	si
	push	dx
	push	es
	mov	es, dx
	call	SYMBOL_NAME
	call	far ptr ADDRESS_HANDLE
	pop	es
	mov	si, word ptr es:[TABD_SIZE]
	mov	di, word ptr es:[TABD_SIZE+2]
	mov	bp, word ptr es:[TABD_DEBUG_TYPE]
	push	bp
	call	far ptr NEW_OBJ_STRUC_TYPE
	pop	bx
	pop	ax
	mov	es, ax
	call	NOTE_STRUC_DEBUG_NAME
	pop	si
	ret
; FOR_EACH_TABLE_MEMBER: call the near routine SI for each member of the TABLE ES: AX the member, BL
; its type code, BH not 0 for a static one, DX its type symbol, DI:CX its size; NEW_MEMBER_OFFSET
; its offset, TABLE_VALUE_OPERAND an operand with its value (0 for none) and RESPONSE_STACK_END its
; debug type. Returns DX:AX the table's size.
FOR_EACH_TABLE_MEMBER:	call	SYMBOL_DATA
	push	word ptr es:[TABD_SIZE+2]
	push	word ptr es:[TABD_SIZE]
	mov	cx, word ptr es:[TABD_MEMBERS]
@@1:	jcxz	@@2
	mov	es, cx
	push	word ptr es:[TNODE_NEXT]
	mov	ax, word ptr es:[TNODE_DEBUG_TYPE]
	mov	word ptr ds:[RESPONSE_STACK_END], ax
	push	es
	mov	di, TNODE_VALUE
	call	LOAD_VALUE
	mov	word ptr ds:[TABLE_VALUE_OPERAND], ax
	pop	es
	mov	ax, word ptr es:[TNODE_OFFSET]
	mov	word ptr ds:[NEW_MEMBER_OFFSET], ax
	mov	ax, word ptr es:[TNODE_OFFSET+2]
	mov	word ptr ds:[NEW_MEMBER_OFFSET_HIGH], ax
	mov	ax, word ptr es:[TNODE_MEMBER]
	mov	bl, byte ptr es:[TNODE_KIND]
	mov	bh, byte ptr es:[TNODE_STATIC]
	mov	dx, word ptr es:[TNODE_TYPE_SYMBOL]
	mov	cx, word ptr es:[TNODE_SIZE]
	mov	di, word ptr es:[TNODE_SIZE+2]
	push	si
	call	si
	pop	si
	pop	cx
	jmp	@@1
@@2:	pop	ax
	pop	dx
	ret
; TABLE_SIZE: DX:AX = the size of the TABLE ES in bytes.
TABLE_SIZE:	call	SYMBOL_DATA
	mov	ax, word ptr es:[TABD_SIZE]
	mov	dx, word ptr es:[TABD_SIZE+2]
	ret
; ADD_TABLE_MEMBER: add the member AX to the end of the TABLE data block ES: type code BL (20h
; added), BH not 0 for a static one, type symbol DX, size DI:CX, at NEW_MEMBER_OFFSET, its value the
; operand TABLE_VALUE_OPERAND; the table grows to hold it unless it is static. A member that is
; there already must be the same ("Symbol already defined elsewhere") and gets the new value, but in
; the replay pass (PASSF_REPLAY) only when no later line has given it one.
ADD_TABLE_MEMBER:	or	bl, TC_TYPED
	push	es
	push	dx
	push	di
	push	cx
	mov	dx, ax
	mov	di, TABD_MEMBERS
@@1:	mov	cx, word ptr es:[di]
	jcxz	@@2
	mov	es, cx
	cmp	word ptr es:[TNODE_MEMBER], dx
	je	@@4
	mov	di, TNODE_NEXT
	jmp	@@1
@@2:	call	SYMBOL_POOL_ALLOC
	mov	word ptr es:[di], ax
	pop	cx
	pop	di
	mov	es, ax
	pop	word ptr es:[TNODE_TYPE_SYMBOL]
	mov	word ptr es:[TNODE_NEXT], 0
	mov	word ptr es:[TNODE_MEMBER], dx
	mov	byte ptr es:[TNODE_KIND], bl
	mov	byte ptr es:[TNODE_STATIC], bh
	mov	word ptr es:[TNODE_SIZE], cx
	mov	word ptr es:[TNODE_SIZE+2], di
	mov	ax, word ptr ds:[RESPONSE_STACK_END]
	mov	word ptr es:[TNODE_DEBUG_TYPE], ax
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	word ptr es:[TNODE_LINE], ax
	mov	ax, word ptr ds:[LINE_SOURCE]
	mov	word ptr es:[TNODE_SOURCE], ax
	mov	ax, word ptr ds:[NEW_MEMBER_OFFSET]
	mov	dx, word ptr ds:[NEW_MEMBER_OFFSET_HIGH]
	mov	word ptr es:[TNODE_OFFSET], ax
	mov	word ptr es:[TNODE_OFFSET+2], dx
	add	ax, cx
	adc	dx, di
	and	bh, bh
	pop	ds
	jne	@@3
	sub	ax, word ptr ds:[TABD_SIZE]
	sbb	dx, word ptr ds:[TABD_SIZE+2]
	jb	@@3
	add	word ptr ds:[TABD_SIZE], ax
	adc	word ptr ds:[TABD_SIZE+2], dx
@@3:	push	ss
	pop	ds
	mov	ax, word ptr ds:[TABLE_VALUE_OPERAND]
	mov	di, TNODE_VALUE
	jmp	STORE_VALUE
@@4:	mov	di, dx
	pop	cx
	pop	ax
	pop	dx
	cmp	bl, byte ptr es:[TNODE_KIND]
	jne	@@8
	cmp	bh, byte ptr es:[TNODE_STATIC]
	jne	@@8
	cmp	dx, word ptr es:[TNODE_TYPE_SYMBOL]
	jne	@@8
	cmp	cx, word ptr es:[TNODE_SIZE]
	jne	@@8
	cmp	ax, word ptr es:[TNODE_SIZE+2]
	jne	@@8
	and	bh, bh
	jne	@@5
	mov	ax, word ptr ds:[NEW_MEMBER_OFFSET]
	cmp	ax, word ptr es:[TNODE_OFFSET]
	jne	@@8
	mov	ax, word ptr ds:[NEW_MEMBER_OFFSET_HIGH]
	cmp	ax, word ptr es:[TNODE_OFFSET+2]
	jne	@@8
@@5:	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	je	@@6
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	dx, word ptr ds:[LINE_SOURCE]
	mov	cx, word ptr es:[TNODE_LINE]
	mov	di, word ptr es:[TNODE_SOURCE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	jb	@@7
@@6:	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	word ptr es:[TNODE_LINE], ax
	mov	ax, word ptr ds:[LINE_SOURCE]
	mov	word ptr es:[TNODE_SOURCE], ax
	mov	di, TNODE_VALUE
	mov	ax, word ptr ds:[TABLE_VALUE_OPERAND]
	call	STORE_VALUE_INDIRECT
@@7:	pop	es
	ret
@@8:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	call	ERROR_REPORT
	jmp	@@7
; TABLE_MEMBER_OFFSET: DX:AX = the offset of the member AX in the TABLE data block ES, carry clear;
; when it has no such member or a static one, the table's size (the place of a new member), carry
; set. ES kept.
TABLE_MEMBER_OFFSET:	push	es
	mov	di, ax
	call	FIND_TABLE_MEMBER
	jb	@@1
	cmp	byte ptr es:[TNODE_STATIC], 0
	jne	@@1
	mov	ax, word ptr es:[TNODE_OFFSET]
	mov	dx, word ptr es:[TNODE_OFFSET+2]
	pop	es
	ret
@@1:	pop	es
	mov	ax, word ptr es:[TABD_SIZE]
	mov	dx, word ptr es:[TABD_SIZE+2]
	stc
	ret
; TABLE_MEMBER_STATIC: BH = the static mark (TNODE_STATIC) of the member AX of the TABLE ES; FFh when
; it is not a member (reported).
TABLE_MEMBER_STATIC:	call	NEED_TABLE_MEMBER
	mov	bh, 0FFh
	jb	@@1
	mov	bh, byte ptr es:[TNODE_STATIC]
@@1:	ret
; NEED_TABLE_MEMBER: ES = the list entry (TNODE_*) of the member AX of the TABLE ES; error
; E_NOT_A_MEMBER and carry when it has none.
NEED_TABLE_MEMBER:	push	ax
	call	SYMBOL_DATA
	pop	di
	call	FIND_TABLE_MEMBER
	jae	@@1
	mov	cx, E_NOT_A_MEMBER+ERRF_SYMBOL
	call	ERROR_REPORT
	stc
@@1:	ret
; FIND_TABLE_MEMBER: ES = the list entry of the member DI in the TABLE data block ES; carry when
; there is none.
FIND_TABLE_MEMBER:	mov	cx, word ptr es:[TABD_MEMBERS]
@@1:	jcxz	@@2
	mov	es, cx
	cmp	word ptr es:[TNODE_MEMBER], di
	je	@@3
	mov	cx, word ptr es:[TNODE_NEXT]
	jmp	@@1
@@2:	stc
@@3:	ret
; CHECK_STRUC_NAME: a STRUC's name must be new (CHECK_RESERVED_WORD) or a structure (kind 3); else
; ERROR_SYMBOL_KIND.
CHECK_STRUC_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_STRUCTURE
	jne	@@2
	ret
@@1:	mov	bh, 9
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
; STRUC_TYPE_ITEM: make the symbol ES a structure: ES = its data block, AX its data entry
; (STRUCD_ITEM). A new definition gets no members, a new data entry (NEW_DATA_ENTRY) and a debug
; type. One made before has its members marked not in use (SMNODE_ACTIVE 0), and in a pass with
; PASSF_MOVED or PASSF_SECOND its data entry emptied (FAR_FREE_OBJ_CHILDREN).
STRUC_TYPE_ITEM:	mov	al, KIND_STRUCTURE
	call	DEFINE_DATA_BLOCK
	jne	@@1
	xor	ax, ax
	mov	word ptr es:[STRUCD_MEMBERS], ax
	mov	word ptr es:[STRUCD_ITEM], ax
	push	es
	xor	ax, ax
	call	far ptr NEW_DATA_ENTRY
	pop	es
	mov	word ptr es:[STRUCD_ITEM], ax
	push	ax
	call	SET_DATA_DEBUG_TYPE
	pop	ax
	ret
@@1:	mov	cx, word ptr es:[STRUCD_MEMBERS]
	push	es
@@2:	jcxz	@@3
	mov	es, cx
	mov	byte ptr es:[SMNODE_ACTIVE], 0
	mov	cx, word ptr es:[SMNODE_NEXT]
	jmp	@@2
@@3:	pop	es
	mov	ax, word ptr es:[STRUCD_ITEM]
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	je	@@4
	push	es
	push	ax
	call	far ptr FAR_FREE_OBJ_CHILDREN
	pop	ax
	pop	es
@@4:	ret
; NEW_STRUC_DEBUG_ITEM: with debug information (OPTF_SYMBOLS), except in the listing pass, the object
; item of the structure or union ES (STRUC_IS_UNION), its size STRUC_SIZE_SO_FAR.
NEW_STRUC_DEBUG_ITEM:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@3
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	je	@@3
	push	si
	push	es
	call	SYMBOL_DATA
	mov	bx, word ptr es:[STRUCD_DEBUG_TYPE]
	pop	es
	push	bx
	push	es
	call	SYMBOL_NAME
	call	far ptr ADDRESS_HANDLE
	mov	bp, bx
	mov	si, word ptr ds:[STRUC_SIZE_SO_FAR]
	mov	di, word ptr ds:[STRUC_SIZE_SO_FAR+2]
	cmp	byte ptr ds:[STRUC_IS_UNION], 0
	je	@@1
	call	far ptr NEW_OBJ_UNION_TYPE
	jmp	short @@2
@@1:	call	far ptr NEW_OBJ_STRUC_TYPE
@@2:	pop	es
	pop	bx
	call	NOTE_STRUC_DEBUG_NAME
	pop	si
@@3:	ret
; STRUC_DATA_ITEM: ES = the data block of the structure ES (SYMBOL_DATA), AX its data entry
; (STRUCD_ITEM, made by STRUC_TYPE_ITEM), the item that carries its size (STRUCTURE_SIZE).
STRUC_DATA_ITEM:	call	SYMBOL_DATA
	mov	ax, word ptr es:[STRUCD_ITEM]
	ret
; ADD_NESTED_STRUC_MEMBERS: add the members in use of the structure AX to the structure ES, each at
; its own offset after the location counter (ADD_STRUC_MEMBER_AT).
ADD_NESTED_STRUC_MEMBERS:	push	es
	mov	es, ax
	call	SYMBOL_DATA
	mov	cx, word ptr es:[STRUCD_MEMBERS]
@@1:	jcxz	@@2
	mov	es, cx
	mov	cx, word ptr es:[SMNODE_NEXT]
	cmp	byte ptr es:[SMNODE_ACTIVE], 0
	je	@@1
	mov	ax, word ptr es:[SMNODE_OFFSET]
	add	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr ds:[NEW_MEMBER_OFFSET], ax
	mov	ax, word ptr es:[SMNODE_OFFSET+2]
	adc	ax, word ptr ds:[LOCATION_COUNTER_HIGH]
	mov	word ptr ds:[NEW_MEMBER_OFFSET_HIGH], ax
	mov	bl, byte ptr es:[SMNODE_KIND]
	mov	dx, word ptr es:[SMNODE_TYPE_SYMBOL]
	mov	ax, word ptr es:[SMNODE_MEMBER]
	mov	di, word ptr es:[SMNODE_DATA_LIST]
	pop	es
	push	es
	push	cx
	call	ADD_STRUC_MEMBER_AT
	pop	cx
	jmp	@@1
@@2:	pop	es
	ret
; REPLACE_MEMBER_DATA_LIST: in the structure ES the first member in use whose data list is AX gets
; CURRENT_DATA_LIST in its place.
REPLACE_MEMBER_DATA_LIST:	push	ax
	call	SYMBOL_DATA
	pop	di
	mov	cx, word ptr es:[STRUCD_MEMBERS]
@@1:	jcxz	@@2
	mov	es, cx
	mov	cx, word ptr es:[SMNODE_NEXT]
	cmp	byte ptr es:[SMNODE_ACTIVE], 0
	je	@@1
	cmp	word ptr es:[SMNODE_DATA_LIST], di
	jne	@@1
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	mov	word ptr es:[SMNODE_DATA_LIST], ax
@@2:	ret
; ADD_STRUC_MEMBER: ADD_STRUC_MEMBER_AT with the member at the location counter, 20h added to its
; type code BL, and no data list yet.
ADD_STRUC_MEMBER:	mov	di, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr ds:[NEW_MEMBER_OFFSET], di
	mov	di, word ptr ds:[LOCATION_COUNTER_HIGH]
	mov	word ptr ds:[NEW_MEMBER_OFFSET_HIGH], di
	or	bl, TC_TYPED
	xor	di, di
; ADD_STRUC_MEMBER_AT: add the member AX to the end of the member list of the structure ES: type code
; BL, type symbol DX, data list DI, offset NEW_MEMBER_OFFSET. ES = its list entry. A member that is
; there already is marked in use again (SMNODE_ACTIVE) and must have the same offset and type, else
; "Symbol already defined elsewhere".
ADD_STRUC_MEMBER_AT:	push	di
	push	ax
	push	bx
	push	dx
	call	SYMBOL_DATA
	pop	dx
	pop	bx
	pop	ax
	push	dx
	mov	dx, ax
	mov	di, STRUCD_MEMBERS
@@1:	mov	cx, word ptr es:[di]
	jcxz	@@2
	mov	es, cx
	cmp	word ptr es:[SMNODE_MEMBER], dx
	je	@@3
	mov	di, SMNODE_NEXT
	jmp	@@1
@@2:	call	ALLOC_SYMBOL_DATA
	mov	word ptr es:[di], ax
	mov	es, ax
	xor	ax, ax
	mov	word ptr es:[SMNODE_NEXT], ax
	mov	word ptr es:[SMNODE_MEMBER], dx
	mov	byte ptr es:[SMNODE_KIND], bl
	mov	byte ptr es:[SMNODE_ACTIVE], 0FFh
	pop	word ptr es:[SMNODE_TYPE_SYMBOL]
	pop	word ptr es:[SMNODE_DATA_LIST]
	mov	ax, word ptr ds:[NEW_MEMBER_OFFSET]
	mov	word ptr es:[SMNODE_OFFSET], ax
	mov	ax, word ptr ds:[NEW_MEMBER_OFFSET_HIGH]
	mov	word ptr es:[SMNODE_OFFSET+2], ax
	ret
@@3:	mov	di, dx
	pop	dx
	pop	ax
	mov	byte ptr es:[SMNODE_ACTIVE], 0FFh
	mov	ax, word ptr ds:[NEW_MEMBER_OFFSET]
	cmp	ax, word ptr es:[SMNODE_OFFSET]
	jne	@@4
	mov	ax, word ptr ds:[NEW_MEMBER_OFFSET_HIGH]
	cmp	ax, word ptr es:[SMNODE_OFFSET+2]
	jne	@@4
	cmp	bl, byte ptr es:[SMNODE_KIND]
	jne	@@4
	cmp	dx, word ptr es:[SMNODE_TYPE_SYMBOL]
	jne	@@4
	ret
@@4:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
; SET_MEMBER_DATA_LIST: the list entry ES's data list (SMNODE_DATA_LIST) := CURRENT_DATA_LIST;
; nothing in the listing pass.
SET_MEMBER_DATA_LIST:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@1
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	mov	word ptr es:[SMNODE_DATA_LIST], ax
@@1:	ret
; MEMBER_DATA_LIST: AX = the data list of the member AX of the structure ES; 0 when it is not a
; member (reported).
MEMBER_DATA_LIST:	call	NEED_STRUC_MEMBER
	jb	@@1
	mov	ax, word ptr es:[SMNODE_DATA_LIST]
	ret
@@1:	xor	ax, ax
	ret
; FIND_MEMBER_NODE, FIND_MEMBER_NODE_DI: ES = the list entry (SMNODE_*) in use of the member AX (or
; DI) in the structure data block ES; carry when there is none.
FIND_MEMBER_NODE:	mov	di, ax
FIND_MEMBER_NODE_DI:	mov	cx, word ptr es:[STRUCD_MEMBERS]
@@1:	jcxz	@@2
	mov	es, cx
	mov	cx, word ptr es:[SMNODE_NEXT]
	cmp	byte ptr es:[SMNODE_ACTIVE], 0
	je	@@1
	cmp	word ptr es:[SMNODE_MEMBER], di
	jne	@@1
	ret
@@2:	stc
	ret
; NEED_STRUC_MEMBER: FIND_MEMBER_NODE for the member AX of the structure symbol ES; error
; E_NOT_A_MEMBER and carry when it has none.
NEED_STRUC_MEMBER:	push	ax
	call	SYMBOL_DATA
	pop	di
	call	FIND_MEMBER_NODE_DI
	jae	@@1
	mov	cx, E_NOT_A_MEMBER+ERRF_SYMBOL
	call	ERROR_REPORT
	stc
@@1:	ret
; ADD_RECORD_FIELD: add the field AX, BL bits wide, default DI:CX, to the end of the field list
; (REC_FIELDS) of the record data block ES. A field that is there already must have the same default,
; else "Symbol already defined elsewhere".
ADD_RECORD_FIELD:	push	cx
	push	di
	mov	dx, ax
	mov	di, REC_FIELDS
@@1:	mov	cx, word ptr es:[di]
	jcxz	@@2
	mov	es, cx
	cmp	word ptr es:[RFNODE_FIELD], dx
	je	@@3
	mov	di, RFNODE_NEXT
	jmp	@@1
@@2:	call	ALLOC_SYMBOL_DATA
	mov	word ptr es:[di], ax
	mov	es, ax
	xor	ax, ax
	mov	word ptr es:[RFNODE_NEXT], ax
	mov	word ptr es:[RFNODE_FIELD], dx
	mov	byte ptr es:[RFNODE_WIDTH], bl
	pop	word ptr es:[RFNODE_DEFAULT+2]
	pop	word ptr es:[RFNODE_DEFAULT]
	ret
@@3:	pop	di
	pop	cx
	cmp	cx, word ptr es:[RFNODE_DEFAULT]
	jne	@@4
	cmp	di, word ptr es:[RFNODE_DEFAULT+2]
	jne	@@4
	ret
@@4:	mov	di, dx
	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
; CHECK_PLACE_LABEL_NAME: the symbol ES as the name of a label kept per source place
; (KIND_PLACE_LABEL, MLABEL_*; NAMED_COLON makes a "name:" label one inside a procedure when a
; language was given): undefined goes to CHECK_RESERVED_WORD (BH 1), a place label is fine (zero
; flag set), any other kind goes to ERROR_SYMBOL_KIND. BL is its kind (inferred).
CHECK_PLACE_LABEL_NAME	label	near
	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_MASK
	je	@@5
	cmp	bl, KIND_PLACE_LABEL
	jne	@@6
	ret
@@5:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@6:	jmp	ERROR_SYMBOL_KIND
; DEFINE_PLACE_LABEL: the label ES kept per source place (KIND_PLACE_LABEL) defined here, in an
; instance block (INST_*) for this scope, linked in source order from MLABEL_FIRST; MLABEL_CURRENT is
; the last one used. A new label gets its first instance; else DEFINE_PLACE_LABEL_AGAIN.
DEFINE_PLACE_LABEL	label	near
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	DEFINE_PLACE_LABEL_AGAIN
	or	byte ptr es:[SYM_KIND], KIND_PLACE_LABEL
	call	SYMBOL_POOL_ALLOC
	mov	word ptr es:[MLABEL_FIRST], ax
; SET_PLACE_INSTANCE: fill the instance block AX and make it the label ES's MLABEL_CURRENT: the
; scope's start, the segment, the location, and CS's assumed segment and frame ("CS unreachable from
; current segment" when there is none). ES = the block.
SET_PLACE_INSTANCE:	mov	word ptr es:[MLABEL_CURRENT], ax
	mov	es, ax
	mov	word ptr es:[INST_NEXT], 0
	mov	ax, word ptr ds:[SCOPE_START_LINE]
	mov	word ptr es:[INST_LINE], ax
	mov	ax, word ptr ds:[SCOPE_START_SOURCE]
	mov	word ptr es:[INST_SOURCE], ax
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	mov	word ptr es:[INST_SEGMENT], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr es:[INST_OFFSET], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr es:[INST_OFFSET_HIGH], ax
	push	es
	call	CS_ASSUMED_SEGMENT
	pop	es
	je	@@1
	push	bx
	mov	cx, E_CS_UNREACHABLE
	call	ERROR_REPORT
	pop	bx
@@1:	mov	word ptr es:[INST_CS_SEGMENT], ax
	mov	word ptr es:[INST_CS_FRAME], bx
	ret
; DEFINE_PLACE_LABEL_AGAIN: DEFINE_PLACE_LABEL for a label that has instances. First pass: a second
; one in the same scope is "Symbol already defined elsewhere", else a new one is linked at the end.
; Listing and replay passes: nothing. Other passes: this scope's instance is looked for by
; COMPARE_SOURCE_POSITIONS and gets the new location, or a new one is put in where it belongs.
DEFINE_PLACE_LABEL_AGAIN:	mov	cx, word ptr es:[MLABEL_CURRENT]
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_MOVED+PASSF_SECOND
	jne	@@3
	push	es
	mov	es, cx
	mov	ax, word ptr ds:[SCOPE_START_LINE]
	cmp	ax, word ptr es:[INST_LINE]
	jne	@@1
	mov	ax, word ptr ds:[SCOPE_START_SOURCE]
	cmp	ax, word ptr es:[INST_SOURCE]
	je	@@2
@@1:	call	SYMBOL_POOL_ALLOC
	mov	word ptr es:[INST_NEXT], ax
	pop	es
	jmp	SET_PLACE_INSTANCE
@@2:	pop	es
	mov	di, es
	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
@@3:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@6
	push	es
	mov	es, cx
	mov	ax, word ptr ds:[SCOPE_START_LINE]
	mov	dx, word ptr ds:[SCOPE_START_SOURCE]
	mov	cx, word ptr es:[INST_LINE]
	mov	di, word ptr es:[INST_SOURCE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	jb	@@8
@@4:	je	@@7
	mov	cx, word ptr es:[INST_NEXT]
	jcxz	@@1
	mov	bx, es
	mov	es, cx
@@5:	mov	ax, word ptr ds:[SCOPE_START_LINE]
	mov	dx, word ptr ds:[SCOPE_START_SOURCE]
	mov	cx, word ptr es:[INST_LINE]
	mov	di, word ptr es:[INST_SOURCE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	jae	@@4
	mov	dx, es
	call	SYMBOL_POOL_ALLOC
	pop	es
	push	ax
	push	bx
	push	dx
	call	SET_PLACE_INSTANCE
	pop	word ptr es:[INST_NEXT]
	pop	ax
	mov	es, ax
	pop	word ptr es:[INST_NEXT]
@@6:	ret
@@7:	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr es:[INST_OFFSET], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr es:[INST_OFFSET_HIGH], ax
	mov	ax, es
	pop	es
	mov	word ptr es:[MLABEL_CURRENT], ax
	ret
@@8:	pop	es
	mov	ax, word ptr es:[MLABEL_FIRST]
	push	es
	mov	es, ax
	mov	ax, word ptr ds:[SCOPE_START_LINE]
	mov	dx, word ptr ds:[SCOPE_START_SOURCE]
	mov	cx, word ptr es:[INST_LINE]
	mov	di, word ptr es:[INST_SOURCE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	jae	@@5
	mov	dx, es
	call	SYMBOL_POOL_ALLOC
	push	ax
	push	dx
	call	SET_PLACE_INSTANCE
	pop	word ptr es:[INST_NEXT]
	pop	ax
	pop	es
	mov	word ptr es:[MLABEL_FIRST], ax
	ret
; LABEL_DEFINED_HERE: the location of the kind 0Fh label ES in the current scope. In the first
; pass (PASS_FLAGS bits 0-3 clear) zero flag clear when its current instance (MLABEL_CURRENT) was
; not made for the current scope (SCOPE_START_SOURCE, SCOPE_START_LINE). In later passes the
; instance in force at the current source line is looked up (COMPARE_SOURCE_POSITIONS along the
; chain from MLABEL_CURRENT, or from MLABEL_FIRST when the line is not after MLABEL_CURRENT's
; place: the last instance made before the line) and made MLABEL_CURRENT; when the line comes
; before the first instance, the last instance is used and MLABEL_CURRENT is left as it is. With
; zero flag set: SI its segment, DI the segment's group (when it has one; else the segment), DX:AX
; its offset, BL 1 (2 for a USE32 segment), CX and BP its CS assumption and frame.
LABEL_DEFINED_HERE:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_MOVED+PASSF_SECOND
	jne	@@2
	mov	ax, word ptr es:[MLABEL_CURRENT]
	push	es
	mov	es, ax
	mov	ax, word ptr es:[INST_LINE]
	cmp	ax, word ptr ds:[SCOPE_START_LINE]
	jne	@@1
	mov	ax, word ptr es:[INST_SOURCE]
	cmp	ax, word ptr ds:[SCOPE_START_SOURCE]
	je	@@5
@@1:	pop	es
	ret
@@2:	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	dx, word ptr ds:[LINE_SOURCE]
	mov	cx, word ptr es:[MLABEL_CURRENT]
	push	es
	mov	es, cx
	mov	di, word ptr es:[INST_SOURCE]
	mov	cx, word ptr es:[INST_LINE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	jb	@@8
	je	@@8
@@3:	mov	cx, word ptr es:[INST_NEXT]
	mov	bx, es
	jcxz	@@4
	mov	es, cx
	mov	di, word ptr es:[INST_SOURCE]
	mov	cx, word ptr es:[INST_LINE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	je	@@4
	jae	@@3
@@4:	pop	es
	mov	word ptr es:[MLABEL_CURRENT], bx
	push	es
	mov	es, bx
@@5:	mov	si, word ptr es:[INST_SEGMENT]
	mov	di, si
	mov	ax, word ptr es:[INST_OFFSET]
	mov	dx, word ptr es:[INST_OFFSET_HIGH]
	push	es
	mov	es, di
	test	byte ptr es:[SEG_ATTR], SEGF_USE32
	mov	bl, 1
	je	@@6
	inc	bl
@@6:	mov	es, di
	cmp	word ptr es:[SEG_GROUP], 0
	je	@@7
	and	di, di
	je	@@7
	xor	di, di
	mov	di, word ptr es:[SEG_GROUP]
@@7:	pop	es
	pop	cx
	mov	cx, word ptr es:[INST_CS_SEGMENT]
	mov	bp, word ptr es:[INST_CS_FRAME]
	ret
@@8:	pop	es
	mov	cx, word ptr es:[MLABEL_FIRST]
	push	es
	mov	es, cx
	mov	di, word ptr es:[INST_SOURCE]
	mov	cx, word ptr es:[INST_LINE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	jb	@@9
	jmp	@@3
@@9:	mov	cx, word ptr es:[INST_NEXT]
	jcxz	@@5
	mov	es, cx
	jmp	@@9
; CHECK_LABEL_NAME: a label's name ES must be new (CHECK_RESERVED_WORD, BH 1) or already a label
; of the kind BL (20h added; BH then 0), for kind 2Ah also of the same type AX (LABEL_TYPE; BH
; then 2Ah); zero flag set when it may be defined, else ERROR_SYMBOL_KIND (zero flag clear).
CHECK_LABEL_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@2
	mov	cx, word ptr es:[LABEL_TYPE]
	or	bl, 20h
	cmp	bl, bh
	jne	@@3
	cmp	bl, 2Ah
	jne	@@1
	cmp	ax, cx
	jne	@@3
	ret
@@1:	xor	bh, bh
	ret
@@2:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@3:	jmp	ERROR_SYMBOL_KIND
; DEFINE_COMM_SYMBOL, DEFINE_EXTRN_LABEL: make the symbol ES a communal variable (count DI:CX,
; LABEL_LENGTH) or an EXTRN item's external label, of the kind BL (20h added) and type AX
; (LABEL_TYPE). A new one gets its kind and its object item (NEW_OBJ_COMM or NEW_OBJ_EXTERN, with
; its debug type from DEBUG_TYPE) as its offset, at the current segment or, outside any segment,
; the symbol itself (SET_SYMBOL_LOCATION). One already defined must be at that same segment, else
; ERROR_EXTRN_ALREADY_DEFINED.
DEFINE_COMM_SYMBOL:	mov	word ptr es:[LABEL_LENGTH], cx
	mov	word ptr es:[LABEL_LENGTH_HIGH], di
	mov	word ptr es:[LABEL_TYPE], ax
	or	bl, 20h
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@3
	or	byte ptr es:[SYM_KIND], bl
	push	bx
	push	dx
	push	si
	mov	ax, word ptr es:[LABEL_TYPE]
	call	DEBUG_TYPE
	pop	di
	pop	ax
	pop	cx
	push	es
	mov	si, ax
	call	SYMBOL_NAME_HANDLE
	push	bx
	mov	bx, word ptr es:[LABEL_LENGTH]
	mov	dx, word ptr es:[LABEL_LENGTH_HIGH]
	pop	bp
	call	far ptr NEW_OBJ_COMM
	pop	es
	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	and	cx, cx
	jne	@@1
	mov	cx, es
@@1:	xor	dx, dx
	push	word ptr es:[LABEL_LENGTH]
	push	word ptr es:[LABEL_LENGTH_HIGH]
	call	SET_SYMBOL_LOCATION
	pop	word ptr es:[LABEL_LENGTH_HIGH]
	pop	word ptr es:[LABEL_LENGTH]
@@2:	ret
@@3:	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	and	cx, cx
	jne	@@4
	mov	cx, es
@@4:	cmp	cx, word ptr es:[LABEL_SEGMENT]
	je	@@2
	jmp	short ERROR_EXTRN_ALREADY_DEFINED
DEFINE_EXTRN_LABEL:	mov	di, word ptr ds:[CURRENT_SEGMENT]
	mov	cx, di
	mov	word ptr es:[LABEL_TYPE], ax
	or	bl, 20h
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@2
	or	byte ptr es:[SYM_KIND], bl
	push	cx
	call	DEBUG_TYPE
	call	SYMBOL_NAME_HANDLE
	push	es
	push	si
	mov	bp, bx
	call	far ptr NEW_OBJ_EXTERN
	pop	si
	pop	es
	pop	cx
	and	cx, cx
	jne	@@1
	mov	cx, es
@@1:	xor	dx, dx
	jmp	short SET_SYMBOL_LOCATION
@@2:	and	cx, cx
	jne	@@3
	mov	cx, es
@@3:	cmp	cx, word ptr es:[LABEL_SEGMENT]
	jne	ERROR_EXTRN_ALREADY_DEFINED
	ret
; ERROR_EXTRN_ALREADY_DEFINED: DEFINE_EXTRN_LABEL's and DEFINE_COMM_SYMBOL's "Symbol already
; defined elsewhere" (error E_SYMBOL_ALREADY_DEFINED, with flags 9000h) for the symbol ES, when it
; was declared in another segment.
ERROR_EXTRN_ALREADY_DEFINED	label	near
	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_WARNING+ERRF_SYMBOL
	mov	di, es
	jmp	ERROR_REPORT
; DEFINE_HERE: give the symbol ES of the kind BL (20h added; set when it is new) and type AX
; (LABEL_TYPE) the current location (CURRENT_SEGMENT, LOCATION_COUNTER) through
; SET_SYMBOL_LOCATION. For a symbol already defined: with PASSF_MOVED the location is just
; set again; otherwise a different location is "Symbol already defined elsewhere", or with
; PASSF_SECOND "Symbol redefined or moved between passes".
DEFINE_HERE:	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	jcxz	@@3
	mov	word ptr es:[LABEL_TYPE], ax
	or	bl, 20h
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	test	byte ptr es:[SYM_KIND], KIND_MASK
	je	@@4
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED
	jne	SET_SYMBOL_LOCATION
	cmp	ax, word ptr es:[LABEL_OFFSET]
	jne	@@1
	cmp	dx, word ptr es:[LABEL_OFFSET_HIGH]
	jne	@@1
	cmp	cx, word ptr es:[LABEL_SEGMENT]
	je	DEFINE_HERE_RET
@@1:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	je	@@2
	mov	cx, E_SYMBOL_MOVED_BETWEEN_PASSES+ERRF_SYMBOL
@@2:	mov	di, es
	jmp	ERROR_REPORT
@@3:	ret
@@4:	or	byte ptr es:[SYM_KIND], bl
; SET_SYMBOL_LOCATION: the symbol ES defined at segment CX, offset DX:AX, its length
; (LABEL_LENGTH) and size (LABEL_SIZE) set to 1; for a code label (types 7 to 9) the CS assumption
; (CS_ASSUMED_SEGMENT: AX, BX) is stored over the size by SET_SYMBOL_FRAME, through
; ERROR_CS_UNREACHABLE when CS cannot reach the current segment.
SET_SYMBOL_LOCATION:	mov	word ptr es:[LABEL_SEGMENT], cx
	mov	word ptr es:[LABEL_OFFSET], ax
	mov	word ptr es:[LABEL_OFFSET_HIGH], dx
	xor	ax, ax
	mov	word ptr es:[LABEL_LENGTH], 1
	mov	word ptr es:[LABEL_LENGTH_HIGH], ax
	mov	word ptr es:[LABEL_SIZE], 1
	mov	word ptr es:[LABEL_SIZE_HIGH], ax
	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_LABEL_TYPE
	cmp	bl, KIND_REGISTER
	jb	DEFINE_HERE_RET
	cmp	bl, KIND_RECORD_FIELD
	jae	DEFINE_HERE_RET
	push	es
	call	CS_ASSUMED_SEGMENT
	pop	es
	jne	ERROR_CS_UNREACHABLE
; SET_SYMBOL_FRAME: a code label ES's CS assumption at its definition: LABEL_CS_SEGMENT := AX,
; LABEL_CS_FRAME := BX.
SET_SYMBOL_FRAME:	mov	word ptr es:[LABEL_CS_SEGMENT], ax
	mov	word ptr es:[LABEL_CS_FRAME], bx
; DEFINE_HERE_RET: return: a jump island placed after DEFINE_HERE.
DEFINE_HERE_RET:	ret
; ERROR_CS_UNREACHABLE: SET_SYMBOL_LOCATION's case of a code label whose segment CS cannot reach:
; "CS unreachable from current segment", then AX, BX stored all the same (SET_SYMBOL_FRAME); for
; an external or communal label (kind bit 10h) no error, and 0, 0 stored.
ERROR_CS_UNREACHABLE:	test	byte ptr es:[SYM_KIND], KIND_LABEL_EXTERNAL
	jne	@@1
	push	bx
	mov	cx, E_CS_UNREACHABLE
	call	ERROR_REPORT
	pop	bx
	jmp	SET_SYMBOL_FRAME
@@1:	xor	ax, ax
	xor	bx, bx
	jmp	SET_SYMBOL_FRAME
; SET_SYMBOL_SIZE_LENGTH: the label ES's size DX:AX (LABEL_SIZE; only for data types, below 7 or
; from 0Ah, since a code label keeps its CS assumption there) and element count DI:CX
; (LABEL_LENGTH).
SET_SYMBOL_SIZE_LENGTH:	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_LABEL_TYPE
	cmp	bl, KIND_REGISTER
	jb	@@1
	cmp	bl, KIND_RECORD_FIELD
	jb	@@2
@@1:	mov	word ptr es:[LABEL_SIZE], ax
	mov	word ptr es:[LABEL_SIZE_HIGH], dx
@@2:	mov	word ptr es:[LABEL_LENGTH], cx
	mov	word ptr es:[LABEL_LENGTH_HIGH], di
	ret
; LABEL_LOCATION: the label ES's location: DX:AX its offset, SI its segment, DI its frame (the
; segment's group, when it has one, in Ideal mode or when MODELF_GIVEN is set; else the segment), BL
; 1 (2 for a USE32 segment). An external or communal label (kind bit 10h): SI the symbol itself,
; offset 0, DI its LABEL_SEGMENT; with no segment (LABEL_SEGMENT the symbol itself) BL 0 and carry
; set, nothing more. Outside Ideal mode BH is its type, and for a code label (types 7 to 9) carry
; clear with CX its CS assumption (LABEL_CS_SEGMENT) and BP that frame; otherwise carry set.
LABEL_LOCATION:	test	byte ptr es:[SYM_KIND], KIND_LABEL_EXTERNAL
	jne	@@7
	mov	si, word ptr es:[LABEL_SEGMENT]
	mov	di, si
	mov	ax, word ptr es:[LABEL_OFFSET]
	mov	dx, word ptr es:[LABEL_OFFSET_HIGH]
@@1:	push	es
	mov	bl, 1
	and	di, di
	je	@@2
	mov	es, di
	test	byte ptr es:[SEG_ATTR], SEGF_USE32
	je	@@2
	inc	bl
@@2:	pop	es
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@3
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	@@5
@@3:	push	es
	and	di, di
	je	@@4
	mov	es, di
	cmp	word ptr es:[SEG_GROUP], 0
	je	@@4
	mov	di, word ptr es:[SEG_GROUP]
@@4:	pop	es
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@6
@@5:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_LABEL_TYPE
	cmp	bh, KIND_REGISTER
	jb	@@6
	cmp	bh, KIND_RECORD_FIELD
	jae	@@6
	mov	cx, word ptr es:[LABEL_SIZE]
	mov	bp, word ptr es:[LABEL_SIZE_HIGH]
	clc
	ret
@@6:	stc
	ret
@@7:	mov	si, es
	xor	ax, ax
	xor	dx, dx
	mov	di, word ptr es:[LABEL_SEGMENT]
	cmp	si, di
	jne	@@1
	xor	bl, bl
	jmp	@@6
; SYMBOL_SEGMENT: AX = the segment of the symbol ES.
SYMBOL_SEGMENT:	mov	ax, word ptr es:[LABEL_SEGMENT]
	ret
; CHECK_GROUP_NAME, DEFINE_GROUP_SYMBOL: a GROUP's name must be new or a group (kind 6); make it
; one.
CHECK_GROUP_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_GROUP
	jne	@@2
	ret
@@1:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
DEFINE_GROUP_SYMBOL:	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[SYM_KIND], KIND_GROUP
	mov	cl, byte ptr es:[SYM_NAME_LENGTH]
	xor	ch, ch
	push	si
	push	es
	les	di, dword ptr es:[SYM_NAME]
	call	far ptr ADDRESS_HANDLE
	call	far ptr NEW_OBJ_GROUP
	pop	es
	pop	si
	mov	word ptr es:[GRP_ITEM], ax
@@1:	ret
; CHECK_SEGMENT_NAME: a SEGMENT's name must be new or a segment (kind 5, or 10h for one only
; named so far); else ERROR_SYMBOL_KIND.
CHECK_SEGMENT_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@2
	cmp	bh, KIND_NEW_SEGMENT
	je	@@1
	cmp	bh, KIND_SEGMENT
	jne	@@3
@@1:	ret
@@2:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@3:	jmp	ERROR_SYMBOL_KIND
; DEFINE_SEGMENT: make or reopen the segment ES with the attributes BL (SEG_ATTR: alignment,
; combine, USE32), class AX (SEG_CLASS) and frame DI (SEG_FRAME; with BL bit 1 the segment it is
; placed in, whose attributes and class it takes). A segment already defined must have the same
; frame and, unless BL bit 1 is set, the same attributes and class, else "Segment attributes
; illegally redefined"; at the line that defined it its location counter starts at 0 again. A new
; one, or one only named in a GROUP (kind 10h), gets its SEGDEF item (NEW_OBJ_SEGMENT, SEG_ITEM),
; is added to its group's item (GROUP_ADD_SEGMENT), keeps its defining line (SEG_DEF_SOURCE,
; SEG_DEF_LINE) and becomes kind 5.
DEFINE_SEGMENT:	test	bl, 2
	je	@@1
	and	di, di
	je	@@1
	push	es
	mov	es, di
	mov	bl, byte ptr es:[SEG_ATTR]
	or	bl, SEGF_VIRTUAL
	mov	ax, word ptr es:[SEG_CLASS]
	pop	es
@@1:	mov	cx, ax
	mov	dl, byte ptr es:[SYM_KIND]
	and	dl, KIND_MASK
	je	@@6
	cmp	dl, KIND_NEW_SEGMENT
	je	@@7
	test	bl, SEGF_VIRTUAL
	jne	@@2
	cmp	bl, byte ptr es:[SEG_ATTR]
	jne	@@3
	cmp	cx, word ptr es:[SEG_CLASS]
	jne	@@3
@@2:	cmp	di, word ptr es:[SEG_FRAME]
	je	@@4
@@3:	mov	cx, E_SEGMENT_REDEFINED
	call	ERROR_REPORT
@@4:	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	dx, word ptr ds:[LINE_SOURCE]
	mov	cx, word ptr es:[SEG_DEF_LINE]
	mov	di, word ptr es:[SEG_DEF_SOURCE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	jne	@@5
	xor	ax, ax
	mov	word ptr es:[SEG_LOCATION], ax
	mov	word ptr es:[SEG_LOCATION_HIGH], ax
@@5:	ret
@@6:	mov	word ptr es:[SEG_GROUP], 0
@@7:	mov	byte ptr es:[SEG_ATTR], bl
	mov	word ptr es:[SEG_FRAME], di
	mov	word ptr es:[SEG_CLASS], cx
	xor	ax, ax
	mov	byte ptr es:[SEG_USED], al
	mov	word ptr es:[SEG_LOCATION], ax
	mov	word ptr es:[SEG_LOCATION_HIGH], ax
	push	es
	les	di, dword ptr es:[SYM_NAME]
	call	far ptr ADDRESS_HANDLE
	pop	es
	mov	dl, byte ptr es:[SEG_ATTR]
	mov	bx, word ptr es:[SEG_FRAME]
	test	dl, SEGF_VIRTUAL
	je	@@8
	and	bx, bx
	je	@@8
	push	es
	mov	es, bx
	mov	bx, word ptr es:[SEG_ITEM]
	pop	es
@@8:	mov	dh, byte ptr es:[SYM_NAME_LENGTH]
	push	es
	push	si
	jcxz	@@9
	push	ax
	mov	es, cx
	push	es
	les	di, dword ptr es:[SYM_NAME]
	call	far ptr ADDRESS_HANDLE
	pop	es
	mov	si, ax
	pop	ax
	mov	ch, byte ptr es:[SYM_NAME_LENGTH]
@@9:	mov	cl, dh
	call	far ptr NEW_OBJ_SEGMENT
	pop	si
	pop	es
	mov	word ptr es:[SEG_ITEM], ax
	mov	cx, ax
	mov	ax, word ptr es:[SEG_GROUP]
	and	ax, ax
	je	@@10
	push	es
	push	si
	mov	es, ax
	mov	ax, word ptr es:[GRP_ITEM]
	call	far ptr GROUP_ADD_SEGMENT
	pop	si
	pop	es
@@10:	mov	ax, word ptr ds:[LINE_SOURCE]
	mov	word ptr es:[SEG_DEF_SOURCE], ax
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	word ptr es:[SEG_DEF_LINE], ax
	and	byte ptr es:[SYM_KIND], 0C0h
	or	byte ptr es:[SYM_KIND], KIND_SEGMENT
	ret
; ADD_TO_GROUP: add the segment ES to the group AX: "Symbol is not a segment or already part of
; group" when it cannot be.
ADD_TO_GROUP:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@3
	cmp	bh, KIND_NEW_SEGMENT
	je	@@2
	cmp	bh, KIND_SEGMENT
	je	@@2
@@1:	mov	cx, E_NOT_A_SEGMENT_OR_IN_GROUP+ERRF_SYMBOL
	mov	di, es
	jmp	ERROR_REPORT
@@2:	cmp	word ptr es:[SEG_GROUP], 0
	je	@@5
	cmp	ax, word ptr es:[SEG_GROUP]
	jne	@@1
	cmp	bh, KIND_NEW_SEGMENT
	ret
@@3:	mov	bh, 1
	push	ax
	call	CHECK_RESERVED_WORD
	pop	ax
	jne	@@4
	or	byte ptr es:[SYM_KIND], KIND_LABEL_EXTERNAL
	mov	word ptr es:[SEG_GROUP], ax
@@4:	xor	al, al
	ret
@@5:	mov	word ptr es:[SEG_GROUP], ax
	cmp	bh, KIND_NEW_SEGMENT
	je	@@6
	mov	cx, word ptr es:[SEG_ITEM]
	push	es
	mov	es, word ptr es:[SEG_GROUP]
	mov	ax, word ptr es:[GRP_ITEM]
	push	si
	call	far ptr GROUP_ADD_SEGMENT
	pop	si
	pop	es
	xor	al, al
	dec	al
@@6:	ret
; SEGMENT_FRAME_SYMBOL: AX = the symbol a segment ES is addressed through: its group when it is in
; one, else itself.
SEGMENT_FRAME_SYMBOL:	mov	al, byte ptr es:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_SEGMENT
	jne	@@1
	mov	ax, word ptr es:[SEG_GROUP]
	and	ax, ax
	je	@@1
	ret
@@1:	mov	ax, es
	ret
; OUTERMOST_SEGMENT: AX = the segment ES, or the segment it lies in (+16h) when it is nested.
OUTERMOST_SEGMENT:	mov	al, byte ptr es:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_SEGMENT
	jne	@@1
	test	byte ptr es:[SEG_ATTR], SEGF_VIRTUAL
	je	@@1
	mov	ax, word ptr es:[SEG_FRAME]
	and	ax, ax
	je	@@1
	mov	es, ax
	jmp	OUTERMOST_SEGMENT
@@1:	mov	ax, es
	ret
; SEGMENT_FRAME: CX = the frame of the segment ES: its group (SEG_GROUP, when it has one) in Ideal
; mode (MODEF_IDEAL) or when MODELF_GIVEN is set, else the segment itself; AX =
; ES.
SEGMENT_FRAME:	mov	ax, es
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	@@2
@@1:	mov	cx, word ptr es:[SEG_GROUP]
	jcxz	@@2
	ret
@@2:	mov	cx, es
	ret
; SEGMENT_FIELDS: the segment ES's group (BX, SEG_GROUP), attributes (CL, SEG_ATTR), frame (AX,
; SEG_FRAME) and class (DI, SEG_CLASS).
SEGMENT_FIELDS:	mov	bx, word ptr es:[SEG_GROUP]
	mov	cl, byte ptr es:[SEG_ATTR]
	mov	ax, word ptr es:[SEG_FRAME]
	mov	di, word ptr es:[SEG_CLASS]
	ret
; SEGMENT_AND_GROUP: AX = the segment ES's SEGDEF object item (SEG_ITEM), CX its group's GRPDEF
; item (GRP_ITEM), or the segment's item again when it has no group.
SEGMENT_AND_GROUP:	mov	ax, word ptr es:[SEG_ITEM]
	mov	cx, word ptr es:[SEG_GROUP]
	jcxz	@@1
	mov	es, cx
	mov	cx, word ptr es:[GRP_ITEM]
	ret
@@1:	mov	cx, ax
	ret
; SEGMENT_SAVE_LOCATION, SEGMENT_LOCATION: a segment symbol's location counter (DX:AX), saved
; while another segment is open, and fetched again.
SEGMENT_SAVE_LOCATION:	mov	word ptr es:[SEG_LOCATION], ax
	mov	word ptr es:[SEG_LOCATION_HIGH], dx
	ret
SEGMENT_LOCATION:	mov	ax, word ptr es:[SEG_LOCATION]
	mov	dx, word ptr es:[SEG_LOCATION_HIGH]
	ret
; CHECK_EXTERN_NAME, CHECK_EQUATE_NAME, CHECK_NUMERIC_EQUATE_NAME, CHECK_ALIAS_NAME,
; CHECK_TEXT_NAME: a name being declared must be new or already of the kind: external (9), numeric
; equate (8 =, 0Ch EQU), alias (0Eh), text macro (1). A new name goes to CHECK_RESERVED_WORD (a
; reserved word only gets a warning), another kind to ERROR_SYMBOL_KIND; zero flag set when the name
; may be declared (CHECK_TEXT_NAME's AL and flag for a register's name: see its own comment). The
; symbol kinds are those of the symbol table's listing (the writers' table at SYMTAB_VALUE_WRITERS).
CHECK_EXTERN_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_EXTERNAL
	jne	@@2
	ret
@@1:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
; DEFINE_EXTERN_SYMBOL, DEFINE_NUMERIC_EQUATE, DEFINE_TEXT_SYMBOL: make the symbol ES an external
; (kind 9, its EXTDEF item from NEW_OBJ_EXTERN in EXT_ITEM; nothing when it is one already), a
; numeric EQU of the operand AX, or a text macro (see DEFINE_TEXT_SYMBOL). DEFINE_NUMERIC_EQUATE:
; a new name becomes kind 0Ch with the value in EQU_VALUE (STORE_EQUATE_VALUE); an EQU again must
; have the same value ("Symbol already defined elsewhere") unless PASSF_MOVED or PASSF_SECOND is
; set, and is stored again; EQU of a = equate (kind 8) is that error in Ideal mode, and in MASM mode
; is accepted only with the same value (nothing stored).
DEFINE_EXTERN_SYMBOL:	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[SYM_KIND], KIND_EXTERNAL
	call	SYMBOL_NAME_HANDLE
	push	si
	push	es
	xor	bp, bp
	call	far ptr NEW_OBJ_EXTERN
	pop	es
	pop	si
	mov	word ptr es:[EXT_ITEM], ax
@@1:	ret
CHECK_EQUATE_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@2
	cmp	bh, KIND_NUMERIC_EQU
	je	@@1
	cmp	bh, KIND_EQUATE
	jne	@@3
@@1:	ret
@@2:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@3:	jmp	ERROR_SYMBOL_KIND
DEFINE_NUMERIC_EQUATE:	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_MASK
	je	STORE_EQUATE_VALUE
	cmp	bl, KIND_EQUATE
	jne	@@1
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	ERROR_ALREADY_DEFINED
	push	es
	push	ax
	call	SYMBOL_DATA
	pop	bx
	mov	di, 8
	mov	ax, bx
	call	SAME_VALUE
	pop	es
	jne	ERROR_ALREADY_DEFINED
	ret
@@1:	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@2
	push	es
	push	ax
	mov	di, 0Eh
	call	SAME_VALUE
	pop	ax
	pop	es
	jne	ERROR_ALREADY_DEFINED
@@2:	mov	di, 0Eh
	jmp	STORE_VALUE_INDIRECT
; ERROR_ALREADY_DEFINED: "Symbol already defined elsewhere" (the symbol ES).
ERROR_ALREADY_DEFINED:	mov	di, es
	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
; STORE_EQUATE_VALUE, LOAD_EQUATE_VALUE: a numeric equate's value (+0Eh) stored, or loaded.
STORE_EQUATE_VALUE:	or	byte ptr es:[SYM_KIND], KIND_NUMERIC_EQU
	mov	di, 0Eh
	jmp	STORE_VALUE
LOAD_EQUATE_VALUE:	mov	di, 0Eh
	jmp	LOAD_VALUE
; CHECK_ALIAS_NAME: an alias's name must be new (CHECK_RESERVED_WORD) or an alias (kind 0Eh); else
; ERROR_SYMBOL_KIND.
CHECK_ALIAS_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_ALIAS
	jne	@@2
	ret
@@1:	mov	bh, 5
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
; DEFINE_EQU: make the symbol ES an EQU of AX ("Recursive definition not allowed for EQU" when
; it is itself), or check it against an earlier definition.
DEFINE_EQU:	mov	di, es
	cmp	ax, di
	jne	@@1
	mov	cx, E_RECURSIVE_EQU+ERRF_SYMBOL
	jmp	ERROR_REPORT
@@1:	push	ax
	mov	al, KIND_ALIAS
	call	DEFINE_DATA_BLOCK
	pop	bx
	je	@@2
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@2
	cmp	bx, word ptr es:[ALIAS_SYMBOL]
	je	@@3
	mov	di, es
	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
@@2:	mov	word ptr es:[ALIAS_SYMBOL], bx
@@3:	ret
; ALIAS_TARGET, TEXT_MACRO_VALUE: an alias's target (AX), and a text macro's text (AX handle, CX
; length), from the symbol's data block.
ALIAS_TARGET:	call	SYMBOL_DATA
	mov	ax, word ptr es:[ALIAS_SYMBOL]
	ret
; CHECK_TEXT_NAME: a text macro's name must be new or a text macro (kind 1), else ERROR_SYMBOL_KIND;
; for a new name AL = FFh when it is a register's name (unless MODEF_IDEAL), else 0.
CHECK_TEXT_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_TEXT_MACRO
	jne	@@3
	ret
@@1:	mov	bh, 3
	call	CHECK_RESERVED_WORD
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@2
	mov	ax, word ptr es:[SYM_TOKEN]
	call	REGISTER_INDEX
	jb	@@2
	xor	al, al
	dec	al
	ret
@@2:	xor	al, al
	ret
@@3:	jmp	ERROR_SYMBOL_KIND
; STORE_TEXT_MACRO: make the symbol ES a text macro (kind 1, set when it was undefined) of the CX
; characters at BX, in its data block for this source place: when that block is already defined
; and PASSF_MOVED+PASSF_SECOND is clear, a different text is "Symbol already defined elsewhere" and
; the same text changes nothing; when it is defined and 0Ch is set, the old text and tokens are
; freed; then the text is kept in a handle (TEXT_HANDLE, TEXT_LENGTH) and tokenized into TEXT_TOKENS
; (the text ended with a carriage return at BX+CX for the lexer).
STORE_TEXT_MACRO:	mov	word ptr ds:[LINE_SCAN_POS], bx
	add	bx, cx
	mov	byte ptr [bx], CR
	xor	ax, ax
	mov	word ptr ds:[TOKENS_END], ax
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al
	mov	ax, es
	push	cx
	push	ax
	mov	al, KIND_TEXT_MACRO
	call	DEFINE_DATA_BLOCK
	pop	di
	pop	cx
	je	@@6
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@3
	cmp	cx, word ptr es:[TEXT_LENGTH]
	jne	@@2
	jcxz	@@1
	mov	ax, word ptr es:[TEXT_HANDLE]
	push	di
	call	far ptr HANDLE_ADDRESS
	mov	si, word ptr ds:[LINE_SCAN_POS]
	repe cmpsb
	pop	di
	jne	@@2
@@1:	ret
@@2:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
@@3:	push	cx
	mov	dx, word ptr es:[TEXT_LENGTH]
	and	dx, dx
	je	@@4
	mov	ax, word ptr es:[TEXT_HANDLE]
	call	far ptr FREE_HANDLE
@@4:	mov	dx, word ptr es:[TEXT_TOKENS_SIZE]
	and	dx, dx
	je	@@5
	mov	ax, word ptr es:[TEXT_TOKENS]
	call	far ptr FREE_HANDLE
@@5:	pop	cx
@@6:	xor	ax, ax
	mov	word ptr es:[TEXT_TOKENS], ax
	mov	word ptr es:[TEXT_TOKENS_SIZE], ax
	mov	word ptr es:[TEXT_LENGTH], cx
	jcxz	@@7
	mov	ax, cx
	push	es
	call	far ptr ALLOC_HANDLE
	mov	si, word ptr ds:[LINE_SCAN_POS]
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	pop	es
	mov	word ptr es:[TEXT_HANDLE], ax
@@7:	xor	si, si
	mov	byte ptr ds:[LEXER_FLAGS], LEXF_RAW+LEXF_BACKSLASH	; (*1)
@@8:	call	NEXT_TOKEN
	jb	@@9
	add	si, 2
	jmp	@@8
@@9:	mov	byte ptr ds:[LEXER_FLAGS], 0
	mov	ax, si
	mov	word ptr es:[TEXT_TOKENS_SIZE], ax
	mov	cx, ax
	push	es
	call	far ptr ALLOC_HANDLE
	mov	si, TOKEN_TABLE
	shr	cx, 1
	rep movsw
	pop	es
	mov	word ptr es:[TEXT_TOKENS], ax
	ret
; DEFINE_TEXT_SYMBOL: make the symbol ES a text macro (kind 1) of the one token AX (a symbol whose
; name is the text; its handle and length kept at +0Ch, +0Eh). Each first-pass definition gets a
; new data block; when a later pass finds this place's block already defined, a different token is
; "Symbol already defined elsewhere" unless PASSF_MOVED or PASSF_SECOND is set, then the old tokens
; are freed and made again.
DEFINE_TEXT_SYMBOL:	push	ax
	mov	ax, es
	push	ax
	mov	al, KIND_TEXT_MACRO
	call	DEFINE_DATA_BLOCK
	pop	di
	pop	dx
	je	@@4
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@2
	cmp	word ptr es:[TEXT_TOKENS_SIZE], 2
	jne	@@1
	mov	ax, word ptr es:[TEXT_TOKENS]
	push	di
	call	far ptr HANDLE_ADDRESS
	cmp	dx, word ptr es:[di]
	pop	di
	je	@@5
@@1:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
@@2:	push	dx
	mov	dx, word ptr es:[TEXT_TOKENS_SIZE]
	and	dx, dx
	je	@@3
	mov	ax, word ptr es:[TEXT_TOKENS]
	call	far ptr FREE_HANDLE
@@3:	pop	dx
@@4:	mov	ax, 2
	mov	word ptr es:[TEXT_TOKENS_SIZE], ax
	push	es
	call	far ptr ALLOC_HANDLE
	mov	word ptr es:[di], dx
	pop	es
	mov	word ptr es:[TEXT_TOKENS], ax
	push	es
	mov	es, dx
	mov	cl, byte ptr es:[SYM_NAME_LENGTH]
	xor	ch, ch
	les	di, dword ptr es:[SYM_NAME]
	call	far ptr ADDRESS_HANDLE
	pop	es
	mov	word ptr es:[TEXT_HANDLE], ax
	mov	word ptr es:[TEXT_LENGTH], cx
@@5:	ret
; TEXT_MACRO_VALUE: a text macro's text from its data block: AX its handle, CX its length (when it
; is defined).
TEXT_MACRO_VALUE:	call	SYMBOL_DATA
	mov	ax, word ptr es:[TEXT_HANDLE]
	mov	cx, word ptr es:[TEXT_LENGTH]
	ret
; CHECK_REGISTER_NAME: a name used as a register must be new (CHECK_RESERVED_WORD) or a register
; (kind 7), else ERROR_SYMBOL_KIND; its reserved-word bit (SYM_KIND 40h) is cleared first, for
; good.
CHECK_REGISTER_NAME:	and	byte ptr es:[SYM_DEBUG_TYPE+1], not SYMF_RESERVED
	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_REGISTER
	jne	@@2
	ret
@@1:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
; DEFINE_SEGREG_ASSUME: a segment register's assumption stored in its data ("Symbol already
; defined elsewhere" for a clash in a later pass).
DEFINE_SEGREG_ASSUME:	push	ax
	mov	ax, es
	push	ax
	mov	al, KIND_REGISTER
	call	DEFINE_DATA_BLOCK
	pop	di
	pop	ax
	je	@@2
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@1
	push	es
	push	ax
	push	di
	mov	di, DATA_VALUE_REC
	call	SAME_VALUE
	pop	di
	pop	ax
	pop	es
	je	@@1
	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	call	ERROR_REPORT
@@1:	mov	di, DATA_VALUE_REC
	jmp	STORE_VALUE_INDIRECT
@@2:	mov	di, DATA_VALUE_REC
	jmp	STORE_VALUE
; SYMBOL_CURRENT_VALUE: AX = a new operand (LOAD_VALUE) holding the value kept in the symbol ES's
; data block for this place: a = equate's, or a segment register's assumption; 0 when none is kept.
SYMBOL_CURRENT_VALUE:	call	SYMBOL_DATA
	mov	di, DATA_VALUE_REC
	jmp	LOAD_VALUE
; CHECK_NUMERIC_EQUATE_NAME: a numeric equate's name must be new (CHECK_RESERVED_WORD) or an equate
; (kind 8 or 0Ch); else
; ERROR_SYMBOL_KIND.
CHECK_NUMERIC_EQUATE_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@2
	cmp	bh, KIND_EQUATE
	je	@@1
	cmp	bh, KIND_NUMERIC_EQU
	jne	@@3
@@1:	ret
@@2:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@3:	jmp	ERROR_SYMBOL_KIND
; DEFINE_EQUALS_VALUE: a = equate's value, the operand AX, stored in its data block for this
; source place (a new name becomes kind 8; when a later pass finds the block already defined and
; PASS_FLAGS bits 2-3 are clear, a different value is "Symbol already defined elsewhere"). = on a
; numeric EQU (kind 0Ch) is that error in Ideal mode, and in MASM mode is accepted only with the
; same value (nothing stored).
DEFINE_EQUALS_VALUE:	push	ax
	mov	al, byte ptr es:[SYM_KIND]
	mov	bx, offset VALUE_BLOCK_AGAIN
	and	al, KIND_MASK
	je	@@2
	cmp	al, KIND_EQUATE
	je	@@3
	pop	bx
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	push	es
	mov	di, 0Eh
	mov	ax, bx
	call	SAME_VALUE
	pop	es
	jne	@@1
	ret
@@1:	mov	di, es
	jmp	short @@4
@@2:	or	byte ptr es:[SYM_KIND], KIND_EQUATE
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL
@@3:	call	bx
	mov	di, es
	mov	es, ax
	pop	ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@6
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@5
	push	es
	push	ax
	push	di
	mov	di, 8
	call	SAME_VALUE
	pop	di
	pop	ax
	pop	es
	je	@@5
@@4:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
@@5:	mov	di, 8
	jmp	STORE_VALUE_INDIRECT
@@6:	or	byte ptr es:[DATA_FLAGS], 1
	mov	di, 8
	jmp	STORE_VALUE
; SYMBOL_OBJ_ITEM: AX = the object item of the symbol ES (not its object file index, which the
; item keeps at OBJ_INDEX, +8): a segment's SEGDEF item (kind 5, SEG_ITEM), a group's GRPDEF item
; (kind 6, GRP_ITEM), for a label or variable (kinds 20h..3Fh) the word at LABEL_OFFSET (an
; external one's EXTDEF item), and for any other kind the word at +0Eh (EXT_ITEM). Used for the
; frame and target of fixups (NOTE_FIXUP_ITEMS) and of END's start address (START_ADDRESS_ITEM),
; and by PASS_RESTORE_STATE for CURRENT_DATA_LIST.
SYMBOL_OBJ_ITEM:	mov	al, byte ptr es:[SYM_KIND]
	test	al, KIND_LABEL
	jne	@@3
	and	al, 1Fh
	cmp	al, KIND_SEGMENT
	jne	@@1
	mov	ax, word ptr es:[SEG_ITEM]
	ret
@@1:	cmp	al, 6
	jne	@@2
	mov	ax, word ptr es:[GRP_ITEM]
	ret
@@2:	mov	ax, word ptr es:[EXT_ITEM]
	ret
@@3:	mov	ax, word ptr es:[LABEL_OFFSET]
	ret
; DEFINE_DATA_BLOCK: the data block of the symbol ES for this definition, in ES and marked defined: a
; new symbol becomes the kind AL (KIND_*) and gets VALUE_BLOCK_IN_SYMBOL, one defined before
; VALUE_BLOCK_AGAIN. Zero flag when the block was not defined yet.
DEFINE_DATA_BLOCK:	mov	bx, offset VALUE_BLOCK_AGAIN
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[SYM_KIND], al
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL
@@1:	call	bx
	mov	es, ax
	mov	al, byte ptr es:[DATA_FLAGS]
	or	byte ptr es:[DATA_FLAGS], 1
	test	al, 1
	ret
; FREE_MACRO_BODY: empty the macro data block ES: when it is defined (DATA_FLAGS bit 0) its dummy
; argument and LOCAL blocks (MAC_PARAMS), with their default texts, and its body (each line's handle,
; then the body blocks) are freed; then MAC_BODY, MAC_BODY_LAST, MAC_PARAMS and DATA_FLAGS are
; cleared.
FREE_MACRO_BODY:	test	byte ptr es:[DATA_FLAGS], 1
	je	@@7
	push	es
	mov	cx, word ptr es:[MAC_PARAMS]
@@1:	jcxz	@@3
	mov	es, cx
	mov	ax, word ptr es:[MPARAM_DEFAULT]
	mov	dx, word ptr es:[MPARAM_DEFAULT_LENGTH]
	and	dx, dx
	je	@@2
	call	far ptr FREE_HANDLE
@@2:	mov	ax, cx
	mov	cx, word ptr es:[MPARAM_NEXT]
	mov	dx, 1
	call	far ptr FREE_BLOCK
	jmp	@@1
@@3:	pop	es
	push	es
	mov	cx, word ptr es:[MAC_BODY]
@@4:	jcxz	@@6
	mov	es, cx
	mov	bx, MBODY_LINES
	mov	cl, byte ptr es:[MBODY_COUNT]
	xor	ch, ch
@@5:	mov	ax, word ptr es:[bx]
	mov	dl, byte ptr es:[bx+2]
	xor	dh, dh
	call	far ptr FREE_HANDLE
	add	bx, 3
	loop	@@5
	mov	cx, word ptr es:[MBODY_NEXT]
	mov	ax, es
	mov	dx, 1
	call	far ptr FREE_BLOCK
	jmp	@@4
@@6:	pop	es
@@7:	xor	ax, ax
	mov	word ptr es:[MAC_BODY], ax
	mov	word ptr es:[MAC_BODY_LAST], ax
	mov	word ptr es:[MAC_PARAMS], ax
	mov	byte ptr es:[DATA_FLAGS], al
	ret
; VALUE_BLOCK_IN_SYMBOL, VALUE_BLOCK_INIT, VALUE_BLOCK_AGAIN, VALUE_BLOCK_NEW, VALUE_BLOCK_ALLOC,
; VALUE_BLOCK_LINK, VALUE_BLOCK_FIND: a symbol's data blocks (macro, structure, record, text
; macro, alias, register, = equate), one per definition, chained in source order (DATA_NEXT); each
; returns AX = the block, also stored in SYM_DATA_BLOCK. VALUE_BLOCK_IN_SYMBOL (for a
; symbol not yet defined): the symbol entry's own second paragraph (ES+1). VALUE_BLOCK_INIT: the
; block AX marked with the current line (DATA_SOURCE, DATA_LINE), its DATA_FLAGS and DATA_NEXT
; cleared. VALUE_BLOCK_AGAIN (for a symbol already defined): in the first pass (PASS_FLAGS
; bits 0-3 clear) a new block linked after the current one, in later passes VALUE_BLOCK_FIND.
; VALUE_BLOCK_NEW, VALUE_BLOCK_ALLOC, VALUE_BLOCK_LINK: a new block (ALLOC_SYMBOL_DATA) linked
; after the block BX. VALUE_BLOCK_FIND: the block made at the current line looked for along the
; chain from SYM_DATA_BLOCK; when there is none a new one is inserted in source order.
VALUE_BLOCK_IN_SYMBOL:	mov	ax, es
	inc	ax
VALUE_BLOCK_INIT:	push	es
	push	ax
	mov	es, ax
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	word ptr es:[DATA_LINE], ax
	mov	ax, word ptr ds:[LINE_SOURCE]
	mov	word ptr es:[DATA_SOURCE], ax
	xor	ax, ax
	mov	byte ptr es:[DATA_FLAGS], al
	mov	word ptr es:[DATA_NEXT], ax
	pop	ax
	pop	es
	mov	word ptr es:[SYM_DATA_BLOCK], ax
	ret
VALUE_BLOCK_AGAIN:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_MOVED+PASSF_SECOND
	jne	VALUE_BLOCK_FIND
	mov	bx, word ptr es:[SYM_DATA_BLOCK]
VALUE_BLOCK_NEW:	push	es
VALUE_BLOCK_ALLOC:	call	ALLOC_SYMBOL_DATA
	mov	es, bx
VALUE_BLOCK_LINK:	mov	word ptr es:[DATA_NEXT], ax
	pop	es
	jmp	VALUE_BLOCK_INIT
VALUE_BLOCK_FIND:	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	dx, word ptr ds:[LINE_SOURCE]
	push	es
	mov	cx, word ptr es:[SYM_DATA_BLOCK]
	jcxz	@@4
	mov	es, cx
@@1:	mov	bx, es
	mov	cx, word ptr es:[DATA_NEXT]
	jcxz	VALUE_BLOCK_ALLOC
	mov	es, cx
	mov	di, word ptr es:[DATA_SOURCE]
	mov	cx, word ptr es:[DATA_LINE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	je	@@3
	jae	@@1
	mov	ax, es
	pop	es
	push	ax
	call	VALUE_BLOCK_NEW
@@2:	pop	cx
	push	es
	mov	es, ax
	mov	word ptr es:[DATA_NEXT], cx
	pop	es
	ret
@@3:	mov	ax, es
	pop	es
	mov	word ptr es:[SYM_DATA_BLOCK], ax
	ret
@@4:	pop	es
	push	es
	mov	cx, es
	inc	cx
	mov	es, cx
	mov	di, word ptr es:[DATA_SOURCE]
	mov	cx, word ptr es:[DATA_LINE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	je	@@3
	jae	@@1
	call	ALLOC_SYMBOL_DATA
	push	si
	xor	si, si
	push	es
	pop	ds
	mov	es, ax
	xor	di, di
	mov	cx, 8
	rep movsw
	push	ss
	pop	ds
	pop	si
	pop	es
	push	ax
	call	VALUE_BLOCK_IN_SYMBOL
	jmp	@@2
; FAR_SYMBOL_DATA: a far entry (call and RETF) to SYMBOL_DATA.
FAR_SYMBOL_DATA:	call	SYMBOL_DATA
	retf
; SYMBOL_DATA: ES = the symbol ES's data block for the current line: in the first pass
; SYM_DATA_BLOCK itself; with PASSF_SECOND, SYM_DATA_BLOCK when set, else the last block of
; the chain; in other passes the chain (DATA_NEXT) is followed from SYM_DATA_BLOCK (from the
; symbol's second paragraph ES+1 when it is 0) to the last definition made before the current
; line, which is stored back in SYM_DATA_BLOCK; when SYM_DATA_BLOCK is 0 and the line comes before
; ES+1's definition, the last block of the chain is taken instead (not stored).
SYMBOL_DATA:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_MOVED+PASSF_SECOND
	jne	@@3
	mov	es, word ptr es:[SYM_DATA_BLOCK]
	ret
@@1:	mov	cx, word ptr es:[SYM_DATA_BLOCK]
	jcxz	@@2
	mov	es, cx
	ret
@@2:	push	es
	mov	ax, es
	inc	ax
	mov	es, ax
	jmp	short @@7
@@3:	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	jne	@@1
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	dx, word ptr ds:[LINE_SOURCE]
	mov	cx, word ptr es:[SYM_DATA_BLOCK]
	push	es
	jcxz	@@6
	mov	es, cx
@@4:	mov	cx, word ptr es:[DATA_NEXT]
	mov	bx, es
	jcxz	@@5
	mov	es, cx
	mov	di, word ptr es:[DATA_SOURCE]
	mov	cx, word ptr es:[DATA_LINE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	ja	@@4
@@5:	mov	ax, bx
	pop	es
	mov	word ptr es:[SYM_DATA_BLOCK], ax
	mov	es, ax
	ret
@@6:	pop	es
	push	es
	mov	cx, es
	inc	cx
	mov	es, cx
	mov	di, word ptr es:[DATA_SOURCE]
	mov	cx, word ptr es:[DATA_LINE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	jae	@@4
@@7:	mov	cx, word ptr es:[DATA_NEXT]
	jcxz	@@8
	mov	es, cx
	jmp	@@7
@@8:	pop	ax
	ret
; FAR_SYMBOL_POOL_ALLOC: a far entry (call and RETF) to SYMBOL_POOL_ALLOC.
FAR_SYMBOL_POOL_ALLOC:	call	SYMBOL_POOL_ALLOC
	retf
; SYMBOL_POOL_ALLOC: AX = a new 2-paragraph block from the symbol block pool (a new pool of up to
; 200h paragraphs from ALLOC_BLOCK when it is empty): a new symbol's block (FIND_OR_ADD_SYMBOL)
; and the instance blocks of kind 0Fh labels (DEFINE_PLACE_LABEL); LEX_LOOKUP has the same code
; inline.
SYMBOL_POOL_ALLOC	label	near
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
	ret
; ALLOC_SYMBOL_DATA: AX = a one-paragraph block for a symbol's data, from a pool of 40h paragraphs.
ALLOC_SYMBOL_DATA:	cmp	word ptr ds:[SYMBOL_DATA_POOL_LEFT], 0
	jne	@@1
	mov	ax, 1
	mov	cx, 40h
	call	far ptr ALLOC_BLOCK
	mov	word ptr ds:[SYMBOL_DATA_POOL_LEFT], cx
	mov	word ptr ds:[SYMBOL_DATA_POOL_NEXT], ax
@@1:	mov	ax, word ptr ds:[SYMBOL_DATA_POOL_NEXT]
	add	word ptr ds:[SYMBOL_DATA_POOL_NEXT], 1
	sub	word ptr ds:[SYMBOL_DATA_POOL_LEFT], 1
	ret
; BEGIN_TEXT_BUFFER: start a text in TEXT_BUFFER: ES:DI its start, CX its size (400h).
BEGIN_TEXT_BUFFER:	push	ss
	pop	es
	mov	di, TEXT_BUFFER
	mov	cx, 400h
	ret
; EVAL_TEXT: DX:AX = the value of the expression in the CX characters at ES:DI, 0 when there is none.
; The text is copied to TEXT_BUFFER and tokenized from there; the lexer then goes on where it was
; (LINE_SCAN_POS, TOKENS_END).
EVAL_TEXT:	mov	si, di
	mov	di, TEXT_BUFFER
	push	di
	push	es
	pop	ds
	push	ss
	pop	es
	rep movsb
	push	ss
	pop	ds
	mov	al, CR
	stosb
	pop	si
	push	word ptr ds:[LINE_SCAN_POS]
	mov	word ptr ds:[LINE_SCAN_POS], si
	mov	si, word ptr ds:[TOKENS_END]
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0
	push	si
	call	PARSE_OPERAND
	jae	@@1
	call	NEW_OPERAND
@@1:	call	OPERAND_VALUE
	pop	word ptr ds:[TOKENS_END]
	pop	word ptr ds:[LINE_SCAN_POS]
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0
	mov	dx, cx
	ret
; QUEUE_FORMATTED_LINE, QUEUE_BUFFER_LINE: the source line in TEXT_BUFFER, up to DI, ended with a
; carriage return and put after the queued text being made (BEGIN_QUEUED_SOURCE);
; QUEUE_FORMATTED_LINE first adds the text SI to it (FORMAT_TEXT).
QUEUE_FORMATTED_LINE:	call	FORMAT_TEXT
QUEUE_BUFFER_LINE:	mov	al, CR
	stosb
	mov	cx, di
	mov	di, TEXT_BUFFER
	sub	cx, di
	call	far ptr QUEUE_TEXT_LINE
	ret
; FIND_FORMATTED_NAME, FIND_BUFFER_NAME: DX = the symbol whose name stands in TEXT_BUFFER, up to DI,
; made when it is new (FIND_SYMBOL_OR_NUMBER; AX its token); FIND_FORMATTED_NAME first adds the text
; SI to it (FORMAT_TEXT).
FIND_FORMATTED_NAME:	call	FORMAT_TEXT
FIND_BUFFER_NAME:	mov	bx, TEXT_BUFFER
	mov	cx, di
	sub	cx, bx
	call	far ptr FIND_SYMBOL_OR_NUMBER
	ret
; PUT_HEX_WORD, PUT_BYTE_HEX, PUT_HEX_DIGIT: AX in four hex digits, AL in two, or the digit AL (0 to
; 15) at ES:DI, DI moved past them.
PUT_HEX_WORD:	push	ax
	mov	al, ah
	call	PUT_BYTE_HEX
	pop	ax
PUT_BYTE_HEX:	mov	ah, al
	mov	cl, 4
	shr	al, cl
	call	PUT_HEX_DIGIT
	mov	al, ah
	and	al, 0Fh
PUT_HEX_DIGIT:	cmp	al, 0Ah
	jae	@@1
	add	al, '0'
	stosb
	ret
@@1:	add	al, 'A'-10
	stosb
	ret
; COPY_SYMBOL_NAME: copy the name of the symbol AX to ES:DI.
COPY_SYMBOL_NAME:	push	es
	push	di
	mov	es, ax
	call	SYMBOL_NAME
	push	es
	pop	ds
	mov	si, di
	pop	di
	pop	es
	rep movsb
	push	ss
	pop	ds
	ret
; COPY_TOKENS_TEXT: write the line's tokens from index SI up to BX as text at ES:DI: a symbol by its
; name, with a blank between two names, and punctuation as it is.
COPY_TOKENS_TEXT:	mov	byte ptr ds:[LINE_FULLY_TOKENIZED+1], 0
@@1:	cmp	bx, si
	je	@@5
	push	es
	push	di
	push	bx
	call	NEXT_TOKEN
	mov	ax, dx
	pop	bx
	pop	di
	pop	es
	and	ah, ah
	je	@@3
	cmp	byte ptr ds:[LINE_FULLY_TOKENIZED+1], 0
	je	@@2
	push	ax
	mov	al, ' '
	stosb
	pop	ax
@@2:	push	bx
	push	si
	call	COPY_SYMBOL_NAME
	pop	si
	pop	bx
	mov	al, 0FFh
	jmp	short @@4
@@3:	stosb
	xor	al, al
@@4:	mov	byte ptr ds:[LINE_FULLY_TOKENIZED+1], al
	add	si, 2
	jmp	@@1
@@5:	ret
; FORMAT_TEXT, FORMAT_TEXT_NEXT: copy the text at DS:SI to ES:DI. Bytes of 7 and more are characters;
; the codes below 7 (FORMAT_TEXT_HANDLERS) work on a small stack of words (FORMAT_STACK,
; FORMAT_STACK_PTR): 0 the end; 1 pop a symbol and write its name; 2 pop a word and write it in hex;
; 3 push the word that follows; 4 push the variable whose address follows; 5 pop an end and a start
; and write the tokens between them (COPY_TOKENS_TEXT); 6 pop a byte and write it in hex.
FORMAT_TEXT:	mov	word ptr ds:[FORMAT_STACK_PTR], FORMAT_STACK
FORMAT_TEXT_NEXT:	lodsb
	cmp	al, 7
	jb	@@1
	stosb
	jmp	FORMAT_TEXT_NEXT
@@1:	xor	ah, ah
	shl	ax, 1
	mov	bx, ax
	jmp	word ptr [bx+FORMAT_TEXT_HANDLERS]
; FORMAT_SYMBOL_NAME, FORMAT_HEX_WORD, FORMAT_HEX_BYTE, FORMAT_PUSH_VALUE, FORMAT_PUSH_VARIABLE,
; FORMAT_TOKENS, FORMAT_END: FORMAT_TEXT's codes 1, 2, 6, 3, 4, 5 and 0.
FORMAT_SYMBOL_NAME:	call	FORMAT_POP
	push	si
	call	COPY_SYMBOL_NAME
	pop	si
	jmp	FORMAT_TEXT_NEXT
FORMAT_HEX_WORD:	call	FORMAT_POP
	call	PUT_HEX_WORD
	jmp	FORMAT_TEXT_NEXT
FORMAT_HEX_BYTE:	call	FORMAT_POP
	call	PUT_BYTE_HEX
	jmp	FORMAT_TEXT_NEXT
FORMAT_PUSH_VALUE:	lodsw
	call	FORMAT_PUSH
	jmp	FORMAT_TEXT_NEXT
FORMAT_PUSH_VARIABLE:	lodsw
	mov	bx, ax
	mov	ax, word ptr [bx]
	call	FORMAT_PUSH
	jmp	FORMAT_TEXT_NEXT
FORMAT_TOKENS:	push	si
	call	FORMAT_POP
	push	ax
	call	FORMAT_POP
	mov	si, ax
	pop	bx
	call	COPY_TOKENS_TEXT
	pop	si
	jmp	FORMAT_TEXT_NEXT
FORMAT_END:	ret
; FORMAT_PUSH, FORMAT_POP: AX pushed on FORMAT_TEXT's stack, or popped from it.
FORMAT_PUSH:	mov	bx, word ptr ds:[FORMAT_STACK_PTR]
	mov	word ptr [bx], ax
	add	word ptr ds:[FORMAT_STACK_PTR], 2
	ret
FORMAT_POP:	sub	word ptr ds:[FORMAT_STACK_PTR], 2
	mov	bx, word ptr ds:[FORMAT_STACK_PTR]
	mov	ax, word ptr [bx]
	ret
CODE0	ends
	end
