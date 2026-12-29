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
CODE0	segment byte public 'CODE'
CODE0	ends
DATA	segment byte public 'DATA'
DATA	ends
BSS	segment byte public 'BSS'
BSS	ends
DGROUP	group	DATA,BSS
; what this module gives the others
	public	SYMTAB_MEMBER_LINE_STUB, SYMTAB_FIELD_LINE_STUB, XREF_NOTE_NAME_STUB, TYPE_SIZE
	public	SYMBOL_LENGTH, SYMBOL_SIZE, SYMBOL_MASK, SYMBOL_WIDTH, MARK_PUBLICDLL, MARK_PUBLIC
	public	MARK_REFERENCED, ADD_OBJ_PUBLIC, ADD_OBJ_PUBLICDLL, ADD_OBJ_PUBLIC_REF, FOR_EACH_PUBLIC
	public	FOR_EACH_REFERENCED, RESET_DATA_CHAINS, END_PASS_DATA_CHAINS, FOR_EACH_SYMBOL
	public	FIND_SYMBOL_OR_NUMBER, ADD_DIGIT_NAME, FIND_OR_ADD_SYMBOL, LOAD_KEYWORDS, FIND_KEYWORDS
	public	SET_SYMBOL_DEBUG_TYPE, SYMBOL_NAME, SYMBOL_NAME_TEXT, SYMBOL_KIND, DEBUG_TYPE, DEBUG_PROC_TYPE
	public	DEBUG_TYPE_FAR, DEBUG_NEAR_PTR_TYPE, DEBUG_FAR_PTR_TYPE, DEBUG_NEAR32_PTR_TYPE
	public	DEBUG_FAR32_PTR_TYPE, NOTE_UNDEFINED_REF, NOTE_UNDEFINED_VALUE, NOT_A_NAME
	public	LINE_END_OR_DIGIT_NAME, NAME_SYMBOL, GLOBAL_WAS_USED, IS_FAR_PROC, MARK_SEGMENT_USED
	public	SEGMENT_USED, SEGMENT_BYTE_ALIGNED, SEGMENT_WORD_ALIGNED, SEGMENT_DWORD_ALIGNED
	public	SEGMENT_PARA_ALIGNED, IS_EXTERNAL_SYMBOL, SEGMENT_USE32_FLAG, IS_SEGMENT, IS_ADDRESS_SYMBOL
	public	IS_DEFINED_BODY, IS_SCOPED_SYMBOL, IS_RESERVED_WORD, IS_REGISTER_SYMBOL, IS_RECORD
	public	IS_TEXT_OR_ALIAS, IS_TEXT_MACRO, IS_RECORD_OR_STRUC, IS_MACRO_WITH_BODY, MAKE_GLOBAL
	public	GLOBAL_TYPE, CHECK_MACRO_NAME, NEW_REPEAT_BLOCK, FREE_PARAGRAPH, DEFINE_MACRO_SYMBOL
	public	DEFINE_MACRO_WITH_BODY, ADD_MACRO_ARG, ADD_MACRO_LOCAL, MACRO_STORE_LINE
	public	CHECK_STRUC_MEMBER_NAME, DEFINE_STRUC_MEMBER, STRUC_MEMBER_FIELDS, CHECK_FIELD_NAME
	public	DEFINE_FIELD_SYMBOL, RECORD_FIELD_SHIFT, CHECK_RECORD_NAME, DEFINE_WHOLE_RECORD
	public	SET_RECORD_WIDTH, RECORD_DEFAULT_VALUE, RECORD_TYPE_INFO, CHECK_STRUC_NAME, STRUC_TYPE_ITEM
	public	STRUC_DATA_ITEM, ADD_RECORD_FIELD, ADD_STRUC_MEMBER, FIND_STRUC_MEMBER
	public	FOR_EACH_STRUC_MEMBER, FOR_EACH_RECORD_FIELD, CHECK_PLACE_LABEL_NAME, DEFINE_PLACE_LABEL
	public	LABEL_DEFINED_HERE, CHECK_LABEL_NAME, DEFINE_COMM_SYMBOL, DEFINE_EXTRN_LABEL, DEFINE_HERE
	public	SET_SYMBOL_SIZE_LENGTH, LABEL_LOCATION, SYMBOL_SEGMENT, CHECK_GROUP_NAME
	public	DEFINE_GROUP_SYMBOL, CHECK_SEGMENT_NAME, DEFINE_SEGMENT, ADD_TO_GROUP, SEGMENT_FRAME_SYMBOL
	public	OUTERMOST_SEGMENT, SEGMENT_FRAME, SEGMENT_FIELDS, SEGMENT_AND_GROUP, SEGMENT_SAVE_LOCATION
	public	SEGMENT_LOCATION, CHECK_EXTERN_NAME, DEFINE_EXTERN_SYMBOL, CHECK_EQUATE_NAME
	public	DEFINE_NUMERIC_EQUATE, LOAD_EQUATE_VALUE, CHECK_ALIAS_NAME, DEFINE_EQU, ALIAS_TARGET
	public	CHECK_TEXT_NAME, STORE_TEXT_MACRO, DEFINE_TEXT_SYMBOL, TEXT_MACRO_VALUE, CHECK_REGISTER_NAME
	public	DEFINE_SEGREG_ASSUME, SYMBOL_CURRENT_VALUE, CHECK_NUMERIC_EQUATE_NAME, DEFINE_EQUALS_VALUE
	public	SYMBOL_OBJ_ITEM, SYMBOL_DATA
; routines of the other modules
	extrn	CHECK_RESERVED_WORD:near, CLEAR_VALUE_SYMBOL:near, CS_ASSUMED_SEGMENT:near
	extrn	ERROR_REPORT:near, ERROR_SYMBOL_KIND:near, FAR32_PTR_TYPE:near, FAR_PTR_TYPE:near
	extrn	HASH_LOOKUP:near, LOAD_VALUE:near, MUL_CHECKED:near, NEAR32_PTR_TYPE:near
	extrn	NEAR_PTR_TYPE:near, NEW_SYMBOL:near, NEXT_TOKEN:near, NOTE_PASS_DEPENDENT:near
	extrn	NOTE_STRUC_DEBUG_NAME:near, PUBLICDLL_SYMBOL_ITEM:near, PUBLIC_SYMBOL_ITEM:near
	extrn	REFERENCED_SYMBOL_ITEM:near, REGISTER_INDEX:near, SAME_VALUE:near, STORE_VALUE:near
	extrn	STORE_VALUE_INDIRECT:near, STRUCTURE_SIZE:near, STRUCTURE_TYPE:near, VALUE_SYMBOL:near
	extrn	ADDRESS_HANDLE:far, ALLOC_BLOCK:far, ALLOC_HANDLE:far, COMPARE_SOURCE_POSITIONS:far
	extrn	FAR_FREE_OBJ_CHILDREN:far, FREE_BLOCK:far, FREE_HANDLE:far, GROUP_ADD_SEGMENT:far
	extrn	HANDLE_ADDRESS:far, NEW_DATA_ENTRY:far, NEW_OBJ_COMM:far, NEW_OBJ_EXTERN:far
	extrn	NEW_OBJ_FAR32_PTR_TYPE:far, NEW_OBJ_FAR_PTR_TYPE:far, NEW_OBJ_GROUP:far
	extrn	NEW_OBJ_NEAR32_PTR_TYPE:far, NEW_OBJ_NEAR_PTR_TYPE:far, NEW_OBJ_PUBLIC:far
	extrn	NEW_OBJ_PUBLICDLL:far, NEW_OBJ_PUBLIC_REF:far, NEW_OBJ_RECORD_FIELD:far, NEW_OBJ_SEGMENT:far
	extrn	NEW_OBJ_STRUC_TYPE:far, NEW_TYPE_INDEXES:far, SYMTAB_FIELD_LINE:far, SYMTAB_MEMBER_LINE:far
	extrn	XREF_NOTE_NAME:far
