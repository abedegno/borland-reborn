; DATADEFS.ASM: DB, DW, DD, DQ, DP/DF and DT, and the values of structures, unions and records.
; DEFINE_DATA takes the list of items with DUP and "?"; the INIT_ routines fill a structure from
; "<...>", the EMIT_ and SKIP_ routines take its default values or pass a member over.
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	CONTINUE_MEMBER_WALK, DATA_ARRAY_TYPE, DATA_DIRECTIVE, DATA_DUP_COUNT, DATA_ITEM_BACK
	public	DATA_ITEM_DEBUG_TYPE, DATA_ITEM_DEBUG_TYPE_RET, DATA_ITEM_DONE, DATA_ITEM_UNINIT
	public	DATA_ITEM_VALUE, DATA_RESERVE_ITEM, DATA_VALUE_ITEM, DEFINE_DATA, DEFINE_DATA_ITEMS
	public	DEFINE_DATA_REAL, DIR_DB, DIR_DD, DIR_DP, DIR_DQ, DIR_DT, DIR_DW, EMIT_DATA_MEMBER_RET
	public	EMIT_DUP_DEFAULTS, ERROR_DATA_ITEM, ERROR_STRUCT_OVERRIDE, FILL_TO_ITEM_COUNT
	public	INIT_ADDRESS, INIT_ADDRESS_VALUE, INIT_DATA_DEFAULT, INIT_DATA_VALUE, INIT_DUP_VALUE
	public	INIT_FIELD_POP, INIT_NEXT_FIELD, INIT_RESERVED, INIT_SKIP_COMMA, INIT_SKIP_TOKEN
	public	L_CODE0_9F40, L_CODE0_A072, L_CODE0_A07F, L_CODE0_A0DA, L_CODE0_A1BB, L_CODE0_A39E
	public	L_CODE0_A3B2, L_CODE0_A3B3, L_CODE0_A3D3, L_CODE0_A3E7, L_CODE0_A59D, L_CODE0_A5E9
	public	L_CODE0_A6AD, L_CODE0_A6B1, L_CODE0_A6B6, L_CODE0_A6B9, L_CODE0_A784, L_CODE0_A78B
	public	L_CODE0_A78E, L_CODE0_A9C7, L_CODE0_AA1E, L_CODE0_AA20, L_CODE0_AA26, L_CODE0_ABB9
	public	L_CODE0_ABCC, L_CODE0_ABF3, MEMBER_HAS_DATA, MEMBER_HAS_NO_DATA, MEMBER_SIZE_DATA
	public	MEMBER_SIZE_DUP, MEMBER_SIZE_SKIP, DEFINE_BYTES, DEFINE_DWORDS, DEFINE_PWORDS, DEFINE_QWORDS, DEFINE_TBYTES
	public	DEFINE_WORDS, NAMED_STRUC_OR_RECORD_DATA, NEED_EXPRESSION, PARSE_DUP, REAL_FIRST_TOKEN
	public	RECORD_INIT_VALUE, RECORD_VALUE_ITEM, R_CODE0_A071, NAMED_DB, NAMED_DW
	public	NAMED_DD, NAMED_DQ, NAMED_DP, NAMED_DT, R_CODE0_A354, R_CODE0_A408
	public	R_CODE0_A4B1, R_CODE0_A731, R_CODE0_A745, R_CODE0_A87F, R_CODE0_A921, R_CODE0_A9AA
	public	R_CODE0_A9CD, R_CODE0_AA36, R_CODE0_AAD6, R_CODE0_AB56, R_CODE0_AB5C, R_CODE0_ABA9
	public	R_CODE0_ABAE, R_CODE0_ABC7, R_CODE0_ABC9, R_CODE0_ABDD, R_CODE0_ABF5, R_CODE0_ACBE
	public	R_CODE0_ACDB, SEGMENT_DWORD_ALIGNED, SKIP_DATA_MEMBER, SKIP_INIT_VALUE
	public	SKIP_NESTED_STRUCTURE, STOP_MEMBER_WALK, STRUC_FILL_GAP, STRUC_HAS_DATA
	public	STRUC_OR_RECORD_DATA, STRUC_RESERVE_ITEM, STRUC_VALUE_ITEM, sub_CODE0_9EE2
	public	sub_CODE0_9F04, sub_CODE0_A1D0, sub_CODE0_A234, sub_CODE0_A397, sub_CODE0_A597
	public	sub_CODE0_A5EA, sub_CODE0_A634, sub_CODE0_A65E, sub_CODE0_A679, sub_CODE0_A792
	public	sub_CODE0_A7A1, sub_CODE0_A7B2, sub_CODE0_A7D0, sub_CODE0_A829
	extrn	CHECK_LABEL_NAME:near, CHECK_STRUC_MEMBER_NAME:near, CHECK_UNDEFINED_OPERAND:near
	extrn	CLEAR_EMITTED:near, DATA_ITEM_DB:near, DEBUG_TYPE:near, DEFINE_HERE:near
	extrn	DEFINE_STRUC_MEMBER:near, DIRECTIVE_START:near, END_OF_STATEMENT:near
	extrn	ERROR_REPORT:near, FINISH_STRUCTURE:near, FOR_EACH_MEMBER:near, INIT_COPY_VALUE:near
	extrn	NAME_SYMBOL:near, NEW_OPERAND:near, NEW_OPERAND_AX_DX:near, NEXT_TOKEN:near
	extrn	NEXT_TOKEN_REAL:near, NOTE_ADDRESS_FIXUP:near, NOTE_ARRAY_TYPE:near, NOTE_DUP_END:near
	extrn	NOTE_DUP_START:near, NOTE_LABEL_DEFINED:near, NOTE_STRUC_MEMBER_DEBUG:near
	extrn	NOT_A_NAME:near, OPEN_NESTED_STRUCTURE:near, OPERAND_COUNT:near, OPERAND_VALUE:near
	extrn	PARSE_OPERAND_RAW:near, RECORD_TYPE_INFO:near, RESERVE_BYTES:near
	extrn	RESTART_STATEMENT:near, SET_SYMBOL_SIZE_LENGTH:near, SKIP_REST_OF_LINE:near
	extrn	STRUCTURE_SIZE:near, STRUC_DATA_ITEM:near, STRUC_MEMBER_DONE:near, SYMBOL_KIND:near
	extrn	XREF_DEF_IF_LISTING:near, XREF_NOTE_USE:near, sub_CODE0_00C1:near, sub_CODE0_0A48:near
	extrn	sub_CODE0_0A6B:near, sub_CODE0_0B0A:near, sub_CODE0_0B66:near, sub_CODE0_0C3E:near
	extrn	sub_CODE0_0CA0:near, sub_CODE0_0DED:near, sub_CODE0_0EDD:near, sub_CODE0_0F2D:near
	extrn	sub_CODE0_0F57:near, sub_CODE0_0FF9:near, sub_CODE0_1008:near
