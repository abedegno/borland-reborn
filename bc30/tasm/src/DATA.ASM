; DATA.ASM: the second part of TASM's data (DGROUP): the tables of statements and keywords, the
; variables (BSS) and the stack (STK). TABLES.ASM has the first part.
;
; A byte 2 and a number in a message stand for a fragment of text that many messages have in common
; (MESSAGE_FRAGMENTS). A keyword is its length and its letters, or 80h more than one character.
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286
	locals
	include	RECORDS.INC
CODE0	segment byte public 'CODE'
CODE0	ends
DATA	segment byte public 'DATA'
DATA	ends
BSS	segment byte public 'BSS'
BSS	ends
STK	segment byte stack 'STACK'
STK	ends
DGROUP	group	DATA,BSS,STK
	public	ANON_LABEL_COUNTER, ANOTHER_PASS_NEEDED, ARG_DEFAULT_NAME, ARG_DELIMITER
	public	ARG_FRAME_START, ARG_POINTER, ARG_TEXT_DEST, ASSEMBLY_ACTIVE, ASSEMBLY_FAILED
	public	ASSEMBLY_FATAL, BANNER_FIELD, BANNER_FIELD_BUFFER, BANNER_FIELD_WIDTH
	public	BANNER_STRING_PTR, BUFFERED_SOURCE_HEAD, BUFFERED_SOURCE_TAIL, CALLPROC_NAME
	public	CHAR_CLASSES, COMDEF_DATA_TYPE, COMDEF_LENGTH, COMMAND_TAIL_PTR, COMM_DISTANCE
	public	COND_DEPTH, COND_FALSE_LEVEL, COND_TRUE_LEVEL, CONSOLE_FLAGS, COUNTRY_INFO
	public	CPU_EQU_VALUE_TEXT, CURRENT_DATA_LIST, CURRENT_OPTION_SET, CURRENT_PROC
	public	CURRENT_SEGMENT, CURRENT_STRUCTURE, DATA_DEBUG_TYPE_INDEX, DATA_FIRST_TOKEN_HANDLER
	public	DATA_ITEM_COUNT, DATA_NAME_SYMBOL, DATA_OFFSET, DATA_RECORD_SEGMENT, DATA_RECORD_START
	public	DATA_RUN_END, DATA_RUN_START, DATA_SEGMENT_INDEX, DATA_TYPE_CODE, DATA_TYPE_SYMBOL
	public	DATA_UNINIT_HANDLER, DATA_VALUE_HANDLER, DATA_VALUE_KIND, DATE_EQU_FIELD2
	public	DATE_EQU_FIELD3, DATE_EQU_SEPARATOR1, DATE_EQU_SEPARATOR2, DATE_EQU_TEXT, DATE_TEXT
	public	DEBUG_ENTRY_BLOCK, DEFAULT_SEGMENT_REG, DELETE_OBJECT_FILE, DEPTH_FIELD
	public	DEPTH_FIELD_GAP, DEPTH_FIELD_WIDTH, DEST_WRITTEN_FLAG, DUP_REPEAT_COUNT, DUP_STACK
	public	EMITTED_BYTES, EMITTED_COUNT, EMU_FIDRQQ, EMU_FIWRQQ, ENCODER_CODE, END_NAME, END_SEEN
	public	ENVIRONMENT_SEGMENT, EPILOG_HANDLERS, EPILOG_LOCALS_LINES, EPILOG_WINDOWS_LINES
	public	EQU_START_POS, ERRORS_HELD_OFF, ERRORS_TO_REPORT, ERROR_LINE, ERROR_LIST_HEAD
	public	ERROR_LIST_TAIL, ERROR_MERGE_POS, ERROR_PRINT_ROUTINE, EXIT_CODE, EXPR_STACK_LIMIT
	public	EXTERNAL_INDEX_COUNT, FATAL_ERROR_CODE, FATAL_EXIT_SP, FILENAME_EQU_NAME
	public	FILENAME_EQU_TEXT, FILES_ASSEMBLED, FILE_ERROR_COUNT, FILE_WARNING_COUNT, FIND_DATA
	public	FIRST_HANDLE_TABLE, FIRST_OPTION_SET, FIRST_REGISTER_SYMBOL, FIRST_TYPE_SYMBOL
	public	FOR_EACH_SYMBOL_ROUTINE, FOUND_NAME, FRAME_OFFSET, FREE_LIST, FREE_MEMORY_PARAS
	public	FREE_MEMORY_SEGMENT, GROUP_INDEX_COUNT, HANDLE_FREE_LIST, HASH_SLOTS_LEFT
	public	HASH_SLOT_MASK, HASH_TABLE_PARAS, HASH_TABLE_SEG, HASH_TABLE_SIZE, HASH_TABLE_SLOTS
	public	IDEAL_FIRST_KEYWORD, INCLUDE_FILE_PATH, INCLUDE_FIND_DATA, INCLUDE_NAME_PART
	public	INCLUDE_PATH_HEAD, INCLUDE_PATH_TAIL, INIT_MEMBER_COUNT, INIT_MEMBER_SIZE
	public	INIT_MEMORY_FLAGS, INIT_STRUC_TYPE, INIT_TOKEN_POS, INIT_VALUE_LEFT
	public	ITEM_BRACKET_COUNT, ITEM_COUNT, ITEM_COUNT_GIVEN, ITEM_NAME_SYMBOL, ITEM_NAME_TOKEN
	public	ITEM_PTR_KIND, ITEM_TYPE_CODE, ITEM_TYPE_STRUC, ITEM_TYPE_SYMBOL, KEPT_OPERAND_LEFT
	public	KEPT_OPERAND_NEXT, KEYWORD_DATA_AREA, KIND_ITEM_WRITTEN, KW_ABS, KW_AND, KW_CODEPTR
	public	KW_COLON, KW_COMMA, KW_DATAPTR, KW_DB, KW_DD, KW_DOLLAR, KW_DOT, KW_DOT_TYPE, KW_DUP
	public	KW_DW, KW_EQUALS, KW_HIGH, KW_LARGE, KW_LBRACKET, KW_LOW, KW_LPAREN, KW_MINUS, KW_NOT
	public	KW_NOTHING, KW_OFFSET, KW_OR, KW_PLUS, KW_PROC, KW_PTR, KW_RBRACKET, KW_RPAREN
	public	KW_SHORT, KW_SMALL, KW_ST, KW_SYMTYPE, KW_TYPE, KW_USES, KW_XOR, LANGUAGE_SLOTS
	public	LAST_HANDLE_TABLE, LEFT_OPERAND, LEXER_FLAGS, LIDATA_BLOCK_HEADER, LIDATA_LEAF_HEADER
	public	LIDATA_RECORD_OPEN, LINES_ODD_EPILOG, LINES_RECORD_OPEN, LINE_BUFFER
	public	LINE_FULLY_TOKENIZED, LINE_GROUP, LINE_NUMBER, LINE_OFFSET, LINE_SCAN_POS
	public	LINE_SEGMENT, LINE_SOURCE, LINE_SOURCE_FILE, LINE_START_LOCATION, LINE_STATUS_FLAGS
	public	LINE_STREAM_BLOCK, LINNUM_GROUP_INDEX, LINUM_FIELD, LISTCTL_DEPTH, LISTING_CODE_AREA
	public	LISTING_CONTROL_STACK, LISTING_DATA_AREA, LISTING_FILE_COUNT, LISTING_FILE_OPEN
	public	LISTING_FLAGS, LIST_AT_PAGE_TOP, LIST_BANNER_PTR, LIST_BUFFER_BYTES, LIST_BUFFER_PARAS
	public	LIST_CODE_FIELD, LIST_ERROR_FIELD, LIST_FILE_HANDLE, LIST_FILE_NAME
	public	LIST_FILE_NAME_PTR, LIST_FIXUP_MARK, LIST_LINE_CONTINUES, LIST_LINE_NUMBER
	public	LIST_LINE_START, LIST_LINE_UNLISTED, LIST_OUT_POS, LIST_PAGE_LENGTH, LIST_PAGE_LINES
	public	LIST_PAGE_NUMBER, LIST_PAGE_WIDTH, LIST_SECTION_NUMBER, LIST_SOURCE_NAME_PTR
	public	LIST_TAB_SIZE, LIST_TEXT_FIELD, LIST_VALUE, LNAMES_INDEX_COUNT, LOCAL_PREFIX
	public	LOCAL_SCOPE_PROC, LOCATION_CHANGED, LOCATION_COUNTER, LOCATION_LISTED
	public	MACRO_ARGS_LENGTH, MACRO_BLOCK, MACRO_KEYWORDS, MACRO_LINE_START, MACRO_LINE_TOKEN_POS
	public	MACRO_NESTING, MASM_KEYWORD_LIMIT, MAX_PASSES, MAX_RECORDED_ERRORS
	public	MAX_RECORDED_MESSAGES, MESSAGES_TO_REPORT, MIDDLE_OPERAND, MODEL_AND_LANGUAGE
	public	MODEL_PROLOG_TYPE, MODEL_TEXT, MODE_FLAGS, MODULE_NAME, MODULE_NAME_PTR
	public	MULTIPLY_SLOTS, NAMED_KEYWORDS, NAMED_KEYWORD_COUNT, NAMED_KEYWORD_TABLE, NAMED_SLOTS
	public	NAMED_STATEMENT_TABLE, NAME_BUFFER, NEXT_LISTED_ERROR, NEXT_TYPE_INDEX, NUMBER_BUFFER
	public	NUMBER_COPY, NUMBER_NEGATIVE, OBJECT_FILE_NAME, OBJ_BUFFER_SIZE, OBJ_BUFFER_USED
	public	OBJ_FILE_HANDLE, OBJ_FILE_NAME_PTR, OBJ_FILE_OPEN, OBJ_FILE_WRITTEN, OBJ_ITEM_HEAD
	public	OBJ_ITEM_TAIL, OBJ_POOL_LEFT, OBJ_POOL_SEG, OMF_RECORD_32BIT, OPEN_FILES_LEFT
	public	OPEN_FILE_HEAD, OPEN_FILE_TAIL, OPERAND_BLOCK_LIST, OPERAND_POOL_LEFT
	public	OPERAND_POOL_NEXT, OPTION_BLOCK_END, OPTION_BLOCK_LIMIT, OPTION_FLAGS
	public	OPTION_SWITCH_TEXT, PAGE_TITLE, PARSED_LANGUAGE, PARSED_PROLOG_TYPE, PASSES_LEFT
	public	PASS_BLOCK_NEXT, PASS_BLOCK_PARAS_LEFT, PASS_EXPECTED_LOCATION, PASS_FLAGS
	public	PASS_LAST_STATE_ENTRY, PASS_LIST_HEAD, PASS_STATE_SOURCE, PASS_TAIL_LINK, PCNT_FIELD
	public	PCNT_FIELD_GAP, PCNT_FIELD_WIDTH, PEEKED_ARG_CHAR, PENDING_RECORD_END
	public	PENDING_RECORD_KEY, PENDING_RECORD_TYPE, PREFIX_EMITTED, PROCBEGIN_NAME, PROCEND_NAME
	public	PROC_ARG_SIZE, PROC_LANGUAGE_FLAGS, PROC_LOCAL_SIZE, PROC_STACK, PROGRAM_PATH_OFFSET
	public	PROLOG_FRAME_LINES, PROLOG_HANDLERS, PROLOG_INC_BP_LINES, PROLOG_SLOTS
	public	PROLOG_WINDOWS_LINES, PSP_SEGMENT, QDEBUG_MODULE_SET, QDEBUG_SLOTS
	public	RADIX_AND_STACK_FLAGS, READING_CONFIG_FILE, READ_SOURCE_SEGMENT, RECORDED_ERROR_COUNT
	public	RECORDED_MESSAGE_COUNT, RECORD_FIELD_BIT_POS, RECORD_FIELD_NAME, RECORD_FIELD_VALUE
	public	RECORD_FIELD_WIDTH, RECORD_WIDTH, REGISTER_NAMES, REGISTER_SYMBOLS, REG_AH, REG_AX
	public	REG_BH, REG_BL, REG_BP, REG_BX, REG_CH, REG_CL, REG_CS, REG_CX, REG_DH, REG_DI, REG_DL
	public	REG_DS, REG_DX, REG_EAX, REG_EBP, REG_EBX, REG_ECX, REG_ES, REG_SI, REG_SP, REG_SS
	public	RELATION_SLOTS, RESPONSE_BUFFER_END, RESPONSE_HANDLE, RESPONSE_STACK
	public	RESPONSE_STACK_END, RESPONSE_STACK_TOP, RIGHT_OPERAND, SAVED_INT18_VECTOR
	public	SCOPE_START_LINE, SCOPE_START_SOURCE, SEGDEF_CLASS_INDEX, SEGDEF_NAME_INDEX
	public	SEGDEF_SIZE_LOW, SEGMENT_ATTR_FLAGS, SEGMENT_ATTR_SLOTS, SEGMENT_CLASS_NAME
	public	SEGMENT_FRAME_ACCESS, SEGMENT_INDEX_COUNT, SEGMENT_STACK, SEGMENT_SYMBOLS
	public	SEGMENT_USE_GIVEN, SEGREG_AND_FPU_NAMES, SIGNIFICANT_LENGTH, SIGNIFICANT_NAME_END
	public	SIMPLIFIED_SEG_DEPTH, SORTED_SEGMENT_HEAD, SORTED_SEGMENT_TAIL, SORTED_SYMBOLS
	public	SORTED_SYMBOLS_TAIL, SOURCE_FIELD, SOURCE_FIELD_BUFFER, SOURCE_FIELD_WIDTH
	public	SOURCE_FILE_CALLBACK, SOURCE_FILE_COUNT, SOURCE_FILE_INDEX_COUNT, SOURCE_FILE_NAME
	public	SOURCE_FILE_NAME_PTR, SOURCE_LINE_NUMBER, SOURCE_LIST_HEAD, SOURCE_LIST_TAIL
	public	SOURCE_NAME_PTR, SOURCE_PARAS_LEFT, SOURCE_POOL_LEFT, SOURCE_POOL_SEG
	public	SOURCE_READ_SIZE, SOURCE_STATE, SPARE_FILE_HANDLES, STARTUP_CODE_PARAS
	public	STARTUP_CODE_SEGMENT, STARTUP_NAME, STARTUP_SEEN, START_LIST_FLAGS
	public	STATEMENT_DISPATCHER, STATEMENT_HANDLER_TABLE, STATEMENT_KEYWORDS, STATEMENT_NAME_POS
	public	STATEMENT_NAME_SYMBOL, STATEMENT_RESTART_POS, STRING_VALUE, STRUCTURE_STACK
	public	STRUC_IS_UNION, STRUC_KIND, STRUC_SIZE_SO_FAR, STRUC_START_LOCATION, SUBTITLE_FIELD
	public	SUBTITLE_FIELD_WIDTH, SWITCH_CHAR, SYMBOLS_CLEARED, SYMBOL_ADD, SYMBOL_CALL
	public	SYMBOL_CMP, SYMBOL_DATA_POOL_LEFT, SYMBOL_DATA_POOL_NEXT, SYMBOL_JMP, SYMBOL_MOV
	public	SYMBOL_POOL_LEFT, SYMBOL_POOL_NEXT, SYMBOL_POP, SYMBOL_PUSH, SYMBOL_SUB, SYMTAB_ENTRY
	public	SYMTAB_GROUP, SYMTAB_SECTION_PTR, SYMTAB_SEGMENT_ATTRS, SYMTAB_SYMBOL
	public	SYMTAB_SYMBOL_INFO, SYMTAB_SYMBOL_KIND, SYMTAB_SYMBOL_SEGMENT, SYM_AT_AT, SYM_AT_B
	public	SYM_AT_F, SYM_BSS_CLASS, SYM_BSS_SEGMENT, SYM_CODE, SYM_CODE_CLASS, SYM_CONST, SYM_CPU
	public	SYM_CURSEG, SYM_DATA, SYM_DATA_CLASS, SYM_DATA_SEGMENT, SYM_DGROUP, SYM_FARDATA
	public	SYM_FARDATA_UNINIT, SYM_FAR_BSS, SYM_FAR_DATA, SYM_FILENAME, SYM_GT, SYM_IRPC
	public	SYM_LOCAL, SYM_LT, SYM_MACRO, SYM_QUESTION, SYM_RETURNS, SYM_STACK, SYM_TEXT_SEGMENT
	public	TABLE_HEADING_PENDING, TASM_VERSION, TEXT_BUFFER, TEXT_QUEUE_PTR, TEXT_QUEUE_SEG
	public	TEXT_STRING_BASE, TEXT_STRING_LENGTH, TEXT_STRING_POS, THEADR_TEXT_PTR, TIME_EQU_HOURS
	public	TIME_EQU_MINUTES, TIME_EQU_SECONDS, TIME_EQU_SEPARATOR1, TIME_EQU_SEPARATOR2
	public	TIME_EQU_TEXT, TITLE_FIELD, TITLE_FIELD_WIDTH, TITLE_LENGTH, TOKENS_END, TOKEN_TABLE
	public	TOTAL_ERRORS, TOTAL_FATAL_ERRORS, TOTAL_WARNINGS, TRANSLATOR_TEXT, TRIAL_PARSE_ACTIVE
	public	TRIAL_PARSE_SP, TXT_DEC_BP, TXT_ENTERW, TXT_INC_BP, TXT_LEAVEW, TXT_MOV_BP_SP
	public	TXT_MOV_DS_AX, TXT_MOV_SP_BP, TXT_POP, TXT_POP_AX, TXT_POP_BP, TXT_POP_DS, TXT_PUSH
	public	TXT_PUSH_BP, TXT_PUSH_DS, TXT_SUB_BP_2, TXT_SUB_SP, TXT_XCHG_AX_AX, TYPE_NAMES
	public	TYPE_SLOTS, USED_386, USES_COUNT, USES_REGISTERS, VERSION_EQU_MAJOR, VERSION_EQU_MINOR
	public	VERSION_EQU_TEXT, V_25E6, V_2BBC, V_3EDE, V_3F32, V_4104, V_4106, V_4108, V_411A
	public	V_411C, V_4124, V_42B2, V_42C8, V_4308, V_5712, V_5714, V_571F, V_5722, V_5728, V_572A
	public	V_572C, V_572E, V_5730, V_5732, V_5754, V_57E6, V_57E8, V_57EA, V_57EC, V_57EE, V_57F0
	public	V_57F2, V_57F4, V_57F6, V_57F8, V_57FA, V_57FC, V_57FE, V_5804, V_580E, V_5C10, V_5C12
	public	V_5C14, V_5C16, V_5C18, V_5C1A, V_5C1C, V_5C1E, V_5C20, V_5C22, V_5C24, V_5C26, V_6C50
	public	V_6DA8, V_6DC4, V_6DCA, V_6DCC, V_6DCE, V_6DEC, V_6DF6, V_6E05, V_6E06, V_6F08, V_6F0A
	public	V_6F0C, V_6F12, V_6F34, V_6F36, V_6F38, V_6F42, V_6F4A, V_6F4B, V_6F4C, V_6F50, V_6F51
	public	V_721C, V_721E, V_7220, V_7222, V_7223, V_7224, V_722A, V_722C, V_722D, V_722E, V_722F
	public	V_7230, V_7232, V_7234, V_7235, V_7236, V_723E, V_7242, V_724C, V_7256, V_7266, V_7268
	public	V_726A, V_726B, V_726C, V_7278, V_727E, V_7290, V_72D2, V_72D4, V_72D6, V_72D8, V_72DA
	public	V_72DB, V_72DD, V_72E0, V_72E2, V_72E4, V_72E6, V_72E8, V_72EA, V_72EC, V_72EE, V_72F0
	public	V_72F2, V_72F4, V_72F6, V_72F8, V_72FA, V_72FC, V_72FE, V_7300, V_7302, V_7306, V_7318
	public	V_731A, V_7322, V_732A, V_732C, V_732E, V_7332, V_7336, V_7338, V_7344, V_7346, V_7348
	public	V_734A, V_734C, V_734E, V_7350, V_7352, V_7354, V_7356, V_7358, V_735A, V_735C, V_735E
	public	V_7360, V_7362, V_7378, V_737C, V_737E, V_73C0, V_7408, V_7426, V_7428, V_742E, V_7474
	public	V_747C, V_7498, V_749A, WARNING_FLAGS, WARNING_SLOTS, WORDSIZE_TEXT, XREF_FIELD
	public	XREF_FIELD_WIDTH, XREF_FILE_NAME, XREF_FILE_NAME_PTR, XREF_POOL_LEFT, XREF_POOL_NEXT
	public	XREF_RECORD_START, XREF_SOURCE_NUMBER, XREF_TREE_PARENT, XREF_TREE_ROOT
	extrn	DIR_ALIGN:near, DIR_ASSUME:near, DIR_CODESEG:near, DIR_COMM:near, DIR_COMMENT:near
	extrn	DIR_CONST:near, DIR_DATASEG:near, DIR_DB:near, DIR_DD:near, DIR_DISPLAY:near
	extrn	DIR_DOSSEG:near, DIR_DOT_ALPHA:near, DIR_DOT_SEQ:near, DIR_DOT_TFCOND:near
	extrn	DIR_DOT_XALL:near, DIR_DP:near, DIR_DQ:near, DIR_DT:near, DIR_DW:near, DIR_ELSE:near
	extrn	DIR_ELSEIF:near, DIR_ELSEIF1:near, DIR_ELSEIF2:near, DIR_ELSEIFB:near
	extrn	DIR_ELSEIFDEF:near, DIR_ELSEIFDIF:near, DIR_ELSEIFDIFI:near, DIR_ELSEIFE:near
	extrn	DIR_ELSEIFIDN:near, DIR_ELSEIFIDNI:near, DIR_ELSEIFNB:near, DIR_ELSEIFNDEF:near
	extrn	DIR_EMUL:near, DIR_END:near, DIR_ENDIF:near, DIR_ENDM:near, DIR_ENDP:near
	extrn	DIR_ENDS:near, DIR_ERRIF:near, DIR_ERRIF1:near, DIR_ERRIF2:near, DIR_ERRIFDEF:near
	extrn	DIR_ERRIFDIF:near, DIR_ERRIFE:near, DIR_ERRIFIDN:near, DIR_EVENDATA:near
	extrn	DIR_EXITM:near, DIR_FARDATA:near, DIR_GLOBAL:near, DIR_GROUP:near, DIR_IDEAL:near
	extrn	DIR_IF:near, DIR_IF1:near, DIR_IF2:near, DIR_IFB:near, DIR_IFDEF:near, DIR_IFDIF:near
	extrn	DIR_IFDIFI:near, DIR_IFE:near, DIR_IFIDN:near, DIR_IFIDNI:near, DIR_IFNB:near
	extrn	DIR_IFNDEF:near, DIR_INCLUDE:near, DIR_IRP:near, DIR_IRPC:near, DIR_JUMPS:near
	extrn	DIR_LABEL:near, DIR_LOCAL:near, DIR_LOCALS:near, DIR_MACRO:near, DIR_MASM:near
	extrn	DIR_MASM51:near, DIR_MODEL:near, DIR_MULTERRS:near, DIR_NAME:near, DIR_NOEMUL:near
	extrn	DIR_NOJUMPS:near, DIR_NOLOCALS:near, DIR_NOMASM51:near, DIR_NOMULTERRS:near
	extrn	DIR_NOSMART:near, DIR_NOWARN:near, DIR_ORG:near, DIR_P186:near, DIR_P286:near
	extrn	DIR_P286N:near, DIR_P287:near, DIR_P386:near, DIR_P386N:near, DIR_P387:near
	extrn	DIR_P486:near, DIR_P486N:near, DIR_P8086:near, DIR_P8087:near, DIR_PAGE:near
	extrn	DIR_PCT:near, DIR_PCT_BIN:near, DIR_PCT_CONDS:near, DIR_PCT_CREF:near
	extrn	DIR_PCT_CREFALL:near, DIR_PCT_CREFREF:near, DIR_PCT_CREFUREF:near, DIR_PCT_CTLS:near
	extrn	DIR_PCT_DEPTH:near, DIR_PCT_INCL:near, DIR_PCT_LINUM:near, DIR_PCT_LIST:near
	extrn	DIR_PCT_MACS:near, DIR_PCT_NEWPAGE:near, DIR_PCT_NOCONDS:near, DIR_PCT_NOCREF:near
	extrn	DIR_PCT_NOCTLS:near, DIR_PCT_NOINCL:near, DIR_PCT_NOLIST:near, DIR_PCT_NOMACS:near
	extrn	DIR_PCT_NOSYMS:near, DIR_PCT_NOTOC:near, DIR_PCT_NOTRUNC:near, DIR_PCT_PAGESIZE:near
	extrn	DIR_PCT_PCNT:near, DIR_PCT_POPLCTL:near, DIR_PCT_PUSHLCTL:near, DIR_PCT_SUBTTL:near
	extrn	DIR_PCT_SYMS:near, DIR_PCT_TEXT:near, DIR_PCT_TITLE:near, DIR_PCT_TOC:near
	extrn	DIR_PCT_TRUNC:near, DIR_PNO87:near, DIR_PROC:near, DIR_PUBLIC:near, DIR_PUBLICDLL:near
	extrn	DIR_PURGE:near, DIR_QDEBUG:near, DIR_QUIRKS:near, DIR_RADIX:near, DIR_REPT:near
	extrn	DIR_SMART:near, DIR_STACK:near, DIR_STARTUPCODE:near, DIR_STRUC:near, DIR_SUBTTL:near
	extrn	DIR_TITLE:near, DIR_UDATASEG:near, DIR_UFARDATA:near, DIR_UNION:near, DIR_USES:near
	extrn	DIR_WARN:near, ENDS_STATEMENT:near, EPILOG_NORMAL:near, EPILOG_ODDFAR:near
	extrn	EPILOG_ODDNEAR:near, EPILOG_WINDOWS:near, INS_AAA:near, INS_AAD:near, INS_AAM:near
	extrn	INS_AAS:near, INS_ADC:near, INS_ADD:near, INS_AND:near, INS_ARPL:near, INS_BOUND:near
	extrn	INS_BSF:near, INS_BSR:near, INS_BSWAP:near, INS_BT:near, INS_BTC:near, INS_BTR:near
	extrn	INS_BTS:near, INS_CALL:near, INS_CBW:near, INS_CDQ:near, INS_CLC:near, INS_CLD:near
	extrn	INS_CLI:near, INS_CLTS:near, INS_CMC:near, INS_CMP:near, INS_CMPS:near, INS_CMPSB:near
	extrn	INS_CMPSD:near, INS_CMPSW:near, INS_CMPXCHG:near, INS_CWD:near, INS_CWDE:near
	extrn	INS_DAA:near, INS_DAS:near, INS_DEC:near, INS_DIV:near, INS_ENTER:near
	extrn	INS_ENTERD:near, INS_ENTERW:near, INS_ESC:near, INS_F2XM1:near, INS_FABS:near
	extrn	INS_FADD:near, INS_FADDP:near, INS_FBLD:near, INS_FBSTP:near, INS_FCHS:near
	extrn	INS_FCLEX:near, INS_FCOM:near, INS_FCOMP:near, INS_FCOMPP:near, INS_FCOS:near
	extrn	INS_FDECSTP:near, INS_FDISI:near, INS_FDIV:near, INS_FDIVP:near, INS_FDIVR:near
	extrn	INS_FDIVRP:near, INS_FENI:near, INS_FFREE:near, INS_FIADD:near, INS_FICOM:near
	extrn	INS_FICOMP:near, INS_FIDIV:near, INS_FIDIVR:near, INS_FILD:near, INS_FIMUL:near
	extrn	INS_FINCSTP:near, INS_FINIT:near, INS_FIST:near, INS_FISTP:near, INS_FISUB:near
	extrn	INS_FISUBR:near, INS_FLD:near, INS_FLD1:near, INS_FLDCW:near, INS_FLDENV:near
	extrn	INS_FLDL2E:near, INS_FLDL2T:near, INS_FLDLG2:near, INS_FLDLN2:near, INS_FLDPI:near
	extrn	INS_FLDZ:near, INS_FMUL:near, INS_FMULP:near, INS_FNCLEX:near, INS_FNDISI:near
	extrn	INS_FNENI:near, INS_FNINIT:near, INS_FNOP:near, INS_FNSAVE:near, INS_FNSTCW:near
	extrn	INS_FNSTENV:near, INS_FNSTSW:near, INS_FPATAN:near, INS_FPREM:near, INS_FPREM1:near
	extrn	INS_FPTAN:near, INS_FRNDINT:near, INS_FRSTOR:near, INS_FSAVE:near, INS_FSCALE:near
	extrn	INS_FSETPM:near, INS_FSIN:near, INS_FSINCOS:near, INS_FSQRT:near, INS_FST:near
	extrn	INS_FSTCW:near, INS_FSTENV:near, INS_FSTP:near, INS_FSTSW:near, INS_FSUB:near
	extrn	INS_FSUBP:near, INS_FSUBR:near, INS_FSUBRP:near, INS_FTST:near, INS_FUCOM:near
	extrn	INS_FUCOMP:near, INS_FUCOMPP:near, INS_FWAIT:near, INS_FXAM:near, INS_FXCH:near
	extrn	INS_FXTRACT:near, INS_FYL2X:near, INS_FYL2XP1:near, INS_HLT:near, INS_IDIV:near
	extrn	INS_IMUL:near, INS_IN:near, INS_INC:near, INS_INS:near, INS_INSB:near, INS_INSD:near
	extrn	INS_INSW:near, INS_INT:near, INS_INTO:near, INS_INVD:near, INS_INVLPG:near
	extrn	INS_IRET:near, INS_IRETD:near, INS_JA:near, INS_JAE:near, INS_JB:near, INS_JBE:near
	extrn	INS_JCXZ:near, INS_JE:near, INS_JECXZ:near, INS_JG:near, INS_JGE:near, INS_JL:near
	extrn	INS_JLE:near, INS_JNE:near, INS_JNO:near, INS_JNP:near, INS_JNS:near, INS_JO:near
	extrn	INS_JP:near, INS_JS:near, INS_LAHF:near, INS_LAR:near, INS_LDS:near, INS_LEA:near
	extrn	INS_LEAVE:near, INS_LEAVED:near, INS_LEAVEW:near, INS_LES:near, INS_LFS:near
	extrn	INS_LGDT:near, INS_LGS:near, INS_LIDT:near, INS_LLDT:near, INS_LMSW:near
	extrn	INS_LOCK:near, INS_LODS:near, INS_LODSB:near, INS_LODSD:near, INS_LODSW:near
	extrn	INS_LOOP:near, INS_LOOPD:near, INS_LOOPDE:near, INS_LOOPDNE:near, INS_LOOPE:near
	extrn	INS_LOOPNE:near, INS_LOOPW:near, INS_LOOPWE:near, INS_LOOPWNE:near, INS_LSL:near
	extrn	INS_LSS:near, INS_LTR:near, INS_MOV:near, INS_MOVS:near, INS_MOVSB:near
	extrn	INS_MOVSD:near, INS_MOVSW:near, INS_MOVSX:near, INS_MOVZX:near, INS_MUL:near
	extrn	INS_NEG:near, INS_NOP:near, INS_NOT:near, INS_OR:near, INS_OUT:near, INS_OUTS:near
	extrn	INS_OUTSB:near, INS_OUTSD:near, INS_OUTSW:near, INS_POP:near, INS_POPA:near
	extrn	INS_POPAD:near, INS_POPF:near, INS_POPFD:near, INS_PUSH:near, INS_PUSHA:near
	extrn	INS_PUSHAD:near, INS_PUSHF:near, INS_PUSHFD:near, INS_RCL:near, INS_RCR:near
	extrn	INS_REP:near, INS_REPNE:near, INS_RET:near, INS_RETCODE:near, INS_RETF:near
	extrn	INS_RETN:near, INS_ROL:near, INS_ROR:near, INS_SAHF:near, INS_SAL:near, INS_SAR:near
	extrn	INS_SBB:near, INS_SCAS:near, INS_SCASB:near, INS_SCASD:near, INS_SCASW:near
	extrn	INS_SEGCS:near, INS_SEGDS:near, INS_SEGES:near, INS_SEGFS:near, INS_SEGGS:near
	extrn	INS_SEGSS:near, INS_SETA:near, INS_SETAE:near, INS_SETB:near, INS_SETBE:near
	extrn	INS_SETE:near, INS_SETG:near, INS_SETGE:near, INS_SETL:near, INS_SETLE:near
	extrn	INS_SETNE:near, INS_SETNO:near, INS_SETNP:near, INS_SETNS:near, INS_SETO:near
	extrn	INS_SETP:near, INS_SETS:near, INS_SGDT:near, INS_SHLD:near, INS_SHR:near
	extrn	INS_SHRD:near, INS_SIDT:near, INS_SLDT:near, INS_SMSW:near, INS_STC:near, INS_STD:near
	extrn	INS_STI:near, INS_STOS:near, INS_STOSB:near, INS_STOSD:near, INS_STOSW:near
	extrn	INS_STR:near, INS_SUB:near, INS_TEST:near, INS_VERR:near, INS_VERW:near, INS_WAIT:near
	extrn	INS_WBINVD:near, INS_XADD:near, INS_XCHG:near, INS_XLAT:near, INS_XLATB:near
	extrn	INS_XOR:near, LIST_INIT:far, NAMED_CATSTR:near, NAMED_COLON:near, NAMED_ENDP:near
	extrn	NAMED_EQU:near, NAMED_EQUALS:near, NAMED_GROUP:near, NAMED_INSTR:near
	extrn	NAMED_LABEL:near, NAMED_MACRO:near, NAMED_PROC:near, NAMED_RECORD:near
	extrn	NAMED_SEGMENT:near, NAMED_SIZESTR:near, NAMED_STRUC:near, NAMED_SUBSTR:near
	extrn	NAMED_UNION:near, PROLOG_NORMAL:near, PROLOG_ODDFAR:near, PROLOG_ODDNEAR:near
	extrn	PROLOG_WINDOWS:near, QDEBUG_C:near, R_CODE0_B513:near, R_CODE0_B521:near
	extrn	R_CODE0_B52F:near, R_CODE0_B534:near, R_CODE0_B539:near, R_CODE0_B551:near
	extrn	R_CODE0_B68E:near, R_CODE0_BADF:near, R_CODE0_BAE4:near, R_CODE0_BAE9:near
	extrn	R_CODE0_BAEE:near, R_CODE0_BAF3:near, R_CODE0_BAF8:near, R_CODE0_BB12:near
	extrn	R_CODE0_BB1F:near, R_CODE0_BDB7:near, R_CODE0_C5D8:near, R_CODE0_C82F:near
	extrn	R_CODE0_C8C3:near, R_CODE0_C8ED:near, R_CODE0_CC67:near, R_CODE0_CE1C:near
	extrn	R_CODE0_D3DD:near, R_CODE0_D5F7:near, R_CODE0_D63E:near, R_CODE0_DEBE:near
	extrn	R_CODE0_E182:near, R_CODE0_E188:near, R_CODE0_E2C1:near, R_CODE0_E340:near
	extrn	R_CODE0_E3E3:near, R_CODE0_E3E9:near, R_CODE0_E420:near, R_CODE0_E426:near
	extrn	R_CODE0_E52C:near, R_CODE0_E532:near, SYMBOLS_INIT:far
