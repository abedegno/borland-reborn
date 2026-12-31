; DATADEFS.ASM: DB, DW, DD, DQ, DP/DF and DT, and the values of structures, unions and records.
; DEFINE_DATA takes the list of items with DUP and "?"; the INIT_ routines fill a structure from
; "<...>", the EMIT_ and SKIP_ routines take its default values or pass a member over.
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286p
	locals
	jumps
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	ADD_DATA_MEMBER, ADD_NAMED_VALUE, ADD_TYPED_MEMBER, BEGIN_INSTANCE, CHECK_TPASCAL_DATA
	public	CONTINUE_MEMBER_WALK, COPY_DUP_BLOCK, COPY_DUP_VALUE, COPY_NESTED_STRUCTURE
	public	DATA_ARRAY_TYPE, DATA_DIRECTIVE, DATA_DUP_COUNT, DATA_ITEM_BACK, DATA_ITEM_DEBUG_TYPE
	public	DATA_ITEM_DEBUG_TYPE_RET, DATA_ITEM_DONE, DATA_ITEM_UNINIT, DATA_ITEM_VALUE
	public	DATA_OPERAND_ITEM, DATA_REAL_FIRST_TOKEN, DATA_RESERVE_ITEM, DATA_VALUE_ITEM
	public	DATA_VALUE_ITEM_RET, DEFINE_BYTES, DEFINE_DATA, DEFINE_DATA_ITEM, DEFINE_DATA_ITEMS
	public	DEFINE_DATA_REAL, DEFINE_DWORDS, DEFINE_NO_DATA, DEFINE_PLAIN_DATA, DEFINE_PWORDS
	public	DEFINE_QWORDS, DEFINE_SIZED_ITEMS, DEFINE_TBYTES, DEFINE_WORDS, DIR_DB, DIR_DD, DIR_DP
	public	DIR_DQ, DIR_DT, DIR_DW, EMIT_DATA_MEMBER, EMIT_DATA_OPERAND, EMIT_DUP_DEFAULTS
	public	EMIT_MEMBER_DONE, EMIT_NESTED_STRUCTURE, EMIT_TABLE_MEMBER, END_COPIED_DUP
	public	END_MEMBER_STATEMENT, ENTRY_HAS_DATA, ENUM_DATA, ERROR_DATA_ITEM
	public	ERROR_RECORD_NEED_ANGLE, ERROR_RECORD_TOO_MANY, ERROR_RECORD_VALUE
	public	ERROR_STRUCT_OVERRIDE, EXPECT_DUP, FILL_TO_ITEM_COUNT, FIND_NAMED_VALUE
	public	FREE_NAMED_VALUES, INIT_ADDRESS, INIT_ADDRESS_VALUE, INIT_DATA_DEFAULT
	public	INIT_DATA_VALUE, INIT_DUP_BLOCK, INIT_DUP_OR_DEFAULTS, INIT_DUP_VALUE, INIT_FIELD_DONE
	public	INIT_FIELD_POP, INIT_NAMED_DUP, INIT_NAMED_DUP_DEFAULT, INIT_NAMED_DUP_DONE
	public	INIT_NAMED_DUP_VALUE, INIT_NAMED_STRUCTURE, INIT_NAMED_STRUCTURE_RET
	public	INIT_NESTED_STRUCTURE, INIT_NEXT_FIELD, INIT_RESERVED, INIT_SKIP_COMMA
	public	INIT_SKIP_TOKEN, MEMBER_HAS_DATA, MEMBER_HAS_NO_DATA, MEMBER_SIZE_DATA
	public	MEMBER_SIZE_DUP, MEMBER_SIZE_SKIP, NAMED_DB, NAMED_DD, NAMED_DP, NAMED_DQ, NAMED_DT
	public	NAMED_DUP_HAS_DATA, NAMED_DW, NAMED_STRUC_HAS_DATA, NAMED_STRUC_OR_RECORD_DATA
	public	NEED_EXPRESSION, NESTED_STRUC_STATEMENT, PARSE_DUP, PARSE_DUP_JUMP, PARSE_NAMED_VALUE
	public	PARSE_NAMED_VALUES, PARSE_NAMED_VALUES_RET, PARSE_RECORD_VALUE, RECORD_BRACE_END
	public	RECORD_BRACE_VALUE, RECORD_DATA, RECORD_INIT_VALUE, RECORD_NAMED_FIELD
	public	RECORD_VALUE_DONE, RECORD_VALUE_ITEM, RESERVE_DUP_MEMBERS, RESERVE_NESTED_STRUCTURE
	public	SET_MEMBER_LOCATION, SKIP_ADDRESS_MEMBER, SKIP_DATA_MEMBER, SKIP_INIT_VALUE
	public	SKIP_MEMBER_VALUES, SKIP_NESTED_STRUCTURE, SKIP_NESTED_VALUES, STOP_MEMBER_WALK
	public	STORE_MEMBER_VALUE, STRUC_FILL_GAP, STRUC_HAS_DATA, STRUC_OR_RECORD_DATA
	public	STRUC_RESERVE_ITEM, STRUC_VALUE_ITEM, TABLE_MEMBER_VALUE, TABLE_RESERVE_ITEM
	public	TABLE_VALUE_ITEM, WALK_DUP_MEMBERS, WALK_NESTED_MEMBERS, WALK_NESTED_STRUCTURE
	extrn	ADD_NESTED_STRUC_MEMBERS:near, ADD_STRUC_MEMBER:near, CHECK_LABEL_NAME:near
	extrn	CHECK_STRUC_MEMBER_NAME:near, CHECK_UNDEFINED_OPERAND:near, CLEAR_EMITTED:near
	extrn	DATA_ITEM_DB:near, DEBUG_TYPE:near, DEFINE_HERE:near, DEFINE_STRUC_MEMBER:near
	extrn	DIRECTIVE_START:near, END_OF_STATEMENT:near, ENUM_TYPE_INFO:near, ERROR_REPORT:near
	extrn	FIND_RECORD_FIELD:near, FINISH_STRUCTURE:near, FOR_EACH_MEMBER:near
	extrn	FOR_EACH_TABLE_MEMBER:near, INIT_COPY_VALUE:near, MEMBER_DATA_LIST:near
	extrn	MEMBER_DEFAULT_OPERAND:near, NAME_SYMBOL:near, NEW_OPERAND:near
	extrn	NEW_OPERAND_AX_DX:near, NEXT_TOKEN:near, NEXT_TOKEN_REAL:near, NOTE_ADDRESS_FIXUP:near
	extrn	NOTE_ARRAY_TYPE:near, NOTE_DUP_END:near, NOTE_DUP_START:near, NOTE_LABEL_DEFINED:near
	extrn	NOTE_STRUC_MEMBER_DEBUG:near, NOT_A_NAME:near, OPEN_NESTED_STRUCTURE:near
	extrn	OPERAND_COUNT:near, OPERAND_VALUE:near, PARSE_OPERAND_RAW:near
	extrn	RECORD_DEFAULT_VALUE:near, RECORD_TYPE_INFO:near, REPLACE_MEMBER_DATA_LIST:near
	extrn	RESERVE_BYTES:near, RESTART_STATEMENT:near, SET_MEMBER_DATA_LIST:near
	extrn	SET_SYMBOL_SIZE_LENGTH:near, SKIP_REST_OF_LINE:near, STRUCTURE_SIZE:near
	extrn	STRUC_DATA_ITEM:near, STRUC_MEMBER_DONE:near, SYMBOL_KIND:near
	extrn	TABLE_MEMBER_STATIC:near, TABLE_SIZE:near, TYPEDEF_FIELDS:near
	extrn	XREF_DEF_IF_LISTING:near, XREF_NOTE_USE:near
SEG1	segment byte public 'CODE'
SEG1	ends
SEG2	segment byte public 'CODE'
	extrn	ADDRESS_HANDLE:far, ALLOC_BLOCK:far, FREE_BLOCK:far, HANDLE_ADDRESS:far
	extrn	MUL_32_RESULT:far
SEG2	ends
SEG3	segment byte public 'CODE'
SEG3	ends
	extrn	BLANK_TEXT:abs, COPY_VALUE_ROUTINES:abs, CURRENT_SEGMENT:abs, CURRENT_STRUCTURE:abs
	extrn	DATA_DEBUG_TYPE:abs, DATA_DEBUG_TYPE_INDEX:abs, DATA_FIRST_TOKEN_HANDLER:abs
	extrn	DATA_ITEM_COUNT:abs, DATA_ITEM_COUNT_HIGH:abs, DATA_ITEM_HANDLERS:abs
	extrn	DATA_NAME_SYMBOL:abs, DATA_RESERVE_HANDLERS:abs, DATA_TYPE_CODE:abs
	extrn	DATA_TYPE_OPERAND:abs, DATA_TYPE_SYMBOL:abs, DATA_UNINIT_HANDLER:abs
	extrn	DATA_VALUE_HANDLER:abs, DUP_REPEAT_COUNT:abs, DUP_REPEAT_COUNT_HIGH:abs
	extrn	EXPR_STACK_LIMIT:abs, INIT_MEMBER_COUNT:abs, INIT_MEMBER_SIZE:abs
	extrn	INIT_MEMBER_SIZE_HIGH:abs, INIT_STRUC_TYPE:abs, INIT_TOKEN_POS:abs
	extrn	INIT_VALUE_HANDLERS:abs, INIT_VALUE_LEFT:abs, KW_BAR:abs, KW_COMMA:abs, KW_DUP:abs
	extrn	KW_EQUALS:abs, KW_LPAREN:abs, KW_RPAREN:abs, LINE_STATUS_FLAGS:abs
	extrn	LOCATION_COUNTER:abs, LOCATION_COUNTER_HIGH:abs, MEMBER_DATA_ROUTINES:abs
	extrn	MEMBER_EMIT_ROUTINES:abs, MEMBER_INIT_ROUTINES:abs, MEMBER_RESERVE_ROUTINES:abs
	extrn	MEMBER_SIZE_ROUTINES:abs, MEMBER_SKIP_ROUTINES:abs, MEMBER_VALUE_ROUTINES:abs
	extrn	MODE_FLAGS:abs, NAMED_DATA_ROUTINES:abs, NAMED_INIT_ROUTINES:abs, NAMED_VALUE_LIST:abs
	extrn	NESTED_DEFAULT_ROUTINES:abs, NESTED_SKIP_ROUTINES:abs, NEW_MEMBER_OFFSET:abs
	extrn	NEW_MEMBER_OFFSET_HIGH:abs, RADIX_AND_STACK_FLAGS:abs, STRUC_DEFAULT_ROUTINES:abs
	extrn	STRUC_SIZE_SO_FAR:abs, STRUC_SIZE_SO_FAR_HIGH:abs, SYM_DATA_CLASS:abs, SYM_GT:abs
	extrn	SYM_LBRACE:abs, SYM_LT:abs, SYM_QUESTION:abs, SYM_RBRACE:abs, TABLE_VALUE_OPERAND:abs
	extrn	TYPEDEF_DATA_ROUTINES:abs, WARNING_FLAGS:abs
SEG1	segment byte public 'CODE'
	assume	cs:SEG1
; TABLE_MEMBER_VALUE: "| member" after the name of a table (or structure), the symbol AX: the
; member's value (MEMBER_DEFAULT_OPERAND), an operand in AX, carry clear; error
; E_MISSING_TABLE_MEMBER_ID and an empty operand when no name follows; carry when there is no "|".
TABLE_MEMBER_VALUE:	call	far ptr HANDLE_ADDRESS
	call	NEXT_TOKEN
	jb	@@2
	cmp	ax, word ptr ds:[KW_BAR]	; "|"
	jne	@@2
	add	si, 2
	call	NEXT_TOKEN
	jb	@@1
	mov	ax, dx
	call	NOT_A_NAME
	je	@@1
	add	si, 2
	call	MEMBER_DEFAULT_OPERAND
	clc
	ret
