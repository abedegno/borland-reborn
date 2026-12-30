; Turbo C++ 1.01 TCC.EXE: DGROUP 589Ah-866Fh (uninitialised data), the stack of 1800h
; bytes, and the segment that marks the end of the program.
DGROUP		group	_BSS,_BSSEND,_STACK
		public	ERROR_JUMP_BUFFER,ERROR_COUNT
		public	MEMBER_QUALIFIER_CLASS,FUNCTION_NAME_TEXT,LOGICAL_LINE
		public	CURRENT_FILE_NAME,STRING_POOL_SEG,POOL_HASH
		public	EXPR_POOL_SEG,TOKEN_TYPE,TOKEN_PUSHED_BACK
		public	CURRENT_LINE,NEW_EXPR_NODE_HOOK,PLAIN_INT_TYPE
		public	TYPE_POOL,CSYM_POOL_SEG,C_CURRENT_FUNCTION_SYMBOL
		public	C_GLOBAL_SCOPE,C_DECL_SCOPE,NEW_CONST_NODE_HOOK
		public	TOKEN_CONST_VALUE,MODE_HOOK,SIZE_OF_TYPE_CHECKED_HOOK
		public	DIAG_NAME_BUFFER,DECAY_TO_POINTER_HOOK,NEW_SYMBOL_NODE_HOOK
		public	C_STRING_LITERAL_SYMBOL,STRING_CHAR_TYPE,TOKEN_AUX
		public	MACRO_MODE,RESET_EXPR_POOL_HOOK,C_DECL_STORAGE_CLASS
		public	CODE_SEGMENT_ID,MODEL_FAR_CODE,IMPLICIT_FUNCTION_TYPE
		public	WARN_PRO_FLAG,NEW_TEMPORARY_HOOK,CALL_FUNCTION_EXPR
		public	CALL_ARGUMENT_NUMBER,MEMBER_SEGMENT,C_PARAM_POOL_SEG
		public	MODEL_FAR_DATA,NEW_BITFIELD_NODE_HOOK,EXPAND_COMPOUND_ASSIGN_HOOK
		public	TOKEN_CONVERT,INT_TYPE,BCC_TYPE_PTR
		public	SIZE_T_TYPE,SYMBOL_POOL_SEG,VOID_TYPE
		public	LOOP_NEST_FACTOR,C_DECL_MODIFIERS,C_OLD_STYLE_PARAM_LIST
		public	C_DECL_START_POSITION,TOKEN_POSITION,BEGIN_BACKEND_OUTPUT_HOOK
		public	TYPE_POOL_LENGTH_MARK,TYPE_POOL_LENGTH,C_DECL_SYMBOL_FLAGS
		public	TYPE_ALIGNMENT_HOOK,C_DECLARATOR_NAME,STREAM_HOOK
		public	C_DECL_DISTANCE,DATA_SEGMENT_ID,DATA_BSS_GROUPS_DIFFER
		public	C_DECL_CALL_CONVENTION,BSS_SEGMENT_ID,RETURN_FORM_SEEN
		public	CURRENT_FUNCTION_TYPE,CURRENT_SCOPE,GLOBAL_SCOPE
		public	DECLARE_NAMED_GLOBAL_HOOK,MAIN_SYMBOL,LOOP_BLOCK_WEIGHT
		public	STMT_SCOPE_BLOCK,BCC_TREE_LINK,C_FUNCTION_SCOPE
		public	BCC_TREE_SPECIAL,C_DECL_START_POSITION_HIGH,C_DECL_SOURCE_LINE
		public	C_DECL_SOURCE_FILE,CONTEXT_SEG,PRAGMA_SAVEREGS_PENDING
		public	C_FUNCTION_NAME_BUFFER,C_FUNC_DEF_SET_ONLY_FLAG,RESERVE_BYTES_HOOK
		public	DEFINE_SYMBOL_HERE_HOOK,ALIGN_OUTPUT_HOOK,SCOPE_POOL_SEG
		public	C_FUNC_START_CLEARED_WORD,PRAGMA_ARGSUSED_PENDING,TOKEN_LINE
		public	TOKEN_FILE_NODE,BYTE_HOOK,STRUCT_RETURN_PARAM
		public	CODE_UNREACHABLE,BITFIELD_INIT_PENDING,BITFIELD_INIT_BITS
		public	BITFIELD_INIT_OFFSET,TYPE_POOL_WORD6,NO_ERRORS_YET
		public	LOCAL_INIT_EXPR_LIST,CURRENT_TOKEN,CPP_MODE
		public	TEMP_ENTRY_POOL_SEG,TOKEN_NAMES,INLINE_FUNCTION_STACK
		public	CURRENT_TOKEN_LOC_WORD3,CURRENT_TOKEN_LINE,CURRENT_TOKEN_FILE
		public	BLOCK_NEST_LEVEL,TEMP_DESTRUCTOR_LIST,DESTRUCTOR_ENTRY_SERIAL
		public	DECL_INIT_SERIAL,CURRENT_SWITCH,LABEL_POOL_SEG
		public	CURRENT_TOKEN_VALUE,LABEL_LIST_HEAD,STMT_NO_GOTO_OR_LABEL_FLAG
		public	PENDING_GOTO_LIST,IN_ERROR_RECOVERY,CASE_ENTRY_POOL_SEG
		public	ENCLOSING_STATEMENT_KIND,STATEMENT_NEST_DEPTH,CURRENT_TOKEN_RECORD
		public	LOOP_CONTEXT,PRAGMA_NORETVAL_PENDING,CPP_BODY_END_LABEL
		public	CTOR_DTOR_MODE,SAW_RETURN_WITHOUT_VALUE,SAW_RETURN_WITH_VALUE
		public	EXPR_START_FLAG_MASK,CTOR_THIS_SYMBOL,THIS_NAME
		public	INPUT_INDEX,INPUT_BUFFER,INPUT_LIMIT
		public	LEX_FILE_SERIAL_NODE,TOKEN_LENGTH,CHAR_CLASS_PTR
		public	HASH_CHAIN_LINK_SEG,CURRENT_SYMBOL,MACRO_MARK_FE_SEEN
		public	PENDING_STRING_TEXT,LINE_RECORD,FREE_MACRO_CONTEXT_LIST
		public	LEXER_INIT_CLEARED_WORD,CURRENT_FILE_CONTEXT,TOKEN_TEXT_BUFFER
		public	TOKEN_PTR,CONTEXT_PTR,POOL_F
		public	POOL_F_USED,POOL_F_UNIT,POOL_F_STEP
		public	POOL_E,POOL_E_USED,POOL_E_UNIT
		public	POOL_E_STEP,TOKEN_POOL,TOKEN_POOL_USED
		public	TOKEN_POOL_UNIT,TOKEN_POOL_STEP,CONTEXT_SEG_USED
		public	CONTEXT_SEG_UNIT,CONTEXT_SEG_STEP,LINE_POOL
		public	CONDITION_STATE,CONDITION_MARK,LINE_POOL_STEP
		public	POOL_A,POOL_A_USED,POOL_A_UNIT
		public	POOL_A_STEP,SESSION_OWNER_TAG,MACRO_EXPANSION_DEPTH
		public	EMIT_LIMIT,TOKEN_LIMIT,MACRO_MARK_FC_PENDING
		public	MACRO_NAME_UNEXPANDED,CTRL_BREAK_SEEN,NAME_BUFFER
		public	CURRENT_TIME,CURRENT_DATE,PENDING_POOL
		public	STRING_LITERAL_SYMBOL,GLOBAL_SCOPE_TAGS,NAME_POOL_SEG
		public	NAME_HASH_TABLE,TYPE_DEBUG_ID_COUNTER,BASE_LIST_SEG
		public	DEBUG_CLASS_INDEX_NEXT,BCC_DEBUG_NAME,DEBUG_MEMBER_COUNTER
		public	SEGDEF_POOL_SEG,GET_SYMBOL_SEGMENT_HOOK,SYMBOL_INDEX_HOOK
		public	SELECTED_SEGDEF_ENTRY,FORMAL_POOL_SEG,CURRENT_CLASS_TYPE
		public	CODE_OUTPUT_FLAGS,CURRENT_CODE_BLOCK,CODE_OP_NEXT_INDEX
		public	FLOW_BLOCK_POOL_SEG,FUNCTION_SERIAL,FRAME_LOCALS_SIZE
		public	CODEGEN_CALL_CONV,ASM_OUTPUT_FLAGS,FUNCTION_CODE_SEGMENT
		public	GET_TYPE_FLAGS_ALT_HOOK,DTOR_NAME,CHAR_POINTER_TYPE
		public	PENDING_DEFINITION_LIST,SET_SYMBOL_OFFSET_HOOK,SET_SYMBOL_SEGMENT_HOOK
		public	DEFAULT_CODE_SEGMENT_ID,CONS_CELL_POOL_SEG,NEW_OPERATOR_SYMBOL
		public	OPERATOR_NEW_NAME,CONDITIONAL_ARM_DEPTH,FAR_VOID_PTR_TYPE
		public	VECTOR_DELETE_SYMBOL,VTABLE_PTR_NAME,DELETE_OPERATOR_SYMBOL
		public	OPERATOR_DELETE_NAME,CTOR_NAME,INIT_RECORD_POOL_SEG
		public	PARAM_LIST_DEPTH,PARAM_SCOPE_MARK,STRING_TOKEN_PENDING
		public	PARAM_SCOPE_MARK_AUX,DEFAULT_CALL_CONVENTION,EXPR_TEMP2
		public	SCALAR_TYPE_GRID,ENUM_BODY_TREE_FLAG,BCC_TREE_FLAG
		public	STRUCT_BODY_TYPE,NOT_ANSI_FLAG,CLASS_KEY_TOKEN
		public	ACTIVE_LIST,PLAIN_CHAR_KIND,CTOR_CHECK_THIS_ASSIGN
		public	PACKED_INIT_EXPR,CTOR_THIS_ASSIGNED,MEMBER_PTR_CLASS_TYPE
		public	MEMBER_PTR_DELTA_MEMBER,MEMBER_PTR_VINDEX_MEMBER,MEMBER_PTR_OFFSET_MEMBER
		public	MEMBER_PTR_PAD_MEMBER,VECTOR_NEW_SYMBOL,VECTOR_VNEW_SYMBOL
		public	RETURN_TYPE_OMITTED,CLASS_VTABLE_SIZE,SCOPE_STATE
		public	CURRENT_DECLARATOR_NAME,SPECIAL_MEMBER_KIND,TYPE_EXPR
		public	NO_THIS_PARAMETER,STORAGE_CLASS_TOKEN,DECLARATOR_NAME_TOKEN
		public	PARSE_FLAG2,CACHE_POOL,CACHE_HEAD
		public	TYPE_SIZE_LOW,INT_NEAR_FUNC_PTR_TYPE,INT_FAR_FUNC_PTR_TYPE
		public	EXPR_CURRENT2,PARSE_CLASS,INLINE_BODY_QUEUE
		public	MEMBER_DECL_ATTRIBUTES,TYPE_LOCAL,EXPR_OFFSET2
		public	MEMBER_DECL_TYPE_NAMED,MEMBER_DECL_FRIEND,LONG_TYPE
		public	UNSIGNED_INT_TYPE,CHAR_TYPE,PTRDIFF_TYPE
		public	SWITCH_DEFAULT_LABEL,CURRENT_SWITCH_CONTEXT,SWITCH_CASE_LIST
		public	STATEMENT_LABELED_FLAG,CURRENT_LOOP_CONTEXT,EXPR_POOL_UNIT
		public	EXPR_POOL_USED,INLINE_EXPANSION_DEPTH,TEMP_NAME_COUNTER
		public	CODEGEN_USED_REG_MASK,CODE_OPERAND_POOL_SEG,CODE_OP_POOL_SEG
		public	VARIABLE_TABLE_SEG,BLOCK_FREE_REGISTER_MASK,ALLOCATABLE_REGISTER_MASK
		public	REGALLOC_SCOPE_NODE,HISTORY_END_OFFSET,CODE_BLOCK_LIST_HEAD
		public	LIVE_VALUE_END,LIVE_VALUE_SPILL_END,CODE_BLOCK_LIST_TAIL
		public	LIVE_VALUE_POOL_FREE_LIST,LIVE_VALUE_POOL_USED,REG_HISTORY_POOL_FREE_LIST
		public	CURRENT_INSN_INDEX,PENDING_RESULT_REGISTER,BLOCK_CLAIMED_REG_MASK
		public	PENDING_REQUEST_COUNT,PENDING_REQUESTS,SPILLED_REQUEST_COUNT
		public	RESOLVED_REQUEST_COUNT,PENDING_REGISTER_MASK,LIVE_VALUE_POOL_SEG
		public	REG_HISTORY_POOL_SEG,FUNCTION_CLAIMED_REG_MASK,CURRENT_LINKAGE
		public	GLOBAL_SCOPE_NAMES,EMIT_INTRINSIC_SYMBOL,LINKAGE_STACK
		public	LINKAGE_STACK_POOL_SEG,CURRENT_SOURCE_FILE,FUNCTION_DEF_LINE
		public	FUNCTION_DEF_POSITION,PRAGMA_FUNC_LOOKUP_HOOK,WARNING_SWITCH_STATE
		public	DIRECTIVE_MODE,CODE_CLASS_NAME,PRAGMA_CODESEG_SEEN
		public	EVAL_EXPRESSION,VTABLE_ENTRY_PTR_TYPE,VTABLE_NEAR_FUNC_MEMBER
		public	VTABLE_FAR_FUNC_MEMBER,MEMBER_PTR_NEAR_FUNC_MEMBER,MEMBER_PTR_FAR_FUNC_MEMBER
		public	MEMBER_INIT_EXPR,SCOPE_STACK_DEPTH,TOKEN_STREAM_HANDLE
		public	INLINE_STREAM_STACK,OPERATOR_STACK_POOL,OPERATOR_STACK_OFFSET
		public	OPERATOR_STACK_DEPTH,OPERAND_LIST_HEAD,OPERAND_LIST_BASE
		public	IMPLICIT_FUNC_TYPE,CURRENT_TOKEN_FLAGS,DEBUG_TYPE_COUNTER
		public	CODEGEN_PARAM_LIST,FUNCTION_OUTER_SCOPE_BLOCK,VARIABLE_TABLE_END
		public	EMIT_OP_AF_HOOK,LINE_NUMBER_HOOK,BLOCK_JUMP_HOOK
		public	RETURN_BLOCK_WORD20_HOOK,SCOPE_EXIT_DEBUG_HOOK,OUTER_SCOPE_EXIT_VALUE
		public	SCOPE_ENTER_DEBUG_HOOK,REGISTER_HISTORY_CURSOR,BLOCK_START_HOOK
		public	SWAP_OPCODE_FLAG,EMIT_OP_B0_HOOK,EMIT_OP_76_HOOK
		public	ES_LOAD_DEFERRED,EMIT_INSTRUCTION_HOOK,ES_LOAD_DEFERRED_OPERAND
		public	SECOND_ASM_OPERAND,FIRST_OPERAND_REG,FIRST_ASM_OPERAND
		public	FWAIT_PENDING,ASM_OUTPUT_PATH,EMIT_DEPENDENCY_HOOK
		public	OUTPUT_BUFFER_POS,CODE_BYTE_POOL_SEG,OUTPUT_BUFFER_LIMIT
		public	GET_SYMBOL_KIND_HOOK,IS_BASED_POINTER_HOOK,GET_TYPE_KIND_HOOK
		public	TREE_HAS_SIDE_EFFECTS_HOOK,DATA_BYTE_POOL_SEG,DATA_BYTE_POOL_LENGTH
		public	GROUP_LIST_HEAD,LINE_MARK_LAST_FILE,SEGMENT_LIST_HEAD
		public	NAME_HOOK,ASM_TRAILER_HOOK,CODEGEN_FUNCTION_FLAGS
		public	SYMBOL_ELEMENT_KIND_HOOK,LOOP_BREAK_SCOPE,SWITCH_STATE_SCOPE
		public	FUNCTION_BODY_DEPTH,DIAG_FUNC_NAME_HIGH,BASE_PATH_POOL_SEG
		public	PACKED_EXPR_POOL_SEG,LIST_CELL_POOL_SEG,STORAGE_POOL_SEG
		public	STORAGE_RECORD_COUNT,VTABLE_ENTRY_CLASS_TYPE,NEAR_PURE_ERROR_SYMBOL
		public	FAR_PURE_ERROR_SYMBOL,VECTOR_VAPPLY_SYMBOL,VECTOR_APPLY_SYMBOL
		public	VOID_POINTER_TYPE,SETENVP_SYMBOL,SETARGV_SYMBOL
		public	INT_FAR_FUNC_TYPE,INT_NEAR_FUNC_TYPE,IMPLICIT_FUNC_PTR_TYPE
		public	RUNTIME_HELPER_FUNC_TYPE,VOID_NOARG_FUNC_TYPE,HIDDEN_RETURN_PARAM_NAME
		public	HIDDEN_RETURN_PARAM_RECORD,DOUBLE_TYPE_SIZE,DOUBLE_TYPE
		public	SHORT_TYPE,INT_TYPE_SIZE,PLAIN_CHAR_TYPE
		public	END_OF_INPUT_SEEN,PENDING_INIT_LIST,FILE_INIT_EXPR_QUEUE
		public	TOKEN_STREAM_POS,VTABLE_CLASS_LIST,TOKEN_RECORD_STREAM
		public	RECORDING_TOKENS,INLINE_TOKEN_STREAM,REPLAY_STREAM_4
		public	REPLAY_STREAM_3,REPLAY_STREAM_2,REPLAY_STREAM_1
		public	TOKEN_STREAM_POOL_SEG,TOKEN_MASK,SUPPRESS_WARNINGS_DEPTH
		public	ENUMS_AS_INT_FLAG,PARSER_RESET_BYTE_B,INLINE_OPTION_BLOCK_FLAG
		public	EXPAND_INLINES_FLAG,VTABLES_PUBLIC,VTABLES_EXTERNAL
		public	PARSER_RESET_BYTE_A,PARSER_INIT_MARK_A5,NON_CPP_CLEARED_WORD_B
		public	NON_CPP_CLEARED_WORD_A,CURRENT_SCOPE_BLOCK,CASE_ENTRY_POOL_UNIT
		public	CASE_ENTRY_POOL_USED,CODE_NODE_POOL_UNIT,CODE_NODE_POOL_USED
		public	CODE_OPERAND_POOL_UNIT,CODE_OPERAND_POOL_USED,CODE_OP_POOL_UNIT
		public	CODE_OP_POOL_USED,HEAP_RESERVE_BYTES,FUNCTION_RETURN_LABEL
		public	FUNCTION_SOURCE_POS_HIGH,FUNCTION_SOURCE_POS_LOW,FUNCTION_START_LINE
		public	FUNCTION_SOURCE_FILE,CODEGEN_RETURN_TYPE,CODEGEN_FUNCTION_SYMBOL
		public	COMPILE_FAILED,LINK_Y_FLAGS,SEARCH_LIST
		public	BREAK_POLL_COUNTER,SAVED_OPTION_BLOCK,SOURCE_FILE_LIST
		public	FINISH_COMPILATION_HOOK,COMPILE_FILE_COUNT,LINKER_Y_SWITCH_FLAGS
		public	INCLUDE_DIR_LIST,DEFINE_LIST_HEAD,DEFINE_LIST_TAIL
		public	C_UNNAMED_GLOBAL_LIST,C_HELPER_FUNC_TYPE,THUNK_POOL
		public	STARTUP_BODY_ACTIVE,EMIT_THIS_ADJUST_THUNK_HOOK,OBJ_RECORD_CURSOR
		public	SEGMENT_POOL_USED,LINE_NUMBER_POOL_SEG,SRCFILE_POOL_SEG
		public	NODE_SERIAL_COUNTER,OBJ_RECORD_HOOK,OBJ_WRITE_MODULE_HOOK
		public	STRING_LITERAL_SYMBOL_HOOK,RELOCATION_POOL_SEG,FLAG_HOOK
		public	TYPE_HOOK,SEG_DATA_BLOCK_POOL_SEG,OBJ_RECORD_CHECKSUM
		public	SCOPE_LINK10_MARK,SCOPE_LINK10_MARK_HIGH,HEAP_STATUS
		public	HEAP_HOOK_CALLSITE,HEAP_DEFAULT_OWNER_TAG,DECLARATOR_NAME_FILE
		public	DECLARATOR_NAME_LINE,DECLARATOR_NAME,PARAM_NAME
		public	PARAM_LIST_KIND,DECLARATOR_NODE_POOL_SEG,SWITCH_TABLE_LIST
		public	EMIT_LABEL_WORD_HOOK,DEFINE_NODE_LABEL_HOOK,STRING_DATA
		public	INPUT_FILE_POS,INPUT_ACTIVE,ECHO_NEXT_LINE
		public	INPUT_UNGET_CHAR,INPUT_UNGET_FLAG,BITFIELD_ALIGN_BITS
		public	MANGLED_NAME_BUFFER,FRAME_SYMBOL_MARK_HOOK,EMIT_LOCALS_DEBUG_HOOK
		public	EMIT_LOAD_DGROUP_HOOK,FRAME_PUSHED_REG_BYTES,FRAME_HEADER_SIZE
		public	STACK_BALANCE_NEEDED,CODEGEN_PARAMS_SIZE,VARIABLE_TABLE_FREE_LIST
		public	EPILOGUE_DONE_HOOK,PARAM_FRAME_BASE,LAST_LINE_MARK_ID
		public	CODE_FRAGMENT_POOL_SEG,CURRENT_CODE_FRAGMENT,OBJ_FRAGMENT_NODE_HOOK
		public	CODE_FRAGMENT_POOL_USED,CODE_BYTE_POOL_FREE_LIST,CODE_FRAGMENT_POOL_FREE_LIST
		public	OBJ_FRAGMENT_LABEL_HOOK,LOCAL_LABEL_SERIAL,FIRST_OPERAND_VALUE
		public	FIRST_OPERAND_SEG_REG,FIRST_OPERAND_INDEX_REG,SECOND_OPERAND_VALUE
		public	SECOND_OPERAND_REG,EVAL_STACK_TEMPS,EVAL_STACK_VALUES
		public	FREE_SPILL_TEMPS,FPU_SLOT_MASK,CONVERSION_FUNC_NAME
		public	ASM_MNEMONIC_FLAGS,ASM_DOT_HOOK,ASM_IDENTIFIER_HOOK
		public	ASM_INSTRUCTION_HOOK,ASM_STATEMENT_BUFFER,OPEN_FUNCTION_STATE
		public	ASM_STATEMENT_CURSOR,FNBODY_WORD_B,FNBODY_WORD_B_SAVE
		public	FNBODY_CLEARED_WORD_B,FNBODY_WORD_A,FNBODY_WORD_A_SAVE
		public	FNBODY_CLEARED_WORD_A,CALL_ARG_SPLIT_COUNT,CALL_ARG_SPLIT_HOOK
		public	CALL_KIND_HOOK,BACKEND_OUTPUT_BEGUN_FLAG,BACKEND_MODE3_TYPE
		public	PSEUDO_REG_SP_SYMBOL,PSEUDO_REG_BP_SYMBOL,TEXT_BANKS
		public	CURRENT_BANK_INDEX,BSS_CLASS_NAME,BSS_GROUP_NAME
		public	BSS_SEGMENT_NAME,BSS_SEGMENT_SEPARATE,DATA_CLASS_NAME
		public	DATA_GROUP_NAME,DATA_SEGMENT_NAME,CODE_GROUP_NAME
		public	CODE_SEGMENT_NAME,COMPILER_TABLES_INIT_FLAG,JUMP_OPT_CHANGED
		public	JUMP_OPT_KEEP_EMPTY_BLOCKS,MODULE_BASE_NAME,INIT_SEGMENT_NAME
		public	EXIT_SEGMENT_NAME,FAR_SEGMENT_SERIAL,TOKEN_TEXT
		public	EXIT_CLASS_NAME,INIT_CLASS_NAME,ALT_HOOK
		public	WORD_HOOK,LITERAL_COUNT_POSITION,DEBUG_HEADER_DONE_HOOK
		public	PENDING_EXTERN_RECORD_TYPE,CROSS_JUMP_CHANGED,LINE_NUMBER_POOL_USED
		public	SELECTED_SEGMENT_ID,SELECTED_SEGDEF_COPY,SEGMENT_LIST_TAIL
		public	SEGMENT_COUNT,GROUP_LIST_TAIL,GROUP_COUNT
		public	PEEPHOLE_STORE_STAMP,PEEPHOLE_MEMORY_STORE_STAMP,SET_SYMBOL_VARIABLE_HOOK
		public	EXPAND_INC_DEC_HOOK,REGVAR_ASSIGNED_HOOK,GET_SYMBOL_VARIABLE_HOOK
		public	SAVED_INT18_VECTOR,SAVED_INT23_VECTOR,BSS_START
		public	SAVED_INT1B_VECTOR,HEAP_SIZE_PARAS,BCC_LINE_OFFSET
		public	BCC_LINE_SEGMENT,HANDLE_RING_NODES,BSS_CLEAR_END
		public	CODEGEN_UNUSED_POOL_NINE,CODEGEN_UNUSED_POOL_EIGHT,CODEGEN_UNUSED_POOL_SEVEN
		public	CODEGEN_UNUSED_POOL_SIX,CODEGEN_UNUSED_POOL_FIVE,CODEGEN_UNUSED_POOL_FOUR
		public	CODEGEN_UNUSED_POOL_THREE,CODEGEN_UNUSED_POOL_TWO,CODEGEN_UNUSED_POOL_ONE
		public	CURRENT_OWNER_TAG,BACKEND_OWNER_TAG,FINISH_OUTPUT_HOOK
		public	BACKEND_SPARE_POOL_SEG,OUTPUT_BUFFER_SEG,OUTPUT_BUFFER_FILL
		public	MALLOC_POOL_SEG,MALLOC_POOL_LENGTH,MALLOC_POOL_LENGTH_MARK
		public	MALLOC_POOL_WORD6,SEARCH_BUFFER,DATA_BYTE_POOL_WORD6
		public	ENV_BUFFER,SAVE_SP,SAVE_SS
		public	PROGRAM_END