DATA	segment byte public 'DATA'
	extrn	LAYOUT_PAGE_HEADINGS:byte, LIST_TEXTS_END:byte
; LISTING_DATA_AREA: Pairs of far pointers to areas ASSEMBLE_INIT gives to the heap
; (MEMORY_PARAGRAPHS): with INIT_MEMORY_FLAGS bit 0 (no listing for this or any later file) the
; listing's tables and texts and the listing code (LIST_INIT..SYMBOLS_INIT); with bit 1 (the last
; source file) the keyword lists (STATEMENT_KEYWORDS..COMMAND_TAIL_PTR) once loaded. The offsets are
; written as group offsets (DGROUP:name), as everywhere in the data.
LISTING_DATA_AREA	dw	DGROUP:LAYOUT_PAGE_HEADINGS, DGROUP, DGROUP:LIST_TEXTS_END, DGROUP
; LISTING_CODE_AREA: the listing's code: free when no listing is wanted
LISTING_CODE_AREA	dd	LIST_INIT, SYMBOLS_INIT
; one word to a line: on one line TASM emits these forward references' DGROUP fixups in another
; order, which changes the EXE header's relocation table
; KEYWORD_DATA_AREA: the keyword lists: free once the keywords are in the hash table
KEYWORD_DATA_AREA	dw	DGROUP:V_2BBC
	dw	DGROUP
	dw	DGROUP:COMMAND_TAIL_PTR
	dw	DGROUP