@@1:	mov	cx, E_MISSING_TABLE_MEMBER_ID
	call	ERROR_REPORT
	call	NEW_OPERAND
	call	far ptr ADDRESS_HANDLE
	clc
	ret
@@2:	stc
	ret
; RECORD_INIT_VALUE: a value of the record AX as a term of an expression: PARSE_RECORD_VALUE with
; INIT_TOKEN_POS and NAMED_VALUE_LIST kept; DX:AX the value, carry when there is no "<" or "{".
RECORD_INIT_VALUE:	call	far ptr HANDLE_ADDRESS
	push	word ptr ds:[INIT_TOKEN_POS]
	push	word ptr ds:[NAMED_VALUE_LIST]
	call	PARSE_RECORD_VALUE
	pop	word ptr ds:[NAMED_VALUE_LIST]
	pop	word ptr ds:[INIT_TOKEN_POS]
	ret
; ADD_TYPED_MEMBER, ADD_DATA_MEMBER: a member added to the structure being defined
; (CURRENT_STRUCTURE) at the location counter (ADD_STRUC_MEMBER), its node kept in the word at
; DATA_TYPE_CODE+1; in MASM mode the name also becomes a symbol of its own (CHECK_STRUC_MEMBER_NAME,
; DEFINE_STRUC_MEMBER). ADD_TYPED_MEMBER (a LABEL in a structure): the name DX, type code BL, type
; symbol DI; ADD_DATA_MEMBER: those of the data definition (DATA_NAME_SYMBOL, DATA_TYPE_CODE,
; DATA_TYPE_SYMBOL).
ADD_TYPED_MEMBER:	mov	word ptr ds:[DATA_NAME_SYMBOL], dx
	mov	byte ptr ds:[DATA_TYPE_CODE], bl
	mov	word ptr ds:[DATA_TYPE_SYMBOL], di
ADD_DATA_MEMBER:	mov	ax, word ptr ds:[CURRENT_STRUCTURE]
	call	far ptr HANDLE_ADDRESS
	mov	dx, word ptr ds:[DATA_TYPE_SYMBOL]
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	call	ADD_STRUC_MEMBER
	mov	word ptr ds:[DATA_TYPE_OPERAND], bp
	mov	word ptr ds:[DATA_TYPE_OPERAND+2], es
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	CHECK_STRUC_MEMBER_NAME
	jne	@@1
	call	XREF_DEF_IF_LISTING
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	mov	cx, word ptr ds:[DATA_TYPE_SYMBOL]
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER_HIGH]
	jmp	DEFINE_STRUC_MEMBER
@@1:	ret
; NESTED_STRUC_STATEMENT: a structure's name (the symbol DX) as a statement of its own inside
; another structure's definition: its members are added to CURRENT_STRUCTURE
; (ADD_NESTED_STRUC_MEMBERS) and its data copied there as a nested structure: with "{member = value,
; ...}" those values and the defaults of the others (MEMBER_EMIT_ROUTINES), with "?" or after an
; error only the room (MEMBER_RESERVE_ROUTINES). E_NOT_ALLOWED_IN_STRUCTURE for the structure being
; defined itself or a name of another kind.
NESTED_STRUC_STATEMENT:	cmp	dx, word ptr ds:[CURRENT_STRUCTURE]
	jne	@@2
@@1:	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT
@@2:	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_HAS_CODE
	mov	word ptr ds:[INIT_STRUC_TYPE], dx
	mov	word ptr ds:[DATA_TYPE_SYMBOL], dx
	mov	bx, dx
	call	XREF_NOTE_USE
	mov	ax, bx
	call	SYMBOL_KIND
	cmp	al, KIND_STRUCTURE
	jne	@@1
	mov	ax, word ptr ds:[CURRENT_STRUCTURE]
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[DATA_TYPE_SYMBOL]
	call	ADD_NESTED_STRUC_MEMBERS
	call	BEGIN_INSTANCE
	xor	bl, bl
	call	OPEN_NESTED_STRUCTURE
	mov	ax, word ptr ds:[INIT_STRUC_TYPE]
	call	far ptr HANDLE_ADDRESS
	call	STRUC_DATA_ITEM
	push	ax
	call	NEXT_TOKEN
	jb	@@6
	cmp	ax, word ptr ds:[SYM_QUESTION]	; "?"
	je	@@8
	cmp	ax, word ptr ds:[SYM_LBRACE]	; "{"
	jne	@@5
	add	si, 2
	call	PARSE_NAMED_VALUES
	pop	ax
	push	si
	call	far ptr HANDLE_ADDRESS
	mov	si, MEMBER_EMIT_ROUTINES
	call	WALK_NESTED_MEMBERS
	pop	si
	call	NEXT_TOKEN
	jb	@@4
	cmp	ax, word ptr ds:[SYM_RBRACE]	; "}"
	jne	@@4
	add	si, 2
@@3:	call	FREE_NAMED_VALUES
	jmp	short @@10
@@4:	mov	cx, E_NEED_RIGHT_CURLY_BRACKET
	call	ERROR_REPORT
	jmp	@@3
@@5:	mov	cx, E_NEED_ANGLE_BRACKETS
	jmp	short @@7
@@6:	mov	cx, E_MISSING_OPERAND+ERRF_WARNING
@@7:	call	ERROR_REPORT
	jmp	short @@9
@@8:	add	si, 2
@@9:	pop	ax
	push	si
	mov	si, MEMBER_RESERVE_ROUTINES
	call	WALK_NESTED_MEMBERS
	pop	si
@@10:	call	FINISH_STRUCTURE
	jmp	END_MEMBER_STATEMENT
; STRUC_OR_RECORD_DATA: a data definition whose directive is the structure or record name AX,
; without a name (DX zero), like DIR_DB.
STRUC_OR_RECORD_DATA	label	near
	xor	dx, dx
; NAMED_STRUC_OR_RECORD_DATA: the same with the name DX, by the kind of the symbol AX: a record
; RECORD_DATA, an ENUM ENUM_DATA; a TYPEDEF is followed to the type it stands for (TYPEDEF_FIELDS),
; a symbol or else a type code that TYPEDEF_DATA_ROUTINES has a routine for, with the debug type in
; BP; a structure (error E_NOT_ALLOWED_IN_STRUCTURE for the one being defined) and a table as
; TC_STRUC, each with its value handlers, then DEFINE_DATA.
NAMED_STRUC_OR_RECORD_DATA	label	near
	mov	word ptr ds:[DATA_TYPE_SYMBOL], ax
	mov	word ptr ds:[INIT_STRUC_TYPE], ax
	push	ax
	call	DIRECTIVE_START
	pop	bx
	jne	@@14
	call	XREF_NOTE_USE
	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], offset NEXT_TOKEN
	mov	ax, bx
	push	ax
	push	dx
	call	SYMBOL_KIND
	mov	bl, al
	pop	dx
	pop	ax
	cmp	bl, KIND_RECORD
	je	RECORD_DATA
	cmp	bl, KIND_ENUM
	je	ENUM_DATA
	cmp	bl, KIND_TYPEDEF
	je	@@15
	push	bx
	push	ax
	push	dx
	mov	bl, TC_TYPED+TC_STRUC
	call	DEBUG_TYPE
	mov	bp, bx
	pop	dx
	pop	ax
	pop	bx
	cmp	bl, KIND_STRUCTURE
	je	@@12
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset TABLE_VALUE_ITEM
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset TABLE_RESERVE_ITEM
	mov	al, TC_STRUC
	jmp	DEFINE_DATA
@@12:	cmp	ax, word ptr ds:[CURRENT_STRUCTURE]
	jne	@@13
	and	ax, ax
	je	@@13
	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT
@@13:	mov	word ptr ds:[DATA_VALUE_HANDLER], offset STRUC_VALUE_ITEM
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset STRUC_RESERVE_ITEM
	mov	al, TC_STRUC
	jmp	DEFINE_DATA
@@14:	jmp	SKIP_REST_OF_LINE
@@15:	call	far ptr HANDLE_ADDRESS
	push	dx
	call	TYPEDEF_FIELDS
	pop	dx
	mov	ax, cx
	and	ax, ax
	je	@@16
	jmp	NAMED_STRUC_OR_RECORD_DATA
@@16:	sub	bl, TC_TYPED
	xor	bh, bh
	shl	bx, 1
	jmp	word ptr [bx+TYPEDEF_DATA_ROUTINES]
; DEFINE_NO_DATA: TYPEDEF_DATA_ROUTINES for a type that no data can have (none, SHORT, NEAR, FAR):
; nothing.
DEFINE_NO_DATA:	ret
; ENUM_DATA: data of the ENUM type AX: plain data of the size that ENUM_TYPE_INFO gives.
ENUM_DATA:	call	far ptr HANDLE_ADDRESS
	push	dx
	call	ENUM_TYPE_INFO
	pop	dx
	mov	al, bl
	and	al, TC_MASK
	jmp	short DEFINE_PLAIN_DATA
; RECORD_DATA: data of the record AX: its size code and debug type from RECORD_TYPE_INFO (BL, BP),
; its values by RECORD_VALUE_ITEM.
RECORD_DATA:	mov	word ptr ds:[DATA_TYPE_SYMBOL], 0
	call	far ptr HANDLE_ADDRESS
	push	dx
	call	RECORD_TYPE_INFO
	pop	dx
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset RECORD_VALUE_ITEM
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset DATA_RESERVE_ITEM
	mov	al, bl
	and	al, TC_MASK
	jmp	short DEFINE_DATA
; DIR_DB: the DB directive.
DIR_DB:	xor	dx, dx
; NAMED_DB: name DB, the name DX. DEFINE_BYTES to DEFINE_TBYTES, where DB to DT set the size code,
; are also entered through TYPEDEF_DATA_ROUTINES with the TYPEDEF's own debug type in BP.
NAMED_DB:	mov	bp, 8
DEFINE_BYTES:	mov	al, TC_BYTE
	jmp	short DATA_DIRECTIVE
; DIR_DW: the DW directive.
DIR_DW:	xor	dx, dx
; NAMED_DW: name DW.
NAMED_DW:	mov	bp, 0Ah
DEFINE_WORDS:	mov	al, TC_WORD
	jmp	short DATA_DIRECTIVE
; DIR_DD: the DD directive.
DIR_DD:	xor	dx, dx
; NAMED_DD: name DD.
NAMED_DD:	mov	bp, 0Ch
DEFINE_DWORDS:	mov	al, TC_DWORD
	jmp	short DEFINE_DATA_REAL
; DIR_DQ: the DQ directive.
DIR_DQ:	xor	dx, dx
; NAMED_DQ: name DQ.
NAMED_DQ:	mov	bp, 16h
DEFINE_QWORDS:	mov	al, TC_QWORD
	jmp	short DEFINE_DATA_REAL
; DIR_DP: the DP and DF directives.
DIR_DP:	xor	dx, dx
; NAMED_DP: name DP and name DF.
NAMED_DP:	mov	bp, 18h
DEFINE_PWORDS:	mov	al, TC_PWORD
	jmp	short DATA_DIRECTIVE
; DIR_DT: the DT directive.
DIR_DT:	xor	dx, dx
; NAMED_DT: name DT.
NAMED_DT:	mov	bp, 17h
DEFINE_TBYTES:	mov	al, TC_TBYTE
	jmp	short DEFINE_DATA_REAL