_BSS		segment word public 'BSS'
SAVED_INT23_VECTOR	label	byte
BSS_START	label	byte
		db	4 dup (?)
SAVED_INT18_VECTOR	label	byte
		db	4 dup (?)
SAVED_INT1B_VECTOR	label	byte
		db	4 dup (?)
CTRL_BREAK_SEEN	label	byte
		db	2 dup (?)
HEAP_SIZE_PARAS	label	byte
		db	2 dup (?)
HEAP_HOOK_CALLSITE	label	byte
		db	4 dup (?)
HANDLE_RING_NODES	label	byte
		db	512 dup (?)
HEAP_DEFAULT_OWNER_TAG	label	byte
		db	2 dup (?)
HEAP_STATUS	label	byte
		db	2 dup (?)
BCC_TREE_FLAG	label	byte
		db	2 dup (?)
PARAM_LIST_DEPTH	label	byte
		db	2 dup (?)
INLINE_STREAM_STACK	label	byte
		db	8 dup (?)
RECORDING_TOKENS	label	byte
		db	2 dup (?)
VECTOR_VNEW_SYMBOL	label	byte
		db	2 dup (?)
INIT_RECORD_POOL_SEG	label	byte
		db	8 dup (?)
DIAG_NAME_BUFFER	label	byte
		db	2 dup (?)