; DATE_EQU_TEXT: the predefined equates, as source lines
DATE_EQU_TEXT	db	'??date equ "'

; DATE_TEXT: The first two-digit field of ??date in the country's date order (month for the USA
; order).
DATE_TEXT	db	'mm'

; DATE_EQU_SEPARATOR1: First date separator character in the ??date equate text, from the country
; settings.
DATE_EQU_SEPARATOR1	db	'/'

; DATE_EQU_FIELD2: Second two digit field of the ??date equate text, in the country's date order.
DATE_EQU_FIELD2	db	'dd'

; DATE_EQU_SEPARATOR2: Second date separator character in the ??date equate text.
DATE_EQU_SEPARATOR2	db	'/'

; DATE_EQU_FIELD3: Third two digit field of the ??date equate text, in the country's date order.
DATE_EQU_FIELD3	db	'yy"', 0Dh

; TIME_EQU_TEXT: The text "??time equ "hh:mm:ss"".
TIME_EQU_TEXT	db	'??time equ "'

; TIME_EQU_HOURS: Hours digits of the ??time equate text.
TIME_EQU_HOURS	db	'hh'

; TIME_EQU_SEPARATOR1: First time separator character in the ??time equate text.
TIME_EQU_SEPARATOR1	db	':'

; TIME_EQU_MINUTES: Minutes digits of the ??time equate text.
TIME_EQU_MINUTES	db	'mm'

; TIME_EQU_SEPARATOR2: Second time separator character in the ??time equate text.
TIME_EQU_SEPARATOR2	db	':'

; TIME_EQU_SECONDS: Seconds digits of the ??time equate text.
TIME_EQU_SECONDS	db	'ss"', 0Dh

; FILENAME_EQU_TEXT: The text "??filename equ "nnnnnnnn"".
FILENAME_EQU_TEXT	db	'??filename equ "'

; FILENAME_EQU_NAME: The 8 characters of the ??filename equate's value, filled in with the module
; name.
FILENAME_EQU_NAME	db	'nnnnnnnn"', 0Dh

; VERSION_EQU_TEXT: The text "??version equ xx*256+yy".
VERSION_EQU_TEXT	db	'??version equ '

; VERSION_EQU_MAJOR: Major version digits (the xx of xx*256+yy) in the ??version equate text.
VERSION_EQU_MAJOR	db	'xx*256+'

; VERSION_EQU_MINOR: Minor version digits (the yy of xx*256+yy) in the ??version equate text.
VERSION_EQU_MINOR	db	'yy', 0Dh

; CPU_EQU_VALUE_TEXT: The text of @Cpu's value ("0101H" at first), written by SET_CPU_EQUATE with
; PUT_HEX_WORD_AT_BX.
CPU_EQU_VALUE_TEXT	db	'0101H', 0

; NAMED_STATEMENT_TABLE: Jump table of handlers for statements whose name comes first, such as name
; EQU and name SIZESTR.
NAMED_STATEMENT_TABLE	dw	offset NAMED_SIZESTR, offset NAMED_CATSTR, offset NAMED_SUBSTR, offset NAMED_INSTR
	db	0C4h, 0A0h, 0C4h, 0A0h
	dw	offset NAMED_COLON, offset NAMED_EQUALS
	db	0A0h, 0A0h, 0A9h, 0A0h, 0B2h, 0A0h
	dw	offset NAMED_EQU
	db	0BBh, 0A0h, 0CDh, 0A0h
	dw	offset NAMED_PROC, offset NAMED_ENDP, offset NAMED_LABEL, offset NAMED_SEGMENT
	dw	offset ENDS_STATEMENT, offset NAMED_GROUP, offset NAMED_MACRO
	dw	offset DIR_STRUC
	dw	offset R_CODE0_E188
	dw	offset DIR_UNION
	dw	offset R_CODE0_E532, offset R_CODE0_E426, offset R_CODE0_E3E9
V_25E6	dw	offset R_CODE0_C8C3
	dw	offset DIR_ERRIFDIF

; STATEMENT_HANDLER_TABLE: Jump table of directive and instruction handlers indexed by keyword
; number.
STATEMENT_HANDLER_TABLE	dw	offset DIR_COMMENT
	dw	offset R_CODE0_C82F
	dw	offset DIR_ERRIF, offset DIR_ERRIFE, offset DIR_ERRIF1
	dw	offset DIR_ERRIF2
	dw	offset DIR_ERRIFIDN, offset DIR_ERRIFDEF, offset DIR_PCT_LINUM, offset DIR_PCT_PCNT
	dw	offset R_CODE0_C8ED
	dw	offset DIR_PCT_DEPTH
	dw	offset R_CODE0_C5D8
	dw	offset DIR_TITLE, offset DIR_SUBTTL
	dw	offset DIR_IF, offset DIR_IFE, offset DIR_IF1, offset DIR_IF2, offset DIR_IFB, offset DIR_IFDEF
	dw	offset DIR_IFDIF, offset DIR_IFIDN, offset DIR_IFNB, offset DIR_IFNDEF
	dw	offset DIR_INCLUDE, offset DIR_NAME, offset DIR_PUBLIC
	dw	offset R_CODE0_D3DD
	dw	offset DIR_REPT
	dw	offset R_CODE0_D5F7, offset R_CODE0_D63E
	dw	offset DIR_IFDIFI
	dw	offset DIR_IFIDNI
	dw	offset DIR_PCT_BIN
	dw	offset DIR_ELSEIF, offset DIR_ELSEIFE, offset DIR_ELSEIF1, offset DIR_ELSEIF2
	dw	offset DIR_ELSEIFB, offset DIR_ELSEIFDEF, offset DIR_ELSEIFDIF, offset DIR_ELSEIFIDN
	dw	offset DIR_ELSEIFNB, offset DIR_ELSEIFNDEF, offset DIR_ELSEIFDIFI, offset DIR_ELSEIFIDNI
	dw	offset DIR_PCT
	dw	offset DIR_COMM, offset DIR_GLOBAL, offset DIR_PUBLICDLL
	dw	offset DIR_IRPC, offset DIR_IRP
	dw	offset DIR_DB, offset DIR_DW
	dw	offset DIR_DD, offset DIR_DQ, offset DIR_DP, offset DIR_DP, offset DIR_DT, offset INS_ADD
	dw	offset INS_OR, offset INS_ADC, offset INS_SBB, offset INS_AND, offset INS_SUB, offset INS_XOR
	dw	offset INS_CMP
	dw	offset R_CODE0_B513, offset R_CODE0_B521
	dw	offset INS_MOV, offset INS_ESC
	dw	offset INS_CALL
	dw	offset R_CODE0_CE1C
	dw	offset INS_INT, offset INS_INC, offset INS_DEC, offset INS_PUSH, offset INS_POP
	dw	offset INS_AAD, offset INS_AAM, offset INS_IN, offset INS_OUT, offset INS_LEA, offset INS_LDS
	dw	offset INS_LES, offset INS_DIV, offset INS_MUL, offset INS_IDIV
	dw	offset R_CODE0_B68E
	dw	offset INS_NEG
	dw	offset INS_NOT, offset INS_ROL, offset INS_ROR, offset INS_SAL, offset INS_SAL, offset INS_SAR
	dw	offset INS_SHR, offset INS_RCL, offset INS_RCR, offset INS_AAA, offset INS_AAS, offset INS_CBW
	dw	offset INS_CLC, offset INS_CLD, offset INS_CLI, offset INS_CMC, offset INS_CMPSB
	dw	offset INS_CMPSW, offset INS_CWD, offset INS_DAA, offset INS_DAS, offset INS_HLT
	dw	offset INS_INTO, offset INS_IRET, offset INS_LAHF, offset INS_LODSB, offset INS_LODSW
	dw	offset INS_MOVSB, offset INS_MOVSW, offset INS_NOP, offset INS_POPF, offset INS_PUSHF
	dw	offset INS_SAHF, offset INS_SCASB, offset INS_SCASW, offset INS_STC, offset INS_STD
	dw	offset INS_STI, offset INS_STOSB, offset INS_STOSW, offset INS_WAIT, offset INS_XLATB
	dw	offset INS_STOS, offset INS_SCAS, offset INS_LODS, offset INS_XLAT, offset INS_MOVS
	dw	offset INS_CMPS, offset INS_LOCK, offset INS_REP, offset INS_REP, offset INS_REP
	dw	offset INS_REPNE, offset INS_REPNE, offset INS_SEGCS, offset INS_SEGDS, offset INS_SEGSS
	dw	offset INS_SEGES, offset INS_SEGFS, offset INS_SEGGS, offset INS_RET, offset INS_RETN
	dw	offset INS_RETF, offset INS_JA, offset INS_JA, offset INS_JAE
	dw	offset INS_JAE, offset INS_JAE, offset INS_JB, offset INS_JB, offset INS_JB, offset INS_JBE
	dw	offset INS_JBE, offset INS_JCXZ, offset INS_JE, offset INS_JE, offset INS_JG, offset INS_JG
	dw	offset INS_JGE, offset INS_JGE, offset INS_JL, offset INS_JL, offset INS_JLE, offset INS_JLE
	dw	offset INS_JNE, offset INS_JNE, offset INS_JNO, offset INS_JNS, offset INS_JNP, offset INS_JNP
	dw	offset INS_JO, offset INS_JP, offset INS_JP, offset INS_JS, offset INS_LOOP, offset INS_LOOPE
	dw	offset INS_LOOPE, offset INS_LOOPNE, offset INS_LOOPNE, offset INS_LOOPW, offset INS_LOOPWE
	dw	offset INS_LOOPWE, offset INS_LOOPWNE, offset INS_LOOPWNE, offset INS_FADD, offset INS_FDIV
	dw	offset INS_FDIVR, offset INS_FMUL, offset INS_FSUB, offset INS_FSUBR, offset INS_FCOM
	dw	offset INS_FCOMP, offset INS_FST, offset INS_F2XM1, offset INS_FABS, offset INS_FCHS
	dw	offset INS_FCLEX, offset INS_FDECSTP, offset INS_FDISI, offset INS_FENI, offset INS_FINCSTP
	dw	offset INS_FINIT, offset INS_FLD1, offset INS_FLDL2E, offset INS_FLDL2T, offset INS_FLDLG2
	dw	offset INS_FLDLN2, offset INS_FLDPI, offset INS_FLDZ, offset INS_FNOP, offset INS_FPATAN
	dw	offset INS_FPREM, offset INS_FPTAN, offset INS_FRNDINT, offset INS_FSCALE, offset INS_FSQRT
	dw	offset INS_FTST, offset INS_FXAM, offset INS_FXTRACT, offset INS_FYL2X, offset INS_FYL2XP1
	dw	offset INS_FNCLEX, offset INS_FNDISI, offset INS_FNENI, offset INS_FNINIT, offset INS_FADDP
	dw	offset INS_FDIVP, offset INS_FDIVRP, offset INS_FMULP, offset INS_FSUBP, offset INS_FSUBRP
	dw	offset INS_FXCH, offset INS_FCOMPP, offset INS_FFREE, offset INS_FIADD, offset INS_FICOM
	dw	offset INS_FICOMP, offset INS_FIDIV, offset INS_FIDIVR, offset INS_FIMUL, offset INS_FIST
	dw	offset INS_FISUB, offset INS_FISUBR, offset INS_FLDCW, offset INS_FSTCW, offset INS_FSTSW
	dw	offset INS_FNSTCW, offset INS_FNSTSW, offset INS_FLDENV, offset INS_FRSTOR, offset INS_FSAVE
	dw	offset INS_FSTENV, offset INS_FNSAVE, offset INS_FNSTENV, offset INS_FLD, offset INS_FSTP
	dw	offset INS_FILD, offset INS_FISTP, offset INS_FBLD, offset INS_FBSTP, offset INS_FWAIT
	dw	offset INS_FSETPM, offset INS_FUCOM, offset INS_FUCOMP, offset INS_FUCOMPP, offset INS_FPREM1
	dw	offset INS_FCOS, offset INS_FSIN, offset INS_FSINCOS, offset INS_PUSHA, offset INS_POPA
	dw	offset INS_LEAVE, offset INS_INSB, offset INS_INSW, offset INS_OUTSB, offset INS_OUTSW
	dw	offset INS_INS, offset INS_OUTS, offset INS_BOUND, offset INS_ENTER, offset INS_ARPL
	dw	offset INS_CLTS, offset INS_LLDT, offset INS_LMSW, offset INS_LTR, offset INS_SLDT
	dw	offset INS_SMSW, offset INS_STR, offset INS_VERR, offset INS_VERW, offset INS_LGDT
	dw	offset INS_LIDT, offset INS_SGDT, offset INS_SIDT, offset INS_LAR, offset INS_LSL
	dw	offset INS_BT, offset INS_BTC
	dw	offset INS_BTR, offset INS_BTS, offset INS_BSF, offset INS_BSR, offset INS_MOVSX
	dw	offset INS_MOVZX, offset INS_SHLD, offset INS_SHRD, offset INS_SETA, offset INS_SETAE
	dw	offset INS_SETB, offset INS_SETBE, offset INS_SETB, offset INS_SETE, offset INS_SETG
	dw	offset INS_SETGE, offset INS_SETL, offset INS_SETLE, offset INS_SETBE, offset INS_SETB
	dw	offset INS_SETAE, offset INS_SETA, offset INS_SETAE, offset INS_SETNE, offset INS_SETLE
	dw	offset INS_SETL, offset INS_SETGE, offset INS_SETG, offset INS_SETNO, offset INS_SETNP
	dw	offset INS_SETNS, offset INS_SETNE, offset INS_SETO, offset INS_SETP, offset INS_SETP
	dw	offset INS_SETNP, offset INS_SETS, offset INS_SETE, offset INS_CWDE, offset INS_CMPSD
	dw	offset INS_CDQ, offset INS_INSD, offset INS_IRETD, offset INS_LODSD, offset INS_MOVSD
	dw	offset INS_OUTSD, offset INS_POPAD, offset INS_POPFD, offset INS_PUSHAD, offset INS_PUSHFD
	dw	offset INS_SCASD, offset INS_STOSD, offset INS_LSS, offset INS_LFS, offset INS_LGS
	dw	offset INS_LOOPD, offset INS_LOOPDE, offset INS_LOOPDE, offset INS_LOOPDNE, offset INS_LOOPDNE
	dw	offset INS_JECXZ
	dw	offset DIR_QDEBUG, offset DIR_LOCAL
	dw	offset DIR_PCT_TEXT
	dw	offset DIR_USES, offset DIR_ASSUME, offset DIR_ALIGN, offset DIR_DISPLAY
	dw	offset DIR_DOSSEG
	dw	offset R_CODE0_BDB7
	dw	offset DIR_CODESEG, offset DIR_STACK, offset DIR_CONST
	dw	offset DIR_DATASEG, offset DIR_UDATASEG, offset DIR_FARDATA, offset DIR_UFARDATA
	dw	offset QDEBUG_C, offset DIR_EVENDATA, offset DIR_EXITM, offset DIR_ENDM
	dw	offset R_CODE0_C82F
	dw	offset DIR_ERRIF, offset DIR_ERRIFE, offset DIR_ERRIF1, offset DIR_ERRIF2
	dw	offset DIR_ERRIFIDN, offset DIR_ERRIFDEF
	dw	offset DIR_PCT_LINUM
	dw	offset DIR_PCT_PCNT
	dw	offset R_CODE0_C8ED, offset DIR_PCT_DEPTH, offset R_CODE0_C8C3
	dw	offset DIR_ERRIFDIF
	dw	offset DIR_ELSE, offset DIR_ENDIF, offset DIR_ORG, offset DIR_RADIX, offset DIR_P8086
	dw	offset DIR_P186, offset DIR_P286N, offset DIR_P286, offset DIR_P386N, offset DIR_P386
	dw	offset DIR_PNO87, offset DIR_P8087, offset DIR_P287
	dw	offset DIR_P387, offset DIR_MULTERRS, offset DIR_NOMULTERRS, offset DIR_WARN, offset DIR_NOWARN
	dw	offset DIR_QUIRKS
	dw	offset DIR_PCT_TRUNC
	dw	offset DIR_EMUL, offset DIR_NOEMUL, offset DIR_IDEAL
	dw	offset DIR_MASM
	dw	offset DIR_PCT_NOTRUNC
	dw	offset DIR_JUMPS, offset DIR_NOJUMPS, offset DIR_SMART
	dw	offset DIR_NOSMART, offset DIR_LOCALS, offset DIR_NOLOCALS, offset DIR_MACRO
	dw	offset DIR_PURGE
	dw	offset NAMED_STRUC
	dw	offset NAMED_UNION
	dw	offset R_CODE0_E182
	dw	offset R_CODE0_DEBE, offset DIR_ENDS, offset DIR_PROC, offset DIR_ENDP
	dw	offset DIR_LABEL, offset DIR_GROUP, offset DIR_END, offset R_CODE0_BAF8, offset DIR_PCT_CREF
	dw	offset DIR_PCT_LIST, offset DIR_PCT_NOCREF, offset DIR_PCT_NOLIST, offset DIR_PCT_MACS
	dw	offset DIR_PCT_CONDS, offset DIR_PCT_NOMACS, offset DIR_PCT_NOCONDS, offset DIR_PCT_INCL
	dw	offset DIR_PCT_NOINCL, offset DIR_PCT_CREFALL, offset DIR_PCT_CREFREF, offset DIR_PCT_CREFUREF
	dw	offset DIR_PCT_TOC, offset DIR_PCT_NOTOC, offset DIR_PCT_SYMS, offset DIR_PCT_NOSYMS
	dw	offset DIR_PCT_CTLS, offset DIR_PCT_NOCTLS
	dw	offset R_CODE0_BB12, offset R_CODE0_BB1F
	dw	offset DIR_PCT_PUSHLCTL, offset DIR_PCT_POPLCTL, offset DIR_PCT_NEWPAGE, offset DIR_PCT_PAGESIZE
	dw	offset DIR_PCT_TITLE, offset DIR_PCT_SUBTTL
	dw	offset R_CODE0_BADF, offset R_CODE0_BAE4, offset R_CODE0_BAE9, offset R_CODE0_BAEE
	dw	offset R_CODE0_BAF3
	dw	offset DIR_STARTUPCODE
	dw	offset INS_RETCODE
	dw	offset DIR_P486N, offset DIR_P486
	dw	offset INS_BSWAP, offset INS_XADD, offset INS_CMPXCHG
	dw	offset INS_INVD, offset INS_WBINVD, offset INS_INVLPG
	dw	offset INS_ENTERW, offset INS_ENTERD, offset INS_LEAVEW, offset INS_LEAVED
	dw	offset R_CODE0_CC67
	dw	offset DIR_MASM51, offset DIR_NOMASM51
	dw	offset R_CODE0_E52C, offset R_CODE0_E420, offset R_CODE0_E3E3, offset R_CODE0_B52F
	dw	offset R_CODE0_B534, offset R_CODE0_B551, offset R_CODE0_B539
	dw	offset INS_XCHG, offset INS_TEST
	dw	offset INS_IMUL
	dw	offset R_CODE0_E2C1
	dw	offset NAMED_RECORD
	dw	offset R_CODE0_E340
	dw	offset DIR_MODEL
	dw	offset DIR_P8086, offset DIR_P186
	dw	offset DIR_P286N, offset DIR_P286, offset DIR_P286N, offset DIR_P386N, offset DIR_P386
	dw	offset DIR_P386N, offset DIR_P486N, offset DIR_P486, offset DIR_P486N, offset DIR_P8087
	dw	offset DIR_P287, offset DIR_P387, offset DIR_PAGE, offset DIR_PCT_LIST, offset DIR_PCT_NOLIST
	dw	offset DIR_PCT_CREF, offset DIR_PCT_NOCREF, offset DIR_PCT_MACS, offset DIR_DOT_XALL
	dw	offset DIR_PCT_NOMACS, offset DIR_PCT_CONDS, offset DIR_PCT_NOCONDS, offset DIR_DOT_TFCOND
	dw	offset DIR_RADIX
	dw	offset R_CODE0_BDB7
	dw	offset DIR_STACK, offset DIR_CODESEG, offset DIR_DATASEG
	dw	offset DIR_UDATASEG, offset DIR_FARDATA, offset DIR_UFARDATA, offset DIR_STARTUPCODE
	dw	offset DIR_MODEL
	dw	offset DIR_CONST, offset DIR_DOT_ALPHA, offset DIR_DOT_SEQ
	db	4, 0
	db	'@', 0
	db	'Dt', 11h, 0, 0, 0
	db	'J', 0
	db	'Bt', 12h, 0, 0, 0
	db	'f', 0
	db	'8t', 17h, 0, 0, 0
	db	'f', 0
	db	'8t', 17h, 0, 0, 0
	db	'h', 0
	db	'@t', 14h, 0, 0, 0
	db	'h', 0
	db	'@t', 14h, 0, 0, 0
	db	'j', 0
	db	'@t', 14h, 0, 0, 0
	db	'j', 0
	db	'@t', 14h, 0, 0, 0
	db	'n', 0
	db	'8t', 1Bh, 0
	db	'"', 0
	db	0DEh, 3, '"', 0
	db	0DEh, 3, '"', 0
	db	0DEh, 3, '"', 0
	db	0DEh, 3, '"', 0
	db	0A0h, 3, '"', 0
	db	0A0h, 3, '"', 0
	db	0B4h, 3, '"', 0
	db	0BCh, 3, '"', 0
	db	0DEh, 3