; the variables and tables of DATA.ASM this module uses
	extrn	CURRENT_SEGMENT:abs, DEBUG_PASCAL_PROC_TYPE_INDEXES:abs, DEBUG_PROC_TYPE_INDEXES:abs
	extrn	DEBUG_TYPE_INDEXES:abs, FAR32_PTR_TYPE_CACHE:abs, FAR_PTR_TYPE_CACHE:abs
	extrn	FOR_EACH_SYMBOL_ROUTINE:abs, HASH_TABLE_SEG:abs, HASH_TABLE_SLOTS:abs, LEXER_FLAGS:abs
	extrn	LINE_FULLY_TOKENIZED:abs, LINE_SCAN_POS:abs, LINE_SOURCE:abs, LOCATION_COUNTER:abs
	extrn	MODEL_AND_LANGUAGE:abs, MODE_FLAGS:abs, NEAR32_PTR_TYPE_CACHE:abs, NEAR_PTR_TYPE_CACHE:abs
	extrn	OPTION_FLAGS:abs, PASS_FLAGS:abs, PROC_LANGUAGE_FLAGS:abs, SCOPE_START_LINE:abs
	extrn	SCOPE_START_SOURCE:abs, SOURCE_LINE_NUMBER:abs, SYMBOL_DATA_POOL_LEFT:abs
	extrn	SYMBOL_DATA_POOL_NEXT:abs, SYMBOL_POOL_LEFT:abs, SYMBOL_POOL_NEXT:abs, TOKENS_END:abs
	extrn	TOKEN_TABLE:abs, TYPE_SIZE_TABLE:abs
CODE0	segment byte public 'CODE'
	assume	cs:CODE0
; SYMTAB_MEMBER_LINE_STUB, SYMTAB_FIELD_LINE_STUB, XREF_NOTE_NAME_STUB: near stubs calling the far
; routines, for FAR_FOR_EACH_STRUC_MEMBER, FAR_FOR_EACH_RECORD_FIELD and FAR_FOR_EACH_SYMBOL, which
; call SI with CS = CODE0.
SYMTAB_MEMBER_LINE_STUB	equ	$	; equ $, not a label, to keep the @@ scope
	call	far ptr SYMTAB_MEMBER_LINE
	ret
SYMTAB_FIELD_LINE_STUB	equ	$	; equ $, not a label, to keep the @@ scope
	call	far ptr SYMTAB_FIELD_LINE
	ret
XREF_NOTE_NAME_STUB	equ	$	; equ $, not a label, to keep the @@ scope
	call	far ptr XREF_NOTE_NAME
	ret
; TYPE_SIZE: DX:AX = the size of the type BL (its low 4 bits; TYPE_SIZE_TABLE), or for a
; structure type (0Ah) the size of the structure CX.
TYPE_SIZE:	and	bl, 0Fh
	cmp	bl, 0Ah
	je	@@1
	xor	bh, bh
	mov	al, byte ptr [bx+TYPE_SIZE_TABLE]
	xor	ah, ah
	xor	dx, dx
	ret
@@1:	push	es
	push	si
	mov	es, cx
	call	STRUC_DATA_ITEM
	call	STRUCTURE_SIZE
	pop	si
	pop	es
	ret
; SYMBOL_LENGTH, SYMBOL_SIZE: DX:AX = LENGTH's and SIZE's value for the symbol ES. LENGTH: a
; label's or member's element count (LABEL_LENGTH), 1 for other kinds; zero flag (BL 0) for an
; undefined symbol, which is marked used (UNDEF_FLAGS 80h). SIZE: the size of its type times its
; LENGTH (in Ideal mode, MODEF_IDEAL, a data label's or member's LABEL_SIZE, 0 for a code
; label), a structure's size, a segment's current size (LOCATION_COUNTER or SEG_LOCATION); 0 for
; other kinds. SIZE gives zero flag, DX:AX not set, for an undefined symbol (not marked) and for
; kind 10h; in MASM mode its 0 for other kinds also comes with zero flag (SYMBOL_SIZE (*1)), so
; SIZE_OF_SYMBOL takes it as undefined.
SYMBOL_LENGTH:	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_MASK
	je	@@2
	test	bl, KIND_LABEL
	jne	@@1
	cmp	bl, KIND_MEMBER
	je	@@1
	xor	dx, dx
	mov	ax, 1
	and	ax, ax
	ret
@@1:	and	bl, bl
	mov	ax, word ptr es:[LABEL_LENGTH]
	mov	dx, word ptr es:[LABEL_LENGTH_HIGH]
	ret
@@2:	or	byte ptr es:[UNDEF_FLAGS], 80h
	and	bl, bl
	ret
SYMBOL_SIZE:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@7
	mov	cx, word ptr es:[LABEL_TYPE]
	mov	bl, byte ptr es:[SYM_KIND]
	test	bl, KIND_LABEL
	jne	@@5
	and	bl, KIND_MASK
	je	@@6
	cmp	bl, KIND_NEW_SEGMENT
	je	@@6
	cmp	bl, KIND_STRUCTURE
	je	@@4
	cmp	bl, KIND_MEMBER
	je	@@1
	cmp	bl, KIND_SEGMENT
	je	@@2
	xor	ax, ax	; (*1)
	xor	dx, dx
	ret
@@1:	mov	bl, byte ptr es:[MEMBER_KIND]
	mov	cx, word ptr es:[MEMBER_TYPE]
	jmp	short @@5
@@2:	mov	ax, es
	cmp	ax, word ptr ds:[CURRENT_SEGMENT]
	jne	@@3
	and	bl, bl
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	ret
@@3:	and	bl, bl
	mov	ax, word ptr es:[SEG_LOCATION]
	mov	dx, word ptr es:[SEG_LOCATION_HIGH]
	ret
@@4:	mov	cx, es
	mov	bl, 0Ah
@@5:	call	TYPE_SIZE
	push	ax
	push	dx
	call	SYMBOL_LENGTH
	pop	di
	pop	cx
	mov	bx, ax
	call	MUL_CHECKED
	mov	ax, word ptr [bx]
	mov	dx, word ptr [bx+2]
	xor	bl, bl
	dec	bl
@@6:	ret
@@7:	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_MASK
	je	@@6
	cmp	bl, KIND_NEW_SEGMENT
	je	@@6
	test	bl, KIND_LABEL
	jne	@@10
	cmp	bl, KIND_MEMBER
	je	@@9
	cmp	bl, KIND_SEGMENT
	je	@@2
	cmp	bl, KIND_STRUCTURE
	je	@@8
	xor	dx, dx
	xor	ax, ax
	xor	bl, bl
	dec	bl
	ret
@@8:	mov	cx, es
	mov	bl, 0Ah
	call	TYPE_SIZE
	and	bl, bl
	ret
@@9:	and	bl, bl
	mov	ax, word ptr es:[LABEL_SIZE]
	mov	dx, word ptr es:[LABEL_SIZE_HIGH]
	ret
@@10:	and	bl, 0Fh
	je	@@9
	cmp	bl, 7
	jb	@@9
	cmp	bl, 0Ah
	je	@@9
	mov	ax, 0
	mov	dx, ax
	ret
; SYMBOL_MASK, SYMBOL_WIDTH: DX:AX = the mask or width of the symbol ES: a record (kind 0Dh) or
; a record field (0Ah); anything else is "Symbol has no width or mask", and 0.
SYMBOL_MASK:	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_MASK
	je	@@7
	cmp	bl, KIND_RECORD
	je	@@1
	cmp	bl, KIND_RECORD_FIELD
	je	@@2
	mov	cx, E_SYMBOL_HAS_NO_WIDTH+ERRF_SYMBOL
	mov	di, es
	call	ERROR_REPORT
	xor	ax, ax
	mov	dx, ax
	jmp	short @@6
@@1:	push	es
	call	SYMBOL_DATA
	mov	es, ax
	mov	cx, word ptr es:[REC_WIDTH]
	pop	es
	xor	bl, bl
	jmp	short @@3
@@2:	mov	cl, byte ptr es:[FIELD_WIDTH]
	xor	ch, ch
	push	es
	mov	es, word ptr es:[FIELD_RECORD]
	mov	bl, byte ptr es:[REC_WIDTH]
	pop	es
	sub	bl, byte ptr es:[FIELD_WIDTH]
	sub	bl, byte ptr es:[FIELD_START]
@@3:	xor	ax, ax
	xor	dx, dx
	jcxz	@@6
@@4:	stc
	rcl	ax, 1
	rcl	dx, 1
	loop	@@4
	and	bl, bl
	je	@@6
@@5:	shl	ax, 1
	rcl	dx, 1
	dec	bl
	jne	@@5
@@6:	xor	bl, bl
	dec	bl
@@7:	ret
SYMBOL_WIDTH:	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_MASK
	je	@@4
	cmp	bl, KIND_RECORD
	je	@@1
	cmp	bl, KIND_RECORD_FIELD
	je	@@2
	mov	cx, E_SYMBOL_HAS_NO_WIDTH+ERRF_SYMBOL
	mov	di, es
	call	ERROR_REPORT
	xor	ax, ax
	mov	dx, ax
	jmp	short @@3