BCC_DEBUG_NAME	label	byte
		db	514 dup (?)
VTABLE_ENTRY_PTR_TYPE	label	byte
		db	2 dup (?)
INT_TYPE_SIZE	label	byte
		db	2 dup (?)
PENDING_DEFINITION_LIST	label	byte
		db	2 dup (?)
PENDING_INIT_LIST	label	byte
		db	2 dup (?)
INLINE_OPTION_BLOCK_FLAG	label	byte
		db	2 dup (?)
MEMBER_PTR_CLASS_TYPE	label	byte
		db	2 dup (?)
BCC_TREE_SPECIAL	label	byte
		db	2 dup (?)
CURRENT_FUNCTION_TYPE	label	byte
		db	2 dup (?)
RETURN_FORM_SEEN	label	byte
		db	2 dup (?)
ifdef	IDE
STMT_SCOPE_BLOCK	equ	byte ptr BCC_TREE_LINK-1
else
STMT_SCOPE_BLOCK	label	byte
endif
BCC_TREE_LINK	label	byte
		db	2 dup (?)
ifdef	IDE
STRUCT_RETURN_PARAM	equ	byte ptr CODE_UNREACHABLE-1
else
STRUCT_RETURN_PARAM	label	byte
endif
CODE_UNREACHABLE	label	byte
		db	1 dup (?)
STMT_NO_GOTO_OR_LABEL_FLAG	label	byte
		db	1 dup (?)
LOOP_NEST_FACTOR	label	byte
		db	2 dup (?)