CODE0	segment byte public 'CODE'
CODE0	ends
C0F9B	segment byte public 'CODE'
	extrn	ALLOC_BLOCK:far, FREE_BLOCK:far, sub_C0F9B_5900:far
C0F9B	ends
	extrn	BLANK_TEXT:abs, CURRENT_SEGMENT:abs, CURRENT_STRUCTURE:abs, DATA_DEBUG_TYPE_INDEX:abs
	extrn	DATA_FIRST_TOKEN_HANDLER:abs, DATA_ITEM_COUNT:abs, DATA_ITEM_HANDLERS:abs
	extrn	DATA_NAME_SYMBOL:abs, DATA_RESERVE_HANDLERS:abs, DATA_TYPE_CODE:abs
	extrn	DATA_TYPE_SYMBOL:abs, DATA_UNINIT_HANDLER:abs, DATA_VALUE_HANDLER:abs
	extrn	DATA_VALUE_KIND:abs, DUP_REPEAT_COUNT:abs, EXPR_STACK_LIMIT:abs, INIT_MEMBER_COUNT:abs
	extrn	INIT_MEMBER_SIZE:abs, INIT_STRUC_TYPE:abs, INIT_TOKEN_POS:abs, INIT_VALUE_HANDLERS:abs
	extrn	INIT_VALUE_LEFT:abs, KW_ABS:abs, KW_COMMA:abs, KW_DUP:abs, KW_EQUALS:abs
	extrn	KW_LPAREN:abs, KW_RPAREN:abs, LINE_STATUS_FLAGS:abs, LOCATION_COUNTER:abs
	extrn	MEMBER_DATA_ROUTINES:abs, MEMBER_EMIT_ROUTINES:abs, MEMBER_INIT_ROUTINES:abs
	extrn	MEMBER_SIZE_ROUTINES:abs, MEMBER_SKIP_ROUTINES:abs, MEMBER_VALUE_ROUTINES:abs
	extrn	MODE_FLAGS:abs, NESTED_SKIP_ROUTINES:abs, RADIX_AND_STACK_FLAGS:abs
	extrn	STRUC_DEFAULT_ROUTINES:abs, STRUC_SIZE_SO_FAR:abs, SYM_DATA_CLASS:abs, SYM_GT:abs
	extrn	SYM_LT:abs, SYM_QUESTION:abs, V_1FE2:abs, V_200A:abs, V_2014:abs, V_201E:abs
	extrn	V_2046:abs, V_2052:abs, V_4104:abs, V_4106:abs, V_4108:abs, V_6DA8:abs, V_6DC4:abs
	extrn	V_723E:abs, V_7242:abs, V_724C:abs, V_7256:abs, V_7318:abs, V_731A:abs, V_7474:abs
	extrn	WARNING_FLAGS:abs
CODE0	segment byte public 'CODE'
	assume	cs:CODE0
; RECORD_INIT_VALUE: a record's initial value "<...>": its fields' values packed together.
RECORD_INIT_VALUE:	mov	es, ax
	call	NEXT_TOKEN
	jb	@@2
	cmp	ax, word ptr ds:[V_7474]	; ">"
	jne	@@2
	add	si, 2
	call	NEXT_TOKEN
	jb	@@1
	mov	ax, dx
	call	NOT_A_NAME
	je	@@1
	add	si, 2
	call	sub_CODE0_00C1
	clc
	ret
@@1:	mov	cx, E_MISSING_TABLE_MEMBER_ID
	call	ERROR_REPORT
	call	NEW_OPERAND
	mov	ax, es
	clc
	ret
@@2:	stc
	ret
sub_CODE0_9EE2:	mov	es, ax
	push	word ptr ds:[INIT_TOKEN_POS]
	push	word ptr ds:[DATA_VALUE_KIND]
	call	sub_CODE0_A679
	pop	word ptr ds:[DATA_VALUE_KIND]
	pop	word ptr ds:[INIT_TOKEN_POS]
	ret
SEGMENT_DWORD_ALIGNED:	mov	word ptr ds:[DATA_NAME_SYMBOL], dx
	mov	byte ptr ds:[DATA_TYPE_CODE], bl
	mov	word ptr ds:[DATA_TYPE_SYMBOL], di
sub_CODE0_9F04:	mov	es, word ptr ds:[CURRENT_STRUCTURE]
	mov	dx, word ptr ds:[DATA_TYPE_SYMBOL]
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	call	sub_CODE0_0F57
	mov	word ptr ds:[DATA_TYPE_CODE+1], es
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	mov	es, word ptr ds:[DATA_NAME_SYMBOL]
	call	CHECK_STRUC_MEMBER_NAME
	jne	@@1
	call	XREF_DEF_IF_LISTING
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	mov	cx, word ptr ds:[DATA_TYPE_SYMBOL]
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[V_6DA8]
	jmp	DEFINE_STRUC_MEMBER
@@1:	ret
L_CODE0_9F40:	cmp	dx, word ptr ds:[CURRENT_STRUCTURE]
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
	cmp	al, 3
	jne	@@1
	mov	es, word ptr ds:[CURRENT_STRUCTURE]
	mov	ax, word ptr ds:[DATA_TYPE_SYMBOL]
	call	sub_CODE0_0EDD
	call	sub_CODE0_A792
	xor	bl, bl
	call	OPEN_NESTED_STRUCTURE
	mov	es, word ptr ds:[INIT_STRUC_TYPE]
	call	STRUC_DATA_ITEM
	push	ax
	call	NEXT_TOKEN
	jb	@@6
	cmp	ax, word ptr ds:[SYM_QUESTION]
	je	@@8
	cmp	ax, word ptr ds:[V_7318]
	jne	@@5
	add	si, 2
	call	sub_CODE0_A597
	pop	ax
	push	si
	mov	es, ax
	mov	si, MEMBER_EMIT_ROUTINES
	call	sub_CODE0_A7D0
	pop	si
	call	NEXT_TOKEN
	jb	@@4
	cmp	ax, word ptr ds:[V_731A]
	jne	@@4
	add	si, 2
@@3:	call	sub_CODE0_A65E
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
	mov	si, V_200A
	call	sub_CODE0_A7D0
	pop	si
@@10:	call	FINISH_STRUCTURE
	jmp	L_CODE0_A1BB
; STRUC_OR_RECORD_DATA: a data definition whose directive is the structure or record name AX,
; without a name (DX zero), like DIR_DB.
STRUC_OR_RECORD_DATA	label	near
	xor	dx, dx