; DATA_DIRECTIVE, DEFINE_PLAIN_DATA: the common start of DB, DW and DP/DF (AL TC_BYTE, TC_WORD,
; TC_PWORD; DD, DQ and DT go through DEFINE_DATA_REAL): plain data (DATA_TYPE_SYMBOL 0), the item
; handlers set (first token NEXT_TOKEN, value DATA_VALUE_ITEM, "?" DATA_RESERVE_ITEM), then
; DEFINE_DATA. DEFINE_PLAIN_DATA leaves the first token's handler as it is.
DATA_DIRECTIVE:	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], offset NEXT_TOKEN
DEFINE_PLAIN_DATA:	xor	cx, cx
	mov	word ptr ds:[DATA_TYPE_SYMBOL], cx
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset DATA_VALUE_ITEM
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset DATA_RESERVE_ITEM
	jmp	short DEFINE_DATA
; DEFINE_DATA_REAL: the common start of DD, DQ and DT (AL TC_DWORD, TC_QWORD, TC_TBYTE), whose
; values may be real numbers: as DATA_DIRECTIVE, but the first token of each item comes from the
; handler REAL_FIRST_TOKEN (NEXT_TOKEN in Ideal mode, else NEXT_TOKEN_REAL, the lexer with
; LEXF_REAL), and in MASM mode without a name the statement is first tokenized again
; (RESTART_STATEMENT); then DEFINE_DATA.
DEFINE_DATA_REAL:	xor	cx, cx
	mov	word ptr ds:[DATA_DEBUG_TYPE_INDEX], cx
	and	dx, dx
	jne	@@1
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	push	ax
	push	bp
	call	RESTART_STATEMENT
	pop	bp
	pop	ax
@@1:	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], offset DATA_REAL_FIRST_TOKEN
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset DATA_VALUE_ITEM
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset DATA_RESERVE_ITEM
; DEFINE_DATA: a data definition, DB to DT or a structure or record (AL the size code, TC_STRUC for
; a structure; kept with TC_TYPED in DATA_TYPE_CODE; BP the debug type, kept in DATA_DEBUG_TYPE; DX
; the name symbol or 0; the item handlers already set): outside a structure the name
; (CHECK_LABEL_NAME) is given the current location (DEFINE_HERE), the items are parsed and the
; name's size and length set (DEFINE_SIZED_ITEMS) and the data's debug type noted
; (DATA_ITEM_DEBUG_TYPE, NOTE_LABEL_DEFINED); without a valid name only the items. Inside a
; structure the name is added as a member (ADD_DATA_MEMBER) and the items are held in a DUP block of
; count 1 (NOTE_DUP_START, NOTE_DUP_END), which becomes the member's data entry
; (SET_MEMBER_DATA_LIST), then STRUC_MEMBER_DONE, the local symbol record (NOTE_STRUC_MEMBER_DEBUG)
; and END_MEMBER_STATEMENT, which reports "Illegal forward reference" (E_ILLEGAL_FORWARD_REFERENCE)
; when the line had a forward reference (LINEF_FORWARD_REF).
DEFINE_DATA:	mov	word ptr ds:[DATA_DEBUG_TYPE], bp
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_HAS_CODE
	or	al, TC_TYPED
	mov	byte ptr ds:[DATA_TYPE_CODE], al
	and	dx, dx
	je	@@1
	call	NAME_SYMBOL
@@1:	mov	word ptr ds:[DATA_NAME_SYMBOL], dx
	call	DIRECTIVE_START
	jne	@@4
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	@@5
	cmp	word ptr ds:[DATA_NAME_SYMBOL], 0
	je	@@3
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[DATA_TYPE_SYMBOL]
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	call	CHECK_LABEL_NAME
	jne	@@2
	call	DEFINE_HERE
	push	word ptr ds:[LOCATION_COUNTER_HIGH]
	push	word ptr ds:[LOCATION_COUNTER]
	call	DEFINE_SIZED_ITEMS
	call	DATA_ITEM_DEBUG_TYPE
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	pop	dx
	call	NOTE_LABEL_DEFINED
	jmp	END_OF_STATEMENT
@@2:	mov	word ptr ds:[DATA_NAME_SYMBOL], 0
@@3:	call	DEFINE_SIZED_ITEMS
	jmp	END_OF_STATEMENT
@@4:	jmp	SKIP_REST_OF_LINE
@@5:	cmp	word ptr ds:[DATA_NAME_SYMBOL], 0
	je	@@6
	call	ADD_DATA_MEMBER
@@6:	push	word ptr ds:[LOCATION_COUNTER_HIGH]
	push	word ptr ds:[LOCATION_COUNTER]
	mov	ax, 1
	xor	cx, cx
	call	NOTE_DUP_START
	cmp	word ptr ds:[DATA_NAME_SYMBOL], 0
	je	@@7
	les	bp, dword ptr ds:[DATA_TYPE_OPERAND]
	call	SET_MEMBER_DATA_LIST
@@7:	call	DEFINE_SIZED_ITEMS
	call	NOTE_DUP_END
	call	STRUC_MEMBER_DONE
	call	DATA_ITEM_DEBUG_TYPE
	mov	cx, word ptr ds:[DATA_NAME_SYMBOL]
	pop	ax
	pop	dx
	call	NOTE_STRUC_MEMBER_DEBUG
; END_MEMBER_STATEMENT: the end of a data statement inside a structure: "Illegal forward reference"
; when the line had one (LINEF_FORWARD_REF, cleared), then END_OF_STATEMENT.
END_MEMBER_STATEMENT:	mov	al, byte ptr ds:[LINE_STATUS_FLAGS]
	test	al, LINEF_FORWARD_REF
	je	@@1
	and	byte ptr ds:[LINE_STATUS_FLAGS], not LINEF_FORWARD_REF
	mov	cx, E_ILLEGAL_FORWARD_REFERENCE
	call	ERROR_REPORT
@@1:	jmp	END_OF_STATEMENT
; DEFINE_SIZED_ITEMS: the items (DEFINE_DATA_ITEMS), then the size and length of the first one
; (DATA_ITEM_COUNT, DUP_REPEAT_COUNT) set for the name DATA_NAME_SYMBOL (SET_SYMBOL_SIZE_LENGTH);
; not without a name, nor in Ideal mode inside a structure.
DEFINE_SIZED_ITEMS:	call	DEFINE_DATA_ITEMS
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]
	and	ax, ax
	je	@@2
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	@@1
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@2
@@1:	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[DATA_ITEM_COUNT]
	mov	dx, word ptr ds:[DATA_ITEM_COUNT+2]
	mov	cx, word ptr ds:[DUP_REPEAT_COUNT]
	mov	di, word ptr ds:[DUP_REPEAT_COUNT+2]
	jmp	SET_SYMBOL_SIZE_LENGTH
@@2:	ret
; DEFINE_DATA_ITEMS: the item list of a data definition, items separated by "," (DEFINE_DATA_ITEM);
; DATA_ITEM_COUNT and DUP_REPEAT_COUNT are left as the first item set them.
DEFINE_DATA_ITEMS	label	near
	call	DEFINE_DATA_ITEM
	push	word ptr ds:[DATA_ITEM_COUNT_HIGH]
	push	word ptr ds:[DATA_ITEM_COUNT]
	push	word ptr ds:[DUP_REPEAT_COUNT_HIGH]
	push	word ptr ds:[DUP_REPEAT_COUNT]
@@3:	call	NEXT_TOKEN
	jb	@@4
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	jne	@@4
	add	si, 2
	call	DEFINE_DATA_ITEM
	jmp	@@3
@@4:	pop	word ptr ds:[DUP_REPEAT_COUNT]
	pop	word ptr ds:[DUP_REPEAT_COUNT_HIGH]
	pop	word ptr ds:[DATA_ITEM_COUNT]
	pop	word ptr ds:[DATA_ITEM_COUNT_HIGH]
	ret
; DEFINE_DATA_ITEM: one item: "?" by DATA_UNINIT_HANDLER, else a value by DATA_VALUE_HANDLER.
DEFINE_DATA_ITEM:	call	word ptr ds:[DATA_FIRST_TOKEN_HANDLER]
	jb	ERROR_DATA_ITEM
	cmp	ax, word ptr ds:[SYM_QUESTION]	; "?"
	jne	DATA_ITEM_VALUE
	add	si, 2
	call	NEXT_TOKEN
	jb	DATA_ITEM_UNINIT
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	je	DATA_ITEM_UNINIT
	cmp	ax, word ptr ds:[KW_RPAREN]	; ")"
	jne	DATA_ITEM_BACK
; DATA_ITEM_UNINIT, ERROR_DATA_ITEM, DATA_ITEM_BACK, DATA_ITEM_VALUE, DATA_ITEM_DONE: the end of one
; item (DEFINE_DATA_ITEM). DATA_ITEM_UNINIT: an uninitialized item ("?" alone before ",", ")" or the
; end, or a value that does not parse): the "?" handler (DATA_UNINIT_HANDLER), then DATA_ITEM_DONE.
; ERROR_DATA_ITEM: no first token: "Missing operand - trailing ? assumed" (E_MISSING_OPERAND), then
; as "?". DATA_ITEM_BACK: a "?" followed by more is backed up over and taken as a value.
; DATA_ITEM_VALUE: the value through DATA_VALUE_HANDLER, as "?" when it fails (carry); the handler
; sets the counts itself. DATA_ITEM_DONE (also the value handlers' end): the item's count AX:CX kept
; in DATA_ITEM_COUNT, then DATA_DUP_COUNT.
DATA_ITEM_UNINIT:	call	word ptr ds:[DATA_UNINIT_HANDLER]
	jmp	short DATA_ITEM_DONE
ERROR_DATA_ITEM:	mov	cx, E_MISSING_OPERAND+ERRF_WARNING
	call	ERROR_REPORT
	jmp	DATA_ITEM_UNINIT
DATA_ITEM_BACK:	sub	si, 2
DATA_ITEM_VALUE:	call	word ptr ds:[DATA_VALUE_HANDLER]
	jb	DATA_ITEM_UNINIT
	ret
DATA_ITEM_DONE:	mov	word ptr ds:[DATA_ITEM_COUNT], ax
	mov	word ptr ds:[DATA_ITEM_COUNT+2], cx
; DATA_DUP_COUNT: DUP_REPEAT_COUNT reset to 1 (an item that is not a DUP); PARSE_DUP sets the count
; before DUP.
DATA_DUP_COUNT:	mov	word ptr ds:[DUP_REPEAT_COUNT], 1
	mov	word ptr ds:[DUP_REPEAT_COUNT+2], 0
	clc
	ret
; PARSE_DUP: "count DUP (items)" with the DUP word current: the count (OPERAND_COUNT) kept in
; DUP_REPEAT_COUNT, the item list in parentheses (DEFINE_DATA_ITEMS, nesting) between NOTE_DUP_START
; and NOTE_DUP_END; error E_EXPRESSION_TOO_COMPLEX when nesting reaches EXPR_STACK_LIMIT,
; E_NEED_LEFT_PARENTHESIS with no "(", E_NEED_RIGHT_PARENTHESIS with no ")"; carry clear.
; DATA_ITEM_COUNT gets the location counter inside the block, its size.
PARSE_DUP	label	near
	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]
	jb	@@1
	add	si, 2
	call	OPERAND_COUNT
	mov	word ptr ds:[DUP_REPEAT_COUNT], ax
	mov	word ptr ds:[DUP_REPEAT_COUNT+2], cx
	call	NOTE_DUP_START
	call	NEXT_TOKEN
	jb	@@2
	cmp	ax, word ptr ds:[KW_LPAREN]	; "("
	jne	@@2
	add	si, 2
	jmp	short @@3
@@1:	mov	cx, E_EXPRESSION_TOO_COMPLEX+ERRF_FATAL
	jmp	ERROR_REPORT
@@2:	mov	cx, E_NEED_LEFT_PARENTHESIS
	call	ERROR_REPORT