; PROCBEGIN_NAME: The names of the source records the generated lines are read from: PROCBEGIN
; (entry code), PROCEND (exit code), STARTUP (STARTUPCODE), END (END @Startup).
PROCBEGIN_NAME	db	'PROCBEGIN'

; TXT_PUSH_BP: the lines of the entry and exit code and of STARTUPCODE that TASM queues as source
; text
TXT_PUSH_BP	db	9, 'PUSH', 9, 'BP', 0Dh
TXT_MOV_BP_SP	db	9, 'MOV', 9, 'BP,SP', 0Dh
TXT_PUSH_DS	db	9, 'PUSH', 9, 'DS', 0Dh
TXT_POP_AX	db	9, 'POP', 9, 'AX', 0Dh
TXT_XCHG_AX_AX	db	9, 'XCHG', 9, 'AX,AX', 0Dh
TXT_INC_BP	db	9, 'INC', 9, 'BP', 0Dh
TXT_MOV_DS_AX	db	9, 'MOV', 9, 'DS,AX', 0Dh
TXT_SUB_SP	db	9, 'SUB', 9, 'SP,'
	db	'0', 4, 0E8h, 'm', 2, 'h', 0
TXT_ENTERW	db	9, 'ENTERW', 9
	db	'0', 4, 0E8h, 'm', 2, 'h,0', 0
	db	9, 'ENTERD', 9, '0', 4, 0E8h, 'm', 2, 'h,0', 0
TXT_PUSH	db	9, 'PUSH', 9, 0
	db	0

; PROLOG_FRAME_LINES: the line lists QUEUE_TEXT_LINES takes, each ended by 0: PUSH BP, MOV BP,SP
; (PROLOG_FRAME)
PROLOG_FRAME_LINES	dw	DGROUP:TXT_PUSH_BP, DGROUP:TXT_MOV_BP_SP, 0

; PROLOG_WINDOWS_LINES: the Windows entry code (PROLOG_WINDOWS)
PROLOG_WINDOWS_LINES	dw	DGROUP:TXT_PUSH_DS, DGROUP:TXT_POP_AX, DGROUP:TXT_XCHG_AX_AX, DGROUP:TXT_INC_BP
	dw	DGROUP:TXT_PUSH_BP, DGROUP:TXT_MOV_BP_SP, DGROUP:TXT_PUSH_DS, DGROUP:TXT_MOV_DS_AX, 0

; PROLOG_INC_BP_LINES: INC BP, then the frame (PROLOG_INC_BP: the odd far entry codes)
PROLOG_INC_BP_LINES	dw	DGROUP:TXT_INC_BP, DGROUP:TXT_PUSH_BP, DGROUP:TXT_MOV_BP_SP, 0

; PROLOG_HANDLERS: The entry code handler for each prolog type.
PROLOG_HANDLERS	dw	offset PROLOG_NORMAL, offset PROLOG_WINDOWS, offset PROLOG_ODDNEAR, offset PROLOG_ODDFAR
TXT_SUB_BP_2	db	9, 'SUB', 9, 'BP,2', 0Dh
TXT_POP_DS	db	9, 'POP', 9, 'DS', 0Dh
TXT_DEC_BP	db	9, 'DEC', 9, 'BP', 0Dh	; The text "DEC BP", a line of the prolog and epilog texts.

; TXT_MOV_SP_BP: The text " MOV SP,BP".
TXT_MOV_SP_BP	db	9, 'MOV', 9, 'SP,BP', 0Dh

; TXT_POP_BP: The line "POP BP" (tab separated, ended by 0Dh) of the exit code; the same bytes go on
; with the line LEAVEW (TXT_LEAVEW; EPILOG_FRAME takes it for 186 or later code, MODEF_P186) and
; "RET" plus a tab (TXT_RET, EPILOG_RET), whose operand is EPILOG_RET_VALUE.
TXT_POP_BP	db	9, 'POP', 9, 'BP', 0Dh
TXT_LEAVEW	db	9, 'LEAVEW', 0Dh
	db	9, 'LEAVED', 0Dh
TXT_POP	db	9, 'POP', 9, 0
	db	0
	db	'f+q+', 0, 0
	db	'y+', 0, 0
	db	81h, '+', 0, 0

; EPILOG_LOCALS_LINES: SUB BP,2 and MOV SP,BP: the start of a far WINDOWS procedure's exit when it
; has locals (EPILOG_WINDOWS).
EPILOG_LOCALS_LINES	dw	DGROUP:TXT_SUB_BP_2, DGROUP:TXT_MOV_SP_BP, 0

; EPILOG_WINDOWS_LINES: The Windows exit code.
EPILOG_WINDOWS_LINES	dw	DGROUP:TXT_POP_DS
	dw	DGROUP:TXT_POP_BP, DGROUP:TXT_DEC_BP, 0, DGROUP:TXT_MOV_SP_BP
; LINES_ODD_EPILOG: the epilog of the ODDNEAR and ODDFAR types
LINES_ODD_EPILOG	dw	DGROUP:TXT_POP_BP, DGROUP:TXT_DEC_BP, 0

; EPILOG_HANDLERS: The exit code handler for each prolog type.
EPILOG_HANDLERS	dw	offset EPILOG_NORMAL, offset EPILOG_WINDOWS, offset EPILOG_ODDNEAR, offset EPILOG_ODDFAR
V_2BBC	db	8, '.ERRDIFI'
	db	8, '.ERRIDNI'