; NAMED_STRUC_OR_RECORD_DATA: the same with the name DX, like DEFINE_BYTES: a record (IS_RECORD) by
; its type code and debug type (RECORD_TYPE_INFO's BL and BP), a structure as size code 0Ah
; (error E_NOT_ALLOWED_IN_STRUCTURE for the structure being defined), each with its value handlers,
; then DEFINE_DATA.
NAMED_STRUC_OR_RECORD_DATA	label	near
	mov	word ptr ds:[DATA_TYPE_SYMBOL], ax
	mov	word ptr ds:[INIT_STRUC_TYPE], ax
	push	ax
	call	DIRECTIVE_START
	pop	bx
	jne	@@13
	call	XREF_NOTE_USE
	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], offset NEXT_TOKEN
	mov	ax, bx
	push	ax
	push	dx
	call	SYMBOL_KIND
	mov	bl, al
	pop	dx
	pop	ax
	cmp	bl, 0Dh
	je	L_CODE0_A07F
	cmp	bl, 12h
	je	L_CODE0_A072
	cmp	bl, 13h
	je	@@14
	push	bx
	push	ax
	push	dx
	mov	bl, 2Ah
	call	DEBUG_TYPE
	mov	bp, bx
	pop	dx
	pop	ax
	pop	bx
	cmp	bl, 3
	je	@@11
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset R_CODE0_A408
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset R_CODE0_A354
	mov	al, 0Ah
	jmp	DEFINE_DATA
@@11:	cmp	ax, word ptr ds:[CURRENT_STRUCTURE]
	jne	@@12
	and	ax, ax
	je	@@12
	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT
@@12:	mov	word ptr ds:[DATA_VALUE_HANDLER], offset STRUC_VALUE_ITEM
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset STRUC_RESERVE_ITEM
	mov	al, 0Ah
	jmp	DEFINE_DATA
@@13:	jmp	SKIP_REST_OF_LINE
@@14:	mov	es, ax
	push	dx
	call	sub_CODE0_0B0A
	pop	dx
	mov	ax, cx
	and	ax, ax
	je	@@15
	jmp	NAMED_STRUC_OR_RECORD_DATA
@@15:	sub	bl, 20h
	xor	bh, bh
	shl	bx, 1
	jmp	word ptr [bx+V_2052]
R_CODE0_A071:	ret
L_CODE0_A072:	mov	es, ax
	push	dx
	call	sub_CODE0_0B66
	pop	dx
	mov	al, bl
	and	al, 0Fh
	jmp	short L_CODE0_A0DA
L_CODE0_A07F:	mov	word ptr ds:[DATA_TYPE_SYMBOL], 0
	mov	es, ax
	push	dx
	call	RECORD_TYPE_INFO
	pop	dx
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset RECORD_VALUE_ITEM
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset DATA_RESERVE_ITEM
	mov	al, bl
	and	al, 0Fh
	jmp	short DEFINE_DATA
; DIR_DB: the DB directive.
DIR_DB:	xor	dx, dx
; NAMED_DB: name DB.
NAMED_DB:	mov	bp, 8
DEFINE_BYTES:	mov	al, 1
	jmp	short DATA_DIRECTIVE
; DIR_DW: the DW directive.
DIR_DW:	xor	dx, dx
; NAMED_DW: name DW.
NAMED_DW:	mov	bp, 0Ah
DEFINE_WORDS:	mov	al, 2
	jmp	short DATA_DIRECTIVE
; DIR_DD: the DD directive.
DIR_DD:	xor	dx, dx
; NAMED_DD: name DD.
NAMED_DD:	mov	bp, 0Ch
DEFINE_DWORDS:	mov	al, 3
	jmp	short DEFINE_DATA_REAL
; DIR_DQ: the DQ directive.
DIR_DQ:	xor	dx, dx
; NAMED_DQ: name DQ.
NAMED_DQ:	mov	bp, 16h
DEFINE_QWORDS:	mov	al, 4
	jmp	short DEFINE_DATA_REAL
; DIR_DP: the DP and DF directives.
DIR_DP:	xor	dx, dx
; NAMED_DP: name DP and name DF.
NAMED_DP:	mov	bp, 18h
DEFINE_PWORDS:	mov	al, 5
	jmp	short DATA_DIRECTIVE
; DIR_DT: the DT directive.
DIR_DT:	xor	dx, dx
; NAMED_DT: name DT.
NAMED_DT:	mov	bp, 17h
DEFINE_TBYTES:	mov	al, 6
	jmp	short DEFINE_DATA_REAL
DATA_DIRECTIVE:	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], offset NEXT_TOKEN
; DATA_DIRECTIVE: the common start of DB, DW and DP/DF (AL 1, 2, 5; DD, DQ and DT go through
; DEFINE_DATA_REAL): plain data (DATA_TYPE_SYMBOL and DATA_DEBUG_TYPE_INDEX 0), the item handlers
; set (first token NEXT_TOKEN, value DATA_VALUE_ITEM, "?" DATA_RESERVE_ITEM), then DEFINE_DATA.
L_CODE0_A0DA:	xor	cx, cx
	mov	word ptr ds:[DATA_TYPE_SYMBOL], cx
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset DATA_VALUE_ITEM
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset DATA_RESERVE_ITEM
	jmp	short DEFINE_DATA
; DEFINE_DATA_REAL: the common start of DD, DQ and DT (AL 3, 4, 6), whose values may be real
; numbers: as DATA_DIRECTIVE, but the first token of each item comes from the handler
; REAL_FIRST_TOKEN (NEXT_TOKEN in Ideal mode, else NEXT_TOKEN_REAL, the lexer with LEXF_REAL), and
; in MASM mode without a name the statement is first tokenized again (RESTART_STATEMENT); then
; DEFINE_DATA.
DEFINE_DATA_REAL:	xor	cx, cx
	mov	word ptr ds:[DATA_DEBUG_TYPE_INDEX], cx
	and	dx, dx
	jne	@@1
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	push	ax
	call	RESTART_STATEMENT
	pop	ax
@@1:	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], offset REAL_FIRST_TOKEN
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset DATA_VALUE_ITEM
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset DATA_RESERVE_ITEM
DEFINE_DATA:	mov	word ptr ds:[V_7256], bp
; DEFINE_DATA: a data definition, DB to DT or a structure or record (AL the size code, 0Ah for a
; structure; kept with 20h in DATA_TYPE_CODE; DX the name symbol or 0; the item handlers already
; set): outside a structure the name (CHECK_LABEL_NAME) is given the current location
; (DEFINE_HERE), the items are parsed (DEFINE_DATA_ITEMS), the name's type set
; (SET_SYMBOL_SIZE_LENGTH) and the data's debug type noted (DATA_ITEM_DEBUG_TYPE,
; NOTE_LABEL_DEFINED); without a valid name only the items. Inside a structure the name is added
; as a member (ADD_STRUC_MEMBER; DEFINE_STRUC_MEMBER in MASM mode) and the items are held in a DUP
; block of count 1 (NOTE_DUP_START, NOTE_DUP_END), then STRUC_MEMBER_DONE, the local symbol
; record (NOTE_STRUC_MEMBER_DEBUG) and "Illegal forward reference" (E_ILLEGAL_FORWARD_REFERENCE)
; when the line had a forward reference (LINEF_FORWARD_REF).
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_HAS_CODE
	or	al, 20h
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
	mov	es, word ptr ds:[DATA_NAME_SYMBOL]
	mov	ax, word ptr ds:[DATA_TYPE_SYMBOL]
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	call	CHECK_LABEL_NAME
	jne	@@2
	call	DEFINE_HERE
	push	word ptr ds:[V_6DA8]
	push	word ptr ds:[LOCATION_COUNTER]
	call	sub_CODE0_A1D0
	call	DATA_ITEM_DEBUG_TYPE
	mov	es, word ptr ds:[DATA_NAME_SYMBOL]
	pop	ax
	pop	dx
	call	NOTE_LABEL_DEFINED
	jmp	END_OF_STATEMENT