@@3:	push	word ptr ds:[DUP_REPEAT_COUNT_HIGH]
	push	word ptr ds:[DUP_REPEAT_COUNT]
	call	DEFINE_DATA_ITEMS
	pop	word ptr ds:[DUP_REPEAT_COUNT]
	pop	word ptr ds:[DUP_REPEAT_COUNT_HIGH]
	call	NEXT_TOKEN
	jb	@@4
	cmp	ax, word ptr ds:[KW_RPAREN]	; ")"
	jne	@@4
	add	si, 2
	jmp	short @@5
@@4:	mov	cx, E_NEED_RIGHT_PARENTHESIS
	call	ERROR_REPORT
@@5:	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr ds:[DATA_ITEM_COUNT], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr ds:[DATA_ITEM_COUNT+2], ax
	call	NOTE_DUP_END
	clc
	ret
; DATA_ITEM_DEBUG_TYPE: BX = the debug type of the data just defined: DATA_DEBUG_TYPE, or an array
; of it (DATA_ARRAY_TYPE) when it has a DUP count or is a string.
DATA_ITEM_DEBUG_TYPE:	mov	bx, word ptr ds:[DATA_DEBUG_TYPE]
	mov	ax, word ptr ds:[DUP_REPEAT_COUNT]
	mov	dx, word ptr ds:[DUP_REPEAT_COUNT+2]
	cmp	ax, 1
	jne	DATA_ARRAY_TYPE
	and	dx, dx
	jne	DATA_ARRAY_TYPE
	cmp	byte ptr ds:[DATA_TYPE_CODE], KIND_LABEL+TC_BYTE
	je	@@1
	ret
@@1:	cmp	word ptr ds:[DATA_ITEM_COUNT], 1
	jne	DATA_ARRAY_TYPE
	cmp	word ptr ds:[DATA_ITEM_COUNT+2], 0
	jne	DATA_ARRAY_TYPE
; DATA_ITEM_DEBUG_TYPE_RET: return: a jump island placed after DATA_ITEM_DEBUG_TYPE.
DATA_ITEM_DEBUG_TYPE_RET:	ret
; DATA_ARRAY_TYPE: a DUP's array type for the debug information.
DATA_ARRAY_TYPE:	mov	bp, word ptr ds:[DATA_ITEM_COUNT]
	mov	cx, word ptr ds:[DATA_ITEM_COUNT+2]
	jmp	NOTE_ARRAY_TYPE
DATA_REAL_FIRST_TOKEN	label	near
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@1
	jmp	NEXT_TOKEN
@@1:	call	NEXT_TOKEN_REAL
	jb	@@4
	push	si
	push	ax
@@2:	and	ah, ah
	jne	@@3
	call	NEXT_TOKEN_REAL
	jb	@@3
	add	si, 2
	jmp	@@2
@@3:	pop	ax
	pop	si
@@4:	ret
; DATA_RESERVE_ITEM: DATA_UNINIT_HANDLER of plain data and records: "?" by DATA_RESERVE_HANDLERS.
DATA_RESERVE_ITEM	label	near
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	sub	bl, 21h
	xor	bh, bh
	shl	bx, 1
	jmp	word ptr [bx+DATA_RESERVE_HANDLERS]
; TABLE_RESERVE_ITEM: DATA_UNINIT_HANDLER of a table: its size (TABLE_SIZE) reserved.
TABLE_RESERVE_ITEM:	mov	ax, word ptr ds:[INIT_STRUC_TYPE]
	call	far ptr HANDLE_ADDRESS
	call	TABLE_SIZE
	jmp	short @@1
; STRUC_RESERVE_ITEM: DATA_UNINIT_HANDLER of a structure: its size reserved.
STRUC_RESERVE_ITEM	label	near
	mov	ax, word ptr ds:[INIT_STRUC_TYPE]
	call	far ptr HANDLE_ADDRESS
	call	STRUC_DATA_ITEM
	call	STRUCTURE_SIZE
@@1:	mov	cx, dx
	push	cx
	push	ax
	call	NOTE_DUP_START
	mov	ax, 1
	call	RESERVE_BYTES
	call	NOTE_DUP_END
	pop	ax
	pop	cx
	ret
; DATA_VALUE_ITEM: DATA_VALUE_HANDLER of plain data: a value, or the count of a DUP (PARSE_DUP);
; carry when there is none.
DATA_VALUE_ITEM	label	near
	push	word ptr ds:[MODE_FLAGS]
	or	byte ptr ds:[MODE_FLAGS], MODEF_P386
	call	PARSE_OPERAND_RAW
	pop	word ptr ds:[MODE_FLAGS]
	jb	DATA_VALUE_ITEM_RET
	call	NEXT_TOKEN
	jb	DATA_OPERAND_ITEM
	cmp	ax, word ptr ds:[KW_DUP]	; "DUP"
	je	PARSE_DUP_JUMP
; DATA_OPERAND_ITEM, EMIT_DATA_OPERAND: the operand ES:BP assembled as one item of the size
; DATA_TYPE_CODE (DATA_ITEM_HANDLERS), then DATA_ITEM_DONE with its size; DATA_OPERAND_ITEM checks
; for Turbo Pascal first (CHECK_TPASCAL_DATA).
DATA_OPERAND_ITEM:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	CHECK_TPASCAL_DATA
EMIT_DATA_OPERAND:	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	sub	bl, 21h
	xor	bh, bh
	shl	bx, 1
	call	word ptr [bx+DATA_ITEM_HANDLERS]
	xor	cx, cx
	jmp	DATA_ITEM_DONE
DATA_VALUE_ITEM_RET:	ret
; CHECK_TPASCAL_DATA: for Turbo Pascal, a value outside a structure in the segment DATA is given the
; warning E_IGNORED_IN_TPASCAL when WARNF_TPI is on; it is assembled all the same.
CHECK_TPASCAL_DATA:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	EMIT_DATA_OPERAND
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	cmp	ax, word ptr ds:[SYM_DATA_CLASS]	; "DATA"
	jne	EMIT_DATA_OPERAND
	test	word ptr ds:[WARNING_FLAGS], WARNF_TPI
	je	EMIT_DATA_OPERAND
	mov	cx, E_IGNORED_IN_TPASCAL+ERRF_WARNING
	call	ERROR_REPORT
	jmp	EMIT_DATA_OPERAND
PARSE_DUP_JUMP:	jmp	PARSE_DUP
; RECORD_VALUE_ITEM: DATA_VALUE_HANDLER of a record: "<...>" or "{...}" (PARSE_RECORD_VALUE) as an
; operand, else a DUP (EXPECT_DUP).
RECORD_VALUE_ITEM	label	near
	mov	ax, word ptr ds:[INIT_STRUC_TYPE]
	call	far ptr HANDLE_ADDRESS
	call	PARSE_RECORD_VALUE
	jb	EXPECT_DUP
	call	NEW_OPERAND_AX_DX
	call	DATA_OPERAND_ITEM
	clc
	ret
; EXPECT_DUP: an item of a structure, record or table that does not begin with a bracket: "count
; DUP", else error E_NEED_ANGLE_BRACKETS and an item of size 0; carry when there is no value.
EXPECT_DUP:	call	PARSE_OPERAND_RAW
	jb	@@2
	call	NEXT_TOKEN
	jb	@@1
	cmp	ax, word ptr ds:[KW_DUP]	; "DUP"
	jne	@@1
	jmp	PARSE_DUP
@@1:	mov	cx, E_NEED_ANGLE_BRACKETS
	call	ERROR_REPORT
	xor	ax, ax
	xor	cx, cx
	jmp	DATA_ITEM_DONE
@@2:	ret
; TABLE_VALUE_ITEM: DATA_VALUE_HANDLER of a table: "{member = value, ...}", or a DUP (EXPECT_DUP).
; The values are kept by the member's name (ADD_NAMED_VALUE; 0 for "?"), then every member is
; written (EMIT_TABLE_MEMBER by FOR_EACH_TABLE_MEMBER) and the table filled up to its size.
TABLE_VALUE_ITEM:	call	NEXT_TOKEN
	jb	@@1
	cmp	ax, word ptr ds:[SYM_LBRACE]	; "{"
	je	@@2
	jmp	EXPECT_DUP
@@1:	ret
@@2:	add	si, 2
	mov	word ptr ds:[NAMED_VALUE_LIST], 0
@@3:	call	NEXT_TOKEN
	jb	@@6
	call	NOT_A_NAME
	je	@@6
	add	si, 2
	push	dx
	call	NEXT_TOKEN
	pop	dx
	jb	@@6
	cmp	ax, word ptr ds:[KW_EQUALS]	; "="
	jne	@@6
	add	si, 2
	mov	ax, word ptr ds:[DATA_TYPE_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	mov	ax, dx
	push	ax
	call	TABLE_MEMBER_STATIC
	mov	word ptr ds:[INIT_TOKEN_POS], si
	call	NEXT_TOKEN
	jb	@@4
	cmp	ax, word ptr ds:[SYM_QUESTION]	; "?"
	jne	@@4
	add	word ptr ds:[INIT_TOKEN_POS], 2
	xor	dx, dx
	jmp	short @@5
@@4:	call	NEED_EXPRESSION
	call	far ptr ADDRESS_HANDLE
	mov	dx, ax
@@5:	pop	di
	call	ADD_NAMED_VALUE
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jb	@@6
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	jne	@@6
	add	si, 2
	jmp	@@3
@@6:	push	si
	call	BEGIN_INSTANCE
	mov	ax, word ptr ds:[INIT_STRUC_TYPE]
	call	far ptr HANDLE_ADDRESS
	mov	si, offset EMIT_TABLE_MEMBER
	call	FOR_EACH_TABLE_MEMBER
	mov	word ptr ds:[DATA_ITEM_COUNT], ax
	mov	word ptr ds:[DATA_ITEM_COUNT_HIGH], dx
	call	STRUC_FILL_GAP
	call	FREE_NAMED_VALUES
	pop	si
	call	NEXT_TOKEN
	jb	@@7
	cmp	ax, word ptr ds:[SYM_RBRACE]	; "}"
	jne	@@7
	add	si, 2
	jmp	DATA_DUP_COUNT
@@7:	mov	cx, E_NEED_RIGHT_CURLY_BRACKET
	call	ERROR_REPORT
	jmp	DATA_DUP_COUNT
; EMIT_TABLE_MEMBER: FOR_EACH_TABLE_MEMBER's routine for one member of a table (its name AX, type
; code BL, its place in NEW_MEMBER_OFFSET and NEW_MEMBER_OFFSET_HIGH, its default in
; TABLE_VALUE_OPERAND): nothing for a static member (BH not 0); else the value given for it, or its
; default (CHECK_UNDEFINED_OPERAND), written at its place by DATA_ITEM_HANDLERS; nothing when it has
; neither.
EMIT_TABLE_MEMBER:	and	bh, bh
	jne	@@3
	push	bx
	push	dx
	mov	dx, ax
	call	FIND_NAMED_VALUE
	jae	@@1
	mov	ax, word ptr ds:[TABLE_VALUE_OPERAND]
	and	ax, ax
	je	@@2
	call	far ptr HANDLE_ADDRESS
	call	CHECK_UNDEFINED_OPERAND
	jmp	short @@2
@@1:	mov	word ptr ds:[TABLE_VALUE_OPERAND], ax
@@2:	pop	dx
	pop	bx
	cmp	word ptr ds:[TABLE_VALUE_OPERAND], 0
	je	@@3
	push	bx
	push	dx
	mov	ax, word ptr ds:[NEW_MEMBER_OFFSET]
	mov	dx, word ptr ds:[NEW_MEMBER_OFFSET_HIGH]
	call	STRUC_FILL_GAP
	pop	dx
	pop	bx
	and	bl, bl
	je	@@3
	cmp	bl, TC_STRUC
	je	@@3
	sub	bl, TC_TYPED+TC_BYTE
	xor	bh, bh
	shl	bx, 1
	mov	ax, word ptr ds:[TABLE_VALUE_OPERAND]
	call	far ptr HANDLE_ADDRESS
	jmp	word ptr [bx+DATA_ITEM_HANDLERS]