ENCLOSING_STATEMENT_KIND	label	byte
		db	2 dup (?)
STATEMENT_NEST_DEPTH	label	byte
		db	2 dup (?)
CURRENT_SWITCH	label	byte
		db	6 dup (?)
SWITCH_STATE_SCOPE	label	byte
		db	11 dup (?)
ifndef	IDE
		db	1 dup (?)			; to a word: TCC.EXE only
endif
LOOP_CONTEXT	label	byte
		db	4 dup (?)
LOOP_BREAK_SCOPE	label	byte
		db	5 dup (?)
ifndef	IDE
		db	1 dup (?)			; to a word: TCC.EXE only
endif
PENDING_GOTO_LIST	label	byte
		db	2 dup (?)
LABEL_LIST_HEAD	label	byte
		db	2 dup (?)
BLOCK_NEST_LEVEL	label	byte
		db	2 dup (?)
DECL_INIT_SERIAL	label	byte
		db	2 dup (?)
OPEN_FUNCTION_STATE	label	byte
		db	2 dup (?)
CTOR_DTOR_MODE	label	byte
		db	2 dup (?)
CTOR_THIS_SYMBOL	label	byte
		db	2 dup (?)
CTOR_THIS_ASSIGNED	label	byte
		db	1 dup (?)
CTOR_CHECK_THIS_ASSIGN	label	byte
		db	1 dup (?)
PACKED_INIT_EXPR	label	byte
		db	2 dup (?)
FNBODY_WORD_A_SAVE	label	byte
		db	2 dup (?)
FNBODY_WORD_B_SAVE	label	byte
		db	2 dup (?)
CPP_BODY_END_LABEL	label	byte
		db	2 dup (?)
FUNCTION_DEF_POSITION	label	byte
		db	4 dup (?)
FUNCTION_DEF_LINE	label	byte
		db	2 dup (?)
CURRENT_SOURCE_FILE	label	byte
		db	2 dup (?)
STARTUP_BODY_ACTIVE	label	byte
		db	1 dup (?)
SAW_RETURN_WITH_VALUE	label	byte
		db	1 dup (?)
SAW_RETURN_WITHOUT_VALUE	label	byte
		db	1 dup (?)
PRAGMA_NORETVAL_PENDING	label	byte
		db	1 dup (?)
LOCAL_INIT_EXPR_LIST	label	byte
		db	2 dup (?)
VTABLE_CLASS_LIST	label	byte
		db	2 dup (?)
STRING_TOKEN_PENDING	label	byte
		db	2 dup (?)
VECTOR_APPLY_SYMBOL	label	byte
		db	2 dup (?)
VTABLE_NEAR_FUNC_MEMBER	label	byte
		db	2 dup (?)
VTABLE_FAR_FUNC_MEMBER	label	byte
		db	2 dup (?)
TOKEN_RECORD_STREAM	label	byte
		db	2 dup (?)
NEAR_PURE_ERROR_SYMBOL	label	byte
		db	2 dup (?)
FAR_PURE_ERROR_SYMBOL	label	byte
		db	2 dup (?)
EXPAND_INLINES_FLAG	label	byte
		db	2 dup (?)
NON_CPP_CLEARED_WORD_A	label	byte
		db	2 dup (?)
MEMBER_PTR_OFFSET_MEMBER	label	byte
		db	2 dup (?)
MEMBER_PTR_VINDEX_MEMBER	label	byte
		db	2 dup (?)
MEMBER_PTR_NEAR_FUNC_MEMBER	label	byte
		db	2 dup (?)
MEMBER_PTR_FAR_FUNC_MEMBER	label	byte
		db	2 dup (?)
TOKEN_STREAM_POS	label	byte
		db	2 dup (?)
VECTOR_DELETE_SYMBOL	label	byte
		db	2 dup (?)
VECTOR_VAPPLY_SYMBOL	label	byte
		db	2 dup (?)
TOKEN_STREAM_HANDLE	label	byte
		db	2 dup (?)
TOKEN_NAMES	label	byte
		db	10 dup (?)
CTOR_NAME	label	byte
		db	2 dup (?)
DTOR_NAME	label	byte
		db	98 dup (?)
CONVERSION_FUNC_NAME	label	byte
		db	24 dup (?)
EXPR_CURRENT2	label	byte
		db	56 dup (?)
HIDDEN_RETURN_PARAM_NAME	label	byte
		db	20 dup (?)
OPERATOR_DELETE_NAME	label	byte
		db	6 dup (?)
OPERATOR_NEW_NAME	label	byte
		db	12 dup (?)
THIS_NAME	label	byte
		db	2 dup (?)
VTABLE_PTR_NAME	label	byte
		db	30 dup (?)
MEMBER_PTR_DELTA_MEMBER	label	byte
		db	2 dup (?)
STORAGE_POOL_SEG	label	byte
		db	4 dup (?)
FNBODY_WORD_B	label	byte
		db	2 dup (?)
FNBODY_CLEARED_WORD_B	label	byte
		db	2 dup (?)
INLINE_BODY_QUEUE	label	byte
		db	2 dup (?)
INLINE_EXPANSION_DEPTH	label	byte
		db	2 dup (?)
END_OF_INPUT_SEEN	label	byte
		db	2 dup (?)
FAR_VOID_PTR_TYPE	label	byte
		db	2 dup (?)
LONG_TYPE	label	byte
		db	2 dup (?)
VOID_TYPE	label	byte
		db	2 dup (?)
CPP_MODE	label	byte
		db	4 dup (?)
PLAIN_CHAR_TYPE	label	byte
		db	2 dup (?)
BASE_PATH_POOL_SEG	label	byte
		db	8 dup (?)
INLINE_FUNCTION_STACK	label	byte
		db	2 dup (?)
ENUMS_AS_INT_FLAG	label	byte
		db	2 dup (?)
DOUBLE_TYPE	label	byte
		db	2 dup (?)
LINKAGE_STACK_POOL_SEG	label	byte
		db	52 dup (?)
STRUCT_BODY_TYPE	label	byte
		db	2 dup (?)
ACTIVE_LIST	label	byte
		db	2 dup (?)
TYPE_SIZE_LOW	label	byte
		db	4 dup (?)
BITFIELD_ALIGN_BITS	label	byte
		db	2 dup (?)
CLASS_KEY_TOKEN	label	byte
		db	2 dup (?)
SCOPE_STATE	label	byte
		db	2 dup (?)
CURRENT_DECLARATOR_NAME	label	byte
		db	2 dup (?)
DECLARATOR_NAME_TOKEN	label	byte
		db	2 dup (?)
SPECIAL_MEMBER_KIND	label	byte
		db	2 dup (?)
STORAGE_CLASS_TOKEN	label	byte
		db	2 dup (?)
TYPE_EXPR	label	byte
		db	2 dup (?)
MEMBER_QUALIFIER_CLASS	label	byte
		db	2 dup (?)
PARSE_FLAG2	label	byte
		db	1 dup (?)
MEMBER_DECL_FRIEND	label	byte
		db	1 dup (?)
NO_THIS_PARAMETER	label	byte
		db	1 dup (?)
MEMBER_DECL_TYPE_NAMED	label	byte
		db	1 dup (?)
RETURN_TYPE_OMITTED	label	byte
		db	1 dup (?)
ifndef	IDE
		db	1 dup (?)			; to a word: TCC.EXE only
endif
MEMBER_DECL_ATTRIBUTES	label	byte
		db	1 dup (?)
PARSE_CLASS	label	byte
		db	4 dup (?)
ifndef	IDE
		db	1 dup (?)			; to a word: TCC.EXE only
endif
CLASS_VTABLE_SIZE	label	byte
		db	2 dup (?)
EXPR_OFFSET2	label	byte
		db	2 dup (?)
SCALAR_TYPE_GRID	label	byte
		db	90 dup (?)
UNSIGNED_INT_TYPE	label	byte
		db	14 dup (?)
EMIT_INTRINSIC_SYMBOL	label	byte
		db	2 dup (?)
DOUBLE_TYPE_SIZE	label	byte
		db	4 dup (?)
CURRENT_TOKEN_RECORD	label	byte
		db	2 dup (?)
CURRENT_TOKEN_FLAGS	label	byte
		db	1 dup (?)
ifndef	IDE
		db	1 dup (?)			; to a word: TCC.EXE only
endif
CURRENT_TOKEN_FILE	label	byte
		db	2 dup (?)
CURRENT_TOKEN_LINE	label	byte
		db	2 dup (?)
CURRENT_TOKEN_LOC_WORD3	label	byte
		db	2 dup (?)
CURRENT_TOKEN_VALUE	label	byte
		db	10 dup (?)
CHAR_TYPE	label	byte
		db	2 dup (?)
CURRENT_SCOPE	label	byte
		db	2 dup (?)
TYPE_POOL	label	byte
		db	4 dup (?)
TYPE_POOL_LENGTH	label	byte
		db	2 dup (?)
TYPE_POOL_WORD6	label	byte
		db	2 dup (?)
PARSER_RESET_BYTE_A	label	byte
		db	2 dup (?)
STRING_LITERAL_SYMBOL	label	byte
		db	2 dup (?)
TEMP_ENTRY_POOL_SEG	label	byte
		db	8 dup (?)
NO_ERRORS_YET	label	byte
		db	2 dup (?)
SHORT_TYPE	label	byte
		db	2 dup (?)
LABEL_POOL_SEG	label	byte
		db	4 dup (?)
FNBODY_WORD_A	label	byte
		db	2 dup (?)
FNBODY_CLEARED_WORD_A	label	byte
		db	2 dup (?)
MAIN_SYMBOL	label	byte
		db	2 dup (?)
CONDITIONAL_ARM_DEPTH	label	byte
		db	2 dup (?)
LINKAGE_STACK	label	byte
		db	2 dup (?)