@@2:	mov	word ptr ds:[DATA_NAME_SYMBOL], 0
@@3:	call	sub_CODE0_A1D0
	jmp	END_OF_STATEMENT
@@4:	jmp	SKIP_REST_OF_LINE
@@5:	cmp	word ptr ds:[DATA_NAME_SYMBOL], 0
	je	@@6
	call	sub_CODE0_9F04
@@6:	push	word ptr ds:[V_6DA8]
	push	word ptr ds:[LOCATION_COUNTER]
	mov	ax, 1
	xor	cx, cx
	call	NOTE_DUP_START
	cmp	word ptr ds:[DATA_NAME_SYMBOL], 0
	je	@@7
	mov	es, word ptr ds:[DATA_TYPE_CODE+1]
	call	sub_CODE0_0FF9
@@7:	call	sub_CODE0_A1D0
	call	NOTE_DUP_END
	call	STRUC_MEMBER_DONE
	call	DATA_ITEM_DEBUG_TYPE
	mov	cx, word ptr ds:[DATA_NAME_SYMBOL]
	pop	ax
	pop	dx
	call	NOTE_STRUC_MEMBER_DEBUG
L_CODE0_A1BB:	mov	al, byte ptr ds:[LINE_STATUS_FLAGS]
	test	al, LINEF_FORWARD_REF
	je	@@1
	and	byte ptr ds:[LINE_STATUS_FLAGS], not LINEF_FORWARD_REF
	mov	cx, E_ILLEGAL_FORWARD_REFERENCE
	call	ERROR_REPORT
@@1:	jmp	END_OF_STATEMENT
sub_CODE0_A1D0:	call	DEFINE_DATA_ITEMS
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]
	and	ax, ax
	je	@@2
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	@@1
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@2
@@1:	mov	es, ax
	mov	ax, word ptr ds:[DATA_ITEM_COUNT]
	mov	dx, word ptr ds:[DATA_ITEM_COUNT+2]
	mov	cx, word ptr ds:[DUP_REPEAT_COUNT]
	mov	di, word ptr ds:[DUP_REPEAT_COUNT+2]
	jmp	SET_SYMBOL_SIZE_LENGTH
@@2:	ret
; DEFINE_DATA_ITEMS: the item list of a data definition, its counts saved around it (inferred).
DEFINE_DATA_ITEMS	label	near
	call	sub_CODE0_A234
	push	word ptr ds:[V_723E]
	push	word ptr ds:[DATA_ITEM_COUNT]
	push	word ptr ds:[V_7242]
	push	word ptr ds:[DUP_REPEAT_COUNT]
@@3:	call	NEXT_TOKEN
	jb	@@4
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	jne	@@4
	add	si, 2
	call	sub_CODE0_A234
	jmp	@@3
@@4:	pop	word ptr ds:[DUP_REPEAT_COUNT]
	pop	word ptr ds:[V_7242]
	pop	word ptr ds:[DATA_ITEM_COUNT]
	pop	word ptr ds:[V_723E]
	ret