@@3:	ret
; STRUC_VALUE_ITEM: DATA_VALUE_HANDLER of a structure: "<value, ...>" (MEMBER_INIT_ROUTINES, the
; values read as the members are walked), "{member = value, ...}" (PARSE_NAMED_VALUES, then
; NAMED_INIT_ROUTINES), or a DUP (EXPECT_DUP); the instance is filled up to the structure's size and
; DATA_ITEM_COUNT gets it.
STRUC_VALUE_ITEM	label	near
	call	NEXT_TOKEN
	jb	@@7
	cmp	ax, word ptr ds:[SYM_LT]	; "<"
	jne	@@9
	add	si, 2
	mov	word ptr ds:[INIT_TOKEN_POS], si
	call	BEGIN_INSTANCE
	mov	ax, word ptr ds:[INIT_STRUC_TYPE]
	call	far ptr HANDLE_ADDRESS
	call	STRUC_DATA_ITEM
	mov	si, MEMBER_INIT_ROUTINES
	call	far ptr HANDLE_ADDRESS
	call	FOR_EACH_MEMBER
	mov	word ptr ds:[DATA_ITEM_COUNT], ax
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx
	call	STRUC_FILL_GAP
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jb	@@5
	cmp	ax, word ptr ds:[SYM_GT]	; ">"
	jne	@@4
	add	si, 2
	jmp	DATA_DUP_COUNT
@@4:	mov	cx, E_TOO_MANY_INITIAL_VALUES
	jmp	short @@6
@@5:	mov	cx, E_NEED_RIGHT_ANGLE_BRACKET
@@6:	call	ERROR_REPORT
	jmp	DATA_DUP_COUNT
@@7:	ret
@@8:	jmp	EXPECT_DUP
@@9:	cmp	ax, word ptr ds:[SYM_LBRACE]	; ">"
	jne	@@8
	add	si, 2
	call	PARSE_NAMED_VALUES
	push	si
	call	BEGIN_INSTANCE
	mov	ax, word ptr ds:[INIT_STRUC_TYPE]
	call	far ptr HANDLE_ADDRESS
	call	STRUC_DATA_ITEM
	mov	si, NAMED_INIT_ROUTINES
	call	far ptr HANDLE_ADDRESS
	call	FOR_EACH_MEMBER
	mov	word ptr ds:[DATA_ITEM_COUNT], ax
	mov	word ptr ds:[DATA_ITEM_COUNT_HIGH], dx
	call	STRUC_FILL_GAP
	call	FREE_NAMED_VALUES
	pop	si
	call	NEXT_TOKEN
	jb	@@10
	cmp	ax, word ptr ds:[SYM_RBRACE]	; "}"
	jne	@@10
	add	si, 2
	jmp	DATA_DUP_COUNT
@@10:	mov	cx, E_NEED_RIGHT_CURLY_BRACKET
	jmp	@@6
; PARSE_NAMED_VALUES, PARSE_NAMED_VALUE: the "member = value, ..." of a structure's "{...}": for
; each a pair kept (ADD_NAMED_VALUE), the member's data entry (MEMBER_DATA_LIST) and the place of
; the value's text; it ends at the first token that does not fit, left at SI. The structure is
; DATA_TYPE_SYMBOL.
PARSE_NAMED_VALUES:	mov	word ptr ds:[NAMED_VALUE_LIST], 0
PARSE_NAMED_VALUE:	call	NEXT_TOKEN
	jb	PARSE_NAMED_VALUES_RET
	call	NOT_A_NAME
	je	PARSE_NAMED_VALUES_RET
	add	si, 2
	push	dx
	call	NEXT_TOKEN
	pop	dx
	jb	PARSE_NAMED_VALUES_RET
	cmp	ax, word ptr ds:[KW_EQUALS]	; "="
	jne	PARSE_NAMED_VALUES_RET
	add	si, 2
	mov	ax, word ptr ds:[DATA_TYPE_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	mov	ax, dx
	call	MEMBER_DATA_LIST
; STORE_MEMBER_VALUE: the value at SI read past (NEED_EXPRESSION) and its place kept for the data
; entry AX (not when 0); after a "," the next pair.
STORE_MEMBER_VALUE:	push	ax
	push	si
	mov	word ptr ds:[INIT_TOKEN_POS], si
	call	NEED_EXPRESSION
	pop	dx
	pop	di
	and	di, di
	je	@@1
	call	ADD_NAMED_VALUE
@@1:	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jb	PARSE_NAMED_VALUES_RET
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	jne	PARSE_NAMED_VALUES_RET
	add	si, 2
	jmp	PARSE_NAMED_VALUE
PARSE_NAMED_VALUES_RET:	ret
; ADD_NAMED_VALUE: the pair of member DI and value DX added to the list at NAMED_VALUE_LIST, with a
; new block when the first one is full.
ADD_NAMED_VALUE:	mov	cx, word ptr ds:[NAMED_VALUE_LIST]
	jcxz	@@1
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+NVAL_USED]
	add	ax, NVAL_PAIR
	cmp	ax, 10h
	jbe	@@2
@@1:	push	di
	push	dx
	mov	ax, 1
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	call	far ptr HANDLE_ADDRESS
	mov	cx, word ptr ds:[NAMED_VALUE_LIST]
	mov	word ptr es:[bp+NVAL_NEXT], cx
	mov	word ptr ds:[NAMED_VALUE_LIST], ax
	mov	word ptr es:[bp+NVAL_USED], NVAL_FIRST
	pop	dx
	pop	di
@@2:	mov	bx, bp
	add	bx, word ptr es:[bp+NVAL_USED]
	add	word ptr es:[bp+NVAL_USED], NVAL_PAIR
	mov	word ptr es:[bx], di
	mov	word ptr es:[bx+2], dx
	ret
; FIND_NAMED_VALUE: AX = the value kept for the member DX in the list at NAMED_VALUE_LIST; carry
; when there is none.
FIND_NAMED_VALUE:	mov	cx, word ptr ds:[NAMED_VALUE_LIST]
@@1:	jcxz	@@4
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	bx, NVAL_FIRST
@@2:	cmp	bx, word ptr es:[bp+NVAL_USED]
	je	@@3
	add	bx, bp
	cmp	dx, word ptr es:[bx]
	je	@@5
	sub	bx, bp
	add	bx, NVAL_PAIR
	jmp	@@2
@@3:	mov	cx, word ptr es:[bp+NVAL_NEXT]
	jmp	@@1
@@4:	stc
	ret
@@5:	mov	ax, word ptr es:[bx+2]
	ret
; FREE_NAMED_VALUES: the blocks of the list at NAMED_VALUE_LIST freed.
FREE_NAMED_VALUES:	mov	cx, word ptr ds:[NAMED_VALUE_LIST]
@@1:	jcxz	@@2
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	word ptr es:[bp+NVAL_NEXT]
	mov	dx, 1
	call	far ptr FREE_BLOCK
	pop	cx
	jmp	@@1
@@2:	ret
; PARSE_RECORD_VALUE: DX:AX = the value of the record ES:BP given at SI as "<value, ...>" or "{field
; = value, ...}" (RECORD_BRACE_VALUE), its fields packed together by RECORD_DEFAULT_VALUE; carry
; when there is no "<" or "{".
PARSE_RECORD_VALUE:	call	NEXT_TOKEN
	jb	@@1
	cmp	ax, word ptr ds:[SYM_LT]	; "<"
	je	@@2
	cmp	ax, word ptr ds:[SYM_LBRACE]	; "{"
	je	RECORD_BRACE_VALUE
@@1:	stc
	ret
@@2:	add	si, 2
	mov	word ptr ds:[INIT_TOKEN_POS], si
	mov	si, offset INIT_NEXT_FIELD
	call	RECORD_DEFAULT_VALUE
	push	dx
	push	ax
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jb	ERROR_RECORD_NEED_ANGLE
	cmp	ax, word ptr ds:[SYM_GT]	; ">"
	jne	ERROR_RECORD_TOO_MANY
	add	si, 2
; RECORD_VALUE_DONE: the end of PARSE_RECORD_VALUE: the value off the stack, carry clear.
RECORD_VALUE_DONE:	pop	ax
	pop	dx
	clc
	ret
; ERROR_RECORD_TOO_MANY, ERROR_RECORD_NEED_ANGLE, ERROR_RECORD_VALUE: the same after an error (the
; last with the number in CX).
ERROR_RECORD_TOO_MANY:	mov	cx, E_TOO_MANY_INITIAL_VALUES
	jmp	short ERROR_RECORD_VALUE
ERROR_RECORD_NEED_ANGLE:	mov	cx, E_NEED_RIGHT_ANGLE_BRACKET
ERROR_RECORD_VALUE:	call	ERROR_REPORT
	jmp	RECORD_VALUE_DONE
; RECORD_BRACE_VALUE, RECORD_BRACE_END: the "{field = value, ...}" of a record: the place of each
; value's text kept by the field's name (FIND_RECORD_FIELD checks that the record has it); then the
; value is made with RECORD_NAMED_FIELD, the list freed and "}" expected
; (E_NEED_RIGHT_CURLY_BRACKET).
RECORD_BRACE_VALUE:	add	si, 2
	push	es
	push	bp
	mov	word ptr ds:[NAMED_VALUE_LIST], 0
@@1:	call	NEXT_TOKEN
	jb	RECORD_BRACE_END
	call	NOT_A_NAME
	je	RECORD_BRACE_END
	add	si, 2
	push	dx
	call	NEXT_TOKEN
	pop	dx
	jb	RECORD_BRACE_END
	cmp	ax, word ptr ds:[KW_EQUALS]	; "="
	jne	RECORD_BRACE_END
	add	si, 2
	pop	bp
	pop	es
	push	es
	push	bp
	push	dx
	mov	ax, dx
	call	FIND_RECORD_FIELD
	push	si
	mov	word ptr ds:[INIT_TOKEN_POS], si
	call	NEED_EXPRESSION
	pop	dx
	pop	di
	call	ADD_NAMED_VALUE
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jb	RECORD_BRACE_END
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	jne	RECORD_BRACE_END
	add	si, 2
	jmp	@@1
RECORD_BRACE_END:	pop	bp
	pop	es
	push	si
	mov	si, offset RECORD_NAMED_FIELD
	call	RECORD_DEFAULT_VALUE
	pop	si
	push	dx
	push	ax
	call	FREE_NAMED_VALUES
	call	NEXT_TOKEN
	jb	@@1
	cmp	ax, word ptr ds:[SYM_RBRACE]	; "}"
	jne	@@1
	add	si, 2
	jmp	RECORD_VALUE_DONE
@@1:	mov	cx, E_NEED_RIGHT_CURLY_BRACKET
	jmp	ERROR_RECORD_VALUE
; RECORD_NAMED_FIELD: RECORD_DEFAULT_VALUE's routine for the field BX of a "{...}": its value read
; from the place kept for it (on into INIT_NEXT_FIELD), or its default DX:AX when none was given.
RECORD_NAMED_FIELD:	push	dx
	push	ax
	mov	dx, bx
	call	FIND_NAMED_VALUE
	jae	@@1
	pop	ax
	pop	dx
	ret
@@1:	mov	si, ax
	mov	word ptr ds:[INIT_TOKEN_POS], si
	pop	ax
	pop	dx