GLOBAL_SCOPE	label	byte
		db	2 dup (?)
CSYM_POOL_SEG	label	byte
		db	8 dup (?)
TEMP_DESTRUCTOR_LIST	label	byte
		db	2 dup (?)
PARSER_INIT_MARK_A5	label	byte
		db	2 dup (?)
EXPR_TEMP2	label	byte
		db	4 dup (?)
NEW_OPERATOR_SYMBOL	label	byte
		db	2 dup (?)
TEMP_NAME_COUNTER	label	byte
		db	2 dup (?)
IMPLICIT_FUNC_TYPE	label	byte
		db	2 dup (?)
INT_FAR_FUNC_TYPE	label	byte
		db	2 dup (?)
RUNTIME_HELPER_FUNC_TYPE	label	byte
		db	2 dup (?)
GLOBAL_SCOPE_NAMES	label	byte
		db	2 dup (?)
INLINE_TOKEN_STREAM	label	byte
		db	2 dup (?)
PTRDIFF_TYPE	label	byte
		db	2 dup (?)
LIST_CELL_POOL_SEG	label	byte
		db	8 dup (?)
CONS_CELL_POOL_SEG	label	byte
		db	8 dup (?)
HIDDEN_RETURN_PARAM_RECORD	label	byte
		db	2 dup (?)
VTABLES_EXTERNAL	label	byte
		db	1 dup (?)
VTABLES_PUBLIC	label	byte
		db	1 dup (?)
VTABLE_ENTRY_CLASS_TYPE	label	byte
		db	2 dup (?)
FILE_INIT_EXPR_QUEUE	label	byte
		db	2 dup (?)
EXPR_START_FLAG_MASK	label	byte
		db	2 dup (?)
CHAR_POINTER_TYPE	label	byte
		db	2 dup (?)
TYPE_LOCAL	label	byte
		db	2 dup (?)
ENUM_BODY_TREE_FLAG	label	byte
		db	2 dup (?)
PLAIN_CHAR_KIND	label	byte
		db	2 dup (?)
INT_NEAR_FUNC_TYPE	label	byte
		db	2 dup (?)
VOID_NOARG_FUNC_TYPE	label	byte
		db	2 dup (?)
BASE_LIST_SEG	label	byte
		db	8 dup (?)
SYMBOL_POOL_SEG	label	byte
		db	4 dup (?)
SCOPE_LINK10_MARK	label	byte
		db	2 dup (?)
SCOPE_LINK10_MARK_HIGH	label	byte
		db	2 dup (?)
VOID_POINTER_TYPE	label	byte
		db	2 dup (?)
IMPLICIT_FUNC_PTR_TYPE	label	byte
		db	2 dup (?)
BCC_TYPE_PTR	label	byte
		db	4 dup (?)
REPLAY_STREAM_2	label	byte
REPLAY_STREAM_1	label	byte
		db	2 dup (?)
REPLAY_STREAM_3	label	byte
		db	2 dup (?)
REPLAY_STREAM_4	label	byte
		db	2 dup (?)
FORMAL_POOL_SEG	label	byte
		db	8 dup (?)
PACKED_EXPR_POOL_SEG	label	byte
		db	8 dup (?)
CURRENT_CLASS_TYPE	label	byte
		db	2 dup (?)
WARNING_SWITCH_STATE	label	byte
		db	26 dup (?)
WARN_PRO_FLAG	label	byte
		db	34 dup (?)
TOKEN_MASK	label	byte
		db	2 dup (?)
IN_ERROR_RECOVERY	label	byte
		db	2 dup (?)
INT_NEAR_FUNC_PTR_TYPE	label	byte
		db	2 dup (?)
INT_FAR_FUNC_PTR_TYPE	label	byte
		db	2 dup (?)
CURRENT_LINKAGE	label	byte
		db	2 dup (?)
STORAGE_RECORD_COUNT	label	byte
		db	2 dup (?)
TYPE_DEBUG_ID_COUNTER	label	byte
		db	2 dup (?)
DEBUG_CLASS_INDEX_NEXT	label	byte
		db	2 dup (?)
DEBUG_MEMBER_COUNTER	label	byte
		db	2 dup (?)
PARSER_RESET_BYTE_B	label	byte
		db	2 dup (?)
DESTRUCTOR_ENTRY_SERIAL	label	byte
		db	2 dup (?)
DELETE_OPERATOR_SYMBOL	label	byte
		db	2 dup (?)
NON_CPP_CLEARED_WORD_B	label	byte
		db	2 dup (?)
CACHE_POOL	label	byte
		db	8 dup (?)
SIZE_T_TYPE	label	byte
		db	2 dup (?)
MEMBER_PTR_PAD_MEMBER	label	byte
		db	2 dup (?)
SCOPE_STACK_DEPTH	label	byte
		db	16 dup (?)
DEFAULT_CALL_CONVENTION	label	byte
		db	2 dup (?)
CACHE_HEAD	label	byte
		db	2 dup (?)
FUNCTION_BODY_DEPTH	label	byte
		db	2 dup (?)
CURRENT_TOKEN	label	byte
		db	2 dup (?)
VECTOR_NEW_SYMBOL	label	byte
		db	2 dup (?)
GLOBAL_SCOPE_TAGS	label	byte
		db	2 dup (?)
INT_TYPE	label	byte
		db	2 dup (?)
SUPPRESS_WARNINGS_DEPTH	label	byte
		db	2 dup (?)
NOT_ANSI_FLAG	label	byte
		db	2 dup (?)
SETARGV_SYMBOL	label	byte
		db	2 dup (?)
SETENVP_SYMBOL	label	byte
		db	2 dup (?)
TOKEN_STREAM_POOL_SEG	label	byte
		db	8 dup (?)
THUNK_POOL	label	byte
		db	8 dup (?)
MANGLED_NAME_BUFFER	label	byte
		db	516 dup (?)
LITERAL_COUNT_POSITION	label	byte
		db	14 dup (?)
FUNCTION_NAME_TEXT	label	byte
		db	2 dup (?)
DIAG_FUNC_NAME_HIGH	label	byte
		db	2 dup (?)
CURRENT_FILE_NAME	label	byte
		db	2 dup (?)
LOGICAL_LINE	label	byte
		db	2 dup (?)
OPERAND_LIST_BASE	label	byte
		db	2 dup (?)
OPERATOR_STACK_OFFSET	label	byte
		db	2 dup (?)
OPERATOR_STACK_POOL	label	byte
		db	8 dup (?)
OPERAND_LIST_HEAD	label	byte
		db	2 dup (?)
OPERATOR_STACK_DEPTH	label	byte
		db	4 dup (?)
MEMBER_INIT_EXPR	label	byte
		db	2 dup (?)
COMPILE_FILE_COUNT	label	byte
		db	2 dup (?)
HEAP_RESERVE_BYTES	label	byte
		db	4 dup (?)
ifdef	IDE
		public	IDE_MEMORY_LIMIT
IDE_MEMORY_LIMIT	label	byte
		db	4 dup (?)
endif
SESSION_OWNER_TAG	label	byte
		db	2 dup (?)
PRAGMA_CODESEG_SEEN	label	byte
		db	2 dup (?)
TOKEN_TEXT_BUFFER	label	byte
		db	4094 dup (?)
EMIT_LIMIT	label	byte
		db	1 dup (?)
TOKEN_LIMIT	label	byte
		db	1 dup (?)
NAME_BUFFER	label	byte
		db	34 dup (?)
C_FUNC_START_CLEARED_WORD	label	byte
		db	2 dup (?)
PENDING_POOL	label	byte
		db	14 dup (?)
MACRO_MODE	label	byte
		db	1 dup (?)
MODEL_FAR_CODE	label	byte
		db	1 dup (?)
MODEL_FAR_DATA	label	byte
		db	1 dup (?)
ifndef	IDE
		db	1 dup (?)			; to a word: TCC.EXE only
endif
CURRENT_LINE	label	byte
		db	2 dup (?)
LEX_FILE_SERIAL_NODE	label	byte
		db	2 dup (?)
MACRO_EXPANSION_DEPTH	label	byte
		db	2 dup (?)
PRAGMA_SAVEREGS_PENDING	label	byte
		db	1 dup (?)
MACRO_MARK_FC_PENDING	label	byte
		db	1 dup (?)
MACRO_NAME_UNEXPANDED	label	byte
		db	1 dup (?)
MACRO_MARK_FE_SEEN	label	byte
		db	1 dup (?)
TYPE_POOL_LENGTH_MARK	label	byte
		db	2 dup (?)
PRAGMA_ARGSUSED_PENDING	label	byte
		db	3 dup (?)
ifndef	IDE
		db	1 dup (?)			; to a word: TCC.EXE only
endif
PLAIN_INT_TYPE	label	byte
		db	2 dup (?)
STRING_CHAR_TYPE	label	byte
		db	2 dup (?)
IMPLICIT_FUNCTION_TYPE	label	byte
		db	2 dup (?)
C_HELPER_FUNC_TYPE	label	byte
		db	2 dup (?)
BACKEND_OUTPUT_BEGUN_FLAG	label	byte
		db	2 dup (?)
LOOP_BLOCK_WEIGHT	label	byte
		db	2 dup (?)
CURRENT_LOOP_CONTEXT	label	byte
		db	4 dup (?)
CURRENT_SWITCH_CONTEXT	label	byte
		db	4 dup (?)
SWITCH_CASE_LIST	label	byte
		db	2 dup (?)
SWITCH_DEFAULT_LABEL	label	byte
		db	2 dup (?)
STATEMENT_LABELED_FLAG	label	byte
		db	2 dup (?)
COMPILER_TABLES_INIT_FLAG	label	byte
		db	1 dup (?)
TOKEN_PUSHED_BACK	label	byte
		db	12 dup (?)
ifndef	IDE
		db	1 dup (?)			; to a word: TCC.EXE only