sub_CODE0_A234:	call	word ptr ds:[DATA_FIRST_TOKEN_HANDLER]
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
; DATA_ITEM_UNINIT, ERROR_DATA_ITEM, DATA_ITEM_BACK, DATA_ITEM_VALUE, DATA_ITEM_DONE: the end of
; one item of DEFINE_DATA_ITEMS. DATA_ITEM_UNINIT: an uninitialized item ("?" alone before ",",
; ")" or the end, or a value that does not parse): the "?" handler (DATA_UNINIT_HANDLER),
; pointer kind 0, then DATA_ITEM_DONE. ERROR_DATA_ITEM: no first token:
; "Missing operand - trailing ? assumed" (E_MISSING_OPERAND), then as "?". DATA_ITEM_BACK: a "?"
; followed by more is backed up over and taken as a value. DATA_ITEM_VALUE: the value through
; DATA_VALUE_HANDLER, as "?" when it fails (NZ). DATA_ITEM_DONE (also the value handlers' end): the
; item's count AX:CX kept in DATA_ITEM_COUNT, then DATA_DUP_COUNT.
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
; DATA_DUP_COUNT: DUP_REPEAT_COUNT reset to 1 (an item that is not a DUP); PARSE_DUP sets the
; count before DUP.
DATA_DUP_COUNT:	mov	word ptr ds:[DUP_REPEAT_COUNT], 1
	mov	word ptr ds:[DUP_REPEAT_COUNT+2], 0
	clc
	ret
; PARSE_DUP: "count DUP (items)" with the DUP word current: the count (OPERAND_COUNT) kept in
; DUP_REPEAT_COUNT, the item list in parentheses (DEFINE_DATA_ITEMS, nesting) between
; NOTE_DUP_START and NOTE_DUP_END; error E_EXPRESSION_TOO_COMPLEX when nesting reaches
; EXPR_STACK_LIMIT, 5 with no "(", 0 with no ")".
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
@@3:	push	word ptr ds:[V_7242]
	push	word ptr ds:[DUP_REPEAT_COUNT]
	call	DEFINE_DATA_ITEMS
	pop	word ptr ds:[DUP_REPEAT_COUNT]
	pop	word ptr ds:[V_7242]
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
DATA_ITEM_DEBUG_TYPE:	mov	bx, word ptr ds:[V_7256]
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
; REAL_FIRST_TOKEN: DATA_FIRST_TOKEN_HANDLER of DD, DQ and DT.
REAL_FIRST_TOKEN	equ	$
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
DATA_RESERVE_ITEM	equ	$
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	sub	bl, 21h
	xor	bh, bh
	shl	bx, 1
	jmp	word ptr [bx+DATA_RESERVE_HANDLERS]
; STRUC_RESERVE_ITEM: DATA_UNINIT_HANDLER of a structure: its size reserved.
R_CODE0_A354:	mov	es, word ptr ds:[INIT_STRUC_TYPE]
	call	sub_CODE0_0CA0
	jmp	short @@1
STRUC_RESERVE_ITEM	equ	$
	mov	es, word ptr ds:[INIT_STRUC_TYPE]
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
; DATA_VALUE_ITEM: DATA_VALUE_HANDLER of plain data.
DATA_VALUE_ITEM	equ	$
	push	word ptr ds:[MODE_FLAGS]
	or	byte ptr ds:[MODE_FLAGS], MODEF_P386
	call	PARSE_OPERAND_RAW
	pop	word ptr ds:[MODE_FLAGS]
	jb	L_CODE0_A3B2
	call	NEXT_TOKEN
	jb	sub_CODE0_A397
	cmp	ax, word ptr ds:[KW_DUP]	; "DUP"
	je	L_CODE0_A3D3
sub_CODE0_A397:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	L_CODE0_A3B3
L_CODE0_A39E:	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	sub	bl, 21h
	xor	bh, bh
	shl	bx, 1
	call	word ptr [bx+DATA_ITEM_HANDLERS]
	xor	cx, cx
	jmp	DATA_ITEM_DONE
L_CODE0_A3B2:	ret
L_CODE0_A3B3:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	L_CODE0_A39E
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	cmp	ax, word ptr ds:[SYM_DATA_CLASS]	; "DATA"
	jne	L_CODE0_A39E
	test	word ptr ds:[WARNING_FLAGS], WARNF_TPI
	je	L_CODE0_A39E
	mov	cx, E_IGNORED_IN_TPASCAL+ERRF_WARNING
	call	ERROR_REPORT
	jmp	L_CODE0_A39E
L_CODE0_A3D3:	jmp	PARSE_DUP
RECORD_VALUE_ITEM	equ	$
	mov	es, word ptr ds:[INIT_STRUC_TYPE]
	call	sub_CODE0_A679
	jb	L_CODE0_A3E7
	call	NEW_OPERAND_AX_DX
	call	sub_CODE0_A397
	clc
	ret
L_CODE0_A3E7:	call	PARSE_OPERAND_RAW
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
R_CODE0_A408:	call	NEXT_TOKEN
	jb	@@1
	cmp	ax, word ptr ds:[V_7318]
	je	@@2
	jmp	L_CODE0_A3E7
@@1:	ret
@@2:	add	si, 2
; RECORD_VALUE_ITEM: DATA_VALUE_HANDLER of a record.
	mov	word ptr ds:[DATA_VALUE_KIND], 0
@@3:	call	NEXT_TOKEN
	jb	@@6
	call	NOT_A_NAME
	je	@@6
	add	si, 2
	push	dx
	call	NEXT_TOKEN
	pop	dx
	jb	@@6
	cmp	ax, word ptr ds:[KW_EQUALS]
	jne	@@6
	add	si, 2
	mov	es, word ptr ds:[DATA_TYPE_SYMBOL]
	mov	ax, dx
	push	ax
	call	sub_CODE0_0DED
	mov	word ptr ds:[INIT_TOKEN_POS], si
	call	NEXT_TOKEN
	jb	@@4
	cmp	ax, word ptr ds:[SYM_QUESTION]
	jne	@@4
	add	word ptr ds:[INIT_TOKEN_POS], 2
	xor	dx, dx
	jmp	short @@5
@@4:	call	NEED_EXPRESSION
	mov	dx, es
@@5:	pop	di
	call	sub_CODE0_A5EA
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jb	@@6
	cmp	ax, word ptr ds:[KW_ABS]	; "<"
	jne	@@6
	add	si, 2
	jmp	@@3
@@6:	push	si
	call	sub_CODE0_A792
	mov	es, word ptr ds:[INIT_STRUC_TYPE]
	mov	si, offset R_CODE0_A4B1
	call	sub_CODE0_0C3E
	mov	word ptr ds:[DATA_ITEM_COUNT], ax
	mov	word ptr ds:[V_723E], dx
	call	STRUC_FILL_GAP
	call	sub_CODE0_A65E
	pop	si
	call	NEXT_TOKEN
	jb	@@7
	cmp	ax, word ptr ds:[V_731A]
	jne	@@7
	add	si, 2
	jmp	DATA_DUP_COUNT
@@7:	mov	cx, E_NEED_RIGHT_CURLY_BRACKET
	call	ERROR_REPORT
	jmp	DATA_DUP_COUNT
R_CODE0_A4B1:	and	bh, bh
	jne	@@3
	push	bx
	push	dx
	mov	dx, ax
	call	sub_CODE0_A634
	jae	@@1
	mov	ax, word ptr ds:[V_4104]
	and	ax, ax
	je	@@2
	mov	es, ax
	call	CHECK_UNDEFINED_OPERAND
	jmp	short @@2
@@1:	mov	word ptr ds:[V_4104], ax
@@2:	pop	dx
	pop	bx
	cmp	word ptr ds:[V_4104], 0
	je	@@3
	push	bx
	push	dx
	mov	ax, word ptr ds:[V_4106]
	mov	dx, word ptr ds:[V_4108]
	call	STRUC_FILL_GAP
	pop	dx
	pop	bx
	and	bl, bl
	je	@@3
	cmp	bl, 0Ah
	je	@@3
	sub	bl, 21h
	xor	bh, bh
	shl	bx, 1
	mov	es, word ptr ds:[V_4104]
	jmp	word ptr [bx+DATA_ITEM_HANDLERS]
@@3:	ret
STRUC_VALUE_ITEM	equ	$
	call	NEXT_TOKEN
	jb	@@7
	cmp	ax, word ptr ds:[SYM_LT]	; "<"
	jne	@@9
	add	si, 2
	mov	word ptr ds:[INIT_TOKEN_POS], si
	call	sub_CODE0_A792
	mov	es, word ptr ds:[INIT_STRUC_TYPE]
	call	STRUC_DATA_ITEM
	mov	si, MEMBER_INIT_ROUTINES
	mov	es, ax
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
@@8:	jmp	L_CODE0_A3E7
@@9:	cmp	ax, word ptr ds:[V_7318]	; ">"
	jne	@@8
	add	si, 2
	call	sub_CODE0_A597
	push	si
	call	sub_CODE0_A792
	mov	es, word ptr ds:[INIT_STRUC_TYPE]
	call	STRUC_DATA_ITEM
	mov	si, V_2014
	mov	es, ax
	call	FOR_EACH_MEMBER
	mov	word ptr ds:[DATA_ITEM_COUNT], ax
	mov	word ptr ds:[V_723E], dx
	call	STRUC_FILL_GAP
	call	sub_CODE0_A65E
	pop	si
	call	NEXT_TOKEN
	jb	@@10
	cmp	ax, word ptr ds:[V_731A]
	jne	@@10
	add	si, 2
	jmp	DATA_DUP_COUNT
@@10:	mov	cx, E_NEED_RIGHT_CURLY_BRACKET
	jmp	@@6
sub_CODE0_A597:	mov	word ptr ds:[DATA_VALUE_KIND], 0
L_CODE0_A59D:	call	NEXT_TOKEN
	jb	L_CODE0_A5E9
	call	NOT_A_NAME
	je	L_CODE0_A5E9
	add	si, 2
	push	dx
	call	NEXT_TOKEN
	pop	dx
	jb	L_CODE0_A5E9
	cmp	ax, word ptr ds:[KW_EQUALS]
	jne	L_CODE0_A5E9
	add	si, 2
	mov	es, word ptr ds:[DATA_TYPE_SYMBOL]
	mov	ax, dx
	call	sub_CODE0_1008
; INIT_NEXT_FIELD, INIT_SKIP_COMMA, INIT_FIELD_DONE: RECORD_DEFAULT_VALUE's routine (SI =
; INIT_NEXT_FIELD, from RECORD_INIT_VALUE and the record value handler RECORD_VALUE_ITEM) for one
; field of a record's "<...>" initializer at INIT_TOKEN_POS: AX:DX (the field's default) replaced by
; the value given (PARSE_OPERAND_RAW, OPERAND_VALUE), or kept for an empty field (","), "?", ">" or
; the end of the line; INIT_SKIP_COMMA steps past a following ","; INIT_FIELD_DONE stores the place
; back in INIT_TOKEN_POS.
INIT_NEXT_FIELD:	push	ax
	push	si
	mov	word ptr ds:[INIT_TOKEN_POS], si
	call	NEED_EXPRESSION
	pop	dx
	pop	di
	and	di, di
	je	@@1
	call	sub_CODE0_A5EA