; INIT_NEXT_FIELD, INIT_SKIP_COMMA, INIT_FIELD_DONE: RECORD_DEFAULT_VALUE's routine (SI =
; INIT_NEXT_FIELD, from PARSE_RECORD_VALUE) for one field of a record's "<...>" initializer at
; INIT_TOKEN_POS: DX:AX (the field's default) replaced by the value given (PARSE_OPERAND_RAW,
; OPERAND_VALUE), or kept for an empty field (","), "?", ">", "}" or the end of the line;
; INIT_SKIP_COMMA steps past a following ","; INIT_FIELD_DONE stores the place back in
; INIT_TOKEN_POS.
INIT_NEXT_FIELD:	push	dx
	push	ax
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jb	INIT_FIELD_DONE
	cmp	ax, word ptr ds:[SYM_GT]	; ">"
	je	INIT_FIELD_DONE
	cmp	ax, word ptr ds:[SYM_RBRACE]	; "}"
	je	INIT_FIELD_DONE
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	je	INIT_FIELD_POP
	cmp	ax, word ptr ds:[SYM_QUESTION]	; "?"
	je	INIT_SKIP_TOKEN
	call	PARSE_OPERAND_RAW
	jb	INIT_FIELD_DONE
	call	OPERAND_VALUE
	mov	dx, cx
	pop	cx
	pop	cx
INIT_SKIP_COMMA:	push	dx
	push	ax
	call	NEXT_TOKEN
	jb	INIT_FIELD_DONE
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	jne	INIT_FIELD_DONE
	add	si, 2
INIT_FIELD_DONE:	pop	ax
	pop	dx
	mov	word ptr ds:[INIT_TOKEN_POS], si
	ret
; INIT_SKIP_TOKEN, INIT_FIELD_POP: INIT_NEXT_FIELD's "?" (INIT_SKIP_TOKEN steps over it) or empty
; field (","): the field's default DX:AX it saved is popped back unchanged, then INIT_SKIP_COMMA.
INIT_SKIP_TOKEN:	add	si, 2
INIT_FIELD_POP:	pop	ax
	pop	dx
	jmp	INIT_SKIP_COMMA
; BEGIN_INSTANCE: an instance of a structure or table begins at the location counter, kept in
; DUP_REPEAT_COUNT; CLEAR_EMITTED.
BEGIN_INSTANCE:	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr ds:[DUP_REPEAT_COUNT], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER_HIGH]
	mov	word ptr ds:[DUP_REPEAT_COUNT_HIGH], ax
	jmp	CLEAR_EMITTED
; SET_MEMBER_LOCATION: DATA_ITEM_COUNT = the place of the member at offset DX:BX of the instance.
SET_MEMBER_LOCATION:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT_HIGH]
	mov	word ptr ds:[DATA_ITEM_COUNT], bx
	mov	word ptr ds:[DATA_ITEM_COUNT_HIGH], dx
	ret
; WALK_DUP_MEMBERS: FOR_EACH_MEMBER over the DUP block ES:BP with the routines SI, the instance
; start (DUP_REPEAT_COUNT) 0 meanwhile, as places in a DUP block count from its own start.
WALK_DUP_MEMBERS:	push	word ptr ds:[DUP_REPEAT_COUNT_HIGH]
	push	word ptr ds:[DUP_REPEAT_COUNT]
	xor	ax, ax
	mov	word ptr ds:[DUP_REPEAT_COUNT], ax
	mov	word ptr ds:[DUP_REPEAT_COUNT_HIGH], ax
	push	es
	push	bp
	call	FOR_EACH_MEMBER
	pop	bp
	pop	es
	pop	word ptr ds:[DUP_REPEAT_COUNT]
	pop	word ptr ds:[DUP_REPEAT_COUNT_HIGH]
	ret
; WALK_NESTED_MEMBERS: FOR_EACH_MEMBER over the data list ES:BP with the routines SI; the location
; counter is set to the end of the instance and STRUC_SIZE_SO_FAR to the bytes from where it stood.
WALK_NESTED_MEMBERS:	push	word ptr ds:[LOCATION_COUNTER_HIGH]
	push	word ptr ds:[LOCATION_COUNTER]
	push	es
	push	bp
	call	FOR_EACH_MEMBER
	pop	bp
	pop	es
	add	ax, word ptr ds:[DUP_REPEAT_COUNT]
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT_HIGH]
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	word ptr ds:[LOCATION_COUNTER_HIGH], dx
	pop	word ptr ds:[STRUC_SIZE_SO_FAR]
	pop	word ptr ds:[STRUC_SIZE_SO_FAR_HIGH]
	sub	ax, word ptr ds:[STRUC_SIZE_SO_FAR]
	sbb	dx, word ptr ds:[STRUC_SIZE_SO_FAR_HIGH]
	mov	word ptr ds:[STRUC_SIZE_SO_FAR], ax
	mov	word ptr ds:[STRUC_SIZE_SO_FAR_HIGH], dx
	ret
; STRUC_FILL_GAP, FILL_TO_ITEM_COUNT: in a structure instance, the bytes from the location counter
; up to a member reserved as a DUP of single bytes (NOTE_DUP_START, RESERVE_BYTES, NOTE_DUP_END;
; nothing when already there): STRUC_FILL_GAP up to the instance start (DUP_REPEAT_COUNT) plus the
; offset DX:AX; FILL_TO_ITEM_COUNT up to DATA_ITEM_COUNT, ES:BP kept, carry clear when done, and
; "One non-null field allowed per union expansion" (E_ONE_FIELD_PER_UNION) with carry when the
; location counter is already past it.
STRUC_FILL_GAP:	add	ax, word ptr ds:[DUP_REPEAT_COUNT]
	add	dx, word ptr ds:[DUP_REPEAT_COUNT+2]
	sub	ax, word ptr ds:[LOCATION_COUNTER]
	sbb	dx, word ptr ds:[LOCATION_COUNTER+2]
	mov	cx, ax
	or	cx, dx
	jne	@@1
	ret
@@1:	mov	cx, dx
	call	NOTE_DUP_START
	mov	ax, 1
	call	RESERVE_BYTES
	jmp	NOTE_DUP_END
; ENTRY_HAS_DATA: carry when the DUP block or nested structure ES:BP holds data, not only reserved
; room (MEMBER_DATA_ROUTINES); ES:BP kept.
ENTRY_HAS_DATA:	push	es
	push	bp
	mov	si, MEMBER_DATA_ROUTINES
	call	FOR_EACH_MEMBER
	pop	bp
	pop	es
	ret
FILL_TO_ITEM_COUNT:	mov	ax, word ptr ds:[DATA_ITEM_COUNT]
	mov	cx, word ptr ds:[DATA_ITEM_COUNT+2]
	sub	ax, word ptr ds:[LOCATION_COUNTER]
	sbb	cx, word ptr ds:[LOCATION_COUNTER+2]
	jb	@@2
	mov	bx, ax
	or	bx, cx
	jne	@@1
	ret
@@1:	push	es
	push	bp
	call	NOTE_DUP_START
	mov	ax, 1
	call	RESERVE_BYTES
	call	NOTE_DUP_END
	pop	bp
	pop	es
	clc
	ret
@@2:	mov	cx, E_ONE_FIELD_PER_UNION
	call	ERROR_REPORT
	stc
	ret
; NEED_EXPRESSION: the value at INIT_TOKEN_POS parsed (PARSE_OPERAND_RAW) and INIT_TOKEN_POS moved
; past it; when there is none, "Need expression" (E_NEED_EXPRESSION) and an empty operand
; (NEW_OPERAND); ES:BP the operand. AX and CX kept.
NEED_EXPRESSION:	push	ax
	push	cx
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	PARSE_OPERAND_RAW
	mov	word ptr ds:[INIT_TOKEN_POS], si
	jae	@@1
	mov	cx, E_NEED_EXPRESSION
	call	ERROR_REPORT
	call	NEW_OPERAND
@@1:	pop	cx
	pop	ax
	ret
; STOP_MEMBER_WALK: a FOR_EACH_MEMBER routine that stops the walk (carry).
STOP_MEMBER_WALK:	stc
	ret
