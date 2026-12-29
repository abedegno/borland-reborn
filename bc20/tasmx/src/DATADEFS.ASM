; DATADEFS.ASM: DB, DW, DD, DQ, DP/DF and DT, and the values of structures, unions and records.
; DEFINE_DATA takes the list of items with DUP and "?"; the INIT_ routines fill a structure from
; "<...>", the EMIT_ and SKIP_ routines take its default values or pass a member over.
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
; what this module gives the others
	public	RECORD_INIT_VALUE, STRUC_OR_RECORD_DATA, NAMED_STRUC_OR_RECORD_DATA, DIR_DB, NAMED_DB
	public	DIR_DW, NAMED_DW, DIR_DD, NAMED_DD, DIR_DQ, NAMED_DQ, DIR_DP, NAMED_DP, DIR_DT, NAMED_DT
	public	DATA_DEBUG_TYPE, DATA_DEBUG_NEAR_PTR, DATA_DEBUG_FAR_PTR, DATA_DEBUG_NEAR32_PTR
	public	DATA_DEBUG_FAR32_PTR, STOP_MEMBER_WALK, INIT_NESTED_STRUCTURE, INIT_DUP_BLOCK, MEMBER_SIZE_DUP
	public	MEMBER_SIZE_DATA, MEMBER_SIZE_SKIP, INIT_DUP_VALUE, INIT_DATA_VALUE, ERROR_STRUCT_OVERRIDE
	public	INIT_ADDRESS_VALUE, EMIT_DUP_DEFAULTS, INIT_RESERVED, INIT_ADDRESS, EMIT_NESTED_STRUCTURE
	public	EMIT_DATA_MEMBER, SKIP_INIT_VALUE, SKIP_NESTED_STRUCTURE, CONTINUE_MEMBER_WALK, SKIP_DATA_MEMBER
	public	STRUC_HAS_DATA, MEMBER_HAS_DATA, MEMBER_HAS_NO_DATA
; routines of the other modules
	extrn	ADD_STRUC_MEMBER:near, CHECK_LABEL_NAME:near, CHECK_STRUC_MEMBER_NAME:near
	extrn	CLEAR_EMITTED:near, DATA_ITEM_DB:near, DEBUG_FAR32_PTR_TYPE:near, DEBUG_FAR_PTR_TYPE:near
	extrn	DEBUG_NEAR32_PTR_TYPE:near, DEBUG_NEAR_PTR_TYPE:near, DEBUG_TYPE:near, DEFINE_HERE:near
	extrn	DEFINE_STRUC_MEMBER:near, DIRECTIVE_START:near, STRUC_MEMBER_DONE:near
	extrn	END_OF_STATEMENT:near, ERROR_REPORT:near, FOR_EACH_MEMBER:near, HANDLE_ADDRESS:near
	extrn	INIT_COPY_VALUE:near, IS_RECORD:near, MUL_32_RESULT:near, NAME_SYMBOL:near, NEW_OPERAND:near
	extrn	NEW_OPERAND_AX_DX:near, NEXT_TOKEN:near, NEXT_TOKEN_REAL:near, NOTE_ADDRESS_FIXUP:near
	extrn	NOTE_ARRAY_TYPE:near, NOTE_STRUC_MEMBER_DEBUG:near, NOTE_DUP_END:near, NOTE_DUP_START:near
	extrn	NOTE_LABEL_DEFINED:near, OPERAND_COUNT:near, OPERAND_VALUE:near, PARSE_OPERAND_RAW:near
	extrn	RECORD_DEFAULT_VALUE:near, RECORD_TYPE_INFO:near, RESERVE_BYTES:near, RESTART_STATEMENT:near
	extrn	SET_SYMBOL_SIZE_LENGTH:near, SKIP_REST_OF_LINE:near, STRUCTURE_SIZE:near
	extrn	STRUC_DATA_ITEM:near, XREF_DEF_IF_LISTING:near, XREF_NOTE_USE:near
; the variables and tables of DATA.ASM this module uses
	extrn	BLANK_TEXT:abs, CURRENT_SEGMENT:abs, CURRENT_STRUCTURE:abs, DATA_DEBUG_TYPE_INDEX:abs
	extrn	DATA_FIRST_TOKEN_HANDLER:abs, DATA_ITEM_COUNT:abs, DATA_ITEM_HANDLERS:abs
	extrn	DATA_NAME_SYMBOL:abs, DATA_PTR_TARGET:abs, DATA_PTR_TARGET_CODE:abs
	extrn	DATA_RESERVE_HANDLERS:abs, DATA_TYPE_CODE:abs, DATA_TYPE_SYMBOL:abs, DATA_UNINIT_HANDLER:abs
	extrn	DATA_VALUE_HANDLER:abs, DATA_VALUE_HANDLERS:abs, DATA_VALUE_KIND:abs, DUP_REPEAT_COUNT:abs
	extrn	EXPR_STACK_LIMIT:abs, INIT_MEMBER_COUNT:abs, INIT_MEMBER_SIZE:abs, INIT_STRUC_TYPE:abs
	extrn	INIT_TOKEN_POS:abs, INIT_VALUE_HANDLERS:abs, INIT_VALUE_LEFT:abs, KW_COMMA:abs, KW_DUP:abs
	extrn	KW_LPAREN:abs, KW_RPAREN:abs, LINE_STATUS_FLAGS:abs, LOCATION_COUNTER:abs
	extrn	MEMBER_DATA_ROUTINES:abs, MEMBER_EMIT_ROUTINES:abs, MEMBER_INIT_ROUTINES:abs
	extrn	MEMBER_SIZE_ROUTINES:abs, MEMBER_SKIP_ROUTINES:abs, MEMBER_VALUE_ROUTINES:abs
	extrn	MODE_FLAGS:abs, NESTED_SKIP_ROUTINES:abs, RADIX_AND_STACK_FLAGS:abs
	extrn	STRUC_DEFAULT_ROUTINES:abs, SYM_DATA_CLASS:abs, SYM_GT:abs, SYM_LT:abs, SYM_QUESTION:abs
	extrn	WARNING_FLAGS:abs
SEG1	segment byte public 'CODE'
	assume	cs:SEG1