@@1:	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jb	L_CODE0_A5E9
	cmp	ax, word ptr ds:[KW_ABS]
	jne	L_CODE0_A5E9
	add	si, 2
	jmp	L_CODE0_A59D
L_CODE0_A5E9:	ret
sub_CODE0_A5EA:	mov	cx, word ptr ds:[DATA_VALUE_KIND]
	jcxz	@@1
	mov	es, cx
	mov	ax, word ptr es:[2]
	add	ax, 4
	cmp	ax, 10h
	jbe	@@2
@@1:	push	di
	push	dx
	mov	ax, 1
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	mov	es, ax
	mov	cx, word ptr ds:[DATA_VALUE_KIND]
	mov	word ptr es:[0], cx
	mov	word ptr ds:[DATA_VALUE_KIND], ax
	mov	word ptr es:[2], 4
	pop	dx
	pop	di
@@2:	mov	bx, word ptr es:[2]
	add	word ptr es:[2], 4
	mov	word ptr es:[bx], di
	mov	word ptr es:[bx+2], dx
	ret
sub_CODE0_A634:	mov	cx, word ptr ds:[DATA_VALUE_KIND]
@@1:	jcxz	@@4
	mov	es, cx
	mov	bx, 4
@@2:	cmp	bx, word ptr es:[2]
	je	@@3
	cmp	dx, word ptr es:[bx]
	je	@@5
	add	bx, 4
	jmp	@@2
@@3:	mov	cx, word ptr es:[0]
	jmp	@@1
@@4:	stc
	ret
@@5:	mov	ax, word ptr es:[bx+2]
	ret
sub_CODE0_A65E:	mov	cx, word ptr ds:[DATA_VALUE_KIND]
@@1:	jcxz	@@2
	mov	ax, cx
	mov	es, ax
	push	word ptr es:[0]
	mov	dx, 1
	call	far ptr FREE_BLOCK
	pop	cx
	jmp	@@1
@@2:	ret
sub_CODE0_A679:	call	NEXT_TOKEN
	jb	@@1
	cmp	ax, word ptr ds:[SYM_LT]	; ">"
	je	@@2
	cmp	ax, word ptr ds:[V_7318]	; ","
	je	INIT_FIELD_POP
@@1:	stc
	ret
@@2:	add	si, 2
	mov	word ptr ds:[INIT_TOKEN_POS], si
	mov	si, offset R_CODE0_A745
	call	sub_CODE0_0A6B
	push	dx
	push	ax
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jb	L_CODE0_A6B6
	cmp	ax, word ptr ds:[SYM_GT]	; "?"
	jne	L_CODE0_A6B1
	add	si, 2
L_CODE0_A6AD:	pop	ax
	pop	dx
	clc
	ret
L_CODE0_A6B1:	mov	cx, E_TOO_MANY_INITIAL_VALUES
	jmp	short L_CODE0_A6B9
L_CODE0_A6B6:	mov	cx, E_NEED_RIGHT_ANGLE_BRACKET
L_CODE0_A6B9:	call	ERROR_REPORT
	jmp	L_CODE0_A6AD
INIT_FIELD_POP:	add	si, 2
	push	es
	mov	word ptr ds:[DATA_VALUE_KIND], 0
@@1:	call	NEXT_TOKEN
	jb	INIT_SKIP_TOKEN
	call	NOT_A_NAME
	je	INIT_SKIP_TOKEN
	add	si, 2
	push	dx
	call	NEXT_TOKEN
	pop	dx
	jb	INIT_SKIP_TOKEN
	cmp	ax, word ptr ds:[KW_EQUALS]
	jne	INIT_SKIP_TOKEN
	add	si, 2
	pop	es
	push	es
	push	dx
	mov	ax, dx
	call	sub_CODE0_0A48
	push	si
	mov	word ptr ds:[INIT_TOKEN_POS], si
	call	NEED_EXPRESSION
	pop	dx
	pop	di
	call	sub_CODE0_A5EA
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jb	INIT_SKIP_TOKEN
	cmp	ax, word ptr ds:[KW_ABS]
	jne	INIT_SKIP_TOKEN
	add	si, 2
	jmp	@@1
INIT_SKIP_TOKEN:	pop	es
	push	si
	mov	si, offset R_CODE0_A731
	call	sub_CODE0_0A6B
	pop	si
	push	dx
	push	ax
	call	sub_CODE0_A65E
	call	NEXT_TOKEN
	jb	@@1
	cmp	ax, word ptr ds:[V_731A]
	jne	@@1
	add	si, 2
	jmp	L_CODE0_A6AD
@@1:	mov	cx, E_NEED_RIGHT_CURLY_BRACKET
	jmp	L_CODE0_A6B9
R_CODE0_A731:	push	dx
	push	ax
	mov	dx, bx
	call	sub_CODE0_A634
	jae	@@1
	pop	ax
	pop	dx
	ret
@@1:	mov	si, ax
	mov	word ptr ds:[INIT_TOKEN_POS], si
	pop	ax
	pop	dx
R_CODE0_A745:	push	dx
	push	ax
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jb	L_CODE0_A784
	cmp	ax, word ptr ds:[SYM_GT]	; "NEAR"
	je	L_CODE0_A784
	cmp	ax, word ptr ds:[V_731A]	; "FAR"
	je	L_CODE0_A784
	cmp	ax, word ptr ds:[KW_ABS]	; "ABS"
	je	L_CODE0_A78E
	cmp	ax, word ptr ds:[SYM_QUESTION]	; "PTR"
	je	L_CODE0_A78B
	call	PARSE_OPERAND_RAW
	jb	L_CODE0_A784
	call	OPERAND_VALUE
	mov	dx, cx
	pop	cx
	pop	cx
INIT_SKIP_COMMA:	push	dx
	push	ax
	call	NEXT_TOKEN
	jb	L_CODE0_A784
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	jne	L_CODE0_A784
	add	si, 2
L_CODE0_A784:	pop	ax
	pop	dx
	mov	word ptr ds:[INIT_TOKEN_POS], si
	ret