; INIT_NESTED_STRUCTURE: MEMBER_INIT_ROUTINES for a nested structure: its own "<...>" at
; INIT_TOKEN_POS by the same routines; when there is none, its defaults if it holds data
; (NESTED_DEFAULT_ROUTINES); "?" nothing. When the place is already taken (a union's second field)
; its values are passed over (NESTED_SKIP_ROUTINES). A following "," is stepped over; carry clear.
INIT_NESTED_STRUCTURE:	call	SET_MEMBER_LOCATION
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jb	@@9
	cmp	ax, word ptr ds:[SYM_GT]	; ">"
	je	@@9
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	je	@@9
	cmp	ax, word ptr ds:[SYM_QUESTION]	; "?"
	je	@@8
	cmp	ax, word ptr ds:[SYM_LT]	; "<"
	jne	@@1
	add	si, 2
	mov	word ptr ds:[INIT_TOKEN_POS], si
	jmp	short @@2
@@1:	mov	cx, E_NEED_ANGLE_BRACKETS
	call	ERROR_REPORT
@@2:	call	FILL_TO_ITEM_COUNT
	jb	@@3
	mov	si, MEMBER_INIT_ROUTINES
	call	FOR_EACH_MEMBER
	call	STRUC_FILL_GAP
	jmp	short @@4
@@3:	mov	si, NESTED_SKIP_ROUTINES
	call	FOR_EACH_MEMBER
@@4:	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jb	@@6
	cmp	ax, word ptr ds:[SYM_GT]	; ">"
	jne	@@5
	add	si, 2
	jmp	short @@12
@@5:	mov	cx, E_TOO_MANY_INITIAL_VALUES
	jmp	short @@7
@@6:	mov	cx, E_NEED_RIGHT_ANGLE_BRACKET
@@7:	call	ERROR_REPORT
	jmp	short @@12
@@8:	add	si, 2
	jmp	short @@12
@@9:	call	ENTRY_HAS_DATA
	jae	@@11
	call	FILL_TO_ITEM_COUNT
	jb	@@10
	mov	si, NESTED_DEFAULT_ROUTINES
	call	FOR_EACH_MEMBER
	call	STRUC_FILL_GAP
	jmp	short @@11
@@10:	mov	si, NESTED_SKIP_ROUTINES
	call	FOR_EACH_MEMBER
@@11:	mov	si, word ptr ds:[INIT_TOKEN_POS]
@@12:	call	NEXT_TOKEN
	jb	@@13
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	jne	@@13
	add	si, 2
@@13:	mov	word ptr ds:[INIT_TOKEN_POS], si
	clc
	ret
; INIT_DUP_BLOCK: MEMBER_INIT_ROUTINES for a DUP block, the form each data member has: the value at
; INIT_TOKEN_POS written over its entries (MEMBER_VALUE_ROUTINES; "Illegal override in structure"
; when bytes are left over), the defaults (STRUC_DEFAULT_ROUTINES) when there is none and it holds
; data, "?" nothing. A following "," is stepped over; carry clear.
INIT_DUP_BLOCK:	call	SET_MEMBER_LOCATION
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jb	@@4
	cmp	ax, word ptr ds:[SYM_GT]	; ">"
	je	@@4
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	je	@@4
	cmp	ax, word ptr ds:[SYM_QUESTION]	; "?"
	je	@@3
	call	FILL_TO_ITEM_COUNT
	jb	@@2
	push	word ptr ds:[INIT_MEMBER_COUNT]
	push	word ptr ds:[INIT_VALUE_LEFT]
	mov	word ptr ds:[INIT_MEMBER_COUNT], 0
	mov	word ptr ds:[INIT_VALUE_LEFT], 0
	mov	si, MEMBER_VALUE_ROUTINES
	call	FOR_EACH_MEMBER
	cmp	word ptr ds:[INIT_VALUE_LEFT], 0
	je	@@1
	mov	cx, E_ILLEGAL_STRUCTURE_OVERRIDE
	call	ERROR_REPORT
@@1:	pop	word ptr ds:[INIT_VALUE_LEFT]
	pop	word ptr ds:[INIT_MEMBER_COUNT]
	jmp	short @@5
@@2:	mov	si, MEMBER_SKIP_ROUTINES
	call	FOR_EACH_MEMBER
	jmp	short @@5
@@3:	add	si, 2
	jmp	short @@6
@@4:	call	ENTRY_HAS_DATA
	jae	@@5
	call	FILL_TO_ITEM_COUNT
	jb	@@8
	mov	si, STRUC_DEFAULT_ROUTINES
	call	FOR_EACH_MEMBER
@@5:	mov	si, word ptr ds:[INIT_TOKEN_POS]
@@6:	call	NEXT_TOKEN
	jb	@@7
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	jne	@@7
	add	si, 2
@@7:	mov	word ptr ds:[INIT_TOKEN_POS], si
@@8:	clc
	ret
; INIT_NAMED_STRUCTURE: NAMED_INIT_ROUTINES for a nested structure: its members by the same
; routines, when one of them has a value or data (NAMED_DATA_ROUTINES); carry clear.
INIT_NAMED_STRUCTURE:	call	SET_MEMBER_LOCATION
	push	es
	push	bp
	mov	si, NAMED_DATA_ROUTINES
	call	FOR_EACH_MEMBER
	pop	bp
	pop	es
	jae	INIT_NAMED_STRUCTURE_RET
	call	FILL_TO_ITEM_COUNT
	jb	SKIP_NESTED_VALUES
	mov	si, NAMED_INIT_ROUTINES
	call	FOR_EACH_MEMBER
	call	STRUC_FILL_GAP
; INIT_NAMED_STRUCTURE_RET: the end of INIT_NAMED_STRUCTURE, also taken when the structure has
; nothing to write.
INIT_NAMED_STRUCTURE_RET:	clc
	ret
; SKIP_NESTED_VALUES: INIT_NAMED_STRUCTURE when the place is already taken: NESTED_SKIP_ROUTINES
; over the entries.
SKIP_NESTED_VALUES:	mov	si, NESTED_SKIP_ROUTINES
	jmp	FOR_EACH_MEMBER
; INIT_NAMED_DUP: NAMED_INIT_ROUTINES for a DUP block: the value kept for it (FIND_NAMED_VALUE by
; its entry ES:BP) written by INIT_NAMED_DUP_VALUE, "?" nothing, none given INIT_NAMED_DUP_DEFAULT.
INIT_NAMED_DUP:	call	SET_MEMBER_LOCATION
	push	es
	push	bp
	call	far ptr ADDRESS_HANDLE
	mov	dx, ax
	call	FIND_NAMED_VALUE
	pop	bp
	pop	es
	jb	INIT_NAMED_DUP_DEFAULT
	mov	si, ax
	mov	word ptr ds:[INIT_TOKEN_POS], si
	call	NEXT_TOKEN
	jb	INIT_NAMED_DUP_DEFAULT
	cmp	ax, word ptr ds:[SYM_QUESTION]	; "?"
	je	INIT_NAMED_DUP_DONE
	call	FILL_TO_ITEM_COUNT
	jb	SKIP_MEMBER_VALUES
; INIT_NAMED_DUP_VALUE, INIT_NAMED_DUP_DONE: the value at INIT_TOKEN_POS written over the entries of
; the DUP block ES:BP as in INIT_DUP_BLOCK; carry clear.
INIT_NAMED_DUP_VALUE:	push	word ptr ds:[INIT_MEMBER_COUNT]
	push	word ptr ds:[INIT_VALUE_LEFT]
	mov	word ptr ds:[INIT_MEMBER_COUNT], 0
	mov	word ptr ds:[INIT_VALUE_LEFT], 0
	mov	si, MEMBER_VALUE_ROUTINES
	call	FOR_EACH_MEMBER
	cmp	word ptr ds:[INIT_VALUE_LEFT], 0
	je	@@1
	mov	cx, E_ILLEGAL_STRUCTURE_OVERRIDE
	call	ERROR_REPORT
@@1:	pop	word ptr ds:[INIT_VALUE_LEFT]
	pop	word ptr ds:[INIT_MEMBER_COUNT]
INIT_NAMED_DUP_DONE:	clc
	ret
; SKIP_MEMBER_VALUES: INIT_NAMED_DUP when the place is already taken: MEMBER_SKIP_ROUTINES over the
; entries.
SKIP_MEMBER_VALUES:	mov	si, MEMBER_SKIP_ROUTINES
	jmp	FOR_EACH_MEMBER
; INIT_NAMED_DUP_DEFAULT: the defaults of the DUP block ES:BP (STRUC_DEFAULT_ROUTINES), when it
; holds data and its place is free.
INIT_NAMED_DUP_DEFAULT:	call	ENTRY_HAS_DATA
	jae	INIT_NAMED_DUP_DONE
	call	FILL_TO_ITEM_COUNT
	jb	INIT_NAMED_DUP_DONE
	mov	si, STRUC_DEFAULT_ROUTINES
	jmp	FOR_EACH_MEMBER
; MEMBER_SIZE_DUP, MEMBER_SIZE_DATA, MEMBER_SIZE_SKIP: MEMBER_SIZE_ROUTINES (entry kinds as at
; MEMBER_INIT_ROUTINES): an entry's size added to INIT_MEMBER_SIZE: a nested DUP block's entries'
; size times its count AX:CX (MUL_32_RESULT), data bytes or reserved room CX (the carry is added to
; the low word again at MEMBER_SIZE_DATA (*1), not to the high word), a fixup nothing
; (MEMBER_SIZE_SKIP); a nested data list stops the walk (STOP_MEMBER_WALK).
MEMBER_SIZE_DUP:	push	word ptr ds:[INIT_MEMBER_SIZE_HIGH]
	push	word ptr ds:[INIT_MEMBER_SIZE]
	push	cx
	push	ax
	xor	ax, ax
	mov	word ptr ds:[INIT_MEMBER_SIZE], ax
	mov	word ptr ds:[INIT_MEMBER_SIZE+2], ax
	mov	si, MEMBER_SIZE_ROUTINES
	call	FOR_EACH_MEMBER
	pop	si
	pop	di
	mov	bx, word ptr ds:[INIT_MEMBER_SIZE]
	mov	cx, word ptr ds:[INIT_MEMBER_SIZE+2]
	call	far ptr MUL_32_RESULT
	pop	ax
	pop	dx
	add	ax, bx
	adc	dx, cx
	mov	word ptr ds:[INIT_MEMBER_SIZE], ax
	mov	word ptr ds:[INIT_MEMBER_SIZE+2], dx
	ret
MEMBER_SIZE_DATA:	add	word ptr ds:[INIT_MEMBER_SIZE], cx
	adc	word ptr ds:[INIT_MEMBER_SIZE], 0	; (*1)
MEMBER_SIZE_SKIP:	ret
; INIT_DUP_VALUE, INIT_DATA_VALUE, INIT_ADDRESS_VALUE: MEMBER_VALUE_ROUTINES (entry kinds as at
; MEMBER_INIT_ROUTINES), walked over the entries of a DUP block given a value (INIT_DUP_BLOCK): the
; first data entry takes the value (NEED_EXPRESSION, then INIT_VALUE_HANDLERS by the entry's size
; CX, ERROR_STRUCT_OVERRIDE for a size no data item has), the entries its extra bytes cover are
; skipped (INIT_VALUE_LEFT), and the rest get their defaults (INIT_DATA_DEFAULT, EMIT_DUP_DEFAULTS;
; INIT_MEMBER_COUNT counts the entries done). INIT_DUP_VALUE, a nested DUP block: as the first entry
; only a DUP of single bytes takes the value (DATA_ITEM_DB, so a string), the rest of its count
; filled with its defaults; otherwise, or when value bytes are left over, "Illegal override in
; structure" (E_ILLEGAL_STRUCTURE_OVERRIDE) and its defaults: it returns carry with the count CX:AX
; still to be filled, for its callers INIT_DUP_OR_DEFAULTS (EMIT_DUP_DEFAULTS) and COPY_DUP_VALUE
; (COPY_DUP_BLOCK). INIT_ADDRESS_VALUE: a fixup noted only once the value is placed
; (INIT_MEMBER_COUNT not zero). A nested data list stops the walk.
INIT_DUP_VALUE:	cmp	word ptr ds:[INIT_VALUE_LEFT], 0
	jne	@@2
	cmp	word ptr ds:[INIT_MEMBER_COUNT], 0
	jne	@@3
	push	cx
	push	ax
	push	es
	push	bp
	xor	ax, ax
	mov	word ptr ds:[INIT_MEMBER_SIZE], ax
	mov	word ptr ds:[INIT_MEMBER_SIZE+2], ax
	mov	si, MEMBER_SIZE_ROUTINES
	call	FOR_EACH_MEMBER
	call	NEED_EXPRESSION
	cmp	word ptr ds:[INIT_MEMBER_SIZE+2], 0
	jne	@@1
	cmp	word ptr ds:[INIT_MEMBER_SIZE], 1
	jne	@@1
	call	DATA_ITEM_DB
	pop	bp
	pop	es
	mov	dx, ax
	pop	ax
	pop	cx
	sub	ax, dx
	sbb	cx, 0
	jb	@@2
	jne	@@3
	and	ax, ax
	jne	@@3
	inc	word ptr ds:[INIT_MEMBER_COUNT]
	ret
@@1:	pop	bp
	pop	es
	pop	ax
	pop	cx
@@2:	mov	word ptr ds:[INIT_VALUE_LEFT], 0
	push	cx
	mov	cx, E_ILLEGAL_STRUCTURE_OVERRIDE
	call	ERROR_REPORT
	pop	cx
@@3:	inc	word ptr ds:[INIT_MEMBER_COUNT]
	stc
	ret
; INIT_DUP_OR_DEFAULTS: MEMBER_VALUE_ROUTINES for a nested DUP block: INIT_DUP_VALUE, then its
; defaults for what is left.
INIT_DUP_OR_DEFAULTS:	call	INIT_DUP_VALUE
	jb	EMIT_DUP_DEFAULTS
	ret
INIT_DATA_VALUE:	mov	ax, word ptr ds:[INIT_VALUE_LEFT]
	and	ax, ax
	jne	@@1
	cmp	word ptr ds:[INIT_MEMBER_COUNT], 0
	jne	INIT_DATA_DEFAULT
	call	NEED_EXPRESSION
	inc	word ptr ds:[INIT_MEMBER_COUNT]
	cmp	cx, 0Bh
	jae	ERROR_STRUCT_OVERRIDE
	mov	bx, cx
	shl	bx, 1
	push	cx
	call	word ptr [bx+INIT_VALUE_HANDLERS]
	pop	cx
@@1:	sub	ax, cx
	mov	word ptr ds:[INIT_VALUE_LEFT], ax
	ret
; ERROR_STRUCT_OVERRIDE: "Illegal override in structure" (E_ILLEGAL_STRUCTURE_OVERRIDE; CX kept),
; then on into INIT_DATA_DEFAULT; INIT_VALUE_HANDLERS's entry for the sizes no data item has, also
; jumped to by INIT_DATA_VALUE for a size of 0Bh or more. Both come after NEED_EXPRESSION, so ES:BP
; is the parsed operand by then, not the entry, and the CX bytes INIT_COPY_VALUE copies from ES:DI
; are not the entry's default bytes (inferred).
ERROR_STRUCT_OVERRIDE:	push	cx
	mov	cx, E_ILLEGAL_STRUCTURE_OVERRIDE
	call	ERROR_REPORT
	pop	cx
; INIT_DATA_DEFAULT: a data entry (bytes or reserved room) of a DUP block given a value, once the
; value has been placed (INIT_DATA_VALUE with INIT_MEMBER_COUNT not zero) or after
; ERROR_STRUCT_OVERRIDE: counted (INIT_MEMBER_COUNT), and CX bytes at ES:DI emitted
; (INIT_COPY_VALUE). From INIT_DATA_VALUE for data bytes, that is the entry's default (ES:BP the
; entry, DI = 0Eh from FOR_EACH_MEMBER). FOR_EACH_MEMBER does not load DI for reserved room, and
; after ERROR_STRUCT_OVERRIDE ES:BP is the parsed operand. In MASM mode a one-byte entry gets a
; blank instead (ES:DI = SS:BLANK_TEXT), so a short string is padded with blanks (inferred); carry
; clear.
INIT_DATA_DEFAULT:	inc	word ptr ds:[INIT_MEMBER_COUNT]
	cmp	cx, 1
	jne	@@1
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@2
@@1:	call	INIT_COPY_VALUE
	clc
	ret