; RECORD_INIT_VALUE: a record's initial value "<...>": its fields' values packed together.
RECORD_INIT_VALUE:	call	far ptr HANDLE_ADDRESS
	call	NEXT_TOKEN
	jne	@@1
	cmp	ax, word ptr ds:[SYM_LT]
	je	@@2
@@1:	ret
@@2:	add	si, 2
	push	word ptr ds:[INIT_TOKEN_POS]
	mov	word ptr ds:[INIT_TOKEN_POS], si
	mov	si, offset INIT_NEXT_FIELD
	call	RECORD_DEFAULT_VALUE
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	pop	word ptr ds:[INIT_TOKEN_POS]
	push	ax
	push	dx
	call	NEXT_TOKEN
	jne	@@4
	cmp	ax, word ptr ds:[SYM_GT]
	jne	@@5
	add	si, 2
	xor	al, al
@@3:	pop	dx
	pop	ax
	ret
@@4:	mov	cx, E_NEED_RIGHT_ANGLE_BRACKET
	jmp	short @@6
@@5:	mov	cx, E_TOO_MANY_INITIAL_VALUES
@@6:	call	ERROR_REPORT
	xor	al, al
	jmp	@@3
; STRUC_OR_RECORD_DATA: a data definition whose directive is the structure or record name AX,
; without a name (DX zero), like DIR_DB.
STRUC_OR_RECORD_DATA:	xor	dx, dx
; NAMED_STRUC_OR_RECORD_DATA: the same with the name DX, like NAMED_DB: a record (IS_RECORD) by its
; type code and debug type (RECORD_TYPE_INFO's BL and BP), a structure as size code 0Ah (error
; E_NOT_ALLOWED_IN_STRUCTURE for the structure being defined), each with its value handlers, then
; DEFINE_DATA.
NAMED_STRUC_OR_RECORD_DATA:	mov	word ptr ds:[DATA_TYPE_SYMBOL], ax
	mov	word ptr ds:[INIT_STRUC_TYPE], ax
	push	ax
	call	DIRECTIVE_START
	pop	bx
	jne	@@2
	call	XREF_NOTE_USE
	mov	ax, bx
	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], offset NEXT_TOKEN
	call	IS_RECORD
	je	@@3
	cmp	ax, word ptr ds:[CURRENT_STRUCTURE]
	jne	@@1
	and	ax, ax
	je	@@1
	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT
@@1:	mov	word ptr ds:[DATA_VALUE_HANDLER], offset STRUC_VALUE_ITEM
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset STRUC_RESERVE_ITEM
	mov	word ptr ds:[DATA_DEBUG_TYPE_INDEX], 0
	mov	al, 0Ah
	jmp	DEFINE_DATA
@@2:	jmp	SKIP_REST_OF_LINE
@@3:	mov	word ptr ds:[DATA_TYPE_SYMBOL], 0
	call	far ptr HANDLE_ADDRESS
	push	dx
	call	RECORD_TYPE_INFO
	pop	dx
	mov	word ptr ds:[DATA_DEBUG_TYPE_INDEX], bp
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset RECORD_VALUE_ITEM
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset DATA_RESERVE_ITEM
	mov	al, bl
	and	al, 0Fh
	jmp	short DEFINE_DATA

; DIR_DB: the DB directive.
DIR_DB:	xor	dx, dx

; NAMED_DB: name DB.
NAMED_DB:	mov	al, 1
	jmp	short DATA_DIRECTIVE

; DIR_DW: the DW directive.
DIR_DW:	xor	dx, dx

; NAMED_DW: name DW.
NAMED_DW:	mov	al, 2
	jmp	short DATA_DIRECTIVE

; DIR_DD: the DD directive.
DIR_DD:	xor	dx, dx

; NAMED_DD: name DD.
NAMED_DD:	mov	al, 3
	jmp	short DEFINE_DATA_REAL

; DIR_DQ: the DQ directive.
DIR_DQ:	xor	dx, dx

; NAMED_DQ: name DQ.
NAMED_DQ:	mov	al, 4
	jmp	short DEFINE_DATA_REAL

; DIR_DP: the DP and DF directives.
DIR_DP:	xor	dx, dx

; NAMED_DP: name DP and name DF.
NAMED_DP:	mov	al, 5
	jmp	short DATA_DIRECTIVE

; DIR_DT: the DT directive.
DIR_DT:	xor	dx, dx

; NAMED_DT: name DT.
NAMED_DT:	mov	al, 6
	jmp	short DEFINE_DATA_REAL

; DATA_DIRECTIVE: the common start of DB, DW and DP/DF (AL 1, 2, 5; DD, DQ and DT go through
; DEFINE_DATA_REAL): plain data (DATA_TYPE_SYMBOL and DATA_DEBUG_TYPE_INDEX 0), the item handlers
; set (first token NEXT_TOKEN, value DATA_VALUE_ITEM, "?" DATA_RESERVE_ITEM), then DEFINE_DATA.
DATA_DIRECTIVE:	xor	cx, cx
	mov	word ptr ds:[DATA_TYPE_SYMBOL], cx
	mov	word ptr ds:[DATA_DEBUG_TYPE_INDEX], cx
	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], offset NEXT_TOKEN
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset DATA_VALUE_ITEM
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset DATA_RESERVE_ITEM
	jmp	short DEFINE_DATA

; DEFINE_DATA_REAL: the common start of DD, DQ and DT (AL 3, 4, 6), whose values may be real
; numbers: as DATA_DIRECTIVE, but the first token of each item comes from DATA_REAL_FIRST_TOKEN
; (NEXT_TOKEN in Ideal mode, else NEXT_TOKEN_REAL, the lexer with LEXF_REAL), and in MASM mode
; without a name the statement is first tokenized again (RESTART_STATEMENT); then DEFINE_DATA.
DEFINE_DATA_REAL:	xor	cx, cx
	mov	word ptr ds:[DATA_TYPE_SYMBOL], cx
	mov	word ptr ds:[DATA_DEBUG_TYPE_INDEX], cx
	and	dx, dx
	jne	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	push	ax
	call	RESTART_STATEMENT
	pop	ax