@@1:	push	es
	call	SYMBOL_DATA
	mov	es, ax
	mov	ax, word ptr es:[REC_WIDTH]
	pop	es
	xor	dx, dx
	jmp	short @@3
@@2:	mov	al, byte ptr es:[FIELD_WIDTH]
	xor	ah, ah
	xor	dx, dx
@@3:	xor	bl, bl
	dec	bl
@@4:	ret
; MARK_PUBLICDLL: flag the symbol ES public for a DLL (SYM_DEBUG_TYPE, SYMN_PUBLICDLL), then public
; (into MARK_PUBLIC).
MARK_PUBLICDLL:	or	word ptr es:[SYM_DEBUG_TYPE], SYMN_PUBLICDLL
; MARK_PUBLIC, MARK_PUBLICDLL, MARK_REFERENCED: flag the symbol ES public (SYM_KIND, SYMF_PUBLIC),
; public for a DLL (SYMN_PUBLICDLL in SYM_DEBUG_TYPE too), or referenced by a fixup
; (SYMN_REFERENCED).
MARK_PUBLIC:	or	byte ptr es:[SYM_KIND], SYMF_PUBLIC
	ret
MARK_REFERENCED:	or	word ptr es:[SYM_DEBUG_TYPE], SYMN_REFERENCED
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
	mov	ax, word ptr es:[SYM_NAME_HANDLE]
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
; OBJ_PUBLIC_CALLBACK, OBJ_REFERENCED_CALLBACK, RESET_DATA_CALLBACK, END_PASS_DATA_CALLBACK:
; ASSEMBLE's per-symbol routines (called by FOR_EACH_SYMBOL with the symbol in AX): a public
; symbol's PUBDEF (or PUBLICDLL, SYM_DEBUG_TYPE 4000h) object item; the object item of a symbol a
; fixup refers to (SYM_DEBUG_TYPE 2000h) that is neither public nor an external label (SYM_KIND 90h
; clear); and, before another pass or at a pass's end, SYM_DATA_BLOCK cleared for the kinds that
; have a data block (1, 2, 3, 7, 8, 0Dh, 0Eh), so that SYMBOL_DATA starts the chain again in the
; next pass. END_PASS_DATA_CALLBACK first, for an = equate (kind 8) whose value's symbol is the
; equate itself, clears that symbol (CLEAR_VALUE_SYMBOL) and calls NOTE_PASS_DEPENDENT.
OBJ_PUBLIC_CALLBACK:	mov	es, ax
	test	byte ptr es:[SYM_KIND], SYMF_PUBLIC
	jne	@@1
	ret
@@1:	mov	dx, ax
	mov	ax, word ptr es:[SYM_TOKEN]
	test	word ptr es:[SYM_DEBUG_TYPE], SYMN_PUBLICDLL
	jne	@@2
	jmp	PUBLIC_SYMBOL_ITEM
@@2:	jmp	PUBLICDLL_SYMBOL_ITEM
; FOR_EACH_REFERENCED: with OPTF_OVERLAY_CODE, FOR_EACH_SYMBOL's walk with OBJ_REFERENCED_CALLBACK:
; the object items of the symbols fixups refer to; after the last pass, next to
; FOR_EACH_PUBLIC.
FOR_EACH_REFERENCED:	test	word ptr ds:[OPTION_FLAGS], OPTF_OVERLAY_CODE
	je	FOR_EACH_REFERENCED_RET
	mov	si, offset OBJ_REFERENCED_CALLBACK
	jmp	FOR_EACH_SYMBOL
OBJ_REFERENCED_CALLBACK:	mov	es, ax
	test	byte ptr es:[SYM_KIND], SYMF_PUBLIC+KIND_LABEL_EXTERNAL
	jne	FOR_EACH_REFERENCED_RET
	test	word ptr es:[SYM_DEBUG_TYPE], SYMN_REFERENCED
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
RESET_DATA_CALLBACK:	mov	es, ax
	mov	al, byte ptr es:[SYM_KIND]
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
END_PASS_DATA_CALLBACK:	mov	es, ax
	mov	dx, ax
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
	xor	bx, bx
	mov	cx, word ptr ds:[HASH_TABLE_SLOTS]
@@1:	mov	ax, word ptr es:[bx]
	and	ax, ax
	jne	@@3
@@2:	inc	bx
	inc	bx
	loop	@@1
	ret
@@3:	push	bx
	push	cx
	call	word ptr ds:[FOR_EACH_SYMBOL_ROUTINE]
	pop	cx
	pop	bx
	mov	es, word ptr ds:[HASH_TABLE_SEG]
	jmp	@@2
; FIND_SYMBOL_OR_NUMBER: FIND_OR_ADD_SYMBOL, or a name starting with a digit as kind 0Bh.
FIND_SYMBOL_OR_NUMBER:	mov	al, byte ptr [bx]
	cmp	al, '0'
	jb	FIND_OR_ADD_SYMBOL
	cmp	al, '9'
	ja	FIND_OR_ADD_SYMBOL
; ADD_DIGIT_NAME: FIND_OR_ADD_SYMBOL, the symbol made of kind 0Bh.
ADD_DIGIT_NAME:	call	FIND_OR_ADD_SYMBOL
	mov	ax, dx
	mov	es, ax
	mov	byte ptr es:[SYM_KIND], KIND_DIGIT_NAME
	ret
; FIND_OR_ADD_SYMBOL: DX = ES = the symbol of the name at BX (CX bytes), made when new (global
; scope, a block from SYMBOL_POOL_ALLOC); AX its token (SYM_TOKEN: for a new one the symbol
; itself, but when case matters, OPTF_CASE_ALL, the symbol of the name's upper-case spelling
; when there is one; see NEW_SYMBOL).
FIND_OR_ADD_SYMBOL:	push	si
	call	HASH_LOOKUP
	jb	@@1
	mov	dx, word ptr es:[bp]
	mov	es, dx
	mov	ax, word ptr es:[SYM_TOKEN]
	pop	si
	ret
@@1:	call	@@2
	xor	dx, dx
	call	NEW_SYMBOL
	pop	si
	ret
; SYMBOL_POOL_ALLOC: AX = a new 2-paragraph block from the symbol block pool (a new pool of up to
; 200h paragraphs from ALLOC_BLOCK when it is empty): a new symbol's block (FIND_OR_ADD_SYMBOL)
; and the instance blocks of kind 0Fh labels (DEFINE_PLACE_LABEL); LEX_LOOKUP has the same code
; inline.
SYMBOL_POOL_ALLOC	label	near
@@2:	cmp	word ptr ds:[SYMBOL_POOL_LEFT], 0
	jne	@@3
	mov	ax, 2
	mov	cx, 200h
	call	far ptr ALLOC_BLOCK
	mov	word ptr ds:[SYMBOL_POOL_LEFT], cx
	mov	word ptr ds:[SYMBOL_POOL_NEXT], ax
@@3:	mov	ax, word ptr ds:[SYMBOL_POOL_NEXT]
	add	word ptr ds:[SYMBOL_POOL_NEXT], 2
	sub	word ptr ds:[SYMBOL_POOL_LEFT], 2
	ret
; LOAD_KEYWORDS: make a symbol for each of the CX counted names at BX, marked as reserved (40h),
; in a block of 2 paragraphs each; AX = the first symbol's segment, so a keyword's number is
; its distance from there.
LOAD_KEYWORDS:	mov	ax, cx
	shl	ax, 1
	push	cx
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	pop	cx
	push	ax
@@1:	push	cx
	push	bx
	mov	cl, byte ptr [bx]
	xor	ch, ch
	inc	bx
	push	ax
	call	HASH_LOOKUP
@@2:	jae	@@2
	pop	ax
	call	NEW_SYMBOL
	mov	es, ax
	or	byte ptr es:[SYM_KIND], SYMF_RESERVED
	add	ax, 2
	pop	bx
	mov	cl, byte ptr [bx]
	xor	ch, ch
	inc	bx
	add	bx, cx
	pop	cx
	loop	@@1
	pop	ax
	ret
; FIND_KEYWORDS: the symbols of the CX counted names at BX, into the word table at DI (a name
; with 80h in its count is a number instead); AL's 40h bit marks each as reserved.
FIND_KEYWORDS:	and	al, 40h
@@1:	push	cx
	push	di
	mov	cl, byte ptr [bx]
	inc	bx
	xor	ch, ch
	test	cl, 80h
	je	@@2
	and	cl, 7Fh
	mov	dl, byte ptr [bx]
	xor	dh, dh
	jmp	short @@3