@@2:	push	ss
	pop	es
	mov	di, BLANK_TEXT
	jmp	@@1
INIT_ADDRESS_VALUE:	cmp	word ptr ds:[INIT_MEMBER_COUNT], 0
	jne	INIT_ADDRESS
	ret
; EMIT_DUP_DEFAULTS: STRUC_DEFAULT_ROUTINES for a nested DUP block (count CX:AX): its entries with
; their defaults, no initializer read, between NOTE_DUP_START and NOTE_DUP_END; carry clear.
EMIT_DUP_DEFAULTS:	push	es
	push	bp
	call	NOTE_DUP_START
	pop	bp
	pop	es
	mov	si, STRUC_DEFAULT_ROUTINES
	call	FOR_EACH_MEMBER
	call	NOTE_DUP_END
	clc
	ret
; INIT_RESERVED: a member of no value ("?"): CX bytes reserved (RESERVE_BYTES); carry clear to go
; on.
INIT_RESERVED:	mov	ax, cx
	call	RESERVE_BYTES
	clc
	ret
; INIT_ADDRESS: an address member: its offset BX:DX plus the instance start (DUP_REPEAT_COUNT) noted
; as a fixup.
INIT_ADDRESS:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]
	call	NOTE_ADDRESS_FIXUP
	clc
	ret
; COPY_DUP_VALUE: COPY_VALUE_ROUTINES for a nested DUP block: INIT_DUP_VALUE, then COPY_DUP_BLOCK
; for what is left.
COPY_DUP_VALUE:	call	INIT_DUP_VALUE
	jb	COPY_DUP_BLOCK
	ret
; COPY_DUP_BLOCK: MEMBER_EMIT_ROUTINES for a DUP block (count CX:AX) of a structure copied into the
; one being defined (NESTED_STRUC_STATEMENT): a new block with the value kept for it
; (COPY_VALUE_ROUTINES), only room for "?" (MEMBER_RESERVE_ROUTINES), or its defaults; then
; END_COPIED_DUP.
COPY_DUP_BLOCK:	push	es
	push	bp
	call	NOTE_DUP_START
	pop	bp
	pop	es
	push	es
	push	bp
	call	far ptr ADDRESS_HANDLE
	mov	dx, ax
	call	FIND_NAMED_VALUE
	pop	bp
	pop	es
	jb	@@2
	mov	si, ax
	mov	word ptr ds:[INIT_TOKEN_POS], si
	call	NEXT_TOKEN
	jb	@@2
	cmp	ax, word ptr ds:[SYM_QUESTION]	; "?"
	je	@@1
	mov	word ptr ds:[INIT_MEMBER_COUNT], 0
	mov	word ptr ds:[INIT_VALUE_LEFT], 0
	mov	si, COPY_VALUE_ROUTINES
	call	WALK_DUP_MEMBERS
	cmp	word ptr ds:[INIT_VALUE_LEFT], 0
	je	@@4
	mov	cx, E_ILLEGAL_STRUCTURE_OVERRIDE
	call	ERROR_REPORT
	jmp	short @@4
@@1:	mov	si, MEMBER_RESERVE_ROUTINES
	jmp	short @@3
@@2:	mov	si, MEMBER_EMIT_ROUTINES
@@3:	call	WALK_DUP_MEMBERS
@@4:	jmp	short END_COPIED_DUP
; COPY_NESTED_STRUCTURE: MEMBER_EMIT_ROUTINES for a nested structure: copied with its values and
; defaults (WALK_NESTED_STRUCTURE).
COPY_NESTED_STRUCTURE:	mov	si, MEMBER_EMIT_ROUTINES
	jmp	short WALK_NESTED_STRUCTURE
; RESERVE_DUP_MEMBERS: MEMBER_RESERVE_ROUTINES for a DUP block (count CX:AX): a new block with only
; room.
RESERVE_DUP_MEMBERS:	push	es
	push	bp
	call	NOTE_DUP_START
	pop	bp
	pop	es
	mov	si, MEMBER_RESERVE_ROUTINES
	call	WALK_DUP_MEMBERS
; END_COPIED_DUP: the new block made the data entry of the member of CURRENT_STRUCTURE that had the
; copied one ES:BP (REPLACE_MEMBER_DATA_LIST), then NOTE_DUP_END; carry clear.
END_COPIED_DUP:	call	far ptr ADDRESS_HANDLE
	mov	bx, ax
	mov	ax, word ptr ds:[CURRENT_STRUCTURE]
	call	far ptr HANDLE_ADDRESS
	mov	ax, bx
	call	REPLACE_MEMBER_DATA_LIST
	call	NOTE_DUP_END
; SKIP_ADDRESS_MEMBER: MEMBER_RESERVE_ROUTINES for a fixup: nothing; carry clear.
SKIP_ADDRESS_MEMBER:	clc
	ret
; RESERVE_NESTED_STRUCTURE: MEMBER_RESERVE_ROUTINES for a nested structure: only its room.
RESERVE_NESTED_STRUCTURE:	mov	si, MEMBER_RESERVE_ROUTINES
; WALK_NESTED_STRUCTURE: a nested structure opened in the one being defined, the entries of ES:BP
; copied into it by the routines SI, and closed; carry clear.
WALK_NESTED_STRUCTURE:	push	si
	push	es
	push	bp
	xor	bl, bl
	call	OPEN_NESTED_STRUCTURE
	pop	bp
	pop	es
	pop	si
	call	WALK_NESTED_MEMBERS
	call	FINISH_STRUCTURE
	clc
	ret
; EMIT_NESTED_STRUCTURE, EMIT_DATA_MEMBER: NESTED_DEFAULT_ROUTINES for a nested structure and a DUP
; block: placed at offset DX:BX of the instance and written with the defaults
; (STRUC_DEFAULT_ROUTINES), only when it holds data (ENTRY_HAS_DATA) and FILL_TO_ITEM_COUNT finds
; the place free; the structure is then filled up to its end. EMIT_DATA_MEMBER still asks the zero
; flag, though FILL_TO_ITEM_COUNT gives its answer in the carry.
EMIT_NESTED_STRUCTURE:	call	SET_MEMBER_LOCATION
	call	ENTRY_HAS_DATA
	jae	EMIT_MEMBER_DONE
	call	FILL_TO_ITEM_COUNT
	jb	EMIT_MEMBER_DONE
	mov	si, STRUC_DEFAULT_ROUTINES
	call	FOR_EACH_MEMBER
	call	STRUC_FILL_GAP
EMIT_MEMBER_DONE:	clc
	ret
EMIT_DATA_MEMBER:	call	SET_MEMBER_LOCATION
	call	ENTRY_HAS_DATA
	jae	EMIT_MEMBER_DONE
	call	FILL_TO_ITEM_COUNT
	jne	EMIT_MEMBER_DONE
	mov	si, STRUC_DEFAULT_ROUTINES
	jmp	FOR_EACH_MEMBER
; SKIP_INIT_VALUE, SKIP_DATA_MEMBER, SKIP_NESTED_STRUCTURE: MEMBER_SKIP_ROUTINES and
; NESTED_SKIP_ROUTINES: a member's value in the initializer passed over (a nested "<...>" too; "Need
; angle brackets for structure fill").
SKIP_INIT_VALUE:	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	PARSE_OPERAND_RAW
	jb	@@1
	mov	word ptr ds:[INIT_TOKEN_POS], si
@@1:	ret
SKIP_NESTED_STRUCTURE:	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jb	@@7
	cmp	ax, word ptr ds:[SYM_GT]	; ">"
	je	@@7
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	je	@@7
	cmp	ax, word ptr ds:[SYM_QUESTION]	; "?"
	je	@@6
	cmp	ax, word ptr ds:[SYM_LT]	; "<"
	jne	@@1
	add	si, 2
	jmp	short @@2
@@1:	mov	cx, E_NEED_ANGLE_BRACKETS
	call	ERROR_REPORT
@@2:	mov	si, MEMBER_SKIP_ROUTINES
	call	FOR_EACH_MEMBER
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jb	@@4
	cmp	ax, word ptr ds:[SYM_GT]	; ">"
	jne	@@3
	add	si, 2
	jmp	short @@7
@@3:	mov	cx, E_TOO_MANY_INITIAL_VALUES
	jmp	short @@5
@@4:	mov	cx, E_NEED_RIGHT_ANGLE_BRACKET
@@5:	call	ERROR_REPORT
	jmp	short @@7
@@6:	add	si, 2
@@7:	call	NEXT_TOKEN
	jb	@@8
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	jne	@@8
	add	si, 2
@@8:	mov	word ptr ds:[INIT_TOKEN_POS], si
; CONTINUE_MEMBER_WALK: a FOR_EACH_MEMBER routine that goes on to the next member (no carry).
CONTINUE_MEMBER_WALK:	clc
	ret
SKIP_DATA_MEMBER:	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jb	@@4
	cmp	ax, word ptr ds:[SYM_GT]	; ">"
	je	@@4
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	je	@@4
	cmp	ax, word ptr ds:[SYM_QUESTION]	; "?"
	je	@@1
	mov	si, MEMBER_SKIP_ROUTINES
	call	FOR_EACH_MEMBER
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	jmp	short @@2
@@1:	add	si, 2
@@2:	call	NEXT_TOKEN
	jb	@@3
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	jne	@@3
	add	si, 2
@@3:	mov	word ptr ds:[INIT_TOKEN_POS], si
@@4:	clc
	ret
; NAMED_DUP_HAS_DATA, NAMED_STRUC_HAS_DATA: NAMED_DATA_ROUTINES for a DUP block and a nested
; structure: carry when there is something to write: a value kept for the block (not "?"), or an
; entry that holds data.
NAMED_DUP_HAS_DATA:	push	es
	push	bp
	call	far ptr ADDRESS_HANDLE
	mov	dx, ax
	call	FIND_NAMED_VALUE
	pop	bp
	pop	es
	jb	NAMED_STRUC_HAS_DATA
	mov	si, ax
	mov	word ptr ds:[INIT_TOKEN_POS], si
	call	NEXT_TOKEN
	jb	NAMED_STRUC_HAS_DATA
	cmp	ax, word ptr ds:[SYM_QUESTION]	; "?"
	stc
	jne	@@1
	clc
@@1:	ret
NAMED_STRUC_HAS_DATA:	mov	si, NAMED_DATA_ROUTINES
	jmp	FOR_EACH_MEMBER
; STRUC_HAS_DATA: MEMBER_DATA_ROUTINES: carry when a member holds data (a nested structure asks its
; own members).
STRUC_HAS_DATA:	mov	si, MEMBER_DATA_ROUTINES
	jmp	FOR_EACH_MEMBER
; MEMBER_HAS_DATA, MEMBER_HAS_NO_DATA: STRUC_HAS_DATA's answers for one member.
MEMBER_HAS_DATA:	stc
	ret
MEMBER_HAS_NO_DATA:	clc
	ret
SEG1	ends
	end