; INIT_SKIP_TOKEN, INIT_FIELD_POP: INIT_NEXT_FIELD's "?" (INIT_SKIP_TOKEN steps over it) or empty
; field (","): the field's default AX:DX it saved is popped back unchanged, then INIT_SKIP_COMMA.
L_CODE0_A78B:	add	si, 2
L_CODE0_A78E:	pop	ax
	pop	dx
	jmp	INIT_SKIP_COMMA
sub_CODE0_A792:	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr ds:[DUP_REPEAT_COUNT], ax
	mov	ax, word ptr ds:[V_6DA8]
	mov	word ptr ds:[V_7242], ax
	jmp	CLEAR_EMITTED
sub_CODE0_A7A1:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]
	adc	dx, word ptr ds:[V_7242]
	mov	word ptr ds:[DATA_ITEM_COUNT], bx
	mov	word ptr ds:[V_723E], dx
	ret
sub_CODE0_A7B2:	push	word ptr ds:[V_7242]
	push	word ptr ds:[DUP_REPEAT_COUNT]
	xor	ax, ax
	mov	word ptr ds:[DUP_REPEAT_COUNT], ax
	mov	word ptr ds:[V_7242], ax
	push	es
	call	FOR_EACH_MEMBER
	pop	es
	pop	word ptr ds:[DUP_REPEAT_COUNT]
	pop	word ptr ds:[V_7242]
	ret
sub_CODE0_A7D0:	push	word ptr ds:[V_6DA8]
	push	word ptr ds:[LOCATION_COUNTER]
	push	es
	call	FOR_EACH_MEMBER
	pop	es
	add	ax, word ptr ds:[DUP_REPEAT_COUNT]
	adc	dx, word ptr ds:[V_7242]
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	word ptr ds:[V_6DA8], dx
	pop	word ptr ds:[STRUC_SIZE_SO_FAR]
	pop	word ptr ds:[V_6DC4]
	sub	ax, word ptr ds:[STRUC_SIZE_SO_FAR]
	sbb	dx, word ptr ds:[V_6DC4]
	mov	word ptr ds:[STRUC_SIZE_SO_FAR], ax
	mov	word ptr ds:[V_6DC4], dx
	ret
; STRUC_FILL_GAP, FILL_TO_ITEM_COUNT: in a structure instance, the bytes from the location counter
; up to a member reserved as a DUP of single bytes (NOTE_DUP_START, RESERVE_BYTES, NOTE_DUP_END;
; nothing when already there): STRUC_FILL_GAP up to the instance start (DUP_REPEAT_COUNT) plus the
; offset AX:DX; FILL_TO_ITEM_COUNT up to DATA_ITEM_COUNT, ES kept, zero flag when done, and "One
; non-null field allowed per union expansion" (E_ONE_FIELD_PER_UNION) with NZ when the location
; counter is already past it.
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
sub_CODE0_A829:	push	es
	mov	si, MEMBER_DATA_ROUTINES
	call	FOR_EACH_MEMBER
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
	call	NOTE_DUP_START
	mov	ax, 1
	call	RESERVE_BYTES
	call	NOTE_DUP_END
	pop	es
	clc
	ret
@@2:	mov	cx, E_ONE_FIELD_PER_UNION
	call	ERROR_REPORT
	stc
	ret
; NEED_EXPRESSION: the value at INIT_TOKEN_POS parsed (PARSE_OPERAND_RAW) and INIT_TOKEN_POS moved
; past it; when there is none, "Need expression" (2) and an empty operand (NEW_OPERAND). AX and CX
; kept.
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
R_CODE0_A87F:	call	sub_CODE0_A7A1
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
@@9:	call	sub_CODE0_A829
	jae	@@11
	call	FILL_TO_ITEM_COUNT
	jb	@@10
	mov	si, V_201E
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
R_CODE0_A921:	call	sub_CODE0_A7A1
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
@@4:	call	sub_CODE0_A829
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
R_CODE0_A9AA:	call	sub_CODE0_A7A1
	push	es
	mov	si, V_2046
	call	FOR_EACH_MEMBER
	pop	es
	jae	EMIT_DATA_MEMBER_RET
	call	FILL_TO_ITEM_COUNT
	jb	L_CODE0_A9C7
	mov	si, V_2014
	call	FOR_EACH_MEMBER
	call	STRUC_FILL_GAP
EMIT_DATA_MEMBER_RET:	clc
; EMIT_DATA_MEMBER_RET: return: the end of EMIT_DATA_MEMBER, also taken by EMIT_DATA_MEMBER and
; EMIT_NESTED_STRUCTURE when the entry holds no data or FILL_TO_ITEM_COUNT fails.
	ret
L_CODE0_A9C7:	mov	si, NESTED_SKIP_ROUTINES
	jmp	FOR_EACH_MEMBER
R_CODE0_A9CD:	call	sub_CODE0_A7A1
	push	es
	mov	dx, es
	call	sub_CODE0_A634
	pop	es
	jb	L_CODE0_AA26
	mov	si, ax
	mov	word ptr ds:[INIT_TOKEN_POS], si
	call	NEXT_TOKEN
	jb	L_CODE0_AA26
	cmp	ax, word ptr ds:[SYM_QUESTION]
	je	L_CODE0_AA1E
	call	FILL_TO_ITEM_COUNT
	jb	L_CODE0_AA20
; MEMBER_SIZE_DUP, MEMBER_SIZE_DATA, MEMBER_SIZE_SKIP: MEMBER_SIZE_ROUTINES (entry kinds as at
; MEMBER_INIT_ROUTINES): an entry's size added to INIT_MEMBER_SIZE: a nested DUP block's entries'
; size times its count AX:CX (MUL_32_RESULT), data bytes or reserved room CX (the carry is added to
; the low word again at MEMBER_SIZE_DATA (*1), not to the high word), a fixup nothing
; (MEMBER_SIZE_SKIP); a nested data list stops the walk (STOP_MEMBER_WALK).
MEMBER_SIZE_DUP:	push	word ptr ds:[INIT_MEMBER_COUNT]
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
L_CODE0_AA1E:	clc
	ret
L_CODE0_AA20:	mov	si, MEMBER_SKIP_ROUTINES
	jmp	FOR_EACH_MEMBER
L_CODE0_AA26:	call	sub_CODE0_A829
	jae	L_CODE0_AA1E
	call	FILL_TO_ITEM_COUNT
	jb	L_CODE0_AA1E
	mov	si, STRUC_DEFAULT_ROUTINES
	jmp	FOR_EACH_MEMBER