; STATEMENT_KEYWORDS: the keywords, each its length (or 80h and one character) then its letters, as
; LOAD_KEYWORDS reads them: first the 212h statement words, in the order of STATEMENT_HANDLER_TABLE
STATEMENT_KEYWORDS	db	7, 'COMMENT', 4, '.ERR', 6, '.ERRNZ', 5, '.ERRE', 5, '.ERR1', 5, '.ERR2'
	db	5, '.ERRB'
	db	7, '.ERRDEF', 7, '.ERRDIF', 7, '.ERRIDN', 6, '.ERRNB', 8, '.ERRNDEF'
	db	4, '%OUT', 5, 'TITLE', 6, 'SUBTTL', 2, 'IF', 3, 'IFE', 3, 'IF1', 3, 'IF2'
	db	3, 'IFB', 5, 'IFDEF', 5, 'IFDIF', 5, 'IFIDN', 4, 'IFNB', 6, 'IFNDEF'
	db	7, 'INCLUDE', 4, 'NAME', 5, 'EXTRN', 6, 'PUBLIC'
	db	4, 'REPT', 3, 'IRP', 4, 'IRPC'
	db	6, 'IFDIFI', 6, 'IFIDNI'
	db	0Ah, 'INCLUDELIB'
	db	6, 'ELSEIF', 7, 'ELSEIFE', 7, 'ELSEIF1', 7, 'ELSEIF2', 7, 'ELSEIFB', 9, 'ELSEIFDEF'
	db	9, 'ELSEIFDIF', 9, 'ELSEIFIDN', 8, 'ELSEIFNB', 0Ah, 'ELSEIFNDEF', 0Ah, 'ELSEIFDIFI'
	db	0Ah, 'ELSEIFIDNI'
	db	1, '%'
	db	4, 'COMM', 6, 'GLOBAL', 9, 'PUBLICDLL'
	db	5, 'WHILE', 4, 'GOTO'
	db	2, 'DB', 2, 'DW', 2, 'DD', 2, 'DQ', 2, 'DP', 2, 'DF'
	db	2, 'DT', 3, 'ADD', 2, 'OR', 3, 'ADC', 3, 'SBB', 3, 'AND', 3, 'SUB', 3, 'XOR', 3, 'CMP'
	db	4, 'XCHG', 4, 'TEST', 3, 'MOV', 3, 'ESC', 3, 'JMP', 4, 'CALL', 3, 'INT', 3, 'INC', 3, 'DEC'
	db	4, 'PUSH', 3, 'POP', 3, 'AAD', 3, 'AAM', 2, 'IN', 3, 'OUT', 3, 'LEA', 3, 'LDS', 3, 'LES'
	db	3, 'DIV', 3, 'MUL', 4, 'IDIV', 4, 'IMUL', 3, 'NEG', 3, 'NOT', 3, 'ROL', 3, 'ROR', 3, 'SAL'
	db	3, 'SHL', 3, 'SAR', 3, 'SHR', 3, 'RCL', 3, 'RCR', 3, 'AAA', 3, 'AAS', 3, 'CBW', 3, 'CLC'
	db	3, 'CLD', 3, 'CLI', 3, 'CMC', 5, 'CMPSB', 5, 'CMPSW', 3, 'CWD', 3, 'DAA', 3, 'DAS', 3, 'HLT'
	db	4, 'INTO', 4, 'IRET', 4, 'LAHF', 5, 'LODSB', 5, 'LODSW', 5, 'MOVSB', 5, 'MOVSW', 3, 'NOP'
	db	4, 'POPF', 5, 'PUSHF', 4, 'SAHF', 5, 'SCASB', 5, 'SCASW', 3, 'STC', 3, 'STD', 3, 'STI'
	db	5, 'STOSB', 5, 'STOSW', 4, 'WAIT', 5, 'XLATB', 4, 'STOS', 4, 'SCAS', 4, 'LODS', 4, 'XLAT'
	db	4, 'MOVS', 4, 'CMPS', 4, 'LOCK', 3, 'REP', 4, 'REPE', 4, 'REPZ', 5, 'REPNE', 5, 'REPNZ'
	db	5, 'SEGCS', 5, 'SEGDS', 5, 'SEGSS', 5, 'SEGES', 5, 'SEGFS', 5, 'SEGGS', 3, 'RET', 4, 'RETN'
	db	4, 'RETF', 2, 'JA', 4, 'JNBE', 3, 'JAE', 3, 'JNB', 3, 'JNC', 2, 'JB', 4, 'JNAE'
	db	2, 'JC', 3, 'JBE', 3, 'JNA', 4, 'JCXZ', 2, 'JE', 2, 'JZ', 2, 'JG', 4, 'JNLE', 3, 'JGE', 3, 'JNL'
	db	2, 'JL', 4, 'JNGE', 3, 'JLE', 3, 'JNG', 3, 'JNE', 3, 'JNZ', 3, 'JNO', 3, 'JNS', 3, 'JNP'
	db	3, 'JPO', 2, 'JO', 2, 'JP', 3, 'JPE', 2, 'JS', 4, 'LOOP', 5, 'LOOPE', 5, 'LOOPZ', 6, 'LOOPNE'
	db	6, 'LOOPNZ', 5, 'LOOPW', 6, 'LOOPWE', 6, 'LOOPWZ', 7, 'LOOPWNE', 7, 'LOOPWNZ', 4, 'FADD'
	db	4, 'FDIV', 5, 'FDIVR', 4, 'FMUL', 4, 'FSUB', 5, 'FSUBR', 4, 'FCOM', 5, 'FCOMP', 3, 'FST'
	db	5, 'F2XM1', 4, 'FABS', 4, 'FCHS', 5, 'FCLEX', 7, 'FDECSTP', 5, 'FDISI', 4, 'FENI', 7, 'FINCSTP'
	db	5, 'FINIT', 4, 'FLD1', 6, 'FLDL2E', 6, 'FLDL2T', 6, 'FLDLG2', 6, 'FLDLN2', 5, 'FLDPI', 4, 'FLDZ'
	db	4, 'FNOP', 6, 'FPATAN', 5, 'FPREM', 5, 'FPTAN', 7, 'FRNDINT', 6, 'FSCALE', 5, 'FSQRT', 4, 'FTST'
	db	4, 'FXAM', 7, 'FXTRACT', 5, 'FYL2X', 7, 'FYL2XP1', 6, 'FNCLEX', 6, 'FNDISI', 5, 'FNENI'
	db	6, 'FNINIT', 5, 'FADDP', 5, 'FDIVP', 6, 'FDIVRP', 5, 'FMULP', 5, 'FSUBP', 6, 'FSUBRP', 4, 'FXCH'
	db	6, 'FCOMPP', 5, 'FFREE', 5, 'FIADD', 5, 'FICOM', 6, 'FICOMP', 5, 'FIDIV', 6, 'FIDIVR'
	db	5, 'FIMUL', 4, 'FIST', 5, 'FISUB', 6, 'FISUBR', 5, 'FLDCW', 5, 'FSTCW', 5, 'FSTSW', 6, 'FNSTCW'
	db	6, 'FNSTSW', 6, 'FLDENV', 6, 'FRSTOR', 5, 'FSAVE', 6, 'FSTENV', 6, 'FNSAVE', 7, 'FNSTENV'
	db	3, 'FLD', 4, 'FSTP', 4, 'FILD', 5, 'FISTP', 4, 'FBLD', 5, 'FBSTP', 5, 'FWAIT', 6, 'FSETPM'
	db	5, 'FUCOM', 6, 'FUCOMP', 7, 'FUCOMPP', 6, 'FPREM1', 4, 'FCOS', 4, 'FSIN', 7, 'FSINCOS'
	db	5, 'PUSHA', 4, 'POPA', 5, 'LEAVE', 4, 'INSB', 4, 'INSW', 5, 'OUTSB', 5, 'OUTSW', 3, 'INS'
	db	4, 'OUTS', 5, 'BOUND', 5, 'ENTER', 4, 'ARPL', 4, 'CLTS', 4, 'LLDT', 4, 'LMSW', 3, 'LTR'
	db	4, 'SLDT', 4, 'SMSW', 3, 'STR', 4, 'VERR', 4, 'VERW', 4, 'LGDT', 4, 'LIDT', 4, 'SGDT', 4, 'SIDT'
	db	3, 'LAR', 3, 'LSL', 2, 'BT', 3, 'BTC', 3, 'BTR', 3, 'BTS'
	db	3, 'BSF', 3, 'BSR', 5, 'MOVSX', 5, 'MOVZX', 4, 'SHLD', 4, 'SHRD', 4, 'SETA', 5, 'SETAE'
	db	4, 'SETB', 5, 'SETBE', 4, 'SETC', 4, 'SETE', 4, 'SETG', 5, 'SETGE', 4, 'SETL', 5, 'SETLE'
	db	5, 'SETNA', 6, 'SETNAE', 5, 'SETNB', 6, 'SETNBE', 5, 'SETNC', 5, 'SETNE', 5, 'SETNG'
	db	6, 'SETNGE', 5, 'SETNL', 6, 'SETNLE', 5, 'SETNO', 5, 'SETNP', 5, 'SETNS', 5, 'SETNZ', 4, 'SETO'
	db	4, 'SETP', 5, 'SETPE', 5, 'SETPO', 4, 'SETS', 4, 'SETZ', 4, 'CWDE', 5, 'CMPSD', 3, 'CDQ'
	db	4, 'INSD', 5, 'IRETD', 5, 'LODSD', 5, 'MOVSD', 5, 'OUTSD', 5, 'POPAD', 5, 'POPFD', 6, 'PUSHAD'
	db	6, 'PUSHFD', 5, 'SCASD', 5, 'STOSD', 3, 'LSS', 3, 'LFS', 3, 'LGS', 5, 'LOOPD', 6, 'LOOPDE'
	db	6, 'LOOPDZ', 7, 'LOOPDNE', 7, 'LOOPDNZ', 5, 'JECXZ'
	db	6, '?DEBUG', 5, 'LOCAL', 3, 'ARG', 4, 'USES'
	db	6, 'ASSUME', 5, 'ALIGN', 7, 'DISPLAY', 6, 'DOSSEG', 5, 'MODEL', 7, 'CODESEG', 5, 'STACK'
	db	5, 'CONST', 7, 'DATASEG', 8, 'UDATASEG', 7, 'FARDATA', 8, 'UFARDATA'
	db	4, 'EVEN', 8, 'EVENDATA', 5, 'EXITM', 4, 'ENDM', 3, 'ERR', 5, 'ERRIF', 6, 'ERRIFE', 6, 'ERRIF1'
	db	6, 'ERRIF2', 6, 'ERRIFB', 8, 'ERRIFDEF', 8, 'ERRIFDIF', 8, 'ERRIFIDN', 7, 'ERRIFNB'
	db	9, 'ERRIFNDEF', 9, 'ERRIFDIFI', 9, 'ERRIFIDNI', 4, 'ELSE', 5, 'ENDIF', 3, 'ORG', 5, 'RADIX'
	db	5, 'P8086', 4, 'P186', 5, 'P286N', 4, 'P286', 5, 'P386N', 4, 'P386'
	db	5, 'PNO87', 5, 'P8087', 4, 'P287', 4, 'P387', 8, 'MULTERRS', 0Ah, 'NOMULTERRS', 4, 'WARN'
	db	6, 'NOWARN', 6, 'MASM51', 8, 'NOMASM51', 4, 'EMUL', 6, 'NOEMUL', 5, 'IDEAL', 4, 'MASM'
	db	6, 'QUIRKS', 5, 'JUMPS', 7, 'NOJUMPS', 5, 'SMART', 7, 'NOSMART', 6, 'LOCALS', 8, 'NOLOCALS'
	db	5, 'MACRO', 5, 'PURGE', 5, 'STRUC', 5, 'UNION', 6, 'RECORD'
	db	7, 'SEGMENT', 4, 'ENDS', 4, 'PROC', 4, 'ENDP', 5, 'LABEL', 5, 'GROUP', 3, 'END', 8, '%TABSIZE'
	db	5, '%CREF', 5, '%LIST', 7, '%NOCREF', 7, '%NOLIST', 5, '%MACS', 6, '%CONDS', 7, '%NOMACS'
	db	8, '%NOCONDS', 5, '%INCL', 7, '%NOINCL', 8, '%CREFALL', 8, '%CREFREF', 9, '%CREFUREF', 4, '%TOC'
	db	6, '%NOTOC', 5, '%SYMS', 7, '%NOSYMS', 5, '%CTLS', 7, '%NOCTLS', 6, '%TRUNC', 8, '%NOTRUNC'
	db	9, '%PUSHLCTL', 8, '%POPLCTL', 8, '%NEWPAGE', 9, '%PAGESIZE', 6, '%TITLE', 7, '%SUBTTL'
	db	6, '%DEPTH', 6, '%LINUM', 5, '%PCNT', 4, '%BIN', 5, '%TEXT'
	db	0Bh, 'STARTUPCODE'
	db	7, 'RETCODE'
	db	5, 'P486N', 4, 'P486'
	db	5, 'BSWAP', 4, 'XADD', 7, 'CMPXCHG'
	db	4, 'INVD', 6, 'WBINVD', 6, 'INVLPG'
	db	6, 'ENTERW', 6, 'ENTERD', 6, 'LEAVEW'
	db	6, 'LEAVED'
	db	7, 'VERSION', 0Ah, 'SMALLSTACK', 0Ah, 'LARGESTACK', 5, 'TABLE', 4, 'ENUM', 7, 'TYPEDEF'
	db	8, 'MASKFLAG', 7, 'SETFLAG', 8, 'TESTFLAG', 8, 'FLIPFLAG', 8, 'SETFIELD', 8, 'GETFIELD'
	db	8, 'FASTIMUL', 6, 'TBLPTR', 7, 'TBLINST', 7, 'TBLINIT', 8, 'EXITCODE'
	db	5, '.8086', 4, '.186', 4, '.286'
	db	5, '.286P', 5, '.286C', 4, '.386', 5, '.386P', 5, '.386C', 4, '.486', 5, '.486P', 5, '.486C'
	db	5, '.8087', 4, '.287', 4, '.387', 4, 'PAGE', 5, '.LIST', 6, '.XLIST', 5, '.CREF', 6, '.XCREF'
	db	5, '.LALL', 5, '.XALL', 5, '.SALL', 7, '.LFCOND', 7, '.SFCOND', 7, '.TFCOND', 6, '.RADIX'
	db	6, '.MODEL', 6, '.STACK', 5, '.CODE', 5, '.DATA', 6, '.DATA?', 8, '.FARDATA', 9, '.FARDATA?'
	db	8, '.STARTUP'
	db	5, '.EXIT'
	db	6, '.CONST', 6, '.ALPHA', 4, '.SEQ'

; MACRO_KEYWORDS: 61h words for the slots at SYM_LT on (FIND_KEYWORDS): macro, segment, model,
; language and other words
MACRO_KEYWORDS	db	81h, '<', 81h, '>'
	db	81h, '{', 81h, '}', 1, '?'
	db	5, 'LOCAL', 7, 'RETURNS'
	db	7, 'VIRTUAL'
	db	2, '@@', 2, '@B', 2, '@F', 9, '@CodeSize', 9, '@DataSize'
	db	6, '@32Bit'
	db	9, '@FileName'
	db	0Ah, '@Interface'
	db	4, '@Cpu', 9, '@WordSize', 6, '@Model', 7, '@curseg', 5, '@code', 5, '@data'
	db	8, '@fardata', 9, '@fardata?'
	db	6, '@stack', 7, '@ObjectGDosExit', 7

; STARTUP_NAME: "STARTUP", 7 letters: STARTUPCODE's.
STARTUP_NAME	db	'STARTUP'
	db	4, 'EXIT', 7

; PROCEND_NAME: "PROCEND", 7 letters: the exit code's source name.
PROCEND_NAME	db	'PROCEND'
	db	7, 'PROCBEG', 6, 'OBJDEF', 6, 'OBJEND', 7, 'TBLINIT', 7, 'TBLINST', 6, 'TBLPTR', 9, 'JMPMETHOD', 0Ah, 'CALLMETHOD', 8

; CALLPROC_NAME: "CALLPROC", and the lines of the extended CALL TASM queues as source text
CALLPROC_NAME	db	'CALLPROC'
	db	3, 'END'
	db	4, 'CODE', 4, 'DATA', 5, 'CONST', 3, 'BSS', 5, 'STACK'
	db	8, 'FAR_DATA', 7, 'FAR_BSS', 5, '_TEXT', 5, '_DATA', 4, '_BSS', 6, 'DGROUP', 4, 'BYTE'
	db	4, 'WORD', 5, 'DWORD', 4, 'PARA', 4, 'PAGE', 7, 'PRIVATE', 6, 'PUBLIC', 5, 'STACK', 6, 'COMMON'
	db	6, 'MEMORY', 2, 'AT', 5, 'USE16', 5, 'USE32', 7, 'VIRTUAL', 7, 'MEMPAGE', 8, 'READONLY'
	db	8, 'EXECONLY', 8, 'EXECREAD', 9, 'READWRITE', 8, 'FARSTACK', 9, 'NEARSTACK'
	db	3, 'DOS', 3, 'OS2', 6, 'OS_DOS', 6, 'OS_OS2', 5, 'USE16', 5, 'USE32'
	db	4, 'TINY'
	db	5, 'SMALL', 6, 'MEDIUM', 7, 'COMPACT', 5, 'LARGE', 4, 'HUGE', 6, 'TCHUGE', 7, 'TPASCAL'
	db	4, 'FLAT', 1, 'C', 1, 'B', 1, 'E', 1, 'L', 1, 'S'
	db	1, 'F', 1, 'V'
	db	3, 'BRK', 3, 'PRO', 3, 'ICG', 3, 'PDC', 3, 'ASS'
	db	3, 'OPS', 3, 'OPP', 3, 'OPI', 3, 'LCO', 3, 'OVF', 3, 'RES', 3, 'TPI', 3, 'PQK', 3, 'ALN'
	db	3, 'GTP', 3, 'MCP', 1, 'C', 5, 'BASIC', 7, 'FORTRAN', 6, 'PASCAL', 0Ah, 'NOLANGUAGE'
	db	6, 'PROLOG'
	db	3, 'CPP', 7, 'SYSCALL'
	db	6, 'NORMAL', 7, 'WINDOWS', 7, 'ODDNEAR', 6, 'ODDFAR'
	db	6, 'METHOD', 6, 'GLOBAL', 4, 'NEAR', 3, 'FAR', 4, 'M400', 4, 'M500'
	db	4, 'M510', 4, 'M520', 4, 'T100', 4, 'T101', 4, 'T200', 4, 'T250'
	db	4, 'T300', 1, '%'
	db	5, 'MACRO', 4, 'REPT', 3, 'IRP', 4, 'IRPC', 4, 'ENDM'
	db	5, 'WHILE', 81h, '=', 3, 'REQ', 4, 'REST', 6, 'VARARG'