@@1:	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], offset DATA_REAL_FIRST_TOKEN
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset DATA_VALUE_ITEM
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset DATA_RESERVE_ITEM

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
DEFINE_DATA:	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_HAS_CODE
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
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[DATA_TYPE_SYMBOL]
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	call	CHECK_LABEL_NAME
	jne	@@2
	call	DEFINE_HERE
	push	word ptr ds:[LOCATION_COUNTER]
	push	word ptr ds:[LOCATION_COUNTER+2]
	call	@@8
	call	DATA_ITEM_DEBUG_TYPE
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	pop	dx
	pop	ax
	call	NOTE_LABEL_DEFINED
	jmp	END_OF_STATEMENT
@@2:	mov	word ptr ds:[DATA_NAME_SYMBOL], 0
@@3:	call	@@8
	jmp	END_OF_STATEMENT
@@4:	jmp	SKIP_REST_OF_LINE
@@5:	cmp	word ptr ds:[DATA_NAME_SYMBOL], 0
	je	@@6
	mov	ax, word ptr ds:[CURRENT_STRUCTURE]
	call	far ptr HANDLE_ADDRESS
	mov	dx, word ptr ds:[DATA_TYPE_SYMBOL]
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	call	ADD_STRUC_MEMBER
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@6
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	CHECK_STRUC_MEMBER_NAME
	jne	@@6
	call	XREF_DEF_IF_LISTING
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	mov	cx, word ptr ds:[DATA_TYPE_SYMBOL]
	call	DEFINE_STRUC_MEMBER
@@6:	push	word ptr ds:[LOCATION_COUNTER]
	push	word ptr ds:[LOCATION_COUNTER+2]
	mov	ax, 1
	xor	cx, cx
	call	NOTE_DUP_START
	call	@@8
	call	NOTE_DUP_END
	call	STRUC_MEMBER_DONE
	call	DATA_ITEM_DEBUG_TYPE
	mov	cx, word ptr ds:[DATA_NAME_SYMBOL]
	pop	dx
	pop	ax
	call	NOTE_STRUC_MEMBER_DEBUG
	mov	al, byte ptr ds:[LINE_STATUS_FLAGS]
	test	al, LINEF_FORWARD_REF
	je	@@7
	and	byte ptr ds:[LINE_STATUS_FLAGS], not LINEF_FORWARD_REF
	mov	cx, E_ILLEGAL_FORWARD_REFERENCE
	call	ERROR_REPORT
@@7:	jmp	END_OF_STATEMENT
@@8:	call	DEFINE_DATA_ITEMS
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]
	and	ax, ax
	je	@@9
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[DATA_ITEM_COUNT]
	mov	dx, word ptr ds:[DATA_ITEM_COUNT+2]
	mov	cx, word ptr ds:[DUP_REPEAT_COUNT]
	mov	di, word ptr ds:[DUP_REPEAT_COUNT+2]
	jmp	SET_SYMBOL_SIZE_LENGTH
@@9:	ret
; DEFINE_DATA_ITEMS: a data definition's comma-separated items, each through
; DATA_FIRST_TOKEN_HANDLER ("?" or a value), the item and DUP counts and pointer target saved around
; the list.
DEFINE_DATA_ITEMS:	call	@@3
	push	word ptr ds:[DATA_ITEM_COUNT]
	push	word ptr ds:[DATA_ITEM_COUNT+2]
	push	word ptr ds:[DUP_REPEAT_COUNT]
	push	word ptr ds:[DUP_REPEAT_COUNT+2]
	push	word ptr ds:[DATA_PTR_TARGET_CODE]
	push	word ptr ds:[DATA_PTR_TARGET]
@@1:	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@2
	add	si, 2
	call	@@3
	jmp	@@1
@@2:	xor	al, al
	pop	word ptr ds:[DATA_PTR_TARGET]
	pop	word ptr ds:[DATA_PTR_TARGET_CODE]
	pop	word ptr ds:[DUP_REPEAT_COUNT+2]
	pop	word ptr ds:[DUP_REPEAT_COUNT]
	pop	word ptr ds:[DATA_ITEM_COUNT+2]
	pop	word ptr ds:[DATA_ITEM_COUNT]
	ret
@@3:	call	word ptr ds:[DATA_FIRST_TOKEN_HANDLER]
	jne	ERROR_DATA_ITEM
	cmp	ax, word ptr ds:[SYM_QUESTION]
	jne	DATA_ITEM_VALUE
	add	si, 2
	call	NEXT_TOKEN
	jne	DATA_ITEM_UNINIT
	cmp	ax, word ptr ds:[KW_COMMA]
	je	DATA_ITEM_UNINIT
	cmp	ax, word ptr ds:[KW_RPAREN]
	jne	DATA_ITEM_BACK

; DATA_ITEM_UNINIT, ERROR_DATA_ITEM, DATA_ITEM_BACK, DATA_ITEM_VALUE, DATA_ITEM_DONE: the end of one
; item of DEFINE_DATA_ITEMS. DATA_ITEM_UNINIT: an uninitialized item ("?" alone before ",", ")" or
; the end, or a value that does not parse): the "?" handler (DATA_UNINIT_HANDLER),
; pointer kind 0, then DATA_ITEM_DONE. ERROR_DATA_ITEM: no first token:
; "Missing operand - trailing ? assumed" (E_MISSING_OPERAND), then as "?". DATA_ITEM_BACK: a "?"
; followed by more is backed up over and taken as a value. DATA_ITEM_VALUE: the value through
; DATA_VALUE_HANDLER, as "?" when it fails (NZ). DATA_ITEM_DONE (also the value handlers' end): the
; item's count AX:CX kept in DATA_ITEM_COUNT, then DATA_DUP_COUNT.
DATA_ITEM_UNINIT:	call	word ptr ds:[DATA_UNINIT_HANDLER]
	mov	byte ptr ds:[DATA_VALUE_KIND], 0
	jmp	short DATA_ITEM_DONE
ERROR_DATA_ITEM:	mov	cx, E_MISSING_OPERAND+ERRF_WARNING
	call	ERROR_REPORT
	jmp	DATA_ITEM_UNINIT
DATA_ITEM_BACK:	sub	si, 2
DATA_ITEM_VALUE:	call	word ptr ds:[DATA_VALUE_HANDLER]
	jne	DATA_ITEM_UNINIT
	ret
DATA_ITEM_DONE:	mov	word ptr ds:[DATA_ITEM_COUNT], ax
	mov	word ptr ds:[DATA_ITEM_COUNT+2], cx

; DATA_DUP_COUNT: DUP_REPEAT_COUNT reset to 1 (an item that is not a DUP); PARSE_DUP sets the
; count before DUP.
DATA_DUP_COUNT:	mov	word ptr ds:[DUP_REPEAT_COUNT], 1
	mov	word ptr ds:[DUP_REPEAT_COUNT+2], 0
	ret
; PARSE_DUP: "count DUP (items)" with the DUP word current: the count (OPERAND_COUNT) kept in
; DUP_REPEAT_COUNT, the item list in parentheses (DEFINE_DATA_ITEMS, nesting) between NOTE_DUP_START
; and NOTE_DUP_END; error E_EXPRESSION_TOO_COMPLEX when nesting reaches EXPR_STACK_LIMIT, 5 with no
; "(", 0 with no ")".
PARSE_DUP:	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]
	jb	@@1
	add	si, 2
	call	OPERAND_COUNT
	mov	word ptr ds:[DUP_REPEAT_COUNT], ax
	mov	word ptr ds:[DUP_REPEAT_COUNT+2], cx
	call	NOTE_DUP_START
	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_LPAREN]
	jne	@@2
	add	si, 2
	jmp	short @@3