R_CODE0_AA36:	push	word ptr ds:[V_724C]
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
	call	far ptr sub_C0F9B_5900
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
; skipped (INIT_VALUE_LEFT), and the rest get their defaults (INIT_DATA_DEFAULT,
; EMIT_DUP_DEFAULTS; INIT_MEMBER_COUNT counts the entries done). INIT_DUP_VALUE, a nested DUP
; block: as the first entry only a DUP of single bytes takes the value (DATA_ITEM_DB, so a
; string), the rest of its count filled with its defaults; otherwise, or when value bytes are left
; over, "Illegal override in structure" (E_ILLEGAL_STRUCTURE_OVERRIDE) and its defaults.
; INIT_ADDRESS_VALUE: a fixup noted only once the value is placed (INIT_MEMBER_COUNT not zero). A
; nested data list stops the walk.
INIT_DUP_VALUE:	cmp	word ptr ds:[INIT_VALUE_LEFT], 0
	jne	@@2
	cmp	word ptr ds:[INIT_MEMBER_COUNT], 0
	jne	@@3
	push	cx
	push	ax
	push	es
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
@@1:	pop	es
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
R_CODE0_AAD6:	call	INIT_DUP_VALUE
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
; ERROR_STRUCT_OVERRIDE: "Illegal override in structure" (50h; CX kept), then on into
; INIT_DATA_DEFAULT; INIT_VALUE_HANDLERS's entry for the sizes no data item has, also jumped to by
; INIT_DATA_VALUE for a size of 0Bh or more. Both come after NEED_EXPRESSION, so ES is the parsed
; operand by then, not the entry, and the CX bytes INIT_COPY_VALUE copies from ES:DI are not the
; entry's default bytes (inferred).
ERROR_STRUCT_OVERRIDE:	push	cx
	mov	cx, E_ILLEGAL_STRUCTURE_OVERRIDE
	call	ERROR_REPORT
	pop	cx
; INIT_DATA_DEFAULT: a data entry (bytes or reserved room) of a DUP block given a value, once the
; value has been placed (INIT_DATA_VALUE with INIT_MEMBER_COUNT not zero) or after
; ERROR_STRUCT_OVERRIDE: counted (INIT_MEMBER_COUNT), and CX bytes at ES:DI emitted
; (INIT_COPY_VALUE). From INIT_DATA_VALUE for data bytes, that is the entry's default (ES the entry,
; DI = 0Eh from FOR_EACH_MEMBER). FOR_EACH_MEMBER does not load DI for reserved room, and after
; ERROR_STRUCT_OVERRIDE ES is the parsed operand. In MASM mode a one-byte entry gets a blank instead
; (ES:DI = SS:BLANK_TEXT), so a short string is padded with blanks (inferred); carry clear.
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
; INIT_ADDRESS_VALUE: an address member given a value: INIT_ADDRESS when INIT_MEMBER_COUNT is not
; zero.
INIT_ADDRESS_VALUE:	cmp	word ptr ds:[INIT_MEMBER_COUNT], 0
	jne	INIT_ADDRESS
	ret
; EMIT_DUP_DEFAULTS, EMIT_DATA_MEMBER, EMIT_NESTED_STRUCTURE: entries emitted with their defaults
; only (no initializer is read). The table at STRUC_DEFAULT_ROUTINES (kinds as at
; MEMBER_INIT_ROUTINES: EMIT_DUP_DEFAULTS, INIT_COPY_VALUE, INIT_RESERVED, INIT_ADDRESS,
; STOP_MEMBER_WALK) emits a DUP block's contents; EMIT_DUP_DEFAULTS, its entry for a nested DUP
; block, wraps them in NOTE_DUP_START (count AX:CX) and NOTE_DUP_END. The table at
; MEMBER_EMIT_ROUTINES (INIT_NESTED_STRUCTURE's defaults for a nested data list) places each entry
; at its offset BX:DX from the instance start: EMIT_DATA_MEMBER a DUP block, EMIT_NESTED_STRUCTURE a
; nested list (then filled up to its end, STRUC_FILL_GAP), each only when it holds data
; (MEMBER_DATA_ROUTINES) and after FILL_TO_ITEM_COUNT (which reports a second non-null field of a
; union, E_ONE_FIELD_PER_UNION).
EMIT_DUP_DEFAULTS:	push	es
	call	NOTE_DUP_START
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
R_CODE0_AB56:	call	INIT_DUP_VALUE
	jb	R_CODE0_AB5C
	ret
R_CODE0_AB5C:	push	es
	call	NOTE_DUP_START
	pop	es
	push	es
	mov	dx, es
	call	sub_CODE0_A634
	pop	es
	jb	@@2
	mov	si, ax
	mov	word ptr ds:[INIT_TOKEN_POS], si
	call	NEXT_TOKEN
	jb	@@2
	cmp	ax, word ptr ds:[SYM_QUESTION]
	je	@@1
	mov	word ptr ds:[INIT_MEMBER_COUNT], 0
	mov	word ptr ds:[INIT_VALUE_LEFT], 0
	mov	si, V_1FE2
	call	sub_CODE0_A7B2
	cmp	word ptr ds:[INIT_VALUE_LEFT], 0
	je	@@4
	mov	cx, E_ILLEGAL_STRUCTURE_OVERRIDE
	call	ERROR_REPORT
	jmp	short @@4
@@1:	mov	si, V_200A
	jmp	short @@3
@@2:	mov	si, MEMBER_EMIT_ROUTINES
@@3:	call	sub_CODE0_A7B2
@@4:	jmp	short L_CODE0_ABB9
R_CODE0_ABA9:	mov	si, MEMBER_EMIT_ROUTINES
	jmp	short L_CODE0_ABCC
R_CODE0_ABAE:	push	es
	call	NOTE_DUP_START
	pop	es
	mov	si, V_200A
	call	sub_CODE0_A7B2
L_CODE0_ABB9:	mov	bx, es
	mov	es, word ptr ds:[CURRENT_STRUCTURE]
	mov	ax, bx
	call	sub_CODE0_0F2D
	call	NOTE_DUP_END
R_CODE0_ABC7:	clc
	ret
R_CODE0_ABC9:	mov	si, V_200A
L_CODE0_ABCC:	push	si
	push	es
	xor	bl, bl
	call	OPEN_NESTED_STRUCTURE
	pop	es
	pop	si
	call	sub_CODE0_A7D0
	call	FINISH_STRUCTURE
	clc
	ret
R_CODE0_ABDD:	call	sub_CODE0_A7A1
	call	sub_CODE0_A829
	jae	L_CODE0_ABF3
	call	FILL_TO_ITEM_COUNT
	jb	L_CODE0_ABF3
	mov	si, STRUC_DEFAULT_ROUTINES
	call	FOR_EACH_MEMBER
	call	STRUC_FILL_GAP
L_CODE0_ABF3:	clc
	ret
R_CODE0_ABF5:	call	sub_CODE0_A7A1
	call	sub_CODE0_A829
	jae	L_CODE0_ABF3
	call	FILL_TO_ITEM_COUNT
	jne	L_CODE0_ABF3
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
R_CODE0_ACBE:	push	es
	mov	dx, es
	call	sub_CODE0_A634
	pop	es
	jb	R_CODE0_ACDB
	mov	si, ax
	mov	word ptr ds:[INIT_TOKEN_POS], si
	call	NEXT_TOKEN
	jb	R_CODE0_ACDB
	cmp	ax, word ptr ds:[SYM_QUESTION]
	stc
	jne	@@1
	clc
@@1:	ret
R_CODE0_ACDB:	mov	si, V_2046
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
CODE0	ends
	end