; NAMED_KEYWORDS: 53h words for the slots at NAMED_SLOTS on: words after a name, operators and types
NAMED_KEYWORDS	db	7, 'SIZESTR', 6, 'CATSTR', 6, 'SUBSTR', 5, 'INSTR'
	db	2, 'DP', 2, 'DF'
	db	81h, ':', 81h, '=', 2, 'DB', 2, 'DW'
	db	2, 'DD', 3, 'EQU', 2, 'DQ', 2, 'DT', 4, 'PROC', 4, 'ENDP', 5, 'LABEL'
	db	7, 'SEGMENT', 4, 'ENDS', 5, 'GROUP', 5, 'MACRO', 5, 'STRUC', 6, 'RECORD', 5, 'UNION'
	db	5, 'TABLE', 4, 'ENUM', 7, 'TYPEDEF'
	db	81h, ']'
	db	3, 'DUP', 1, '.'
	db	81h, '|'
	db	81h, ')', 81h, ',', 1, '$', 3, 'ABS', 4, 'USES', 2, 'ST', 7, 'NOTHING'
	db	3, 'PTR', 7, 'UNKNOWN', 4, 'BYTE', 4, 'WORD', 5, 'DWORD', 5, 'QWORD', 5, 'PWORD', 5, 'FWORD'
	db	5, 'TBYTE', 5, 'SHORT', 4, 'NEAR', 3, 'FAR', 4, 'PROC', 7, 'DATAPTR', 7, 'CODEPTR', 5, '.TYPE'
	db	5, 'SHORT', 5, 'SMALL', 5, 'LARGE', 7, 'SYMTYPE', 2, 'OR', 3, 'XOR', 3, 'AND', 3, 'NOT', 2, 'EQ'
	db	2, 'NE', 2, 'LT', 2, 'LE', 2, 'GT', 2, 'GE', 81h, '+', 81h, '-', 81h, '*', 81h, '/', 3, 'MOD'
	db	3, 'SHL', 3, 'SHR', 4, 'TYPE', 4, 'HIGH', 3, 'LOW', 6, 'OFFSET', 3, 'SEG', 4, 'THIS', 81h, '['
	db	81h, '(', 6, 'LENGTH', 4, 'SIZE', 4, 'MASK', 5, 'WIDTH'

; REGISTER_NAMES: 2Ch register names, for the slots at REGISTER_SYMBOLS on
REGISTER_NAMES	db	2, 'AL', 2, 'CL', 2, 'DL', 2, 'BL', 2, 'AH', 2, 'CH', 2, 'DH', 2, 'BH', 3, 'EAX'
	db	3, 'ECX'
	db	3, 'EDX', 3, 'EBX', 3, 'ESP', 3, 'EBP', 3, 'ESI', 3, 'EDI', 3, 'CR0', 3, 'CR2', 3, 'CR3'
	db	3, 'DR0', 3, 'DR1', 3, 'DR2', 3, 'DR3', 3, 'DR6', 3, 'DR7', 3, 'TR3', 3, 'TR4', 3, 'TR5'
	db	3, 'TR6', 3, 'TR7', 2, 'AX', 2, 'CX', 2, 'DX', 2, 'BX', 2, 'SP', 2, 'BP', 2, 'SI', 2, 'DI'
	db	2, 'ES', 2, 'CS', 2, 'SS', 2, 'DS', 2, 'FS', 2, 'GS'

; TYPE_NAMES: 0Ah type names
TYPE_NAMES	db	4, 'BYTE', 4, 'WORD', 5, 'DWORD', 5, 'QWORD', 5, 'PWORD', 5, 'FWORD', 5, 'TBYTE'
	db	4, 'NEAR'
	db	3, 'FAR', 1, '?'

; SEGREG_AND_FPU_NAMES: 1Bh words: segment registers, the emulator fixup names, and instructions
SEGREG_AND_FPU_NAMES	db	2, 'DS', 2, 'SS', 2, 'ES', 2, 'CS', 2, 'FS', 2, 'GS', 6, 'FIWRQQ', 6, 'FIDRQQ'
	db	6, 'FIARQQ'
	db	6, 'FICRQQ', 6, 'FIERQQ', 6, 'FISRQQ', 6, 'FIFRQQ', 6, 'FIGRQQ', 6, 'FJARQQ', 6, 'FJCRQQ'
	db	6, 'FJSRQQ', 6, 'FJFRQQ', 6, 'FJGRQQ', 3, 'ADD', 3, 'SUB', 3, 'CMP', 3, 'MOV', 3, 'JMP'
	db	4, 'CALL', 4, 'PUSH', 3, 'POP'

; COMMAND_TAIL_PTR: Offset of the DOS command tail in the PSP, where argument reading starts.
COMMAND_TAIL_PTR	dw	0

; PSP_SEGMENT: Segment of the program segment prefix, also the command tail's segment.
PSP_SEGMENT	dw	0

; PROGRAM_PATH_OFFSET: Offset of TASM's own path in the environment block, used to find TASM.CFG.
PROGRAM_PATH_OFFSET	dw	0

; ENVIRONMENT_SEGMENT: Segment of the DOS environment block, zero before DOS 3.
ENVIRONMENT_SEGMENT	dw	0
	db	0
V_3EDE	db	0, 0