@@1:	mov	cx, E_EXPRESSION_TOO_COMPLEX+ERRF_FATAL
	jmp	ERROR_REPORT
@@2:	mov	cx, E_NEED_LEFT_PARENTHESIS
	call	ERROR_REPORT
@@3:	push	word ptr ds:[DUP_REPEAT_COUNT]
	push	word ptr ds:[DUP_REPEAT_COUNT+2]
	call	DEFINE_DATA_ITEMS
	pop	word ptr ds:[DUP_REPEAT_COUNT+2]
	pop	word ptr ds:[DUP_REPEAT_COUNT]
	call	NEXT_TOKEN
	jne	@@4
	cmp	ax, word ptr ds:[KW_RPAREN]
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
	xor	al, al
	ret

; DATA_ITEM_DEBUG_TYPE: after a data definition's items, BX = the debug type index of its data:
; through DATA_VALUE_HANDLERS by the pointer kind DATA_VALUE_KIND (DATA_VALUE_KIND;
; DATA_DEBUG_TYPE . DATA_DEBUG_FAR32_PTR), then an array type of it (DATA_ARRAY_TYPE,
; NOTE_ARRAY_TYPE) when the DUP count is not 1, or for DB when DATA_ITEM_COUNT is not 1 (a string).
; It parses no value.
DATA_ITEM_DEBUG_TYPE:	mov	bl, byte ptr ds:[DATA_VALUE_KIND]
	xor	bh, bh
	shl	bx, 1
	call	word ptr [bx+DATA_VALUE_HANDLERS]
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