@@2:	push	bx
	push	cx
	push	ax
	call	FIND_OR_ADD_SYMBOL
	mov	es, dx
	pop	ax
	pop	cx
	pop	bx
	or	byte ptr es:[SYM_KIND], al
@@3:	add	bx, cx
	pop	di
	pop	cx
	mov	word ptr [di], dx
	inc	di
	inc	di
	loop	@@1
	ret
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
; SYMBOL_NAME_TEXT: the symbol ES's name as stored (its handle +4 made an address, CX its length).
SYMBOL_NAME_TEXT:	mov	cl, byte ptr es:[SYM_DEBUG_TYPE+1]
	rol	cl, 1
	and	cx, 1
	add	cl, byte ptr es:[SYM_NAME_LENGTH]
	mov	ax, word ptr es:[SYM_NAME_HANDLE]
	call	far ptr HANDLE_ADDRESS
	ret
; SYMBOL_KIND: ES = the symbol AX, AL its kind byte, DI its word at +1Ch (a label's, member's or
; GLOBAL name's type; a segment's defining source record).
SYMBOL_KIND:	mov	es, ax
	mov	al, byte ptr es:[SYM_KIND]
	mov	di, word ptr es:[LABEL_TYPE]
	ret
; DEBUG_TYPE, DEBUG_NEAR_PTR_TYPE, DEBUG_FAR_PTR_TYPE, DEBUG_NEAR32_PTR_TYPE,
; DEBUG_FAR32_PTR_TYPE: with debug information (/zi), BX = the type index of the type BL (AX the
; structure for a structure type), or of a near, far, near 32-bit or far 48-bit pointer to it
; (made the first time it is asked for); 0 without.
DEBUG_TYPE:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@2
@@1:	xor	bx, bx
	ret
@@2:	test	bl, 20h
	je	@@1
	and	bx, 0Fh
	cmp	bx, 0Ah
	je	DEBUG_STRUC_TYPE
	shl	bx, 1
	mov	bx, word ptr [bx+DEBUG_TYPE_INDEXES]
	ret
; DEBUG_STRUC_TYPE: the type index of the structure AX.
DEBUG_STRUC_TYPE:	push	es
	push	si
	mov	es, ax
	call	STRUC_DATA_ITEM
	call	STRUCTURE_TYPE
	pop	si
	pop	es
	ret
; DEBUG_PROC_TYPE, DEBUG_TYPE_FAR: DEBUG_TYPE for a procedure's label, through the table
; DEBUG_PROC_TYPE_INDEXES, or DEBUG_PASCAL_PROC_TYPE_INDEXES when the procedure's language pops its
; arguments (PROCF_CALLEE_POPS); DEBUG_TYPE_FAR the same with bit 12 set, which the label code
; (NOTE_PROC_LABEL (*1)) uses for a procedure with arguments or locals under PROCF_LANGUAGE_GIVEN.
DEBUG_PROC_TYPE:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@2
@@1:	xor	bx, bx
	ret
@@2:	test	bl, 20h
	je	@@1
	and	bx, 0Fh
	cmp	bx, 0Ah
	je	DEBUG_STRUC_TYPE
	shl	bx, 1
	mov	di, DEBUG_PROC_TYPE_INDEXES
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_CALLEE_POPS
	je	@@3
	mov	di, DEBUG_PASCAL_PROC_TYPE_INDEXES
@@3:	mov	bx, word ptr [bx+di]
	ret
DEBUG_TYPE_FAR:	call	DEBUG_PROC_TYPE
	or	bx, 1000h
	ret
DEBUG_NEAR_PTR_TYPE:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@1
	xor	bx, bx
	ret
@@1:	xor	di, di
	test	bl, 20h
	je	@@2
	mov	di, bx
	and	di, 0Fh
	cmp	di, 0Ah
	je	@@4
	shl	di, 1
@@2:	mov	cx, word ptr [di+NEAR_PTR_TYPE_CACHE]
	jcxz	@@3
	mov	bx, cx
	ret
@@3:	push	si
	push	di
	mov	bx, word ptr [di+DEBUG_TYPE_INDEXES]
	call	far ptr NEW_OBJ_NEAR_PTR_TYPE
	pop	di
	mov	word ptr [di+NEAR_PTR_TYPE_CACHE], bx
	pop	si
	ret
@@4:	push	si
	mov	es, ax
	call	STRUC_DATA_ITEM
	call	NEAR_PTR_TYPE
	pop	si
	ret