; SAVED_INT18_VECTOR: Original INT 18h vector saved by HOOK_INT18 and restored at exit (4 bytes).
SAVED_INT18_VECTOR	dd	0
FIND_DATA	db	23 dup (0)	; DOS's data area (DTA) for the wildcard search for source files.
; FOUND_NAME: The name the search found (FIND_COMMON copies it down from the DTA's +1Eh).
FOUND_NAME	db	20 dup (0)

; SWITCH_CHAR: The switch character last seen on the command line, a slash or a hyphen.
SWITCH_CHAR	db	0

; ASSEMBLY_FATAL: Set when the assembly of the current file ended in a fatal error.
ASSEMBLY_FATAL	db	0
	db	0

; FREE_MEMORY_SEGMENT: First free paragraph above DGROUP and the stack, given to the heap.
FREE_MEMORY_SEGMENT	dw	0

; FREE_MEMORY_PARAS: Number of free paragraphs from the free memory segment to the top of memory.
FREE_MEMORY_PARAS	dw	0

; STARTUP_CODE_SEGMENT: Segment of the startup code area given back to the heap once assembly
; starts.
STARTUP_CODE_SEGMENT	dw	0

; STARTUP_CODE_PARAS: Size in paragraphs of the startup code area given back to the heap.
STARTUP_CODE_PARAS	dw	0

; ARG_POINTER: Far pointer to the next character of the arguments, in the command tail or a response
; file buffer.
ARG_POINTER	dd	0

; RESPONSE_HANDLE: DOS handle of the response file being read, zero for the command line.
RESPONSE_HANDLE	dw	0

; RESPONSE_STACK_TOP: Top of the stack of suspended argument sources for nested response files.
RESPONSE_STACK_TOP	dw	0

; RESPONSE_BUFFER_END: End of the data read into the response file buffer.
RESPONSE_BUFFER_END	dw	0

; PEEKED_ARG_CHAR: Argument character read ahead by PEEK_ARG_CHAR, zero when none.
PEEKED_ARG_CHAR	db	0

; ARG_DELIMITER: The character that ended the last file name argument, such as a comma or semicolon.
ARG_DELIMITER	db	0

; ARG_TEXT_DEST: Where COPY_ARG_TEXT puts the text of the current argument.
ARG_TEXT_DEST	dw	0

; FILE_ERROR_COUNT: Errors reported for the file being assembled, shown as Error messages.
FILE_ERROR_COUNT	dw	0

; FILE_WARNING_COUNT: Warnings reported for the file being assembled, shown as Warning messages.
FILE_WARNING_COUNT	dw	0

; MAX_PASSES: Number of passes allowed by the /m option, used to show the passes made.
MAX_PASSES	dw	0

; ARG_DEFAULT_NAME: Default file name used when a listing or cross reference field is left empty
; after a comma.
ARG_DEFAULT_NAME	dw	0

; OPTION_SWITCH_TEXT: Text of the option being handled, switch character first, for error messages.
OPTION_SWITCH_TEXT	db	0, 0, 0, 0, 0
V_3F32	equ	$-3

; SOURCE_FILE_NAME: Name of the source file, also used for response file names.
SOURCE_FILE_NAME	db	80 dup (0)

; OBJECT_FILE_NAME: Name of the object file, with .OBJ by default.
OBJECT_FILE_NAME	db	80 dup (0)

; LIST_FILE_NAME: Name of the listing file, also used as a scratch text buffer.
LIST_FILE_NAME	db	80 dup (0)

; XREF_FILE_NAME: Name of the cross reference file, with .XRF by default.
XREF_FILE_NAME	db	80 dup (0)
; MODULE_NAME: The name of the object module: the source file's, without drive, directory and
; extension.
MODULE_NAME	db	12 dup (0)
; RESPONSE_STACK: The argument sources put aside while a nested response file is read (RSTK_*
; records).
EXIT_CODE	label	byte
RESPONSE_STACK	db	96 dup (0)
ASSEMBLY_FAILED	equ	$-95
READING_CONFIG_FILE	equ	$-94
ASSEMBLY_ACTIVE	equ	$-93
DELETE_OBJECT_FILE	equ	$-92
OPTION_BLOCK_LIMIT	equ	$-91
FIRST_OPTION_SET	equ	$-89
CURRENT_OPTION_SET	equ	$-85
OPTION_BLOCK_END	equ	$-81
CONSOLE_FLAGS	equ	$-79
FILES_ASSEMBLED	equ	$-77
TOTAL_ERRORS	equ	$-75
TOTAL_WARNINGS	equ	$-73
TOTAL_FATAL_ERRORS	equ	$-71
SOURCE_NAME_PTR	equ	$-69
SOURCE_FILE_COUNT	equ	$-67
LISTING_FILE_COUNT	equ	$-65
	db	33 dup (0)
RESPONSE_STACK_END	db	0, 0
V_4104	db	0, 0
V_4106	db	0, 0
V_4108	db	0, 0
FATAL_EXIT_SP	db	0, 0
TRIAL_PARSE_SP	db	0, 0
RECORDED_ERROR_COUNT	db	0, 0
RECORDED_MESSAGE_COUNT	db	0, 0, 0, 0
OPTION_FLAGS	db	0, 0
PASSES_LEFT	db	0, 0
SIGNIFICANT_LENGTH	db	0, 0
V_411A	db	0, 0
V_411C	db	0, 0
START_LIST_FLAGS	db	0, 0
MAX_RECORDED_MESSAGES	db	0, 0
MAX_RECORDED_ERRORS	db	0, 0
V_4124	db	0
FATAL_ERROR_CODE	db	0
PASS_FLAGS	db	0
LINE_STATUS_FLAGS	db	0
TRIAL_PARSE_ACTIVE	db	0
ERRORS_HELD_OFF	db	0
USED_386	db	0
QDEBUG_MODULE_SET	db	0
LOCATION_CHANGED	db	0
ANOTHER_PASS_NEEDED	db	0, 0

; CHAR_CLASSES: the class bits of each character, for XLAT (2: a blank)
CHAR_CLASSES	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 8, 40h, 8, 80h, 80h, 80h, 40h, 8, 8, 8, 8, 8, 8, 4, 8, 10h, 10h, 10h, 10h, 10h, 10h, 10h, 10h
	db	10h, 10h, 8, 1, 8, 8, 8, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h
	db	80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 8, 0, 8, 8, 80h, 8, 0A0h
	db	0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h
	db	0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 8, 8, 8, 8, 8, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
DATA	ends

BSS	segment byte public 'BSS'
	db	1 dup (?)
FREE_LIST	db	2 dup (?)
HANDLE_FREE_LIST	db	2 dup (?)
FIRST_HANDLE_TABLE	db	2 dup (?)
LAST_HANDLE_TABLE	db	2 dup (?)
XREF_POOL_NEXT	db	2 dup (?)
XREF_POOL_LEFT	db	2 dup (?)
LIST_BANNER_PTR	db	2 dup (?)
; LIST_SOURCE_NAME_PTR: Pointer to the source file name LIST_INIT puts on the second page heading
; line.
LIST_SOURCE_NAME_PTR	db	2 dup (?)
; SYMTAB_SECTION_PTR: Current entry in the table at SYMTAB_SECTIONS of symbol table sections (kind,
; heading, writer).
SYMTAB_SECTION_PTR	db	2 dup (?)
DEPTH_FIELD	db	4 dup (?)
DEPTH_FIELD_GAP	db	2 dup (?)
; DEPTH_FIELD_WIDTH: Width of the nesting depth field set by %DEPTH (field descriptor at
; DEPTH_FIELD, offset 6).
DEPTH_FIELD_WIDTH	db	4 dup (?)
; LINUM_FIELD: Line number field descriptor, its first word the first text buffer segment.
LINUM_FIELD	db	0Ah dup (?)
PCNT_FIELD	db	4 dup (?)
; PCNT_FIELD_GAP: Blanks after the location counter field (field descriptor at PCNT_FIELD, offset
; 4).
PCNT_FIELD_GAP	db	2 dup (?)
; PCNT_FIELD_WIDTH: Width of the location counter field set by %PCNT (field descriptor at
; PCNT_FIELD, offset 6).
PCNT_FIELD_WIDTH	db	4 dup (?)
; LIST_CODE_FIELD: Code bytes field descriptor (%BIN), also the type and value column of the symbol
; table.
LIST_CODE_FIELD	db	0Ah dup (?)
; LIST_TEXT_FIELD: Source text field descriptor (%TEXT), also the name column of the symbol table.
LIST_TEXT_FIELD	db	0Ah dup (?)
; BANNER_FIELD: Field descriptor of the first page heading line, with banner, date and time.
BANNER_FIELD	db	2 dup (?)
; BANNER_FIELD_BUFFER: Text buffer segment of the first page heading line with banner, date and time
; (descriptor at BANNER_FIELD).
BANNER_FIELD_BUFFER	db	4 dup (?)
BANNER_FIELD_WIDTH	db	4 dup (?)
SOURCE_FIELD	db	2 dup (?)
; SOURCE_FIELD_BUFFER: Text buffer segment of the page heading line with the source file name
; (descriptor at SOURCE_FIELD).
SOURCE_FIELD_BUFFER	db	4 dup (?)
SOURCE_FIELD_WIDTH	db	4 dup (?)
TITLE_FIELD	db	6 dup (?)
; TITLE_FIELD_WIDTH: Width of the TITLE heading field, the page width (descriptor at TITLE_FIELD).
TITLE_FIELD_WIDTH	db	4 dup (?)
SUBTITLE_FIELD	db	6 dup (?)
; SUBTITLE_FIELD_WIDTH: Width of the SUBTTL heading field, the page width (descriptor at
; SUBTITLE_FIELD).
SUBTITLE_FIELD_WIDTH	db	4 dup (?)
XREF_FIELD	db	6 dup (?)
; XREF_FIELD_WIDTH: Width of the symbol table's cross reference column (descriptor at XREF_FIELD).
XREF_FIELD_WIDTH	db	4 dup (?)
; LIST_ERROR_FIELD: Error message field descriptor: the listing's error buffer, a block per message,
; each listed on a line of the page width below its source line (LIST_ERROR_LINE; only the first
; under %TRUNC).
LIST_ERROR_FIELD	db	0Ah dup (?)
; LIST_OUT_POS: Offset of the end of the text in the listing output buffer, a far pointer with the
; buffer segment.
LIST_OUT_POS	db	2 dup (?)
V_42B2	db	2 dup (?)
LIST_BUFFER_BYTES	db	2 dup (?)
LIST_LINE_START	db	2 dup (?)
LIST_BUFFER_PARAS	db	2 dup (?)
XREF_RECORD_START	db	2 dup (?)
LIST_FILE_HANDLE	db	2 dup (?)
LIST_PAGE_NUMBER	db	2 dup (?)
LIST_SECTION_NUMBER	db	2 dup (?)
LIST_PAGE_LINES	db	2 dup (?)
; LIST_LINE_NUMBER: Listing line number shown in the line number field and kept in cross reference
; entries.
LIST_LINE_NUMBER	db	2 dup (?)
LIST_VALUE	db	2 dup (?)
V_42C8	db	2 dup (?)
LIST_PAGE_LENGTH	db	2 dup (?)
LIST_PAGE_WIDTH	db	4 dup (?)
XREF_SOURCE_NUMBER	db	2 dup (?)
SYMTAB_SYMBOL	db	2 dup (?)
SYMTAB_GROUP	db	2 dup (?)
; SYMTAB_SYMBOL_INFO: Word at +1Ch of the listed symbol (SYMBOL_KIND's DI), or a structure member's
; type symbol (SMNODE_TYPE); read only for a label or member, as its type symbol, whose name is
; written after a Struct type (SYMTAB_STRUC_NAME).
SYMTAB_SYMBOL_INFO	db	2 dup (?)
SYMTAB_SYMBOL_SEGMENT	db	2 dup (?)
SYMTAB_SEGMENT_ATTRS	db	2 dup (?)
SYMTAB_ENTRY	db	2 dup (?)
; XREF_TREE_PARENT: Parent node where taking symbols in name order from the cross reference tree
; goes on.
XREF_TREE_PARENT	db	2 dup (?)
SORTED_SYMBOLS_TAIL	db	2 dup (?)
SORTED_SYMBOLS	db	2 dup (?)
XREF_TREE_ROOT	db	2 dup (?)
SYMTAB_SYMBOL_KIND	db	1 dup (?)
LIST_AT_PAGE_TOP	db	1 dup (?)
; LIST_LINE_UNLISTED: Nonzero when the current line is not listed; also holds a symbol class flag
; for cross reference records.
LIST_LINE_UNLISTED	db	1 dup (?)
LIST_LINE_CONTINUES	db	1 dup (?)
TABLE_HEADING_PENDING	db	1 dup (?)
LIST_TAB_SIZE	db	3 dup (?)
HASH_TABLE_SEG	db	2 dup (?)
HASH_TABLE_PARAS	db	2 dup (?)
HASH_TABLE_SLOTS	db	2 dup (?)
HASH_SLOTS_LEFT	db	2 dup (?)
HASH_SLOT_MASK	db	2 dup (?)
SYMBOL_POOL_NEXT	db	2 dup (?)
SYMBOL_POOL_LEFT	db	2 dup (?)
SYMBOL_DATA_POOL_NEXT	db	2 dup (?)
SYMBOL_DATA_POOL_LEFT	db	6 dup (?)
SIGNIFICANT_NAME_END	db	2 dup (?)
LEXER_FLAGS	db	2 dup (?)
V_4308	db	2 dup (?)
FOR_EACH_SYMBOL_ROUTINE	db	2 dup (?)
; LINE_BUFFER: Buffer holding the current source line, also used for the source file name on the
; command line.
LINE_BUFFER	db	400h dup (?)
; NAME_BUFFER: Buffer for the current name, string or number text, also the object file name on the
; command line.
NAME_BUFFER	db	400h dup (?)
TEXT_BUFFER	db	400h dup (?)
TOKEN_TABLE	db	800h dup (?)
MACRO_ARGS_LENGTH	db	2 dup (?)
LINE_SCAN_POS	db	2 dup (?)
TOKENS_END	db	2 dup (?)
V_5712	db	2 dup (?)
V_5714	db	1 dup (?)
; LINE_FULLY_TOKENIZED: Set when the whole line has been tokenized so SKIP_REST_OF_LINE does
; nothing.
LINE_FULLY_TOKENIZED	db	0Ah dup (?)
V_571F	db	3 dup (?)
V_5722	db	2 dup (?)
; SPARE_FILE_HANDLES: Count of file handles DOS_INIT could open, up to 16, used to limit open source
; files.
SPARE_FILE_HANDLES	db	2 dup (?)
EXPR_STACK_LIMIT	db	2 dup (?)
V_5728	db	2 dup (?)
V_572A	db	2 dup (?)
V_572C	db	2 dup (?)
V_572E	db	2 dup (?)
V_5730	db	2 dup (?)
V_5732	db	2 dup (?)
COUNTRY_INFO	db	20h dup (?)
V_5754	db	2 dup (?)
INCLUDE_PATH_HEAD	db	2 dup (?)
INCLUDE_PATH_TAIL	db	2 dup (?)
; INCLUDE_FILE_PATH: The path of the include file that FIND_INCLUDE tries, and its result.
INCLUDE_FILE_PATH	db	40h dup (?)
; INCLUDE_NAME_PART: The last part of the include file's name, put after each include directory.
INCLUDE_NAME_PART	db	0Dh dup (?)
INCLUDE_FIND_DATA	db	2Bh dup (?)
SOURCE_STATE	label	byte
READ_SOURCE_SEGMENT	db	2 dup (?)
SOURCE_LIST_HEAD	db	2 dup (?)
SOURCE_LIST_TAIL	db	2 dup (?)
BUFFERED_SOURCE_HEAD	db	2 dup (?)
BUFFERED_SOURCE_TAIL	db	2 dup (?)
OPEN_FILE_HEAD	db	2 dup (?)
OPEN_FILE_TAIL	db	2 dup (?)
SOURCE_PARAS_LEFT	db	2 dup (?)
OPEN_FILES_LEFT	db	2 dup (?)
SOURCE_READ_SIZE	db	2 dup (?)
V_57E6	db	2 dup (?)
V_57E8	db	2 dup (?)
V_57EA	db	2 dup (?)
V_57EC	db	2 dup (?)
V_57EE	db	2 dup (?)
V_57F0	db	2 dup (?)
V_57F2	db	2 dup (?)
V_57F4	db	2 dup (?)
V_57F6	db	2 dup (?)
V_57F8	db	2 dup (?)
V_57FA	db	2 dup (?)
V_57FC	db	2 dup (?)
V_57FE	db	2 dup (?)
TEXT_QUEUE_SEG	db	2 dup (?)
; TEXT_QUEUE_PTR: Far pointer to the link where the next text block of the chain being built is
; stored (first a source's SRC_BLOCKS, then the last block's +0).
TEXT_QUEUE_PTR	db	2 dup (?)
V_5804	db	2 dup (?)
SOURCE_POOL_SEG	db	2 dup (?)
SOURCE_POOL_LEFT	db	2 dup (?)
SOURCE_FILE_CALLBACK	db	4 dup (?)
V_580E	db	402h dup (?)
V_5C10	db	2 dup (?)
V_5C12	db	2 dup (?)
V_5C14	db	2 dup (?)
V_5C16	db	2 dup (?)
V_5C18	db	2 dup (?)
V_5C1A	db	2 dup (?)
V_5C1C	db	2 dup (?)
V_5C1E	db	2 dup (?)
V_5C20	db	2 dup (?)
V_5C22	db	2 dup (?)
V_5C24	db	2 dup (?)
V_5C26	db	2 dup (?)
ERROR_LIST_HEAD	db	2 dup (?)
ERROR_LIST_TAIL	db	2 dup (?)
ERROR_MERGE_POS	db	2 dup (?)
NEXT_LISTED_ERROR	db	2 dup (?)
ERROR_PRINT_ROUTINE	db	2 dup (?)
MESSAGES_TO_REPORT	db	2 dup (?)
ERRORS_TO_REPORT	db	2 dup (?)
ERROR_LINE	db	1000h dup (?)
OBJ_ITEM_HEAD	db	2 dup (?)
OBJ_ITEM_TAIL	db	2 dup (?)
SORTED_SEGMENT_HEAD	db	2 dup (?)
SORTED_SEGMENT_TAIL	db	2 dup (?)
NEXT_TYPE_INDEX	db	2 dup (?)
OBJ_POOL_SEG	db	2 dup (?)
OBJ_POOL_LEFT	db	2 dup (?)
; DEBUG_ENTRY_BLOCK: Open block (object item kind OBJK_DEBUG_STREAM) of the debug entry stream:
; ?DEBUG records, scope begin/end, local symbols and ?DEBUG L lines (DEBUG_ENTRY_ROOM;
; WRITE_DEBUG_STREAMS).
DEBUG_ENTRY_BLOCK	db	2 dup (?)
LINE_STREAM_BLOCK	db	2 dup (?)
LINE_SOURCE_FILE	db	2 dup (?)
LINE_SEGMENT	db	2 dup (?)
LINE_GROUP	db	2 dup (?)
LINE_OFFSET	db	2 dup (?)
V_6C50	db	2 dup (?)
LINE_NUMBER	db	2 dup (?)
LINES_RECORD_OPEN	db	1 dup (?)
THEADR_TEXT_PTR	db	2 dup (?)
; KIND_ITEM_WRITTEN: Set when an item of the kind being walked wrote its record, such as the module
; header.
KIND_ITEM_WRITTEN	db	1 dup (?)
LIDATA_RECORD_OPEN	db	2 dup (?)
DATA_SEGMENT_INDEX	db	2 dup (?)
DATA_OFFSET	db	4 dup (?)
DATA_RUN_START	db	2 dup (?)
DATA_RUN_END	db	2 dup (?)
LIDATA_BLOCK_HEADER	db	2 dup (?)
LIDATA_LEAF_HEADER	db	2 dup (?)
OBJ_BUFFER_SIZE	db	2 dup (?)
COMDEF_LENGTH	db	4 dup (?)
; COMDEF_DATA_TYPE: Kind passed in CH to WRITE_COMDEF choosing near 62h, far 61h or another data
; type byte.
COMDEF_DATA_TYPE	db	1 dup (?)
PENDING_RECORD_TYPE	db	1 dup (?)
; PENDING_RECORD_KEY: Base segment index of the pending LINNUM record, or the offset of the pending
; COMENT record's flag byte for member records.
PENDING_RECORD_KEY	db	2 dup (?)
; LINNUM_GROUP_INDEX: Base group index of the pending LINNUM record, compared to decide whether a
; line entry can join it.
LINNUM_GROUP_INDEX	db	2 dup (?)
; PENDING_RECORD_END: Far pointer to the end of the object record being built in the record buffer.
PENDING_RECORD_END	db	4 dup (?)
OBJ_BUFFER_USED	db	2 dup (?)
TRANSLATOR_TEXT	db	2 dup (?)
LNAMES_INDEX_COUNT	db	2 dup (?)
GROUP_INDEX_COUNT	db	2 dup (?)
SEGMENT_INDEX_COUNT	db	2 dup (?)
EXTERNAL_INDEX_COUNT	db	2 dup (?)
SOURCE_FILE_INDEX_COUNT	db	2 dup (?)
SEGDEF_NAME_INDEX	db	2 dup (?)
SEGDEF_CLASS_INDEX	db	2 dup (?)
DATA_RECORD_SEGMENT	db	2 dup (?)
; DATA_RECORD_START: Offset in the record buffer where the data bytes of the LEDATA or LIDATA record
; start.
DATA_RECORD_START	db	2 dup (?)
OBJ_FILE_HANDLE	db	2 dup (?)
SEGDEF_SIZE_LOW	db	2 dup (?)
; OMF_RECORD_32BIT: Set when the LIDATA or MODEND record being written uses 32 bit fields.
OMF_RECORD_32BIT	db	2 dup (?)
SEGMENT_STACK	db	2 dup (?)
; DUP_STACK: Chain of blocks for the open DUP blocks, each saving the outer data list and location.
DUP_STACK	db	2 dup (?)
PROC_STACK	db	2 dup (?)
STRUCTURE_STACK	db	2 dup (?)
EMITTED_COUNT	db	2 dup (?)
EMITTED_BYTES	db	100h dup (?)
LIST_FIXUP_MARK	db	2 dup (?)
; PASS_EXPECTED_LOCATION: Location counter the last pass reached after this line, checked by
; PASS_COMPARE_LOCATION.
PASS_EXPECTED_LOCATION	db	4 dup (?)
SOURCE_LINE_NUMBER	db	2 dup (?)
LOCATION_COUNTER	db	2 dup (?)
V_6DA8	db	2 dup (?)
; LOCAL_SCOPE_PROC: Symbol (a procedure, or outside one a label) that scopes local @@ names; with
; /zi its debug scope begins when it is set (SET_LOCAL_SCOPE_PROC) and ends when it is cleared
; (END_LOCAL_SCOPE).
LOCAL_SCOPE_PROC	db	2 dup (?)
LINE_SOURCE	db	2 dup (?)
; MODE_FLAGS: Assembly mode flags set by IDEAL, MASM, QUIRKS, LOCALS, JUMPS, SMART, EMUL, MULTERRS
; and the processor directives.
MODE_FLAGS	db	2 dup (?)
CURRENT_SEGMENT	db	2 dup (?)
LOCAL_PREFIX	db	2 dup (?)
WARNING_FLAGS	db	2 dup (?)
ANON_LABEL_COUNTER	db	2 dup (?)
; RADIX_AND_STACK_FLAGS: Radix code in the low bits plus far procedure, in procedure, FARSTACK and
; TPASCAL flags.
RADIX_AND_STACK_FLAGS	db	1 dup (?)
MODEL_AND_LANGUAGE	db	1 dup (?)
; CURRENT_DATA_LIST: Data list of the current segment, structure or DUP block that emitted data goes
; to.
CURRENT_DATA_LIST	db	2 dup (?)
CURRENT_STRUCTURE	db	2 dup (?)
STRUC_START_LOCATION	db	4 dup (?)
STRUC_SIZE_SO_FAR	db	2 dup (?)
V_6DC4	db	2 dup (?)
STRUC_IS_UNION	db	2 dup (?)
STATEMENT_DISPATCHER	db	2 dup (?)
V_6DCA	db	2 dup (?)
V_6DCC	db	2 dup (?)
V_6DCE	db	2 dup (?)
SCOPE_START_SOURCE	db	2 dup (?)
SCOPE_START_LINE	db	2 dup (?)
USES_REGISTERS	db	10h dup (?)
PROC_ARG_SIZE	db	4 dup (?)
PROC_LOCAL_SIZE	db	4 dup (?)
V_6DEC	db	2 dup (?)
CURRENT_PROC	db	2 dup (?)
; LISTING_FLAGS: Listing control flags set by the percent listing directives such as TRUNC, SYMS,
; CREF, TOC and MACS.
LISTING_FLAGS	db	2 dup (?)
TITLE_LENGTH	db	2 dup (?)
SYM_DGROUP	db	2 dup (?)
V_6DF6	db	2 dup (?)
USES_COUNT	db	1 dup (?)
LOCATION_LISTED	db	1 dup (?)
END_SEEN	db	1 dup (?)
LISTCTL_DEPTH	db	1 dup (?)
; PROC_LANGUAGE_FLAGS: Current procedure's language and prolog type, with a flag for a pending
; prolog.
PROC_LANGUAGE_FLAGS	db	1 dup (?)
MODEL_PROLOG_TYPE	db	1 dup (?)
STARTUP_SEEN	db	1 dup (?)
COND_DEPTH	db	1 dup (?)
COND_FALSE_LEVEL	db	1 dup (?)
COND_TRUE_LEVEL	db	1 dup (?)
PREFIX_EMITTED	db	1 dup (?)
SIMPLIFIED_SEG_DEPTH	db	2 dup (?)
V_6E05	db	1 dup (?)
V_6E06	db	1 dup (?)
PAGE_TITLE	db	101h dup (?)
V_6F08	db	2 dup (?)
V_6F0A	db	2 dup (?)
V_6F0C	db	2 dup (?)
; LINE_START_LOCATION: Location counter at the start of the current line, kept for the multipass
; list.
LINE_START_LOCATION	db	4 dup (?)
V_6F12	db	22h dup (?)
V_6F34	db	2 dup (?)
V_6F36	db	2 dup (?)
V_6F38	db	2 dup (?)
; PASS_LIST_HEAD: Head of the multipass list of source places with their location counters and
; states.
PASS_LIST_HEAD	db	2 dup (?)
PASS_BLOCK_NEXT	db	2 dup (?)
PASS_BLOCK_PARAS_LEFT	db	2 dup (?)
; PASS_TAIL_LINK: Far pointer to the link word where the next multi pass entry is chained, also the
; current entry in PASS_REPLAY_LINES.
PASS_TAIL_LINK	db	2 dup (?)
V_6F42	db	2 dup (?)
; PASS_LAST_STATE_ENTRY: Segment of the last pass list entry that holds a full copy of the assembly
; state.
PASS_LAST_STATE_ENTRY	db	2 dup (?)
; PASS_STATE_SOURCE: Source record taken from the last state entry, compared with the current source
; when replaying.
PASS_STATE_SOURCE	db	2 dup (?)
; NUMBER_BUFFER: Buffer of up to ten bytes holding a parsed number, quoted value or 80 bit real.
NUMBER_BUFFER	db	2 dup (?)
V_6F4A	db	1 dup (?)
V_6F4B	db	1 dup (?)
V_6F4C	db	4 dup (?)
V_6F50	db	1 dup (?)
V_6F51	db	0F7h dup (?)
STRING_VALUE	db	104h dup (?)
; NUMBER_COPY: A copy of the number at NUMBER_BUFFER, 10 bytes, for the multiword and real
; arithmetic.
NUMBER_COPY	db	0Bh dup (?)
NUMBER_NEGATIVE	db	1 dup (?)
LEFT_OPERAND	db	2 dup (?)
; MIDDLE_OPERAND: Segment of the middle operand of a three operand instruction, also a member name
; temporary.
MIDDLE_OPERAND	db	2 dup (?)
RIGHT_OPERAND	db	2 dup (?)
; DEST_WRITTEN_FLAG: Nonzero when the encoder writes its destination operand, as in INC, shifts or
; arithmetic other than CMP.
DEST_WRITTEN_FLAG	db	2 dup (?)
; DEFAULT_SEGMENT_REG: Register symbol of the default segment register for the memory operand, DS or
; ES.
DEFAULT_SEGMENT_REG	db	2 dup (?)
FIRST_REGISTER_SYMBOL	db	2 dup (?)
; FIRST_TYPE_SYMBOL: First type keyword symbol such as BYTE or WORD, the base for the type size
; table.
FIRST_TYPE_SYMBOL	db	2 dup (?)
KEPT_OPERAND_NEXT	db	2 dup (?)
KEPT_OPERAND_LEFT	db	2 dup (?)
OPERAND_BLOCK_LIST	db	2 dup (?)
OPERAND_POOL_NEXT	db	2 dup (?)
OPERAND_POOL_LEFT	db	2 dup (?)
; REGISTER_SYMBOLS: the symbol of each register, in the order of REGISTER_NAMES (FIND_KEYWORDS fills
; them in)
REGISTER_SYMBOLS	db	2 dup (?)
REG_CL	db	2 dup (?)
REG_DL	db	2 dup (?)
REG_BL	db	2 dup (?)
REG_AH	db	2 dup (?)
REG_CH	db	2 dup (?)
REG_DH	db	2 dup (?)
REG_BH	db	2 dup (?)
REG_EAX	db	2 dup (?)
REG_ECX	db	4 dup (?)
REG_EBX	db	4 dup (?)
REG_EBP	db	22h dup (?)
REG_AX	db	2 dup (?)
REG_CX	db	2 dup (?)
REG_DX	db	2 dup (?)
REG_BX	db	2 dup (?)
REG_SP	db	2 dup (?)
REG_BP	db	2 dup (?)
REG_SI	db	2 dup (?)
REG_DI	db	2 dup (?)
REG_ES	db	2 dup (?)
REG_CS	db	2 dup (?)
REG_SS	db	2 dup (?)
REG_DS	db	6 dup (?)
; SEGMENT_SYMBOLS: the segment registers again, in the order of their use as an override: DS, SS,
; ES, CS, FS, GS
SEGMENT_SYMBOLS	db	0Ch dup (?)
EMU_FIWRQQ	db	2 dup (?)
EMU_FIDRQQ	db	18h dup (?)
SYMBOL_ADD	db	2 dup (?)
SYMBOL_SUB	db	2 dup (?)
SYMBOL_CMP	db	2 dup (?)
SYMBOL_MOV	db	2 dup (?)
SYMBOL_JMP	db	2 dup (?)
SYMBOL_CALL	db	2 dup (?)
SYMBOL_PUSH	db	2 dup (?)
SYMBOL_POP	db	2 dup (?)
; SYMBOLS_CLEARED: Thirteen words that REGISTERS_INIT clears; nothing else is known to use them.
SYMBOLS_CLEARED	db	1Eh dup (?)
V_721C	db	2 dup (?)
V_721E	db	2 dup (?)
V_7220	db	2 dup (?)
V_7222	db	1 dup (?)
V_7223	db	1 dup (?)
V_7224	db	6 dup (?)
V_722A	db	2 dup (?)
V_722C	db	1 dup (?)
V_722D	db	1 dup (?)
V_722E	db	1 dup (?)
V_722F	db	1 dup (?)
V_7230	db	2 dup (?)
V_7232	db	2 dup (?)
V_7234	db	1 dup (?)
V_7235	db	1 dup (?)
V_7236	db	2 dup (?)
DATA_NAME_SYMBOL	db	2 dup (?)
INIT_STRUC_TYPE	db	2 dup (?)
DATA_ITEM_COUNT	db	2 dup (?)
V_723E	db	2 dup (?)
; DUP_REPEAT_COUNT: Repeat count before DUP, reused as the start location of a structure instance.
DUP_REPEAT_COUNT	db	2 dup (?)
V_7242	db	2 dup (?)
INIT_TOKEN_POS	db	2 dup (?)
INIT_MEMBER_COUNT	db	2 dup (?)
INIT_VALUE_LEFT	db	2 dup (?)
INIT_MEMBER_SIZE	db	2 dup (?)
V_724C	db	2 dup (?)
DATA_TYPE_SYMBOL	label	byte
; DATA_DEBUG_TYPE_INDEX: Debug type index already known for structure data, zero when
; DATA_DEBUG_TYPE must compute it.
DATA_DEBUG_TYPE_INDEX	db	2 dup (?)
DATA_VALUE_HANDLER	db	2 dup (?)
DATA_FIRST_TOKEN_HANDLER	db	2 dup (?)
DATA_UNINIT_HANDLER	db	2 dup (?)
V_7256	db	2 dup (?)
; DATA_TYPE_CODE: Type code of the data being defined, the DB to DT size code with bit 20h set.
DATA_TYPE_CODE	db	3 dup (?)
; DATA_VALUE_KIND: Pointer kind of the current data value, the index into DATA_ITEM_DEBUG_TYPE's
; table at DATA_VALUE_HANDLERS.
DATA_VALUE_KIND	db	3 dup (?)
; ENCODER_CODE: Code word the instruction keyword passes in AX, saved by the encoder for its body
; routine.
ENCODER_CODE	db	2 dup (?)
; STATEMENT_NAME_SYMBOL: Symbol of the name a statement defines, such as a text macro or a
; simplified segment.
STATEMENT_NAME_SYMBOL	db	2 dup (?)
MACRO_BLOCK	db	2 dup (?)
EQU_START_POS	db	2 dup (?)
V_7266	db	2 dup (?)
V_7268	db	2 dup (?)
V_726A	db	1 dup (?)
V_726B	db	1 dup (?)
V_726C	db	1 dup (?)
WORDSIZE_TEXT	db	1 dup (?)
MODEL_TEXT	db	2 dup (?)
ITEM_NAME_SYMBOL	db	2 dup (?)
ITEM_NAME_TOKEN	db	2 dup (?)
; ITEM_TYPE_SYMBOL: Symbol of the type given to the current item, checked for an illegal forward
; reference.
ITEM_TYPE_SYMBOL	db	2 dup (?)
ITEM_TYPE_STRUC	db	2 dup (?)
V_7278	db	1 dup (?)
; ITEM_PTR_KIND: Pointer kind of the current item's type, the index into the table at
; FRAME_ITEM_HANDLERS.
ITEM_PTR_KIND	db	3 dup (?)
ITEM_COUNT	db	2 dup (?)
V_727E	db	2 dup (?)
ITEM_BRACKET_COUNT	db	4 dup (?)
; ITEM_COUNT_GIVEN: Set when the item had an explicit count, so a byte argument is not widened to a
; word.
ITEM_COUNT_GIVEN	db	1 dup (?)
COMM_DISTANCE	db	1 dup (?)
ITEM_TYPE_CODE	db	2 dup (?)
PARSED_LANGUAGE	db	1 dup (?)
; PARSED_PROLOG_TYPE: Prolog type parsed before a name, NORMAL, WINDOWS, ODDNEAR or ODDFAR.
PARSED_PROLOG_TYPE	db	3 dup (?)
ARG_FRAME_START	db	2 dup (?)
FRAME_OFFSET	db	2 dup (?)
V_7290	db	2 dup (?)
STRUC_KIND	db	2 dup (?)
SEGMENT_CLASS_NAME	db	2 dup (?)
; SEGMENT_FRAME_ACCESS: The frame of a SEGMENT AT, the enclosing segment for VIRTUAL, or else the
; access type (low 2 bits, READONLY . READWRITE) with bit 2 (set by those attributes, by USE32 and
; by a 32-bit simplified segment), of the segment being opened.
SEGMENT_FRAME_ACCESS	db	2 dup (?)
SEGMENT_USE_GIVEN	db	1 dup (?)
; SEGMENT_ATTR_FLAGS: Alignment (bits 5-7), combine type (bits 2-4), VIRTUAL (bit 1) and USE32 (bit
; 0) of the segment being opened.
SEGMENT_ATTR_FLAGS	db	1 dup (?)
MACRO_NESTING	db	2 dup (?)
MACRO_LINE_START	db	2 dup (?)
MACRO_LINE_TOKEN_POS	db	2 dup (?)
RECORD_WIDTH	db	2 dup (?)
RECORD_FIELD_NAME	db	2 dup (?)
RECORD_FIELD_BIT_POS	db	2 dup (?)
RECORD_FIELD_WIDTH	db	2 dup (?)
RECORD_FIELD_VALUE	db	4 dup (?)
TEXT_STRING_BASE	db	2 dup (?)
TEXT_STRING_POS	db	2 dup (?)
TEXT_STRING_LENGTH	db	2 dup (?)
; LISTING_CONTROL_STACK: Stack of 16 saved listing control words for %PUSHLCTL and %POPLCTL.
LISTING_CONTROL_STACK	db	20h dup (?)
V_72D2	db	2 dup (?)
V_72D4	db	2 dup (?)
V_72D6	db	2 dup (?)
V_72D8	db	2 dup (?)
V_72DA	db	1 dup (?)
V_72DB	db	2 dup (?)
V_72DD	db	3 dup (?)
V_72E0	db	2 dup (?)
V_72E2	db	2 dup (?)
V_72E4	db	2 dup (?)
V_72E6	db	2 dup (?)
V_72E8	db	2 dup (?)
V_72EA	db	2 dup (?)
V_72EC	db	2 dup (?)
V_72EE	db	2 dup (?)
V_72F0	db	2 dup (?)
V_72F2	db	2 dup (?)
V_72F4	db	2 dup (?)
V_72F6	db	2 dup (?)
V_72F8	db	2 dup (?)
V_72FA	db	2 dup (?)
V_72FC	db	2 dup (?)
V_72FE	db	2 dup (?)
V_7300	db	2 dup (?)
V_7302	db	2 dup (?)
; BANNER_STRING_PTR: Pointer to the Turbo Assembler version string for the listing header and object
; file.
BANNER_STRING_PTR	db	2 dup (?)
V_7306	db	2 dup (?)
; STATEMENT_NAME_POS: Token position of the statement's first name, used to decorate a procedure
; name.
STATEMENT_NAME_POS	db	2 dup (?)
STATEMENT_RESTART_POS	db	2 dup (?)
IDEAL_FIRST_KEYWORD	db	2 dup (?)
; MASM_KEYWORD_LIMIT: Twice the number of keywords that may start a MASM statement before a name.
MASM_KEYWORD_LIMIT	db	2 dup (?)
; Table of keyword symbols that may follow a name: NAMED_SLOTS or, in the other mode, KW_COLON.
NAMED_KEYWORD_TABLE	db	2 dup (?)
NAMED_KEYWORD_COUNT	db	2 dup (?)
SYM_LT	db	2 dup (?)
SYM_GT	db	2 dup (?)
V_7318	db	2 dup (?)
V_731A	db	2 dup (?)
SYM_QUESTION	db	2 dup (?)
SYM_LOCAL	db	2 dup (?)
SYM_RETURNS	db	2 dup (?)
V_7322	db	2 dup (?)
SYM_AT_AT	db	2 dup (?)
SYM_AT_B	db	2 dup (?)
SYM_AT_F	db	2 dup (?)
V_732A	db	2 dup (?)
V_732C	db	2 dup (?)
V_732E	db	2 dup (?)
SYM_FILENAME	db	2 dup (?)
V_7332	db	2 dup (?)
SYM_CPU	db	2 dup (?)
V_7336	db	2 dup (?)
V_7338	db	2 dup (?)
SYM_CURSEG	db	2 dup (?)
SYM_CODE	db	2 dup (?)
SYM_DATA	db	2 dup (?)
SYM_FARDATA	db	2 dup (?)
SYM_FARDATA_UNINIT	db	2 dup (?)
V_7344	db	2 dup (?)
V_7346	db	2 dup (?)
V_7348	db	2 dup (?)
V_734A	db	2 dup (?)
V_734C	db	2 dup (?)
V_734E	db	2 dup (?)
V_7350	db	2 dup (?)
V_7352	db	2 dup (?)
V_7354	db	2 dup (?)
V_7356	db	2 dup (?)
V_7358	db	2 dup (?)
V_735A	db	2 dup (?)
V_735C	db	2 dup (?)
V_735E	db	2 dup (?)
V_7360	db	2 dup (?)
V_7362	db	2 dup (?)
SYM_CODE_CLASS	db	2 dup (?)
SYM_DATA_CLASS	db	2 dup (?)
SYM_CONST	db	2 dup (?)
SYM_BSS_CLASS	db	2 dup (?)
SYM_STACK	db	2 dup (?)
SYM_FAR_DATA	db	2 dup (?)
SYM_FAR_BSS	db	2 dup (?)
SYM_TEXT_SEGMENT	db	2 dup (?)
SYM_DATA_SEGMENT	db	2 dup (?)
SYM_BSS_SEGMENT	db	2 dup (?)
V_7378	db	2 dup (?)
; SEGMENT_ATTR_SLOTS: The 19 keywords of a SEGMENT statement, in SEGMENT_ATTR_HANDLERS' order.
SEGMENT_ATTR_SLOTS	db	2 dup (?)
V_737C	db	2 dup (?)
V_737E	db	22h dup (?)
END_NAME	label	byte
QDEBUG_SLOTS	db	20h dup (?)
V_73C0	db	10h dup (?)
WARNING_SLOTS	db	20h dup (?)
LANGUAGE_SLOTS	db	10h dup (?)
PROLOG_SLOTS	db	8 dup (?)
V_7408	db	1Ch dup (?)
SYM_MACRO	db	2 dup (?)
V_7426	db	2 dup (?)
V_7428	db	2 dup (?)
SYM_IRPC	db	4 dup (?)
V_742E	db	0Ah dup (?)
; NAMED_SLOTS: The keywords that can follow a name, from SIZESTR, CATSTR, SUBSTR and INSTR on.
NAMED_SLOTS	db	0Ch dup (?)
KW_COLON	db	2 dup (?)
KW_EQUALS	db	2 dup (?)
KW_DB	db	2 dup (?)
KW_DW	db	2 dup (?)
KW_DD	db	22h dup (?)
KW_RBRACKET	db	2 dup (?)
KW_DUP	db	2 dup (?)
KW_DOT	db	2 dup (?)
V_7474	db	2 dup (?)
KW_RPAREN	db	2 dup (?)
KW_COMMA	label	byte
KW_ABS	db	2 dup (?)
KW_DOLLAR	db	2 dup (?)
V_747C	db	2 dup (?)
KW_USES	db	2 dup (?)
KW_ST	db	2 dup (?)
KW_NOTHING	db	2 dup (?)
KW_PTR	db	2 dup (?)
; TYPE_SLOTS: The 14 type words, from UNKNOWN and BYTE on (KW_NEAR to KW_CODEPTR are the last ones).
TYPE_SLOTS	db	12h dup (?)
V_7498	db	2 dup (?)
V_749A	db	2 dup (?)
KW_PROC	db	2 dup (?)
KW_DATAPTR	db	2 dup (?)
KW_CODEPTR	db	2 dup (?)
KW_DOT_TYPE	db	2 dup (?)
KW_SHORT	db	2 dup (?)
KW_SMALL	db	2 dup (?)
KW_LARGE	db	2 dup (?)
KW_SYMTYPE	db	2 dup (?)
KW_OR	db	2 dup (?)
KW_XOR	db	2 dup (?)
KW_AND	db	2 dup (?)
KW_NOT	db	2 dup (?)
RELATION_SLOTS	db	0Ch dup (?)
KW_PLUS	db	2 dup (?)
KW_MINUS	db	2 dup (?)
MULTIPLY_SLOTS	db	0Ah dup (?)
KW_TYPE	db	2 dup (?)
KW_HIGH	db	2 dup (?)
KW_LOW	db	2 dup (?)
KW_OFFSET	db	6 dup (?)
KW_LBRACKET	db	2 dup (?)
KW_LPAREN	db	0Ah dup (?)
HASH_TABLE_SIZE	db	2 dup (?)
; TASM_VERSION: Version word 0205h passed to ASSEMBLE_INIT, low byte the minor number for ??version.
TASM_VERSION	db	2 dup (?)
MODULE_NAME_PTR	db	2 dup (?)
SOURCE_FILE_NAME_PTR	db	2 dup (?)
OBJ_FILE_NAME_PTR	db	2 dup (?)
BSS	ends

STK	segment byte stack 'STACK'
LIST_FILE_NAME_PTR	db	2 dup (?)
XREF_FILE_NAME_PTR	db	2 dup (?)
; INIT_MEMORY_FLAGS: Start-up flags for ASSEMBLE_INIT: bit 0 no listing for this or any later file,
; bit 1 this is the last source file; each frees areas of LISTING_DATA_AREA.
INIT_MEMORY_FLAGS	db	1 dup (?)
; LISTING_FILE_OPEN: Set while a listing or cross reference file is open so a fatal error closes it.
LISTING_FILE_OPEN	db	1 dup (?)
OBJ_FILE_OPEN	db	1 dup (?)
OBJ_FILE_WRITTEN	db	3F9h dup (?)
STK	ends

	end