endif
BITFIELD_INIT_PENDING	label	byte
		db	2 dup (?)
BITFIELD_INIT_BITS	label	byte
		db	2 dup (?)
BITFIELD_INIT_OFFSET	label	byte
		db	3 dup (?)
C_FUNC_DEF_SET_ONLY_FLAG	label	byte
		db	15 dup (?)
C_STRING_LITERAL_SYMBOL	label	byte
		db	2 dup (?)
ifdef	IDE
		public	TASM_OBJECT_NAME
TASM_OBJECT_NAME	label	byte
		db	4 dup (?)
endif
SCOPE_POOL_SEG	label	byte
		db	4 dup (?)
PARAM_SCOPE_MARK	label	byte
		db	2 dup (?)
PARAM_SCOPE_MARK_AUX	label	byte
		db	2 dup (?)
NAME_POOL_SEG	label	byte
		db	8 dup (?)
ifdef	IDE
		public	TASM_OPTIONS
TASM_OPTIONS	label	byte
		db	4 dup (?)
		public	TASM_SOURCE_NAME
TASM_SOURCE_NAME	label	byte
		db	4 dup (?)
endif
HASH_CHAIN_LINK_SEG	label	byte
		db	8 dup (?)
SEARCH_LIST	label	byte
		db	4 dup (?)
STRING_POOL_SEG	label	byte
POOL_HASH	label	byte
		db	8 dup (?)
TEXT_BANKS	label	byte
		db	64 dup (?)
ERROR_JUMP_BUFFER	label	byte
		db	14 dup (?)
MEMBER_SEGMENT	label	byte
		db	8 dup (?)
NAME_HASH_TABLE	label	byte
		db	2048 dup (?)
OBJ_RECORD_HOOK	label	byte
		db	4 dup (?)
NEW_BITFIELD_NODE_HOOK	label	byte
		db	4 dup (?)
NEW_CONST_NODE_HOOK	label	byte
		db	4 dup (?)
NEW_EXPR_NODE_HOOK	label	byte
		db	4 dup (?)
NEW_SYMBOL_NODE_HOOK	label	byte
		db	4 dup (?)
NAME_HOOK	label	byte
		db	4 dup (?)
NEW_TEMPORARY_HOOK	label	byte
		db	4 dup (?)
RESET_EXPR_POOL_HOOK	label	byte
		db	4 dup (?)
ASM_IDENTIFIER_HOOK	label	byte
		db	4 dup (?)
CALL_ARG_SPLIT_HOOK	label	byte
		db	4 dup (?)
FLAG_HOOK	label	byte
		db	4 dup (?)
EMIT_LOCALS_DEBUG_HOOK	label	byte
		db	4 dup (?)
FINISH_COMPILATION_HOOK	label	byte
		db	4 dup (?)
TYPE_ALIGNMENT_HOOK	label	byte
		db	4 dup (?)
PRAGMA_FUNC_LOOKUP_HOOK	label	byte
		db	4 dup (?)
TREE_HAS_SIDE_EFFECTS_HOOK	label	byte
		db	4 dup (?)
EVAL_EXPRESSION	label	byte
		db	4 dup (?)
TOKEN_CONVERT	label	byte
		db	4 dup (?)
IS_BASED_POINTER_HOOK	label	byte
		db	8 dup (?)
CALL_KIND_HOOK	label	byte
		db	4 dup (?)
BEGIN_BACKEND_OUTPUT_HOOK	label	byte
		db	4 dup (?)
GET_TYPE_FLAGS_ALT_HOOK	label	byte
		db	4 dup (?)
MODE_HOOK	label	byte
		db	4 dup (?)
DEBUG_HEADER_DONE_HOOK	label	byte
		db	4 dup (?)
OBJ_FRAGMENT_LABEL_HOOK	label	byte
		db	4 dup (?)
OBJ_FRAGMENT_NODE_HOOK	label	byte
		db	4 dup (?)
SYMBOL_INDEX_HOOK	label	byte
		db	4 dup (?)
ASM_TRAILER_HOOK	label	byte
		db	4 dup (?)
OBJ_WRITE_MODULE_HOOK	label	byte
		db	4 dup (?)
ASM_DOT_HOOK	label	byte
		db	4 dup (?)
ASM_INSTRUCTION_HOOK	label	byte
		db	4 dup (?)
EXPAND_COMPOUND_ASSIGN_HOOK	label	byte
		db	4 dup (?)
EXPAND_INC_DEC_HOOK	label	byte
		db	4 dup (?)
GET_SYMBOL_SEGMENT_HOOK	label	byte
		db	4 dup (?)
FRAME_SYMBOL_MARK_HOOK	label	byte
		db	4 dup (?)
SET_SYMBOL_OFFSET_HOOK	label	byte
		db	4 dup (?)
SET_SYMBOL_SEGMENT_HOOK	label	byte
		db	4 dup (?)
REGVAR_ASSIGNED_HOOK	label	byte
		db	4 dup (?)
SET_SYMBOL_VARIABLE_HOOK	label	byte
		db	4 dup (?)
DECLARE_NAMED_GLOBAL_HOOK	label	byte
		db	4 dup (?)
GET_SYMBOL_KIND_HOOK	label	byte
		db	4 dup (?)
STRING_LITERAL_SYMBOL_HOOK	label	byte
		db	4 dup (?)
DECAY_TO_POINTER_HOOK	label	byte
		db	4 dup (?)
GET_TYPE_KIND_HOOK	label	byte
		db	4 dup (?)
SYMBOL_ELEMENT_KIND_HOOK	label	byte
		db	4 dup (?)
SIZE_OF_TYPE_CHECKED_HOOK	label	byte
		db	4 dup (?)
TYPE_HOOK	label	byte
		db	4 dup (?)
GET_SYMBOL_VARIABLE_HOOK	label	byte
		db	4 dup (?)
DEFINE_LIST_TAIL	label	byte
		db	4 dup (?)
DEFINE_LIST_HEAD	label	byte
		db	4 dup (?)
INCLUDE_DIR_LIST	label	byte
		db	4 dup (?)
CONTEXT_PTR	label	byte
		db	2 dup (?)
DECLARATOR_NODE_POOL_SEG	label	byte
		db	8 dup (?)
EXPR_POOL_SEG	label	byte
		db	4 dup (?)
EXPR_POOL_UNIT	label	byte
		db	2 dup (?)
EXPR_POOL_USED	label	byte
		db	2 dup (?)
SRCFILE_POOL_SEG	label	byte
		db	4 dup (?)
SEGMENT_POOL_USED	label	byte
		db	4 dup (?)
C_PARAM_POOL_SEG	label	byte
		db	8 dup (?)
SAVED_OPTION_BLOCK	label	byte
		db	134 dup (?)
SOURCE_FILE_LIST	label	byte
		db	2 dup (?)
C_DECL_SCOPE	label	byte
		db	2 dup (?)
CURRENT_BANK_INDEX	label	byte
		db	2 dup (?)
LINE_RECORD	label	byte
		db	6 dup (?)
DIRECTIVE_MODE	label	byte
		db	2 dup (?)
TOKEN_POSITION	label	byte
		db	4 dup (?)
POOL_A		label	byte
		db	2 dup (?)
POOL_A_STEP	label	byte
		db	2 dup (?)
POOL_A_UNIT	label	byte
		db	1 dup (?)
LINKER_Y_SWITCH_FLAGS	label	byte
		db	1 dup (?)
POOL_A_USED	label	byte
		db	2 dup (?)
TOKEN_POOL	label	byte
		db	2 dup (?)
TOKEN_POOL_STEP	label	byte
		db	2 dup (?)
TOKEN_POOL_UNIT	label	byte
		db	2 dup (?)
TOKEN_POOL_USED	label	byte
		db	6 dup (?)
CHAR_CLASS_PTR	label	byte
		db	2 dup (?)
TOKEN_PTR	label	byte
		db	2 dup (?)
PENDING_STRING_TEXT	label	byte
		db	2 dup (?)
ifdef	IDE
		public	LINES_COMPILED
LINES_COMPILED	label	byte
		db	2 dup (?)
endif
LINE_POOL	label	byte
		db	2 dup (?)
LINE_POOL_STEP	label	byte
		db	2 dup (?)
CONDITION_MARK	label	byte
		db	2 dup (?)
CONDITION_STATE	label	byte
		db	2 dup (?)
TOKEN_TYPE	label	byte
		db	2 dup (?)
TOKEN_AUX	label	byte
		db	1 dup (?)
ifndef	IDE
		db	1 dup (?)			; to a word: TCC.EXE only
endif
TOKEN_FILE_NODE	label	byte
		db	2 dup (?)
TOKEN_LINE	label	byte
		db	2 dup (?)
TOKEN_LENGTH	label	byte
		db	2 dup (?)
TOKEN_CONST_VALUE	label	byte
		db	10 dup (?)
CONTEXT_SEG	label	byte
		db	2 dup (?)
CONTEXT_SEG_STEP	label	byte
		db	2 dup (?)
CONTEXT_SEG_UNIT	label	byte
		db	2 dup (?)
CONTEXT_SEG_USED	label	byte
		db	2 dup (?)
INPUT_ACTIVE	label	byte
		db	2 dup (?)
FREE_MACRO_CONTEXT_LIST	label	byte
		db	2 dup (?)
INPUT_UNGET_FLAG	label	byte
		db	2 dup (?)
CURRENT_FILE_CONTEXT	label	byte
		db	2 dup (?)
LEXER_INIT_CLEARED_WORD	label	byte
		db	2 dup (?)
INPUT_UNGET_CHAR	label	byte
		db	2 dup (?)
STRING_DATA	label	byte
		db	2 dup (?)
INPUT_LIMIT	label	byte
		db	2 dup (?)
INPUT_FILE_POS	label	byte
		db	4 dup (?)