; DATA_DEBUG_TYPE, DATA_DEBUG_NEAR_PTR, DATA_DEBUG_FAR_PTR, DATA_DEBUG_NEAR32_PTR,
; DATA_DEBUG_FAR32_PTR: DATA_ITEM_DEBUG_TYPE's table at DATA_VALUE_HANDLERS: BX = the data's debug
; type, by its pointer kind (DATA_DEBUG_TYPE: DATA_DEBUG_TYPE_INDEX when already known, else
; DEBUG_TYPE of DATA_TYPE_CODE and DATA_TYPE_SYMBOL; the others a pointer type to
; DATA_PTR_TARGET_CODE and DATA_PTR_TARGET). After them come the item handlers the data directives
; store: DATA_REAL_FIRST_TOKEN (DD, DQ, DT: an item's first token, NEXT_TOKEN in Ideal mode, else
; NEXT_TOKEN_REAL); DATA_RESERVE_ITEM (the "?" of plain data and of a record: DATA_RESERVE_HANDLERS
; by DATA_TYPE_CODE); STRUC_RESERVE_ITEM (a structure's "?": its size reserved as a DUP);
; DATA_VALUE_ITEM (a plain value, parsed with MODEF_P386 set: "count DUP" to PARSE_DUP, else
; DATA_ITEM_HANDLERS by DATA_TYPE_CODE, with "Directive ignored in Turbo Pascal model"
; (E_IGNORED_IN_TPASCAL) in the segment named DATA outside a structure under RSF_TPASCAL when
; WARNF_TPI is on); RECORD_VALUE_ITEM (a record's value: "<...>" through RECORD_DEFAULT_VALUE with
; INIT_NEXT_FIELD, then emitted as DATA_VALUE_ITEM emits a value ("Too many initial values"
; (E_TOO_MANY_INITIAL_VALUES), "Need right angle bracket" (9)), or an expression before DUP; else
; "Need angle brackets for structure fill" (E_NEED_ANGLE_BRACKETS)); STRUC_VALUE_ITEM (a structure's
; value: "<...>" through FOR_EACH_MEMBER with MEMBER_INIT_ROUTINES from the location counter (kept
; in DUP_REPEAT_COUNT), then STRUC_FILL_GAP to its size (E_TOO_MANY_INITIAL_VALUES,
; E_NEED_RIGHT_ANGLE_BRACKET as for a record); without "<" as RECORD_VALUE_ITEM without "<").
DATA_DEBUG_TYPE:	mov	bx, word ptr ds:[DATA_DEBUG_TYPE_INDEX]
	and	bx, bx
	jne	DATA_ITEM_DEBUG_TYPE_RET
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	mov	ax, word ptr ds:[DATA_TYPE_SYMBOL]
	jmp	DEBUG_TYPE
DATA_DEBUG_NEAR_PTR:	mov	bl, byte ptr ds:[DATA_PTR_TARGET_CODE]
	mov	ax, word ptr ds:[DATA_PTR_TARGET]
	jmp	DEBUG_NEAR_PTR_TYPE
DATA_DEBUG_FAR_PTR:	mov	bl, byte ptr ds:[DATA_PTR_TARGET_CODE]
	mov	ax, word ptr ds:[DATA_PTR_TARGET]
	jmp	DEBUG_FAR_PTR_TYPE
DATA_DEBUG_NEAR32_PTR:	mov	bl, byte ptr ds:[DATA_PTR_TARGET_CODE]
	mov	ax, word ptr ds:[DATA_PTR_TARGET]
	jmp	DEBUG_NEAR32_PTR_TYPE
DATA_DEBUG_FAR32_PTR:	mov	bl, byte ptr ds:[DATA_PTR_TARGET_CODE]
	mov	ax, word ptr ds:[DATA_PTR_TARGET]
	jmp	DEBUG_FAR32_PTR_TYPE
DATA_REAL_FIRST_TOKEN	label	near	; DATA_FIRST_TOKEN_HANDLER of DD, DQ, DT (see the comment at DATA_DEBUG_TYPE)
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL	; (*1)
	je	@@1
	jmp	NEXT_TOKEN
@@1:	call	NEXT_TOKEN_REAL
	jne	@@5
	push	si
	push	ax
@@2:	and	ah, ah
	jne	@@3
	call	NEXT_TOKEN_REAL
	jne	@@4
	add	si, 2
	jmp	@@2
@@3:	xor	al, al
@@4:	pop	ax
	pop	si
@@5:	ret
DATA_RESERVE_ITEM	label	near	; DATA_UNINIT_HANDLER of plain data and records (see the comment at DATA_DEBUG_TYPE)
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	sub	bl, 21h
	xor	bh, bh
	shl	bx, 1
	jmp	word ptr [bx+DATA_RESERVE_HANDLERS]
STRUC_RESERVE_ITEM	label	near	; DATA_UNINIT_HANDLER of a structure (see the comment at DATA_DEBUG_TYPE)
	mov	ax, word ptr ds:[INIT_STRUC_TYPE]
	call	far ptr HANDLE_ADDRESS
	call	STRUC_DATA_ITEM
	call	STRUCTURE_SIZE
	mov	cx, dx
	push	ax
	push	cx
	call	NOTE_DUP_START
	mov	ax, 1
	call	RESERVE_BYTES
	call	NOTE_DUP_END
	pop	cx
	pop	ax
	ret
DATA_VALUE_ITEM	label	near	; DATA_VALUE_HANDLER of plain data (see the comment at DATA_DEBUG_TYPE)
	push	word ptr ds:[MODE_FLAGS]
	or	word ptr ds:[MODE_FLAGS], MODEF_P386
	call	PARSE_OPERAND_RAW
	pop	word ptr ds:[MODE_FLAGS]
	jne	@@8
	call	NEXT_TOKEN
	jne	@@6
	cmp	ax, word ptr ds:[KW_DUP]
	je	@@10
@@6:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	@@9
@@7:	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	sub	bl, 21h
	xor	bh, bh
	shl	bx, 1
	call	word ptr [bx+DATA_ITEM_HANDLERS]
	xor	cx, cx
	mov	word ptr ds:[DATA_PTR_TARGET_CODE], bx
	mov	word ptr ds:[DATA_PTR_TARGET], di
	jmp	DATA_ITEM_DONE
@@8:	ret
@@9:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	@@7
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	cmp	ax, word ptr ds:[SYM_DATA_CLASS]
	jne	@@7
	test	word ptr ds:[WARNING_FLAGS], WARNF_TPI
	je	@@7
	mov	cx, E_IGNORED_IN_TPASCAL+ERRF_WARNING
	call	ERROR_REPORT
	jmp	@@7
@@10:	jmp	PARSE_DUP
RECORD_VALUE_ITEM	label	near	; DATA_VALUE_HANDLER of a record (see the comment at DATA_DEBUG_TYPE)
	mov	byte ptr ds:[DATA_VALUE_KIND], 0
	call	NEXT_TOKEN
	jne	@@12
	cmp	ax, word ptr ds:[SYM_LT]
	jne	@@16
	add	si, 2
	mov	word ptr ds:[INIT_TOKEN_POS], si
	mov	si, offset INIT_NEXT_FIELD
	mov	ax, word ptr ds:[INIT_STRUC_TYPE]
	call	far ptr HANDLE_ADDRESS
	call	RECORD_DEFAULT_VALUE
	call	NEW_OPERAND_AX_DX
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jne	@@14
	cmp	ax, word ptr ds:[SYM_GT]
	jne	@@13
	add	si, 2
@@11:	call	@@6
	xor	al, al
@@12:	ret
@@13:	mov	cx, E_TOO_MANY_INITIAL_VALUES
	jmp	short @@15
@@14:	mov	cx, E_NEED_RIGHT_ANGLE_BRACKET
@@15:	call	ERROR_REPORT
	jmp	@@11
@@16:	call	PARSE_OPERAND_RAW
	jne	@@12
	call	NEXT_TOKEN
	jne	@@17
	cmp	ax, word ptr ds:[KW_DUP]
	jne	@@17
	jmp	PARSE_DUP
@@17:	mov	cx, E_NEED_ANGLE_BRACKETS
	call	ERROR_REPORT
	xor	ax, ax
	xor	cx, cx
	jmp	DATA_ITEM_DONE
STRUC_VALUE_ITEM	label	near	; DATA_VALUE_HANDLER of a structure (see the comment at DATA_DEBUG_TYPE)
	mov	byte ptr ds:[DATA_VALUE_KIND], 0
	call	NEXT_TOKEN
	jne	@@21
	cmp	ax, word ptr ds:[SYM_LT]
	jne	@@16
	add	si, 2
	mov	word ptr ds:[INIT_TOKEN_POS], si
	mov	ax, word ptr ds:[INIT_STRUC_TYPE]
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr ds:[DUP_REPEAT_COUNT], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr ds:[DUP_REPEAT_COUNT+2], ax
	call	CLEAR_EMITTED
	call	STRUC_DATA_ITEM
	mov	si, MEMBER_INIT_ROUTINES
	call	far ptr HANDLE_ADDRESS
	call	FOR_EACH_MEMBER
	mov	word ptr ds:[DATA_ITEM_COUNT], ax
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx
	call	STRUC_FILL_GAP
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jne	@@19
	cmp	ax, word ptr ds:[SYM_GT]
	jne	@@18
	add	si, 2
	xor	al, al
	jmp	DATA_DUP_COUNT
@@18:	mov	cx, E_TOO_MANY_INITIAL_VALUES
	jmp	short @@20
@@19:	mov	cx, E_NEED_RIGHT_ANGLE_BRACKET
@@20:	call	ERROR_REPORT
	xor	al, al
	jmp	DATA_DUP_COUNT
@@21:	ret

; INIT_NEXT_FIELD, INIT_SKIP_COMMA, INIT_FIELD_DONE: RECORD_DEFAULT_VALUE's routine (in SI,
; from RECORD_INIT_VALUE and the record value handler) for one field of a record's
; "<...>" initializer at INIT_TOKEN_POS: AX:DX (the field's default) replaced by the value given
; (PARSE_OPERAND_RAW, OPERAND_VALUE), or kept for an empty field (","), "?", ">" or the end of the
; line; INIT_SKIP_COMMA steps past a following ","; INIT_FIELD_DONE stores the place back in
; INIT_TOKEN_POS.
INIT_NEXT_FIELD:	push	ax
	push	dx
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jne	INIT_FIELD_DONE
	cmp	ax, word ptr ds:[SYM_GT]
	je	INIT_FIELD_DONE
	cmp	ax, word ptr ds:[KW_COMMA]
	je	INIT_FIELD_POP
	cmp	ax, word ptr ds:[SYM_QUESTION]
	je	INIT_SKIP_TOKEN
	call	PARSE_OPERAND_RAW
	jne	INIT_FIELD_DONE
	call	OPERAND_VALUE
	mov	dx, cx
	pop	cx
	pop	cx
INIT_SKIP_COMMA:	push	ax
	push	dx
	call	NEXT_TOKEN
	jne	INIT_FIELD_DONE
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	INIT_FIELD_DONE
	add	si, 2
INIT_FIELD_DONE:	pop	dx
	pop	ax
	mov	word ptr ds:[INIT_TOKEN_POS], si
	ret

; INIT_SKIP_TOKEN, INIT_FIELD_POP: INIT_NEXT_FIELD's "?" (INIT_SKIP_TOKEN steps over it) or empty
; field (","): the field's default AX:DX it saved is popped back unchanged, then INIT_SKIP_COMMA.
INIT_SKIP_TOKEN:	add	si, 2
INIT_FIELD_POP:	pop	dx
	pop	ax
	jmp	INIT_SKIP_COMMA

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
	xor	al, al
	ret
@@2:	mov	cx, E_ONE_FIELD_PER_UNION
	call	ERROR_REPORT
	xor	al, al
	dec	al
	ret

; NEED_EXPRESSION: the value at INIT_TOKEN_POS parsed (PARSE_OPERAND_RAW) and INIT_TOKEN_POS moved
; past it; when there is none, "Need expression" (2) and an empty operand (NEW_OPERAND). AX and CX
; kept.
NEED_EXPRESSION:	push	ax
	push	cx
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	PARSE_OPERAND_RAW
	mov	word ptr ds:[INIT_TOKEN_POS], si
	je	@@1
	mov	cx, E_NEED_EXPRESSION
	call	ERROR_REPORT
	call	NEW_OPERAND
@@1:	pop	cx
	pop	ax
	ret

; STOP_MEMBER_WALK: a FOR_EACH_MEMBER routine that stops the walk (carry).
STOP_MEMBER_WALK:	stc
	ret

; INIT_NESTED_STRUCTURE: the MEMBER_INIT_ROUTINES table's entry for a nested data list (kind
; OBJK_DATA_LIST; see INIT_DUP_BLOCK below), at its offset BX:DX from the instance start (kept in
; DATA_ITEM_COUNT), taking the next item at INIT_TOKEN_POS: none ("," ">" or the end): its defaults
; when it holds data ( MEMBER_DATA_ROUTINES; then MEMBER_EMIT_ROUTINES after FILL_TO_ITEM_COUNT, or
; NESTED_SKIP_ROUTINES passing it over when that fails); "?": nothing; else a "<...>" (4Dh when the
; "<" is missing) whose items go through MEMBER_INIT_ROUTINES again (or are passed over with
; NESTED_SKIP_ROUTINES when FILL_TO_ITEM_COUNT fails), then its ">" (E_TOO_MANY_INITIAL_VALUES, or
; E_NEED_RIGHT_ANGLE_BRACKET at the end); a following "," skipped, carry clear.
INIT_NESTED_STRUCTURE:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]
	mov	word ptr ds:[DATA_ITEM_COUNT], bx
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jne	@@10
	cmp	ax, word ptr ds:[SYM_GT]
	je	@@10
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@10
	cmp	ax, word ptr ds:[SYM_QUESTION]
	je	@@9
	cmp	ax, word ptr ds:[SYM_LT]
	jne	@@2
	add	si, 2
	mov	word ptr ds:[INIT_TOKEN_POS], si
	jmp	short @@3
