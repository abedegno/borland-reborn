	.286p
	locals
	include	DGROUP.INC
; DGROUP: the variables and tables of TASMX3.ASM this module uses (offsets fixed at link time)
	extrn	ADDR_REG_CODES:abs, ADDR_RM_CODES:abs, ANON_LABEL_COUNTER:abs, ANOTHER_PASS_NEEDED:abs
	extrn	BIT_MASKS_694:abs, BIT_MASKS_6C0:abs, CHAR_CLASSES:abs, COND_DEPTH:abs
	extrn	CURRENT_DATA_LIST:abs, CURRENT_MACRO_BLOCK:abs, CURRENT_PROC:abs, CURRENT_SEGMENT:abs
	extrn	CURRENT_STRUCTURE:abs, DEBUG_TYPE_INDEXES:abs, DEBUG_TYPE_INDEXES_2:abs
	extrn	DEBUG_TYPE_INDEXES_3:abs, DEFAULT_SEGMENT_REG:abs, DEST_WRITTEN_FLAG:abs
	extrn	DIVIDE_OVERFLOW_FLAG:abs, DOT_TYPE_NAME:abs, DUP_STACK:abs, EMITTED_BYTES:abs
	extrn	EMITTED_COUNT:abs, END_NAME:abs, EPILOG_HANDLERS:abs, EPILOG_LOCALS_LINES:abs
	extrn	EPILOG_RET_VALUE:abs, EPILOG_WINDOWS_LINES:abs, ERRORS_HELD_OFF:abs
	extrn	FAR32_PTR_TYPE_CACHE:abs, FAR_PTR_TYPE_CACHE:abs, FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs
	extrn	FIRST_REGISTER_SYMBOL:abs, FIRST_TYPE_SYMBOL:abs, FIXUP_LOCATION_TYPES:abs, FLOAT_POWERS:abs
	extrn	FOR_EACH_SYMBOL_ROUTINE:abs, FPU_SEG_FIXUPS_1:abs, FPU_SEG_FIXUPS_2:abs, HASH_SLOTS_LEFT:abs
	extrn	HASH_SLOT_MASK:abs, HASH_TABLE_SEG:abs, HASH_TABLE_SLOTS:abs, HEAP_SEGMENTS:abs
	extrn	KEPT_OPERAND_LEFT:abs, KEPT_OPERAND_NEXT:abs, KW_CODEPTR:abs, KW_DATAPTR:abs, KW_DB:abs
	extrn	KW_DD:abs, KW_DOT:abs, KW_DW:abs, KW_OFFSET:abs, KW_PROC:abs, LABEL_LOCATION_BP:abs
	extrn	LEFT_OPERAND:abs, LEXER_FLAGS:abs, LEX_CHAR_HANDLERS:abs, LINES_ODD_EPILOG:abs
	extrn	LINE_BUFFER:abs, LINE_FULLY_TOKENIZED:abs, LINE_SCAN_POS:abs, LINE_SOURCE:abs
	extrn	LINE_START_ANON_LABEL:abs, LINE_START_LOCATION:abs, LINE_STATUS_FLAGS:abs, LISTING_FLAGS:abs
	extrn	LIST_FIXUP_MARK:abs, LOCAL_NAME_COUNTER:abs, LOCAL_PREFIX:abs, LOCAL_SCOPE_PROC:abs
	extrn	LOCATION_CHANGED:abs, LOCATION_COUNTER:abs, LOCATION_LISTED:abs, MACRO_ARGS_LENGTH:abs
	extrn	MIDDLE_OPERAND:abs, MODEL_AND_LANGUAGE:abs, MODEL_PROLOG_TYPE:abs, MODE_FLAGS:abs
	extrn	MOV_SPECIAL_OPCODES:abs, NAME_BUFFER:abs, NEAR32_PTR_TYPE_CACHE:abs, NEAR_PTR_TYPE_CACHE:abs
	extrn	NUMBER_BUFFER:abs, NUMBER_NEGATIVE:abs, OLD_DIVIDE_VECTOR:abs, OPERAND_BLOCK_LIST:abs
	extrn	OPERAND_POOL_LEFT:abs, OPERAND_POOL_NEXT:abs, OPERAND_TEXT_HANDLERS:abs, OPTION_FLAGS:abs
	extrn	PASSES_LEFT:abs, PASS_BLOCK_NEXT:abs, PASS_BLOCK_PARAS_LEFT:abs, PASS_EXPECTED_LOCATION:abs
	extrn	PASS_FLAGS:abs, PASS_LAST_STATE_ENTRY:abs, PASS_LINE_ROUTINE:abs, PASS_LIST_HEAD:abs
	extrn	PASS_STATE_LINE:abs, PASS_STOP_ROUTINE:abs, PASS_TAIL_LINK:abs, POWERS_OF_16:abs
	extrn	POWERS_OF_TEN:abs, PREFIX_EMITTED:abs, PROCBEGIN_NAME:abs, PROCEND_NAME:abs
	extrn	PROC_ARG_SIZE:abs, PROC_LANGUAGE_FLAGS:abs, PROC_LOCAL_SIZE:abs, PROC_STACK:abs
	extrn	PROLOG_ENTERW_VALUE:abs, PROLOG_FRAME_LINES:abs, PROLOG_HANDLERS:abs
	extrn	PROLOG_INC_BP_LINES:abs, PROLOG_SUB_SP_VALUE:abs, PROLOG_WINDOWS_LINES:abs
	extrn	RADIX_AND_STACK_FLAGS:abs, REAL_POS_POWERS:abs, REGISTER_NAMES:abs, REGISTER_SYMBOLS:abs
	extrn	RIGHT_OPERAND:abs, SCOPE_START_LINE:abs, SCOPE_START_SOURCE:abs, SEGMENT_PREFIXES:abs
	extrn	SEGMENT_STACK:abs, SEGREG_AND_FPU_NAMES:abs, SIGNIFICANT_LENGTH:abs
	extrn	SIGNIFICANT_NAME_END:abs, SIMPLIFIED_SEG_DEPTH:abs, SOURCE_LINE_NUMBER:abs
	extrn	STARTUP_DS_LINES:abs, STARTUP_LABEL_LINES:abs, STARTUP_NAME:abs, STARTUP_SS_286_LINES:abs
	extrn	STARTUP_SS_LINES:abs, STARTUP_TINY_LINES:abs, START_LIST_FLAGS:abs
	extrn	START_PROCESSOR_FLAGS:abs, START_WARNING_FLAGS:abs, STRUCTURE_STACK:abs, STRUC_IS_UNION:abs
	extrn	STRUC_MAX_MEMBER_SIZE:abs, SUBST_FIND_ROUTINE:abs, SUBST_TEXT_ROUTINE:abs, SYMBOL_ADD:abs
	extrn	SYMBOL_CALL:abs, SYMBOL_CMP:abs, SYMBOL_DATA_POOL_LEFT:abs, SYMBOL_DATA_POOL_NEXT:abs
	extrn	SYMBOL_JMP:abs, SYMBOL_MOV:abs, SYMBOL_POOL_LEFT:abs, SYMBOL_POOL_NEXT:abs, SYMBOL_POP:abs
	extrn	SYMBOL_PUSH:abs, SYMBOL_SUB:abs, SYM_AT_AT:abs, SYM_AT_B:abs, SYM_AT_F:abs
	extrn	TERM_KIND_HANDLERS:abs, TITLE_LENGTH:abs, TOKENS_END:abs, TOKEN_TABLE:abs
	extrn	TRIAL_PARSE_ACTIVE:abs, TRIAL_PARSE_SP:abs, TXT_END_STARTUP:abs, TXT_ENTERW:abs
	extrn	TXT_LEAVEW:abs, TXT_MOV_SP_BP:abs, TXT_POP:abs, TXT_POP_BP:abs, TXT_PUSH:abs, TXT_RET:abs
	extrn	TXT_SUB_SP:abs, TYPE_NAMES:abs, TYPE_NAME_VALUES:abs, TYPE_SIZE_TABLE:abs
	extrn	UNION_START_LOCATION:abs, USES_COUNT:abs, USES_REGISTERS:abs, WARNING_FLAGS:abs
	public	WRITE_OUT_LINE_NEAR
	public	FAR_HEAP_INIT
	public	FAR_ASSEMBLE_INIT
	public	FAR_ASSEMBLE
	public	FAR_ADD_INCLUDE_PATH
	public	FAR_ASSEMBLE_LINE
	public	FAR_ASSEMBLE_DONE
	public	FAR_FREE_ALL_POOLS
	public	FAR_SYMBOL_NAME
	public	FAR_SYMBOL_NAME_TEXT
	public	FAR_SYMBOL_KIND
	public	FAR_LABEL_LOCATION
	public	FAR_LABEL_DEFINED_HERE
	public	FAR_SYMBOL_CURRENT_VALUE
	public	FAR_LOAD_EQUATE_VALUE
	public	FAR_TEXT_MACRO_VALUE
	public	FAR_ALIAS_TARGET
	public	FAR_SEGMENT_FIELDS
	public	FAR_SEGMENT_LOCATION
	public	FAR_FOR_EACH_STRUC_MEMBER
	public	FAR_FOR_EACH_RECORD_FIELD
	public	FAR_FOR_EACH_SYMBOL
	public	FAR_WRITE_OPERAND_TEXT
	public	FAR_RESET_OPERANDS
	public	TYPE_SIZE
	public	SYMBOL_LENGTH
	public	MARK_PUBLIC
	public	MARK_REFERENCED
	public	FOR_EACH_PUBLIC
	public	FOR_EACH_REFERENCED
	public	RESET_DATA_CHAINS
	public	END_PASS_DATA_CHAINS
	public	FIND_SYMBOL_OR_NUMBER
	public	ADD_SYMBOL_KIND_0B
	public	FIND_OR_ADD_SYMBOL
	public	LOAD_KEYWORDS
	public	FIND_KEYWORDS
	public	SYMBOL_NAME
	public	SYMBOL_KIND
	public	DEBUG_TYPE
	public	DEBUG_NEAR_PTR_TYPE
	public	DEBUG_FAR_PTR_TYPE
	public	DEBUG_NEAR32_PTR_TYPE
	public	DEBUG_FAR32_PTR_TYPE
	public	NOTE_UNDEFINED_REF
	public	NOT_A_NAME
	public	NOT_A_NAME_2
	public	NAME_SYMBOL
	public	GLOBAL_WAS_USED
	public	SEGMENT_USED
	public	SEGMENT_BYTE_ALIGNED
	public	SEGMENT_WORD_ALIGNED
	public	SEGMENT_DWORD_ALIGNED
	public	SEGMENT_PARA_ALIGNED
	public	IS_EXTERNAL_SYMBOL
	public	SEGMENT_USE32_FLAG
	public	IS_SEGMENT
	public	IS_ADDRESS_SYMBOL
	public	IS_DEFINED_BODY
	public	IS_SCOPED_SYMBOL
	public	SYMBOL_REDEFINABLE
	public	IS_REGISTER_SYMBOL
	public	IS_RECORD
	public	IS_TEXT_OR_ALIAS
	public	IS_TEXT_MACRO
	public	IS_RECORD_OR_STRUC
	public	IS_MACRO_WITH_BODY
	public	MAKE_GLOBAL
	public	CHECK_MACRO_NAME
	public	NEW_REPEAT_BLOCK
	public	FREE_PARAGRAPH
	public	DEFINE_MACRO_SYMBOL
	public	DEFINE_MACRO_SYMBOL_2
	public	ADD_MACRO_ARG
	public	ADD_MACRO_LOCAL
	public	MACRO_STORE_LINE
	public	CHECK_STRUC_MEMBER_NAME
	public	DEFINE_STRUC_MEMBER
	public	CHECK_FIELD_NAME
	public	DEFINE_RECORD_FIELD_2
	public	CHECK_RECORD_NAME
	public	DEFINE_RECORD_SYMBOL_2
	public	SET_RECORD_WIDTH
	public	RECORD_DEFAULT_VALUE
	public	RECORD_TYPE_INFO
	public	CHECK_STRUC_NAME
	public	STRUC_TYPE_ITEM
	public	STRUC_DATA_ITEM
	public	ADD_RECORD_FIELD
	public	ADD_STRUC_MEMBER
	public	CHECK_FIELD_NAME_KIND
	public	NEW_RECORD_FIELD
	public	CHECK_LABEL_NAME
	public	DEFINE_COMM_SYMBOL
	public	DEFINE_EXTRN_LABEL
	public	DEFINE_HERE
	public	SET_SYMBOL_SIZE_LENGTH
	public	LABEL_LOCATION
	public	CHECK_GROUP_NAME
	public	DEFINE_GROUP_SYMBOL
	public	CHECK_SEGMENT_NAME
	public	DEFINE_SEGMENT
	public	ADD_TO_GROUP
	public	SEGMENT_FRAME_SYMBOL
	public	OUTERMOST_SEGMENT
	public	SEGMENT_FIELDS
	public	CHECK_EXTERN_NAME
	public	DEFINE_EXTERN_SYMBOL
	public	CHECK_ALIAS_NAME
	public	DEFINE_EQU
	public	CHECK_TEXT_NAME
	public	STORE_TEXT_MACRO
	public	DEFINE_TEXT_SYMBOL
	public	SYMBOL_CURRENT_VALUE
	public	TOKENS_RESET
	public	MAKE_NUMBERED_NAME
	public	REST_OF_LINE
	public	COMMENT_DELIMITER
	public	TEXT_ARGUMENT
	public	FILE_NAME_TEXT
	public	TOKEN_POSITION
	public	NEXT_TOKEN_RAW_8
	public	NEXT_TOKEN_RAW
	public	NEXT_TOKEN_4
	public	DECORATE_PUBLIC_NAME
	public	RESTART_LINE
	public	START_MACRO_BODY
	public	EXPAND_PCT_LINE
	public	EXPAND_REPT
	public	PARSE_IRP
	public	PARSE_IRPC
	public	EXPAND_IRP
	public	EXPAND_IRPC
	public	SET_SOURCE_LINE
	public	READ_SOURCE_LINE
	public	SKIP_REST_OF_LINE
	public	NEXT_TOKEN
	public	FAR_CHECK_OPEN_BLOCKS
	public	FAR_NOTE_DEPENDENCY
	public	FAR_SYMBOL_NAME_2
	public	ERROR_REPORT
	public	FAR_MUL_32_RESULT
	public	STRUCTURE_SIZE
	public	FOR_EACH_MEMBER
	public	FAR_MUL_32_RESULT_2
	public	PASS_STATE_INIT
	public	FREE_PENDING_LISTS
	public	CHECK_OPEN_BLOCKS
	public	NOTE_DATA_DEBUG
	public	NOTE_MLABEL_DEFINED
	public	NOTE_LABEL_DEFINED
	public	NOTE_FRAME_ITEM_DEFINED
	public	XREF_DEF_IF_LISTING
	public	XREF_NOTE_USE
	public	NOTE_ARRAY_TYPE
	public	LIST_EQUATE_2
	public	CLEAR_EMITTED
	public	CURRENT_LOCATION
	public	FLUSH_EMITTED
	public	INIT_COPY_VALUE
	public	NOTE_ADDRESS_FIXUP
	public	NOTE_EMULATOR_FIXUP
	public	NOTE_FIXUP_KIND
	public	NEW_DATA_HERE
	public	PUSH_STRUCTURE
	public	FINISH_STRUCTURE
	public	END_DATA_STRUCTURE
	public	NOTE_DOSSEG
	public	NOTE_INCLUDELIB
	public	QDEBUG_DATA_FIXUP
	public	QDEBUG_DATA_ENTRY
	public	NOTE_QDEBUG_SYMBOL
	public	NOTE_QDEBUG_LINE
	public	NOTE_DUP_START
	public	NOTE_DUP_END
	public	OPEN_PROCEDURE
	public	SET_LOCAL_SCOPE_PROC
	public	CLOSE_PROCEDURE
	public	END_LOCAL_SCOPE
	public	NOTE_MODULE
	public	SET_LOCATION
	public	SWITCH_SEGMENT
	public	CLOSE_SEGMENT
	public	EMIT_OVERRIDE_BYTE
	public	EMIT_PREFIX_BYTE
	public	EMIT_SIZE_PREFIX_BYTE
	public	EMIT_BYTE
	public	EMIT_WORD
	public	EMIT_DWORD
	public	EMIT_3WORDS
	public	EMIT_BYTES
	public	EMIT_LONG_VALUE
	public	RESERVE_BYTES
	public	PASS_LIST_INIT
	public	RECLAIM_PASS_BLOCK
	public	PASS_NOTE_LINE
	public	PASS_REPLAY_LIST
	public	PASS_RUN
	public	PASS_RUN_2
	public	HOOK_DIVIDE
	public	UNHOOK_DIVIDE
	public	NUMBER_VALUE_BUFFER
	public	NUMBER_VALUE
	public	APPEND_STRING
	public	MUL_CHECKED
	public	MUL_32_RESULT
	public	PUT_HEX_WORD
	public	COPY_SYMBOL_NAME
	public	COPY_STRING_2
	public	OPERANDS_INIT
	public	REGISTERS_INIT
	public	FREE_KEPT_OPERANDS
	public	RESET_OPERANDS
	public	DEFAULT_SEG_ES
	public	DEFAULT_SEG_DS
	public	NEW_OPERAND
	public	NEW_MEMORY_OPERAND
	public	NEW_OPERAND_AX_DX
	public	REGISTER_INDEX
	public	RESOLVE_REGISTER_OPERAND
	public	CHECK_UNDEFINED_OPERAND
	public	EVAL_TYPE
	public	OPERAND_MARK_BRACKETED
	public	OPERAND_RESOLVE
	public	OPERAND_RESOLVE_2
	public	CONVERT_TO_MEMORY
	public	MAKE_MEMORY_OPERAND
	public	OPERAND_SMALL
	public	OPERAND_LARGE
	public	OPERAND_MAKE_TYPE
	public	OPERAND_MEMBER_ACCESS
	public	OPERAND_PTR_MASM
	public	OPERAND_PTR_MEMORY
	public	OPERAND_TYPE_HIGH
	public	OPERAND_TYPE_LOW
	public	TYPE_PROC
	public	OPERAND_STRUC_TYPE
	public	OPERAND_SIZED_TYPE
	public	OPERAND_UNDEFINED_TYPE
	public	OPERAND_DOT_MEMBER
	public	TRIAL_FAIL_OR_COLON
	public	EVAL_SYMTYPE
	public	EVAL_DOT_TYPE
	public	EXPR_OR
	public	EXPR_XOR
	public	EXPR_AND
	public	EXPR_NOT
	public	EXPR_EQ
	public	EXPR_NE
	public	EXPR_LT
	public	EXPR_LE
	public	EXPR_GT
	public	EXPR_GE
	public	EXPR_ADD
	public	EXPR_SUB
	public	EXPR_MUL
	public	EXPR_DIV
	public	EXPR_MOD
	public	EXPR_SHR
	public	EXPR_SHL
	public	NEGATE_OPERAND
	public	HIGH_OPERAND
	public	HIGH_BODY
	public	LOW_OPERAND
	public	LOW_BODY
	public	EVAL_OFFSET
	public	OFFSET_OPERAND
	public	OPERAND_VALUE_FORM
	public	SEG_OPERAND
	public	EVAL_SEG
	public	EVAL_SIZE
	public	EVAL_LENGTH
	public	EVAL_MASK
	public	EVAL_WIDTH
	public	THIS_TYPE
	public	TERM_DOLLAR
	public	TERM_LOCATION
	public	TERM_SYMBOL
	public	CHECK_POINTER_KIND
	public	OPERAND_AS_POINTER
	public	NOTE_UNDEFINED
	public	PUSH_ARGUMENT_SIZE
	public	ASSUME_NOTHING_FS_GS
	public	ASSUME_NOTHING_ALL
	public	EMIT_PROLOG
	public	EMIT_EPILOG
	public	EMIT_STARTUP
	public	EMIT_STARTUP_END
	public	MAKE_PUBLICDLL
	public	MAKE_PUBLIC
	public	FRAME_ITEM_OPERAND
	public	NUMBER_EQUALS_VALUE
	public	EQUALS_VALUE
	public	NUMERIC_EQU_VALUE
	public	ASSUME_ITEM_VALUE
	public	END_START_ADDRESS
	public	NO_START_ADDRESS
	public	ORG_ADDRESS
	public	OPERAND_VALUE
	public	OPERAND_COUNT
	public	TYPE_OPERAND
	public	DATA_ITEM_DB
	public	EMIT_OPCODE
	public	EMIT_FWAIT
	public	FPU_TBYTE_OPERAND
	public	FPU_MEMORY_OPERAND
	public	FPU_MEMORY_NOWAIT
	public	ENC_FNSTSW
	public	ENC_FSTSW
	public	FPU_WORD_OPERAND
	public	FPU_WORD_NOWAIT
	public	FPU_REAL_OPERAND
	public	FPU_LOAD_STORE_REAL
	public	FPU_INTEGER_LOAD_STORE
	public	DATA_ITEM_DD
	public	DATA_ITEM_DF
	public	DATA_ITEM_DQ
	public	DATA_ITEM_DT
	public	DATA_ITEM_DW
	public	EPILOG_NORMAL
	public	EPILOG_ODDFAR
	public	EPILOG_ODDNEAR
	public	EPILOG_WINDOWS
	public	LEX_BACKSLASH
	public	LEX_DOT
	public	LEX_END_OF_LINE
	public	LEX_LETTER_A
	public	LEX_LETTER_B
	public	LEX_LETTER_C
	public	LEX_LETTER_D
	public	LEX_LETTER_E
	public	LEX_LETTER_J
	public	LEX_LETTER_M
	public	LEX_LETTER_P
	public	LEX_LETTER_S
	public	LEX_NAME
	public	LEX_NEXT
	public	LEX_NUMBER
	public	LEX_PUNCTUATION
	public	LEX_STRING
	public	LEX_UPPER_A
	public	LEX_UPPER_B
	public	LEX_UPPER_C
	public	LEX_UPPER_D
	public	LEX_UPPER_E
	public	LEX_UPPER_J
	public	LEX_UPPER_M
	public	LEX_UPPER_P
	public	LEX_UPPER_S
	public	PROLOG_NORMAL
	public	PROLOG_ODDFAR
	public	PROLOG_ODDNEAR
	public	PROLOG_WINDOWS
	public	QDEBUG_B
	public	QDEBUG_E
	public	RESERVE_1
	public	RESERVE_10
	public	RESERVE_2
	public	RESERVE_4
	public	RESERVE_6
	public	RESERVE_8
	public	TERM_DIGIT_NAME
	public	TERM_EQUALS_VALUE
	public	TERM_EQU_VALUE
	public	TERM_EXTERNAL
	public	TERM_NEAR_LABEL
	public	TERM_RECORD
	public	TERM_RECORD_FIELD
	public	TERM_REGISTER_KIND
	public	TERM_SEGMENT_NAME
	public	TERM_SEGMENT_OR_GROUP
	public	TERM_STRUCTURE
	public	TERM_STRUC_MEMBER
	public	TERM_UNDEFINED
	public	TYPE_BYTE
	public	TYPE_CODEPTR
	public	TYPE_DATAPTR
	public	TYPE_DWORD
	public	TYPE_FAR
	public	TYPE_NEAR
	public	TYPE_PWORD
	public	TYPE_QWORD
	public	TYPE_SHORT
	public	TYPE_TBYTE
	public	TYPE_UNKNOWN
	public	TYPE_WORD
	public	WRITE_NAME_PLUS_OFFSET
	public	WRITE_OFFSET_OPERAND
	public	WRITE_SEGMENT_OPERAND
	public	BYTE_VALUE
	public	NEED_REGISTER
	public	CHECK_NO_REGISTERS
	public	CHECK_NO_REGISTERS_2
	public	CHECK_OPERAND_SIZE
	public	DWORD_ADDRESS_VALUE
	public	EMIT_10_BYTES
	public	EMIT_4_BYTES
	public	EMIT_6_BYTES
	public	EMIT_8_BYTES
	public	EMIT_CH_CL
	public	EMIT_FAR_16
	public	EMIT_FAR_32
	public	EMIT_FPU_OPCODE
	public	EMIT_FPU_SIZED
	public	EMIT_FWAIT_IF
	public	EMIT_IMM16
	public	EMIT_IMM32
	public	EMIT_IMM8
	public	EMIT_OPCODES_CL_CH
	public	EMIT_OPCODE_CH
	public	EMIT_OPCODE_CL
	public	EMIT_PWORD_ADDRESS
	public	EMIT_QWORD_ADDRESS
	public	EMIT_TBYTE_ADDRESS
	public	ENC_386_NO_OPERANDS_BODY
	public	ENC_ARITHMETIC_BODY
	public	ENC_ASCII_ADJUST_BODY
	public	ENC_BIT_SCAN_BODY
	public	ENC_BIT_TEST_BODY
	public	ENC_BOUND
	public	ENC_BSWAP
	public	ENC_CALL
	public	ENC_DESCRIPTOR_TABLE_BODY
	public	ENC_DOUBLE_SHIFT_BODY_2
	public	ENC_ENTER
	public	ENC_ENTERD
	public	ENC_ENTERW
	public	ENC_ESC
	public	ENC_EXCHANGE_ADD_BODY
	public	ENC_FPU_POP_BODY
	public	ENC_INC_DEC_BODY
	public	ENC_INS
	public	ENC_INT
	public	ENC_INVLPG
	public	ENC_IN_OUT
	public	ENC_JCC_BODY
	public	ENC_JMP
	public	ENC_LEA
	public	ENC_LOAD_ACCESS_BODY
	public	ENC_LOAD_FAR_386_BODY
	public	ENC_LOAD_FAR_BODY
	public	ENC_LOOP_16_BODY
	public	ENC_LOOP_32_BODY
	public	ENC_LOOP_BODY
	public	ENC_MOV
	public	ENC_MOVE_EXTEND_BODY
	public	ENC_MOVS
	public	ENC_NO_OPERANDS_W_BODY
	public	ENC_ONE_OPERAND_BODY
	public	ENC_POP
	public	ENC_PREFIX_BODY
	public	ENC_PUSH
	public	ENC_SEGMENT_PREFIX_BODY
	public	ENC_SETCC_BODY
	public	ENC_STRING_LOAD_BODY
	public	ENC_SYSTEM_SEGMENT_BODY_2
	public	ENC_TEST
	public	ENC_XCHG
	public	ENC_XLAT_OPERAND
	public	ERROR_CANT_EMULATE
	public	ERROR_IMMEDIATE
	public	ERROR_NOT_SCALAR
	public	FPU_INTEGER_OPERAND
	public	FPU_NO_OPERANDS_BODY
	public	FPU_ONE_OPERAND
	public	FPU_TWO_OPERANDS
	public	INS_ARPL_BODY
	public	INS_IMUL_2_OPERANDS
	public	INS_IMUL_3_OPERANDS
	public	IS_32BIT_ADDRESSING
	public	IS_32BIT_OPERAND
	public	NEED_ABSOLUTE
	public	NEED_INTEGER_SIZE
	public	NEED_POINTER
	public	NEED_POINTER_SIZE
	public	NEED_REAL_OR_TBYTE
	public	NEED_REAL_SIZE
	public	OPERAND_BASE_SEGMENT
	public	PUSH_OPERAND_SIZE
	public	RET_OPERAND
	public	ENC_SHIFT_ROTATE_BODY
	public	SAME_SIZE_IF_KNOWN
	public	FAR16_OFFSET_VALUE
	public	SIZE_TBYTE
	public	SIZE_WORD
	public	START_ONE_OPERAND
	public	START_OPERAND_ONLY
	public	WARN_NEEDS_BRACKETS
	public	WORD_ADDRESS_VALUE
	public	WORD_VALUE
	public	SYMTAB_VALUE_LINE_NEAR
	public	SYMTAB_FIELD_LINE_NEAR
	public	XREF_NOTE_NAME_NEAR
	public	NEXT_TOKEN_RAW_2
	extrn	EMULATOR_FIXUP:near
	extrn	SIZE_FROM_TYPE:near
	extrn	OPERAND_FRAME:near
	extrn	ERROR_CLEAR_REGISTERS:near
	extrn	ERROR_REPORT_CLEAR:near
	extrn	CHECK_UNSIGNED_16:near
	extrn	CHECK_SIGNED_16:near
	extrn	CHECK_RANGE_32:near
	extrn	VALUE_ERROR:near
	extrn	CHECK_VALUE_SIGN:near
	extrn	RESOLVE_OPERAND:near
	extrn	PARSE_OPERAND:near
	extrn	RECORD_INIT_VALUE:near
	extrn	ASSEMBLE_INIT:near
	extrn	ASSEMBLE_DONE:near
	extrn	ASSEMBLE:near
	extrn	ADD_INCLUDE_PATH_DX:near
	extrn	ASSEMBLE_LINE:near
	extrn	FREE_ALL_POOLS:near
	extrn	SELECT_DISPATCHER:near
	extrn	EMIT_PENDING_PROLOG:near
	extrn	HEAP_INIT:far
	extrn	ALLOC_BLOCK:far
	extrn	FREE_BLOCK:far
	extrn	HANDLE_ADDRESS:far
	extrn	ADDRESS_HANDLE:far
	extrn	ALLOC_HANDLE:far
	extrn	FREE_HANDLE:far
	extrn	SMALL_HANDLE_ADDRESS:far
	extrn	SMALL_ADDRESS_HANDLE:far
	extrn	LIST_TEXT:far
	extrn	LIST_LOCATION:far
	extrn	UNLIST_LINE_ALWAYS:far
	extrn	LIST_HEX_WITH_SUFFIX:far
	extrn	LIST_RESERVED_BYTES:far
	extrn	LIST_SEGMENT_PREFIX:far
	extrn	LIST_SIZE_PREFIX:far
	extrn	LIST_REP_PREFIX:far
	extrn	PUT_CHAR_3910:far
	extrn	LIST_CODE_TEXT:far
	extrn	LIST_NUMBER:far
	extrn	LIST_DUP_COUNT:far
	extrn	LIST_CLOSE_PAREN:far
	extrn	FAR_XREF_NOTE_DEF:far
	extrn	FAR_XREF_NOTE_USE:far
	extrn	XREF_NOTE_NAME:far
	extrn	SYMTAB_VALUE_LINE:far
	extrn	SYMTAB_FIELD_LINE:far
	extrn	PUSH_SOURCE:far
	extrn	QUEUE_TEXT_LINE:far
	extrn	START_QUEUED_TEXT:far
	extrn	FAR_READ_CURRENT_LINE:far
	extrn	FAR_READ_SOURCE_LINE:far
	extrn	SOURCE_FILE_LINE:far
	extrn	FAR_SET_SOURCE:far
	extrn	COMPARE_SOURCE_POSITIONS:far
	extrn	ERROR_REPORT_FAR:far
	extrn	NEW_OBJ_RECORD_FIELD:far
	extrn	NEW_OBJ_STRUC_MEMBER:far
	extrn	NEW_OBJ_STRUC_TYPE:far
	extrn	NEW_OBJ_UNION_TYPE:far
	extrn	STREAM_NOTE_LINE:far
	extrn	DEBUG_ENTRY_COMMENT:far
	extrn	DEBUG_ENTRY_LOCALS:far
	extrn	DEBUG_ENTRY_LOCALS_2:far
	extrn	DEBUG_ENTRY_LOCALS_3:far
	extrn	DEBUG_ENTRY_BEGIN_SCOPE:far
	extrn	DEBUG_ENTRY_END_SCOPE:far
	extrn	DEBUG_ENTRY_COMMENT_END:far
	extrn	STREAM_NOTE_QDEBUG_LINE:far
	extrn	NEW_OBJ_DOSSEG:far
	extrn	NEW_OBJ_INCLUDELIB:far
	extrn	NEW_OBJ_DEPENDENCY:far
	extrn	NEW_OBJ_MODULE:far
	extrn	NEW_OBJ_GROUP:far
	extrn	NEW_OBJ_SEGMENT:far
	extrn	NEW_OBJ_EXTERN:far
	extrn	NEW_OBJ_COMM:far
	extrn	NEW_OBJ_PUBLIC:far
	extrn	NEW_OBJ_PUBLIC_REF:far
	extrn	NEW_OBJ_PUBLICDLL:far
	extrn	NEW_OBJ_LOCALS:far
	extrn	NEW_OBJ_LOCALS_2:far
	extrn	NEW_OBJ_LOCALS_3:far
	extrn	NEW_OBJ_MODEND:far
	extrn	SEGMENT_MOVE_TO:far
	extrn	SEGMENT_ORG_ENTRY:far
	extrn	NEW_DUP_ENTRY:far
	extrn	NEW_DATA_ENTRY:far
	extrn	NEW_OBJ_ARRAY_TYPE:far
	extrn	NEW_OBJ_NEAR_PTR_TYPE:far
	extrn	NEW_OBJ_FAR_PTR_TYPE:far
	extrn	NEW_OBJ_NEAR32_PTR_TYPE:far
	extrn	NEW_OBJ_FAR32_PTR_TYPE:far
	extrn	NEW_TYPE_INDEXES:far
	extrn	RESERVE_ENTRY:far
	extrn	STORE_DATA_BYTES:far
	extrn	TRIM_PENDING_DATA:far
	extrn	NOTE_DATA_FIXUP:far
	extrn	GROUP_ADD_SEGMENT:far
	extrn	FAR_FREE_OBJ_CHILDREN:far
	extrn	WRITE_OUT_LINE:far
	extrn	SEG5_START:byte
	extrn	NOTE_FIXUP:near
	extrn	SEGREG_REACHES_OPERAND:near

SEG1	segment para public 'CODE'
	assume	cs:SEG1

; WRITE_OUT_LINE_NEAR: a near entry for WRITE_OUT_LINE.
WRITE_OUT_LINE_NEAR:	call	far ptr WRITE_OUT_LINE	;@00000
	ret	;@00005

; FAR_HEAP_INIT, FAR_ASSEMBLE, FAR_ADD_INCLUDE_PATH, FAR_ASSEMBLE_LINE: far entries for SEG4's start-up
; code (each keeps the stack at [FATAL_EXIT_SP] for a fatal error's return).
FAR_HEAP_INIT:	mov	word ptr ds:[FATAL_EXIT_SP], sp	;@00006
	call	far ptr HEAP_INIT	;@0000A
	clc	;@0000F
	retf	;@00010

; FAR_ASSEMBLE_INIT: a far entry to ASSEMBLE_INIT, the stack noted first ([FATAL_EXIT_SP]) for a
; fatal exit.
FAR_ASSEMBLE_INIT:	mov	word ptr ds:[FATAL_EXIT_SP], sp	;@00011
	call	ASSEMBLE_INIT	;@00015
	clc	;@00018
	retf	;@00019
FAR_ASSEMBLE:	mov	word ptr ds:[FATAL_EXIT_SP], sp	;@0001A
	call	ASSEMBLE	;@0001E
	clc	;@00021
	retf	;@00022
FAR_ADD_INCLUDE_PATH:	mov	word ptr ds:[FATAL_EXIT_SP], sp	;@00023
	call	ADD_INCLUDE_PATH_DX	;@00027
	clc	;@0002A
	retf	;@0002B
FAR_ASSEMBLE_LINE:	mov	word ptr ds:[FATAL_EXIT_SP], sp	;@0002C
	call	ASSEMBLE_LINE	;@00030
	clc	;@00033
	retf	;@00034

; FAR_ASSEMBLE_DONE: a far entry (call and RETF) to ASSEMBLE_DONE.
FAR_ASSEMBLE_DONE:	call	ASSEMBLE_DONE	;@00035
	retf	;@00038

; FAR_FREE_ALL_POOLS: a far entry (call and RETF) to FREE_ALL_POOLS.
FAR_FREE_ALL_POOLS:	call	FREE_ALL_POOLS	;@00039
	retf	;@0003C
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)	;@0003D

; FAR_SYMBOL_NAME, FAR_FOR_EACH_SYMBOL, FAR_RESET_OPERANDS: far entries (call and RETF) for the
; listing code; the far entries at 0003Eh-0007Eh are all of this kind.
FAR_SYMBOL_NAME:	call	SYMBOL_NAME	;@0003E
	retf	;@00041

; FAR_SYMBOL_NAME_TEXT, FAR_SYMBOL_KIND, FAR_SEGMENT_FIELDS: far entries for the listing code.
FAR_SYMBOL_NAME_TEXT:	call	SYMBOL_NAME_TEXT	;@00042
	retf	;@00045
FAR_SYMBOL_KIND:	call	SYMBOL_KIND	;@00046
	retf	;@00049

; FAR_LABEL_LOCATION, FAR_LABEL_DEFINED_HERE, FAR_SYMBOL_CURRENT_VALUE, FAR_LOAD_EQUATE_VALUE,
; FAR_TEXT_MACRO_VALUE, FAR_ALIAS_TARGET, FAR_FOR_EACH_STRUC_MEMBER, FAR_FOR_EACH_RECORD_FIELD: far
; entries for the listing code.
FAR_LABEL_LOCATION:	call	LABEL_LOCATION	;@0004A
	retf	;@0004D
FAR_LABEL_DEFINED_HERE:	call	LABEL_DEFINED_HERE	;@0004E
	retf	;@00051
FAR_SYMBOL_CURRENT_VALUE:	call	SYMBOL_CURRENT_VALUE	;@00052
	retf	;@00055
FAR_LOAD_EQUATE_VALUE:	call	LOAD_EQUATE_VALUE	;@00056
	retf	;@00059
FAR_TEXT_MACRO_VALUE:	call	TEXT_MACRO_VALUE	;@0005A
	retf	;@0005D
FAR_ALIAS_TARGET:	call	ALIAS_TARGET	;@0005E
	retf	;@00061
	call	OUTERMOST_SEGMENT	;@00062
	retf	;@00065
FAR_SEGMENT_FIELDS:	call	SEGMENT_FIELDS	;@00066
	retf	;@00069

; FAR_SEGMENT_LOCATION: a far entry (call and RETF) to SEGMENT_LOCATION.
FAR_SEGMENT_LOCATION:	call	SEGMENT_LOCATION	;@0006A
	retf	;@0006D
FAR_FOR_EACH_STRUC_MEMBER:	call	FOR_EACH_STRUC_MEMBER	;@0006E
	retf	;@00071
FAR_FOR_EACH_RECORD_FIELD:	call	FOR_EACH_RECORD_FIELD	;@00072
	retf	;@00075
FAR_FOR_EACH_SYMBOL:	call	FOR_EACH_SYMBOL	;@00076
	retf	;@00079

; FAR_WRITE_OPERAND_TEXT: a far entry for WRITE_OPERAND_TEXT.
FAR_WRITE_OPERAND_TEXT:	call	WRITE_OPERAND_TEXT	;@0007A
	retf	;@0007D
FAR_RESET_OPERANDS:	call	RESET_OPERANDS	;@0007E
	retf	;@00081
SYMTAB_VALUE_LINE_NEAR	label	near	; a near stub calling SYMTAB_VALUE_LINE (a routine SI for SEG2 code)
	call	far ptr SYMTAB_VALUE_LINE	;@00082
	ret	;@00087
SYMTAB_FIELD_LINE_NEAR	label	near	; a near stub calling SYMTAB_FIELD_LINE (a routine SI for SEG2 code)
	call	far ptr SYMTAB_FIELD_LINE	;@00088
	ret	;@0008D
XREF_NOTE_NAME_NEAR	label	near	; a near stub calling XREF_NOTE_NAME (a routine SI for SEG2 code)
	call	far ptr XREF_NOTE_NAME	;@0008E
	ret	;@00093

; TYPE_SIZE: DX:AX = the size of the type BL (its low 4 bits; the table at TYPE_SIZE_TABLE), or for
; a structure type (0Ah) the size of the structure whose handle is CX.
TYPE_SIZE:	and	bl, 0Fh	;@00094
	cmp	bl, 0Ah	;@00097
	je	@@1	;@0009A
	xor	bh, bh	;@0009C
	mov	al, byte ptr [bx+TYPE_SIZE_TABLE]	;@0009E
	xor	ah, ah	;@000A2
	xor	dx, dx	;@000A4
	ret	;@000A6
@@1:	push	es	;@000A7
	push	bp	;@000A8
	push	si	;@000A9
	mov	ax, cx	;@000AA
	call	far ptr HANDLE_ADDRESS	;@000AC
	call	STRUC_DATA_ITEM	;@000B1
	call	STRUCTURE_SIZE	;@000B4
	pop	si	;@000B7
	pop	bp	;@000B8
	pop	es	;@000B9
	ret	;@000BA

; SYMBOL_LENGTH, SYMBOL_SIZE: DX:AX = LENGTH's and SIZE's value for the symbol ES:BP. LENGTH: a
; label's or member's element count (LABEL_LENGTH), 1 for other kinds; zero flag (BL 0) for an
; undefined symbol, which is marked used (UNDEF_FLAGS 80h). SIZE: the size of its type times its
; LENGTH (in Ideal mode, MODE_FLAGS 1000h, a data label's or member's LABEL_SIZE, 0 for a code
; label), a structure's size, a segment's current size (LOCATION_COUNTER or SEG_LOCATION); 0 for
; other kinds. SIZE gives zero flag, DX:AX not set, for an undefined symbol (not marked) and for
; kind 10h; in MASM mode its 0 for other kinds also comes with zero flag (@00117), so
; SIZE_OF_SYMBOL takes it as undefined.
SYMBOL_LENGTH:	mov	bl, byte ptr es:[bp+SYM_KIND]	;@000BB
	and	bl, 3Fh	;@000BF
	je	@@2	;@000C2
	test	bl, 20h	;@000C4
	jne	@@1	;@000C7
	cmp	bl, 4	;@000C9
	je	@@1	;@000CC
	xor	dx, dx	;@000CE
	mov	ax, 1	;@000D0
	and	ax, ax	;@000D3
	ret	;@000D5
@@1:	and	bl, bl	;@000D6
	mov	ax, word ptr es:[bp+LABEL_LENGTH]	;@000D8
	mov	dx, word ptr es:[bp+LABEL_LENGTH_HIGH]	;@000DC
	ret	;@000E0
@@2:	or	byte ptr es:[bp+UNDEF_FLAGS], 80h	;@000E1
	and	bl, bl	;@000E6
	ret	;@000E8
SYMBOL_SIZE:	test	word ptr ds:[MODE_FLAGS], 1000h	;@000E9
	jne	@@7	;@000EF
	mov	cx, word ptr es:[bp+LABEL_TYPE]	;@000F1
	mov	bl, byte ptr es:[bp+SYM_KIND]	;@000F5
	test	bl, 20h	;@000F9
	jne	@@5	;@000FC
	and	bl, 3Fh	;@000FE
	je	@@6	;@00101
	cmp	bl, 10h	;@00103
	je	@@6	;@00106
	cmp	bl, 3	;@00108
	je	@@4	;@0010B
	cmp	bl, 4	;@0010D
	je	@@1	;@00110
	cmp	bl, 5	;@00112
	je	@@2	;@00115
	xor	ax, ax	;@00117
	xor	dx, dx	;@00119
	ret	;@0011B
@@1:	mov	bl, byte ptr es:[bp+MEMBER_KIND]	;@0011C
	mov	cx, word ptr es:[bp+MEMBER_TYPE]	;@00120
	jmp	short @@5	;@00124
@@2:	call	far ptr ADDRESS_HANDLE	;@00126
	cmp	ax, word ptr ds:[CURRENT_SEGMENT]	;@0012B
	jne	@@3	;@0012F
	and	bl, bl	;@00131
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@00133
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@00136
	ret	;@0013A
@@3:	and	bl, bl	;@0013B
	mov	ax, word ptr es:[bp+SEG_LOCATION]	;@0013D
	mov	dx, word ptr es:[bp+SEG_LOCATION_HIGH]	;@00141
	ret	;@00145
@@4:	call	far ptr ADDRESS_HANDLE	;@00146
	mov	cx, ax	;@0014B
	mov	bl, 0Ah	;@0014D
@@5:	call	TYPE_SIZE	;@0014F
	push	ax	;@00152
	push	dx	;@00153
	call	SYMBOL_LENGTH	;@00154
	pop	di	;@00157
	pop	cx	;@00158
	mov	bx, ax	;@00159
	call	MUL_CHECKED	;@0015B
	mov	ax, word ptr [bx]	;@0015E
	mov	dx, word ptr [bx+2]	;@00160
	xor	bl, bl	;@00163
	dec	bl	;@00165
@@6:	ret	;@00167
@@7:	mov	bl, byte ptr es:[bp+SYM_KIND]	;@00168
	and	bl, 3Fh	;@0016C
	je	@@6	;@0016F
	cmp	bl, 10h	;@00171
	je	@@6	;@00174
	test	bl, 20h	;@00176
	jne	@@10	;@00179
	cmp	bl, 4	;@0017B
	je	@@9	;@0017E
	cmp	bl, 5	;@00180
	je	@@2	;@00183
	cmp	bl, 3	;@00185
	je	@@8	;@00188
	xor	dx, dx	;@0018A
	xor	ax, ax	;@0018C
	xor	bl, bl	;@0018E
	dec	bl	;@00190
	ret	;@00192
@@8:	call	far ptr ADDRESS_HANDLE	;@00193
	mov	cx, ax	;@00198
	mov	bl, 0Ah	;@0019A
	call	TYPE_SIZE	;@0019C
	and	bl, bl	;@0019F
	ret	;@001A1
@@9:	and	bl, bl	;@001A2
	mov	ax, word ptr es:[bp+LABEL_SIZE]	;@001A4
	mov	dx, word ptr es:[bp+LABEL_SIZE_HIGH]	;@001A8
	ret	;@001AC
@@10:	and	bl, 0Fh	;@001AD
	je	@@9	;@001B0
	cmp	bl, 7	;@001B2
	jb	@@9	;@001B5
	cmp	bl, 0Ah	;@001B7
	je	@@9	;@001BA
	mov	ax, 0	;@001BC
	mov	dx, ax	;@001BF
	ret	;@001C1

; SYMBOL_MASK, SYMBOL_WIDTH: DX:AX = the mask or width of the symbol ES:BP: a record (kind 0Dh) or
; a record field (0Ah); anything else is "Symbol has no width or mask", and 0.
SYMBOL_MASK:	mov	bl, byte ptr es:[bp+SYM_KIND]	;@001C2
	and	bl, 3Fh	;@001C6
	je	@@7	;@001C9
	cmp	bl, 0Dh	;@001CB
	je	@@1	;@001CE
	cmp	bl, 0Ah	;@001D0
	je	@@2	;@001D3
	mov	cx, 1058h	;@001D5
	call	far ptr ADDRESS_HANDLE	;@001D8
	mov	di, ax	;@001DD
	call	ERROR_REPORT	;@001DF
	xor	ax, ax	;@001E2
	mov	dx, ax	;@001E4
	jmp	short @@6	;@001E6
@@1:	push	es	;@001E8
	push	bp	;@001E9
	call	SYMBOL_DATA	;@001EA
	call	far ptr HANDLE_ADDRESS	;@001ED
	mov	cx, word ptr es:[bp+REC_WIDTH]	;@001F2
	pop	bp	;@001F6
	pop	es	;@001F7
	xor	bl, bl	;@001F8
	jmp	short @@3	;@001FA
@@2:	mov	cl, byte ptr es:[bp+FIELD_WIDTH]	;@001FC
	xor	ch, ch	;@00200
	push	es	;@00202
	push	bp	;@00203
	mov	ax, word ptr es:[bp+FIELD_RECORD]	;@00204
	call	far ptr HANDLE_ADDRESS	;@00208
	mov	bl, byte ptr es:[bp+REC_WIDTH]	;@0020D
	pop	bp	;@00211
	pop	es	;@00212
	sub	bl, byte ptr es:[bp+FIELD_WIDTH]	;@00213
	sub	bl, byte ptr es:[bp+FIELD_START]	;@00217
@@3:	xor	ax, ax	;@0021B
	xor	dx, dx	;@0021D
	jcxz	@@6	;@0021F
@@4:	stc	;@00221
	rcl	ax, 1	;@00222
	rcl	dx, 1	;@00224
	loop	@@4	;@00226
	and	bl, bl	;@00228
	je	@@6	;@0022A
@@5:	shl	ax, 1	;@0022C
	rcl	dx, 1	;@0022E
	dec	bl	;@00230
	jne	@@5	;@00232
@@6:	xor	bl, bl	;@00234
	dec	bl	;@00236
@@7:	ret	;@00238
SYMBOL_WIDTH:	mov	bl, byte ptr es:[bp+SYM_KIND]	;@00239
	and	bl, 3Fh	;@0023D
	je	@@4	;@00240
	cmp	bl, 0Dh	;@00242
	je	@@1	;@00245
	cmp	bl, 0Ah	;@00247
	je	@@2	;@0024A
	mov	cx, 1058h	;@0024C
	call	far ptr ADDRESS_HANDLE	;@0024F
	mov	di, ax	;@00254
	call	ERROR_REPORT	;@00256
	xor	ax, ax	;@00259
	mov	dx, ax	;@0025B
	jmp	short @@3	;@0025D
@@1:	push	es	;@0025F
	push	bp	;@00260
	call	SYMBOL_DATA	;@00261
	call	far ptr HANDLE_ADDRESS	;@00264
	mov	ax, word ptr es:[bp+REC_WIDTH]	;@00269
	pop	bp	;@0026D
	pop	es	;@0026E
	xor	dx, dx	;@0026F
	jmp	short @@3	;@00271
@@2:	mov	al, byte ptr es:[bp+FIELD_WIDTH]	;@00273
	xor	ah, ah	;@00277
	xor	dx, dx	;@00279
@@3:	xor	bl, bl	;@0027B
	dec	bl	;@0027D
@@4:	ret	;@0027F

; MARK_PUBLIC, MARK_PUBLICDLL, MARK_REFERENCED: flag the symbol ES:BP public (+7 bit 7), public for a
; DLL (+8 bit 14 too), or referenced by a fixup (+8 bit 13).
MARK_PUBLICDLL:	or	word ptr es:[bp+SYM_NUMBER], 4000h	;@00280
MARK_PUBLIC:	or	byte ptr es:[bp+SYM_KIND], 80h	;@00286
	ret	;@0028B
MARK_REFERENCED:	or	word ptr es:[bp+SYM_NUMBER], 2000h	;@0028C
	ret	;@00292

; ADD_OBJ_PUBLIC, ADD_OBJ_PUBLICDLL, ADD_OBJ_PUBLIC_REF: the symbol ES:BP's object item of that kind,
; from its name, number and address (DX:AX at BX:CX).
ADD_OBJ_PUBLIC:	push	si	;@00293
	call	SYMBOL_ITEM_ARGS	;@00294
	mov	bp, word ptr es:[bp+SYM_NUMBER]	;@00297
	and	bp, 1FFFh	;@0029B
	call	far ptr NEW_OBJ_PUBLIC	;@0029F
	pop	si	;@002A4
	ret	;@002A5
ADD_OBJ_PUBLICDLL:	push	si	;@002A6
	call	SYMBOL_ITEM_ARGS	;@002A7
	mov	bp, word ptr es:[bp+SYM_NUMBER]	;@002AA
	and	bp, 1FFFh	;@002AE
	call	far ptr NEW_OBJ_PUBLICDLL	;@002B2
	pop	si	;@002B7
	ret	;@002B8
ADD_OBJ_PUBLIC_REF:	push	si	;@002B9
	call	SYMBOL_ITEM_ARGS	;@002BA
	call	far ptr NEW_OBJ_PUBLIC_REF	;@002BD
	pop	si	;@002C2
	ret	;@002C3

; SYMBOL_ITEM_ARGS: the registers a NEW_OBJ_PUBLIC call takes, from the symbol ES:BP and its address.
SYMBOL_ITEM_ARGS:	mov	di, dx	;@002C4
	mov	dx, bx	;@002C6
	mov	bx, cx	;@002C8
	mov	si, ax	;@002CA
	mov	ax, word ptr es:[bp+SYM_NAME_HANDLE]	;@002CC
	mov	cl, byte ptr es:[bp+SYM_NUMBER+1h]	;@002D0
	rol	cl, 1	;@002D4
	and	cx, 1	;@002D6
	add	cl, byte ptr es:[bp+SYM_NAME_LENGTH]	;@002D9
	ret	;@002DD

; FOR_EACH_PUBLIC, RESET_DATA_CHAINS, END_PASS_DATA_CHAINS: FOR_EACH_SYMBOL's walk of the symbols
; with the callback at 2E4h (OBJ_PUBLIC_CALLBACK), 337h (RESET_DATA_CALLBACK) or 370h
; (END_PASS_DATA_CALLBACK) (formerly FOR_EACH_UNDEFINED, END_PASS_DATA_CHAINS).
FOR_EACH_PUBLIC:	mov	si, offset OBJ_PUBLIC_CALLBACK	;@002DE
	jmp	FOR_EACH_SYMBOL	;@002E1
; OBJ_PUBLIC_CALLBACK, OBJ_REFERENCED_CALLBACK, RESET_DATA_CALLBACK, END_PASS_DATA_CALLBACK:
; ASSEMBLE's per-symbol routines (called by FOR_EACH_SYMBOL with the symbol's handle in AX, made
; ES:BP): a public symbol's PUBDEF (or PUBLICDLL, SYM_NUMBER 4000h) object item; the object item of
; a symbol a fixup refers to (SYM_NUMBER 2000h) that is neither public nor an external label
; (SYM_KIND 90h clear); and, before another pass or at a pass's end, SYM_DATA_BLOCK cleared for the
; kinds that have a data block (1, 2, 3, 7, 8, 0Dh, 0Eh), so that SYMBOL_DATA starts the chain
; again in the next pass. END_PASS_DATA_CALLBACK first, for an = equate (kind 8) whose value's
; symbol is the equate itself, clears that symbol (CLEAR_VALUE_SYMBOL) and calls
; NOTE_PASS_DEPENDENT (formerly CHECK_UNDEFINED_CALLBACK, END_PASS_DATA_CALLBACK).
OBJ_PUBLIC_CALLBACK	label	near
	call	far ptr HANDLE_ADDRESS	;@002E4
	test	byte ptr es:[bp+SYM_KIND], 80h	;@002E9
	jne	@@1	;@002EE
	ret	;@002F0
@@1:	mov	dx, ax	;@002F1
	mov	ax, word ptr es:[bp+SYM_TOKEN]	;@002F3
	test	word ptr es:[bp+SYM_NUMBER], 4000h	;@002F7
	jne	@@2	;@002FD
	jmp	PUBLIC_SYMBOL_ITEM	;@002FF
@@2:	jmp	PUBLICDLL_SYMBOL_ITEM	;@00302

; FOR_EACH_REFERENCED: with OPTION_FLAGS 800h, FOR_EACH_SYMBOL's walk with OBJ_REFERENCED_CALLBACK
; (2FCh): the object items of the symbols fixups refer to; after the last pass, next to
; FOR_EACH_PUBLIC (formerly XREF_WRITE_FAILED).
FOR_EACH_REFERENCED:	test	word ptr ds:[OPTION_FLAGS], 800h	;@00305
	je	FOR_EACH_REFERENCED_RET	;@0030B
	mov	si, offset OBJ_REFERENCED_CALLBACK	;@0030D
	jmp	FOR_EACH_SYMBOL	;@00310
OBJ_REFERENCED_CALLBACK	label	near
	call	far ptr HANDLE_ADDRESS	;@00313
	test	byte ptr es:[bp+SYM_KIND], 90h	;@00318
	jne	FOR_EACH_REFERENCED_RET	;@0031D
	test	word ptr es:[bp+SYM_NUMBER], 2000h	;@0031F
	jne	REFERENCED_SYMBOL_JUMP	;@00325
; FOR_EACH_REFERENCED_RET: return: a jump island placed after FOR_EACH_REFERENCED, also
; OBJ_REFERENCED_CALLBACK's return (formerly XREF_WRITE_FAILED_RET).
FOR_EACH_REFERENCED_RET	label	near
@@1:	ret	;@00327
; REFERENCED_SYMBOL_JUMP: on to REFERENCED_SYMBOL_ITEM for the symbol AX.
REFERENCED_SYMBOL_JUMP	label	near
@@2:	mov	dx, ax	;@00328
	mov	ax, word ptr es:[bp+SYM_TOKEN]	;@0032A
	jmp	REFERENCED_SYMBOL_ITEM	;@0032E
; RESET_DATA_CHAINS: through FOR_EACH_SYMBOL, RESET_DATA_CALLBACK for each symbol: one not
; marked 20h whose kind is 1, 2, 3, 7, 8, 0Dh or 0Eh has its SYM_DATA_BLOCK cleared.
RESET_DATA_CHAINS:	mov	si, offset RESET_DATA_CALLBACK	;@00331
	jmp	FOR_EACH_SYMBOL	;@00334
RESET_DATA_CALLBACK	label	near
	call	far ptr HANDLE_ADDRESS	;@00337
	mov	al, byte ptr es:[bp+SYM_KIND]	;@0033C
	test	al, 20h	;@00340
	je	@@1	;@00342
	ret	;@00344
@@1:	and	al, 3Fh	;@00345
	cmp	al, 1	;@00347
	je	@@2	;@00349
	cmp	al, 2	;@0034B
	je	@@2	;@0034D
	cmp	al, 3	;@0034F
	je	@@2	;@00351
	cmp	al, 0Dh	;@00353
	je	@@2	;@00355
	cmp	al, 7	;@00357
	je	@@2	;@00359
	cmp	al, 8	;@0035B
	je	@@2	;@0035D
	cmp	al, 0Eh	;@0035F
	je	@@2	;@00361
	ret	;@00363
@@2:	mov	word ptr es:[bp+SYM_DATA_BLOCK], 0	;@00364
	ret	;@0036A
END_PASS_DATA_CHAINS:	mov	si, offset END_PASS_DATA_CALLBACK	;@0036B
	jmp	short FOR_EACH_SYMBOL	;@0036E
END_PASS_DATA_CALLBACK	label	near
	call	far ptr HANDLE_ADDRESS	;@00370
	mov	dx, ax	;@00375
	mov	al, byte ptr es:[bp+SYM_KIND]	;@00377
	test	al, 20h	;@0037B
	je	@@1	;@0037D
	ret	;@0037F
@@1:	and	al, 3Fh	;@00380
	cmp	al, 1	;@00382
	je	@@4	;@00384
	cmp	al, 2	;@00386
	je	@@4	;@00388
	cmp	al, 0Dh	;@0038A
	je	@@4	;@0038C
	cmp	al, 3	;@0038E
	je	@@4	;@00390
	cmp	al, 7	;@00392
	je	@@4	;@00394
	cmp	al, 8	;@00396
	je	@@2	;@00398
	cmp	al, 0Eh	;@0039A
	je	@@4	;@0039C
	ret	;@0039E
@@2:	mov	cx, word ptr es:[bp+SYM_DATA_BLOCK]	;@0039F
	jcxz	@@4	;@003A3
	push	es	;@003A5
	push	bp	;@003A6
	mov	ax, cx	;@003A7
	call	far ptr HANDLE_ADDRESS	;@003A9
	mov	di, bp	;@003AE
	add	di, 8	;@003B0
	call	VALUE_SYMBOL	;@003B3
	cmp	ax, dx	;@003B6
	jne	@@3	;@003B8
	call	CLEAR_VALUE_SYMBOL	;@003BA
	pop	bp	;@003BD
	pop	es	;@003BE
	call	NOTE_PASS_DEPENDENT	;@003BF
	jmp	short @@4	;@003C2
@@3:	pop	bp	;@003C4
	pop	es	;@003C5
@@4:	mov	word ptr es:[bp+SYM_DATA_BLOCK], 0	;@003C6
	ret	;@003CC

; FOR_EACH_SYMBOL: the routine SI ([FOR_EACH_SYMBOL_ROUTINE]) called for every symbol in the hash table ([HASH_TABLE_SEG]).
FOR_EACH_SYMBOL:	mov	word ptr ds:[FOR_EACH_SYMBOL_ROUTINE], si	;@003CD
	mov	es, word ptr ds:[HASH_TABLE_SEG]	;@003D1
	xor	bx, bx	;@003D5
	mov	cx, word ptr ds:[HASH_TABLE_SLOTS]	;@003D7
@@1:	mov	ax, word ptr es:[bx]	;@003DB
	and	ax, ax	;@003DE
	jne	@@3	;@003E0
@@2:	inc	bx	;@003E2
	inc	bx	;@003E3
	loop	@@1	;@003E4
	ret	;@003E6
@@3:	push	bx	;@003E7
	push	cx	;@003E8
	call	word ptr ds:[FOR_EACH_SYMBOL_ROUTINE]	;@003E9
	pop	cx	;@003ED
	pop	bx	;@003EE
	mov	es, word ptr ds:[HASH_TABLE_SEG]	;@003EF
	jmp	@@2	;@003F3

; FIND_SYMBOL_OR_NUMBER: FIND_OR_ADD_SYMBOL, or a name starting with a digit as kind 0Bh.
FIND_SYMBOL_OR_NUMBER:	mov	al, byte ptr [bx]	;@003F5
	cmp	al, 30h	;@003F7
	jb	FIND_OR_ADD_SYMBOL	;@003F9
	cmp	al, 39h	;@003FB
	ja	FIND_OR_ADD_SYMBOL	;@003FD

; ADD_SYMBOL_KIND_0B: FIND_OR_ADD_SYMBOL, the symbol made of kind 0Bh.
ADD_SYMBOL_KIND_0B:	call	FIND_OR_ADD_SYMBOL	;@003FF
	mov	ax, dx	;@00402
	call	far ptr HANDLE_ADDRESS	;@00404
	mov	byte ptr es:[bp+SYM_KIND], 0Bh	;@00409
	ret	;@0040E

; FIND_OR_ADD_SYMBOL: DX = the handle of the symbol of the name at BX (CX bytes), ES:BP its
; address, made when new (global scope, a block from SYMBOL_POOL_ALLOC); AX its token (SYM_TOKEN:
; for a new one the symbol itself, but when case matters, OPTION_FLAGS bit 1, the symbol of the
; name's upper-case spelling when there is one; see NEW_SYMBOL).
FIND_OR_ADD_SYMBOL:	push	si	;@0040F
	call	HASH_LOOKUP	;@00410
	jb	@@1	;@00413
	mov	dx, word ptr es:[bp]	;@00415
	mov	ax, dx	;@00419
	call	far ptr HANDLE_ADDRESS	;@0041B
	mov	ax, word ptr es:[bp+SYM_TOKEN]	;@00420
	pop	si	;@00424
	ret	;@00425
@@1:	call	SYMBOL_POOL_ALLOC	;@00426
	xor	dx, dx	;@00429
	call	NEW_SYMBOL	;@0042B
	pop	si	;@0042E
	ret	;@0042F
; SYMBOL_POOL_ALLOC: AX = a new 2-paragraph block from the symbol block pool (a new pool of up to
; 200h paragraphs from ALLOC_BLOCK when it is empty): a new symbol's block (FIND_OR_ADD_SYMBOL) and
; the instance blocks of kind 0Fh labels (NEW_RECORD_FIELD); LEX_LOOKUP has the same code inline.
SYMBOL_POOL_ALLOC:	cmp	word ptr ds:[SYMBOL_POOL_LEFT], 0	;@00430
	jne	@@1	;@00435
	mov	ax, 2	;@00437
	mov	cx, 200h	;@0043A
	call	far ptr ALLOC_BLOCK	;@0043D
	mov	word ptr ds:[SYMBOL_POOL_LEFT], cx	;@00442
	mov	word ptr ds:[SYMBOL_POOL_NEXT], ax	;@00446
@@1:	mov	ax, word ptr ds:[SYMBOL_POOL_NEXT]	;@00449
	add	word ptr ds:[SYMBOL_POOL_NEXT], 2	;@0044C
	sub	word ptr ds:[SYMBOL_POOL_LEFT], 2	;@00451
	ret	;@00456

; LOAD_KEYWORDS: make a symbol for each of the CX counted names at BX, marked as reserved (40h),
; in a block of 2 paragraphs each; AX = the first symbol's segment, so a keyword's number is
; its distance from there.
LOAD_KEYWORDS:	mov	ax, cx	;@00457
	shl	ax, 1	;@00459
	push	cx	;@0045B
	mov	cx, ax	;@0045C
	call	far ptr ALLOC_BLOCK	;@0045E
	pop	cx	;@00463
	push	ax	;@00464
@@1:	push	cx	;@00465
	push	bx	;@00466
	mov	cl, byte ptr [bx]	;@00467
	xor	ch, ch	;@00469
	inc	bx	;@0046B
	push	ax	;@0046C
	call	HASH_LOOKUP	;@0046D
@@2:	jae	@@2	;@00470
	pop	ax	;@00472
	call	NEW_SYMBOL	;@00473
	call	far ptr HANDLE_ADDRESS	;@00476
	or	byte ptr es:[bp+SYM_KIND], 40h	;@0047B
	add	ax, 2	;@00480
	pop	bx	;@00483
	mov	cl, byte ptr [bx]	;@00484
	xor	ch, ch	;@00486
	inc	bx	;@00488
	add	bx, cx	;@00489
	pop	cx	;@0048B
	loop	@@1	;@0048C
	pop	ax	;@0048E
	ret	;@0048F

; FIND_KEYWORDS: the symbols of the CX counted names at BX, into the word table at DI (a name
; with 80h in its count is a number instead); AL's 40h bit marks each as reserved.
FIND_KEYWORDS:	and	al, 40h	;@00490
@@1:	push	cx	;@00492
	push	di	;@00493
	mov	cl, byte ptr [bx]	;@00494
	inc	bx	;@00496
	xor	ch, ch	;@00497
	test	cl, 80h	;@00499
	je	@@2	;@0049C
	and	cl, 7Fh	;@0049E
	mov	dl, byte ptr [bx]	;@004A1
	xor	dh, dh	;@004A3
	jmp	short @@3	;@004A5
@@2:	push	bx	;@004A7
	push	cx	;@004A8
	push	ax	;@004A9
	call	FIND_OR_ADD_SYMBOL	;@004AA
	mov	ax, dx	;@004AD
	call	far ptr HANDLE_ADDRESS	;@004AF
	pop	ax	;@004B4
	pop	cx	;@004B5
	pop	bx	;@004B6
	or	byte ptr es:[bp+SYM_KIND], al	;@004B7
@@3:	add	bx, cx	;@004BB
	pop	di	;@004BD
	pop	cx	;@004BE
	mov	word ptr [di], dx	;@004BF
	inc	di	;@004C1
	inc	di	;@004C2
	loop	@@1	;@004C3
	ret	;@004C5

; SET_SYMBOL_NUMBER: the symbol ES:BP's number in the object module (the low 13 bits of +8) := BX.
SET_SYMBOL_NUMBER:	and	word ptr es:[bp+SYM_NUMBER], 0E000h	;@004C6
	or	word ptr es:[bp+SYM_NUMBER], bx	;@004CC
	ret	;@004D0

; SYMBOL_NAME: the name of the symbol ES:BP: ES:DI its characters, CX its length.
SYMBOL_NAME:	mov	cl, byte ptr es:[bp+SYM_NAME_LENGTH]	;@004D1
	les	di, dword ptr es:[bp+SYM_NAME]	;@004D5
	xor	ch, ch	;@004D9
	ret	;@004DB

; SYMBOL_NAME_TEXT: the symbol ES:BP's name as stored (its handle +4 made an address, CX its length).
SYMBOL_NAME_TEXT:	mov	cl, byte ptr es:[bp+SYM_NUMBER+1h]	;@004DC
	rol	cl, 1	;@004E0
	and	cx, 1	;@004E2
	add	cl, byte ptr es:[bp+SYM_NAME_LENGTH]	;@004E5
	mov	ax, word ptr es:[bp+SYM_NAME_HANDLE]	;@004E9
	call	far ptr SMALL_HANDLE_ADDRESS	;@004ED
	ret	;@004F2

; SYMBOL_KIND: ES:BP = the symbol AX, AL its kind byte, DI its word at +1Ch (a label's, member's or
; GLOBAL name's type; a segment's defining source record).
SYMBOL_KIND:	call	far ptr HANDLE_ADDRESS	;@004F3
	mov	al, byte ptr es:[bp+SYM_KIND]	;@004F8
	mov	di, word ptr es:[bp+LABEL_TYPE]	;@004FC
	ret	;@00500

; DEBUG_TYPE, DEBUG_NEAR_PTR_TYPE, DEBUG_FAR_PTR_TYPE, DEBUG_NEAR32_PTR_TYPE,
; DEBUG_FAR32_PTR_TYPE: with debug information (/zi), BX = the type index of the type BL (AX the
; structure for a structure type), or of a near, far, near 32-bit or far 48-bit pointer to it
; (made the first time it is asked for); 0 without.
DEBUG_TYPE:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@00501
	jne	@@2	;@00507
@@1:	xor	bx, bx	;@00509
	ret	;@0050B
@@2:	test	bl, 20h	;@0050C
	je	@@1	;@0050F
	and	bx, 0Fh	;@00511
	cmp	bx, 0Ah	;@00514
	je	DEBUG_STRUC_TYPE	;@00517
	shl	bx, 1	;@00519
	mov	bx, word ptr [bx+DEBUG_TYPE_INDEXES]	;@0051B
	ret	;@0051F
; DEBUG_STRUC_TYPE: DEBUG_TYPE's case for a structure type (0Ah): BX = the structure AX's type index.
DEBUG_STRUC_TYPE:	push	es	;@00520
	push	bp	;@00521
	push	si	;@00522
	call	far ptr HANDLE_ADDRESS	;@00523
	call	STRUC_DATA_ITEM	;@00528
	call	STRUCTURE_TYPE	;@0052B
	pop	si	;@0052E
	pop	bp	;@0052F
	pop	es	;@00530
	ret	;@00531

; DEBUG_TYPE_2, DEBUG_TYPE_FAR: DEBUG_TYPE for a procedure's label, through the table at 624h, or
; at 638h when the procedure's language pops its arguments (PROC_LANGUAGE_FLAGS 20h);
; DEBUG_TYPE_FAR the same with bit 12 set, which the label code (@042D4) uses for a procedure with
; arguments or locals under PROC_LANGUAGE_FLAGS 10h.
DEBUG_TYPE_2:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@00532
	jne	@@2	;@00538
@@1:	xor	bx, bx	;@0053A
	ret	;@0053C
@@2:	test	bl, 20h	;@0053D
	je	@@1	;@00540
	and	bx, 0Fh	;@00542
	cmp	bx, 0Ah	;@00545
	je	DEBUG_STRUC_TYPE	;@00548
	shl	bx, 1	;@0054A
	mov	di, DEBUG_TYPE_INDEXES_2	;@0054C
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 20h	;@0054F
	je	@@3	;@00554
	mov	di, DEBUG_TYPE_INDEXES_3	;@00556
@@3:	mov	bx, word ptr [bx+di]	;@00559
	ret	;@0055B
DEBUG_TYPE_FAR:	call	DEBUG_TYPE_2	;@0055C
	or	bx, 1000h	;@0055F
	ret	;@00563
; DEBUG_NEAR_PTR_TYPE: with /zi, BX = the type index of a near pointer to the type
; BL (AX the structure), made through NEW_OBJ_NEAR_PTR_TYPE the first time and cached; 0 without.
DEBUG_NEAR_PTR_TYPE:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@00564
	jne	@@1	;@0056A
	xor	bx, bx	;@0056C
	ret	;@0056E
@@1:	xor	di, di	;@0056F
	test	bl, 20h	;@00571
	je	@@2	;@00574
	mov	di, bx	;@00576
	and	di, 0Fh	;@00578
	cmp	di, 0Ah	;@0057B
	je	@@4	;@0057E
	shl	di, 1	;@00580
@@2:	mov	cx, word ptr [di+NEAR_PTR_TYPE_CACHE]	;@00582
	jcxz	@@3	;@00586
	mov	bx, cx	;@00588
	ret	;@0058A
@@3:	push	si	;@0058B
	push	di	;@0058C
	mov	bx, word ptr [di+DEBUG_TYPE_INDEXES]	;@0058D
	call	far ptr NEW_OBJ_NEAR_PTR_TYPE	;@00591
	pop	di	;@00596
	mov	word ptr [di+NEAR_PTR_TYPE_CACHE], bx	;@00597
	pop	si	;@0059B
	ret	;@0059C
@@4:	push	si	;@0059D
	call	far ptr HANDLE_ADDRESS	;@0059E
	call	STRUC_DATA_ITEM	;@005A3
	call	NEAR_PTR_TYPE	;@005A6
	pop	si	;@005A9
	ret	;@005AA
; DEBUG_FAR_PTR_TYPE: as DEBUG_NEAR_PTR_TYPE for a far pointer (FAR_PTR_TYPE_CACHE).
DEBUG_FAR_PTR_TYPE:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@005AB
	jne	@@1	;@005B1
	xor	bx, bx	;@005B3
	ret	;@005B5
@@1:	xor	di, di	;@005B6
	test	bl, 20h	;@005B8
	je	@@2	;@005BB
	mov	di, bx	;@005BD
	and	di, 0Fh	;@005BF
	cmp	di, 0Ah	;@005C2
	je	@@4	;@005C5
	shl	di, 1	;@005C7
@@2:	mov	cx, word ptr [di+FAR_PTR_TYPE_CACHE]	;@005C9
	jcxz	@@3	;@005CD
	mov	bx, cx	;@005CF
	ret	;@005D1
@@3:	push	si	;@005D2
	push	di	;@005D3
	mov	bx, word ptr [di+DEBUG_TYPE_INDEXES]	;@005D4
	call	far ptr NEW_OBJ_FAR_PTR_TYPE	;@005D8
	pop	di	;@005DD
	mov	word ptr [di+FAR_PTR_TYPE_CACHE], bx	;@005DE
	pop	si	;@005E2
	ret	;@005E3
@@4:	push	si	;@005E4
	call	far ptr HANDLE_ADDRESS	;@005E5
	call	STRUC_DATA_ITEM	;@005EA
	call	FAR_PTR_TYPE	;@005ED
	pop	si	;@005F0
	ret	;@005F1
; DEBUG_NEAR32_PTR_TYPE: as DEBUG_NEAR_PTR_TYPE for a near 32-bit pointer.
DEBUG_NEAR32_PTR_TYPE:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@005F2
	jne	@@1	;@005F8
	xor	bx, bx	;@005FA
	ret	;@005FC
@@1:	xor	di, di	;@005FD
	test	bl, 20h	;@005FF
	je	@@2	;@00602
	mov	di, bx	;@00604
	and	di, 0Fh	;@00606
	cmp	di, 0Ah	;@00609
	je	@@4	;@0060C
	shl	di, 1	;@0060E
@@2:	mov	cx, word ptr [di+NEAR32_PTR_TYPE_CACHE]	;@00610
	jcxz	@@3	;@00614
	mov	bx, cx	;@00616
	ret	;@00618
@@3:	push	si	;@00619
	push	di	;@0061A
	mov	bx, word ptr [di+DEBUG_TYPE_INDEXES]	;@0061B
	call	far ptr NEW_OBJ_NEAR32_PTR_TYPE	;@0061F
	pop	di	;@00624
	mov	word ptr [di+NEAR32_PTR_TYPE_CACHE], bx	;@00625
	pop	si	;@00629
	ret	;@0062A
@@4:	push	si	;@0062B
	call	far ptr HANDLE_ADDRESS	;@0062C
	call	STRUC_DATA_ITEM	;@00631
	call	NEAR32_PTR_TYPE	;@00634
	pop	si	;@00637
	ret	;@00638
; DEBUG_FAR32_PTR_TYPE: as DEBUG_NEAR_PTR_TYPE for a far 48-bit pointer.
DEBUG_FAR32_PTR_TYPE:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@00639
	jne	@@1	;@0063F
	xor	bx, bx	;@00641
	ret	;@00643
@@1:	xor	di, di	;@00644
	test	bl, 20h	;@00646
	je	@@2	;@00649
	mov	di, bx	;@0064B
	and	di, 0Fh	;@0064D
	cmp	di, 0Ah	;@00650
	je	@@4	;@00653
	shl	di, 1	;@00655
@@2:	mov	cx, word ptr [di+FAR32_PTR_TYPE_CACHE]	;@00657
	jcxz	@@3	;@0065B
	mov	bx, cx	;@0065D
	ret	;@0065F
@@3:	push	si	;@00660
	push	di	;@00661
	mov	bx, word ptr [di+DEBUG_TYPE_INDEXES]	;@00662
	call	far ptr NEW_OBJ_FAR32_PTR_TYPE	;@00666
	pop	di	;@0066B
	mov	word ptr [di+FAR32_PTR_TYPE_CACHE], bx	;@0066C
	pop	si	;@00670
	ret	;@00671
@@4:	push	si	;@00672
	call	far ptr HANDLE_ADDRESS	;@00673
	call	STRUC_DATA_ITEM	;@00678
	call	FAR32_PTR_TYPE	;@0067B
	pop	si	;@0067E
	ret	;@0067F

; NOTE_UNDEFINED_REF, NOTE_UNDEFINED_REF_2, NOTE_UNDEFINED_REF_3: an undefined symbol's reference
; flags (+10h) given 0Ah, 6 or 1 (how it was used), if it is still undefined.
NOTE_UNDEFINED_REF:	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@00680
	jne	@@1	;@00685
	or	byte ptr es:[bp+UNDEF_FLAGS], 0Ah	;@00687
@@1:	ret	;@0068C
NOTE_UNDEFINED_REF_2	label	near
	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@0068D
	jne	@@2	;@00692
	or	byte ptr es:[bp+UNDEF_FLAGS], 6	;@00694
@@2:	ret	;@00699
NOTE_UNDEFINED_REF_3:	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@0069A
	jne	@@1	;@0069F
	or	byte ptr es:[bp+UNDEF_FLAGS], 1	;@006A1
@@1:	ret	;@006A6

; NOT_A_NAME, NOT_A_NAME_2: zero flag when the token AX is no name: punctuation (AH 0; for
; NOT_A_NAME_2 only the end of the line, AL 0 too), or a symbol of kind 0Bh, a word that begins
; with a digit.
NOT_A_NAME:	and	ah, ah	;@006A7
	jne	@@1	;@006A9
	ret	;@006AB
@@1:	push	es	;@006AC
	push	bp	;@006AD
	call	far ptr HANDLE_ADDRESS	;@006AE
	cmp	byte ptr es:[bp+SYM_KIND], 0Bh	;@006B3
	pop	bp	;@006B8
	pop	es	;@006B9
	ret	;@006BA
NOT_A_NAME_2:	and	ah, ah	;@006BB
	je	@@1	;@006BD
	push	es	;@006BF
	push	bp	;@006C0
	call	far ptr HANDLE_ADDRESS	;@006C1
	cmp	byte ptr es:[bp+SYM_KIND], 0Bh	;@006C6
	pop	bp	;@006CB
	pop	es	;@006CC
	ret	;@006CD
@@1:	and	al, al	;@006CE
	ret	;@006D0

; NAME_SYMBOL: AX = the symbol the name DX stands for (a text macro whose text is a symbol's name
; gives that symbol).
NAME_SYMBOL:	mov	ax, dx	;@006D1
	call	far ptr HANDLE_ADDRESS	;@006D3
	mov	al, byte ptr es:[bp+SYM_KIND]	;@006D8
	and	al, 3Fh	;@006DC
	cmp	al, 1	;@006DE
	je	@@2	;@006E0
@@1:	mov	ax, dx	;@006E2
	call	far ptr HANDLE_ADDRESS	;@006E4
	mov	ax, word ptr es:[bp+SYM_TOKEN]	;@006E9
	ret	;@006ED
@@2:	push	dx	;@006EE
	call	SYMBOL_DATA	;@006EF
	pop	dx	;@006F2
	call	far ptr HANDLE_ADDRESS	;@006F3
	cmp	word ptr es:[bp+TEXT_TOKENS_SIZE], 0	;@006F8
	je	@@1	;@006FD
	mov	ax, word ptr es:[bp+TEXT_TOKENS]	;@006FF
	call	far ptr SMALL_HANDLE_ADDRESS	;@00703
	mov	dx, word ptr es:[di]	;@00708
	jmp	@@1	;@0070B

; GLOBAL_WAS_USED: zero flag clear when the undefined symbol AX has been used: its type or LENGTH
; asked for (UNDEF_FLAGS 80h, set by GLOBAL_TYPE and SYMBOL_LENGTH); a GLOBAL name so used becomes
; an external (formerly SYMBOL_IS_GLOBAL).
GLOBAL_WAS_USED:	push	es	;@0070D
	push	bp	;@0070E
	call	far ptr HANDLE_ADDRESS	;@0070F
	test	byte ptr es:[bp+UNDEF_FLAGS], 80h	;@00714
	pop	bp	;@00719
	pop	es	;@0071A
	ret	;@0071B

; IS_FAR_PROC: zero flag when the symbol AX is a far procedure label (kind 29h).
IS_FAR_PROC:	push	ax	;@0071C
	push	es	;@0071D
	push	bp	;@0071E
	call	far ptr HANDLE_ADDRESS	;@0071F
	mov	al, byte ptr es:[bp+SYM_KIND]	;@00724
	pop	bp	;@00728
	pop	es	;@00729
	and	al, 3Fh	;@0072A
	cmp	al, 29h	;@0072C
	pop	ax	;@0072E
	ret	;@0072F

; MARK_SEGMENT_USED, SEGMENT_USED: a segment's has-code flag (+19h): set, and tested.
MARK_SEGMENT_USED:	mov	byte ptr es:[bp+SEG_USED], 1	;@00730
	ret	;@00735
SEGMENT_USED:	cmp	byte ptr es:[bp+SEG_USED], 0	;@00736
	ret	;@0073B

; SEGMENT_BYTE_ALIGNED, SEGMENT_WORD_ALIGNED, SEGMENT_DWORD_ALIGNED, SEGMENT_PARA_ALIGNED: zero
; flag when the segment ES:BP's alignment (+18h, as in SEGDEF: 0 absolute, 20h byte, 40h word, A0h
; dword, 60h para) is no coarser than byte, word, dword or paragraph.
SEGMENT_BYTE_ALIGNED:	mov	al, byte ptr es:[bp+SEG_ATTR]	;@0073C
	and	al, 0E0h	;@00740
	cmp	al, 20h	;@00742
	ret	;@00744
SEGMENT_WORD_ALIGNED:	mov	al, byte ptr es:[bp+SEG_ATTR]	;@00745
	and	al, 0E0h	;@00749
	cmp	al, 20h	;@0074B
	je	@@1	;@0074D
	cmp	al, 40h	;@0074F
@@1:	ret	;@00751
SEGMENT_DWORD_ALIGNED:	mov	al, byte ptr es:[bp+SEG_ATTR]	;@00752
	and	al, 0E0h	;@00756
	cmp	al, 20h	;@00758
	je	@@1	;@0075A
	cmp	al, 40h	;@0075C
	je	@@1	;@0075E
	cmp	al, 0A0h	;@00760
@@1:	ret	;@00762
SEGMENT_PARA_ALIGNED:	mov	al, byte ptr es:[bp+SEG_ATTR]	;@00763
	and	al, 0E0h	;@00767
	je	@@1	;@00769
	cmp	al, 20h	;@0076B
	je	@@1	;@0076D
	cmp	al, 40h	;@0076F
	je	@@1	;@00771
	cmp	al, 0A0h	;@00773
	je	@@1	;@00775
	cmp	al, 60h	;@00777
@@1:	ret	;@00779

; IS_EXTERNAL_SYMBOL: zero flag clear when the symbol AX is external: kind 9 (EXTRN without a
; type) or a label or variable of an external or communal kind (20h with 10h); AX kept (formerly
; IS_SEGMENT_OR_GROUP).
IS_EXTERNAL_SYMBOL:	push	ax	;@0077A
	push	es	;@0077B
	push	bp	;@0077C
	call	far ptr HANDLE_ADDRESS	;@0077D
	mov	al, byte ptr es:[bp+SYM_KIND]	;@00782
	pop	bp	;@00786
	pop	es	;@00787
	and	al, 3Fh	;@00788
	test	al, 20h	;@0078A
	je	@@1	;@0078C
	test	al, 10h	;@0078E
	pop	ax	;@00790
	ret	;@00791
@@1:	cmp	al, 9	;@00792
	je	RETURN_NOT_ZERO_DS	;@00794
	xor	al, al	;@00796
	pop	ax	;@00798
	ret	;@00799
; RETURN_NOT_ZERO_DS: zero flag clear, AX the symbol, DS restored.
RETURN_NOT_ZERO_DS	label	near
@@2:	xor	al, al	;@0079A
	dec	al	;@0079C
	pop	ax	;@0079E
	ret	;@0079F

; SEGMENT_USE32_FLAG: zero flag clear when the segment AX is USE32.
SEGMENT_USE32_FLAG:	push	es	;@007A0
	push	bp	;@007A1
	call	far ptr HANDLE_ADDRESS	;@007A2
	test	byte ptr es:[bp+SEG_ATTR], 1	;@007A7
	pop	bp	;@007AC
	pop	es	;@007AD
	ret	;@007AE

; IS_SEGMENT, IS_TEXT_MACRO, IS_RECORD_OR_STRUC: zero flag when the symbol AX is a segment (kind
; 5), a text macro (1), or a record or structure (0Dh, 3).
IS_SEGMENT:	push	ax	;@007AF
	push	es	;@007B0
	push	bp	;@007B1
	call	far ptr HANDLE_ADDRESS	;@007B2
	mov	al, byte ptr es:[bp+SYM_KIND]	;@007B7
	pop	bp	;@007BB
	pop	es	;@007BC
	and	al, 3Fh	;@007BD
	cmp	al, 5	;@007BF
	pop	ax	;@007C1
	ret	;@007C2

; IS_ADDRESS_SYMBOL: zero flag clear when the symbol AX stands for an address: any symbol but a
; segment, and a segment in MASM mode; in Ideal mode (MODE_FLAGS 1000h) an AT segment (alignment
; 0, always private) or a private or common segment aligned PARA or PAGE gives zero flag set.
IS_ADDRESS_SYMBOL:	push	ax	;@007C3
	push	es	;@007C4
	push	bp	;@007C5
	call	far ptr HANDLE_ADDRESS	;@007C6
	mov	al, byte ptr es:[bp+SYM_KIND]	;@007CB
	and	al, 3Fh	;@007CF
	cmp	al, 5	;@007D1
	jne	@@2	;@007D3
	test	word ptr ds:[MODE_FLAGS], 1000h	;@007D5
	je	@@3	;@007DB
	mov	al, byte ptr es:[bp+SEG_ATTR]	;@007DD
	and	al, 1Ch	;@007E1
	je	@@1	;@007E3
	cmp	al, 18h	;@007E5
	jne	@@2	;@007E7
@@1:	mov	al, byte ptr es:[bp+SEG_ATTR]	;@007E9
	and	al, 0E0h	;@007ED
	je	@@2	;@007EF
	cmp	al, 60h	;@007F1
	je	@@2	;@007F3
	cmp	al, 80h	;@007F5
@@2:	pop	bp	;@007F7
	pop	es	;@007F8
	pop	ax	;@007F9
	ret	;@007FA
@@3:	xor	al, al	;@007FB
	dec	al	;@007FD
	pop	bp	;@007FF
	pop	es	;@00800
	pop	ax	;@00801
	ret	;@00802
; IS_DEFINED_BODY: IS_DEFINED_NAME's test by the symbol AX's kind: zero flag clear when defined: a
; label, or a text macro, macro, structure, register, = equate or alias whose data block is
; defined (DATA_FLAGS bit 0), or any other kind but 0Bh and 10h; an undefined symbol gives zero
; flag and gets UNDEF_FLAGS 1 (bit 0, as NOTE_UNDEFINED_REF_3 gives it). AX and ES:BP kept.
IS_DEFINED_BODY:	push	ax	;@00803
	push	es	;@00804
	push	bp	;@00805
	call	far ptr HANDLE_ADDRESS	;@00806
	mov	al, byte ptr es:[bp+SYM_KIND]	;@0080B
	and	al, 3Fh	;@0080F
	test	al, 20h	;@00811
	jne	@@4	;@00813
	cmp	al, 0	;@00815
	je	@@2	;@00817
	cmp	al, 10h	;@00819
	je	@@3	;@0081B
	cmp	al, 0Bh	;@0081D
	je	@@3	;@0081F
	cmp	al, 2	;@00821
	je	@@1	;@00823
	cmp	al, 7	;@00825
	je	@@1	;@00827
	cmp	al, 3	;@00829
	je	@@1	;@0082B
	cmp	al, 1	;@0082D
	je	@@1	;@0082F
	cmp	al, 0Eh	;@00831
	je	@@1	;@00833
	cmp	al, 8	;@00835
	jne	@@4	;@00837
@@1:	push	bx	;@00839
	push	cx	;@0083A
	push	dx	;@0083B
	push	si	;@0083C
	push	di	;@0083D
	call	SYMBOL_DATA	;@0083E
	pop	di	;@00841
	pop	si	;@00842
	pop	dx	;@00843
	pop	cx	;@00844
	pop	bx	;@00845
	push	es	;@00846
	push	bp	;@00847
	call	far ptr HANDLE_ADDRESS	;@00848
	test	byte ptr es:[bp+DATA_FLAGS], 1	;@0084D
	pop	bp	;@00852
	pop	es	;@00853
	jmp	short @@4	;@00854
@@2:	or	byte ptr es:[bp+UNDEF_FLAGS], 1	;@00856
@@3:	xor	al, al	;@0085B
@@4:	pop	bp	;@0085D
	pop	es	;@0085E
	pop	ax	;@0085F
	ret	;@00860

; IS_SCOPED_SYMBOL: zero flag when the symbol AX has no local scope (SYM_SCOPE 0, a global name);
; clear when it belongs to a procedure's @@ scope.
IS_SCOPED_SYMBOL:	push	es	;@00861
	push	bp	;@00862
	call	far ptr HANDLE_ADDRESS	;@00863
	cmp	word ptr es:[bp+SYM_SCOPE], 0	;@00868
	pop	bp	;@0086D
	pop	es	;@0086E
	ret	;@0086F

; SYMBOL_REDEFINABLE: zero flag clear when the symbol AX may be defined again (+7 bit 6, an = equate).
SYMBOL_REDEFINABLE:	push	es	;@00870
	push	bp	;@00871
	call	far ptr HANDLE_ADDRESS	;@00872
	test	byte ptr es:[bp+SYM_KIND], 40h	;@00877
	pop	bp	;@0087C
	pop	es	;@0087D
	ret	;@0087E

; IS_REGISTER_SYMBOL: zero flag when the symbol AX is a register (kind 7).
IS_REGISTER_SYMBOL:	push	ax	;@0087F
	push	es	;@00880
	push	bp	;@00881
	call	far ptr HANDLE_ADDRESS	;@00882
	mov	al, byte ptr es:[bp+SYM_KIND]	;@00887
	pop	bp	;@0088B
	pop	es	;@0088C
	and	al, 3Fh	;@0088D
	cmp	al, 7	;@0088F
	pop	ax	;@00891
	ret	;@00892

; IS_RECORD: zero flag when the symbol AX is a record (kind 0Dh).
IS_RECORD:	push	ax	;@00893
	push	es	;@00894
	push	bp	;@00895
	call	far ptr HANDLE_ADDRESS	;@00896
	mov	al, byte ptr es:[bp+SYM_KIND]	;@0089B
	pop	bp	;@0089F
	pop	es	;@008A0
	and	al, 3Fh	;@008A1
	cmp	al, 0Dh	;@008A3
	pop	ax	;@008A5
	ret	;@008A6
; IS_TEXT_OR_ALIAS: zero flag when the symbol AX is of kind 1 or 0Eh (a text macro or an alias).
; TASM's source calls it IS_RECORD_AX, "IS_RECORD for the symbol AX", which does not fit the code.
IS_TEXT_OR_ALIAS:	push	ax	;@008A7
	push	es	;@008A8
	push	bp	;@008A9
	call	far ptr HANDLE_ADDRESS	;@008AA
	mov	al, byte ptr es:[bp+SYM_KIND]	;@008AF
	pop	bp	;@008B3
	pop	es	;@008B4
	and	al, 3Fh	;@008B5
	cmp	al, 1	;@008B7
	je	@@1	;@008B9
	cmp	al, 0Eh	;@008BB
@@1:	pop	ax	;@008BD
	ret	;@008BE

; IS_TEXT_MACRO: see the comment at IS_SEGMENT, above.
IS_TEXT_MACRO:	push	ax	;@008BF
	push	es	;@008C0
	push	bp	;@008C1
	call	far ptr HANDLE_ADDRESS	;@008C2
	mov	al, byte ptr es:[bp+SYM_KIND]	;@008C7
	pop	bp	;@008CB
	pop	es	;@008CC
	and	al, 3Fh	;@008CD
	cmp	al, 1	;@008CF
	pop	ax	;@008D1
	ret	;@008D2

; IS_RECORD_OR_STRUC: see the comment at IS_SEGMENT, above.
IS_RECORD_OR_STRUC:	push	ax	;@008D3
	push	es	;@008D4
	push	bp	;@008D5
	call	far ptr HANDLE_ADDRESS	;@008D6
	mov	al, byte ptr es:[bp+SYM_KIND]	;@008DB
	pop	bp	;@008DF
	pop	es	;@008E0
	and	al, 3Fh	;@008E1
	cmp	al, 0Dh	;@008E3
	je	@@1	;@008E5
	cmp	al, 3	;@008E7
@@1:	pop	ax	;@008E9
	ret	;@008EA
	push	ax	;@008EB
	push	es	;@008EC
	push	bp	;@008ED
	call	far ptr HANDLE_ADDRESS	;@008EE
	mov	al, byte ptr es:[bp+SYM_KIND]	;@008F3
	pop	bp	;@008F7
	pop	es	;@008F8
	and	al, 3Fh	;@008F9
	cmp	al, 4	;@008FB
	pop	ax	;@008FD
	ret	;@008FE

; IS_MACRO_WITH_BODY: zero flag when the symbol AX is a macro whose data has its body (+6 bit 0).
IS_MACRO_WITH_BODY:	push	ax	;@008FF
	push	es	;@00900
	push	bp	;@00901
	call	far ptr HANDLE_ADDRESS	;@00902
	mov	al, byte ptr es:[bp+SYM_KIND]	;@00907
	and	al, 3Fh	;@0090B
	cmp	al, 2	;@0090D
	pop	bp	;@0090F
	pop	es	;@00910
	pop	ax	;@00911
	je	@@1	;@00912
	ret	;@00914
@@1:	call	far ptr HANDLE_ADDRESS	;@00915
	push	ax	;@0091A
	push	bx	;@0091B
	push	cx	;@0091C
	push	dx	;@0091D
	push	si	;@0091E
	push	di	;@0091F
	call	SYMBOL_DATA	;@00920
	pop	di	;@00923
	pop	si	;@00924
	pop	dx	;@00925
	pop	cx	;@00926
	pop	bx	;@00927
	call	far ptr HANDLE_ADDRESS	;@00928
	test	byte ptr es:[bp+DATA_FLAGS], 1	;@0092D
	je	@@2	;@00932
	xor	al, al	;@00934
	pop	ax	;@00936
	ret	;@00937
@@2:	xor	al, al	;@00938
	dec	al	;@0093A
	pop	ax	;@0093C
	ret	;@0093D

; MAKE_GLOBAL: the symbol ES:BP declared GLOBAL with the kind BL and type AX, in the current segment.
MAKE_GLOBAL:	mov	byte ptr es:[bp+UNDEF_KIND], bl	;@0093E
	mov	word ptr es:[bp+UNDEF_TYPE], ax	;@00942
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@00946
	mov	word ptr es:[bp+UNDEF_SEGMENT], ax	;@00949
	or	byte ptr es:[bp+UNDEF_FLAGS], 40h	;@0094D
	ret	;@00952
; GLOBAL_TYPE: the kind and type a GLOBAL declaration gave the undefined symbol ES:BP (BL =
; UNDEF_KIND, AX = UNDEF_TYPE), BH its segment's size (0 none, 1 16-bit, 2 USE32); the symbol is
; marked used (UNDEF_FLAGS 80h).
GLOBAL_TYPE:	xor	bh, bh	;@00953
	mov	cx, word ptr es:[bp+UNDEF_SEGMENT]	;@00955
	jcxz	@@2	;@00959
	push	es	;@0095B
	push	bp	;@0095C
	mov	ax, cx	;@0095D
	call	far ptr HANDLE_ADDRESS	;@0095F
	inc	bh	;@00964
	test	byte ptr es:[bp+SEG_ATTR], 1	;@00966
	je	@@1	;@0096B
	inc	bh	;@0096D
@@1:	pop	bp	;@0096F
	pop	es	;@00970
@@2:	mov	bl, byte ptr es:[bp+UNDEF_KIND]	;@00971
	mov	ax, word ptr es:[bp+UNDEF_TYPE]	;@00975
	or	byte ptr es:[bp+UNDEF_FLAGS], 80h	;@00979
	ret	;@0097E

; CHECK_MACRO_NAME, CHECK_FIELD_NAME, CHECK_RECORD_NAME, CHECK_STRUC_NAME: a name being declared
; must be new or already of that kind: macro (2), record field (0Ah), record (0Dh), structure (3);
; else ERROR_SYMBOL_KIND. A new name that is a reserved word only gets the warning of
; CHECK_RESERVED_WORD. (Segments are kind 5, groups 6.)
CHECK_MACRO_NAME:	mov	bh, byte ptr es:[bp+SYM_KIND]	;@0097F
	and	bh, 3Fh	;@00983
	je	@@1	;@00986
	cmp	bh, 2	;@00988
	jne	@@2	;@0098B
	ret	;@0098D
@@1:	mov	bh, 9	;@0098E
	jmp	CHECK_RESERVED_WORD	;@00990
@@2:	jmp	ERROR_SYMBOL_KIND	;@00993

; NEW_REPEAT_BLOCK: a block for a REPT, IRP, IRPC or % expansion: the source place it starts at.
NEW_REPEAT_BLOCK:	call	ALLOC_SYMBOL_DATA	;@00996
	call	far ptr HANDLE_ADDRESS	;@00999
	mov	ax, word ptr ds:[LINE_SOURCE]	;@0099E
	mov	word ptr es:[bp+DATA_SOURCE], ax	;@009A1
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@009A5
	mov	word ptr es:[bp+DATA_LINE], ax	;@009A8
	mov	byte ptr es:[bp+DATA_FLAGS], 0	;@009AC
	call	FREE_MACRO_BODY	;@009B1
	or	byte ptr es:[bp+DATA_FLAGS], 1	;@009B4
	ret	;@009B9
; FREE_PARAGRAPH: free the repeat block at ES:BP (one paragraph) once its expansion is done.
FREE_PARAGRAPH:	call	far ptr ADDRESS_HANDLE	;@009BA
	mov	dx, 1	;@009BF
	call	far ptr FREE_BLOCK	;@009C2
	ret	;@009C7

; DEFINE_MACRO_SYMBOL, DEFINE_RECORD_SYMBOL, DEFINE_STRUC_SYMBOL: make the symbol ES:BP a macro
; (kind 2), a record or a structure, and set ES:BP to its data block for this definition: a new
; symbol gets its first block, the handle after the symbol entry's own (its second paragraph;
; VALUE_BLOCK_FIRST, just before VALUE_BLOCK_INIT); one already defined gets a new block in the first pass or
; the block of this source place in later passes (VALUE_BLOCK_AGAIN). DEFINE_MACRO_SYMBOL
; then empties that block (FREE_MACRO_BODY: a defined block's old body and parameter list freed);
; the _2 entries mark it defined (DATA_FLAGS bit 0).
DEFINE_MACRO_SYMBOL:	mov	bx, offset VALUE_BLOCK_AGAIN	;@009C8
	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@009CB
	jne	@@1	;@009D0
	or	byte ptr es:[bp+SYM_KIND], 2	;@009D2
	mov	bx, offset VALUE_BLOCK_FIRST	;@009D7
@@1:	call	bx	;@009DA
	call	far ptr HANDLE_ADDRESS	;@009DC
	jmp	FREE_MACRO_BODY	;@009E1
; DEFINE_MACRO_SYMBOL_2: DEFINE_MACRO_SYMBOL, then the macro's block ES:BP marked defined (+6).
DEFINE_MACRO_SYMBOL_2:	call	DEFINE_MACRO_SYMBOL	;@009E4
	or	byte ptr es:[bp+DATA_FLAGS], 1	;@009E7
	ret	;@009EC

; ADD_MACRO_ARG, ADD_MACRO_LOCAL, ADD_MACRO_NAME: add a dummy argument (or a LOCAL name) to the
; macro ES:BP's list: "Duplicate dummy argument" when it is there.
ADD_MACRO_ARG:	xor	bl, bl	;@009ED
	jmp	short ADD_MACRO_NAME	;@009EF
ADD_MACRO_LOCAL:	mov	bl, 1	;@009F1
; ADD_MACRO_NAME: the shared body, BL = 0 for an argument or 1 for a LOCAL name: add the name AX
; to the list at ES:BP+0Ah, or "Duplicate dummy argument" when it is there.
ADD_MACRO_NAME:	mov	dx, ax	;@009F3
	mov	di, bp	;@009F5
	add	di, 0Ah	;@009F7
@@1:	mov	cx, word ptr es:[di]	;@009FA
	jcxz	@@2	;@009FD
	mov	ax, cx	;@009FF
	call	far ptr HANDLE_ADDRESS	;@00A01
	cmp	word ptr es:[bp+MPARAM_SYMBOL], dx	;@00A06
	je	@@3	;@00A0A
	mov	di, bp	;@00A0C
	add	di, 0	;@00A0E
	jmp	@@1	;@00A11
@@2:	call	ALLOC_SYMBOL_DATA	;@00A13
	mov	word ptr es:[di], ax	;@00A16
	call	far ptr HANDLE_ADDRESS	;@00A19
	xor	ax, ax	;@00A1E
	mov	word ptr es:[bp+MPARAM_TEXT_LENGTH], ax	;@00A20
	mov	word ptr es:[bp+MPARAM_NEXT], ax	;@00A24
	mov	word ptr es:[bp+MPARAM_SYMBOL], dx	;@00A28
	mov	byte ptr es:[bp+MPARAM_LOCAL], bl	;@00A2C
	ret	;@00A30
@@3:	mov	di, dx	;@00A31
	mov	cx, 1046h	;@00A33
	jmp	ERROR_REPORT	;@00A36

; MACRO_STORE_LINE: keep the line at SI (to its carriage return, which is kept) in a new handle
; and append the handle and length to the body list (MAC_BODY, four lines to a block) of the macro
; data block ES:BP; a line whose first non-blank characters are ";;" is left out whole (a ";;"
; later in a line is kept).
MACRO_STORE_LINE:	mov	bx, si	;@00A39
	xor	cx, cx	;@00A3B
@@1:	inc	cx	;@00A3D
	lodsb	;@00A3E
	cmp	al, 0Dh	;@00A3F
	je	@@3	;@00A41
	cmp	al, 20h	;@00A43
	jbe	@@1	;@00A45
	cmp	word ptr [si-1], 3B3Bh	;@00A47
	je	@@7	;@00A4C
@@2:	inc	cx	;@00A4E
	lodsb	;@00A4F
	cmp	al, 0Dh	;@00A50
	jne	@@2	;@00A52
@@3:	mov	ax, cx	;@00A54
	push	es	;@00A56
	push	bp	;@00A57
	call	far ptr ALLOC_HANDLE	;@00A58
	mov	dl, cl	;@00A5D
	inc	cx	;@00A5F
	shr	cx, 1	;@00A60
	mov	si, bx	;@00A62
	rep movsw	;@00A64
	mov	bx, ax	;@00A66
	pop	bp	;@00A68
	pop	es	;@00A69
	mov	di, bp	;@00A6A
	add	di, 8	;@00A6C
@@4:	mov	cx, word ptr es:[di]	;@00A6F
	jcxz	@@5	;@00A72
	mov	ax, cx	;@00A74
	call	far ptr HANDLE_ADDRESS	;@00A76
	cmp	byte ptr es:[bp+MBODY_COUNT], 4	;@00A7B
	jne	@@6	;@00A80
	mov	di, bp	;@00A82
	add	di, 0	;@00A84
	jmp	@@4	;@00A87
@@5:	call	ALLOC_SYMBOL_DATA	;@00A89
	mov	word ptr es:[di], ax	;@00A8C
	call	far ptr HANDLE_ADDRESS	;@00A8F
	xor	ax, ax	;@00A94
	mov	word ptr es:[bp+MBODY_NEXT], ax	;@00A96
	mov	byte ptr es:[bp+MBODY_COUNT], al	;@00A9A
@@6:	mov	al, byte ptr es:[bp+MBODY_COUNT]	;@00A9E
	shl	al, 1	;@00AA2
	add	al, byte ptr es:[bp+MBODY_COUNT]	;@00AA4
	cbw	;@00AA8
	add	ax, 4	;@00AA9
	inc	byte ptr es:[bp+MBODY_COUNT]	;@00AAC
	mov	di, ax	;@00AB0
	mov	word ptr es:[bp+di], bx	;@00AB2
	mov	byte ptr es:[bp+di+2], dl	;@00AB5
@@7:	ret	;@00AB9

; CHECK_STRUC_MEMBER_NAME, DEFINE_STRUC_MEMBER: a structure member's name must be new
; (CHECK_RESERVED_WORD) or a member (kind 4); make the symbol ES:BP a member of type code BL (20h
; added, MEMBER_KIND) and type CX (MEMBER_TYPE) at the location counter (MEMBER_OFFSET). A member
; already defined is checked to be the same ("Symbol already defined elsewhere" when not), unless
; PASS_FLAGS bit 2 or 3 is set, then its type and offset are stored again.
CHECK_STRUC_MEMBER_NAME:	mov	bh, byte ptr es:[bp+SYM_KIND]	;@00ABA
	and	bh, 3Fh	;@00ABE
	je	@@1	;@00AC1
	cmp	bh, 4	;@00AC3
	jne	@@2	;@00AC6
	ret	;@00AC8
@@1:	mov	bh, 1	;@00AC9
	jmp	CHECK_RESERVED_WORD	;@00ACB
@@2:	jmp	ERROR_SYMBOL_KIND	;@00ACE
DEFINE_STRUC_MEMBER:	or	bl, 20h	;@00AD1
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@00AD4
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@00AD7
	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@00ADB
	je	@@2	;@00AE0
	test	byte ptr ds:[PASS_FLAGS], 0Ch	;@00AE2
	jne	@@3	;@00AE7
	cmp	bl, byte ptr es:[bp+MEMBER_KIND]	;@00AE9
	jne	@@1	;@00AED
	cmp	cx, word ptr es:[bp+MEMBER_TYPE]	;@00AEF
	jne	@@1	;@00AF3
	cmp	ax, word ptr es:[bp+MEMBER_OFFSET]	;@00AF5
	jne	@@1	;@00AF9
	cmp	dx, word ptr es:[bp+MEMBER_OFFSET_HIGH]	;@00AFB
	jne	@@1	;@00AFF
	ret	;@00B01
@@1:	mov	cx, 1017h	;@00B02
	call	far ptr ADDRESS_HANDLE	;@00B05
	mov	di, ax	;@00B0A
	jmp	ERROR_REPORT	;@00B0C
@@2:	or	byte ptr es:[bp+SYM_KIND], 4	;@00B0F
	mov	byte ptr es:[bp+MEMBER_KIND], bl	;@00B14
@@3:	mov	word ptr es:[bp+MEMBER_TYPE], cx	;@00B18
	mov	word ptr es:[bp+MEMBER_OFFSET], ax	;@00B1C
	mov	word ptr es:[bp+MEMBER_OFFSET_HIGH], dx	;@00B20
	ret	;@00B24

; STRUC_MEMBER_FIELDS: the member ES:BP's offset DX:AX, kind BL, type CX.
STRUC_MEMBER_FIELDS:	mov	ax, word ptr es:[bp+MEMBER_OFFSET]	;@00B25
	mov	dx, word ptr es:[bp+MEMBER_OFFSET_HIGH]	;@00B29
	mov	bl, byte ptr es:[bp+MEMBER_KIND]	;@00B2D
	mov	cx, word ptr es:[bp+MEMBER_TYPE]	;@00B31
	ret	;@00B35

; CHECK_FIELD_NAME: see the comment at CHECK_MACRO_NAME, above.
CHECK_FIELD_NAME:	mov	bh, byte ptr es:[bp+SYM_KIND]	;@00B36
	and	bh, 3Fh	;@00B3A
	je	@@1	;@00B3D
	cmp	bh, 0Ah	;@00B3F
	jne	@@2	;@00B42
	ret	;@00B44
@@1:	mov	bh, 1	;@00B45
	jmp	CHECK_RESERVED_WORD	;@00B47
@@2:	jmp	ERROR_SYMBOL_KIND	;@00B4A

; DEFINE_RECORD_FIELD_2: make the symbol ES:BP a record field (kind 0Ah) of the record whose data
; block is AX (FIELD_RECORD), DH bits wide (FIELD_WIDTH), DL the width of the fields before it
; (FIELD_START; its shift is computed by RECORD_FIELD_SHIFT); a field already defined is checked
; to be the same ("Symbol already defined elsewhere" when not), unless PASS_FLAGS bit 2 or 3 is
; set, then stored again.
DEFINE_RECORD_FIELD_2:	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@00B4D
	je	@@2	;@00B52
	test	byte ptr ds:[PASS_FLAGS], 0Ch	;@00B54
	jne	@@3	;@00B59
	cmp	dl, byte ptr es:[bp+FIELD_START]	;@00B5B
	jne	@@1	;@00B5F
	cmp	dh, byte ptr es:[bp+FIELD_WIDTH]	;@00B61
	jne	@@1	;@00B65
	cmp	ax, word ptr es:[bp+FIELD_RECORD]	;@00B67
	jne	@@1	;@00B6B
	ret	;@00B6D
@@1:	mov	cx, 1017h	;@00B6E
	call	far ptr ADDRESS_HANDLE	;@00B71
	mov	di, ax	;@00B76
	jmp	ERROR_REPORT	;@00B78
@@2:	or	byte ptr es:[bp+SYM_KIND], 0Ah	;@00B7B
@@3:	mov	byte ptr es:[bp+FIELD_START], dl	;@00B80
	mov	byte ptr es:[bp+FIELD_WIDTH], dh	;@00B84
	mov	word ptr es:[bp+FIELD_RECORD], ax	;@00B88
	ret	;@00B8C

; RECORD_FIELD_SHIFT: DX:AX = the field ES:BP's shift within its record.
RECORD_FIELD_SHIFT:	push	es	;@00B8D
	push	bp	;@00B8E
	mov	ax, word ptr es:[bp+FIELD_RECORD]	;@00B8F
	call	far ptr HANDLE_ADDRESS	;@00B93
	mov	al, byte ptr es:[bp+REC_WIDTH]	;@00B98
	pop	bp	;@00B9C
	pop	es	;@00B9D
	sub	al, byte ptr es:[bp+FIELD_START]	;@00B9E
	sub	al, byte ptr es:[bp+FIELD_WIDTH]	;@00BA2
	xor	ah, ah	;@00BA6
	xor	dx, dx	;@00BA8
	ret	;@00BAA

; CHECK_RECORD_NAME: see the comment at CHECK_MACRO_NAME, above.
CHECK_RECORD_NAME:	mov	bh, byte ptr es:[bp+SYM_KIND]	;@00BAB
	and	bh, 3Fh	;@00BAF
	je	@@1	;@00BB2
	cmp	bh, 0Dh	;@00BB4
	jne	@@2	;@00BB7
	ret	;@00BB9
@@1:	mov	bh, 1	;@00BBA
	jmp	CHECK_RESERVED_WORD	;@00BBC
@@2:	jmp	ERROR_SYMBOL_KIND	;@00BBF

; DEFINE_RECORD_SYMBOL: see the comment at DEFINE_MACRO_SYMBOL, above.
DEFINE_RECORD_SYMBOL:	mov	bx, offset VALUE_BLOCK_AGAIN	;@00BC2
	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@00BC5
	jne	@@1	;@00BCA
	or	byte ptr es:[bp+SYM_KIND], 0Dh	;@00BCC
	mov	bx, offset VALUE_BLOCK_FIRST	;@00BD1
@@1:	call	bx	;@00BD4
	call	far ptr HANDLE_ADDRESS	;@00BD6
	test	byte ptr es:[bp+DATA_FLAGS], 1	;@00BDB
	jne	@@2	;@00BE0
	xor	ax, ax	;@00BE2
	mov	word ptr es:[bp+REC_FIELDS], ax	;@00BE4
	mov	word ptr es:[bp+REC_WIDTH], ax	;@00BE8
@@2:	ret	;@00BEC
; DEFINE_RECORD_SYMBOL_2: DEFINE_RECORD_SYMBOL, then the record's block ES:BP marked defined (+6).
DEFINE_RECORD_SYMBOL_2:	call	DEFINE_RECORD_SYMBOL	;@00BED
	or	byte ptr es:[bp+DATA_FLAGS], 1	;@00BF0
	ret	;@00BF5

; SET_RECORD_WIDTH: a record's width AX bits (+8): its type byte, word or doubleword (21h, 22h,
; 23h; +0Ch); with debug information (OPTION_FLAGS 4000h: /zi, or the undocumented /zz), when
; PASS_FLAGS bits 0-1 are clear, the debug type records of its fields and of the record itself
; (NEW_OBJ_RECORD_FIELD, NEW_OBJ_STRUC_TYPE).
SET_RECORD_WIDTH:	mov	bl, 21h	;@00BF6
	cmp	ax, 8	;@00BF8
	jbe	@@1	;@00BFB
	mov	bl, 22h	;@00BFD
	cmp	ax, 10h	;@00BFF
	jbe	@@1	;@00C02
	mov	bl, 23h	;@00C04
@@1:	mov	word ptr es:[bp+REC_WIDTH], ax	;@00C06
	mov	byte ptr es:[bp+REC_TYPE], bl	;@00C0A
	test	word ptr ds:[OPTION_FLAGS], 4000h	;@00C0E
	jne	@@2	;@00C14
	ret	;@00C16
@@2:	test	byte ptr ds:[PASS_FLAGS], 3	;@00C17
	jne	@@3	;@00C1C
	mov	cx, word ptr es:[bp+REC_FIELDS]	;@00C1E
	push	dx	;@00C22
	push	es	;@00C23
	push	bp	;@00C24
	call	@@4	;@00C25
	call	far ptr NEW_TYPE_INDEXES	;@00C28
	pop	bp	;@00C2D
	pop	es	;@00C2E
	mov	dx, bx	;@00C2F
	mov	word ptr es:[bp+REC_DEBUG_TYPE], dx	;@00C31
	mov	bl, byte ptr es:[bp+REC_TYPE]	;@00C35
	pop	ax	;@00C39
	call	far ptr HANDLE_ADDRESS	;@00C3A
	and	bl, 0DFh	;@00C3F
	xor	bh, bh	;@00C42
	mov	bl, byte ptr [bx+TYPE_SIZE_TABLE]	;@00C44
	push	si	;@00C48
	mov	si, bx	;@00C49
	push	es	;@00C4B
	push	bp	;@00C4C
	push	dx	;@00C4D
	call	SYMBOL_NAME	;@00C4E
	call	far ptr SMALL_ADDRESS_HANDLE	;@00C51
	xor	di, di	;@00C56
	pop	bp	;@00C58
	push	bp	;@00C59
	call	far ptr NEW_OBJ_STRUC_TYPE	;@00C5A
	pop	bx	;@00C5F
	pop	bp	;@00C60
	pop	es	;@00C61
	call	NOTE_STRUC_DEBUG_NAME	;@00C62
	pop	si	;@00C65
@@3:	ret	;@00C66
@@4:	jcxz	@@3	;@00C67
	mov	ax, cx	;@00C69
	call	far ptr HANDLE_ADDRESS	;@00C6B
	mov	cx, word ptr es:[bp+RFNODE_NEXT]	;@00C70
	push	es	;@00C74
	push	bp	;@00C75
	call	@@4	;@00C76
	pop	bp	;@00C79
	pop	es	;@00C7A
	mov	bl, byte ptr es:[bp+RFNODE_WIDTH]	;@00C7B
	and	bl, bl	;@00C7F
	je	@@3	;@00C81
	mov	ax, word ptr es:[bp+RFNODE_FIELD]	;@00C83
	call	far ptr HANDLE_ADDRESS	;@00C87
	push	si	;@00C8C
	call	SYMBOL_NAME	;@00C8D
	call	far ptr SMALL_ADDRESS_HANDLE	;@00C90
	mov	bp, word ptr ds:[DEBUG_TYPE_INDEXES+6]	;@00C95
	call	far ptr NEW_OBJ_RECORD_FIELD	;@00C99
	pop	si	;@00C9E
	ret	;@00C9F

; RECORD_DEFAULT_VALUE: DX:AX = a value of the record ES:BP, its fields' values packed together
; (the first field highest): for each field the routine SI is called with DX:AX its default
; (RFNODE_DEFAULT) and returns the value to use in DX:AX, which is cut to the field's width.
RECORD_DEFAULT_VALUE:	call	SYMBOL_DATA	;@00CA0
	call	far ptr HANDLE_ADDRESS	;@00CA3
	xor	ax, ax	;@00CA8
	xor	dx, dx	;@00CAA
	mov	cx, word ptr es:[bp+REC_FIELDS]	;@00CAC
@@1:	jcxz	@@4	;@00CB0
	push	ax	;@00CB2
	mov	ax, cx	;@00CB3
	call	far ptr HANDLE_ADDRESS	;@00CB5
	pop	ax	;@00CBA
	xor	di, di	;@00CBB
	xor	cx, cx	;@00CBD
	mov	bl, byte ptr es:[bp+RFNODE_WIDTH]	;@00CBF
	and	bl, bl	;@00CC3
	je	@@3	;@00CC5
@@2:	shl	ax, 1	;@00CC7
	rcl	dx, 1	;@00CC9
	stc	;@00CCB
	rcl	cx, 1	;@00CCC
	rcl	di, 1	;@00CCE
	dec	bl	;@00CD0
	jne	@@2	;@00CD2
@@3:	push	word ptr es:[bp+RFNODE_NEXT]	;@00CD4
	push	ax	;@00CD8
	push	dx	;@00CD9
	push	cx	;@00CDA
	push	di	;@00CDB
	push	si	;@00CDC
	mov	ax, word ptr es:[bp+RFNODE_DEFAULT]	;@00CDD
	mov	dx, word ptr es:[bp+RFNODE_DEFAULT+2]	;@00CE1
	call	si	;@00CE5
	pop	si	;@00CE7
	pop	di	;@00CE8
	pop	cx	;@00CE9
	and	cx, ax	;@00CEA
	and	di, dx	;@00CEC
	pop	dx	;@00CEE
	pop	ax	;@00CEF
	or	ax, cx	;@00CF0
	or	dx, di	;@00CF2
	pop	cx	;@00CF4
	jmp	@@1	;@00CF5
@@4:	ret	;@00CF7

; RECORD_TYPE_INFO: a record's width (AX), type code BL (21h..23h) and debug type index BP, from
; its data block when it is defined (called after IS_RECORD) (formerly STRUC_DEFAULT_INFO).
RECORD_TYPE_INFO:	call	SYMBOL_DATA	;@00CF8
	call	far ptr HANDLE_ADDRESS	;@00CFB
	test	byte ptr es:[bp+DATA_FLAGS], 1	;@00D00
	je	@@1	;@00D05
	mov	ax, word ptr es:[bp+REC_WIDTH]	;@00D07
	mov	bl, byte ptr es:[bp+REC_TYPE]	;@00D0B
	mov	bp, word ptr es:[bp+REC_DEBUG_TYPE]	;@00D0F
@@1:	ret	;@00D13

; CHECK_STRUC_NAME: see the comment at CHECK_MACRO_NAME, above.
CHECK_STRUC_NAME:	mov	bh, byte ptr es:[bp+SYM_KIND]	;@00D14
	and	bh, 3Fh	;@00D18
	je	@@1	;@00D1B
	cmp	bh, 3	;@00D1D
	jne	@@2	;@00D20
	ret	;@00D22
@@1:	mov	bh, 9	;@00D23
	jmp	CHECK_RESERVED_WORD	;@00D25
@@2:	jmp	ERROR_SYMBOL_KIND	;@00D28

; DEFINE_STRUC_SYMBOL: make the symbol ES:BP a structure (kind 3) (see DEFINE_MACRO_SYMBOL);
; ES:BP its data block; when that is not yet defined, its default value's data entry (STRUCD_ITEM,
; +8) and member list (STRUCD_MEMBERS, +0Ah) are cleared.
DEFINE_STRUC_SYMBOL:	mov	bx, offset VALUE_BLOCK_AGAIN	;@00D2B
	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@00D2E
	jne	@@1	;@00D33
	or	byte ptr es:[bp+SYM_KIND], 3	;@00D35
	mov	bx, offset VALUE_BLOCK_FIRST	;@00D3A
@@1:	call	bx	;@00D3D
	call	far ptr HANDLE_ADDRESS	;@00D3F
	test	byte ptr es:[bp+DATA_FLAGS], 1	;@00D44
	jne	@@2	;@00D49
	xor	ax, ax	;@00D4B
	mov	word ptr es:[bp+STRUCD_MEMBERS], ax	;@00D4D
	mov	word ptr es:[bp+STRUCD_ITEM], ax	;@00D51
@@2:	ret	;@00D55

; STRUC_TYPE_ITEM: STRUC: the structure ES:BP defined (DEFINE_STRUC_SYMBOL, ES:BP its data block)
; and AX its data entry (STRUCD_ITEM): made (NEW_DATA_ENTRY, a stand-alone entry with the next
; debug type index) when the data block is not yet defined, which is then marked defined; an
; existing one has its contents freed (FAR_FREE_OBJ_CHILDREN) when PASS_FLAGS bit 2 or 3 is set,
; to be made again.
STRUC_TYPE_ITEM:	call	DEFINE_STRUC_SYMBOL	;@00D56
	test	byte ptr es:[bp+DATA_FLAGS], 1	;@00D59
	je	@@2	;@00D5E
	mov	ax, word ptr es:[bp+STRUCD_ITEM]	;@00D60
	test	byte ptr ds:[PASS_FLAGS], 0Ch	;@00D64
	je	@@1	;@00D69
	push	es	;@00D6B
	push	bp	;@00D6C
	push	ax	;@00D6D
	call	far ptr FAR_FREE_OBJ_CHILDREN	;@00D6E
	pop	ax	;@00D73
	pop	bp	;@00D74
	pop	es	;@00D75
@@1:	ret	;@00D76
@@2:	push	es	;@00D77
	push	bp	;@00D78
	xor	ax, ax	;@00D79
	call	far ptr NEW_DATA_ENTRY	;@00D7B
	pop	bp	;@00D80
	pop	es	;@00D81
	mov	word ptr es:[bp+STRUCD_ITEM], ax	;@00D82
	or	byte ptr es:[bp+DATA_FLAGS], 1	;@00D86
	ret	;@00D8B

; STRUC_DATA_ITEM: AX = the structure symbol ES:BP's data entry (STRUCD_ITEM, made by
; STRUC_TYPE_ITEM), the item that carries its size (+10h, STRUCTURE_SIZE) and debug type index
; (+14h, STRUCTURE_TYPE); zero flag clear when the structure is defined (DATA_FLAGS bit 0); ES:BP
; is left at the data block (formerly STRUC_TYPE_INDEX).
STRUC_DATA_ITEM:	call	SYMBOL_DATA	;@00D8C
	call	far ptr HANDLE_ADDRESS	;@00D8F
	test	byte ptr es:[bp+DATA_FLAGS], 1	;@00D94
	mov	ax, word ptr es:[bp+STRUCD_ITEM]	;@00D99
	ret	;@00D9D

; ADD_RECORD_FIELD, ADD_STRUC_MEMBER: ADD_RECORD_FIELD appends the field AX (width BL, default
; DI:CX) to the field list (REC_FIELDS) of the record data block ES:BP; ADD_STRUC_MEMBER appends
; the member AX (type code BL, 20h added; type symbol DX; offset the location counter) to the
; member list (STRUCD_MEMBERS) of the structure symbol ES:BP's data block. An entry already in the
; list is checked instead (the field's default; the member's offset, type code and type): "Symbol
; already defined elsewhere" when it differs.
ADD_RECORD_FIELD:	push	cx	;@00D9E
	push	di	;@00D9F
	mov	dx, ax	;@00DA0
	mov	di, bp	;@00DA2
	add	di, 0Ah	;@00DA4
@@1:	mov	cx, word ptr es:[di]	;@00DA7
	jcxz	@@2	;@00DAA
	mov	ax, cx	;@00DAC
	call	far ptr HANDLE_ADDRESS	;@00DAE
	cmp	word ptr es:[bp+RFNODE_FIELD], dx	;@00DB3
	je	@@3	;@00DB7
	mov	di, bp	;@00DB9
	add	di, 0	;@00DBB
	jmp	@@1	;@00DBE
@@2:	call	ALLOC_SYMBOL_DATA	;@00DC0
	mov	word ptr es:[di], ax	;@00DC3
	call	far ptr HANDLE_ADDRESS	;@00DC6
	xor	ax, ax	;@00DCB
	mov	word ptr es:[bp+RFNODE_NEXT], ax	;@00DCD
	mov	word ptr es:[bp+RFNODE_FIELD], dx	;@00DD1
	mov	byte ptr es:[bp+RFNODE_WIDTH], bl	;@00DD5
	pop	word ptr es:[bp+RFNODE_DEFAULT+2]	;@00DD9
	pop	word ptr es:[bp+RFNODE_DEFAULT]	;@00DDD
	ret	;@00DE1
@@3:	pop	di	;@00DE2
	pop	cx	;@00DE3
	cmp	cx, word ptr es:[bp+RFNODE_DEFAULT]	;@00DE4
	jne	@@4	;@00DE8
	cmp	di, word ptr es:[bp+RFNODE_DEFAULT+2]	;@00DEA
	jne	@@4	;@00DEE
	ret	;@00DF0
@@4:	mov	cx, 1017h	;@00DF1
	jmp	ERROR_REPORT	;@00DF4
ADD_STRUC_MEMBER:	or	bl, 20h	;@00DF7
	push	ax	;@00DFA
	push	bx	;@00DFB
	push	dx	;@00DFC
	call	SYMBOL_DATA	;@00DFD
	call	far ptr HANDLE_ADDRESS	;@00E00
	pop	dx	;@00E05
	pop	bx	;@00E06
	pop	ax	;@00E07
	push	dx	;@00E08
	mov	dx, ax	;@00E09
	mov	di, bp	;@00E0B
	add	di, 0Ah	;@00E0D
@@1:	mov	cx, word ptr es:[di]	;@00E10
	jcxz	@@2	;@00E13
	mov	ax, cx	;@00E15
	call	far ptr HANDLE_ADDRESS	;@00E17
	cmp	word ptr es:[bp+SMNODE_MEMBER], dx	;@00E1C
	je	@@3	;@00E20
	mov	di, bp	;@00E22
	add	di, 0	;@00E24
	jmp	@@1	;@00E27
@@2:	call	ALLOC_SYMBOL_DATA	;@00E29
	mov	word ptr es:[di], ax	;@00E2C
	call	far ptr HANDLE_ADDRESS	;@00E2F
	xor	ax, ax	;@00E34
	mov	word ptr es:[bp+SMNODE_NEXT], ax	;@00E36
	mov	word ptr es:[bp+SMNODE_MEMBER], dx	;@00E3A
	mov	byte ptr es:[bp+SMNODE_KIND], bl	;@00E3E
	pop	word ptr es:[bp+SMNODE_TYPE]	;@00E42
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@00E46
	mov	word ptr es:[bp+SMNODE_OFFSET], ax	;@00E49
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@00E4D
	mov	word ptr es:[bp+SMNODE_OFFSET+2], ax	;@00E50
	ret	;@00E54
@@3:	mov	di, dx	;@00E55
	pop	dx	;@00E57
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@00E58
	cmp	ax, word ptr es:[bp+SMNODE_OFFSET]	;@00E5B
	jne	@@4	;@00E5F
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@00E61
	cmp	ax, word ptr es:[bp+SMNODE_OFFSET+2]	;@00E64
	jne	@@4	;@00E68
	cmp	bl, byte ptr es:[bp+SMNODE_KIND]	;@00E6A
	jne	@@4	;@00E6E
	cmp	dx, word ptr es:[bp+SMNODE_TYPE]	;@00E70
	jne	@@4	;@00E74
	ret	;@00E76
@@4:	mov	cx, 1017h	;@00E77
	jmp	ERROR_REPORT	;@00E7A

; FIND_STRUC_MEMBER: the member AX of the structure symbol ES:BP: zero flag set (nothing else) when
; the structure is not defined; else zero flag clear with BL the member's type code (20h set), CX
; its type symbol and DX:AX its offset; a name not in the member list is "ID not member of
; structure", with BL 20h and DX:AX 0.
FIND_STRUC_MEMBER:	push	ax	;@00E7D
	call	SYMBOL_DATA	;@00E7E
	pop	di	;@00E81
	call	far ptr HANDLE_ADDRESS	;@00E82
	test	byte ptr es:[bp+DATA_FLAGS], 1	;@00E87
	je	@@3	;@00E8C
	mov	cx, word ptr es:[bp+STRUCD_MEMBERS]	;@00E8E
@@1:	jcxz	@@2	;@00E92
	mov	ax, cx	;@00E94
	call	far ptr HANDLE_ADDRESS	;@00E96
	mov	cx, word ptr es:[bp+SMNODE_NEXT]	;@00E9B
	cmp	word ptr es:[bp+SMNODE_MEMBER], di	;@00E9F
	jne	@@1	;@00EA3
	mov	bl, byte ptr es:[bp+SMNODE_KIND]	;@00EA5
	mov	cx, word ptr es:[bp+SMNODE_TYPE]	;@00EA9
	mov	ax, word ptr es:[bp+SMNODE_OFFSET]	;@00EAD
	mov	dx, word ptr es:[bp+SMNODE_OFFSET+2h]	;@00EB1
	and	di, di	;@00EB5
	ret	;@00EB7
@@2:	mov	cx, 104Ch	;@00EB8
	call	ERROR_REPORT	;@00EBB
	mov	bl, 20h	;@00EBE
	xor	ax, ax	;@00EC0
	xor	dx, dx	;@00EC2
	and	bl, bl	;@00EC4
@@3:	ret	;@00EC6

; FOR_EACH_STRUC_MEMBER, FOR_EACH_RECORD_FIELD: the routine SI called for each member of the
; structure ES:BP (with ES:BP the member, DX:AX its offset, BL its type code, CX its type symbol),
; or each field of the record ES:BP (with ES:BP the field, CL its width, CH its shift).
FOR_EACH_STRUC_MEMBER:	call	SYMBOL_DATA	;@00EC7
	call	far ptr HANDLE_ADDRESS	;@00ECA
	mov	cx, word ptr es:[bp+STRUCD_MEMBERS]	;@00ECF
@@1:	jcxz	@@2	;@00ED3
	mov	ax, cx	;@00ED5
	call	far ptr HANDLE_ADDRESS	;@00ED7
	mov	ax, word ptr es:[bp+SMNODE_OFFSET]	;@00EDC
	mov	dx, word ptr es:[bp+SMNODE_OFFSET+2h]	;@00EE0
	mov	bl, byte ptr es:[bp+SMNODE_KIND]	;@00EE4
	mov	cx, word ptr es:[bp+SMNODE_TYPE]	;@00EE8
	push	word ptr es:[bp+SMNODE_NEXT]	;@00EEC
	push	ax	;@00EF0
	mov	ax, word ptr es:[bp+SMNODE_MEMBER]	;@00EF1
	call	far ptr HANDLE_ADDRESS	;@00EF5
	pop	ax	;@00EFA
	push	si	;@00EFB
	call	si	;@00EFC
	pop	si	;@00EFE
	pop	cx	;@00EFF
	jmp	@@1	;@00F00
@@2:	ret	;@00F02
FOR_EACH_RECORD_FIELD:	call	SYMBOL_DATA	;@00F03
	call	far ptr HANDLE_ADDRESS	;@00F06
	mov	bl, byte ptr es:[bp+REC_WIDTH]	;@00F0B
	mov	cx, word ptr es:[bp+REC_FIELDS]	;@00F0F
@@1:	jcxz	@@2	;@00F13
	mov	ax, cx	;@00F15
	call	far ptr HANDLE_ADDRESS	;@00F17
	push	word ptr es:[bp+RFNODE_NEXT]	;@00F1C
	mov	ax, word ptr es:[bp+RFNODE_FIELD]	;@00F20
	call	far ptr HANDLE_ADDRESS	;@00F24
	mov	cl, byte ptr es:[bp+FIELD_WIDTH]	;@00F29
	mov	ch, bl	;@00F2D
	sub	ch, byte ptr es:[bp+FIELD_START]	;@00F2F
	sub	ch, cl	;@00F33
	push	bx	;@00F35
	push	si	;@00F36
	call	si	;@00F37
	pop	si	;@00F39
	pop	bx	;@00F3A
	pop	cx	;@00F3B
	jmp	@@1	;@00F3C
@@2:	ret	;@00F3E
; CHECK_FIELD_NAME_KIND: the symbol ES:BP as the name of a label kept per source place (kind 0Fh,
; MLABEL_*; not a record field, those are kind 0Ah): undefined goes to CHECK_RESERVED_WORD, kind 0Fh
; is fine (zero flag), any other kind goes to ERROR_SYMBOL_KIND (inferred).
CHECK_FIELD_NAME_KIND:	mov	bl, byte ptr es:[bp+SYM_KIND]	;@00F3F
	and	bl, 3Fh	;@00F43
	je	@@1	;@00F46
	cmp	bl, 0Fh	;@00F48
	jne	@@2	;@00F4B
	ret	;@00F4D
@@1:	mov	bh, 1	;@00F4E
	jmp	CHECK_RESERVED_WORD	;@00F50
@@2:	jmp	ERROR_SYMBOL_KIND	;@00F53
; NEW_RECORD_FIELD: the label ES:BP kept per source place (kind 0Fh; despite the name, not a record
; field) defined here: a new instance block (INST_*: the place, segment, location, CS's assumed
; segment) for this place, linked in source order from MLABEL_FIRST and MLABEL_CURRENT; "Symbol
; already defined elsewhere" for a second one at a place, "CS unreachable from current segment"
; (5Dh) when CS_ASSUMED_SEGMENT fails (inferred).
NEW_RECORD_FIELD:	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@00F56
	jne	@@3	;@00F5B
	or	byte ptr es:[bp+SYM_KIND], 0Fh	;@00F5D
	call	SYMBOL_POOL_ALLOC	;@00F62
	mov	word ptr es:[bp+MLABEL_FIRST], ax	;@00F65
@@1:	mov	word ptr es:[bp+MLABEL_CURRENT], ax	;@00F69
	call	far ptr HANDLE_ADDRESS	;@00F6D
	mov	word ptr es:[bp+INST_NEXT], 0	;@00F72
	mov	ax, word ptr ds:[SCOPE_START_LINE]	;@00F78
	mov	word ptr es:[bp+INST_LINE], ax	;@00F7B
	mov	ax, word ptr ds:[SCOPE_START_SOURCE]	;@00F7F
	mov	word ptr es:[bp+INST_SOURCE], ax	;@00F82
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@00F86
	mov	word ptr es:[bp+INST_SEGMENT], ax	;@00F89
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@00F8D
	mov	word ptr es:[bp+INST_OFFSET], ax	;@00F90
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@00F94
	mov	word ptr es:[bp+INST_OFFSET_HIGH], ax	;@00F97
	push	es	;@00F9B
	push	bp	;@00F9C
	call	CS_ASSUMED_SEGMENT	;@00F9D
	pop	bp	;@00FA0
	pop	es	;@00FA1
	je	@@2	;@00FA2
	push	bx	;@00FA4
	mov	cx, 5Dh	;@00FA5
	call	ERROR_REPORT	;@00FA8
	pop	bx	;@00FAB
@@2:	mov	word ptr es:[bp+INST_CS_SEGMENT], ax	;@00FAC
	mov	word ptr es:[bp+INST_CS_FRAME], bx	;@00FB0
	ret	;@00FB4
@@3:	mov	cx, word ptr es:[bp+MLABEL_CURRENT]	;@00FB5
	test	byte ptr ds:[PASS_FLAGS], 0Fh	;@00FB9
	jne	@@6	;@00FBE
	push	es	;@00FC0
	push	bp	;@00FC1
	mov	ax, cx	;@00FC2
	call	far ptr HANDLE_ADDRESS	;@00FC4
	mov	ax, word ptr ds:[SCOPE_START_LINE]	;@00FC9
	cmp	ax, word ptr es:[bp+INST_LINE]	;@00FCC
	jne	@@4	;@00FD0
	mov	ax, word ptr ds:[SCOPE_START_SOURCE]	;@00FD2
	cmp	ax, word ptr es:[bp+INST_SOURCE]	;@00FD5
	je	@@5	;@00FD9
@@4:	call	SYMBOL_POOL_ALLOC	;@00FDB
	mov	word ptr es:[bp+INST_NEXT], ax	;@00FDE
	pop	bp	;@00FE2
	pop	es	;@00FE3
	jmp	@@1	;@00FE4
@@5:	pop	bp	;@00FE6
	pop	es	;@00FE7
	call	far ptr ADDRESS_HANDLE	;@00FE8
	mov	di, ax	;@00FED
	mov	cx, 1017h	;@00FEF
	jmp	ERROR_REPORT	;@00FF2
@@6:	test	byte ptr ds:[PASS_FLAGS], 3	;@00FF5
	jne	@@9	;@00FFA
	push	es	;@00FFC
	push	bp	;@00FFD
	mov	ax, cx	;@00FFE
	call	far ptr HANDLE_ADDRESS	;@01000
	mov	ax, word ptr ds:[SCOPE_START_LINE]	;@01005
	mov	dx, word ptr ds:[SCOPE_START_SOURCE]	;@01008
	mov	cx, word ptr es:[bp+INST_LINE]	;@0100C
	mov	di, word ptr es:[bp+INST_SOURCE]	;@01010
	call	far ptr COMPARE_SOURCE_POSITIONS	;@01014
	jb	@@11	;@01019
@@7:	je	@@10	;@0101B
	mov	cx, word ptr es:[bp+INST_NEXT]	;@0101D
	jcxz	@@4	;@01021
	call	far ptr ADDRESS_HANDLE	;@01023
	mov	bx, ax	;@01028
	mov	ax, cx	;@0102A
	call	far ptr HANDLE_ADDRESS	;@0102C
@@8:	mov	ax, word ptr ds:[SCOPE_START_LINE]	;@01031
	mov	dx, word ptr ds:[SCOPE_START_SOURCE]	;@01034
	mov	cx, word ptr es:[bp+INST_LINE]	;@01038
	mov	di, word ptr es:[bp+INST_SOURCE]	;@0103C
	call	far ptr COMPARE_SOURCE_POSITIONS	;@01040
	jae	@@7	;@01045
	call	far ptr ADDRESS_HANDLE	;@01047
	mov	dx, ax	;@0104C
	call	SYMBOL_POOL_ALLOC	;@0104E
	pop	bp	;@01051
	pop	es	;@01052
	push	ax	;@01053
	push	bx	;@01054
	push	dx	;@01055
	call	@@1	;@01056
	pop	word ptr es:[bp+INST_NEXT]	;@01059
	pop	ax	;@0105D
	call	far ptr HANDLE_ADDRESS	;@0105E
	pop	word ptr es:[bp+INST_NEXT]	;@01063
@@9:	ret	;@01067
@@10:	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@01068
	mov	word ptr es:[bp+INST_OFFSET], ax	;@0106B
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@0106F
	mov	word ptr es:[bp+INST_OFFSET_HIGH], ax	;@01072
	call	far ptr ADDRESS_HANDLE	;@01076
	pop	bp	;@0107B
	pop	es	;@0107C
	mov	word ptr es:[bp+MLABEL_CURRENT], ax	;@0107D
	ret	;@01081
@@11:	pop	bp	;@01082
	pop	es	;@01083
	mov	ax, word ptr es:[bp+MLABEL_FIRST]	;@01084
	push	es	;@01088
	push	bp	;@01089
	call	far ptr HANDLE_ADDRESS	;@0108A
	mov	ax, word ptr ds:[SCOPE_START_LINE]	;@0108F
	mov	dx, word ptr ds:[SCOPE_START_SOURCE]	;@01092
	mov	cx, word ptr es:[bp+INST_LINE]	;@01096
	mov	di, word ptr es:[bp+INST_SOURCE]	;@0109A
	call	far ptr COMPARE_SOURCE_POSITIONS	;@0109E
	jae	@@8	;@010A3
	call	far ptr ADDRESS_HANDLE	;@010A5
	mov	dx, ax	;@010AA
	call	SYMBOL_POOL_ALLOC	;@010AC
	push	ax	;@010AF
	push	dx	;@010B0
	call	@@1	;@010B1
	pop	word ptr es:[bp+INST_NEXT]	;@010B4
	pop	ax	;@010B8
	pop	bp	;@010B9
	pop	es	;@010BA
	mov	word ptr es:[bp+MLABEL_FIRST], ax	;@010BB
	ret	;@010BF

; LABEL_DEFINED_HERE: the location of the kind 0Fh label ES:BP in the current scope. In the first
; pass (PASS_FLAGS bits 0-3 clear) zero flag clear when its current instance (MLABEL_CURRENT) was
; not made for the current scope (SCOPE_START_SOURCE, SCOPE_START_LINE). In later passes the
; instance in force at the current source line is looked up (COMPARE_SOURCE_POSITIONS along the
; chain from MLABEL_CURRENT, or from MLABEL_FIRST when the line is not after MLABEL_CURRENT's
; place: the last instance made before the line) and made MLABEL_CURRENT; when the line comes
; before the first instance, the last instance is used and MLABEL_CURRENT is left as it is. With
; zero flag set: SI its segment, DI the segment's group (when it has one; else the segment), DX:AX
; its offset, BL 1 (2 for a USE32 segment), CX and BP its CS assumption and frame (ES is then the
; instance's selector, so ES:BP no longer the label).
LABEL_DEFINED_HERE:	test	byte ptr ds:[PASS_FLAGS], 0Fh	;@010C0
	jne	@@2	;@010C5
	mov	ax, word ptr es:[bp+MLABEL_CURRENT]	;@010C7
	push	es	;@010CB
	push	bp	;@010CC
	call	far ptr HANDLE_ADDRESS	;@010CD
	mov	ax, word ptr es:[bp+INST_LINE]	;@010D2
	cmp	ax, word ptr ds:[SCOPE_START_LINE]	;@010D6
	jne	@@1	;@010DA
	mov	ax, word ptr es:[bp+INST_SOURCE]	;@010DC
	cmp	ax, word ptr ds:[SCOPE_START_SOURCE]	;@010E0
	je	@@6	;@010E4
@@1:	pop	bp	;@010E6
	pop	es	;@010E7
	ret	;@010E8
@@2:	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@010E9
	mov	dx, word ptr ds:[LINE_SOURCE]	;@010EC
	mov	cx, word ptr es:[bp+MLABEL_CURRENT]	;@010F0
	push	es	;@010F4
	push	bp	;@010F5
	mov	ax, cx	;@010F6
	call	far ptr HANDLE_ADDRESS	;@010F8
	mov	di, word ptr es:[bp+INST_SOURCE]	;@010FD
	mov	cx, word ptr es:[bp+INST_LINE]	;@01101
	call	far ptr COMPARE_SOURCE_POSITIONS	;@01105
	jae	@@3	;@0110A
	jmp	@@9	;@0110C
@@3:	jne	@@4	;@0110F
	jmp	@@9	;@01111
@@4:	mov	cx, word ptr es:[bp+INST_NEXT]	;@01114
	push	ax	;@01118
	call	far ptr ADDRESS_HANDLE	;@01119
	mov	bx, ax	;@0111E
	pop	ax	;@01120
	jcxz	@@5	;@01121
	mov	ax, cx	;@01123
	call	far ptr HANDLE_ADDRESS	;@01125
	mov	di, word ptr es:[bp+INST_SOURCE]	;@0112A
	mov	cx, word ptr es:[bp+INST_LINE]	;@0112E
	call	far ptr COMPARE_SOURCE_POSITIONS	;@01132
	je	@@5	;@01137
	jae	@@4	;@01139
@@5:	pop	bp	;@0113B
	pop	es	;@0113C
	mov	word ptr es:[bp+MLABEL_CURRENT], bx	;@0113D
	push	es	;@01141
	push	bp	;@01142
	mov	ax, bx	;@01143
	call	far ptr HANDLE_ADDRESS	;@01145
@@6:	mov	si, word ptr es:[bp+INST_SEGMENT]	;@0114A
	mov	di, si	;@0114E
	mov	ax, word ptr es:[bp+INST_OFFSET]	;@01150
	mov	dx, word ptr es:[bp+INST_OFFSET_HIGH]	;@01154
	push	es	;@01158
	push	bp	;@01159
	push	ax	;@0115A
	mov	ax, di	;@0115B
	call	far ptr HANDLE_ADDRESS	;@0115D
	test	byte ptr es:[bp+SEG_ATTR], 1	;@01162
	mov	bl, 1	;@01167
	je	@@7	;@01169
	inc	bl	;@0116B
@@7:	mov	ax, di	;@0116D
	call	far ptr HANDLE_ADDRESS	;@0116F
	pop	ax	;@01174
	cmp	word ptr es:[bp+SEG_GROUP], 0	;@01175
	je	@@8	;@0117A
	and	di, di	;@0117C
	je	@@8	;@0117E
	xor	di, di	;@01180
	mov	di, word ptr es:[bp+SEG_GROUP]	;@01182
@@8:	pop	bp	;@01186
	pop	es	;@01187
	pop	cx	;@01188
	pop	cx	;@01189
	mov	cx, word ptr es:[bp+INST_CS_SEGMENT]	;@0118A
	mov	bp, word ptr es:[bp+INST_CS_FRAME]	;@0118E
	ret	;@01192
@@9:	pop	bp	;@01193
	pop	es	;@01194
	mov	cx, word ptr es:[bp+MLABEL_FIRST]	;@01195
	push	es	;@01199
	push	bp	;@0119A
	push	ax	;@0119B
	mov	ax, cx	;@0119C
	call	far ptr HANDLE_ADDRESS	;@0119E
	pop	ax	;@011A3
	mov	di, word ptr es:[bp+INST_SOURCE]	;@011A4
	mov	cx, word ptr es:[bp+INST_LINE]	;@011A8
	call	far ptr COMPARE_SOURCE_POSITIONS	;@011AC
	jb	@@10	;@011B1
	jmp	@@4	;@011B3
@@10:	mov	cx, word ptr es:[bp+INST_NEXT]	;@011B6
	jcxz	@@6	;@011BA
	mov	ax, cx	;@011BC
	call	far ptr HANDLE_ADDRESS	;@011BE
	jmp	@@10	;@011C3

; CHECK_LABEL_NAME: a label's name ES:BP must be new (CHECK_RESERVED_WORD, BH 1) or already a
; label of the kind BL (20h added; BH then 0), for kind 2Ah also of the same type AX (LABEL_TYPE;
; BH then 2Ah); zero flag set when it may be defined, else ERROR_SYMBOL_KIND (zero flag clear).
CHECK_LABEL_NAME:	mov	bh, byte ptr es:[bp+SYM_KIND]	;@011C5
	and	bh, 3Fh	;@011C9
	je	@@2	;@011CC
	mov	cx, word ptr es:[bp+LABEL_TYPE]	;@011CE
	or	bl, 20h	;@011D2
	cmp	bl, bh	;@011D5
	jne	@@3	;@011D7
	cmp	bl, 2Ah	;@011D9
	jne	@@1	;@011DC
	cmp	ax, cx	;@011DE
	jne	@@3	;@011E0
	ret	;@011E2
@@1:	xor	bh, bh	;@011E3
	ret	;@011E5
@@2:	mov	bh, 1	;@011E6
	jmp	CHECK_RESERVED_WORD	;@011E8
@@3:	jmp	ERROR_SYMBOL_KIND	;@011EB

; DEFINE_COMM_SYMBOL, DEFINE_EXTRN_LABEL: make the symbol ES:BP a communal variable (count DI:CX,
; LABEL_LENGTH) or an EXTRN item's external label, of the kind BL (20h added) and type AX
; (LABEL_TYPE). A new one gets its kind and its object item (NEW_OBJ_COMM or NEW_OBJ_EXTERN, with
; its debug type from DEBUG_TYPE) as its offset, at the current segment or, outside any segment,
; the symbol's own handle (SET_SYMBOL_LOCATION). One already defined must be at that same segment,
; else ERROR_EXTRN_ALREADY_DEFINED. The save of LABEL_LENGTH around SET_SYMBOL_LOCATION (@0124E)
; is TASM's es:[LABEL_LENGTH], without BP, so it misses the symbol and a new communal's
; LABEL_LENGTH is left at 1 (NEW_OBJ_COMM has already been given the count).
DEFINE_COMM_SYMBOL:	mov	word ptr es:[bp+LABEL_LENGTH], cx	;@011EE
	mov	word ptr es:[bp+LABEL_LENGTH_HIGH], di	;@011F2
	mov	word ptr es:[bp+LABEL_TYPE], ax	;@011F6
	or	bl, 20h	;@011FA
	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@011FD
	jne	@@3	;@01202
	or	byte ptr es:[bp+SYM_KIND], bl	;@01204
	push	bx	;@01208
	push	dx	;@01209
	push	si	;@0120A
	mov	ax, word ptr es:[bp+LABEL_TYPE]	;@0120B
	call	DEBUG_TYPE	;@0120F
	pop	di	;@01212
	pop	ax	;@01213
	pop	cx	;@01214
	push	es	;@01215
	push	bp	;@01216
	mov	si, ax	;@01217
	mov	cl, byte ptr es:[bp+SYM_NUMBER+1h]	;@01219
	rol	cl, 1	;@0121D
	and	cl, 1	;@0121F
	add	cl, byte ptr es:[bp+SYM_NAME_LENGTH]	;@01222
	mov	ax, word ptr es:[bp+SYM_NAME_HANDLE]	;@01226
	push	bx	;@0122A
	mov	bx, word ptr es:[bp+LABEL_LENGTH]	;@0122B
	mov	dx, word ptr es:[bp+LABEL_LENGTH_HIGH]	;@0122F
	pop	bp	;@01233
	call	far ptr NEW_OBJ_COMM	;@01234
	pop	bp	;@01239
	pop	es	;@0123A
	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@0123B
	and	cx, cx	;@0123F
	jne	@@1	;@01241
	push	ax	;@01243
	call	far ptr ADDRESS_HANDLE	;@01244
	mov	cx, ax	;@01249
	pop	ax	;@0124B
@@1:	xor	dx, dx	;@0124C
	push	word ptr es:[LABEL_LENGTH]	;@0124E
	push	word ptr es:[LABEL_LENGTH_HIGH]	;@01253
	call	SET_SYMBOL_LOCATION	;@01258
	pop	word ptr es:[LABEL_LENGTH_HIGH]	;@0125B
	pop	word ptr es:[LABEL_LENGTH]	;@01260
@@2:	ret	;@01265
@@3:	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@01266
	and	cx, cx	;@0126A
	jne	@@4	;@0126C
	call	far ptr ADDRESS_HANDLE	;@0126E
	mov	cx, ax	;@01273
@@4:	cmp	cx, word ptr es:[bp+LABEL_SEGMENT]	;@01275
	je	@@2	;@01279
	jmp	short ERROR_EXTRN_ALREADY_DEFINED	;@0127B
DEFINE_EXTRN_LABEL:	mov	di, word ptr ds:[CURRENT_SEGMENT]	;@0127D
	mov	cx, di	;@01281
	mov	word ptr es:[bp+LABEL_TYPE], ax	;@01283
	or	bl, 20h	;@01287
	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@0128A
	jne	@@2	;@0128F
	or	byte ptr es:[bp+SYM_KIND], bl	;@01291
	push	cx	;@01295
	call	DEBUG_TYPE	;@01296
	mov	cl, byte ptr es:[bp+SYM_NUMBER+1h]	;@01299
	rol	cl, 1	;@0129D
	and	cl, 1	;@0129F
	add	cl, byte ptr es:[bp+SYM_NAME_LENGTH]	;@012A2
	push	es	;@012A6
	push	bp	;@012A7
	push	si	;@012A8
	mov	ax, word ptr es:[bp+SYM_NAME_HANDLE]	;@012A9
	mov	bp, bx	;@012AD
	call	far ptr NEW_OBJ_EXTERN	;@012AF
	pop	si	;@012B4
	pop	bp	;@012B5
	pop	es	;@012B6
	pop	cx	;@012B7
	and	cx, cx	;@012B8
	jne	@@1	;@012BA
	push	ax	;@012BC
	call	far ptr ADDRESS_HANDLE	;@012BD
	mov	cx, ax	;@012C2
	pop	ax	;@012C4
@@1:	xor	dx, dx	;@012C5
	jmp	short SET_SYMBOL_LOCATION	;@012C7
@@2:	and	cx, cx	;@012C9
	jne	@@3	;@012CB
	call	far ptr ADDRESS_HANDLE	;@012CD
	mov	cx, ax	;@012D2
@@3:	cmp	cx, word ptr es:[bp+LABEL_SEGMENT]	;@012D4
	jne	ERROR_EXTRN_ALREADY_DEFINED	;@012D8
	ret	;@012DA
; ERROR_EXTRN_ALREADY_DEFINED: DEFINE_EXTRN_LABEL's and DEFINE_COMM_SYMBOL's "Symbol already
; defined elsewhere" (error 17h, with flags 9000h) for the symbol ES:BP, when it was declared in
; another segment.
ERROR_EXTRN_ALREADY_DEFINED:	mov	cx, 9017h	;@012DB
	call	far ptr ADDRESS_HANDLE	;@012DE
	mov	di, ax	;@012E3
	jmp	ERROR_REPORT	;@012E5

; DEFINE_HERE: give the symbol ES:BP of the kind BL (20h added; set when it is new) and type AX
; (LABEL_TYPE) the current location (CURRENT_SEGMENT, LOCATION_COUNTER) through
; SET_SYMBOL_LOCATION. For a symbol already defined: with PASS_FLAGS bit 2 the location is just
; set again; otherwise a different location is "Symbol already defined elsewhere", or with
; PASS_FLAGS bit 3 "Symbol redefined or moved between passes".
DEFINE_HERE:	mov	word ptr es:[bp+LABEL_TYPE], ax	;@012E8
	or	bl, 20h	;@012EC
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@012EF
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@012F2
	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@012F6
	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@012FA
	je	@@3	;@012FF
	test	byte ptr ds:[PASS_FLAGS], 4	;@01301
	jne	SET_SYMBOL_LOCATION	;@01306
	cmp	ax, word ptr es:[bp+LABEL_OFFSET]	;@01308
	jne	@@1	;@0130C
	cmp	dx, word ptr es:[bp+LABEL_OFFSET_HIGH]	;@0130E
	jne	@@1	;@01312
	cmp	cx, word ptr es:[bp+LABEL_SEGMENT]	;@01314
	je	DEFINE_HERE_RET	;@01318
@@1:	mov	cx, 1017h	;@0131A
	test	byte ptr ds:[PASS_FLAGS], 8	;@0131D
	je	@@2	;@01322
	mov	cx, 108Eh	;@01324
@@2:	call	far ptr ADDRESS_HANDLE	;@01327
	mov	di, ax	;@0132C
	jmp	ERROR_REPORT	;@0132E
@@3:	or	byte ptr es:[bp+SYM_KIND], bl	;@01331

; SET_SYMBOL_LOCATION: the symbol ES:BP defined at segment CX, offset DX:AX, its length
; (LABEL_LENGTH) and size (LABEL_SIZE) set to 1; for a code label (types 7 to 9) the CS assumption
; (CS_ASSUMED_SEGMENT: AX, BX) is stored over the size by SET_SYMBOL_FRAME, through
; ERROR_CS_UNREACHABLE when CS cannot reach the current segment.
SET_SYMBOL_LOCATION:	mov	word ptr es:[bp+LABEL_SEGMENT], cx	;@01335
	mov	word ptr es:[bp+LABEL_OFFSET], ax	;@01339
	mov	word ptr es:[bp+LABEL_OFFSET_HIGH], dx	;@0133D
	xor	ax, ax	;@01341
	mov	word ptr es:[bp+LABEL_LENGTH], 1	;@01343
	mov	word ptr es:[bp+LABEL_LENGTH_HIGH], ax	;@01349
	mov	word ptr es:[bp+LABEL_SIZE], 1	;@0134D
	mov	word ptr es:[bp+LABEL_SIZE_HIGH], ax	;@01353
	mov	bl, byte ptr es:[bp+SYM_KIND]	;@01357
	and	bl, 0Fh	;@0135B
	cmp	bl, 7	;@0135E
	jb	DEFINE_HERE_RET	;@01361
	cmp	bl, 0Ah	;@01363
	jae	DEFINE_HERE_RET	;@01366
	push	es	;@01368
	push	bp	;@01369
	call	CS_ASSUMED_SEGMENT	;@0136A
	pop	bp	;@0136D
	pop	es	;@0136E
	jne	ERROR_CS_UNREACHABLE	;@0136F
; SET_SYMBOL_FRAME: SET_SYMBOL_LOCATION's tail: the symbol ES:BP's +14h:+16h := AX:BX (CS's
; assumed segment, or 0 after an error).
SET_SYMBOL_FRAME:	mov	word ptr es:[bp+LABEL_CS_SEGMENT], ax	;@01371
	mov	word ptr es:[bp+LABEL_CS_FRAME], bx	;@01375
; DEFINE_HERE_RET: SET_SYMBOL_LOCATION's return, shared by DEFINE_HERE for an unchanged label.
DEFINE_HERE_RET:	ret	;@01379
; ERROR_CS_UNREACHABLE: SET_SYMBOL_LOCATION's case of a code label whose segment CS cannot reach:
; "CS unreachable from current segment", then AX, BX stored all the same (SET_SYMBOL_FRAME); for
; an external or communal label (kind bit 10h) no error, and 0, 0 stored.
ERROR_CS_UNREACHABLE:	test	byte ptr es:[bp+SYM_KIND], 10h	;@0137A
	jne	@@1	;@0137F
	push	bx	;@01381
	mov	cx, 5Dh	;@01382
	call	ERROR_REPORT	;@01385
	pop	bx	;@01388
	jmp	SET_SYMBOL_FRAME	;@01389
@@1:	xor	ax, ax	;@0138B
	xor	bx, bx	;@0138D
	jmp	SET_SYMBOL_FRAME	;@0138F

; SET_SYMBOL_SIZE_LENGTH: the label ES:BP's size DX:AX (LABEL_SIZE; only for data types, below 7
; or from 0Ah, since a code label keeps its CS assumption there) and element count DI:CX
; (LABEL_LENGTH) (formerly SET_SYMBOL_TYPE).
SET_SYMBOL_SIZE_LENGTH:	mov	bl, byte ptr es:[bp+SYM_KIND]	;@01391
	and	bl, 0Fh	;@01395
	cmp	bl, 7	;@01398
	jb	@@1	;@0139B
	cmp	bl, 0Ah	;@0139D
	jb	@@2	;@013A0
@@1:	mov	word ptr es:[bp+LABEL_SIZE], ax	;@013A2
	mov	word ptr es:[bp+LABEL_SIZE_HIGH], dx	;@013A6
@@2:	mov	word ptr es:[bp+LABEL_LENGTH], cx	;@013AA
	mov	word ptr es:[bp+LABEL_LENGTH_HIGH], di	;@013AE
	ret	;@013B2

; LABEL_LOCATION: the label ES:BP's location: DX:AX its offset, SI its segment, DI its frame (the
; segment's group, when it has one, in Ideal mode or when MODEL_AND_LANGUAGE bit 0 is set; else
; the segment), BL 1 (2 for a USE32 segment). An external or communal label (kind bit 10h): SI the
; symbol's own handle, offset 0, DI its LABEL_SEGMENT; with no segment (LABEL_SEGMENT the symbol
; itself) BL 0 and carry set, nothing more. Outside Ideal mode BH is its type, and for a code label
; (types 7 to 9) carry clear with CX its CS assumption (LABEL_CS_SEGMENT) and BP that frame;
; otherwise carry set.
LABEL_LOCATION:	test	byte ptr es:[bp+SYM_KIND], 10h	;@013B3
	jne	@@7	;@013B8
	mov	si, word ptr es:[bp+LABEL_SEGMENT]	;@013BA
	mov	di, si	;@013BE
	mov	ax, word ptr es:[bp+LABEL_OFFSET]	;@013C0
	mov	dx, word ptr es:[bp+LABEL_OFFSET_HIGH]	;@013C4
@@1:	push	ax	;@013C8
	push	es	;@013C9
	push	bp	;@013CA
	mov	bl, 1	;@013CB
	and	di, di	;@013CD
	je	@@2	;@013CF
	mov	ax, di	;@013D1
	call	far ptr HANDLE_ADDRESS	;@013D3
	test	byte ptr es:[bp+SEG_ATTR], 1	;@013D8
	je	@@2	;@013DD
	inc	bl	;@013DF
@@2:	pop	bp	;@013E1
	pop	es	;@013E2
	pop	ax	;@013E3
	test	word ptr ds:[MODE_FLAGS], 1000h	;@013E4
	jne	@@3	;@013EA
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@013EC
	je	@@5	;@013F1
@@3:	push	ax	;@013F3
	push	es	;@013F4
	push	bp	;@013F5
	and	di, di	;@013F6
	je	@@4	;@013F8
	mov	ax, di	;@013FA
	call	far ptr HANDLE_ADDRESS	;@013FC
	cmp	word ptr es:[bp+SEG_GROUP], 0	;@01401
	je	@@4	;@01406
	mov	di, word ptr es:[bp+SEG_GROUP]	;@01408
@@4:	pop	bp	;@0140C
	pop	es	;@0140D
	pop	ax	;@0140E
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0140F
	jne	@@6	;@01415
@@5:	mov	bh, byte ptr es:[bp+SYM_KIND]	;@01417
	and	bh, 0Fh	;@0141B
	cmp	bh, 7	;@0141E
	jb	@@6	;@01421
	cmp	bh, 0Ah	;@01423
	jae	@@6	;@01426
	mov	cx, word ptr es:[bp+LABEL_SIZE]	;@01428
	mov	bp, word ptr es:[bp+LABEL_SIZE_HIGH]	;@0142C
	clc	;@01430
	ret	;@01431
@@6:	stc	;@01432
	ret	;@01433
@@7:	call	far ptr ADDRESS_HANDLE	;@01434
	mov	si, ax	;@01439
	xor	ax, ax	;@0143B
	xor	dx, dx	;@0143D
	mov	di, word ptr es:[bp+LABEL_SEGMENT]	;@0143F
	cmp	si, di	;@01443
	jne	@@1	;@01445
	xor	bl, bl	;@01447
	jmp	@@6	;@01449

; SYMBOL_SEGMENT: AX = the segment of the symbol ES:BP.
SYMBOL_SEGMENT:	mov	ax, word ptr es:[bp+LABEL_SEGMENT]	;@0144B
	ret	;@0144F

; CHECK_GROUP_NAME, DEFINE_GROUP_SYMBOL: a GROUP's name must be new or a group (kind 6); make it
; one.
CHECK_GROUP_NAME:	mov	bh, byte ptr es:[bp+SYM_KIND]	;@01450
	and	bh, 3Fh	;@01454
	je	@@1	;@01457
	cmp	bh, 6	;@01459
	jne	@@2	;@0145C
	ret	;@0145E
@@1:	mov	bh, 1	;@0145F
	jmp	CHECK_RESERVED_WORD	;@01461
@@2:	jmp	ERROR_SYMBOL_KIND	;@01464
DEFINE_GROUP_SYMBOL:	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@01467
	jne	@@1	;@0146C
	or	byte ptr es:[bp+SYM_KIND], 6	;@0146E
	mov	cl, byte ptr es:[bp+SYM_NAME_LENGTH]	;@01473
	xor	ch, ch	;@01477
	push	si	;@01479
	push	es	;@0147A
	push	bp	;@0147B
	les	di, dword ptr es:[bp+SYM_NAME]	;@0147C
	call	far ptr SMALL_ADDRESS_HANDLE	;@01480
	call	far ptr NEW_OBJ_GROUP	;@01485
	pop	bp	;@0148A
	pop	es	;@0148B
	pop	si	;@0148C
	mov	word ptr es:[bp+GRP_ITEM], ax	;@0148D
@@1:	ret	;@01491

; CHECK_SEGMENT_NAME: a SEGMENT's name must be new or a segment (kind 5, or 10h for one only
; named so far); else ERROR_SYMBOL_KIND.
CHECK_SEGMENT_NAME:	mov	bh, byte ptr es:[bp+SYM_KIND]	;@01492
	and	bh, 3Fh	;@01496
	je	@@2	;@01499
	cmp	bh, 10h	;@0149B
	je	@@1	;@0149E
	cmp	bh, 5	;@014A0
	jne	@@3	;@014A3
@@1:	ret	;@014A5
@@2:	mov	bh, 1	;@014A6
	jmp	CHECK_RESERVED_WORD	;@014A8
@@3:	jmp	ERROR_SYMBOL_KIND	;@014AB

; DEFINE_SEGMENT: make or reopen the segment ES:BP with the attributes BL (SEG_ATTR: alignment,
; combine, USE32), class AX (SEG_CLASS) and frame DI (SEG_FRAME; with BL bit 1 the segment it is
; placed in, whose attributes and class it takes). A segment already defined must have the same
; frame and, unless BL bit 1 is set, the same attributes and class, else "Segment attributes
; illegally redefined"; at the line that defined it its location counter starts at 0 again. A new
; one, or one only named in a GROUP (kind 10h), gets its SEGDEF item (NEW_OBJ_SEGMENT, SEG_ITEM),
; is added to its group's item (GROUP_ADD_SEGMENT), keeps its defining line (SEG_DEF_SOURCE,
; SEG_DEF_LINE) and becomes kind 5.
DEFINE_SEGMENT:	test	bl, 2	;@014AE
	je	@@1	;@014B1
	and	di, di	;@014B3
	je	@@1	;@014B5
	push	es	;@014B7
	push	bp	;@014B8
	mov	ax, di	;@014B9
	call	far ptr HANDLE_ADDRESS	;@014BB
	mov	bl, byte ptr es:[bp+SEG_ATTR]	;@014C0
	or	bl, 2	;@014C4
	mov	ax, word ptr es:[bp+SEG_CLASS]	;@014C7
	pop	bp	;@014CB
	pop	es	;@014CC
@@1:	mov	cx, ax	;@014CD
	mov	dl, byte ptr es:[bp+SYM_KIND]	;@014CF
	and	dl, 3Fh	;@014D3
	je	@@6	;@014D6
	cmp	dl, 10h	;@014D8
	je	@@7	;@014DB
	test	bl, 2	;@014DD
	jne	@@2	;@014E0
	cmp	bl, byte ptr es:[bp+SEG_ATTR]	;@014E2
	jne	@@3	;@014E6
	cmp	cx, word ptr es:[bp+SEG_CLASS]	;@014E8
	jne	@@3	;@014EC
@@2:	cmp	di, word ptr es:[bp+SEG_FRAME]	;@014EE
	je	@@4	;@014F2
@@3:	mov	cx, 51h	;@014F4
	call	ERROR_REPORT	;@014F7
@@4:	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@014FA
	mov	dx, word ptr ds:[LINE_SOURCE]	;@014FD
	mov	cx, word ptr es:[bp+SEG_DEF_LINE]	;@01501
	mov	di, word ptr es:[bp+SEG_DEF_SOURCE]	;@01505
	call	far ptr COMPARE_SOURCE_POSITIONS	;@01509
	jne	@@5	;@0150E
	xor	ax, ax	;@01510
	mov	word ptr es:[bp+SEG_LOCATION], ax	;@01512
	mov	word ptr es:[bp+SEG_LOCATION_HIGH], ax	;@01516
@@5:	ret	;@0151A
@@6:	mov	word ptr es:[bp+SEG_GROUP], 0	;@0151B
@@7:	mov	byte ptr es:[bp+SEG_ATTR], bl	;@01521
	mov	word ptr es:[bp+SEG_FRAME], di	;@01525
	mov	word ptr es:[bp+SEG_CLASS], cx	;@01529
	xor	ax, ax	;@0152D
	mov	byte ptr es:[bp+SEG_USED], al	;@0152F
	mov	word ptr es:[bp+SEG_LOCATION], ax	;@01533
	mov	word ptr es:[bp+SEG_LOCATION_HIGH], ax	;@01537
	push	es	;@0153B
	les	di, dword ptr es:[bp+SYM_NAME]	;@0153C
	call	far ptr SMALL_ADDRESS_HANDLE	;@01540
	pop	es	;@01545
	mov	dl, byte ptr es:[bp+SEG_ATTR]	;@01546
	mov	bx, word ptr es:[bp+SEG_FRAME]	;@0154A
	test	dl, 2	;@0154E
	je	@@8	;@01551
	and	bx, bx	;@01553
	je	@@8	;@01555
	push	es	;@01557
	push	bp	;@01558
	push	ax	;@01559
	mov	ax, bx	;@0155A
	call	far ptr HANDLE_ADDRESS	;@0155C
	pop	ax	;@01561
	mov	bx, word ptr es:[bp+SEG_ITEM]	;@01562
	pop	bp	;@01566
	pop	es	;@01567
@@8:	mov	dh, byte ptr es:[bp+SYM_NAME_LENGTH]	;@01568
	push	es	;@0156C
	push	bp	;@0156D
	push	si	;@0156E
	jcxz	@@9	;@0156F
	push	ax	;@01571
	mov	ax, cx	;@01572
	call	far ptr HANDLE_ADDRESS	;@01574
	push	es	;@01579
	les	di, dword ptr es:[bp+SYM_NAME]	;@0157A
	call	far ptr SMALL_ADDRESS_HANDLE	;@0157E
	pop	es	;@01583
	mov	si, ax	;@01584
	pop	ax	;@01586
	mov	ch, byte ptr es:[bp+SYM_NAME_LENGTH]	;@01587
@@9:	mov	cl, dh	;@0158B
	call	far ptr NEW_OBJ_SEGMENT	;@0158D
	pop	si	;@01592
	pop	bp	;@01593
	pop	es	;@01594
	mov	word ptr es:[bp+SEG_ITEM], ax	;@01595
	mov	cx, ax	;@01599
	mov	ax, word ptr es:[bp+SEG_GROUP]	;@0159B
	and	ax, ax	;@0159F
	je	@@10	;@015A1
	push	es	;@015A3
	push	bp	;@015A4
	push	si	;@015A5
	call	far ptr HANDLE_ADDRESS	;@015A6
	mov	ax, word ptr es:[bp+GRP_ITEM]	;@015AB
	call	far ptr GROUP_ADD_SEGMENT	;@015AF
	pop	si	;@015B4
	pop	bp	;@015B5
	pop	es	;@015B6
@@10:	mov	ax, word ptr ds:[LINE_SOURCE]	;@015B7
	mov	word ptr es:[bp+SEG_DEF_SOURCE], ax	;@015BA
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@015BE
	mov	word ptr es:[bp+SEG_DEF_LINE], ax	;@015C1
	and	byte ptr es:[bp+SYM_KIND], 0C0h	;@015C5
	or	byte ptr es:[bp+SYM_KIND], 5	;@015CA
	ret	;@015CF

; ADD_TO_GROUP: add the segment ES:BP to the group AX: "Symbol is not a segment or already part of
; group" when it cannot be.
ADD_TO_GROUP:	mov	bh, byte ptr es:[bp+SYM_KIND]	;@015D0
	and	bh, 3Fh	;@015D4
	je	@@3	;@015D7
	cmp	bh, 10h	;@015D9
	je	@@2	;@015DC
	cmp	bh, 5	;@015DE
	je	@@2	;@015E1
@@1:	mov	cx, 1027h	;@015E3
	call	far ptr ADDRESS_HANDLE	;@015E6
	mov	di, ax	;@015EB
	jmp	ERROR_REPORT	;@015ED
@@2:	cmp	word ptr es:[bp+SEG_GROUP], 0	;@015F0
	je	@@5	;@015F5
	cmp	ax, word ptr es:[bp+SEG_GROUP]	;@015F7
	jne	@@1	;@015FB
	cmp	bh, 10h	;@015FD
	ret	;@01600
@@3:	mov	bh, 1	;@01601
	push	ax	;@01603
	call	CHECK_RESERVED_WORD	;@01604
	pop	ax	;@01607
	jne	@@4	;@01608
	or	byte ptr es:[bp+SYM_KIND], 10h	;@0160A
	mov	word ptr es:[bp+SEG_GROUP], ax	;@0160F
@@4:	xor	al, al	;@01613
	ret	;@01615
@@5:	mov	word ptr es:[bp+SEG_GROUP], ax	;@01616
	cmp	bh, 10h	;@0161A
	je	@@6	;@0161D
	mov	cx, word ptr es:[bp+SEG_ITEM]	;@0161F
	push	es	;@01623
	push	bp	;@01624
	mov	ax, word ptr es:[bp+SEG_GROUP]	;@01625
	call	far ptr HANDLE_ADDRESS	;@01629
	mov	ax, word ptr es:[bp+GRP_ITEM]	;@0162E
	push	si	;@01632
	call	far ptr GROUP_ADD_SEGMENT	;@01633
	pop	si	;@01638
	pop	bp	;@01639
	pop	es	;@0163A
	xor	al, al	;@0163B
	dec	al	;@0163D
@@6:	ret	;@0163F

; SEGMENT_FRAME_SYMBOL: AX = the symbol a segment ES:BP is addressed through: its group when it is in one,
; else itself.
SEGMENT_FRAME_SYMBOL:	mov	al, byte ptr es:[bp+SYM_KIND]	;@01640
	and	al, 3Fh	;@01644
	cmp	al, 5	;@01646
	jne	@@1	;@01648
	mov	ax, word ptr es:[bp+SEG_GROUP]	;@0164A
	and	ax, ax	;@0164E
	je	@@1	;@01650
	ret	;@01652
@@1:	call	far ptr ADDRESS_HANDLE	;@01653
	ret	;@01658

; OUTERMOST_SEGMENT: AX = the segment ES:BP, or the segment it lies in (+16h) when it is nested.
OUTERMOST_SEGMENT:	mov	al, byte ptr es:[bp+SYM_KIND]	;@01659
	and	al, 3Fh	;@0165D
	cmp	al, 5	;@0165F
	jne	@@1	;@01661
	test	byte ptr es:[bp+SEG_ATTR], 2	;@01663
	je	@@1	;@01668
	mov	ax, word ptr es:[bp+SEG_FRAME]	;@0166A
	and	ax, ax	;@0166E
	je	@@1	;@01670
	call	far ptr HANDLE_ADDRESS	;@01672
	jmp	OUTERMOST_SEGMENT	;@01677
@@1:	call	far ptr ADDRESS_HANDLE	;@01679
	ret	;@0167E

; SEGMENT_FRAME: CX = the frame of the segment ES:BP: its group (SEG_GROUP, when it has one) in
; Ideal mode (MODE_FLAGS 1000h) or when MODEL_AND_LANGUAGE bit 0 is set, else the segment itself
; (its handle); AX = the segment's handle.
SEGMENT_FRAME:	call	far ptr ADDRESS_HANDLE	;@0167F
	test	word ptr ds:[MODE_FLAGS], 1000h	;@01684
	jne	@@1	;@0168A
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@0168C
	je	@@2	;@01691
@@1:	mov	cx, word ptr es:[bp+SEG_GROUP]	;@01693
	jcxz	@@2	;@01697
	ret	;@01699
@@2:	push	ax	;@0169A
	call	far ptr ADDRESS_HANDLE	;@0169B
	mov	cx, ax	;@016A0
	pop	ax	;@016A2
	ret	;@016A3

; SEGMENT_FIELDS: the segment ES:BP's group (BX, SEG_GROUP), attributes (CL, SEG_ATTR), frame (AX,
; SEG_FRAME) and class (DI, SEG_CLASS).
SEGMENT_FIELDS:	mov	bx, word ptr es:[bp+SEG_GROUP]	;@016A4
	mov	cl, byte ptr es:[bp+SEG_ATTR]	;@016A8
	mov	ax, word ptr es:[bp+SEG_FRAME]	;@016AC
	mov	di, word ptr es:[bp+SEG_CLASS]	;@016B0
	ret	;@016B4

; SEGMENT_AND_GROUP: AX = the segment ES:BP's SEGDEF object item (SEG_ITEM), CX its group's GRPDEF
; item (GRP_ITEM), or the segment's item again when it has no group.
SEGMENT_AND_GROUP:	mov	ax, word ptr es:[bp+SEG_ITEM]	;@016B5
	mov	cx, word ptr es:[bp+SEG_GROUP]	;@016B9
	jcxz	@@1	;@016BD
	push	ax	;@016BF
	mov	ax, cx	;@016C0
	call	far ptr HANDLE_ADDRESS	;@016C2
	pop	ax	;@016C7
	mov	cx, word ptr es:[bp+GRP_ITEM]	;@016C8
	ret	;@016CC
@@1:	mov	cx, ax	;@016CD
	ret	;@016CF

; SEGMENT_SAVE_LOCATION, SEGMENT_LOCATION: a segment symbol's location counter (DX:AX), saved
; while another segment is open, and fetched again.
SEGMENT_SAVE_LOCATION:	mov	word ptr es:[bp+SEG_LOCATION], ax	;@016D0
	mov	word ptr es:[bp+SEG_LOCATION_HIGH], dx	;@016D4
	ret	;@016D8
SEGMENT_LOCATION:	mov	ax, word ptr es:[bp+SEG_LOCATION]	;@016D9
	mov	dx, word ptr es:[bp+SEG_LOCATION_HIGH]	;@016DD
	ret	;@016E1

; CHECK_EXTERN_NAME, CHECK_EQUATE_NAME, CHECK_EQUATE_NAME_2, CHECK_ALIAS_NAME, CHECK_TEXT_NAME: a
; name being declared must be new or already of the kind: external (9), numeric equate (8 =, 0Ch
; EQU), alias (0Eh), text macro (1). A new name goes to CHECK_RESERVED_WORD (a reserved word only
; gets a warning), another kind to ERROR_SYMBOL_KIND; zero flag set when the name may be declared
; (CHECK_TEXT_NAME's AL and flag for a register's name: see its own comment). The symbol kinds are
; those of the symbol table's listing (the writers' table SYMTAB_VALUE_WRITERS).
CHECK_EXTERN_NAME:	mov	bh, byte ptr es:[bp+SYM_KIND]	;@016E2
	and	bh, 3Fh	;@016E6
	je	@@1	;@016E9
	cmp	bh, 9	;@016EB
	jne	@@2	;@016EE
	ret	;@016F0
@@1:	mov	bh, 1	;@016F1
	jmp	CHECK_RESERVED_WORD	;@016F3
@@2:	jmp	ERROR_SYMBOL_KIND	;@016F6

; DEFINE_EXTERN_SYMBOL, DEFINE_NUMERIC_EQUATE, DEFINE_TEXT_SYMBOL: make the symbol ES:BP an
; external (kind 9, its EXTDEF item from NEW_OBJ_EXTERN in EXT_ITEM; nothing when it is one
; already), a numeric EQU of the operand AX, or a text macro (see DEFINE_TEXT_SYMBOL).
; DEFINE_NUMERIC_EQUATE: a new name becomes kind 0Ch with the value in EQU_VALUE
; (STORE_EQUATE_VALUE); an EQU again must have the same value ("Symbol already defined
; elsewhere") unless PASS_FLAGS bit 2 or 3 is set, and is stored again; EQU of a = equate (kind 8)
; is that error in Ideal mode, and in MASM mode is accepted only with the same value (nothing
; stored).
DEFINE_EXTERN_SYMBOL:	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@016F9
	jne	@@1	;@016FE
	or	byte ptr es:[bp+SYM_KIND], 9	;@01700
	mov	cl, byte ptr es:[bp+SYM_NUMBER+1h]	;@01705
	rol	cl, 1	;@01709
	and	cx, 1	;@0170B
	add	cl, byte ptr es:[bp+SYM_NAME_LENGTH]	;@0170E
	push	si	;@01712
	push	es	;@01713
	push	bp	;@01714
	mov	ax, word ptr es:[bp+SYM_NAME_HANDLE]	;@01715
	xor	bp, bp	;@01719
	call	far ptr NEW_OBJ_EXTERN	;@0171B
	pop	bp	;@01720
	pop	es	;@01721
	pop	si	;@01722
	mov	word ptr es:[bp+EXT_ITEM], ax	;@01723
@@1:	ret	;@01727
CHECK_EQUATE_NAME:	mov	bh, byte ptr es:[bp+SYM_KIND]	;@01728
	and	bh, 3Fh	;@0172C
	je	@@2	;@0172F
	cmp	bh, 0Ch	;@01731
	je	@@1	;@01734
	cmp	bh, 8	;@01736
	jne	@@3	;@01739
@@1:	ret	;@0173B
@@2:	mov	bh, 1	;@0173C
	jmp	CHECK_RESERVED_WORD	;@0173E
@@3:	jmp	ERROR_SYMBOL_KIND	;@01741
DEFINE_NUMERIC_EQUATE:	mov	bl, byte ptr es:[bp+SYM_KIND]	;@01744
	and	bl, 3Fh	;@01748
	je	STORE_EQUATE_VALUE	;@0174B
	cmp	bl, 8	;@0174D
	jne	@@1	;@01750
	test	word ptr ds:[MODE_FLAGS], 1000h	;@01752
	jne	@@3	;@01758
	push	ax	;@0175A
	call	SYMBOL_DATA	;@0175B
	pop	bx	;@0175E
	push	es	;@0175F
	push	bp	;@01760
	call	far ptr HANDLE_ADDRESS	;@01761
	mov	di, bp	;@01766
	add	di, 8	;@01768
	mov	ax, bx	;@0176B
	call	SAME_VALUE	;@0176D
	pop	bp	;@01770
	pop	es	;@01771
	jne	@@3	;@01772
	ret	;@01774
@@1:	test	byte ptr ds:[PASS_FLAGS], 0Ch	;@01775
	jne	@@2	;@0177A
	push	es	;@0177C
	push	bp	;@0177D
	push	ax	;@0177E
	mov	di, bp	;@0177F
	add	di, 0Eh	;@01781
	call	SAME_VALUE	;@01784
	pop	ax	;@01787
	pop	bp	;@01788
	pop	es	;@01789
	jne	@@3	;@0178A
@@2:	mov	di, bp	;@0178C
	add	di, 0Eh	;@0178E
	jmp	STORE_VALUE_INDIRECT	;@01791
@@3:	call	far ptr ADDRESS_HANDLE	;@01794
	mov	di, ax	;@01799
	mov	cx, 1017h	;@0179B
	jmp	ERROR_REPORT	;@0179E
; STORE_EQUATE_VALUE, LOAD_EQUATE_VALUE: a numeric equate's value (+0Eh) stored, or loaded.
STORE_EQUATE_VALUE	label	near
@@4:	or	byte ptr es:[bp+SYM_KIND], 0Ch	;@017A1
	mov	di, bp	;@017A6
	add	di, 0Eh	;@017A8
	jmp	STORE_VALUE	;@017AB
LOAD_EQUATE_VALUE:	mov	di, bp	;@017AE
	add	di, 0Eh	;@017B0
	jmp	LOAD_VALUE	;@017B3
CHECK_ALIAS_NAME:	mov	bh, byte ptr es:[bp+SYM_KIND]	;@017B6
	and	bh, 3Fh	;@017BA
	je	@@1	;@017BD
	cmp	bh, 0Eh	;@017BF
	jne	@@2	;@017C2
	ret	;@017C4
@@1:	mov	bh, 5	;@017C5
	jmp	CHECK_RESERVED_WORD	;@017C7
@@2:	jmp	ERROR_SYMBOL_KIND	;@017CA
; DEFINE_EQU: make the symbol ES:BP an alias (kind 0Eh) of the symbol AX: error 34h when AX
; is the symbol itself; in pass 1 a different target is "Symbol already defined elsewhere".
DEFINE_EQU:	push	ax	;@017CD
	call	far ptr ADDRESS_HANDLE	;@017CE
	mov	di, ax	;@017D3
	pop	ax	;@017D5
	cmp	ax, di	;@017D6
	jne	@@1	;@017D8
	mov	cx, 1034h	;@017DA
	jmp	ERROR_REPORT	;@017DD
@@1:	push	ax	;@017E0
	mov	bx, offset VALUE_BLOCK_AGAIN	;@017E1
	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@017E4
	jne	@@2	;@017E9
	or	byte ptr es:[bp+SYM_KIND], 0Eh	;@017EB
	mov	bx, offset VALUE_BLOCK_FIRST	;@017F0
@@2:	call	bx	;@017F3
	pop	bx	;@017F5
	call	far ptr HANDLE_ADDRESS	;@017F6
	test	byte ptr es:[bp+DATA_FLAGS], 1	;@017FB
	je	@@3	;@01800
	test	byte ptr ds:[PASS_FLAGS], 0Ch	;@01802
	jne	@@4	;@01807
	cmp	bx, word ptr es:[bp+ALIAS_SYMBOL]	;@01809
	je	@@5	;@0180D
	call	far ptr ADDRESS_HANDLE	;@0180F
	mov	di, ax	;@01814
	mov	cx, 1017h	;@01816
	jmp	ERROR_REPORT	;@01819
@@3:	or	byte ptr es:[bp+DATA_FLAGS], 1	;@0181C
@@4:	mov	word ptr es:[bp+ALIAS_SYMBOL], bx	;@01821
@@5:	ret	;@01825

; ALIAS_TARGET, TEXT_MACRO_VALUE: an alias's target (AX), and a text macro's text (AX handle, CX
; length), from the symbol's data block.
ALIAS_TARGET:	call	SYMBOL_DATA	;@01826
	call	far ptr HANDLE_ADDRESS	;@01829
	test	byte ptr es:[bp+DATA_FLAGS], 1	;@0182E
	mov	ax, word ptr es:[bp+ALIAS_SYMBOL]	;@01833
	ret	;@01837

; CHECK_TEXT_NAME: see the comment at CHECK_EXTERN_NAME, above.
CHECK_TEXT_NAME:	mov	bh, byte ptr es:[bp+SYM_KIND]	;@01838
	and	bh, 3Fh	;@0183C
	je	@@1	;@0183F
	cmp	bh, 1	;@01841
	jne	@@3	;@01844
	ret	;@01846
@@1:	mov	bh, 3	;@01847
	call	CHECK_RESERVED_WORD	;@01849
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0184C
	jne	@@2	;@01852
	mov	ax, word ptr es:[bp+SYM_TOKEN]	;@01854
	call	REGISTER_INDEX	;@01858
	jb	@@2	;@0185B
	xor	al, al	;@0185D
	dec	al	;@0185F
	ret	;@01861
@@2:	xor	al, al	;@01862
	ret	;@01864
@@3:	jmp	ERROR_SYMBOL_KIND	;@01865
; STORE_TEXT_MACRO: make the symbol ES:BP a text macro (kind 1, set when it was undefined) of the CX
; characters at BX, in its data block for this source place: when that block is already defined and
; PASS_FLAGS 0Ch is clear, a different text is "Symbol already defined elsewhere" and the same text
; changes nothing; when it is defined and 0Ch is set, the old text and tokens are freed; then the
; text is kept in a handle (TEXT_HANDLE, TEXT_LENGTH) and tokenized into TEXT_TOKENS (the text ended
; with a carriage return at BX+CX for the lexer).
STORE_TEXT_MACRO:	mov	word ptr ds:[LINE_SCAN_POS], bx	;@01868
	add	bx, cx	;@0186C
	mov	byte ptr [bx], 0Dh	;@0186E
	xor	ax, ax	;@01871
	mov	word ptr ds:[TOKENS_END], ax	;@01873
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al	;@01876
	push	cx	;@01879
	mov	bx, offset VALUE_BLOCK_AGAIN	;@0187A
	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@0187D
	jne	@@1	;@01882
	or	byte ptr es:[bp+SYM_KIND], 1	;@01884
	mov	bx, offset VALUE_BLOCK_FIRST	;@01889
@@1:	call	bx	;@0188C
	pop	cx	;@0188E
	push	ax	;@0188F
	call	far ptr ADDRESS_HANDLE	;@01890
	mov	di, ax	;@01895
	pop	ax	;@01897
	call	far ptr HANDLE_ADDRESS	;@01898
	test	byte ptr es:[bp+DATA_FLAGS], 1	;@0189D
	je	@@7	;@018A2
	test	byte ptr ds:[PASS_FLAGS], 0Ch	;@018A4
	jne	@@4	;@018A9
	cmp	cx, word ptr es:[bp+TEXT_LENGTH]	;@018AB
	jne	@@3	;@018AF
	jcxz	@@2	;@018B1
	mov	ax, word ptr es:[bp+TEXT_HANDLE]	;@018B3
	push	di	;@018B7
	call	far ptr SMALL_HANDLE_ADDRESS	;@018B8
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@018BD
	repe cmpsb	;@018C1
	pop	di	;@018C3
	jne	@@3	;@018C4
@@2:	ret	;@018C6
@@3:	mov	cx, 1017h	;@018C7
	jmp	ERROR_REPORT	;@018CA
@@4:	push	cx	;@018CD
	mov	dx, word ptr es:[bp+TEXT_LENGTH]	;@018CE
	and	dx, dx	;@018D2
	je	@@5	;@018D4
	mov	ax, word ptr es:[bp+TEXT_HANDLE]	;@018D6
	call	far ptr FREE_HANDLE	;@018DA
@@5:	mov	dx, word ptr es:[bp+TEXT_TOKENS_SIZE]	;@018DF
	and	dx, dx	;@018E3
	je	@@6	;@018E5
	mov	ax, word ptr es:[bp+TEXT_TOKENS]	;@018E7
	call	far ptr FREE_HANDLE	;@018EB
@@6:	pop	cx	;@018F0
@@7:	or	byte ptr es:[bp+DATA_FLAGS], 1	;@018F1
	xor	ax, ax	;@018F6
	mov	word ptr es:[bp+TEXT_TOKENS], ax	;@018F8
	mov	word ptr es:[bp+TEXT_TOKENS_SIZE], ax	;@018FC
	mov	word ptr es:[bp+TEXT_LENGTH], cx	;@01900
	jcxz	@@8	;@01904
	mov	ax, cx	;@01906
	push	es	;@01908
	call	far ptr ALLOC_HANDLE	;@01909
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@0190E
	shr	cx, 1	;@01912
	rep movsw	;@01914
	rcl	cx, 1	;@01916
	rep movsb	;@01918
	pop	es	;@0191A
	mov	word ptr es:[bp+TEXT_HANDLE], ax	;@0191B
@@8:	xor	si, si	;@0191F
	mov	byte ptr ds:[LEXER_FLAGS], 0Ah	;@01921
@@9:	call	NEXT_TOKEN	;@01926
	jne	@@10	;@01929
	add	si, 2	;@0192B
	jmp	@@9	;@0192E
@@10:	mov	byte ptr ds:[LEXER_FLAGS], 0	;@01930
	mov	ax, si	;@01935
	mov	word ptr es:[bp+TEXT_TOKENS_SIZE], ax	;@01937
	mov	cx, ax	;@0193B
	push	es	;@0193D
	call	far ptr ALLOC_HANDLE	;@0193E
	mov	si, TOKEN_TABLE	;@01943
	shr	cx, 1	;@01946
	rep movsw	;@01948
	pop	es	;@0194A
	mov	word ptr es:[bp+TEXT_TOKENS], ax	;@0194B
	ret	;@0194F
; DEFINE_TEXT_SYMBOL: make the symbol ES:BP a text macro (kind 1) of the one token AX (a symbol
; whose name is the text, far pointer +0, length +6; its handle and length kept at +0Ch, +0Eh).
; Each first-pass definition gets a new data block; when a later pass finds this place's block
; already defined, a different token is "Symbol already defined elsewhere" unless PASS_FLAGS bit 2
; or 3 is set, then the old tokens are freed and made again.
DEFINE_TEXT_SYMBOL:	push	ax	;@01950
	mov	bx, offset VALUE_BLOCK_AGAIN	;@01951
	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@01954
	jne	@@1	;@01959
	or	byte ptr es:[bp+SYM_KIND], 1	;@0195B
	mov	bx, offset VALUE_BLOCK_FIRST	;@01960
@@1:	call	bx	;@01963
	pop	dx	;@01965
	push	ax	;@01966
	call	far ptr ADDRESS_HANDLE	;@01967
	mov	di, ax	;@0196C
	pop	ax	;@0196E
	call	far ptr HANDLE_ADDRESS	;@0196F
	test	byte ptr es:[bp+DATA_FLAGS], 1	;@01974
	je	@@5	;@01979
	test	byte ptr ds:[PASS_FLAGS], 0Ch	;@0197B
	jne	@@3	;@01980
	cmp	word ptr es:[bp+TEXT_TOKENS_SIZE], 2	;@01982
	jne	@@2	;@01987
	mov	ax, word ptr es:[bp+TEXT_TOKENS]	;@01989
	push	di	;@0198D
	call	far ptr SMALL_HANDLE_ADDRESS	;@0198E
	cmp	dx, word ptr es:[di]	;@01993
	pop	di	;@01996
	je	@@6	;@01997
@@2:	mov	cx, 1017h	;@01999
	jmp	ERROR_REPORT	;@0199C
@@3:	push	dx	;@0199F
	mov	dx, word ptr es:[bp+TEXT_TOKENS_SIZE]	;@019A0
	and	dx, dx	;@019A4
	je	@@4	;@019A6
	mov	ax, word ptr es:[bp+TEXT_TOKENS]	;@019A8
	call	far ptr FREE_HANDLE	;@019AC
@@4:	pop	dx	;@019B1
@@5:	or	byte ptr es:[bp+DATA_FLAGS], 1	;@019B2
	mov	ax, 2	;@019B7
	mov	word ptr es:[bp+TEXT_TOKENS_SIZE], ax	;@019BA
	push	es	;@019BE
	push	bp	;@019BF
	call	far ptr ALLOC_HANDLE	;@019C0
	mov	word ptr es:[di], dx	;@019C5
	pop	bp	;@019C8
	pop	es	;@019C9
	mov	word ptr es:[bp+TEXT_TOKENS], ax	;@019CA
	push	es	;@019CE
	push	bp	;@019CF
	mov	ax, dx	;@019D0
	call	far ptr HANDLE_ADDRESS	;@019D2
	mov	cl, byte ptr es:[bp+SYM_NAME_LENGTH]	;@019D7
	xor	ch, ch	;@019DB
	les	di, dword ptr es:[bp+SYM_NAME]	;@019DD
	call	far ptr SMALL_ADDRESS_HANDLE	;@019E1
	pop	bp	;@019E6
	pop	es	;@019E7
	mov	word ptr es:[bp+TEXT_HANDLE], ax	;@019E8
	mov	word ptr es:[bp+TEXT_LENGTH], cx	;@019EC
@@6:	ret	;@019F0

; TEXT_MACRO_VALUE: see the comment at ALIAS_TARGET, above.
TEXT_MACRO_VALUE:	call	SYMBOL_DATA	;@019F1
	call	far ptr HANDLE_ADDRESS	;@019F4
	test	byte ptr es:[bp+DATA_FLAGS], 1	;@019F9
	je	@@1	;@019FE
	mov	ax, word ptr es:[bp+TEXT_HANDLE]	;@01A00
	mov	cx, word ptr es:[bp+TEXT_LENGTH]	;@01A04
@@1:	ret	;@01A08

; CHECK_REGISTER_NAME: a name used as a register must be new (CHECK_RESERVED_WORD) or a register
; (kind 7), else ERROR_SYMBOL_KIND; its reserved-word bit (SYM_KIND 40h) is cleared first, for
; good.
CHECK_REGISTER_NAME:	and	byte ptr es:[bp+SYM_KIND], 0BFh	;@01A09
	mov	bh, byte ptr es:[bp+SYM_KIND]	;@01A0E
	and	bh, 3Fh	;@01A12
	je	@@1	;@01A15
	cmp	bh, 7	;@01A17
	jne	@@2	;@01A1A
	ret	;@01A1C
@@1:	mov	bh, 1	;@01A1D
	jmp	CHECK_RESERVED_WORD	;@01A1F
@@2:	jmp	ERROR_SYMBOL_KIND	;@01A22

; DEFINE_SEGREG_ASSUME: a segment register's assumption stored in its data ("Symbol already
; defined elsewhere" for a clash in a later pass).
DEFINE_SEGREG_ASSUME:	push	ax	;@01A25
	mov	bx, offset VALUE_BLOCK_AGAIN	;@01A26
	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@01A29
	jne	@@1	;@01A2E
	or	byte ptr es:[bp+SYM_KIND], 7	;@01A30
	mov	bx, offset VALUE_BLOCK_FIRST	;@01A35
@@1:	call	bx	;@01A38
	push	ax	;@01A3A
	call	far ptr ADDRESS_HANDLE	;@01A3B
	mov	di, ax	;@01A40
	pop	ax	;@01A42
	call	far ptr HANDLE_ADDRESS	;@01A43
	pop	ax	;@01A48
	test	byte ptr es:[bp+DATA_FLAGS], 1	;@01A49
	je	@@3	;@01A4E
	test	byte ptr ds:[PASS_FLAGS], 0Ch	;@01A50
	jne	@@2	;@01A55
	push	es	;@01A57
	push	bp	;@01A58
	push	ax	;@01A59
	push	di	;@01A5A
	mov	di, bp	;@01A5B
	add	di, 8	;@01A5D
	call	SAME_VALUE	;@01A60
	pop	di	;@01A63
	pop	ax	;@01A64
	pop	bp	;@01A65
	pop	es	;@01A66
	je	@@2	;@01A67
	mov	cx, 1017h	;@01A69
	call	ERROR_REPORT	;@01A6C
@@2:	mov	di, bp	;@01A6F
	add	di, 8	;@01A71
	jmp	STORE_VALUE_INDIRECT	;@01A74
@@3:	or	byte ptr es:[bp+DATA_FLAGS], 1	;@01A77
	mov	di, bp	;@01A7C
	add	di, 8	;@01A7E
	jmp	STORE_VALUE	;@01A81

; SYMBOL_CURRENT_VALUE: the value kept in the symbol ES:BP's data block for this place (a =
; equate's, a segment register's assumption): when it is defined, AX a new operand holding it
; (LOAD_VALUE), BL FFh and zero flag clear; else zero flag set (BL unchanged). ES:BP is left at
; the data block.
SYMBOL_CURRENT_VALUE:	call	SYMBOL_DATA	;@01A84
	call	far ptr HANDLE_ADDRESS	;@01A87
	test	byte ptr es:[bp+DATA_FLAGS], 1	;@01A8C
	je	@@1	;@01A91
	mov	di, bp	;@01A93
	add	di, 8	;@01A95
	call	LOAD_VALUE	;@01A98
	xor	bl, bl	;@01A9B
	dec	bl	;@01A9D
@@1:	ret	;@01A9F

; CHECK_EQUATE_NAME_2: see the comment at CHECK_EXTERN_NAME, above.
CHECK_EQUATE_NAME_2:	mov	bh, byte ptr es:[bp+SYM_KIND]	;@01AA0
	and	bh, 3Fh	;@01AA4
	je	@@2	;@01AA7
	cmp	bh, 8	;@01AA9
	je	@@1	;@01AAC
	cmp	bh, 0Ch	;@01AAE
	jne	@@3	;@01AB1
@@1:	ret	;@01AB3
@@2:	mov	bh, 1	;@01AB4
	jmp	CHECK_RESERVED_WORD	;@01AB6
@@3:	jmp	ERROR_SYMBOL_KIND	;@01AB9

; DEFINE_EQUALS_VALUE: a = equate's value, the operand AX, stored in its data block for this
; source place (a new name becomes kind 8; when a later pass finds the block already defined and
; PASS_FLAGS bits 2-3 are clear, a different value is "Symbol already defined elsewhere"). = on a
; numeric EQU (kind 0Ch) is that error in Ideal mode, and in MASM mode is accepted only with the
; same value (nothing stored).
DEFINE_EQUALS_VALUE:	push	ax	;@01ABC
	mov	al, byte ptr es:[bp+SYM_KIND]	;@01ABD
	mov	bx, offset VALUE_BLOCK_AGAIN	;@01AC1
	and	al, 3Fh	;@01AC4
	je	@@2	;@01AC6
	cmp	al, 8	;@01AC8
	je	@@3	;@01ACA
	pop	bx	;@01ACC
	test	word ptr ds:[MODE_FLAGS], 1000h	;@01ACD
	jne	@@1	;@01AD3
	push	es	;@01AD5
	push	bp	;@01AD6
	mov	di, bp	;@01AD7
	add	di, 0Eh	;@01AD9
	mov	ax, bx	;@01ADC
	call	SAME_VALUE	;@01ADE
	pop	bp	;@01AE1
	pop	es	;@01AE2
	jne	@@1	;@01AE3
	ret	;@01AE5
@@1:	call	far ptr ADDRESS_HANDLE	;@01AE6
	mov	di, ax	;@01AEB
	jmp	short @@4	;@01AED
@@2:	or	byte ptr es:[bp+SYM_KIND], 8	;@01AEF
	mov	bx, offset VALUE_BLOCK_FIRST	;@01AF4
@@3:	call	bx	;@01AF7
	push	ax	;@01AF9
	call	far ptr ADDRESS_HANDLE	;@01AFA
	mov	di, ax	;@01AFF
	pop	ax	;@01B01
	call	far ptr HANDLE_ADDRESS	;@01B02
	pop	ax	;@01B07
	test	byte ptr es:[bp+DATA_FLAGS], 1	;@01B08
	je	@@6	;@01B0D
	test	byte ptr ds:[PASS_FLAGS], 0Ch	;@01B0F
	jne	@@5	;@01B14
	push	es	;@01B16
	push	bp	;@01B17
	push	ax	;@01B18
	push	di	;@01B19
	mov	di, bp	;@01B1A
	add	di, 8	;@01B1C
	call	SAME_VALUE	;@01B1F
	pop	di	;@01B22
	pop	ax	;@01B23
	pop	bp	;@01B24
	pop	es	;@01B25
	je	@@5	;@01B26
@@4:	mov	cx, 1017h	;@01B28
	jmp	ERROR_REPORT	;@01B2B
@@5:	mov	di, bp	;@01B2E
	add	di, 8	;@01B30
	jmp	STORE_VALUE_INDIRECT	;@01B33
@@6:	or	byte ptr es:[bp+DATA_FLAGS], 1	;@01B36
	mov	di, bp	;@01B3B
	add	di, 8	;@01B3D
	jmp	STORE_VALUE	;@01B40

; SYMBOL_OBJ_ITEM: AX = the object item of the symbol ES:BP (not its object file index, which the
; item keeps at OBJ_INDEX, +8): a segment's SEGDEF item (kind 5, SEG_ITEM), a group's GRPDEF item
; (kind 6, GRP_ITEM), for a label or variable (kinds 20h..3Fh) the word at LABEL_OFFSET (an
; external one's EXTDEF item), and for any other kind the word at +0Eh (EXT_ITEM). Used for the
; frame and target of fixups (NOTE_FIXUP_ITEMS) and of END's start address (START_ADDRESS_ITEM),
; and by PASS_RESTORE_STATE for CURRENT_DATA_LIST (formerly FRAME_INDEX).
SYMBOL_OBJ_ITEM:	mov	al, byte ptr es:[bp+SYM_KIND]	;@01B43
	test	al, 20h	;@01B47
	jne	@@3	;@01B49
	and	al, 1Fh	;@01B4B
	cmp	al, 5	;@01B4D
	jne	@@1	;@01B4F
	mov	ax, word ptr es:[bp+SEG_ITEM]	;@01B51
	ret	;@01B55
@@1:	cmp	al, 6	;@01B56
	jne	@@2	;@01B58
	mov	ax, word ptr es:[bp+GRP_ITEM]	;@01B5A
	ret	;@01B5E
@@2:	mov	ax, word ptr es:[bp+EXT_ITEM]	;@01B5F
	ret	;@01B63
@@3:	mov	ax, word ptr es:[bp+LABEL_OFFSET]	;@01B64
	ret	;@01B68

; FREE_MACRO_BODY: empty the macro data block ES:BP: when it is defined (DATA_FLAGS bit 0) its
; dummy argument and LOCAL blocks (MAC_PARAMS) and its body (each line's handle, then the body
; blocks) are freed; then MAC_BODY, MAC_PARAMS and DATA_FLAGS are cleared.
FREE_MACRO_BODY:	test	byte ptr es:[bp+DATA_FLAGS], 1	;@01B69
	je	@@6	;@01B6E
	push	es	;@01B70
	push	bp	;@01B71
	mov	cx, word ptr es:[bp+MAC_PARAMS]	;@01B72
@@1:	jcxz	@@2	;@01B76
	mov	ax, cx	;@01B78
	call	far ptr HANDLE_ADDRESS	;@01B7A
	mov	ax, cx	;@01B7F
	mov	cx, word ptr es:[bp+MPARAM_NEXT]	;@01B81
	mov	dx, 1	;@01B85
	call	far ptr FREE_BLOCK	;@01B88
	jmp	@@1	;@01B8D
@@2:	pop	bp	;@01B8F
	pop	es	;@01B90
	push	es	;@01B91
	push	bp	;@01B92
	mov	cx, word ptr es:[bp+MAC_BODY]	;@01B93
@@3:	jcxz	@@5	;@01B97
	mov	ax, cx	;@01B99
	call	far ptr HANDLE_ADDRESS	;@01B9B
	mov	bx, bp	;@01BA0
	add	bx, 4	;@01BA2
	mov	cl, byte ptr es:[bp+MBODY_COUNT]	;@01BA5
	xor	ch, ch	;@01BA9
@@4:	mov	ax, word ptr es:[bx]	;@01BAB
	mov	dl, byte ptr es:[bx+MBODY_COUNT]	;@01BAE
	xor	dh, dh	;@01BB2
	call	far ptr FREE_HANDLE	;@01BB4
	add	bx, 3	;@01BB9
	loop	@@4	;@01BBC
	mov	cx, word ptr es:[bp+MBODY_NEXT]	;@01BBE
	call	far ptr ADDRESS_HANDLE	;@01BC2
	mov	dx, 1	;@01BC7
	call	far ptr FREE_BLOCK	;@01BCA
	jmp	@@3	;@01BCF
@@5:	pop	bp	;@01BD1
	pop	es	;@01BD2
@@6:	xor	ax, ax	;@01BD3
	mov	word ptr es:[bp+MAC_BODY], ax	;@01BD5
	mov	word ptr es:[bp+MAC_PARAMS], ax	;@01BD9
	mov	byte ptr es:[bp+DATA_FLAGS], al	;@01BDD
	ret	;@01BE1
VALUE_BLOCK_FIRST	label	near	; a new symbol's first data block (the DEFINE_*_SYMBOL routines' BX)
@@7:	call	far ptr ADDRESS_HANDLE	;@01BE2
	inc	ax	;@01BE7
VALUE_BLOCK_INIT	label	near
@@8:	push	es	;@01BE8
	push	bp	;@01BE9
	push	ax	;@01BEA
	call	far ptr HANDLE_ADDRESS	;@01BEB
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@01BF0
	mov	word ptr es:[bp+DATA_LINE], ax	;@01BF3
	mov	ax, word ptr ds:[LINE_SOURCE]	;@01BF7
	mov	word ptr es:[bp+DATA_SOURCE], ax	;@01BFA
	xor	ax, ax	;@01BFE
	mov	byte ptr es:[bp+DATA_FLAGS], al	;@01C00
	mov	word ptr es:[bp+DATA_NEXT], ax	;@01C04
	pop	ax	;@01C08
	pop	bp	;@01C09
	pop	es	;@01C0A
	mov	word ptr es:[bp+SYM_DATA_BLOCK], ax	;@01C0B
	ret	;@01C0F
VALUE_BLOCK_AGAIN	label	near
	test	byte ptr ds:[PASS_FLAGS], 0Fh	;@01C10
	jne	VALUE_BLOCK_FIND	;@01C15
	mov	bx, word ptr es:[bp+SYM_DATA_BLOCK]	;@01C17
VALUE_BLOCK_NEW	label	near
@@9:	push	es	;@01C1B
	push	bp	;@01C1C
VALUE_BLOCK_ALLOC	label	near
@@10:	call	ALLOC_SYMBOL_DATA	;@01C1D
	push	ax	;@01C20
	mov	ax, bx	;@01C21
	call	far ptr HANDLE_ADDRESS	;@01C23
	pop	ax	;@01C28
VALUE_BLOCK_LINK	label	near
	mov	word ptr es:[bp+DATA_NEXT], ax	;@01C29
	pop	bp	;@01C2D
	pop	es	;@01C2E
	jmp	VALUE_BLOCK_INIT	;@01C2F
VALUE_BLOCK_FIND	label	near
@@11:	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@01C31
	mov	dx, word ptr ds:[LINE_SOURCE]	;@01C34
	push	es	;@01C38
	push	bp	;@01C39
	mov	cx, word ptr es:[bp+SYM_DATA_BLOCK]	;@01C3A
	jcxz	@@15	;@01C3E
	push	ax	;@01C40
	mov	ax, cx	;@01C41
	call	far ptr HANDLE_ADDRESS	;@01C43
	pop	ax	;@01C48
@@12:	push	ax	;@01C49
	call	far ptr ADDRESS_HANDLE	;@01C4A
	mov	bx, ax	;@01C4F
	pop	ax	;@01C51
	mov	cx, word ptr es:[bp+DATA_NEXT]	;@01C52
	jcxz	VALUE_BLOCK_ALLOC	;@01C56
	push	ax	;@01C58
	mov	ax, cx	;@01C59
	call	far ptr HANDLE_ADDRESS	;@01C5B
	pop	ax	;@01C60
	mov	di, word ptr es:[bp+DATA_SOURCE]	;@01C61
	mov	cx, word ptr es:[bp+DATA_LINE]	;@01C65
	call	far ptr COMPARE_SOURCE_POSITIONS	;@01C69
	je	@@14	;@01C6E
	jae	@@12	;@01C70
	call	far ptr ADDRESS_HANDLE	;@01C72
	pop	bp	;@01C77
	pop	es	;@01C78
	push	ax	;@01C79
	call	VALUE_BLOCK_NEW	;@01C7A
@@13:	pop	cx	;@01C7D
	push	es	;@01C7E
	push	bp	;@01C7F
	call	far ptr HANDLE_ADDRESS	;@01C80
	mov	word ptr es:[bp+DATA_NEXT], cx	;@01C85
	pop	bp	;@01C89
	pop	es	;@01C8A
	ret	;@01C8B
@@14:	call	far ptr ADDRESS_HANDLE	;@01C8C
	pop	bp	;@01C91
	pop	es	;@01C92
	mov	word ptr es:[bp+SYM_DATA_BLOCK], ax	;@01C93
	ret	;@01C97
@@15:	pop	bp	;@01C98
	pop	es	;@01C99
	push	es	;@01C9A
	push	bp	;@01C9B
	push	ax	;@01C9C
	call	far ptr ADDRESS_HANDLE	;@01C9D
	mov	cx, ax	;@01CA2
	inc	cx	;@01CA4
	mov	ax, cx	;@01CA5
	call	far ptr HANDLE_ADDRESS	;@01CA7
	pop	ax	;@01CAC
	mov	di, word ptr es:[bp+DATA_SOURCE]	;@01CAD
	mov	cx, word ptr es:[bp+DATA_LINE]	;@01CB1
	call	far ptr COMPARE_SOURCE_POSITIONS	;@01CB5
	je	@@14	;@01CBA
	jae	@@12	;@01CBC
	call	ALLOC_SYMBOL_DATA	;@01CBE
	push	si	;@01CC1
	xor	si, si	;@01CC2
	add	si, bp	;@01CC4
	push	es	;@01CC6
	pop	ds	;@01CC7
	call	far ptr HANDLE_ADDRESS	;@01CC8
	xor	di, di	;@01CCD
	add	di, bp	;@01CCF
	mov	cx, 8	;@01CD1
	rep movsw	;@01CD4
	push	ss	;@01CD6
	pop	ds	;@01CD7
	pop	si	;@01CD8
	pop	bp	;@01CD9
	pop	es	;@01CDA
	push	ax	;@01CDB
	call	@@7	;@01CDC
	jmp	@@13	;@01CDF

; SYMBOL_DATA: AX = the symbol ES:BP's data block for the current line: in the first pass
; SYM_DATA_BLOCK itself; with PASS_FLAGS bit 3, SYM_DATA_BLOCK when set, else the last block of
; the chain; in other passes the chain (DATA_NEXT) is followed from SYM_DATA_BLOCK (from the
; symbol's second paragraph, its handle + 1, when it is 0) to the last definition made before the
; current line, which is stored back in SYM_DATA_BLOCK; when SYM_DATA_BLOCK is 0 and the line comes
; before that second paragraph's definition, the last block of the chain is taken instead (not
; stored). AX is a handle; ES:BP kept.
SYMBOL_DATA:	test	byte ptr ds:[PASS_FLAGS], 0Fh	;@01CE1
	jne	@@3	;@01CE6
	mov	ax, word ptr es:[bp+SYM_DATA_BLOCK]	;@01CE8
	ret	;@01CEC
@@1:	mov	cx, word ptr es:[bp+SYM_DATA_BLOCK]	;@01CED
	jcxz	@@2	;@01CF1
	mov	ax, cx	;@01CF3
	ret	;@01CF5
@@2:	push	es	;@01CF6
	push	bp	;@01CF7
	call	far ptr ADDRESS_HANDLE	;@01CF8
	inc	ax	;@01CFD
	call	far ptr HANDLE_ADDRESS	;@01CFE
	jmp	short @@7	;@01D03
@@3:	test	byte ptr ds:[PASS_FLAGS], 8	;@01D05
	jne	@@1	;@01D0A
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@01D0C
	mov	dx, word ptr ds:[LINE_SOURCE]	;@01D0F
	mov	cx, word ptr es:[bp+SYM_DATA_BLOCK]	;@01D13
	push	es	;@01D17
	push	bp	;@01D18
	jcxz	@@6	;@01D19
	push	ax	;@01D1B
	mov	ax, cx	;@01D1C
	call	far ptr HANDLE_ADDRESS	;@01D1E
	pop	ax	;@01D23
@@4:	mov	cx, word ptr es:[bp+DATA_NEXT]	;@01D24
	push	ax	;@01D28
	call	far ptr ADDRESS_HANDLE	;@01D29
	mov	bx, ax	;@01D2E
	pop	ax	;@01D30
	jcxz	@@5	;@01D31
	push	ax	;@01D33
	mov	ax, cx	;@01D34
	call	far ptr HANDLE_ADDRESS	;@01D36
	pop	ax	;@01D3B
	mov	di, word ptr es:[bp+DATA_SOURCE]	;@01D3C
	mov	cx, word ptr es:[bp+DATA_LINE]	;@01D40
	call	far ptr COMPARE_SOURCE_POSITIONS	;@01D44
	ja	@@4	;@01D49
@@5:	mov	ax, bx	;@01D4B
	pop	bp	;@01D4D
	pop	es	;@01D4E
	mov	word ptr es:[bp+SYM_DATA_BLOCK], ax	;@01D4F
	ret	;@01D53
@@6:	pop	bp	;@01D54
	pop	es	;@01D55
	push	es	;@01D56
	push	bp	;@01D57
	push	ax	;@01D58
	call	far ptr ADDRESS_HANDLE	;@01D59
	mov	cx, ax	;@01D5E
	inc	cx	;@01D60
	mov	ax, cx	;@01D61
	call	far ptr HANDLE_ADDRESS	;@01D63
	pop	ax	;@01D68
	mov	di, word ptr es:[bp+DATA_SOURCE]	;@01D69
	mov	cx, word ptr es:[bp+DATA_LINE]	;@01D6D
	call	far ptr COMPARE_SOURCE_POSITIONS	;@01D71
	jae	@@4	;@01D76
@@7:	mov	cx, word ptr es:[bp+DATA_NEXT]	;@01D78
	jcxz	@@8	;@01D7C
	mov	ax, cx	;@01D7E
	call	far ptr HANDLE_ADDRESS	;@01D80
	jmp	@@7	;@01D85
@@8:	call	far ptr ADDRESS_HANDLE	;@01D87
	pop	bp	;@01D8C
	pop	es	;@01D8D
	ret	;@01D8E

; ALLOC_SYMBOL_DATA: AX = a one-paragraph block for a symbol's data, from a pool of 40h paragraphs.
ALLOC_SYMBOL_DATA:	cmp	word ptr ds:[SYMBOL_DATA_POOL_LEFT], 0	;@01D8F
	jne	@@1	;@01D94
	mov	ax, 1	;@01D96
	mov	cx, 40h	;@01D99
	call	far ptr ALLOC_BLOCK	;@01D9C
	mov	word ptr ds:[SYMBOL_DATA_POOL_LEFT], cx	;@01DA1
	mov	word ptr ds:[SYMBOL_DATA_POOL_NEXT], ax	;@01DA5
@@1:	mov	ax, word ptr ds:[SYMBOL_DATA_POOL_NEXT]	;@01DA8
	add	word ptr ds:[SYMBOL_DATA_POOL_NEXT], 1	;@01DAB
	sub	word ptr ds:[SYMBOL_DATA_POOL_LEFT], 1	;@01DB0
	ret	;@01DB5

; TOKENS_RESET: no tokens, the line not yet tokenized.
TOKENS_RESET:	xor	ax, ax	;@01DB6
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al	;@01DB8
	mov	word ptr ds:[TOKENS_END], ax	;@01DBB
	ret	;@01DBE

; MAKE_NUMBERED_NAME: the name "@" and the number AX in decimal (no leading zeros) built at
; NAME_BUFFER (3E26h) and looked up with FIND_OR_ADD_SYMBOL (DX the symbol's handle, ES:BP its
; address, made when new; AX its token, SYM_TOKEN): the names of the anonymous @@ labels
; (ANON_LABEL_COUNTER).
MAKE_NUMBERED_NAME:	mov	di, NAME_BUFFER	;@01DBF
	push	ss	;@01DC2
	pop	es	;@01DC3
	mov	cx, ax	;@01DC4
	mov	al, 40h	;@01DC6
	stosb	;@01DC8
	mov	dx, 2710h	;@01DC9
	mov	ah, 30h	;@01DCC
	call	@@1	;@01DCE
	mov	dx, 3E8h	;@01DD1
	call	@@1	;@01DD4
	mov	dx, 64h	;@01DD7
	call	@@1	;@01DDA
	mov	dx, 0Ah	;@01DDD
	call	@@1	;@01DE0
	mov	dx, 1	;@01DE3
	mov	ah, 0FFh	;@01DE6
	call	@@1	;@01DE8
	mov	cx, di	;@01DEB
	mov	bx, NAME_BUFFER	;@01DED
	sub	cx, bx	;@01DF0
	jmp	FIND_OR_ADD_SYMBOL	;@01DF2
@@1:	mov	al, 2Fh	;@01DF5
@@2:	inc	al	;@01DF7
	sub	cx, dx	;@01DF9
	jae	@@2	;@01DFB
	add	cx, dx	;@01DFD
	cmp	al, ah	;@01DFF
	je	@@3	;@01E01
	stosb	;@01E03
	mov	ah, 0FFh	;@01E04
@@3:	ret	;@01E06

; REST_OF_LINE: the rest of the line as text (blanks before and after left off): BX its start,
; CX its length.
REST_OF_LINE:	push	si	;@01E07
	mov	bx, CHAR_CLASSES	;@01E08
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@01E0B
@@1:	mov	al, byte ptr [si]	;@01E0F
	xlat	;@01E11
	test	al, 2	;@01E12
	je	@@2	;@01E14
	inc	si	;@01E16
	jmp	@@1	;@01E17
@@2:	test	al, 1	;@01E19
	jne	@@5	;@01E1B
	mov	dx, si	;@01E1D
@@3:	test	al, 1	;@01E1F
	jne	@@6	;@01E21
	mov	cx, si	;@01E23
@@4:	inc	si	;@01E25
	mov	al, byte ptr [si]	;@01E26
	xlat	;@01E28
	test	al, 2	;@01E29
	jne	@@4	;@01E2B
	jmp	@@3	;@01E2D
@@5:	mov	word ptr ds:[LINE_SCAN_POS], si	;@01E2F
	mov	cx, 0	;@01E33
	pop	si	;@01E36
	ret	;@01E37
@@6:	inc	cx	;@01E38
	mov	word ptr ds:[LINE_SCAN_POS], si	;@01E39
	pop	si	;@01E3D
	mov	bx, dx	;@01E3E
	sub	cx, bx	;@01E40
	xor	al, al	;@01E42
	ret	;@01E44

; COMMENT_DELIMITER: the rest of the line after the blanks, semicolons included: BX its start (on
; COMMENT's first line, the delimiter), CX its length; LINE_SCAN_POS moved to the line's end.
; Called again for each following line while the delimiter is looked for.
COMMENT_DELIMITER:	push	si	;@01E45
	mov	bx, CHAR_CLASSES	;@01E46
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@01E49
@@1:	mov	al, byte ptr [si]	;@01E4D
	xlat	;@01E4F
	test	al, 2	;@01E50
	je	@@2	;@01E52
	inc	si	;@01E54
	jmp	@@1	;@01E55
@@2:	mov	dx, si	;@01E57
@@3:	test	al, 1	;@01E59
	jne	@@5	;@01E5B
@@4:	inc	si	;@01E5D
	mov	al, byte ptr [si]	;@01E5E
	xlat	;@01E60
	jmp	@@3	;@01E61
@@5:	cmp	byte ptr [si], 3Bh	;@01E63
	je	@@4	;@01E66
	mov	word ptr ds:[LINE_SCAN_POS], si	;@01E68
	mov	cx, si	;@01E6C
	pop	si	;@01E6E
	mov	bx, dx	;@01E6F
	sub	cx, bx	;@01E71
	ret	;@01E73

; TEXT_ARGUMENT: a text argument after the blanks, zero flag set with BX its start and CX its
; length: <text> (to the next >, a ";" or the line's end; LINE_SCAN_POS moved on past it), a text
; macro's name (its text copied to 4226h; CX 0 when the macro is undefined), or %expr
; (PERCENT_ARGUMENT's text at 4226h); a "\" before it joins the next line (CONTINUE_LINE).
; Anything else: zero flag clear (an undefined name is marked UNDEF_FLAGS 2).
TEXT_ARGUMENT:	push	si	;@01E74
@@1:	mov	bx, CHAR_CLASSES	;@01E75
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@01E78
@@2:	lodsb	;@01E7C
	xlat	;@01E7D
	test	al, 2	;@01E7E
	jne	@@2	;@01E80
	dec	si	;@01E82
	and	al, al	;@01E83
	je	@@4	;@01E85
	mov	dx, si	;@01E87
	cmp	byte ptr [si], 3Ch	;@01E89
	jne	@@7	;@01E8C
	inc	dx	;@01E8E
@@3:	inc	si	;@01E8F
	mov	al, byte ptr [si]	;@01E90
	cmp	al, 3Eh	;@01E92
	je	@@5	;@01E94
	xlat	;@01E96
	test	al, 1	;@01E97
	je	@@3	;@01E99
	mov	cx, si	;@01E9B
	mov	word ptr ds:[LINE_SCAN_POS], si	;@01E9D
	jmp	short @@6	;@01EA1
@@4:	push	es	;@01EA3
	push	bp	;@01EA4
	call	CONTINUE_LINE	;@01EA5
	pop	bp	;@01EA8
	pop	es	;@01EA9
	jmp	@@1	;@01EAA
@@5:	mov	cx, si	;@01EAC
	inc	si	;@01EAE
	mov	word ptr ds:[LINE_SCAN_POS], si	;@01EAF
@@6:	pop	si	;@01EB3
	mov	bx, dx	;@01EB4
	sub	cx, bx	;@01EB6
	xor	al, al	;@01EB8
	ret	;@01EBA
@@7:	pop	si	;@01EBB
	push	word ptr ds:[LINE_SCAN_POS]	;@01EBC
	call	NEXT_TOKEN_RAW	;@01EC0
	pop	cx	;@01EC3
	push	es	;@01EC4
	push	bp	;@01EC5
	jne	@@8	;@01EC6
	and	ah, ah	;@01EC8
	je	@@8	;@01ECA
	mov	ax, dx	;@01ECC
	call	far ptr HANDLE_ADDRESS	;@01ECE
	mov	al, byte ptr es:[bp+SYM_KIND]	;@01ED3
	and	al, 3Fh	;@01ED7
	jne	@@12	;@01ED9
	or	byte ptr es:[bp+UNDEF_FLAGS], 2	;@01EDB
@@8:	pop	bp	;@01EE0
	pop	es	;@01EE1
	mov	word ptr ds:[LINE_SCAN_POS], cx	;@01EE2
	mov	word ptr ds:[TOKENS_END], si	;@01EE6
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0	;@01EEA
	push	si	;@01EEF
	mov	si, cx	;@01EF0
	mov	bx, CHAR_CLASSES	;@01EF2
@@9:	mov	al, byte ptr [si]	;@01EF5
	xlat	;@01EF7
	test	al, 2	;@01EF8
	je	@@10	;@01EFA
	inc	si	;@01EFC
	jmp	@@9	;@01EFD
@@10:	cmp	byte ptr [si], 25h	;@01EFF
	jne	@@11	;@01F02
	inc	si	;@01F04
	mov	word ptr ds:[LINE_SCAN_POS], si	;@01F05
	pop	si	;@01F09
	mov	di, NAME_BUFFER+0400h	;@01F0A
	push	di	;@01F0D
	call	PERCENT_ARGUMENT	;@01F0E
	pop	bx	;@01F11
	mov	cx, di	;@01F12
	sub	cx, bx	;@01F14
	xor	al, al	;@01F16
	mov	word ptr ds:[TOKENS_END], si	;@01F18
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al	;@01F1C
	ret	;@01F1F
@@11:	pop	si	;@01F20
	ret	;@01F21
@@12:	cmp	al, 1	;@01F22
	jne	@@8	;@01F24
	add	si, 2	;@01F26
	call	SYMBOL_DATA	;@01F29
	call	far ptr HANDLE_ADDRESS	;@01F2C
	xor	cx, cx	;@01F31
	test	byte ptr es:[bp+DATA_FLAGS], 1	;@01F33
	je	@@13	;@01F38
	mov	ax, word ptr es:[bp+TEXT_HANDLE]	;@01F3A
	mov	cx, word ptr es:[bp+TEXT_LENGTH]	;@01F3E
	call	far ptr SMALL_HANDLE_ADDRESS	;@01F42
	push	ds	;@01F47
	push	si	;@01F48
	push	es	;@01F49
	push	ds	;@01F4A
	pop	es	;@01F4B
	pop	ds	;@01F4C
	mov	si, di	;@01F4D
	mov	di, NAME_BUFFER+0400h	;@01F4F
	mov	bx, di	;@01F52
	push	cx	;@01F54
	shr	cx, 1	;@01F55
	rep movsw	;@01F57
	rcl	cx, 1	;@01F59
	rep movsb	;@01F5B
	pop	cx	;@01F5D
	pop	si	;@01F5E
	pop	ds	;@01F5F
	xor	al, al	;@01F60
@@13:	pop	bp	;@01F62
	pop	es	;@01F63
	ret	;@01F64

; FILE_NAME_TEXT: a file name in the line: after the blanks, the characters up to a blank, a
; comma, a ";" or the line's end (BX its start, CX its length, LINE_SCAN_POS moved past it); zero
; flag clear (AL FFh) when there are none.
FILE_NAME_TEXT:	push	si	;@01F65
	mov	bx, CHAR_CLASSES	;@01F66
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@01F69
@@1:	mov	al, byte ptr [si]	;@01F6D
	xlat	;@01F6F
	test	al, 2	;@01F70
	je	@@2	;@01F72
	inc	si	;@01F74
	jmp	@@1	;@01F75
@@2:	mov	dx, si	;@01F77
@@3:	mov	al, byte ptr [si]	;@01F79
	cmp	al, 2Ch	;@01F7B
	je	@@4	;@01F7D
	xlat	;@01F7F
	test	al, 3	;@01F80
	jne	@@4	;@01F82
	inc	si	;@01F84
	jmp	@@3	;@01F85
@@4:	mov	cx, si	;@01F87
	mov	word ptr ds:[LINE_SCAN_POS], si	;@01F89
	pop	si	;@01F8D
	mov	bx, dx	;@01F8E
	sub	cx, bx	;@01F90
	je	@@5	;@01F92
	xor	al, al	;@01F94
	ret	;@01F96
@@5:	xor	al, al	;@01F97
	dec	al	;@01F99
	ret	;@01F9B

; TOKEN_POSITION: CX = where the lexer is in the line ([LINE_SCAN_POS]).
TOKEN_POSITION:	mov	cx, word ptr ds:[LINE_SCAN_POS]	;@01F9C
	ret	;@01FA0

; NEXT_TOKEN_RAW_8: NEXT_TOKEN_RAW with the lexer's flag 8 too.
NEXT_TOKEN_RAW_8:	or	byte ptr ds:[LEXER_FLAGS], 8	;@01FA1

; NEXT_TOKEN_RAW, NEXT_TOKEN_4: NEXT_TOKEN with the lexer's flags [LEXER_FLAGS] set for the one token
; (3: no text macro expansion; 4: another mode).
NEXT_TOKEN_RAW:	or	byte ptr ds:[LEXER_FLAGS], 2	;@01FA6
NEXT_TOKEN_RAW_2	label	near	; NEXT_TOKEN with LEXER_FLAGS bit 0 only (PARSE_LANG_MODIFIERS's routine DI)
	or	byte ptr ds:[LEXER_FLAGS], 1	;@01FAB
	call	NEXT_TOKEN	;@01FB0
	mov	byte ptr ds:[LEXER_FLAGS], 0	;@01FB3
	ret	;@01FB8
NEXT_TOKEN_4:	mov	byte ptr ds:[LEXER_FLAGS], 4	;@01FB9
	call	NEXT_TOKEN	;@01FBE
	mov	byte ptr ds:[LEXER_FLAGS], 0	;@01FC1
	ret	;@01FC6

; DECORATE_PUBLIC_NAME: the public name of the symbol DX re-made from its text in the line at CX
; into a new handle (SYM_NAME_HANDLE), not in PASS_FLAGS bits 0-1 passes and only with
; OPTION_FLAGS bit 0 or MODEL_AND_LANGUAGE bit 40h: a leading underscore when MODEL_AND_LANGUAGE
; bit 40h is set (SYM_NUMBER+1 bit 7 counts it); the text kept as written when OPTION_FLAGS bits
; 0-1 are 1 or 2 (or 3, with bit 40h set or bit 10h clear), else upper-cased. Skipped for a kind
; 0Bh symbol and when SYM_NAME_HANDLE no longer holds SYM_NAME (done once).
DECORATE_PUBLIC_NAME:	test	byte ptr ds:[PASS_FLAGS], 3	;@01FC7
	jne	@@1	;@01FCC
	test	word ptr ds:[OPTION_FLAGS], 1	;@01FCE
	jne	@@2	;@01FD4
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 40h	;@01FD6
	jne	@@2	;@01FDB
@@1:	ret	;@01FDD
@@2:	and	dh, dh	;@01FDE
	je	@@1	;@01FE0
	push	ax	;@01FE2
	mov	ax, dx	;@01FE3
	call	far ptr HANDLE_ADDRESS	;@01FE5
	pop	ax	;@01FEA
	cmp	byte ptr es:[bp+SYM_KIND], 0Bh	;@01FEB
	je	@@1	;@01FF0
	push	ax	;@01FF2
	push	si	;@01FF3
	mov	si, cx	;@01FF4
	mov	bx, CHAR_CLASSES	;@01FF6
@@3:	lodsb	;@01FF9
	xlat	;@01FFA
	test	al, 2	;@01FFB
	jne	@@3	;@01FFD
	dec	si	;@01FFF
	push	es	;@02000
	push	bp	;@02001
	les	di, dword ptr es:[bp+SYM_NAME]	;@02002
	call	far ptr SMALL_ADDRESS_HANDLE	;@02006
	pop	bp	;@0200B
	pop	es	;@0200C
	cmp	ax, word ptr es:[bp+SYM_NAME_HANDLE]	;@0200D
	jne	@@10	;@02011
	call	far ptr ADDRESS_HANDLE	;@02013
	mov	bx, ax	;@02018
	mov	al, byte ptr es:[bp+SYM_NAME_LENGTH]	;@0201A
	xor	ah, ah	;@0201E
	mov	cx, ax	;@02020
	and	byte ptr es:[bp+SYM_NUMBER+1], 7Fh	;@02022
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 40h	;@02027
	je	@@4	;@0202C
	inc	al	;@0202E
	or	byte ptr es:[bp+SYM_NUMBER+1], 80h	;@02030
	call	far ptr ALLOC_HANDLE	;@02035
	mov	byte ptr es:[di], 5Fh	;@0203A
	inc	di	;@0203E
	jmp	short @@5	;@0203F
@@4:	call	far ptr ALLOC_HANDLE	;@02041
@@5:	push	es	;@02046
	push	bp	;@02047
	push	ax	;@02048
	mov	ax, bx	;@02049
	call	far ptr HANDLE_ADDRESS	;@0204B
	pop	ax	;@02050
	mov	word ptr es:[bp+SYM_NAME_HANDLE], ax	;@02051
	pop	bp	;@02055
	pop	es	;@02056
	mov	dx, bx	;@02057
	mov	ax, word ptr ds:[OPTION_FLAGS]	;@02059
	and	ax, 3	;@0205C
	cmp	ax, 3	;@0205F
	je	@@7	;@02062
	and	ax, ax	;@02064
	je	@@8	;@02066
@@6:	rep movsb	;@02068
	jmp	short @@10	;@0206A
@@7:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 40h	;@0206C
	jne	@@6	;@02071
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 10h	;@02073
	je	@@6	;@02078
@@8:	mov	bx, CHAR_CLASSES	;@0207A
@@9:	lodsb	;@0207D
	mov	ah, al	;@0207E
	xlat	;@02080
	and	al, 20h	;@02081
	sub	ah, al	;@02083
	mov	al, ah	;@02085
	stosb	;@02087
	loop	@@9	;@02088
@@10:	pop	si	;@0208A
	pop	ax	;@0208B
	ret	;@0208C

; RESTART_LINE: tokenize again from the text at AX (token SI), after a substitution.
RESTART_LINE:	test	byte ptr ds:[PASS_FLAGS], 2	;@0208D
	jne	@@1	;@02092
	mov	word ptr ds:[LINE_SCAN_POS], ax	;@02094
	mov	word ptr ds:[TOKENS_END], si	;@02097
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0	;@0209B
@@1:	ret	;@020A0
; START_MACRO_BODY: a macro call from a statement: the call bound, the macro AX's parameters bound
; (BIND_MACRO_PARAMS: its dummy arguments and LOCAL names), substituted, and its body queued as
; source lines.
START_MACRO_BODY:	call	MACRO_CALL_START	;@020A1
	call	BIND_MACRO_PARAMS	;@020A4
	call	SUBSTITUTE_LINE	;@020A7
	call	FREE_PARAM_TEXTS	;@020AA
	call	far ptr START_QUEUED_TEXT	;@020AD
	ret	;@020B2

; EXPAND_PCT_LINE: the % directive's line (DIR_PCT keeps it as the one body line of the block
; ES:BP; AX the MACRO keyword names the source level): an expansion begun (MACRO_CALL_START) with
; SUBST_FIND_ROUTINE 2646h and SUBST_TEXT_ROUTINE 267Bh, so SUBSTITUTE_LINE replaces each text
; macro's name by its text (no dummy arguments), and the line queued (START_QUEUED_TEXT) (formerly
; EXPAND_MACRO).
EXPAND_PCT_LINE:	call	MACRO_CALL_START	;@020B3
	mov	word ptr ds:[SUBST_FIND_ROUTINE], offset SUBST_FIND_TEXT_MACRO	;@020B6
	mov	word ptr ds:[SUBST_TEXT_ROUTINE], offset SUBST_TEXT_MACRO_TEXT	;@020BC
	call	SUBSTITUTE_LINE	;@020C2
	call	far ptr START_QUEUED_TEXT	;@020C5
	ret	;@020CA

; EXPAND_REPT: REPT's body queued again and again, the count in DX:BX.
EXPAND_REPT:	push	bx	;@020CB
	push	dx	;@020CC
	call	MACRO_CALL_START	;@020CD
	pop	dx	;@020D0
	pop	bx	;@020D1
@@1:	mov	ax, bx	;@020D2
	or	ax, dx	;@020D4
	je	@@2	;@020D6
	push	bx	;@020D8
	push	dx	;@020D9
	call	BIND_MACRO_PARAMS	;@020DA
	call	SUBSTITUTE_LINE	;@020DD
	call	FREE_PARAM_TEXTS	;@020E0
	pop	dx	;@020E3
	pop	bx	;@020E4
	sub	bx, 1	;@020E5
	sbb	dx, 0	;@020E8
	jmp	@@1	;@020EB
@@2:	call	far ptr START_QUEUED_TEXT	;@020ED
	ret	;@020F2

; PARSE_IRP, PARSE_IRPC, EXPAND_IRP, EXPAND_IRPC: IRP's and IRPC's list (the dummy argument is
; already added by DIR_IRP, DIR_IRPC), then the body queued once per item (per character for
; IRPC). PARSE_IRP: IRP's list copied to 420Ch, its length in MACRO_ARGS_LENGTH: in < > (nested;
; "!" keeps the next character; quoted strings whole), or up to a blank or the line's end;
; LINE_SCAN_POS is moved past it only in the < > form.
PARSE_IRP:	push	si	;@020F3
	push	es	;@020F4
	push	ss	;@020F5
	pop	es	;@020F6
	mov	di, NAME_BUFFER+0400h	;@020F7
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@020FA
	mov	bx, CHAR_CLASSES	;@020FE
@@1:	lodsb	;@02101
	xlat	;@02102
	test	al, 2	;@02103
	jne	@@1	;@02105
	dec	si	;@02107
	cmp	byte ptr [si], 3Ch	;@02108
	jne	@@11	;@0210B
	mov	dx, si	;@0210D
	inc	dx	;@0210F
	mov	ah, 1	;@02110
@@2:	inc	si	;@02112
@@3:	mov	al, byte ptr [si]	;@02113
	cmp	al, 3Ch	;@02115
	je	@@4	;@02117
	cmp	al, 3Eh	;@02119
	je	@@9	;@0211B
	cmp	al, 21h	;@0211D
	je	@@5	;@0211F
	cmp	al, 22h	;@02121
	je	@@6	;@02123
	cmp	al, 27h	;@02125
	je	@@6	;@02127
	xlat	;@02129
	test	al, 1	;@0212A
	je	@@2	;@0212C
	mov	cx, si	;@0212E
	mov	word ptr ds:[LINE_SCAN_POS], si	;@02130
	jmp	short @@10	;@02134
@@4:	inc	ah	;@02136
	jmp	@@2	;@02138
@@5:	inc	si	;@0213A
	mov	al, byte ptr [si]	;@0213B
	cmp	al, 0Dh	;@0213D
	jne	@@2	;@0213F
	jmp	@@3	;@02141
@@6:	mov	ch, al	;@02143
	inc	si	;@02145
@@7:	lodsb	;@02146
	cmp	al, 0Dh	;@02147
	je	@@8	;@02149
	cmp	al, ch	;@0214B
	jne	@@7	;@0214D
	cmp	byte ptr [si], ch	;@0214F
	jne	@@3	;@02151
	inc	si	;@02153
	jmp	@@7	;@02154
@@8:	dec	si	;@02156
	mov	cx, si	;@02157
	mov	word ptr ds:[LINE_SCAN_POS], si	;@02159
	jmp	short @@10	;@0215D
@@9:	dec	ah	;@0215F
	jne	@@2	;@02161
	mov	cx, si	;@02163
	inc	si	;@02165
	mov	word ptr ds:[LINE_SCAN_POS], si	;@02166
@@10:	mov	bx, dx	;@0216A
	sub	cx, bx	;@0216C
	mov	word ptr ds:[MACRO_ARGS_LENGTH], cx	;@0216E
	mov	si, bx	;@02172
	shr	cx, 1	;@02174
	rep movsw	;@02176
	rcl	cx, 1	;@02178
	rep movsb	;@0217A
	pop	es	;@0217C
	pop	si	;@0217D
	ret	;@0217E
@@11:	inc	si	;@0217F
	xor	cx, cx	;@02180
@@12:	test	al, 1	;@02182
	jne	@@13	;@02184
	mov	al, byte ptr [si-1]	;@02186
	stosb	;@02189
	inc	cx	;@0218A
	lodsb	;@0218B
	xlat	;@0218C
	test	al, 2	;@0218D
	je	@@12	;@0218F
@@13:	mov	word ptr ds:[MACRO_ARGS_LENGTH], cx	;@02191
	pop	es	;@02195
	pop	si	;@02196
	ret	;@02197

; PARSE_IRPC: IRPC's character list (in < >, nested, or up to a blank or the line's end) copied to
; 4226h, its length in MACRO_ARGS_LENGTH; LINE_SCAN_POS is moved past it only in the < > form.
PARSE_IRPC:	push	si	;@02198
	push	es	;@02199
	push	ss	;@0219A
	pop	es	;@0219B
	mov	di, NAME_BUFFER+0400h	;@0219C
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@0219F
	mov	bx, CHAR_CLASSES	;@021A3
@@1:	lodsb	;@021A6
	xlat	;@021A7
	test	al, 2	;@021A8
	jne	@@1	;@021AA
	dec	si	;@021AC
	cmp	byte ptr [si], 3Ch	;@021AD
	jne	@@6	;@021B0
	mov	dx, si	;@021B2
	inc	dx	;@021B4
	mov	ah, 1	;@021B5
@@2:	inc	si	;@021B7
	mov	al, byte ptr [si]	;@021B8
	cmp	al, 3Ch	;@021BA
	je	@@3	;@021BC
	cmp	al, 3Eh	;@021BE
	je	@@4	;@021C0
	xlat	;@021C2
	test	al, 1	;@021C3
	je	@@2	;@021C5
	mov	cx, si	;@021C7
	mov	word ptr ds:[LINE_SCAN_POS], si	;@021C9
	jmp	short @@5	;@021CD
@@3:	inc	ah	;@021CF
	jmp	@@2	;@021D1
@@4:	dec	ah	;@021D3
	jne	@@2	;@021D5
	mov	cx, si	;@021D7
	inc	si	;@021D9
	mov	word ptr ds:[LINE_SCAN_POS], si	;@021DA
@@5:	mov	bx, dx	;@021DE
	sub	cx, bx	;@021E0
	mov	word ptr ds:[MACRO_ARGS_LENGTH], cx	;@021E2
	mov	si, bx	;@021E6
	shr	cx, 1	;@021E8
	rep movsw	;@021EA
	rcl	cx, 1	;@021EC
	rep movsb	;@021EE
	pop	es	;@021F0
	pop	si	;@021F1
	ret	;@021F2
@@6:	inc	si	;@021F3
	xor	cx, cx	;@021F4
@@7:	test	al, 1	;@021F6
	jne	@@8	;@021F8
	mov	al, byte ptr [si-1]	;@021FA
	stosb	;@021FD
	inc	cx	;@021FE
	lodsb	;@021FF
	xlat	;@02200
	test	al, 2	;@02201
	je	@@7	;@02203
@@8:	mov	word ptr ds:[MACRO_ARGS_LENGTH], cx	;@02205
	pop	es	;@02209
	pop	si	;@0220A
	ret	;@0220B

; EXPAND_IRP: see the comment at PARSE_IRP, above.
EXPAND_IRP:	call	MACRO_CALL_START	;@0220C
	push	ss	;@0220F
	pop	es	;@02210
	mov	si, NAME_BUFFER+0400h	;@02211
	mov	di, LINE_BUFFER	;@02214
	mov	cx, word ptr ds:[MACRO_ARGS_LENGTH]	;@02217
	mov	word ptr ds:[LINE_SCAN_POS], di	;@0221B
@@1:	jcxz	@@7	;@0221F
@@2:	lodsb	;@02221
	cmp	al, 20h	;@02222
	ja	@@4	;@02224
	loop	@@2	;@02226
	jmp	short @@7	;@02228
@@3:	call	far ptr START_QUEUED_TEXT	;@0222A
	ret	;@0222F
@@4:	dec	si	;@02230
	cmp	al, 3Ch	;@02231
	je	@@6	;@02233
	cmp	al, 21h	;@02235
	je	@@6	;@02237
	mov	al, 3Ch	;@02239
	stosb	;@0223B
	call	COPY_ARGUMENT_TEXT	;@0223C
	mov	al, 3Eh	;@0223F
	stosb	;@02241
@@5:	jcxz	@@7	;@02242
	lodsb	;@02244
	stosb	;@02245
	dec	cx	;@02246
	jmp	@@1	;@02247
@@6:	call	@@10	;@02249
	jmp	@@5	;@0224C
@@7:	mov	al, 0Dh	;@0224E
	stosb	;@02250
@@8:	mov	si, word ptr ds:[LINE_SCAN_POS]	;@02251
	mov	bx, CHAR_CLASSES	;@02255
@@9:	lodsb	;@02258
	xlat	;@02259
	test	al, 2	;@0225A
	jne	@@9	;@0225C
	test	al, 1	;@0225E
	jne	@@3	;@02260
	dec	si	;@02262
	call	BIND_MACRO_PARAMS	;@02263
	call	SUBSTITUTE_LINE	;@02266
	call	FREE_PARAM_TEXTS	;@02269
	jmp	@@8	;@0226C
@@10:	jcxz	@@11	;@0226E
	xor	dl, dl	;@02270
	call	ARG_COPY_TEXT	;@02272
	jb	@@10	;@02275
@@11:	ret	;@02277

; ARG_COPY_TEXT, ARG_COPY_DONE, ARG_COPY_CHAR, ARG_COPY_OPEN, ARG_COPY_CLOSE, ARG_COPY_CLOSED,
; ARG_COPY_QUOTED: an argument's text copied from SI to DI, CX characters at most, DL the depth of
; < > brackets: a comma at depth 0 ends it (not copied); "!" is copied with the character after
; it; "<" goes a level deeper; a ">" that closes the outermost bracket is copied and returns with
; carry set; a quoted string is copied whole. Carry clear at the comma or when CX runs out.
ARG_COPY_TEXT:	and	dl, dl	;@02278
	jne	@@1	;@0227A
	cmp	byte ptr [si], 2Ch	;@0227C
	je	ARG_COPY_DONE	;@0227F
@@1:	lodsb	;@02281
	cmp	al, 22h	;@02282
	je	ARG_COPY_QUOTED	;@02284
	cmp	al, 27h	;@02286
	je	ARG_COPY_QUOTED	;@02288
	cmp	al, 21h	;@0228A
	je	ARG_COPY_CHAR	;@0228C
	cmp	al, 3Ch	;@0228E
	je	ARG_COPY_OPEN	;@02290
	cmp	al, 3Eh	;@02292
	je	ARG_COPY_CLOSE	;@02294
; ARG_COPY_LOOP: store the character AL at DI; on to the next (ARG_COPY_TEXT) while CX lasts.
ARG_COPY_LOOP:	stosb	;@02296
	loop	ARG_COPY_TEXT	;@02297
ARG_COPY_DONE:	clc	;@02299
	ret	;@0229A
ARG_COPY_CHAR:	stosb	;@0229B
	dec	cx	;@0229C
	je	ARG_COPY_DONE	;@0229D
	lodsb	;@0229F
	jmp	ARG_COPY_LOOP	;@022A0
ARG_COPY_OPEN:	inc	dl	;@022A2

; ARG_COPY_OPEN_STORE: the rest of ARG_COPY_OPEN (which falls into it; nothing jumps here): on to
; ARG_COPY_LOOP to store the "<" (formerly EXPAND_IRP_TO_ARG_COPY_LOOP).
ARG_COPY_OPEN_STORE:	jmp	ARG_COPY_LOOP	;@022A4
ARG_COPY_CLOSE:	and	dl, dl	;@022A6
	je	ARG_COPY_LOOP	;@022A8
	dec	dl	;@022AA
ARG_COPY_CLOSED:	jne	ARG_COPY_LOOP	;@022AC
	stosb	;@022AE
	dec	cx	;@022AF
	stc	;@022B0
	ret	;@022B1
ARG_COPY_QUOTED:	stosb	;@022B2
	dec	cx	;@022B3
	je	ARG_COPY_DONE	;@022B4
	mov	ah, al	;@022B6
@@1:	lodsb	;@022B8
	cmp	al, ah	;@022B9
	je	@@2	;@022BB
	stosb	;@022BD
	loop	@@1	;@022BE
	clc	;@022C0
	ret	;@022C1
@@2:	stosb	;@022C2
	dec	cx	;@022C3
	je	ARG_COPY_DONE	;@022C4
	cmp	byte ptr [si], al	;@022C6
	jne	ARG_COPY_TEXT	;@022C8
	jmp	@@1	;@022CA

; COPY_ARGUMENT_TEXT: copy an argument's text from SI to DI up to its comma (not copied) or CX
; characters, with one level of < > taken off (a stray > dropped), "!" kept with the character
; after it and quoted strings kept whole.
COPY_ARGUMENT_TEXT:	jcxz	@@4	;@022CC
@@1:	cmp	byte ptr [si], 2Ch	;@022CE
	je	@@4	;@022D1
	lodsb	;@022D3
	cmp	al, 22h	;@022D4
	je	@@7	;@022D6
	cmp	al, 27h	;@022D8
	je	@@7	;@022DA
	cmp	al, 21h	;@022DC
	je	@@5	;@022DE
	cmp	al, 3Ch	;@022E0
	je	@@6	;@022E2
	cmp	al, 3Eh	;@022E4
	je	@@3	;@022E6
@@2:	stosb	;@022E8
@@3:	loop	@@1	;@022E9
@@4:	ret	;@022EB
@@5:	stosb	;@022EC
	dec	cx	;@022ED
	je	@@4	;@022EE
	lodsb	;@022F0
	jmp	@@2	;@022F1
@@6:	dec	cx	;@022F3
	jcxz	@@4	;@022F4
	mov	dl, 1	;@022F6
	call	ARG_COPY_TEXT	;@022F8
	jae	COPY_ARGUMENT_TEXT	;@022FB
	dec	di	;@022FD
	jmp	COPY_ARGUMENT_TEXT	;@022FE
@@7:	stosb	;@02300
	dec	cx	;@02301
	je	@@4	;@02302
	mov	ah, al	;@02304
@@8:	lodsb	;@02306
	cmp	al, ah	;@02307
	je	@@9	;@02309
	stosb	;@0230B
	loop	@@8	;@0230C
	ret	;@0230E
@@9:	stosb	;@0230F
	dec	cx	;@02310
	je	@@4	;@02311
	cmp	byte ptr [si], al	;@02313
	jne	COPY_ARGUMENT_TEXT	;@02315
	jmp	@@8	;@02317

; EXPAND_IRPC: see the comment at PARSE_IRP, above.
EXPAND_IRPC:	call	MACRO_CALL_START	;@02319
	mov	si, NAME_BUFFER+0400h	;@0231C
	mov	di, LINE_BUFFER	;@0231F
	mov	cx, word ptr ds:[MACRO_ARGS_LENGTH]	;@02322
	mov	word ptr ds:[LINE_SCAN_POS], di	;@02326
	mov	bx, CHAR_CLASSES	;@0232A
	jcxz	@@3	;@0232D
@@1:	lodsb	;@0232F
	cmp	al, 3Ch	;@02330
	je	@@2	;@02332
	cmp	al, 3Eh	;@02334
	je	@@2	;@02336
	mov	byte ptr [di], 21h	;@02338
	mov	byte ptr [di+1], al	;@0233B
	mov	byte ptr [di+2], 2Ch	;@0233E
	add	di, 3	;@02342
@@2:	loop	@@1	;@02345
	dec	di	;@02347
@@3:	mov	byte ptr [di], 0Dh	;@02348
@@4:	mov	si, word ptr ds:[LINE_SCAN_POS]	;@0234B
	mov	bx, CHAR_CLASSES	;@0234F
@@5:	mov	al, byte ptr [si]	;@02352
	xlat	;@02354
	test	al, 2	;@02355
	je	@@6	;@02357
	inc	si	;@02359
	jmp	@@5	;@0235A
@@6:	test	al, 1	;@0235C
	jne	@@7	;@0235E
	call	BIND_MACRO_PARAMS	;@02360
	call	SUBSTITUTE_LINE	;@02363
	call	FREE_PARAM_TEXTS	;@02366
	jmp	@@4	;@02369
@@7:	call	far ptr START_QUEUED_TEXT	;@0236B
	ret	;@02370

; MACRO_CALL_ARGS: the macro call's next argument (MACRO_ARGUMENT) copied to 4226h, its length in
; MACRO_ARGS_LENGTH; the blanks and one comma after it are passed over (LINE_SCAN_POS).
MACRO_CALL_ARGS:	mov	di, NAME_BUFFER+0400h	;@02371
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@02374
	mov	bx, CHAR_CLASSES	;@02378
@@1:	lodsb	;@0237B
	xlat	;@0237C
	test	al, 2	;@0237D
	jne	@@1	;@0237F
	dec	si	;@02381
	call	MACRO_ARGUMENT	;@02382
	mov	bx, CHAR_CLASSES	;@02385
@@2:	lodsb	;@02388
	xlat	;@02389
	test	al, 2	;@0238A
	jne	@@2	;@0238C
	dec	si	;@0238E
	test	al, 1	;@0238F
	jne	@@3	;@02391
	cmp	byte ptr [si], 2Ch	;@02393
	jne	@@3	;@02396
	inc	si	;@02398
@@3:	mov	word ptr ds:[LINE_SCAN_POS], si	;@02399
	sub	di, NAME_BUFFER+0400h	;@0239D
	mov	word ptr ds:[MACRO_ARGS_LENGTH], di	;@023A1
	ret	;@023A5

; MACRO_CALL_START: begin an expansion of the macro, REPT, IRP, IRPC or % block ES:BP (its address
; kept in CURRENT_MACRO_BLOCK): SUBST_FIND_ROUTINE and SUBST_TEXT_ROUTINE set to the dummy argument
; search (SUBST_FIND_PARAM) and text (SUBST_PARAM_TEXT), and a source level pushed (PUSH_SOURCE) named by the symbol AX
; (the macro or the keyword).
MACRO_CALL_START:	mov	word ptr ds:[SUBST_FIND_ROUTINE], offset SUBST_FIND_PARAM	;@023A6
	mov	word ptr ds:[SUBST_TEXT_ROUTINE], offset SUBST_PARAM_TEXT	;@023AC
	mov	word ptr ds:[CURRENT_MACRO_BLOCK], bp	;@023B2
	mov	word ptr ds:[CURRENT_MACRO_BLOCK+2], es	;@023B6
	call	far ptr HANDLE_ADDRESS	;@023BA
	mov	cl, byte ptr es:[bp+SYM_NAME_LENGTH]	;@023BF
	xor	ch, ch	;@023C3
	les	di, dword ptr es:[bp+SYM_NAME]	;@023C5
	call	far ptr PUSH_SOURCE	;@023C9
	ret	;@023CE

; BIND_MACRO_PARAMS, FREE_PARAM_TEXTS: each parameter of the expansion (MAC_PARAMS list) given its
; text (MPARAM_TEXT, MPARAM_TEXT_LENGTH): a dummy argument the call's next argument
; (MACRO_CALL_ARGS), a LOCAL name a unique "??nnnn" (four hex digits; LOCAL_NAME_COUNTER counts
; them; with LOCALS on and the name beginning with the local prefix, that prefix instead of "??");
; and those texts freed again.
BIND_MACRO_PARAMS:	les	bp, dword ptr ds:[CURRENT_MACRO_BLOCK]	;@023CF
	mov	cx, word ptr es:[bp+MAC_PARAMS]	;@023D3
@@1:	jcxz	@@4	;@023D7
	mov	ax, cx	;@023D9
	call	far ptr HANDLE_ADDRESS	;@023DB
	cmp	byte ptr es:[bp+MPARAM_LOCAL], 0	;@023E0
	je	@@5	;@023E5
	mov	ax, 3F3Fh	;@023E7
	test	word ptr ds:[MODE_FLAGS], 8000h	;@023EA
	je	@@3	;@023F0
	push	es	;@023F2
	push	bp	;@023F3
	push	ax	;@023F4
	mov	ax, word ptr es:[bp+MPARAM_SYMBOL]	;@023F5
	call	far ptr HANDLE_ADDRESS	;@023F9
	pop	ax	;@023FE
	cmp	byte ptr es:[bp+SYM_NAME_LENGTH], 1	;@023FF
	jbe	@@2	;@02404
	les	di, dword ptr es:[bp+SYM_NAME]	;@02406
	mov	cx, word ptr ds:[LOCAL_PREFIX]	;@0240A
	cmp	cx, word ptr es:[di]	;@0240E
	jne	@@2	;@02411
	mov	ax, cx	;@02413
@@2:	pop	bp	;@02415
	pop	es	;@02416
@@3:	mov	di, NAME_BUFFER+0400h	;@02417
	mov	word ptr [di], ax	;@0241A
	add	di, 2	;@0241C
	mov	ax, word ptr ds:[LOCAL_NAME_COUNTER]	;@0241F
	call	PUT_HEX_WORD_3	;@02422
	inc	word ptr ds:[LOCAL_NAME_COUNTER]	;@02425
	mov	cx, di	;@02429
	mov	si, NAME_BUFFER+0400h	;@0242B
	sub	cx, si	;@0242E
	jmp	short @@6	;@02430
@@4:	ret	;@02432
@@5:	push	es	;@02433
	push	bp	;@02434
	call	MACRO_CALL_ARGS	;@02435
	pop	bp	;@02438
	pop	es	;@02439
	mov	cx, word ptr ds:[MACRO_ARGS_LENGTH]	;@0243A
	mov	si, NAME_BUFFER+0400h	;@0243E
@@6:	mov	word ptr es:[bp+MPARAM_TEXT_LENGTH], cx	;@02441
	jcxz	@@7	;@02445
	mov	ax, cx	;@02447
	push	es	;@02449
	push	bp	;@0244A
	call	far ptr ALLOC_HANDLE	;@0244B
	inc	cx	;@02450
	shr	cx, 1	;@02451
	rep movsw	;@02453
	pop	bp	;@02455
	pop	es	;@02456
	mov	word ptr es:[bp+MPARAM_TEXT], ax	;@02457
@@7:	mov	cx, word ptr es:[bp+MPARAM_NEXT]	;@0245B
	jmp	@@1	;@0245F
FREE_PARAM_TEXTS:	les	bp, dword ptr ds:[CURRENT_MACRO_BLOCK]	;@02462
	mov	cx, word ptr es:[bp+MAC_PARAMS]	;@02466
@@1:	jcxz	@@2	;@0246A
	mov	ax, cx	;@0246C
	call	far ptr HANDLE_ADDRESS	;@0246E
	mov	cx, word ptr es:[bp+MPARAM_NEXT]	;@02473
	mov	dx, word ptr es:[bp+MPARAM_TEXT_LENGTH]	;@02477
	and	dx, dx	;@0247B
	je	@@1	;@0247D
	mov	ax, word ptr es:[bp+MPARAM_TEXT]	;@0247F
	call	far ptr FREE_HANDLE	;@02483
	jmp	@@1	;@02488
@@2:	ret	;@0248A

; SUBSTITUTE_LINE: every line of the expansion's body (CURRENT_MACRO_BLOCK's MAC_BODY) copied to
; 4226h with each name that SUBST_FIND_ROUTINE finds replaced by the text SUBST_TEXT_ROUTINE gives
; (& joins a name to its neighbours; in a quoted string only a name after an & is replaced; the
; text after ";;" is left out), and queued as a source line (QUEUE_TEXT_LINE).
SUBSTITUTE_LINE:	les	bp, dword ptr ds:[CURRENT_MACRO_BLOCK]	;@0248B
	mov	cx, word ptr es:[bp+MAC_BODY]	;@0248F
@@1:	jcxz	@@3	;@02493
	mov	ax, cx	;@02495
	call	far ptr HANDLE_ADDRESS	;@02497
	mov	cl, byte ptr es:[bp+MBODY_COUNT]	;@0249C
	xor	ch, ch	;@024A0
	mov	di, bp	;@024A2
	add	di, 4	;@024A4
@@2:	push	cx	;@024A7
	push	di	;@024A8
	push	es	;@024A9
	push	bp	;@024AA
	mov	ax, word ptr es:[di]	;@024AB
	call	far ptr SMALL_HANDLE_ADDRESS	;@024AE
	push	es	;@024B3
	pop	ds	;@024B4
	mov	si, di	;@024B5
	push	ss	;@024B7
	pop	es	;@024B8
	mov	di, NAME_BUFFER+0400h	;@024B9
	call	@@4	;@024BC
	push	ss	;@024BF
	pop	ds	;@024C0
	mov	bx, NAME_BUFFER+0400h	;@024C1
	call	far ptr QUEUE_TEXT_LINE	;@024C4
	pop	bp	;@024C9
	pop	es	;@024CA
	pop	di	;@024CB
	pop	cx	;@024CC
	add	di, 3	;@024CD
	loop	@@2	;@024D0
	mov	cx, word ptr es:[bp+MBODY_NEXT]	;@024D2
	jmp	@@1	;@024D6
@@3:	ret	;@024D8
@@4:	mov	bx, CHAR_CLASSES	;@024D9
@@5:	lodsb	;@024DC
@@6:	stosb	;@024DD
	xlat	byte ptr ss:[bx]	;@024DE
	test	al, 2	;@024E0
	jne	@@5	;@024E2
	dec	di	;@024E4
	test	al, 80h	;@024E5
	jne	@@12	;@024E7
	test	al, 40h	;@024E9
	jne	@@15	;@024EB
	test	al, 10h	;@024ED
	jne	@@9	;@024EF
	test	al, 4	;@024F1
	jne	@@11	;@024F3
	test	al, 1	;@024F5
	jne	@@18	;@024F7
@@7:	inc	di	;@024F9
	jmp	@@5	;@024FA
@@8:	lodsb	;@024FC
	cmp	al, 26h	;@024FD
	jne	@@6	;@024FF
	stosb	;@02501
	jmp	@@8	;@02502
@@9:	dec	si	;@02504
@@10:	lodsb	;@02505
	cmp	al, 26h	;@02506
	je	@@6	;@02508
	stosb	;@0250A
	xlat	byte ptr ss:[bx]	;@0250B
	test	al, 90h	;@0250D
	jne	@@10	;@0250F
	dec	si	;@02511
	dec	di	;@02512
	jmp	@@5	;@02513
@@11:	test	word ptr ss:[MODE_FLAGS], 1000h	;@02515
	jne	@@7	;@0251C
@@12:	cmp	byte ptr [si-1], 26h	;@0251E
	je	@@8	;@02522
	dec	si	;@02524
	push	di	;@02525
	call	@@24	;@02526
	pop	ax	;@02529
	jcxz	@@5	;@0252A
	mov	di, ax	;@0252C
	call	@@27	;@0252E
	jmp	@@5	;@02531
@@13:	mov	al, 0Dh	;@02533
@@14:	stosb	;@02535
	ret	;@02536
@@15:	dec	si	;@02537
	lodsb	;@02538
	stosb	;@02539
	mov	ah, al	;@0253A
@@16:	lodsb	;@0253C
	cmp	al, 0Dh	;@0253D
	je	@@14	;@0253F
	stosb	;@02541
	cmp	al, 26h	;@02542
	je	@@17	;@02544
	cmp	al, ah	;@02546
	jne	@@16	;@02548
	lodsb	;@0254A
	cmp	al, ah	;@0254B
	jne	@@6	;@0254D
	stosb	;@0254F
	jmp	@@16	;@02550
@@17:	push	ax	;@02552
	call	@@21	;@02553
	pop	ax	;@02556
	jmp	@@16	;@02557
@@18:	dec	si	;@02559
	lodsb	;@0255A
	cmp	al, 0Dh	;@0255B
	je	@@14	;@0255D
	stosb	;@0255F
	lodsb	;@02560
	cmp	al, 3Bh	;@02561
	je	@@13	;@02563
	test	word ptr ss:[MODE_FLAGS], 1000h	;@02565
	jne	@@19	;@0256C
	jmp	@@6	;@0256E
@@19:	stosb	;@02571
@@20:	lodsb	;@02572
	cmp	al, 0Dh	;@02573
	je	@@14	;@02575
	stosb	;@02577
	cmp	al, 26h	;@02578
	jne	@@20	;@0257A
	call	@@21	;@0257C
	jmp	@@20	;@0257F
@@21:	mov	al, byte ptr [si]	;@02581
	xlat	byte ptr ss:[bx]	;@02583
	test	al, 80h	;@02585
	je	@@23	;@02587
	push	di	;@02589
	call	@@24	;@0258A
	pop	dx	;@0258D
	jcxz	@@23	;@0258E
	mov	di, dx	;@02590
	cmp	di, NAME_BUFFER+0400h	;@02592
	je	@@22	;@02596
	cmp	byte ptr es:[di-1], 26h	;@02598
	jne	@@22	;@0259D
	dec	di	;@0259F
@@22:	call	@@27	;@025A0
	cmp	byte ptr [si], 26h	;@025A3
	jne	@@23	;@025A6
	inc	si	;@025A8
@@23:	ret	;@025A9
@@24:	mov	bp, di	;@025AA
	lodsb	;@025AC
	stosb	;@025AD
@@25:	lodsb	;@025AE
	cmp	al, 26h	;@025AF
	je	@@26	;@025B1
	stosb	;@025B3
	xlat	byte ptr ss:[bx]	;@025B4
	test	al, 90h	;@025B6
	jne	@@25	;@025B8
	dec	di	;@025BA
@@26:	dec	si	;@025BB
	push	ds	;@025BC
	push	si	;@025BD
	push	es	;@025BE
	push	di	;@025BF
	mov	cx, di	;@025C0
	mov	si, bp	;@025C2
	sub	cx, si	;@025C4
	push	ss	;@025C6
	pop	ds	;@025C7
	call	word ptr ds:[SUBST_FIND_ROUTINE]	;@025C8
	pop	di	;@025CC
	pop	es	;@025CD
	pop	si	;@025CE
	pop	ds	;@025CF
	ret	;@025D0
@@27:	push	ds	;@025D1
	push	si	;@025D2
	push	es	;@025D3
	push	di	;@025D4
	push	ss	;@025D5
	pop	ds	;@025D6
	mov	ax, cx	;@025D7
	call	far ptr HANDLE_ADDRESS	;@025D9
	call	word ptr ds:[SUBST_TEXT_ROUTINE]	;@025DE
	push	es	;@025E2
	pop	ds	;@025E3
	mov	si, di	;@025E4
	pop	di	;@025E6
	pop	es	;@025E7
	shr	cx, 1	;@025E8
	rep movsw	;@025EA
	rcl	cx, 1	;@025EC
	rep movsb	;@025EE
	pop	si	;@025F0
	pop	ds	;@025F1
	ret	;@025F2
SUBST_FIND_PARAM	label	near	; a macro call's dummy argument search (SUBST_FIND_ROUTINE, MACRO_CALL_START)
	les	bp, dword ptr ds:[CURRENT_MACRO_BLOCK]	;@025F3
	mov	dx, cx	;@025F7
	mov	cx, word ptr es:[bp+MAC_PARAMS]	;@025F9
; SUBST_NEXT_ARG, SUBST_SKIP_ARG, SUBST_COMPARE, SUBST_DONE: the rest of SUBSTITUTE_LINE's dummy
; argument search (SUBST_FIND_ROUTINE SUBST_FIND_PARAM, which starts just above): the parameters of
; CURRENT_MACRO_BLOCK (MAC_PARAMS) searched for the name at SI, CX long: the same length, then the
; text compared (exactly with OPTION_FLAGS bit 1, else upper-cased); CX = the parameter's block, 0
; when none. After SUBST_DONE follow the other substitution routines: SUBST_FIND_TEXT_MACRO (EXPAND_PCT_LINE's
; search: CX = the name's symbol when it is a text macro, else 0, an undefined one marked
; UNDEF_FLAGS 2), SUBST_PARAM_TEXT (a parameter's text, MPARAM_TEXT and MPARAM_TEXT_LENGTH) and SUBST_TEXT_MACRO_TEXT (a text
; macro's text, CX 0 when undefined).
SUBST_NEXT_ARG	label	near
@@28:	jcxz	SUBST_DONE	;@025FD
	mov	ax, cx	;@025FF
	call	far ptr HANDLE_ADDRESS	;@02601
	push	word ptr es:[bp+MPARAM_NEXT]	;@02606
	mov	ax, word ptr es:[bp+MPARAM_SYMBOL]	;@0260A
	call	far ptr HANDLE_ADDRESS	;@0260E
	cmp	dl, byte ptr es:[bp+SYM_NAME_LENGTH]	;@02613
	je	SUBST_COMPARE	;@02617
SUBST_SKIP_ARG	label	near
@@29:	pop	cx	;@02619
	jmp	SUBST_NEXT_ARG	;@0261A
SUBST_COMPARE	label	near
@@30:	push	cx	;@0261C
	mov	cx, dx	;@0261D
	les	di, dword ptr es:[bp+SYM_NAME]	;@0261F
	push	si	;@02623
	test	word ptr ds:[OPTION_FLAGS], 2	;@02624
	je	@@31	;@0262A
	repe cmpsb	;@0262C
	jmp	short @@32	;@0262E
@@31:	lodsb	;@02630
	mov	ah, al	;@02631
	xlat	;@02633
	and	al, 20h	;@02634
	sub	ah, al	;@02636
	mov	al, byte ptr es:[di]	;@02638
	inc	di	;@0263B
	cmp	ah, al	;@0263C
	loope	@@31	;@0263E
@@32:	pop	si	;@02640
	pop	cx	;@02641
	jne	SUBST_SKIP_ARG	;@02642
	pop	ax	;@02644
SUBST_DONE	label	near
@@33:	ret	;@02645
SUBST_FIND_TEXT_MACRO	label	near	; EXPAND_PCT_LINE's search, for a text macro (SUBST_FIND_ROUTINE)
	mov	bx, si	;@02646
	call	FIND_OR_ADD_SYMBOL	;@02648
	mov	bx, CHAR_CLASSES	;@0264B
	mov	ax, dx	;@0264E
	call	far ptr HANDLE_ADDRESS	;@02650
	xor	cx, cx	;@02655
	mov	al, byte ptr es:[bp+SYM_KIND]	;@02657
	and	al, 3Fh	;@0265B
	jne	@@34	;@0265D
	or	byte ptr es:[bp+UNDEF_FLAGS], 2	;@0265F
	ret	;@02664
@@34:	cmp	al, 1	;@02665
	je	@@35	;@02667
	ret	;@02669
@@35:	mov	cx, dx	;@0266A
	ret	;@0266C
SUBST_PARAM_TEXT	label	near	; a dummy argument's text (SUBST_TEXT_ROUTINE, MACRO_CALL_START)
	mov	ax, word ptr es:[bp+MPARAM_TEXT]	;@0266D
	mov	cx, word ptr es:[bp+MPARAM_TEXT_LENGTH]	;@02671
	call	far ptr SMALL_HANDLE_ADDRESS	;@02675
	ret	;@0267A
SUBST_TEXT_MACRO_TEXT	label	near	; a text macro's text (SUBST_TEXT_ROUTINE, EXPAND_PCT_LINE)
	push	bx	;@0267B
	call	SYMBOL_DATA	;@0267C
	pop	bx	;@0267F
	call	far ptr HANDLE_ADDRESS	;@02680
	test	byte ptr es:[bp+DATA_FLAGS], 1	;@02685
	je	@@36	;@0268A
	mov	ax, word ptr es:[bp+TEXT_HANDLE]	;@0268C
	mov	cx, word ptr es:[bp+TEXT_LENGTH]	;@02690
	call	far ptr SMALL_HANDLE_ADDRESS	;@02694
	ret	;@02699
@@36:	xor	cx, cx	;@0269A
	ret	;@0269C

; PUT_HEX_WORD_3: AX in four hex digits (another copy).
PUT_HEX_WORD_3:	push	ax	;@0269D
	mov	al, ah	;@0269E
	call	@@1	;@026A0
	pop	ax	;@026A3
@@1:	mov	ah, al	;@026A4
	mov	cl, 4	;@026A6
	shr	al, cl	;@026A8
	call	@@2	;@026AA
	mov	al, ah	;@026AD
	and	al, 0Fh	;@026AF
@@2:	cmp	al, 0Ah	;@026B1
	jae	@@3	;@026B3
	add	al, 30h	;@026B5
	mov	byte ptr [di], al	;@026B7
	inc	di	;@026B9
	ret	;@026BA
@@3:	add	al, 37h	;@026BB
	mov	byte ptr [di], al	;@026BD
	inc	di	;@026BF
	ret	;@026C0

; MACRO_ARGUMENT: one actual argument of a macro call (<...> nesting, quotes, %expr).
MACRO_ARGUMENT:	call	@@7	;@026C1
	mov	al, byte ptr [si]	;@026C4
	cmp	al, 3Ch	;@026C6
	jne	@@1	;@026C8
	inc	si	;@026CA
	call	@@2	;@026CB
	mov	al, byte ptr [si]	;@026CE
	cmp	al, 3Eh	;@026D0
	jne	MACRO_ARGUMENT	;@026D2
	inc	si	;@026D4
	jmp	MACRO_ARGUMENT	;@026D5
@@1:	ret	;@026D7
@@2:	mov	al, byte ptr [si]	;@026D8
	cmp	al, 3Ch	;@026DA
	je	@@5	;@026DC
	call	@@7	;@026DE
@@3:	mov	al, byte ptr [si]	;@026E1
	cmp	al, 0Dh	;@026E3
	je	@@6	;@026E5
	cmp	al, 3Eh	;@026E7
	je	@@6	;@026E9
	cmp	al, 21h	;@026EB
	jb	@@4	;@026ED
	cmp	al, 2Ch	;@026EF
	je	@@4	;@026F1
	cmp	al, 3Bh	;@026F3
	jne	@@2	;@026F5
@@4:	inc	si	;@026F7
	mov	byte ptr [di], al	;@026F8
	inc	di	;@026FA
	jmp	@@3	;@026FB
@@5:	mov	byte ptr [di], al	;@026FD
	inc	si	;@026FF
	inc	di	;@02700
	call	@@2	;@02701
	mov	al, byte ptr [si]	;@02704
	cmp	al, 3Eh	;@02706
	jne	@@2	;@02708
	mov	byte ptr [di], al	;@0270A
	inc	di	;@0270C
	inc	si	;@0270D
	jmp	@@2	;@0270E
@@6:	ret	;@02710
@@7:	mov	al, byte ptr [si]	;@02711
	cmp	al, 22h	;@02713
	je	@@9	;@02715
	cmp	al, 27h	;@02717
	je	@@9	;@02719
	cmp	al, 25h	;@0271B
	je	@@12	;@0271D
	cmp	al, 21h	;@0271F
	je	@@11	;@02721
	cmp	al, 3Bh	;@02723
	je	@@8	;@02725
	cmp	al, 2Ch	;@02727
	je	@@8	;@02729
	cmp	al, 21h	;@0272B
	cmc	;@0272D
	jae	@@8	;@0272E
	cmp	al, 3Ch	;@02730
	je	@@8	;@02732
	cmp	al, 3Eh	;@02734
	je	@@8	;@02736
	mov	byte ptr [di], al	;@02738
	inc	di	;@0273A
	inc	si	;@0273B
	jmp	@@7	;@0273C
@@8:	ret	;@0273E
@@9:	mov	ah, al	;@0273F
	mov	byte ptr [di], al	;@02741
	inc	di	;@02743
	inc	si	;@02744
@@10:	mov	al, byte ptr [si]	;@02745
	cmp	al, 0Dh	;@02747
	je	@@8	;@02749
	inc	si	;@0274B
	mov	byte ptr [di], al	;@0274C
	inc	di	;@0274E
	cmp	al, ah	;@0274F
	jne	@@10	;@02751
	mov	al, byte ptr [si]	;@02753
	cmp	al, ah	;@02755
	jne	@@7	;@02757
	inc	si	;@02759
	mov	byte ptr [di], al	;@0275A
	inc	di	;@0275C
	jmp	@@10	;@0275D
@@11:	inc	si	;@0275F
	mov	al, byte ptr [si]	;@02760
	cmp	al, 0Dh	;@02762
	je	@@8	;@02764
	mov	byte ptr [di], al	;@02766
	inc	si	;@02768
	inc	di	;@02769
	jmp	@@7	;@0276A
@@12:	xor	ax, ax	;@0276C
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al	;@0276E
	mov	word ptr ds:[TOKENS_END], ax	;@02771
	inc	si	;@02774
	mov	word ptr ds:[LINE_SCAN_POS], si	;@02775
	mov	si, ax	;@02779
	call	PERCENT_ARGUMENT	;@0277B
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@0277E
	ret	;@02782

; PERCENT_ARGUMENT: the text of a %expr argument (after the %, from LINE_SCAN_POS) written at DI,
; DI moved past it: a text macro's name gives its text (leading blanks dropped when MODE_FLAGS
; 4000h is set); anything else is evaluated as an expression (PARSE_OPERAND, OPERAND_VALUE) and
; its value written as a number in the current radix (no leading zeros; a 0 before a first digit
; that is a letter); then LINE_SCAN_POS is moved on to the next blank, comma, ";" or the line's
; end (formerly MACRO_TEXT_ARGUMENT).
PERCENT_ARGUMENT:	push	es	;@02783
	push	bx	;@02784
	push	di	;@02785
	call	NEXT_TOKEN_RAW	;@02786
	jne	@@5	;@02789
	and	dh, dh	;@0278B
	je	@@4	;@0278D
	mov	ax, dx	;@0278F
	call	far ptr HANDLE_ADDRESS	;@02791
	mov	al, byte ptr es:[bp+SYM_KIND]	;@02796
	and	al, 3Fh	;@0279A
	cmp	al, 1	;@0279C
	jne	@@4	;@0279E
	add	si, 2	;@027A0
	call	SYMBOL_DATA	;@027A3
	call	far ptr HANDLE_ADDRESS	;@027A6
	mov	ax, word ptr es:[bp+TEXT_HANDLE]	;@027AB
	mov	cx, word ptr es:[bp+TEXT_LENGTH]	;@027AF
	call	far ptr SMALL_HANDLE_ADDRESS	;@027B3
	jcxz	@@7	;@027B8
	test	word ptr ds:[MODE_FLAGS], 4000h	;@027BA
	je	@@2	;@027C0
@@1:	mov	al, byte ptr es:[di]	;@027C2
	cmp	al, 20h	;@027C5
	ja	@@2	;@027C7
	inc	di	;@027C9
	loop	@@1	;@027CA
	jmp	short @@7	;@027CC
@@2:	pop	bx	;@027CE
@@3:	mov	al, byte ptr es:[di]	;@027CF
	inc	di	;@027D2
	mov	byte ptr [bx], al	;@027D3
	inc	bx	;@027D5
	loop	@@3	;@027D6
	push	bx	;@027D8
	jmp	short @@7	;@027D9
@@4:	call	PARSE_OPERAND	;@027DB
	je	@@6	;@027DE
@@5:	call	NEW_OPERAND	;@027E0
@@6:	call	OPERAND_VALUE	;@027E3
	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0	;@027E6
	pop	di	;@027EB
	call	@@10	;@027EC
	push	di	;@027EF
@@7:	call	NEXT_TOKEN	;@027F0
	pop	di	;@027F3
	pop	bx	;@027F4
	pop	es	;@027F5
	push	si	;@027F6
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@027F7
	cmp	al, 21h	;@027FB
	jb	@@9	;@027FD
	dec	si	;@027FF
@@8:	mov	al, byte ptr [si]	;@02800
	cmp	al, 21h	;@02802
	jb	@@9	;@02804
	cmp	al, 2Ch	;@02806
	je	@@9	;@02808
	cmp	al, 3Bh	;@0280A
	je	@@9	;@0280C
	inc	si	;@0280E
	jmp	@@8	;@0280F
@@9:	mov	word ptr ds:[LINE_SCAN_POS], si	;@02811
	pop	si	;@02815
	ret	;@02816
@@10:	mov	bl, byte ptr ds:[RADIX_AND_STACK_FLAGS]	;@02817
	and	bl, 0Fh	;@0281B
	je	@@13	;@0281E
	inc	bl	;@02820
	cmp	bl, 2	;@02822
	je	@@11	;@02825
	cmp	bl, 8	;@02827
	je	@@12	;@0282A
	cmp	bl, 0Ah	;@0282C
	je	@@13	;@0282F
	mov	bx, POWERS_OF_16	;@02831
	jmp	short @@14	;@02834
@@11:	mov	bx, BIT_MASKS_6C0	;@02836
	jmp	short @@14	;@02839
@@12:	mov	bx, BIT_MASKS_694	;@0283B
	jmp	short @@14	;@0283E
@@13:	mov	bx, POWERS_OF_TEN	;@02840
@@14:	xor	dl, dl	;@02843
@@15:	call	@@16	;@02845
	add	bx, 4	;@02848
	cmp	word ptr [bx], 1	;@0284B
	jne	@@15	;@0284E
	cmp	word ptr [bx+2], 0	;@02850
	jne	@@15	;@02854
	mov	dh, al	;@02856
	jmp	short @@18	;@02858
@@16:	mov	dh, 0FFh	;@0285A
@@17:	inc	dh	;@0285C
	sub	ax, word ptr [bx]	;@0285E
	sbb	cx, word ptr [bx+2]	;@02860
	jae	@@17	;@02863
	add	ax, word ptr [bx]	;@02865
	adc	cx, word ptr [bx+2]	;@02867
	cmp	dl, dh	;@0286A
	jne	@@18	;@0286C
	ret	;@0286E
@@18:	cmp	dh, 0Ah	;@0286F
	jae	@@19	;@02872
	mov	dl, 0FFh	;@02874
	add	dh, 30h	;@02876
	mov	byte ptr [di], dh	;@02879
	inc	di	;@0287B
	ret	;@0287C
@@19:	and	dl, dl	;@0287D
	jne	@@20	;@0287F
	mov	byte ptr [di], 30h	;@02881
	inc	di	;@02884
@@20:	mov	dl, 0FFh	;@02885
	add	dh, 37h	;@02887
	mov	byte ptr [di], dh	;@0288A
	inc	di	;@0288C
	ret	;@0288D

; SET_SOURCE_LINE: copy the line at ES:DI (to its carriage return) into the line buffer.
SET_SOURCE_LINE:	mov	si, LINE_BUFFER	;@0288E
@@1:	mov	al, byte ptr es:[di]	;@02891
	mov	byte ptr [si], al	;@02894
	inc	si	;@02896
	inc	di	;@02897
	cmp	al, 0Dh	;@02898
	jne	@@1	;@0289A
	mov	si, LINE_BUFFER	;@0289C
	mov	word ptr ds:[LINE_SCAN_POS], si	;@0289F
	xor	ax, ax	;@028A3
	mov	word ptr ds:[TOKENS_END], ax	;@028A5
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al	;@028A8
	ret	;@028AB

; READ_SOURCE_LINE: the next source line into the line buffer at LINE_BUFFER, and start tokenizing it.
READ_SOURCE_LINE:	mov	di, LINE_BUFFER	;@028AC
	mov	cx, 400h	;@028AF
	call	far ptr FAR_READ_SOURCE_LINE	;@028B2
	mov	si, LINE_BUFFER	;@028B7
	mov	word ptr ds:[LINE_SCAN_POS], si	;@028BA
	xor	ax, ax	;@028BE
	mov	word ptr ds:[TOKENS_END], ax	;@028C0
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al	;@028C3
	ret	;@028C6
	even	;@028C7

; SKIP_REST_OF_LINE: pass over the rest of the line, unless it is all tokenized
; (LINE_FULLY_TOKENIZED): from LINE_SCAN_POS to its carriage return or ";", quoted strings skipped
; whole and a "\" joining the next line (CONTINUE_LINE); no tokens are made and LINE_SCAN_POS is
; left as it is (formerly TOKENIZE_REST).
SKIP_REST_OF_LINE:	cmp	byte ptr ds:[LINE_FULLY_TOKENIZED], 0	;@028C8
	je	@@1	;@028CD
	ret	;@028CF
@@1:	push	si	;@028D0
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@028D1
@@2:	mov	bx, CHAR_CLASSES	;@028D5
@@3:	lodsb	;@028D8
	xlat	;@028D9
	test	al, 1	;@028DA
	jne	@@6	;@028DC
	test	al, 40h	;@028DE
	jne	@@4	;@028E0
	and	al, al	;@028E2
	jne	@@3	;@028E4
	dec	si	;@028E6
	push	si	;@028E7
	call	CONTINUE_LINE	;@028E8
	pop	si	;@028EB
	jmp	@@2	;@028EC
@@4:	mov	ah, byte ptr [si-1]	;@028EE
@@5:	lodsb	;@028F1
	cmp	al, ah	;@028F2
	je	@@7	;@028F4
	cmp	al, 0Dh	;@028F6
	jne	@@5	;@028F8
@@6:	pop	si	;@028FA
	ret	;@028FB
@@7:	cmp	byte ptr [si], ah	;@028FC
	jne	@@3	;@028FE
	inc	si	;@02900
	jmp	@@5	;@02901

; CONTINUE_LINE: a "\" at a line's end (in MASM mode): the next line is read onto this one.
CONTINUE_LINE:	mov	di, si	;@02903
	push	ss	;@02905
	pop	es	;@02906
	mov	al, 20h	;@02907
	stosb	;@02909
	mov	cx, LINE_SCAN_POS	;@0290A
	sub	cx, di	;@0290D
	push	di	;@0290F
	call	far ptr FAR_READ_CURRENT_LINE	;@02910
	pop	bx	;@02915
	test	byte ptr ds:[PASS_FLAGS], 1	;@02916
	jne	@@1	;@0291B
	ret	;@0291D
@@1:	call	far ptr LIST_TEXT	;@0291E
	ret	;@02923

; NEXT_TOKEN: the token at SI of the line's tokens (TOKEN_TABLE at 4628h, up to TOKENS_END); when
; they are used up and the line is not all tokenized (LINE_FULLY_TOKENIZED) the lexer (LEX_NEXT)
; makes the next one from LINE_SCAN_POS. Zero flag clear at the end of the line, else set with the
; token in AX: for a symbol (DX, its handle) its SYM_TOKEN and BL 0; a text macro or alias is
; expanded (TOKEN_TEXT_MACRO, TOKEN_ALIAS) unless LEXER_FLAGS bit 1 (2) is set.
NEXT_TOKEN:	cmp	si, word ptr ds:[TOKENS_END]	;@02924
	jae	@@6	;@02928
	mov	dx, word ptr [si+TOKEN_TABLE]	;@0292A
	and	dh, dh	;@0292E
	je	@@2	;@02930
	push	es	;@02932
	push	bp	;@02933
	mov	ax, dx	;@02934
	call	far ptr HANDLE_ADDRESS	;@02936
	mov	al, byte ptr es:[bp+SYM_KIND]	;@0293B
	and	al, 3Fh	;@0293F
	cmp	al, 1	;@02941
	je	@@4	;@02943
	cmp	al, 0Eh	;@02945
	je	@@5	;@02947
@@1:	mov	ax, word ptr es:[bp+SYM_TOKEN]	;@02949
	pop	bp	;@0294D
	pop	es	;@0294E
	xor	bl, bl	;@0294F
	ret	;@02951
@@2:	mov	ax, dx	;@02952
@@3:	ret	;@02954
	even	;@02955
@@4:	test	byte ptr ss:[LEXER_FLAGS], 2	;@02956
	jne	@@1	;@0295C
	mov	ax, dx	;@0295E
	call	far ptr HANDLE_ADDRESS	;@02960
	push	ss	;@02965
	pop	ds	;@02966
	jmp	TOKEN_TEXT_MACRO	;@02967
@@5:	test	byte ptr ss:[LEXER_FLAGS], 2	;@0296A
	jne	@@1	;@02970
	mov	ax, dx	;@02972
	call	far ptr HANDLE_ADDRESS	;@02974
	push	ss	;@02979
	pop	ds	;@0297A
	jmp	TOKEN_ALIAS	;@0297B
@@6:	cmp	byte ptr ds:[LINE_FULLY_TOKENIZED], 0	;@0297E
	jne	@@3	;@02983
	mov	di, si	;@02985
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@02987

; LEX_NEXT: the lexer: the next character of the line (SI) picks its handler from the table at
; LEX_CHAR_HANDLERS, one word per character (blanks and controls come back here).
LEX_NEXT:	lodsb	;@0298B
	xor	ah, ah	;@0298C
	mov	bx, ax	;@0298E
	shl	bx, 1	;@02990
	jmp	word ptr [bx+LEX_CHAR_HANDLERS]	;@02992

; LEX_END_OF_LINE: a carriage return or ";" ends the line's tokens.
LEX_END_OF_LINE:	dec	si	;@02996
	mov	word ptr ds:[LINE_SCAN_POS], si	;@02997
	mov	si, di	;@0299B
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0FFh	;@0299D
	and	al, al	;@029A2
	ret	;@029A4
	even	;@029A5

; LEX_PUNCTUATION: a punctuation character is a token by itself (stored at TOKEN_TABLE on).
LEX_PUNCTUATION:	mov	dx, ax	;@029A6
	mov	word ptr ds:[LINE_SCAN_POS], si	;@029A8
	mov	si, di	;@029AC
	mov	word ptr [si+TOKEN_TABLE], ax	;@029AE
	add	word ptr ds:[TOKENS_END], 2	;@029B2
	xor	bl, bl	;@029B7
	ret	;@029B9

; LEX_BACKSLASH: a "\" is a punctuation token (LEX_PUNCTUATION) when LEXER_FLAGS bit 3 (8) is set,
; which STORE_TEXT_MACRO does while it tokenizes a text macro's text (LEXER_FLAGS 0Ah at 01921h)
; and NEXT_TOKEN_RAW_8 does for one token (01FA1h; called by DIR_PCT, the macro body readers and
; FINISH_LINE in TASMX2); otherwise it continues the line (CONTINUE_LINE reads the next line onto
; this one) and lexing goes on at LEX_NEXT.
LEX_BACKSLASH:	test	byte ptr ds:[LEXER_FLAGS], 8	;@029BA
	jne	LEX_PUNCTUATION	;@029BF
	dec	si	;@029C1
	push	si	;@029C2
	push	di	;@029C3
	push	es	;@029C4
	push	bp	;@029C5
	call	CONTINUE_LINE	;@029C6
	pop	bp	;@029C9
	pop	es	;@029CA
	pop	di	;@029CB
	pop	si	;@029CC
	jmp	LEX_NEXT	;@029CD

; LEX_DOT: a ".". In Ideal mode (MODE_FLAGS 1000h), or when no name character or digit follows,
; the one-character name "." (looked up through LEX_NAME_END). Followed by a digit with reals
; allowed (LEXER_FLAGS 4), a real number 0.ddd (LEX_FRACTION). Otherwise ".name" is lexed as one
; name (LEX_NAME), kept when LEXER_FLAGS bit 0 is set (NEXT_TOKEN_RAW) or the name or its
; SYM_TOKEN symbol is defined (kind not 0) or the name is declared GLOBAL (UNDEF_FLAGS 40h); else
; its token is taken back and "." is lexed alone, the name after it coming as the next token.
LEX_DOT:	dec	si	;@029CF
	push	es	;@029D0
	push	bp	;@029D1
	mov	bx, CHAR_CLASSES	;@029D2
	test	word ptr ds:[MODE_FLAGS], 1000h	;@029D5
	jne	@@2	;@029DB
	mov	al, byte ptr [si+1]	;@029DD
	xlat	;@029E0
	test	al, 90h	;@029E1
	je	@@2	;@029E3
	test	al, 10h	;@029E5
	je	@@1	;@029E7
	test	byte ptr ds:[LEXER_FLAGS], 4	;@029E9
	je	@@1	;@029EE
	push	ss	;@029F0
	pop	es	;@029F1
	mov	di, NAME_BUFFER	;@029F2
	mov	cl, 5	;@029F5
	mov	ax, 30h	;@029F7
	stosb	;@029FA
	mov	bp, ax	;@029FB
	mov	al, 2Eh	;@029FD
	jmp	LEX_FRACTION	;@029FF
@@1:	push	si	;@02A02
	lodsb	;@02A03
	call	LEX_NAME	;@02A04
	pop	di	;@02A07
	test	byte ptr ds:[LEXER_FLAGS], 1	;@02A08
	jne	@@3	;@02A0D
	push	ax	;@02A0F
	mov	ax, dx	;@02A10
	call	far ptr HANDLE_ADDRESS	;@02A12
	pop	ax	;@02A17
	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@02A18
	jne	@@3	;@02A1D
	test	byte ptr es:[bp+UNDEF_FLAGS], 40h	;@02A1F
	jne	@@3	;@02A24
	call	far ptr HANDLE_ADDRESS	;@02A26
	test	byte ptr es:[bp+SYM_KIND], 3Fh	;@02A2B
	jne	@@3	;@02A30
	mov	si, di	;@02A32
	mov	word ptr ds:[LINE_SCAN_POS], si	;@02A34
	sub	word ptr ds:[TOKENS_END], 2	;@02A38
@@2:	inc	si	;@02A3D
	mov	di, NAME_BUFFER	;@02A3E
	push	ss	;@02A41
	pop	es	;@02A42
	mov	ax, 2Eh	;@02A43
	stosb	;@02A46
	mov	bp, ax	;@02A47
	jmp	LEX_NAME_END	;@02A49
@@3:	pop	bp	;@02A4C
	pop	es	;@02A4D
	xor	bl, bl	;@02A4E
	ret	;@02A50

; LEX_STRING: a quoted string, to NAME_BUFFER, hashed as it is copied.
LEX_STRING:	push	es	;@02A51
	push	bp	;@02A52
	push	ss	;@02A53
	pop	es	;@02A54
	mov	di, NAME_BUFFER	;@02A55
	xor	bp, bp	;@02A58
	stosb	;@02A5A
	mov	cl, 5	;@02A5B
	mov	ch, al	;@02A5D
@@4:	lodsb	;@02A5F
	cmp	al, 0Dh	;@02A60
	je	@@5	;@02A62
	stosb	;@02A64
	cbw	;@02A65
	rol	bp, cl	;@02A66
	xor	bp, ax	;@02A68
	cmp	al, ch	;@02A6A
	jne	@@4	;@02A6C
	lodsb	;@02A6E
	cmp	al, ch	;@02A6F
	jne	@@5	;@02A71
	stosb	;@02A73
	jmp	@@4	;@02A74
@@5:	dec	si	;@02A76
	jmp	short LEX_LOOKUP	;@02A77

; LEX_NUMBER: a number (with a fraction or exponent, a real), to NAME_BUFFER.
LEX_NUMBER:	push	es	;@02A79
	push	bp	;@02A7A
	push	ss	;@02A7B
	pop	es	;@02A7C
	mov	bx, CHAR_CLASSES	;@02A7D
	mov	di, NAME_BUFFER	;@02A80
	xor	bp, bp	;@02A83
	mov	cl, 5	;@02A85
	call	LEX_DIGITS	;@02A87
	cmp	al, 2Eh	;@02A8A
	je	LEX_FRACTION	;@02A8C
	test	byte ptr ds:[LEXER_FLAGS], 4	;@02A8E
	je	@@6	;@02A93
	cmp	al, 45h	;@02A95
	je	@@7	;@02A97
	cmp	al, 65h	;@02A99
	je	@@7	;@02A9B
@@6:	call	LEX_NAME_CHARS	;@02A9D
	jmp	short LEX_LOOKUP	;@02AA0
@@7:	mov	al, 2Eh	;@02AA2
	stosb	;@02AA4
	rol	bp, cl	;@02AA5
	add	bp, 2Eh	;@02AA7
	call	LEX_EXPONENT	;@02AAA
@@8:	lodsb	;@02AAD
	xlat	;@02AAE
	test	al, 2	;@02AAF
	jne	@@8	;@02AB1
	dec	si	;@02AB3
	test	al, 1	;@02AB4
	jne	LEX_LOOKUP	;@02AB6
	cmp	byte ptr [si], 2Ch	;@02AB8
	je	LEX_LOOKUP	;@02ABB
	and	byte ptr ds:[LEXER_FLAGS], 0FBh	;@02ABD
	mov	si, word ptr ds:[TOKENS_END]	;@02AC2
	pop	bp	;@02AC6
	pop	es	;@02AC7
	jmp	NEXT_TOKEN	;@02AC8

; LEX_FRACTION: the digits after a number's ".", then its exponent.
LEX_FRACTION:	inc	si	;@02ACB
	call	LEX_DIGITS	;@02ACC
	call	LEX_EXPONENT	;@02ACF

; LEX_LOOKUP: the number or quoted string at NAME_BUFFER (up to DI, cut at 255 bytes; its hash in
; BP) looked up in the symbol hash table; when it is not there, a new symbol of kind 0Bh is made for
; it (fatal error 0Bh when the table is full); on to HASH_TOKEN_DONE with DX the symbol.
LEX_LOOKUP:	mov	word ptr ds:[LINE_SCAN_POS], si	;@02AD2
	cmp	di, NAME_BUFFER+0FFh	;@02AD6
	jae	@@3	;@02ADA
@@1:	mov	si, NAME_BUFFER	;@02ADC
	shl	bp, 1	;@02ADF
@@2:	mov	es, word ptr ds:[HASH_TABLE_SEG]	;@02AE1
	and	bp, word ptr ds:[HASH_SLOT_MASK]	;@02AE5
	mov	cx, word ptr es:[bp+SYM_NAME]	;@02AE9
	jcxz	@@6	;@02AED
	push	cx	;@02AEF
	push	bp	;@02AF0
	push	bx	;@02AF1
	mov	bx, cx	;@02AF2
	rol	bx, 4	;@02AF4
	mov	bp, bx	;@02AF7
	and	bp, -10h	;@02AF9
	and	bx, 0Fh	;@02AFC
	shl	bx, 1	;@02AFF
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]	;@02B01
	pop	bx	;@02B06
	mov	cx, di	;@02B07
	sub	cx, si	;@02B09
	cmp	cl, byte ptr es:[bp+SYM_NAME_LENGTH]	;@02B0B
	jne	@@5	;@02B0F
	cmp	word ptr es:[bp+SYM_SCOPE], 0	;@02B11
	jne	@@5	;@02B16
	mov	ax, si	;@02B18
	mov	bx, di	;@02B1A
	les	di, dword ptr es:[bp+SYM_NAME]	;@02B1C
	push	cx	;@02B20
	shr	cx, 1	;@02B21
	repe cmpsw	;@02B23
	pop	cx	;@02B25
	jne	@@4	;@02B26
	and	cx, 1	;@02B28
	repe cmpsb	;@02B2B
	jne	@@4	;@02B2D
	pop	bp	;@02B2F
	pop	ax	;@02B30
	mov	dx, ax	;@02B31
	jmp	HASH_TOKEN_DONE	;@02B33
@@3:	mov	di, NAME_BUFFER+0FFh	;@02B36
	jmp	@@1	;@02B39
@@4:	mov	si, ax	;@02B3B
	mov	di, bx	;@02B3D
@@5:	pop	bp	;@02B3F
	pop	cx	;@02B40
	add	bp, 16h	;@02B41
	jmp	@@2	;@02B44
@@6:	cmp	word ptr ds:[SYMBOL_POOL_LEFT], 0	;@02B46
	jne	@@7	;@02B4B
	mov	ax, 2	;@02B4D
	mov	cx, 200h	;@02B50
	call	far ptr ALLOC_BLOCK	;@02B53
	mov	word ptr ds:[SYMBOL_POOL_LEFT], cx	;@02B58
	mov	word ptr ds:[SYMBOL_POOL_NEXT], ax	;@02B5C
@@7:	mov	ax, word ptr ds:[SYMBOL_POOL_NEXT]	;@02B5F
	add	word ptr ds:[SYMBOL_POOL_NEXT], 2	;@02B62
	sub	word ptr ds:[SYMBOL_POOL_LEFT], 2	;@02B67
	mov	word ptr es:[bp+SYM_NAME], ax	;@02B6C
	push	bx	;@02B70
	mov	bx, ax	;@02B71
	rol	bx, 4	;@02B73
	mov	bp, bx	;@02B76
	and	bp, -10h	;@02B78
	and	bx, 0Fh	;@02B7B
	shl	bx, 1	;@02B7E
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]	;@02B80
	pop	bx	;@02B85
	push	es	;@02B86
	push	bp	;@02B87
	xor	ax, ax	;@02B88
	mov	byte ptr es:[bp+SYM_KIND], 0Bh	;@02B8A
	mov	word ptr es:[bp+SYM_SCOPE], ax	;@02B8F
	mov	word ptr es:[bp+SYM_NUMBER], ax	;@02B93
	mov	cx, di	;@02B97
	sub	cx, si	;@02B99
	mov	ax, cx	;@02B9B
	mov	byte ptr es:[bp+SYM_NAME_LENGTH], al	;@02B9D
	call	far ptr ALLOC_HANDLE	;@02BA1
	mov	dx, di	;@02BA6
	inc	cx	;@02BA8
	shr	cx, 1	;@02BA9
	rep movsw	;@02BAB
	mov	cx, es	;@02BAD
	pop	bp	;@02BAF
	pop	es	;@02BB0
	mov	word ptr es:[bp+SYM_NAME_HANDLE], ax	;@02BB1
	mov	word ptr es:[bp+SYM_NAME], dx	;@02BB5
	mov	word ptr es:[bp+SYM_NAME_SEG], cx	;@02BB9
	dec	word ptr ds:[HASH_SLOTS_LEFT]	;@02BBD
	je	@@8	;@02BC1
	call	far ptr ADDRESS_HANDLE	;@02BC3
	mov	dx, ax	;@02BC8
	mov	word ptr es:[bp+SYM_TOKEN], ax	;@02BCA
	jmp	HASH_TOKEN_DONE	;@02BCE
@@8:	mov	byte ptr ds:[FATAL_ERROR_CODE], 0Bh	;@02BD1
	stc	;@02BD6
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@02BD7
	retf	;@02BDB

; LEX_NAME_CHARS: copy a name's characters (upper case, by the character classes at 740h),
; hashing them.
LEX_NAME_CHARS:	lodsb	;@02BDC
	mov	ah, al	;@02BDD
	xlat	;@02BDF
	test	al, 90h	;@02BE0
	je	@@1	;@02BE2
	and	al, 20h	;@02BE4
	xchg	al, ah	;@02BE6
	sub	al, ah	;@02BE8
	cbw	;@02BEA
	stosb	;@02BEB
	rol	bp, cl	;@02BEC
	xor	bp, ax	;@02BEE
	jmp	LEX_NAME_CHARS	;@02BF0
@@1:	dec	si	;@02BF2
	ret	;@02BF3

; LEX_EXPONENT: an exponent ("E", a sign, digits) after a real number.
LEX_EXPONENT:	lodsb	;@02BF4
	cmp	al, 45h	;@02BF5
	je	@@1	;@02BF7
	cmp	al, 65h	;@02BF9
	je	@@1	;@02BFB
	dec	si	;@02BFD
	ret	;@02BFE
@@1:	mov	al, 45h	;@02BFF
	stosb	;@02C01
	lodsb	;@02C02
	cmp	al, 2Dh	;@02C03
	je	LEX_DIGITS	;@02C05
	cmp	al, 2Bh	;@02C07
	je	LEX_DIGITS	;@02C09

; LEX_DIGITS_NEXT, LEX_DIGITS: copy and hash digits while they last.
LEX_DIGITS_NEXT:	mov	ah, al	;@02C0B
	xlat	;@02C0D
	test	al, 10h	;@02C0E
	xchg	al, ah	;@02C10
	je	LEX_BACK_ONE	;@02C12
LEX_DIGITS:	stosb	;@02C14
	cbw	;@02C15
	rol	bp, cl	;@02C16
	xor	bp, ax	;@02C18
	lodsb	;@02C1A
	jmp	LEX_DIGITS_NEXT	;@02C1B
; LEX_BACK_ONE: the end of a number: SI stepped back onto the character that ended it.
LEX_BACK_ONE:	dec	si	;@02C1D
	ret	;@02C1E

; LEX_LETTER_A, LEX_LETTER_C, LEX_LETTER_D, LEX_LETTER_E, LEX_LETTER_J, LEX_LETTER_M,
; LEX_LETTER_P, LEX_LETTER_S: fast paths for the names that begin with these letters most
; often: registers (AL, AX, CX, CS, DS, ...) and MOV, JMP, CMP, PUSH, POP; each goes to
; LEX_REGISTER with its symbol, or to LEX_NAME for any other name.
LEX_LETTER_A:	test	word ptr ds:[OPTION_FLAGS], 2	;@02C1F
	jne	@@6	;@02C25
LEX_UPPER_A	label	near
	mov	cx, si	;@02C27
	lodsb	;@02C29
	cmp	al, 58h	;@02C2A
	je	@@3	;@02C2C
	cmp	al, 4Ch	;@02C2E
	je	@@4	;@02C30
	cmp	al, 48h	;@02C32
	je	@@5	;@02C34
	cmp	al, 44h	;@02C36
	je	@@1	;@02C38
	test	word ptr ds:[OPTION_FLAGS], 2	;@02C3A
	jne	@@7	;@02C40
	cmp	al, 78h	;@02C42
	je	@@3	;@02C44
	cmp	al, 6Ch	;@02C46
	je	@@4	;@02C48
	cmp	al, 68h	;@02C4A
	je	@@5	;@02C4C
	cmp	al, 64h	;@02C4E
	jne	@@7	;@02C50
@@1:	lodsb	;@02C52
	cmp	al, 44h	;@02C53
	je	@@2	;@02C55
	test	word ptr ds:[OPTION_FLAGS], 2	;@02C57
	jne	@@7	;@02C5D
	cmp	al, 64h	;@02C5F
	jne	@@7	;@02C61
@@2:	mov	dx, word ptr ds:[SYMBOL_ADD]	;@02C63
	jmp	LEX_REGISTER	;@02C67
@@3:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+60]	;@02C6A
	jmp	LEX_REGISTER	;@02C6E
@@4:	mov	dx, word ptr ds:[REGISTER_SYMBOLS]	;@02C71
	jmp	LEX_REGISTER	;@02C75
@@5:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+8]	;@02C78
	jmp	LEX_REGISTER	;@02C7C
@@6:	jmp	LEX_NAME	;@02C7F
@@7:	jmp	LEX_NOT_FAST	;@02C82
LEX_LETTER_B	label	near
	test	word ptr ds:[OPTION_FLAGS], 2	;@02C85
	jne	@@6	;@02C8B
LEX_UPPER_B	label	near
	mov	cx, si	;@02C8D
	lodsb	;@02C8F
	cmp	al, 58h	;@02C90
	je	LEX_BX	;@02C92
	cmp	al, 50h	;@02C94
	je	LEX_BP	;@02C96
	cmp	al, 4Ch	;@02C98
	je	LEX_BL	;@02C9A
	cmp	al, 48h	;@02C9C
	je	LEX_BH	;@02C9E
	test	word ptr ds:[OPTION_FLAGS], 2	;@02CA0
	jne	@@7	;@02CA6
	cmp	al, 78h	;@02CA8
	je	LEX_BX	;@02CAA
	cmp	al, 70h	;@02CAC
	je	LEX_BP	;@02CAE
	cmp	al, 6Ch	;@02CB0
	je	LEX_BL	;@02CB2
	cmp	al, 68h	;@02CB4
	jne	@@7	;@02CB6
; LEX_BH: the lexer's fast path for BH: DX = its register symbol, on to LEX_REGISTER.
LEX_BH:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+14]	;@02CB8
	jmp	LEX_REGISTER	;@02CBC

; LEX_BL, LEX_BP, LEX_BX: the lexer's fast paths for BL, BP and BX.
LEX_BL:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+6]	;@02CBF
	jmp	LEX_REGISTER	;@02CC3
LEX_BP:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+70]	;@02CC6
	jmp	LEX_REGISTER	;@02CCA
LEX_BX:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+66]	;@02CCD
	jmp	LEX_REGISTER	;@02CD1
; LEX_CMP: the lexer's fast path for CMP after "CM": DX = its symbol when a P follows (lower case
; only when case does not matter), on to LEX_REGISTER; else LEX_NOT_FAST.
LEX_CMP:	lodsb	;@02CD4
	cmp	al, 50h	;@02CD5
	je	@@1	;@02CD7
	test	word ptr ds:[OPTION_FLAGS], 2	;@02CD9
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST	;@02CDF
	cmp	al, 70h	;@02CE1
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST	;@02CE3
@@1:	mov	dx, word ptr ds:[SYMBOL_CMP]	;@02CE5
	jmp	LEX_REGISTER	;@02CE9
LEX_LETTER_C:	test	word ptr ds:[OPTION_FLAGS], 2	;@02CEC
	jne	@@4	;@02CF2
LEX_UPPER_C	label	near
	mov	cx, si	;@02CF4
	lodsb	;@02CF6
	cmp	al, 58h	;@02CF7
	je	LEX_CX	;@02CF9
	cmp	al, 4Ch	;@02CFB
	je	LEX_CL	;@02CFD
	cmp	al, 48h	;@02CFF
	je	LEX_CH	;@02D01
	cmp	al, 4Dh	;@02D03
	je	LEX_CMP	;@02D05
	cmp	al, 53h	;@02D07
	je	LEX_CS	;@02D09
	cmp	al, 41h	;@02D0B
	je	@@1	;@02D0D
	test	word ptr ds:[OPTION_FLAGS], 2	;@02D0F
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST	;@02D15
	cmp	al, 78h	;@02D17
	je	LEX_CX	;@02D19
	cmp	al, 6Ch	;@02D1B
	je	LEX_CL	;@02D1D
	cmp	al, 68h	;@02D1F
	je	LEX_CH	;@02D21
	cmp	al, 6Dh	;@02D23
	je	LEX_CMP	;@02D25
	cmp	al, 73h	;@02D27
	je	LEX_CS	;@02D29
	cmp	al, 61h	;@02D2B
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST	;@02D2D
@@1:	lodsb	;@02D2F
	cmp	al, 4Ch	;@02D30
	je	@@2	;@02D32
	test	word ptr ds:[OPTION_FLAGS], 2	;@02D34
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST	;@02D3A
	cmp	al, 6Ch	;@02D3C
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST	;@02D3E
@@2:	lodsb	;@02D40
	cmp	al, 4Ch	;@02D41
	je	@@3	;@02D43
	test	word ptr ds:[OPTION_FLAGS], 2	;@02D45
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST	;@02D4B
	cmp	al, 6Ch	;@02D4D
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST	;@02D4F
@@3:	mov	dx, word ptr ds:[SYMBOL_CALL]	;@02D51
	jmp	LEX_REGISTER	;@02D55
@@4:	jmp	LEX_NAME	;@02D58

; LEX_LETTER_C_TO_LEX_NOT_FAST: go on at LEX_NOT_FAST: a jump island placed after LEX_LETTER_C.
LEX_LETTER_C_TO_LEX_NOT_FAST:	jmp	LEX_NOT_FAST	;@02D5B
; LEX_CS: the lexer's fast path for CS: DX = its register symbol, on to LEX_REGISTER.
LEX_CS:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+78]	;@02D5E
	jmp	LEX_REGISTER	;@02D62
; LEX_CX: the lexer's fast path for CX: DX = its register symbol, on to LEX_REGISTER.
LEX_CX:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+62]	;@02D65
	jmp	LEX_REGISTER	;@02D69
; LEX_CL: the lexer's fast path for CL: DX = its register symbol, on to LEX_REGISTER.
LEX_CL:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+2]	;@02D6C
	jmp	LEX_REGISTER	;@02D70
; LEX_CH: the lexer's fast path for CH: DX = its register symbol, on to LEX_REGISTER.
LEX_CH:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+10]	;@02D73
	jmp	LEX_REGISTER	;@02D77

; LEX_CH_TO_LEX_NAME: go on at LEX_NAME: a jump island placed after LEX_CH.
LEX_CH_TO_LEX_NAME:	jmp	LEX_NAME	;@02D7A

; LEX_LETTER_D: see the comment at LEX_LETTER_A, above.
LEX_LETTER_D:	test	word ptr ds:[OPTION_FLAGS], 2	;@02D7D
	jne	LEX_CH_TO_LEX_NAME	;@02D83
; LEX_UPPER_D: LEX_LETTER_D's entry for an upper case D, past the case-sensitivity test.
LEX_UPPER_D:	mov	cx, si	;@02D85
	lodsb	;@02D87
	cmp	al, 58h	;@02D88
	je	LEX_DX	;@02D8A
	cmp	al, 49h	;@02D8C
	je	LEX_DI	;@02D8E
	cmp	al, 4Ch	;@02D90
	je	LEX_DL	;@02D92
	cmp	al, 48h	;@02D94
	je	LEX_DH	;@02D96
	cmp	al, 53h	;@02D98
	je	LEX_DS	;@02D9A
	cmp	al, 57h	;@02D9C
	je	@@3	;@02D9E
	cmp	al, 42h	;@02DA0
	je	@@2	;@02DA2
	cmp	al, 44h	;@02DA4
	je	@@1	;@02DA6
	test	word ptr ds:[OPTION_FLAGS], 2	;@02DA8
	jne	LEX_D_NOT_FAST	;@02DAE
	cmp	al, 78h	;@02DB0
	je	LEX_DX	;@02DB2
	cmp	al, 69h	;@02DB4
	je	LEX_DI	;@02DB6
	cmp	al, 6Ch	;@02DB8
	je	LEX_DL	;@02DBA
	cmp	al, 68h	;@02DBC
	je	LEX_DH	;@02DBE
	cmp	al, 73h	;@02DC0
	je	LEX_DS	;@02DC2
	cmp	al, 77h	;@02DC4
	je	@@3	;@02DC6
	cmp	al, 62h	;@02DC8
	je	@@2	;@02DCA
	cmp	al, 64h	;@02DCC
	jne	LEX_D_NOT_FAST	;@02DCE
@@1:	mov	dx, word ptr ds:[KW_DD]	;@02DD0
	jmp	LEX_REGISTER	;@02DD4
@@2:	mov	dx, word ptr ds:[KW_DB]	;@02DD7
	jmp	LEX_REGISTER	;@02DDB
@@3:	mov	dx, word ptr ds:[KW_DW]	;@02DDE
	jmp	LEX_REGISTER	;@02DE2
; LEX_DS: the lexer's fast path for DS: DX = its register symbol, on to LEX_REGISTER.
LEX_DS:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+82]	;@02DE5
	jmp	LEX_REGISTER	;@02DE9
; LEX_DX: the lexer's fast path for DX: DX = its register symbol, on to LEX_REGISTER.
LEX_DX:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+64]	;@02DEC
	jmp	LEX_REGISTER	;@02DF0
; LEX_DL: the lexer's fast path for DL: DX = its register symbol, on to LEX_REGISTER.
LEX_DL:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+4]	;@02DF3
	jmp	LEX_REGISTER	;@02DF7
; LEX_DH: the lexer's fast path for DH: DX = its register symbol, on to LEX_REGISTER.
LEX_DH:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+12]	;@02DFA
	jmp	LEX_REGISTER	;@02DFE
; LEX_DI: the lexer's fast path for DI: DX = its register symbol, on to LEX_REGISTER.
LEX_DI:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+74]	;@02E01
	jmp	LEX_REGISTER	;@02E05

; LEX_D_NOT_FAST: a jump island on to LEX_NOT_FAST for the D names' fast path.
LEX_D_NOT_FAST:	jmp	LEX_NOT_FAST	;@02E08
	lodsb	;@02E0B
	cmp	al, 58h	;@02E0C
	je	@@2	;@02E0E
	cmp	al, 50h	;@02E10
	je	@@1	;@02E12
	test	word ptr ds:[OPTION_FLAGS], 2	;@02E14
	jne	LEX_DI_TO_LEX_NOT_FAST	;@02E1A
	cmp	al, 78h	;@02E1C
	je	@@2	;@02E1E
	cmp	al, 70h	;@02E20
	jne	LEX_DI_TO_LEX_NOT_FAST	;@02E22
@@1:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+26]	;@02E24
	jmp	LEX_REGISTER	;@02E28
@@2:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+22]	;@02E2B
	jmp	LEX_REGISTER	;@02E2F
	lodsb	;@02E32
	cmp	al, 58h	;@02E33
	je	@@3	;@02E35
	test	word ptr ds:[OPTION_FLAGS], 2	;@02E37
	jne	LEX_DI_TO_LEX_NOT_FAST	;@02E3D
	cmp	al, 78h	;@02E3F
	jne	LEX_DI_TO_LEX_NOT_FAST	;@02E41
@@3:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+18]	;@02E43
	jmp	LEX_REGISTER	;@02E47

; LEX_DI_TO_LEX_NAME: go on at LEX_NAME: a jump island placed after LEX_DI.
LEX_DI_TO_LEX_NAME:	jmp	LEX_NAME	;@02E4A

; LEX_DI_TO_LEX_NOT_FAST: go on at LEX_NOT_FAST: a jump island placed after LEX_DI.
LEX_DI_TO_LEX_NOT_FAST:	jmp	LEX_NOT_FAST	;@02E4D

; LEX_LETTER_E: see the comment at LEX_LETTER_A, above.
LEX_LETTER_E:	test	word ptr ds:[OPTION_FLAGS], 2	;@02E50
	jne	LEX_DI_TO_LEX_NAME	;@02E56
; LEX_UPPER_E: LEX_LETTER_E's entry for an upper case E, past the case-sensitivity test.
LEX_UPPER_E:	mov	cx, si	;@02E58
	lodsb	;@02E5A
	cmp	al, 53h	;@02E5B
	je	@@1	;@02E5D
	test	word ptr ds:[OPTION_FLAGS], 2	;@02E5F
	jne	LEX_DI_TO_LEX_NOT_FAST	;@02E65
	cmp	al, 73h	;@02E67
	jne	LEX_DI_TO_LEX_NOT_FAST	;@02E69
@@1:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+76]	;@02E6B
	jmp	LEX_REGISTER	;@02E6F

; LEX_LETTER_E_TO_LEX_NOT_FAST: go on at LEX_NOT_FAST: a jump island placed after LEX_LETTER_E.
LEX_LETTER_E_TO_LEX_NOT_FAST:	jmp	LEX_NOT_FAST	;@02E72

; LEX_LETTER_E_TO_LEX_NAME: go on at LEX_NAME: a jump island placed after LEX_LETTER_E.
LEX_LETTER_E_TO_LEX_NAME:	jmp	LEX_NAME	;@02E75

; LEX_LETTER_J: see the comment at LEX_LETTER_A, above.
LEX_LETTER_J:	test	word ptr ds:[OPTION_FLAGS], 2	;@02E78
	jne	LEX_LETTER_E_TO_LEX_NAME	;@02E7E
; LEX_UPPER_J: LEX_LETTER_J's entry for an upper case J, past the case-sensitivity test.
LEX_UPPER_J:	mov	cx, si	;@02E80
	lodsb	;@02E82
	cmp	al, 4Dh	;@02E83
	je	@@1	;@02E85
	test	word ptr ds:[OPTION_FLAGS], 2	;@02E87
	jne	LEX_LETTER_E_TO_LEX_NOT_FAST	;@02E8D
	cmp	al, 6Dh	;@02E8F
	jne	LEX_LETTER_E_TO_LEX_NOT_FAST	;@02E91
@@1:	lodsb	;@02E93
	cmp	al, 50h	;@02E94
	je	@@2	;@02E96
	test	word ptr ds:[OPTION_FLAGS], 2	;@02E98
	jne	LEX_LETTER_E_TO_LEX_NOT_FAST	;@02E9E
	cmp	al, 70h	;@02EA0
	jne	LEX_LETTER_E_TO_LEX_NOT_FAST	;@02EA2
@@2:	mov	dx, word ptr ds:[SYMBOL_JMP]	;@02EA4
	jmp	LEX_REGISTER	;@02EA8

; LEX_LETTER_M: see the comment at LEX_LETTER_A, above.
LEX_LETTER_M:	test	word ptr ds:[OPTION_FLAGS], 2	;@02EAB
	jne	LEX_LETTER_M_TO_LEX_NAME	;@02EB1
; LEX_UPPER_M: LEX_LETTER_M's entry for an upper case M, past the case-sensitivity test.
LEX_UPPER_M:	mov	cx, si	;@02EB3
	lodsb	;@02EB5
	cmp	al, 4Fh	;@02EB6
	je	@@1	;@02EB8
	test	word ptr ds:[OPTION_FLAGS], 2	;@02EBA
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST	;@02EC0
	cmp	al, 6Fh	;@02EC2
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST	;@02EC4
@@1:	lodsb	;@02EC6
	cmp	al, 56h	;@02EC7
	je	@@2	;@02EC9
	test	word ptr ds:[OPTION_FLAGS], 2	;@02ECB
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST	;@02ED1
	cmp	al, 76h	;@02ED3
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST	;@02ED5
@@2:	mov	dx, word ptr ds:[SYMBOL_MOV]	;@02ED7
	jmp	LEX_REGISTER	;@02EDB

; LEX_LETTER_M_TO_LEX_NOT_FAST: go on at LEX_NOT_FAST: a jump island placed after LEX_LETTER_M.
LEX_LETTER_M_TO_LEX_NOT_FAST:	jmp	LEX_NOT_FAST	;@02EDE

; LEX_LETTER_M_TO_LEX_NAME: go on at LEX_NAME: a jump island placed after LEX_LETTER_M.
LEX_LETTER_M_TO_LEX_NAME:	jmp	LEX_NAME	;@02EE1

; LEX_LETTER_P: see the comment at LEX_LETTER_A, above.
LEX_LETTER_P:	test	word ptr ds:[OPTION_FLAGS], 2	;@02EE4
	jne	@@4	;@02EEA
LEX_UPPER_P	label	near
	mov	cx, si	;@02EEC
	lodsb	;@02EEE
	cmp	al, 55h	;@02EEF
	je	@@5	;@02EF1
	cmp	al, 4Fh	;@02EF3
	je	@@1	;@02EF5
	test	word ptr ds:[OPTION_FLAGS], 2	;@02EF7
	jne	@@3	;@02EFD
	cmp	al, 75h	;@02EFF
	je	@@5	;@02F01
	cmp	al, 6Fh	;@02F03
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST	;@02F05
@@1:	lodsb	;@02F07
	cmp	al, 50h	;@02F08
	je	@@2	;@02F0A
	test	word ptr ds:[OPTION_FLAGS], 2	;@02F0C
	jne	@@3	;@02F12
	cmp	al, 70h	;@02F14
	jne	@@3	;@02F16
@@2:	mov	dx, word ptr ds:[SYMBOL_POP]	;@02F18
	jmp	LEX_REGISTER	;@02F1C
@@3:	jmp	LEX_NOT_FAST	;@02F1F
@@4:	jmp	LEX_NAME	;@02F22
@@5:	lodsb	;@02F25
	cmp	al, 53h	;@02F26
	je	@@6	;@02F28
	test	word ptr ds:[OPTION_FLAGS], 2	;@02F2A
	jne	@@3	;@02F30
	cmp	al, 73h	;@02F32
	jne	@@3	;@02F34
@@6:	lodsb	;@02F36
	cmp	al, 48h	;@02F37
	je	@@7	;@02F39
	test	word ptr ds:[OPTION_FLAGS], 2	;@02F3B
	jne	@@3	;@02F41
	cmp	al, 68h	;@02F43
	jne	@@3	;@02F45
@@7:	mov	dx, word ptr ds:[SYMBOL_PUSH]	;@02F47
	jmp	short LEX_REGISTER	;@02F4B

; LEX_LETTER_S: see the comment at LEX_LETTER_A, above.
LEX_LETTER_S:	test	word ptr ds:[OPTION_FLAGS], 2	;@02F4D
	jne	@@5	;@02F53
LEX_UPPER_S	label	near
	mov	cx, si	;@02F55
	lodsb	;@02F57
	cmp	al, 49h	;@02F58
	je	@@3	;@02F5A
	cmp	al, 50h	;@02F5C
	je	@@4	;@02F5E
	cmp	al, 53h	;@02F60
	je	@@7	;@02F62
	cmp	al, 55h	;@02F64
	je	@@1	;@02F66
	test	word ptr ds:[OPTION_FLAGS], 2	;@02F68
	jne	@@6	;@02F6E
	cmp	al, 69h	;@02F70
	je	@@3	;@02F72
	cmp	al, 70h	;@02F74
	je	@@4	;@02F76
	cmp	al, 73h	;@02F78
	je	@@7	;@02F7A
	cmp	al, 75h	;@02F7C
	jne	@@6	;@02F7E
@@1:	lodsb	;@02F80
	cmp	al, 42h	;@02F81
	je	@@2	;@02F83
	test	word ptr ds:[OPTION_FLAGS], 2	;@02F85
	jne	@@6	;@02F8B
	cmp	al, 62h	;@02F8D
	jne	@@6	;@02F8F
@@2:	mov	dx, word ptr ds:[SYMBOL_SUB]	;@02F91
	jmp	short LEX_REGISTER	;@02F95
@@3:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+72]	;@02F97
	jmp	short LEX_REGISTER	;@02F9B
@@4:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+68]	;@02F9D
	jmp	short LEX_REGISTER	;@02FA1
@@5:	jmp	short LEX_NAME	;@02FA3
@@6:	jmp	short LEX_NOT_FAST	;@02FA5
@@7:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+80]	;@02FA7
; LEX_REGISTER: a fast-path name (its symbol in DX) is taken (on to
; TOKEN_SYMBOL) when no name character follows; else LEX_NOT_FAST.
LEX_REGISTER:	mov	bx, CHAR_CLASSES	;@02FAB
	mov	al, byte ptr [si]	;@02FAE
	xlat	;@02FB0
	test	al, 90h	;@02FB1
	jne	LEX_NOT_FAST	;@02FB3
	push	es	;@02FB5
	push	bp	;@02FB6
	mov	word ptr ds:[LINE_SCAN_POS], si	;@02FB7
	jmp	TOKEN_SYMBOL	;@02FBB
; LEX_NOT_FAST: back to the name's start (CX) to lex it as a plain name (LEX_NAME).
LEX_NOT_FAST:	mov	si, cx	;@02FBE
	mov	al, byte ptr [si-1]	;@02FC0

; LEX_NAME: a name: copied to NAME_BUFFER in upper case (unless case matters), hashed, and looked up.
LEX_NAME:	push	es	;@02FC3
	push	bp	;@02FC4
	xor	ah, ah	;@02FC5
	dec	si	;@02FC7
	mov	bx, CHAR_CLASSES	;@02FC8
	xlat	;@02FCB
	push	ss	;@02FCC
	pop	es	;@02FCD
	mov	di, NAME_BUFFER	;@02FCE
	xor	bp, bp	;@02FD1
	mov	cl, 5	;@02FD3
	mov	dh, 90h	;@02FD5
	test	word ptr ds:[OPTION_FLAGS], 2	;@02FD7
	je	LEX_NAME_MORE	;@02FDD
@@1:	lodsb	;@02FDF
	stosb	;@02FE0
	rol	bp, cl	;@02FE1
	xor	bp, ax	;@02FE3
	mov	al, byte ptr [si]	;@02FE5
	xlat	;@02FE7
	test	al, dh	;@02FE8
	je	LEX_NAME_END	;@02FEA
	lodsb	;@02FEC
	stosb	;@02FED
	rol	bp, cl	;@02FEE
	xor	bp, ax	;@02FF0
	mov	al, byte ptr [si]	;@02FF2
	xlat	;@02FF4
	test	al, dh	;@02FF5
	jne	@@1	;@02FF7
	jmp	short LEX_NAME_END	;@02FF9

; LEX_NAME_TO_REHASH_NAME: go on at REHASH_NAME: a jump island placed after LEX_NAME.
LEX_NAME_TO_REHASH_NAME:	jmp	REHASH_NAME	;@02FFB

; LEX_NAME_MORE, LEX_NAME_END: LEX_NAME_MORE copies and hashes a name's characters upper-cased
; (the path when case does not matter; LEX_NAME copies them as they are otherwise). LEX_NAME_END
; notes the name's end in LINE_SCAN_POS; a name reaching SIGNIFICANT_NAME_END (the /mv length)
; goes to REHASH_NAME to be cut and hashed again, others fall through to the scope and hash lookup
; below.
LEX_NAME_MORE:	mov	dl, al	;@02FFE
	lodsb	;@03000
	and	dl, 20h	;@03001
	sub	al, dl	;@03004
	stosb	;@03006
	rol	bp, cl	;@03007
	xor	bp, ax	;@03009
	mov	al, byte ptr [si]	;@0300B
	xlat	;@0300D
	test	al, dh	;@0300E
	je	LEX_NAME_END	;@03010
	mov	dl, al	;@03012
	lodsb	;@03014
	and	dl, 20h	;@03015
	sub	al, dl	;@03018
	stosb	;@0301A
	rol	bp, cl	;@0301B
	xor	bp, ax	;@0301D
	mov	al, byte ptr [si]	;@0301F
	xlat	;@03021
	test	al, dh	;@03022
	jne	LEX_NAME_MORE	;@03024
LEX_NAME_END:	mov	word ptr ds:[LINE_SCAN_POS], si	;@03026
	cmp	di, word ptr ds:[SIGNIFICANT_NAME_END]	;@0302A
	jae	LEX_NAME_TO_REHASH_NAME	;@0302E

; LEX_NAME_SCOPE: the common tail for every name the lexer copied to 3E0Ch (from LEX_NAME_END, or
; from REHASH_NAME after cutting it): a 0Dh put at its end (DI), and DX its scope:
; LOCAL_SCOPE_PROC when LOCALS is on (MODE_FLAGS 8000h) and the name starts with LOCAL_PREFIX
; (@@), else 0; the scope is added to the hash BP, which is doubled into a slot offset; AX =
; 3E0Ch, BX = the length; on to LEX_HASH_LOOKUP. (formerly REHASH_FOR_LOCAL).
LEX_NAME_SCOPE:	mov	byte ptr [di], 0Dh	;@03030
	mov	si, NAME_BUFFER	;@03033
	mov	dx, word ptr ds:[MODE_FLAGS]	;@03036
	and	dx, 8000h	;@0303A
	je	@@1	;@0303E
	xor	dx, dx	;@03040
	mov	ax, word ptr [si]	;@03042
	cmp	ax, word ptr ds:[LOCAL_PREFIX]	;@03044
	jne	@@1	;@03048
	mov	dx, word ptr ds:[LOCAL_SCOPE_PROC]	;@0304A
	add	bp, dx	;@0304E
@@1:	shl	bp, 1	;@03050
	mov	ax, si	;@03052
	mov	bx, di	;@03054
	sub	bx, ax	;@03056
; LEX_HASH_LOOKUP: the name at SI (BX bytes, scope DX, hash BP) looked up in the
; hash table; a match goes on as its token, an empty slot to HASH_NEW_ENTRY.
LEX_HASH_LOOKUP:	mov	es, word ptr ds:[HASH_TABLE_SEG]	;@03058
	and	bp, word ptr ds:[HASH_SLOT_MASK]	;@0305C
	mov	cx, word ptr es:[bp+SYM_NAME]	;@03060
	jcxz	@@1	;@03064
	jmp	short @@2	;@03066
@@1:	jmp	HASH_NEW_ENTRY	;@03068
@@2:	push	cx	;@0306B
	push	bp	;@0306C
	push	bx	;@0306D
	mov	bx, cx	;@0306E
	rol	bx, 4	;@03070
	mov	bp, bx	;@03073
	and	bp, -10h	;@03075
	and	bx, 0Fh	;@03078
	shl	bx, 1	;@0307B
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]	;@0307D
	pop	bx	;@03082
	mov	cx, bx	;@03083
	cmp	cl, byte ptr es:[bp+SYM_NAME_LENGTH]	;@03085
	jne	HASH_SKIP_SLOT	;@03089
	cmp	dx, word ptr es:[bp+SYM_SCOPE]	;@0308B
	jne	HASH_SKIP_SLOT	;@0308F
	les	di, dword ptr es:[bp+SYM_NAME]	;@03091
	shr	cx, 1	;@03095
	repe cmpsw	;@03097
	jne	HASH_NEXT_ENTRY	;@03099
	mov	cx, bx	;@0309B
	and	cx, 1	;@0309D
	repe cmpsb	;@030A0
	jne	HASH_NEXT_ENTRY	;@030A2
	pop	bp	;@030A4
	pop	dx	;@030A5
; TOKEN_SYMBOL: store the symbol DX (a handle, made ES:BP inline as HANDLE_ADDRESS does) as the
; next token (TOKEN_TABLE at TOKENS_END, SI its index) and return AX = its SYM_TOKEN and BL 0,
; popping the ES and BP the caller pushed (TOKEN_SYMBOL_DONE); a text macro (kind 1) or an alias
; (kind 0Eh) goes to TOKEN_TEXT_MACRO_IF or TOKEN_ALIAS_IF instead. Entered from LEX_REGISTER and
; from LEX_HASH_LOOKUP when the name is found.
TOKEN_SYMBOL:	push	bx	;@030A6
	mov	bx, dx	;@030A7
	rol	bx, 4	;@030A9
	mov	bp, bx	;@030AC
	and	bp, -10h	;@030AE
	and	bx, 0Fh	;@030B1
	shl	bx, 1	;@030B4
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]	;@030B6
	pop	bx	;@030BB
	mov	si, word ptr ds:[TOKENS_END]	;@030BC
	mov	word ptr [si+TOKEN_TABLE], dx	;@030C0
	add	word ptr ds:[TOKENS_END], 2	;@030C4
	mov	al, byte ptr es:[bp+SYM_KIND]	;@030C9
	and	al, 3Fh	;@030CD
	cmp	al, 1	;@030CF
	je	TOKEN_TEXT_MACRO_IF	;@030D1
	cmp	al, 0Eh	;@030D3
	je	TOKEN_ALIAS_IF	;@030D5
; TOKEN_SYMBOL_DONE: AX = the token's symbol value (+0Ch), BL = 0, ES:BP back.
TOKEN_SYMBOL_DONE:	mov	ax, word ptr es:[bp+SYM_TOKEN]	;@030D7
	pop	bp	;@030DB
	pop	es	;@030DC
	xor	bl, bl	;@030DD
	ret	;@030DF
; HASH_NEXT_ENTRY: the name compare failed: SI back to the name; next slot.
HASH_NEXT_ENTRY:	mov	si, ax	;@030E0
; HASH_SKIP_SLOT: the lookup's step past a slot that does not match, on to HASH_NEXT_BUCKET.
HASH_SKIP_SLOT:	pop	bp	;@030E2

; HASH_NEXT_ENTRY, HASH_NEXT_BUCKET, HASH_NEW_ENTRY, HASH_TOKEN_DONE: the hash lookup's next
; entry, a later bucket, a new symbol made (the name's block allocated), the token stored.
HASH_NEXT_BUCKET:	pop	cx	;@030E3
	add	bp, 16h	;@030E4
	jmp	LEX_HASH_LOOKUP	;@030E7
HASH_NEW_ENTRY:	mov	di, bx	;@030EA
	add	di, ax	;@030EC
	cmp	word ptr ds:[SYMBOL_POOL_LEFT], 0	;@030EE
	jne	@@1	;@030F3
	mov	ax, 2	;@030F5
	mov	cx, 200h	;@030F8
	call	far ptr ALLOC_BLOCK	;@030FB
	mov	word ptr ds:[SYMBOL_POOL_LEFT], cx	;@03100
	mov	word ptr ds:[SYMBOL_POOL_NEXT], ax	;@03104
@@1:	mov	ax, word ptr ds:[SYMBOL_POOL_NEXT]	;@03107
	add	word ptr ds:[SYMBOL_POOL_NEXT], 2	;@0310A
	sub	word ptr ds:[SYMBOL_POOL_LEFT], 2	;@0310F
	call	NEW_SYMBOL	;@03114
; HASH_TOKEN_DONE: the symbol DX stored as the next token; BL = 0, ES:BP restored.
HASH_TOKEN_DONE:	mov	si, word ptr ds:[TOKENS_END]	;@03117
	mov	word ptr [si+TOKEN_TABLE], dx	;@0311B
	add	word ptr ds:[TOKENS_END], 2	;@0311F
	xor	bl, bl	;@03124
	pop	bp	;@03126
	pop	es	;@03127
	ret	;@03128

; REHASH_NAME: hash the name at NAME_BUFFER again, to the significant length (/mv, [SIGNIFICANT_LENGTH]).
REHASH_NAME:	mov	si, NAME_BUFFER	;@03129
	mov	cx, word ptr ds:[SIGNIFICANT_LENGTH]	;@0312C
	xor	bp, bp	;@03130
@@1:	push	cx	;@03132
	mov	cl, 5	;@03133
	rol	bp, cl	;@03135
	pop	cx	;@03137
	lodsb	;@03138
	cbw	;@03139
	xor	bp, ax	;@0313A
	loop	@@1	;@0313C
	mov	di, si	;@0313E
	jmp	LEX_NAME_SCOPE	;@03140
; TOKEN_TEXT_MACRO_IF: a text macro, taken as itself when LEXER_FLAGS bit 1 is set.
TOKEN_TEXT_MACRO_IF:	test	byte ptr ds:[LEXER_FLAGS], 2	;@03143
	jne	TOKEN_SYMBOL_DONE	;@03148
	jmp	short TOKEN_TEXT_MACRO	;@0314A
; TOKEN_ALIAS_IF: an alias, taken as itself when LEXER_FLAGS bit 1 is set.
TOKEN_ALIAS_IF:	test	byte ptr ds:[LEXER_FLAGS], 2	;@0314C
	jne	TOKEN_SYMBOL_DONE	;@03151
	jmp	short TOKEN_ALIAS	;@03153
; TOKEN_TEXT_MACRO: the text macro at ES:BP noted in the cross-reference, expanded in
; the line, and the next token read again.
TOKEN_TEXT_MACRO:	call	far ptr ADDRESS_HANDLE	;@03155
	mov	bx, ax	;@0315A
	call	XREF_NOTE_USE	;@0315C
	push	si	;@0315F
	call	EXPAND_TEXT_MACRO	;@03160
	pop	si	;@03163
	pop	bp	;@03164
	pop	es	;@03165
	jmp	NEXT_TOKEN	;@03166
; TOKEN_ALIAS: the alias at ES:BP noted in the cross-reference; DX = its target
; symbol, AX the target's value (+0Ch), BL = 0.
TOKEN_ALIAS:	call	far ptr ADDRESS_HANDLE	;@03169
	mov	bx, ax	;@0316E
	call	XREF_NOTE_USE	;@03170
	call	SYMBOL_DATA	;@03173
	call	far ptr HANDLE_ADDRESS	;@03176
	mov	dx, word ptr es:[bp+ALIAS_SYMBOL]	;@0317B
	mov	ax, dx	;@0317F
	call	far ptr HANDLE_ADDRESS	;@03181
	mov	ax, word ptr es:[bp+SYM_TOKEN]	;@03186
	pop	bp	;@0318A
	pop	es	;@0318B
	xor	bl, bl	;@0318C
	ret	;@0318E

; EXPAND_TEXT_MACRO: the text macro ES:BP, whose token is at index SI, replaced. In the end-of-pass
; replay (PASS_FLAGS bit 1), or when tokens follow it already, its token is replaced in
; TOKEN_TABLE by the macro's stored tokens (TEXT_TOKENS handle, TEXT_TOKENS_SIZE bytes) and
; TOKENS_END moved. Otherwise, its token being the last, the token is dropped, the macro's text
; (TEXT_HANDLE, TEXT_LENGTH bytes) is put in the line text in place of its name (LINE_SCAN_POS
; moved back to it), and LINE_FULLY_TOKENIZED is cleared so the lexer reads that text next. Error
; 89h "Text macro expansion exceeds maximum line length" when the result does not fit (the token
; table's end at 4E28h, the line buffer's end at 3E24h). Called by TOKEN_TEXT_MACRO.
EXPAND_TEXT_MACRO:	test	byte ptr ds:[PASS_FLAGS], 2	;@0318F
	je	@@4	;@03194
@@1:	call	SYMBOL_DATA	;@03196
	call	far ptr HANDLE_ADDRESS	;@03199
	mov	ax, word ptr es:[bp+TEXT_TOKENS]	;@0319E
	mov	cx, word ptr es:[bp+TEXT_TOKENS_SIZE]	;@031A2
	call	far ptr SMALL_HANDLE_ADDRESS	;@031A6
	add	si, TOKEN_TABLE	;@031AB
	push	es	;@031AF
	push	di	;@031B0
	push	ss	;@031B1
	pop	es	;@031B2
	mov	ax, cx	;@031B3
	mov	cx, word ptr ds:[TOKENS_END]	;@031B5
	add	cx, TOKEN_TABLE	;@031B9
	sub	cx, si	;@031BD
	shr	cx, 1	;@031BF
	dec	cx	;@031C1
	sub	word ptr ds:[TOKENS_END], 2	;@031C2
	jcxz	@@2	;@031C7
	mov	dx, cx	;@031C9
	mov	di, si	;@031CB
	add	si, 2	;@031CD
	rep movsw	;@031D0
	sub	di, 2	;@031D2
	mov	si, di	;@031D5
	add	di, ax	;@031D7
	cmp	di, TOKENS_END	;@031D9
	ja	@@3	;@031DD
	mov	cx, dx	;@031DF
	std	;@031E1
	jcxz	@@2	;@031E2
	rep movsw	;@031E4
	add	si, 2	;@031E6
@@2:	cld	;@031E9
	add	word ptr ds:[TOKENS_END], ax	;@031EA
	mov	di, si	;@031EE
	pop	si	;@031F0
	pop	ds	;@031F1
	shr	ax, 1	;@031F2
	mov	cx, ax	;@031F4
	rep movsw	;@031F6
	push	ss	;@031F8
	pop	ds	;@031F9
	ret	;@031FA
@@3:	pop	si	;@031FB
	pop	ds	;@031FC
	push	ss	;@031FD
	pop	ds	;@031FE
	mov	cx, 89h	;@031FF
	jmp	ERROR_REPORT	;@03202
@@4:	mov	ax, si	;@03205
	add	ax, 2	;@03207
	cmp	ax, word ptr ds:[TOKENS_END]	;@0320A
	jne	@@1	;@0320E
	mov	word ptr ds:[TOKENS_END], si	;@03210
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0	;@03214
	push	es	;@03219
	push	bp	;@0321A
	call	SYMBOL_DATA	;@0321B
	pop	bp	;@0321E
	pop	es	;@0321F
	mov	cl, byte ptr es:[bp+SYM_NAME_LENGTH]	;@03220
	xor	ch, ch	;@03224
	call	far ptr HANDLE_ADDRESS	;@03226
	mov	ax, word ptr es:[bp+TEXT_HANDLE]	;@0322B
	mov	dx, word ptr es:[bp+TEXT_LENGTH]	;@0322F
	call	far ptr SMALL_HANDLE_ADDRESS	;@03233
	push	es	;@03238
	push	di	;@03239
	mov	di, word ptr ds:[LINE_SCAN_POS]	;@0323A
	mov	si, di	;@0323E
	sub	di, cx	;@03240
	mov	word ptr ds:[LINE_SCAN_POS], di	;@03242
	push	ds	;@03246
	pop	es	;@03247
@@5:	lodsb	;@03248
	stosb	;@03249
	cmp	al, 0Dh	;@0324A
	jne	@@5	;@0324C
	mov	ax, dx	;@0324E
	mov	dx, di	;@03250
	sub	dx, word ptr ds:[LINE_SCAN_POS]	;@03252
	dec	di	;@03256
	mov	si, di	;@03257
	add	di, ax	;@03259
	cmp	di, LINE_SCAN_POS	;@0325B
	ja	@@3	;@0325F
	mov	cx, dx	;@03261
	std	;@03263
	rep movsb	;@03264
	inc	si	;@03266
	cld	;@03267
	mov	di, si	;@03268
	pop	si	;@0326A
	pop	ds	;@0326B
	mov	cx, ax	;@0326C
	rep movsb	;@0326E
	push	ss	;@03270
	pop	ds	;@03271
	ret	;@03272

; SAVE_LINE_TEXT, RESTORE_LINE_TEXT: SAVE_LINE_TEXT keeps the current line in a new handle: with
; AX 0 its tokens (TOKEN_TABLE up to TOKENS_END), else its text (LINE_BUFFER up to the first
; end-of-line character, class 1, at or after LINE_SCAN_POS); returns AX the handle and CX the
; length in bytes. RESTORE_LINE_TEXT puts one back from handle AX, CX bytes: with DL 0 as the
; line's tokens (TOKENS_END = CX, LINE_FULLY_TOKENIZED FFh); else as the line's text in
; LINE_BUFFER with a 0Dh added, LINE_SCAN_POS at its start and no tokens yet, but nothing at all
; when PASS_FLAGS bit 0 is set. Used by the pass list: PASS_ENTRY_ALLOC saves (AX 4000h for text),
; PASS_REPLAY_LIST restores.
SAVE_LINE_TEXT:	and	ax, ax	;@03273
	jne	@@1	;@03275
	mov	si, TOKEN_TABLE	;@03277
	mov	ax, word ptr ds:[TOKENS_END]	;@0327A
	jmp	short @@3	;@0327D
@@1:	mov	si, word ptr ds:[LINE_SCAN_POS]	;@0327F
	mov	bx, CHAR_CLASSES	;@03283
@@2:	lodsb	;@03286
	xlat	;@03287
	test	al, 1	;@03288
	je	@@2	;@0328A
	mov	ax, si	;@0328C
	dec	ax	;@0328E
	mov	si, LINE_BUFFER	;@0328F
	sub	ax, si	;@03292
@@3:	mov	cx, ax	;@03294
	call	far ptr ALLOC_HANDLE	;@03296
	push	cx	;@0329B
	inc	cx	;@0329C
	shr	cx, 1	;@0329D
	rep movsw	;@0329F
	pop	cx	;@032A1
	ret	;@032A2
RESTORE_LINE_TEXT:	push	dx	;@032A3
	call	far ptr SMALL_HANDLE_ADDRESS	;@032A4
	pop	dx	;@032A9
	push	es	;@032AA
	pop	ds	;@032AB
	push	ss	;@032AC
	pop	es	;@032AD
	mov	si, di	;@032AE
	and	dl, dl	;@032B0
	jne	@@1	;@032B2
	mov	word ptr ss:[TOKENS_END], cx	;@032B4
	shr	cx, 1	;@032B9
	mov	di, TOKEN_TABLE	;@032BB
	rep movsw	;@032BE
	push	ss	;@032C0
	pop	ds	;@032C1
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0FFh	;@032C2
	ret	;@032C7
@@1:	test	byte ptr ss:[PASS_FLAGS], 1	;@032C8
	jne	@@2	;@032CE
	mov	di, LINE_BUFFER	;@032D0
	mov	word ptr ss:[LINE_SCAN_POS], di	;@032D3
	rep movsb	;@032D8
	mov	al, 0Dh	;@032DA
	stosb	;@032DC
	push	ss	;@032DD
	pop	ds	;@032DE
	xor	ax, ax	;@032DF
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al	;@032E1
	mov	word ptr ds:[TOKENS_END], ax	;@032E4
	ret	;@032E7
@@2:	push	ss	;@032E8
	pop	ds	;@032E9
	ret	;@032EA

; HASH_LOOKUP: copy the name at BX (CX bytes) to NAME_BUFFER (3E26h; upper-cased unless case
; matters, OPTION_FLAGS bit 1), hash it, and look it up in the symbol hash table (selector
; HASH_TABLE_SEG) among global names only (SYM_SCOPE 0). Found: carry clear, ES = HASH_TABLE_SEG
; and ES:[BP] the symbol's handle. Not found: carry set, ES:BP the free slot, SI = NAME_BUFFER and
; DI the name's end, ready for NEW_SYMBOL. Used by FIND_OR_ADD_SYMBOL and LOAD_KEYWORDS.
HASH_LOOKUP:	mov	si, bx	;@032EB
	mov	dx, cx	;@032ED
	mov	bx, CHAR_CLASSES	;@032EF
	push	ss	;@032F2
	pop	es	;@032F3
	mov	di, NAME_BUFFER	;@032F4
	xor	bp, bp	;@032F7
	mov	cl, 5	;@032F9
	test	word ptr ds:[OPTION_FLAGS], 2	;@032FB
	je	@@2	;@03301
@@1:	lodsb	;@03303
	stosb	;@03304
	cbw	;@03305
	rol	bp, cl	;@03306
	xor	bp, ax	;@03308
	dec	dx	;@0330A
	jne	@@1	;@0330B
	jmp	short @@3	;@0330D
@@2:	mov	al, byte ptr [si]	;@0330F
	xlat	;@03311
	mov	ah, al	;@03312
	lodsb	;@03314
	and	ah, 20h	;@03315
	sub	al, ah	;@03318
	stosb	;@0331A
	cbw	;@0331B
	rol	bp, cl	;@0331C
	xor	bp, ax	;@0331E
	dec	dx	;@03320
	jne	@@2	;@03321
@@3:	mov	si, NAME_BUFFER	;@03323
	shl	bp, 1	;@03326
@@4:	mov	es, word ptr ds:[HASH_TABLE_SEG]	;@03328
	and	bp, word ptr ds:[HASH_SLOT_MASK]	;@0332C
	mov	cx, word ptr es:[bp+SYM_NAME]	;@03330
	jcxz	@@7	;@03334
	push	bp	;@03336
	mov	ax, cx	;@03337
	call	far ptr HANDLE_ADDRESS	;@03339
	mov	cx, di	;@0333E
	sub	cx, si	;@03340
	cmp	cl, byte ptr es:[bp+SYM_NAME_LENGTH]	;@03342
	jne	@@6	;@03346
	cmp	word ptr es:[bp+SYM_SCOPE], 0	;@03348
	jne	@@6	;@0334D
	mov	ax, si	;@0334F
	mov	bx, di	;@03351
	les	di, dword ptr es:[bp+SYM_NAME]	;@03353
	push	cx	;@03357
	shr	cx, 1	;@03358
	repe cmpsw	;@0335A
	pop	cx	;@0335C
	jne	@@5	;@0335D
	and	cx, 1	;@0335F
	repe cmpsb	;@03362
	jne	@@5	;@03364
	pop	bp	;@03366
	mov	es, word ptr ds:[HASH_TABLE_SEG]	;@03367
	ret	;@0336B
@@5:	mov	si, ax	;@0336C
	mov	di, bx	;@0336E
@@6:	pop	bp	;@03370
	add	bp, 16h	;@03371
	jmp	@@4	;@03374
@@7:	stc	;@03376
	ret	;@03377

; NEW_SYMBOL: make the symbol AX (a fresh handle from the symbol pool) in the hash slot ES:BP, for
; the name at SI (NAME_BUFFER) up to DI (a 0Dh put at DI): SYM_KIND, UNDEF_FLAGS, UNDEF_TYPE,
; UNDEF_SEGMENT and SYM_NUMBER cleared, UNDEF_KIND 20h, SYM_SCOPE = DX, the name's length, and a
; copy of the name in a new handle (SYM_NAME_HANDLE, SYM_NAME, SYM_NAME_SEG). Fatal error 0Bh when
; HASH_SLOTS_LEFT counts down to 0. Returns DX = the new symbol's handle, ES:BP its address, and
; AX = its SYM_TOKEN: the symbol itself; but when case matters (OPTION_FLAGS bit 1) the name at
; NAME_BUFFER is upper-cased in place and looked up again, in the scope the lexer gives it
; (LOCAL_SCOPE_PROC for an @@ name under LOCALS, else 0, worked out anew rather than DX), and
; SYM_TOKEN is the symbol of the upper-case spelling when there is one (so, for example, mov gets
; MOV's token).
NEW_SYMBOL:	mov	word ptr es:[bp+SYM_NAME], ax	;@03378
	mov	byte ptr [di], 0Dh	;@0337C
	call	far ptr HANDLE_ADDRESS	;@0337F
	mov	bx, ax	;@03384
	xor	ax, ax	;@03386
	mov	byte ptr es:[bp+SYM_KIND], al	;@03388
	mov	byte ptr es:[bp+UNDEF_FLAGS], al	;@0338C
	mov	byte ptr es:[bp+UNDEF_KIND], 20h	;@03390
	mov	word ptr es:[bp+UNDEF_TYPE], ax	;@03395
	mov	word ptr es:[bp+UNDEF_SEGMENT], ax	;@03399
	mov	word ptr es:[bp+SYM_NUMBER], ax	;@0339D
	mov	word ptr es:[bp+SYM_SCOPE], dx	;@033A1
	mov	cx, di	;@033A5
	sub	cx, si	;@033A7
	mov	ax, cx	;@033A9
	mov	byte ptr es:[bp+SYM_NAME_LENGTH], al	;@033AB
	call	far ptr ALLOC_HANDLE	;@033AF
	mov	dx, di	;@033B4
	inc	cx	;@033B6
	shr	cx, 1	;@033B7
	rep movsw	;@033B9
	mov	cx, es	;@033BB
	push	ax	;@033BD
	mov	ax, bx	;@033BE
	call	far ptr HANDLE_ADDRESS	;@033C0
	pop	ax	;@033C5
	mov	word ptr es:[bp+SYM_NAME_HANDLE], ax	;@033C6
	mov	word ptr es:[bp+SYM_NAME], dx	;@033CA
	mov	word ptr es:[bp+SYM_NAME_SEG], cx	;@033CE
	dec	word ptr ds:[HASH_SLOTS_LEFT]	;@033D2
	je	@@1	;@033D6
	test	word ptr ds:[OPTION_FLAGS], 2	;@033D8
	jne	@@2	;@033DE
	mov	ax, bx	;@033E0
	mov	dx, ax	;@033E2
	mov	word ptr es:[bp+SYM_TOKEN], ax	;@033E4
	ret	;@033E8
@@1:	mov	byte ptr ds:[FATAL_ERROR_CODE], 0Bh	;@033E9
	stc	;@033EE
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@033EF
	retf	;@033F3
@@2:	push	bx	;@033F4
	push	es	;@033F5
	push	bp	;@033F6
	mov	si, NAME_BUFFER	;@033F7
	mov	bx, CHAR_CLASSES	;@033FA
	mov	cl, 5	;@033FD
	xor	bp, bp	;@033FF
	mov	al, byte ptr [si]	;@03401
	xlat	;@03403
@@3:	mov	ah, al	;@03404
	lodsb	;@03406
	and	ah, 20h	;@03407
	sub	al, ah	;@0340A
	cbw	;@0340C
	mov	byte ptr [si-1], al	;@0340D
	rol	bp, cl	;@03410
	xor	bp, ax	;@03412
	mov	al, byte ptr [si]	;@03414
	xlat	;@03416
	test	al, 90h	;@03417
	jne	@@3	;@03419
	mov	di, si	;@0341B
	mov	si, NAME_BUFFER	;@0341D
	xor	dx, dx	;@03420
	test	word ptr ds:[MODE_FLAGS], 8000h	;@03422
	je	@@4	;@03428
	mov	ax, word ptr [si]	;@0342A
	cmp	ax, word ptr ds:[LOCAL_PREFIX]	;@0342C
	jne	@@4	;@03430
	mov	dx, word ptr ds:[LOCAL_SCOPE_PROC]	;@03432
	add	bp, dx	;@03436
@@4:	shl	bp, 1	;@03438
@@5:	mov	es, word ptr ds:[HASH_TABLE_SEG]	;@0343A
	and	bp, word ptr ds:[HASH_SLOT_MASK]	;@0343E
	mov	cx, word ptr es:[bp+SYM_NAME]	;@03442
	jcxz	@@8	;@03446
	push	cx	;@03448
	push	bp	;@03449
	mov	ax, cx	;@0344A
	call	far ptr HANDLE_ADDRESS	;@0344C
	mov	cx, di	;@03451
	sub	cx, si	;@03453
	cmp	cl, byte ptr es:[bp+SYM_NAME_LENGTH]	;@03455
	jne	@@7	;@03459
	cmp	dx, word ptr es:[bp+SYM_SCOPE]	;@0345B
	jne	@@7	;@0345F
	mov	ax, si	;@03461
	mov	bx, di	;@03463
	les	di, dword ptr es:[bp+SYM_NAME]	;@03465
	push	cx	;@03469
	shr	cx, 1	;@0346A
	repe cmpsw	;@0346C
	pop	cx	;@0346E
	jne	@@6	;@0346F
	and	cx, 1	;@03471
	repe cmpsb	;@03474
	jne	@@6	;@03476
	pop	bp	;@03478
	pop	ax	;@03479
	pop	bp	;@0347A
	pop	es	;@0347B
	mov	word ptr es:[bp+SYM_TOKEN], ax	;@0347C
	pop	dx	;@03480
	ret	;@03481
@@6:	mov	si, ax	;@03482
	mov	di, bx	;@03484
@@7:	pop	bp	;@03486
	pop	cx	;@03487
	add	bp, 16h	;@03488
	jmp	@@5	;@0348B
@@8:	pop	bp	;@0348D
	pop	es	;@0348E
	pop	ax	;@0348F
	mov	dx, ax	;@03490
	mov	word ptr es:[bp+SYM_TOKEN], ax	;@03492
	ret	;@03496
; ERROR_SYMBOL_KIND: the symbol ES:BP cannot be used so: "Symbol already different
; kind" (for a number, "Labels can't start with numeric characters"); DI = FFFFh.
ERROR_SYMBOL_KIND:	call	far ptr ADDRESS_HANDLE	;@03497
	mov	di, ax	;@0349C
	mov	al, byte ptr es:[bp+SYM_KIND]	;@0349E
	and	al, 3Fh	;@034A2
	cmp	al, 0Bh	;@034A4
	mov	cx, 102Ah	;@034A6
	jne	@@1	;@034A9
	mov	cx, 107Dh	;@034AB
@@1:	call	ERROR_REPORT	;@034AE
	xor	di, di	;@034B1
	dec	di	;@034B3
	ret	;@034B4

; CHECK_RESERVED_WORD: the checks for a name about to be defined (ES:BP, still undefined): when it
; was already used in a way named by the UNDEF_FLAGS bits in BH (a forward reference),
; NOTE_PASS_DEPENDENT; then warning "Reserved word used as symbol" when ES:BP is a keyword
; (SYM_KIND 40h) and the warning is on (WARNING_FLAGS 2000h). DI, CX, BX, DX kept; returns with the
; zero flag set.
CHECK_RESERVED_WORD:	test	byte ptr es:[bp+UNDEF_FLAGS], bh	;@034B5
	jne	@@4	;@034B9
@@1:	test	byte ptr es:[bp+SYM_KIND], 40h	;@034BB
	jne	@@3	;@034C0
@@2:	ret	;@034C2
@@3:	test	word ptr ds:[WARNING_FLAGS], 2000h	;@034C3
	je	@@2	;@034C9
	push	di	;@034CB
	push	cx	;@034CC
	push	bx	;@034CD
	push	dx	;@034CE
	mov	cx, 9079h	;@034CF
	push	ax	;@034D2
	call	far ptr ADDRESS_HANDLE	;@034D3
	mov	di, ax	;@034D8
	pop	ax	;@034DA
	call	ERROR_REPORT	;@034DB
	xor	di, di	;@034DE
	pop	dx	;@034E0
	pop	bx	;@034E1
	pop	cx	;@034E2
	pop	di	;@034E3
	ret	;@034E4
@@4:	call	NOTE_PASS_DEPENDENT	;@034E5
	jmp	@@1	;@034E8

; NOTE_PASS_DEPENDENT: a construction whose result can change between passes: when passes are left
; (PASSES_LEFT not 0), another pass is asked for (ANOTHER_PASS_NEEDED, [38D0h], FFh), except in
; the pass run because another pass was asked for (PASS_FLAGS 8, set at 0F801h; IF1 is false
; there); with no passes left, warning "Pass-dependent construction encountered" for the symbol
; ES:BP when the warning is on (WARNING_FLAGS 10h). DI, CX, BX, DX kept. NOTE_PASS_DEPENDENT_2
; (TASMX2) is a separate copy without the PASS_FLAGS 8 test.
NOTE_PASS_DEPENDENT:	cmp	word ptr ds:[PASSES_LEFT], 0	;@034EA
	je	@@1	;@034EF
	test	byte ptr ds:[PASS_FLAGS], 8	;@034F1
	jne	@@2	;@034F6
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED], 0FFh	;@034F8
	jmp	short @@2	;@034FD
@@1:	test	word ptr ds:[WARNING_FLAGS], 10h	;@034FF
	je	@@2	;@03505
	push	di	;@03507
	push	cx	;@03508
	push	bx	;@03509
	push	dx	;@0350A
	mov	cx, 905Ch	;@0350B
	push	ax	;@0350E
	call	far ptr ADDRESS_HANDLE	;@0350F
	mov	di, ax	;@03514
	pop	ax	;@03516
	call	ERROR_REPORT	;@03517
	pop	dx	;@0351A
	pop	bx	;@0351B
	pop	cx	;@0351C
	pop	di	;@0351D
@@2:	ret	;@0351E
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)	;@0351F

; FAR_CHECK_OPEN_BLOCKS: a far entry (call and RETF) to CHECK_OPEN_BLOCKS.
FAR_CHECK_OPEN_BLOCKS:	call	CHECK_OPEN_BLOCKS	;@03520
	retf	;@03523

; FAR_NOTE_DEPENDENCY: a far entry (call and RETF) to NOTE_DEPENDENCY.
FAR_NOTE_DEPENDENCY:	call	NOTE_DEPENDENCY	;@03524
	retf	;@03527

; FAR_SYMBOL_NAME_2: another far entry to SYMBOL_NAME.
FAR_SYMBOL_NAME_2:	call	SYMBOL_NAME	;@03528
	retf	;@0352B

; ERROR_REPORT: report the error CX at the current line through ERROR_REPORT_FAR, with DI and DX
; as its operands for the message. CX holds the message number in its low bits. 4000h marks a
; fatal error, which is always recorded. 8000h marks a warning: it is not counted as an error, and
; it does not stop later errors on the same line from being recorded.
ERROR_REPORT:	call	far ptr ERROR_REPORT_FAR	;@0352C
	ret	;@03531

; FAR_MUL_32_RESULT: a far entry (call and RETF) to MUL_32_RESULT.
FAR_MUL_32_RESULT:	call	MUL_32_RESULT	;@03532
	retf	;@03535

; STRUCTURE_SIZE: DX:AX = the size of a structure, read from its object data list AX (+10h, +12h).
; AX is the STRUCD_ITEM that STRUC_DATA_ITEM returns, not the structure symbol.
STRUCTURE_SIZE:	call	far ptr HANDLE_ADDRESS	;@03536
	mov	ax, word ptr es:[bp+STRUC_SIZE]	;@0353B
	mov	dx, word ptr es:[bp+STRUC_SIZE_HIGH]	;@0353F
	ret	;@03543

; STRUCTURE_TYPE: BX = the debug type index of a structure, read from its object data list AX
; (+14h, given by NEW_DATA_ENTRY). AX is the STRUCD_ITEM that STRUC_DATA_ITEM returns, not the
; structure symbol.
STRUCTURE_TYPE:	call	far ptr HANDLE_ADDRESS	;@03544
	mov	bx, word ptr es:[bp+STRUC_TYPE]	;@03549
	ret	;@0354D

; NEAR_PTR_TYPE, FAR_PTR_TYPE, NEAR32_PTR_TYPE, FAR32_PTR_TYPE: BX = the type index of a pointer
; to the structure AX, made the first time it is asked for.
NEAR_PTR_TYPE:	call	far ptr HANDLE_ADDRESS	;@0354E
	mov	bx, word ptr es:[bp+STRUC_NEAR_PTR_TYPE]	;@03553
	and	bx, bx	;@03557
	je	@@1	;@03559
	ret	;@0355B
@@1:	mov	bx, word ptr es:[bp+STRUC_TYPE]	;@0355C
	push	es	;@03560
	push	bp	;@03561
	call	far ptr NEW_OBJ_NEAR_PTR_TYPE	;@03562
	pop	bp	;@03567
	pop	es	;@03568
	mov	word ptr es:[bp+STRUC_NEAR_PTR_TYPE], bx	;@03569
	ret	;@0356D
FAR_PTR_TYPE:	call	far ptr HANDLE_ADDRESS	;@0356E
	mov	bx, word ptr es:[bp+STRUC_FAR_PTR_TYPE]	;@03573
	and	bx, bx	;@03577
	je	@@1	;@03579
	ret	;@0357B
@@1:	mov	bx, word ptr es:[bp+STRUC_TYPE]	;@0357C
	push	es	;@03580
	push	bp	;@03581
	call	far ptr NEW_OBJ_FAR_PTR_TYPE	;@03582
	pop	bp	;@03587
	pop	es	;@03588
	mov	word ptr es:[bp+STRUC_FAR_PTR_TYPE], bx	;@03589
	ret	;@0358D
NEAR32_PTR_TYPE:	call	far ptr HANDLE_ADDRESS	;@0358E
	mov	bx, word ptr es:[bp+STRUC_NEAR32_PTR_TYPE]	;@03593
	and	bx, bx	;@03597
	je	@@1	;@03599
	ret	;@0359B
@@1:	mov	bx, word ptr es:[bp+STRUC_TYPE]	;@0359C
	push	es	;@035A0
	push	bp	;@035A1
	call	far ptr NEW_OBJ_NEAR32_PTR_TYPE	;@035A2
	pop	bp	;@035A7
	pop	es	;@035A8
	mov	word ptr es:[bp+STRUC_NEAR32_PTR_TYPE], bx	;@035A9
	ret	;@035AD
FAR32_PTR_TYPE:	call	far ptr HANDLE_ADDRESS	;@035AE
	mov	bx, word ptr es:[bp+STRUC_FAR32_PTR_TYPE]	;@035B3
	and	bx, bx	;@035B7
	je	@@1	;@035B9
	ret	;@035BB
@@1:	mov	bx, word ptr es:[bp+STRUC_TYPE]	;@035BC
	push	es	;@035C0
	push	bp	;@035C1
	call	far ptr NEW_OBJ_FAR32_PTR_TYPE	;@035C2
	pop	bp	;@035C7
	pop	es	;@035C8
	mov	word ptr es:[bp+STRUC_FAR32_PTR_TYPE], bx	;@035C9
	ret	;@035CD

; FOR_EACH_MEMBER: walk the data stream of ES:BP, a structure's default-value data entry
; (STRUCD_ITEM; first entry at +0Ch, linked through +2, both handles), calling for each entry one
; handler of the five-word table at DS:SI chosen by its kind (+4): kind 2 [SI], 3 [SI+2], 7
; [SI+4], 6 [SI+6], 1 [SI+8]; other kinds are skipped. The registers loaded for the handler depend
; on the kind. A handler returning carry set stops the walk; nested structures are walked by
; handlers that call FOR_EACH_MEMBER again (STRUC_HAS_DATA), not by this routine. Returns AX, DX =
; the words at +10h and +12h of the data entry (its size, as OSEG_SIZE), ES:BP kept. The tables
; follow DATA_VALUE_HANDLERS (MEMBER_INIT_ROUTINES to MEMBER_DATA_ROUTINES in TASMX3): SI =
; 1F9Ch, 1FA6h, 1FB0h, 1FBAh, 1FC4h, 1FCEh, 1FD8h or 1FE2h (every 0Ah from 1F9Ch).
FOR_EACH_MEMBER:	push	es	;@035CE
	push	bp	;@035CF
	mov	ax, word ptr es:[bp+DLIST_FIRST]	;@035D0
	jmp	short @@2	;@035D4
@@1:	mov	ax, word ptr es:[bp+OBJ_NEXT]	;@035D6
@@2:	or	ax, ax	;@035DA
	je	@@4	;@035DC
	call	far ptr HANDLE_ADDRESS	;@035DE
	mov	al, byte ptr es:[bp+OBJ_KIND]	;@035E3
	push	es	;@035E7
	push	bp	;@035E8
	push	si	;@035E9
	cmp	al, 2	;@035EA
	je	@@5	;@035EC
	cmp	al, 3	;@035EE
	je	@@6	;@035F0
	cmp	al, 7	;@035F2
	je	@@7	;@035F4
	cmp	al, 6	;@035F6
	je	@@8	;@035F8
	cmp	al, 1	;@035FA
	je	@@9	;@035FC
	clc	;@035FE
@@3:	pop	si	;@035FF
	pop	bp	;@03600
	pop	es	;@03601
	jae	@@1	;@03602
@@4:	pop	bp	;@03604
	pop	es	;@03605
	mov	ax, word ptr es:[bp+DLIST_SIZE]	;@03606
	mov	dx, word ptr es:[bp+DLIST_SIZE_HIGH]	;@0360A
	ret	;@0360E
@@5:	mov	bx, word ptr es:[bp+DUP_LOC]	;@0360F
	mov	dx, word ptr es:[bp+DUP_LOC_HIGH]	;@03613
	mov	ax, word ptr es:[bp+DUP_COUNT]	;@03617
	mov	cx, word ptr es:[bp+DUP_COUNT_HIGH]	;@0361B
	call	word ptr [si]	;@0361F
	jmp	@@3	;@03621
@@6:	mov	bx, word ptr es:[bp+DENT_LOC]	;@03623
	mov	dx, word ptr es:[bp+DENT_LOC_HIGH]	;@03627
	mov	cx, word ptr es:[bp+DENT_COUNT]	;@0362B
	mov	di, bp	;@0362F
	add	di, 0Eh	;@03631
	call	word ptr [si+2]	;@03634
	jmp	@@3	;@03637
@@7:	mov	bx, word ptr es:[bp+DENT_LOC]	;@03639
	mov	dx, word ptr es:[bp+DENT_LOC_HIGH]	;@0363D
	mov	cx, word ptr es:[bp+DENT_COUNT]	;@03641
	call	word ptr [si+4]	;@03645
	jmp	@@3	;@03648
@@8:	mov	cl, byte ptr es:[bp+FIXB_FIRST+FIX_KIND]	;@0364A
	mov	bx, word ptr es:[bp+FIXB_FIRST+FIX_LOC]	;@0364E
	mov	dx, word ptr es:[bp+FIXB_FIRST+FIX_LOC_HIGH]	;@03652
	mov	ax, word ptr es:[bp+FIXB_FIRST+FIX_FRAME]	;@03656
	mov	di, word ptr es:[bp+FIXB_FIRST+FIX_TARGET]	;@0365A
	call	word ptr [si+6]	;@0365E
	jmp	@@3	;@03661
@@9:	mov	bx, word ptr es:[bp+STRUC_LOC]	;@03663
	mov	dx, word ptr es:[bp+STRUC_LOC_HIGH]	;@03667
	call	word ptr [si+8]	;@0366B
	jmp	@@3	;@0366E

; FAR_MUL_32_RESULT_2: a far entry (call and RETF) to MUL_32_RESULT.
FAR_MUL_32_RESULT_2:	call	MUL_32_RESULT	;@03670
	retf	;@03673

; PASS_STATE_INIT: reset the assembly state for a pass: SEGMENT_STACK, DUP_STACK, PROC_STACK and
; STRUCTURE_STACK cleared and the 59h bytes from SOURCE_LINE_NUMBER to SIMPLIFIED_SEG_DEPTH
; (516Eh..51C6h) zeroed (TITLE_LENGTH too, so PASS_START saves it), then MODE_FLAGS 6020h
; (SELECT_DISPATCHER called), LISTING_FLAGS 8Dh, WARNING_FLAGS 0FFF3h and LOCAL_PREFIX "@@" set,
; then the options applied: OPTION_FLAGS 20h (/c) adds LISTING_FLAGS 0C00h, 1000h (/x) adds 10h,
; 8000h (/la) adds 4B0h, 80h (/n) clears 80h, 40h (/r or /e) adds MODE_FLAGS 100h, 200h (/e) adds
; MODE_FLAGS 40h. Nothing is emitted (formerly EMIT_INIT).
PASS_STATE_INIT:	xor	ax, ax	;@03674
	mov	word ptr ds:[SEGMENT_STACK], ax	;@03676
	mov	word ptr ds:[DUP_STACK], ax	;@03679
	mov	word ptr ds:[PROC_STACK], ax	;@0367C
	mov	word ptr ds:[STRUCTURE_STACK], ax	;@0367F
	mov	ax, ss	;@03682
	mov	es, ax	;@03684
	mov	di, SOURCE_LINE_NUMBER	;@03686
	mov	cx, 59h	;@03689
	xor	al, al	;@0368C
	rep stosb	;@0368E
	mov	word ptr ds:[MODE_FLAGS], 6020h	;@03690
	call	SELECT_DISPATCHER	;@03696
	mov	word ptr ds:[LISTING_FLAGS], 8Dh	;@03699
	mov	word ptr ds:[WARNING_FLAGS], 0FFF3h	;@0369F
	mov	word ptr ds:[LOCAL_PREFIX], 4040h	;@036A5
	test	word ptr ds:[OPTION_FLAGS], 20h	;@036AB
	je	@@1	;@036B1
	or	word ptr ds:[LISTING_FLAGS], 0C00h	;@036B3
@@1:	test	word ptr ds:[OPTION_FLAGS], 1000h	;@036B9
	je	@@2	;@036BF
	or	word ptr ds:[LISTING_FLAGS], 10h	;@036C1
@@2:	test	word ptr ds:[OPTION_FLAGS], 8000h	;@036C6
	je	@@3	;@036CC
	or	word ptr ds:[LISTING_FLAGS], 4B0h	;@036CE
@@3:	test	word ptr ds:[OPTION_FLAGS], 80h	;@036D4
	je	@@4	;@036DA
	and	word ptr ds:[LISTING_FLAGS], 0FF7Fh	;@036DC
@@4:	test	word ptr ds:[OPTION_FLAGS], 40h	;@036E2
	je	@@5	;@036E8
	or	word ptr ds:[MODE_FLAGS], 100h	;@036EA
@@5:	test	word ptr ds:[OPTION_FLAGS], 200h	;@036F0
	je	@@6	;@036F6
	or	word ptr ds:[MODE_FLAGS], 40h	;@036F8
@@6:	ret	;@036FD

; FREE_PENDING_LISTS: the nesting stacks SEGMENT_STACK and DUP_STACK (blocks of 1 paragraph) and
; PROC_STACK (2 paragraphs) freed and emptied, at the start of a pass (PASS_START) and in ASSEMBLE.
FREE_PENDING_LISTS:	mov	ax, word ptr ds:[SEGMENT_STACK]	;@036FE
	mov	word ptr ds:[SEGMENT_STACK], 0	;@03701
	call	@@2	;@03707
	mov	ax, word ptr ds:[DUP_STACK]	;@0370A
	mov	word ptr ds:[DUP_STACK], 0	;@0370D
	call	@@2	;@03713
	mov	ax, word ptr ds:[PROC_STACK]	;@03716
	mov	word ptr ds:[PROC_STACK], 0	;@03719
@@1:	and	ax, ax	;@0371F
	je	@@3	;@03721
	call	far ptr HANDLE_ADDRESS	;@03723
	push	word ptr es:[bp+PSAVE_NEXT]	;@03728
	mov	dx, 2	;@0372C
	call	far ptr FREE_BLOCK	;@0372F
	pop	ax	;@03734
	jmp	@@1	;@03735
@@2:	and	ax, ax	;@03737
	je	@@3	;@03739
	call	far ptr HANDLE_ADDRESS	;@0373B
	push	word ptr es:[bp]	;@03740
	mov	dx, 1	;@03744
	call	far ptr FREE_BLOCK	;@03747
	pop	ax	;@0374C
	jmp	@@2	;@0374D
@@3:	ret	;@0374F

; CHECK_OPEN_BLOCKS: at the end of the source, report and close what is still open: each open
; procedure (warning "Open procedure" when that warning is on, CLOSE_PROCEDURE), then the local
; debug scope ended (END_LOCAL_SCOPE), each open segment (warning "Open segment" when on,
; except for simplified segments, whose depth SIMPLIFIED_SEG_DEPTH is counted down;
; CLOSE_SEGMENT), an open conditional (warning "Open conditional" when on; nothing closed), and
; each open structure (error "Open structure definition", FINISH_STRUCTURE).
CHECK_OPEN_BLOCKS:	mov	di, word ptr ds:[CURRENT_PROC]	;@03750
	and	di, di	;@03754
	je	@@2	;@03756
	test	word ptr ds:[WARNING_FLAGS], 200h	;@03758
	je	@@1	;@0375E
	mov	cx, 9036h	;@03760
	call	ERROR_REPORT	;@03763
@@1:	call	CLOSE_PROCEDURE	;@03766
	jmp	CHECK_OPEN_BLOCKS	;@03769
@@2:	call	END_LOCAL_SCOPE	;@0376B
@@3:	mov	di, word ptr ds:[CURRENT_SEGMENT]	;@0376E
	and	di, di	;@03772
	je	@@6	;@03774
	cmp	byte ptr ds:[SIMPLIFIED_SEG_DEPTH], 0	;@03776
	jne	@@5	;@0377B
	test	word ptr ds:[WARNING_FLAGS], 100h	;@0377D
	je	@@4	;@03783
	mov	cx, 9035h	;@03785
	call	ERROR_REPORT	;@03788
@@4:	call	CLOSE_SEGMENT	;@0378B
	jmp	@@3	;@0378E
@@5:	dec	byte ptr ds:[SIMPLIFIED_SEG_DEPTH]	;@03790
	jmp	@@4	;@03794
@@6:	cmp	byte ptr ds:[COND_DEPTH], 0	;@03796
	je	@@7	;@0379B
	test	word ptr ds:[WARNING_FLAGS], 400h	;@0379D
	je	@@7	;@037A3
	mov	cx, 8038h	;@037A5
	call	ERROR_REPORT	;@037A8
@@7:	mov	di, word ptr ds:[CURRENT_STRUCTURE]	;@037AB
	and	di, di	;@037AF
	je	@@8	;@037B1
	mov	cx, 104Bh	;@037B3
	call	ERROR_REPORT	;@037B6
	call	FINISH_STRUCTURE	;@037B9
	jmp	@@7	;@037BC
@@8:	ret	;@037BE

; NOTE_DATA_DEBUG: with debug information (/zi, not in PASS_FLAGS bits 0, 1), a structure member's
; type item for Turbo Debugger (NEW_OBJ_STRUC_MEMBER, kind 17h), for a data definition inside a
; structure (DEFINE_DATA): its offset DX:AX, its type BX and, when CX is not 0, the name of the
; member symbol CX.
NOTE_DATA_DEBUG:	test	byte ptr ds:[PASS_FLAGS], 3	;@037BF
	jne	@@1	;@037C4
	test	word ptr ds:[OPTION_FLAGS], 4000h	;@037C6
	jne	@@2	;@037CC
@@1:	ret	;@037CE
@@2:	push	si	;@037CF
	mov	si, ax	;@037D0
	jcxz	@@3	;@037D2
	mov	ax, cx	;@037D4
	call	far ptr HANDLE_ADDRESS	;@037D6
	call	SYMBOL_NAME	;@037DB
	call	far ptr SMALL_ADDRESS_HANDLE	;@037DE
@@3:	mov	di, dx	;@037E3
	mov	bp, bx	;@037E5
	call	far ptr NEW_OBJ_STRUC_MEMBER	;@037E7
	pop	si	;@037EC
	ret	;@037ED

; NOTE_MLABEL_DEFINED: NOTE_LABEL_DEFINED for a label kept per source place (kind 0Fh, made by
; NEW_RECORD_FIELD in NAMED_COLON): in the listing pass its location and cross-reference; with debug
; information (not in PASS_FLAGS bits 0, 1) its symbol number BX and always a debug entry of kind 6
; (NOTE_LABEL_DEBUG_ENTRY) at DX:AX in the segment CX, which, unlike NOTE_LABEL_DEFINED, it takes
; from its caller unchecked (NAMED_COLON leaves no segment in CX).
NOTE_MLABEL_DEFINED:	test	byte ptr ds:[PASS_FLAGS], 10h	;@037EE
	jne	@@2	;@037F3
@@1:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@037F5
	jne	@@4	;@037FB
	ret	;@037FD
@@2:	call	LIST_LOCATION_KEEP_ES	;@037FE
	test	byte ptr ds:[PASS_FLAGS], 1	;@03801
	je	@@1	;@03806
@@3:	ret	;@03808
@@4:	test	byte ptr ds:[PASS_FLAGS], 2	;@03809
	jne	@@3	;@0380E
	call	SET_SYMBOL_NUMBER	;@03810
	push	si	;@03813
	mov	si, ax	;@03814
	push	dx	;@03816
	jmp	short NOTE_LABEL_DEBUG_ENTRY	;@03817
; NOTE_LABEL_DEFINED, NOTE_FRAME_ITEM_DEFINED: a label's (or a frame item's) definition: in the
; listing pass its listing location and cross-reference (a frame item: only the cross-reference),
; and with debug information its symbol number and local symbol record: a label's
; (NOTE_LABEL_DEBUG_ENTRY, or NOTE_LABEL_GLOBAL for a label with no local scope: IS_SCOPED_SYMBOL)
; only inside a segment (CURRENT_SEGMENT), a frame item's through DEBUG_ENTRY_LOCALS_2 or, for a
; global name, NEW_OBJ_LOCALS_2.
NOTE_LABEL_DEFINED:	test	byte ptr ds:[PASS_FLAGS], 10h	;@03819
	jne	@@2	;@0381E
@@1:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@03820
	jne	@@4	;@03826
	ret	;@03828
@@2:	call	LIST_LOCATION_KEEP_ES	;@03829
	test	byte ptr ds:[PASS_FLAGS], 1	;@0382C
	je	@@1	;@03831
@@3:	ret	;@03833
@@4:	test	byte ptr ds:[PASS_FLAGS], 2	;@03834
	jne	@@3	;@03839
	call	SET_SYMBOL_NUMBER	;@0383B
	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@0383E
	jcxz	@@3	;@03842
	push	si	;@03844
	mov	si, ax	;@03845
	push	dx	;@03847
	call	far ptr ADDRESS_HANDLE	;@03848
	call	IS_SCOPED_SYMBOL	;@0384D
	je	NOTE_LABEL_GLOBAL	;@03850
; NOTE_LABEL_DEBUG_ENTRY: the end of NOTE_LABEL_DEFINED (and NOTE_MLABEL_DEFINED): a label's debug
; local symbol as a debug entry of kind 6 (DEBUG_ENTRY_LOCALS): the object items of the segment CX
; and its group (SEGMENT_AND_GROUP), the name (SMALL_ADDRESS_HANDLE), the offset DX:AX (SI and the
; caller's pushed DX) and BX; NOTE_LABEL_GLOBAL, for a global label (no local scope,
; IS_SCOPED_SYMBOL), an object item instead (NEW_OBJ_LOCALS).
NOTE_LABEL_DEBUG_ENTRY:	push	es	;@03852
	push	bp	;@03853
	mov	ax, cx	;@03854
	call	far ptr HANDLE_ADDRESS	;@03856
	call	SEGMENT_AND_GROUP	;@0385B
	pop	bp	;@0385E
	pop	es	;@0385F
	push	bx	;@03860
	mov	bx, ax	;@03861
	mov	dx, cx	;@03863
	call	SYMBOL_NAME	;@03865
	call	far ptr SMALL_ADDRESS_HANDLE	;@03868
	pop	bp	;@0386D
	pop	di	;@0386E
	call	far ptr DEBUG_ENTRY_LOCALS	;@0386F
	pop	si	;@03874
	ret	;@03875
; NOTE_LABEL_GLOBAL: as NOTE_LABEL_DEBUG_ENTRY for a label with no local scope (SYM_SCOPE 0): the
; local symbol record written at once (NEW_OBJ_LOCALS).
NOTE_LABEL_GLOBAL:	push	es	;@03876
	push	bp	;@03877
	mov	ax, cx	;@03878
	call	far ptr HANDLE_ADDRESS	;@0387A
	call	SEGMENT_AND_GROUP	;@0387F
	pop	bp	;@03882
	pop	es	;@03883
	push	bx	;@03884
	mov	bx, ax	;@03885
	mov	dx, cx	;@03887
	call	SYMBOL_NAME	;@03889
	call	far ptr SMALL_ADDRESS_HANDLE	;@0388C
	pop	bp	;@03891
	pop	di	;@03892
	call	far ptr NEW_OBJ_LOCALS	;@03893
	pop	si	;@03898
	ret	;@03899
NOTE_FRAME_ITEM_DEFINED:	test	byte ptr ds:[PASS_FLAGS], 10h	;@0389A
	jne	@@2	;@0389F
@@1:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@038A1
	jne	@@4	;@038A7
	ret	;@038A9
@@2:	call	XREF_NOTE_DEF	;@038AA
	test	byte ptr ds:[PASS_FLAGS], 1	;@038AD
	je	@@1	;@038B2
@@3:	ret	;@038B4
@@4:	test	byte ptr ds:[PASS_FLAGS], 2	;@038B5
	jne	@@3	;@038BA
	call	SET_SYMBOL_NUMBER	;@038BC
	push	si	;@038BF
	mov	si, ax	;@038C0
	push	dx	;@038C2
	call	far ptr ADDRESS_HANDLE	;@038C3
	call	IS_SCOPED_SYMBOL	;@038C8
	je	@@5	;@038CB
	call	SYMBOL_NAME	;@038CD
	call	far ptr SMALL_ADDRESS_HANDLE	;@038D0
	pop	di	;@038D5
	mov	bp, bx	;@038D6
	call	far ptr DEBUG_ENTRY_LOCALS_2	;@038D8
	pop	si	;@038DD
	ret	;@038DE
@@5:	call	SYMBOL_NAME	;@038DF
	call	far ptr SMALL_ADDRESS_HANDLE	;@038E2
	pop	di	;@038E7
	mov	bp, bx	;@038E8
	call	far ptr NEW_OBJ_LOCALS_2	;@038EA
	pop	si	;@038EF
	ret	;@038F0

; XREF_NOTE_USE, XREF_NOTE_DEF, XREF_DEF_IF_LISTING: in the listing pass, note a use (or the
; definition) of the symbol ES:BP for the cross-reference.
XREF_DEF_IF_LISTING:	test	byte ptr ds:[PASS_FLAGS], 10h	;@038F1
	jne	XREF_NOTE_DEF	;@038F6
	ret	;@038F8

; LIST_LOCATION_KEEP_ES: LIST_LINE_LOCATION with ES kept, then XREF_NOTE_DEF.
LIST_LOCATION_KEEP_ES:	push	es	;@038F9
	push	bp	;@038FA
	call	LIST_LINE_LOCATION	;@038FB
	pop	bp	;@038FE
	pop	es	;@038FF
XREF_NOTE_DEF:	push	si	;@03900
	push	es	;@03901
	push	bp	;@03902
	push	ax	;@03903
	push	bx	;@03904
	call	far ptr ADDRESS_HANDLE	;@03905
	call	far ptr FAR_XREF_NOTE_DEF	;@0390A
	pop	bx	;@0390F
	pop	ax	;@03910
	pop	bp	;@03911
	pop	es	;@03912
	pop	si	;@03913
	ret	;@03914

; NOTE_STRUC_DEBUG_NAME: a structure's or record's name (the symbol ES:BP, its debug type BX) for
; the debug information: a debug entry of kind 8 (DEBUG_ENTRY_LOCALS_3) when it has a local scope
; (IS_SCOPED_SYMBOL), else a local symbols object item (NEW_OBJ_LOCALS_3).
NOTE_STRUC_DEBUG_NAME:	call	far ptr ADDRESS_HANDLE	;@03915
	call	IS_SCOPED_SYMBOL	;@0391A
	je	@@1	;@0391D
	call	SYMBOL_NAME	;@0391F
	call	far ptr SMALL_ADDRESS_HANDLE	;@03922
	mov	bp, bx	;@03927
	call	far ptr DEBUG_ENTRY_LOCALS_3	;@03929
	ret	;@0392E
@@1:	call	SYMBOL_NAME	;@0392F
	call	far ptr SMALL_ADDRESS_HANDLE	;@03932
	mov	bp, bx	;@03937
	call	far ptr NEW_OBJ_LOCALS_3	;@03939
	ret	;@0393E
XREF_NOTE_USE:	test	byte ptr ds:[PASS_FLAGS], 10h	;@0393F
	jne	@@1	;@03944
	ret	;@03946
@@1:	push	si	;@03947
	push	es	;@03948
	push	bp	;@03949
	push	bx	;@0394A
	push	dx	;@0394B
	call	far ptr FAR_XREF_NOTE_USE	;@0394C
	pop	dx	;@03951
	pop	bx	;@03952
	pop	bp	;@03953
	pop	es	;@03954
	pop	si	;@03955
	ret	;@03956

; NOTE_ARRAY_TYPE: with debug information, an array type (DUP: the count times the element size).
NOTE_ARRAY_TYPE:	test	byte ptr ds:[PASS_FLAGS], 1	;@03957
	jne	@@1	;@0395C
	test	word ptr ds:[OPTION_FLAGS], 4000h	;@0395E
	jne	@@2	;@03964
@@1:	ret	;@03966
@@2:	push	si	;@03967
	mov	si, ax	;@03968
	mov	di, dx	;@0396A
	xchg	bx, bp	;@0396C
	call	MUL_32_RESULT	;@0396E
	mov	ax, bx	;@03971
	mov	dx, cx	;@03973
	mov	bx, bp	;@03975
	call	far ptr NEW_OBJ_ARRAY_TYPE	;@03977
	pop	si	;@0397C
	ret	;@0397D

; LIST_EQUATE_IF: LIST_EQUATE when listing.
LIST_EQUATE_IF:	test	byte ptr ds:[PASS_FLAGS], 10h	;@0397E
	jne	LIST_EQUATE	;@03983
	ret	;@03985
; LIST_EQUATE, LIST_EQUATE_2: "= " and an equate's value in the listing's code field: the operand
; ES (WRITE_OPERAND_TEXT), or for LIST_EQUATE_2, only in the listing pass, the text BX of CX
; letters (LIST_CODE_TEXT).
LIST_EQUATE	label	near
@@1:	push	si	;@03986
	push	es	;@03987
	push	bp	;@03988
	mov	al, 3Dh	;@03989
	call	far ptr PUT_CHAR_3910	;@0398B
	mov	al, 20h	;@03990
	call	far ptr PUT_CHAR_3910	;@03992
	pop	bp	;@03997
	pop	es	;@03998
	call	WRITE_OPERAND_TEXT	;@03999
	pop	si	;@0399C
	ret	;@0399D
LIST_EQUATE_2:	test	byte ptr ds:[PASS_FLAGS], 10h	;@0399E
	jne	@@1	;@039A3
	ret	;@039A5
@@1:	push	si	;@039A6
	push	es	;@039A7
	push	bp	;@039A8
	push	bx	;@039A9
	push	cx	;@039AA
	mov	al, 3Dh	;@039AB
	call	far ptr PUT_CHAR_3910	;@039AD
	mov	al, 20h	;@039B2
	call	far ptr PUT_CHAR_3910	;@039B4
	pop	cx	;@039B9
	pop	di	;@039BA
	push	di	;@039BB
	push	cx	;@039BC
	push	ss	;@039BD
	pop	es	;@039BE
	call	far ptr LIST_CODE_TEXT	;@039BF
	pop	cx	;@039C4
	pop	bx	;@039C5
	pop	bp	;@039C6
	pop	es	;@039C7
	pop	si	;@039C8
	ret	;@039C9

; DOLLAR_LOCATION: DX:AX = the location for $: the location counter, or inside DUP blocks (whose
; location counter counts from 0) the location where the outermost open DUP block started (the
; last block of the DUP_STACK chain, +4). (formerly INNER_LOCATION).
DOLLAR_LOCATION:	mov	cx, word ptr ds:[DUP_STACK]	;@039CA
	jcxz	@@2	;@039CE
@@1:	mov	ax, cx	;@039D0
	call	far ptr HANDLE_ADDRESS	;@039D2
	mov	cx, word ptr es:[bp+DSAVE_NEXT]	;@039D7
	and	cx, cx	;@039DB
	jne	@@1	;@039DD
	mov	ax, word ptr es:[bp+DSAVE_LOC]	;@039DF
	mov	dx, word ptr es:[bp+DSAVE_LOC+2]	;@039E3
	ret	;@039E7
@@2:	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@039E8
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@039EB
	ret	;@039EF

; CLEAR_EMITTED: start the line with no code bytes ([EMITTED_COUNT], [LIST_FIXUP_MARK] cleared).
CLEAR_EMITTED:	xor	ax, ax	;@039F0
	mov	byte ptr ds:[LIST_FIXUP_MARK], al	;@039F2
	mov	word ptr ds:[EMITTED_COUNT], ax	;@039F5
	ret	;@039F8

; CURRENT_LOCATION: DX:AX = the location counter after the line's code bytes so far.
CURRENT_LOCATION:	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@039F9
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@039FC
	add	ax, word ptr ds:[EMITTED_COUNT]	;@03A00
	adc	dx, 0	;@03A04
	ret	;@03A07

; FLUSH_EMITTED_ANY: FLUSH_EMITTED without the structure-definition check, and without marking the
; segment used (MARK_SEGMENT_USED) or noting the /zd line number: the bytes go straight to
; STORE_EMITTED (data items, also inside a structure).
FLUSH_EMITTED_ANY:	mov	cx, word ptr ds:[EMITTED_COUNT]	;@03A08
	jcxz	ADVANCE_LOCATION_RET	;@03A0C
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03A0E
	and	ax, ax	;@03A11
	je	ERROR_NO_SEGMENT	;@03A13
	test	byte ptr ds:[PASS_FLAGS], 10h	;@03A15
	je	STORE_EMITTED	;@03A1A
	push	ax	;@03A1C
	call	LIST_LINE_LOCATION	;@03A1D
	pop	ax	;@03A20
	test	byte ptr ds:[PASS_FLAGS], 1	;@03A21
	jne	ADVANCE_LOCATION	;@03A26
	jmp	short STORE_EMITTED	;@03A28

; FLUSH_EMITTED: give the current line's code bytes ([EMITTED_COUNT]) to the current segment ([CURRENT_DATA_LIST]);
; in a structure definition that is an error, and with no segment open another.
FLUSH_EMITTED:	mov	cx, word ptr ds:[EMITTED_COUNT]	;@03A2A
	jcxz	ADVANCE_LOCATION_RET	;@03A2E
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@03A30
	jne	ERROR_IN_STRUCTURE	;@03A35
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03A37
	and	ax, ax	;@03A3A
	je	ERROR_NO_SEGMENT	;@03A3C
	test	byte ptr ds:[PASS_FLAGS], 10h	;@03A3E
	je	@@1	;@03A43
	push	ax	;@03A45
	call	LIST_LINE_LOCATION	;@03A46
	pop	ax	;@03A49
	test	byte ptr ds:[PASS_FLAGS], 1	;@03A4A
	jne	ADVANCE_LOCATION	;@03A4F
@@1:	push	ax	;@03A51
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@03A52
	call	far ptr HANDLE_ADDRESS	;@03A55
	pop	ax	;@03A5A
	call	MARK_SEGMENT_USED	;@03A5B
	test	word ptr ds:[OPTION_FLAGS], 8	;@03A5E
	jne	FLUSH_NOTE_LINE	;@03A64

; STORE_EMITTED: give the line's code bytes (EMITTED_BYTES, [EMITTED_COUNT] of them) to the segment's data at
; the location counter.
STORE_EMITTED:	push	si	;@03A66
	mov	si, EMITTED_BYTES	;@03A67
	mov	cx, word ptr ds:[EMITTED_COUNT]	;@03A6A
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03A6E
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03A72
	call	far ptr STORE_DATA_BYTES	;@03A76
	pop	si	;@03A7B

; ADVANCE_LOCATION: move the location counter past the line's code bytes; beyond 64K it is
; "Location counter overflow" in a 16-bit segment.
ADVANCE_LOCATION:	mov	ax, word ptr ds:[EMITTED_COUNT]	;@03A7C
	add	word ptr ds:[LOCATION_COUNTER], ax	;@03A7F
	jb	ADVANCE_LOCATION_HIGH	;@03A83
; ADVANCE_LOCATION_RET: ADVANCE_LOCATION's return, shared as the exit for no bytes to flush.
ADVANCE_LOCATION_RET:	ret	;@03A85

; ERROR_IN_STRUCTURE: "Directive not allowed inside structure definition".
ERROR_IN_STRUCTURE:	and	byte ptr ds:[LINE_STATUS_FLAGS], 0FEh	;@03A86
	mov	cx, 49h	;@03A8B
	jmp	ERROR_REPORT	;@03A8E
; ERROR_NO_SEGMENT: "Code or data emission to undeclared segment".
ERROR_NO_SEGMENT:	mov	cx, 30h	;@03A91
	jmp	ERROR_REPORT	;@03A94

; ADVANCE_LOCATION_HIGH: the carry into the location counter's high word; "Location counter
; overflow" unless the segment is 32-bit.
ADVANCE_LOCATION_HIGH:	inc	word ptr ds:[LOCATION_COUNTER+2]	;@03A97
	je	@@1	;@03A9B
	call	SEGMENT_IS_32	;@03A9D
	jne	ADVANCE_LOCATION_RET	;@03AA0
@@1:	jmp	WARN_LOCATION_OVERFLOW	;@03AA2

; FLUSH_NOTE_LINE: FLUSH_EMITTED's /zd step (OPTION_FLAGS 8): in the last pass, outside a
; structure and a DUP block, and unless a prefix was emitted alone before (PREFIX_EMITTED, cleared
; here), the source line (SOURCE_FILE_LINE: file and line) noted in the line-number stream
; (STREAM_NOTE_LINE) with the current segment and its group (SEGMENT_AND_GROUP) and the location
; counter; then STORE_EMITTED. (formerly FLUSH_ANYWHERE).
FLUSH_NOTE_LINE:	test	byte ptr ds:[PASS_FLAGS], 3	;@03AA5
	jne	STORE_EMITTED	;@03AAA
	xor	cx, cx	;@03AAC
	cmp	word ptr ds:[CURRENT_STRUCTURE], cx	;@03AAE
	jne	STORE_EMITTED	;@03AB2
	cmp	word ptr ds:[DUP_STACK], cx	;@03AB4
	jne	STORE_EMITTED	;@03AB8
	cmp	byte ptr ds:[PREFIX_EMITTED], cl	;@03ABA
	mov	byte ptr ds:[PREFIX_EMITTED], cl	;@03ABE
	jne	STORE_EMITTED	;@03AC2
	mov	dx, word ptr ds:[LINE_SOURCE]	;@03AC4
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@03AC8
	push	si	;@03ACB
	call	far ptr SOURCE_FILE_LINE	;@03ACC
	pop	si	;@03AD1
	mov	dx, cx	;@03AD2
	push	ax	;@03AD4
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@03AD5
	call	far ptr HANDLE_ADDRESS	;@03AD8
	call	SEGMENT_AND_GROUP	;@03ADD
	mov	bp, cx	;@03AE0
	mov	cx, ax	;@03AE2
	pop	di	;@03AE4
	mov	ax, dx	;@03AE5
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03AE7
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03AEB
	push	si	;@03AEF
	call	far ptr STREAM_NOTE_LINE	;@03AF0
	pop	si	;@03AF5
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03AF6
	jmp	STORE_EMITTED	;@03AF9

; TRIM_DATA_AT_LOCATION: when there is a current data list (CURRENT_DATA_LIST nonzero),
; TRIM_PENDING_DATA with it and the location counter (BX low word, DX high word): a segment's
; pending data entry is cut to end at the location counter. SI is kept. Called by PASS_RUN after
; each line (formerly SET_STRUC_END_HERE).
TRIM_DATA_AT_LOCATION:	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03AFC
	and	ax, ax	;@03AFF
	je	@@1	;@03B01
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03B03
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03B07
	push	si	;@03B0B
	call	far ptr TRIM_PENDING_DATA	;@03B0C
	pop	si	;@03B11
@@1:	ret	;@03B12

; INIT_COPY_VALUE: a data-bytes entry's default value bytes (CX at ES:DI) copied to EMITTED_BYTES,
; listed in the listing pass, then flushed (FOR_EACH_MEMBER's tables at 1F9Ch, 1FBAh and 1FC4h;
; see INIT_DUP_BLOCK in TASMX2).
INIT_COPY_VALUE:	push	es	;@03B13
	pop	ds	;@03B14
	push	ss	;@03B15
	pop	es	;@03B16
	mov	si, di	;@03B17
	mov	di, EMITTED_BYTES	;@03B19
	mov	bx, di	;@03B1C
	push	cx	;@03B1E
	rep movsb	;@03B1F
	pop	cx	;@03B21
	push	ss	;@03B22
	pop	ds	;@03B23
	mov	word ptr ds:[EMITTED_COUNT], cx	;@03B24
	test	byte ptr ds:[PASS_FLAGS], 10h	;@03B28
	je	@@1	;@03B2D
	mov	ax, cx	;@03B2F
	call	LIST_CODE_BYTES	;@03B31
@@1:	jmp	FLUSH_EMITTED_ANY	;@03B34

; NOTE_ADDRESS_FIXUP: an address in a structure's default value noted as a fixup (or, when
; listing, its kind as the listing's fixup letter).
NOTE_ADDRESS_FIXUP:	cmp	word ptr ds:[CURRENT_DATA_LIST], 0	;@03B37
	je	@@4	;@03B3C
	test	byte ptr ds:[PASS_FLAGS], 10h	;@03B3E
	jne	@@2	;@03B43
@@1:	push	si	;@03B45
	mov	si, ax	;@03B46
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03B48
	call	far ptr NOTE_DATA_FIXUP	;@03B4B
	pop	si	;@03B50
	ret	;@03B51
@@2:	sub	bx, word ptr ds:[LOCATION_COUNTER]	;@03B52
	sbb	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03B56
	or	bx, dx	;@03B5A
	mov	al, 2	;@03B5C
	jne	@@3	;@03B5E
	and	cl, 1Ch	;@03B60
	mov	al, 5	;@03B63
	je	@@3	;@03B65
	sub	cl, 4	;@03B67
	mov	al, 1	;@03B6A
	je	@@3	;@03B6C
	sub	cl, 4	;@03B6E
	mov	al, 4	;@03B71
	je	@@3	;@03B73
	sub	cl, 4	;@03B75
	mov	al, 3	;@03B78
	je	@@3	;@03B7A
	sub	cl, 4	;@03B7C
	mov	al, 6	;@03B7F
	je	@@3	;@03B81
	sub	cl, 4	;@03B83
	mov	al, 1	;@03B86
	je	@@3	;@03B88
	mov	al, 3	;@03B8A
@@3:	mov	byte ptr ds:[LIST_FIXUP_MARK], al	;@03B8C
	test	byte ptr ds:[PASS_FLAGS], 1	;@03B8F
	je	@@1	;@03B94
	ret	;@03B96
@@4:	mov	cx, 30h	;@03B97
	jmp	ERROR_REPORT	;@03B9A
; NOTE_START_ADDRESS: in the last pass, END's MODEND object item (NEW_OBJ_MODEND): with a start
; address (CL nonzero) the object items of the frame symbol BX and the segment symbol DI
; (SYMBOL_OBJ_ITEM; NEW_OBJ_MODEND keeps them, and OBJ_WRITE_MODEND reads their OBJ_INDEX), the
; offset DX:AX and AL = 0C1h; without one (CL 0) AL = 0. Called by END_START_ADDRESS and
; NO_START_ADDRESS.
NOTE_START_ADDRESS:	test	byte ptr ds:[PASS_FLAGS], 3	;@03B9D
	jne	ERROR_NO_SEGMENT_RET	;@03BA2
	push	si	;@03BA4
	push	cx	;@03BA5
	and	cl, cl	;@03BA6
	jne	@@1	;@03BA8
	xor	al, al	;@03BAA
	jmp	short START_ADDRESS_DONE	;@03BAC
@@1:	push	ax	;@03BAE
	mov	ax, bx	;@03BAF
	call	far ptr HANDLE_ADDRESS	;@03BB1
; START_ADDRESS_ITEM, START_ADDRESS_DONE: END's start address: its frame and target indexes, the
; MODEND item.
START_ADDRESS_ITEM	label	near
	pop	bx	;@03BB6
	call	SYMBOL_OBJ_ITEM	;@03BB7
	mov	si, ax	;@03BBA
	mov	ax, di	;@03BBC
	call	far ptr HANDLE_ADDRESS	;@03BBE
	call	SYMBOL_OBJ_ITEM	;@03BC3
	mov	di, ax	;@03BC6
	mov	al, 0C1h	;@03BC8
START_ADDRESS_DONE:	call	far ptr NEW_OBJ_MODEND	;@03BCA
	pop	cx	;@03BCF
	pop	si	;@03BD0
; ERROR_NO_SEGMENT_RET: START_ADDRESS_DONE's return, also the exit when this is not the last pass.
ERROR_NO_SEGMENT_RET:	ret	;@03BD1

; NOTE_EMULATOR_FIXUP: an FPU emulator fixup (location kind 44h).
NOTE_EMULATOR_FIXUP:	test	byte ptr ds:[PASS_FLAGS], 1	;@03BD2
	jne	@@1	;@03BD7
	push	cx	;@03BD9
	push	si	;@03BDA
	mov	cl, 44h	;@03BDB
	mov	si, ax	;@03BDD
	mov	di, ax	;@03BDF
	xor	ch, ch	;@03BE1
	jmp	short NOTE_FIXUP_AT	;@03BE3
@@1:	ret	;@03BE5

; NOTE_FIXUP_KIND, NOTE_FIXUP_ITEMS_2, NOTE_FIXUP_LISTED: a fixup's location kind; when listing,
; its kind noted for the listing's fixup letter.
NOTE_FIXUP_KIND:	test	byte ptr ds:[PASS_FLAGS], 10h	;@03BE6
	jne	NOTE_FIXUP_LISTED	;@03BEB
; NOTE_FIXUP_ITEMS_2: NOTE_FIXUP_ITEMS_2 in tasm, past the listing: the fixup of location kind AL to
; the target BX, frame DI: their indexes and the location type (FIXUP_LOCATION_TYPES, by DH and
; OPTION_FLAGS bit 100h), on to NOTE_FIXUP_AT.
NOTE_FIXUP_ITEMS_2:	push	cx	;@03BED
	push	si	;@03BEE
	mov	cl, al	;@03BEF
	mov	ax, bx	;@03BF1
	call	far ptr HANDLE_ADDRESS	;@03BF3
; NOTE_FIXUP_ITEMS, NOTE_FIXUP_AT: a fixup's frame and target indexes and its location type (the
; table at FIXUP_LOCATION_TYPES), stored at the emitted bytes' place.
NOTE_FIXUP_ITEMS	label	near
	call	SYMBOL_OBJ_ITEM	;@03BF8
	mov	si, ax	;@03BFB
	mov	ax, di	;@03BFD
	call	far ptr HANDLE_ADDRESS	;@03BFF
	call	SYMBOL_OBJ_ITEM	;@03C04
	mov	di, ax	;@03C07
	xor	ch, ch	;@03C09
	mov	bx, cx	;@03C0B
	shl	bx, 1	;@03C0D
	cmp	dh, 2	;@03C0F
	je	@@1	;@03C12
	add	bx, 40h	;@03C14
	test	word ptr ds:[OPTION_FLAGS], 100h	;@03C17
	je	@@1	;@03C1D
	add	bx, 40h	;@03C1F
@@1:	mov	cx, word ptr [bx+FIXUP_LOCATION_TYPES]	;@03C22
NOTE_FIXUP_AT:	xor	ax, ax	;@03C26
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03C28
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03C2C
	add	bx, word ptr ds:[EMITTED_COUNT]	;@03C30
	adc	dx, ax	;@03C34
	add	bl, ch	;@03C36
	adc	bh, al	;@03C38
	adc	dx, ax	;@03C3A
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03C3C
	and	ax, ax	;@03C3F
	je	ERROR_EMIT_NO_SEGMENT	;@03C41
	call	far ptr NOTE_DATA_FIXUP	;@03C43
	pop	si	;@03C48
	pop	cx	;@03C49
	ret	;@03C4A
NOTE_FIXUP_LISTED:	push	ax	;@03C4B
	and	al, 7	;@03C4C
	mov	byte ptr ds:[LIST_FIXUP_MARK], al	;@03C4E
	mov	ax, di	;@03C51
	call	IS_EXTERNAL_SYMBOL	;@03C53
	pop	ax	;@03C56
	je	@@1	;@03C57
	or	byte ptr ds:[LIST_FIXUP_MARK], 8	;@03C59
@@1:	test	byte ptr ds:[PASS_FLAGS], 1	;@03C5E
	je	NOTE_FIXUP_ITEMS_2	;@03C63
	ret	;@03C65

; ERROR_EMIT_NO_SEGMENT: "Code or data emission to undeclared segment" for a fixup.
ERROR_EMIT_NO_SEGMENT:	mov	cx, 30h	;@03C66
	call	ERROR_REPORT	;@03C69
	pop	si	;@03C6C
	pop	cx	;@03C6D
	ret	;@03C6E

; NEW_DATA_HERE: a nested structure or union inside a structure being defined: a new data entry in
; the current data list at the location counter (NEW_DATA_ENTRY), then PUSH_STRUCTURE makes it the
; current data list (BL: STRUC_KIND, nonzero for a union).
NEW_DATA_HERE:	push	si	;@03C6F
	push	bx	;@03C70
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03C71
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03C74
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03C78
	call	far ptr NEW_DATA_ENTRY	;@03C7C
	pop	bx	;@03C81
	pop	si	;@03C82

; PUSH_STRUCTURE: a structure or union begins (OPEN_STRUCTURE, or nested through NEW_DATA_HERE): a
; block chained at STRUCTURE_STACK ([5068h]) saves the enclosing state (data list, location
; counter, largest member size, union flag); then AX becomes the current data list, BL the union
; flag (STRUC_IS_UNION), the largest member size 0 and UNION_START_LOCATION the location counter;
; listed in the listing pass.
PUSH_STRUCTURE:	push	si	;@03C83
	mov	dx, ax	;@03C84
	mov	ax, 1	;@03C86
	mov	cx, ax	;@03C89
	call	far ptr ALLOC_BLOCK	;@03C8B
	call	far ptr HANDLE_ADDRESS	;@03C90
	mov	cx, word ptr ds:[STRUCTURE_STACK]	;@03C95
	mov	word ptr es:[bp+SSAVE_NEXT], cx	;@03C99
	mov	word ptr ds:[STRUCTURE_STACK], ax	;@03C9D
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03CA0
	mov	word ptr es:[bp+SSAVE_LIST], ax	;@03CA3
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@03CA7
	mov	word ptr es:[bp+SSAVE_LOC], ax	;@03CAA
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@03CAE
	mov	word ptr es:[bp+SSAVE_LOC+2], ax	;@03CB1
	mov	ax, word ptr ds:[STRUC_MAX_MEMBER_SIZE]	;@03CB5
	mov	word ptr es:[bp+SSAVE_MAX], ax	;@03CB8
	mov	ax, word ptr ds:[STRUC_MAX_MEMBER_SIZE+2]	;@03CBC
	mov	word ptr es:[bp+SSAVE_MAX+2], ax	;@03CBF
	mov	al, byte ptr ds:[STRUC_IS_UNION]	;@03CC3
	mov	byte ptr es:[bp+SSAVE_UNION], al	;@03CC6
	mov	byte ptr ds:[STRUC_IS_UNION], bl	;@03CCA
	mov	word ptr ds:[CURRENT_DATA_LIST], dx	;@03CCE
	xor	ax, ax	;@03CD2
	mov	word ptr ds:[STRUC_MAX_MEMBER_SIZE], ax	;@03CD4
	mov	word ptr ds:[STRUC_MAX_MEMBER_SIZE+2], ax	;@03CD7
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@03CDA
	mov	word ptr ds:[UNION_START_LOCATION], ax	;@03CDD
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@03CE0
	mov	word ptr ds:[UNION_START_LOCATION+2], ax	;@03CE3
	pop	si	;@03CE6
	test	byte ptr ds:[PASS_FLAGS], 10h	;@03CE7
	jne	@@1	;@03CEC
	ret	;@03CEE
@@1:	jmp	LIST_LINE_LOCATION	;@03CEF
; ERROR_NO_SEGMENT_RET_2: a bare return, also FINISH_STRUCTURE's exit when no structure is open.
ERROR_NO_SEGMENT_RET_2:	ret	;@03CF2

; FINISH_STRUCTURE: the innermost open structure or union (STRUCTURE_STACK; nothing when none)
; ends: its end placed (SEGMENT_MOVE_TO), the enclosing state restored from the block; for the
; outermost one, with debug information, its type item (NEW_OBJ_STRUC_TYPE or NEW_OBJ_UNION_TYPE)
; and name (NOTE_STRUC_DEBUG_NAME), and CURRENT_STRUCTURE cleared; for a nested one the location
; moved past its size ("Location counter overflow" on a carry); then END_DATA_STRUCTURE for the
; enclosing one.
FINISH_STRUCTURE:	mov	cx, word ptr ds:[STRUCTURE_STACK]	;@03CF3
	jcxz	ERROR_NO_SEGMENT_RET_2	;@03CF7
	test	byte ptr ds:[PASS_FLAGS], 1	;@03CF9
	je	@@2	;@03CFE
	push	word ptr ds:[LOCATION_COUNTER]	;@03D00
	push	word ptr ds:[LOCATION_COUNTER+2]	;@03D04
	cmp	byte ptr ds:[STRUC_IS_UNION], 0	;@03D08
	je	@@1	;@03D0D
	mov	ax, word ptr ds:[STRUC_MAX_MEMBER_SIZE]	;@03D0F
	add	word ptr ds:[LOCATION_COUNTER], ax	;@03D12
	mov	ax, word ptr ds:[STRUC_MAX_MEMBER_SIZE+2]	;@03D16
	add	word ptr ds:[LOCATION_COUNTER+2], ax	;@03D19
@@1:	call	LIST_LINE_LOCATION	;@03D1D
	pop	word ptr ds:[LOCATION_COUNTER+2]	;@03D20
	pop	word ptr ds:[LOCATION_COUNTER]	;@03D24
@@2:	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03D28
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03D2C
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03D30
	push	si	;@03D33
	mov	si, bx	;@03D34
	mov	di, dx	;@03D36
	call	far ptr SEGMENT_MOVE_TO	;@03D38
	pop	si	;@03D3D
	mov	ax, word ptr ds:[STRUCTURE_STACK]	;@03D3E
	call	far ptr HANDLE_ADDRESS	;@03D41
	mov	ax, word ptr es:[bp+SSAVE_NEXT]	;@03D46
	mov	word ptr ds:[STRUCTURE_STACK], ax	;@03D4A
	and	ax, ax	;@03D4D
	jne	@@6	;@03D4F
	test	byte ptr ds:[PASS_FLAGS], 1	;@03D51
	jne	@@5	;@03D56
	test	word ptr ds:[OPTION_FLAGS], 4000h	;@03D58
	je	@@5	;@03D5E
	push	es	;@03D60
	push	bp	;@03D61
	push	si	;@03D62
	mov	ax, word ptr ds:[CURRENT_STRUCTURE]	;@03D63
	call	far ptr HANDLE_ADDRESS	;@03D66
	call	STRUC_DATA_ITEM	;@03D6B
	call	STRUCTURE_TYPE	;@03D6E
	push	bx	;@03D71
	mov	ax, word ptr ds:[CURRENT_STRUCTURE]	;@03D72
	call	far ptr HANDLE_ADDRESS	;@03D75
	push	es	;@03D7A
	push	bp	;@03D7B
	call	SYMBOL_NAME	;@03D7C
	call	far ptr SMALL_ADDRESS_HANDLE	;@03D7F
	mov	bp, bx	;@03D84
	mov	si, word ptr ds:[STRUC_MAX_MEMBER_SIZE]	;@03D86
	mov	di, word ptr ds:[STRUC_MAX_MEMBER_SIZE+2]	;@03D8A
	cmp	byte ptr ds:[STRUC_IS_UNION], 0	;@03D8E
	je	@@3	;@03D93
	call	far ptr NEW_OBJ_UNION_TYPE	;@03D95
	jmp	short @@4	;@03D9A
@@3:	call	far ptr NEW_OBJ_STRUC_TYPE	;@03D9C
@@4:	pop	bp	;@03DA1
	pop	es	;@03DA2
	pop	bx	;@03DA3
	call	NOTE_STRUC_DEBUG_NAME	;@03DA4
	pop	si	;@03DA7
	pop	bp	;@03DA8
	pop	es	;@03DA9
	xor	ax, ax	;@03DAA
@@5:	mov	word ptr ds:[CURRENT_STRUCTURE], ax	;@03DAC
@@6:	mov	ax, word ptr es:[bp+SSAVE_LIST]	;@03DAF
	mov	word ptr ds:[CURRENT_DATA_LIST], ax	;@03DB3
	mov	al, byte ptr es:[bp+SSAVE_UNION]	;@03DB6
	mov	byte ptr ds:[STRUC_IS_UNION], al	;@03DBA
	and	al, al	;@03DBD
	jne	@@7	;@03DBF
	mov	ax, word ptr es:[bp+SSAVE_LOC]	;@03DC1
	sub	ax, word ptr es:[bp+SSAVE_MAX]	;@03DC5
	mov	word ptr ds:[UNION_START_LOCATION], ax	;@03DC9
	mov	ax, word ptr es:[bp+SSAVE_LOC+2]	;@03DCC
	sbb	ax, word ptr es:[bp+SSAVE_MAX+2]	;@03DD0
	mov	word ptr ds:[UNION_START_LOCATION+2], ax	;@03DD4
	jmp	short @@8	;@03DD7
@@7:	mov	ax, word ptr es:[bp+SSAVE_LOC]	;@03DD9
	mov	word ptr ds:[UNION_START_LOCATION], ax	;@03DDD
	mov	ax, word ptr es:[bp+SSAVE_LOC+2]	;@03DE0
	mov	word ptr ds:[UNION_START_LOCATION+2], ax	;@03DE4
@@8:	mov	ax, word ptr es:[bp+SSAVE_LOC]	;@03DE7
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@03DEB
	mov	ax, word ptr es:[bp+SSAVE_LOC+2]	;@03DEE
	mov	word ptr ds:[LOCATION_COUNTER+2], ax	;@03DF2
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@03DF5
	je	@@9	;@03DFA
	mov	ax, word ptr ds:[STRUC_MAX_MEMBER_SIZE]	;@03DFC
	add	word ptr ds:[LOCATION_COUNTER], ax	;@03DFF
	mov	ax, word ptr ds:[STRUC_MAX_MEMBER_SIZE+2]	;@03E03
	adc	word ptr ds:[LOCATION_COUNTER+2], ax	;@03E06
	jae	@@9	;@03E0A
	mov	cx, 5Eh	;@03E0C
	call	ERROR_REPORT	;@03E0F
@@9:	mov	ax, word ptr es:[bp+SSAVE_MAX]	;@03E12
	mov	word ptr ds:[STRUC_MAX_MEMBER_SIZE], ax	;@03E16
	mov	ax, word ptr es:[bp+SSAVE_MAX+2]	;@03E19
	mov	word ptr ds:[STRUC_MAX_MEMBER_SIZE+2], ax	;@03E1D
	call	far ptr ADDRESS_HANDLE	;@03E20
	mov	dx, 1	;@03E25
	call	far ptr FREE_BLOCK	;@03E28

; END_DATA_STRUCTURE: in a structure, the largest member size kept (and a union's location put
; back to its start).
END_DATA_STRUCTURE:	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@03E2D
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03E30
	sub	ax, word ptr ds:[UNION_START_LOCATION]	;@03E34
	sbb	dx, word ptr ds:[UNION_START_LOCATION+2]	;@03E38
	mov	cx, word ptr ds:[STRUC_MAX_MEMBER_SIZE]	;@03E3C
	sub	cx, ax	;@03E40
	mov	cx, word ptr ds:[STRUC_MAX_MEMBER_SIZE+2]	;@03E42
	sbb	cx, dx	;@03E46
	jae	@@1	;@03E48
	mov	word ptr ds:[STRUC_MAX_MEMBER_SIZE], ax	;@03E4A
	mov	word ptr ds:[STRUC_MAX_MEMBER_SIZE+2], dx	;@03E4D
@@1:	cmp	byte ptr ds:[STRUC_IS_UNION], 0	;@03E51
	jne	@@2	;@03E56
	ret	;@03E58
@@2:	mov	ax, word ptr ds:[UNION_START_LOCATION]	;@03E59
	mov	dx, word ptr ds:[UNION_START_LOCATION+2]	;@03E5C
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03E60
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03E64
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03E68
	push	si	;@03E6B
	mov	si, bx	;@03E6C
	mov	di, dx	;@03E6E
	call	far ptr SEGMENT_MOVE_TO	;@03E70
	pop	si	;@03E75
	mov	ax, word ptr ds:[UNION_START_LOCATION]	;@03E76
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@03E79
	mov	ax, word ptr ds:[UNION_START_LOCATION+2]	;@03E7C
	mov	word ptr ds:[LOCATION_COUNTER+2], ax	;@03E7F
	ret	;@03E82

; NOTE_DOSSEG, NOTE_INCLUDELIB: in the last pass, the object items for DOSSEG and for INCLUDELIB
; (the library name at BX, CX long, copied into a handle block, ALLOC_HANDLE).
NOTE_DOSSEG:	test	byte ptr ds:[PASS_FLAGS], 3	;@03E83
	jne	@@1	;@03E88
	push	si	;@03E8A
	call	far ptr NEW_OBJ_DOSSEG	;@03E8B
	pop	si	;@03E90
@@1:	ret	;@03E91
NOTE_INCLUDELIB:	test	byte ptr ds:[PASS_FLAGS], 3	;@03E92
	jne	@@1	;@03E97
	mov	ax, cx	;@03E99
	call	far ptr ALLOC_HANDLE	;@03E9B
	push	si	;@03EA0
	mov	si, bx	;@03EA1
	push	cx	;@03EA3
	rep movsb	;@03EA4
	pop	cx	;@03EA6
	call	far ptr NEW_OBJ_INCLUDELIB	;@03EA7
	pop	si	;@03EAC
@@1:	ret	;@03EAD

; QDEBUG_DATA_FIXUP, QDEBUG_DATA_ENTRY: ?DEBUG C's debug entries (DEBUG_ENTRY_COMMENT,
; DEBUG_ENTRY_COMMENT_END), not in the listing-only pass or at the end of a pass (PASS_FLAGS bits
; 0, 1).
QDEBUG_DATA_FIXUP:	test	byte ptr ds:[PASS_FLAGS], 3	;@03EAE
	jne	@@1	;@03EB3
	push	si	;@03EB5
	call	far ptr DEBUG_ENTRY_COMMENT	;@03EB6
	pop	si	;@03EBB
@@1:	ret	;@03EBC
QDEBUG_DATA_ENTRY:	test	byte ptr ds:[PASS_FLAGS], 3	;@03EBD
	jne	@@1	;@03EC2
	push	si	;@03EC4
	call	far ptr DEBUG_ENTRY_COMMENT_END	;@03EC5
	pop	si	;@03ECA
@@1:	ret	;@03ECB

; QDEBUG_B: the ?DEBUG option B.
QDEBUG_B:	test	byte ptr ds:[PASS_FLAGS], 3	;@03ECC
	jne	@@1	;@03ED1
	push	si	;@03ED3
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03ED4
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03ED7
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03EDB
	call	far ptr DEBUG_ENTRY_BEGIN_SCOPE	;@03EDF
	pop	si	;@03EE4
@@1:	ret	;@03EE5

; QDEBUG_E: the ?DEBUG option E.
QDEBUG_E:	test	byte ptr ds:[PASS_FLAGS], 3	;@03EE6
	jne	@@1	;@03EEB
	push	si	;@03EED
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03EEE
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03EF2
	call	far ptr DEBUG_ENTRY_END_SCOPE	;@03EF6
	pop	si	;@03EFB
@@1:	ret	;@03EFC

; NOTE_QDEBUG_SYMBOL, NOTE_QDEBUG_LINE: the debug entries ?DEBUG F and ?DEBUG L ask for (not in
; the listing-only pass or at a pass's end, PASS_FLAGS bits 0, 1): for F a label's local symbol, a
; debug entry of kind 6 (DEBUG_ENTRY_LOCALS) like NOTE_LABEL_DEBUG_ENTRY's: the label ES's name,
; the numbers BX and CH, its offset and the items of its segment DI and group; for L the line AX
; at the location counter in the current segment (nothing outside one), through
; STREAM_NOTE_QDEBUG_LINE.
NOTE_QDEBUG_SYMBOL:	test	byte ptr ds:[PASS_FLAGS], 3	;@03EFD
	jne	@@1	;@03F02
	push	si	;@03F04
	push	ax	;@03F05
	push	dx	;@03F06
	push	cx	;@03F07
	push	di	;@03F08
	call	SYMBOL_NAME	;@03F09
	mov	bp, bx	;@03F0C
	call	far ptr SMALL_ADDRESS_HANDLE	;@03F0E
	pop	di	;@03F13
	pop	dx	;@03F14
	mov	ch, dh	;@03F15
	push	ax	;@03F17
	push	cx	;@03F18
	mov	ax, di	;@03F19
	call	far ptr HANDLE_ADDRESS	;@03F1B
	call	SEGMENT_AND_GROUP	;@03F20
	mov	dx, cx	;@03F23
	mov	bx, ax	;@03F25
	pop	cx	;@03F27
	pop	ax	;@03F28
	pop	di	;@03F29
	pop	si	;@03F2A
	call	far ptr DEBUG_ENTRY_LOCALS	;@03F2B
	pop	si	;@03F30
@@1:	ret	;@03F31
; NOTE_QDEBUG_LINE: in the last pass, ?DEBUG L's line record: line AX of the
; file DX at the location counter in the current segment and group (STREAM_NOTE_QDEBUG_LINE).
NOTE_QDEBUG_LINE:	test	byte ptr ds:[PASS_FLAGS], 3	;@03F32
	jne	@@1	;@03F37
	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@03F39
	jcxz	@@1	;@03F3D
	push	ax	;@03F3F
	mov	ax, cx	;@03F40
	call	far ptr HANDLE_ADDRESS	;@03F42
	call	SEGMENT_AND_GROUP	;@03F47
	mov	bp, cx	;@03F4A
	mov	cx, ax	;@03F4C
	pop	di	;@03F4E
	mov	ax, dx	;@03F4F
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03F51
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03F55
	push	si	;@03F59
	call	far ptr STREAM_NOTE_QDEBUG_LINE	;@03F5A
	pop	si	;@03F5F
@@1:	ret	;@03F60

; NOTE_DEPENDENCY, NOTE_MODULE: in the last pass, the object items for a source file's
; dependency record and for the module (THEADR).
NOTE_DEPENDENCY:	test	byte ptr ds:[PASS_FLAGS], 3	;@03F61
	jne	@@1	;@03F66
	push	si	;@03F68
	call	far ptr NEW_OBJ_DEPENDENCY	;@03F69
	pop	si	;@03F6E
@@1:	ret	;@03F6F

; NOTE_DUP_START, NOTE_DUP_END: a DUP block's start (its count, listed) and end in the segment's
; data stream ("Code or data emission to undeclared segment" outside one).
NOTE_DUP_START:	push	si	;@03F70
	mov	si, ax	;@03F71
	mov	di, cx	;@03F73
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03F75
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03F79
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03F7D
	and	ax, ax	;@03F80
	jne	@@1	;@03F82
	mov	cx, 30h	;@03F84
	call	ERROR_REPORT	;@03F87
	jmp	short @@4	;@03F8A
@@1:	push	si	;@03F8C
	push	di	;@03F8D
	test	byte ptr ds:[PASS_FLAGS], 10h	;@03F8E
	je	@@2	;@03F93
	push	ax	;@03F95
	push	bx	;@03F96
	push	dx	;@03F97
	push	si	;@03F98
	push	di	;@03F99
	call	LIST_LINE_LOCATION	;@03F9A
	pop	dx	;@03F9D
	pop	ax	;@03F9E
	push	ax	;@03F9F
	push	dx	;@03FA0
	call	far ptr LIST_DUP_COUNT	;@03FA1
	pop	di	;@03FA6
	pop	si	;@03FA7
	pop	dx	;@03FA8
	pop	bx	;@03FA9
	pop	cx	;@03FAA
	mov	ax, 0FFFFh	;@03FAB
	test	byte ptr ds:[PASS_FLAGS], 1	;@03FAE
	jne	@@3	;@03FB3
	mov	ax, cx	;@03FB5
@@2:	call	far ptr NEW_DUP_ENTRY	;@03FB7
@@3:	pop	di	;@03FBC
	pop	si	;@03FBD
	mov	bx, ax	;@03FBE
	mov	ax, 1	;@03FC0
	mov	cx, ax	;@03FC3
	call	far ptr ALLOC_BLOCK	;@03FC5
	call	far ptr HANDLE_ADDRESS	;@03FCA
	mov	cx, word ptr ds:[DUP_STACK]	;@03FCF
	mov	word ptr es:[bp+DSAVE_NEXT], cx	;@03FD3
	mov	word ptr ds:[DUP_STACK], ax	;@03FD7
	mov	word ptr es:[bp+DSAVE_COUNT], si	;@03FDA
	mov	word ptr es:[bp+DSAVE_COUNT+2], di	;@03FDE
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03FE2
	mov	word ptr es:[bp+DSAVE_LIST], ax	;@03FE5
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@03FE9
	mov	word ptr es:[bp+DSAVE_LOC], ax	;@03FEC
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@03FF0
	mov	word ptr es:[bp+DSAVE_LOC+2], ax	;@03FF3
	mov	word ptr ds:[CURRENT_DATA_LIST], bx	;@03FF7
	xor	ax, ax	;@03FFB
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@03FFD
	mov	word ptr ds:[LOCATION_COUNTER+2], ax	;@04000
@@4:	pop	si	;@04003
	ret	;@04004
NOTE_DUP_END:	push	si	;@04005
	cmp	word ptr ds:[CURRENT_DATA_LIST], 0	;@04006
	jne	@@1	;@0400B
	mov	cx, 30h	;@0400D
	call	ERROR_REPORT	;@04010
	pop	si	;@04013
	ret	;@04014
@@1:	test	byte ptr ds:[PASS_FLAGS], 10h	;@04015
	je	@@2	;@0401A
	call	far ptr LIST_CLOSE_PAREN	;@0401C
@@2:	mov	cx, word ptr ds:[DUP_STACK]	;@04021
	jcxz	@@6	;@04025
	mov	ax, cx	;@04027
	call	far ptr HANDLE_ADDRESS	;@04029
	mov	ax, word ptr es:[bp+DSAVE_NEXT]	;@0402E
	mov	word ptr ds:[DUP_STACK], ax	;@04032
	mov	ax, word ptr es:[bp+DSAVE_LIST]	;@04035
	mov	word ptr ds:[CURRENT_DATA_LIST], ax	;@04039
	mov	bx, word ptr es:[bp+DSAVE_COUNT]	;@0403C
	mov	cx, word ptr es:[bp+DSAVE_COUNT+2]	;@04040
	mov	si, word ptr ds:[LOCATION_COUNTER]	;@04044
	mov	di, word ptr ds:[LOCATION_COUNTER+2]	;@04048
	push	bp	;@0404C
	call	MUL_32_RESULT	;@0404D
	pop	bp	;@04050
	jb	@@3	;@04051
	and	cx, cx	;@04053
	jne	@@4	;@04055
	add	bx, word ptr es:[bp+DSAVE_LOC]	;@04057
	mov	cx, word ptr es:[bp+DSAVE_LOC+2]	;@0405B
	jae	@@5	;@0405F
	inc	cx	;@04061
	je	@@3	;@04062
	call	SEGMENT_IS_32	;@04064
	jne	@@5	;@04067
@@3:	push	bx	;@04069
	push	cx	;@0406A
	call	WARN_LOCATION_OVERFLOW	;@0406B
	pop	cx	;@0406E
	pop	bx	;@0406F
	jmp	short @@5	;@04070
@@4:	add	bx, word ptr es:[bp+DSAVE_LOC]	;@04072
	adc	cx, word ptr es:[bp+DSAVE_LOC+2]	;@04076
	jb	@@3	;@0407A
	call	SEGMENT_IS_32	;@0407C
	je	@@3	;@0407F
@@5:	mov	word ptr ds:[LOCATION_COUNTER], bx	;@04081
	mov	word ptr ds:[LOCATION_COUNTER+2], cx	;@04085
	call	far ptr ADDRESS_HANDLE	;@04089
	mov	dx, 1	;@0408E
	call	far ptr FREE_BLOCK	;@04091
	jmp	short @@7	;@04096
@@6:	mov	ax, cx	;@04098
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@0409A
	mov	word ptr ds:[LOCATION_COUNTER+2], ax	;@0409D
	mov	word ptr ds:[CURRENT_DATA_LIST], ax	;@040A0
@@7:	pop	si	;@040A3
	ret	;@040A4

; OPEN_PROCEDURE, CLOSE_PROCEDURE: a procedure begins or ends. OPEN_PROCEDURE: AX the procedure
; symbol; the scope's start line noted, the enclosing procedure's state (USES, local and argument
; sizes, language) pushed on PROC_STACK, or with none open the local debug scope ended
; (END_LOCAL_SCOPE); the state cleared for the new one, then SET_CURRENT_PROC.
; CLOSE_PROCEDURE: its debug scope ended and its label recorded (NOTE_PROC_LABEL), the enclosing
; state back.
OPEN_PROCEDURE:	mov	bx, ax	;@040A5
	mov	ax, word ptr ds:[LINE_SOURCE]	;@040A7
	mov	word ptr ds:[SCOPE_START_SOURCE], ax	;@040AA
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@040AD
	mov	word ptr ds:[SCOPE_START_LINE], ax	;@040B0
	mov	cx, word ptr ds:[CURRENT_PROC]	;@040B3
	jcxz	@@1	;@040B7
	mov	ax, 2	;@040B9
	mov	cx, ax	;@040BC
	call	far ptr ALLOC_BLOCK	;@040BE
	call	far ptr HANDLE_ADDRESS	;@040C3
	mov	cx, word ptr ds:[PROC_STACK]	;@040C8
	mov	word ptr es:[bp+PSAVE_NEXT], cx	;@040CC
	mov	word ptr ds:[PROC_STACK], ax	;@040D0
	mov	ax, word ptr ds:[CURRENT_PROC]	;@040D3
	mov	word ptr es:[bp+PSAVE_PROC], ax	;@040D6
	mov	ax, word ptr ds:[LOCAL_SCOPE_PROC]	;@040DA
	mov	word ptr es:[bp+PSAVE_SCOPE], ax	;@040DD
	mov	al, byte ptr ds:[USES_COUNT]	;@040E1
	mov	byte ptr es:[bp+PSAVE_USES], al	;@040E4
	xor	ah, ah	;@040E8
	push	si	;@040EA
	mov	si, USES_REGISTERS	;@040EB
	mov	di, bp	;@040EE
	add	di, 10h	;@040F0
	mov	cx, ax	;@040F3
	rep movsw	;@040F5
	pop	si	;@040F7
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@040F8
	mov	word ptr es:[bp+PSAVE_LOCALS], ax	;@040FB
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE+2]	;@040FF
	mov	word ptr es:[bp+PSAVE_LOCALS+2], ax	;@04102
	mov	ax, word ptr ds:[PROC_ARG_SIZE]	;@04106
	mov	word ptr es:[bp+PSAVE_ARGS], ax	;@04109
	mov	ax, word ptr ds:[PROC_ARG_SIZE+2]	;@0410D
	mov	word ptr es:[bp+PSAVE_ARGS+2], ax	;@04110
	mov	al, byte ptr ds:[PROC_LANGUAGE_FLAGS]	;@04114
	mov	byte ptr es:[bp+PSAVE_LANG], al	;@04117
	jmp	short @@2	;@0411B
@@1:	push	bx	;@0411D
	call	END_LOCAL_SCOPE	;@0411E
	pop	bx	;@04121
@@2:	xor	ax, ax	;@04122
	mov	byte ptr ds:[USES_COUNT], al	;@04124
	mov	word ptr ds:[PROC_ARG_SIZE], ax	;@04127
	mov	word ptr ds:[PROC_ARG_SIZE+2], ax	;@0412A
	mov	word ptr ds:[PROC_LOCAL_SIZE], ax	;@0412D
	mov	word ptr ds:[PROC_LOCAL_SIZE+2], ax	;@04130
	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]	;@04133
	and	al, 30h	;@04136
	or	al, byte ptr ds:[MODEL_PROLOG_TYPE]	;@04138
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], al	;@0413C
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], 20h	;@0413F
	mov	ax, bx	;@04144

; SET_CURRENT_PROC: make AX the open procedure ([CURRENT_PROC]), noting whether it is far.
SET_CURRENT_PROC:	mov	word ptr ds:[CURRENT_PROC], ax	;@04146
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], 0EFh	;@04149
	call	IS_FAR_PROC	;@0414E
	jne	SET_LOCAL_SCOPE_PROC	;@04151
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@04153

; SET_LOCAL_SCOPE_PROC: make AX the symbol that scopes local symbols (LOCAL_SCOPE_PROC): a
; procedure, or outside one a label (NAMED_COLON); with debug information (/zi) and PASS_FLAGS bits
; 0 and 1 clear, a scope-begin debug entry of kind 4 (DEBUG_ENTRY_BEGIN_SCOPE: CURRENT_DATA_LIST and
; the location counter). SET_CURRENT_PROC ends in it.
SET_LOCAL_SCOPE_PROC:	mov	word ptr ds:[LOCAL_SCOPE_PROC], ax	;@04158
	test	byte ptr ds:[PASS_FLAGS], 1	;@0415B
	jne	@@1	;@04160
	test	word ptr ds:[OPTION_FLAGS], 4000h	;@04162
	jne	@@2	;@04168
@@1:	ret	;@0416A
@@2:	test	byte ptr ds:[PASS_FLAGS], 2	;@0416B
	jne	@@1	;@04170
	push	si	;@04172
	push	es	;@04173
	push	bp	;@04174
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@04175
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@04178
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@0417C
	call	far ptr DEBUG_ENTRY_BEGIN_SCOPE	;@04180
	pop	bp	;@04185
	pop	es	;@04186
	pop	si	;@04187
	ret	;@04188
; CLOSE_PROCEDURE: a procedure ends: its local debug scope ended (END_LOCAL_SCOPE) and its
; label recorded with its final type (NOTE_PROC_LABEL); then the enclosing one's state
; (CURRENT_PROC and its far flag, LOCAL_SCOPE_PROC, USES, local and argument sizes, language) back
; from PROC_STACK, or with none open the procedure state cleared.
CLOSE_PROCEDURE:	call	END_LOCAL_SCOPE	;@04189
	push	si	;@0418C
	call	NOTE_PROC_LABEL	;@0418D
	pop	si	;@04190
	mov	cx, word ptr ds:[PROC_STACK]	;@04191
	jcxz	@@1	;@04195
	jmp	short @@2	;@04197
@@1:	db	0E9h	; jmp near ptr @@4: a forward jump TASM would make short (EBh, nop), the displacement an expression	;@04199
	dw	@@4-($+2)
@@2:	push	cx	;@0419C
	mov	ax, cx	;@0419D
	call	far ptr HANDLE_ADDRESS	;@0419F
	mov	ax, word ptr es:[bp+PSAVE_NEXT]	;@041A4
	mov	word ptr ds:[PROC_STACK], ax	;@041A8
	mov	ax, word ptr es:[bp+PSAVE_PROC]	;@041AB
	mov	word ptr ds:[CURRENT_PROC], ax	;@041AF
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], 0EFh	;@041B2
	and	ax, ax	;@041B7
	je	@@3	;@041B9
	call	IS_FAR_PROC	;@041BB
	jne	@@3	;@041BE
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@041C0
@@3:	mov	ax, word ptr es:[bp+PSAVE_SCOPE]	;@041C5
	mov	word ptr ds:[LOCAL_SCOPE_PROC], ax	;@041C9
	mov	al, byte ptr es:[bp+PSAVE_USES]	;@041CC
	mov	byte ptr ds:[USES_COUNT], al	;@041D0
	xor	ah, ah	;@041D3
	push	si	;@041D5
	push	es	;@041D6
	pop	ds	;@041D7
	push	ss	;@041D8
	pop	es	;@041D9
	mov	si, bp	;@041DA
	add	si, 10h	;@041DC
	mov	di, USES_REGISTERS	;@041DF
	mov	cx, ax	;@041E2
	rep movsw	;@041E4
	push	ds	;@041E6
	pop	es	;@041E7
	push	ss	;@041E8
	pop	ds	;@041E9
	pop	si	;@041EA
	mov	ax, word ptr es:[bp+PSAVE_LOCALS]	;@041EB
	mov	word ptr ds:[PROC_LOCAL_SIZE], ax	;@041EF
	mov	ax, word ptr es:[bp+PSAVE_LOCALS+2]	;@041F2
	mov	word ptr ds:[PROC_LOCAL_SIZE+2], ax	;@041F6
	mov	ax, word ptr es:[bp+PSAVE_ARGS]	;@041F9
	mov	word ptr ds:[PROC_ARG_SIZE], ax	;@041FD
	mov	ax, word ptr es:[bp+PSAVE_ARGS+2]	;@04200
	mov	word ptr ds:[PROC_ARG_SIZE+2], ax	;@04204
	mov	al, byte ptr es:[bp+PSAVE_LANG]	;@04207
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], al	;@0420B
	pop	ax	;@0420E
	mov	dx, 2	;@0420F
	call	far ptr FREE_BLOCK	;@04212
	ret	;@04217
@@4:	xor	ax, ax	;@04218
	mov	word ptr ds:[CURRENT_PROC], ax	;@0421A
	mov	byte ptr ds:[USES_COUNT], al	;@0421D
	mov	word ptr ds:[PROC_ARG_SIZE], ax	;@04220
	mov	word ptr ds:[PROC_ARG_SIZE+2], ax	;@04223
	mov	word ptr ds:[PROC_LOCAL_SIZE], ax	;@04226
	mov	word ptr ds:[PROC_LOCAL_SIZE+2], ax	;@04229
	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]	;@0422C
	and	al, 30h	;@0422F
	or	al, byte ptr ds:[MODEL_PROLOG_TYPE]	;@04231
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], al	;@04235
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], 0CFh	;@04238
	ret	;@0423D

; END_LOCAL_SCOPE: the local scope of LOCAL_SCOPE_PROC (a procedure, or a label) ends: with debug
; information (/zi, not in PASS_FLAGS bits 0, 1) a scope-end debug entry (DEBUG_ENTRY_END_SCOPE,
; kind 5) at the location counter, or at its own segment's location when that is not the current
; segment; LOCAL_SCOPE_PROC ([5178h]) then cleared. The counterpart of SET_LOCAL_SCOPE_PROC's
; scope-begin entry. (formerly NOTE_PROC_START_FIXUP).
END_LOCAL_SCOPE:	cmp	word ptr ds:[LOCAL_SCOPE_PROC], 0	;@0423E
	je	@@3	;@04243
	test	word ptr ds:[OPTION_FLAGS], 4000h	;@04245
	je	@@3	;@0424B
	test	byte ptr ds:[PASS_FLAGS], 3	;@0424D
	jne	@@3	;@04252
	push	si	;@04254
	push	es	;@04255
	push	bp	;@04256
	mov	ax, word ptr ds:[LOCAL_SCOPE_PROC]	;@04257
	call	far ptr HANDLE_ADDRESS	;@0425A
	call	SYMBOL_SEGMENT	;@0425F
	cmp	ax, word ptr ds:[CURRENT_SEGMENT]	;@04262
	je	@@1	;@04266
	call	far ptr HANDLE_ADDRESS	;@04268
	push	es	;@0426D
	push	bp	;@0426E
	call	SEGMENT_AND_GROUP	;@0426F
	pop	bp	;@04272
	pop	es	;@04273
	push	ax	;@04274
	call	SEGMENT_LOCATION	;@04275
	mov	bx, ax	;@04278
	pop	ax	;@0427A
	jmp	short @@2	;@0427B
@@1:	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@0427D
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@04281
@@2:	call	far ptr DEBUG_ENTRY_END_SCOPE	;@04285
	pop	bp	;@0428A
	pop	es	;@0428B
	pop	si	;@0428C
@@3:	mov	word ptr ds:[LOCAL_SCOPE_PROC], 0	;@0428D
	ret	;@04293

; NOTE_PROC_LABEL: a procedure's label: listed, its type (with its frame) and location, then
; NOTE_LABEL_DEFINED.
NOTE_PROC_LABEL:	test	byte ptr ds:[PASS_FLAGS], 10h	;@04294
	je	@@1	;@04299
	call	LIST_LINE_LOCATION	;@0429B
@@1:	test	byte ptr ds:[PASS_FLAGS], 3	;@0429E
	jne	@@2	;@042A3
	mov	ax, word ptr ds:[CURRENT_PROC]	;@042A5
	and	ax, ax	;@042A8
	je	@@2	;@042AA
	call	far ptr HANDLE_ADDRESS	;@042AC
	call	SYMBOL_KIND	;@042B1
	mov	bl, al	;@042B4
	mov	ax, di	;@042B6
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 10h	;@042B8
	jne	@@3	;@042BD
	jmp	short @@4	;@042BF
@@2:	ret	;@042C1
@@3:	mov	cx, word ptr ds:[PROC_ARG_SIZE]	;@042C2
	or	cx, word ptr ds:[PROC_ARG_SIZE+2]	;@042C6
	or	cx, word ptr ds:[PROC_LOCAL_SIZE]	;@042CA
	or	cx, word ptr ds:[PROC_LOCAL_SIZE+2]	;@042CE
	je	@@4	;@042D2
	call	DEBUG_TYPE_FAR	;@042D4
	jmp	short @@5	;@042D7
@@4:	call	DEBUG_TYPE_2	;@042D9
@@5:	push	bx	;@042DC
	push	bp	;@042DD
	call	LABEL_LOCATION	;@042DE
	pop	bp	;@042E1
	pop	bx	;@042E2
	jmp	NOTE_LABEL_DEFINED	;@042E3

; NOTE_MODULE: see the comment at NOTE_DEPENDENCY, above.
NOTE_MODULE:	test	byte ptr ds:[PASS_FLAGS], 1	;@042E6
	jne	@@1	;@042EB
	push	si	;@042ED
	call	far ptr SMALL_ADDRESS_HANDLE	;@042EE
	call	far ptr NEW_OBJ_MODULE	;@042F3
	pop	si	;@042F8
@@1:	ret	;@042F9

; SET_LOCATION: ORG: move the location counter to DX:AX ("Location counter overflow" past 64K in
; a 16-bit segment).
SET_LOCATION:	mov	cx, word ptr ds:[CURRENT_DATA_LIST]	;@042FA
	jcxz	@@4	;@042FE
	test	byte ptr ds:[PASS_FLAGS], 1	;@04300
	jne	@@1	;@04305
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@04307
	jne	@@1	;@0430C
	push	si	;@0430E
	push	ax	;@0430F
	push	dx	;@04310
	mov	bx, ax	;@04311
	mov	ax, cx	;@04313
	call	far ptr SEGMENT_ORG_ENTRY	;@04315
	pop	dx	;@0431A
	pop	ax	;@0431B
	pop	si	;@0431C
	test	byte ptr ds:[PASS_FLAGS], 0Ah	;@0431D
	jne	@@1	;@04322
	or	byte ptr ds:[LINE_STATUS_FLAGS], 9	;@04324
@@1:	push	si	;@04329
	mov	si, word ptr ds:[LOCATION_COUNTER]	;@0432A
	mov	di, word ptr ds:[LOCATION_COUNTER+2]	;@0432E
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@04332
	mov	word ptr ds:[LOCATION_COUNTER+2], dx	;@04335
	and	dx, dx	;@04339
	je	@@2	;@0433B
	mov	bx, ax	;@0433D
	call	SEGMENT_IS_32	;@0433F
	mov	ax, bx	;@04342
	jne	@@2	;@04344
	push	dx	;@04346
	mov	cx, 5Eh	;@04347
	call	ERROR_REPORT	;@0434A
	pop	dx	;@0434D
@@2:	test	byte ptr ds:[PASS_FLAGS], 1	;@0434E
	jne	@@3	;@04353
	mov	bx, ax	;@04355
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@04357
	call	far ptr SEGMENT_MOVE_TO	;@0435A
@@3:	pop	si	;@0435F
	ret	;@04360
@@4:	test	word ptr ds:[MODE_FLAGS], 1000h	;@04361
	jne	@@5	;@04367
	ret	;@04369
@@5:	mov	cx, 30h	;@0436A
	jmp	ERROR_REPORT	;@0436D
; SWITCH_SEGMENT: make AX the current segment, nested in the old one: the old one's location saved
; (SEGMENT_SAVE_LOCATION) and the old segment pushed on SEGMENT_STACK for CLOSE_SEGMENT; the new
; one's location and data list (CURRENT_DATA_LIST) taken; listed in the listing pass.
SWITCH_SEGMENT:	mov	bx, ax	;@04370
	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@04372
	jcxz	@@1	;@04376
	mov	ax, cx	;@04378
	call	far ptr HANDLE_ADDRESS	;@0437A
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0437F
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@04382
	call	SEGMENT_SAVE_LOCATION	;@04386
	mov	ax, 1	;@04389
	mov	cx, ax	;@0438C
	call	far ptr ALLOC_BLOCK	;@0438E
	call	far ptr HANDLE_ADDRESS	;@04393
	mov	cx, word ptr ds:[SEGMENT_STACK]	;@04398
	mov	word ptr es:[bp+GSAVE_NEXT], cx	;@0439C
	mov	word ptr ds:[SEGMENT_STACK], ax	;@043A0
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@043A3
	mov	word ptr es:[bp+GSAVE_SEG], ax	;@043A6
@@1:	mov	word ptr ds:[CURRENT_SEGMENT], bx	;@043AA
	mov	ax, bx	;@043AE
	call	far ptr HANDLE_ADDRESS	;@043B0
	call	SEGMENT_LOCATION	;@043B5
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@043B8
	mov	word ptr ds:[LOCATION_COUNTER+2], dx	;@043BB
	call	SEGMENT_AND_GROUP	;@043BF
	mov	word ptr ds:[CURRENT_DATA_LIST], ax	;@043C2
	test	byte ptr ds:[PASS_FLAGS], 10h	;@043C5
	jne	SWITCH_SEGMENT_TO_LIST_LINE_LOCATION	;@043CA
	ret	;@043CC
; SWITCH_SEGMENT_TO_LIST_LINE_LOCATION: go on at LIST_LINE_LOCATION: a jump island placed after
; SWITCH_SEGMENT.
SWITCH_SEGMENT_TO_LIST_LINE_LOCATION	label	near
@@2:	jmp	LIST_LINE_LOCATION	;@043CD

; CLOSE_SEGMENT: end the current segment: its location saved, the enclosing one restored.
CLOSE_SEGMENT:	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@043D0
	jcxz	@@1	;@043D4
	jmp	short @@2	;@043D6
@@1:	db	0E9h	; jmp near ptr @@5: a forward jump TASM would make short (EBh, nop), the displacement an expression	;@043D8
	dw	@@5-($+2)
@@2:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@043DB
	call	far ptr HANDLE_ADDRESS	;@043DE
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@043E3
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@043E6
	call	SEGMENT_SAVE_LOCATION	;@043EA
	test	byte ptr ds:[PASS_FLAGS], 10h	;@043ED
	je	@@3	;@043F2
	call	LIST_LINE_LOCATION	;@043F4
@@3:	mov	cx, word ptr ds:[CURRENT_DATA_LIST]	;@043F7
	jcxz	@@7	;@043FB
	test	byte ptr ds:[PASS_FLAGS], 1	;@043FD
	jne	@@4	;@04402
	push	si	;@04404
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@04405
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@04409
	mov	ax, cx	;@0440D
	mov	si, bx	;@0440F
	mov	di, dx	;@04411
	call	far ptr SEGMENT_MOVE_TO	;@04413
	pop	si	;@04418
@@4:	mov	cx, word ptr ds:[SEGMENT_STACK]	;@04419
	jcxz	@@6	;@0441D
	mov	ax, cx	;@0441F
	call	far ptr HANDLE_ADDRESS	;@04421
	mov	ax, word ptr es:[bp+GSAVE_NEXT]	;@04426
	mov	word ptr ds:[SEGMENT_STACK], ax	;@0442A
	mov	ax, word ptr es:[bp+GSAVE_SEG]	;@0442D
	mov	word ptr ds:[CURRENT_SEGMENT], ax	;@04431
	mov	ax, cx	;@04434
	mov	dx, 1	;@04436
	call	far ptr FREE_BLOCK	;@04439
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0443E
	call	far ptr HANDLE_ADDRESS	;@04441
	call	SEGMENT_LOCATION	;@04446
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@04449
	mov	word ptr ds:[LOCATION_COUNTER+2], dx	;@0444C
	call	SEGMENT_AND_GROUP	;@04450
	mov	word ptr ds:[CURRENT_DATA_LIST], ax	;@04453
@@5:	ret	;@04456
@@6:	mov	ax, cx	;@04457
	mov	word ptr ds:[CURRENT_DATA_LIST], ax	;@04459
	mov	word ptr ds:[CURRENT_SEGMENT], ax	;@0445C
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@0445F
	mov	word ptr ds:[LOCATION_COUNTER+2], ax	;@04462
	ret	;@04465
@@7:	mov	cx, 30h	;@04466
	jmp	ERROR_REPORT	;@04469

; EMIT_OVERRIDE_BYTE, EMIT_PREFIX_BYTE, EMIT_SIZE_PREFIX_BYTE: EMIT_BYTE for a prefix byte AL,
; listed in the listing pass with its own mark (fixup mark cleared): a segment override followed
; by ":" (LIST_SEGMENT_PREFIX), an instruction prefix (ENC_PREFIX) by ">" (LIST_REP_PREFIX), an
; operand- or address-size prefix (66h, 67h) by "|" (LIST_SIZE_PREFIX). (formerly EMIT_BYTE_2,
; EMIT_PREFIX_BYTE, EMIT_SIZE_PREFIX_BYTE).
EMIT_OVERRIDE_BYTE:	mov	bx, word ptr ds:[EMITTED_COUNT]	;@0446C
	mov	byte ptr [bx+EMITTED_BYTES], al	;@04470
	inc	word ptr ds:[EMITTED_COUNT]	;@04474
	test	byte ptr ds:[PASS_FLAGS], 10h	;@04478
	jne	@@1	;@0447D
	ret	;@0447F
@@1:	push	es	;@04480
	push	bp	;@04481
	push	si	;@04482
	push	cx	;@04483
	mov	al, byte ptr [bx+EMITTED_BYTES]	;@04484
	mov	byte ptr ds:[LIST_FIXUP_MARK], 0	;@04488
	call	far ptr LIST_SEGMENT_PREFIX	;@0448D
	pop	cx	;@04492
	pop	si	;@04493
	pop	bp	;@04494
	pop	es	;@04495
	ret	;@04496
EMIT_PREFIX_BYTE:	mov	bx, word ptr ds:[EMITTED_COUNT]	;@04497
	mov	byte ptr [bx+EMITTED_BYTES], al	;@0449B
	inc	word ptr ds:[EMITTED_COUNT]	;@0449F
	test	byte ptr ds:[PASS_FLAGS], 10h	;@044A3
	jne	@@1	;@044A8
	ret	;@044AA
@@1:	push	es	;@044AB
	push	bp	;@044AC
	push	si	;@044AD
	push	cx	;@044AE
	mov	al, byte ptr [bx+EMITTED_BYTES]	;@044AF
	mov	byte ptr ds:[LIST_FIXUP_MARK], 0	;@044B3
	call	far ptr LIST_REP_PREFIX	;@044B8
	pop	cx	;@044BD
	pop	si	;@044BE
	pop	bp	;@044BF
	pop	es	;@044C0
	ret	;@044C1
; EMIT_SIZE_PREFIX_BYTE: EMIT_PREFIX_BYTE for a prefix byte: AL added to the line's code bytes,
; listed with "|".
EMIT_SIZE_PREFIX_BYTE:	mov	bx, word ptr ds:[EMITTED_COUNT]	;@044C2
	mov	byte ptr [bx+EMITTED_BYTES], al	;@044C6
	inc	word ptr ds:[EMITTED_COUNT]	;@044CA
	test	byte ptr ds:[PASS_FLAGS], 10h	;@044CE
	jne	@@1	;@044D3
	ret	;@044D5
@@1:	push	es	;@044D6
	push	bp	;@044D7
	push	si	;@044D8
	push	cx	;@044D9
	mov	al, byte ptr [bx+EMITTED_BYTES]	;@044DA
	mov	byte ptr ds:[LIST_FIXUP_MARK], 0	;@044DE
	call	far ptr LIST_SIZE_PREFIX	;@044E3
	pop	cx	;@044E8
	pop	si	;@044E9
	pop	bp	;@044EA
	pop	es	;@044EB
	ret	;@044EC
	even	;@044ED

; EMIT_BYTE: add AL to the current line's code bytes (EMITTED_BYTES on, [EMITTED_COUNT] of them), listing it
; when the listing wants code.
EMIT_BYTE:	mov	bx, word ptr ds:[EMITTED_COUNT]	;@044EE
	mov	byte ptr [bx+EMITTED_BYTES], al	;@044F2
	inc	word ptr ds:[EMITTED_COUNT]	;@044F6
	test	byte ptr ds:[PASS_FLAGS], 10h	;@044FA
	jne	@@1	;@044FF
	ret	;@04501
@@1:	push	ax	;@04502
	mov	ax, 1	;@04503
	call	LIST_EMITTED	;@04506
	pop	ax	;@04509
	ret	;@0450A
	even	;@0450B

; EMIT_WORD, EMIT_DWORD, EMIT_3WORDS, EMIT_BYTES: add AX (and CX, DI) or the CX bytes at BX to
; the line's code bytes, listing them when the listing wants code.
EMIT_WORD:	mov	bx, word ptr ds:[EMITTED_COUNT]	;@0450C
	mov	word ptr [bx+EMITTED_BYTES], ax	;@04510
	add	word ptr ds:[EMITTED_COUNT], 2	;@04514
	test	byte ptr ds:[PASS_FLAGS], 10h	;@04519
	jne	@@1	;@0451E
	ret	;@04520
@@1:	mov	ax, 2	;@04521
	jmp	LIST_EMITTED	;@04524
	even	;@04527
EMIT_DWORD:	mov	bx, word ptr ds:[EMITTED_COUNT]	;@04528
	mov	word ptr [bx+EMITTED_BYTES], ax	;@0452C
	mov	word ptr [bx+EMITTED_BYTES+2], cx	;@04530
	add	word ptr ds:[EMITTED_COUNT], 4	;@04534
	test	byte ptr ds:[PASS_FLAGS], 10h	;@04539
	jne	@@1	;@0453E
	ret	;@04540
@@1:	mov	ax, 4	;@04541
	jmp	LIST_EMITTED	;@04544
EMIT_3WORDS:	mov	bx, word ptr ds:[EMITTED_COUNT]	;@04547
	mov	word ptr [bx+EMITTED_BYTES], ax	;@0454B
	mov	word ptr [bx+EMITTED_BYTES+2], cx	;@0454F
	mov	word ptr [bx+EMITTED_BYTES+4], di	;@04553
	add	word ptr ds:[EMITTED_COUNT], 6	;@04557
	test	byte ptr ds:[PASS_FLAGS], 10h	;@0455C
	jne	@@1	;@04561
	ret	;@04563
@@1:	mov	ax, 6	;@04564
	jmp	LIST_EMITTED	;@04567
EMIT_BYTES:	push	es	;@0456A
	push	ss	;@0456B
	pop	es	;@0456C
	mov	di, EMITTED_BYTES	;@0456D
	add	di, word ptr ds:[EMITTED_COUNT]	;@04570
	add	word ptr ds:[EMITTED_COUNT], cx	;@04574
	mov	ax, cx	;@04578
	push	si	;@0457A
	mov	si, bx	;@0457B
	rep movsb	;@0457D
	pop	si	;@0457F
	pop	es	;@04580
	test	byte ptr ds:[PASS_FLAGS], 10h	;@04581
	jne	@@1	;@04586
	ret	;@04588
@@1:	mov	bx, di	;@04589
	sub	bx, ax	;@0458B
	jmp	LIST_CODE_BYTES	;@0458D

; EMIT_LONG_VALUE: BX:AX as a CX-byte value (CX at least 4), the bytes past the fourth filled with
; DH.
EMIT_LONG_VALUE:	push	es	;@04590
	push	ss	;@04591
	pop	es	;@04592
	mov	di, EMITTED_BYTES	;@04593
	add	di, word ptr ds:[EMITTED_COUNT]	;@04596
	add	word ptr ds:[EMITTED_COUNT], cx	;@0459A
	mov	word ptr [di], ax	;@0459E
	mov	word ptr [di+2], bx	;@045A0
	mov	dx, cx	;@045A3
	add	di, 4	;@045A5
	sub	cx, 4	;@045A8
	je	@@2	;@045AB
	mov	al, dh	;@045AD
@@1:	stosb	;@045AF
	loop	@@1	;@045B0
@@2:	pop	es	;@045B2
	test	byte ptr ds:[PASS_FLAGS], 10h	;@045B3
	jne	@@3	;@045B8
	ret	;@045BA
@@3:	mov	ax, dx	;@045BB
	mov	bx, di	;@045BD
	sub	bx, ax	;@045BF
	jmp	LIST_CODE_BYTES	;@045C1

; EMIT_FILL_BYTES (a name of ours): CX copies of AL emitted, listed in the listing pass through
; LIST_EMITTED_BYTES. Dead code (from 045C4h to 045E8h): nothing calls it or jumps to it, and the
; jmp above ends EMIT_LONG_VALUE.
EMIT_FILL_BYTES:	push	es	;@045C4
	push	ss	;@045C5
	pop	es	;@045C6
	mov	di, EMITTED_BYTES	;@045C7
	add	di, word ptr ds:[EMITTED_COUNT]	;@045CA
	add	word ptr ds:[EMITTED_COUNT], cx	;@045CE
	mov	dx, cx	;@045D2
@@4:	stosb	;@045D4
	loop	@@4	;@045D5
	pop	es	;@045D7
	test	byte ptr ds:[PASS_FLAGS], 10h	;@045D8
	jne	@@5	;@045DD
	ret	;@045DF
@@5:	mov	ax, dx	;@045E0

; LIST_EMITTED_BYTES (reached only from the dead EMIT_FILL_BYTES): the AX bytes just stored,
; ending at DI, listed (LIST_CODE_BYTES).
LIST_EMITTED_BYTES:	mov	bx, di	;@045E2
	sub	bx, ax	;@045E4
	jmp	short LIST_CODE_BYTES	;@045E6

; RESERVE_BYTES: AX bytes of no value ("?") at the location counter: listed as "??" in the listing
; pass (LIST_RESERVED_BYTES), a reserve entry in the data stream (RESERVE_ENTRY; not in the
; listing-only pass), and the location moved on (WARN_LOCATION_OVERFLOW past 64K in a 16-bit
; segment or past 4G, when that warning is on); error 30h with no data list (outside a segment).
RESERVE_BYTES:	mov	cx, ax	;@045E8
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@045EA
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@045EE
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@045F2
	and	ax, ax	;@045F5
	jne	@@1	;@045F7
	mov	cx, 30h	;@045F9
	jmp	ERROR_REPORT	;@045FC
@@1:	push	cx	;@045FF
	push	si	;@04600
	test	byte ptr ds:[PASS_FLAGS], 10h	;@04601
	je	@@2	;@04606
	push	ax	;@04608
	push	bx	;@04609
	push	cx	;@0460A
	push	dx	;@0460B
	call	far ptr LIST_RESERVED_BYTES	;@0460C
	call	LIST_LINE_LOCATION	;@04611
	pop	dx	;@04614
	pop	cx	;@04615
	pop	bx	;@04616
	pop	ax	;@04617
	test	byte ptr ds:[PASS_FLAGS], 1	;@04618
	jne	@@3	;@0461D
@@2:	call	far ptr RESERVE_ENTRY	;@0461F
@@3:	pop	si	;@04624
	pop	cx	;@04625
	add	word ptr ds:[LOCATION_COUNTER], cx	;@04626
	jb	@@5	;@0462A
@@4:	ret	;@0462C
@@5:	inc	word ptr ds:[LOCATION_COUNTER+2]	;@0462D
	je	@@6	;@04631
	call	SEGMENT_IS_32	;@04633
	jne	@@4	;@04636
@@6:	jmp	short WARN_LOCATION_OVERFLOW	;@04638

; LIST_LINE_LOCATION: the location counter (four or eight digits) into the listing line.
LIST_LINE_LOCATION:	call	SEGMENT_IS_32	;@0463A
	mov	cx, 2	;@0463D
	je	@@1	;@04640
	shl	cx, 1	;@04642
@@1:	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@04644
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@04647
	push	si	;@0464B
	call	far ptr LIST_LOCATION	;@0464C
	mov	byte ptr ds:[LOCATION_LISTED], 0FFh	;@04651
	pop	si	;@04656
	ret	;@04657

; LIST_EMITTED, LIST_CODE_BYTES: AX of the line's code bytes from BX into the listing's code
; field (with the mark of [LIST_FIXUP_MARK]).
LIST_EMITTED:	add	bx, EMITTED_BYTES	;@04658
LIST_CODE_BYTES:	push	es	;@0465C
	push	bp	;@0465D
	push	si	;@0465E
	push	cx	;@0465F
	mov	cx, ax	;@04660
	mov	si, bx	;@04662
	mov	dl, byte ptr ds:[LIST_FIXUP_MARK]	;@04664
	mov	byte ptr ds:[LIST_FIXUP_MARK], 0	;@04668
	call	far ptr LIST_HEX_WITH_SUFFIX	;@0466D
	pop	cx	;@04672
	pop	si	;@04673
	pop	bp	;@04674
	pop	es	;@04675
	ret	;@04676

; SEGMENT_IS_32: zero flag clear when the current segment is a USE32 one (SEGMENT_USE32_FLAG);
; also clear inside a structure definition and when no segment is open, which so count as 32-bit
; (no 64K overflow, eight-digit listing location).
SEGMENT_IS_32:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@04677
	jne	@@2	;@0467C
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0467E
	and	ax, ax	;@04681
	je	@@1	;@04683
	jmp	SEGMENT_USE32_FLAG	;@04685
@@1:	xor	al, al	;@04688
	dec	al	;@0468A
@@2:	ret	;@0468C

; WARN_LOCATION_OVERFLOW: "Location counter overflow", when that warning is on.
WARN_LOCATION_OVERFLOW:	test	word ptr ds:[WARNING_FLAGS], 800h	;@0468D
	je	@@1	;@04693
	mov	cx, 805Eh	;@04695
	jmp	ERROR_REPORT	;@04698
@@1:	ret	;@0469B

; PASS_LIST_INIT, RECLAIM_PASS_BLOCK, PASS_NOTE_LINE, PASS_REPLAY_LIST, PASS_RUN, PASS_RUN_2,
; PASS_RESTORE_STATE, PASS_COMPARE_LOCATION, PASS_START, PASS_ENTRY_LOCATION, PASS_ENTRY_STATE,
; PASS_ENTRY_ALLOC, PASS_SAME_STATE, PASS_ENTRY_TAKE: the multi-pass (/m) machinery: the list at
; [PASS_LIST_HEAD] of source places and their location counters and states, noted in one pass and played
; back in the next (each entry through the routine [PASS_LINE_ROUTINE]); a location that differs from the
; last pass's is reported ("Instruction can be compacted with override" and the like).
PASS_LIST_INIT:	xor	ax, ax	;@0469C
	mov	word ptr ds:[PASS_LIST_HEAD], ax	;@0469E
	mov	word ptr ds:[PASS_TAIL_LINK], PASS_LIST_HEAD	;@046A1
	mov	word ptr ds:[PASS_TAIL_LINK+2], ds	;@046A7
	mov	word ptr ds:[PASS_LAST_STATE_ENTRY], ax	;@046AB
	mov	word ptr ds:[PASS_BLOCK_PARAS_LEFT], ax	;@046AE
	ret	;@046B1
RECLAIM_PASS_BLOCK:	mov	dx, word ptr ds:[PASS_BLOCK_PARAS_LEFT]	;@046B2
	and	dx, dx	;@046B6
	je	@@1	;@046B8
	mov	word ptr ds:[PASS_BLOCK_PARAS_LEFT], 0	;@046BA
	mov	ax, word ptr ds:[PASS_BLOCK_NEXT]	;@046C0
	call	far ptr FREE_BLOCK	;@046C3
	clc	;@046C8
	ret	;@046C9
@@1:	stc	;@046CA
	ret	;@046CB
PASS_NOTE_LINE:	call	PASS_SAME_STATE	;@046CC
	jb	@@1	;@046CF
	call	PASS_ENTRY_LOCATION	;@046D1
	jmp	short @@2	;@046D4
@@1:	call	PASS_ENTRY_STATE	;@046D6
@@2:	mov	ax, bp	;@046D9
	add	ax, 0	;@046DB
	mov	word ptr ds:[PASS_TAIL_LINK], ax	;@046DE
	mov	word ptr ds:[PASS_TAIL_LINK+2], es	;@046E1
	ret	;@046E5
PASS_REPLAY_LIST:	cmp	word ptr ds:[PASS_LIST_HEAD], 0	;@046E6
	je	@@2	;@046EB
	mov	word ptr ds:[PASS_LINE_ROUTINE], si	;@046ED
	mov	word ptr ds:[PASS_STOP_ROUTINE], offset PASS_REPLAY_STOP	;@046F1
	call	PASS_START	;@046F7
	mov	cx, word ptr ds:[PASS_LIST_HEAD]	;@046FA
@@1:	jcxz	@@2	;@046FE
	mov	ax, cx	;@04700
	call	far ptr HANDLE_ADDRESS	;@04702
	call	PASS_RESTORE_STATE	;@04707
	push	es	;@0470A
	push	bp	;@0470B
	mov	cx, word ptr es:[bp+PE_TEXT_LEN]	;@0470C
	mov	dl, ch	;@04710
	and	cx, 1FFFh	;@04712
	and	dl, 40h	;@04716
	mov	ax, word ptr es:[bp+PE_TEXT]	;@04719
	call	RESTORE_LINE_TEXT	;@0471D
	mov	si, bx	;@04720
	call	word ptr ds:[PASS_LINE_ROUTINE]	;@04722
	pop	bp	;@04726
	pop	es	;@04727
	call	PASS_COMPARE_LOCATION	;@04728
	mov	cx, word ptr es:[bp+PE_NEXT]	;@0472B
	jmp	@@1	;@0472F
PASS_REPLAY_STOP	label	near	; PASS_REPLAY_LIST's PASS_STOP_ROUTINE: a plain return
@@2:	ret	;@04731
PASS_RUN:	mov	word ptr ds:[PASS_LINE_ROUTINE], si	;@04732
	mov	word ptr ds:[PASS_STOP_ROUTINE], di	;@04736
	xor	ax, ax	;@0473A
	mov	cx, ax	;@0473C
	mov	di, ax	;@0473E
	call	far ptr FAR_SET_SOURCE	;@04740
	call	PASS_START	;@04745
	xor	ax, ax	;@04748
	mov	word ptr ds:[PASS_LAST_STATE_ENTRY], ax	;@0474A
	mov	word ptr ds:[PASS_TAIL_LINK], PASS_LIST_HEAD	;@0474D
	mov	word ptr ds:[PASS_TAIL_LINK+2], ds	;@04753
@@1:	call	READ_SOURCE_LINE	;@04757
@@2:	les	bx, dword ptr ds:[PASS_TAIL_LINK]	;@0475A
	mov	cx, word ptr es:[bx]	;@0475E
	jcxz	@@3	;@04761
	mov	ax, cx	;@04763
	call	far ptr HANDLE_ADDRESS	;@04765
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@0476A
	mov	dx, word ptr ds:[LINE_SOURCE]	;@0476D
	test	byte ptr es:[bp+PE_FLAGS], 80h	;@04771
	je	@@8	;@04776
	mov	cx, word ptr es:[bp+PE_LINE]	;@04778
	mov	di, word ptr ds:[PASS_STATE_LINE]	;@0477C
	call	far ptr COMPARE_SOURCE_POSITIONS	;@04780
	je	@@10	;@04785
	jb	@@3	;@04787
	mov	dx, 1	;@04789
	jmp	short @@9	;@0478C
@@3:	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0	;@0478E
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@04793
	mov	word ptr ds:[LINE_START_LOCATION], ax	;@04796
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@04799
	mov	word ptr ds:[LINE_START_LOCATION+2], ax	;@0479C
	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]	;@0479F
	mov	word ptr ds:[LINE_START_ANON_LABEL], ax	;@047A2
	call	word ptr ds:[PASS_LINE_ROUTINE]	;@047A5
	test	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@047A9
	je	@@6	;@047AE
	call	PASS_SAME_STATE	;@047B0
	jb	@@4	;@047B3
	call	PASS_ENTRY_LOCATION	;@047B5
	jmp	short @@5	;@047B8
@@4:	call	PASS_ENTRY_STATE	;@047BA
@@5:	mov	ax, bp	;@047BD
	add	ax, 0	;@047BF
	mov	word ptr ds:[PASS_TAIL_LINK], ax	;@047C2
	mov	word ptr ds:[PASS_TAIL_LINK+2], es	;@047C5
@@6:	call	word ptr ds:[PASS_STOP_ROUTINE]	;@047C9
	je	@@1	;@047CD
@@7:	jmp	CHECK_OPEN_BLOCKS	;@047CF
@@8:	mov	cx, word ptr es:[bp+PE_LINE]	;@047D2
	mov	di, word ptr es:[bp+PE_SOURCE]	;@047D6
	mov	word ptr ds:[PASS_STATE_LINE], di	;@047DA
	call	far ptr COMPARE_SOURCE_POSITIONS	;@047DE
	je	@@10	;@047E3
	jb	@@3	;@047E5
	mov	dx, 2	;@047E7
@@9:	call	PASS_ENTRY_TAKE	;@047EA
	jmp	@@2	;@047ED
@@10:	mov	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@047F0
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@047F5
	mov	word ptr ds:[LINE_START_LOCATION], ax	;@047F8
	push	ax	;@047FB
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@047FC
	mov	word ptr ds:[LINE_START_LOCATION+2], ax	;@047FF
	push	ax	;@04802
	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]	;@04803
	mov	word ptr ds:[LINE_START_ANON_LABEL], ax	;@04806
	push	es	;@04809
	push	bp	;@0480A
	call	word ptr ds:[PASS_LINE_ROUTINE]	;@0480B
	pop	bp	;@0480F
	pop	es	;@04810
	test	byte ptr es:[bp+PE_FLAGS], 20h	;@04811
	jne	@@12	;@04816
	pop	word ptr ds:[LOCATION_COUNTER+2]	;@04818
	pop	word ptr ds:[LOCATION_COUNTER]	;@0481C
	test	byte ptr es:[bp+PE_FLAGS], 80h	;@04820
	je	@@14	;@04825
	mov	ax, word ptr es:[bp+PE_LENGTH]	;@04827
	add	word ptr ds:[LOCATION_COUNTER], ax	;@0482B
	adc	word ptr ds:[LOCATION_COUNTER+2], 0	;@0482F
@@11:	push	es	;@04834
	push	bp	;@04835
	call	PASS_SAME_STATE	;@04836
	pop	bp	;@04839
	pop	es	;@0483A
	jb	@@13	;@0483B
	mov	word ptr es:[bp+PE_LENGTH], dx	;@0483D
	mov	ax, word ptr ds:[LINE_START_LOCATION]	;@04841
	mov	word ptr es:[bp+PE_LOC], ax	;@04844
	mov	ax, word ptr ds:[LINE_START_LOCATION+2]	;@04848
	mov	word ptr es:[bp+PE_LOC+2], ax	;@0484B
	mov	ax, word ptr ds:[LOCAL_SCOPE_PROC]	;@0484F
	mov	word ptr es:[bp+PE_SCOPE], ax	;@04852
	jmp	short @@16	;@04856
@@12:	pop	ax	;@04858
	pop	ax	;@04859
	test	byte ptr es:[bp+PE_FLAGS], 80h	;@0485A
	jne	@@11	;@0485F
	jmp	short @@15	;@04861
@@13:	call	PASS_ENTRY_TAKE	;@04863
	call	PASS_ENTRY_STATE	;@04866
	jmp	short @@16	;@04869
@@14:	mov	ax, word ptr es:[bp+PE_LOC]	;@0486B
	sub	ax, word ptr es:[bp+PE_START]	;@0486F
	mov	cx, word ptr es:[bp+PE_LOC+2]	;@04873
	sbb	cx, word ptr es:[bp+PE_START+2]	;@04877
	add	word ptr ds:[LOCATION_COUNTER], ax	;@0487B
	adc	word ptr ds:[LOCATION_COUNTER+2], cx	;@0487F
@@15:	mov	cx, 0Dh	;@04883
	mov	di, bp	;@04886
	add	di, 6	;@04888
	mov	si, SOURCE_LINE_NUMBER	;@0488B
	rep movsw	;@0488E
	call	far ptr ADDRESS_HANDLE	;@04890
	mov	word ptr ds:[PASS_LAST_STATE_ENTRY], ax	;@04895
@@16:	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0	;@04898
	push	es	;@0489D
	push	bp	;@0489E
	call	TRIM_DATA_AT_LOCATION	;@0489F
	call	word ptr ds:[PASS_STOP_ROUTINE]	;@048A2
	pop	bp	;@048A6
	pop	es	;@048A7
	jne	@@17	;@048A8
	mov	ax, bp	;@048AA
	add	ax, 0	;@048AC
	mov	word ptr ds:[PASS_TAIL_LINK], ax	;@048AF
	mov	word ptr ds:[PASS_TAIL_LINK+2], es	;@048B2
	jmp	@@1	;@048B6
@@17:	jmp	@@7	;@048B9

; PASS_RUN_2: see the comment at PASS_LIST_INIT, above.
PASS_RUN_2:	mov	word ptr ds:[PASS_LINE_ROUTINE], si	;@048BC
	mov	word ptr ds:[PASS_STOP_ROUTINE], di	;@048C0
	xor	ax, ax	;@048C4
	mov	cx, ax	;@048C6
	mov	di, ax	;@048C8
	call	far ptr FAR_SET_SOURCE	;@048CA
	call	PASS_START	;@048CF
	mov	ax, word ptr ds:[PASS_LIST_HEAD]	;@048D2
	mov	word ptr ds:[PASS_TAIL_LINK], ax	;@048D5
@@1:	call	READ_SOURCE_LINE	;@048D8
	mov	cx, word ptr ds:[PASS_TAIL_LINK]	;@048DB
	jcxz	@@4	;@048DF
	mov	ax, cx	;@048E1
	call	far ptr HANDLE_ADDRESS	;@048E3
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@048E8
	test	byte ptr es:[bp+PE_FLAGS], 80h	;@048EB
	je	@@2	;@048F0
	cmp	ax, word ptr es:[bp+PE_LINE]	;@048F2
	jne	@@4	;@048F6
	mov	ax, word ptr ds:[LINE_SOURCE]	;@048F8
	cmp	ax, word ptr ds:[PASS_STATE_LINE]	;@048FB
	jne	@@4	;@048FF
	jmp	short @@3	;@04901
@@2:	cmp	ax, word ptr es:[bp+PE_LINE]	;@04903
	jne	@@4	;@04907
	mov	ax, word ptr ds:[LINE_SOURCE]	;@04909
	cmp	ax, word ptr es:[bp+PE_SOURCE]	;@0490C
	jne	@@4	;@04910
	mov	word ptr ds:[PASS_STATE_LINE], ax	;@04912
@@3:	push	word ptr ds:[LOCATION_COUNTER]	;@04915
	push	word ptr ds:[LOCATION_COUNTER+2]	;@04919
	push	si	;@0491D
	call	PASS_RESTORE_STATE	;@0491E
	pop	si	;@04921
	pop	word ptr ds:[LOCATION_COUNTER+2]	;@04922
	pop	word ptr ds:[LOCATION_COUNTER]	;@04926
	push	es	;@0492A
	push	bp	;@0492B
	call	word ptr ds:[PASS_LINE_ROUTINE]	;@0492C
	pop	bp	;@04930
	pop	es	;@04931
	call	PASS_COMPARE_LOCATION	;@04932
	mov	ax, word ptr es:[bp+PE_NEXT]	;@04935
	mov	word ptr ds:[PASS_TAIL_LINK], ax	;@04939
	je	@@1	;@0493C
	jmp	short @@5	;@0493E
@@4:	call	word ptr ds:[PASS_LINE_ROUTINE]	;@04940
	call	word ptr ds:[PASS_STOP_ROUTINE]	;@04944
	je	@@1	;@04948
@@5:	jmp	CHECK_OPEN_BLOCKS	;@0494A

; PASS_RESTORE_STATE: see the comment at PASS_LIST_INIT, above.
PASS_RESTORE_STATE:	mov	bx, si	;@0494D
	test	byte ptr es:[bp+PE_FLAGS], 80h	;@0494F
	je	@@1	;@04954
	mov	ax, word ptr es:[bp+PE_SCOPE]	;@04956
	mov	word ptr ds:[LOCAL_SCOPE_PROC], ax	;@0495A
	mov	ax, word ptr es:[bp+PE_LINE]	;@0495D
	mov	word ptr ds:[SOURCE_LINE_NUMBER], ax	;@04961
	mov	ax, word ptr es:[bp+PE_LOC]	;@04964
	mov	cx, word ptr es:[bp+PE_LOC+2]	;@04968
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@0496C
	mov	word ptr ds:[LOCATION_COUNTER+2], cx	;@0496F
	mov	word ptr ds:[LINE_START_LOCATION], ax	;@04973
	mov	word ptr ds:[LINE_START_LOCATION+2], cx	;@04976
	add	ax, word ptr es:[bp+PE_LENGTH]	;@0497A
	adc	cx, 0	;@0497E
	mov	word ptr ds:[PASS_EXPECTED_LOCATION], ax	;@04981
	mov	word ptr ds:[PASS_EXPECTED_LOCATION+2], cx	;@04984
	ret	;@04988
@@1:	push	es	;@04989
	pop	ds	;@0498A
	push	ss	;@0498B
	pop	es	;@0498C
	mov	si, bp	;@0498D
	add	si, 6	;@0498F
	mov	di, SOURCE_LINE_NUMBER	;@04992
	mov	cx, 0Dh	;@04995
	rep movsw	;@04998
	push	ds	;@0499A
	push	bp	;@0499B
	push	ss	;@0499C
	pop	ds	;@0499D
	call	SELECT_DISPATCHER	;@0499E
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@049A1
	and	ax, ax	;@049A4
	je	@@2	;@049A6
	call	far ptr HANDLE_ADDRESS	;@049A8
	call	SYMBOL_OBJ_ITEM	;@049AD
@@2:	pop	bp	;@049B0
	pop	es	;@049B1
	mov	word ptr ds:[CURRENT_DATA_LIST], ax	;@049B2
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@049B5
	mov	word ptr ds:[PASS_EXPECTED_LOCATION], ax	;@049B8
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@049BB
	mov	word ptr ds:[PASS_EXPECTED_LOCATION+2], ax	;@049BE
	mov	ax, word ptr ds:[LINE_START_LOCATION]	;@049C1
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@049C4
	mov	ax, word ptr ds:[LINE_START_LOCATION+2]	;@049C7
	mov	word ptr ds:[LOCATION_COUNTER+2], ax	;@049CA
	mov	ax, word ptr ds:[LINE_START_ANON_LABEL]	;@049CD
	mov	word ptr ds:[ANON_LABEL_COUNTER], ax	;@049D0
	ret	;@049D3

; PASS_COMPARE_LOCATION: the location counter checked against PASS_EXPECTED_LOCATION. A shorter
; line: while passes remain (PASSES_LEFT) and not in a PASS_FLAGS 8 pass, its pass list entry is
; shortened and LOCATION_CHANGED set (another pass), and the line padded with NOPs; in a
; PASS_FLAGS 8 pass with passes left, nothing more when EMIT_PENDING_PROLOG says assembly stops;
; otherwise "Instruction can be compacted with override" when that warning is on, then the NOP
; padding. A longer one is set back to the expected location; while passes remain and not in a
; PASS_FLAGS 8 pass only its entry is adjusted (LOCATION_CHANGED), else "Forward reference needs
; override". Then [PASS_STOP_ROUTINE].
PASS_COMPARE_LOCATION:	mov	ax, word ptr ds:[PASS_EXPECTED_LOCATION]	;@049D4
	mov	dx, word ptr ds:[PASS_EXPECTED_LOCATION+2]	;@049D7
	mov	bx, ax	;@049DB
	mov	cx, dx	;@049DD
	sub	ax, word ptr ds:[LOCATION_COUNTER]	;@049DF
	sbb	dx, word ptr ds:[LOCATION_COUNTER+2]	;@049E3
	jb	@@6	;@049E7
	and	ax, ax	;@049E9
	je	@@5	;@049EB
	cmp	word ptr ds:[PASSES_LEFT], 0	;@049ED
	je	@@2	;@049F2
	test	byte ptr ds:[PASS_FLAGS], 8	;@049F4
	jne	@@1	;@049F9
	call	@@8	;@049FB
	jmp	short @@3	;@049FE
@@1:	push	ax	;@04A00
	call	EMIT_PENDING_PROLOG	;@04A01
	pop	ax	;@04A04
	jne	@@5	;@04A05
@@2:	test	word ptr ds:[WARNING_FLAGS], 8	;@04A07
	je	@@3	;@04A0D
	mov	cx, 805Fh	;@04A0F
	call	ERROR_REPORT	;@04A12
@@3:	mov	cx, ax	;@04A15
	push	es	;@04A17
	push	bp	;@04A18
	call	CLEAR_EMITTED	;@04A19
@@4:	mov	al, 90h	;@04A1C
	call	EMIT_BYTE	;@04A1E
	loop	@@4	;@04A21
	call	FLUSH_EMITTED	;@04A23
	pop	bp	;@04A26
	pop	es	;@04A27
@@5:	push	es	;@04A28
	push	bp	;@04A29
	call	word ptr ds:[PASS_STOP_ROUTINE]	;@04A2A
	pop	bp	;@04A2E
	pop	es	;@04A2F
	ret	;@04A30
@@6:	mov	word ptr ds:[LOCATION_COUNTER], bx	;@04A31
	mov	word ptr ds:[LOCATION_COUNTER+2], cx	;@04A35
	cmp	word ptr ds:[PASSES_LEFT], 0	;@04A39
	je	@@7	;@04A3E
	test	byte ptr ds:[PASS_FLAGS], 8	;@04A40
	jne	@@7	;@04A45
	call	@@8	;@04A47
	jmp	@@5	;@04A4A
@@7:	mov	cx, 32h	;@04A4C
	call	ERROR_REPORT	;@04A4F
	jmp	@@5	;@04A52
@@8:	mov	byte ptr ds:[LOCATION_CHANGED], 0FFh	;@04A54
	test	byte ptr es:[bp+PE_FLAGS], 80h	;@04A59
	je	@@9	;@04A5E
	sub	word ptr es:[bp+PE_LENGTH], ax	;@04A60
	ret	;@04A64
@@9:	sub	word ptr es:[bp+PE_LOC], ax	;@04A65
	sbb	word ptr es:[bp+PE_LOC+2], dx	;@04A69
	ret	;@04A6D

; PASS_START: see the comment at PASS_LIST_INIT, above.
PASS_START:	push	word ptr ds:[TITLE_LENGTH]	;@04A6E
	call	FREE_PENDING_LISTS	;@04A72
	call	PASS_STATE_INIT	;@04A75
	pop	word ptr ds:[TITLE_LENGTH]	;@04A78
	mov	ax, word ptr ds:[START_PROCESSOR_FLAGS]	;@04A7C
	mov	word ptr ds:[MODE_FLAGS], ax	;@04A7F
	call	SELECT_DISPATCHER	;@04A82
	mov	ax, word ptr ds:[START_WARNING_FLAGS]	;@04A85
	mov	word ptr ds:[WARNING_FLAGS], ax	;@04A88
	mov	ax, word ptr ds:[START_LIST_FLAGS]	;@04A8B
	mov	word ptr ds:[LISTING_FLAGS], ax	;@04A8E
	ret	;@04A91

; PASS_ENTRY_LOCATION: see the comment at PASS_LIST_INIT, above.
PASS_ENTRY_LOCATION:	mov	bp, 1	;@04A92
	push	dx	;@04A95
	call	PASS_ENTRY_ALLOC	;@04A96
	pop	dx	;@04A99
	or	byte ptr es:[bp+PE_FLAGS], 80h	;@04A9A
	mov	word ptr es:[bp+PE_LENGTH], dx	;@04A9F
	mov	ax, word ptr ds:[LINE_START_LOCATION]	;@04AA3
	mov	word ptr es:[bp+PE_LOC], ax	;@04AA6
	mov	ax, word ptr ds:[LINE_START_LOCATION+2]	;@04AAA
	mov	word ptr es:[bp+PE_LOC+2], ax	;@04AAD
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@04AB1
	mov	word ptr es:[bp+PE_LINE], ax	;@04AB4
	mov	ax, word ptr ds:[LOCAL_SCOPE_PROC]	;@04AB8
	mov	word ptr es:[bp+PE_SCOPE], ax	;@04ABB
	ret	;@04ABF

; PASS_ENTRY_STATE: see the comment at PASS_LIST_INIT, above.
PASS_ENTRY_STATE:	mov	bp, 2	;@04AC0
	call	PASS_ENTRY_ALLOC	;@04AC3
	mov	cx, 0Dh	;@04AC6
	mov	di, bp	;@04AC9
	add	di, 6	;@04ACB
	mov	si, SOURCE_LINE_NUMBER	;@04ACE
	rep movsw	;@04AD1
	call	far ptr ADDRESS_HANDLE	;@04AD3
	mov	word ptr ds:[PASS_LAST_STATE_ENTRY], ax	;@04AD8
	ret	;@04ADB

; PASS_ENTRY_ALLOC: see the comment at PASS_LIST_INIT, above.
PASS_ENTRY_ALLOC:	cmp	word ptr ds:[PASS_BLOCK_PARAS_LEFT], bp	;@04ADC
	jae	@@2	;@04AE0
	mov	dx, word ptr ds:[PASS_BLOCK_PARAS_LEFT]	;@04AE2
	and	dx, dx	;@04AE6
	je	@@1	;@04AE8
	mov	ax, word ptr ds:[PASS_BLOCK_NEXT]	;@04AEA
	call	far ptr FREE_BLOCK	;@04AED
	mov	word ptr ds:[PASS_BLOCK_PARAS_LEFT], 0	;@04AF2
@@1:	mov	cx, 100h	;@04AF8
	mov	ax, bp	;@04AFB
	call	far ptr ALLOC_BLOCK	;@04AFD
	mov	word ptr ds:[PASS_BLOCK_PARAS_LEFT], cx	;@04B02
	mov	word ptr ds:[PASS_BLOCK_NEXT], ax	;@04B06
@@2:	push	bp	;@04B09
	mov	ax, word ptr ds:[PASS_BLOCK_NEXT]	;@04B0A
	call	far ptr HANDLE_ADDRESS	;@04B0D
	mov	bx, bp	;@04B12
	pop	bp	;@04B14
	add	word ptr ds:[PASS_BLOCK_NEXT], bp	;@04B15
	sub	word ptr ds:[PASS_BLOCK_PARAS_LEFT], bp	;@04B19
	test	byte ptr ds:[LINE_STATUS_FLAGS], 2	;@04B1D
	mov	ax, 4000h	;@04B22
	jne	@@3	;@04B25
	xor	ax, ax	;@04B27
@@3:	push	ax	;@04B29
	push	es	;@04B2A
	push	bx	;@04B2B
	call	SAVE_LINE_TEXT	;@04B2C
	pop	bp	;@04B2F
	pop	es	;@04B30
	mov	word ptr es:[bp+PE_TEXT], ax	;@04B31
	pop	ax	;@04B35
	test	byte ptr ds:[LINE_STATUS_FLAGS], 8	;@04B36
	je	@@4	;@04B3B
	or	ah, 20h	;@04B3D
@@4:	or	ax, cx	;@04B40
	mov	word ptr es:[bp+PE_TEXT_LEN], ax	;@04B42
	call	far ptr ADDRESS_HANDLE	;@04B46
	push	es	;@04B4B
	les	bx, dword ptr ds:[PASS_TAIL_LINK]	;@04B4C
	xchg	word ptr es:[bx], ax	;@04B50
	pop	es	;@04B53
	mov	word ptr es:[bp+PE_NEXT], ax	;@04B54
	ret	;@04B58

; PASS_SAME_STATE: carry clear when the assembly state words at LINE_SOURCE (7 words: source
; block, mode flags, segment, local prefix, warnings, anonymous label count, radix and model) are
; the same as in the copy PASS_LAST_STATE_ENTRY holds (at +12h of that entry, left in ES:BP), and
; the line's code length (the location counter less LINE_START_LOCATION) fits in a word; DX = that
; length. Carry set (a full state entry needed) otherwise or with no state entry yet. (formerly
; PASS_SAME_LINE).
PASS_SAME_STATE:	mov	cx, word ptr ds:[PASS_LAST_STATE_ENTRY]	;@04B59
	jcxz	@@1	;@04B5D
	mov	ax, cx	;@04B5F
	call	far ptr HANDLE_ADDRESS	;@04B61
	mov	si, LINE_SOURCE	;@04B66
	mov	cx, 7	;@04B69
	mov	di, bp	;@04B6C
	add	di, 12h	;@04B6E
	repe cmpsw	;@04B71
	jne	@@1	;@04B73
	mov	dx, word ptr ds:[LOCATION_COUNTER]	;@04B75
	sub	dx, word ptr ds:[LINE_START_LOCATION]	;@04B79
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@04B7D
	sbb	ax, word ptr ds:[LINE_START_LOCATION+2]	;@04B80
	jne	@@1	;@04B84
	ret	;@04B86
@@1:	stc	;@04B87
	ret	;@04B88

; PASS_ENTRY_TAKE: see the comment at PASS_LIST_INIT, above.
PASS_ENTRY_TAKE:	mov	ax, word ptr es:[bp+PE_NEXT]	;@04B89
	push	es	;@04B8D
	push	bp	;@04B8E
	les	bx, dword ptr ds:[PASS_TAIL_LINK]	;@04B8F
	xchg	word ptr es:[bx], ax	;@04B93
	pop	bp	;@04B96
	pop	es	;@04B97
	push	ax	;@04B98
	push	dx	;@04B99
	mov	ax, word ptr es:[bp+PE_TEXT]	;@04B9A
	mov	dx, word ptr es:[bp+PE_TEXT_LEN]	;@04B9E
	and	dx, 1FFFh	;@04BA2
	call	far ptr FREE_HANDLE	;@04BA6
	pop	dx	;@04BAB
	pop	ax	;@04BAC
	call	far ptr FREE_BLOCK	;@04BAD
	ret	;@04BB2
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)	;@04BB3

; HOOK_DIVIDE, UNHOOK_DIVIDE: take over the divide-overflow interrupt (0) while assembling,
; and give it back.
HOOK_DIVIDE:	mov	ax, 3500h	;@04BB4
	int	21h	;@04BB7
	mov	word ptr ds:[OLD_DIVIDE_VECTOR], bx	;@04BB9
	mov	word ptr ds:[OLD_DIVIDE_VECTOR+2], es	;@04BBD
	push	ds	;@04BC1
	push	cs	;@04BC2
	pop	ds	;@04BC3
	mov	dx, offset DIVIDE_OVERFLOW	;@04BC4
	mov	ax, 2500h	;@04BC7
	int	21h	;@04BCA
	pop	ds	;@04BCC
	ret	;@04BCD
UNHOOK_DIVIDE:	push	ds	;@04BCE
	mov	dx, word ptr ds:[OLD_DIVIDE_VECTOR]	;@04BCF
	mov	ds, word ptr ds:[OLD_DIVIDE_VECTOR+2]	;@04BD3
	mov	ax, 2500h	;@04BD7
	int	21h	;@04BDA
	pop	ds	;@04BDC
	ret	;@04BDD

; NUMBER_VALUE_TBYTE, NUMBER_VALUE_QWORD, NUMBER_VALUE_PWORD: the number (or quoted characters) at
; ES:DI, CX long, as a 5-, 4- or 3-word value at NUMBER_BUFFER (53DEh) (DT, DQ, DF), AH its sign
; (NUMBER_NEGATIVE), BX = 53DEh: by its suffix B, Q or O, D, H, or for DT and DQ R (a hex real of
; exactly 20 or 16 digits, one more with a leading 0: CHECK_HEX_LENGTH_LONG); without a suffix a
; real when it has a "." (DT, DQ), else decimal whatever the radix (for DT a packed decimal,
; PARSE_PACKED_DECIMAL).
NUMBER_VALUE_TBYTE:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah	;@04BDE
	mov	dx, 5	;@04BE2
	mov	al, byte ptr es:[di]	;@04BE5
	cmp	al, 30h	;@04BE8
	jb	@@1	;@04BEA
	cmp	al, 3Ah	;@04BEC
	jb	@@2	;@04BEE
@@1:	call	QUOTED_VALUE_LONG	;@04BF0
	jmp	short @@10	;@04BF3
@@2:	add	di, cx	;@04BF5
	mov	al, byte ptr es:[di-1]	;@04BF7
	sub	di, cx	;@04BFB
	dec	cx	;@04BFD
	cmp	al, 42h	;@04BFE
	jne	@@3	;@04C00
	call	PARSE_BINARY_LONG	;@04C02
	jmp	short @@10	;@04C05
@@3:	cmp	al, 51h	;@04C07
	je	@@4	;@04C09
	cmp	al, 4Fh	;@04C0B
	jne	@@5	;@04C0D
@@4:	call	PARSE_OCTAL_LONG	;@04C0F
	jmp	short @@10	;@04C12
@@5:	cmp	al, 44h	;@04C14
	jne	@@6	;@04C16
	call	PARSE_DECIMAL_LONG	;@04C18
	jmp	short @@10	;@04C1B
@@6:	cmp	al, 48h	;@04C1D
	jne	@@7	;@04C1F
	call	PARSE_HEX_LONG	;@04C21
	jmp	short @@10	;@04C24
@@7:	cmp	al, 52h	;@04C26
	jne	@@8	;@04C28
	mov	bl, 14h	;@04C2A
	call	CHECK_HEX_LENGTH_LONG	;@04C2C
	jmp	short @@10	;@04C2F
@@8:	inc	cx	;@04C31
	call	FIND_DOT	;@04C32
	jne	@@9	;@04C35
	call	PARSE_REAL	;@04C37
	jmp	short @@10	;@04C3A
@@9:	call	PARSE_PACKED_DECIMAL	;@04C3C
@@10:	mov	bx, NUMBER_BUFFER	;@04C3F
	ret	;@04C42
NUMBER_VALUE_QWORD:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah	;@04C43
	mov	dx, 4	;@04C47
	mov	al, byte ptr es:[di]	;@04C4A
	cmp	al, 30h	;@04C4D
	jb	@@1	;@04C4F
	cmp	al, 3Ah	;@04C51
	jb	@@2	;@04C53
@@1:	call	QUOTED_VALUE_LONG	;@04C55
	jmp	short @@10	;@04C58
@@2:	add	di, cx	;@04C5A
	mov	al, byte ptr es:[di-1]	;@04C5C
	sub	di, cx	;@04C60
	dec	cx	;@04C62
	cmp	al, 42h	;@04C63
	jne	@@3	;@04C65
	call	PARSE_BINARY_LONG	;@04C67
	jmp	short @@10	;@04C6A
@@3:	cmp	al, 51h	;@04C6C
	je	@@4	;@04C6E
	cmp	al, 4Fh	;@04C70
	jne	@@5	;@04C72
@@4:	call	PARSE_OCTAL_LONG	;@04C74
	jmp	short @@10	;@04C77
@@5:	cmp	al, 44h	;@04C79
	jne	@@7	;@04C7B
@@6:	call	PARSE_DECIMAL_LONG	;@04C7D
	jmp	short @@10	;@04C80
@@7:	cmp	al, 48h	;@04C82
	jne	@@8	;@04C84
	call	PARSE_HEX_LONG	;@04C86
	jmp	short @@10	;@04C89
@@8:	cmp	al, 52h	;@04C8B
	jne	@@9	;@04C8D
	mov	bl, 10h	;@04C8F
	call	CHECK_HEX_LENGTH_LONG	;@04C91
	jmp	short @@10	;@04C94
@@9:	inc	cx	;@04C96
	call	FIND_DOT	;@04C97
	jne	@@6	;@04C9A
	call	REAL_TO_DOUBLE	;@04C9C
@@10:	mov	bx, NUMBER_BUFFER	;@04C9F
	ret	;@04CA2
NUMBER_VALUE_PWORD:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah	;@04CA3
	mov	dx, 3	;@04CA7
	mov	al, byte ptr es:[di]	;@04CAA
	cmp	al, 30h	;@04CAD
	jb	@@1	;@04CAF
	cmp	al, 3Ah	;@04CB1
	jb	@@2	;@04CB3
@@1:	call	QUOTED_VALUE_LONG	;@04CB5
	jmp	short @@9	;@04CB8
@@2:	add	di, cx	;@04CBA
	mov	al, byte ptr es:[di-1]	;@04CBC
	sub	di, cx	;@04CC0
	dec	cx	;@04CC2
	cmp	al, 42h	;@04CC3
	jne	@@3	;@04CC5
	call	PARSE_BINARY_LONG	;@04CC7
	jmp	short @@9	;@04CCA
@@3:	cmp	al, 51h	;@04CCC
	je	@@4	;@04CCE
	cmp	al, 4Fh	;@04CD0
	jne	@@5	;@04CD2
@@4:	call	PARSE_OCTAL_LONG	;@04CD4
	jmp	short @@9	;@04CD7
@@5:	cmp	al, 44h	;@04CD9
	jne	@@7	;@04CDB
@@6:	call	PARSE_DECIMAL_LONG	;@04CDD
	jmp	short @@9	;@04CE0
@@7:	cmp	al, 48h	;@04CE2
	jne	@@8	;@04CE4
	call	PARSE_HEX_LONG	;@04CE6
	jmp	short @@9	;@04CE9
@@8:	inc	cx	;@04CEB
	jmp	@@6	;@04CEC
@@9:	mov	bx, NUMBER_BUFFER	;@04CEE
	ret	;@04CF1

; NUMBER_VALUE_DWORD: the same as a two-word value (DD).
NUMBER_VALUE_DWORD:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah	;@04CF2
	mov	al, byte ptr es:[di]	;@04CF6
	cmp	al, 30h	;@04CF9
	jb	@@1	;@04CFB
	cmp	al, 3Ah	;@04CFD
	jb	@@2	;@04CFF
@@1:	call	QUOTED_VALUE	;@04D01
	jmp	short @@10	;@04D04
@@2:	add	di, cx	;@04D06
	mov	al, byte ptr es:[di-1]	;@04D08
	sub	di, cx	;@04D0C
	dec	cx	;@04D0E
	cmp	al, 42h	;@04D0F
	jne	@@3	;@04D11
	call	PARSE_BINARY	;@04D13
	jmp	short @@10	;@04D16
@@3:	cmp	al, 51h	;@04D18
	je	@@4	;@04D1A
	cmp	al, 4Fh	;@04D1C
	jne	@@5	;@04D1E
@@4:	call	PARSE_OCTAL	;@04D20
	jmp	short @@10	;@04D23
@@5:	cmp	al, 44h	;@04D25
	jne	@@7	;@04D27
@@6:	call	PARSE_DECIMAL	;@04D29
	jmp	short @@10	;@04D2C
@@7:	cmp	al, 48h	;@04D2E
	jne	@@8	;@04D30
	call	PARSE_HEX	;@04D32
	jmp	short @@10	;@04D35
@@8:	cmp	al, 52h	;@04D37
	jne	@@9	;@04D39
	call	CHECK_HEX_LENGTH	;@04D3B
	jmp	short @@10	;@04D3E
@@9:	inc	cx	;@04D40
	call	FIND_DOT	;@04D41
	jne	@@6	;@04D44
	call	REAL_TO_FLOAT	;@04D46
@@10:	mov	bx, NUMBER_BUFFER	;@04D49
	ret	;@04D4C

; NUMBER_VALUE_BUFFER: the number at ES:DI parsed into the buffer at NUMBER_BUFFER; BX its address.
NUMBER_VALUE_BUFFER:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah	;@04D4D
	mov	al, byte ptr es:[di]	;@04D51
	cmp	al, 30h	;@04D54
	jb	@@1	;@04D56
	cmp	al, 3Ah	;@04D58
	jb	@@2	;@04D5A
@@1:	call	QUOTED_VALUE	;@04D5C
	jmp	short @@3	;@04D5F
@@2:	call	PARSE_RADIX_SUFFIX	;@04D61
@@3:	mov	bx, NUMBER_BUFFER	;@04D64
	ret	;@04D67

; NUMBER_VALUE: the number (or quoted characters) at ES:DI, CX long, as DB bytes at 53C2h (BX =
; 53C2h), AH its sign: a number (PARSE_RADIX_SUFFIX, by its suffix or the radix) must fit a byte,
; else "Value out of range", CX = 1; quoted characters give CX = their count (one is range checked
; like a number).
NUMBER_VALUE:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah	;@04D68
	mov	al, byte ptr es:[di]	;@04D6C
	cmp	al, 30h	;@04D6F
	jb	@@1	;@04D71
	cmp	al, 3Ah	;@04D73
	jb	@@2	;@04D75
@@1:	call	QUOTED_VALUE_2	;@04D77
	cmp	cx, 1	;@04D7A
	je	@@3	;@04D7D
	jmp	short @@5	;@04D7F
@@2:	call	PARSE_RADIX_SUFFIX	;@04D81
	mov	cx, 1	;@04D84
@@3:	mov	al, byte ptr ds:[NUMBER_BUFFER+4]	;@04D87
	cbw	;@04D8A
	cmp	ax, word ptr ds:[NUMBER_BUFFER+2]	;@04D8B
	jne	@@4	;@04D8F
	cmp	al, byte ptr ds:[NUMBER_BUFFER+1]	;@04D91
	je	@@5	;@04D95
@@4:	push	cx	;@04D97
	call	NUMBER_RANGE_ERROR_2	;@04D98
	pop	cx	;@04D9B
@@5:	mov	bx, NUMBER_BUFFER	;@04D9C
	ret	;@04D9F

; APPEND_STRING: add the CX characters at ES:DI to the string being built at 54DEh (BX long so
; far); past 256 it is "String too long".
APPEND_STRING:	mov	ax, bx	;@04DA0
	add	bx, NUMBER_BUFFER+0100h	;@04DA2
	add	ax, cx	;@04DA6
	cmp	ax, 100h	;@04DA8
	jb	@@1	;@04DAB
	push	bx	;@04DAD
	mov	cx, 7Bh	;@04DAE
	call	ERROR_REPORT	;@04DB1
	pop	bx	;@04DB4
	jmp	short @@3	;@04DB5
@@1:	jcxz	@@3	;@04DB7
@@2:	mov	al, byte ptr es:[di]	;@04DB9
	mov	byte ptr [bx], al	;@04DBC
	inc	bx	;@04DBE
	inc	di	;@04DBF
	loop	@@2	;@04DC0
@@3:	mov	cx, bx	;@04DC2
	mov	bx, NUMBER_BUFFER+0100h	;@04DC4
	sub	cx, bx	;@04DC7
	ret	;@04DC9

; SIGNED_DIV: see the comment at SIGNED_MUL, below.
SIGNED_DIV:	and	bh, bh	;@04DCA
	je	@@1	;@04DCC
	not	ax	;@04DCE
	not	dx	;@04DD0
	add	ax, 1	;@04DD2
	adc	dx, 0	;@04DD5
	and	bl, bl	;@04DD8
	je	@@2	;@04DDA
	not	cx	;@04DDC
	not	di	;@04DDE
	add	cx, 1	;@04DE0
	adc	di, 0	;@04DE3
	jmp	short @@3	;@04DE6
@@1:	and	bl, bl	;@04DE8
	je	@@3	;@04DEA
	not	cx	;@04DEC
	not	di	;@04DEE
	add	cx, 1	;@04DF0
	adc	di, 0	;@04DF3
@@2:	call	@@3	;@04DF6
	push	bx	;@04DF9
	call	NEGATE_NUMBER	;@04DFA
	pop	bx	;@04DFD
	ret	;@04DFE
@@3:	call	DIVIDE_CHECKED	;@04DFF
	mov	word ptr ds:[NUMBER_BUFFER], ax	;@04E02
	xor	dx, dx	;@04E05
	mov	word ptr ds:[NUMBER_BUFFER+2], dx	;@04E07
	mov	byte ptr ds:[NUMBER_BUFFER+4], dl	;@04E0B
	mov	bx, NUMBER_BUFFER	;@04E0F
	ret	;@04E12

; SIGNED_MOD: see the comment at SIGNED_MUL, below.
SIGNED_MOD:	and	bh, bh	;@04E13
	je	@@1	;@04E15
	not	ax	;@04E17
	not	dx	;@04E19
	add	ax, 1	;@04E1B
	adc	dx, 0	;@04E1E
	and	bl, bl	;@04E21
	je	@@2	;@04E23
	not	cx	;@04E25
	not	di	;@04E27
	add	cx, 1	;@04E29
	adc	di, 0	;@04E2C
	jmp	short @@3	;@04E2F
@@1:	and	bl, bl	;@04E31
	je	@@3	;@04E33
	not	cx	;@04E35
	not	di	;@04E37
	add	cx, 1	;@04E39
	adc	di, 0	;@04E3C
@@2:	call	@@3	;@04E3F
	push	bx	;@04E42
	call	NEGATE_NUMBER	;@04E43
	pop	bx	;@04E46
	ret	;@04E47
@@3:	call	DIVIDE_CHECKED	;@04E48
	mov	ax, dx	;@04E4B
	mov	word ptr ds:[NUMBER_BUFFER], ax	;@04E4D
	xor	dx, dx	;@04E50
	mov	word ptr ds:[NUMBER_BUFFER+2], dx	;@04E52
	mov	byte ptr ds:[NUMBER_BUFFER+4], dl	;@04E56
	mov	bx, NUMBER_BUFFER	;@04E5A
	ret	;@04E5D

; SIGNED_MUL, SIGNED_DIV, SIGNED_MOD: DX:AX by DI:CX, the signs (BH, BL) taken off first and put
; back after; a 32-bit product's overflow is reported.
SIGNED_MUL:	and	bh, bh	;@04E5E
	je	@@1	;@04E60
	not	ax	;@04E62
	not	dx	;@04E64
	add	ax, 1	;@04E66
	adc	dx, 0	;@04E69
	and	bl, bl	;@04E6C
	je	@@2	;@04E6E
	not	cx	;@04E70
	not	di	;@04E72
	add	cx, 1	;@04E74
	adc	di, 0	;@04E77
	jmp	short MUL_CHECKED	;@04E7A
@@1:	and	bl, bl	;@04E7C
	je	MUL_CHECKED	;@04E7E
	not	cx	;@04E80
	not	di	;@04E82
	add	cx, 1	;@04E84
	adc	di, 0	;@04E87
@@2:	call	MUL_CHECKED	;@04E8A
	push	bx	;@04E8D
	call	NEGATE_NUMBER	;@04E8E
	pop	bx	;@04E91
	ret	;@04E92

; MUL_CHECKED: DX:AX times DI:CX into the number at NUMBER_BUFFER (53DEh; MUL_32), BX = 53DEh;
; "Value out of range" (NUMBER_RANGE_ERROR_2) past 32 bits.
MUL_CHECKED:	push	si	;@04E93
	mov	si, cx	;@04E94
	mov	bx, ax	;@04E96
	mov	cx, dx	;@04E98
	call	MUL_32	;@04E9A
	jae	@@1	;@04E9D
	call	NUMBER_RANGE_ERROR_2	;@04E9F
@@1:	mov	bx, NUMBER_BUFFER	;@04EA2
	pop	si	;@04EA5
	ret	;@04EA6

; MUL_32_RESULT: see the comment at MUL_32, below.
MUL_32_RESULT:	call	MUL_32	;@04EA7
	jb	@@1	;@04EAA
	mov	bx, word ptr ds:[NUMBER_BUFFER]	;@04EAC
	mov	cx, word ptr ds:[NUMBER_BUFFER+2]	;@04EB0
	ret	;@04EB4
@@1:	xor	bx, bx	;@04EB5
	xor	cx, cx	;@04EB7
	stc	;@04EB9
	ret	;@04EBA

; PUT_HEX_WORD: AX in four hex digits at ES:DI.
PUT_HEX_WORD:	push	ax	;@04EBB
	mov	al, ah	;@04EBC
	call	@@1	;@04EBE
	pop	ax	;@04EC1
@@1:	mov	ah, al	;@04EC2
	mov	cl, 4	;@04EC4
	shr	al, cl	;@04EC6
	call	@@2	;@04EC8
	mov	al, ah	;@04ECB
	and	al, 0Fh	;@04ECD
@@2:	cmp	al, 0Ah	;@04ECF
	jae	@@3	;@04ED1
	add	al, 30h	;@04ED3
	stosb	;@04ED5
	ret	;@04ED6
@@3:	add	al, 37h	;@04ED7
	stosb	;@04ED9
	ret	;@04EDA

; COPY_SYMBOL_NAME: copy the name of the symbol AX to ES:DI.
COPY_SYMBOL_NAME:	push	es	;@04EDB
	push	di	;@04EDC
	call	far ptr HANDLE_ADDRESS	;@04EDD
	call	SYMBOL_NAME	;@04EE2
	push	es	;@04EE5
	pop	ds	;@04EE6
	mov	si, di	;@04EE7
	pop	di	;@04EE9
	pop	es	;@04EEA
	rep movsb	;@04EEB
	push	ss	;@04EED
	pop	ds	;@04EEE
	ret	;@04EEF

; COPY_STRING_2: copy the zero-ended string at SI to DI, without the zero.
COPY_STRING_2:	lodsb	;@04EF0
	and	al, al	;@04EF1
	je	@@1	;@04EF3
	stosb	;@04EF5
	jmp	COPY_STRING_2	;@04EF6
@@1:	ret	;@04EF8

; MUL_32, MUL_32_RESULT: CX:BX times DI:SI into NUMBER_BUFFER (carry when it does not fit 32 bits).
MUL_32:	mov	ax, bx	;@04EF9
	mul	si	;@04EFB
	mov	word ptr ds:[NUMBER_BUFFER], ax	;@04EFD
	mov	word ptr ds:[NUMBER_BUFFER+2], dx	;@04F00
	mov	byte ptr ds:[NUMBER_BUFFER+4], 0	;@04F04
	jcxz	@@2	;@04F09
	and	di, di	;@04F0B
	je	@@3	;@04F0D
@@1:	stc	;@04F0F
	ret	;@04F10
@@2:	mov	ax, bx	;@04F11
	mul	di	;@04F13
	add	word ptr ds:[NUMBER_BUFFER+2], ax	;@04F15
	adc	dx, 0	;@04F19
	and	dx, dx	;@04F1C
	jne	@@1	;@04F1E
	ret	;@04F20
@@3:	mov	ax, cx	;@04F21
	mul	si	;@04F23
	add	word ptr ds:[NUMBER_BUFFER+2], ax	;@04F25
	adc	dx, 0	;@04F29
	and	dx, dx	;@04F2C
	jne	@@1	;@04F2E
	ret	;@04F30

; PARSE_RADIX_SUFFIX: a number by its last character: B binary, Q or O octal, D decimal, H hex;
; otherwise the current radix.
PARSE_RADIX_SUFFIX:	add	di, cx	;@04F31
	mov	al, byte ptr es:[di-1]	;@04F33
	sub	di, cx	;@04F37
	dec	cx	;@04F39
	cmp	al, 42h	;@04F3A
	jne	@@2	;@04F3C
@@1:	call	PARSE_BINARY	;@04F3E
	jmp	short @@10	;@04F41
@@2:	cmp	al, 51h	;@04F43
	je	@@3	;@04F45
	cmp	al, 4Fh	;@04F47
	jne	@@4	;@04F49
@@3:	call	PARSE_OCTAL	;@04F4B
	jmp	short @@10	;@04F4E
@@4:	cmp	al, 44h	;@04F50
	jne	@@6	;@04F52
@@5:	call	PARSE_DECIMAL	;@04F54
	jmp	short @@10	;@04F57
@@6:	cmp	al, 48h	;@04F59
	jne	@@8	;@04F5B
@@7:	call	PARSE_HEX	;@04F5D
	jmp	short @@10	;@04F60
@@8:	cmp	al, 52h	;@04F62
	jne	@@9	;@04F64
	call	NUMBER_ILLEGAL_2	;@04F66
	jmp	short @@10	;@04F69
@@9:	inc	cx	;@04F6B
	mov	al, byte ptr ds:[RADIX_AND_STACK_FLAGS]	;@04F6C
	and	al, 0Fh	;@04F6F
	je	@@5	;@04F71
	inc	al	;@04F73
	cmp	al, 2	;@04F75
	je	@@1	;@04F77
	cmp	al, 8	;@04F79
	je	@@3	;@04F7B
	cmp	al, 10h	;@04F7D
	je	@@7	;@04F7F
	jmp	@@5	;@04F81
@@10:	ret	;@04F83

; CHECK_HEX_LENGTH_LONG, CHECK_HEX_LENGTH: a hex real (R suffix) must have exactly BL digits (one
; more with a leading 0; CHECK_HEX_LENGTH: 8), else "Illegal number"; then parsed as hex
; (PARSE_HEX_LONG, PARSE_HEX).
CHECK_HEX_LENGTH_LONG:	mov	al, byte ptr es:[di]	;@04F84
	cmp	al, 30h	;@04F87
	jne	@@1	;@04F89
	inc	bl	;@04F8B
@@1:	cmp	cl, bl	;@04F8D
	jne	PARSE_HEX_LONG_TO_NUMBER_ILLEGAL	;@04F8F

; PARSE_HEX_LONG: see the comment at PARSE_BINARY_LONG, below.
PARSE_HEX_LONG:	mov	bx, NUMBER_BUFFER	;@04F91
	call	CLEAR_MULTIWORD	;@04F94
@@1:	mov	al, byte ptr es:[di]	;@04F97
	sub	al, 30h	;@04F9A
	jb	PARSE_HEX_LONG_TO_NUMBER_ILLEGAL	;@04F9C
	cmp	al, 0Ah	;@04F9E
	jb	@@2	;@04FA0
	add	al, 30h	;@04FA2
	sub	al, 41h	;@04FA4
	jb	PARSE_HEX_LONG_TO_NUMBER_ILLEGAL	;@04FA6
	add	al, 0Ah	;@04FA8
	cmp	al, 10h	;@04FAA
	jae	PARSE_HEX_LONG_TO_NUMBER_ILLEGAL	;@04FAC
@@2:	mov	bx, NUMBER_BUFFER	;@04FAE
	call	SHL_MULTIWORD	;@04FB1
	jb	@@3	;@04FB4
	call	SHL_MULTIWORD	;@04FB6
	jb	@@3	;@04FB9
	call	SHL_MULTIWORD	;@04FBB
	jb	@@3	;@04FBE
	call	SHL_MULTIWORD	;@04FC0
	jb	@@3	;@04FC3
	add	byte ptr ds:[NUMBER_BUFFER], al	;@04FC5
	inc	di	;@04FC9
	loop	@@1	;@04FCA
	jmp	NEGATE_MULTIWORD	;@04FCC
@@3:	jmp	NUMBER_RANGE_ERROR	;@04FCF

; PARSE_HEX_LONG_TO_NUMBER_ILLEGAL: go on at NUMBER_ILLEGAL: a jump island placed after PARSE_HEX_LONG.
PARSE_HEX_LONG_TO_NUMBER_ILLEGAL:	jmp	NUMBER_ILLEGAL	;@04FD2

; PARSE_DECIMAL_LONG: see the comment at PARSE_BINARY_LONG, below.
PARSE_DECIMAL_LONG:	mov	bx, NUMBER_BUFFER	;@04FD5
	call	CLEAR_MULTIWORD	;@04FD8
@@1:	mov	al, byte ptr es:[di]	;@04FDB
	sub	al, 30h	;@04FDE
	jb	PARSE_DECIMAL_LONG_TO_NUMBER_ILLEGAL	;@04FE0
	cmp	al, 0Ah	;@04FE2
	jae	PARSE_DECIMAL_LONG_TO_NUMBER_ILLEGAL	;@04FE4
	push	ax	;@04FE6
	mov	bx, NUMBER_BUFFER	;@04FE7
	mov	ax, OLD_DIVIDE_VECTOR+04h	;@04FEA
	call	COPY_MULTIWORD	;@04FED
	call	SHL_MULTIWORD	;@04FF0
	jb	PARSE_DECIMAL_RANGE_POP	;@04FF3
	call	SHL_MULTIWORD	;@04FF5
	jb	PARSE_DECIMAL_RANGE_POP	;@04FF8
	mov	ax, bx	;@04FFA
	mov	bx, OLD_DIVIDE_VECTOR+04h	;@04FFC
	call	ADD_MULTIWORD	;@04FFF
	jb	PARSE_DECIMAL_RANGE_POP	;@05002
	mov	bx, NUMBER_BUFFER	;@05004
	call	SHL_MULTIWORD	;@05007
	jb	PARSE_DECIMAL_RANGE_POP	;@0500A
	pop	ax	;@0500C
	mov	bx, NUMBER_BUFFER	;@0500D
	call	ADD_BYTE_MULTIWORD	;@05010
	jb	PARSE_DECIMAL_LONG_TO_NUMBER_RANGE_ERROR	;@05013
	inc	di	;@05015
	loop	@@1	;@05016

; PARSE_DECIMAL_LONG_TO_NEGATE_MULTIWORD: go on at NEGATE_MULTIWORD: a jump island placed after PARSE_DECIMAL_LONG.
PARSE_DECIMAL_LONG_TO_NEGATE_MULTIWORD:	jmp	NEGATE_MULTIWORD	;@05018

; PARSE_DECIMAL_RANGE_POP: a word popped, then "Value out of range".
PARSE_DECIMAL_RANGE_POP:	pop	ax	;@0501B

; PARSE_DECIMAL_LONG_TO_NUMBER_RANGE_ERROR: go on at NUMBER_RANGE_ERROR: a jump island placed after PARSE_DECIMAL_LONG_TO_NEGATE_MULTIWORD.
PARSE_DECIMAL_LONG_TO_NUMBER_RANGE_ERROR:	jmp	NUMBER_RANGE_ERROR	;@0501C

; PARSE_DECIMAL_LONG_TO_NUMBER_ILLEGAL: go on at NUMBER_ILLEGAL: a jump island placed after PARSE_DECIMAL_LONG_TO_NEGATE_MULTIWORD.
PARSE_DECIMAL_LONG_TO_NUMBER_ILLEGAL:	jmp	NUMBER_ILLEGAL	;@0501F

; PARSE_PACKED_DECIMAL: the CX decimal digits at ES:DI as a packed decimal (one digit per four
; bits) in the DX-word number at NUMBER_BUFFER (53DEh), for DT without a suffix; a minus sets the
; top bit (SIGN_TOP_BIT); "Illegal number" for a bad digit, "Value out of range" past its size.
; (formerly PARSE_DECIMAL_MULTIWORD).
PARSE_PACKED_DECIMAL:	mov	bx, NUMBER_BUFFER	;@05022
	call	CLEAR_MULTIWORD	;@05025
@@1:	mov	al, byte ptr es:[di]	;@05028
	sub	al, 30h	;@0502B
	jb	@@3	;@0502D
	cmp	al, 0Ah	;@0502F
	jae	@@3	;@05031
	mov	bx, NUMBER_BUFFER	;@05033
	call	SHL_MULTIWORD	;@05036
	jb	@@2	;@05039
	call	SHL_MULTIWORD	;@0503B
	jb	@@2	;@0503E
	call	SHL_MULTIWORD	;@05040
	jb	@@2	;@05043
	call	SHL_MULTIWORD	;@05045
	jb	@@2	;@05048
	add	byte ptr ds:[NUMBER_BUFFER], al	;@0504A
	inc	di	;@0504E
	loop	@@1	;@0504F
	jmp	SIGN_TOP_BIT	;@05051
@@2:	jmp	NUMBER_RANGE_ERROR	;@05054
@@3:	jmp	NUMBER_ILLEGAL	;@05057

; PARSE_OCTAL_LONG: see the comment at PARSE_BINARY_LONG, below.
PARSE_OCTAL_LONG:	mov	bx, NUMBER_BUFFER	;@0505A
	call	CLEAR_MULTIWORD	;@0505D
@@1:	mov	al, byte ptr es:[di]	;@05060
	sub	al, 30h	;@05063
	jb	@@3	;@05065
	cmp	al, 8	;@05067
	jae	@@3	;@05069
	mov	bx, NUMBER_BUFFER	;@0506B
	call	SHL_MULTIWORD	;@0506E
	jb	@@2	;@05071
	call	SHL_MULTIWORD	;@05073
	jb	@@2	;@05076
	call	SHL_MULTIWORD	;@05078
	jb	@@2	;@0507B
	add	byte ptr ds:[NUMBER_BUFFER], al	;@0507D
	inc	di	;@05081
	loop	@@1	;@05082
	jmp	NEGATE_MULTIWORD	;@05084
@@2:	jmp	NUMBER_RANGE_ERROR	;@05087
@@3:	jmp	NUMBER_ILLEGAL	;@0508A

; PARSE_BINARY_LONG, PARSE_OCTAL_LONG, PARSE_DECIMAL_LONG, PARSE_HEX_LONG: the CX binary, octal,
; decimal or hex digits at ES:DI into the DX-word number at NUMBER_BUFFER (53DEh), negated for a
; minus (NEGATE_MULTIWORD), for DF, DQ and DT values; "Illegal number" for a bad digit, "Value out
; of range" on overflow.
PARSE_BINARY_LONG:	mov	bx, NUMBER_BUFFER	;@0508D
	call	CLEAR_MULTIWORD	;@05090
@@1:	mov	al, byte ptr es:[di]	;@05093
	sub	al, 30h	;@05096
	jb	@@3	;@05098
	cmp	al, 2	;@0509A
	jae	@@3	;@0509C
	mov	bx, NUMBER_BUFFER	;@0509E
	call	SHL_MULTIWORD	;@050A1
	jb	@@2	;@050A4
	add	byte ptr ds:[NUMBER_BUFFER], al	;@050A6
	inc	di	;@050AA
	loop	@@1	;@050AB
	jmp	NEGATE_MULTIWORD	;@050AD
@@2:	jmp	NUMBER_RANGE_ERROR	;@050B0
@@3:	jmp	NUMBER_ILLEGAL	;@050B3

; REAL_TO_DOUBLE, REAL_TO_FLOAT: PARSE_REAL, then the 80-bit real at BX (53C2h) rounded and packed
; there into an 8-byte IEEE double (REAL_TO_DOUBLE) or a 4-byte float (REAL_TO_FLOAT); "Value out
; of range" when its exponent does not fit.
REAL_TO_DOUBLE:	call	PARSE_REAL	;@050B6
	push	si	;@050B9
	mov	si, bx	;@050BA
	mov	cx, 4	;@050BC
	mov	ax, 200h	;@050BF
	call	REAL_ROUND	;@050C2
	pop	si	;@050C5
	mov	ax, word ptr [bx+1]	;@050C6
	mov	word ptr [bx], ax	;@050C9
	mov	ax, word ptr [bx+3]	;@050CB
	mov	word ptr [bx+2], ax	;@050CE
	mov	ax, word ptr [bx+5]	;@050D1
	mov	word ptr [bx+4], ax	;@050D4
	mov	al, byte ptr [bx+7]	;@050D7
	mov	byte ptr [bx+6], al	;@050DA
	mov	cx, 3	;@050DD
@@1:	shr	byte ptr [bx+6], 1	;@050E0
	rcr	word ptr [bx+4], 1	;@050E3
	rcr	word ptr [bx+2], 1	;@050E6
	rcr	word ptr [bx], 1	;@050E9
	loop	@@1	;@050EB
	and	word ptr [bx+6], 0Fh	;@050ED
	mov	ax, word ptr [bx+RW_EXP]	;@050F1
	and	ax, 7FFFh	;@050F4
	je	@@2	;@050F7
	sub	ax, 3FFFh	;@050F9
	add	ax, 3FFh	;@050FC
	test	ah, 0F8h	;@050FF
	je	@@2	;@05102
	mov	dx, 8	;@05104
	jmp	NUMBER_RANGE_ERROR	;@05107
@@2:	shl	ax, 1	;@0510A
	shl	ax, 1	;@0510C
	shl	ax, 1	;@0510E
	shl	ax, 1	;@05110
	or	word ptr [bx+6], ax	;@05112
	mov	al, byte ptr [bx+RW_SIGN]	;@05115
	and	al, 80h	;@05118
	or	byte ptr [bx+7], al	;@0511A
	ret	;@0511D

; PARSE_REAL: a real number (digits, ".", "E" and exponent) into the 80-bit form at NUMBER_BUFFER.
PARSE_REAL:	mov	dx, 4	;@0511E
	mov	bx, NUMBER_BUFFER	;@05121
	call	CLEAR_MULTIWORD	;@05124
	mov	word ptr ds:[NUMBER_BUFFER+8], 403Eh	;@05127
	xor	dx, dx	;@0512D
@@1:	mov	al, byte ptr es:[di]	;@0512F
	cmp	al, 45h	;@05132
	je	@@8	;@05134
	cmp	al, 2Eh	;@05136
	jne	@@2	;@05138
	mov	dl, 0FFh	;@0513A
	jmp	short @@4	;@0513C
@@2:	sub	al, 30h	;@0513E
	jb	@@7	;@05140
	cmp	al, 0Ah	;@05142
	jae	@@7	;@05144
	and	dl, dl	;@05146
	je	@@3	;@05148
	dec	word ptr ds:[NUMBER_BUFFER+8]	;@0514A
@@3:	and	dh, dh	;@0514E
	jne	@@6	;@05150
	push	dx	;@05152
	push	ax	;@05153
	mov	bx, NUMBER_BUFFER	;@05154
	mov	ax, OLD_DIVIDE_VECTOR+04h	;@05157
	mov	dx, 4	;@0515A
	call	COPY_MULTIWORD	;@0515D
	mov	bx, OLD_DIVIDE_VECTOR+04h	;@05160
	call	SHL_MULTIWORD	;@05163
	jb	@@5	;@05166
	call	SHL_MULTIWORD	;@05168
	jb	@@5	;@0516B
	mov	ax, bx	;@0516D
	mov	bx, NUMBER_BUFFER	;@0516F
	call	ADD_MULTIWORD	;@05172
	jb	@@5	;@05175
	mov	bx, OLD_DIVIDE_VECTOR+04h	;@05177
	call	SHL_MULTIWORD	;@0517A
	jb	@@5	;@0517D
	pop	ax	;@0517F
	push	ax	;@05180
	call	ADD_BYTE_MULTIWORD	;@05181
	jb	@@5	;@05184
	mov	ax, NUMBER_BUFFER	;@05186
	mov	bx, OLD_DIVIDE_VECTOR+04h	;@05189
	call	COPY_MULTIWORD	;@0518C
	pop	ax	;@0518F
	pop	dx	;@05190
@@4:	inc	di	;@05191
	loop	@@1	;@05192
	jmp	short @@13	;@05194
@@5:	pop	ax	;@05196
	pop	dx	;@05197
	mov	dh, 0FFh	;@05198
@@6:	inc	word ptr ds:[NUMBER_BUFFER+8]	;@0519A
	jmp	@@4	;@0519E
@@7:	jmp	@@16	;@051A0
@@8:	inc	di	;@051A3
	dec	cx	;@051A4
	je	@@13	;@051A5
	mov	al, byte ptr es:[di]	;@051A7
	cmp	al, 2Dh	;@051AA
	mov	dl, 0FFh	;@051AC
	je	@@9	;@051AE
	xor	dl, dl	;@051B0
	cmp	al, 2Bh	;@051B2
	jne	@@10	;@051B4
@@9:	inc	di	;@051B6
	dec	cx	;@051B7
	je	@@13	;@051B8
@@10:	xor	bx, bx	;@051BA
@@11:	mov	al, byte ptr es:[di]	;@051BC
	sub	al, 30h	;@051BF
	jb	@@16	;@051C1
	cmp	al, 0Ah	;@051C3
	jae	@@16	;@051C5
	mov	bp, bx	;@051C7
	shl	bx, 1	;@051C9
	jb	@@15	;@051CB
	shl	bx, 1	;@051CD
	jb	@@15	;@051CF
	add	bx, bp	;@051D1
	jb	@@15	;@051D3
	shl	bx, 1	;@051D5
	jb	@@15	;@051D7
	xor	ah, ah	;@051D9
	add	bx, ax	;@051DB
	jb	@@15	;@051DD
	inc	di	;@051DF
	loop	@@11	;@051E0
	and	dl, dl	;@051E2
	je	@@12	;@051E4
	neg	bx	;@051E6
@@12:	add	word ptr ds:[NUMBER_BUFFER+8], bx	;@051E8
	test	byte ptr ds:[NUMBER_BUFFER+9], 80h	;@051EC
	jne	@@15	;@051F1
@@13:	mov	dx, word ptr ds:[NUMBER_BUFFER+8]	;@051F3
	sub	dx, 403Eh	;@051F7
	push	dx	;@051FB
	mov	bx, NUMBER_BUFFER	;@051FC
	call	REAL_NORMALIZE	;@051FF
	pop	dx	;@05202
	jb	@@15	;@05203
	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0	;@05205
	je	@@14	;@0520A
	or	byte ptr ds:[NUMBER_BUFFER+9], 80h	;@0520C
@@14:	push	si	;@05211
	mov	bx, NUMBER_BUFFER	;@05212
	call	REAL_SCALE_POWER10	;@05215
	pop	si	;@05218
	jb	@@15	;@05219
	mov	bx, NUMBER_BUFFER	;@0521B
	ret	;@0521E
@@15:	mov	dx, 5	;@0521F
	jmp	NUMBER_RANGE_ERROR	;@05222
@@16:	mov	dx, 5	;@05225
	jmp	NUMBER_ILLEGAL	;@05228

; QUOTED_VALUE_LONG: a quoted string's characters as a DX-word number at NUMBER_BUFFER.
QUOTED_VALUE_LONG:	mov	bx, NUMBER_BUFFER	;@0522B
	call	CLEAR_MULTIWORD	;@0522E
	mov	ah, byte ptr es:[di]	;@05231
	inc	di	;@05234
	dec	cx	;@05235
@@1:	jcxz	@@3	;@05236
	mov	al, byte ptr es:[di]	;@05238
	inc	di	;@0523B
	dec	cx	;@0523C
	cmp	al, ah	;@0523D
	jne	@@2	;@0523F
	jcxz	@@4	;@05241
	inc	di	;@05243
	dec	cx	;@05244
@@2:	mov	bx, NUMBER_BUFFER	;@05245
	call	SHL_BYTE_MULTIWORD	;@05248
	and	al, al	;@0524B
	je	@@1	;@0524D
	jmp	NUMBER_RANGE_ERROR	;@0524F
@@3:	mov	cx, 8062h	;@05252
	push	dx	;@05255
	call	ERROR_REPORT	;@05256
	pop	dx	;@05259
@@4:	jmp	SIGN_TOP_BIT	;@0525A

; CHECK_HEX_LENGTH: see the comment at CHECK_HEX_LENGTH_LONG, above.
CHECK_HEX_LENGTH:	mov	bl, 8	;@0525D
	mov	al, byte ptr es:[di]	;@0525F
	cmp	al, 30h	;@05262
	jne	@@1	;@05264
	inc	bl	;@05266
@@1:	cmp	cl, bl	;@05268

; PARSE_HEX_LENGTH_FAIL: CHECK_HEX_LENGTH's failure: "Illegal number".
PARSE_HEX_LENGTH_FAIL:	jne	PARSE_HEX_TO_NUMBER_ILLEGAL_2	;@0526A

; PARSE_HEX: see the comment at PARSE_BINARY, below.
PARSE_HEX:	xor	dx, dx	;@0526C
	xor	bx, bx	;@0526E
@@1:	mov	al, byte ptr es:[di]	;@05270
	sub	al, 30h	;@05273
	jb	PARSE_HEX_TO_NUMBER_ILLEGAL_2	;@05275
	cmp	al, 0Ah	;@05277
	jb	@@2	;@05279
	add	al, 30h	;@0527B
	sub	al, 41h	;@0527D
	jb	PARSE_HEX_TO_NUMBER_ILLEGAL_2	;@0527F
	add	al, 0Ah	;@05281
	cmp	al, 10h	;@05283
	jae	PARSE_HEX_TO_NUMBER_ILLEGAL_2	;@05285
@@2:	shl	bx, 1	;@05287
	rcl	dx, 1	;@05289
	jb	@@3	;@0528B
	shl	bx, 1	;@0528D
	rcl	dx, 1	;@0528F
	jb	@@3	;@05291
	shl	bx, 1	;@05293
	rcl	dx, 1	;@05295
	jb	@@3	;@05297
	shl	bx, 1	;@05299
	rcl	dx, 1	;@0529B
	jb	@@3	;@0529D
	add	bl, al	;@0529F
	inc	di	;@052A1
	loop	@@1	;@052A2
	jmp	SET_NUMBER	;@052A4
@@3:	jmp	NUMBER_RANGE_ERROR_2	;@052A7

; PARSE_HEX_TO_NUMBER_ILLEGAL_2: go on at NUMBER_ILLEGAL_2: a jump island placed after PARSE_HEX.
PARSE_HEX_TO_NUMBER_ILLEGAL_2:	jmp	NUMBER_ILLEGAL_2	;@052AA

; PARSE_DECIMAL: see the comment at PARSE_BINARY, below.
PARSE_DECIMAL:	xor	bx, bx	;@052AD
	xor	dx, dx	;@052AF
@@1:	mov	al, byte ptr es:[di]	;@052B1
	sub	al, 30h	;@052B4
	jb	@@3	;@052B6
	cmp	al, 0Ah	;@052B8
	jae	@@3	;@052BA
	shl	bx, 1	;@052BC
	rcl	dx, 1	;@052BE
	jb	@@2	;@052C0
	mov	word ptr ds:[NUMBER_BUFFER], bx	;@052C2
	mov	word ptr ds:[NUMBER_BUFFER+2], dx	;@052C6
	shl	bx, 1	;@052CA
	rcl	dx, 1	;@052CC
	jb	@@2	;@052CE
	shl	bx, 1	;@052D0
	rcl	dx, 1	;@052D2
	jb	@@2	;@052D4
	add	bx, word ptr ds:[NUMBER_BUFFER]	;@052D6
	adc	dx, word ptr ds:[NUMBER_BUFFER+2]	;@052DA
	jb	@@2	;@052DE
	cbw	;@052E0
	add	bx, ax	;@052E1
	adc	dx, 0	;@052E3
	jb	@@2	;@052E6
	inc	di	;@052E8
	loop	@@1	;@052E9
	jmp	SET_NUMBER	;@052EB
@@2:	jmp	NUMBER_RANGE_ERROR_2	;@052EE
@@3:	jmp	NUMBER_ILLEGAL_2	;@052F1

; REAL_TO_FLOAT: see the comment at REAL_TO_DOUBLE, above.
REAL_TO_FLOAT:	call	PARSE_REAL	;@052F4
	push	si	;@052F7
	mov	si, bx	;@052F8
	add	si, 4	;@052FA
	mov	cx, 2	;@052FD
	mov	ax, 80h	;@05300
	call	REAL_ROUND	;@05303
	pop	si	;@05306
	mov	ax, word ptr [bx+6]	;@05307
	mov	word ptr [bx+1], ax	;@0530A
	mov	al, byte ptr [bx+5]	;@0530D
	mov	byte ptr [bx], al	;@05310
	and	word ptr [bx+2], 7Fh	;@05312
	mov	ax, word ptr [bx+RW_EXP]	;@05316
	and	ax, 7FFFh	;@05319
	je	@@1	;@0531C
	sub	ax, 3FFFh	;@0531E
	add	ax, 7Fh	;@05321
	and	ah, ah	;@05324
	je	@@1	;@05326
	jmp	NUMBER_RANGE_ERROR_2	;@05328
@@1:	mov	cl, 7	;@0532B
	shl	ax, cl	;@0532D
	or	word ptr [bx+2], ax	;@0532F
	mov	al, byte ptr [bx+RW_SIGN]	;@05332
	and	al, 80h	;@05335
	or	byte ptr [bx+3], al	;@05337
	ret	;@0533A

; PARSE_OCTAL: see the comment at PARSE_BINARY, below.
PARSE_OCTAL:	xor	bx, bx	;@0533B
	xor	dx, dx	;@0533D
@@1:	mov	al, byte ptr es:[di]	;@0533F
	sub	al, 30h	;@05342
	jb	@@3	;@05344
	cmp	al, 8	;@05346
	jae	@@3	;@05348
	shl	bx, 1	;@0534A
	rcl	dx, 1	;@0534C
	jb	@@2	;@0534E
	shl	bx, 1	;@05350
	rcl	dx, 1	;@05352
	jb	@@2	;@05354
	shl	bx, 1	;@05356
	rcl	dx, 1	;@05358
	jb	@@2	;@0535A
	add	bl, al	;@0535C
	inc	di	;@0535E
	loop	@@1	;@0535F
	jmp	SET_NUMBER	;@05361
@@2:	jmp	NUMBER_RANGE_ERROR_2	;@05364
@@3:	jmp	NUMBER_ILLEGAL_2	;@05367

; PARSE_BINARY, PARSE_OCTAL, PARSE_DECIMAL, PARSE_HEX: the CX digits at ES:DI as a 32-bit number
; in DX:BX ([NUMBER_BUFFER]); too many digits overflow.
PARSE_BINARY:	xor	bx, bx	;@0536A
	xor	dx, dx	;@0536C
@@1:	mov	al, byte ptr es:[di]	;@0536E
	sub	al, 30h	;@05371
	jb	@@3	;@05373
	cmp	al, 2	;@05375
	jae	@@3	;@05377
	shl	bx, 1	;@05379
	rcl	dx, 1	;@0537B
	jb	@@2	;@0537D
	add	bl, al	;@0537F
	inc	di	;@05381
	loop	@@1	;@05382
	jmp	SET_NUMBER	;@05384
@@2:	jmp	NUMBER_RANGE_ERROR_2	;@05387
@@3:	jmp	NUMBER_ILLEGAL_2	;@0538A

; QUOTED_VALUE, QUOTED_VALUE_2: the quoted string at ES:DI (CX long, a doubled quote standing for
; one); without its closing quote it is "Missing end quote". QUOTED_VALUE: its characters as a
; number at NUMBER_BUFFER, the last one in the low byte, at most two characters (four in Ideal
; mode or under .386, MODE_FLAGS 1008h), more being "Value out of range"; then NEGATE_IF_MINUS.
; QUOTED_VALUE_2: the characters stored in order at NUMBER_BUFFER (no limit here) and CX = their
; count, then SMALL_NUMBER_SIGN.
QUOTED_VALUE:	xor	dx, dx	;@0538D
	mov	word ptr ds:[NUMBER_BUFFER], dx	;@0538F
	mov	word ptr ds:[NUMBER_BUFFER+2], dx	;@05393
	mov	byte ptr ds:[NUMBER_BUFFER+4], dl	;@05397
	mov	ah, byte ptr es:[di]	;@0539B
	inc	di	;@0539E
	dec	cx	;@0539F
@@1:	jcxz	@@4	;@053A0
	mov	al, byte ptr es:[di]	;@053A2
	inc	di	;@053A5
	dec	cx	;@053A6
	cmp	al, ah	;@053A7
	jne	@@2	;@053A9
	jcxz	@@5	;@053AB
	inc	di	;@053AD
	dec	cx	;@053AE
@@2:	cmp	byte ptr ds:[NUMBER_BUFFER+1], 0	;@053AF
	jne	@@6	;@053B4
@@3:	mov	bx, word ptr ds:[NUMBER_BUFFER+1]	;@053B6
	mov	word ptr ds:[NUMBER_BUFFER+2], bx	;@053BA
	mov	bl, al	;@053BE
	mov	bh, byte ptr ds:[NUMBER_BUFFER]	;@053C0
	mov	word ptr ds:[NUMBER_BUFFER], bx	;@053C4
	jmp	@@1	;@053C8
@@4:	push	dx	;@053CA
	mov	cx, 8062h	;@053CB
	call	ERROR_REPORT	;@053CE
	pop	dx	;@053D1
@@5:	jmp	NEGATE_IF_MINUS	;@053D2
@@6:	test	word ptr ds:[MODE_FLAGS], 1008h	;@053D5
	je	NUMBER_RANGE_ERROR_2	;@053DB
	cmp	byte ptr ds:[NUMBER_BUFFER+3], 0	;@053DD
	je	@@3	;@053E2
	jmp	short NUMBER_RANGE_ERROR_2	;@053E4
QUOTED_VALUE_2:	xor	dx, dx	;@053E6
	mov	word ptr ds:[NUMBER_BUFFER], dx	;@053E8
	mov	word ptr ds:[NUMBER_BUFFER+2], dx	;@053EC
	mov	byte ptr ds:[NUMBER_BUFFER+4], dl	;@053F0
	mov	ah, byte ptr es:[di]	;@053F4
	xor	bx, bx	;@053F7
	dec	cx	;@053F9
	inc	di	;@053FA
@@1:	jcxz	@@3	;@053FB
	mov	al, byte ptr es:[di]	;@053FD
	inc	di	;@05400
	dec	cx	;@05401
	cmp	al, ah	;@05402
	jne	@@2	;@05404
	jcxz	@@4	;@05406
	inc	di	;@05408
	dec	cx	;@05409
@@2:	mov	byte ptr [bx+NUMBER_BUFFER], al	;@0540A
	inc	bx	;@0540E
	jmp	@@1	;@0540F
@@3:	push	bx	;@05411
	mov	cx, 8062h	;@05412
	call	ERROR_REPORT	;@05415
	pop	bx	;@05418
@@4:	mov	cx, bx	;@05419

; SMALL_NUMBER_SIGN: a quoted value's sign applied (at most four characters for a negative one).
SMALL_NUMBER_SIGN:	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0	;@0541B
	je	@@2	;@05420
	cmp	cx, 5	;@05422
	jb	@@1	;@05425
	call	NUMBER_RANGE_ERROR_2	;@05427
	mov	cx, 1	;@0542A
	ret	;@0542D
@@1:	call	NEGATE_IF_MINUS	;@0542E
	mov	cx, 1	;@05431
@@2:	ret	;@05434

; FIND_DOT: zero flag when the CX characters at ES:DI hold a ".".
FIND_DOT:	push	di	;@05435
	push	cx	;@05436
	mov	al, 2Eh	;@05437
	repne scasb	;@05439
	pop	cx	;@0543B
	pop	di	;@0543C
	ret	;@0543D

; NUMBER_RANGE_ERROR_2, NUMBER_RANGE_ERROR, NUMBER_ILLEGAL_2, NUMBER_ILLEGAL: the number parser's
; errors "Value out of range" and "Illegal number" (the _2 entries for a two-word number).
NUMBER_RANGE_ERROR_2:	mov	dx, 2	;@0543E
NUMBER_RANGE_ERROR:	mov	cx, 14h	;@05441
	jmp	short NUMBER_ERROR	;@05444
NUMBER_ILLEGAL_2:	mov	dx, 2	;@05446
NUMBER_ILLEGAL:	mov	cx, 4	;@05449

; NUMBER_ERROR: the number parser's error CX: the DX words at 53C2h (and the byte after) cleared;
; then inside a trial parse the trial is given up (carry, SP from TRIAL_PARSE_SP), with
; ERRORS_HELD_OFF set it just returns, else ERROR_REPORT.
NUMBER_ERROR:	mov	bx, NUMBER_BUFFER	;@0544C
	call	CLEAR_MULTIWORD	;@0544F
	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0	;@05452
	jne	@@1	;@05457
	cmp	byte ptr ds:[ERRORS_HELD_OFF], 0	;@05459
	jne	@@2	;@0545E
	jmp	ERROR_REPORT	;@05460
@@1:	stc	;@05463
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]	;@05464
@@2:	ret	;@05468

; SIGN_TOP_BIT: a negative number's top bit flipped (a packed decimal's sign).
SIGN_TOP_BIT:	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0	;@05469
	je	@@1	;@0546E
	mov	bx, NUMBER_BUFFER	;@05470
	add	bx, dx	;@05473
	add	bx, dx	;@05475
	xor	byte ptr [bx-1], 80h	;@05477
@@1:	ret	;@0547B

; NEGATE_MULTIWORD: see the comment at CLEAR_MULTIWORD, below.
NEGATE_MULTIWORD:	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0	;@0547C
	je	@@2	;@05481
	mov	bx, NUMBER_BUFFER	;@05483
	push	cx	;@05486
	mov	cx, dx	;@05487
	stc	;@05489
@@1:	mov	ax, word ptr [bx]	;@0548A
	not	ax	;@0548C
	adc	ax, 0	;@0548E
	mov	word ptr [bx], ax	;@05491
	add	bx, 2	;@05493
	loop	@@1	;@05496
	pop	cx	;@05498
@@2:	ret	;@05499

; CLEAR_MULTIWORD, COPY_MULTIWORD, ADD_MULTIWORD, ADD_BYTE_MULTIWORD, NEGATE_MULTIWORD: the
; DX-word numbers of the number parser (at BX): cleared, copied to AX, added to AX, AL added,
; negated when the number had a minus ([NUMBER_NEGATIVE]).
CLEAR_MULTIWORD:	push	cx	;@0549A
	mov	cx, dx	;@0549B
	xor	ax, ax	;@0549D
@@1:	mov	word ptr [bx], ax	;@0549F
	add	bx, 2	;@054A1
	loop	@@1	;@054A4
	mov	byte ptr [bx], al	;@054A6
	pop	cx	;@054A8
	ret	;@054A9

; SHL_BYTE_MULTIWORD: the DX-word number at BX shifted up one byte, AL shifted in at the bottom;
; AL = the top byte shifted out (nonzero is overflow for QUOTED_VALUE_LONG) (formerly
; SWAP_BYTES_MULTIWORD).
SHL_BYTE_MULTIWORD:	push	cx	;@054AA
	mov	cx, dx	;@054AB
@@1:	xchg	byte ptr [bx], al	;@054AD
	inc	bx	;@054AF
	xchg	byte ptr [bx], al	;@054B0
	inc	bx	;@054B2
	loop	@@1	;@054B3
	pop	cx	;@054B5
	ret	;@054B6
COPY_MULTIWORD:	push	es	;@054B7
	push	si	;@054B8
	push	di	;@054B9
	push	cx	;@054BA
	mov	si, bx	;@054BB
	mov	di, ax	;@054BD
	mov	cx, dx	;@054BF
	mov	ax, ss	;@054C1
	mov	es, ax	;@054C3
	rep movsw	;@054C5
	pop	cx	;@054C7
	pop	di	;@054C8
	pop	si	;@054C9
	pop	es	;@054CA
	ret	;@054CB

; SHL_MULTIWORD: shift the DX-word number at BX left by one bit (through carry).
SHL_MULTIWORD:	push	cx	;@054CC
	push	bx	;@054CD
	mov	cx, dx	;@054CE
	clc	;@054D0
@@1:	rcl	word ptr [bx], 1	;@054D1
	inc	bx	;@054D3
	inc	bx	;@054D4
	loop	@@1	;@054D5
	pop	bx	;@054D7
	pop	cx	;@054D8
	ret	;@054D9
ADD_MULTIWORD:	push	cx	;@054DA
	push	di	;@054DB
	mov	cx, dx	;@054DC
	mov	di, ax	;@054DE
	clc	;@054E0
@@1:	mov	ax, word ptr [bx]	;@054E1
	adc	word ptr [di], ax	;@054E3
	inc	bx	;@054E5
	inc	bx	;@054E6
	inc	di	;@054E7
	inc	di	;@054E8
	loop	@@1	;@054E9
	pop	di	;@054EB
	pop	cx	;@054EC
	ret	;@054ED
ADD_BYTE_MULTIWORD:	push	cx	;@054EE
	mov	cx, dx	;@054EF
	cbw	;@054F1
	clc	;@054F2
@@1:	adc	word ptr [bx], ax	;@054F3
	jae	@@2	;@054F5
	inc	bx	;@054F7
	inc	bx	;@054F8
	mov	ax, 0	;@054F9
	loop	@@1	;@054FC
@@2:	pop	cx	;@054FE
	ret	;@054FF

; SET_NUMBER, NEGATE_NUMBER: the parsed number at NUMBER_BUFFER (5 bytes): SET_NUMBER sets it to
; DX:BX (top byte 0) and goes on to NEGATE_IF_MINUS; NEGATE_NUMBER negates it.
SET_NUMBER:	mov	word ptr ds:[NUMBER_BUFFER], bx	;@05500
	mov	word ptr ds:[NUMBER_BUFFER+2], dx	;@05504
	mov	byte ptr ds:[NUMBER_BUFFER+4], 0	;@05508

; NEGATE_IF_MINUS: NEGATE_NUMBER when the number was written with a minus ([NUMBER_NEGATIVE]).
NEGATE_IF_MINUS:	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0	;@0550D
	je	NEGATE_NUMBER_RET	;@05512
NEGATE_NUMBER:	not	word ptr ds:[NUMBER_BUFFER]	;@05514
	not	word ptr ds:[NUMBER_BUFFER+2]	;@05518
	not	byte ptr ds:[NUMBER_BUFFER+4]	;@0551C
	add	word ptr ds:[NUMBER_BUFFER], 1	;@05520
	adc	word ptr ds:[NUMBER_BUFFER+2], 0	;@05525
	adc	byte ptr ds:[NUMBER_BUFFER+4], 0	;@0552A

; NEGATE_NUMBER_RET: return: a jump island placed after NEGATE_NUMBER.
NEGATE_NUMBER_RET:	ret	;@0552F

; REAL_SCALE_POWER10, REAL_NORMALIZE, REAL_ROUND: a real number's decimal exponent DX applied (times
; 5^n from the tables at 1B94h and 1C16h, the 2^n already in the exponent), its mantissa shifted
; until the top bit is set, and rounded.
REAL_SCALE_POWER10:	test	dh, 80h	;@05530
	je	@@1	;@05533
	neg	dx	;@05535
	mov	si, FLOAT_POWERS	;@05537
	mov	cx, 0Dh	;@0553A
	cmp	dx, 4000h	;@0553D
	jb	@@2	;@05541
	stc	;@05543
	ret	;@05544
@@1:	mov	si, REAL_POS_POWERS	;@05545
	mov	cx, 0Eh	;@05548
	cmp	dx, 8000h	;@0554B
	jb	@@2	;@0554F
	stc	;@05551
	ret	;@05552
@@2:	shr	dx, 1	;@05553
	jae	@@3	;@05555
	mov	ax, OLD_DIVIDE_VECTOR+04h	;@05557
	push	dx	;@0555A
	push	bx	;@0555B
	mov	dx, 5	;@0555C
	call	COPY_MULTIWORD	;@0555F
	pop	di	;@05562
	mov	bx, OLD_DIVIDE_VECTOR+04h	;@05563
	push	cx	;@05566
	call	REAL_MULTIPLY	;@05567
	pop	cx	;@0556A
	pop	dx	;@0556B
	mov	bx, di	;@0556C
	jb	@@4	;@0556E
@@3:	add	si, 0Ah	;@05570
	loop	@@2	;@05573
	clc	;@05575
@@4:	ret	;@05576
REAL_NORMALIZE:	mov	dx, 4	;@05577
	mov	cx, 40h	;@0557A
@@1:	test	byte ptr [bx+RW_TOP], 80h	;@0557D
	jne	@@2	;@05581
	call	SHL_MULTIWORD	;@05583
	dec	word ptr [bx+RW_EXP]	;@05586
	loop	@@1	;@05589
	mov	word ptr [bx+RW_EXP], 0	;@0558B
	clc	;@05590
	ret	;@05591
@@2:	test	byte ptr [bx+RW_SIGN], 80h	;@05592
	je	@@3	;@05596
	stc	;@05598
@@3:	ret	;@05599

; REAL_MULTIPLY: multiply the extended reals at BX and SI into DI (16 bytes there: the 8-word
; mantissa product is made at DI, then its top 4 words kept); the exponents added, less the bias
; 3FFEh, the signs combined; carry when the result is out of range (REAL_NORMALIZE). For a real
; number's power of ten (REAL_SCALE_POWER10: BX a copy at 55C6h, SI a FLOAT_POWERS entry).
REAL_MULTIPLY:	push	bx	;@0559A
	push	si	;@0559B
	push	di	;@0559C
	mov	cx, 4	;@0559D
	call	MULTIPLY_MULTIWORD	;@055A0
	pop	di	;@055A3
	pop	si	;@055A4
	pop	bx	;@055A5
	mov	ax, word ptr [bx+RW_EXP]	;@055A6
	and	ax, 7FFFh	;@055A9
	mov	dx, word ptr [si+RW_EXP]	;@055AC
	and	dx, 7FFFh	;@055AF
	add	ax, dx	;@055B3
	sub	ax, 3FFEh	;@055B5
	push	bx	;@055B8
	push	si	;@055B9
	push	di	;@055BA
	push	ax	;@055BB
	mov	si, di	;@055BC
	test	byte ptr [si+0Fh], 80h	;@055BE
	jne	@@1	;@055C2
	mov	bx, si	;@055C4
	add	bx, 6	;@055C6
	mov	dx, 5	;@055C9
	call	SHL_MULTIWORD	;@055CC
	pop	ax	;@055CF
	dec	ax	;@055D0
	push	ax	;@055D1
@@1:	mov	ax, si	;@055D2
	mov	bx, si	;@055D4
	add	bx, 8	;@055D6
	mov	dx, 4	;@055D9
	call	COPY_MULTIWORD	;@055DC
	pop	ax	;@055DF
	pop	di	;@055E0
	pop	si	;@055E1
	pop	bx	;@055E2
	mov	word ptr [di+RW_EXP], ax	;@055E3
	push	bx	;@055E6
	push	si	;@055E7
	push	di	;@055E8
	mov	bx, di	;@055E9
	call	REAL_NORMALIZE	;@055EB
	pop	di	;@055EE
	pop	si	;@055EF
	pop	bx	;@055F0
	jb	@@2	;@055F1
	mov	al, byte ptr [bx+RW_SIGN]	;@055F3
	xor	al, byte ptr [si+RW_SIGN]	;@055F6
	and	al, 80h	;@055F9
	or	byte ptr [di+RW_SIGN], al	;@055FB
@@2:	ret	;@055FE
REAL_ROUND:	add	word ptr [si], ax	;@055FF
@@1:	jae	@@3	;@05601
	dec	cx	;@05603
	jcxz	@@2	;@05604
	add	si, 2	;@05606
	add	word ptr [si], 1	;@05609
	jmp	@@1	;@0560C
@@2:	shr	word ptr [bx+6], 1	;@0560E
	rcr	word ptr [bx+4], 1	;@05611
	rcr	word ptr [bx+2], 1	;@05614
	rcr	word ptr [bx], 1	;@05617
	or	byte ptr [bx+RW_TOP], 80h	;@05619
	inc	word ptr [bx+RW_EXP]	;@0561D
@@3:	ret	;@05620

; MULTIPLY_MULTIWORD: the 2*CX-word product at DI of the CX-word numbers at SI and BX (DI's 2*CX
; words cleared first).
MULTIPLY_MULTIWORD:	mov	dx, cx	;@05621
	push	di	;@05623
	xor	ax, ax	;@05624
@@1:	mov	word ptr [di], ax	;@05626
	add	di, 2	;@05628
	mov	word ptr [di], ax	;@0562B
	add	di, 2	;@0562D
	loop	@@1	;@05630
	pop	di	;@05632
	mov	cx, dx	;@05633
@@2:	push	dx	;@05635
	push	cx	;@05636
	push	bx	;@05637
	push	di	;@05638
	mov	cx, dx	;@05639
@@3:	mov	ax, word ptr [si]	;@0563B
	mov	dx, word ptr [bx]	;@0563D
	and	ax, ax	;@0563F
	je	@@6	;@05641
	and	dx, dx	;@05643
	je	@@6	;@05645
	mul	dx	;@05647
	push	di	;@05649
	add	di, 2	;@0564A
	add	word ptr [di-2], ax	;@0564D
	adc	word ptr [di], dx	;@05650
	jae	@@5	;@05652
@@4:	add	di, 2	;@05654
	add	word ptr [di], 1	;@05657
	jb	@@4	;@0565A
@@5:	pop	di	;@0565C
@@6:	add	bx, 2	;@0565D
	add	di, 2	;@05660
	loop	@@3	;@05663
	pop	di	;@05665
	pop	bx	;@05666
	pop	cx	;@05667
	pop	dx	;@05668
	add	si, 2	;@05669
	add	di, 2	;@0566C
	loop	@@2	;@0566F
	ret	;@05671

; DIVIDE_CHECKED: DX:AX divided by CX: AX = quotient, DX = remainder (DI := CX). A nonzero DI (a
; divisor over 16 bits), a zero divisor or a quotient over 16 bits (the DIV faults and
; DIVIDE_OVERFLOW sets DIVIDE_OVERFLOW_FLAG) is "Divide by 0", with AX = DX = 0.
DIVIDE_CHECKED:	and	di, di	;@05672
	jne	@@1	;@05674
	xor	di, cx	;@05676
	mov	byte ptr ds:[DIVIDE_OVERFLOW_FLAG], 0	;@05678
	div	cx	;@0567D
	nop	;@0567F
	nop	;@05680
	shl	byte ptr ds:[DIVIDE_OVERFLOW_FLAG], 1	;@05681
	jb	@@1	;@05685
	ret	;@05687
@@1:	xor	ax, ax	;@05688
	mov	cx, 76h	;@0568A
	call	ERROR_REPORT	;@0568D
	mov	dx, ax	;@05690
	ret	;@05692

; DIVIDE_OVERFLOW: the divide-overflow interrupt while assembling: note it ([DIVIDE_OVERFLOW_FLAG]) and step
; over the two-byte DIV.
DIVIDE_OVERFLOW:	push	ds	;@05693
	mov	ax, seg SEG5_START	;@05694
	mov	ds, ax	;@05697
	mov	byte ptr ds:[DIVIDE_OVERFLOW_FLAG], 0FFh	;@05699
	pop	ds	;@0569E
	sti	;@0569F
	pop	ax	;@056A0
	add	ax, 2	;@056A1
	push	ax	;@056A4
	iret	;@056A5

; OPERANDS_INIT, REGISTERS_INIT: from ASSEMBLE_INIT, when assembling starts (not per pass).
; OPERANDS_INIT empties the kept-operand pool (KEPT_OPERAND_LEFT := 0). REGISTERS_INIT empties the
; operand pool (OPERAND_BLOCK_LIST, OPERAND_POOL_LEFT), clears the 0Dh words at 569Ch, loads the
; register and type keyword symbols (FIRST_REGISTER_SYMBOL, FIRST_TYPE_SYMBOL), fills the register
; symbol table at REGISTER_SYMBOLS and the segment register, emulator fixup and instruction symbol
; table at 5666h, assumes NOTHING for every segment register, defines the symbol .TYPE as 0 and
; makes DS the default segment register.
OPERANDS_INIT:	xor	ax, ax	;@056A6
	mov	word ptr ds:[KEPT_OPERAND_LEFT], ax	;@056A8
	ret	;@056AB
REGISTERS_INIT:	xor	ax, ax	;@056AC
	mov	word ptr ds:[OPERAND_BLOCK_LIST], ax	;@056AE
	mov	word ptr ds:[OPERAND_POOL_LEFT], ax	;@056B1
	mov	di, SYMBOL_POP+02h	;@056B4
	push	ds	;@056B7
	pop	es	;@056B8
	mov	cx, 0Dh	;@056B9
	rep stosw	;@056BC
	mov	bx, REGISTER_NAMES	;@056BE
	mov	cx, 2Ch	;@056C1
	call	LOAD_KEYWORDS	;@056C4
	mov	word ptr ds:[FIRST_REGISTER_SYMBOL], ax	;@056C7
	mov	bx, TYPE_NAMES	;@056CA
	mov	cx, 0Ah	;@056CD
	call	LOAD_KEYWORDS	;@056D0
	mov	word ptr ds:[FIRST_TYPE_SYMBOL], ax	;@056D3
	mov	di, REGISTER_SYMBOLS	;@056D6
	mov	bx, REGISTER_NAMES	;@056D9
	mov	cx, 2Ch	;@056DC
	xor	al, al	;@056DF
	call	FIND_KEYWORDS	;@056E1
	mov	di, REGISTER_SYMBOLS+058h	;@056E4
	mov	bx, SEGREG_AND_FPU_NAMES	;@056E7
	mov	cx, 1Bh	;@056EA
	xor	al, al	;@056ED
	call	FIND_KEYWORDS	;@056EF
	call	ASSUME_NOTHING_ALL	;@056F2
	mov	si, DOT_TYPE_NAME+06h	;@056F5
	mov	bx, DOT_TYPE_NAME	;@056F8
	mov	cx, 1	;@056FB
@@1:	push	cx	;@056FE
	mov	cl, byte ptr [bx]	;@056FF
	inc	bx	;@05701
	push	bx	;@05702
	xor	ch, ch	;@05703
	push	cx	;@05705
	call	FIND_OR_ADD_SYMBOL	;@05706
	pop	cx	;@05709
	pop	bx	;@0570A
	add	bx, cx	;@0570B
	push	ax	;@0570D
	call	NEW_OPERAND	;@0570E
	pop	dx	;@05711
	lodsb	;@05712
	cbw	;@05713
	mov	word ptr es:[bp+OPND_VALUE], ax	;@05714
	call	far ptr ADDRESS_HANDLE	;@05718
	push	ax	;@0571D
	mov	ax, dx	;@0571E
	call	far ptr HANDLE_ADDRESS	;@05720
	pop	ax	;@05725
	push	si	;@05726
	push	bx	;@05727
	call	DEFINE_EQUALS_VALUE	;@05728
	pop	bx	;@0572B
	pop	si	;@0572C
	pop	cx	;@0572D
	loop	@@1	;@0572E
	mov	ax, word ptr ds:[REGISTER_SYMBOLS+82]	;@05730
	mov	word ptr ds:[DEFAULT_SEGMENT_REG], ax	;@05733
	ret	;@05736

; FREE_KEPT_OPERANDS: give back the unused paragraphs of the kept-operand pool (KEPT_OPERAND_NEXT,
; KEPT_OPERAND_LEFT: the operands STORE_VALUE keeps in symbol values), so the next STORE_VALUE
; starts a new block; carry clear when something was freed, set when nothing was left (formerly
; FREE_OPERAND_POOL).
FREE_KEPT_OPERANDS:	mov	dx, word ptr ds:[KEPT_OPERAND_LEFT]	;@05737
	and	dx, dx	;@0573B
	je	@@1	;@0573D
	mov	word ptr ds:[KEPT_OPERAND_LEFT], 0	;@0573F
	mov	ax, word ptr ds:[KEPT_OPERAND_NEXT]	;@05745
	call	far ptr FREE_BLOCK	;@05748
	clc	;@0574D
	ret	;@0574E
@@1:	stc	;@0574F
	ret	;@05750

; RESET_OPERANDS: start the operand pool again from its first (oldest) block: the newer blocks
; chained before it on OPERAND_BLOCK_LIST are freed, and OPERAND_POOL_NEXT and OPERAND_POOL_LEFT
; are set to that block's space after its one-paragraph header.
RESET_OPERANDS:	mov	cx, word ptr ds:[OPERAND_BLOCK_LIST]	;@05751
	jcxz	@@1	;@05755
	mov	ax, cx	;@05757
	call	far ptr HANDLE_ADDRESS	;@05759
	mov	ax, word ptr es:[bp+OPOOL_NEXT]	;@0575E
	and	ax, ax	;@05762
	jne	@@2	;@05764
	mov	ax, cx	;@05766
	inc	ax	;@05768
	mov	word ptr ds:[OPERAND_POOL_NEXT], ax	;@05769
	mov	ax, word ptr es:[bp+OPOOL_PARAS]	;@0576C
	dec	ax	;@05770
	mov	word ptr ds:[OPERAND_POOL_LEFT], ax	;@05771
@@1:	ret	;@05774
@@2:	mov	word ptr ds:[OPERAND_BLOCK_LIST], ax	;@05775
	mov	ax, cx	;@05778
	mov	dx, word ptr es:[bp+OPOOL_PARAS]	;@0577A
	call	far ptr FREE_BLOCK	;@0577E
	jmp	RESET_OPERANDS	;@05783

; CS_ASSUMED_SEGMENT: the segment CS is assumed to, checked against the current one.
CS_ASSUMED_SEGMENT:	mov	ax, word ptr ds:[REGISTER_SYMBOLS+78]	;@05785
	call	far ptr HANDLE_ADDRESS	;@05788
	call	SYMBOL_CURRENT_VALUE	;@0578D
	call	far ptr HANDLE_ADDRESS	;@05790
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@05795
	je	@@3	;@0579A
	mov	al, byte ptr es:[bp+OPND_RELOC]	;@0579C
	cmp	al, 4	;@057A0
	jne	@@3	;@057A2
	test	word ptr ds:[MODE_FLAGS], 1000h	;@057A4
	jne	@@1	;@057AA
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@057AC
	and	ax, ax	;@057AF
	je	@@2	;@057B1
	cmp	ax, word ptr es:[bp+OPND_SEGMENT]	;@057B3
	je	@@2	;@057B7
	push	es	;@057B9
	push	bp	;@057BA
	call	far ptr HANDLE_ADDRESS	;@057BB
	call	OUTERMOST_SEGMENT	;@057C0
	pop	bp	;@057C3
	pop	es	;@057C4
	cmp	ax, word ptr es:[bp+OPND_SEGMENT]	;@057C5
	je	@@2	;@057C9
	push	es	;@057CB
	push	bp	;@057CC
	call	far ptr HANDLE_ADDRESS	;@057CD
	call	SEGMENT_FRAME_SYMBOL	;@057D2
	pop	bp	;@057D5
	pop	es	;@057D6
	cmp	ax, word ptr es:[bp+OPND_SEGMENT]	;@057D7
	jmp	short @@2	;@057DB
@@1:	xor	al, al	;@057DD
@@2:	mov	ax, word ptr es:[bp+OPND_SEGMENT]	;@057DF
	mov	bx, word ptr es:[bp+OPND_FIELD_16]	;@057E3
	ret	;@057E7
@@3:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@057E8
	xor	bx, bx	;@057EB
	ret	;@057ED

; WRITE_OPERAND_TEXT: the operand ES:BP written as text to the listing (OFFSET, a [ ] address,
; names and offsets).
WRITE_OPERAND_TEXT:	test	byte ptr es:[bp+OPND_STATE], 10h	;@057EE
	je	@@1	;@057F3
	push	es	;@057F5
	push	bp	;@057F6
	mov	ax, word ptr ds:[KW_OFFSET]	;@057F7
	call	far ptr HANDLE_ADDRESS	;@057FA
	call	SYMBOL_NAME	;@057FF
	call	far ptr LIST_CODE_TEXT	;@05802
	mov	al, 20h	;@05807
	call	far ptr PUT_CHAR_3910	;@05809
	pop	bp	;@0580E
	pop	es	;@0580F
@@1:	test	word ptr es:[bp+OPND_FLAGS], 8080h	;@05810
	je	@@2	;@05816
	push	es	;@05818
	push	bp	;@05819
	mov	al, 5Bh	;@0581A
	call	far ptr PUT_CHAR_3910	;@0581C
	pop	bp	;@05821
	pop	es	;@05822
	call	@@2	;@05823
	push	es	;@05826
	push	bp	;@05827
	mov	al, 5Dh	;@05828
	call	far ptr PUT_CHAR_3910	;@0582A
	pop	bp	;@0582F
	pop	es	;@05830
	ret	;@05831
@@2:	mov	al, byte ptr es:[bp+OPND_RELOC]	;@05832
	and	al, 7	;@05836
	xor	ah, ah	;@05838
	shl	ax, 1	;@0583A
	mov	bx, ax	;@0583C
	jmp	word ptr [bx+OPERAND_TEXT_HANDLERS]	;@0583E

; WRITE_SEGMENT_OPERAND, WRITE_BASE_NAMES, WRITE_FRAME_NAME: WRITE_OPERAND_TEXT's parts: a
; "segment:offset" operand, its base and index registers' names (and "*n"), its frame or group's name.
WRITE_SEGMENT_OPERAND:	call	WRITE_FRAME_NAME	;@05842
	push	es	;@05845
	push	bp	;@05846
	mov	al, 3Ah	;@05847
	call	far ptr PUT_CHAR_3910	;@05849
	pop	bp	;@0584E
	pop	es	;@0584F
WRITE_OFFSET_OPERAND	label	near
	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@05850
	je	@@3	;@05855
	call	WRITE_BASE_NAMES	;@05857
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@0585A
	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@0585E
	je	@@4	;@05862
	cmp	byte ptr es:[OPND_VALUE_TOP], 0	;@05864
	jne	@@3	;@0586A
	push	es	;@0586C
	push	bp	;@0586D
	mov	al, 2Bh	;@0586E
	call	far ptr PUT_CHAR_3910	;@05870
	pop	bp	;@05875
	pop	es	;@05876
@@3:	test	byte ptr es:[bp+OPND_FLAGS], 1	;@05877
	jne	@@5	;@0587C
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@0587E
	mov	dx, word ptr es:[bp+OPND_VALUE_HIGH]	;@05882
	mov	cl, byte ptr es:[bp+OPND_VALUE_TOP]	;@05886
	mov	ch, byte ptr es:[bp+OPND_RELOC]	;@0588A
	push	es	;@0588E
	push	bp	;@0588F
	call	far ptr LIST_NUMBER	;@05890
	pop	bp	;@05895
	pop	es	;@05896
@@4:	ret	;@05897
@@5:	push	es	;@05898
	push	bp	;@05899
	mov	ax, word ptr es:[bp+OPND_NUMBER_NAME]	;@0589A
	call	far ptr HANDLE_ADDRESS	;@0589E
	call	SYMBOL_NAME	;@058A3
	call	far ptr LIST_CODE_TEXT	;@058A6
	pop	bp	;@058AB
	pop	es	;@058AC
	ret	;@058AD
; WRITE_NAME_PLUS_OFFSET: for address kind 4 (a segment value; OPERAND_TEXT_HANDLERS entry 4): the
; name of the operand's frame (OPND_FRAME) and "+n" for a nonzero value, written as text.
WRITE_NAME_PLUS_OFFSET	label	near
	mov	ax, word ptr es:[bp+OPND_FRAME]	;@058AE
	push	es	;@058B2
	push	bp	;@058B3
	call	far ptr HANDLE_ADDRESS	;@058B4
	call	SYMBOL_NAME	;@058B9
	call	far ptr LIST_CODE_TEXT	;@058BC
	pop	bp	;@058C1
	pop	es	;@058C2
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@058C3
	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@058C7
	je	@@6	;@058CB
	push	es	;@058CD
	push	bp	;@058CE
	mov	al, 2Bh	;@058CF
	call	far ptr PUT_CHAR_3910	;@058D1
	pop	bp	;@058D6
	pop	es	;@058D7
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@058D8
	mov	dx, word ptr es:[bp+OPND_VALUE_HIGH]	;@058DC
	mov	cl, byte ptr es:[bp+OPND_VALUE_TOP]	;@058E0
	push	es	;@058E4
	push	bp	;@058E5
	call	far ptr LIST_NUMBER	;@058E6
	pop	bp	;@058EB
	pop	es	;@058EC
@@6:	ret	;@058ED
WRITE_BASE_NAMES	label	near
@@7:	push	es	;@058EE
	push	bp	;@058EF
	mov	ax, word ptr es:[bp+OPND_BASE]	;@058F0
	call	far ptr HANDLE_ADDRESS	;@058F4
	call	SYMBOL_NAME	;@058F9
	call	far ptr LIST_CODE_TEXT	;@058FC
	pop	bp	;@05901
	pop	es	;@05902
	test	byte ptr es:[bp+OPND_FLAGS], 20h	;@05903
	je	@@8	;@05908
	push	es	;@0590A
	push	bp	;@0590B
	mov	al, 2Ah	;@0590C
	call	far ptr PUT_CHAR_3910	;@0590E
	pop	bp	;@05913
	pop	es	;@05914
	mov	ax, word ptr es:[bp+OPND_SCALE]	;@05915
	xor	dx, dx	;@05919
	mov	cx, dx	;@0591B
	push	es	;@0591D
	push	bp	;@0591E
	call	far ptr LIST_NUMBER	;@0591F
	pop	bp	;@05924
	pop	es	;@05925
@@8:	test	byte ptr es:[bp+OPND_FLAGS], 10h	;@05926
	je	@@9	;@0592B
	push	es	;@0592D
	push	bp	;@0592E
	mov	al, 2Bh	;@0592F
	call	far ptr PUT_CHAR_3910	;@05931
	pop	bp	;@05936
	pop	es	;@05937
	push	es	;@05938
	push	bp	;@05939
	mov	ax, word ptr es:[bp+OPND_INDEX]	;@0593A
	call	far ptr HANDLE_ADDRESS	;@0593E
	call	SYMBOL_NAME	;@05943
	call	far ptr LIST_CODE_TEXT	;@05946
	pop	bp	;@0594B
	pop	es	;@0594C
@@9:	ret	;@0594D
; WRITE_FRAME_NAME: the name of the operand's override (OPND_OVERRIDE, +14h), else of its frame
; (OPND_FRAME, +18h), written, then "+n" for a nonzero segment part OPND_FIELD_16 (+16h).
WRITE_FRAME_NAME	label	near
@@10:	mov	ax, word ptr es:[bp+OPND_OVERRIDE]	;@0594E
	and	ax, ax	;@05952
	jne	@@11	;@05954
	mov	ax, word ptr es:[bp+OPND_FRAME]	;@05956
@@11:	push	es	;@0595A
	push	bp	;@0595B
	call	far ptr HANDLE_ADDRESS	;@0595C
	call	SYMBOL_NAME	;@05961
	call	far ptr LIST_CODE_TEXT	;@05964
	pop	bp	;@05969
	pop	es	;@0596A
	cmp	word ptr es:[bp+OPND_FIELD_16], 0	;@0596B
	je	@@12	;@05970
	push	es	;@05972
	push	bp	;@05973
	mov	al, 2Bh	;@05974
	call	far ptr PUT_CHAR_3910	;@05976
	pop	bp	;@0597B
	pop	es	;@0597C
	mov	ax, word ptr es:[bp+OPND_FIELD_16]	;@0597D
	cwd	;@05981
	mov	cl, dl	;@05982
	push	es	;@05984
	push	bp	;@05985
	call	far ptr LIST_NUMBER	;@05986
	pop	bp	;@0598B
	pop	es	;@0598C
@@12:	ret	;@0598D

; DEFAULT_SEG_ES, DEFAULT_SEG_DS: the default segment register for the operand ([DEFAULT_SEGMENT_REG]).
DEFAULT_SEG_ES:	mov	ax, word ptr ds:[REGISTER_SYMBOLS+76]	;@0598E
	mov	word ptr ds:[DEFAULT_SEGMENT_REG], ax	;@05991
	ret	;@05994
DEFAULT_SEG_DS:	mov	ax, word ptr ds:[REGISTER_SYMBOLS+82]	;@05995
	mov	word ptr ds:[DEFAULT_SEGMENT_REG], ax	;@05998
	ret	;@0599B

; NEW_OPERAND: ES:BP = a cleared operand record (3 paragraphs) from the operand pool ([OPERAND_POOL_NEXT],
; [OPERAND_POOL_LEFT] left), refilled 61h paragraphs at a time.
NEW_OPERAND:	cmp	word ptr ds:[OPERAND_POOL_LEFT], 0	;@0599C
	je	OPERAND_POOL_REFILL	;@059A1
; NEW_OPERAND_TAKE: NEW_OPERAND with the pool not empty: ES:BP = the next 3-paragraph record, cleared.
NEW_OPERAND_TAKE:	mov	ax, word ptr ds:[OPERAND_POOL_NEXT]	;@059A3
	call	far ptr HANDLE_ADDRESS	;@059A6
	mov	ax, 3	;@059AB
	add	word ptr ds:[OPERAND_POOL_NEXT], ax	;@059AE
	sub	word ptr ds:[OPERAND_POOL_LEFT], ax	;@059B2
; CLEAR_OPERAND: clear the operand record at ES:BP (14h words), its +10h byte set to 1.
CLEAR_OPERAND:	xor	ax, ax	;@059B6
	mov	di, bp	;@059B8
	mov	cx, 14h	;@059BA
	rep stosw	;@059BD
	mov	byte ptr es:[bp+OPND_SCALE], 1	;@059BF
	ret	;@059C4
; OPERAND_POOL_REFILL: refill the operand pool with a new 61h-paragraph block (chained on
; OPERAND_BLOCK_LIST), then go back to NEW_OPERAND_TAKE.
OPERAND_POOL_REFILL:	mov	ax, 61h	;@059C5
	mov	cx, ax	;@059C8
	call	far ptr ALLOC_BLOCK	;@059CA
	call	far ptr HANDLE_ADDRESS	;@059CF
	mov	word ptr es:[bp+OPOOL_PARAS], cx	;@059D4
	dec	cx	;@059D8
	mov	word ptr ds:[OPERAND_POOL_LEFT], cx	;@059D9
	mov	cx, word ptr ds:[OPERAND_BLOCK_LIST]	;@059DD
	mov	word ptr es:[bp+OPOOL_NEXT], cx	;@059E1
	mov	word ptr ds:[OPERAND_BLOCK_LIST], ax	;@059E5
	inc	ax	;@059E8
	mov	word ptr ds:[OPERAND_POOL_NEXT], ax	;@059E9
	jmp	NEW_OPERAND_TAKE	;@059EC

; NEW_MEMORY_OPERAND: a stand-in operand after a missing type or pointer expression (THIS and
; LABEL after "Missing or illegal type specifier", ERROR_NEED_POINTER_EXPR): a new operand passed
; through CHECK_POINTER_KIND and OPERAND_AS_POINTER; AL = 0.
NEW_MEMORY_OPERAND:	call	NEW_OPERAND	;@059EE
	call	CHECK_POINTER_KIND	;@059F1
	call	OPERAND_AS_POINTER	;@059F4
	xor	al, al	;@059F7
	ret	;@059F9
; NEW_OPERAND_AX_DX: ES:BP = a new operand with the value DX:AX (+0Ah, +0Ch).
NEW_OPERAND_AX_DX:	mov	bx, ax	;@059FA
	call	NEW_OPERAND	;@059FC
	mov	word ptr es:[bp+OPND_VALUE], bx	;@059FF
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@05A03
	ret	;@05A07

; SAME_VALUE: zero flag when the operand AX has the value of the record at ES:DI (an EQU's value
; checked again in a later pass). A short record compares OPND_VALUE, OPND_VALUE_HIGH and
; OPND_VALUE_TOP (an operand with OPND_FLAGS set differs); a kept-operand record compares all 28h
; bytes. The zero flag is also returned, without comparing, when the operand or the record refers
; to an undefined symbol (OPND_SYMBOL, VALUE_UNDEF, or the kept operand's +6).
SAME_VALUE:	mov	dx, si	;@05A08
	push	es	;@05A0A
	call	far ptr HANDLE_ADDRESS	;@05A0B
	mov	si, bp	;@05A10
	push	es	;@05A12
	pop	ds	;@05A13
	pop	es	;@05A14
	cmp	word ptr [si+OPND_SYMBOL], 0	;@05A15
	jne	@@2	;@05A19
	cmp	byte ptr es:[di], 0	;@05A1B
	je	@@1	;@05A1F
	cmp	word ptr es:[di+VALUE_UNDEF], 0	;@05A21
	jne	@@2	;@05A26
	cmp	word ptr [si+OPND_FLAGS], 0	;@05A28
	jne	@@3	;@05A2C
	mov	ax, word ptr [si+OPND_VALUE]	;@05A2E
	cmp	ax, word ptr es:[di+VALUE_LOW]	;@05A31
	jne	@@3	;@05A35
	mov	ax, word ptr [si+OPND_VALUE_HIGH]	;@05A37
	cmp	ax, word ptr es:[di+VALUE_HIGH]	;@05A3A
	jne	@@3	;@05A3E
	mov	al, byte ptr [si+OPND_VALUE_TOP]	;@05A40
	cmp	al, byte ptr es:[di+VALUE_TOP]	;@05A43
	jmp	short @@3	;@05A47
@@1:	mov	ax, word ptr es:[di+VALUE_LOW]	;@05A49
	call	far ptr HANDLE_ADDRESS	;@05A4D
	mov	di, bp	;@05A52
	cmp	word ptr es:[di+OPND_SYMBOL], 0	;@05A54
	jne	@@2	;@05A59
	mov	cx, 28h	;@05A5B
	repe cmpsb	;@05A5E
	mov	si, dx	;@05A60
	mov	ax, ss	;@05A62
	mov	ds, ax	;@05A64
	ret	;@05A66
@@2:	xor	al, al	;@05A67
@@3:	mov	si, dx	;@05A69
	push	ss	;@05A6B
	pop	ds	;@05A6C
	ret	;@05A6D
; STORE_VALUE_INDIRECT: the value record at ES:DI made the operand AX again in a later pass: a short record
; through STORE_VALUE, a whole one by copying AX over its kept operand.
STORE_VALUE_INDIRECT:	cmp	byte ptr es:[di], 0	;@05A6E
	jne	STORE_VALUE	;@05A72
	push	ax	;@05A74
	mov	ax, word ptr es:[di+VALUE_LOW]	;@05A75
	call	far ptr HANDLE_ADDRESS	;@05A79
	mov	di, bp	;@05A7E
	pop	ax	;@05A80

; COPY_OPERAND: copy the operand AX (14h words) to ES:0.
COPY_OPERAND:	mov	dx, si	;@05A81
	push	es	;@05A83
	call	far ptr HANDLE_ADDRESS	;@05A84
	mov	si, bp	;@05A89
	push	es	;@05A8B
	pop	ds	;@05A8C
	pop	es	;@05A8D
	mov	cx, 14h	;@05A8E
	rep movsw	;@05A91
	mov	si, dx	;@05A93
	push	ss	;@05A95
	pop	ds	;@05A96
	ret	;@05A97

; VALUE_SYMBOL, CLEAR_VALUE_SYMBOL: a value record's symbol (+6, or its operand's), and clearing
; it.
VALUE_SYMBOL:	cmp	byte ptr es:[di], 0	;@05A98
	je	@@1	;@05A9C
	mov	ax, word ptr es:[di+VALUE_UNDEF]	;@05A9E
	ret	;@05AA2
@@1:	push	es	;@05AA3
	push	bp	;@05AA4
	mov	ax, word ptr es:[di+VALUE_LOW]	;@05AA5
	call	far ptr HANDLE_ADDRESS	;@05AA9
	mov	ax, word ptr es:[bp+OPND_SYMBOL]	;@05AAE
	pop	bp	;@05AB2
	pop	es	;@05AB3
	ret	;@05AB4
CLEAR_VALUE_SYMBOL:	cmp	byte ptr es:[di], 0	;@05AB5
	je	@@1	;@05AB9
	mov	word ptr es:[di+VALUE_UNDEF], 0	;@05ABB
	ret	;@05AC1
@@1:	push	es	;@05AC2
	push	bp	;@05AC3
	mov	ax, word ptr es:[di+VALUE_LOW]	;@05AC4
	call	far ptr HANDLE_ADDRESS	;@05AC8
	mov	word ptr es:[bp+OPND_SYMBOL], 0	;@05ACD
	pop	bp	;@05AD3
	pop	es	;@05AD4
	ret	;@05AD5
; STORE_VALUE: keep the operand AX's value at ES:DI: a short record (flag 1,
; overflow byte, value, symbol) when its +4 is 0, else flag 0 and a copy in the kept-operand pool.
STORE_VALUE:	push	es	;@05AD6
	call	far ptr HANDLE_ADDRESS	;@05AD7
	push	es	;@05ADC
	pop	ds	;@05ADD
	pop	es	;@05ADE
	cmp	word ptr ds:[bp+OPND_FLAGS], 0	;@05ADF
	jne	@@1	;@05AE4
	mov	ax, word ptr ds:[bp+OPND_SYMBOL]	;@05AE6
	mov	word ptr es:[di+VALUE_UNDEF], ax	;@05AEA
	mov	ax, word ptr ds:[bp+OPND_VALUE]	;@05AEE
	mov	word ptr es:[di+VALUE_LOW], ax	;@05AF2
	mov	ax, word ptr ds:[bp+OPND_VALUE_HIGH]	;@05AF6
	mov	word ptr es:[di+VALUE_HIGH], ax	;@05AFA
	mov	al, byte ptr ds:[bp+OPND_VALUE_TOP]	;@05AFE
	mov	byte ptr es:[di+VALUE_TOP], al	;@05B02
	mov	byte ptr es:[di+VALUE_FORM], 1	;@05B06
	push	ss	;@05B0A
	pop	ds	;@05B0B
	ret	;@05B0C
@@1:	push	ss	;@05B0D
	pop	ds	;@05B0E
	mov	dx, ax	;@05B0F
	cmp	word ptr ds:[KEPT_OPERAND_LEFT], 0	;@05B11
	jne	@@2	;@05B16
	mov	ax, 3	;@05B18
	mov	cx, 0C0h	;@05B1B
	call	far ptr ALLOC_BLOCK	;@05B1E
	mov	word ptr ds:[KEPT_OPERAND_LEFT], cx	;@05B23
	mov	word ptr ds:[KEPT_OPERAND_NEXT], ax	;@05B27
@@2:	push	es	;@05B2A
	push	di	;@05B2B
	mov	ax, word ptr ds:[KEPT_OPERAND_NEXT]	;@05B2C
	push	ax	;@05B2F
	call	far ptr HANDLE_ADDRESS	;@05B30
	mov	di, bp	;@05B35
	mov	ax, 3	;@05B37
	add	word ptr ds:[KEPT_OPERAND_NEXT], ax	;@05B3A
	sub	word ptr ds:[KEPT_OPERAND_LEFT], ax	;@05B3E
	mov	ax, dx	;@05B42
	call	COPY_OPERAND	;@05B44
	pop	ax	;@05B47
	pop	di	;@05B48
	pop	es	;@05B49
	mov	word ptr es:[di+VALUE_LOW], ax	;@05B4A
	mov	byte ptr es:[di+VALUE_FORM], 0	;@05B4E
	ret	;@05B52

; STORE_VALUE, LOAD_VALUE: an operand's value kept in a symbol's data as a short record at ES:DI
; (a flag, the overflow byte, the value, its symbol), or a new operand made from one; a
; record with flag 0 points at a whole operand instead.
LOAD_VALUE:	mov	dx, si	;@05B53
	push	es	;@05B55
	push	di	;@05B56
	call	NEW_OPERAND	;@05B57
	pop	si	;@05B5A
	pop	ds	;@05B5B
	cmp	byte ptr [si], 0	;@05B5C
	je	@@1	;@05B5F
	mov	ax, word ptr [si+VALUE_UNDEF]	;@05B61
	mov	word ptr es:[bp+OPND_SYMBOL], ax	;@05B64
	mov	ax, word ptr [si+VALUE_LOW]	;@05B68
	mov	word ptr es:[bp+OPND_VALUE], ax	;@05B6B
	mov	ax, word ptr [si+VALUE_HIGH]	;@05B6F
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@05B72
	mov	al, byte ptr [si+VALUE_TOP]	;@05B76
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al	;@05B79
	jmp	short @@2	;@05B7D
@@1:	mov	di, bp	;@05B7F
	push	bp	;@05B81
	push	es	;@05B82
	mov	ax, word ptr [si+VALUE_LOW]	;@05B83
	call	far ptr HANDLE_ADDRESS	;@05B86
	mov	si, bp	;@05B8B
	push	es	;@05B8D
	pop	ds	;@05B8E
	pop	es	;@05B8F
	pop	bp	;@05B90
	mov	cx, 14h	;@05B91
	rep movsw	;@05B94
@@2:	push	ss	;@05B96
	pop	ds	;@05B97
	call	far ptr ADDRESS_HANDLE	;@05B98
	mov	si, dx	;@05B9D
	ret	;@05B9F

; REGISTER_INDEX: the register symbol AX as twice its number in the register table (carry when
; it is no register, or a 386 one without .386).
REGISTER_INDEX:	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@05BA0
	jb	@@1	;@05BA4
	cmp	ax, 58h	;@05BA6
	jae	@@1	;@05BA9
	test	word ptr ds:[MODE_FLAGS], 8	;@05BAB
	jne	@@3	;@05BB1
	cmp	ax, 3Ch	;@05BB3
	jb	@@2	;@05BB6
	cmp	ax, 54h	;@05BB8
	jb	@@3	;@05BBB
@@1:	stc	;@05BBD
	ret	;@05BBE
@@2:	cmp	ax, 10h	;@05BBF
	jae	@@1	;@05BC2
@@3:	clc	;@05BC4
	ret	;@05BC5
; RESOLVE_REGISTER_OPERAND: RESOLVE_OPERAND, then zero flag clear when the operand ES:BP is a memory
; reference or uses registers (+4 bits 80h, 40h).
RESOLVE_REGISTER_OPERAND:	call	RESOLVE_OPERAND	;@05BC6
	test	byte ptr es:[bp+OPND_FLAGS], 0C0h	;@05BC9
	ret	;@05BCE
; CHECK_UNDEFINED_OPERAND: an operand at ES:BP with a symbol at +6 (a forward reference) goes to
; NOTE_UNDEFINED; else nothing.
CHECK_UNDEFINED_OPERAND:	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@05BCF
	jne	@@1	;@05BD4
	ret	;@05BD6
@@1:	jmp	NOTE_UNDEFINED	;@05BD7
TYPE_OF_DISTANCE	db	0FFh, 0FFh, 0FEh	;@05BDA
; EVAL_TYPE: the value of TYPE: the operand's size (TYPE_SIZE of its kind and type, or of its PTR
; type when OPND_SIZE is 80h and OPND_STATE bit 6 is set); the kinds SHORT, NEAR and FAR (87h-89h)
; give 0FFFFh, 0FFFFh and 0FFFEh (TYPE_OF_DISTANCE), but only as the operand's own kind: a PTR
; type of SHORT, NEAR or FAR goes to TYPE_SIZE (1, 2, 4). The operand becomes a plain constant
; (size, flags, type, frame, segment, address kind, override and PTR type cleared).
EVAL_TYPE:	call	SET_LEFT_OPERAND	;@05BDD
	call	CHECK_POINTER_KIND	;@05BE0
	call	OPERAND_AS_POINTER	;@05BE3
	mov	bl, byte ptr es:[bp+OPND_SIZE]	;@05BE6
	mov	cx, word ptr es:[bp+OPND_TYPE]	;@05BEA
	cmp	bl, 80h	;@05BEE
	jne	@@1	;@05BF1
	test	byte ptr es:[bp+OPND_STATE], 40h	;@05BF3
	je	@@1	;@05BF8
	mov	bl, byte ptr es:[bp+OPND_PTR_SIZE]	;@05BFA
	and	bl, 7Fh	;@05BFE
	or	bl, 20h	;@05C01
	mov	cx, word ptr es:[bp+OPND_PTR_TYPE]	;@05C04
@@1:	sub	bl, 60h	;@05C08
	cmp	bl, 27h	;@05C0B
	jb	@@2	;@05C0E
	cmp	bl, 2Ah	;@05C10
	jae	@@2	;@05C13
	sub	bl, 27h	;@05C15
	xor	bh, bh	;@05C18
	mov	al, byte ptr cs:[bx+TYPE_OF_DISTANCE]	;@05C1A
	cbw	;@05C1F
	cwd	;@05C20
	mov	word ptr es:[bp+OPND_VALUE], ax	;@05C21
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@05C25
	mov	byte ptr es:[bp+OPND_VALUE_TOP], ah	;@05C29
	xor	ax, ax	;@05C2D
	jmp	short @@3	;@05C2F
@@2:	call	TYPE_SIZE	;@05C31
	mov	word ptr es:[bp+OPND_VALUE], ax	;@05C34
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@05C38
	xor	ax, ax	;@05C3C
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al	;@05C3E
@@3:	mov	byte ptr es:[bp+OPND_SIZE], 0	;@05C42
	mov	word ptr es:[bp+OPND_FLAGS], ax	;@05C47
	mov	word ptr es:[bp+OPND_TYPE], ax	;@05C4B
	mov	word ptr es:[bp+OPND_FRAME], ax	;@05C4F
	mov	word ptr es:[bp+OPND_SEGMENT], ax	;@05C53
	mov	byte ptr es:[bp+OPND_RELOC], al	;@05C57
	mov	word ptr es:[bp+OPND_OVERRIDE], ax	;@05C5B
	mov	byte ptr es:[bp+OPND_PTR_SIZE], al	;@05C5F
	mov	word ptr es:[bp+OPND_PTR_TYPE], ax	;@05C63
	jmp	LEFT_OPERAND_OK	;@05C67
; OPERAND_MARK_BRACKETED: the operand ES:BP marked as written in square brackets (OPND_STATE bit
; 7), after OP_BRACKET's "[...]"; AL = 0, zero flag. The bit makes SMALL and LARGE convert it to
; memory and draws the "Constant assumed to mean immediate constant" warning (formerly
; OPERAND_MARK_FINAL).
OPERAND_MARK_BRACKETED:	or	byte ptr es:[bp+OPND_STATE], 80h	;@05C6A
	xor	al, al	;@05C6F
	ret	;@05C71
; OPERAND_RESOLVE: PARSE_OPERAND's end for MASM mode: an offset,
; bracketed or type-only operand at ES:BP made a value or a memory reference.
OPERAND_RESOLVE:	mov	al, byte ptr es:[bp+OPND_STATE]	;@05C72
	test	al, 10h	;@05C76
	jne	@@5	;@05C78
	test	al, 20h	;@05C7A
	jne	@@6	;@05C7C
@@1:	mov	ax, word ptr es:[bp+OPND_FLAGS]	;@05C7E
@@2:	and	ax, 8040h	;@05C82
	cmp	ax, 8040h	;@05C85
	jne	@@3	;@05C88
	call	CONVERT_TO_MEMORY	;@05C8A
	test	byte ptr es:[bp+OPND_STATE], 40h	;@05C8D
	je	@@4	;@05C92
	and	byte ptr es:[bp+OPND_STATE], 0BFh	;@05C94
	mov	al, byte ptr es:[bp+OPND_PTR_SIZE]	;@05C99
	and	al, 7Fh	;@05C9D
	mov	byte ptr es:[bp+OPND_SIZE], al	;@05C9F
	mov	ax, word ptr es:[bp+OPND_PTR_TYPE]	;@05CA3
	mov	word ptr es:[bp+OPND_TYPE], ax	;@05CA7
@@3:	xor	al, al	;@05CAB
@@4:	ret	;@05CAD
@@5:	call	OPERAND_VALUE_FORM	;@05CAE
	xor	ax, ax	;@05CB1
	mov	word ptr es:[bp+OPND_PTR_TYPE], ax	;@05CB3
	mov	byte ptr es:[bp+OPND_PTR_SIZE], al	;@05CB7
	mov	ax, word ptr es:[bp+OPND_FLAGS]	;@05CBB
	and	byte ptr es:[bp+OPND_STATE], 2Fh	;@05CBF
	jmp	@@2	;@05CC4
@@6:	call	OPERAND_TO_TYPE	;@05CC6
	jmp	@@1	;@05CC9
; OPERAND_RESOLVE_2: PARSE_OPERAND_2's end: only a type-only operand (+5
; bit 5) is made its type (OPERAND_TO_TYPE); zero flag.
OPERAND_RESOLVE_2:	test	byte ptr es:[bp+OPND_STATE], 20h	;@05CCB
	jne	@@1	;@05CD0
	ret	;@05CD2
@@1:	call	OPERAND_TO_TYPE	;@05CD3
	xor	al, al	;@05CD6
	ret	;@05CD8

; CONVERT_TO_MEMORY: the operand ES:BP (the left operand) checked as a pointer and memory reference,
; then made a memory operand (MAKE_MEMORY_OPERAND).
CONVERT_TO_MEMORY:	call	SET_LEFT_OPERAND	;@05CD9
	call	CHECK_POINTER_KIND	;@05CDC
	call	OPERAND_AS_POINTER	;@05CDF
	call	MAKE_MEMORY_OPERAND	;@05CE2
	jmp	LEFT_OPERAND_OK	;@05CE5
; MAKE_MEMORY_OPERAND: make the operand ES:BP a memory operand: OPND_SIZE bit 7 cleared,
; OPND_FLAGS bit 7 set, and the address size bits of OPND_STATE (bits 0-1: 1 for 16-bit or SMALL,
; 2 for 32-bit or LARGE) moved to bits 2-3, bits 0-1 cleared.
MAKE_MEMORY_OPERAND:	and	byte ptr es:[bp+OPND_SIZE], 7Fh	;@05CE8
	or	byte ptr es:[bp+OPND_FLAGS], 80h	;@05CED
	mov	al, byte ptr es:[bp+OPND_STATE]	;@05CF2
	and	al, 3	;@05CF6
	shl	al, 1	;@05CF8
	shl	al, 1	;@05CFA
	and	byte ptr es:[bp+OPND_STATE], 0F0h	;@05CFC
	or	byte ptr es:[bp+OPND_STATE], al	;@05D01
	ret	;@05D05
; OPERAND_SMALL: the operator SMALL (under .386, both modes): the operand ES:BP gets the 16-bit
; address size (1) in OPND_STATE bits 0-1, made a memory operand first (CONVERT_TO_MEMORY) when it
; was written in brackets (OPND_STATE bit 7); AL = 0, zero flag (formerly OPERAND_NEAR).
OPERAND_SMALL:	test	byte ptr es:[bp+OPND_STATE], 80h	;@05D06
	je	@@1	;@05D0B
	call	CONVERT_TO_MEMORY	;@05D0D
@@1:	and	byte ptr es:[bp+OPND_STATE], 0FCh	;@05D10
	or	byte ptr es:[bp+OPND_STATE], 1	;@05D15
	xor	al, al	;@05D1A
	ret	;@05D1C
; OPERAND_LARGE: LARGE's operand: as OPERAND_SMALL with +5 low bits := 2.
OPERAND_LARGE:	test	byte ptr es:[bp+OPND_STATE], 80h	;@05D1D
	je	@@1	;@05D22
	call	CONVERT_TO_MEMORY	;@05D24
@@1:	and	byte ptr es:[bp+OPND_STATE], 0FCh	;@05D27
	or	byte ptr es:[bp+OPND_STATE], 2	;@05D2C
	xor	al, al	;@05D31
	ret	;@05D33
; OPERAND_MAKE_TYPE: MASM's SHORT operator: the left operand's kind (OPND_SIZE) set to 87h, SHORT.
OPERAND_MAKE_TYPE:	call	SET_LEFT_OPERAND	;@05D34
	mov	byte ptr es:[bp+OPND_SIZE], 87h	;@05D37
	jmp	LEFT_OPERAND_OK	;@05D3C
; OPERAND_MEMBER_ACCESS: MASM's "term.member", after EXPR_ADD has added the member: when the left
; operand is a type (OPND_SIZE bit 7), or a bracketed relocatable address with a register
; (OPND_FLAGS bits 6 and 2, OPND_STATE bit 7), and has a PTR type (OPND_STATE bit 6), that PTR
; type (OPERAND_TYPE_KIND of OPND_PTR_SIZE and OPND_PTR_TYPE) becomes its kind and type and the
; PTR type is cleared.
OPERAND_MEMBER_ACCESS:	call	SET_LEFT_OPERAND	;@05D3F
	test	byte ptr es:[bp+OPND_SIZE], 80h	;@05D42
	jne	@@1	;@05D47
	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@05D49
	je	@@2	;@05D4E
	test	byte ptr es:[bp+OPND_STATE], 80h	;@05D50
	je	@@2	;@05D55
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@05D57
	je	@@2	;@05D5C
@@1:	test	byte ptr es:[bp+OPND_STATE], 40h	;@05D5E
	je	@@2	;@05D63
	call	CHECK_POINTER_KIND	;@05D65
	call	OPERAND_AS_POINTER	;@05D68
	test	byte ptr es:[bp+OPND_STATE], 40h	;@05D6B
	je	@@2	;@05D70
	mov	al, byte ptr es:[bp+OPND_PTR_SIZE]	;@05D72
	mov	di, word ptr es:[bp+OPND_PTR_TYPE]	;@05D76
	call	OPERAND_TYPE_KIND	;@05D7A
	mov	byte ptr es:[bp+OPND_SIZE], al	;@05D7D
	mov	word ptr es:[bp+OPND_TYPE], di	;@05D81
	xor	ax, ax	;@05D85
	mov	word ptr es:[bp+OPND_PTR_TYPE], ax	;@05D87
	mov	byte ptr es:[bp+OPND_PTR_SIZE], al	;@05D8B
	and	byte ptr es:[bp+OPND_STATE], 0BFh	;@05D8F
@@2:	jmp	LEFT_OPERAND_OK	;@05D94

; OPERAND_TYPE_KIND: the kind AL and type DI of a type, returned in AL and DI: in MASM mode a
; structure (AL 8Ah) whose size has a plain size code (TYPE_SIZE, then SIZE_FROM_TYPE) becomes
; that size kind (code + 80h) with DI 0; otherwise they are unchanged. (A size of 64K or more
; would return with BX still pushed: 05937 jumps past the pop at 0593C.)
OPERAND_TYPE_KIND:	cmp	al, 8Ah	;@05D97
	jne	@@2	;@05D99
	test	word ptr ds:[MODE_FLAGS], 1000h	;@05D9B
	jne	@@2	;@05DA1
	push	bx	;@05DA3
	mov	bl, al	;@05DA4
	mov	cx, di	;@05DA6
	push	bx	;@05DA8
	push	di	;@05DA9
	call	TYPE_SIZE	;@05DAA
	pop	di	;@05DAD
	pop	bx	;@05DAE
	and	dx, dx	;@05DAF
	jne	@@1	;@05DB1
	call	SIZE_FROM_TYPE	;@05DB3
	pop	bx	;@05DB6
	and	al, al	;@05DB7
	je	@@1	;@05DB9
	or	al, 80h	;@05DBB
	xor	di, di	;@05DBD
	jmp	short @@2	;@05DBF
@@1:	mov	al, 8Ah	;@05DC1
@@2:	ret	;@05DC3
; OPERAND_PTR_MASM: MASM's "type PTR expression" (from PTR_OPERAND, reached when PTR follows a
; term): the size type of the left operand given to the right one (a structure's size, overrides
; kept). In a trial parse, unless MODE_FLAGS bit 2000h is set, the trial is given up at once
; (carry, SP from TRIAL_PARSE_SP) (formerly TRIAL_FAIL_OR_SHORT).
OPERAND_PTR_MASM:	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0	;@05DC4
	je	@@1	;@05DC9
	test	word ptr ds:[MODE_FLAGS], 2000h	;@05DCB
	jne	@@1	;@05DD1
	stc	;@05DD3
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]	;@05DD4
	ret	;@05DD8
@@1:	call	SET_OPERANDS	;@05DD9
	and	byte ptr es:[bp+OPND_STATE], 0EFh	;@05DDC
	test	byte ptr es:[bp+OPND_SIZE], 80h	;@05DE1
	jne	@@3	;@05DE6
	call	INHERIT_OVERRIDE_CHECK	;@05DE8
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@05DEB
	mov	cx, word ptr es:[bp+OPND_FLAGS]	;@05DEF
	and	cx, 8040h	;@05DF3
	cmp	cx, 40h	;@05DF7
	je	@@2	;@05DFA
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@05DFC
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@05E00
	call	SIZE_FROM_TYPE	;@05E04
	or	al, 80h	;@05E07
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@05E09
	or	byte ptr es:[bp+OPND_STATE], 40h	;@05E0D
	mov	byte ptr es:[bp+OPND_PTR_SIZE], al	;@05E12
	mov	word ptr es:[bp+OPND_PTR_TYPE], 0	;@05E16
@@2:	jmp	RIGHT_OPERAND_OK	;@05E1C
@@3:	test	byte ptr es:[bp+OPND_STATE], 20h	;@05E1F
	je	@@4	;@05E24
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@05E26
	cmp	al, 87h	;@05E2A
	jb	@@4	;@05E2C
	cmp	al, 8Ah	;@05E2E
	jae	@@4	;@05E30
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@05E32
	test	word ptr es:[bp+OPND_VALUE], 8000h	;@05E36
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@05E3C
	jne	@@4	;@05E40
	and	byte ptr es:[bp+OPND_STATE], 0DFh	;@05E42
	xor	ax, ax	;@05E47
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], ax	;@05E49
	mov	word ptr es:[bp+OPND_ASSUME_REG], ax	;@05E4D
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], ax	;@05E51
@@4:	call	INHERIT_OVERRIDE_CHECK	;@05E55
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@05E58
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@05E5C
	call	SIZE_FROM_TYPE	;@05E60
	or	al, 80h	;@05E63
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@05E65
	mov	byte ptr es:[bp+OPND_SIZE], al	;@05E69
	xor	ax, ax	;@05E6D
	mov	byte ptr es:[bp+OPND_PTR_SIZE], al	;@05E6F
	mov	word ptr es:[bp+OPND_PTR_TYPE], ax	;@05E73
	mov	word ptr es:[bp+OPND_TYPE], ax	;@05E77
	and	byte ptr es:[bp+OPND_STATE], 0BFh	;@05E7B
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@05E80
	test	byte ptr es:[bp+OPND_SIZE], 80h	;@05E84
	jne	@@5	;@05E89
	jmp	RIGHT_OPERAND_OK	;@05E8B
@@5:	mov	ax, word ptr es:[bp+OPND_OVERRIDE]	;@05E8E
	mov	cx, word ptr es:[bp+OPND_FRAME]	;@05E92
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@05E96
	mov	word ptr es:[bp+OPND_OVERRIDE], ax	;@05E9A
	mov	word ptr es:[bp+OPND_FRAME], cx	;@05E9E
	jmp	RIGHT_OPERAND_OK	;@05EA2
; OPERAND_PTR_MEMORY: Ideal mode's "type PTR expression" (also a type directly followed by an
; expression): the left operand is the type, the right the expression, which is first checked as
; a pointer and memory reference (CHECK_POINTER_KIND, OPERAND_AS_POINTER); on to OPERAND_PTR_DONE.
OPERAND_PTR_MEMORY:	call	SET_OPERANDS	;@05EA5
	call	CHECK_POINTER_KIND	;@05EA8
	call	OPERAND_AS_POINTER	;@05EAB
; OPERAND_PTR_DONE: the left operand's kind and type (+0, +2) given to the right one,
; whose +25h and +1Ch are cleared.
OPERAND_PTR_DONE:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@05EAE
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@05EB2
	mov	cx, word ptr es:[bp+OPND_TYPE]	;@05EB6
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@05EBA
	mov	byte ptr es:[bp+OPND_SIZE], al	;@05EBE
	mov	word ptr es:[bp+OPND_TYPE], cx	;@05EC2
	xor	ax, ax	;@05EC6
	mov	byte ptr es:[bp+OPND_PTR_SIZE], al	;@05EC8
	mov	word ptr es:[bp+OPND_PTR_TYPE], ax	;@05ECC
	jmp	RIGHT_OPERAND_OK	;@05ED0
; OPERAND_TYPE_HIGH: Ideal's "type HIGH expression": the right operand's offset moved up by its
; size less the type's, then OPERAND_PTR_DONE.
OPERAND_TYPE_HIGH:	call	SET_OPERANDS	;@05ED3
	call	NEED_TYPE_KIND_2	;@05ED6
	call	OPERAND_AS_POINTER	;@05ED9
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@05EDC
	call	NEED_TYPE_KIND_2	;@05EE0
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@05EE3
	mov	bl, byte ptr es:[bp+OPND_SIZE]	;@05EE7
	sub	bl, 80h	;@05EEB
	mov	cx, word ptr es:[bp+OPND_TYPE]	;@05EEE
	call	TYPE_SIZE	;@05EF2
	push	ax	;@05EF5
	push	dx	;@05EF6
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@05EF7
	mov	bl, byte ptr es:[bp+OPND_SIZE]	;@05EFB
	sub	bl, 80h	;@05EFF
	mov	cx, word ptr es:[bp+OPND_TYPE]	;@05F02
	call	TYPE_SIZE	;@05F06
	pop	cx	;@05F09
	pop	bx	;@05F0A
	sub	ax, bx	;@05F0B
	sbb	dx, cx	;@05F0D
	jb	@@1	;@05F0F
	add	word ptr es:[bp+OPND_VALUE], ax	;@05F11
	adc	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@05F15
	adc	byte ptr es:[bp+OPND_VALUE_TOP], 0	;@05F19
	call	CHECK_VALUE_SIGN	;@05F1E
@@1:	jmp	OPERAND_PTR_DONE	;@05F21
; OPERAND_TYPE_LOW: Ideal's "type LOW expression": both checked as types; OPERAND_PTR_DONE.
OPERAND_TYPE_LOW:	call	SET_OPERANDS	;@05F23
	call	NEED_TYPE_KIND_2	;@05F26
	call	OPERAND_AS_POINTER	;@05F29
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@05F2C
	call	NEED_TYPE_KIND_2	;@05F30
	jmp	OPERAND_PTR_DONE	;@05F33

; TYPE_UNKNOWN: the type keyword UNKNOWN as an expression term (before an operand, as in UNKNOWN
; PTR): a new operand of kind 80h (NEW_OPERAND_KIND).
TYPE_UNKNOWN:	mov	bl, 80h	;@05F36
	jmp	short NEW_OPERAND_KIND	;@05F38

; TYPE_BYTE: the type keyword BYTE as an expression term (before an operand, as in BYTE PTR): a
; new operand of kind 81h (NEW_OPERAND_KIND).
TYPE_BYTE:	mov	bl, 81h	;@05F3A
	jmp	short NEW_OPERAND_KIND	;@05F3C

; TYPE_CODEPTR: the type keyword CODEPTR as an expression term (before an operand): DWORD (kind
; 83h) when MODEL_AND_LANGUAGE bit 1 (far code) is set, else WORD (82h).
TYPE_CODEPTR:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 2	;@05F3E
	jne	TYPE_DWORD	;@05F43
	jmp	short TYPE_WORD	;@05F45

; TYPE_DATAPTR: the type keyword DATAPTR as an expression term (before an operand): DWORD (kind
; 83h) when MODEL_AND_LANGUAGE bit 3 (far data) is set, else WORD (82h).
TYPE_DATAPTR:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 8	;@05F47
	jne	TYPE_DWORD	;@05F4C

; TYPE_WORD: the type keyword WORD as an expression term (before an operand, as in WORD PTR): a
; new operand of kind 82h (NEW_OPERAND_KIND).
TYPE_WORD:	mov	bl, 82h	;@05F4E
	jmp	short NEW_OPERAND_KIND	;@05F50

; TYPE_DWORD: the type keyword DWORD as an expression term (before an operand, as in DWORD PTR): a
; new operand of kind 83h (NEW_OPERAND_KIND).
TYPE_DWORD:	mov	bl, 83h	;@05F52
	jmp	short NEW_OPERAND_KIND	;@05F54

; TYPE_QWORD: the type keyword QWORD as an expression term (before an operand, as in QWORD PTR): a
; new operand of kind 84h (NEW_OPERAND_KIND).
TYPE_QWORD:	mov	bl, 84h	;@05F56
	jmp	short NEW_OPERAND_KIND	;@05F58

; TYPE_PWORD: the type keywords PWORD and FWORD as expression terms (before an operand, as in
; PWORD PTR): a new operand of kind 85h (NEW_OPERAND_KIND).
TYPE_PWORD:	mov	bl, 85h	;@05F5A
	jmp	short NEW_OPERAND_KIND	;@05F5C

; TYPE_TBYTE: the type keyword TBYTE as an expression term (before an operand, as in TBYTE PTR): a
; new operand of kind 86h (NEW_OPERAND_KIND).
TYPE_TBYTE:	mov	bl, 86h	;@05F5E
	jmp	short NEW_OPERAND_KIND	;@05F60

; TYPE_SHORT: the type keyword SHORT as an expression term (before an operand): a new operand of
; kind 87h (NEW_OPERAND_KIND).
TYPE_SHORT:	mov	bl, 87h	;@05F62
	jmp	short NEW_OPERAND_KIND	;@05F64

; TYPE_PROC: the type keyword PROC as an expression term (before an operand): FAR (kind 89h) when
; MODEL_AND_LANGUAGE bit 1 (far code) is set, else NEAR (88h); also the default distance of a PROC
; statement without a type (0E129, 0E169).
TYPE_PROC:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 2	;@05F66
	jne	@@1	;@05F6B
TYPE_NEAR	label	near
	mov	bl, 88h	;@05F6D
	jmp	short NEW_OPERAND_KIND	;@05F6F
TYPE_FAR	label	near
@@1:	mov	bl, 89h	;@05F71
; NEW_OPERAND_KIND: the type keywords' shared tail: ES:BP = a new operand of the kind BL; zero flag.
NEW_OPERAND_KIND:	call	NEW_OPERAND	;@05F73
	mov	byte ptr es:[bp+OPND_SIZE], bl	;@05F76
	xor	al, al	;@05F7A
	ret	;@05F7C
; OPERAND_STRUC_TYPE: from EXPR_TYPE_PREFIX, a structure name as a type: ES:BP = a new operand of
; kind 8Ah with the structure AX in OPND_TYPE (+2), its use noted for the cross-reference.
OPERAND_STRUC_TYPE:	push	ax	;@05F7D
	call	NEW_OPERAND	;@05F7E
	pop	ax	;@05F81
	mov	byte ptr es:[bp+OPND_SIZE], 8Ah	;@05F82
	mov	word ptr es:[bp+OPND_TYPE], ax	;@05F87
	mov	bx, ax	;@05F8B
	call	XREF_NOTE_USE	;@05F8D
	xor	al, al	;@05F90
	ret	;@05F92
; OPERAND_SIZED_TYPE: a record name as a type: ES:BP = a new operand of the record AX's default type kind
; (RECORD_TYPE_INFO's BL less 0A0h).
OPERAND_SIZED_TYPE:	call	far ptr HANDLE_ADDRESS	;@05F93
	call	RECORD_TYPE_INFO	;@05F98
	push	bx	;@05F9B
	call	NEW_OPERAND	;@05F9C
	pop	bx	;@05F9F
	sub	bl, 0A0h	;@05FA0
	mov	byte ptr es:[bp+OPND_SIZE], bl	;@05FA3
	xor	al, al	;@05FA7
	ret	;@05FA9
; OPERAND_UNDEFINED_TYPE: a name as a type not yet known: ES:BP = a new operand with the symbol AX
; at +6 (a forward reference; the line marked in pass 1).
OPERAND_UNDEFINED_TYPE:	mov	bx, ax	;@05FAA
	call	NEW_OPERAND	;@05FAC
	mov	word ptr es:[bp+OPND_SYMBOL], bx	;@05FAF
	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@05FB3
	jne	@@1	;@05FB8
	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@05FBA
@@1:	xor	al, al	;@05FBF
	ret	;@05FC1

; OPERAND_DOT_MEMBER: a ".member" applied to the left operand (its structure's member found).
OPERAND_DOT_MEMBER:	mov	word ptr ds:[MIDDLE_OPERAND], ax	;@05FC2
	call	SET_LEFT_OPERAND	;@05FC5
	call	NEED_TYPE_KIND	;@05FC8
	call	OPERAND_AS_POINTER	;@05FCB
	cmp	byte ptr es:[bp+OPND_SIZE], 8Ah	;@05FCE
	jne	@@1	;@05FD3
	mov	ax, word ptr es:[bp+OPND_TYPE]	;@05FD5
	call	far ptr HANDLE_ADDRESS	;@05FD9
	mov	ax, word ptr ds:[MIDDLE_OPERAND]	;@05FDE
	call	FIND_STRUC_MEMBER	;@05FE1
	je	@@2	;@05FE4
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@05FE6
	sub	bl, 0A0h	;@05FEA
	mov	byte ptr es:[bp+OPND_SIZE], bl	;@05FED
	mov	word ptr es:[bp+OPND_TYPE], cx	;@05FF1
	add	word ptr es:[bp+OPND_VALUE], ax	;@05FF5
	adc	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@05FF9
	call	CHECK_VALUE_SIGN	;@05FFD
@@1:	jmp	LEFT_OPERAND_OK	;@06000
@@2:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@06003
	mov	ax, word ptr es:[bp+OPND_TYPE]	;@06007
	mov	word ptr es:[bp+OPND_SYMBOL], ax	;@0600B
	call	NOTE_UNDEFINED	;@0600F
	jmp	LEFT_OPERAND_OK	;@06012

; TRIAL_FAIL_OR_COLON: the "segment:" override operator (Ideal and MASM); in a trial parse, unless
; MODE_FLAGS bit 2000h is set, the trial is given up at once (carry, SP from TRIAL_PARSE_SP).
TRIAL_FAIL_OR_COLON:	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0	;@06015
	je	@@1	;@0601A
	test	word ptr ds:[MODE_FLAGS], 2000h	;@0601C
	jne	@@1	;@06022
	stc	;@06024
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]	;@06025
	ret	;@06029
@@1:	call	SET_OPERANDS	;@0602A
	test	byte ptr es:[bp+OPND_STATE], 10h	;@0602D
	je	@@2	;@06032
	call	OPERAND_VALUE_FORM	;@06034
	and	byte ptr es:[bp+OPND_STATE], 0EFh	;@06037
@@2:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0603C
	call	NEED_SCALAR	;@06040
	call	CHECK_OVERRIDE_OPERAND	;@06043
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@06046
	test	byte ptr es:[bp+OPND_SIZE], 80h	;@0604A
	jne	@@3	;@0604F
	test	word ptr ds:[MODE_FLAGS], 1000h	;@06051
	jne	@@3	;@06057
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@06059
	jne	@@3	;@0605E
	call	@@3	;@06060
	and	byte ptr es:[bp+OPND_FLAGS], 0FBh	;@06063
	and	byte ptr es:[bp+OPND_SIZE], 7Fh	;@06068
	xor	ax, ax	;@0606D
	mov	word ptr es:[bp+OPND_OVERRIDE], ax	;@0606F
	mov	word ptr es:[bp+OPND_FRAME], ax	;@06073
	mov	word ptr es:[bp+OPND_SEGMENT], ax	;@06077
	mov	byte ptr es:[bp+OPND_RELOC], al	;@0607B
	ret	;@0607F
@@3:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@06080
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@06084
	test	al, 4	;@06088
	je	@@4	;@0608A
	test	al, 40h	;@0608C
	jne	@@5	;@0608E
	mov	al, byte ptr es:[bp+OPND_RELOC]	;@06090
	and	al, 7	;@06094
	cmp	al, 4	;@06096
	jne	@@5	;@06098
@@4:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0609A
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@0609E
	je	@@6	;@060A3
	mov	al, byte ptr es:[bp+OPND_RELOC]	;@060A5
	and	al, 7	;@060A9
	cmp	al, 4	;@060AB
	jb	@@6	;@060AD
	test	word ptr ds:[MODE_FLAGS], 1000h	;@060AF
	je	@@7	;@060B5
@@5:	mov	cx, 69h	;@060B7
	call	ERROR_REPORT_CLEAR	;@060BA
@@6:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@060BD
	call	CHECK_POINTER_KIND	;@060C1
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@060C4
	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@060C8
	je	@@8	;@060CD
	mov	ax, word ptr es:[bp+OPND_BASE]	;@060CF
	call	IS_REGISTER_SYMBOL	;@060D3
	je	@@9	;@060D6
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@060D8
	mov	word ptr es:[bp+OPND_OVERRIDE], 0	;@060DC
	mov	cx, 1Fh	;@060E2
	call	ERROR_REPORT_IF	;@060E5
@@7:	jmp	RIGHT_OPERAND_OK	;@060E8
@@8:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@060EB
	mov	word ptr es:[bp+OPND_OVERRIDE], 0	;@060EF
	jmp	short @@11	;@060F5
@@9:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@060F7
	mov	word ptr es:[bp+OPND_OVERRIDE], ax	;@060FB
	mov	word ptr es:[bp+OPND_ASSUME_REG], ax	;@060FF
	call	far ptr HANDLE_ADDRESS	;@06103
	call	SYMBOL_CURRENT_VALUE	;@06108
	call	far ptr HANDLE_ADDRESS	;@0610B
	mov	di, bp	;@06110
	push	es	;@06112
	pop	ds	;@06113
	les	bp, dword ptr ss:[LEFT_OPERAND]	;@06114
	mov	ax, word ptr [di+OPND_SYMBOL]	;@06119
	mov	word ptr es:[bp+OPND_SYMBOL], ax	;@0611C
	and	ax, ax	;@06120
	je	@@10	;@06122
	push	ds	;@06124
	push	di	;@06125
	push	ss	;@06126
	pop	ds	;@06127
	call	NOTE_UNDEFINED	;@06128
	pop	di	;@0612B
	pop	ds	;@0612C
@@10:	mov	ax, word ptr [di+OPND_VALUE]	;@0612D
	add	word ptr es:[bp+OPND_VALUE], ax	;@06130
	mov	ax, word ptr [di+OPND_VALUE_HIGH]	;@06134
	adc	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@06137
	mov	al, byte ptr [di+OPND_VALUE_TOP]	;@0613B
	adc	byte ptr es:[bp+OPND_VALUE_TOP], al	;@0613E
	mov	al, byte ptr [di+OPND_FLAGS]	;@06142
	and	al, 4	;@06145
	or	byte ptr es:[bp+OPND_FLAGS], al	;@06147
	mov	al, byte ptr [di+OPND_RELOC]	;@0614B
	mov	byte ptr es:[bp+OPND_RELOC], al	;@0614E
	mov	ax, word ptr [di+OPND_STRUC]	;@06152
	mov	word ptr es:[bp+OPND_STRUC], ax	;@06155
	mov	ax, word ptr [di+OPND_FRAME]	;@06159
	mov	word ptr es:[bp+OPND_FRAME], ax	;@0615C
	mov	ax, word ptr [di+OPND_SEGMENT]	;@06160
	mov	word ptr es:[bp+OPND_SEGMENT], ax	;@06163
	push	ss	;@06167
	pop	ds	;@06168
	call	CHECK_VALUE_SIGN	;@06169
@@11:	mov	di, word ptr ds:[LEFT_OPERAND]	;@0616C
	mov	ax, word ptr ds:[LEFT_OPERAND+2]	;@06170
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@06173
	call	OPERAND_TO_POINTER	;@06177
	call	OPERAND_FRAME	;@0617A
	jmp	RIGHT_OPERAND_OK	;@0617D
; EVAL_SYMTYPE: SYMTYPE's value: SYMTYPE_BITS on the left operand, its +6 symbol (the
; forward-reference mark) kept (formerly OPERAND_OVERRIDE_KEEP).
EVAL_SYMTYPE:	call	SET_LEFT_OPERAND	;@06180
	push	word ptr es:[bp+OPND_SYMBOL]	;@06183
	call	SYMTYPE_BITS	;@06187
	pop	word ptr es:[bp+OPND_SYMBOL]	;@0618A
	jmp	LEFT_OPERAND_OK	;@0618E
; EVAL_DOT_TYPE: .TYPE's value: SYMTYPE_BITS on the left operand (its .TYPE bits).
EVAL_DOT_TYPE:	call	SET_LEFT_OPERAND	;@06191
	call	SYMTYPE_BITS	;@06194
	jmp	LEFT_OPERAND_OK	;@06197

; SYMTYPE_BITS: the SYMTYPE/.TYPE attribute byte of the operand ES:BP (the left operand) made its
; value (callers EVAL_SYMTYPE and EVAL_DOT_TYPE): 0 while it names an undefined symbol
; (OPND_SYMBOL); else the MASM bits 20h defined, 1 code (a SHORT, NEAR or FAR type, 87h-89h),
; 2 data, 4 constant, 8 direct address, 10h register, and 80h for an address in an external
; symbol (IS_EXTERNAL_SYMBOL).
SYMTYPE_BITS:	xor	cl, cl	;@0619A
	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@0619C
	jne	@@9	;@061A1
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@061A3
	je	@@1	;@061A8
	mov	ax, word ptr es:[bp+OPND_SEGMENT]	;@061AA
	call	IS_EXTERNAL_SYMBOL	;@061AE
	je	@@1	;@061B1
	or	cl, 80h	;@061B3
@@1:	mov	al, byte ptr es:[bp+OPND_SIZE]	;@061B6
	test	al, 80h	;@061BA
	je	@@5	;@061BC
	cmp	al, 87h	;@061BE
	jb	@@3	;@061C0
	cmp	al, 8Ah	;@061C2
	jae	@@3	;@061C4
	test	byte ptr es:[bp+OPND_STATE], 10h	;@061C6
	je	@@2	;@061CB
	or	cl, 4	;@061CD
@@2:	or	cl, 21h	;@061D0
	jmp	short @@9	;@061D3
@@3:	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@061D5
	jne	@@6	;@061DA
	test	byte ptr es:[bp+OPND_STATE], 10h	;@061DC
	jne	@@4	;@061E1
	or	cl, 2Ah	;@061E3
	jmp	short @@9	;@061E6
@@4:	or	cl, 26h	;@061E8
	jmp	short @@9	;@061EB
@@5:	mov	al, byte ptr es:[bp+OPND_RELOC]	;@061ED
	and	al, 7	;@061F1
	cmp	al, 4	;@061F3
	jne	@@7	;@061F5
@@6:	or	cl, 20h	;@061F7
	jmp	short @@9	;@061FA
@@7:	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@061FC
	jne	@@8	;@06201
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@06203
	jne	@@9	;@06208
	or	cl, 24h	;@0620A
	jmp	short @@9	;@0620D
@@8:	test	word ptr es:[bp+OPND_FLAGS], 8080h	;@0620F
	jne	@@6	;@06215
	or	cl, 30h	;@06217
@@9:	push	cx	;@0621A
	call	CLEAR_OPERAND	;@0621B
	pop	cx	;@0621E
	mov	byte ptr es:[bp+OPND_VALUE], cl	;@0621F
	jmp	LEFT_OPERAND_OK	;@06223

; EXPR_OR, EXPR_XOR, EXPR_AND, EXPR_NOT: the bitwise operators on the operands at [LEFT_OPERAND] and
; [RIGHT_OPERAND] (NOT: on one).
EXPR_OR:	call	SCALAR_OPERANDS	;@06226
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@06229
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@0622D
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]	;@06231
	mov	dl, byte ptr es:[bp+OPND_VALUE_TOP]	;@06235
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@06239
	or	word ptr es:[bp+OPND_VALUE], ax	;@0623D
	or	word ptr es:[bp+OPND_VALUE_HIGH], bx	;@06241
	or	byte ptr es:[bp+OPND_VALUE_TOP], dl	;@06245
	jmp	INHERIT_TYPE_JUMP	;@06249
EXPR_XOR:	call	SCALAR_OPERANDS	;@0624C
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0624F
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@06253
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]	;@06257
	mov	dl, byte ptr es:[bp+OPND_VALUE_TOP]	;@0625B
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0625F
	xor	word ptr es:[bp+OPND_VALUE], ax	;@06263
	xor	word ptr es:[bp+OPND_VALUE_HIGH], bx	;@06267
	xor	byte ptr es:[bp+OPND_VALUE_TOP], dl	;@0626B
	jmp	INHERIT_TYPE_JUMP	;@0626F
EXPR_AND:	call	SCALAR_OPERANDS	;@06272
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@06275
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@06279
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]	;@0627D
	mov	dl, byte ptr es:[bp+OPND_VALUE_TOP]	;@06281
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@06285
	and	word ptr es:[bp+OPND_VALUE], ax	;@06289
	and	word ptr es:[bp+OPND_VALUE_HIGH], bx	;@0628D
	and	byte ptr es:[bp+OPND_VALUE_TOP], dl	;@06291
	jmp	INHERIT_TYPE_JUMP	;@06295
; EXPR_NOT: NOT on the left operand (a scalar, absolute value): its bits inverted.
EXPR_NOT:	call	SET_LEFT_OPERAND	;@06298
	call	NEED_SCALAR	;@0629B
	call	CHECK_OPERAND_SIZE	;@0629E
	call	NEED_ABSOLUTE	;@062A1
	not	word ptr es:[bp+OPND_VALUE]	;@062A4
	not	word ptr es:[bp+OPND_VALUE_HIGH]	;@062A8
	not	byte ptr es:[bp+OPND_VALUE_TOP]	;@062AC
	jmp	LEFT_OPERAND_OK	;@062B0

; EXPR_EQ, EXPR_NE, EXPR_LT, EXPR_LE, EXPR_GT, EXPR_GE: compare the operands at [LEFT_OPERAND] and
; [RIGHT_OPERAND] (their difference, through EXPR_SUB): true is FFFFFFFFh, false 0 (SET_TRUTH).
EXPR_EQ:	call	EXPR_SUB	;@062B3
	call	SCALAR_LEFT_2	;@062B6
	call	DIFFERENCE_FLAGS	;@062B9
	mov	ax, 0FFFFh	;@062BC
	je	@@1	;@062BF
	xor	ax, ax	;@062C1
@@1:	jmp	short SET_TRUTH	;@062C3
EXPR_NE:	call	EXPR_SUB	;@062C5
	call	SCALAR_LEFT_2	;@062C8
	call	DIFFERENCE_FLAGS	;@062CB
	mov	ax, 0FFFFh	;@062CE
	jne	@@1	;@062D1
	xor	ax, ax	;@062D3
@@1:	jmp	short SET_TRUTH	;@062D5
EXPR_LT:	call	EXPR_SUB	;@062D7
	call	SCALAR_LEFT	;@062DA
	call	DIFFERENCE_FLAGS	;@062DD
	mov	ax, 0FFFFh	;@062E0
	jb	@@1	;@062E3
	xor	ax, ax	;@062E5
@@1:	jmp	short SET_TRUTH	;@062E7
EXPR_LE:	call	EXPR_SUB	;@062E9
	call	SCALAR_LEFT_2	;@062EC
	call	DIFFERENCE_FLAGS	;@062EF
	mov	ax, 0FFFFh	;@062F2
	jbe	@@1	;@062F5
	xor	ax, ax	;@062F7
@@1:	jmp	short SET_TRUTH	;@062F9
EXPR_GT:	call	EXPR_SUB	;@062FB
	call	SCALAR_LEFT	;@062FE
	call	DIFFERENCE_FLAGS	;@06301
	mov	ax, 0FFFFh	;@06304
	ja	@@1	;@06307
	xor	ax, ax	;@06309
@@1:	jmp	short SET_TRUTH	;@0630B
EXPR_GE:	call	EXPR_SUB	;@0630D
	call	SCALAR_LEFT_2	;@06310
	call	DIFFERENCE_FLAGS	;@06313
	mov	ax, 0FFFFh	;@06316
	jae	@@1	;@06319
	xor	ax, ax	;@0631B
@@1:	jmp	short SET_TRUTH	;@0631D
; SET_TRUTH: the comparisons' shared tail (SET_TRUTH): the left operand's value := AX (FFFFFFFFh
; true, 0 false), its sign byte AL.
SET_TRUTH:	mov	word ptr es:[bp+OPND_VALUE], ax	;@0631F
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@06323
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al	;@06327
	jmp	LEFT_OPERAND_OK	;@0632B

; DIFFERENCE_FLAGS: the flags of the difference EXPR_SUB left in the operand ES:BP, for the
; comparisons. A nonzero difference (only the low word is tested unless Ideal mode or .386,
; MODE_FLAGS 1008h) gives ZF clear and CF = the sign (bit 0 of OPND_VALUE_TOP). A zero one clears
; OPND_FLAGS bits 4-6 and the registers decide, CF clear: none, ZF set; a scaled one (bit 5) or a
; base without an index, ZF clear; a base and an index, ZF from comparing OPND_BASE with
; OPND_INDEX.
DIFFERENCE_FLAGS:	mov	ax, word ptr es:[bp+OPND_VALUE]	;@0632E
	test	word ptr ds:[MODE_FLAGS], 1008h	;@06332
	jne	@@1	;@06338
	and	ax, ax	;@0633A
	jmp	short @@2	;@0633C
@@1:	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@0633E
@@2:	je	@@3	;@06342
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]	;@06344
	rcr	al, 1	;@06348
	ret	;@0634A
@@3:	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@0634B
	and	byte ptr es:[bp+OPND_FLAGS], 8Fh	;@0634F
	test	al, 20h	;@06354
	jne	@@5	;@06356
	test	al, 40h	;@06358
	je	@@5	;@0635A
	test	al, 10h	;@0635C
	je	@@4	;@0635E
	mov	ax, word ptr es:[bp+OPND_BASE]	;@06360
	cmp	ax, word ptr es:[bp+OPND_INDEX]	;@06364
	clc	;@06368
	ret	;@06369
@@4:	xor	al, al	;@0636A
	dec	al	;@0636C
@@5:	clc	;@0636E
	ret	;@0636F

; EXPR_ADD: the sum of the operands at [LEFT_OPERAND] and [RIGHT_OPERAND]: two relocatable quantities cannot
; be added.
EXPR_ADD:	call	SET_OPERANDS	;@06370
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@06373
	test	byte ptr es:[bp+OPND_SIZE], 80h	;@06377
	jne	@@1	;@0637C
	call	NEED_SCALAR	;@0637E
	call	ERROR_IF_MEMORY	;@06381
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@06384
	test	byte ptr es:[bp+OPND_SIZE], 80h	;@06388
	jne	@@4	;@0638D
	call	NEED_SCALAR	;@0638F
	call	ERROR_IF_MEMORY	;@06392
	call	SAME_SIZE_IF_KNOWN	;@06395
	jmp	short @@5	;@06398
@@1:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0639A
	test	byte ptr es:[bp+OPND_SIZE], 80h	;@0639E
	jne	@@3	;@063A3
@@2:	call	NEED_SCALAR	;@063A5
	call	CHECK_OPERAND_SIZE	;@063A8
	call	ERROR_IF_MEMORY	;@063AB
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@063AE
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@063B2
	mov	dx, word ptr es:[bp+OPND_TYPE]	;@063B6
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@063BA
	mov	byte ptr es:[bp+OPND_SIZE], al	;@063BE
	mov	word ptr es:[bp+OPND_TYPE], dx	;@063C2
	call	INHERIT_OVERRIDE	;@063C6
	call	INHERIT_TYPE	;@063C9
	jmp	short @@6	;@063CC
@@3:	test	word ptr ds:[MODE_FLAGS], 1000h	;@063CE
	jne	@@2	;@063D4
	jmp	short @@5	;@063D6
@@4:	call	ERROR_IF_MEMORY	;@063D8
@@5:	call	INHERIT_OVERRIDE_CHECK	;@063DB
	call	INHERIT_TYPE_CHECK	;@063DE
@@6:	call	ADD_REGISTERS	;@063E1
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@063E4
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@063E8
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@063ED
	je	@@7	;@063F1
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@063F3
	je	@@7	;@063F8
	mov	cx, 6Ah	;@063FA
	call	ERROR_REPORT_CLEAR	;@063FD
@@7:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@06400
	lds	di, dword ptr ds:[LEFT_OPERAND]	;@06404
	test	byte ptr [di+OPND_FLAGS], 4	;@06408
	je	@@8	;@0640C
	or	byte ptr es:[bp+OPND_FLAGS], 4	;@0640E
	mov	al, byte ptr [di+OPND_RELOC]	;@06413
	mov	byte ptr es:[bp+OPND_RELOC], al	;@06416
	mov	ax, word ptr [di+OPND_STRUC]	;@0641A
	mov	word ptr es:[bp+OPND_STRUC], ax	;@0641D
	mov	ax, word ptr [di+OPND_FRAME]	;@06421
	mov	word ptr es:[bp+OPND_FRAME], ax	;@06424
	mov	ax, word ptr [di+OPND_SEGMENT]	;@06428
	mov	word ptr es:[bp+OPND_SEGMENT], ax	;@0642B
	mov	ax, word ptr [di+OPND_FIELD_16]	;@0642F
	mov	word ptr es:[bp+OPND_FIELD_16], ax	;@06432
@@8:	mov	ax, word ptr [di+OPND_OVERRIDE]	;@06436
	and	ax, ax	;@06439
	je	@@9	;@0643B
	mov	word ptr es:[bp+OPND_OVERRIDE], ax	;@0643D
@@9:	mov	ax, word ptr [di+OPND_VALUE]	;@06441
	add	word ptr es:[bp+OPND_VALUE], ax	;@06444
	mov	ax, word ptr [di+OPND_VALUE_HIGH]	;@06448
	adc	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@0644B
	mov	al, byte ptr [di+OPND_VALUE_TOP]	;@0644F
	adc	byte ptr es:[bp+OPND_VALUE_TOP], al	;@06452
	mov	al, byte ptr [di+OPND_STATE]	;@06456
	and	al, 3	;@06459
	or	byte ptr es:[bp+OPND_STATE], al	;@0645B
	mov	ax, ss	;@0645F
	mov	ds, ax	;@06461
	call	CHECK_VALUE_SIGN	;@06463
	jmp	RIGHT_OPERAND_OK	;@06466

; EXPR_SUB: the difference of the operands at [LEFT_OPERAND] and [RIGHT_OPERAND]: relocatable quantities must
; be in the same segment.
EXPR_SUB:	call	SET_OPERANDS	;@06469
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0646C
	test	byte ptr es:[bp+OPND_SIZE], 80h	;@06470
	jne	@@3	;@06475
	call	NEED_SCALAR	;@06477
	call	CHECK_OPERAND_SIZE	;@0647A
	call	ERROR_IF_MEMORY	;@0647D
	call	INHERIT_OVERRIDE_CHECK	;@06480
	call	INHERIT_TYPE_CHECK	;@06483
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@06486
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0648A
	jne	@@1	;@06490
	test	byte ptr es:[bp+OPND_SIZE], 80h	;@06492
	jne	@@6	;@06497
@@1:	call	NEED_SCALAR	;@06499
	call	CHECK_OPERAND_SIZE	;@0649C
	call	ERROR_IF_MEMORY	;@0649F
	test	word ptr ds:[MODE_FLAGS], 1000h	;@064A2
	je	@@2	;@064A8
	call	CHECK_NO_REGISTERS_2	;@064AA
	call	SAME_SIZE_IF_KNOWN	;@064AD
@@2:	jmp	short @@7	;@064B0
@@3:	call	ERROR_IF_MEMORY	;@064B2
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@064B5
	test	byte ptr es:[bp+OPND_SIZE], 80h	;@064B9
	jne	@@5	;@064BE
	call	NEED_SCALAR	;@064C0
	call	CHECK_OPERAND_SIZE	;@064C3
	test	word ptr ds:[MODE_FLAGS], 1000h	;@064C6
	je	@@4	;@064CC
	call	CHECK_NO_REGISTERS_2	;@064CE
@@4:	call	INHERIT_OVERRIDE	;@064D1
	call	INHERIT_TYPE	;@064D4
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@064D7
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@064DB
	mov	dx, word ptr es:[bp+OPND_TYPE]	;@064DF
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@064E3
	mov	byte ptr es:[bp+OPND_SIZE], al	;@064E7
	mov	word ptr es:[bp+OPND_TYPE], dx	;@064EB
	jmp	short @@7	;@064EF
@@5:	test	word ptr ds:[MODE_FLAGS], 1000h	;@064F1
	je	@@6	;@064F7
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@064F9
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@064FD
	mov	byte ptr es:[bp+OPND_SIZE], al	;@06501
	call	CHECK_NO_REGISTERS	;@06505
@@6:	and	byte ptr es:[bp+OPND_STATE], 0DFh	;@06508
	xor	ax, ax	;@0650D
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], ax	;@0650F
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], ax	;@06513
	mov	word ptr es:[bp+OPND_ASSUME_REG], ax	;@06517
	mov	word ptr es:[bp+OPND_TYPE], ax	;@0651B
	mov	byte ptr es:[bp+OPND_SIZE], 0	;@0651F
@@7:	call	ADD_REGISTERS	;@06524
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@06527
	mov	al, byte ptr es:[bp+OPND_RELOC]	;@0652B
	and	al, 7	;@0652F
	je	@@10	;@06531
	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@06533
	jne	@@8	;@06538
	mov	bx, word ptr es:[bp+OPND_SEGMENT]	;@0653A
	mov	cx, word ptr es:[bp+OPND_FRAME]	;@0653E
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@06542
	mov	ah, byte ptr es:[bp+OPND_RELOC]	;@06546
	and	ah, 7	;@0654A
	je	@@9	;@0654D
	cmp	cx, word ptr es:[bp+OPND_FRAME]	;@0654F
	jne	@@9	;@06553
	cmp	bx, word ptr es:[bp+OPND_SEGMENT]	;@06555
	jne	@@11	;@06559
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0655B
	je	@@8	;@06561
	cmp	al, ah	;@06563
	je	@@8	;@06565
	cmp	ah, 3	;@06567
	jne	@@9	;@0656A
	cmp	al, 1	;@0656C
	jne	@@9	;@0656E
	call	@@16	;@06570
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@06573
	call	@@16	;@06577
	and	byte ptr es:[bp+OPND_RELOC], 0F8h	;@0657A
	or	byte ptr es:[bp+OPND_RELOC], 2	;@0657F
; TASM loaded DS with the left operand's segment here; TASMX loads its offset word (LEFT_OPERAND,
; not LEFT_OPERAND+2), and @@14 then reads DS:DI: apparently a slip of the port.
	mov	ds, word ptr ds:[LEFT_OPERAND]	;@06584
	jmp	@@14	;@06588
@@8:	jmp	short @@12	;@0658B
@@9:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0658D
	mov	cx, 6Bh	;@06591
	call	ERROR_REPORT_CLEAR	;@06594
	jmp	short @@13	;@06597
@@10:	lds	di, dword ptr ds:[LEFT_OPERAND]	;@06599
	mov	al, byte ptr [di+OPND_FLAGS]	;@0659D
	and	al, 4	;@065A0
	or	byte ptr es:[bp+OPND_FLAGS], al	;@065A2
	mov	al, byte ptr [di+OPND_RELOC]	;@065A6
	mov	byte ptr es:[bp+OPND_RELOC], al	;@065A9
	mov	ax, word ptr [di+OPND_STRUC]	;@065AD
	mov	word ptr es:[bp+OPND_STRUC], ax	;@065B0
	mov	ax, word ptr [di+OPND_SEGMENT]	;@065B4
	mov	word ptr es:[bp+OPND_SEGMENT], ax	;@065B7
	mov	ax, word ptr [di+OPND_FRAME]	;@065BB
	mov	word ptr es:[bp+OPND_FRAME], ax	;@065BE
	mov	ax, word ptr [di+OPND_FIELD_16]	;@065C2
	mov	word ptr es:[bp+OPND_FIELD_16], ax	;@065C5
	jmp	short @@14	;@065C9
@@11:	cmp	al, ah	;@065CB
	jne	@@9	;@065CD
	mov	ax, bx	;@065CF
	call	IS_EXTERNAL_SYMBOL	;@065D1
	jne	@@9	;@065D4
	mov	ax, word ptr es:[bp+OPND_SEGMENT]	;@065D6
	call	IS_EXTERNAL_SYMBOL	;@065DA
	je	@@9	;@065DD
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@065DF
	mov	word ptr es:[bp+OPND_FRAME], ax	;@065E3
	mov	word ptr es:[bp+OPND_SEGMENT], ax	;@065E7
	mov	byte ptr es:[bp+OPND_SIZE], 0	;@065EB
	mov	word ptr es:[bp+OPND_TYPE], 0	;@065F0
	lds	di, dword ptr ds:[LEFT_OPERAND]	;@065F6
	jmp	short @@14	;@065FA
@@12:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@065FC
	mov	byte ptr es:[bp+OPND_SIZE], 0	;@06600
	mov	word ptr es:[bp+OPND_TYPE], 0	;@06605
@@13:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0660B
	call	@@16	;@0660F
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@06612
	call	@@16	;@06616
	xor	ax, ax	;@06619
	and	byte ptr es:[bp+OPND_FLAGS], 0FBh	;@0661B
	mov	byte ptr es:[bp+OPND_RELOC], al	;@06620
	mov	word ptr es:[bp+OPND_FRAME], ax	;@06624
	mov	word ptr es:[bp+OPND_SEGMENT], ax	;@06628
	lds	di, dword ptr ds:[LEFT_OPERAND]	;@0662C
@@14:	mov	ax, word ptr [di+OPND_OVERRIDE]	;@06630
	and	ax, ax	;@06633
	je	@@15	;@06635
	mov	word ptr es:[bp+OPND_OVERRIDE], ax	;@06637
@@15:	mov	ax, word ptr [di+OPND_VALUE]	;@0663B
	sub	ax, word ptr es:[bp+OPND_VALUE]	;@0663E
	mov	word ptr es:[bp+OPND_VALUE], ax	;@06642
	mov	ax, word ptr [di+OPND_VALUE_HIGH]	;@06646
	sbb	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@06649
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@0664D
	mov	al, byte ptr [di+OPND_VALUE_TOP]	;@06651
	sbb	al, byte ptr es:[bp+OPND_VALUE_TOP]	;@06654
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al	;@06658
	mov	al, byte ptr [di+OPND_STATE]	;@0665C
	and	al, 3	;@0665F
	or	byte ptr es:[bp+OPND_STATE], al	;@06661
	mov	ax, ss	;@06665
	mov	ds, ax	;@06667
	call	CHECK_VALUE_SIGN	;@06669
	jmp	RIGHT_OPERAND_OK	;@0666C
@@16:	mov	ax, word ptr es:[bp+OPND_FIELD_16]	;@0666F
	cwd	;@06673
	mov	cl, dl	;@06674
	shl	ax, 1	;@06676
	rcl	dx, 1	;@06678
	shl	ax, 1	;@0667A
	rcl	dx, 1	;@0667C
	shl	ax, 1	;@0667E
	rcl	dx, 1	;@06680
	shl	ax, 1	;@06682
	rcl	dx, 1	;@06684
	add	word ptr es:[bp+OPND_VALUE], ax	;@06686
	adc	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@0668A
	adc	byte ptr es:[bp+OPND_VALUE_TOP], cl	;@0668E
	mov	word ptr es:[bp+OPND_FIELD_16], 0	;@06692
	jmp	CHECK_VALUE_SIGN	;@06698

; EXPR_MUL, EXPR_DIV, EXPR_MOD: the product, quotient or remainder of the operands at
; [LEFT_OPERAND] and [RIGHT_OPERAND], the result in the right operand. EXPR_DIV and EXPR_MOD take
; plain numbers only. EXPR_MUL also takes a register operand (OPND_FLAGS bit 6) times a number,
; for a scaled index: the result keeps the register (OPND_BASE) and its OPND_SCALE is multiplied
; by the number (not when the right operand is bracketed, OPND_STATE bit 7); a scale that does not
; fit a signed word is "Arithmetic overflow" and becomes 1, and OPND_FLAGS bit 5 marks a scale
; other than 1. Without Ideal mode or .386 EXPR_MUL's values must fit 16 signed bits
; (CHECK_SIGNED_16), else 32 (CHECK_RANGE_32). When the register is the right operand, the
; number's top byte is read after DI was overwritten with its high word (06733-06736), so
; SIGNED_MUL gets a wrong byte as the number's sign (BL) and the scale can come out negated, with
; its overflow test on the wrong product (an original bug; TASM reads the byte right).
EXPR_MUL:	call	SET_OPERANDS	;@0669B
	call	INHERIT_OVERRIDE_CHECK	;@0669E
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@066A1
	call	NEED_SCALAR	;@066A5
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@066A8
	call	NEED_SCALAR	;@066AC
	call	SAME_SIZE_IF_KNOWN	;@066AF
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@066B2
	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@066B6
	je	@@1	;@066BB
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@066BD
	call	NEED_ABSOLUTE	;@066C1
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@066C4
	jmp	short @@2	;@066C8
@@1:	call	NEED_ABSOLUTE	;@066CA
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@066CD
@@2:	call	CHECK_MUL_OPERANDS	;@066D1
	test	word ptr ds:[MODE_FLAGS], 1008h	;@066D4
	jne	@@4	;@066DA
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@066DC
	call	CHECK_SIGNED_16	;@066E0
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@066E3
	call	CHECK_SIGNED_16	;@066E7
@@3:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@066EA
	lds	di, dword ptr ds:[LEFT_OPERAND]	;@066EE
	test	byte ptr [di+OPND_FLAGS], 40h	;@066F2
	je	@@5	;@066F6
	mov	ax, word ptr [di+OPND_BASE]	;@066F8
	mov	word ptr es:[bp+OPND_BASE], ax	;@066FB
	or	byte ptr es:[bp+OPND_FLAGS], 40h	;@066FF
	mov	ax, word ptr [di+OPND_SCALE]	;@06704
	mov	cx, word ptr es:[bp+OPND_VALUE]	;@06707
	mov	di, word ptr es:[bp+OPND_VALUE_HIGH]	;@0670B
	mov	bl, byte ptr es:[bp+OPND_VALUE_TOP]	;@0670F
	jmp	short @@6	;@06713
@@4:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@06715
	call	CHECK_RANGE_32	;@06719
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0671C
	call	CHECK_RANGE_32	;@06720
	jmp	@@3	;@06723
@@5:	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@06725
	je	@@10	;@0672A
	mov	ax, word ptr es:[bp+OPND_SCALE]	;@0672C
	mov	cx, word ptr [di+OPND_VALUE]	;@06730
	mov	di, word ptr [di+OPND_VALUE_HIGH]	;@06733
	mov	bl, byte ptr [di+OPND_VALUE_TOP]	;@06736
@@6:	cwd	;@06739
	mov	bh, dl	;@0673A
	push	ss	;@0673C
	pop	ds	;@0673D
	test	byte ptr es:[bp+OPND_STATE], 80h	;@0673E
	jne	@@8	;@06743
	call	SIGNED_MUL	;@06745
	mov	al, byte ptr [bx+4]	;@06748
	cbw	;@0674B
	cmp	ax, word ptr [bx+2]	;@0674C
	jne	@@7	;@0674F
	xor	al, byte ptr [bx+1]	;@06751
	and	al, 80h	;@06754
	mov	ax, word ptr [bx]	;@06756
	je	@@8	;@06758
@@7:	mov	cx, 2Ch	;@0675A
	call	ERROR_REPORT_IF	;@0675D
	mov	ax, 1	;@06760
@@8:	mov	word ptr es:[bp+OPND_SCALE], ax	;@06763
	cmp	ax, 1	;@06767
	je	@@9	;@0676A
	or	byte ptr es:[bp+OPND_FLAGS], 20h	;@0676C
@@9:	lds	di, dword ptr ds:[LEFT_OPERAND]	;@06771
@@10:	mov	al, byte ptr [di+OPND_STATE]	;@06775
	and	al, 3	;@06778
	or	byte ptr es:[bp+OPND_STATE], al	;@0677A
	mov	ax, word ptr [di+OPND_VALUE]	;@0677E
	mov	dx, word ptr [di+OPND_VALUE_HIGH]	;@06781
	mov	bh, byte ptr [di+OPND_VALUE_TOP]	;@06784
	mov	cx, word ptr es:[bp+OPND_VALUE]	;@06787
	mov	di, word ptr es:[bp+OPND_VALUE_HIGH]	;@0678B
	mov	bl, byte ptr es:[bp+OPND_VALUE_TOP]	;@0678F
	push	ss	;@06793
	pop	ds	;@06794
	call	SIGNED_MUL	;@06795
	jmp	short SET_RIGHT_VALUE	;@06798
EXPR_DIV:	call	SCALAR_OPERANDS	;@0679A
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0679D
	call	CHECK_RANGE_32	;@067A1
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@067A4
	call	CHECK_RANGE_32	;@067A8
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@067AB
	mov	dx, word ptr es:[bp+OPND_VALUE_HIGH]	;@067AF
	mov	bh, byte ptr es:[bp+OPND_VALUE_TOP]	;@067B3
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@067B7
	mov	cx, word ptr es:[bp+OPND_VALUE]	;@067BB
	mov	di, word ptr es:[bp+OPND_VALUE_HIGH]	;@067BF
	mov	bl, byte ptr es:[bp+OPND_VALUE_TOP]	;@067C3
	call	SIGNED_DIV	;@067C7
	jmp	short SET_RIGHT_VALUE	;@067CA
EXPR_MOD:	call	SCALAR_OPERANDS	;@067CC
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@067CF
	call	CHECK_RANGE_32	;@067D3
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@067D6
	call	CHECK_RANGE_32	;@067DA
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@067DD
	mov	dx, word ptr es:[bp+OPND_VALUE_HIGH]	;@067E1
	mov	bh, byte ptr es:[bp+OPND_VALUE_TOP]	;@067E5
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@067E9
	mov	cx, word ptr es:[bp+OPND_VALUE]	;@067ED
	mov	di, word ptr es:[bp+OPND_VALUE_HIGH]	;@067F1
	mov	bl, byte ptr es:[bp+OPND_VALUE_TOP]	;@067F5
	call	SIGNED_MOD	;@067F9
; SET_RIGHT_VALUE: EXPR_MUL's, EXPR_DIV's and EXPR_MOD's shared tail: the right operand's value := the
; 5-byte result at BX, its sign checked.
SET_RIGHT_VALUE:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@067FC
	mov	ax, word ptr [bx]	;@06800
	mov	word ptr es:[bp+OPND_VALUE], ax	;@06802
	mov	ax, word ptr [bx+2]	;@06806
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@06809
	mov	al, byte ptr [bx+4]	;@0680D
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al	;@06810
	call	CHECK_VALUE_SIGN	;@06814
	jmp	INHERIT_TYPE_JUMP	;@06817

; EXPR_SHR: SHR: the left operand shifted right by the right one; a negative count shifts left
; instead.
EXPR_SHR:	call	SCALAR_OPERANDS	;@0681A
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0681D
	test	byte ptr es:[bp+OPND_VALUE_TOP], 1	;@06821
	je	SHIFT_RIGHT	;@06826
	xor	ax, ax	;@06828
	not	word ptr es:[bp+OPND_VALUE]	;@0682A
	not	word ptr es:[bp+OPND_VALUE_HIGH]	;@0682E
	add	word ptr es:[bp+OPND_VALUE], 1	;@06832
	adc	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@06837
	adc	byte ptr es:[bp+OPND_VALUE_TOP], al	;@0683B
	jmp	short SHIFT_LEFT	;@0683F
; SHIFT_RIGHT: the left operand shifted right by the right one's value (sign bits
; shifted in; a count from 32 leaves only the sign), into the right operand.
SHIFT_RIGHT:	cmp	word ptr es:[bp+OPND_VALUE_HIGH], 0	;@06841
	jne	@@2	;@06846
	mov	cx, word ptr es:[bp+OPND_VALUE]	;@06848
	cmp	cx, 20h	;@0684C
	jae	@@2	;@0684F
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@06851
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@06855
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]	;@06859
@@1:	jcxz	@@3	;@0685D
	mov	dh, byte ptr es:[bp+OPND_VALUE_TOP]	;@0685F
	shr	dh, 1	;@06863
	rcr	bx, 1	;@06865
	rcr	ax, 1	;@06867
	dec	cx	;@06869
	jmp	@@1	;@0686A
@@2:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0686C
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]	;@06870
	mov	ah, al	;@06874
	mov	bx, ax	;@06876
@@3:	mov	cl, byte ptr es:[bp+OPND_VALUE_TOP]	;@06878
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0687C
	mov	word ptr es:[bp+OPND_VALUE], ax	;@06880
	mov	word ptr es:[bp+OPND_VALUE_HIGH], bx	;@06884
	mov	byte ptr es:[bp+OPND_VALUE_TOP], cl	;@06888
	jmp	INHERIT_TYPE_JUMP	;@0688C
; EXPR_SHL, EXPR_SHR: shift the left operand by the right one, the result in the right operand (a
; negative count, bit 0 of OPND_VALUE_TOP, is negated and shifts the other way; SHIFT_LEFT and
; SHIFT_RIGHT do the work). SHIFT_RIGHT gives the sign fill for a count past 31. SHIFT_LEFT shifts
; the low 32 bits, 0 for a count past 31; without Ideal mode or .386 (MODE_FLAGS 1008h) its
; result's high word is the left operand's own, unshifted; then unless MODE_FLAGS bit 2000h is set
; its top byte is cleared, and without .386 its high word too.
EXPR_SHL:	call	SCALAR_OPERANDS	;@0688F
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@06892
	test	byte ptr es:[bp+OPND_VALUE_TOP], 1	;@06896
	je	SHIFT_LEFT	;@0689B
	xor	ax, ax	;@0689D
	not	word ptr es:[bp+OPND_VALUE]	;@0689F
	not	word ptr es:[bp+OPND_VALUE_HIGH]	;@068A3
	add	word ptr es:[bp+OPND_VALUE], 1	;@068A7
	adc	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@068AC
	adc	byte ptr es:[bp+OPND_VALUE_TOP], al	;@068B0
	jmp	SHIFT_RIGHT	;@068B4
; SHIFT_LEFT: the left operand's low 32 bits shifted left by the right one's value (0 for a count
; from 32), into the right operand; the high word and top byte then trimmed by MODE_FLAGS 1008h,
; 2000h and 8 as the EXPR_SHL comment above says.
SHIFT_LEFT:	cmp	word ptr es:[bp+OPND_VALUE_HIGH], 0	;@068B6
	jne	@@2	;@068BB
	mov	cx, word ptr es:[bp+OPND_VALUE]	;@068BD
	cmp	cx, 20h	;@068C1
	jae	@@2	;@068C4
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@068C6
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@068CA
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]	;@068CE
@@1:	jcxz	@@3	;@068D2
	shl	ax, 1	;@068D4
	rcl	bx, 1	;@068D6
	dec	cx	;@068D8
	jmp	@@1	;@068D9
@@2:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@068DB
	xor	ax, ax	;@068DF
	mov	bx, ax	;@068E1
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al	;@068E3
@@3:	test	word ptr ds:[MODE_FLAGS], 1008h	;@068E7
	jne	@@4	;@068ED
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]	;@068EF
@@4:	mov	cl, byte ptr es:[bp+OPND_VALUE_TOP]	;@068F3
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@068F7
	mov	word ptr es:[bp+OPND_VALUE], ax	;@068FB
	test	word ptr ds:[MODE_FLAGS], 2000h	;@068FF
	jne	@@5	;@06905
	xor	cl, cl	;@06907
	test	word ptr ds:[MODE_FLAGS], 8	;@06909
	jne	@@5	;@0690F
	xor	bx, bx	;@06911
@@5:	mov	word ptr es:[bp+OPND_VALUE_HIGH], bx	;@06913
	mov	byte ptr es:[bp+OPND_VALUE_TOP], cl	;@06917
	jmp	INHERIT_TYPE_JUMP	;@0691B
; NEGATE_OPERAND: unary minus on the operand ES:BP (made the left one): a
; register-relative one flips its +4 bit 1, else its value is negated.
NEGATE_OPERAND:	mov	word ptr ds:[LEFT_OPERAND], bp	;@0691E
	mov	word ptr ds:[LEFT_OPERAND+2], es	;@06922
	call	NEED_SCALAR	;@06926
	test	word ptr ds:[MODE_FLAGS], 1000h	;@06929
	je	@@1	;@0692F
	call	NEED_ABSOLUTE	;@06931
	mov	byte ptr es:[bp+OPND_SIZE], 0	;@06934
@@1:	test	byte ptr es:[bp+OPND_FLAGS], 1	;@06939
	je	@@2	;@0693E
	xor	byte ptr es:[bp+OPND_FLAGS], 2	;@06940
	jmp	LEFT_OPERAND_OK	;@06945
@@2:	not	word ptr es:[bp+OPND_VALUE]	;@06948
	not	word ptr es:[bp+OPND_VALUE_HIGH]	;@0694C
	add	word ptr es:[bp+OPND_VALUE], 1	;@06950
	adc	word ptr es:[bp+OPND_VALUE_HIGH], 0	;@06955
	not	byte ptr es:[bp+OPND_VALUE_TOP]	;@0695A
	call	CHECK_VALUE_SIGN	;@0695E
	jmp	LEFT_OPERAND_OK	;@06961
; HIGH_OPERAND: the operand put in its value form, then HIGH_BODY.
HIGH_OPERAND:	call	OPERAND_VALUE_FORM	;@06964
; HIGH_BODY: the operand's value := its bits 8-15; a relocatable one gets a high-byte
; fixup (+1 += 5; error 23h for a nonzero offset).
HIGH_BODY:	call	SCALAR_LEFT_CHECK	;@06967
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@0696A
	je	@@2	;@0696F
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@06971
	or	al, byte ptr es:[bp+OPND_VALUE_TOP]	;@06975
	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@06979
	je	@@1	;@0697D
	mov	cx, 23h	;@0697F
	call	VALUE_ERROR	;@06982
@@1:	add	byte ptr es:[bp+OPND_RELOC], 5	;@06985
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0698A
	je	@@2	;@0698F
	test	word ptr ds:[WARNING_FLAGS], 4000h	;@06991
	je	@@2	;@06997
	mov	cx, 807Fh	;@06999
	call	ERROR_REPORT_IF	;@0699C
@@2:	mov	al, byte ptr es:[bp+OPND_VALUE+1h]	;@0699F
	xor	ah, ah	;@069A3
	mov	word ptr es:[bp+OPND_VALUE], ax	;@069A5
	xor	ax, ax	;@069A9
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@069AB
	mov	byte ptr es:[bp+OPND_VALUE_TOP], ah	;@069AF
	jmp	LEFT_OPERAND_OK	;@069B3
; LOW_OPERAND: the operand put in its value form, then LOW_BODY.
LOW_OPERAND:	call	OPERAND_VALUE_FORM	;@069B6
; LOW_BODY: the operand's value := its low byte; a relocatable one gets a low-byte
; fixup (+1 += 4).
LOW_BODY:	call	SCALAR_LEFT_CHECK	;@069B9
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@069BC
	je	@@1	;@069C1
	add	byte ptr es:[bp+OPND_RELOC], 4	;@069C3
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@069C8
	je	@@1	;@069CD
	test	word ptr ds:[WARNING_FLAGS], 4000h	;@069CF
	je	@@1	;@069D5
	mov	cx, 807Fh	;@069D7
	call	ERROR_REPORT_IF	;@069DA
@@1:	xor	ax, ax	;@069DD
	mov	byte ptr es:[bp+OPND_VALUE+1h], al	;@069DF
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@069E3
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al	;@069E7
	jmp	LEFT_OPERAND_OK	;@069EB
; EVAL_OFFSET: OFFSET's value: the left operand as a pointer, its type cleared.
EVAL_OFFSET:	call	POINTER_LEFT	;@069EE
	call	OFFSET_BODY	;@069F1
	jmp	LEFT_OPERAND_OK	;@069F4
; OFFSET_OPERAND: the unary OFFSET: OPND_STATE bit 4 set, OFFSET itself applied later by
; OPERAND_RESOLVE; in a trial parse, unless MODE_FLAGS bit 2000h is set, the trial is given up at
; once (carry, SP from TRIAL_PARSE_SP); else AL = 0.
OFFSET_OPERAND:	or	byte ptr es:[bp+OPND_STATE], 10h	;@069F7
	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0	;@069FC
	je	@@1	;@06A01
	test	word ptr ds:[MODE_FLAGS], 2000h	;@06A03
	jne	@@1	;@06A09
	stc	;@06A0B
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]	;@06A0C
	ret	;@06A10
@@1:	xor	al, al	;@06A11
	ret	;@06A13

; OPERAND_VALUE_FORM: an operand turned into its value form. One with a type kind (OPND_SIZE bit
; 7) has its kind and type moved to the PTR type (OPND_PTR_SIZE, OPND_PTR_TYPE, OPND_STATE bit 6)
; and cleared, then goes on to OFFSET_BODY; otherwise a segment value (address kind 4) gets the
; frame of its segment (SEGMENT_FRAME) and address kind 1.
OPERAND_VALUE_FORM:	test	byte ptr es:[bp+OPND_SIZE], 80h	;@06A14
	jne	@@2	;@06A19
	mov	al, byte ptr es:[bp+OPND_RELOC]	;@06A1B
	and	al, 7	;@06A1F
	cmp	al, 4	;@06A21
	jne	@@1	;@06A23
	mov	ax, word ptr es:[bp+OPND_FRAME]	;@06A25
	push	es	;@06A29
	push	bp	;@06A2A
	call	far ptr HANDLE_ADDRESS	;@06A2B
	call	SEGMENT_FRAME	;@06A30
	pop	bp	;@06A33
	pop	es	;@06A34
	mov	word ptr es:[bp+OPND_FRAME], cx	;@06A35
	and	byte ptr es:[bp+OPND_RELOC], 0F8h	;@06A39
	or	byte ptr es:[bp+OPND_RELOC], 1	;@06A3E
@@1:	ret	;@06A43
@@2:	mov	al, byte ptr es:[bp+OPND_SIZE]	;@06A44
	mov	cx, word ptr es:[bp+OPND_TYPE]	;@06A48
	mov	byte ptr es:[bp+OPND_PTR_SIZE], al	;@06A4C
	mov	word ptr es:[bp+OPND_PTR_TYPE], cx	;@06A50
	or	byte ptr es:[bp+OPND_STATE], 40h	;@06A54
	mov	byte ptr es:[bp+OPND_SIZE], 0	;@06A59
	mov	word ptr es:[bp+OPND_TYPE], 0	;@06A5E

; OFFSET_BODY: OFFSET's operand: its segment association dropped (OPND_STATE bit 5 cleared;
; OPND_ASSUME_SEGMENT, OPND_ASSUME_REG, OPND_ASSUME_FRAME, OPND_OVERRIDE and OPND_FIELD_16
; zeroed), its value, kind and type kept; AX = 0. The tests of AL for 2 and 3 come after "xor ax,
; ax", so the address-kind changes they guard never run.
OFFSET_BODY:	and	byte ptr es:[bp+OPND_STATE], 0DFh	;@06A64
	xor	ax, ax	;@06A69
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], ax	;@06A6B
	mov	word ptr es:[bp+OPND_ASSUME_REG], ax	;@06A6F
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], ax	;@06A73
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@06A77
	je	@@2	;@06A7C
	cmp	al, 2	;@06A7E
	jne	@@1	;@06A80
	and	byte ptr es:[bp+OPND_FLAGS], 0FBh	;@06A82
	xor	ax, ax	;@06A87
	mov	byte ptr es:[bp+OPND_RELOC], al	;@06A89
	mov	word ptr es:[bp+OPND_FRAME], ax	;@06A8D
	mov	word ptr es:[bp+OPND_SEGMENT], ax	;@06A91
	jmp	short @@2	;@06A95
@@1:	cmp	al, 3	;@06A97
	jne	@@2	;@06A99
	sub	byte ptr es:[bp+OPND_RELOC], 2	;@06A9B
	call	OPERAND_FRAME	;@06AA0
@@2:	xor	ax, ax	;@06AA3
	mov	word ptr es:[bp+OPND_OVERRIDE], ax	;@06AA5
	mov	word ptr es:[bp+OPND_FIELD_16], ax	;@06AA9
	ret	;@06AAD
; SEG_OPERAND: SEG applied; a segment value already is one (returns), else EVAL_SEG.
SEG_OPERAND:	test	byte ptr es:[bp+OPND_FLAGS], 4	;@06AAE
	je	EVAL_SEG	;@06AB3
	mov	al, byte ptr es:[bp+OPND_RELOC]	;@06AB5
	and	al, 7	;@06AB9
	cmp	al, 4	;@06ABB
	jne	EVAL_SEG	;@06ABD
	ret	;@06ABF
; EVAL_SEG: SEG's value: the operand's value becomes its segment word (OPND_FIELD_16,
; sign-extended), and a relocatable operand gets address kind 4 (a segment value) and stays
; relocatable; the override, the segment word, the register flags, base and index, the assumes and
; the PTR type are cleared, OPND_SCALE set to 1 and the address size (OPND_STATE bits 0-1) to
; 16-bit.
EVAL_SEG:	call	POINTER_LEFT	;@06AC0
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@06AC3
	je	@@1	;@06AC8
	and	byte ptr es:[bp+OPND_RELOC], 0F8h	;@06ACA
	or	byte ptr es:[bp+OPND_RELOC], 4	;@06ACF
@@1:	mov	ax, word ptr es:[bp+OPND_FIELD_16]	;@06AD4
	cwd	;@06AD8
	mov	word ptr es:[bp+OPND_VALUE], ax	;@06AD9
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@06ADD
	mov	byte ptr es:[bp+OPND_VALUE_TOP], dl	;@06AE1
	xor	ax, ax	;@06AE5
	mov	word ptr es:[bp+OPND_OVERRIDE], ax	;@06AE7
	mov	word ptr es:[bp+OPND_FIELD_16], ax	;@06AEB
	and	byte ptr es:[bp+OPND_FLAGS], 8Fh	;@06AEF
	and	byte ptr es:[bp+OPND_STATE], 9Ch	;@06AF4
	or	byte ptr es:[bp+OPND_STATE], 1	;@06AF9
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], ax	;@06AFE
	mov	word ptr es:[bp+OPND_ASSUME_REG], ax	;@06B02
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], ax	;@06B06
	mov	word ptr es:[bp+OPND_BASE], ax	;@06B0A
	mov	word ptr es:[bp+OPND_INDEX], ax	;@06B0E
	mov	word ptr es:[bp+OPND_SCALE], 1	;@06B12
	mov	byte ptr es:[bp+OPND_PTR_SIZE], al	;@06B18
	mov	word ptr es:[bp+OPND_PTR_TYPE], ax	;@06B1C
	jmp	LEFT_OPERAND_OK	;@06B20
; EVAL_SIZE: SIZE: ES:BP = a new operand holding the symbol AX's size (SYMBOL_SIZE);
; an undefined symbol is noted.
EVAL_SIZE:	mov	bx, ax	;@06B23
	call	NEW_OPERAND	;@06B25
	call	XREF_NOTE_USE	;@06B28
	push	es	;@06B2B
	push	bp	;@06B2C
	mov	ax, bx	;@06B2D
	call	far ptr HANDLE_ADDRESS	;@06B2F
; SIZE_OF_SYMBOL: SIZE's value for the symbol (undefined noted).
SIZE_OF_SYMBOL	label	near
	push	bx	;@06B34
	call	SYMBOL_SIZE	;@06B35
	pop	bx	;@06B38
	pop	bp	;@06B39
	pop	es	;@06B3A
	je	@@2	;@06B3B
	mov	word ptr es:[bp+OPND_VALUE], ax	;@06B3D
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@06B41
@@1:	xor	al, al	;@06B45
	ret	;@06B47
@@2:	mov	word ptr es:[bp+OPND_SYMBOL], bx	;@06B48
	call	NOTE_UNDEFINED	;@06B4C
	jmp	@@1	;@06B4F
; EVAL_LENGTH: LENGTH: ES:BP = a new operand holding the symbol AX's length; an
; undefined symbol is noted and gives 1.
EVAL_LENGTH:	mov	bx, ax	;@06B51
	call	NEW_OPERAND	;@06B53
	call	XREF_NOTE_USE	;@06B56
	push	es	;@06B59
	push	bp	;@06B5A
	mov	ax, bx	;@06B5B
	call	far ptr HANDLE_ADDRESS	;@06B5D
	push	bx	;@06B62
	call	SYMBOL_LENGTH	;@06B63
	pop	bx	;@06B66
	pop	bp	;@06B67
	pop	es	;@06B68
	je	@@2	;@06B69
@@1:	mov	word ptr es:[bp+OPND_VALUE], ax	;@06B6B
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@06B6F
	xor	al, al	;@06B73
	ret	;@06B75
@@2:	mov	word ptr es:[bp+OPND_SYMBOL], bx	;@06B76
	call	NOTE_UNDEFINED	;@06B7A
	mov	ax, 1	;@06B7D
	xor	dx, dx	;@06B80
	jmp	@@1	;@06B82
; EVAL_MASK: MASK: ES:BP = a new operand holding the record or field AX's mask;
; undefined is noted and gives 0.
EVAL_MASK:	mov	bx, ax	;@06B84
	call	NEW_OPERAND	;@06B86
	call	XREF_NOTE_USE	;@06B89
	push	es	;@06B8C
	push	bp	;@06B8D
	mov	ax, bx	;@06B8E
	call	far ptr HANDLE_ADDRESS	;@06B90
	push	bx	;@06B95
	call	SYMBOL_MASK	;@06B96
	pop	bx	;@06B99
	pop	bp	;@06B9A
	pop	es	;@06B9B
	je	@@2	;@06B9C
@@1:	mov	word ptr es:[bp+OPND_VALUE], ax	;@06B9E
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@06BA2
	xor	al, al	;@06BA6
	ret	;@06BA8
@@2:	mov	word ptr es:[bp+OPND_SYMBOL], bx	;@06BA9
	call	NOTE_UNDEFINED	;@06BAD
	xor	ax, ax	;@06BB0
	mov	dx, ax	;@06BB2
	jmp	@@1	;@06BB4
; EVAL_WIDTH: WIDTH: ES:BP = a new operand holding the record or field AX's width;
; undefined is noted and gives 0.
EVAL_WIDTH:	mov	bx, ax	;@06BB6
	call	NEW_OPERAND	;@06BB8
	call	XREF_NOTE_USE	;@06BBB
	push	es	;@06BBE
	push	bp	;@06BBF
	mov	ax, bx	;@06BC0
	call	far ptr HANDLE_ADDRESS	;@06BC2
	push	bx	;@06BC7
	call	SYMBOL_WIDTH	;@06BC8
	pop	bx	;@06BCB
	pop	bp	;@06BCC
	pop	es	;@06BCD
	je	@@2	;@06BCE
@@1:	mov	word ptr es:[bp+OPND_VALUE], ax	;@06BD0
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@06BD4
	xor	al, al	;@06BD8
	ret	;@06BDA
@@2:	mov	word ptr es:[bp+OPND_SYMBOL], bx	;@06BDB
	call	NOTE_UNDEFINED	;@06BDF
	xor	ax, ax	;@06BE2
	mov	dx, ax	;@06BE4
	jmp	@@1	;@06BE6
; THIS_TYPE: THIS type: the type operand ES:BP must be an absolute number (NEED_SCALAR,
; NEED_ABSOLUTE); its value becomes a size code (SIZE_FROM_TYPE) with 80h set, its type and value
; are cleared, and TERM_LOCATION makes it the current location with that size (size 0 inside a
; structure, CURRENT_STRUCTURE).
THIS_TYPE:	call	NEED_SCALAR	;@06BE8
	call	NEED_ABSOLUTE	;@06BEB
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@06BEE
	call	SIZE_FROM_TYPE	;@06BF2
	or	al, 80h	;@06BF5
	mov	byte ptr es:[bp+OPND_SIZE], al	;@06BF7
	xor	ax, ax	;@06BFB
	mov	word ptr es:[bp+OPND_TYPE], ax	;@06BFD
	mov	word ptr es:[bp+OPND_VALUE], ax	;@06C01
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@06C05
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al	;@06C09
	jmp	short TERM_LOCATION	;@06C0D
; TERM_DOLLAR: the term $: ES:BP = a new operand of kind 88h at the current location.
TERM_DOLLAR:	call	NEW_OPERAND	;@06C0F
	mov	byte ptr es:[bp+OPND_SIZE], 88h	;@06C12
; TERM_LOCATION: the operand ES:BP given the current location (DOLLAR_LOCATION): a
; plain number in a structure or outside segments, else relative to the segment and its frame.
TERM_LOCATION:	push	es	;@06C17
	push	bp	;@06C18
	call	DOLLAR_LOCATION	;@06C19
	pop	bp	;@06C1C
	pop	es	;@06C1D
	mov	word ptr es:[bp+OPND_VALUE], ax	;@06C1E
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@06C22
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@06C26
	je	@@2	;@06C2B
@@1:	mov	byte ptr es:[bp+OPND_SIZE], 0	;@06C2D
	jmp	short @@4	;@06C32
@@2:	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@06C34
	jcxz	@@1	;@06C38
	mov	byte ptr es:[bp+OPND_RELOC], 3	;@06C3A
	mov	byte ptr es:[bp+OPND_FLAGS], 4	;@06C3F
	push	es	;@06C44
	push	bp	;@06C45
	mov	ax, cx	;@06C46
	call	far ptr HANDLE_ADDRESS	;@06C48
	call	SEGMENT_FRAME	;@06C4D
	pop	bp	;@06C50
	pop	es	;@06C51
	mov	word ptr es:[bp+OPND_SEGMENT], ax	;@06C52
	mov	word ptr es:[bp+OPND_FRAME], cx	;@06C56
	call	SEGMENT_USE32_FLAG	;@06C5A
	mov	dl, 1	;@06C5D
	je	@@3	;@06C5F
	mov	dl, 2	;@06C61
@@3:	or	byte ptr es:[bp+OPND_STATE], dl	;@06C63
	cmp	ax, cx	;@06C67
	jne	@@4	;@06C69
	mov	ax, cx	;@06C6B
	call	IS_ADDRESS_SYMBOL	;@06C6D
	jne	@@4	;@06C70
	sub	byte ptr es:[bp+OPND_RELOC], 1	;@06C72
@@4:	xor	al, al	;@06C77
	ret	;@06C79
; OPERAND_POOL_BLOCK: TERM_SYMBOL's pool refill: a new 61h-paragraph block on
; OPERAND_BLOCK_LIST, then back to OPERAND_ALLOC.
OPERAND_POOL_BLOCK:	mov	ax, 61h	;@06C7A
	mov	cx, ax	;@06C7D
	call	far ptr ALLOC_BLOCK	;@06C7F
	call	far ptr HANDLE_ADDRESS	;@06C84
	mov	word ptr es:[bp+OPOOL_PARAS], cx	;@06C89
	dec	cx	;@06C8D
	mov	word ptr ds:[OPERAND_POOL_LEFT], cx	;@06C8E
	mov	cx, word ptr ds:[OPERAND_BLOCK_LIST]	;@06C92
	mov	word ptr es:[bp+OPOOL_NEXT], cx	;@06C96
	mov	word ptr ds:[OPERAND_BLOCK_LIST], ax	;@06C9A
	inc	ax	;@06C9D
	mov	word ptr ds:[OPERAND_POOL_NEXT], ax	;@06C9E
	jmp	OPERAND_ALLOC	;@06CA1

; TERM_SYMBOL: the term that is the symbol AX: a new operand, then its value by the symbol's kind.
TERM_SYMBOL:	mov	bx, ax	;@06CA4
	cmp	word ptr ds:[OPERAND_POOL_LEFT], 0	;@06CA6
	je	OPERAND_POOL_BLOCK	;@06CAB
; OPERAND_ALLOC: TERM_SYMBOL with room in the operand pool: a new zeroed operand at ES:BP, then on.
OPERAND_ALLOC:	push	bx	;@06CAD
	mov	bx, word ptr ds:[OPERAND_POOL_NEXT]	;@06CAE
	rol	bx, 4	;@06CB2
	mov	bp, bx	;@06CB5
	and	bp, -10h	;@06CB7
	and	bx, 0Fh	;@06CBA
	shl	bx, 1	;@06CBD
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]	;@06CBF
	pop	bx	;@06CC4
	mov	ax, 3	;@06CC5
	add	word ptr ds:[OPERAND_POOL_NEXT], ax	;@06CC8
	sub	word ptr ds:[OPERAND_POOL_LEFT], ax	;@06CCC
	xor	ax, ax	;@06CD0
	mov	di, bp	;@06CD2
	mov	cx, 14h	;@06CD4
	rep stosw	;@06CD7
	mov	byte ptr es:[bp+OPND_SCALE], 1	;@06CD9
; TERM_REGISTER: the term that is the symbol BX into the operand at ES:BP: a register, else by kind.
TERM_REGISTER:	mov	ax, bx	;@06CDE
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@06CE0
	jb	TERM_KIND_AGAIN	;@06CE4
	cmp	ax, 58h	;@06CE6
	jae	TERM_KIND_AGAIN	;@06CE9
	mov	byte ptr es:[bp+OPND_FLAGS], 40h	;@06CEB
	mov	word ptr es:[bp+OPND_BASE], bx	;@06CF0
	cmp	ax, 3Ch	;@06CF4
	jb	TERM_DWORD_REG	;@06CF7
	cmp	ax, 54h	;@06CF9
	jae	TERM_REG_386	;@06CFC
; TERM_WORD_REG, TERM_DWORD_REG, TERM_REG_386, TERM_NOT_REG, TERM_BYTE_REG, TERM_KIND_AGAIN,
; TERM_KIND_AGAIN_2: TERM_REGISTER's cases: a word register (size 2, OPND_STATE bit 0; FS and GS
; only under .386), a 32-bit one under .386 (3, OPND_STATE bit 1), a byte one (1), or a name that
; is no register here: TERM_KIND_AGAIN (after TERM_BY_KIND) then takes the symbol DX by its kind
; (SYMBOL_KIND): a label or variable (kind bit 20h) becomes an address operand (size code from
; OPERAND_TYPE_KIND, OPND_TYPE its type, OPND_RELOC 3, and for a far one (size 89h) also
; OPND_RELOC bit 4 with the label in OPND_STRUC; its location, segment and frame from
; LABEL_LOCATION, and for a code label (types 7 to 9) in MASM mode its CS assumption in
; OPND_ASSUME_SEGMENT and OPND_ASSUME_FRAME with OPND_STATE bit 5); any other kind goes to
; TERM_BY_KIND.
TERM_WORD_REG	label	near
@@1:	mov	byte ptr es:[bp+OPND_SIZE], 2	;@06CFE
	or	byte ptr es:[bp+OPND_STATE], 1	;@06D03
	xor	al, al	;@06D08
	ret	;@06D0A
TERM_DWORD_REG	label	near
@@2:	cmp	ax, 10h	;@06D0B
	jb	TERM_BYTE_REG	;@06D0E
	test	word ptr ds:[MODE_FLAGS], 8	;@06D10
	je	TERM_NOT_REG	;@06D16
	mov	byte ptr es:[bp+OPND_SIZE], 3	;@06D18
	or	byte ptr es:[bp+OPND_STATE], 2	;@06D1D
	xor	al, al	;@06D22
	ret	;@06D24
TERM_REG_386	label	near
@@3:	test	word ptr ds:[MODE_FLAGS], 8	;@06D25
	jne	TERM_WORD_REG	;@06D2B
TERM_NOT_REG	label	near
@@4:	xor	ax, ax	;@06D2D
	mov	byte ptr es:[bp+OPND_FLAGS], al	;@06D2F
	mov	word ptr es:[bp+OPND_BASE], ax	;@06D33
	jmp	short TERM_KIND_AGAIN	;@06D37
TERM_BYTE_REG	label	near
@@5:	mov	byte ptr es:[bp+OPND_SIZE], 1	;@06D39
	xor	al, al	;@06D3E
	ret	;@06D40

; TERM_BY_KIND: the term's value by the symbol's kind (the table at TERM_KIND_HANDLERS).
TERM_BY_KIND:	mov	cx, bx	;@06D41
	mov	bx, dx	;@06D43
	mov	dh, al	;@06D45
	and	ax, 1Fh	;@06D47
	shl	ax, 1	;@06D4A
	mov	di, ax	;@06D4C
	jmp	word ptr [di+TERM_KIND_HANDLERS]	;@06D4E
; TERM_KIND_AGAIN: the symbol DX by kind: a type symbol (kind bit 20h) made a typed operand,
; else TERM_BY_KIND.
TERM_KIND_AGAIN:	mov	ax, dx	;@06D52
TERM_KIND_AGAIN_2	label	near
	push	es	;@06D54
	push	bp	;@06D55
	call	SYMBOL_KIND	;@06D56
	pop	bp	;@06D59
	pop	es	;@06D5A
	test	al, 20h	;@06D5B
	je	TERM_BY_KIND	;@06D5D
	mov	bx, dx	;@06D5F
	and	al, 0Fh	;@06D61
	sub	al, 80h	;@06D63
	call	OPERAND_TYPE_KIND	;@06D65
	mov	byte ptr es:[bp+OPND_SIZE], al	;@06D68
	mov	word ptr es:[bp+OPND_TYPE], di	;@06D6C
	mov	byte ptr es:[bp+OPND_RELOC], 3	;@06D70
	mov	byte ptr es:[bp+OPND_FLAGS], 4	;@06D75
	cmp	al, 89h	;@06D7A
	jne	@@1	;@06D7C
	or	byte ptr es:[bp+OPND_RELOC], 10h	;@06D7E
	mov	word ptr es:[bp+OPND_STRUC], bx	;@06D83
@@1:	call	XREF_NOTE_USE	;@06D87
	push	si	;@06D8A
	push	es	;@06D8B
	push	bp	;@06D8C
	push	bx	;@06D8D
	rol	bx, 4	;@06D8E
	mov	bp, bx	;@06D91
	and	bp, -10h	;@06D93
	and	bx, 0Fh	;@06D96
	shl	bx, 1	;@06D99
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]	;@06D9B
	pop	bx	;@06DA0
	call	LABEL_LOCATION	;@06DA1
	mov	word ptr ds:[LABEL_LOCATION_BP], bp	;@06DA4
	pop	bp	;@06DA8
	pop	es	;@06DA9
	mov	word ptr es:[bp+OPND_VALUE], ax	;@06DAA
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@06DAE
	mov	word ptr es:[bp+OPND_SEGMENT], si	;@06DB2
	mov	word ptr es:[bp+OPND_FRAME], di	;@06DB6
	jb	@@2	;@06DBA
	mov	byte ptr es:[bp+OPND_STATE], 20h	;@06DBC
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], cx	;@06DC1
	mov	ax, word ptr ds:[LABEL_LOCATION_BP]	;@06DC5
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], ax	;@06DC8
@@2:	or	byte ptr es:[bp+OPND_STATE], bl	;@06DCC
	mov	ax, si	;@06DD0
	pop	si	;@06DD2
	cmp	ax, di	;@06DD3
	jne	@@3	;@06DD5
	and	ax, ax	;@06DD7
	je	@@3	;@06DD9
	call	IS_ADDRESS_SYMBOL	;@06DDB
	jne	@@3	;@06DDE
	sub	byte ptr es:[bp+OPND_RELOC], 1	;@06DE0
@@3:	xor	al, al	;@06DE5
	ret	;@06DE7

; TERM_NEAR_LABEL: see the comment at TERM_STRUCTURE, below.
TERM_NEAR_LABEL:	call	XREF_NOTE_USE	;@06DE8
	push	si	;@06DEB
	push	bx	;@06DEC
	push	es	;@06DED
	push	bp	;@06DEE
	mov	ax, bx	;@06DEF
	call	far ptr HANDLE_ADDRESS	;@06DF1
	call	LABEL_DEFINED_HERE	;@06DF6
	mov	word ptr ds:[LABEL_LOCATION_BP], bp	;@06DF9
	pop	bp	;@06DFD
	pop	es	;@06DFE
	je	@@4	;@06DFF
	pop	bx	;@06E01
	pop	si	;@06E02
	mov	word ptr es:[bp+OPND_SYMBOL], bx	;@06E03
	jmp	TERM_UNDEFINED_ADDRESS	;@06E07
@@4:	mov	byte ptr es:[bp+OPND_SIZE], 88h	;@06E0A
	mov	byte ptr es:[bp+OPND_RELOC], 3	;@06E0F
	mov	byte ptr es:[bp+OPND_FLAGS], 4	;@06E14
	mov	word ptr es:[bp+OPND_VALUE], ax	;@06E19
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@06E1D
	mov	word ptr es:[bp+OPND_SEGMENT], si	;@06E21
	mov	word ptr es:[bp+OPND_FRAME], di	;@06E25
	or	bl, 20h	;@06E29
	mov	byte ptr es:[bp+OPND_STATE], bl	;@06E2C
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], cx	;@06E30
	mov	ax, word ptr ds:[LABEL_LOCATION_BP]	;@06E34
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], ax	;@06E37
	mov	ax, si	;@06E3B
	pop	bx	;@06E3D
	pop	si	;@06E3E
	cmp	ax, di	;@06E3F
	jne	@@5	;@06E41
	and	ax, ax	;@06E43
	je	@@5	;@06E45
	call	IS_ADDRESS_SYMBOL	;@06E47
	jne	@@5	;@06E4A
	sub	byte ptr es:[bp+OPND_RELOC], 1	;@06E4C
@@5:	xor	al, al	;@06E51
	ret	;@06E53

; TERM_REGISTER_KIND: TERM_BY_KIND for kinds 1, 2, 7 and 0Eh: a type keyword (BYTE, WORD, ...
; NEAR, FAR, from FIRST_TYPE_SYMBOL) gives its value from the table at TYPE_NAME_VALUES (1, 2, 4,
; 8, 6, 6, 10, 0FFFFh, 0FFFEh); any other text macro, macro, register name or alias is "Can't use
; macro name in expression".
TERM_REGISTER_KIND:	mov	ax, cx	;@06E54
	sub	ax, word ptr ds:[FIRST_TYPE_SYMBOL]	;@06E56
	jb	@@6	;@06E5A
	cmp	ax, 14h	;@06E5C
	jae	@@6	;@06E5F
	mov	bx, ax	;@06E61
	mov	ax, word ptr [bx+TYPE_NAME_VALUES]	;@06E63
	mov	word ptr es:[bp+OPND_VALUE], ax	;@06E67
	xor	al, al	;@06E6B
	ret	;@06E6D
@@6:	call	XREF_NOTE_USE	;@06E6E
	mov	di, bx	;@06E71
	mov	cx, 104Eh	;@06E73
	call	ERROR_REPORT_IF	;@06E76
	xor	al, al	;@06E79
	ret	;@06E7B

; TERM_UNDEFINED: a symbol not yet defined (kind 0) as a term: with a model (MODEL_AND_LANGUAGE
; bit 0) PROC, DATAPTR and CODEPTR give their distance or size by the model (0FFFFh/0FFFEh, 2/4);
; a type keyword its value from the table at TYPE_NAME_VALUES; @F and @B (MODE_FLAGS 6000h clear)
; the next or last numbered @@ label, taken again as a term; anything else is a forward reference
; (OPND_SYMBOL): an address of its type and segment when GLOBAL declared it with a type
; (TERM_UNDEFINED_ADDRESS), else a value (TERM_UNDEFINED_VALUE).
TERM_UNDEFINED:	mov	ax, cx	;@06E7C
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@06E7E
	je	@@1	;@06E83
	cmp	ax, word ptr ds:[KW_PROC]	;@06E85
	je	@@3	;@06E89
	cmp	ax, word ptr ds:[KW_DATAPTR]	;@06E8B
	je	@@4	;@06E8F
	cmp	ax, word ptr ds:[KW_CODEPTR]	;@06E91
	je	@@5	;@06E95
@@1:	sub	ax, word ptr ds:[FIRST_TYPE_SYMBOL]	;@06E97
	jb	@@6	;@06E9B
	cmp	ax, 14h	;@06E9D
	jae	@@6	;@06EA0
	mov	bx, ax	;@06EA2
	mov	ax, word ptr [bx+TYPE_NAME_VALUES]	;@06EA4
@@2:	mov	word ptr es:[bp+OPND_VALUE], ax	;@06EA8
	xor	al, al	;@06EAC
	ret	;@06EAE
@@3:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 2	;@06EAF
	mov	ax, 0FFFFh	;@06EB4
	je	@@2	;@06EB7
	mov	ax, 0FFFEh	;@06EB9
	jmp	@@2	;@06EBC
@@4:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 8	;@06EBE
	mov	ax, 2	;@06EC3
	je	@@2	;@06EC6
	mov	ax, 4	;@06EC8
	jmp	@@2	;@06ECB
@@5:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 2	;@06ECD
	mov	ax, 2	;@06ED2
	je	@@2	;@06ED5
	mov	ax, 4	;@06ED7
	jmp	@@2	;@06EDA
@@6:	test	word ptr ds:[MODE_FLAGS], 6000h	;@06EDC
	jne	@@7	;@06EE2
	cmp	cx, word ptr ds:[SYM_AT_F]	;@06EE4
	je	@@10	;@06EE8
	cmp	cx, word ptr ds:[SYM_AT_B]	;@06EEA
	je	@@11	;@06EEE
@@7:	call	XREF_NOTE_USE	;@06EF0
	mov	word ptr es:[bp+OPND_SYMBOL], bx	;@06EF3
	test	word ptr ds:[MODE_FLAGS], 1000h	;@06EF7
	jne	@@8	;@06EFD
	cmp	bx, word ptr ds:[KW_DOT]	;@06EFF
	jne	@@8	;@06F03
	or	byte ptr ds:[LINE_STATUS_FLAGS], 2	;@06F05
@@8:	push	es	;@06F0A
	push	bp	;@06F0B
	push	bx	;@06F0C
	rol	bx, 4	;@06F0D
	mov	bp, bx	;@06F10
	and	bp, -10h	;@06F12
	and	bx, 0Fh	;@06F15
	shl	bx, 1	;@06F18
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]	;@06F1A
	pop	bx	;@06F1F
	call	GLOBAL_TYPE	;@06F20
	pop	bp	;@06F23
	pop	es	;@06F24
	test	bl, 20h	;@06F25
	je	TERM_UNDEFINED_VALUE	;@06F28
	sub	bl, 0A0h	;@06F2A
	push	ax	;@06F2D
	push	bx	;@06F2E
	push	cx	;@06F2F
	call	TERM_UNDEFINED_ADDRESS	;@06F30
	pop	cx	;@06F33
	pop	bx	;@06F34
	mov	byte ptr es:[bp+OPND_SIZE], bl	;@06F35
	mov	byte ptr es:[bp+OPND_STATE], bh	;@06F39
	jcxz	@@9	;@06F3D
	mov	word ptr es:[bp+OPND_SEGMENT], cx	;@06F3F
	mov	word ptr es:[bp+OPND_FRAME], cx	;@06F43
	mov	byte ptr es:[bp+OPND_RELOC], 3	;@06F47
	mov	byte ptr es:[bp+OPND_FLAGS], 4	;@06F4C
@@9:	pop	word ptr es:[bp+OPND_TYPE]	;@06F51
	ret	;@06F55
@@10:	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]	;@06F56
	jmp	short @@12	;@06F59
@@11:	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]	;@06F5B
	and	ax, ax	;@06F5E
	je	@@13	;@06F60
	dec	ax	;@06F62
@@12:	push	si	;@06F63
	push	es	;@06F64
	push	bp	;@06F65
	call	MAKE_NUMBERED_NAME	;@06F66
	pop	bp	;@06F69
	pop	es	;@06F6A
	pop	si	;@06F6B
	mov	bx, ax	;@06F6C
	jmp	TERM_REGISTER	;@06F6E
@@13:	mov	bx, word ptr ds:[SYM_AT_AT]	;@06F71
	mov	dx, bx	;@06F75
	jmp	TERM_REGISTER	;@06F77

; TERM_UNDEFINED_ADDRESS, TERM_UNDEFINED_VALUE: an undefined name noted, as an address or a value.
TERM_UNDEFINED_ADDRESS:	call	NOTE_UNDEFINED	;@06F7A
	call	OPERAND_AS_POINTER	;@06F7D
	and	byte ptr es:[bp+OPND_STATE], 0DFh	;@06F80
	xor	ax, ax	;@06F85
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], ax	;@06F87
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], ax	;@06F8B
	ret	;@06F8F
; TERM_UNDEFINED_VALUE: an undefined name noted as a value (NOTE_UNDEFINED); AL = 0.
TERM_UNDEFINED_VALUE:	call	NOTE_UNDEFINED	;@06F90
	xor	al, al	;@06F93
	ret	;@06F95

; TERM_STRUCTURE, TERM_STRUC_MEMBER, TERM_SEGMENT_OR_GROUP, TERM_EQUALS_VALUE, TERM_EQU_VALUE,
; TERM_EXTERNAL, TERM_DIGIT_NAME, TERM_NEAR_LABEL, TERM_SEGMENT_NAME: TERM_BY_KIND's handlers for
; kinds 3, 4, 5 and 6, 8, 0Ch, 9, 0Bh, 0Fh and 10h: a structure is a type (Ideal: OPND_TYPE and size
; 8Ah; MASM: the PTR type, OPND_STATE bit 6); a member its offset typed by the member (PTR type,
; OPND_STATE bit 6); a segment or group a segment quantity (OPND_RELOC 4, frame and segment itself);
; an = or EQU equate its stored value (an undefined part, OPND_SYMBOL, noted); an external an offset
; fixup to itself (OPND_RELOC 1); a segment named only in a GROUP so far an undefined symbol
; (NOTE_UNDEFINED). TERM_DIGIT_NAME (kind 0Bh, after TERM_RECORD) sets OPND_FLAGS to 1 and keeps the
; symbol BX in OPND_NUMBER_NAME; TERM_NEAR_LABEL (kind 0Fh, above) makes a label an address operand
; of its location DX:AX, segment SI and frame DI, one not yet defined here going to
; TERM_UNDEFINED_ADDRESS.
TERM_STRUCTURE:	call	XREF_NOTE_USE	;@06F96
	test	word ptr ds:[MODE_FLAGS], 1000h	;@06F99
	je	@@1	;@06F9F
	mov	word ptr es:[bp+OPND_TYPE], bx	;@06FA1
	mov	byte ptr es:[bp+OPND_SIZE], 8Ah	;@06FA5
	xor	al, al	;@06FAA
	ret	;@06FAC
@@1:	mov	byte ptr es:[bp+OPND_PTR_SIZE], 8Ah	;@06FAD
	mov	word ptr es:[bp+OPND_PTR_TYPE], bx	;@06FB2
	mov	byte ptr es:[bp+OPND_STATE], 40h	;@06FB6
	ret	;@06FBB
TERM_STRUC_MEMBER:	call	XREF_NOTE_USE	;@06FBC
	push	es	;@06FBF
	push	bp	;@06FC0
	mov	ax, bx	;@06FC1
	call	far ptr HANDLE_ADDRESS	;@06FC3
	call	STRUC_MEMBER_FIELDS	;@06FC8
	pop	bp	;@06FCB
	pop	es	;@06FCC
	mov	word ptr es:[bp+OPND_VALUE], ax	;@06FCD
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@06FD1
	sub	bl, 0A0h	;@06FD5
	mov	byte ptr es:[bp+OPND_PTR_SIZE], bl	;@06FD8
	mov	word ptr es:[bp+OPND_PTR_TYPE], cx	;@06FDC
	mov	byte ptr es:[bp+OPND_STATE], 40h	;@06FE0
	xor	al, al	;@06FE5
	ret	;@06FE7
TERM_SEGMENT_OR_GROUP:	call	XREF_NOTE_USE	;@06FE8
	mov	byte ptr es:[bp+OPND_RELOC], 4	;@06FEB
	mov	byte ptr es:[bp+OPND_FLAGS], 4	;@06FF0
	mov	byte ptr es:[bp+OPND_STATE], 1	;@06FF5
	mov	word ptr es:[bp+OPND_FRAME], bx	;@06FFA
	mov	word ptr es:[bp+OPND_SEGMENT], bx	;@06FFE
	xor	al, al	;@07002
	ret	;@07004
TERM_SEGMENT_NAME:	call	XREF_NOTE_USE	;@07005
	mov	word ptr es:[bp+OPND_SYMBOL], bx	;@07008
	call	NOTE_UNDEFINED	;@0700C
	xor	al, al	;@0700F
	ret	;@07011
TERM_EQU_VALUE:	call	XREF_NOTE_USE	;@07012
	mov	ax, bx	;@07015
	call	far ptr HANDLE_ADDRESS	;@07017
	call	LOAD_EQUATE_VALUE	;@0701C
	jmp	short @@2	;@0701F
TERM_EQUALS_VALUE	label	near
	call	XREF_NOTE_USE	;@07021
	mov	ax, bx	;@07024
	call	far ptr HANDLE_ADDRESS	;@07026
	call	SYMBOL_CURRENT_VALUE	;@0702B
@@2:	call	far ptr HANDLE_ADDRESS	;@0702E
	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@07033
	je	@@3	;@07038
	call	NOTE_UNDEFINED	;@0703A
@@3:	xor	al, al	;@0703D
	ret	;@0703F
TERM_EXTERNAL:	call	XREF_NOTE_USE	;@07040
	mov	byte ptr es:[bp+OPND_RELOC], 1	;@07043
	mov	byte ptr es:[bp+OPND_FLAGS], 4	;@07048
	mov	word ptr es:[bp+OPND_FRAME], bx	;@0704D
	mov	word ptr es:[bp+OPND_SEGMENT], bx	;@07051
	xor	al, al	;@07055
	ret	;@07057

; TERM_RECORD, TERM_RECORD_FIELD: a record (kind 0Dh) as a term: followed by "<...>" its initial
; value with those field values (RECORD_INIT_VALUE), else its mask; a record field (kind 0Ah) is
; its shift count.
TERM_RECORD:	call	XREF_NOTE_USE	;@07058
	mov	ax, bx	;@0705B
	push	es	;@0705D
	push	bp	;@0705E
	push	bx	;@0705F
	call	RECORD_INIT_VALUE	;@07060
	pop	bx	;@07063
	je	@@4	;@07064
	mov	ax, bx	;@07066
	call	far ptr HANDLE_ADDRESS	;@07068
	call	SYMBOL_MASK	;@0706D
@@4:	pop	bp	;@07070
	pop	es	;@07071
	mov	word ptr es:[bp+OPND_VALUE], ax	;@07072
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@07076
	xor	al, al	;@0707A
	ret	;@0707C
TERM_RECORD_FIELD:	call	XREF_NOTE_USE	;@0707D
	push	es	;@07080
	push	bp	;@07081
	mov	ax, bx	;@07082
	call	far ptr HANDLE_ADDRESS	;@07084
; TERM_FIELD_SHIFT: a record field's term: its shift.
TERM_FIELD_SHIFT	label	near
	call	RECORD_FIELD_SHIFT	;@07089
	pop	bp	;@0708C
	pop	es	;@0708D
	mov	word ptr es:[bp+OPND_VALUE], ax	;@0708E
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@07092
	xor	al, al	;@07096
	ret	;@07098
TERM_DIGIT_NAME:	mov	byte ptr es:[bp+OPND_FLAGS], 1	;@07099
	mov	word ptr es:[bp+OPND_NUMBER_NAME], bx	;@0709E
	xor	al, al	;@070A2
	ret	;@070A4

; SET_LEFT_OPERAND, LEFT_OPERAND_OK, SET_OPERANDS, RIGHT_OPERAND_OK: an operator's operands kept
; and made final (RESOLVE_OPERAND): SET_LEFT_OPERAND the one operand ES:BP, kept at
; [LEFT_OPERAND]; SET_OPERANDS the left operand AX:DI and the right ES:BP, kept at [LEFT_OPERAND]
; and [RIGHT_OPERAND], the left's undefined symbol (OPND_SYMBOL) and OPND_STATE bits 7 and 4
; passed on to the right, ES:BP the right on return; LEFT_OPERAND_OK and RIGHT_OPERAND_OK return
; with ES:BP = that operand and AL = 0.
SET_LEFT_OPERAND:	mov	word ptr ds:[LEFT_OPERAND], bp	;@070A5
	mov	word ptr ds:[LEFT_OPERAND+2], es	;@070A9
	jmp	RESOLVE_OPERAND	;@070AD
; LEFT_OPERAND_OK: return with ES:BP = the left operand ([LEFT_OPERAND]), AL = 0.
LEFT_OPERAND_OK:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@070B0
	xor	al, al	;@070B4
	ret	;@070B6
SET_OPERANDS:	mov	word ptr ds:[LEFT_OPERAND], di	;@070B7
	mov	word ptr ds:[LEFT_OPERAND+2], ax	;@070BB
	mov	word ptr ds:[RIGHT_OPERAND], bp	;@070BE
	mov	word ptr ds:[RIGHT_OPERAND+2], es	;@070C2
	mov	es, ax	;@070C6
	mov	bp, di	;@070C8
	call	RESOLVE_OPERAND	;@070CA
	mov	ax, word ptr es:[bp+OPND_SYMBOL]	;@070CD
	mov	bl, byte ptr es:[bp+OPND_STATE]	;@070D1
	and	bl, 90h	;@070D5
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@070D8
	or	byte ptr es:[bp+OPND_STATE], bl	;@070DC
	and	ax, ax	;@070E0
	je	@@1	;@070E2
	mov	word ptr es:[bp+OPND_SYMBOL], ax	;@070E4
@@1:	jmp	RESOLVE_OPERAND	;@070E8
; INHERIT_TYPE_JUMP: INHERIT_TYPE_CHECK, then return with the right operand (RIGHT_OPERAND_OK).
INHERIT_TYPE_JUMP:	call	INHERIT_TYPE_CHECK	;@070EB
; RIGHT_OPERAND_OK: return with ES:BP = the right operand ([RIGHT_OPERAND]), AL = 0.
RIGHT_OPERAND_OK:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@070EE
	xor	al, al	;@070F2
	ret	;@070F4

; SCALAR_OPERANDS, SCALAR_LEFT, SCALAR_LEFT_2: both operands (or the left one) must be absolute
; plain numbers of at most a doubleword (NEED_SCALAR, CHECK_OPERAND_SIZE, NEED_ABSOLUTE);
; SCALAR_OPERANDS first takes the left's segment override (INHERIT_OVERRIDE_CHECK) and passes its
; OPND_STATE bits 0-1 to the right; SCALAR_LEFT_2 lets a register operand (OPND_FLAGS 40h) through
; without the absolute check.
SCALAR_OPERANDS:	call	SET_OPERANDS	;@070F5
	call	INHERIT_OVERRIDE_CHECK	;@070F8
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@070FB
	call	NEED_SCALAR	;@070FF
	call	CHECK_OPERAND_SIZE	;@07102
	call	NEED_ABSOLUTE	;@07105
	mov	al, byte ptr es:[bp+OPND_STATE]	;@07108
	and	al, 3	;@0710C
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0710E
	or	byte ptr es:[bp+OPND_STATE], al	;@07112
	call	NEED_SCALAR	;@07116
	call	CHECK_OPERAND_SIZE	;@07119
	jmp	NEED_ABSOLUTE	;@0711C
SCALAR_LEFT:	call	SET_LEFT_OPERAND	;@0711F
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@07122
	call	NEED_SCALAR	;@07126
	call	CHECK_OPERAND_SIZE	;@07129
	jmp	NEED_ABSOLUTE	;@0712C
SCALAR_LEFT_2:	call	SET_LEFT_OPERAND	;@0712F
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@07132
	call	NEED_SCALAR	;@07136
	call	CHECK_OPERAND_SIZE	;@07139
	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@0713C
	jne	@@1	;@07141
	jmp	NEED_ABSOLUTE	;@07143
@@1:	ret	;@07146

; SCALAR_LEFT_CHECK: HIGH's and LOW's operand: made final (SET_LEFT_OPERAND), a plain number of at
; most a doubleword with no registers, made a byte (OPND_SIZE 1); a relocatable one must be an
; offset (OPND_RELOC kind 1), else "Expecting offset quantity" and its fixup dropped.
SCALAR_LEFT_CHECK:	call	SET_LEFT_OPERAND	;@07147
	call	NEED_SCALAR	;@0714A
	call	CHECK_OPERAND_SIZE	;@0714D
	call	CHECK_NO_REGISTERS_2	;@07150
	mov	byte ptr es:[bp+OPND_SIZE], 1	;@07153
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@07158
	je	@@1	;@0715D
	mov	al, byte ptr es:[bp+OPND_RELOC]	;@0715F
	and	al, 7	;@07163
	cmp	al, 1	;@07165
	jne	@@2	;@07167
@@1:	ret	;@07169
@@2:	mov	cx, 6Ch	;@0716A
	jmp	ERROR_REPORT_CLEAR	;@0716D

; POINTER_LEFT: the left operand checked as an address (for OFFSET, SEG).
POINTER_LEFT:	call	SET_LEFT_OPERAND	;@07170
	call	CHECK_POINTER_KIND	;@07173
	call	OPERAND_AS_POINTER	;@07176
	mov	byte ptr es:[bp+OPND_SIZE], 0	;@07179
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@0717E
	je	@@1	;@07183
	mov	al, byte ptr es:[bp+OPND_RELOC]	;@07185
	and	al, 7	;@07189
	cmp	al, 4	;@0718B
	jae	@@2	;@0718D
@@1:	ret	;@0718F
@@2:	mov	cx, 6Dh	;@07190
	jmp	ERROR_REPORT_CLEAR	;@07193

; CHECK_POINTER_KIND: a non-pointer operand must be convertible to one (else "Can't convert to
; pointer").
CHECK_POINTER_KIND:	mov	al, byte ptr es:[bp+OPND_SIZE]	;@07196
	test	al, 80h	;@0719A
	je	CHECK_POINTER_CONVERT	;@0719C
	ret	;@0719E

; CHECK_POINTER_CONVERT: "Can't convert to pointer" unless the operand's size code AL is 0, 2 or 3
; (none, word, doubleword); the size is then cleared (OPND_SIZE 0).
CHECK_POINTER_CONVERT:	cmp	al, 2	;@0719F
	je	@@1	;@071A1
	cmp	al, 3	;@071A3
	je	@@1	;@071A5
	cmp	al, 0	;@071A7
	je	@@1	;@071A9
	mov	cx, 1Ah	;@071AB
	call	ERROR_REPORT_IF	;@071AE
@@1:	mov	byte ptr es:[bp+OPND_SIZE], 0	;@071B1
	ret	;@071B6

; NEED_TYPE_KIND, NEED_TYPE_KIND_2: the operand must be a type (kinds 8Ah, or 80h-86h), else
; "Argument to operation or instruction has illegal size".
NEED_TYPE_KIND:	mov	al, byte ptr es:[bp+OPND_SIZE]	;@071B7
	test	al, 80h	;@071BB
	je	@@2	;@071BD
@@1:	cmp	al, 8Ah	;@071BF
	jne	@@3	;@071C1
	ret	;@071C3
@@2:	call	CHECK_POINTER_CONVERT	;@071C4
	jmp	@@1	;@071C7
@@3:	mov	byte ptr es:[bp+OPND_SIZE], 80h	;@071C9
	mov	cx, 16h	;@071CE
	jmp	ERROR_REPORT_IF	;@071D1
NEED_TYPE_KIND_2:	mov	al, byte ptr es:[bp+OPND_SIZE]	;@071D4
	test	al, 80h	;@071D8
	je	@@2	;@071DA
@@1:	cmp	al, 87h	;@071DC
	jae	@@3	;@071DE
	ret	;@071E0
@@2:	call	CHECK_POINTER_CONVERT	;@071E1
	jmp	@@1	;@071E4
@@3:	mov	byte ptr es:[bp+OPND_SIZE], 80h	;@071E6
	mov	cx, 16h	;@071EB
	jmp	ERROR_REPORT_IF	;@071EE

; NEED_SCALAR: the operand ES:BP must be a plain number: an OFFSET operand (OPND_STATE bit 4) is
; turned into its value form (OPERAND_VALUE_FORM); a typed address (OPND_SIZE bit 7) is "Expecting
; scalar type" and loses its address parts (size bit 7, fixup, OPND_RELOC, segment, frame,
; override), its value kept.
NEED_SCALAR:	test	byte ptr es:[bp+OPND_STATE], 10h	;@071F1
	jne	@@1	;@071F6
	test	byte ptr es:[bp+OPND_SIZE], 80h	;@071F8
	jne	@@2	;@071FD
	ret	;@071FF
@@1:	jmp	OPERAND_VALUE_FORM	;@07200
@@2:	and	byte ptr es:[bp+OPND_SIZE], 7Fh	;@07203
	and	byte ptr es:[bp+OPND_FLAGS], 0FBh	;@07208
	xor	ax, ax	;@0720D
	mov	byte ptr es:[bp+OPND_RELOC], al	;@0720F
	mov	word ptr es:[bp+OPND_SEGMENT], ax	;@07213
	mov	word ptr es:[bp+OPND_FRAME], ax	;@07217
	mov	word ptr es:[bp+OPND_OVERRIDE], ax	;@0721B
	mov	cx, 15h	;@0721F
	jmp	ERROR_REPORT_IF	;@07222

; OPERAND_AS_POINTER: the operand ES:BP made a pointer (OPND_SIZE bit 7) unless it is one: in
; Ideal mode a [] memory reference (OPND_FLAGS bit 7) is "Illegal memory reference" and the bit
; dropped; in MASM mode an operand with a pending segment part (OPND_STATE bit 5) goes to
; OPERAND_TO_TYPE; otherwise it goes through the segment register its base register implies
; (OPERAND_BASE_SEGMENT), with that register's assumption as its segment (OPERAND_TO_POINTER).
; (formerly CHECK_MEMORY_REFERENCE).
OPERAND_AS_POINTER:	test	byte ptr es:[bp+OPND_SIZE], 80h	;@07225
	je	@@1	;@0722A
	ret	;@0722C
@@1:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0722D
	je	@@2	;@07233
	test	byte ptr es:[bp+OPND_FLAGS], 80h	;@07235
	je	@@3	;@0723A
	mov	cx, 1Eh	;@0723C
	call	ERROR_REPORT_IF	;@0723F
	and	byte ptr es:[bp+OPND_FLAGS], 7Fh	;@07242
	jmp	short @@3	;@07247
@@2:	test	byte ptr es:[bp+OPND_STATE], 20h	;@07249
	je	@@3	;@0724E
	jmp	OPERAND_TO_TYPE	;@07250
@@3:	call	OPERAND_BASE_SEGMENT	;@07253
	push	es	;@07256
	push	bp	;@07257
	call	far ptr HANDLE_ADDRESS	;@07258
	call	SYMBOL_CURRENT_VALUE	;@0725D
	call	far ptr HANDLE_ADDRESS	;@07260
	mov	di, bp	;@07265
	mov	ax, es	;@07267
	pop	bp	;@07269
	pop	es	;@0726A
	jmp	OPERAND_TO_POINTER	;@0726B

; CHECK_MUL_OPERANDS, CHECK_OVERRIDE_OPERAND: an operand checked, each fault reported and its part
; dropped: for * (CHECK_MUL_OPERANDS) no memory reference, no index register (one register only)
; and no relocatable quantity ("Relative quantity illegal"); for the segment part left of ":"
; (CHECK_OVERRIDE_OPERAND) no memory reference, no index register and no register multiplier
; ("Illegal register multiplier"). (formerly CHECK_INDEX_OPERANDS).
CHECK_MUL_OPERANDS:	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@0726E
	test	al, 94h	;@07272
	jne	@@1	;@07274
	ret	;@07276
@@1:	test	al, 80h	;@07277
	je	@@2	;@07279
	mov	cx, 1Eh	;@0727B
	call	ERROR_REPORT_IF	;@0727E
	and	al, 7Fh	;@07281
@@2:	test	al, 10h	;@07283
	je	@@3	;@07285
	mov	cx, 1Ch	;@07287
	call	ERROR_REPORT_IF	;@0728A
	and	al, 0EFh	;@0728D
	mov	word ptr es:[bp+OPND_INDEX], 0	;@0728F
@@3:	test	al, 4	;@07295
	je	@@4	;@07297
	mov	byte ptr es:[bp+OPND_FLAGS], al	;@07299
	mov	cx, 6Eh	;@0729D
	jmp	ERROR_REPORT_CLEAR	;@072A0
@@4:	mov	byte ptr es:[bp+OPND_FLAGS], al	;@072A3
	ret	;@072A7

; ERROR_IF_MEMORY: "Illegal memory reference" when the operand ES:BP is one.
ERROR_IF_MEMORY:	test	byte ptr es:[bp+OPND_FLAGS], 80h	;@072A8
	jne	@@1	;@072AD
	ret	;@072AF
@@1:	and	byte ptr es:[bp+OPND_FLAGS], 7Fh	;@072B0
	mov	cx, 1Eh	;@072B5
	jmp	ERROR_REPORT_IF	;@072B8
CHECK_OVERRIDE_OPERAND:	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@072BB
	test	al, 0B0h	;@072BF
	jne	@@1	;@072C1
	ret	;@072C3
@@1:	test	al, 80h	;@072C4
	je	@@2	;@072C6
	mov	cx, 1Eh	;@072C8
	call	ERROR_REPORT_IF	;@072CB
	and	al, 7Fh	;@072CE
@@2:	test	al, 10h	;@072D0
	je	@@3	;@072D2
	mov	cx, 1Ch	;@072D4
	call	ERROR_REPORT_IF	;@072D7
	and	al, 0EFh	;@072DA
	mov	word ptr es:[bp+OPND_INDEX], 0	;@072DC
@@3:	test	al, 20h	;@072E2
	je	@@4	;@072E4
	mov	cx, 1Dh	;@072E6
	call	ERROR_REPORT_IF	;@072E9
	and	al, 0DFh	;@072EC
	mov	word ptr es:[bp+OPND_SCALE], 1	;@072EE
@@4:	mov	byte ptr es:[bp+OPND_FLAGS], al	;@072F4
	ret	;@072F8

; NOTE_UNDEFINED, NOTE_UNDEFINED_2: an undefined symbol, for NOTE_UNDEFINED the one in the operand
; ES:BP (OPND_SYMBOL): in the first pass (PASS_FLAGS 0Bh clear) the line is marked as a forward
; reference ([LINE_STATUS_FLAGS] bit 0), or, while errors are held off, the symbol itself
; (NOTE_UNDEFINED_REF_3); in a later pass "Undefined symbol" (ERROR_REPORT_IF), but not during a
; trial parse, nor while PASS_FLAGS bit 3 is clear and locations have changed (LOCATION_CHANGED).
; NOTE_UNDEFINED_2 (at 0E87C in TASMX2), for the symbol DX, only marks the line in the first pass
; and otherwise always reports "Undefined symbol" (ERROR_REPORT), without those exceptions.
NOTE_UNDEFINED:	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@072F9
	jne	@@3	;@072FE
	cmp	byte ptr ds:[ERRORS_HELD_OFF], 0	;@07300
	jne	@@2	;@07305
	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@07307
@@1:	ret	;@0730C
@@2:	push	es	;@0730D
	push	bp	;@0730E
	mov	ax, word ptr es:[bp+OPND_SYMBOL]	;@0730F
	call	far ptr HANDLE_ADDRESS	;@07313
	call	NOTE_UNDEFINED_REF_3	;@07318
	pop	bp	;@0731B
	pop	es	;@0731C
	ret	;@0731D
@@3:	test	byte ptr ds:[PASS_FLAGS], 8	;@0731E
	jne	@@4	;@07323
	cmp	byte ptr ds:[LOCATION_CHANGED], 0	;@07325
	jne	@@1	;@0732A
@@4:	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0	;@0732C
	jne	@@1	;@07331
	mov	cx, 102Bh	;@07333
	mov	di, word ptr es:[bp+OPND_SYMBOL]	;@07336
	jmp	ERROR_REPORT_IF	;@0733A

; ADD_REGISTERS: the registers of two operands added together (base and index): "Too many
; registers in expression", "Too many register multipliers in expression".
ADD_REGISTERS:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0733D
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@07341
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@07345
	mov	ah, byte ptr es:[bp+OPND_FLAGS]	;@07349
	test	al, 40h	;@0734D
	je	@@3	;@0734F
	test	ah, 40h	;@07351
	je	@@3	;@07354
	test	al, 20h	;@07356
	je	@@1	;@07358
	test	ah, 20h	;@0735A
	je	@@1	;@0735D
	and	byte ptr es:[bp+OPND_FLAGS], 0DFh	;@0735F
	mov	word ptr es:[bp+OPND_SCALE], 1	;@07364
	mov	cx, 1Bh	;@0736A
	call	ERROR_REPORT_IF	;@0736D
@@1:	test	al, 10h	;@07370
	jne	@@2	;@07372
	test	ah, 10h	;@07374
	je	@@3	;@07377
@@2:	xor	cx, cx	;@07379
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0737B
	mov	word ptr es:[bp+OPND_INDEX], cx	;@0737F
	and	byte ptr es:[bp+OPND_FLAGS], 0EFh	;@07383
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@07388
	mov	word ptr es:[bp+OPND_INDEX], cx	;@0738C
	and	byte ptr es:[bp+OPND_FLAGS], 0EFh	;@07390
	mov	cx, 1Ch	;@07395
	call	ERROR_REPORT_IF	;@07398
@@3:	lds	di, dword ptr ds:[LEFT_OPERAND]	;@0739B
	test	byte ptr [di+OPND_FLAGS], 20h	;@0739F
	je	@@5	;@073A3
	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@073A5
	je	@@4	;@073AA
	or	byte ptr es:[bp+OPND_FLAGS], 10h	;@073AC
	mov	ax, word ptr es:[bp+OPND_BASE]	;@073B1
	mov	word ptr es:[bp+OPND_INDEX], ax	;@073B5
@@4:	or	byte ptr es:[bp+OPND_FLAGS], 60h	;@073B9
	mov	ax, word ptr [di+OPND_BASE]	;@073BE
	mov	word ptr es:[bp+OPND_BASE], ax	;@073C1
	mov	ax, word ptr [di+OPND_SCALE]	;@073C5
	mov	word ptr es:[bp+OPND_SCALE], ax	;@073C8
	test	byte ptr [di+OPND_FLAGS], 10h	;@073CC
	je	@@7	;@073D0
	or	byte ptr es:[bp+OPND_FLAGS], 10h	;@073D2
	mov	ax, word ptr [di+OPND_INDEX]	;@073D7
	mov	word ptr es:[bp+OPND_INDEX], ax	;@073DA
	jmp	short @@7	;@073DE
@@5:	test	byte ptr [di+OPND_FLAGS], 40h	;@073E0
	je	@@7	;@073E4
	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@073E6
	jne	@@6	;@073EB
	mov	al, byte ptr [di+OPND_FLAGS]	;@073ED
	and	al, 70h	;@073F0
	or	byte ptr es:[bp+OPND_FLAGS], al	;@073F2
	mov	ax, word ptr [di+OPND_BASE]	;@073F6
	mov	word ptr es:[bp+OPND_BASE], ax	;@073F9
	mov	ax, word ptr [di+OPND_INDEX]	;@073FD
	mov	word ptr es:[bp+OPND_INDEX], ax	;@07400
	mov	word ptr es:[bp+OPND_SCALE], 1	;@07404
	jmp	short @@7	;@0740A
@@6:	or	byte ptr es:[bp+OPND_FLAGS], 10h	;@0740C
	mov	ax, word ptr [di+OPND_BASE]	;@07411
	mov	word ptr es:[bp+OPND_INDEX], ax	;@07414
@@7:	mov	ax, ss	;@07418
	mov	ds, ax	;@0741A
	ret	;@0741C

; INHERIT_TYPE_CHECK, INHERIT_TYPE: a binary operator's result takes the left operand's type
; (+1Ch, +25h) when the right one has none.
INHERIT_TYPE_CHECK:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0741D
	test	byte ptr es:[bp+OPND_SIZE], 80h	;@07421
	jne	INHERIT_TYPE_RET	;@07426
	test	byte ptr es:[bp+OPND_STATE], 40h	;@07428
	je	INHERIT_TYPE	;@0742D
	ret	;@0742F
INHERIT_TYPE:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@07430
	test	byte ptr es:[bp+OPND_STATE], 40h	;@07434
	je	INHERIT_TYPE_RET	;@07439
	mov	bl, byte ptr es:[bp+OPND_PTR_SIZE]	;@0743B
	mov	ax, word ptr es:[bp+OPND_PTR_TYPE]	;@0743F
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@07443
	mov	word ptr es:[bp+OPND_PTR_TYPE], ax	;@07447
	mov	byte ptr es:[bp+OPND_PTR_SIZE], bl	;@0744B
	or	byte ptr es:[bp+OPND_STATE], 40h	;@0744F
; INHERIT_TYPE_RET: INHERIT_TYPE's return, also taken by INHERIT_TYPE_CHECK and INHERIT_TYPE when
; there is nothing to pass on. (formerly NOTE_UNDEFINED_RET).
INHERIT_TYPE_RET:	ret	;@07454

; INHERIT_OVERRIDE_CHECK, INHERIT_OVERRIDE: the same for a segment override (+1Eh to +22h).
INHERIT_OVERRIDE_CHECK:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@07455
	test	byte ptr es:[bp+OPND_STATE], 20h	;@07459
	je	INHERIT_OVERRIDE	;@0745E
	ret	;@07460
INHERIT_OVERRIDE:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@07461
	test	byte ptr es:[bp+OPND_STATE], 20h	;@07465
	je	@@1	;@0746A
	mov	ax, word ptr es:[bp+OPND_ASSUME_REG]	;@0746C
	mov	bx, word ptr es:[bp+OPND_ASSUME_FRAME]	;@07470
	mov	dx, word ptr es:[bp+OPND_ASSUME_SEGMENT]	;@07474
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@07478
	or	byte ptr es:[bp+OPND_STATE], 20h	;@0747C
	mov	word ptr es:[bp+OPND_ASSUME_REG], ax	;@07481
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], bx	;@07485
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], dx	;@07489
@@1:	ret	;@0748D

; OPERAND_TO_TYPE: the operand made a typed address (OPND_SIZE set to 80h unless its bit 7 is
; already set) from its pending segment part: OPND_ASSUME_REG becomes its override (+14h),
; OPND_ASSUME_FRAME its segment word (+16h), and OPND_ASSUME_SEGMENT, when set, its frame (and its
; segment if it had no fixup), with a fixup (OPND_FLAGS bit 2; OPND_RELOC kind below 2 raised by
; 2).
OPERAND_TO_TYPE:	mov	ax, word ptr es:[bp+OPND_ASSUME_REG]	;@0748E
	mov	word ptr es:[bp+OPND_OVERRIDE], ax	;@07492
	mov	ax, word ptr es:[bp+OPND_ASSUME_FRAME]	;@07496
	mov	word ptr es:[bp+OPND_FIELD_16], ax	;@0749A
	test	byte ptr es:[bp+OPND_SIZE], 80h	;@0749E
	jne	@@1	;@074A3
	mov	byte ptr es:[bp+OPND_SIZE], 80h	;@074A5
@@1:	mov	ax, word ptr es:[bp+OPND_ASSUME_SEGMENT]	;@074AA
	and	ax, ax	;@074AE
	je	@@4	;@074B0
	mov	word ptr es:[bp+OPND_FRAME], ax	;@074B2
	mov	bx, ax	;@074B6
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@074B8
	jne	@@2	;@074BD
	mov	word ptr es:[bp+OPND_SEGMENT], bx	;@074BF
@@2:	mov	al, byte ptr es:[bp+OPND_RELOC]	;@074C3
	and	al, 7	;@074C7
	cmp	al, 2	;@074C9
	jae	@@3	;@074CB
	add	byte ptr es:[bp+OPND_RELOC], 2	;@074CD
@@3:	or	byte ptr es:[bp+OPND_FLAGS], 4	;@074D2
@@4:	ret	;@074D7

; OPERAND_TO_POINTER: the operand ES:BP made a pointer (OPND_SIZE bit 7) reached through the
; segment operand AX:DI (the left side of "segment:", or the value a segment register is assumed
; to): in Ideal mode a segment or group quantity in ES:BP is "Expecting offset or pointer
; quantity"; when AX:DI is a defined relocatable value its segment becomes ES:BP's frame and
; OPND_ASSUME_SEGMENT (and ES:BP's segment if ES:BP had no fixup) and ES:BP gets a fixup; AX:DI's
; value (unsigned 16 bits) goes to OPND_FIELD_16 and OPND_ASSUME_FRAME, and OPND_STATE bit 5 is
; set.
OPERAND_TO_POINTER:	mov	bx, ax	;@074D8
	or	byte ptr es:[bp+OPND_SIZE], 80h	;@074DA
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@074DF
	je	@@1	;@074E4
	test	word ptr ds:[MODE_FLAGS], 1000h	;@074E6
	je	@@1	;@074EC
	mov	al, byte ptr es:[bp+OPND_RELOC]	;@074EE
	and	al, 7	;@074F2
	cmp	al, 4	;@074F4
	jb	@@1	;@074F6
	push	bx	;@074F8
	mov	cx, 6Dh	;@074F9
	call	ERROR_REPORT_CLEAR	;@074FC
	pop	bx	;@074FF
@@1:	mov	ds, bx	;@07500
	test	byte ptr [di+OPND_FLAGS], 4	;@07502
	je	@@4	;@07506
	cmp	word ptr [di+OPND_SYMBOL], 0	;@07508
	jne	@@4	;@0750C
	mov	bx, word ptr [di+OPND_SEGMENT]	;@0750E
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@07511
	jne	@@2	;@07516
	mov	word ptr es:[bp+OPND_SEGMENT], bx	;@07518
@@2:	mov	al, byte ptr es:[bp+OPND_RELOC]	;@0751C
	and	al, 7	;@07520
	cmp	al, 2	;@07522
	jae	@@3	;@07524
	add	byte ptr es:[bp+OPND_RELOC], 2	;@07526
@@3:	mov	word ptr es:[bp+OPND_FRAME], bx	;@0752B
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], bx	;@0752F
	or	byte ptr es:[bp+OPND_FLAGS], 4	;@07533
@@4:	push	es	;@07538
	push	bp	;@07539
	mov	ax, ds	;@0753A
	mov	es, ax	;@0753C
	mov	bp, di	;@0753E
	push	ss	;@07540
	pop	ds	;@07541
	call	CHECK_UNSIGNED_16	;@07542
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@07545
	pop	bp	;@07549
	pop	es	;@0754A
	mov	word ptr es:[bp+OPND_FIELD_16], ax	;@0754B
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], ax	;@0754F
	or	byte ptr es:[bp+OPND_STATE], 20h	;@07553
	ret	;@07558

; ERROR_REPORT_IF: ERROR_REPORT, unless errors are held off ([ERRORS_HELD_OFF]).
ERROR_REPORT_IF:	cmp	byte ptr ds:[ERRORS_HELD_OFF], 0	;@07559
	jne	@@1	;@0755E
	jmp	ERROR_REPORT	;@07560
@@1:	ret	;@07563

; PUSH_ARGUMENT_SIZE: a CALL argument's size: a memory or register operand must be a word or
; doubleword, or under .386 also six bytes (NEED_POINTER_SIZE), an immediate takes PUSH's size
; (PUSH_OPERAND_SIZE); AX = the bytes it pushes (2, 4 or 6; 0 for any other size), added to
; FRAME_OFFSET by CALL_PUSH_ARGUMENT.
PUSH_ARGUMENT_SIZE:	test	byte ptr es:[bp+OPND_SIZE], 80h	;@07564
	jne	@@1	;@07569
	test	byte ptr es:[bp+OPND_FLAGS], 0C0h	;@0756B
	je	@@2	;@07570
@@1:	call	WARN_NEEDS_BRACKETS	;@07572
	call	NEED_POINTER_SIZE	;@07575
	jmp	short @@3	;@07578
@@2:	call	ERROR_NOT_SCALAR	;@0757A
	call	PUSH_OPERAND_SIZE	;@0757D
@@3:	mov	bl, byte ptr es:[bp+OPND_SIZE]	;@07580
	and	bl, 7Fh	;@07584
	mov	ax, 2	;@07587
	cmp	bl, 2	;@0758A
	je	@@4	;@0758D
	mov	ax, 4	;@0758F
	cmp	bl, 3	;@07592
	je	@@4	;@07595
	mov	ax, 6	;@07597
	cmp	bl, 5	;@0759A
	je	@@4	;@0759D
	xor	ax, ax	;@0759F
@@4:	ret	;@075A1

; ASSUME_NOTHING_FS_GS: .386 adds FS and GS, assumed to nothing.
ASSUME_NOTHING_FS_GS:	mov	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@075A2
	add	ax, 54h	;@075A5
	mov	cx, 2	;@075A8
@@1:	call	IS_REGISTER_SYMBOL	;@075AB
	je	@@2	;@075AE
	call	ASSUME_NOTHING_REG	;@075B0
@@2:	add	ax, 2	;@075B3
	loop	@@1	;@075B6
	ret	;@075B8

; ASSUME_NOTHING_ALL, ASSUME_NOTHING_REG: every segment register (four, or six under .386)
; assumed to nothing; one (AX) assumed to nothing.
ASSUME_NOTHING_ALL:	mov	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@075B9
	add	ax, 4Ch	;@075BC
	mov	cx, 6	;@075BF
	test	word ptr ds:[MODE_FLAGS], 8	;@075C2
	jne	@@1	;@075C8
	sub	cx, 2	;@075CA
@@1:	call	ASSUME_NOTHING_REG	;@075CD
	add	ax, 2	;@075D0
	loop	@@1	;@075D3
	ret	;@075D5
ASSUME_NOTHING_REG:	push	cx	;@075D6
	push	ax	;@075D7
	call	NEW_OPERAND	;@075D8
	call	far ptr ADDRESS_HANDLE	;@075DB
	mov	cx, ax	;@075E0
	pop	ax	;@075E2
	push	ax	;@075E3
	call	far ptr HANDLE_ADDRESS	;@075E4
	mov	ax, cx	;@075E9
	call	CHECK_REGISTER_NAME	;@075EB
	jne	@@1	;@075EE
	call	DEFINE_SEGREG_ASSUME	;@075F0
@@1:	pop	ax	;@075F3
	pop	cx	;@075F4
	ret	;@075F5

; EMIT_PROLOG: a procedure's entry code, queued as source lines read from "PROCBEGIN"
; (UNLIST_LINE_ALWAYS first when PASS_FLAGS bit 0 and LISTING_FLAGS bit 3): for a procedure with a
; language ([PROC_LANGUAGE_FLAGS] bit 4) by its prolog type (PROLOG_BY_TYPE, the table at
; PROLOG_HANDLERS); in every case the current line (LINE_BUFFER) is queued after it and the queued
; text started (QUEUE_AND_START_LINE).
EMIT_PROLOG:	test	byte ptr ds:[PASS_FLAGS], 1	;@075F6
	je	@@1	;@075FB
	test	word ptr ds:[LISTING_FLAGS], 8	;@075FD
	je	@@1	;@07603
	call	far ptr UNLIST_LINE_ALWAYS	;@07605
@@1:	push	ss	;@0760A
	pop	es	;@0760B
	mov	di, PROCBEGIN_NAME	;@0760C
	mov	cx, 9	;@0760F
	call	far ptr PUSH_SOURCE	;@07612
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 10h	;@07617
	jne	PROLOG_BY_TYPE	;@0761C

; QUEUE_AND_START_LINE: the text line at LINE_BUFFER queued and its assembly started.
QUEUE_AND_START_LINE:	mov	bx, LINE_BUFFER	;@0761E
	call	far ptr QUEUE_TEXT_LINE	;@07621
	call	far ptr START_QUEUED_TEXT	;@07626
	ret	;@0762B

; PROLOG_BY_TYPE: the entry code by the procedure's prolog type ([PROC_LANGUAGE_FLAGS]: NORMAL, WINDOWS,
; ODDNEAR, ODDFAR; the table at PROLOG_HANDLERS).
PROLOG_BY_TYPE:	mov	al, byte ptr ds:[PROC_LANGUAGE_FLAGS]	;@0762C
	and	ax, 7	;@0762F
	shl	ax, 1	;@07632
	mov	bx, ax	;@07634
	jmp	word ptr [bx+PROLOG_HANDLERS]	;@07636

; PROLOG_WINDOWS: see the comment at PROLOG_NORMAL, below.
PROLOG_WINDOWS:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@0763A
	je	PROLOG_NORMAL	;@0763F
	mov	bx, PROLOG_WINDOWS_LINES	;@07641
	call	QUEUE_TEXT_LINES	;@07644
	jmp	short PROLOG_LOCALS	;@07647

; PROLOG_ODDNEAR: see the comment at PROLOG_NORMAL, below.
PROLOG_ODDNEAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@07649
	jne	PROLOG_FRAME	;@0764E
	jmp	short PROLOG_INC_BP	;@07650

; PROLOG_ODDFAR: see the comment at PROLOG_NORMAL, below.
PROLOG_ODDFAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@07652
	je	PROLOG_FRAME	;@07657
; PROLOG_INC_BP: the odd frame's entry: INC BP / PUSH BP / MOV BP,SP queued, then PROLOG_LOCALS.
PROLOG_INC_BP:	mov	bx, PROLOG_INC_BP_LINES	;@07659
	call	QUEUE_TEXT_LINES	;@0765C
	jmp	short PROLOG_LOCALS	;@0765F

; PROLOG_NORMAL, PROLOG_WINDOWS, PROLOG_ODDNEAR, PROLOG_ODDFAR: a procedure's entry code, as
; source lines queued for assembly: NORMAL PUSH BP / MOV BP,SP (ENTERW n,0 for 186 or later code,
; which also makes the locals' space) when it has arguments or locals; WINDOWS for a far procedure
; PUSH DS / POP AX / XCHG AX,AX / INC BP / PUSH BP / MOV BP,SP / PUSH DS / MOV DS,AX (a near one
; as NORMAL); ODDNEAR and ODDFAR INC BP before the frame for a near or far procedure (the plain
; frame for the other distance); then the locals' space and the USES registers.
PROLOG_NORMAL:	mov	ax, word ptr ds:[PROC_ARG_SIZE]	;@07661
	or	ax, word ptr ds:[PROC_ARG_SIZE+2]	;@07664
	or	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@07668
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]	;@0766C
	je	PROLOG_USES	;@07670
; PROLOG_FRAME: the plain frame's entry: PUSH BP / MOV BP,SP queued (ENTERW when [MODE_FLAGS]
; bit 1).
PROLOG_FRAME:	test	word ptr ds:[MODE_FLAGS], 2	;@07672
	jne	PROLOG_ENTERW	;@07678
	mov	bx, PROLOG_FRAME_LINES	;@0767A
	call	QUEUE_TEXT_LINES	;@0767D

; PROLOG_LOCALS, PROLOG_ENTERW, PROLOG_USES: SUB SP for the locals (or ENTERW), then a PUSH for
; each USES register.
PROLOG_LOCALS:	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@07680
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]	;@07683
	je	PROLOG_USES	;@07687
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@07689
	push	ss	;@0768C
	pop	es	;@0768D
	mov	di, PROLOG_SUB_SP_VALUE	;@0768E
	call	PUT_HEX_WORD	;@07691
	mov	bx, TXT_SUB_SP	;@07694
	call	far ptr QUEUE_TEXT_LINE	;@07697
	jmp	short PROLOG_USES	;@0769C
PROLOG_ENTERW:	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@0769E
	push	ss	;@076A1
	pop	es	;@076A2
	mov	di, PROLOG_ENTERW_VALUE	;@076A3
	call	PUT_HEX_WORD	;@076A6
	mov	bx, TXT_ENTERW	;@076A9
	call	far ptr QUEUE_TEXT_LINE	;@076AC
PROLOG_USES:	mov	bx, USES_REGISTERS	;@076B1
	mov	cl, byte ptr ds:[USES_COUNT]	;@076B4
	xor	ch, ch	;@076B8
	jcxz	@@2	;@076BA
@@1:	push	cx	;@076BC
	push	ss	;@076BD
	pop	es	;@076BE
	mov	di, PASS_EXPECTED_LOCATION+04h	;@076BF
	mov	si, TXT_PUSH	;@076C2
	call	COPY_STRING_2	;@076C5
	mov	ax, word ptr [bx]	;@076C8
	push	bx	;@076CA
	call	COPY_SYMBOL_NAME	;@076CB
	mov	al, 0Dh	;@076CE
	stosb	;@076D0
	mov	bx, PASS_EXPECTED_LOCATION+04h	;@076D1
	call	far ptr QUEUE_TEXT_LINE	;@076D4
	pop	bx	;@076D9
	pop	cx	;@076DA
	inc	bx	;@076DB
	inc	bx	;@076DC
	loop	@@1	;@076DD
@@2:	jmp	QUEUE_AND_START_LINE	;@076DF

; EMIT_EPILOG: a RET without an operand in a procedure with a language replaced by its exit code,
; queued as source lines read from "PROCEND": the USES registers popped in reverse order, the
; frame removed by the prolog type (the table at EPILOG_HANDLERS), then RET n (EPILOG_RET: n the
; arguments' size when the procedure pops them, [PROC_LANGUAGE_FLAGS] bit 5, else 0) and the
; queued text started.
EMIT_EPILOG:	test	byte ptr ds:[PASS_FLAGS], 1	;@076E2
	je	@@1	;@076E7
	test	word ptr ds:[LISTING_FLAGS], 8	;@076E9
	je	@@1	;@076EF
	call	far ptr UNLIST_LINE_ALWAYS	;@076F1
@@1:	push	ss	;@076F6
	pop	es	;@076F7
	mov	di, PROCEND_NAME	;@076F8
	mov	cx, 7	;@076FB
	call	far ptr PUSH_SOURCE	;@076FE
	mov	bx, USES_REGISTERS	;@07703
	mov	cl, byte ptr ds:[USES_COUNT]	;@07706
	xor	ch, ch	;@0770A
	jcxz	@@3	;@0770C
	add	bx, cx	;@0770E
	add	bx, cx	;@07710
@@2:	dec	bx	;@07712
	dec	bx	;@07713
	push	cx	;@07714
	push	ss	;@07715
	pop	es	;@07716
	mov	di, PASS_EXPECTED_LOCATION+04h	;@07717
	mov	si, TXT_POP	;@0771A
	call	COPY_STRING_2	;@0771D
	mov	ax, word ptr [bx]	;@07720
	push	bx	;@07722
	call	COPY_SYMBOL_NAME	;@07723
	mov	al, 0Dh	;@07726
	stosb	;@07728
	mov	bx, PASS_EXPECTED_LOCATION+04h	;@07729
	call	far ptr QUEUE_TEXT_LINE	;@0772C
	pop	bx	;@07731
	pop	cx	;@07732
	loop	@@2	;@07733
@@3:	mov	al, byte ptr ds:[PROC_LANGUAGE_FLAGS]	;@07735
	and	ax, 7	;@07738
	shl	ax, 1	;@0773B
	mov	bx, ax	;@0773D
	jmp	word ptr [bx+EPILOG_HANDLERS]	;@0773F

; EPILOG_WINDOWS: the exit code of a WINDOWS procedure.
EPILOG_WINDOWS:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@07743
	je	EPILOG_NORMAL	;@07748
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@0774A
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]	;@0774D
	je	@@4	;@07751
	mov	bx, EPILOG_LOCALS_LINES	;@07753
	call	QUEUE_TEXT_LINES	;@07756
@@4:	mov	bx, EPILOG_WINDOWS_LINES	;@07759
	call	QUEUE_TEXT_LINES	;@0775C
	jmp	short EPILOG_RET	;@0775F

; EPILOG_ODDNEAR: see the comment at EPILOG_NORMAL, below.
EPILOG_ODDNEAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@07761
	jne	EPILOG_FRAME	;@07766
	jmp	short EPILOG_ODD	;@07768

; EPILOG_ODDFAR: see the comment at EPILOG_NORMAL, below.
EPILOG_ODDFAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@0776A
	je	EPILOG_FRAME	;@0776F
; EPILOG_ODD: the odd frame's exit: MOV SP,BP when there are locals, then POP BP / DEC BP;
; then EPILOG_RET.
EPILOG_ODD:	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@07771
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]	;@07774
	je	@@1	;@07778
	mov	bx, TXT_MOV_SP_BP	;@0777A
	call	far ptr QUEUE_TEXT_LINE	;@0777D
@@1:	mov	bx, LINES_ODD_EPILOG	;@07782
	call	QUEUE_TEXT_LINES	;@07785
	jmp	short EPILOG_RET	;@07788

; EPILOG_NORMAL, EPILOG_ODDNEAR, EPILOG_ODDFAR: the exit code for each prolog type (POP BP,
; DEC BP for an odd frame), then EPILOG_RET.
EPILOG_NORMAL:	mov	ax, word ptr ds:[PROC_ARG_SIZE]	;@0778A
	or	ax, word ptr ds:[PROC_ARG_SIZE+2]	;@0778D
	or	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@07791
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]	;@07795
	je	EPILOG_RET	;@07799
; EPILOG_FRAME: the plain frame's exit: MOV SP,BP when there are locals, then POP BP (or LEAVEW
; when [MODE_FLAGS] bit 1); then EPILOG_RET.
EPILOG_FRAME:	test	byte ptr ds:[MODE_FLAGS], 2	;@0779B
	jne	@@2	;@077A0
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@077A2
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]	;@077A5
	je	@@1	;@077A9
	mov	bx, TXT_MOV_SP_BP	;@077AB
	call	far ptr QUEUE_TEXT_LINE	;@077AE
@@1:	mov	bx, TXT_POP_BP	;@077B3
	call	far ptr QUEUE_TEXT_LINE	;@077B6
	jmp	short EPILOG_RET	;@077BB
@@2:	mov	bx, TXT_LEAVEW	;@077BD
	call	far ptr QUEUE_TEXT_LINE	;@077C0
EPILOG_RET:	xor	ax, ax	;@077C5
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 20h	;@077C7
	je	@@1	;@077CC
	mov	ax, word ptr ds:[PROC_ARG_SIZE]	;@077CE
@@1:	push	ss	;@077D1
	pop	es	;@077D2
	mov	di, EPILOG_RET_VALUE	;@077D3
	call	PUT_HEX_WORD	;@077D6
	mov	bx, TXT_RET	;@077D9
	call	far ptr QUEUE_TEXT_LINE	;@077DC
	call	far ptr START_QUEUED_TEXT	;@077E1
	ret	;@077E6

; EMIT_STARTUP, EMIT_STARTUP_END: STARTUPCODE's lines, queued from the source "STARTUP" and
; started: in the tiny model ORG 100h and the label @Startup; with MODEL_AND_LANGUAGE bit 7 only
; the label; otherwise the label, DS loaded with @data and, unless the stack is FARSTACK
; (RADIX_AND_STACK_FLAGS 40h), SS made DGROUP with SP adjusted (SHL BX,4 for 186 or later code;
; else four SHL BX,1, then MOV SS,DX / ADD SP,BX between CLI and STI); EMIT_STARTUP_END queues END
; @Startup at the end of the source.
EMIT_STARTUP:	push	ss	;@077E7
	pop	es	;@077E8
	mov	di, STARTUP_NAME	;@077E9
	mov	cx, 7	;@077EC
	call	far ptr PUSH_SOURCE	;@077EF
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 4	;@077F4
	mov	bx, STARTUP_TINY_LINES	;@077F9
	jne	@@1	;@077FC
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 80h	;@077FE
	mov	bx, STARTUP_LABEL_LINES	;@07803
	jne	@@1	;@07806
	mov	bx, STARTUP_DS_LINES	;@07808
	call	QUEUE_TEXT_LINES	;@0780B
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 40h	;@0780E
	jne	@@2	;@07813
	mov	bx, STARTUP_SS_LINES	;@07815
	test	word ptr ds:[MODE_FLAGS], 2	;@07818
	je	@@1	;@0781E
	mov	bx, STARTUP_SS_286_LINES	;@07820
@@1:	call	QUEUE_TEXT_LINES	;@07823
@@2:	call	far ptr START_QUEUED_TEXT	;@07826
	ret	;@0782B
EMIT_STARTUP_END:	push	ss	;@0782C
	pop	es	;@0782D
	mov	di, END_NAME	;@0782E
	mov	cx, 3	;@07831
	call	far ptr PUSH_SOURCE	;@07834
	mov	bx, TXT_END_STARTUP	;@07839
	call	far ptr QUEUE_TEXT_LINE	;@0783C
	call	far ptr START_QUEUED_TEXT	;@07841
	ret	;@07846

; QUEUE_TEXT_LINES: QUEUE_TEXT_LINE for each line of the zero-ended list of strings at BX.
QUEUE_TEXT_LINES:	mov	cx, word ptr [bx]	;@07847
	jcxz	@@1	;@07849
	add	bx, 2	;@0784B
	push	bx	;@0784E
	mov	bx, cx	;@0784F
	call	far ptr QUEUE_TEXT_LINE	;@07851
	pop	bx	;@07856
	jmp	QUEUE_TEXT_LINES	;@07857
@@1:	ret	;@07859

; PUBLIC_ITEM, PUBLICDLL_ITEM, MAKE_PUBLIC, MAKE_PUBLICDLL: one name of a PUBLIC or PUBLICDLL list
; (its language first), made public.
MAKE_PUBLICDLL:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0785A
	je	@@1	;@07860
	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@07862
	je	@@2	;@07867
@@1:	mov	bx, dx	;@07869
	mov	dx, ax	;@0786B
	call	XREF_NOTE_USE	;@0786D
	mov	ax, bx	;@07870
	call	SYMBOL_KIND	;@07872
	and	al, 3Fh	;@07875
	cmp	al, 0	;@07877
	jne	@@3	;@07879
	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@0787B
	jne	ERROR_PUBLIC_UNDEFINED	;@07880
@@2:	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@07882
	ret	;@07887
@@3:	test	al, 20h	;@07888
	je	ERROR_CANT_PUBLIC	;@0788A
	test	al, 10h	;@0788C
	jne	ERROR_CANT_PUBLIC	;@0788E
	test	word ptr ds:[MODE_FLAGS], 1000h	;@07890
	je	@@4	;@07896
	test	byte ptr ds:[PASS_FLAGS], 1	;@07898
	jne	@@5	;@0789D
	mov	ax, dx	;@0789F
	mov	dx, bx	;@078A1
	jmp	PUBLICDLL_SYMBOL_ITEM	;@078A3
@@4:	mov	ax, bx	;@078A6
	call	far ptr HANDLE_ADDRESS	;@078A8
	call	MARK_PUBLICDLL	;@078AD
	xor	al, al	;@078B0
@@5:	ret	;@078B2
MAKE_PUBLIC:	test	word ptr ds:[MODE_FLAGS], 1000h	;@078B3
	je	@@1	;@078B9
	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@078BB
	je	@@2	;@078C0
@@1:	mov	bx, dx	;@078C2
	mov	dx, ax	;@078C4
	call	XREF_NOTE_USE	;@078C6
	mov	ax, bx	;@078C9
	call	SYMBOL_KIND	;@078CB
	and	al, 3Fh	;@078CE
	cmp	al, 0	;@078D0
	jne	MAKE_PUBLIC_BODY	;@078D2
	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@078D4
	jne	ERROR_PUBLIC_UNDEFINED	;@078D9
@@2:	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@078DB
	ret	;@078E0

; ERROR_PUBLIC_UNDEFINED, MAKE_PUBLIC_BODY: ERROR_PUBLIC_UNDEFINED: "Undefined symbol" (the symbol
; BX) for PUBLIC or PUBLICDLL of a name still undefined in a later pass. MAKE_PUBLIC_BODY:
; MAKE_PUBLIC for a defined symbol: a label kind with bit 10h, a text macro or an external is
; "Can't make variable public"; else in Ideal mode its object item is added (PUBLIC_SYMBOL_ITEM)
; except in the listing pass (PASS_FLAGS bit 0), in MASM mode the symbol is marked public
; (MARK_PUBLIC). (formerly ERROR_PUBLIC_MODE).
ERROR_PUBLIC_UNDEFINED:	mov	cx, 102Bh	;@078E1
	mov	di, bx	;@078E4
	jmp	ERROR_REPORT	;@078E6

; ERROR_CANT_PUBLIC: "Can't make variable public" (the symbol BX).
ERROR_CANT_PUBLIC:	mov	di, bx	;@078E9
	mov	cx, 1013h	;@078EB
	jmp	ERROR_REPORT	;@078EE
MAKE_PUBLIC_BODY:	test	al, 20h	;@078F1
	je	@@1	;@078F3
	test	al, 10h	;@078F5
	jne	ERROR_CANT_PUBLIC	;@078F7
	jmp	short @@2	;@078F9
@@1:	and	al, 1Fh	;@078FB
	cmp	al, 1	;@078FD
	je	ERROR_CANT_PUBLIC	;@078FF
	cmp	al, 9	;@07901
	je	ERROR_CANT_PUBLIC	;@07903
@@2:	test	word ptr ds:[MODE_FLAGS], 1000h	;@07905
	je	@@3	;@0790B
	test	byte ptr ds:[PASS_FLAGS], 1	;@0790D
	jne	@@4	;@07912
	mov	ax, dx	;@07914
	mov	dx, bx	;@07916
	jmp	short PUBLIC_SYMBOL_ITEM	;@07918
@@3:	mov	ax, bx	;@0791A
	call	far ptr HANDLE_ADDRESS	;@0791C
	call	MARK_PUBLIC	;@07921
	xor	al, al	;@07924
@@4:	ret	;@07926

; PUBLIC_SYMBOL_ITEM, PUBLICDLL_SYMBOL_ITEM, REFERENCED_SYMBOL_ITEM: the symbol DX's address
; evaluated (SYMBOL_ADDRESS), then its object item added.
PUBLIC_SYMBOL_ITEM:	call	SYMBOL_ADDRESS	;@07927
	call	ADD_OBJ_PUBLIC	;@0792A
	xor	al, al	;@0792D
	ret	;@0792F
PUBLICDLL_SYMBOL_ITEM:	call	SYMBOL_ADDRESS	;@07930
	call	ADD_OBJ_PUBLICDLL	;@07933
	xor	al, al	;@07936
	ret	;@07938
; REFERENCED_SYMBOL_ITEM: the symbol DX's address (SYMBOL_ADDRESS), then its referenced-name
; item (ADD_OBJ_PUBLIC_REF).
REFERENCED_SYMBOL_ITEM:	call	SYMBOL_ADDRESS	;@07939
	call	ADD_OBJ_PUBLIC_REF	;@0793C
	xor	al, al	;@0793F
	ret	;@07941

; SYMBOL_ADDRESS: the symbol DX evaluated as an operand: DX:AX its offset, CX the object item of
; its segment and BX that of its group (the segment's when it has none), both 0 for an absolute
; value (which must be a plain number); ES:BP = the symbol on return (HANDLE_ADDRESS).
SYMBOL_ADDRESS:	push	dx	;@07942
	call	TERM_SYMBOL	;@07943
	pop	cx	;@07946
	call	EVAL_OPERAND	;@07947
	test	byte ptr es:[bp+OPND_SIZE], 80h	;@0794A
	je	@@2	;@0794F
	call	CHECK_NO_REGISTERS	;@07951
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@07954
	je	@@3	;@07959
	mov	ax, word ptr es:[bp+OPND_SEGMENT]	;@0795B
	push	cx	;@0795F
	and	ax, ax	;@07960
	je	@@1	;@07962
	call	far ptr HANDLE_ADDRESS	;@07964
	call	SEGMENT_AND_GROUP	;@07969
@@1:	mov	bx, cx	;@0796C
	mov	cx, ax	;@0796E
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@07970
	jmp	short @@4	;@07974
@@2:	call	NEED_SCALAR	;@07976
	call	NEED_ABSOLUTE	;@07979
@@3:	push	cx	;@0797C
	xor	cx, cx	;@0797D
	xor	bx, bx	;@0797F
@@4:	mov	ax, word ptr es:[bp+OPND_VALUE]	;@07981
	mov	dx, word ptr es:[bp+OPND_VALUE_HIGH]	;@07985
	pop	di	;@07989
	push	ax	;@0798A
	mov	ax, di	;@0798B
	call	far ptr HANDLE_ADDRESS	;@0798D
	pop	ax	;@07992
	ret	;@07993
; FRAME_ITEM_OPERAND: a frame item (LOCAL, ARG) at offset DX:AX, type BL/DI, made a BP-relative
; operand and the name CX defined as an = equate of it.
FRAME_ITEM_OPERAND:	push	ax	;@07994
	push	dx	;@07995
	push	cx	;@07996
	push	di	;@07997
	call	NEW_OPERAND	;@07998
	pop	di	;@0799B
	pop	cx	;@0799C
	pop	dx	;@0799D
	pop	ax	;@0799E
	mov	word ptr es:[bp+OPND_VALUE], ax	;@0799F
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@079A3
	mov	al, dh	;@079A7
	cbw	;@079A9
	mov	byte ptr es:[bp+OPND_VALUE_TOP], ah	;@079AA
	mov	ax, 46h	;@079AE
	add	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@079B1
	mov	word ptr es:[bp+OPND_BASE], ax	;@079B5
	mov	word ptr es:[bp+OPND_FLAGS], 8040h	;@079B9
	push	bx	;@079BF
	push	di	;@079C0
	push	cx	;@079C1
	call	OPERAND_AS_POINTER	;@079C2
	pop	cx	;@079C5
	pop	di	;@079C6
	pop	bx	;@079C7
	mov	dl, bl	;@079C8
	test	bl, 20h	;@079CA
	je	@@1	;@079CD
	sub	bl, 0A0h	;@079CF
	mov	byte ptr es:[bp+OPND_SIZE], bl	;@079D2
	mov	word ptr es:[bp+OPND_TYPE], di	;@079D6
@@1:	call	far ptr ADDRESS_HANDLE	;@079DA
	push	ax	;@079DF
	mov	ax, cx	;@079E0
	call	far ptr HANDLE_ADDRESS	;@079E2
	call	CHECK_EQUATE_NAME_2	;@079E7
	pop	ax	;@079EA
	jne	@@2	;@079EB
	call	DEFINE_EQUALS_VALUE	;@079ED
@@2:	xor	al, al	;@079F0
	ret	;@079F2

; NUMBER_EQUALS_VALUE: a new operand holding the number DX:AX, then EQUALS_VALUE: the name CX made
; an "=" equate of it and listed. (formerly NEW_NUMBER_OPERAND).
NUMBER_EQUALS_VALUE:	push	ax	;@079F3
	push	dx	;@079F4
	push	cx	;@079F5
	call	NEW_OPERAND	;@079F6
	pop	cx	;@079F9
	pop	dx	;@079FA
	pop	ax	;@079FB
	mov	word ptr es:[bp+OPND_VALUE], ax	;@079FC
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@07A00

; EQUALS_VALUE: "=": the expression evaluated and the name made a numeric equate of it.
EQUALS_VALUE:	call	EVAL_OPERAND	;@07A04
	call	far ptr ADDRESS_HANDLE	;@07A07
	push	ax	;@07A0C
	call	CLEAR_OPERAND_OVERRIDE	;@07A0D
	mov	ax, cx	;@07A10
	call	far ptr HANDLE_ADDRESS	;@07A12
	call	CHECK_EQUATE_NAME_2	;@07A17
	pop	ax	;@07A1A
	jne	@@1	;@07A1B
	call	XREF_DEF_IF_LISTING	;@07A1D
	call	DEFINE_EQUALS_VALUE	;@07A20
@@1:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@07A23
	call	LIST_EQUATE_IF	;@07A27
	xor	al, al	;@07A2A
	ret	;@07A2C
; NUMERIC_EQU_VALUE: "name EQU expression" once the expression has been evaluated (TRY_EXPRESSION in
; NAMED_EQU; the operand in ES:BP, the name CX): the name made a numeric EQU equate
; (CHECK_EQUATE_NAME, DEFINE_NUMERIC_EQUATE; "=" uses CHECK_EQUATE_NAME_2 and DEFINE_EQUALS_VALUE),
; then listed.
NUMERIC_EQU_VALUE:	mov	word ptr ds:[LEFT_OPERAND], bp	;@07A2D
	mov	word ptr ds:[LEFT_OPERAND+2], es	;@07A31
	call	far ptr ADDRESS_HANDLE	;@07A35
	push	ax	;@07A3A
	call	CLEAR_OPERAND_OVERRIDE	;@07A3B
	mov	ax, cx	;@07A3E
	call	far ptr HANDLE_ADDRESS	;@07A40
	call	CHECK_EQUATE_NAME	;@07A45
	pop	ax	;@07A48
	jne	@@1	;@07A49
	call	XREF_DEF_IF_LISTING	;@07A4B
	call	DEFINE_NUMERIC_EQUATE	;@07A4E
@@1:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@07A51
	call	LIST_EQUATE_IF	;@07A55
	xor	al, al	;@07A58
	ret	;@07A5A
; CLEAR_OPERAND_OVERRIDE: before an equate is made of the operand ES:BP, its overrides cleared: the
; segment override (OPND_ASSUME_*, OPND_STATE bits 4-6) and the PTR size and type; not with
; [MODE_FLAGS] bit 13 (2000h).
CLEAR_OPERAND_OVERRIDE:	test	word ptr ds:[MODE_FLAGS], 2000h	;@07A5B
	je	@@1	;@07A61
	ret	;@07A63
@@1:	xor	ax, ax	;@07A64
	and	byte ptr es:[bp+OPND_STATE], 8Fh	;@07A66
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], ax	;@07A6B
	mov	word ptr es:[bp+OPND_ASSUME_REG], ax	;@07A6F
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], ax	;@07A73
	mov	byte ptr es:[bp+OPND_PTR_SIZE], al	;@07A77
	mov	word ptr es:[bp+OPND_PTR_TYPE], ax	;@07A7B
	ret	;@07A7F

; ASSUME_ITEM_VALUE: the segment or group a register is assumed to ("Expecting segment or group
; quantity").
ASSUME_ITEM_VALUE:	call	EVAL_OPERAND	;@07A80
	mov	ax, cx	;@07A83
	call	far ptr HANDLE_ADDRESS	;@07A85
	call	CHECK_REGISTER_NAME	;@07A8A
	jne	@@1	;@07A8D
	push	es	;@07A8F
	push	bp	;@07A90
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@07A91
	call	CHECK_SEGMENT_QUANTITY	;@07A95
	call	far ptr ADDRESS_HANDLE	;@07A98
	pop	bp	;@07A9D
	pop	es	;@07A9E
	call	DEFINE_SEGREG_ASSUME	;@07A9F
@@1:	xor	al, al	;@07AA2
	ret	;@07AA4

; END_START_ADDRESS: END's operand, the program's start address.
END_START_ADDRESS:	call	EVAL_OPERAND	;@07AA5
	call	NEED_POINTER	;@07AA8
	call	CHECK_NO_REGISTERS	;@07AAB
	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@07AAE
	jne	NO_START_ADDRESS	;@07AB3
	mov	bx, word ptr es:[bp+OPND_FRAME]	;@07AB5
	mov	di, word ptr es:[bp+OPND_SEGMENT]	;@07AB9
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@07ABD
	mov	dx, word ptr es:[bp+OPND_VALUE_HIGH]	;@07AC1
	mov	cl, 0FFh	;@07AC5
	jmp	NOTE_START_ADDRESS	;@07AC7

; NO_START_ADDRESS: END without a start address.
NO_START_ADDRESS:	xor	cl, cl	;@07ACA
	jmp	NOTE_START_ADDRESS	;@07ACC

; ORG_ADDRESS: ORG's operand: the new location ("Illegal origin address").
ORG_ADDRESS:	call	OPERAND_VALUE_FORM	;@07ACF
	call	EVAL_OPERAND	;@07AD2
	call	WARN_NEEDS_BRACKETS	;@07AD5
	call	CHECK_NO_REGISTERS_2	;@07AD8
	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@07ADB
	jne	ERROR_FORWARD_REF	;@07AE0
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@07AE2
	je	CHECK_TRUNCATION	;@07AE7
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@07AE9
	cmp	word ptr es:[bp+OPND_SEGMENT], ax	;@07AEC
	je	CHECK_TRUNCATION	;@07AF0
	mov	cx, 53h	;@07AF2
	call	ERROR_REPORT	;@07AF5
	jmp	short CHECK_TRUNCATION	;@07AF8

; OPERAND_VALUE: the operand ES:BP made final, which must be an absolute plain number: AX its low
; word, CX its high word under Ideal or .386 (MODE_FLAGS 1008h), else 0 after the truncation check
; (CHECK_TRUNCATION); a forward reference is "Illegal forward reference".
OPERAND_VALUE:	call	EVAL_OPERAND	;@07AFA
	call	NEED_SCALAR	;@07AFD
	call	NEED_ABSOLUTE	;@07B00
	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@07B03
	je	CHECK_TRUNCATION	;@07B08
; ERROR_FORWARD_REF: "Illegal forward reference", then on to CHECK_TRUNCATION.
ERROR_FORWARD_REF:	and	byte ptr ds:[LINE_STATUS_FLAGS], 0FEh	;@07B0A
	mov	di, word ptr es:[bp+OPND_SYMBOL]	;@07B0F
	mov	cx, 102Dh	;@07B13
	call	ERROR_REPORT	;@07B16
; CHECK_TRUNCATION: the operand ES:BP's value in AX (low word) and CX: under Ideal or .386
; (MODE_FLAGS 1008h) CX is the high word, unchecked; otherwise CX = 0 and the warning "32-bit
; value truncated to 16 bits" when the high word is not the sign of the byte above it
; (OPND_VALUE_TOP).
CHECK_TRUNCATION:	mov	ax, word ptr es:[bp+OPND_VALUE]	;@07B19
	mov	cx, word ptr es:[bp+OPND_VALUE_HIGH]	;@07B1D
	test	word ptr ds:[MODE_FLAGS], 1008h	;@07B21
	jne	@@2	;@07B27
	push	ax	;@07B29
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]	;@07B2A
	cbw	;@07B2E
	cmp	ax, cx	;@07B2F
	je	@@1	;@07B31
	mov	cx, 808Fh	;@07B33
	call	ERROR_REPORT	;@07B36
@@1:	xor	cx, cx	;@07B39
	pop	ax	;@07B3B
	ret	;@07B3C
@@2:	xor	bl, bl	;@07B3D
	ret	;@07B3F

; OPERAND_COUNT: OPERAND_VALUE, which must be a positive count (1 for anything else).
OPERAND_COUNT:	call	OPERAND_VALUE	;@07B40
	cmp	byte ptr es:[bp+OPND_VALUE_TOP], 0	;@07B43
	jne	@@1	;@07B48
	mov	bx, ax	;@07B4A
	or	bx, cx	;@07B4C
	je	@@1	;@07B4E
	ret	;@07B50
@@1:	mov	cx, 0Fh	;@07B51
	call	ERROR_REPORT	;@07B54
	mov	ax, 1	;@07B57
	xor	cx, cx	;@07B5A
	ret	;@07B5C

; TYPE_OPERAND: a type operand (LABEL, PROC): BL its kind, DI the type.
TYPE_OPERAND:	call	EVAL_OPERAND	;@07B5D
	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@07B60
	jne	ERROR_TYPE_SPECIFIER	;@07B65
	mov	di, word ptr es:[bp+OPND_TYPE]	;@07B67
	mov	bl, byte ptr es:[bp+OPND_SIZE]	;@07B6B
	test	bl, 80h	;@07B6F
	je	@@1	;@07B72
	sub	bl, 60h	;@07B74
@@1:	xor	ax, ax	;@07B77
	ret	;@07B79
; ERROR_TYPE_SPECIFIER: "Missing or illegal type specifier" (forward reference).
ERROR_TYPE_SPECIFIER	label	near
@@2:	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@07B7A
	mov	ax, word ptr es:[bp+OPND_SYMBOL]	;@07B7F
	je	@@3	;@07B83
	mov	di, ax	;@07B85
	mov	cx, 1007h	;@07B87
	call	ERROR_REPORT	;@07B8A
@@3:	xor	bl, bl	;@07B8D
	xor	di, di	;@07B8F
	ret	;@07B91

; EVAL_OPERAND: the operand ES:BP, kept at [LEFT_OPERAND], made final (its value and kind).
EVAL_OPERAND:	mov	word ptr ds:[LEFT_OPERAND], bp	;@07B92
	mov	word ptr ds:[LEFT_OPERAND+2], es	;@07B96
	push	cx	;@07B9A
	call	RESOLVE_OPERAND	;@07B9B
	pop	cx	;@07B9E
	ret	;@07B9F

; CHECK_SEGMENT_QUANTITY: ASSUME's value checked: a register is "Illegal use of register", a
; defined relocatable value that is no segment or group (OPND_RELOC kind 4) is "Expecting segment
; or group quantity", each with its part dropped; a plain number or an undefined symbol passes.
CHECK_SEGMENT_QUANTITY:	test	byte ptr es:[bp+OPND_FLAGS], 44h	;@07BA0
	jne	@@1	;@07BA5
	ret	;@07BA7
@@1:	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@07BA8
	je	@@2	;@07BAD
	mov	cx, 19h	;@07BAF
	call	ERROR_CLEAR_REGISTERS	;@07BB2
@@2:	test	byte ptr es:[bp+OPND_FLAGS], 4	;@07BB5
	je	@@3	;@07BBA
	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@07BBC
	jne	@@3	;@07BC1
	mov	al, byte ptr es:[bp+OPND_RELOC]	;@07BC3
	and	al, 7	;@07BC7
	cmp	al, 4	;@07BC9
	je	@@3	;@07BCB
	mov	cx, 69h	;@07BCD
	jmp	ERROR_REPORT_CLEAR	;@07BD0
@@3:	ret	;@07BD3

; DATA_ITEM_DB, DATA_ITEM_DW, DATA_ITEM_DD, DATA_ITEM_DQ, DATA_ITEM_DF, DATA_ITEM_DT: one item of
; DB (a byte, or a string's bytes), DW, DD, DQ, DF or DT emitted: AX its size in bytes; for an
; address or a PTR-typed value BH its pointer kind (1 near, 2 far, 3 near 32-bit, 4 far 48-bit)
; with BL and DI the type it points to (ITEM_TYPE), kept by the caller in DATA_PTR_TARGET_CODE and
; DATA_PTR_TARGET for the debug pointer type; BH 0 for a plain value.
DATA_ITEM_DB:	call	START_OPERAND_ONLY	;@07BD4
	call	NEED_SCALAR	;@07BD7
	test	byte ptr es:[bp+OPND_FLAGS], 1	;@07BDA
	je	@@4	;@07BDF
	call	NEED_ABSOLUTE	;@07BE1
	mov	ah, byte ptr es:[bp+OPND_FLAGS]	;@07BE4
	and	ah, 2	;@07BE8
	push	ax	;@07BEB
	mov	ax, word ptr es:[bp+OPND_NUMBER_NAME]	;@07BEC
	call	far ptr HANDLE_ADDRESS	;@07BF0
	pop	ax	;@07BF5
	call	SYMBOL_NAME	;@07BF6
	call	NUMBER_VALUE	;@07BF9
	push	cx	;@07BFC
	jcxz	@@3	;@07BFD
	cld	;@07BFF
@@1:	mov	al, byte ptr [bx]	;@07C00
	inc	bx	;@07C02
	push	bx	;@07C03
	call	EMIT_BYTE	;@07C04
	pop	bx	;@07C07
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@07C08
	je	@@2	;@07C0D
	push	bx	;@07C0F
	push	cx	;@07C10
	call	FLUSH_EMITTED_ANY	;@07C11
	pop	cx	;@07C14
	pop	bx	;@07C15
	push	bx	;@07C16
	call	CLEAR_EMITTED	;@07C17
	pop	bx	;@07C1A
@@2:	loop	@@1	;@07C1B
@@3:	call	FLUSH_EMITTED_ANY	;@07C1D
	pop	ax	;@07C20
	xor	bh, bh	;@07C21
	ret	;@07C23
@@4:	call	BYTE_VALUE	;@07C24
	call	EMIT_IMM8	;@07C27
	call	FLUSH_EMITTED_ANY	;@07C2A
	mov	ax, 1	;@07C2D
	xor	bh, bh	;@07C30
	ret	;@07C32
DATA_ITEM_DW:	call	START_ONE_OPERAND	;@07C33
	test	byte ptr es:[bp+OPND_SIZE], 80h	;@07C36
	jne	@@6	;@07C3B
	call	NEED_SCALAR	;@07C3D
	call	WORD_VALUE	;@07C40
	call	EMIT_IMM16	;@07C43
	push	es	;@07C46
	push	bp	;@07C47
	call	FLUSH_EMITTED_ANY	;@07C48
	pop	bp	;@07C4B
	pop	es	;@07C4C
	mov	ax, 2	;@07C4D
	test	byte ptr es:[bp+OPND_STATE], 40h	;@07C50
	jne	@@5	;@07C55
	xor	bh, bh	;@07C57
	ret	;@07C59
@@5:	mov	bh, 1	;@07C5A
	jmp	ITEM_TYPE_OVERRIDE	;@07C5C
@@6:	call	WORD_ADDRESS_VALUE	;@07C5F
	call	EMIT_IMM16	;@07C62
	push	es	;@07C65
	push	bp	;@07C66
	call	FLUSH_EMITTED_ANY	;@07C67
	pop	bp	;@07C6A
	pop	es	;@07C6B
	mov	ax, 2	;@07C6C
	mov	bh, 1	;@07C6F
	jmp	ITEM_TYPE	;@07C71
; DATA_ITEM_DD: one DD item: a number (or real) as 4 bytes, a 32-bit immediate, or an address: a
; 32-bit offset under 32-bit addressing, else a 16-bit far address; AX = 4, BH the pointer kind
; for the debug type (2 far, 3 near 32-bit; also for a PTR-typed immediate), 0 for a plain value.
DATA_ITEM_DD	label	near
	call	START_OPERAND_ONLY	;@07C74
	test	byte ptr es:[bp+OPND_STATE], 10h	;@07C77
	jne	@@7	;@07C7C
	test	byte ptr es:[bp+OPND_SIZE], 80h	;@07C7E
	jne	@@11	;@07C83
@@7:	call	NEED_SCALAR	;@07C85
	test	byte ptr es:[bp+OPND_FLAGS], 1	;@07C88
	je	@@8	;@07C8D
	call	NEED_ABSOLUTE	;@07C8F
	mov	ah, byte ptr es:[bp+OPND_FLAGS]	;@07C92
	and	ah, 2	;@07C96
	push	ax	;@07C99
	mov	ax, word ptr es:[bp+OPND_NUMBER_NAME]	;@07C9A
	call	far ptr HANDLE_ADDRESS	;@07C9E
	pop	ax	;@07CA3
	call	SYMBOL_NAME	;@07CA4
	call	NUMBER_VALUE_DWORD	;@07CA7
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@07CAA
	call	EMIT_4_BYTES	;@07CAE
	call	FLUSH_EMITTED_ANY	;@07CB1
	mov	ax, 4	;@07CB4
	xor	bh, bh	;@07CB7
	ret	;@07CB9
@@8:	call	CHECK_NO_REGISTERS_2	;@07CBA
	call	EMIT_IMM32	;@07CBD
	push	es	;@07CC0
	push	bp	;@07CC1
	call	FLUSH_EMITTED_ANY	;@07CC2
	pop	bp	;@07CC5
	pop	es	;@07CC6
	test	byte ptr es:[bp+OPND_STATE], 40h	;@07CC7
	jne	@@9	;@07CCC
	mov	ax, 4	;@07CCE
	xor	bh, bh	;@07CD1
	ret	;@07CD3
@@9:	call	IS_32BIT_OPERAND	;@07CD4
	mov	bh, 2	;@07CD7
	jae	@@10	;@07CD9
	mov	bh, 3	;@07CDB
@@10:	mov	ax, 4	;@07CDD
	jmp	ITEM_TYPE_OVERRIDE	;@07CE0
@@11:	call	RESOLVE_OPERAND	;@07CE3
	call	IS_32BIT_ADDRESSING	;@07CE6
	jae	@@12	;@07CE9
	call	DWORD_ADDRESS_VALUE	;@07CEB
	call	EMIT_IMM32	;@07CEE
	push	es	;@07CF1
	push	bp	;@07CF2
	call	FLUSH_EMITTED_ANY	;@07CF3
	pop	bp	;@07CF6
	pop	es	;@07CF7
	mov	ax, 4	;@07CF8
	mov	bh, 3	;@07CFB
	jmp	ITEM_TYPE	;@07CFD
@@12:	call	FAR16_OFFSET_VALUE	;@07D00
	call	EMIT_FAR_16	;@07D03
	push	es	;@07D06
	push	bp	;@07D07
	call	FLUSH_EMITTED_ANY	;@07D08
	pop	bp	;@07D0B
	pop	es	;@07D0C
	mov	ax, 4	;@07D0D
	mov	bh, 2	;@07D10
	jmp	ITEM_TYPE	;@07D12
DATA_ITEM_DQ	label	near
	call	START_OPERAND_ONLY	;@07D15
	call	NEED_SCALAR	;@07D18
	test	byte ptr es:[bp+OPND_FLAGS], 1	;@07D1B
	je	@@13	;@07D20
	call	NEED_ABSOLUTE	;@07D22
	mov	ah, byte ptr es:[bp+OPND_FLAGS]	;@07D25
	and	ah, 2	;@07D29
	push	ax	;@07D2C
	mov	ax, word ptr es:[bp+OPND_NUMBER_NAME]	;@07D2D
	call	far ptr HANDLE_ADDRESS	;@07D31
	pop	ax	;@07D36
	call	SYMBOL_NAME	;@07D37
	call	NUMBER_VALUE_QWORD	;@07D3A
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@07D3D
	call	EMIT_8_BYTES	;@07D41
	call	FLUSH_EMITTED_ANY	;@07D44
	mov	ax, 8	;@07D47
	xor	bh, bh	;@07D4A
	ret	;@07D4C
@@13:	call	CHECK_NO_REGISTERS_2	;@07D4D
	call	EMIT_QWORD_ADDRESS	;@07D50
	call	FLUSH_EMITTED_ANY	;@07D53
	mov	ax, 8	;@07D56
	xor	bh, bh	;@07D59
	ret	;@07D5B
DATA_ITEM_DF	label	near
	call	START_OPERAND_ONLY	;@07D5C
	test	byte ptr es:[bp+OPND_STATE], 10h	;@07D5F
	jne	@@14	;@07D64
	test	byte ptr es:[bp+OPND_SIZE], 80h	;@07D66
	jne	@@17	;@07D6B
@@14:	call	NEED_SCALAR	;@07D6D
	test	byte ptr es:[bp+OPND_FLAGS], 1	;@07D70
	je	@@15	;@07D75
	call	NEED_ABSOLUTE	;@07D77
	mov	ah, byte ptr es:[bp+OPND_FLAGS]	;@07D7A
	and	ah, 2	;@07D7E
	push	ax	;@07D81
	mov	ax, word ptr es:[bp+OPND_NUMBER_NAME]	;@07D82
	call	far ptr HANDLE_ADDRESS	;@07D86
	pop	ax	;@07D8B
	call	SYMBOL_NAME	;@07D8C
	call	NUMBER_VALUE_PWORD	;@07D8F
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@07D92
	call	EMIT_6_BYTES	;@07D96
	call	FLUSH_EMITTED_ANY	;@07D99
	mov	ax, 6	;@07D9C
	xor	bh, bh	;@07D9F
	ret	;@07DA1
@@15:	call	CHECK_NO_REGISTERS_2	;@07DA2
	call	EMIT_PWORD_ADDRESS	;@07DA5
	push	es	;@07DA8
	push	bp	;@07DA9
	call	FLUSH_EMITTED_ANY	;@07DAA
	pop	bp	;@07DAD
	pop	es	;@07DAE
	mov	ax, 6	;@07DAF
	test	byte ptr es:[bp+OPND_STATE], 40h	;@07DB2
	jne	@@16	;@07DB7
	xor	bh, bh	;@07DB9
	ret	;@07DBB
@@16:	mov	bh, 4	;@07DBC
	jmp	short ITEM_TYPE_OVERRIDE	;@07DBE
@@17:	call	CHECK_NO_REGISTERS	;@07DC0
	call	EMIT_FAR_32	;@07DC3
	push	es	;@07DC6
	push	bp	;@07DC7
	call	FLUSH_EMITTED_ANY	;@07DC8
	pop	bp	;@07DCB
	pop	es	;@07DCC
	mov	ax, 6	;@07DCD
	mov	bh, 4	;@07DD0
	jmp	short ITEM_TYPE	;@07DD2
DATA_ITEM_DT	label	near
	call	START_OPERAND_ONLY	;@07DD4
	call	NEED_SCALAR	;@07DD7
	test	byte ptr es:[bp+OPND_FLAGS], 1	;@07DDA
	je	@@18	;@07DDF
	call	NEED_ABSOLUTE	;@07DE1
	mov	ah, byte ptr es:[bp+OPND_FLAGS]	;@07DE4
	and	ah, 2	;@07DE8
	push	ax	;@07DEB
	mov	ax, word ptr es:[bp+OPND_NUMBER_NAME]	;@07DEC
	call	far ptr HANDLE_ADDRESS	;@07DF0
	pop	ax	;@07DF5
	call	SYMBOL_NAME	;@07DF6
	call	NUMBER_VALUE_TBYTE	;@07DF9
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@07DFC
	call	EMIT_10_BYTES	;@07E00
	call	FLUSH_EMITTED_ANY	;@07E03
	mov	ax, 0Ah	;@07E06
	xor	bh, bh	;@07E09
	ret	;@07E0B
@@18:	call	CHECK_NO_REGISTERS_2	;@07E0C
	call	EMIT_TBYTE_ADDRESS	;@07E0F
	call	FLUSH_EMITTED_ANY	;@07E12
	mov	ax, 0Ah	;@07E15
	xor	bh, bh	;@07E18
	ret	;@07E1A
; ITEM_TYPE_OVERRIDE, ITEM_TYPE: a data item's target type for its debug pointer type: BL the type
; code (the size code less 60h) and DI the type, from its PTR type (OPND_PTR_SIZE, OPND_PTR_TYPE)
; or from its own (OPND_SIZE, OPND_TYPE).
ITEM_TYPE_OVERRIDE	label	near
@@19:	mov	bl, byte ptr es:[bp+OPND_PTR_SIZE]	;@07E1B
	sub	bl, 60h	;@07E1F
	mov	di, word ptr es:[bp+OPND_PTR_TYPE]	;@07E22
	ret	;@07E26
ITEM_TYPE	label	near
@@20:	mov	bl, byte ptr es:[bp+OPND_SIZE]	;@07E27
	sub	bl, 60h	;@07E2B
	mov	di, word ptr es:[bp+OPND_TYPE]	;@07E2E
	ret	;@07E32

; RESERVE_1, RESERVE_2, RESERVE_4, RESERVE_6, RESERVE_8, RESERVE_10: a "?" value of DB, DW, DD,
; DF/DP, DQ or DT.
RESERVE_1:	mov	ax, 1	;@07E33
	xor	cx, cx	;@07E36
	push	ax	;@07E38
	call	RESERVE_BYTES	;@07E39
	pop	ax	;@07E3C
	mov	cx, 0	;@07E3D
	ret	;@07E40
RESERVE_2:	mov	ax, 2	;@07E41
	xor	cx, cx	;@07E44
	push	ax	;@07E46
	call	RESERVE_BYTES	;@07E47
	pop	ax	;@07E4A
	mov	cx, 0	;@07E4B
	ret	;@07E4E
RESERVE_4:	mov	ax, 4	;@07E4F
	xor	cx, cx	;@07E52
	push	ax	;@07E54
	call	RESERVE_BYTES	;@07E55
	pop	ax	;@07E58
	mov	cx, 0	;@07E59
	ret	;@07E5C
RESERVE_6:	mov	ax, 6	;@07E5D
	xor	cx, cx	;@07E60
	push	ax	;@07E62
	call	RESERVE_BYTES	;@07E63
	pop	ax	;@07E66
	mov	cx, 0	;@07E67
	ret	;@07E6A
RESERVE_8:	mov	ax, 8	;@07E6B
	xor	cx, cx	;@07E6E
	push	ax	;@07E70
	call	RESERVE_BYTES	;@07E71
	pop	ax	;@07E74
	mov	cx, 0	;@07E75
	ret	;@07E78
RESERVE_10:	mov	ax, 0Ah	;@07E79
	xor	cx, cx	;@07E7C
	push	ax	;@07E7E
	call	RESERVE_BYTES	;@07E7F
	pop	ax	;@07E82
	mov	cx, 0	;@07E83
	ret	;@07E86

; EMIT_OPCODE: an instruction of one byte, CL: emitted on a line of its own.
EMIT_OPCODE:	call	CLEAR_EMITTED	;@07E87
	mov	al, cl	;@07E8A
	call	EMIT_BYTE	;@07E8C
	jmp	FLUSH_EMITTED_ANY	;@07E8F

; EMIT_FWAIT: FWAIT (9Bh); in emulation mode (MODE_FLAGS 40h, EMUL or /e) NOP and FWAIT (90h 9Bh)
; with the emulator's fixup (FIWRQQ).
EMIT_FWAIT:	call	CLEAR_EMITTED	;@07E92
	test	word ptr ds:[MODE_FLAGS], 40h	;@07E95
	jne	@@1	;@07E9B
	mov	al, 9Bh	;@07E9D
	call	EMIT_BYTE	;@07E9F
	jmp	FLUSH_EMITTED	;@07EA2
@@1:	mov	di, REGISTER_SYMBOLS+064h	;@07EA5
	call	EMULATOR_FIXUP	;@07EA8
	mov	al, 90h	;@07EAB
	call	EMIT_BYTE	;@07EAD
	mov	al, 9Bh	;@07EB0
	call	EMIT_BYTE	;@07EB2
	jmp	FLUSH_EMITTED	;@07EB5

; FPU_TBYTE_OPERAND: see the comment at FPU_REAL_OPERAND, below.
FPU_TBYTE_OPERAND:	call	START_ONE_OPERAND	;@07EB8
	call	WARN_NEEDS_BRACKETS	;@07EBB
	call	SIZE_TBYTE	;@07EBE
	call	ERROR_IMMEDIATE	;@07EC1
	call	EMIT_FPU_OPCODE	;@07EC4
	jmp	FLUSH_EMITTED	;@07EC7

; FPU_MEMORY_OPERAND: see the comment at FPU_REAL_OPERAND, below.
FPU_MEMORY_OPERAND:	call	START_ONE_OPERAND	;@07ECA
	call	WARN_NEEDS_BRACKETS	;@07ECD
	call	ERROR_IMMEDIATE	;@07ED0
	test	cl, 10h	;@07ED3
	je	@@1	;@07ED6
	call	EMIT_FWAIT_IF	;@07ED8
@@1:	call	EMIT_FPU_OPCODE	;@07EDB
	jmp	FLUSH_EMITTED	;@07EDE

; FPU_MEMORY_NOWAIT: see the comment at FPU_REAL_OPERAND, below.
FPU_MEMORY_NOWAIT:	call	START_ONE_OPERAND	;@07EE1
	call	WARN_NEEDS_BRACKETS	;@07EE4
	call	ERROR_IMMEDIATE	;@07EE7
	call	ERROR_CANT_EMULATE	;@07EEA
	call	EMIT_OPCODE_CH	;@07EED
	jmp	FLUSH_EMITTED	;@07EF0

; ENC_FNSTSW: the encoder of FNSTSW: a word operand ("Can't emulate" under emulation); FNSTSW AX
; as DF E0 when MODE_FLAGS 400h is set (287 or later, inferred); otherwise a memory word with the
; opcode CH and no FWAIT.
ENC_FNSTSW:	call	START_ONE_OPERAND	;@07EF3
	call	WARN_NEEDS_BRACKETS	;@07EF6
	call	SIZE_WORD	;@07EF9
	call	ERROR_CANT_EMULATE	;@07EFC
	test	word ptr ds:[MODE_FLAGS], 400h	;@07EFF
	je	@@1	;@07F05
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@07F07
	and	al, 0C0h	;@07F0B
	xor	al, 40h	;@07F0D
	jne	@@1	;@07F0F
	mov	ax, word ptr es:[bp+OPND_BASE]	;@07F11
	cmp	ax, word ptr ds:[REGISTER_SYMBOLS+60]	;@07F15
	jne	@@1	;@07F19
	call	NEED_REGISTER	;@07F1B
	mov	al, 0DFh	;@07F1E
	call	EMIT_BYTE	;@07F20
	mov	al, 0E0h	;@07F23
	call	EMIT_BYTE	;@07F25
	jmp	FLUSH_EMITTED	;@07F28
@@1:	call	ERROR_IMMEDIATE	;@07F2B
	call	EMIT_OPCODE_CH	;@07F2E
	jmp	FLUSH_EMITTED	;@07F31

; ENC_FSTSW: the encoder of FSTSW: a word operand; with MODE_FLAGS 400h (287 or later, inferred)
; FSTSW AX is 9B DF E0 (with the emulator's fixup under emulation) and a memory word gets an
; explicit FWAIT (none under emulation) before EMIT_FPU_OPCODE; without it only the memory form,
; EMIT_FPU_OPCODE supplying the FWAIT.
ENC_FSTSW:	call	START_ONE_OPERAND	;@07F34
	call	WARN_NEEDS_BRACKETS	;@07F37
	call	SIZE_WORD	;@07F3A
	test	word ptr ds:[MODE_FLAGS], 400h	;@07F3D
	je	@@4	;@07F43
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@07F45
	and	al, 0C0h	;@07F49
	xor	al, 40h	;@07F4B
	jne	@@2	;@07F4D
	mov	ax, word ptr es:[bp+OPND_BASE]	;@07F4F
	cmp	ax, word ptr ds:[REGISTER_SYMBOLS+60]	;@07F53
	jne	@@3	;@07F57
	call	NEED_REGISTER	;@07F59
	test	word ptr ds:[MODE_FLAGS], 40h	;@07F5C
	je	@@1	;@07F62
	mov	di, REGISTER_SYMBOLS+066h	;@07F64
	call	EMULATOR_FIXUP	;@07F67
@@1:	mov	al, 9Bh	;@07F6A
	call	EMIT_BYTE	;@07F6C
	mov	al, 0DFh	;@07F6F
	call	EMIT_BYTE	;@07F71
	mov	al, 0E0h	;@07F74
	call	EMIT_BYTE	;@07F76
	jmp	FLUSH_EMITTED	;@07F79
@@2:	test	word ptr ds:[MODE_FLAGS], 40h	;@07F7C
	jne	@@4	;@07F82
@@3:	mov	al, 9Bh	;@07F84
	call	EMIT_BYTE	;@07F86
@@4:	call	ERROR_IMMEDIATE	;@07F89
	call	EMIT_FPU_OPCODE	;@07F8C
	jmp	FLUSH_EMITTED	;@07F8F

; FPU_WORD_OPERAND: see the comment at FPU_REAL_OPERAND, below.
FPU_WORD_OPERAND:	call	START_ONE_OPERAND	;@07F92
	call	WARN_NEEDS_BRACKETS	;@07F95
	call	SIZE_WORD	;@07F98
	call	ERROR_IMMEDIATE	;@07F9B
	test	cl, 10h	;@07F9E
	je	@@1	;@07FA1
	call	EMIT_FWAIT_IF	;@07FA3
@@1:	call	EMIT_FPU_OPCODE	;@07FA6
	jmp	FLUSH_EMITTED	;@07FA9

; FPU_WORD_NOWAIT: see the comment at FPU_REAL_OPERAND, below.
FPU_WORD_NOWAIT:	call	START_ONE_OPERAND	;@07FAC
	call	WARN_NEEDS_BRACKETS	;@07FAF
	call	SIZE_WORD	;@07FB2
	call	ERROR_IMMEDIATE	;@07FB5
	call	ERROR_CANT_EMULATE	;@07FB8
	call	EMIT_OPCODE_CH	;@07FBB
	jmp	FLUSH_EMITTED	;@07FBE

; FPU_REAL_OPERAND, FPU_LOAD_STORE_REAL, FPU_INTEGER_LOAD_STORE, FPU_INTEGER_OPERAND,
; FPU_TBYTE_OPERAND, FPU_WORD_OPERAND, FPU_WORD_NOWAIT, FPU_MEMORY_OPERAND, FPU_MEMORY_NOWAIT: the
; coprocessor encoders' operand forms: a doubleword or quadword real; a real or ten bytes (FLD,
; FSTP; ten bytes use opcode DBh); an integer of a word to a quadword (FILD, FISTP); a word or
; doubleword integer; ten bytes (FBLD, FBSTP); a word (control/status word), with or without the
; wait; a memory block (environment, state), with or without the wait.
FPU_REAL_OPERAND:	call	START_ONE_OPERAND	;@07FC1
	call	WARN_NEEDS_BRACKETS	;@07FC4
	call	NEED_REAL_SIZE	;@07FC7
	call	ERROR_IMMEDIATE	;@07FCA
	call	EMIT_FPU_SIZED	;@07FCD
	jmp	FLUSH_EMITTED	;@07FD0
FPU_LOAD_STORE_REAL:	call	START_ONE_OPERAND	;@07FD3
	call	WARN_NEEDS_BRACKETS	;@07FD6
	call	NEED_REAL_OR_TBYTE	;@07FD9
	call	ERROR_IMMEDIATE	;@07FDC
	cmp	byte ptr es:[bp+OPND_SIZE], 6	;@07FDF
	jne	@@1	;@07FE4
	mov	ch, 0DBh	;@07FE6
	call	EMIT_FPU_OPCODE	;@07FE8
	jmp	FLUSH_EMITTED	;@07FEB
@@1:	mov	cl, ch	;@07FEE
	mov	ch, 0D9h	;@07FF0
	call	EMIT_FPU_SIZED	;@07FF2
	jmp	FLUSH_EMITTED	;@07FF5
FPU_INTEGER_LOAD_STORE:	call	START_ONE_OPERAND	;@07FF8
	call	WARN_NEEDS_BRACKETS	;@07FFB
	call	NEED_INTEGER_SIZE	;@07FFE
	call	ERROR_IMMEDIATE	;@08001
	cmp	byte ptr es:[bp+OPND_SIZE], 4	;@08004
	jne	@@1	;@08009
	mov	ch, 0DBh	;@0800B
	call	EMIT_FPU_SIZED	;@0800D
	jmp	FLUSH_EMITTED	;@08010
@@1:	mov	cl, ch	;@08013
	mov	ch, 0DBh	;@08015
	call	EMIT_FPU_SIZED	;@08017
	jmp	FLUSH_EMITTED	;@0801A
FPU_INTEGER_OPERAND:	call	START_ONE_OPERAND	;@0801D
	call	WARN_NEEDS_BRACKETS	;@08020
	call	NEED_WORD_OR_DWORD	;@08023
	call	ERROR_IMMEDIATE	;@08026
	call	EMIT_FPU_SIZED	;@08029
	jmp	FLUSH_EMITTED	;@0802C

; FPU_NO_OPERANDS_BODY: a coprocessor instruction without memory operand, the two opcode bytes CH,
; CL (the no-operand instructions, and the forms with ST(1) implied): under /e the emulator's
; fixup (slot 5650h) and an FWAIT; otherwise an FWAIT, left out when a 287 or 387 is selected
; (MODE_FLAGS 400h, set by .287 and .387 and also by .286 and later) except for the DBh group
; (FCLEX, FDISI, FENI, FINIT, FSETPM), which always gets one; then CH and CL on a line of their
; own.
FPU_NO_OPERANDS_BODY:	call	CLEAR_EMITTED	;@0802F
	test	word ptr ds:[MODE_FLAGS], 40h	;@08032
	je	@@1	;@08038
	mov	di, REGISTER_SYMBOLS+066h	;@0803A
	call	EMULATOR_FIXUP	;@0803D
	jmp	short @@2	;@08040
@@1:	cmp	ch, 0DBh	;@08042
	je	@@2	;@08045
	test	word ptr ds:[MODE_FLAGS], 400h	;@08047
	jne	@@3	;@0804D
@@2:	mov	al, 9Bh	;@0804F
	call	EMIT_BYTE	;@08051
@@3:	mov	al, ch	;@08054
	call	EMIT_BYTE	;@08056
	mov	al, cl	;@08059
	call	EMIT_BYTE	;@0805B
	jmp	FLUSH_EMITTED	;@0805E

; EMIT_CH_CL: the opcode bytes CH, CL on a line of their own.
EMIT_CH_CL:	call	CLEAR_EMITTED	;@08061
	mov	al, ch	;@08064
	call	EMIT_BYTE	;@08066
	mov	al, cl	;@08069
	call	EMIT_BYTE	;@0806B
	jmp	FLUSH_EMITTED	;@0806E

; FPU_ONE_OPERAND, FPU_TWO_OPERANDS, FPU_TWO_OPERANDS_BODY: FPU instructions with one or two stack
; registers.
FPU_ONE_OPERAND:	call	START_ONE_OPERAND	;@08071
	call	ERROR_NOT_SCALAR	;@08074
	call	FPU_REGISTER_NUMBER	;@08077
	call	EMIT_FPU_REGISTER_FORM	;@0807A
	jmp	FLUSH_EMITTED	;@0807D

; ENC_FPU_POP_BODY: the encoding ENC_FPU_POP chooses (its operands checked, the bytes emitted).
ENC_FPU_POP_BODY:	call	START_TWO_OPERANDS	;@08080
	call	ERROR_NOT_SCALAR	;@08083
	call	FPU_REGISTER_NUMBER	;@08086
	mov	dh, cl	;@08089
	push	dx	;@0808B
	cmp	byte ptr es:[bp+OPND_VALUE], 0	;@0808C
	je	FPU_TWO_OPERANDS_BODY	;@08091
	mov	ax, 22h	;@08093
	call	ERROR_REPORT_AX	;@08096
	mov	byte ptr es:[bp+OPND_VALUE], 0	;@08099
	jmp	short FPU_TWO_OPERANDS_BODY	;@0809E
FPU_TWO_OPERANDS:	push	dx	;@080A0
	call	START_TWO_OPERANDS	;@080A1
	call	ERROR_NOT_SCALAR	;@080A4
	call	FPU_REGISTER_NUMBER	;@080A7
; FPU_TWO_OPERANDS_BODY: FPU_TWO_OPERANDS with the right operand's register in CL: the left operand's
; register, then ST as one of the two and the bytes emitted.
FPU_TWO_OPERANDS_BODY:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@080AA
	call	ERROR_NOT_SCALAR	;@080AE
	call	FPU_REGISTER_NUMBER	;@080B1
	pop	dx	;@080B4
	cmp	byte ptr es:[bp+OPND_VALUE], 0	;@080B5
	je	@@1	;@080BA
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@080BC
	cmp	byte ptr es:[bp+OPND_VALUE], 0	;@080C0
	jne	@@2	;@080C5
	or	ch, 4	;@080C7
	mov	dh, cl	;@080CA
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@080CC
	mov	al, byte ptr es:[bp+OPND_VALUE]	;@080D0
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@080D4
	mov	byte ptr es:[bp+OPND_VALUE], al	;@080D8
@@1:	mov	cl, dh	;@080DC
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@080DE
	call	EMIT_FPU_REGISTER_FORM	;@080E2
	jmp	FLUSH_EMITTED	;@080E5
@@2:	mov	ax, 22h	;@080E8
	call	ERROR_REPORT_AX	;@080EB
	jmp	FLUSH_EMITTED	;@080EE

; ERROR_CANT_EMULATE: under /e, "Can't emulate 8087 instruction".
ERROR_CANT_EMULATE:	test	word ptr ds:[MODE_FLAGS], 40h	;@080F1
	jne	@@1	;@080F7
	ret	;@080F9
@@1:	mov	ax, 55h	;@080FA
	jmp	ERROR_REPORT_AX	;@080FD

; EMIT_FWAIT_IF: an FWAIT (9Bh) only when a 287 or 387 is selected (MODE_FLAGS 400h, set by .287
; and .387 and also by .286 and later) and not under /e: there EMIT_FPU_OPCODE leaves its own
; FWAIT out (08F02), so the instructions whose CL bit 4 asks for a wait (FPU_MEMORY_OPERAND,
; FPU_WORD_OPERAND) get one this way.
EMIT_FWAIT_IF:	test	word ptr ds:[MODE_FLAGS], 400h	;@08100
	je	@@1	;@08106
	test	word ptr ds:[MODE_FLAGS], 40h	;@08108
	jne	@@1	;@0810E
	mov	al, 9Bh	;@08110
	jmp	EMIT_BYTE	;@08112
@@1:	ret	;@08115

; ENC_LOOP_BODY: the body of ENC_LOOP.
ENC_LOOP_BODY:	call	START_ONE_OPERAND	;@08116
	call	NEED_CODE_TARGET	;@08119
	jmp	short LOOP_EMIT	;@0811C

; ENC_LOOP_16_BODY: the encoding ENC_LOOP_16 chooses (its operands checked, the bytes emitted).
ENC_LOOP_16_BODY:	call	START_ONE_OPERAND	;@0811E
	call	NEED_CODE_TARGET	;@08121
	call	EMIT_ADSIZE_16	;@08124
	jmp	short LOOP_EMIT	;@08127

; ENC_LOOP_32_BODY: the encoding ENC_LOOP_32 chooses (its operands checked, the bytes emitted).
ENC_LOOP_32_BODY:	call	START_ONE_OPERAND	;@08129
	call	NEED_CODE_TARGET	;@0812C
	call	EMIT_ADSIZE_32	;@0812F
; LOOP_EMIT: emit the loop or JCXZ instruction CL to the target ES:BP: a short jump, unless JUMPS
; is on (MODE_FLAGS 1) and the target is not SHORT (kind 87h). Then a far target (kind 89h) that
; JUMP_WITHIN_SEGMENT does not place in this segment (always so without SMART) gets CL with
; displacement 2, a short JMP over the next instruction, and a far JMP (EAh), whatever its
; distance; any other target that SHORT_JUMP_REACHES finds out of short range gets the same with a
; near JMP (E9h); the rest keep the short jump.
LOOP_EMIT:	test	word ptr ds:[MODE_FLAGS], 1	;@08132
	je	@@2	;@08138
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@0813A
	cmp	al, 87h	;@0813E
	je	@@2	;@08140
	cmp	al, 89h	;@08142
	jne	@@1	;@08144
	call	JUMP_WITHIN_SEGMENT	;@08146
	jae	@@1	;@08149
	mov	al, cl	;@0814B
	call	EMIT_BYTE	;@0814D
	mov	al, 2	;@08150
	call	EMIT_BYTE	;@08152
	mov	al, 0EBh	;@08155
	call	EMIT_BYTE	;@08157
	call	OPERAND_ADDRESS_SIZE	;@0815A
	add	al, 3	;@0815D
	call	EMIT_BYTE	;@0815F
	mov	cl, 0EAh	;@08162
	call	EMIT_FAR_DIRECT	;@08164
	jmp	FLUSH_EMITTED	;@08167
@@1:	call	SHORT_JUMP_REACHES	;@0816A
	jae	@@2	;@0816D
	mov	al, cl	;@0816F
	call	EMIT_BYTE	;@08171
	mov	al, 2	;@08174
	call	EMIT_BYTE	;@08176
	mov	al, 0EBh	;@08179
	call	EMIT_BYTE	;@0817B
	call	OPERAND_ADDRESS_SIZE	;@0817E
	inc	al	;@08181
	call	EMIT_BYTE	;@08183
	mov	cl, 0E9h	;@08186
	call	EMIT_RELATIVE_JUMP	;@08188
	jmp	FLUSH_EMITTED	;@0818B
@@2:	call	EMIT_SHORT_JUMP	;@0818E
	jmp	FLUSH_EMITTED	;@08191

; ENC_JCC_BODY: the encoding ENC_JCC chooses (its operands checked, the bytes emitted).
ENC_JCC_BODY:	call	START_ONE_OPERAND	;@08194
	call	NEED_CODE_TARGET	;@08197
	test	word ptr ds:[MODE_FLAGS], 9	;@0819A
	je	@@1	;@081A0
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@081A2
	cmp	al, 87h	;@081A6
	je	@@1	;@081A8
	cmp	al, 89h	;@081AA
	jne	@@2	;@081AC
	call	JUMP_WITHIN_SEGMENT	;@081AE
	jae	@@2	;@081B1
	mov	al, cl	;@081B3
	xor	al, 1	;@081B5
	call	EMIT_BYTE	;@081B7
	call	OPERAND_ADDRESS_SIZE	;@081BA
	add	al, 3	;@081BD
	call	EMIT_BYTE	;@081BF
	mov	cl, 0EAh	;@081C2
	call	EMIT_FAR_DIRECT	;@081C4
	jmp	FLUSH_EMITTED	;@081C7
@@1:	call	EMIT_SHORT_JUMP	;@081CA
	jmp	FLUSH_EMITTED	;@081CD
@@2:	call	SHORT_JUMP_REACHES	;@081D0
	jae	@@1	;@081D3
	test	word ptr ds:[MODE_FLAGS], 8	;@081D5
	jne	@@3	;@081DB
	mov	al, cl	;@081DD
	xor	al, 1	;@081DF
	call	EMIT_BYTE	;@081E1
	call	OPERAND_ADDRESS_SIZE	;@081E4
	inc	al	;@081E7
	call	EMIT_BYTE	;@081E9
	mov	cl, 0E9h	;@081EC
	call	EMIT_RELATIVE_JUMP	;@081EE
	jmp	FLUSH_EMITTED	;@081F1
@@3:	mov	al, 0Fh	;@081F4
	call	EMIT_BYTE	;@081F6
; JCC_NEAR_386: a 386 near conditional jump (0F 8x).
JCC_NEAR_386	label	near
	xor	cl, 0F0h	;@081F9
	call	EMIT_RELATIVE_JUMP	;@081FC
	jmp	FLUSH_EMITTED	;@081FF

; ENC_JMP: the encoder of JMP.
ENC_JMP:	call	START_ONE_OPERAND	;@08202
	test	byte ptr es:[bp+OPND_FLAGS], 80h	;@08205
	jne	@@1	;@0820A
	call	JMP_TARGET_KIND	;@0820C
	jae	@@2	;@0820F
@@1:	call	WARN_NEEDS_BRACKETS	;@08211
	call	NEED_JUMP_SIZE	;@08214
	call	NEED_REG_OR_MEMORY	;@08217
	mov	cl, 20h	;@0821A
	call	INDIRECT_JUMP_FORM	;@0821C
	jmp	FLUSH_EMITTED	;@0821F
@@2:	mov	al, byte ptr es:[bp+OPND_SIZE]	;@08222
	cmp	al, 87h	;@08226
	je	@@5	;@08228
	cmp	al, 89h	;@0822A
	jne	@@4	;@0822C
	test	word ptr ds:[MODE_FLAGS], 2000h	;@0822E
	mov	bx, offset JUMP_WITHIN_SEGMENT_2	;@08234
	je	@@3	;@08237
	mov	bx, offset JUMP_WITHIN_SEGMENT	;@08239
@@3:	call	bx	;@0823C
	jae	@@4	;@0823E
	mov	cl, 0EAh	;@08240
	call	EMIT_FAR_DIRECT	;@08242
	jmp	FLUSH_EMITTED	;@08245
@@4:	call	SHORT_JUMP_REACHES	;@08248
	jae	@@5	;@0824B
	mov	cl, 0E9h	;@0824D
	call	EMIT_RELATIVE_JUMP	;@0824F
	jmp	FLUSH_EMITTED	;@08252
@@5:	mov	cl, 0EBh	;@08255
	call	EMIT_SHORT_JUMP	;@08257
	jmp	FLUSH_EMITTED	;@0825A

; ENC_CALL: the encoder of CALL (from INS_CALL): an operand in memory, or one CALL_TARGET_KIND
; sends the indirect way, is checked (WARN_NEEDS_BRACKETS, NEED_JUMP_SIZE: a word, doubleword or
; quadword, or six bytes under .386) and emitted as FFh /2 or /3 (INDIRECT_JUMP_FORM, CL = 10h); a
; far label (kind 89h) gives a far CALL (9Ah), or under SMART with the target in this segment
; (JUMP_WITHIN_SEGMENT) PUSH CS (0Eh) and a near CALL; any other label a near CALL (E8h).
; (formerly ENC_CALL_INDIRECT).
ENC_CALL:	call	START_ONE_OPERAND	;@0825D
	test	byte ptr es:[bp+OPND_FLAGS], 80h	;@08260
	jne	@@1	;@08265
	call	CALL_TARGET_KIND	;@08267
	jae	@@2	;@0826A
@@1:	call	WARN_NEEDS_BRACKETS	;@0826C
	call	NEED_JUMP_SIZE	;@0826F
	call	NEED_REG_OR_MEMORY	;@08272
	mov	cl, 10h	;@08275
	call	INDIRECT_JUMP_FORM	;@08277
	jmp	FLUSH_EMITTED	;@0827A
@@2:	cmp	byte ptr es:[bp+OPND_SIZE], 89h	;@0827D
	jne	@@4	;@08282
	call	JUMP_WITHIN_SEGMENT	;@08284
	jae	@@3	;@08287
	mov	cl, 9Ah	;@08289
	call	EMIT_FAR_DIRECT	;@0828B
	jmp	FLUSH_EMITTED	;@0828E
@@3:	mov	al, 0Eh	;@08291
	call	EMIT_BYTE	;@08293
@@4:	mov	cl, 0E8h	;@08296
	call	EMIT_RELATIVE_JUMP	;@08298
	jmp	FLUSH_EMITTED	;@0829B

; ENC_IN_OUT: the encoder of IN, OUT.
ENC_IN_OUT:	call	START_TWO_OPERANDS	;@0829E
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@082A1
	call	ERROR_NOT_SCALAR	;@082A5
	call	NEED_REGISTER_SIZE	;@082A8
	call	NEED_REGISTER	;@082AB
	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@082AE
	je	@@4	;@082B3
	mov	ax, word ptr es:[bp+OPND_BASE]	;@082B5
	call	REGISTER_NUMBER	;@082B9
	and	al, al	;@082BC
	jne	@@2	;@082BE
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@082C0
	call	ERROR_NOT_SCALAR	;@082C4
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@082C7
	and	al, 0C0h	;@082CB
	xor	al, 40h	;@082CD
	jne	@@1	;@082CF
	call	NEED_REGISTER	;@082D1
	mov	ax, word ptr es:[bp+OPND_BASE]	;@082D4
	cmp	ax, word ptr ds:[REGISTER_SYMBOLS+64]	;@082D8
	jne	@@3	;@082DC
	or	cl, 8	;@082DE
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@082E1
	call	EMIT_OPERAND_SIZE	;@082E5
	call	EMIT_SIZED_OPCODE	;@082E8
	jmp	FLUSH_EMITTED	;@082EB
@@1:	call	BYTE_VALUE	;@082EE
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@082F1
	call	EMIT_OPERAND_SIZE	;@082F5
	call	EMIT_SIZED_OPCODE	;@082F8
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@082FB
	call	EMIT_IMM8	;@082FF
	jmp	FLUSH_EMITTED	;@08302
@@2:	mov	ax, 64h	;@08305
	jmp	short @@4	;@08308
@@3:	mov	ax, 65h	;@0830A
@@4:	call	ERROR_REPORT_AX	;@0830D
	jmp	FLUSH_EMITTED	;@08310

; ENC_NO_OPERANDS_W_BODY: the body of the 16-bit no-operand encoders.
ENC_NO_OPERANDS_W_BODY:	call	CLEAR_EMITTED	;@08313
	call	EMIT_OPSIZE_16	;@08316
	mov	al, cl	;@08319
	call	EMIT_BYTE	;@0831B
	jmp	FLUSH_EMITTED	;@0831E

; EMIT_OPCODE_CL: emit the one-byte opcode CL on a line of its own (many encoders end here).
EMIT_OPCODE_CL:	call	CLEAR_EMITTED	;@08321
	mov	al, cl	;@08324
	call	EMIT_BYTE	;@08326
	jmp	FLUSH_EMITTED	;@08329

; ENC_PREFIX_BODY: the body of ENC_PREFIX.
ENC_PREFIX_BODY:	call	CLEAR_EMITTED	;@0832C
	mov	al, cl	;@0832F
	call	EMIT_PREFIX_BYTE	;@08331
	jmp	FLUSH_EMITTED	;@08334

; ENC_SEGMENT_PREFIX_BODY: the body of ENC_SEGMENT_PREFIX.
ENC_SEGMENT_PREFIX_BODY:	call	CLEAR_EMITTED	;@08337
	mov	al, cl	;@0833A
	call	EMIT_OVERRIDE_BYTE	;@0833C
	jmp	FLUSH_EMITTED	;@0833F

; EMIT_OPCODES_CL_CH: emit the two opcode bytes CL, CH on a line of their own.
EMIT_OPCODES_CL_CH:	call	CLEAR_EMITTED	;@08342
	mov	al, cl	;@08345
	call	EMIT_BYTE	;@08347
	mov	al, ch	;@0834A
	call	EMIT_BYTE	;@0834C
	jmp	FLUSH_EMITTED	;@0834F

; ENC_MOVS: the encoder of MOVS and CMPS (opcode CL, A4h or A6h), with AX:DI = the ES:DI operand
; and ES:BP = the DS:SI one (INS_CMPS swaps its operands to get this): the sizes matched, no
; immediates, the ES:DI operand checked against an override (CHECK_SEGMENT_OVERRIDE with ES the
; default), then the DS:SI operand's override and the sized opcode (STRING_OPERAND).
ENC_MOVS:	call	START_TWO_OPERANDS	;@08352
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08355
	call	WARN_NEEDS_BRACKETS	;@08359
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0835C
	call	WARN_NEEDS_BRACKETS	;@08360
	call	MATCH_SIZES	;@08363
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08366
	call	ERROR_IMMEDIATE	;@0836A
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0836D
	call	ERROR_IMMEDIATE	;@08371
	call	EMIT_OPERAND_SIZE	;@08374
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08377
	call	DEFAULT_SEG_ES	;@0837B
	call	CHECK_SEGMENT_OVERRIDE	;@0837E
	call	DEFAULT_SEG_DS	;@08381
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08384
	call	STRING_OPERAND	;@08388
	jmp	FLUSH_EMITTED	;@0838B

; ENC_STRING_LOAD_BODY: the body of ENC_STRING_LOAD.
ENC_STRING_LOAD_BODY:	call	START_ONE_OPERAND	;@0838E
	call	WARN_NEEDS_BRACKETS	;@08391
	call	NEED_REGISTER_SIZE	;@08394
	call	ERROR_IMMEDIATE	;@08397
	call	EMIT_OPERAND_SIZE	;@0839A
	call	STRING_OPERAND	;@0839D
	jmp	FLUSH_EMITTED	;@083A0

; ENC_XLAT_OPERAND: XLAT with a byte memory operand (D7h, its segment override kept).
ENC_XLAT_OPERAND:	call	START_ONE_OPERAND	;@083A3
	call	WARN_NEEDS_BRACKETS	;@083A6
	call	SIZE_BYTE	;@083A9
	call	ERROR_IMMEDIATE	;@083AC
	mov	cl, 0D7h	;@083AF
	call	STRING_OPERAND	;@083B1
	jmp	FLUSH_EMITTED	;@083B4

; ENC_LOAD_FAR_BODY: the body of ENC_LOAD_FAR.
ENC_LOAD_FAR_BODY:	call	START_TWO_OPERANDS	;@083B7
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@083BA
	call	WARN_NEEDS_BRACKETS	;@083BE
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@083C1
	call	ERROR_NOT_SCALAR	;@083C5
	call	MATCH_WIDER_RIGHT_2	;@083C8
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@083CB
	call	NEED_REGISTER	;@083CF
	mov	ch, cl	;@083D2
	call	REGISTER_FIELD_SHIFTED	;@083D4
	call	EMIT_OPERAND_SIZE	;@083D7
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@083DA
	call	ERROR_IMMEDIATE	;@083DE
	call	EMIT_OPCODE_CH	;@083E1
	jmp	FLUSH_EMITTED	;@083E4

; ENC_LEA: the encoder of LEA.
ENC_LEA:	call	START_TWO_OPERANDS	;@083E7
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@083EA
	call	WARN_NEEDS_BRACKETS	;@083EE
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@083F1
	call	ERROR_NOT_SCALAR	;@083F5
	call	NEED_WORD_SIZE	;@083F8
	call	NEED_REGISTER	;@083FB
	call	REGISTER_FIELD_SHIFTED	;@083FE
	call	EMIT_OPERAND_SIZE	;@08401
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08404
	call	ERROR_IMMEDIATE	;@08408
	call	OPERAND_SEGMENT	;@0840B
	test	word ptr ds:[MODE_FLAGS], 20h	;@0840E
	je	@@3	;@08414
	call	IS_32BIT_ADDRESSING	;@08416
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08419
	jb	@@1	;@0841D
	cmp	byte ptr es:[bp+OPND_SIZE], 2	;@0841F
	jmp	short @@2	;@08424
@@1:	cmp	byte ptr es:[bp+OPND_SIZE], 3	;@08426
@@2:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0842B
	jne	@@3	;@0842F
	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@08431
	je	@@4	;@08436
@@3:	call	EMIT_ADSIZE	;@08438
	mov	ch, 8Dh	;@0843B
	call	EMIT_OPCODE_MODRM	;@0843D
	jmp	FLUSH_EMITTED	;@08440
@@4:	mov	al, cl	;@08443
	mov	cl, 3	;@08445
	shr	al, cl	;@08447
	or	al, 0B8h	;@08449
	call	EMIT_BYTE	;@0844B
	call	EMIT_ADDRESS_OFFSET	;@0844E
	jmp	FLUSH_EMITTED	;@08451

; RET_OPERAND: a RET, RETN or RETF with a pop count (opcode CL, C2h or CAh): the count must be a
; word constant; a count of 0 gives the one-byte form CL or 1 (C3h, CBh), any other CL and the
; count word.
RET_OPERAND:	call	START_ONE_OPERAND	;@08454
	call	ERROR_NOT_SCALAR	;@08457
	call	WORD_VALUE	;@0845A
	xor	ax, ax	;@0845D
	call	VALUE_EQUALS_AX	;@0845F
	jae	@@1	;@08462
	mov	al, cl	;@08464
	call	EMIT_BYTE	;@08466
	call	EMIT_IMM16	;@08469
	jmp	FLUSH_EMITTED	;@0846C
@@1:	mov	al, cl	;@0846F
	or	al, 1	;@08471
	call	EMIT_BYTE	;@08473
	jmp	FLUSH_EMITTED	;@08476

; ENC_ASCII_ADJUST_BODY: the encoding ENC_ASCII_ADJUST chooses (its operands checked, the bytes emitted).
ENC_ASCII_ADJUST_BODY:	call	START_ONE_OPERAND	;@08479
	call	ERROR_NOT_SCALAR	;@0847C
	call	BYTE_VALUE	;@0847F
	mov	al, cl	;@08482
	call	EMIT_BYTE	;@08484
	call	EMIT_IMM8	;@08487
	jmp	FLUSH_EMITTED	;@0848A

; ENC_ONE_OPERAND_BODY: the body of ENC_ONE_OPERAND.
ENC_ONE_OPERAND_BODY:	call	START_ONE_OPERAND	;@0848D
	test	cl, 20h	;@08490
	jne	@@1	;@08493
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@08495
@@1:	call	WARN_NEEDS_BRACKETS	;@0849A
	call	NEED_REGISTER_SIZE	;@0849D
	call	NEED_REG_OR_MEMORY	;@084A0
	call	EMIT_OPERAND_SIZE	;@084A3
	mov	ch, 0F6h	;@084A6
	call	EMIT_OPCODE_CH_SIZED	;@084A8
	jmp	FLUSH_EMITTED	;@084AB

; ENC_SHIFT_ROTATE_BODY: the encoding ENC_SHIFT_ROTATE chooses (reg field CL; DEST_WRITTEN_FLAG
; set): the left operand a byte, word or doubleword register or memory; a count of CL gives D2h; a
; constant 1 gives D0h; another constant C0h and the byte, under .186 and later (MODE_FLAGS 2);
; before .186 a forward-referenced count is taken as 1, another constant gives "Rotate count out
; of range" (66h); a register other than CL gives "Rotate count must be constant or CL" (67h).
; (formerly ROTATE_OPERANDS).
ENC_SHIFT_ROTATE_BODY:	call	START_TWO_OPERANDS	;@084AE
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@084B1
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@084B6
	call	WARN_NEEDS_BRACKETS	;@084BA
	call	NEED_REGISTER_SIZE	;@084BD
	call	NEED_REG_OR_MEMORY	;@084C0
	call	EMIT_OPERAND_SIZE	;@084C3
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@084C6
	call	ERROR_NOT_SCALAR	;@084CA
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@084CD
	and	al, 0C0h	;@084D1
	xor	al, 40h	;@084D3
	jne	@@1	;@084D5
	call	NEED_REGISTER	;@084D7
	mov	ax, word ptr es:[bp+OPND_BASE]	;@084DA
	cmp	ax, word ptr ds:[REGISTER_SYMBOLS+2]	;@084DE
	jne	@@4	;@084E2
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@084E4
	mov	ch, 0D2h	;@084E8
	call	EMIT_OPCODE_CH_SIZED	;@084EA
	jmp	FLUSH_EMITTED	;@084ED
@@1:	call	BYTE_VALUE	;@084F0
	mov	ax, 1	;@084F3
	call	VALUE_EQUALS_AX	;@084F6
	jae	@@2	;@084F9
	test	word ptr ds:[MODE_FLAGS], 2	;@084FB
	je	@@3	;@08501
	mov	ch, 0C0h	;@08503
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08505
	call	EMIT_OPCODE_CH_SIZED	;@08509
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0850C
	call	EMIT_IMM8	;@08510
	jmp	FLUSH_EMITTED	;@08513
@@2:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08516
	mov	ch, 0D0h	;@0851A
	call	EMIT_OPCODE_CH_SIZED	;@0851C
	jmp	FLUSH_EMITTED	;@0851F
@@3:	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@08522
	jne	@@2	;@08527
	mov	ax, 66h	;@08529
	jmp	short @@5	;@0852C
@@4:	mov	ax, 67h	;@0852E
@@5:	call	ERROR_REPORT_AX	;@08531
	jmp	FLUSH_EMITTED	;@08534

; ENC_INT: the encoder of INT.
ENC_INT:	call	START_ONE_OPERAND	;@08537
	call	ERROR_NOT_SCALAR	;@0853A
	call	BYTE_VALUE	;@0853D
	mov	ax, 3	;@08540
	call	VALUE_EQUALS_AX	;@08543
	jb	@@1	;@08546
	mov	al, 0CCh	;@08548
	call	EMIT_BYTE	;@0854A
	jmp	FLUSH_EMITTED	;@0854D
@@1:	mov	al, 0CDh	;@08550
	call	EMIT_BYTE	;@08552
	call	EMIT_IMM8	;@08555
	jmp	FLUSH_EMITTED	;@08558

; ENC_ESC: the encoder of ESC.
ENC_ESC:	call	START_TWO_OPERANDS	;@0855B
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0855E
	call	ERROR_NOT_SCALAR	;@08562
	call	ESC_OPCODE_VALUE	;@08565
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08568
	call	WARN_NEEDS_BRACKETS	;@0856C
	call	NEED_REG_OR_MEMORY	;@0856F
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08572
	mov	al, byte ptr es:[bp+OPND_VALUE]	;@08576
	mov	ch, al	;@0857A
	shr	ch, 1	;@0857C
	shr	ch, 1	;@0857E
	shr	ch, 1	;@08580
	or	ch, 0D8h	;@08582
	and	al, 7	;@08585
	shl	al, 1	;@08587
	shl	al, 1	;@08589
	shl	al, 1	;@0858B
	mov	cl, al	;@0858D
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0858F
	call	EMIT_OPCODE_CH	;@08593
	jmp	FLUSH_EMITTED	;@08596

; ENC_INC_DEC_BODY: the body of ENC_INC_DEC.
ENC_INC_DEC_BODY:	call	START_ONE_OPERAND	;@08599
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@0859C
	call	WARN_NEEDS_BRACKETS	;@085A1
	call	NEED_REGISTER_SIZE	;@085A4
	call	NEED_REG_OR_MEMORY	;@085A7
	call	EMIT_OPERAND_SIZE	;@085AA
	cmp	byte ptr es:[bp+OPND_SIZE], 1	;@085AD
	je	@@1	;@085B2
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@085B4
	and	al, 0C0h	;@085B8
	xor	al, 40h	;@085BA
	jne	@@1	;@085BC
	call	REGISTER_FIELD	;@085BE
	or	al, 40h	;@085C1
	or	al, cl	;@085C3
	call	EMIT_BYTE	;@085C5
	jmp	FLUSH_EMITTED	;@085C8
@@1:	mov	ch, 0FEh	;@085CB
	call	EMIT_OPCODE_CH_SIZED	;@085CD
	jmp	FLUSH_EMITTED	;@085D0

; ENC_XCHG: the encoder of XCHG.
ENC_XCHG:	call	START_TWO_OPERANDS	;@085D3
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@085D6
	call	WARN_NEEDS_BRACKETS	;@085DA
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@085DD
	call	WARN_NEEDS_BRACKETS	;@085E1
	call	MATCH_SIZES	;@085E4
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@085E7
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@085EB
	and	al, 0C0h	;@085EF
	xor	al, 40h	;@085F1
	jne	@@1	;@085F3
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@085F5
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@085F9
	and	al, 0C0h	;@085FD
	xor	al, 40h	;@085FF
	jne	@@2	;@08601
	cmp	byte ptr es:[bp+OPND_SIZE], 1	;@08603
	je	@@2	;@08608
	mov	ax, word ptr es:[bp+OPND_BASE]	;@0860A
	call	REGISTER_NUMBER	;@0860E
	and	al, al	;@08611
	jne	@@2	;@08613
@@1:	mov	di, word ptr ds:[LEFT_OPERAND]	;@08615
	mov	ax, word ptr ds:[LEFT_OPERAND+2]	;@08619
	xchg	word ptr ds:[RIGHT_OPERAND], di	;@0861C
	xchg	word ptr ds:[RIGHT_OPERAND+2], ax	;@08620
	mov	word ptr ds:[LEFT_OPERAND], di	;@08624
	mov	word ptr ds:[LEFT_OPERAND+2], ax	;@08628
@@2:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0862B
	call	NEED_REGISTER	;@0862F
	call	EMIT_OPERAND_SIZE	;@08632
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08635
	call	NEED_REG_OR_MEMORY	;@08639
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@0863C
	and	al, 0C0h	;@08640
	xor	al, 40h	;@08642
	jne	@@3	;@08644
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08646
	cmp	byte ptr es:[bp+OPND_SIZE], 1	;@0864A
	je	@@3	;@0864F
	mov	ax, word ptr es:[bp+OPND_BASE]	;@08651
	call	REGISTER_NUMBER	;@08655
	and	al, al	;@08658
	jne	@@3	;@0865A
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0865C
	call	REGISTER_FIELD	;@08660
	or	al, 90h	;@08663
	call	EMIT_BYTE	;@08665
	jmp	FLUSH_EMITTED	;@08668
@@3:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@0866B
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08670
	call	REGISTER_FIELD_SHIFTED	;@08674
	mov	ch, 86h	;@08677
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08679
	call	EMIT_OPCODE_CH_SIZED	;@0867D
	jmp	FLUSH_EMITTED	;@08680

; ENC_TEST: the encoder of TEST.
ENC_TEST:	call	START_TWO_OPERANDS	;@08683
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08686
	call	WARN_NEEDS_BRACKETS	;@0868A
	call	SOURCE_IS_IMMEDIATE	;@0868D
	jb	@@1	;@08690
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08692
	call	ERROR_NOT_SCALAR	;@08696
	call	MATCH_SIZES_2	;@08699
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0869C
	call	VALUE_BY_SIZE	;@086A0
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@086A3
	call	NEED_REG_OR_MEMORY	;@086A7
	call	EMIT_OPERAND_SIZE	;@086AA
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@086AD
	and	al, 0C0h	;@086B1
	xor	al, 40h	;@086B3
	jne	@@3	;@086B5
	mov	ax, word ptr es:[bp+OPND_BASE]	;@086B7
	call	REGISTER_NUMBER	;@086BB
	and	al, al	;@086BE
	jne	@@3	;@086C0
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@086C2
	mov	cl, 0A8h	;@086C6
	call	EMIT_SIZED_IMMEDIATE	;@086C8
	jmp	FLUSH_EMITTED	;@086CB
@@1:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@086CE
	call	WARN_NEEDS_BRACKETS	;@086D2
	call	MATCH_SIZES	;@086D5
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@086D8
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@086DC
	and	al, 0C0h	;@086E0
	xor	al, 40h	;@086E2
	je	@@2	;@086E4
	mov	di, word ptr ds:[LEFT_OPERAND]	;@086E6
	mov	ax, word ptr ds:[LEFT_OPERAND+2]	;@086EA
	xchg	word ptr ds:[RIGHT_OPERAND], di	;@086ED
	xchg	word ptr ds:[RIGHT_OPERAND+2], ax	;@086F1
	mov	word ptr ds:[LEFT_OPERAND], di	;@086F5
	mov	word ptr ds:[LEFT_OPERAND+2], ax	;@086F9
@@2:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@086FC
	call	NEED_REGISTER	;@08700
	call	REGISTER_FIELD_SHIFTED	;@08703
	call	EMIT_OPERAND_SIZE	;@08706
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08709
	call	NEED_REG_OR_MEMORY	;@0870D
	mov	ch, 84h	;@08710
	call	EMIT_OPCODE_CH_SIZED	;@08712
	jmp	FLUSH_EMITTED	;@08715
@@3:	xor	cl, cl	;@08718
	mov	ch, 0F6h	;@0871A
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0871C
	call	EMIT_OPCODE_CH_SIZED	;@08720
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08723
	call	EMIT_IMMEDIATE	;@08727
	jmp	FLUSH_EMITTED	;@0872A

; ENC_MOV: the encoder of MOV.
ENC_MOV:	call	START_TWO_OPERANDS	;@0872D
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08730
	call	WARN_NEEDS_BRACKETS	;@08734
	call	SOURCE_IS_IMMEDIATE	;@08737
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0873A
	jae	@@1	;@0873E
	jmp	short @@4	;@08740
@@1:	call	ERROR_NOT_SCALAR	;@08742
	call	MATCH_SIZES_2	;@08745
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08748
	call	VALUE_BY_SIZE	;@0874C
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0874F
	call	NEED_REG_OR_MEMORY	;@08753
	call	EMIT_OPERAND_SIZE	;@08756
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@08759
	and	al, 0C0h	;@0875D
	xor	al, 40h	;@0875F
	jne	@@3	;@08761
	call	REGISTER_FIELD	;@08763
	or	al, 0B0h	;@08766
	mov	cl, al	;@08768
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0876A
	cmp	byte ptr es:[bp+OPND_SIZE], 1	;@0876E
	je	@@2	;@08773
	or	cl, 8	;@08775
@@2:	mov	al, cl	;@08778
	call	EMIT_BYTE	;@0877A
	call	EMIT_IMMEDIATE	;@0877D
	jmp	FLUSH_EMITTED	;@08780
@@3:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@08783
	xor	cl, cl	;@08788
	mov	ch, 0C6h	;@0878A
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0878C
	call	EMIT_OPCODE_CH_SIZED	;@08790
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08793
	call	EMIT_IMMEDIATE	;@08797
	jmp	FLUSH_EMITTED	;@0879A
@@4:	call	WARN_NEEDS_BRACKETS	;@0879D
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@087A0
	xor	cl, cl	;@087A4
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@087A6
	and	al, 0C0h	;@087AA
	xor	al, 40h	;@087AC
	jne	@@5	;@087AE
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@087B0
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@087B4
	and	al, 0C0h	;@087B8
	xor	al, 40h	;@087BA
	jne	@@6	;@087BC
	mov	ax, word ptr es:[bp+OPND_BASE]	;@087BE
	call	REGISTER_NUMBER	;@087C2
	cmp	al, 8	;@087C5
	jb	@@6	;@087C7
@@5:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@087C9
	mov	cl, 2	;@087CE
	mov	di, word ptr ds:[LEFT_OPERAND]	;@087D0
	mov	ax, word ptr ds:[LEFT_OPERAND+2]	;@087D4
	xchg	word ptr ds:[RIGHT_OPERAND], di	;@087D7
	xchg	word ptr ds:[RIGHT_OPERAND+2], ax	;@087DB
	mov	word ptr ds:[LEFT_OPERAND], di	;@087DF
	mov	word ptr ds:[LEFT_OPERAND+2], ax	;@087E3
@@6:	xor	cl, 2	;@087E6
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@087E9
	call	NEED_REG_OR_MEMORY	;@087ED
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@087F0
	call	NEED_REGISTER	;@087F4
	mov	ax, word ptr es:[bp+OPND_BASE]	;@087F7
	call	REGISTER_NUMBER	;@087FB
	and	al, al	;@087FE
	je	@@8	;@08800
	sub	al, 8	;@08802
	jae	@@10	;@08804
@@7:	call	MATCH_SIZES	;@08806
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08809
	mov	ch, cl	;@0880D
	or	ch, 88h	;@0880F
	call	REGISTER_FIELD_SHIFTED	;@08812
	call	EMIT_OPERAND_SIZE	;@08815
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08818
	call	EMIT_OPCODE_CH_SIZED	;@0881C
	jmp	FLUSH_EMITTED	;@0881F
@@8:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08822
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@08826
	and	al, 0C0h	;@0882A
	xor	al, 80h	;@0882C
	jne	@@7	;@0882E
	call	MATCH_SIZES	;@08830
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08833
	call	EMIT_OPERAND_SIZE	;@08837
	call	EMIT_SEGMENT_PREFIX	;@0883A
	xor	cl, 2	;@0883D
	or	cl, 0A0h	;@08840
	cmp	byte ptr es:[bp+OPND_SIZE], 1	;@08843
	je	@@9	;@08848
	or	cl, 1	;@0884A
@@9:	mov	al, cl	;@0884D
	call	EMIT_BYTE	;@0884F
	call	EMIT_ADDRESS_OFFSET	;@08852
	jmp	FLUSH_EMITTED	;@08855
@@10:	cmp	byte ptr es:[bp+OPND_SIZE], 3	;@08858
	je	@@16	;@0885D
	cmp	al, 1	;@0885F
	je	@@15	;@08861
@@11:	mov	ch, cl	;@08863
	mov	cl, 3	;@08865
	shl	al, cl	;@08867
	or	ch, 8Ch	;@08869
	mov	cl, al	;@0886C
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0886E
	call	SIZE_WORD	;@08872
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08875
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@08879
	and	al, 0C0h	;@0887D
	xor	al, 40h	;@0887F
	jne	@@13	;@08881
	cmp	byte ptr ds:[DEST_WRITTEN_FLAG], 0	;@08883
	jne	@@12	;@08888
	call	NEED_WORD_386	;@0888A
	jmp	short @@14	;@0888D
@@12:	call	NEED_WORD_SIZE	;@0888F
	call	EMIT_OPERAND_SIZE	;@08892
	jmp	short @@14	;@08895
@@13:	test	word ptr ds:[MODE_FLAGS], 2000h	;@08897
	je	@@14	;@0889D
	call	SIZE_WORD	;@0889F
@@14:	call	EMIT_OPCODE_CH	;@088A2
	jmp	FLUSH_EMITTED	;@088A5
@@15:	cmp	byte ptr ds:[DEST_WRITTEN_FLAG], 0	;@088A8
	jne	@@11	;@088AD
	mov	cx, 22h	;@088AF
	call	ERROR_REPORT	;@088B2
	jmp	FLUSH_EMITTED	;@088B5
@@16:	test	word ptr ds:[MODE_FLAGS], 8	;@088B8
	je	@@17	;@088BE
	test	word ptr ds:[MODE_FLAGS], 80h	;@088C0
	je	@@17	;@088C6
	push	ax	;@088C8
	call	MATCH_SIZES	;@088C9
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@088CC
	call	NEED_REGISTER	;@088D0
	pop	bx	;@088D3
	xor	bh, bh	;@088D4
	shl	bx, 1	;@088D6
	mov	ch, cl	;@088D8
	xor	cl, cl	;@088DA
	or	cx, word ptr [bx+MOV_SPECIAL_OPCODES]	;@088DC
	call	EMIT_0F_OPCODE	;@088E0
	jmp	FLUSH_EMITTED	;@088E3
@@17:	mov	ax, 68h	;@088E6
	call	ERROR_REPORT_AX	;@088E9
	jmp	FLUSH_EMITTED	;@088EC

; ENC_ARITHMETIC_BODY: the encoding ENC_ARITHMETIC chooses (its operands checked, the bytes emitted).
ENC_ARITHMETIC_BODY:	call	START_TWO_OPERANDS	;@088EF
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@088F2
	call	WARN_NEEDS_BRACKETS	;@088F6
	call	SOURCE_IS_IMMEDIATE	;@088F9
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@088FC
	jae	@@2	;@08900
	call	WARN_NEEDS_BRACKETS	;@08902
	call	MATCH_SIZES	;@08905
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08908
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@0890C
	and	al, 0C0h	;@08910
	xor	al, 40h	;@08912
	je	@@1	;@08914
	mov	al, cl	;@08916
	xor	al, 38h	;@08918
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], al	;@0891A
	or	cl, 2	;@0891D
	mov	di, word ptr ds:[LEFT_OPERAND]	;@08920
	mov	ax, word ptr ds:[LEFT_OPERAND+2]	;@08924
	xchg	word ptr ds:[RIGHT_OPERAND], di	;@08927
	xchg	word ptr ds:[RIGHT_OPERAND+2], ax	;@0892B
	mov	word ptr ds:[LEFT_OPERAND], di	;@0892F
	mov	word ptr ds:[LEFT_OPERAND+2], ax	;@08933
@@1:	xor	cl, 2	;@08936
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08939
	call	NEED_REG_OR_MEMORY	;@0893D
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08940
	call	NEED_REGISTER	;@08944
	mov	ch, cl	;@08947
	call	REGISTER_FIELD_SHIFTED	;@08949
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0894C
	call	EMIT_OPERAND_SIZE	;@08950
	call	EMIT_OPCODE_CH_SIZED	;@08953
	jmp	FLUSH_EMITTED	;@08956
@@2:	call	ERROR_NOT_SCALAR	;@08959
	call	MATCH_SIZES_2	;@0895C
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0895F
	call	VALUE_BY_SIZE	;@08963
	call	EMIT_OPERAND_SIZE	;@08966
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08969
	call	NEED_REG_OR_MEMORY	;@0896D
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@08970
	and	al, 0C0h	;@08974
	xor	al, 40h	;@08976
	jne	@@4	;@08978
	mov	ax, word ptr es:[bp+OPND_BASE]	;@0897A
	call	REGISTER_NUMBER	;@0897E
	and	al, al	;@08981
	jne	@@4	;@08983
	mov	ax, word ptr es:[bp+OPND_BASE]	;@08985
	cmp	ax, word ptr ds:[REGISTER_SYMBOLS+16]	;@08989
	jne	@@3	;@0898D
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0898F
	call	IS_SIGNED_BYTE	;@08993
	jae	@@4	;@08996
@@3:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08998
	or	cl, 4	;@0899C
	call	EMIT_SIZED_IMMEDIATE	;@0899F
	jmp	FLUSH_EMITTED	;@089A2
@@4:	mov	al, cl	;@089A5
	xor	al, 38h	;@089A7
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], al	;@089A9
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@089AC
	mov	ch, 80h	;@089B0
	cmp	byte ptr es:[bp+OPND_SIZE], 1	;@089B2
	je	@@7	;@089B7
	or	ch, 1	;@089B9
	test	word ptr ds:[MODE_FLAGS], 20h	;@089BC
	jne	@@5	;@089C2
	cmp	cl, 20h	;@089C4
	je	@@6	;@089C7
	cmp	cl, 8	;@089C9
	je	@@6	;@089CC
	cmp	cl, 30h	;@089CE
	je	@@6	;@089D1
@@5:	call	IS_SIGNED_BYTE	;@089D3
	jb	@@6	;@089D6
	or	ch, 2	;@089D8
	jmp	short @@7	;@089DB
@@6:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@089DD
	call	EMIT_OPCODE_CH	;@089E1
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@089E4
	call	EMIT_IMMEDIATE	;@089E8
	jmp	FLUSH_EMITTED	;@089EB
@@7:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@089EE
	call	EMIT_OPCODE_CH	;@089F2
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@089F5
	call	EMIT_IMM8	;@089F9
	jmp	FLUSH_EMITTED	;@089FC

; ENC_PUSH: the encoder of PUSH.
ENC_PUSH:	call	START_ONE_OPERAND	;@089FF
	test	byte ptr es:[bp+OPND_SIZE], 80h	;@08A02
	jne	@@1	;@08A07
	test	byte ptr es:[bp+OPND_FLAGS], 0C0h	;@08A09
	je	@@5	;@08A0E
@@1:	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@08A10
	and	al, 0C0h	;@08A14
	xor	al, 40h	;@08A16
	jne	@@4	;@08A18
	call	WARN_NEEDS_BRACKETS	;@08A1A
	call	NEED_WORD_SIZE	;@08A1D
	call	NEED_REGISTER	;@08A20
	mov	ax, word ptr es:[bp+OPND_BASE]	;@08A23
	call	REGISTER_NUMBER	;@08A27
	sub	al, 8	;@08A2A
	jae	@@2	;@08A2C
	mov	cl, al	;@08A2E
	call	EMIT_OPERAND_SIZE	;@08A30
	mov	al, cl	;@08A33
	add	al, 8	;@08A35
	or	al, 50h	;@08A37
	call	EMIT_BYTE	;@08A39
	jmp	FLUSH_EMITTED	;@08A3C
@@2:	mov	cl, al	;@08A3F
	call	SIZE_WORD	;@08A41
	mov	al, cl	;@08A44
	shl	al, 1	;@08A46
	shl	al, 1	;@08A48
	shl	al, 1	;@08A4A
	cmp	al, 20h	;@08A4C
	jae	@@3	;@08A4E
	or	al, 6	;@08A50
	call	EMIT_BYTE	;@08A52
	jmp	FLUSH_EMITTED	;@08A55
@@3:	mov	cl, al	;@08A58
	mov	al, 0Fh	;@08A5A
	call	EMIT_BYTE	;@08A5C
	mov	al, cl	;@08A5F
	or	al, 80h	;@08A61
	call	EMIT_BYTE	;@08A63
	jmp	FLUSH_EMITTED	;@08A66
@@4:	jmp	@@9	;@08A69
@@5:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08A6C
	test	byte ptr es:[bp+OPND_STATE], 80h	;@08A70
	je	@@6	;@08A75
	test	word ptr ds:[WARNING_FLAGS], 8000h	;@08A77
	je	@@6	;@08A7D
	mov	ax, 8080h	;@08A7F
	call	ERROR_REPORT_AX	;@08A82
@@6:	call	ERROR_NOT_SCALAR	;@08A85
	call	PUSH_OPERAND_SIZE	;@08A88
	test	word ptr ds:[MODE_FLAGS], 2	;@08A8B
	je	@@8	;@08A91
	call	EMIT_OPERAND_SIZE	;@08A93
	mov	cl, 68h	;@08A96
	call	VALUE_BY_SIZE	;@08A98
	call	IS_SIGNED_BYTE	;@08A9B
	jb	@@7	;@08A9E
	or	cl, 2	;@08AA0
	mov	al, cl	;@08AA3
	call	EMIT_BYTE	;@08AA5
	call	EMIT_IMM8	;@08AA8
	jmp	FLUSH_EMITTED	;@08AAB
@@7:	mov	al, cl	;@08AAE
	call	EMIT_BYTE	;@08AB0
	call	EMIT_IMMEDIATE	;@08AB3
	jmp	FLUSH_EMITTED	;@08AB6
@@8:	test	word ptr ds:[MODE_FLAGS], 20h	;@08AB9
	je	@@12	;@08ABF
	call	WORD_VALUE	;@08AC1
	mov	al, 50h	;@08AC4
	call	EMIT_BYTE	;@08AC6
	mov	al, 55h	;@08AC9
	call	EMIT_BYTE	;@08ACB
	mov	al, 8Bh	;@08ACE
	call	EMIT_BYTE	;@08AD0
	mov	al, 0ECh	;@08AD3
	call	EMIT_BYTE	;@08AD5
	mov	al, 0C7h	;@08AD8
	call	EMIT_BYTE	;@08ADA
	mov	al, 46h	;@08ADD
	call	EMIT_BYTE	;@08ADF
	mov	al, 2	;@08AE2
	call	EMIT_BYTE	;@08AE4
	call	EMIT_IMM16	;@08AE7
	mov	al, 5Dh	;@08AEA
	call	EMIT_BYTE	;@08AEC
	jmp	FLUSH_EMITTED	;@08AEF
@@9:	call	WARN_NEEDS_BRACKETS	;@08AF2
	call	NEED_POINTER_SIZE	;@08AF5
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@08AF8
	test	word ptr ds:[MODE_FLAGS], 8	;@08AFC
	jne	@@10	;@08B02
	cmp	al, 3	;@08B04
	jne	@@11	;@08B06
	mov	ax, 2	;@08B08
	mov	byte ptr es:[bp+OPND_SIZE], 2	;@08B0B
	jmp	short @@13	;@08B10
@@10:	cmp	al, 5	;@08B12
	jne	@@11	;@08B14
	mov	ax, 4	;@08B16
	mov	byte ptr es:[bp+OPND_SIZE], 3	;@08B19
	jmp	short @@13	;@08B1E
@@11:	call	EMIT_OPERAND_SIZE	;@08B20
	mov	cx, 0FF30h	;@08B23
	call	EMIT_OPCODE_CH	;@08B26
	jmp	FLUSH_EMITTED	;@08B29
@@12:	mov	cx, 8Ch	;@08B2C
	call	ERROR_REPORT	;@08B2F
	jmp	FLUSH_EMITTED	;@08B32
@@13:	test	word ptr ds:[MODE_FLAGS], 20h	;@08B35
	je	@@12	;@08B3B
	push	si	;@08B3D
	push	ax	;@08B3E
	push	es	;@08B3F
	push	bp	;@08B40
	call	NEW_OPERAND	;@08B41
	pop	si	;@08B44
	pop	ds	;@08B45
	pop	ax	;@08B46
	push	ds	;@08B47
	push	si	;@08B48
	add	si, 0	;@08B49
	mov	di, bp	;@08B4C
	add	di, 0	;@08B4E
	mov	cx, 28h	;@08B51
	rep movsb	;@08B54
	push	ss	;@08B56
	pop	ds	;@08B57
	mov	byte ptr es:[bp+OPND_SIZE], 2	;@08B58
	add	word ptr es:[bp+OPND_VALUE], ax	;@08B5D
	adc	word ptr es:[bp+OPND_VALUE_HIGH], 0	;@08B61
	adc	byte ptr es:[bp+OPND_VALUE_TOP], 0	;@08B66
	call	EMIT_OPERAND_SIZE	;@08B6B
	mov	cx, 0FF30h	;@08B6E
	call	EMIT_OPCODE_CH	;@08B71
	call	FLUSH_EMITTED	;@08B74
	call	CLEAR_EMITTED	;@08B77
	pop	bp	;@08B7A
	pop	es	;@08B7B
	call	EMIT_OPERAND_SIZE	;@08B7C
	mov	cx, 0FF30h	;@08B7F
	call	EMIT_OPCODE_CH	;@08B82
	pop	si	;@08B85
	jmp	FLUSH_EMITTED	;@08B86

; ENC_POP: the encoder of POP.
ENC_POP:	call	START_ONE_OPERAND	;@08B89
	call	WARN_NEEDS_BRACKETS	;@08B8C
	call	NEED_POINTER_SIZE	;@08B8F
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@08B92
	and	al, 0C0h	;@08B96
	xor	al, 40h	;@08B98
	jne	@@5	;@08B9A
	call	NEED_REGISTER	;@08B9C
	mov	ax, word ptr es:[bp+OPND_BASE]	;@08B9F
	call	REGISTER_NUMBER	;@08BA3
	sub	al, 8	;@08BA6
	jae	@@1	;@08BA8
	add	al, 8	;@08BAA
	mov	cl, al	;@08BAC
	call	EMIT_OPERAND_SIZE	;@08BAE
	mov	al, cl	;@08BB1
	or	al, 58h	;@08BB3
	call	EMIT_BYTE	;@08BB5
	jmp	FLUSH_EMITTED	;@08BB8
@@1:	mov	cl, al	;@08BBB
	call	SIZE_WORD	;@08BBD
	mov	al, cl	;@08BC0
	cmp	al, 1	;@08BC2
	je	@@2	;@08BC4
	shl	al, 1	;@08BC6
	shl	al, 1	;@08BC8
	shl	al, 1	;@08BCA
	cmp	al, 20h	;@08BCC
	jae	@@3	;@08BCE
	or	al, 7	;@08BD0
	call	EMIT_BYTE	;@08BD2
	jmp	FLUSH_EMITTED	;@08BD5
@@2:	mov	cx, 22h	;@08BD8
	call	ERROR_REPORT	;@08BDB
	jmp	FLUSH_EMITTED	;@08BDE
@@3:	test	word ptr ds:[MODE_FLAGS], 8	;@08BE1
	je	@@4	;@08BE7
	mov	cl, al	;@08BE9
	mov	al, 0Fh	;@08BEB
	call	EMIT_BYTE	;@08BED
	mov	al, cl	;@08BF0
	or	al, 81h	;@08BF2
	call	EMIT_BYTE	;@08BF4
	jmp	FLUSH_EMITTED	;@08BF7
@@4:	mov	cx, 68h	;@08BFA
	call	ERROR_REPORT	;@08BFD
	jmp	FLUSH_EMITTED	;@08C00
@@5:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@08C03
	call	NEED_REG_OR_MEMORY	;@08C08
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@08C0B
	test	word ptr ds:[MODE_FLAGS], 8	;@08C0F
	jne	@@6	;@08C15
	cmp	al, 3	;@08C17
	jne	@@7	;@08C19
	mov	byte ptr es:[bp+OPND_SIZE], 2	;@08C1B
	mov	ax, 2	;@08C20
	jmp	short @@9	;@08C23
@@6:	cmp	al, 5	;@08C25
	jne	@@7	;@08C27
	mov	byte ptr es:[bp+OPND_SIZE], 3	;@08C29
	mov	ax, 4	;@08C2E
	jmp	short @@9	;@08C31
@@7:	call	EMIT_OPERAND_SIZE	;@08C33
	mov	cx, 8F00h	;@08C36
	call	EMIT_OPCODE_CH	;@08C39
	jmp	FLUSH_EMITTED	;@08C3C
@@8:	mov	cx, 8Ch	;@08C3F
	call	ERROR_REPORT	;@08C42
	jmp	FLUSH_EMITTED	;@08C45
@@9:	test	word ptr ds:[MODE_FLAGS], 20h	;@08C48
	je	@@8	;@08C4E
	push	si	;@08C50
	push	ax	;@08C51
	push	es	;@08C52
	push	bp	;@08C53
	call	NEW_OPERAND	;@08C54
	pop	si	;@08C57
	pop	ds	;@08C58
	pop	ax	;@08C59
	push	ds	;@08C5A
	push	si	;@08C5B
	add	si, 0	;@08C5C
	mov	di, bp	;@08C5F
	add	di, 0	;@08C61
	mov	cx, 28h	;@08C64
	rep movsb	;@08C67
	mov	byte ptr es:[bp+OPND_SIZE], 2	;@08C69
	add	word ptr es:[bp+OPND_VALUE], ax	;@08C6E
	adc	word ptr es:[bp+OPND_VALUE_HIGH], 0	;@08C72
	adc	byte ptr es:[bp+OPND_VALUE_TOP], 0	;@08C77
	mov	ax, es	;@08C7C
	mov	di, bp	;@08C7E
	pop	bp	;@08C80
	pop	es	;@08C81
	push	ax	;@08C82
	push	di	;@08C83
	push	ss	;@08C84
	pop	ds	;@08C85
	call	EMIT_OPERAND_SIZE	;@08C86
	mov	cx, 8F00h	;@08C89
	call	EMIT_OPCODE_CH	;@08C8C
	call	FLUSH_EMITTED	;@08C8F
	call	CLEAR_EMITTED	;@08C92
	pop	bp	;@08C95
	pop	es	;@08C96
	call	EMIT_OPERAND_SIZE	;@08C97
	mov	cx, 8F00h	;@08C9A
	call	EMIT_OPCODE_CH	;@08C9D
	pop	si	;@08CA0
	jmp	FLUSH_EMITTED	;@08CA1

; ENC_ENTER: the encoder of ENTER.
ENC_ENTER:	call	START_TWO_OPERANDS	;@08CA4
; ENTER_OPERANDS: ENC_ENTER with the operands started: C8h, the frame size (left, a word), the
; nesting level (right, a byte).
ENTER_OPERANDS:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08CA7
	call	ERROR_NOT_SCALAR	;@08CAB
	call	BYTE_VALUE	;@08CAE
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08CB1
	call	ERROR_NOT_SCALAR	;@08CB5
	call	WORD_VALUE	;@08CB8
	mov	al, 0C8h	;@08CBB
	call	EMIT_BYTE	;@08CBD
	call	EMIT_IMM16	;@08CC0
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08CC3
	call	EMIT_IMM8	;@08CC7
	jmp	FLUSH_EMITTED	;@08CCA

; ENC_ENTERW: the encoder of ENTERW.
ENC_ENTERW:	call	START_TWO_OPERANDS	;@08CCD
	call	EMIT_OPSIZE_16	;@08CD0
	jmp	ENTER_OPERANDS	;@08CD3

; ENC_ENTERD: the encoder of ENTERD.
ENC_ENTERD:	call	START_TWO_OPERANDS	;@08CD5
	call	EMIT_OPSIZE_32	;@08CD8
	jmp	ENTER_OPERANDS	;@08CDB

; INS_IMUL_3_OPERANDS, INS_IMUL_2_OPERANDS: IMUL with three operands (reg, r/m, immediate), or two.
INS_IMUL_3_OPERANDS:	call	START_THREE_OPERANDS	;@08CDD
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@08CE0
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08CE5
	call	WARN_NEEDS_BRACKETS	;@08CE9
	call	NEED_REGISTER	;@08CEC
	les	bp, dword ptr ds:[MIDDLE_OPERAND]	;@08CEF
	call	WARN_NEEDS_BRACKETS	;@08CF3
	call	NEED_REG_OR_MEMORY	;@08CF6
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08CF9
	call	ERROR_NOT_SCALAR	;@08CFD
	call	IMUL_SIZES	;@08D00
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08D03
	call	VALUE_BY_SIZE	;@08D07
	call	EMIT_OPERAND_SIZE	;@08D0A
	mov	ch, 69h	;@08D0D
	call	IS_SIGNED_BYTE	;@08D0F
	jb	@@1	;@08D12
	or	ch, 2	;@08D14
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08D17
	call	REGISTER_FIELD_SHIFTED	;@08D1B
	les	bp, dword ptr ds:[MIDDLE_OPERAND]	;@08D1E
	call	EMIT_OPCODE_CH	;@08D22
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08D25
	call	EMIT_IMM8	;@08D29
	jmp	FLUSH_EMITTED	;@08D2C
@@1:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08D2F
	call	REGISTER_FIELD_SHIFTED	;@08D33
	les	bp, dword ptr ds:[MIDDLE_OPERAND]	;@08D36
	call	EMIT_OPCODE_CH	;@08D3A
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08D3D
	call	EMIT_IMMEDIATE	;@08D41
	jmp	FLUSH_EMITTED	;@08D44
INS_IMUL_2_OPERANDS:	call	START_TWO_OPERANDS	;@08D47
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@08D4A
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08D4F
	call	WARN_NEEDS_BRACKETS	;@08D53
	call	SOURCE_IS_IMMEDIATE	;@08D56
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08D59
	jb	@@2	;@08D5D
	call	ERROR_NOT_SCALAR	;@08D5F
	call	MATCH_WORD_SIZES	;@08D62
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08D65
	call	NEED_REGISTER	;@08D69
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08D6C
	call	VALUE_BY_SIZE	;@08D70
	call	EMIT_OPERAND_SIZE	;@08D73
	mov	ch, 69h	;@08D76
	call	IS_SIGNED_BYTE	;@08D78
	jb	@@1	;@08D7B
	or	ch, 2	;@08D7D
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08D80
	call	REGISTER_FIELD_SHIFTED	;@08D84
	call	EMIT_OPCODE_CH	;@08D87
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08D8A
	call	EMIT_IMM8	;@08D8E
	jmp	FLUSH_EMITTED	;@08D91
@@1:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08D94
	call	REGISTER_FIELD_SHIFTED	;@08D98
	call	EMIT_OPCODE_CH	;@08D9B
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08D9E
	call	EMIT_IMMEDIATE	;@08DA2
	jmp	FLUSH_EMITTED	;@08DA5
@@2:	test	word ptr ds:[MODE_FLAGS], 8	;@08DA8
	je	@@3	;@08DAE
	call	WARN_NEEDS_BRACKETS	;@08DB0
	call	MATCH_WORD_SIZES_2	;@08DB3
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08DB6
	call	EMIT_OPERAND_SIZE	;@08DBA
	call	REGISTER_FIELD_SHIFTED	;@08DBD
	mov	ch, 0AFh	;@08DC0
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08DC2
	call	EMIT_0F_OPCODE	;@08DC6
	jmp	FLUSH_EMITTED	;@08DC9
@@3:	mov	cx, 68h	;@08DCC
	call	ERROR_REPORT	;@08DCF
	jmp	FLUSH_EMITTED	;@08DD2

; ENC_INS: the encoder of INS and OUTS (opcode CL, 6Ch or 6Eh), with AX:DI = the string operand
; and ES:BP = the port, which must be DX (else "Register must be DX", 65h) (INS_OUTS swaps its
; operands to get this): the string operand sized (a byte, word, or doubleword under .386), then
; its override and the sized opcode (STRING_OPERAND).
ENC_INS:	call	START_TWO_OPERANDS	;@08DD5
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08DD8
	call	ERROR_NOT_SCALAR	;@08DDC
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08DDF
	call	WARN_NEEDS_BRACKETS	;@08DE3
	call	NEED_REGISTER_SIZE	;@08DE6
	call	ERROR_IMMEDIATE	;@08DE9
	call	EMIT_OPERAND_SIZE	;@08DEC
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08DEF
	call	NEED_REGISTER	;@08DF3
	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@08DF6
	je	@@1	;@08DFB
	mov	ax, word ptr es:[bp+OPND_BASE]	;@08DFD
	cmp	ax, word ptr ds:[REGISTER_SYMBOLS+64]	;@08E01
	jne	@@1	;@08E05
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08E07
	call	STRING_OPERAND	;@08E0B
	jmp	FLUSH_EMITTED	;@08E0E
@@1:	mov	ax, 65h	;@08E11
	call	ERROR_REPORT_AX	;@08E14
	jmp	FLUSH_EMITTED	;@08E17

; ENC_DESCRIPTOR_TABLE_BODY: the encoding ENC_DESCRIPTOR_TABLE chooses (its operands checked, the bytes emitted).
ENC_DESCRIPTOR_TABLE_BODY:	call	START_ONE_OPERAND	;@08E1A
	call	WARN_NEEDS_BRACKETS	;@08E1D
	call	NEED_QWORD_OR_PWORD	;@08E20
	call	ERROR_IMMEDIATE	;@08E23
	test	word ptr ds:[MODE_FLAGS], 8	;@08E26
	je	@@1	;@08E2C
	mov	al, byte ptr es:[bp+OPND_STATE]	;@08E2E
	test	al, 2	;@08E32
	jne	@@2	;@08E34
	test	al, 1	;@08E36
	jne	@@1	;@08E38
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@08E3A
	and	ax, ax	;@08E3D
	je	@@1	;@08E3F
	call	SEGMENT_USE32_FLAG	;@08E41
	jne	@@2	;@08E44
@@1:	call	EMIT_OPSIZE_16	;@08E46
	jmp	short @@3	;@08E49
@@2:	call	EMIT_OPSIZE_32	;@08E4B
@@3:	call	EMIT_0F_OPCODE	;@08E4E
	jmp	FLUSH_EMITTED	;@08E51

; ENC_SYSTEM_SEGMENT_BODY_2: the encoding ENC_SYSTEM_SEGMENT_BODY chooses (its operands checked, the bytes emitted).
ENC_SYSTEM_SEGMENT_BODY_2:	call	START_ONE_OPERAND	;@08E54
	call	WARN_NEEDS_BRACKETS	;@08E57
	call	SIZE_WORD	;@08E5A
	call	NEED_REG_OR_MEMORY	;@08E5D
	call	EMIT_0F_OPCODE	;@08E60
	jmp	FLUSH_EMITTED	;@08E63

; ENC_BOUND: the encoder of BOUND.
ENC_BOUND:	call	START_TWO_OPERANDS	;@08E66
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08E69
	call	WARN_NEEDS_BRACKETS	;@08E6D
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08E70
	call	WARN_NEEDS_BRACKETS	;@08E74
	test	word ptr ds:[MODE_FLAGS], 1000h	;@08E77
	jne	@@1	;@08E7D
	call	MATCH_WIDER_RIGHT	;@08E7F
	jmp	short @@2	;@08E82
@@1:	call	MATCH_WORD_SIZES_2	;@08E84
@@2:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08E87
	call	NEED_REG_OR_MEMORY	;@08E8B
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08E8E
	call	NEED_REGISTER	;@08E92
	mov	ch, cl	;@08E95
	call	REGISTER_FIELD_SHIFTED	;@08E97
	call	EMIT_OPERAND_SIZE	;@08E9A
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08E9D
	call	EMIT_OPCODE_CH	;@08EA1
	jmp	FLUSH_EMITTED	;@08EA4

; INS_ARPL_BODY: the encoding INS_ARPL chooses (its operands checked, the bytes emitted).
INS_ARPL_BODY:	call	START_TWO_OPERANDS	;@08EA7
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08EAA
	call	WARN_NEEDS_BRACKETS	;@08EAE
	call	SIZE_WORD	;@08EB1
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08EB4
	call	WARN_NEEDS_BRACKETS	;@08EB8
	call	SIZE_WORD	;@08EBB
	call	NEED_REG_OR_MEMORY	;@08EBE
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08EC1
	call	NEED_REGISTER	;@08EC5
	mov	ch, cl	;@08EC8
	call	REGISTER_FIELD_SHIFTED	;@08ECA
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08ECD
	call	EMIT_OPCODE_CH	;@08ED1
	jmp	FLUSH_EMITTED	;@08ED4

; ENC_LOAD_ACCESS_BODY: the encoding ENC_LOAD_ACCESS chooses (its operands checked, the bytes emitted).
ENC_LOAD_ACCESS_BODY:	call	START_TWO_OPERANDS	;@08ED7
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08EDA
	call	WARN_NEEDS_BRACKETS	;@08EDE
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08EE1
	call	WARN_NEEDS_BRACKETS	;@08EE5
	call	MATCH_WORD_SIZES_2	;@08EE8
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08EEB
	call	NEED_REG_OR_MEMORY	;@08EEF
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08EF2
	call	NEED_REGISTER	;@08EF6
	mov	ch, cl	;@08EF9
	call	REGISTER_FIELD_SHIFTED	;@08EFB
	call	EMIT_OPERAND_SIZE	;@08EFE
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08F01
	call	EMIT_0F_OPCODE	;@08F05
	jmp	FLUSH_EMITTED	;@08F08

; ENC_BIT_TEST_BODY: the encoding ENC_BIT_TEST chooses (its operands checked, the bytes emitted).
ENC_BIT_TEST_BODY:	call	START_TWO_OPERANDS	;@08F0B
	test	cl, 18h	;@08F0E
	je	@@1	;@08F11
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@08F13
@@1:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08F18
	call	WARN_NEEDS_BRACKETS	;@08F1C
	call	NEED_REG_OR_MEMORY	;@08F1F
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08F22
	call	ERROR_NOT_SCALAR	;@08F26
	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@08F29
	jne	@@2	;@08F2E
	call	BYTE_VALUE	;@08F30
	mov	ch, 0BAh	;@08F33
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08F35
	call	NEED_WORD_SIZE	;@08F39
	call	EMIT_OPERAND_SIZE	;@08F3C
	call	EMIT_0F_OPCODE	;@08F3F
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08F42
	call	EMIT_IMM8	;@08F46
	jmp	FLUSH_EMITTED	;@08F49
@@2:	call	MATCH_WORD_SIZES_2	;@08F4C
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08F4F
	call	NEED_REGISTER	;@08F53
	mov	ch, cl	;@08F56
	or	ch, 83h	;@08F58
	call	REGISTER_FIELD_SHIFTED	;@08F5B
	call	EMIT_OPERAND_SIZE	;@08F5E
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08F61
	call	EMIT_0F_OPCODE	;@08F65
	jmp	FLUSH_EMITTED	;@08F68

; ENC_BIT_SCAN_BODY: the encoding ENC_BIT_SCAN chooses (its operands checked, the bytes emitted).
ENC_BIT_SCAN_BODY:	call	START_TWO_OPERANDS	;@08F6B
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08F6E
	call	WARN_NEEDS_BRACKETS	;@08F72
	call	NEED_REG_OR_MEMORY	;@08F75
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08F78
	call	ERROR_NOT_SCALAR	;@08F7C
	call	NEED_REGISTER	;@08F7F
	call	MATCH_WORD_SIZES_2	;@08F82
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08F85
	mov	ch, cl	;@08F89
	call	REGISTER_FIELD_SHIFTED	;@08F8B
	call	EMIT_OPERAND_SIZE	;@08F8E
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08F91
	call	EMIT_0F_OPCODE	;@08F95
	jmp	FLUSH_EMITTED	;@08F98

; ENC_MOVE_EXTEND_BODY: the encoding ENC_MOVE_EXTEND chooses (its operands checked, the bytes emitted).
ENC_MOVE_EXTEND_BODY:	call	START_TWO_OPERANDS	;@08F9B
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08F9E
	call	WARN_NEEDS_BRACKETS	;@08FA2
	call	NEED_REG_OR_MEMORY	;@08FA5
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08FA8
	call	ERROR_NOT_SCALAR	;@08FAC
	call	NEED_REGISTER	;@08FAF
	call	MOVE_EXTEND_SIZES	;@08FB2
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08FB5
	mov	ch, cl	;@08FB9
	call	REGISTER_FIELD_SHIFTED	;@08FBB
	call	EMIT_OPERAND_SIZE	;@08FBE
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@08FC1
	call	EMIT_0F_OPCODE_SIZED	;@08FC5
	jmp	FLUSH_EMITTED	;@08FC8

; ENC_SETCC_BODY: the encoding ENC_SETCC chooses (its operands checked, the bytes emitted).
ENC_SETCC_BODY:	call	START_ONE_OPERAND	;@08FCB
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@08FCE
	call	WARN_NEEDS_BRACKETS	;@08FD3
	call	SIZE_BYTE	;@08FD6
	call	NEED_REG_OR_MEMORY	;@08FD9
	mov	ch, cl	;@08FDC
	xor	cl, cl	;@08FDE
	call	EMIT_0F_OPCODE	;@08FE0
	jmp	FLUSH_EMITTED	;@08FE3

; ENC_DOUBLE_SHIFT_BODY_2: the encoding ENC_DOUBLE_SHIFT chooses (its operands checked, the bytes emitted).
ENC_DOUBLE_SHIFT_BODY_2:	push	es	;@08FE6
	push	bp	;@08FE7
	mov	es, ax	;@08FE8
	mov	bp, di	;@08FEA
	pop	di	;@08FEC
	pop	ax	;@08FED
	call	START_THREE_OPERANDS	;@08FEE
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@08FF1
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@08FF6
	call	WARN_NEEDS_BRACKETS	;@08FFA
	call	NEED_REG_OR_MEMORY	;@08FFD
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09000
	call	ERROR_NOT_SCALAR	;@09004
	call	NEED_REGISTER	;@09007
	call	MATCH_WORD_SIZES_2	;@0900A
	mov	ch, cl	;@0900D
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0900F
	call	REGISTER_FIELD_SHIFTED	;@09013
	call	EMIT_OPERAND_SIZE	;@09016
	les	bp, dword ptr ds:[MIDDLE_OPERAND]	;@09019
	call	ERROR_NOT_SCALAR	;@0901D
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@09020
	and	al, 0C0h	;@09024
	xor	al, 40h	;@09026
	jne	@@1	;@09028
	call	NEED_REGISTER	;@0902A
	mov	ax, word ptr es:[bp+OPND_BASE]	;@0902D
	cmp	ax, word ptr ds:[REGISTER_SYMBOLS+2]	;@09031
	jne	@@2	;@09035
	or	ch, 1	;@09037
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0903A
	call	EMIT_0F_OPCODE	;@0903E
	jmp	FLUSH_EMITTED	;@09041
@@1:	call	BYTE_VALUE	;@09044
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09047
	call	EMIT_0F_OPCODE	;@0904B
	les	bp, dword ptr ds:[MIDDLE_OPERAND]	;@0904E
	call	EMIT_IMM8	;@09052
	jmp	FLUSH_EMITTED	;@09055
@@2:	mov	ax, 67h	;@09058
	call	ERROR_REPORT_AX	;@0905B
	jmp	FLUSH_EMITTED	;@0905E

; ENC_386_NO_OPERANDS_BODY: the operand-size prefix and the opcode CL.
ENC_386_NO_OPERANDS_BODY:	call	CLEAR_EMITTED	;@09061
	call	EMIT_OPSIZE_32	;@09064
	mov	al, cl	;@09067
	call	EMIT_BYTE	;@09069
	jmp	FLUSH_EMITTED	;@0906C

; ENC_LOAD_FAR_386_BODY: the encoding ENC_LOAD_FAR_386 chooses (its operands checked, the bytes emitted).
ENC_LOAD_FAR_386_BODY:	call	START_TWO_OPERANDS	;@0906F
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09072
	call	WARN_NEEDS_BRACKETS	;@09076
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09079
	call	ERROR_NOT_SCALAR	;@0907D
	call	MATCH_WIDER_RIGHT_2	;@09080
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09083
	call	NEED_REGISTER	;@09087
	mov	ch, cl	;@0908A
	call	REGISTER_FIELD_SHIFTED	;@0908C
	call	EMIT_OPERAND_SIZE	;@0908F
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09092
	call	ERROR_IMMEDIATE	;@09096
	call	EMIT_0F_OPCODE	;@09099
	jmp	FLUSH_EMITTED	;@0909C

; ENC_BSWAP: the encoder of BSWAP.
ENC_BSWAP:	call	START_ONE_OPERAND	;@0909F
	call	WARN_NEEDS_BRACKETS	;@090A2
	call	NEED_WORD_SIZE	;@090A5
	call	NEED_REGISTER	;@090A8
	call	EMIT_OPERAND_SIZE	;@090AB
	call	REGISTER_FIELD	;@090AE
	mov	cl, al	;@090B1
	or	cl, 0C8h	;@090B3
	mov	al, 0Fh	;@090B6
	call	EMIT_BYTE	;@090B8
	mov	al, cl	;@090BB
	call	EMIT_BYTE	;@090BD
	jmp	FLUSH_EMITTED	;@090C0

; ENC_EXCHANGE_ADD_BODY: the encoding ENC_EXCHANGE_ADD chooses (its operands checked, the bytes emitted).
ENC_EXCHANGE_ADD_BODY:	call	START_TWO_OPERANDS	;@090C3
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@090C6
	call	WARN_NEEDS_BRACKETS	;@090CA
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@090CD
	call	WARN_NEEDS_BRACKETS	;@090D1
	call	MATCH_SIZES	;@090D4
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@090D7
	call	NEED_REG_OR_MEMORY	;@090DB
	call	EMIT_OPERAND_SIZE	;@090DE
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@090E1
	call	NEED_REGISTER	;@090E5
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@090E8
	mov	ch, cl	;@090ED
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@090EF
	call	REGISTER_FIELD_SHIFTED	;@090F3
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@090F6
	call	EMIT_0F_OPCODE_SIZED	;@090FA
	jmp	FLUSH_EMITTED	;@090FD

; ENC_INVLPG: the encoder of INVLPG.
ENC_INVLPG:	call	START_ONE_OPERAND	;@09100
	call	WARN_NEEDS_BRACKETS	;@09103
	call	ERROR_IMMEDIATE	;@09106
	mov	ch, 1	;@09109
	mov	cl, 38h	;@0910B
	call	EMIT_0F_OPCODE	;@0910D
	jmp	FLUSH_EMITTED	;@09110

; REGISTER_NUMBER: AX = the register symbol AX's number in its group: 0-7 for AL..BH, EAX..EDI and
; AX..DI; the segment registers ES, CS, SS, DS, FS, GS give 8-13, and CR0, CR2, CR3 8-10, DR0-DR3,
; DR6, DR7 11-16, TR3-TR7 17-21.
REGISTER_NUMBER:	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@09113
	shr	ax, 1	;@09117
	cmp	ax, 8	;@09119
	jb	@@1	;@0911C
	sub	ax, 8	;@0911E
	cmp	ax, 16h	;@09121
	jb	@@1	;@09124
	sub	ax, 16h	;@09126
@@1:	ret	;@09129

; OPERAND_BASE_SEGMENT: AX = the segment register the memory operand ES:BP's registers imply: SS
; when its base register (OPND_FLAGS 40h) or index register (OPND_FLAGS 10h) is SP or BP (ESP,
; EBP), else DEFAULT_SEGMENT_REG (DS, or ES for a string destination).
OPERAND_BASE_SEGMENT:	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@0912A
	je	@@1	;@0912F
	mov	ax, word ptr es:[bp+OPND_BASE]	;@09131
	call	REGISTER_NUMBER	;@09135
	and	al, 6	;@09138
	cmp	al, 4	;@0913A
	je	@@2	;@0913C
	test	byte ptr es:[bp+OPND_FLAGS], 10h	;@0913E
	je	@@1	;@09143
	mov	ax, word ptr es:[bp+OPND_INDEX]	;@09145
	call	REGISTER_NUMBER	;@09149
	and	al, 6	;@0914C
	cmp	al, 4	;@0914E
	je	@@2	;@09150
@@1:	mov	ax, word ptr ds:[DEFAULT_SEGMENT_REG]	;@09152
	ret	;@09155
@@2:	mov	ax, word ptr ds:[REGISTER_SYMBOLS+80]	;@09156
	ret	;@09159

; REGISTER_FIELD, REGISTER_FIELD_SHIFTED: AL = the number (REGISTER_NUMBER) of the register
; operand ES:BP (OPND_FLAGS 40h, OPND_BASE); a segment or special register (number 8 or more)
; gives "Illegal use of segment register" (3Eh) and 0; for an operand without a register AL is
; left as it was. REGISTER_FIELD_SHIFTED puts the number shifted into a ModR/M byte's reg field
; (shl 3) in CL and AL.
REGISTER_FIELD:	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@0915A
	je	@@1	;@0915F
	mov	ax, word ptr es:[bp+OPND_BASE]	;@09161
	call	REGISTER_NUMBER	;@09165
	cmp	al, 8	;@09168
	jae	@@2	;@0916A
@@1:	ret	;@0916C
@@2:	mov	ax, 3Eh	;@0916D
	call	ERROR_REPORT_AX	;@09170
	xor	al, al	;@09173
	ret	;@09175
REGISTER_FIELD_SHIFTED:	call	REGISTER_FIELD	;@09176
	shl	al, 1	;@09179
	shl	al, 1	;@0917B
	shl	al, 1	;@0917D
	mov	cl, al	;@0917F
	ret	;@09181

; EMIT_SIZED_IMMEDIATE: the opcode CL (with the word bit) and the immediate.
EMIT_SIZED_IMMEDIATE:	cmp	byte ptr es:[bp+OPND_SIZE], 1	;@09182
	je	@@1	;@09187
	or	cl, 1	;@09189
@@1:	mov	al, cl	;@0918C
	call	EMIT_BYTE	;@0918E
	jmp	EMIT_IMMEDIATE	;@09191

; INDIRECT_JUMP_FORM: emit an indirect JMP or CALL through the register or memory operand ES:BP:
; FFh with reg field CL (20h JMP, 10h CALL; CL or 8 for the far form), the form chosen by the
; size: a word is near; without .386 any other size is far; under .386 six bytes are far with a
; 32-bit offset, and other sizes near 32-bit when OPND_STATE bit 1 is set or (bit 0 clear) the
; current segment is USE32, else far 16-bit; with the operand-size prefix each form needs.
INDIRECT_JUMP_FORM:	mov	al, byte ptr es:[bp+OPND_SIZE]	;@09194
	cmp	al, 2	;@09198
	je	@@2	;@0919A
	test	word ptr ds:[MODE_FLAGS], 8	;@0919C
	je	@@1	;@091A2
	cmp	al, 5	;@091A4
	je	@@3	;@091A6
	mov	al, byte ptr es:[bp+OPND_STATE]	;@091A8
	test	al, 2	;@091AC
	jne	@@4	;@091AE
	test	al, 1	;@091B0
	jne	@@1	;@091B2
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@091B4
	and	ax, ax	;@091B7
	je	@@1	;@091B9
	call	SEGMENT_USE32_FLAG	;@091BB
	jne	@@4	;@091BE
@@1:	or	cl, 8	;@091C0
@@2:	call	EMIT_OPSIZE_16	;@091C3
	mov	ch, 0FFh	;@091C6
	jmp	EMIT_OPCODE_CH	;@091C8
@@3:	or	cl, 8	;@091CB
@@4:	call	EMIT_OPSIZE_32	;@091CE
	mov	ch, 0FFh	;@091D1
	jmp	EMIT_OPCODE_CH	;@091D3

; EMIT_RELATIVE_JUMP: emit a near jump or call: CHECK_NEAR_TARGET, then the opcode CL (E8h, E9h,
; or a Jcc's second byte) and the displacement from the end of the instruction to the target
; ES:BP: 32-bit when IS_32BIT_OPERAND, else 16-bit, each with the operand-size prefix it needs
; (EMIT_OPSIZE_32, EMIT_OPSIZE_16); JUMP_DISP_32 and JUMP_DISP_16 make the field, and
; JUMP_DISP_16 checks the range.
EMIT_RELATIVE_JUMP:	call	CHECK_NEAR_TARGET	;@091D6
	call	MINUS_LOCATION	;@091D9
	call	OPERAND_ADDRESS_SIZE	;@091DC
	inc	al	;@091DF
	xor	ah, ah	;@091E1
	sub	word ptr es:[bp+OPND_VALUE], ax	;@091E3
	sbb	word ptr es:[bp+OPND_VALUE_HIGH], 0	;@091E7
	sbb	byte ptr es:[bp+OPND_VALUE_TOP], 0	;@091EC
	call	IS_32BIT_OPERAND	;@091F1
	jae	@@1	;@091F4
	call	JUMP_DISP_32	;@091F6
	call	EMIT_OPSIZE_32	;@091F9
	mov	al, cl	;@091FC
	call	EMIT_BYTE	;@091FE
	jmp	EMIT_IMM32	;@09201
@@1:	call	JUMP_DISP_16	;@09204
	call	EMIT_OPSIZE_16	;@09207
	mov	al, cl	;@0920A
	call	EMIT_BYTE	;@0920C
	jmp	EMIT_IMM16	;@0920F

; EMIT_FAR_DIRECT: a direct far JMP or CALL (16- or 32-bit offset).
EMIT_FAR_DIRECT:	call	IS_32BIT_OPERAND	;@09212
	jae	@@1	;@09215
	call	CHECK_NO_REGISTERS	;@09217
	call	EMIT_OPSIZE_32	;@0921A
	mov	al, cl	;@0921D
	call	EMIT_BYTE	;@0921F
	jmp	EMIT_FAR_32	;@09222
@@1:	call	FAR16_OFFSET_VALUE	;@09225
	call	EMIT_OPSIZE_16	;@09228
	mov	al, cl	;@0922B
	call	EMIT_BYTE	;@0922D
	jmp	EMIT_FAR_16	;@09230

; EMIT_SHORT_JUMP: emit a short jump: CHECK_NEAR_TARGET, then the opcode CL (EBh, a Jcc, a loop or
; JCXZ) and the one-byte displacement to the target ES:BP (its value less the location counter
; and 2; JUMP_DISP_8 checks the range).
EMIT_SHORT_JUMP:	call	CHECK_NEAR_TARGET	;@09233
	call	MINUS_LOCATION	;@09236
	sub	word ptr es:[bp+OPND_VALUE], 2	;@09239
	sbb	word ptr es:[bp+OPND_VALUE_HIGH], 0	;@0923E
	sbb	byte ptr es:[bp+OPND_VALUE_TOP], 0	;@09243
	call	JUMP_DISP_8	;@09248
	mov	al, cl	;@0924B
	call	EMIT_BYTE	;@0924D
	jmp	EMIT_IMM8	;@09250

; CHECK_NEAR_TARGET: a near jump or call must stay in the segment CS is assumed to: else "Near
; jump or call to different CS".
CHECK_NEAR_TARGET:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@09253
	test	word ptr ds:[MODE_FLAGS], 1000h	;@09256
	jne	@@1	;@0925C
	push	es	;@0925E
	push	bp	;@0925F
	mov	ax, word ptr ds:[REGISTER_SYMBOLS+78]	;@09260
	call	far ptr HANDLE_ADDRESS	;@09263
	push	cx	;@09268
	call	SYMBOL_CURRENT_VALUE	;@09269
	pop	cx	;@0926C
	call	far ptr HANDLE_ADDRESS	;@0926D
	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@09272
	jne	@@3	;@09277
	mov	ax, word ptr es:[bp+OPND_SEGMENT]	;@09279
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@0927D
	pop	bp	;@09282
	pop	es	;@09283
	je	@@4	;@09284
@@1:	and	ax, ax	;@09286
	je	@@4	;@09288
	mov	dx, ax	;@0928A
	mov	ax, word ptr es:[bp+OPND_FRAME]	;@0928C
	and	ax, ax	;@09290
	je	@@4	;@09292
	push	es	;@09294
	push	bp	;@09295
	call	far ptr HANDLE_ADDRESS	;@09296
	call	OUTERMOST_SEGMENT	;@0929B
	call	SEGMENT_FRAME_SYMBOL	;@0929E
	xchg	ax, dx	;@092A1
	call	far ptr HANDLE_ADDRESS	;@092A2
	call	OUTERMOST_SEGMENT	;@092A7
	call	SEGMENT_FRAME_SYMBOL	;@092AA
	pop	bp	;@092AD
	pop	es	;@092AE
	cmp	ax, dx	;@092AF
	je	@@2	;@092B1
	mov	ax, dx	;@092B3
	call	IS_EXTERNAL_SYMBOL	;@092B5
	je	@@4	;@092B8
@@2:	ret	;@092BA
@@3:	pop	bp	;@092BB
	pop	es	;@092BC
	ret	;@092BD
@@4:	push	cx	;@092BE
	mov	cx, 88h	;@092BF
	call	ERROR_REPORT	;@092C2
	pop	cx	;@092C5
	ret	;@092C6

; STRING_OPERAND: a string instruction's operand: EMIT_SEGMENT_PREFIX, then the sized opcode.
STRING_OPERAND:	call	EMIT_SEGMENT_PREFIX	;@092C7

; EMIT_SIZED_OPCODE: the opcode CL, with its word bit set unless the operand ES:BP is a byte.
EMIT_SIZED_OPCODE:	cmp	byte ptr es:[bp+OPND_SIZE], 1	;@092CA
	je	@@1	;@092CF
	or	cl, 1	;@092D1
@@1:	mov	al, cl	;@092D4
	jmp	EMIT_BYTE	;@092D6

; EMIT_FPU_SIZED, EMIT_FPU_OPCODE: a coprocessor instruction with a memory operand ES:BP: the
; opcode CH (EMIT_FPU_SIZED sets its bit 2, CH or 4, unless the operand is a doubleword), then the
; ModR/M byte and displacement. Without /e an FWAIT comes first, except when a 287 or 387 is
; selected (MODE_FLAGS 400h, set by .287 and .387 and also by .286 and later); under /e the FWAIT
; comes with the emulator's fixup (slot 5674h, or with a segment override the fixups from
; FPU_SEG_FIXUPS_1 and FPU_SEG_FIXUPS_2 where nonzero, and the override byte); a
; forward-referenced operand gets a plain FWAIT.
EMIT_FPU_SIZED:	cmp	byte ptr es:[bp+OPND_SIZE], 3	;@092D9
	je	EMIT_FPU_OPCODE	;@092DE
	or	ch, 4	;@092E0
EMIT_FPU_OPCODE:	test	word ptr ds:[MODE_FLAGS], 40h	;@092E3
	je	@@4	;@092E9
	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@092EB
	jne	@@5	;@092F0
	call	CHECK_SEGMENT_OVERRIDE	;@092F2
	je	@@3	;@092F5
	call	REGISTER_NUMBER	;@092F7
	sub	al, 8	;@092FA
	cbw	;@092FC
	shl	ax, 1	;@092FD
	mov	bx, ax	;@092FF
	mov	di, word ptr [bx+FPU_SEG_FIXUPS_1]	;@09301
	and	di, di	;@09305
	je	@@1	;@09307
	push	bx	;@09309
	call	EMULATOR_FIXUP	;@0930A
	pop	bx	;@0930D
@@1:	push	bx	;@0930E
	mov	al, 9Bh	;@0930F
	call	EMIT_BYTE	;@09311
	pop	bx	;@09314
	mov	di, word ptr [bx+FPU_SEG_FIXUPS_2]	;@09315
	and	di, di	;@09319
	je	@@2	;@0931B
	push	bx	;@0931D
	call	EMULATOR_FIXUP	;@0931E
	pop	bx	;@09321
@@2:	mov	al, bl	;@09322
	shr	al, 1	;@09324
	mov	bx, SEGMENT_PREFIXES	;@09326
	xlat	;@09329
	call	EMIT_OVERRIDE_BYTE	;@0932A
	call	EMIT_ADSIZE	;@0932D
	mov	al, ch	;@09330
	call	EMIT_BYTE	;@09332
	jmp	EMIT_MODRM	;@09335
@@3:	mov	di, REGISTER_SYMBOLS+066h	;@09338
	call	EMULATOR_FIXUP	;@0933B
	mov	al, 9Bh	;@0933E
	call	EMIT_BYTE	;@09340
	call	EMIT_ADSIZE	;@09343
	mov	al, ch	;@09346
	call	EMIT_BYTE	;@09348
	jmp	EMIT_MODRM	;@0934B
@@4:	test	word ptr ds:[MODE_FLAGS], 400h	;@0934E
	jne	EMIT_OPCODE_CH	;@09354
@@5:	mov	al, 9Bh	;@09356
	call	EMIT_BYTE	;@09358
	jmp	short EMIT_OPCODE_CH	;@0935B

; EMIT_OPCODE_CH_SIZED, EMIT_OPCODE_CH: the opcode CH (word bit set unless a byte operand),
; after the CS override check, then the ModR/M byte and displacement.
EMIT_OPCODE_CH_SIZED:	cmp	byte ptr es:[bp+OPND_SIZE], 1	;@0935D
	je	EMIT_OPCODE_CH	;@09362
	or	ch, 1	;@09364
EMIT_OPCODE_CH:	call	EMIT_SEGMENT_PREFIX	;@09367

; EMIT_OPCODE_MODRM: the opcode byte CH, then the ModR/M bytes.
EMIT_OPCODE_MODRM:	mov	al, ch	;@0936A
	call	EMIT_BYTE	;@0936C
	jmp	EMIT_MODRM	;@0936F

; EMIT_FPU_REGISTER_FORM: a coprocessor instruction on a stack register: under /e the emulator's
; fixup (slot 5674h) and an FWAIT; otherwise an FWAIT unless a 287 or 387 is selected (MODE_FLAGS
; 400h, set by .287 and .387 and also by .286 and later); then CH, and CL or C0h or the ST(i)
; number of ES:BP (OPND_VALUE). (formerly EMIT_FPU_PREFIX).
EMIT_FPU_REGISTER_FORM:	test	word ptr ds:[MODE_FLAGS], 40h	;@09372
	je	@@1	;@09378
	mov	di, REGISTER_SYMBOLS+066h	;@0937A
	call	EMULATOR_FIXUP	;@0937D
	jmp	short @@2	;@09380
@@1:	test	word ptr ds:[MODE_FLAGS], 400h	;@09382
	jne	@@3	;@09388
@@2:	mov	al, 9Bh	;@0938A
	call	EMIT_BYTE	;@0938C
@@3:	mov	al, ch	;@0938F
	call	EMIT_BYTE	;@09391
	mov	al, cl	;@09394
	or	al, 0C0h	;@09396
	or	al, byte ptr es:[bp+OPND_VALUE]	;@09398
	jmp	EMIT_BYTE	;@0939C

; EMIT_0F_OPCODE_SIZED, EMIT_0F_OPCODE: a two-byte opcode 0Fh, CH (word bit set unless a byte
; operand), then the ModR/M byte and displacement.
EMIT_0F_OPCODE_SIZED:	cmp	byte ptr es:[bp+OPND_SIZE], 1	;@0939F
	je	EMIT_0F_OPCODE	;@093A4
	or	ch, 1	;@093A6
EMIT_0F_OPCODE:	call	EMIT_SEGMENT_PREFIX	;@093A9
	mov	al, 0Fh	;@093AC
	call	EMIT_BYTE	;@093AE
	mov	al, ch	;@093B1
	call	EMIT_BYTE	;@093B3
	jmp	EMIT_MODRM	;@093B6

; START_ONE_OPERAND, START_TWO_OPERANDS, START_THREE_OPERANDS, START_OPERAND_ONLY: an encoder
; begins: the line's code bytes cleared, the operand(s) kept ([LEFT_OPERAND], [RIGHT_OPERAND], [MIDDLE_OPERAND]) and the
; first made final.
START_OPERAND_ONLY:	mov	word ptr ds:[LEFT_OPERAND], bp	;@093B9
	mov	word ptr ds:[LEFT_OPERAND+2], es	;@093BD
	push	es	;@093C1
	push	bp	;@093C2
	call	CLEAR_EMITTED	;@093C3
	pop	bp	;@093C6
	pop	es	;@093C7
	ret	;@093C8
; START_ONE_OPERAND, START_TWO_OPERANDS, START_THREE_OPERANDS, START_OPERAND_ONLY: an encoder
; begins: DEST_WRITTEN_FLAG cleared, the operands kept as far pointers (ONE: ES:BP at
; LEFT_OPERAND; TWO: AX:DI left at LEFT_OPERAND, ES:BP right at RIGHT_OPERAND; THREE: DX:BX left,
; AX:DI middle at MIDDLE_OPERAND, ES:BP right), the line's code bytes cleared and every operand
; made final (RESOLVE_OPERAND), CX kept; ES:BP is left at the last operand. START_OPERAND_ONLY
; (above) only keeps ES:BP and clears the code bytes.
START_ONE_OPERAND:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0	;@093C9
	mov	word ptr ds:[LEFT_OPERAND], bp	;@093CE
	mov	word ptr ds:[LEFT_OPERAND+2], es	;@093D2
	call	CLEAR_EMITTED	;@093D6
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@093D9
	push	cx	;@093DD
	call	RESOLVE_OPERAND	;@093DE
	pop	cx	;@093E1
	ret	;@093E2
START_TWO_OPERANDS:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0	;@093E3
	mov	word ptr ds:[LEFT_OPERAND], di	;@093E8
	mov	word ptr ds:[LEFT_OPERAND+2], ax	;@093EC
	mov	word ptr ds:[RIGHT_OPERAND], bp	;@093EF
	mov	word ptr ds:[RIGHT_OPERAND+2], es	;@093F3
	call	CLEAR_EMITTED	;@093F7
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@093FA
	push	cx	;@093FE
	call	RESOLVE_OPERAND	;@093FF
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09402
	call	RESOLVE_OPERAND	;@09406
	pop	cx	;@09409
	ret	;@0940A
START_THREE_OPERANDS:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0	;@0940B
	mov	word ptr ds:[LEFT_OPERAND], bx	;@09410
	mov	word ptr ds:[LEFT_OPERAND+2], dx	;@09414
	mov	word ptr ds:[MIDDLE_OPERAND], di	;@09418
	mov	word ptr ds:[MIDDLE_OPERAND+2], ax	;@0941C
	mov	word ptr ds:[RIGHT_OPERAND], bp	;@0941F
	mov	word ptr ds:[RIGHT_OPERAND+2], es	;@09423
	call	CLEAR_EMITTED	;@09427
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0942A
	push	cx	;@0942E
	call	RESOLVE_OPERAND	;@0942F
	les	bp, dword ptr ds:[MIDDLE_OPERAND]	;@09432
	call	RESOLVE_OPERAND	;@09436
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09439
	call	RESOLVE_OPERAND	;@0943D
	pop	cx	;@09440
	ret	;@09441

; ERROR_REPORT_AX: ERROR_REPORT of the error AX, keeping CX.
ERROR_REPORT_AX:	push	cx	;@09442
	mov	cx, ax	;@09443
	call	ERROR_REPORT	;@09445
	pop	cx	;@09448
	ret	;@09449

; ERROR_REPORT_AX_CLEAR, VALUE_ERROR_AX: ERROR_REPORT_CLEAR and VALUE_ERROR for the error AX.
ERROR_REPORT_AX_CLEAR:	push	cx	;@0944A
	mov	cx, ax	;@0944B
	call	ERROR_REPORT_CLEAR	;@0944D
	pop	cx	;@09450
	ret	;@09451
; ERROR_JUMP_OUT_OF_RANGE: "Relative jump out of range by n bytes" (error 833h, through
; VALUE_ERROR_AX, which clears the operand's value), n (DX:DI) being how far the displacement in
; ES:BP goes beyond the limit AX (7Fh short, 7FFFh near) either way; CX kept. (formerly
; DISP_FROM_LOCATION).
ERROR_JUMP_OUT_OF_RANGE:	test	byte ptr es:[bp+OPND_VALUE_TOP], 80h	;@09452
	je	@@1	;@09457
	mov	dx, 0FFFFh	;@09459
	xor	ax, dx	;@0945C
	mov	di, ax	;@0945E
	sub	di, word ptr es:[bp+OPND_VALUE]	;@09460
	sbb	dx, word ptr es:[bp+OPND_VALUE_HIGH]	;@09464
	jmp	short @@2	;@09468
@@1:	mov	di, word ptr es:[bp+OPND_VALUE]	;@0946A
	sub	di, ax	;@0946E
	mov	dx, word ptr es:[bp+OPND_VALUE_HIGH]	;@09470
	sbb	dx, 0	;@09474
@@2:	mov	ax, 833h	;@09477
; VALUE_ERROR_AX: VALUE_ERROR for the error AX, keeping CX.
VALUE_ERROR_AX:	push	cx	;@0947A
	mov	cx, ax	;@0947B
	call	VALUE_ERROR	;@0947D
	pop	cx	;@09480
	ret	;@09481

; JMP_TARGET_KIND, CALL_TARGET_KIND: whether JMP's or CALL's operand ES:BP (not in memory) is a
; direct target: no carry for a code label of kind 88h (near) or 89h (far), for JMP also 87h
; (SHORT), and for kind 80h unless it has a segment override outside Ideal mode
; (JMP_OVERRIDE_TEST); carry otherwise, for the indirect register or memory form.
JMP_TARGET_KIND:	mov	al, byte ptr es:[bp+OPND_SIZE]	;@09482
	cmp	al, 80h	;@09486
	je	JMP_OVERRIDE_TEST	;@09488
	cmp	al, 87h	;@0948A
	je	JMP_TARGET_KIND_RET	;@0948C
	cmp	al, 88h	;@0948E
	je	JMP_TARGET_KIND_RET	;@09490
	cmp	al, 89h	;@09492
	je	JMP_TARGET_KIND_RET	;@09494
	stc	;@09496
; JMP_TARGET_KIND_RET: the RET (carry clear) shared by JMP_TARGET_KIND and JMP_OVERRIDE_TEST.
; (formerly ERROR_REPORT_AX_RET).
JMP_TARGET_KIND_RET	label	near
@@1:	ret	;@09497
; JMP_OVERRIDE_TEST: carry for a JMP target with a segment override (outside Ideal mode).
JMP_OVERRIDE_TEST	label	near
@@2:	test	word ptr ds:[MODE_FLAGS], 1000h	;@09498
	jne	JMP_TARGET_KIND_RET	;@0949E
	cmp	word ptr es:[bp+OPND_OVERRIDE], 0	;@094A0
	je	JMP_TARGET_KIND_RET	;@094A5
	stc	;@094A7
	ret	;@094A8
CALL_TARGET_KIND:	mov	al, byte ptr es:[bp+OPND_SIZE]	;@094A9
	cmp	al, 80h	;@094AD
	je	@@2	;@094AF
	cmp	al, 88h	;@094B1
	je	@@1	;@094B3
	cmp	al, 89h	;@094B5
	je	@@1	;@094B7
	stc	;@094B9
@@1:	ret	;@094BA
@@2:	test	word ptr ds:[MODE_FLAGS], 1000h	;@094BB
	jne	@@1	;@094C1
	cmp	word ptr es:[bp+OPND_OVERRIDE], 0	;@094C3
	je	@@1	;@094C8
	stc	;@094CA
	ret	;@094CB

; NEED_POINTER: the operand ES:BP must be a memory reference: else "Expecting pointer type".
NEED_POINTER:	mov	al, byte ptr es:[bp+OPND_SIZE]	;@094CC
	test	al, 80h	;@094D0
	je	@@1	;@094D2
	ret	;@094D4
@@1:	mov	byte ptr es:[bp+OPND_SIZE], 0	;@094D5
	call	CHECK_POINTER_KIND	;@094DA
	call	OPERAND_AS_POINTER	;@094DD
	mov	ax, 42h	;@094E0
	jmp	ERROR_REPORT_AX	;@094E3

; ERROR_NOT_SCALAR: "Expecting scalar type" when the operand ES:BP is a memory reference.
ERROR_NOT_SCALAR:	test	byte ptr es:[bp+OPND_SIZE], 80h	;@094E6
	jne	@@1	;@094EB
	ret	;@094ED
@@1:	push	cx	;@094EE
	call	OPERAND_VALUE_FORM	;@094EF
	pop	cx	;@094F2
	mov	ax, 15h	;@094F3
	jmp	ERROR_REPORT_AX	;@094F6

; WARN_NEEDS_BRACKETS: an address operand ES:BP written without brackets (OPND_SIZE bit 7) is made
; a memory operand (MAKE_MEMORY_OPERAND) in any mode; in Ideal mode with the warning on
; (WARNING_FLAGS 1), "Pointer expression needs brackets" (8040h).
WARN_NEEDS_BRACKETS:	test	byte ptr es:[bp+OPND_SIZE], 80h	;@094F9
	jne	@@1	;@094FE
	ret	;@09500
@@1:	call	MAKE_MEMORY_OPERAND	;@09501
	test	word ptr ds:[MODE_FLAGS], 1000h	;@09504
	jne	@@3	;@0950A
@@2:	ret	;@0950C
@@3:	test	word ptr ds:[WARNING_FLAGS], 1	;@0950D
	je	@@2	;@09513
	mov	ax, 8040h	;@09515
	jmp	ERROR_REPORT_AX	;@09518

; NEED_CODE_TARGET: a jump's operand must be a code pointer (kinds 80h, 87h-89h), else "Argument to
; operation or instruction has illegal size".
NEED_CODE_TARGET:	call	NEED_POINTER	;@0951B
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@0951E
	cmp	al, 80h	;@09522
	je	@@1	;@09524
	cmp	al, 87h	;@09526
	je	@@1	;@09528
	cmp	al, 88h	;@0952A
	je	@@1	;@0952C
	cmp	al, 89h	;@0952E
	jne	@@2	;@09530
@@1:	ret	;@09532
@@2:	mov	byte ptr es:[bp+OPND_SIZE], 80h	;@09533
	mov	ax, 16h	;@09538
	jmp	ERROR_REPORT_AX	;@0953B

; CHECK_OPERAND_SIZE: an expression operand ES:BP must be at most a doubleword (OPND_SIZE below
; 4): a larger size code has its size cleared and "Argument to operation or instruction has
; illegal size" (error 16h, ERROR_ILLEGAL_SIZE).
CHECK_OPERAND_SIZE:	cmp	byte ptr es:[bp+OPND_SIZE], 4	;@0953E
	jae	ERROR_ILLEGAL_SIZE	;@09543
	ret	;@09545
; ERROR_ILLEGAL_SIZE: the operand ES:BP's size cleared, then "Argument to operation or
; instruction has illegal size".
ERROR_ILLEGAL_SIZE:	mov	byte ptr es:[bp+OPND_SIZE], 0	;@09546
	mov	ax, 16h	;@0954B
	jmp	ERROR_REPORT_AX	;@0954E

; SIZE_BYTE, SIZE_WORD, SIZE_TBYTE: MATCH_OPERAND_SIZE with a byte, a word, or ten bytes (the size
; codes at +0, as DEFINE_DATA's: 1 byte, 2 word, 3 doubleword, 4 quadword, 5 six bytes, 6 ten bytes).
SIZE_BYTE:	mov	al, 1	;@09551
; MATCH_OPERAND_SIZE: give the operand ES:BP the size AL (OPND_SIZE), always; when it already had
; another nonzero size, "Argument to operation or instruction has illegal size" (error 16h). (The
; code after it, at 0956Bh, has no label and is never reached.)
MATCH_OPERAND_SIZE:	cmp	byte ptr es:[bp+OPND_SIZE], 0	;@09553
	je	@@1	;@09558
	cmp	byte ptr es:[bp+OPND_SIZE], al	;@0955A
@@1:	mov	byte ptr es:[bp+OPND_SIZE], al	;@0955E
	jne	@@2	;@09562
	ret	;@09564
@@2:	mov	ax, 16h	;@09565
	jmp	ERROR_REPORT_AX	;@09568
	call	OPERAND_TYPE_SIZE	;@0956B
	jb	@@3	;@0956E
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@09570
	cmp	al, 3	;@09574
	jae	ERROR_ILLEGAL_SIZE	;@09576
	ret	;@09578
@@3:	mov	byte ptr es:[bp+OPND_SIZE], 2	;@09579
	mov	ax, 8020h	;@0957E
	jmp	ERROR_REPORT_AX	;@09581
SIZE_WORD:	mov	al, 2	;@09584
	jmp	MATCH_OPERAND_SIZE	;@09586

; NEED_WORD_SIZE, NEED_REGISTER_SIZE, NEED_REAL_SIZE, NEED_REAL_OR_TBYTE, NEED_INTEGER_SIZE,
; NEED_WORD_OR_DWORD, NEED_JUMP_SIZE, NEED_QWORD_OR_PWORD, NEED_POINTER_SIZE, NEED_WORD_386: the
; operand ES:BP must have a size the instruction takes (codes 1 byte, 2 word, 3 doubleword, 4
; quadword, 5 six bytes, 6 ten bytes): a word, or a doubleword under .386; a byte or word, or a
; doubleword under .386; a doubleword or quadword (a real); those or ten bytes; a word, doubleword
; or quadword (an integer); a word or doubleword; a word, doubleword or quadword, or six bytes
; under .386 (an indirect jump); a quadword or six bytes; a word or doubleword, or six bytes under
; .386 (PUSH, POP, CALL arguments); a word, or a doubleword under .386. A missing size is given or
; reported (error 8020h; NEED_WORD_386 lets it pass), a wrong one reported (error 16h).
NEED_WORD_SIZE:	call	OPERAND_TYPE_SIZE	;@09588
	jb	@@2	;@0958B
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@0958D
	cmp	al, 2	;@09591
	jb	@@4	;@09593
	cmp	al, 4	;@09595
	jae	@@4	;@09597
	cmp	al, 3	;@09599
	je	@@1	;@0959B
	ret	;@0959D
@@1:	test	word ptr ds:[MODE_FLAGS], 8	;@0959E
	je	@@4	;@095A4
	ret	;@095A6
@@2:	test	word ptr ds:[MODE_FLAGS], 8	;@095A7
	je	@@3	;@095AD
	mov	ax, 8020h	;@095AF
	jmp	short ERROR_DEFAULT_SIZE	;@095B2
@@3:	mov	byte ptr es:[bp+OPND_SIZE], 2	;@095B4
	ret	;@095B9
@@4:	mov	ax, 16h	;@095BA
; ERROR_DEFAULT_SIZE: the operand ES:BP given the segment's word size (SEGMENT_WORD_SIZE), then the
; error AX reported.
ERROR_DEFAULT_SIZE:	push	ax	;@095BD
	call	SEGMENT_WORD_SIZE	;@095BE
	mov	byte ptr es:[bp+OPND_SIZE], al	;@095C1
	pop	ax	;@095C5
	jmp	ERROR_REPORT_AX	;@095C6
NEED_REGISTER_SIZE:	call	OPERAND_TYPE_SIZE	;@095C9
	jb	@@2	;@095CC
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@095CE
	cmp	al, 4	;@095D2
	jae	@@3	;@095D4
	cmp	al, 3	;@095D6
	je	@@1	;@095D8
	ret	;@095DA
@@1:	test	word ptr ds:[MODE_FLAGS], 8	;@095DB
	je	@@3	;@095E1
	ret	;@095E3
@@2:	mov	ax, 8020h	;@095E4
	jmp	ERROR_DEFAULT_SIZE	;@095E7
@@3:	mov	ax, 16h	;@095E9
	jmp	ERROR_DEFAULT_SIZE	;@095EC
SIZE_TBYTE:	mov	al, 6	;@095EE
	jmp	MATCH_OPERAND_SIZE	;@095F0
NEED_REAL_SIZE:	call	OPERAND_TYPE_SIZE	;@095F3
	jb	@@1	;@095F6
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@095F8
	cmp	al, 3	;@095FC
	jb	@@2	;@095FE
	cmp	al, 5	;@09600
	jae	@@2	;@09602
	cmp	al, 5	;@09604
	je	@@2	;@09606
	ret	;@09608
@@1:	mov	ax, 8020h	;@09609
	jmp	short ERROR_SIZE_REAL	;@0960C
@@2:	mov	ax, 16h	;@0960E
; ERROR_SIZE_REAL: the operand ES:BP's size set to a quadword (size code 4) and the error AX
; reported (8020h for a missing size, 16h for a wrong one).
ERROR_SIZE_REAL:	mov	byte ptr es:[bp+OPND_SIZE], 4	;@09611
	jmp	ERROR_REPORT_AX	;@09616
NEED_REAL_OR_TBYTE:	call	OPERAND_TYPE_SIZE	;@09619
	jb	@@1	;@0961C
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@0961E
	cmp	al, 3	;@09622
	jb	@@2	;@09624
	cmp	al, 7	;@09626
	jae	@@2	;@09628
	cmp	al, 5	;@0962A
	je	@@2	;@0962C
	ret	;@0962E
@@1:	mov	ax, 8020h	;@0962F
	jmp	ERROR_SIZE_REAL	;@09632
@@2:	mov	ax, 16h	;@09634
	jmp	ERROR_SIZE_REAL	;@09637
NEED_INTEGER_SIZE:	call	OPERAND_TYPE_SIZE	;@09639
	jb	@@1	;@0963C
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@0963E
	cmp	al, 2	;@09642
	jb	@@2	;@09644
	cmp	al, 5	;@09646
	jae	@@2	;@09648
	cmp	al, 5	;@0964A
	je	@@2	;@0964C
	ret	;@0964E
@@1:	mov	ax, 8020h	;@0964F
	jmp	ERROR_SIZE_REAL	;@09652
@@2:	mov	ax, 16h	;@09654
	jmp	ERROR_SIZE_REAL	;@09657
NEED_WORD_OR_DWORD:	call	OPERAND_TYPE_SIZE	;@09659
	jb	@@1	;@0965C
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@0965E
	cmp	al, 2	;@09662
	jb	@@2	;@09664
	cmp	al, 4	;@09666
	jae	@@2	;@09668
	ret	;@0966A
@@1:	mov	ax, 8020h	;@0966B
	jmp	short @@3	;@0966E
@@2:	mov	ax, 16h	;@09670
@@3:	mov	byte ptr es:[bp+OPND_SIZE], 3	;@09673
	jmp	ERROR_REPORT_AX	;@09678
NEED_JUMP_SIZE:	call	OPERAND_TYPE_SIZE	;@0967B
	jb	@@2	;@0967E
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@09680
	cmp	al, 2	;@09684
	jb	@@4	;@09686
	cmp	al, 6	;@09688
	jae	@@4	;@0968A
	cmp	al, 5	;@0968C
	je	@@1	;@0968E
	ret	;@09690
@@1:	test	word ptr ds:[MODE_FLAGS], 8	;@09691
	je	@@4	;@09697
	ret	;@09699
@@2:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0969A
	jne	@@3	;@096A0
	call	SEGMENT_WORD_SIZE	;@096A2
	mov	byte ptr es:[bp+OPND_SIZE], al	;@096A5
	ret	;@096A9
@@3:	mov	ax, 8020h	;@096AA
	jmp	ERROR_DEFAULT_SIZE	;@096AD
@@4:	mov	ax, 16h	;@096B0
	jmp	ERROR_DEFAULT_SIZE	;@096B3

; NEED_QWORD_OR_PWORD: see the comment at NEED_WORD_SIZE, above.
NEED_QWORD_OR_PWORD:	call	OPERAND_TYPE_SIZE	;@096B6
	jb	@@1	;@096B9
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@096BB
	cmp	al, 4	;@096BF
	jb	@@3	;@096C1
	cmp	al, 6	;@096C3
	jae	@@3	;@096C5
	ret	;@096C7
@@1:	test	word ptr ds:[MODE_FLAGS], 1000h	;@096C8
	jne	@@2	;@096CE
	mov	byte ptr es:[bp+OPND_SIZE], 5	;@096D0
	ret	;@096D5
@@2:	mov	ax, 8020h	;@096D6
	jmp	short @@4	;@096D9
@@3:	mov	ax, 16h	;@096DB
@@4:	mov	byte ptr es:[bp+OPND_SIZE], 5	;@096DE
	jmp	ERROR_REPORT_AX	;@096E3

; PUSH_OPERAND_SIZE: a pushed constant's size: one CONSTANT_SIZE leaves without a size becomes a
; word, or a doubleword when IS_32BIT_OPERAND (a 32-bit segment or override under .386); a sized
; one must be at most a word, or a doubleword under .386, else error 16h and the segment's word
; size (ERROR_DEFAULT_SIZE).
PUSH_OPERAND_SIZE:	call	CONSTANT_SIZE	;@096E6
	jb	@@2	;@096E9
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@096EB
	cmp	al, 4	;@096EF
	jae	@@4	;@096F1
	cmp	al, 3	;@096F3
	je	@@1	;@096F5
	ret	;@096F7
@@1:	test	word ptr ds:[MODE_FLAGS], 8	;@096F8
	je	@@4	;@096FE
	ret	;@09700
@@2:	call	IS_32BIT_OPERAND	;@09701
	mov	byte ptr es:[bp+OPND_SIZE], 2	;@09704
	jae	@@3	;@09709
	mov	byte ptr es:[bp+OPND_SIZE], 3	;@0970B
@@3:	ret	;@09710
@@4:	mov	ax, 16h	;@09711
	jmp	ERROR_DEFAULT_SIZE	;@09714

; NEED_POINTER_SIZE: the operand ES:BP must be a word or doubleword, or six bytes under .386
; (PUSH, POP, CALL arguments): else error 16h and the segment's word size; a missing size becomes
; a word, except under .386 (error 8020h and the segment's word size).
NEED_POINTER_SIZE:	call	OPERAND_TYPE_SIZE	;@09717
	jb	@@2	;@0971A
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@0971C
	cmp	al, 2	;@09720
	jb	@@4	;@09722
	cmp	al, 5	;@09724
	je	@@1	;@09726
	cmp	al, 4	;@09728
	jae	@@4	;@0972A
	ret	;@0972C
@@1:	test	word ptr ds:[MODE_FLAGS], 8	;@0972D
	je	@@4	;@09733
	ret	;@09735
@@2:	test	word ptr ds:[MODE_FLAGS], 8	;@09736
	je	@@3	;@0973C
	mov	ax, 8020h	;@0973E
	jmp	ERROR_DEFAULT_SIZE	;@09741
@@3:	mov	byte ptr es:[bp+OPND_SIZE], 2	;@09744
	ret	;@09749
@@4:	mov	ax, 16h	;@0974A
	jmp	ERROR_DEFAULT_SIZE	;@0974D

; NEED_WORD_386: see the comment at NEED_WORD_SIZE, above.
NEED_WORD_386:	call	OPERAND_TYPE_SIZE	;@09750
	jb	@@1	;@09753
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@09755
	cmp	al, 2	;@09759
	jb	@@2	;@0975B
	cmp	al, 4	;@0975D
	jae	@@2	;@0975F
	test	word ptr ds:[MODE_FLAGS], 8	;@09761
	jne	@@1	;@09767
	cmp	al, 3	;@09769
	je	@@2	;@0976B
@@1:	ret	;@0976D
@@2:	mov	ax, 16h	;@0976E
	jmp	ERROR_DEFAULT_SIZE	;@09771

; MATCH_SIZES_2, MATCH_WORD_SIZES: MATCH_SIZES for instructions whose right operand may be an
; immediate (it takes the left's size), or that take only words and doublewords.
MATCH_SIZES_2:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09774
	call	OPERAND_TYPE_SIZE	;@09778
	jb	@@2	;@0977B
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@0977D
	cmp	al, 4	;@09781
	jae	@@4	;@09783
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09785
@@1:	mov	byte ptr es:[bp+OPND_SIZE], al	;@09789
	cmp	al, 3	;@0978D
	je	@@3	;@0978F
	ret	;@09791
@@2:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09792
	call	CONSTANT_SIZE	;@09796
	jb	@@5	;@09799
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@0979B
	cmp	al, 4	;@0979F
	jae	@@4	;@097A1
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@097A3
	jmp	@@1	;@097A7
@@3:	test	word ptr ds:[MODE_FLAGS], 8	;@097A9
	je	@@4	;@097AF
	ret	;@097B1
	mov	ax, 41h	;@097B2
	jmp	short ERROR_SIZES_DEFAULT	;@097B5
@@4:	mov	ax, 16h	;@097B7
	jmp	short ERROR_SIZES_DEFAULT	;@097BA
@@5:	mov	ax, 8020h	;@097BC
	jmp	short ERROR_SIZES_DEFAULT	;@097BF

; MATCH_SIZES: the two operands ([LEFT_OPERAND], [RIGHT_OPERAND]) must have one size, a byte, word or
; doubleword: one without a size takes the other's; different sizes, or none, are errors
; (ERROR_SIZES_DEFAULT then gives both the segment's word size).
MATCH_SIZES:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@097C1
	call	OPERAND_TYPE_SIZE	;@097C5
	jb	@@2	;@097C8
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@097CA
	cmp	al, 4	;@097CE
	jae	@@5	;@097D0
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@097D2
	push	ax	;@097D6
	call	OPERAND_TYPE_SIZE	;@097D7
	pop	ax	;@097DA
	jb	@@1	;@097DB
	cmp	al, byte ptr es:[bp+OPND_SIZE]	;@097DD
	jne	@@4	;@097E1
@@1:	mov	byte ptr es:[bp+OPND_SIZE], al	;@097E3
	cmp	al, 3	;@097E7
	je	@@3	;@097E9
	ret	;@097EB
@@2:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@097EC
	call	OPERAND_TYPE_SIZE	;@097F0
	jb	@@6	;@097F3
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@097F5
	cmp	al, 4	;@097F9
	jae	@@5	;@097FB
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@097FD
	jmp	@@1	;@09801
@@3:	test	word ptr ds:[MODE_FLAGS], 8	;@09803
	je	@@5	;@09809
	ret	;@0980B
@@4:	mov	ax, 41h	;@0980C
	jmp	short ERROR_SIZES_DEFAULT	;@0980F
@@5:	mov	ax, 16h	;@09811
	jmp	short ERROR_SIZES_DEFAULT	;@09814
@@6:	mov	ax, 8020h	;@09816
ERROR_SIZES_DEFAULT:	push	ax	;@09819
	call	SEGMENT_WORD_SIZE	;@0981A
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0981D
	mov	byte ptr es:[bp+OPND_SIZE], al	;@09821
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09825
	mov	byte ptr es:[bp+OPND_SIZE], al	;@09829
	pop	ax	;@0982D
	jmp	ERROR_REPORT_AX	;@0982E
; MATCH_WORD_SIZES: two-operand IMUL's sizes with an immediate right operand
; (INS_IMUL_2_OPERANDS): the left's size, which must be a word or (under .386) a doubleword, is
; given to the right without comparing; a left with no size takes the size of the right's constant
; (CONSTANT_SIZE); when neither has one, error 8020h under .386, else both are made words. Other
; sizes are error 16h, through ERROR_SIZES_DEFAULT.
MATCH_WORD_SIZES:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09831
	call	OPERAND_TYPE_SIZE	;@09835
	jb	@@2	;@09838
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@0983A
	cmp	al, 2	;@0983E
	jb	@@4	;@09840
	cmp	al, 4	;@09842
	jae	@@4	;@09844
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09846
@@1:	mov	byte ptr es:[bp+OPND_SIZE], al	;@0984A
	cmp	al, 3	;@0984E
	je	@@3	;@09850
	ret	;@09852
@@2:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09853
	call	CONSTANT_SIZE	;@09857
	jb	@@5	;@0985A
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@0985C
	cmp	al, 2	;@09860
	jb	@@4	;@09862
	cmp	al, 4	;@09864
	jae	@@4	;@09866
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09868
	jmp	@@1	;@0986C
@@3:	test	word ptr ds:[MODE_FLAGS], 8	;@0986E
	je	@@4	;@09874
	ret	;@09876
	mov	ax, 20h	;@09877
	jmp	ERROR_SIZES_DEFAULT	;@0987A
@@4:	mov	ax, 16h	;@0987C
	jmp	ERROR_SIZES_DEFAULT	;@0987F
@@5:	test	word ptr ds:[MODE_FLAGS], 8	;@09881
	je	@@6	;@09887
	mov	ax, 8020h	;@09889
	jmp	ERROR_SIZES_DEFAULT	;@0988C
@@6:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0988E
	mov	byte ptr es:[bp+OPND_SIZE], 2	;@09892
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09897
	mov	byte ptr es:[bp+OPND_SIZE], 2	;@0989B
	ret	;@098A0

; MATCH_WIDER_RIGHT, ERROR_WIDER_DEFAULT: BOUND's operand sizes (ENC_BOUND, outside Ideal mode):
; the right operand must be the next size above the left's, a word and a doubleword or (under
; .386) a doubleword and a quadword (size code 4); an operand with no size takes it from the
; other. A left that is not a word or doubleword is error 16h, a mismatch error 20h; when neither
; has a size, error 8020h under .386, else a word and a doubleword are given. ERROR_WIDER_DEFAULT
; gives the left the segment's word size and the right the next size, then reports AX.
MATCH_WIDER_RIGHT:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@098A1
	call	OPERAND_TYPE_SIZE	;@098A5
	jb	@@2	;@098A8
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@098AA
	cmp	al, 2	;@098AE
	jb	@@5	;@098B0
	cmp	al, 4	;@098B2
	jae	@@5	;@098B4
	inc	al	;@098B6
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@098B8
	push	ax	;@098BC
	call	OPERAND_TYPE_SIZE	;@098BD
	pop	ax	;@098C0
	jb	@@1	;@098C1
	cmp	al, byte ptr es:[bp+OPND_SIZE]	;@098C3
	jne	@@4	;@098C7
@@1:	mov	byte ptr es:[bp+OPND_SIZE], al	;@098C9
	cmp	al, 4	;@098CD
	je	@@3	;@098CF
	ret	;@098D1
@@2:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@098D2
	call	OPERAND_TYPE_SIZE	;@098D6
	jb	@@6	;@098D9
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@098DB
	cmp	al, 3	;@098DF
	jb	@@5	;@098E1
	cmp	al, 5	;@098E3
	jae	@@5	;@098E5
	dec	al	;@098E7
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@098E9
	mov	byte ptr es:[bp+OPND_SIZE], al	;@098ED
	cmp	al, 3	;@098F1
	je	@@3	;@098F3
	ret	;@098F5
@@3:	test	word ptr ds:[MODE_FLAGS], 8	;@098F6
	je	@@5	;@098FC
	ret	;@098FE
@@4:	mov	ax, 20h	;@098FF
	jmp	short ERROR_WIDER_DEFAULT	;@09902
@@5:	mov	ax, 16h	;@09904
	jmp	short ERROR_WIDER_DEFAULT	;@09907
@@6:	test	word ptr ds:[MODE_FLAGS], 8	;@09909
	je	@@7	;@0990F
	mov	ax, 8020h	;@09911
	jmp	short ERROR_WIDER_DEFAULT	;@09914
@@7:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09916
	mov	byte ptr es:[bp+OPND_SIZE], 2	;@0991A
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0991F
	mov	byte ptr es:[bp+OPND_SIZE], 3	;@09923
	ret	;@09928
ERROR_WIDER_DEFAULT	label	near
@@8:	push	ax	;@09929
	call	SEGMENT_WORD_SIZE	;@0992A
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0992D
	mov	byte ptr es:[bp+OPND_SIZE], al	;@09931
	inc	al	;@09935
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09937
	mov	byte ptr es:[bp+OPND_SIZE], al	;@0993B
	pop	ax	;@0993F
	jmp	ERROR_REPORT_AX	;@09940

; MATCH_WORD_SIZES_2: the two operands must share one size, a word or (under .386) a doubleword;
; one without a size takes the other's.
MATCH_WORD_SIZES_2:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09943
	call	OPERAND_TYPE_SIZE	;@09947
	jb	@@2	;@0994A
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@0994C
	cmp	al, 2	;@09950
	jb	@@5	;@09952
	cmp	al, 4	;@09954
	jae	@@5	;@09956
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09958
	push	ax	;@0995C
	call	OPERAND_TYPE_SIZE	;@0995D
	pop	ax	;@09960
	jb	@@1	;@09961
	cmp	al, byte ptr es:[bp+OPND_SIZE]	;@09963
	jne	@@4	;@09967
@@1:	mov	byte ptr es:[bp+OPND_SIZE], al	;@09969
	cmp	al, 3	;@0996D
	je	@@3	;@0996F
	ret	;@09971
@@2:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09972
	call	OPERAND_TYPE_SIZE	;@09976
	jb	@@6	;@09979
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@0997B
	cmp	al, 2	;@0997F
	jb	@@5	;@09981
	cmp	al, 4	;@09983
	jae	@@5	;@09985
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09987
	jmp	@@1	;@0998B
@@3:	test	word ptr ds:[MODE_FLAGS], 8	;@0998D
	je	@@5	;@09993
	ret	;@09995
@@4:	mov	ax, 20h	;@09996
	jmp	ERROR_SIZES_DEFAULT	;@09999
@@5:	mov	ax, 16h	;@0999C
	jmp	ERROR_SIZES_DEFAULT	;@0999F
@@6:	test	word ptr ds:[MODE_FLAGS], 8	;@099A2
	je	@@7	;@099A8
	mov	ax, 8020h	;@099AA
	jmp	ERROR_SIZES_DEFAULT	;@099AD
@@7:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@099B0
	mov	byte ptr es:[bp+OPND_SIZE], 2	;@099B4
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@099B9
	mov	byte ptr es:[bp+OPND_SIZE], 2	;@099BD
	ret	;@099C2
MATCH_WIDER_RIGHT_2:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@099C3
	call	OPERAND_TYPE_SIZE	;@099C7
	jb	@@3	;@099CA
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@099CC
	cmp	al, 2	;@099D0
	jb	@@7	;@099D2
	cmp	al, 4	;@099D4
	jae	@@7	;@099D6
	inc	al	;@099D8
	cmp	al, 4	;@099DA
	jne	@@1	;@099DC
	inc	al	;@099DE
@@1:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@099E0
	push	ax	;@099E4
	call	OPERAND_TYPE_SIZE	;@099E5
	pop	ax	;@099E8
	jb	@@2	;@099E9
	cmp	al, byte ptr es:[bp+OPND_SIZE]	;@099EB
	jne	@@5	;@099EF
@@2:	mov	byte ptr es:[bp+OPND_SIZE], al	;@099F1
	cmp	al, 5	;@099F5
	je	@@8	;@099F7
	ret	;@099F9
@@3:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@099FA
	call	OPERAND_TYPE_SIZE	;@099FE
	jb	@@6	;@09A01
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@09A03
	cmp	al, 3	;@09A07
	jb	@@7	;@09A09
	cmp	al, 6	;@09A0B
	jae	@@7	;@09A0D
	cmp	al, 4	;@09A0F
	je	@@7	;@09A11
	jb	@@4	;@09A13
	dec	al	;@09A15
@@4:	dec	al	;@09A17
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09A19
	mov	byte ptr es:[bp+OPND_SIZE], al	;@09A1D
	cmp	al, 3	;@09A21
	je	@@8	;@09A23
	ret	;@09A25
@@5:	mov	ax, 41h	;@09A26
	jmp	short @@10	;@09A29
@@6:	test	word ptr ds:[MODE_FLAGS], 8	;@09A2B
	je	@@9	;@09A31
	mov	ax, 8020h	;@09A33
	jmp	short @@10	;@09A36
@@7:	mov	ax, 16h	;@09A38
	jmp	short @@10	;@09A3B
@@8:	test	word ptr ds:[MODE_FLAGS], 8	;@09A3D
	je	@@7	;@09A43
	ret	;@09A45
@@9:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09A46
	mov	byte ptr es:[bp+OPND_SIZE], 2	;@09A4A
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09A4F
	mov	byte ptr es:[bp+OPND_SIZE], 3	;@09A53
	ret	;@09A58
@@10:	push	ax	;@09A59
	call	SEGMENT_WORD_SIZE	;@09A5A
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09A5D
	mov	byte ptr es:[bp+OPND_SIZE], al	;@09A61
	inc	al	;@09A65
	cmp	al, 4	;@09A67
	jne	@@11	;@09A69
	inc	al	;@09A6B
@@11:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09A6D
	mov	byte ptr es:[bp+OPND_SIZE], al	;@09A71
	pop	ax	;@09A75
	jmp	ERROR_REPORT_AX	;@09A76

; SAME_SIZE_IF_KNOWN: when both operands have sizes they must agree (error 41h); an operand with
; no size is given the other's; error 16h when the left operand's size, or the right's when the
; left has none, is above a doubleword (both sizes cleared on either error).
SAME_SIZE_IF_KNOWN:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09A79
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@09A7D
	cmp	al, 0	;@09A81
	je	@@1	;@09A83
	cmp	al, 4	;@09A85
	jae	@@3	;@09A87
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09A89
	cmp	byte ptr es:[bp+OPND_SIZE], 0	;@09A8D
	je	@@2	;@09A92
	cmp	al, byte ptr es:[bp+OPND_SIZE]	;@09A94
	jne	@@4	;@09A98
	ret	;@09A9A
@@1:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09A9B
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@09A9F
	cmp	al, 4	;@09AA3
	jae	@@3	;@09AA5
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09AA7
@@2:	mov	byte ptr es:[bp+OPND_SIZE], al	;@09AAB
	ret	;@09AAF
@@3:	mov	ax, 16h	;@09AB0
	jmp	short ERROR_CLEAR_SIZES	;@09AB3
@@4:	mov	ax, 41h	;@09AB5
; ERROR_CLEAR_SIZES: both operands' sizes cleared, then the error AX reported.
ERROR_CLEAR_SIZES:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09AB8
	mov	byte ptr es:[bp+OPND_SIZE], 0	;@09ABC
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09AC1
	mov	byte ptr es:[bp+OPND_SIZE], 0	;@09AC5
	jmp	ERROR_REPORT_AX	;@09ACA

; MOVE_EXTEND_SIZES, IMUL_SIZES: MOVSX/MOVZX's and three-operand IMUL's operand sizes checked.
MOVE_EXTEND_SIZES:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09ACD
	call	OPERAND_TYPE_SIZE	;@09AD1
	jb	@@2	;@09AD4
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@09AD6
	cmp	al, 2	;@09ADA
	jb	@@4	;@09ADC
	cmp	al, 4	;@09ADE
	jae	@@4	;@09AE0
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09AE2
	push	ax	;@09AE6
	call	OPERAND_TYPE_SIZE	;@09AE7
	pop	ax	;@09AEA
	jb	@@3	;@09AEB
	mov	ah, byte ptr es:[bp+OPND_SIZE]	;@09AED
	cmp	ah, 1	;@09AF1
	je	@@1	;@09AF4
	cmp	ah, 2	;@09AF6
	jne	@@4	;@09AF9
	cmp	al, 3	;@09AFB
	jne	@@5	;@09AFD
@@1:	ret	;@09AFF
@@2:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09B00
	call	OPERAND_TYPE_SIZE	;@09B04
	jb	@@6	;@09B07
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@09B09
	cmp	al, 3	;@09B0D
	jae	@@4	;@09B0F
	cmp	al, 1	;@09B11
	je	@@6	;@09B13
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09B15
	mov	byte ptr es:[bp+OPND_SIZE], 3	;@09B19
	ret	;@09B1E
@@3:	cmp	al, 3	;@09B1F
	je	@@7	;@09B21
	mov	byte ptr es:[bp+OPND_SIZE], 1	;@09B23
	ret	;@09B28
@@4:	mov	ax, 16h	;@09B29
	jmp	ERROR_CLEAR_SIZES	;@09B2C
@@5:	mov	ax, 41h	;@09B2E
	jmp	ERROR_CLEAR_SIZES	;@09B31
@@6:	call	SEGMENT_WORD_SIZE	;@09B33
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09B36
	mov	byte ptr es:[bp+OPND_SIZE], al	;@09B3A
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09B3E
@@7:	mov	byte ptr es:[bp+OPND_SIZE], 1	;@09B42
	mov	ax, 8020h	;@09B47
	jmp	ERROR_REPORT_AX	;@09B4A
IMUL_SIZES:	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09B4D
	call	OPERAND_TYPE_SIZE	;@09B51
	jb	@@6	;@09B54
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@09B56
	cmp	al, 2	;@09B5A
	jb	@@3	;@09B5C
	cmp	al, 4	;@09B5E
	jae	@@3	;@09B60
	les	bp, dword ptr ds:[MIDDLE_OPERAND]	;@09B62
	push	ax	;@09B66
	call	OPERAND_TYPE_SIZE	;@09B67
	pop	ax	;@09B6A
	jae	@@1	;@09B6B
	mov	byte ptr es:[bp+OPND_SIZE], al	;@09B6D
@@1:	cmp	al, byte ptr es:[bp+OPND_SIZE]	;@09B71
	jne	@@4	;@09B75
@@2:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09B77
	mov	byte ptr es:[bp+OPND_SIZE], al	;@09B7B
	cmp	al, 3	;@09B7F
	je	@@8	;@09B81
	ret	;@09B83
@@3:	mov	ax, 16h	;@09B84
	jmp	short @@10	;@09B87
@@4:	mov	ax, 41h	;@09B89
	jmp	short @@10	;@09B8C
@@5:	test	word ptr ds:[MODE_FLAGS], 8	;@09B8E
	je	@@9	;@09B94
	mov	ax, 8020h	;@09B96
	jmp	short @@10	;@09B99
@@6:	les	bp, dword ptr ds:[MIDDLE_OPERAND]	;@09B9B
	call	OPERAND_TYPE_SIZE	;@09B9F
	jb	@@7	;@09BA2
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@09BA4
	cmp	al, 2	;@09BA8
	jb	@@3	;@09BAA
	cmp	al, 4	;@09BAC
	jae	@@3	;@09BAE
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09BB0
	mov	byte ptr es:[bp+OPND_SIZE], al	;@09BB4
	jmp	@@2	;@09BB8
@@7:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09BBA
	call	OPERAND_TYPE_SIZE	;@09BBE
	jb	@@5	;@09BC1
	mov	al, byte ptr es:[bp+OPND_SIZE]	;@09BC3
	cmp	al, 2	;@09BC7
	jb	@@3	;@09BC9
	cmp	al, 4	;@09BCB
	jae	@@3	;@09BCD
	les	bp, dword ptr ds:[MIDDLE_OPERAND]	;@09BCF
	mov	byte ptr es:[bp+OPND_SIZE], al	;@09BD3
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09BD7
	mov	byte ptr es:[bp+OPND_SIZE], al	;@09BDB
@@8:	test	word ptr ds:[MODE_FLAGS], 8	;@09BDF
	je	@@3	;@09BE5
	ret	;@09BE7
@@9:	call	SEGMENT_WORD_SIZE	;@09BE8
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09BEB
	mov	byte ptr es:[bp+OPND_SIZE], al	;@09BEF
	les	bp, dword ptr ds:[MIDDLE_OPERAND]	;@09BF3
	mov	byte ptr es:[bp+OPND_SIZE], al	;@09BF7
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09BFB
	mov	byte ptr es:[bp+OPND_SIZE], al	;@09BFF
	ret	;@09C03
@@10:	push	ax	;@09C04
	call	SEGMENT_WORD_SIZE	;@09C05
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@09C08
	mov	byte ptr es:[bp+OPND_SIZE], al	;@09C0C
	les	bp, dword ptr ds:[MIDDLE_OPERAND]	;@09C10
	mov	byte ptr es:[bp+OPND_SIZE], al	;@09C14
	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@09C18
	mov	byte ptr es:[bp+OPND_SIZE], al	;@09C1C
	pop	ax	;@09C20
	jmp	ERROR_REPORT_AX	;@09C21

; ERROR_IMMEDIATE: "Illegal immediate" (18h) unless the operand ES:BP is a memory operand
; (OPND_FLAGS 80h); the operand is then marked as memory (80h set), so the error is given once.
ERROR_IMMEDIATE:	test	byte ptr es:[bp+OPND_FLAGS], 80h	;@09C24
	je	@@1	;@09C29
	ret	;@09C2B
@@1:	or	byte ptr es:[bp+OPND_FLAGS], 80h	;@09C2C
	mov	ax, 18h	;@09C31
	jmp	ERROR_REPORT_AX	;@09C34

; NEED_REG_OR_MEMORY: a register or memory operand: a memory operand (OPND_FLAGS 80h) passes; a
; register (40h without 80h) is checked by NEED_REGISTER, into which it falls; anything else is
; "Illegal immediate" (ERROR_IMMEDIATE, which marks it memory).
NEED_REG_OR_MEMORY:	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@09C37
	and	al, 0C0h	;@09C3B
	xor	al, 40h	;@09C3D
	jne	ERROR_IMMEDIATE	;@09C3F

; NEED_REGISTER: the operand ES:BP must be a plain register (OPND_FLAGS exactly 40h, with no
; constant part): else, in turn, "Illegal memory reference" (1Eh, the memory flag 80h cleared),
; "Illegal register multiplier" (1Dh, OPND_SCALE reset to 1), "Need register in expression" (3Dh,
; no base register), "Too many registers in expression" (1Ch, OPND_INDEX dropped) and "Illegal use
; of constant" (23h, for OPND_FLAGS bits 0 or 2 or a nonzero value; the value, number name,
; relocation, segment and frame cleared). Callers use it on an operand that must be a register,
; most often the one for the ModR/M reg field (REGISTER_FIELD_SHIFTED follows). (formerly
; CHECK_ADDRESSING).
NEED_REGISTER:	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@09C41
	xor	al, 40h	;@09C45
	jne	@@1	;@09C47
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@09C49
	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@09C4D
	jne	@@6	;@09C51
	ret	;@09C53
@@1:	test	byte ptr es:[bp+OPND_FLAGS], 80h	;@09C54
	je	@@2	;@09C59
	mov	ax, 1Eh	;@09C5B
	call	ERROR_REPORT_AX	;@09C5E
	and	byte ptr es:[bp+OPND_FLAGS], 7Fh	;@09C61
@@2:	test	byte ptr es:[bp+OPND_FLAGS], 20h	;@09C66
	je	@@3	;@09C6B
	mov	ax, 1Dh	;@09C6D
	call	ERROR_REPORT_AX	;@09C70
	mov	word ptr es:[bp+OPND_SCALE], 1	;@09C73
	and	byte ptr es:[bp+OPND_FLAGS], 0DFh	;@09C79
@@3:	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@09C7E
	jne	@@4	;@09C83
	mov	ax, 3Dh	;@09C85
	call	ERROR_REPORT_AX	;@09C88
@@4:	test	byte ptr es:[bp+OPND_FLAGS], 10h	;@09C8B
	je	@@5	;@09C90
	mov	ax, 1Ch	;@09C92
	call	ERROR_REPORT_AX	;@09C95
	mov	word ptr es:[bp+OPND_INDEX], 0	;@09C98
	and	byte ptr es:[bp+OPND_FLAGS], 0EFh	;@09C9E
@@5:	test	byte ptr es:[bp+OPND_FLAGS], 5	;@09CA3
	jne	@@6	;@09CA8
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@09CAA
	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@09CAE
	je	@@7	;@09CB2
@@6:	mov	ax, 23h	;@09CB4
	call	ERROR_REPORT_AX	;@09CB7
	and	byte ptr es:[bp+OPND_FLAGS], 0F8h	;@09CBA
	xor	ax, ax	;@09CBF
	mov	word ptr es:[bp+OPND_NUMBER_NAME], ax	;@09CC1
	mov	word ptr es:[bp+OPND_VALUE], ax	;@09CC5
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@09CC9
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al	;@09CCD
	mov	byte ptr es:[bp+OPND_RELOC], al	;@09CD1
	mov	word ptr es:[bp+OPND_SEGMENT], ax	;@09CD5
	mov	word ptr es:[bp+OPND_FRAME], ax	;@09CD9
@@7:	ret	;@09CDD

; CHECK_NO_REGISTERS, ERROR_REGISTERS_IN_VALUE, CHECK_NO_REGISTERS_2: an operand that must be a
; value cannot hold registers: "Illegal memory reference", "Illegal use of register".
CHECK_NO_REGISTERS:	test	byte ptr es:[bp+OPND_FLAGS], 0F8h	;@09CDE
	jne	ERROR_REGISTERS_IN_VALUE	;@09CE3
	ret	;@09CE5
ERROR_REGISTERS_IN_VALUE:	test	byte ptr es:[bp+OPND_FLAGS], 80h	;@09CE6
	je	@@1	;@09CEB
	and	byte ptr es:[bp+OPND_FLAGS], 7Fh	;@09CED
	mov	ax, 1Eh	;@09CF2
	call	ERROR_REPORT_AX	;@09CF5
@@1:	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@09CF8
	je	@@2	;@09CFD
	mov	ax, 19h	;@09CFF
	call	ERROR_REPORT_AX	;@09D02
	and	byte ptr es:[bp+OPND_FLAGS], 8Fh	;@09D05
	xor	ax, ax	;@09D0A
	mov	word ptr es:[bp+OPND_BASE], ax	;@09D0C
	mov	word ptr es:[bp+OPND_INDEX], ax	;@09D10
	mov	word ptr es:[bp+OPND_SCALE], 1	;@09D14
@@2:	ret	;@09D1A

; FAR16_OFFSET_VALUE: the offset of a 16-bit far address (DATA_ITEM_DD and EMIT_FAR_DIRECT, before
; EMIT_FAR_16): registers are errors (ERROR_REGISTERS_IN_VALUE); the value must fit 16 bits,
; signed or unsigned (OPND_VALUE_HIGH the sign of OPND_VALUE_TOP), else "Constant too large"
; (3Fh), the value cleared. Its relocation is kept. (formerly SIGNED_WORD_VALUE).
FAR16_OFFSET_VALUE:	test	byte ptr es:[bp+OPND_FLAGS], 0F8h	;@09D1B
	jne	@@2	;@09D20
@@1:	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]	;@09D22
	cbw	;@09D26
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@09D27
	jne	@@3	;@09D2B
	ret	;@09D2D
@@2:	call	ERROR_REGISTERS_IN_VALUE	;@09D2E
	jmp	@@1	;@09D31
@@3:	mov	ax, 3Fh	;@09D33
	jmp	VALUE_ERROR_AX	;@09D36

; WORD_ADDRESS_VALUE, DWORD_ADDRESS_VALUE: the address value of a DW item, or of a DD item given
; as a 32-bit offset (DATA_ITEM_DD under 32-bit addressing): registers are errors
; (ERROR_REGISTERS_IN_VALUE); an OPND_RELOC kind 3 becomes kind 1 (an offset) and a kind 2 loses
; its fixup; WORD_ADDRESS_VALUE then requires the value to fit 16 bits (OPND_VALUE_HIGH the sign
; of OPND_VALUE_TOP), else "Constant too large", the value cleared.
WORD_ADDRESS_VALUE:	test	byte ptr es:[bp+OPND_FLAGS], 0F8h	;@09D39
	jne	@@4	;@09D3E
@@1:	mov	al, byte ptr es:[bp+OPND_RELOC]	;@09D40
	and	al, 7	;@09D44
	je	@@3	;@09D46
	cmp	al, 2	;@09D48
	je	@@2	;@09D4A
	cmp	al, 3	;@09D4C
	jne	@@3	;@09D4E
	sub	byte ptr es:[bp+OPND_RELOC], 2	;@09D50
	jmp	short @@3	;@09D55
@@2:	and	byte ptr es:[bp+OPND_FLAGS], 0FBh	;@09D57
	xor	ax, ax	;@09D5C
	mov	byte ptr es:[bp+OPND_RELOC], al	;@09D5E
	mov	word ptr es:[bp+OPND_SEGMENT], ax	;@09D62
	mov	word ptr es:[bp+OPND_FRAME], ax	;@09D66
@@3:	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]	;@09D6A
	cbw	;@09D6E
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@09D6F
	jne	@@5	;@09D73
	ret	;@09D75
@@4:	call	ERROR_REGISTERS_IN_VALUE	;@09D76
	jmp	@@1	;@09D79
@@5:	mov	ax, 3Fh	;@09D7B
	jmp	VALUE_ERROR_AX	;@09D7E
DWORD_ADDRESS_VALUE:	test	byte ptr es:[bp+OPND_FLAGS], 0F8h	;@09D81
	jne	@@4	;@09D86
@@1:	mov	al, byte ptr es:[bp+OPND_RELOC]	;@09D88
	and	al, 7	;@09D8C
	je	@@2	;@09D8E
	cmp	al, 2	;@09D90
	je	@@3	;@09D92
	cmp	al, 3	;@09D94
	jne	@@2	;@09D96
	sub	byte ptr es:[bp+OPND_RELOC], 2	;@09D98
@@2:	ret	;@09D9D
@@3:	and	byte ptr es:[bp+OPND_FLAGS], 0FBh	;@09D9E
	xor	ax, ax	;@09DA3
	mov	byte ptr es:[bp+OPND_RELOC], al	;@09DA5
	mov	word ptr es:[bp+OPND_SEGMENT], ax	;@09DA9
	mov	word ptr es:[bp+OPND_FRAME], ax	;@09DAD
	ret	;@09DB1
@@4:	call	ERROR_REGISTERS_IN_VALUE	;@09DB2
	jmp	@@1	;@09DB5

; NEED_ABSOLUTE: a value with no registers that is not relocatable: else "Relative quantity
; illegal".
NEED_ABSOLUTE:	test	byte ptr es:[bp+OPND_FLAGS], 0F8h	;@09DB7
	jne	@@2	;@09DBC
@@1:	test	byte ptr es:[bp+OPND_FLAGS], 4	;@09DBE
	jne	@@3	;@09DC3
	ret	;@09DC5
@@2:	call	ERROR_REGISTERS_IN_VALUE	;@09DC6
	jmp	@@1	;@09DC9
@@3:	mov	ax, 6Eh	;@09DCB
	call	ERROR_REPORT_AX	;@09DCE
	jmp	short CLEAR_RELOCATION	;@09DD1

; VALUE_BY_SIZE: the operand ES:BP's constant checked by its size: WORD_VALUE for a word,
; BYTE_VALUE for a byte; any other size (a doubleword) gets no range check, only
; CHECK_NO_REGISTERS_2, into which it falls.
VALUE_BY_SIZE:	mov	al, byte ptr es:[bp+OPND_SIZE]	;@09DD3
	cmp	al, 2	;@09DD7
	je	WORD_VALUE	;@09DD9
	cmp	al, 1	;@09DDB
	je	BYTE_VALUE	;@09DDD
; CHECK_NO_REGISTERS_2: a value operand holds no registers: else "Illegal memory reference" or
; "Illegal use of register" (ERROR_REGISTERS_IN_VALUE) and the register parts dropped; then, falling
; into RELOC_TO_OFFSET, an OPND_RELOC kind 3 becomes kind 1 and a kind 2 loses its fixup.
CHECK_NO_REGISTERS_2:	test	byte ptr es:[bp+OPND_FLAGS], 0F8h	;@09DDF
	jne	ERROR_REGISTERS_CLEAR	;@09DE4
; RELOC_TO_OFFSET: a value's relocation reduced to what a value keeps: the operand ES:BP's
; OPND_RELOC kind 3 (as TERM_LOCATION makes) becomes kind 1 (as OFFSET makes), a kind 2 loses its
; fixup (CLEAR_RELOCATION), other kinds are kept; the register parts are not touched here. (formerly
; CLEAR_REGISTER_PARTS).
RELOC_TO_OFFSET:	mov	al, byte ptr es:[bp+OPND_RELOC]	;@09DE6
	and	al, 7	;@09DEA
	je	CLEAR_RELOCATION_RET	;@09DEC
	cmp	al, 2	;@09DEE
	je	CLEAR_RELOCATION	;@09DF0
	cmp	al, 3	;@09DF2
	jne	CLEAR_RELOCATION_RET	;@09DF4
	sub	byte ptr es:[bp+OPND_RELOC], 2	;@09DF6
	jmp	short CLEAR_RELOCATION_RET	;@09DFB
; CLEAR_RELOCATION: the operand ES:BP loses its fixup (+4 bit 4, +1, the segment and
; frame at +1Ah, +18h cleared).
CLEAR_RELOCATION:	and	byte ptr es:[bp+OPND_FLAGS], 0FBh	;@09DFD
	xor	ax, ax	;@09E02
	mov	byte ptr es:[bp+OPND_RELOC], al	;@09E04
	mov	word ptr es:[bp+OPND_SEGMENT], ax	;@09E08
	mov	word ptr es:[bp+OPND_FRAME], ax	;@09E0C
; CLEAR_RELOCATION_RET: return: the RET that ends CLEAR_RELOCATION, a jump target for
; RELOC_TO_OFFSET. (formerly CHECK_ADDRESSING_RET).
CLEAR_RELOCATION_RET:	ret	;@09E10
; ERROR_REGISTERS_CLEAR: ERROR_REGISTERS_IN_VALUE ("Illegal memory reference", 1Eh, for a memory
; reference; "Illegal use of register", 19h, for a register, whose parts are dropped), then
; RELOC_TO_OFFSET.
ERROR_REGISTERS_CLEAR:	call	ERROR_REGISTERS_IN_VALUE	;@09E11
	jmp	RELOC_TO_OFFSET	;@09E14
WORD_VALUE:	call	CHECK_NO_REGISTERS_2	;@09E16
	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@09E19
	jne	@@1	;@09E1E
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]	;@09E20
	cbw	;@09E24
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@09E25
	jne	ERROR_TOO_LARGE	;@09E29
@@1:	ret	;@09E2B
BYTE_VALUE:	call	CHECK_NO_REGISTERS_2	;@09E2C
	mov	al, byte ptr es:[bp+OPND_RELOC]	;@09E2F
	and	al, 7	;@09E33
	je	@@2	;@09E35
	cmp	al, 4	;@09E37
	je	@@1	;@09E39
	cmp	al, 1	;@09E3B
	jne	@@2	;@09E3D
	sub	byte ptr es:[bp+OPND_RELOC], 0FCh	;@09E3F
	jmp	short @@2	;@09E44
@@1:	mov	ax, 71h	;@09E46
	call	ERROR_REPORT_AX_CLEAR	;@09E49
@@2:	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@09E4C
	jne	ERROR_TOO_LARGE_RET	;@09E51
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]	;@09E53
	cbw	;@09E57
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@09E58
	jne	ERROR_TOO_LARGE	;@09E5C
	cmp	al, byte ptr es:[bp+OPND_VALUE+1h]	;@09E5E
	je	ERROR_TOO_LARGE_RET	;@09E62
; ERROR_TOO_LARGE: "Constant too large" (3Fh), the value cleared (VALUE_ERROR).
ERROR_TOO_LARGE:	mov	ax, 3Fh	;@09E64
	jmp	VALUE_ERROR_AX	;@09E67
; ERROR_TOO_LARGE_RET: the return shared by BYTE_VALUE's paths (the value fits, or is a forward reference).
ERROR_TOO_LARGE_RET:	ret	;@09E6A

; ESC_OPCODE_VALUE: ESC's first operand: a constant (not relative) that fits the opcode field.
ESC_OPCODE_VALUE:	call	CHECK_NO_REGISTERS_2	;@09E6B
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@09E6E
	je	@@1	;@09E73
	mov	ax, 6Eh	;@09E75
	call	ERROR_REPORT_AX_CLEAR	;@09E78
@@1:	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@09E7B
	jne	@@3	;@09E80
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]	;@09E82
	cbw	;@09E86
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@09E87
	jne	@@2	;@09E8B
	cmp	al, byte ptr es:[bp+OPND_VALUE+1]	;@09E8D
	jne	@@2	;@09E91
	xor	al, byte ptr es:[bp+OPND_VALUE]	;@09E93
	and	al, 0C0h	;@09E97
	je	@@3	;@09E99
@@2:	mov	ax, 3Fh	;@09E9B
	jmp	VALUE_ERROR_AX	;@09E9E
@@3:	ret	;@09EA1

; FPU_REGISTER_NUMBER: an ST(i) operand's number (0-7).
FPU_REGISTER_NUMBER:	call	CHECK_NO_REGISTERS_2	;@09EA2
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@09EA5
	je	@@1	;@09EAA
	mov	ax, 6Eh	;@09EAC
	call	ERROR_REPORT_AX_CLEAR	;@09EAF
@@1:	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@09EB2
	jne	@@3	;@09EB7
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]	;@09EB9
	cbw	;@09EBD
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@09EBE
	jne	@@2	;@09EC2
	cmp	al, byte ptr es:[bp+OPND_VALUE+1]	;@09EC4
	jne	@@2	;@09EC8
	xor	al, byte ptr es:[bp+OPND_VALUE]	;@09ECA
	and	al, 0F8h	;@09ECE
	je	@@3	;@09ED0
@@2:	mov	ax, 3Fh	;@09ED2
	jmp	VALUE_ERROR_AX	;@09ED5
@@3:	ret	;@09ED8

; JUMP_DISP_8, JUMP_DISP_16, JUMP_DISP_32: a relative jump's displacement to the target: checked to fit
; a byte, made for a 16-bit or a 32-bit field (CS assumed to the target's segment).
JUMP_DISP_8:	call	CHECK_NO_REGISTERS	;@09ED9
	mov	al, byte ptr es:[bp+OPND_RELOC]	;@09EDC
	and	al, 7	;@09EE0
	je	@@1	;@09EE2
	mov	byte ptr es:[bp+OPND_RELOC], 0Dh	;@09EE4
	call	CHECK_CS_ASSUME	;@09EE9
	call	OPERAND_FRAME	;@09EEC
	test	byte ptr es:[bp+OPND_RELOC], 8	;@09EEF
	jne	@@4	;@09EF4
@@1:	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@09EF6
	jne	@@2	;@09EFB
	mov	al, byte ptr es:[bp+OPND_VALUE]	;@09EFD
	cbw	;@09F01
	cwd	;@09F02
	cmp	ah, byte ptr es:[bp+OPND_VALUE+1h]	;@09F03
	jne	@@3	;@09F07
	cmp	dx, word ptr es:[bp+OPND_VALUE_HIGH]	;@09F09
	jne	@@3	;@09F0D
	xor	ah, byte ptr es:[bp+OPND_VALUE_TOP]	;@09F0F
	jne	@@3	;@09F13
@@2:	ret	;@09F15
@@3:	mov	ax, 7Fh	;@09F16
	jmp	ERROR_JUMP_OUT_OF_RANGE	;@09F19
@@4:	call	PLUS_LOCATION	;@09F1C
	xor	ax, ax	;@09F1F
	add	word ptr es:[bp+OPND_VALUE], 2	;@09F21
	adc	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@09F26
	adc	byte ptr es:[bp+OPND_VALUE_TOP], al	;@09F2A
	cmp	word ptr es:[bp+OPND_SYMBOL], ax	;@09F2E
	jne	@@2	;@09F32
	cmp	byte ptr es:[bp+OPND_VALUE+1h], al	;@09F34
	jne	@@5	;@09F38
	cmp	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@09F3A
	jne	@@5	;@09F3E
	cmp	byte ptr es:[bp+OPND_VALUE_TOP], al	;@09F40
	jne	@@5	;@09F44
	ret	;@09F46
@@5:	mov	ax, 33h	;@09F47
	jmp	ERROR_REPORT_AX	;@09F4A
JUMP_DISP_16:	call	CHECK_NO_REGISTERS	;@09F4D
	mov	al, byte ptr es:[bp+OPND_RELOC]	;@09F50
	and	al, 7	;@09F54
	je	@@1	;@09F56
	and	byte ptr es:[bp+OPND_RELOC], 0F8h	;@09F58
	or	byte ptr es:[bp+OPND_RELOC], 9	;@09F5D
	call	CHECK_CS_ASSUME	;@09F62
	call	OPERAND_FRAME	;@09F65
	test	byte ptr es:[bp+OPND_RELOC], 8	;@09F68
	jne	@@4	;@09F6D
@@1:	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@09F6F
	jne	@@2	;@09F74
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]	;@09F76
	cbw	;@09F7A
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@09F7B
	jne	@@3	;@09F7F
@@2:	ret	;@09F81
@@3:	mov	ax, 7FFFh	;@09F82
	jmp	ERROR_JUMP_OUT_OF_RANGE	;@09F85
@@4:	call	PLUS_LOCATION	;@09F88
	xor	ax, ax	;@09F8B
	add	word ptr es:[bp+OPND_VALUE], 3	;@09F8D
	adc	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@09F92
	adc	byte ptr es:[bp+OPND_VALUE_TOP], al	;@09F96
	cmp	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@09F9A
	jne	@@5	;@09F9E
	cmp	byte ptr es:[bp+OPND_VALUE_TOP], al	;@09FA0
	jne	@@5	;@09FA4
	ret	;@09FA6
@@5:	mov	ax, 33h	;@09FA7
	jmp	ERROR_REPORT_AX	;@09FAA
; JUMP_DISP_32: a relative jump's 32-bit displacement: a relocatable target is made a self-relative
; fixup (OPND_RELOC kind 1 with bit 3 set; CHECK_CS_ASSUME, OPERAND_FRAME), and when the fixup stays
; (OPND_RELOC bit 3 still set) the location counter plus 5 is added back to the value; otherwise the
; value is left as it is. There is no range check.
JUMP_DISP_32:	call	CHECK_NO_REGISTERS	;@09FAD
	mov	al, byte ptr es:[bp+OPND_RELOC]	;@09FB0
	and	al, 7	;@09FB4
	je	@@1	;@09FB6
	and	byte ptr es:[bp+OPND_RELOC], 0F8h	;@09FB8
	or	byte ptr es:[bp+OPND_RELOC], 9	;@09FBD
	call	CHECK_CS_ASSUME	;@09FC2
	call	OPERAND_FRAME	;@09FC5
	test	byte ptr es:[bp+OPND_RELOC], 8	;@09FC8
	je	@@1	;@09FCD
	call	PLUS_LOCATION	;@09FCF
	add	word ptr es:[bp+OPND_VALUE], 5	;@09FD2
	adc	word ptr es:[bp+OPND_VALUE_HIGH], 0	;@09FD7
	adc	byte ptr es:[bp+OPND_VALUE_TOP], 0	;@09FDC
@@1:	ret	;@09FE1

; CHECK_CS_ASSUME: a code target's frame from CS's ASSUME: the operand ES:BP's OPND_FRAME becomes
; the segment CS is assumed to (no comparison with the target's own segment is made here); when CS's
; value is an undefined symbol it becomes the operand's OPND_SYMBOL (NOTE_UNDEFINED), and when CS is
; assumed to nothing relocatable it is "CS not correctly assumed" (54h); in both cases the operand's
; relocation is dropped.
CHECK_CS_ASSUME:	push	cx	;@09FE2
	push	es	;@09FE3
	push	bp	;@09FE4
	mov	ax, word ptr ds:[REGISTER_SYMBOLS+78]	;@09FE5
	call	far ptr HANDLE_ADDRESS	;@09FE8
	call	SYMBOL_CURRENT_VALUE	;@09FED
	call	far ptr HANDLE_ADDRESS	;@09FF0
	mov	bx, word ptr es:[bp+OPND_SYMBOL]	;@09FF5
	and	bx, bx	;@09FF9
	je	@@1	;@09FFB
	pop	bp	;@09FFD
	pop	es	;@09FFE
	mov	word ptr es:[bp+OPND_SYMBOL], bx	;@09FFF
	call	NOTE_UNDEFINED	;@0A003
	pop	cx	;@0A006
	jmp	short @@3	;@0A007
@@1:	test	byte ptr es:[bp+OPND_FLAGS], 4	;@0A009
	je	@@2	;@0A00E
	mov	ax, word ptr es:[bp+OPND_SEGMENT]	;@0A010
	pop	bp	;@0A014
	pop	es	;@0A015
	pop	cx	;@0A016
	mov	word ptr es:[bp+OPND_FRAME], ax	;@0A017
	ret	;@0A01B
@@2:	pop	bp	;@0A01C
	pop	es	;@0A01D
	mov	cx, 54h	;@0A01E
	call	ERROR_REPORT	;@0A021
	pop	cx	;@0A024
@@3:	and	byte ptr es:[bp+OPND_FLAGS], 0FBh	;@0A025
	xor	ax, ax	;@0A02A
	mov	word ptr es:[bp+OPND_FRAME], ax	;@0A02C
	mov	word ptr es:[bp+OPND_SEGMENT], ax	;@0A030
	mov	byte ptr es:[bp+OPND_RELOC], al	;@0A034
	ret	;@0A038

; OPERAND_TYPE_SIZE: an operand with no size takes its pending PTR size and type (OPND_PTR_SIZE
; without 80h, OPND_PTR_TYPE, when OPND_STATE bit 6 is set, which is cleared; not with MODE_FLAGS
; 1000h); carry when it still has none.
OPERAND_TYPE_SIZE:	cmp	byte ptr es:[bp+OPND_SIZE], 0	;@0A039
	jne	@@2	;@0A03E
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0A040
	jne	@@1	;@0A046
	test	byte ptr es:[bp+OPND_STATE], 40h	;@0A048
	je	@@1	;@0A04D
	and	byte ptr es:[bp+OPND_STATE], 0BFh	;@0A04F
	mov	al, byte ptr es:[bp+OPND_PTR_SIZE]	;@0A054
	and	al, 7Fh	;@0A058
	mov	byte ptr es:[bp+OPND_SIZE], al	;@0A05A
	mov	ax, word ptr es:[bp+OPND_PTR_TYPE]	;@0A05E
	mov	word ptr es:[bp+OPND_TYPE], ax	;@0A062
	jne	@@2	;@0A066
@@1:	stc	;@0A068
@@2:	ret	;@0A069

; CONSTANT_SIZE: an operand's size, carry when it has none: its own or PTR size
; (OPERAND_TYPE_SIZE), else, outside Ideal mode, for a constant with no register and no undefined
; symbol, one from its value: a doubleword when it needs 32 bits; outside .386 a word when it
; needs 16 bits, and a byte only for a relocatable of OPND_RELOC kind 5 or 6. A value that fits a
; byte otherwise, or (under .386) fits 16 bits, gets no size.
CONSTANT_SIZE:	call	OPERAND_TYPE_SIZE	;@0A06A
	jae	@@2	;@0A06D
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0A06F
	jne	@@3	;@0A075
	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@0A077
	jne	@@3	;@0A07C
	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@0A07E
	jne	@@3	;@0A083
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]	;@0A085
	cbw	;@0A089
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@0A08A
	mov	ah, 3	;@0A08E
	jne	@@1	;@0A090
	test	word ptr ds:[MODE_FLAGS], 8	;@0A092
	jne	@@3	;@0A098
	cmp	al, byte ptr es:[bp+OPND_VALUE+1h]	;@0A09A
	mov	ah, 2	;@0A09E
	jne	@@1	;@0A0A0
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@0A0A2
	je	@@3	;@0A0A7
	mov	ah, 1	;@0A0A9
	mov	al, byte ptr es:[bp+OPND_RELOC]	;@0A0AB
	and	al, 7	;@0A0AF
	cmp	al, 5	;@0A0B1
	je	@@1	;@0A0B3
	cmp	al, 6	;@0A0B5
	jne	@@3	;@0A0B7
@@1:	mov	byte ptr es:[bp+OPND_SIZE], ah	;@0A0B9
@@2:	clc	;@0A0BD
	ret	;@0A0BE
@@3:	stc	;@0A0BF
	ret	;@0A0C0

; MINUS_LOCATION, PLUS_LOCATION: subtract the location counter from the operand's value (or add
; it).
MINUS_LOCATION:	call	CURRENT_LOCATION	;@0A0C1
	sub	word ptr es:[bp+OPND_VALUE], ax	;@0A0C4
	sbb	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@0A0C8
	sbb	byte ptr es:[bp+OPND_VALUE_TOP], 0	;@0A0CC
	ret	;@0A0D1
PLUS_LOCATION:	call	CURRENT_LOCATION	;@0A0D2
	add	word ptr es:[bp+OPND_VALUE], ax	;@0A0D5
	adc	word ptr es:[bp+OPND_VALUE_HIGH], dx	;@0A0D9
	adc	byte ptr es:[bp+OPND_VALUE_TOP], 0	;@0A0DD
	ret	;@0A0E2

; VALUE_EQUALS_AX: carry clear (and zero flag) when the operand ES:BP is the known constant AX: no
; undefined symbol, not relocatable, OPND_VALUE equal to AX; carry otherwise.
VALUE_EQUALS_AX:	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@0A0E3
	jne	@@1	;@0A0E8
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@0A0EA
	jne	@@1	;@0A0EF
	cmp	ax, word ptr es:[bp+OPND_VALUE]	;@0A0F1
	jne	@@1	;@0A0F5
	ret	;@0A0F7
@@1:	stc	;@0A0F8
	ret	;@0A0F9

; IS_DISP8: carry unless the operand is a known constant that fits a sign-extended byte.
IS_DISP8:	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@0A0FA
	jne	RETURN_CARRY	;@0A0FF
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@0A101
	jne	RETURN_CARRY	;@0A106
	mov	al, byte ptr es:[bp+OPND_VALUE]	;@0A108
	cbw	;@0A10C
	cmp	ah, byte ptr es:[bp+OPND_VALUE+1h]	;@0A10D
	jne	RETURN_CARRY	;@0A111
	ret	;@0A113

; IS_SIGNED_BYTE: carry clear (and zero flag) when the operand is a known constant that fits a
; sign-extended byte (under .386 its high word checked too); carry otherwise.
IS_SIGNED_BYTE:	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@0A114
	jne	RETURN_CARRY	;@0A119
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@0A11B
	jne	RETURN_CARRY	;@0A120
	mov	al, byte ptr es:[bp+OPND_VALUE]	;@0A122
	cbw	;@0A126
	cmp	ah, byte ptr es:[bp+OPND_VALUE+1h]	;@0A127
	jne	RETURN_CARRY	;@0A12B
	test	word ptr ds:[MODE_FLAGS], 8	;@0A12D
	jne	@@1	;@0A133
	ret	;@0A135
@@1:	cwd	;@0A136
	cmp	dx, word ptr es:[bp+OPND_VALUE_HIGH]	;@0A137
	jne	RETURN_CARRY	;@0A13B
	ret	;@0A13D
; RETURN_CARRY: carry (and zero flag clear): the operand is not a known signed-byte constant.
RETURN_CARRY:	stc	;@0A13E
	ret	;@0A13F

; JUMP_WITHIN_SEGMENT, SHORT_JUMP_REACHES: JUMP_WITHIN_SEGMENT: no carry when a jump to a far
; label (a JMP or CALL, or a LOOP or conditional jump that JUMPS expands) can be made near: with
; SMART (MODE_FLAGS 20h; ENC_JMP enters past that test when MODE_FLAGS 2000h is clear), a target
; with no undefined symbol whose frame is the segment CS is assumed to (in Ideal mode: whose frame
; and the current segment have one outermost frame symbol); carry otherwise. SHORT_JUMP_REACHES:
; no carry when a two-byte short jump reaches the target: no undefined symbol, a constant or an
; address (OPND_RELOC kind 1 to 3) in the current segment, whose distance from the location
; counter plus 2 fits a signed byte; carry otherwise, for the near form. (formerly
; JUMP_TARGET_HERE).
JUMP_WITHIN_SEGMENT:	test	word ptr ds:[MODE_FLAGS], 20h	;@0A140
	je	@@1	;@0A146
JUMP_WITHIN_SEGMENT_2	label	near	; JUMP_WITHIN_SEGMENT without the MODE_FLAGS 20h test (a routine BX)
	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@0A148
	jne	@@1	;@0A14D
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0A14F
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0A152
	jne	@@2	;@0A158
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@0A15A
	je	@@1	;@0A15F
	push	es	;@0A161
	push	bp	;@0A162
	push	cx	;@0A163
	mov	ax, word ptr ds:[REGISTER_SYMBOLS+78]	;@0A164
	call	far ptr HANDLE_ADDRESS	;@0A167
	call	SYMBOL_CURRENT_VALUE	;@0A16C
	call	far ptr HANDLE_ADDRESS	;@0A16F
	mov	ax, word ptr es:[bp+OPND_SEGMENT]	;@0A174
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@0A178
	pop	cx	;@0A17D
	pop	bp	;@0A17E
	pop	es	;@0A17F
	je	@@1	;@0A180
	mov	dx, ax	;@0A182
	mov	ax, word ptr es:[bp+OPND_FRAME]	;@0A184
	and	ax, ax	;@0A188
	je	@@1	;@0A18A
	cmp	ax, dx	;@0A18C
	jne	@@1	;@0A18E
	ret	;@0A190
@@1:	stc	;@0A191
	ret	;@0A192
@@2:	and	ax, ax	;@0A193
	je	@@1	;@0A195
	mov	dx, ax	;@0A197
	mov	ax, word ptr es:[bp+OPND_FRAME]	;@0A199
	and	ax, ax	;@0A19D
	je	@@1	;@0A19F
	push	es	;@0A1A1
	push	bp	;@0A1A2
	call	far ptr HANDLE_ADDRESS	;@0A1A3
	call	OUTERMOST_SEGMENT	;@0A1A8
	call	SEGMENT_FRAME_SYMBOL	;@0A1AB
	xchg	ax, dx	;@0A1AE
	call	far ptr HANDLE_ADDRESS	;@0A1AF
	call	OUTERMOST_SEGMENT	;@0A1B4
	call	SEGMENT_FRAME_SYMBOL	;@0A1B7
	pop	bp	;@0A1BA
	pop	es	;@0A1BB
	cmp	ax, dx	;@0A1BC
	jne	@@1	;@0A1BE
	ret	;@0A1C0
SHORT_JUMP_REACHES:	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@0A1C1
	jne	@@4	;@0A1C6
	test	byte ptr es:[bp+OPND_FLAGS], 4	;@0A1C8
	je	@@2	;@0A1CD
	mov	al, byte ptr es:[bp+OPND_RELOC]	;@0A1CF
	and	al, 7	;@0A1D3
	cmp	al, 3	;@0A1D5
	je	@@1	;@0A1D7
	cmp	al, 2	;@0A1D9
	je	@@1	;@0A1DB
	cmp	al, 1	;@0A1DD
	jne	@@4	;@0A1DF
@@1:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0A1E1
	cmp	ax, word ptr es:[bp+OPND_SEGMENT]	;@0A1E4
	jne	@@4	;@0A1E8
@@2:	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0A1EA
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@0A1ED
	mov	bx, word ptr es:[bp+OPND_VALUE]	;@0A1F1
	sub	bx, ax	;@0A1F5
	mov	ax, bx	;@0A1F7
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]	;@0A1F9
	sbb	bx, dx	;@0A1FD
	sub	ax, 2	;@0A1FF
	sbb	bx, 0	;@0A202
	and	bx, bx	;@0A205
	je	@@3	;@0A207
	cmp	bx, -1	;@0A209
	jne	@@4	;@0A20C
@@3:	cmp	ah, bl	;@0A20E
	jne	@@4	;@0A210
	xor	bl, al	;@0A212
	and	bl, 80h	;@0A214
	je	@@5	;@0A217
@@4:	stc	;@0A219
@@5:	ret	;@0A21A

; SOURCE_IS_IMMEDIATE: ES:BP = the right operand; carry unless it is an immediate: no carry for an
; operand with no register or memory bits (OPND_FLAGS 0C0h clear) and OPND_SIZE bit 7 clear, with
; the warning "Constant assumed to mean immediate constant" (8080h) when OPND_STATE bit 7 and
; WARNING_FLAGS 8000h are set; no carry also for OPND_SIZE exactly 80h with an undefined symbol when
; the left operand is a memory operand (ES:BP is then the left operand).
SOURCE_IS_IMMEDIATE:	les	bp, dword ptr ds:[RIGHT_OPERAND]	;@0A21B
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@0A21F
	test	al, 0C0h	;@0A223
	jne	@@1	;@0A225
	test	byte ptr es:[bp+OPND_SIZE], 80h	;@0A227
	je	@@3	;@0A22C
	cmp	byte ptr es:[bp+OPND_SIZE], 80h	;@0A22E
	jne	@@1	;@0A233
	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@0A235
	je	@@1	;@0A23A
	les	bp, dword ptr ds:[LEFT_OPERAND]	;@0A23C
	test	byte ptr es:[bp+OPND_FLAGS], 80h	;@0A240
	jne	@@2	;@0A245
@@1:	stc	;@0A247
@@2:	ret	;@0A248
@@3:	test	byte ptr es:[bp+OPND_STATE], 80h	;@0A249
	je	@@2	;@0A24E
	test	word ptr ds:[WARNING_FLAGS], 8000h	;@0A250
	je	@@2	;@0A256
	mov	ax, 8080h	;@0A258
	call	ERROR_REPORT_AX	;@0A25B
	clc	;@0A25E
	ret	;@0A25F

; IS_32BIT_OPERAND, OPERAND_ADDRESS_SIZE, IS_32BIT_ADDRESSING, EMIT_ADSIZE: under .386 (MODE_FLAGS
; 8): IS_32BIT_OPERAND gives carry when the operand ES:BP is 32-bit (OPND_STATE bit 1 forces 32, bit
; 0 forces 16, else the current segment's USE32); OPERAND_ADDRESS_SIZE gives AL = the bytes of the
; offset plus one when a size prefix is needed: 2 (16-bit in a 16-bit segment), 3 (16-bit in a USE32
; segment), 4 (32-bit in a USE32 segment) or 5 (32-bit in a 16-bit segment), for the lengths of
; jumps (EMIT_RELATIVE_JUMP, LOOP_EMIT, ENC_JCC_BODY); IS_32BIT_ADDRESSING gives carry when the
; operand's addressing is 32-bit; EMIT_ADSIZE emits the address-size prefix it needs. Outside .386
; all are 16-bit.
IS_32BIT_OPERAND:	test	word ptr ds:[MODE_FLAGS], 8	;@0A260
	jne	@@1	;@0A266
	ret	;@0A268
@@1:	mov	al, byte ptr es:[bp+OPND_STATE]	;@0A269
	test	al, 2	;@0A26D
	jne	@@2	;@0A26F
	test	al, 1	;@0A271
	jne	@@3	;@0A273
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0A275
	and	ax, ax	;@0A278
	je	@@3	;@0A27A
	call	SEGMENT_USE32_FLAG	;@0A27C
	je	@@3	;@0A27F
@@2:	stc	;@0A281
@@3:	ret	;@0A282
OPERAND_ADDRESS_SIZE:	test	word ptr ds:[MODE_FLAGS], 8	;@0A283
	je	@@4	;@0A289
	mov	al, byte ptr es:[bp+OPND_STATE]	;@0A28B
	test	al, 2	;@0A28F
	jne	@@3	;@0A291
	test	al, 1	;@0A293
	jne	@@4	;@0A295
@@1:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0A297
	and	ax, ax	;@0A29A
	je	@@2	;@0A29C
	call	SEGMENT_USE32_FLAG	;@0A29E
	je	@@2	;@0A2A1
	mov	al, 4	;@0A2A3
	ret	;@0A2A5
@@2:	mov	al, 2	;@0A2A6
	ret	;@0A2A8
@@3:	call	@@1	;@0A2A9
	cmp	al, 4	;@0A2AC
	je	@@5	;@0A2AE
	mov	al, 5	;@0A2B0
	ret	;@0A2B2
@@4:	call	@@1	;@0A2B3
	cmp	al, 2	;@0A2B6
	je	@@5	;@0A2B8
	mov	al, 3	;@0A2BA
@@5:	ret	;@0A2BC
IS_32BIT_ADDRESSING:	test	word ptr ds:[MODE_FLAGS], 8	;@0A2BD
	jne	@@1	;@0A2C3
	ret	;@0A2C5
@@1:	mov	al, byte ptr es:[bp+OPND_STATE]	;@0A2C6
	and	al, 0Ch	;@0A2CA
	je	@@2	;@0A2CC
	test	al, 4	;@0A2CE
	je	@@4	;@0A2D0
	test	al, 8	;@0A2D2
	je	@@5	;@0A2D4
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@0A2D6
	test	al, 40h	;@0A2DA
	je	@@4	;@0A2DC
	mov	bx, word ptr es:[bp+OPND_BASE]	;@0A2DE
	sub	bx, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@0A2E2
	cmp	bx, 3Ch	;@0A2E6
	ret	;@0A2E9
@@2:	test	byte ptr es:[bp+OPND_FLAGS], 80h	;@0A2EA
	je	@@3	;@0A2EF
	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@0A2F1
	jne	@@3	;@0A2F6
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]	;@0A2F8
	cbw	;@0A2FC
	cmp	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@0A2FD
	jne	@@4	;@0A301
	ret	;@0A303
@@3:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0A304
	and	ax, ax	;@0A307
	je	@@5	;@0A309
	call	SEGMENT_USE32_FLAG	;@0A30B
	je	@@5	;@0A30E
@@4:	stc	;@0A310
@@5:	ret	;@0A311

; SEGMENT_WORD_SIZE: AL = the current segment's word size code (2, or 3 in a USE32 segment).
SEGMENT_WORD_SIZE:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0A312
	and	ax, ax	;@0A315
	je	@@1	;@0A317
	call	SEGMENT_USE32_FLAG	;@0A319
	je	@@1	;@0A31C
	mov	al, 3	;@0A31E
	ret	;@0A320
@@1:	mov	al, 2	;@0A321
	ret	;@0A323
EMIT_ADSIZE:	call	IS_32BIT_ADDRESSING	;@0A324
	jb	EMIT_ADSIZE_32	;@0A327

; EMIT_ADSIZE_16, EMIT_ADSIZE_32: the address-size prefix (67h) when the address size differs
; from the segment's.
EMIT_ADSIZE_16:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0A329
	and	ax, ax	;@0A32C
	je	@@1	;@0A32E
	call	SEGMENT_USE32_FLAG	;@0A330
	je	@@1	;@0A333
	mov	al, 67h	;@0A335
	jmp	EMIT_SIZE_PREFIX_BYTE	;@0A337
@@1:	ret	;@0A33A
EMIT_ADSIZE_32:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0A33B
	and	ax, ax	;@0A33E
	je	@@1	;@0A340
	call	SEGMENT_USE32_FLAG	;@0A342
	jne	@@2	;@0A345
@@1:	mov	al, 67h	;@0A347
	jmp	EMIT_SIZE_PREFIX_BYTE	;@0A349
@@2:	ret	;@0A34C
	even	;@0A34D
; EMIT_OPERAND_SIZE: the operand-size prefix by the operand ES:BP's size: EMIT_OPSIZE_32 for a
; doubleword (3), EMIT_OPSIZE_16 for a word (2), else nothing.
EMIT_OPERAND_SIZE:	mov	al, byte ptr es:[bp+OPND_SIZE]	;@0A34E
	cmp	al, 3	;@0A352
	je	EMIT_OPSIZE_32	;@0A354
	cmp	al, 2	;@0A356
	je	EMIT_OPSIZE_16	;@0A358
	ret	;@0A35A

; EMIT_OPSIZE_16, EMIT_OPSIZE_32: the operand-size prefix (66h) when a word (or doubleword) operand
; differs from the segment's size; EMIT_OPERAND_SIZE picks by the operand ES:BP.
EMIT_OPSIZE_16:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0A35B
	and	ax, ax	;@0A35E
	je	@@1	;@0A360
	call	SEGMENT_USE32_FLAG	;@0A362
	je	@@1	;@0A365
	mov	al, 66h	;@0A367
	jmp	EMIT_SIZE_PREFIX_BYTE	;@0A369
@@1:	ret	;@0A36C
EMIT_OPSIZE_32:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0A36D
	and	ax, ax	;@0A370
	je	@@1	;@0A372
	call	SEGMENT_USE32_FLAG	;@0A374
	je	@@1	;@0A377
	ret	;@0A379
@@1:	mov	al, 66h	;@0A37A
	jmp	EMIT_SIZE_PREFIX_BYTE	;@0A37C

; EMIT_SEGMENT_PREFIX: the prefixes a memory operand ES:BP needs before its opcode: the segment
; override prefix (SEGMENT_PREFIXES, EMIT_OVERRIDE_BYTE) when CHECK_SEGMENT_OVERRIDE gives a
; register, then the address-size prefix (EMIT_ADSIZE); nothing for an operand that is not memory. A
; CS override on an instruction that writes its destination (DEST_WRITTEN_FLAG) also gives the
; warning "CS override in protected mode" (8060h) when that warning (WARNING_FLAGS 4) and MODE_FLAGS
; 80h are on. (formerly CHECK_CS_OVERRIDE).
EMIT_SEGMENT_PREFIX:	call	CHECK_SEGMENT_OVERRIDE	;@0A37F
	jne	@@2	;@0A382
	test	byte ptr es:[bp+OPND_FLAGS], 80h	;@0A384
	je	@@1	;@0A389
	jmp	EMIT_ADSIZE	;@0A38B
@@1:	ret	;@0A38D
@@2:	call	REGISTER_NUMBER	;@0A38E
	sub	al, 8	;@0A391
	cmp	al, 1	;@0A393
	je	@@4	;@0A395
@@3:	mov	bx, SEGMENT_PREFIXES	;@0A397
	xlat	;@0A39A
	call	EMIT_OVERRIDE_BYTE	;@0A39B
	jmp	EMIT_ADSIZE	;@0A39E
@@4:	test	word ptr ds:[WARNING_FLAGS], 4	;@0A3A0
	je	@@3	;@0A3A6
	cmp	byte ptr ds:[DEST_WRITTEN_FLAG], 0	;@0A3A8
	je	@@3	;@0A3AD
	test	word ptr ds:[MODE_FLAGS], 80h	;@0A3AF
	je	@@3	;@0A3B5
	push	cx	;@0A3B7
	mov	cx, 8060h	;@0A3B8
	call	ERROR_REPORT	;@0A3BB
	pop	cx	;@0A3BE
	jmp	@@3	;@0A3BF

; CHECK_SEGMENT_OVERRIDE: AX = the segment register whose override the memory operand ES:BP needs,
; zero flag clear; AX 0 with zero flag when none is needed (OPERAND_SEGMENT's register is the one
; its base register implies, OPERAND_BASE_SEGMENT); for an operand that is not memory it returns at
; once with zero flag, AX unchanged. "Can't address with currently ASSUMEd segment registers" (31h)
; when no register reaches it, "Can't override ES segment" (3Ch) when the default register
; (DEFAULT_SEGMENT_REG) is ES; AX 0 with zero flag after either.
CHECK_SEGMENT_OVERRIDE:	test	byte ptr es:[bp+OPND_FLAGS], 80h	;@0A3C1
	jne	@@1	;@0A3C6
	ret	;@0A3C8
@@1:	call	OPERAND_SEGMENT	;@0A3C9
	and	ax, ax	;@0A3CC
	je	@@3	;@0A3CE
	push	ax	;@0A3D0
	call	OPERAND_BASE_SEGMENT	;@0A3D1
	pop	bx	;@0A3D4
	xchg	ax, bx	;@0A3D5
	cmp	ax, bx	;@0A3D6
	je	@@4	;@0A3D8
	mov	bx, word ptr ds:[DEFAULT_SEGMENT_REG]	;@0A3DA
	cmp	bx, word ptr ds:[REGISTER_SYMBOLS+76]	;@0A3DE
	je	@@2	;@0A3E2
	ret	;@0A3E4
@@2:	mov	ax, 3Ch	;@0A3E5
	call	ERROR_REPORT_AX	;@0A3E8
	xor	ax, ax	;@0A3EB
	ret	;@0A3ED
@@3:	mov	ax, 31h	;@0A3EE
	call	ERROR_REPORT_AX	;@0A3F1
@@4:	xor	ax, ax	;@0A3F4
	ret	;@0A3F6

; OPERAND_SEGMENT: AX = the segment register that reaches the memory operand ES:BP, zero flag when
; none (AX 0): its override; else, when its frame is not a segment or group, the one its base
; register implies (OPERAND_BASE_SEGMENT); else by ASSUME: that implied register if its ASSUME
; reaches the operand, then the first 4, or under .386 6, register symbols of the table at 5666h; an
; ASSUME to an undefined symbol may make the operand refer to it (OPND_SYMBOL, LINE_STATUS_FLAGS bit
; 0). On the way the operand's relocation is made an offset: OPND_RELOC kind 3 becomes kind 1 (then
; OPERAND_FRAME), kind 2 loses its fixup.
OPERAND_SEGMENT:	push	cx	;@0A3F7
	mov	bx, word ptr es:[bp+OPND_OVERRIDE]	;@0A3F8
	and	bx, bx	;@0A3FC
	je	@@3	;@0A3FE
	push	es	;@0A400
	push	bp	;@0A401
	mov	ax, bx	;@0A402
	call	far ptr HANDLE_ADDRESS	;@0A404
	call	SYMBOL_CURRENT_VALUE	;@0A409
	call	far ptr HANDLE_ADDRESS	;@0A40C
	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@0A411
	pop	bp	;@0A416
	pop	es	;@0A417
	jne	@@1	;@0A418
	call	SEGREG_REACHES_OPERAND	;@0A41A
@@1:	mov	bx, word ptr es:[bp+OPND_OVERRIDE]	;@0A41D
	jmp	@@22	;@0A421
@@2:	call	OPERAND_BASE_SEGMENT	;@0A424
	mov	bx, ax	;@0A427
	jmp	@@22	;@0A429
@@3:	mov	ax, word ptr es:[bp+OPND_FRAME]	;@0A42C
	and	ax, ax	;@0A430
	je	@@2	;@0A432
	call	IS_EXTERNAL_SYMBOL	;@0A434
	jne	@@2	;@0A437
	call	OPERAND_BASE_SEGMENT	;@0A439
	push	es	;@0A43C
	push	bp	;@0A43D
	call	far ptr HANDLE_ADDRESS	;@0A43E
	call	SYMBOL_CURRENT_VALUE	;@0A443
	mov	di, ax	;@0A446
	call	far ptr HANDLE_ADDRESS	;@0A448
	mov	bx, word ptr es:[bp+OPND_SYMBOL]	;@0A44D
	pop	bp	;@0A451
	pop	es	;@0A452
	and	bx, bx	;@0A453
	je	@@4	;@0A455
	jmp	@@13	;@0A457
@@4:	call	SEGREG_REACHES_OPERAND	;@0A45A
	je	@@2	;@0A45D
	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@0A45F
	jne	@@12	;@0A464
	xor	di, di	;@0A466
	mov	cx, 6	;@0A468
	test	word ptr ds:[MODE_FLAGS], 8	;@0A46B
	jne	@@5	;@0A471
	mov	cx, 4	;@0A473
@@5:	mov	bx, REGISTER_SYMBOLS+058h	;@0A476
@@6:	mov	ax, word ptr [bx]	;@0A479
	call	IS_REGISTER_SYMBOL	;@0A47B
	jne	@@9	;@0A47E
	push	bx	;@0A480
	push	cx	;@0A481
	push	di	;@0A482
	push	es	;@0A483
	push	bp	;@0A484
	call	far ptr HANDLE_ADDRESS	;@0A485
	call	SYMBOL_CURRENT_VALUE	;@0A48A
	push	ax	;@0A48D
	call	far ptr ADDRESS_HANDLE	;@0A48E
	mov	di, ax	;@0A493
	pop	ax	;@0A495
	call	far ptr HANDLE_ADDRESS	;@0A496
	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@0A49B
	pop	bp	;@0A4A0
	pop	es	;@0A4A1
	jne	@@7	;@0A4A2
	call	SEGREG_REACHES_OPERAND	;@0A4A4
	pop	di	;@0A4A7
	jne	@@8	;@0A4A8
	pop	cx	;@0A4AA
	pop	bx	;@0A4AB
	mov	bx, word ptr [bx]	;@0A4AC
	jmp	@@22	;@0A4AE
@@7:	pop	ax	;@0A4B1
@@8:	pop	cx	;@0A4B2
	pop	bx	;@0A4B3
@@9:	add	bx, 2	;@0A4B4
	loop	@@6	;@0A4B7
	and	di, di	;@0A4B9
	je	@@16	;@0A4BB
	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@0A4BD
	jne	@@16	;@0A4C2
	mov	word ptr es:[bp+OPND_SYMBOL], di	;@0A4C4
	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0A4C8
@@10:	xor	bx, bx	;@0A4CD
	mov	ax, word ptr ds:[DEFAULT_SEGMENT_REG]	;@0A4CF
	cmp	ax, word ptr ds:[REGISTER_SYMBOLS+76]	;@0A4D2
	jne	@@11	;@0A4D6
	db	0E9h	; jmp near ptr @@22: a forward jump TASM would make short (EBh, nop), the displacement an expression	;@0A4D8
	dw	@@22-($+2)
@@11:	mov	bx, di	;@0A4DB
	jmp	short @@22	;@0A4DD
@@12:	mov	di, word ptr ds:[REGISTER_SYMBOLS+78]	;@0A4DF
	jmp	@@10	;@0A4E3
@@13:	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@0A4E5
	jne	@@16	;@0A4EA
	mov	ax, bx	;@0A4EC
	xor	bx, bx	;@0A4EE
	cmp	ax, word ptr es:[bp+OPND_SEGMENT]	;@0A4F0
	je	@@21	;@0A4F4
	push	di	;@0A4F6
	mov	cx, 6	;@0A4F7
	test	word ptr ds:[MODE_FLAGS], 8	;@0A4FA
	jne	@@14	;@0A500
	mov	cx, 4	;@0A502
@@14:	mov	bx, REGISTER_SYMBOLS+058h	;@0A505
@@15:	mov	ax, word ptr [bx]	;@0A508
	call	IS_REGISTER_SYMBOL	;@0A50A
	jne	@@19	;@0A50D
	push	bx	;@0A50F
	push	cx	;@0A510
	push	es	;@0A511
	push	bp	;@0A512
	call	far ptr HANDLE_ADDRESS	;@0A513
	call	SYMBOL_CURRENT_VALUE	;@0A518
	call	far ptr HANDLE_ADDRESS	;@0A51B
	mov	bx, word ptr es:[bp+OPND_SYMBOL]	;@0A520
	pop	bp	;@0A524
	pop	es	;@0A525
	and	bx, bx	;@0A526
	jne	@@17	;@0A528
	call	SEGREG_REACHES_OPERAND	;@0A52A
	jne	@@18	;@0A52D
	pop	cx	;@0A52F
	pop	bx	;@0A530
	mov	bx, word ptr [bx]	;@0A531
	pop	di	;@0A533
	jmp	short @@22	;@0A534
@@16:	xor	bx, bx	;@0A536
	jmp	short @@22	;@0A538
@@17:	cmp	bx, word ptr es:[bp+OPND_SEGMENT]	;@0A53A
	jne	@@18	;@0A53E
	pop	cx	;@0A540
	pop	bx	;@0A541
	mov	bx, word ptr [bx]	;@0A542
	jmp	short @@20	;@0A544
@@18:	pop	cx	;@0A546
	pop	bx	;@0A547
@@19:	add	bx, 2	;@0A548
	loop	@@15	;@0A54B
	xor	bx, bx	;@0A54D
@@20:	pop	di	;@0A54F
@@21:	mov	word ptr es:[bp+OPND_SYMBOL], di	;@0A550
	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0A554
@@22:	mov	cx, bx	;@0A559
	mov	al, byte ptr es:[bp+OPND_RELOC]	;@0A55B
	and	al, 7	;@0A55F
	cmp	al, 3	;@0A561
	je	@@23	;@0A563
	cmp	al, 2	;@0A565
	jne	@@25	;@0A567
@@23:	sub	byte ptr es:[bp+OPND_RELOC], 2	;@0A569
	jne	@@24	;@0A56E
	and	byte ptr es:[bp+OPND_FLAGS], 0FBh	;@0A570
	xor	ax, ax	;@0A575
	mov	word ptr es:[bp+OPND_FRAME], ax	;@0A577
	mov	word ptr es:[bp+OPND_SEGMENT], ax	;@0A57B
	mov	ax, cx	;@0A57F
	pop	cx	;@0A581
	and	ax, ax	;@0A582
	ret	;@0A584
@@24:	call	OPERAND_FRAME	;@0A585
@@25:	mov	ax, cx	;@0A588
	pop	cx	;@0A58A
	and	ax, ax	;@0A58B
	ret	;@0A58D

; EMIT_IMMEDIATE, EMIT_IMM8, EMIT_IMM16, EMIT_IMM32: the operand's value as an immediate of the
; operand's size (byte, word, doubleword), its fixup noted.
EMIT_IMMEDIATE:	mov	al, byte ptr es:[bp+OPND_SIZE]	;@0A58E
	cmp	al, 2	;@0A592
	je	EMIT_IMM16	;@0A594
	cmp	al, 1	;@0A596
	jne	EMIT_IMM32	;@0A598
EMIT_IMM8:	mov	dh, 2	;@0A59A
	call	NOTE_FIXUP	;@0A59C
	mov	al, byte ptr es:[bp+OPND_VALUE]	;@0A59F
	jmp	EMIT_BYTE	;@0A5A3

; EMIT_ADDRESS_OFFSET: a direct memory operand's offset (MOV's accumulator moffs form, LEA's MOV
; reg,immediate form): 32 bits (EMIT_IMM32) under 32-bit addressing (IS_32BIT_ADDRESSING carry),
; else 16 bits (EMIT_IMM16) when it fits (OPND_VALUE_HIGH the sign of OPND_VALUE_TOP), else
; "Illegal indexing mode" (21h) and nothing emitted. (formerly CHECK_INDEXING).
EMIT_ADDRESS_OFFSET:	call	IS_32BIT_ADDRESSING	;@0A5A6
	jb	EMIT_IMM32	;@0A5A9
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]	;@0A5AB
	cbw	;@0A5AF
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@0A5B0
	je	EMIT_IMM16	;@0A5B4
	mov	ax, 21h	;@0A5B6
	jmp	ERROR_REPORT_AX	;@0A5B9
EMIT_IMM16:	mov	dh, 2	;@0A5BC
	call	NOTE_FIXUP	;@0A5BE
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@0A5C1
	jmp	EMIT_WORD	;@0A5C5
EMIT_IMM32:	mov	dh, 4	;@0A5C8
	call	NOTE_FIXUP	;@0A5CA
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@0A5CD
	mov	cx, word ptr es:[bp+OPND_VALUE_HIGH]	;@0A5D1
	jmp	EMIT_DWORD	;@0A5D5

; EMIT_FAR_16, EMIT_FAR_32: a far address: offset and segment (16- or 32-bit offset).
EMIT_FAR_16:	mov	dh, 2	;@0A5D8
	call	NOTE_FIXUP	;@0A5DA
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@0A5DD
	mov	cx, word ptr es:[bp+OPND_FIELD_16]	;@0A5E1
	jmp	EMIT_DWORD	;@0A5E5

; EMIT_QWORD_ADDRESS, EMIT_PWORD_ADDRESS, EMIT_TBYTE_ADDRESS: an address (its fixup noted) as an 8-,
; 6- or 10-byte value, the rest filled with its sign.
EMIT_QWORD_ADDRESS:	mov	dh, 4	;@0A5E8
	call	NOTE_FIXUP	;@0A5EA
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@0A5ED
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]	;@0A5F1
	mov	dh, byte ptr es:[bp+OPND_VALUE_TOP]	;@0A5F5
	mov	cx, 8	;@0A5F9
	jmp	EMIT_LONG_VALUE	;@0A5FC
EMIT_PWORD_ADDRESS:	mov	dh, 4	;@0A5FF
	call	NOTE_FIXUP	;@0A601
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@0A604
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]	;@0A608
	mov	dh, byte ptr es:[bp+OPND_VALUE_TOP]	;@0A60C
	mov	cx, 6	;@0A610
	jmp	EMIT_LONG_VALUE	;@0A613
EMIT_FAR_32:	mov	dh, 4	;@0A616
	call	NOTE_FIXUP	;@0A618
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@0A61B
	mov	cx, word ptr es:[bp+OPND_VALUE_HIGH]	;@0A61F
	mov	di, word ptr es:[bp+OPND_FIELD_16]	;@0A623
	jmp	EMIT_3WORDS	;@0A627
EMIT_TBYTE_ADDRESS:	mov	dh, 4	;@0A62A
	call	NOTE_FIXUP	;@0A62C
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@0A62F
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]	;@0A633
	mov	dh, byte ptr es:[bp+OPND_VALUE_TOP]	;@0A637
	mov	cx, 0Ah	;@0A63B
	jmp	EMIT_LONG_VALUE	;@0A63E

; EMIT_4_BYTES, EMIT_6_BYTES, EMIT_8_BYTES, EMIT_10_BYTES: EMIT_BYTES for a DD, DF, DQ or DT value.
EMIT_4_BYTES:	mov	cx, 4	;@0A641
	jmp	EMIT_BYTES	;@0A644
EMIT_6_BYTES:	mov	cx, 6	;@0A647
	jmp	EMIT_BYTES	;@0A64A
EMIT_8_BYTES:	mov	cx, 8	;@0A64D
	jmp	EMIT_BYTES	;@0A650
EMIT_10_BYTES:	mov	cx, 0Ah	;@0A653
	jmp	EMIT_BYTES	;@0A656
	even	;@0A659
; EMIT_MODRM: the ModR/M byte for the operand ES:BP (reg field in CL): a register as C0h+reg,
; else memory with any SIB and displacement ("Illegal use of segment register", "Illegal indexing
; mode").
EMIT_MODRM:	test	byte ptr es:[bp+OPND_FLAGS], 80h	;@0A65A
	jne	@@4	;@0A65F
	test	byte ptr es:[bp+OPND_FLAGS], 40h	;@0A661
	je	@@2	;@0A666
	mov	ax, word ptr es:[bp+OPND_BASE]	;@0A668
	call	REGISTER_NUMBER	;@0A66C
	cmp	al, 8	;@0A66F
	jae	@@1	;@0A671
	or	al, cl	;@0A673
	or	al, 0C0h	;@0A675
	jmp	EMIT_BYTE	;@0A677
@@1:	mov	ax, 3Eh	;@0A67A
	jmp	ERROR_REPORT_AX	;@0A67D
@@2:	mov	ax, 3Dh	;@0A680
	jmp	ERROR_REPORT_AX	;@0A683
@@3:	mov	ax, 21h	;@0A686
	jmp	ERROR_REPORT_AX	;@0A689
@@4:	call	IS_32BIT_ADDRESSING	;@0A68C
	jae	@@5	;@0A68F
	jmp	@@13	;@0A691
@@5:	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]	;@0A694
	cbw	;@0A698
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@0A699
	jne	@@3	;@0A69D
	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@0A69F
	test	al, 40h	;@0A6A3
	jne	@@7	;@0A6A5
	mov	al, 6	;@0A6A7
	or	al, cl	;@0A6A9
	call	EMIT_BYTE	;@0A6AB
	mov	dh, 2	;@0A6AE
	call	NOTE_FIXUP	;@0A6B0
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@0A6B3
	jmp	EMIT_WORD	;@0A6B7
@@6:	mov	al, cl	;@0A6BA
	or	al, 80h	;@0A6BC
	call	EMIT_BYTE	;@0A6BE
	mov	dh, 2	;@0A6C1
	call	NOTE_FIXUP	;@0A6C3
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@0A6C6
	jmp	EMIT_WORD	;@0A6CA
@@7:	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@0A6CD
	jne	@@6	;@0A6D2
	test	al, 20h	;@0A6D4
	jne	@@3	;@0A6D6
	mov	ax, word ptr es:[bp+OPND_BASE]	;@0A6D8
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@0A6DC
	shr	ax, 1	;@0A6E0
	sub	ax, 1Eh	;@0A6E2
	jb	@@3	;@0A6E5
	cmp	al, 8	;@0A6E7
	jae	@@3	;@0A6E9
	mov	bx, ADDR_REG_CODES	;@0A6EB
	xlat	;@0A6EE
	test	al, 80h	;@0A6EF
	jne	@@3	;@0A6F1
	mov	dh, al	;@0A6F3
	test	byte ptr es:[bp+OPND_FLAGS], 10h	;@0A6F5
	je	@@8	;@0A6FA
	mov	ax, word ptr es:[bp+OPND_INDEX]	;@0A6FC
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@0A700
	shr	ax, 1	;@0A704
	sub	ax, 1Eh	;@0A706
	jb	@@12	;@0A709
	cmp	al, 8	;@0A70B
	jae	@@12	;@0A70D
	mov	bx, ADDR_REG_CODES	;@0A70F
	xlat	;@0A712
	test	al, 80h	;@0A713
	jne	@@12	;@0A715
	shl	al, 1	;@0A717
	shl	al, 1	;@0A719
	or	al, dh	;@0A71B
	mov	bx, ADDR_RM_CODES	;@0A71D
	xlat	;@0A720
	test	al, 80h	;@0A721
	jne	@@12	;@0A723
	mov	dh, al	;@0A725
@@8:	xor	dh, 4	;@0A727
	or	cl, dh	;@0A72A
	call	IS_DISP8	;@0A72C
	jb	@@6	;@0A72F
	mov	ax, word ptr es:[bp+OPND_BASE]	;@0A731
	cmp	ax, word ptr ds:[REGISTER_SYMBOLS+70]	;@0A735
	jne	@@9	;@0A739
	test	byte ptr es:[bp+OPND_FLAGS], 10h	;@0A73B
	je	@@10	;@0A740
@@9:	mov	ax, word ptr es:[bp+OPND_VALUE]	;@0A742
	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@0A746
	je	@@11	;@0A74A
@@10:	mov	al, cl	;@0A74C
	or	al, 40h	;@0A74E
	call	EMIT_BYTE	;@0A750
	mov	al, byte ptr es:[bp+OPND_VALUE]	;@0A753
	jmp	EMIT_BYTE	;@0A757
@@11:	mov	al, cl	;@0A75A
	jmp	EMIT_BYTE	;@0A75C
@@12:	jmp	@@3	;@0A75F
@@13:	mov	al, byte ptr es:[bp+OPND_FLAGS]	;@0A762
	test	al, 40h	;@0A766
	jne	@@15	;@0A768
	mov	al, 5	;@0A76A
	or	al, cl	;@0A76C
	call	EMIT_BYTE	;@0A76E
@@14:	mov	dh, 4	;@0A771
	call	NOTE_FIXUP	;@0A773
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@0A776
	mov	cx, word ptr es:[bp+OPND_VALUE_HIGH]	;@0A77A
	jmp	EMIT_DWORD	;@0A77E
@@15:	test	al, 30h	;@0A781
	jne	@@21	;@0A783
	mov	ax, word ptr es:[bp+OPND_BASE]	;@0A785
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@0A789
	shr	ax, 1	;@0A78D
	sub	ax, 8	;@0A78F
	jb	@@12	;@0A792
	cmp	al, 8	;@0A794
	jae	@@12	;@0A796
	or	cl, al	;@0A798
	call	IS_SIGNED_BYTE	;@0A79A
	jb	@@16	;@0A79D
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@0A79F
	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@0A7A3
	je	@@17	;@0A7A7
	or	cl, 40h	;@0A7A9
	jmp	short @@17	;@0A7AC
@@16:	or	cl, 80h	;@0A7AE
@@17:	mov	al, cl	;@0A7B1
	and	al, 0C7h	;@0A7B3
	cmp	al, 5	;@0A7B5
	jne	@@18	;@0A7B7
	or	cl, 40h	;@0A7B9
@@18:	mov	al, cl	;@0A7BC
	call	EMIT_BYTE	;@0A7BE
	and	al, 7	;@0A7C1
	cmp	al, 4	;@0A7C3
	jne	@@19	;@0A7C5
	mov	al, 24h	;@0A7C7
	call	EMIT_BYTE	;@0A7C9
@@19:	test	cl, 40h	;@0A7CC
	jne	@@20	;@0A7CF
	test	cl, 80h	;@0A7D1
	jne	@@14	;@0A7D4
	ret	;@0A7D6
@@20:	mov	al, byte ptr es:[bp+OPND_VALUE]	;@0A7D7
	jmp	EMIT_BYTE	;@0A7DB
@@21:	or	cl, 4	;@0A7DE
	mov	bx, word ptr es:[bp+OPND_SCALE]	;@0A7E1
	xor	ch, ch	;@0A7E5
	cmp	bx, 1	;@0A7E7
	je	@@22	;@0A7EA
	mov	ch, 40h	;@0A7EC
	cmp	bx, 2	;@0A7EE
	je	@@22	;@0A7F1
	mov	ch, 80h	;@0A7F3
	cmp	bx, 4	;@0A7F5
	je	@@22	;@0A7F8
	mov	ch, 0C0h	;@0A7FA
	cmp	bx, 8	;@0A7FC
	jne	@@23	;@0A7FF
@@22:	test	al, 10h	;@0A801
	jne	@@24	;@0A803
	mov	ax, word ptr es:[bp+OPND_BASE]	;@0A805
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@0A809
	shr	ax, 1	;@0A80D
	sub	ax, 8	;@0A80F
	jb	@@23	;@0A812
	cmp	al, 8	;@0A814
	jae	@@23	;@0A816
	cmp	al, 4	;@0A818
	je	@@23	;@0A81A
	shl	al, 1	;@0A81C
	shl	al, 1	;@0A81E
	shl	al, 1	;@0A820
	or	al, 5	;@0A822
	or	ch, al	;@0A824
	mov	al, cl	;@0A826
	call	EMIT_BYTE	;@0A828
	mov	al, ch	;@0A82B
	call	EMIT_BYTE	;@0A82D
	jmp	@@14	;@0A830
@@23:	jmp	@@3	;@0A833
@@24:	call	IS_SIGNED_BYTE	;@0A836
	jb	@@25	;@0A839
	mov	ax, word ptr es:[bp+OPND_VALUE]	;@0A83B
	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@0A83F
	je	@@26	;@0A843
	or	cl, 40h	;@0A845
	jmp	short @@26	;@0A848
@@25:	or	cl, 80h	;@0A84A
@@26:	mov	ax, word ptr es:[bp+OPND_INDEX]	;@0A84D
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@0A851
	shr	ax, 1	;@0A855
	sub	ax, 8	;@0A857
	jb	@@23	;@0A85A
	cmp	al, 8	;@0A85C
	jae	@@23	;@0A85E
	mov	dl, al	;@0A860
	mov	ax, word ptr es:[bp+OPND_BASE]	;@0A862
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@0A866
	shr	ax, 1	;@0A86A
	sub	ax, 8	;@0A86C
	jb	@@23	;@0A86F
	cmp	al, 8	;@0A871
	jae	@@23	;@0A873
	test	byte ptr es:[bp+OPND_FLAGS], 20h	;@0A875
	jne	@@27	;@0A87A
	cmp	al, 4	;@0A87C
	jne	@@27	;@0A87E
	xchg	al, dl	;@0A880
@@27:	or	ch, dl	;@0A882
	cmp	al, 4	;@0A884
	je	@@23	;@0A886
	shl	al, 1	;@0A888
	shl	al, 1	;@0A88A
	shl	al, 1	;@0A88C
	or	ch, al	;@0A88E
	mov	ax, cx	;@0A890
	and	ax, 7C0h	;@0A892
	cmp	ax, 500h	;@0A895
	jne	@@28	;@0A898
	add	cl, 40h	;@0A89A
@@28:	mov	al, cl	;@0A89D
	call	EMIT_BYTE	;@0A89F
	mov	al, ch	;@0A8A2
	call	EMIT_BYTE	;@0A8A4
	jmp	@@19	;@0A8A7
SEG1	ends
	end