INPUT_INDEX	label	byte
		db	2 dup (?)
ECHO_NEXT_LINE	label	byte
		db	2 dup (?)
INPUT_BUFFER	label	byte
		db	2 dup (?)
CURRENT_SYMBOL	label	byte
		db	2 dup (?)
BREAK_POLL_COUNTER	label	byte
		db	2 dup (?)
CURRENT_TIME	label	byte
		db	4 dup (?)
COMPILE_FAILED	label	byte
		db	2 dup (?)
CURRENT_DATE	label	byte
		db	4 dup (?)
LINK_Y_FLAGS	label	byte
		db	26 dup (?)
TOKEN_TEXT	label	byte
		db	6 dup (?)
CODE_SEGMENT_NAME	label	byte
		db	2 dup (?)
BSS_GROUP_NAME	label	byte
		db	2 dup (?)
DATA_BSS_GROUPS_DIFFER	label	byte
		db	2 dup (?)
INIT_SEGMENT_NAME	label	byte
		db	2 dup (?)
CODE_GROUP_NAME	label	byte
		db	2 dup (?)
BSS_SEGMENT_SEPARATE	label	byte
		db	2 dup (?)
BSS_CLASS_NAME	label	byte
		db	2 dup (?)
INIT_CLASS_NAME	label	byte
		db	2 dup (?)
CODE_CLASS_NAME	label	byte
		db	2 dup (?)
MODULE_BASE_NAME	label	byte
		db	10 dup (?)
PSEUDO_REG_BP_SYMBOL	label	byte
		db	2 dup (?)
PSEUDO_REG_SP_SYMBOL	label	byte
		db	2 dup (?)
DATA_SEGMENT_NAME	label	byte
		db	2 dup (?)
EXIT_SEGMENT_NAME	label	byte
		db	2 dup (?)
DATA_GROUP_NAME	label	byte
		db	2 dup (?)
BACKEND_MODE3_TYPE	label	byte
		db	2 dup (?)
EXIT_CLASS_NAME	label	byte
		db	2 dup (?)
DATA_CLASS_NAME	label	byte
		db	2 dup (?)
BSS_SEGMENT_NAME	label	byte
		db	2 dup (?)
FAR_SEGMENT_SERIAL	label	byte
		db	2 dup (?)
MALLOC_POOL_SEG	label	byte
		db	4 dup (?)
MALLOC_POOL_LENGTH	label	byte
		db	2 dup (?)
MALLOC_POOL_WORD6	label	byte
		db	2 dup (?)
MALLOC_POOL_LENGTH_MARK	label	byte
		db	2 dup (?)
BCC_LINE_OFFSET	label	byte
		db	2 dup (?)
BCC_LINE_SEGMENT	label	byte
		db	2 dup (?)
PENDING_EXTERN_RECORD_TYPE	label	byte
		db	2 dup (?)
ASM_MNEMONIC_FLAGS	label	byte
		db	1 dup (?)
ASM_STATEMENT_BUFFER	label	byte
		db	513 dup (?)
ASM_STATEMENT_CURSOR	label	byte
		db	4 dup (?)
CALL_ARGUMENT_NUMBER	label	byte
		db	2 dup (?)
CALL_FUNCTION_EXPR	label	byte
		db	2 dup (?)
C_UNNAMED_GLOBAL_LIST	label	byte
		db	2 dup (?)
C_GLOBAL_SCOPE	label	byte
		db	2 dup (?)
C_FUNCTION_NAME_BUFFER	label	byte
		db	34 dup (?)
C_FUNCTION_SCOPE	label	byte
		db	2 dup (?)
C_OLD_STYLE_PARAM_LIST	label	byte
		db	2 dup (?)
PARAM_NAME	label	byte
		db	2 dup (?)
C_DECL_CALL_CONVENTION	label	byte
		db	2 dup (?)
C_DECL_DISTANCE	label	byte
		db	2 dup (?)
C_DECLARATOR_NAME	label	byte
		db	2 dup (?)
C_DECL_STORAGE_CLASS	label	byte
		db	2 dup (?)
C_DECL_SOURCE_LINE	label	byte
		db	2 dup (?)
C_DECL_START_POSITION	label	byte
		db	2 dup (?)
C_DECL_START_POSITION_HIGH	label	byte
		db	2 dup (?)
C_CURRENT_FUNCTION_SYMBOL	label	byte
		db	2 dup (?)
C_DECL_SYMBOL_FLAGS	label	byte
		db	2 dup (?)
C_DECL_SOURCE_FILE	label	byte
		db	2 dup (?)
C_DECL_MODIFIERS	label	byte
		db	4 dup (?)
DECLARATOR_NAME	label	byte
		db	2 dup (?)
PARAM_LIST_KIND	label	byte
		db	2 dup (?)
DECLARATOR_NAME_LINE	label	byte
		db	2 dup (?)
DECLARATOR_NAME_FILE	label	byte
		db	2 dup (?)
OUTPUT_BUFFER_FILL	label	byte
		db	2 dup (?)
CURRENT_OWNER_TAG	label	byte
		db	2 dup (?)
OUTPUT_BUFFER_SEG	label	byte
		db	2 dup (?)
ERROR_COUNT	label	byte
		db	2 dup (?)
ASM_OUTPUT_PATH	label	byte
		db	2 dup (?)
BACKEND_OWNER_TAG	label	byte
		db	2 dup (?)
BACKEND_SPARE_POOL_SEG	label	byte
		db	8 dup (?)
BSS_SEGMENT_ID	label	byte
		db	2 dup (?)
FLOW_BLOCK_POOL_SEG	label	byte
		db	4 dup (?)
CODE_NODE_POOL_UNIT	label	byte
		db	2 dup (?)
CODE_NODE_POOL_USED	label	byte
		db	2 dup (?)
CODE_SEGMENT_ID	label	byte
		db	2 dup (?)
REG_HISTORY_POOL_SEG	label	byte
		db	4 dup (?)
HISTORY_END_OFFSET	label	byte
		db	2 dup (?)
REG_HISTORY_POOL_FREE_LIST	label	byte
		db	2 dup (?)
VARIABLE_TABLE_SEG	label	byte
		db	4 dup (?)
VARIABLE_TABLE_END	label	byte
		db	2 dup (?)
VARIABLE_TABLE_FREE_LIST	label	byte
		db	2 dup (?)
DEFAULT_CODE_SEGMENT_ID	label	byte
		db	2 dup (?)
CODE_OP_POOL_SEG	label	byte
		db	4 dup (?)
CODE_OP_POOL_UNIT	label	byte
		db	2 dup (?)
CODE_OP_POOL_USED	label	byte
		db	2 dup (?)
CASE_ENTRY_POOL_SEG	label	byte
		db	4 dup (?)
CASE_ENTRY_POOL_UNIT	label	byte
		db	2 dup (?)
CASE_ENTRY_POOL_USED	label	byte
		db	2 dup (?)
POOL_E		label	byte
		db	2 dup (?)
POOL_E_STEP	label	byte
		db	2 dup (?)
POOL_E_UNIT	label	byte
		db	2 dup (?)
POOL_E_USED	label	byte
		db	2 dup (?)
CODE_OPERAND_POOL_SEG	label	byte
		db	4 dup (?)
CODE_OPERAND_POOL_UNIT	label	byte
		db	2 dup (?)
CODE_OPERAND_POOL_USED	label	byte
		db	2 dup (?)
POOL_F		label	byte
		db	2 dup (?)
POOL_F_STEP	label	byte
		db	2 dup (?)
POOL_F_UNIT	label	byte
		db	2 dup (?)
POOL_F_USED	label	byte
		db	2 dup (?)
DATA_BYTE_POOL_SEG	label	byte
		db	4 dup (?)
DATA_BYTE_POOL_LENGTH	label	byte
		db	2 dup (?)
DATA_BYTE_POOL_WORD6	label	byte
		db	2 dup (?)
LINE_NUMBER_POOL_SEG	label	byte
		db	4 dup (?)
LINE_NUMBER_POOL_USED	label	byte
		db	4 dup (?)
LIVE_VALUE_POOL_SEG	label	byte
		db	4 dup (?)
LIVE_VALUE_POOL_USED	label	byte
		db	2 dup (?)
LIVE_VALUE_POOL_FREE_LIST	label	byte
		db	2 dup (?)
DATA_SEGMENT_ID	label	byte
		db	2 dup (?)
NODE_SERIAL_COUNTER	label	byte
		db	2 dup (?)
DEBUG_TYPE_COUNTER	label	byte
		db	2 dup (?)
SELECTED_SEGMENT_ID	label	byte
		db	2 dup (?)
SEGMENT_COUNT	label	byte
		db	2 dup (?)
CODE_OUTPUT_FLAGS	label	byte
		db	2 dup (?)
CODEGEN_FUNCTION_SYMBOL	label	byte
		db	2 dup (?)
FUNCTION_CODE_SEGMENT	label	byte
		db	2 dup (?)
FUNCTION_SOURCE_FILE	label	byte
		db	2 dup (?)
FUNCTION_START_LINE	label	byte
		db	2 dup (?)
FUNCTION_SOURCE_POS_LOW	label	byte
		db	2 dup (?)
FUNCTION_SOURCE_POS_HIGH	label	byte
		db	2 dup (?)
CODE_BLOCK_LIST_HEAD	label	byte
		db	2 dup (?)
CODE_BLOCK_LIST_TAIL	label	byte
		db	2 dup (?)
FUNCTION_RETURN_LABEL	label	byte
		db	2 dup (?)
FRAME_LOCALS_SIZE	label	byte
		db	2 dup (?)
CODEGEN_PARAMS_SIZE	label	byte
		db	2 dup (?)
FRAME_HEADER_SIZE	label	byte
		db	2 dup (?)