@@2:	mov	cx, E_NEED_ANGLE_BRACKETS
	call	ERROR_REPORT
@@3:	call	FILL_TO_ITEM_COUNT
	jne	@@4
	mov	si, MEMBER_INIT_ROUTINES
	call	FOR_EACH_MEMBER
	call	STRUC_FILL_GAP
	jmp	short @@5
@@4:	mov	si, NESTED_SKIP_ROUTINES
	call	FOR_EACH_MEMBER
@@5:	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jne	@@7
	cmp	ax, word ptr ds:[SYM_GT]
	jne	@@6
	add	si, 2
	jmp	short @@13
@@6:	mov	cx, E_TOO_MANY_INITIAL_VALUES
	jmp	short @@8
@@7:	mov	cx, E_NEED_RIGHT_ANGLE_BRACKET
@@8:	call	ERROR_REPORT
	jmp	short @@13
@@9:	add	si, 2
	jmp	short @@13
@@10:	push	es
	push	bp
	mov	si, MEMBER_DATA_ROUTINES
	call	FOR_EACH_MEMBER
	pop	bp
	pop	es
	jae	@@12
	call	FILL_TO_ITEM_COUNT
	jne	@@11
	mov	si, MEMBER_EMIT_ROUTINES
	call	FOR_EACH_MEMBER
	call	STRUC_FILL_GAP
	jmp	short @@12