; DEBUG_FAR_PTR_TYPE: with /zi, BX = the type index of a far pointer to the type BL (made once,
; cached in
; FAR_PTR_TYPE_CACHE; a structure's through FAR_PTR_TYPE); 0 without.
DEBUG_FAR_PTR_TYPE:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@1
	xor	bx, bx
	ret
@@1:	xor	di, di
	test	bl, 20h
	je	@@2
	mov	di, bx
	and	di, 0Fh
	cmp	di, 0Ah
	je	@@4
	shl	di, 1
@@2:	mov	cx, word ptr [di+FAR_PTR_TYPE_CACHE]
	jcxz	@@3
	mov	bx, cx
	ret
@@3:	push	si
	push	di
	mov	bx, word ptr [di+DEBUG_TYPE_INDEXES]
	call	far ptr NEW_OBJ_FAR_PTR_TYPE
	pop	di
	mov	word ptr [di+FAR_PTR_TYPE_CACHE], bx
	pop	si
	ret
@@4:	push	si
	mov	es, ax
	call	STRUC_DATA_ITEM
	call	FAR_PTR_TYPE
	pop	si
	ret
; DEBUG_NEAR32_PTR_TYPE: with /zi, BX = the type index of a near 32-bit pointer to the type BL (made
; once, cached in
; NEAR32_PTR_TYPE_CACHE; a structure's through NEAR32_PTR_TYPE); 0 without.
DEBUG_NEAR32_PTR_TYPE:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@1
	xor	bx, bx
	ret
@@1:	xor	di, di
	test	bl, 20h
	je	@@2
	mov	di, bx
	and	di, 0Fh
	cmp	di, 0Ah
	je	@@4
	shl	di, 1
@@2:	mov	cx, word ptr [di+NEAR32_PTR_TYPE_CACHE]
	jcxz	@@3
	mov	bx, cx
	ret
@@3:	push	si
	push	di
	mov	bx, word ptr [di+DEBUG_TYPE_INDEXES]
	call	far ptr NEW_OBJ_NEAR32_PTR_TYPE
	pop	di
	mov	word ptr [di+NEAR32_PTR_TYPE_CACHE], bx
	pop	si
	ret
@@4:	push	si
	mov	es, ax
	call	STRUC_DATA_ITEM
	call	NEAR32_PTR_TYPE
	pop	si
	ret
; DEBUG_FAR32_PTR_TYPE: with /zi, BX = the type index of a far 48-bit pointer to the type BL (made
; once, cached in
; FAR32_PTR_TYPE_CACHE; a structure's through FAR32_PTR_TYPE); 0 without.
DEBUG_FAR32_PTR_TYPE:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@4
	xor	bx, bx
	ret
@@4:	xor	di, di
	test	bl, 20h
	je	@@1
	mov	di, bx
	and	di, 0Fh
	cmp	di, 0Ah
	je	@@3
	shl	di, 1
@@1:	mov	cx, word ptr [di+FAR32_PTR_TYPE_CACHE]
	jcxz	@@2
	mov	bx, cx
	ret
@@2:	push	si
	push	di
	mov	bx, word ptr [di+DEBUG_TYPE_INDEXES]
	call	far ptr NEW_OBJ_FAR32_PTR_TYPE
	pop	di
	mov	word ptr [di+FAR32_PTR_TYPE_CACHE], bx
	pop	si
	ret
@@3:	push	si
	mov	es, ax
	call	STRUC_DATA_ITEM
	call	FAR32_PTR_TYPE
	pop	si
	ret
; NOTE_UNDEFINED_REF, NOTE_UNDEFINED_REF_UNUSED, NOTE_UNDEFINED_VALUE: an undefined symbol's
; reference flags (+10h) given 0Ah, 6 or 1 (how it was used), if it is still undefined.
NOTE_UNDEFINED_REF:	test	byte ptr es:[SYM_KIND], KIND_MASK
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
	mov	es, ax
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
; IS_FAR_PROC: zero flag when the symbol AX is a far label (KIND_LABEL+TC_FAR); asked of the open
; procedure (SET_CURRENT_PROC). AX kept, BP used.
IS_FAR_PROC:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_LABEL+TC_FAR
	mov	ax, ds
	mov	ds, bp
	ret
; MARK_SEGMENT_USED, SEGMENT_USED: a segment's has-code flag (+19h): set, and tested.
MARK_SEGMENT_USED:	mov	byte ptr es:[SEG_USED], 1
	ret
SEGMENT_USED:	cmp	byte ptr es:[SEG_USED], 0
	ret
; SEGMENT_BYTE_ALIGNED, SEGMENT_WORD_ALIGNED, SEGMENT_DWORD_ALIGNED, SEGMENT_PARA_ALIGNED: zero
; flag when the segment ES's alignment (+18h, as in SEGDEF: 0 absolute, 20h byte, 40h word, A0h
; dword, 60h para) is no coarser than byte, word, dword or paragraph.
SEGMENT_BYTE_ALIGNED:	mov	al, byte ptr es:[SEG_ATTR]
	and	al, SEGF_ALIGN
	cmp	al, SEGA_BYTE
	ret
SEGMENT_WORD_ALIGNED:	mov	al, byte ptr es:[SEG_ATTR]
	and	al, SEGF_ALIGN
	cmp	al, SEGA_BYTE
	je	@@1
	cmp	al, SEGA_WORD
@@1:	ret
SEGMENT_DWORD_ALIGNED:	mov	al, byte ptr es:[SEG_ATTR]
	and	al, SEGF_ALIGN
	cmp	al, SEGA_BYTE
	je	@@1
	cmp	al, SEGA_WORD
	je	@@1
	cmp	al, SEGA_DWORD
@@1:	ret
SEGMENT_PARA_ALIGNED:	mov	al, byte ptr es:[SEG_ATTR]
	and	al, SEGF_ALIGN
	je	@@1
	cmp	al, SEGA_BYTE
	je	@@1
	cmp	al, SEGA_WORD
	je	@@1
	cmp	al, SEGA_DWORD
	je	@@1
	cmp	al, SEGA_PARA
@@1:	ret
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
; SEGMENT_USE32_FLAG: zero flag clear when the segment AX is USE32.
SEGMENT_USE32_FLAG:	mov	bp, ds
	mov	ds, ax
	test	byte ptr ds:[SEG_ATTR], SEGF_USE32
	mov	ds, bp
	ret
; IS_SEGMENT, IS_TEXT_MACRO, IS_RECORD_OR_STRUC: zero flag when the symbol AX is a segment (kind
; 5), a text macro (1), or a record or structure (0Dh, 3).
IS_SEGMENT:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_SEGMENT
	mov	ax, ds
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
	test	word ptr ss:[MODE_FLAGS], MODEF_IDEAL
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
; label, or a text macro, macro, structure, register, = equate or alias whose data block is
; defined (DATA_FLAGS bit 0), or any other kind but 0Bh and 10h; an undefined symbol gives zero
; flag and gets UNDEF_FLAGS 1 (bit 0, as NOTE_UNDEFINED_VALUE gives it). AX and ES kept.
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
	cmp	al, KIND_TEXT_MACRO
	je	@@1
	cmp	al, KIND_ALIAS
	je	@@1
	cmp	al, KIND_EQUATE
	jne	@@4
@@1:	push	bx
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
	push	es
	mov	es, ax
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
	test	byte ptr ds:[SYM_KIND], SYMF_RESERVED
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
; IS_RECORD: zero flag when the symbol AX is a record (kind 0Dh).
IS_RECORD:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_RECORD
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
; IS_TEXT_MACRO: zero flag when the symbol AX is a text macro (kind 1).
IS_TEXT_MACRO:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_TEXT_MACRO
	mov	ax, ds
	mov	ds, bp
	ret
; IS_RECORD_OR_STRUC: zero flag when the symbol AX is a record (kind 0Dh) or a structure (kind 3).
IS_RECORD_OR_STRUC:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_RECORD
	je	@@1
	cmp	al, KIND_STRUCTURE
@@1:	mov	ax, ds
	mov	ds, bp
	ret
; a routine without a label that nothing reaches: zero flag when the symbol AX is a structure's
; member (KIND_MEMBER), in the form of the IS_ routines above
	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_MEMBER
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
	mov	es, ax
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
; CHECK_MACRO_NAME, CHECK_FIELD_NAME, CHECK_RECORD_NAME, CHECK_STRUC_NAME: a name being declared
; must be new or already of that kind: macro (2), record field (0Ah), record (0Dh), structure (3);
; else ERROR_SYMBOL_KIND. A new name that is a reserved word only gets the warning of
; CHECK_RESERVED_WORD. (Segments are kind 5, groups 6.)
CHECK_MACRO_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_MACRO
	jne	@@2
	ret
@@1:	mov	bh, 9
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
; NEW_REPEAT_BLOCK: a block for a REPT, IRP, IRPC or % expansion: the source place it starts at.
NEW_REPEAT_BLOCK:	call	ALLOC_SYMBOL_DATA
	mov	es, ax
	mov	ax, word ptr ds:[LINE_SOURCE]
	mov	word ptr es:[DATA_SOURCE], ax
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	word ptr es:[DATA_LINE], ax
	mov	byte ptr es:[DATA_FLAGS], 0
	call	FREE_MACRO_BODY
	or	byte ptr es:[DATA_FLAGS], 1
	ret
; FREE_PARAGRAPH: free the one-paragraph block ES.
FREE_PARAGRAPH:	mov	ax, es
	mov	dx, 1
	call	far ptr FREE_BLOCK
	ret
; DEFINE_MACRO_SYMBOL, DEFINE_RECORD_SYMBOL, DEFINE_STRUC_SYMBOL: make the symbol ES a macro (kind
; 2), a record or a structure, and set ES to its data block for this definition: a new symbol gets
; its first block, the symbol entry's own second paragraph (VALUE_BLOCK_IN_SYMBOL); one
; already defined gets a new block in the first pass or the block of this source place in later
; passes (VALUE_BLOCK_AGAIN). DEFINE_MACRO_SYMBOL then empties that block (FREE_MACRO_BODY:
; a defined block's old body and parameter list freed); DEFINE_MACRO_WITH_BODY,
; DEFINE_WHOLE_RECORD and the _DEFINED entry of structures mark it defined (DATA_FLAGS
; bit 0).
DEFINE_MACRO_SYMBOL:	mov	bx, offset VALUE_BLOCK_AGAIN
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[SYM_KIND], KIND_MACRO
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL
@@1:	call	bx
	mov	es, ax
	jmp	FREE_MACRO_BODY
; DEFINE_MACRO_WITH_BODY: DEFINE_MACRO_SYMBOL, then its data block marked defined (+6 bit 0).
DEFINE_MACRO_WITH_BODY:	call	DEFINE_MACRO_SYMBOL
	or	byte ptr es:[DATA_FLAGS], 1
	ret
; ADD_MACRO_ARG, ADD_MACRO_LOCAL, ADD_MACRO_NAME: add a dummy argument (or a LOCAL name) to the
; macro ES's list: "Duplicate dummy argument" when it is there.
ADD_MACRO_ARG:	xor	bl, bl
	jmp	short ADD_MACRO_NAME
ADD_MACRO_LOCAL:	mov	bl, 1
ADD_MACRO_NAME:	mov	dx, ax
	mov	di, 0Ah
@@1:	mov	cx, word ptr es:[di]
	jcxz	@@2
	mov	es, cx
	cmp	word ptr es:[MPARAM_SYMBOL], dx
	je	@@3
	mov	di, 0
	jmp	@@1
@@2:	call	ALLOC_SYMBOL_DATA
	mov	word ptr es:[di], ax
	mov	es, ax
	xor	ax, ax
	mov	word ptr es:[MPARAM_TEXT_LENGTH], ax
	mov	word ptr es:[MPARAM_NEXT], ax
	mov	word ptr es:[MPARAM_SYMBOL], dx
	mov	byte ptr es:[MPARAM_LOCAL], bl
	ret
@@3:	mov	di, dx
	mov	cx, E_DUPLICATE_DUMMY_ARGUMENT+ERRF_SYMBOL
	jmp	ERROR_REPORT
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
	cmp	word ptr [si-1], ';;'
	je	@@7
@@2:	inc	cx
	lodsb
	cmp	al, CR
	jne	@@2
@@3:	mov	ax, cx
	push	es
	call	far ptr ALLOC_HANDLE
	mov	dl, cl
	inc	cx
	shr	cx, 1
	mov	si, bx
	rep movsw
	mov	bx, ax
	pop	es
	mov	di, 8
@@4:	mov	cx, word ptr es:[di]
	jcxz	@@5
	mov	es, cx
	cmp	byte ptr es:[MBODY_COUNT], 4
	jne	@@6
	mov	di, 0
	jmp	@@4
@@5:	call	ALLOC_SYMBOL_DATA
	mov	word ptr es:[di], ax
	mov	es, ax
	xor	ax, ax
	mov	word ptr es:[MBODY_NEXT], ax
	mov	byte ptr es:[MBODY_COUNT], al
@@6:	mov	al, byte ptr es:[MBODY_COUNT]
	shl	al, 1
	add	al, byte ptr es:[MBODY_COUNT]
	cbw
	add	ax, 4
	inc	byte ptr es:[MBODY_COUNT]
	mov	di, ax
	mov	word ptr es:[di], bx
	mov	byte ptr es:[di+2], dl
@@7:	ret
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
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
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
; DEFINE_RECORD_SYMBOL: make the symbol ES a record (kind 0Dh); ES its data block, its width (+8)
; and +0Ah cleared when it is not yet defined.
DEFINE_RECORD_SYMBOL:	mov	bx, offset VALUE_BLOCK_AGAIN
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[SYM_KIND], KIND_RECORD
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL
@@1:	call	bx
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	jne	@@2
	xor	ax, ax
	mov	word ptr es:[REC_FIELDS], ax
	mov	word ptr es:[REC_WIDTH], ax
@@2:	ret
; DEFINE_WHOLE_RECORD: DEFINE_RECORD_SYMBOL, then its data block marked defined (+6 bit 0).
DEFINE_WHOLE_RECORD:	call	DEFINE_RECORD_SYMBOL
	or	byte ptr es:[DATA_FLAGS], 1
	ret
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
	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@2
	ret
@@2:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@3
	mov	cx, word ptr es:[REC_FIELDS]
	push	dx
	push	es
	call	@@4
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
@@3:	ret
@@4:	jcxz	@@3
	mov	es, cx
	mov	cx, word ptr es:[RFNODE_NEXT]
	push	es
	call	@@4
	pop	es
	mov	bl, byte ptr es:[RFNODE_WIDTH]
	and	bl, bl
	je	@@3
	mov	es, word ptr es:[RFNODE_FIELD]
	push	si
	call	SYMBOL_NAME
	call	far ptr ADDRESS_HANDLE
	mov	bp, word ptr ds:[DEBUG_TYPE_INDEXES+6]
	call	far ptr NEW_OBJ_RECORD_FIELD
	pop	si
	ret
; RECORD_DEFAULT_VALUE: DX:AX = a value of the record ES, its fields' values packed together (the
; first field highest): for each field the routine SI is called with DX:AX its default
; (RFNODE_DEFAULT) and returns the value to use in DX:AX, which is cut to the field's width.
RECORD_DEFAULT_VALUE:	call	SYMBOL_DATA
	mov	es, ax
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
; RECORD_TYPE_INFO: a record's width (AX), type code BL (21h..23h) and debug type index BP, from
; its data block when it is defined (called after IS_RECORD).
RECORD_TYPE_INFO:	call	SYMBOL_DATA
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@1
	mov	ax, word ptr es:[REC_WIDTH]
	mov	bl, byte ptr es:[REC_TYPE]
	mov	bp, word ptr es:[REC_DEBUG_TYPE]
@@1:	ret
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
; DEFINE_STRUC_SYMBOL: make the symbol ES a structure (kind 3); ES its data block; when that is
; not yet defined, its default value's data entry (STRUCD_ITEM, +8) and member list
; (STRUCD_MEMBERS, +0Ah) are cleared.
DEFINE_STRUC_SYMBOL:	mov	bx, offset VALUE_BLOCK_AGAIN
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[SYM_KIND], KIND_STRUCTURE
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL
@@1:	call	bx
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	jne	@@2
	xor	ax, ax
	mov	word ptr es:[STRUCD_MEMBERS], ax
	mov	word ptr es:[STRUCD_ITEM], ax
@@2:	ret
; STRUC_TYPE_ITEM: STRUC: the structure ES defined (DEFINE_STRUC_SYMBOL, ES its data block) and AX
; its data entry (STRUCD_ITEM): made (NEW_DATA_ENTRY, a stand-alone entry with the next debug type
; index) when the data block is not yet defined, which is then marked defined; an existing one has
; its contents freed (FAR_FREE_OBJ_CHILDREN) when PASSF_MOVED or PASSF_SECOND is set, to be made
; again.
STRUC_TYPE_ITEM:	call	DEFINE_STRUC_SYMBOL
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@2
	mov	ax, word ptr es:[STRUCD_ITEM]
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	je	@@1
	push	es
	push	ax
	call	far ptr FAR_FREE_OBJ_CHILDREN
	pop	ax
	pop	es
@@1:	ret
@@2:	push	es
	xor	ax, ax
	call	far ptr NEW_DATA_ENTRY
	pop	es
	mov	word ptr es:[STRUCD_ITEM], ax
	or	byte ptr es:[DATA_FLAGS], 1
	ret
; STRUC_DATA_ITEM: AX = the structure symbol ES's data entry (STRUCD_ITEM, made by
; STRUC_TYPE_ITEM), the item that carries its size (+10h, STRUCTURE_SIZE) and debug type index
; (+14h, STRUCTURE_TYPE); zero flag clear when the structure is defined (DATA_FLAGS bit 0).
STRUC_DATA_ITEM:	call	SYMBOL_DATA
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	mov	ax, word ptr es:[STRUCD_ITEM]
	ret
; ADD_RECORD_FIELD, ADD_STRUC_MEMBER: ADD_RECORD_FIELD appends the field AX (width BL, default
; DI:CX) to the field list (REC_FIELDS) of the record data block ES; ADD_STRUC_MEMBER appends the
; member AX (type code BL, 20h added; type symbol DX; offset the location counter) to the member
; list (STRUCD_MEMBERS) of the structure symbol ES's data block. An entry already in the list is
; checked instead (the field's default; the member's offset, type code and type): "Symbol already
; defined elsewhere" when it differs.
ADD_RECORD_FIELD:	push	cx
	push	di
	mov	dx, ax
	mov	di, 0Ah
@@1:	mov	cx, word ptr es:[di]
	jcxz	@@2
	mov	es, cx
	cmp	word ptr es:[RFNODE_FIELD], dx
	je	@@3
	mov	di, 0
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
@@4:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
ADD_STRUC_MEMBER:	or	bl, 20h
	push	ax
	push	bx
	push	dx
	call	SYMBOL_DATA
	mov	es, ax
	pop	dx
	pop	bx
	pop	ax
	push	dx
	mov	dx, ax
	mov	di, 0Ah
@@1:	mov	cx, word ptr es:[di]
	jcxz	@@2
	mov	es, cx
	cmp	word ptr es:[SMNODE_MEMBER], dx
	je	@@4
	mov	di, 0
	jmp	@@1
@@2:	call	ALLOC_SYMBOL_DATA
	mov	word ptr es:[di], ax
	mov	es, ax
	xor	ax, ax
	mov	word ptr es:[SMNODE_NEXT], ax
	mov	word ptr es:[SMNODE_MEMBER], dx
	mov	byte ptr es:[SMNODE_KIND], bl
	pop	word ptr es:[SMNODE_TYPE]
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr es:[SMNODE_OFFSET], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr es:[SMNODE_OFFSET+2], ax
	ret
@@4:	mov	di, dx
	pop	dx
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	cmp	ax, word ptr es:[SMNODE_OFFSET]
	jne	@@3
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	cmp	ax, word ptr es:[SMNODE_OFFSET+2]
	jne	@@3
	cmp	bl, byte ptr es:[SMNODE_KIND]
	jne	@@3
	cmp	dx, word ptr es:[SMNODE_TYPE]
	jne	@@3
	ret
@@3:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
; FIND_STRUC_MEMBER: the member AX of the structure symbol ES: zero flag set (nothing else) when
; the structure is not defined; else zero flag clear with BL the member's type code (20h set), CX
; its type symbol and DX:AX its offset; a name not in the member list is "ID not member of
; structure", with BL 20h and DX:AX 0.
FIND_STRUC_MEMBER:	push	ax
	call	SYMBOL_DATA
	pop	di
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@3
	mov	cx, word ptr es:[STRUCD_MEMBERS]
@@1:	jcxz	@@2
	mov	es, cx
	mov	cx, word ptr es:[SMNODE_NEXT]
	cmp	word ptr es:[SMNODE_MEMBER], di
	jne	@@1
	mov	bl, byte ptr es:[SMNODE_KIND]
	mov	cx, word ptr es:[SMNODE_TYPE]
	mov	ax, word ptr es:[SMNODE_OFFSET]
	mov	dx, word ptr es:[SMNODE_OFFSET+2]
	and	di, di
	ret
@@2:	mov	cx, E_NOT_A_MEMBER+ERRF_SYMBOL
	call	ERROR_REPORT
	mov	bl, 20h
	xor	ax, ax
	xor	dx, dx
	and	bl, bl
@@3:	ret
; FOR_EACH_STRUC_MEMBER, FOR_EACH_RECORD_FIELD: the routine SI called for each member of the
; structure ES (with ES the member, DX:AX its offset, BL its type code, CX its type symbol), or
; each field of the record ES (with ES the field, CL its width, CH its shift).
FOR_EACH_STRUC_MEMBER:	call	SYMBOL_DATA
	mov	es, ax
	mov	cx, word ptr es:[STRUCD_MEMBERS]
@@1:	jcxz	@@2
	mov	es, cx
	mov	ax, word ptr es:[SMNODE_OFFSET]
	mov	dx, word ptr es:[SMNODE_OFFSET+2]
	mov	bl, byte ptr es:[SMNODE_KIND]
	mov	cx, word ptr es:[SMNODE_TYPE]
	push	word ptr es:[SMNODE_NEXT]
	mov	es, word ptr es:[SMNODE_MEMBER]
	push	si
	call	si
	pop	si
	pop	cx
	jmp	@@1
@@2:	ret
FOR_EACH_RECORD_FIELD:	call	SYMBOL_DATA
	mov	es, ax
	mov	bl, byte ptr es:[REC_WIDTH]
	mov	cx, word ptr es:[REC_FIELDS]
@@1:	jcxz	@@2
	mov	es, cx
	push	word ptr es:[RFNODE_NEXT]
	mov	es, word ptr es:[RFNODE_FIELD]
	mov	cl, byte ptr es:[FIELD_WIDTH]
	mov	ch, bl
	sub	ch, byte ptr es:[FIELD_START]
	sub	ch, cl
	push	bx
	push	si
	call	si
	pop	si
	pop	bx
	pop	cx
	jmp	@@1
@@2:	ret
; CHECK_PLACE_LABEL_NAME: the symbol ES as the name of a label kept per source place
; (KIND_PLACE_LABEL, MLABEL_*; NAMED_COLON makes a "name:" label one inside a procedure when a
; language was given): undefined goes to CHECK_RESERVED_WORD (BH 1), a place label is fine (zero
; flag set), any other kind goes to ERROR_SYMBOL_KIND. BL is its kind (inferred).
CHECK_PLACE_LABEL_NAME	label	near
	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_MASK
	je	@@3
	cmp	bl, KIND_PLACE_LABEL
	jne	@@4
	ret
@@3:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@4:	jmp	ERROR_SYMBOL_KIND
; DEFINE_PLACE_LABEL: the label ES kept per source place (KIND_PLACE_LABEL) defined here: a new
; instance block (INST_*: the scope's start, the segment, the location, CS's assumed segment) for
; this place, linked in source order from MLABEL_FIRST and MLABEL_CURRENT; "Symbol already defined
; elsewhere" for a second one in the same scope, "CS unreachable from current segment" when
; CS_ASSUMED_SEGMENT fails (inferred).
DEFINE_PLACE_LABEL	label	near
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@7
	or	byte ptr es:[SYM_KIND], KIND_PLACE_LABEL
	call	near ptr SYMBOL_POOL_ALLOC
	mov	word ptr es:[MLABEL_FIRST], ax
@@5:	mov	word ptr es:[MLABEL_CURRENT], ax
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
	je	@@6
	push	bx
	mov	cx, E_CS_UNREACHABLE
	call	ERROR_REPORT
	pop	bx
@@6:	mov	word ptr es:[INST_CS_SEGMENT], ax
	mov	word ptr es:[INST_CS_FRAME], bx
	ret
@@7:	mov	cx, word ptr es:[MLABEL_CURRENT]
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_MOVED+PASSF_SECOND
	jne	@@10
	push	es
	mov	es, cx
	mov	ax, word ptr ds:[SCOPE_START_LINE]
	cmp	ax, word ptr es:[INST_LINE]
	jne	@@8
	mov	ax, word ptr ds:[SCOPE_START_SOURCE]
	cmp	ax, word ptr es:[INST_SOURCE]
	je	@@9
@@8:	call	near ptr SYMBOL_POOL_ALLOC
	mov	word ptr es:[INST_NEXT], ax
	pop	es
	jmp	@@5
@@9:	pop	es
	mov	di, es
	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
@@10:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@13
	push	es
	mov	es, cx
	mov	ax, word ptr ds:[SCOPE_START_LINE]
	mov	dx, word ptr ds:[SCOPE_START_SOURCE]
	mov	cx, word ptr es:[INST_LINE]
	mov	di, word ptr es:[INST_SOURCE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	jb	@@15
@@11:	je	@@14
	mov	cx, word ptr es:[INST_NEXT]
	jcxz	@@8
	mov	bx, es
	mov	es, cx
@@12:	mov	ax, word ptr ds:[SCOPE_START_LINE]
	mov	dx, word ptr ds:[SCOPE_START_SOURCE]
	mov	cx, word ptr es:[INST_LINE]
	mov	di, word ptr es:[INST_SOURCE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	jae	@@11
	mov	dx, es
	call	near ptr SYMBOL_POOL_ALLOC
	pop	es
	push	ax
	push	bx
	push	dx
	call	@@5
	pop	word ptr es:[INST_NEXT]
	pop	ax
	mov	es, ax
	pop	word ptr es:[INST_NEXT]
@@13:	ret
@@14:	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr es:[INST_OFFSET], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr es:[INST_OFFSET_HIGH], ax
	mov	ax, es
	pop	es
	mov	word ptr es:[MLABEL_CURRENT], ax
	ret
@@15:	pop	es
	mov	ax, word ptr es:[MLABEL_FIRST]
	push	es
	mov	es, ax
	mov	ax, word ptr ds:[SCOPE_START_LINE]
	mov	dx, word ptr ds:[SCOPE_START_SOURCE]
	mov	cx, word ptr es:[INST_LINE]
	mov	di, word ptr es:[INST_SOURCE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	jae	@@12
	mov	dx, es
	call	near ptr SYMBOL_POOL_ALLOC
	push	ax
	push	dx
	call	@@5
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
	mov	cl, byte ptr es:[SYM_DEBUG_TYPE+1]
	rol	cl, 1
	and	cl, 1
	add	cl, byte ptr es:[SYM_NAME_LENGTH]
	mov	ax, word ptr es:[SYM_NAME_HANDLE]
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
	mov	cl, byte ptr es:[SYM_DEBUG_TYPE+1]
	rol	cl, 1
	and	cl, 1
	add	cl, byte ptr es:[SYM_NAME_LENGTH]
	push	es
	push	si
	mov	ax, word ptr es:[SYM_NAME_HANDLE]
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
	jne	@@4
	ret
; ERROR_EXTRN_ALREADY_DEFINED: DEFINE_EXTRN_LABEL's and DEFINE_COMM_SYMBOL's "Symbol already
; defined elsewhere" (error E_SYMBOL_ALREADY_DEFINED, with flags 9000h) for the symbol ES, when it
; was declared in another segment.
ERROR_EXTRN_ALREADY_DEFINED	label	near
@@4:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_WARNING+ERRF_SYMBOL
	mov	di, es
	jmp	ERROR_REPORT
; DEFINE_HERE: give the symbol ES of the kind BL (20h added; set when it is new) and type AX
; (LABEL_TYPE) the current location (CURRENT_SEGMENT, LOCATION_COUNTER) through
; SET_SYMBOL_LOCATION. For a symbol already defined: with PASSF_MOVED the location is just
; set again; otherwise a different location is "Symbol already defined elsewhere", or with
; PASSF_SECOND "Symbol redefined or moved between passes".
DEFINE_HERE:	mov	word ptr es:[LABEL_TYPE], ax
	or	bl, 20h
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	test	byte ptr es:[SYM_KIND], KIND_MASK
	je	@@3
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
@@3:	or	byte ptr es:[SYM_KIND], bl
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
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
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
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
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
	and	byte ptr es:[SYM_KIND], SYMF_RESERVED+SYMF_PUBLIC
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
	cmp	bh, 10h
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
	cmp	bh, 10h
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
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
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
	mov	cl, byte ptr es:[SYM_DEBUG_TYPE+1]
	rol	cl, 1
	and	cx, 1
	add	cl, byte ptr es:[SYM_NAME_LENGTH]
	push	si
	push	es
	mov	ax, word ptr es:[SYM_NAME_HANDLE]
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
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	ERROR_ALREADY_DEFINED
	push	ax
	call	SYMBOL_DATA
	pop	bx
	push	es
	mov	es, ax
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
	mov	bx, offset VALUE_BLOCK_AGAIN
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@2
	or	byte ptr es:[SYM_KIND], KIND_ALIAS
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL
@@2:	call	bx
	pop	bx
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@3
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@4
	cmp	bx, word ptr es:[ALIAS_SYMBOL]
	je	@@5
	mov	di, es
	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
@@3:	or	byte ptr es:[DATA_FLAGS], 1
@@4:	mov	word ptr es:[ALIAS_SYMBOL], bx
@@5:	ret
; ALIAS_TARGET, TEXT_MACRO_VALUE: an alias's target (AX), and a text macro's text (AX handle, CX
; length), from the symbol's data block.
ALIAS_TARGET:	call	SYMBOL_DATA
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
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
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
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
	push	cx
	mov	bx, offset VALUE_BLOCK_AGAIN
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[SYM_KIND], KIND_TEXT_MACRO
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL
@@1:	call	bx
	pop	cx
	mov	di, es
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@7
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@4
	cmp	cx, word ptr es:[TEXT_LENGTH]
	jne	@@3
	jcxz	@@2
	mov	ax, word ptr es:[TEXT_HANDLE]
	push	di
	call	far ptr HANDLE_ADDRESS
	mov	si, word ptr ds:[LINE_SCAN_POS]
	repe cmpsb
	pop	di
	jne	@@3
@@2:	ret
@@3:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
@@4:	push	cx
	mov	dx, word ptr es:[TEXT_LENGTH]
	and	dx, dx
	je	@@5
	mov	ax, word ptr es:[TEXT_HANDLE]
	call	far ptr FREE_HANDLE
@@5:	mov	dx, word ptr es:[TEXT_TOKENS_SIZE]
	and	dx, dx
	je	@@6
	mov	ax, word ptr es:[TEXT_TOKENS]
	call	far ptr FREE_HANDLE
@@6:	pop	cx
@@7:	or	byte ptr es:[DATA_FLAGS], 1
	xor	ax, ax
	mov	word ptr es:[TEXT_TOKENS], ax
	mov	word ptr es:[TEXT_TOKENS_SIZE], ax
	mov	word ptr es:[TEXT_LENGTH], cx
	jcxz	@@8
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
@@8:	xor	si, si
	mov	byte ptr ds:[LEXER_FLAGS], LEXF_RAW+LEXF_BACKSLASH	; (*1)
@@9:	call	NEXT_TOKEN
	jne	@@10
	add	si, 2
	jmp	@@9
@@10:	mov	byte ptr ds:[LEXER_FLAGS], 0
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
	mov	bx, offset VALUE_BLOCK_AGAIN
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[SYM_KIND], KIND_TEXT_MACRO
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL
@@1:	call	bx
	pop	dx
	mov	di, es
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@5
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@3
	cmp	word ptr es:[TEXT_TOKENS_SIZE], 2
	jne	@@2
	mov	ax, word ptr es:[TEXT_TOKENS]
	push	di
	call	far ptr HANDLE_ADDRESS
	cmp	dx, word ptr es:[di]
	pop	di
	je	@@6
@@2:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
@@3:	push	dx
	mov	dx, word ptr es:[TEXT_TOKENS_SIZE]
	and	dx, dx
	je	@@4
	mov	ax, word ptr es:[TEXT_TOKENS]
	call	far ptr FREE_HANDLE
@@4:	pop	dx
@@5:	or	byte ptr es:[DATA_FLAGS], 1
	mov	ax, 2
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
@@6:	ret
; TEXT_MACRO_VALUE: a text macro's text from its data block: AX its handle, CX its length (when it
; is defined).
TEXT_MACRO_VALUE:	call	SYMBOL_DATA
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@1
	mov	ax, word ptr es:[TEXT_HANDLE]
	mov	cx, word ptr es:[TEXT_LENGTH]
@@1:	ret
; CHECK_REGISTER_NAME: a name used as a register must be new (CHECK_RESERVED_WORD) or a register
; (kind 7), else ERROR_SYMBOL_KIND; its reserved-word bit (SYM_KIND 40h) is cleared first, for
; good.
CHECK_REGISTER_NAME:	and	byte ptr es:[SYM_KIND], not SYMF_RESERVED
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
	mov	bx, offset VALUE_BLOCK_AGAIN
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[SYM_KIND], KIND_REGISTER
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL
@@1:	call	bx
	mov	di, es
	mov	es, ax
	pop	ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@3
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@2
	push	es
	push	ax
	push	di
	mov	di, 8
	call	SAME_VALUE
	pop	di
	pop	ax
	pop	es
	je	@@2
	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	call	ERROR_REPORT
@@2:	mov	di, 8
	jmp	STORE_VALUE_INDIRECT
@@3:	or	byte ptr es:[DATA_FLAGS], 1
	mov	di, 8
	jmp	STORE_VALUE
; SYMBOL_CURRENT_VALUE: the value kept in the symbol ES's data block for this place (a = equate's,
; a segment register's assumption): when it is defined, AX a new operand holding it (LOAD_VALUE),
; BL FFh and zero flag clear; else zero flag set (BL unchanged).
SYMBOL_CURRENT_VALUE:	call	SYMBOL_DATA
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@1
	mov	di, 8
	call	LOAD_VALUE
	xor	bl, bl
	dec	bl
@@1:	ret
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
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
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
; FREE_MACRO_BODY: empty the macro data block ES: when it is defined (DATA_FLAGS bit 0) its dummy
; argument and LOCAL blocks (MAC_PARAMS) and its body (each line's handle, then the body blocks)
; are freed; then MAC_BODY, MAC_PARAMS and DATA_FLAGS are cleared.
FREE_MACRO_BODY:	test	byte ptr es:[DATA_FLAGS], 1
	je	@@6
	push	es
	mov	cx, word ptr es:[MAC_PARAMS]
@@1:	jcxz	@@2
	mov	es, cx
	mov	ax, cx
	mov	cx, word ptr es:[MPARAM_NEXT]
	mov	dx, 1
	call	far ptr FREE_BLOCK
	jmp	@@1
@@2:	pop	es
	push	es
	mov	cx, word ptr es:[MAC_BODY]
@@3:	jcxz	@@5
	mov	es, cx
	mov	bx, 4
	mov	cl, byte ptr es:[MBODY_COUNT]
	xor	ch, ch
@@4:	mov	ax, word ptr es:[bx]
	mov	dl, byte ptr es:[bx+2]
	xor	dh, dh
	call	far ptr FREE_HANDLE
	add	bx, 3
	loop	@@4
	mov	cx, word ptr es:[MBODY_NEXT]
	mov	ax, es
	mov	dx, 1
	call	far ptr FREE_BLOCK
	jmp	@@3
@@5:	pop	es
@@6:	xor	ax, ax
	mov	word ptr es:[MAC_BODY], ax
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
; SYMBOL_DATA: AX = the symbol ES's data block for the current line: in the first pass
; SYM_DATA_BLOCK itself; with PASSF_SECOND, SYM_DATA_BLOCK when set, else the last block of
; the chain; in other passes the chain (DATA_NEXT) is followed from SYM_DATA_BLOCK (from the
; symbol's second paragraph ES+1 when it is 0) to the last definition made before the current
; line, which is stored back in SYM_DATA_BLOCK; when SYM_DATA_BLOCK is 0 and the line comes before
; ES+1's definition, the last block of the chain is taken instead (not stored).
SYMBOL_DATA:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_MOVED+PASSF_SECOND
	jne	@@3
	mov	ax, word ptr es:[SYM_DATA_BLOCK]
	ret
@@1:	mov	cx, word ptr es:[SYM_DATA_BLOCK]
	jcxz	@@2
	mov	ax, cx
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
@@8:	mov	ax, es
	pop	es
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
CODE0	ends

	end
