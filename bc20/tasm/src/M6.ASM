; M6.ASM: the assembler proper, first part (M6B.ASM is the second: one file of both is more than DOS
; TASM has memory for). Here are places in the program and the listing of emitted bytes, numbers and
; real numbers, the arithmetic of expressions (the EXPR_ and OPERAND_ routines), the values of names
; (the TERM_ routines), ASSUME, the entry and exit code of procedures (PROLOG_, EPILOG_), and the
; encoding of the instructions (the ENC_..._BODY and EMIT_ routines).
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286
	locals
	include	DGROUP.INC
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
	public	CHECK_OPEN_BLOCKS, NOTE_STRUC_DEBUG_NAME, XREF_NOTE_USE, NOTE_DEPENDENCY, MUL_CHECKED
	public	MUL_32_RESULT, RESET_OPERANDS, CS_ASSUMED_SEGMENT, WRITE_OPERAND_TEXT, NEW_OPERAND
	public	SAME_VALUE, STORE_VALUE_INDIRECT, VALUE_SYMBOL, CLEAR_VALUE_SYMBOL, STORE_VALUE, LOAD_VALUE
	public	REGISTER_INDEX, PUBLIC_SYMBOL_ITEM, PUBLICDLL_SYMBOL_ITEM, REFERENCED_SYMBOL_ITEM
	public	OPERAND_VALUE, DATA_ITEM_DB, DATA_ITEM_DD, DATA_ITEM_DF, DATA_ITEM_DQ, DATA_ITEM_DT
	public	DATA_ITEM_DW, EPILOG_NORMAL, EPILOG_ODDFAR, EPILOG_ODDNEAR, EPILOG_WINDOWS, INIT_COPY_VALUE
	public	PROLOG_NORMAL, PROLOG_ODDFAR, PROLOG_ODDNEAR, PROLOG_WINDOWS, QDEBUG_B, QDEBUG_E, RESERVE_1
	public	RESERVE_10, RESERVE_2, RESERVE_4, RESERVE_6, RESERVE_8, TERM_DIGIT_NAME, TERM_EQUALS_VALUE
	public	TERM_EQU_VALUE, TERM_EXTERNAL, TERM_NEAR_LABEL, TERM_RECORD, TERM_RECORD_FIELD
	public	TERM_REGISTER_KIND, TERM_SEGMENT_NAME, TERM_SEGMENT_OR_GROUP, TERM_STRUCTURE
	public	TERM_STRUC_MEMBER, TERM_UNDEFINED, TYPE_BYTE, TYPE_CODEPTR, TYPE_DATAPTR, TYPE_DWORD
	public	TYPE_FAR, TYPE_NEAR, TYPE_PROC, TYPE_PWORD, TYPE_QWORD, TYPE_SHORT, TYPE_TBYTE, TYPE_UNKNOWN
	public	TYPE_WORD, WRITE_NAME_PLUS_OFFSET, WRITE_OFFSET_OPERAND, WRITE_SEGMENT_OPERAND
	public	APPEND_STRING, ASSUME_ITEM_VALUE, ASSUME_NOTHING_ALL, ASSUME_NOTHING_FS_GS
	public	CHECK_UNDEFINED_OPERAND, CLEAR_EMITTED, CLOSE_PROCEDURE, CLOSE_SEGMENT, CONVERT_TO_MEMORY
	public	COPY_STRING_NO_END, COPY_SYMBOL_NAME, DEFAULT_SEG_DS, DEFAULT_SEG_ES, EMIT_CH_CL
	public	EMIT_EPILOG, EMIT_FWAIT, EMIT_OPCODE, EMIT_OPCODES_CL_CH, EMIT_OPCODE_CL, EMIT_PROLOG
	public	EMIT_STARTUP, EMIT_STARTUP_END, ENC_386_NO_OPERANDS_BODY, ENC_ARITHMETIC_BODY
	public	ENC_ASCII_ADJUST_BODY, ENC_BIT_SCAN_BODY, ENC_BIT_TEST_BODY, ENC_BOUND, ENC_BSWAP, ENC_CALL
	public	ENC_DESCRIPTOR_TABLE_BODY, ENC_DOUBLE_SHIFT_EMIT, ENC_ENTER, ENC_ENTERD, ENC_ENTERW, ENC_ESC
	public	ENC_EXCHANGE_ADD_BODY, ENC_FNSTSW, ENC_FPU_POP_BODY, ENC_FSTSW, ENC_INC_DEC_BODY, ENC_INS
	public	ENC_INT, ENC_INVLPG, ENC_IN_OUT, ENC_JCC_BODY, ENC_JMP, ENC_LEA, ENC_LOAD_ACCESS_BODY
	public	ENC_LOAD_FAR_386_BODY, ENC_LOAD_FAR_BODY, ENC_LOOP_16_BODY, ENC_LOOP_32_BODY, ENC_LOOP_BODY
	public	ENC_MOV, ENC_MOVE_EXTEND_BODY, ENC_MOVS, ENC_NO_OPERANDS_W_BODY, ENC_ONE_OPERAND_BODY
	public	ENC_POP, ENC_PREFIX_BODY, ENC_PUSH, ENC_SEGMENT_PREFIX_BODY, ENC_SETCC_BODY
	public	ENC_SHIFT_ROTATE_BODY, ENC_STRING_LOAD_BODY, ENC_SYSTEM_SEGMENT_EMIT, ENC_TEST, ENC_XCHG
	public	ENC_XLAT_OPERAND, END_DATA_STRUCTURE, END_LOCAL_SCOPE, END_START_ADDRESS, EQUALS_VALUE
	public	EVAL_DOT_TYPE, EVAL_LENGTH, EVAL_MASK, EVAL_OFFSET, EVAL_SEG, EVAL_SIZE, EVAL_SYMTYPE
	public	EVAL_TYPE, EVAL_WIDTH, EXPR_ADD, EXPR_AND, EXPR_DIV, EXPR_EQ, EXPR_GE, EXPR_GT, EXPR_LE
	public	EXPR_LT, EXPR_MOD, EXPR_MUL, EXPR_NE, EXPR_NOT, EXPR_OR, EXPR_SHL, EXPR_SHR, EXPR_SUB
	public	EXPR_XOR, FINISH_STRUCTURE, FPU_INTEGER_LOAD_STORE, FPU_INTEGER_OPERAND, FPU_LOAD_STORE_REAL
	public	FPU_MEMORY_NOWAIT, FPU_MEMORY_OPERAND, FPU_NO_OPERANDS_BODY, FPU_ONE_OPERAND
	public	FPU_REAL_OPERAND, FPU_TBYTE_OPERAND, FPU_TWO_OPERANDS, FPU_WORD_NOWAIT, FPU_WORD_OPERAND
	public	FRAME_ITEM_OPERAND, FREE_KEPT_OPERANDS, FREE_PENDING_LISTS, HIGH_BODY, HIGH_OPERAND
	public	HOOK_DIVIDE, INS_ARPL_BODY, INS_IMUL_2_OPERANDS, INS_IMUL_3_OPERANDS, LIST_EQUATE_TEXT
	public	LOW_BODY, LOW_OPERAND, MAKE_PUBLIC, MAKE_PUBLICDLL, NEGATE_OPERAND, NEW_DATA_HERE
	public	NEW_MEMORY_OPERAND, NEW_OPERAND_AX_DX, NOTE_ADDRESS_FIXUP, NOTE_ARRAY_TYPE, NOTE_DATA_DEBUG
	public	NOTE_DOSSEG, NOTE_DUP_END, NOTE_DUP_START, NOTE_EMULATOR_FIXUP, NOTE_FIXUP_KIND
	public	NOTE_FRAME_ITEM_DEFINED, NOTE_INCLUDELIB, NOTE_LABEL_DEFINED, NOTE_MLABEL_DEFINED
	public	NOTE_MODULE, NOTE_QDEBUG_LINE, NOTE_QDEBUG_SYMBOL, NO_START_ADDRESS, NUMBER_EQUALS_VALUE
	public	NUMBER_VALUE, NUMBER_VALUE_BUFFER, NUMERIC_EQU_VALUE, OFFSET_OPERAND, OPEN_PROCEDURE
	public	OPERANDS_INIT, OPERAND_COUNT, OPERAND_DOT_MEMBER, OPERAND_LARGE, OPERAND_MAKE_TYPE
	public	OPERAND_MARK_BRACKETED, OPERAND_MEMBER_ACCESS, OPERAND_PTR_MASM, OPERAND_PTR_MEMORY
	public	OPERAND_RESOLVE, OPERAND_SIZED_TYPE, OPERAND_SMALL, OPERAND_STRUC_TYPE, OPERAND_TYPE_HIGH
	public	OPERAND_TYPE_LOW, OPERAND_UNDEFINED_TYPE, ORG_ADDRESS, PASS_LIST_INIT, PASS_NOTE_LINE
	public	PASS_REPLAY_LINES, PASS_REPLAY_LIST, PASS_RUN, PUSH_ARGUMENT_SIZE, PUSH_STRUCTURE
	public	PUT_HEX_WORD, QDEBUG_DATA_ENTRY, QDEBUG_DATA_FIXUP, RECLAIM_PASS_BLOCK, REGISTERS_INIT
	public	RESERVE_BYTES, RESOLVE_REGISTER_OPERAND, RESOLVE_TYPE_ONLY, RET_OPERAND, SEG_OPERAND
	public	SET_LOCAL_SCOPE_PROC, SET_LOCATION, SWITCH_SEGMENT, TERM_DOLLAR, TERM_LOCATION, TERM_SYMBOL
	public	THIS_TYPE, TRIAL_FAIL_OR_COLON, TYPE_OPERAND, UNHOOK_DIVIDE, XREF_DEF_IF_LISTING
; routines of the other modules
	extrn	TYPE_SIZE:near, SYMBOL_LENGTH:near, SYMBOL_SIZE:near, SYMBOL_MASK:near, SYMBOL_WIDTH:near
	extrn	MARK_PUBLICDLL:near, MARK_PUBLIC:near, ADD_OBJ_PUBLIC:near, ADD_OBJ_PUBLICDLL:near
	extrn	ADD_OBJ_PUBLIC_REF:near, FIND_OR_ADD_SYMBOL:near, LOAD_KEYWORDS:near, FIND_KEYWORDS:near
	extrn	SET_SYMBOL_NUMBER:near, SYMBOL_NAME:near, SYMBOL_KIND:near, DEBUG_PROC_TYPE:near
	extrn	DEBUG_TYPE_FAR:near, NOTE_UNDEFINED_VALUE:near, IS_FAR_PROC:near, MARK_SEGMENT_USED:near
	extrn	IS_EXTERNAL_SYMBOL:near, SEGMENT_USE32_FLAG:near, IS_ADDRESS_SYMBOL:near
	extrn	IS_SCOPED_SYMBOL:near, IS_REGISTER_SYMBOL:near, GLOBAL_TYPE:near, STRUC_MEMBER_FIELDS:near
	extrn	RECORD_FIELD_SHIFT:near, RECORD_TYPE_INFO:near, STRUC_DATA_ITEM:near, FIND_STRUC_MEMBER:near
	extrn	LABEL_DEFINED_HERE:near, LABEL_LOCATION:near, SYMBOL_SEGMENT:near, SEGMENT_FRAME_SYMBOL:near
	extrn	OUTERMOST_SEGMENT:near, SEGMENT_FRAME:near, SEGMENT_AND_GROUP:near
	extrn	SEGMENT_SAVE_LOCATION:near, SEGMENT_LOCATION:near, LOAD_EQUATE_VALUE:near
	extrn	CHECK_REGISTER_NAME:near, DEFINE_SEGREG_ASSUME:near, SYMBOL_CURRENT_VALUE:near
	extrn	CHECK_NUMERIC_EQUATE_NAME:near, DEFINE_EQUALS_VALUE:near, SYMBOL_OBJ_ITEM:near
	extrn	MAKE_NUMBERED_NAME:near, READ_SOURCE_LINE:near, SAVE_LINE_TEXT:near, RESTORE_LINE_TEXT:near
	extrn	ERROR_REPORT:near, STRUCTURE_TYPE:near, PASS_STATE_INIT:near, DEFINE_NUMERIC_EQUATE:near
	extrn	CHECK_EQUATE_NAME:near
	extrn	FREE_BLOCK:far, ALLOC_BLOCK:far, ALLOC_HANDLE:far, FREE_HANDLE:far, ADDRESS_HANDLE:far
	extrn	LIST_LOCATION:far, UNLIST_LINE_ALWAYS:far, LIST_HEX_WITH_SUFFIX:far, LIST_RESERVED_BYTES:far
	extrn	LIST_SEGMENT_PREFIX:far, LIST_SIZE_PREFIX:far, LIST_REP_PREFIX:far, PUT_CODE_CHAR:far
	extrn	LIST_CODE_TEXT:far, LIST_NUMBER:far, LIST_DUP_COUNT:far, LIST_CLOSE_PAREN:far
	extrn	FAR_XREF_NOTE_DEF:far, FAR_XREF_NOTE_USE:far, PUSH_SOURCE:far, QUEUE_TEXT_LINE:far
	extrn	START_QUEUED_TEXT:far, SOURCE_FILE_LINE:far, FAR_SET_SOURCE:far
	extrn	COMPARE_SOURCE_POSITIONS:far, NEW_OBJ_STRUC_MEMBER:far, NEW_OBJ_STRUC_TYPE:far
	extrn	NEW_OBJ_UNION_TYPE:far, STREAM_NOTE_LINE:far, DEBUG_ENTRY_COMMENT:far
	extrn	DEBUG_ENTRY_STATIC_SYMBOL:far, DEBUG_ENTRY_STACK_SYMBOL:far, DEBUG_ENTRY_TYPE_NAME:far
	extrn	DEBUG_ENTRY_BEGIN_SCOPE:far, DEBUG_ENTRY_END_SCOPE:far, DEBUG_ENTRY_COMMENT_END:far
	extrn	STREAM_NOTE_QDEBUG_LINE:far, NEW_OBJ_DOSSEG:far, NEW_OBJ_INCLUDELIB:far
	extrn	NEW_OBJ_DEPENDENCY:far, NEW_OBJ_MODULE:far, NEW_OBJ_STATIC_SYMBOL:far
	extrn	NEW_OBJ_STACK_SYMBOL:far, NEW_OBJ_TYPE_NAME:far, NEW_OBJ_MODEND:far, SEGMENT_MOVE_TO:far
	extrn	SEGMENT_ORG_ENTRY:far, NEW_DUP_ENTRY:far, NEW_DATA_ENTRY:far, NEW_OBJ_ARRAY_TYPE:far
	extrn	RESERVE_ENTRY:far, STORE_DATA_BYTES:far, TRIM_PENDING_DATA:far, NOTE_DATA_FIXUP:far
	extrn	DATA_START:byte
; routines of the second part
	extrn	CHECK_RANGE_32:near, CHECK_SIGNED_16:near, CHECK_UNSIGNED_16:near, CHECK_VALUE_SIGN:near
	extrn	EMIT_PENDING_PROLOG:near, EMULATOR_FIXUP:near, ERROR_CLEAR_REGISTERS:near
	extrn	ERROR_REPORT_CLEAR:near, NOTE_FIXUP:near, OPERAND_FRAME:near, RECORD_INIT_VALUE:near
	extrn	RESOLVE_OPERAND:near, SEGREG_REACHES_OPERAND:near, SELECT_DISPATCHER:near
	extrn	SIZE_FROM_TYPE:near, VALUE_ERROR:near
; the variables and tables of M7.ASM this module uses
	extrn	ADDR_REG_CODES:abs, ADDR_RM_CODES:abs, ANON_LABEL_COUNTER:abs, COND_DEPTH:abs
	extrn	CURRENT_DATA_LIST:abs, CURRENT_PROC:abs, CURRENT_SEGMENT:abs, CURRENT_STRUCTURE:abs
	extrn	DEFAULT_SEGMENT_REG:abs, DEST_WRITTEN_FLAG:abs, DIVIDE_OVERFLOW_FLAG:abs, DOT_TYPE_NAME:abs
	extrn	DUP_STACK:abs, EMITTED_BYTES:abs, EMITTED_COUNT:abs, EMU_FIDRQQ:abs, EMU_FIWRQQ:abs
	extrn	END_NAME:abs, EPILOG_HANDLERS:abs, EPILOG_LOCALS_LINES:abs, EPILOG_RET_VALUE:abs
	extrn	EPILOG_WINDOWS_LINES:abs, ERRORS_HELD_OFF:abs, FIRST_REGISTER_SYMBOL:abs
	extrn	FIRST_TYPE_SYMBOL:abs, FIXUP_LOCATION_TYPES:abs, FLOAT_POWERS:abs, FPU_SEG_FIXUPS_1:abs
	extrn	FPU_SEG_FIXUPS_2:abs, GENERATED_LINE:abs, KEPT_OPERAND_LEFT:abs, KEPT_OPERAND_NEXT:abs
	extrn	KW_CODEPTR:abs, KW_DATAPTR:abs, KW_DOT:abs, KW_OFFSET:abs, KW_PROC:abs, LEFT_OPERAND:abs
	extrn	LINES_ODD_EPILOG:abs, LINE_BUFFER:abs, LINE_SOURCE:abs, LINE_START_ANON_LABEL:abs
	extrn	LINE_START_LOCATION:abs, LINE_STATUS_FLAGS:abs, LISTING_FLAGS:abs, LIST_FIXUP_MARK:abs
	extrn	LOCAL_SCOPE_PROC:abs, LOCATION_CHANGED:abs, LOCATION_COUNTER:abs, LOCATION_LISTED:abs
	extrn	MIDDLE_OPERAND:abs, MODEL_AND_LANGUAGE:abs, MODEL_PROLOG_TYPE:abs, MODE_FLAGS:abs
	extrn	MOV_SPECIAL_OPCODES:abs, NUMBER_BUFFER:abs, NUMBER_COPY:abs, NUMBER_NEGATIVE:abs
	extrn	OLD_DIVIDE_VECTOR:abs, OPERAND_BLOCK_LIST:abs, OPERAND_POOL_LEFT:abs, OPERAND_POOL_NEXT:abs
	extrn	OPERAND_TEXT_HANDLERS:abs, OPTION_FLAGS:abs, PASSES_LEFT:abs, PASS_BLOCK_NEXT:abs
	extrn	PASS_BLOCK_PARAS_LEFT:abs, PASS_EXPECTED_LOCATION:abs, PASS_FLAGS:abs
	extrn	PASS_LAST_STATE_ENTRY:abs, PASS_LINE_ROUTINE:abs, PASS_LIST_HEAD:abs, PASS_STATE_LINE:abs
	extrn	PASS_STOP_ROUTINE:abs, PASS_TAIL_LINK:abs, PREFIX_EMITTED:abs, PROCBEGIN_NAME:abs
	extrn	PROCEND_NAME:abs, PROC_ARG_SIZE:abs, PROC_LANGUAGE_FLAGS:abs, PROC_LOCAL_SIZE:abs
	extrn	PROC_STACK:abs, PROLOG_ENTERW_VALUE:abs, PROLOG_FRAME_LINES:abs, PROLOG_HANDLERS:abs
	extrn	PROLOG_INC_BP_LINES:abs, PROLOG_SUB_SP_VALUE:abs, PROLOG_WINDOWS_LINES:abs
	extrn	RADIX_AND_STACK_FLAGS:abs, REAL_POS_POWERS:abs, REGISTER_NAMES:abs, REGISTER_SYMBOLS:abs
	extrn	REG_AX:abs, REG_BP:abs, REG_CL:abs, REG_CS:abs, REG_DS:abs, REG_DX:abs, REG_EAX:abs
	extrn	REG_ES:abs, REG_SS:abs, RIGHT_OPERAND:abs, SCOPE_START_LINE:abs, SCOPE_START_SOURCE:abs
	extrn	SEGMENT_PREFIXES:abs, SEGMENT_STACK:abs, SEGMENT_SYMBOLS:abs, SEGREG_AND_FPU_NAMES:abs
	extrn	SIMPLIFIED_SEG_DEPTH:abs, SOURCE_LINE_NUMBER:abs, STARTUP_DS_LINES:abs
	extrn	STARTUP_LABEL_LINES:abs, STARTUP_NAME:abs, STARTUP_SS_286_LINES:abs, STARTUP_SS_LINES:abs
	extrn	STARTUP_TINY_LINES:abs, START_LIST_FLAGS:abs, START_PROCESSOR_FLAGS:abs
	extrn	START_WARNING_FLAGS:abs, STRING_VALUE:abs, STRUCTURE_STACK:abs, STRUC_IS_UNION:abs
	extrn	STRUC_MAX_MEMBER_SIZE:abs, SYMBOLS_CLEARED:abs, SYM_AT_AT:abs, SYM_AT_B:abs, SYM_AT_F:abs
	extrn	TERM_KIND_HANDLERS:abs, TITLE_LENGTH:abs, TRIAL_PARSE_ACTIVE:abs, TRIAL_PARSE_SP:abs
	extrn	TXT_END_STARTUP:abs, TXT_ENTERW:abs, TXT_LEAVEW:abs, TXT_MOV_SP_BP:abs, TXT_POP:abs
	extrn	TXT_POP_BP:abs, TXT_PUSH:abs, TXT_RET:abs, TXT_SUB_SP:abs, TYPE_NAMES:abs
	extrn	TYPE_NAME_VALUES:abs, UNION_START_LOCATION:abs, USES_COUNT:abs, USES_REGISTERS:abs
	extrn	WARNING_FLAGS:abs
CODE0	segment byte public 'CODE'
	assume	cs:CODE0
; FREE_PENDING_LISTS: the nesting stacks SEGMENT_STACK and DUP_STACK (blocks of 1 paragraph) and
; PROC_STACK (2 paragraphs) freed and emptied, at the start of a pass (PASS_START) and in
; ASSEMBLE.
FREE_PENDING_LISTS:	mov	ax, word ptr ds:[SEGMENT_STACK]
	mov	word ptr ds:[SEGMENT_STACK], 0
	call	@@2
	mov	ax, word ptr ds:[DUP_STACK]
	mov	word ptr ds:[DUP_STACK], 0
	call	@@2
	mov	ax, word ptr ds:[PROC_STACK]
	mov	word ptr ds:[PROC_STACK], 0
@@1:	and	ax, ax
	je	@@3
	mov	es, ax
	push	word ptr es:[PSAVE_NEXT]
	mov	dx, 2
	call	far ptr FREE_BLOCK
	pop	ax
	jmp	@@1
@@2:	and	ax, ax
	je	@@3
	mov	es, ax
	push	word ptr es:[0]
	mov	dx, 1
	call	far ptr FREE_BLOCK
	pop	ax
	jmp	@@2
@@3:	ret
; CHECK_OPEN_BLOCKS: at the end of the source, report and close what is still open: each open
; procedure (warning "Open procedure" when that warning is on, CLOSE_PROCEDURE), then the local
; debug scope ended (END_LOCAL_SCOPE), each open segment (warning "Open segment" when on,
; except for simplified segments, whose depth SIMPLIFIED_SEG_DEPTH is counted down;
; CLOSE_SEGMENT), an open conditional (warning "Open conditional" when on; nothing closed), and
; each open structure (error "Open structure definition", FINISH_STRUCTURE).
CHECK_OPEN_BLOCKS:	mov	di, word ptr ds:[CURRENT_PROC]
	and	di, di
	je	@@2
	test	word ptr ds:[WARNING_FLAGS], WARNF_OPP
	je	@@1
	mov	cx, E_OPEN_PROCEDURE+ERRF_WARNING+ERRF_SYMBOL
	call	ERROR_REPORT
@@1:	call	CLOSE_PROCEDURE
	jmp	CHECK_OPEN_BLOCKS
@@2:	call	END_LOCAL_SCOPE
@@3:	mov	di, word ptr ds:[CURRENT_SEGMENT]
	and	di, di
	je	@@6
	cmp	byte ptr ds:[SIMPLIFIED_SEG_DEPTH], 0
	jne	@@5
	test	word ptr ds:[WARNING_FLAGS], WARNF_OPS
	je	@@4
	mov	cx, E_OPEN_SEGMENT+ERRF_WARNING+ERRF_SYMBOL
	call	ERROR_REPORT
@@4:	call	CLOSE_SEGMENT
	jmp	@@3
@@5:	dec	byte ptr ds:[SIMPLIFIED_SEG_DEPTH]
	jmp	@@4
@@6:	cmp	byte ptr ds:[COND_DEPTH], 0
	je	@@7
	test	word ptr ds:[WARNING_FLAGS], WARNF_OPI
	je	@@7
	mov	cx, E_OPEN_CONDITIONAL+ERRF_WARNING
	call	ERROR_REPORT
@@7:	mov	di, word ptr ds:[CURRENT_STRUCTURE]
	and	di, di
	je	@@8
	mov	cx, E_OPEN_STRUCTURE_DEFINITION+ERRF_SYMBOL
	call	ERROR_REPORT
	call	FINISH_STRUCTURE
	jmp	@@7
@@8:	ret
; NOTE_DATA_DEBUG: with debug information (/zi, not in PASSF_LISTONLY and PASSF_REPLAY), a structure
; member's type item for Turbo Debugger (NEW_OBJ_STRUC_MEMBER, kind 17h), for a data definition
; inside a structure (DEFINE_DATA): its offset DX:AX, its type BX and, when CX is not 0, the name of
; the member symbol CX.
NOTE_DATA_DEBUG:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@2
@@1:	ret
@@2:	push	si
	mov	si, ax
	jcxz	@@3
	mov	es, cx
	call	SYMBOL_NAME
	call	far ptr ADDRESS_HANDLE
@@3:	mov	di, dx
	mov	bp, bx
	call	far ptr NEW_OBJ_STRUC_MEMBER
	pop	si
	ret
; NOTE_MLABEL_DEFINED: NOTE_LABEL_DEFINED for a label kept per source place (kind 0Fh, made by
; NEW_RECORD_FIELD in NAMED_COLON): in the listing pass its location and cross-reference; with
; debug information (not in PASSF_LISTONLY and PASSF_REPLAY) its symbol number BX and always a debug
; entry of kind 6 (NOTE_LABEL_DEBUG_ENTRY) at DX:AX in the segment CX, which, unlike
; NOTE_LABEL_DEFINED, it takes from its caller unchecked (NAMED_COLON leaves no segment in CX).
NOTE_MLABEL_DEFINED	label	near
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@5
@@4:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@7
	ret
@@5:	call	LIST_LOCATION_KEEP_ES
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@4
@@6:	ret
@@7:	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@6
	call	SET_SYMBOL_NUMBER
	push	si
	mov	si, ax
	push	dx
	jmp	short NOTE_LABEL_DEBUG_ENTRY
; NOTE_LABEL_DEFINED, NOTE_FRAME_ITEM_DEFINED: a label's (or a frame item's) definition: in the
; listing pass its listing location and cross-reference (a frame item: only the cross-reference),
; and with debug information its symbol number and local symbol record: a label's
; (NOTE_LABEL_DEBUG_ENTRY) only inside a segment (CURRENT_SEGMENT), a frame item's through
; DEBUG_ENTRY_STACK_SYMBOL or, for a global name, NEW_OBJ_STACK_SYMBOL.
NOTE_LABEL_DEFINED:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@2
@@1:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@4
	ret
@@2:	call	LIST_LOCATION_KEEP_ES
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@1
@@3:	ret
@@4:	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@3
	call	SET_SYMBOL_NUMBER
	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	jcxz	@@3
	push	si
	mov	si, ax
	push	dx
	mov	ax, es
	call	IS_SCOPED_SYMBOL
	je	@@5
; NOTE_LABEL_DEBUG_ENTRY: the end of NOTE_LABEL_DEFINED (and NOTE_MLABEL_DEFINED): a label's debug
; local symbol as a debug entry of kind 6 (DEBUG_ENTRY_STATIC_SYMBOL): the object items of the
; segment CX and its group (SEGMENT_AND_GROUP), the name (ADDRESS_HANDLE), the offset DX:AX (SI and
; the caller's pushed DX) and BX; @@5, for a global label (no local scope, IS_SCOPED_SYMBOL), an
; object item instead (NEW_OBJ_STATIC_SYMBOL).
NOTE_LABEL_DEBUG_ENTRY	label	near
	push	es
	mov	es, cx
	call	SEGMENT_AND_GROUP
	pop	es
	push	bx
	mov	bx, ax
	mov	dx, cx
	call	SYMBOL_NAME
	call	far ptr ADDRESS_HANDLE
	pop	bp
	pop	di
	call	far ptr DEBUG_ENTRY_STATIC_SYMBOL
	pop	si
	ret
@@5:	push	es
	mov	es, cx
	call	SEGMENT_AND_GROUP
	pop	es
	push	bx
	mov	bx, ax
	mov	dx, cx
	call	SYMBOL_NAME
	call	far ptr ADDRESS_HANDLE
	pop	bp
	pop	di
	call	far ptr NEW_OBJ_STATIC_SYMBOL
	pop	si
	ret
NOTE_FRAME_ITEM_DEFINED:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@2
@@1:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@4
	ret
@@2:	call	XREF_NOTE_DEF
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@1
@@3:	ret
@@4:	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@3
	call	SET_SYMBOL_NUMBER
	push	si
	mov	si, ax
	push	dx
	mov	ax, es
	call	IS_SCOPED_SYMBOL
	je	@@5
	call	SYMBOL_NAME
	call	far ptr ADDRESS_HANDLE
	pop	di
	mov	bp, bx
	call	far ptr DEBUG_ENTRY_STACK_SYMBOL
	pop	si
	ret
@@5:	call	SYMBOL_NAME
	call	far ptr ADDRESS_HANDLE
	pop	di
	mov	bp, bx
	call	far ptr NEW_OBJ_STACK_SYMBOL
	pop	si
	ret
; XREF_DEF_IF_LISTING: XREF_NOTE_DEF for the symbol ES, only in the listing pass (PASSF_LISTING).
XREF_DEF_IF_LISTING:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	XREF_NOTE_DEF
	ret
; LIST_LOCATION_KEEP_ES: LIST_LINE_LOCATION with ES kept, then XREF_NOTE_DEF.
LIST_LOCATION_KEEP_ES:	push	es
	call	LIST_LINE_LOCATION
	pop	es
XREF_NOTE_DEF:	push	si
	push	es
	push	ax
	push	bx
	mov	ax, es
	call	far ptr FAR_XREF_NOTE_DEF
	pop	bx
	pop	ax
	pop	es
	pop	si
	ret
; NOTE_STRUC_DEBUG_NAME: a structure's or record's name for the debug information: a debug entry
; of kind 8 (DEBUG_ENTRY_TYPE_NAME) when it has a local scope (IS_SCOPED_SYMBOL), else a local
; symbols object item (NEW_OBJ_TYPE_NAME).
NOTE_STRUC_DEBUG_NAME:	mov	ax, es
	call	IS_SCOPED_SYMBOL
	je	@@1
	call	SYMBOL_NAME
	call	far ptr ADDRESS_HANDLE
	mov	bp, bx
	call	far ptr DEBUG_ENTRY_TYPE_NAME
	ret
@@1:	call	SYMBOL_NAME
	call	far ptr ADDRESS_HANDLE
	mov	bp, bx
	call	far ptr NEW_OBJ_TYPE_NAME
	ret
; XREF_NOTE_USE, XREF_NOTE_DEF, XREF_DEF_IF_LISTING: in the listing pass, note a use (or the
; definition) of the symbol ES for the cross-reference.
XREF_NOTE_USE:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	push	si
	push	es
	push	bx
	push	dx
	call	far ptr FAR_XREF_NOTE_USE
	pop	dx
	pop	bx
	pop	es
	pop	si
	ret
; NOTE_ARRAY_TYPE: with debug information, an array type (DUP: the count times the element size).
NOTE_ARRAY_TYPE:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@1
	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@2
@@1:	ret
@@2:	push	si
	mov	si, ax
	mov	di, dx
	xchg	bx, bp
	call	MUL_32_RESULT
	mov	ax, bx
	mov	dx, cx
	mov	bx, bp
	call	far ptr NEW_OBJ_ARRAY_TYPE
	pop	si
	ret
; LIST_EQUATE_IF: LIST_EQUATE when listing.
LIST_EQUATE_IF:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	LIST_EQUATE
	ret
; LIST_EQUATE, LIST_EQUATE_TEXT: "= " and an equate's value in the listing's code field: the operand
; ES (WRITE_OPERAND_TEXT), or for LIST_EQUATE_TEXT, only in the listing pass, the text BX of CX
; letters (LIST_CODE_TEXT).
LIST_EQUATE:	push	si
	push	es
	mov	al, '='
	call	far ptr PUT_CODE_CHAR
	mov	al, ' '
	call	far ptr PUT_CODE_CHAR
	pop	es
	call	WRITE_OPERAND_TEXT
	pop	si
	ret
LIST_EQUATE_TEXT:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	push	si
	push	es
	push	bx
	push	cx
	mov	al, '='
	call	far ptr PUT_CODE_CHAR
	mov	al, ' '
	call	far ptr PUT_CODE_CHAR
	pop	cx
	pop	di
	push	di
	push	cx
	push	ss
	pop	es
	call	far ptr LIST_CODE_TEXT
	pop	cx
	pop	bx
	pop	es
	pop	si
	ret
; DOLLAR_LOCATION: DX:AX = the location for $: the location counter, or inside DUP blocks (whose
; location counter counts from 0) the location where the outermost open DUP block started (the
; last block of the DUP_STACK chain, +4).
DOLLAR_LOCATION:	mov	cx, word ptr ds:[DUP_STACK]
	jcxz	@@2
@@1:	mov	es, cx
	mov	cx, word ptr es:[DSAVE_NEXT]
	and	cx, cx
	jne	@@1
	mov	ax, word ptr es:[DSAVE_LOC]
	mov	dx, word ptr es:[DSAVE_LOC+2]
	ret
@@2:	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	ret
; CLEAR_EMITTED: start the line with no code bytes (EMITTED_COUNT, LIST_FIXUP_MARK cleared).
CLEAR_EMITTED:	xor	ax, ax
	mov	byte ptr ds:[LIST_FIXUP_MARK], al
	mov	word ptr ds:[EMITTED_COUNT], ax
	ret
; CURRENT_LOCATION: DX:AX = the location counter after the line's code bytes so far.
CURRENT_LOCATION:	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	add	ax, word ptr ds:[EMITTED_COUNT]
	adc	dx, 0
	ret
; FLUSH_EMITTED_ANY: FLUSH_EMITTED without the structure-definition check, and without marking the
; segment used (MARK_SEGMENT_USED) or noting the /zd line number: the bytes go straight to
; STORE_EMITTED (data items, also inside a structure).
FLUSH_EMITTED_ANY:	mov	cx, word ptr ds:[EMITTED_COUNT]
	jcxz	ADVANCE_LOCATION_RET
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	and	ax, ax
	je	ERROR_NO_SEGMENT
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	je	STORE_EMITTED
	push	ax
	call	LIST_LINE_LOCATION
	pop	ax
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	ADVANCE_LOCATION
	jmp	short STORE_EMITTED
; FLUSH_EMITTED: give the current line's code bytes (EMITTED_COUNT) to the current segment
; (CURRENT_DATA_LIST); in a structure definition that is an error, and with no segment open another.
FLUSH_EMITTED:	mov	cx, word ptr ds:[EMITTED_COUNT]
	jcxz	ADVANCE_LOCATION_RET
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	ERROR_IN_STRUCTURE
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	and	ax, ax
	je	ERROR_NO_SEGMENT
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	je	@@1
	push	ax
	call	LIST_LINE_LOCATION
	pop	ax
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	ADVANCE_LOCATION
@@1:	mov	es, word ptr ds:[CURRENT_SEGMENT]
	call	MARK_SEGMENT_USED
	test	word ptr ds:[OPTION_FLAGS], OPTF_LINE_NUMBERS
	jne	FLUSH_NOTE_LINE
; STORE_EMITTED: give the line's code bytes (EMITTED_BYTES, EMITTED_COUNT of them) to the segment's
; data at the location counter.
STORE_EMITTED:	push	si
	mov	si, EMITTED_BYTES
	mov	cx, word ptr ds:[EMITTED_COUNT]
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	far ptr STORE_DATA_BYTES
	pop	si
; ADVANCE_LOCATION: move the location counter past the line's code bytes; beyond 64K it is
; "Location counter overflow" in a 16-bit segment.
ADVANCE_LOCATION:	mov	ax, word ptr ds:[EMITTED_COUNT]
	add	word ptr ds:[LOCATION_COUNTER], ax
	jb	ADVANCE_LOCATION_HIGH
; ADVANCE_LOCATION_RET: return: a jump island placed after ADVANCE_LOCATION.
ADVANCE_LOCATION_RET:	ret
; ERROR_IN_STRUCTURE: "Directive not allowed inside structure definition".
ERROR_IN_STRUCTURE:	and	byte ptr ds:[LINE_STATUS_FLAGS], not LINEF_FORWARD_REF
	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT
; ERROR_NO_SEGMENT: "Code or data emission to undeclared segment".
ERROR_NO_SEGMENT:	mov	cx, E_NO_SEGMENT_OPEN
	jmp	ERROR_REPORT
; ADVANCE_LOCATION_HIGH: the carry into the location counter's high word; "Location counter
; overflow" unless the segment is 32-bit.
ADVANCE_LOCATION_HIGH:	inc	word ptr ds:[LOCATION_COUNTER+2]
	je	@@1
	call	SEGMENT_IS_32
	jne	ADVANCE_LOCATION_RET
@@1:	jmp	WARN_LOCATION_OVERFLOW
; FLUSH_NOTE_LINE: FLUSH_EMITTED's /zd step (OPTF_LINE_NUMBERS): in the last pass, outside a
; structure and a DUP block, and unless a prefix was emitted alone before (PREFIX_EMITTED, cleared
; here), the source line (SOURCE_FILE_LINE: file and line) noted in the line-number stream
; (STREAM_NOTE_LINE) with the current segment and its group (SEGMENT_AND_GROUP) and the location
; counter; then STORE_EMITTED.
FLUSH_NOTE_LINE:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	STORE_EMITTED
	xor	cx, cx
	cmp	word ptr ds:[CURRENT_STRUCTURE], cx
	jne	STORE_EMITTED
	cmp	word ptr ds:[DUP_STACK], cx
	jne	STORE_EMITTED
	cmp	byte ptr ds:[PREFIX_EMITTED], cl
	mov	byte ptr ds:[PREFIX_EMITTED], cl
	jne	STORE_EMITTED
	mov	dx, word ptr ds:[LINE_SOURCE]
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	push	si
	call	far ptr SOURCE_FILE_LINE
	pop	si
	mov	dx, cx
	push	ax
	mov	es, word ptr ds:[CURRENT_SEGMENT]
	call	SEGMENT_AND_GROUP
	mov	bp, cx
	mov	cx, ax
	pop	di
	mov	ax, dx
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	push	si
	call	far ptr STREAM_NOTE_LINE
	pop	si
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	jmp	STORE_EMITTED
; TRIM_DATA_AT_LOCATION: when there is a current data list (CURRENT_DATA_LIST nonzero),
; TRIM_PENDING_DATA with it and the location counter (BX low word, DX high word): a segment's
; pending data entry is cut to end at the location counter. SI is kept. Called by PASS_RUN after
; each line.
TRIM_DATA_AT_LOCATION:	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	and	ax, ax
	je	@@1
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	push	si
	call	far ptr TRIM_PENDING_DATA
	pop	si
@@1:	ret
; INIT_COPY_VALUE: a member's default value bytes (CX at ES:DI) copied to EMITTED_BYTES, listed in
; the listing pass, then flushed.
INIT_COPY_VALUE:	push	es
	pop	ds
	push	ss
	pop	es
	mov	si, di
	mov	di, EMITTED_BYTES
	mov	bx, di
	push	cx
	rep movsb
	pop	cx
	push	ss
	pop	ds
	mov	word ptr ds:[EMITTED_COUNT], cx
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	je	@@1
	mov	ax, cx
	call	LIST_CODE_BYTES
@@1:	jmp	FLUSH_EMITTED_ANY
; NOTE_ADDRESS_FIXUP: an address in a structure's default value noted as a fixup (or, when
; listing, its kind as the listing's fixup letter).
NOTE_ADDRESS_FIXUP:	cmp	word ptr ds:[CURRENT_DATA_LIST], 0
	je	@@4
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@2
@@1:	push	si
	mov	si, ax
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	call	far ptr NOTE_DATA_FIXUP
	pop	si
	ret
@@2:	sub	bx, word ptr ds:[LOCATION_COUNTER]
	sbb	dx, word ptr ds:[LOCATION_COUNTER+2]
	or	bx, dx
	mov	al, 2
	jne	@@3
	and	cl, 1Ch
	mov	al, 5
	je	@@3
	sub	cl, 4
	mov	al, 1
	je	@@3
	sub	cl, 4
	mov	al, 4
	je	@@3
	sub	cl, 4
	mov	al, 3
	je	@@3
	sub	cl, 4
	mov	al, 6
	je	@@3
	sub	cl, 4
	mov	al, 1
	je	@@3
	mov	al, 3
@@3:	mov	byte ptr ds:[LIST_FIXUP_MARK], al
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@1
	ret
@@4:	mov	cx, E_NO_SEGMENT_OPEN
	jmp	ERROR_REPORT
; NOTE_START_ADDRESS: in the last pass, END's MODEND object item (NEW_OBJ_MODEND): with a start
; address (CL nonzero) the object items of the frame symbol BX and the segment symbol DI
; (SYMBOL_OBJ_ITEM; NEW_OBJ_MODEND keeps them, and OBJ_WRITE_MODEND reads their OBJ_INDEX), the
; offset DX:AX and AL = 0C1h; without one (CL 0) AL = 0. Called by END_START_ADDRESS and
; NO_START_ADDRESS.
NOTE_START_ADDRESS:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	ERROR_NO_SEGMENT_RET
	push	si
	push	cx
	and	cl, cl
	jne	@@1
	xor	al, al
	jmp	short START_ADDRESS_DONE
@@1:	push	ax
	mov	es, bx
; START_ADDRESS_ITEM, START_ADDRESS_DONE: END's start address: its frame and target indexes, the
; MODEND item.
START_ADDRESS_ITEM:	pop	bx
	call	SYMBOL_OBJ_ITEM
	mov	si, ax
	mov	es, di
	call	SYMBOL_OBJ_ITEM
	mov	di, ax
	mov	al, 0C1h
START_ADDRESS_DONE:	call	far ptr NEW_OBJ_MODEND
	pop	cx
	pop	si
; ERROR_NO_SEGMENT_RET: return: a jump island placed after ERROR_NO_SEGMENT.
ERROR_NO_SEGMENT_RET:	ret
; NOTE_EMULATOR_FIXUP: an FPU emulator fixup (location kind 44h).
NOTE_EMULATOR_FIXUP:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@1
	push	cx
	push	si
	mov	cl, 44h
	mov	si, ax
	mov	di, ax
	xor	ch, ch
	jmp	short NOTE_FIXUP_AT
@@1:	ret
; NOTE_FIXUP_KIND, NOTE_FIXUP_FROM, NOTE_FIXUP_LISTED: a fixup's location kind; when listing,
; its kind noted for the listing's fixup letter.
NOTE_FIXUP_KIND:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	NOTE_FIXUP_LISTED
NOTE_FIXUP_FROM:	push	cx
	push	si
	mov	cl, al
	mov	es, bx
; NOTE_FIXUP_ITEMS, NOTE_FIXUP_AT: a fixup's frame and target indexes and its location type (the
; table at FIXUP_LOCATION_TYPES), stored at the emitted bytes' place.
NOTE_FIXUP_ITEMS:	call	SYMBOL_OBJ_ITEM
	mov	si, ax
	mov	es, di
	call	SYMBOL_OBJ_ITEM
	mov	di, ax
	xor	ch, ch
	mov	bx, cx
	shl	bx, 1
	cmp	dh, 2	; (*1)
	je	@@1
	add	bx, 40h
	test	word ptr ds:[OPTION_FLAGS], OPTF_PHAR_LAP
	je	@@1
	add	bx, 40h
@@1:	mov	cx, word ptr [bx+FIXUP_LOCATION_TYPES]
NOTE_FIXUP_AT:	xor	ax, ax
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	add	bx, word ptr ds:[EMITTED_COUNT]
	adc	dx, ax
	add	bl, ch
	adc	bh, al
	adc	dx, ax
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	and	ax, ax
	je	ERROR_EMIT_NO_SEGMENT
	call	far ptr NOTE_DATA_FIXUP
	pop	si
	pop	cx
	ret
NOTE_FIXUP_LISTED:	push	ax
	and	al, 7
	mov	byte ptr ds:[LIST_FIXUP_MARK], al
	mov	ax, di
	call	IS_EXTERNAL_SYMBOL
	pop	ax
	je	@@1
	or	byte ptr ds:[LIST_FIXUP_MARK], 8
@@1:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	NOTE_FIXUP_FROM
	ret
; ERROR_EMIT_NO_SEGMENT: "Code or data emission to undeclared segment" for a fixup.
ERROR_EMIT_NO_SEGMENT:	mov	cx, E_NO_SEGMENT_OPEN
	call	ERROR_REPORT
	pop	si
	pop	cx
	ret
; NEW_DATA_HERE: a nested structure or union inside a structure being defined: a new data entry in
; the current data list at the location counter (NEW_DATA_ENTRY), then PUSH_STRUCTURE makes it the
; current data list (BL: STRUC_KIND, nonzero for a union).
NEW_DATA_HERE:	push	si
	push	bx
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	far ptr NEW_DATA_ENTRY
	pop	bx
	pop	si
; PUSH_STRUCTURE: a structure or union begins (OPEN_STRUCTURE, or nested through NEW_DATA_HERE): a
; block chained at STRUCTURE_STACK saves the enclosing state (data list, location
; counter, largest member size, union flag); then AX becomes the current data list, BL the union
; flag (STRUC_IS_UNION), the largest member size 0 and UNION_START_LOCATION the location counter;
; listed in the listing pass.
PUSH_STRUCTURE:	push	si
	mov	dx, ax
	mov	ax, 1
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	mov	es, ax
	mov	cx, word ptr ds:[STRUCTURE_STACK]
	mov	word ptr es:[SSAVE_NEXT], cx
	mov	word ptr ds:[STRUCTURE_STACK], ax
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	mov	word ptr es:[SSAVE_LIST], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr es:[SSAVE_LOC], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr es:[SSAVE_LOC+2], ax
	mov	ax, word ptr ds:[STRUC_MAX_MEMBER_SIZE]
	mov	word ptr es:[SSAVE_MAX], ax
	mov	ax, word ptr ds:[STRUC_MAX_MEMBER_SIZE+2]
	mov	word ptr es:[SSAVE_MAX+2], ax
	mov	al, byte ptr ds:[STRUC_IS_UNION]
	mov	byte ptr es:[SSAVE_UNION], al
	mov	byte ptr ds:[STRUC_IS_UNION], bl
	mov	word ptr ds:[CURRENT_DATA_LIST], dx
	xor	ax, ax
	mov	word ptr ds:[STRUC_MAX_MEMBER_SIZE], ax
	mov	word ptr ds:[STRUC_MAX_MEMBER_SIZE+2], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr ds:[UNION_START_LOCATION], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr ds:[UNION_START_LOCATION+2], ax
	pop	si
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	jmp	LIST_LINE_LOCATION
; ERROR_NO_SEGMENT_RET_2: return: a jump island placed after ERROR_NO_SEGMENT.
ERROR_NO_SEGMENT_RET_2:	ret
; FINISH_STRUCTURE: the innermost open structure or union (STRUCTURE_STACK; nothing when none)
; ends: its end placed (SEGMENT_MOVE_TO), the enclosing state restored from the block; for the
; outermost one, with debug information, its type item (NEW_OBJ_STRUC_TYPE or NEW_OBJ_UNION_TYPE)
; and name (NOTE_STRUC_DEBUG_NAME), and CURRENT_STRUCTURE cleared; for a nested one the location
; moved past its size ("Location counter overflow" on a carry); then END_DATA_STRUCTURE for the
; enclosing one.
FINISH_STRUCTURE:	mov	cx, word ptr ds:[STRUCTURE_STACK]
	jcxz	ERROR_NO_SEGMENT_RET_2
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@2
	push	word ptr ds:[LOCATION_COUNTER]
	push	word ptr ds:[LOCATION_COUNTER+2]
	cmp	byte ptr ds:[STRUC_IS_UNION], 0
	je	@@1
	mov	ax, word ptr ds:[STRUC_MAX_MEMBER_SIZE]
	add	word ptr ds:[LOCATION_COUNTER], ax
	mov	ax, word ptr ds:[STRUC_MAX_MEMBER_SIZE+2]
	add	word ptr ds:[LOCATION_COUNTER+2], ax
@@1:	call	LIST_LINE_LOCATION
	pop	word ptr ds:[LOCATION_COUNTER+2]
	pop	word ptr ds:[LOCATION_COUNTER]
@@2:	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	push	si
	mov	si, bx
	mov	di, dx
	call	far ptr SEGMENT_MOVE_TO
	pop	si
	mov	es, word ptr ds:[STRUCTURE_STACK]
	mov	ax, word ptr es:[SSAVE_NEXT]
	mov	word ptr ds:[STRUCTURE_STACK], ax
	and	ax, ax
	jne	@@6
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@5
	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	je	@@5
	push	es
	push	si
	mov	es, word ptr ds:[CURRENT_STRUCTURE]
	call	STRUC_DATA_ITEM
	call	STRUCTURE_TYPE
	push	bx
	mov	es, word ptr ds:[CURRENT_STRUCTURE]
	push	es
	call	SYMBOL_NAME
	call	far ptr ADDRESS_HANDLE
	mov	bp, bx
	mov	si, word ptr ds:[STRUC_MAX_MEMBER_SIZE]
	mov	di, word ptr ds:[STRUC_MAX_MEMBER_SIZE+2]
	cmp	byte ptr ds:[STRUC_IS_UNION], 0
	je	@@3
	call	far ptr NEW_OBJ_UNION_TYPE
	jmp	short @@4
@@3:	call	far ptr NEW_OBJ_STRUC_TYPE
@@4:	pop	es
	pop	bx
	call	NOTE_STRUC_DEBUG_NAME
	pop	si
	pop	es
	xor	ax, ax
@@5:	mov	word ptr ds:[CURRENT_STRUCTURE], ax
@@6:	mov	ax, word ptr es:[SSAVE_LIST]
	mov	word ptr ds:[CURRENT_DATA_LIST], ax
	mov	al, byte ptr es:[SSAVE_UNION]
	mov	byte ptr ds:[STRUC_IS_UNION], al
	and	al, al
	jne	@@7
	mov	ax, word ptr es:[SSAVE_LOC]
	sub	ax, word ptr es:[SSAVE_MAX]
	mov	word ptr ds:[UNION_START_LOCATION], ax
	mov	ax, word ptr es:[SSAVE_LOC+2]
	sbb	ax, word ptr es:[SSAVE_MAX+2]
	mov	word ptr ds:[UNION_START_LOCATION+2], ax
	jmp	short @@8
@@7:	mov	ax, word ptr es:[SSAVE_LOC]
	mov	word ptr ds:[UNION_START_LOCATION], ax
	mov	ax, word ptr es:[SSAVE_LOC+2]
	mov	word ptr ds:[UNION_START_LOCATION+2], ax
@@8:	mov	ax, word ptr es:[SSAVE_LOC]
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	ax, word ptr es:[SSAVE_LOC+2]
	mov	word ptr ds:[LOCATION_COUNTER+2], ax
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	@@9
	mov	ax, word ptr ds:[STRUC_MAX_MEMBER_SIZE]
	add	word ptr ds:[LOCATION_COUNTER], ax
	mov	ax, word ptr ds:[STRUC_MAX_MEMBER_SIZE+2]
	adc	word ptr ds:[LOCATION_COUNTER+2], ax
	jae	@@9
	mov	cx, E_LOCATION_COUNTER_OVERFLOW
	call	ERROR_REPORT
@@9:	mov	ax, word ptr es:[SSAVE_MAX]
	mov	word ptr ds:[STRUC_MAX_MEMBER_SIZE], ax
	mov	ax, word ptr es:[SSAVE_MAX+2]
	mov	word ptr ds:[STRUC_MAX_MEMBER_SIZE+2], ax
	mov	ax, es
	mov	dx, 1
	call	far ptr FREE_BLOCK
; END_DATA_STRUCTURE: in a structure, the largest member size kept (and a union's location put
; back to its start).
END_DATA_STRUCTURE:	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	sub	ax, word ptr ds:[UNION_START_LOCATION]
	sbb	dx, word ptr ds:[UNION_START_LOCATION+2]
	mov	cx, word ptr ds:[STRUC_MAX_MEMBER_SIZE]
	sub	cx, ax
	mov	cx, word ptr ds:[STRUC_MAX_MEMBER_SIZE+2]
	sbb	cx, dx
	jae	@@1
	mov	word ptr ds:[STRUC_MAX_MEMBER_SIZE], ax
	mov	word ptr ds:[STRUC_MAX_MEMBER_SIZE+2], dx
@@1:	cmp	byte ptr ds:[STRUC_IS_UNION], 0
	jne	@@2
	ret
@@2:	mov	ax, word ptr ds:[UNION_START_LOCATION]
	mov	dx, word ptr ds:[UNION_START_LOCATION+2]
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	push	si
	mov	si, bx
	mov	di, dx
	call	far ptr SEGMENT_MOVE_TO
	pop	si
	mov	ax, word ptr ds:[UNION_START_LOCATION]
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	ax, word ptr ds:[UNION_START_LOCATION+2]
	mov	word ptr ds:[LOCATION_COUNTER+2], ax
	ret
; NOTE_DOSSEG, NOTE_INCLUDELIB: in the last pass, the object items for DOSSEG and for INCLUDELIB
; (the library name at BX, CX long, copied into a handle block, ALLOC_HANDLE).
NOTE_DOSSEG:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	push	si
	call	far ptr NEW_OBJ_DOSSEG
	pop	si
@@1:	ret
NOTE_INCLUDELIB:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	mov	ax, cx
	call	far ptr ALLOC_HANDLE
	push	si
	mov	si, bx
	push	cx
	rep movsb
	pop	cx
	call	far ptr NEW_OBJ_INCLUDELIB
	pop	si
@@1:	ret
; QDEBUG_DATA_FIXUP, QDEBUG_DATA_ENTRY: ?DEBUG C's debug entries (DEBUG_ENTRY_COMMENT,
; DEBUG_ENTRY_COMMENT_END), not in the listing-only pass or at the end of a pass (PASSF_LISTONLY and
; PASSF_REPLAY).
QDEBUG_DATA_FIXUP:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	push	si
	call	far ptr DEBUG_ENTRY_COMMENT
	pop	si
@@1:	ret
QDEBUG_DATA_ENTRY:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	push	si
	call	far ptr DEBUG_ENTRY_COMMENT_END
	pop	si
@@1:	ret
; QDEBUG_B: the ?DEBUG option B.
QDEBUG_B:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	push	si
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	far ptr DEBUG_ENTRY_BEGIN_SCOPE
	pop	si
@@1:	ret
; QDEBUG_E: the ?DEBUG option E.
QDEBUG_E:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	push	si
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	far ptr DEBUG_ENTRY_END_SCOPE
	pop	si
@@1:	ret
; NOTE_QDEBUG_SYMBOL, NOTE_QDEBUG_LINE: the debug entries ?DEBUG F and ?DEBUG L ask for (not in
; the listing-only pass or at a pass's end, PASSF_LISTONLY and PASSF_REPLAY): for F a label's local
; symbol, a debug entry of kind 6 (DEBUG_ENTRY_STATIC_SYMBOL) like NOTE_LABEL_DEBUG_ENTRY's: the
; label ES's name, the numbers BX and CH, its offset and the items of its segment DI and group; for
; L the line AX at the location counter in the current segment (nothing outside one), through
; STREAM_NOTE_QDEBUG_LINE.
NOTE_QDEBUG_SYMBOL:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	push	si
	push	ax
	push	dx
	push	cx
	push	di
	call	SYMBOL_NAME
	mov	bp, bx
	call	far ptr ADDRESS_HANDLE
	pop	di
	pop	dx
	mov	ch, dh
	push	ax
	push	cx
	mov	es, di
	call	SEGMENT_AND_GROUP
	mov	dx, cx
	mov	bx, ax
	pop	cx
	pop	ax
	pop	di
	pop	si
	call	far ptr DEBUG_ENTRY_STATIC_SYMBOL
	pop	si
@@1:	ret
NOTE_QDEBUG_LINE:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	jcxz	@@1
	push	ax
	mov	es, cx
	call	SEGMENT_AND_GROUP
	mov	bp, cx
	mov	cx, ax
	pop	di
	mov	ax, dx
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	push	si
	call	far ptr STREAM_NOTE_QDEBUG_LINE
	pop	si
@@1:	ret
; NOTE_DEPENDENCY, NOTE_MODULE: in the last pass, the object items for a source file's
; dependency record and for the module (THEADR).
NOTE_DEPENDENCY:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	push	si
	call	far ptr NEW_OBJ_DEPENDENCY
	pop	si
@@1:	ret
; NOTE_DUP_START, NOTE_DUP_END: a DUP block's start (its count, listed) and end in the segment's
; data stream ("Code or data emission to undeclared segment" outside one).
NOTE_DUP_START:	push	si
	mov	si, ax
	mov	di, cx
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	and	ax, ax
	jne	@@1
	mov	cx, E_NO_SEGMENT_OPEN
	call	ERROR_REPORT
	jmp	short @@4
@@1:	push	si
	push	di
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	je	@@2
	push	ax
	push	bx
	push	dx
	push	si
	push	di
	call	LIST_LINE_LOCATION
	pop	dx
	pop	ax
	push	ax
	push	dx
	call	far ptr LIST_DUP_COUNT
	pop	di
	pop	si
	pop	dx
	pop	bx
	pop	cx
	mov	ax, 0FFFFh
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@3
	mov	ax, cx
@@2:	call	far ptr NEW_DUP_ENTRY
@@3:	pop	di
	pop	si
	mov	bx, ax
	mov	ax, 1
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	mov	es, ax
	mov	cx, word ptr ds:[DUP_STACK]
	mov	word ptr es:[DSAVE_NEXT], cx
	mov	word ptr ds:[DUP_STACK], ax
	mov	word ptr es:[DSAVE_COUNT], si
	mov	word ptr es:[DSAVE_COUNT+2], di
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	mov	word ptr es:[DSAVE_LIST], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr es:[DSAVE_LOC], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr es:[DSAVE_LOC+2], ax
	mov	word ptr ds:[CURRENT_DATA_LIST], bx
	xor	ax, ax
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	word ptr ds:[LOCATION_COUNTER+2], ax
@@4:	pop	si
	ret
; NOTE_DUP_END: a DUP block's end: the outer data list back from DUP_STACK, the location set past
; count times
; the block's size ("Location counter overflow" checked); outside a segment "Code or data emission
; ...".
NOTE_DUP_END:	push	si
	cmp	word ptr ds:[CURRENT_DATA_LIST], 0
	jne	@@1
	mov	cx, E_NO_SEGMENT_OPEN
	call	ERROR_REPORT
	pop	si
	ret
@@1:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	je	@@2
	call	far ptr LIST_CLOSE_PAREN
@@2:	mov	cx, word ptr ds:[DUP_STACK]
	jcxz	@@6
	mov	es, cx
	mov	ax, word ptr es:[DSAVE_NEXT]
	mov	word ptr ds:[DUP_STACK], ax
	mov	ax, word ptr es:[DSAVE_LIST]
	mov	word ptr ds:[CURRENT_DATA_LIST], ax
	mov	bx, word ptr es:[DSAVE_COUNT]
	mov	cx, word ptr es:[DSAVE_COUNT+2]
	mov	si, word ptr ds:[LOCATION_COUNTER]
	mov	di, word ptr ds:[LOCATION_COUNTER+2]
	call	MUL_32_RESULT
	jb	@@3
	and	cx, cx
	jne	@@4
	add	bx, word ptr es:[DSAVE_LOC]
	mov	cx, word ptr es:[DSAVE_LOC+2]
	jae	@@5
	inc	cx
	je	@@3
	call	SEGMENT_IS_32
	jne	@@5
@@3:	push	bx
	push	cx
	call	WARN_LOCATION_OVERFLOW
	pop	cx
	pop	bx
	jmp	short @@5
@@4:	add	bx, word ptr es:[DSAVE_LOC]
	adc	cx, word ptr es:[DSAVE_LOC+2]
	jb	@@3
	call	SEGMENT_IS_32
	je	@@3
@@5:	mov	word ptr ds:[LOCATION_COUNTER], bx
	mov	word ptr ds:[LOCATION_COUNTER+2], cx
	mov	ax, es
	mov	dx, 1
	call	far ptr FREE_BLOCK
	jmp	short @@7
@@6:	mov	ax, cx
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	word ptr ds:[LOCATION_COUNTER+2], ax
	mov	word ptr ds:[CURRENT_DATA_LIST], ax
@@7:	pop	si
	ret
; OPEN_PROCEDURE, CLOSE_PROCEDURE: a procedure begins or ends. OPEN_PROCEDURE: AX the procedure
; symbol; the scope's start line noted, the enclosing procedure's state (USES, local and argument
; sizes, language) pushed on PROC_STACK, or with none open the local debug scope ended
; (END_LOCAL_SCOPE); the state cleared for the new one, then SET_CURRENT_PROC.
; CLOSE_PROCEDURE: its debug scope ended and its label recorded (NOTE_PROC_LABEL), the enclosing
; state back.
OPEN_PROCEDURE:	mov	bx, ax
	mov	ax, word ptr ds:[LINE_SOURCE]
	mov	word ptr ds:[SCOPE_START_SOURCE], ax
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	word ptr ds:[SCOPE_START_LINE], ax
	mov	cx, word ptr ds:[CURRENT_PROC]
	jcxz	@@1
	mov	ax, 2
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	mov	es, ax
	mov	cx, word ptr ds:[PROC_STACK]
	mov	word ptr es:[PSAVE_NEXT], cx
	mov	word ptr ds:[PROC_STACK], ax
	mov	ax, word ptr ds:[CURRENT_PROC]
	mov	word ptr es:[PSAVE_PROC], ax
	mov	ax, word ptr ds:[LOCAL_SCOPE_PROC]
	mov	word ptr es:[PSAVE_SCOPE], ax
	mov	al, byte ptr ds:[USES_COUNT]
	mov	byte ptr es:[PSAVE_USES], al
	xor	ah, ah
	push	si
	mov	si, USES_REGISTERS
	mov	di, 10h
	mov	cx, ax
	rep movsw
	pop	si
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]
	mov	word ptr es:[PSAVE_LOCALS], ax
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	mov	word ptr es:[PSAVE_LOCALS+2], ax
	mov	ax, word ptr ds:[PROC_ARG_SIZE]
	mov	word ptr es:[PSAVE_ARGS], ax
	mov	ax, word ptr ds:[PROC_ARG_SIZE+2]
	mov	word ptr es:[PSAVE_ARGS+2], ax
	mov	al, byte ptr ds:[PROC_LANGUAGE_FLAGS]
	mov	byte ptr es:[PSAVE_LANG], al
	jmp	short @@2
@@1:	push	bx
	call	END_LOCAL_SCOPE
	pop	bx
@@2:	xor	ax, ax
	mov	byte ptr ds:[USES_COUNT], al
	mov	word ptr ds:[PROC_ARG_SIZE], ax
	mov	word ptr ds:[PROC_ARG_SIZE+2], ax
	mov	word ptr ds:[PROC_LOCAL_SIZE], ax
	mov	word ptr ds:[PROC_LOCAL_SIZE+2], ax
	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]
	and	al, MODELF_LANGUAGE_GIVEN+MODELF_CALLEE_POPS
	or	al, byte ptr ds:[MODEL_PROLOG_TYPE]
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], al
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_IN_PROC
	mov	ax, bx
; SET_CURRENT_PROC: make AX the open procedure (CURRENT_PROC), noting whether it is far.
SET_CURRENT_PROC:	mov	word ptr ds:[CURRENT_PROC], ax
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], not RSF_FAR_PROC
	call	IS_FAR_PROC
	jne	@@1
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
; SET_LOCAL_SCOPE_PROC: make AX the symbol that scopes local symbols (LOCAL_SCOPE_PROC): a
; procedure, or outside one a label (NAMED_COLON); with debug information (not in PASSF_LISTONLY and
; PASSF_REPLAY) a scope-begin debug entry of kind 4 (DEBUG_ENTRY_BEGIN_SCOPE: CURRENT_DATA_LIST and
; the location counter). SET_CURRENT_PROC ends in it.
SET_LOCAL_SCOPE_PROC	label	near
@@1:	mov	word ptr ds:[LOCAL_SCOPE_PROC], ax
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@2
	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@3
@@2:	ret
@@3:	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@2
	push	si
	push	es
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	far ptr DEBUG_ENTRY_BEGIN_SCOPE
	pop	es
	pop	si
	ret
; CLOSE_PROCEDURE: a procedure ends: its local debug scope ended (END_LOCAL_SCOPE) and its
; label recorded with its final type (NOTE_PROC_LABEL); then the enclosing one's state
; (CURRENT_PROC and its far flag, LOCAL_SCOPE_PROC, USES, local and argument sizes, language) back
; from PROC_STACK, or with none open the procedure state cleared.
CLOSE_PROCEDURE:	call	END_LOCAL_SCOPE
	push	si
	call	NOTE_PROC_LABEL
	pop	si
	mov	cx, word ptr ds:[PROC_STACK]
	jcxz	@@2
	push	cx
	mov	es, cx
	mov	ax, word ptr es:[PSAVE_NEXT]
	mov	word ptr ds:[PROC_STACK], ax
	mov	ax, word ptr es:[PSAVE_PROC]
	mov	word ptr ds:[CURRENT_PROC], ax
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], not RSF_FAR_PROC
	and	ax, ax
	je	@@1
	call	IS_FAR_PROC
	jne	@@1
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
@@1:	mov	ax, word ptr es:[PSAVE_SCOPE]
	mov	word ptr ds:[LOCAL_SCOPE_PROC], ax
	mov	al, byte ptr es:[PSAVE_USES]
	mov	byte ptr ds:[USES_COUNT], al
	xor	ah, ah
	push	si
	push	es
	pop	ds
	push	ss
	pop	es
	mov	si, 10h
	mov	di, USES_REGISTERS
	mov	cx, ax
	rep movsw
	push	ds
	pop	es
	push	ss
	pop	ds
	pop	si
	mov	ax, word ptr es:[PSAVE_LOCALS]
	mov	word ptr ds:[PROC_LOCAL_SIZE], ax
	mov	ax, word ptr es:[PSAVE_LOCALS+2]
	mov	word ptr ds:[PROC_LOCAL_SIZE+2], ax
	mov	ax, word ptr es:[PSAVE_ARGS]
	mov	word ptr ds:[PROC_ARG_SIZE], ax
	mov	ax, word ptr es:[PSAVE_ARGS+2]
	mov	word ptr ds:[PROC_ARG_SIZE+2], ax
	mov	al, byte ptr es:[PSAVE_LANG]
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], al
	pop	ax
	mov	dx, 2
	call	far ptr FREE_BLOCK
	ret
@@2:	xor	ax, ax
	mov	word ptr ds:[CURRENT_PROC], ax
	mov	byte ptr ds:[USES_COUNT], al
	mov	word ptr ds:[PROC_ARG_SIZE], ax
	mov	word ptr ds:[PROC_ARG_SIZE+2], ax
	mov	word ptr ds:[PROC_LOCAL_SIZE], ax
	mov	word ptr ds:[PROC_LOCAL_SIZE+2], ax
	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]
	and	al, MODELF_LANGUAGE_GIVEN+MODELF_CALLEE_POPS
	or	al, byte ptr ds:[MODEL_PROLOG_TYPE]
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], al
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], not (RSF_FAR_PROC+RSF_IN_PROC)
	ret
; END_LOCAL_SCOPE: the local scope of LOCAL_SCOPE_PROC (a procedure, or a label) ends: with debug
; information (/zi, not in PASSF_LISTONLY and PASSF_REPLAY) a scope-end debug entry
; (DEBUG_ENTRY_END_SCOPE, kind 5) at the location counter, or at its own segment's location when
; that is not the current segment; LOCAL_SCOPE_PROC then cleared. The counterpart of
; SET_LOCAL_SCOPE_PROC's scope-begin entry.
END_LOCAL_SCOPE:	cmp	word ptr ds:[LOCAL_SCOPE_PROC], 0
	je	@@3
	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	je	@@3
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@3
	push	si
	push	es
	mov	es, word ptr ds:[LOCAL_SCOPE_PROC]
	call	SYMBOL_SEGMENT
	cmp	ax, word ptr ds:[CURRENT_SEGMENT]
	je	@@1
	mov	es, ax
	push	es
	call	SEGMENT_AND_GROUP
	pop	es
	push	ax
	call	SEGMENT_LOCATION
	mov	bx, ax
	pop	ax
	jmp	short @@2
@@1:	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
@@2:	call	far ptr DEBUG_ENTRY_END_SCOPE
	pop	es
	pop	si
@@3:	mov	word ptr ds:[LOCAL_SCOPE_PROC], 0
	ret
; NOTE_PROC_LABEL: a procedure's label: listed, its type (with its frame) and location, then
; NOTE_LABEL_DEFINED.
NOTE_PROC_LABEL:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	je	@@1
	call	LIST_LINE_LOCATION
@@1:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@2
	mov	ax, word ptr ds:[CURRENT_PROC]
	and	ax, ax
	je	@@2
	mov	es, ax
	call	SYMBOL_KIND
	mov	bl, al
	mov	ax, di
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_LANGUAGE_GIVEN
	jne	@@3
	jmp	short @@4
@@2:	ret
@@3:	mov	cx, word ptr ds:[PROC_ARG_SIZE]
	or	cx, word ptr ds:[PROC_ARG_SIZE+2]
	or	cx, word ptr ds:[PROC_LOCAL_SIZE]
	or	cx, word ptr ds:[PROC_LOCAL_SIZE+2]
	je	@@4
	call	DEBUG_TYPE_FAR	; (*1)
	jmp	short @@5
@@4:	call	DEBUG_PROC_TYPE
@@5:	push	bx
	call	LABEL_LOCATION
	pop	bx
	jmp	NOTE_LABEL_DEFINED
; NOTE_MODULE: unless PASSF_LISTONLY is set, the module's object item (NEW_OBJ_MODULE) for the
; name AX.
NOTE_MODULE:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@1
	push	si
	call	far ptr ADDRESS_HANDLE
	call	far ptr NEW_OBJ_MODULE
	pop	si
@@1:	ret
; SET_LOCATION: ORG: move the location counter to DX:AX ("Location counter overflow" past 64K in
; a 16-bit segment).
SET_LOCATION:	mov	cx, word ptr ds:[CURRENT_DATA_LIST]
	jcxz	@@4
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@1
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	@@1
	push	si
	push	ax
	push	dx
	mov	bx, ax
	mov	ax, cx
	call	far ptr SEGMENT_ORG_ENTRY
	pop	dx
	pop	ax
	pop	si
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY+PASSF_SECOND
	jne	@@1
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF+LINEF_HAS_CODE
@@1:	push	si
	mov	si, word ptr ds:[LOCATION_COUNTER]
	mov	di, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	word ptr ds:[LOCATION_COUNTER+2], dx
	and	dx, dx
	je	@@2
	mov	bx, ax
	call	SEGMENT_IS_32
	mov	ax, bx
	jne	@@2
	push	dx
	mov	cx, E_LOCATION_COUNTER_OVERFLOW
	call	ERROR_REPORT
	pop	dx
@@2:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@3
	mov	bx, ax
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	call	far ptr SEGMENT_MOVE_TO
@@3:	pop	si
	ret
@@4:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@5
	ret
@@5:	mov	cx, E_NO_SEGMENT_OPEN
	jmp	ERROR_REPORT
; SWITCH_SEGMENT: make AX the current segment, nested in the old one: the old one's location saved
; (SEGMENT_SAVE_LOCATION) and the old segment pushed on SEGMENT_STACK for CLOSE_SEGMENT; the new
; one's location and data list (CURRENT_DATA_LIST) taken; listed in the listing pass.
SWITCH_SEGMENT:	mov	bx, ax
	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	jcxz	@@1
	mov	es, cx
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	SEGMENT_SAVE_LOCATION
	mov	ax, 1
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	mov	es, ax
	mov	cx, word ptr ds:[SEGMENT_STACK]
	mov	word ptr es:[GSAVE_NEXT], cx
	mov	word ptr ds:[SEGMENT_STACK], ax
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	mov	word ptr es:[GSAVE_SEG], ax
@@1:	mov	word ptr ds:[CURRENT_SEGMENT], bx
	mov	es, bx
	call	SEGMENT_LOCATION
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	word ptr ds:[LOCATION_COUNTER+2], dx
	call	SEGMENT_AND_GROUP
	mov	word ptr ds:[CURRENT_DATA_LIST], ax
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	SWITCH_SEGMENT_TO_LIST_LINE_LOCATION
	ret
; SWITCH_SEGMENT_TO_LIST_LINE_LOCATION: go on at LIST_LINE_LOCATION: a jump island placed after
; SWITCH_SEGMENT.
SWITCH_SEGMENT_TO_LIST_LINE_LOCATION:	jmp	LIST_LINE_LOCATION
; CLOSE_SEGMENT: end the current segment: its location saved, the enclosing one restored.
CLOSE_SEGMENT:	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	jcxz	@@3
	mov	es, word ptr ds:[CURRENT_SEGMENT]
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	SEGMENT_SAVE_LOCATION
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	je	@@1
	call	LIST_LINE_LOCATION
@@1:	mov	cx, word ptr ds:[CURRENT_DATA_LIST]
	jcxz	@@5
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@2
	push	si
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	mov	ax, cx
	mov	si, bx
	mov	di, dx
	call	far ptr SEGMENT_MOVE_TO
	pop	si
@@2:	mov	cx, word ptr ds:[SEGMENT_STACK]
	jcxz	@@4
	mov	es, cx
	mov	ax, word ptr es:[GSAVE_NEXT]
	mov	word ptr ds:[SEGMENT_STACK], ax
	mov	ax, word ptr es:[GSAVE_SEG]
	mov	word ptr ds:[CURRENT_SEGMENT], ax
	mov	ax, cx
	mov	dx, 1
	call	far ptr FREE_BLOCK
	mov	es, word ptr ds:[CURRENT_SEGMENT]
	call	SEGMENT_LOCATION
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	word ptr ds:[LOCATION_COUNTER+2], dx
	call	SEGMENT_AND_GROUP
	mov	word ptr ds:[CURRENT_DATA_LIST], ax
@@3:	ret
@@4:	mov	ax, cx
	mov	word ptr ds:[CURRENT_DATA_LIST], ax
	mov	word ptr ds:[CURRENT_SEGMENT], ax
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	word ptr ds:[LOCATION_COUNTER+2], ax
	ret
@@5:	mov	cx, E_NO_SEGMENT_OPEN
	jmp	ERROR_REPORT
; EMIT_OVERRIDE_BYTE, EMIT_PREFIX_BYTE, EMIT_SIZE_PREFIX_BYTE: EMIT_BYTE for a prefix byte AL,
; listed in the listing pass with its own mark (fixup mark cleared): a segment override followed
; by ":" (LIST_SEGMENT_PREFIX), an instruction prefix (ENC_PREFIX) by ">" (LIST_REP_PREFIX), an
; operand- or address-size prefix (66h, 67h) by "|" (LIST_SIZE_PREFIX).
EMIT_OVERRIDE_BYTE:	mov	bx, word ptr ds:[EMITTED_COUNT]
	mov	byte ptr [bx+EMITTED_BYTES], al
	inc	word ptr ds:[EMITTED_COUNT]
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	push	es
	push	si
	push	cx
	mov	al, byte ptr [bx+EMITTED_BYTES]
	mov	byte ptr ds:[LIST_FIXUP_MARK], 0
	call	far ptr LIST_SEGMENT_PREFIX
	pop	cx
	pop	si
	pop	es
	ret
EMIT_PREFIX_BYTE:	mov	bx, word ptr ds:[EMITTED_COUNT]
	mov	byte ptr [bx+EMITTED_BYTES], al
	inc	word ptr ds:[EMITTED_COUNT]
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	push	es
	push	si
	push	cx
	mov	al, byte ptr [bx+EMITTED_BYTES]
	mov	byte ptr ds:[LIST_FIXUP_MARK], 0
	call	far ptr LIST_REP_PREFIX
	pop	cx
	pop	si
	pop	es
	ret
EMIT_SIZE_PREFIX_BYTE:	mov	bx, word ptr ds:[EMITTED_COUNT]
	mov	byte ptr [bx+EMITTED_BYTES], al
	inc	word ptr ds:[EMITTED_COUNT]
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	push	es
	push	si
	push	cx
	mov	al, byte ptr [bx+EMITTED_BYTES]
	mov	byte ptr ds:[LIST_FIXUP_MARK], 0
	call	far ptr LIST_SIZE_PREFIX
	pop	cx
	pop	si
	pop	es
	ret
; EMIT_BYTE: add AL to the current line's code bytes (EMITTED_BYTES on, EMITTED_COUNT of them),
; listing it when the listing wants code.
EMIT_BYTE:	mov	bx, word ptr ds:[EMITTED_COUNT]
	mov	byte ptr [bx+EMITTED_BYTES], al
	inc	word ptr ds:[EMITTED_COUNT]
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	push	ax
	mov	ax, 1
	call	LIST_EMITTED
	pop	ax
	ret
; a NOP to an even address (inferred: EVEN in Borland's source; here EVEN gives the same byte but
; warns, the segment being byte-aligned)
	db	90h
; EMIT_WORD, EMIT_DWORD, EMIT_3WORDS, EMIT_BYTES: add AX (and CX, DI) or the CX bytes at BX to
; the line's code bytes, listing them when the listing wants code.
EMIT_WORD:	mov	bx, word ptr ds:[EMITTED_COUNT]
	mov	word ptr [bx+EMITTED_BYTES], ax
	add	word ptr ds:[EMITTED_COUNT], 2
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	mov	ax, 2
	jmp	LIST_EMITTED
; a NOP to an even address (inferred: EVEN in Borland's source; here EVEN gives the same byte but
; warns, the segment being byte-aligned)
	db	90h
EMIT_DWORD:	mov	bx, word ptr ds:[EMITTED_COUNT]
	mov	word ptr [bx+EMITTED_BYTES], ax
	mov	word ptr [bx+EMITTED_BYTES+2], cx
	add	word ptr ds:[EMITTED_COUNT], 4
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	mov	ax, 4
	jmp	LIST_EMITTED
EMIT_3WORDS:	mov	bx, word ptr ds:[EMITTED_COUNT]
	mov	word ptr [bx+EMITTED_BYTES], ax
	mov	word ptr [bx+EMITTED_BYTES+2], cx
	mov	word ptr [bx+EMITTED_BYTES+4], di
	add	word ptr ds:[EMITTED_COUNT], 6
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	mov	ax, 6
	jmp	LIST_EMITTED
EMIT_BYTES:	push	es
	push	ss
	pop	es
	mov	di, EMITTED_BYTES
	add	di, word ptr ds:[EMITTED_COUNT]
	add	word ptr ds:[EMITTED_COUNT], cx
	mov	ax, cx
	push	si
	mov	si, bx
	rep movsb
	pop	si
	pop	es
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	mov	bx, di
	sub	bx, ax
	jmp	LIST_CODE_BYTES
; EMIT_LONG_VALUE: BX:AX as a CX-byte value (CX at least 4), the bytes past the fourth filled with
; DH.
EMIT_LONG_VALUE:	push	es
	push	ss
	pop	es
	mov	di, EMITTED_BYTES
	add	di, word ptr ds:[EMITTED_COUNT]
	add	word ptr ds:[EMITTED_COUNT], cx
	mov	word ptr [di], ax
	mov	word ptr [di+2], bx
	mov	dx, cx
	add	di, 4
	sub	cx, 4
	je	@@2
	mov	al, dh
@@1:	stosb
	loop	@@1
@@2:	pop	es
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@3
	ret
@@3:	mov	ax, dx
	mov	bx, di
	sub	bx, ax
	jmp	LIST_CODE_BYTES
; EMIT_FILL_BYTES (a name of ours): CX copies of AL emitted, listed in the listing pass through
; LIST_EMITTED_BYTES. Dead code (from EMIT_FILL_BYTES to RESERVE_BYTES): nothing calls it or jumps
; to it, and the jmp above ends EMIT_LONG_VALUE.
EMIT_FILL_BYTES:	push	es
	push	ss
	pop	es
	mov	di, EMITTED_BYTES
	add	di, word ptr ds:[EMITTED_COUNT]
	add	word ptr ds:[EMITTED_COUNT], cx
	mov	dx, cx
@@5:	stosb
	loop	@@5
	pop	es
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@4
	ret
@@4:	mov	ax, dx
; LIST_EMITTED_BYTES (reached only from the dead EMIT_FILL_BYTES): the AX bytes just stored,
; ending at DI, listed (LIST_CODE_BYTES).
LIST_EMITTED_BYTES:	mov	bx, di
	sub	bx, ax
	jmp	short LIST_CODE_BYTES
; RESERVE_BYTES: AX bytes of no value ("?") at the location counter: listed as "??" in the listing
; pass (LIST_RESERVED_BYTES), a reserve entry in the data stream (RESERVE_ENTRY; not in the
; listing-only pass), and the location moved on (WARN_LOCATION_OVERFLOW past 64K in a 16-bit
; segment or past 4G, when that warning is on); error E_NO_SEGMENT_OPEN with no data list (outside a
; segment).
RESERVE_BYTES:	mov	cx, ax
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	and	ax, ax
	jne	@@1
	mov	cx, E_NO_SEGMENT_OPEN
	jmp	ERROR_REPORT
@@1:	push	cx
	push	si
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	je	@@2
	push	ax
	push	bx
	push	cx
	push	dx
	call	far ptr LIST_RESERVED_BYTES
	call	LIST_LINE_LOCATION
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@3
@@2:	call	far ptr RESERVE_ENTRY
@@3:	pop	si
	pop	cx
	add	word ptr ds:[LOCATION_COUNTER], cx
	jb	@@5
@@4:	ret
@@5:	inc	word ptr ds:[LOCATION_COUNTER+2]
	je	@@6
	call	SEGMENT_IS_32
	jne	@@4
@@6:	jmp	short WARN_LOCATION_OVERFLOW
; LIST_LINE_LOCATION: the location counter (four or eight digits) into the listing line.
LIST_LINE_LOCATION:	call	SEGMENT_IS_32
	mov	cx, 2
	je	@@1
	shl	cx, 1
@@1:	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	push	si
	call	far ptr LIST_LOCATION
	mov	byte ptr ds:[LOCATION_LISTED], 0FFh
	pop	si
	ret
; LIST_EMITTED, LIST_CODE_BYTES: AX of the line's code bytes from BX into the listing's code
; field (with the mark of LIST_FIXUP_MARK).
LIST_EMITTED:	add	bx, EMITTED_BYTES
LIST_CODE_BYTES:	push	es
	push	si
	push	cx
	mov	cx, ax
	mov	si, bx
	mov	dl, byte ptr ds:[LIST_FIXUP_MARK]
	mov	byte ptr ds:[LIST_FIXUP_MARK], 0
	call	far ptr LIST_HEX_WITH_SUFFIX
	pop	cx
	pop	si
	pop	es
	ret
; SEGMENT_IS_32: zero flag clear when the current segment is a USE32 one (SEGMENT_USE32_FLAG);
; also clear inside a structure definition and when no segment is open, which so count as 32-bit
; (no 64K overflow, eight-digit listing location).
SEGMENT_IS_32:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	@@2
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@1
	jmp	SEGMENT_USE32_FLAG
@@1:	xor	al, al
	dec	al
@@2:	ret
; WARN_LOCATION_OVERFLOW: "Location counter overflow", when that warning is on.
WARN_LOCATION_OVERFLOW:	test	word ptr ds:[WARNING_FLAGS], WARNF_LCO
	je	@@1
	mov	cx, E_LOCATION_COUNTER_OVERFLOW+ERRF_WARNING
	jmp	ERROR_REPORT
@@1:	ret
; PASS_LIST_INIT, RECLAIM_PASS_BLOCK, PASS_NOTE_LINE, PASS_REPLAY_LIST, PASS_RUN, PASS_REPLAY_LINES,
; PASS_RESTORE_STATE, PASS_COMPARE_LOCATION, PASS_START, PASS_ENTRY_LOCATION, PASS_ENTRY_STATE,
; PASS_ENTRY_ALLOC, PASS_SAME_STATE, PASS_ENTRY_TAKE: the multi-pass (/m) machinery: the list at
; PASS_LIST_HEAD of source places and their location counters and states, noted in one pass and
; played back in the next (each entry through the routine PASS_LINE_ROUTINE); a location that
; differs from the last pass's is reported ("Instruction can be compacted with override" and the
; like).
PASS_LIST_INIT:	xor	ax, ax
	mov	word ptr ds:[PASS_LIST_HEAD], ax
	mov	word ptr ds:[PASS_TAIL_LINK], PASS_LIST_HEAD
	mov	word ptr ds:[PASS_TAIL_LINK+2], ds
	mov	word ptr ds:[PASS_LAST_STATE_ENTRY], ax
	mov	word ptr ds:[PASS_BLOCK_PARAS_LEFT], ax
	ret
RECLAIM_PASS_BLOCK:	mov	dx, word ptr ds:[PASS_BLOCK_PARAS_LEFT]
	and	dx, dx
	je	@@1
	mov	word ptr ds:[PASS_BLOCK_PARAS_LEFT], 0
	mov	ax, word ptr ds:[PASS_BLOCK_NEXT]
	call	far ptr FREE_BLOCK
	clc
	ret
@@1:	stc
	ret
PASS_NOTE_LINE:	call	PASS_SAME_STATE
	jb	@@1
	call	PASS_ENTRY_LOCATION
	jmp	short @@2
@@1:	call	PASS_ENTRY_STATE
@@2:	mov	ax, 0
	mov	word ptr ds:[PASS_TAIL_LINK], ax
	mov	word ptr ds:[PASS_TAIL_LINK+2], es
	ret
PASS_REPLAY_LIST:	cmp	word ptr ds:[PASS_LIST_HEAD], 0
	je	@@2
	mov	word ptr ds:[PASS_LINE_ROUTINE], si
	mov	word ptr ds:[PASS_STOP_ROUTINE], offset PASS_STOP_NONE
	call	PASS_START
	mov	cx, word ptr ds:[PASS_LIST_HEAD]
@@1:	jcxz	@@2
	mov	es, cx
	call	PASS_RESTORE_STATE
	push	es
	mov	cx, word ptr es:[PE_TEXT_LEN]
	mov	dl, ch
	and	cx, 1FFFh
	and	dl, 40h
	mov	ax, word ptr es:[PE_TEXT]
	call	RESTORE_LINE_TEXT
	mov	si, bx
	call	word ptr ds:[PASS_LINE_ROUTINE]
	pop	es
	call	PASS_COMPARE_LOCATION
	mov	cx, word ptr es:[PE_NEXT]
	jmp	@@1
; PASS_STOP_NONE: a PASS_STOP_ROUTINE that does nothing.
PASS_STOP_NONE	equ	$	; equ $, not a label, to keep the @@ scope
@@2:	ret
PASS_RUN:	mov	word ptr ds:[PASS_LINE_ROUTINE], si
	mov	word ptr ds:[PASS_STOP_ROUTINE], di
	xor	ax, ax
	mov	cx, ax
	mov	di, ax
	call	far ptr FAR_SET_SOURCE
	call	PASS_START
	xor	ax, ax
	mov	word ptr ds:[PASS_LAST_STATE_ENTRY], ax
	mov	word ptr ds:[PASS_TAIL_LINK], PASS_LIST_HEAD
	mov	word ptr ds:[PASS_TAIL_LINK+2], ds
@@1:	call	READ_SOURCE_LINE
@@2:	les	bx, dword ptr ds:[PASS_TAIL_LINK]
	mov	cx, word ptr es:[bx]
	jcxz	@@3
	mov	es, cx
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	dx, word ptr ds:[LINE_SOURCE]
	test	byte ptr es:[PE_FLAGS], 80h
	je	@@8
	mov	cx, word ptr es:[PE_LINE]
	mov	di, word ptr ds:[PASS_STATE_LINE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	je	@@10
	jb	@@3
	mov	dx, 1
	jmp	short @@9
@@3:	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr ds:[LINE_START_LOCATION], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr ds:[LINE_START_LOCATION+2], ax
	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]
	mov	word ptr ds:[LINE_START_ANON_LABEL], ax
	call	word ptr ds:[PASS_LINE_ROUTINE]
	test	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	je	@@6
	call	PASS_SAME_STATE
	jb	@@4
	call	PASS_ENTRY_LOCATION
	jmp	short @@5
@@4:	call	PASS_ENTRY_STATE
@@5:	mov	ax, 0
	mov	word ptr ds:[PASS_TAIL_LINK], ax
	mov	word ptr ds:[PASS_TAIL_LINK+2], es
@@6:	call	word ptr ds:[PASS_STOP_ROUTINE]
	je	@@1
@@7:	jmp	CHECK_OPEN_BLOCKS
@@8:	mov	cx, word ptr es:[PE_LINE]
	mov	di, word ptr es:[PE_SOURCE]
	mov	word ptr ds:[PASS_STATE_LINE], di
	call	far ptr COMPARE_SOURCE_POSITIONS
	je	@@10
	jb	@@3
	mov	dx, 2
@@9:	call	PASS_ENTRY_TAKE
	jmp	@@2
@@10:	mov	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr ds:[LINE_START_LOCATION], ax
	push	ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr ds:[LINE_START_LOCATION+2], ax
	push	ax
	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]
	mov	word ptr ds:[LINE_START_ANON_LABEL], ax
	push	es
	call	word ptr ds:[PASS_LINE_ROUTINE]
	pop	es
	test	byte ptr es:[PE_FLAGS], 20h
	jne	@@12
	pop	word ptr ds:[LOCATION_COUNTER+2]
	pop	word ptr ds:[LOCATION_COUNTER]
	test	byte ptr es:[PE_FLAGS], 80h
	je	@@14
	mov	ax, word ptr es:[PE_LENGTH]
	add	word ptr ds:[LOCATION_COUNTER], ax
	adc	word ptr ds:[LOCATION_COUNTER+2], 0
@@11:	push	es
	call	PASS_SAME_STATE
	pop	es
	jb	@@13
	mov	word ptr es:[PE_LENGTH], dx
	mov	ax, word ptr ds:[LINE_START_LOCATION]
	mov	word ptr es:[PE_LOC], ax
	mov	ax, word ptr ds:[LINE_START_LOCATION+2]
	mov	word ptr es:[PE_LOC+2], ax
	mov	ax, word ptr ds:[LOCAL_SCOPE_PROC]
	mov	word ptr es:[PE_SCOPE], ax
	jmp	short @@16
@@12:	pop	ax
	pop	ax
	test	byte ptr es:[PE_FLAGS], 80h
	jne	@@11
	jmp	short @@15
@@13:	call	PASS_ENTRY_TAKE
	call	PASS_ENTRY_STATE
	jmp	short @@16
@@14:	mov	ax, word ptr es:[PE_LOC]
	sub	ax, word ptr es:[PE_START]
	mov	cx, word ptr es:[PE_LOC+2]
	sbb	cx, word ptr es:[PE_START+2]
	add	word ptr ds:[LOCATION_COUNTER], ax
	adc	word ptr ds:[LOCATION_COUNTER+2], cx
@@15:	mov	cx, 0Dh
	mov	di, 6
	mov	si, SOURCE_LINE_NUMBER
	rep movsw
	mov	word ptr ds:[PASS_LAST_STATE_ENTRY], es
@@16:	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0
	push	es
	call	TRIM_DATA_AT_LOCATION
	call	word ptr ds:[PASS_STOP_ROUTINE]
	pop	es
	jne	@@17
	mov	ax, 0
	mov	word ptr ds:[PASS_TAIL_LINK], ax
	mov	word ptr ds:[PASS_TAIL_LINK+2], es
	jmp	@@1
@@17:	jmp	@@7
; PASS_REPLAY_LINES: a pass replaying the multi-pass list: each source line whose entry matches has
; its saved state
; restored, is assembled by [PASS_LINE_ROUTINE] and its location checked; others assembled plainly.
PASS_REPLAY_LINES:	mov	word ptr ds:[PASS_LINE_ROUTINE], si
	mov	word ptr ds:[PASS_STOP_ROUTINE], di
	xor	ax, ax
	mov	cx, ax
	mov	di, ax
	call	far ptr FAR_SET_SOURCE
	call	PASS_START
	mov	ax, word ptr ds:[PASS_LIST_HEAD]
	mov	word ptr ds:[PASS_TAIL_LINK], ax
@@1:	call	READ_SOURCE_LINE
	mov	cx, word ptr ds:[PASS_TAIL_LINK]
	jcxz	@@4
	mov	es, cx
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	test	byte ptr es:[PE_FLAGS], 80h
	je	@@2
	cmp	ax, word ptr es:[PE_LINE]
	jne	@@4
	mov	ax, word ptr ds:[LINE_SOURCE]
	cmp	ax, word ptr ds:[PASS_STATE_LINE]
	jne	@@4
	jmp	short @@3
@@2:	cmp	ax, word ptr es:[PE_LINE]
	jne	@@4
	mov	ax, word ptr ds:[LINE_SOURCE]
	cmp	ax, word ptr es:[PE_SOURCE]
	jne	@@4
	mov	word ptr ds:[PASS_STATE_LINE], ax
@@3:	push	word ptr ds:[LOCATION_COUNTER]
	push	word ptr ds:[LOCATION_COUNTER+2]
	push	si
	call	PASS_RESTORE_STATE
	pop	si
	pop	word ptr ds:[LOCATION_COUNTER+2]
	pop	word ptr ds:[LOCATION_COUNTER]
	push	es
	call	word ptr ds:[PASS_LINE_ROUTINE]
	pop	es
	call	PASS_COMPARE_LOCATION
	mov	ax, word ptr es:[PE_NEXT]
	mov	word ptr ds:[PASS_TAIL_LINK], ax
	je	@@1
	jmp	short @@5
@@4:	call	word ptr ds:[PASS_LINE_ROUTINE]
	call	word ptr ds:[PASS_STOP_ROUTINE]
	je	@@1
@@5:	jmp	CHECK_OPEN_BLOCKS
; PASS_RESTORE_STATE: the state saved in the pass list entry ES restored: a location entry's
; location, line and
; scope, or a state entry's full copy at SOURCE_LINE_NUMBER; PASS_EXPECTED_LOCATION set.
PASS_RESTORE_STATE:	mov	bx, si
	test	byte ptr es:[PE_FLAGS], 80h
	je	@@1
	mov	ax, word ptr es:[PE_SCOPE]
	mov	word ptr ds:[LOCAL_SCOPE_PROC], ax
	mov	ax, word ptr es:[PE_LINE]
	mov	word ptr ds:[SOURCE_LINE_NUMBER], ax
	mov	ax, word ptr es:[PE_LOC]
	mov	cx, word ptr es:[PE_LOC+2]
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	word ptr ds:[LOCATION_COUNTER+2], cx
	mov	word ptr ds:[LINE_START_LOCATION], ax
	mov	word ptr ds:[LINE_START_LOCATION+2], cx
	add	ax, word ptr es:[PE_LENGTH]
	adc	cx, 0
	mov	word ptr ds:[PASS_EXPECTED_LOCATION], ax
	mov	word ptr ds:[PASS_EXPECTED_LOCATION+2], cx
	ret
@@1:	push	es
	pop	ds
	push	ss
	pop	es
	mov	si, 6
	mov	di, SOURCE_LINE_NUMBER
	mov	cx, 0Dh
	rep movsw
	push	ds
	push	ss
	pop	ds
	call	SELECT_DISPATCHER
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@2
	mov	es, ax
	call	SYMBOL_OBJ_ITEM
@@2:	pop	es
	mov	word ptr ds:[CURRENT_DATA_LIST], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr ds:[PASS_EXPECTED_LOCATION], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr ds:[PASS_EXPECTED_LOCATION+2], ax
	mov	ax, word ptr ds:[LINE_START_LOCATION]
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	ax, word ptr ds:[LINE_START_LOCATION+2]
	mov	word ptr ds:[LOCATION_COUNTER+2], ax
	mov	ax, word ptr ds:[LINE_START_ANON_LABEL]
	mov	word ptr ds:[ANON_LABEL_COUNTER], ax
	ret
; PASS_COMPARE_LOCATION: the location counter checked against PASS_EXPECTED_LOCATION. A shorter
; line: while passes remain (PASSES_LEFT) and not in a PASSF_SECOND pass, its pass list entry is
; shortened and LOCATION_CHANGED set (another pass), and the line padded with NOPs; in a
; PASSF_SECOND pass with passes left, nothing more when EMIT_PENDING_PROLOG says assembly stops;
; otherwise "Instruction can be compacted with override" when that warning is on, then the NOP
; padding. A longer one is set back to the expected location; while passes remain and not in a
; PASSF_SECOND pass only its entry is adjusted (LOCATION_CHANGED), else "Forward reference needs
; override". Then [PASS_STOP_ROUTINE].
PASS_COMPARE_LOCATION:	mov	ax, word ptr ds:[PASS_EXPECTED_LOCATION]
	mov	dx, word ptr ds:[PASS_EXPECTED_LOCATION+2]
	mov	bx, ax
	mov	cx, dx
	sub	ax, word ptr ds:[LOCATION_COUNTER]
	sbb	dx, word ptr ds:[LOCATION_COUNTER+2]
	jb	@@6
	and	ax, ax
	je	@@5
	cmp	word ptr ds:[PASSES_LEFT], 0
	je	@@2
	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	jne	@@1
	call	@@8
	jmp	short @@3
@@1:	push	ax
	call	EMIT_PENDING_PROLOG
	pop	ax
	jne	@@5
@@2:	test	word ptr ds:[WARNING_FLAGS], WARNF_ICG
	je	@@3
	mov	cx, E_CAN_BE_COMPACTED+ERRF_WARNING
	call	ERROR_REPORT
@@3:	mov	cx, ax
	push	es
	call	CLEAR_EMITTED
@@4:	mov	al, 90h
	call	EMIT_BYTE
	loop	@@4
	call	FLUSH_EMITTED
	pop	es
@@5:	push	es
	call	word ptr ds:[PASS_STOP_ROUTINE]
	pop	es
	ret
@@6:	mov	word ptr ds:[LOCATION_COUNTER], bx
	mov	word ptr ds:[LOCATION_COUNTER+2], cx
	cmp	word ptr ds:[PASSES_LEFT], 0
	je	@@7
	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	jne	@@7
	call	@@8
	jmp	@@5
@@7:	mov	cx, E_FORWARD_REF_NEEDS_OVERRIDE
	call	ERROR_REPORT
	jmp	@@5
@@8:	mov	byte ptr ds:[LOCATION_CHANGED], 0FFh
	test	byte ptr es:[PE_FLAGS], 80h
	je	@@9
	sub	word ptr es:[PE_LENGTH], ax
	ret
@@9:	sub	word ptr es:[PE_LOC], ax
	sbb	word ptr es:[PE_LOC+2], dx
	ret
; PASS_START: a pass begins: pending lists freed, emission reset, and the mode, warning and listing
; flags
; set back to their starting values (TITLE_LENGTH kept).
PASS_START:	push	word ptr ds:[TITLE_LENGTH]
	call	FREE_PENDING_LISTS
	call	PASS_STATE_INIT
	pop	word ptr ds:[TITLE_LENGTH]
	mov	ax, word ptr ds:[START_PROCESSOR_FLAGS]
	mov	word ptr ds:[MODE_FLAGS], ax
	call	SELECT_DISPATCHER
	mov	ax, word ptr ds:[START_WARNING_FLAGS]
	mov	word ptr ds:[WARNING_FLAGS], ax
	mov	ax, word ptr ds:[START_LIST_FLAGS]
	mov	word ptr ds:[LISTING_FLAGS], ax
	ret
; PASS_ENTRY_LOCATION: a one-paragraph pass list entry for the line: its start location, length DX,
; line number
; and LOCAL_SCOPE_PROC (flag 80h at +5).
PASS_ENTRY_LOCATION:	mov	bp, 1
	push	dx
	call	PASS_ENTRY_ALLOC
	pop	dx
	or	byte ptr es:[PE_FLAGS], 80h
	mov	word ptr es:[PE_LENGTH], dx
	mov	ax, word ptr ds:[LINE_START_LOCATION]
	mov	word ptr es:[PE_LOC], ax
	mov	ax, word ptr ds:[LINE_START_LOCATION+2]
	mov	word ptr es:[PE_LOC+2], ax
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	word ptr es:[PE_LINE], ax
	mov	ax, word ptr ds:[LOCAL_SCOPE_PROC]
	mov	word ptr es:[PE_SCOPE], ax
	ret
; PASS_ENTRY_STATE: a two-paragraph pass list entry holding a copy of the 0Dh words of state at
; SOURCE_LINE_NUMBER;
; it becomes PASS_LAST_STATE_ENTRY.
PASS_ENTRY_STATE:	mov	bp, 2
	call	PASS_ENTRY_ALLOC
	mov	cx, 0Dh
	mov	di, 6
	mov	si, SOURCE_LINE_NUMBER
	rep movsw
	mov	word ptr ds:[PASS_LAST_STATE_ENTRY], es
	ret
; PASS_ENTRY_ALLOC: ES = a new pass list entry of BP paragraphs (a new 100h-paragraph block when
; short), the line's
; text saved (SAVE_LINE_TEXT) and the entry chained at [PASS_TAIL_LINK].
PASS_ENTRY_ALLOC:	cmp	word ptr ds:[PASS_BLOCK_PARAS_LEFT], bp
	jae	@@2
	mov	dx, word ptr ds:[PASS_BLOCK_PARAS_LEFT]
	and	dx, dx
	je	@@1
	mov	ax, word ptr ds:[PASS_BLOCK_NEXT]
	call	far ptr FREE_BLOCK
	mov	word ptr ds:[PASS_BLOCK_PARAS_LEFT], 0
@@1:	mov	cx, 100h
	mov	ax, bp
	call	far ptr ALLOC_BLOCK
	mov	word ptr ds:[PASS_BLOCK_PARAS_LEFT], cx
	mov	word ptr ds:[PASS_BLOCK_NEXT], ax
@@2:	mov	es, word ptr ds:[PASS_BLOCK_NEXT]
	add	word ptr ds:[PASS_BLOCK_NEXT], bp
	sub	word ptr ds:[PASS_BLOCK_PARAS_LEFT], bp
	test	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_KEEP_TEXT
	mov	ax, 4000h
	jne	@@3
	xor	ax, ax
@@3:	push	ax
	push	es
	call	SAVE_LINE_TEXT
	pop	es
	mov	word ptr es:[PE_TEXT], ax
	pop	ax
	test	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_HAS_CODE
	je	@@4
	or	ah, 20h
@@4:	or	ax, cx
	mov	word ptr es:[PE_TEXT_LEN], ax
	mov	ax, es
	push	es
	les	bx, dword ptr ds:[PASS_TAIL_LINK]
	xchg	word ptr es:[bx], ax
	pop	es
	mov	word ptr es:[PE_NEXT], ax
	ret
; PASS_SAME_STATE: carry clear when the assembly state words at LINE_SOURCE (7 words: source
; block, mode flags, segment, local prefix, warnings, anonymous label count, radix and model) are
; the same as in the copy PASS_LAST_STATE_ENTRY holds, and the line's code length (the location
; counter less LINE_START_LOCATION) fits in a word; DX = that length. Carry set (a full state
; entry needed) otherwise or with no state entry yet.
PASS_SAME_STATE:	mov	cx, word ptr ds:[PASS_LAST_STATE_ENTRY]
	jcxz	@@1
	mov	es, cx
	mov	si, LINE_SOURCE
	mov	cx, 7
	mov	di, 12h
	repe cmpsw
	jne	@@1
	mov	dx, word ptr ds:[LOCATION_COUNTER]
	sub	dx, word ptr ds:[LINE_START_LOCATION]
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	sbb	ax, word ptr ds:[LINE_START_LOCATION+2]
	jne	@@1
	ret
@@1:	stc
	ret
; PASS_ENTRY_TAKE: the pass list entry ES unchained at [PASS_TAIL_LINK], its saved line text and its
; block freed.
PASS_ENTRY_TAKE:	mov	ax, word ptr es:[PE_NEXT]
	push	es
	les	bx, dword ptr ds:[PASS_TAIL_LINK]
	xchg	word ptr es:[bx], ax
	pop	es
	push	ax
	push	dx
	mov	ax, word ptr es:[PE_TEXT]
	mov	dx, word ptr es:[PE_TEXT_LEN]
	and	dx, 1FFFh
	call	far ptr FREE_HANDLE
	pop	dx
	pop	ax
	call	far ptr FREE_BLOCK
	ret
; HOOK_DIVIDE, UNHOOK_DIVIDE: take over the divide-overflow interrupt (0) while assembling,
; and give it back.
HOOK_DIVIDE:	mov	ax, FN_GET_VECTOR*256
	int	21h
	mov	word ptr ds:[OLD_DIVIDE_VECTOR], bx
	mov	word ptr ds:[OLD_DIVIDE_VECTOR+2], es
	push	ds
	push	cs
	pop	ds
	mov	dx, offset DIVIDE_OVERFLOW
	mov	ax, FN_SET_VECTOR*256
	int	21h
	pop	ds
	ret
UNHOOK_DIVIDE:	push	ds
	mov	dx, word ptr ds:[OLD_DIVIDE_VECTOR]
	mov	ds, word ptr ds:[OLD_DIVIDE_VECTOR+2]
	mov	ax, FN_SET_VECTOR*256
	int	21h
	pop	ds
	ret
; NUMBER_VALUE_TBYTE, NUMBER_VALUE_QWORD, NUMBER_VALUE_PWORD: the number (or quoted characters) at
; ES:DI, CX long, as a 5-, 4- or 3-word value at NUMBER_BUFFER (DT, DQ, DF), AH its sign
; (NUMBER_NEGATIVE), BX = NUMBER_BUFFER: by its suffix B, Q or O, D, H, or for DT and DQ R (a hex
; real of exactly 20 or 16 digits, one more with a leading 0: CHECK_HEX_LENGTH_LONG); without a
; suffix a real when it has a "." (DT, DQ), else decimal whatever the radix (for DT a packed
; decimal, PARSE_PACKED_DECIMAL).
NUMBER_VALUE_TBYTE:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah
	mov	dx, 5
	mov	al, byte ptr es:[di]
	cmp	al, '0'
	jb	@@1
	cmp	al, '9'+1
	jb	@@2
@@1:	call	QUOTED_VALUE_LONG
	jmp	short @@10
@@2:	add	di, cx
	mov	al, byte ptr es:[di-1]
	sub	di, cx
	dec	cx
	cmp	al, 'B'
	jne	@@3
	call	PARSE_BINARY_LONG
	jmp	short @@10
@@3:	cmp	al, 'Q'
	je	@@4
	cmp	al, 'O'
	jne	@@5
@@4:	call	PARSE_OCTAL_LONG
	jmp	short @@10
@@5:	cmp	al, 'D'
	jne	@@6
	call	PARSE_DECIMAL_LONG
	jmp	short @@10
@@6:	cmp	al, 'H'
	jne	@@7
	call	PARSE_HEX_LONG
	jmp	short @@10
@@7:	cmp	al, 'R'
	jne	@@8
	mov	bl, 14h
	call	CHECK_HEX_LENGTH_LONG
	jmp	short @@10
@@8:	inc	cx
	call	FIND_DOT
	jne	@@9
	call	PARSE_REAL
	jmp	short @@10
@@9:	call	PARSE_PACKED_DECIMAL
@@10:	mov	bx, NUMBER_BUFFER
	ret
NUMBER_VALUE_QWORD:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah
	mov	dx, 4
	mov	al, byte ptr es:[di]
	cmp	al, '0'
	jb	@@1
	cmp	al, '9'+1
	jb	@@2
@@1:	call	QUOTED_VALUE_LONG
	jmp	short @@10
@@2:	add	di, cx
	mov	al, byte ptr es:[di-1]
	sub	di, cx
	dec	cx
	cmp	al, 'B'
	jne	@@3
	call	PARSE_BINARY_LONG
	jmp	short @@10
@@3:	cmp	al, 'Q'
	je	@@4
	cmp	al, 'O'
	jne	@@5
@@4:	call	PARSE_OCTAL_LONG
	jmp	short @@10
@@5:	cmp	al, 'D'
	jne	@@7
@@6:	call	PARSE_DECIMAL_LONG
	jmp	short @@10
@@7:	cmp	al, 'H'
	jne	@@8
	call	PARSE_HEX_LONG
	jmp	short @@10
@@8:	cmp	al, 'R'
	jne	@@9
	mov	bl, 10h
	call	CHECK_HEX_LENGTH_LONG
	jmp	short @@10
@@9:	inc	cx
	call	FIND_DOT
	jne	@@6
	call	REAL_TO_DOUBLE
@@10:	mov	bx, NUMBER_BUFFER
	ret
; NUMBER_VALUE_PWORD: the number (or quoted characters) at ES:DI, CX long, as a 3-word value at
; NUMBER_BUFFER by its suffix
; (B, Q or O, D, H; otherwise decimal); AH its sign; BX = NUMBER_BUFFER.
NUMBER_VALUE_PWORD:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah
	mov	dx, 3
	mov	al, byte ptr es:[di]
	cmp	al, '0'
	jb	@@1
	cmp	al, '9'+1
	jb	@@2
@@1:	call	QUOTED_VALUE_LONG
	jmp	short @@9
@@2:	add	di, cx
	mov	al, byte ptr es:[di-1]
	sub	di, cx
	dec	cx
	cmp	al, 'B'
	jne	@@3
	call	PARSE_BINARY_LONG
	jmp	short @@9
@@3:	cmp	al, 'Q'
	je	@@4
	cmp	al, 'O'
	jne	@@5
@@4:	call	PARSE_OCTAL_LONG
	jmp	short @@9
@@5:	cmp	al, 'D'
	jne	@@7
@@6:	call	PARSE_DECIMAL_LONG
	jmp	short @@9
@@7:	cmp	al, 'H'
	jne	@@8
	call	PARSE_HEX_LONG
	jmp	short @@9
@@8:	inc	cx
	jmp	@@6
@@9:	mov	bx, NUMBER_BUFFER
	ret
; NUMBER_VALUE_DWORD: the same as a two-word value (DD).
NUMBER_VALUE_DWORD:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah
	mov	al, byte ptr es:[di]
	cmp	al, '0'
	jb	@@1
	cmp	al, '9'+1
	jb	@@2
@@1:	call	QUOTED_VALUE
	jmp	short @@10
@@2:	add	di, cx
	mov	al, byte ptr es:[di-1]
	sub	di, cx
	dec	cx
	cmp	al, 'B'
	jne	@@3
	call	PARSE_BINARY
	jmp	short @@10
@@3:	cmp	al, 'Q'
	je	@@4
	cmp	al, 'O'
	jne	@@5
@@4:	call	PARSE_OCTAL
	jmp	short @@10
@@5:	cmp	al, 'D'
	jne	@@7
@@6:	call	PARSE_DECIMAL
	jmp	short @@10
@@7:	cmp	al, 'H'
	jne	@@8
	call	PARSE_HEX
	jmp	short @@10
@@8:	cmp	al, 'R'
	jne	@@9
	call	CHECK_HEX_LENGTH
	jmp	short @@10
@@9:	inc	cx
	call	FIND_DOT
	jne	@@6
	call	REAL_TO_FLOAT
@@10:	mov	bx, NUMBER_BUFFER
	ret
; NUMBER_VALUE_BUFFER: the number at ES:DI parsed into the buffer at NUMBER_BUFFER; BX its address.
NUMBER_VALUE_BUFFER:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah
	mov	al, byte ptr es:[di]
	cmp	al, '0'
	jb	@@1
	cmp	al, '9'+1
	jb	@@2
@@1:	call	QUOTED_VALUE
	jmp	short @@3
@@2:	call	PARSE_RADIX_SUFFIX
@@3:	mov	bx, NUMBER_BUFFER
	ret
; NUMBER_VALUE: the number (or quoted characters) at ES:DI, CX long, as DB bytes at NUMBER_BUFFER
; (BX = NUMBER_BUFFER), AH its sign: a number (PARSE_RADIX_SUFFIX, by its suffix or the radix) must
; fit a byte, else "Value out of range", CX = 1; quoted characters give CX = their count (one is
; range checked like a number).
NUMBER_VALUE:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah
	mov	al, byte ptr es:[di]
	cmp	al, '0'
	jb	@@1
	cmp	al, '9'+1
	jb	@@2
@@1:	call	QUOTED_STRING_VALUE
	cmp	cx, 1
	je	@@3
	jmp	short @@5
@@2:	call	PARSE_RADIX_SUFFIX
	mov	cx, 1
@@3:	mov	al, byte ptr ds:[NUMBER_BUFFER+4]
	cbw
	cmp	ax, word ptr ds:[NUMBER_BUFFER+2]
	jne	@@4
	cmp	al, byte ptr ds:[NUMBER_BUFFER+1]
	je	@@5
@@4:	push	cx
	call	NUMBER_RANGE_ERROR_LONG
	pop	cx
@@5:	mov	bx, NUMBER_BUFFER
	ret
; APPEND_STRING: add the CX characters at ES:DI to the string being built at STRING_VALUE (BX long
; so far); past 256 it is "String too long".
APPEND_STRING:	mov	ax, bx
	add	bx, STRING_VALUE
	add	ax, cx
	cmp	ax, 100h
	jb	@@1
	push	bx
	mov	cx, E_STRING_TOO_LONG
	call	ERROR_REPORT
	pop	bx
	jmp	short @@3
@@1:	jcxz	@@3
@@2:	mov	al, byte ptr es:[di]
	mov	byte ptr [bx], al
	inc	bx
	inc	di
	loop	@@2
@@3:	mov	cx, bx
	mov	bx, STRING_VALUE
	sub	cx, bx
	ret
; SIGNED_DIV: DX:AX divided by DI:CX, signs BH and BL taken off and the quotient negated when they
; differ;
; BX = NUMBER_BUFFER holding it.
SIGNED_DIV:	and	bh, bh
	je	@@1
	not	ax
	not	dx
	add	ax, 1
	adc	dx, 0
	and	bl, bl
	je	@@2
	not	cx
	not	di
	add	cx, 1
	adc	di, 0
	jmp	short @@3
@@1:	and	bl, bl
	je	@@3
	not	cx
	not	di
	add	cx, 1
	adc	di, 0
@@2:	call	@@3
	push	bx
	call	NEGATE_NUMBER
	pop	bx
	ret
@@3:	call	DIVIDE_CHECKED
	mov	word ptr ds:[NUMBER_BUFFER], ax
	xor	dx, dx
	mov	word ptr ds:[NUMBER_BUFFER+2], dx
	mov	byte ptr ds:[NUMBER_BUFFER+4], dl
	mov	bx, NUMBER_BUFFER
	ret
; SIGNED_MOD: DX:AX modulo DI:CX, signs BH and BL taken off and the remainder negated when they
; differ;
; BX = NUMBER_BUFFER holding it.
SIGNED_MOD:	and	bh, bh
	je	@@1
	not	ax
	not	dx
	add	ax, 1
	adc	dx, 0
	and	bl, bl
	je	@@2
	not	cx
	not	di
	add	cx, 1
	adc	di, 0
	jmp	short @@3
@@1:	and	bl, bl
	je	@@3
	not	cx
	not	di
	add	cx, 1
	adc	di, 0
@@2:	call	@@3
	push	bx
	call	NEGATE_NUMBER
	pop	bx
	ret
@@3:	call	DIVIDE_CHECKED
	mov	ax, dx
	mov	word ptr ds:[NUMBER_BUFFER], ax
	xor	dx, dx
	mov	word ptr ds:[NUMBER_BUFFER+2], dx
	mov	byte ptr ds:[NUMBER_BUFFER+4], dl
	mov	bx, NUMBER_BUFFER
	ret
; SIGNED_MUL, SIGNED_DIV, SIGNED_MOD: DX:AX by DI:CX, the signs (BH, BL) taken off first and put
; back after; a 32-bit product's overflow is reported.
SIGNED_MUL:	and	bh, bh
	je	@@1
	not	ax
	not	dx
	add	ax, 1
	adc	dx, 0
	and	bl, bl
	je	@@2
	not	cx
	not	di
	add	cx, 1
	adc	di, 0
	jmp	short MUL_CHECKED
@@1:	and	bl, bl
	je	MUL_CHECKED
	not	cx
	not	di
	add	cx, 1
	adc	di, 0
@@2:	call	MUL_CHECKED
	push	bx
	call	NEGATE_NUMBER
	pop	bx
	ret
; MUL_CHECKED: DX:AX times DI:CX into the number at NUMBER_BUFFER (MUL_32), BX = NUMBER_BUFFER;
; "Value out of range" (NUMBER_RANGE_ERROR_LONG) past 32 bits.
MUL_CHECKED:	push	si
	mov	si, cx
	mov	bx, ax
	mov	cx, dx
	call	MUL_32
	jae	@@1
	call	NUMBER_RANGE_ERROR_LONG
@@1:	mov	bx, NUMBER_BUFFER
	pop	si
	ret
; MUL_32_RESULT: MUL_32, then CX:BX = the product; when it does not fit 32 bits, CX:BX = 0 and carry
; set.
MUL_32_RESULT:	call	MUL_32
	jb	@@1
	mov	bx, word ptr ds:[NUMBER_BUFFER]
	mov	cx, word ptr ds:[NUMBER_BUFFER+2]
	ret
@@1:	xor	bx, bx
	xor	cx, cx
	stc
	ret
; PUT_HEX_WORD: AX in four hex digits at ES:DI.
PUT_HEX_WORD:	push	ax
	mov	al, ah
	call	@@1
	pop	ax
@@1:	mov	ah, al
	mov	cl, 4
	shr	al, cl
	call	@@2
	mov	al, ah
	and	al, 0Fh
@@2:	cmp	al, 0Ah
	jae	@@3
	add	al, '0'
	stosb
	ret
@@3:	add	al, 'A'-10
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
; COPY_STRING_NO_END: copy the zero-ended string at SI to DI, without the zero.
COPY_STRING_NO_END:	lodsb
	and	al, al
	je	@@1
	stosb
	jmp	COPY_STRING_NO_END
@@1:	ret
; MUL_32, MUL_32_RESULT: CX:BX times DI:SI into NUMBER_BUFFER (carry when it does not fit 32 bits).
MUL_32:	mov	ax, bx
	mul	si
	mov	word ptr ds:[NUMBER_BUFFER], ax
	mov	word ptr ds:[NUMBER_BUFFER+2], dx
	mov	byte ptr ds:[NUMBER_BUFFER+4], 0
	jcxz	@@2
	and	di, di
	je	@@3
@@1:	stc
	ret
@@2:	mov	ax, bx
	mul	di
	add	word ptr ds:[NUMBER_BUFFER+2], ax
	adc	dx, 0
	and	dx, dx
	jne	@@1
	ret
@@3:	mov	ax, cx
	mul	si
	add	word ptr ds:[NUMBER_BUFFER+2], ax
	adc	dx, 0
	and	dx, dx
	jne	@@1
	ret
; PARSE_RADIX_SUFFIX: a number by its last character: B binary, Q or O octal, D decimal, H hex;
; otherwise the current radix.
PARSE_RADIX_SUFFIX:	add	di, cx
	mov	al, byte ptr es:[di-1]
	sub	di, cx
	dec	cx
	cmp	al, 'B'
	jne	@@2
@@1:	call	PARSE_BINARY
	jmp	short @@10
@@2:	cmp	al, 'Q'
	je	@@3
	cmp	al, 'O'
	jne	@@4
@@3:	call	PARSE_OCTAL
	jmp	short @@10
@@4:	cmp	al, 'D'
	jne	@@6
@@5:	call	PARSE_DECIMAL
	jmp	short @@10
@@6:	cmp	al, 'H'
	jne	@@8
@@7:	call	PARSE_HEX
	jmp	short @@10
@@8:	cmp	al, 'R'
	jne	@@9
	call	NUMBER_ILLEGAL_LONG
	jmp	short @@10
@@9:	inc	cx
	mov	al, byte ptr ds:[RADIX_AND_STACK_FLAGS]
	and	al, RSF_RADIX
	je	@@5
	inc	al
	cmp	al, 2
	je	@@1
	cmp	al, 8
	je	@@3
	cmp	al, 10h
	je	@@7
	jmp	@@5
@@10:	ret
; CHECK_HEX_LENGTH_LONG, CHECK_HEX_LENGTH: a hex real (R suffix) must have exactly BL digits (one
; more with a leading 0; CHECK_HEX_LENGTH: 8), else "Illegal number"; then parsed as hex
; (PARSE_HEX_LONG, PARSE_HEX).
CHECK_HEX_LENGTH_LONG:	mov	al, byte ptr es:[di]
	cmp	al, '0'
	jne	@@1
	inc	bl
@@1:	cmp	cl, bl
	jne	PARSE_HEX_LONG_TO_NUMBER_ILLEGAL
; PARSE_HEX_LONG: the CX hex digits at ES:DI into the DX-word number at NUMBER_BUFFER, negated for a
; minus; "Illegal number" for a bad digit, "Value out of range" on overflow.
PARSE_HEX_LONG:	mov	bx, NUMBER_BUFFER
	call	CLEAR_MULTIWORD
@@1:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	PARSE_HEX_LONG_TO_NUMBER_ILLEGAL
	cmp	al, 0Ah
	jb	@@2
	add	al, '0'
	sub	al, 'A'
	jb	PARSE_HEX_LONG_TO_NUMBER_ILLEGAL
	add	al, 0Ah
	cmp	al, 10h
	jae	PARSE_HEX_LONG_TO_NUMBER_ILLEGAL
@@2:	mov	bx, NUMBER_BUFFER
	call	SHL_MULTIWORD
	jb	@@3
	call	SHL_MULTIWORD
	jb	@@3
	call	SHL_MULTIWORD
	jb	@@3
	call	SHL_MULTIWORD
	jb	@@3
	add	byte ptr ds:[NUMBER_BUFFER], al
	inc	di
	loop	@@1
	jmp	NEGATE_MULTIWORD
@@3:	jmp	NUMBER_RANGE_ERROR
; PARSE_HEX_LONG_TO_NUMBER_ILLEGAL: go on at NUMBER_ILLEGAL: a jump island placed after
; PARSE_HEX_LONG.
PARSE_HEX_LONG_TO_NUMBER_ILLEGAL:	jmp	NUMBER_ILLEGAL
; PARSE_DECIMAL_LONG: the CX decimal digits at ES:DI into the DX-word number at NUMBER_BUFFER,
; negated for a minus;
; "Illegal number" for a bad digit, "Value out of range" on overflow.
PARSE_DECIMAL_LONG:	mov	bx, NUMBER_BUFFER
	call	CLEAR_MULTIWORD
@@1:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	PARSE_DECIMAL_LONG_TO_NUMBER_ILLEGAL
	cmp	al, 0Ah
	jae	PARSE_DECIMAL_LONG_TO_NUMBER_ILLEGAL
	push	ax
	mov	bx, NUMBER_BUFFER
	mov	ax, NUMBER_COPY
	call	COPY_MULTIWORD
	call	SHL_MULTIWORD
	jb	PARSE_DECIMAL_RANGE_POP
	call	SHL_MULTIWORD
	jb	PARSE_DECIMAL_RANGE_POP
	mov	ax, bx
	mov	bx, NUMBER_COPY
	call	ADD_MULTIWORD
	jb	PARSE_DECIMAL_RANGE_POP
	mov	bx, NUMBER_BUFFER
	call	SHL_MULTIWORD
	jb	PARSE_DECIMAL_RANGE_POP
	pop	ax
	mov	bx, NUMBER_BUFFER
	call	ADD_BYTE_MULTIWORD
	jb	PARSE_DECIMAL_LONG_TO_NUMBER_RANGE_ERROR
	inc	di
	loop	@@1
; PARSE_DECIMAL_LONG_TO_NEGATE_MULTIWORD: go on at NEGATE_MULTIWORD: a jump island placed after
; PARSE_DECIMAL_LONG.
PARSE_DECIMAL_LONG_TO_NEGATE_MULTIWORD:	jmp	NEGATE_MULTIWORD
; PARSE_DECIMAL_RANGE_POP: a word popped, then "Value out of range".
PARSE_DECIMAL_RANGE_POP:	pop	ax
; PARSE_DECIMAL_LONG_TO_NUMBER_RANGE_ERROR: go on at NUMBER_RANGE_ERROR: a jump island placed after
; PARSE_DECIMAL_LONG_TO_NEGATE_MULTIWORD.
PARSE_DECIMAL_LONG_TO_NUMBER_RANGE_ERROR:	jmp	NUMBER_RANGE_ERROR
; PARSE_DECIMAL_LONG_TO_NUMBER_ILLEGAL: go on at NUMBER_ILLEGAL: a jump island placed after
; PARSE_DECIMAL_LONG_TO_NEGATE_MULTIWORD.
PARSE_DECIMAL_LONG_TO_NUMBER_ILLEGAL:	jmp	NUMBER_ILLEGAL
; PARSE_PACKED_DECIMAL: the CX decimal digits at ES:DI as a packed decimal (one digit per four
; bits) in the DX-word number at NUMBER_BUFFER, for DT without a suffix; a minus sets the top bit
; (SIGN_TOP_BIT); "Illegal number" for a bad digit, "Value out of range" past its size.
PARSE_PACKED_DECIMAL:	mov	bx, NUMBER_BUFFER
	call	CLEAR_MULTIWORD
@@1:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	@@3
	cmp	al, 0Ah
	jae	@@3
	mov	bx, NUMBER_BUFFER
	call	SHL_MULTIWORD
	jb	@@2
	call	SHL_MULTIWORD
	jb	@@2
	call	SHL_MULTIWORD
	jb	@@2
	call	SHL_MULTIWORD
	jb	@@2
	add	byte ptr ds:[NUMBER_BUFFER], al
	inc	di
	loop	@@1
	jmp	SIGN_TOP_BIT
@@2:	jmp	NUMBER_RANGE_ERROR
@@3:	jmp	NUMBER_ILLEGAL
; PARSE_OCTAL_LONG: the CX octal digits at ES:DI into the DX-word number at NUMBER_BUFFER, negated
; for a minus;
; "Illegal number" for a bad digit, "Value out of range" on overflow.
PARSE_OCTAL_LONG:	mov	bx, NUMBER_BUFFER
	call	CLEAR_MULTIWORD
@@1:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	@@3
	cmp	al, 8
	jae	@@3
	mov	bx, NUMBER_BUFFER
	call	SHL_MULTIWORD
	jb	@@2
	call	SHL_MULTIWORD
	jb	@@2
	call	SHL_MULTIWORD
	jb	@@2
	add	byte ptr ds:[NUMBER_BUFFER], al
	inc	di
	loop	@@1
	jmp	NEGATE_MULTIWORD
@@2:	jmp	NUMBER_RANGE_ERROR
@@3:	jmp	NUMBER_ILLEGAL
; PARSE_BINARY_LONG, PARSE_OCTAL_LONG, PARSE_DECIMAL_LONG, PARSE_HEX_LONG: the CX binary, octal,
; decimal or hex digits at ES:DI into the DX-word number at NUMBER_BUFFER, negated for a minus
; (NEGATE_MULTIWORD), for DF, DQ and DT values; "Illegal number" for a bad digit, "Value out of
; range" on overflow.
PARSE_BINARY_LONG:	mov	bx, NUMBER_BUFFER
	call	CLEAR_MULTIWORD
@@1:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	@@3
	cmp	al, 2
	jae	@@3
	mov	bx, NUMBER_BUFFER
	call	SHL_MULTIWORD
	jb	@@2
	add	byte ptr ds:[NUMBER_BUFFER], al
	inc	di
	loop	@@1
	jmp	NEGATE_MULTIWORD
@@2:	jmp	NUMBER_RANGE_ERROR
@@3:	jmp	NUMBER_ILLEGAL
; REAL_TO_DOUBLE, REAL_TO_FLOAT: PARSE_REAL, then the 80-bit real at BX (NUMBER_BUFFER) rounded and
; packed there into an 8-byte IEEE double (REAL_TO_DOUBLE) or a 4-byte float (REAL_TO_FLOAT); "Value
; out of range" when its exponent does not fit.
REAL_TO_DOUBLE:	call	PARSE_REAL
	push	si
	mov	si, bx
	mov	cx, 4
	mov	ax, 200h
	call	REAL_ROUND
	pop	si
	mov	ax, word ptr [bx+1]
	mov	word ptr [bx], ax
	mov	ax, word ptr [bx+3]
	mov	word ptr [bx+2], ax
	mov	ax, word ptr [bx+5]
	mov	word ptr [bx+4], ax
	mov	al, byte ptr [bx+7]
	mov	byte ptr [bx+6], al
	mov	cx, 3
@@1:	shr	byte ptr [bx+6], 1
	rcr	word ptr [bx+4], 1
	rcr	word ptr [bx+2], 1
	rcr	word ptr [bx], 1
	loop	@@1
	and	word ptr [bx+6], 0Fh
	mov	ax, word ptr [bx+RW_EXP]
	and	ax, 7FFFh
	je	@@2
	sub	ax, 3FFFh
	add	ax, 3FFh
	test	ah, 0F8h
	je	@@2
	mov	dx, 8
	jmp	NUMBER_RANGE_ERROR
@@2:	shl	ax, 1
	shl	ax, 1
	shl	ax, 1
	shl	ax, 1
	or	word ptr [bx+6], ax
	mov	al, byte ptr [bx+RW_SIGN]
	and	al, 80h
	or	byte ptr [bx+7], al
	ret
; PARSE_REAL: a real number (digits, ".", "E" and exponent) into the 80-bit form at NUMBER_BUFFER.
PARSE_REAL:	mov	dx, 4
	mov	bx, NUMBER_BUFFER
	call	CLEAR_MULTIWORD
	mov	word ptr ds:[NUMBER_BUFFER+RW_EXP], 403Eh
	xor	dx, dx
@@1:	mov	al, byte ptr es:[di]
	cmp	al, 'E'
	je	@@8
	cmp	al, '.'
	jne	@@2
	mov	dl, 0FFh
	jmp	short @@4
@@2:	sub	al, '0'
	jb	@@7
	cmp	al, 0Ah
	jae	@@7
	and	dl, dl
	je	@@3
	dec	word ptr ds:[NUMBER_BUFFER+RW_EXP]
@@3:	and	dh, dh
	jne	@@6
	push	dx
	push	ax
	mov	bx, NUMBER_BUFFER
	mov	ax, NUMBER_COPY
	mov	dx, 4
	call	COPY_MULTIWORD
	mov	bx, NUMBER_COPY
	call	SHL_MULTIWORD
	jb	@@5
	call	SHL_MULTIWORD
	jb	@@5
	mov	ax, bx
	mov	bx, NUMBER_BUFFER
	call	ADD_MULTIWORD
	jb	@@5
	mov	bx, NUMBER_COPY
	call	SHL_MULTIWORD
	jb	@@5
	pop	ax
	push	ax
	call	ADD_BYTE_MULTIWORD
	jb	@@5
	mov	ax, NUMBER_BUFFER
	mov	bx, NUMBER_COPY
	call	COPY_MULTIWORD
	pop	ax
	pop	dx
@@4:	inc	di
	loop	@@1
	jmp	short @@13
@@5:	pop	ax
	pop	dx
	mov	dh, 0FFh
@@6:	inc	word ptr ds:[NUMBER_BUFFER+RW_EXP]
	jmp	@@4
@@7:	jmp	@@16
@@8:	inc	di
	dec	cx
	je	@@13
	mov	al, byte ptr es:[di]
	cmp	al, '-'
	mov	dl, 0FFh
	je	@@9
	xor	dl, dl
	cmp	al, '+'
	jne	@@10
@@9:	inc	di
	dec	cx
	je	@@13
@@10:	xor	bx, bx
@@11:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	@@16
	cmp	al, 0Ah
	jae	@@16
	mov	bp, bx
	shl	bx, 1
	jb	@@15
	shl	bx, 1
	jb	@@15
	add	bx, bp
	jb	@@15
	shl	bx, 1
	jb	@@15
	xor	ah, ah
	add	bx, ax
	jb	@@15
	inc	di
	loop	@@11
	and	dl, dl
	je	@@12
	neg	bx
@@12:	add	word ptr ds:[NUMBER_BUFFER+RW_EXP], bx
	test	byte ptr ds:[NUMBER_BUFFER+RW_SIGN], 80h
	jne	@@15
@@13:	mov	dx, word ptr ds:[NUMBER_BUFFER+RW_EXP]
	sub	dx, 403Eh
	push	dx
	mov	bx, NUMBER_BUFFER
	call	REAL_NORMALIZE
	pop	dx
	jb	@@15
	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0
	je	@@14
	or	byte ptr ds:[NUMBER_BUFFER+RW_SIGN], 80h
@@14:	push	si
	mov	bx, NUMBER_BUFFER
	call	REAL_SCALE_POWER10
	pop	si
	jb	@@15
	mov	bx, NUMBER_BUFFER
	ret
@@15:	mov	dx, 5
	jmp	NUMBER_RANGE_ERROR
@@16:	mov	dx, 5
	jmp	NUMBER_ILLEGAL
; QUOTED_VALUE_LONG: a quoted string's characters as a DX-word number at NUMBER_BUFFER.
QUOTED_VALUE_LONG:	mov	bx, NUMBER_BUFFER
	call	CLEAR_MULTIWORD
	mov	ah, byte ptr es:[di]
	inc	di
	dec	cx
@@1:	jcxz	@@3
	mov	al, byte ptr es:[di]
	inc	di
	dec	cx
	cmp	al, ah
	jne	@@2
	jcxz	@@4
	inc	di
	dec	cx
@@2:	mov	bx, NUMBER_BUFFER
	call	SHL_BYTE_MULTIWORD
	and	al, al
	je	@@1
	jmp	NUMBER_RANGE_ERROR
@@3:	mov	cx, E_MISSING_END_QUOTE+ERRF_WARNING
	push	dx
	call	ERROR_REPORT
	pop	dx
@@4:	jmp	SIGN_TOP_BIT
; CHECK_HEX_LENGTH: a DD hex real (R suffix) must have 8 digits (9 with a leading 0), else "Illegal
; number";
; then PARSE_HEX.
CHECK_HEX_LENGTH:	mov	bl, 8
	mov	al, byte ptr es:[di]
	cmp	al, '0'
	jne	@@1
	inc	bl
@@1:	cmp	cl, bl
; PARSE_HEX_LENGTH_FAIL: CHECK_HEX_LENGTH's failure: "Illegal number".
PARSE_HEX_LENGTH_FAIL:	jne	PARSE_HEX_TO_NUMBER_ILLEGAL
; PARSE_HEX: the CX hex digits at ES:DI as a 32-bit number in DX:BX (SET_NUMBER); "Illegal number"
; for a bad
; digit, "Value out of range" on overflow.
PARSE_HEX:	xor	dx, dx
	xor	bx, bx
@@1:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	PARSE_HEX_TO_NUMBER_ILLEGAL
	cmp	al, 0Ah
	jb	@@2
	add	al, '0'
	sub	al, 'A'
	jb	PARSE_HEX_TO_NUMBER_ILLEGAL
	add	al, 0Ah
	cmp	al, 10h
	jae	PARSE_HEX_TO_NUMBER_ILLEGAL
@@2:	shl	bx, 1
	rcl	dx, 1
	jb	@@3
	shl	bx, 1
	rcl	dx, 1
	jb	@@3
	shl	bx, 1
	rcl	dx, 1
	jb	@@3
	shl	bx, 1
	rcl	dx, 1
	jb	@@3
	add	bl, al
	inc	di
	loop	@@1
	jmp	SET_NUMBER
@@3:	jmp	NUMBER_RANGE_ERROR_LONG
; PARSE_HEX_TO_NUMBER_ILLEGAL: go on at NUMBER_ILLEGAL_LONG: a jump island placed after PARSE_HEX.
PARSE_HEX_TO_NUMBER_ILLEGAL:	jmp	NUMBER_ILLEGAL_LONG
; PARSE_DECIMAL: the CX decimal digits at ES:DI as a 32-bit number in DX:BX (SET_NUMBER); "Illegal
; number" for a
; bad digit, "Value out of range" on overflow.
PARSE_DECIMAL:	xor	bx, bx
	xor	dx, dx
@@1:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	@@3
	cmp	al, 0Ah
	jae	@@3
	shl	bx, 1
	rcl	dx, 1
	jb	@@2
	mov	word ptr ds:[NUMBER_BUFFER], bx
	mov	word ptr ds:[NUMBER_BUFFER+2], dx
	shl	bx, 1
	rcl	dx, 1
	jb	@@2
	shl	bx, 1
	rcl	dx, 1
	jb	@@2
	add	bx, word ptr ds:[NUMBER_BUFFER]
	adc	dx, word ptr ds:[NUMBER_BUFFER+2]
	jb	@@2
	cbw
	add	bx, ax
	adc	dx, 0
	jb	@@2
	inc	di
	loop	@@1
	jmp	SET_NUMBER
@@2:	jmp	NUMBER_RANGE_ERROR_LONG
@@3:	jmp	NUMBER_ILLEGAL_LONG
; REAL_TO_FLOAT: PARSE_REAL, then the 80-bit real at BX rounded and packed into a 4-byte float
; there;
; "Value out of range" when its exponent does not fit.
REAL_TO_FLOAT:	call	PARSE_REAL
	push	si
	mov	si, bx
	add	si, 4
	mov	cx, 2
	mov	ax, 80h
	call	REAL_ROUND
	pop	si
	mov	ax, word ptr [bx+6]
	mov	word ptr [bx+1], ax
	mov	al, byte ptr [bx+5]
	mov	byte ptr [bx], al
	and	word ptr [bx+2], 7Fh
	mov	ax, word ptr [bx+RW_EXP]
	and	ax, 7FFFh
	je	@@1
	sub	ax, 3FFFh
	add	ax, 7Fh
	and	ah, ah
	je	@@1
	jmp	NUMBER_RANGE_ERROR_LONG
@@1:	mov	cl, 7
	shl	ax, cl
	or	word ptr [bx+2], ax
	mov	al, byte ptr [bx+RW_SIGN]
	and	al, 80h
	or	byte ptr [bx+3], al
	ret
; PARSE_OCTAL: the CX octal digits at ES:DI as a 32-bit number in DX:BX (SET_NUMBER); "Illegal
; number" for a
; bad digit, "Value out of range" on overflow.
PARSE_OCTAL:	xor	bx, bx
	xor	dx, dx
@@1:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	@@3
	cmp	al, 8
	jae	@@3
	shl	bx, 1
	rcl	dx, 1
	jb	@@2
	shl	bx, 1
	rcl	dx, 1
	jb	@@2
	shl	bx, 1
	rcl	dx, 1
	jb	@@2
	add	bl, al
	inc	di
	loop	@@1
	jmp	SET_NUMBER
@@2:	jmp	NUMBER_RANGE_ERROR_LONG
@@3:	jmp	NUMBER_ILLEGAL_LONG
; PARSE_BINARY, PARSE_OCTAL, PARSE_DECIMAL, PARSE_HEX: the CX digits at ES:DI as a 32-bit number
; in DX:BX (NUMBER_BUFFER); too many digits overflow.
PARSE_BINARY:	xor	bx, bx
	xor	dx, dx
@@1:	mov	al, byte ptr es:[di]
	sub	al, '0'
	jb	@@3
	cmp	al, 2
	jae	@@3
	shl	bx, 1
	rcl	dx, 1
	jb	@@2
	add	bl, al
	inc	di
	loop	@@1
	jmp	SET_NUMBER
@@2:	jmp	NUMBER_RANGE_ERROR_LONG
@@3:	jmp	NUMBER_ILLEGAL_LONG
; QUOTED_VALUE, QUOTED_STRING_VALUE: the quoted string at ES:DI (CX long, a doubled quote standing
; for one); without its closing quote it is "Missing end quote". QUOTED_VALUE: its characters as a
; number at NUMBER_BUFFER, the last one in the low byte, at most two characters (four in Ideal mode
; or under .386, MODEF_P386+MODEF_IDEAL), more being "Value out of range"; then NEGATE_IF_MINUS.
; QUOTED_STRING_VALUE: the characters stored in order at NUMBER_BUFFER (no limit here) and CX =
; their count, then SMALL_NUMBER_SIGN.
QUOTED_VALUE:	xor	dx, dx
	mov	word ptr ds:[NUMBER_BUFFER], dx
	mov	word ptr ds:[NUMBER_BUFFER+2], dx
	mov	byte ptr ds:[NUMBER_BUFFER+4], dl
	mov	ah, byte ptr es:[di]
	inc	di
	dec	cx
@@1:	jcxz	@@4
	mov	al, byte ptr es:[di]
	inc	di
	dec	cx
	cmp	al, ah
	jne	@@2
	jcxz	@@5
	inc	di
	dec	cx
@@2:	cmp	byte ptr ds:[NUMBER_BUFFER+1], 0
	jne	@@6
@@3:	mov	bx, word ptr ds:[NUMBER_BUFFER+1]
	mov	word ptr ds:[NUMBER_BUFFER+2], bx
	mov	bl, al
	mov	bh, byte ptr ds:[NUMBER_BUFFER]
	mov	word ptr ds:[NUMBER_BUFFER], bx
	jmp	@@1
@@4:	push	dx
	mov	cx, E_MISSING_END_QUOTE+ERRF_WARNING
	call	ERROR_REPORT
	pop	dx
@@5:	jmp	NEGATE_IF_MINUS
@@6:	test	word ptr ds:[MODE_FLAGS], MODEF_P386+MODEF_IDEAL
	je	NUMBER_RANGE_ERROR_LONG
	cmp	byte ptr ds:[NUMBER_BUFFER+3], 0
	je	@@3
	jmp	short NUMBER_RANGE_ERROR_LONG
QUOTED_STRING_VALUE:	xor	dx, dx
	mov	word ptr ds:[NUMBER_BUFFER], dx
	mov	word ptr ds:[NUMBER_BUFFER+2], dx
	mov	byte ptr ds:[NUMBER_BUFFER+4], dl
	mov	ah, byte ptr es:[di]
	xor	bx, bx
	dec	cx
	inc	di
@@1:	jcxz	@@3
	mov	al, byte ptr es:[di]
	inc	di
	dec	cx
	cmp	al, ah
	jne	@@2
	jcxz	@@4
	inc	di
	dec	cx
@@2:	mov	byte ptr [bx+NUMBER_BUFFER], al
	inc	bx
	jmp	@@1
@@3:	push	bx
	mov	cx, E_MISSING_END_QUOTE+ERRF_WARNING
	call	ERROR_REPORT
	pop	bx
@@4:	mov	cx, bx
; SMALL_NUMBER_SIGN: a quoted value's sign applied (at most four characters for a negative one).
SMALL_NUMBER_SIGN:	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0
	je	@@2
	cmp	cx, 5
	jb	@@1
	call	NUMBER_RANGE_ERROR_LONG
	mov	cx, 1
	ret
@@1:	call	NEGATE_IF_MINUS
	mov	cx, 1
@@2:	ret
; FIND_DOT: zero flag when the CX characters at ES:DI hold a ".".
FIND_DOT:	push	di
	push	cx
	mov	al, '.'
	repne scasb
	pop	cx
	pop	di
	ret
; NUMBER_RANGE_ERROR_LONG, NUMBER_RANGE_ERROR, NUMBER_ILLEGAL_LONG, NUMBER_ILLEGAL: the number
; parser's errors "Value out of range" and "Illegal number" (the _2 entries for a two-word number).
NUMBER_RANGE_ERROR_LONG:	mov	dx, 2
NUMBER_RANGE_ERROR:	mov	cx, E_VALUE_OUT_OF_RANGE
	jmp	short NUMBER_ERROR
NUMBER_ILLEGAL_LONG:	mov	dx, 2
NUMBER_ILLEGAL:	mov	cx, 4
; NUMBER_ERROR: the number parser's error CX: the DX words at NUMBER_BUFFER (and the byte after)
; cleared; then inside a trial parse the trial is given up (carry, SP from TRIAL_PARSE_SP), with
; ERRORS_HELD_OFF set it just returns, else ERROR_REPORT.
NUMBER_ERROR:	mov	bx, NUMBER_BUFFER
	call	CLEAR_MULTIWORD
	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0
	jne	@@1
	cmp	byte ptr ds:[ERRORS_HELD_OFF], 0
	jne	@@2
	jmp	ERROR_REPORT
@@1:	stc
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]
@@2:	ret
; SIGN_TOP_BIT: a negative number's top bit flipped (a packed decimal's sign).
SIGN_TOP_BIT:	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0
	je	@@1
	mov	bx, NUMBER_BUFFER
	add	bx, dx
	add	bx, dx
	xor	byte ptr [bx-1], 80h
@@1:	ret
; NEGATE_MULTIWORD: the DX-word number at NUMBER_BUFFER negated when the number had a minus
; (NUMBER_NEGATIVE).
NEGATE_MULTIWORD:	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0
	je	@@2
	mov	bx, NUMBER_BUFFER
	push	cx
	mov	cx, dx
	stc
@@1:	mov	ax, word ptr [bx]
	not	ax
	adc	ax, 0
	mov	word ptr [bx], ax
	add	bx, 2
	loop	@@1
	pop	cx
@@2:	ret
; CLEAR_MULTIWORD, COPY_MULTIWORD, ADD_MULTIWORD, ADD_BYTE_MULTIWORD, NEGATE_MULTIWORD: the
; DX-word numbers of the number parser (at BX): cleared, copied to AX, added to AX, AL added,
; negated when the number had a minus (NUMBER_NEGATIVE).
CLEAR_MULTIWORD:	push	cx
	mov	cx, dx
	xor	ax, ax
@@1:	mov	word ptr [bx], ax
	add	bx, 2
	loop	@@1
	mov	byte ptr [bx], al
	pop	cx
	ret
; SHL_BYTE_MULTIWORD: the DX-word number at BX shifted up one byte, AL shifted in at the bottom;
; AL = the top byte shifted out (nonzero is overflow for QUOTED_VALUE_LONG).
SHL_BYTE_MULTIWORD:	push	cx
	mov	cx, dx
@@1:	xchg	byte ptr [bx], al
	inc	bx
	xchg	byte ptr [bx], al
	inc	bx
	loop	@@1
	pop	cx
	ret
COPY_MULTIWORD:	push	es
	push	si
	push	di
	push	cx
	mov	si, bx
	mov	di, ax
	mov	cx, dx
	mov	ax, ss
	mov	es, ax
	rep movsw
	pop	cx
	pop	di
	pop	si
	pop	es
	ret
; SHL_MULTIWORD: shift the DX-word number at BX left by one bit (through carry).
SHL_MULTIWORD:	push	cx
	push	bx
	mov	cx, dx
	clc
@@1:	rcl	word ptr [bx], 1
	inc	bx
	inc	bx
	loop	@@1
	pop	bx
	pop	cx
	ret
ADD_MULTIWORD:	push	cx
	push	di
	mov	cx, dx
	mov	di, ax
	clc
@@1:	mov	ax, word ptr [bx]
	adc	word ptr [di], ax
	inc	bx
	inc	bx
	inc	di
	inc	di
	loop	@@1
	pop	di
	pop	cx
	ret
; ADD_BYTE_MULTIWORD: add AL (sign-extended) to the DX-word number at BX; carry out of the top word
; means overflow.
ADD_BYTE_MULTIWORD:	push	cx
	mov	cx, dx
	cbw
	clc
@@1:	adc	word ptr [bx], ax
	jae	@@2
	inc	bx
	inc	bx
	mov	ax, 0
	loop	@@1
@@2:	pop	cx
	ret
; SET_NUMBER, NEGATE_NUMBER: the parsed number at NUMBER_BUFFER (5 bytes): SET_NUMBER sets it to
; DX:BX (top byte 0) and goes on to NEGATE_IF_MINUS; NEGATE_NUMBER negates it.
SET_NUMBER:	mov	word ptr ds:[NUMBER_BUFFER], bx
	mov	word ptr ds:[NUMBER_BUFFER+2], dx
	mov	byte ptr ds:[NUMBER_BUFFER+4], 0
; NEGATE_IF_MINUS: NEGATE_NUMBER when the number was written with a minus (NUMBER_NEGATIVE).
NEGATE_IF_MINUS:	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0
	je	NEGATE_NUMBER_RET
NEGATE_NUMBER:	not	word ptr ds:[NUMBER_BUFFER]
	not	word ptr ds:[NUMBER_BUFFER+2]
	not	byte ptr ds:[NUMBER_BUFFER+4]
	add	word ptr ds:[NUMBER_BUFFER], 1
	adc	word ptr ds:[NUMBER_BUFFER+2], 0
	adc	byte ptr ds:[NUMBER_BUFFER+4], 0
; NEGATE_NUMBER_RET: return: a jump island placed after NEGATE_NUMBER.
NEGATE_NUMBER_RET:	ret
; REAL_SCALE_POWER10, REAL_NORMALIZE, REAL_ROUND: a real number's decimal exponent DX applied (times
; 5^n from FLOAT_POWERS and REAL_POS_POWERS, the 2^n already in the exponent), its mantissa shifted
; until the top bit is set, and rounded.
REAL_SCALE_POWER10:	test	dh, 80h
	je	@@1
	neg	dx
	mov	si, FLOAT_POWERS
	mov	cx, 0Dh
	cmp	dx, 4000h
	jb	@@2
	stc
	ret
@@1:	mov	si, REAL_POS_POWERS
	mov	cx, 0Eh
	cmp	dx, 8000h
	jb	@@2
	stc
	ret
@@2:	shr	dx, 1
	jae	@@3
	mov	ax, NUMBER_COPY
	push	dx
	push	bx
	mov	dx, 5
	call	COPY_MULTIWORD
	pop	di
	mov	bx, NUMBER_COPY
	push	cx
	call	REAL_MULTIPLY
	pop	cx
	pop	dx
	mov	bx, di
	jb	@@4
@@3:	add	si, 0Ah
	loop	@@2
	clc
@@4:	ret
REAL_NORMALIZE:	mov	dx, 4
	mov	cx, 40h
@@1:	test	byte ptr [bx+RW_TOP], 80h
	jne	@@2
	call	SHL_MULTIWORD
	dec	word ptr [bx+RW_EXP]
	loop	@@1
	mov	word ptr [bx+RW_EXP], 0
	clc
	ret
@@2:	test	byte ptr [bx+RW_SIGN], 80h
	je	@@3
	stc
@@3:	ret
; REAL_MULTIPLY: multiply the extended reals at BX and SI into DI (16 bytes there: the 8-word
; mantissa product is made at DI, then its top 4 words kept); the exponents added, less the bias
; 3FFEh, the signs combined; carry when the result is out of range (REAL_NORMALIZE). For a real
; number's power of ten (REAL_SCALE_POWER10: BX a copy at NUMBER_COPY, SI a FLOAT_POWERS entry).
REAL_MULTIPLY:	push	bx
	push	si
	push	di
	mov	cx, 4
	call	MULTIPLY_MULTIWORD
	pop	di
	pop	si
	pop	bx
	mov	ax, word ptr [bx+RW_EXP]
	and	ax, 7FFFh
	mov	dx, word ptr [si+RW_EXP]
	and	dx, 7FFFh
	add	ax, dx
	sub	ax, 3FFEh
	push	bx
	push	si
	push	di
	push	ax
	mov	si, di
	test	byte ptr [si+0Fh], 80h
	jne	@@1
	mov	bx, si
	add	bx, 6
	mov	dx, 5
	call	SHL_MULTIWORD
	pop	ax
	dec	ax
	push	ax
@@1:	mov	ax, si
	mov	bx, si
	add	bx, 8
	mov	dx, 4
	call	COPY_MULTIWORD
	pop	ax
	pop	di
	pop	si
	pop	bx
	mov	word ptr [di+RW_EXP], ax
	push	bx
	push	si
	push	di
	mov	bx, di
	call	REAL_NORMALIZE
	pop	di
	pop	si
	pop	bx
	jb	@@2
	mov	al, byte ptr [bx+RW_SIGN]
	xor	al, byte ptr [si+RW_SIGN]
	and	al, 80h
	or	byte ptr [di+RW_SIGN], al
@@2:	ret
; REAL_ROUND: add AX to the word at SI, the carry rippled through CX words; a carry out of the top
; shifts
; the mantissa at BX right (top bit set) and raises the exponent.
REAL_ROUND:	add	word ptr [si], ax
@@1:	jae	@@3
	dec	cx
	jcxz	@@2
	add	si, 2
	add	word ptr [si], 1
	jmp	@@1
@@2:	shr	word ptr [bx+6], 1
	rcr	word ptr [bx+4], 1
	rcr	word ptr [bx+2], 1
	rcr	word ptr [bx], 1
	or	byte ptr [bx+RW_TOP], 80h
	inc	word ptr [bx+RW_EXP]
@@3:	ret
; MULTIPLY_MULTIWORD: the 2*CX-word product at DI of the CX-word numbers at SI and BX (DI's 2*CX
; words cleared first).
MULTIPLY_MULTIWORD:	mov	dx, cx
	push	di
	xor	ax, ax
@@1:	mov	word ptr [di], ax
	add	di, 2
	mov	word ptr [di], ax
	add	di, 2
	loop	@@1
	pop	di
	mov	cx, dx
@@2:	push	dx
	push	cx
	push	bx
	push	di
	mov	cx, dx
@@3:	mov	ax, word ptr [si]
	mov	dx, word ptr [bx]
	and	ax, ax
	je	@@6
	and	dx, dx
	je	@@6
	mul	dx
	push	di
	add	di, 2
	add	word ptr [di-2], ax
	adc	word ptr [di], dx
	jae	@@5
@@4:	add	di, 2
	add	word ptr [di], 1
	jb	@@4
@@5:	pop	di
@@6:	add	bx, 2
	add	di, 2
	loop	@@3
	pop	di
	pop	bx
	pop	cx
	pop	dx
	add	si, 2
	add	di, 2
	loop	@@2
	ret
; DIVIDE_CHECKED: DX:AX divided by CX: AX = quotient, DX = remainder (DI := CX). A nonzero DI (a
; divisor over 16 bits), a zero divisor or a quotient over 16 bits (the DIV faults and
; DIVIDE_OVERFLOW sets DIVIDE_OVERFLOW_FLAG) is "Divide by 0", with AX = DX = 0.
DIVIDE_CHECKED:	and	di, di
	jne	@@1
	xor	di, cx
	mov	byte ptr ds:[DIVIDE_OVERFLOW_FLAG], 0
	div	cx
	nop
	nop
	shl	byte ptr ds:[DIVIDE_OVERFLOW_FLAG], 1
	jb	@@1
	ret
@@1:	xor	ax, ax
	mov	cx, E_DIVIDE_BY_0
	call	ERROR_REPORT
	mov	dx, ax
	ret
; DIVIDE_OVERFLOW: the divide-overflow interrupt while assembling: note it (DIVIDE_OVERFLOW_FLAG)
; and step over the two-byte DIV.
DIVIDE_OVERFLOW:	push	ds
	mov	ax, seg DATA_START
	mov	ds, ax
	mov	byte ptr ds:[DIVIDE_OVERFLOW_FLAG], 0FFh
	pop	ds
	sti
	pop	ax
	add	ax, 2
	push	ax
	iret
; a 0 to an even address: TLINK's fill before a word-aligned segment piece, so likely a boundary of
; Borland's modules (inferred)
	db	0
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
	mov	si, DOT_TYPE_NAME+6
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
	mov	word ptr es:[OPND_VALUE], ax
	mov	ax, es
	mov	es, dx
	push	si
	push	bx
	call	DEFINE_EQUALS_VALUE
	pop	bx
	pop	si
	pop	cx
	loop	@@1
	mov	ax, word ptr ds:[REG_DS]	; "DS"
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
	mov	es, cx
	mov	ax, word ptr es:[OPOOL_NEXT]
	and	ax, ax
	jne	@@2
	mov	ax, cx
	inc	ax
	mov	word ptr ds:[OPERAND_POOL_NEXT], ax
	mov	ax, word ptr es:[OPOOL_PARAS]
	dec	ax
	mov	word ptr ds:[OPERAND_POOL_LEFT], ax
@@1:	ret
@@2:	mov	word ptr ds:[OPERAND_BLOCK_LIST], ax
	mov	ax, cx
	mov	dx, word ptr es:[OPOOL_PARAS]
	call	far ptr FREE_BLOCK
	jmp	RESET_OPERANDS
; CS_ASSUMED_SEGMENT: the segment CS is assumed to, checked against the current one.
CS_ASSUMED_SEGMENT:	mov	es, word ptr ds:[REG_CS]	; "CS"
	call	SYMBOL_CURRENT_VALUE
	mov	es, ax
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@3
	mov	al, byte ptr es:[OPND_RELOC]
	cmp	al, 4
	jne	@@3
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@2
	cmp	ax, word ptr es:[OPND_SEGMENT]
	je	@@2
	push	es
	mov	es, ax
	call	OUTERMOST_SEGMENT
	pop	es
	cmp	ax, word ptr es:[OPND_SEGMENT]
	je	@@2
	push	es
	mov	es, ax
	call	SEGMENT_FRAME_SYMBOL
	pop	es
	cmp	ax, word ptr es:[OPND_SEGMENT]
	jmp	short @@2
@@1:	xor	al, al
@@2:	mov	ax, word ptr es:[OPND_SEGMENT]
	mov	bx, word ptr es:[OPND_FIELD_16]
	ret
@@3:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	xor	bx, bx
	ret
; WRITE_OPERAND_TEXT: the operand ES written as text to the listing (OFFSET, a [ ] address,
; names and offsets).
WRITE_OPERAND_TEXT:	test	byte ptr es:[OPND_STATE], OPSTF_OFFSET
	je	@@1
	push	es
	mov	es, word ptr ds:[KW_OFFSET]	; "OFFSET"
	call	SYMBOL_NAME
	call	far ptr LIST_CODE_TEXT
	mov	al, ' '
	call	far ptr PUT_CODE_CHAR
	pop	es
@@1:	test	word ptr es:[OPND_FLAGS], OPNDF_MEMORY+OPSTF_BRACKETS*256
	je	@@2
	push	es
	mov	al, '['
	call	far ptr PUT_CODE_CHAR
	pop	es
	call	@@2
	push	es
	mov	al, ']'
	call	far ptr PUT_CODE_CHAR
	pop	es
	ret
@@2:	mov	al, byte ptr es:[OPND_RELOC]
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
	mov	al, ':'
	call	far ptr PUT_CODE_CHAR
	pop	es
; WRITE_OFFSET_OPERAND: an operand with no segment part: its base and index registers and its
; offset.
WRITE_OFFSET_OPERAND:	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	je	@@1
	call	WRITE_BASE_NAMES
	mov	ax, word ptr es:[OPND_VALUE]
	or	ax, word ptr es:[OPND_VALUE_HIGH]
	je	@@2
	cmp	byte ptr es:[OPND_VALUE_TOP], 0
	jne	@@1
	push	es
	mov	al, '+'
	call	far ptr PUT_CODE_CHAR
	pop	es
@@1:	test	byte ptr es:[OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	jne	@@3
	mov	ax, word ptr es:[OPND_VALUE]
	mov	dx, word ptr es:[OPND_VALUE_HIGH]
	mov	cl, byte ptr es:[OPND_VALUE_TOP]
	mov	ch, byte ptr es:[OPND_RELOC]
	push	es
	call	far ptr LIST_NUMBER
	pop	es
@@2:	ret
@@3:	push	es
	mov	es, word ptr es:[OPND_NUMBER_NAME]
	call	SYMBOL_NAME
	call	far ptr LIST_CODE_TEXT
	pop	es
	ret
; WRITE_NAME_PLUS_OFFSET: for address kind 4 (a segment value; OPERAND_TEXT_HANDLERS entry 4): the
; name of the operand's frame (OPND_FRAME) and "+n" for a nonzero value, written as text.
WRITE_NAME_PLUS_OFFSET:	mov	ax, word ptr es:[OPND_FRAME]
	push	es
	mov	es, ax
	call	SYMBOL_NAME
	call	far ptr LIST_CODE_TEXT
	pop	es
	mov	ax, word ptr es:[OPND_VALUE]
	or	ax, word ptr es:[OPND_VALUE_HIGH]
	je	@@1
	push	es
	mov	al, '+'
	call	far ptr PUT_CODE_CHAR
	pop	es
	mov	ax, word ptr es:[OPND_VALUE]
	mov	dx, word ptr es:[OPND_VALUE_HIGH]
	mov	cl, byte ptr es:[OPND_VALUE_TOP]
	push	es
	call	far ptr LIST_NUMBER
	pop	es
@@1:	ret
WRITE_BASE_NAMES:	push	es
	mov	es, word ptr es:[OPND_BASE]
	call	SYMBOL_NAME
	call	far ptr LIST_CODE_TEXT
	pop	es
	test	byte ptr es:[OPND_FLAGS], OPNDF_SCALE
	je	@@1
	push	es
	mov	al, '*'
	call	far ptr PUT_CODE_CHAR
	pop	es
	mov	ax, word ptr es:[OPND_SCALE]
	xor	dx, dx
	mov	cx, dx
	push	es
	call	far ptr LIST_NUMBER
	pop	es
@@1:	test	byte ptr es:[OPND_FLAGS], OPNDF_INDEX
	je	@@2
	push	es
	mov	al, '+'
	call	far ptr PUT_CODE_CHAR
	pop	es
	push	es
	mov	es, word ptr es:[OPND_INDEX]
	call	SYMBOL_NAME
	call	far ptr LIST_CODE_TEXT
	pop	es
@@2:	ret
; WRITE_FRAME_NAME: the name of the operand's override (OPND_OVERRIDE, +14h), else of its frame
; (OPND_FRAME, +18h), written, then "+n" for a nonzero segment part OPND_FIELD_16 (+16h).
WRITE_FRAME_NAME:	mov	ax, word ptr es:[OPND_OVERRIDE]
	and	ax, ax
	jne	@@1
	mov	ax, word ptr es:[OPND_FRAME]
@@1:	push	es
	mov	es, ax
	call	SYMBOL_NAME
	call	far ptr LIST_CODE_TEXT
	pop	es
	cmp	word ptr es:[OPND_FIELD_16], 0
	je	@@2
	push	es
	mov	al, '+'
	call	far ptr PUT_CODE_CHAR
	pop	es
	mov	ax, word ptr es:[OPND_FIELD_16]
	cwd
	mov	cl, dl
	push	es
	call	far ptr LIST_NUMBER
	pop	es
@@2:	ret
; DEFAULT_SEG_ES, DEFAULT_SEG_DS: the default segment register for the operand
; (DEFAULT_SEGMENT_REG).
DEFAULT_SEG_ES:	mov	ax, word ptr ds:[REG_ES]	; "ES"
	mov	word ptr ds:[DEFAULT_SEGMENT_REG], ax
	ret
DEFAULT_SEG_DS:	mov	ax, word ptr ds:[REG_DS]	; "DS"
	mov	word ptr ds:[DEFAULT_SEGMENT_REG], ax
	ret
; NEW_OPERAND: ES = a cleared operand record (3 paragraphs) from the operand pool
; (OPERAND_POOL_NEXT, OPERAND_POOL_LEFT left), refilled 61h paragraphs at a time.
NEW_OPERAND:	cmp	word ptr ds:[OPERAND_POOL_LEFT], 0
	je	OPERAND_POOL_REFILL
; NEW_OPERAND_TAKE: ES = the next 3 paragraphs of the operand pool (OPERAND_POOL_NEXT,
; OPERAND_POOL_LEFT), cleared.
NEW_OPERAND_TAKE:	mov	es, word ptr ds:[OPERAND_POOL_NEXT]
	mov	ax, 3
	add	word ptr ds:[OPERAND_POOL_NEXT], ax
	sub	word ptr ds:[OPERAND_POOL_LEFT], ax
; CLEAR_OPERAND: clear the operand record ES (14h words) and set its +10h to 1.
CLEAR_OPERAND:	xor	ax, ax
	mov	di, ax
	mov	cx, 14h
	rep stosw
	mov	byte ptr es:[OPND_SCALE], 1
	ret
; OPERAND_POOL_REFILL: a new 61h-paragraph block chained on OPERAND_BLOCK_LIST becomes the operand
; pool; then
; NEW_OPERAND_TAKE.
OPERAND_POOL_REFILL:	mov	ax, 61h
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	mov	es, ax
	mov	word ptr es:[OPOOL_PARAS], cx
	dec	cx
	mov	word ptr ds:[OPERAND_POOL_LEFT], cx
	mov	cx, word ptr ds:[OPERAND_BLOCK_LIST]
	mov	word ptr es:[OPOOL_NEXT], cx
	mov	word ptr ds:[OPERAND_BLOCK_LIST], ax
	inc	ax
	mov	word ptr ds:[OPERAND_POOL_NEXT], ax
	jmp	NEW_OPERAND_TAKE
; NEW_MEMORY_OPERAND: a stand-in operand after a missing type or pointer expression (THIS and
; LABEL after "Missing or illegal type specifier", ERROR_NEED_POINTER_EXPR): a new operand passed
; through CHECK_POINTER_KIND and CHECK_MEMORY_REFERENCE; AL = 0.
NEW_MEMORY_OPERAND:	call	NEW_OPERAND
	call	CHECK_POINTER_KIND
	call	OPERAND_AS_POINTER
	xor	al, al
	ret
; NEW_OPERAND_AX_DX: a new operand with the value DX:AX in its fields +0Ah/+0Ch (inferred).
NEW_OPERAND_AX_DX	label	near
	mov	bx, ax
	call	NEW_OPERAND
	mov	word ptr es:[OPND_VALUE], bx
	mov	word ptr es:[OPND_VALUE_HIGH], dx
	ret
; SAME_VALUE: zero flag when the operand AX has the value of the record at ES:DI (an EQU's value
; checked again in a later pass). A short record compares OPND_VALUE, OPND_VALUE_HIGH and
; OPND_VALUE_TOP (an operand with OPND_FLAGS set differs); a kept-operand record compares all 28h
; bytes. The zero flag is also returned, without comparing, when the operand or the record refers
; to an undefined symbol (OPND_SYMBOL, VALUE_UNDEF, or the kept operand's +6).
SAME_VALUE:	mov	dx, si
	mov	ds, ax
	cmp	word ptr ds:[OPND_SYMBOL], 0
	jne	@@2
	cmp	byte ptr es:[di], 0
	je	@@1
	cmp	word ptr es:[di+VALUE_UNDEF], 0
	jne	@@2
	cmp	word ptr ds:[OPND_FLAGS], 0
	jne	@@3
	mov	ax, word ptr ds:[OPND_VALUE]
	cmp	ax, word ptr es:[di+VALUE_LOW]
	jne	@@3
	mov	ax, word ptr ds:[OPND_VALUE_HIGH]
	cmp	ax, word ptr es:[di+VALUE_HIGH]
	jne	@@3
	mov	al, byte ptr ds:[OPND_VALUE_TOP]
	cmp	al, byte ptr es:[di+VALUE_TOP]
	jmp	short @@3
@@1:	mov	es, word ptr es:[di+VALUE_LOW]
	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@2
	xor	si, si
	xor	di, di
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
; STORE_VALUE_INDIRECT: STORE_VALUE, through the value's own block when it has one.
STORE_VALUE_INDIRECT:	cmp	byte ptr es:[di], 0
	jne	STORE_VALUE
	mov	es, word ptr es:[di+VALUE_LOW]
; COPY_OPERAND: copy the operand AX (14h words) to ES:0.
COPY_OPERAND:	mov	dx, si
	mov	ds, ax
	xor	si, si
	xor	di, di
	mov	cx, 14h
	rep movsw
	mov	si, dx
	push	ss
	pop	ds
	ret
; VALUE_SYMBOL, CLEAR_VALUE_SYMBOL: a value record's symbol (+6, or its operand's), and clearing
; it.
VALUE_SYMBOL:	cmp	byte ptr es:[di], 0
	je	@@1
	mov	ax, word ptr es:[di+VALUE_UNDEF]
	ret
@@1:	push	es
	mov	es, word ptr es:[di+VALUE_LOW]
	mov	ax, word ptr es:[OPND_SYMBOL]
	pop	es
	ret
CLEAR_VALUE_SYMBOL:	cmp	byte ptr es:[di], 0
	je	@@1
	mov	word ptr es:[di+VALUE_UNDEF], 0
	ret
@@1:	push	es
	mov	es, word ptr es:[di+VALUE_LOW]
	mov	word ptr es:[OPND_SYMBOL], 0
	pop	es
	ret
; STORE_VALUE, LOAD_VALUE: an operand's value kept in a symbol's data as a short record at ES:DI
; (a flag, the overflow byte, the value, its symbol), or a new operand made from one; a
; record with flag 0 points at a whole operand instead.
STORE_VALUE:	mov	ds, ax
	cmp	word ptr ds:[OPND_FLAGS], 0
	jne	@@1
	mov	ax, word ptr ds:[OPND_SYMBOL]
	mov	word ptr es:[di+VALUE_UNDEF], ax
	mov	ax, word ptr ds:[OPND_VALUE]
	mov	word ptr es:[di+VALUE_LOW], ax
	mov	ax, word ptr ds:[OPND_VALUE_HIGH]
	mov	word ptr es:[di+VALUE_HIGH], ax
	mov	al, byte ptr ds:[OPND_VALUE_TOP]
	mov	byte ptr es:[di+VALUE_TOP], al
	mov	byte ptr es:[di], 1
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
	mov	es, ax
	mov	ax, 3
	add	word ptr ds:[KEPT_OPERAND_NEXT], ax
	sub	word ptr ds:[KEPT_OPERAND_LEFT], ax
	mov	ax, dx
	call	COPY_OPERAND
	mov	ax, es
	pop	di
	pop	es
	mov	word ptr es:[di+VALUE_LOW], ax
	mov	byte ptr es:[di], 0
	ret
LOAD_VALUE:	mov	dx, si
	push	es
	push	di
	call	NEW_OPERAND
	pop	si
	pop	ds
	cmp	byte ptr [si], 0
	je	@@1
	mov	ax, word ptr [si+VALUE_UNDEF]
	mov	word ptr es:[OPND_SYMBOL], ax
	mov	ax, word ptr [si+VALUE_LOW]
	mov	word ptr es:[OPND_VALUE], ax
	mov	ax, word ptr [si+VALUE_HIGH]
	mov	word ptr es:[OPND_VALUE_HIGH], ax
	mov	al, byte ptr [si+VALUE_TOP]
	mov	byte ptr es:[OPND_VALUE_TOP], al
	jmp	short @@2
@@1:	mov	ds, word ptr [si+VALUE_LOW]
	xor	si, si
	xor	di, di
	mov	cx, 14h
	rep movsw
@@2:	push	ss
	pop	ds
	mov	ax, es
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
; RESOLVE_REGISTER_OPERAND: resolve the operand, then test its register bits (inferred).
RESOLVE_REGISTER_OPERAND	label	near
	call	RESOLVE_OPERAND
	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER+OPNDF_MEMORY
	ret
; CHECK_UNDEFINED_OPERAND: an operand whose symbol word +6 is set is noted as undefined (inferred).
CHECK_UNDEFINED_OPERAND	label	near
	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@4
	ret
@@4:	jmp	NOTE_UNDEFINED
; TYPE_OF_DISTANCE: TYPE's value for the distance codes 27h-29h: -1, -1 (near), -2 (far).
TYPE_OF_DISTANCE	db	0FFh, 0FFh, 0FEh
; EVAL_TYPE: the value of TYPE: the operand's size (TYPE_SIZE of its kind and type, or of its PTR
; type when OPND_SIZE is 80h and OPSTF_PTR_TYPE is set); the kinds SHORT, NEAR and FAR (87h-89h)
; give 0FFFFh, 0FFFFh and 0FFFEh (TYPE_OF_DISTANCE), but only as the operand's own kind: a PTR
; type of SHORT, NEAR or FAR goes to TYPE_SIZE (1, 2, 4). The operand becomes a plain constant
; (size, flags, type, frame, segment, address kind, override and PTR type cleared).
EVAL_TYPE:	call	SET_LEFT_OPERAND
	call	CHECK_POINTER_KIND
	call	OPERAND_AS_POINTER
	mov	bl, byte ptr es:[OPND_SIZE]
	mov	cx, word ptr es:[OPND_TYPE]
	cmp	bl, TC_TYPED
	jne	@@1
	test	byte ptr es:[OPND_STATE], OPSTF_PTR_TYPE
	je	@@1
	mov	bl, byte ptr es:[OPND_PTR_SIZE]
	and	bl, 7Fh
	or	bl, 20h
	mov	cx, word ptr es:[OPND_PTR_TYPE]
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
	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], dx
	mov	byte ptr es:[OPND_VALUE_TOP], ah
	xor	ax, ax
	jmp	short @@3
@@2:	call	TYPE_SIZE
	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], dx
	xor	ax, ax
	mov	byte ptr es:[OPND_VALUE_TOP], al
@@3:	mov	byte ptr es:[OPND_SIZE], TC_NONE
	mov	word ptr es:[OPND_FLAGS], ax
	mov	word ptr es:[OPND_TYPE], ax
	mov	word ptr es:[OPND_FRAME], ax
	mov	word ptr es:[OPND_SEGMENT], ax
	mov	byte ptr es:[OPND_RELOC], al
	mov	word ptr es:[OPND_OVERRIDE], ax
	mov	byte ptr es:[OPND_PTR_SIZE], al
	mov	word ptr es:[OPND_PTR_TYPE], ax
	jmp	LEFT_OPERAND_OK
; OPERAND_MARK_BRACKETED: the operand marked as written in square brackets (OPSTF_BRACKETS),
; after OP_BRACKET's "[...]"; AL = 0. The bit makes SMALL and LARGE convert it to memory and draws
; the "Constant assumed to mean immediate constant" warning.
OPERAND_MARK_BRACKETED:	or	byte ptr es:[OPND_STATE], OPSTF_BRACKETS
	xor	al, al
	ret
; OPERAND_RESOLVE, RESOLVE_TYPE_ONLY: PARSE_OPERAND's end: an offset, a bracketed or a type-only
; operand made a value or a memory reference.
OPERAND_RESOLVE:	mov	al, byte ptr es:[OPND_STATE]
	test	al, OPSTF_OFFSET
	jne	@@5
	test	al, OPSTF_SEGMENT_PART
	jne	@@6
@@1:	mov	ax, word ptr es:[OPND_FLAGS]
@@2:	and	ax, OPNDF_REGISTER+OPSTF_BRACKETS*256
	cmp	ax, OPNDF_REGISTER+OPSTF_BRACKETS*256
	jne	@@3
	call	CONVERT_TO_MEMORY
	test	byte ptr es:[OPND_STATE], OPSTF_PTR_TYPE
	je	@@4
	and	byte ptr es:[OPND_STATE], not OPSTF_PTR_TYPE
	mov	al, byte ptr es:[OPND_PTR_SIZE]
	and	al, 7Fh
	mov	byte ptr es:[OPND_SIZE], al
	mov	ax, word ptr es:[OPND_PTR_TYPE]
	mov	word ptr es:[OPND_TYPE], ax
@@3:	xor	al, al
@@4:	ret
@@5:	call	OPERAND_VALUE_FORM
	xor	ax, ax
	mov	word ptr es:[OPND_PTR_TYPE], ax
	mov	byte ptr es:[OPND_PTR_SIZE], al
	mov	ax, word ptr es:[OPND_FLAGS]
	and	byte ptr es:[OPND_STATE], not (OPSTF_OFFSET+OPSTF_PTR_TYPE+OPSTF_BRACKETS)
	jmp	@@2
@@6:	call	OPERAND_TO_TYPE
	jmp	@@1
RESOLVE_TYPE_ONLY:	test	byte ptr es:[OPND_STATE], OPSTF_SEGMENT_PART
	jne	@@1
	ret
@@1:	call	OPERAND_TO_TYPE
	xor	al, al
	ret
; CONVERT_TO_MEMORY: the operand ES (the left operand) checked as a pointer and memory reference,
; then made a memory
; operand.
CONVERT_TO_MEMORY:	call	SET_LEFT_OPERAND
	call	CHECK_POINTER_KIND
	call	OPERAND_AS_POINTER
	call	MAKE_MEMORY_OPERAND
	jmp	LEFT_OPERAND_OK
; MAKE_MEMORY_OPERAND, CONVERT_TO_MEMORY: make the operand ES a memory operand: OPND_SIZE bit 7
; cleared, OPNDF_MEMORY set, and the address size bits of OPND_STATE (bits 0-1: 1 for 16-bit
; or SMALL, 2 for 32-bit or LARGE) moved to bits 2-3, bits 0-1 cleared.
MAKE_MEMORY_OPERAND:	and	byte ptr es:[OPND_SIZE], not TC_TYPED
	or	byte ptr es:[OPND_FLAGS], OPNDF_MEMORY
	mov	al, byte ptr es:[OPND_STATE]
	and	al, OPSTF_ADDR16+OPSTF_ADDR32
	shl	al, 1
	shl	al, 1
	and	byte ptr es:[OPND_STATE], OPSTF_OFFSET+OPSTF_SEGMENT_PART+OPSTF_PTR_TYPE+OPSTF_BRACKETS
	or	byte ptr es:[OPND_STATE], al
	ret
; OPERAND_SMALL, OPERAND_LARGE: the operators SMALL and LARGE (under .386, both modes): the
; operand ES gets the 16-bit (1) or 32-bit (2) address size in OPND_STATE bits 0-1, made a memory
; operand first (CONVERT_TO_MEMORY) when it was written in brackets (OPSTF_BRACKETS); AL = 0.
OPERAND_SMALL:	test	byte ptr es:[OPND_STATE], OPSTF_BRACKETS
	je	@@1
	call	CONVERT_TO_MEMORY
@@1:	and	byte ptr es:[OPND_STATE], not (OPSTF_ADDR16+OPSTF_ADDR32)
	or	byte ptr es:[OPND_STATE], OPSTF_ADDR16
	xor	al, al
	ret
OPERAND_LARGE:	test	byte ptr es:[OPND_STATE], OPSTF_BRACKETS
	je	@@1
	call	CONVERT_TO_MEMORY
@@1:	and	byte ptr es:[OPND_STATE], not (OPSTF_ADDR16+OPSTF_ADDR32)
	or	byte ptr es:[OPND_STATE], OPSTF_ADDR32
	xor	al, al
	ret
; OPERAND_MAKE_TYPE: MASM's SHORT operator: the left operand's kind (OPND_SIZE) set to 87h, SHORT.
OPERAND_MAKE_TYPE:	call	SET_LEFT_OPERAND
	mov	byte ptr es:[OPND_SIZE], TC_TYPED+TC_SHORT
	jmp	LEFT_OPERAND_OK
; OPERAND_MEMBER_ACCESS: MASM's "term.member", after EXPR_ADD has added the member: when the left
; operand is a type (OPND_SIZE bit 7), or a bracketed relocatable address with a register
; (OPNDF_REGISTER and OPNDF_RELOCATABLE, OPSTF_BRACKETS), and has a PTR type (OPSTF_PTR_TYPE), that
; PTR type (OPERAND_TYPE_KIND of OPND_PTR_SIZE and OPND_PTR_TYPE) becomes its kind and type and the
; PTR type is cleared.
OPERAND_MEMBER_ACCESS:	call	SET_LEFT_OPERAND
	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@1
	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	je	@@2
	test	byte ptr es:[OPND_STATE], OPSTF_BRACKETS
	je	@@2
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@2
@@1:	test	byte ptr es:[OPND_STATE], OPSTF_PTR_TYPE
	je	@@2
	call	CHECK_POINTER_KIND
	call	OPERAND_AS_POINTER
	test	byte ptr es:[OPND_STATE], OPSTF_PTR_TYPE
	je	@@2
	mov	al, byte ptr es:[OPND_PTR_SIZE]
	mov	di, word ptr es:[OPND_PTR_TYPE]
	call	OPERAND_TYPE_KIND
	mov	byte ptr es:[OPND_SIZE], al
	mov	word ptr es:[OPND_TYPE], di
	xor	ax, ax
	mov	word ptr es:[OPND_PTR_TYPE], ax
	mov	byte ptr es:[OPND_PTR_SIZE], al
	and	byte ptr es:[OPND_STATE], not OPSTF_PTR_TYPE
@@2:	jmp	LEFT_OPERAND_OK
; OPERAND_TYPE_KIND: the kind AL and type DI of a type, returned in AL and DI: in MASM mode a
; structure (AL 8Ah) whose size has a plain size code (TYPE_SIZE, then SIZE_FROM_TYPE) becomes
; that size kind (code + 80h) with DI 0; otherwise they are unchanged. (A size of 64K or more
; would return with BX still pushed: (*1) jumps past the pop at (*2).)
OPERAND_TYPE_KIND:	cmp	al, 8Ah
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
	jne	@@1	; (*1)
	call	SIZE_FROM_TYPE
	pop	bx	; (*2)
	and	al, al
	je	@@1
	or	al, 80h
	xor	di, di
	jmp	short @@2
@@1:	mov	al, 8Ah
@@2:	ret
; OPERAND_PTR_MASM: MASM's "type PTR expression" (from PTR_OPERAND, reached when PTR follows a
; term): the size type of the left operand given to the right one. In a trial parse, unless
; MODEF_NOQUIRKS is set, the trial is given up at once (carry, SP from TRIAL_PARSE_SP).
OPERAND_PTR_MASM:	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0
	je	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	jne	@@1
	stc
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]
	ret
@@1:	call	SET_OPERANDS
	and	byte ptr es:[OPND_STATE], not OPSTF_OFFSET
	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@3
	call	INHERIT_OVERRIDE_CHECK
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	cx, word ptr es:[OPND_FLAGS]
	and	cx, OPNDF_REGISTER+OPSTF_BRACKETS*256
	cmp	cx, OPNDF_REGISTER
	je	@@2
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr es:[OPND_VALUE]
	call	SIZE_FROM_TYPE
	or	al, 80h
	mov	es, word ptr ds:[RIGHT_OPERAND]
	or	byte ptr es:[OPND_STATE], OPSTF_PTR_TYPE
	mov	byte ptr es:[OPND_PTR_SIZE], al
	mov	word ptr es:[OPND_PTR_TYPE], 0
@@2:	jmp	RIGHT_OPERAND_OK
@@3:	test	byte ptr es:[OPND_STATE], OPSTF_SEGMENT_PART
	je	@@4
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_TYPED+TC_SHORT
	jb	@@4
	cmp	al, TC_TYPED+TC_STRUC
	jae	@@4
	mov	es, word ptr ds:[LEFT_OPERAND]
	test	word ptr es:[OPND_VALUE], 8000h
	mov	es, word ptr ds:[RIGHT_OPERAND]
	jne	@@4
	and	byte ptr es:[OPND_STATE], not OPSTF_SEGMENT_PART
	xor	ax, ax
	mov	word ptr es:[OPND_ASSUME_SEGMENT], ax
	mov	word ptr es:[OPND_ASSUME_REG], ax
	mov	word ptr es:[OPND_ASSUME_FRAME], ax
@@4:	call	INHERIT_OVERRIDE_CHECK
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr es:[OPND_VALUE]
	call	SIZE_FROM_TYPE
	or	al, 80h
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	xor	ax, ax
	mov	byte ptr es:[OPND_PTR_SIZE], al
	mov	word ptr es:[OPND_PTR_TYPE], ax
	mov	word ptr es:[OPND_TYPE], ax
	and	byte ptr es:[OPND_STATE], not OPSTF_PTR_TYPE
	mov	es, word ptr ds:[LEFT_OPERAND]
	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@5
	jmp	RIGHT_OPERAND_OK
@@5:	mov	ax, word ptr es:[OPND_OVERRIDE]
	mov	cx, word ptr es:[OPND_FRAME]
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	word ptr es:[OPND_OVERRIDE], ax
	mov	word ptr es:[OPND_FRAME], cx
	jmp	RIGHT_OPERAND_OK
; OPERAND_PTR_MEMORY, OPERAND_TYPE_HIGH, OPERAND_TYPE_LOW, OPERAND_PTR_DONE: Ideal mode's "type
; PTR expression" (also a type directly followed by an expression), "type HIGH expression" and
; "type LOW expression": the left operand is the type, the right the expression. OPERAND_PTR_DONE
; gives the left operand's kind and type (OPND_SIZE, OPND_TYPE) to the right one, clears its PTR
; type, and returns the right one. OPERAND_PTR_MEMORY first checks the expression as a pointer and
; memory reference; OPERAND_TYPE_HIGH and OPERAND_TYPE_LOW check both kinds (NEED_DATA_TYPE),
; and HIGH adds the expression's size less the type's to its offset when that is not negative.
OPERAND_PTR_MEMORY:	call	SET_OPERANDS
	call	CHECK_POINTER_KIND
	call	OPERAND_AS_POINTER
OPERAND_PTR_DONE:	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[OPND_SIZE]
	mov	cx, word ptr es:[OPND_TYPE]
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	mov	word ptr es:[OPND_TYPE], cx
	xor	ax, ax
	mov	byte ptr es:[OPND_PTR_SIZE], al
	mov	word ptr es:[OPND_PTR_TYPE], ax
	jmp	RIGHT_OPERAND_OK
OPERAND_TYPE_HIGH:	call	SET_OPERANDS
	call	NEED_DATA_TYPE
	call	OPERAND_AS_POINTER
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_DATA_TYPE
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	bl, byte ptr es:[OPND_SIZE]
	sub	bl, 80h
	mov	cx, word ptr es:[OPND_TYPE]
	call	TYPE_SIZE
	push	ax
	push	dx
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	bl, byte ptr es:[OPND_SIZE]
	sub	bl, 80h
	mov	cx, word ptr es:[OPND_TYPE]
	call	TYPE_SIZE
	pop	cx
	pop	bx
	sub	ax, bx
	sbb	dx, cx
	jb	@@1
	add	word ptr es:[OPND_VALUE], ax
	adc	word ptr es:[OPND_VALUE_HIGH], dx
	adc	byte ptr es:[OPND_VALUE_TOP], 0
	call	CHECK_VALUE_SIGN
@@1:	jmp	OPERAND_PTR_DONE
OPERAND_TYPE_LOW:	call	SET_OPERANDS
	call	NEED_DATA_TYPE
	call	OPERAND_AS_POINTER
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_DATA_TYPE
	jmp	OPERAND_PTR_DONE
; TYPE_UNKNOWN: the type keyword UNKNOWN as an expression term (before an operand, as in UNKNOWN
; PTR): a new operand of kind 80h (NEW_OPERAND_KIND).
TYPE_UNKNOWN:	mov	bl, 80h
	jmp	short NEW_OPERAND_KIND
; TYPE_BYTE: the type keyword BYTE as an expression term (before an operand, as in BYTE PTR): a
; new operand of kind 81h (NEW_OPERAND_KIND).
TYPE_BYTE:	mov	bl, 81h
	jmp	short NEW_OPERAND_KIND
; TYPE_CODEPTR: the type keyword CODEPTR as an expression term (before an operand): DWORD (kind
; 83h) when MODELF_FAR_CODE (far code) is set, else WORD (82h).
TYPE_CODEPTR:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_FAR_CODE
	jne	TYPE_DWORD
	jmp	short TYPE_WORD
; TYPE_DATAPTR: the type keyword DATAPTR as an expression term (before an operand): DWORD (kind
; 83h) when MODELF_FAR_DATA (far data) is set, else WORD (82h).
TYPE_DATAPTR:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_FAR_DATA
	jne	TYPE_DWORD
; TYPE_WORD: the type keyword WORD as an expression term (before an operand, as in WORD PTR): a
; new operand of kind 82h (NEW_OPERAND_KIND).
TYPE_WORD:	mov	bl, 82h
	jmp	short NEW_OPERAND_KIND
; TYPE_DWORD: the type keyword DWORD as an expression term (before an operand, as in DWORD PTR): a
; new operand of kind 83h (NEW_OPERAND_KIND).
TYPE_DWORD:	mov	bl, 83h
	jmp	short NEW_OPERAND_KIND
; TYPE_QWORD: the type keyword QWORD as an expression term (before an operand, as in QWORD PTR): a
; new operand of kind 84h (NEW_OPERAND_KIND).
TYPE_QWORD:	mov	bl, 84h
	jmp	short NEW_OPERAND_KIND
; TYPE_PWORD: the type keywords PWORD and FWORD as expression terms (before an operand, as in
; PWORD PTR): a new operand of kind 85h (NEW_OPERAND_KIND).
TYPE_PWORD:	mov	bl, 85h
	jmp	short NEW_OPERAND_KIND
; TYPE_TBYTE: the type keyword TBYTE as an expression term (before an operand, as in TBYTE PTR): a
; new operand of kind 86h (NEW_OPERAND_KIND).
TYPE_TBYTE:	mov	bl, 86h
	jmp	short NEW_OPERAND_KIND
; TYPE_SHORT: the type keyword SHORT as an expression term (before an operand): a new operand of
; kind 87h (NEW_OPERAND_KIND).
TYPE_SHORT:	mov	bl, 87h
	jmp	short NEW_OPERAND_KIND
; TYPE_PROC: the type keyword PROC as an expression term (before an operand): FAR (kind 89h) when
; MODELF_FAR_CODE (far code) is set, else NEAR (88h); also the default distance of a PROC
; statement without a type (DIR_PROC (*1), NAMED_PROC (*1)).
TYPE_PROC:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_FAR_CODE
	jne	@@1
; TYPE_NEAR, TYPE_FAR: the type keywords NEAR and FAR (TYPE_PROC picks one by the model).
TYPE_NEAR	label	near
	mov	bl, 88h
	jmp	short NEW_OPERAND_KIND
TYPE_FAR	label	near
@@1:	mov	bl, 89h
; NEW_OPERAND_KIND: a new operand of kind BL.
NEW_OPERAND_KIND:	call	NEW_OPERAND
	mov	byte ptr es:[OPND_SIZE], bl
	xor	al, al
	ret
; OPERAND_STRUC_TYPE, OPERAND_SIZED_TYPE, OPERAND_UNDEFINED_TYPE: names as type terms. From
; EXPR_TYPE_PREFIX: a structure name gives a new operand of kind 8Ah with the structure in
; OPND_TYPE (its use noted for the cross-reference); a record name gives a new operand of the
; record's size kind (RECORD_TYPE_INFO's BL less 0A0h). From TYPE_OR_NAME: a name that is no
; type (yet) gives a new operand with the name in OPND_SYMBOL, LINEF_FORWARD_REF (forward
; reference) being set unless PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND are set.
OPERAND_STRUC_TYPE:	push	ax
	call	NEW_OPERAND
	pop	ax
	mov	byte ptr es:[OPND_SIZE], TC_TYPED+TC_STRUC
	mov	word ptr es:[OPND_TYPE], ax
	mov	bx, ax
	call	XREF_NOTE_USE
	xor	al, al
	ret
OPERAND_SIZED_TYPE:	mov	es, ax
	call	RECORD_TYPE_INFO
	push	bx
	call	NEW_OPERAND
	pop	bx
	sub	bl, 0A0h
	mov	byte ptr es:[OPND_SIZE], bl
	xor	al, al
	ret
OPERAND_UNDEFINED_TYPE:	mov	bx, ax
	call	NEW_OPERAND
	mov	word ptr es:[OPND_SYMBOL], bx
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
	cmp	byte ptr es:[OPND_SIZE], TC_TYPED+TC_STRUC
	jne	@@1
	mov	es, word ptr es:[OPND_TYPE]
	mov	ax, word ptr ds:[MIDDLE_OPERAND]
	call	FIND_STRUC_MEMBER
	je	@@2
	mov	es, word ptr ds:[LEFT_OPERAND]
	sub	bl, 0A0h
	mov	byte ptr es:[OPND_SIZE], bl
	mov	word ptr es:[OPND_TYPE], cx
	add	word ptr es:[OPND_VALUE], ax
	adc	word ptr es:[OPND_VALUE_HIGH], dx
	call	CHECK_VALUE_SIGN
@@1:	jmp	LEFT_OPERAND_OK
@@2:	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr es:[OPND_TYPE]
	mov	word ptr es:[OPND_SYMBOL], ax
	call	NOTE_UNDEFINED
	jmp	LEFT_OPERAND_OK
; TRIAL_FAIL_OR_COLON: the "segment:" override operator (Ideal and MASM); in a trial parse, unless
; MODEF_NOQUIRKS is set, the trial is given up at once (carry, SP from TRIAL_PARSE_SP).
TRIAL_FAIL_OR_COLON:	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0
	je	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	jne	@@1
	stc
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]
	ret
@@1:	call	SET_OPERANDS
	test	byte ptr es:[OPND_STATE], OPSTF_OFFSET
	je	@@2
	call	OPERAND_VALUE_FORM
	and	byte ptr es:[OPND_STATE], not OPSTF_OFFSET
@@2:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_SCALAR
	call	CHECK_OVERRIDE_OPERAND
	mov	es, word ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@3
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@3
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	jne	@@3
	call	@@3
	and	byte ptr es:[OPND_FLAGS], not OPNDF_RELOCATABLE
	and	byte ptr es:[OPND_SIZE], not TC_TYPED
	xor	ax, ax
	mov	word ptr es:[OPND_OVERRIDE], ax
	mov	word ptr es:[OPND_FRAME], ax
	mov	word ptr es:[OPND_SEGMENT], ax
	mov	byte ptr es:[OPND_RELOC], al
	ret
@@3:	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[OPND_FLAGS]
	test	al, OPNDF_RELOCATABLE
	je	@@4
	test	al, OPNDF_REGISTER
	jne	@@5
	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	cmp	al, 4
	jne	@@5
@@4:	mov	es, word ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@6
	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	cmp	al, 4
	jb	@@6
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@7
@@5:	mov	cx, E_NEED_SEGMENT_OR_GROUP
	call	ERROR_REPORT_CLEAR
@@6:	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	CHECK_POINTER_KIND
	mov	es, word ptr ds:[LEFT_OPERAND]
	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	je	@@8
	mov	ax, word ptr es:[OPND_BASE]
	call	IS_REGISTER_SYMBOL
	je	@@9
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	word ptr es:[OPND_OVERRIDE], 0
	mov	cx, E_ILLEGAL_OVERRIDE_REGISTER
	call	ERROR_REPORT_IF
@@7:	jmp	RIGHT_OPERAND_OK
@@8:	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	word ptr es:[OPND_OVERRIDE], 0
	jmp	short @@11
@@9:	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	word ptr es:[OPND_OVERRIDE], ax
	mov	word ptr es:[OPND_ASSUME_REG], ax
	mov	es, ax
	call	SYMBOL_CURRENT_VALUE
	mov	ds, ax
	mov	es, word ptr ss:[LEFT_OPERAND]
	mov	ax, word ptr ds:[OPND_SYMBOL]
	mov	word ptr es:[OPND_SYMBOL], ax
	and	ax, ax
	je	@@10
	push	ds
	push	ss
	pop	ds
	call	NOTE_UNDEFINED
	pop	ds
@@10:	mov	ax, word ptr ds:[OPND_VALUE]
	add	word ptr es:[OPND_VALUE], ax
	mov	ax, word ptr ds:[OPND_VALUE_HIGH]
	adc	word ptr es:[OPND_VALUE_HIGH], ax
	mov	al, byte ptr ds:[OPND_VALUE_TOP]
	adc	byte ptr es:[OPND_VALUE_TOP], al
	mov	al, byte ptr ds:[OPND_FLAGS]
	and	al, OPNDF_RELOCATABLE
	or	byte ptr es:[OPND_FLAGS], al
	mov	al, byte ptr ds:[OPND_RELOC]
	mov	byte ptr es:[OPND_RELOC], al
	mov	ax, word ptr ds:[OPND_STRUC]
	mov	word ptr es:[OPND_STRUC], ax
	mov	ax, word ptr ds:[OPND_FRAME]
	mov	word ptr es:[OPND_FRAME], ax
	mov	ax, word ptr ds:[OPND_SEGMENT]
	mov	word ptr es:[OPND_SEGMENT], ax
	push	ss
	pop	ds
	call	CHECK_VALUE_SIGN
@@11:	mov	ax, word ptr ds:[LEFT_OPERAND]
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	OPERAND_TO_POINTER
	call	OPERAND_FRAME
	jmp	RIGHT_OPERAND_OK
; EVAL_SYMTYPE, EVAL_DOT_TYPE, SYMTYPE_BITS: SYMTYPE's and .TYPE's values: the SYMTYPE/.TYPE
; attribute byte of the left operand (EVAL_SYMTYPE keeps its +6 symbol, the forward-reference
; mark; EVAL_DOT_TYPE's operand is parsed with errors held off).
EVAL_SYMTYPE:	call	SET_LEFT_OPERAND
	push	word ptr es:[OPND_SYMBOL]
	call	SYMTYPE_BITS
	pop	word ptr es:[OPND_SYMBOL]
	jmp	LEFT_OPERAND_OK
EVAL_DOT_TYPE:	call	SET_LEFT_OPERAND
	call	SYMTYPE_BITS
	jmp	LEFT_OPERAND_OK
SYMTYPE_BITS:	xor	cl, cl
	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@9
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@1
	mov	ax, word ptr es:[OPND_SEGMENT]
	call	IS_EXTERNAL_SYMBOL
	je	@@1
	or	cl, 80h
@@1:	mov	al, byte ptr es:[OPND_SIZE]
	test	al, TC_TYPED
	je	@@5
	cmp	al, TC_TYPED+TC_SHORT
	jb	@@3
	cmp	al, TC_TYPED+TC_STRUC
	jae	@@3
	test	byte ptr es:[OPND_STATE], OPSTF_OFFSET
	je	@@2
	or	cl, 4
@@2:	or	cl, 21h
	jmp	short @@9
@@3:	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	jne	@@6
	test	byte ptr es:[OPND_STATE], OPSTF_OFFSET
	jne	@@4
	or	cl, 2Ah
	jmp	short @@9
@@4:	or	cl, 26h
	jmp	short @@9
@@5:	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	cmp	al, 4
	jne	@@7
@@6:	or	cl, 20h
	jmp	short @@9
@@7:	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	jne	@@8
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	jne	@@9
	or	cl, 24h
	jmp	short @@9
@@8:	test	word ptr es:[OPND_FLAGS], OPNDF_MEMORY+OPSTF_BRACKETS*256
	jne	@@6
	or	cl, 30h
@@9:	push	cx
	call	CLEAR_OPERAND
	pop	cx
	mov	byte ptr es:[OPND_VALUE], cl
	jmp	LEFT_OPERAND_OK
; EXPR_OR, EXPR_XOR, EXPR_AND, EXPR_NOT: the bitwise operators on the operands at LEFT_OPERAND and
; RIGHT_OPERAND (NOT: on one).
EXPR_OR:	call	SCALAR_OPERANDS
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr es:[OPND_VALUE]
	mov	bx, word ptr es:[OPND_VALUE_HIGH]
	mov	dl, byte ptr es:[OPND_VALUE_TOP]
	mov	es, word ptr ds:[RIGHT_OPERAND]
	or	word ptr es:[OPND_VALUE], ax
	or	word ptr es:[OPND_VALUE_HIGH], bx
	or	byte ptr es:[OPND_VALUE_TOP], dl
	jmp	INHERIT_TYPE_JUMP
EXPR_XOR:	call	SCALAR_OPERANDS
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr es:[OPND_VALUE]
	mov	bx, word ptr es:[OPND_VALUE_HIGH]
	mov	dl, byte ptr es:[OPND_VALUE_TOP]
	mov	es, word ptr ds:[RIGHT_OPERAND]
	xor	word ptr es:[OPND_VALUE], ax
	xor	word ptr es:[OPND_VALUE_HIGH], bx
	xor	byte ptr es:[OPND_VALUE_TOP], dl
	jmp	INHERIT_TYPE_JUMP
EXPR_AND:	call	SCALAR_OPERANDS
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr es:[OPND_VALUE]
	mov	bx, word ptr es:[OPND_VALUE_HIGH]
	mov	dl, byte ptr es:[OPND_VALUE_TOP]
	mov	es, word ptr ds:[RIGHT_OPERAND]
	and	word ptr es:[OPND_VALUE], ax
	and	word ptr es:[OPND_VALUE_HIGH], bx
	and	byte ptr es:[OPND_VALUE_TOP], dl
	jmp	INHERIT_TYPE_JUMP
EXPR_NOT:	call	SET_LEFT_OPERAND
	call	NEED_SCALAR
	call	CHECK_OPERAND_SIZE
	call	NEED_ABSOLUTE
	not	word ptr es:[OPND_VALUE]
	not	word ptr es:[OPND_VALUE_HIGH]
	not	byte ptr es:[OPND_VALUE_TOP]
	jmp	LEFT_OPERAND_OK
; EXPR_EQ, EXPR_NE, EXPR_LT, EXPR_LE, EXPR_GT, EXPR_GE: compare the operands at LEFT_OPERAND and
; RIGHT_OPERAND (their difference, through EXPR_SUB): true is FFFFFFFFh, false 0 (SET_TRUTH).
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
SET_TRUTH:	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], ax
	mov	byte ptr es:[OPND_VALUE_TOP], al
	jmp	LEFT_OPERAND_OK
; DIFFERENCE_FLAGS: the flags of the difference EXPR_SUB left in the operand ES, for the
; comparisons. A nonzero difference (only the low word is tested unless Ideal mode or .386,
; MODEF_P386+MODEF_IDEAL) gives ZF clear and CF = the sign (bit 0 of OPND_VALUE_TOP). A zero one
; clears OPND_FLAGS bits 4-6 and the registers decide, CF clear: none, ZF set; a scaled one (bit 5)
; or a base without an index, ZF clear; a base and an index, ZF from comparing OPND_BASE with
; OPND_INDEX.
DIFFERENCE_FLAGS:	mov	ax, word ptr es:[OPND_VALUE]
	test	word ptr ds:[MODE_FLAGS], MODEF_P386+MODEF_IDEAL
	jne	@@1
	and	ax, ax
	jmp	short @@2
@@1:	or	ax, word ptr es:[OPND_VALUE_HIGH]
@@2:	je	@@5
	mov	al, byte ptr es:[OPND_VALUE_TOP]
	rcr	al, 1
	ret
@@5:	mov	al, byte ptr es:[OPND_FLAGS]
	and	byte ptr es:[OPND_FLAGS], not (OPNDF_INDEX+OPNDF_SCALE+OPNDF_REGISTER)
	test	al, OPNDF_SCALE
	jne	@@4
	test	al, OPNDF_REGISTER
	je	@@4
	test	al, OPNDF_INDEX
	je	@@3
	mov	ax, word ptr es:[OPND_BASE]
	cmp	ax, word ptr es:[OPND_INDEX]
	clc
	ret
@@3:	xor	al, al
	dec	al
@@4:	clc
	ret
; EXPR_ADD: the sum of the operands at LEFT_OPERAND and RIGHT_OPERAND: two relocatable quantities
; cannot be added.
EXPR_ADD:	call	SET_OPERANDS
	mov	es, word ptr ds:[LEFT_OPERAND]
	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@1
	call	NEED_SCALAR
	call	ERROR_IF_MEMORY
	mov	es, word ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@4
	call	NEED_SCALAR
	call	ERROR_IF_MEMORY
	call	SAME_SIZE_IF_KNOWN
	jmp	short @@5
@@1:	mov	es, word ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@3
@@2:	call	NEED_SCALAR
	call	CHECK_OPERAND_SIZE
	call	ERROR_IF_MEMORY
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[OPND_SIZE]
	mov	dx, word ptr es:[OPND_TYPE]
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	mov	word ptr es:[OPND_TYPE], dx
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
	mov	es, word ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	mov	es, word ptr ds:[LEFT_OPERAND]
	je	@@7
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@7
	mov	cx, E_CANT_ADD_RELATIVE
	call	ERROR_REPORT_CLEAR
@@7:	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	ds, word ptr ds:[LEFT_OPERAND]
	test	byte ptr ds:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@8
	or	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	mov	al, byte ptr ds:[OPND_RELOC]
	mov	byte ptr es:[OPND_RELOC], al
	mov	ax, word ptr ds:[OPND_STRUC]
	mov	word ptr es:[OPND_STRUC], ax
	mov	ax, word ptr ds:[OPND_FRAME]
	mov	word ptr es:[OPND_FRAME], ax
	mov	ax, word ptr ds:[OPND_SEGMENT]
	mov	word ptr es:[OPND_SEGMENT], ax
	mov	ax, word ptr ds:[OPND_FIELD_16]
	mov	word ptr es:[OPND_FIELD_16], ax
@@8:	mov	ax, word ptr ds:[OPND_OVERRIDE]
	and	ax, ax
	je	@@9
	mov	word ptr es:[OPND_OVERRIDE], ax
@@9:	mov	ax, word ptr ds:[OPND_VALUE]
	add	word ptr es:[OPND_VALUE], ax
	mov	ax, word ptr ds:[OPND_VALUE_HIGH]
	adc	word ptr es:[OPND_VALUE_HIGH], ax
	mov	al, byte ptr ds:[OPND_VALUE_TOP]
	adc	byte ptr es:[OPND_VALUE_TOP], al
	mov	al, byte ptr ds:[OPND_STATE]
	and	al, OPSTF_ADDR16+OPSTF_ADDR32
	or	byte ptr es:[OPND_STATE], al
	mov	ax, ss
	mov	ds, ax
	call	CHECK_VALUE_SIGN
	jmp	RIGHT_OPERAND_OK
; EXPR_SUB: the difference of the operands at LEFT_OPERAND and RIGHT_OPERAND: relocatable quantities
; must be in the same segment.
EXPR_SUB:	call	SET_OPERANDS
	mov	es, word ptr ds:[LEFT_OPERAND]
	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@3
	call	NEED_SCALAR
	call	CHECK_OPERAND_SIZE
	call	ERROR_IF_MEMORY
	call	INHERIT_OVERRIDE_CHECK
	call	INHERIT_TYPE_CHECK
	mov	es, word ptr ds:[RIGHT_OPERAND]
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	test	byte ptr es:[OPND_SIZE], TC_TYPED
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
	mov	es, word ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@5
	call	NEED_SCALAR
	call	CHECK_OPERAND_SIZE
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@4
	call	NEED_PLAIN_VALUE
@@4:	call	INHERIT_OVERRIDE
	call	INHERIT_TYPE
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[OPND_SIZE]
	mov	dx, word ptr es:[OPND_TYPE]
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	mov	word ptr es:[OPND_TYPE], dx
	jmp	short @@7
@@5:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@6
	mov	al, byte ptr es:[OPND_SIZE]
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	call	CHECK_NO_REGISTERS
@@6:	and	byte ptr es:[OPND_STATE], not OPSTF_SEGMENT_PART
	xor	ax, ax
	mov	word ptr es:[OPND_ASSUME_SEGMENT], ax
	mov	word ptr es:[OPND_ASSUME_FRAME], ax
	mov	word ptr es:[OPND_ASSUME_REG], ax
	mov	word ptr es:[OPND_TYPE], ax
	mov	byte ptr es:[OPND_SIZE], TC_NONE
@@7:	call	ADD_REGISTERS
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	je	@@10
	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@8
	mov	bx, word ptr es:[OPND_SEGMENT]
	mov	cx, word ptr es:[OPND_FRAME]
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	ah, byte ptr es:[OPND_RELOC]
	and	ah, 7
	je	@@9
	cmp	cx, word ptr es:[OPND_FRAME]
	jne	@@9
	cmp	bx, word ptr es:[OPND_SEGMENT]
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
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	@@16
	and	byte ptr es:[OPND_RELOC], 0F8h
	or	byte ptr es:[OPND_RELOC], 2
	mov	ds, word ptr ds:[LEFT_OPERAND]
	jmp	@@14
@@8:	jmp	short @@12
@@9:	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	cx, E_CANT_SUBTRACT_RELATIVE
	call	ERROR_REPORT_CLEAR
	jmp	short @@13
@@10:	mov	ds, word ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr ds:[OPND_FLAGS]
	and	al, OPNDF_RELOCATABLE
	or	byte ptr es:[OPND_FLAGS], al
	mov	al, byte ptr ds:[OPND_RELOC]
	mov	byte ptr es:[OPND_RELOC], al
	mov	ax, word ptr ds:[OPND_STRUC]
	mov	word ptr es:[OPND_STRUC], ax
	mov	ax, word ptr ds:[OPND_SEGMENT]
	mov	word ptr es:[OPND_SEGMENT], ax
	mov	ax, word ptr ds:[OPND_FRAME]
	mov	word ptr es:[OPND_FRAME], ax
	mov	ax, word ptr ds:[OPND_FIELD_16]
	mov	word ptr es:[OPND_FIELD_16], ax
	jmp	short @@14
@@11:	cmp	al, ah
	jne	@@9
	mov	ax, bx
	call	IS_EXTERNAL_SYMBOL
	jne	@@9
	mov	ax, word ptr es:[OPND_SEGMENT]
	call	IS_EXTERNAL_SYMBOL
	je	@@9
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	word ptr es:[OPND_FRAME], ax
	mov	word ptr es:[OPND_SEGMENT], ax
	mov	byte ptr es:[OPND_SIZE], TC_NONE
	mov	word ptr es:[OPND_TYPE], 0
	mov	ds, word ptr ds:[LEFT_OPERAND]
	jmp	short @@14
@@12:	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], TC_NONE
	mov	word ptr es:[OPND_TYPE], 0
@@13:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	@@16
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	@@16
	xor	ax, ax
	and	byte ptr es:[OPND_FLAGS], not OPNDF_RELOCATABLE
	mov	byte ptr es:[OPND_RELOC], al
	mov	word ptr es:[OPND_FRAME], ax
	mov	word ptr es:[OPND_SEGMENT], ax
	mov	ds, word ptr ds:[LEFT_OPERAND]
@@14:	mov	ax, word ptr ds:[OPND_OVERRIDE]
	and	ax, ax
	je	@@15
	mov	word ptr es:[OPND_OVERRIDE], ax
@@15:	mov	ax, word ptr ds:[OPND_VALUE]
	sub	ax, word ptr es:[OPND_VALUE]
	mov	word ptr es:[OPND_VALUE], ax
	mov	ax, word ptr ds:[OPND_VALUE_HIGH]
	sbb	ax, word ptr es:[OPND_VALUE_HIGH]
	mov	word ptr es:[OPND_VALUE_HIGH], ax
	mov	al, byte ptr ds:[OPND_VALUE_TOP]
	sbb	al, byte ptr es:[OPND_VALUE_TOP]
	mov	byte ptr es:[OPND_VALUE_TOP], al
	mov	al, byte ptr ds:[OPND_STATE]
	and	al, OPSTF_ADDR16+OPSTF_ADDR32
	or	byte ptr es:[OPND_STATE], al
	mov	ax, ss
	mov	ds, ax
	call	CHECK_VALUE_SIGN
	jmp	RIGHT_OPERAND_OK
@@16:	mov	ax, word ptr es:[OPND_FIELD_16]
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
	add	word ptr es:[OPND_VALUE], ax
	adc	word ptr es:[OPND_VALUE_HIGH], dx
	adc	byte ptr es:[OPND_VALUE_TOP], cl
	mov	word ptr es:[OPND_FIELD_16], 0
	jmp	CHECK_VALUE_SIGN
; EXPR_MUL, EXPR_DIV, EXPR_MOD: the product, quotient or remainder of the operands at LEFT_OPERAND
; and RIGHT_OPERAND, the result in the right operand. EXPR_DIV and EXPR_MOD take plain numbers only.
; EXPR_MUL also takes a register operand (OPNDF_REGISTER) times a number, for a scaled index:
; the result keeps the register (OPND_BASE) and its OPND_SCALE is multiplied by the number (not
; when the right operand is bracketed, OPSTF_BRACKETS); a scale that does not fit a signed word
; is "Arithmetic overflow" and becomes 1, and OPNDF_SCALE marks a scale other than 1. Without
; Ideal mode or .386 EXPR_MUL's values must fit 16 signed bits (CHECK_SIGNED_16), else 32
; (CHECK_RANGE_32).
EXPR_MUL:	call	SET_OPERANDS
	call	INHERIT_OVERRIDE_CHECK
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_SCALAR
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	NEED_SCALAR
	call	SAME_SIZE_IF_KNOWN
	mov	es, word ptr ds:[LEFT_OPERAND]
	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	je	@@1
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	NEED_ABSOLUTE
	mov	es, word ptr ds:[LEFT_OPERAND]
	jmp	short @@2
@@1:	call	NEED_ABSOLUTE
	mov	es, word ptr ds:[RIGHT_OPERAND]
@@2:	call	CHECK_MUL_OPERANDS
	test	word ptr ds:[MODE_FLAGS], MODEF_P386+MODEF_IDEAL
	jne	@@4
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	CHECK_SIGNED_16
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	CHECK_SIGNED_16
@@3:	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	ds, word ptr ds:[LEFT_OPERAND]
	test	byte ptr ds:[OPND_FLAGS], OPNDF_REGISTER
	je	@@5
	mov	ax, word ptr ds:[OPND_BASE]
	mov	word ptr es:[OPND_BASE], ax
	or	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	mov	ax, word ptr ds:[OPND_SCALE]
	mov	cx, word ptr es:[OPND_VALUE]
	mov	di, word ptr es:[OPND_VALUE_HIGH]
	mov	bl, byte ptr es:[OPND_VALUE_TOP]
	jmp	short @@6
@@4:	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	CHECK_RANGE_32
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	CHECK_RANGE_32
	jmp	@@3
@@5:	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	je	@@10
	mov	ax, word ptr es:[OPND_SCALE]
	mov	cx, word ptr ds:[OPND_VALUE]
	mov	di, word ptr ds:[OPND_VALUE_HIGH]
	mov	bl, byte ptr ds:[OPND_VALUE_TOP]
@@6:	cwd
	mov	bh, dl
	push	ss
	pop	ds
	test	byte ptr es:[OPND_STATE], OPSTF_BRACKETS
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
@@8:	mov	word ptr es:[OPND_SCALE], ax
	cmp	ax, 1
	je	@@9
	or	byte ptr es:[OPND_FLAGS], OPNDF_SCALE
@@9:	mov	ds, word ptr ds:[LEFT_OPERAND]
@@10:	mov	al, byte ptr ds:[OPND_STATE]
	and	al, OPSTF_ADDR16+OPSTF_ADDR32
	or	byte ptr es:[OPND_STATE], al
	mov	ax, word ptr ds:[OPND_VALUE]
	mov	dx, word ptr ds:[OPND_VALUE_HIGH]
	mov	bh, byte ptr ds:[OPND_VALUE_TOP]
	mov	cx, word ptr es:[OPND_VALUE]
	mov	di, word ptr es:[OPND_VALUE_HIGH]
	mov	bl, byte ptr es:[OPND_VALUE_TOP]
	push	ss
	pop	ds
	call	SIGNED_MUL
	jmp	short SET_RIGHT_VALUE
; EXPR_DIV: DIV: the left operand divided by the right (both scalars within 32 bits), the result in
; the
; right operand.
EXPR_DIV:	call	SCALAR_OPERANDS
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	CHECK_RANGE_32
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	CHECK_RANGE_32
	mov	ax, word ptr es:[OPND_VALUE]
	mov	dx, word ptr es:[OPND_VALUE_HIGH]
	mov	bh, byte ptr es:[OPND_VALUE_TOP]
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	cx, word ptr es:[OPND_VALUE]
	mov	di, word ptr es:[OPND_VALUE_HIGH]
	mov	bl, byte ptr es:[OPND_VALUE_TOP]
	call	SIGNED_DIV
	jmp	short SET_RIGHT_VALUE
; EXPR_MOD: MOD: the remainder of the left operand by the right (both scalars within 32 bits), the
; result
; in the right operand.
EXPR_MOD:	call	SCALAR_OPERANDS
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	CHECK_RANGE_32
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	CHECK_RANGE_32
	mov	ax, word ptr es:[OPND_VALUE]
	mov	dx, word ptr es:[OPND_VALUE_HIGH]
	mov	bh, byte ptr es:[OPND_VALUE_TOP]
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	cx, word ptr es:[OPND_VALUE]
	mov	di, word ptr es:[OPND_VALUE_HIGH]
	mov	bl, byte ptr es:[OPND_VALUE_TOP]
	call	SIGNED_MOD
; SET_RIGHT_VALUE: the right operand's value := the 5-byte number at BX.
SET_RIGHT_VALUE:	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	ax, word ptr [bx]
	mov	word ptr es:[OPND_VALUE], ax
	mov	ax, word ptr [bx+2]
	mov	word ptr es:[OPND_VALUE_HIGH], ax
	mov	al, byte ptr [bx+4]
	mov	byte ptr es:[OPND_VALUE_TOP], al
	call	CHECK_VALUE_SIGN
	jmp	INHERIT_TYPE_JUMP
; EXPR_SHR: SHR: the left operand shifted right by the right one; a negative count shifts left
; instead.
EXPR_SHR:	call	SCALAR_OPERANDS
	mov	es, word ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[OPND_VALUE_TOP], 1
	je	SHIFT_RIGHT
	xor	ax, ax
	not	word ptr es:[OPND_VALUE]
	not	word ptr es:[OPND_VALUE_HIGH]
	add	word ptr es:[OPND_VALUE], 1
	adc	word ptr es:[OPND_VALUE_HIGH], ax
	adc	byte ptr es:[OPND_VALUE_TOP], al
	jmp	SHIFT_LEFT
; SHIFT_RIGHT: the left operand's value shifted right by the right operand's count (a count of 32 or
; more
; gives its sign fill), stored in the right operand.
SHIFT_RIGHT:	cmp	word ptr es:[OPND_VALUE_HIGH], 0
	jne	@@2
	mov	cx, word ptr es:[OPND_VALUE]
	cmp	cx, 20h
	jae	@@2
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr es:[OPND_VALUE]
	mov	bx, word ptr es:[OPND_VALUE_HIGH]
@@1:	jcxz	@@3
	mov	dh, byte ptr es:[OPND_VALUE_TOP]
	shr	dh, 1
	rcr	bx, 1
	rcr	ax, 1
	dec	cx
	jmp	@@1
@@2:	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[OPND_VALUE_TOP]
	mov	ah, al
	mov	bx, ax
@@3:	mov	cl, byte ptr es:[OPND_VALUE_TOP]
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], bx
	mov	byte ptr es:[OPND_VALUE_TOP], cl
	jmp	INHERIT_TYPE_JUMP
; EXPR_SHL, EXPR_SHR: shift the left operand by the right one, the result in the right operand (a
; negative count, bit 0 of OPND_VALUE_TOP, is negated and shifts the other way; SHIFT_LEFT and
; SHIFT_RIGHT do the work). SHIFT_RIGHT gives the sign fill for a count past 31. SHIFT_LEFT shifts
; the low 32 bits, 0 for a count past 31; without Ideal mode or .386 (MODEF_P386+MODEF_IDEAL) its
; result's high word is the left operand's own, unshifted; then unless MODEF_NOQUIRKS is set
; its top byte is cleared, and without .386 its high word too.
EXPR_SHL:	call	SCALAR_OPERANDS
	mov	es, word ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[OPND_VALUE_TOP], 1
	je	SHIFT_LEFT
	xor	ax, ax
	not	word ptr es:[OPND_VALUE]
	not	word ptr es:[OPND_VALUE_HIGH]
	add	word ptr es:[OPND_VALUE], 1
	adc	word ptr es:[OPND_VALUE_HIGH], ax
	adc	byte ptr es:[OPND_VALUE_TOP], al
	jmp	SHIFT_RIGHT
SHIFT_LEFT:	cmp	word ptr es:[OPND_VALUE_HIGH], 0
	jne	@@2
	mov	cx, word ptr es:[OPND_VALUE]
	cmp	cx, 20h
	jae	@@2
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr es:[OPND_VALUE]
	mov	bx, word ptr es:[OPND_VALUE_HIGH]
@@1:	jcxz	@@3
	shl	ax, 1
	rcl	bx, 1
	dec	cx
	jmp	@@1
@@2:	mov	es, word ptr ds:[LEFT_OPERAND]
	xor	ax, ax
	mov	bx, ax
	mov	byte ptr es:[OPND_VALUE_TOP], al
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_P386+MODEF_IDEAL
	jne	@@4
	mov	bx, word ptr es:[OPND_VALUE_HIGH]
@@4:	mov	cl, byte ptr es:[OPND_VALUE_TOP]
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	word ptr es:[OPND_VALUE], ax
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	jne	@@5
	xor	cl, cl
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@5
	xor	bx, bx
@@5:	mov	word ptr es:[OPND_VALUE_HIGH], bx
	mov	byte ptr es:[OPND_VALUE_TOP], cl
	jmp	INHERIT_TYPE_JUMP
; NEGATE_OPERAND: unary minus applied to the operand.
NEGATE_OPERAND:	mov	word ptr ds:[LEFT_OPERAND], es
	call	NEED_SCALAR
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@1
	call	NEED_ABSOLUTE
	mov	byte ptr es:[OPND_SIZE], TC_NONE
@@1:	test	byte ptr es:[OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@2
	xor	byte ptr es:[OPND_FLAGS], OPNDF_NEGATIVE
	jmp	LEFT_OPERAND_OK
@@2:	not	word ptr es:[OPND_VALUE]
	not	word ptr es:[OPND_VALUE_HIGH]
	add	word ptr es:[OPND_VALUE], 1
	adc	word ptr es:[OPND_VALUE_HIGH], 0
	not	byte ptr es:[OPND_VALUE_TOP]
	call	CHECK_VALUE_SIGN
	jmp	LEFT_OPERAND_OK
; HIGH_OPERAND, HIGH_BODY, LOW_OPERAND, LOW_BODY: HIGH and LOW: the operand made a byte of its
; value (a relocatable one gets a high or low byte fixup).
HIGH_OPERAND:	call	OPERAND_VALUE_FORM
HIGH_BODY:	call	SCALAR_LEFT_CHECK
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@2
	mov	ax, word ptr es:[OPND_VALUE]
	or	al, byte ptr es:[OPND_VALUE_TOP]
	or	ax, word ptr es:[OPND_VALUE_HIGH]
	je	@@1
	mov	cx, E_ILLEGAL_USE_OF_CONSTANT
	call	VALUE_ERROR
@@1:	add	byte ptr es:[OPND_RELOC], 5
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	je	@@2
	test	word ptr ds:[WARNING_FLAGS], WARNF_TPI
	je	@@2
	mov	cx, E_IGNORED_IN_TPASCAL+ERRF_WARNING
	call	ERROR_REPORT_IF
@@2:	mov	al, byte ptr es:[OPND_VALUE+1]
	xor	ah, ah
	mov	word ptr es:[OPND_VALUE], ax
	xor	ax, ax
	mov	word ptr es:[OPND_VALUE_HIGH], ax
	mov	byte ptr es:[OPND_VALUE_TOP], ah
	jmp	LEFT_OPERAND_OK
LOW_OPERAND:	call	OPERAND_VALUE_FORM
LOW_BODY:	call	SCALAR_LEFT_CHECK
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@1
	add	byte ptr es:[OPND_RELOC], 4
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	je	@@1
	test	word ptr ds:[WARNING_FLAGS], WARNF_TPI
	je	@@1
	mov	cx, E_IGNORED_IN_TPASCAL+ERRF_WARNING
	call	ERROR_REPORT_IF
@@1:	xor	ax, ax
	mov	byte ptr es:[OPND_VALUE+1], al
	mov	word ptr es:[OPND_VALUE_HIGH], ax
	mov	byte ptr es:[OPND_VALUE_TOP], al
	jmp	LEFT_OPERAND_OK
; EVAL_OFFSET, EVAL_SEG, EVAL_SIZE, EVAL_LENGTH: the values of OFFSET, SEG, SIZE and LENGTH.
EVAL_OFFSET:	call	POINTER_LEFT
	call	OFFSET_BODY
	jmp	LEFT_OPERAND_OK
; OFFSET_OPERAND: the unary OFFSET: OPSTF_OFFSET set, OFFSET itself applied later by
; OPERAND_RESOLVE; in a trial parse, unless MODEF_NOQUIRKS is set, the trial is given up at
; once (carry, SP from TRIAL_PARSE_SP); else AL = 0.
OFFSET_OPERAND:	or	byte ptr es:[OPND_STATE], OPSTF_OFFSET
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
OPERAND_VALUE_FORM:	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@2
	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	cmp	al, 4
	jne	@@1
	mov	ax, word ptr es:[OPND_FRAME]
	push	es
	mov	es, ax
	call	SEGMENT_FRAME
	pop	es
	mov	word ptr es:[OPND_FRAME], cx
	and	byte ptr es:[OPND_RELOC], 0F8h
	or	byte ptr es:[OPND_RELOC], 1
@@1:	ret
@@2:	mov	al, byte ptr es:[OPND_SIZE]
	mov	cx, word ptr es:[OPND_TYPE]
	mov	byte ptr es:[OPND_PTR_SIZE], al
	mov	word ptr es:[OPND_PTR_TYPE], cx
	or	byte ptr es:[OPND_STATE], OPSTF_PTR_TYPE
	mov	byte ptr es:[OPND_SIZE], TC_NONE
	mov	word ptr es:[OPND_TYPE], 0
; OFFSET_BODY: OFFSET's operand: its segment association dropped (OPSTF_SEGMENT_PART cleared;
; OPND_ASSUME_SEGMENT, OPND_ASSUME_REG, OPND_ASSUME_FRAME, OPND_OVERRIDE and OPND_FIELD_16
; zeroed), its value, kind and type kept; AX = 0. The tests of AL for 2 and 3 come after "xor ax,
; ax", so the address-kind changes they guard never run.
OFFSET_BODY:	and	byte ptr es:[OPND_STATE], not OPSTF_SEGMENT_PART
	xor	ax, ax
	mov	word ptr es:[OPND_ASSUME_SEGMENT], ax
	mov	word ptr es:[OPND_ASSUME_REG], ax
	mov	word ptr es:[OPND_ASSUME_FRAME], ax
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@2
	cmp	al, 2
	jne	@@1
	and	byte ptr es:[OPND_FLAGS], not OPNDF_RELOCATABLE
	xor	ax, ax
	mov	byte ptr es:[OPND_RELOC], al
	mov	word ptr es:[OPND_FRAME], ax
	mov	word ptr es:[OPND_SEGMENT], ax
	jmp	short @@2
@@1:	cmp	al, 3
	jne	@@2
	sub	byte ptr es:[OPND_RELOC], 2
	call	OPERAND_FRAME
@@2:	xor	ax, ax
	mov	word ptr es:[OPND_OVERRIDE], ax
	mov	word ptr es:[OPND_FIELD_16], ax
	ret
; SEG_OPERAND: SEG applied (a segment value already is one).
SEG_OPERAND:	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	EVAL_SEG
	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	cmp	al, 4
	jne	EVAL_SEG
	ret
; EVAL_SEG: SEG's value: the operand's value becomes its segment word (OPND_FIELD_16,
; sign-extended), and a relocatable operand gets address kind 4 (a segment value) and stays
; relocatable; the override, the segment word, the register flags, base and index, the assumes and
; the PTR type are cleared, OPND_SCALE set to 1 and the address size (OPND_STATE bits 0-1) to
; 16-bit.
EVAL_SEG:	call	POINTER_LEFT
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@1
	and	byte ptr es:[OPND_RELOC], 0F8h
	or	byte ptr es:[OPND_RELOC], 4
@@1:	mov	ax, word ptr es:[OPND_FIELD_16]
	cwd
	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], dx
	mov	byte ptr es:[OPND_VALUE_TOP], dl
	xor	ax, ax
	mov	word ptr es:[OPND_OVERRIDE], ax
	mov	word ptr es:[OPND_FIELD_16], ax
	and	byte ptr es:[OPND_FLAGS], not (OPNDF_INDEX+OPNDF_SCALE+OPNDF_REGISTER)
	and	byte ptr es:[OPND_STATE], 9Ch
	or	byte ptr es:[OPND_STATE], OPSTF_ADDR16
	mov	word ptr es:[OPND_ASSUME_SEGMENT], ax
	mov	word ptr es:[OPND_ASSUME_REG], ax
	mov	word ptr es:[OPND_ASSUME_FRAME], ax
	mov	word ptr es:[OPND_BASE], ax
	mov	word ptr es:[OPND_INDEX], ax
	mov	word ptr es:[OPND_SCALE], 1
	mov	byte ptr es:[OPND_PTR_SIZE], al
	mov	word ptr es:[OPND_PTR_TYPE], ax
	jmp	LEFT_OPERAND_OK
; EVAL_SIZE: SIZE: a new operand for the symbol AX (its use noted for the cross-reference), its
; value
; from SIZE_OF_SYMBOL.
EVAL_SIZE:	mov	bx, ax
	call	NEW_OPERAND
	call	XREF_NOTE_USE
	push	es
	mov	es, bx
; SIZE_OF_SYMBOL: SIZE's value for the symbol (undefined noted).
SIZE_OF_SYMBOL:	push	bx
	call	SYMBOL_SIZE
	pop	bx
	pop	es
	je	@@2
	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], dx
@@1:	xor	al, al
	ret
@@2:	mov	word ptr es:[OPND_SYMBOL], bx
	call	NOTE_UNDEFINED
	jmp	@@1
; EVAL_LENGTH: LENGTH: a new operand holding the symbol AX's length (SYMBOL_LENGTH); an undefined
; symbol is
; noted and gives 1.
EVAL_LENGTH:	mov	bx, ax
	call	NEW_OPERAND
	call	XREF_NOTE_USE
	push	es
	mov	es, bx
	push	bx
	call	SYMBOL_LENGTH
	pop	bx
	pop	es
	je	@@2
@@1:	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], dx
	xor	al, al
	ret
@@2:	mov	word ptr es:[OPND_SYMBOL], bx
	call	NOTE_UNDEFINED
	mov	ax, 1
	xor	dx, dx
	jmp	@@1
; EVAL_MASK, EVAL_WIDTH: the value of MASK or WIDTH of the record or field symbol that follows.
EVAL_MASK:	mov	bx, ax
	call	NEW_OPERAND
	call	XREF_NOTE_USE
	push	es
	mov	es, bx
	push	bx
	call	SYMBOL_MASK
	pop	bx
	pop	es
	je	@@2
@@1:	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], dx
	xor	al, al
	ret
@@2:	mov	word ptr es:[OPND_SYMBOL], bx
	call	NOTE_UNDEFINED
	xor	ax, ax
	mov	dx, ax
	jmp	@@1
EVAL_WIDTH:	mov	bx, ax
	call	NEW_OPERAND
	call	XREF_NOTE_USE
	push	es
	mov	es, bx
	push	bx
	call	SYMBOL_WIDTH
	pop	bx
	pop	es
	je	@@2
@@1:	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], dx
	xor	al, al
	ret
@@2:	mov	word ptr es:[OPND_SYMBOL], bx
	call	NOTE_UNDEFINED
	xor	ax, ax
	mov	dx, ax
	jmp	@@1
; THIS_TYPE: THIS type: the type operand ES must be an absolute number (NEED_SCALAR,
; NEED_ABSOLUTE); its value becomes a size code (SIZE_FROM_TYPE) with 80h set, its type and value
; are cleared, and TERM_LOCATION makes it the current location with that size (size 0 inside a
; structure, CURRENT_STRUCTURE).
THIS_TYPE:	call	NEED_SCALAR
	call	NEED_ABSOLUTE
	mov	ax, word ptr es:[OPND_VALUE]
	call	SIZE_FROM_TYPE
	or	al, 80h
	mov	byte ptr es:[OPND_SIZE], al
	xor	ax, ax
	mov	word ptr es:[OPND_TYPE], ax
	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], ax
	mov	byte ptr es:[OPND_VALUE_TOP], al
	jmp	short TERM_LOCATION
; TERM_DOLLAR, TERM_LOCATION: the term $: an operand of the current location.
TERM_DOLLAR:	call	NEW_OPERAND
	mov	byte ptr es:[OPND_SIZE], TC_TYPED+TC_NEAR
TERM_LOCATION:	push	es
	call	DOLLAR_LOCATION
	pop	es
	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], dx
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	@@2
@@1:	mov	byte ptr es:[OPND_SIZE], TC_NONE
	jmp	short @@4
@@2:	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	jcxz	@@1
	mov	byte ptr es:[OPND_RELOC], 3
	mov	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	push	es
	mov	es, cx
	call	SEGMENT_FRAME
	pop	es
	mov	word ptr es:[OPND_SEGMENT], ax
	mov	word ptr es:[OPND_FRAME], cx
	call	SEGMENT_USE32_FLAG
	mov	dl, 1
	je	@@3
	mov	dl, 2
@@3:	or	byte ptr es:[OPND_STATE], dl
	cmp	ax, cx
	jne	@@4
	mov	ax, cx
	call	IS_ADDRESS_SYMBOL
	jne	@@4
	sub	byte ptr es:[OPND_RELOC], 1
@@4:	xor	al, al
	ret
; OPERAND_POOL_BLOCK, OPERAND_ALLOC: a new block of operands, and one operand (14h words) cleared.
OPERAND_POOL_BLOCK:	mov	ax, 61h
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	mov	es, ax
	mov	word ptr es:[OPOOL_PARAS], cx
	dec	cx
	mov	word ptr ds:[OPERAND_POOL_LEFT], cx
	mov	cx, word ptr ds:[OPERAND_BLOCK_LIST]
	mov	word ptr es:[OPOOL_NEXT], cx
	mov	word ptr ds:[OPERAND_BLOCK_LIST], ax
	inc	ax
	mov	word ptr ds:[OPERAND_POOL_NEXT], ax
	jmp	short OPERAND_ALLOC
; TERM_SYMBOL: the term that is the symbol AX: a new operand, then its value by the symbol's kind.
TERM_SYMBOL:	mov	bx, ax
	cmp	word ptr ds:[OPERAND_POOL_LEFT], 0
	je	OPERAND_POOL_BLOCK
OPERAND_ALLOC:	mov	es, word ptr ds:[OPERAND_POOL_NEXT]
	mov	ax, 3
	add	word ptr ds:[OPERAND_POOL_NEXT], ax
	sub	word ptr ds:[OPERAND_POOL_LEFT], ax
	xor	ax, ax
	mov	di, ax
	mov	cx, 14h
	rep stosw
	mov	byte ptr es:[OPND_SCALE], 1
; TERM_REGISTER: a register symbol as an operand (kind 40h; byte, word or segment register).
TERM_REGISTER:	mov	ax, bx
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	jb	TERM_KIND_AGAIN
	cmp	ax, 58h
	jae	TERM_KIND_AGAIN
	mov	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	mov	word ptr es:[OPND_BASE], bx
	cmp	ax, 3Ch
	jb	TERM_DWORD_REG
	cmp	ax, 54h
	jae	TERM_REG_386
; TERM_WORD_REG, TERM_DWORD_REG, TERM_REG_386, TERM_NOT_REG, TERM_BYTE_REG, TERM_KIND_AGAIN,
; TERM_KIND_OF_AX: TERM_REGISTER's cases: a word register (size 2, OPSTF_ADDR16; FS and GS
; only under .386), a 32-bit one under .386 (3, OPSTF_ADDR32), a byte one (1), or a name that
; is no register here: TERM_KIND_AGAIN then takes the symbol DX by its kind (SYMBOL_KIND): a label
; or variable (kind bit 20h) becomes an address operand (size code from OPERAND_TYPE_KIND,
; OPND_TYPE its type, OPND_RELOC 3, and for a far one (size 89h) also OPND_RELOC bit 4 with the
; label in OPND_STRUC; its location, segment and frame from LABEL_LOCATION, and for a code label
; (types 7 to 9) in MASM mode its CS assumption in OPND_ASSUME_SEGMENT and OPND_ASSUME_FRAME with
; OPSTF_SEGMENT_PART); any other kind goes to TERM_BY_KIND.
TERM_WORD_REG:	mov	byte ptr es:[OPND_SIZE], TC_WORD
	or	byte ptr es:[OPND_STATE], OPSTF_ADDR16
	xor	al, al
	ret
TERM_DWORD_REG:	cmp	ax, 10h
	jb	TERM_BYTE_REG
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	TERM_NOT_REG
	mov	byte ptr es:[OPND_SIZE], TC_DWORD
	or	byte ptr es:[OPND_STATE], OPSTF_ADDR32
	xor	al, al
	ret
TERM_REG_386:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	TERM_WORD_REG
TERM_NOT_REG:	xor	ax, ax
	mov	byte ptr es:[OPND_FLAGS], al
	mov	word ptr es:[OPND_BASE], ax
	jmp	short TERM_KIND_AGAIN
TERM_BYTE_REG:	mov	byte ptr es:[OPND_SIZE], TC_BYTE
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
TERM_KIND_AGAIN:	mov	ax, dx
TERM_KIND_OF_AX:	push	es
	call	SYMBOL_KIND
	pop	es
	test	al, 20h
	je	TERM_BY_KIND
	mov	bx, dx
	and	al, 0Fh
	sub	al, 80h
	call	OPERAND_TYPE_KIND
	mov	byte ptr es:[OPND_SIZE], al
	mov	word ptr es:[OPND_TYPE], di
	mov	byte ptr es:[OPND_RELOC], 3
	mov	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	cmp	al, 89h
	jne	@@1
	or	byte ptr es:[OPND_RELOC], 10h
	mov	word ptr es:[OPND_STRUC], bx
@@1:	call	XREF_NOTE_USE
	push	si
	push	es
	mov	es, bx
	call	LABEL_LOCATION
	pop	es
	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], dx
	mov	word ptr es:[OPND_SEGMENT], si
	mov	word ptr es:[OPND_FRAME], di
	jb	@@2
	mov	byte ptr es:[OPND_STATE], OPSTF_SEGMENT_PART
	mov	word ptr es:[OPND_ASSUME_SEGMENT], cx
	mov	word ptr es:[OPND_ASSUME_FRAME], bp
@@2:	or	byte ptr es:[OPND_STATE], bl
	mov	ax, si
	pop	si
	cmp	ax, di
	jne	@@3
	and	ax, ax
	je	@@3
	call	IS_ADDRESS_SYMBOL
	jne	@@3
	sub	byte ptr es:[OPND_RELOC], 1
@@3:	xor	al, al
	ret
; TERM_NEAR_LABEL: a label as a term: an address operand of its location DX:AX, segment SI and frame
; DI;
; a label not yet defined here goes to TERM_UNDEFINED_ADDRESS.
TERM_NEAR_LABEL:	call	XREF_NOTE_USE
	push	si
	push	bx
	push	es
	mov	es, bx
	call	LABEL_DEFINED_HERE
	pop	es
	je	@@1
	pop	bx
	pop	si
	mov	word ptr es:[OPND_SYMBOL], bx
	jmp	TERM_UNDEFINED_ADDRESS
@@1:	mov	byte ptr es:[OPND_SIZE], TC_TYPED+TC_NEAR
	mov	byte ptr es:[OPND_RELOC], 3
	mov	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], dx
	mov	word ptr es:[OPND_SEGMENT], si
	mov	word ptr es:[OPND_FRAME], di
	or	bl, 20h
	mov	byte ptr es:[OPND_STATE], bl
	mov	word ptr es:[OPND_ASSUME_SEGMENT], cx
	mov	word ptr es:[OPND_ASSUME_FRAME], bp
	mov	ax, si
	pop	bx
	pop	si
	cmp	ax, di
	jne	@@2
	and	ax, ax
	je	@@2
	call	IS_ADDRESS_SYMBOL
	jne	@@2
	sub	byte ptr es:[OPND_RELOC], 1
@@2:	xor	al, al
	ret
; TERM_REGISTER_KIND: TERM_BY_KIND for kinds 1, 2, 7 and 0Eh: a type keyword (BYTE, WORD, ..
; NEAR, FAR, from FIRST_TYPE_SYMBOL) gives its value from TYPE_NAME_VALUES (1, 2, 4, 8, 6, 6,
; 10, 0FFFFh, 0FFFEh); any other text macro, macro, register name or alias is "Can't use macro
; name in expression".
TERM_REGISTER_KIND:	mov	ax, cx
	sub	ax, word ptr ds:[FIRST_TYPE_SYMBOL]
	jb	@@1
	cmp	ax, 14h
	jae	@@1
	mov	bx, ax
	mov	ax, word ptr [bx+TYPE_NAME_VALUES]
	mov	word ptr es:[OPND_VALUE], ax
	xor	al, al
	ret
@@1:	call	XREF_NOTE_USE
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
	cmp	ax, word ptr ds:[KW_PROC]	; "PROC"
	je	@@3
	cmp	ax, word ptr ds:[KW_DATAPTR]	; "DATAPTR"
	je	@@4
	cmp	ax, word ptr ds:[KW_CODEPTR]	; "CODEPTR"
	je	@@5
@@1:	sub	ax, word ptr ds:[FIRST_TYPE_SYMBOL]
	jb	@@6
	cmp	ax, 14h
	jae	@@6
	mov	bx, ax
	mov	ax, word ptr [bx+TYPE_NAME_VALUES]
@@2:	mov	word ptr es:[OPND_VALUE], ax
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
	cmp	cx, word ptr ds:[SYM_AT_F]	; "@F"
	je	@@10
	cmp	cx, word ptr ds:[SYM_AT_B]	; "@B"
	je	@@11
@@7:	call	XREF_NOTE_USE
	mov	word ptr es:[OPND_SYMBOL], bx
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@8
	cmp	bx, word ptr ds:[KW_DOT]	; "."
	jne	@@8
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_KEEP_TEXT
@@8:	push	es
	mov	es, bx
	call	GLOBAL_TYPE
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
	mov	byte ptr es:[OPND_SIZE], bl
	mov	byte ptr es:[OPND_STATE], bh
	jcxz	@@9
	mov	word ptr es:[OPND_SEGMENT], cx
	mov	word ptr es:[OPND_FRAME], cx
	mov	byte ptr es:[OPND_RELOC], 3
	mov	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
@@9:	pop	word ptr es:[OPND_TYPE]
	ret
@@10:	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]
	jmp	short @@12
@@11:	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]
	and	ax, ax
	je	@@13
	dec	ax
@@12:	push	si
	push	es
	call	MAKE_NUMBERED_NAME
	pop	es
	pop	si
	mov	bx, ax
	jmp	TERM_REGISTER
@@13:	mov	bx, word ptr ds:[SYM_AT_AT]	; "@@"
	mov	dx, bx
	jmp	TERM_REGISTER
; TERM_UNDEFINED_ADDRESS, TERM_UNDEFINED_VALUE: an undefined name noted, as an address or a value.
TERM_UNDEFINED_ADDRESS:	call	NOTE_UNDEFINED
	call	OPERAND_AS_POINTER
	and	byte ptr es:[OPND_STATE], not OPSTF_SEGMENT_PART
	xor	ax, ax
	mov	word ptr es:[OPND_ASSUME_SEGMENT], ax
	mov	word ptr es:[OPND_ASSUME_FRAME], ax
	ret
TERM_UNDEFINED_VALUE:	call	NOTE_UNDEFINED
	xor	al, al
	ret
; TERM_STRUCTURE, TERM_STRUC_MEMBER, TERM_SEGMENT_OR_GROUP, TERM_EQUALS_VALUE, TERM_EQU_VALUE,
; TERM_EXTERNAL, TERM_DIGIT_NAME, TERM_NEAR_LABEL, TERM_SEGMENT_NAME: TERM_BY_KIND's handlers for
; kinds 3, 4, 5 and 6, 8, 0Ch, 9, 0Bh, 0Fh and 10h: a structure is a type (Ideal: OPND_TYPE and
; size 8Ah; MASM: the PTR type, OPSTF_PTR_TYPE); a member its offset typed by the member (PTR
; type, OPSTF_PTR_TYPE); a segment or group a segment quantity (OPND_RELOC 4, frame and segment
; itself); an = or EQU equate its stored value (TERM_VALUE_DONE); an external an offset fixup to
; itself (OPND_RELOC 1); a segment named only in a GROUP so far an undefined symbol
; (NOTE_UNDEFINED); kinds 0Bh and 0Fh as their own comments say.
TERM_STRUCTURE:	call	XREF_NOTE_USE
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@1
	mov	word ptr es:[OPND_TYPE], bx
	mov	byte ptr es:[OPND_SIZE], TC_TYPED+TC_STRUC
	xor	al, al
	ret
@@1:	mov	byte ptr es:[OPND_PTR_SIZE], 8Ah
	mov	word ptr es:[OPND_PTR_TYPE], bx
	mov	byte ptr es:[OPND_STATE], OPSTF_PTR_TYPE
	ret
TERM_STRUC_MEMBER:	call	XREF_NOTE_USE
	push	es
	mov	es, bx
	call	STRUC_MEMBER_FIELDS
	pop	es
	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], dx
	sub	bl, 0A0h
	mov	byte ptr es:[OPND_PTR_SIZE], bl
	mov	word ptr es:[OPND_PTR_TYPE], cx
	mov	byte ptr es:[OPND_STATE], OPSTF_PTR_TYPE
	xor	al, al
	ret
TERM_SEGMENT_OR_GROUP:	call	XREF_NOTE_USE
	mov	byte ptr es:[OPND_RELOC], 4
	mov	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	mov	byte ptr es:[OPND_STATE], OPSTF_ADDR16
	mov	word ptr es:[OPND_FRAME], bx
	mov	word ptr es:[OPND_SEGMENT], bx
	xor	al, al
	ret
TERM_SEGMENT_NAME:	call	XREF_NOTE_USE
	mov	word ptr es:[OPND_SYMBOL], bx
	call	NOTE_UNDEFINED
	xor	al, al
	ret
TERM_EQU_VALUE:	call	XREF_NOTE_USE
	mov	es, bx
	call	LOAD_EQUATE_VALUE
	jmp	short TERM_VALUE_DONE
TERM_EQUALS_VALUE:	call	XREF_NOTE_USE
	mov	es, bx
	call	SYMBOL_CURRENT_VALUE
; TERM_VALUE_DONE: ES = the operand AX of an equate's value; a value with an undefined part (+6) is
; noted.
TERM_VALUE_DONE:	mov	es, ax
	cmp	word ptr es:[OPND_SYMBOL], 0
	je	@@1
	call	NOTE_UNDEFINED
@@1:	xor	al, al
	ret
TERM_EXTERNAL:	call	XREF_NOTE_USE
	mov	byte ptr es:[OPND_RELOC], 1
	mov	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	mov	word ptr es:[OPND_FRAME], bx
	mov	word ptr es:[OPND_SEGMENT], bx
	xor	al, al
	ret
; TERM_RECORD, TERM_RECORD_FIELD: a record (kind 0Dh) as a term: followed by "<...>" its initial
; value with those field values (RECORD_INIT_VALUE), else its mask; a record field (kind 0Ah) is
; its shift count.
TERM_RECORD:	call	XREF_NOTE_USE
	mov	ax, bx
	push	es
	push	bx
	call	RECORD_INIT_VALUE
	pop	bx
	je	@@1
	mov	es, bx
	call	SYMBOL_MASK
@@1:	pop	es
	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], dx
	xor	al, al
	ret
TERM_RECORD_FIELD:	call	XREF_NOTE_USE
	push	es
	mov	es, bx
; TERM_FIELD_SHIFT: a record field's term: its shift.
TERM_FIELD_SHIFT:	call	RECORD_FIELD_SHIFT
	pop	es
	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], dx
	xor	al, al
	ret
; TERM_DIGIT_NAME: TERM_BY_KIND's handler for kind 0Bh: the operand marked by kind 1 at +4 with the
; symbol BX
; kept at +8 (inferred).
TERM_DIGIT_NAME:	mov	byte ptr es:[OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	mov	word ptr es:[OPND_NUMBER_NAME], bx
	xor	al, al
	ret
; SET_LEFT_OPERAND, LEFT_OPERAND_OK, SET_OPERANDS, RIGHT_OPERAND_OK: an operator's operands kept
; and made final (RESOLVE_OPERAND): SET_LEFT_OPERAND the one operand ES, kept at LEFT_OPERAND;
; SET_OPERANDS the left operand AX and the right ES, kept at LEFT_OPERAND and RIGHT_OPERAND, the
; left's undefined symbol (OPND_SYMBOL) and OPSTF_BRACKETS and OPSTF_OFFSET passed on to the right,
; ES the right on return; LEFT_OPERAND_OK and RIGHT_OPERAND_OK return with ES = that operand and AL
; = 0.
SET_LEFT_OPERAND:	mov	word ptr ds:[LEFT_OPERAND], es
	jmp	RESOLVE_OPERAND
LEFT_OPERAND_OK:	mov	es, word ptr ds:[LEFT_OPERAND]
	xor	al, al
	ret
SET_OPERANDS:	mov	word ptr ds:[LEFT_OPERAND], ax
	mov	word ptr ds:[RIGHT_OPERAND], es
	mov	es, ax
	call	RESOLVE_OPERAND
	mov	ax, word ptr es:[OPND_SYMBOL]
	mov	bl, byte ptr es:[OPND_STATE]
	and	bl, OPSTF_OFFSET+OPSTF_BRACKETS
	mov	es, word ptr ds:[RIGHT_OPERAND]
	or	byte ptr es:[OPND_STATE], bl
	and	ax, ax
	je	@@1
	mov	word ptr es:[OPND_SYMBOL], ax
@@1:	jmp	RESOLVE_OPERAND
; INHERIT_TYPE_JUMP: INHERIT_TYPE_CHECK, then on to the right operand.
INHERIT_TYPE_JUMP:	call	INHERIT_TYPE_CHECK
RIGHT_OPERAND_OK:	mov	es, word ptr ds:[RIGHT_OPERAND]
	xor	al, al
	ret
; SCALAR_OPERANDS, SCALAR_LEFT, SCALAR_LEFT_OR_REGISTER: both operands (or the left one) must be
; absolute plain numbers of at most a doubleword (NEED_SCALAR, CHECK_OPERAND_SIZE, NEED_ABSOLUTE);
; SCALAR_OPERANDS first takes the left's segment override (INHERIT_OVERRIDE_CHECK) and passes its
; OPND_STATE bits 0-1 to the right; SCALAR_LEFT_OR_REGISTER lets a register operand (OPNDF_REGISTER)
; through without the absolute check.
SCALAR_OPERANDS:	call	SET_OPERANDS
	call	INHERIT_OVERRIDE_CHECK
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_SCALAR
	call	CHECK_OPERAND_SIZE
	call	NEED_ABSOLUTE
	mov	al, byte ptr es:[OPND_STATE]
	and	al, OPSTF_ADDR16+OPSTF_ADDR32
	mov	es, word ptr ds:[RIGHT_OPERAND]
	or	byte ptr es:[OPND_STATE], al
	call	NEED_SCALAR
	call	CHECK_OPERAND_SIZE
	jmp	NEED_ABSOLUTE
SCALAR_LEFT:	call	SET_LEFT_OPERAND
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_SCALAR
	call	CHECK_OPERAND_SIZE
	jmp	NEED_ABSOLUTE
SCALAR_LEFT_OR_REGISTER:	call	SET_LEFT_OPERAND
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_SCALAR
	call	CHECK_OPERAND_SIZE
	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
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
	mov	byte ptr es:[OPND_SIZE], TC_BYTE
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@1
	mov	al, byte ptr es:[OPND_RELOC]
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
	mov	byte ptr es:[OPND_SIZE], TC_NONE
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@1
	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	cmp	al, 4
	jae	@@2
@@1:	ret
@@2:	mov	cx, E_NEED_OFFSET_OR_POINTER
	jmp	ERROR_REPORT_CLEAR
; CHECK_POINTER_KIND: a non-pointer operand must be convertible to one (else "Can't convert to
; pointer").
CHECK_POINTER_KIND:	mov	al, byte ptr es:[OPND_SIZE]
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
@@1:	mov	byte ptr es:[OPND_SIZE], TC_NONE
	ret
; NEED_TYPE_KIND, NEED_DATA_TYPE: the operand must be a type (kinds 8Ah, or 80h-86h), else
; "Argument to operation or instruction has illegal size".
NEED_TYPE_KIND:	mov	al, byte ptr es:[OPND_SIZE]
	test	al, TC_TYPED
	je	@@2
@@1:	cmp	al, TC_TYPED+TC_STRUC
	jne	@@3
	ret
@@2:	call	CHECK_POINTER_CONVERT
	jmp	@@1
@@3:	mov	byte ptr es:[OPND_SIZE], TC_TYPED
	mov	cx, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_REPORT_IF
NEED_DATA_TYPE:	mov	al, byte ptr es:[OPND_SIZE]
	test	al, TC_TYPED
	je	@@2
@@1:	cmp	al, TC_TYPED+TC_SHORT
	jae	@@3
	ret
@@2:	call	CHECK_POINTER_CONVERT
	jmp	@@1
@@3:	mov	byte ptr es:[OPND_SIZE], TC_TYPED
	mov	cx, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_REPORT_IF
; NEED_SCALAR: the operand ES must be a plain number: an OFFSET operand (OPSTF_OFFSET) is
; turned into its value form (OPERAND_VALUE_FORM); a typed address (OPND_SIZE bit 7) is "Expecting
; scalar type" and loses its address parts (size bit 7, fixup, OPND_RELOC, segment, frame,
; override), its value kept.
NEED_SCALAR:	test	byte ptr es:[OPND_STATE], OPSTF_OFFSET
	jne	@@1
	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@2
	ret
@@1:	jmp	OPERAND_VALUE_FORM
@@2:	and	byte ptr es:[OPND_SIZE], not TC_TYPED
	and	byte ptr es:[OPND_FLAGS], not OPNDF_RELOCATABLE
	xor	ax, ax
	mov	byte ptr es:[OPND_RELOC], al
	mov	word ptr es:[OPND_SEGMENT], ax
	mov	word ptr es:[OPND_FRAME], ax
	mov	word ptr es:[OPND_OVERRIDE], ax
	mov	cx, E_NEED_SCALAR_TYPE
	jmp	ERROR_REPORT_IF
; OPERAND_AS_POINTER: the operand ES made a pointer (OPND_SIZE bit 7) unless it is one: in Ideal
; mode a [] memory reference (OPNDF_MEMORY) is "Illegal memory reference" and the bit dropped;
; in MASM mode an operand with a pending segment part (OPSTF_SEGMENT_PART) goes to OPERAND_TO_TYPE;
; otherwise it goes through the segment register its base register implies (OPERAND_BASE_SEGMENT),
; with that register's assumption as its segment (OPERAND_TO_POINTER).
OPERAND_AS_POINTER:	test	byte ptr es:[OPND_SIZE], TC_TYPED
	je	@@1
	ret
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@2
	test	byte ptr es:[OPND_FLAGS], OPNDF_MEMORY
	je	@@3
	mov	cx, E_ILLEGAL_MEMORY_REFERENCE
	call	ERROR_REPORT_IF
	and	byte ptr es:[OPND_FLAGS], not OPNDF_MEMORY
	jmp	short @@3
@@2:	test	byte ptr es:[OPND_STATE], OPSTF_SEGMENT_PART
	je	@@3
	jmp	OPERAND_TO_TYPE
@@3:	call	OPERAND_BASE_SEGMENT
	push	es
	mov	es, ax
	call	SYMBOL_CURRENT_VALUE
	pop	es
	jmp	OPERAND_TO_POINTER
; CHECK_MUL_OPERANDS, CHECK_OVERRIDE_OPERAND: an operand checked, each fault reported and its part
; dropped: for * (CHECK_MUL_OPERANDS) no memory reference, no index register (one register only)
; and no relocatable quantity ("Relative quantity illegal"); for the segment part left of ":"
; (CHECK_OVERRIDE_OPERAND) no memory reference, no index register and no register multiplier
; ("Illegal register multiplier").
CHECK_MUL_OPERANDS:	mov	al, byte ptr es:[OPND_FLAGS]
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
	mov	word ptr es:[OPND_INDEX], 0
@@3:	test	al, 4
	je	@@4
	mov	byte ptr es:[OPND_FLAGS], al
	mov	cx, E_RELATIVE_ILLEGAL
	jmp	ERROR_REPORT_CLEAR
@@4:	mov	byte ptr es:[OPND_FLAGS], al
	ret
; ERROR_IF_MEMORY: "Illegal memory reference" when the operand ES is one.
ERROR_IF_MEMORY:	test	byte ptr es:[OPND_FLAGS], OPNDF_MEMORY
	jne	@@1
	ret
@@1:	and	byte ptr es:[OPND_FLAGS], not OPNDF_MEMORY
	mov	cx, E_ILLEGAL_MEMORY_REFERENCE
	jmp	ERROR_REPORT_IF
CHECK_OVERRIDE_OPERAND:	mov	al, byte ptr es:[OPND_FLAGS]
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
	mov	word ptr es:[OPND_INDEX], 0
@@3:	test	al, 20h
	je	@@4
	mov	cx, E_ILLEGAL_REGISTER_MULTIPLIER
	call	ERROR_REPORT_IF
	and	al, 0DFh
	mov	word ptr es:[OPND_SCALE], 1
@@4:	mov	byte ptr es:[OPND_FLAGS], al
	ret
; NOTE_UNDEFINED, NOTE_UNDEFINED_NAME: an undefined symbol, for NOTE_UNDEFINED the one in the
; operand ES (OPND_SYMBOL): in the first pass (PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND clear) the
; line is marked as a forward reference (LINEF_FORWARD_REF), or, while errors are held off, the
; symbol itself (NOTE_UNDEFINED_VALUE); in a later pass "Undefined symbol" (ERROR_REPORT_IF), but
; not during a trial parse, nor while PASSF_SECOND is clear and locations have changed
; (LOCATION_CHANGED). NOTE_UNDEFINED_NAME, for the symbol DX, only marks the line in the first pass
; and otherwise always reports "Undefined symbol" (ERROR_REPORT), without those exceptions.
NOTE_UNDEFINED:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	@@3
	cmp	byte ptr ds:[ERRORS_HELD_OFF], 0
	jne	@@2
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
@@1:	ret
@@2:	push	es
	mov	es, word ptr es:[OPND_SYMBOL]
	call	NOTE_UNDEFINED_VALUE
	pop	es
	ret
@@3:	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	jne	@@4
	cmp	byte ptr ds:[LOCATION_CHANGED], 0
	jne	@@1
@@4:	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0
	jne	@@1
	mov	cx, E_UNDEFINED_SYMBOL+ERRF_SYMBOL
	mov	di, word ptr es:[OPND_SYMBOL]
	jmp	ERROR_REPORT_IF
; ADD_REGISTERS: the registers of two operands added together (base and index): "Too many
; registers in expression", "Too many register multipliers in expression".
ADD_REGISTERS:	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[OPND_FLAGS]
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	ah, byte ptr es:[OPND_FLAGS]
	test	al, OPNDF_REGISTER
	je	@@3
	test	ah, OPNDF_REGISTER
	je	@@3
	test	al, OPNDF_SCALE
	je	@@1
	test	ah, OPNDF_SCALE
	je	@@1
	and	byte ptr es:[OPND_FLAGS], not OPNDF_SCALE
	mov	word ptr es:[OPND_SCALE], 1
	mov	cx, E_TOO_MANY_MULTIPLIERS
	call	ERROR_REPORT_IF
@@1:	test	al, 10h
	jne	@@2
	test	ah, 10h
	je	@@3
@@2:	xor	cx, cx
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	word ptr es:[OPND_INDEX], cx
	and	byte ptr es:[OPND_FLAGS], not OPNDF_INDEX
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	word ptr es:[OPND_INDEX], cx
	and	byte ptr es:[OPND_FLAGS], not OPNDF_INDEX
	mov	cx, E_TOO_MANY_REGISTERS
	call	ERROR_REPORT_IF
@@3:	mov	ds, word ptr ds:[LEFT_OPERAND]
	test	byte ptr ds:[OPND_FLAGS], OPNDF_SCALE
	je	@@5
	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	je	@@4
	or	byte ptr es:[OPND_FLAGS], OPNDF_INDEX
	mov	ax, word ptr es:[OPND_BASE]
	mov	word ptr es:[OPND_INDEX], ax
@@4:	or	byte ptr es:[OPND_FLAGS], OPNDF_SCALE+OPNDF_REGISTER
	mov	ax, word ptr ds:[OPND_BASE]
	mov	word ptr es:[OPND_BASE], ax
	mov	ax, word ptr ds:[OPND_SCALE]
	mov	word ptr es:[OPND_SCALE], ax
	test	byte ptr ds:[OPND_FLAGS], OPNDF_INDEX
	je	@@7
	or	byte ptr es:[OPND_FLAGS], OPNDF_INDEX
	mov	ax, word ptr ds:[OPND_INDEX]
	mov	word ptr es:[OPND_INDEX], ax
	jmp	short @@7
@@5:	test	byte ptr ds:[OPND_FLAGS], OPNDF_REGISTER
	je	@@7
	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	jne	@@6
	mov	al, byte ptr ds:[OPND_FLAGS]
	and	al, OPNDF_INDEX+OPNDF_SCALE+OPNDF_REGISTER
	or	byte ptr es:[OPND_FLAGS], al
	mov	ax, word ptr ds:[OPND_BASE]
	mov	word ptr es:[OPND_BASE], ax
	mov	ax, word ptr ds:[OPND_INDEX]
	mov	word ptr es:[OPND_INDEX], ax
	mov	word ptr es:[OPND_SCALE], 1
	jmp	short @@7
@@6:	or	byte ptr es:[OPND_FLAGS], OPNDF_INDEX
	mov	ax, word ptr ds:[OPND_BASE]
	mov	word ptr es:[OPND_INDEX], ax
@@7:	mov	ax, ss
	mov	ds, ax
	ret
; INHERIT_TYPE_CHECK, INHERIT_TYPE: a binary operator's result takes the left operand's type
; (+1Ch, +25h) when the right one has none.
INHERIT_TYPE_CHECK:	mov	es, word ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	INHERIT_TYPE_RET
	test	byte ptr es:[OPND_STATE], OPSTF_PTR_TYPE
	je	INHERIT_TYPE
	ret
INHERIT_TYPE:	mov	es, word ptr ds:[LEFT_OPERAND]
	test	byte ptr es:[OPND_STATE], OPSTF_PTR_TYPE
	je	INHERIT_TYPE_RET
	mov	bl, byte ptr es:[OPND_PTR_SIZE]
	mov	ax, word ptr es:[OPND_PTR_TYPE]
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	word ptr es:[OPND_PTR_TYPE], ax
	mov	byte ptr es:[OPND_PTR_SIZE], bl
	or	byte ptr es:[OPND_STATE], OPSTF_PTR_TYPE
; INHERIT_TYPE_RET: INHERIT_TYPE's return, also taken by INHERIT_TYPE_CHECK and INHERIT_TYPE when
; there is nothing to pass on.
INHERIT_TYPE_RET:	ret
; INHERIT_OVERRIDE_CHECK, INHERIT_OVERRIDE: the same for a segment override (+1Eh to +22h).
INHERIT_OVERRIDE_CHECK:	mov	es, word ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[OPND_STATE], OPSTF_SEGMENT_PART
	je	INHERIT_OVERRIDE
	ret
INHERIT_OVERRIDE:	mov	es, word ptr ds:[LEFT_OPERAND]
	test	byte ptr es:[OPND_STATE], OPSTF_SEGMENT_PART
	je	@@1
	mov	ax, word ptr es:[OPND_ASSUME_REG]
	mov	bx, word ptr es:[OPND_ASSUME_FRAME]
	mov	dx, word ptr es:[OPND_ASSUME_SEGMENT]
	mov	es, word ptr ds:[RIGHT_OPERAND]
	or	byte ptr es:[OPND_STATE], OPSTF_SEGMENT_PART
	mov	word ptr es:[OPND_ASSUME_REG], ax
	mov	word ptr es:[OPND_ASSUME_FRAME], bx
	mov	word ptr es:[OPND_ASSUME_SEGMENT], dx
@@1:	ret
; OPERAND_TO_TYPE: the operand made a typed address (OPND_SIZE set to 80h unless its bit 7 is
; already set) from its pending segment part: OPND_ASSUME_REG becomes its override (+14h),
; OPND_ASSUME_FRAME its segment word (+16h), and OPND_ASSUME_SEGMENT, when set, its frame (and its
; segment if it had no fixup), with a fixup (OPNDF_RELOCATABLE; OPND_RELOC kind below 2 raised by
; 2).
OPERAND_TO_TYPE:	mov	ax, word ptr es:[OPND_ASSUME_REG]
	mov	word ptr es:[OPND_OVERRIDE], ax
	mov	ax, word ptr es:[OPND_ASSUME_FRAME]
	mov	word ptr es:[OPND_FIELD_16], ax
	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@1
	mov	byte ptr es:[OPND_SIZE], TC_TYPED
@@1:	mov	ax, word ptr es:[OPND_ASSUME_SEGMENT]
	and	ax, ax
	je	@@4
	mov	word ptr es:[OPND_FRAME], ax
	mov	bx, ax
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	jne	@@2
	mov	word ptr es:[OPND_SEGMENT], bx
@@2:	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	cmp	al, 2
	jae	@@3
	add	byte ptr es:[OPND_RELOC], 2
@@3:	or	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
@@4:	ret
; OPERAND_TO_POINTER: the operand ES made a pointer (OPND_SIZE bit 7) reached through the segment
; operand AX (the left side of "segment:", or the value a segment register is assumed to): in
; Ideal mode a segment or group quantity in ES is "Expecting offset or pointer quantity"; when AX
; is a defined relocatable value its segment becomes ES's frame and OPND_ASSUME_SEGMENT (and ES's
; segment if ES had no fixup) and ES gets a fixup; AX's value (unsigned 16 bits) goes to
; OPND_FIELD_16 and OPND_ASSUME_FRAME, and OPSTF_SEGMENT_PART is set.
OPERAND_TO_POINTER:	mov	bx, ax
	or	byte ptr es:[OPND_SIZE], TC_TYPED
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@1
	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	cmp	al, 4
	jb	@@1
	push	bx
	mov	cx, E_NEED_OFFSET_OR_POINTER
	call	ERROR_REPORT_CLEAR
	pop	bx
@@1:	mov	ds, bx
	test	byte ptr ds:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@4
	cmp	word ptr ds:[OPND_SYMBOL], 0
	jne	@@4
	mov	bx, word ptr ds:[OPND_SEGMENT]
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	jne	@@2
	mov	word ptr es:[OPND_SEGMENT], bx
@@2:	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	cmp	al, 2
	jae	@@3
	add	byte ptr es:[OPND_RELOC], 2
@@3:	mov	word ptr es:[OPND_FRAME], bx
	mov	word ptr es:[OPND_ASSUME_SEGMENT], bx
	or	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
@@4:	push	es
	mov	ax, ds
	mov	es, ax
	push	ss
	pop	ds
	call	CHECK_UNSIGNED_16
	mov	ax, word ptr es:[OPND_VALUE]
	pop	es
	mov	word ptr es:[OPND_FIELD_16], ax
	mov	word ptr es:[OPND_ASSUME_FRAME], ax
	or	byte ptr es:[OPND_STATE], OPSTF_SEGMENT_PART
	ret
; ERROR_REPORT_IF: ERROR_REPORT, unless errors are held off (ERRORS_HELD_OFF).
ERROR_REPORT_IF:	cmp	byte ptr ds:[ERRORS_HELD_OFF], 0
	jne	@@1
	jmp	ERROR_REPORT
@@1:	ret
; PUSH_ARGUMENT_SIZE: a CALL argument's size: a memory or register operand must be a word or
; doubleword, or under .386 also six bytes (NEED_POINTER_SIZE), an immediate takes PUSH's size
; (PUSH_OPERAND_SIZE); AX = the bytes it pushes (2, 4 or 6; 0 for any other size), added to
; FRAME_OFFSET by CALL_PUSH_ARGUMENT.
PUSH_ARGUMENT_SIZE:	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@1
	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER+OPNDF_MEMORY
	je	@@2
@@1:	call	WARN_NEEDS_BRACKETS
	call	NEED_POINTER_SIZE
	jmp	short @@3
@@2:	call	ERROR_NOT_SCALAR
	call	PUSH_OPERAND_SIZE
@@3:	mov	bl, byte ptr es:[OPND_SIZE]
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
	mov	cx, es
	pop	ax
	push	ax
	mov	es, ax
	mov	ax, cx
	call	CHECK_REGISTER_NAME
	jne	@@1
	call	DEFINE_SEGREG_ASSUME
@@1:	pop	ax
	pop	cx
	ret
; EMIT_PROLOG: a procedure's entry code, queued as source lines read from "PROCBEGIN"
; (UNLIST_LINE_ALWAYS first when PASSF_LISTONLY and LISTF_MACROS): for a procedure with a
; language (PROCF_LANGUAGE_GIVEN) by its prolog type (PROLOG_BY_TYPE, PROLOG_HANDLERS); in every
; case the current line (LINE_BUFFER) is queued after it and the queued text started
; (QUEUE_AND_START_LINE).
EMIT_PROLOG:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@1
	test	word ptr ds:[LISTING_FLAGS], LISTF_MACROS
	je	@@1
	call	far ptr UNLIST_LINE_ALWAYS
@@1:	push	ss
	pop	es
	mov	di, PROCBEGIN_NAME
	mov	cx, 9
	call	far ptr PUSH_SOURCE
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_LANGUAGE_GIVEN
	jne	PROLOG_BY_TYPE
; QUEUE_AND_START_LINE: the text line at LINE_BUFFER queued and its assembly started.
QUEUE_AND_START_LINE:	mov	bx, LINE_BUFFER
	call	far ptr QUEUE_TEXT_LINE
	call	far ptr START_QUEUED_TEXT
	ret
; PROLOG_BY_TYPE: the entry code by the procedure's prolog type (PROC_LANGUAGE_FLAGS: NORMAL,
; WINDOWS, ODDNEAR, ODDFAR; PROLOG_HANDLERS).
PROLOG_BY_TYPE:	mov	al, byte ptr ds:[PROC_LANGUAGE_FLAGS]
	and	ax, 7
	shl	ax, 1
	mov	bx, ax
	jmp	word ptr [bx+PROLOG_HANDLERS]
; PROLOG_WINDOWS: a WINDOWS procedure's entry: a far one gets the Windows entry lines, then the
; locals;
; a near one the normal entry.
PROLOG_WINDOWS:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	je	PROLOG_NORMAL
	mov	bx, PROLOG_WINDOWS_LINES
	call	QUEUE_TEXT_LINES
	jmp	short PROLOG_LOCALS
; PROLOG_ODDNEAR: an ODDNEAR procedure's entry: INC BP and the frame for a near one, the plain frame
; for a far one.
PROLOG_ODDNEAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	jne	PROLOG_FRAME
	jmp	short PROLOG_INC_BP
; PROLOG_ODDFAR: an ODDFAR procedure's entry: INC BP and the frame for a far one, the plain frame
; for a near one.
PROLOG_ODDFAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	je	PROLOG_FRAME
; PROLOG_INC_BP: queue INC BP / PUSH BP / MOV BP,SP, then the locals and USES registers.
PROLOG_INC_BP:	mov	bx, PROLOG_INC_BP_LINES
	call	QUEUE_TEXT_LINES
	jmp	short PROLOG_LOCALS
; PROLOG_NORMAL, PROLOG_WINDOWS, PROLOG_ODDNEAR, PROLOG_ODDFAR: a procedure's entry code, as
; source lines queued for assembly: NORMAL PUSH BP / MOV BP,SP (ENTERW n,0 for 186 or later code,
; which also makes the locals' space) when it has arguments or locals; WINDOWS for a far procedure
; PUSH DS / POP AX / XCHG AX,AX / INC BP / PUSH BP / MOV BP,SP / PUSH DS / MOV DS,AX (a near one
; as NORMAL); ODDNEAR and ODDFAR INC BP before the frame for a near or far procedure (the plain
; frame for the other distance); then the locals' space and the USES registers.
PROLOG_NORMAL:	mov	ax, word ptr ds:[PROC_ARG_SIZE]
	or	ax, word ptr ds:[PROC_ARG_SIZE+2]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	je	PROLOG_USES
; PROLOG_FRAME: queue PUSH BP / MOV BP,SP (or ENTERW for 186 or later code, MODEF_P186, set by
; .186 and later), then the locals and USES registers.
PROLOG_FRAME:	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	jne	PROLOG_ENTERW
	mov	bx, PROLOG_FRAME_LINES
	call	QUEUE_TEXT_LINES
; PROLOG_LOCALS, PROLOG_ENTERW, PROLOG_USES: SUB SP for the locals (or ENTERW), then a PUSH for
; each USES register.
PROLOG_LOCALS:	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	je	PROLOG_USES
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]
	push	ss
	pop	es
	mov	di, PROLOG_SUB_SP_VALUE
	call	PUT_HEX_WORD
	mov	bx, TXT_SUB_SP
	call	far ptr QUEUE_TEXT_LINE
	jmp	short PROLOG_USES
PROLOG_ENTERW:	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]
	push	ss
	pop	es
	mov	di, PROLOG_ENTERW_VALUE
	call	PUT_HEX_WORD
	mov	bx, TXT_ENTERW
	call	far ptr QUEUE_TEXT_LINE
PROLOG_USES:	mov	bx, USES_REGISTERS
	mov	cl, byte ptr ds:[USES_COUNT]
	xor	ch, ch
	jcxz	@@2
@@1:	push	cx
	push	ss
	pop	es
	mov	di, GENERATED_LINE
	mov	si, TXT_PUSH
	call	COPY_STRING_NO_END
	mov	ax, word ptr [bx]
	push	bx
	call	COPY_SYMBOL_NAME
	mov	al, CR
	stosb
	mov	bx, GENERATED_LINE
	call	far ptr QUEUE_TEXT_LINE
	pop	bx
	pop	cx
	inc	bx
	inc	bx
	loop	@@1
@@2:	jmp	QUEUE_AND_START_LINE
; EMIT_EPILOG: a RET without an operand in a procedure with a language replaced by its exit code,
; queued as source lines read from "PROCEND": the USES registers popped in reverse order, the
; frame removed by the prolog type (EPILOG_HANDLERS), then RET n (EPILOG_RET: n the arguments'
; size when the procedure pops them, PROCF_CALLEE_POPS, else 0) and the queued text started.
EMIT_EPILOG:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@1
	test	word ptr ds:[LISTING_FLAGS], LISTF_MACROS
	je	@@1
	call	far ptr UNLIST_LINE_ALWAYS
@@1:	push	ss
	pop	es
	mov	di, PROCEND_NAME
	mov	cx, 7
	call	far ptr PUSH_SOURCE
	mov	bx, USES_REGISTERS
	mov	cl, byte ptr ds:[USES_COUNT]
	xor	ch, ch
	jcxz	@@3
	add	bx, cx
	add	bx, cx
@@2:	dec	bx
	dec	bx
	push	cx
	push	ss
	pop	es
	mov	di, GENERATED_LINE
	mov	si, TXT_POP
	call	COPY_STRING_NO_END
	mov	ax, word ptr [bx]
	push	bx
	call	COPY_SYMBOL_NAME
	mov	al, 0Dh
	stosb
	mov	bx, GENERATED_LINE
	call	far ptr QUEUE_TEXT_LINE
	pop	bx
	pop	cx
	loop	@@2
@@3:	mov	al, byte ptr ds:[PROC_LANGUAGE_FLAGS]
	and	ax, 7
	shl	ax, 1
	mov	bx, ax
	jmp	word ptr [bx+EPILOG_HANDLERS]
; EPILOG_WINDOWS: the exit code of a WINDOWS procedure.
EPILOG_WINDOWS:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	je	EPILOG_NORMAL
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	je	@@4
	mov	bx, EPILOG_LOCALS_LINES
	call	QUEUE_TEXT_LINES
@@4:	mov	bx, EPILOG_WINDOWS_LINES
	call	QUEUE_TEXT_LINES
	jmp	short EPILOG_RET
; EPILOG_ODDNEAR: an ODDNEAR procedure's exit: the odd frame removed for a near one, the plain frame
; for a far one.
EPILOG_ODDNEAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	jne	EPILOG_FRAME
	jmp	short EPILOG_ODD
; EPILOG_ODDFAR: an ODDFAR procedure's exit: the odd frame removed for a far one, the plain frame
; for a near one.
EPILOG_ODDFAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	je	EPILOG_FRAME
; EPILOG_ODD: queue MOV SP,BP (when there are locals), POP BP / DEC BP, then EPILOG_RET.
EPILOG_ODD:	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	je	@@1
	mov	bx, TXT_MOV_SP_BP
	call	far ptr QUEUE_TEXT_LINE
@@1:	mov	bx, LINES_ODD_EPILOG
	call	QUEUE_TEXT_LINES
	jmp	short EPILOG_RET
; EPILOG_NORMAL, EPILOG_ODDNEAR, EPILOG_ODDFAR: the exit code for each prolog type (POP BP,
; DEC BP for an odd frame), then EPILOG_RET.
EPILOG_NORMAL:	mov	ax, word ptr ds:[PROC_ARG_SIZE]
	or	ax, word ptr ds:[PROC_ARG_SIZE+2]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	je	EPILOG_RET
; EPILOG_FRAME: queue MOV SP,BP (with locals) and POP BP, or LEAVEW for 186 or later code
; (MODEF_P186, set by .186 and later); EPILOG_RET then queues RET (with the argument size when
; the callee pops) and starts the queued text.
EPILOG_FRAME:	test	byte ptr ds:[MODE_FLAGS], MODEF_P186
	jne	@@2
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	je	@@1
	mov	bx, TXT_MOV_SP_BP
	call	far ptr QUEUE_TEXT_LINE
@@1:	mov	bx, TXT_POP_BP
	call	far ptr QUEUE_TEXT_LINE
	jmp	short EPILOG_RET
@@2:	mov	bx, TXT_LEAVEW
	call	far ptr QUEUE_TEXT_LINE
EPILOG_RET:	xor	ax, ax
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_CALLEE_POPS
	je	@@1
	mov	ax, word ptr ds:[PROC_ARG_SIZE]
@@1:	push	ss
	pop	es
	mov	di, EPILOG_RET_VALUE
	call	PUT_HEX_WORD
	mov	bx, TXT_RET
	call	far ptr QUEUE_TEXT_LINE
	call	far ptr START_QUEUED_TEXT
	ret
; EMIT_STARTUP, EMIT_STARTUP_END: STARTUPCODE's lines, queued from the source "STARTUP" and
; started: in the tiny model ORG 100h and the label @Startup; with MODELF_TCHUGE only
; the label; otherwise the label, DS loaded with @data and, unless the stack is FARSTACK
; (RSF_FARSTACK), SS made DGROUP with SP adjusted (SHL BX,4 for 186 or later code;
; else four SHL BX,1, then MOV SS,DX / ADD SP,BX between CLI and STI); EMIT_STARTUP_END queues END
; @Startup at the end of the source.
EMIT_STARTUP:	push	ss
	pop	es
	mov	di, STARTUP_NAME
	mov	cx, 7
	call	far ptr PUSH_SOURCE
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TINY
	mov	bx, STARTUP_TINY_LINES
	jne	@@1
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TCHUGE
	mov	bx, STARTUP_LABEL_LINES
	jne	@@1
	mov	bx, STARTUP_DS_LINES
	call	QUEUE_TEXT_LINES
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FARSTACK
	jne	@@2
	mov	bx, STARTUP_SS_LINES
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	@@1
	mov	bx, STARTUP_SS_286_LINES
@@1:	call	QUEUE_TEXT_LINES
@@2:	call	far ptr START_QUEUED_TEXT
	ret
EMIT_STARTUP_END:	push	ss
	pop	es
	mov	di, END_NAME
	mov	cx, 3
	call	far ptr PUSH_SOURCE
	mov	bx, TXT_END_STARTUP
	call	far ptr QUEUE_TEXT_LINE
	call	far ptr START_QUEUED_TEXT
	ret
; QUEUE_TEXT_LINES: QUEUE_TEXT_LINE for each line of the zero-ended list of strings at BX.
QUEUE_TEXT_LINES:	mov	cx, word ptr [bx]
	jcxz	@@1
	add	bx, 2
	push	bx
	mov	bx, cx
	call	far ptr QUEUE_TEXT_LINE
	pop	bx
	jmp	QUEUE_TEXT_LINES
@@1:	ret
; MAKE_PUBLICDLL: PUBLICDLL for the symbol DX: like MAKE_PUBLIC for an undefined one; a kind without
; bit 20h or
; with bit 10h is "Can't make variable public"; else marked or its object item added.
MAKE_PUBLICDLL:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@1
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	je	@@2
@@1:	mov	bx, dx
	mov	dx, ax
	call	XREF_NOTE_USE
	mov	ax, bx
	call	SYMBOL_KIND
	and	al, 3Fh
	cmp	al, 0
	jne	@@3
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	ERROR_PUBLIC_UNDEFINED
@@2:	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	ret
@@3:	test	al, 20h
	je	ERROR_CANT_PUBLIC
	test	al, 10h
	jne	ERROR_CANT_PUBLIC
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@4
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@5
	mov	ax, dx
	mov	dx, bx
	jmp	PUBLICDLL_SYMBOL_ITEM
@@4:	mov	es, bx
	call	MARK_PUBLICDLL
	xor	al, al
@@5:	ret
; MAKE_PUBLIC: PUBLIC for the symbol DX: undefined in the first pass the line is marked as a forward
; reference, in a later pass "Undefined symbol"; otherwise MAKE_PUBLIC_BODY.
MAKE_PUBLIC:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@1
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	je	@@2
@@1:	mov	bx, dx
	mov	dx, ax
	call	XREF_NOTE_USE
	mov	ax, bx
	call	SYMBOL_KIND
	and	al, 3Fh
	cmp	al, 0
	jne	MAKE_PUBLIC_BODY
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	ERROR_PUBLIC_UNDEFINED
@@2:	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	ret
; ERROR_PUBLIC_UNDEFINED, MAKE_PUBLIC_BODY: ERROR_PUBLIC_UNDEFINED: "Undefined symbol" (the symbol
; BX) for PUBLIC or PUBLICDLL of a name still undefined in a later pass. MAKE_PUBLIC_BODY:
; MAKE_PUBLIC for a defined symbol: a label kind with bit 10h, a text macro or an external is
; "Can't make variable public"; else in Ideal mode its object item is added (PUBLIC_SYMBOL_ITEM)
; except in the listing pass (PASSF_LISTONLY), in MASM mode the symbol is marked public
; (MARK_PUBLIC).
ERROR_PUBLIC_UNDEFINED:	mov	cx, E_UNDEFINED_SYMBOL+ERRF_SYMBOL
	mov	di, bx
	jmp	ERROR_REPORT
; ERROR_CANT_PUBLIC: "Can't make variable public" (the symbol BX).
ERROR_CANT_PUBLIC:	mov	di, bx
	mov	cx, E_CANT_MAKE_VARIABLE_PUBLIC+ERRF_SYMBOL
	jmp	ERROR_REPORT
MAKE_PUBLIC_BODY:	test	al, 20h
	je	@@1
	test	al, 10h
	jne	ERROR_CANT_PUBLIC
	jmp	short @@2
@@1:	and	al, 1Fh
	cmp	al, 1
	je	ERROR_CANT_PUBLIC
	cmp	al, 9
	je	ERROR_CANT_PUBLIC
@@2:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@3
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@4
	mov	ax, dx
	mov	dx, bx
	jmp	short PUBLIC_SYMBOL_ITEM
@@3:	mov	es, bx
	call	MARK_PUBLIC
	xor	al, al
@@4:	ret
; PUBLIC_SYMBOL_ITEM, PUBLICDLL_SYMBOL_ITEM, REFERENCED_SYMBOL_ITEM: the symbol DX's address
; evaluated (SYMBOL_ADDRESS), then its object item added.
PUBLIC_SYMBOL_ITEM:	call	SYMBOL_ADDRESS
	call	ADD_OBJ_PUBLIC
	xor	al, al
	ret
PUBLICDLL_SYMBOL_ITEM:	call	SYMBOL_ADDRESS
	call	ADD_OBJ_PUBLICDLL
	xor	al, al
	ret
REFERENCED_SYMBOL_ITEM:	call	SYMBOL_ADDRESS
	call	ADD_OBJ_PUBLIC_REF
	xor	al, al
	ret
; SYMBOL_ADDRESS: the symbol DX evaluated as an operand: DX:AX its offset, CX the object item of
; its segment and BX that of its group (the segment's when it has none), both 0 for an absolute
; value (which must be a plain number); ES = the symbol on return.
SYMBOL_ADDRESS:	push	dx
	call	TERM_SYMBOL
	pop	cx
	call	EVAL_OPERAND
	test	byte ptr es:[OPND_SIZE], TC_TYPED
	je	@@2
	call	CHECK_NO_REGISTERS
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@3
	mov	ax, word ptr es:[OPND_SEGMENT]
	push	cx
	and	ax, ax
	je	@@1
	mov	es, ax
	call	SEGMENT_AND_GROUP
@@1:	mov	bx, cx
	mov	cx, ax
	mov	es, word ptr ds:[LEFT_OPERAND]
	jmp	short @@4
@@2:	call	NEED_SCALAR
	call	NEED_ABSOLUTE
@@3:	push	cx
	xor	cx, cx
	xor	bx, bx
@@4:	mov	ax, word ptr es:[OPND_VALUE]
	mov	dx, word ptr es:[OPND_VALUE_HIGH]
	pop	di
	mov	es, di
	ret
; FRAME_ITEM_OPERAND: a frame item (LOCAL, ARG) as a BP-relative operand, defined as an equate.
FRAME_ITEM_OPERAND:	push	ax
	push	dx
	push	cx
	push	di
	call	NEW_OPERAND
	pop	di
	pop	cx
	pop	dx
	pop	ax
	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], dx
	mov	al, dh
	cbw
	mov	byte ptr es:[OPND_VALUE_TOP], ah
	mov	ax, 46h
	add	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	mov	word ptr es:[OPND_BASE], ax
	mov	word ptr es:[OPND_FLAGS], OPNDF_REGISTER+OPSTF_BRACKETS*256
	push	bx
	push	di
	push	cx
	call	OPERAND_AS_POINTER
	pop	cx
	pop	di
	pop	bx
	mov	dl, bl
	test	bl, 20h
	je	@@1
	sub	bl, 0A0h
	mov	byte ptr es:[OPND_SIZE], bl
	mov	word ptr es:[OPND_TYPE], di
@@1:	mov	ax, es
	push	ax
	mov	es, cx
	call	CHECK_NUMERIC_EQUATE_NAME
	pop	ax
	jne	@@2
	call	DEFINE_EQUALS_VALUE
@@2:	xor	al, al
	ret
; NUMBER_EQUALS_VALUE: a new operand holding the number DX:AX, then EQUALS_VALUE: the name CX made
; an "=" equate of it and listed.
NUMBER_EQUALS_VALUE:	push	ax
	push	dx
	push	cx
	call	NEW_OPERAND
	pop	cx
	pop	dx
	pop	ax
	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], dx
; EQUALS_VALUE: "=": the expression evaluated and the name made a numeric equate of it.
EQUALS_VALUE:	call	EVAL_OPERAND
	mov	ax, es
	push	ax
	call	@@2
	mov	es, cx
	call	CHECK_NUMERIC_EQUATE_NAME
	pop	ax
	jne	@@1
	call	XREF_DEF_IF_LISTING
	call	DEFINE_EQUALS_VALUE
@@1:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	LIST_EQUATE_IF
	xor	al, al
	ret
; NUMERIC_EQU_VALUE: "name EQU expression" once the expression has been evaluated (TRY_EXPRESSION
; in NAMED_EQU; the operand in ES, the name CX): the name made a numeric EQU equate
; (CHECK_EQUATE_NAME, DEFINE_NUMERIC_EQUATE; "=" uses CHECK_NUMERIC_EQUATE_NAME and
; DEFINE_EQUALS_VALUE), then listed.
NUMERIC_EQU_VALUE	label	near
	mov	word ptr ds:[LEFT_OPERAND], es
	mov	ax, es
	push	ax
	call	@@2
	mov	es, cx
	call	CHECK_EQUATE_NAME
	pop	ax
	jne	@@4
	call	XREF_DEF_IF_LISTING
	call	DEFINE_NUMERIC_EQUATE
@@4:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	LIST_EQUATE_IF
	xor	al, al
	ret
@@2:	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	je	@@3
	ret
@@3:	xor	ax, ax
	and	byte ptr es:[OPND_STATE], not (OPSTF_OFFSET+OPSTF_SEGMENT_PART+OPSTF_PTR_TYPE)
	mov	word ptr es:[OPND_ASSUME_SEGMENT], ax
	mov	word ptr es:[OPND_ASSUME_REG], ax
	mov	word ptr es:[OPND_ASSUME_FRAME], ax
	mov	byte ptr es:[OPND_PTR_SIZE], al
	mov	word ptr es:[OPND_PTR_TYPE], ax
	ret
; ASSUME_ITEM_VALUE: the segment or group a register is assumed to ("Expecting segment or group
; quantity").
ASSUME_ITEM_VALUE:	call	EVAL_OPERAND
	mov	es, cx
	call	CHECK_REGISTER_NAME
	jne	@@1
	push	es
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	CHECK_SEGMENT_QUANTITY
	mov	ax, es
	pop	es
	call	DEFINE_SEGREG_ASSUME
@@1:	xor	al, al
	ret
; END_START_ADDRESS: END's operand, the program's start address.
END_START_ADDRESS:	call	EVAL_OPERAND
	call	NEED_POINTER
	call	CHECK_NO_REGISTERS
	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	NO_START_ADDRESS
	mov	bx, word ptr es:[OPND_FRAME]
	mov	di, word ptr es:[OPND_SEGMENT]
	mov	ax, word ptr es:[OPND_VALUE]
	mov	dx, word ptr es:[OPND_VALUE_HIGH]
	mov	cl, 0FFh
	jmp	NOTE_START_ADDRESS
; NO_START_ADDRESS: END without a start address.
NO_START_ADDRESS:	xor	cl, cl
	jmp	NOTE_START_ADDRESS
; ORG_ADDRESS: ORG's operand: the new location ("Illegal origin address").
ORG_ADDRESS:	call	OPERAND_VALUE_FORM
	call	EVAL_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	NEED_PLAIN_VALUE
	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	ERROR_FORWARD_REF
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	CHECK_TRUNCATION
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	cmp	word ptr es:[OPND_SEGMENT], ax
	je	CHECK_TRUNCATION
	mov	cx, E_ILLEGAL_ORIGIN_ADDRESS
	call	ERROR_REPORT
	jmp	short CHECK_TRUNCATION
; OPERAND_VALUE: the operand ES made final, which must be an absolute plain number: AX its low
; word, CX its high word under Ideal or .386 (MODEF_P386+MODEF_IDEAL), else 0 after the truncation
; check (CHECK_TRUNCATION); a forward reference is "Illegal forward reference".
OPERAND_VALUE:	call	EVAL_OPERAND
	call	NEED_SCALAR
	call	NEED_ABSOLUTE
	cmp	word ptr es:[OPND_SYMBOL], 0
	je	CHECK_TRUNCATION
; ERROR_FORWARD_REF: "Illegal forward reference".
ERROR_FORWARD_REF:	and	byte ptr ds:[LINE_STATUS_FLAGS], not LINEF_FORWARD_REF
	mov	di, word ptr es:[OPND_SYMBOL]
	mov	cx, E_ILLEGAL_FORWARD_REFERENCE+ERRF_SYMBOL
	call	ERROR_REPORT
; CHECK_TRUNCATION: the operand's value in AX (low word) and CX: under Ideal or .386
; (MODEF_P386+MODEF_IDEAL) CX is the high word, unchecked; otherwise CX = 0 and the warning "32-bit
; value truncated to 16 bits" when the high word is not the sign of the byte above it
; (OPND_VALUE_TOP).
CHECK_TRUNCATION:	mov	ax, word ptr es:[OPND_VALUE]
	mov	cx, word ptr es:[OPND_VALUE_HIGH]
	test	word ptr ds:[MODE_FLAGS], MODEF_P386+MODEF_IDEAL
	jne	@@2
	push	ax
	mov	al, byte ptr es:[OPND_VALUE_TOP]
	cbw
	cmp	ax, cx
	je	@@1
	mov	cx, E_32_BIT_VALUE_TRUNCATED+ERRF_WARNING
	call	ERROR_REPORT
@@1:	xor	cx, cx
	pop	ax
	ret
@@2:	xor	bl, bl
	ret
; OPERAND_COUNT: OPERAND_VALUE, which must be a positive count (1 for anything else).
OPERAND_COUNT:	call	OPERAND_VALUE
	cmp	byte ptr es:[OPND_VALUE_TOP], 0
	jne	@@1
	mov	bx, ax
	or	bx, cx
	je	@@1
	ret
@@1:	mov	cx, E_POSITIVE_COUNT_NEEDED
	call	ERROR_REPORT
	mov	ax, 1
	xor	cx, cx
	ret
; TYPE_OPERAND: a type operand (LABEL, PROC): BL its kind, DI the type.
TYPE_OPERAND:	call	EVAL_OPERAND
	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	ERROR_TYPE_SPECIFIER
	mov	di, word ptr es:[OPND_TYPE]
	mov	bl, byte ptr es:[OPND_SIZE]
	test	bl, TC_TYPED
	je	@@1
	sub	bl, 60h
@@1:	xor	ax, ax
	ret
; ERROR_TYPE_SPECIFIER: "Missing or illegal type specifier" (forward reference).
ERROR_TYPE_SPECIFIER:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	mov	ax, word ptr es:[OPND_SYMBOL]
	je	@@1
	mov	di, ax
	mov	cx, E_BAD_TYPE+ERRF_SYMBOL
	call	ERROR_REPORT
@@1:	xor	bl, bl
	xor	di, di
	ret
; EVAL_OPERAND: the operand ES, kept at LEFT_OPERAND, made final (its value and kind).
EVAL_OPERAND:	mov	word ptr ds:[LEFT_OPERAND], es
	push	cx
	call	RESOLVE_OPERAND
	pop	cx
	ret
; CHECK_SEGMENT_QUANTITY: ASSUME's value checked: a register is "Illegal use of register", a
; defined relocatable value that is no segment or group (OPND_RELOC kind 4) is "Expecting segment
; or group quantity", each with its part dropped; a plain number or an undefined symbol passes.
CHECK_SEGMENT_QUANTITY:	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE+OPNDF_REGISTER
	jne	@@1
	ret
@@1:	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	je	@@2
	mov	cx, E_ILLEGAL_USE_OF_REGISTER
	call	ERROR_CLEAR_REGISTERS
@@2:	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@3
	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@3
	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	cmp	al, 4
	je	@@3
	mov	cx, E_NEED_SEGMENT_OR_GROUP
	jmp	ERROR_REPORT_CLEAR
@@3:	ret
; DATA_ITEM_DB, DATA_ITEM_DW, DATA_ITEM_DD, DATA_ITEM_DQ, DATA_ITEM_DF, DATA_ITEM_DT: one item of
; DB (a byte, or a string's bytes), DW, DD, DQ, DF or DT emitted: AX its size in bytes; for an
; address or a PTR-typed value BH its pointer kind (1 near, 2 far, 3 near 32-bit, 4 far 48-bit)
; with BL and DI the type it points to (ITEM_TYPE), kept by the caller in DATA_PTR_TARGET_CODE and
; DATA_PTR_TARGET for the debug pointer type; BH 0 for a plain value.
DATA_ITEM_DB:	call	START_OPERAND_ONLY
	call	NEED_SCALAR
	test	byte ptr es:[OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@4
	call	NEED_ABSOLUTE
	mov	ah, byte ptr es:[OPND_FLAGS]
	and	ah, OPNDF_NEGATIVE
	mov	es, word ptr es:[OPND_NUMBER_NAME]
	call	SYMBOL_NAME
	call	NUMBER_VALUE
	push	cx
	jcxz	@@3
	cld
@@1:	mov	al, byte ptr [bx]
	inc	bx
	push	bx
	call	EMIT_BYTE
	pop	bx
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	@@2
	push	bx
	push	cx
	call	FLUSH_EMITTED_ANY
	pop	cx
	pop	bx
	push	bx
	call	CLEAR_EMITTED
	pop	bx
@@2:	loop	@@1
@@3:	call	FLUSH_EMITTED_ANY
	pop	ax
	xor	bh, bh
	ret
@@4:	call	BYTE_VALUE
	call	EMIT_IMM8
	call	FLUSH_EMITTED_ANY
	mov	ax, 1
	xor	bh, bh
	ret
DATA_ITEM_DW:	call	START_ONE_OPERAND
	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@2
	call	NEED_SCALAR
	call	WORD_VALUE
	call	EMIT_IMM16
	push	es
	call	FLUSH_EMITTED_ANY
	pop	es
	mov	ax, 2
	test	byte ptr es:[OPND_STATE], OPSTF_PTR_TYPE
	jne	@@1
	xor	bh, bh
	ret
@@1:	mov	bh, 1
	jmp	ITEM_TYPE_OVERRIDE
@@2:	call	WORD_ADDRESS_VALUE
	call	EMIT_IMM16
	push	es
	call	FLUSH_EMITTED_ANY
	pop	es
	mov	ax, 2
	mov	bh, 1
	jmp	ITEM_TYPE
; DATA_ITEM_DD: one DD item: a number (or real) as 4 bytes, a 32-bit immediate, or an address: a
; 32-bit offset under 32-bit addressing, else a 16-bit far address; AX = 4, BH the pointer kind
; for the debug type (2 far, 3 near 32-bit; also for a PTR-typed immediate), 0 for a plain value.
DATA_ITEM_DD:	call	START_OPERAND_ONLY
	test	byte ptr es:[OPND_STATE], OPSTF_OFFSET
	jne	@@1
	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@5
@@1:	call	NEED_SCALAR
	test	byte ptr es:[OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@2
	call	NEED_ABSOLUTE
	mov	ah, byte ptr es:[OPND_FLAGS]
	and	ah, OPNDF_NEGATIVE
	mov	es, word ptr es:[OPND_NUMBER_NAME]
	call	SYMBOL_NAME
	call	NUMBER_VALUE_DWORD
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	EMIT_4_BYTES
	call	FLUSH_EMITTED_ANY
	mov	ax, 4
	xor	bh, bh
	ret
@@2:	call	NEED_PLAIN_VALUE
	call	EMIT_IMM32
	push	es
	call	FLUSH_EMITTED_ANY
	pop	es
	test	byte ptr es:[OPND_STATE], OPSTF_PTR_TYPE
	jne	@@3
	mov	ax, 4
	xor	bh, bh
	ret
@@3:	call	IS_32BIT_OPERAND
	mov	bh, 2
	jae	@@4
	mov	bh, 3
@@4:	mov	ax, 4
	jmp	ITEM_TYPE_OVERRIDE
@@5:	call	RESOLVE_OPERAND
	call	IS_32BIT_ADDRESSING
	jae	@@6
	call	DWORD_ADDRESS_VALUE
	call	EMIT_IMM32
	push	es
	call	FLUSH_EMITTED_ANY
	pop	es
	mov	ax, 4
	mov	bh, 3
	jmp	ITEM_TYPE
@@6:	call	FAR16_OFFSET_VALUE
	call	EMIT_FAR_16
	push	es
	call	FLUSH_EMITTED_ANY
	pop	es
	mov	ax, 4
	mov	bh, 2
	jmp	ITEM_TYPE
; DATA_ITEM_DQ: one DQ item: a number (or real) as 8 bytes, or an immediate value; AX = 8.
DATA_ITEM_DQ:	call	START_OPERAND_ONLY
	call	NEED_SCALAR
	test	byte ptr es:[OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@1
	call	NEED_ABSOLUTE
	mov	ah, byte ptr es:[OPND_FLAGS]
	and	ah, OPNDF_NEGATIVE
	mov	es, word ptr es:[OPND_NUMBER_NAME]
	call	SYMBOL_NAME
	call	NUMBER_VALUE_QWORD
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	EMIT_8_BYTES
	call	FLUSH_EMITTED_ANY
	mov	ax, 8
	xor	bh, bh
	ret
@@1:	call	NEED_PLAIN_VALUE
	call	EMIT_QWORD_ADDRESS
	call	FLUSH_EMITTED_ANY
	mov	ax, 8
	xor	bh, bh
	ret
; DATA_ITEM_DF: one DF item: a number as 6 bytes, an immediate value, or a 48-bit far address; AX =
; 6, BH the
; address kind for the debug type.
DATA_ITEM_DF:	call	START_OPERAND_ONLY
	test	byte ptr es:[OPND_STATE], OPSTF_OFFSET
	jne	@@1
	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@4
@@1:	call	NEED_SCALAR
	test	byte ptr es:[OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@2
	call	NEED_ABSOLUTE
	mov	ah, byte ptr es:[OPND_FLAGS]
	and	ah, OPNDF_NEGATIVE
	mov	es, word ptr es:[OPND_NUMBER_NAME]
	call	SYMBOL_NAME
	call	NUMBER_VALUE_PWORD
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	EMIT_6_BYTES
	call	FLUSH_EMITTED_ANY
	mov	ax, 6
	xor	bh, bh
	ret
@@2:	call	NEED_PLAIN_VALUE
	call	EMIT_PWORD_ADDRESS
	push	es
	call	FLUSH_EMITTED_ANY
	pop	es
	mov	ax, 6
	test	byte ptr es:[OPND_STATE], OPSTF_PTR_TYPE
	jne	@@3
	xor	bh, bh
	ret
@@3:	mov	bh, 4
	jmp	short ITEM_TYPE_OVERRIDE
@@4:	call	CHECK_NO_REGISTERS
	call	EMIT_FAR_32
	push	es
	call	FLUSH_EMITTED_ANY
	pop	es
	mov	ax, 6
	mov	bh, 4
	jmp	short ITEM_TYPE
; DATA_ITEM_DT: one DT item: a number (or real) as 10 bytes, or an immediate value; AX = 10.
DATA_ITEM_DT:	call	START_OPERAND_ONLY
	call	NEED_SCALAR
	test	byte ptr es:[OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@1
	call	NEED_ABSOLUTE
	mov	ah, byte ptr es:[OPND_FLAGS]
	and	ah, OPNDF_NEGATIVE
	mov	es, word ptr es:[OPND_NUMBER_NAME]
	call	SYMBOL_NAME
	call	NUMBER_VALUE_TBYTE
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	EMIT_10_BYTES
	call	FLUSH_EMITTED_ANY
	mov	ax, 0Ah
	xor	bh, bh
	ret
@@1:	call	NEED_PLAIN_VALUE
	call	EMIT_TBYTE_ADDRESS
	call	FLUSH_EMITTED_ANY
	mov	ax, 0Ah
	xor	bh, bh
	ret
; ITEM_TYPE_OVERRIDE, ITEM_TYPE: a data item's target type for its debug pointer type: BL the type
; code (the size code less 60h) and DI the type, from its PTR type (OPND_PTR_SIZE, OPND_PTR_TYPE)
; or from its own (OPND_SIZE, OPND_TYPE).
ITEM_TYPE_OVERRIDE:	mov	bl, byte ptr es:[OPND_PTR_SIZE]
	sub	bl, 60h
	mov	di, word ptr es:[OPND_PTR_TYPE]
	ret
ITEM_TYPE:	mov	bl, byte ptr es:[OPND_SIZE]
	sub	bl, 60h
	mov	di, word ptr es:[OPND_TYPE]
	ret
; RESERVE_1, RESERVE_2, RESERVE_4, RESERVE_6, RESERVE_8, RESERVE_10: a "?" value of DB, DW, DD,
; DF/DP, DQ or DT.
RESERVE_1:	mov	ax, 1
	xor	cx, cx
	push	ax
	call	RESERVE_BYTES
	pop	ax
	mov	cx, 0
	ret
RESERVE_2:	mov	ax, 2
	xor	cx, cx
	push	ax
	call	RESERVE_BYTES
	pop	ax
	mov	cx, 0
	ret
RESERVE_4:	mov	ax, 4
	xor	cx, cx
	push	ax
	call	RESERVE_BYTES
	pop	ax
	mov	cx, 0
	ret
RESERVE_6:	mov	ax, 6
	xor	cx, cx
	push	ax
	call	RESERVE_BYTES
	pop	ax
	mov	cx, 0
	ret
RESERVE_8:	mov	ax, 8
	xor	cx, cx
	push	ax
	call	RESERVE_BYTES
	pop	ax
	mov	cx, 0
	ret
RESERVE_10:	mov	ax, 0Ah
	xor	cx, cx
	push	ax
	call	RESERVE_BYTES
	pop	ax
	mov	cx, 0
	ret
; EMIT_OPCODE: an instruction of one byte, CL: emitted on a line of its own.
EMIT_OPCODE:	call	CLEAR_EMITTED
	mov	al, cl
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED_ANY
; EMIT_FWAIT: FWAIT (9Bh); in emulation mode (MODEF_EMUL, EMUL or /e) NOP and FWAIT (90h 9Bh)
; with the emulator's fixup (FIWRQQ).
EMIT_FWAIT:	call	CLEAR_EMITTED
	test	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	jne	@@1
	mov	al, 9Bh
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@1:	mov	di, EMU_FIWRQQ
	call	EMULATOR_FIXUP
	mov	al, 90h
	call	EMIT_BYTE
	mov	al, 9Bh
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
; FPU_TBYTE_OPERAND: an FPU instruction with one TBYTE memory operand (not immediate) encoded.
FPU_TBYTE_OPERAND:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	SIZE_TBYTE
	call	ERROR_IMMEDIATE
	call	EMIT_FPU_OPCODE
	jmp	FLUSH_EMITTED
; FPU_MEMORY_OPERAND: an FPU instruction with one memory operand (not immediate), FWAIT first when
; CL bit 4 asks.
FPU_MEMORY_OPERAND:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	ERROR_IMMEDIATE
	test	cl, 10h
	je	@@1
	call	EMIT_FWAIT_IF
@@1:	call	EMIT_FPU_OPCODE
	jmp	FLUSH_EMITTED
; FPU_MEMORY_NOWAIT: a coprocessor memory block operand (environment, state) with no wait: error
; under /e, the opcode CH.
FPU_MEMORY_NOWAIT:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	ERROR_IMMEDIATE
	call	ERROR_CANT_EMULATE
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
; ENC_FNSTSW: the encoder of FNSTSW: a word operand ("Can't emulate" under emulation); FNSTSW AX
; as DF E0 when MODEF_P287 is set (287 or later, inferred); otherwise a memory word with the
; opcode CH and no FWAIT.
ENC_FNSTSW:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	SIZE_WORD
	call	ERROR_CANT_EMULATE
	test	word ptr ds:[MODE_FLAGS], MODEF_P287
	je	@@1
	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@1
	mov	ax, word ptr es:[OPND_BASE]
	cmp	ax, word ptr ds:[REG_AX]	; "AX"
	jne	@@1
	call	NEED_REGISTER
	mov	al, 0DFh
	call	EMIT_BYTE
	mov	al, 0E0h
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@1:	call	ERROR_IMMEDIATE
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
; ENC_FSTSW: the encoder of FSTSW: a word operand; with MODEF_P287 (287 or later, inferred)
; FSTSW AX is 9B DF E0 (with the emulator's fixup under emulation) and a memory word gets an
; explicit FWAIT (none under emulation) before EMIT_FPU_OPCODE; without it only the memory form,
; EMIT_FPU_OPCODE supplying the FWAIT.
ENC_FSTSW:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	SIZE_WORD
	test	word ptr ds:[MODE_FLAGS], MODEF_P287
	je	@@4
	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@2
	mov	ax, word ptr es:[OPND_BASE]
	cmp	ax, word ptr ds:[REG_AX]	; "AX"
	jne	@@3
	call	NEED_REGISTER
	test	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	je	@@1
	mov	di, EMU_FIDRQQ
	call	EMULATOR_FIXUP
@@1:	mov	al, 9Bh
	call	EMIT_BYTE
	mov	al, 0DFh
	call	EMIT_BYTE
	mov	al, 0E0h
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@2:	test	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	jne	@@4
@@3:	mov	al, 9Bh
	call	EMIT_BYTE
@@4:	call	ERROR_IMMEDIATE
	call	EMIT_FPU_OPCODE
	jmp	FLUSH_EMITTED
; FPU_WORD_OPERAND: a coprocessor word operand (control or status word): made a word, FWAIT first
; when CL bit 4 is set.
FPU_WORD_OPERAND:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	SIZE_WORD
	call	ERROR_IMMEDIATE
	test	cl, 10h
	je	@@1
	call	EMIT_FWAIT_IF
@@1:	call	EMIT_FPU_OPCODE
	jmp	FLUSH_EMITTED
; FPU_WORD_NOWAIT: a coprocessor word operand with no wait: made a word, error under /e, the opcode
; CH with no FWAIT.
FPU_WORD_NOWAIT:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	SIZE_WORD
	call	ERROR_IMMEDIATE
	call	ERROR_CANT_EMULATE
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
; FPU_REAL_OPERAND, FPU_LOAD_STORE_REAL, FPU_INTEGER_LOAD_STORE, FPU_INTEGER_OPERAND,
; FPU_TBYTE_OPERAND, FPU_WORD_OPERAND, FPU_WORD_NOWAIT, FPU_MEMORY_OPERAND, FPU_MEMORY_NOWAIT: the
; coprocessor encoders' operand forms: a doubleword or quadword real; a real or ten bytes (FLD,
; FSTP; ten bytes use opcode DBh); an integer of a word to a quadword (FILD, FISTP); a word or
; doubleword integer; ten bytes (FBLD, FBSTP); a word (control/status word), with or without the
; wait; a memory block (environment, state), with or without the wait.
FPU_REAL_OPERAND:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	NEED_REAL_SIZE
	call	ERROR_IMMEDIATE
	call	EMIT_FPU_SIZED
	jmp	FLUSH_EMITTED
FPU_LOAD_STORE_REAL:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	NEED_REAL_OR_TBYTE
	call	ERROR_IMMEDIATE
	cmp	byte ptr es:[OPND_SIZE], TC_TBYTE
	jne	@@1
	mov	ch, 0DBh
	call	EMIT_FPU_OPCODE
	jmp	FLUSH_EMITTED
@@1:	mov	cl, ch
	mov	ch, 0D9h
	call	EMIT_FPU_SIZED
	jmp	FLUSH_EMITTED
FPU_INTEGER_LOAD_STORE:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	NEED_INTEGER_SIZE
	call	ERROR_IMMEDIATE
	cmp	byte ptr es:[OPND_SIZE], TC_QWORD
	jne	@@1
	mov	ch, 0DBh
	call	EMIT_FPU_SIZED
	jmp	FLUSH_EMITTED
@@1:	mov	cl, ch
	mov	ch, 0DBh
	call	EMIT_FPU_SIZED
	jmp	FLUSH_EMITTED
FPU_INTEGER_OPERAND:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	NEED_WORD_OR_DWORD
	call	ERROR_IMMEDIATE
	call	EMIT_FPU_SIZED
	jmp	FLUSH_EMITTED
; FPU_NO_OPERANDS_BODY: a coprocessor instruction without memory operand, the two opcode bytes CH,
; CL (the no-operand instructions, and the forms with ST(1) implied): under /e the emulator's
; fixup (slot EMU_FIDRQQ) and an FWAIT; otherwise an FWAIT, left out when a 287 or 387 is selected
; (MODEF_P287, set by .287 and .387 and also by .286 and later) except for the DBh group
; (FCLEX, FDISI, FENI, FINIT, FSETPM), which always gets one; then CH and CL on a line of their
; own.
FPU_NO_OPERANDS_BODY:	call	CLEAR_EMITTED
	test	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	je	@@1
	mov	di, EMU_FIDRQQ
	call	EMULATOR_FIXUP
	jmp	short @@2
@@1:	cmp	ch, 0DBh
	je	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_P287
	jne	@@3
@@2:	mov	al, 9Bh
	call	EMIT_BYTE
@@3:	mov	al, ch
	call	EMIT_BYTE
	mov	al, cl
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
; EMIT_CH_CL: the opcode bytes CH, CL on a line of their own.
EMIT_CH_CL:	call	CLEAR_EMITTED
	mov	al, ch
	call	EMIT_BYTE
	mov	al, cl
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
; FPU_ONE_OPERAND, FPU_TWO_OPERANDS, FPU_TWO_OPERANDS_BODY: FPU instructions with one or two stack
; registers.
FPU_ONE_OPERAND:	call	START_ONE_OPERAND
	call	ERROR_NOT_SCALAR
	call	FPU_REGISTER_NUMBER
	call	EMIT_FPU_REGISTER_FORM
	jmp	FLUSH_EMITTED
; ENC_FPU_POP_BODY: the encoding ENC_FPU_POP chooses (its operands checked, the bytes emitted).
ENC_FPU_POP_BODY:	call	START_TWO_OPERANDS
	call	ERROR_NOT_SCALAR
	call	FPU_REGISTER_NUMBER
	mov	dh, cl
	push	dx
	cmp	byte ptr es:[OPND_VALUE], 0
	je	FPU_TWO_OPERANDS_BODY
	mov	ax, E_INVALID_OPERANDS
	call	ERROR_REPORT_AX
	mov	byte ptr es:[OPND_VALUE], 0
	jmp	short FPU_TWO_OPERANDS_BODY
FPU_TWO_OPERANDS:	push	dx
	call	START_TWO_OPERANDS
	call	ERROR_NOT_SCALAR
	call	FPU_REGISTER_NUMBER
FPU_TWO_OPERANDS_BODY:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	FPU_REGISTER_NUMBER
	pop	dx
	cmp	byte ptr es:[OPND_VALUE], 0
	je	@@1
	mov	es, word ptr ds:[RIGHT_OPERAND]
	cmp	byte ptr es:[OPND_VALUE], 0
	jne	@@2
	or	ch, 4
	mov	dh, cl
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[OPND_VALUE]
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[OPND_VALUE], al
@@1:	mov	cl, dh
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_FPU_REGISTER_FORM
	jmp	FLUSH_EMITTED
@@2:	mov	ax, E_INVALID_OPERANDS
	call	ERROR_REPORT_AX
	jmp	FLUSH_EMITTED
; ERROR_CANT_EMULATE: under /e, "Can't emulate 8087 instruction".
ERROR_CANT_EMULATE:	test	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	jne	@@1
	ret
@@1:	mov	ax, E_CANT_EMULATE_8087
	jmp	ERROR_REPORT_AX
; EMIT_FWAIT_IF: an FWAIT (9Bh) only when a 287 or 387 is selected (MODEF_P287, set by .287
; and .387 and also by .286 and later) and not under /e: there EMIT_FPU_OPCODE leaves its own
; FWAIT out (EMIT_FPU_OPCODE (*1)), so the instructions whose CL bit 4 asks for a wait
; (FPU_MEMORY_OPERAND, FPU_WORD_OPERAND) get one this way.
EMIT_FWAIT_IF:	test	word ptr ds:[MODE_FLAGS], MODEF_P287
	je	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	jne	@@1
	mov	al, 9Bh
	jmp	EMIT_BYTE
@@1:	ret
; ENC_LOOP_BODY: the body of ENC_LOOP.
ENC_LOOP_BODY:	call	START_ONE_OPERAND
	call	NEED_CODE_TARGET
	jmp	short LOOP_EMIT
; ENC_LOOP_16_BODY: the encoding ENC_LOOP_16 chooses (its operands checked, the bytes emitted).
ENC_LOOP_16_BODY:	call	START_ONE_OPERAND
	call	NEED_CODE_TARGET
	call	EMIT_ADSIZE_16
	jmp	short LOOP_EMIT
; ENC_LOOP_32_BODY: the encoding ENC_LOOP_32 chooses (its operands checked, the bytes emitted).
ENC_LOOP_32_BODY:	call	START_ONE_OPERAND
	call	NEED_CODE_TARGET
	call	EMIT_ADSIZE_32
; LOOP_EMIT: emit the loop or JCXZ instruction CL to the target ES: a short jump, unless JUMPS is
; on (MODEF_JUMPS) and the target is not SHORT (kind 87h). Then a far target (kind 89h) that
; JUMP_WITHIN_SEGMENT does not place in this segment (always so without SMART) gets CL with
; displacement 2, a short JMP over the next instruction, and a far JMP (EAh), whatever its
; distance; any other target that SHORT_JUMP_REACHES finds out of short range gets the same with a
; near JMP (E9h); the rest keep the short jump.
LOOP_EMIT:	test	word ptr ds:[MODE_FLAGS], MODEF_JUMPS
	je	@@2
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_TYPED+TC_SHORT
	je	@@2
	cmp	al, TC_TYPED+TC_FAR
	jne	@@1
	call	JUMP_WITHIN_SEGMENT
	jae	@@1
	mov	al, cl
	call	EMIT_BYTE
	mov	al, 2
	call	EMIT_BYTE
	mov	al, 0EBh
	call	EMIT_BYTE
	call	OPERAND_ADDRESS_SIZE
	add	al, 3
	call	EMIT_BYTE
	mov	cl, 0EAh
	call	EMIT_FAR_DIRECT
	jmp	FLUSH_EMITTED
@@1:	call	SHORT_JUMP_REACHES
	jae	@@2
	mov	al, cl
	call	EMIT_BYTE
	mov	al, 2
	call	EMIT_BYTE
	mov	al, 0EBh
	call	EMIT_BYTE
	call	OPERAND_ADDRESS_SIZE
	inc	al
	call	EMIT_BYTE
	mov	cl, 0E9h
	call	EMIT_RELATIVE_JUMP
	jmp	FLUSH_EMITTED
@@2:	call	EMIT_SHORT_JUMP
	jmp	FLUSH_EMITTED
; ENC_JCC_BODY: the encoding ENC_JCC chooses (its operands checked, the bytes emitted).
ENC_JCC_BODY:	call	START_ONE_OPERAND
	call	NEED_CODE_TARGET
	test	word ptr ds:[MODE_FLAGS], MODEF_JUMPS+MODEF_P386
	je	@@1
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_TYPED+TC_SHORT
	je	@@1
	cmp	al, TC_TYPED+TC_FAR
	jne	@@2
	call	JUMP_WITHIN_SEGMENT
	jae	@@2
	mov	al, cl
	xor	al, 1
	call	EMIT_BYTE
	call	OPERAND_ADDRESS_SIZE
	add	al, 3
	call	EMIT_BYTE
	mov	cl, 0EAh
	call	EMIT_FAR_DIRECT
	jmp	FLUSH_EMITTED
@@1:	call	EMIT_SHORT_JUMP
	jmp	FLUSH_EMITTED
@@2:	call	SHORT_JUMP_REACHES
	jae	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@3
	mov	al, cl
	xor	al, 1
	call	EMIT_BYTE
	call	OPERAND_ADDRESS_SIZE
	inc	al
	call	EMIT_BYTE
	mov	cl, 0E9h
	call	EMIT_RELATIVE_JUMP
	jmp	FLUSH_EMITTED
@@3:	mov	al, 0Fh
	call	EMIT_BYTE
; JCC_NEAR_386: a 386 near conditional jump (0F 8x).
JCC_NEAR_386:	xor	cl, 0F0h
	call	EMIT_RELATIVE_JUMP
	jmp	FLUSH_EMITTED
; ENC_JMP: the encoder of JMP.
ENC_JMP:	call	START_ONE_OPERAND
	test	byte ptr es:[OPND_FLAGS], OPNDF_MEMORY
	jne	@@1
	call	JMP_TARGET_KIND
	jae	@@2
@@1:	call	WARN_NEEDS_BRACKETS
	call	NEED_JUMP_SIZE
	call	NEED_REG_OR_MEMORY
	mov	cl, 20h
	call	INDIRECT_JUMP_FORM
	jmp	FLUSH_EMITTED
@@2:	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_TYPED+TC_SHORT
	je	@@5
	cmp	al, TC_TYPED+TC_FAR
	jne	@@4
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	mov	bx, offset JUMP_WITHIN_SEGMENT_ANY
	je	@@3
	mov	bx, offset JUMP_WITHIN_SEGMENT
@@3:	call	bx
	jae	@@4
	mov	cl, 0EAh
	call	EMIT_FAR_DIRECT
	jmp	FLUSH_EMITTED
@@4:	call	SHORT_JUMP_REACHES
	jae	@@5
	mov	cl, 0E9h
	call	EMIT_RELATIVE_JUMP
	jmp	FLUSH_EMITTED
@@5:	mov	cl, 0EBh
	call	EMIT_SHORT_JUMP
	jmp	FLUSH_EMITTED
; ENC_CALL: the encoder of CALL (from INS_CALL): an operand in memory, or one CALL_TARGET_KIND
; sends the indirect way, is checked (WARN_NEEDS_BRACKETS, NEED_JUMP_SIZE: a word, doubleword or
; quadword, or six bytes under .386) and emitted as FFh /2 or /3 (INDIRECT_JUMP_FORM, CL = 10h); a
; far label (kind 89h) gives a far CALL (9Ah), or under SMART with the target in this segment
; (JUMP_WITHIN_SEGMENT) PUSH CS (0Eh) and a near CALL; any other label a near CALL (E8h).
ENC_CALL:	call	START_ONE_OPERAND
	test	byte ptr es:[OPND_FLAGS], OPNDF_MEMORY
	jne	@@1
	call	CALL_TARGET_KIND
	jae	@@2
@@1:	call	WARN_NEEDS_BRACKETS
	call	NEED_JUMP_SIZE
	call	NEED_REG_OR_MEMORY
	mov	cl, 10h
	call	INDIRECT_JUMP_FORM
	jmp	FLUSH_EMITTED
@@2:	cmp	byte ptr es:[OPND_SIZE], TC_TYPED+TC_FAR
	jne	@@4
	call	JUMP_WITHIN_SEGMENT
	jae	@@3
	mov	cl, 9Ah
	call	EMIT_FAR_DIRECT
	jmp	FLUSH_EMITTED
@@3:	mov	al, 0Eh
	call	EMIT_BYTE
@@4:	mov	cl, 0E8h
	call	EMIT_RELATIVE_JUMP
	jmp	FLUSH_EMITTED
; ENC_IN_OUT: the encoder of IN, OUT.
ENC_IN_OUT:	call	START_TWO_OPERANDS
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	NEED_REGISTER_SIZE
	call	NEED_REGISTER
	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	je	@@4
	mov	ax, word ptr es:[OPND_BASE]
	call	REGISTER_NUMBER
	and	al, al
	jne	@@2
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@1
	call	NEED_REGISTER
	mov	ax, word ptr es:[OPND_BASE]
	cmp	ax, word ptr ds:[REG_DX]	; "DX"
	jne	@@3
	or	cl, 8
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	EMIT_OPERAND_SIZE
	call	EMIT_SIZED_OPCODE
	jmp	FLUSH_EMITTED
@@1:	call	BYTE_VALUE
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	EMIT_OPERAND_SIZE
	call	EMIT_SIZED_OPCODE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
@@2:	mov	ax, E_REGISTER_MUST_BE_AL_OR_AX
	jmp	short @@4
@@3:	mov	ax, E_REGISTER_MUST_BE_DX
@@4:	call	ERROR_REPORT_AX
	jmp	FLUSH_EMITTED
; ENC_NO_OPERANDS_W_BODY: the body of the 16-bit no-operand encoders.
ENC_NO_OPERANDS_W_BODY:	call	CLEAR_EMITTED
	call	EMIT_OPSIZE_16
	mov	al, cl
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
; EMIT_OPCODE_CL: emit the one-byte opcode CL on a line of its own (many encoders end here).
EMIT_OPCODE_CL:	call	CLEAR_EMITTED
	mov	al, cl
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
; ENC_PREFIX_BODY: the body of ENC_PREFIX.
ENC_PREFIX_BODY:	call	CLEAR_EMITTED
	mov	al, cl
	call	EMIT_PREFIX_BYTE
	jmp	FLUSH_EMITTED
; ENC_SEGMENT_PREFIX_BODY: the body of ENC_SEGMENT_PREFIX.
ENC_SEGMENT_PREFIX_BODY:	call	CLEAR_EMITTED
	mov	al, cl
	call	EMIT_OVERRIDE_BYTE
	jmp	FLUSH_EMITTED
; EMIT_OPCODES_CL_CH: emit the two opcode bytes CL, CH on a line of their own.
EMIT_OPCODES_CL_CH:	call	CLEAR_EMITTED
	mov	al, cl
	call	EMIT_BYTE
	mov	al, ch
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
; ENC_MOVS: the encoder of MOVS and CMPS (opcode CL, A4h or A6h), with AX = the ES:DI operand and
; ES = the DS:SI one (INS_CMPS swaps its operands to get this): the sizes matched, no immediates,
; the ES:DI operand checked against an override (CHECK_SEGMENT_OVERRIDE with ES the default), then
; the DS:SI operand's override and the sized opcode (STRING_OPERAND).
ENC_MOVS:	call	START_TWO_OPERANDS
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	MATCH_SIZES
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	ERROR_IMMEDIATE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	ERROR_IMMEDIATE
	call	EMIT_OPERAND_SIZE
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	DEFAULT_SEG_ES
	call	CHECK_SEGMENT_OVERRIDE
	call	DEFAULT_SEG_DS
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	STRING_OPERAND
	jmp	FLUSH_EMITTED
; ENC_STRING_LOAD_BODY: the body of ENC_STRING_LOAD.
ENC_STRING_LOAD_BODY:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	NEED_REGISTER_SIZE
	call	ERROR_IMMEDIATE
	call	EMIT_OPERAND_SIZE
	call	STRING_OPERAND
	jmp	FLUSH_EMITTED
; ENC_XLAT_OPERAND: XLAT with a byte memory operand (D7h, its segment override kept).
ENC_XLAT_OPERAND:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	SIZE_BYTE
	call	ERROR_IMMEDIATE
	mov	cl, 0D7h
	call	STRING_OPERAND
	jmp	FLUSH_EMITTED
; ENC_LOAD_FAR_BODY: the body of ENC_LOAD_FAR.
ENC_LOAD_FAR_BODY:	call	START_TWO_OPERANDS
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	MATCH_FAR_PTR_RIGHT
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	ERROR_IMMEDIATE
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
; ENC_LEA: the encoder of LEA.
ENC_LEA:	call	START_TWO_OPERANDS
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	NEED_WORD_SIZE
	call	NEED_REGISTER
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	ERROR_IMMEDIATE
	call	OPERAND_SEGMENT
	test	word ptr ds:[MODE_FLAGS], MODEF_SMART
	je	@@3
	call	IS_32BIT_ADDRESSING
	mov	es, word ptr ds:[LEFT_OPERAND]
	jb	@@1
	cmp	byte ptr es:[OPND_SIZE], TC_WORD
	jmp	short @@2
@@1:	cmp	byte ptr es:[OPND_SIZE], TC_DWORD
@@2:	mov	es, word ptr ds:[RIGHT_OPERAND]
	jne	@@3
	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	je	@@4
@@3:	call	EMIT_ADSIZE
	mov	ch, 8Dh
	call	EMIT_OPCODE_MODRM
	jmp	FLUSH_EMITTED
@@4:	mov	al, cl
	mov	cl, 3
	shr	al, cl
	or	al, 0B8h
	call	EMIT_BYTE
	call	EMIT_ADDRESS_OFFSET
	jmp	FLUSH_EMITTED
; RET_OPERAND: a RET, RETN or RETF with a pop count (opcode CL, C2h or CAh): the count must be a
; word constant; a count of 0 gives the one-byte form CL or 1 (C3h, CBh), any other CL and the
; count word.
RET_OPERAND:	call	START_ONE_OPERAND
	call	ERROR_NOT_SCALAR
	call	WORD_VALUE
	xor	ax, ax
	call	VALUE_EQUALS_AX
	jae	@@1
	mov	al, cl
	call	EMIT_BYTE
	call	EMIT_IMM16
	jmp	FLUSH_EMITTED
@@1:	mov	al, cl
	or	al, 1
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
; ENC_ASCII_ADJUST_BODY: the encoding ENC_ASCII_ADJUST chooses (its operands checked, the bytes
; emitted).
ENC_ASCII_ADJUST_BODY:	call	START_ONE_OPERAND
	call	ERROR_NOT_SCALAR
	call	BYTE_VALUE
	mov	al, cl
	call	EMIT_BYTE
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
; ENC_ONE_OPERAND_BODY: the body of ENC_ONE_OPERAND.
ENC_ONE_OPERAND_BODY:	call	START_ONE_OPERAND
	test	cl, 20h
	jne	@@1
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
@@1:	call	WARN_NEEDS_BRACKETS
	call	NEED_REGISTER_SIZE
	call	NEED_REG_OR_MEMORY
	call	EMIT_OPERAND_SIZE
	mov	ch, 0F6h
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED
; ENC_SHIFT_ROTATE_BODY: the encoding ENC_SHIFT_ROTATE chooses (reg field CL; DEST_WRITTEN_FLAG
; set): the left operand a byte, word or doubleword register or memory; a count of CL gives D2h; a
; constant 1 gives D0h; another constant C0h and the byte, under .186 and later (MODEF_P186);
; before .186 a forward-referenced count is taken as 1, another constant gives "Rotate count out
; of range" (66h); a register other than CL gives "Rotate count must be constant or CL" (67h).
ENC_SHIFT_ROTATE_BODY:	call	START_TWO_OPERANDS
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	NEED_REGISTER_SIZE
	call	NEED_REG_OR_MEMORY
	call	EMIT_OPERAND_SIZE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@1
	call	NEED_REGISTER
	mov	ax, word ptr es:[OPND_BASE]
	cmp	ax, word ptr ds:[REG_CL]	; "CL"
	jne	@@4
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	ch, 0D2h
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED
@@1:	call	BYTE_VALUE
	mov	ax, 1
	call	VALUE_EQUALS_AX
	jae	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	@@3
	mov	ch, 0C0h
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	EMIT_OPCODE_CH_SIZED
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
@@2:	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	ch, 0D0h
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED
@@3:	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@2
	mov	ax, E_SHIFT_COUNT_OUT_OF_RANGE
	jmp	short @@5
@@4:	mov	ax, E_SHIFT_COUNT_NOT_CL
@@5:	call	ERROR_REPORT_AX
	jmp	FLUSH_EMITTED
; ENC_INT: the encoder of INT.
ENC_INT:	call	START_ONE_OPERAND
	call	ERROR_NOT_SCALAR
	call	BYTE_VALUE
	mov	ax, 3
	call	VALUE_EQUALS_AX
	jb	@@1
	mov	al, 0CCh
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@1:	mov	al, 0CDh
	call	EMIT_BYTE
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
; ENC_ESC: the encoder of ESC.
ENC_ESC:	call	START_TWO_OPERANDS
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	ESC_OPCODE_VALUE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	NEED_REG_OR_MEMORY
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[OPND_VALUE]
	mov	ch, al
	shr	ch, 1
	shr	ch, 1
	shr	ch, 1
	or	ch, 0D8h
	and	al, 7
	shl	al, 1
	shl	al, 1
	shl	al, 1
	mov	cl, al
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
; ENC_INC_DEC_BODY: the body of ENC_INC_DEC.
ENC_INC_DEC_BODY:	call	START_ONE_OPERAND
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	call	WARN_NEEDS_BRACKETS
	call	NEED_REGISTER_SIZE
	call	NEED_REG_OR_MEMORY
	call	EMIT_OPERAND_SIZE
	cmp	byte ptr es:[OPND_SIZE], TC_BYTE
	je	@@1
	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@1
	call	REGISTER_FIELD
	or	al, 40h
	or	al, cl
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@1:	mov	ch, 0FEh
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED
; ENC_XCHG: the encoder of XCHG.
ENC_XCHG:	call	START_TWO_OPERANDS
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	MATCH_SIZES
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@1
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@2
	cmp	byte ptr es:[OPND_SIZE], TC_BYTE
	je	@@2
	mov	ax, word ptr es:[OPND_BASE]
	call	REGISTER_NUMBER
	and	al, al
	jne	@@2
@@1:	mov	ax, word ptr ds:[LEFT_OPERAND]
	xchg	word ptr ds:[RIGHT_OPERAND], ax
	mov	word ptr ds:[LEFT_OPERAND], ax
@@2:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	call	EMIT_OPERAND_SIZE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	NEED_REG_OR_MEMORY
	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@3
	mov	es, word ptr ds:[LEFT_OPERAND]
	cmp	byte ptr es:[OPND_SIZE], TC_BYTE
	je	@@3
	mov	ax, word ptr es:[OPND_BASE]
	call	REGISTER_NUMBER
	and	al, al
	jne	@@3
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	REGISTER_FIELD
	or	al, 90h
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@3:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	REGISTER_FIELD_SHIFTED
	mov	ch, 86h
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED
; ENC_TEST: the encoder of TEST.
ENC_TEST:	call	START_TWO_OPERANDS
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	SOURCE_IS_IMMEDIATE
	jb	@@1
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	MATCH_SIZES_OR_IMMEDIATE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	VALUE_BY_SIZE
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_REG_OR_MEMORY
	call	EMIT_OPERAND_SIZE
	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@3
	mov	ax, word ptr es:[OPND_BASE]
	call	REGISTER_NUMBER
	and	al, al
	jne	@@3
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	cl, 0A8h
	call	EMIT_SIZED_IMMEDIATE
	jmp	FLUSH_EMITTED
@@1:	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	MATCH_SIZES
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	je	@@2
	mov	ax, word ptr ds:[LEFT_OPERAND]
	xchg	word ptr ds:[RIGHT_OPERAND], ax
	mov	word ptr ds:[LEFT_OPERAND], ax
@@2:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	NEED_REG_OR_MEMORY
	mov	ch, 84h
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED
@@3:	xor	cl, cl
	mov	ch, 0F6h
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	EMIT_OPCODE_CH_SIZED
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMMEDIATE
	jmp	FLUSH_EMITTED
; ENC_MOV: the encoder of MOV.
ENC_MOV:	call	START_TWO_OPERANDS
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	SOURCE_IS_IMMEDIATE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	jae	@@1
	jmp	short @@4
@@1:	call	ERROR_NOT_SCALAR
	call	MATCH_SIZES_OR_IMMEDIATE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	VALUE_BY_SIZE
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_REG_OR_MEMORY
	call	EMIT_OPERAND_SIZE
	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@3
	call	REGISTER_FIELD
	or	al, 0B0h
	mov	cl, al
	mov	es, word ptr ds:[RIGHT_OPERAND]
	cmp	byte ptr es:[OPND_SIZE], TC_BYTE
	je	@@2
	or	cl, 8
@@2:	mov	al, cl
	call	EMIT_BYTE
	call	EMIT_IMMEDIATE
	jmp	FLUSH_EMITTED
@@3:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	xor	cl, cl
	mov	ch, 0C6h
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	EMIT_OPCODE_CH_SIZED
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMMEDIATE
	jmp	FLUSH_EMITTED
@@4:	call	WARN_NEEDS_BRACKETS
	mov	es, word ptr ds:[LEFT_OPERAND]
	xor	cl, cl
	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@5
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@6
	mov	ax, word ptr es:[OPND_BASE]
	call	REGISTER_NUMBER
	cmp	al, 8
	jb	@@6
@@5:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	mov	cl, 2
	mov	ax, word ptr ds:[LEFT_OPERAND]
	xchg	word ptr ds:[RIGHT_OPERAND], ax
	mov	word ptr ds:[LEFT_OPERAND], ax
@@6:	xor	cl, 2
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	NEED_REG_OR_MEMORY
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	mov	ax, word ptr es:[OPND_BASE]
	call	REGISTER_NUMBER
	and	al, al
	je	@@8
	sub	al, 8
	jae	@@10
@@7:	call	MATCH_SIZES
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	ch, cl
	or	ch, 88h
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED
@@8:	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_MEMORY
	jne	@@7
	call	MATCH_SIZES
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_OPERAND_SIZE
	call	EMIT_SEGMENT_PREFIX
	xor	cl, 2
	or	cl, 0A0h
	cmp	byte ptr es:[OPND_SIZE], TC_BYTE
	je	@@9
	or	cl, 1
@@9:	mov	al, cl
	call	EMIT_BYTE
	call	EMIT_ADDRESS_OFFSET
	jmp	FLUSH_EMITTED
@@10:	cmp	byte ptr es:[OPND_SIZE], TC_DWORD
	je	@@16
	cmp	al, 1
	je	@@15
@@11:	mov	ch, cl
	mov	cl, 3
	shl	al, cl
	or	ch, 8Ch
	mov	cl, al
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	SIZE_WORD
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@13
	cmp	byte ptr ds:[DEST_WRITTEN_FLAG], 0
	jne	@@12
	call	NEED_WORD_386
	jmp	short @@14
@@12:	call	NEED_WORD_SIZE
	call	EMIT_OPERAND_SIZE
	jmp	short @@14
@@13:	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	je	@@14
	call	SIZE_WORD
@@14:	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
@@15:	cmp	byte ptr ds:[DEST_WRITTEN_FLAG], 0
	jne	@@11
	mov	cx, E_INVALID_OPERANDS
	call	ERROR_REPORT
	jmp	FLUSH_EMITTED
@@16:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@17
	test	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
	je	@@17
	push	ax
	call	MATCH_SIZES
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	NEED_REGISTER
	pop	bx
	xor	bh, bh
	shl	bx, 1
	mov	ch, cl
	xor	cl, cl
	or	cx, word ptr [bx+MOV_SPECIAL_OPCODES]
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED
@@17:	mov	ax, E_WRONG_PROCESSOR
	call	ERROR_REPORT_AX
	jmp	FLUSH_EMITTED
; ENC_ARITHMETIC_BODY: the encoding ENC_ARITHMETIC chooses (its operands checked, the bytes
; emitted).
ENC_ARITHMETIC_BODY:	call	START_TWO_OPERANDS
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	SOURCE_IS_IMMEDIATE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	jae	@@2
	call	WARN_NEEDS_BRACKETS
	call	MATCH_SIZES
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	je	@@1
	mov	al, cl
	xor	al, 38h
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], al
	or	cl, 2
	mov	ax, word ptr ds:[LEFT_OPERAND]
	xchg	word ptr ds:[RIGHT_OPERAND], ax
	mov	word ptr ds:[LEFT_OPERAND], ax
@@1:	xor	cl, 2
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	NEED_REG_OR_MEMORY
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_OPERAND_SIZE
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED
@@2:	call	ERROR_NOT_SCALAR
	call	MATCH_SIZES_OR_IMMEDIATE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	VALUE_BY_SIZE
	call	EMIT_OPERAND_SIZE
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_REG_OR_MEMORY
	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@4
	mov	ax, word ptr es:[OPND_BASE]
	call	REGISTER_NUMBER
	and	al, al
	jne	@@4
	mov	ax, word ptr es:[OPND_BASE]
	cmp	ax, word ptr ds:[REG_EAX]	; "EAX"
	jne	@@3
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	IS_SIGNED_BYTE
	jae	@@4
@@3:	mov	es, word ptr ds:[RIGHT_OPERAND]
	or	cl, 4
	call	EMIT_SIZED_IMMEDIATE
	jmp	FLUSH_EMITTED
@@4:	mov	al, cl
	xor	al, 38h
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], al
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	ch, 80h
	cmp	byte ptr es:[OPND_SIZE], TC_BYTE
	je	@@7
	or	ch, 1
	test	word ptr ds:[MODE_FLAGS], MODEF_SMART
	jne	@@5
	cmp	cl, 20h
	je	@@6
	cmp	cl, 8
	je	@@6
	cmp	cl, 30h
	je	@@6
@@5:	call	IS_SIGNED_BYTE
	jb	@@6
	or	ch, 2
	jmp	short @@7
@@6:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	EMIT_OPCODE_CH
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMMEDIATE
	jmp	FLUSH_EMITTED
@@7:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	EMIT_OPCODE_CH
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
; ENC_PUSH: the encoder of PUSH.
ENC_PUSH:	call	START_ONE_OPERAND
	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@1
	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER+OPNDF_MEMORY
	je	@@5
@@1:	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@4
	call	WARN_NEEDS_BRACKETS
	call	NEED_WORD_SIZE
	call	NEED_REGISTER
	mov	ax, word ptr es:[OPND_BASE]
	call	REGISTER_NUMBER
	sub	al, 8
	jae	@@2
	mov	cl, al
	call	EMIT_OPERAND_SIZE
	mov	al, cl
	add	al, 8
	or	al, 50h
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@2:	mov	cl, al
	call	SIZE_WORD
	mov	al, cl
	shl	al, 1
	shl	al, 1
	shl	al, 1
	cmp	al, 20h
	jae	@@3
	or	al, 6
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@3:	mov	cl, al
	mov	al, 0Fh
	call	EMIT_BYTE
	mov	al, cl
	or	al, 80h
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@4:	jmp	@@9
@@5:	mov	es, word ptr ds:[LEFT_OPERAND]
	test	byte ptr es:[OPND_STATE], OPSTF_BRACKETS
	je	@@6
	test	word ptr ds:[WARNING_FLAGS], WARNF_PQK
	je	@@6
	mov	ax, E_BRACKETS_IGNORED+ERRF_WARNING
	call	ERROR_REPORT_AX
@@6:	call	ERROR_NOT_SCALAR
	call	PUSH_OPERAND_SIZE
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	@@8
	call	EMIT_OPERAND_SIZE
	mov	cl, 68h
	call	VALUE_BY_SIZE
	call	IS_SIGNED_BYTE
	jb	@@7
	or	cl, 2
	mov	al, cl
	call	EMIT_BYTE
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
@@7:	mov	al, cl
	call	EMIT_BYTE
	call	EMIT_IMMEDIATE
	jmp	FLUSH_EMITTED
@@8:	test	word ptr ds:[MODE_FLAGS], MODEF_SMART
	je	@@12
	call	WORD_VALUE
	mov	al, 50h
	call	EMIT_BYTE
	mov	al, 55h
	call	EMIT_BYTE
	mov	al, 8Bh
	call	EMIT_BYTE
	mov	al, 0ECh
	call	EMIT_BYTE
	mov	al, 0C7h
	call	EMIT_BYTE
	mov	al, 46h
	call	EMIT_BYTE
	mov	al, 2
	call	EMIT_BYTE
	call	EMIT_IMM16
	mov	al, 5Dh
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@9:	call	WARN_NEEDS_BRACKETS
	call	NEED_POINTER_SIZE
	mov	al, byte ptr es:[OPND_SIZE]
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@10
	cmp	al, TC_DWORD
	jne	@@11
	mov	ax, 2
	mov	byte ptr es:[OPND_SIZE], TC_WORD
	jmp	short @@13
@@10:	cmp	al, 5
	jne	@@11
	mov	ax, 4
	mov	byte ptr es:[OPND_SIZE], TC_DWORD
	jmp	short @@13
@@11:	call	EMIT_OPERAND_SIZE
	mov	cx, 0FF30h
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
@@12:	mov	cx, E_NEEDS_SMART
	call	ERROR_REPORT
	jmp	FLUSH_EMITTED
@@13:	test	word ptr ds:[MODE_FLAGS], MODEF_SMART
	je	@@12
	push	si
	push	ax
	push	es
	call	NEW_OPERAND
	pop	ds
	pop	ax
	push	ds
	mov	si, 0
	mov	di, 0
	mov	cx, 28h
	rep movsb
	push	ss
	pop	ds
	mov	byte ptr es:[OPND_SIZE], TC_WORD
	add	word ptr es:[OPND_VALUE], ax
	adc	word ptr es:[OPND_VALUE_HIGH], 0
	adc	byte ptr es:[OPND_VALUE_TOP], 0
	call	EMIT_OPERAND_SIZE
	mov	cx, 0FF30h
	call	EMIT_OPCODE_CH
	call	FLUSH_EMITTED
	call	CLEAR_EMITTED
	pop	es
	call	EMIT_OPERAND_SIZE
	mov	cx, 0FF30h
	call	EMIT_OPCODE_CH
	pop	si
	jmp	FLUSH_EMITTED
; ENC_POP: the encoder of POP.
ENC_POP:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	NEED_POINTER_SIZE
	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@5
	call	NEED_REGISTER
	mov	ax, word ptr es:[OPND_BASE]
	call	REGISTER_NUMBER
	sub	al, 8
	jae	@@1
	add	al, 8
	mov	cl, al
	call	EMIT_OPERAND_SIZE
	mov	al, cl
	or	al, 58h
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@1:	mov	cl, al
	call	SIZE_WORD
	mov	al, cl
	cmp	al, 1
	je	@@2
	shl	al, 1
	shl	al, 1
	shl	al, 1
	cmp	al, 20h
	jae	@@3
	or	al, 7
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@2:	mov	cx, E_INVALID_OPERANDS
	call	ERROR_REPORT
	jmp	FLUSH_EMITTED
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	mov	cl, al
	mov	al, 0Fh
	call	EMIT_BYTE
	mov	al, cl
	or	al, 81h
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@4:	mov	cx, E_WRONG_PROCESSOR
	call	ERROR_REPORT
	jmp	FLUSH_EMITTED
@@5:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	call	NEED_REG_OR_MEMORY
	mov	al, byte ptr es:[OPND_SIZE]
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@6
	cmp	al, TC_DWORD
	jne	@@7
	mov	byte ptr es:[OPND_SIZE], TC_WORD
	mov	ax, 2
	jmp	short @@9
@@6:	cmp	al, 5
	jne	@@7
	mov	byte ptr es:[OPND_SIZE], TC_DWORD
	mov	ax, 4
	jmp	short @@9
@@7:	call	EMIT_OPERAND_SIZE
	mov	cx, 8F00h
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
@@8:	mov	cx, E_NEEDS_SMART
	call	ERROR_REPORT
	jmp	FLUSH_EMITTED
@@9:	test	word ptr ds:[MODE_FLAGS], MODEF_SMART
	je	@@8
	push	si
	push	ax
	push	es
	call	NEW_OPERAND
	pop	ds
	pop	ax
	push	ds
	mov	si, 0
	mov	di, 0
	mov	cx, 28h
	rep movsb
	mov	byte ptr es:[OPND_SIZE], TC_WORD
	add	word ptr es:[OPND_VALUE], ax
	adc	word ptr es:[OPND_VALUE_HIGH], 0
	adc	byte ptr es:[OPND_VALUE_TOP], 0
	mov	ax, es
	pop	es
	push	ax
	push	ss
	pop	ds
	call	EMIT_OPERAND_SIZE
	mov	cx, 8F00h
	call	EMIT_OPCODE_CH
	call	FLUSH_EMITTED
	call	CLEAR_EMITTED
	pop	es
	call	EMIT_OPERAND_SIZE
	mov	cx, 8F00h
	call	EMIT_OPCODE_CH
	pop	si
	jmp	FLUSH_EMITTED
; ENC_ENTER: the encoder of ENTER.
ENC_ENTER:	call	START_TWO_OPERANDS
; ENTER_OPERANDS: ENTER's two constants.
ENTER_OPERANDS:	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	BYTE_VALUE
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	WORD_VALUE
	mov	al, 0C8h
	call	EMIT_BYTE
	call	EMIT_IMM16
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
; ENC_ENTERW: the encoder of ENTERW.
ENC_ENTERW:	call	START_TWO_OPERANDS
	call	EMIT_OPSIZE_16
	jmp	ENTER_OPERANDS
; ENC_ENTERD: the encoder of ENTERD.
ENC_ENTERD:	call	START_TWO_OPERANDS
	call	EMIT_OPSIZE_32
	jmp	ENTER_OPERANDS
; INS_IMUL_3_OPERANDS, INS_IMUL_2_OPERANDS: IMUL with three operands (reg, r/m, immediate), or two.
INS_IMUL_3_OPERANDS:	call	START_THREE_OPERANDS
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	NEED_REGISTER
	mov	es, word ptr ds:[MIDDLE_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	NEED_REG_OR_MEMORY
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	IMUL_SIZES
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	VALUE_BY_SIZE
	call	EMIT_OPERAND_SIZE
	mov	ch, 69h
	call	IS_SIGNED_BYTE
	jb	@@1
	or	ch, 2
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	REGISTER_FIELD_SHIFTED
	mov	es, word ptr ds:[MIDDLE_OPERAND]
	call	EMIT_OPCODE_CH
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
@@1:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	REGISTER_FIELD_SHIFTED
	mov	es, word ptr ds:[MIDDLE_OPERAND]
	call	EMIT_OPCODE_CH
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMMEDIATE
	jmp	FLUSH_EMITTED
INS_IMUL_2_OPERANDS:	call	START_TWO_OPERANDS
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	SOURCE_IS_IMMEDIATE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	jb	@@2
	call	ERROR_NOT_SCALAR
	call	MATCH_WORD_SIZES
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	VALUE_BY_SIZE
	call	EMIT_OPERAND_SIZE
	mov	ch, 69h
	call	IS_SIGNED_BYTE
	jb	@@1
	or	ch, 2
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPCODE_CH
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
@@1:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPCODE_CH
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMMEDIATE
	jmp	FLUSH_EMITTED
@@2:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@3
	call	WARN_NEEDS_BRACKETS
	call	SAME_WORD_SIZES
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	EMIT_OPERAND_SIZE
	call	REGISTER_FIELD_SHIFTED
	mov	ch, 0AFh
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED
@@3:	mov	cx, E_WRONG_PROCESSOR
	call	ERROR_REPORT
	jmp	FLUSH_EMITTED
; ENC_INS: the encoder of INS and OUTS (opcode CL, 6Ch or 6Eh), with AX = the string operand and
; ES = the port, which must be DX (else "Register must be DX", 65h) (INS_OUTS swaps its operands
; to get this): the string operand sized (a byte, word, or doubleword under .386), then its
; override and the sized opcode (STRING_OPERAND).
ENC_INS:	call	START_TWO_OPERANDS
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	NEED_REGISTER_SIZE
	call	ERROR_IMMEDIATE
	call	EMIT_OPERAND_SIZE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	NEED_REGISTER
	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	je	@@1
	mov	ax, word ptr es:[OPND_BASE]
	cmp	ax, word ptr ds:[REG_DX]	; "DX"
	jne	@@1
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	STRING_OPERAND
	jmp	FLUSH_EMITTED
@@1:	mov	ax, E_REGISTER_MUST_BE_DX
	call	ERROR_REPORT_AX
	jmp	FLUSH_EMITTED
; ENC_DESCRIPTOR_TABLE_BODY: the encoding ENC_DESCRIPTOR_TABLE chooses (its operands checked, the
; bytes emitted).
ENC_DESCRIPTOR_TABLE_BODY:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	NEED_QWORD_OR_PWORD
	call	ERROR_IMMEDIATE
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@1
	mov	al, byte ptr es:[OPND_STATE]
	test	al, OPSTF_ADDR32
	jne	@@2
	test	al, OPSTF_ADDR16
	jne	@@1
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@1
	call	SEGMENT_USE32_FLAG
	jne	@@2
@@1:	call	EMIT_OPSIZE_16
	jmp	short @@3
@@2:	call	EMIT_OPSIZE_32
@@3:	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED
; ENC_SYSTEM_SEGMENT_EMIT: the encoding ENC_SYSTEM_SEGMENT_BODY chooses (its operands checked, the
; bytes emitted).
ENC_SYSTEM_SEGMENT_EMIT:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	SIZE_WORD
	call	NEED_REG_OR_MEMORY
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED
; ENC_BOUND: the encoder of BOUND.
ENC_BOUND:	call	START_TWO_OPERANDS
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	call	MATCH_WIDER_RIGHT
	jmp	short @@2
@@1:	call	SAME_WORD_SIZES
@@2:	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	NEED_REG_OR_MEMORY
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
; INS_ARPL_BODY: the encoding INS_ARPL chooses (its operands checked, the bytes emitted).
INS_ARPL_BODY:	call	START_TWO_OPERANDS
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	SIZE_WORD
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	SIZE_WORD
	call	NEED_REG_OR_MEMORY
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
; ENC_LOAD_ACCESS_BODY: the encoding ENC_LOAD_ACCESS chooses (its operands checked, the bytes
; emitted).
ENC_LOAD_ACCESS_BODY:	call	START_TWO_OPERANDS
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	SAME_WORD_SIZES
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	NEED_REG_OR_MEMORY
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED
; ENC_BIT_TEST_BODY: the encoding ENC_BIT_TEST chooses (its operands checked, the bytes emitted).
ENC_BIT_TEST_BODY:	call	START_TWO_OPERANDS
	test	cl, 18h
	je	@@1
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
@@1:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	NEED_REG_OR_MEMORY
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	jne	@@2
	call	BYTE_VALUE
	mov	ch, 0BAh
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_WORD_SIZE
	call	EMIT_OPERAND_SIZE
	call	EMIT_0F_OPCODE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
@@2:	call	SAME_WORD_SIZES
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	NEED_REGISTER
	mov	ch, cl
	or	ch, 83h
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED
; ENC_BIT_SCAN_BODY: the encoding ENC_BIT_SCAN chooses (its operands checked, the bytes emitted).
ENC_BIT_SCAN_BODY:	call	START_TWO_OPERANDS
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	NEED_REG_OR_MEMORY
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	NEED_REGISTER
	call	SAME_WORD_SIZES
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED
; ENC_MOVE_EXTEND_BODY: the encoding ENC_MOVE_EXTEND chooses (its operands checked, the bytes
; emitted).
ENC_MOVE_EXTEND_BODY:	call	START_TWO_OPERANDS
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	NEED_REG_OR_MEMORY
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	NEED_REGISTER
	call	MOVE_EXTEND_SIZES
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	EMIT_0F_OPCODE_SIZED
	jmp	FLUSH_EMITTED
; ENC_SETCC_BODY: the encoding ENC_SETCC chooses (its operands checked, the bytes emitted).
ENC_SETCC_BODY:	call	START_ONE_OPERAND
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	call	WARN_NEEDS_BRACKETS
	call	SIZE_BYTE
	call	NEED_REG_OR_MEMORY
	mov	ch, cl
	xor	cl, cl
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED
; ENC_DOUBLE_SHIFT_EMIT: the encoding ENC_DOUBLE_SHIFT chooses (its operands checked, the bytes
; emitted).
ENC_DOUBLE_SHIFT_EMIT:	push	es
	mov	es, ax
	pop	ax
	call	START_THREE_OPERANDS
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	NEED_REG_OR_MEMORY
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	NEED_REGISTER
	call	SAME_WORD_SIZES
	mov	ch, cl
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	mov	es, word ptr ds:[MIDDLE_OPERAND]
	call	ERROR_NOT_SCALAR
	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@1
	call	NEED_REGISTER
	mov	ax, word ptr es:[OPND_BASE]
	cmp	ax, word ptr ds:[REG_CL]	; "CL"
	jne	@@2
	or	ch, 1
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED
@@1:	call	BYTE_VALUE
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	EMIT_0F_OPCODE
	mov	es, word ptr ds:[MIDDLE_OPERAND]
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
@@2:	mov	ax, E_SHIFT_COUNT_NOT_CL
	call	ERROR_REPORT_AX
	jmp	FLUSH_EMITTED
; ENC_386_NO_OPERANDS_BODY: the operand-size prefix and the opcode CL.
ENC_386_NO_OPERANDS_BODY:	call	CLEAR_EMITTED
	call	EMIT_OPSIZE_32
	mov	al, cl
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
; ENC_LOAD_FAR_386_BODY: the encoding ENC_LOAD_FAR_386 chooses (its operands checked, the bytes
; emitted).
ENC_LOAD_FAR_386_BODY:	call	START_TWO_OPERANDS
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	MATCH_FAR_PTR_RIGHT
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	ERROR_IMMEDIATE
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED
; ENC_BSWAP: the encoder of BSWAP.
ENC_BSWAP:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	NEED_WORD_SIZE
	call	NEED_REGISTER
	call	EMIT_OPERAND_SIZE
	call	REGISTER_FIELD
	mov	cl, al
	or	cl, 0C8h
	mov	al, 0Fh
	call	EMIT_BYTE
	mov	al, cl
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
; ENC_EXCHANGE_ADD_BODY: the encoding ENC_EXCHANGE_ADD chooses (its operands checked, the bytes
; emitted).
ENC_EXCHANGE_ADD_BODY:	call	START_TWO_OPERANDS
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	MATCH_SIZES
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	NEED_REG_OR_MEMORY
	call	EMIT_OPERAND_SIZE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	NEED_REGISTER
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	mov	ch, cl
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	REGISTER_FIELD_SHIFTED
	mov	es, word ptr ds:[LEFT_OPERAND]
	call	EMIT_0F_OPCODE_SIZED
	jmp	FLUSH_EMITTED
; ENC_INVLPG: the encoder of INVLPG.
ENC_INVLPG:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	ERROR_IMMEDIATE
	mov	ch, 1
	mov	cl, 38h
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED
; REGISTER_NUMBER: AX = the register symbol AX's number in its group: 0-7 for AL..BH, EAX..EDI and
; AX..DI; the segment registers ES, CS, SS, DS, FS, GS give 8-13, and CR0, CR2, CR3 8-10, DR0-DR3,
; DR6, DR7 11-16, TR3-TR7 17-21.
REGISTER_NUMBER:	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	shr	ax, 1
	cmp	ax, 8
	jb	@@1
	sub	ax, 8
	cmp	ax, 16h
	jb	@@1
	sub	ax, 16h
@@1:	ret
; OPERAND_BASE_SEGMENT: AX = the segment register the memory operand ES's registers imply: SS when
; its base register (OPNDF_REGISTER) or index register (OPNDF_INDEX) is SP or BP (ESP, EBP),
; else DEFAULT_SEGMENT_REG (DS, or ES for a string destination).
OPERAND_BASE_SEGMENT:	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	je	@@1
	mov	ax, word ptr es:[OPND_BASE]
	call	REGISTER_NUMBER
	and	al, 6
	cmp	al, 4
	je	@@2
	test	byte ptr es:[OPND_FLAGS], OPNDF_INDEX
	je	@@1
	mov	ax, word ptr es:[OPND_INDEX]
	call	REGISTER_NUMBER
	and	al, 6
	cmp	al, 4
	je	@@2
@@1:	mov	ax, word ptr ds:[DEFAULT_SEGMENT_REG]
	ret
@@2:	mov	ax, word ptr ds:[REG_SS]	; "SS"
	ret
; REGISTER_FIELD, REGISTER_FIELD_SHIFTED: AL = the number (REGISTER_NUMBER) of the register
; operand ES (OPNDF_REGISTER, OPND_BASE); a segment or special register (number 8 or more) gives
; "Illegal use of segment register" (3Eh) and 0; for an operand without a register AL is left as
; it was. REGISTER_FIELD_SHIFTED puts the number shifted into a ModR/M byte's reg field (shl 3) in
; CL and AL.
REGISTER_FIELD:	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	je	@@1
	mov	ax, word ptr es:[OPND_BASE]
	call	REGISTER_NUMBER
	cmp	al, 8
	jae	@@2
@@1:	ret
@@2:	mov	ax, E_ILLEGAL_USE_OF_SEGREG
	call	ERROR_REPORT_AX
	xor	al, al
	ret
REGISTER_FIELD_SHIFTED:	call	REGISTER_FIELD
	shl	al, 1
	shl	al, 1
	shl	al, 1
	mov	cl, al
	ret
; EMIT_SIZED_IMMEDIATE: the opcode CL (with the word bit) and the immediate.
EMIT_SIZED_IMMEDIATE:	cmp	byte ptr es:[OPND_SIZE], TC_BYTE
	je	@@1
	or	cl, 1
@@1:	mov	al, cl
	call	EMIT_BYTE
	jmp	EMIT_IMMEDIATE
; INDIRECT_JUMP_FORM: emit an indirect JMP or CALL through the register or memory operand ES: FFh
; with reg field CL (20h JMP, 10h CALL; CL or 8 for the far form), the form chosen by the size: a
; word is near; without .386 any other size is far; under .386 six bytes are far with a 32-bit
; offset, and other sizes near 32-bit when OPSTF_ADDR32 is set or (bit 0 clear) the current
; segment is USE32, else far 16-bit; with the operand-size prefix each form needs.
INDIRECT_JUMP_FORM:	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_WORD
	je	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@1
	cmp	al, TC_PWORD
	je	@@3
	mov	al, byte ptr es:[OPND_STATE]
	test	al, OPSTF_ADDR32
	jne	@@4
	test	al, OPSTF_ADDR16
	jne	@@1
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@1
	call	SEGMENT_USE32_FLAG
	jne	@@4
@@1:	or	cl, 8
@@2:	call	EMIT_OPSIZE_16
	mov	ch, 0FFh
	jmp	EMIT_OPCODE_CH
@@3:	or	cl, 8
@@4:	call	EMIT_OPSIZE_32
	mov	ch, 0FFh
	jmp	EMIT_OPCODE_CH
; EMIT_RELATIVE_JUMP: emit a near jump or call: CHECK_NEAR_TARGET, then the opcode CL (E8h, E9h,
; or a Jcc's second byte) and the displacement from the end of the instruction to the target ES:
; 32-bit when IS_32BIT_OPERAND, else 16-bit, each with the operand-size prefix it needs
; (EMIT_OPSIZE_32, EMIT_OPSIZE_16); JUMP_DISP_32 and JUMP_DISP_16 make the field, and JUMP_DISP_16
; checks the range.
EMIT_RELATIVE_JUMP:	call	CHECK_NEAR_TARGET
	call	MINUS_LOCATION
	call	OPERAND_ADDRESS_SIZE
	inc	al
	xor	ah, ah
	sub	word ptr es:[OPND_VALUE], ax
	sbb	word ptr es:[OPND_VALUE_HIGH], 0
	sbb	byte ptr es:[OPND_VALUE_TOP], 0
	call	IS_32BIT_OPERAND
	jae	@@1
	call	JUMP_DISP_32
	call	EMIT_OPSIZE_32
	mov	al, cl
	call	EMIT_BYTE
	jmp	EMIT_IMM32
@@1:	call	JUMP_DISP_16
	call	EMIT_OPSIZE_16
	mov	al, cl
	call	EMIT_BYTE
	jmp	EMIT_IMM16
; EMIT_FAR_DIRECT: a direct far JMP or CALL (16- or 32-bit offset).
EMIT_FAR_DIRECT:	call	IS_32BIT_OPERAND
	jae	@@1
	call	CHECK_NO_REGISTERS
	call	EMIT_OPSIZE_32
	mov	al, cl
	call	EMIT_BYTE
	jmp	EMIT_FAR_32
@@1:	call	FAR16_OFFSET_VALUE
	call	EMIT_OPSIZE_16
	mov	al, cl
	call	EMIT_BYTE
	jmp	EMIT_FAR_16
; EMIT_SHORT_JUMP: emit a short jump: CHECK_NEAR_TARGET, then the opcode CL (EBh, a Jcc, a loop or
; JCXZ) and the one-byte displacement to the target ES (its value less the location counter and 2;
; JUMP_DISP_8 checks the range).
EMIT_SHORT_JUMP:	call	CHECK_NEAR_TARGET
	call	MINUS_LOCATION
	sub	word ptr es:[OPND_VALUE], 2
	sbb	word ptr es:[OPND_VALUE_HIGH], 0
	sbb	byte ptr es:[OPND_VALUE_TOP], 0
	call	JUMP_DISP_8
	mov	al, cl
	call	EMIT_BYTE
	jmp	EMIT_IMM8
; CHECK_NEAR_TARGET: a near jump or call must stay in the segment CS is assumed to: else "Near
; jump or call to different CS".
CHECK_NEAR_TARGET:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	push	es
	mov	es, word ptr ds:[REG_CS]	; "CS"
	push	cx
	call	SYMBOL_CURRENT_VALUE
	pop	cx
	mov	es, ax
	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@3
	mov	ax, word ptr es:[OPND_SEGMENT]
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	pop	es
	je	@@4
@@1:	and	ax, ax
	je	@@4
	mov	dx, ax
	mov	ax, word ptr es:[OPND_FRAME]
	and	ax, ax
	je	@@4
	push	es
	mov	es, ax
	call	OUTERMOST_SEGMENT
	call	SEGMENT_FRAME_SYMBOL
	xchg	ax, dx
	mov	es, ax
	call	OUTERMOST_SEGMENT
	call	SEGMENT_FRAME_SYMBOL
	pop	es
	cmp	ax, dx
	je	@@2
	mov	ax, dx
	call	IS_EXTERNAL_SYMBOL
	je	@@4
@@2:	ret
@@3:	pop	es
	ret
@@4:	push	cx
	mov	cx, E_NEAR_JUMP_OTHER_CS
	call	ERROR_REPORT
	pop	cx
	ret
; STRING_OPERAND: a string instruction's operand: EMIT_SEGMENT_PREFIX, then the sized opcode.
STRING_OPERAND:	call	EMIT_SEGMENT_PREFIX
; EMIT_SIZED_OPCODE: the opcode CL, with its word bit set unless the operand ES is a byte.
EMIT_SIZED_OPCODE:	cmp	byte ptr es:[OPND_SIZE], TC_BYTE
	je	@@1
	or	cl, 1
@@1:	mov	al, cl
	jmp	EMIT_BYTE
; EMIT_FPU_SIZED, EMIT_FPU_OPCODE: a coprocessor instruction with a memory operand ES: the opcode
; CH (EMIT_FPU_SIZED sets its bit 2, CH or 4, unless the operand is a doubleword), then the ModR/M
; byte and displacement. Without /e an FWAIT comes first, except when a 287 or 387 is selected
; (MODEF_P287, set by .287 and .387 and also by .286 and later); under /e the FWAIT comes
; with the emulator's fixup (slot EMU_FIDRQQ, or with a segment override the fixups from
; FPU_SEG_FIXUPS_1 and FPU_SEG_FIXUPS_2 where nonzero, and the override byte); a
; forward-referenced operand gets a plain FWAIT.
EMIT_FPU_SIZED:	cmp	byte ptr es:[OPND_SIZE], TC_DWORD
	je	EMIT_FPU_OPCODE
	or	ch, 4
EMIT_FPU_OPCODE:	test	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	je	@@4
	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@5
	call	CHECK_SEGMENT_OVERRIDE
	je	@@3
	call	REGISTER_NUMBER
	sub	al, 8
	cbw
	shl	ax, 1
	mov	bx, ax
	mov	di, word ptr [bx+FPU_SEG_FIXUPS_1]
	and	di, di
	je	@@1
	push	bx
	call	EMULATOR_FIXUP
	pop	bx
@@1:	push	bx
	mov	al, 9Bh
	call	EMIT_BYTE
	pop	bx
	mov	di, word ptr [bx+FPU_SEG_FIXUPS_2]
	and	di, di
	je	@@2
	push	bx
	call	EMULATOR_FIXUP
	pop	bx
@@2:	mov	al, bl
	shr	al, 1
	mov	bx, SEGMENT_PREFIXES
	xlat
	call	EMIT_OVERRIDE_BYTE
	call	EMIT_ADSIZE
	mov	al, ch
	call	EMIT_BYTE
	jmp	EMIT_MODRM
@@3:	mov	di, EMU_FIDRQQ
	call	EMULATOR_FIXUP
	mov	al, 9Bh
	call	EMIT_BYTE
	call	EMIT_ADSIZE
	mov	al, ch
	call	EMIT_BYTE
	jmp	EMIT_MODRM
@@4:	test	word ptr ds:[MODE_FLAGS], MODEF_P287	; (*1)
	jne	EMIT_OPCODE_CH
@@5:	mov	al, 9Bh
	call	EMIT_BYTE
	jmp	short EMIT_OPCODE_CH
; EMIT_OPCODE_CH_SIZED, EMIT_OPCODE_CH: the opcode CH (word bit set unless a byte operand),
; after the CS override check, then the ModR/M byte and displacement.
EMIT_OPCODE_CH_SIZED:	cmp	byte ptr es:[OPND_SIZE], TC_BYTE
	je	EMIT_OPCODE_CH
	or	ch, 1
EMIT_OPCODE_CH:	call	EMIT_SEGMENT_PREFIX
; EMIT_OPCODE_MODRM: the opcode byte CH, then the ModR/M bytes.
EMIT_OPCODE_MODRM:	mov	al, ch
	call	EMIT_BYTE
	jmp	EMIT_MODRM
; EMIT_FPU_REGISTER_FORM: a coprocessor instruction on a stack register: under /e the emulator's
; fixup (slot EMU_FIDRQQ) and an FWAIT; otherwise an FWAIT unless a 287 or 387 is selected
; (MODEF_P287, set by .287 and .387 and also by .286 and later); then CH, and CL or C0h or the ST(i)
; number of ES (OPND_VALUE).
EMIT_FPU_REGISTER_FORM:	test	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	je	@@1
	mov	di, EMU_FIDRQQ
	call	EMULATOR_FIXUP
	jmp	short @@2
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_P287
	jne	@@3
@@2:	mov	al, 9Bh
	call	EMIT_BYTE
@@3:	mov	al, ch
	call	EMIT_BYTE
	mov	al, cl
	or	al, 0C0h
	or	al, byte ptr es:[OPND_VALUE]
	jmp	EMIT_BYTE
; EMIT_0F_OPCODE_SIZED, EMIT_0F_OPCODE: a two-byte opcode 0Fh, CH (word bit set unless a byte
; operand), then the ModR/M byte and displacement.
EMIT_0F_OPCODE_SIZED:	cmp	byte ptr es:[OPND_SIZE], TC_BYTE
	je	EMIT_0F_OPCODE
	or	ch, 1
EMIT_0F_OPCODE:	call	EMIT_SEGMENT_PREFIX
	mov	al, 0Fh
	call	EMIT_BYTE
	mov	al, ch
	call	EMIT_BYTE
	jmp	EMIT_MODRM
; START_OPERAND_ONLY: an encoder begins with the operand ES kept (LEFT_OPERAND) and the line's code
; bytes cleared, not resolved.
START_OPERAND_ONLY:	mov	word ptr ds:[LEFT_OPERAND], es
	push	es
	call	CLEAR_EMITTED
	pop	es
	ret
; START_ONE_OPERAND, START_TWO_OPERANDS, START_THREE_OPERANDS, START_OPERAND_ONLY: an encoder
; begins: DEST_WRITTEN_FLAG cleared, the operands kept (ONE: ES at LEFT_OPERAND; TWO: AX left at
; LEFT_OPERAND, ES right at RIGHT_OPERAND; THREE: DX left, AX middle at MIDDLE_OPERAND, ES right),
; the line's code bytes cleared and every operand made final (RESOLVE_OPERAND), CX kept; ES is left
; at the last operand. START_OPERAND_ONLY (above) only keeps ES and clears the code bytes.
START_ONE_OPERAND:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0
	mov	word ptr ds:[LEFT_OPERAND], es
	call	CLEAR_EMITTED
	mov	es, word ptr ds:[LEFT_OPERAND]
	push	cx
	call	RESOLVE_OPERAND
	pop	cx
	ret
START_TWO_OPERANDS:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0
	mov	word ptr ds:[LEFT_OPERAND], ax
	mov	word ptr ds:[RIGHT_OPERAND], es
	call	CLEAR_EMITTED
	mov	es, word ptr ds:[LEFT_OPERAND]
	push	cx
	call	RESOLVE_OPERAND
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	RESOLVE_OPERAND
	pop	cx
	ret
START_THREE_OPERANDS:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0
	mov	word ptr ds:[LEFT_OPERAND], dx
	mov	word ptr ds:[MIDDLE_OPERAND], ax
	mov	word ptr ds:[RIGHT_OPERAND], es
	call	CLEAR_EMITTED
	mov	es, word ptr ds:[LEFT_OPERAND]
	push	cx
	call	RESOLVE_OPERAND
	mov	es, word ptr ds:[MIDDLE_OPERAND]
	call	RESOLVE_OPERAND
	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	RESOLVE_OPERAND
	pop	cx
	ret
; ERROR_REPORT_AX: ERROR_REPORT of the error AX, keeping CX.
ERROR_REPORT_AX:	push	cx
	mov	cx, ax
	call	ERROR_REPORT
	pop	cx
	ret
; ERROR_REPORT_AX_CLEAR, VALUE_ERROR_AX: ERROR_REPORT_CLEAR and VALUE_ERROR for the error AX.
ERROR_REPORT_AX_CLEAR:	push	cx
	mov	cx, ax
	call	ERROR_REPORT_CLEAR
	pop	cx
	ret
; ERROR_JUMP_OUT_OF_RANGE: "Relative jump out of range by n bytes" (error E_JUMP_OUT_OF_RANGE,
; through VALUE_ERROR_AX, which clears the operand's value), n (DX:DI) being how far the
; displacement in ES goes beyond the limit AX (7Fh short, 7FFFh near) either way; CX kept.
ERROR_JUMP_OUT_OF_RANGE:	test	byte ptr es:[OPND_VALUE_TOP], 80h
	je	@@1
	mov	dx, 0FFFFh
	xor	ax, dx
	mov	di, ax
	sub	di, word ptr es:[OPND_VALUE]
	sbb	dx, word ptr es:[OPND_VALUE_HIGH]
	jmp	short @@2
@@1:	mov	di, word ptr es:[OPND_VALUE]
	sub	di, ax
	mov	dx, word ptr es:[OPND_VALUE_HIGH]
	sbb	dx, 0
@@2:	mov	ax, E_JUMP_OUT_OF_RANGE+ERRF_BYTES
VALUE_ERROR_AX:	push	cx
	mov	cx, ax
	call	VALUE_ERROR
	pop	cx
	ret
; JMP_TARGET_KIND, CALL_TARGET_KIND: whether JMP's or CALL's operand ES (not in memory) is a
; direct target: no carry for a code label of kind 88h (near) or 89h (far), for JMP also 87h
; (SHORT), and for kind 80h unless it has a segment override outside Ideal mode
; (JMP_OVERRIDE_TEST); carry otherwise, for the indirect register or memory form.
JMP_TARGET_KIND:	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_TYPED
	je	JMP_OVERRIDE_TEST
	cmp	al, TC_TYPED+TC_SHORT
	je	JMP_TARGET_KIND_RET
	cmp	al, TC_TYPED+TC_NEAR
	je	JMP_TARGET_KIND_RET
	cmp	al, TC_TYPED+TC_FAR
	je	JMP_TARGET_KIND_RET
	stc
; JMP_TARGET_KIND_RET: the RET (carry clear) shared by JMP_TARGET_KIND and JMP_OVERRIDE_TEST.
JMP_TARGET_KIND_RET:	ret
; JMP_OVERRIDE_TEST: carry for a JMP target with a segment override (outside Ideal mode).
JMP_OVERRIDE_TEST:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	JMP_TARGET_KIND_RET
	cmp	word ptr es:[OPND_OVERRIDE], 0
	je	JMP_TARGET_KIND_RET
	stc
	ret
CALL_TARGET_KIND:	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_TYPED
	je	@@2
	cmp	al, TC_TYPED+TC_NEAR
	je	@@1
	cmp	al, TC_TYPED+TC_FAR
	je	@@1
	stc
@@1:	ret
@@2:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	cmp	word ptr es:[OPND_OVERRIDE], 0
	je	@@1
	stc
	ret
; NEED_POINTER: the operand ES must be a memory reference: else "Expecting pointer type".
NEED_POINTER:	mov	al, byte ptr es:[OPND_SIZE]
	test	al, TC_TYPED
	je	@@1
	ret
@@1:	mov	byte ptr es:[OPND_SIZE], TC_NONE
	call	CHECK_POINTER_KIND
	call	OPERAND_AS_POINTER
	mov	ax, E_NEED_POINTER_TYPE
	jmp	ERROR_REPORT_AX
; ERROR_NOT_SCALAR: "Expecting scalar type" when the operand ES is a memory reference.
ERROR_NOT_SCALAR:	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@1
	ret
@@1:	push	cx
	call	OPERAND_VALUE_FORM
	pop	cx
	mov	ax, E_NEED_SCALAR_TYPE
	jmp	ERROR_REPORT_AX
; WARN_NEEDS_BRACKETS: an address operand ES written without brackets (OPND_SIZE bit 7) is made a
; memory operand (MAKE_MEMORY_OPERAND) in any mode; in Ideal mode with the warning on
; (WARNF_BRK), "Pointer expression needs brackets" (E_POINTER_NEEDS_BRACKETS).
WARN_NEEDS_BRACKETS:	test	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@1
	ret
@@1:	call	MAKE_MEMORY_OPERAND
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@3
@@2:	ret
@@3:	test	word ptr ds:[WARNING_FLAGS], WARNF_BRK
	je	@@2
	mov	ax, E_POINTER_NEEDS_BRACKETS+ERRF_WARNING
	jmp	ERROR_REPORT_AX
; NEED_CODE_TARGET: a jump's operand must be a code pointer (kinds 80h, 87h-89h), else "Argument to
; operation or instruction has illegal size".
NEED_CODE_TARGET:	call	NEED_POINTER
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_TYPED
	je	@@1
	cmp	al, TC_TYPED+TC_SHORT
	je	@@1
	cmp	al, TC_TYPED+TC_NEAR
	je	@@1
	cmp	al, TC_TYPED+TC_FAR
	jne	@@2
@@1:	ret
@@2:	mov	byte ptr es:[OPND_SIZE], TC_TYPED
	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_REPORT_AX
; CHECK_OPERAND_SIZE: an expression operand ES must be at most a doubleword (OPND_SIZE below 4): a
; larger size code has its size cleared and "Argument to operation or instruction has illegal
; size" (error E_ILLEGAL_ARGUMENT_SIZE, ERROR_ILLEGAL_SIZE).
CHECK_OPERAND_SIZE:	cmp	byte ptr es:[OPND_SIZE], TC_QWORD
	jae	@@1
	ret
; ERROR_ILLEGAL_SIZE: "Argument to operation or instruction has illegal size" (error
; E_ILLEGAL_ARGUMENT_SIZE); the operand size cleared.
ERROR_ILLEGAL_SIZE	label	near
@@1:	mov	byte ptr es:[OPND_SIZE], TC_NONE
	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_REPORT_AX
; SIZE_BYTE, SIZE_WORD, SIZE_TBYTE: MATCH_OPERAND_SIZE with a byte, a word, or ten bytes (the size
; codes at +0, as DEFINE_DATA's: 1 byte, 2 word, 3 doubleword, 4 quadword, 5 six bytes, 6 ten
; bytes).
SIZE_BYTE:	mov	al, 1
; MATCH_OPERAND_SIZE: give the operand ES the size AL (OPND_SIZE), always; when it already had
; another nonzero size, "Argument to operation or instruction has illegal size" (error
; E_ILLEGAL_ARGUMENT_SIZE). (The code after it, at (*1), has no label and is never reached.)
MATCH_OPERAND_SIZE:	cmp	byte ptr es:[OPND_SIZE], TC_NONE
	je	@@1
	cmp	byte ptr es:[OPND_SIZE], al
@@1:	mov	byte ptr es:[OPND_SIZE], al
	jne	@@2
	ret
@@2:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_REPORT_AX
	call	OPERAND_TYPE_SIZE	; (*1)
	jb	@@3
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_DWORD
	jae	ERROR_ILLEGAL_SIZE
	ret
@@3:	mov	byte ptr es:[OPND_SIZE], TC_WORD
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_REPORT_AX
SIZE_WORD:	mov	al, 2
	jmp	MATCH_OPERAND_SIZE
; NEED_WORD_SIZE, NEED_REGISTER_SIZE, NEED_REAL_SIZE, NEED_REAL_OR_TBYTE, NEED_INTEGER_SIZE,
; NEED_WORD_OR_DWORD, NEED_JUMP_SIZE, NEED_QWORD_OR_PWORD, NEED_POINTER_SIZE, NEED_WORD_386: the
; operand ES must have a size the instruction takes (codes 1 byte, 2 word, 3 doubleword, 4
; quadword, 5 six bytes, 6 ten bytes): a word, or a doubleword under .386; a byte or word, or a
; doubleword under .386; a doubleword or quadword (a real); those or ten bytes; a word, doubleword
; or quadword (an integer); a word or doubleword; a word, doubleword or quadword, or six bytes
; under .386 (an indirect jump); a quadword or six bytes; a word or doubleword, or six bytes under
; .386 (PUSH, POP, CALL arguments); a word, or a doubleword under .386. A missing size is given or
; reported (error E_NEED_TYPE_OVERRIDE; NEED_WORD_386 lets it pass), a wrong one reported (error
; E_ILLEGAL_ARGUMENT_SIZE).
NEED_WORD_SIZE:	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@4
	cmp	al, TC_QWORD
	jae	@@4
	cmp	al, TC_DWORD
	je	@@1
	ret
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	ret
@@2:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@3
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	short ERROR_DEFAULT_SIZE
@@3:	mov	byte ptr es:[OPND_SIZE], TC_WORD
	ret
@@4:	mov	ax, 16h
; ERROR_DEFAULT_SIZE: the operand given its default size, then ERROR_REPORT_AX.
ERROR_DEFAULT_SIZE:	push	ax
	call	SEGMENT_WORD_SIZE
	mov	byte ptr es:[OPND_SIZE], al
	pop	ax
	jmp	ERROR_REPORT_AX
NEED_REGISTER_SIZE:	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_QWORD
	jae	@@3
	cmp	al, TC_DWORD
	je	@@1
	ret
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@3
	ret
@@2:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_DEFAULT_SIZE
@@3:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_DEFAULT_SIZE
; SIZE_TBYTE: MATCH_OPERAND_SIZE with ten bytes (size code 6).
SIZE_TBYTE:	mov	al, 6
	jmp	MATCH_OPERAND_SIZE
NEED_REAL_SIZE:	call	OPERAND_TYPE_SIZE
	jb	@@1
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_DWORD
	jb	@@2
	cmp	al, TC_PWORD
	jae	@@2
	cmp	al, TC_PWORD
	je	@@2
	ret
@@1:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	short ERROR_SIZE_REAL
@@2:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
; ERROR_SIZE_REAL: the operand's size set to a quadword (size code 4) and the error AX reported
; (E_NEED_TYPE_OVERRIDE for a missing size, E_ILLEGAL_ARGUMENT_SIZE for a wrong one).
ERROR_SIZE_REAL:	mov	byte ptr es:[OPND_SIZE], TC_QWORD
	jmp	ERROR_REPORT_AX
; NEED_REAL_OR_TBYTE: the operand ES must be a doubleword, quadword or ten bytes (FLD, FSTP): else
; error E_ILLEGAL_ARGUMENT_SIZE or E_NEED_TYPE_OVERRIDE.
NEED_REAL_OR_TBYTE:	call	OPERAND_TYPE_SIZE
	jb	@@1
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_DWORD
	jb	@@2
	cmp	al, TC_SHORT
	jae	@@2
	cmp	al, TC_PWORD
	je	@@2
	ret
@@1:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_SIZE_REAL
@@2:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_SIZE_REAL
; NEED_INTEGER_SIZE: the operand ES must be a word, doubleword or quadword (FILD, FISTP): else error
; 16h or 8020h.
NEED_INTEGER_SIZE:	call	OPERAND_TYPE_SIZE
	jb	@@1
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@2
	cmp	al, TC_PWORD
	jae	@@2
	cmp	al, TC_PWORD
	je	@@2
	ret
@@1:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_SIZE_REAL
@@2:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_SIZE_REAL
; NEED_WORD_OR_DWORD: the operand ES must be a word or doubleword: else error
; E_ILLEGAL_ARGUMENT_SIZE or E_NEED_TYPE_OVERRIDE and the size set to 3.
NEED_WORD_OR_DWORD:	call	OPERAND_TYPE_SIZE
	jb	@@1
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@2
	cmp	al, TC_QWORD
	jae	@@2
	ret
@@1:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	short @@3
@@2:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
@@3:	mov	byte ptr es:[OPND_SIZE], TC_DWORD
	jmp	ERROR_REPORT_AX
; NEED_JUMP_SIZE: an indirect jump's operand size: word to quadword, six bytes only under .386
; a missing size gets the segment's word size (in Ideal mode error E_NEED_TYPE_OVERRIDE).
NEED_JUMP_SIZE:	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@4
	cmp	al, TC_TBYTE
	jae	@@4
	cmp	al, TC_PWORD
	je	@@1
	ret
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	ret
@@2:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@3
	call	SEGMENT_WORD_SIZE
	mov	byte ptr es:[OPND_SIZE], al
	ret
@@3:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_DEFAULT_SIZE
@@4:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_DEFAULT_SIZE
; NEED_QWORD_OR_PWORD: the operand ES must be a quadword or six bytes: none becomes six bytes (in
; Ideal mode error E_NEED_TYPE_OVERRIDE).
NEED_QWORD_OR_PWORD:	call	OPERAND_TYPE_SIZE
	jb	@@1
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_QWORD
	jb	@@3
	cmp	al, TC_TBYTE
	jae	@@3
	ret
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@2
	mov	byte ptr es:[OPND_SIZE], TC_PWORD
	ret
@@2:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	short @@4
@@3:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
@@4:	mov	byte ptr es:[OPND_SIZE], TC_PWORD
	jmp	ERROR_REPORT_AX
; PUSH_OPERAND_SIZE: a pushed constant's size: one CONSTANT_SIZE leaves without a size becomes a
; word, or a doubleword when IS_32BIT_OPERAND (a 32-bit segment or override under .386); a sized
; one must be at most a word, or a doubleword under .386, else error E_ILLEGAL_ARGUMENT_SIZE and the
; segment's word size (ERROR_DEFAULT_SIZE).
PUSH_OPERAND_SIZE:	call	CONSTANT_SIZE
	jb	@@2
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_QWORD
	jae	@@4
	cmp	al, TC_DWORD
	je	@@1
	ret
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	ret
@@2:	call	IS_32BIT_OPERAND
	mov	byte ptr es:[OPND_SIZE], TC_WORD
	jae	@@3
	mov	byte ptr es:[OPND_SIZE], TC_DWORD
@@3:	ret
@@4:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_DEFAULT_SIZE
; NEED_POINTER_SIZE: the operand ES must be a word or doubleword, or six bytes under .386 (PUSH,
; POP, CALL arguments): else error E_ILLEGAL_ARGUMENT_SIZE and the segment's word size; a missing
; size becomes a word, except under .386 (error E_NEED_TYPE_OVERRIDE and the segment's word size).
NEED_POINTER_SIZE:	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@4
	cmp	al, TC_PWORD
	je	@@1
	cmp	al, TC_QWORD
	jae	@@4
	ret
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	ret
@@2:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@3
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_DEFAULT_SIZE
@@3:	mov	byte ptr es:[OPND_SIZE], TC_WORD
	ret
@@4:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_DEFAULT_SIZE
; NEED_WORD_386: the operand ES must be a word, or a doubleword under .386: else error
; E_ILLEGAL_ARGUMENT_SIZE; a missing size is let pass.
NEED_WORD_386:	call	OPERAND_TYPE_SIZE
	jb	@@1
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@2
	cmp	al, TC_QWORD
	jae	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@1
	cmp	al, TC_DWORD
	je	@@2
@@1:	ret
@@2:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_DEFAULT_SIZE
; MATCH_SIZES_OR_IMMEDIATE, MATCH_WORD_SIZES: MATCH_SIZES for instructions whose right operand may
; be an immediate (it takes the left's size), or that take only words and doublewords.
MATCH_SIZES_OR_IMMEDIATE:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_QWORD
	jae	@@4
	mov	es, word ptr ds:[RIGHT_OPERAND]
@@1:	mov	byte ptr es:[OPND_SIZE], al
	cmp	al, TC_DWORD
	je	@@3
	ret
@@2:	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	CONSTANT_SIZE
	jb	@@5
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_QWORD
	jae	@@4
	mov	es, word ptr ds:[LEFT_OPERAND]
	jmp	@@1
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	ret
	mov	ax, E_OPERAND_TYPES_DIFFER
	jmp	short ERROR_SIZES_DEFAULT
@@4:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	short ERROR_SIZES_DEFAULT
@@5:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	short ERROR_SIZES_DEFAULT
; MATCH_SIZES: the two operands (LEFT_OPERAND, RIGHT_OPERAND) must have one size, a byte, word or
; doubleword: one without a size takes the other's; different sizes, or none, are errors
; (ERROR_SIZES_DEFAULT then gives both the segment's word size).
MATCH_SIZES:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_QWORD
	jae	@@5
	mov	es, word ptr ds:[RIGHT_OPERAND]
	push	ax
	call	OPERAND_TYPE_SIZE
	pop	ax
	jb	@@1
	cmp	al, byte ptr es:[OPND_SIZE]
	jne	@@4
@@1:	mov	byte ptr es:[OPND_SIZE], al
	cmp	al, 3
	je	@@3
	ret
@@2:	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@6
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_QWORD
	jae	@@5
	mov	es, word ptr ds:[LEFT_OPERAND]
	jmp	@@1
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@5
	ret
@@4:	mov	ax, E_OPERAND_TYPES_DIFFER
	jmp	short ERROR_SIZES_DEFAULT
@@5:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	short ERROR_SIZES_DEFAULT
@@6:	mov	ax, 8020h
ERROR_SIZES_DEFAULT:	push	ax
	call	SEGMENT_WORD_SIZE
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	pop	ax
	jmp	ERROR_REPORT_AX
; MATCH_WORD_SIZES: two-operand IMUL's sizes with an immediate right operand
; (INS_IMUL_2_OPERANDS): the left's size, which must be a word or (under .386) a doubleword, is
; given to the right without comparing; a left with no size takes the size of the right's constant
; (CONSTANT_SIZE); when neither has one, error E_NEED_TYPE_OVERRIDE under .386, else both are made
; words. Other sizes are error E_ILLEGAL_ARGUMENT_SIZE, through ERROR_SIZES_DEFAULT.
MATCH_WORD_SIZES:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@4
	cmp	al, TC_QWORD
	jae	@@4
	mov	es, word ptr ds:[RIGHT_OPERAND]
@@1:	mov	byte ptr es:[OPND_SIZE], al
	cmp	al, TC_DWORD
	je	@@3
	ret
@@2:	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	CONSTANT_SIZE
	jb	@@5
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@4
	cmp	al, TC_QWORD
	jae	@@4
	mov	es, word ptr ds:[LEFT_OPERAND]
	jmp	@@1
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	ret
	mov	ax, E_NEED_TYPE_OVERRIDE
	jmp	ERROR_SIZES_DEFAULT
@@4:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_SIZES_DEFAULT
@@5:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@6
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_SIZES_DEFAULT
@@6:	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], TC_WORD
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], TC_WORD
	ret
; MATCH_WIDER_RIGHT, ERROR_WIDER_DEFAULT: BOUND's operand sizes (ENC_BOUND, outside Ideal mode):
; the right operand must be the next size above the left's, a word and a doubleword or (under
; .386) a doubleword and a quadword (size code 4); an operand with no size takes it from the
; other. A left that is not a word or doubleword is error E_ILLEGAL_ARGUMENT_SIZE, a mismatch error
; E_NEED_TYPE_OVERRIDE; when neither has a size, error E_NEED_TYPE_OVERRIDE under .386, else a word
; and a doubleword are given. ERROR_WIDER_DEFAULT gives the left the segment's word size and the
; right the next size, then reports AX.
MATCH_WIDER_RIGHT:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@5
	cmp	al, TC_QWORD
	jae	@@5
	inc	al
	mov	es, word ptr ds:[RIGHT_OPERAND]
	push	ax
	call	OPERAND_TYPE_SIZE
	pop	ax
	jb	@@1
	cmp	al, byte ptr es:[OPND_SIZE]
	jne	@@4
@@1:	mov	byte ptr es:[OPND_SIZE], al
	cmp	al, 4
	je	@@3
	ret
@@2:	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@7
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_DWORD
	jb	@@5
	cmp	al, TC_PWORD
	jae	@@5
	dec	al
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	cmp	al, 3
	je	@@3
	ret
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@5
	ret
@@4:	mov	ax, E_NEED_TYPE_OVERRIDE
	jmp	short ERROR_WIDER_DEFAULT
@@5:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	short ERROR_WIDER_DEFAULT
@@7:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@6
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	short ERROR_WIDER_DEFAULT
@@6:	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], TC_WORD
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], TC_DWORD
	ret
ERROR_WIDER_DEFAULT:	push	ax
	call	SEGMENT_WORD_SIZE
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	inc	al
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	pop	ax
	jmp	ERROR_REPORT_AX
; SAME_WORD_SIZES: the two operands must share one size, a word or (under .386) a doubleword;
; one without a size takes the other's.
SAME_WORD_SIZES:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@5
	cmp	al, TC_QWORD
	jae	@@5
	mov	es, word ptr ds:[RIGHT_OPERAND]
	push	ax
	call	OPERAND_TYPE_SIZE
	pop	ax
	jb	@@1
	cmp	al, byte ptr es:[OPND_SIZE]
	jne	@@4
@@1:	mov	byte ptr es:[OPND_SIZE], al
	cmp	al, 3
	je	@@3
	ret
@@2:	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@6
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@5
	cmp	al, TC_QWORD
	jae	@@5
	mov	es, word ptr ds:[LEFT_OPERAND]
	jmp	@@1
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@5
	ret
@@4:	mov	ax, E_NEED_TYPE_OVERRIDE
	jmp	ERROR_SIZES_DEFAULT
@@5:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_SIZES_DEFAULT
@@6:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@7
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_SIZES_DEFAULT
@@7:	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], TC_WORD
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], TC_WORD
	ret
; MATCH_FAR_PTR_RIGHT: the right operand made the next size above the left's (word to doubleword,
; doubleword to six bytes)
; or the left from the right's; mismatch error E_OPERAND_TYPES_DIFFER.
MATCH_FAR_PTR_RIGHT:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@3
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@7
	cmp	al, TC_QWORD
	jae	@@7
	inc	al
	cmp	al, 4
	jne	@@1
	inc	al
@@1:	mov	es, word ptr ds:[RIGHT_OPERAND]
	push	ax
	call	OPERAND_TYPE_SIZE
	pop	ax
	jb	@@2
	cmp	al, byte ptr es:[OPND_SIZE]
	jne	@@5
@@2:	mov	byte ptr es:[OPND_SIZE], al
	cmp	al, 5
	je	@@8
	ret
@@3:	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@6
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_DWORD
	jb	@@7
	cmp	al, TC_TBYTE
	jae	@@7
	cmp	al, TC_QWORD
	je	@@7
	jb	@@4
	dec	al
@@4:	dec	al
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	cmp	al, 3
	je	@@8
	ret
@@5:	mov	ax, 41h
	jmp	short @@10
@@6:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@9
	mov	ax, 8020h
	jmp	short @@10
@@7:	mov	ax, 16h
	jmp	short @@10
@@8:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@7
	ret
@@9:	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], TC_WORD
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], TC_DWORD
	ret
@@10:	push	ax
	call	SEGMENT_WORD_SIZE
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	inc	al
	cmp	al, 4
	jne	@@11
	inc	al
@@11:	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	pop	ax
	jmp	ERROR_REPORT_AX
; SAME_SIZE_IF_KNOWN: when both operands have sizes they must agree (error E_OPERAND_TYPES_DIFFER);
; an operand with no size is given the other's; error E_ILLEGAL_ARGUMENT_SIZE when the left
; operand's size, or the right's when the left has none, is above a doubleword (both sizes cleared
; on either error).
SAME_SIZE_IF_KNOWN:	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_NONE
	je	@@1
	cmp	al, TC_QWORD
	jae	@@3
	mov	es, word ptr ds:[RIGHT_OPERAND]
	cmp	byte ptr es:[OPND_SIZE], TC_NONE
	je	@@2
	cmp	al, byte ptr es:[OPND_SIZE]
	jne	@@4
	ret
@@1:	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_QWORD
	jae	@@3
	mov	es, word ptr ds:[LEFT_OPERAND]
@@2:	mov	byte ptr es:[OPND_SIZE], al
	ret
@@3:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	short ERROR_CLEAR_SIZES
@@4:	mov	ax, E_OPERAND_TYPES_DIFFER
; ERROR_CLEAR_SIZES: both operands' sizes cleared, then ERROR_REPORT_AX.
ERROR_CLEAR_SIZES:	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], TC_NONE
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], TC_NONE
	jmp	ERROR_REPORT_AX
; MOVE_EXTEND_SIZES, IMUL_SIZES: MOVSX/MOVZX's and three-operand IMUL's operand sizes checked.
MOVE_EXTEND_SIZES:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@4
	cmp	al, TC_QWORD
	jae	@@4
	mov	es, word ptr ds:[RIGHT_OPERAND]
	push	ax
	call	OPERAND_TYPE_SIZE
	pop	ax
	jb	@@3
	mov	ah, byte ptr es:[OPND_SIZE]
	cmp	ah, TC_BYTE
	je	@@1
	cmp	ah, TC_WORD
	jne	@@4
	cmp	al, 3
	jne	@@5
@@1:	ret
@@2:	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@6
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_DWORD
	jae	@@4
	cmp	al, TC_BYTE
	je	@@6
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], TC_DWORD
	ret
@@3:	cmp	al, 3
	je	@@7
	mov	byte ptr es:[OPND_SIZE], TC_BYTE
	ret
@@4:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_CLEAR_SIZES
@@5:	mov	ax, E_OPERAND_TYPES_DIFFER
	jmp	ERROR_CLEAR_SIZES
@@6:	call	SEGMENT_WORD_SIZE
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	mov	es, word ptr ds:[RIGHT_OPERAND]
@@7:	mov	byte ptr es:[OPND_SIZE], TC_BYTE
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_REPORT_AX
IMUL_SIZES:	mov	es, word ptr ds:[LEFT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@6
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@3
	cmp	al, TC_QWORD
	jae	@@3
	mov	es, word ptr ds:[MIDDLE_OPERAND]
	push	ax
	call	OPERAND_TYPE_SIZE
	pop	ax
	jae	@@1
	mov	byte ptr es:[OPND_SIZE], al
@@1:	cmp	al, byte ptr es:[OPND_SIZE]
	jne	@@4
@@2:	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	cmp	al, 3
	je	@@8
	ret
@@3:	mov	ax, 16h
	jmp	short @@10
@@4:	mov	ax, 41h
	jmp	short @@10
@@5:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@9
	mov	ax, 8020h
	jmp	short @@10
@@6:	mov	es, word ptr ds:[MIDDLE_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@7
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@3
	cmp	al, TC_QWORD
	jae	@@3
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	jmp	@@2
@@7:	mov	es, word ptr ds:[RIGHT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@5
	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@3
	cmp	al, TC_QWORD
	jae	@@3
	mov	es, word ptr ds:[MIDDLE_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
@@8:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@3
	ret
@@9:	call	SEGMENT_WORD_SIZE
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	mov	es, word ptr ds:[MIDDLE_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	ret
@@10:	push	ax
	call	SEGMENT_WORD_SIZE
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	mov	es, word ptr ds:[MIDDLE_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[OPND_SIZE], al
	pop	ax
	jmp	ERROR_REPORT_AX
; ERROR_IMMEDIATE: "Illegal immediate" (18h) unless the operand ES is a memory operand
; (OPNDF_MEMORY); the operand is then marked as memory (80h set), so the error is given once.
ERROR_IMMEDIATE:	test	byte ptr es:[OPND_FLAGS], OPNDF_MEMORY
	je	@@1
	ret
@@1:	or	byte ptr es:[OPND_FLAGS], OPNDF_MEMORY
	mov	ax, E_ILLEGAL_IMMEDIATE
	jmp	ERROR_REPORT_AX
; NEED_REG_OR_MEMORY: a register or memory operand: a memory operand (OPNDF_MEMORY) passes; a
; register (40h without 80h) is checked by NEED_REGISTER, into which it falls; anything else is
; "Illegal immediate" (ERROR_IMMEDIATE, which marks it memory).
NEED_REG_OR_MEMORY:	mov	al, byte ptr es:[OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	ERROR_IMMEDIATE
; NEED_REGISTER: the operand ES must be a plain register (OPND_FLAGS exactly 40h, with no constant
; part): else, in turn, "Illegal memory reference" (1Eh, the memory flag 80h cleared), "Illegal
; register multiplier" (1Dh, OPND_SCALE reset to 1), "Need register in expression" (3Dh, no base
; register), "Too many registers in expression" (1Ch, OPND_INDEX dropped) and "Illegal use of
; constant" (23h, for OPNDF_NUMBER_IS_TEXT or OPNDF_RELOCATABLE or a nonzero value; the value,
; number name, relocation, segment and frame cleared). Callers use it on an operand that must be a
; register, most often the one for the ModR/M reg field (REGISTER_FIELD_SHIFTED follows).
NEED_REGISTER:	mov	al, byte ptr es:[OPND_FLAGS]
	xor	al, OPNDF_REGISTER
	jne	@@1
	mov	ax, word ptr es:[OPND_VALUE]
	or	ax, word ptr es:[OPND_VALUE_HIGH]
	jne	@@6
	ret
@@1:	test	byte ptr es:[OPND_FLAGS], OPNDF_MEMORY
	je	@@2
	mov	ax, E_ILLEGAL_MEMORY_REFERENCE
	call	ERROR_REPORT_AX
	and	byte ptr es:[OPND_FLAGS], not OPNDF_MEMORY
@@2:	test	byte ptr es:[OPND_FLAGS], OPNDF_SCALE
	je	@@3
	mov	ax, E_ILLEGAL_REGISTER_MULTIPLIER
	call	ERROR_REPORT_AX
	mov	word ptr es:[OPND_SCALE], 1
	and	byte ptr es:[OPND_FLAGS], not OPNDF_SCALE
@@3:	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	jne	@@4
	mov	ax, E_NEED_REGISTER
	call	ERROR_REPORT_AX
@@4:	test	byte ptr es:[OPND_FLAGS], OPNDF_INDEX
	je	@@5
	mov	ax, E_TOO_MANY_REGISTERS
	call	ERROR_REPORT_AX
	mov	word ptr es:[OPND_INDEX], 0
	and	byte ptr es:[OPND_FLAGS], not OPNDF_INDEX
@@5:	test	byte ptr es:[OPND_FLAGS], OPNDF_NUMBER_IS_TEXT+OPNDF_RELOCATABLE
	jne	@@6
	mov	ax, word ptr es:[OPND_VALUE]
	or	ax, word ptr es:[OPND_VALUE_HIGH]
	je	@@7
@@6:	mov	ax, E_ILLEGAL_USE_OF_CONSTANT
	call	ERROR_REPORT_AX
	and	byte ptr es:[OPND_FLAGS], not (OPNDF_NUMBER_IS_TEXT+OPNDF_NEGATIVE+OPNDF_RELOCATABLE)
	xor	ax, ax
	mov	word ptr es:[OPND_NUMBER_NAME], ax
	mov	word ptr es:[OPND_VALUE], ax
	mov	word ptr es:[OPND_VALUE_HIGH], ax
	mov	byte ptr es:[OPND_VALUE_TOP], al
	mov	byte ptr es:[OPND_RELOC], al
	mov	word ptr es:[OPND_SEGMENT], ax
	mov	word ptr es:[OPND_FRAME], ax
@@7:	ret
; CHECK_NO_REGISTERS, ERROR_REGISTERS_IN_VALUE, NEED_PLAIN_VALUE: an operand that must be a
; value cannot hold registers: "Illegal memory reference", "Illegal use of register".
CHECK_NO_REGISTERS:	test	byte ptr es:[OPND_FLAGS], not (OPNDF_NUMBER_IS_TEXT+OPNDF_NEGATIVE+OPNDF_RELOCATABLE)
	jne	ERROR_REGISTERS_IN_VALUE
	ret
ERROR_REGISTERS_IN_VALUE:	test	byte ptr es:[OPND_FLAGS], OPNDF_MEMORY
	je	@@1
	and	byte ptr es:[OPND_FLAGS], not OPNDF_MEMORY
	mov	ax, E_ILLEGAL_MEMORY_REFERENCE
	call	ERROR_REPORT_AX
@@1:	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	je	@@2
	mov	ax, E_ILLEGAL_USE_OF_REGISTER
	call	ERROR_REPORT_AX
	and	byte ptr es:[OPND_FLAGS], not (OPNDF_INDEX+OPNDF_SCALE+OPNDF_REGISTER)
	xor	ax, ax
	mov	word ptr es:[OPND_BASE], ax
	mov	word ptr es:[OPND_INDEX], ax
	mov	word ptr es:[OPND_SCALE], 1
@@2:	ret
; FAR16_OFFSET_VALUE: the offset of a 16-bit far address (DATA_ITEM_DD and EMIT_FAR_DIRECT, before
; EMIT_FAR_16): registers are errors (ERROR_REGISTERS_IN_VALUE); the value must fit 16 bits,
; signed or unsigned (OPND_VALUE_HIGH the sign of OPND_VALUE_TOP), else "Constant too large"
; (3Fh), the value cleared. Its relocation is kept.
FAR16_OFFSET_VALUE:	test	byte ptr es:[OPND_FLAGS], not (OPNDF_NUMBER_IS_TEXT+OPNDF_NEGATIVE+OPNDF_RELOCATABLE)
	jne	@@2
@@1:	mov	al, byte ptr es:[OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]
	jne	@@3
	ret
@@2:	call	ERROR_REGISTERS_IN_VALUE
	jmp	@@1
@@3:	mov	ax, E_CONSTANT_TOO_LARGE
	jmp	VALUE_ERROR_AX
; WORD_ADDRESS_VALUE, DWORD_ADDRESS_VALUE: the address value of a DW item, or of a DD item given
; as a 32-bit offset (DATA_ITEM_DD under 32-bit addressing): registers are errors
; (ERROR_REGISTERS_IN_VALUE); an OPND_RELOC kind 3 becomes kind 1 (an offset) and a kind 2 loses
; its fixup; WORD_ADDRESS_VALUE then requires the value to fit 16 bits (OPND_VALUE_HIGH the sign
; of OPND_VALUE_TOP), else "Constant too large", the value cleared.
WORD_ADDRESS_VALUE:	test	byte ptr es:[OPND_FLAGS], not (OPNDF_NUMBER_IS_TEXT+OPNDF_NEGATIVE+OPNDF_RELOCATABLE)
	jne	@@4
@@1:	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	je	@@3
	cmp	al, 2
	je	@@2
	cmp	al, 3
	jne	@@3
	sub	byte ptr es:[OPND_RELOC], 2
	jmp	short @@3
@@2:	and	byte ptr es:[OPND_FLAGS], not OPNDF_RELOCATABLE
	xor	ax, ax
	mov	byte ptr es:[OPND_RELOC], al
	mov	word ptr es:[OPND_SEGMENT], ax
	mov	word ptr es:[OPND_FRAME], ax
@@3:	mov	al, byte ptr es:[OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]
	jne	@@5
	ret
@@4:	call	ERROR_REGISTERS_IN_VALUE
	jmp	@@1
@@5:	mov	ax, E_CONSTANT_TOO_LARGE
	jmp	VALUE_ERROR_AX
DWORD_ADDRESS_VALUE:	test	byte ptr es:[OPND_FLAGS], not (OPNDF_NUMBER_IS_TEXT+OPNDF_NEGATIVE+OPNDF_RELOCATABLE)
	jne	@@4
@@1:	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	je	@@2
	cmp	al, 2
	je	@@3
	cmp	al, 3
	jne	@@2
	sub	byte ptr es:[OPND_RELOC], 2
@@2:	ret
@@3:	and	byte ptr es:[OPND_FLAGS], not OPNDF_RELOCATABLE
	xor	ax, ax
	mov	byte ptr es:[OPND_RELOC], al
	mov	word ptr es:[OPND_SEGMENT], ax
	mov	word ptr es:[OPND_FRAME], ax
	ret
@@4:	call	ERROR_REGISTERS_IN_VALUE
	jmp	@@1
; NEED_ABSOLUTE: a value with no registers that is not relocatable: else "Relative quantity
; illegal".
NEED_ABSOLUTE:	test	byte ptr es:[OPND_FLAGS], not (OPNDF_NUMBER_IS_TEXT+OPNDF_NEGATIVE+OPNDF_RELOCATABLE)
	jne	@@2
@@1:	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	jne	@@3
	ret
@@2:	call	ERROR_REGISTERS_IN_VALUE
	jmp	@@1
@@3:	mov	ax, E_RELATIVE_ILLEGAL
	call	ERROR_REPORT_AX
	jmp	short CLEAR_RELOCATION
; VALUE_BY_SIZE: the operand ES's constant checked by its size: WORD_VALUE for a word, BYTE_VALUE
; for a byte; any other size (a doubleword) gets no range check, only NEED_PLAIN_VALUE, into
; which it falls.
VALUE_BY_SIZE:	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_WORD
	je	WORD_VALUE
	cmp	al, TC_BYTE
	je	BYTE_VALUE
; NEED_PLAIN_VALUE: a value operand holds no registers: else "Illegal memory reference" or
; "Illegal use of register" (ERROR_REGISTERS_IN_VALUE) and the register parts dropped; then,
; falling into RELOC_TO_OFFSET, an OPND_RELOC kind 3 becomes kind 1 and a kind 2 loses its fixup.
NEED_PLAIN_VALUE:	test	byte ptr es:[OPND_FLAGS], not (OPNDF_NUMBER_IS_TEXT+OPNDF_NEGATIVE+OPNDF_RELOCATABLE)
	jne	ERROR_REGISTERS_CLEAR
; RELOC_TO_OFFSET, ERROR_REGISTERS_CLEAR: a value's relocation reduced to what a value keeps: an
; OPND_RELOC kind 3 (as TERM_LOCATION makes) becomes kind 1 (as OFFSET makes), a kind 2 loses its
; fixup (CLEAR_RELOCATION), other kinds are kept; the register parts are not touched here.
; ERROR_REGISTERS_CLEAR first reports and drops the register parts (ERROR_REGISTERS_IN_VALUE).
RELOC_TO_OFFSET:	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	je	CLEAR_RELOCATION_RET
	cmp	al, 2
	je	CLEAR_RELOCATION
	cmp	al, 3
	jne	CLEAR_RELOCATION_RET
	sub	byte ptr es:[OPND_RELOC], 2
	jmp	short CLEAR_RELOCATION_RET
; CLEAR_RELOCATION: the operand loses its fixup (no segment, no frame).
CLEAR_RELOCATION:	and	byte ptr es:[OPND_FLAGS], not OPNDF_RELOCATABLE
	xor	ax, ax
	mov	byte ptr es:[OPND_RELOC], al
	mov	word ptr es:[OPND_SEGMENT], ax
	mov	word ptr es:[OPND_FRAME], ax
; CLEAR_RELOCATION_RET: return: the RET that ends CLEAR_RELOCATION, a jump target for
; RELOC_TO_OFFSET.
CLEAR_RELOCATION_RET:	ret
ERROR_REGISTERS_CLEAR:	call	ERROR_REGISTERS_IN_VALUE
	jmp	RELOC_TO_OFFSET
; WORD_VALUE: the operand's constant must fit a word (no registers; else "Constant too large", the
; value cleared).
WORD_VALUE:	call	NEED_PLAIN_VALUE
	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@1
	mov	al, byte ptr es:[OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]
	jne	ERROR_TOO_LARGE
@@1:	ret
; BYTE_VALUE, WORD_VALUE, VALUE_BY_SIZE: the operand's constant checked to fit a byte or a word
; (by the operand's size for VALUE_BY_SIZE), ready to emit.
BYTE_VALUE:	call	NEED_PLAIN_VALUE
	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	je	@@2
	cmp	al, 4
	je	@@1
	cmp	al, 1
	jne	@@2
	sub	byte ptr es:[OPND_RELOC], 0FCh
	jmp	short @@2
@@1:	mov	ax, E_GROUP_OR_SEGMENT_ILLEGAL
	call	ERROR_REPORT_AX_CLEAR
@@2:	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	ERROR_TOO_LARGE_RET
	mov	al, byte ptr es:[OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]
	jne	ERROR_TOO_LARGE
	cmp	al, byte ptr es:[OPND_VALUE+1]
	je	ERROR_TOO_LARGE_RET
; ERROR_TOO_LARGE: "Constant too large" (the operand's value cleared).
ERROR_TOO_LARGE:	mov	ax, E_CONSTANT_TOO_LARGE
	jmp	VALUE_ERROR_AX
; ERROR_TOO_LARGE_RET: return: a jump island placed after ERROR_TOO_LARGE.
ERROR_TOO_LARGE_RET:	ret
; ESC_OPCODE_VALUE: ESC's first operand: a constant (not relative) that fits the opcode field.
ESC_OPCODE_VALUE:	call	NEED_PLAIN_VALUE
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@1
	mov	ax, E_RELATIVE_ILLEGAL
	call	ERROR_REPORT_AX_CLEAR
@@1:	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@3
	mov	al, byte ptr es:[OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]
	jne	@@2
	cmp	al, byte ptr es:[OPND_VALUE+1]
	jne	@@2
	xor	al, byte ptr es:[OPND_VALUE]
	and	al, 0C0h
	je	@@3
@@2:	mov	ax, E_CONSTANT_TOO_LARGE
	jmp	VALUE_ERROR_AX
@@3:	ret
; FPU_REGISTER_NUMBER: an ST(i) operand's number (0-7).
FPU_REGISTER_NUMBER:	call	NEED_PLAIN_VALUE
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@1
	mov	ax, E_RELATIVE_ILLEGAL
	call	ERROR_REPORT_AX_CLEAR
@@1:	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@3
	mov	al, byte ptr es:[OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]
	jne	@@2
	cmp	al, byte ptr es:[OPND_VALUE+1]
	jne	@@2
	xor	al, byte ptr es:[OPND_VALUE]
	and	al, 0F8h
	je	@@3
@@2:	mov	ax, E_CONSTANT_TOO_LARGE
	jmp	VALUE_ERROR_AX
@@3:	ret
; JUMP_DISP_8, JUMP_DISP_16, JUMP_DISP_32: a relative jump's displacement to the target: checked to
; fit a byte, made for a 16-bit or a 32-bit field (CS assumed to the target's segment).
JUMP_DISP_8:	call	CHECK_NO_REGISTERS
	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	je	@@1
	mov	byte ptr es:[OPND_RELOC], 0Dh
	call	CHECK_CS_ASSUME
	call	OPERAND_FRAME
	test	byte ptr es:[OPND_RELOC], 8
	jne	@@4
@@1:	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@2
	mov	al, byte ptr es:[OPND_VALUE]
	cbw
	cwd
	cmp	ah, byte ptr es:[OPND_VALUE+1]
	jne	@@3
	cmp	dx, word ptr es:[OPND_VALUE_HIGH]
	jne	@@3
	xor	ah, byte ptr es:[OPND_VALUE_TOP]
	jne	@@3
@@2:	ret
@@3:	mov	ax, 7Fh
	jmp	ERROR_JUMP_OUT_OF_RANGE
@@4:	call	PLUS_LOCATION
	xor	ax, ax
	add	word ptr es:[OPND_VALUE], 2
	adc	word ptr es:[OPND_VALUE_HIGH], ax
	adc	byte ptr es:[OPND_VALUE_TOP], al
	cmp	word ptr es:[OPND_SYMBOL], ax
	jne	@@2
	cmp	byte ptr es:[OPND_VALUE+1], al
	jne	@@5
	cmp	word ptr es:[OPND_VALUE_HIGH], ax
	jne	@@5
	cmp	byte ptr es:[OPND_VALUE_TOP], al
	jne	@@5
	ret
@@5:	mov	ax, E_JUMP_OUT_OF_RANGE
	jmp	ERROR_REPORT_AX
JUMP_DISP_16:	call	CHECK_NO_REGISTERS
	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	je	@@1
	and	byte ptr es:[OPND_RELOC], 0F8h
	or	byte ptr es:[OPND_RELOC], 9
	call	CHECK_CS_ASSUME
	call	OPERAND_FRAME
	test	byte ptr es:[OPND_RELOC], 8
	jne	@@4
@@1:	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@2
	mov	al, byte ptr es:[OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]
	jne	@@3
@@2:	ret
@@3:	mov	ax, 7FFFh
	jmp	ERROR_JUMP_OUT_OF_RANGE
@@4:	call	PLUS_LOCATION
	xor	ax, ax
	add	word ptr es:[OPND_VALUE], 3
	adc	word ptr es:[OPND_VALUE_HIGH], ax
	adc	byte ptr es:[OPND_VALUE_TOP], al
	cmp	word ptr es:[OPND_VALUE_HIGH], ax
	jne	@@5
	cmp	byte ptr es:[OPND_VALUE_TOP], al
	jne	@@5
	ret
@@5:	mov	ax, E_JUMP_OUT_OF_RANGE
	jmp	ERROR_REPORT_AX
; JUMP_DISP_32: a relative jump's 32-bit displacement: a relocatable target is made a
; self-relative fixup (OPND_RELOC kind 1 with bit 3 set; CHECK_CS_ASSUME, OPERAND_FRAME), and when
; the fixup stays (OPND_RELOC bit 3 still set) the location counter plus 5 is added back to the
; value; otherwise the value is left as it is. There is no range check.
JUMP_DISP_32:	call	CHECK_NO_REGISTERS
	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	je	@@1
	and	byte ptr es:[OPND_RELOC], 0F8h
	or	byte ptr es:[OPND_RELOC], 9
	call	CHECK_CS_ASSUME
	call	OPERAND_FRAME
	test	byte ptr es:[OPND_RELOC], 8
	je	@@1
	call	PLUS_LOCATION
	add	word ptr es:[OPND_VALUE], 5
	adc	word ptr es:[OPND_VALUE_HIGH], 0
	adc	byte ptr es:[OPND_VALUE_TOP], 0
@@1:	ret
; CHECK_CS_ASSUME: a code target's frame from CS's ASSUME: the operand ES's OPND_FRAME becomes the
; segment CS is assumed to (no comparison with the target's own segment is made here); when CS's
; value is an undefined symbol it becomes the operand's OPND_SYMBOL (NOTE_UNDEFINED), and when CS
; is assumed to nothing relocatable it is "CS not correctly assumed" (54h); in both cases the
; operand's relocation is dropped.
CHECK_CS_ASSUME:	push	cx
	push	es
	mov	es, word ptr ds:[REG_CS]	; "CS"
	call	SYMBOL_CURRENT_VALUE
	mov	es, ax
	mov	bx, word ptr es:[OPND_SYMBOL]
	and	bx, bx
	je	@@1
	pop	es
	mov	word ptr es:[OPND_SYMBOL], bx
	call	NOTE_UNDEFINED
	pop	cx
	jmp	short @@3
@@1:	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@2
	mov	ax, word ptr es:[OPND_SEGMENT]
	pop	es
	pop	cx
	mov	word ptr es:[OPND_FRAME], ax
	ret
@@2:	pop	es
	mov	cx, E_CS_WRONGLY_ASSUMED
	call	ERROR_REPORT
	pop	cx
@@3:	and	byte ptr es:[OPND_FLAGS], not OPNDF_RELOCATABLE
	xor	ax, ax
	mov	word ptr es:[OPND_FRAME], ax
	mov	word ptr es:[OPND_SEGMENT], ax
	mov	byte ptr es:[OPND_RELOC], al
	ret
; OPERAND_TYPE_SIZE: an operand with no size takes its pending PTR size and type (OPND_PTR_SIZE
; without 80h, OPND_PTR_TYPE, when OPSTF_PTR_TYPE is set, which is cleared; not with MODEF_IDEAL);
; carry when it still has none.
OPERAND_TYPE_SIZE:	cmp	byte ptr es:[OPND_SIZE], TC_NONE
	jne	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	test	byte ptr es:[OPND_STATE], OPSTF_PTR_TYPE
	je	@@1
	and	byte ptr es:[OPND_STATE], not OPSTF_PTR_TYPE
	mov	al, byte ptr es:[OPND_PTR_SIZE]
	and	al, 7Fh
	mov	byte ptr es:[OPND_SIZE], al
	mov	ax, word ptr es:[OPND_PTR_TYPE]
	mov	word ptr es:[OPND_TYPE], ax
	jne	@@2
@@1:	stc
@@2:	ret
; CONSTANT_SIZE: an operand's size, carry when it has none: its own or PTR size
; (OPERAND_TYPE_SIZE), else, outside Ideal mode, for a constant with no register and no undefined
; symbol, one from its value: a doubleword when it needs 32 bits; outside .386 a word when it
; needs 16 bits, and a byte only for a relocatable of OPND_RELOC kind 5 or 6. A value that fits a
; byte otherwise, or (under .386) fits 16 bits, gets no size.
CONSTANT_SIZE:	call	OPERAND_TYPE_SIZE
	jae	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@3
	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	jne	@@3
	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@3
	mov	al, byte ptr es:[OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]
	mov	ah, 3
	jne	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@3
	cmp	al, byte ptr es:[OPND_VALUE+1]
	mov	ah, 2
	jne	@@1
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@3
	mov	ah, 1
	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	cmp	al, 5
	je	@@1
	cmp	al, 6
	jne	@@3
@@1:	mov	byte ptr es:[OPND_SIZE], ah
@@2:	clc
	ret
@@3:	stc
	ret
; MINUS_LOCATION, PLUS_LOCATION: subtract the location counter from the operand's value (or add
; it).
MINUS_LOCATION:	call	CURRENT_LOCATION
	sub	word ptr es:[OPND_VALUE], ax
	sbb	word ptr es:[OPND_VALUE_HIGH], dx
	sbb	byte ptr es:[OPND_VALUE_TOP], 0
	ret
PLUS_LOCATION:	call	CURRENT_LOCATION
	add	word ptr es:[OPND_VALUE], ax
	adc	word ptr es:[OPND_VALUE_HIGH], dx
	adc	byte ptr es:[OPND_VALUE_TOP], 0
	ret
; VALUE_EQUALS_AX: carry clear (and zero flag) when the operand ES is the known constant AX: no
; undefined symbol, not relocatable, OPND_VALUE equal to AX; carry otherwise.
VALUE_EQUALS_AX:	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@1
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	jne	@@1
	cmp	ax, word ptr es:[OPND_VALUE]
	jne	@@1
	ret
@@1:	stc
	ret
; IS_DISP8: carry unless the operand is a known constant that fits a sign-extended byte.
IS_DISP8:	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	RETURN_CARRY
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	jne	RETURN_CARRY
	mov	al, byte ptr es:[OPND_VALUE]
	cbw
	cmp	ah, byte ptr es:[OPND_VALUE+1]
	jne	RETURN_CARRY
	ret
; IS_SIGNED_BYTE: carry clear (and zero flag) when the operand is a known constant that fits a
; sign-extended byte (under .386 its high word checked too); carry otherwise.
IS_SIGNED_BYTE:	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	RETURN_CARRY
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	jne	RETURN_CARRY
	mov	al, byte ptr es:[OPND_VALUE]
	cbw
	cmp	ah, byte ptr es:[OPND_VALUE+1]
	jne	RETURN_CARRY
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@1
	ret
@@1:	cwd
	cmp	dx, word ptr es:[OPND_VALUE_HIGH]
	jne	RETURN_CARRY
	ret
; RETURN_CARRY: return with carry set.
RETURN_CARRY:	stc
	ret
; JUMP_WITHIN_SEGMENT, SHORT_JUMP_REACHES: JUMP_WITHIN_SEGMENT: no carry when a jump to a far
; label (a JMP or CALL, or a LOOP or conditional jump that JUMPS expands) can be made near: with
; SMART (MODEF_SMART; ENC_JMP enters past that test when MODEF_NOQUIRKS is clear), a target
; with no undefined symbol whose frame is the segment CS is assumed to (in Ideal mode: whose frame
; and the current segment have one outermost frame symbol); carry otherwise. SHORT_JUMP_REACHES:
; no carry when a two-byte short jump reaches the target: no undefined symbol, a constant or an
; address (OPND_RELOC kind 1 to 3) in the current segment, whose distance from the location
; counter plus 2 fits a signed byte; carry otherwise, for the near form.
JUMP_WITHIN_SEGMENT:	test	word ptr ds:[MODE_FLAGS], MODEF_SMART
	je	@@1
; JUMP_WITHIN_SEGMENT_ANY: JUMP_WITHIN_SEGMENT past its SMART test (ENC_JMP's entry when
; MODEF_NOQUIRKS is clear).
JUMP_WITHIN_SEGMENT_ANY	equ	$	; equ $, not a label, to keep the @@ scope
	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@1
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@2
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@1
	push	es
	push	cx
	mov	es, word ptr ds:[REG_CS]	; "CS"
	call	SYMBOL_CURRENT_VALUE
	mov	es, ax
	mov	ax, word ptr es:[OPND_SEGMENT]
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	pop	cx
	pop	es
	je	@@1
	mov	dx, ax
	mov	ax, word ptr es:[OPND_FRAME]
	and	ax, ax
	je	@@1
	cmp	ax, dx
	jne	@@1
	ret
@@1:	stc
	ret
@@2:	and	ax, ax
	je	@@1
	mov	dx, ax
	mov	ax, word ptr es:[OPND_FRAME]
	and	ax, ax
	je	@@1
	push	es
	mov	es, ax
	call	OUTERMOST_SEGMENT
	call	SEGMENT_FRAME_SYMBOL
	xchg	ax, dx
	mov	es, ax
	call	OUTERMOST_SEGMENT
	call	SEGMENT_FRAME_SYMBOL
	pop	es
	cmp	ax, dx
	jne	@@1
	ret
SHORT_JUMP_REACHES:	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@4
	test	byte ptr es:[OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@2
	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	cmp	al, 3
	je	@@1
	cmp	al, 2
	je	@@1
	cmp	al, 1
	jne	@@4
@@1:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	cmp	ax, word ptr es:[OPND_SEGMENT]
	jne	@@4
@@2:	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	mov	bx, word ptr es:[OPND_VALUE]
	sub	bx, ax
	mov	ax, bx
	mov	bx, word ptr es:[OPND_VALUE_HIGH]
	sbb	bx, dx
	sub	ax, 2
	sbb	bx, 0
	and	bx, bx
	je	@@3
	cmp	bx, -1
	jne	@@4
@@3:	cmp	ah, bl
	jne	@@4
	xor	bl, al
	and	bl, 80h
	je	@@5
@@4:	stc
@@5:	ret
; SOURCE_IS_IMMEDIATE: ES = the right operand; carry unless it is an immediate: no carry for an
; operand with no register or memory bits (OPNDF_REGISTER+OPNDF_MEMORY clear) and OPND_SIZE bit 7
; clear, with the warning "Constant assumed to mean immediate constant" (E_BRACKETS_IGNORED) when
; OPSTF_BRACKETS and WARNF_PQK are set; no carry also for OPND_SIZE exactly 80h with an undefined
; symbol when the left operand is a memory operand (ES is then the left operand).
SOURCE_IS_IMMEDIATE:	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	al, byte ptr es:[OPND_FLAGS]
	test	al, OPNDF_REGISTER+OPNDF_MEMORY
	jne	@@1
	test	byte ptr es:[OPND_SIZE], TC_TYPED
	je	@@3
	cmp	byte ptr es:[OPND_SIZE], TC_TYPED
	jne	@@1
	cmp	word ptr es:[OPND_SYMBOL], 0
	je	@@1
	mov	es, word ptr ds:[LEFT_OPERAND]
	test	byte ptr es:[OPND_FLAGS], OPNDF_MEMORY
	jne	@@2
@@1:	stc
@@2:	ret
@@3:	test	byte ptr es:[OPND_STATE], OPSTF_BRACKETS
	je	@@2
	test	word ptr ds:[WARNING_FLAGS], WARNF_PQK
	je	@@2
	mov	ax, E_BRACKETS_IGNORED+ERRF_WARNING
	call	ERROR_REPORT_AX
	clc
	ret
; IS_32BIT_OPERAND, OPERAND_ADDRESS_SIZE, IS_32BIT_ADDRESSING, EMIT_ADSIZE: under .386 (MODEF_P386):
; IS_32BIT_OPERAND gives carry when the operand ES is 32-bit (OPSTF_ADDR32 forces 32, bit 0 forces
; 16, else the current segment's USE32); OPERAND_ADDRESS_SIZE gives AL = the bytes of the offset
; plus one when a size prefix is needed: 2 (16-bit in a 16-bit segment), 3 (16-bit in a USE32
; segment), 4 (32-bit in a USE32 segment) or 5 (32-bit in a 16-bit segment), for the lengths of
; jumps (EMIT_RELATIVE_JUMP, LOOP_EMIT, ENC_JCC_BODY); IS_32BIT_ADDRESSING gives carry when the
; operand's addressing is 32-bit; EMIT_ADSIZE emits the address-size prefix it needs. Outside .386
; all are 16-bit.
IS_32BIT_OPERAND:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@1
	ret
@@1:	mov	al, byte ptr es:[OPND_STATE]
	test	al, OPSTF_ADDR32
	jne	@@2
	test	al, OPSTF_ADDR16
	jne	@@3
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@3
	call	SEGMENT_USE32_FLAG
	je	@@3
@@2:	stc
@@3:	ret
OPERAND_ADDRESS_SIZE:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	mov	al, byte ptr es:[OPND_STATE]
	test	al, OPSTF_ADDR32
	jne	@@3
	test	al, OPSTF_ADDR16
	jne	@@4
@@1:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@2
	call	SEGMENT_USE32_FLAG
	je	@@2
	mov	al, 4
	ret
@@2:	mov	al, 2
	ret
@@3:	call	@@1
	cmp	al, 4
	je	@@5
	mov	al, 5
	ret
@@4:	call	@@1
	cmp	al, 2
	je	@@5
	mov	al, 3
@@5:	ret
IS_32BIT_ADDRESSING:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@1
	ret
@@1:	mov	al, byte ptr es:[OPND_STATE]
	and	al, 0Ch
	je	@@2
	test	al, 4
	je	@@4
	test	al, 8
	je	@@5
	mov	al, byte ptr es:[OPND_FLAGS]
	test	al, OPNDF_REGISTER
	je	@@4
	mov	bx, word ptr es:[OPND_BASE]
	sub	bx, word ptr ds:[FIRST_REGISTER_SYMBOL]
	cmp	bx, 3Ch
	ret
@@2:	test	byte ptr es:[OPND_FLAGS], OPNDF_MEMORY
	je	@@3
	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@3
	mov	al, byte ptr es:[OPND_VALUE_TOP]
	cbw
	cmp	word ptr es:[OPND_VALUE_HIGH], ax
	jne	@@4
	ret
@@3:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@5
	call	SEGMENT_USE32_FLAG
	je	@@5
@@4:	stc
@@5:	ret
; SEGMENT_WORD_SIZE: AL = the current segment's word size code (2, or 3 in a USE32 segment).
SEGMENT_WORD_SIZE:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@1
	call	SEGMENT_USE32_FLAG
	je	@@1
	mov	al, 3
	ret
@@1:	mov	al, 2
	ret
; EMIT_ADSIZE: the address-size prefix (67h) when needed: EMIT_ADSIZE_32 or EMIT_ADSIZE_16 by
; IS_32BIT_ADDRESSING.
EMIT_ADSIZE:	call	IS_32BIT_ADDRESSING
	jb	EMIT_ADSIZE_32
; EMIT_ADSIZE_16, EMIT_ADSIZE_32: the address-size prefix (67h) when the address size differs
; from the segment's.
EMIT_ADSIZE_16:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@1
	call	SEGMENT_USE32_FLAG
	je	@@1
	mov	al, 67h
	jmp	EMIT_SIZE_PREFIX_BYTE
@@1:	ret
EMIT_ADSIZE_32:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@1
	call	SEGMENT_USE32_FLAG
	jne	@@2
@@1:	mov	al, 67h
	jmp	EMIT_SIZE_PREFIX_BYTE
@@2:	ret
; a NOP to an even address (inferred: EVEN in Borland's source; here EVEN gives the same byte but
; warns, the segment being byte-aligned)
	db	90h
; EMIT_OPERAND_SIZE: the operand-size prefix (66h) by the operand ES's size: EMIT_OPSIZE_32 or
; EMIT_OPSIZE_16.
EMIT_OPERAND_SIZE:	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_DWORD
	je	EMIT_OPSIZE_32
	cmp	al, TC_WORD
	je	EMIT_OPSIZE_16
	ret
; EMIT_OPSIZE_16, EMIT_OPSIZE_32: the operand-size prefix (66h) when a word (or doubleword) operand
; differs from the segment's size; EMIT_OPERAND_SIZE picks by the operand ES.
EMIT_OPSIZE_16:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@1
	call	SEGMENT_USE32_FLAG
	je	@@1
	mov	al, 66h
	jmp	EMIT_SIZE_PREFIX_BYTE
@@1:	ret
EMIT_OPSIZE_32:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@1
	call	SEGMENT_USE32_FLAG
	je	@@1
	ret
@@1:	mov	al, 66h
	jmp	EMIT_SIZE_PREFIX_BYTE
; EMIT_SEGMENT_PREFIX: the prefixes a memory operand ES needs before its opcode: the segment
; override prefix (SEGMENT_PREFIXES, EMIT_OVERRIDE_BYTE) when CHECK_SEGMENT_OVERRIDE gives a
; register, then the address-size prefix (EMIT_ADSIZE); nothing for an operand that is not memory.
; A CS override on an instruction that writes its destination (DEST_WRITTEN_FLAG) also gives the
; warning "CS override in protected mode" (E_CS_OVERRIDE_PROTECTED_MODE) when that warning
; (WARNF_PRO) and MODEF_PRIVILEGED are on.
EMIT_SEGMENT_PREFIX:	call	CHECK_SEGMENT_OVERRIDE
	jne	@@2
	test	byte ptr es:[OPND_FLAGS], OPNDF_MEMORY
	je	@@1
	jmp	EMIT_ADSIZE
@@1:	ret
@@2:	call	REGISTER_NUMBER
	sub	al, 8
	cmp	al, 1
	je	@@4
@@3:	mov	bx, SEGMENT_PREFIXES
	xlat
	call	EMIT_OVERRIDE_BYTE
	jmp	EMIT_ADSIZE
@@4:	test	word ptr ds:[WARNING_FLAGS], WARNF_PRO
	je	@@3
	cmp	byte ptr ds:[DEST_WRITTEN_FLAG], 0
	je	@@3
	test	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
	je	@@3
	push	cx
	mov	cx, E_CS_OVERRIDE_PROTECTED_MODE+ERRF_WARNING
	call	ERROR_REPORT
	pop	cx
	jmp	@@3
; CHECK_SEGMENT_OVERRIDE: AX = the segment register whose override the memory operand ES needs,
; zero flag clear; AX 0 with zero flag when none is needed (OPERAND_SEGMENT's register is the one
; its base register implies, OPERAND_BASE_SEGMENT); for an operand that is not memory it returns
; at once with zero flag, AX unchanged. "Can't address with currently ASSUMEd segment registers"
; (31h) when no register reaches it, "Can't override ES segment" (3Ch) when the default register
; (DEFAULT_SEGMENT_REG) is ES; AX 0 with zero flag after either.
CHECK_SEGMENT_OVERRIDE:	test	byte ptr es:[OPND_FLAGS], OPNDF_MEMORY
	jne	@@1
	ret
@@1:	call	OPERAND_SEGMENT
	and	ax, ax
	je	@@3
	push	ax
	call	OPERAND_BASE_SEGMENT
	pop	bx
	xchg	ax, bx
	cmp	ax, bx
	je	@@4
	mov	bx, word ptr ds:[DEFAULT_SEGMENT_REG]
	cmp	bx, word ptr ds:[REG_ES]	; "ES"
	je	@@2
	ret
@@2:	mov	ax, E_CANT_OVERRIDE_ES
	call	ERROR_REPORT_AX
	xor	ax, ax
	ret
@@3:	mov	ax, E_NOT_REACHED_BY_ASSUME
	call	ERROR_REPORT_AX
@@4:	xor	ax, ax
	ret
; OPERAND_SEGMENT: AX = the segment register that reaches the memory operand ES, zero flag when
; none (AX 0): its override; else, when its frame is not a segment or group, the one its base
; register implies (OPERAND_BASE_SEGMENT); else by ASSUME: that implied register if its ASSUME
; reaches the operand, then the first 4, or under .386 6, register symbols of SEGMENT_SYMBOLS;
; an ASSUME to an undefined symbol may make the operand refer to it (OPND_SYMBOL,
; LINEF_FORWARD_REF). On the way the operand's relocation is made an offset: OPND_RELOC kind
; 3 becomes kind 1 (then OPERAND_FRAME), kind 2 loses its fixup.
OPERAND_SEGMENT:	push	cx
	mov	bx, word ptr es:[OPND_OVERRIDE]
	and	bx, bx
	je	@@3
	push	es
	mov	es, bx
	call	SYMBOL_CURRENT_VALUE
	mov	es, ax
	cmp	word ptr es:[OPND_SYMBOL], 0
	pop	es
	jne	@@1
	call	SEGREG_REACHES_OPERAND
@@1:	mov	bx, word ptr es:[OPND_OVERRIDE]
	jmp	@@20
@@2:	call	OPERAND_BASE_SEGMENT
	mov	bx, ax
	jmp	@@20
@@3:	mov	ax, word ptr es:[OPND_FRAME]
	and	ax, ax
	je	@@2
	call	IS_EXTERNAL_SYMBOL
	jne	@@2
	call	OPERAND_BASE_SEGMENT
	push	es
	mov	es, ax
	call	SYMBOL_CURRENT_VALUE
	mov	di, ax
	mov	es, ax
	mov	bx, word ptr es:[OPND_SYMBOL]
	pop	es
	and	bx, bx
	jne	@@11
	call	SEGREG_REACHES_OPERAND
	je	@@2
	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@10
	xor	di, di
	mov	cx, 6
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@4
	mov	cx, 4
@@4:	mov	bx, SEGMENT_SYMBOLS
@@5:	mov	ax, word ptr [bx]
	call	IS_REGISTER_SYMBOL
	jne	@@8
	push	bx
	push	cx
	push	di
	push	es
	mov	es, ax
	call	SYMBOL_CURRENT_VALUE
	mov	di, es
	mov	es, ax
	cmp	word ptr es:[OPND_SYMBOL], 0
	pop	es
	jne	@@6
	call	SEGREG_REACHES_OPERAND
	pop	di
	jne	@@7
	pop	cx
	pop	bx
	mov	bx, word ptr [bx]
	jmp	@@20
@@6:	pop	ax
@@7:	pop	cx
	pop	bx
@@8:	add	bx, 2
	loop	@@5
	and	di, di
	je	@@14
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	@@14
	mov	word ptr es:[OPND_SYMBOL], di
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
@@9:	xor	bx, bx
	mov	ax, word ptr ds:[DEFAULT_SEGMENT_REG]
	cmp	ax, word ptr ds:[REG_ES]	; "ES"
	je	@@20
	mov	bx, di
	jmp	short @@20
@@10:	mov	di, word ptr ds:[REG_CS]	; "CS"
	jmp	@@9
@@11:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	@@14
	mov	ax, bx
	xor	bx, bx
	cmp	ax, word ptr es:[OPND_SEGMENT]
	je	@@19
	push	di
	mov	cx, 6
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@12
	mov	cx, 4
@@12:	mov	bx, SEGMENT_SYMBOLS
@@13:	mov	ax, word ptr [bx]
	call	IS_REGISTER_SYMBOL
	jne	@@17
	push	bx
	push	cx
	push	es
	mov	es, ax
	call	SYMBOL_CURRENT_VALUE
	mov	es, ax
	mov	bx, word ptr es:[OPND_SYMBOL]
	pop	es
	and	bx, bx
	jne	@@15
	call	SEGREG_REACHES_OPERAND
	jne	@@16
	pop	cx
	pop	bx
	mov	bx, word ptr [bx]
	pop	di
	jmp	short @@20
@@14:	xor	bx, bx
	jmp	short @@20
@@15:	cmp	bx, word ptr es:[OPND_SEGMENT]
	jne	@@16
	pop	cx
	pop	bx
	mov	bx, word ptr [bx]
	jmp	short @@18
@@16:	pop	cx
	pop	bx
@@17:	add	bx, 2
	loop	@@13
	xor	bx, bx
@@18:	pop	di
@@19:	mov	word ptr es:[OPND_SYMBOL], di
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
@@20:	mov	cx, bx
	mov	al, byte ptr es:[OPND_RELOC]
	and	al, 7
	cmp	al, 3
	je	@@21
	cmp	al, 2
	jne	@@23
@@21:	sub	byte ptr es:[OPND_RELOC], 2
	jne	@@22
	and	byte ptr es:[OPND_FLAGS], not OPNDF_RELOCATABLE
	xor	ax, ax
	mov	word ptr es:[OPND_FRAME], ax
	mov	word ptr es:[OPND_SEGMENT], ax
	mov	ax, cx
	pop	cx
	and	ax, ax
	ret
@@22:	call	OPERAND_FRAME
@@23:	mov	ax, cx
	pop	cx
	and	ax, ax
	ret
; EMIT_IMMEDIATE, EMIT_IMM8, EMIT_IMM16, EMIT_IMM32: the operand's value as an immediate of the
; operand's size (byte, word, doubleword), its fixup noted.
EMIT_IMMEDIATE:	mov	al, byte ptr es:[OPND_SIZE]
	cmp	al, TC_WORD
	je	EMIT_IMM16
	cmp	al, TC_BYTE
	jne	EMIT_IMM32
EMIT_IMM8:	mov	dh, 2
	call	NOTE_FIXUP
	mov	al, byte ptr es:[OPND_VALUE]
	jmp	EMIT_BYTE
; EMIT_ADDRESS_OFFSET: a direct memory operand's offset (MOV's accumulator moffs form, LEA's MOV
; reg,immediate form): 32 bits (EMIT_IMM32) under 32-bit addressing (IS_32BIT_ADDRESSING carry),
; else 16 bits (EMIT_IMM16) when it fits (OPND_VALUE_HIGH the sign of OPND_VALUE_TOP), else
; "Illegal indexing mode" (21h) and nothing emitted.
EMIT_ADDRESS_OFFSET:	call	IS_32BIT_ADDRESSING
	jb	EMIT_IMM32
	mov	al, byte ptr es:[OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]
	je	EMIT_IMM16
	mov	ax, E_ILLEGAL_INDEXING_MODE
	jmp	ERROR_REPORT_AX
EMIT_IMM16:	mov	dh, 2
	call	NOTE_FIXUP
	mov	ax, word ptr es:[OPND_VALUE]
	jmp	EMIT_WORD
EMIT_IMM32:	mov	dh, 4
	call	NOTE_FIXUP
	mov	ax, word ptr es:[OPND_VALUE]
	mov	cx, word ptr es:[OPND_VALUE_HIGH]
	jmp	EMIT_DWORD
; EMIT_FAR_16, EMIT_FAR_32: a far address: offset and segment (16- or 32-bit offset).
EMIT_FAR_16:	mov	dh, 2
	call	NOTE_FIXUP
	mov	ax, word ptr es:[OPND_VALUE]
	mov	cx, word ptr es:[OPND_FIELD_16]
	jmp	EMIT_DWORD
; EMIT_QWORD_ADDRESS, EMIT_PWORD_ADDRESS, EMIT_TBYTE_ADDRESS: an address (its fixup noted) as an 8-,
; 6- or 10-byte value, the rest filled with its sign.
EMIT_QWORD_ADDRESS:	mov	dh, 4
	call	NOTE_FIXUP
	mov	ax, word ptr es:[OPND_VALUE]
	mov	bx, word ptr es:[OPND_VALUE_HIGH]
	mov	dh, byte ptr es:[OPND_VALUE_TOP]
	mov	cx, 8
	jmp	EMIT_LONG_VALUE
EMIT_PWORD_ADDRESS:	mov	dh, 4
	call	NOTE_FIXUP
	mov	ax, word ptr es:[OPND_VALUE]
	mov	bx, word ptr es:[OPND_VALUE_HIGH]
	mov	dh, byte ptr es:[OPND_VALUE_TOP]
	mov	cx, 6
	jmp	EMIT_LONG_VALUE
EMIT_FAR_32:	mov	dh, 4
	call	NOTE_FIXUP
	mov	ax, word ptr es:[OPND_VALUE]
	mov	cx, word ptr es:[OPND_VALUE_HIGH]
	mov	di, word ptr es:[OPND_FIELD_16]
	jmp	EMIT_3WORDS
EMIT_TBYTE_ADDRESS:	mov	dh, 4
	call	NOTE_FIXUP
	mov	ax, word ptr es:[OPND_VALUE]
	mov	bx, word ptr es:[OPND_VALUE_HIGH]
	mov	dh, byte ptr es:[OPND_VALUE_TOP]
	mov	cx, 0Ah
	jmp	EMIT_LONG_VALUE
; EMIT_4_BYTES, EMIT_6_BYTES, EMIT_8_BYTES, EMIT_10_BYTES: EMIT_BYTES for a DD, DF, DQ or DT value.
EMIT_4_BYTES:	mov	cx, 4
	jmp	EMIT_BYTES
EMIT_6_BYTES:	mov	cx, 6
	jmp	EMIT_BYTES
EMIT_8_BYTES:	mov	cx, 8
	jmp	EMIT_BYTES
EMIT_10_BYTES:	mov	cx, 0Ah
	jmp	EMIT_BYTES
; EMIT_MODRM: the ModR/M byte for the operand ES (the reg field, already shifted, in CL), then any
; SIB byte and displacement; a register operand gives mod 11 ("Illegal use of segment register"
; for a segment register), an address mode the processor cannot encode is "Illegal indexing mode".
EMIT_MODRM:	test	byte ptr es:[OPND_FLAGS], OPNDF_MEMORY
	jne	@@4
	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	je	@@2
	mov	ax, word ptr es:[OPND_BASE]
	call	REGISTER_NUMBER
	cmp	al, 8
	jae	@@1
	or	al, cl
	or	al, 0C0h
	jmp	EMIT_BYTE
@@1:	mov	ax, E_ILLEGAL_USE_OF_SEGREG
	jmp	ERROR_REPORT_AX
@@2:	mov	ax, E_NEED_REGISTER
	jmp	ERROR_REPORT_AX
@@3:	mov	ax, E_ILLEGAL_INDEXING_MODE
	jmp	ERROR_REPORT_AX
@@4:	call	IS_32BIT_ADDRESSING
	jae	@@5
	jmp	@@13
@@5:	mov	al, byte ptr es:[OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]
	jne	@@3
	mov	al, byte ptr es:[OPND_FLAGS]
	test	al, OPNDF_REGISTER
	jne	@@7
	mov	al, 6
	or	al, cl
	call	EMIT_BYTE
	mov	dh, 2
	call	NOTE_FIXUP
	mov	ax, word ptr es:[OPND_VALUE]
	jmp	EMIT_WORD
@@6:	mov	al, cl
	or	al, 80h
	call	EMIT_BYTE
	mov	dh, 2
	call	NOTE_FIXUP
	mov	ax, word ptr es:[OPND_VALUE]
	jmp	EMIT_WORD
@@7:	cmp	word ptr es:[OPND_SYMBOL], 0
	jne	@@6
	test	al, 20h
	jne	@@3
	mov	ax, word ptr es:[OPND_BASE]
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	shr	ax, 1
	sub	ax, 1Eh
	jb	@@3
	cmp	al, 8
	jae	@@3
	mov	bx, ADDR_REG_CODES
	xlat
	test	al, 80h
	jne	@@3
	mov	dh, al
	test	byte ptr es:[OPND_FLAGS], OPNDF_INDEX
	je	@@8
	mov	ax, word ptr es:[OPND_INDEX]
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	shr	ax, 1
	sub	ax, 1Eh
	jb	@@12
	cmp	al, 8
	jae	@@12
	mov	bx, ADDR_REG_CODES
	xlat
	test	al, 80h
	jne	@@12
	shl	al, 1
	shl	al, 1
	or	al, dh
	mov	bx, ADDR_RM_CODES
	xlat
	test	al, 80h
	jne	@@12
	mov	dh, al
@@8:	xor	dh, 4
	or	cl, dh
	call	IS_DISP8
	jb	@@6
	mov	ax, word ptr es:[OPND_BASE]
	cmp	ax, word ptr ds:[REG_BP]	; "BP"
	jne	@@9
	test	byte ptr es:[OPND_FLAGS], OPNDF_INDEX
	je	@@10
@@9:	mov	ax, word ptr es:[OPND_VALUE]
	or	ax, word ptr es:[OPND_VALUE_HIGH]
	je	@@11
@@10:	mov	al, cl
	or	al, 40h
	call	EMIT_BYTE
	mov	al, byte ptr es:[OPND_VALUE]
	jmp	EMIT_BYTE
@@11:	mov	al, cl
	jmp	EMIT_BYTE
@@12:	jmp	@@3
@@13:	mov	al, byte ptr es:[OPND_FLAGS]
	test	al, OPNDF_REGISTER
	jne	@@15
	mov	al, 5
	or	al, cl
	call	EMIT_BYTE
@@14:	mov	dh, 4
	call	NOTE_FIXUP
	mov	ax, word ptr es:[OPND_VALUE]
	mov	cx, word ptr es:[OPND_VALUE_HIGH]
	jmp	EMIT_DWORD
@@15:	test	al, 30h
	jne	@@21
	mov	ax, word ptr es:[OPND_BASE]
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	shr	ax, 1
	sub	ax, 8
	jb	@@12
	cmp	al, 8
	jae	@@12
	or	cl, al
	call	IS_SIGNED_BYTE
	jb	@@16
	mov	ax, word ptr es:[OPND_VALUE]
	or	ax, word ptr es:[OPND_VALUE_HIGH]
	je	@@17
	or	cl, 40h
	jmp	short @@17
@@16:	or	cl, 80h
@@17:	mov	al, cl
	and	al, 0C7h
	cmp	al, 5
	jne	@@18
	or	cl, 40h
@@18:	mov	al, cl
	call	EMIT_BYTE
	and	al, 7
	cmp	al, 4
	jne	@@19
	mov	al, 24h
	call	EMIT_BYTE
@@19:	test	cl, 40h
	jne	@@20
	test	cl, 80h
	jne	@@14
	ret
@@20:	mov	al, byte ptr es:[OPND_VALUE]
	jmp	EMIT_BYTE
@@21:	or	cl, 4
	mov	bx, word ptr es:[OPND_SCALE]
	xor	ch, ch
	cmp	bx, 1
	je	@@22
	mov	ch, 40h
	cmp	bx, 2
	je	@@22
	mov	ch, 80h
	cmp	bx, 4
	je	@@22
	mov	ch, 0C0h
	cmp	bx, 8
	jne	@@23
@@22:	test	al, 10h
	jne	@@24
	mov	ax, word ptr es:[OPND_BASE]
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	shr	ax, 1
	sub	ax, 8
	jb	@@23
	cmp	al, 8
	jae	@@23
	cmp	al, 4
	je	@@23
	shl	al, 1
	shl	al, 1
	shl	al, 1
	or	al, 5
	or	ch, al
	mov	al, cl
	call	EMIT_BYTE
	mov	al, ch
	call	EMIT_BYTE
	jmp	@@14
@@23:	jmp	@@3
@@24:	call	IS_SIGNED_BYTE
	jb	@@25
	mov	ax, word ptr es:[OPND_VALUE]
	or	ax, word ptr es:[OPND_VALUE_HIGH]
	je	@@26
	or	cl, 40h
	jmp	short @@26
@@25:	or	cl, 80h
@@26:	mov	ax, word ptr es:[OPND_INDEX]
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	shr	ax, 1
	sub	ax, 8
	jb	@@23
	cmp	al, 8
	jae	@@23
	mov	dl, al
	mov	ax, word ptr es:[OPND_BASE]
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	shr	ax, 1
	sub	ax, 8
	jb	@@23
	cmp	al, 8
	jae	@@23
	test	byte ptr es:[OPND_FLAGS], OPNDF_SCALE
	jne	@@27
	cmp	al, 4
	jne	@@27
	xchg	al, dl
@@27:	or	ch, dl
	cmp	al, 4
	je	@@23
	shl	al, 1
	shl	al, 1
	shl	al, 1
	or	ch, al
	mov	ax, cx
	and	ax, 7C0h
	cmp	ax, 500h
	jne	@@28
	add	cl, 40h
@@28:	mov	al, cl
	call	EMIT_BYTE
	mov	al, ch
	call	EMIT_BYTE
	jmp	@@19
CODE0	ends
	end