@@11:	mov	si, NESTED_SKIP_ROUTINES
	call	FOR_EACH_MEMBER
@@12:	mov	si, word ptr ds:[INIT_TOKEN_POS]
@@13:	call	NEXT_TOKEN
	jne	@@14
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@14
	add	si, 2
@@14:	mov	word ptr ds:[INIT_TOKEN_POS], si
	clc
	ret
; INIT_DUP_BLOCK, INIT_NESTED_STRUCTURE, INIT_COPY_VALUE, INIT_RESERVED, INIT_ADDRESS:
; MEMBER_INIT_ROUTINES, walked by FOR_EACH_MEMBER over a structure's data entries against its
; "<...>" initializer (the structure value handler at STRUC_VALUE_ITEM; INIT_NESTED_STRUCTURE for a
; nested list), one handler per entry kind in FOR_EACH_MEMBER's order: a DUP block (kind OBJK_DUP;
; each data line of a structure is one, of count 1), data bytes (3), reserved room (7), a fixup (6),
; a nested data list (1). INIT_DUP_BLOCK takes the next item at INIT_TOKEN_POS for the block at its
; offset BX:DX from the instance start (that place kept in DATA_ITEM_COUNT): none ("," ">" or the
; end): the block's defaults when it holds data (MEMBER_DATA_ROUTINES; FILL_TO_ITEM_COUNT, then
; STRUC_DEFAULT_ROUTINES); "?": nothing emitted; a value: the block's entries given it through
; MEMBER_VALUE_ROUTINES (INIT_MEMBER_COUNT and INIT_VALUE_LEFT saved and cleared; "Illegal override
; in structure" (E_ILLEGAL_STRUCTURE_OVERRIDE) when value bytes are left over), or passed over
; (MEMBER_SKIP_ROUTINES) when the location counter is already past the block (E_ONE_FIELD_PER_UNION
; from FILL_TO_ITEM_COUNT); then a "," skipped and carry clear, except when FILL_TO_ITEM_COUNT fails
; in the defaults case: a plain return there, the "," not skipped. INIT_COPY_VALUE, INIT_RESERVED
; and INIT_ADDRESS emit their entry's default: the bytes copied, room reserved, the address noted as
; a fixup.
INIT_DUP_BLOCK:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]
	mov	word ptr ds:[DATA_ITEM_COUNT], bx
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jne	@@18
	cmp	ax, word ptr ds:[SYM_GT]
	je	@@18
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@18
	cmp	ax, word ptr ds:[SYM_QUESTION]
	je	@@17
	call	FILL_TO_ITEM_COUNT
	jne	@@16
	push	word ptr ds:[INIT_MEMBER_COUNT]
	push	word ptr ds:[INIT_VALUE_LEFT]
	mov	word ptr ds:[INIT_MEMBER_COUNT], 0
	mov	word ptr ds:[INIT_VALUE_LEFT], 0
	mov	si, MEMBER_VALUE_ROUTINES
	call	FOR_EACH_MEMBER
	cmp	word ptr ds:[INIT_VALUE_LEFT], 0
	je	@@15
	mov	cx, E_ILLEGAL_STRUCTURE_OVERRIDE
	call	ERROR_REPORT
@@15:	pop	word ptr ds:[INIT_VALUE_LEFT]
	pop	word ptr ds:[INIT_MEMBER_COUNT]
	jmp	short @@19
@@16:	mov	si, MEMBER_SKIP_ROUTINES
	call	FOR_EACH_MEMBER
	jmp	short @@19
@@17:	add	si, 2
	jmp	short @@20
@@18:	push	es
	push	bp
	mov	si, MEMBER_DATA_ROUTINES
	call	FOR_EACH_MEMBER
	pop	bp
	pop	es
	jae	@@19
	call	FILL_TO_ITEM_COUNT
	jne	@@22
	mov	si, STRUC_DEFAULT_ROUTINES
	call	FOR_EACH_MEMBER
@@19:	mov	si, word ptr ds:[INIT_TOKEN_POS]
@@20:	call	NEXT_TOKEN
	jne	@@21
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@21
	add	si, 2
@@21:	mov	word ptr ds:[INIT_TOKEN_POS], si
	clc
@@22:	ret

; MEMBER_SIZE_DUP, MEMBER_SIZE_DATA, MEMBER_SIZE_SKIP: MEMBER_SIZE_ROUTINES (entry kinds as at
; MEMBER_INIT_ROUTINES): an entry's size added to INIT_MEMBER_SIZE: a nested DUP block's entries'
; size times its count AX:CX (MUL_32_RESULT), data bytes or reserved room CX (the carry is added to
; the low word again at MEMBER_SIZE_DATA (*1), not to the high word), a fixup nothing
; (MEMBER_SIZE_SKIP); a nested data list stops the walk (STOP_MEMBER_WALK).
MEMBER_SIZE_DUP:	push	word ptr ds:[INIT_MEMBER_SIZE]
	push	word ptr ds:[INIT_MEMBER_SIZE+2]
	push	ax
	push	cx
	xor	ax, ax
	mov	word ptr ds:[INIT_MEMBER_SIZE], ax
	mov	word ptr ds:[INIT_MEMBER_SIZE+2], ax
	mov	si, MEMBER_SIZE_ROUTINES
	call	FOR_EACH_MEMBER
	pop	di
	pop	si
	mov	bx, word ptr ds:[INIT_MEMBER_SIZE]
	mov	cx, word ptr ds:[INIT_MEMBER_SIZE+2]
	call	MUL_32_RESULT
	pop	dx
	pop	ax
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
; structure" (E_ILLEGAL_STRUCTURE_OVERRIDE) and its defaults. INIT_ADDRESS_VALUE: a fixup noted only
; once the value is placed (INIT_MEMBER_COUNT not zero). A nested data list stops the walk.
INIT_DUP_VALUE:	cmp	word ptr ds:[INIT_VALUE_LEFT], 0
	jne	@@24
	cmp	word ptr ds:[INIT_MEMBER_COUNT], 0
	jne	@@25
	push	ax
	push	cx
	push	es
	push	bp
	xor	ax, ax
	mov	word ptr ds:[INIT_MEMBER_SIZE], ax
	mov	word ptr ds:[INIT_MEMBER_SIZE+2], ax
	mov	si, MEMBER_SIZE_ROUTINES
	call	FOR_EACH_MEMBER
	call	NEED_EXPRESSION
	cmp	word ptr ds:[INIT_MEMBER_SIZE+2], 0
	jne	@@23
	cmp	word ptr ds:[INIT_MEMBER_SIZE], 1
	jne	@@23
	call	DATA_ITEM_DB
	pop	bp
	pop	es
	mov	dx, ax
	pop	cx
	pop	ax
	sub	ax, dx
	sbb	cx, 0
	jb	@@24
	jne	@@25
	and	ax, ax
	jne	@@25
	inc	word ptr ds:[INIT_MEMBER_COUNT]
	ret