FUNCTION_OUTER_SCOPE_BLOCK	label	byte
		db	2 dup (?)
CODEGEN_RETURN_TYPE	label	byte
		db	2 dup (?)
CODEGEN_PARAM_LIST	label	byte
		db	2 dup (?)
CODEGEN_CALL_CONV	label	byte
		db	1 dup (?)
ifndef	IDE
		db	1 dup (?)			; to a word: TCC.EXE only
endif
CODEGEN_FUNCTION_FLAGS	label	byte
		db	2 dup (?)
FUNCTION_SERIAL	label	byte
		db	2 dup (?)
CURRENT_CODE_BLOCK	label	byte
		db	2 dup (?)
CODE_OP_NEXT_INDEX	label	byte
		db	2 dup (?)
CODEGEN_USED_REG_MASK	label	byte
		db	2 dup (?)
FUNCTION_CLAIMED_REG_MASK	label	byte
		db	2 dup (?)
FPU_SLOT_MASK	label	byte
		db	4 dup (?)
LIVE_VALUE_SPILL_END	label	byte
		db	2 dup (?)
LIVE_VALUE_END	label	byte
		db	2 dup (?)
CURRENT_SCOPE_BLOCK	label	byte
		db	6 dup (?)
JUMP_OPT_KEEP_EMPTY_BLOCKS	label	byte
		db	2 dup (?)
JUMP_OPT_CHANGED	label	byte
		db	2 dup (?)
RESOLVED_REQUEST_COUNT	label	byte
		db	2 dup (?)
CURRENT_INSN_INDEX	label	byte
		db	2 dup (?)
BLOCK_CLAIMED_REG_MASK	label	byte
		db	2 dup (?)
ALLOCATABLE_REGISTER_MASK	label	byte
		db	4 dup (?)
REGALLOC_SCOPE_NODE	label	byte
		db	4 dup (?)
PENDING_REQUESTS	label	byte
		db	50 dup (?)
PENDING_REGISTER_MASK	label	byte
		db	2 dup (?)
BLOCK_FREE_REGISTER_MASK	label	byte
		db	4 dup (?)
PENDING_RESULT_REGISTER	label	byte
		db	2 dup (?)
PENDING_REQUEST_COUNT	label	byte
		db	2 dup (?)
SPILLED_REQUEST_COUNT	label	byte
		db	2 dup (?)
CROSS_JUMP_CHANGED	label	byte
		db	2 dup (?)
PEEPHOLE_STORE_STAMP	label	byte
		db	98 dup (?)
PEEPHOLE_MEMORY_STORE_STAMP	label	byte
		db	2 dup (?)
CODEGEN_UNUSED_POOL_NINE	label	byte
		db	8 dup (?)
EMIT_DEPENDENCY_HOOK	label	byte
		db	4 dup (?)
DEFINE_SYMBOL_HERE_HOOK	label	byte
		db	4 dup (?)
ALIGN_OUTPUT_HOOK	label	byte
		db	4 dup (?)
STREAM_HOOK	label	byte
		db	4 dup (?)
RESERVE_BYTES_HOOK	label	byte
		db	4 dup (?)
BYTE_HOOK	label	byte
		db	4 dup (?)
WORD_HOOK	label	byte
		db	4 dup (?)
ALT_HOOK	label	byte
		db	4 dup (?)
FINISH_OUTPUT_HOOK	label	byte
		db	4 dup (?)
LINE_NUMBER_HOOK	label	byte
		db	4 dup (?)
EMIT_INSTRUCTION_HOOK	label	byte
		db	4 dup (?)
SCOPE_ENTER_DEBUG_HOOK	label	byte
		db	4 dup (?)
SCOPE_EXIT_DEBUG_HOOK	label	byte
		db	4 dup (?)
EMIT_LOAD_DGROUP_HOOK	label	byte
		db	4 dup (?)
EPILOGUE_DONE_HOOK	label	byte
		db	4 dup (?)
BLOCK_START_HOOK	label	byte
		db	4 dup (?)
BLOCK_JUMP_HOOK	label	byte
		db	4 dup (?)
EMIT_LABEL_WORD_HOOK	label	byte
		db	4 dup (?)
DEFINE_NODE_LABEL_HOOK	label	byte
		db	4 dup (?)
RETURN_BLOCK_WORD20_HOOK	label	byte
		db	4 dup (?)
EMIT_OP_AF_HOOK	label	byte
		db	4 dup (?)
EMIT_OP_B0_HOOK	label	byte
		db	4 dup (?)
EMIT_OP_76_HOOK	label	byte
		db	4 dup (?)
EMIT_THIS_ADJUST_THUNK_HOOK	label	byte
		db	4 dup (?)
CODEGEN_UNUSED_POOL_ONE	label	byte
		db	8 dup (?)
CODEGEN_UNUSED_POOL_TWO	label	byte
		db	8 dup (?)
CODE_BYTE_POOL_SEG	label	byte
		db	2 dup (?)
OUTPUT_BUFFER_LIMIT	label	byte
		db	2 dup (?)
OUTPUT_BUFFER_POS	label	byte
		db	2 dup (?)
CODE_BYTE_POOL_FREE_LIST	label	byte
		db	2 dup (?)
CODE_FRAGMENT_POOL_SEG	label	byte
		db	4 dup (?)
CODE_FRAGMENT_POOL_USED	label	byte
		db	2 dup (?)
CODE_FRAGMENT_POOL_FREE_LIST	label	byte
		db	2 dup (?)
CODEGEN_UNUSED_POOL_EIGHT	label	byte
		db	8 dup (?)
SEG_DATA_BLOCK_POOL_SEG	label	byte
		db	8 dup (?)
CODEGEN_UNUSED_POOL_FIVE	label	byte
		db	8 dup (?)
CODEGEN_UNUSED_POOL_THREE	label	byte
		db	8 dup (?)
CODEGEN_UNUSED_POOL_SIX	label	byte
		db	8 dup (?)
CODEGEN_UNUSED_POOL_SEVEN	label	byte
		db	8 dup (?)
RELOCATION_POOL_SEG	label	byte
		db	8 dup (?)
CODEGEN_UNUSED_POOL_FOUR	label	byte
		db	8 dup (?)
SEGDEF_POOL_SEG	label	byte
		db	10 dup (?)
SEGMENT_LIST_HEAD	label	byte
		db	2 dup (?)
SEGMENT_LIST_TAIL	label	byte
		db	2 dup (?)
SELECTED_SEGDEF_ENTRY	label	byte
		db	2 dup (?)
SELECTED_SEGDEF_COPY	label	byte
		db	2 dup (?)
GROUP_LIST_HEAD	label	byte
		db	2 dup (?)
GROUP_LIST_TAIL	label	byte
		db	2 dup (?)
GROUP_COUNT	label	byte
		db	2 dup (?)
ASM_OUTPUT_FLAGS	label	byte
		db	2 dup (?)
PARAM_FRAME_BASE	label	byte
		db	2 dup (?)
FWAIT_PENDING	label	byte
		db	1 dup (?)
ES_LOAD_DEFERRED	label	byte
		db	4 dup (?)
STACK_BALANCE_NEEDED	label	byte
		db	1 dup (?)
FRAME_PUSHED_REG_BYTES	label	byte
		db	4 dup (?)
CALL_ARG_SPLIT_COUNT	label	byte
		db	2 dup (?)
EVAL_STACK_VALUES	label	byte
		db	2 dup (?)
EVAL_STACK_TEMPS	label	byte
		db	398 dup (?)
FREE_SPILL_TEMPS	label	byte
		db	200 dup (?)
SWAP_OPCODE_FLAG	label	byte
		db	2 dup (?)
OUTER_SCOPE_EXIT_VALUE	label	byte
		db	2 dup (?)
REGISTER_HISTORY_CURSOR	label	byte
		db	2 dup (?)
SWITCH_TABLE_LIST	label	byte
		db	2 dup (?)
LOCAL_LABEL_SERIAL	label	byte
		db	2 dup (?)
CURRENT_CODE_FRAGMENT	label	byte
		db	2 dup (?)
LAST_LINE_MARK_ID	label	byte
		db	2 dup (?)
ES_LOAD_DEFERRED_OPERAND	label	byte
		db	10 dup (?)
FIRST_ASM_OPERAND	label	byte
		db	2 dup (?)
FIRST_OPERAND_SEG_REG	label	byte
		db	1 dup (?)
FIRST_OPERAND_INDEX_REG	label	byte
		db	1 dup (?)
FIRST_OPERAND_REG	label	byte
		db	1 dup (?)
ifndef	IDE
		db	1 dup (?)			; to a word: TCC.EXE only
endif
FIRST_OPERAND_VALUE	label	byte
		db	4 dup (?)
SECOND_ASM_OPERAND	label	byte
		db	4 dup (?)
SECOND_OPERAND_REG	label	byte
		db	1 dup (?)
ifndef	IDE
		db	1 dup (?)			; to a word: TCC.EXE only
endif
SECOND_OPERAND_VALUE	label	byte
		db	14 dup (?)
OBJ_RECORD_CURSOR	label	byte
		db	2 dup (?)
OBJ_RECORD_CHECKSUM	label	byte
		db	2 dup (?)
LINE_MARK_LAST_FILE	label	byte
		db	2 dup (?)
SAVE_SS		label	byte
		db	2 dup (?)
SAVE_SP		label	byte
		db	2 dup (?)
ENV_BUFFER	label	byte
		db	128 dup (?)
SEARCH_BUFFER	label	byte
		db	128 dup (?)
_BSS		ends
_BSSEND		segment byte public 'BSSEND'
BSS_CLEAR_END	label	byte
_BSSEND		ends
_STACK		segment para stack 'STACK'
		db	6144 dup (?)
_STACK		ends
ENDSEG		segment para public 'ENDSEG'
PROGRAM_END	label	byte
ENDSEG		ends
		end