@@23:	pop	bp
	pop	es
	pop	cx
	pop	ax
@@24:	mov	word ptr ds:[INIT_VALUE_LEFT], 0
	push	cx
	mov	cx, E_ILLEGAL_STRUCTURE_OVERRIDE
	call	ERROR_REPORT
	pop	cx
@@25:	inc	word ptr ds:[INIT_MEMBER_COUNT]
	jmp	short EMIT_DUP_DEFAULTS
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
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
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
	push	bp
	call	NOTE_DUP_START
	pop	bp
	pop	es
	mov	si, STRUC_DEFAULT_ROUTINES
	call	FOR_EACH_MEMBER
	call	NOTE_DUP_END
	clc
	ret

; INIT_RESERVED: a reserved-room entry ("?"): CX bytes reserved (RESERVE_BYTES); carry clear to go
; on.
INIT_RESERVED:	mov	ax, cx
	call	RESERVE_BYTES
	clc
	ret

; INIT_ADDRESS: a fixup entry: its offset BX:DX plus the instance start (DUP_REPEAT_COUNT) noted as
; a fixup (NOTE_ADDRESS_FIXUP); carry clear to go on.
INIT_ADDRESS:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]
	call	NOTE_ADDRESS_FIXUP
	clc
	ret
EMIT_NESTED_STRUCTURE:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]
	mov	word ptr ds:[DATA_ITEM_COUNT], bx
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx
	push	es
	push	bp
	mov	si, MEMBER_DATA_ROUTINES
	call	FOR_EACH_MEMBER
	pop	bp
	pop	es
	jae	EMIT_DATA_MEMBER_RET
	call	FILL_TO_ITEM_COUNT
	jne	EMIT_DATA_MEMBER_RET
	mov	si, STRUC_DEFAULT_ROUTINES
	call	FOR_EACH_MEMBER
	call	STRUC_FILL_GAP
	clc
	ret
EMIT_DATA_MEMBER	label	near
	add	bx, word ptr ds:[DUP_REPEAT_COUNT]
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]
	mov	word ptr ds:[DATA_ITEM_COUNT], bx
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx
	push	es
	push	bp
	mov	si, MEMBER_DATA_ROUTINES
	call	FOR_EACH_MEMBER
	pop	bp
	pop	es
	jae	EMIT_DATA_MEMBER_RET
	call	FILL_TO_ITEM_COUNT
	jne	EMIT_DATA_MEMBER_RET
	mov	si, STRUC_DEFAULT_ROUTINES
	call	FOR_EACH_MEMBER
	clc
; EMIT_DATA_MEMBER_RET: return: the end of EMIT_DATA_MEMBER, also taken by EMIT_DATA_MEMBER and
; EMIT_NESTED_STRUCTURE when the entry holds no data or FILL_TO_ITEM_COUNT fails.
EMIT_DATA_MEMBER_RET	label	near
@@1:	ret

; SKIP_INIT_VALUE, SKIP_DATA_MEMBER, SKIP_NESTED_STRUCTURE: MEMBER_SKIP_ROUTINES and
; NESTED_SKIP_ROUTINES: a member's value in the initializer passed over (a nested "<...>" too; "Need
; angle brackets for structure fill").
SKIP_INIT_VALUE:	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	PARSE_OPERAND_RAW
	jne	@@1
	mov	word ptr ds:[INIT_TOKEN_POS], si
@@1:	ret
SKIP_NESTED_STRUCTURE:	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jne	@@8
	cmp	ax, word ptr ds:[SYM_GT]
	je	@@8
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@8
	cmp	ax, word ptr ds:[SYM_QUESTION]
	je	@@7
	cmp	ax, word ptr ds:[SYM_LT]
	jne	@@2
	add	si, 2
	jmp	short @@3
@@2:	mov	cx, E_NEED_ANGLE_BRACKETS
	call	ERROR_REPORT
@@3:	mov	si, MEMBER_SKIP_ROUTINES
	call	FOR_EACH_MEMBER
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jne	@@5
	cmp	ax, word ptr ds:[SYM_GT]
	jne	@@4
	add	si, 2
	jmp	short @@8
@@4:	mov	cx, E_TOO_MANY_INITIAL_VALUES
	jmp	short @@6
@@5:	mov	cx, E_NEED_RIGHT_ANGLE_BRACKET
@@6:	call	ERROR_REPORT
	jmp	short @@8
@@7:	add	si, 2
@@8:	call	NEXT_TOKEN
	jne	@@9
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@9
	add	si, 2
@@9:	mov	word ptr ds:[INIT_TOKEN_POS], si

; CONTINUE_MEMBER_WALK: a FOR_EACH_MEMBER routine that goes on to the next member (no carry).
CONTINUE_MEMBER_WALK:	clc
	ret
SKIP_DATA_MEMBER:	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jne	@@4
	cmp	ax, word ptr ds:[SYM_GT]
	je	@@4
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@4
	cmp	ax, word ptr ds:[SYM_QUESTION]
	je	@@1
	mov	si, MEMBER_SKIP_ROUTINES
	call	FOR_EACH_MEMBER
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	jmp	short @@2
@@1:	add	si, 2
@@2:	call	NEXT_TOKEN
	jne	@@3
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@3
	add	si, 2
@@3:	mov	word ptr ds:[INIT_TOKEN_POS], si
	clc
@@4:	ret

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
