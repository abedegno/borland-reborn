	.286
	locals
	include	DGROUP.INC
; The DGROUP names this module uses (link-time addresses from M7; see DGROUP.INC).
	extrn	ADDR_REG_CODES:abs, ADDR_RM_CODES:abs, ADD_SP_TEXT:abs, ADD_SP_VALUE:abs, ALIGN_CHECK_HANDLERS:abs, ANON_LABEL_COUNTER:abs
	extrn	ANOTHER_PASS_NEEDED:abs, ARG_FRAME_START:abs, BANNER_STRING_PTR:abs, CALLPROC_NAME:abs, CALL_TEXT:abs, CODESIZE_TEXT:abs
	extrn	COMM_DISTANCE:abs, COND_DEPTH:abs, COND_FALSE_LEVEL:abs, COND_TRUE_LEVEL:abs, CPU_EQU_VALUE_TEXT:abs, CURRENT_DATA_LIST:abs
	extrn	CURRENT_PROC:abs, CURRENT_SEGMENT:abs, CURRENT_STRUCTURE:abs, DATASIZE_TEXT:abs, DATA_DEBUG_TYPE_INDEX:abs, DATA_FIRST_TOKEN_HANDLER:abs
	extrn	DATA_ITEM_COUNT:abs, DATA_ITEM_HANDLERS:abs, DATA_NAME_SYMBOL:abs, DATA_PTR_TARGET:abs, DATA_PTR_TARGET_CODE:abs, DATA_RESERVE_HANDLERS:abs
	extrn	DATA_TYPE_CODE:abs, DATA_TYPE_SYMBOL:abs, DATA_UNINIT_HANDLER:abs, DATA_VALUE_HANDLER:abs, DATA_VALUE_HANDLERS:abs, DATA_VALUE_KIND:abs
	extrn	DATE_EQU_FIELD2:abs, DATE_EQU_FIELD3:abs, DATE_EQU_SEPARATOR1:abs, DATE_EQU_SEPARATOR2:abs, DATE_EQU_TEXT:abs, DATE_TEXT:abs
	extrn	DEFAULT_SEGMENT_REG:abs, DEST_WRITTEN_FLAG:abs, DIVIDE_OVERFLOW_FLAG:abs, DOT_TYPE_NAME:abs, DUP_REPEAT_COUNT:abs, DUP_STACK:abs
	extrn	EMITTED_BYTES:abs, EMITTED_COUNT:abs, ENCODER_CODE:abs, END_NAME:abs, END_SEEN:abs, EPILOG_HANDLERS:abs
	extrn	EPILOG_LOCALS_LINES:abs, EPILOG_RET_VALUE:abs, EPILOG_WINDOWS_LINES:abs, EQU_START_POS:abs, ERRORS_HELD_OFF:abs, EXPR_STACK_LIMIT:abs
	extrn	FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs, FILENAME_EQU_NAME:abs, FILENAME_EQU_TEXT:abs, FIRST_KEYWORD_SYMBOL:abs, FIRST_REGISTER_SYMBOL:abs
	extrn	FIRST_TYPE_SYMBOL:abs, FIXUP_LOCATION_TYPES:abs, FLOAT_POWERS:abs, FPU_SEG_FIXUPS_1:abs, FPU_SEG_FIXUPS_2:abs, FRAME_ITEM_HANDLERS:abs
	extrn	FRAME_OFFSET:abs, HASH_TABLE_SIZE:abs, IDEAL_FIRST_KEYWORD:abs, INIT_DATA_AREAS:abs, INIT_MEMBER_COUNT:abs, INIT_MEMBER_SIZE:abs
	extrn	INIT_MEMORY_FLAGS:abs, INIT_STRUC_TYPE:abs, INIT_TOKEN_POS:abs, INIT_VALUE_HANDLERS:abs, INIT_VALUE_LEFT:abs, ITEM_BRACKET_COUNT:abs
	extrn	ITEM_COUNT:abs, ITEM_COUNT_GIVEN:abs, ITEM_NAME_SYMBOL:abs, ITEM_NAME_TOKEN:abs, ITEM_PTR_KIND:abs, ITEM_PTR_TARGET_STRUC:abs
	extrn	ITEM_PTR_TARGET_TYPE:abs, ITEM_TYPE_CODE:abs, ITEM_TYPE_STRUC:abs, ITEM_TYPE_SYMBOL:abs, KEPT_OPERAND_LEFT:abs, KEPT_OPERAND_NEXT:abs
	extrn	KW_ABS:abs, KW_AND:abs, KW_CODEPTR:abs, KW_COLON:abs, KW_COMMA:abs, KW_DATAPTR:abs
	extrn	KW_DOLLAR:abs, KW_DOT:abs, KW_DOT_TYPE:abs, KW_DUP:abs, KW_EQUALS:abs, KW_FAR:abs
	extrn	KW_HIGH:abs, KW_LARGE:abs, KW_LBRACKET:abs, KW_LOW:abs, KW_LPAREN:abs, KW_MINUS:abs
	extrn	KW_NEAR:abs, KW_NOT:abs, KW_NOTHING:abs, KW_OFFSET:abs, KW_OR:abs, KW_PLUS:abs
	extrn	KW_PROC:abs, KW_PTR:abs, KW_RBRACKET:abs, KW_RPAREN:abs, KW_SHORT:abs, KW_SMALL:abs
	extrn	KW_ST:abs, KW_SYMTYPE:abs, KW_TYPE:abs, KW_USES:abs, KW_XOR:abs, LANGUAGE_CODES:abs
	extrn	LEFT_OPERAND:abs, LINE_BUFFER:abs, LINE_SOURCE:abs, LINE_START_ANON_LABEL:abs, LINE_START_LOCATION:abs, LINE_STATUS_FLAGS:abs
	extrn	LISTCTL_DEPTH:abs, LISTING_CONTROL_STACK:abs, LISTING_FILE_OPEN:abs, LISTING_FLAGS:abs, LIST_FILE_NAME_PTR:abs, LIST_FIXUP_MARK:abs
	extrn	LIST_ITEM_ROUTINE:abs, LOCAL_PREFIX:abs, LOCAL_SCOPE_PROC:abs, LOCATION_CHANGED:abs, LOCATION_COUNTER:abs, LOCATION_LISTED:abs
	extrn	MACRO_BLOCK:abs, MACRO_KEYWORDS:abs, MACRO_LINE_START:abs, MACRO_LINE_TOKEN_POS:abs, MACRO_NESTING:abs, MAIN_SOURCE_HANDLE:abs
	extrn	MASM_KEYWORD_LIMIT:abs, MEMBER_CHAIN_HANDLERS:abs, MIDDLE_OPERAND:abs, MODEL_AND_LANGUAGE:abs, MODEL_PROLOG_TYPE:abs, MODEL_STACKOPT_HANDLERS:abs
	extrn	MODEL_TEXT:abs, MODEL_WORD_HANDLERS:abs, MODE_FLAGS:abs, MODULE_NAME_PTR:abs, MOV_SPECIAL_OPCODES:abs, MUL_OP_HANDLERS:abs
	extrn	NAMED_HANDLER_BASE:abs, NAMED_KEYWORDS:abs, NAMED_KEYWORD_COUNT:abs, NAMED_KEYWORD_TABLE:abs, NAMED_STATEMENT_TABLE:abs, NUMBER_BUFFER:abs
	extrn	NUMBER_NEGATIVE:abs, OBJ_FILE_NAME_PTR:abs, OBJ_FILE_OPEN:abs, OBJ_FILE_WRITTEN:abs, OLD_DIVIDE_VECTOR:abs, OPERAND_BLOCK_LIST:abs
	extrn	OPERAND_POOL_LEFT:abs, OPERAND_POOL_NEXT:abs, OPERAND_TEXT_HANDLERS:abs, OPTION_FLAGS:abs, PARSED_LANGUAGE:abs, PARSED_PROLOG_TYPE:abs
	extrn	PASSES_LEFT:abs, PASS_BLOCK_NEXT:abs, PASS_BLOCK_PARAS_LEFT:abs, PASS_EXPECTED_LOCATION:abs, PASS_FLAGS:abs, PASS_LAST_STATE_ENTRY:abs
	extrn	PASS_LINE_ROUTINE:abs, PASS_LIST_HEAD:abs, PASS_STATE_LINE:abs, PASS_STOP_ROUTINE:abs, PASS_TAIL_LINK:abs, PREFIX_EMITTED:abs
	extrn	PROCBEGIN_NAME:abs, PROCEND_NAME:abs, PROC_ARG_SIZE:abs, PROC_LANGUAGE_FLAGS:abs, PROC_LOCAL_SIZE:abs, PROC_STACK:abs
	extrn	PROLOG_ENTERW_VALUE:abs, PROLOG_FRAME_LINES:abs, PROLOG_HANDLERS:abs, PROLOG_INC_BP_LINES:abs, PROLOG_SUB_SP_VALUE:abs, PROLOG_WINDOWS_LINES:abs
	extrn	PUSH_TEXT:abs, QDEBUG_HANDLERS:abs, QDEBUG_MODULE_SET:abs, RADIX_AND_STACK_FLAGS:abs, RECORD_FIELD_BIT_POS:abs, RECORD_FIELD_NAME:abs
	extrn	RECORD_FIELD_VALUE:abs, RECORD_FIELD_WIDTH:abs, RECORD_WIDTH:abs, REGISTER_NAMES:abs, REGISTER_SYMBOLS:abs, RELATIONAL_OP_HANDLERS:abs
	extrn	REPT_COUNT:abs, RIGHT_OPERAND:abs, SCOPE_START_LINE:abs, SCOPE_START_SOURCE:abs, SEGMENT_ATTR_FLAGS:abs, SEGMENT_ATTR_HANDLERS:abs
	extrn	SEGMENT_CLASS_NAME:abs, SEGMENT_FRAME_ACCESS:abs, SEGMENT_PREFIXES:abs, SEGMENT_STACK:abs, SEGMENT_USE_GIVEN:abs, SEGREG_AND_FPU_NAMES:abs
	extrn	SIMPLIFIED_SEG_DEPTH:abs, SIZE_CODES_BY_TYPE:abs, SIZE_CODES_SPECIAL:abs, SOURCE_FILE_NAME_PTR:abs, SOURCE_LINE_NUMBER:abs, STARTUP_DS_LINES:abs
	extrn	STARTUP_LABEL_LINES:abs, STARTUP_NAME:abs, STARTUP_SEEN:abs, STARTUP_SS_286_LINES:abs, STARTUP_SS_LINES:abs, STARTUP_TINY_LINES:abs
	extrn	START_LIST_FLAGS:abs, START_PROCESSOR_FLAGS:abs, START_WARNING_FLAGS:abs, STATEMENT_DISPATCHER:abs, STATEMENT_HANDLER_TABLE:abs, STATEMENT_KEYWORDS:abs
	extrn	STATEMENT_NAME_POS:abs, STATEMENT_NAME_SYMBOL:abs, STATEMENT_RESTART_POS:abs, STRUCTURE_STACK:abs, STRUC_IS_UNION:abs, STRUC_KIND:abs
	extrn	STRUC_MAX_MEMBER_SIZE:abs, SYMBOL_POP:abs, SYM_AT_AT:abs, SYM_AT_B:abs, SYM_AT_F:abs, SYM_BSS_CLASS:abs
	extrn	SYM_BSS_SEGMENT:abs, SYM_CODE:abs, SYM_CODESIZE:abs, SYM_CODE_CLASS:abs, SYM_CONST:abs, SYM_CPU:abs
	extrn	SYM_CURSEG:abs, SYM_DATA:abs, SYM_DATASIZE:abs, SYM_DATA_CLASS:abs, SYM_DATA_SEGMENT:abs, SYM_DGROUP:abs
	extrn	SYM_ENDM:abs, SYM_FARDATA:abs, SYM_FARDATA_UNINIT:abs, SYM_FAR_BSS:abs, SYM_FAR_DATA:abs, SYM_FILENAME:abs
	extrn	SYM_GT:abs, SYM_IRP:abs, SYM_IRPC:abs, SYM_LOCAL:abs, SYM_LT:abs, SYM_MACRO:abs
	extrn	SYM_MODEL:abs, SYM_PERCENT:abs, SYM_QUESTION:abs, SYM_REPT:abs, SYM_RETURNS:abs, SYM_STACK:abs
	extrn	SYM_TEXT_SEGMENT:abs, SYM_WORDSIZE:abs, TASM_VERSION:abs, TERM_KIND_HANDLERS:abs, TERM_OP_HANDLERS:abs, TEXT_STRING_BASE:abs
	extrn	TEXT_STRING_LENGTH:abs, TEXT_STRING_POS:abs, TIME_EQU_HOURS:abs, TIME_EQU_MINUTES:abs, TIME_EQU_SECONDS:abs, TIME_EQU_SEPARATOR1:abs
	extrn	TIME_EQU_SEPARATOR2:abs, TIME_EQU_TEXT:abs, TITLE_LENGTH:abs, TRIAL_PARSE_ACTIVE:abs, TRIAL_PARSE_SP:abs, TXT_DEC_BP:abs
	extrn	TXT_MOV_SP_BP:abs, TXT_ORG_100H:abs, TXT_POP_BP:abs, TYPE_NAMES:abs, TYPE_NAME_VALUES:abs, TYPE_PREFIX_HANDLERS:abs
	extrn	UNARY_OP_HANDLERS:abs, UNION_START_LOCATION:abs, USED_386:abs, USES_COUNT:abs, USES_REGISTERS:abs, VERSION_EQU_MAJOR:abs
	extrn	VERSION_EQU_MINOR:abs, VERSION_EQU_TEXT:abs, WARNING_CLASS_BITS:abs, WARNING_FLAGS:abs, WORDSIZE_TEXT:abs, XREF_FILE_NAME_PTR:abs
	extrn	NEXT_TOKEN:near
	extrn	NEXT_TOKEN_1:near
CODE0	segment byte public 'CODE'
CODE0	ends
DATA	segment byte public 'DATA'
DATA	ends
BSS	segment byte public 'BSS'
BSS	ends
DGROUP	group	DATA,BSS
	public	CHECK_OPEN_BLOCKS
	public	NOTE_STRUC_DEBUG_NAME
	public	XREF_NOTE_USE
	public	NOTE_DEPENDENCY
	public	MUL_CHECKED
	public	MUL_32_RESULT
	public	RESET_OPERANDS
	public	CS_ASSUMED_SEGMENT
	public	WRITE_OPERAND_TEXT
	public	NEW_OPERAND
	public	SAME_VALUE
	public	STORE_VALUE_INDIRECT
	public	VALUE_SYMBOL
	public	CLEAR_VALUE_SYMBOL
	public	STORE_VALUE
	public	LOAD_VALUE
	public	REGISTER_INDEX
	public	PUBLIC_SYMBOL_ITEM
	public	PUBLICDLL_SYMBOL_ITEM
	public	REFERENCED_SYMBOL_ITEM
	public	OPERAND_VALUE
	public	PARSE_OPERAND
	public	ASSEMBLE_INIT
	public	ASSEMBLE_DONE
	public	RECLAIM_MEMORY
	public	ASSEMBLE
	public	ADD_INCLUDE_PATH_DX
	public	ASSEMBLE_LINE
	public	FREE_ALL_POOLS
	public	SELECT_DISPATCHER
	public	ALIGN_CHECK_BYTE
	public	ALIGN_CHECK_DWORD
	public	ALIGN_CHECK_NONE
	public	ALIGN_CHECK_WORD
	public	CONTINUE_MEMBER_WALK
	public	DATA_DEBUG_FAR32_PTR
	public	DATA_DEBUG_FAR_PTR
	public	DATA_DEBUG_NEAR32_PTR
	public	DATA_DEBUG_NEAR_PTR
	public	DATA_DEBUG_TYPE
	public	DATA_ITEM_DB
	public	DATA_ITEM_DD
	public	DATA_ITEM_DF
	public	DATA_ITEM_DQ
	public	DATA_ITEM_DT
	public	DATA_ITEM_DW
	public	DIR_ALIGN
	public	DIR_ARG
	public	DIR_ASSUME
	public	DIR_CODESEG
	public	DIR_COMM
	public	DIR_COMMENT
	public	DIR_CONST
	public	DIR_DATASEG
	public	DIR_DB
	public	DIR_DD
	public	DIR_DISPLAY
	public	DIR_DOSSEG
	public	DIR_DOT_ALPHA
	public	DIR_DOT_SEQ
	public	DIR_DOT_TFCOND
	public	DIR_DOT_XALL
	public	DIR_DP
	public	DIR_DQ
	public	DIR_DT
	public	DIR_DW
	public	DIR_ELSE
	public	DIR_ELSEIF
	public	DIR_ELSEIF1
	public	DIR_ELSEIF2
	public	DIR_ELSEIFB
	public	DIR_ELSEIFDEF
	public	DIR_ELSEIFDIF
	public	DIR_ELSEIFDIFI
	public	DIR_ELSEIFE
	public	DIR_ELSEIFIDN
	public	DIR_ELSEIFIDNI
	public	DIR_ELSEIFNB
	public	DIR_ELSEIFNDEF
	public	DIR_EMUL
	public	DIR_END
	public	DIR_ENDIF
	public	DIR_ENDM
	public	DIR_ENDP
	public	DIR_ENDS
	public	DIR_ERR
	public	DIR_ERRIF
	public	DIR_ERRIF1
	public	DIR_ERRIF2
	public	DIR_ERRIFB
	public	DIR_ERRIFDEF
	public	DIR_ERRIFDIF
	public	DIR_ERRIFDIFI
	public	DIR_ERRIFE
	public	DIR_ERRIFIDN
	public	DIR_ERRIFIDNI
	public	DIR_ERRIFNB
	public	DIR_ERRIFNDEF
	public	DIR_EVEN
	public	DIR_EVENDATA
	public	DIR_EXITM
	public	DIR_EXTRN
	public	DIR_FARDATA
	public	DIR_GLOBAL
	public	DIR_GROUP
	public	DIR_IDEAL
	public	DIR_IF
	public	DIR_IF1
	public	DIR_IF2
	public	DIR_IFB
	public	DIR_IFDEF
	public	DIR_IFDIF
	public	DIR_IFDIFI
	public	DIR_IFE
	public	DIR_IFIDN
	public	DIR_IFIDNI
	public	DIR_IFNB
	public	DIR_IFNDEF
	public	DIR_INCLUDE
	public	DIR_INCLUDELIB
	public	DIR_IRP
	public	DIR_IRPC
	public	DIR_JUMPS
	public	DIR_LABEL
	public	DIR_LOCAL
	public	DIR_LOCALS
	public	DIR_MACRO
	public	DIR_MASM
	public	DIR_MASM51
	public	DIR_MODEL
	public	DIR_MULTERRS
	public	DIR_NAME
	public	DIR_NOEMUL
	public	DIR_NOJUMPS
	public	DIR_NOLOCALS
	public	DIR_NOMASM51
	public	DIR_NOMULTERRS
	public	DIR_NOSMART
	public	DIR_NOWARN
	public	DIR_ORG
	public	DIR_P186
	public	DIR_P286
	public	DIR_P286N
	public	DIR_P287
	public	DIR_P386
	public	DIR_P386N
	public	DIR_P387
	public	DIR_P486
	public	DIR_P486N
	public	DIR_P8086
	public	DIR_P8087
	public	DIR_PAGE
	public	DIR_PCT
	public	DIR_PCT_BIN
	public	DIR_PCT_CONDS
	public	DIR_PCT_CREF
	public	DIR_PCT_CREFALL
	public	DIR_PCT_CREFREF
	public	DIR_PCT_CREFUREF
	public	DIR_PCT_CTLS
	public	DIR_PCT_DEPTH
	public	DIR_PCT_INCL
	public	DIR_PCT_LINUM
	public	DIR_PCT_LIST
	public	DIR_PCT_MACS
	public	DIR_PCT_NEWPAGE
	public	DIR_PCT_NOCONDS
	public	DIR_PCT_NOCREF
	public	DIR_PCT_NOCTLS
	public	DIR_PCT_NOINCL
	public	DIR_PCT_NOLIST
	public	DIR_PCT_NOMACS
	public	DIR_PCT_NOSYMS
	public	DIR_PCT_NOTOC
	public	DIR_PCT_NOTRUNC
	public	DIR_PCT_OUT
	public	DIR_PCT_PAGESIZE
	public	DIR_PCT_PCNT
	public	DIR_PCT_POPLCTL
	public	DIR_PCT_PUSHLCTL
	public	DIR_PCT_SUBTTL
	public	DIR_PCT_SYMS
	public	DIR_PCT_TABSIZE
	public	DIR_PCT_TEXT
	public	DIR_PCT_TITLE
	public	DIR_PCT_TOC
	public	DIR_PCT_TRUNC
	public	DIR_PNO87
	public	DIR_PROC
	public	DIR_PUBLIC
	public	DIR_PUBLICDLL
	public	DIR_PURGE
	public	DIR_QDEBUG
	public	DIR_QUIRKS
	public	DIR_RADIX
	public	DIR_RECORD
	public	DIR_REPT
	public	DIR_SEGMENT
	public	DIR_SMART
	public	DIR_STACK
	public	DIR_STARTUPCODE
	public	DIR_STRUC
	public	DIR_SUBTTL
	public	DIR_TITLE
	public	DIR_UDATASEG
	public	DIR_UFARDATA
	public	DIR_UNION
	public	DIR_USES
	public	DIR_WARN
	public	EMIT_DUP_DEFAULTS
	public	EMIT_STRUC_MEMBER
	public	EMIT_UNION_MEMBER
	public	ENDS_STATEMENT
	public	EPILOG_NORMAL
	public	EPILOG_ODDFAR
	public	EPILOG_ODDNEAR
	public	EPILOG_WINDOWS
	public	ERROR_STRUCT_OVERRIDE
	public	INIT_ADDRESS
	public	INIT_ADDRESS_VALUE
	public	INIT_COPY_VALUE
	public	INIT_DATA_VALUE
	public	INIT_RESERVED
	public	INIT_DUP_BLOCK
	public	INIT_DUP_VALUE
	public	INIT_UNION_DEFAULT
	public	INS_AAA
	public	INS_AAD
	public	INS_AAM
	public	INS_AAS
	public	INS_ADC
	public	INS_ADD
	public	INS_AND
	public	INS_ARPL
	public	INS_BOUND
	public	INS_BSF
	public	INS_BSR
	public	INS_BSWAP
	public	INS_BT
	public	INS_BTC
	public	INS_BTR
	public	INS_BTS
	public	INS_CALL
	public	INS_CBW
	public	INS_CDQ
	public	INS_CLC
	public	INS_CLD
	public	INS_CLI
	public	INS_CLTS
	public	INS_CMC
	public	INS_CMP
	public	INS_CMPS
	public	INS_CMPSB
	public	INS_CMPSD
	public	INS_CMPSW
	public	INS_CMPXCHG
	public	INS_CWD
	public	INS_CWDE
	public	INS_DAA
	public	INS_DAS
	public	INS_DEC
	public	INS_DIV
	public	INS_ENTER
	public	INS_ENTERD
	public	INS_ENTERW
	public	INS_ESC
	public	INS_F2XM1
	public	INS_FABS
	public	INS_FADD
	public	INS_FADDP
	public	INS_FBLD
	public	INS_FBSTP
	public	INS_FCHS
	public	INS_FCLEX
	public	INS_FCOM
	public	INS_FCOMP
	public	INS_FCOMPP
	public	INS_FCOS
	public	INS_FDECSTP
	public	INS_FDISI
	public	INS_FDIV
	public	INS_FDIVP
	public	INS_FDIVR
	public	INS_FDIVRP
	public	INS_FENI
	public	INS_FFREE
	public	INS_FIADD
	public	INS_FICOM
	public	INS_FICOMP
	public	INS_FIDIV
	public	INS_FIDIVR
	public	INS_FILD
	public	INS_FIMUL
	public	INS_FINCSTP
	public	INS_FINIT
	public	INS_FIST
	public	INS_FISTP
	public	INS_FISUB
	public	INS_FISUBR
	public	INS_FLD
	public	INS_FLD1
	public	INS_FLDCW
	public	INS_FLDENV
	public	INS_FLDL2E
	public	INS_FLDL2T
	public	INS_FLDLG2
	public	INS_FLDLN2
	public	INS_FLDPI
	public	INS_FLDZ
	public	INS_FMUL
	public	INS_FMULP
	public	INS_FNCLEX
	public	INS_FNDISI
	public	INS_FNENI
	public	INS_FNINIT
	public	INS_FNOP
	public	INS_FNSAVE
	public	INS_FNSTCW
	public	INS_FNSTENV
	public	INS_FNSTSW
	public	INS_FPATAN
	public	INS_FPREM
	public	INS_FPREM1
	public	INS_FPTAN
	public	INS_FRNDINT
	public	INS_FRSTOR
	public	INS_FSAVE
	public	INS_FSCALE
	public	INS_FSETPM
	public	INS_FSIN
	public	INS_FSINCOS
	public	INS_FSQRT
	public	INS_FST
	public	INS_FSTCW
	public	INS_FSTENV
	public	INS_FSTP
	public	INS_FSTSW
	public	INS_FSUB
	public	INS_FSUBP
	public	INS_FSUBR
	public	INS_FSUBRP
	public	INS_FTST
	public	INS_FUCOM
	public	INS_FUCOMP
	public	INS_FUCOMPP
	public	INS_FWAIT
	public	INS_FXAM
	public	INS_FXCH
	public	INS_FXTRACT
	public	INS_FYL2X
	public	INS_FYL2XP1
	public	INS_HLT
	public	INS_IDIV
	public	INS_IMUL
	public	INS_IN
	public	INS_INC
	public	INS_INS
	public	INS_INSB
	public	INS_INSD
	public	INS_INSW
	public	INS_INT
	public	INS_INTO
	public	INS_INVD
	public	INS_INVLPG
	public	INS_IRET
	public	INS_IRETD
	public	INS_JA
	public	INS_JAE
	public	INS_JB
	public	INS_JBE
	public	INS_JCXZ
	public	INS_JE
	public	INS_JECXZ
	public	INS_JG
	public	INS_JGE
	public	INS_JL
	public	INS_JLE
	public	INS_JMP
	public	INS_JNE
	public	INS_JNO
	public	INS_JNP
	public	INS_JNS
	public	INS_JO
	public	INS_JP
	public	INS_JS
	public	INS_LAHF
	public	INS_LAR
	public	INS_LDS
	public	INS_LEA
	public	INS_LEAVE
	public	INS_LEAVED
	public	INS_LEAVEW
	public	INS_LES
	public	INS_LFS
	public	INS_LGDT
	public	INS_LGS
	public	INS_LIDT
	public	INS_LLDT
	public	INS_LMSW
	public	INS_LOCK
	public	INS_LODS
	public	INS_LODSB
	public	INS_LODSD
	public	INS_LODSW
	public	INS_LOOP
	public	INS_LOOPD
	public	INS_LOOPDE
	public	INS_LOOPDNE
	public	INS_LOOPE
	public	INS_LOOPNE
	public	INS_LOOPW
	public	INS_LOOPWE
	public	INS_LOOPWNE
	public	INS_LSL
	public	INS_LSS
	public	INS_LTR
	public	INS_MOV
	public	INS_MOVS
	public	INS_MOVSB
	public	INS_MOVSD
	public	INS_MOVSW
	public	INS_MOVSX
	public	INS_MOVZX
	public	INS_MUL
	public	INS_NEG
	public	INS_NOP
	public	INS_NOT
	public	INS_OR
	public	INS_OUT
	public	INS_OUTS
	public	INS_OUTSB
	public	INS_OUTSD
	public	INS_OUTSW
	public	INS_POP
	public	INS_POPA
	public	INS_POPAD
	public	INS_POPF
	public	INS_POPFD
	public	INS_PUSH
	public	INS_PUSHA
	public	INS_PUSHAD
	public	INS_PUSHF
	public	INS_PUSHFD
	public	INS_RCL
	public	INS_RCR
	public	INS_REP
	public	INS_REPNE
	public	INS_RET
	public	INS_RETCODE
	public	INS_RETF
	public	INS_RETN
	public	INS_ROL
	public	INS_ROR
	public	INS_SAHF
	public	INS_SAL
	public	INS_SAR
	public	INS_SBB
	public	INS_SCAS
	public	INS_SCASB
	public	INS_SCASD
	public	INS_SCASW
	public	INS_SEGCS
	public	INS_SEGDS
	public	INS_SEGES
	public	INS_SEGFS
	public	INS_SEGGS
	public	INS_SEGSS
	public	INS_SETA
	public	INS_SETAE
	public	INS_SETB
	public	INS_SETBE
	public	INS_SETE
	public	INS_SETG
	public	INS_SETGE
	public	INS_SETL
	public	INS_SETLE
	public	INS_SETNE
	public	INS_SETNO
	public	INS_SETNP
	public	INS_SETNS
	public	INS_SETO
	public	INS_SETP
	public	INS_SETS
	public	INS_SGDT
	public	INS_SHLD
	public	INS_SHR
	public	INS_SHRD
	public	INS_SIDT
	public	INS_SLDT
	public	INS_SMSW
	public	INS_STC
	public	INS_STD
	public	INS_STI
	public	INS_STOS
	public	INS_STOSB
	public	INS_STOSD
	public	INS_STOSW
	public	INS_STR
	public	INS_SUB
	public	INS_TEST
	public	INS_VERR
	public	INS_VERW
	public	INS_WAIT
	public	INS_WBINVD
	public	INS_XADD
	public	INS_XCHG
	public	INS_XLAT
	public	INS_XLATB
	public	INS_XOR
	public	MEMBER_HAS_DATA
	public	MEMBER_HAS_NO_DATA
	public	MEMBER_SIZE_DATA
	public	MEMBER_SIZE_SKIP
	public	MEMBER_SIZE_DUP
	public	MODEL_COMPACT
	public	MODEL_FARSTACK
	public	MODEL_HUGE
	public	MODEL_LARGE
	public	MODEL_MEDIUM
	public	MODEL_NEARSTACK
	public	MODEL_SMALL
	public	MODEL_TCHUGE
	public	MODEL_TINY
	public	MODEL_TPASCAL
	public	NAMED_CATSTR
	public	NAMED_COLON
	public	NAMED_DB
	public	NAMED_DD
	public	NAMED_DEBUG_FAR32_PTR
	public	NAMED_DEBUG_FAR_PTR
	public	NAMED_DEBUG_NEAR32_PTR
	public	NAMED_DEBUG_NEAR_PTR
	public	NAMED_DEBUG_TYPE
	public	NAMED_DP
	public	NAMED_DQ
	public	NAMED_DT
	public	NAMED_DW
	public	NAMED_ENDP
	public	NAMED_EQU
	public	NAMED_EQUALS
	public	NAMED_GROUP
	public	NAMED_INSTR
	public	NAMED_LABEL
	public	NAMED_MACRO
	public	NAMED_PROC
	public	NAMED_RECORD
	public	NAMED_SEGMENT
	public	NAMED_SIZESTR
	public	NAMED_STRUC
	public	NAMED_SUBSTR
	public	NAMED_UNION
	public	OP_BRACKET
	public	OP_DIV
	public	OP_EQ
	public	OP_GE
	public	OP_GT
	public	OP_LE
	public	OP_LENGTH
	public	OP_LT
	public	OP_MASK
	public	OP_MOD
	public	OP_MUL
	public	OP_NE
	public	OP_PAREN
	public	OP_SHL
	public	OP_SHR
	public	OP_SIZE
	public	OP_WIDTH
	public	PROLOG_NORMAL
	public	PROLOG_ODDFAR
	public	PROLOG_ODDNEAR
	public	PROLOG_WINDOWS
	public	QDEBUG_B
	public	QDEBUG_C
	public	QDEBUG_E
	public	QDEBUG_F
	public	QDEBUG_L
	public	QDEBUG_S
	public	RESERVE_1
	public	RESERVE_10
	public	RESERVE_2
	public	RESERVE_4
	public	RESERVE_6
	public	RESERVE_8
	public	SEGATTR_AT
	public	SEGATTR_BYTE
	public	SEGATTR_COMMON
	public	SEGATTR_DWORD
	public	SEGATTR_EXECONLY
	public	SEGATTR_EXECREAD
	public	SEGATTR_MEMORY
	public	SEGATTR_MEMPAGE
	public	SEGATTR_PAGE
	public	SEGATTR_PARA
	public	SEGATTR_PRIVATE
	public	SEGATTR_PUBLIC
	public	SEGATTR_READONLY
	public	SEGATTR_READWRITE
	public	SEGATTR_STACK
	public	SEGATTR_USE16
	public	SEGATTR_USE32
	public	SEGATTR_VIRTUAL
	public	SEGATTR_WORD
	public	SKIP_INIT_STRUC
	public	SKIP_INIT_UNION
	public	SKIP_INIT_VALUE
	public	STACKOPT_FARSTACK
	public	STACKOPT_NEARSTACK
	public	STOP_MEMBER_WALK
	public	STRUC_HAS_DATA
	public	TERM_BRACKET
	public	TERM_DIGIT_NAME
	public	TERM_EQUALS_VALUE
	public	TERM_EQU_VALUE
	public	TERM_EXTERNAL
	public	TERM_LENGTH
	public	TERM_MASK
	public	TERM_NEAR_LABEL
	public	TERM_OFFSET
	public	TERM_PAREN
	public	TERM_RECORD
	public	TERM_RECORD_FIELD
	public	TERM_REGISTER_KIND
	public	TERM_SEG
	public	TERM_SEGMENT_NAME
	public	TERM_SEGMENT_OR_GROUP
	public	TERM_SIZE
	public	TERM_STRUCTURE
	public	TERM_STRUC_MEMBER
	public	TERM_THIS
	public	TERM_UNDEFINED
	public	TERM_WIDTH
	public	TYPE_BYTE
	public	TYPE_CODEPTR
	public	TYPE_DATAPTR
	public	TYPE_DWORD
	public	TYPE_FAR
	public	TYPE_NEAR
	public	TYPE_PROC
	public	TYPE_PWORD
	public	TYPE_QWORD
	public	TYPE_SHORT
	public	TYPE_TBYTE
	public	TYPE_UNKNOWN
	public	TYPE_WORD
	public	UNARY_HIGH
	public	UNARY_LOW
	public	UNARY_OFFSET
	public	UNARY_SEG
	public	UNARY_THIS
	public	UNARY_TYPE
	public	WRITE_NAME_PLUS_OFFSET
	public	WRITE_OFFSET_OPERAND
	public	WRITE_SEGMENT_OPERAND
	extrn	WRITE_OUT_LINE_NEAR:near
	extrn	TYPE_SIZE:near
	extrn	SYMBOL_LENGTH:near
	extrn	SYMBOL_SIZE:near
	extrn	SYMBOL_MASK:near
	extrn	SYMBOL_WIDTH:near
	extrn	MARK_PUBLICDLL:near
	extrn	MARK_PUBLIC:near
	extrn	MARK_REFERENCED:near
	extrn	ADD_OBJ_PUBLIC:near
	extrn	ADD_OBJ_PUBLICDLL:near
	extrn	ADD_OBJ_PUBLIC_REF:near
	extrn	FOR_EACH_PUBLIC:near
	extrn	FOR_EACH_REFERENCED:near
	extrn	RESET_DATA_CHAINS:far
	extrn	END_PASS_DATA_CHAINS:far
	extrn	FIND_SYMBOL_OR_NUMBER:near
	extrn	ADD_SYMBOL_KIND_0B:near
	extrn	FIND_OR_ADD_SYMBOL:near
	extrn	LOAD_KEYWORDS:near
	extrn	FIND_KEYWORDS:near
	extrn	SET_SYMBOL_NUMBER:near
	extrn	SYMBOL_NAME:near
	extrn	SYMBOL_KIND:near
	extrn	DEBUG_TYPE:near
	extrn	DEBUG_TYPE_2:near
	extrn	DEBUG_TYPE_FAR:near
	extrn	DEBUG_NEAR_PTR_TYPE:near
	extrn	DEBUG_FAR_PTR_TYPE:near
	extrn	DEBUG_NEAR32_PTR_TYPE:near
	extrn	DEBUG_FAR32_PTR_TYPE:near
	extrn	NOTE_UNDEFINED_REF_3:near
	extrn	NOT_A_NAME:near
	extrn	NOT_A_NAME_2:near
	extrn	NAME_SYMBOL:near
	extrn	GLOBAL_WAS_USED:near
	extrn	IS_FAR_PROC:near
	extrn	MARK_SEGMENT_USED:near
	extrn	SEGMENT_USED:near
	extrn	SEGMENT_BYTE_ALIGNED:near
	extrn	SEGMENT_WORD_ALIGNED:near
	extrn	SEGMENT_PARA_ALIGNED:near
	extrn	IS_EXTERNAL_SYMBOL:near
	extrn	SEGMENT_USE32_FLAG:near
	extrn	IS_SEGMENT:near
	extrn	IS_ADDRESS_SYMBOL:near
	extrn	IS_DEFINED_BODY:near
	extrn	IS_SCOPED_SYMBOL:near
	extrn	IS_REGISTER_SYMBOL:near
	extrn	IS_RECORD:near
	extrn	IS_RECORD_OR_STRUC:near
	extrn	IS_MACRO_WITH_BODY:near
	extrn	MAKE_GLOBAL:near
	extrn	GLOBAL_TYPE:near
	extrn	CHECK_MACRO_NAME:near
	extrn	NEW_REPEAT_BLOCK:near
	extrn	FREE_PARAGRAPH:near
	extrn	DEFINE_MACRO_SYMBOL:near
	extrn	DEFINE_MACRO_SYMBOL_2:near
	extrn	ADD_MACRO_ARG:near
	extrn	ADD_MACRO_LOCAL:near
	extrn	MACRO_STORE_LINE:near
	extrn	CHECK_STRUC_MEMBER_NAME:near
	extrn	DEFINE_STRUC_MEMBER:near
	extrn	STRUC_MEMBER_FIELDS:near
	extrn	CHECK_FIELD_NAME:near
	extrn	DEFINE_RECORD_FIELD_2:near
	extrn	RECORD_FIELD_SHIFT:near
	extrn	CHECK_RECORD_NAME:near
	extrn	DEFINE_RECORD_SYMBOL_2:near
	extrn	SET_RECORD_WIDTH:near
	extrn	RECORD_DEFAULT_VALUE:near
	extrn	RECORD_TYPE_INFO:near
	extrn	CHECK_STRUC_NAME:near
	extrn	STRUC_TYPE_ITEM:near
	extrn	STRUC_DATA_ITEM:near
	extrn	ADD_RECORD_FIELD:near
	extrn	ADD_STRUC_MEMBER:near
	extrn	FIND_STRUC_MEMBER:near
	extrn	LABEL_DEFINED_HERE:near
	extrn	CHECK_LABEL_NAME:near
	extrn	DEFINE_EXTRN_LABEL:near
	extrn	DEFINE_HERE:near
	extrn	SET_SYMBOL_SIZE_LENGTH:near
	extrn	LABEL_LOCATION:near
	extrn	SYMBOL_SEGMENT:near
	extrn	CHECK_GROUP_NAME:near
	extrn	DEFINE_GROUP_SYMBOL:near
	extrn	CHECK_SEGMENT_NAME:near
	extrn	DEFINE_SEGMENT:near
	extrn	ADD_TO_GROUP:near
	extrn	SEGMENT_FRAME_SYMBOL:near
	extrn	OUTERMOST_SEGMENT:near
	extrn	SEGMENT_FRAME:near
	extrn	SEGMENT_FIELDS:near
	extrn	SEGMENT_AND_GROUP:near
	extrn	SEGMENT_SAVE_LOCATION:near
	extrn	SEGMENT_LOCATION:near
	extrn	CHECK_EXTERN_NAME:near
	extrn	DEFINE_EXTERN_SYMBOL:near
	extrn	LOAD_EQUATE_VALUE:near
	extrn	CHECK_TEXT_NAME:near
	extrn	STORE_TEXT_MACRO:near
	extrn	DEFINE_TEXT_SYMBOL:near
	extrn	CHECK_REGISTER_NAME:near
	extrn	DEFINE_SEGREG_ASSUME:near
	extrn	SYMBOL_CURRENT_VALUE:near
	extrn	CHECK_EQUATE_NAME_2:near
	extrn	DEFINE_EQUALS_VALUE:near
	extrn	SYMBOL_OBJ_ITEM:near
	extrn	TOKENS_RESET:near
	extrn	MAKE_NUMBERED_NAME:near
	extrn	REST_OF_LINE:near
	extrn	COMMENT_DELIMITER:near
	extrn	TEXT_ARGUMENT:near
	extrn	FILE_NAME_TEXT:near
	extrn	TOKEN_POSITION:near
	extrn	NEXT_TOKEN_RAW_8:near
	extrn	NEXT_TOKEN_RAW:near
	extrn	DECORATE_PUBLIC_NAME:near
	extrn	RESTART_LINE:near
	extrn	EXPAND_PCT_LINE:near
	extrn	EXPAND_REPT:near
	extrn	PARSE_IRP:near
	extrn	PARSE_IRPC:near
	extrn	EXPAND_IRP:near
	extrn	EXPAND_IRPC:near
	extrn	SET_SOURCE_LINE:near
	extrn	READ_SOURCE_LINE:near
	extrn	SKIP_REST_OF_LINE:near
	extrn	NEXT_TOKEN:near
	extrn	SAVE_LINE_TEXT:near
	extrn	RESTORE_LINE_TEXT:near
	extrn	ERROR_REPORT:near
	extrn	STRUCTURE_TYPE:near
	extrn	FOR_EACH_MEMBER:near
	extrn	PASS_STATE_INIT:near
	extrn	HEAP_FREE_PARAS:far
	extrn	FREE_BLOCK:far
	extrn	ALLOC_BLOCK:far
	extrn	ALLOC_HANDLE:far
	extrn	FREE_HANDLE:far
	extrn	HANDLE_ADDRESS:far
	extrn	ADDRESS_HANDLE:far
	extrn	XREF_POOL_FORGET:far
	extrn	XREF_POOL_FREE:far
	extrn	LIST_INIT:far
	extrn	LIST_CLOSE:far
	extrn	LIST_TABLES:far
	extrn	WRITE_XREF_FILE:far
	extrn	SET_PAGE_WIDTH:far
	extrn	SET_PAGE_LENGTH:far
	extrn	SET_SUBTITLE:far
	extrn	LIST_NEXT_SECTION:far
	extrn	LIST_PAGE_BREAK:far
	extrn	LIST_TEXT:far
	extrn	LIST_LOCATION:far
	extrn	LIST_LOCATION_RETF:far
	extrn	LIST_DEPTH:far
	extrn	UNLIST_LINE:far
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
	extrn	FAR_LIST_SOURCE_LINE:far
	extrn	FAR_XREF_NOTE_DEF:far
	extrn	FAR_XREF_NOTE_USE:far
	extrn	FAR_XREF_NOTE_KIND_2:far
	extrn	SET_DEPTH_WIDTH:far
	extrn	SET_LINUM_WIDTH:far
	extrn	SET_PCNT_WIDTH:far
	extrn	SET_BIN_WIDTH:far
	extrn	SET_TEXT_WIDTH:far
	extrn	SET_TAB_SIZE:far
	extrn	SYMBOLS_INIT:far
	extrn	FREE_HASH_TABLE:far
	extrn	ALLOC_HASH_TABLE:far
	extrn	RECLAIM_SYMBOL_POOLS:far
	extrn	GET_TIME:far
	extrn	GET_DATE:far
	extrn	DOS_DELETE:far
	extrn	INCLUDE_PATHS_INIT:far
	extrn	ADD_INCLUDE_PATH:far
	extrn	FIND_INCLUDE:far
	extrn	SOURCE_INIT:far
	extrn	BEGIN_SOURCE_FILE:far
	extrn	PUSH_SOURCE:far
	extrn	QUEUE_TEXT_LINE:far
	extrn	START_QUEUED_TEXT:far
	extrn	END_MACRO_SOURCE:far
	extrn	RECLAIM_SOURCE_BLOCK:far
	extrn	RECLAIM_SOURCE_POOL:far
	extrn	CLOSE_ALL_SOURCES:far
	extrn	FAR_SOURCE_DEPTH:far
	extrn	SOURCE_FILE_LINE:far
	extrn	SOURCE_CONTEXT_NAME:far
	extrn	FAR_SET_SOURCE:far
	extrn	COMPARE_SOURCE_POSITIONS:far
	extrn	ERRORS_INIT:far
	extrn	DROP_PASS_ERRORS:far
	extrn	ERRORS_REWIND:far
	extrn	REPORT_ERRORS_HERE:far
	extrn	OBJ_INIT:far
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
	extrn	NEW_OBJ_EXTERN:far
	extrn	NEW_OBJ_LOCALS:far
	extrn	NEW_OBJ_LOCALS_2:far
	extrn	NEW_OBJ_LOCALS_3:far
	extrn	NEW_OBJ_MODEND:far
	extrn	FLUSH_ALL_SEGMENTS:far
	extrn	FLUSH_ALL_SEGMENTS_2:far
	extrn	SEGMENT_MOVE_TO:far
	extrn	SEGMENT_ORG_ENTRY:far
	extrn	NEW_DUP_ENTRY:far
	extrn	NEW_DATA_ENTRY:far
	extrn	NEW_OBJ_ARRAY_TYPE:far
	extrn	RESERVE_ENTRY:far
	extrn	STORE_DATA_BYTES:far
	extrn	TRIM_PENDING_DATA:far
	extrn	NOTE_DATA_FIXUP:far
	extrn	OBJ_FREE_ALL:far
	extrn	OBJ_NEXT_PASS:far
	extrn	OBJ_FREE_POOL:far
	extrn	WRITE_OBJECT_MODULE:far
	extrn	FAR_OBJ_FILE_DONE:far
	extrn	DATA_START:byte
	extrn	IS_TEXT_MACRO:near
	extrn	NOTE_UNDEFINED_REF:near
	extrn	STRUCTURE_SIZE:near
	extrn	NEXT_TOKEN_4:near
	extrn	DEFINE_EQU:near
	extrn	CHECK_ALIAS_NAME:near
	extrn	DEFINE_NUMERIC_EQUATE:near
	extrn	CHECK_EQUATE_NAME:near
	extrn	SYMBOL_REDEFINABLE:near
	extrn	SEGMENT_DWORD_ALIGNED:near
	extrn	DEFINE_COMM_SYMBOL:near
	extrn	FOR_EACH_RECORD_FIELD:near
	extrn	CHECK_FIELD_NAME_KIND:near
	extrn	NEW_RECORD_FIELD:near
	extrn	START_MACRO_BODY:near
	extrn	IS_TEXT_OR_ALIAS:near

CODE0	segment byte public 'CODE'
	assume	cs:CODE0
; FREE_PENDING_LISTS: the nesting stacks SEGMENT_STACK and DUP_STACK (blocks of 1 paragraph) and
; PROC_STACK (2 paragraphs) freed and emptied, at the start of a pass (PASS_START) and in
; ASSEMBLE.
FREE_PENDING_LISTS:	mov	ax, word ptr ds:[SEGMENT_STACK]	;@033D6
	mov	word ptr ds:[SEGMENT_STACK], 0	;@033D9
	call	@@2	;@033DF
	mov	ax, word ptr ds:[DUP_STACK]	;@033E2
	mov	word ptr ds:[DUP_STACK], 0	;@033E5
	call	@@2	;@033EB
	mov	ax, word ptr ds:[PROC_STACK]	;@033EE
	mov	word ptr ds:[PROC_STACK], 0	;@033F1
@@1:	and	ax, ax	;@033F7
	je	@@3	;@033F9
	mov	es, ax	;@033FB
	push	word ptr es:[PSAVE_NEXT]	;@033FD
	mov	dx, 2	;@03402
	call	far ptr FREE_BLOCK	;@03405
	pop	ax	;@0340A
	jmp	@@1	;@0340B
@@2:	and	ax, ax	;@0340D
	je	@@3	;@0340F
	mov	es, ax	;@03411
	push	word ptr es:[0]	;@03413
	mov	dx, 1	;@03418
	call	far ptr FREE_BLOCK	;@0341B
	pop	ax	;@03420
	jmp	@@2	;@03421
@@3:	ret	;@03423
; CHECK_OPEN_BLOCKS: at the end of the source, report and close what is still open: each open
; procedure (warning "Open procedure" when that warning is on, CLOSE_PROCEDURE), then the local
; debug scope ended (END_LOCAL_SCOPE), each open segment (warning "Open segment" when on,
; except for simplified segments, whose depth SIMPLIFIED_SEG_DEPTH is counted down;
; CLOSE_SEGMENT), an open conditional (warning "Open conditional" when on; nothing closed), and
; each open structure (error "Open structure definition", FINISH_STRUCTURE).
CHECK_OPEN_BLOCKS:	mov	di, word ptr ds:[CURRENT_PROC]	;@03424
	and	di, di	;@03428
	je	@@2	;@0342A
	test	word ptr ds:[WARNING_FLAGS], 200h	;@0342C
	je	@@1	;@03432
	mov	cx, 9036h	;@03434
	call	ERROR_REPORT	;@03437
@@1:	call	CLOSE_PROCEDURE	;@0343A
	jmp	CHECK_OPEN_BLOCKS	;@0343D
@@2:	call	END_LOCAL_SCOPE	;@0343F
@@3:	mov	di, word ptr ds:[CURRENT_SEGMENT]	;@03442
	and	di, di	;@03446
	je	@@6	;@03448
	cmp	byte ptr ds:[SIMPLIFIED_SEG_DEPTH], 0	;@0344A
	jne	@@5	;@0344F
	test	word ptr ds:[WARNING_FLAGS], 100h	;@03451
	je	@@4	;@03457
	mov	cx, 9035h	;@03459
	call	ERROR_REPORT	;@0345C
@@4:	call	CLOSE_SEGMENT	;@0345F
	jmp	@@3	;@03462
@@5:	dec	byte ptr ds:[SIMPLIFIED_SEG_DEPTH]	;@03464
	jmp	@@4	;@03468
@@6:	cmp	byte ptr ds:[COND_DEPTH], 0	;@0346A
	je	@@7	;@0346F
	test	word ptr ds:[WARNING_FLAGS], 400h	;@03471
	je	@@7	;@03477
	mov	cx, 8038h	;@03479
	call	ERROR_REPORT	;@0347C
@@7:	mov	di, word ptr ds:[CURRENT_STRUCTURE]	;@0347F
	and	di, di	;@03483
	je	@@8	;@03485
	mov	cx, 104Bh	;@03487
	call	ERROR_REPORT	;@0348A
	call	FINISH_STRUCTURE	;@0348D
	jmp	@@7	;@03490
@@8:	ret	;@03492
; NOTE_DATA_DEBUG: with debug information (/zi, not in PASS_FLAGS bits 0, 1), a structure member's
; type item for Turbo Debugger (NEW_OBJ_STRUC_MEMBER, kind 17h), for a data definition inside a
; structure (DEFINE_DATA): its offset DX:AX, its type BX and, when CX is not 0, the name of the
; member symbol CX.
NOTE_DATA_DEBUG:	test	byte ptr ds:[PASS_FLAGS], 3	;@03493
	jne	@@1	;@03498
	test	word ptr ds:[OPTION_FLAGS], 4000h	;@0349A
	jne	@@2	;@034A0
@@1:	ret	;@034A2
@@2:	push	si	;@034A3
	mov	si, ax	;@034A4
	jcxz	@@3	;@034A6
	mov	es, cx	;@034A8
	call	SYMBOL_NAME	;@034AA
	call	far ptr ADDRESS_HANDLE	;@034AD
@@3:	mov	di, dx	;@034B2
	mov	bp, bx	;@034B4
	call	far ptr NEW_OBJ_STRUC_MEMBER	;@034B6
	pop	si	;@034BB
	ret	;@034BC
; NOTE_MLABEL_DEFINED: NOTE_LABEL_DEFINED for a label kept per source place (kind 0Fh, made by
; NEW_RECORD_FIELD in NAMED_COLON): in the listing pass its location and cross-reference; with
; debug information (not in PASS_FLAGS bits 0, 1) its symbol number BX and always a debug entry of
; kind 6 (NOTE_LABEL_DEBUG_ENTRY) at DX:AX in the segment CX, which, unlike NOTE_LABEL_DEFINED, it
; takes from its caller unchecked (NAMED_COLON leaves no segment in CX).
NOTE_MLABEL_DEFINED	label	near
	test	byte ptr ds:[PASS_FLAGS], 10h	;@034BD
	jne	@@5	;@034C2
@@4:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@034C4
	jne	@@7	;@034CA
	ret	;@034CC
@@5:	call	LIST_LOCATION_KEEP_ES	;@034CD
	test	byte ptr ds:[PASS_FLAGS], 1	;@034D0
	je	@@4	;@034D5
@@6:	ret	;@034D7
@@7:	test	byte ptr ds:[PASS_FLAGS], 2	;@034D8
	jne	@@6	;@034DD
	call	SET_SYMBOL_NUMBER	;@034DF
	push	si	;@034E2
	mov	si, ax	;@034E3
	push	dx	;@034E5
	jmp	short NOTE_LABEL_DEBUG_ENTRY	;@034E6
; NOTE_LABEL_DEFINED, NOTE_FRAME_ITEM_DEFINED: a label's (or a frame item's) definition: in the
; listing pass its listing location and cross-reference (a frame item: only the cross-reference),
; and with debug information its symbol number and local symbol record: a label's
; (NOTE_LABEL_DEBUG_ENTRY) only inside a segment (CURRENT_SEGMENT), a frame item's through
; DEBUG_ENTRY_LOCALS_2 or, for a global name, NEW_OBJ_LOCALS_2.
NOTE_LABEL_DEFINED:	test	byte ptr ds:[PASS_FLAGS], 10h	;@034E8
	jne	@@2	;@034ED
@@1:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@034EF
	jne	@@4	;@034F5
	ret	;@034F7
@@2:	call	LIST_LOCATION_KEEP_ES	;@034F8
	test	byte ptr ds:[PASS_FLAGS], 1	;@034FB
	je	@@1	;@03500
@@3:	ret	;@03502
@@4:	test	byte ptr ds:[PASS_FLAGS], 2	;@03503
	jne	@@3	;@03508
	call	SET_SYMBOL_NUMBER	;@0350A
	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@0350D
	jcxz	@@3	;@03511
	push	si	;@03513
	mov	si, ax	;@03514
	push	dx	;@03516
	mov	ax, es	;@03517
	call	IS_SCOPED_SYMBOL	;@03519
	je	@@5	;@0351C
; NOTE_LABEL_DEBUG_ENTRY: the end of NOTE_LABEL_DEFINED (and NOTE_MLABEL_DEFINED): a label's debug
; local symbol as a debug entry of kind 6 (DEBUG_ENTRY_LOCALS): the object items of the segment CX
; and its group (SEGMENT_AND_GROUP), the name (ADDRESS_HANDLE), the offset DX:AX (SI and the
; caller's pushed DX) and BX; @@5, for a global label (no local scope, IS_SCOPED_SYMBOL), an
; object item instead (NEW_OBJ_LOCALS).
NOTE_LABEL_DEBUG_ENTRY	label	near
	push	es	;@0351E
	mov	es, cx	;@0351F
	call	SEGMENT_AND_GROUP	;@03521
	pop	es	;@03524
	push	bx	;@03525
	mov	bx, ax	;@03526
	mov	dx, cx	;@03528
	call	SYMBOL_NAME	;@0352A
	call	far ptr ADDRESS_HANDLE	;@0352D
	pop	bp	;@03532
	pop	di	;@03533
	call	far ptr DEBUG_ENTRY_LOCALS	;@03534
	pop	si	;@03539
	ret	;@0353A
@@5:	push	es	;@0353B
	mov	es, cx	;@0353C
	call	SEGMENT_AND_GROUP	;@0353E
	pop	es	;@03541
	push	bx	;@03542
	mov	bx, ax	;@03543
	mov	dx, cx	;@03545
	call	SYMBOL_NAME	;@03547
	call	far ptr ADDRESS_HANDLE	;@0354A
	pop	bp	;@0354F
	pop	di	;@03550
	call	far ptr NEW_OBJ_LOCALS	;@03551
	pop	si	;@03556
	ret	;@03557
NOTE_FRAME_ITEM_DEFINED:	test	byte ptr ds:[PASS_FLAGS], 10h	;@03558
	jne	@@2	;@0355D
@@1:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@0355F
	jne	@@4	;@03565
	ret	;@03567
@@2:	call	XREF_NOTE_DEF	;@03568
	test	byte ptr ds:[PASS_FLAGS], 1	;@0356B
	je	@@1	;@03570
@@3:	ret	;@03572
@@4:	test	byte ptr ds:[PASS_FLAGS], 2	;@03573
	jne	@@3	;@03578
	call	SET_SYMBOL_NUMBER	;@0357A
	push	si	;@0357D
	mov	si, ax	;@0357E
	push	dx	;@03580
	mov	ax, es	;@03581
	call	IS_SCOPED_SYMBOL	;@03583
	je	@@5	;@03586
	call	SYMBOL_NAME	;@03588
	call	far ptr ADDRESS_HANDLE	;@0358B
	pop	di	;@03590
	mov	bp, bx	;@03591
	call	far ptr DEBUG_ENTRY_LOCALS_2	;@03593
	pop	si	;@03598
	ret	;@03599
@@5:	call	SYMBOL_NAME	;@0359A
	call	far ptr ADDRESS_HANDLE	;@0359D
	pop	di	;@035A2
	mov	bp, bx	;@035A3
	call	far ptr NEW_OBJ_LOCALS_2	;@035A5
	pop	si	;@035AA
	ret	;@035AB
; XREF_DEF_IF_LISTING: XREF_NOTE_DEF for the symbol ES, only in the listing pass (PASS_FLAGS 10h).
XREF_DEF_IF_LISTING:	test	byte ptr ds:[PASS_FLAGS], 10h	;@035AC
	jne	XREF_NOTE_DEF	;@035B1
	ret	;@035B3
; LIST_LOCATION_KEEP_ES: LIST_LINE_LOCATION with ES kept, then XREF_NOTE_DEF.
LIST_LOCATION_KEEP_ES:	push	es	;@035B4
	call	LIST_LINE_LOCATION	;@035B5
	pop	es	;@035B8
XREF_NOTE_DEF:	push	si	;@035B9
	push	es	;@035BA
	push	ax	;@035BB
	push	bx	;@035BC
	mov	ax, es	;@035BD
	call	far ptr FAR_XREF_NOTE_DEF	;@035BF
	pop	bx	;@035C4
	pop	ax	;@035C5
	pop	es	;@035C6
	pop	si	;@035C7
	ret	;@035C8
; NOTE_STRUC_DEBUG_NAME: a structure's or record's name for the debug information: a debug entry
; of kind 8 (DEBUG_ENTRY_LOCALS_3) when it has a local scope (IS_SCOPED_SYMBOL), else a local
; symbols object item (NEW_OBJ_LOCALS_3).
NOTE_STRUC_DEBUG_NAME:	mov	ax, es	;@035C9
	call	IS_SCOPED_SYMBOL	;@035CB
	je	@@1	;@035CE
	call	SYMBOL_NAME	;@035D0
	call	far ptr ADDRESS_HANDLE	;@035D3
	mov	bp, bx	;@035D8
	call	far ptr DEBUG_ENTRY_LOCALS_3	;@035DA
	ret	;@035DF
@@1:	call	SYMBOL_NAME	;@035E0
	call	far ptr ADDRESS_HANDLE	;@035E3
	mov	bp, bx	;@035E8
	call	far ptr NEW_OBJ_LOCALS_3	;@035EA
	ret	;@035EF
; XREF_NOTE_USE, XREF_NOTE_DEF, XREF_DEF_IF_LISTING: in the listing pass, note a use (or the
; definition) of the symbol ES for the cross-reference.
XREF_NOTE_USE:	test	byte ptr ds:[PASS_FLAGS], 10h	;@035F0
	jne	@@1	;@035F5
	ret	;@035F7
@@1:	push	si	;@035F8
	push	es	;@035F9
	push	bx	;@035FA
	push	dx	;@035FB
	call	far ptr FAR_XREF_NOTE_USE	;@035FC
	pop	dx	;@03601
	pop	bx	;@03602
	pop	es	;@03603
	pop	si	;@03604
	ret	;@03605
; NOTE_ARRAY_TYPE: with debug information, an array type (DUP: the count times the element size).
NOTE_ARRAY_TYPE:	test	byte ptr ds:[PASS_FLAGS], 1	;@03606
	jne	@@1	;@0360B
	test	word ptr ds:[OPTION_FLAGS], 4000h	;@0360D
	jne	@@2	;@03613
@@1:	ret	;@03615
@@2:	push	si	;@03616
	mov	si, ax	;@03617
	mov	di, dx	;@03619
	xchg	bx, bp	;@0361B
	call	MUL_32_RESULT	;@0361D
	mov	ax, bx	;@03620
	mov	dx, cx	;@03622
	mov	bx, bp	;@03624
	call	far ptr NEW_OBJ_ARRAY_TYPE	;@03626
	pop	si	;@0362B
	ret	;@0362C
; LIST_EQUATE_IF: LIST_EQUATE when listing.
LIST_EQUATE_IF:	test	byte ptr ds:[PASS_FLAGS], 10h	;@0362D
	jne	LIST_EQUATE	;@03632
	ret	;@03634
; LIST_EQUATE, LIST_EQUATE_2: "= " and an equate's value in the listing's code field: the operand
; ES (WRITE_OPERAND_TEXT), or for LIST_EQUATE_2, only in the listing pass, the text BX of CX
; letters (LIST_CODE_TEXT).
LIST_EQUATE:	push	si	;@03635
	push	es	;@03636
	mov	al, 3Dh	;@03637
	call	far ptr PUT_CHAR_3910	;@03639
	mov	al, 20h	;@0363E
	call	far ptr PUT_CHAR_3910	;@03640
	pop	es	;@03645
	call	WRITE_OPERAND_TEXT	;@03646
	pop	si	;@03649
	ret	;@0364A
LIST_EQUATE_2:	test	byte ptr ds:[PASS_FLAGS], 10h	;@0364B
	jne	@@1	;@03650
	ret	;@03652
@@1:	push	si	;@03653
	push	es	;@03654
	push	bx	;@03655
	push	cx	;@03656
	mov	al, 3Dh	;@03657
	call	far ptr PUT_CHAR_3910	;@03659
	mov	al, 20h	;@0365E
	call	far ptr PUT_CHAR_3910	;@03660
	pop	cx	;@03665
	pop	di	;@03666
	push	di	;@03667
	push	cx	;@03668
	push	ss	;@03669
	pop	es	;@0366A
	call	far ptr LIST_CODE_TEXT	;@0366B
	pop	cx	;@03670
	pop	bx	;@03671
	pop	es	;@03672
	pop	si	;@03673
	ret	;@03674
; DOLLAR_LOCATION: DX:AX = the location for $: the location counter, or inside DUP blocks (whose
; location counter counts from 0) the location where the outermost open DUP block started (the
; last block of the DUP_STACK chain, +4). (formerly INNER_LOCATION).
DOLLAR_LOCATION:	mov	cx, word ptr ds:[DUP_STACK]	;@03675
	jcxz	@@2	;@03679
@@1:	mov	es, cx	;@0367B
	mov	cx, word ptr es:[DSAVE_NEXT]	;@0367D
	and	cx, cx	;@03682
	jne	@@1	;@03684
	mov	ax, word ptr es:[DSAVE_LOC]	;@03686
	mov	dx, word ptr es:[DSAVE_LOC+2]	;@0368A
	ret	;@0368F
@@2:	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@03690
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03693
	ret	;@03697
; CLEAR_EMITTED: start the line with no code bytes ([504Eh], [5150h] cleared).
CLEAR_EMITTED:	xor	ax, ax	;@03698
	mov	byte ptr ds:[LIST_FIXUP_MARK], al	;@0369A
	mov	word ptr ds:[EMITTED_COUNT], ax	;@0369D
	ret	;@036A0
; CURRENT_LOCATION: DX:AX = the location counter after the line's code bytes so far.
CURRENT_LOCATION:	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@036A1
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@036A4
	add	ax, word ptr ds:[EMITTED_COUNT]	;@036A8
	adc	dx, 0	;@036AC
	ret	;@036AF
; FLUSH_EMITTED_ANY: FLUSH_EMITTED without the structure-definition check, and without marking the
; segment used (MARK_SEGMENT_USED) or noting the /zd line number: the bytes go straight to
; STORE_EMITTED (data items, also inside a structure).
FLUSH_EMITTED_ANY:	mov	cx, word ptr ds:[EMITTED_COUNT]	;@036B0
	jcxz	ADVANCE_LOCATION_RET	;@036B4
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@036B6
	and	ax, ax	;@036B9
	je	ERROR_NO_SEGMENT	;@036BB
	test	byte ptr ds:[PASS_FLAGS], 10h	;@036BD
	je	STORE_EMITTED	;@036C2
	push	ax	;@036C4
	call	LIST_LINE_LOCATION	;@036C5
	pop	ax	;@036C8
	test	byte ptr ds:[PASS_FLAGS], 1	;@036C9
	jne	ADVANCE_LOCATION	;@036CE
	jmp	short STORE_EMITTED	;@036D0
; FLUSH_EMITTED: give the current line's code bytes ([504Eh]) to the current segment ([5188h]);
; in a structure definition that is an error, and with no segment open another.
FLUSH_EMITTED:	mov	cx, word ptr ds:[EMITTED_COUNT]	;@036D2
	jcxz	ADVANCE_LOCATION_RET	;@036D6
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@036D8
	jne	ERROR_IN_STRUCTURE	;@036DD
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@036DF
	and	ax, ax	;@036E2
	je	ERROR_NO_SEGMENT	;@036E4
	test	byte ptr ds:[PASS_FLAGS], 10h	;@036E6
	je	@@1	;@036EB
	push	ax	;@036ED
	call	LIST_LINE_LOCATION	;@036EE
	pop	ax	;@036F1
	test	byte ptr ds:[PASS_FLAGS], 1	;@036F2
	jne	ADVANCE_LOCATION	;@036F7
@@1:	mov	es, word ptr ds:[CURRENT_SEGMENT]	;@036F9
	call	MARK_SEGMENT_USED	;@036FD
	test	word ptr ds:[OPTION_FLAGS], 8	;@03700
	jne	FLUSH_NOTE_LINE	;@03706
; STORE_EMITTED: give the line's code bytes (5050h, [504Eh] of them) to the segment's data at
; the location counter.
STORE_EMITTED:	push	si	;@03708
	mov	si, EMITTED_BYTES	;@03709
	mov	cx, word ptr ds:[EMITTED_COUNT]	;@0370C
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03710
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03714
	call	far ptr STORE_DATA_BYTES	;@03718
	pop	si	;@0371D
; ADVANCE_LOCATION: move the location counter past the line's code bytes; beyond 64K it is
; "Location counter overflow" in a 16-bit segment.
ADVANCE_LOCATION:	mov	ax, word ptr ds:[EMITTED_COUNT]	;@0371E
	add	word ptr ds:[LOCATION_COUNTER], ax	;@03721
	jb	ADVANCE_LOCATION_HIGH	;@03725
; ADVANCE_LOCATION_RET: return: a jump island placed after ADVANCE_LOCATION.
ADVANCE_LOCATION_RET:	ret	;@03727
; ERROR_IN_STRUCTURE: "Directive not allowed inside structure definition".
ERROR_IN_STRUCTURE:	and	byte ptr ds:[LINE_STATUS_FLAGS], 0FEh	;@03728
	mov	cx, 49h	;@0372D
	jmp	ERROR_REPORT	;@03730
; ERROR_NO_SEGMENT: "Code or data emission to undeclared segment".
ERROR_NO_SEGMENT:	mov	cx, 30h	;@03733
	jmp	ERROR_REPORT	;@03736
; ADVANCE_LOCATION_HIGH: the carry into the location counter's high word; "Location counter
; overflow" unless the segment is 32-bit.
ADVANCE_LOCATION_HIGH:	inc	word ptr ds:[LOCATION_COUNTER+2]	;@03739
	je	@@1	;@0373D
	call	SEGMENT_IS_32	;@0373F
	jne	ADVANCE_LOCATION_RET	;@03742
@@1:	jmp	WARN_LOCATION_OVERFLOW	;@03744
; FLUSH_NOTE_LINE: FLUSH_EMITTED's /zd step (OPTION_FLAGS 8): in the last pass, outside a
; structure and a DUP block, and unless a prefix was emitted alone before (PREFIX_EMITTED, cleared
; here), the source line (SOURCE_FILE_LINE: file and line) noted in the line-number stream
; (STREAM_NOTE_LINE) with the current segment and its group (SEGMENT_AND_GROUP) and the location
; counter; then STORE_EMITTED. (formerly FLUSH_ANYWHERE).
FLUSH_NOTE_LINE:	test	byte ptr ds:[PASS_FLAGS], 3	;@03747
	jne	STORE_EMITTED	;@0374C
	xor	cx, cx	;@0374E
	cmp	word ptr ds:[CURRENT_STRUCTURE], cx	;@03750
	jne	STORE_EMITTED	;@03754
	cmp	word ptr ds:[DUP_STACK], cx	;@03756
	jne	STORE_EMITTED	;@0375A
	cmp	byte ptr ds:[PREFIX_EMITTED], cl	;@0375C
	mov	byte ptr ds:[PREFIX_EMITTED], cl	;@03760
	jne	STORE_EMITTED	;@03764
	mov	dx, word ptr ds:[LINE_SOURCE]	;@03766
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@0376A
	push	si	;@0376D
	call	far ptr SOURCE_FILE_LINE	;@0376E
	pop	si	;@03773
	mov	dx, cx	;@03774
	push	ax	;@03776
	mov	es, word ptr ds:[CURRENT_SEGMENT]	;@03777
	call	SEGMENT_AND_GROUP	;@0377B
	mov	bp, cx	;@0377E
	mov	cx, ax	;@03780
	pop	di	;@03782
	mov	ax, dx	;@03783
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03785
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03789
	push	si	;@0378D
	call	far ptr STREAM_NOTE_LINE	;@0378E
	pop	si	;@03793
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03794
	jmp	STORE_EMITTED	;@03797
; TRIM_DATA_AT_LOCATION: when there is a current data list (CURRENT_DATA_LIST nonzero),
; TRIM_PENDING_DATA with it and the location counter (BX low word, DX high word): a segment's
; pending data entry is cut to end at the location counter. SI is kept. Called by PASS_RUN after
; each line (formerly SET_STRUC_END_HERE).
TRIM_DATA_AT_LOCATION:	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@0379A
	and	ax, ax	;@0379D
	je	@@1	;@0379F
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@037A1
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@037A5
	push	si	;@037A9
	call	far ptr TRIM_PENDING_DATA	;@037AA
	pop	si	;@037AF
@@1:	ret	;@037B0
; INIT_COPY_VALUE: a member's default value bytes (CX at ES:DI) copied to EMITTED_BYTES, listed in
; the listing pass, then flushed.
INIT_COPY_VALUE:	push	es	;@037B1
	pop	ds	;@037B2
	push	ss	;@037B3
	pop	es	;@037B4
	mov	si, di	;@037B5
	mov	di, EMITTED_BYTES	;@037B7
	mov	bx, di	;@037BA
	push	cx	;@037BC
	rep movsb	;@037BD
	pop	cx	;@037BF
	push	ss	;@037C0
	pop	ds	;@037C1
	mov	word ptr ds:[EMITTED_COUNT], cx	;@037C2
	test	byte ptr ds:[PASS_FLAGS], 10h	;@037C6
	je	@@1	;@037CB
	mov	ax, cx	;@037CD
	call	LIST_CODE_BYTES	;@037CF
@@1:	jmp	FLUSH_EMITTED_ANY	;@037D2
; NOTE_ADDRESS_FIXUP: an address in a structure's default value noted as a fixup (or, when
; listing, its kind as the listing's fixup letter).
NOTE_ADDRESS_FIXUP:	cmp	word ptr ds:[CURRENT_DATA_LIST], 0	;@037D5
	je	@@4	;@037DA
	test	byte ptr ds:[PASS_FLAGS], 10h	;@037DC
	jne	@@2	;@037E1
@@1:	push	si	;@037E3
	mov	si, ax	;@037E4
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@037E6
	call	far ptr NOTE_DATA_FIXUP	;@037E9
	pop	si	;@037EE
	ret	;@037EF
@@2:	sub	bx, word ptr ds:[LOCATION_COUNTER]	;@037F0
	sbb	dx, word ptr ds:[LOCATION_COUNTER+2]	;@037F4
	or	bx, dx	;@037F8
	mov	al, 2	;@037FA
	jne	@@3	;@037FC
	and	cl, 1Ch	;@037FE
	mov	al, 5	;@03801
	je	@@3	;@03803
	sub	cl, 4	;@03805
	mov	al, 1	;@03808
	je	@@3	;@0380A
	sub	cl, 4	;@0380C
	mov	al, 4	;@0380F
	je	@@3	;@03811
	sub	cl, 4	;@03813
	mov	al, 3	;@03816
	je	@@3	;@03818
	sub	cl, 4	;@0381A
	mov	al, 6	;@0381D
	je	@@3	;@0381F
	sub	cl, 4	;@03821
	mov	al, 1	;@03824
	je	@@3	;@03826
	mov	al, 3	;@03828
@@3:	mov	byte ptr ds:[LIST_FIXUP_MARK], al	;@0382A
	test	byte ptr ds:[PASS_FLAGS], 1	;@0382D
	je	@@1	;@03832
	ret	;@03834
@@4:	mov	cx, 30h	;@03835
	jmp	ERROR_REPORT	;@03838
; NOTE_START_ADDRESS: in the last pass, END's MODEND object item (NEW_OBJ_MODEND): with a start
; address (CL nonzero) the object items of the frame symbol BX and the segment symbol DI
; (SYMBOL_OBJ_ITEM; NEW_OBJ_MODEND keeps them, and OBJ_WRITE_MODEND reads their OBJ_INDEX), the
; offset DX:AX and AL = 0C1h; without one (CL 0) AL = 0. Called by END_START_ADDRESS and
; NO_START_ADDRESS.
NOTE_START_ADDRESS:	test	byte ptr ds:[PASS_FLAGS], 3	;@0383B
	jne	ERROR_NO_SEGMENT_RET	;@03840
	push	si	;@03842
	push	cx	;@03843
	and	cl, cl	;@03844
	jne	@@1	;@03846
	xor	al, al	;@03848
	jmp	short START_ADDRESS_DONE	;@0384A
@@1:	push	ax	;@0384C
	mov	es, bx	;@0384D
; START_ADDRESS_ITEM, START_ADDRESS_DONE: END's start address: its frame and target indexes, the
; MODEND item.
START_ADDRESS_ITEM:	pop	bx	;@0384F
	call	SYMBOL_OBJ_ITEM	;@03850
	mov	si, ax	;@03853
	mov	es, di	;@03855
	call	SYMBOL_OBJ_ITEM	;@03857
	mov	di, ax	;@0385A
	mov	al, 0C1h	;@0385C
START_ADDRESS_DONE:	call	far ptr NEW_OBJ_MODEND	;@0385E
	pop	cx	;@03863
	pop	si	;@03864
; ERROR_NO_SEGMENT_RET: return: a jump island placed after ERROR_NO_SEGMENT.
ERROR_NO_SEGMENT_RET:	ret	;@03865
; NOTE_EMULATOR_FIXUP: an FPU emulator fixup (location kind 44h).
NOTE_EMULATOR_FIXUP:	test	byte ptr ds:[PASS_FLAGS], 1	;@03866
	jne	@@1	;@0386B
	push	cx	;@0386D
	push	si	;@0386E
	mov	cl, 44h	;@0386F
	mov	si, ax	;@03871
	mov	di, ax	;@03873
	xor	ch, ch	;@03875
	jmp	short NOTE_FIXUP_AT	;@03877
@@1:	ret	;@03879
; NOTE_FIXUP_KIND, NOTE_FIXUP_ITEMS_2, NOTE_FIXUP_LISTED: a fixup's location kind; when listing,
; its kind noted for the listing's fixup letter.
NOTE_FIXUP_KIND:	test	byte ptr ds:[PASS_FLAGS], 10h	;@0387A
	jne	NOTE_FIXUP_LISTED	;@0387F
NOTE_FIXUP_ITEMS_2:	push	cx	;@03881
	push	si	;@03882
	mov	cl, al	;@03883
	mov	es, bx	;@03885
; NOTE_FIXUP_ITEMS, NOTE_FIXUP_AT: a fixup's frame and target indexes and its location type (the
; table at 1AD6h), stored at the emitted bytes' place.
NOTE_FIXUP_ITEMS:	call	SYMBOL_OBJ_ITEM	;@03887
	mov	si, ax	;@0388A
	mov	es, di	;@0388C
	call	SYMBOL_OBJ_ITEM	;@0388E
	mov	di, ax	;@03891
	xor	ch, ch	;@03893
	mov	bx, cx	;@03895
	shl	bx, 1	;@03897
	cmp	dh, 2	;@03899
	je	@@1	;@0389C
	add	bx, 40h	;@0389E
	test	word ptr ds:[OPTION_FLAGS], 100h	;@038A1
	je	@@1	;@038A7
	add	bx, 40h	;@038A9
@@1:	mov	cx, word ptr [bx+FIXUP_LOCATION_TYPES]	;@038AC
NOTE_FIXUP_AT:	xor	ax, ax	;@038B0
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@038B2
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@038B6
	add	bx, word ptr ds:[EMITTED_COUNT]	;@038BA
	adc	dx, ax	;@038BE
	add	bl, ch	;@038C0
	adc	bh, al	;@038C2
	adc	dx, ax	;@038C4
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@038C6
	and	ax, ax	;@038C9
	je	ERROR_EMIT_NO_SEGMENT	;@038CB
	call	far ptr NOTE_DATA_FIXUP	;@038CD
	pop	si	;@038D2
	pop	cx	;@038D3
	ret	;@038D4
NOTE_FIXUP_LISTED:	push	ax	;@038D5
	and	al, 7	;@038D6
	mov	byte ptr ds:[LIST_FIXUP_MARK], al	;@038D8
	mov	ax, di	;@038DB
	call	IS_EXTERNAL_SYMBOL	;@038DD
	pop	ax	;@038E0
	je	@@1	;@038E1
	or	byte ptr ds:[LIST_FIXUP_MARK], 8	;@038E3
@@1:	test	byte ptr ds:[PASS_FLAGS], 1	;@038E8
	je	NOTE_FIXUP_ITEMS_2	;@038ED
	ret	;@038EF
; ERROR_EMIT_NO_SEGMENT: "Code or data emission to undeclared segment" for a fixup.
ERROR_EMIT_NO_SEGMENT:	mov	cx, 30h	;@038F0
	call	ERROR_REPORT	;@038F3
	pop	si	;@038F6
	pop	cx	;@038F7
	ret	;@038F8
; NEW_DATA_HERE: a nested structure or union inside a structure being defined: a new data entry in
; the current data list at the location counter (NEW_DATA_ENTRY), then PUSH_STRUCTURE makes it the
; current data list (BL: STRUC_KIND, nonzero for a union).
NEW_DATA_HERE:	push	si	;@038F9
	push	bx	;@038FA
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@038FB
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@038FE
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03902
	call	far ptr NEW_DATA_ENTRY	;@03906
	pop	bx	;@0390B
	pop	si	;@0390C
; PUSH_STRUCTURE: a structure or union begins (OPEN_STRUCTURE, or nested through NEW_DATA_HERE): a
; block chained at STRUCTURE_STACK ([504Ch]) saves the enclosing state (data list, location
; counter, largest member size, union flag); then AX becomes the current data list, BL the union
; flag (STRUC_IS_UNION), the largest member size 0 and UNION_START_LOCATION the location counter;
; listed in the listing pass.
PUSH_STRUCTURE:	push	si	;@0390D
	mov	dx, ax	;@0390E
	mov	ax, 1	;@03910
	mov	cx, ax	;@03913
	call	far ptr ALLOC_BLOCK	;@03915
	mov	es, ax	;@0391A
	mov	cx, word ptr ds:[STRUCTURE_STACK]	;@0391C
	mov	word ptr es:[SSAVE_NEXT], cx	;@03920
	mov	word ptr ds:[STRUCTURE_STACK], ax	;@03925
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03928
	mov	word ptr es:[SSAVE_LIST], ax	;@0392B
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0392F
	mov	word ptr es:[SSAVE_LOC], ax	;@03932
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@03936
	mov	word ptr es:[SSAVE_LOC+2], ax	;@03939
	mov	ax, word ptr ds:[STRUC_MAX_MEMBER_SIZE]	;@0393D
	mov	word ptr es:[SSAVE_MAX], ax	;@03940
	mov	ax, word ptr ds:[STRUC_MAX_MEMBER_SIZE+2]	;@03944
	mov	word ptr es:[SSAVE_MAX+2], ax	;@03947
	mov	al, byte ptr ds:[STRUC_IS_UNION]	;@0394B
	mov	byte ptr es:[SSAVE_UNION], al	;@0394E
	mov	byte ptr ds:[STRUC_IS_UNION], bl	;@03952
	mov	word ptr ds:[CURRENT_DATA_LIST], dx	;@03956
	xor	ax, ax	;@0395A
	mov	word ptr ds:[STRUC_MAX_MEMBER_SIZE], ax	;@0395C
	mov	word ptr ds:[STRUC_MAX_MEMBER_SIZE+2], ax	;@0395F
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@03962
	mov	word ptr ds:[UNION_START_LOCATION], ax	;@03965
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@03968
	mov	word ptr ds:[UNION_START_LOCATION+2], ax	;@0396B
	pop	si	;@0396E
	test	byte ptr ds:[PASS_FLAGS], 10h	;@0396F
	jne	@@1	;@03974
	ret	;@03976
@@1:	jmp	LIST_LINE_LOCATION	;@03977
; ERROR_NO_SEGMENT_RET_2: return: a jump island placed after ERROR_NO_SEGMENT.
ERROR_NO_SEGMENT_RET_2:	ret	;@0397A
; FINISH_STRUCTURE: the innermost open structure or union (STRUCTURE_STACK; nothing when none)
; ends: its end placed (SEGMENT_MOVE_TO), the enclosing state restored from the block; for the
; outermost one, with debug information, its type item (NEW_OBJ_STRUC_TYPE or NEW_OBJ_UNION_TYPE)
; and name (NOTE_STRUC_DEBUG_NAME), and CURRENT_STRUCTURE cleared; for a nested one the location
; moved past its size ("Location counter overflow" on a carry); then END_DATA_STRUCTURE for the
; enclosing one.
FINISH_STRUCTURE:	mov	cx, word ptr ds:[STRUCTURE_STACK]	;@0397B
	jcxz	ERROR_NO_SEGMENT_RET_2	;@0397F
	test	byte ptr ds:[PASS_FLAGS], 1	;@03981
	je	@@2	;@03986
	push	word ptr ds:[LOCATION_COUNTER]	;@03988
	push	word ptr ds:[LOCATION_COUNTER+2]	;@0398C
	cmp	byte ptr ds:[STRUC_IS_UNION], 0	;@03990
	je	@@1	;@03995
	mov	ax, word ptr ds:[STRUC_MAX_MEMBER_SIZE]	;@03997
	add	word ptr ds:[LOCATION_COUNTER], ax	;@0399A
	mov	ax, word ptr ds:[STRUC_MAX_MEMBER_SIZE+2]	;@0399E
	add	word ptr ds:[LOCATION_COUNTER+2], ax	;@039A1
@@1:	call	LIST_LINE_LOCATION	;@039A5
	pop	word ptr ds:[LOCATION_COUNTER+2]	;@039A8
	pop	word ptr ds:[LOCATION_COUNTER]	;@039AC
@@2:	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@039B0
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@039B4
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@039B8
	push	si	;@039BB
	mov	si, bx	;@039BC
	mov	di, dx	;@039BE
	call	far ptr SEGMENT_MOVE_TO	;@039C0
	pop	si	;@039C5
	mov	es, word ptr ds:[STRUCTURE_STACK]	;@039C6
	mov	ax, word ptr es:[SSAVE_NEXT]	;@039CA
	mov	word ptr ds:[STRUCTURE_STACK], ax	;@039CE
	and	ax, ax	;@039D1
	jne	@@6	;@039D3
	test	byte ptr ds:[PASS_FLAGS], 1	;@039D5
	jne	@@5	;@039DA
	test	word ptr ds:[OPTION_FLAGS], 4000h	;@039DC
	je	@@5	;@039E2
	push	es	;@039E4
	push	si	;@039E5
	mov	es, word ptr ds:[CURRENT_STRUCTURE]	;@039E6
	call	STRUC_DATA_ITEM	;@039EA
	call	STRUCTURE_TYPE	;@039ED
	push	bx	;@039F0
	mov	es, word ptr ds:[CURRENT_STRUCTURE]	;@039F1
	push	es	;@039F5
	call	SYMBOL_NAME	;@039F6
	call	far ptr ADDRESS_HANDLE	;@039F9
	mov	bp, bx	;@039FE
	mov	si, word ptr ds:[STRUC_MAX_MEMBER_SIZE]	;@03A00
	mov	di, word ptr ds:[STRUC_MAX_MEMBER_SIZE+2]	;@03A04
	cmp	byte ptr ds:[STRUC_IS_UNION], 0	;@03A08
	je	@@3	;@03A0D
	call	far ptr NEW_OBJ_UNION_TYPE	;@03A0F
	jmp	short @@4	;@03A14
@@3:	call	far ptr NEW_OBJ_STRUC_TYPE	;@03A16
@@4:	pop	es	;@03A1B
	pop	bx	;@03A1C
	call	NOTE_STRUC_DEBUG_NAME	;@03A1D
	pop	si	;@03A20
	pop	es	;@03A21
	xor	ax, ax	;@03A22
@@5:	mov	word ptr ds:[CURRENT_STRUCTURE], ax	;@03A24
@@6:	mov	ax, word ptr es:[SSAVE_LIST]	;@03A27
	mov	word ptr ds:[CURRENT_DATA_LIST], ax	;@03A2B
	mov	al, byte ptr es:[SSAVE_UNION]	;@03A2E
	mov	byte ptr ds:[STRUC_IS_UNION], al	;@03A32
	and	al, al	;@03A35
	jne	@@7	;@03A37
	mov	ax, word ptr es:[SSAVE_LOC]	;@03A39
	sub	ax, word ptr es:[SSAVE_MAX]	;@03A3D
	mov	word ptr ds:[UNION_START_LOCATION], ax	;@03A42
	mov	ax, word ptr es:[SSAVE_LOC+2]	;@03A45
	sbb	ax, word ptr es:[SSAVE_MAX+2]	;@03A49
	mov	word ptr ds:[UNION_START_LOCATION+2], ax	;@03A4E
	jmp	short @@8	;@03A51
@@7:	mov	ax, word ptr es:[SSAVE_LOC]	;@03A53
	mov	word ptr ds:[UNION_START_LOCATION], ax	;@03A57
	mov	ax, word ptr es:[SSAVE_LOC+2]	;@03A5A
	mov	word ptr ds:[UNION_START_LOCATION+2], ax	;@03A5E
@@8:	mov	ax, word ptr es:[SSAVE_LOC]	;@03A61
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@03A65
	mov	ax, word ptr es:[SSAVE_LOC+2]	;@03A68
	mov	word ptr ds:[LOCATION_COUNTER+2], ax	;@03A6C
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@03A6F
	je	@@9	;@03A74
	mov	ax, word ptr ds:[STRUC_MAX_MEMBER_SIZE]	;@03A76
	add	word ptr ds:[LOCATION_COUNTER], ax	;@03A79
	mov	ax, word ptr ds:[STRUC_MAX_MEMBER_SIZE+2]	;@03A7D
	adc	word ptr ds:[LOCATION_COUNTER+2], ax	;@03A80
	jae	@@9	;@03A84
	mov	cx, 5Eh	;@03A86
	call	ERROR_REPORT	;@03A89
@@9:	mov	ax, word ptr es:[SSAVE_MAX]	;@03A8C
	mov	word ptr ds:[STRUC_MAX_MEMBER_SIZE], ax	;@03A90
	mov	ax, word ptr es:[SSAVE_MAX+2]	;@03A93
	mov	word ptr ds:[STRUC_MAX_MEMBER_SIZE+2], ax	;@03A97
	mov	ax, es	;@03A9A
	mov	dx, 1	;@03A9C
	call	far ptr FREE_BLOCK	;@03A9F
; END_DATA_STRUCTURE: in a structure, the largest member size kept (and a union's location put
; back to its start).
END_DATA_STRUCTURE:	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@03AA4
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03AA7
	sub	ax, word ptr ds:[UNION_START_LOCATION]	;@03AAB
	sbb	dx, word ptr ds:[UNION_START_LOCATION+2]	;@03AAF
	mov	cx, word ptr ds:[STRUC_MAX_MEMBER_SIZE]	;@03AB3
	sub	cx, ax	;@03AB7
	mov	cx, word ptr ds:[STRUC_MAX_MEMBER_SIZE+2]	;@03AB9
	sbb	cx, dx	;@03ABD
	jae	@@1	;@03ABF
	mov	word ptr ds:[STRUC_MAX_MEMBER_SIZE], ax	;@03AC1
	mov	word ptr ds:[STRUC_MAX_MEMBER_SIZE+2], dx	;@03AC4
@@1:	cmp	byte ptr ds:[STRUC_IS_UNION], 0	;@03AC8
	jne	@@2	;@03ACD
	ret	;@03ACF
@@2:	mov	ax, word ptr ds:[UNION_START_LOCATION]	;@03AD0
	mov	dx, word ptr ds:[UNION_START_LOCATION+2]	;@03AD3
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03AD7
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03ADB
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03ADF
	push	si	;@03AE2
	mov	si, bx	;@03AE3
	mov	di, dx	;@03AE5
	call	far ptr SEGMENT_MOVE_TO	;@03AE7
	pop	si	;@03AEC
	mov	ax, word ptr ds:[UNION_START_LOCATION]	;@03AED
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@03AF0
	mov	ax, word ptr ds:[UNION_START_LOCATION+2]	;@03AF3
	mov	word ptr ds:[LOCATION_COUNTER+2], ax	;@03AF6
	ret	;@03AF9
; NOTE_DOSSEG, NOTE_INCLUDELIB: in the last pass, the object items for DOSSEG and for INCLUDELIB
; (the library name at BX, CX long, copied into a handle block, ALLOC_HANDLE).
NOTE_DOSSEG:	test	byte ptr ds:[PASS_FLAGS], 3	;@03AFA
	jne	@@1	;@03AFF
	push	si	;@03B01
	call	far ptr NEW_OBJ_DOSSEG	;@03B02
	pop	si	;@03B07
@@1:	ret	;@03B08
NOTE_INCLUDELIB:	test	byte ptr ds:[PASS_FLAGS], 3	;@03B09
	jne	@@1	;@03B0E
	mov	ax, cx	;@03B10
	call	far ptr ALLOC_HANDLE	;@03B12
	push	si	;@03B17
	mov	si, bx	;@03B18
	push	cx	;@03B1A
	rep movsb	;@03B1B
	pop	cx	;@03B1D
	call	far ptr NEW_OBJ_INCLUDELIB	;@03B1E
	pop	si	;@03B23
@@1:	ret	;@03B24
; QDEBUG_DATA_FIXUP, QDEBUG_DATA_ENTRY: ?DEBUG C's debug entries (DEBUG_ENTRY_COMMENT,
; DEBUG_ENTRY_COMMENT_END), not in the listing-only pass or at the end of a pass (PASS_FLAGS bits
; 0, 1).
QDEBUG_DATA_FIXUP:	test	byte ptr ds:[PASS_FLAGS], 3	;@03B25
	jne	@@1	;@03B2A
	push	si	;@03B2C
	call	far ptr DEBUG_ENTRY_COMMENT	;@03B2D
	pop	si	;@03B32
@@1:	ret	;@03B33
QDEBUG_DATA_ENTRY:	test	byte ptr ds:[PASS_FLAGS], 3	;@03B34
	jne	@@1	;@03B39
	push	si	;@03B3B
	call	far ptr DEBUG_ENTRY_COMMENT_END	;@03B3C
	pop	si	;@03B41
@@1:	ret	;@03B42
; QDEBUG_B: the ?DEBUG option B.
QDEBUG_B:	test	byte ptr ds:[PASS_FLAGS], 3	;@03B43
	jne	@@1	;@03B48
	push	si	;@03B4A
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03B4B
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03B4E
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03B52
	call	far ptr DEBUG_ENTRY_BEGIN_SCOPE	;@03B56
	pop	si	;@03B5B
@@1:	ret	;@03B5C
; QDEBUG_E: the ?DEBUG option E.
QDEBUG_E:	test	byte ptr ds:[PASS_FLAGS], 3	;@03B5D
	jne	@@1	;@03B62
	push	si	;@03B64
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03B65
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03B69
	call	far ptr DEBUG_ENTRY_END_SCOPE	;@03B6D
	pop	si	;@03B72
@@1:	ret	;@03B73
; NOTE_QDEBUG_SYMBOL, NOTE_QDEBUG_LINE: the debug entries ?DEBUG F and ?DEBUG L ask for (not in
; the listing-only pass or at a pass's end, PASS_FLAGS bits 0, 1): for F a label's local symbol, a
; debug entry of kind 6 (DEBUG_ENTRY_LOCALS) like NOTE_LABEL_DEBUG_ENTRY's: the label ES's name,
; the numbers BX and CH, its offset and the items of its segment DI and group; for L the line AX
; at the location counter in the current segment (nothing outside one), through
; STREAM_NOTE_QDEBUG_LINE.
NOTE_QDEBUG_SYMBOL:	test	byte ptr ds:[PASS_FLAGS], 3	;@03B74
	jne	@@1	;@03B79
	push	si	;@03B7B
	push	ax	;@03B7C
	push	dx	;@03B7D
	push	cx	;@03B7E
	push	di	;@03B7F
	call	SYMBOL_NAME	;@03B80
	mov	bp, bx	;@03B83
	call	far ptr ADDRESS_HANDLE	;@03B85
	pop	di	;@03B8A
	pop	dx	;@03B8B
	mov	ch, dh	;@03B8C
	push	ax	;@03B8E
	push	cx	;@03B8F
	mov	es, di	;@03B90
	call	SEGMENT_AND_GROUP	;@03B92
	mov	dx, cx	;@03B95
	mov	bx, ax	;@03B97
	pop	cx	;@03B99
	pop	ax	;@03B9A
	pop	di	;@03B9B
	pop	si	;@03B9C
	call	far ptr DEBUG_ENTRY_LOCALS	;@03B9D
	pop	si	;@03BA2
@@1:	ret	;@03BA3
NOTE_QDEBUG_LINE:	test	byte ptr ds:[PASS_FLAGS], 3	;@03BA4
	jne	@@1	;@03BA9
	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@03BAB
	jcxz	@@1	;@03BAF
	push	ax	;@03BB1
	mov	es, cx	;@03BB2
	call	SEGMENT_AND_GROUP	;@03BB4
	mov	bp, cx	;@03BB7
	mov	cx, ax	;@03BB9
	pop	di	;@03BBB
	mov	ax, dx	;@03BBC
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03BBE
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03BC2
	push	si	;@03BC6
	call	far ptr STREAM_NOTE_QDEBUG_LINE	;@03BC7
	pop	si	;@03BCC
@@1:	ret	;@03BCD
; NOTE_DEPENDENCY, NOTE_MODULE: in the last pass, the object items for a source file's
; dependency record and for the module (THEADR).
NOTE_DEPENDENCY:	test	byte ptr ds:[PASS_FLAGS], 3	;@03BCE
	jne	@@1	;@03BD3
	push	si	;@03BD5
	call	far ptr NEW_OBJ_DEPENDENCY	;@03BD6
	pop	si	;@03BDB
@@1:	ret	;@03BDC
; NOTE_DUP_START, NOTE_DUP_END: a DUP block's start (its count, listed) and end in the segment's
; data stream ("Code or data emission to undeclared segment" outside one).
NOTE_DUP_START:	push	si	;@03BDD
	mov	si, ax	;@03BDE
	mov	di, cx	;@03BE0
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03BE2
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03BE6
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03BEA
	and	ax, ax	;@03BED
	jne	@@1	;@03BEF
	mov	cx, 30h	;@03BF1
	call	ERROR_REPORT	;@03BF4
	jmp	short @@4	;@03BF7
@@1:	push	si	;@03BF9
	push	di	;@03BFA
	test	byte ptr ds:[PASS_FLAGS], 10h	;@03BFB
	je	@@2	;@03C00
	push	ax	;@03C02
	push	bx	;@03C03
	push	dx	;@03C04
	push	si	;@03C05
	push	di	;@03C06
	call	LIST_LINE_LOCATION	;@03C07
	pop	dx	;@03C0A
	pop	ax	;@03C0B
	push	ax	;@03C0C
	push	dx	;@03C0D
	call	far ptr LIST_DUP_COUNT	;@03C0E
	pop	di	;@03C13
	pop	si	;@03C14
	pop	dx	;@03C15
	pop	bx	;@03C16
	pop	cx	;@03C17
	mov	ax, 0FFFFh	;@03C18
	test	byte ptr ds:[PASS_FLAGS], 1	;@03C1B
	jne	@@3	;@03C20
	mov	ax, cx	;@03C22
@@2:	call	far ptr NEW_DUP_ENTRY	;@03C24
@@3:	pop	di	;@03C29
	pop	si	;@03C2A
	mov	bx, ax	;@03C2B
	mov	ax, 1	;@03C2D
	mov	cx, ax	;@03C30
	call	far ptr ALLOC_BLOCK	;@03C32
	mov	es, ax	;@03C37
	mov	cx, word ptr ds:[DUP_STACK]	;@03C39
	mov	word ptr es:[DSAVE_NEXT], cx	;@03C3D
	mov	word ptr ds:[DUP_STACK], ax	;@03C42
	mov	word ptr es:[DSAVE_COUNT], si	;@03C45
	mov	word ptr es:[DSAVE_COUNT+2], di	;@03C4A
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03C4F
	mov	word ptr es:[DSAVE_LIST], ax	;@03C52
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@03C56
	mov	word ptr es:[DSAVE_LOC], ax	;@03C59
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@03C5D
	mov	word ptr es:[DSAVE_LOC+2], ax	;@03C60
	mov	word ptr ds:[CURRENT_DATA_LIST], bx	;@03C64
	xor	ax, ax	;@03C68
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@03C6A
	mov	word ptr ds:[LOCATION_COUNTER+2], ax	;@03C6D
@@4:	pop	si	;@03C70
	ret	;@03C71
; NOTE_DUP_END: a DUP block's end: the outer data list back from DUP_STACK, the location set past
; count times
; the block's size ("Location counter overflow" checked); outside a segment "Code or data emission
; ...".
NOTE_DUP_END:	push	si	;@03C72
	cmp	word ptr ds:[CURRENT_DATA_LIST], 0	;@03C73
	jne	@@1	;@03C78
	mov	cx, 30h	;@03C7A
	call	ERROR_REPORT	;@03C7D
	pop	si	;@03C80
	ret	;@03C81
@@1:	test	byte ptr ds:[PASS_FLAGS], 10h	;@03C82
	je	@@2	;@03C87
	call	far ptr LIST_CLOSE_PAREN	;@03C89
@@2:	mov	cx, word ptr ds:[DUP_STACK]	;@03C8E
	jcxz	@@6	;@03C92
	mov	es, cx	;@03C94
	mov	ax, word ptr es:[DSAVE_NEXT]	;@03C96
	mov	word ptr ds:[DUP_STACK], ax	;@03C9A
	mov	ax, word ptr es:[DSAVE_LIST]	;@03C9D
	mov	word ptr ds:[CURRENT_DATA_LIST], ax	;@03CA1
	mov	bx, word ptr es:[DSAVE_COUNT]	;@03CA4
	mov	cx, word ptr es:[DSAVE_COUNT+2]	;@03CA9
	mov	si, word ptr ds:[LOCATION_COUNTER]	;@03CAE
	mov	di, word ptr ds:[LOCATION_COUNTER+2]	;@03CB2
	call	MUL_32_RESULT	;@03CB6
	jb	@@3	;@03CB9
	and	cx, cx	;@03CBB
	jne	@@4	;@03CBD
	add	bx, word ptr es:[DSAVE_LOC]	;@03CBF
	mov	cx, word ptr es:[DSAVE_LOC+2]	;@03CC4
	jae	@@5	;@03CC9
	inc	cx	;@03CCB
	je	@@3	;@03CCC
	call	SEGMENT_IS_32	;@03CCE
	jne	@@5	;@03CD1
@@3:	push	bx	;@03CD3
	push	cx	;@03CD4
	call	WARN_LOCATION_OVERFLOW	;@03CD5
	pop	cx	;@03CD8
	pop	bx	;@03CD9
	jmp	short @@5	;@03CDA
@@4:	add	bx, word ptr es:[DSAVE_LOC]	;@03CDC
	adc	cx, word ptr es:[DSAVE_LOC+2]	;@03CE1
	jb	@@3	;@03CE6
	call	SEGMENT_IS_32	;@03CE8
	je	@@3	;@03CEB
@@5:	mov	word ptr ds:[LOCATION_COUNTER], bx	;@03CED
	mov	word ptr ds:[LOCATION_COUNTER+2], cx	;@03CF1
	mov	ax, es	;@03CF5
	mov	dx, 1	;@03CF7
	call	far ptr FREE_BLOCK	;@03CFA
	jmp	short @@7	;@03CFF
@@6:	mov	ax, cx	;@03D01
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@03D03
	mov	word ptr ds:[LOCATION_COUNTER+2], ax	;@03D06
	mov	word ptr ds:[CURRENT_DATA_LIST], ax	;@03D09
@@7:	pop	si	;@03D0C
	ret	;@03D0D
; OPEN_PROCEDURE, CLOSE_PROCEDURE: a procedure begins or ends. OPEN_PROCEDURE: AX the procedure
; symbol; the scope's start line noted, the enclosing procedure's state (USES, local and argument
; sizes, language) pushed on PROC_STACK, or with none open the local debug scope ended
; (END_LOCAL_SCOPE); the state cleared for the new one, then SET_CURRENT_PROC.
; CLOSE_PROCEDURE: its debug scope ended and its label recorded (NOTE_PROC_LABEL), the enclosing
; state back.
OPEN_PROCEDURE:	mov	bx, ax	;@03D0E
	mov	ax, word ptr ds:[LINE_SOURCE]	;@03D10
	mov	word ptr ds:[SCOPE_START_SOURCE], ax	;@03D13
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@03D16
	mov	word ptr ds:[SCOPE_START_LINE], ax	;@03D19
	mov	cx, word ptr ds:[CURRENT_PROC]	;@03D1C
	jcxz	@@1	;@03D20
	mov	ax, 2	;@03D22
	mov	cx, ax	;@03D25
	call	far ptr ALLOC_BLOCK	;@03D27
	mov	es, ax	;@03D2C
	mov	cx, word ptr ds:[PROC_STACK]	;@03D2E
	mov	word ptr es:[PSAVE_NEXT], cx	;@03D32
	mov	word ptr ds:[PROC_STACK], ax	;@03D37
	mov	ax, word ptr ds:[CURRENT_PROC]	;@03D3A
	mov	word ptr es:[PSAVE_PROC], ax	;@03D3D
	mov	ax, word ptr ds:[LOCAL_SCOPE_PROC]	;@03D41
	mov	word ptr es:[PSAVE_SCOPE], ax	;@03D44
	mov	al, byte ptr ds:[USES_COUNT]	;@03D48
	mov	byte ptr es:[PSAVE_USES], al	;@03D4B
	xor	ah, ah	;@03D4F
	push	si	;@03D51
	mov	si, USES_REGISTERS	;@03D52
	mov	di, 10h	;@03D55
	mov	cx, ax	;@03D58
	rep movsw	;@03D5A
	pop	si	;@03D5C
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@03D5D
	mov	word ptr es:[PSAVE_LOCALS], ax	;@03D60
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE+2]	;@03D64
	mov	word ptr es:[PSAVE_LOCALS+2], ax	;@03D67
	mov	ax, word ptr ds:[PROC_ARG_SIZE]	;@03D6B
	mov	word ptr es:[PSAVE_ARGS], ax	;@03D6E
	mov	ax, word ptr ds:[PROC_ARG_SIZE+2]	;@03D72
	mov	word ptr es:[PSAVE_ARGS+2], ax	;@03D75
	mov	al, byte ptr ds:[PROC_LANGUAGE_FLAGS]	;@03D79
	mov	byte ptr es:[PSAVE_LANG], al	;@03D7C
	jmp	short @@2	;@03D80
@@1:	push	bx	;@03D82
	call	END_LOCAL_SCOPE	;@03D83
	pop	bx	;@03D86
@@2:	xor	ax, ax	;@03D87
	mov	byte ptr ds:[USES_COUNT], al	;@03D89
	mov	word ptr ds:[PROC_ARG_SIZE], ax	;@03D8C
	mov	word ptr ds:[PROC_ARG_SIZE+2], ax	;@03D8F
	mov	word ptr ds:[PROC_LOCAL_SIZE], ax	;@03D92
	mov	word ptr ds:[PROC_LOCAL_SIZE+2], ax	;@03D95
	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]	;@03D98
	and	al, 30h	;@03D9B
	or	al, byte ptr ds:[MODEL_PROLOG_TYPE]	;@03D9D
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], al	;@03DA1
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], 20h	;@03DA4
	mov	ax, bx	;@03DA9
; SET_CURRENT_PROC: make AX the open procedure ([5196h]), noting whether it is far.
SET_CURRENT_PROC:	mov	word ptr ds:[CURRENT_PROC], ax	;@03DAB
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], 0EFh	;@03DAE
	call	IS_FAR_PROC	;@03DB3
	jne	@@1	;@03DB6
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@03DB8
; SET_LOCAL_SCOPE_PROC: make AX the symbol that scopes local symbols (LOCAL_SCOPE_PROC): a
; procedure, or outside one a label (NAMED_COLON); with debug information (not in PASS_FLAGS bits
; 0, 1) a scope-begin debug entry of kind 4 (DEBUG_ENTRY_BEGIN_SCOPE: CURRENT_DATA_LIST and the
; location counter). SET_CURRENT_PROC ends in it.
SET_LOCAL_SCOPE_PROC	label	near
@@1:	mov	word ptr ds:[LOCAL_SCOPE_PROC], ax	;@03DBD
	test	byte ptr ds:[PASS_FLAGS], 1	;@03DC0
	jne	@@2	;@03DC5
	test	word ptr ds:[OPTION_FLAGS], 4000h	;@03DC7
	jne	@@3	;@03DCD
@@2:	ret	;@03DCF
@@3:	test	byte ptr ds:[PASS_FLAGS], 2	;@03DD0
	jne	@@2	;@03DD5
	push	si	;@03DD7
	push	es	;@03DD8
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03DD9
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03DDC
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03DE0
	call	far ptr DEBUG_ENTRY_BEGIN_SCOPE	;@03DE4
	pop	es	;@03DE9
	pop	si	;@03DEA
	ret	;@03DEB
; CLOSE_PROCEDURE: a procedure ends: its local debug scope ended (END_LOCAL_SCOPE) and its
; label recorded with its final type (NOTE_PROC_LABEL); then the enclosing one's state
; (CURRENT_PROC and its far flag, LOCAL_SCOPE_PROC, USES, local and argument sizes, language) back
; from PROC_STACK, or with none open the procedure state cleared.
CLOSE_PROCEDURE:	call	END_LOCAL_SCOPE	;@03DEC
	push	si	;@03DEF
	call	NOTE_PROC_LABEL	;@03DF0
	pop	si	;@03DF3
	mov	cx, word ptr ds:[PROC_STACK]	;@03DF4
	jcxz	@@2	;@03DF8
	push	cx	;@03DFA
	mov	es, cx	;@03DFB
	mov	ax, word ptr es:[PSAVE_NEXT]	;@03DFD
	mov	word ptr ds:[PROC_STACK], ax	;@03E01
	mov	ax, word ptr es:[PSAVE_PROC]	;@03E04
	mov	word ptr ds:[CURRENT_PROC], ax	;@03E08
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], 0EFh	;@03E0B
	and	ax, ax	;@03E10
	je	@@1	;@03E12
	call	IS_FAR_PROC	;@03E14
	jne	@@1	;@03E17
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@03E19
@@1:	mov	ax, word ptr es:[PSAVE_SCOPE]	;@03E1E
	mov	word ptr ds:[LOCAL_SCOPE_PROC], ax	;@03E22
	mov	al, byte ptr es:[PSAVE_USES]	;@03E25
	mov	byte ptr ds:[USES_COUNT], al	;@03E29
	xor	ah, ah	;@03E2C
	push	si	;@03E2E
	push	es	;@03E2F
	pop	ds	;@03E30
	push	ss	;@03E31
	pop	es	;@03E32
	mov	si, 10h	;@03E33
	mov	di, USES_REGISTERS	;@03E36
	mov	cx, ax	;@03E39
	rep movsw	;@03E3B
	push	ds	;@03E3D
	pop	es	;@03E3E
	push	ss	;@03E3F
	pop	ds	;@03E40
	pop	si	;@03E41
	mov	ax, word ptr es:[PSAVE_LOCALS]	;@03E42
	mov	word ptr ds:[PROC_LOCAL_SIZE], ax	;@03E46
	mov	ax, word ptr es:[PSAVE_LOCALS+2]	;@03E49
	mov	word ptr ds:[PROC_LOCAL_SIZE+2], ax	;@03E4D
	mov	ax, word ptr es:[PSAVE_ARGS]	;@03E50
	mov	word ptr ds:[PROC_ARG_SIZE], ax	;@03E54
	mov	ax, word ptr es:[PSAVE_ARGS+2]	;@03E57
	mov	word ptr ds:[PROC_ARG_SIZE+2], ax	;@03E5B
	mov	al, byte ptr es:[PSAVE_LANG]	;@03E5E
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], al	;@03E62
	pop	ax	;@03E65
	mov	dx, 2	;@03E66
	call	far ptr FREE_BLOCK	;@03E69
	ret	;@03E6E
@@2:	xor	ax, ax	;@03E6F
	mov	word ptr ds:[CURRENT_PROC], ax	;@03E71
	mov	byte ptr ds:[USES_COUNT], al	;@03E74
	mov	word ptr ds:[PROC_ARG_SIZE], ax	;@03E77
	mov	word ptr ds:[PROC_ARG_SIZE+2], ax	;@03E7A
	mov	word ptr ds:[PROC_LOCAL_SIZE], ax	;@03E7D
	mov	word ptr ds:[PROC_LOCAL_SIZE+2], ax	;@03E80
	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]	;@03E83
	and	al, 30h	;@03E86
	or	al, byte ptr ds:[MODEL_PROLOG_TYPE]	;@03E88
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], al	;@03E8C
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], 0CFh	;@03E8F
	ret	;@03E94
; END_LOCAL_SCOPE: the local scope of LOCAL_SCOPE_PROC (a procedure, or a label) ends: with debug
; information (/zi, not in PASS_FLAGS bits 0, 1) a scope-end debug entry (DEBUG_ENTRY_END_SCOPE,
; kind 5) at the location counter, or at its own segment's location when that is not the current
; segment; LOCAL_SCOPE_PROC ([515Ch]) then cleared. The counterpart of SET_LOCAL_SCOPE_PROC's
; scope-begin entry. (formerly NOTE_PROC_START_FIXUP).
END_LOCAL_SCOPE:	cmp	word ptr ds:[LOCAL_SCOPE_PROC], 0	;@03E95
	je	@@3	;@03E9A
	test	word ptr ds:[OPTION_FLAGS], 4000h	;@03E9C
	je	@@3	;@03EA2
	test	byte ptr ds:[PASS_FLAGS], 3	;@03EA4
	jne	@@3	;@03EA9
	push	si	;@03EAB
	push	es	;@03EAC
	mov	es, word ptr ds:[LOCAL_SCOPE_PROC]	;@03EAD
	call	SYMBOL_SEGMENT	;@03EB1
	cmp	ax, word ptr ds:[CURRENT_SEGMENT]	;@03EB4
	je	@@1	;@03EB8
	mov	es, ax	;@03EBA
	push	es	;@03EBC
	call	SEGMENT_AND_GROUP	;@03EBD
	pop	es	;@03EC0
	push	ax	;@03EC1
	call	SEGMENT_LOCATION	;@03EC2
	mov	bx, ax	;@03EC5
	pop	ax	;@03EC7
	jmp	short @@2	;@03EC8
@@1:	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@03ECA
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03ECE
@@2:	call	far ptr DEBUG_ENTRY_END_SCOPE	;@03ED2
	pop	es	;@03ED7
	pop	si	;@03ED8
@@3:	mov	word ptr ds:[LOCAL_SCOPE_PROC], 0	;@03ED9
	ret	;@03EDF
; NOTE_PROC_LABEL: a procedure's label: listed, its type (with its frame) and location, then
; NOTE_LABEL_DEFINED.
NOTE_PROC_LABEL:	test	byte ptr ds:[PASS_FLAGS], 10h	;@03EE0
	je	@@1	;@03EE5
	call	LIST_LINE_LOCATION	;@03EE7
@@1:	test	byte ptr ds:[PASS_FLAGS], 3	;@03EEA
	jne	@@2	;@03EEF
	mov	ax, word ptr ds:[CURRENT_PROC]	;@03EF1
	and	ax, ax	;@03EF4
	je	@@2	;@03EF6
	mov	es, ax	;@03EF8
	call	SYMBOL_KIND	;@03EFA
	mov	bl, al	;@03EFD
	mov	ax, di	;@03EFF
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 10h	;@03F01
	jne	@@3	;@03F06
	jmp	short @@4	;@03F08
@@2:	ret	;@03F0A
@@3:	mov	cx, word ptr ds:[PROC_ARG_SIZE]	;@03F0B
	or	cx, word ptr ds:[PROC_ARG_SIZE+2]	;@03F0F
	or	cx, word ptr ds:[PROC_LOCAL_SIZE]	;@03F13
	or	cx, word ptr ds:[PROC_LOCAL_SIZE+2]	;@03F17
	je	@@4	;@03F1B
	call	DEBUG_TYPE_FAR	;@03F1D
	jmp	short @@5	;@03F20
@@4:	call	DEBUG_TYPE_2	;@03F22
@@5:	push	bx	;@03F25
	call	LABEL_LOCATION	;@03F26
	pop	bx	;@03F29
	jmp	NOTE_LABEL_DEFINED	;@03F2A
; NOTE_MODULE: unless PASS_FLAGS bit 0 is set, the module's object item (NEW_OBJ_MODULE) for the
; name AX.
NOTE_MODULE:	test	byte ptr ds:[PASS_FLAGS], 1	;@03F2D
	jne	@@1	;@03F32
	push	si	;@03F34
	call	far ptr ADDRESS_HANDLE	;@03F35
	call	far ptr NEW_OBJ_MODULE	;@03F3A
	pop	si	;@03F3F
@@1:	ret	;@03F40
; SET_LOCATION: ORG: move the location counter to DX:AX ("Location counter overflow" past 64K in
; a 16-bit segment).
SET_LOCATION:	mov	cx, word ptr ds:[CURRENT_DATA_LIST]	;@03F41
	jcxz	@@4	;@03F45
	test	byte ptr ds:[PASS_FLAGS], 1	;@03F47
	jne	@@1	;@03F4C
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@03F4E
	jne	@@1	;@03F53
	push	si	;@03F55
	push	ax	;@03F56
	push	dx	;@03F57
	mov	bx, ax	;@03F58
	mov	ax, cx	;@03F5A
	call	far ptr SEGMENT_ORG_ENTRY	;@03F5C
	pop	dx	;@03F61
	pop	ax	;@03F62
	pop	si	;@03F63
	test	byte ptr ds:[PASS_FLAGS], 0Ah	;@03F64
	jne	@@1	;@03F69
	or	byte ptr ds:[LINE_STATUS_FLAGS], 9	;@03F6B
@@1:	push	si	;@03F70
	mov	si, word ptr ds:[LOCATION_COUNTER]	;@03F71
	mov	di, word ptr ds:[LOCATION_COUNTER+2]	;@03F75
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@03F79
	mov	word ptr ds:[LOCATION_COUNTER+2], dx	;@03F7C
	and	dx, dx	;@03F80
	je	@@2	;@03F82
	mov	bx, ax	;@03F84
	call	SEGMENT_IS_32	;@03F86
	mov	ax, bx	;@03F89
	jne	@@2	;@03F8B
	push	dx	;@03F8D
	mov	cx, 5Eh	;@03F8E
	call	ERROR_REPORT	;@03F91
	pop	dx	;@03F94
@@2:	test	byte ptr ds:[PASS_FLAGS], 1	;@03F95
	jne	@@3	;@03F9A
	mov	bx, ax	;@03F9C
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@03F9E
	call	far ptr SEGMENT_MOVE_TO	;@03FA1
@@3:	pop	si	;@03FA6
	ret	;@03FA7
@@4:	test	word ptr ds:[MODE_FLAGS], 1000h	;@03FA8
	jne	@@5	;@03FAE
	ret	;@03FB0
@@5:	mov	cx, 30h	;@03FB1
	jmp	ERROR_REPORT	;@03FB4
; SWITCH_SEGMENT: make AX the current segment, nested in the old one: the old one's location saved
; (SEGMENT_SAVE_LOCATION) and the old segment pushed on SEGMENT_STACK for CLOSE_SEGMENT; the new
; one's location and data list (CURRENT_DATA_LIST) taken; listed in the listing pass.
SWITCH_SEGMENT:	mov	bx, ax	;@03FB7
	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@03FB9
	jcxz	@@1	;@03FBD
	mov	es, cx	;@03FBF
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@03FC1
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@03FC4
	call	SEGMENT_SAVE_LOCATION	;@03FC8
	mov	ax, 1	;@03FCB
	mov	cx, ax	;@03FCE
	call	far ptr ALLOC_BLOCK	;@03FD0
	mov	es, ax	;@03FD5
	mov	cx, word ptr ds:[SEGMENT_STACK]	;@03FD7
	mov	word ptr es:[GSAVE_NEXT], cx	;@03FDB
	mov	word ptr ds:[SEGMENT_STACK], ax	;@03FE0
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@03FE3
	mov	word ptr es:[GSAVE_SEG], ax	;@03FE6
@@1:	mov	word ptr ds:[CURRENT_SEGMENT], bx	;@03FEA
	mov	es, bx	;@03FEE
	call	SEGMENT_LOCATION	;@03FF0
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@03FF3
	mov	word ptr ds:[LOCATION_COUNTER+2], dx	;@03FF6
	call	SEGMENT_AND_GROUP	;@03FFA
	mov	word ptr ds:[CURRENT_DATA_LIST], ax	;@03FFD
	test	byte ptr ds:[PASS_FLAGS], 10h	;@04000
	jne	SWITCH_SEGMENT_TO_LIST_LINE_LOCATION	;@04005
	ret	;@04007
; SWITCH_SEGMENT_TO_LIST_LINE_LOCATION: go on at LIST_LINE_LOCATION: a jump island placed after SWITCH_SEGMENT.
SWITCH_SEGMENT_TO_LIST_LINE_LOCATION:	jmp	LIST_LINE_LOCATION	;@04008
; CLOSE_SEGMENT: end the current segment: its location saved, the enclosing one restored.
CLOSE_SEGMENT:	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@0400B
	jcxz	@@3	;@0400F
	mov	es, word ptr ds:[CURRENT_SEGMENT]	;@04011
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@04015
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@04018
	call	SEGMENT_SAVE_LOCATION	;@0401C
	test	byte ptr ds:[PASS_FLAGS], 10h	;@0401F
	je	@@1	;@04024
	call	LIST_LINE_LOCATION	;@04026
@@1:	mov	cx, word ptr ds:[CURRENT_DATA_LIST]	;@04029
	jcxz	@@5	;@0402D
	test	byte ptr ds:[PASS_FLAGS], 1	;@0402F
	jne	@@2	;@04034
	push	si	;@04036
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@04037
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@0403B
	mov	ax, cx	;@0403F
	mov	si, bx	;@04041
	mov	di, dx	;@04043
	call	far ptr SEGMENT_MOVE_TO	;@04045
	pop	si	;@0404A
@@2:	mov	cx, word ptr ds:[SEGMENT_STACK]	;@0404B
	jcxz	@@4	;@0404F
	mov	es, cx	;@04051
	mov	ax, word ptr es:[GSAVE_NEXT]	;@04053
	mov	word ptr ds:[SEGMENT_STACK], ax	;@04057
	mov	ax, word ptr es:[GSAVE_SEG]	;@0405A
	mov	word ptr ds:[CURRENT_SEGMENT], ax	;@0405E
	mov	ax, cx	;@04061
	mov	dx, 1	;@04063
	call	far ptr FREE_BLOCK	;@04066
	mov	es, word ptr ds:[CURRENT_SEGMENT]	;@0406B
	call	SEGMENT_LOCATION	;@0406F
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@04072
	mov	word ptr ds:[LOCATION_COUNTER+2], dx	;@04075
	call	SEGMENT_AND_GROUP	;@04079
	mov	word ptr ds:[CURRENT_DATA_LIST], ax	;@0407C
@@3:	ret	;@0407F
@@4:	mov	ax, cx	;@04080
	mov	word ptr ds:[CURRENT_DATA_LIST], ax	;@04082
	mov	word ptr ds:[CURRENT_SEGMENT], ax	;@04085
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@04088
	mov	word ptr ds:[LOCATION_COUNTER+2], ax	;@0408B
	ret	;@0408E
@@5:	mov	cx, 30h	;@0408F
	jmp	ERROR_REPORT	;@04092
; EMIT_OVERRIDE_BYTE, EMIT_PREFIX_BYTE, EMIT_SIZE_PREFIX_BYTE: EMIT_BYTE for a prefix byte AL,
; listed in the listing pass with its own mark (fixup mark cleared): a segment override followed
; by ":" (LIST_SEGMENT_PREFIX), an instruction prefix (ENC_PREFIX) by ">" (LIST_REP_PREFIX), an
; operand- or address-size prefix (66h, 67h) by "|" (LIST_SIZE_PREFIX). (formerly EMIT_BYTE_2,
; EMIT_PREFIX_BYTE, EMIT_SIZE_PREFIX_BYTE).
EMIT_OVERRIDE_BYTE:	mov	bx, word ptr ds:[EMITTED_COUNT]	;@04095
	mov	byte ptr [bx+EMITTED_BYTES], al	;@04099
	inc	word ptr ds:[EMITTED_COUNT]	;@0409D
	test	byte ptr ds:[PASS_FLAGS], 10h	;@040A1
	jne	@@1	;@040A6
	ret	;@040A8
@@1:	push	es	;@040A9
	push	si	;@040AA
	push	cx	;@040AB
	mov	al, byte ptr [bx+EMITTED_BYTES]	;@040AC
	mov	byte ptr ds:[LIST_FIXUP_MARK], 0	;@040B0
	call	far ptr LIST_SEGMENT_PREFIX	;@040B5
	pop	cx	;@040BA
	pop	si	;@040BB
	pop	es	;@040BC
	ret	;@040BD
EMIT_PREFIX_BYTE:	mov	bx, word ptr ds:[EMITTED_COUNT]	;@040BE
	mov	byte ptr [bx+EMITTED_BYTES], al	;@040C2
	inc	word ptr ds:[EMITTED_COUNT]	;@040C6
	test	byte ptr ds:[PASS_FLAGS], 10h	;@040CA
	jne	@@1	;@040CF
	ret	;@040D1
@@1:	push	es	;@040D2
	push	si	;@040D3
	push	cx	;@040D4
	mov	al, byte ptr [bx+EMITTED_BYTES]	;@040D5
	mov	byte ptr ds:[LIST_FIXUP_MARK], 0	;@040D9
	call	far ptr LIST_REP_PREFIX	;@040DE
	pop	cx	;@040E3
	pop	si	;@040E4
	pop	es	;@040E5
	ret	;@040E6
EMIT_SIZE_PREFIX_BYTE:	mov	bx, word ptr ds:[EMITTED_COUNT]	;@040E7
	mov	byte ptr [bx+EMITTED_BYTES], al	;@040EB
	inc	word ptr ds:[EMITTED_COUNT]	;@040EF
	test	byte ptr ds:[PASS_FLAGS], 10h	;@040F3
	jne	@@1	;@040F8
	ret	;@040FA
@@1:	push	es	;@040FB
	push	si	;@040FC
	push	cx	;@040FD
	mov	al, byte ptr [bx+EMITTED_BYTES]	;@040FE
	mov	byte ptr ds:[LIST_FIXUP_MARK], 0	;@04102
	call	far ptr LIST_SIZE_PREFIX	;@04107
	pop	cx	;@0410C
	pop	si	;@0410D
	pop	es	;@0410E
	ret	;@0410F
; EMIT_BYTE: add AL to the current line's code bytes (5050h on, [504Eh] of them), listing it
; when the listing wants code.
EMIT_BYTE:	mov	bx, word ptr ds:[EMITTED_COUNT]	;@04110
	mov	byte ptr [bx+EMITTED_BYTES], al	;@04114
	inc	word ptr ds:[EMITTED_COUNT]	;@04118
	test	byte ptr ds:[PASS_FLAGS], 10h	;@0411C
	jne	@@1	;@04121
	ret	;@04123
@@1:	push	ax	;@04124
	mov	ax, 1	;@04125
	call	LIST_EMITTED	;@04128
	pop	ax	;@0412B
	ret	;@0412C
	db	90h	; a NOP to an even address (inferred: EVEN in Borland's source; here EVEN gives the same byte but warns, the segment being byte-aligned)	;@0412D
; EMIT_WORD, EMIT_DWORD, EMIT_3WORDS, EMIT_BYTES: add AX (and CX, DI) or the CX bytes at BX to
; the line's code bytes, listing them when the listing wants code.
EMIT_WORD:	mov	bx, word ptr ds:[EMITTED_COUNT]	;@0412E
	mov	word ptr [bx+EMITTED_BYTES], ax	;@04132
	add	word ptr ds:[EMITTED_COUNT], 2	;@04136
	test	byte ptr ds:[PASS_FLAGS], 10h	;@0413B
	jne	@@1	;@04140
	ret	;@04142
@@1:	mov	ax, 2	;@04143
	jmp	LIST_EMITTED	;@04146
	db	90h	; a NOP to an even address (inferred: EVEN in Borland's source; here EVEN gives the same byte but warns, the segment being byte-aligned)	;@04149
EMIT_DWORD:	mov	bx, word ptr ds:[EMITTED_COUNT]	;@0414A
	mov	word ptr [bx+EMITTED_BYTES], ax	;@0414E
	mov	word ptr [bx+EMITTED_BYTES+2], cx	;@04152
	add	word ptr ds:[EMITTED_COUNT], 4	;@04156
	test	byte ptr ds:[PASS_FLAGS], 10h	;@0415B
	jne	@@1	;@04160
	ret	;@04162
@@1:	mov	ax, 4	;@04163
	jmp	LIST_EMITTED	;@04166
EMIT_3WORDS:	mov	bx, word ptr ds:[EMITTED_COUNT]	;@04169
	mov	word ptr [bx+EMITTED_BYTES], ax	;@0416D
	mov	word ptr [bx+EMITTED_BYTES+2], cx	;@04171
	mov	word ptr [bx+EMITTED_BYTES+4], di	;@04175
	add	word ptr ds:[EMITTED_COUNT], 6	;@04179
	test	byte ptr ds:[PASS_FLAGS], 10h	;@0417E
	jne	@@1	;@04183
	ret	;@04185
@@1:	mov	ax, 6	;@04186
	jmp	LIST_EMITTED	;@04189
EMIT_BYTES:	push	es	;@0418C
	push	ss	;@0418D
	pop	es	;@0418E
	mov	di, EMITTED_BYTES	;@0418F
	add	di, word ptr ds:[EMITTED_COUNT]	;@04192
	add	word ptr ds:[EMITTED_COUNT], cx	;@04196
	mov	ax, cx	;@0419A
	push	si	;@0419C
	mov	si, bx	;@0419D
	rep movsb	;@0419F
	pop	si	;@041A1
	pop	es	;@041A2
	test	byte ptr ds:[PASS_FLAGS], 10h	;@041A3
	jne	@@1	;@041A8
	ret	;@041AA
@@1:	mov	bx, di	;@041AB
	sub	bx, ax	;@041AD
	jmp	LIST_CODE_BYTES	;@041AF
; EMIT_LONG_VALUE: BX:AX as a CX-byte value (CX at least 4), the bytes past the fourth filled with
; DH.
EMIT_LONG_VALUE:	push	es	;@041B2
	push	ss	;@041B3
	pop	es	;@041B4
	mov	di, EMITTED_BYTES	;@041B5
	add	di, word ptr ds:[EMITTED_COUNT]	;@041B8
	add	word ptr ds:[EMITTED_COUNT], cx	;@041BC
	mov	word ptr [di], ax	;@041C0
	mov	word ptr [di+2], bx	;@041C2
	mov	dx, cx	;@041C5
	add	di, 4	;@041C7
	sub	cx, 4	;@041CA
	je	@@2	;@041CD
	mov	al, dh	;@041CF
@@1:	stosb	;@041D1
	loop	@@1	;@041D2
@@2:	pop	es	;@041D4
	test	byte ptr ds:[PASS_FLAGS], 10h	;@041D5
	jne	@@3	;@041DA
	ret	;@041DC
@@3:	mov	ax, dx	;@041DD
	mov	bx, di	;@041DF
	sub	bx, ax	;@041E1
	jmp	LIST_CODE_BYTES	;@041E3
; EMIT_FILL_BYTES (a name of ours): CX copies of AL emitted, listed in the listing pass through
; LIST_EMITTED_BYTES. Dead code (from 041E6h to 0420Ah): nothing calls it or jumps to it, and the
; jmp above ends EMIT_LONG_VALUE.
EMIT_FILL_BYTES:	push	es	;@041E6
	push	ss	;@041E7
	pop	es	;@041E8
	mov	di, EMITTED_BYTES	;@041E9
	add	di, word ptr ds:[EMITTED_COUNT]	;@041EC
	add	word ptr ds:[EMITTED_COUNT], cx	;@041F0
	mov	dx, cx	;@041F4
@@5:	stosb	;@041F6
	loop	@@5	;@041F7
	pop	es	;@041F9
	test	byte ptr ds:[PASS_FLAGS], 10h	;@041FA
	jne	@@4	;@041FF
	ret	;@04201
@@4:	mov	ax, dx	;@04202
; LIST_EMITTED_BYTES (reached only from the dead EMIT_FILL_BYTES): the AX bytes just stored,
; ending at DI, listed (LIST_CODE_BYTES).
LIST_EMITTED_BYTES:	mov	bx, di	;@04204
	sub	bx, ax	;@04206
	jmp	short LIST_CODE_BYTES	;@04208
; RESERVE_BYTES: AX bytes of no value ("?") at the location counter: listed as "??" in the listing
; pass (LIST_RESERVED_BYTES), a reserve entry in the data stream (RESERVE_ENTRY; not in the
; listing-only pass), and the location moved on (WARN_LOCATION_OVERFLOW past 64K in a 16-bit
; segment or past 4G, when that warning is on); error 30h with no data list (outside a segment).
RESERVE_BYTES:	mov	cx, ax	;@0420A
	mov	bx, word ptr ds:[LOCATION_COUNTER]	;@0420C
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@04210
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]	;@04214
	and	ax, ax	;@04217
	jne	@@1	;@04219
	mov	cx, 30h	;@0421B
	jmp	ERROR_REPORT	;@0421E
@@1:	push	cx	;@04221
	push	si	;@04222
	test	byte ptr ds:[PASS_FLAGS], 10h	;@04223
	je	@@2	;@04228
	push	ax	;@0422A
	push	bx	;@0422B
	push	cx	;@0422C
	push	dx	;@0422D
	call	far ptr LIST_RESERVED_BYTES	;@0422E
	call	LIST_LINE_LOCATION	;@04233
	pop	dx	;@04236
	pop	cx	;@04237
	pop	bx	;@04238
	pop	ax	;@04239
	test	byte ptr ds:[PASS_FLAGS], 1	;@0423A
	jne	@@3	;@0423F
@@2:	call	far ptr RESERVE_ENTRY	;@04241
@@3:	pop	si	;@04246
	pop	cx	;@04247
	add	word ptr ds:[LOCATION_COUNTER], cx	;@04248
	jb	@@5	;@0424C
@@4:	ret	;@0424E
@@5:	inc	word ptr ds:[LOCATION_COUNTER+2]	;@0424F
	je	@@6	;@04253
	call	SEGMENT_IS_32	;@04255
	jne	@@4	;@04258
@@6:	jmp	short WARN_LOCATION_OVERFLOW	;@0425A
; LIST_LINE_LOCATION: the location counter (four or eight digits) into the listing line.
LIST_LINE_LOCATION:	call	SEGMENT_IS_32	;@0425C
	mov	cx, 2	;@0425F
	je	@@1	;@04262
	shl	cx, 1	;@04264
@@1:	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@04266
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@04269
	push	si	;@0426D
	call	far ptr LIST_LOCATION	;@0426E
	mov	byte ptr ds:[LOCATION_LISTED], 0FFh	;@04273
	pop	si	;@04278
	ret	;@04279
; LIST_EMITTED, LIST_CODE_BYTES: AX of the line's code bytes from BX into the listing's code
; field (with the mark of [5150h]).
LIST_EMITTED:	add	bx, EMITTED_BYTES	;@0427A
LIST_CODE_BYTES:	push	es	;@0427E
	push	si	;@0427F
	push	cx	;@04280
	mov	cx, ax	;@04281
	mov	si, bx	;@04283
	mov	dl, byte ptr ds:[LIST_FIXUP_MARK]	;@04285
	mov	byte ptr ds:[LIST_FIXUP_MARK], 0	;@04289
	call	far ptr LIST_HEX_WITH_SUFFIX	;@0428E
	pop	cx	;@04293
	pop	si	;@04294
	pop	es	;@04295
	ret	;@04296
; SEGMENT_IS_32: zero flag clear when the current segment is a USE32 one (SEGMENT_USE32_FLAG);
; also clear inside a structure definition and when no segment is open, which so count as 32-bit
; (no 64K overflow, eight-digit listing location).
SEGMENT_IS_32:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@04297
	jne	@@2	;@0429C
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0429E
	and	ax, ax	;@042A1
	je	@@1	;@042A3
	jmp	SEGMENT_USE32_FLAG	;@042A5
@@1:	xor	al, al	;@042A8
	dec	al	;@042AA
@@2:	ret	;@042AC
; WARN_LOCATION_OVERFLOW: "Location counter overflow", when that warning is on.
WARN_LOCATION_OVERFLOW:	test	word ptr ds:[WARNING_FLAGS], 800h	;@042AD
	je	@@1	;@042B3
	mov	cx, 805Eh	;@042B5
	jmp	ERROR_REPORT	;@042B8
@@1:	ret	;@042BB
; PASS_LIST_INIT, RECLAIM_PASS_BLOCK, PASS_NOTE_LINE, PASS_REPLAY_LIST, PASS_RUN, PASS_RUN_2,
; PASS_RESTORE_STATE, PASS_COMPARE_LOCATION, PASS_START, PASS_ENTRY_LOCATION, PASS_ENTRY_STATE,
; PASS_ENTRY_ALLOC, PASS_SAME_STATE, PASS_ENTRY_TAKE: the multi-pass (/m) machinery: the list at
; [52ACh] of source places and their location counters and states, noted in one pass and played
; back in the next (each entry through the routine [52B2h]); a location that differs from the
; last pass's is reported ("Instruction can be compacted with override" and the like).
PASS_LIST_INIT:	xor	ax, ax	;@042BC
	mov	word ptr ds:[PASS_LIST_HEAD], ax	;@042BE
	mov	word ptr ds:[PASS_TAIL_LINK], PASS_LIST_HEAD	;@042C1
	mov	word ptr ds:[PASS_TAIL_LINK+2], ds	;@042C7
	mov	word ptr ds:[PASS_LAST_STATE_ENTRY], ax	;@042CB
	mov	word ptr ds:[PASS_BLOCK_PARAS_LEFT], ax	;@042CE
	ret	;@042D1
RECLAIM_PASS_BLOCK:	mov	dx, word ptr ds:[PASS_BLOCK_PARAS_LEFT]	;@042D2
	and	dx, dx	;@042D6
	je	@@1	;@042D8
	mov	word ptr ds:[PASS_BLOCK_PARAS_LEFT], 0	;@042DA
	mov	ax, word ptr ds:[PASS_BLOCK_NEXT]	;@042E0
	call	far ptr FREE_BLOCK	;@042E3
	clc	;@042E8
	ret	;@042E9
@@1:	stc	;@042EA
	ret	;@042EB
PASS_NOTE_LINE:	call	PASS_SAME_STATE	;@042EC
	jb	@@1	;@042EF
	call	PASS_ENTRY_LOCATION	;@042F1
	jmp	short @@2	;@042F4
@@1:	call	PASS_ENTRY_STATE	;@042F6
@@2:	mov	ax, 0	;@042F9
	mov	word ptr ds:[PASS_TAIL_LINK], ax	;@042FC
	mov	word ptr ds:[PASS_TAIL_LINK+2], es	;@042FF
	ret	;@04303
PASS_REPLAY_LIST:	cmp	word ptr ds:[PASS_LIST_HEAD], 0	;@04304
	je	@@2	;@04309
	mov	word ptr ds:[PASS_LINE_ROUTINE], si	;@0430B
	mov	word ptr ds:[PASS_STOP_ROUTINE], offset PASS_STOP_NONE	;@0430F
	call	PASS_START	;@04315
	mov	cx, word ptr ds:[PASS_LIST_HEAD]	;@04318
@@1:	jcxz	@@2	;@0431C
	mov	es, cx	;@0431E
	call	PASS_RESTORE_STATE	;@04320
	push	es	;@04323
	mov	cx, word ptr es:[PE_TEXT_LEN]	;@04324
	mov	dl, ch	;@04329
	and	cx, 1FFFh	;@0432B
	and	dl, 40h	;@0432F
	mov	ax, word ptr es:[PE_TEXT]	;@04332
	call	RESTORE_LINE_TEXT	;@04336
	mov	si, bx	;@04339
	call	word ptr ds:[PASS_LINE_ROUTINE]	;@0433B
	pop	es	;@0433F
	call	PASS_COMPARE_LOCATION	;@04340
	mov	cx, word ptr es:[PE_NEXT]	;@04343
	jmp	@@1	;@04348
; PASS_STOP_NONE: a PASS_STOP_ROUTINE that does nothing.
PASS_STOP_NONE	equ	$	; equ $, not a label, to keep the @@ scope
@@2:	ret	;@0434A
PASS_RUN:	mov	word ptr ds:[PASS_LINE_ROUTINE], si	;@0434B
	mov	word ptr ds:[PASS_STOP_ROUTINE], di	;@0434F
	xor	ax, ax	;@04353
	mov	cx, ax	;@04355
	mov	di, ax	;@04357
	call	far ptr FAR_SET_SOURCE	;@04359
	call	PASS_START	;@0435E
	xor	ax, ax	;@04361
	mov	word ptr ds:[PASS_LAST_STATE_ENTRY], ax	;@04363
	mov	word ptr ds:[PASS_TAIL_LINK], PASS_LIST_HEAD	;@04366
	mov	word ptr ds:[PASS_TAIL_LINK+2], ds	;@0436C
@@1:	call	READ_SOURCE_LINE	;@04370
@@2:	les	bx, dword ptr ds:[PASS_TAIL_LINK]	;@04373
	mov	cx, word ptr es:[bx]	;@04377
	jcxz	@@3	;@0437A
	mov	es, cx	;@0437C
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@0437E
	mov	dx, word ptr ds:[LINE_SOURCE]	;@04381
	test	byte ptr es:[PE_FLAGS], 80h	;@04385
	je	@@8	;@0438B
	mov	cx, word ptr es:[PE_LINE]	;@0438D
	mov	di, word ptr ds:[PASS_STATE_LINE]	;@04392
	call	far ptr COMPARE_SOURCE_POSITIONS	;@04396
	je	@@10	;@0439B
	jb	@@3	;@0439D
	mov	dx, 1	;@0439F
	jmp	short @@9	;@043A2
@@3:	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0	;@043A4
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@043A9
	mov	word ptr ds:[LINE_START_LOCATION], ax	;@043AC
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@043AF
	mov	word ptr ds:[LINE_START_LOCATION+2], ax	;@043B2
	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]	;@043B5
	mov	word ptr ds:[LINE_START_ANON_LABEL], ax	;@043B8
	call	word ptr ds:[PASS_LINE_ROUTINE]	;@043BB
	test	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@043BF
	je	@@6	;@043C4
	call	PASS_SAME_STATE	;@043C6
	jb	@@4	;@043C9
	call	PASS_ENTRY_LOCATION	;@043CB
	jmp	short @@5	;@043CE
@@4:	call	PASS_ENTRY_STATE	;@043D0
@@5:	mov	ax, 0	;@043D3
	mov	word ptr ds:[PASS_TAIL_LINK], ax	;@043D6
	mov	word ptr ds:[PASS_TAIL_LINK+2], es	;@043D9
@@6:	call	word ptr ds:[PASS_STOP_ROUTINE]	;@043DD
	je	@@1	;@043E1
@@7:	jmp	CHECK_OPEN_BLOCKS	;@043E3
@@8:	mov	cx, word ptr es:[PE_LINE]	;@043E6
	mov	di, word ptr es:[PE_SOURCE]	;@043EB
	mov	word ptr ds:[PASS_STATE_LINE], di	;@043F0
	call	far ptr COMPARE_SOURCE_POSITIONS	;@043F4
	je	@@10	;@043F9
	jb	@@3	;@043FB
	mov	dx, 2	;@043FD
@@9:	call	PASS_ENTRY_TAKE	;@04400
	jmp	@@2	;@04403
@@10:	mov	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@04406
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0440B
	mov	word ptr ds:[LINE_START_LOCATION], ax	;@0440E
	push	ax	;@04411
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@04412
	mov	word ptr ds:[LINE_START_LOCATION+2], ax	;@04415
	push	ax	;@04418
	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]	;@04419
	mov	word ptr ds:[LINE_START_ANON_LABEL], ax	;@0441C
	push	es	;@0441F
	call	word ptr ds:[PASS_LINE_ROUTINE]	;@04420
	pop	es	;@04424
	test	byte ptr es:[PE_FLAGS], 20h	;@04425
	jne	@@12	;@0442B
	pop	word ptr ds:[LOCATION_COUNTER+2]	;@0442D
	pop	word ptr ds:[LOCATION_COUNTER]	;@04431
	test	byte ptr es:[PE_FLAGS], 80h	;@04435
	je	@@14	;@0443B
	mov	ax, word ptr es:[PE_LENGTH]	;@0443D
	add	word ptr ds:[LOCATION_COUNTER], ax	;@04441
	adc	word ptr ds:[LOCATION_COUNTER+2], 0	;@04445
@@11:	push	es	;@0444A
	call	PASS_SAME_STATE	;@0444B
	pop	es	;@0444E
	jb	@@13	;@0444F
	mov	word ptr es:[PE_LENGTH], dx	;@04451
	mov	ax, word ptr ds:[LINE_START_LOCATION]	;@04456
	mov	word ptr es:[PE_LOC], ax	;@04459
	mov	ax, word ptr ds:[LINE_START_LOCATION+2]	;@0445D
	mov	word ptr es:[PE_LOC+2], ax	;@04460
	mov	ax, word ptr ds:[LOCAL_SCOPE_PROC]	;@04464
	mov	word ptr es:[PE_SCOPE], ax	;@04467
	jmp	short @@16	;@0446B
@@12:	pop	ax	;@0446D
	pop	ax	;@0446E
	test	byte ptr es:[PE_FLAGS], 80h	;@0446F
	jne	@@11	;@04475
	jmp	short @@15	;@04477
@@13:	call	PASS_ENTRY_TAKE	;@04479
	call	PASS_ENTRY_STATE	;@0447C
	jmp	short @@16	;@0447F
@@14:	mov	ax, word ptr es:[PE_LOC]	;@04481
	sub	ax, word ptr es:[PE_START]	;@04485
	mov	cx, word ptr es:[PE_LOC+2]	;@0448A
	sbb	cx, word ptr es:[PE_START+2]	;@0448F
	add	word ptr ds:[LOCATION_COUNTER], ax	;@04494
	adc	word ptr ds:[LOCATION_COUNTER+2], cx	;@04498
@@15:	mov	cx, 0Dh	;@0449C
	mov	di, 6	;@0449F
	mov	si, SOURCE_LINE_NUMBER	;@044A2
	rep movsw	;@044A5
	mov	word ptr ds:[PASS_LAST_STATE_ENTRY], es	;@044A7
@@16:	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0	;@044AB
	push	es	;@044B0
	call	TRIM_DATA_AT_LOCATION	;@044B1
	call	word ptr ds:[PASS_STOP_ROUTINE]	;@044B4
	pop	es	;@044B8
	jne	@@17	;@044B9
	mov	ax, 0	;@044BB
	mov	word ptr ds:[PASS_TAIL_LINK], ax	;@044BE
	mov	word ptr ds:[PASS_TAIL_LINK+2], es	;@044C1
	jmp	@@1	;@044C5
@@17:	jmp	@@7	;@044C8
; PASS_RUN_2: a pass replaying the multi-pass list: each source line whose entry matches has its
; saved state
; restored, is assembled by [PASS_LINE_ROUTINE] and its location checked; others assembled plainly.
PASS_RUN_2:	mov	word ptr ds:[PASS_LINE_ROUTINE], si	;@044CB
	mov	word ptr ds:[PASS_STOP_ROUTINE], di	;@044CF
	xor	ax, ax	;@044D3
	mov	cx, ax	;@044D5
	mov	di, ax	;@044D7
	call	far ptr FAR_SET_SOURCE	;@044D9
	call	PASS_START	;@044DE
	mov	ax, word ptr ds:[PASS_LIST_HEAD]	;@044E1
	mov	word ptr ds:[PASS_TAIL_LINK], ax	;@044E4
@@1:	call	READ_SOURCE_LINE	;@044E7
	mov	cx, word ptr ds:[PASS_TAIL_LINK]	;@044EA
	jcxz	@@4	;@044EE
	mov	es, cx	;@044F0
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@044F2
	test	byte ptr es:[PE_FLAGS], 80h	;@044F5
	je	@@2	;@044FB
	cmp	ax, word ptr es:[PE_LINE]	;@044FD
	jne	@@4	;@04502
	mov	ax, word ptr ds:[LINE_SOURCE]	;@04504
	cmp	ax, word ptr ds:[PASS_STATE_LINE]	;@04507
	jne	@@4	;@0450B
	jmp	short @@3	;@0450D
@@2:	cmp	ax, word ptr es:[PE_LINE]	;@0450F
	jne	@@4	;@04514
	mov	ax, word ptr ds:[LINE_SOURCE]	;@04516
	cmp	ax, word ptr es:[PE_SOURCE]	;@04519
	jne	@@4	;@0451E
	mov	word ptr ds:[PASS_STATE_LINE], ax	;@04520
@@3:	push	word ptr ds:[LOCATION_COUNTER]	;@04523
	push	word ptr ds:[LOCATION_COUNTER+2]	;@04527
	push	si	;@0452B
	call	PASS_RESTORE_STATE	;@0452C
	pop	si	;@0452F
	pop	word ptr ds:[LOCATION_COUNTER+2]	;@04530
	pop	word ptr ds:[LOCATION_COUNTER]	;@04534
	push	es	;@04538
	call	word ptr ds:[PASS_LINE_ROUTINE]	;@04539
	pop	es	;@0453D
	call	PASS_COMPARE_LOCATION	;@0453E
	mov	ax, word ptr es:[PE_NEXT]	;@04541
	mov	word ptr ds:[PASS_TAIL_LINK], ax	;@04545
	je	@@1	;@04548
	jmp	short @@5	;@0454A
@@4:	call	word ptr ds:[PASS_LINE_ROUTINE]	;@0454C
	call	word ptr ds:[PASS_STOP_ROUTINE]	;@04550
	je	@@1	;@04554
@@5:	jmp	CHECK_OPEN_BLOCKS	;@04556
; PASS_RESTORE_STATE: the state saved in the pass list entry ES restored: a location entry's
; location, line and
; scope, or a state entry's full copy at SOURCE_LINE_NUMBER; PASS_EXPECTED_LOCATION set.
PASS_RESTORE_STATE:	mov	bx, si	;@04559
	test	byte ptr es:[PE_FLAGS], 80h	;@0455B
	je	@@1	;@04561
	mov	ax, word ptr es:[PE_SCOPE]	;@04563
	mov	word ptr ds:[LOCAL_SCOPE_PROC], ax	;@04567
	mov	ax, word ptr es:[PE_LINE]	;@0456A
	mov	word ptr ds:[SOURCE_LINE_NUMBER], ax	;@0456E
	mov	ax, word ptr es:[PE_LOC]	;@04571
	mov	cx, word ptr es:[PE_LOC+2]	;@04575
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@0457A
	mov	word ptr ds:[LOCATION_COUNTER+2], cx	;@0457D
	mov	word ptr ds:[LINE_START_LOCATION], ax	;@04581
	mov	word ptr ds:[LINE_START_LOCATION+2], cx	;@04584
	add	ax, word ptr es:[PE_LENGTH]	;@04588
	adc	cx, 0	;@0458D
	mov	word ptr ds:[PASS_EXPECTED_LOCATION], ax	;@04590
	mov	word ptr ds:[PASS_EXPECTED_LOCATION+2], cx	;@04593
	ret	;@04597
@@1:	push	es	;@04598
	pop	ds	;@04599
	push	ss	;@0459A
	pop	es	;@0459B
	mov	si, 6	;@0459C
	mov	di, SOURCE_LINE_NUMBER	;@0459F
	mov	cx, 0Dh	;@045A2
	rep movsw	;@045A5
	push	ds	;@045A7
	push	ss	;@045A8
	pop	ds	;@045A9
	call	SELECT_DISPATCHER	;@045AA
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@045AD
	and	ax, ax	;@045B0
	je	@@2	;@045B2
	mov	es, ax	;@045B4
	call	SYMBOL_OBJ_ITEM	;@045B6
@@2:	pop	es	;@045B9
	mov	word ptr ds:[CURRENT_DATA_LIST], ax	;@045BA
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@045BD
	mov	word ptr ds:[PASS_EXPECTED_LOCATION], ax	;@045C0
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@045C3
	mov	word ptr ds:[PASS_EXPECTED_LOCATION+2], ax	;@045C6
	mov	ax, word ptr ds:[LINE_START_LOCATION]	;@045C9
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@045CC
	mov	ax, word ptr ds:[LINE_START_LOCATION+2]	;@045CF
	mov	word ptr ds:[LOCATION_COUNTER+2], ax	;@045D2
	mov	ax, word ptr ds:[LINE_START_ANON_LABEL]	;@045D5
	mov	word ptr ds:[ANON_LABEL_COUNTER], ax	;@045D8
	ret	;@045DB
; PASS_COMPARE_LOCATION: the location counter checked against PASS_EXPECTED_LOCATION. A shorter
; line: while passes remain (PASSES_LEFT) and not in a PASS_FLAGS 8 pass, its pass list entry is
; shortened and LOCATION_CHANGED set (another pass), and the line padded with NOPs; in a
; PASS_FLAGS 8 pass with passes left, nothing more when EMIT_PENDING_PROLOG says assembly stops;
; otherwise "Instruction can be compacted with override" when that warning is on, then the NOP
; padding. A longer one is set back to the expected location; while passes remain and not in a
; PASS_FLAGS 8 pass only its entry is adjusted (LOCATION_CHANGED), else "Forward reference needs
; override". Then [PASS_STOP_ROUTINE].
PASS_COMPARE_LOCATION:	mov	ax, word ptr ds:[PASS_EXPECTED_LOCATION]	;@045DC
	mov	dx, word ptr ds:[PASS_EXPECTED_LOCATION+2]	;@045DF
	mov	bx, ax	;@045E3
	mov	cx, dx	;@045E5
	sub	ax, word ptr ds:[LOCATION_COUNTER]	;@045E7
	sbb	dx, word ptr ds:[LOCATION_COUNTER+2]	;@045EB
	jb	@@6	;@045EF
	and	ax, ax	;@045F1
	je	@@5	;@045F3
	cmp	word ptr ds:[PASSES_LEFT], 0	;@045F5
	je	@@2	;@045FA
	test	byte ptr ds:[PASS_FLAGS], 8	;@045FC
	jne	@@1	;@04601
	call	@@8	;@04603
	jmp	short @@3	;@04606
@@1:	push	ax	;@04608
	call	EMIT_PENDING_PROLOG	;@04609
	pop	ax	;@0460C
	jne	@@5	;@0460D
@@2:	test	word ptr ds:[WARNING_FLAGS], 8	;@0460F
	je	@@3	;@04615
	mov	cx, 805Fh	;@04617
	call	ERROR_REPORT	;@0461A
@@3:	mov	cx, ax	;@0461D
	push	es	;@0461F
	call	CLEAR_EMITTED	;@04620
@@4:	mov	al, 90h	;@04623
	call	EMIT_BYTE	;@04625
	loop	@@4	;@04628
	call	FLUSH_EMITTED	;@0462A
	pop	es	;@0462D
@@5:	push	es	;@0462E
	call	word ptr ds:[PASS_STOP_ROUTINE]	;@0462F
	pop	es	;@04633
	ret	;@04634
@@6:	mov	word ptr ds:[LOCATION_COUNTER], bx	;@04635
	mov	word ptr ds:[LOCATION_COUNTER+2], cx	;@04639
	cmp	word ptr ds:[PASSES_LEFT], 0	;@0463D
	je	@@7	;@04642
	test	byte ptr ds:[PASS_FLAGS], 8	;@04644
	jne	@@7	;@04649
	call	@@8	;@0464B
	jmp	@@5	;@0464E
@@7:	mov	cx, 32h	;@04650
	call	ERROR_REPORT	;@04653
	jmp	@@5	;@04656
@@8:	mov	byte ptr ds:[LOCATION_CHANGED], 0FFh	;@04658
	test	byte ptr es:[PE_FLAGS], 80h	;@0465D
	je	@@9	;@04663
	sub	word ptr es:[PE_LENGTH], ax	;@04665
	ret	;@0466A
@@9:	sub	word ptr es:[PE_LOC], ax	;@0466B
	sbb	word ptr es:[PE_LOC+2], dx	;@04670
	ret	;@04675
; PASS_START: a pass begins: pending lists freed, emission reset, and the mode, warning and listing
; flags
; set back to their starting values (TITLE_LENGTH kept).
PASS_START:	push	word ptr ds:[TITLE_LENGTH]	;@04676
	call	FREE_PENDING_LISTS	;@0467A
	call	PASS_STATE_INIT	;@0467D
	pop	word ptr ds:[TITLE_LENGTH]	;@04680
	mov	ax, word ptr ds:[START_PROCESSOR_FLAGS]	;@04684
	mov	word ptr ds:[MODE_FLAGS], ax	;@04687
	call	SELECT_DISPATCHER	;@0468A
	mov	ax, word ptr ds:[START_WARNING_FLAGS]	;@0468D
	mov	word ptr ds:[WARNING_FLAGS], ax	;@04690
	mov	ax, word ptr ds:[START_LIST_FLAGS]	;@04693
	mov	word ptr ds:[LISTING_FLAGS], ax	;@04696
	ret	;@04699
; PASS_ENTRY_LOCATION: a one-paragraph pass list entry for the line: its start location, length DX,
; line number
; and LOCAL_SCOPE_PROC (flag 80h at +5).
PASS_ENTRY_LOCATION:	mov	bp, 1	;@0469A
	push	dx	;@0469D
	call	PASS_ENTRY_ALLOC	;@0469E
	pop	dx	;@046A1
	or	byte ptr es:[PE_FLAGS], 80h	;@046A2
	mov	word ptr es:[PE_LENGTH], dx	;@046A8
	mov	ax, word ptr ds:[LINE_START_LOCATION]	;@046AD
	mov	word ptr es:[PE_LOC], ax	;@046B0
	mov	ax, word ptr ds:[LINE_START_LOCATION+2]	;@046B4
	mov	word ptr es:[PE_LOC+2], ax	;@046B7
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@046BB
	mov	word ptr es:[PE_LINE], ax	;@046BE
	mov	ax, word ptr ds:[LOCAL_SCOPE_PROC]	;@046C2
	mov	word ptr es:[PE_SCOPE], ax	;@046C5
	ret	;@046C9
; PASS_ENTRY_STATE: a two-paragraph pass list entry holding a copy of the 0Dh words of state at
; SOURCE_LINE_NUMBER;
; it becomes PASS_LAST_STATE_ENTRY.
PASS_ENTRY_STATE:	mov	bp, 2	;@046CA
	call	PASS_ENTRY_ALLOC	;@046CD
	mov	cx, 0Dh	;@046D0
	mov	di, 6	;@046D3
	mov	si, SOURCE_LINE_NUMBER	;@046D6
	rep movsw	;@046D9
	mov	word ptr ds:[PASS_LAST_STATE_ENTRY], es	;@046DB
	ret	;@046DF
; PASS_ENTRY_ALLOC: ES = a new pass list entry of BP paragraphs (a new 100h-paragraph block when
; short), the line's
; text saved (SAVE_LINE_TEXT) and the entry chained at [PASS_TAIL_LINK].
PASS_ENTRY_ALLOC:	cmp	word ptr ds:[PASS_BLOCK_PARAS_LEFT], bp	;@046E0
	jae	@@2	;@046E4
	mov	dx, word ptr ds:[PASS_BLOCK_PARAS_LEFT]	;@046E6
	and	dx, dx	;@046EA
	je	@@1	;@046EC
	mov	ax, word ptr ds:[PASS_BLOCK_NEXT]	;@046EE
	call	far ptr FREE_BLOCK	;@046F1
	mov	word ptr ds:[PASS_BLOCK_PARAS_LEFT], 0	;@046F6
@@1:	mov	cx, 100h	;@046FC
	mov	ax, bp	;@046FF
	call	far ptr ALLOC_BLOCK	;@04701
	mov	word ptr ds:[PASS_BLOCK_PARAS_LEFT], cx	;@04706
	mov	word ptr ds:[PASS_BLOCK_NEXT], ax	;@0470A
@@2:	mov	es, word ptr ds:[PASS_BLOCK_NEXT]	;@0470D
	add	word ptr ds:[PASS_BLOCK_NEXT], bp	;@04711
	sub	word ptr ds:[PASS_BLOCK_PARAS_LEFT], bp	;@04715
	test	byte ptr ds:[LINE_STATUS_FLAGS], 2	;@04719
	mov	ax, 4000h	;@0471E
	jne	@@3	;@04721
	xor	ax, ax	;@04723
@@3:	push	ax	;@04725
	push	es	;@04726
	call	SAVE_LINE_TEXT	;@04727
	pop	es	;@0472A
	mov	word ptr es:[PE_TEXT], ax	;@0472B
	pop	ax	;@0472F
	test	byte ptr ds:[LINE_STATUS_FLAGS], 8	;@04730
	je	@@4	;@04735
	or	ah, 20h	;@04737
@@4:	or	ax, cx	;@0473A
	mov	word ptr es:[PE_TEXT_LEN], ax	;@0473C
	mov	ax, es	;@04740
	push	es	;@04742
	les	bx, dword ptr ds:[PASS_TAIL_LINK]	;@04743
	xchg	word ptr es:[bx], ax	;@04747
	pop	es	;@0474A
	mov	word ptr es:[PE_NEXT], ax	;@0474B
	ret	;@0474F
; PASS_SAME_STATE: carry clear when the assembly state words at LINE_SOURCE (7 words: source
; block, mode flags, segment, local prefix, warnings, anonymous label count, radix and model) are
; the same as in the copy PASS_LAST_STATE_ENTRY holds, and the line's code length (the location
; counter less LINE_START_LOCATION) fits in a word; DX = that length. Carry set (a full state
; entry needed) otherwise or with no state entry yet. (formerly PASS_SAME_LINE).
PASS_SAME_STATE:	mov	cx, word ptr ds:[PASS_LAST_STATE_ENTRY]	;@04750
	jcxz	@@1	;@04754
	mov	es, cx	;@04756
	mov	si, LINE_SOURCE	;@04758
	mov	cx, 7	;@0475B
	mov	di, 12h	;@0475E
	repe cmpsw	;@04761
	jne	@@1	;@04763
	mov	dx, word ptr ds:[LOCATION_COUNTER]	;@04765
	sub	dx, word ptr ds:[LINE_START_LOCATION]	;@04769
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@0476D
	sbb	ax, word ptr ds:[LINE_START_LOCATION+2]	;@04770
	jne	@@1	;@04774
	ret	;@04776
@@1:	stc	;@04777
	ret	;@04778
; PASS_ENTRY_TAKE: the pass list entry ES unchained at [PASS_TAIL_LINK], its saved line text and its
; block freed.
PASS_ENTRY_TAKE:	mov	ax, word ptr es:[PE_NEXT]	;@04779
	push	es	;@0477D
	les	bx, dword ptr ds:[PASS_TAIL_LINK]	;@0477E
	xchg	word ptr es:[bx], ax	;@04782
	pop	es	;@04785
	push	ax	;@04786
	push	dx	;@04787
	mov	ax, word ptr es:[PE_TEXT]	;@04788
	mov	dx, word ptr es:[PE_TEXT_LEN]	;@0478C
	and	dx, 1FFFh	;@04791
	call	far ptr FREE_HANDLE	;@04795
	pop	dx	;@0479A
	pop	ax	;@0479B
	call	far ptr FREE_BLOCK	;@0479C
	ret	;@047A1
; HOOK_DIVIDE, UNHOOK_DIVIDE: take over the divide-overflow interrupt (0) while assembling,
; and give it back.
HOOK_DIVIDE:	mov	ax, 3500h	;@047A2
	int	21h	;@047A5
	mov	word ptr ds:[OLD_DIVIDE_VECTOR], bx	;@047A7
	mov	word ptr ds:[OLD_DIVIDE_VECTOR+2], es	;@047AB
	push	ds	;@047AF
	push	cs	;@047B0
	pop	ds	;@047B1
	mov	dx, offset DIVIDE_OVERFLOW	;@047B2
	mov	ax, 2500h	;@047B5
	int	21h	;@047B8
	pop	ds	;@047BA
	ret	;@047BB
UNHOOK_DIVIDE:	push	ds	;@047BC
	mov	dx, word ptr ds:[OLD_DIVIDE_VECTOR]	;@047BD
	mov	ds, word ptr ds:[OLD_DIVIDE_VECTOR+2]	;@047C1
	mov	ax, 2500h	;@047C5
	int	21h	;@047C8
	pop	ds	;@047CA
	ret	;@047CB
; NUMBER_VALUE_TBYTE, NUMBER_VALUE_QWORD, NUMBER_VALUE_PWORD: the number (or quoted characters) at
; ES:DI, CX long, as a 5-, 4- or 3-word value at 53C2h (DT, DQ, DF), AH its sign
; (NUMBER_NEGATIVE), BX = 53C2h: by its suffix B, Q or O, D, H, or for DT and DQ R (a hex real of
; exactly 20 or 16 digits, one more with a leading 0: CHECK_HEX_LENGTH_LONG); without a suffix a
; real when it has a "." (DT, DQ), else decimal whatever the radix (for DT a packed decimal,
; PARSE_PACKED_DECIMAL).
NUMBER_VALUE_TBYTE:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah	;@047CC
	mov	dx, 5	;@047D0
	mov	al, byte ptr es:[di]	;@047D3
	cmp	al, 30h	;@047D6
	jb	@@1	;@047D8
	cmp	al, 3Ah	;@047DA
	jb	@@2	;@047DC
@@1:	call	QUOTED_VALUE_LONG	;@047DE
	jmp	short @@10	;@047E1
@@2:	add	di, cx	;@047E3
	mov	al, byte ptr es:[di-1]	;@047E5
	sub	di, cx	;@047E9
	dec	cx	;@047EB
	cmp	al, 42h	;@047EC
	jne	@@3	;@047EE
	call	PARSE_BINARY_LONG	;@047F0
	jmp	short @@10	;@047F3
@@3:	cmp	al, 51h	;@047F5
	je	@@4	;@047F7
	cmp	al, 4Fh	;@047F9
	jne	@@5	;@047FB
@@4:	call	PARSE_OCTAL_LONG	;@047FD
	jmp	short @@10	;@04800
@@5:	cmp	al, 44h	;@04802
	jne	@@6	;@04804
	call	PARSE_DECIMAL_LONG	;@04806
	jmp	short @@10	;@04809
@@6:	cmp	al, 48h	;@0480B
	jne	@@7	;@0480D
	call	PARSE_HEX_LONG	;@0480F
	jmp	short @@10	;@04812
@@7:	cmp	al, 52h	;@04814
	jne	@@8	;@04816
	mov	bl, 14h	;@04818
	call	CHECK_HEX_LENGTH_LONG	;@0481A
	jmp	short @@10	;@0481D
@@8:	inc	cx	;@0481F
	call	FIND_DOT	;@04820
	jne	@@9	;@04823
	call	PARSE_REAL	;@04825
	jmp	short @@10	;@04828
@@9:	call	PARSE_PACKED_DECIMAL	;@0482A
@@10:	mov	bx, NUMBER_BUFFER	;@0482D
	ret	;@04830
NUMBER_VALUE_QWORD:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah	;@04831
	mov	dx, 4	;@04835
	mov	al, byte ptr es:[di]	;@04838
	cmp	al, 30h	;@0483B
	jb	@@1	;@0483D
	cmp	al, 3Ah	;@0483F
	jb	@@2	;@04841
@@1:	call	QUOTED_VALUE_LONG	;@04843
	jmp	short @@10	;@04846
@@2:	add	di, cx	;@04848
	mov	al, byte ptr es:[di-1]	;@0484A
	sub	di, cx	;@0484E
	dec	cx	;@04850
	cmp	al, 42h	;@04851
	jne	@@3	;@04853
	call	PARSE_BINARY_LONG	;@04855
	jmp	short @@10	;@04858
@@3:	cmp	al, 51h	;@0485A
	je	@@4	;@0485C
	cmp	al, 4Fh	;@0485E
	jne	@@5	;@04860
@@4:	call	PARSE_OCTAL_LONG	;@04862
	jmp	short @@10	;@04865
@@5:	cmp	al, 44h	;@04867
	jne	@@7	;@04869
@@6:	call	PARSE_DECIMAL_LONG	;@0486B
	jmp	short @@10	;@0486E
@@7:	cmp	al, 48h	;@04870
	jne	@@8	;@04872
	call	PARSE_HEX_LONG	;@04874
	jmp	short @@10	;@04877
@@8:	cmp	al, 52h	;@04879
	jne	@@9	;@0487B
	mov	bl, 10h	;@0487D
	call	CHECK_HEX_LENGTH_LONG	;@0487F
	jmp	short @@10	;@04882
@@9:	inc	cx	;@04884
	call	FIND_DOT	;@04885
	jne	@@6	;@04888
	call	REAL_TO_DOUBLE	;@0488A
@@10:	mov	bx, NUMBER_BUFFER	;@0488D
	ret	;@04890
; NUMBER_VALUE_PWORD: the number (or quoted characters) at ES:DI, CX long, as a 3-word value at
; 53C2h by its suffix
; (B, Q or O, D, H; otherwise decimal); AH its sign; BX = 53C2h.
NUMBER_VALUE_PWORD:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah	;@04891
	mov	dx, 3	;@04895
	mov	al, byte ptr es:[di]	;@04898
	cmp	al, 30h	;@0489B
	jb	@@1	;@0489D
	cmp	al, 3Ah	;@0489F
	jb	@@2	;@048A1
@@1:	call	QUOTED_VALUE_LONG	;@048A3
	jmp	short @@9	;@048A6
@@2:	add	di, cx	;@048A8
	mov	al, byte ptr es:[di-1]	;@048AA
	sub	di, cx	;@048AE
	dec	cx	;@048B0
	cmp	al, 42h	;@048B1
	jne	@@3	;@048B3
	call	PARSE_BINARY_LONG	;@048B5
	jmp	short @@9	;@048B8
@@3:	cmp	al, 51h	;@048BA
	je	@@4	;@048BC
	cmp	al, 4Fh	;@048BE
	jne	@@5	;@048C0
@@4:	call	PARSE_OCTAL_LONG	;@048C2
	jmp	short @@9	;@048C5
@@5:	cmp	al, 44h	;@048C7
	jne	@@7	;@048C9
@@6:	call	PARSE_DECIMAL_LONG	;@048CB
	jmp	short @@9	;@048CE
@@7:	cmp	al, 48h	;@048D0
	jne	@@8	;@048D2
	call	PARSE_HEX_LONG	;@048D4
	jmp	short @@9	;@048D7
@@8:	inc	cx	;@048D9
	jmp	@@6	;@048DA
@@9:	mov	bx, NUMBER_BUFFER	;@048DC
	ret	;@048DF
; NUMBER_VALUE_DWORD: the same as a two-word value (DD).
NUMBER_VALUE_DWORD:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah	;@048E0
	mov	al, byte ptr es:[di]	;@048E4
	cmp	al, 30h	;@048E7
	jb	@@1	;@048E9
	cmp	al, 3Ah	;@048EB
	jb	@@2	;@048ED
@@1:	call	QUOTED_VALUE	;@048EF
	jmp	short @@10	;@048F2
@@2:	add	di, cx	;@048F4
	mov	al, byte ptr es:[di-1]	;@048F6
	sub	di, cx	;@048FA
	dec	cx	;@048FC
	cmp	al, 42h	;@048FD
	jne	@@3	;@048FF
	call	PARSE_BINARY	;@04901
	jmp	short @@10	;@04904
@@3:	cmp	al, 51h	;@04906
	je	@@4	;@04908
	cmp	al, 4Fh	;@0490A
	jne	@@5	;@0490C
@@4:	call	PARSE_OCTAL	;@0490E
	jmp	short @@10	;@04911
@@5:	cmp	al, 44h	;@04913
	jne	@@7	;@04915
@@6:	call	PARSE_DECIMAL	;@04917
	jmp	short @@10	;@0491A
@@7:	cmp	al, 48h	;@0491C
	jne	@@8	;@0491E
	call	PARSE_HEX	;@04920
	jmp	short @@10	;@04923
@@8:	cmp	al, 52h	;@04925
	jne	@@9	;@04927
	call	CHECK_HEX_LENGTH	;@04929
	jmp	short @@10	;@0492C
@@9:	inc	cx	;@0492E
	call	FIND_DOT	;@0492F
	jne	@@6	;@04932
	call	REAL_TO_FLOAT	;@04934
@@10:	mov	bx, NUMBER_BUFFER	;@04937
	ret	;@0493A
; NUMBER_VALUE_BUFFER: the number at ES:DI parsed into the buffer at 53C2h; BX its address.
NUMBER_VALUE_BUFFER:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah	;@0493B
	mov	al, byte ptr es:[di]	;@0493F
	cmp	al, 30h	;@04942
	jb	@@1	;@04944
	cmp	al, 3Ah	;@04946
	jb	@@2	;@04948
@@1:	call	QUOTED_VALUE	;@0494A
	jmp	short @@3	;@0494D
@@2:	call	PARSE_RADIX_SUFFIX	;@0494F
@@3:	mov	bx, NUMBER_BUFFER	;@04952
	ret	;@04955
; NUMBER_VALUE: the number (or quoted characters) at ES:DI, CX long, as DB bytes at 53C2h (BX =
; 53C2h), AH its sign: a number (PARSE_RADIX_SUFFIX, by its suffix or the radix) must fit a byte,
; else "Value out of range", CX = 1; quoted characters give CX = their count (one is range checked
; like a number).
NUMBER_VALUE:	mov	byte ptr ds:[NUMBER_NEGATIVE], ah	;@04956
	mov	al, byte ptr es:[di]	;@0495A
	cmp	al, 30h	;@0495D
	jb	@@1	;@0495F
	cmp	al, 3Ah	;@04961
	jb	@@2	;@04963
@@1:	call	QUOTED_VALUE_2	;@04965
	cmp	cx, 1	;@04968
	je	@@3	;@0496B
	jmp	short @@5	;@0496D
@@2:	call	PARSE_RADIX_SUFFIX	;@0496F
	mov	cx, 1	;@04972
@@3:	mov	al, byte ptr ds:[NUMBER_BUFFER+4]	;@04975
	cbw	;@04978
	cmp	ax, word ptr ds:[NUMBER_BUFFER+2]	;@04979
	jne	@@4	;@0497D
	cmp	al, byte ptr ds:[NUMBER_BUFFER+1]	;@0497F
	je	@@5	;@04983
@@4:	push	cx	;@04985
	call	NUMBER_RANGE_ERROR_2	;@04986
	pop	cx	;@04989
@@5:	mov	bx, NUMBER_BUFFER	;@0498A
	ret	;@0498D
; APPEND_STRING: add the CX characters at ES:DI to the string being built at 54C2h (BX long so
; far); past 256 it is "String too long".
APPEND_STRING:	mov	ax, bx	;@0498E
	add	bx, NUMBER_BUFFER+100h	;@04990
	add	ax, cx	;@04994
	cmp	ax, 100h	;@04996
	jb	@@1	;@04999
	push	bx	;@0499B
	mov	cx, 7Bh	;@0499C
	call	ERROR_REPORT	;@0499F
	pop	bx	;@049A2
	jmp	short @@3	;@049A3
@@1:	jcxz	@@3	;@049A5
@@2:	mov	al, byte ptr es:[di]	;@049A7
	mov	byte ptr [bx], al	;@049AA
	inc	bx	;@049AC
	inc	di	;@049AD
	loop	@@2	;@049AE
@@3:	mov	cx, bx	;@049B0
	mov	bx, NUMBER_BUFFER+100h	;@049B2
	sub	cx, bx	;@049B5
	ret	;@049B7
; SIGNED_DIV: DX:AX divided by DI:CX, signs BH and BL taken off and the quotient negated when they
; differ;
; BX = NUMBER_BUFFER holding it.
SIGNED_DIV:	and	bh, bh	;@049B8
	je	@@1	;@049BA
	not	ax	;@049BC
	not	dx	;@049BE
	add	ax, 1	;@049C0
	adc	dx, 0	;@049C3
	and	bl, bl	;@049C6
	je	@@2	;@049C8
	not	cx	;@049CA
	not	di	;@049CC
	add	cx, 1	;@049CE
	adc	di, 0	;@049D1
	jmp	short @@3	;@049D4
@@1:	and	bl, bl	;@049D6
	je	@@3	;@049D8
	not	cx	;@049DA
	not	di	;@049DC
	add	cx, 1	;@049DE
	adc	di, 0	;@049E1
@@2:	call	@@3	;@049E4
	push	bx	;@049E7
	call	NEGATE_NUMBER	;@049E8
	pop	bx	;@049EB
	ret	;@049EC
@@3:	call	DIVIDE_CHECKED	;@049ED
	mov	word ptr ds:[NUMBER_BUFFER], ax	;@049F0
	xor	dx, dx	;@049F3
	mov	word ptr ds:[NUMBER_BUFFER+2], dx	;@049F5
	mov	byte ptr ds:[NUMBER_BUFFER+4], dl	;@049F9
	mov	bx, NUMBER_BUFFER	;@049FD
	ret	;@04A00
; SIGNED_MOD: DX:AX modulo DI:CX, signs BH and BL taken off and the remainder negated when they
; differ;
; BX = NUMBER_BUFFER holding it.
SIGNED_MOD:	and	bh, bh	;@04A01
	je	@@1	;@04A03
	not	ax	;@04A05
	not	dx	;@04A07
	add	ax, 1	;@04A09
	adc	dx, 0	;@04A0C
	and	bl, bl	;@04A0F
	je	@@2	;@04A11
	not	cx	;@04A13
	not	di	;@04A15
	add	cx, 1	;@04A17
	adc	di, 0	;@04A1A
	jmp	short @@3	;@04A1D
@@1:	and	bl, bl	;@04A1F
	je	@@3	;@04A21
	not	cx	;@04A23
	not	di	;@04A25
	add	cx, 1	;@04A27
	adc	di, 0	;@04A2A
@@2:	call	@@3	;@04A2D
	push	bx	;@04A30
	call	NEGATE_NUMBER	;@04A31
	pop	bx	;@04A34
	ret	;@04A35
@@3:	call	DIVIDE_CHECKED	;@04A36
	mov	ax, dx	;@04A39
	mov	word ptr ds:[NUMBER_BUFFER], ax	;@04A3B
	xor	dx, dx	;@04A3E
	mov	word ptr ds:[NUMBER_BUFFER+2], dx	;@04A40
	mov	byte ptr ds:[NUMBER_BUFFER+4], dl	;@04A44
	mov	bx, NUMBER_BUFFER	;@04A48
	ret	;@04A4B
; SIGNED_MUL, SIGNED_DIV, SIGNED_MOD: DX:AX by DI:CX, the signs (BH, BL) taken off first and put
; back after; a 32-bit product's overflow is reported.
SIGNED_MUL:	and	bh, bh	;@04A4C
	je	@@1	;@04A4E
	not	ax	;@04A50
	not	dx	;@04A52
	add	ax, 1	;@04A54
	adc	dx, 0	;@04A57
	and	bl, bl	;@04A5A
	je	@@2	;@04A5C
	not	cx	;@04A5E
	not	di	;@04A60
	add	cx, 1	;@04A62
	adc	di, 0	;@04A65
	jmp	short MUL_CHECKED	;@04A68
@@1:	and	bl, bl	;@04A6A
	je	MUL_CHECKED	;@04A6C
	not	cx	;@04A6E
	not	di	;@04A70
	add	cx, 1	;@04A72
	adc	di, 0	;@04A75
@@2:	call	MUL_CHECKED	;@04A78
	push	bx	;@04A7B
	call	NEGATE_NUMBER	;@04A7C
	pop	bx	;@04A7F
	ret	;@04A80
; MUL_CHECKED: DX:AX times DI:CX into the number at 53C2h (MUL_32), BX = 53C2h; "Value out of
; range" (NUMBER_RANGE_ERROR_2) past 32 bits.
MUL_CHECKED:	push	si	;@04A81
	mov	si, cx	;@04A82
	mov	bx, ax	;@04A84
	mov	cx, dx	;@04A86
	call	MUL_32	;@04A88
	jae	@@1	;@04A8B
	call	NUMBER_RANGE_ERROR_2	;@04A8D
@@1:	mov	bx, NUMBER_BUFFER	;@04A90
	pop	si	;@04A93
	ret	;@04A94
; MUL_32_RESULT: MUL_32, then CX:BX = the product; when it does not fit 32 bits, CX:BX = 0 and carry
; set.
MUL_32_RESULT:	call	MUL_32	;@04A95
	jb	@@1	;@04A98
	mov	bx, word ptr ds:[NUMBER_BUFFER]	;@04A9A
	mov	cx, word ptr ds:[NUMBER_BUFFER+2]	;@04A9E
	ret	;@04AA2
@@1:	xor	bx, bx	;@04AA3
	xor	cx, cx	;@04AA5
	stc	;@04AA7
	ret	;@04AA8
; PUT_HEX_WORD: AX in four hex digits at ES:DI.
PUT_HEX_WORD:	push	ax	;@04AA9
	mov	al, ah	;@04AAA
	call	@@1	;@04AAC
	pop	ax	;@04AAF
@@1:	mov	ah, al	;@04AB0
	mov	cl, 4	;@04AB2
	shr	al, cl	;@04AB4
	call	@@2	;@04AB6
	mov	al, ah	;@04AB9
	and	al, 0Fh	;@04ABB
@@2:	cmp	al, 0Ah	;@04ABD
	jae	@@3	;@04ABF
	add	al, 30h	;@04AC1
	stosb	;@04AC3
	ret	;@04AC4
@@3:	add	al, 37h	;@04AC5
	stosb	;@04AC7
	ret	;@04AC8
; COPY_SYMBOL_NAME: copy the name of the symbol AX to ES:DI.
COPY_SYMBOL_NAME:	push	es	;@04AC9
	push	di	;@04ACA
	mov	es, ax	;@04ACB
	call	SYMBOL_NAME	;@04ACD
	push	es	;@04AD0
	pop	ds	;@04AD1
	mov	si, di	;@04AD2
	pop	di	;@04AD4
	pop	es	;@04AD5
	rep movsb	;@04AD6
	push	ss	;@04AD8
	pop	ds	;@04AD9
	ret	;@04ADA
; COPY_STRING_2: copy the zero-ended string at SI to DI, without the zero.
COPY_STRING_2:	lodsb	;@04ADB
	and	al, al	;@04ADC
	je	@@1	;@04ADE
	stosb	;@04AE0
	jmp	COPY_STRING_2	;@04AE1
@@1:	ret	;@04AE3
; MUL_32, MUL_32_RESULT: CX:BX times DI:SI into 53C2h (carry when it does not fit 32 bits).
MUL_32:	mov	ax, bx	;@04AE4
	mul	si	;@04AE6
	mov	word ptr ds:[NUMBER_BUFFER], ax	;@04AE8
	mov	word ptr ds:[NUMBER_BUFFER+2], dx	;@04AEB
	mov	byte ptr ds:[NUMBER_BUFFER+4], 0	;@04AEF
	jcxz	@@2	;@04AF4
	and	di, di	;@04AF6
	je	@@3	;@04AF8
@@1:	stc	;@04AFA
	ret	;@04AFB
@@2:	mov	ax, bx	;@04AFC
	mul	di	;@04AFE
	add	word ptr ds:[NUMBER_BUFFER+2], ax	;@04B00
	adc	dx, 0	;@04B04
	and	dx, dx	;@04B07
	jne	@@1	;@04B09
	ret	;@04B0B
@@3:	mov	ax, cx	;@04B0C
	mul	si	;@04B0E
	add	word ptr ds:[NUMBER_BUFFER+2], ax	;@04B10
	adc	dx, 0	;@04B14
	and	dx, dx	;@04B17
	jne	@@1	;@04B19
	ret	;@04B1B
; PARSE_RADIX_SUFFIX: a number by its last character: B binary, Q or O octal, D decimal, H hex;
; otherwise the current radix.
PARSE_RADIX_SUFFIX:	add	di, cx	;@04B1C
	mov	al, byte ptr es:[di-1]	;@04B1E
	sub	di, cx	;@04B22
	dec	cx	;@04B24
	cmp	al, 42h	;@04B25
	jne	@@2	;@04B27
@@1:	call	PARSE_BINARY	;@04B29
	jmp	short @@10	;@04B2C
@@2:	cmp	al, 51h	;@04B2E
	je	@@3	;@04B30
	cmp	al, 4Fh	;@04B32
	jne	@@4	;@04B34
@@3:	call	PARSE_OCTAL	;@04B36
	jmp	short @@10	;@04B39
@@4:	cmp	al, 44h	;@04B3B
	jne	@@6	;@04B3D
@@5:	call	PARSE_DECIMAL	;@04B3F
	jmp	short @@10	;@04B42
@@6:	cmp	al, 48h	;@04B44
	jne	@@8	;@04B46
@@7:	call	PARSE_HEX	;@04B48
	jmp	short @@10	;@04B4B
@@8:	cmp	al, 52h	;@04B4D
	jne	@@9	;@04B4F
	call	NUMBER_ILLEGAL_2	;@04B51
	jmp	short @@10	;@04B54
@@9:	inc	cx	;@04B56
	mov	al, byte ptr ds:[RADIX_AND_STACK_FLAGS]	;@04B57
	and	al, 0Fh	;@04B5A
	je	@@5	;@04B5C
	inc	al	;@04B5E
	cmp	al, 2	;@04B60
	je	@@1	;@04B62
	cmp	al, 8	;@04B64
	je	@@3	;@04B66
	cmp	al, 10h	;@04B68
	je	@@7	;@04B6A
	jmp	@@5	;@04B6C
@@10:	ret	;@04B6E
; CHECK_HEX_LENGTH_LONG, CHECK_HEX_LENGTH: a hex real (R suffix) must have exactly BL digits (one
; more with a leading 0; CHECK_HEX_LENGTH: 8), else "Illegal number"; then parsed as hex
; (PARSE_HEX_LONG, PARSE_HEX).
CHECK_HEX_LENGTH_LONG:	mov	al, byte ptr es:[di]	;@04B6F
	cmp	al, 30h	;@04B72
	jne	@@1	;@04B74
	inc	bl	;@04B76
@@1:	cmp	cl, bl	;@04B78
	jne	PARSE_HEX_LONG_TO_NUMBER_ILLEGAL	;@04B7A
; PARSE_HEX_LONG: the CX hex digits at ES:DI into the DX-word number at 53C2h, negated for a minus;
; "Illegal number" for a bad digit, "Value out of range" on overflow.
PARSE_HEX_LONG:	mov	bx, NUMBER_BUFFER	;@04B7C
	call	CLEAR_MULTIWORD	;@04B7F
@@1:	mov	al, byte ptr es:[di]	;@04B82
	sub	al, 30h	;@04B85
	jb	PARSE_HEX_LONG_TO_NUMBER_ILLEGAL	;@04B87
	cmp	al, 0Ah	;@04B89
	jb	@@2	;@04B8B
	add	al, 30h	;@04B8D
	sub	al, 41h	;@04B8F
	jb	PARSE_HEX_LONG_TO_NUMBER_ILLEGAL	;@04B91
	add	al, 0Ah	;@04B93
	cmp	al, 10h	;@04B95
	jae	PARSE_HEX_LONG_TO_NUMBER_ILLEGAL	;@04B97
@@2:	mov	bx, NUMBER_BUFFER	;@04B99
	call	SHL_MULTIWORD	;@04B9C
	jb	@@3	;@04B9F
	call	SHL_MULTIWORD	;@04BA1
	jb	@@3	;@04BA4
	call	SHL_MULTIWORD	;@04BA6
	jb	@@3	;@04BA9
	call	SHL_MULTIWORD	;@04BAB
	jb	@@3	;@04BAE
	add	byte ptr ds:[NUMBER_BUFFER], al	;@04BB0
	inc	di	;@04BB4
	loop	@@1	;@04BB5
	jmp	NEGATE_MULTIWORD	;@04BB7
@@3:	jmp	NUMBER_RANGE_ERROR	;@04BBA
; PARSE_HEX_LONG_TO_NUMBER_ILLEGAL: go on at NUMBER_ILLEGAL: a jump island placed after PARSE_HEX_LONG.
PARSE_HEX_LONG_TO_NUMBER_ILLEGAL:	jmp	NUMBER_ILLEGAL	;@04BBD
; PARSE_DECIMAL_LONG: the CX decimal digits at ES:DI into the DX-word number at 53C2h, negated for a
; minus;
; "Illegal number" for a bad digit, "Value out of range" on overflow.
PARSE_DECIMAL_LONG:	mov	bx, NUMBER_BUFFER	;@04BC0
	call	CLEAR_MULTIWORD	;@04BC3
@@1:	mov	al, byte ptr es:[di]	;@04BC6
	sub	al, 30h	;@04BC9
	jb	PARSE_DECIMAL_LONG_TO_NUMBER_ILLEGAL	;@04BCB
	cmp	al, 0Ah	;@04BCD
	jae	PARSE_DECIMAL_LONG_TO_NUMBER_ILLEGAL	;@04BCF
	push	ax	;@04BD1
	mov	bx, NUMBER_BUFFER	;@04BD2
	mov	ax, OLD_DIVIDE_VECTOR+4	;@04BD5
	call	COPY_MULTIWORD	;@04BD8
	call	SHL_MULTIWORD	;@04BDB
	jb	PARSE_DECIMAL_RANGE_POP	;@04BDE
	call	SHL_MULTIWORD	;@04BE0
	jb	PARSE_DECIMAL_RANGE_POP	;@04BE3
	mov	ax, bx	;@04BE5
	mov	bx, OLD_DIVIDE_VECTOR+4	;@04BE7
	call	ADD_MULTIWORD	;@04BEA
	jb	PARSE_DECIMAL_RANGE_POP	;@04BED
	mov	bx, NUMBER_BUFFER	;@04BEF
	call	SHL_MULTIWORD	;@04BF2
	jb	PARSE_DECIMAL_RANGE_POP	;@04BF5
	pop	ax	;@04BF7
	mov	bx, NUMBER_BUFFER	;@04BF8
	call	ADD_BYTE_MULTIWORD	;@04BFB
	jb	PARSE_DECIMAL_LONG_TO_NUMBER_RANGE_ERROR	;@04BFE
	inc	di	;@04C00
	loop	@@1	;@04C01
; PARSE_DECIMAL_LONG_TO_NEGATE_MULTIWORD: go on at NEGATE_MULTIWORD: a jump island placed after PARSE_DECIMAL_LONG.
PARSE_DECIMAL_LONG_TO_NEGATE_MULTIWORD:	jmp	NEGATE_MULTIWORD	;@04C03
; PARSE_DECIMAL_RANGE_POP: a word popped, then "Value out of range".
PARSE_DECIMAL_RANGE_POP:	pop	ax	;@04C06
; PARSE_DECIMAL_LONG_TO_NUMBER_RANGE_ERROR: go on at NUMBER_RANGE_ERROR: a jump island placed after PARSE_DECIMAL_LONG_TO_NEGATE_MULTIWORD.
PARSE_DECIMAL_LONG_TO_NUMBER_RANGE_ERROR:	jmp	NUMBER_RANGE_ERROR	;@04C07
; PARSE_DECIMAL_LONG_TO_NUMBER_ILLEGAL: go on at NUMBER_ILLEGAL: a jump island placed after PARSE_DECIMAL_LONG_TO_NEGATE_MULTIWORD.
PARSE_DECIMAL_LONG_TO_NUMBER_ILLEGAL:	jmp	NUMBER_ILLEGAL	;@04C0A
; PARSE_PACKED_DECIMAL: the CX decimal digits at ES:DI as a packed decimal (one digit per four
; bits) in the DX-word number at 53C2h, for DT without a suffix; a minus sets the top bit
; (SIGN_TOP_BIT); "Illegal number" for a bad digit, "Value out of range" past its size. (formerly
; PARSE_DECIMAL_MULTIWORD).
PARSE_PACKED_DECIMAL:	mov	bx, NUMBER_BUFFER	;@04C0D
	call	CLEAR_MULTIWORD	;@04C10
@@1:	mov	al, byte ptr es:[di]	;@04C13
	sub	al, 30h	;@04C16
	jb	@@3	;@04C18
	cmp	al, 0Ah	;@04C1A
	jae	@@3	;@04C1C
	mov	bx, NUMBER_BUFFER	;@04C1E
	call	SHL_MULTIWORD	;@04C21
	jb	@@2	;@04C24
	call	SHL_MULTIWORD	;@04C26
	jb	@@2	;@04C29
	call	SHL_MULTIWORD	;@04C2B
	jb	@@2	;@04C2E
	call	SHL_MULTIWORD	;@04C30
	jb	@@2	;@04C33
	add	byte ptr ds:[NUMBER_BUFFER], al	;@04C35
	inc	di	;@04C39
	loop	@@1	;@04C3A
	jmp	SIGN_TOP_BIT	;@04C3C
@@2:	jmp	NUMBER_RANGE_ERROR	;@04C3F
@@3:	jmp	NUMBER_ILLEGAL	;@04C42
; PARSE_OCTAL_LONG: the CX octal digits at ES:DI into the DX-word number at 53C2h, negated for a
; minus;
; "Illegal number" for a bad digit, "Value out of range" on overflow.
PARSE_OCTAL_LONG:	mov	bx, NUMBER_BUFFER	;@04C45
	call	CLEAR_MULTIWORD	;@04C48
@@1:	mov	al, byte ptr es:[di]	;@04C4B
	sub	al, 30h	;@04C4E
	jb	@@3	;@04C50
	cmp	al, 8	;@04C52
	jae	@@3	;@04C54
	mov	bx, NUMBER_BUFFER	;@04C56
	call	SHL_MULTIWORD	;@04C59
	jb	@@2	;@04C5C
	call	SHL_MULTIWORD	;@04C5E
	jb	@@2	;@04C61
	call	SHL_MULTIWORD	;@04C63
	jb	@@2	;@04C66
	add	byte ptr ds:[NUMBER_BUFFER], al	;@04C68
	inc	di	;@04C6C
	loop	@@1	;@04C6D
	jmp	NEGATE_MULTIWORD	;@04C6F
@@2:	jmp	NUMBER_RANGE_ERROR	;@04C72
@@3:	jmp	NUMBER_ILLEGAL	;@04C75
; PARSE_BINARY_LONG, PARSE_OCTAL_LONG, PARSE_DECIMAL_LONG, PARSE_HEX_LONG: the CX binary, octal,
; decimal or hex digits at ES:DI into the DX-word number at 53C2h, negated for a minus
; (NEGATE_MULTIWORD), for DF, DQ and DT values; "Illegal number" for a bad digit, "Value out of
; range" on overflow.
PARSE_BINARY_LONG:	mov	bx, NUMBER_BUFFER	;@04C78
	call	CLEAR_MULTIWORD	;@04C7B
@@1:	mov	al, byte ptr es:[di]	;@04C7E
	sub	al, 30h	;@04C81
	jb	@@3	;@04C83
	cmp	al, 2	;@04C85
	jae	@@3	;@04C87
	mov	bx, NUMBER_BUFFER	;@04C89
	call	SHL_MULTIWORD	;@04C8C
	jb	@@2	;@04C8F
	add	byte ptr ds:[NUMBER_BUFFER], al	;@04C91
	inc	di	;@04C95
	loop	@@1	;@04C96
	jmp	NEGATE_MULTIWORD	;@04C98
@@2:	jmp	NUMBER_RANGE_ERROR	;@04C9B
@@3:	jmp	NUMBER_ILLEGAL	;@04C9E
; REAL_TO_DOUBLE, REAL_TO_FLOAT: PARSE_REAL, then the 80-bit real at BX (53C2h) rounded and packed
; there into an 8-byte IEEE double (REAL_TO_DOUBLE) or a 4-byte float (REAL_TO_FLOAT); "Value out
; of range" when its exponent does not fit.
REAL_TO_DOUBLE:	call	PARSE_REAL	;@04CA1
	push	si	;@04CA4
	mov	si, bx	;@04CA5
	mov	cx, 4	;@04CA7
	mov	ax, 200h	;@04CAA
	call	REAL_ROUND	;@04CAD
	pop	si	;@04CB0
	mov	ax, word ptr [bx+1]	;@04CB1
	mov	word ptr [bx], ax	;@04CB4
	mov	ax, word ptr [bx+3]	;@04CB6
	mov	word ptr [bx+2], ax	;@04CB9
	mov	ax, word ptr [bx+5]	;@04CBC
	mov	word ptr [bx+4], ax	;@04CBF
	mov	al, byte ptr [bx+7]	;@04CC2
	mov	byte ptr [bx+6], al	;@04CC5
	mov	cx, 3	;@04CC8
@@1:	shr	byte ptr [bx+6], 1	;@04CCB
	rcr	word ptr [bx+4], 1	;@04CCE
	rcr	word ptr [bx+2], 1	;@04CD1
	rcr	word ptr [bx], 1	;@04CD4
	loop	@@1	;@04CD6
	and	word ptr [bx+6], 0Fh	;@04CD8
	mov	ax, word ptr [bx+RW_EXP]	;@04CDC
	and	ax, 7FFFh	;@04CDF
	je	@@2	;@04CE2
	sub	ax, 3FFFh	;@04CE4
	add	ax, 3FFh	;@04CE7
	test	ah, 0F8h	;@04CEA
	je	@@2	;@04CED
	mov	dx, 8	;@04CEF
	jmp	NUMBER_RANGE_ERROR	;@04CF2
@@2:	shl	ax, 1	;@04CF5
	shl	ax, 1	;@04CF7
	shl	ax, 1	;@04CF9
	shl	ax, 1	;@04CFB
	or	word ptr [bx+6], ax	;@04CFD
	mov	al, byte ptr [bx+RW_SIGN]	;@04D00
	and	al, 80h	;@04D03
	or	byte ptr [bx+7], al	;@04D05
	ret	;@04D08
; PARSE_REAL: a real number (digits, ".", "E" and exponent) into the 80-bit form at 53C2h.
PARSE_REAL:	mov	dx, 4	;@04D09
	mov	bx, NUMBER_BUFFER	;@04D0C
	call	CLEAR_MULTIWORD	;@04D0F
	mov	word ptr ds:[NUMBER_BUFFER+8], 403Eh	;@04D12
	xor	dx, dx	;@04D18
@@1:	mov	al, byte ptr es:[di]	;@04D1A
	cmp	al, 45h	;@04D1D
	je	@@8	;@04D1F
	cmp	al, 2Eh	;@04D21
	jne	@@2	;@04D23
	mov	dl, 0FFh	;@04D25
	jmp	short @@4	;@04D27
@@2:	sub	al, 30h	;@04D29
	jb	@@7	;@04D2B
	cmp	al, 0Ah	;@04D2D
	jae	@@7	;@04D2F
	and	dl, dl	;@04D31
	je	@@3	;@04D33
	dec	word ptr ds:[NUMBER_BUFFER+8]	;@04D35
@@3:	and	dh, dh	;@04D39
	jne	@@6	;@04D3B
	push	dx	;@04D3D
	push	ax	;@04D3E
	mov	bx, NUMBER_BUFFER	;@04D3F
	mov	ax, OLD_DIVIDE_VECTOR+4	;@04D42
	mov	dx, 4	;@04D45
	call	COPY_MULTIWORD	;@04D48
	mov	bx, OLD_DIVIDE_VECTOR+4	;@04D4B
	call	SHL_MULTIWORD	;@04D4E
	jb	@@5	;@04D51
	call	SHL_MULTIWORD	;@04D53
	jb	@@5	;@04D56
	mov	ax, bx	;@04D58
	mov	bx, NUMBER_BUFFER	;@04D5A
	call	ADD_MULTIWORD	;@04D5D
	jb	@@5	;@04D60
	mov	bx, OLD_DIVIDE_VECTOR+4	;@04D62
	call	SHL_MULTIWORD	;@04D65
	jb	@@5	;@04D68
	pop	ax	;@04D6A
	push	ax	;@04D6B
	call	ADD_BYTE_MULTIWORD	;@04D6C
	jb	@@5	;@04D6F
	mov	ax, NUMBER_BUFFER	;@04D71
	mov	bx, OLD_DIVIDE_VECTOR+4	;@04D74
	call	COPY_MULTIWORD	;@04D77
	pop	ax	;@04D7A
	pop	dx	;@04D7B
@@4:	inc	di	;@04D7C
	loop	@@1	;@04D7D
	jmp	short @@13	;@04D7F
@@5:	pop	ax	;@04D81
	pop	dx	;@04D82
	mov	dh, 0FFh	;@04D83
@@6:	inc	word ptr ds:[NUMBER_BUFFER+8]	;@04D85
	jmp	@@4	;@04D89
@@7:	jmp	@@16	;@04D8B
@@8:	inc	di	;@04D8E
	dec	cx	;@04D8F
	je	@@13	;@04D90
	mov	al, byte ptr es:[di]	;@04D92
	cmp	al, 2Dh	;@04D95
	mov	dl, 0FFh	;@04D97
	je	@@9	;@04D99
	xor	dl, dl	;@04D9B
	cmp	al, 2Bh	;@04D9D
	jne	@@10	;@04D9F
@@9:	inc	di	;@04DA1
	dec	cx	;@04DA2
	je	@@13	;@04DA3
@@10:	xor	bx, bx	;@04DA5
@@11:	mov	al, byte ptr es:[di]	;@04DA7
	sub	al, 30h	;@04DAA
	jb	@@16	;@04DAC
	cmp	al, 0Ah	;@04DAE
	jae	@@16	;@04DB0
	mov	bp, bx	;@04DB2
	shl	bx, 1	;@04DB4
	jb	@@15	;@04DB6
	shl	bx, 1	;@04DB8
	jb	@@15	;@04DBA
	add	bx, bp	;@04DBC
	jb	@@15	;@04DBE
	shl	bx, 1	;@04DC0
	jb	@@15	;@04DC2
	xor	ah, ah	;@04DC4
	add	bx, ax	;@04DC6
	jb	@@15	;@04DC8
	inc	di	;@04DCA
	loop	@@11	;@04DCB
	and	dl, dl	;@04DCD
	je	@@12	;@04DCF
	neg	bx	;@04DD1
@@12:	add	word ptr ds:[NUMBER_BUFFER+8], bx	;@04DD3
	test	byte ptr ds:[NUMBER_BUFFER+9], 80h	;@04DD7
	jne	@@15	;@04DDC
@@13:	mov	dx, word ptr ds:[NUMBER_BUFFER+8]	;@04DDE
	sub	dx, 403Eh	;@04DE2
	push	dx	;@04DE6
	mov	bx, NUMBER_BUFFER	;@04DE7
	call	REAL_NORMALIZE	;@04DEA
	pop	dx	;@04DED
	jb	@@15	;@04DEE
	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0	;@04DF0
	je	@@14	;@04DF5
	or	byte ptr ds:[NUMBER_BUFFER+9], 80h	;@04DF7
@@14:	push	si	;@04DFC
	mov	bx, NUMBER_BUFFER	;@04DFD
	call	REAL_SCALE_POWER10	;@04E00
	pop	si	;@04E03
	jb	@@15	;@04E04
	mov	bx, NUMBER_BUFFER	;@04E06
	ret	;@04E09
@@15:	mov	dx, 5	;@04E0A
	jmp	NUMBER_RANGE_ERROR	;@04E0D
@@16:	mov	dx, 5	;@04E10
	jmp	NUMBER_ILLEGAL	;@04E13
; QUOTED_VALUE_LONG: a quoted string's characters as a DX-word number at 53C2h.
QUOTED_VALUE_LONG:	mov	bx, NUMBER_BUFFER	;@04E16
	call	CLEAR_MULTIWORD	;@04E19
	mov	ah, byte ptr es:[di]	;@04E1C
	inc	di	;@04E1F
	dec	cx	;@04E20
@@1:	jcxz	@@3	;@04E21
	mov	al, byte ptr es:[di]	;@04E23
	inc	di	;@04E26
	dec	cx	;@04E27
	cmp	al, ah	;@04E28
	jne	@@2	;@04E2A
	jcxz	@@4	;@04E2C
	inc	di	;@04E2E
	dec	cx	;@04E2F
@@2:	mov	bx, NUMBER_BUFFER	;@04E30
	call	SHL_BYTE_MULTIWORD	;@04E33
	and	al, al	;@04E36
	je	@@1	;@04E38
	jmp	NUMBER_RANGE_ERROR	;@04E3A
@@3:	mov	cx, 8062h	;@04E3D
	push	dx	;@04E40
	call	ERROR_REPORT	;@04E41
	pop	dx	;@04E44
@@4:	jmp	SIGN_TOP_BIT	;@04E45
; CHECK_HEX_LENGTH: a DD hex real (R suffix) must have 8 digits (9 with a leading 0), else "Illegal
; number";
; then PARSE_HEX.
CHECK_HEX_LENGTH:	mov	bl, 8	;@04E48
	mov	al, byte ptr es:[di]	;@04E4A
	cmp	al, 30h	;@04E4D
	jne	@@1	;@04E4F
	inc	bl	;@04E51
@@1:	cmp	cl, bl	;@04E53
; PARSE_HEX_LENGTH_FAIL: CHECK_HEX_LENGTH's failure: "Illegal number".
PARSE_HEX_LENGTH_FAIL:	jne	PARSE_HEX_TO_NUMBER_ILLEGAL_2	;@04E55
; PARSE_HEX: the CX hex digits at ES:DI as a 32-bit number in DX:BX (SET_NUMBER); "Illegal number"
; for a bad
; digit, "Value out of range" on overflow.
PARSE_HEX:	xor	dx, dx	;@04E57
	xor	bx, bx	;@04E59
@@1:	mov	al, byte ptr es:[di]	;@04E5B
	sub	al, 30h	;@04E5E
	jb	PARSE_HEX_TO_NUMBER_ILLEGAL_2	;@04E60
	cmp	al, 0Ah	;@04E62
	jb	@@2	;@04E64
	add	al, 30h	;@04E66
	sub	al, 41h	;@04E68
	jb	PARSE_HEX_TO_NUMBER_ILLEGAL_2	;@04E6A
	add	al, 0Ah	;@04E6C
	cmp	al, 10h	;@04E6E
	jae	PARSE_HEX_TO_NUMBER_ILLEGAL_2	;@04E70
@@2:	shl	bx, 1	;@04E72
	rcl	dx, 1	;@04E74
	jb	@@3	;@04E76
	shl	bx, 1	;@04E78
	rcl	dx, 1	;@04E7A
	jb	@@3	;@04E7C
	shl	bx, 1	;@04E7E
	rcl	dx, 1	;@04E80
	jb	@@3	;@04E82
	shl	bx, 1	;@04E84
	rcl	dx, 1	;@04E86
	jb	@@3	;@04E88
	add	bl, al	;@04E8A
	inc	di	;@04E8C
	loop	@@1	;@04E8D
	jmp	SET_NUMBER	;@04E8F
@@3:	jmp	NUMBER_RANGE_ERROR_2	;@04E92
; PARSE_HEX_TO_NUMBER_ILLEGAL_2: go on at NUMBER_ILLEGAL_2: a jump island placed after PARSE_HEX.
PARSE_HEX_TO_NUMBER_ILLEGAL_2:	jmp	NUMBER_ILLEGAL_2	;@04E95
; PARSE_DECIMAL: the CX decimal digits at ES:DI as a 32-bit number in DX:BX (SET_NUMBER); "Illegal
; number" for a
; bad digit, "Value out of range" on overflow.
PARSE_DECIMAL:	xor	bx, bx	;@04E98
	xor	dx, dx	;@04E9A
@@1:	mov	al, byte ptr es:[di]	;@04E9C
	sub	al, 30h	;@04E9F
	jb	@@3	;@04EA1
	cmp	al, 0Ah	;@04EA3
	jae	@@3	;@04EA5
	shl	bx, 1	;@04EA7
	rcl	dx, 1	;@04EA9
	jb	@@2	;@04EAB
	mov	word ptr ds:[NUMBER_BUFFER], bx	;@04EAD
	mov	word ptr ds:[NUMBER_BUFFER+2], dx	;@04EB1
	shl	bx, 1	;@04EB5
	rcl	dx, 1	;@04EB7
	jb	@@2	;@04EB9
	shl	bx, 1	;@04EBB
	rcl	dx, 1	;@04EBD
	jb	@@2	;@04EBF
	add	bx, word ptr ds:[NUMBER_BUFFER]	;@04EC1
	adc	dx, word ptr ds:[NUMBER_BUFFER+2]	;@04EC5
	jb	@@2	;@04EC9
	cbw	;@04ECB
	add	bx, ax	;@04ECC
	adc	dx, 0	;@04ECE
	jb	@@2	;@04ED1
	inc	di	;@04ED3
	loop	@@1	;@04ED4
	jmp	SET_NUMBER	;@04ED6
@@2:	jmp	NUMBER_RANGE_ERROR_2	;@04ED9
@@3:	jmp	NUMBER_ILLEGAL_2	;@04EDC
; REAL_TO_FLOAT: PARSE_REAL, then the 80-bit real at BX rounded and packed into a 4-byte float
; there;
; "Value out of range" when its exponent does not fit.
REAL_TO_FLOAT:	call	PARSE_REAL	;@04EDF
	push	si	;@04EE2
	mov	si, bx	;@04EE3
	add	si, 4	;@04EE5
	mov	cx, 2	;@04EE8
	mov	ax, 80h	;@04EEB
	call	REAL_ROUND	;@04EEE
	pop	si	;@04EF1
	mov	ax, word ptr [bx+6]	;@04EF2
	mov	word ptr [bx+1], ax	;@04EF5
	mov	al, byte ptr [bx+5]	;@04EF8
	mov	byte ptr [bx], al	;@04EFB
	and	word ptr [bx+2], 7Fh	;@04EFD
	mov	ax, word ptr [bx+RW_EXP]	;@04F01
	and	ax, 7FFFh	;@04F04
	je	@@1	;@04F07
	sub	ax, 3FFFh	;@04F09
	add	ax, 7Fh	;@04F0C
	and	ah, ah	;@04F0F
	je	@@1	;@04F11
	jmp	NUMBER_RANGE_ERROR_2	;@04F13
@@1:	mov	cl, 7	;@04F16
	shl	ax, cl	;@04F18
	or	word ptr [bx+2], ax	;@04F1A
	mov	al, byte ptr [bx+RW_SIGN]	;@04F1D
	and	al, 80h	;@04F20
	or	byte ptr [bx+3], al	;@04F22
	ret	;@04F25
; PARSE_OCTAL: the CX octal digits at ES:DI as a 32-bit number in DX:BX (SET_NUMBER); "Illegal
; number" for a
; bad digit, "Value out of range" on overflow.
PARSE_OCTAL:	xor	bx, bx	;@04F26
	xor	dx, dx	;@04F28
@@1:	mov	al, byte ptr es:[di]	;@04F2A
	sub	al, 30h	;@04F2D
	jb	@@3	;@04F2F
	cmp	al, 8	;@04F31
	jae	@@3	;@04F33
	shl	bx, 1	;@04F35
	rcl	dx, 1	;@04F37
	jb	@@2	;@04F39
	shl	bx, 1	;@04F3B
	rcl	dx, 1	;@04F3D
	jb	@@2	;@04F3F
	shl	bx, 1	;@04F41
	rcl	dx, 1	;@04F43
	jb	@@2	;@04F45
	add	bl, al	;@04F47
	inc	di	;@04F49
	loop	@@1	;@04F4A
	jmp	SET_NUMBER	;@04F4C
@@2:	jmp	NUMBER_RANGE_ERROR_2	;@04F4F
@@3:	jmp	NUMBER_ILLEGAL_2	;@04F52
; PARSE_BINARY, PARSE_OCTAL, PARSE_DECIMAL, PARSE_HEX: the CX digits at ES:DI as a 32-bit number
; in DX:BX ([53C2h]); too many digits overflow.
PARSE_BINARY:	xor	bx, bx	;@04F55
	xor	dx, dx	;@04F57
@@1:	mov	al, byte ptr es:[di]	;@04F59
	sub	al, 30h	;@04F5C
	jb	@@3	;@04F5E
	cmp	al, 2	;@04F60
	jae	@@3	;@04F62
	shl	bx, 1	;@04F64
	rcl	dx, 1	;@04F66
	jb	@@2	;@04F68
	add	bl, al	;@04F6A
	inc	di	;@04F6C
	loop	@@1	;@04F6D
	jmp	SET_NUMBER	;@04F6F
@@2:	jmp	NUMBER_RANGE_ERROR_2	;@04F72
@@3:	jmp	NUMBER_ILLEGAL_2	;@04F75
; QUOTED_VALUE, QUOTED_VALUE_2: the quoted string at ES:DI (CX long, a doubled quote standing for
; one); without its closing quote it is "Missing end quote". QUOTED_VALUE: its characters as a
; number at 53C2h, the last one in the low byte, at most two characters (four in Ideal mode or
; under .386, MODE_FLAGS 1008h), more being "Value out of range"; then NEGATE_IF_MINUS.
; QUOTED_VALUE_2: the characters stored in order at 53C2h (no limit here) and CX = their count,
; then SMALL_NUMBER_SIGN.
QUOTED_VALUE:	xor	dx, dx	;@04F78
	mov	word ptr ds:[NUMBER_BUFFER], dx	;@04F7A
	mov	word ptr ds:[NUMBER_BUFFER+2], dx	;@04F7E
	mov	byte ptr ds:[NUMBER_BUFFER+4], dl	;@04F82
	mov	ah, byte ptr es:[di]	;@04F86
	inc	di	;@04F89
	dec	cx	;@04F8A
@@1:	jcxz	@@4	;@04F8B
	mov	al, byte ptr es:[di]	;@04F8D
	inc	di	;@04F90
	dec	cx	;@04F91
	cmp	al, ah	;@04F92
	jne	@@2	;@04F94
	jcxz	@@5	;@04F96
	inc	di	;@04F98
	dec	cx	;@04F99
@@2:	cmp	byte ptr ds:[NUMBER_BUFFER+1], 0	;@04F9A
	jne	@@6	;@04F9F
@@3:	mov	bx, word ptr ds:[NUMBER_BUFFER+1]	;@04FA1
	mov	word ptr ds:[NUMBER_BUFFER+2], bx	;@04FA5
	mov	bl, al	;@04FA9
	mov	bh, byte ptr ds:[NUMBER_BUFFER]	;@04FAB
	mov	word ptr ds:[NUMBER_BUFFER], bx	;@04FAF
	jmp	@@1	;@04FB3
@@4:	push	dx	;@04FB5
	mov	cx, 8062h	;@04FB6
	call	ERROR_REPORT	;@04FB9
	pop	dx	;@04FBC
@@5:	jmp	NEGATE_IF_MINUS	;@04FBD
@@6:	test	word ptr ds:[MODE_FLAGS], 1008h	;@04FC0
	je	NUMBER_RANGE_ERROR_2	;@04FC6
	cmp	byte ptr ds:[NUMBER_BUFFER+3], 0	;@04FC8
	je	@@3	;@04FCD
	jmp	short NUMBER_RANGE_ERROR_2	;@04FCF
QUOTED_VALUE_2:	xor	dx, dx	;@04FD1
	mov	word ptr ds:[NUMBER_BUFFER], dx	;@04FD3
	mov	word ptr ds:[NUMBER_BUFFER+2], dx	;@04FD7
	mov	byte ptr ds:[NUMBER_BUFFER+4], dl	;@04FDB
	mov	ah, byte ptr es:[di]	;@04FDF
	xor	bx, bx	;@04FE2
	dec	cx	;@04FE4
	inc	di	;@04FE5
@@1:	jcxz	@@3	;@04FE6
	mov	al, byte ptr es:[di]	;@04FE8
	inc	di	;@04FEB
	dec	cx	;@04FEC
	cmp	al, ah	;@04FED
	jne	@@2	;@04FEF
	jcxz	@@4	;@04FF1
	inc	di	;@04FF3
	dec	cx	;@04FF4
@@2:	mov	byte ptr [bx+NUMBER_BUFFER], al	;@04FF5
	inc	bx	;@04FF9
	jmp	@@1	;@04FFA
@@3:	push	bx	;@04FFC
	mov	cx, 8062h	;@04FFD
	call	ERROR_REPORT	;@05000
	pop	bx	;@05003
@@4:	mov	cx, bx	;@05004
; SMALL_NUMBER_SIGN: a quoted value's sign applied (at most four characters for a negative one).
SMALL_NUMBER_SIGN:	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0	;@05006
	je	@@2	;@0500B
	cmp	cx, 5	;@0500D
	jb	@@1	;@05010
	call	NUMBER_RANGE_ERROR_2	;@05012
	mov	cx, 1	;@05015
	ret	;@05018
@@1:	call	NEGATE_IF_MINUS	;@05019
	mov	cx, 1	;@0501C
@@2:	ret	;@0501F
; FIND_DOT: zero flag when the CX characters at ES:DI hold a ".".
FIND_DOT:	push	di	;@05020
	push	cx	;@05021
	mov	al, 2Eh	;@05022
	repne scasb	;@05024
	pop	cx	;@05026
	pop	di	;@05027
	ret	;@05028
; NUMBER_RANGE_ERROR_2, NUMBER_RANGE_ERROR, NUMBER_ILLEGAL_2, NUMBER_ILLEGAL: the number parser's
; errors "Value out of range" and "Illegal number" (the _2 entries for a two-word number).
NUMBER_RANGE_ERROR_2:	mov	dx, 2	;@05029
NUMBER_RANGE_ERROR:	mov	cx, 14h	;@0502C
	jmp	short NUMBER_ERROR	;@0502F
NUMBER_ILLEGAL_2:	mov	dx, 2	;@05031
NUMBER_ILLEGAL:	mov	cx, 4	;@05034
; NUMBER_ERROR: the number parser's error CX: the DX words at 53C2h (and the byte after) cleared;
; then inside a trial parse the trial is given up (carry, SP from TRIAL_PARSE_SP), with
; ERRORS_HELD_OFF set it just returns, else ERROR_REPORT.
NUMBER_ERROR:	mov	bx, NUMBER_BUFFER	;@05037
	call	CLEAR_MULTIWORD	;@0503A
	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0	;@0503D
	jne	@@1	;@05042
	cmp	byte ptr ds:[ERRORS_HELD_OFF], 0	;@05044
	jne	@@2	;@05049
	jmp	ERROR_REPORT	;@0504B
@@1:	stc	;@0504E
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]	;@0504F
@@2:	ret	;@05053
; SIGN_TOP_BIT: a negative number's top bit flipped (a packed decimal's sign).
SIGN_TOP_BIT:	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0	;@05054
	je	@@1	;@05059
	mov	bx, NUMBER_BUFFER	;@0505B
	add	bx, dx	;@0505E
	add	bx, dx	;@05060
	xor	byte ptr [bx-1], 80h	;@05062
@@1:	ret	;@05066
; NEGATE_MULTIWORD: the DX-word number at 53C2h negated when the number had a minus
; (NUMBER_NEGATIVE).
NEGATE_MULTIWORD:	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0	;@05067
	je	@@2	;@0506C
	mov	bx, NUMBER_BUFFER	;@0506E
	push	cx	;@05071
	mov	cx, dx	;@05072
	stc	;@05074
@@1:	mov	ax, word ptr [bx]	;@05075
	not	ax	;@05077
	adc	ax, 0	;@05079
	mov	word ptr [bx], ax	;@0507C
	add	bx, 2	;@0507E
	loop	@@1	;@05081
	pop	cx	;@05083
@@2:	ret	;@05084
; CLEAR_MULTIWORD, COPY_MULTIWORD, ADD_MULTIWORD, ADD_BYTE_MULTIWORD, NEGATE_MULTIWORD: the
; DX-word numbers of the number parser (at BX): cleared, copied to AX, added to AX, AL added,
; negated when the number had a minus ([55D1h]).
CLEAR_MULTIWORD:	push	cx	;@05085
	mov	cx, dx	;@05086
	xor	ax, ax	;@05088
@@1:	mov	word ptr [bx], ax	;@0508A
	add	bx, 2	;@0508C
	loop	@@1	;@0508F
	mov	byte ptr [bx], al	;@05091
	pop	cx	;@05093
	ret	;@05094
; SHL_BYTE_MULTIWORD: the DX-word number at BX shifted up one byte, AL shifted in at the bottom;
; AL = the top byte shifted out (nonzero is overflow for QUOTED_VALUE_LONG) (formerly
; SWAP_BYTES_MULTIWORD).
SHL_BYTE_MULTIWORD:	push	cx	;@05095
	mov	cx, dx	;@05096
@@1:	xchg	byte ptr [bx], al	;@05098
	inc	bx	;@0509A
	xchg	byte ptr [bx], al	;@0509B
	inc	bx	;@0509D
	loop	@@1	;@0509E
	pop	cx	;@050A0
	ret	;@050A1
COPY_MULTIWORD:	push	es	;@050A2
	push	si	;@050A3
	push	di	;@050A4
	push	cx	;@050A5
	mov	si, bx	;@050A6
	mov	di, ax	;@050A8
	mov	cx, dx	;@050AA
	mov	ax, ss	;@050AC
	mov	es, ax	;@050AE
	rep movsw	;@050B0
	pop	cx	;@050B2
	pop	di	;@050B3
	pop	si	;@050B4
	pop	es	;@050B5
	ret	;@050B6
; SHL_MULTIWORD: shift the DX-word number at BX left by one bit (through carry).
SHL_MULTIWORD:	push	cx	;@050B7
	push	bx	;@050B8
	mov	cx, dx	;@050B9
	clc	;@050BB
@@1:	rcl	word ptr [bx], 1	;@050BC
	inc	bx	;@050BE
	inc	bx	;@050BF
	loop	@@1	;@050C0
	pop	bx	;@050C2
	pop	cx	;@050C3
	ret	;@050C4
ADD_MULTIWORD:	push	cx	;@050C5
	push	di	;@050C6
	mov	cx, dx	;@050C7
	mov	di, ax	;@050C9
	clc	;@050CB
@@1:	mov	ax, word ptr [bx]	;@050CC
	adc	word ptr [di], ax	;@050CE
	inc	bx	;@050D0
	inc	bx	;@050D1
	inc	di	;@050D2
	inc	di	;@050D3
	loop	@@1	;@050D4
	pop	di	;@050D6
	pop	cx	;@050D7
	ret	;@050D8
; ADD_BYTE_MULTIWORD: add AL (sign-extended) to the DX-word number at BX; carry out of the top word
; means overflow.
ADD_BYTE_MULTIWORD:	push	cx	;@050D9
	mov	cx, dx	;@050DA
	cbw	;@050DC
	clc	;@050DD
@@1:	adc	word ptr [bx], ax	;@050DE
	jae	@@2	;@050E0
	inc	bx	;@050E2
	inc	bx	;@050E3
	mov	ax, 0	;@050E4
	loop	@@1	;@050E7
@@2:	pop	cx	;@050E9
	ret	;@050EA
; SET_NUMBER, NEGATE_NUMBER: the parsed number at 53C2h (5 bytes): SET_NUMBER sets it to DX:BX
; (top byte 0) and goes on to NEGATE_IF_MINUS; NEGATE_NUMBER negates it.
SET_NUMBER:	mov	word ptr ds:[NUMBER_BUFFER], bx	;@050EB
	mov	word ptr ds:[NUMBER_BUFFER+2], dx	;@050EF
	mov	byte ptr ds:[NUMBER_BUFFER+4], 0	;@050F3
; NEGATE_IF_MINUS: NEGATE_NUMBER when the number was written with a minus ([55D1h]).
NEGATE_IF_MINUS:	cmp	byte ptr ds:[NUMBER_NEGATIVE], 0	;@050F8
	je	NEGATE_NUMBER_RET	;@050FD
NEGATE_NUMBER:	not	word ptr ds:[NUMBER_BUFFER]	;@050FF
	not	word ptr ds:[NUMBER_BUFFER+2]	;@05103
	not	byte ptr ds:[NUMBER_BUFFER+4]	;@05107
	add	word ptr ds:[NUMBER_BUFFER], 1	;@0510B
	adc	word ptr ds:[NUMBER_BUFFER+2], 0	;@05110
	adc	byte ptr ds:[NUMBER_BUFFER+4], 0	;@05115
; NEGATE_NUMBER_RET: return: a jump island placed after NEGATE_NUMBER.
NEGATE_NUMBER_RET:	ret	;@0511A
; REAL_SCALE_POWER10, REAL_NORMALIZE, REAL_ROUND: a real number's decimal exponent DX applied (times
; 5^n from the tables at 1B96h and 1C18h, the 2^n already in the exponent), its mantissa shifted until the top bit is set, and
; rounded.
REAL_SCALE_POWER10:	test	dh, 80h	;@0511B
	je	@@1	;@0511E
	neg	dx	;@05120
	mov	si, FLOAT_POWERS	;@05122
	mov	cx, 0Dh	;@05125
	cmp	dx, 4000h	;@05128
	jb	@@2	;@0512C
	stc	;@0512E
	ret	;@0512F
@@1:	mov	si, FLOAT_POWERS+82h	;@05130
	mov	cx, 0Eh	;@05133
	cmp	dx, 8000h	;@05136
	jb	@@2	;@0513A
	stc	;@0513C
	ret	;@0513D
@@2:	shr	dx, 1	;@0513E
	jae	@@3	;@05140
	mov	ax, OLD_DIVIDE_VECTOR+4	;@05142
	push	dx	;@05145
	push	bx	;@05146
	mov	dx, 5	;@05147
	call	COPY_MULTIWORD	;@0514A
	pop	di	;@0514D
	mov	bx, OLD_DIVIDE_VECTOR+4	;@0514E
	push	cx	;@05151
	call	REAL_MULTIPLY	;@05152
	pop	cx	;@05155
	pop	dx	;@05156
	mov	bx, di	;@05157
	jb	@@4	;@05159
@@3:	add	si, 0Ah	;@0515B
	loop	@@2	;@0515E
	clc	;@05160
@@4:	ret	;@05161
REAL_NORMALIZE:	mov	dx, 4	;@05162
	mov	cx, 40h	;@05165
@@1:	test	byte ptr [bx+RW_TOP], 80h	;@05168
	jne	@@2	;@0516C
	call	SHL_MULTIWORD	;@0516E
	dec	word ptr [bx+RW_EXP]	;@05171
	loop	@@1	;@05174
	mov	word ptr [bx+RW_EXP], 0	;@05176
	clc	;@0517B
	ret	;@0517C
@@2:	test	byte ptr [bx+RW_SIGN], 80h	;@0517D
	je	@@3	;@05181
	stc	;@05183
@@3:	ret	;@05184
; REAL_MULTIPLY: multiply the extended reals at BX and SI into DI (16 bytes there: the 8-word
; mantissa product is made at DI, then its top 4 words kept); the exponents added, less the bias
; 3FFEh, the signs combined; carry when the result is out of range (REAL_NORMALIZE). For a real
; number's power of ten (REAL_SCALE_POWER10: BX a copy at 55C6h, SI a FLOAT_POWERS entry).
REAL_MULTIPLY:	push	bx	;@05185
	push	si	;@05186
	push	di	;@05187
	mov	cx, 4	;@05188
	call	MULTIPLY_MULTIWORD	;@0518B
	pop	di	;@0518E
	pop	si	;@0518F
	pop	bx	;@05190
	mov	ax, word ptr [bx+RW_EXP]	;@05191
	and	ax, 7FFFh	;@05194
	mov	dx, word ptr [si+RW_EXP]	;@05197
	and	dx, 7FFFh	;@0519A
	add	ax, dx	;@0519E
	sub	ax, 3FFEh	;@051A0
	push	bx	;@051A3
	push	si	;@051A4
	push	di	;@051A5
	push	ax	;@051A6
	mov	si, di	;@051A7
	test	byte ptr [si+0Fh], 80h	;@051A9
	jne	@@1	;@051AD
	mov	bx, si	;@051AF
	add	bx, 6	;@051B1
	mov	dx, 5	;@051B4
	call	SHL_MULTIWORD	;@051B7
	pop	ax	;@051BA
	dec	ax	;@051BB
	push	ax	;@051BC
@@1:	mov	ax, si	;@051BD
	mov	bx, si	;@051BF
	add	bx, 8	;@051C1
	mov	dx, 4	;@051C4
	call	COPY_MULTIWORD	;@051C7
	pop	ax	;@051CA
	pop	di	;@051CB
	pop	si	;@051CC
	pop	bx	;@051CD
	mov	word ptr [di+RW_EXP], ax	;@051CE
	push	bx	;@051D1
	push	si	;@051D2
	push	di	;@051D3
	mov	bx, di	;@051D4
	call	REAL_NORMALIZE	;@051D6
	pop	di	;@051D9
	pop	si	;@051DA
	pop	bx	;@051DB
	jb	@@2	;@051DC
	mov	al, byte ptr [bx+RW_SIGN]	;@051DE
	xor	al, byte ptr [si+RW_SIGN]	;@051E1
	and	al, 80h	;@051E4
	or	byte ptr [di+RW_SIGN], al	;@051E6
@@2:	ret	;@051E9
; REAL_ROUND: add AX to the word at SI, the carry rippled through CX words; a carry out of the top
; shifts
; the mantissa at BX right (top bit set) and raises the exponent.
REAL_ROUND:	add	word ptr [si], ax	;@051EA
@@1:	jae	@@3	;@051EC
	dec	cx	;@051EE
	jcxz	@@2	;@051EF
	add	si, 2	;@051F1
	add	word ptr [si], 1	;@051F4
	jmp	@@1	;@051F7
@@2:	shr	word ptr [bx+6], 1	;@051F9
	rcr	word ptr [bx+4], 1	;@051FC
	rcr	word ptr [bx+2], 1	;@051FF
	rcr	word ptr [bx], 1	;@05202
	or	byte ptr [bx+RW_TOP], 80h	;@05204
	inc	word ptr [bx+RW_EXP]	;@05208
@@3:	ret	;@0520B
; MULTIPLY_MULTIWORD: the 2*CX-word product at DI of the CX-word numbers at SI and BX (DI's 2*CX
; words cleared first).
MULTIPLY_MULTIWORD:	mov	dx, cx	;@0520C
	push	di	;@0520E
	xor	ax, ax	;@0520F
@@1:	mov	word ptr [di], ax	;@05211
	add	di, 2	;@05213
	mov	word ptr [di], ax	;@05216
	add	di, 2	;@05218
	loop	@@1	;@0521B
	pop	di	;@0521D
	mov	cx, dx	;@0521E
@@2:	push	dx	;@05220
	push	cx	;@05221
	push	bx	;@05222
	push	di	;@05223
	mov	cx, dx	;@05224
@@3:	mov	ax, word ptr [si]	;@05226
	mov	dx, word ptr [bx]	;@05228
	and	ax, ax	;@0522A
	je	@@6	;@0522C
	and	dx, dx	;@0522E
	je	@@6	;@05230
	mul	dx	;@05232
	push	di	;@05234
	add	di, 2	;@05235
	add	word ptr [di-2], ax	;@05238
	adc	word ptr [di], dx	;@0523B
	jae	@@5	;@0523D
@@4:	add	di, 2	;@0523F
	add	word ptr [di], 1	;@05242
	jb	@@4	;@05245
@@5:	pop	di	;@05247
@@6:	add	bx, 2	;@05248
	add	di, 2	;@0524B
	loop	@@3	;@0524E
	pop	di	;@05250
	pop	bx	;@05251
	pop	cx	;@05252
	pop	dx	;@05253
	add	si, 2	;@05254
	add	di, 2	;@05257
	loop	@@2	;@0525A
	ret	;@0525C
; DIVIDE_CHECKED: DX:AX divided by CX: AX = quotient, DX = remainder (DI := CX). A nonzero DI (a
; divisor over 16 bits), a zero divisor or a quotient over 16 bits (the DIV faults and
; DIVIDE_OVERFLOW sets DIVIDE_OVERFLOW_FLAG) is "Divide by 0", with AX = DX = 0.
DIVIDE_CHECKED:	and	di, di	;@0525D
	jne	@@1	;@0525F
	xor	di, cx	;@05261
	mov	byte ptr ds:[DIVIDE_OVERFLOW_FLAG], 0	;@05263
	div	cx	;@05268
	nop	;@0526A
	nop	;@0526B
	shl	byte ptr ds:[DIVIDE_OVERFLOW_FLAG], 1	;@0526C
	jb	@@1	;@05270
	ret	;@05272
@@1:	xor	ax, ax	;@05273
	mov	cx, 76h	;@05275
	call	ERROR_REPORT	;@05278
	mov	dx, ax	;@0527B
	ret	;@0527D
; DIVIDE_OVERFLOW: the divide-overflow interrupt while assembling: note it ([55D0h]) and step
; over the two-byte DIV.
DIVIDE_OVERFLOW:	push	ds	;@0527E
	mov	ax, seg DATA_START	;@0527F
	mov	ds, ax	;@05282
	mov	byte ptr ds:[DIVIDE_OVERFLOW_FLAG], 0FFh	;@05284
	pop	ds	;@05289
	sti	;@0528A
	pop	ax	;@0528B
	add	ax, 2	;@0528C
	push	ax	;@0528F
	iret	;@05290
	db	0	; a 0 to an even address: TLINK's fill before a word-aligned segment piece, so likely a boundary of Borland's modules (inferred)	;@05291
; OPERANDS_INIT, REGISTERS_INIT: from ASSEMBLE_INIT, when assembling starts (not per pass).
; OPERANDS_INIT empties the kept-operand pool (KEPT_OPERAND_LEFT := 0). REGISTERS_INIT empties the
; operand pool (OPERAND_BLOCK_LIST, OPERAND_POOL_LEFT), clears the 0Dh words at 5678h, loads the
; register and type keyword symbols (FIRST_REGISTER_SYMBOL, FIRST_TYPE_SYMBOL), fills the register
; symbol table at 55EAh and the segment register, emulator fixup and instruction symbol table at
; 5642h, assumes NOTHING for every segment register, defines the symbol .TYPE as 0 and makes DS
; the default segment register.
OPERANDS_INIT:	xor	ax, ax	;@05292
	mov	word ptr ds:[KEPT_OPERAND_LEFT], ax	;@05294
	ret	;@05297
REGISTERS_INIT:	xor	ax, ax	;@05298
	mov	word ptr ds:[OPERAND_BLOCK_LIST], ax	;@0529A
	mov	word ptr ds:[OPERAND_POOL_LEFT], ax	;@0529D
	mov	di, SYMBOL_POP+2	;@052A0
	push	ds	;@052A3
	pop	es	;@052A4
	mov	cx, 0Dh	;@052A5
	rep stosw	;@052A8
	mov	bx, REGISTER_NAMES	;@052AA
	mov	cx, 2Ch	;@052AD
	call	LOAD_KEYWORDS	;@052B0
	mov	word ptr ds:[FIRST_REGISTER_SYMBOL], ax	;@052B3
	mov	bx, TYPE_NAMES	;@052B6
	mov	cx, 0Ah	;@052B9
	call	LOAD_KEYWORDS	;@052BC
	mov	word ptr ds:[FIRST_TYPE_SYMBOL], ax	;@052BF
	mov	di, REGISTER_SYMBOLS	;@052C2
	mov	bx, REGISTER_NAMES	;@052C5
	mov	cx, 2Ch	;@052C8
	xor	al, al	;@052CB
	call	FIND_KEYWORDS	;@052CD
	mov	di, REGISTER_SYMBOLS+58h	;@052D0
	mov	bx, SEGREG_AND_FPU_NAMES	;@052D3
	mov	cx, 1Bh	;@052D6
	xor	al, al	;@052D9
	call	FIND_KEYWORDS	;@052DB
	call	ASSUME_NOTHING_ALL	;@052DE
	mov	si, DOT_TYPE_NAME+6	;@052E1
	mov	bx, DOT_TYPE_NAME	;@052E4
	mov	cx, 1	;@052E7
@@1:	push	cx	;@052EA
	mov	cl, byte ptr [bx]	;@052EB
	inc	bx	;@052ED
	push	bx	;@052EE
	xor	ch, ch	;@052EF
	push	cx	;@052F1
	call	FIND_OR_ADD_SYMBOL	;@052F2
	pop	cx	;@052F5
	pop	bx	;@052F6
	add	bx, cx	;@052F7
	push	ax	;@052F9
	call	NEW_OPERAND	;@052FA
	pop	dx	;@052FD
	lodsb	;@052FE
	cbw	;@052FF
	mov	word ptr es:[OPND_VALUE], ax	;@05300
	mov	ax, es	;@05304
	mov	es, dx	;@05306
	push	si	;@05308
	push	bx	;@05309
	call	DEFINE_EQUALS_VALUE	;@0530A
	pop	bx	;@0530D
	pop	si	;@0530E
	pop	cx	;@0530F
	loop	@@1	;@05310
	mov	ax, word ptr ds:[REGISTER_SYMBOLS+82]	; "DS"	;@05312
	mov	word ptr ds:[DEFAULT_SEGMENT_REG], ax	;@05315
	ret	;@05318
; FREE_KEPT_OPERANDS: give back the unused paragraphs of the kept-operand pool (KEPT_OPERAND_NEXT,
; KEPT_OPERAND_LEFT: the operands STORE_VALUE keeps in symbol values), so the next STORE_VALUE
; starts a new block; carry clear when something was freed, set when nothing was left (formerly
; FREE_OPERAND_POOL).
FREE_KEPT_OPERANDS:	mov	dx, word ptr ds:[KEPT_OPERAND_LEFT]	;@05319
	and	dx, dx	;@0531D
	je	@@1	;@0531F
	mov	word ptr ds:[KEPT_OPERAND_LEFT], 0	;@05321
	mov	ax, word ptr ds:[KEPT_OPERAND_NEXT]	;@05327
	call	far ptr FREE_BLOCK	;@0532A
	clc	;@0532F
	ret	;@05330
@@1:	stc	;@05331
	ret	;@05332
; RESET_OPERANDS: start the operand pool again from its first (oldest) block: the newer blocks
; chained before it on OPERAND_BLOCK_LIST are freed, and OPERAND_POOL_NEXT and OPERAND_POOL_LEFT
; are set to that block's space after its one-paragraph header.
RESET_OPERANDS:	mov	cx, word ptr ds:[OPERAND_BLOCK_LIST]	;@05333
	jcxz	@@1	;@05337
	mov	es, cx	;@05339
	mov	ax, word ptr es:[OPOOL_NEXT]	;@0533B
	and	ax, ax	;@0533F
	jne	@@2	;@05341
	mov	ax, cx	;@05343
	inc	ax	;@05345
	mov	word ptr ds:[OPERAND_POOL_NEXT], ax	;@05346
	mov	ax, word ptr es:[OPOOL_PARAS]	;@05349
	dec	ax	;@0534D
	mov	word ptr ds:[OPERAND_POOL_LEFT], ax	;@0534E
@@1:	ret	;@05351
@@2:	mov	word ptr ds:[OPERAND_BLOCK_LIST], ax	;@05352
	mov	ax, cx	;@05355
	mov	dx, word ptr es:[OPOOL_PARAS]	;@05357
	call	far ptr FREE_BLOCK	;@0535C
	jmp	RESET_OPERANDS	;@05361
; CS_ASSUMED_SEGMENT: the segment CS is assumed to, checked against the current one.
CS_ASSUMED_SEGMENT:	mov	es, word ptr ds:[REGISTER_SYMBOLS+78]	; "CS"	;@05363
	call	SYMBOL_CURRENT_VALUE	;@05367
	mov	es, ax	;@0536A
	test	byte ptr es:[OPND_FLAGS], 4	;@0536C
	je	@@3	;@05372
	mov	al, byte ptr es:[OPND_RELOC]	;@05374
	cmp	al, 4	;@05378
	jne	@@3	;@0537A
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0537C
	jne	@@1	;@05382
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@05384
	and	ax, ax	;@05387
	je	@@2	;@05389
	cmp	ax, word ptr es:[OPND_SEGMENT]	;@0538B
	je	@@2	;@05390
	push	es	;@05392
	mov	es, ax	;@05393
	call	OUTERMOST_SEGMENT	;@05395
	pop	es	;@05398
	cmp	ax, word ptr es:[OPND_SEGMENT]	;@05399
	je	@@2	;@0539E
	push	es	;@053A0
	mov	es, ax	;@053A1
	call	SEGMENT_FRAME_SYMBOL	;@053A3
	pop	es	;@053A6
	cmp	ax, word ptr es:[OPND_SEGMENT]	;@053A7
	jmp	short @@2	;@053AC
@@1:	xor	al, al	;@053AE
@@2:	mov	ax, word ptr es:[OPND_SEGMENT]	;@053B0
	mov	bx, word ptr es:[OPND_FIELD_16]	;@053B4
	ret	;@053B9
@@3:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@053BA
	xor	bx, bx	;@053BD
	ret	;@053BF
; WRITE_OPERAND_TEXT: the operand ES written as text to the listing (OFFSET, a [ ] address,
; names and offsets).
WRITE_OPERAND_TEXT:	test	byte ptr es:[OPND_STATE], 10h	;@053C0
	je	@@1	;@053C6
	push	es	;@053C8
	mov	es, word ptr ds:[KW_OFFSET]	; "OFFSET"	;@053C9
	call	SYMBOL_NAME	;@053CD
	call	far ptr LIST_CODE_TEXT	;@053D0
	mov	al, 20h	;@053D5
	call	far ptr PUT_CHAR_3910	;@053D7
	pop	es	;@053DC
@@1:	test	word ptr es:[OPND_FLAGS], 8080h	;@053DD
	je	@@2	;@053E4
	push	es	;@053E6
	mov	al, 5Bh	;@053E7
	call	far ptr PUT_CHAR_3910	;@053E9
	pop	es	;@053EE
	call	@@2	;@053EF
	push	es	;@053F2
	mov	al, 5Dh	;@053F3
	call	far ptr PUT_CHAR_3910	;@053F5
	pop	es	;@053FA
	ret	;@053FB
@@2:	mov	al, byte ptr es:[OPND_RELOC]	;@053FC
	and	al, 7	;@05400
	xor	ah, ah	;@05402
	shl	ax, 1	;@05404
	mov	bx, ax	;@05406
	jmp	word ptr [bx+OPERAND_TEXT_HANDLERS]	;@05408
; WRITE_SEGMENT_OPERAND, WRITE_BASE_NAMES, WRITE_FRAME_NAME: WRITE_OPERAND_TEXT's parts: a
; "segment:offset" operand, its base and index registers' names (and "*n"), its frame or group's name.
WRITE_SEGMENT_OPERAND:	call	WRITE_FRAME_NAME	;@0540C
	push	es	;@0540F
	mov	al, 3Ah	;@05410
	call	far ptr PUT_CHAR_3910	;@05412
	pop	es	;@05417
; WRITE_OFFSET_OPERAND: an operand with no segment part: its base and index registers and its offset.
WRITE_OFFSET_OPERAND:	test	byte ptr es:[OPND_FLAGS], 40h	;@05418
	je	@@1	;@0541E
	call	WRITE_BASE_NAMES	;@05420
	mov	ax, word ptr es:[OPND_VALUE]	;@05423
	or	ax, word ptr es:[OPND_VALUE_HIGH]	;@05427
	je	@@2	;@0542C
	cmp	byte ptr es:[OPND_VALUE_TOP], 0	;@0542E
	jne	@@1	;@05434
	push	es	;@05436
	mov	al, 2Bh	;@05437
	call	far ptr PUT_CHAR_3910	;@05439
	pop	es	;@0543E
@@1:	test	byte ptr es:[OPND_FLAGS], 1	;@0543F
	jne	@@3	;@05445
	mov	ax, word ptr es:[OPND_VALUE]	;@05447
	mov	dx, word ptr es:[OPND_VALUE_HIGH]	;@0544B
	mov	cl, byte ptr es:[OPND_VALUE_TOP]	;@05450
	mov	ch, byte ptr es:[OPND_RELOC]	;@05455
	push	es	;@0545A
	call	far ptr LIST_NUMBER	;@0545B
	pop	es	;@05460
@@2:	ret	;@05461
@@3:	push	es	;@05462
	mov	es, word ptr es:[OPND_NUMBER_NAME]	;@05463
	call	SYMBOL_NAME	;@05468
	call	far ptr LIST_CODE_TEXT	;@0546B
	pop	es	;@05470
	ret	;@05471
; WRITE_NAME_PLUS_OFFSET: for address kind 4 (a segment value; OPERAND_TEXT_HANDLERS entry 4): the
; name of the operand's frame (OPND_FRAME) and "+n" for a nonzero value, written as text.
WRITE_NAME_PLUS_OFFSET:	mov	ax, word ptr es:[OPND_FRAME]	;@05472
	push	es	;@05476
	mov	es, ax	;@05477
	call	SYMBOL_NAME	;@05479
	call	far ptr LIST_CODE_TEXT	;@0547C
	pop	es	;@05481
	mov	ax, word ptr es:[OPND_VALUE]	;@05482
	or	ax, word ptr es:[OPND_VALUE_HIGH]	;@05486
	je	@@1	;@0548B
	push	es	;@0548D
	mov	al, 2Bh	;@0548E
	call	far ptr PUT_CHAR_3910	;@05490
	pop	es	;@05495
	mov	ax, word ptr es:[OPND_VALUE]	;@05496
	mov	dx, word ptr es:[OPND_VALUE_HIGH]	;@0549A
	mov	cl, byte ptr es:[OPND_VALUE_TOP]	;@0549F
	push	es	;@054A4
	call	far ptr LIST_NUMBER	;@054A5
	pop	es	;@054AA
@@1:	ret	;@054AB
WRITE_BASE_NAMES:	push	es	;@054AC
	mov	es, word ptr es:[OPND_BASE]	;@054AD
	call	SYMBOL_NAME	;@054B2
	call	far ptr LIST_CODE_TEXT	;@054B5
	pop	es	;@054BA
	test	byte ptr es:[OPND_FLAGS], 20h	;@054BB
	je	@@1	;@054C1
	push	es	;@054C3
	mov	al, 2Ah	;@054C4
	call	far ptr PUT_CHAR_3910	;@054C6
	pop	es	;@054CB
	mov	ax, word ptr es:[OPND_SCALE]	;@054CC
	xor	dx, dx	;@054D0
	mov	cx, dx	;@054D2
	push	es	;@054D4
	call	far ptr LIST_NUMBER	;@054D5
	pop	es	;@054DA
@@1:	test	byte ptr es:[OPND_FLAGS], 10h	;@054DB
	je	@@2	;@054E1
	push	es	;@054E3
	mov	al, 2Bh	;@054E4
	call	far ptr PUT_CHAR_3910	;@054E6
	pop	es	;@054EB
	push	es	;@054EC
	mov	es, word ptr es:[OPND_INDEX]	;@054ED
	call	SYMBOL_NAME	;@054F2
	call	far ptr LIST_CODE_TEXT	;@054F5
	pop	es	;@054FA
@@2:	ret	;@054FB
; WRITE_FRAME_NAME: the name of the operand's override (OPND_OVERRIDE, +14h), else of its frame
; (OPND_FRAME, +18h), written, then "+n" for a nonzero segment part OPND_FIELD_16 (+16h).
WRITE_FRAME_NAME:	mov	ax, word ptr es:[OPND_OVERRIDE]	;@054FC
	and	ax, ax	;@05500
	jne	@@1	;@05502
	mov	ax, word ptr es:[OPND_FRAME]	;@05504
@@1:	push	es	;@05508
	mov	es, ax	;@05509
	call	SYMBOL_NAME	;@0550B
	call	far ptr LIST_CODE_TEXT	;@0550E
	pop	es	;@05513
	cmp	word ptr es:[OPND_FIELD_16], 0	;@05514
	je	@@2	;@0551A
	push	es	;@0551C
	mov	al, 2Bh	;@0551D
	call	far ptr PUT_CHAR_3910	;@0551F
	pop	es	;@05524
	mov	ax, word ptr es:[OPND_FIELD_16]	;@05525
	cwd	;@05529
	mov	cl, dl	;@0552A
	push	es	;@0552C
	call	far ptr LIST_NUMBER	;@0552D
	pop	es	;@05532
@@2:	ret	;@05533
; DEFAULT_SEG_ES, DEFAULT_SEG_DS: the default segment register for the operand ([55DAh]).
DEFAULT_SEG_ES:	mov	ax, word ptr ds:[REGISTER_SYMBOLS+76]	; "ES"	;@05534
	mov	word ptr ds:[DEFAULT_SEGMENT_REG], ax	;@05537
	ret	;@0553A
DEFAULT_SEG_DS:	mov	ax, word ptr ds:[REGISTER_SYMBOLS+82]	; "DS"	;@0553B
	mov	word ptr ds:[DEFAULT_SEGMENT_REG], ax	;@0553E
	ret	;@05541
; NEW_OPERAND: ES = a cleared operand record (3 paragraphs) from the operand pool ([55E6h],
; [55E8h] left), refilled 61h paragraphs at a time.
NEW_OPERAND:	cmp	word ptr ds:[OPERAND_POOL_LEFT], 0	;@05542
	je	OPERAND_POOL_REFILL	;@05547
; NEW_OPERAND_TAKE: ES = the next 3 paragraphs of the operand pool (OPERAND_POOL_NEXT,
; OPERAND_POOL_LEFT), cleared.
NEW_OPERAND_TAKE:	mov	es, word ptr ds:[OPERAND_POOL_NEXT]	;@05549
	mov	ax, 3	;@0554D
	add	word ptr ds:[OPERAND_POOL_NEXT], ax	;@05550
	sub	word ptr ds:[OPERAND_POOL_LEFT], ax	;@05554
; CLEAR_OPERAND: clear the operand record ES (14h words) and set its +10h to 1.
CLEAR_OPERAND:	xor	ax, ax	;@05558
	mov	di, ax	;@0555A
	mov	cx, 14h	;@0555C
	rep stosw	;@0555F
	mov	byte ptr es:[OPND_SCALE], 1	;@05561
	ret	;@05567
; OPERAND_POOL_REFILL: a new 61h-paragraph block chained on OPERAND_BLOCK_LIST becomes the operand
; pool; then
; NEW_OPERAND_TAKE.
OPERAND_POOL_REFILL:	mov	ax, 61h	;@05568
	mov	cx, ax	;@0556B
	call	far ptr ALLOC_BLOCK	;@0556D
	mov	es, ax	;@05572
	mov	word ptr es:[OPOOL_PARAS], cx	;@05574
	dec	cx	;@05579
	mov	word ptr ds:[OPERAND_POOL_LEFT], cx	;@0557A
	mov	cx, word ptr ds:[OPERAND_BLOCK_LIST]	;@0557E
	mov	word ptr es:[OPOOL_NEXT], cx	;@05582
	mov	word ptr ds:[OPERAND_BLOCK_LIST], ax	;@05587
	inc	ax	;@0558A
	mov	word ptr ds:[OPERAND_POOL_NEXT], ax	;@0558B
	jmp	NEW_OPERAND_TAKE	;@0558E
; NEW_MEMORY_OPERAND: a stand-in operand after a missing type or pointer expression (THIS and
; LABEL after "Missing or illegal type specifier", ERROR_NEED_POINTER_EXPR): a new operand passed
; through CHECK_POINTER_KIND and CHECK_MEMORY_REFERENCE; AL = 0.
NEW_MEMORY_OPERAND:	call	NEW_OPERAND	;@05590
	call	CHECK_POINTER_KIND	;@05593
	call	OPERAND_AS_POINTER	;@05596
	xor	al, al	;@05599
	ret	;@0559B
; NEW_OPERAND_AX_DX: a new operand with the value DX:AX in its fields +0Ah/+0Ch (inferred).
NEW_OPERAND_AX_DX	label	near
	mov	bx, ax	;@0559C
	call	NEW_OPERAND	;@0559E
	mov	word ptr es:[OPND_VALUE], bx	;@055A1
	mov	word ptr es:[OPND_VALUE_HIGH], dx	;@055A6
	ret	;@055AB
; SAME_VALUE: zero flag when the operand AX has the value of the record at ES:DI (an EQU's value
; checked again in a later pass). A short record compares OPND_VALUE, OPND_VALUE_HIGH and
; OPND_VALUE_TOP (an operand with OPND_FLAGS set differs); a kept-operand record compares all 28h
; bytes. The zero flag is also returned, without comparing, when the operand or the record refers
; to an undefined symbol (OPND_SYMBOL, VALUE_UNDEF, or the kept operand's +6).
SAME_VALUE:	mov	dx, si	;@055AC
	mov	ds, ax	;@055AE
	cmp	word ptr ds:[OPND_SYMBOL], 0	;@055B0
	jne	@@2	;@055B5
	cmp	byte ptr es:[di], 0	;@055B7
	je	@@1	;@055BB
	cmp	word ptr es:[di+VALUE_UNDEF], 0	;@055BD
	jne	@@2	;@055C2
	cmp	word ptr ds:[OPND_FLAGS], 0	;@055C4
	jne	@@3	;@055C9
	mov	ax, word ptr ds:[OPND_VALUE]	;@055CB
	cmp	ax, word ptr es:[di+VALUE_LOW]	;@055CE
	jne	@@3	;@055D2
	mov	ax, word ptr ds:[OPND_VALUE_HIGH]	;@055D4
	cmp	ax, word ptr es:[di+VALUE_HIGH]	;@055D7
	jne	@@3	;@055DB
	mov	al, byte ptr ds:[OPND_VALUE_TOP]	;@055DD
	cmp	al, byte ptr es:[di+VALUE_TOP]	;@055E0
	jmp	short @@3	;@055E4
@@1:	mov	es, word ptr es:[di+VALUE_LOW]	;@055E6
	cmp	word ptr es:[OPND_SYMBOL], 0	;@055EA
	jne	@@2	;@055F0
	xor	si, si	;@055F2
	xor	di, di	;@055F4
	mov	cx, 28h	;@055F6
	repe cmpsb	;@055F9
	mov	si, dx	;@055FB
	mov	ax, ss	;@055FD
	mov	ds, ax	;@055FF
	ret	;@05601
@@2:	xor	al, al	;@05602
@@3:	mov	si, dx	;@05604
	push	ss	;@05606
	pop	ds	;@05607
	ret	;@05608
; STORE_VALUE_INDIRECT: STORE_VALUE, through the value's own block when it has one.
STORE_VALUE_INDIRECT:	cmp	byte ptr es:[di], 0	;@05609
	jne	STORE_VALUE	;@0560D
	mov	es, word ptr es:[di+VALUE_LOW]	;@0560F
; COPY_OPERAND: copy the operand AX (14h words) to ES:0.
COPY_OPERAND:	mov	dx, si	;@05613
	mov	ds, ax	;@05615
	xor	si, si	;@05617
	xor	di, di	;@05619
	mov	cx, 14h	;@0561B
	rep movsw	;@0561E
	mov	si, dx	;@05620
	push	ss	;@05622
	pop	ds	;@05623
	ret	;@05624
; VALUE_SYMBOL, CLEAR_VALUE_SYMBOL: a value record's symbol (+6, or its operand's), and clearing
; it.
VALUE_SYMBOL:	cmp	byte ptr es:[di], 0	;@05625
	je	@@1	;@05629
	mov	ax, word ptr es:[di+VALUE_UNDEF]	;@0562B
	ret	;@0562F
@@1:	push	es	;@05630
	mov	es, word ptr es:[di+VALUE_LOW]	;@05631
	mov	ax, word ptr es:[OPND_SYMBOL]	;@05635
	pop	es	;@05639
	ret	;@0563A
CLEAR_VALUE_SYMBOL:	cmp	byte ptr es:[di], 0	;@0563B
	je	@@1	;@0563F
	mov	word ptr es:[di+VALUE_UNDEF], 0	;@05641
	ret	;@05647
@@1:	push	es	;@05648
	mov	es, word ptr es:[di+VALUE_LOW]	;@05649
	mov	word ptr es:[OPND_SYMBOL], 0	;@0564D
	pop	es	;@05654
	ret	;@05655
; STORE_VALUE, LOAD_VALUE: an operand's value kept in a symbol's data as a short record at ES:DI
; (a flag, the overflow byte, the value, its symbol), or a new operand made from one; a
; record with flag 0 points at a whole operand instead.
STORE_VALUE:	mov	ds, ax	;@05656
	cmp	word ptr ds:[OPND_FLAGS], 0	;@05658
	jne	@@1	;@0565D
	mov	ax, word ptr ds:[OPND_SYMBOL]	;@0565F
	mov	word ptr es:[di+VALUE_UNDEF], ax	;@05662
	mov	ax, word ptr ds:[OPND_VALUE]	;@05666
	mov	word ptr es:[di+VALUE_LOW], ax	;@05669
	mov	ax, word ptr ds:[OPND_VALUE_HIGH]	;@0566D
	mov	word ptr es:[di+VALUE_HIGH], ax	;@05670
	mov	al, byte ptr ds:[OPND_VALUE_TOP]	;@05674
	mov	byte ptr es:[di+VALUE_TOP], al	;@05677
	mov	byte ptr es:[di], 1	;@0567B
	push	ss	;@0567F
	pop	ds	;@05680
	ret	;@05681
@@1:	push	ss	;@05682
	pop	ds	;@05683
	mov	dx, ax	;@05684
	cmp	word ptr ds:[KEPT_OPERAND_LEFT], 0	;@05686
	jne	@@2	;@0568B
	mov	ax, 3	;@0568D
	mov	cx, 0C0h	;@05690
	call	far ptr ALLOC_BLOCK	;@05693
	mov	word ptr ds:[KEPT_OPERAND_LEFT], cx	;@05698
	mov	word ptr ds:[KEPT_OPERAND_NEXT], ax	;@0569C
@@2:	push	es	;@0569F
	push	di	;@056A0
	mov	ax, word ptr ds:[KEPT_OPERAND_NEXT]	;@056A1
	mov	es, ax	;@056A4
	mov	ax, 3	;@056A6
	add	word ptr ds:[KEPT_OPERAND_NEXT], ax	;@056A9
	sub	word ptr ds:[KEPT_OPERAND_LEFT], ax	;@056AD
	mov	ax, dx	;@056B1
	call	COPY_OPERAND	;@056B3
	mov	ax, es	;@056B6
	pop	di	;@056B8
	pop	es	;@056B9
	mov	word ptr es:[di+VALUE_LOW], ax	;@056BA
	mov	byte ptr es:[di], 0	;@056BE
	ret	;@056C2
LOAD_VALUE:	mov	dx, si	;@056C3
	push	es	;@056C5
	push	di	;@056C6
	call	NEW_OPERAND	;@056C7
	pop	si	;@056CA
	pop	ds	;@056CB
	cmp	byte ptr [si], 0	;@056CC
	je	@@1	;@056CF
	mov	ax, word ptr [si+VALUE_UNDEF]	;@056D1
	mov	word ptr es:[OPND_SYMBOL], ax	;@056D4
	mov	ax, word ptr [si+VALUE_LOW]	;@056D8
	mov	word ptr es:[OPND_VALUE], ax	;@056DB
	mov	ax, word ptr [si+VALUE_HIGH]	;@056DF
	mov	word ptr es:[OPND_VALUE_HIGH], ax	;@056E2
	mov	al, byte ptr [si+VALUE_TOP]	;@056E6
	mov	byte ptr es:[OPND_VALUE_TOP], al	;@056E9
	jmp	short @@2	;@056ED
@@1:	mov	ds, word ptr [si+VALUE_LOW]	;@056EF
	xor	si, si	;@056F2
	xor	di, di	;@056F4
	mov	cx, 14h	;@056F6
	rep movsw	;@056F9
@@2:	push	ss	;@056FB
	pop	ds	;@056FC
	mov	ax, es	;@056FD
	mov	si, dx	;@056FF
	ret	;@05701
; REGISTER_INDEX: the register symbol AX as twice its number in the register table (carry when
; it is no register, or a 386 one without .386).
REGISTER_INDEX:	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@05702
	jb	@@1	;@05706
	cmp	ax, 58h	;@05708
	jae	@@1	;@0570B
	test	word ptr ds:[MODE_FLAGS], 8	;@0570D
	jne	@@3	;@05713
	cmp	ax, 3Ch	;@05715
	jb	@@2	;@05718
	cmp	ax, 54h	;@0571A
	jb	@@3	;@0571D
@@1:	stc	;@0571F
	ret	;@05720
@@2:	cmp	ax, 10h	;@05721
	jae	@@1	;@05724
@@3:	clc	;@05726
	ret	;@05727
; RESOLVE_REGISTER_OPERAND: resolve the operand, then test its register bits (inferred).
RESOLVE_REGISTER_OPERAND	label	near
	call	RESOLVE_OPERAND	;@05728
	test	byte ptr es:[OPND_FLAGS], 0C0h	;@0572B
	ret	;@05731
; CHECK_UNDEFINED_OPERAND: an operand whose symbol word +6 is set is noted as undefined (inferred).
CHECK_UNDEFINED_OPERAND	label	near
	cmp	word ptr es:[OPND_SYMBOL], 0	;@05732
	jne	@@4	;@05738
	ret	;@0573A
@@4:	jmp	NOTE_UNDEFINED	;@0573B
; TYPE_OF_DISTANCE: TYPE's value for the distance codes 27h-29h: -1, -1 (near), -2 (far).
TYPE_OF_DISTANCE	db	0FFh, 0FFh, 0FEh	;@0573E
; EVAL_TYPE: the value of TYPE: the operand's size (TYPE_SIZE of its kind and type, or of its PTR
; type when OPND_SIZE is 80h and OPND_STATE bit 6 is set); the kinds SHORT, NEAR and FAR (87h-89h)
; give 0FFFFh, 0FFFFh and 0FFFEh (TYPE_OF_DISTANCE), but only as the operand's own kind: a PTR
; type of SHORT, NEAR or FAR goes to TYPE_SIZE (1, 2, 4). The operand becomes a plain constant
; (size, flags, type, frame, segment, address kind, override and PTR type cleared).
EVAL_TYPE:	call	SET_LEFT_OPERAND	;@05741
	call	CHECK_POINTER_KIND	;@05744
	call	OPERAND_AS_POINTER	;@05747
	mov	bl, byte ptr es:[OPND_SIZE]	;@0574A
	mov	cx, word ptr es:[OPND_TYPE]	;@0574F
	cmp	bl, 80h	;@05754
	jne	@@1	;@05757
	test	byte ptr es:[OPND_STATE], 40h	;@05759
	je	@@1	;@0575F
	mov	bl, byte ptr es:[OPND_PTR_SIZE]	;@05761
	and	bl, 7Fh	;@05766
	or	bl, 20h	;@05769
	mov	cx, word ptr es:[OPND_PTR_TYPE]	;@0576C
@@1:	sub	bl, 60h	;@05771
	cmp	bl, 27h	;@05774
	jb	@@2	;@05777
	cmp	bl, 2Ah	;@05779
	jae	@@2	;@0577C
	sub	bl, 27h	;@0577E
	xor	bh, bh	;@05781
	mov	al, byte ptr cs:[bx+TYPE_OF_DISTANCE]	;@05783
	cbw	;@05788
	cwd	;@05789
	mov	word ptr es:[OPND_VALUE], ax	;@0578A
	mov	word ptr es:[OPND_VALUE_HIGH], dx	;@0578E
	mov	byte ptr es:[OPND_VALUE_TOP], ah	;@05793
	xor	ax, ax	;@05798
	jmp	short @@3	;@0579A
@@2:	call	TYPE_SIZE	;@0579C
	mov	word ptr es:[OPND_VALUE], ax	;@0579F
	mov	word ptr es:[OPND_VALUE_HIGH], dx	;@057A3
	xor	ax, ax	;@057A8
	mov	byte ptr es:[OPND_VALUE_TOP], al	;@057AA
@@3:	mov	byte ptr es:[OPND_SIZE], 0	;@057AE
	mov	word ptr es:[OPND_FLAGS], ax	;@057B4
	mov	word ptr es:[OPND_TYPE], ax	;@057B8
	mov	word ptr es:[OPND_FRAME], ax	;@057BC
	mov	word ptr es:[OPND_SEGMENT], ax	;@057C0
	mov	byte ptr es:[OPND_RELOC], al	;@057C4
	mov	word ptr es:[OPND_OVERRIDE], ax	;@057C8
	mov	byte ptr es:[OPND_PTR_SIZE], al	;@057CC
	mov	word ptr es:[OPND_PTR_TYPE], ax	;@057D0
	jmp	LEFT_OPERAND_OK	;@057D4
; OPERAND_MARK_BRACKETED: the operand marked as written in square brackets (OPND_STATE bit 7),
; after OP_BRACKET's "[...]"; AL = 0. The bit makes SMALL and LARGE convert it to memory and draws
; the "Constant assumed to mean immediate constant" warning (formerly OPERAND_MARK_FINAL).
OPERAND_MARK_BRACKETED:	or	byte ptr es:[OPND_STATE], 80h	;@057D7
	xor	al, al	;@057DD
	ret	;@057DF
; OPERAND_RESOLVE, OPERAND_RESOLVE_2: PARSE_OPERAND's end: an offset, a bracketed or a type-only
; operand made a value or a memory reference.
OPERAND_RESOLVE:	mov	al, byte ptr es:[OPND_STATE]	;@057E0
	test	al, 10h	;@057E4
	jne	@@5	;@057E6
	test	al, 20h	;@057E8
	jne	@@6	;@057EA
@@1:	mov	ax, word ptr es:[OPND_FLAGS]	;@057EC
@@2:	and	ax, 8040h	;@057F0
	cmp	ax, 8040h	;@057F3
	jne	@@3	;@057F6
	call	CONVERT_TO_MEMORY	;@057F8
	test	byte ptr es:[OPND_STATE], 40h	;@057FB
	je	@@4	;@05801
	and	byte ptr es:[OPND_STATE], 0BFh	;@05803
	mov	al, byte ptr es:[OPND_PTR_SIZE]	;@05809
	and	al, 7Fh	;@0580D
	mov	byte ptr es:[OPND_SIZE], al	;@0580F
	mov	ax, word ptr es:[OPND_PTR_TYPE]	;@05813
	mov	word ptr es:[OPND_TYPE], ax	;@05817
@@3:	xor	al, al	;@0581B
@@4:	ret	;@0581D
@@5:	call	OPERAND_VALUE_FORM	;@0581E
	xor	ax, ax	;@05821
	mov	word ptr es:[OPND_PTR_TYPE], ax	;@05823
	mov	byte ptr es:[OPND_PTR_SIZE], al	;@05827
	mov	ax, word ptr es:[OPND_FLAGS]	;@0582B
	and	byte ptr es:[OPND_STATE], 2Fh	;@0582F
	jmp	@@2	;@05835
@@6:	call	OPERAND_TO_TYPE	;@05837
	jmp	@@1	;@0583A
OPERAND_RESOLVE_2:	test	byte ptr es:[OPND_STATE], 20h	;@0583C
	jne	@@1	;@05842
	ret	;@05844
@@1:	call	OPERAND_TO_TYPE	;@05845
	xor	al, al	;@05848
	ret	;@0584A
; CONVERT_TO_MEMORY: the operand ES (the left operand) checked as a pointer and memory reference,
; then made a memory
; operand.
CONVERT_TO_MEMORY:	call	SET_LEFT_OPERAND	;@0584B
	call	CHECK_POINTER_KIND	;@0584E
	call	OPERAND_AS_POINTER	;@05851
	call	MAKE_MEMORY_OPERAND	;@05854
	jmp	LEFT_OPERAND_OK	;@05857
; MAKE_MEMORY_OPERAND, CONVERT_TO_MEMORY: make the operand ES a memory operand: OPND_SIZE bit 7
; cleared, OPND_FLAGS bit 7 set, and the address size bits of OPND_STATE (bits 0-1: 1 for 16-bit
; or SMALL, 2 for 32-bit or LARGE) moved to bits 2-3, bits 0-1 cleared.
MAKE_MEMORY_OPERAND:	and	byte ptr es:[OPND_SIZE], 7Fh	;@0585A
	or	byte ptr es:[OPND_FLAGS], 80h	;@05860
	mov	al, byte ptr es:[OPND_STATE]	;@05866
	and	al, 3	;@0586A
	shl	al, 1	;@0586C
	shl	al, 1	;@0586E
	and	byte ptr es:[OPND_STATE], 0F0h	;@05870
	or	byte ptr es:[OPND_STATE], al	;@05876
	ret	;@0587B
; OPERAND_SMALL, OPERAND_LARGE: the operators SMALL and LARGE (under .386, both modes): the
; operand ES gets the 16-bit (1) or 32-bit (2) address size in OPND_STATE bits 0-1, made a memory
; operand first (CONVERT_TO_MEMORY) when it was written in brackets (OPND_STATE bit 7); AL = 0
; (formerly OPERAND_NEAR, OPERAND_LARGE).
OPERAND_SMALL:	test	byte ptr es:[OPND_STATE], 80h	;@0587C
	je	@@1	;@05882
	call	CONVERT_TO_MEMORY	;@05884
@@1:	and	byte ptr es:[OPND_STATE], 0FCh	;@05887
	or	byte ptr es:[OPND_STATE], 1	;@0588D
	xor	al, al	;@05893
	ret	;@05895
OPERAND_LARGE:	test	byte ptr es:[OPND_STATE], 80h	;@05896
	je	@@1	;@0589C
	call	CONVERT_TO_MEMORY	;@0589E
@@1:	and	byte ptr es:[OPND_STATE], 0FCh	;@058A1
	or	byte ptr es:[OPND_STATE], 2	;@058A7
	xor	al, al	;@058AD
	ret	;@058AF
; OPERAND_MAKE_TYPE: MASM's SHORT operator: the left operand's kind (OPND_SIZE) set to 87h, SHORT.
OPERAND_MAKE_TYPE:	call	SET_LEFT_OPERAND	;@058B0
	mov	byte ptr es:[OPND_SIZE], 87h	;@058B3
	jmp	LEFT_OPERAND_OK	;@058B9
; OPERAND_MEMBER_ACCESS: MASM's "term.member", after EXPR_ADD has added the member: when the left
; operand is a type (OPND_SIZE bit 7), or a bracketed relocatable address with a register
; (OPND_FLAGS bits 6 and 2, OPND_STATE bit 7), and has a PTR type (OPND_STATE bit 6), that PTR
; type (OPERAND_TYPE_KIND of OPND_PTR_SIZE and OPND_PTR_TYPE) becomes its kind and type and the
; PTR type is cleared.
OPERAND_MEMBER_ACCESS:	call	SET_LEFT_OPERAND	;@058BC
	test	byte ptr es:[OPND_SIZE], 80h	;@058BF
	jne	@@1	;@058C5
	test	byte ptr es:[OPND_FLAGS], 40h	;@058C7
	je	@@2	;@058CD
	test	byte ptr es:[OPND_STATE], 80h	;@058CF
	je	@@2	;@058D5
	test	byte ptr es:[OPND_FLAGS], 4	;@058D7
	je	@@2	;@058DD
@@1:	test	byte ptr es:[OPND_STATE], 40h	;@058DF
	je	@@2	;@058E5
	call	CHECK_POINTER_KIND	;@058E7
	call	OPERAND_AS_POINTER	;@058EA
	test	byte ptr es:[OPND_STATE], 40h	;@058ED
	je	@@2	;@058F3
	mov	al, byte ptr es:[OPND_PTR_SIZE]	;@058F5
	mov	di, word ptr es:[OPND_PTR_TYPE]	;@058F9
	call	OPERAND_TYPE_KIND	;@058FE
	mov	byte ptr es:[OPND_SIZE], al	;@05901
	mov	word ptr es:[OPND_TYPE], di	;@05905
	xor	ax, ax	;@0590A
	mov	word ptr es:[OPND_PTR_TYPE], ax	;@0590C
	mov	byte ptr es:[OPND_PTR_SIZE], al	;@05910
	and	byte ptr es:[OPND_STATE], 0BFh	;@05914
@@2:	jmp	LEFT_OPERAND_OK	;@0591A
; OPERAND_TYPE_KIND: the kind AL and type DI of a type, returned in AL and DI: in MASM mode a
; structure (AL 8Ah) whose size has a plain size code (TYPE_SIZE, then SIZE_FROM_TYPE) becomes
; that size kind (code + 80h) with DI 0; otherwise they are unchanged. (A size of 64K or more
; would return with BX still pushed: 05937 jumps past the pop at 0593C.)
OPERAND_TYPE_KIND:	cmp	al, 8Ah	;@0591D
	jne	@@2	;@0591F
	test	word ptr ds:[MODE_FLAGS], 1000h	;@05921
	jne	@@2	;@05927
	push	bx	;@05929
	mov	bl, al	;@0592A
	mov	cx, di	;@0592C
	push	bx	;@0592E
	push	di	;@0592F
	call	TYPE_SIZE	;@05930
	pop	di	;@05933
	pop	bx	;@05934
	and	dx, dx	;@05935
	jne	@@1	;@05937
	call	SIZE_FROM_TYPE	;@05939
	pop	bx	;@0593C
	and	al, al	;@0593D
	je	@@1	;@0593F
	or	al, 80h	;@05941
	xor	di, di	;@05943
	jmp	short @@2	;@05945
@@1:	mov	al, 8Ah	;@05947
@@2:	ret	;@05949
; OPERAND_PTR_MASM: MASM's "type PTR expression" (from PTR_OPERAND, reached when PTR follows a
; term): the size type of the left operand given to the right one. In a trial parse, unless
; MODE_FLAGS bit 2000h is set, the trial is given up at once (carry, SP from TRIAL_PARSE_SP)
; (formerly TRIAL_FAIL_OR_SHORT).
OPERAND_PTR_MASM:	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0	;@0594A
	je	@@1	;@0594F
	test	word ptr ds:[MODE_FLAGS], 2000h	;@05951
	jne	@@1	;@05957
	stc	;@05959
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]	;@0595A
	ret	;@0595E
@@1:	call	SET_OPERANDS	;@0595F
	and	byte ptr es:[OPND_STATE], 0EFh	;@05962
	test	byte ptr es:[OPND_SIZE], 80h	;@05968
	jne	@@3	;@0596E
	call	INHERIT_OVERRIDE_CHECK	;@05970
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05973
	mov	cx, word ptr es:[OPND_FLAGS]	;@05977
	and	cx, 8040h	;@0597C
	cmp	cx, 40h	;@05980
	je	@@2	;@05983
	mov	es, word ptr ds:[LEFT_OPERAND]	;@05985
	mov	ax, word ptr es:[OPND_VALUE]	;@05989
	call	SIZE_FROM_TYPE	;@0598D
	or	al, 80h	;@05990
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05992
	or	byte ptr es:[OPND_STATE], 40h	;@05996
	mov	byte ptr es:[OPND_PTR_SIZE], al	;@0599C
	mov	word ptr es:[OPND_PTR_TYPE], 0	;@059A0
@@2:	jmp	RIGHT_OPERAND_OK	;@059A7
@@3:	test	byte ptr es:[OPND_STATE], 20h	;@059AA
	je	@@4	;@059B0
	mov	al, byte ptr es:[OPND_SIZE]	;@059B2
	cmp	al, 87h	;@059B6
	jb	@@4	;@059B8
	cmp	al, 8Ah	;@059BA
	jae	@@4	;@059BC
	mov	es, word ptr ds:[LEFT_OPERAND]	;@059BE
	test	word ptr es:[OPND_VALUE], 8000h	;@059C2
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@059C9
	jne	@@4	;@059CD
	and	byte ptr es:[OPND_STATE], 0DFh	;@059CF
	xor	ax, ax	;@059D5
	mov	word ptr es:[OPND_ASSUME_SEGMENT], ax	;@059D7
	mov	word ptr es:[OPND_ASSUME_REG], ax	;@059DB
	mov	word ptr es:[OPND_ASSUME_FRAME], ax	;@059DF
@@4:	call	INHERIT_OVERRIDE_CHECK	;@059E3
	mov	es, word ptr ds:[LEFT_OPERAND]	;@059E6
	mov	ax, word ptr es:[OPND_VALUE]	;@059EA
	call	SIZE_FROM_TYPE	;@059EE
	or	al, 80h	;@059F1
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@059F3
	mov	byte ptr es:[OPND_SIZE], al	;@059F7
	xor	ax, ax	;@059FB
	mov	byte ptr es:[OPND_PTR_SIZE], al	;@059FD
	mov	word ptr es:[OPND_PTR_TYPE], ax	;@05A01
	mov	word ptr es:[OPND_TYPE], ax	;@05A05
	and	byte ptr es:[OPND_STATE], 0BFh	;@05A09
	mov	es, word ptr ds:[LEFT_OPERAND]	;@05A0F
	test	byte ptr es:[OPND_SIZE], 80h	;@05A13
	jne	@@5	;@05A19
	jmp	RIGHT_OPERAND_OK	;@05A1B
@@5:	mov	ax, word ptr es:[OPND_OVERRIDE]	;@05A1E
	mov	cx, word ptr es:[OPND_FRAME]	;@05A22
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05A27
	mov	word ptr es:[OPND_OVERRIDE], ax	;@05A2B
	mov	word ptr es:[OPND_FRAME], cx	;@05A2F
	jmp	RIGHT_OPERAND_OK	;@05A34
; OPERAND_PTR_MEMORY, OPERAND_TYPE_HIGH, OPERAND_TYPE_LOW, OPERAND_PTR_DONE: Ideal mode's "type
; PTR expression" (also a type directly followed by an expression), "type HIGH expression" and
; "type LOW expression": the left operand is the type, the right the expression. OPERAND_PTR_DONE
; gives the left operand's kind and type (OPND_SIZE, OPND_TYPE) to the right one, clears its PTR
; type, and returns the right one. OPERAND_PTR_MEMORY first checks the expression as a pointer and
; memory reference; OPERAND_TYPE_HIGH and OPERAND_TYPE_LOW check both kinds (NEED_TYPE_KIND_2),
; and HIGH adds the expression's size less the type's to its offset when that is not negative
; (formerly OPERAND_PTR_KIND, OPERAND_TYPE_LOW).
OPERAND_PTR_MEMORY:	call	SET_OPERANDS	;@05A37
	call	CHECK_POINTER_KIND	;@05A3A
	call	OPERAND_AS_POINTER	;@05A3D
OPERAND_PTR_DONE:	mov	es, word ptr ds:[LEFT_OPERAND]	;@05A40
	mov	al, byte ptr es:[OPND_SIZE]	;@05A44
	mov	cx, word ptr es:[OPND_TYPE]	;@05A48
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05A4D
	mov	byte ptr es:[OPND_SIZE], al	;@05A51
	mov	word ptr es:[OPND_TYPE], cx	;@05A55
	xor	ax, ax	;@05A5A
	mov	byte ptr es:[OPND_PTR_SIZE], al	;@05A5C
	mov	word ptr es:[OPND_PTR_TYPE], ax	;@05A60
	jmp	RIGHT_OPERAND_OK	;@05A64
OPERAND_TYPE_HIGH:	call	SET_OPERANDS	;@05A67
	call	NEED_TYPE_KIND_2	;@05A6A
	call	OPERAND_AS_POINTER	;@05A6D
	mov	es, word ptr ds:[LEFT_OPERAND]	;@05A70
	call	NEED_TYPE_KIND_2	;@05A74
	mov	es, word ptr ds:[LEFT_OPERAND]	;@05A77
	mov	bl, byte ptr es:[OPND_SIZE]	;@05A7B
	sub	bl, 80h	;@05A80
	mov	cx, word ptr es:[OPND_TYPE]	;@05A83
	call	TYPE_SIZE	;@05A88
	push	ax	;@05A8B
	push	dx	;@05A8C
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05A8D
	mov	bl, byte ptr es:[OPND_SIZE]	;@05A91
	sub	bl, 80h	;@05A96
	mov	cx, word ptr es:[OPND_TYPE]	;@05A99
	call	TYPE_SIZE	;@05A9E
	pop	cx	;@05AA1
	pop	bx	;@05AA2
	sub	ax, bx	;@05AA3
	sbb	dx, cx	;@05AA5
	jb	@@1	;@05AA7
	add	word ptr es:[OPND_VALUE], ax	;@05AA9
	adc	word ptr es:[OPND_VALUE_HIGH], dx	;@05AAE
	adc	byte ptr es:[OPND_VALUE_TOP], 0	;@05AB3
	call	CHECK_VALUE_SIGN	;@05AB9
@@1:	jmp	OPERAND_PTR_DONE	;@05ABC
OPERAND_TYPE_LOW:	call	SET_OPERANDS	;@05ABE
	call	NEED_TYPE_KIND_2	;@05AC1
	call	OPERAND_AS_POINTER	;@05AC4
	mov	es, word ptr ds:[LEFT_OPERAND]	;@05AC7
	call	NEED_TYPE_KIND_2	;@05ACB
	jmp	OPERAND_PTR_DONE	;@05ACE
; TYPE_UNKNOWN: the type keyword UNKNOWN as an expression term (before an operand, as in UNKNOWN
; PTR): a new operand of kind 80h (NEW_OPERAND_KIND).
TYPE_UNKNOWN:	mov	bl, 80h	;@05AD1
	jmp	short NEW_OPERAND_KIND	;@05AD3
; TYPE_BYTE: the type keyword BYTE as an expression term (before an operand, as in BYTE PTR): a
; new operand of kind 81h (NEW_OPERAND_KIND).
TYPE_BYTE:	mov	bl, 81h	;@05AD5
	jmp	short NEW_OPERAND_KIND	;@05AD7
; TYPE_CODEPTR: the type keyword CODEPTR as an expression term (before an operand): DWORD (kind
; 83h) when MODEL_AND_LANGUAGE bit 1 (far code) is set, else WORD (82h).
TYPE_CODEPTR:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 2	;@05AD9
	jne	TYPE_DWORD	;@05ADE
	jmp	short TYPE_WORD	;@05AE0
; TYPE_DATAPTR: the type keyword DATAPTR as an expression term (before an operand): DWORD (kind
; 83h) when MODEL_AND_LANGUAGE bit 3 (far data) is set, else WORD (82h).
TYPE_DATAPTR:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 8	;@05AE2
	jne	TYPE_DWORD	;@05AE7
; TYPE_WORD: the type keyword WORD as an expression term (before an operand, as in WORD PTR): a
; new operand of kind 82h (NEW_OPERAND_KIND).
TYPE_WORD:	mov	bl, 82h	;@05AE9
	jmp	short NEW_OPERAND_KIND	;@05AEB
; TYPE_DWORD: the type keyword DWORD as an expression term (before an operand, as in DWORD PTR): a
; new operand of kind 83h (NEW_OPERAND_KIND).
TYPE_DWORD:	mov	bl, 83h	;@05AED
	jmp	short NEW_OPERAND_KIND	;@05AEF
; TYPE_QWORD: the type keyword QWORD as an expression term (before an operand, as in QWORD PTR): a
; new operand of kind 84h (NEW_OPERAND_KIND).
TYPE_QWORD:	mov	bl, 84h	;@05AF1
	jmp	short NEW_OPERAND_KIND	;@05AF3
; TYPE_PWORD: the type keywords PWORD and FWORD as expression terms (before an operand, as in
; PWORD PTR): a new operand of kind 85h (NEW_OPERAND_KIND).
TYPE_PWORD:	mov	bl, 85h	;@05AF5
	jmp	short NEW_OPERAND_KIND	;@05AF7
; TYPE_TBYTE: the type keyword TBYTE as an expression term (before an operand, as in TBYTE PTR): a
; new operand of kind 86h (NEW_OPERAND_KIND).
TYPE_TBYTE:	mov	bl, 86h	;@05AF9
	jmp	short NEW_OPERAND_KIND	;@05AFB
; TYPE_SHORT: the type keyword SHORT as an expression term (before an operand): a new operand of
; kind 87h (NEW_OPERAND_KIND).
TYPE_SHORT:	mov	bl, 87h	;@05AFD
	jmp	short NEW_OPERAND_KIND	;@05AFF
; TYPE_PROC: the type keyword PROC as an expression term (before an operand): FAR (kind 89h) when
; MODEL_AND_LANGUAGE bit 1 (far code) is set, else NEAR (88h); also the default distance of a PROC
; statement without a type (0E129, 0E169).
TYPE_PROC:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 2	;@05B01
	jne	@@1	;@05B06
; TYPE_NEAR, TYPE_FAR: the type keywords NEAR and FAR (TYPE_PROC picks one by the model).
TYPE_NEAR	label	near
	mov	bl, 88h	;@05B08
	jmp	short NEW_OPERAND_KIND	;@05B0A
TYPE_FAR	label	near
@@1:	mov	bl, 89h	;@05B0C
; NEW_OPERAND_KIND: a new operand of kind BL.
NEW_OPERAND_KIND:	call	NEW_OPERAND	;@05B0E
	mov	byte ptr es:[OPND_SIZE], bl	;@05B11
	xor	al, al	;@05B16
	ret	;@05B18
; OPERAND_STRUC_TYPE, OPERAND_SIZED_TYPE, OPERAND_UNDEFINED_TYPE: names as type terms. From
; EXPR_TYPE_PREFIX: a structure name gives a new operand of kind 8Ah with the structure in
; OPND_TYPE (its use noted for the cross-reference); a record name gives a new operand of the
; record's size kind (RECORD_TYPE_INFO's BL less 0A0h). From TYPE_OR_NAME: a name that is no
; type (yet) gives a new operand with the name in OPND_SYMBOL, LINE_STATUS_FLAGS bit 0 (forward
; reference) being set unless PASS_FLAGS bits 0Bh are set (formerly OPERAND_NUMBER_PREFIX).
OPERAND_STRUC_TYPE:	push	ax	;@05B19
	call	NEW_OPERAND	;@05B1A
	pop	ax	;@05B1D
	mov	byte ptr es:[OPND_SIZE], 8Ah	;@05B1E
	mov	word ptr es:[OPND_TYPE], ax	;@05B24
	mov	bx, ax	;@05B28
	call	XREF_NOTE_USE	;@05B2A
	xor	al, al	;@05B2D
	ret	;@05B2F
OPERAND_SIZED_TYPE:	mov	es, ax	;@05B30
	call	RECORD_TYPE_INFO	;@05B32
	push	bx	;@05B35
	call	NEW_OPERAND	;@05B36
	pop	bx	;@05B39
	sub	bl, 0A0h	;@05B3A
	mov	byte ptr es:[OPND_SIZE], bl	;@05B3D
	xor	al, al	;@05B42
	ret	;@05B44
OPERAND_UNDEFINED_TYPE:	mov	bx, ax	;@05B45
	call	NEW_OPERAND	;@05B47
	mov	word ptr es:[OPND_SYMBOL], bx	;@05B4A
	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@05B4F
	jne	@@1	;@05B54
	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@05B56
@@1:	xor	al, al	;@05B5B
	ret	;@05B5D
; OPERAND_DOT_MEMBER: a ".member" applied to the left operand (its structure's member found).
OPERAND_DOT_MEMBER:	mov	word ptr ds:[MIDDLE_OPERAND], ax	;@05B5E
	call	SET_LEFT_OPERAND	;@05B61
	call	NEED_TYPE_KIND	;@05B64
	call	OPERAND_AS_POINTER	;@05B67
	cmp	byte ptr es:[OPND_SIZE], 8Ah	;@05B6A
	jne	@@1	;@05B70
	mov	es, word ptr es:[OPND_TYPE]	;@05B72
	mov	ax, word ptr ds:[MIDDLE_OPERAND]	;@05B77
	call	FIND_STRUC_MEMBER	;@05B7A
	je	@@2	;@05B7D
	mov	es, word ptr ds:[LEFT_OPERAND]	;@05B7F
	sub	bl, 0A0h	;@05B83
	mov	byte ptr es:[OPND_SIZE], bl	;@05B86
	mov	word ptr es:[OPND_TYPE], cx	;@05B8B
	add	word ptr es:[OPND_VALUE], ax	;@05B90
	adc	word ptr es:[OPND_VALUE_HIGH], dx	;@05B95
	call	CHECK_VALUE_SIGN	;@05B9A
@@1:	jmp	LEFT_OPERAND_OK	;@05B9D
@@2:	mov	es, word ptr ds:[LEFT_OPERAND]	;@05BA0
	mov	ax, word ptr es:[OPND_TYPE]	;@05BA4
	mov	word ptr es:[OPND_SYMBOL], ax	;@05BA8
	call	NOTE_UNDEFINED	;@05BAC
	jmp	LEFT_OPERAND_OK	;@05BAF
; TRIAL_FAIL_OR_COLON: the "segment:" override operator (Ideal and MASM); in a trial parse, unless
; MODE_FLAGS bit 2000h is set, the trial is given up at once (carry, SP from TRIAL_PARSE_SP).
TRIAL_FAIL_OR_COLON:	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0	;@05BB2
	je	@@1	;@05BB7
	test	word ptr ds:[MODE_FLAGS], 2000h	;@05BB9
	jne	@@1	;@05BBF
	stc	;@05BC1
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]	;@05BC2
	ret	;@05BC6
@@1:	call	SET_OPERANDS	;@05BC7
	test	byte ptr es:[OPND_STATE], 10h	;@05BCA
	je	@@2	;@05BD0
	call	OPERAND_VALUE_FORM	;@05BD2
	and	byte ptr es:[OPND_STATE], 0EFh	;@05BD5
@@2:	mov	es, word ptr ds:[LEFT_OPERAND]	;@05BDB
	call	NEED_SCALAR	;@05BDF
	call	CHECK_OVERRIDE_OPERAND	;@05BE2
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05BE5
	test	byte ptr es:[OPND_SIZE], 80h	;@05BE9
	jne	@@3	;@05BEF
	test	word ptr ds:[MODE_FLAGS], 1000h	;@05BF1
	jne	@@3	;@05BF7
	test	byte ptr es:[OPND_FLAGS], 4	;@05BF9
	jne	@@3	;@05BFF
	call	@@3	;@05C01
	and	byte ptr es:[OPND_FLAGS], 0FBh	;@05C04
	and	byte ptr es:[OPND_SIZE], 7Fh	;@05C0A
	xor	ax, ax	;@05C10
	mov	word ptr es:[OPND_OVERRIDE], ax	;@05C12
	mov	word ptr es:[OPND_FRAME], ax	;@05C16
	mov	word ptr es:[OPND_SEGMENT], ax	;@05C1A
	mov	byte ptr es:[OPND_RELOC], al	;@05C1E
	ret	;@05C22
@@3:	mov	es, word ptr ds:[LEFT_OPERAND]	;@05C23
	mov	al, byte ptr es:[OPND_FLAGS]	;@05C27
	test	al, 4	;@05C2B
	je	@@4	;@05C2D
	test	al, 40h	;@05C2F
	jne	@@5	;@05C31
	mov	al, byte ptr es:[OPND_RELOC]	;@05C33
	and	al, 7	;@05C37
	cmp	al, 4	;@05C39
	jne	@@5	;@05C3B
@@4:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05C3D
	test	byte ptr es:[OPND_FLAGS], 4	;@05C41
	je	@@6	;@05C47
	mov	al, byte ptr es:[OPND_RELOC]	;@05C49
	and	al, 7	;@05C4D
	cmp	al, 4	;@05C4F
	jb	@@6	;@05C51
	test	word ptr ds:[MODE_FLAGS], 1000h	;@05C53
	je	@@7	;@05C59
@@5:	mov	cx, 69h	;@05C5B
	call	ERROR_REPORT_CLEAR	;@05C5E
@@6:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05C61
	call	CHECK_POINTER_KIND	;@05C65
	mov	es, word ptr ds:[LEFT_OPERAND]	;@05C68
	test	byte ptr es:[OPND_FLAGS], 40h	;@05C6C
	je	@@8	;@05C72
	mov	ax, word ptr es:[OPND_BASE]	;@05C74
	call	IS_REGISTER_SYMBOL	;@05C78
	je	@@9	;@05C7B
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05C7D
	mov	word ptr es:[OPND_OVERRIDE], 0	;@05C81
	mov	cx, 1Fh	;@05C88
	call	ERROR_REPORT_IF	;@05C8B
@@7:	jmp	RIGHT_OPERAND_OK	;@05C8E
@@8:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05C91
	mov	word ptr es:[OPND_OVERRIDE], 0	;@05C95
	jmp	short @@11	;@05C9C
@@9:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05C9E
	mov	word ptr es:[OPND_OVERRIDE], ax	;@05CA2
	mov	word ptr es:[OPND_ASSUME_REG], ax	;@05CA6
	mov	es, ax	;@05CAA
	call	SYMBOL_CURRENT_VALUE	;@05CAC
	mov	ds, ax	;@05CAF
	mov	es, word ptr ss:[LEFT_OPERAND]	;@05CB1
	mov	ax, word ptr ds:[OPND_SYMBOL]	;@05CB6
	mov	word ptr es:[OPND_SYMBOL], ax	;@05CB9
	and	ax, ax	;@05CBD
	je	@@10	;@05CBF
	push	ds	;@05CC1
	push	ss	;@05CC2
	pop	ds	;@05CC3
	call	NOTE_UNDEFINED	;@05CC4
	pop	ds	;@05CC7
@@10:	mov	ax, word ptr ds:[OPND_VALUE]	;@05CC8
	add	word ptr es:[OPND_VALUE], ax	;@05CCB
	mov	ax, word ptr ds:[OPND_VALUE_HIGH]	;@05CD0
	adc	word ptr es:[OPND_VALUE_HIGH], ax	;@05CD3
	mov	al, byte ptr ds:[OPND_VALUE_TOP]	;@05CD8
	adc	byte ptr es:[OPND_VALUE_TOP], al	;@05CDB
	mov	al, byte ptr ds:[OPND_FLAGS]	;@05CE0
	and	al, 4	;@05CE3
	or	byte ptr es:[OPND_FLAGS], al	;@05CE5
	mov	al, byte ptr ds:[OPND_RELOC]	;@05CEA
	mov	byte ptr es:[OPND_RELOC], al	;@05CED
	mov	ax, word ptr ds:[OPND_STRUC]	;@05CF1
	mov	word ptr es:[OPND_STRUC], ax	;@05CF4
	mov	ax, word ptr ds:[OPND_FRAME]	;@05CF8
	mov	word ptr es:[OPND_FRAME], ax	;@05CFB
	mov	ax, word ptr ds:[OPND_SEGMENT]	;@05CFF
	mov	word ptr es:[OPND_SEGMENT], ax	;@05D02
	push	ss	;@05D06
	pop	ds	;@05D07
	call	CHECK_VALUE_SIGN	;@05D08
@@11:	mov	ax, word ptr ds:[LEFT_OPERAND]	;@05D0B
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05D0E
	call	OPERAND_TO_POINTER	;@05D12
	call	OPERAND_FRAME	;@05D15
	jmp	RIGHT_OPERAND_OK	;@05D18
; EVAL_SYMTYPE, EVAL_DOT_TYPE, SYMTYPE_BITS: SYMTYPE's and .TYPE's values: the SYMTYPE/.TYPE
; attribute byte of the left operand (EVAL_SYMTYPE keeps its +6 symbol, the forward-reference
; mark; EVAL_DOT_TYPE's operand is parsed with errors held off) (formerly OPERAND_OVERRIDE_KEEP,
; EVAL_DOT_TYPE, SYMTYPE_BITS).
EVAL_SYMTYPE:	call	SET_LEFT_OPERAND	;@05D1B
	push	word ptr es:[OPND_SYMBOL]	;@05D1E
	call	SYMTYPE_BITS	;@05D23
	pop	word ptr es:[OPND_SYMBOL]	;@05D26
	jmp	LEFT_OPERAND_OK	;@05D2B
EVAL_DOT_TYPE:	call	SET_LEFT_OPERAND	;@05D2E
	call	SYMTYPE_BITS	;@05D31
	jmp	LEFT_OPERAND_OK	;@05D34
SYMTYPE_BITS:	xor	cl, cl	;@05D37
	cmp	word ptr es:[OPND_SYMBOL], 0	;@05D39
	jne	@@9	;@05D3F
	test	byte ptr es:[OPND_FLAGS], 4	;@05D41
	je	@@1	;@05D47
	mov	ax, word ptr es:[OPND_SEGMENT]	;@05D49
	call	IS_EXTERNAL_SYMBOL	;@05D4D
	je	@@1	;@05D50
	or	cl, 80h	;@05D52
@@1:	mov	al, byte ptr es:[OPND_SIZE]	;@05D55
	test	al, 80h	;@05D59
	je	@@5	;@05D5B
	cmp	al, 87h	;@05D5D
	jb	@@3	;@05D5F
	cmp	al, 8Ah	;@05D61
	jae	@@3	;@05D63
	test	byte ptr es:[OPND_STATE], 10h	;@05D65
	je	@@2	;@05D6B
	or	cl, 4	;@05D6D
@@2:	or	cl, 21h	;@05D70
	jmp	short @@9	;@05D73
@@3:	test	byte ptr es:[OPND_FLAGS], 40h	;@05D75
	jne	@@6	;@05D7B
	test	byte ptr es:[OPND_STATE], 10h	;@05D7D
	jne	@@4	;@05D83
	or	cl, 2Ah	;@05D85
	jmp	short @@9	;@05D88
@@4:	or	cl, 26h	;@05D8A
	jmp	short @@9	;@05D8D
@@5:	mov	al, byte ptr es:[OPND_RELOC]	;@05D8F
	and	al, 7	;@05D93
	cmp	al, 4	;@05D95
	jne	@@7	;@05D97
@@6:	or	cl, 20h	;@05D99
	jmp	short @@9	;@05D9C
@@7:	test	byte ptr es:[OPND_FLAGS], 40h	;@05D9E
	jne	@@8	;@05DA4
	test	byte ptr es:[OPND_FLAGS], 4	;@05DA6
	jne	@@9	;@05DAC
	or	cl, 24h	;@05DAE
	jmp	short @@9	;@05DB1
@@8:	test	word ptr es:[OPND_FLAGS], 8080h	;@05DB3
	jne	@@6	;@05DBA
	or	cl, 30h	;@05DBC
@@9:	push	cx	;@05DBF
	call	CLEAR_OPERAND	;@05DC0
	pop	cx	;@05DC3
	mov	byte ptr es:[OPND_VALUE], cl	;@05DC4
	jmp	LEFT_OPERAND_OK	;@05DC9
; EXPR_OR, EXPR_XOR, EXPR_AND, EXPR_NOT: the bitwise operators on the operands at [55D2h] and
; [55D6h] (NOT: on one).
EXPR_OR:	call	SCALAR_OPERANDS	;@05DCC
	mov	es, word ptr ds:[LEFT_OPERAND]	;@05DCF
	mov	ax, word ptr es:[OPND_VALUE]	;@05DD3
	mov	bx, word ptr es:[OPND_VALUE_HIGH]	;@05DD7
	mov	dl, byte ptr es:[OPND_VALUE_TOP]	;@05DDC
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05DE1
	or	word ptr es:[OPND_VALUE], ax	;@05DE5
	or	word ptr es:[OPND_VALUE_HIGH], bx	;@05DEA
	or	byte ptr es:[OPND_VALUE_TOP], dl	;@05DEF
	jmp	INHERIT_TYPE_JUMP	;@05DF4
EXPR_XOR:	call	SCALAR_OPERANDS	;@05DF7
	mov	es, word ptr ds:[LEFT_OPERAND]	;@05DFA
	mov	ax, word ptr es:[OPND_VALUE]	;@05DFE
	mov	bx, word ptr es:[OPND_VALUE_HIGH]	;@05E02
	mov	dl, byte ptr es:[OPND_VALUE_TOP]	;@05E07
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05E0C
	xor	word ptr es:[OPND_VALUE], ax	;@05E10
	xor	word ptr es:[OPND_VALUE_HIGH], bx	;@05E15
	xor	byte ptr es:[OPND_VALUE_TOP], dl	;@05E1A
	jmp	INHERIT_TYPE_JUMP	;@05E1F
EXPR_AND:	call	SCALAR_OPERANDS	;@05E22
	mov	es, word ptr ds:[LEFT_OPERAND]	;@05E25
	mov	ax, word ptr es:[OPND_VALUE]	;@05E29
	mov	bx, word ptr es:[OPND_VALUE_HIGH]	;@05E2D
	mov	dl, byte ptr es:[OPND_VALUE_TOP]	;@05E32
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05E37
	and	word ptr es:[OPND_VALUE], ax	;@05E3B
	and	word ptr es:[OPND_VALUE_HIGH], bx	;@05E40
	and	byte ptr es:[OPND_VALUE_TOP], dl	;@05E45
	jmp	INHERIT_TYPE_JUMP	;@05E4A
EXPR_NOT:	call	SET_LEFT_OPERAND	;@05E4D
	call	NEED_SCALAR	;@05E50
	call	CHECK_OPERAND_SIZE	;@05E53
	call	NEED_ABSOLUTE	;@05E56
	not	word ptr es:[OPND_VALUE]	;@05E59
	not	word ptr es:[OPND_VALUE_HIGH]	;@05E5E
	not	byte ptr es:[OPND_VALUE_TOP]	;@05E63
	jmp	LEFT_OPERAND_OK	;@05E68
; EXPR_EQ, EXPR_NE, EXPR_LT, EXPR_LE, EXPR_GT, EXPR_GE: compare the operands at [55D2h] and
; [55D6h] (their difference, through EXPR_SUB): true is FFFFFFFFh, false 0 (SET_TRUTH).
EXPR_EQ:	call	EXPR_SUB	;@05E6B
	call	SCALAR_LEFT_2	;@05E6E
	call	DIFFERENCE_FLAGS	;@05E71
	mov	ax, 0FFFFh	;@05E74
	je	@@1	;@05E77
	xor	ax, ax	;@05E79
@@1:	jmp	short SET_TRUTH	;@05E7B
EXPR_NE:	call	EXPR_SUB	;@05E7D
	call	SCALAR_LEFT_2	;@05E80
	call	DIFFERENCE_FLAGS	;@05E83
	mov	ax, 0FFFFh	;@05E86
	jne	@@1	;@05E89
	xor	ax, ax	;@05E8B
@@1:	jmp	short SET_TRUTH	;@05E8D
EXPR_LT:	call	EXPR_SUB	;@05E8F
	call	SCALAR_LEFT	;@05E92
	call	DIFFERENCE_FLAGS	;@05E95
	mov	ax, 0FFFFh	;@05E98
	jb	@@1	;@05E9B
	xor	ax, ax	;@05E9D
@@1:	jmp	short SET_TRUTH	;@05E9F
EXPR_LE:	call	EXPR_SUB	;@05EA1
	call	SCALAR_LEFT_2	;@05EA4
	call	DIFFERENCE_FLAGS	;@05EA7
	mov	ax, 0FFFFh	;@05EAA
	jbe	@@1	;@05EAD
	xor	ax, ax	;@05EAF
@@1:	jmp	short SET_TRUTH	;@05EB1
EXPR_GT:	call	EXPR_SUB	;@05EB3
	call	SCALAR_LEFT	;@05EB6
	call	DIFFERENCE_FLAGS	;@05EB9
	mov	ax, 0FFFFh	;@05EBC
	ja	@@1	;@05EBF
	xor	ax, ax	;@05EC1
@@1:	jmp	short SET_TRUTH	;@05EC3
EXPR_GE:	call	EXPR_SUB	;@05EC5
	call	SCALAR_LEFT_2	;@05EC8
	call	DIFFERENCE_FLAGS	;@05ECB
	mov	ax, 0FFFFh	;@05ECE
	jae	@@1	;@05ED1
	xor	ax, ax	;@05ED3
@@1:	jmp	short SET_TRUTH	;@05ED5
SET_TRUTH:	mov	word ptr es:[OPND_VALUE], ax	;@05ED7
	mov	word ptr es:[OPND_VALUE_HIGH], ax	;@05EDB
	mov	byte ptr es:[OPND_VALUE_TOP], al	;@05EDF
	jmp	LEFT_OPERAND_OK	;@05EE3
; DIFFERENCE_FLAGS: the flags of the difference EXPR_SUB left in the operand ES, for the
; comparisons. A nonzero difference (only the low word is tested unless Ideal mode or .386,
; MODE_FLAGS 1008h) gives ZF clear and CF = the sign (bit 0 of OPND_VALUE_TOP). A zero one clears
; OPND_FLAGS bits 4-6 and the registers decide, CF clear: none, ZF set; a scaled one (bit 5) or a
; base without an index, ZF clear; a base and an index, ZF from comparing OPND_BASE with
; OPND_INDEX.
DIFFERENCE_FLAGS:	mov	ax, word ptr es:[OPND_VALUE]	;@05EE6
	test	word ptr ds:[MODE_FLAGS], 1008h	;@05EEA
	jne	@@1	;@05EF0
	and	ax, ax	;@05EF2
	jmp	short @@2	;@05EF4
@@1:	or	ax, word ptr es:[OPND_VALUE_HIGH]	;@05EF6
@@2:	je	@@5	;@05EFB
	mov	al, byte ptr es:[OPND_VALUE_TOP]	;@05EFD
	rcr	al, 1	;@05F01
	ret	;@05F03
@@5:	mov	al, byte ptr es:[OPND_FLAGS]	;@05F04
	and	byte ptr es:[OPND_FLAGS], 8Fh	;@05F08
	test	al, 20h	;@05F0E
	jne	@@4	;@05F10
	test	al, 40h	;@05F12
	je	@@4	;@05F14
	test	al, 10h	;@05F16
	je	@@3	;@05F18
	mov	ax, word ptr es:[OPND_BASE]	;@05F1A
	cmp	ax, word ptr es:[OPND_INDEX]	;@05F1E
	clc	;@05F23
	ret	;@05F24
@@3:	xor	al, al	;@05F25
	dec	al	;@05F27
@@4:	clc	;@05F29
	ret	;@05F2A
; EXPR_ADD: the sum of the operands at [55D2h] and [55D6h]: two relocatable quantities cannot
; be added.
EXPR_ADD:	call	SET_OPERANDS	;@05F2B
	mov	es, word ptr ds:[LEFT_OPERAND]	;@05F2E
	test	byte ptr es:[OPND_SIZE], 80h	;@05F32
	jne	@@1	;@05F38
	call	NEED_SCALAR	;@05F3A
	call	ERROR_IF_MEMORY	;@05F3D
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05F40
	test	byte ptr es:[OPND_SIZE], 80h	;@05F44
	jne	@@4	;@05F4A
	call	NEED_SCALAR	;@05F4C
	call	ERROR_IF_MEMORY	;@05F4F
	call	SAME_SIZE_IF_KNOWN	;@05F52
	jmp	short @@5	;@05F55
@@1:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05F57
	test	byte ptr es:[OPND_SIZE], 80h	;@05F5B
	jne	@@3	;@05F61
@@2:	call	NEED_SCALAR	;@05F63
	call	CHECK_OPERAND_SIZE	;@05F66
	call	ERROR_IF_MEMORY	;@05F69
	mov	es, word ptr ds:[LEFT_OPERAND]	;@05F6C
	mov	al, byte ptr es:[OPND_SIZE]	;@05F70
	mov	dx, word ptr es:[OPND_TYPE]	;@05F74
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05F79
	mov	byte ptr es:[OPND_SIZE], al	;@05F7D
	mov	word ptr es:[OPND_TYPE], dx	;@05F81
	call	INHERIT_OVERRIDE	;@05F86
	call	INHERIT_TYPE	;@05F89
	jmp	short @@6	;@05F8C
@@3:	test	word ptr ds:[MODE_FLAGS], 1000h	;@05F8E
	jne	@@2	;@05F94
	jmp	short @@5	;@05F96
@@4:	call	ERROR_IF_MEMORY	;@05F98
@@5:	call	INHERIT_OVERRIDE_CHECK	;@05F9B
	call	INHERIT_TYPE_CHECK	;@05F9E
@@6:	call	ADD_REGISTERS	;@05FA1
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05FA4
	test	byte ptr es:[OPND_FLAGS], 4	;@05FA8
	mov	es, word ptr ds:[LEFT_OPERAND]	;@05FAE
	je	@@7	;@05FB2
	test	byte ptr es:[OPND_FLAGS], 4	;@05FB4
	je	@@7	;@05FBA
	mov	cx, 6Ah	;@05FBC
	call	ERROR_REPORT_CLEAR	;@05FBF
@@7:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@05FC2
	mov	ds, word ptr ds:[LEFT_OPERAND]	;@05FC6
	test	byte ptr ds:[OPND_FLAGS], 4	;@05FCA
	je	@@8	;@05FCF
	or	byte ptr es:[OPND_FLAGS], 4	;@05FD1
	mov	al, byte ptr ds:[OPND_RELOC]	;@05FD7
	mov	byte ptr es:[OPND_RELOC], al	;@05FDA
	mov	ax, word ptr ds:[OPND_STRUC]	;@05FDE
	mov	word ptr es:[OPND_STRUC], ax	;@05FE1
	mov	ax, word ptr ds:[OPND_FRAME]	;@05FE5
	mov	word ptr es:[OPND_FRAME], ax	;@05FE8
	mov	ax, word ptr ds:[OPND_SEGMENT]	;@05FEC
	mov	word ptr es:[OPND_SEGMENT], ax	;@05FEF
	mov	ax, word ptr ds:[OPND_FIELD_16]	;@05FF3
	mov	word ptr es:[OPND_FIELD_16], ax	;@05FF6
@@8:	mov	ax, word ptr ds:[OPND_OVERRIDE]	;@05FFA
	and	ax, ax	;@05FFD
	je	@@9	;@05FFF
	mov	word ptr es:[OPND_OVERRIDE], ax	;@06001
@@9:	mov	ax, word ptr ds:[OPND_VALUE]	;@06005
	add	word ptr es:[OPND_VALUE], ax	;@06008
	mov	ax, word ptr ds:[OPND_VALUE_HIGH]	;@0600D
	adc	word ptr es:[OPND_VALUE_HIGH], ax	;@06010
	mov	al, byte ptr ds:[OPND_VALUE_TOP]	;@06015
	adc	byte ptr es:[OPND_VALUE_TOP], al	;@06018
	mov	al, byte ptr ds:[OPND_STATE]	;@0601D
	and	al, 3	;@06020
	or	byte ptr es:[OPND_STATE], al	;@06022
	mov	ax, ss	;@06027
	mov	ds, ax	;@06029
	call	CHECK_VALUE_SIGN	;@0602B
	jmp	RIGHT_OPERAND_OK	;@0602E
; EXPR_SUB: the difference of the operands at [55D2h] and [55D6h]: relocatable quantities must
; be in the same segment.
EXPR_SUB:	call	SET_OPERANDS	;@06031
	mov	es, word ptr ds:[LEFT_OPERAND]	;@06034
	test	byte ptr es:[OPND_SIZE], 80h	;@06038
	jne	@@3	;@0603E
	call	NEED_SCALAR	;@06040
	call	CHECK_OPERAND_SIZE	;@06043
	call	ERROR_IF_MEMORY	;@06046
	call	INHERIT_OVERRIDE_CHECK	;@06049
	call	INHERIT_TYPE_CHECK	;@0604C
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0604F
	test	word ptr ds:[MODE_FLAGS], 1000h	;@06053
	jne	@@1	;@06059
	test	byte ptr es:[OPND_SIZE], 80h	;@0605B
	jne	@@6	;@06061
@@1:	call	NEED_SCALAR	;@06063
	call	CHECK_OPERAND_SIZE	;@06066
	call	ERROR_IF_MEMORY	;@06069
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0606C
	je	@@2	;@06072
	call	CHECK_NO_REGISTERS_2	;@06074
	call	SAME_SIZE_IF_KNOWN	;@06077
@@2:	jmp	short @@7	;@0607A
@@3:	call	ERROR_IF_MEMORY	;@0607C
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0607F
	test	byte ptr es:[OPND_SIZE], 80h	;@06083
	jne	@@5	;@06089
	call	NEED_SCALAR	;@0608B
	call	CHECK_OPERAND_SIZE	;@0608E
	test	word ptr ds:[MODE_FLAGS], 1000h	;@06091
	je	@@4	;@06097
	call	CHECK_NO_REGISTERS_2	;@06099
@@4:	call	INHERIT_OVERRIDE	;@0609C
	call	INHERIT_TYPE	;@0609F
	mov	es, word ptr ds:[LEFT_OPERAND]	;@060A2
	mov	al, byte ptr es:[OPND_SIZE]	;@060A6
	mov	dx, word ptr es:[OPND_TYPE]	;@060AA
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@060AF
	mov	byte ptr es:[OPND_SIZE], al	;@060B3
	mov	word ptr es:[OPND_TYPE], dx	;@060B7
	jmp	short @@7	;@060BC
@@5:	test	word ptr ds:[MODE_FLAGS], 1000h	;@060BE
	je	@@6	;@060C4
	mov	al, byte ptr es:[OPND_SIZE]	;@060C6
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@060CA
	mov	byte ptr es:[OPND_SIZE], al	;@060CE
	call	CHECK_NO_REGISTERS	;@060D2
@@6:	and	byte ptr es:[OPND_STATE], 0DFh	;@060D5
	xor	ax, ax	;@060DB
	mov	word ptr es:[OPND_ASSUME_SEGMENT], ax	;@060DD
	mov	word ptr es:[OPND_ASSUME_FRAME], ax	;@060E1
	mov	word ptr es:[OPND_ASSUME_REG], ax	;@060E5
	mov	word ptr es:[OPND_TYPE], ax	;@060E9
	mov	byte ptr es:[OPND_SIZE], 0	;@060ED
@@7:	call	ADD_REGISTERS	;@060F3
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@060F6
	mov	al, byte ptr es:[OPND_RELOC]	;@060FA
	and	al, 7	;@060FE
	je	@@10	;@06100
	cmp	word ptr es:[OPND_SYMBOL], 0	;@06102
	jne	@@8	;@06108
	mov	bx, word ptr es:[OPND_SEGMENT]	;@0610A
	mov	cx, word ptr es:[OPND_FRAME]	;@0610F
	mov	es, word ptr ds:[LEFT_OPERAND]	;@06114
	mov	ah, byte ptr es:[OPND_RELOC]	;@06118
	and	ah, 7	;@0611D
	je	@@9	;@06120
	cmp	cx, word ptr es:[OPND_FRAME]	;@06122
	jne	@@9	;@06127
	cmp	bx, word ptr es:[OPND_SEGMENT]	;@06129
	jne	@@11	;@0612E
	test	word ptr ds:[MODE_FLAGS], 1000h	;@06130
	je	@@8	;@06136
	cmp	al, ah	;@06138
	je	@@8	;@0613A
	cmp	ah, 3	;@0613C
	jne	@@9	;@0613F
	cmp	al, 1	;@06141
	jne	@@9	;@06143
	call	@@16	;@06145
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@06148
	call	@@16	;@0614C
	and	byte ptr es:[OPND_RELOC], 0F8h	;@0614F
	or	byte ptr es:[OPND_RELOC], 2	;@06155
	mov	ds, word ptr ds:[LEFT_OPERAND]	;@0615B
	jmp	@@14	;@0615F
@@8:	jmp	short @@12	;@06162
@@9:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@06164
	mov	cx, 6Bh	;@06168
	call	ERROR_REPORT_CLEAR	;@0616B
	jmp	short @@13	;@0616E
@@10:	mov	ds, word ptr ds:[LEFT_OPERAND]	;@06170
	mov	al, byte ptr ds:[OPND_FLAGS]	;@06174
	and	al, 4	;@06177
	or	byte ptr es:[OPND_FLAGS], al	;@06179
	mov	al, byte ptr ds:[OPND_RELOC]	;@0617E
	mov	byte ptr es:[OPND_RELOC], al	;@06181
	mov	ax, word ptr ds:[OPND_STRUC]	;@06185
	mov	word ptr es:[OPND_STRUC], ax	;@06188
	mov	ax, word ptr ds:[OPND_SEGMENT]	;@0618C
	mov	word ptr es:[OPND_SEGMENT], ax	;@0618F
	mov	ax, word ptr ds:[OPND_FRAME]	;@06193
	mov	word ptr es:[OPND_FRAME], ax	;@06196
	mov	ax, word ptr ds:[OPND_FIELD_16]	;@0619A
	mov	word ptr es:[OPND_FIELD_16], ax	;@0619D
	jmp	short @@14	;@061A1
@@11:	cmp	al, ah	;@061A3
	jne	@@9	;@061A5
	mov	ax, bx	;@061A7
	call	IS_EXTERNAL_SYMBOL	;@061A9
	jne	@@9	;@061AC
	mov	ax, word ptr es:[OPND_SEGMENT]	;@061AE
	call	IS_EXTERNAL_SYMBOL	;@061B2
	je	@@9	;@061B5
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@061B7
	mov	word ptr es:[OPND_FRAME], ax	;@061BB
	mov	word ptr es:[OPND_SEGMENT], ax	;@061BF
	mov	byte ptr es:[OPND_SIZE], 0	;@061C3
	mov	word ptr es:[OPND_TYPE], 0	;@061C9
	mov	ds, word ptr ds:[LEFT_OPERAND]	;@061D0
	jmp	short @@14	;@061D4
@@12:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@061D6
	mov	byte ptr es:[OPND_SIZE], 0	;@061DA
	mov	word ptr es:[OPND_TYPE], 0	;@061E0
@@13:	mov	es, word ptr ds:[LEFT_OPERAND]	;@061E7
	call	@@16	;@061EB
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@061EE
	call	@@16	;@061F2
	xor	ax, ax	;@061F5
	and	byte ptr es:[OPND_FLAGS], 0FBh	;@061F7
	mov	byte ptr es:[OPND_RELOC], al	;@061FD
	mov	word ptr es:[OPND_FRAME], ax	;@06201
	mov	word ptr es:[OPND_SEGMENT], ax	;@06205
	mov	ds, word ptr ds:[LEFT_OPERAND]	;@06209
@@14:	mov	ax, word ptr ds:[OPND_OVERRIDE]	;@0620D
	and	ax, ax	;@06210
	je	@@15	;@06212
	mov	word ptr es:[OPND_OVERRIDE], ax	;@06214
@@15:	mov	ax, word ptr ds:[OPND_VALUE]	;@06218
	sub	ax, word ptr es:[OPND_VALUE]	;@0621B
	mov	word ptr es:[OPND_VALUE], ax	;@06220
	mov	ax, word ptr ds:[OPND_VALUE_HIGH]	;@06224
	sbb	ax, word ptr es:[OPND_VALUE_HIGH]	;@06227
	mov	word ptr es:[OPND_VALUE_HIGH], ax	;@0622C
	mov	al, byte ptr ds:[OPND_VALUE_TOP]	;@06230
	sbb	al, byte ptr es:[OPND_VALUE_TOP]	;@06233
	mov	byte ptr es:[OPND_VALUE_TOP], al	;@06238
	mov	al, byte ptr ds:[OPND_STATE]	;@0623C
	and	al, 3	;@0623F
	or	byte ptr es:[OPND_STATE], al	;@06241
	mov	ax, ss	;@06246
	mov	ds, ax	;@06248
	call	CHECK_VALUE_SIGN	;@0624A
	jmp	RIGHT_OPERAND_OK	;@0624D
@@16:	mov	ax, word ptr es:[OPND_FIELD_16]	;@06250
	cwd	;@06254
	mov	cl, dl	;@06255
	shl	ax, 1	;@06257
	rcl	dx, 1	;@06259
	shl	ax, 1	;@0625B
	rcl	dx, 1	;@0625D
	shl	ax, 1	;@0625F
	rcl	dx, 1	;@06261
	shl	ax, 1	;@06263
	rcl	dx, 1	;@06265
	add	word ptr es:[OPND_VALUE], ax	;@06267
	adc	word ptr es:[OPND_VALUE_HIGH], dx	;@0626C
	adc	byte ptr es:[OPND_VALUE_TOP], cl	;@06271
	mov	word ptr es:[OPND_FIELD_16], 0	;@06276
	jmp	CHECK_VALUE_SIGN	;@0627D
; EXPR_MUL, EXPR_DIV, EXPR_MOD: the product, quotient or remainder of the operands at [55D2h] and
; [55D6h], the result in the right operand. EXPR_DIV and EXPR_MOD take plain numbers only.
; EXPR_MUL also takes a register operand (OPND_FLAGS bit 6) times a number, for a scaled index:
; the result keeps the register (OPND_BASE) and its OPND_SCALE is multiplied by the number (not
; when the right operand is bracketed, OPND_STATE bit 7); a scale that does not fit a signed word
; is "Arithmetic overflow" and becomes 1, and OPND_FLAGS bit 5 marks a scale other than 1. Without
; Ideal mode or .386 EXPR_MUL's values must fit 16 signed bits (CHECK_SIGNED_16), else 32
; (CHECK_RANGE_32).
EXPR_MUL:	call	SET_OPERANDS	;@06280
	call	INHERIT_OVERRIDE_CHECK	;@06283
	mov	es, word ptr ds:[LEFT_OPERAND]	;@06286
	call	NEED_SCALAR	;@0628A
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0628D
	call	NEED_SCALAR	;@06291
	call	SAME_SIZE_IF_KNOWN	;@06294
	mov	es, word ptr ds:[LEFT_OPERAND]	;@06297
	test	byte ptr es:[OPND_FLAGS], 40h	;@0629B
	je	@@1	;@062A1
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@062A3
	call	NEED_ABSOLUTE	;@062A7
	mov	es, word ptr ds:[LEFT_OPERAND]	;@062AA
	jmp	short @@2	;@062AE
@@1:	call	NEED_ABSOLUTE	;@062B0
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@062B3
@@2:	call	CHECK_MUL_OPERANDS	;@062B7
	test	word ptr ds:[MODE_FLAGS], 1008h	;@062BA
	jne	@@4	;@062C0
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@062C2
	call	CHECK_SIGNED_16	;@062C6
	mov	es, word ptr ds:[LEFT_OPERAND]	;@062C9
	call	CHECK_SIGNED_16	;@062CD
@@3:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@062D0
	mov	ds, word ptr ds:[LEFT_OPERAND]	;@062D4
	test	byte ptr ds:[OPND_FLAGS], 40h	;@062D8
	je	@@5	;@062DD
	mov	ax, word ptr ds:[OPND_BASE]	;@062DF
	mov	word ptr es:[OPND_BASE], ax	;@062E2
	or	byte ptr es:[OPND_FLAGS], 40h	;@062E6
	mov	ax, word ptr ds:[OPND_SCALE]	;@062EC
	mov	cx, word ptr es:[OPND_VALUE]	;@062EF
	mov	di, word ptr es:[OPND_VALUE_HIGH]	;@062F4
	mov	bl, byte ptr es:[OPND_VALUE_TOP]	;@062F9
	jmp	short @@6	;@062FE
@@4:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@06300
	call	CHECK_RANGE_32	;@06304
	mov	es, word ptr ds:[LEFT_OPERAND]	;@06307
	call	CHECK_RANGE_32	;@0630B
	jmp	@@3	;@0630E
@@5:	test	byte ptr es:[OPND_FLAGS], 40h	;@06310
	je	@@10	;@06316
	mov	ax, word ptr es:[OPND_SCALE]	;@06318
	mov	cx, word ptr ds:[OPND_VALUE]	;@0631C
	mov	di, word ptr ds:[OPND_VALUE_HIGH]	;@06320
	mov	bl, byte ptr ds:[OPND_VALUE_TOP]	;@06324
@@6:	cwd	;@06328
	mov	bh, dl	;@06329
	push	ss	;@0632B
	pop	ds	;@0632C
	test	byte ptr es:[OPND_STATE], 80h	;@0632D
	jne	@@8	;@06333
	call	SIGNED_MUL	;@06335
	mov	al, byte ptr [bx+4]	;@06338
	cbw	;@0633B
	cmp	ax, word ptr [bx+2]	;@0633C
	jne	@@7	;@0633F
	xor	al, byte ptr [bx+1]	;@06341
	and	al, 80h	;@06344
	mov	ax, word ptr [bx]	;@06346
	je	@@8	;@06348
@@7:	mov	cx, 2Ch	;@0634A
	call	ERROR_REPORT_IF	;@0634D
	mov	ax, 1	;@06350
@@8:	mov	word ptr es:[OPND_SCALE], ax	;@06353
	cmp	ax, 1	;@06357
	je	@@9	;@0635A
	or	byte ptr es:[OPND_FLAGS], 20h	;@0635C
@@9:	mov	ds, word ptr ds:[LEFT_OPERAND]	;@06362
@@10:	mov	al, byte ptr ds:[OPND_STATE]	;@06366
	and	al, 3	;@06369
	or	byte ptr es:[OPND_STATE], al	;@0636B
	mov	ax, word ptr ds:[OPND_VALUE]	;@06370
	mov	dx, word ptr ds:[OPND_VALUE_HIGH]	;@06373
	mov	bh, byte ptr ds:[OPND_VALUE_TOP]	;@06377
	mov	cx, word ptr es:[OPND_VALUE]	;@0637B
	mov	di, word ptr es:[OPND_VALUE_HIGH]	;@06380
	mov	bl, byte ptr es:[OPND_VALUE_TOP]	;@06385
	push	ss	;@0638A
	pop	ds	;@0638B
	call	SIGNED_MUL	;@0638C
	jmp	short SET_RIGHT_VALUE	;@0638F
; EXPR_DIV: DIV: the left operand divided by the right (both scalars within 32 bits), the result in
; the
; right operand.
EXPR_DIV:	call	SCALAR_OPERANDS	;@06391
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@06394
	call	CHECK_RANGE_32	;@06398
	mov	es, word ptr ds:[LEFT_OPERAND]	;@0639B
	call	CHECK_RANGE_32	;@0639F
	mov	ax, word ptr es:[OPND_VALUE]	;@063A2
	mov	dx, word ptr es:[OPND_VALUE_HIGH]	;@063A6
	mov	bh, byte ptr es:[OPND_VALUE_TOP]	;@063AB
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@063B0
	mov	cx, word ptr es:[OPND_VALUE]	;@063B4
	mov	di, word ptr es:[OPND_VALUE_HIGH]	;@063B9
	mov	bl, byte ptr es:[OPND_VALUE_TOP]	;@063BE
	call	SIGNED_DIV	;@063C3
	jmp	short SET_RIGHT_VALUE	;@063C6
; EXPR_MOD: MOD: the remainder of the left operand by the right (both scalars within 32 bits), the
; result
; in the right operand.
EXPR_MOD:	call	SCALAR_OPERANDS	;@063C8
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@063CB
	call	CHECK_RANGE_32	;@063CF
	mov	es, word ptr ds:[LEFT_OPERAND]	;@063D2
	call	CHECK_RANGE_32	;@063D6
	mov	ax, word ptr es:[OPND_VALUE]	;@063D9
	mov	dx, word ptr es:[OPND_VALUE_HIGH]	;@063DD
	mov	bh, byte ptr es:[OPND_VALUE_TOP]	;@063E2
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@063E7
	mov	cx, word ptr es:[OPND_VALUE]	;@063EB
	mov	di, word ptr es:[OPND_VALUE_HIGH]	;@063F0
	mov	bl, byte ptr es:[OPND_VALUE_TOP]	;@063F5
	call	SIGNED_MOD	;@063FA
; SET_RIGHT_VALUE: the right operand's value := the 5-byte number at BX.
SET_RIGHT_VALUE:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@063FD
	mov	ax, word ptr [bx]	;@06401
	mov	word ptr es:[OPND_VALUE], ax	;@06403
	mov	ax, word ptr [bx+2]	;@06407
	mov	word ptr es:[OPND_VALUE_HIGH], ax	;@0640A
	mov	al, byte ptr [bx+4]	;@0640E
	mov	byte ptr es:[OPND_VALUE_TOP], al	;@06411
	call	CHECK_VALUE_SIGN	;@06415
	jmp	INHERIT_TYPE_JUMP	;@06418
; EXPR_SHR: SHR: the left operand shifted right by the right one; a negative count shifts left
; instead.
EXPR_SHR:	call	SCALAR_OPERANDS	;@0641B
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0641E
	test	byte ptr es:[OPND_VALUE_TOP], 1	;@06422
	je	SHIFT_RIGHT	;@06428
	xor	ax, ax	;@0642A
	not	word ptr es:[OPND_VALUE]	;@0642C
	not	word ptr es:[OPND_VALUE_HIGH]	;@06431
	add	word ptr es:[OPND_VALUE], 1	;@06436
	adc	word ptr es:[OPND_VALUE_HIGH], ax	;@0643C
	adc	byte ptr es:[OPND_VALUE_TOP], al	;@06441
	jmp	SHIFT_LEFT	;@06446
; SHIFT_RIGHT: the left operand's value shifted right by the right operand's count (a count of 32 or
; more
; gives its sign fill), stored in the right operand.
SHIFT_RIGHT:	cmp	word ptr es:[OPND_VALUE_HIGH], 0	;@06449
	jne	@@2	;@0644F
	mov	cx, word ptr es:[OPND_VALUE]	;@06451
	cmp	cx, 20h	;@06456
	jae	@@2	;@06459
	mov	es, word ptr ds:[LEFT_OPERAND]	;@0645B
	mov	ax, word ptr es:[OPND_VALUE]	;@0645F
	mov	bx, word ptr es:[OPND_VALUE_HIGH]	;@06463
@@1:	jcxz	@@3	;@06468
	mov	dh, byte ptr es:[OPND_VALUE_TOP]	;@0646A
	shr	dh, 1	;@0646F
	rcr	bx, 1	;@06471
	rcr	ax, 1	;@06473
	dec	cx	;@06475
	jmp	@@1	;@06476
@@2:	mov	es, word ptr ds:[LEFT_OPERAND]	;@06478
	mov	al, byte ptr es:[OPND_VALUE_TOP]	;@0647C
	mov	ah, al	;@06480
	mov	bx, ax	;@06482
@@3:	mov	cl, byte ptr es:[OPND_VALUE_TOP]	;@06484
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@06489
	mov	word ptr es:[OPND_VALUE], ax	;@0648D
	mov	word ptr es:[OPND_VALUE_HIGH], bx	;@06491
	mov	byte ptr es:[OPND_VALUE_TOP], cl	;@06496
	jmp	INHERIT_TYPE_JUMP	;@0649B
; EXPR_SHL, EXPR_SHR: shift the left operand by the right one, the result in the right operand (a
; negative count, bit 0 of OPND_VALUE_TOP, is negated and shifts the other way; SHIFT_LEFT and
; SHIFT_RIGHT do the work). SHIFT_RIGHT gives the sign fill for a count past 31. SHIFT_LEFT shifts
; the low 32 bits, 0 for a count past 31; without Ideal mode or .386 (MODE_FLAGS 1008h) its
; result's high word is the left operand's own, unshifted; then unless MODE_FLAGS bit 2000h is set
; its top byte is cleared, and without .386 its high word too.
EXPR_SHL:	call	SCALAR_OPERANDS	;@0649E
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@064A1
	test	byte ptr es:[OPND_VALUE_TOP], 1	;@064A5
	je	SHIFT_LEFT	;@064AB
	xor	ax, ax	;@064AD
	not	word ptr es:[OPND_VALUE]	;@064AF
	not	word ptr es:[OPND_VALUE_HIGH]	;@064B4
	add	word ptr es:[OPND_VALUE], 1	;@064B9
	adc	word ptr es:[OPND_VALUE_HIGH], ax	;@064BF
	adc	byte ptr es:[OPND_VALUE_TOP], al	;@064C4
	jmp	SHIFT_RIGHT	;@064C9
SHIFT_LEFT:	cmp	word ptr es:[OPND_VALUE_HIGH], 0	;@064CC
	jne	@@2	;@064D2
	mov	cx, word ptr es:[OPND_VALUE]	;@064D4
	cmp	cx, 20h	;@064D9
	jae	@@2	;@064DC
	mov	es, word ptr ds:[LEFT_OPERAND]	;@064DE
	mov	ax, word ptr es:[OPND_VALUE]	;@064E2
	mov	bx, word ptr es:[OPND_VALUE_HIGH]	;@064E6
@@1:	jcxz	@@3	;@064EB
	shl	ax, 1	;@064ED
	rcl	bx, 1	;@064EF
	dec	cx	;@064F1
	jmp	@@1	;@064F2
@@2:	mov	es, word ptr ds:[LEFT_OPERAND]	;@064F4
	xor	ax, ax	;@064F8
	mov	bx, ax	;@064FA
	mov	byte ptr es:[OPND_VALUE_TOP], al	;@064FC
@@3:	test	word ptr ds:[MODE_FLAGS], 1008h	;@06500
	jne	@@4	;@06506
	mov	bx, word ptr es:[OPND_VALUE_HIGH]	;@06508
@@4:	mov	cl, byte ptr es:[OPND_VALUE_TOP]	;@0650D
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@06512
	mov	word ptr es:[OPND_VALUE], ax	;@06516
	test	word ptr ds:[MODE_FLAGS], 2000h	;@0651A
	jne	@@5	;@06520
	xor	cl, cl	;@06522
	test	word ptr ds:[MODE_FLAGS], 8	;@06524
	jne	@@5	;@0652A
	xor	bx, bx	;@0652C
@@5:	mov	word ptr es:[OPND_VALUE_HIGH], bx	;@0652E
	mov	byte ptr es:[OPND_VALUE_TOP], cl	;@06533
	jmp	INHERIT_TYPE_JUMP	;@06538
; NEGATE_OPERAND: unary minus applied to the operand.
NEGATE_OPERAND:	mov	word ptr ds:[LEFT_OPERAND], es	;@0653B
	call	NEED_SCALAR	;@0653F
	test	word ptr ds:[MODE_FLAGS], 1000h	;@06542
	je	@@1	;@06548
	call	NEED_ABSOLUTE	;@0654A
	mov	byte ptr es:[OPND_SIZE], 0	;@0654D
@@1:	test	byte ptr es:[OPND_FLAGS], 1	;@06553
	je	@@2	;@06559
	xor	byte ptr es:[OPND_FLAGS], 2	;@0655B
	jmp	LEFT_OPERAND_OK	;@06561
@@2:	not	word ptr es:[OPND_VALUE]	;@06564
	not	word ptr es:[OPND_VALUE_HIGH]	;@06569
	add	word ptr es:[OPND_VALUE], 1	;@0656E
	adc	word ptr es:[OPND_VALUE_HIGH], 0	;@06574
	not	byte ptr es:[OPND_VALUE_TOP]	;@0657A
	call	CHECK_VALUE_SIGN	;@0657F
	jmp	LEFT_OPERAND_OK	;@06582
; HIGH_OPERAND, HIGH_BODY, LOW_OPERAND, LOW_BODY: HIGH and LOW: the operand made a byte of its
; value (a relocatable one gets a high or low byte fixup).
HIGH_OPERAND:	call	OPERAND_VALUE_FORM	;@06585
HIGH_BODY:	call	SCALAR_LEFT_CHECK	;@06588
	test	byte ptr es:[OPND_FLAGS], 4	;@0658B
	je	@@2	;@06591
	mov	ax, word ptr es:[OPND_VALUE]	;@06593
	or	al, byte ptr es:[OPND_VALUE_TOP]	;@06597
	or	ax, word ptr es:[OPND_VALUE_HIGH]	;@0659C
	je	@@1	;@065A1
	mov	cx, 23h	;@065A3
	call	VALUE_ERROR	;@065A6
@@1:	add	byte ptr es:[OPND_RELOC], 5	;@065A9
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@065AF
	je	@@2	;@065B4
	test	word ptr ds:[WARNING_FLAGS], 4000h	;@065B6
	je	@@2	;@065BC
	mov	cx, 807Fh	;@065BE
	call	ERROR_REPORT_IF	;@065C1
@@2:	mov	al, byte ptr es:[OPND_VALUE+1]	;@065C4
	xor	ah, ah	;@065C8
	mov	word ptr es:[OPND_VALUE], ax	;@065CA
	xor	ax, ax	;@065CE
	mov	word ptr es:[OPND_VALUE_HIGH], ax	;@065D0
	mov	byte ptr es:[OPND_VALUE_TOP], ah	;@065D4
	jmp	LEFT_OPERAND_OK	;@065D9
LOW_OPERAND:	call	OPERAND_VALUE_FORM	;@065DC
LOW_BODY:	call	SCALAR_LEFT_CHECK	;@065DF
	test	byte ptr es:[OPND_FLAGS], 4	;@065E2
	je	@@1	;@065E8
	add	byte ptr es:[OPND_RELOC], 4	;@065EA
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@065F0
	je	@@1	;@065F5
	test	word ptr ds:[WARNING_FLAGS], 4000h	;@065F7
	je	@@1	;@065FD
	mov	cx, 807Fh	;@065FF
	call	ERROR_REPORT_IF	;@06602
@@1:	xor	ax, ax	;@06605
	mov	byte ptr es:[OPND_VALUE+1], al	;@06607
	mov	word ptr es:[OPND_VALUE_HIGH], ax	;@0660B
	mov	byte ptr es:[OPND_VALUE_TOP], al	;@0660F
	jmp	LEFT_OPERAND_OK	;@06613
; EVAL_OFFSET, EVAL_SEG, EVAL_SIZE, EVAL_LENGTH: the values of OFFSET, SEG, SIZE and LENGTH.
EVAL_OFFSET:	call	POINTER_LEFT	;@06616
	call	OFFSET_BODY	;@06619
	jmp	LEFT_OPERAND_OK	;@0661C
; OFFSET_OPERAND: the unary OFFSET: OPND_STATE bit 4 set, OFFSET itself applied later by
; OPERAND_RESOLVE; in a trial parse, unless MODE_FLAGS bit 2000h is set, the trial is given up at
; once (carry, SP from TRIAL_PARSE_SP); else AL = 0.
OFFSET_OPERAND:	or	byte ptr es:[OPND_STATE], 10h	;@0661F
	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0	;@06625
	je	@@1	;@0662A
	test	word ptr ds:[MODE_FLAGS], 2000h	;@0662C
	jne	@@1	;@06632
	stc	;@06634
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]	;@06635
	ret	;@06639
@@1:	xor	al, al	;@0663A
	ret	;@0663C
; OPERAND_VALUE_FORM: an operand turned into its value form. One with a type kind (OPND_SIZE bit
; 7) has its kind and type moved to the PTR type (OPND_PTR_SIZE, OPND_PTR_TYPE, OPND_STATE bit 6)
; and cleared, then goes on to OFFSET_BODY; otherwise a segment value (address kind 4) gets the
; frame of its segment (SEGMENT_FRAME) and address kind 1.
OPERAND_VALUE_FORM:	test	byte ptr es:[OPND_SIZE], 80h	;@0663D
	jne	@@2	;@06643
	mov	al, byte ptr es:[OPND_RELOC]	;@06645
	and	al, 7	;@06649
	cmp	al, 4	;@0664B
	jne	@@1	;@0664D
	mov	ax, word ptr es:[OPND_FRAME]	;@0664F
	push	es	;@06653
	mov	es, ax	;@06654
	call	SEGMENT_FRAME	;@06656
	pop	es	;@06659
	mov	word ptr es:[OPND_FRAME], cx	;@0665A
	and	byte ptr es:[OPND_RELOC], 0F8h	;@0665F
	or	byte ptr es:[OPND_RELOC], 1	;@06665
@@1:	ret	;@0666B
@@2:	mov	al, byte ptr es:[OPND_SIZE]	;@0666C
	mov	cx, word ptr es:[OPND_TYPE]	;@06670
	mov	byte ptr es:[OPND_PTR_SIZE], al	;@06675
	mov	word ptr es:[OPND_PTR_TYPE], cx	;@06679
	or	byte ptr es:[OPND_STATE], 40h	;@0667E
	mov	byte ptr es:[OPND_SIZE], 0	;@06684
	mov	word ptr es:[OPND_TYPE], 0	;@0668A
; OFFSET_BODY: OFFSET's operand: its segment association dropped (OPND_STATE bit 5 cleared;
; OPND_ASSUME_SEGMENT, OPND_ASSUME_REG, OPND_ASSUME_FRAME, OPND_OVERRIDE and OPND_FIELD_16
; zeroed), its value, kind and type kept; AX = 0. The tests of AL for 2 and 3 come after "xor ax,
; ax", so the address-kind changes they guard never run.
OFFSET_BODY:	and	byte ptr es:[OPND_STATE], 0DFh	;@06691
	xor	ax, ax	;@06697
	mov	word ptr es:[OPND_ASSUME_SEGMENT], ax	;@06699
	mov	word ptr es:[OPND_ASSUME_REG], ax	;@0669D
	mov	word ptr es:[OPND_ASSUME_FRAME], ax	;@066A1
	test	byte ptr es:[OPND_FLAGS], 4	;@066A5
	je	@@2	;@066AB
	cmp	al, 2	;@066AD
	jne	@@1	;@066AF
	and	byte ptr es:[OPND_FLAGS], 0FBh	;@066B1
	xor	ax, ax	;@066B7
	mov	byte ptr es:[OPND_RELOC], al	;@066B9
	mov	word ptr es:[OPND_FRAME], ax	;@066BD
	mov	word ptr es:[OPND_SEGMENT], ax	;@066C1
	jmp	short @@2	;@066C5
@@1:	cmp	al, 3	;@066C7
	jne	@@2	;@066C9
	sub	byte ptr es:[OPND_RELOC], 2	;@066CB
	call	OPERAND_FRAME	;@066D1
@@2:	xor	ax, ax	;@066D4
	mov	word ptr es:[OPND_OVERRIDE], ax	;@066D6
	mov	word ptr es:[OPND_FIELD_16], ax	;@066DA
	ret	;@066DE
; SEG_OPERAND: SEG applied (a segment value already is one).
SEG_OPERAND:	test	byte ptr es:[OPND_FLAGS], 4	;@066DF
	je	EVAL_SEG	;@066E5
	mov	al, byte ptr es:[OPND_RELOC]	;@066E7
	and	al, 7	;@066EB
	cmp	al, 4	;@066ED
	jne	EVAL_SEG	;@066EF
	ret	;@066F1
; EVAL_SEG: SEG's value: the operand's value becomes its segment word (OPND_FIELD_16,
; sign-extended), and a relocatable operand gets address kind 4 (a segment value) and stays
; relocatable; the override, the segment word, the register flags, base and index, the assumes and
; the PTR type are cleared, OPND_SCALE set to 1 and the address size (OPND_STATE bits 0-1) to
; 16-bit.
EVAL_SEG:	call	POINTER_LEFT	;@066F2
	test	byte ptr es:[OPND_FLAGS], 4	;@066F5
	je	@@1	;@066FB
	and	byte ptr es:[OPND_RELOC], 0F8h	;@066FD
	or	byte ptr es:[OPND_RELOC], 4	;@06703
@@1:	mov	ax, word ptr es:[OPND_FIELD_16]	;@06709
	cwd	;@0670D
	mov	word ptr es:[OPND_VALUE], ax	;@0670E
	mov	word ptr es:[OPND_VALUE_HIGH], dx	;@06712
	mov	byte ptr es:[OPND_VALUE_TOP], dl	;@06717
	xor	ax, ax	;@0671C
	mov	word ptr es:[OPND_OVERRIDE], ax	;@0671E
	mov	word ptr es:[OPND_FIELD_16], ax	;@06722
	and	byte ptr es:[OPND_FLAGS], 8Fh	;@06726
	and	byte ptr es:[OPND_STATE], 9Ch	;@0672C
	or	byte ptr es:[OPND_STATE], 1	;@06732
	mov	word ptr es:[OPND_ASSUME_SEGMENT], ax	;@06738
	mov	word ptr es:[OPND_ASSUME_REG], ax	;@0673C
	mov	word ptr es:[OPND_ASSUME_FRAME], ax	;@06740
	mov	word ptr es:[OPND_BASE], ax	;@06744
	mov	word ptr es:[OPND_INDEX], ax	;@06748
	mov	word ptr es:[OPND_SCALE], 1	;@0674C
	mov	byte ptr es:[OPND_PTR_SIZE], al	;@06753
	mov	word ptr es:[OPND_PTR_TYPE], ax	;@06757
	jmp	LEFT_OPERAND_OK	;@0675B
; EVAL_SIZE: SIZE: a new operand for the symbol AX (its use noted for the cross-reference), its
; value
; from SIZE_OF_SYMBOL.
EVAL_SIZE:	mov	bx, ax	;@0675E
	call	NEW_OPERAND	;@06760
	call	XREF_NOTE_USE	;@06763
	push	es	;@06766
	mov	es, bx	;@06767
; SIZE_OF_SYMBOL: SIZE's value for the symbol (undefined noted).
SIZE_OF_SYMBOL:	push	bx	;@06769
	call	SYMBOL_SIZE	;@0676A
	pop	bx	;@0676D
	pop	es	;@0676E
	je	@@2	;@0676F
	mov	word ptr es:[OPND_VALUE], ax	;@06771
	mov	word ptr es:[OPND_VALUE_HIGH], dx	;@06775
@@1:	xor	al, al	;@0677A
	ret	;@0677C
@@2:	mov	word ptr es:[OPND_SYMBOL], bx	;@0677D
	call	NOTE_UNDEFINED	;@06782
	jmp	@@1	;@06785
; EVAL_LENGTH: LENGTH: a new operand holding the symbol AX's length (SYMBOL_LENGTH); an undefined
; symbol is
; noted and gives 1.
EVAL_LENGTH:	mov	bx, ax	;@06787
	call	NEW_OPERAND	;@06789
	call	XREF_NOTE_USE	;@0678C
	push	es	;@0678F
	mov	es, bx	;@06790
	push	bx	;@06792
	call	SYMBOL_LENGTH	;@06793
	pop	bx	;@06796
	pop	es	;@06797
	je	@@2	;@06798
@@1:	mov	word ptr es:[OPND_VALUE], ax	;@0679A
	mov	word ptr es:[OPND_VALUE_HIGH], dx	;@0679E
	xor	al, al	;@067A3
	ret	;@067A5
@@2:	mov	word ptr es:[OPND_SYMBOL], bx	;@067A6
	call	NOTE_UNDEFINED	;@067AB
	mov	ax, 1	;@067AE
	xor	dx, dx	;@067B1
	jmp	@@1	;@067B3
; EVAL_MASK, EVAL_WIDTH: the value of MASK or WIDTH of the record or field symbol that follows.
EVAL_MASK:	mov	bx, ax	;@067B5
	call	NEW_OPERAND	;@067B7
	call	XREF_NOTE_USE	;@067BA
	push	es	;@067BD
	mov	es, bx	;@067BE
	push	bx	;@067C0
	call	SYMBOL_MASK	;@067C1
	pop	bx	;@067C4
	pop	es	;@067C5
	je	@@2	;@067C6
@@1:	mov	word ptr es:[OPND_VALUE], ax	;@067C8
	mov	word ptr es:[OPND_VALUE_HIGH], dx	;@067CC
	xor	al, al	;@067D1
	ret	;@067D3
@@2:	mov	word ptr es:[OPND_SYMBOL], bx	;@067D4
	call	NOTE_UNDEFINED	;@067D9
	xor	ax, ax	;@067DC
	mov	dx, ax	;@067DE
	jmp	@@1	;@067E0
EVAL_WIDTH:	mov	bx, ax	;@067E2
	call	NEW_OPERAND	;@067E4
	call	XREF_NOTE_USE	;@067E7
	push	es	;@067EA
	mov	es, bx	;@067EB
	push	bx	;@067ED
	call	SYMBOL_WIDTH	;@067EE
	pop	bx	;@067F1
	pop	es	;@067F2
	je	@@2	;@067F3
@@1:	mov	word ptr es:[OPND_VALUE], ax	;@067F5
	mov	word ptr es:[OPND_VALUE_HIGH], dx	;@067F9
	xor	al, al	;@067FE
	ret	;@06800
@@2:	mov	word ptr es:[OPND_SYMBOL], bx	;@06801
	call	NOTE_UNDEFINED	;@06806
	xor	ax, ax	;@06809
	mov	dx, ax	;@0680B
	jmp	@@1	;@0680D
; THIS_TYPE: THIS type: the type operand ES must be an absolute number (NEED_SCALAR,
; NEED_ABSOLUTE); its value becomes a size code (SIZE_FROM_TYPE) with 80h set, its type and value
; are cleared, and TERM_LOCATION makes it the current location with that size (size 0 inside a
; structure, CURRENT_STRUCTURE).
THIS_TYPE:	call	NEED_SCALAR	;@0680F
	call	NEED_ABSOLUTE	;@06812
	mov	ax, word ptr es:[OPND_VALUE]	;@06815
	call	SIZE_FROM_TYPE	;@06819
	or	al, 80h	;@0681C
	mov	byte ptr es:[OPND_SIZE], al	;@0681E
	xor	ax, ax	;@06822
	mov	word ptr es:[OPND_TYPE], ax	;@06824
	mov	word ptr es:[OPND_VALUE], ax	;@06828
	mov	word ptr es:[OPND_VALUE_HIGH], ax	;@0682C
	mov	byte ptr es:[OPND_VALUE_TOP], al	;@06830
	jmp	short TERM_LOCATION	;@06834
; TERM_DOLLAR, TERM_LOCATION: the term $: an operand of the current location.
TERM_DOLLAR:	call	NEW_OPERAND	;@06836
	mov	byte ptr es:[OPND_SIZE], 88h	;@06839
TERM_LOCATION:	push	es	;@0683F
	call	DOLLAR_LOCATION	;@06840
	pop	es	;@06843
	mov	word ptr es:[OPND_VALUE], ax	;@06844
	mov	word ptr es:[OPND_VALUE_HIGH], dx	;@06848
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0684D
	je	@@2	;@06852
@@1:	mov	byte ptr es:[OPND_SIZE], 0	;@06854
	jmp	short @@4	;@0685A
@@2:	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@0685C
	jcxz	@@1	;@06860
	mov	byte ptr es:[OPND_RELOC], 3	;@06862
	mov	byte ptr es:[OPND_FLAGS], 4	;@06868
	push	es	;@0686E
	mov	es, cx	;@0686F
	call	SEGMENT_FRAME	;@06871
	pop	es	;@06874
	mov	word ptr es:[OPND_SEGMENT], ax	;@06875
	mov	word ptr es:[OPND_FRAME], cx	;@06879
	call	SEGMENT_USE32_FLAG	;@0687E
	mov	dl, 1	;@06881
	je	@@3	;@06883
	mov	dl, 2	;@06885
@@3:	or	byte ptr es:[OPND_STATE], dl	;@06887
	cmp	ax, cx	;@0688C
	jne	@@4	;@0688E
	mov	ax, cx	;@06890
	call	IS_ADDRESS_SYMBOL	;@06892
	jne	@@4	;@06895
	sub	byte ptr es:[OPND_RELOC], 1	;@06897
@@4:	xor	al, al	;@0689D
	ret	;@0689F
; OPERAND_POOL_BLOCK, OPERAND_ALLOC: a new block of operands, and one operand (14h words) cleared.
OPERAND_POOL_BLOCK:	mov	ax, 61h	;@068A0
	mov	cx, ax	;@068A3
	call	far ptr ALLOC_BLOCK	;@068A5
	mov	es, ax	;@068AA
	mov	word ptr es:[OPOOL_PARAS], cx	;@068AC
	dec	cx	;@068B1
	mov	word ptr ds:[OPERAND_POOL_LEFT], cx	;@068B2
	mov	cx, word ptr ds:[OPERAND_BLOCK_LIST]	;@068B6
	mov	word ptr es:[OPOOL_NEXT], cx	;@068BA
	mov	word ptr ds:[OPERAND_BLOCK_LIST], ax	;@068BF
	inc	ax	;@068C2
	mov	word ptr ds:[OPERAND_POOL_NEXT], ax	;@068C3
	jmp	short OPERAND_ALLOC	;@068C6
; TERM_SYMBOL: the term that is the symbol AX: a new operand, then its value by the symbol's kind.
TERM_SYMBOL:	mov	bx, ax	;@068C8
	cmp	word ptr ds:[OPERAND_POOL_LEFT], 0	;@068CA
	je	OPERAND_POOL_BLOCK	;@068CF
OPERAND_ALLOC:	mov	es, word ptr ds:[OPERAND_POOL_NEXT]	;@068D1
	mov	ax, 3	;@068D5
	add	word ptr ds:[OPERAND_POOL_NEXT], ax	;@068D8
	sub	word ptr ds:[OPERAND_POOL_LEFT], ax	;@068DC
	xor	ax, ax	;@068E0
	mov	di, ax	;@068E2
	mov	cx, 14h	;@068E4
	rep stosw	;@068E7
	mov	byte ptr es:[OPND_SCALE], 1	;@068E9
; TERM_REGISTER: a register symbol as an operand (kind 40h; byte, word or segment register).
TERM_REGISTER:	mov	ax, bx	;@068EF
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@068F1
	jb	TERM_KIND_AGAIN	;@068F5
	cmp	ax, 58h	;@068F7
	jae	TERM_KIND_AGAIN	;@068FA
	mov	byte ptr es:[OPND_FLAGS], 40h	;@068FC
	mov	word ptr es:[OPND_BASE], bx	;@06902
	cmp	ax, 3Ch	;@06907
	jb	TERM_DWORD_REG	;@0690A
	cmp	ax, 54h	;@0690C
	jae	TERM_REG_386	;@0690F
; TERM_WORD_REG, TERM_DWORD_REG, TERM_REG_386, TERM_NOT_REG, TERM_BYTE_REG, TERM_KIND_AGAIN,
; TERM_KIND_AGAIN_2: TERM_REGISTER's cases: a word register (size 2, OPND_STATE bit 0; FS and GS
; only under .386), a 32-bit one under .386 (3, OPND_STATE bit 1), a byte one (1), or a name that
; is no register here: TERM_KIND_AGAIN then takes the symbol DX by its kind (SYMBOL_KIND): a label
; or variable (kind bit 20h) becomes an address operand (size code from OPERAND_TYPE_KIND,
; OPND_TYPE its type, OPND_RELOC 3, and for a far one (size 89h) also OPND_RELOC bit 4 with the
; label in OPND_STRUC; its location, segment and frame from LABEL_LOCATION, and for a code label
; (types 7 to 9) in MASM mode its CS assumption in OPND_ASSUME_SEGMENT and OPND_ASSUME_FRAME with
; OPND_STATE bit 5); any other kind goes to TERM_BY_KIND.
TERM_WORD_REG:	mov	byte ptr es:[OPND_SIZE], 2	;@06911
	or	byte ptr es:[OPND_STATE], 1	;@06917
	xor	al, al	;@0691D
	ret	;@0691F
TERM_DWORD_REG:	cmp	ax, 10h	;@06920
	jb	TERM_BYTE_REG	;@06923
	test	word ptr ds:[MODE_FLAGS], 8	;@06925
	je	TERM_NOT_REG	;@0692B
	mov	byte ptr es:[OPND_SIZE], 3	;@0692D
	or	byte ptr es:[OPND_STATE], 2	;@06933
	xor	al, al	;@06939
	ret	;@0693B
TERM_REG_386:	test	word ptr ds:[MODE_FLAGS], 8	;@0693C
	jne	TERM_WORD_REG	;@06942
TERM_NOT_REG:	xor	ax, ax	;@06944
	mov	byte ptr es:[OPND_FLAGS], al	;@06946
	mov	word ptr es:[OPND_BASE], ax	;@0694A
	jmp	short TERM_KIND_AGAIN	;@0694E
TERM_BYTE_REG:	mov	byte ptr es:[OPND_SIZE], 1	;@06950
	xor	al, al	;@06956
	ret	;@06958
; TERM_BY_KIND: the term's value by the symbol's kind (the table at 1D2Ch).
TERM_BY_KIND:	mov	cx, bx	;@06959
	mov	bx, dx	;@0695B
	mov	dh, al	;@0695D
	and	ax, 1Fh	;@0695F
	shl	ax, 1	;@06962
	mov	di, ax	;@06964
	jmp	word ptr [di+TERM_KIND_HANDLERS]	;@06966
TERM_KIND_AGAIN:	mov	ax, dx	;@0696A
TERM_KIND_AGAIN_2:	push	es	;@0696C
	call	SYMBOL_KIND	;@0696D
	pop	es	;@06970
	test	al, 20h	;@06971
	je	TERM_BY_KIND	;@06973
	mov	bx, dx	;@06975
	and	al, 0Fh	;@06977
	sub	al, 80h	;@06979
	call	OPERAND_TYPE_KIND	;@0697B
	mov	byte ptr es:[OPND_SIZE], al	;@0697E
	mov	word ptr es:[OPND_TYPE], di	;@06982
	mov	byte ptr es:[OPND_RELOC], 3	;@06987
	mov	byte ptr es:[OPND_FLAGS], 4	;@0698D
	cmp	al, 89h	;@06993
	jne	@@1	;@06995
	or	byte ptr es:[OPND_RELOC], 10h	;@06997
	mov	word ptr es:[OPND_STRUC], bx	;@0699D
@@1:	call	XREF_NOTE_USE	;@069A2
	push	si	;@069A5
	push	es	;@069A6
	mov	es, bx	;@069A7
	call	LABEL_LOCATION	;@069A9
	pop	es	;@069AC
	mov	word ptr es:[OPND_VALUE], ax	;@069AD
	mov	word ptr es:[OPND_VALUE_HIGH], dx	;@069B1
	mov	word ptr es:[OPND_SEGMENT], si	;@069B6
	mov	word ptr es:[OPND_FRAME], di	;@069BB
	jb	@@2	;@069C0
	mov	byte ptr es:[OPND_STATE], 20h	;@069C2
	mov	word ptr es:[OPND_ASSUME_SEGMENT], cx	;@069C8
	mov	word ptr es:[OPND_ASSUME_FRAME], bp	;@069CD
@@2:	or	byte ptr es:[OPND_STATE], bl	;@069D2
	mov	ax, si	;@069D7
	pop	si	;@069D9
	cmp	ax, di	;@069DA
	jne	@@3	;@069DC
	and	ax, ax	;@069DE
	je	@@3	;@069E0
	call	IS_ADDRESS_SYMBOL	;@069E2
	jne	@@3	;@069E5
	sub	byte ptr es:[OPND_RELOC], 1	;@069E7
@@3:	xor	al, al	;@069ED
	ret	;@069EF
; TERM_NEAR_LABEL: a label as a term: an address operand of its location DX:AX, segment SI and frame
; DI;
; a label not yet defined here goes to TERM_UNDEFINED_ADDRESS.
TERM_NEAR_LABEL:	call	XREF_NOTE_USE	;@069F0
	push	si	;@069F3
	push	bx	;@069F4
	push	es	;@069F5
	mov	es, bx	;@069F6
	call	LABEL_DEFINED_HERE	;@069F8
	pop	es	;@069FB
	je	@@1	;@069FC
	pop	bx	;@069FE
	pop	si	;@069FF
	mov	word ptr es:[OPND_SYMBOL], bx	;@06A00
	jmp	TERM_UNDEFINED_ADDRESS	;@06A05
@@1:	mov	byte ptr es:[OPND_SIZE], 88h	;@06A08
	mov	byte ptr es:[OPND_RELOC], 3	;@06A0E
	mov	byte ptr es:[OPND_FLAGS], 4	;@06A14
	mov	word ptr es:[OPND_VALUE], ax	;@06A1A
	mov	word ptr es:[OPND_VALUE_HIGH], dx	;@06A1E
	mov	word ptr es:[OPND_SEGMENT], si	;@06A23
	mov	word ptr es:[OPND_FRAME], di	;@06A28
	or	bl, 20h	;@06A2D
	mov	byte ptr es:[OPND_STATE], bl	;@06A30
	mov	word ptr es:[OPND_ASSUME_SEGMENT], cx	;@06A35
	mov	word ptr es:[OPND_ASSUME_FRAME], bp	;@06A3A
	mov	ax, si	;@06A3F
	pop	bx	;@06A41
	pop	si	;@06A42
	cmp	ax, di	;@06A43
	jne	@@2	;@06A45
	and	ax, ax	;@06A47
	je	@@2	;@06A49
	call	IS_ADDRESS_SYMBOL	;@06A4B
	jne	@@2	;@06A4E
	sub	byte ptr es:[OPND_RELOC], 1	;@06A50
@@2:	xor	al, al	;@06A56
	ret	;@06A58
; TERM_REGISTER_KIND: TERM_BY_KIND for kinds 1, 2, 7 and 0Eh: a type keyword (BYTE, WORD, ...
; NEAR, FAR, from FIRST_TYPE_SYMBOL) gives its value from the table at 1CB8h (1, 2, 4, 8, 6, 6,
; 10, 0FFFFh, 0FFFEh); any other text macro, macro, register name or alias is "Can't use macro
; name in expression".
TERM_REGISTER_KIND:	mov	ax, cx	;@06A59
	sub	ax, word ptr ds:[FIRST_TYPE_SYMBOL]	;@06A5B
	jb	@@1	;@06A5F
	cmp	ax, 14h	;@06A61
	jae	@@1	;@06A64
	mov	bx, ax	;@06A66
	mov	ax, word ptr [bx+TYPE_NAME_VALUES]	;@06A68
	mov	word ptr es:[OPND_VALUE], ax	;@06A6C
	xor	al, al	;@06A70
	ret	;@06A72
@@1:	call	XREF_NOTE_USE	;@06A73
	mov	di, bx	;@06A76
	mov	cx, 104Eh	;@06A78
	call	ERROR_REPORT_IF	;@06A7B
	xor	al, al	;@06A7E
	ret	;@06A80
; TERM_UNDEFINED: a symbol not yet defined (kind 0) as a term: with a model (MODEL_AND_LANGUAGE
; bit 0) PROC, DATAPTR and CODEPTR give their distance or size by the model (0FFFFh/0FFFEh, 2/4);
; a type keyword its value from the table at 1CB8h; @F and @B (MODE_FLAGS 6000h clear) the next or
; last numbered @@ label, taken again as a term; anything else is a forward reference
; (OPND_SYMBOL): an address of its type and segment when GLOBAL declared it with a type
; (TERM_UNDEFINED_ADDRESS), else a value (TERM_UNDEFINED_VALUE).
TERM_UNDEFINED:	mov	ax, cx	;@06A81
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@06A83
	je	@@1	;@06A88
	cmp	ax, word ptr ds:[KW_PROC]	; "PROC"	;@06A8A
	je	@@3	;@06A8E
	cmp	ax, word ptr ds:[KW_DATAPTR]	; "DATAPTR"	;@06A90
	je	@@4	;@06A94
	cmp	ax, word ptr ds:[KW_CODEPTR]	; "CODEPTR"	;@06A96
	je	@@5	;@06A9A
@@1:	sub	ax, word ptr ds:[FIRST_TYPE_SYMBOL]	;@06A9C
	jb	@@6	;@06AA0
	cmp	ax, 14h	;@06AA2
	jae	@@6	;@06AA5
	mov	bx, ax	;@06AA7
	mov	ax, word ptr [bx+TYPE_NAME_VALUES]	;@06AA9
@@2:	mov	word ptr es:[OPND_VALUE], ax	;@06AAD
	xor	al, al	;@06AB1
	ret	;@06AB3
@@3:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 2	;@06AB4
	mov	ax, 0FFFFh	;@06AB9
	je	@@2	;@06ABC
	mov	ax, 0FFFEh	;@06ABE
	jmp	@@2	;@06AC1
@@4:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 8	;@06AC3
	mov	ax, 2	;@06AC8
	je	@@2	;@06ACB
	mov	ax, 4	;@06ACD
	jmp	@@2	;@06AD0
@@5:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 2	;@06AD2
	mov	ax, 2	;@06AD7
	je	@@2	;@06ADA
	mov	ax, 4	;@06ADC
	jmp	@@2	;@06ADF
@@6:	test	word ptr ds:[MODE_FLAGS], 6000h	;@06AE1
	jne	@@7	;@06AE7
	cmp	cx, word ptr ds:[SYM_AT_F]	; "@F"	;@06AE9
	je	@@10	;@06AED
	cmp	cx, word ptr ds:[SYM_AT_B]	; "@B"	;@06AEF
	je	@@11	;@06AF3
@@7:	call	XREF_NOTE_USE	;@06AF5
	mov	word ptr es:[OPND_SYMBOL], bx	;@06AF8
	test	word ptr ds:[MODE_FLAGS], 1000h	;@06AFD
	jne	@@8	;@06B03
	cmp	bx, word ptr ds:[KW_DOT]	; "."	;@06B05
	jne	@@8	;@06B09
	or	byte ptr ds:[LINE_STATUS_FLAGS], 2	;@06B0B
@@8:	push	es	;@06B10
	mov	es, bx	;@06B11
	call	GLOBAL_TYPE	;@06B13
	pop	es	;@06B16
	test	bl, 20h	;@06B17
	je	TERM_UNDEFINED_VALUE	;@06B1A
	sub	bl, 0A0h	;@06B1C
	push	ax	;@06B1F
	push	bx	;@06B20
	push	cx	;@06B21
	call	TERM_UNDEFINED_ADDRESS	;@06B22
	pop	cx	;@06B25
	pop	bx	;@06B26
	mov	byte ptr es:[OPND_SIZE], bl	;@06B27
	mov	byte ptr es:[OPND_STATE], bh	;@06B2C
	jcxz	@@9	;@06B31
	mov	word ptr es:[OPND_SEGMENT], cx	;@06B33
	mov	word ptr es:[OPND_FRAME], cx	;@06B38
	mov	byte ptr es:[OPND_RELOC], 3	;@06B3D
	mov	byte ptr es:[OPND_FLAGS], 4	;@06B43
@@9:	pop	word ptr es:[OPND_TYPE]	;@06B49
	ret	;@06B4E
@@10:	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]	;@06B4F
	jmp	short @@12	;@06B52
@@11:	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]	;@06B54
	and	ax, ax	;@06B57
	je	@@13	;@06B59
	dec	ax	;@06B5B
@@12:	push	si	;@06B5C
	push	es	;@06B5D
	call	MAKE_NUMBERED_NAME	;@06B5E
	pop	es	;@06B61
	pop	si	;@06B62
	mov	bx, ax	;@06B63
	jmp	TERM_REGISTER	;@06B65
@@13:	mov	bx, word ptr ds:[SYM_AT_AT]	; "@@"	;@06B68
	mov	dx, bx	;@06B6C
	jmp	TERM_REGISTER	;@06B6E
; TERM_UNDEFINED_ADDRESS, TERM_UNDEFINED_VALUE: an undefined name noted, as an address or a value.
TERM_UNDEFINED_ADDRESS:	call	NOTE_UNDEFINED	;@06B71
	call	OPERAND_AS_POINTER	;@06B74
	and	byte ptr es:[OPND_STATE], 0DFh	;@06B77
	xor	ax, ax	;@06B7D
	mov	word ptr es:[OPND_ASSUME_SEGMENT], ax	;@06B7F
	mov	word ptr es:[OPND_ASSUME_FRAME], ax	;@06B83
	ret	;@06B87
TERM_UNDEFINED_VALUE:	call	NOTE_UNDEFINED	;@06B88
	xor	al, al	;@06B8B
	ret	;@06B8D
; TERM_STRUCTURE, TERM_STRUC_MEMBER, TERM_SEGMENT_OR_GROUP, TERM_EQUALS_VALUE, TERM_EQU_VALUE,
; TERM_EXTERNAL, TERM_DIGIT_NAME, TERM_NEAR_LABEL, TERM_SEGMENT_NAME: TERM_BY_KIND's handlers for
; kinds 3, 4, 5 and 6, 8, 0Ch, 9, 0Bh, 0Fh and 10h: a structure is a type (Ideal: OPND_TYPE and
; size 8Ah; MASM: the PTR type, OPND_STATE bit 6); a member its offset typed by the member (PTR
; type, OPND_STATE bit 6); a segment or group a segment quantity (OPND_RELOC 4, frame and segment
; itself); an = or EQU equate its stored value (TERM_VALUE_DONE); an external an offset fixup to
; itself (OPND_RELOC 1); a segment named only in a GROUP so far an undefined symbol
; (NOTE_UNDEFINED); kinds 0Bh and 0Fh as their own comments say.
TERM_STRUCTURE:	call	XREF_NOTE_USE	;@06B8E
	test	word ptr ds:[MODE_FLAGS], 1000h	;@06B91
	je	@@1	;@06B97
	mov	word ptr es:[OPND_TYPE], bx	;@06B99
	mov	byte ptr es:[OPND_SIZE], 8Ah	;@06B9E
	xor	al, al	;@06BA4
	ret	;@06BA6
@@1:	mov	byte ptr es:[OPND_PTR_SIZE], 8Ah	;@06BA7
	mov	word ptr es:[OPND_PTR_TYPE], bx	;@06BAD
	mov	byte ptr es:[OPND_STATE], 40h	;@06BB2
	ret	;@06BB8
TERM_STRUC_MEMBER:	call	XREF_NOTE_USE	;@06BB9
	push	es	;@06BBC
	mov	es, bx	;@06BBD
	call	STRUC_MEMBER_FIELDS	;@06BBF
	pop	es	;@06BC2
	mov	word ptr es:[OPND_VALUE], ax	;@06BC3
	mov	word ptr es:[OPND_VALUE_HIGH], dx	;@06BC7
	sub	bl, 0A0h	;@06BCC
	mov	byte ptr es:[OPND_PTR_SIZE], bl	;@06BCF
	mov	word ptr es:[OPND_PTR_TYPE], cx	;@06BD4
	mov	byte ptr es:[OPND_STATE], 40h	;@06BD9
	xor	al, al	;@06BDF
	ret	;@06BE1
TERM_SEGMENT_OR_GROUP:	call	XREF_NOTE_USE	;@06BE2
	mov	byte ptr es:[OPND_RELOC], 4	;@06BE5
	mov	byte ptr es:[OPND_FLAGS], 4	;@06BEB
	mov	byte ptr es:[OPND_STATE], 1	;@06BF1
	mov	word ptr es:[OPND_FRAME], bx	;@06BF7
	mov	word ptr es:[OPND_SEGMENT], bx	;@06BFC
	xor	al, al	;@06C01
	ret	;@06C03
TERM_SEGMENT_NAME:	call	XREF_NOTE_USE	;@06C04
	mov	word ptr es:[OPND_SYMBOL], bx	;@06C07
	call	NOTE_UNDEFINED	;@06C0C
	xor	al, al	;@06C0F
	ret	;@06C11
TERM_EQU_VALUE:	call	XREF_NOTE_USE	;@06C12
	mov	es, bx	;@06C15
	call	LOAD_EQUATE_VALUE	;@06C17
	jmp	short TERM_VALUE_DONE	;@06C1A
TERM_EQUALS_VALUE:	call	XREF_NOTE_USE	;@06C1C
	mov	es, bx	;@06C1F
	call	SYMBOL_CURRENT_VALUE	;@06C21
; TERM_VALUE_DONE: ES = the operand AX of an equate's value; a value with an undefined part (+6) is
; noted.
TERM_VALUE_DONE:	mov	es, ax	;@06C24
	cmp	word ptr es:[OPND_SYMBOL], 0	;@06C26
	je	@@1	;@06C2C
	call	NOTE_UNDEFINED	;@06C2E
@@1:	xor	al, al	;@06C31
	ret	;@06C33
TERM_EXTERNAL:	call	XREF_NOTE_USE	;@06C34
	mov	byte ptr es:[OPND_RELOC], 1	;@06C37
	mov	byte ptr es:[OPND_FLAGS], 4	;@06C3D
	mov	word ptr es:[OPND_FRAME], bx	;@06C43
	mov	word ptr es:[OPND_SEGMENT], bx	;@06C48
	xor	al, al	;@06C4D
	ret	;@06C4F
; TERM_RECORD, TERM_RECORD_FIELD: a record (kind 0Dh) as a term: followed by "<...>" its initial
; value with those field values (RECORD_INIT_VALUE), else its mask; a record field (kind 0Ah) is
; its shift count.
TERM_RECORD:	call	XREF_NOTE_USE	;@06C50
	mov	ax, bx	;@06C53
	push	es	;@06C55
	push	bx	;@06C56
	call	RECORD_INIT_VALUE	;@06C57
	pop	bx	;@06C5A
	je	@@1	;@06C5B
	mov	es, bx	;@06C5D
	call	SYMBOL_MASK	;@06C5F
@@1:	pop	es	;@06C62
	mov	word ptr es:[OPND_VALUE], ax	;@06C63
	mov	word ptr es:[OPND_VALUE_HIGH], dx	;@06C67
	xor	al, al	;@06C6C
	ret	;@06C6E
TERM_RECORD_FIELD:	call	XREF_NOTE_USE	;@06C6F
	push	es	;@06C72
	mov	es, bx	;@06C73
; TERM_FIELD_SHIFT: a record field's term: its shift.
TERM_FIELD_SHIFT:	call	RECORD_FIELD_SHIFT	;@06C75
	pop	es	;@06C78
	mov	word ptr es:[OPND_VALUE], ax	;@06C79
	mov	word ptr es:[OPND_VALUE_HIGH], dx	;@06C7D
	xor	al, al	;@06C82
	ret	;@06C84
; TERM_DIGIT_NAME: TERM_BY_KIND's handler for kind 0Bh: the operand marked by kind 1 at +4 with the
; symbol BX
; kept at +8 (inferred).
TERM_DIGIT_NAME:	mov	byte ptr es:[OPND_FLAGS], 1	;@06C85
	mov	word ptr es:[OPND_NUMBER_NAME], bx	;@06C8B
	xor	al, al	;@06C90
	ret	;@06C92
; SET_LEFT_OPERAND, LEFT_OPERAND_OK, SET_OPERANDS, RIGHT_OPERAND_OK: an operator's operands kept
; and made final (RESOLVE_OPERAND): SET_LEFT_OPERAND the one operand ES, kept at [55D2h];
; SET_OPERANDS the left operand AX and the right ES, kept at [55D2h] and [55D6h], the left's
; undefined symbol (OPND_SYMBOL) and OPND_STATE bits 7 and 4 passed on to the right, ES the right
; on return; LEFT_OPERAND_OK and RIGHT_OPERAND_OK return with ES = that operand and AL = 0.
SET_LEFT_OPERAND:	mov	word ptr ds:[LEFT_OPERAND], es	;@06C93
	jmp	RESOLVE_OPERAND	;@06C97
LEFT_OPERAND_OK:	mov	es, word ptr ds:[LEFT_OPERAND]	;@06C9A
	xor	al, al	;@06C9E
	ret	;@06CA0
SET_OPERANDS:	mov	word ptr ds:[LEFT_OPERAND], ax	;@06CA1
	mov	word ptr ds:[RIGHT_OPERAND], es	;@06CA4
	mov	es, ax	;@06CA8
	call	RESOLVE_OPERAND	;@06CAA
	mov	ax, word ptr es:[OPND_SYMBOL]	;@06CAD
	mov	bl, byte ptr es:[OPND_STATE]	;@06CB1
	and	bl, 90h	;@06CB6
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@06CB9
	or	byte ptr es:[OPND_STATE], bl	;@06CBD
	and	ax, ax	;@06CC2
	je	@@1	;@06CC4
	mov	word ptr es:[OPND_SYMBOL], ax	;@06CC6
@@1:	jmp	RESOLVE_OPERAND	;@06CCA
; INHERIT_TYPE_JUMP: INHERIT_TYPE_CHECK, then on to the right operand.
INHERIT_TYPE_JUMP:	call	INHERIT_TYPE_CHECK	;@06CCD
RIGHT_OPERAND_OK:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@06CD0
	xor	al, al	;@06CD4
	ret	;@06CD6
; SCALAR_OPERANDS, SCALAR_LEFT, SCALAR_LEFT_2: both operands (or the left one) must be absolute
; plain numbers of at most a doubleword (NEED_SCALAR, CHECK_OPERAND_SIZE, NEED_ABSOLUTE);
; SCALAR_OPERANDS first takes the left's segment override (INHERIT_OVERRIDE_CHECK) and passes its
; OPND_STATE bits 0-1 to the right; SCALAR_LEFT_2 lets a register operand (OPND_FLAGS 40h) through
; without the absolute check.
SCALAR_OPERANDS:	call	SET_OPERANDS	;@06CD7
	call	INHERIT_OVERRIDE_CHECK	;@06CDA
	mov	es, word ptr ds:[LEFT_OPERAND]	;@06CDD
	call	NEED_SCALAR	;@06CE1
	call	CHECK_OPERAND_SIZE	;@06CE4
	call	NEED_ABSOLUTE	;@06CE7
	mov	al, byte ptr es:[OPND_STATE]	;@06CEA
	and	al, 3	;@06CEE
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@06CF0
	or	byte ptr es:[OPND_STATE], al	;@06CF4
	call	NEED_SCALAR	;@06CF9
	call	CHECK_OPERAND_SIZE	;@06CFC
	jmp	NEED_ABSOLUTE	;@06CFF
SCALAR_LEFT:	call	SET_LEFT_OPERAND	;@06D02
	mov	es, word ptr ds:[LEFT_OPERAND]	;@06D05
	call	NEED_SCALAR	;@06D09
	call	CHECK_OPERAND_SIZE	;@06D0C
	jmp	NEED_ABSOLUTE	;@06D0F
SCALAR_LEFT_2:	call	SET_LEFT_OPERAND	;@06D12
	mov	es, word ptr ds:[LEFT_OPERAND]	;@06D15
	call	NEED_SCALAR	;@06D19
	call	CHECK_OPERAND_SIZE	;@06D1C
	test	byte ptr es:[OPND_FLAGS], 40h	;@06D1F
	jne	@@1	;@06D25
	jmp	NEED_ABSOLUTE	;@06D27
@@1:	ret	;@06D2A
; SCALAR_LEFT_CHECK: HIGH's and LOW's operand: made final (SET_LEFT_OPERAND), a plain number of at
; most a doubleword with no registers, made a byte (OPND_SIZE 1); a relocatable one must be an
; offset (OPND_RELOC kind 1), else "Expecting offset quantity" and its fixup dropped.
SCALAR_LEFT_CHECK:	call	SET_LEFT_OPERAND	;@06D2B
	call	NEED_SCALAR	;@06D2E
	call	CHECK_OPERAND_SIZE	;@06D31
	call	CHECK_NO_REGISTERS_2	;@06D34
	mov	byte ptr es:[OPND_SIZE], 1	;@06D37
	test	byte ptr es:[OPND_FLAGS], 4	;@06D3D
	je	@@1	;@06D43
	mov	al, byte ptr es:[OPND_RELOC]	;@06D45
	and	al, 7	;@06D49
	cmp	al, 1	;@06D4B
	jne	@@2	;@06D4D
@@1:	ret	;@06D4F
@@2:	mov	cx, 6Ch	;@06D50
	jmp	ERROR_REPORT_CLEAR	;@06D53
; POINTER_LEFT: the left operand checked as an address (for OFFSET, SEG).
POINTER_LEFT:	call	SET_LEFT_OPERAND	;@06D56
	call	CHECK_POINTER_KIND	;@06D59
	call	OPERAND_AS_POINTER	;@06D5C
	mov	byte ptr es:[OPND_SIZE], 0	;@06D5F
	test	byte ptr es:[OPND_FLAGS], 4	;@06D65
	je	@@1	;@06D6B
	mov	al, byte ptr es:[OPND_RELOC]	;@06D6D
	and	al, 7	;@06D71
	cmp	al, 4	;@06D73
	jae	@@2	;@06D75
@@1:	ret	;@06D77
@@2:	mov	cx, 6Dh	;@06D78
	jmp	ERROR_REPORT_CLEAR	;@06D7B
; CHECK_POINTER_KIND: a non-pointer operand must be convertible to one (else "Can't convert to
; pointer").
CHECK_POINTER_KIND:	mov	al, byte ptr es:[OPND_SIZE]	;@06D7E
	test	al, 80h	;@06D82
	je	CHECK_POINTER_CONVERT	;@06D84
	ret	;@06D86
; CHECK_POINTER_CONVERT: "Can't convert to pointer" unless the operand's size code AL is 0, 2 or 3
; (none, word, doubleword); the size is then cleared (OPND_SIZE 0).
CHECK_POINTER_CONVERT:	cmp	al, 2	;@06D87
	je	@@1	;@06D89
	cmp	al, 3	;@06D8B
	je	@@1	;@06D8D
	cmp	al, 0	;@06D8F
	je	@@1	;@06D91
	mov	cx, 1Ah	;@06D93
	call	ERROR_REPORT_IF	;@06D96
@@1:	mov	byte ptr es:[OPND_SIZE], 0	;@06D99
	ret	;@06D9F
; NEED_TYPE_KIND, NEED_TYPE_KIND_2: the operand must be a type (kinds 8Ah, or 80h-86h), else
; "Argument to operation or instruction has illegal size".
NEED_TYPE_KIND:	mov	al, byte ptr es:[OPND_SIZE]	;@06DA0
	test	al, 80h	;@06DA4
	je	@@2	;@06DA6
@@1:	cmp	al, 8Ah	;@06DA8
	jne	@@3	;@06DAA
	ret	;@06DAC
@@2:	call	CHECK_POINTER_CONVERT	;@06DAD
	jmp	@@1	;@06DB0
@@3:	mov	byte ptr es:[OPND_SIZE], 80h	;@06DB2
	mov	cx, 16h	;@06DB8
	jmp	ERROR_REPORT_IF	;@06DBB
NEED_TYPE_KIND_2:	mov	al, byte ptr es:[OPND_SIZE]	;@06DBE
	test	al, 80h	;@06DC2
	je	@@2	;@06DC4
@@1:	cmp	al, 87h	;@06DC6
	jae	@@3	;@06DC8
	ret	;@06DCA
@@2:	call	CHECK_POINTER_CONVERT	;@06DCB
	jmp	@@1	;@06DCE
@@3:	mov	byte ptr es:[OPND_SIZE], 80h	;@06DD0
	mov	cx, 16h	;@06DD6
	jmp	ERROR_REPORT_IF	;@06DD9
; NEED_SCALAR: the operand ES must be a plain number: an OFFSET operand (OPND_STATE bit 4) is
; turned into its value form (OPERAND_VALUE_FORM); a typed address (OPND_SIZE bit 7) is "Expecting
; scalar type" and loses its address parts (size bit 7, fixup, OPND_RELOC, segment, frame,
; override), its value kept.
NEED_SCALAR:	test	byte ptr es:[OPND_STATE], 10h	;@06DDC
	jne	@@1	;@06DE2
	test	byte ptr es:[OPND_SIZE], 80h	;@06DE4
	jne	@@2	;@06DEA
	ret	;@06DEC
@@1:	jmp	OPERAND_VALUE_FORM	;@06DED
@@2:	and	byte ptr es:[OPND_SIZE], 7Fh	;@06DF0
	and	byte ptr es:[OPND_FLAGS], 0FBh	;@06DF6
	xor	ax, ax	;@06DFC
	mov	byte ptr es:[OPND_RELOC], al	;@06DFE
	mov	word ptr es:[OPND_SEGMENT], ax	;@06E02
	mov	word ptr es:[OPND_FRAME], ax	;@06E06
	mov	word ptr es:[OPND_OVERRIDE], ax	;@06E0A
	mov	cx, 15h	;@06E0E
	jmp	ERROR_REPORT_IF	;@06E11
; OPERAND_AS_POINTER: the operand ES made a pointer (OPND_SIZE bit 7) unless it is one: in Ideal
; mode a [] memory reference (OPND_FLAGS bit 7) is "Illegal memory reference" and the bit dropped;
; in MASM mode an operand with a pending segment part (OPND_STATE bit 5) goes to OPERAND_TO_TYPE;
; otherwise it goes through the segment register its base register implies (OPERAND_BASE_SEGMENT),
; with that register's assumption as its segment (OPERAND_TO_POINTER). (formerly
; CHECK_MEMORY_REFERENCE).
OPERAND_AS_POINTER:	test	byte ptr es:[OPND_SIZE], 80h	;@06E14
	je	@@1	;@06E1A
	ret	;@06E1C
@@1:	test	word ptr ds:[MODE_FLAGS], 1000h	;@06E1D
	je	@@2	;@06E23
	test	byte ptr es:[OPND_FLAGS], 80h	;@06E25
	je	@@3	;@06E2B
	mov	cx, 1Eh	;@06E2D
	call	ERROR_REPORT_IF	;@06E30
	and	byte ptr es:[OPND_FLAGS], 7Fh	;@06E33
	jmp	short @@3	;@06E39
@@2:	test	byte ptr es:[OPND_STATE], 20h	;@06E3B
	je	@@3	;@06E41
	jmp	OPERAND_TO_TYPE	;@06E43
@@3:	call	OPERAND_BASE_SEGMENT	;@06E46
	push	es	;@06E49
	mov	es, ax	;@06E4A
	call	SYMBOL_CURRENT_VALUE	;@06E4C
	pop	es	;@06E4F
	jmp	OPERAND_TO_POINTER	;@06E50
; CHECK_MUL_OPERANDS, CHECK_OVERRIDE_OPERAND: an operand checked, each fault reported and its part
; dropped: for * (CHECK_MUL_OPERANDS) no memory reference, no index register (one register only)
; and no relocatable quantity ("Relative quantity illegal"); for the segment part left of ":"
; (CHECK_OVERRIDE_OPERAND) no memory reference, no index register and no register multiplier
; ("Illegal register multiplier"). (formerly CHECK_INDEX_OPERANDS).
CHECK_MUL_OPERANDS:	mov	al, byte ptr es:[OPND_FLAGS]	;@06E53
	test	al, 94h	;@06E57
	jne	@@1	;@06E59
	ret	;@06E5B
@@1:	test	al, 80h	;@06E5C
	je	@@2	;@06E5E
	mov	cx, 1Eh	;@06E60
	call	ERROR_REPORT_IF	;@06E63
	and	al, 7Fh	;@06E66
@@2:	test	al, 10h	;@06E68
	je	@@3	;@06E6A
	mov	cx, 1Ch	;@06E6C
	call	ERROR_REPORT_IF	;@06E6F
	and	al, 0EFh	;@06E72
	mov	word ptr es:[OPND_INDEX], 0	;@06E74
@@3:	test	al, 4	;@06E7B
	je	@@4	;@06E7D
	mov	byte ptr es:[OPND_FLAGS], al	;@06E7F
	mov	cx, 6Eh	;@06E83
	jmp	ERROR_REPORT_CLEAR	;@06E86
@@4:	mov	byte ptr es:[OPND_FLAGS], al	;@06E89
	ret	;@06E8D
; ERROR_IF_MEMORY: "Illegal memory reference" when the operand ES is one.
ERROR_IF_MEMORY:	test	byte ptr es:[OPND_FLAGS], 80h	;@06E8E
	jne	@@1	;@06E94
	ret	;@06E96
@@1:	and	byte ptr es:[OPND_FLAGS], 7Fh	;@06E97
	mov	cx, 1Eh	;@06E9D
	jmp	ERROR_REPORT_IF	;@06EA0
CHECK_OVERRIDE_OPERAND:	mov	al, byte ptr es:[OPND_FLAGS]	;@06EA3
	test	al, 0B0h	;@06EA7
	jne	@@1	;@06EA9
	ret	;@06EAB
@@1:	test	al, 80h	;@06EAC
	je	@@2	;@06EAE
	mov	cx, 1Eh	;@06EB0
	call	ERROR_REPORT_IF	;@06EB3
	and	al, 7Fh	;@06EB6
@@2:	test	al, 10h	;@06EB8
	je	@@3	;@06EBA
	mov	cx, 1Ch	;@06EBC
	call	ERROR_REPORT_IF	;@06EBF
	and	al, 0EFh	;@06EC2
	mov	word ptr es:[OPND_INDEX], 0	;@06EC4
@@3:	test	al, 20h	;@06ECB
	je	@@4	;@06ECD
	mov	cx, 1Dh	;@06ECF
	call	ERROR_REPORT_IF	;@06ED2
	and	al, 0DFh	;@06ED5
	mov	word ptr es:[OPND_SCALE], 1	;@06ED7
@@4:	mov	byte ptr es:[OPND_FLAGS], al	;@06EDE
	ret	;@06EE2
; NOTE_UNDEFINED, NOTE_UNDEFINED_2: an undefined symbol, for NOTE_UNDEFINED the one in the operand
; ES (OPND_SYMBOL): in the first pass (PASS_FLAGS 0Bh clear) the line is marked as a forward
; reference ([38D8h] bit 0), or, while errors are held off, the symbol itself
; (NOTE_UNDEFINED_REF_3); in a later pass "Undefined symbol" (ERROR_REPORT_IF), but not during a
; trial parse, nor while PASS_FLAGS bit 3 is clear and locations have changed (LOCATION_CHANGED).
; NOTE_UNDEFINED_2 (at 0E31E), for the symbol DX, only marks the line in the first pass and
; otherwise always reports "Undefined symbol" (ERROR_REPORT), without those exceptions.
NOTE_UNDEFINED:	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@06EE3
	jne	@@3	;@06EE8
	cmp	byte ptr ds:[ERRORS_HELD_OFF], 0	;@06EEA
	jne	@@2	;@06EEF
	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@06EF1
@@1:	ret	;@06EF6
@@2:	push	es	;@06EF7
	mov	es, word ptr es:[OPND_SYMBOL]	;@06EF8
	call	NOTE_UNDEFINED_REF_3	;@06EFD
	pop	es	;@06F00
	ret	;@06F01
@@3:	test	byte ptr ds:[PASS_FLAGS], 8	;@06F02
	jne	@@4	;@06F07
	cmp	byte ptr ds:[LOCATION_CHANGED], 0	;@06F09
	jne	@@1	;@06F0E
@@4:	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0	;@06F10
	jne	@@1	;@06F15
	mov	cx, 102Bh	;@06F17
	mov	di, word ptr es:[OPND_SYMBOL]	;@06F1A
	jmp	ERROR_REPORT_IF	;@06F1F
; ADD_REGISTERS: the registers of two operands added together (base and index): "Too many
; registers in expression", "Too many register multipliers in expression".
ADD_REGISTERS:	mov	es, word ptr ds:[LEFT_OPERAND]	;@06F22
	mov	al, byte ptr es:[OPND_FLAGS]	;@06F26
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@06F2A
	mov	ah, byte ptr es:[OPND_FLAGS]	;@06F2E
	test	al, 40h	;@06F33
	je	@@3	;@06F35
	test	ah, 40h	;@06F37
	je	@@3	;@06F3A
	test	al, 20h	;@06F3C
	je	@@1	;@06F3E
	test	ah, 20h	;@06F40
	je	@@1	;@06F43
	and	byte ptr es:[OPND_FLAGS], 0DFh	;@06F45
	mov	word ptr es:[OPND_SCALE], 1	;@06F4B
	mov	cx, 1Bh	;@06F52
	call	ERROR_REPORT_IF	;@06F55
@@1:	test	al, 10h	;@06F58
	jne	@@2	;@06F5A
	test	ah, 10h	;@06F5C
	je	@@3	;@06F5F
@@2:	xor	cx, cx	;@06F61
	mov	es, word ptr ds:[LEFT_OPERAND]	;@06F63
	mov	word ptr es:[OPND_INDEX], cx	;@06F67
	and	byte ptr es:[OPND_FLAGS], 0EFh	;@06F6C
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@06F72
	mov	word ptr es:[OPND_INDEX], cx	;@06F76
	and	byte ptr es:[OPND_FLAGS], 0EFh	;@06F7B
	mov	cx, 1Ch	;@06F81
	call	ERROR_REPORT_IF	;@06F84
@@3:	mov	ds, word ptr ds:[LEFT_OPERAND]	;@06F87
	test	byte ptr ds:[OPND_FLAGS], 20h	;@06F8B
	je	@@5	;@06F90
	test	byte ptr es:[OPND_FLAGS], 40h	;@06F92
	je	@@4	;@06F98
	or	byte ptr es:[OPND_FLAGS], 10h	;@06F9A
	mov	ax, word ptr es:[OPND_BASE]	;@06FA0
	mov	word ptr es:[OPND_INDEX], ax	;@06FA4
@@4:	or	byte ptr es:[OPND_FLAGS], 60h	;@06FA8
	mov	ax, word ptr ds:[OPND_BASE]	;@06FAE
	mov	word ptr es:[OPND_BASE], ax	;@06FB1
	mov	ax, word ptr ds:[OPND_SCALE]	;@06FB5
	mov	word ptr es:[OPND_SCALE], ax	;@06FB8
	test	byte ptr ds:[OPND_FLAGS], 10h	;@06FBC
	je	@@7	;@06FC1
	or	byte ptr es:[OPND_FLAGS], 10h	;@06FC3
	mov	ax, word ptr ds:[OPND_INDEX]	;@06FC9
	mov	word ptr es:[OPND_INDEX], ax	;@06FCC
	jmp	short @@7	;@06FD0
@@5:	test	byte ptr ds:[OPND_FLAGS], 40h	;@06FD2
	je	@@7	;@06FD7
	test	byte ptr es:[OPND_FLAGS], 40h	;@06FD9
	jne	@@6	;@06FDF
	mov	al, byte ptr ds:[OPND_FLAGS]	;@06FE1
	and	al, 70h	;@06FE4
	or	byte ptr es:[OPND_FLAGS], al	;@06FE6
	mov	ax, word ptr ds:[OPND_BASE]	;@06FEB
	mov	word ptr es:[OPND_BASE], ax	;@06FEE
	mov	ax, word ptr ds:[OPND_INDEX]	;@06FF2
	mov	word ptr es:[OPND_INDEX], ax	;@06FF5
	mov	word ptr es:[OPND_SCALE], 1	;@06FF9
	jmp	short @@7	;@07000
@@6:	or	byte ptr es:[OPND_FLAGS], 10h	;@07002
	mov	ax, word ptr ds:[OPND_BASE]	;@07008
	mov	word ptr es:[OPND_INDEX], ax	;@0700B
@@7:	mov	ax, ss	;@0700F
	mov	ds, ax	;@07011
	ret	;@07013
; INHERIT_TYPE_CHECK, INHERIT_TYPE: a binary operator's result takes the left operand's type
; (+1Ch, +25h) when the right one has none.
INHERIT_TYPE_CHECK:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@07014
	test	byte ptr es:[OPND_SIZE], 80h	;@07018
	jne	INHERIT_TYPE_RET	;@0701E
	test	byte ptr es:[OPND_STATE], 40h	;@07020
	je	INHERIT_TYPE	;@07026
	ret	;@07028
INHERIT_TYPE:	mov	es, word ptr ds:[LEFT_OPERAND]	;@07029
	test	byte ptr es:[OPND_STATE], 40h	;@0702D
	je	INHERIT_TYPE_RET	;@07033
	mov	bl, byte ptr es:[OPND_PTR_SIZE]	;@07035
	mov	ax, word ptr es:[OPND_PTR_TYPE]	;@0703A
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0703E
	mov	word ptr es:[OPND_PTR_TYPE], ax	;@07042
	mov	byte ptr es:[OPND_PTR_SIZE], bl	;@07046
	or	byte ptr es:[OPND_STATE], 40h	;@0704B
; INHERIT_TYPE_RET: INHERIT_TYPE's return, also taken by INHERIT_TYPE_CHECK and INHERIT_TYPE when
; there is nothing to pass on. (formerly NOTE_UNDEFINED_RET).
INHERIT_TYPE_RET:	ret	;@07051
; INHERIT_OVERRIDE_CHECK, INHERIT_OVERRIDE: the same for a segment override (+1Eh to +22h).
INHERIT_OVERRIDE_CHECK:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@07052
	test	byte ptr es:[OPND_STATE], 20h	;@07056
	je	INHERIT_OVERRIDE	;@0705C
	ret	;@0705E
INHERIT_OVERRIDE:	mov	es, word ptr ds:[LEFT_OPERAND]	;@0705F
	test	byte ptr es:[OPND_STATE], 20h	;@07063
	je	@@1	;@07069
	mov	ax, word ptr es:[OPND_ASSUME_REG]	;@0706B
	mov	bx, word ptr es:[OPND_ASSUME_FRAME]	;@0706F
	mov	dx, word ptr es:[OPND_ASSUME_SEGMENT]	;@07074
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@07079
	or	byte ptr es:[OPND_STATE], 20h	;@0707D
	mov	word ptr es:[OPND_ASSUME_REG], ax	;@07083
	mov	word ptr es:[OPND_ASSUME_FRAME], bx	;@07087
	mov	word ptr es:[OPND_ASSUME_SEGMENT], dx	;@0708C
@@1:	ret	;@07091
; OPERAND_TO_TYPE: the operand made a typed address (OPND_SIZE set to 80h unless its bit 7 is
; already set) from its pending segment part: OPND_ASSUME_REG becomes its override (+14h),
; OPND_ASSUME_FRAME its segment word (+16h), and OPND_ASSUME_SEGMENT, when set, its frame (and its
; segment if it had no fixup), with a fixup (OPND_FLAGS bit 2; OPND_RELOC kind below 2 raised by
; 2).
OPERAND_TO_TYPE:	mov	ax, word ptr es:[OPND_ASSUME_REG]	;@07092
	mov	word ptr es:[OPND_OVERRIDE], ax	;@07096
	mov	ax, word ptr es:[OPND_ASSUME_FRAME]	;@0709A
	mov	word ptr es:[OPND_FIELD_16], ax	;@0709E
	test	byte ptr es:[OPND_SIZE], 80h	;@070A2
	jne	@@1	;@070A8
	mov	byte ptr es:[OPND_SIZE], 80h	;@070AA
@@1:	mov	ax, word ptr es:[OPND_ASSUME_SEGMENT]	;@070B0
	and	ax, ax	;@070B4
	je	@@4	;@070B6
	mov	word ptr es:[OPND_FRAME], ax	;@070B8
	mov	bx, ax	;@070BC
	test	byte ptr es:[OPND_FLAGS], 4	;@070BE
	jne	@@2	;@070C4
	mov	word ptr es:[OPND_SEGMENT], bx	;@070C6
@@2:	mov	al, byte ptr es:[OPND_RELOC]	;@070CB
	and	al, 7	;@070CF
	cmp	al, 2	;@070D1
	jae	@@3	;@070D3
	add	byte ptr es:[OPND_RELOC], 2	;@070D5
@@3:	or	byte ptr es:[OPND_FLAGS], 4	;@070DB
@@4:	ret	;@070E1
; OPERAND_TO_POINTER: the operand ES made a pointer (OPND_SIZE bit 7) reached through the segment
; operand AX (the left side of "segment:", or the value a segment register is assumed to): in
; Ideal mode a segment or group quantity in ES is "Expecting offset or pointer quantity"; when AX
; is a defined relocatable value its segment becomes ES's frame and OPND_ASSUME_SEGMENT (and ES's
; segment if ES had no fixup) and ES gets a fixup; AX's value (unsigned 16 bits) goes to
; OPND_FIELD_16 and OPND_ASSUME_FRAME, and OPND_STATE bit 5 is set.
OPERAND_TO_POINTER:	mov	bx, ax	;@070E2
	or	byte ptr es:[OPND_SIZE], 80h	;@070E4
	test	byte ptr es:[OPND_FLAGS], 4	;@070EA
	je	@@1	;@070F0
	test	word ptr ds:[MODE_FLAGS], 1000h	;@070F2
	je	@@1	;@070F8
	mov	al, byte ptr es:[OPND_RELOC]	;@070FA
	and	al, 7	;@070FE
	cmp	al, 4	;@07100
	jb	@@1	;@07102
	push	bx	;@07104
	mov	cx, 6Dh	;@07105
	call	ERROR_REPORT_CLEAR	;@07108
	pop	bx	;@0710B
@@1:	mov	ds, bx	;@0710C
	test	byte ptr ds:[OPND_FLAGS], 4	;@0710E
	je	@@4	;@07113
	cmp	word ptr ds:[OPND_SYMBOL], 0	;@07115
	jne	@@4	;@0711A
	mov	bx, word ptr ds:[OPND_SEGMENT]	;@0711C
	test	byte ptr es:[OPND_FLAGS], 4	;@07120
	jne	@@2	;@07126
	mov	word ptr es:[OPND_SEGMENT], bx	;@07128
@@2:	mov	al, byte ptr es:[OPND_RELOC]	;@0712D
	and	al, 7	;@07131
	cmp	al, 2	;@07133
	jae	@@3	;@07135
	add	byte ptr es:[OPND_RELOC], 2	;@07137
@@3:	mov	word ptr es:[OPND_FRAME], bx	;@0713D
	mov	word ptr es:[OPND_ASSUME_SEGMENT], bx	;@07142
	or	byte ptr es:[OPND_FLAGS], 4	;@07147
@@4:	push	es	;@0714D
	mov	ax, ds	;@0714E
	mov	es, ax	;@07150
	push	ss	;@07152
	pop	ds	;@07153
	call	CHECK_UNSIGNED_16	;@07154
	mov	ax, word ptr es:[OPND_VALUE]	;@07157
	pop	es	;@0715B
	mov	word ptr es:[OPND_FIELD_16], ax	;@0715C
	mov	word ptr es:[OPND_ASSUME_FRAME], ax	;@07160
	or	byte ptr es:[OPND_STATE], 20h	;@07164
	ret	;@0716A
; ERROR_REPORT_IF: ERROR_REPORT, unless errors are held off ([38DAh]).
ERROR_REPORT_IF:	cmp	byte ptr ds:[ERRORS_HELD_OFF], 0	;@0716B
	jne	@@1	;@07170
	jmp	ERROR_REPORT	;@07172
@@1:	ret	;@07175
; PUSH_ARGUMENT_SIZE: a CALL argument's size: a memory or register operand must be a word or
; doubleword, or under .386 also six bytes (NEED_POINTER_SIZE), an immediate takes PUSH's size
; (PUSH_OPERAND_SIZE); AX = the bytes it pushes (2, 4 or 6; 0 for any other size), added to
; FRAME_OFFSET by CALL_PUSH_ARGUMENT.
PUSH_ARGUMENT_SIZE:	test	byte ptr es:[OPND_SIZE], 80h	;@07176
	jne	@@1	;@0717C
	test	byte ptr es:[OPND_FLAGS], 0C0h	;@0717E
	je	@@2	;@07184
@@1:	call	WARN_NEEDS_BRACKETS	;@07186
	call	NEED_POINTER_SIZE	;@07189
	jmp	short @@3	;@0718C
@@2:	call	ERROR_NOT_SCALAR	;@0718E
	call	PUSH_OPERAND_SIZE	;@07191
@@3:	mov	bl, byte ptr es:[OPND_SIZE]	;@07194
	and	bl, 7Fh	;@07199
	mov	ax, 2	;@0719C
	cmp	bl, 2	;@0719F
	je	@@4	;@071A2
	mov	ax, 4	;@071A4
	cmp	bl, 3	;@071A7
	je	@@4	;@071AA
	mov	ax, 6	;@071AC
	cmp	bl, 5	;@071AF
	je	@@4	;@071B2
	xor	ax, ax	;@071B4
@@4:	ret	;@071B6
; ASSUME_NOTHING_FS_GS: .386 adds FS and GS, assumed to nothing.
ASSUME_NOTHING_FS_GS:	mov	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@071B7
	add	ax, 54h	;@071BA
	mov	cx, 2	;@071BD
@@1:	call	IS_REGISTER_SYMBOL	;@071C0
	je	@@2	;@071C3
	call	ASSUME_NOTHING_REG	;@071C5
@@2:	add	ax, 2	;@071C8
	loop	@@1	;@071CB
	ret	;@071CD
; ASSUME_NOTHING_ALL, ASSUME_NOTHING_REG: every segment register (four, or six under .386)
; assumed to nothing; one (AX) assumed to nothing.
ASSUME_NOTHING_ALL:	mov	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@071CE
	add	ax, 4Ch	;@071D1
	mov	cx, 6	;@071D4
	test	word ptr ds:[MODE_FLAGS], 8	;@071D7
	jne	@@1	;@071DD
	sub	cx, 2	;@071DF
@@1:	call	ASSUME_NOTHING_REG	;@071E2
	add	ax, 2	;@071E5
	loop	@@1	;@071E8
	ret	;@071EA
ASSUME_NOTHING_REG:	push	cx	;@071EB
	push	ax	;@071EC
	call	NEW_OPERAND	;@071ED
	mov	cx, es	;@071F0
	pop	ax	;@071F2
	push	ax	;@071F3
	mov	es, ax	;@071F4
	mov	ax, cx	;@071F6
	call	CHECK_REGISTER_NAME	;@071F8
	jne	@@1	;@071FB
	call	DEFINE_SEGREG_ASSUME	;@071FD
@@1:	pop	ax	;@07200
	pop	cx	;@07201
	ret	;@07202
; EMIT_PROLOG: a procedure's entry code, queued as source lines read from "PROCBEGIN"
; (UNLIST_LINE_ALWAYS first when PASS_FLAGS bit 0 and LISTING_FLAGS bit 3): for a procedure with a
; language ([51A3h] bit 4) by its prolog type (PROLOG_BY_TYPE, the table at 1EFAh); in every case
; the current line (LINE_BUFFER) is queued after it and the queued text started
; (QUEUE_AND_START_LINE).
EMIT_PROLOG:	test	byte ptr ds:[PASS_FLAGS], 1	;@07203
	je	@@1	;@07208
	test	word ptr ds:[LISTING_FLAGS], 8	;@0720A
	je	@@1	;@07210
	call	far ptr UNLIST_LINE_ALWAYS	;@07212
@@1:	push	ss	;@07217
	pop	es	;@07218
	mov	di, PROCBEGIN_NAME	;@07219
	mov	cx, 9	;@0721C
	call	far ptr PUSH_SOURCE	;@0721F
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 10h	;@07224
	jne	PROLOG_BY_TYPE	;@07229
; QUEUE_AND_START_LINE: the text line at 3A0Ah queued and its assembly started.
QUEUE_AND_START_LINE:	mov	bx, LINE_BUFFER	;@0722B
	call	far ptr QUEUE_TEXT_LINE	;@0722E
	call	far ptr START_QUEUED_TEXT	;@07233
	ret	;@07238
; PROLOG_BY_TYPE: the entry code by the procedure's prolog type ([51A3h]: NORMAL, WINDOWS,
; ODDNEAR, ODDFAR; the table at 1EFAh).
PROLOG_BY_TYPE:	mov	al, byte ptr ds:[PROC_LANGUAGE_FLAGS]	;@07239
	and	ax, 7	;@0723C
	shl	ax, 1	;@0723F
	mov	bx, ax	;@07241
	jmp	word ptr [bx+PROLOG_HANDLERS]	;@07243
; PROLOG_WINDOWS: a WINDOWS procedure's entry: a far one gets the Windows entry lines, then the
; locals;
; a near one the normal entry.
PROLOG_WINDOWS:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@07247
	je	PROLOG_NORMAL	;@0724C
	mov	bx, PROLOG_WINDOWS_LINES	;@0724E
	call	QUEUE_TEXT_LINES	;@07251
	jmp	short PROLOG_LOCALS	;@07254
; PROLOG_ODDNEAR: an ODDNEAR procedure's entry: INC BP and the frame for a near one, the plain frame
; for a far one.
PROLOG_ODDNEAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@07256
	jne	PROLOG_FRAME	;@0725B
	jmp	short PROLOG_INC_BP	;@0725D
; PROLOG_ODDFAR: an ODDFAR procedure's entry: INC BP and the frame for a far one, the plain frame
; for a near one.
PROLOG_ODDFAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@0725F
	je	PROLOG_FRAME	;@07264
; PROLOG_INC_BP: queue INC BP / PUSH BP / MOV BP,SP, then the locals and USES registers.
PROLOG_INC_BP:	mov	bx, PROLOG_INC_BP_LINES	;@07266
	call	QUEUE_TEXT_LINES	;@07269
	jmp	short PROLOG_LOCALS	;@0726C
; PROLOG_NORMAL, PROLOG_WINDOWS, PROLOG_ODDNEAR, PROLOG_ODDFAR: a procedure's entry code, as
; source lines queued for assembly: NORMAL PUSH BP / MOV BP,SP (ENTERW n,0 for 186 or later code,
; which also makes the locals' space) when it has arguments or locals; WINDOWS for a far procedure
; PUSH DS / POP AX / XCHG AX,AX / INC BP / PUSH BP / MOV BP,SP / PUSH DS / MOV DS,AX (a near one
; as NORMAL); ODDNEAR and ODDFAR INC BP before the frame for a near or far procedure (the plain
; frame for the other distance); then the locals' space and the USES registers.
PROLOG_NORMAL:	mov	ax, word ptr ds:[PROC_ARG_SIZE]	;@0726E
	or	ax, word ptr ds:[PROC_ARG_SIZE+2]	;@07271
	or	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@07275
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]	;@07279
	je	PROLOG_USES	;@0727D
; PROLOG_FRAME: queue PUSH BP / MOV BP,SP (or ENTERW for 186 or later code, MODE_FLAGS 2, set by
; .186 and later), then the locals and USES registers.
PROLOG_FRAME:	test	word ptr ds:[MODE_FLAGS], 2	;@0727F
	jne	PROLOG_ENTERW	;@07285
	mov	bx, PROLOG_FRAME_LINES	;@07287
	call	QUEUE_TEXT_LINES	;@0728A
; PROLOG_LOCALS, PROLOG_ENTERW, PROLOG_USES: SUB SP for the locals (or ENTERW), then a PUSH for
; each USES register.
PROLOG_LOCALS:	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@0728D
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]	;@07290
	je	PROLOG_USES	;@07294
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@07296
	push	ss	;@07299
	pop	es	;@0729A
	mov	di, PROLOG_SUB_SP_VALUE	;@0729B
	call	PUT_HEX_WORD	;@0729E
	mov	bx, TXT_DEC_BP+8	;@072A1
	call	far ptr QUEUE_TEXT_LINE	;@072A4
	jmp	short PROLOG_USES	;@072A9
PROLOG_ENTERW:	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@072AB
	push	ss	;@072AE
	pop	es	;@072AF
	mov	di, PROLOG_ENTERW_VALUE	;@072B0
	call	PUT_HEX_WORD	;@072B3
	mov	bx, PROLOG_SUB_SP_VALUE+6	;@072B6
	call	far ptr QUEUE_TEXT_LINE	;@072B9
PROLOG_USES:	mov	bx, USES_REGISTERS	;@072BE
	mov	cl, byte ptr ds:[USES_COUNT]	;@072C1
	xor	ch, ch	;@072C5
	jcxz	@@2	;@072C7
@@1:	push	cx	;@072C9
	push	ss	;@072CA
	pop	es	;@072CB
	mov	di, PASS_EXPECTED_LOCATION+4	;@072CC
	mov	si, PROLOG_ENTERW_VALUE+8	;@072CF
	call	COPY_STRING_2	;@072D2
	mov	ax, word ptr [bx]	;@072D5
	push	bx	;@072D7
	call	COPY_SYMBOL_NAME	;@072D8
	mov	al, 0Dh	;@072DB
	stosb	;@072DD
	mov	bx, PASS_EXPECTED_LOCATION+4	;@072DE
	call	far ptr QUEUE_TEXT_LINE	;@072E1
	pop	bx	;@072E6
	pop	cx	;@072E7
	inc	bx	;@072E8
	inc	bx	;@072E9
	loop	@@1	;@072EA
@@2:	jmp	QUEUE_AND_START_LINE	;@072EC
; EMIT_EPILOG: a RET without an operand in a procedure with a language replaced by its exit code,
; queued as source lines read from "PROCEND": the USES registers popped in reverse order, the
; frame removed by the prolog type (the table at 1F02h), then RET n (EPILOG_RET: n the arguments'
; size when the procedure pops them, [51A3h] bit 5, else 0) and the queued text started.
EMIT_EPILOG:	test	byte ptr ds:[PASS_FLAGS], 1	;@072EF
	je	@@1	;@072F4
	test	word ptr ds:[LISTING_FLAGS], 8	;@072F6
	je	@@1	;@072FC
	call	far ptr UNLIST_LINE_ALWAYS	;@072FE
@@1:	push	ss	;@07303
	pop	es	;@07304
	mov	di, PROCEND_NAME	;@07305
	mov	cx, 7	;@07308
	call	far ptr PUSH_SOURCE	;@0730B
	mov	bx, USES_REGISTERS	;@07310
	mov	cl, byte ptr ds:[USES_COUNT]	;@07313
	xor	ch, ch	;@07317
	jcxz	@@3	;@07319
	add	bx, cx	;@0731B
	add	bx, cx	;@0731D
@@2:	dec	bx	;@0731F
	dec	bx	;@07320
	push	cx	;@07321
	push	ss	;@07322
	pop	es	;@07323
	mov	di, PASS_EXPECTED_LOCATION+4	;@07324
	mov	si, PROLOG_ENTERW_VALUE+0Fh	;@07327
	call	COPY_STRING_2	;@0732A
	mov	ax, word ptr [bx]	;@0732D
	push	bx	;@0732F
	call	COPY_SYMBOL_NAME	;@07330
	mov	al, 0Dh	;@07333
	stosb	;@07335
	mov	bx, PASS_EXPECTED_LOCATION+4	;@07336
	call	far ptr QUEUE_TEXT_LINE	;@07339
	pop	bx	;@0733E
	pop	cx	;@0733F
	loop	@@2	;@07340
@@3:	mov	al, byte ptr ds:[PROC_LANGUAGE_FLAGS]	;@07342
	and	ax, 7	;@07345
	shl	ax, 1	;@07348
	mov	bx, ax	;@0734A
	jmp	word ptr [bx+EPILOG_HANDLERS]	;@0734C
; EPILOG_WINDOWS: the exit code of a WINDOWS procedure.
EPILOG_WINDOWS:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@07350
	je	EPILOG_NORMAL	;@07355
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@07357
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]	;@0735A
	je	@@4	;@0735E
	mov	bx, EPILOG_LOCALS_LINES	;@07360
	call	QUEUE_TEXT_LINES	;@07363
@@4:	mov	bx, EPILOG_WINDOWS_LINES	;@07366
	call	QUEUE_TEXT_LINES	;@07369
	jmp	short EPILOG_RET	;@0736C
; EPILOG_ODDNEAR: an ODDNEAR procedure's exit: the odd frame removed for a near one, the plain frame
; for a far one.
EPILOG_ODDNEAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@0736E
	jne	EPILOG_FRAME	;@07373
	jmp	short EPILOG_ODD	;@07375
; EPILOG_ODDFAR: an ODDFAR procedure's exit: the odd frame removed for a far one, the plain frame
; for a near one.
EPILOG_ODDFAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@07377
	je	EPILOG_FRAME	;@0737C
; EPILOG_ODD: queue MOV SP,BP (when there are locals), POP BP / DEC BP, then EPILOG_RET.
EPILOG_ODD:	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@0737E
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]	;@07381
	je	@@1	;@07385
	mov	bx, TXT_MOV_SP_BP	;@07387
	call	far ptr QUEUE_TEXT_LINE	;@0738A
@@1:	mov	bx, EPILOG_WINDOWS_LINES+2	;@0738F
	call	QUEUE_TEXT_LINES	;@07392
	jmp	short EPILOG_RET	;@07395
; EPILOG_NORMAL, EPILOG_ODDNEAR, EPILOG_ODDFAR: the exit code for each prolog type (POP BP,
; DEC BP for an odd frame), then EPILOG_RET.
EPILOG_NORMAL:	mov	ax, word ptr ds:[PROC_ARG_SIZE]	;@07397
	or	ax, word ptr ds:[PROC_ARG_SIZE+2]	;@0739A
	or	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@0739E
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]	;@073A2
	je	EPILOG_RET	;@073A6
; EPILOG_FRAME: queue MOV SP,BP (with locals) and POP BP, or LEAVEW for 186 or later code
; (MODE_FLAGS 2, set by .186 and later); EPILOG_RET then queues RET (with the argument size when
; the callee pops) and starts the queued text.
EPILOG_FRAME:	test	byte ptr ds:[MODE_FLAGS], 2	;@073A8
	jne	@@2	;@073AD
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@073AF
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]	;@073B2
	je	@@1	;@073B6
	mov	bx, TXT_MOV_SP_BP	;@073B8
	call	far ptr QUEUE_TEXT_LINE	;@073BB
@@1:	mov	bx, TXT_POP_BP	;@073C0
	call	far ptr QUEUE_TEXT_LINE	;@073C3
	jmp	short EPILOG_RET	;@073C8
@@2:	mov	bx, TXT_POP_BP+8	;@073CA
	call	far ptr QUEUE_TEXT_LINE	;@073CD
EPILOG_RET:	xor	ax, ax	;@073D2
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 20h	;@073D4
	je	@@1	;@073D9
	mov	ax, word ptr ds:[PROC_ARG_SIZE]	;@073DB
@@1:	push	ss	;@073DE
	pop	es	;@073DF
	mov	di, EPILOG_RET_VALUE	;@073E0
	call	PUT_HEX_WORD	;@073E3
	mov	bx, TXT_POP_BP+10h	;@073E6
	call	far ptr QUEUE_TEXT_LINE	;@073E9
	call	far ptr START_QUEUED_TEXT	;@073EE
	ret	;@073F3
; EMIT_STARTUP, EMIT_STARTUP_END: STARTUPCODE's lines, queued from the source "STARTUP" and
; started: in the tiny model ORG 100h and the label @Startup; with MODEL_AND_LANGUAGE bit 7 only
; the label; otherwise the label, DS loaded with @data and, unless the stack is FARSTACK
; (RADIX_AND_STACK_FLAGS 40h), SS made DGROUP with SP adjusted (SHL BX,4 for 186 or later code;
; else four SHL BX,1, then MOV SS,DX / ADD SP,BX between CLI and STI); EMIT_STARTUP_END queues END
; @Startup at the end of the source.
EMIT_STARTUP:	push	ss	;@073F4
	pop	es	;@073F5
	mov	di, STARTUP_NAME	;@073F6
	mov	cx, 7	;@073F9
	call	far ptr PUSH_SOURCE	;@073FC
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 4	;@07401
	mov	bx, STARTUP_TINY_LINES	;@07406
	jne	@@1	;@07409
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 80h	;@0740B
	mov	bx, STARTUP_LABEL_LINES	;@07410
	jne	@@1	;@07413
	mov	bx, STARTUP_DS_LINES	;@07415
	call	QUEUE_TEXT_LINES	;@07418
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 40h	;@0741B
	jne	@@2	;@07420
	mov	bx, STARTUP_SS_LINES	;@07422
	test	word ptr ds:[MODE_FLAGS], 2	;@07425
	je	@@1	;@0742B
	mov	bx, STARTUP_SS_286_LINES	;@0742D
@@1:	call	QUEUE_TEXT_LINES	;@07430
@@2:	call	far ptr START_QUEUED_TEXT	;@07433
	ret	;@07438
EMIT_STARTUP_END:	push	ss	;@07439
	pop	es	;@0743A
	mov	di, END_NAME	;@0743B
	mov	cx, 3	;@0743E
	call	far ptr PUSH_SOURCE	;@07441
	mov	bx, TXT_ORG_100H+0Ah	;@07446
	call	far ptr QUEUE_TEXT_LINE	;@07449
	call	far ptr START_QUEUED_TEXT	;@0744E
	ret	;@07453
; QUEUE_TEXT_LINES: QUEUE_TEXT_LINE for each line of the zero-ended list of strings at BX.
QUEUE_TEXT_LINES:	mov	cx, word ptr [bx]	;@07454
	jcxz	@@1	;@07456
	add	bx, 2	;@07458
	push	bx	;@0745B
	mov	bx, cx	;@0745C
	call	far ptr QUEUE_TEXT_LINE	;@0745E
	pop	bx	;@07463
	jmp	QUEUE_TEXT_LINES	;@07464
@@1:	ret	;@07466
; MAKE_PUBLICDLL: PUBLICDLL for the symbol DX: like MAKE_PUBLIC for an undefined one; a kind without
; bit 20h or
; with bit 10h is "Can't make variable public"; else marked or its object item added.
MAKE_PUBLICDLL:	test	word ptr ds:[MODE_FLAGS], 1000h	;@07467
	je	@@1	;@0746D
	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@0746F
	je	@@2	;@07474
@@1:	mov	bx, dx	;@07476
	mov	dx, ax	;@07478
	call	XREF_NOTE_USE	;@0747A
	mov	ax, bx	;@0747D
	call	SYMBOL_KIND	;@0747F
	and	al, 3Fh	;@07482
	cmp	al, 0	;@07484
	jne	@@3	;@07486
	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@07488
	jne	ERROR_PUBLIC_UNDEFINED	;@0748D
@@2:	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0748F
	ret	;@07494
@@3:	test	al, 20h	;@07495
	je	ERROR_CANT_PUBLIC	;@07497
	test	al, 10h	;@07499
	jne	ERROR_CANT_PUBLIC	;@0749B
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0749D
	je	@@4	;@074A3
	test	byte ptr ds:[PASS_FLAGS], 1	;@074A5
	jne	@@5	;@074AA
	mov	ax, dx	;@074AC
	mov	dx, bx	;@074AE
	jmp	PUBLICDLL_SYMBOL_ITEM	;@074B0
@@4:	mov	es, bx	;@074B3
	call	MARK_PUBLICDLL	;@074B5
	xor	al, al	;@074B8
@@5:	ret	;@074BA
; MAKE_PUBLIC: PUBLIC for the symbol DX: undefined in the first pass the line is marked as a forward
; reference, in a later pass "Undefined symbol"; otherwise MAKE_PUBLIC_BODY.
MAKE_PUBLIC:	test	word ptr ds:[MODE_FLAGS], 1000h	;@074BB
	je	@@1	;@074C1
	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@074C3
	je	@@2	;@074C8
@@1:	mov	bx, dx	;@074CA
	mov	dx, ax	;@074CC
	call	XREF_NOTE_USE	;@074CE
	mov	ax, bx	;@074D1
	call	SYMBOL_KIND	;@074D3
	and	al, 3Fh	;@074D6
	cmp	al, 0	;@074D8
	jne	MAKE_PUBLIC_BODY	;@074DA
	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@074DC
	jne	ERROR_PUBLIC_UNDEFINED	;@074E1
@@2:	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@074E3
	ret	;@074E8
; ERROR_PUBLIC_UNDEFINED, MAKE_PUBLIC_BODY: ERROR_PUBLIC_UNDEFINED: "Undefined symbol" (the symbol
; BX) for PUBLIC or PUBLICDLL of a name still undefined in a later pass. MAKE_PUBLIC_BODY:
; MAKE_PUBLIC for a defined symbol: a label kind with bit 10h, a text macro or an external is
; "Can't make variable public"; else in Ideal mode its object item is added (PUBLIC_SYMBOL_ITEM)
; except in the listing pass (PASS_FLAGS bit 0), in MASM mode the symbol is marked public
; (MARK_PUBLIC). (formerly ERROR_PUBLIC_MODE).
ERROR_PUBLIC_UNDEFINED:	mov	cx, 102Bh	;@074E9
	mov	di, bx	;@074EC
	jmp	ERROR_REPORT	;@074EE
; ERROR_CANT_PUBLIC: "Can't make variable public" (the symbol BX).
ERROR_CANT_PUBLIC:	mov	di, bx	;@074F1
	mov	cx, 1013h	;@074F3
	jmp	ERROR_REPORT	;@074F6
MAKE_PUBLIC_BODY:	test	al, 20h	;@074F9
	je	@@1	;@074FB
	test	al, 10h	;@074FD
	jne	ERROR_CANT_PUBLIC	;@074FF
	jmp	short @@2	;@07501
@@1:	and	al, 1Fh	;@07503
	cmp	al, 1	;@07505
	je	ERROR_CANT_PUBLIC	;@07507
	cmp	al, 9	;@07509
	je	ERROR_CANT_PUBLIC	;@0750B
@@2:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0750D
	je	@@3	;@07513
	test	byte ptr ds:[PASS_FLAGS], 1	;@07515
	jne	@@4	;@0751A
	mov	ax, dx	;@0751C
	mov	dx, bx	;@0751E
	jmp	short PUBLIC_SYMBOL_ITEM	;@07520
@@3:	mov	es, bx	;@07522
	call	MARK_PUBLIC	;@07524
	xor	al, al	;@07527
@@4:	ret	;@07529
; PUBLIC_SYMBOL_ITEM, PUBLICDLL_SYMBOL_ITEM, REFERENCED_SYMBOL_ITEM: the symbol DX's address
; evaluated (SYMBOL_ADDRESS), then its object item added.
PUBLIC_SYMBOL_ITEM:	call	SYMBOL_ADDRESS	;@0752A
	call	ADD_OBJ_PUBLIC	;@0752D
	xor	al, al	;@07530
	ret	;@07532
PUBLICDLL_SYMBOL_ITEM:	call	SYMBOL_ADDRESS	;@07533
	call	ADD_OBJ_PUBLICDLL	;@07536
	xor	al, al	;@07539
	ret	;@0753B
REFERENCED_SYMBOL_ITEM:	call	SYMBOL_ADDRESS	;@0753C
	call	ADD_OBJ_PUBLIC_REF	;@0753F
	xor	al, al	;@07542
	ret	;@07544
; SYMBOL_ADDRESS: the symbol DX evaluated as an operand: DX:AX its offset, CX the object item of
; its segment and BX that of its group (the segment's when it has none), both 0 for an absolute
; value (which must be a plain number); ES = the symbol on return.
SYMBOL_ADDRESS:	push	dx	;@07545
	call	TERM_SYMBOL	;@07546
	pop	cx	;@07549
	call	EVAL_OPERAND	;@0754A
	test	byte ptr es:[OPND_SIZE], 80h	;@0754D
	je	@@2	;@07553
	call	CHECK_NO_REGISTERS	;@07555
	test	byte ptr es:[OPND_FLAGS], 4	;@07558
	je	@@3	;@0755E
	mov	ax, word ptr es:[OPND_SEGMENT]	;@07560
	push	cx	;@07564
	and	ax, ax	;@07565
	je	@@1	;@07567
	mov	es, ax	;@07569
	call	SEGMENT_AND_GROUP	;@0756B
@@1:	mov	bx, cx	;@0756E
	mov	cx, ax	;@07570
	mov	es, word ptr ds:[LEFT_OPERAND]	;@07572
	jmp	short @@4	;@07576
@@2:	call	NEED_SCALAR	;@07578
	call	NEED_ABSOLUTE	;@0757B
@@3:	push	cx	;@0757E
	xor	cx, cx	;@0757F
	xor	bx, bx	;@07581
@@4:	mov	ax, word ptr es:[OPND_VALUE]	;@07583
	mov	dx, word ptr es:[OPND_VALUE_HIGH]	;@07587
	pop	di	;@0758C
	mov	es, di	;@0758D
	ret	;@0758F
; FRAME_ITEM_OPERAND: a frame item (LOCAL, ARG) as a BP-relative operand, defined as an equate.
FRAME_ITEM_OPERAND:	push	ax	;@07590
	push	dx	;@07591
	push	cx	;@07592
	push	di	;@07593
	call	NEW_OPERAND	;@07594
	pop	di	;@07597
	pop	cx	;@07598
	pop	dx	;@07599
	pop	ax	;@0759A
	mov	word ptr es:[OPND_VALUE], ax	;@0759B
	mov	word ptr es:[OPND_VALUE_HIGH], dx	;@0759F
	mov	al, dh	;@075A4
	cbw	;@075A6
	mov	byte ptr es:[OPND_VALUE_TOP], ah	;@075A7
	mov	ax, 46h	;@075AC
	add	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@075AF
	mov	word ptr es:[OPND_BASE], ax	;@075B3
	mov	word ptr es:[OPND_FLAGS], 8040h	;@075B7
	push	bx	;@075BE
	push	di	;@075BF
	push	cx	;@075C0
	call	OPERAND_AS_POINTER	;@075C1
	pop	cx	;@075C4
	pop	di	;@075C5
	pop	bx	;@075C6
	mov	dl, bl	;@075C7
	test	bl, 20h	;@075C9
	je	@@1	;@075CC
	sub	bl, 0A0h	;@075CE
	mov	byte ptr es:[OPND_SIZE], bl	;@075D1
	mov	word ptr es:[OPND_TYPE], di	;@075D6
@@1:	mov	ax, es	;@075DB
	push	ax	;@075DD
	mov	es, cx	;@075DE
	call	CHECK_EQUATE_NAME_2	;@075E0
	pop	ax	;@075E3
	jne	@@2	;@075E4
	call	DEFINE_EQUALS_VALUE	;@075E6
@@2:	xor	al, al	;@075E9
	ret	;@075EB
; NUMBER_EQUALS_VALUE: a new operand holding the number DX:AX, then EQUALS_VALUE: the name CX made
; an "=" equate of it and listed. (formerly NEW_NUMBER_OPERAND).
NUMBER_EQUALS_VALUE:	push	ax	;@075EC
	push	dx	;@075ED
	push	cx	;@075EE
	call	NEW_OPERAND	;@075EF
	pop	cx	;@075F2
	pop	dx	;@075F3
	pop	ax	;@075F4
	mov	word ptr es:[OPND_VALUE], ax	;@075F5
	mov	word ptr es:[OPND_VALUE_HIGH], dx	;@075F9
; EQUALS_VALUE: "=": the expression evaluated and the name made a numeric equate of it.
EQUALS_VALUE:	call	EVAL_OPERAND	;@075FE
	mov	ax, es	;@07601
	push	ax	;@07603
	call	@@2	;@07604
	mov	es, cx	;@07607
	call	CHECK_EQUATE_NAME_2	;@07609
	pop	ax	;@0760C
	jne	@@1	;@0760D
	call	XREF_DEF_IF_LISTING	;@0760F
	call	DEFINE_EQUALS_VALUE	;@07612
@@1:	mov	es, word ptr ds:[LEFT_OPERAND]	;@07615
	call	LIST_EQUATE_IF	;@07619
	xor	al, al	;@0761C
	ret	;@0761E
; NUMERIC_EQU_VALUE: "name EQU expression" once the expression has been evaluated (TRY_EXPRESSION
; in NAMED_EQU; the operand in ES, the name CX): the name made a numeric EQU equate
; (CHECK_EQUATE_NAME, DEFINE_NUMERIC_EQUATE; "=" uses CHECK_EQUATE_NAME_2 and
; DEFINE_EQUALS_VALUE), then listed.
NUMERIC_EQU_VALUE	label	near
	mov	word ptr ds:[LEFT_OPERAND], es	;@0761F
	mov	ax, es	;@07623
	push	ax	;@07625
	call	@@2	;@07626
	mov	es, cx	;@07629
	call	CHECK_EQUATE_NAME	;@0762B
	pop	ax	;@0762E
	jne	@@4	;@0762F
	call	XREF_DEF_IF_LISTING	;@07631
	call	DEFINE_NUMERIC_EQUATE	;@07634
@@4:	mov	es, word ptr ds:[LEFT_OPERAND]	;@07637
	call	LIST_EQUATE_IF	;@0763B
	xor	al, al	;@0763E
	ret	;@07640
@@2:	test	word ptr ds:[MODE_FLAGS], 2000h	;@07641
	je	@@3	;@07647
	ret	;@07649
@@3:	xor	ax, ax	;@0764A
	and	byte ptr es:[OPND_STATE], 8Fh	;@0764C
	mov	word ptr es:[OPND_ASSUME_SEGMENT], ax	;@07652
	mov	word ptr es:[OPND_ASSUME_REG], ax	;@07656
	mov	word ptr es:[OPND_ASSUME_FRAME], ax	;@0765A
	mov	byte ptr es:[OPND_PTR_SIZE], al	;@0765E
	mov	word ptr es:[OPND_PTR_TYPE], ax	;@07662
	ret	;@07666
; ASSUME_ITEM_VALUE: the segment or group a register is assumed to ("Expecting segment or group
; quantity").
ASSUME_ITEM_VALUE:	call	EVAL_OPERAND	;@07667
	mov	es, cx	;@0766A
	call	CHECK_REGISTER_NAME	;@0766C
	jne	@@1	;@0766F
	push	es	;@07671
	mov	es, word ptr ds:[LEFT_OPERAND]	;@07672
	call	CHECK_SEGMENT_QUANTITY	;@07676
	mov	ax, es	;@07679
	pop	es	;@0767B
	call	DEFINE_SEGREG_ASSUME	;@0767C
@@1:	xor	al, al	;@0767F
	ret	;@07681
; END_START_ADDRESS: END's operand, the program's start address.
END_START_ADDRESS:	call	EVAL_OPERAND	;@07682
	call	NEED_POINTER	;@07685
	call	CHECK_NO_REGISTERS	;@07688
	cmp	word ptr es:[OPND_SYMBOL], 0	;@0768B
	jne	NO_START_ADDRESS	;@07691
	mov	bx, word ptr es:[OPND_FRAME]	;@07693
	mov	di, word ptr es:[OPND_SEGMENT]	;@07698
	mov	ax, word ptr es:[OPND_VALUE]	;@0769D
	mov	dx, word ptr es:[OPND_VALUE_HIGH]	;@076A1
	mov	cl, 0FFh	;@076A6
	jmp	NOTE_START_ADDRESS	;@076A8
; NO_START_ADDRESS: END without a start address.
NO_START_ADDRESS:	xor	cl, cl	;@076AB
	jmp	NOTE_START_ADDRESS	;@076AD
; ORG_ADDRESS: ORG's operand: the new location ("Illegal origin address").
ORG_ADDRESS:	call	OPERAND_VALUE_FORM	;@076B0
	call	EVAL_OPERAND	;@076B3
	call	WARN_NEEDS_BRACKETS	;@076B6
	call	CHECK_NO_REGISTERS_2	;@076B9
	cmp	word ptr es:[OPND_SYMBOL], 0	;@076BC
	jne	ERROR_FORWARD_REF	;@076C2
	test	byte ptr es:[OPND_FLAGS], 4	;@076C4
	je	CHECK_TRUNCATION	;@076CA
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@076CC
	cmp	word ptr es:[OPND_SEGMENT], ax	;@076CF
	je	CHECK_TRUNCATION	;@076D4
	mov	cx, 53h	;@076D6
	call	ERROR_REPORT	;@076D9
	jmp	short CHECK_TRUNCATION	;@076DC
; OPERAND_VALUE: the operand ES made final, which must be an absolute plain number: AX its low
; word, CX its high word under Ideal or .386 (MODE_FLAGS 1008h), else 0 after the truncation check
; (CHECK_TRUNCATION); a forward reference is "Illegal forward reference".
OPERAND_VALUE:	call	EVAL_OPERAND	;@076DE
	call	NEED_SCALAR	;@076E1
	call	NEED_ABSOLUTE	;@076E4
	cmp	word ptr es:[OPND_SYMBOL], 0	;@076E7
	je	CHECK_TRUNCATION	;@076ED
; ERROR_FORWARD_REF: "Illegal forward reference".
ERROR_FORWARD_REF:	and	byte ptr ds:[LINE_STATUS_FLAGS], 0FEh	;@076EF
	mov	di, word ptr es:[OPND_SYMBOL]	;@076F4
	mov	cx, 102Dh	;@076F9
	call	ERROR_REPORT	;@076FC
; CHECK_TRUNCATION: the operand's value in AX (low word) and CX: under Ideal or .386 (MODE_FLAGS
; 1008h) CX is the high word, unchecked; otherwise CX = 0 and the warning "32-bit value truncated
; to 16 bits" when the high word is not the sign of the byte above it (OPND_VALUE_TOP).
CHECK_TRUNCATION:	mov	ax, word ptr es:[OPND_VALUE]	;@076FF
	mov	cx, word ptr es:[OPND_VALUE_HIGH]	;@07703
	test	word ptr ds:[MODE_FLAGS], 1008h	;@07708
	jne	@@2	;@0770E
	push	ax	;@07710
	mov	al, byte ptr es:[OPND_VALUE_TOP]	;@07711
	cbw	;@07715
	cmp	ax, cx	;@07716
	je	@@1	;@07718
	mov	cx, 808Fh	;@0771A
	call	ERROR_REPORT	;@0771D
@@1:	xor	cx, cx	;@07720
	pop	ax	;@07722
	ret	;@07723
@@2:	xor	bl, bl	;@07724
	ret	;@07726
; OPERAND_COUNT: OPERAND_VALUE, which must be a positive count (1 for anything else).
OPERAND_COUNT:	call	OPERAND_VALUE	;@07727
	cmp	byte ptr es:[OPND_VALUE_TOP], 0	;@0772A
	jne	@@1	;@07730
	mov	bx, ax	;@07732
	or	bx, cx	;@07734
	je	@@1	;@07736
	ret	;@07738
@@1:	mov	cx, 0Fh	;@07739
	call	ERROR_REPORT	;@0773C
	mov	ax, 1	;@0773F
	xor	cx, cx	;@07742
	ret	;@07744
; TYPE_OPERAND: a type operand (LABEL, PROC): BL its kind, DI the type.
TYPE_OPERAND:	call	EVAL_OPERAND	;@07745
	cmp	word ptr es:[OPND_SYMBOL], 0	;@07748
	jne	ERROR_TYPE_SPECIFIER	;@0774E
	mov	di, word ptr es:[OPND_TYPE]	;@07750
	mov	bl, byte ptr es:[OPND_SIZE]	;@07755
	test	bl, 80h	;@0775A
	je	@@1	;@0775D
	sub	bl, 60h	;@0775F
@@1:	xor	ax, ax	;@07762
	ret	;@07764
; ERROR_TYPE_SPECIFIER: "Missing or illegal type specifier" (forward reference).
ERROR_TYPE_SPECIFIER:	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@07765
	mov	ax, word ptr es:[OPND_SYMBOL]	;@0776A
	je	@@1	;@0776E
	mov	di, ax	;@07770
	mov	cx, 1007h	;@07772
	call	ERROR_REPORT	;@07775
@@1:	xor	bl, bl	;@07778
	xor	di, di	;@0777A
	ret	;@0777C
; EVAL_OPERAND: the operand ES, kept at [55D2h], made final (its value and kind).
EVAL_OPERAND:	mov	word ptr ds:[LEFT_OPERAND], es	;@0777D
	push	cx	;@07781
	call	RESOLVE_OPERAND	;@07782
	pop	cx	;@07785
	ret	;@07786
; CHECK_SEGMENT_QUANTITY: ASSUME's value checked: a register is "Illegal use of register", a
; defined relocatable value that is no segment or group (OPND_RELOC kind 4) is "Expecting segment
; or group quantity", each with its part dropped; a plain number or an undefined symbol passes.
CHECK_SEGMENT_QUANTITY:	test	byte ptr es:[OPND_FLAGS], 44h	;@07787
	jne	@@1	;@0778D
	ret	;@0778F
@@1:	test	byte ptr es:[OPND_FLAGS], 40h	;@07790
	je	@@2	;@07796
	mov	cx, 19h	;@07798
	call	ERROR_CLEAR_REGISTERS	;@0779B
@@2:	test	byte ptr es:[OPND_FLAGS], 4	;@0779E
	je	@@3	;@077A4
	cmp	word ptr es:[OPND_SYMBOL], 0	;@077A6
	jne	@@3	;@077AC
	mov	al, byte ptr es:[OPND_RELOC]	;@077AE
	and	al, 7	;@077B2
	cmp	al, 4	;@077B4
	je	@@3	;@077B6
	mov	cx, 69h	;@077B8
	jmp	ERROR_REPORT_CLEAR	;@077BB
@@3:	ret	;@077BE
; DATA_ITEM_DB, DATA_ITEM_DW, DATA_ITEM_DD, DATA_ITEM_DQ, DATA_ITEM_DF, DATA_ITEM_DT: one item of
; DB (a byte, or a string's bytes), DW, DD, DQ, DF or DT emitted: AX its size in bytes; for an
; address or a PTR-typed value BH its pointer kind (1 near, 2 far, 3 near 32-bit, 4 far 48-bit)
; with BL and DI the type it points to (ITEM_TYPE), kept by the caller in DATA_PTR_TARGET_CODE and
; DATA_PTR_TARGET for the debug pointer type; BH 0 for a plain value.
DATA_ITEM_DB:	call	START_OPERAND_ONLY	;@077BF
	call	NEED_SCALAR	;@077C2
	test	byte ptr es:[OPND_FLAGS], 1	;@077C5
	je	@@4	;@077CB
	call	NEED_ABSOLUTE	;@077CD
	mov	ah, byte ptr es:[OPND_FLAGS]	;@077D0
	and	ah, 2	;@077D5
	mov	es, word ptr es:[OPND_NUMBER_NAME]	;@077D8
	call	SYMBOL_NAME	;@077DD
	call	NUMBER_VALUE	;@077E0
	push	cx	;@077E3
	jcxz	@@3	;@077E4
	cld	;@077E6
@@1:	mov	al, byte ptr [bx]	;@077E7
	inc	bx	;@077E9
	push	bx	;@077EA
	call	EMIT_BYTE	;@077EB
	pop	bx	;@077EE
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@077EF
	je	@@2	;@077F4
	push	bx	;@077F6
	push	cx	;@077F7
	call	FLUSH_EMITTED_ANY	;@077F8
	pop	cx	;@077FB
	pop	bx	;@077FC
	push	bx	;@077FD
	call	CLEAR_EMITTED	;@077FE
	pop	bx	;@07801
@@2:	loop	@@1	;@07802
@@3:	call	FLUSH_EMITTED_ANY	;@07804
	pop	ax	;@07807
	xor	bh, bh	;@07808
	ret	;@0780A
@@4:	call	BYTE_VALUE	;@0780B
	call	EMIT_IMM8	;@0780E
	call	FLUSH_EMITTED_ANY	;@07811
	mov	ax, 1	;@07814
	xor	bh, bh	;@07817
	ret	;@07819
DATA_ITEM_DW:	call	START_ONE_OPERAND	;@0781A
	test	byte ptr es:[OPND_SIZE], 80h	;@0781D
	jne	@@2	;@07823
	call	NEED_SCALAR	;@07825
	call	WORD_VALUE	;@07828
	call	EMIT_IMM16	;@0782B
	push	es	;@0782E
	call	FLUSH_EMITTED_ANY	;@0782F
	pop	es	;@07832
	mov	ax, 2	;@07833
	test	byte ptr es:[OPND_STATE], 40h	;@07836
	jne	@@1	;@0783C
	xor	bh, bh	;@0783E
	ret	;@07840
@@1:	mov	bh, 1	;@07841
	jmp	ITEM_TYPE_OVERRIDE	;@07843
@@2:	call	WORD_ADDRESS_VALUE	;@07846
	call	EMIT_IMM16	;@07849
	push	es	;@0784C
	call	FLUSH_EMITTED_ANY	;@0784D
	pop	es	;@07850
	mov	ax, 2	;@07851
	mov	bh, 1	;@07854
	jmp	ITEM_TYPE	;@07856
; DATA_ITEM_DD: one DD item: a number (or real) as 4 bytes, a 32-bit immediate, or an address: a
; 32-bit offset under 32-bit addressing, else a 16-bit far address; AX = 4, BH the pointer kind
; for the debug type (2 far, 3 near 32-bit; also for a PTR-typed immediate), 0 for a plain value.
DATA_ITEM_DD:	call	START_OPERAND_ONLY	;@07859
	test	byte ptr es:[OPND_STATE], 10h	;@0785C
	jne	@@1	;@07862
	test	byte ptr es:[OPND_SIZE], 80h	;@07864
	jne	@@5	;@0786A
@@1:	call	NEED_SCALAR	;@0786C
	test	byte ptr es:[OPND_FLAGS], 1	;@0786F
	je	@@2	;@07875
	call	NEED_ABSOLUTE	;@07877
	mov	ah, byte ptr es:[OPND_FLAGS]	;@0787A
	and	ah, 2	;@0787F
	mov	es, word ptr es:[OPND_NUMBER_NAME]	;@07882
	call	SYMBOL_NAME	;@07887
	call	NUMBER_VALUE_DWORD	;@0788A
	mov	es, word ptr ds:[LEFT_OPERAND]	;@0788D
	call	EMIT_4_BYTES	;@07891
	call	FLUSH_EMITTED_ANY	;@07894
	mov	ax, 4	;@07897
	xor	bh, bh	;@0789A
	ret	;@0789C
@@2:	call	CHECK_NO_REGISTERS_2	;@0789D
	call	EMIT_IMM32	;@078A0
	push	es	;@078A3
	call	FLUSH_EMITTED_ANY	;@078A4
	pop	es	;@078A7
	test	byte ptr es:[OPND_STATE], 40h	;@078A8
	jne	@@3	;@078AE
	mov	ax, 4	;@078B0
	xor	bh, bh	;@078B3
	ret	;@078B5
@@3:	call	IS_32BIT_OPERAND	;@078B6
	mov	bh, 2	;@078B9
	jae	@@4	;@078BB
	mov	bh, 3	;@078BD
@@4:	mov	ax, 4	;@078BF
	jmp	ITEM_TYPE_OVERRIDE	;@078C2
@@5:	call	RESOLVE_OPERAND	;@078C5
	call	IS_32BIT_ADDRESSING	;@078C8
	jae	@@6	;@078CB
	call	DWORD_ADDRESS_VALUE	;@078CD
	call	EMIT_IMM32	;@078D0
	push	es	;@078D3
	call	FLUSH_EMITTED_ANY	;@078D4
	pop	es	;@078D7
	mov	ax, 4	;@078D8
	mov	bh, 3	;@078DB
	jmp	ITEM_TYPE	;@078DD
@@6:	call	FAR16_OFFSET_VALUE	;@078E0
	call	EMIT_FAR_16	;@078E3
	push	es	;@078E6
	call	FLUSH_EMITTED_ANY	;@078E7
	pop	es	;@078EA
	mov	ax, 4	;@078EB
	mov	bh, 2	;@078EE
	jmp	ITEM_TYPE	;@078F0
; DATA_ITEM_DQ: one DQ item: a number (or real) as 8 bytes, or an immediate value; AX = 8.
DATA_ITEM_DQ:	call	START_OPERAND_ONLY	;@078F3
	call	NEED_SCALAR	;@078F6
	test	byte ptr es:[OPND_FLAGS], 1	;@078F9
	je	@@1	;@078FF
	call	NEED_ABSOLUTE	;@07901
	mov	ah, byte ptr es:[OPND_FLAGS]	;@07904
	and	ah, 2	;@07909
	mov	es, word ptr es:[OPND_NUMBER_NAME]	;@0790C
	call	SYMBOL_NAME	;@07911
	call	NUMBER_VALUE_QWORD	;@07914
	mov	es, word ptr ds:[LEFT_OPERAND]	;@07917
	call	EMIT_8_BYTES	;@0791B
	call	FLUSH_EMITTED_ANY	;@0791E
	mov	ax, 8	;@07921
	xor	bh, bh	;@07924
	ret	;@07926
@@1:	call	CHECK_NO_REGISTERS_2	;@07927
	call	EMIT_QWORD_ADDRESS	;@0792A
	call	FLUSH_EMITTED_ANY	;@0792D
	mov	ax, 8	;@07930
	xor	bh, bh	;@07933
	ret	;@07935
; DATA_ITEM_DF: one DF item: a number as 6 bytes, an immediate value, or a 48-bit far address; AX =
; 6, BH the
; address kind for the debug type.
DATA_ITEM_DF:	call	START_OPERAND_ONLY	;@07936
	test	byte ptr es:[OPND_STATE], 10h	;@07939
	jne	@@1	;@0793F
	test	byte ptr es:[OPND_SIZE], 80h	;@07941
	jne	@@4	;@07947
@@1:	call	NEED_SCALAR	;@07949
	test	byte ptr es:[OPND_FLAGS], 1	;@0794C
	je	@@2	;@07952
	call	NEED_ABSOLUTE	;@07954
	mov	ah, byte ptr es:[OPND_FLAGS]	;@07957
	and	ah, 2	;@0795C
	mov	es, word ptr es:[OPND_NUMBER_NAME]	;@0795F
	call	SYMBOL_NAME	;@07964
	call	NUMBER_VALUE_PWORD	;@07967
	mov	es, word ptr ds:[LEFT_OPERAND]	;@0796A
	call	EMIT_6_BYTES	;@0796E
	call	FLUSH_EMITTED_ANY	;@07971
	mov	ax, 6	;@07974
	xor	bh, bh	;@07977
	ret	;@07979
@@2:	call	CHECK_NO_REGISTERS_2	;@0797A
	call	EMIT_PWORD_ADDRESS	;@0797D
	push	es	;@07980
	call	FLUSH_EMITTED_ANY	;@07981
	pop	es	;@07984
	mov	ax, 6	;@07985
	test	byte ptr es:[OPND_STATE], 40h	;@07988
	jne	@@3	;@0798E
	xor	bh, bh	;@07990
	ret	;@07992
@@3:	mov	bh, 4	;@07993
	jmp	short ITEM_TYPE_OVERRIDE	;@07995
@@4:	call	CHECK_NO_REGISTERS	;@07997
	call	EMIT_FAR_32	;@0799A
	push	es	;@0799D
	call	FLUSH_EMITTED_ANY	;@0799E
	pop	es	;@079A1
	mov	ax, 6	;@079A2
	mov	bh, 4	;@079A5
	jmp	short ITEM_TYPE	;@079A7
; DATA_ITEM_DT: one DT item: a number (or real) as 10 bytes, or an immediate value; AX = 10.
DATA_ITEM_DT:	call	START_OPERAND_ONLY	;@079A9
	call	NEED_SCALAR	;@079AC
	test	byte ptr es:[OPND_FLAGS], 1	;@079AF
	je	@@1	;@079B5
	call	NEED_ABSOLUTE	;@079B7
	mov	ah, byte ptr es:[OPND_FLAGS]	;@079BA
	and	ah, 2	;@079BF
	mov	es, word ptr es:[OPND_NUMBER_NAME]	;@079C2
	call	SYMBOL_NAME	;@079C7
	call	NUMBER_VALUE_TBYTE	;@079CA
	mov	es, word ptr ds:[LEFT_OPERAND]	;@079CD
	call	EMIT_10_BYTES	;@079D1
	call	FLUSH_EMITTED_ANY	;@079D4
	mov	ax, 0Ah	;@079D7
	xor	bh, bh	;@079DA
	ret	;@079DC
@@1:	call	CHECK_NO_REGISTERS_2	;@079DD
	call	EMIT_TBYTE_ADDRESS	;@079E0
	call	FLUSH_EMITTED_ANY	;@079E3
	mov	ax, 0Ah	;@079E6
	xor	bh, bh	;@079E9
	ret	;@079EB
; ITEM_TYPE_OVERRIDE, ITEM_TYPE: a data item's target type for its debug pointer type: BL the type
; code (the size code less 60h) and DI the type, from its PTR type (OPND_PTR_SIZE, OPND_PTR_TYPE)
; or from its own (OPND_SIZE, OPND_TYPE).
ITEM_TYPE_OVERRIDE:	mov	bl, byte ptr es:[OPND_PTR_SIZE]	;@079EC
	sub	bl, 60h	;@079F1
	mov	di, word ptr es:[OPND_PTR_TYPE]	;@079F4
	ret	;@079F9
ITEM_TYPE:	mov	bl, byte ptr es:[OPND_SIZE]	;@079FA
	sub	bl, 60h	;@079FF
	mov	di, word ptr es:[OPND_TYPE]	;@07A02
	ret	;@07A07
; RESERVE_1, RESERVE_2, RESERVE_4, RESERVE_6, RESERVE_8, RESERVE_10: a "?" value of DB, DW, DD,
; DF/DP, DQ or DT.
RESERVE_1:	mov	ax, 1	;@07A08
	xor	cx, cx	;@07A0B
	push	ax	;@07A0D
	call	RESERVE_BYTES	;@07A0E
	pop	ax	;@07A11
	mov	cx, 0	;@07A12
	ret	;@07A15
RESERVE_2:	mov	ax, 2	;@07A16
	xor	cx, cx	;@07A19
	push	ax	;@07A1B
	call	RESERVE_BYTES	;@07A1C
	pop	ax	;@07A1F
	mov	cx, 0	;@07A20
	ret	;@07A23
RESERVE_4:	mov	ax, 4	;@07A24
	xor	cx, cx	;@07A27
	push	ax	;@07A29
	call	RESERVE_BYTES	;@07A2A
	pop	ax	;@07A2D
	mov	cx, 0	;@07A2E
	ret	;@07A31
RESERVE_6:	mov	ax, 6	;@07A32
	xor	cx, cx	;@07A35
	push	ax	;@07A37
	call	RESERVE_BYTES	;@07A38
	pop	ax	;@07A3B
	mov	cx, 0	;@07A3C
	ret	;@07A3F
RESERVE_8:	mov	ax, 8	;@07A40
	xor	cx, cx	;@07A43
	push	ax	;@07A45
	call	RESERVE_BYTES	;@07A46
	pop	ax	;@07A49
	mov	cx, 0	;@07A4A
	ret	;@07A4D
RESERVE_10:	mov	ax, 0Ah	;@07A4E
	xor	cx, cx	;@07A51
	push	ax	;@07A53
	call	RESERVE_BYTES	;@07A54
	pop	ax	;@07A57
	mov	cx, 0	;@07A58
	ret	;@07A5B
; EMIT_OPCODE: an instruction of one byte, CL: emitted on a line of its own.
EMIT_OPCODE:	call	CLEAR_EMITTED	;@07A5C
	mov	al, cl	;@07A5F
	call	EMIT_BYTE	;@07A61
	jmp	FLUSH_EMITTED_ANY	;@07A64
; EMIT_FWAIT: FWAIT (9Bh); in emulation mode (MODE_FLAGS 40h, EMUL or /e) NOP and FWAIT (90h 9Bh)
; with the emulator's fixup (FIWRQQ).
EMIT_FWAIT:	call	CLEAR_EMITTED	;@07A67
	test	word ptr ds:[MODE_FLAGS], 40h	;@07A6A
	jne	@@1	;@07A70
	mov	al, 9Bh	;@07A72
	call	EMIT_BYTE	;@07A74
	jmp	FLUSH_EMITTED	;@07A77
@@1:	mov	di, REGISTER_SYMBOLS+64h	;@07A7A
	call	EMULATOR_FIXUP	;@07A7D
	mov	al, 90h	;@07A80
	call	EMIT_BYTE	;@07A82
	mov	al, 9Bh	;@07A85
	call	EMIT_BYTE	;@07A87
	jmp	FLUSH_EMITTED	;@07A8A
; FPU_TBYTE_OPERAND: an FPU instruction with one TBYTE memory operand (not immediate) encoded.
FPU_TBYTE_OPERAND:	call	START_ONE_OPERAND	;@07A8D
	call	WARN_NEEDS_BRACKETS	;@07A90
	call	SIZE_TBYTE	;@07A93
	call	ERROR_IMMEDIATE	;@07A96
	call	EMIT_FPU_OPCODE	;@07A99
	jmp	FLUSH_EMITTED	;@07A9C
; FPU_MEMORY_OPERAND: an FPU instruction with one memory operand (not immediate), FWAIT first when
; CL bit 4 asks.
FPU_MEMORY_OPERAND:	call	START_ONE_OPERAND	;@07A9F
	call	WARN_NEEDS_BRACKETS	;@07AA2
	call	ERROR_IMMEDIATE	;@07AA5
	test	cl, 10h	;@07AA8
	je	@@1	;@07AAB
	call	EMIT_FWAIT_IF	;@07AAD
@@1:	call	EMIT_FPU_OPCODE	;@07AB0
	jmp	FLUSH_EMITTED	;@07AB3
; FPU_MEMORY_NOWAIT: a coprocessor memory block operand (environment, state) with no wait: error
; under /e, the opcode CH.
FPU_MEMORY_NOWAIT:	call	START_ONE_OPERAND	;@07AB6
	call	WARN_NEEDS_BRACKETS	;@07AB9
	call	ERROR_IMMEDIATE	;@07ABC
	call	ERROR_CANT_EMULATE	;@07ABF
	call	EMIT_OPCODE_CH	;@07AC2
	jmp	FLUSH_EMITTED	;@07AC5
; ENC_FNSTSW: the encoder of FNSTSW: a word operand ("Can't emulate" under emulation); FNSTSW AX
; as DF E0 when MODE_FLAGS 400h is set (287 or later, inferred); otherwise a memory word with the
; opcode CH and no FWAIT.
ENC_FNSTSW:	call	START_ONE_OPERAND	;@07AC8
	call	WARN_NEEDS_BRACKETS	;@07ACB
	call	SIZE_WORD	;@07ACE
	call	ERROR_CANT_EMULATE	;@07AD1
	test	word ptr ds:[MODE_FLAGS], 400h	;@07AD4
	je	@@1	;@07ADA
	mov	al, byte ptr es:[OPND_FLAGS]	;@07ADC
	and	al, 0C0h	;@07AE0
	xor	al, 40h	;@07AE2
	jne	@@1	;@07AE4
	mov	ax, word ptr es:[OPND_BASE]	;@07AE6
	cmp	ax, word ptr ds:[REGISTER_SYMBOLS+60]	; "AX"	;@07AEA
	jne	@@1	;@07AEE
	call	NEED_REGISTER	;@07AF0
	mov	al, 0DFh	;@07AF3
	call	EMIT_BYTE	;@07AF5
	mov	al, 0E0h	;@07AF8
	call	EMIT_BYTE	;@07AFA
	jmp	FLUSH_EMITTED	;@07AFD
@@1:	call	ERROR_IMMEDIATE	;@07B00
	call	EMIT_OPCODE_CH	;@07B03
	jmp	FLUSH_EMITTED	;@07B06
; ENC_FSTSW: the encoder of FSTSW: a word operand; with MODE_FLAGS 400h (287 or later, inferred)
; FSTSW AX is 9B DF E0 (with the emulator's fixup under emulation) and a memory word gets an
; explicit FWAIT (none under emulation) before EMIT_FPU_OPCODE; without it only the memory form,
; EMIT_FPU_OPCODE supplying the FWAIT.
ENC_FSTSW:	call	START_ONE_OPERAND	;@07B09
	call	WARN_NEEDS_BRACKETS	;@07B0C
	call	SIZE_WORD	;@07B0F
	test	word ptr ds:[MODE_FLAGS], 400h	;@07B12
	je	@@4	;@07B18
	mov	al, byte ptr es:[OPND_FLAGS]	;@07B1A
	and	al, 0C0h	;@07B1E
	xor	al, 40h	;@07B20
	jne	@@2	;@07B22
	mov	ax, word ptr es:[OPND_BASE]	;@07B24
	cmp	ax, word ptr ds:[REGISTER_SYMBOLS+60]	; "AX"	;@07B28
	jne	@@3	;@07B2C
	call	NEED_REGISTER	;@07B2E
	test	word ptr ds:[MODE_FLAGS], 40h	;@07B31
	je	@@1	;@07B37
	mov	di, REGISTER_SYMBOLS+66h	;@07B39
	call	EMULATOR_FIXUP	;@07B3C
@@1:	mov	al, 9Bh	;@07B3F
	call	EMIT_BYTE	;@07B41
	mov	al, 0DFh	;@07B44
	call	EMIT_BYTE	;@07B46
	mov	al, 0E0h	;@07B49
	call	EMIT_BYTE	;@07B4B
	jmp	FLUSH_EMITTED	;@07B4E
@@2:	test	word ptr ds:[MODE_FLAGS], 40h	;@07B51
	jne	@@4	;@07B57
@@3:	mov	al, 9Bh	;@07B59
	call	EMIT_BYTE	;@07B5B
@@4:	call	ERROR_IMMEDIATE	;@07B5E
	call	EMIT_FPU_OPCODE	;@07B61
	jmp	FLUSH_EMITTED	;@07B64
; FPU_WORD_OPERAND: a coprocessor word operand (control or status word): made a word, FWAIT first
; when CL bit 4 is set.
FPU_WORD_OPERAND:	call	START_ONE_OPERAND	;@07B67
	call	WARN_NEEDS_BRACKETS	;@07B6A
	call	SIZE_WORD	;@07B6D
	call	ERROR_IMMEDIATE	;@07B70
	test	cl, 10h	;@07B73
	je	@@1	;@07B76
	call	EMIT_FWAIT_IF	;@07B78
@@1:	call	EMIT_FPU_OPCODE	;@07B7B
	jmp	FLUSH_EMITTED	;@07B7E
; FPU_WORD_NOWAIT: a coprocessor word operand with no wait: made a word, error under /e, the opcode
; CH with no FWAIT.
FPU_WORD_NOWAIT:	call	START_ONE_OPERAND	;@07B81
	call	WARN_NEEDS_BRACKETS	;@07B84
	call	SIZE_WORD	;@07B87
	call	ERROR_IMMEDIATE	;@07B8A
	call	ERROR_CANT_EMULATE	;@07B8D
	call	EMIT_OPCODE_CH	;@07B90
	jmp	FLUSH_EMITTED	;@07B93
; FPU_REAL_OPERAND, FPU_LOAD_STORE_REAL, FPU_INTEGER_LOAD_STORE, FPU_INTEGER_OPERAND,
; FPU_TBYTE_OPERAND, FPU_WORD_OPERAND, FPU_WORD_NOWAIT, FPU_MEMORY_OPERAND, FPU_MEMORY_NOWAIT: the
; coprocessor encoders' operand forms: a doubleword or quadword real; a real or ten bytes (FLD,
; FSTP; ten bytes use opcode DBh); an integer of a word to a quadword (FILD, FISTP); a word or
; doubleword integer; ten bytes (FBLD, FBSTP); a word (control/status word), with or without the
; wait; a memory block (environment, state), with or without the wait.
FPU_REAL_OPERAND:	call	START_ONE_OPERAND	;@07B96
	call	WARN_NEEDS_BRACKETS	;@07B99
	call	NEED_REAL_SIZE	;@07B9C
	call	ERROR_IMMEDIATE	;@07B9F
	call	EMIT_FPU_SIZED	;@07BA2
	jmp	FLUSH_EMITTED	;@07BA5
FPU_LOAD_STORE_REAL:	call	START_ONE_OPERAND	;@07BA8
	call	WARN_NEEDS_BRACKETS	;@07BAB
	call	NEED_REAL_OR_TBYTE	;@07BAE
	call	ERROR_IMMEDIATE	;@07BB1
	cmp	byte ptr es:[OPND_SIZE], 6	;@07BB4
	jne	@@1	;@07BBA
	mov	ch, 0DBh	;@07BBC
	call	EMIT_FPU_OPCODE	;@07BBE
	jmp	FLUSH_EMITTED	;@07BC1
@@1:	mov	cl, ch	;@07BC4
	mov	ch, 0D9h	;@07BC6
	call	EMIT_FPU_SIZED	;@07BC8
	jmp	FLUSH_EMITTED	;@07BCB
FPU_INTEGER_LOAD_STORE:	call	START_ONE_OPERAND	;@07BCE
	call	WARN_NEEDS_BRACKETS	;@07BD1
	call	NEED_INTEGER_SIZE	;@07BD4
	call	ERROR_IMMEDIATE	;@07BD7
	cmp	byte ptr es:[OPND_SIZE], 4	;@07BDA
	jne	@@1	;@07BE0
	mov	ch, 0DBh	;@07BE2
	call	EMIT_FPU_SIZED	;@07BE4
	jmp	FLUSH_EMITTED	;@07BE7
@@1:	mov	cl, ch	;@07BEA
	mov	ch, 0DBh	;@07BEC
	call	EMIT_FPU_SIZED	;@07BEE
	jmp	FLUSH_EMITTED	;@07BF1
FPU_INTEGER_OPERAND:	call	START_ONE_OPERAND	;@07BF4
	call	WARN_NEEDS_BRACKETS	;@07BF7
	call	NEED_WORD_OR_DWORD	;@07BFA
	call	ERROR_IMMEDIATE	;@07BFD
	call	EMIT_FPU_SIZED	;@07C00
	jmp	FLUSH_EMITTED	;@07C03
; FPU_NO_OPERANDS_BODY: a coprocessor instruction without memory operand, the two opcode bytes CH,
; CL (the no-operand instructions, and the forms with ST(1) implied): under /e the emulator's
; fixup (slot 5650h) and an FWAIT; otherwise an FWAIT, left out when a 287 or 387 is selected
; (MODE_FLAGS 400h, set by .287 and .387 and also by .286 and later) except for the DBh group
; (FCLEX, FDISI, FENI, FINIT, FSETPM), which always gets one; then CH and CL on a line of their
; own.
FPU_NO_OPERANDS_BODY:	call	CLEAR_EMITTED	;@07C06
	test	word ptr ds:[MODE_FLAGS], 40h	;@07C09
	je	@@1	;@07C0F
	mov	di, REGISTER_SYMBOLS+66h	;@07C11
	call	EMULATOR_FIXUP	;@07C14
	jmp	short @@2	;@07C17
@@1:	cmp	ch, 0DBh	;@07C19
	je	@@2	;@07C1C
	test	word ptr ds:[MODE_FLAGS], 400h	;@07C1E
	jne	@@3	;@07C24
@@2:	mov	al, 9Bh	;@07C26
	call	EMIT_BYTE	;@07C28
@@3:	mov	al, ch	;@07C2B
	call	EMIT_BYTE	;@07C2D
	mov	al, cl	;@07C30
	call	EMIT_BYTE	;@07C32
	jmp	FLUSH_EMITTED	;@07C35
; EMIT_CH_CL: the opcode bytes CH, CL on a line of their own.
EMIT_CH_CL:	call	CLEAR_EMITTED	;@07C38
	mov	al, ch	;@07C3B
	call	EMIT_BYTE	;@07C3D
	mov	al, cl	;@07C40
	call	EMIT_BYTE	;@07C42
	jmp	FLUSH_EMITTED	;@07C45
; FPU_ONE_OPERAND, FPU_TWO_OPERANDS, FPU_TWO_OPERANDS_BODY: FPU instructions with one or two stack
; registers.
FPU_ONE_OPERAND:	call	START_ONE_OPERAND	;@07C48
	call	ERROR_NOT_SCALAR	;@07C4B
	call	FPU_REGISTER_NUMBER	;@07C4E
	call	EMIT_FPU_REGISTER_FORM	;@07C51
	jmp	FLUSH_EMITTED	;@07C54
; ENC_FPU_POP_BODY: the encoding ENC_FPU_POP chooses (its operands checked, the bytes emitted).
ENC_FPU_POP_BODY:	call	START_TWO_OPERANDS	;@07C57
	call	ERROR_NOT_SCALAR	;@07C5A
	call	FPU_REGISTER_NUMBER	;@07C5D
	mov	dh, cl	;@07C60
	push	dx	;@07C62
	cmp	byte ptr es:[OPND_VALUE], 0	;@07C63
	je	FPU_TWO_OPERANDS_BODY	;@07C69
	mov	ax, 22h	;@07C6B
	call	ERROR_REPORT_AX	;@07C6E
	mov	byte ptr es:[OPND_VALUE], 0	;@07C71
	jmp	short FPU_TWO_OPERANDS_BODY	;@07C77
FPU_TWO_OPERANDS:	push	dx	;@07C79
	call	START_TWO_OPERANDS	;@07C7A
	call	ERROR_NOT_SCALAR	;@07C7D
	call	FPU_REGISTER_NUMBER	;@07C80
FPU_TWO_OPERANDS_BODY:	mov	es, word ptr ds:[LEFT_OPERAND]	;@07C83
	call	ERROR_NOT_SCALAR	;@07C87
	call	FPU_REGISTER_NUMBER	;@07C8A
	pop	dx	;@07C8D
	cmp	byte ptr es:[OPND_VALUE], 0	;@07C8E
	je	@@1	;@07C94
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@07C96
	cmp	byte ptr es:[OPND_VALUE], 0	;@07C9A
	jne	@@2	;@07CA0
	or	ch, 4	;@07CA2
	mov	dh, cl	;@07CA5
	mov	es, word ptr ds:[LEFT_OPERAND]	;@07CA7
	mov	al, byte ptr es:[OPND_VALUE]	;@07CAB
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@07CAF
	mov	byte ptr es:[OPND_VALUE], al	;@07CB3
@@1:	mov	cl, dh	;@07CB7
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@07CB9
	call	EMIT_FPU_REGISTER_FORM	;@07CBD
	jmp	FLUSH_EMITTED	;@07CC0
@@2:	mov	ax, 22h	;@07CC3
	call	ERROR_REPORT_AX	;@07CC6
	jmp	FLUSH_EMITTED	;@07CC9
; ERROR_CANT_EMULATE: under /e, "Can't emulate 8087 instruction".
ERROR_CANT_EMULATE:	test	word ptr ds:[MODE_FLAGS], 40h	;@07CCC
	jne	@@1	;@07CD2
	ret	;@07CD4
@@1:	mov	ax, 55h	;@07CD5
	jmp	ERROR_REPORT_AX	;@07CD8
; EMIT_FWAIT_IF: an FWAIT (9Bh) only when a 287 or 387 is selected (MODE_FLAGS 400h, set by .287
; and .387 and also by .286 and later) and not under /e: there EMIT_FPU_OPCODE leaves its own
; FWAIT out (08F02), so the instructions whose CL bit 4 asks for a wait (FPU_MEMORY_OPERAND,
; FPU_WORD_OPERAND) get one this way.
EMIT_FWAIT_IF:	test	word ptr ds:[MODE_FLAGS], 400h	;@07CDB
	je	@@1	;@07CE1
	test	word ptr ds:[MODE_FLAGS], 40h	;@07CE3
	jne	@@1	;@07CE9
	mov	al, 9Bh	;@07CEB
	jmp	EMIT_BYTE	;@07CED
@@1:	ret	;@07CF0
; ENC_LOOP_BODY: the body of ENC_LOOP.
ENC_LOOP_BODY:	call	START_ONE_OPERAND	;@07CF1
	call	NEED_CODE_TARGET	;@07CF4
	jmp	short LOOP_EMIT	;@07CF7
; ENC_LOOP_16_BODY: the encoding ENC_LOOP_16 chooses (its operands checked, the bytes emitted).
ENC_LOOP_16_BODY:	call	START_ONE_OPERAND	;@07CF9
	call	NEED_CODE_TARGET	;@07CFC
	call	EMIT_ADSIZE_16	;@07CFF
	jmp	short LOOP_EMIT	;@07D02
; ENC_LOOP_32_BODY: the encoding ENC_LOOP_32 chooses (its operands checked, the bytes emitted).
ENC_LOOP_32_BODY:	call	START_ONE_OPERAND	;@07D04
	call	NEED_CODE_TARGET	;@07D07
	call	EMIT_ADSIZE_32	;@07D0A
; LOOP_EMIT: emit the loop or JCXZ instruction CL to the target ES: a short jump, unless JUMPS is
; on (MODE_FLAGS 1) and the target is not SHORT (kind 87h). Then a far target (kind 89h) that
; JUMP_WITHIN_SEGMENT does not place in this segment (always so without SMART) gets CL with
; displacement 2, a short JMP over the next instruction, and a far JMP (EAh), whatever its
; distance; any other target that SHORT_JUMP_REACHES finds out of short range gets the same with a
; near JMP (E9h); the rest keep the short jump.
LOOP_EMIT:	test	word ptr ds:[MODE_FLAGS], 1	;@07D0D
	je	@@2	;@07D13
	mov	al, byte ptr es:[OPND_SIZE]	;@07D15
	cmp	al, 87h	;@07D19
	je	@@2	;@07D1B
	cmp	al, 89h	;@07D1D
	jne	@@1	;@07D1F
	call	JUMP_WITHIN_SEGMENT	;@07D21
	jae	@@1	;@07D24
	mov	al, cl	;@07D26
	call	EMIT_BYTE	;@07D28
	mov	al, 2	;@07D2B
	call	EMIT_BYTE	;@07D2D
	mov	al, 0EBh	;@07D30
	call	EMIT_BYTE	;@07D32
	call	OPERAND_ADDRESS_SIZE	;@07D35
	add	al, 3	;@07D38
	call	EMIT_BYTE	;@07D3A
	mov	cl, 0EAh	;@07D3D
	call	EMIT_FAR_DIRECT	;@07D3F
	jmp	FLUSH_EMITTED	;@07D42
@@1:	call	SHORT_JUMP_REACHES	;@07D45
	jae	@@2	;@07D48
	mov	al, cl	;@07D4A
	call	EMIT_BYTE	;@07D4C
	mov	al, 2	;@07D4F
	call	EMIT_BYTE	;@07D51
	mov	al, 0EBh	;@07D54
	call	EMIT_BYTE	;@07D56
	call	OPERAND_ADDRESS_SIZE	;@07D59
	inc	al	;@07D5C
	call	EMIT_BYTE	;@07D5E
	mov	cl, 0E9h	;@07D61
	call	EMIT_RELATIVE_JUMP	;@07D63
	jmp	FLUSH_EMITTED	;@07D66
@@2:	call	EMIT_SHORT_JUMP	;@07D69
	jmp	FLUSH_EMITTED	;@07D6C
; ENC_JCC_BODY: the encoding ENC_JCC chooses (its operands checked, the bytes emitted).
ENC_JCC_BODY:	call	START_ONE_OPERAND	;@07D6F
	call	NEED_CODE_TARGET	;@07D72
	test	word ptr ds:[MODE_FLAGS], 9	;@07D75
	je	@@1	;@07D7B
	mov	al, byte ptr es:[OPND_SIZE]	;@07D7D
	cmp	al, 87h	;@07D81
	je	@@1	;@07D83
	cmp	al, 89h	;@07D85
	jne	@@2	;@07D87
	call	JUMP_WITHIN_SEGMENT	;@07D89
	jae	@@2	;@07D8C
	mov	al, cl	;@07D8E
	xor	al, 1	;@07D90
	call	EMIT_BYTE	;@07D92
	call	OPERAND_ADDRESS_SIZE	;@07D95
	add	al, 3	;@07D98
	call	EMIT_BYTE	;@07D9A
	mov	cl, 0EAh	;@07D9D
	call	EMIT_FAR_DIRECT	;@07D9F
	jmp	FLUSH_EMITTED	;@07DA2
@@1:	call	EMIT_SHORT_JUMP	;@07DA5
	jmp	FLUSH_EMITTED	;@07DA8
@@2:	call	SHORT_JUMP_REACHES	;@07DAB
	jae	@@1	;@07DAE
	test	word ptr ds:[MODE_FLAGS], 8	;@07DB0
	jne	@@3	;@07DB6
	mov	al, cl	;@07DB8
	xor	al, 1	;@07DBA
	call	EMIT_BYTE	;@07DBC
	call	OPERAND_ADDRESS_SIZE	;@07DBF
	inc	al	;@07DC2
	call	EMIT_BYTE	;@07DC4
	mov	cl, 0E9h	;@07DC7
	call	EMIT_RELATIVE_JUMP	;@07DC9
	jmp	FLUSH_EMITTED	;@07DCC
@@3:	mov	al, 0Fh	;@07DCF
	call	EMIT_BYTE	;@07DD1
; JCC_NEAR_386: a 386 near conditional jump (0F 8x).
JCC_NEAR_386:	xor	cl, 0F0h	;@07DD4
	call	EMIT_RELATIVE_JUMP	;@07DD7
	jmp	FLUSH_EMITTED	;@07DDA
; ENC_JMP: the encoder of JMP.
ENC_JMP:	call	START_ONE_OPERAND	;@07DDD
	test	byte ptr es:[OPND_FLAGS], 80h	;@07DE0
	jne	@@1	;@07DE6
	call	JMP_TARGET_KIND	;@07DE8
	jae	@@2	;@07DEB
@@1:	call	WARN_NEEDS_BRACKETS	;@07DED
	call	NEED_JUMP_SIZE	;@07DF0
	call	NEED_REG_OR_MEMORY	;@07DF3
	mov	cl, 20h	;@07DF6
	call	INDIRECT_JUMP_FORM	;@07DF8
	jmp	FLUSH_EMITTED	;@07DFB
@@2:	mov	al, byte ptr es:[OPND_SIZE]	;@07DFE
	cmp	al, 87h	;@07E02
	je	@@5	;@07E04
	cmp	al, 89h	;@07E06
	jne	@@4	;@07E08
	test	word ptr ds:[MODE_FLAGS], 2000h	;@07E0A
	mov	bx, offset JUMP_WITHIN_SEGMENT_2	;@07E10
	je	@@3	;@07E13
	mov	bx, offset JUMP_WITHIN_SEGMENT	;@07E15
@@3:	call	bx	;@07E18
	jae	@@4	;@07E1A
	mov	cl, 0EAh	;@07E1C
	call	EMIT_FAR_DIRECT	;@07E1E
	jmp	FLUSH_EMITTED	;@07E21
@@4:	call	SHORT_JUMP_REACHES	;@07E24
	jae	@@5	;@07E27
	mov	cl, 0E9h	;@07E29
	call	EMIT_RELATIVE_JUMP	;@07E2B
	jmp	FLUSH_EMITTED	;@07E2E
@@5:	mov	cl, 0EBh	;@07E31
	call	EMIT_SHORT_JUMP	;@07E33
	jmp	FLUSH_EMITTED	;@07E36
; ENC_CALL: the encoder of CALL (from INS_CALL): an operand in memory, or one CALL_TARGET_KIND
; sends the indirect way, is checked (WARN_NEEDS_BRACKETS, NEED_JUMP_SIZE: a word, doubleword or
; quadword, or six bytes under .386) and emitted as FFh /2 or /3 (INDIRECT_JUMP_FORM, CL = 10h); a
; far label (kind 89h) gives a far CALL (9Ah), or under SMART with the target in this segment
; (JUMP_WITHIN_SEGMENT) PUSH CS (0Eh) and a near CALL; any other label a near CALL (E8h).
; (formerly ENC_CALL_INDIRECT).
ENC_CALL:	call	START_ONE_OPERAND	;@07E39
	test	byte ptr es:[OPND_FLAGS], 80h	;@07E3C
	jne	@@1	;@07E42
	call	CALL_TARGET_KIND	;@07E44
	jae	@@2	;@07E47
@@1:	call	WARN_NEEDS_BRACKETS	;@07E49
	call	NEED_JUMP_SIZE	;@07E4C
	call	NEED_REG_OR_MEMORY	;@07E4F
	mov	cl, 10h	;@07E52
	call	INDIRECT_JUMP_FORM	;@07E54
	jmp	FLUSH_EMITTED	;@07E57
@@2:	cmp	byte ptr es:[OPND_SIZE], 89h	;@07E5A
	jne	@@4	;@07E60
	call	JUMP_WITHIN_SEGMENT	;@07E62
	jae	@@3	;@07E65
	mov	cl, 9Ah	;@07E67
	call	EMIT_FAR_DIRECT	;@07E69
	jmp	FLUSH_EMITTED	;@07E6C
@@3:	mov	al, 0Eh	;@07E6F
	call	EMIT_BYTE	;@07E71
@@4:	mov	cl, 0E8h	;@07E74
	call	EMIT_RELATIVE_JUMP	;@07E76
	jmp	FLUSH_EMITTED	;@07E79
; ENC_IN_OUT: the encoder of IN, OUT.
ENC_IN_OUT:	call	START_TWO_OPERANDS	;@07E7C
	mov	es, word ptr ds:[LEFT_OPERAND]	;@07E7F
	call	ERROR_NOT_SCALAR	;@07E83
	call	NEED_REGISTER_SIZE	;@07E86
	call	NEED_REGISTER	;@07E89
	test	byte ptr es:[OPND_FLAGS], 40h	;@07E8C
	je	@@4	;@07E92
	mov	ax, word ptr es:[OPND_BASE]	;@07E94
	call	REGISTER_NUMBER	;@07E98
	and	al, al	;@07E9B
	jne	@@2	;@07E9D
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@07E9F
	call	ERROR_NOT_SCALAR	;@07EA3
	mov	al, byte ptr es:[OPND_FLAGS]	;@07EA6
	and	al, 0C0h	;@07EAA
	xor	al, 40h	;@07EAC
	jne	@@1	;@07EAE
	call	NEED_REGISTER	;@07EB0
	mov	ax, word ptr es:[OPND_BASE]	;@07EB3
	cmp	ax, word ptr ds:[REGISTER_SYMBOLS+64]	; "DX"	;@07EB7
	jne	@@3	;@07EBB
	or	cl, 8	;@07EBD
	mov	es, word ptr ds:[LEFT_OPERAND]	;@07EC0
	call	EMIT_OPERAND_SIZE	;@07EC4
	call	EMIT_SIZED_OPCODE	;@07EC7
	jmp	FLUSH_EMITTED	;@07ECA
@@1:	call	BYTE_VALUE	;@07ECD
	mov	es, word ptr ds:[LEFT_OPERAND]	;@07ED0
	call	EMIT_OPERAND_SIZE	;@07ED4
	call	EMIT_SIZED_OPCODE	;@07ED7
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@07EDA
	call	EMIT_IMM8	;@07EDE
	jmp	FLUSH_EMITTED	;@07EE1
@@2:	mov	ax, 64h	;@07EE4
	jmp	short @@4	;@07EE7
@@3:	mov	ax, 65h	;@07EE9
@@4:	call	ERROR_REPORT_AX	;@07EEC
	jmp	FLUSH_EMITTED	;@07EEF
; ENC_NO_OPERANDS_W_BODY: the body of the 16-bit no-operand encoders.
ENC_NO_OPERANDS_W_BODY:	call	CLEAR_EMITTED	;@07EF2
	call	EMIT_OPSIZE_16	;@07EF5
	mov	al, cl	;@07EF8
	call	EMIT_BYTE	;@07EFA
	jmp	FLUSH_EMITTED	;@07EFD
; EMIT_OPCODE_CL: emit the one-byte opcode CL on a line of its own (many encoders end here).
EMIT_OPCODE_CL:	call	CLEAR_EMITTED	;@07F00
	mov	al, cl	;@07F03
	call	EMIT_BYTE	;@07F05
	jmp	FLUSH_EMITTED	;@07F08
; ENC_PREFIX_BODY: the body of ENC_PREFIX.
ENC_PREFIX_BODY:	call	CLEAR_EMITTED	;@07F0B
	mov	al, cl	;@07F0E
	call	EMIT_PREFIX_BYTE	;@07F10
	jmp	FLUSH_EMITTED	;@07F13
; ENC_SEGMENT_PREFIX_BODY: the body of ENC_SEGMENT_PREFIX.
ENC_SEGMENT_PREFIX_BODY:	call	CLEAR_EMITTED	;@07F16
	mov	al, cl	;@07F19
	call	EMIT_OVERRIDE_BYTE	;@07F1B
	jmp	FLUSH_EMITTED	;@07F1E
; EMIT_OPCODES_CL_CH: emit the two opcode bytes CL, CH on a line of their own.
EMIT_OPCODES_CL_CH:	call	CLEAR_EMITTED	;@07F21
	mov	al, cl	;@07F24
	call	EMIT_BYTE	;@07F26
	mov	al, ch	;@07F29
	call	EMIT_BYTE	;@07F2B
	jmp	FLUSH_EMITTED	;@07F2E
; ENC_MOVS: the encoder of MOVS and CMPS (opcode CL, A4h or A6h), with AX = the ES:DI operand and
; ES = the DS:SI one (INS_CMPS swaps its operands to get this): the sizes matched, no immediates,
; the ES:DI operand checked against an override (CHECK_SEGMENT_OVERRIDE with ES the default), then
; the DS:SI operand's override and the sized opcode (STRING_OPERAND).
ENC_MOVS:	call	START_TWO_OPERANDS	;@07F31
	mov	es, word ptr ds:[LEFT_OPERAND]	;@07F34
	call	WARN_NEEDS_BRACKETS	;@07F38
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@07F3B
	call	WARN_NEEDS_BRACKETS	;@07F3F
	call	MATCH_SIZES	;@07F42
	mov	es, word ptr ds:[LEFT_OPERAND]	;@07F45
	call	ERROR_IMMEDIATE	;@07F49
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@07F4C
	call	ERROR_IMMEDIATE	;@07F50
	call	EMIT_OPERAND_SIZE	;@07F53
	mov	es, word ptr ds:[LEFT_OPERAND]	;@07F56
	call	DEFAULT_SEG_ES	;@07F5A
	call	CHECK_SEGMENT_OVERRIDE	;@07F5D
	call	DEFAULT_SEG_DS	;@07F60
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@07F63
	call	STRING_OPERAND	;@07F67
	jmp	FLUSH_EMITTED	;@07F6A
; ENC_STRING_LOAD_BODY: the body of ENC_STRING_LOAD.
ENC_STRING_LOAD_BODY:	call	START_ONE_OPERAND	;@07F6D
	call	WARN_NEEDS_BRACKETS	;@07F70
	call	NEED_REGISTER_SIZE	;@07F73
	call	ERROR_IMMEDIATE	;@07F76
	call	EMIT_OPERAND_SIZE	;@07F79
	call	STRING_OPERAND	;@07F7C
	jmp	FLUSH_EMITTED	;@07F7F
; ENC_XLAT_OPERAND: XLAT with a byte memory operand (D7h, its segment override kept).
ENC_XLAT_OPERAND:	call	START_ONE_OPERAND	;@07F82
	call	WARN_NEEDS_BRACKETS	;@07F85
	call	SIZE_BYTE	;@07F88
	call	ERROR_IMMEDIATE	;@07F8B
	mov	cl, 0D7h	;@07F8E
	call	STRING_OPERAND	;@07F90
	jmp	FLUSH_EMITTED	;@07F93
; ENC_LOAD_FAR_BODY: the body of ENC_LOAD_FAR.
ENC_LOAD_FAR_BODY:	call	START_TWO_OPERANDS	;@07F96
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@07F99
	call	WARN_NEEDS_BRACKETS	;@07F9D
	mov	es, word ptr ds:[LEFT_OPERAND]	;@07FA0
	call	ERROR_NOT_SCALAR	;@07FA4
	call	MATCH_WIDER_RIGHT_2	;@07FA7
	mov	es, word ptr ds:[LEFT_OPERAND]	;@07FAA
	call	NEED_REGISTER	;@07FAE
	mov	ch, cl	;@07FB1
	call	REGISTER_FIELD_SHIFTED	;@07FB3
	call	EMIT_OPERAND_SIZE	;@07FB6
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@07FB9
	call	ERROR_IMMEDIATE	;@07FBD
	call	EMIT_OPCODE_CH	;@07FC0
	jmp	FLUSH_EMITTED	;@07FC3
; ENC_LEA: the encoder of LEA.
ENC_LEA:	call	START_TWO_OPERANDS	;@07FC6
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@07FC9
	call	WARN_NEEDS_BRACKETS	;@07FCD
	mov	es, word ptr ds:[LEFT_OPERAND]	;@07FD0
	call	ERROR_NOT_SCALAR	;@07FD4
	call	NEED_WORD_SIZE	;@07FD7
	call	NEED_REGISTER	;@07FDA
	call	REGISTER_FIELD_SHIFTED	;@07FDD
	call	EMIT_OPERAND_SIZE	;@07FE0
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@07FE3
	call	ERROR_IMMEDIATE	;@07FE7
	call	OPERAND_SEGMENT	;@07FEA
	test	word ptr ds:[MODE_FLAGS], 20h	;@07FED
	je	@@3	;@07FF3
	call	IS_32BIT_ADDRESSING	;@07FF5
	mov	es, word ptr ds:[LEFT_OPERAND]	;@07FF8
	jb	@@1	;@07FFC
	cmp	byte ptr es:[OPND_SIZE], 2	;@07FFE
	jmp	short @@2	;@08004
@@1:	cmp	byte ptr es:[OPND_SIZE], 3	;@08006
@@2:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0800C
	jne	@@3	;@08010
	test	byte ptr es:[OPND_FLAGS], 40h	;@08012
	je	@@4	;@08018
@@3:	call	EMIT_ADSIZE	;@0801A
	mov	ch, 8Dh	;@0801D
	call	EMIT_OPCODE_MODRM	;@0801F
	jmp	FLUSH_EMITTED	;@08022
@@4:	mov	al, cl	;@08025
	mov	cl, 3	;@08027
	shr	al, cl	;@08029
	or	al, 0B8h	;@0802B
	call	EMIT_BYTE	;@0802D
	call	EMIT_ADDRESS_OFFSET	;@08030
	jmp	FLUSH_EMITTED	;@08033
; RET_OPERAND: a RET, RETN or RETF with a pop count (opcode CL, C2h or CAh): the count must be a
; word constant; a count of 0 gives the one-byte form CL or 1 (C3h, CBh), any other CL and the
; count word.
RET_OPERAND:	call	START_ONE_OPERAND	;@08036
	call	ERROR_NOT_SCALAR	;@08039
	call	WORD_VALUE	;@0803C
	xor	ax, ax	;@0803F
	call	VALUE_EQUALS_AX	;@08041
	jae	@@1	;@08044
	mov	al, cl	;@08046
	call	EMIT_BYTE	;@08048
	call	EMIT_IMM16	;@0804B
	jmp	FLUSH_EMITTED	;@0804E
@@1:	mov	al, cl	;@08051
	or	al, 1	;@08053
	call	EMIT_BYTE	;@08055
	jmp	FLUSH_EMITTED	;@08058
; ENC_ASCII_ADJUST_BODY: the encoding ENC_ASCII_ADJUST chooses (its operands checked, the bytes emitted).
ENC_ASCII_ADJUST_BODY:	call	START_ONE_OPERAND	;@0805B
	call	ERROR_NOT_SCALAR	;@0805E
	call	BYTE_VALUE	;@08061
	mov	al, cl	;@08064
	call	EMIT_BYTE	;@08066
	call	EMIT_IMM8	;@08069
	jmp	FLUSH_EMITTED	;@0806C
; ENC_ONE_OPERAND_BODY: the body of ENC_ONE_OPERAND.
ENC_ONE_OPERAND_BODY:	call	START_ONE_OPERAND	;@0806F
	test	cl, 20h	;@08072
	jne	@@1	;@08075
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@08077
@@1:	call	WARN_NEEDS_BRACKETS	;@0807C
	call	NEED_REGISTER_SIZE	;@0807F
	call	NEED_REG_OR_MEMORY	;@08082
	call	EMIT_OPERAND_SIZE	;@08085
	mov	ch, 0F6h	;@08088
	call	EMIT_OPCODE_CH_SIZED	;@0808A
	jmp	FLUSH_EMITTED	;@0808D
; ENC_SHIFT_ROTATE_BODY: the encoding ENC_SHIFT_ROTATE chooses (reg field CL; DEST_WRITTEN_FLAG
; set): the left operand a byte, word or doubleword register or memory; a count of CL gives D2h; a
; constant 1 gives D0h; another constant C0h and the byte, under .186 and later (MODE_FLAGS 2);
; before .186 a forward-referenced count is taken as 1, another constant gives "Rotate count out
; of range" (66h); a register other than CL gives "Rotate count must be constant or CL" (67h).
; (formerly ROTATE_OPERANDS).
ENC_SHIFT_ROTATE_BODY:	call	START_TWO_OPERANDS	;@08090
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@08093
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08098
	call	WARN_NEEDS_BRACKETS	;@0809C
	call	NEED_REGISTER_SIZE	;@0809F
	call	NEED_REG_OR_MEMORY	;@080A2
	call	EMIT_OPERAND_SIZE	;@080A5
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@080A8
	call	ERROR_NOT_SCALAR	;@080AC
	mov	al, byte ptr es:[OPND_FLAGS]	;@080AF
	and	al, 0C0h	;@080B3
	xor	al, 40h	;@080B5
	jne	@@1	;@080B7
	call	NEED_REGISTER	;@080B9
	mov	ax, word ptr es:[OPND_BASE]	;@080BC
	cmp	ax, word ptr ds:[REGISTER_SYMBOLS+2]	; "CL"	;@080C0
	jne	@@4	;@080C4
	mov	es, word ptr ds:[LEFT_OPERAND]	;@080C6
	mov	ch, 0D2h	;@080CA
	call	EMIT_OPCODE_CH_SIZED	;@080CC
	jmp	FLUSH_EMITTED	;@080CF
@@1:	call	BYTE_VALUE	;@080D2
	mov	ax, 1	;@080D5
	call	VALUE_EQUALS_AX	;@080D8
	jae	@@2	;@080DB
	test	word ptr ds:[MODE_FLAGS], 2	;@080DD
	je	@@3	;@080E3
	mov	ch, 0C0h	;@080E5
	mov	es, word ptr ds:[LEFT_OPERAND]	;@080E7
	call	EMIT_OPCODE_CH_SIZED	;@080EB
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@080EE
	call	EMIT_IMM8	;@080F2
	jmp	FLUSH_EMITTED	;@080F5
@@2:	mov	es, word ptr ds:[LEFT_OPERAND]	;@080F8
	mov	ch, 0D0h	;@080FC
	call	EMIT_OPCODE_CH_SIZED	;@080FE
	jmp	FLUSH_EMITTED	;@08101
@@3:	cmp	word ptr es:[OPND_SYMBOL], 0	;@08104
	jne	@@2	;@0810A
	mov	ax, 66h	;@0810C
	jmp	short @@5	;@0810F
@@4:	mov	ax, 67h	;@08111
@@5:	call	ERROR_REPORT_AX	;@08114
	jmp	FLUSH_EMITTED	;@08117
; ENC_INT: the encoder of INT.
ENC_INT:	call	START_ONE_OPERAND	;@0811A
	call	ERROR_NOT_SCALAR	;@0811D
	call	BYTE_VALUE	;@08120
	mov	ax, 3	;@08123
	call	VALUE_EQUALS_AX	;@08126
	jb	@@1	;@08129
	mov	al, 0CCh	;@0812B
	call	EMIT_BYTE	;@0812D
	jmp	FLUSH_EMITTED	;@08130
@@1:	mov	al, 0CDh	;@08133
	call	EMIT_BYTE	;@08135
	call	EMIT_IMM8	;@08138
	jmp	FLUSH_EMITTED	;@0813B
; ENC_ESC: the encoder of ESC.
ENC_ESC:	call	START_TWO_OPERANDS	;@0813E
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08141
	call	ERROR_NOT_SCALAR	;@08145
	call	ESC_OPCODE_VALUE	;@08148
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0814B
	call	WARN_NEEDS_BRACKETS	;@0814F
	call	NEED_REG_OR_MEMORY	;@08152
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08155
	mov	al, byte ptr es:[OPND_VALUE]	;@08159
	mov	ch, al	;@0815D
	shr	ch, 1	;@0815F
	shr	ch, 1	;@08161
	shr	ch, 1	;@08163
	or	ch, 0D8h	;@08165
	and	al, 7	;@08168
	shl	al, 1	;@0816A
	shl	al, 1	;@0816C
	shl	al, 1	;@0816E
	mov	cl, al	;@08170
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08172
	call	EMIT_OPCODE_CH	;@08176
	jmp	FLUSH_EMITTED	;@08179
; ENC_INC_DEC_BODY: the body of ENC_INC_DEC.
ENC_INC_DEC_BODY:	call	START_ONE_OPERAND	;@0817C
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@0817F
	call	WARN_NEEDS_BRACKETS	;@08184
	call	NEED_REGISTER_SIZE	;@08187
	call	NEED_REG_OR_MEMORY	;@0818A
	call	EMIT_OPERAND_SIZE	;@0818D
	cmp	byte ptr es:[OPND_SIZE], 1	;@08190
	je	@@1	;@08196
	mov	al, byte ptr es:[OPND_FLAGS]	;@08198
	and	al, 0C0h	;@0819C
	xor	al, 40h	;@0819E
	jne	@@1	;@081A0
	call	REGISTER_FIELD	;@081A2
	or	al, 40h	;@081A5
	or	al, cl	;@081A7
	call	EMIT_BYTE	;@081A9
	jmp	FLUSH_EMITTED	;@081AC
@@1:	mov	ch, 0FEh	;@081AF
	call	EMIT_OPCODE_CH_SIZED	;@081B1
	jmp	FLUSH_EMITTED	;@081B4
; ENC_XCHG: the encoder of XCHG.
ENC_XCHG:	call	START_TWO_OPERANDS	;@081B7
	mov	es, word ptr ds:[LEFT_OPERAND]	;@081BA
	call	WARN_NEEDS_BRACKETS	;@081BE
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@081C1
	call	WARN_NEEDS_BRACKETS	;@081C5
	call	MATCH_SIZES	;@081C8
	mov	es, word ptr ds:[LEFT_OPERAND]	;@081CB
	mov	al, byte ptr es:[OPND_FLAGS]	;@081CF
	and	al, 0C0h	;@081D3
	xor	al, 40h	;@081D5
	jne	@@1	;@081D7
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@081D9
	mov	al, byte ptr es:[OPND_FLAGS]	;@081DD
	and	al, 0C0h	;@081E1
	xor	al, 40h	;@081E3
	jne	@@2	;@081E5
	cmp	byte ptr es:[OPND_SIZE], 1	;@081E7
	je	@@2	;@081ED
	mov	ax, word ptr es:[OPND_BASE]	;@081EF
	call	REGISTER_NUMBER	;@081F3
	and	al, al	;@081F6
	jne	@@2	;@081F8
@@1:	mov	ax, word ptr ds:[LEFT_OPERAND]	;@081FA
	xchg	word ptr ds:[RIGHT_OPERAND], ax	;@081FD
	mov	word ptr ds:[LEFT_OPERAND], ax	;@08201
@@2:	mov	es, word ptr ds:[LEFT_OPERAND]	;@08204
	call	NEED_REGISTER	;@08208
	call	EMIT_OPERAND_SIZE	;@0820B
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0820E
	call	NEED_REG_OR_MEMORY	;@08212
	mov	al, byte ptr es:[OPND_FLAGS]	;@08215
	and	al, 0C0h	;@08219
	xor	al, 40h	;@0821B
	jne	@@3	;@0821D
	mov	es, word ptr ds:[LEFT_OPERAND]	;@0821F
	cmp	byte ptr es:[OPND_SIZE], 1	;@08223
	je	@@3	;@08229
	mov	ax, word ptr es:[OPND_BASE]	;@0822B
	call	REGISTER_NUMBER	;@0822F
	and	al, al	;@08232
	jne	@@3	;@08234
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08236
	call	REGISTER_FIELD	;@0823A
	or	al, 90h	;@0823D
	call	EMIT_BYTE	;@0823F
	jmp	FLUSH_EMITTED	;@08242
@@3:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@08245
	mov	es, word ptr ds:[LEFT_OPERAND]	;@0824A
	call	REGISTER_FIELD_SHIFTED	;@0824E
	mov	ch, 86h	;@08251
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08253
	call	EMIT_OPCODE_CH_SIZED	;@08257
	jmp	FLUSH_EMITTED	;@0825A
; ENC_TEST: the encoder of TEST.
ENC_TEST:	call	START_TWO_OPERANDS	;@0825D
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08260
	call	WARN_NEEDS_BRACKETS	;@08264
	call	SOURCE_IS_IMMEDIATE	;@08267
	jb	@@1	;@0826A
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0826C
	call	ERROR_NOT_SCALAR	;@08270
	call	MATCH_SIZES_2	;@08273
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08276
	call	VALUE_BY_SIZE	;@0827A
	mov	es, word ptr ds:[LEFT_OPERAND]	;@0827D
	call	NEED_REG_OR_MEMORY	;@08281
	call	EMIT_OPERAND_SIZE	;@08284
	mov	al, byte ptr es:[OPND_FLAGS]	;@08287
	and	al, 0C0h	;@0828B
	xor	al, 40h	;@0828D
	jne	@@3	;@0828F
	mov	ax, word ptr es:[OPND_BASE]	;@08291
	call	REGISTER_NUMBER	;@08295
	and	al, al	;@08298
	jne	@@3	;@0829A
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0829C
	mov	cl, 0A8h	;@082A0
	call	EMIT_SIZED_IMMEDIATE	;@082A2
	jmp	FLUSH_EMITTED	;@082A5
@@1:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@082A8
	call	WARN_NEEDS_BRACKETS	;@082AC
	call	MATCH_SIZES	;@082AF
	mov	es, word ptr ds:[LEFT_OPERAND]	;@082B2
	mov	al, byte ptr es:[OPND_FLAGS]	;@082B6
	and	al, 0C0h	;@082BA
	xor	al, 40h	;@082BC
	je	@@2	;@082BE
	mov	ax, word ptr ds:[LEFT_OPERAND]	;@082C0
	xchg	word ptr ds:[RIGHT_OPERAND], ax	;@082C3
	mov	word ptr ds:[LEFT_OPERAND], ax	;@082C7
@@2:	mov	es, word ptr ds:[LEFT_OPERAND]	;@082CA
	call	NEED_REGISTER	;@082CE
	call	REGISTER_FIELD_SHIFTED	;@082D1
	call	EMIT_OPERAND_SIZE	;@082D4
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@082D7
	call	NEED_REG_OR_MEMORY	;@082DB
	mov	ch, 84h	;@082DE
	call	EMIT_OPCODE_CH_SIZED	;@082E0
	jmp	FLUSH_EMITTED	;@082E3
@@3:	xor	cl, cl	;@082E6
	mov	ch, 0F6h	;@082E8
	mov	es, word ptr ds:[LEFT_OPERAND]	;@082EA
	call	EMIT_OPCODE_CH_SIZED	;@082EE
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@082F1
	call	EMIT_IMMEDIATE	;@082F5
	jmp	FLUSH_EMITTED	;@082F8
; ENC_MOV: the encoder of MOV.
ENC_MOV:	call	START_TWO_OPERANDS	;@082FB
	mov	es, word ptr ds:[LEFT_OPERAND]	;@082FE
	call	WARN_NEEDS_BRACKETS	;@08302
	call	SOURCE_IS_IMMEDIATE	;@08305
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08308
	jae	@@1	;@0830C
	jmp	short @@4	;@0830E
@@1:	call	ERROR_NOT_SCALAR	;@08310
	call	MATCH_SIZES_2	;@08313
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08316
	call	VALUE_BY_SIZE	;@0831A
	mov	es, word ptr ds:[LEFT_OPERAND]	;@0831D
	call	NEED_REG_OR_MEMORY	;@08321
	call	EMIT_OPERAND_SIZE	;@08324
	mov	al, byte ptr es:[OPND_FLAGS]	;@08327
	and	al, 0C0h	;@0832B
	xor	al, 40h	;@0832D
	jne	@@3	;@0832F
	call	REGISTER_FIELD	;@08331
	or	al, 0B0h	;@08334
	mov	cl, al	;@08336
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08338
	cmp	byte ptr es:[OPND_SIZE], 1	;@0833C
	je	@@2	;@08342
	or	cl, 8	;@08344
@@2:	mov	al, cl	;@08347
	call	EMIT_BYTE	;@08349
	call	EMIT_IMMEDIATE	;@0834C
	jmp	FLUSH_EMITTED	;@0834F
@@3:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@08352
	xor	cl, cl	;@08357
	mov	ch, 0C6h	;@08359
	mov	es, word ptr ds:[LEFT_OPERAND]	;@0835B
	call	EMIT_OPCODE_CH_SIZED	;@0835F
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08362
	call	EMIT_IMMEDIATE	;@08366
	jmp	FLUSH_EMITTED	;@08369
@@4:	call	WARN_NEEDS_BRACKETS	;@0836C
	mov	es, word ptr ds:[LEFT_OPERAND]	;@0836F
	xor	cl, cl	;@08373
	mov	al, byte ptr es:[OPND_FLAGS]	;@08375
	and	al, 0C0h	;@08379
	xor	al, 40h	;@0837B
	jne	@@5	;@0837D
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0837F
	mov	al, byte ptr es:[OPND_FLAGS]	;@08383
	and	al, 0C0h	;@08387
	xor	al, 40h	;@08389
	jne	@@6	;@0838B
	mov	ax, word ptr es:[OPND_BASE]	;@0838D
	call	REGISTER_NUMBER	;@08391
	cmp	al, 8	;@08394
	jb	@@6	;@08396
@@5:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@08398
	mov	cl, 2	;@0839D
	mov	ax, word ptr ds:[LEFT_OPERAND]	;@0839F
	xchg	word ptr ds:[RIGHT_OPERAND], ax	;@083A2
	mov	word ptr ds:[LEFT_OPERAND], ax	;@083A6
@@6:	xor	cl, 2	;@083A9
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@083AC
	call	NEED_REG_OR_MEMORY	;@083B0
	mov	es, word ptr ds:[LEFT_OPERAND]	;@083B3
	call	NEED_REGISTER	;@083B7
	mov	ax, word ptr es:[OPND_BASE]	;@083BA
	call	REGISTER_NUMBER	;@083BE
	and	al, al	;@083C1
	je	@@8	;@083C3
	sub	al, 8	;@083C5
	jae	@@10	;@083C7
@@7:	call	MATCH_SIZES	;@083C9
	mov	es, word ptr ds:[LEFT_OPERAND]	;@083CC
	mov	ch, cl	;@083D0
	or	ch, 88h	;@083D2
	call	REGISTER_FIELD_SHIFTED	;@083D5
	call	EMIT_OPERAND_SIZE	;@083D8
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@083DB
	call	EMIT_OPCODE_CH_SIZED	;@083DF
	jmp	FLUSH_EMITTED	;@083E2
@@8:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@083E5
	mov	al, byte ptr es:[OPND_FLAGS]	;@083E9
	and	al, 0C0h	;@083ED
	xor	al, 80h	;@083EF
	jne	@@7	;@083F1
	call	MATCH_SIZES	;@083F3
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@083F6
	call	EMIT_OPERAND_SIZE	;@083FA
	call	EMIT_SEGMENT_PREFIX	;@083FD
	xor	cl, 2	;@08400
	or	cl, 0A0h	;@08403
	cmp	byte ptr es:[OPND_SIZE], 1	;@08406
	je	@@9	;@0840C
	or	cl, 1	;@0840E
@@9:	mov	al, cl	;@08411
	call	EMIT_BYTE	;@08413
	call	EMIT_ADDRESS_OFFSET	;@08416
	jmp	FLUSH_EMITTED	;@08419
@@10:	cmp	byte ptr es:[OPND_SIZE], 3	;@0841C
	je	@@16	;@08422
	cmp	al, 1	;@08424
	je	@@15	;@08426
@@11:	mov	ch, cl	;@08428
	mov	cl, 3	;@0842A
	shl	al, cl	;@0842C
	or	ch, 8Ch	;@0842E
	mov	cl, al	;@08431
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08433
	call	SIZE_WORD	;@08437
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0843A
	mov	al, byte ptr es:[OPND_FLAGS]	;@0843E
	and	al, 0C0h	;@08442
	xor	al, 40h	;@08444
	jne	@@13	;@08446
	cmp	byte ptr ds:[DEST_WRITTEN_FLAG], 0	;@08448
	jne	@@12	;@0844D
	call	NEED_WORD_386	;@0844F
	jmp	short @@14	;@08452
@@12:	call	NEED_WORD_SIZE	;@08454
	call	EMIT_OPERAND_SIZE	;@08457
	jmp	short @@14	;@0845A
@@13:	test	word ptr ds:[MODE_FLAGS], 2000h	;@0845C
	je	@@14	;@08462
	call	SIZE_WORD	;@08464
@@14:	call	EMIT_OPCODE_CH	;@08467
	jmp	FLUSH_EMITTED	;@0846A
@@15:	cmp	byte ptr ds:[DEST_WRITTEN_FLAG], 0	;@0846D
	jne	@@11	;@08472
	mov	cx, 22h	;@08474
	call	ERROR_REPORT	;@08477
	jmp	FLUSH_EMITTED	;@0847A
@@16:	test	word ptr ds:[MODE_FLAGS], 8	;@0847D
	je	@@17	;@08483
	test	word ptr ds:[MODE_FLAGS], 80h	;@08485
	je	@@17	;@0848B
	push	ax	;@0848D
	call	MATCH_SIZES	;@0848E
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08491
	call	NEED_REGISTER	;@08495
	pop	bx	;@08498
	xor	bh, bh	;@08499
	shl	bx, 1	;@0849B
	mov	ch, cl	;@0849D
	xor	cl, cl	;@0849F
	or	cx, word ptr [bx+MOV_SPECIAL_OPCODES]	;@084A1
	call	EMIT_0F_OPCODE	;@084A5
	jmp	FLUSH_EMITTED	;@084A8
@@17:	mov	ax, 68h	;@084AB
	call	ERROR_REPORT_AX	;@084AE
	jmp	FLUSH_EMITTED	;@084B1
; ENC_ARITHMETIC_BODY: the encoding ENC_ARITHMETIC chooses (its operands checked, the bytes emitted).
ENC_ARITHMETIC_BODY:	call	START_TWO_OPERANDS	;@084B4
	mov	es, word ptr ds:[LEFT_OPERAND]	;@084B7
	call	WARN_NEEDS_BRACKETS	;@084BB
	call	SOURCE_IS_IMMEDIATE	;@084BE
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@084C1
	jae	@@2	;@084C5
	call	WARN_NEEDS_BRACKETS	;@084C7
	call	MATCH_SIZES	;@084CA
	mov	es, word ptr ds:[LEFT_OPERAND]	;@084CD
	mov	al, byte ptr es:[OPND_FLAGS]	;@084D1
	and	al, 0C0h	;@084D5
	xor	al, 40h	;@084D7
	je	@@1	;@084D9
	mov	al, cl	;@084DB
	xor	al, 38h	;@084DD
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], al	;@084DF
	or	cl, 2	;@084E2
	mov	ax, word ptr ds:[LEFT_OPERAND]	;@084E5
	xchg	word ptr ds:[RIGHT_OPERAND], ax	;@084E8
	mov	word ptr ds:[LEFT_OPERAND], ax	;@084EC
@@1:	xor	cl, 2	;@084EF
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@084F2
	call	NEED_REG_OR_MEMORY	;@084F6
	mov	es, word ptr ds:[LEFT_OPERAND]	;@084F9
	call	NEED_REGISTER	;@084FD
	mov	ch, cl	;@08500
	call	REGISTER_FIELD_SHIFTED	;@08502
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08505
	call	EMIT_OPERAND_SIZE	;@08509
	call	EMIT_OPCODE_CH_SIZED	;@0850C
	jmp	FLUSH_EMITTED	;@0850F
@@2:	call	ERROR_NOT_SCALAR	;@08512
	call	MATCH_SIZES_2	;@08515
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08518
	call	VALUE_BY_SIZE	;@0851C
	call	EMIT_OPERAND_SIZE	;@0851F
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08522
	call	NEED_REG_OR_MEMORY	;@08526
	mov	al, byte ptr es:[OPND_FLAGS]	;@08529
	and	al, 0C0h	;@0852D
	xor	al, 40h	;@0852F
	jne	@@4	;@08531
	mov	ax, word ptr es:[OPND_BASE]	;@08533
	call	REGISTER_NUMBER	;@08537
	and	al, al	;@0853A
	jne	@@4	;@0853C
	mov	ax, word ptr es:[OPND_BASE]	;@0853E
	cmp	ax, word ptr ds:[REGISTER_SYMBOLS+16]	; "EAX"	;@08542
	jne	@@3	;@08546
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08548
	call	IS_SIGNED_BYTE	;@0854C
	jae	@@4	;@0854F
@@3:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08551
	or	cl, 4	;@08555
	call	EMIT_SIZED_IMMEDIATE	;@08558
	jmp	FLUSH_EMITTED	;@0855B
@@4:	mov	al, cl	;@0855E
	xor	al, 38h	;@08560
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], al	;@08562
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08565
	mov	ch, 80h	;@08569
	cmp	byte ptr es:[OPND_SIZE], 1	;@0856B
	je	@@7	;@08571
	or	ch, 1	;@08573
	test	word ptr ds:[MODE_FLAGS], 20h	;@08576
	jne	@@5	;@0857C
	cmp	cl, 20h	;@0857E
	je	@@6	;@08581
	cmp	cl, 8	;@08583
	je	@@6	;@08586
	cmp	cl, 30h	;@08588
	je	@@6	;@0858B
@@5:	call	IS_SIGNED_BYTE	;@0858D
	jb	@@6	;@08590
	or	ch, 2	;@08592
	jmp	short @@7	;@08595
@@6:	mov	es, word ptr ds:[LEFT_OPERAND]	;@08597
	call	EMIT_OPCODE_CH	;@0859B
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0859E
	call	EMIT_IMMEDIATE	;@085A2
	jmp	FLUSH_EMITTED	;@085A5
@@7:	mov	es, word ptr ds:[LEFT_OPERAND]	;@085A8
	call	EMIT_OPCODE_CH	;@085AC
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@085AF
	call	EMIT_IMM8	;@085B3
	jmp	FLUSH_EMITTED	;@085B6
; ENC_PUSH: the encoder of PUSH.
ENC_PUSH:	call	START_ONE_OPERAND	;@085B9
	test	byte ptr es:[OPND_SIZE], 80h	;@085BC
	jne	@@1	;@085C2
	test	byte ptr es:[OPND_FLAGS], 0C0h	;@085C4
	je	@@5	;@085CA
@@1:	mov	al, byte ptr es:[OPND_FLAGS]	;@085CC
	and	al, 0C0h	;@085D0
	xor	al, 40h	;@085D2
	jne	@@4	;@085D4
	call	WARN_NEEDS_BRACKETS	;@085D6
	call	NEED_WORD_SIZE	;@085D9
	call	NEED_REGISTER	;@085DC
	mov	ax, word ptr es:[OPND_BASE]	;@085DF
	call	REGISTER_NUMBER	;@085E3
	sub	al, 8	;@085E6
	jae	@@2	;@085E8
	mov	cl, al	;@085EA
	call	EMIT_OPERAND_SIZE	;@085EC
	mov	al, cl	;@085EF
	add	al, 8	;@085F1
	or	al, 50h	;@085F3
	call	EMIT_BYTE	;@085F5
	jmp	FLUSH_EMITTED	;@085F8
@@2:	mov	cl, al	;@085FB
	call	SIZE_WORD	;@085FD
	mov	al, cl	;@08600
	shl	al, 1	;@08602
	shl	al, 1	;@08604
	shl	al, 1	;@08606
	cmp	al, 20h	;@08608
	jae	@@3	;@0860A
	or	al, 6	;@0860C
	call	EMIT_BYTE	;@0860E
	jmp	FLUSH_EMITTED	;@08611
@@3:	mov	cl, al	;@08614
	mov	al, 0Fh	;@08616
	call	EMIT_BYTE	;@08618
	mov	al, cl	;@0861B
	or	al, 80h	;@0861D
	call	EMIT_BYTE	;@0861F
	jmp	FLUSH_EMITTED	;@08622
@@4:	jmp	@@9	;@08625
@@5:	mov	es, word ptr ds:[LEFT_OPERAND]	;@08628
	test	byte ptr es:[OPND_STATE], 80h	;@0862C
	je	@@6	;@08632
	test	word ptr ds:[WARNING_FLAGS], 8000h	;@08634
	je	@@6	;@0863A
	mov	ax, 8080h	;@0863C
	call	ERROR_REPORT_AX	;@0863F
@@6:	call	ERROR_NOT_SCALAR	;@08642
	call	PUSH_OPERAND_SIZE	;@08645
	test	word ptr ds:[MODE_FLAGS], 2	;@08648
	je	@@8	;@0864E
	call	EMIT_OPERAND_SIZE	;@08650
	mov	cl, 68h	;@08653
	call	VALUE_BY_SIZE	;@08655
	call	IS_SIGNED_BYTE	;@08658
	jb	@@7	;@0865B
	or	cl, 2	;@0865D
	mov	al, cl	;@08660
	call	EMIT_BYTE	;@08662
	call	EMIT_IMM8	;@08665
	jmp	FLUSH_EMITTED	;@08668
@@7:	mov	al, cl	;@0866B
	call	EMIT_BYTE	;@0866D
	call	EMIT_IMMEDIATE	;@08670
	jmp	FLUSH_EMITTED	;@08673
@@8:	test	word ptr ds:[MODE_FLAGS], 20h	;@08676
	je	@@12	;@0867C
	call	WORD_VALUE	;@0867E
	mov	al, 50h	;@08681
	call	EMIT_BYTE	;@08683
	mov	al, 55h	;@08686
	call	EMIT_BYTE	;@08688
	mov	al, 8Bh	;@0868B
	call	EMIT_BYTE	;@0868D
	mov	al, 0ECh	;@08690
	call	EMIT_BYTE	;@08692
	mov	al, 0C7h	;@08695
	call	EMIT_BYTE	;@08697
	mov	al, 46h	;@0869A
	call	EMIT_BYTE	;@0869C
	mov	al, 2	;@0869F
	call	EMIT_BYTE	;@086A1
	call	EMIT_IMM16	;@086A4
	mov	al, 5Dh	;@086A7
	call	EMIT_BYTE	;@086A9
	jmp	FLUSH_EMITTED	;@086AC
@@9:	call	WARN_NEEDS_BRACKETS	;@086AF
	call	NEED_POINTER_SIZE	;@086B2
	mov	al, byte ptr es:[OPND_SIZE]	;@086B5
	test	word ptr ds:[MODE_FLAGS], 8	;@086B9
	jne	@@10	;@086BF
	cmp	al, 3	;@086C1
	jne	@@11	;@086C3
	mov	ax, 2	;@086C5
	mov	byte ptr es:[OPND_SIZE], 2	;@086C8
	jmp	short @@13	;@086CE
@@10:	cmp	al, 5	;@086D0
	jne	@@11	;@086D2
	mov	ax, 4	;@086D4
	mov	byte ptr es:[OPND_SIZE], 3	;@086D7
	jmp	short @@13	;@086DD
@@11:	call	EMIT_OPERAND_SIZE	;@086DF
	mov	cx, 0FF30h	;@086E2
	call	EMIT_OPCODE_CH	;@086E5
	jmp	FLUSH_EMITTED	;@086E8
@@12:	mov	cx, 8Ch	;@086EB
	call	ERROR_REPORT	;@086EE
	jmp	FLUSH_EMITTED	;@086F1
@@13:	test	word ptr ds:[MODE_FLAGS], 20h	;@086F4
	je	@@12	;@086FA
	push	si	;@086FC
	push	ax	;@086FD
	push	es	;@086FE
	call	NEW_OPERAND	;@086FF
	pop	ds	;@08702
	pop	ax	;@08703
	push	ds	;@08704
	mov	si, 0	;@08705
	mov	di, 0	;@08708
	mov	cx, 28h	;@0870B
	rep movsb	;@0870E
	push	ss	;@08710
	pop	ds	;@08711
	mov	byte ptr es:[OPND_SIZE], 2	;@08712
	add	word ptr es:[OPND_VALUE], ax	;@08718
	adc	word ptr es:[OPND_VALUE_HIGH], 0	;@0871D
	adc	byte ptr es:[OPND_VALUE_TOP], 0	;@08723
	call	EMIT_OPERAND_SIZE	;@08729
	mov	cx, 0FF30h	;@0872C
	call	EMIT_OPCODE_CH	;@0872F
	call	FLUSH_EMITTED	;@08732
	call	CLEAR_EMITTED	;@08735
	pop	es	;@08738
	call	EMIT_OPERAND_SIZE	;@08739
	mov	cx, 0FF30h	;@0873C
	call	EMIT_OPCODE_CH	;@0873F
	pop	si	;@08742
	jmp	FLUSH_EMITTED	;@08743
; ENC_POP: the encoder of POP.
ENC_POP:	call	START_ONE_OPERAND	;@08746
	call	WARN_NEEDS_BRACKETS	;@08749
	call	NEED_POINTER_SIZE	;@0874C
	mov	al, byte ptr es:[OPND_FLAGS]	;@0874F
	and	al, 0C0h	;@08753
	xor	al, 40h	;@08755
	jne	@@5	;@08757
	call	NEED_REGISTER	;@08759
	mov	ax, word ptr es:[OPND_BASE]	;@0875C
	call	REGISTER_NUMBER	;@08760
	sub	al, 8	;@08763
	jae	@@1	;@08765
	add	al, 8	;@08767
	mov	cl, al	;@08769
	call	EMIT_OPERAND_SIZE	;@0876B
	mov	al, cl	;@0876E
	or	al, 58h	;@08770
	call	EMIT_BYTE	;@08772
	jmp	FLUSH_EMITTED	;@08775
@@1:	mov	cl, al	;@08778
	call	SIZE_WORD	;@0877A
	mov	al, cl	;@0877D
	cmp	al, 1	;@0877F
	je	@@2	;@08781
	shl	al, 1	;@08783
	shl	al, 1	;@08785
	shl	al, 1	;@08787
	cmp	al, 20h	;@08789
	jae	@@3	;@0878B
	or	al, 7	;@0878D
	call	EMIT_BYTE	;@0878F
	jmp	FLUSH_EMITTED	;@08792
@@2:	mov	cx, 22h	;@08795
	call	ERROR_REPORT	;@08798
	jmp	FLUSH_EMITTED	;@0879B
@@3:	test	word ptr ds:[MODE_FLAGS], 8	;@0879E
	je	@@4	;@087A4
	mov	cl, al	;@087A6
	mov	al, 0Fh	;@087A8
	call	EMIT_BYTE	;@087AA
	mov	al, cl	;@087AD
	or	al, 81h	;@087AF
	call	EMIT_BYTE	;@087B1
	jmp	FLUSH_EMITTED	;@087B4
@@4:	mov	cx, 68h	;@087B7
	call	ERROR_REPORT	;@087BA
	jmp	FLUSH_EMITTED	;@087BD
@@5:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@087C0
	call	NEED_REG_OR_MEMORY	;@087C5
	mov	al, byte ptr es:[OPND_SIZE]	;@087C8
	test	word ptr ds:[MODE_FLAGS], 8	;@087CC
	jne	@@6	;@087D2
	cmp	al, 3	;@087D4
	jne	@@7	;@087D6
	mov	byte ptr es:[OPND_SIZE], 2	;@087D8
	mov	ax, 2	;@087DE
	jmp	short @@9	;@087E1
@@6:	cmp	al, 5	;@087E3
	jne	@@7	;@087E5
	mov	byte ptr es:[OPND_SIZE], 3	;@087E7
	mov	ax, 4	;@087ED
	jmp	short @@9	;@087F0
@@7:	call	EMIT_OPERAND_SIZE	;@087F2
	mov	cx, 8F00h	;@087F5
	call	EMIT_OPCODE_CH	;@087F8
	jmp	FLUSH_EMITTED	;@087FB
@@8:	mov	cx, 8Ch	;@087FE
	call	ERROR_REPORT	;@08801
	jmp	FLUSH_EMITTED	;@08804
@@9:	test	word ptr ds:[MODE_FLAGS], 20h	;@08807
	je	@@8	;@0880D
	push	si	;@0880F
	push	ax	;@08810
	push	es	;@08811
	call	NEW_OPERAND	;@08812
	pop	ds	;@08815
	pop	ax	;@08816
	push	ds	;@08817
	mov	si, 0	;@08818
	mov	di, 0	;@0881B
	mov	cx, 28h	;@0881E
	rep movsb	;@08821
	mov	byte ptr es:[OPND_SIZE], 2	;@08823
	add	word ptr es:[OPND_VALUE], ax	;@08829
	adc	word ptr es:[OPND_VALUE_HIGH], 0	;@0882E
	adc	byte ptr es:[OPND_VALUE_TOP], 0	;@08834
	mov	ax, es	;@0883A
	pop	es	;@0883C
	push	ax	;@0883D
	push	ss	;@0883E
	pop	ds	;@0883F
	call	EMIT_OPERAND_SIZE	;@08840
	mov	cx, 8F00h	;@08843
	call	EMIT_OPCODE_CH	;@08846
	call	FLUSH_EMITTED	;@08849
	call	CLEAR_EMITTED	;@0884C
	pop	es	;@0884F
	call	EMIT_OPERAND_SIZE	;@08850
	mov	cx, 8F00h	;@08853
	call	EMIT_OPCODE_CH	;@08856
	pop	si	;@08859
	jmp	FLUSH_EMITTED	;@0885A
; ENC_ENTER: the encoder of ENTER.
ENC_ENTER:	call	START_TWO_OPERANDS	;@0885D
; ENTER_OPERANDS: ENTER's two constants.
ENTER_OPERANDS:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08860
	call	ERROR_NOT_SCALAR	;@08864
	call	BYTE_VALUE	;@08867
	mov	es, word ptr ds:[LEFT_OPERAND]	;@0886A
	call	ERROR_NOT_SCALAR	;@0886E
	call	WORD_VALUE	;@08871
	mov	al, 0C8h	;@08874
	call	EMIT_BYTE	;@08876
	call	EMIT_IMM16	;@08879
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0887C
	call	EMIT_IMM8	;@08880
	jmp	FLUSH_EMITTED	;@08883
; ENC_ENTERW: the encoder of ENTERW.
ENC_ENTERW:	call	START_TWO_OPERANDS	;@08886
	call	EMIT_OPSIZE_16	;@08889
	jmp	ENTER_OPERANDS	;@0888C
; ENC_ENTERD: the encoder of ENTERD.
ENC_ENTERD:	call	START_TWO_OPERANDS	;@0888E
	call	EMIT_OPSIZE_32	;@08891
	jmp	ENTER_OPERANDS	;@08894
; INS_IMUL_3_OPERANDS, INS_IMUL_2_OPERANDS: IMUL with three operands (reg, r/m, immediate), or two.
INS_IMUL_3_OPERANDS:	call	START_THREE_OPERANDS	;@08896
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@08899
	mov	es, word ptr ds:[LEFT_OPERAND]	;@0889E
	call	WARN_NEEDS_BRACKETS	;@088A2
	call	NEED_REGISTER	;@088A5
	mov	es, word ptr ds:[MIDDLE_OPERAND]	;@088A8
	call	WARN_NEEDS_BRACKETS	;@088AC
	call	NEED_REG_OR_MEMORY	;@088AF
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@088B2
	call	ERROR_NOT_SCALAR	;@088B6
	call	IMUL_SIZES	;@088B9
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@088BC
	call	VALUE_BY_SIZE	;@088C0
	call	EMIT_OPERAND_SIZE	;@088C3
	mov	ch, 69h	;@088C6
	call	IS_SIGNED_BYTE	;@088C8
	jb	@@1	;@088CB
	or	ch, 2	;@088CD
	mov	es, word ptr ds:[LEFT_OPERAND]	;@088D0
	call	REGISTER_FIELD_SHIFTED	;@088D4
	mov	es, word ptr ds:[MIDDLE_OPERAND]	;@088D7
	call	EMIT_OPCODE_CH	;@088DB
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@088DE
	call	EMIT_IMM8	;@088E2
	jmp	FLUSH_EMITTED	;@088E5
@@1:	mov	es, word ptr ds:[LEFT_OPERAND]	;@088E8
	call	REGISTER_FIELD_SHIFTED	;@088EC
	mov	es, word ptr ds:[MIDDLE_OPERAND]	;@088EF
	call	EMIT_OPCODE_CH	;@088F3
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@088F6
	call	EMIT_IMMEDIATE	;@088FA
	jmp	FLUSH_EMITTED	;@088FD
INS_IMUL_2_OPERANDS:	call	START_TWO_OPERANDS	;@08900
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@08903
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08908
	call	WARN_NEEDS_BRACKETS	;@0890C
	call	SOURCE_IS_IMMEDIATE	;@0890F
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08912
	jb	@@2	;@08916
	call	ERROR_NOT_SCALAR	;@08918
	call	MATCH_WORD_SIZES	;@0891B
	mov	es, word ptr ds:[LEFT_OPERAND]	;@0891E
	call	NEED_REGISTER	;@08922
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08925
	call	VALUE_BY_SIZE	;@08929
	call	EMIT_OPERAND_SIZE	;@0892C
	mov	ch, 69h	;@0892F
	call	IS_SIGNED_BYTE	;@08931
	jb	@@1	;@08934
	or	ch, 2	;@08936
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08939
	call	REGISTER_FIELD_SHIFTED	;@0893D
	call	EMIT_OPCODE_CH	;@08940
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08943
	call	EMIT_IMM8	;@08947
	jmp	FLUSH_EMITTED	;@0894A
@@1:	mov	es, word ptr ds:[LEFT_OPERAND]	;@0894D
	call	REGISTER_FIELD_SHIFTED	;@08951
	call	EMIT_OPCODE_CH	;@08954
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08957
	call	EMIT_IMMEDIATE	;@0895B
	jmp	FLUSH_EMITTED	;@0895E
@@2:	test	word ptr ds:[MODE_FLAGS], 8	;@08961
	je	@@3	;@08967
	call	WARN_NEEDS_BRACKETS	;@08969
	call	MATCH_WORD_SIZES_2	;@0896C
	mov	es, word ptr ds:[LEFT_OPERAND]	;@0896F
	call	EMIT_OPERAND_SIZE	;@08973
	call	REGISTER_FIELD_SHIFTED	;@08976
	mov	ch, 0AFh	;@08979
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0897B
	call	EMIT_0F_OPCODE	;@0897F
	jmp	FLUSH_EMITTED	;@08982
@@3:	mov	cx, 68h	;@08985
	call	ERROR_REPORT	;@08988
	jmp	FLUSH_EMITTED	;@0898B
; ENC_INS: the encoder of INS and OUTS (opcode CL, 6Ch or 6Eh), with AX = the string operand and
; ES = the port, which must be DX (else "Register must be DX", 65h) (INS_OUTS swaps its operands
; to get this): the string operand sized (a byte, word, or doubleword under .386), then its
; override and the sized opcode (STRING_OPERAND).
ENC_INS:	call	START_TWO_OPERANDS	;@0898E
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08991
	call	ERROR_NOT_SCALAR	;@08995
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08998
	call	WARN_NEEDS_BRACKETS	;@0899C
	call	NEED_REGISTER_SIZE	;@0899F
	call	ERROR_IMMEDIATE	;@089A2
	call	EMIT_OPERAND_SIZE	;@089A5
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@089A8
	call	NEED_REGISTER	;@089AC
	test	byte ptr es:[OPND_FLAGS], 40h	;@089AF
	je	@@1	;@089B5
	mov	ax, word ptr es:[OPND_BASE]	;@089B7
	cmp	ax, word ptr ds:[REGISTER_SYMBOLS+64]	; "DX"	;@089BB
	jne	@@1	;@089BF
	mov	es, word ptr ds:[LEFT_OPERAND]	;@089C1
	call	STRING_OPERAND	;@089C5
	jmp	FLUSH_EMITTED	;@089C8
@@1:	mov	ax, 65h	;@089CB
	call	ERROR_REPORT_AX	;@089CE
	jmp	FLUSH_EMITTED	;@089D1
; ENC_DESCRIPTOR_TABLE_BODY: the encoding ENC_DESCRIPTOR_TABLE chooses (its operands checked, the bytes emitted).
ENC_DESCRIPTOR_TABLE_BODY:	call	START_ONE_OPERAND	;@089D4
	call	WARN_NEEDS_BRACKETS	;@089D7
	call	NEED_QWORD_OR_PWORD	;@089DA
	call	ERROR_IMMEDIATE	;@089DD
	test	word ptr ds:[MODE_FLAGS], 8	;@089E0
	je	@@1	;@089E6
	mov	al, byte ptr es:[OPND_STATE]	;@089E8
	test	al, 2	;@089EC
	jne	@@2	;@089EE
	test	al, 1	;@089F0
	jne	@@1	;@089F2
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@089F4
	and	ax, ax	;@089F7
	je	@@1	;@089F9
	call	SEGMENT_USE32_FLAG	;@089FB
	jne	@@2	;@089FE
@@1:	call	EMIT_OPSIZE_16	;@08A00
	jmp	short @@3	;@08A03
@@2:	call	EMIT_OPSIZE_32	;@08A05
@@3:	call	EMIT_0F_OPCODE	;@08A08
	jmp	FLUSH_EMITTED	;@08A0B
; ENC_SYSTEM_SEGMENT_BODY_2: the encoding ENC_SYSTEM_SEGMENT_BODY chooses (its operands checked, the bytes emitted).
ENC_SYSTEM_SEGMENT_BODY_2:	call	START_ONE_OPERAND	;@08A0E
	call	WARN_NEEDS_BRACKETS	;@08A11
	call	SIZE_WORD	;@08A14
	call	NEED_REG_OR_MEMORY	;@08A17
	call	EMIT_0F_OPCODE	;@08A1A
	jmp	FLUSH_EMITTED	;@08A1D
; ENC_BOUND: the encoder of BOUND.
ENC_BOUND:	call	START_TWO_OPERANDS	;@08A20
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08A23
	call	WARN_NEEDS_BRACKETS	;@08A27
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08A2A
	call	WARN_NEEDS_BRACKETS	;@08A2E
	test	word ptr ds:[MODE_FLAGS], 1000h	;@08A31
	jne	@@1	;@08A37
	call	MATCH_WIDER_RIGHT	;@08A39
	jmp	short @@2	;@08A3C
@@1:	call	MATCH_WORD_SIZES_2	;@08A3E
@@2:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08A41
	call	NEED_REG_OR_MEMORY	;@08A45
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08A48
	call	NEED_REGISTER	;@08A4C
	mov	ch, cl	;@08A4F
	call	REGISTER_FIELD_SHIFTED	;@08A51
	call	EMIT_OPERAND_SIZE	;@08A54
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08A57
	call	EMIT_OPCODE_CH	;@08A5B
	jmp	FLUSH_EMITTED	;@08A5E
; INS_ARPL_BODY: the encoding INS_ARPL chooses (its operands checked, the bytes emitted).
INS_ARPL_BODY:	call	START_TWO_OPERANDS	;@08A61
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08A64
	call	WARN_NEEDS_BRACKETS	;@08A68
	call	SIZE_WORD	;@08A6B
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08A6E
	call	WARN_NEEDS_BRACKETS	;@08A72
	call	SIZE_WORD	;@08A75
	call	NEED_REG_OR_MEMORY	;@08A78
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08A7B
	call	NEED_REGISTER	;@08A7F
	mov	ch, cl	;@08A82
	call	REGISTER_FIELD_SHIFTED	;@08A84
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08A87
	call	EMIT_OPCODE_CH	;@08A8B
	jmp	FLUSH_EMITTED	;@08A8E
; ENC_LOAD_ACCESS_BODY: the encoding ENC_LOAD_ACCESS chooses (its operands checked, the bytes emitted).
ENC_LOAD_ACCESS_BODY:	call	START_TWO_OPERANDS	;@08A91
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08A94
	call	WARN_NEEDS_BRACKETS	;@08A98
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08A9B
	call	WARN_NEEDS_BRACKETS	;@08A9F
	call	MATCH_WORD_SIZES_2	;@08AA2
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08AA5
	call	NEED_REG_OR_MEMORY	;@08AA9
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08AAC
	call	NEED_REGISTER	;@08AB0
	mov	ch, cl	;@08AB3
	call	REGISTER_FIELD_SHIFTED	;@08AB5
	call	EMIT_OPERAND_SIZE	;@08AB8
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08ABB
	call	EMIT_0F_OPCODE	;@08ABF
	jmp	FLUSH_EMITTED	;@08AC2
; ENC_BIT_TEST_BODY: the encoding ENC_BIT_TEST chooses (its operands checked, the bytes emitted).
ENC_BIT_TEST_BODY:	call	START_TWO_OPERANDS	;@08AC5
	test	cl, 18h	;@08AC8
	je	@@1	;@08ACB
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@08ACD
@@1:	mov	es, word ptr ds:[LEFT_OPERAND]	;@08AD2
	call	WARN_NEEDS_BRACKETS	;@08AD6
	call	NEED_REG_OR_MEMORY	;@08AD9
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08ADC
	call	ERROR_NOT_SCALAR	;@08AE0
	test	byte ptr es:[OPND_FLAGS], 40h	;@08AE3
	jne	@@2	;@08AE9
	call	BYTE_VALUE	;@08AEB
	mov	ch, 0BAh	;@08AEE
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08AF0
	call	NEED_WORD_SIZE	;@08AF4
	call	EMIT_OPERAND_SIZE	;@08AF7
	call	EMIT_0F_OPCODE	;@08AFA
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08AFD
	call	EMIT_IMM8	;@08B01
	jmp	FLUSH_EMITTED	;@08B04
@@2:	call	MATCH_WORD_SIZES_2	;@08B07
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08B0A
	call	NEED_REGISTER	;@08B0E
	mov	ch, cl	;@08B11
	or	ch, 83h	;@08B13
	call	REGISTER_FIELD_SHIFTED	;@08B16
	call	EMIT_OPERAND_SIZE	;@08B19
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08B1C
	call	EMIT_0F_OPCODE	;@08B20
	jmp	FLUSH_EMITTED	;@08B23
; ENC_BIT_SCAN_BODY: the encoding ENC_BIT_SCAN chooses (its operands checked, the bytes emitted).
ENC_BIT_SCAN_BODY:	call	START_TWO_OPERANDS	;@08B26
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08B29
	call	WARN_NEEDS_BRACKETS	;@08B2D
	call	NEED_REG_OR_MEMORY	;@08B30
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08B33
	call	ERROR_NOT_SCALAR	;@08B37
	call	NEED_REGISTER	;@08B3A
	call	MATCH_WORD_SIZES_2	;@08B3D
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08B40
	mov	ch, cl	;@08B44
	call	REGISTER_FIELD_SHIFTED	;@08B46
	call	EMIT_OPERAND_SIZE	;@08B49
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08B4C
	call	EMIT_0F_OPCODE	;@08B50
	jmp	FLUSH_EMITTED	;@08B53
; ENC_MOVE_EXTEND_BODY: the encoding ENC_MOVE_EXTEND chooses (its operands checked, the bytes emitted).
ENC_MOVE_EXTEND_BODY:	call	START_TWO_OPERANDS	;@08B56
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08B59
	call	WARN_NEEDS_BRACKETS	;@08B5D
	call	NEED_REG_OR_MEMORY	;@08B60
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08B63
	call	ERROR_NOT_SCALAR	;@08B67
	call	NEED_REGISTER	;@08B6A
	call	MOVE_EXTEND_SIZES	;@08B6D
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08B70
	mov	ch, cl	;@08B74
	call	REGISTER_FIELD_SHIFTED	;@08B76
	call	EMIT_OPERAND_SIZE	;@08B79
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08B7C
	call	EMIT_0F_OPCODE_SIZED	;@08B80
	jmp	FLUSH_EMITTED	;@08B83
; ENC_SETCC_BODY: the encoding ENC_SETCC chooses (its operands checked, the bytes emitted).
ENC_SETCC_BODY:	call	START_ONE_OPERAND	;@08B86
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@08B89
	call	WARN_NEEDS_BRACKETS	;@08B8E
	call	SIZE_BYTE	;@08B91
	call	NEED_REG_OR_MEMORY	;@08B94
	mov	ch, cl	;@08B97
	xor	cl, cl	;@08B99
	call	EMIT_0F_OPCODE	;@08B9B
	jmp	FLUSH_EMITTED	;@08B9E
; ENC_DOUBLE_SHIFT_BODY_2: the encoding ENC_DOUBLE_SHIFT chooses (its operands checked, the bytes emitted).
ENC_DOUBLE_SHIFT_BODY_2:	push	es	;@08BA1
	mov	es, ax	;@08BA2
	pop	ax	;@08BA4
	call	START_THREE_OPERANDS	;@08BA5
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@08BA8
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08BAD
	call	WARN_NEEDS_BRACKETS	;@08BB1
	call	NEED_REG_OR_MEMORY	;@08BB4
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08BB7
	call	ERROR_NOT_SCALAR	;@08BBB
	call	NEED_REGISTER	;@08BBE
	call	MATCH_WORD_SIZES_2	;@08BC1
	mov	ch, cl	;@08BC4
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08BC6
	call	REGISTER_FIELD_SHIFTED	;@08BCA
	call	EMIT_OPERAND_SIZE	;@08BCD
	mov	es, word ptr ds:[MIDDLE_OPERAND]	;@08BD0
	call	ERROR_NOT_SCALAR	;@08BD4
	mov	al, byte ptr es:[OPND_FLAGS]	;@08BD7
	and	al, 0C0h	;@08BDB
	xor	al, 40h	;@08BDD
	jne	@@1	;@08BDF
	call	NEED_REGISTER	;@08BE1
	mov	ax, word ptr es:[OPND_BASE]	;@08BE4
	cmp	ax, word ptr ds:[REGISTER_SYMBOLS+2]	; "CL"	;@08BE8
	jne	@@2	;@08BEC
	or	ch, 1	;@08BEE
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08BF1
	call	EMIT_0F_OPCODE	;@08BF5
	jmp	FLUSH_EMITTED	;@08BF8
@@1:	call	BYTE_VALUE	;@08BFB
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08BFE
	call	EMIT_0F_OPCODE	;@08C02
	mov	es, word ptr ds:[MIDDLE_OPERAND]	;@08C05
	call	EMIT_IMM8	;@08C09
	jmp	FLUSH_EMITTED	;@08C0C
@@2:	mov	ax, 67h	;@08C0F
	call	ERROR_REPORT_AX	;@08C12
	jmp	FLUSH_EMITTED	;@08C15
; ENC_386_NO_OPERANDS_BODY: the operand-size prefix and the opcode CL.
ENC_386_NO_OPERANDS_BODY:	call	CLEAR_EMITTED	;@08C18
	call	EMIT_OPSIZE_32	;@08C1B
	mov	al, cl	;@08C1E
	call	EMIT_BYTE	;@08C20
	jmp	FLUSH_EMITTED	;@08C23
; ENC_LOAD_FAR_386_BODY: the encoding ENC_LOAD_FAR_386 chooses (its operands checked, the bytes emitted).
ENC_LOAD_FAR_386_BODY:	call	START_TWO_OPERANDS	;@08C26
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08C29
	call	WARN_NEEDS_BRACKETS	;@08C2D
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08C30
	call	ERROR_NOT_SCALAR	;@08C34
	call	MATCH_WIDER_RIGHT_2	;@08C37
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08C3A
	call	NEED_REGISTER	;@08C3E
	mov	ch, cl	;@08C41
	call	REGISTER_FIELD_SHIFTED	;@08C43
	call	EMIT_OPERAND_SIZE	;@08C46
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08C49
	call	ERROR_IMMEDIATE	;@08C4D
	call	EMIT_0F_OPCODE	;@08C50
	jmp	FLUSH_EMITTED	;@08C53
; ENC_BSWAP: the encoder of BSWAP.
ENC_BSWAP:	call	START_ONE_OPERAND	;@08C56
	call	WARN_NEEDS_BRACKETS	;@08C59
	call	NEED_WORD_SIZE	;@08C5C
	call	NEED_REGISTER	;@08C5F
	call	EMIT_OPERAND_SIZE	;@08C62
	call	REGISTER_FIELD	;@08C65
	mov	cl, al	;@08C68
	or	cl, 0C8h	;@08C6A
	mov	al, 0Fh	;@08C6D
	call	EMIT_BYTE	;@08C6F
	mov	al, cl	;@08C72
	call	EMIT_BYTE	;@08C74
	jmp	FLUSH_EMITTED	;@08C77
; ENC_EXCHANGE_ADD_BODY: the encoding ENC_EXCHANGE_ADD chooses (its operands checked, the bytes emitted).
ENC_EXCHANGE_ADD_BODY:	call	START_TWO_OPERANDS	;@08C7A
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08C7D
	call	WARN_NEEDS_BRACKETS	;@08C81
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08C84
	call	WARN_NEEDS_BRACKETS	;@08C88
	call	MATCH_SIZES	;@08C8B
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08C8E
	call	NEED_REG_OR_MEMORY	;@08C92
	call	EMIT_OPERAND_SIZE	;@08C95
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08C98
	call	NEED_REGISTER	;@08C9C
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh	;@08C9F
	mov	ch, cl	;@08CA4
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08CA6
	call	REGISTER_FIELD_SHIFTED	;@08CAA
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08CAD
	call	EMIT_0F_OPCODE_SIZED	;@08CB1
	jmp	FLUSH_EMITTED	;@08CB4
; ENC_INVLPG: the encoder of INVLPG.
ENC_INVLPG:	call	START_ONE_OPERAND	;@08CB7
	call	WARN_NEEDS_BRACKETS	;@08CBA
	call	ERROR_IMMEDIATE	;@08CBD
	mov	ch, 1	;@08CC0
	mov	cl, 38h	;@08CC2
	call	EMIT_0F_OPCODE	;@08CC4
	jmp	FLUSH_EMITTED	;@08CC7
; REGISTER_NUMBER: AX = the register symbol AX's number in its group: 0-7 for AL..BH, EAX..EDI and
; AX..DI; the segment registers ES, CS, SS, DS, FS, GS give 8-13, and CR0, CR2, CR3 8-10, DR0-DR3,
; DR6, DR7 11-16, TR3-TR7 17-21.
REGISTER_NUMBER:	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@08CCA
	shr	ax, 1	;@08CCE
	cmp	ax, 8	;@08CD0
	jb	@@1	;@08CD3
	sub	ax, 8	;@08CD5
	cmp	ax, 16h	;@08CD8
	jb	@@1	;@08CDB
	sub	ax, 16h	;@08CDD
@@1:	ret	;@08CE0
; OPERAND_BASE_SEGMENT: AX = the segment register the memory operand ES's registers imply: SS when
; its base register (OPND_FLAGS 40h) or index register (OPND_FLAGS 10h) is SP or BP (ESP, EBP),
; else DEFAULT_SEGMENT_REG (DS, or ES for a string destination).
OPERAND_BASE_SEGMENT:	test	byte ptr es:[OPND_FLAGS], 40h	;@08CE1
	je	@@1	;@08CE7
	mov	ax, word ptr es:[OPND_BASE]	;@08CE9
	call	REGISTER_NUMBER	;@08CED
	and	al, 6	;@08CF0
	cmp	al, 4	;@08CF2
	je	@@2	;@08CF4
	test	byte ptr es:[OPND_FLAGS], 10h	;@08CF6
	je	@@1	;@08CFC
	mov	ax, word ptr es:[OPND_INDEX]	;@08CFE
	call	REGISTER_NUMBER	;@08D02
	and	al, 6	;@08D05
	cmp	al, 4	;@08D07
	je	@@2	;@08D09
@@1:	mov	ax, word ptr ds:[DEFAULT_SEGMENT_REG]	;@08D0B
	ret	;@08D0E
@@2:	mov	ax, word ptr ds:[REGISTER_SYMBOLS+80]	; "SS"	;@08D0F
	ret	;@08D12
; REGISTER_FIELD, REGISTER_FIELD_SHIFTED: AL = the number (REGISTER_NUMBER) of the register
; operand ES (OPND_FLAGS 40h, OPND_BASE); a segment or special register (number 8 or more) gives
; "Illegal use of segment register" (3Eh) and 0; for an operand without a register AL is left as
; it was. REGISTER_FIELD_SHIFTED puts the number shifted into a ModR/M byte's reg field (shl 3) in
; CL and AL.
REGISTER_FIELD:	test	byte ptr es:[OPND_FLAGS], 40h	;@08D13
	je	@@1	;@08D19
	mov	ax, word ptr es:[OPND_BASE]	;@08D1B
	call	REGISTER_NUMBER	;@08D1F
	cmp	al, 8	;@08D22
	jae	@@2	;@08D24
@@1:	ret	;@08D26
@@2:	mov	ax, 3Eh	;@08D27
	call	ERROR_REPORT_AX	;@08D2A
	xor	al, al	;@08D2D
	ret	;@08D2F
REGISTER_FIELD_SHIFTED:	call	REGISTER_FIELD	;@08D30
	shl	al, 1	;@08D33
	shl	al, 1	;@08D35
	shl	al, 1	;@08D37
	mov	cl, al	;@08D39
	ret	;@08D3B
; EMIT_SIZED_IMMEDIATE: the opcode CL (with the word bit) and the immediate.
EMIT_SIZED_IMMEDIATE:	cmp	byte ptr es:[OPND_SIZE], 1	;@08D3C
	je	@@1	;@08D42
	or	cl, 1	;@08D44
@@1:	mov	al, cl	;@08D47
	call	EMIT_BYTE	;@08D49
	jmp	EMIT_IMMEDIATE	;@08D4C
; INDIRECT_JUMP_FORM: emit an indirect JMP or CALL through the register or memory operand ES: FFh
; with reg field CL (20h JMP, 10h CALL; CL or 8 for the far form), the form chosen by the size: a
; word is near; without .386 any other size is far; under .386 six bytes are far with a 32-bit
; offset, and other sizes near 32-bit when OPND_STATE bit 1 is set or (bit 0 clear) the current
; segment is USE32, else far 16-bit; with the operand-size prefix each form needs.
INDIRECT_JUMP_FORM:	mov	al, byte ptr es:[OPND_SIZE]	;@08D4F
	cmp	al, 2	;@08D53
	je	@@2	;@08D55
	test	word ptr ds:[MODE_FLAGS], 8	;@08D57
	je	@@1	;@08D5D
	cmp	al, 5	;@08D5F
	je	@@3	;@08D61
	mov	al, byte ptr es:[OPND_STATE]	;@08D63
	test	al, 2	;@08D67
	jne	@@4	;@08D69
	test	al, 1	;@08D6B
	jne	@@1	;@08D6D
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@08D6F
	and	ax, ax	;@08D72
	je	@@1	;@08D74
	call	SEGMENT_USE32_FLAG	;@08D76
	jne	@@4	;@08D79
@@1:	or	cl, 8	;@08D7B
@@2:	call	EMIT_OPSIZE_16	;@08D7E
	mov	ch, 0FFh	;@08D81
	jmp	EMIT_OPCODE_CH	;@08D83
@@3:	or	cl, 8	;@08D86
@@4:	call	EMIT_OPSIZE_32	;@08D89
	mov	ch, 0FFh	;@08D8C
	jmp	EMIT_OPCODE_CH	;@08D8E
; EMIT_RELATIVE_JUMP: emit a near jump or call: CHECK_NEAR_TARGET, then the opcode CL (E8h, E9h,
; or a Jcc's second byte) and the displacement from the end of the instruction to the target ES:
; 32-bit when IS_32BIT_OPERAND, else 16-bit, each with the operand-size prefix it needs
; (EMIT_OPSIZE_32, EMIT_OPSIZE_16); JUMP_DISP_32 and JUMP_DISP_16 make the field, and JUMP_DISP_16
; checks the range.
EMIT_RELATIVE_JUMP:	call	CHECK_NEAR_TARGET	;@08D91
	call	MINUS_LOCATION	;@08D94
	call	OPERAND_ADDRESS_SIZE	;@08D97
	inc	al	;@08D9A
	xor	ah, ah	;@08D9C
	sub	word ptr es:[OPND_VALUE], ax	;@08D9E
	sbb	word ptr es:[OPND_VALUE_HIGH], 0	;@08DA3
	sbb	byte ptr es:[OPND_VALUE_TOP], 0	;@08DA9
	call	IS_32BIT_OPERAND	;@08DAF
	jae	@@1	;@08DB2
	call	JUMP_DISP_32	;@08DB4
	call	EMIT_OPSIZE_32	;@08DB7
	mov	al, cl	;@08DBA
	call	EMIT_BYTE	;@08DBC
	jmp	EMIT_IMM32	;@08DBF
@@1:	call	JUMP_DISP_16	;@08DC2
	call	EMIT_OPSIZE_16	;@08DC5
	mov	al, cl	;@08DC8
	call	EMIT_BYTE	;@08DCA
	jmp	EMIT_IMM16	;@08DCD
; EMIT_FAR_DIRECT: a direct far JMP or CALL (16- or 32-bit offset).
EMIT_FAR_DIRECT:	call	IS_32BIT_OPERAND	;@08DD0
	jae	@@1	;@08DD3
	call	CHECK_NO_REGISTERS	;@08DD5
	call	EMIT_OPSIZE_32	;@08DD8
	mov	al, cl	;@08DDB
	call	EMIT_BYTE	;@08DDD
	jmp	EMIT_FAR_32	;@08DE0
@@1:	call	FAR16_OFFSET_VALUE	;@08DE3
	call	EMIT_OPSIZE_16	;@08DE6
	mov	al, cl	;@08DE9
	call	EMIT_BYTE	;@08DEB
	jmp	EMIT_FAR_16	;@08DEE
; EMIT_SHORT_JUMP: emit a short jump: CHECK_NEAR_TARGET, then the opcode CL (EBh, a Jcc, a loop or
; JCXZ) and the one-byte displacement to the target ES (its value less the location counter and 2;
; JUMP_DISP_8 checks the range).
EMIT_SHORT_JUMP:	call	CHECK_NEAR_TARGET	;@08DF1
	call	MINUS_LOCATION	;@08DF4
	sub	word ptr es:[OPND_VALUE], 2	;@08DF7
	sbb	word ptr es:[OPND_VALUE_HIGH], 0	;@08DFD
	sbb	byte ptr es:[OPND_VALUE_TOP], 0	;@08E03
	call	JUMP_DISP_8	;@08E09
	mov	al, cl	;@08E0C
	call	EMIT_BYTE	;@08E0E
	jmp	EMIT_IMM8	;@08E11
; CHECK_NEAR_TARGET: a near jump or call must stay in the segment CS is assumed to: else "Near
; jump or call to different CS".
CHECK_NEAR_TARGET:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@08E14
	test	word ptr ds:[MODE_FLAGS], 1000h	;@08E17
	jne	@@1	;@08E1D
	push	es	;@08E1F
	mov	es, word ptr ds:[REGISTER_SYMBOLS+78]	; "CS"	;@08E20
	push	cx	;@08E24
	call	SYMBOL_CURRENT_VALUE	;@08E25
	pop	cx	;@08E28
	mov	es, ax	;@08E29
	cmp	word ptr es:[OPND_SYMBOL], 0	;@08E2B
	jne	@@3	;@08E31
	mov	ax, word ptr es:[OPND_SEGMENT]	;@08E33
	test	byte ptr es:[OPND_FLAGS], 4	;@08E37
	pop	es	;@08E3D
	je	@@4	;@08E3E
@@1:	and	ax, ax	;@08E40
	je	@@4	;@08E42
	mov	dx, ax	;@08E44
	mov	ax, word ptr es:[OPND_FRAME]	;@08E46
	and	ax, ax	;@08E4A
	je	@@4	;@08E4C
	push	es	;@08E4E
	mov	es, ax	;@08E4F
	call	OUTERMOST_SEGMENT	;@08E51
	call	SEGMENT_FRAME_SYMBOL	;@08E54
	xchg	ax, dx	;@08E57
	mov	es, ax	;@08E58
	call	OUTERMOST_SEGMENT	;@08E5A
	call	SEGMENT_FRAME_SYMBOL	;@08E5D
	pop	es	;@08E60
	cmp	ax, dx	;@08E61
	je	@@2	;@08E63
	mov	ax, dx	;@08E65
	call	IS_EXTERNAL_SYMBOL	;@08E67
	je	@@4	;@08E6A
@@2:	ret	;@08E6C
@@3:	pop	es	;@08E6D
	ret	;@08E6E
@@4:	push	cx	;@08E6F
	mov	cx, 88h	;@08E70
	call	ERROR_REPORT	;@08E73
	pop	cx	;@08E76
	ret	;@08E77
; STRING_OPERAND: a string instruction's operand: EMIT_SEGMENT_PREFIX, then the sized opcode.
STRING_OPERAND:	call	EMIT_SEGMENT_PREFIX	;@08E78
; EMIT_SIZED_OPCODE: the opcode CL, with its word bit set unless the operand ES is a byte.
EMIT_SIZED_OPCODE:	cmp	byte ptr es:[OPND_SIZE], 1	;@08E7B
	je	@@1	;@08E81
	or	cl, 1	;@08E83
@@1:	mov	al, cl	;@08E86
	jmp	EMIT_BYTE	;@08E88
; EMIT_FPU_SIZED, EMIT_FPU_OPCODE: a coprocessor instruction with a memory operand ES: the opcode
; CH (EMIT_FPU_SIZED sets its bit 2, CH or 4, unless the operand is a doubleword), then the ModR/M
; byte and displacement. Without /e an FWAIT comes first, except when a 287 or 387 is selected
; (MODE_FLAGS 400h, set by .287 and .387 and also by .286 and later); under /e the FWAIT comes
; with the emulator's fixup (slot 5650h, or with a segment override the fixups from
; FPU_SEG_FIXUPS_1 and FPU_SEG_FIXUPS_2 where nonzero, and the override byte); a
; forward-referenced operand gets a plain FWAIT.
EMIT_FPU_SIZED:	cmp	byte ptr es:[OPND_SIZE], 3	;@08E8B
	je	EMIT_FPU_OPCODE	;@08E91
	or	ch, 4	;@08E93
EMIT_FPU_OPCODE:	test	word ptr ds:[MODE_FLAGS], 40h	;@08E96
	je	@@4	;@08E9C
	cmp	word ptr es:[OPND_SYMBOL], 0	;@08E9E
	jne	@@5	;@08EA4
	call	CHECK_SEGMENT_OVERRIDE	;@08EA6
	je	@@3	;@08EA9
	call	REGISTER_NUMBER	;@08EAB
	sub	al, 8	;@08EAE
	cbw	;@08EB0
	shl	ax, 1	;@08EB1
	mov	bx, ax	;@08EB3
	mov	di, word ptr [bx+FPU_SEG_FIXUPS_1]	;@08EB5
	and	di, di	;@08EB9
	je	@@1	;@08EBB
	push	bx	;@08EBD
	call	EMULATOR_FIXUP	;@08EBE
	pop	bx	;@08EC1
@@1:	push	bx	;@08EC2
	mov	al, 9Bh	;@08EC3
	call	EMIT_BYTE	;@08EC5
	pop	bx	;@08EC8
	mov	di, word ptr [bx+FPU_SEG_FIXUPS_2]	;@08EC9
	and	di, di	;@08ECD
	je	@@2	;@08ECF
	push	bx	;@08ED1
	call	EMULATOR_FIXUP	;@08ED2
	pop	bx	;@08ED5
@@2:	mov	al, bl	;@08ED6
	shr	al, 1	;@08ED8
	mov	bx, SEGMENT_PREFIXES	;@08EDA
	xlat	;@08EDD
	call	EMIT_OVERRIDE_BYTE	;@08EDE
	call	EMIT_ADSIZE	;@08EE1
	mov	al, ch	;@08EE4
	call	EMIT_BYTE	;@08EE6
	jmp	EMIT_MODRM	;@08EE9
@@3:	mov	di, REGISTER_SYMBOLS+66h	;@08EEC
	call	EMULATOR_FIXUP	;@08EEF
	mov	al, 9Bh	;@08EF2
	call	EMIT_BYTE	;@08EF4
	call	EMIT_ADSIZE	;@08EF7
	mov	al, ch	;@08EFA
	call	EMIT_BYTE	;@08EFC
	jmp	EMIT_MODRM	;@08EFF
@@4:	test	word ptr ds:[MODE_FLAGS], 400h	;@08F02
	jne	EMIT_OPCODE_CH	;@08F08
@@5:	mov	al, 9Bh	;@08F0A
	call	EMIT_BYTE	;@08F0C
	jmp	short EMIT_OPCODE_CH	;@08F0F
; EMIT_OPCODE_CH_SIZED, EMIT_OPCODE_CH: the opcode CH (word bit set unless a byte operand),
; after the CS override check, then the ModR/M byte and displacement.
EMIT_OPCODE_CH_SIZED:	cmp	byte ptr es:[OPND_SIZE], 1	;@08F11
	je	EMIT_OPCODE_CH	;@08F17
	or	ch, 1	;@08F19
EMIT_OPCODE_CH:	call	EMIT_SEGMENT_PREFIX	;@08F1C
; EMIT_OPCODE_MODRM: the opcode byte CH, then the ModR/M bytes.
EMIT_OPCODE_MODRM:	mov	al, ch	;@08F1F
	call	EMIT_BYTE	;@08F21
	jmp	EMIT_MODRM	;@08F24
; EMIT_FPU_REGISTER_FORM: a coprocessor instruction on a stack register: under /e the emulator's
; fixup (slot 5650h) and an FWAIT; otherwise an FWAIT unless a 287 or 387 is selected (MODE_FLAGS
; 400h, set by .287 and .387 and also by .286 and later); then CH, and CL or C0h or the ST(i)
; number of ES (OPND_VALUE). (formerly EMIT_FPU_PREFIX).
EMIT_FPU_REGISTER_FORM:	test	word ptr ds:[MODE_FLAGS], 40h	;@08F27
	je	@@1	;@08F2D
	mov	di, REGISTER_SYMBOLS+66h	;@08F2F
	call	EMULATOR_FIXUP	;@08F32
	jmp	short @@2	;@08F35
@@1:	test	word ptr ds:[MODE_FLAGS], 400h	;@08F37
	jne	@@3	;@08F3D
@@2:	mov	al, 9Bh	;@08F3F
	call	EMIT_BYTE	;@08F41
@@3:	mov	al, ch	;@08F44
	call	EMIT_BYTE	;@08F46
	mov	al, cl	;@08F49
	or	al, 0C0h	;@08F4B
	or	al, byte ptr es:[OPND_VALUE]	;@08F4D
	jmp	EMIT_BYTE	;@08F52
; EMIT_0F_OPCODE_SIZED, EMIT_0F_OPCODE: a two-byte opcode 0Fh, CH (word bit set unless a byte
; operand), then the ModR/M byte and displacement.
EMIT_0F_OPCODE_SIZED:	cmp	byte ptr es:[OPND_SIZE], 1	;@08F55
	je	EMIT_0F_OPCODE	;@08F5B
	or	ch, 1	;@08F5D
EMIT_0F_OPCODE:	call	EMIT_SEGMENT_PREFIX	;@08F60
	mov	al, 0Fh	;@08F63
	call	EMIT_BYTE	;@08F65
	mov	al, ch	;@08F68
	call	EMIT_BYTE	;@08F6A
	jmp	EMIT_MODRM	;@08F6D
; START_OPERAND_ONLY: an encoder begins with the operand ES kept ([55D2h]) and the line's code bytes
; cleared, not resolved.
START_OPERAND_ONLY:	mov	word ptr ds:[LEFT_OPERAND], es	;@08F70
	push	es	;@08F74
	call	CLEAR_EMITTED	;@08F75
	pop	es	;@08F78
	ret	;@08F79
; START_ONE_OPERAND, START_TWO_OPERANDS, START_THREE_OPERANDS, START_OPERAND_ONLY: an encoder
; begins: DEST_WRITTEN_FLAG cleared, the operands kept (ONE: ES at [55D2h]; TWO: AX left at
; [55D2h], ES right at [55D6h]; THREE: DX left, AX middle at [55D4h], ES right), the line's code
; bytes cleared and every operand made final (RESOLVE_OPERAND), CX kept; ES is left at the last
; operand. START_OPERAND_ONLY (above) only keeps ES and clears the code bytes.
START_ONE_OPERAND:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0	;@08F7A
	mov	word ptr ds:[LEFT_OPERAND], es	;@08F7F
	call	CLEAR_EMITTED	;@08F83
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08F86
	push	cx	;@08F8A
	call	RESOLVE_OPERAND	;@08F8B
	pop	cx	;@08F8E
	ret	;@08F8F
START_TWO_OPERANDS:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0	;@08F90
	mov	word ptr ds:[LEFT_OPERAND], ax	;@08F95
	mov	word ptr ds:[RIGHT_OPERAND], es	;@08F98
	call	CLEAR_EMITTED	;@08F9C
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08F9F
	push	cx	;@08FA3
	call	RESOLVE_OPERAND	;@08FA4
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08FA7
	call	RESOLVE_OPERAND	;@08FAB
	pop	cx	;@08FAE
	ret	;@08FAF
START_THREE_OPERANDS:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0	;@08FB0
	mov	word ptr ds:[LEFT_OPERAND], dx	;@08FB5
	mov	word ptr ds:[MIDDLE_OPERAND], ax	;@08FB9
	mov	word ptr ds:[RIGHT_OPERAND], es	;@08FBC
	call	CLEAR_EMITTED	;@08FC0
	mov	es, word ptr ds:[LEFT_OPERAND]	;@08FC3
	push	cx	;@08FC7
	call	RESOLVE_OPERAND	;@08FC8
	mov	es, word ptr ds:[MIDDLE_OPERAND]	;@08FCB
	call	RESOLVE_OPERAND	;@08FCF
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@08FD2
	call	RESOLVE_OPERAND	;@08FD6
	pop	cx	;@08FD9
	ret	;@08FDA
; ERROR_REPORT_AX: ERROR_REPORT of the error AX, keeping CX.
ERROR_REPORT_AX:	push	cx	;@08FDB
	mov	cx, ax	;@08FDC
	call	ERROR_REPORT	;@08FDE
	pop	cx	;@08FE1
	ret	;@08FE2
; ERROR_REPORT_AX_CLEAR, VALUE_ERROR_AX: ERROR_REPORT_CLEAR and VALUE_ERROR for the error AX.
ERROR_REPORT_AX_CLEAR:	push	cx	;@08FE3
	mov	cx, ax	;@08FE4
	call	ERROR_REPORT_CLEAR	;@08FE6
	pop	cx	;@08FE9
	ret	;@08FEA
; ERROR_JUMP_OUT_OF_RANGE: "Relative jump out of range by n bytes" (error 833h, through
; VALUE_ERROR_AX, which clears the operand's value), n (DX:DI) being how far the displacement in
; ES goes beyond the limit AX (7Fh short, 7FFFh near) either way; CX kept. (formerly
; DISP_FROM_LOCATION).
ERROR_JUMP_OUT_OF_RANGE:	test	byte ptr es:[OPND_VALUE_TOP], 80h	;@08FEB
	je	@@1	;@08FF1
	mov	dx, 0FFFFh	;@08FF3
	xor	ax, dx	;@08FF6
	mov	di, ax	;@08FF8
	sub	di, word ptr es:[OPND_VALUE]	;@08FFA
	sbb	dx, word ptr es:[OPND_VALUE_HIGH]	;@08FFF
	jmp	short @@2	;@09004
@@1:	mov	di, word ptr es:[OPND_VALUE]	;@09006
	sub	di, ax	;@0900B
	mov	dx, word ptr es:[OPND_VALUE_HIGH]	;@0900D
	sbb	dx, 0	;@09012
@@2:	mov	ax, 833h	;@09015
VALUE_ERROR_AX:	push	cx	;@09018
	mov	cx, ax	;@09019
	call	VALUE_ERROR	;@0901B
	pop	cx	;@0901E
	ret	;@0901F
; JMP_TARGET_KIND, CALL_TARGET_KIND: whether JMP's or CALL's operand ES (not in memory) is a
; direct target: no carry for a code label of kind 88h (near) or 89h (far), for JMP also 87h
; (SHORT), and for kind 80h unless it has a segment override outside Ideal mode
; (JMP_OVERRIDE_TEST); carry otherwise, for the indirect register or memory form.
JMP_TARGET_KIND:	mov	al, byte ptr es:[OPND_SIZE]	;@09020
	cmp	al, 80h	;@09024
	je	JMP_OVERRIDE_TEST	;@09026
	cmp	al, 87h	;@09028
	je	JMP_TARGET_KIND_RET	;@0902A
	cmp	al, 88h	;@0902C
	je	JMP_TARGET_KIND_RET	;@0902E
	cmp	al, 89h	;@09030
	je	JMP_TARGET_KIND_RET	;@09032
	stc	;@09034
; JMP_TARGET_KIND_RET: the RET (carry clear) shared by JMP_TARGET_KIND and JMP_OVERRIDE_TEST.
; (formerly ERROR_REPORT_AX_RET).
JMP_TARGET_KIND_RET:	ret	;@09035
; JMP_OVERRIDE_TEST: carry for a JMP target with a segment override (outside Ideal mode).
JMP_OVERRIDE_TEST:	test	word ptr ds:[MODE_FLAGS], 1000h	;@09036
	jne	JMP_TARGET_KIND_RET	;@0903C
	cmp	word ptr es:[OPND_OVERRIDE], 0	;@0903E
	je	JMP_TARGET_KIND_RET	;@09044
	stc	;@09046
	ret	;@09047
CALL_TARGET_KIND:	mov	al, byte ptr es:[OPND_SIZE]	;@09048
	cmp	al, 80h	;@0904C
	je	@@2	;@0904E
	cmp	al, 88h	;@09050
	je	@@1	;@09052
	cmp	al, 89h	;@09054
	je	@@1	;@09056
	stc	;@09058
@@1:	ret	;@09059
@@2:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0905A
	jne	@@1	;@09060
	cmp	word ptr es:[OPND_OVERRIDE], 0	;@09062
	je	@@1	;@09068
	stc	;@0906A
	ret	;@0906B
; NEED_POINTER: the operand ES must be a memory reference: else "Expecting pointer type".
NEED_POINTER:	mov	al, byte ptr es:[OPND_SIZE]	;@0906C
	test	al, 80h	;@09070
	je	@@1	;@09072
	ret	;@09074
@@1:	mov	byte ptr es:[OPND_SIZE], 0	;@09075
	call	CHECK_POINTER_KIND	;@0907B
	call	OPERAND_AS_POINTER	;@0907E
	mov	ax, 42h	;@09081
	jmp	ERROR_REPORT_AX	;@09084
; ERROR_NOT_SCALAR: "Expecting scalar type" when the operand ES is a memory reference.
ERROR_NOT_SCALAR:	test	byte ptr es:[OPND_SIZE], 80h	;@09087
	jne	@@1	;@0908D
	ret	;@0908F
@@1:	push	cx	;@09090
	call	OPERAND_VALUE_FORM	;@09091
	pop	cx	;@09094
	mov	ax, 15h	;@09095
	jmp	ERROR_REPORT_AX	;@09098
; WARN_NEEDS_BRACKETS: an address operand ES written without brackets (OPND_SIZE bit 7) is made a
; memory operand (MAKE_MEMORY_OPERAND) in any mode; in Ideal mode with the warning on
; (WARNING_FLAGS 1), "Pointer expression needs brackets" (8040h).
WARN_NEEDS_BRACKETS:	test	byte ptr es:[OPND_SIZE], 80h	;@0909B
	jne	@@1	;@090A1
	ret	;@090A3
@@1:	call	MAKE_MEMORY_OPERAND	;@090A4
	test	word ptr ds:[MODE_FLAGS], 1000h	;@090A7
	jne	@@3	;@090AD
@@2:	ret	;@090AF
@@3:	test	word ptr ds:[WARNING_FLAGS], 1	;@090B0
	je	@@2	;@090B6
	mov	ax, 8040h	;@090B8
	jmp	ERROR_REPORT_AX	;@090BB
; NEED_CODE_TARGET: a jump's operand must be a code pointer (kinds 80h, 87h-89h), else "Argument to
; operation or instruction has illegal size".
NEED_CODE_TARGET:	call	NEED_POINTER	;@090BE
	mov	al, byte ptr es:[OPND_SIZE]	;@090C1
	cmp	al, 80h	;@090C5
	je	@@1	;@090C7
	cmp	al, 87h	;@090C9
	je	@@1	;@090CB
	cmp	al, 88h	;@090CD
	je	@@1	;@090CF
	cmp	al, 89h	;@090D1
	jne	@@2	;@090D3
@@1:	ret	;@090D5
@@2:	mov	byte ptr es:[OPND_SIZE], 80h	;@090D6
	mov	ax, 16h	;@090DC
	jmp	ERROR_REPORT_AX	;@090DF
; CHECK_OPERAND_SIZE: an expression operand ES must be at most a doubleword (OPND_SIZE below 4): a
; larger size code has its size cleared and "Argument to operation or instruction has illegal
; size" (error 16h, ERROR_ILLEGAL_SIZE).
CHECK_OPERAND_SIZE:	cmp	byte ptr es:[OPND_SIZE], 4	;@090E2
	jae	@@1	;@090E8
	ret	;@090EA
; ERROR_ILLEGAL_SIZE: "Argument to operation or instruction has illegal size" (error 16h); the operand size cleared.
ERROR_ILLEGAL_SIZE	label	near
@@1:	mov	byte ptr es:[OPND_SIZE], 0	;@090EB
	mov	ax, 16h	;@090F1
	jmp	ERROR_REPORT_AX	;@090F4
; SIZE_BYTE, SIZE_WORD, SIZE_TBYTE: MATCH_OPERAND_SIZE with a byte, a word, or ten bytes (the size
; codes at +0, as DEFINE_DATA's: 1 byte, 2 word, 3 doubleword, 4 quadword, 5 six bytes, 6 ten bytes).
SIZE_BYTE:	mov	al, 1	;@090F7
; MATCH_OPERAND_SIZE: give the operand ES the size AL (OPND_SIZE), always; when it already had
; another nonzero size, "Argument to operation or instruction has illegal size" (error 16h). (The
; code after it, at 09113h, has no label and is never reached.)
MATCH_OPERAND_SIZE:	cmp	byte ptr es:[OPND_SIZE], 0	;@090F9
	je	@@1	;@090FF
	cmp	byte ptr es:[OPND_SIZE], al	;@09101
@@1:	mov	byte ptr es:[OPND_SIZE], al	;@09106
	jne	@@2	;@0910A
	ret	;@0910C
@@2:	mov	ax, 16h	;@0910D
	jmp	ERROR_REPORT_AX	;@09110
	call	OPERAND_TYPE_SIZE	;@09113
	jb	@@3	;@09116
	mov	al, byte ptr es:[OPND_SIZE]	;@09118
	cmp	al, 3	;@0911C
	jae	ERROR_ILLEGAL_SIZE	;@0911E
	ret	;@09120
@@3:	mov	byte ptr es:[OPND_SIZE], 2	;@09121
	mov	ax, 8020h	;@09127
	jmp	ERROR_REPORT_AX	;@0912A
SIZE_WORD:	mov	al, 2	;@0912D
	jmp	MATCH_OPERAND_SIZE	;@0912F
; NEED_WORD_SIZE, NEED_REGISTER_SIZE, NEED_REAL_SIZE, NEED_REAL_OR_TBYTE, NEED_INTEGER_SIZE,
; NEED_WORD_OR_DWORD, NEED_JUMP_SIZE, NEED_QWORD_OR_PWORD, NEED_POINTER_SIZE, NEED_WORD_386: the
; operand ES must have a size the instruction takes (codes 1 byte, 2 word, 3 doubleword, 4
; quadword, 5 six bytes, 6 ten bytes): a word, or a doubleword under .386; a byte or word, or a
; doubleword under .386; a doubleword or quadword (a real); those or ten bytes; a word, doubleword
; or quadword (an integer); a word or doubleword; a word, doubleword or quadword, or six bytes
; under .386 (an indirect jump); a quadword or six bytes; a word or doubleword, or six bytes under
; .386 (PUSH, POP, CALL arguments); a word, or a doubleword under .386. A missing size is given or
; reported (error 8020h; NEED_WORD_386 lets it pass), a wrong one reported (error 16h).
NEED_WORD_SIZE:	call	OPERAND_TYPE_SIZE	;@09131
	jb	@@2	;@09134
	mov	al, byte ptr es:[OPND_SIZE]	;@09136
	cmp	al, 2	;@0913A
	jb	@@4	;@0913C
	cmp	al, 4	;@0913E
	jae	@@4	;@09140
	cmp	al, 3	;@09142
	je	@@1	;@09144
	ret	;@09146
@@1:	test	word ptr ds:[MODE_FLAGS], 8	;@09147
	je	@@4	;@0914D
	ret	;@0914F
@@2:	test	word ptr ds:[MODE_FLAGS], 8	;@09150
	je	@@3	;@09156
	mov	ax, 8020h	;@09158
	jmp	short ERROR_DEFAULT_SIZE	;@0915B
@@3:	mov	byte ptr es:[OPND_SIZE], 2	;@0915D
	ret	;@09163
@@4:	mov	ax, 16h	;@09164
; ERROR_DEFAULT_SIZE: the operand given its default size, then ERROR_REPORT_AX.
ERROR_DEFAULT_SIZE:	push	ax	;@09167
	call	SEGMENT_WORD_SIZE	;@09168
	mov	byte ptr es:[OPND_SIZE], al	;@0916B
	pop	ax	;@0916F
	jmp	ERROR_REPORT_AX	;@09170
NEED_REGISTER_SIZE:	call	OPERAND_TYPE_SIZE	;@09173
	jb	@@2	;@09176
	mov	al, byte ptr es:[OPND_SIZE]	;@09178
	cmp	al, 4	;@0917C
	jae	@@3	;@0917E
	cmp	al, 3	;@09180
	je	@@1	;@09182
	ret	;@09184
@@1:	test	word ptr ds:[MODE_FLAGS], 8	;@09185
	je	@@3	;@0918B
	ret	;@0918D
@@2:	mov	ax, 8020h	;@0918E
	jmp	ERROR_DEFAULT_SIZE	;@09191
@@3:	mov	ax, 16h	;@09193
	jmp	ERROR_DEFAULT_SIZE	;@09196
; SIZE_TBYTE: MATCH_OPERAND_SIZE with ten bytes (size code 6).
SIZE_TBYTE:	mov	al, 6	;@09198
	jmp	MATCH_OPERAND_SIZE	;@0919A
NEED_REAL_SIZE:	call	OPERAND_TYPE_SIZE	;@0919D
	jb	@@1	;@091A0
	mov	al, byte ptr es:[OPND_SIZE]	;@091A2
	cmp	al, 3	;@091A6
	jb	@@2	;@091A8
	cmp	al, 5	;@091AA
	jae	@@2	;@091AC
	cmp	al, 5	;@091AE
	je	@@2	;@091B0
	ret	;@091B2
@@1:	mov	ax, 8020h	;@091B3
	jmp	short ERROR_SIZE_REAL	;@091B6
@@2:	mov	ax, 16h	;@091B8
; ERROR_SIZE_REAL: the operand's size set to a quadword (size code 4) and the error AX reported
; (8020h for a missing size, 16h for a wrong one).
ERROR_SIZE_REAL:	mov	byte ptr es:[OPND_SIZE], 4	;@091BB
	jmp	ERROR_REPORT_AX	;@091C1
; NEED_REAL_OR_TBYTE: the operand ES must be a doubleword, quadword or ten bytes (FLD, FSTP): else
; error 16h or 8020h.
NEED_REAL_OR_TBYTE:	call	OPERAND_TYPE_SIZE	;@091C4
	jb	@@1	;@091C7
	mov	al, byte ptr es:[OPND_SIZE]	;@091C9
	cmp	al, 3	;@091CD
	jb	@@2	;@091CF
	cmp	al, 7	;@091D1
	jae	@@2	;@091D3
	cmp	al, 5	;@091D5
	je	@@2	;@091D7
	ret	;@091D9
@@1:	mov	ax, 8020h	;@091DA
	jmp	ERROR_SIZE_REAL	;@091DD
@@2:	mov	ax, 16h	;@091DF
	jmp	ERROR_SIZE_REAL	;@091E2
; NEED_INTEGER_SIZE: the operand ES must be a word, doubleword or quadword (FILD, FISTP): else error
; 16h or 8020h.
NEED_INTEGER_SIZE:	call	OPERAND_TYPE_SIZE	;@091E4
	jb	@@1	;@091E7
	mov	al, byte ptr es:[OPND_SIZE]	;@091E9
	cmp	al, 2	;@091ED
	jb	@@2	;@091EF
	cmp	al, 5	;@091F1
	jae	@@2	;@091F3
	cmp	al, 5	;@091F5
	je	@@2	;@091F7
	ret	;@091F9
@@1:	mov	ax, 8020h	;@091FA
	jmp	ERROR_SIZE_REAL	;@091FD
@@2:	mov	ax, 16h	;@091FF
	jmp	ERROR_SIZE_REAL	;@09202
; NEED_WORD_OR_DWORD: the operand ES must be a word or doubleword: else error 16h or 8020h and the
; size set to 3.
NEED_WORD_OR_DWORD:	call	OPERAND_TYPE_SIZE	;@09204
	jb	@@1	;@09207
	mov	al, byte ptr es:[OPND_SIZE]	;@09209
	cmp	al, 2	;@0920D
	jb	@@2	;@0920F
	cmp	al, 4	;@09211
	jae	@@2	;@09213
	ret	;@09215
@@1:	mov	ax, 8020h	;@09216
	jmp	short @@3	;@09219
@@2:	mov	ax, 16h	;@0921B
@@3:	mov	byte ptr es:[OPND_SIZE], 3	;@0921E
	jmp	ERROR_REPORT_AX	;@09224
; NEED_JUMP_SIZE: an indirect jump's operand size: word to quadword, six bytes only under .386
; a missing size gets the segment's word size (in Ideal mode error 8020h).
NEED_JUMP_SIZE:	call	OPERAND_TYPE_SIZE	;@09227
	jb	@@2	;@0922A
	mov	al, byte ptr es:[OPND_SIZE]	;@0922C
	cmp	al, 2	;@09230
	jb	@@4	;@09232
	cmp	al, 6	;@09234
	jae	@@4	;@09236
	cmp	al, 5	;@09238
	je	@@1	;@0923A
	ret	;@0923C
@@1:	test	word ptr ds:[MODE_FLAGS], 8	;@0923D
	je	@@4	;@09243
	ret	;@09245
@@2:	test	word ptr ds:[MODE_FLAGS], 1000h	;@09246
	jne	@@3	;@0924C
	call	SEGMENT_WORD_SIZE	;@0924E
	mov	byte ptr es:[OPND_SIZE], al	;@09251
	ret	;@09255
@@3:	mov	ax, 8020h	;@09256
	jmp	ERROR_DEFAULT_SIZE	;@09259
@@4:	mov	ax, 16h	;@0925C
	jmp	ERROR_DEFAULT_SIZE	;@0925F
; NEED_QWORD_OR_PWORD: the operand ES must be a quadword or six bytes: none becomes six bytes (in
; Ideal mode error 8020h).
NEED_QWORD_OR_PWORD:	call	OPERAND_TYPE_SIZE	;@09262
	jb	@@1	;@09265
	mov	al, byte ptr es:[OPND_SIZE]	;@09267
	cmp	al, 4	;@0926B
	jb	@@3	;@0926D
	cmp	al, 6	;@0926F
	jae	@@3	;@09271
	ret	;@09273
@@1:	test	word ptr ds:[MODE_FLAGS], 1000h	;@09274
	jne	@@2	;@0927A
	mov	byte ptr es:[OPND_SIZE], 5	;@0927C
	ret	;@09282
@@2:	mov	ax, 8020h	;@09283
	jmp	short @@4	;@09286
@@3:	mov	ax, 16h	;@09288
@@4:	mov	byte ptr es:[OPND_SIZE], 5	;@0928B
	jmp	ERROR_REPORT_AX	;@09291
; PUSH_OPERAND_SIZE: a pushed constant's size: one CONSTANT_SIZE leaves without a size becomes a
; word, or a doubleword when IS_32BIT_OPERAND (a 32-bit segment or override under .386); a sized
; one must be at most a word, or a doubleword under .386, else error 16h and the segment's word
; size (ERROR_DEFAULT_SIZE).
PUSH_OPERAND_SIZE:	call	CONSTANT_SIZE	;@09294
	jb	@@2	;@09297
	mov	al, byte ptr es:[OPND_SIZE]	;@09299
	cmp	al, 4	;@0929D
	jae	@@4	;@0929F
	cmp	al, 3	;@092A1
	je	@@1	;@092A3
	ret	;@092A5
@@1:	test	word ptr ds:[MODE_FLAGS], 8	;@092A6
	je	@@4	;@092AC
	ret	;@092AE
@@2:	call	IS_32BIT_OPERAND	;@092AF
	mov	byte ptr es:[OPND_SIZE], 2	;@092B2
	jae	@@3	;@092B8
	mov	byte ptr es:[OPND_SIZE], 3	;@092BA
@@3:	ret	;@092C0
@@4:	mov	ax, 16h	;@092C1
	jmp	ERROR_DEFAULT_SIZE	;@092C4
; NEED_POINTER_SIZE: the operand ES must be a word or doubleword, or six bytes under .386 (PUSH,
; POP, CALL arguments): else error 16h and the segment's word size; a missing size becomes a word,
; except under .386 (error 8020h and the segment's word size).
NEED_POINTER_SIZE:	call	OPERAND_TYPE_SIZE	;@092C7
	jb	@@2	;@092CA
	mov	al, byte ptr es:[OPND_SIZE]	;@092CC
	cmp	al, 2	;@092D0
	jb	@@4	;@092D2
	cmp	al, 5	;@092D4
	je	@@1	;@092D6
	cmp	al, 4	;@092D8
	jae	@@4	;@092DA
	ret	;@092DC
@@1:	test	word ptr ds:[MODE_FLAGS], 8	;@092DD
	je	@@4	;@092E3
	ret	;@092E5
@@2:	test	word ptr ds:[MODE_FLAGS], 8	;@092E6
	je	@@3	;@092EC
	mov	ax, 8020h	;@092EE
	jmp	ERROR_DEFAULT_SIZE	;@092F1
@@3:	mov	byte ptr es:[OPND_SIZE], 2	;@092F4
	ret	;@092FA
@@4:	mov	ax, 16h	;@092FB
	jmp	ERROR_DEFAULT_SIZE	;@092FE
; NEED_WORD_386: the operand ES must be a word, or a doubleword under .386: else error 16h; a
; missing size is let pass.
NEED_WORD_386:	call	OPERAND_TYPE_SIZE	;@09301
	jb	@@1	;@09304
	mov	al, byte ptr es:[OPND_SIZE]	;@09306
	cmp	al, 2	;@0930A
	jb	@@2	;@0930C
	cmp	al, 4	;@0930E
	jae	@@2	;@09310
	test	word ptr ds:[MODE_FLAGS], 8	;@09312
	jne	@@1	;@09318
	cmp	al, 3	;@0931A
	je	@@2	;@0931C
@@1:	ret	;@0931E
@@2:	mov	ax, 16h	;@0931F
	jmp	ERROR_DEFAULT_SIZE	;@09322
; MATCH_SIZES_2, MATCH_WORD_SIZES: MATCH_SIZES for instructions whose right operand may be an
; immediate (it takes the left's size), or that take only words and doublewords.
MATCH_SIZES_2:	mov	es, word ptr ds:[LEFT_OPERAND]	;@09325
	call	OPERAND_TYPE_SIZE	;@09329
	jb	@@2	;@0932C
	mov	al, byte ptr es:[OPND_SIZE]	;@0932E
	cmp	al, 4	;@09332
	jae	@@4	;@09334
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@09336
@@1:	mov	byte ptr es:[OPND_SIZE], al	;@0933A
	cmp	al, 3	;@0933E
	je	@@3	;@09340
	ret	;@09342
@@2:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@09343
	call	CONSTANT_SIZE	;@09347
	jb	@@5	;@0934A
	mov	al, byte ptr es:[OPND_SIZE]	;@0934C
	cmp	al, 4	;@09350
	jae	@@4	;@09352
	mov	es, word ptr ds:[LEFT_OPERAND]	;@09354
	jmp	@@1	;@09358
@@3:	test	word ptr ds:[MODE_FLAGS], 8	;@0935A
	je	@@4	;@09360
	ret	;@09362
	mov	ax, 41h	;@09363
	jmp	short ERROR_SIZES_DEFAULT	;@09366
@@4:	mov	ax, 16h	;@09368
	jmp	short ERROR_SIZES_DEFAULT	;@0936B
@@5:	mov	ax, 8020h	;@0936D
	jmp	short ERROR_SIZES_DEFAULT	;@09370
; MATCH_SIZES: the two operands ([55D2h], [55D6h]) must have one size, a byte, word or
; doubleword: one without a size takes the other's; different sizes, or none, are errors
; (ERROR_SIZES_DEFAULT then gives both the segment's word size).
MATCH_SIZES:	mov	es, word ptr ds:[LEFT_OPERAND]	;@09372
	call	OPERAND_TYPE_SIZE	;@09376
	jb	@@2	;@09379
	mov	al, byte ptr es:[OPND_SIZE]	;@0937B
	cmp	al, 4	;@0937F
	jae	@@5	;@09381
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@09383
	push	ax	;@09387
	call	OPERAND_TYPE_SIZE	;@09388
	pop	ax	;@0938B
	jb	@@1	;@0938C
	cmp	al, byte ptr es:[OPND_SIZE]	;@0938E
	jne	@@4	;@09393
@@1:	mov	byte ptr es:[OPND_SIZE], al	;@09395
	cmp	al, 3	;@09399
	je	@@3	;@0939B
	ret	;@0939D
@@2:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0939E
	call	OPERAND_TYPE_SIZE	;@093A2
	jb	@@6	;@093A5
	mov	al, byte ptr es:[OPND_SIZE]	;@093A7
	cmp	al, 4	;@093AB
	jae	@@5	;@093AD
	mov	es, word ptr ds:[LEFT_OPERAND]	;@093AF
	jmp	@@1	;@093B3
@@3:	test	word ptr ds:[MODE_FLAGS], 8	;@093B5
	je	@@5	;@093BB
	ret	;@093BD
@@4:	mov	ax, 41h	;@093BE
	jmp	short ERROR_SIZES_DEFAULT	;@093C1
@@5:	mov	ax, 16h	;@093C3
	jmp	short ERROR_SIZES_DEFAULT	;@093C6
@@6:	mov	ax, 8020h	;@093C8
ERROR_SIZES_DEFAULT:	push	ax	;@093CB
	call	SEGMENT_WORD_SIZE	;@093CC
	mov	es, word ptr ds:[LEFT_OPERAND]	;@093CF
	mov	byte ptr es:[OPND_SIZE], al	;@093D3
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@093D7
	mov	byte ptr es:[OPND_SIZE], al	;@093DB
	pop	ax	;@093DF
	jmp	ERROR_REPORT_AX	;@093E0
; MATCH_WORD_SIZES: two-operand IMUL's sizes with an immediate right operand
; (INS_IMUL_2_OPERANDS): the left's size, which must be a word or (under .386) a doubleword, is
; given to the right without comparing; a left with no size takes the size of the right's constant
; (CONSTANT_SIZE); when neither has one, error 8020h under .386, else both are made words. Other
; sizes are error 16h, through ERROR_SIZES_DEFAULT.
MATCH_WORD_SIZES:	mov	es, word ptr ds:[LEFT_OPERAND]	;@093E3
	call	OPERAND_TYPE_SIZE	;@093E7
	jb	@@2	;@093EA
	mov	al, byte ptr es:[OPND_SIZE]	;@093EC
	cmp	al, 2	;@093F0
	jb	@@4	;@093F2
	cmp	al, 4	;@093F4
	jae	@@4	;@093F6
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@093F8
@@1:	mov	byte ptr es:[OPND_SIZE], al	;@093FC
	cmp	al, 3	;@09400
	je	@@3	;@09402
	ret	;@09404
@@2:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@09405
	call	CONSTANT_SIZE	;@09409
	jb	@@5	;@0940C
	mov	al, byte ptr es:[OPND_SIZE]	;@0940E
	cmp	al, 2	;@09412
	jb	@@4	;@09414
	cmp	al, 4	;@09416
	jae	@@4	;@09418
	mov	es, word ptr ds:[LEFT_OPERAND]	;@0941A
	jmp	@@1	;@0941E
@@3:	test	word ptr ds:[MODE_FLAGS], 8	;@09420
	je	@@4	;@09426
	ret	;@09428
	mov	ax, 20h	;@09429
	jmp	ERROR_SIZES_DEFAULT	;@0942C
@@4:	mov	ax, 16h	;@0942E
	jmp	ERROR_SIZES_DEFAULT	;@09431
@@5:	test	word ptr ds:[MODE_FLAGS], 8	;@09433
	je	@@6	;@09439
	mov	ax, 8020h	;@0943B
	jmp	ERROR_SIZES_DEFAULT	;@0943E
@@6:	mov	es, word ptr ds:[LEFT_OPERAND]	;@09440
	mov	byte ptr es:[OPND_SIZE], 2	;@09444
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0944A
	mov	byte ptr es:[OPND_SIZE], 2	;@0944E
	ret	;@09454
; MATCH_WIDER_RIGHT, ERROR_WIDER_DEFAULT: BOUND's operand sizes (ENC_BOUND, outside Ideal mode):
; the right operand must be the next size above the left's, a word and a doubleword or (under
; .386) a doubleword and a quadword (size code 4); an operand with no size takes it from the
; other. A left that is not a word or doubleword is error 16h, a mismatch error 20h; when neither
; has a size, error 8020h under .386, else a word and a doubleword are given. ERROR_WIDER_DEFAULT
; gives the left the segment's word size and the right the next size, then reports AX.
MATCH_WIDER_RIGHT:	mov	es, word ptr ds:[LEFT_OPERAND]	;@09455
	call	OPERAND_TYPE_SIZE	;@09459
	jb	@@2	;@0945C
	mov	al, byte ptr es:[OPND_SIZE]	;@0945E
	cmp	al, 2	;@09462
	jb	@@5	;@09464
	cmp	al, 4	;@09466
	jae	@@5	;@09468
	inc	al	;@0946A
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0946C
	push	ax	;@09470
	call	OPERAND_TYPE_SIZE	;@09471
	pop	ax	;@09474
	jb	@@1	;@09475
	cmp	al, byte ptr es:[OPND_SIZE]	;@09477
	jne	@@4	;@0947C
@@1:	mov	byte ptr es:[OPND_SIZE], al	;@0947E
	cmp	al, 4	;@09482
	je	@@3	;@09484
	ret	;@09486
@@2:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@09487
	call	OPERAND_TYPE_SIZE	;@0948B
	jb	@@7	;@0948E
	mov	al, byte ptr es:[OPND_SIZE]	;@09490
	cmp	al, 3	;@09494
	jb	@@5	;@09496
	cmp	al, 5	;@09498
	jae	@@5	;@0949A
	dec	al	;@0949C
	mov	es, word ptr ds:[LEFT_OPERAND]	;@0949E
	mov	byte ptr es:[OPND_SIZE], al	;@094A2
	cmp	al, 3	;@094A6
	je	@@3	;@094A8
	ret	;@094AA
@@3:	test	word ptr ds:[MODE_FLAGS], 8	;@094AB
	je	@@5	;@094B1
	ret	;@094B3
@@4:	mov	ax, 20h	;@094B4
	jmp	short ERROR_WIDER_DEFAULT	;@094B7
@@5:	mov	ax, 16h	;@094B9
	jmp	short ERROR_WIDER_DEFAULT	;@094BC
@@7:	test	word ptr ds:[MODE_FLAGS], 8	;@094BE
	je	@@6	;@094C4
	mov	ax, 8020h	;@094C6
	jmp	short ERROR_WIDER_DEFAULT	;@094C9
@@6:	mov	es, word ptr ds:[LEFT_OPERAND]	;@094CB
	mov	byte ptr es:[OPND_SIZE], 2	;@094CF
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@094D5
	mov	byte ptr es:[OPND_SIZE], 3	;@094D9
	ret	;@094DF
ERROR_WIDER_DEFAULT:	push	ax	;@094E0
	call	SEGMENT_WORD_SIZE	;@094E1
	mov	es, word ptr ds:[LEFT_OPERAND]	;@094E4
	mov	byte ptr es:[OPND_SIZE], al	;@094E8
	inc	al	;@094EC
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@094EE
	mov	byte ptr es:[OPND_SIZE], al	;@094F2
	pop	ax	;@094F6
	jmp	ERROR_REPORT_AX	;@094F7
; MATCH_WORD_SIZES_2: the two operands must share one size, a word or (under .386) a doubleword;
; one without a size takes the other's.
MATCH_WORD_SIZES_2:	mov	es, word ptr ds:[LEFT_OPERAND]	;@094FA
	call	OPERAND_TYPE_SIZE	;@094FE
	jb	@@2	;@09501
	mov	al, byte ptr es:[OPND_SIZE]	;@09503
	cmp	al, 2	;@09507
	jb	@@5	;@09509
	cmp	al, 4	;@0950B
	jae	@@5	;@0950D
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0950F
	push	ax	;@09513
	call	OPERAND_TYPE_SIZE	;@09514
	pop	ax	;@09517
	jb	@@1	;@09518
	cmp	al, byte ptr es:[OPND_SIZE]	;@0951A
	jne	@@4	;@0951F
@@1:	mov	byte ptr es:[OPND_SIZE], al	;@09521
	cmp	al, 3	;@09525
	je	@@3	;@09527
	ret	;@09529
@@2:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0952A
	call	OPERAND_TYPE_SIZE	;@0952E
	jb	@@6	;@09531
	mov	al, byte ptr es:[OPND_SIZE]	;@09533
	cmp	al, 2	;@09537
	jb	@@5	;@09539
	cmp	al, 4	;@0953B
	jae	@@5	;@0953D
	mov	es, word ptr ds:[LEFT_OPERAND]	;@0953F
	jmp	@@1	;@09543
@@3:	test	word ptr ds:[MODE_FLAGS], 8	;@09545
	je	@@5	;@0954B
	ret	;@0954D
@@4:	mov	ax, 20h	;@0954E
	jmp	ERROR_SIZES_DEFAULT	;@09551
@@5:	mov	ax, 16h	;@09554
	jmp	ERROR_SIZES_DEFAULT	;@09557
@@6:	test	word ptr ds:[MODE_FLAGS], 8	;@0955A
	je	@@7	;@09560
	mov	ax, 8020h	;@09562
	jmp	ERROR_SIZES_DEFAULT	;@09565
@@7:	mov	es, word ptr ds:[LEFT_OPERAND]	;@09568
	mov	byte ptr es:[OPND_SIZE], 2	;@0956C
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@09572
	mov	byte ptr es:[OPND_SIZE], 2	;@09576
	ret	;@0957C
; MATCH_WIDER_RIGHT_2: the right operand made the next size above the left's (word to doubleword,
; doubleword to six bytes)
; or the left from the right's; mismatch error 41h.
MATCH_WIDER_RIGHT_2:	mov	es, word ptr ds:[LEFT_OPERAND]	;@0957D
	call	OPERAND_TYPE_SIZE	;@09581
	jb	@@3	;@09584
	mov	al, byte ptr es:[OPND_SIZE]	;@09586
	cmp	al, 2	;@0958A
	jb	@@7	;@0958C
	cmp	al, 4	;@0958E
	jae	@@7	;@09590
	inc	al	;@09592
	cmp	al, 4	;@09594
	jne	@@1	;@09596
	inc	al	;@09598
@@1:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0959A
	push	ax	;@0959E
	call	OPERAND_TYPE_SIZE	;@0959F
	pop	ax	;@095A2
	jb	@@2	;@095A3
	cmp	al, byte ptr es:[OPND_SIZE]	;@095A5
	jne	@@5	;@095AA
@@2:	mov	byte ptr es:[OPND_SIZE], al	;@095AC
	cmp	al, 5	;@095B0
	je	@@8	;@095B2
	ret	;@095B4
@@3:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@095B5
	call	OPERAND_TYPE_SIZE	;@095B9
	jb	@@6	;@095BC
	mov	al, byte ptr es:[OPND_SIZE]	;@095BE
	cmp	al, 3	;@095C2
	jb	@@7	;@095C4
	cmp	al, 6	;@095C6
	jae	@@7	;@095C8
	cmp	al, 4	;@095CA
	je	@@7	;@095CC
	jb	@@4	;@095CE
	dec	al	;@095D0
@@4:	dec	al	;@095D2
	mov	es, word ptr ds:[LEFT_OPERAND]	;@095D4
	mov	byte ptr es:[OPND_SIZE], al	;@095D8
	cmp	al, 3	;@095DC
	je	@@8	;@095DE
	ret	;@095E0
@@5:	mov	ax, 41h	;@095E1
	jmp	short @@10	;@095E4
@@6:	test	word ptr ds:[MODE_FLAGS], 8	;@095E6
	je	@@9	;@095EC
	mov	ax, 8020h	;@095EE
	jmp	short @@10	;@095F1
@@7:	mov	ax, 16h	;@095F3
	jmp	short @@10	;@095F6
@@8:	test	word ptr ds:[MODE_FLAGS], 8	;@095F8
	je	@@7	;@095FE
	ret	;@09600
@@9:	mov	es, word ptr ds:[LEFT_OPERAND]	;@09601
	mov	byte ptr es:[OPND_SIZE], 2	;@09605
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0960B
	mov	byte ptr es:[OPND_SIZE], 3	;@0960F
	ret	;@09615
@@10:	push	ax	;@09616
	call	SEGMENT_WORD_SIZE	;@09617
	mov	es, word ptr ds:[LEFT_OPERAND]	;@0961A
	mov	byte ptr es:[OPND_SIZE], al	;@0961E
	inc	al	;@09622
	cmp	al, 4	;@09624
	jne	@@11	;@09626
	inc	al	;@09628
@@11:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0962A
	mov	byte ptr es:[OPND_SIZE], al	;@0962E
	pop	ax	;@09632
	jmp	ERROR_REPORT_AX	;@09633
; SAME_SIZE_IF_KNOWN: when both operands have sizes they must agree (error 41h); an operand with
; no size is given the other's; error 16h when the left operand's size, or the right's when the
; left has none, is above a doubleword (both sizes cleared on either error).
SAME_SIZE_IF_KNOWN:	mov	es, word ptr ds:[LEFT_OPERAND]	;@09636
	mov	al, byte ptr es:[OPND_SIZE]	;@0963A
	cmp	al, 0	;@0963E
	je	@@1	;@09640
	cmp	al, 4	;@09642
	jae	@@3	;@09644
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@09646
	cmp	byte ptr es:[OPND_SIZE], 0	;@0964A
	je	@@2	;@09650
	cmp	al, byte ptr es:[OPND_SIZE]	;@09652
	jne	@@4	;@09657
	ret	;@09659
@@1:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0965A
	mov	al, byte ptr es:[OPND_SIZE]	;@0965E
	cmp	al, 4	;@09662
	jae	@@3	;@09664
	mov	es, word ptr ds:[LEFT_OPERAND]	;@09666
@@2:	mov	byte ptr es:[OPND_SIZE], al	;@0966A
	ret	;@0966E
@@3:	mov	ax, 16h	;@0966F
	jmp	short ERROR_CLEAR_SIZES	;@09672
@@4:	mov	ax, 41h	;@09674
; ERROR_CLEAR_SIZES: both operands' sizes cleared, then ERROR_REPORT_AX.
ERROR_CLEAR_SIZES:	mov	es, word ptr ds:[LEFT_OPERAND]	;@09677
	mov	byte ptr es:[OPND_SIZE], 0	;@0967B
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@09681
	mov	byte ptr es:[OPND_SIZE], 0	;@09685
	jmp	ERROR_REPORT_AX	;@0968B
; MOVE_EXTEND_SIZES, IMUL_SIZES: MOVSX/MOVZX's and three-operand IMUL's operand sizes checked.
MOVE_EXTEND_SIZES:	mov	es, word ptr ds:[LEFT_OPERAND]	;@0968E
	call	OPERAND_TYPE_SIZE	;@09692
	jb	@@2	;@09695
	mov	al, byte ptr es:[OPND_SIZE]	;@09697
	cmp	al, 2	;@0969B
	jb	@@4	;@0969D
	cmp	al, 4	;@0969F
	jae	@@4	;@096A1
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@096A3
	push	ax	;@096A7
	call	OPERAND_TYPE_SIZE	;@096A8
	pop	ax	;@096AB
	jb	@@3	;@096AC
	mov	ah, byte ptr es:[OPND_SIZE]	;@096AE
	cmp	ah, 1	;@096B3
	je	@@1	;@096B6
	cmp	ah, 2	;@096B8
	jne	@@4	;@096BB
	cmp	al, 3	;@096BD
	jne	@@5	;@096BF
@@1:	ret	;@096C1
@@2:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@096C2
	call	OPERAND_TYPE_SIZE	;@096C6
	jb	@@6	;@096C9
	mov	al, byte ptr es:[OPND_SIZE]	;@096CB
	cmp	al, 3	;@096CF
	jae	@@4	;@096D1
	cmp	al, 1	;@096D3
	je	@@6	;@096D5
	mov	es, word ptr ds:[LEFT_OPERAND]	;@096D7
	mov	byte ptr es:[OPND_SIZE], 3	;@096DB
	ret	;@096E1
@@3:	cmp	al, 3	;@096E2
	je	@@7	;@096E4
	mov	byte ptr es:[OPND_SIZE], 1	;@096E6
	ret	;@096EC
@@4:	mov	ax, 16h	;@096ED
	jmp	ERROR_CLEAR_SIZES	;@096F0
@@5:	mov	ax, 41h	;@096F2
	jmp	ERROR_CLEAR_SIZES	;@096F5
@@6:	call	SEGMENT_WORD_SIZE	;@096F7
	mov	es, word ptr ds:[LEFT_OPERAND]	;@096FA
	mov	byte ptr es:[OPND_SIZE], al	;@096FE
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@09702
@@7:	mov	byte ptr es:[OPND_SIZE], 1	;@09706
	mov	ax, 8020h	;@0970C
	jmp	ERROR_REPORT_AX	;@0970F
IMUL_SIZES:	mov	es, word ptr ds:[LEFT_OPERAND]	;@09712
	call	OPERAND_TYPE_SIZE	;@09716
	jb	@@6	;@09719
	mov	al, byte ptr es:[OPND_SIZE]	;@0971B
	cmp	al, 2	;@0971F
	jb	@@3	;@09721
	cmp	al, 4	;@09723
	jae	@@3	;@09725
	mov	es, word ptr ds:[MIDDLE_OPERAND]	;@09727
	push	ax	;@0972B
	call	OPERAND_TYPE_SIZE	;@0972C
	pop	ax	;@0972F
	jae	@@1	;@09730
	mov	byte ptr es:[OPND_SIZE], al	;@09732
@@1:	cmp	al, byte ptr es:[OPND_SIZE]	;@09736
	jne	@@4	;@0973B
@@2:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@0973D
	mov	byte ptr es:[OPND_SIZE], al	;@09741
	cmp	al, 3	;@09745
	je	@@8	;@09747
	ret	;@09749
@@3:	mov	ax, 16h	;@0974A
	jmp	short @@10	;@0974D
@@4:	mov	ax, 41h	;@0974F
	jmp	short @@10	;@09752
@@5:	test	word ptr ds:[MODE_FLAGS], 8	;@09754
	je	@@9	;@0975A
	mov	ax, 8020h	;@0975C
	jmp	short @@10	;@0975F
@@6:	mov	es, word ptr ds:[MIDDLE_OPERAND]	;@09761
	call	OPERAND_TYPE_SIZE	;@09765
	jb	@@7	;@09768
	mov	al, byte ptr es:[OPND_SIZE]	;@0976A
	cmp	al, 2	;@0976E
	jb	@@3	;@09770
	cmp	al, 4	;@09772
	jae	@@3	;@09774
	mov	es, word ptr ds:[LEFT_OPERAND]	;@09776
	mov	byte ptr es:[OPND_SIZE], al	;@0977A
	jmp	@@2	;@0977E
@@7:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@09780
	call	OPERAND_TYPE_SIZE	;@09784
	jb	@@5	;@09787
	mov	al, byte ptr es:[OPND_SIZE]	;@09789
	cmp	al, 2	;@0978D
	jb	@@3	;@0978F
	cmp	al, 4	;@09791
	jae	@@3	;@09793
	mov	es, word ptr ds:[MIDDLE_OPERAND]	;@09795
	mov	byte ptr es:[OPND_SIZE], al	;@09799
	mov	es, word ptr ds:[LEFT_OPERAND]	;@0979D
	mov	byte ptr es:[OPND_SIZE], al	;@097A1
@@8:	test	word ptr ds:[MODE_FLAGS], 8	;@097A5
	je	@@3	;@097AB
	ret	;@097AD
@@9:	call	SEGMENT_WORD_SIZE	;@097AE
	mov	es, word ptr ds:[LEFT_OPERAND]	;@097B1
	mov	byte ptr es:[OPND_SIZE], al	;@097B5
	mov	es, word ptr ds:[MIDDLE_OPERAND]	;@097B9
	mov	byte ptr es:[OPND_SIZE], al	;@097BD
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@097C1
	mov	byte ptr es:[OPND_SIZE], al	;@097C5
	ret	;@097C9
@@10:	push	ax	;@097CA
	call	SEGMENT_WORD_SIZE	;@097CB
	mov	es, word ptr ds:[LEFT_OPERAND]	;@097CE
	mov	byte ptr es:[OPND_SIZE], al	;@097D2
	mov	es, word ptr ds:[MIDDLE_OPERAND]	;@097D6
	mov	byte ptr es:[OPND_SIZE], al	;@097DA
	mov	es, word ptr ds:[RIGHT_OPERAND]	;@097DE
	mov	byte ptr es:[OPND_SIZE], al	;@097E2
	pop	ax	;@097E6
	jmp	ERROR_REPORT_AX	;@097E7
; ERROR_IMMEDIATE: "Illegal immediate" (18h) unless the operand ES is a memory operand (OPND_FLAGS
; 80h); the operand is then marked as memory (80h set), so the error is given once.
ERROR_IMMEDIATE:	test	byte ptr es:[OPND_FLAGS], 80h	;@097EA
	je	@@1	;@097F0
	ret	;@097F2
@@1:	or	byte ptr es:[OPND_FLAGS], 80h	;@097F3
	mov	ax, 18h	;@097F9
	jmp	ERROR_REPORT_AX	;@097FC
; NEED_REG_OR_MEMORY: a register or memory operand: a memory operand (OPND_FLAGS 80h) passes; a
; register (40h without 80h) is checked by NEED_REGISTER, into which it falls; anything else is
; "Illegal immediate" (ERROR_IMMEDIATE, which marks it memory).
NEED_REG_OR_MEMORY:	mov	al, byte ptr es:[OPND_FLAGS]	;@097FF
	and	al, 0C0h	;@09803
	xor	al, 40h	;@09805
	jne	ERROR_IMMEDIATE	;@09807
; NEED_REGISTER: the operand ES must be a plain register (OPND_FLAGS exactly 40h, with no constant
; part): else, in turn, "Illegal memory reference" (1Eh, the memory flag 80h cleared), "Illegal
; register multiplier" (1Dh, OPND_SCALE reset to 1), "Need register in expression" (3Dh, no base
; register), "Too many registers in expression" (1Ch, OPND_INDEX dropped) and "Illegal use of
; constant" (23h, for OPND_FLAGS bits 0 or 2 or a nonzero value; the value, number name,
; relocation, segment and frame cleared). Callers use it on an operand that must be a register,
; most often the one for the ModR/M reg field (REGISTER_FIELD_SHIFTED follows). (formerly
; CHECK_ADDRESSING).
NEED_REGISTER:	mov	al, byte ptr es:[OPND_FLAGS]	;@09809
	xor	al, 40h	;@0980D
	jne	@@1	;@0980F
	mov	ax, word ptr es:[OPND_VALUE]	;@09811
	or	ax, word ptr es:[OPND_VALUE_HIGH]	;@09815
	jne	@@6	;@0981A
	ret	;@0981C
@@1:	test	byte ptr es:[OPND_FLAGS], 80h	;@0981D
	je	@@2	;@09823
	mov	ax, 1Eh	;@09825
	call	ERROR_REPORT_AX	;@09828
	and	byte ptr es:[OPND_FLAGS], 7Fh	;@0982B
@@2:	test	byte ptr es:[OPND_FLAGS], 20h	;@09831
	je	@@3	;@09837
	mov	ax, 1Dh	;@09839
	call	ERROR_REPORT_AX	;@0983C
	mov	word ptr es:[OPND_SCALE], 1	;@0983F
	and	byte ptr es:[OPND_FLAGS], 0DFh	;@09846
@@3:	test	byte ptr es:[OPND_FLAGS], 40h	;@0984C
	jne	@@4	;@09852
	mov	ax, 3Dh	;@09854
	call	ERROR_REPORT_AX	;@09857
@@4:	test	byte ptr es:[OPND_FLAGS], 10h	;@0985A
	je	@@5	;@09860
	mov	ax, 1Ch	;@09862
	call	ERROR_REPORT_AX	;@09865
	mov	word ptr es:[OPND_INDEX], 0	;@09868
	and	byte ptr es:[OPND_FLAGS], 0EFh	;@0986F
@@5:	test	byte ptr es:[OPND_FLAGS], 5	;@09875
	jne	@@6	;@0987B
	mov	ax, word ptr es:[OPND_VALUE]	;@0987D
	or	ax, word ptr es:[OPND_VALUE_HIGH]	;@09881
	je	@@7	;@09886
@@6:	mov	ax, 23h	;@09888
	call	ERROR_REPORT_AX	;@0988B
	and	byte ptr es:[OPND_FLAGS], 0F8h	;@0988E
	xor	ax, ax	;@09894
	mov	word ptr es:[OPND_NUMBER_NAME], ax	;@09896
	mov	word ptr es:[OPND_VALUE], ax	;@0989A
	mov	word ptr es:[OPND_VALUE_HIGH], ax	;@0989E
	mov	byte ptr es:[OPND_VALUE_TOP], al	;@098A2
	mov	byte ptr es:[OPND_RELOC], al	;@098A6
	mov	word ptr es:[OPND_SEGMENT], ax	;@098AA
	mov	word ptr es:[OPND_FRAME], ax	;@098AE
@@7:	ret	;@098B2
; CHECK_NO_REGISTERS, ERROR_REGISTERS_IN_VALUE, CHECK_NO_REGISTERS_2: an operand that must be a
; value cannot hold registers: "Illegal memory reference", "Illegal use of register".
CHECK_NO_REGISTERS:	test	byte ptr es:[OPND_FLAGS], 0F8h	;@098B3
	jne	ERROR_REGISTERS_IN_VALUE	;@098B9
	ret	;@098BB
ERROR_REGISTERS_IN_VALUE:	test	byte ptr es:[OPND_FLAGS], 80h	;@098BC
	je	@@1	;@098C2
	and	byte ptr es:[OPND_FLAGS], 7Fh	;@098C4
	mov	ax, 1Eh	;@098CA
	call	ERROR_REPORT_AX	;@098CD
@@1:	test	byte ptr es:[OPND_FLAGS], 40h	;@098D0
	je	@@2	;@098D6
	mov	ax, 19h	;@098D8
	call	ERROR_REPORT_AX	;@098DB
	and	byte ptr es:[OPND_FLAGS], 8Fh	;@098DE
	xor	ax, ax	;@098E4
	mov	word ptr es:[OPND_BASE], ax	;@098E6
	mov	word ptr es:[OPND_INDEX], ax	;@098EA
	mov	word ptr es:[OPND_SCALE], 1	;@098EE
@@2:	ret	;@098F5
; FAR16_OFFSET_VALUE: the offset of a 16-bit far address (DATA_ITEM_DD and EMIT_FAR_DIRECT, before
; EMIT_FAR_16): registers are errors (ERROR_REGISTERS_IN_VALUE); the value must fit 16 bits,
; signed or unsigned (OPND_VALUE_HIGH the sign of OPND_VALUE_TOP), else "Constant too large"
; (3Fh), the value cleared. Its relocation is kept. (formerly SIGNED_WORD_VALUE).
FAR16_OFFSET_VALUE:	test	byte ptr es:[OPND_FLAGS], 0F8h	;@098F6
	jne	@@2	;@098FC
@@1:	mov	al, byte ptr es:[OPND_VALUE_TOP]	;@098FE
	cbw	;@09902
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]	;@09903
	jne	@@3	;@09908
	ret	;@0990A
@@2:	call	ERROR_REGISTERS_IN_VALUE	;@0990B
	jmp	@@1	;@0990E
@@3:	mov	ax, 3Fh	;@09910
	jmp	VALUE_ERROR_AX	;@09913
; WORD_ADDRESS_VALUE, DWORD_ADDRESS_VALUE: the address value of a DW item, or of a DD item given
; as a 32-bit offset (DATA_ITEM_DD under 32-bit addressing): registers are errors
; (ERROR_REGISTERS_IN_VALUE); an OPND_RELOC kind 3 becomes kind 1 (an offset) and a kind 2 loses
; its fixup; WORD_ADDRESS_VALUE then requires the value to fit 16 bits (OPND_VALUE_HIGH the sign
; of OPND_VALUE_TOP), else "Constant too large", the value cleared.
WORD_ADDRESS_VALUE:	test	byte ptr es:[OPND_FLAGS], 0F8h	;@09916
	jne	@@4	;@0991C
@@1:	mov	al, byte ptr es:[OPND_RELOC]	;@0991E
	and	al, 7	;@09922
	je	@@3	;@09924
	cmp	al, 2	;@09926
	je	@@2	;@09928
	cmp	al, 3	;@0992A
	jne	@@3	;@0992C
	sub	byte ptr es:[OPND_RELOC], 2	;@0992E
	jmp	short @@3	;@09934
@@2:	and	byte ptr es:[OPND_FLAGS], 0FBh	;@09936
	xor	ax, ax	;@0993C
	mov	byte ptr es:[OPND_RELOC], al	;@0993E
	mov	word ptr es:[OPND_SEGMENT], ax	;@09942
	mov	word ptr es:[OPND_FRAME], ax	;@09946
@@3:	mov	al, byte ptr es:[OPND_VALUE_TOP]	;@0994A
	cbw	;@0994E
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]	;@0994F
	jne	@@5	;@09954
	ret	;@09956
@@4:	call	ERROR_REGISTERS_IN_VALUE	;@09957
	jmp	@@1	;@0995A
@@5:	mov	ax, 3Fh	;@0995C
	jmp	VALUE_ERROR_AX	;@0995F
DWORD_ADDRESS_VALUE:	test	byte ptr es:[OPND_FLAGS], 0F8h	;@09962
	jne	@@4	;@09968
@@1:	mov	al, byte ptr es:[OPND_RELOC]	;@0996A
	and	al, 7	;@0996E
	je	@@2	;@09970
	cmp	al, 2	;@09972
	je	@@3	;@09974
	cmp	al, 3	;@09976
	jne	@@2	;@09978
	sub	byte ptr es:[OPND_RELOC], 2	;@0997A
@@2:	ret	;@09980
@@3:	and	byte ptr es:[OPND_FLAGS], 0FBh	;@09981
	xor	ax, ax	;@09987
	mov	byte ptr es:[OPND_RELOC], al	;@09989
	mov	word ptr es:[OPND_SEGMENT], ax	;@0998D
	mov	word ptr es:[OPND_FRAME], ax	;@09991
	ret	;@09995
@@4:	call	ERROR_REGISTERS_IN_VALUE	;@09996
	jmp	@@1	;@09999
; NEED_ABSOLUTE: a value with no registers that is not relocatable: else "Relative quantity
; illegal".
NEED_ABSOLUTE:	test	byte ptr es:[OPND_FLAGS], 0F8h	;@0999B
	jne	@@2	;@099A1
@@1:	test	byte ptr es:[OPND_FLAGS], 4	;@099A3
	jne	@@3	;@099A9
	ret	;@099AB
@@2:	call	ERROR_REGISTERS_IN_VALUE	;@099AC
	jmp	@@1	;@099AF
@@3:	mov	ax, 6Eh	;@099B1
	call	ERROR_REPORT_AX	;@099B4
	jmp	short CLEAR_RELOCATION	;@099B7
; VALUE_BY_SIZE: the operand ES's constant checked by its size: WORD_VALUE for a word, BYTE_VALUE
; for a byte; any other size (a doubleword) gets no range check, only CHECK_NO_REGISTERS_2, into
; which it falls.
VALUE_BY_SIZE:	mov	al, byte ptr es:[OPND_SIZE]	;@099B9
	cmp	al, 2	;@099BD
	je	WORD_VALUE	;@099BF
	cmp	al, 1	;@099C1
	je	BYTE_VALUE	;@099C3
; CHECK_NO_REGISTERS_2: a value operand holds no registers: else "Illegal memory reference" or
; "Illegal use of register" (ERROR_REGISTERS_IN_VALUE) and the register parts dropped; then,
; falling into RELOC_TO_OFFSET, an OPND_RELOC kind 3 becomes kind 1 and a kind 2 loses its fixup.
CHECK_NO_REGISTERS_2:	test	byte ptr es:[OPND_FLAGS], 0F8h	;@099C5
	jne	ERROR_REGISTERS_CLEAR	;@099CB
; RELOC_TO_OFFSET, ERROR_REGISTERS_CLEAR: a value's relocation reduced to what a value keeps: an
; OPND_RELOC kind 3 (as TERM_LOCATION makes) becomes kind 1 (as OFFSET makes), a kind 2 loses its
; fixup (CLEAR_RELOCATION), other kinds are kept; the register parts are not touched here.
; ERROR_REGISTERS_CLEAR first reports and drops the register parts (ERROR_REGISTERS_IN_VALUE).
; (formerly CLEAR_REGISTER_PARTS).
RELOC_TO_OFFSET:	mov	al, byte ptr es:[OPND_RELOC]	;@099CD
	and	al, 7	;@099D1
	je	CLEAR_RELOCATION_RET	;@099D3
	cmp	al, 2	;@099D5
	je	CLEAR_RELOCATION	;@099D7
	cmp	al, 3	;@099D9
	jne	CLEAR_RELOCATION_RET	;@099DB
	sub	byte ptr es:[OPND_RELOC], 2	;@099DD
	jmp	short CLEAR_RELOCATION_RET	;@099E3
; CLEAR_RELOCATION: the operand loses its fixup (no segment, no frame).
CLEAR_RELOCATION:	and	byte ptr es:[OPND_FLAGS], 0FBh	;@099E5
	xor	ax, ax	;@099EB
	mov	byte ptr es:[OPND_RELOC], al	;@099ED
	mov	word ptr es:[OPND_SEGMENT], ax	;@099F1
	mov	word ptr es:[OPND_FRAME], ax	;@099F5
; CLEAR_RELOCATION_RET: return: the RET that ends CLEAR_RELOCATION, a jump target for
; RELOC_TO_OFFSET. (formerly CHECK_ADDRESSING_RET).
CLEAR_RELOCATION_RET:	ret	;@099F9
ERROR_REGISTERS_CLEAR:	call	ERROR_REGISTERS_IN_VALUE	;@099FA
	jmp	RELOC_TO_OFFSET	;@099FD
; WORD_VALUE: the operand's constant must fit a word (no registers; else "Constant too large", the
; value cleared).
WORD_VALUE:	call	CHECK_NO_REGISTERS_2	;@099FF
	cmp	word ptr es:[OPND_SYMBOL], 0	;@09A02
	jne	@@1	;@09A08
	mov	al, byte ptr es:[OPND_VALUE_TOP]	;@09A0A
	cbw	;@09A0E
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]	;@09A0F
	jne	ERROR_TOO_LARGE	;@09A14
@@1:	ret	;@09A16
; BYTE_VALUE, WORD_VALUE, VALUE_BY_SIZE: the operand's constant checked to fit a byte or a word
; (by the operand's size for VALUE_BY_SIZE), ready to emit.
BYTE_VALUE:	call	CHECK_NO_REGISTERS_2	;@09A17
	mov	al, byte ptr es:[OPND_RELOC]	;@09A1A
	and	al, 7	;@09A1E
	je	@@2	;@09A20
	cmp	al, 4	;@09A22
	je	@@1	;@09A24
	cmp	al, 1	;@09A26
	jne	@@2	;@09A28
	sub	byte ptr es:[OPND_RELOC], 0FCh	;@09A2A
	jmp	short @@2	;@09A30
@@1:	mov	ax, 71h	;@09A32
	call	ERROR_REPORT_AX_CLEAR	;@09A35
@@2:	cmp	word ptr es:[OPND_SYMBOL], 0	;@09A38
	jne	ERROR_TOO_LARGE_RET	;@09A3E
	mov	al, byte ptr es:[OPND_VALUE_TOP]	;@09A40
	cbw	;@09A44
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]	;@09A45
	jne	ERROR_TOO_LARGE	;@09A4A
	cmp	al, byte ptr es:[OPND_VALUE+1]	;@09A4C
	je	ERROR_TOO_LARGE_RET	;@09A51
; ERROR_TOO_LARGE: "Constant too large" (the operand's value cleared).
ERROR_TOO_LARGE:	mov	ax, 3Fh	;@09A53
	jmp	VALUE_ERROR_AX	;@09A56
; ERROR_TOO_LARGE_RET: return: a jump island placed after ERROR_TOO_LARGE.
ERROR_TOO_LARGE_RET:	ret	;@09A59
; ESC_OPCODE_VALUE: ESC's first operand: a constant (not relative) that fits the opcode field.
ESC_OPCODE_VALUE:	call	CHECK_NO_REGISTERS_2	;@09A5A
	test	byte ptr es:[OPND_FLAGS], 4	;@09A5D
	je	@@1	;@09A63
	mov	ax, 6Eh	;@09A65
	call	ERROR_REPORT_AX_CLEAR	;@09A68
@@1:	cmp	word ptr es:[OPND_SYMBOL], 0	;@09A6B
	jne	@@3	;@09A71
	mov	al, byte ptr es:[OPND_VALUE_TOP]	;@09A73
	cbw	;@09A77
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]	;@09A78
	jne	@@2	;@09A7D
	cmp	al, byte ptr es:[OPND_VALUE+1]	;@09A7F
	jne	@@2	;@09A84
	xor	al, byte ptr es:[OPND_VALUE]	;@09A86
	and	al, 0C0h	;@09A8B
	je	@@3	;@09A8D
@@2:	mov	ax, 3Fh	;@09A8F
	jmp	VALUE_ERROR_AX	;@09A92
@@3:	ret	;@09A95
; FPU_REGISTER_NUMBER: an ST(i) operand's number (0-7).
FPU_REGISTER_NUMBER:	call	CHECK_NO_REGISTERS_2	;@09A96
	test	byte ptr es:[OPND_FLAGS], 4	;@09A99
	je	@@1	;@09A9F
	mov	ax, 6Eh	;@09AA1
	call	ERROR_REPORT_AX_CLEAR	;@09AA4
@@1:	cmp	word ptr es:[OPND_SYMBOL], 0	;@09AA7
	jne	@@3	;@09AAD
	mov	al, byte ptr es:[OPND_VALUE_TOP]	;@09AAF
	cbw	;@09AB3
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]	;@09AB4
	jne	@@2	;@09AB9
	cmp	al, byte ptr es:[OPND_VALUE+1]	;@09ABB
	jne	@@2	;@09AC0
	xor	al, byte ptr es:[OPND_VALUE]	;@09AC2
	and	al, 0F8h	;@09AC7
	je	@@3	;@09AC9
@@2:	mov	ax, 3Fh	;@09ACB
	jmp	VALUE_ERROR_AX	;@09ACE
@@3:	ret	;@09AD1
; JUMP_DISP_8, JUMP_DISP_16, JUMP_DISP_32: a relative jump's displacement to the target: checked to fit
; a byte, made for a 16-bit or a 32-bit field (CS assumed to the target's segment).
JUMP_DISP_8:	call	CHECK_NO_REGISTERS	;@09AD2
	mov	al, byte ptr es:[OPND_RELOC]	;@09AD5
	and	al, 7	;@09AD9
	je	@@1	;@09ADB
	mov	byte ptr es:[OPND_RELOC], 0Dh	;@09ADD
	call	CHECK_CS_ASSUME	;@09AE3
	call	OPERAND_FRAME	;@09AE6
	test	byte ptr es:[OPND_RELOC], 8	;@09AE9
	jne	@@4	;@09AEF
@@1:	cmp	word ptr es:[OPND_SYMBOL], 0	;@09AF1
	jne	@@2	;@09AF7
	mov	al, byte ptr es:[OPND_VALUE]	;@09AF9
	cbw	;@09AFD
	cwd	;@09AFE
	cmp	ah, byte ptr es:[OPND_VALUE+1]	;@09AFF
	jne	@@3	;@09B04
	cmp	dx, word ptr es:[OPND_VALUE_HIGH]	;@09B06
	jne	@@3	;@09B0B
	xor	ah, byte ptr es:[OPND_VALUE_TOP]	;@09B0D
	jne	@@3	;@09B12
@@2:	ret	;@09B14
@@3:	mov	ax, 7Fh	;@09B15
	jmp	ERROR_JUMP_OUT_OF_RANGE	;@09B18
@@4:	call	PLUS_LOCATION	;@09B1B
	xor	ax, ax	;@09B1E
	add	word ptr es:[OPND_VALUE], 2	;@09B20
	adc	word ptr es:[OPND_VALUE_HIGH], ax	;@09B26
	adc	byte ptr es:[OPND_VALUE_TOP], al	;@09B2B
	cmp	word ptr es:[OPND_SYMBOL], ax	;@09B30
	jne	@@2	;@09B35
	cmp	byte ptr es:[OPND_VALUE+1], al	;@09B37
	jne	@@5	;@09B3C
	cmp	word ptr es:[OPND_VALUE_HIGH], ax	;@09B3E
	jne	@@5	;@09B43
	cmp	byte ptr es:[OPND_VALUE_TOP], al	;@09B45
	jne	@@5	;@09B4A
	ret	;@09B4C
@@5:	mov	ax, 33h	;@09B4D
	jmp	ERROR_REPORT_AX	;@09B50
JUMP_DISP_16:	call	CHECK_NO_REGISTERS	;@09B53
	mov	al, byte ptr es:[OPND_RELOC]	;@09B56
	and	al, 7	;@09B5A
	je	@@1	;@09B5C
	and	byte ptr es:[OPND_RELOC], 0F8h	;@09B5E
	or	byte ptr es:[OPND_RELOC], 9	;@09B64
	call	CHECK_CS_ASSUME	;@09B6A
	call	OPERAND_FRAME	;@09B6D
	test	byte ptr es:[OPND_RELOC], 8	;@09B70
	jne	@@4	;@09B76
@@1:	cmp	word ptr es:[OPND_SYMBOL], 0	;@09B78
	jne	@@2	;@09B7E
	mov	al, byte ptr es:[OPND_VALUE_TOP]	;@09B80
	cbw	;@09B84
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]	;@09B85
	jne	@@3	;@09B8A
@@2:	ret	;@09B8C
@@3:	mov	ax, 7FFFh	;@09B8D
	jmp	ERROR_JUMP_OUT_OF_RANGE	;@09B90
@@4:	call	PLUS_LOCATION	;@09B93
	xor	ax, ax	;@09B96
	add	word ptr es:[OPND_VALUE], 3	;@09B98
	adc	word ptr es:[OPND_VALUE_HIGH], ax	;@09B9E
	adc	byte ptr es:[OPND_VALUE_TOP], al	;@09BA3
	cmp	word ptr es:[OPND_VALUE_HIGH], ax	;@09BA8
	jne	@@5	;@09BAD
	cmp	byte ptr es:[OPND_VALUE_TOP], al	;@09BAF
	jne	@@5	;@09BB4
	ret	;@09BB6
@@5:	mov	ax, 33h	;@09BB7
	jmp	ERROR_REPORT_AX	;@09BBA
; JUMP_DISP_32: a relative jump's 32-bit displacement: a relocatable target is made a
; self-relative fixup (OPND_RELOC kind 1 with bit 3 set; CHECK_CS_ASSUME, OPERAND_FRAME), and when
; the fixup stays (OPND_RELOC bit 3 still set) the location counter plus 5 is added back to the
; value; otherwise the value is left as it is. There is no range check.
JUMP_DISP_32:	call	CHECK_NO_REGISTERS	;@09BBD
	mov	al, byte ptr es:[OPND_RELOC]	;@09BC0
	and	al, 7	;@09BC4
	je	@@1	;@09BC6
	and	byte ptr es:[OPND_RELOC], 0F8h	;@09BC8
	or	byte ptr es:[OPND_RELOC], 9	;@09BCE
	call	CHECK_CS_ASSUME	;@09BD4
	call	OPERAND_FRAME	;@09BD7
	test	byte ptr es:[OPND_RELOC], 8	;@09BDA
	je	@@1	;@09BE0
	call	PLUS_LOCATION	;@09BE2
	add	word ptr es:[OPND_VALUE], 5	;@09BE5
	adc	word ptr es:[OPND_VALUE_HIGH], 0	;@09BEB
	adc	byte ptr es:[OPND_VALUE_TOP], 0	;@09BF1
@@1:	ret	;@09BF7
; CHECK_CS_ASSUME: a code target's frame from CS's ASSUME: the operand ES's OPND_FRAME becomes the
; segment CS is assumed to (no comparison with the target's own segment is made here); when CS's
; value is an undefined symbol it becomes the operand's OPND_SYMBOL (NOTE_UNDEFINED), and when CS
; is assumed to nothing relocatable it is "CS not correctly assumed" (54h); in both cases the
; operand's relocation is dropped.
CHECK_CS_ASSUME:	push	cx	;@09BF8
	push	es	;@09BF9
	mov	es, word ptr ds:[REGISTER_SYMBOLS+78]	; "CS"	;@09BFA
	call	SYMBOL_CURRENT_VALUE	;@09BFE
	mov	es, ax	;@09C01
	mov	bx, word ptr es:[OPND_SYMBOL]	;@09C03
	and	bx, bx	;@09C08
	je	@@1	;@09C0A
	pop	es	;@09C0C
	mov	word ptr es:[OPND_SYMBOL], bx	;@09C0D
	call	NOTE_UNDEFINED	;@09C12
	pop	cx	;@09C15
	jmp	short @@3	;@09C16
@@1:	test	byte ptr es:[OPND_FLAGS], 4	;@09C18
	je	@@2	;@09C1E
	mov	ax, word ptr es:[OPND_SEGMENT]	;@09C20
	pop	es	;@09C24
	pop	cx	;@09C25
	mov	word ptr es:[OPND_FRAME], ax	;@09C26
	ret	;@09C2A
@@2:	pop	es	;@09C2B
	mov	cx, 54h	;@09C2C
	call	ERROR_REPORT	;@09C2F
	pop	cx	;@09C32
@@3:	and	byte ptr es:[OPND_FLAGS], 0FBh	;@09C33
	xor	ax, ax	;@09C39
	mov	word ptr es:[OPND_FRAME], ax	;@09C3B
	mov	word ptr es:[OPND_SEGMENT], ax	;@09C3F
	mov	byte ptr es:[OPND_RELOC], al	;@09C43
	ret	;@09C47
; OPERAND_TYPE_SIZE: an operand with no size takes its pending PTR size and type (OPND_PTR_SIZE
; without 80h, OPND_PTR_TYPE, when OPND_STATE bit 6 is set, which is cleared; not with MODE_FLAGS
; 1000h); carry when it still has none.
OPERAND_TYPE_SIZE:	cmp	byte ptr es:[OPND_SIZE], 0	;@09C48
	jne	@@2	;@09C4E
	test	word ptr ds:[MODE_FLAGS], 1000h	;@09C50
	jne	@@1	;@09C56
	test	byte ptr es:[OPND_STATE], 40h	;@09C58
	je	@@1	;@09C5E
	and	byte ptr es:[OPND_STATE], 0BFh	;@09C60
	mov	al, byte ptr es:[OPND_PTR_SIZE]	;@09C66
	and	al, 7Fh	;@09C6A
	mov	byte ptr es:[OPND_SIZE], al	;@09C6C
	mov	ax, word ptr es:[OPND_PTR_TYPE]	;@09C70
	mov	word ptr es:[OPND_TYPE], ax	;@09C74
	jne	@@2	;@09C78
@@1:	stc	;@09C7A
@@2:	ret	;@09C7B
; CONSTANT_SIZE: an operand's size, carry when it has none: its own or PTR size
; (OPERAND_TYPE_SIZE), else, outside Ideal mode, for a constant with no register and no undefined
; symbol, one from its value: a doubleword when it needs 32 bits; outside .386 a word when it
; needs 16 bits, and a byte only for a relocatable of OPND_RELOC kind 5 or 6. A value that fits a
; byte otherwise, or (under .386) fits 16 bits, gets no size.
CONSTANT_SIZE:	call	OPERAND_TYPE_SIZE	;@09C7C
	jae	@@2	;@09C7F
	test	word ptr ds:[MODE_FLAGS], 1000h	;@09C81
	jne	@@3	;@09C87
	test	byte ptr es:[OPND_FLAGS], 40h	;@09C89
	jne	@@3	;@09C8F
	cmp	word ptr es:[OPND_SYMBOL], 0	;@09C91
	jne	@@3	;@09C97
	mov	al, byte ptr es:[OPND_VALUE_TOP]	;@09C99
	cbw	;@09C9D
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]	;@09C9E
	mov	ah, 3	;@09CA3
	jne	@@1	;@09CA5
	test	word ptr ds:[MODE_FLAGS], 8	;@09CA7
	jne	@@3	;@09CAD
	cmp	al, byte ptr es:[OPND_VALUE+1]	;@09CAF
	mov	ah, 2	;@09CB4
	jne	@@1	;@09CB6
	test	byte ptr es:[OPND_FLAGS], 4	;@09CB8
	je	@@3	;@09CBE
	mov	ah, 1	;@09CC0
	mov	al, byte ptr es:[OPND_RELOC]	;@09CC2
	and	al, 7	;@09CC6
	cmp	al, 5	;@09CC8
	je	@@1	;@09CCA
	cmp	al, 6	;@09CCC
	jne	@@3	;@09CCE
@@1:	mov	byte ptr es:[OPND_SIZE], ah	;@09CD0
@@2:	clc	;@09CD5
	ret	;@09CD6
@@3:	stc	;@09CD7
	ret	;@09CD8
; MINUS_LOCATION, PLUS_LOCATION: subtract the location counter from the operand's value (or add
; it).
MINUS_LOCATION:	call	CURRENT_LOCATION	;@09CD9
	sub	word ptr es:[OPND_VALUE], ax	;@09CDC
	sbb	word ptr es:[OPND_VALUE_HIGH], dx	;@09CE1
	sbb	byte ptr es:[OPND_VALUE_TOP], 0	;@09CE6
	ret	;@09CEC
PLUS_LOCATION:	call	CURRENT_LOCATION	;@09CED
	add	word ptr es:[OPND_VALUE], ax	;@09CF0
	adc	word ptr es:[OPND_VALUE_HIGH], dx	;@09CF5
	adc	byte ptr es:[OPND_VALUE_TOP], 0	;@09CFA
	ret	;@09D00
; VALUE_EQUALS_AX: carry clear (and zero flag) when the operand ES is the known constant AX: no
; undefined symbol, not relocatable, OPND_VALUE equal to AX; carry otherwise.
VALUE_EQUALS_AX:	cmp	word ptr es:[OPND_SYMBOL], 0	;@09D01
	jne	@@1	;@09D07
	test	byte ptr es:[OPND_FLAGS], 4	;@09D09
	jne	@@1	;@09D0F
	cmp	ax, word ptr es:[OPND_VALUE]	;@09D11
	jne	@@1	;@09D16
	ret	;@09D18
@@1:	stc	;@09D19
	ret	;@09D1A
; IS_DISP8: carry unless the operand is a known constant that fits a sign-extended byte.
IS_DISP8:	cmp	word ptr es:[OPND_SYMBOL], 0	;@09D1B
	jne	RETURN_CARRY	;@09D21
	test	byte ptr es:[OPND_FLAGS], 4	;@09D23
	jne	RETURN_CARRY	;@09D29
	mov	al, byte ptr es:[OPND_VALUE]	;@09D2B
	cbw	;@09D2F
	cmp	ah, byte ptr es:[OPND_VALUE+1]	;@09D30
	jne	RETURN_CARRY	;@09D35
	ret	;@09D37
; IS_SIGNED_BYTE: carry clear (and zero flag) when the operand is a known constant that fits a
; sign-extended byte (under .386 its high word checked too); carry otherwise.
IS_SIGNED_BYTE:	cmp	word ptr es:[OPND_SYMBOL], 0	;@09D38
	jne	RETURN_CARRY	;@09D3E
	test	byte ptr es:[OPND_FLAGS], 4	;@09D40
	jne	RETURN_CARRY	;@09D46
	mov	al, byte ptr es:[OPND_VALUE]	;@09D48
	cbw	;@09D4C
	cmp	ah, byte ptr es:[OPND_VALUE+1]	;@09D4D
	jne	RETURN_CARRY	;@09D52
	test	word ptr ds:[MODE_FLAGS], 8	;@09D54
	jne	@@1	;@09D5A
	ret	;@09D5C
@@1:	cwd	;@09D5D
	cmp	dx, word ptr es:[OPND_VALUE_HIGH]	;@09D5E
	jne	RETURN_CARRY	;@09D63
	ret	;@09D65
; RETURN_CARRY: return with carry set.
RETURN_CARRY:	stc	;@09D66
	ret	;@09D67
; JUMP_WITHIN_SEGMENT, SHORT_JUMP_REACHES: JUMP_WITHIN_SEGMENT: no carry when a jump to a far
; label (a JMP or CALL, or a LOOP or conditional jump that JUMPS expands) can be made near: with
; SMART (MODE_FLAGS 20h; ENC_JMP enters past that test when MODE_FLAGS 2000h is clear), a target
; with no undefined symbol whose frame is the segment CS is assumed to (in Ideal mode: whose frame
; and the current segment have one outermost frame symbol); carry otherwise. SHORT_JUMP_REACHES:
; no carry when a two-byte short jump reaches the target: no undefined symbol, a constant or an
; address (OPND_RELOC kind 1 to 3) in the current segment, whose distance from the location
; counter plus 2 fits a signed byte; carry otherwise, for the near form. (formerly
; JUMP_TARGET_HERE).
JUMP_WITHIN_SEGMENT:	test	word ptr ds:[MODE_FLAGS], 20h	;@09D68
	je	@@1	;@09D6E
; JUMP_WITHIN_SEGMENT_2: JUMP_WITHIN_SEGMENT past its SMART test (ENC_JMP's entry when MODE_FLAGS
; 2000h is clear).
JUMP_WITHIN_SEGMENT_2	equ	$	; equ $, not a label, to keep the @@ scope
	cmp	word ptr es:[OPND_SYMBOL], 0	;@09D70
	jne	@@1	;@09D76
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@09D78
	test	word ptr ds:[MODE_FLAGS], 1000h	;@09D7B
	jne	@@2	;@09D81
	test	byte ptr es:[OPND_FLAGS], 4	;@09D83
	je	@@1	;@09D89
	push	es	;@09D8B
	push	cx	;@09D8C
	mov	es, word ptr ds:[REGISTER_SYMBOLS+78]	; "CS"	;@09D8D
	call	SYMBOL_CURRENT_VALUE	;@09D91
	mov	es, ax	;@09D94
	mov	ax, word ptr es:[OPND_SEGMENT]	;@09D96
	test	byte ptr es:[OPND_FLAGS], 4	;@09D9A
	pop	cx	;@09DA0
	pop	es	;@09DA1
	je	@@1	;@09DA2
	mov	dx, ax	;@09DA4
	mov	ax, word ptr es:[OPND_FRAME]	;@09DA6
	and	ax, ax	;@09DAA
	je	@@1	;@09DAC
	cmp	ax, dx	;@09DAE
	jne	@@1	;@09DB0
	ret	;@09DB2
@@1:	stc	;@09DB3
	ret	;@09DB4
@@2:	and	ax, ax	;@09DB5
	je	@@1	;@09DB7
	mov	dx, ax	;@09DB9
	mov	ax, word ptr es:[OPND_FRAME]	;@09DBB
	and	ax, ax	;@09DBF
	je	@@1	;@09DC1
	push	es	;@09DC3
	mov	es, ax	;@09DC4
	call	OUTERMOST_SEGMENT	;@09DC6
	call	SEGMENT_FRAME_SYMBOL	;@09DC9
	xchg	ax, dx	;@09DCC
	mov	es, ax	;@09DCD
	call	OUTERMOST_SEGMENT	;@09DCF
	call	SEGMENT_FRAME_SYMBOL	;@09DD2
	pop	es	;@09DD5
	cmp	ax, dx	;@09DD6
	jne	@@1	;@09DD8
	ret	;@09DDA
SHORT_JUMP_REACHES:	cmp	word ptr es:[OPND_SYMBOL], 0	;@09DDB
	jne	@@4	;@09DE1
	test	byte ptr es:[OPND_FLAGS], 4	;@09DE3
	je	@@2	;@09DE9
	mov	al, byte ptr es:[OPND_RELOC]	;@09DEB
	and	al, 7	;@09DEF
	cmp	al, 3	;@09DF1
	je	@@1	;@09DF3
	cmp	al, 2	;@09DF5
	je	@@1	;@09DF7
	cmp	al, 1	;@09DF9
	jne	@@4	;@09DFB
@@1:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@09DFD
	cmp	ax, word ptr es:[OPND_SEGMENT]	;@09E00
	jne	@@4	;@09E05
@@2:	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@09E07
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@09E0A
	mov	bx, word ptr es:[OPND_VALUE]	;@09E0E
	sub	bx, ax	;@09E13
	mov	ax, bx	;@09E15
	mov	bx, word ptr es:[OPND_VALUE_HIGH]	;@09E17
	sbb	bx, dx	;@09E1C
	sub	ax, 2	;@09E1E
	sbb	bx, 0	;@09E21
	and	bx, bx	;@09E24
	je	@@3	;@09E26
	cmp	bx, -1	;@09E28
	jne	@@4	;@09E2B
@@3:	cmp	ah, bl	;@09E2D
	jne	@@4	;@09E2F
	xor	bl, al	;@09E31
	and	bl, 80h	;@09E33
	je	@@5	;@09E36
@@4:	stc	;@09E38
@@5:	ret	;@09E39
; SOURCE_IS_IMMEDIATE: ES = the right operand; carry unless it is an immediate: no carry for an
; operand with no register or memory bits (OPND_FLAGS 0C0h clear) and OPND_SIZE bit 7 clear, with
; the warning "Constant assumed to mean immediate constant" (8080h) when OPND_STATE bit 7 and
; WARNING_FLAGS 8000h are set; no carry also for OPND_SIZE exactly 80h with an undefined symbol
; when the left operand is a memory operand (ES is then the left operand).
SOURCE_IS_IMMEDIATE:	mov	es, word ptr ds:[RIGHT_OPERAND]	;@09E3A
	mov	al, byte ptr es:[OPND_FLAGS]	;@09E3E
	test	al, 0C0h	;@09E42
	jne	@@1	;@09E44
	test	byte ptr es:[OPND_SIZE], 80h	;@09E46
	je	@@3	;@09E4C
	cmp	byte ptr es:[OPND_SIZE], 80h	;@09E4E
	jne	@@1	;@09E54
	cmp	word ptr es:[OPND_SYMBOL], 0	;@09E56
	je	@@1	;@09E5C
	mov	es, word ptr ds:[LEFT_OPERAND]	;@09E5E
	test	byte ptr es:[OPND_FLAGS], 80h	;@09E62
	jne	@@2	;@09E68
@@1:	stc	;@09E6A
@@2:	ret	;@09E6B
@@3:	test	byte ptr es:[OPND_STATE], 80h	;@09E6C
	je	@@2	;@09E72
	test	word ptr ds:[WARNING_FLAGS], 8000h	;@09E74
	je	@@2	;@09E7A
	mov	ax, 8080h	;@09E7C
	call	ERROR_REPORT_AX	;@09E7F
	clc	;@09E82
	ret	;@09E83
; IS_32BIT_OPERAND, OPERAND_ADDRESS_SIZE, IS_32BIT_ADDRESSING, EMIT_ADSIZE: under .386 (MODE_FLAGS
; 8): IS_32BIT_OPERAND gives carry when the operand ES is 32-bit (OPND_STATE bit 1 forces 32, bit
; 0 forces 16, else the current segment's USE32); OPERAND_ADDRESS_SIZE gives AL = the bytes of the
; offset plus one when a size prefix is needed: 2 (16-bit in a 16-bit segment), 3 (16-bit in a
; USE32 segment), 4 (32-bit in a USE32 segment) or 5 (32-bit in a 16-bit segment), for the lengths
; of jumps (EMIT_RELATIVE_JUMP, LOOP_EMIT, ENC_JCC_BODY); IS_32BIT_ADDRESSING gives carry when the
; operand's addressing is 32-bit; EMIT_ADSIZE emits the address-size prefix it needs. Outside .386
; all are 16-bit.
IS_32BIT_OPERAND:	test	word ptr ds:[MODE_FLAGS], 8	;@09E84
	jne	@@1	;@09E8A
	ret	;@09E8C
@@1:	mov	al, byte ptr es:[OPND_STATE]	;@09E8D
	test	al, 2	;@09E91
	jne	@@2	;@09E93
	test	al, 1	;@09E95
	jne	@@3	;@09E97
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@09E99
	and	ax, ax	;@09E9C
	je	@@3	;@09E9E
	call	SEGMENT_USE32_FLAG	;@09EA0
	je	@@3	;@09EA3
@@2:	stc	;@09EA5
@@3:	ret	;@09EA6
OPERAND_ADDRESS_SIZE:	test	word ptr ds:[MODE_FLAGS], 8	;@09EA7
	je	@@4	;@09EAD
	mov	al, byte ptr es:[OPND_STATE]	;@09EAF
	test	al, 2	;@09EB3
	jne	@@3	;@09EB5
	test	al, 1	;@09EB7
	jne	@@4	;@09EB9
@@1:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@09EBB
	and	ax, ax	;@09EBE
	je	@@2	;@09EC0
	call	SEGMENT_USE32_FLAG	;@09EC2
	je	@@2	;@09EC5
	mov	al, 4	;@09EC7
	ret	;@09EC9
@@2:	mov	al, 2	;@09ECA
	ret	;@09ECC
@@3:	call	@@1	;@09ECD
	cmp	al, 4	;@09ED0
	je	@@5	;@09ED2
	mov	al, 5	;@09ED4
	ret	;@09ED6
@@4:	call	@@1	;@09ED7
	cmp	al, 2	;@09EDA
	je	@@5	;@09EDC
	mov	al, 3	;@09EDE
@@5:	ret	;@09EE0
IS_32BIT_ADDRESSING:	test	word ptr ds:[MODE_FLAGS], 8	;@09EE1
	jne	@@1	;@09EE7
	ret	;@09EE9
@@1:	mov	al, byte ptr es:[OPND_STATE]	;@09EEA
	and	al, 0Ch	;@09EEE
	je	@@2	;@09EF0
	test	al, 4	;@09EF2
	je	@@4	;@09EF4
	test	al, 8	;@09EF6
	je	@@5	;@09EF8
	mov	al, byte ptr es:[OPND_FLAGS]	;@09EFA
	test	al, 40h	;@09EFE
	je	@@4	;@09F00
	mov	bx, word ptr es:[OPND_BASE]	;@09F02
	sub	bx, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@09F07
	cmp	bx, 3Ch	;@09F0B
	ret	;@09F0E
@@2:	test	byte ptr es:[OPND_FLAGS], 80h	;@09F0F
	je	@@3	;@09F15
	cmp	word ptr es:[OPND_SYMBOL], 0	;@09F17
	jne	@@3	;@09F1D
	mov	al, byte ptr es:[OPND_VALUE_TOP]	;@09F1F
	cbw	;@09F23
	cmp	word ptr es:[OPND_VALUE_HIGH], ax	;@09F24
	jne	@@4	;@09F29
	ret	;@09F2B
@@3:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@09F2C
	and	ax, ax	;@09F2F
	je	@@5	;@09F31
	call	SEGMENT_USE32_FLAG	;@09F33
	je	@@5	;@09F36
@@4:	stc	;@09F38
@@5:	ret	;@09F39
; SEGMENT_WORD_SIZE: AL = the current segment's word size code (2, or 3 in a USE32 segment).
SEGMENT_WORD_SIZE:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@09F3A
	and	ax, ax	;@09F3D
	je	@@1	;@09F3F
	call	SEGMENT_USE32_FLAG	;@09F41
	je	@@1	;@09F44
	mov	al, 3	;@09F46
	ret	;@09F48
@@1:	mov	al, 2	;@09F49
	ret	;@09F4B
; EMIT_ADSIZE: the address-size prefix (67h) when needed: EMIT_ADSIZE_32 or EMIT_ADSIZE_16 by
; IS_32BIT_ADDRESSING.
EMIT_ADSIZE:	call	IS_32BIT_ADDRESSING	;@09F4C
	jb	EMIT_ADSIZE_32	;@09F4F
; EMIT_ADSIZE_16, EMIT_ADSIZE_32: the address-size prefix (67h) when the address size differs
; from the segment's.
EMIT_ADSIZE_16:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@09F51
	and	ax, ax	;@09F54
	je	@@1	;@09F56
	call	SEGMENT_USE32_FLAG	;@09F58
	je	@@1	;@09F5B
	mov	al, 67h	;@09F5D
	jmp	EMIT_SIZE_PREFIX_BYTE	;@09F5F
@@1:	ret	;@09F62
EMIT_ADSIZE_32:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@09F63
	and	ax, ax	;@09F66
	je	@@1	;@09F68
	call	SEGMENT_USE32_FLAG	;@09F6A
	jne	@@2	;@09F6D
@@1:	mov	al, 67h	;@09F6F
	jmp	EMIT_SIZE_PREFIX_BYTE	;@09F71
@@2:	ret	;@09F74
	db	90h	; a NOP to an even address (inferred: EVEN in Borland's source; here EVEN gives the same byte but warns, the segment being byte-aligned)	;@09F75
; EMIT_OPERAND_SIZE: the operand-size prefix (66h) by the operand ES's size: EMIT_OPSIZE_32 or
; EMIT_OPSIZE_16.
EMIT_OPERAND_SIZE:	mov	al, byte ptr es:[OPND_SIZE]	;@09F76
	cmp	al, 3	;@09F7A
	je	EMIT_OPSIZE_32	;@09F7C
	cmp	al, 2	;@09F7E
	je	EMIT_OPSIZE_16	;@09F80
	ret	;@09F82
; EMIT_OPSIZE_16, EMIT_OPSIZE_32: the operand-size prefix (66h) when a word (or doubleword) operand
; differs from the segment's size; EMIT_OPERAND_SIZE picks by the operand ES.
EMIT_OPSIZE_16:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@09F83
	and	ax, ax	;@09F86
	je	@@1	;@09F88
	call	SEGMENT_USE32_FLAG	;@09F8A
	je	@@1	;@09F8D
	mov	al, 66h	;@09F8F
	jmp	EMIT_SIZE_PREFIX_BYTE	;@09F91
@@1:	ret	;@09F94
EMIT_OPSIZE_32:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@09F95
	and	ax, ax	;@09F98
	je	@@1	;@09F9A
	call	SEGMENT_USE32_FLAG	;@09F9C
	je	@@1	;@09F9F
	ret	;@09FA1
@@1:	mov	al, 66h	;@09FA2
	jmp	EMIT_SIZE_PREFIX_BYTE	;@09FA4
; EMIT_SEGMENT_PREFIX: the prefixes a memory operand ES needs before its opcode: the segment
; override prefix (SEGMENT_PREFIXES, EMIT_OVERRIDE_BYTE) when CHECK_SEGMENT_OVERRIDE gives a
; register, then the address-size prefix (EMIT_ADSIZE); nothing for an operand that is not memory.
; A CS override on an instruction that writes its destination (DEST_WRITTEN_FLAG) also gives the
; warning "CS override in protected mode" (8060h) when that warning (WARNING_FLAGS 4) and
; MODE_FLAGS 80h are on. (formerly CHECK_CS_OVERRIDE).
EMIT_SEGMENT_PREFIX:	call	CHECK_SEGMENT_OVERRIDE	;@09FA7
	jne	@@2	;@09FAA
	test	byte ptr es:[OPND_FLAGS], 80h	;@09FAC
	je	@@1	;@09FB2
	jmp	EMIT_ADSIZE	;@09FB4
@@1:	ret	;@09FB6
@@2:	call	REGISTER_NUMBER	;@09FB7
	sub	al, 8	;@09FBA
	cmp	al, 1	;@09FBC
	je	@@4	;@09FBE
@@3:	mov	bx, SEGMENT_PREFIXES	;@09FC0
	xlat	;@09FC3
	call	EMIT_OVERRIDE_BYTE	;@09FC4
	jmp	EMIT_ADSIZE	;@09FC7
@@4:	test	word ptr ds:[WARNING_FLAGS], 4	;@09FC9
	je	@@3	;@09FCF
	cmp	byte ptr ds:[DEST_WRITTEN_FLAG], 0	;@09FD1
	je	@@3	;@09FD6
	test	word ptr ds:[MODE_FLAGS], 80h	;@09FD8
	je	@@3	;@09FDE
	push	cx	;@09FE0
	mov	cx, 8060h	;@09FE1
	call	ERROR_REPORT	;@09FE4
	pop	cx	;@09FE7
	jmp	@@3	;@09FE8
; CHECK_SEGMENT_OVERRIDE: AX = the segment register whose override the memory operand ES needs,
; zero flag clear; AX 0 with zero flag when none is needed (OPERAND_SEGMENT's register is the one
; its base register implies, OPERAND_BASE_SEGMENT); for an operand that is not memory it returns
; at once with zero flag, AX unchanged. "Can't address with currently ASSUMEd segment registers"
; (31h) when no register reaches it, "Can't override ES segment" (3Ch) when the default register
; (DEFAULT_SEGMENT_REG) is ES; AX 0 with zero flag after either.
CHECK_SEGMENT_OVERRIDE:	test	byte ptr es:[OPND_FLAGS], 80h	;@09FEA
	jne	@@1	;@09FF0
	ret	;@09FF2
@@1:	call	OPERAND_SEGMENT	;@09FF3
	and	ax, ax	;@09FF6
	je	@@3	;@09FF8
	push	ax	;@09FFA
	call	OPERAND_BASE_SEGMENT	;@09FFB
	pop	bx	;@09FFE
	xchg	ax, bx	;@09FFF
	cmp	ax, bx	;@0A000
	je	@@4	;@0A002
	mov	bx, word ptr ds:[DEFAULT_SEGMENT_REG]	;@0A004
	cmp	bx, word ptr ds:[REGISTER_SYMBOLS+76]	; "ES"	;@0A008
	je	@@2	;@0A00C
	ret	;@0A00E
@@2:	mov	ax, 3Ch	;@0A00F
	call	ERROR_REPORT_AX	;@0A012
	xor	ax, ax	;@0A015
	ret	;@0A017
@@3:	mov	ax, 31h	;@0A018
	call	ERROR_REPORT_AX	;@0A01B
@@4:	xor	ax, ax	;@0A01E
	ret	;@0A020
; OPERAND_SEGMENT: AX = the segment register that reaches the memory operand ES, zero flag when
; none (AX 0): its override; else, when its frame is not a segment or group, the one its base
; register implies (OPERAND_BASE_SEGMENT); else by ASSUME: that implied register if its ASSUME
; reaches the operand, then the first 4, or under .386 6, register symbols of the table at 5642h;
; an ASSUME to an undefined symbol may make the operand refer to it (OPND_SYMBOL,
; LINE_STATUS_FLAGS bit 0). On the way the operand's relocation is made an offset: OPND_RELOC kind
; 3 becomes kind 1 (then OPERAND_FRAME), kind 2 loses its fixup.
OPERAND_SEGMENT:	push	cx	;@0A021
	mov	bx, word ptr es:[OPND_OVERRIDE]	;@0A022
	and	bx, bx	;@0A027
	je	@@3	;@0A029
	push	es	;@0A02B
	mov	es, bx	;@0A02C
	call	SYMBOL_CURRENT_VALUE	;@0A02E
	mov	es, ax	;@0A031
	cmp	word ptr es:[OPND_SYMBOL], 0	;@0A033
	pop	es	;@0A039
	jne	@@1	;@0A03A
	call	SEGREG_REACHES_OPERAND	;@0A03C
@@1:	mov	bx, word ptr es:[OPND_OVERRIDE]	;@0A03F
	jmp	@@20	;@0A044
@@2:	call	OPERAND_BASE_SEGMENT	;@0A047
	mov	bx, ax	;@0A04A
	jmp	@@20	;@0A04C
@@3:	mov	ax, word ptr es:[OPND_FRAME]	;@0A04F
	and	ax, ax	;@0A053
	je	@@2	;@0A055
	call	IS_EXTERNAL_SYMBOL	;@0A057
	jne	@@2	;@0A05A
	call	OPERAND_BASE_SEGMENT	;@0A05C
	push	es	;@0A05F
	mov	es, ax	;@0A060
	call	SYMBOL_CURRENT_VALUE	;@0A062
	mov	di, ax	;@0A065
	mov	es, ax	;@0A067
	mov	bx, word ptr es:[OPND_SYMBOL]	;@0A069
	pop	es	;@0A06E
	and	bx, bx	;@0A06F
	jne	@@11	;@0A071
	call	SEGREG_REACHES_OPERAND	;@0A073
	je	@@2	;@0A076
	cmp	word ptr es:[OPND_SYMBOL], 0	;@0A078
	jne	@@10	;@0A07E
	xor	di, di	;@0A080
	mov	cx, 6	;@0A082
	test	word ptr ds:[MODE_FLAGS], 8	;@0A085
	jne	@@4	;@0A08B
	mov	cx, 4	;@0A08D
@@4:	mov	bx, REGISTER_SYMBOLS+58h	;@0A090
@@5:	mov	ax, word ptr [bx]	;@0A093
	call	IS_REGISTER_SYMBOL	;@0A095
	jne	@@8	;@0A098
	push	bx	;@0A09A
	push	cx	;@0A09B
	push	di	;@0A09C
	push	es	;@0A09D
	mov	es, ax	;@0A09E
	call	SYMBOL_CURRENT_VALUE	;@0A0A0
	mov	di, es	;@0A0A3
	mov	es, ax	;@0A0A5
	cmp	word ptr es:[OPND_SYMBOL], 0	;@0A0A7
	pop	es	;@0A0AD
	jne	@@6	;@0A0AE
	call	SEGREG_REACHES_OPERAND	;@0A0B0
	pop	di	;@0A0B3
	jne	@@7	;@0A0B4
	pop	cx	;@0A0B6
	pop	bx	;@0A0B7
	mov	bx, word ptr [bx]	;@0A0B8
	jmp	@@20	;@0A0BA
@@6:	pop	ax	;@0A0BD
@@7:	pop	cx	;@0A0BE
	pop	bx	;@0A0BF
@@8:	add	bx, 2	;@0A0C0
	loop	@@5	;@0A0C3
	and	di, di	;@0A0C5
	je	@@14	;@0A0C7
	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@0A0C9
	jne	@@14	;@0A0CE
	mov	word ptr es:[OPND_SYMBOL], di	;@0A0D0
	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0A0D5
@@9:	xor	bx, bx	;@0A0DA
	mov	ax, word ptr ds:[DEFAULT_SEGMENT_REG]	;@0A0DC
	cmp	ax, word ptr ds:[REGISTER_SYMBOLS+76]	; "ES"	;@0A0DF
	je	@@20	;@0A0E3
	mov	bx, di	;@0A0E5
	jmp	short @@20	;@0A0E7
@@10:	mov	di, word ptr ds:[REGISTER_SYMBOLS+78]	; "CS"	;@0A0E9
	jmp	@@9	;@0A0ED
@@11:	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@0A0EF
	jne	@@14	;@0A0F4
	mov	ax, bx	;@0A0F6
	xor	bx, bx	;@0A0F8
	cmp	ax, word ptr es:[OPND_SEGMENT]	;@0A0FA
	je	@@19	;@0A0FF
	push	di	;@0A101
	mov	cx, 6	;@0A102
	test	word ptr ds:[MODE_FLAGS], 8	;@0A105
	jne	@@12	;@0A10B
	mov	cx, 4	;@0A10D
@@12:	mov	bx, REGISTER_SYMBOLS+58h	;@0A110
@@13:	mov	ax, word ptr [bx]	;@0A113
	call	IS_REGISTER_SYMBOL	;@0A115
	jne	@@17	;@0A118
	push	bx	;@0A11A
	push	cx	;@0A11B
	push	es	;@0A11C
	mov	es, ax	;@0A11D
	call	SYMBOL_CURRENT_VALUE	;@0A11F
	mov	es, ax	;@0A122
	mov	bx, word ptr es:[OPND_SYMBOL]	;@0A124
	pop	es	;@0A129
	and	bx, bx	;@0A12A
	jne	@@15	;@0A12C
	call	SEGREG_REACHES_OPERAND	;@0A12E
	jne	@@16	;@0A131
	pop	cx	;@0A133
	pop	bx	;@0A134
	mov	bx, word ptr [bx]	;@0A135
	pop	di	;@0A137
	jmp	short @@20	;@0A138
@@14:	xor	bx, bx	;@0A13A
	jmp	short @@20	;@0A13C
@@15:	cmp	bx, word ptr es:[OPND_SEGMENT]	;@0A13E
	jne	@@16	;@0A143
	pop	cx	;@0A145
	pop	bx	;@0A146
	mov	bx, word ptr [bx]	;@0A147
	jmp	short @@18	;@0A149
@@16:	pop	cx	;@0A14B
	pop	bx	;@0A14C
@@17:	add	bx, 2	;@0A14D
	loop	@@13	;@0A150
	xor	bx, bx	;@0A152
@@18:	pop	di	;@0A154
@@19:	mov	word ptr es:[OPND_SYMBOL], di	;@0A155
	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0A15A
@@20:	mov	cx, bx	;@0A15F
	mov	al, byte ptr es:[OPND_RELOC]	;@0A161
	and	al, 7	;@0A165
	cmp	al, 3	;@0A167
	je	@@21	;@0A169
	cmp	al, 2	;@0A16B
	jne	@@23	;@0A16D
@@21:	sub	byte ptr es:[OPND_RELOC], 2	;@0A16F
	jne	@@22	;@0A175
	and	byte ptr es:[OPND_FLAGS], 0FBh	;@0A177
	xor	ax, ax	;@0A17D
	mov	word ptr es:[OPND_FRAME], ax	;@0A17F
	mov	word ptr es:[OPND_SEGMENT], ax	;@0A183
	mov	ax, cx	;@0A187
	pop	cx	;@0A189
	and	ax, ax	;@0A18A
	ret	;@0A18C
@@22:	call	OPERAND_FRAME	;@0A18D
@@23:	mov	ax, cx	;@0A190
	pop	cx	;@0A192
	and	ax, ax	;@0A193
	ret	;@0A195
; EMIT_IMMEDIATE, EMIT_IMM8, EMIT_IMM16, EMIT_IMM32: the operand's value as an immediate of the
; operand's size (byte, word, doubleword), its fixup noted.
EMIT_IMMEDIATE:	mov	al, byte ptr es:[OPND_SIZE]	;@0A196
	cmp	al, 2	;@0A19A
	je	EMIT_IMM16	;@0A19C
	cmp	al, 1	;@0A19E
	jne	EMIT_IMM32	;@0A1A0
EMIT_IMM8:	mov	dh, 2	;@0A1A2
	call	NOTE_FIXUP	;@0A1A4
	mov	al, byte ptr es:[OPND_VALUE]	;@0A1A7
	jmp	EMIT_BYTE	;@0A1AB
; EMIT_ADDRESS_OFFSET: a direct memory operand's offset (MOV's accumulator moffs form, LEA's MOV
; reg,immediate form): 32 bits (EMIT_IMM32) under 32-bit addressing (IS_32BIT_ADDRESSING carry),
; else 16 bits (EMIT_IMM16) when it fits (OPND_VALUE_HIGH the sign of OPND_VALUE_TOP), else
; "Illegal indexing mode" (21h) and nothing emitted. (formerly CHECK_INDEXING).
EMIT_ADDRESS_OFFSET:	call	IS_32BIT_ADDRESSING	;@0A1AE
	jb	EMIT_IMM32	;@0A1B1
	mov	al, byte ptr es:[OPND_VALUE_TOP]	;@0A1B3
	cbw	;@0A1B7
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]	;@0A1B8
	je	EMIT_IMM16	;@0A1BD
	mov	ax, 21h	;@0A1BF
	jmp	ERROR_REPORT_AX	;@0A1C2
EMIT_IMM16:	mov	dh, 2	;@0A1C5
	call	NOTE_FIXUP	;@0A1C7
	mov	ax, word ptr es:[OPND_VALUE]	;@0A1CA
	jmp	EMIT_WORD	;@0A1CE
EMIT_IMM32:	mov	dh, 4	;@0A1D1
	call	NOTE_FIXUP	;@0A1D3
	mov	ax, word ptr es:[OPND_VALUE]	;@0A1D6
	mov	cx, word ptr es:[OPND_VALUE_HIGH]	;@0A1DA
	jmp	EMIT_DWORD	;@0A1DF
; EMIT_FAR_16, EMIT_FAR_32: a far address: offset and segment (16- or 32-bit offset).
EMIT_FAR_16:	mov	dh, 2	;@0A1E2
	call	NOTE_FIXUP	;@0A1E4
	mov	ax, word ptr es:[OPND_VALUE]	;@0A1E7
	mov	cx, word ptr es:[OPND_FIELD_16]	;@0A1EB
	jmp	EMIT_DWORD	;@0A1F0
; EMIT_QWORD_ADDRESS, EMIT_PWORD_ADDRESS, EMIT_TBYTE_ADDRESS: an address (its fixup noted) as an 8-,
; 6- or 10-byte value, the rest filled with its sign.
EMIT_QWORD_ADDRESS:	mov	dh, 4	;@0A1F3
	call	NOTE_FIXUP	;@0A1F5
	mov	ax, word ptr es:[OPND_VALUE]	;@0A1F8
	mov	bx, word ptr es:[OPND_VALUE_HIGH]	;@0A1FC
	mov	dh, byte ptr es:[OPND_VALUE_TOP]	;@0A201
	mov	cx, 8	;@0A206
	jmp	EMIT_LONG_VALUE	;@0A209
EMIT_PWORD_ADDRESS:	mov	dh, 4	;@0A20C
	call	NOTE_FIXUP	;@0A20E
	mov	ax, word ptr es:[OPND_VALUE]	;@0A211
	mov	bx, word ptr es:[OPND_VALUE_HIGH]	;@0A215
	mov	dh, byte ptr es:[OPND_VALUE_TOP]	;@0A21A
	mov	cx, 6	;@0A21F
	jmp	EMIT_LONG_VALUE	;@0A222
EMIT_FAR_32:	mov	dh, 4	;@0A225
	call	NOTE_FIXUP	;@0A227
	mov	ax, word ptr es:[OPND_VALUE]	;@0A22A
	mov	cx, word ptr es:[OPND_VALUE_HIGH]	;@0A22E
	mov	di, word ptr es:[OPND_FIELD_16]	;@0A233
	jmp	EMIT_3WORDS	;@0A238
EMIT_TBYTE_ADDRESS:	mov	dh, 4	;@0A23B
	call	NOTE_FIXUP	;@0A23D
	mov	ax, word ptr es:[OPND_VALUE]	;@0A240
	mov	bx, word ptr es:[OPND_VALUE_HIGH]	;@0A244
	mov	dh, byte ptr es:[OPND_VALUE_TOP]	;@0A249
	mov	cx, 0Ah	;@0A24E
	jmp	EMIT_LONG_VALUE	;@0A251
; EMIT_4_BYTES, EMIT_6_BYTES, EMIT_8_BYTES, EMIT_10_BYTES: EMIT_BYTES for a DD, DF, DQ or DT value.
EMIT_4_BYTES:	mov	cx, 4	;@0A254
	jmp	EMIT_BYTES	;@0A257
EMIT_6_BYTES:	mov	cx, 6	;@0A25A
	jmp	EMIT_BYTES	;@0A25D
EMIT_8_BYTES:	mov	cx, 8	;@0A260
	jmp	EMIT_BYTES	;@0A263
EMIT_10_BYTES:	mov	cx, 0Ah	;@0A266
	jmp	EMIT_BYTES	;@0A269
; EMIT_MODRM: the ModR/M byte for the operand ES (the reg field, already shifted, in CL), then any
; SIB byte and displacement; a register operand gives mod 11 ("Illegal use of segment register"
; for a segment register), an address mode the processor cannot encode is "Illegal indexing mode".
EMIT_MODRM:	test	byte ptr es:[OPND_FLAGS], 80h	;@0A26C
	jne	@@4	;@0A272
	test	byte ptr es:[OPND_FLAGS], 40h	;@0A274
	je	@@2	;@0A27A
	mov	ax, word ptr es:[OPND_BASE]	;@0A27C
	call	REGISTER_NUMBER	;@0A280
	cmp	al, 8	;@0A283
	jae	@@1	;@0A285
	or	al, cl	;@0A287
	or	al, 0C0h	;@0A289
	jmp	EMIT_BYTE	;@0A28B
@@1:	mov	ax, 3Eh	;@0A28E
	jmp	ERROR_REPORT_AX	;@0A291
@@2:	mov	ax, 3Dh	;@0A294
	jmp	ERROR_REPORT_AX	;@0A297
@@3:	mov	ax, 21h	;@0A29A
	jmp	ERROR_REPORT_AX	;@0A29D
@@4:	call	IS_32BIT_ADDRESSING	;@0A2A0
	jae	@@5	;@0A2A3
	jmp	@@13	;@0A2A5
@@5:	mov	al, byte ptr es:[OPND_VALUE_TOP]	;@0A2A8
	cbw	;@0A2AC
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]	;@0A2AD
	jne	@@3	;@0A2B2
	mov	al, byte ptr es:[OPND_FLAGS]	;@0A2B4
	test	al, 40h	;@0A2B8
	jne	@@7	;@0A2BA
	mov	al, 6	;@0A2BC
	or	al, cl	;@0A2BE
	call	EMIT_BYTE	;@0A2C0
	mov	dh, 2	;@0A2C3
	call	NOTE_FIXUP	;@0A2C5
	mov	ax, word ptr es:[OPND_VALUE]	;@0A2C8
	jmp	EMIT_WORD	;@0A2CC
@@6:	mov	al, cl	;@0A2CF
	or	al, 80h	;@0A2D1
	call	EMIT_BYTE	;@0A2D3
	mov	dh, 2	;@0A2D6
	call	NOTE_FIXUP	;@0A2D8
	mov	ax, word ptr es:[OPND_VALUE]	;@0A2DB
	jmp	EMIT_WORD	;@0A2DF
@@7:	cmp	word ptr es:[OPND_SYMBOL], 0	;@0A2E2
	jne	@@6	;@0A2E8
	test	al, 20h	;@0A2EA
	jne	@@3	;@0A2EC
	mov	ax, word ptr es:[OPND_BASE]	;@0A2EE
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@0A2F2
	shr	ax, 1	;@0A2F6
	sub	ax, 1Eh	;@0A2F8
	jb	@@3	;@0A2FB
	cmp	al, 8	;@0A2FD
	jae	@@3	;@0A2FF
	mov	bx, ADDR_REG_CODES	;@0A301
	xlat	;@0A304
	test	al, 80h	;@0A305
	jne	@@3	;@0A307
	mov	dh, al	;@0A309
	test	byte ptr es:[OPND_FLAGS], 10h	;@0A30B
	je	@@8	;@0A311
	mov	ax, word ptr es:[OPND_INDEX]	;@0A313
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@0A317
	shr	ax, 1	;@0A31B
	sub	ax, 1Eh	;@0A31D
	jb	@@12	;@0A320
	cmp	al, 8	;@0A322
	jae	@@12	;@0A324
	mov	bx, ADDR_REG_CODES	;@0A326
	xlat	;@0A329
	test	al, 80h	;@0A32A
	jne	@@12	;@0A32C
	shl	al, 1	;@0A32E
	shl	al, 1	;@0A330
	or	al, dh	;@0A332
	mov	bx, ADDR_RM_CODES	;@0A334
	xlat	;@0A337
	test	al, 80h	;@0A338
	jne	@@12	;@0A33A
	mov	dh, al	;@0A33C
@@8:	xor	dh, 4	;@0A33E
	or	cl, dh	;@0A341
	call	IS_DISP8	;@0A343
	jb	@@6	;@0A346
	mov	ax, word ptr es:[OPND_BASE]	;@0A348
	cmp	ax, word ptr ds:[REGISTER_SYMBOLS+70]	; "BP"	;@0A34C
	jne	@@9	;@0A350
	test	byte ptr es:[OPND_FLAGS], 10h	;@0A352
	je	@@10	;@0A358
@@9:	mov	ax, word ptr es:[OPND_VALUE]	;@0A35A
	or	ax, word ptr es:[OPND_VALUE_HIGH]	;@0A35E
	je	@@11	;@0A363
@@10:	mov	al, cl	;@0A365
	or	al, 40h	;@0A367
	call	EMIT_BYTE	;@0A369
	mov	al, byte ptr es:[OPND_VALUE]	;@0A36C
	jmp	EMIT_BYTE	;@0A370
@@11:	mov	al, cl	;@0A373
	jmp	EMIT_BYTE	;@0A375
@@12:	jmp	@@3	;@0A378
@@13:	mov	al, byte ptr es:[OPND_FLAGS]	;@0A37B
	test	al, 40h	;@0A37F
	jne	@@15	;@0A381
	mov	al, 5	;@0A383
	or	al, cl	;@0A385
	call	EMIT_BYTE	;@0A387
@@14:	mov	dh, 4	;@0A38A
	call	NOTE_FIXUP	;@0A38C
	mov	ax, word ptr es:[OPND_VALUE]	;@0A38F
	mov	cx, word ptr es:[OPND_VALUE_HIGH]	;@0A393
	jmp	EMIT_DWORD	;@0A398
@@15:	test	al, 30h	;@0A39B
	jne	@@21	;@0A39D
	mov	ax, word ptr es:[OPND_BASE]	;@0A39F
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@0A3A3
	shr	ax, 1	;@0A3A7
	sub	ax, 8	;@0A3A9
	jb	@@12	;@0A3AC
	cmp	al, 8	;@0A3AE
	jae	@@12	;@0A3B0
	or	cl, al	;@0A3B2
	call	IS_SIGNED_BYTE	;@0A3B4
	jb	@@16	;@0A3B7
	mov	ax, word ptr es:[OPND_VALUE]	;@0A3B9
	or	ax, word ptr es:[OPND_VALUE_HIGH]	;@0A3BD
	je	@@17	;@0A3C2
	or	cl, 40h	;@0A3C4
	jmp	short @@17	;@0A3C7
@@16:	or	cl, 80h	;@0A3C9
@@17:	mov	al, cl	;@0A3CC
	and	al, 0C7h	;@0A3CE
	cmp	al, 5	;@0A3D0
	jne	@@18	;@0A3D2
	or	cl, 40h	;@0A3D4
@@18:	mov	al, cl	;@0A3D7
	call	EMIT_BYTE	;@0A3D9
	and	al, 7	;@0A3DC
	cmp	al, 4	;@0A3DE
	jne	@@19	;@0A3E0
	mov	al, 24h	;@0A3E2
	call	EMIT_BYTE	;@0A3E4
@@19:	test	cl, 40h	;@0A3E7
	jne	@@20	;@0A3EA
	test	cl, 80h	;@0A3EC
	jne	@@14	;@0A3EF
	ret	;@0A3F1
@@20:	mov	al, byte ptr es:[OPND_VALUE]	;@0A3F2
	jmp	EMIT_BYTE	;@0A3F6
@@21:	or	cl, 4	;@0A3F9
	mov	bx, word ptr es:[OPND_SCALE]	;@0A3FC
	xor	ch, ch	;@0A401
	cmp	bx, 1	;@0A403
	je	@@22	;@0A406
	mov	ch, 40h	;@0A408
	cmp	bx, 2	;@0A40A
	je	@@22	;@0A40D
	mov	ch, 80h	;@0A40F
	cmp	bx, 4	;@0A411
	je	@@22	;@0A414
	mov	ch, 0C0h	;@0A416
	cmp	bx, 8	;@0A418
	jne	@@23	;@0A41B
@@22:	test	al, 10h	;@0A41D
	jne	@@24	;@0A41F
	mov	ax, word ptr es:[OPND_BASE]	;@0A421
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@0A425
	shr	ax, 1	;@0A429
	sub	ax, 8	;@0A42B
	jb	@@23	;@0A42E
	cmp	al, 8	;@0A430
	jae	@@23	;@0A432
	cmp	al, 4	;@0A434
	je	@@23	;@0A436
	shl	al, 1	;@0A438
	shl	al, 1	;@0A43A
	shl	al, 1	;@0A43C
	or	al, 5	;@0A43E
	or	ch, al	;@0A440
	mov	al, cl	;@0A442
	call	EMIT_BYTE	;@0A444
	mov	al, ch	;@0A447
	call	EMIT_BYTE	;@0A449
	jmp	@@14	;@0A44C
@@23:	jmp	@@3	;@0A44F
@@24:	call	IS_SIGNED_BYTE	;@0A452
	jb	@@25	;@0A455
	mov	ax, word ptr es:[OPND_VALUE]	;@0A457
	or	ax, word ptr es:[OPND_VALUE_HIGH]	;@0A45B
	je	@@26	;@0A460
	or	cl, 40h	;@0A462
	jmp	short @@26	;@0A465
@@25:	or	cl, 80h	;@0A467
@@26:	mov	ax, word ptr es:[OPND_INDEX]	;@0A46A
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@0A46E
	shr	ax, 1	;@0A472
	sub	ax, 8	;@0A474
	jb	@@23	;@0A477
	cmp	al, 8	;@0A479
	jae	@@23	;@0A47B
	mov	dl, al	;@0A47D
	mov	ax, word ptr es:[OPND_BASE]	;@0A47F
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]	;@0A483
	shr	ax, 1	;@0A487
	sub	ax, 8	;@0A489
	jb	@@23	;@0A48C
	cmp	al, 8	;@0A48E
	jae	@@23	;@0A490
	test	byte ptr es:[OPND_FLAGS], 20h	;@0A492
	jne	@@27	;@0A498
	cmp	al, 4	;@0A49A
	jne	@@27	;@0A49C
	xchg	al, dl	;@0A49E
@@27:	or	ch, dl	;@0A4A0
	cmp	al, 4	;@0A4A2
	je	@@23	;@0A4A4
	shl	al, 1	;@0A4A6
	shl	al, 1	;@0A4A8
	shl	al, 1	;@0A4AA
	or	ch, al	;@0A4AC
	mov	ax, cx	;@0A4AE
	and	ax, 7C0h	;@0A4B0
	cmp	ax, 500h	;@0A4B3
	jne	@@28	;@0A4B6
	add	cl, 40h	;@0A4B8
@@28:	mov	al, cl	;@0A4BB
	call	EMIT_BYTE	;@0A4BD
	mov	al, ch	;@0A4C0
	call	EMIT_BYTE	;@0A4C2
	jmp	@@19	;@0A4C5
; SEGREG_REACHES_OPERAND: zero flag when a segment register whose ASSUME value is the operand
; record AX reaches the memory operand ES: the operand's segment word (OPND_FIELD_16) must equal
; the value; a value that is not relocatable reaches only an operand that is not an address
; (OPND_RELOC kind not 2 or 3); a relocatable value reaches an address whose frame's outermost
; segment is the assumed segment, or whose outermost segment's frame symbol is, or, in MASM mode
; with MODEL_AND_LANGUAGE bit 0, whose frame is the assumed segment's frame symbol; in the last
; two cases OPND_FRAME is set to the assumed segment. Used by OPERAND_SEGMENT. (formerly
; OVERRIDE_DEFAULT_SEGMENT).
SEGREG_REACHES_OPERAND:	mov	ds, ax	;@0A4C8
	mov	ax, word ptr es:[OPND_FIELD_16]	;@0A4CA
	cwd	;@0A4CE
	nop	;@0A4CF
	cmp	ax, word ptr ds:[OPND_VALUE]	;@0A4D0
	jne	@@4	;@0A4D4
	cmp	dx, word ptr ds:[OPND_VALUE_HIGH]	;@0A4D6
	jne	@@4	;@0A4DA
	cmp	dl, byte ptr ds:[OPND_VALUE_TOP]	;@0A4DC
	jne	@@4	;@0A4E0
	test	byte ptr ds:[OPND_FLAGS], 4	;@0A4E2
	je	@@5	;@0A4E7
	mov	al, byte ptr es:[OPND_RELOC]	;@0A4E9
	and	al, 7	;@0A4ED
	cmp	al, 3	;@0A4EF
	je	@@1	;@0A4F1
	cmp	al, 2	;@0A4F3
	jne	@@4	;@0A4F5
@@1:	mov	ax, word ptr es:[OPND_FRAME]	;@0A4F7
	push	es	;@0A4FB
	mov	es, ax	;@0A4FC
	call	OUTERMOST_SEGMENT	;@0A4FE
	pop	es	;@0A501
	cmp	ax, word ptr ds:[OPND_SEGMENT]	;@0A502
	je	@@4	;@0A506
	push	es	;@0A508
	mov	es, ax	;@0A509
	call	SEGMENT_FRAME_SYMBOL	;@0A50B
	pop	es	;@0A50E
	cmp	ax, word ptr ds:[OPND_SEGMENT]	;@0A50F
	je	@@2	;@0A513
	test	word ptr ss:[MODE_FLAGS], 1000h	;@0A515
	jne	@@4	;@0A51C
	test	byte ptr ss:[MODEL_AND_LANGUAGE], 1	;@0A51E
	je	@@3	;@0A524
	mov	ax, word ptr ds:[OPND_SEGMENT]	;@0A526
	push	es	;@0A529
	mov	es, ax	;@0A52A
	call	SEGMENT_FRAME_SYMBOL	;@0A52C
	pop	es	;@0A52F
	cmp	ax, word ptr es:[OPND_FRAME]	;@0A530
	jne	@@4	;@0A535
@@2:	mov	ax, word ptr ds:[OPND_SEGMENT]	;@0A537
	mov	word ptr es:[OPND_FRAME], ax	;@0A53A
	jmp	short @@4	;@0A53E
@@3:	xor	al, al	;@0A540
	dec	al	;@0A542
@@4:	push	ss	;@0A544
	pop	ds	;@0A545
	ret	;@0A546
@@5:	mov	al, byte ptr es:[OPND_RELOC]	;@0A547
	and	al, 7	;@0A54B
	cmp	al, 3	;@0A54D
	je	@@3	;@0A54F
	cmp	al, 2	;@0A551
	je	@@3	;@0A553
	xor	al, al	;@0A555
	jmp	@@4	;@0A557
; EMULATOR_FIXUP: the fixup to one of the emulator's names (FIWRQQ ..., the slot at DI) for /e.
EMULATOR_FIXUP:	mov	ax, word ptr [di+2Ah]	;@0A559
	and	ax, ax	;@0A55C
	jne	@@1	;@0A55E
	push	es	;@0A560
	push	cx	;@0A561
	push	si	;@0A562
	push	di	;@0A563
	mov	es, word ptr [di]	;@0A564
	call	SYMBOL_NAME	;@0A566
	call	far ptr ADDRESS_HANDLE	;@0A569
	xor	bp, bp	;@0A56E
	call	far ptr NEW_OBJ_EXTERN	;@0A570
	pop	di	;@0A575
	pop	si	;@0A576
	pop	cx	;@0A577
	pop	es	;@0A578
	mov	word ptr [di+2Ah], ax	;@0A579
@@1:	push	es	;@0A57C
	call	NOTE_EMULATOR_FIXUP	;@0A57D
	pop	es	;@0A580
	ret	;@0A581
; NOTE_FIXUP: a relocatable operand's fixup recorded for the bytes about to be emitted (DH of them).
NOTE_FIXUP:	test	byte ptr es:[OPND_FLAGS], 4	;@0A582
	jne	@@2	;@0A588
@@1:	ret	;@0A58A
@@2:	test	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0A58B
	jne	@@1	;@0A590
	mov	bx, word ptr es:[OPND_FRAME]	;@0A592
	mov	di, word ptr es:[OPND_SEGMENT]	;@0A597
	mov	al, byte ptr es:[OPND_RELOC]	;@0A59C
	test	word ptr ds:[OPTION_FLAGS], 800h	;@0A5A0
	jne	@@4	;@0A5A6
	and	al, 0EFh	;@0A5A8
@@3:	push	es	;@0A5AA
	call	NOTE_FIXUP_KIND	;@0A5AB
	pop	es	;@0A5AE
	ret	;@0A5AF
@@4:	cmp	al, 11h	;@0A5B0
	je	@@5	;@0A5B2
	cmp	al, 13h	;@0A5B4
	jne	@@3	;@0A5B6
@@5:	push	es	;@0A5B8
	mov	es, word ptr es:[OPND_STRUC]	;@0A5B9
	call	MARK_REFERENCED	;@0A5BE
	pop	es	;@0A5C1
	jmp	@@3	;@0A5C2
; SIZE_FROM_TYPE: the size code for the type AX (the table at 1CABh).
SIZE_FROM_TYPE:	test	ah, 80h	;@0A5C4
	jne	@@1	;@0A5C7
	cmp	ax, 0Bh	;@0A5C9
	jae	@@2	;@0A5CC
	mov	bx, ax	;@0A5CE
	mov	al, byte ptr [bx+SIZE_CODES_BY_TYPE]	;@0A5D0
	ret	;@0A5D4
@@1:	not	ax	;@0A5D5
	cmp	ax, 3	;@0A5D7
	jae	@@2	;@0A5DA
	mov	bx, ax	;@0A5DC
	mov	al, byte ptr [bx+SIZE_CODES_SPECIAL]	;@0A5DE
	ret	;@0A5E2
@@2:	mov	al, 0	;@0A5E3
	ret	;@0A5E5
; OPERAND_FRAME, OPERAND_FRAME_GROUP, OPERAND_FRAME_TYPE, OPERAND_FRAME_CHECK, OPERAND_NO_FRAME:
; whether a relocatable operand ES (OPND_FLAGS 4) keeps its fixup; no frame is chosen here. An
; operand with an undefined symbol loses it (OPERAND_NO_FRAME: OPND_FLAGS 4, OPND_RELOC,
; OPND_SEGMENT and OPND_FRAME cleared). A self-relative one (OPND_RELOC bit 3) is looked at
; further only when its segment is the current one and its frame is that segment, its outermost
; segment or that one's frame symbol; any other only when its frame is its own segment. Then
; (OPERAND_FRAME_CHECK), for OPND_RELOC kinds 1, 3, 5 and 6, when the reference is self-relative
; or the frame is not an address symbol (IS_ADDRESS_SYMBOL zero flag), an OPND_RELOC of 3 becomes
; 2 and any other loses its fixup; in all other cases the fixup is kept.
OPERAND_FRAME:	test	byte ptr es:[OPND_FLAGS], 4	;@0A5E6
	je	SIZE_FROM_TYPE_RET	;@0A5EC
	cmp	word ptr es:[OPND_SYMBOL], 0	;@0A5EE
	jne	OPERAND_NO_FRAME	;@0A5F4
	mov	bx, word ptr es:[OPND_FRAME]	;@0A5F6
	test	byte ptr es:[OPND_RELOC], 8	;@0A5FB
	je	OPERAND_FRAME_TYPE	;@0A601
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0A603
	cmp	ax, word ptr es:[OPND_SEGMENT]	;@0A606
	jne	SIZE_FROM_TYPE_RET	;@0A60B
	cmp	ax, bx	;@0A60D
OPERAND_FRAME_GROUP:	je	OPERAND_FRAME_CHECK	;@0A60F
	push	es	;@0A611
	mov	es, ax	;@0A612
	call	OUTERMOST_SEGMENT	;@0A614
	pop	es	;@0A617
	cmp	ax, bx	;@0A618
	je	OPERAND_FRAME_CHECK	;@0A61A
	push	es	;@0A61C
	mov	es, ax	;@0A61D
	call	SEGMENT_FRAME_SYMBOL	;@0A61F
	pop	es	;@0A622
	cmp	ax, bx	;@0A623
	je	OPERAND_FRAME_CHECK	;@0A625
; SIZE_FROM_TYPE_RET: return: a jump island placed after SIZE_FROM_TYPE.
SIZE_FROM_TYPE_RET:	ret	;@0A627
OPERAND_FRAME_TYPE:	cmp	bx, word ptr es:[OPND_SEGMENT]	;@0A628
	jne	SIZE_FROM_TYPE_RET_2	;@0A62D
OPERAND_FRAME_CHECK:	mov	al, byte ptr es:[OPND_RELOC]	;@0A62F
	and	al, 7	;@0A633
	cmp	al, 1	;@0A635
	je	@@1	;@0A637
	cmp	al, 5	;@0A639
	je	@@1	;@0A63B
	cmp	al, 6	;@0A63D
	je	@@1	;@0A63F
	cmp	al, 3	;@0A641
	jne	SIZE_FROM_TYPE_RET_2	;@0A643
@@1:	mov	ax, bx	;@0A645
	call	IS_ADDRESS_SYMBOL	;@0A647
	je	@@2	;@0A64A
	test	byte ptr es:[OPND_RELOC], 8	;@0A64C
	je	SIZE_FROM_TYPE_RET_2	;@0A652
@@2:	cmp	byte ptr es:[OPND_RELOC], 3	;@0A654
	jne	OPERAND_NO_FRAME	;@0A65A
	sub	byte ptr es:[OPND_RELOC], 1	;@0A65C
	ret	;@0A662
OPERAND_NO_FRAME:	and	byte ptr es:[OPND_FLAGS], 0FBh	;@0A663
	xor	ax, ax	;@0A669
	mov	byte ptr es:[OPND_RELOC], al	;@0A66B
	mov	word ptr es:[OPND_SEGMENT], ax	;@0A66F
	mov	word ptr es:[OPND_FRAME], ax	;@0A673
; SIZE_FROM_TYPE_RET_2: return: a jump island placed after SIZE_FROM_TYPE.
SIZE_FROM_TYPE_RET_2:	ret	;@0A677
; ERROR_CLEAR_REGISTERS: the operand ES's register parts dropped (OPND_FLAGS bits 70h, OPND_BASE
; and OPND_INDEX cleared, OPND_SCALE 1), then ERROR_REPORT of CX (CHECK_SEGMENT_QUANTITY gives
; "Illegal use of register"). (formerly ERROR_FRAME_CLEAR).
ERROR_CLEAR_REGISTERS:	and	byte ptr es:[OPND_FLAGS], 8Fh	;@0A678
	xor	ax, ax	;@0A67E
	mov	word ptr es:[OPND_BASE], ax	;@0A680
	mov	word ptr es:[OPND_INDEX], ax	;@0A684
	mov	word ptr es:[OPND_SCALE], 1	;@0A688
	jmp	ERROR_REPORT	;@0A68F
; ERROR_REPORT_CLEAR: clear the operand ES's address part (its memory flag, OPND_RELOC, OPND_FRAME,
; OPND_SEGMENT), then ERROR_REPORT.
ERROR_REPORT_CLEAR:	and	byte ptr es:[OPND_FLAGS], 0FBh	;@0A692
	xor	ax, ax	;@0A698
	mov	byte ptr es:[OPND_RELOC], al	;@0A69A
	mov	word ptr es:[OPND_FRAME], ax	;@0A69E
	mov	word ptr es:[OPND_SEGMENT], ax	;@0A6A2
	jmp	ERROR_REPORT	;@0A6A6
; CHECK_UNSIGNED_16, CHECK_SIGNED_16: "Value out of range" unless the value fits 16 bits (unsigned,
; or signed).
CHECK_UNSIGNED_16:	xor	ax, ax	;@0A6A9
	cmp	word ptr es:[OPND_VALUE_HIGH], ax	;@0A6AB
	jne	ERROR_OUT_OF_RANGE	;@0A6B0
	cmp	byte ptr es:[OPND_VALUE_TOP], al	;@0A6B2
	jne	ERROR_OUT_OF_RANGE	;@0A6B7
	ret	;@0A6B9
CHECK_SIGNED_16:	mov	al, byte ptr es:[OPND_VALUE+1]	;@0A6BA
	cbw	;@0A6BE
	cwd	;@0A6BF
	cmp	dx, word ptr es:[OPND_VALUE_HIGH]	;@0A6C0
	jne	ERROR_OUT_OF_RANGE	;@0A6C5
	xor	ah, byte ptr es:[OPND_VALUE_TOP]	;@0A6C7
	jne	ERROR_OUT_OF_RANGE	;@0A6CC
	ret	;@0A6CE
; CHECK_RANGE_32: a value's 33rd bit must match its sign: else "Value out of range".
CHECK_RANGE_32:	mov	al, byte ptr es:[OPND_VALUE_HIGH+1]	;@0A6CF
	cbw	;@0A6D3
	xor	ah, byte ptr es:[OPND_VALUE_TOP]	;@0A6D4
	jne	ERROR_OUT_OF_RANGE	;@0A6D9
	ret	;@0A6DB
; CHECK_OVERFLOW: a value that overflowed is cut back: OPND_VALUE_TOP becomes its own sign (00h or
; FFh) and, outside .386 and Ideal mode (MODE_FLAGS 1008h), OPND_VALUE_HIGH is set to that sign
; too; then "Arithmetic overflow" (802Ch) when that warning is on (WARNING_FLAGS 1000h).
CHECK_OVERFLOW:	mov	al, byte ptr es:[OPND_VALUE_TOP]	;@0A6DC
	cbw	;@0A6E0
	mov	byte ptr es:[OPND_VALUE_TOP], ah	;@0A6E1
	test	word ptr ds:[MODE_FLAGS], 1008h	;@0A6E6
	jne	@@1	;@0A6EC
	mov	al, ah	;@0A6EE
	cbw	;@0A6F0
	mov	word ptr es:[OPND_VALUE_HIGH], ax	;@0A6F1
@@1:	test	word ptr ds:[WARNING_FLAGS], 1000h	;@0A6F5
	je	@@2	;@0A6FB
	mov	cx, 802Ch	;@0A6FD
	jmp	ERROR_REPORT	;@0A700
@@2:	ret	;@0A703
; ERROR_OUT_OF_RANGE: "Value out of range" (the operand's value cleared).
ERROR_OUT_OF_RANGE:	mov	cx, 14h	;@0A704
; VALUE_ERROR: the operand ES's value cleared, then ERROR_REPORT of CX.
VALUE_ERROR:	xor	ax, ax	;@0A707
	mov	word ptr es:[OPND_VALUE], ax	;@0A709
	mov	word ptr es:[OPND_VALUE_HIGH], ax	;@0A70D
	mov	byte ptr es:[OPND_VALUE_TOP], al	;@0A711
	jmp	ERROR_REPORT	;@0A715
; CHECK_VALUE_SIGN: a value's upper part must be its sign: else CHECK_OVERFLOW.
CHECK_VALUE_SIGN:	mov	al, byte ptr es:[OPND_VALUE_TOP]	;@0A718
	and	al, al	;@0A71C
	je	@@1	;@0A71E
	cmp	al, 0FFh	;@0A720
	jne	CHECK_OVERFLOW	;@0A722
@@1:	test	word ptr ds:[MODE_FLAGS], 1008h	;@0A724
	jne	@@2	;@0A72A
	cbw	;@0A72C
	cmp	ax, word ptr es:[OPND_VALUE_HIGH]	;@0A72D
	jne	CHECK_OVERFLOW	;@0A732
@@2:	ret	;@0A734
	db	90h	; a NOP to an even address (inferred: EVEN in Borland's source; here EVEN gives the same byte but warns, the segment being byte-aligned)	;@0A735
; RESOLVE_OPERAND: an operand whose number is still text (OPND_FLAGS bit 0, OPND_NUMBER_NAME the
; kind 0Bh symbol named by the number) gets its value: NUMBER_VALUE_BUFFER (AH = OPND_FLAGS bit 1)
; converts the text into OPND_VALUE, OPND_VALUE_HIGH and OPND_VALUE_TOP, and OPND_NUMBER_NAME and
; the flag are cleared; any other operand is left as it is.
RESOLVE_OPERAND:	test	byte ptr es:[OPND_FLAGS], 1	;@0A736
	je	@@1	;@0A73C
	mov	ah, byte ptr es:[OPND_FLAGS]	;@0A73E
	and	ah, 2	;@0A743
	push	es	;@0A746
	mov	es, word ptr es:[OPND_NUMBER_NAME]	;@0A747
	call	SYMBOL_NAME	;@0A74C
	call	NUMBER_VALUE_BUFFER	;@0A74F
	pop	es	;@0A752
	mov	ax, word ptr [bx]	;@0A753
	mov	word ptr es:[OPND_VALUE], ax	;@0A755
	mov	al, byte ptr [bx+4]	;@0A759
	mov	byte ptr es:[OPND_VALUE_TOP], al	;@0A75C
	mov	ax, word ptr [bx+2]	;@0A760
	mov	word ptr es:[OPND_VALUE_HIGH], ax	;@0A763
	mov	word ptr es:[OPND_NUMBER_NAME], 0	;@0A767
	and	byte ptr es:[OPND_FLAGS], 0FEh	;@0A76E
@@1:	ret	;@0A774
	db	0	; a 0 to an even address: TLINK's fill before a word-aligned segment piece, so likely a boundary of Borland's modules (inferred)	;@0A775
; TRY_EXPRESSION: parse a MASM expression on trial (TRIAL_PARSE_ACTIVE set, SP saved in
; TRIAL_PARSE_SP, so an error gives the parse up with carry instead of being reported); it must
; give an operand that RESOLVE_REGISTER_OPERAND accepts and leave no token on the line. Success:
; AL 0 with zero flag, CHECK_UNDEFINED_OPERAND done. Failure: SI restored, LINE_STATUS_FLAGS bit 0
; cleared, AL FFh with zero flag clear.
TRY_EXPRESSION:	mov	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0FFh	;@0A776
	push	si	;@0A77B
	call	@@2	;@0A77C
	jb	@@1	;@0A77F
	jne	@@1	;@0A781
	call	near ptr RESOLVE_REGISTER_OPERAND	;@0A783
	jb	@@1	;@0A786
	jne	@@1	;@0A788
	call	NEXT_TOKEN	;@0A78A
	je	@@1	;@0A78D
	mov	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0	;@0A78F
	call	near ptr CHECK_UNDEFINED_OPERAND	;@0A794
	xor	al, al	;@0A797
	pop	dx	;@0A799
	ret	;@0A79A
@@1:	and	byte ptr ds:[LINE_STATUS_FLAGS], 0FEh	;@0A79B
	pop	si	;@0A7A0
	xor	al, al	;@0A7A1
	mov	byte ptr ds:[TRIAL_PARSE_ACTIVE], al	;@0A7A3
	dec	al	;@0A7A6
	ret	;@0A7A8
@@2:	mov	word ptr ds:[TRIAL_PARSE_SP], sp	;@0A7A9
	jmp	PARSE_EXPR_MASM	;@0A7AD
; PARSE_OPERAND_2: PARSE_OPERAND that only turns a type-only operand into a value at the end
; (OPERAND_RESOLVE_2).
PARSE_OPERAND_2:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0A7B0
	jne	PARSE_EXPR_IDEAL	;@0A7B6
	call	PARSE_EXPR_MASM	;@0A7B8
	jne	PARSE_OPERAND_RET	;@0A7BB
	jmp	OPERAND_RESOLVE_2	;@0A7BD
; PARSE_OPERAND, PARSE_OPERAND_2: an instruction's or directive's operand: an expression (by
; Ideal's or MASM's rules, PARSE_EXPR_IDEAL or PARSE_EXPR_MASM), then made an operand.
PARSE_OPERAND:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0A7C0
	jne	PARSE_EXPR_IDEAL	;@0A7C6
	call	PARSE_EXPR_MASM	;@0A7C8
	jne	PARSE_OPERAND_RET	;@0A7CB
	jmp	OPERAND_RESOLVE	;@0A7CD
; PARSE_OPERAND_RET: return: a jump island placed after PARSE_OPERAND.
PARSE_OPERAND_RET:	ret	;@0A7D0
; PARSE_EXPR_IDEAL, PARSE_EXPR_MASM: an expression, by the grammar of the mode.
PARSE_EXPR_IDEAL:	call	NEXT_TOKEN	;@0A7D1
	jne	@@9	;@0A7D4
	and	ah, ah	;@0A7D6
	je	@@3	;@0A7D8
	add	si, 2	;@0A7DA
	push	ax	;@0A7DD
	push	dx	;@0A7DE
	call	NEXT_TOKEN	;@0A7DF
	jne	@@1	;@0A7E2
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0A7E4
	je	@@1	;@0A7E8
	cmp	ax, word ptr ds:[KW_RBRACKET]	; "]"	;@0A7EA
	je	@@1	;@0A7EE
	cmp	ax, word ptr ds:[KW_RPAREN]	; ")"	;@0A7F0
	jne	@@2	;@0A7F4
@@1:	sub	si, 2	;@0A7F6
	pop	dx	;@0A7F9
	pop	ax	;@0A7FA
	jmp	EXPR_TERM	;@0A7FB
@@2:	sub	si, 2	;@0A7FE
	pop	dx	;@0A801
	pop	ax	;@0A802
@@3:	test	word ptr ds:[MODE_FLAGS], 8	;@0A803
	je	@@4	;@0A809
	cmp	ax, word ptr ds:[KW_SMALL]	; "SMALL"	;@0A80B
	je	@@5	;@0A80F
	cmp	ax, word ptr ds:[KW_LARGE]	; "LARGE"	;@0A811
	je	@@7	;@0A815
@@4:	call	EXPR_TYPE_PREFIX	;@0A817
	je	@@10	;@0A81A
	jmp	EXPR_DOT_CHAIN	;@0A81C
@@5:	add	si, 2	;@0A81F
	call	PARSE_EXPR_IDEAL	;@0A822
	je	@@6	;@0A825
	call	ERROR_NEED_EXPRESSION	;@0A827
@@6:	jmp	OPERAND_SMALL	;@0A82A
@@7:	add	si, 2	;@0A82D
	call	PARSE_EXPR_IDEAL	;@0A830
	je	@@8	;@0A833
	call	ERROR_NEED_EXPRESSION	;@0A835
@@8:	jmp	OPERAND_LARGE	;@0A838
@@9:	ret	;@0A83B
@@10:	call	NEXT_TOKEN	;@0A83C
	jne	@@11	;@0A83F
	cmp	ax, word ptr ds:[KW_PTR]	; "PTR"	;@0A841
	jne	@@13	;@0A845
	add	si, 2	;@0A847
@@11:	push	es	;@0A84A
	call	PARSE_EXPR_IDEAL	;@0A84B
	pop	ax	;@0A84E
	je	@@12	;@0A84F
	call	ERROR_NEED_POINTER_EXPR	;@0A851
@@12:	jmp	OPERAND_PTR_MEMORY	;@0A854
@@13:	cmp	ax, word ptr ds:[KW_HIGH]	; "HIGH"	;@0A857
	jne	@@15	;@0A85B
	add	si, 2	;@0A85D
	push	es	;@0A860
	call	PARSE_EXPR_IDEAL	;@0A861
	pop	ax	;@0A864
	je	@@14	;@0A865
	call	ERROR_NEED_POINTER_EXPR	;@0A867
@@14:	jmp	OPERAND_TYPE_HIGH	;@0A86A
@@15:	cmp	ax, word ptr ds:[KW_LOW]	; "LOW"	;@0A86D
	jne	@@11	;@0A871
	add	si, 2	;@0A873
	push	es	;@0A876
	call	PARSE_EXPR_IDEAL	;@0A877
	pop	ax	;@0A87A
	je	@@16	;@0A87B
	call	ERROR_NEED_POINTER_EXPR	;@0A87D
@@16:	jmp	OPERAND_TYPE_LOW	;@0A880
; PARSE_ST: a coprocessor stack operand: ST or ST(i).
PARSE_ST:	call	NEXT_TOKEN	;@0A883
	jne	@@1	;@0A886
	cmp	ax, word ptr ds:[KW_ST]	; "ST"	;@0A888
	jne	@@1	;@0A88C
	add	si, 2	;@0A88E
	call	PARSE_OPERAND_2	;@0A891
	jne	@@2	;@0A894
@@1:	ret	;@0A896
@@2:	call	NEW_OPERAND	;@0A897
	xor	al, al	;@0A89A
	ret	;@0A89C
; TYPE_OR_NAME: the next token as a type: a type prefix (EXPR_TYPE_PREFIX: a type keyword, a
; record or a structure name), or else any other name made an operand that refers to it as an
; undefined symbol (OPERAND_UNDEFINED_TYPE: OPND_SYMBOL set, LINE_STATUS_FLAGS bit 0 set unless
; PASS_FLAGS 0Bh); AL FFh with zero flag clear when the token is no name (NOT_A_NAME); zero flag
; clear (AL not set) when there is no token.
TYPE_OR_NAME:	call	NEXT_TOKEN	;@0A89D
	jne	PARSE_ST_RET	;@0A8A0
	call	EXPR_TYPE_PREFIX	;@0A8A2
	jne	@@1	;@0A8A5
	ret	;@0A8A7
@@1:	call	NOT_A_NAME	;@0A8A8
	je	@@2	;@0A8AB
	add	si, 2	;@0A8AD
	jmp	OPERAND_UNDEFINED_TYPE	;@0A8B0
@@2:	xor	al, al	;@0A8B3
	dec	al	;@0A8B5
; PARSE_ST_RET: return: a jump island placed after PARSE_ST.
PARSE_ST_RET:	ret	;@0A8B7
; TYPE_PREFIX_TOKEN: EXPR_TYPE_PREFIX on the next token.
TYPE_PREFIX_TOKEN:	call	NEXT_TOKEN	;@0A8B8
	jne	PARSE_ST_RET	;@0A8BB
; EXPR_TYPE_PREFIX: a type before an operand: a type keyword (BYTE, WORD, ... the 14 keywords at
; 5846h, handlers in the table at 1F4Ah), in Ideal mode TYPE followed by an expression, or a
; record name (OPERAND_SIZED_TYPE) or structure name (OPERAND_STRUC_TYPE); zero flag clear when
; the token is none of these.
EXPR_TYPE_PREFIX:	push	ss	;@0A8BD
	pop	es	;@0A8BE
	mov	di, KW_PTR+2	;@0A8BF
	mov	cx, 0Eh	;@0A8C2
	repne scasw	;@0A8C5
	jne	@@1	;@0A8C7
	add	si, 2	;@0A8C9
	mov	bx, 0Dh	;@0A8CC
	sub	bx, cx	;@0A8CF
	shl	bx, 1	;@0A8D1
	jmp	word ptr [bx+TYPE_PREFIX_HANDLERS]	;@0A8D3
@@1:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0A8D7
	je	@@3	;@0A8DD
	cmp	ax, word ptr ds:[KW_TYPE]	; "TYPE"	;@0A8DF
	jne	@@3	;@0A8E3
	add	si, 2	;@0A8E5
	call	PARSE_EXPR_IDEAL	;@0A8E8
	je	@@2	;@0A8EB
	call	ERROR_NEED_POINTER_EXPR	;@0A8ED
@@2:	xor	al, al	;@0A8F0
	ret	;@0A8F2
@@3:	and	dh, dh	;@0A8F3
	je	@@5	;@0A8F5
	mov	ax, dx	;@0A8F7
	call	IS_RECORD_OR_STRUC	;@0A8F9
	jne	@@6	;@0A8FC
	add	si, 2	;@0A8FE
	call	IS_RECORD	;@0A901
	je	@@4	;@0A904
	jmp	OPERAND_STRUC_TYPE	;@0A906
@@4:	jmp	OPERAND_SIZED_TYPE	;@0A909
@@5:	xor	al, al	;@0A90C
	dec	al	;@0A90E
@@6:	ret	;@0A910
; EXPR_DOT_CHAIN: Ideal mode's expression below the type prefixes: an expression from
; EXPR_OR_LEVEL down, with any SYMTYPE in front (EVAL_SYMTYPE) and any "segment:"
; override (TRIAL_FAIL_OR_COLON), followed by any ".member" names (OPERAND_DOT_MEMBER; "Need
; structure member name" when no name follows the dot).
EXPR_DOT_CHAIN:	call	NEXT_TOKEN	;@0A911
	jne	@@4	;@0A914
	call	@@6	;@0A916
	jne	@@4	;@0A919
@@1:	call	NEXT_TOKEN	;@0A91B
	jne	@@3	;@0A91E
	cmp	ax, word ptr ds:[KW_DOT]	; "."	;@0A920
	jne	@@3	;@0A924
	add	si, 2	;@0A926
	call	NEXT_TOKEN	;@0A929
	jne	@@2	;@0A92C
	mov	ax, dx	;@0A92E
	call	NOT_A_NAME	;@0A930
	je	@@2	;@0A933
	add	si, 2	;@0A935
	call	OPERAND_DOT_MEMBER	;@0A938
	jmp	@@1	;@0A93B
@@2:	mov	cx, 0Ch	;@0A93D
	call	ERROR_REPORT	;@0A940
@@3:	xor	al, al	;@0A943
@@4:	ret	;@0A945
@@5:	call	NEXT_TOKEN	;@0A946
	jne	@@9	;@0A949
@@6:	call	@@11	;@0A94B
	jne	@@9	;@0A94E
	call	NEXT_TOKEN	;@0A950
	jne	@@8	;@0A953
	cmp	ax, word ptr ds:[KW_COLON]	; ":"	;@0A955
	jne	@@8	;@0A959
	add	si, 2	;@0A95B
	push	es	;@0A95E
	call	@@5	;@0A95F
	pop	ax	;@0A962
	je	@@7	;@0A963
	call	ERROR_NEED_POINTER_EXPR	;@0A965
@@7:	jmp	TRIAL_FAIL_OR_COLON	;@0A968
@@8:	xor	al, al	;@0A96B
@@9:	ret	;@0A96D
@@10:	call	NEXT_TOKEN	;@0A96E
	jne	@@13	;@0A971
@@11:	cmp	ax, word ptr ds:[KW_SYMTYPE]	; "SYMTYPE"	;@0A973
	jne	EXPR_OR_LEVEL	;@0A977
	add	si, 2	;@0A979
	call	@@10	;@0A97C
	je	@@12	;@0A97F
	call	ERROR_NEED_EXPRESSION	;@0A981
@@12:	jmp	EVAL_SYMTYPE	;@0A984
@@13:	ret	;@0A987
; EXPR_OR_LEVEL: an expression at the lowest precedence, for both modes: terms joined by OR and
; XOR (EXPR_OR, EXPR_XOR); its local labels parse the levels below it: terms joined by AND
; (EXPR_AND), a NOT prefix (EXPR_NOT), and an EXPR_ADD_LOOP expression with any relational
; operators (EXPR_RELATIONAL).
EXPR_OR_LEVEL:	call	@@8	;@0A988
	jne	@@6	;@0A98B
@@1:	call	NEXT_TOKEN	;@0A98D
	jne	@@5	;@0A990
	cmp	ax, word ptr ds:[KW_OR]	; "OR"	;@0A992
	jne	@@3	;@0A996
	add	si, 2	;@0A998
	push	es	;@0A99B
	call	@@7	;@0A99C
	pop	ax	;@0A99F
	je	@@2	;@0A9A0
	call	ERROR_NEED_EXPRESSION	;@0A9A2
@@2:	call	EXPR_OR	;@0A9A5
	jmp	@@1	;@0A9A8
@@3:	cmp	ax, word ptr ds:[KW_XOR]	; "XOR"	;@0A9AA
	jne	@@5	;@0A9AE
	add	si, 2	;@0A9B0
	push	es	;@0A9B3
	call	@@7	;@0A9B4
	pop	ax	;@0A9B7
	je	@@4	;@0A9B8
	call	ERROR_NEED_EXPRESSION	;@0A9BA
@@4:	call	EXPR_XOR	;@0A9BD
	jmp	@@1	;@0A9C0
@@5:	xor	al, al	;@0A9C2
@@6:	ret	;@0A9C4
@@7:	call	NEXT_TOKEN	;@0A9C5
	jne	@@12	;@0A9C8
@@8:	call	@@14	;@0A9CA
	jne	@@12	;@0A9CD
@@9:	call	NEXT_TOKEN	;@0A9CF
	jne	@@11	;@0A9D2
	cmp	ax, word ptr ds:[KW_AND]	; "AND"	;@0A9D4
	jne	@@11	;@0A9D8
	add	si, 2	;@0A9DA
	push	es	;@0A9DD
	call	@@13	;@0A9DE
	pop	ax	;@0A9E1
	je	@@10	;@0A9E2
	call	ERROR_NEED_EXPRESSION	;@0A9E4
@@10:	call	EXPR_AND	;@0A9E7
	jmp	@@9	;@0A9EA
@@11:	xor	al, al	;@0A9EC
@@12:	ret	;@0A9EE
@@13:	call	NEXT_TOKEN	;@0A9EF
	jne	@@16	;@0A9F2
@@14:	cmp	ax, word ptr ds:[KW_NOT]	; "NOT"	;@0A9F4
	jne	@@17	;@0A9F8
	add	si, 2	;@0A9FA
	call	@@13	;@0A9FD
	je	@@15	;@0AA00
	call	ERROR_NEED_EXPRESSION	;@0AA02
@@15:	jmp	EXPR_NOT	;@0AA05
@@16:	ret	;@0AA08
@@17:	call	EXPR_ADD_LOOP	;@0AA09
	jne	EXPR_RELATIONAL_RET	;@0AA0C
; EXPR_RELATIONAL, EXPR_RELATIONAL_OP: a relational operator (EQ ... GE) and its right operand,
; by the table at 1F3Eh.
EXPR_RELATIONAL:	call	NEXT_TOKEN	;@0AA0E
	jne	@@1	;@0AA11
	mov	bx, es	;@0AA13
	push	ss	;@0AA15
	pop	es	;@0AA16
	mov	di, KW_NOT+2	;@0AA17
	mov	cx, 6	;@0AA1A
	repne scasw	;@0AA1D
	mov	es, bx	;@0AA1F
	je	EXPR_RELATIONAL_OP	;@0AA21
@@1:	xor	al, al	;@0AA23
; EXPR_RELATIONAL_RET: return: a jump island placed after EXPR_RELATIONAL.
EXPR_RELATIONAL_RET:	ret	;@0AA25
EXPR_RELATIONAL_OP:	add	si, 2	;@0AA26
	mov	bx, 5	;@0AA29
	sub	bx, cx	;@0AA2C
	shl	bx, 1	;@0AA2E
	jmp	word ptr [bx+RELATIONAL_OP_HANDLERS]	;@0AA30
; OP_EQ: the relational operator EQ.
OP_EQ:	push	es	;@0AA34
	call	EXPR_ADD_LEVEL	;@0AA35
	pop	ax	;@0AA38
	je	@@1	;@0AA39
	call	ERROR_NEED_EXPRESSION	;@0AA3B
@@1:	call	EXPR_EQ	;@0AA3E
	jmp	EXPR_RELATIONAL	;@0AA41
; OP_NE: the relational operator NE.
OP_NE:	push	es	;@0AA43
	call	EXPR_ADD_LEVEL	;@0AA44
	pop	ax	;@0AA47
	je	@@1	;@0AA48
	call	ERROR_NEED_EXPRESSION	;@0AA4A
@@1:	call	EXPR_NE	;@0AA4D
	jmp	EXPR_RELATIONAL	;@0AA50
; OP_LT: the relational operator LT.
OP_LT:	push	es	;@0AA52
	call	EXPR_ADD_LEVEL	;@0AA53
	pop	ax	;@0AA56
	je	@@1	;@0AA57
	call	ERROR_NEED_EXPRESSION	;@0AA59
@@1:	call	EXPR_LT	;@0AA5C
	jmp	EXPR_RELATIONAL	;@0AA5F
; OP_LE: the relational operator LE.
OP_LE:	push	es	;@0AA61
	call	EXPR_ADD_LEVEL	;@0AA62
	pop	ax	;@0AA65
	je	@@1	;@0AA66
	call	ERROR_NEED_EXPRESSION	;@0AA68
@@1:	call	EXPR_LE	;@0AA6B
	jmp	EXPR_RELATIONAL	;@0AA6E
; OP_GT: the relational operator GT.
OP_GT:	push	es	;@0AA70
	call	EXPR_ADD_LEVEL	;@0AA71
	pop	ax	;@0AA74
	je	@@1	;@0AA75
	call	ERROR_NEED_EXPRESSION	;@0AA77
@@1:	call	EXPR_GT	;@0AA7A
	jmp	EXPR_RELATIONAL	;@0AA7D
; OP_GE: the relational operator GE.
OP_GE:	push	es	;@0AA7F
	call	EXPR_ADD_LEVEL	;@0AA80
	pop	ax	;@0AA83
	je	@@1	;@0AA84
	call	ERROR_NEED_EXPRESSION	;@0AA86
@@1:	call	EXPR_GE	;@0AA89
	jmp	EXPR_RELATIONAL	;@0AA8C
; EXPR_ADD_LEVEL: terms joined by + and -.
EXPR_ADD_LEVEL:	call	NEXT_TOKEN	;@0AA8E
	jne	EXPR_ADD_LOOP_RET	;@0AA91
; EXPR_ADD_LOOP: terms at the multiplication level joined by + and - (EXPR_ADD, EXPR_SUB), from the
; current token.
EXPR_ADD_LOOP:	call	EXPR_MUL_TERM	;@0AA93
	jne	EXPR_ADD_LOOP_RET	;@0AA96
@@1:	call	NEXT_TOKEN	;@0AA98
	jne	@@5	;@0AA9B
	cmp	ax, word ptr ds:[KW_PLUS]	; "+"	;@0AA9D
	jne	@@3	;@0AAA1
	add	si, 2	;@0AAA3
	push	es	;@0AAA6
	call	EXPR_MUL_NEXT	;@0AAA7
	pop	ax	;@0AAAA
	je	@@2	;@0AAAB
	call	ERROR_NEED_EXPRESSION	;@0AAAD
@@2:	call	EXPR_ADD	;@0AAB0
	jmp	@@1	;@0AAB3
@@3:	cmp	ax, word ptr ds:[KW_MINUS]	; "-"	;@0AAB5
	jne	@@5	;@0AAB9
	add	si, 2	;@0AABB
	push	es	;@0AABE
	call	EXPR_MUL_NEXT	;@0AABF
	pop	ax	;@0AAC2
	je	@@4	;@0AAC3
	call	ERROR_NEED_EXPRESSION	;@0AAC5
@@4:	call	EXPR_SUB	;@0AAC8
	jmp	@@1	;@0AACB
@@5:	xor	al, al	;@0AACD
; EXPR_ADD_LOOP_RET: return: a jump island placed after EXPR_ADD_LOOP.
EXPR_ADD_LOOP_RET:	ret	;@0AACF
; EXPR_MUL_NEXT, EXPR_MUL_TERM: EXPR_ADD_LOOP's next operand: a token, then a term at the
; multiplication level.
EXPR_MUL_NEXT:	call	NEXT_TOKEN	;@0AAD0
	jne	EXPR_MUL_LEVEL_RET	;@0AAD3
EXPR_MUL_TERM:	call	EXPR_UNARY_2	;@0AAD5
	jne	OP_DIV_RET	;@0AAD8
; EXPR_MUL_LEVEL, EXPR_MUL_OP: terms joined by *, /, MOD, SHL and SHR (the table at 1F34h).
EXPR_MUL_LEVEL:	call	NEXT_TOKEN	;@0AADA
	jne	@@1	;@0AADD
	mov	bx, es	;@0AADF
	push	ss	;@0AAE1
	pop	es	;@0AAE2
	mov	di, KW_MINUS+2	;@0AAE3
	mov	cx, 5	;@0AAE6
	repne scasw	;@0AAE9
	mov	es, bx	;@0AAEB
	je	EXPR_MUL_OP	;@0AAED
@@1:	xor	al, al	;@0AAEF
; EXPR_MUL_LEVEL_RET: return: a jump island placed after EXPR_MUL_LEVEL.
EXPR_MUL_LEVEL_RET:	ret	;@0AAF1
EXPR_MUL_OP:	add	si, 2	;@0AAF2
	mov	bx, 4	;@0AAF5
	sub	bx, cx	;@0AAF8
	shl	bx, 1	;@0AAFA
	jmp	word ptr [bx+MUL_OP_HANDLERS]	;@0AAFC
; OP_MUL: the operator *.
OP_MUL:	push	es	;@0AB00
	call	EXPR_UNARY	;@0AB01
	pop	ax	;@0AB04
	je	@@1	;@0AB05
	call	ERROR_NEED_EXPRESSION	;@0AB07
@@1:	call	EXPR_MUL	;@0AB0A
	jmp	EXPR_MUL_LEVEL	;@0AB0D
; OP_DIV: the operator /.
OP_DIV:	push	es	;@0AB0F
	call	EXPR_UNARY	;@0AB10
	pop	ax	;@0AB13
	je	@@1	;@0AB14
	call	ERROR_NEED_EXPRESSION	;@0AB16
@@1:	call	EXPR_DIV	;@0AB19
	jmp	EXPR_MUL_LEVEL	;@0AB1C
; OP_DIV_RET: return: a jump island placed after OP_DIV.
OP_DIV_RET:	ret	;@0AB1E
; OP_MOD: the operator MOD.
OP_MOD:	push	es	;@0AB1F
	call	EXPR_UNARY	;@0AB20
	pop	ax	;@0AB23
	je	@@1	;@0AB24
	call	ERROR_NEED_EXPRESSION	;@0AB26
@@1:	call	EXPR_MOD	;@0AB29
	jmp	EXPR_MUL_LEVEL	;@0AB2C
; OP_SHR: the operator SHR.
OP_SHR:	push	es	;@0AB2E
	call	EXPR_UNARY	;@0AB2F
	pop	ax	;@0AB32
	je	@@1	;@0AB33
	call	ERROR_NEED_EXPRESSION	;@0AB35
@@1:	call	EXPR_SHR	;@0AB38
	jmp	EXPR_MUL_LEVEL	;@0AB3B
; OP_SHL: the operator SHL.
OP_SHL:	push	es	;@0AB3D
	call	EXPR_UNARY	;@0AB3E
	pop	ax	;@0AB41
	je	@@1	;@0AB42
	call	ERROR_NEED_EXPRESSION	;@0AB44
@@1:	call	EXPR_SHL	;@0AB47
	jmp	EXPR_MUL_LEVEL	;@0AB4A
; EXPR_UNARY, EXPR_UNARY_2: a term at the unary level: in Ideal mode one with any leading + and -
; signs (EXPR_SIGNED, EXPR_UNARY_PLUS), in MASM mode one with the unary operators TYPE, HIGH, LOW,
; OFFSET, SEG and THIS (EXPR_UNARY_OPS, EXPR_UNARY_OPS_2); EXPR_UNARY reads the next token first,
; EXPR_UNARY_2 starts from the token in AX.
EXPR_UNARY:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0AB4C
	jne	EXPR_SIGNED	;@0AB52
	jmp	EXPR_UNARY_OPS	;@0AB54
EXPR_UNARY_2:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0AB57
	jne	EXPR_UNARY_PLUS	;@0AB5D
	jmp	EXPR_UNARY_OPS_2	;@0AB5F
; EXPR_SIGNED, EXPR_UNARY_PLUS, EXPR_UNARY_MINUS: a term with any leading unary + and - signs (-
; through NEGATE_OPERAND; "Need expression" when nothing follows a sign); EXPR_UNARY_PLUS and
; EXPR_UNARY_MINUS start with the token already in AX. After the signs, in Ideal mode (MODE_FLAGS
; bit 1000h) HIGH and LOW (HIGH_BODY, LOW_BODY), the keyword operators OFFSET, SEG, THIS, "[",
; "(", LENGTH, SIZE, MASK and WIDTH (EXPR_TERM_OP), else EXPR_TERM; in MASM mode
; EXPR_MEMBER_CHAIN. NZ when there is no term.
EXPR_SIGNED:	call	NEXT_TOKEN	;@0AB62
	jne	EXPR_UNARY_2_RET	;@0AB65
EXPR_UNARY_PLUS:	cmp	ax, word ptr ds:[KW_PLUS]	; "+"	;@0AB67
	jne	EXPR_UNARY_MINUS	;@0AB6B
	add	si, 2	;@0AB6D
	call	EXPR_SIGNED	;@0AB70
	je	EXPR_UNARY_2_RET	;@0AB73
	jmp	ERROR_NEED_EXPRESSION	;@0AB75
; EXPR_UNARY_2_RET: return: a jump island placed after EXPR_UNARY_2.
EXPR_UNARY_2_RET:	ret	;@0AB78
EXPR_UNARY_MINUS:	cmp	ax, word ptr ds:[KW_MINUS]	; "-"	;@0AB79
	jne	@@2	;@0AB7D
	add	si, 2	;@0AB7F
	call	EXPR_SIGNED	;@0AB82
	je	@@1	;@0AB85
	call	ERROR_NEED_EXPRESSION	;@0AB87
@@1:	jmp	NEGATE_OPERAND	;@0AB8A
@@2:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0AB8D
	jne	@@4	;@0AB93
	jmp	EXPR_MEMBER_CHAIN	;@0AB95
@@3:	call	NEXT_TOKEN	;@0AB98
	jne	@@8	;@0AB9B
@@4:	cmp	ax, word ptr ds:[KW_HIGH]	; "HIGH"	;@0AB9D
	jne	@@6	;@0ABA1
	add	si, 2	;@0ABA3
	call	@@3	;@0ABA6
	je	@@5	;@0ABA9
	call	ERROR_NEED_EXPRESSION	;@0ABAB
@@5:	jmp	HIGH_BODY	;@0ABAE
@@6:	cmp	ax, word ptr ds:[KW_LOW]	; "LOW"	;@0ABB1
	jne	@@9	;@0ABB5
	add	si, 2	;@0ABB7
	call	@@3	;@0ABBA
	je	@@7	;@0ABBD
	call	ERROR_NEED_EXPRESSION	;@0ABBF
@@7:	jmp	LOW_BODY	;@0ABC2
@@8:	ret	;@0ABC5
@@9:	push	ss	;@0ABC6
	pop	es	;@0ABC7
	mov	di, KW_OFFSET	;@0ABC8
	mov	cx, 9	;@0ABCB
	repne scasw	;@0ABCE
	je	EXPR_TERM_OP	;@0ABD0
; EXPR_TERM: a term's symbol: $, NOTHING, or a symbol's value.
EXPR_TERM:	and	ah, ah	;@0ABD2
	je	@@3	;@0ABD4
	add	si, 2	;@0ABD6
	cmp	ax, word ptr ds:[KW_DOLLAR]	; "$"	;@0ABD9
	je	@@1	;@0ABDD
	cmp	ax, word ptr ds:[KW_NOTHING]	; "NOTHING"	;@0ABDF
	je	@@2	;@0ABE3
	jmp	TERM_SYMBOL	;@0ABE5
@@1:	jmp	TERM_DOLLAR	;@0ABE8
@@2:	jmp	NEW_OPERAND	;@0ABEB
@@3:	xor	al, al	;@0ABEE
	dec	al	;@0ABF0
	ret	;@0ABF2
; EXPR_TERM_OP: a term's keyword operator (the table at 1F22h).
EXPR_TERM_OP:	add	si, 2	;@0ABF3
	mov	bx, 8	;@0ABF6
	sub	bx, cx	;@0ABF9
	shl	bx, 1	;@0ABFB
	jmp	word ptr [bx+TERM_OP_HANDLERS]	;@0ABFD
; TERM_OFFSET, TERM_SEG, TERM_THIS, TERM_LENGTH, TERM_SIZE, TERM_MASK, TERM_WIDTH: a term's
; operator (the table at 1F22h, by the keywords at 5894h): its operand parsed, then its value.
TERM_OFFSET:	call	PARSE_EXPR_IDEAL	;@0AC01
	je	@@1	;@0AC04
	call	ERROR_NEED_POINTER_EXPR	;@0AC06
@@1:	jmp	EVAL_OFFSET	;@0AC09
TERM_SEG:	call	PARSE_EXPR_IDEAL	;@0AC0C
	je	@@1	;@0AC0F
	call	ERROR_NEED_POINTER_EXPR	;@0AC11
@@1:	jmp	EVAL_SEG	;@0AC14
TERM_SIZE:	call	NEXT_TOKEN	;@0AC17
	jne	TERM_RETRY_SYMBOL	;@0AC1A
	mov	ax, dx	;@0AC1C
	call	NOT_A_NAME	;@0AC1E
	je	TERM_RETRY_SYMBOL	;@0AC21
	add	si, 2	;@0AC23
	jmp	EVAL_SIZE	;@0AC26
TERM_LENGTH:	call	NEXT_TOKEN	;@0AC29
	jne	TERM_RETRY_SYMBOL	;@0AC2C
	mov	ax, dx	;@0AC2E
	call	NOT_A_NAME	;@0AC30
	je	TERM_RETRY_SYMBOL	;@0AC33
	add	si, 2	;@0AC35
	jmp	EVAL_LENGTH	;@0AC38
; TERM_RETRY_SYMBOL, TERM_RETRY_SYMBOL_2: back up a token and take it as a plain symbol term.
TERM_RETRY_SYMBOL:	sub	si, 2	;@0AC3B
	call	NEXT_TOKEN	;@0AC3E
	add	si, 2	;@0AC41
	jmp	TERM_SYMBOL	;@0AC44
TERM_MASK:	call	NEXT_TOKEN	;@0AC47
	jne	TERM_RETRY_SYMBOL	;@0AC4A
	mov	ax, dx	;@0AC4C
	call	NOT_A_NAME	;@0AC4E
	je	TERM_RETRY_SYMBOL	;@0AC51
	add	si, 2	;@0AC53
	jmp	EVAL_MASK	;@0AC56
TERM_WIDTH:	call	NEXT_TOKEN	;@0AC59
	jne	TERM_RETRY_SYMBOL	;@0AC5C
	mov	ax, dx	;@0AC5E
	call	NOT_A_NAME	;@0AC60
	je	TERM_RETRY_SYMBOL	;@0AC63
	add	si, 2	;@0AC65
	jmp	EVAL_WIDTH	;@0AC68
TERM_THIS:	call	TYPE_PREFIX_TOKEN	;@0AC6B
	je	@@1	;@0AC6E
	mov	cx, 7	;@0AC70
	call	PARSE_ERROR	;@0AC73
	call	NEW_MEMORY_OPERAND	;@0AC76
@@1:	jmp	TERM_LOCATION	;@0AC79
; TERM_BRACKET: the term "[...]".
TERM_BRACKET:	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]	;@0AC7C
	jb	IDEAL_EXPR_TOO_COMPLEX	;@0AC80
	call	PARSE_EXPR_IDEAL	;@0AC82
	je	@@1	;@0AC85
	call	ERROR_NEED_POINTER_EXPR	;@0AC87
@@1:	call	NEXT_TOKEN	;@0AC8A
	jne	@@2	;@0AC8D
	cmp	ax, word ptr ds:[KW_RBRACKET]	; "]"	;@0AC8F
	jne	@@2	;@0AC93
	add	si, 2	;@0AC95
	jmp	short @@3	;@0AC98
@@2:	call	ERROR_NEED_BRACKET	;@0AC9A
@@3:	jmp	CONVERT_TO_MEMORY	;@0AC9D
; TERM_PAREN: the term "(...)".
TERM_PAREN	label	near
	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]	;@0ACA0
	jb	IDEAL_EXPR_TOO_COMPLEX	;@0ACA4
	call	PARSE_EXPR_IDEAL	;@0ACA6
	je	@@4	;@0ACA9
	call	ERROR_NEED_EXPRESSION	;@0ACAB
@@4:	call	NEXT_TOKEN	;@0ACAE
	jne	@@5	;@0ACB1
	cmp	ax, word ptr ds:[KW_RPAREN]	; ")"	;@0ACB3
	jne	@@5	;@0ACB7
	add	si, 2	;@0ACB9
	jmp	short @@6	;@0ACBC
@@5:	call	ERROR_NEED_PAREN	;@0ACBE
@@6:	xor	al, al	;@0ACC1
	ret	;@0ACC3
; IDEAL_EXPR_TOO_COMPLEX: "Expression too complex" (error 75h), when the Ideal expression parser
; would run past EXPR_STACK_LIMIT.
IDEAL_EXPR_TOO_COMPLEX:	mov	cx, 4075h	;@0ACC4
	jmp	ERROR_REPORT	;@0ACC7
; PARSE_EXPR_MASM: a MASM-mode expression: a lone name before "," "]" ")" is a term; SHORT, .TYPE
; and (under .386)
; SMALL and LARGE handled; else EXPR_OR_LEVEL.
PARSE_EXPR_MASM:	call	NEXT_TOKEN	;@0ACCA
	jne	@@5	;@0ACCD
	and	ah, ah	;@0ACCF
	je	@@3	;@0ACD1
	add	si, 2	;@0ACD3
	push	ax	;@0ACD6
	push	dx	;@0ACD7
	call	NEXT_TOKEN	;@0ACD8
	jne	@@1	;@0ACDB
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0ACDD
	je	@@1	;@0ACE1
	cmp	ax, word ptr ds:[KW_RBRACKET]	; "]"	;@0ACE3
	je	@@1	;@0ACE7
	cmp	ax, word ptr ds:[KW_RPAREN]	; ")"	;@0ACE9
	jne	@@2	;@0ACED
@@1:	sub	si, 2	;@0ACEF
	pop	dx	;@0ACF2
	pop	ax	;@0ACF3
	jmp	EXPR_TERM	;@0ACF4
@@2:	sub	si, 2	;@0ACF7
	pop	dx	;@0ACFA
	pop	ax	;@0ACFB
@@3:	cmp	ax, word ptr ds:[KW_SHORT]	; "SHORT"	;@0ACFC
	je	@@6	;@0AD00
	cmp	ax, word ptr ds:[KW_DOT_TYPE]	; ".TYPE"	;@0AD02
	je	@@8	;@0AD06
	test	word ptr ds:[MODE_FLAGS], 8	;@0AD08
	je	@@4	;@0AD0E
	cmp	ax, word ptr ds:[KW_SMALL]	; "SMALL"	;@0AD10
	je	@@10	;@0AD14
	cmp	ax, word ptr ds:[KW_LARGE]	; "LARGE"	;@0AD16
	je	@@12	;@0AD1A
@@4:	jmp	EXPR_OR_LEVEL	;@0AD1C
@@5:	ret	;@0AD1F
@@6:	add	si, 2	;@0AD20
	call	PARSE_EXPR_MASM	;@0AD23
	je	@@7	;@0AD26
	call	ERROR_NEED_EXPRESSION	;@0AD28
@@7:	jmp	OPERAND_MAKE_TYPE	;@0AD2B
@@8:	add	si, 2	;@0AD2E
	mov	al, byte ptr ds:[ERRORS_HELD_OFF]	;@0AD31
	push	ax	;@0AD34
	mov	byte ptr ds:[ERRORS_HELD_OFF], 0FFh	;@0AD35
	call	PARSE_EXPR_MASM	;@0AD3A
	pop	ax	;@0AD3D
	mov	byte ptr ds:[ERRORS_HELD_OFF], 0	;@0AD3E
	je	@@9	;@0AD43
	call	ERROR_NEED_EXPRESSION	;@0AD45
@@9:	jmp	EVAL_DOT_TYPE	;@0AD48
@@10:	add	si, 2	;@0AD4B
	call	PARSE_EXPR_MASM	;@0AD4E
	je	@@11	;@0AD51
	call	ERROR_NEED_EXPRESSION	;@0AD53
@@11:	jmp	OPERAND_SMALL	;@0AD56
@@12:	add	si, 2	;@0AD59
	call	PARSE_EXPR_MASM	;@0AD5C
	je	@@13	;@0AD5F
	call	ERROR_NEED_EXPRESSION	;@0AD61
@@13:	jmp	OPERAND_LARGE	;@0AD64
; EXPR_UNARY_OPS, EXPR_UNARY_OPS_2: MASM mode's unary level: the unary operators TYPE, HIGH, LOW,
; OFFSET, SEG and THIS (the keywords at 588Eh, the handlers in the table at 1F16h,
; UNARY_OP_DISPATCH); otherwise a term with its ":" overrides (EXPR_COLON_CHAIN), and when PTR
; follows it, "type PTR expression" (PTR_OPERAND). EXPR_UNARY_OPS_2 starts with the token already
; in AX. NZ when there is no term.
EXPR_UNARY_OPS:	call	NEXT_TOKEN	;@0AD67
	jne	EXPR_UNARY_OPS_2_RET	;@0AD6A
EXPR_UNARY_OPS_2:	push	ss	;@0AD6C
	pop	es	;@0AD6D
	mov	di, KW_TYPE	;@0AD6E
	mov	cx, 6	;@0AD71
	repne scasw	;@0AD74
	je	UNARY_OP_DISPATCH	;@0AD76
	call	EXPR_COLON_CHAIN	;@0AD78
	jne	EXPR_UNARY_OPS_2_RET	;@0AD7B
	call	NEXT_TOKEN	;@0AD7D
	jne	@@1	;@0AD80
	cmp	ax, word ptr ds:[KW_PTR]	; "PTR"	;@0AD82
	je	PTR_OPERAND	;@0AD86
@@1:	xor	al, al	;@0AD88
; EXPR_UNARY_OPS_2_RET: return: a jump island placed after EXPR_UNARY_OPS_2.
EXPR_UNARY_OPS_2_RET:	ret	;@0AD8A
; UNARY_OP_DISPATCH: a unary operator (CX its place in the list) through the table at 1F16h.
UNARY_OP_DISPATCH:	add	si, 2	;@0AD8B
	mov	bx, 5	;@0AD8E
	sub	bx, cx	;@0AD91
	shl	bx, 1	;@0AD93
	jmp	word ptr [bx+UNARY_OP_HANDLERS]	;@0AD95
; PTR_OPERAND: MASM's "type PTR expression", reached from EXPR_UNARY_OPS_2 when PTR follows the
; left term: PTR stepped over, the right operand parsed (UNARY_OPERAND; "Need expression" when
; missing), then OPERAND_PTR_MASM gives it the left operand's size (formerly SHORT_OPERAND).
PTR_OPERAND:	add	si, 2	;@0AD99
	push	es	;@0AD9C
	call	UNARY_OPERAND	;@0AD9D
	pop	ax	;@0ADA0
	je	@@1	;@0ADA1
	call	ERROR_NEED_EXPRESSION	;@0ADA3
@@1:	jmp	OPERAND_PTR_MASM	;@0ADA6
; UNARY_HIGH: HIGH's operand parsed ("Need expression" when missing), then HIGH_OPERAND.
UNARY_HIGH:	call	UNARY_OPERAND	;@0ADA9
	je	@@1	;@0ADAC
	call	ERROR_NEED_EXPRESSION	;@0ADAE
@@1:	jmp	HIGH_OPERAND	;@0ADB1
; UNARY_LOW: LOW's operand parsed ("Need expression" when missing), then LOW_OPERAND.
UNARY_LOW:	call	UNARY_OPERAND	;@0ADB4
	je	@@1	;@0ADB7
	call	ERROR_NEED_EXPRESSION	;@0ADB9
@@1:	jmp	LOW_OPERAND	;@0ADBC
; UNARY_OFFSET: OFFSET's operand parsed ("Need expression" when missing), then OFFSET_OPERAND.
UNARY_OFFSET:	call	UNARY_OPERAND	;@0ADBF
	je	@@1	;@0ADC2
	call	ERROR_NEED_EXPRESSION	;@0ADC4
@@1:	jmp	OFFSET_OPERAND	;@0ADC7
; UNARY_SEG: SEG's operand parsed ("Need expression" when missing), then SEG_OPERAND.
UNARY_SEG:	call	UNARY_OPERAND	;@0ADCA
	je	@@1	;@0ADCD
	call	ERROR_NEED_EXPRESSION	;@0ADCF
@@1:	jmp	SEG_OPERAND	;@0ADD2
; UNARY_THIS: THIS's operand parsed ("Need expression" when missing), then THIS_TYPE.
UNARY_THIS:	call	UNARY_OPERAND	;@0ADD5
	je	@@1	;@0ADD8
	call	ERROR_NEED_EXPRESSION	;@0ADDA
@@1:	jmp	THIS_TYPE	;@0ADDD
; UNARY_TYPE, UNARY_HIGH, UNARY_LOW, UNARY_OFFSET, UNARY_SEG, UNARY_THIS: each unary operator's
; operand parsed, then its value.
UNARY_TYPE:	call	UNARY_OPERAND	;@0ADE0
	je	@@1	;@0ADE3
	call	ERROR_NEED_EXPRESSION	;@0ADE5
@@1:	jmp	EVAL_TYPE	;@0ADE8
; UNARY_OPERAND: an operand in MASM mode: a unary operator's operand (UNARY_TYPE .. UNARY_THIS),
; the right side of PTR (PTR_OPERAND) and a member after "." (EXPR_MEMBER_CHAIN): a name followed
; by ",", "]" or ")" is a plain term (EXPR_TERM); anything else goes through EXPR_UNARY_OPS_2, so
; unary operators nest. NZ when there is no token.
UNARY_OPERAND:	call	NEXT_TOKEN	;@0ADEB
	jne	@@4	;@0ADEE
	and	ah, ah	;@0ADF0
	je	@@3	;@0ADF2
	add	si, 2	;@0ADF4
	push	ax	;@0ADF7
	push	dx	;@0ADF8
	call	NEXT_TOKEN	;@0ADF9
	jne	@@1	;@0ADFC
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0ADFE
	je	@@1	;@0AE02
	cmp	ax, word ptr ds:[KW_RBRACKET]	; "]"	;@0AE04
	je	@@1	;@0AE08
	cmp	ax, word ptr ds:[KW_RPAREN]	; ")"	;@0AE0A
	jne	@@2	;@0AE0E
@@1:	sub	si, 2	;@0AE10
	pop	dx	;@0AE13
	pop	ax	;@0AE14
	jmp	EXPR_TERM	;@0AE15
@@2:	sub	si, 2	;@0AE18
	pop	dx	;@0AE1B
	pop	ax	;@0AE1C
@@3:	jmp	EXPR_UNARY_OPS_2	;@0AE1D
@@4:	ret	;@0AE20
; EXPR_COLON_CHAIN: a term and any "segment:" overrides after it.
EXPR_COLON_CHAIN:	call	EXPR_UNARY_PLUS	;@0AE21
	jne	@@5	;@0AE24
@@1:	call	NEXT_TOKEN	;@0AE26
	jne	@@2	;@0AE29
	cmp	ax, word ptr ds:[KW_COLON]	; ":"	;@0AE2B
	je	@@3	;@0AE2F
@@2:	xor	al, al	;@0AE31
	ret	;@0AE33
@@3:	add	si, 2	;@0AE34
	push	es	;@0AE37
	call	EXPR_SIGNED	;@0AE38
	pop	ax	;@0AE3B
	je	@@4	;@0AE3C
	call	ERROR_NEED_EXPRESSION	;@0AE3E
@@4:	call	TRIAL_FAIL_OR_COLON	;@0AE41
	jmp	@@1	;@0AE44
@@5:	ret	;@0AE46
; EXPR_MEMBER_CHAIN: a term and any "." members or "[...]" indexes after it.
EXPR_MEMBER_CHAIN:	call	@@8	;@0AE47
	jne	@@7	;@0AE4A
@@1:	call	NEXT_TOKEN	;@0AE4C
	jne	@@2	;@0AE4F
	cmp	ax, word ptr ds:[KW_DOT]	; "."	;@0AE51
	je	@@5	;@0AE55
	cmp	ax, word ptr ds:[KW_LBRACKET]	; "["	;@0AE57
	je	@@3	;@0AE5B
	cmp	ax, word ptr ds:[KW_LPAREN]	; "("	;@0AE5D
	je	@@3	;@0AE61
@@2:	xor	al, al	;@0AE63
	ret	;@0AE65
@@3:	push	es	;@0AE66
	call	@@8	;@0AE67
	pop	ax	;@0AE6A
	je	@@4	;@0AE6B
	mov	es, ax	;@0AE6D
	jmp	@@2	;@0AE6F
@@4:	call	EXPR_ADD	;@0AE71
	jmp	@@1	;@0AE74
@@5:	add	si, 2	;@0AE76
	push	es	;@0AE79
	call	UNARY_OPERAND	;@0AE7A
	pop	ax	;@0AE7D
	je	@@6	;@0AE7E
	call	ERROR_NEED_EXPRESSION	;@0AE80
@@6:	call	EXPR_ADD	;@0AE83
	jmp	OPERAND_MEMBER_ACCESS	;@0AE86
@@7:	ret	;@0AE89
@@8:	push	ss	;@0AE8A
	pop	es	;@0AE8B
	mov	di, KW_LBRACKET	;@0AE8C
	mov	cx, 6	;@0AE8F
	repne scasw	;@0AE92
	je	@@9	;@0AE94
	jmp	EXPR_TERM	;@0AE96
@@9:	add	si, 2	;@0AE99
	mov	bx, 5	;@0AE9C
	sub	bx, cx	;@0AE9F
	shl	bx, 1	;@0AEA1
	jmp	word ptr [bx+MEMBER_CHAIN_HANDLERS]	;@0AEA3
; OP_BRACKET: MASM's "[...]", as a term or after one (MEMBER_CHAIN_HANDLERS, from
; EXPR_MEMBER_CHAIN, which adds it to the term before it with EXPR_ADD): the expression up to "]"
; (PARSE_EXPR_MASM; "Need expression", "Need right square bracket"; "Expression too complex" past
; EXPR_STACK_LIMIT), then OPERAND_MARK_BRACKETED.
OP_BRACKET:	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]	;@0AEA7
	jb	MASM_EXPR_TOO_COMPLEX	;@0AEAB
	call	PARSE_EXPR_MASM	;@0AEAD
	je	@@1	;@0AEB0
	call	ERROR_NEED_EXPRESSION	;@0AEB2
@@1:	call	NEXT_TOKEN	;@0AEB5
	jne	@@2	;@0AEB8
	cmp	ax, word ptr ds:[KW_RBRACKET]	;@0AEBA
	jne	@@2	;@0AEBE
	add	si, 2	;@0AEC0
	jmp	short @@3	;@0AEC3
@@2:	call	ERROR_NEED_BRACKET	;@0AEC5
@@3:	jmp	OPERAND_MARK_BRACKETED	;@0AEC8
; MASM_EXPR_TOO_COMPLEX: "Expression too complex" (error 75h), when the MASM expression parser
; would run past EXPR_STACK_LIMIT.
MASM_EXPR_TOO_COMPLEX:	mov	cx, 4075h	;@0AECB
	jmp	ERROR_REPORT	;@0AECE
; OP_PAREN: MASM's "(...)", as a term or after one (as OP_BRACKET): the expression up to ")"
; (PARSE_EXPR_MASM; "Need expression", "Need right parenthesis"; "Expression too complex" past
; EXPR_STACK_LIMIT); zero flag.
OP_PAREN	label	near
	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]	;@0AED1
	jb	MASM_EXPR_TOO_COMPLEX	;@0AED5
	call	PARSE_EXPR_MASM	;@0AED7
	je	@@1	;@0AEDA
	call	ERROR_NEED_EXPRESSION	;@0AEDC
@@1:	call	NEXT_TOKEN	;@0AEDF
	jne	@@2	;@0AEE2
	cmp	ax, word ptr ds:[KW_RPAREN]	;@0AEE4
	jne	@@2	;@0AEE8
	add	si, 2	;@0AEEA
	jmp	short @@3	;@0AEED
@@2:	call	ERROR_NEED_PAREN	;@0AEEF
@@3:	xor	al, al	;@0AEF2
	ret	;@0AEF4
; OP_LENGTH: the operator LENGTH.
OP_LENGTH:	call	NEXT_TOKEN	;@0AEF5
	jne	TERM_RETRY_SYMBOL_2	;@0AEF8
	mov	ax, dx	;@0AEFA
	call	NOT_A_NAME	;@0AEFC
	je	TERM_RETRY_SYMBOL_2	;@0AEFF
	add	si, 2	;@0AF01
	jmp	EVAL_LENGTH	;@0AF04
; TERM_RETRY_SYMBOL_2: back up a token and take it as a plain symbol term (for LENGTH, WIDTH, SIZE,
; MASK without a name).
TERM_RETRY_SYMBOL_2:	sub	si, 2	;@0AF07
	call	NEXT_TOKEN	;@0AF0A
	add	si, 2	;@0AF0D
	jmp	TERM_SYMBOL	;@0AF10
; OP_WIDTH: the operator WIDTH.
OP_WIDTH:	call	NEXT_TOKEN	;@0AF13
	jne	TERM_RETRY_SYMBOL_2	;@0AF16
	mov	ax, dx	;@0AF18
	call	NOT_A_NAME	;@0AF1A
	je	TERM_RETRY_SYMBOL_2	;@0AF1D
	add	si, 2	;@0AF1F
	jmp	EVAL_WIDTH	;@0AF22
; OP_SIZE: the operator SIZE.
OP_SIZE:	call	NEXT_TOKEN	;@0AF25
	jne	TERM_RETRY_SYMBOL_2	;@0AF28
	mov	ax, dx	;@0AF2A
	call	NOT_A_NAME	;@0AF2C
	je	TERM_RETRY_SYMBOL_2	;@0AF2F
	add	si, 2	;@0AF31
	jmp	EVAL_SIZE	;@0AF34
; OP_MASK: the operator MASK.
OP_MASK:	call	NEXT_TOKEN	;@0AF37
	jne	TERM_RETRY_SYMBOL_2	;@0AF3A
	mov	ax, dx	;@0AF3C
	call	NOT_A_NAME	;@0AF3E
	je	TERM_RETRY_SYMBOL_2	;@0AF41
	add	si, 2	;@0AF43
	jmp	EVAL_MASK	;@0AF46
; ERROR_NEED_EXPRESSION, ERROR_NEED_POINTER_EXPR: "Need expression" or "Need pointer expression",
; and an empty operand in its place.
ERROR_NEED_EXPRESSION:	mov	cx, 2	;@0AF49
	call	PARSE_ERROR	;@0AF4C
	push	ax	;@0AF4F
	call	NEW_OPERAND	;@0AF50
	pop	ax	;@0AF53
	ret	;@0AF54
ERROR_NEED_POINTER_EXPR:	mov	cx, 3	;@0AF55
	call	PARSE_ERROR	;@0AF58
	push	ax	;@0AF5B
	call	NEW_MEMORY_OPERAND	;@0AF5C
	pop	ax	;@0AF5F
	ret	;@0AF60
; ERROR_NEED_BRACKET, ERROR_NEED_PAREN: "Need right square bracket", "Need right parenthesis"
; (quietly failing an expression parsed on trial).
ERROR_NEED_BRACKET:	mov	cx, 1	;@0AF61
	jmp	short PARSE_ERROR	;@0AF64
ERROR_NEED_PAREN:	mov	cx, 0	;@0AF66
; PARSE_ERROR: the expression error CX: reported, or (in a trial parse, [38D9h]) the parse given up
; back to its start.
PARSE_ERROR:	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0	;@0AF69
	jne	@@1	;@0AF6E
	jmp	ERROR_REPORT	;@0AF70
@@1:	and	byte ptr ds:[LINE_STATUS_FLAGS], 0FEh	;@0AF73
	stc	;@0AF78
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]	;@0AF79
	ret	;@0AF7D
; RECORD_INIT_VALUE: a record's initial value "<...>": its fields' values packed together.
RECORD_INIT_VALUE:	mov	es, ax	;@0AF7E
	call	NEXT_TOKEN	;@0AF80
	jne	@@1	;@0AF83
	cmp	ax, word ptr ds:[SYM_LT]	; "<"	;@0AF85
	je	@@2	;@0AF89
@@1:	ret	;@0AF8B
@@2:	add	si, 2	;@0AF8C
	push	word ptr ds:[INIT_TOKEN_POS]	;@0AF8F
	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0AF93
	mov	si, offset INIT_NEXT_FIELD	;@0AF97
	call	RECORD_DEFAULT_VALUE	;@0AF9A
	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0AF9D
	pop	word ptr ds:[INIT_TOKEN_POS]	;@0AFA1
	push	ax	;@0AFA5
	push	dx	;@0AFA6
	call	NEXT_TOKEN	;@0AFA7
	jne	@@4	;@0AFAA
	cmp	ax, word ptr ds:[SYM_GT]	; ">"	;@0AFAC
	jne	@@5	;@0AFB0
	add	si, 2	;@0AFB2
	xor	al, al	;@0AFB5
@@3:	pop	dx	;@0AFB7
	pop	ax	;@0AFB8
	ret	;@0AFB9
@@4:	mov	cx, 9	;@0AFBA
	jmp	short @@6	;@0AFBD
@@5:	mov	cx, 52h	;@0AFBF
@@6:	call	ERROR_REPORT	;@0AFC2
	xor	al, al	;@0AFC5
	jmp	@@3	;@0AFC7
; STRUC_OR_RECORD_DATA: a data definition whose directive is the structure or record name AX,
; without a name (DX zero), like DIR_DB.
STRUC_OR_RECORD_DATA	label	near
	xor	dx, dx	;@0AFC9
; NAMED_STRUC_OR_RECORD_DATA: the same with the name DX, like NAMED_DB: a record (IS_RECORD) by
; its type code and debug type (RECORD_TYPE_INFO's BL and BP), a structure as size code 0Ah
; (error 49h for the structure being defined), each with its value handlers, then DEFINE_DATA.
NAMED_STRUC_OR_RECORD_DATA	label	near
	mov	word ptr ds:[DATA_TYPE_SYMBOL], ax	;@0AFCB
	mov	word ptr ds:[INIT_STRUC_TYPE], ax	;@0AFCE
	push	ax	;@0AFD1
	call	DIRECTIVE_START	;@0AFD2
	pop	bx	;@0AFD5
	jne	@@8	;@0AFD6
	call	XREF_NOTE_USE	;@0AFD8
	mov	ax, bx	;@0AFDB
	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], offset NEXT_TOKEN	;@0AFDD
	call	IS_RECORD	;@0AFE3
	je	@@9	;@0AFE6
	cmp	ax, word ptr ds:[CURRENT_STRUCTURE]	;@0AFE8
	jne	@@7	;@0AFEC
	and	ax, ax	;@0AFEE
	je	@@7	;@0AFF0
	mov	cx, 49h	;@0AFF2
	jmp	ERROR_REPORT	;@0AFF5
@@7:	mov	word ptr ds:[DATA_VALUE_HANDLER], offset STRUC_VALUE_ITEM	;@0AFF8
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset STRUC_RESERVE_ITEM	;@0AFFE
	mov	word ptr ds:[DATA_DEBUG_TYPE_INDEX], 0	;@0B004
	mov	al, 0Ah	;@0B00A
	jmp	DEFINE_DATA	;@0B00C
@@8:	jmp	SKIP_REST_OF_LINE	;@0B00F
@@9:	mov	word ptr ds:[DATA_TYPE_SYMBOL], 0	;@0B012
	mov	es, ax	;@0B018
	push	dx	;@0B01A
	call	RECORD_TYPE_INFO	;@0B01B
	pop	dx	;@0B01E
	mov	word ptr ds:[DATA_DEBUG_TYPE_INDEX], bp	;@0B01F
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset RECORD_VALUE_ITEM	;@0B023
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset DATA_RESERVE_ITEM	;@0B029
	mov	al, bl	;@0B02F
	and	al, 0Fh	;@0B031
	jmp	short DEFINE_DATA	;@0B033
; DIR_DB: the DB directive.
DIR_DB:	xor	dx, dx	;@0B035
; NAMED_DB: name DB.
NAMED_DB:	mov	al, 1	;@0B037
	jmp	short DATA_DIRECTIVE	;@0B039
; DIR_DW: the DW directive.
DIR_DW:	xor	dx, dx	;@0B03B
; NAMED_DW: name DW.
NAMED_DW:	mov	al, 2	;@0B03D
	jmp	short DATA_DIRECTIVE	;@0B03F
; DIR_DD: the DD directive.
DIR_DD:	xor	dx, dx	;@0B041
; NAMED_DD: name DD.
NAMED_DD:	mov	al, 3	;@0B043
	jmp	short DEFINE_DATA_REAL	;@0B045
; DIR_DQ: the DQ directive.
DIR_DQ:	xor	dx, dx	;@0B047
; NAMED_DQ: name DQ.
NAMED_DQ:	mov	al, 4	;@0B049
	jmp	short DEFINE_DATA_REAL	;@0B04B
; DIR_DP: the DP and DF directives.
DIR_DP:	xor	dx, dx	;@0B04D
; NAMED_DP: name DP and name DF.
NAMED_DP:	mov	al, 5	;@0B04F
	jmp	short DATA_DIRECTIVE	;@0B051
; DIR_DT: the DT directive.
DIR_DT:	xor	dx, dx	;@0B053
; NAMED_DT: name DT.
NAMED_DT:	mov	al, 6	;@0B055
	jmp	short DEFINE_DATA_REAL	;@0B057
; DATA_DIRECTIVE: the common start of DB, DW and DP/DF (AL 1, 2, 5; DD, DQ and DT go through
; DEFINE_DATA_REAL): plain data (DATA_TYPE_SYMBOL and DATA_DEBUG_TYPE_INDEX 0), the item handlers
; set (first token NEXT_TOKEN, value DATA_VALUE_ITEM, "?" DATA_RESERVE_ITEM), then DEFINE_DATA.
DATA_DIRECTIVE:	xor	cx, cx	;@0B059
	mov	word ptr ds:[DATA_TYPE_SYMBOL], cx	;@0B05B
	mov	word ptr ds:[DATA_DEBUG_TYPE_INDEX], cx	;@0B05F
	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], offset NEXT_TOKEN	;@0B063
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset DATA_VALUE_ITEM	;@0B069
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset DATA_RESERVE_ITEM	;@0B06F
	jmp	short DEFINE_DATA	;@0B075
; DEFINE_DATA_REAL: the common start of DD, DQ and DT (AL 3, 4, 6), whose values may be real
; numbers: as DATA_DIRECTIVE, but the first token of each item comes from the handler REAL_FIRST_TOKEN
; (NEXT_TOKEN in Ideal mode, else NEXT_TOKEN_4, the lexer with LEXER_FLAGS 4), and in MASM mode
; without a name the statement is first tokenized again (RESTART_STATEMENT); then DEFINE_DATA.
DEFINE_DATA_REAL:	xor	cx, cx	;@0B077
	mov	word ptr ds:[DATA_TYPE_SYMBOL], cx	;@0B079
	mov	word ptr ds:[DATA_DEBUG_TYPE_INDEX], cx	;@0B07D
	and	dx, dx	;@0B081
	jne	@@1	;@0B083
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0B085
	jne	@@1	;@0B08B
	push	ax	;@0B08D
	call	RESTART_STATEMENT	;@0B08E
	pop	ax	;@0B091
@@1:	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], offset REAL_FIRST_TOKEN	;@0B092
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset DATA_VALUE_ITEM	;@0B098
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset DATA_RESERVE_ITEM	;@0B09E
; DEFINE_DATA: a data definition, DB to DT or a structure or record (AL the size code, 0Ah for a
; structure; kept with 20h in DATA_TYPE_CODE; DX the name symbol or 0; the item handlers already
; set): outside a structure the name (CHECK_LABEL_NAME) is given the current location
; (DEFINE_HERE), the items are parsed (DEFINE_DATA_ITEMS), the name's type set
; (SET_SYMBOL_SIZE_LENGTH) and the data's debug type noted (DATA_ITEM_DEBUG_TYPE,
; NOTE_LABEL_DEFINED); without a valid name only the items. Inside a structure the name is added
; as a member (ADD_STRUC_MEMBER; DEFINE_STRUC_MEMBER in MASM mode) and the items are held in a DUP
; block of count 1 (NOTE_DUP_START, NOTE_DUP_END), then END_DATA_STRUCTURE, the local symbol
; record (NOTE_DATA_DEBUG) and "Illegal forward reference" (2Dh) when the line had a forward
; reference (LINE_STATUS_FLAGS bit 0).
DEFINE_DATA:	or	byte ptr ds:[LINE_STATUS_FLAGS], 8	;@0B0A4
	or	al, 20h	;@0B0A9
	mov	byte ptr ds:[DATA_TYPE_CODE], al	;@0B0AB
	and	dx, dx	;@0B0AE
	je	@@1	;@0B0B0
	call	NAME_SYMBOL	;@0B0B2
@@1:	mov	word ptr ds:[DATA_NAME_SYMBOL], dx	;@0B0B5
	call	DIRECTIVE_START	;@0B0B9
	jne	@@4	;@0B0BC
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0B0BE
	jne	@@5	;@0B0C3
	cmp	word ptr ds:[DATA_NAME_SYMBOL], 0	;@0B0C5
	je	@@3	;@0B0CA
	mov	es, word ptr ds:[DATA_NAME_SYMBOL]	;@0B0CC
	mov	ax, word ptr ds:[DATA_TYPE_SYMBOL]	;@0B0D0
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]	;@0B0D3
	call	CHECK_LABEL_NAME	;@0B0D7
	jne	@@2	;@0B0DA
	call	DEFINE_HERE	;@0B0DC
	push	word ptr ds:[LOCATION_COUNTER]	;@0B0DF
	push	word ptr ds:[LOCATION_COUNTER+2]	;@0B0E3
	call	@@8	;@0B0E7
	call	DATA_ITEM_DEBUG_TYPE	;@0B0EA
	mov	es, word ptr ds:[DATA_NAME_SYMBOL]	;@0B0ED
	pop	dx	;@0B0F1
	pop	ax	;@0B0F2
	call	NOTE_LABEL_DEFINED	;@0B0F3
	jmp	END_OF_STATEMENT	;@0B0F6
@@2:	mov	word ptr ds:[DATA_NAME_SYMBOL], 0	;@0B0F9
@@3:	call	@@8	;@0B0FF
	jmp	END_OF_STATEMENT	;@0B102
@@4:	jmp	SKIP_REST_OF_LINE	;@0B105
@@5:	cmp	word ptr ds:[DATA_NAME_SYMBOL], 0	;@0B108
	je	@@6	;@0B10D
	mov	es, word ptr ds:[CURRENT_STRUCTURE]	;@0B10F
	mov	dx, word ptr ds:[DATA_TYPE_SYMBOL]	;@0B113
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]	;@0B117
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]	;@0B11A
	call	ADD_STRUC_MEMBER	;@0B11E
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0B121
	jne	@@6	;@0B127
	mov	es, word ptr ds:[DATA_NAME_SYMBOL]	;@0B129
	call	CHECK_STRUC_MEMBER_NAME	;@0B12D
	jne	@@6	;@0B130
	call	XREF_DEF_IF_LISTING	;@0B132
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]	;@0B135
	mov	cx, word ptr ds:[DATA_TYPE_SYMBOL]	;@0B139
	call	DEFINE_STRUC_MEMBER	;@0B13D
@@6:	push	word ptr ds:[LOCATION_COUNTER]	;@0B140
	push	word ptr ds:[LOCATION_COUNTER+2]	;@0B144
	mov	ax, 1	;@0B148
	xor	cx, cx	;@0B14B
	call	NOTE_DUP_START	;@0B14D
	call	@@8	;@0B150
	call	NOTE_DUP_END	;@0B153
	call	END_DATA_STRUCTURE	;@0B156
	call	DATA_ITEM_DEBUG_TYPE	;@0B159
	mov	cx, word ptr ds:[DATA_NAME_SYMBOL]	;@0B15C
	pop	dx	;@0B160
	pop	ax	;@0B161
	call	NOTE_DATA_DEBUG	;@0B162
	mov	al, byte ptr ds:[LINE_STATUS_FLAGS]	;@0B165
	test	al, 1	;@0B168
	je	@@7	;@0B16A
	and	byte ptr ds:[LINE_STATUS_FLAGS], 0FEh	;@0B16C
	mov	cx, 2Dh	;@0B171
	call	ERROR_REPORT	;@0B174
@@7:	jmp	END_OF_STATEMENT	;@0B177
@@8:	call	@@10	;@0B17A
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]	;@0B17D
	and	ax, ax	;@0B180
	je	@@9	;@0B182
	mov	es, ax	;@0B184
	mov	ax, word ptr ds:[DATA_ITEM_COUNT]	;@0B186
	mov	dx, word ptr ds:[DATA_ITEM_COUNT+2]	;@0B189
	mov	cx, word ptr ds:[DUP_REPEAT_COUNT]	;@0B18D
	mov	di, word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B191
	jmp	SET_SYMBOL_SIZE_LENGTH	;@0B195
@@9:	ret	;@0B198
; DEFINE_DATA_ITEMS: the item list of a data definition, its counts saved around it (inferred).
DEFINE_DATA_ITEMS	label	near
@@10:	call	@@13	;@0B199
	push	word ptr ds:[DATA_ITEM_COUNT]	;@0B19C
	push	word ptr ds:[DATA_ITEM_COUNT+2]	;@0B1A0
	push	word ptr ds:[DUP_REPEAT_COUNT]	;@0B1A4
	push	word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B1A8
	push	word ptr ds:[DATA_PTR_TARGET_CODE]	;@0B1AC
	push	word ptr ds:[DATA_PTR_TARGET]	;@0B1B0
@@11:	call	NEXT_TOKEN	;@0B1B4
	jne	@@12	;@0B1B7
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0B1B9
	jne	@@12	;@0B1BD
	add	si, 2	;@0B1BF
	call	@@13	;@0B1C2
	jmp	@@11	;@0B1C5
@@12:	xor	al, al	;@0B1C7
	pop	word ptr ds:[DATA_PTR_TARGET]	;@0B1C9
	pop	word ptr ds:[DATA_PTR_TARGET_CODE]	;@0B1CD
	pop	word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B1D1
	pop	word ptr ds:[DUP_REPEAT_COUNT]	;@0B1D5
	pop	word ptr ds:[DATA_ITEM_COUNT+2]	;@0B1D9
	pop	word ptr ds:[DATA_ITEM_COUNT]	;@0B1DD
	ret	;@0B1E1
@@13:	call	word ptr ds:[DATA_FIRST_TOKEN_HANDLER]	;@0B1E2
	jne	ERROR_DATA_ITEM	;@0B1E6
	cmp	ax, word ptr ds:[SYM_QUESTION]	; "?"	;@0B1E8
	jne	DATA_ITEM_VALUE	;@0B1EC
	add	si, 2	;@0B1EE
	call	NEXT_TOKEN	;@0B1F1
	jne	DATA_ITEM_UNINIT	;@0B1F4
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0B1F6
	je	DATA_ITEM_UNINIT	;@0B1FA
	cmp	ax, word ptr ds:[KW_RPAREN]	; ")"	;@0B1FC
	jne	DATA_ITEM_BACK	;@0B200
; DATA_ITEM_UNINIT, ERROR_DATA_ITEM, DATA_ITEM_BACK, DATA_ITEM_VALUE, DATA_ITEM_DONE: the end of
; one item of DEFINE_DATA_ITEMS. DATA_ITEM_UNINIT: an uninitialized item ("?" alone before ",",
; ")" or the end, or a value that does not parse): the "?" handler (DATA_UNINIT_HANDLER, [56AEh]),
; pointer kind 0, then DATA_ITEM_DONE. ERROR_DATA_ITEM: no first token: "Missing operand -
; trailing ? assumed" (8084h), then as "?". DATA_ITEM_BACK: a "?" followed by more is backed up
; over and taken as a value. DATA_ITEM_VALUE: the value through DATA_VALUE_HANDLER ([56AAh]), as
; "?" when it fails (NZ). DATA_ITEM_DONE (also the value handlers' end): the item's count AX:CX
; kept in DATA_ITEM_COUNT, then DATA_DUP_COUNT (formerly DATA_ITEM_NEXT).
DATA_ITEM_UNINIT:	call	word ptr ds:[DATA_UNINIT_HANDLER]	;@0B202
	mov	byte ptr ds:[DATA_VALUE_KIND], 0	;@0B206
	jmp	short DATA_ITEM_DONE	;@0B20B
ERROR_DATA_ITEM:	mov	cx, 8084h	;@0B20D
	call	ERROR_REPORT	;@0B210
	jmp	DATA_ITEM_UNINIT	;@0B213
DATA_ITEM_BACK:	sub	si, 2	;@0B215
DATA_ITEM_VALUE:	call	word ptr ds:[DATA_VALUE_HANDLER]	;@0B218
	jne	DATA_ITEM_UNINIT	;@0B21C
	ret	;@0B21E
DATA_ITEM_DONE:	mov	word ptr ds:[DATA_ITEM_COUNT], ax	;@0B21F
	mov	word ptr ds:[DATA_ITEM_COUNT+2], cx	;@0B222
; DATA_DUP_COUNT: DUP_REPEAT_COUNT reset to 1 (an item that is not a DUP); PARSE_DUP sets the
; count before DUP.
DATA_DUP_COUNT:	mov	word ptr ds:[DUP_REPEAT_COUNT], 1	;@0B226
	mov	word ptr ds:[DUP_REPEAT_COUNT+2], 0	;@0B22C
	ret	;@0B232
; PARSE_DUP: "count DUP (items)" with the DUP word current: the count (OPERAND_COUNT) kept in
; DUP_REPEAT_COUNT, the item list in parentheses (DEFINE_DATA_ITEMS, nesting) between
; NOTE_DUP_START and NOTE_DUP_END; error 4075h when nesting reaches EXPR_STACK_LIMIT, 5 with no
; "(", 0 with no ")".
PARSE_DUP	label	near
	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]	;@0B233
	jb	@@1	;@0B237
	add	si, 2	;@0B239
	call	OPERAND_COUNT	;@0B23C
	mov	word ptr ds:[DUP_REPEAT_COUNT], ax	;@0B23F
	mov	word ptr ds:[DUP_REPEAT_COUNT+2], cx	;@0B242
	call	NOTE_DUP_START	;@0B246
	call	NEXT_TOKEN	;@0B249
	jne	@@2	;@0B24C
	cmp	ax, word ptr ds:[KW_LPAREN]	; "("	;@0B24E
	jne	@@2	;@0B252
	add	si, 2	;@0B254
	jmp	short @@3	;@0B257
@@1:	mov	cx, 4075h	;@0B259
	jmp	ERROR_REPORT	;@0B25C
@@2:	mov	cx, 5	;@0B25F
	call	ERROR_REPORT	;@0B262
@@3:	push	word ptr ds:[DUP_REPEAT_COUNT]	;@0B265
	push	word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B269
	call	near ptr DEFINE_DATA_ITEMS	;@0B26D
	pop	word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B270
	pop	word ptr ds:[DUP_REPEAT_COUNT]	;@0B274
	call	NEXT_TOKEN	;@0B278
	jne	@@4	;@0B27B
	cmp	ax, word ptr ds:[KW_RPAREN]	; ")"	;@0B27D
	jne	@@4	;@0B281
	add	si, 2	;@0B283
	jmp	short @@5	;@0B286
@@4:	mov	cx, 0	;@0B288
	call	ERROR_REPORT	;@0B28B
@@5:	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0B28E
	mov	word ptr ds:[DATA_ITEM_COUNT], ax	;@0B291
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@0B294
	mov	word ptr ds:[DATA_ITEM_COUNT+2], ax	;@0B297
	call	NOTE_DUP_END	;@0B29A
	xor	al, al	;@0B29D
	ret	;@0B29F
; DATA_ITEM_DEBUG_TYPE: after a data definition's items, BX = the debug type index of its data:
; through the table at 1F94h by the pointer kind DATA_VALUE_KIND ([56B3h]; DATA_DEBUG_TYPE ..
; DATA_DEBUG_FAR32_PTR), then an array type of it (DATA_ARRAY_TYPE, NOTE_ARRAY_TYPE) when the DUP
; count is not 1, or for DB when DATA_ITEM_COUNT is not 1 (a string). It parses no value (formerly
; DATA_VALUE).
DATA_ITEM_DEBUG_TYPE:	mov	bl, byte ptr ds:[DATA_VALUE_KIND]	;@0B2A0
	xor	bh, bh	;@0B2A4
	shl	bx, 1	;@0B2A6
	call	word ptr [bx+DATA_VALUE_HANDLERS]	;@0B2A8
	mov	ax, word ptr ds:[DUP_REPEAT_COUNT]	;@0B2AC
	mov	dx, word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B2AF
	cmp	ax, 1	;@0B2B3
	jne	DATA_ARRAY_TYPE	;@0B2B6
	and	dx, dx	;@0B2B8
	jne	DATA_ARRAY_TYPE	;@0B2BA
	cmp	byte ptr ds:[DATA_TYPE_CODE], 21h	;@0B2BC
	je	@@1	;@0B2C1
	ret	;@0B2C3
@@1:	cmp	word ptr ds:[DATA_ITEM_COUNT], 1	;@0B2C4
	jne	DATA_ARRAY_TYPE	;@0B2C9
	cmp	word ptr ds:[DATA_ITEM_COUNT+2], 0	;@0B2CB
	jne	DATA_ARRAY_TYPE	;@0B2D0
; DATA_ITEM_DEBUG_TYPE_RET: return: a jump island placed after DATA_ITEM_DEBUG_TYPE (formerly
; DATA_VALUE_RET).
DATA_ITEM_DEBUG_TYPE_RET:	ret	;@0B2D2
; DATA_ARRAY_TYPE: a DUP's array type for the debug information.
DATA_ARRAY_TYPE:	mov	bp, word ptr ds:[DATA_ITEM_COUNT]	;@0B2D3
	mov	cx, word ptr ds:[DATA_ITEM_COUNT+2]	;@0B2D7
	jmp	NOTE_ARRAY_TYPE	;@0B2DB
; DATA_DEBUG_TYPE, DATA_DEBUG_NEAR_PTR, DATA_DEBUG_FAR_PTR, DATA_DEBUG_NEAR32_PTR,
; DATA_DEBUG_FAR32_PTR: DATA_ITEM_DEBUG_TYPE's table at 1F94h: BX = the data's debug type, by its
; pointer kind (DATA_DEBUG_TYPE: DATA_DEBUG_TYPE_INDEX when already known, else DEBUG_TYPE of
; DATA_TYPE_CODE and DATA_TYPE_SYMBOL; the others a pointer type to DATA_PTR_TARGET_CODE and
; DATA_PTR_TARGET). After them come, without labels, the item handlers the data directives store:
; REAL_FIRST_TOKEN (DD, DQ, DT: an item's first token, NEXT_TOKEN in Ideal mode, else NEXT_TOKEN_4); DATA_RESERVE_ITEM
; (the "?" of plain data and of a record: DATA_RESERVE_HANDLERS by DATA_TYPE_CODE); STRUC_RESERVE_ITEM (a
; structure's "?": its size reserved as a DUP); DATA_VALUE_ITEM (a plain value, parsed with MODE_FLAGS bit
; 8 set: "count DUP" to PARSE_DUP, else DATA_ITEM_HANDLERS by DATA_TYPE_CODE, with "Directive
; ignored in Turbo Pascal model" (807Fh) in the segment named DATA outside a structure under
; RADIX_AND_STACK_FLAGS bit 80h when WARNING_FLAGS bit 4000h is on); RECORD_VALUE_ITEM (a record's value:
; "<...>" through RECORD_DEFAULT_VALUE with INIT_NEXT_FIELD, then emitted as DATA_VALUE_ITEM emits a value
; ("Too many initial values" (52h), "Need right angle bracket" (9)), or an expression before DUP;
; else "Need angle brackets for structure fill" (4Dh)); STRUC_VALUE_ITEM (a structure's value: "<...>"
; through FOR_EACH_MEMBER with the table at 1F9Eh from the location counter (kept in
; DUP_REPEAT_COUNT), then STRUC_FILL_GAP to its size (52h, 9 as for a record); without "<" as
; RECORD_VALUE_ITEM without "<").
DATA_DEBUG_TYPE:	mov	bx, word ptr ds:[DATA_DEBUG_TYPE_INDEX]	;@0B2DE
	and	bx, bx	;@0B2E2
	jne	DATA_ITEM_DEBUG_TYPE_RET	;@0B2E4
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]	;@0B2E6
	mov	ax, word ptr ds:[DATA_TYPE_SYMBOL]	;@0B2EA
	jmp	DEBUG_TYPE	;@0B2ED
DATA_DEBUG_NEAR_PTR:	mov	bl, byte ptr ds:[DATA_PTR_TARGET_CODE]	;@0B2F0
	mov	ax, word ptr ds:[DATA_PTR_TARGET]	;@0B2F4
	jmp	DEBUG_NEAR_PTR_TYPE	;@0B2F7
DATA_DEBUG_FAR_PTR:	mov	bl, byte ptr ds:[DATA_PTR_TARGET_CODE]	;@0B2FA
	mov	ax, word ptr ds:[DATA_PTR_TARGET]	;@0B2FE
	jmp	DEBUG_FAR_PTR_TYPE	;@0B301
DATA_DEBUG_NEAR32_PTR:	mov	bl, byte ptr ds:[DATA_PTR_TARGET_CODE]	;@0B304
	mov	ax, word ptr ds:[DATA_PTR_TARGET]	;@0B308
	jmp	DEBUG_NEAR32_PTR_TYPE	;@0B30B
DATA_DEBUG_FAR32_PTR:	mov	bl, byte ptr ds:[DATA_PTR_TARGET_CODE]	;@0B30E
	mov	ax, word ptr ds:[DATA_PTR_TARGET]	;@0B312
	jmp	DEBUG_FAR32_PTR_TYPE	;@0B315
; REAL_FIRST_TOKEN: DATA_FIRST_TOKEN_HANDLER of DD, DQ and DT.
REAL_FIRST_TOKEN	equ	$	; equ $, not a label, to keep the @@ scope
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0B318
	je	@@1	;@0B31E
	jmp	NEXT_TOKEN	;@0B320
@@1:	call	NEXT_TOKEN_4	;@0B323
	jne	@@5	;@0B326
	push	si	;@0B328
	push	ax	;@0B329
@@2:	and	ah, ah	;@0B32A
	jne	@@3	;@0B32C
	call	NEXT_TOKEN_4	;@0B32E
	jne	@@4	;@0B331
	add	si, 2	;@0B333
	jmp	@@2	;@0B336
@@3:	xor	al, al	;@0B338
@@4:	pop	ax	;@0B33A
	pop	si	;@0B33B
@@5:	ret	;@0B33C
; DATA_RESERVE_ITEM: DATA_UNINIT_HANDLER of plain data and records: "?" by DATA_RESERVE_HANDLERS.
DATA_RESERVE_ITEM	equ	$	; equ $, not a label, to keep the @@ scope
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]	;@0B33D
	sub	bl, 21h	;@0B341
	xor	bh, bh	;@0B344
	shl	bx, 1	;@0B346
	jmp	word ptr [bx+DATA_RESERVE_HANDLERS]	;@0B348
; STRUC_RESERVE_ITEM: DATA_UNINIT_HANDLER of a structure: its size reserved.
STRUC_RESERVE_ITEM	equ	$	; equ $, not a label, to keep the @@ scope
	mov	es, word ptr ds:[INIT_STRUC_TYPE]	;@0B34C
	call	STRUC_DATA_ITEM	;@0B350
	call	STRUCTURE_SIZE	;@0B353
	mov	cx, dx	;@0B356
	push	ax	;@0B358
	push	cx	;@0B359
	call	NOTE_DUP_START	;@0B35A
	mov	ax, 1	;@0B35D
	call	RESERVE_BYTES	;@0B360
	call	NOTE_DUP_END	;@0B363
	pop	cx	;@0B366
	pop	ax	;@0B367
	ret	;@0B368
; DATA_VALUE_ITEM: DATA_VALUE_HANDLER of plain data.
DATA_VALUE_ITEM	equ	$	; equ $, not a label, to keep the @@ scope
	push	word ptr ds:[MODE_FLAGS]	;@0B369
	or	word ptr ds:[MODE_FLAGS], 8	;@0B36D
	call	PARSE_OPERAND_2	;@0B372
	pop	word ptr ds:[MODE_FLAGS]	;@0B375
	jne	@@8	;@0B379
	call	NEXT_TOKEN	;@0B37B
	jne	@@6	;@0B37E
	cmp	ax, word ptr ds:[KW_DUP]	; "DUP"	;@0B380
	je	@@10	;@0B384
@@6:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0B386
	jne	@@9	;@0B38B
@@7:	mov	bl, byte ptr ds:[DATA_TYPE_CODE]	;@0B38D
	sub	bl, 21h	;@0B391
	xor	bh, bh	;@0B394
	shl	bx, 1	;@0B396
	call	word ptr [bx+DATA_ITEM_HANDLERS]	;@0B398
	xor	cx, cx	;@0B39C
	mov	word ptr ds:[DATA_PTR_TARGET_CODE], bx	;@0B39E
	mov	word ptr ds:[DATA_PTR_TARGET], di	;@0B3A2
	jmp	DATA_ITEM_DONE	;@0B3A6
@@8:	ret	;@0B3A9
@@9:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0B3AA
	jne	@@7	;@0B3AF
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0B3B1
	cmp	ax, word ptr ds:[SYM_DATA_CLASS]	; "DATA"	;@0B3B4
	jne	@@7	;@0B3B8
	test	word ptr ds:[WARNING_FLAGS], 4000h	;@0B3BA
	je	@@7	;@0B3C0
	mov	cx, 807Fh	;@0B3C2
	call	ERROR_REPORT	;@0B3C5
	jmp	@@7	;@0B3C8
@@10:	jmp	near ptr PARSE_DUP	;@0B3CA
; RECORD_VALUE_ITEM: DATA_VALUE_HANDLER of a record.
RECORD_VALUE_ITEM	equ	$	; equ $, not a label, to keep the @@ scope
	mov	byte ptr ds:[DATA_VALUE_KIND], 0	;@0B3CD
	call	NEXT_TOKEN	;@0B3D2
	jne	@@12	;@0B3D5
	cmp	ax, word ptr ds:[SYM_LT]	; "<"	;@0B3D7
	jne	@@16	;@0B3DB
	add	si, 2	;@0B3DD
	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0B3E0
	mov	si, offset INIT_NEXT_FIELD	;@0B3E4
	mov	es, word ptr ds:[INIT_STRUC_TYPE]	;@0B3E7
	call	RECORD_DEFAULT_VALUE	;@0B3EB
	call	near ptr NEW_OPERAND_AX_DX	;@0B3EE
	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B3F1
	call	NEXT_TOKEN	;@0B3F5
	jne	@@14	;@0B3F8
	cmp	ax, word ptr ds:[SYM_GT]	; ">"	;@0B3FA
	jne	@@13	;@0B3FE
	add	si, 2	;@0B400
@@11:	call	@@6	;@0B403
	xor	al, al	;@0B406
@@12:	ret	;@0B408
@@13:	mov	cx, 52h	;@0B409
	jmp	short @@15	;@0B40C
@@14:	mov	cx, 9	;@0B40E
@@15:	call	ERROR_REPORT	;@0B411
	jmp	@@11	;@0B414
@@16:	call	PARSE_OPERAND_2	;@0B416
	jne	@@12	;@0B419
	call	NEXT_TOKEN	;@0B41B
	jne	@@17	;@0B41E
	cmp	ax, word ptr ds:[KW_DUP]	; "DUP"	;@0B420
	jne	@@17	;@0B424
	jmp	near ptr PARSE_DUP	;@0B426
@@17:	mov	cx, 4Dh	;@0B429
	call	ERROR_REPORT	;@0B42C
	xor	ax, ax	;@0B42F
	xor	cx, cx	;@0B431
	jmp	DATA_ITEM_DONE	;@0B433
; STRUC_VALUE_ITEM: DATA_VALUE_HANDLER of a structure.
STRUC_VALUE_ITEM	equ	$	; equ $, not a label, to keep the @@ scope
	mov	byte ptr ds:[DATA_VALUE_KIND], 0	;@0B436
	call	NEXT_TOKEN	;@0B43B
	jne	@@21	;@0B43E
	cmp	ax, word ptr ds:[SYM_LT]	; "<"	;@0B440
	jne	@@16	;@0B444
	add	si, 2	;@0B446
	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0B449
	mov	es, word ptr ds:[INIT_STRUC_TYPE]	;@0B44D
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0B451
	mov	word ptr ds:[DUP_REPEAT_COUNT], ax	;@0B454
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@0B457
	mov	word ptr ds:[DUP_REPEAT_COUNT+2], ax	;@0B45A
	call	CLEAR_EMITTED	;@0B45D
	call	STRUC_DATA_ITEM	;@0B460
	mov	si, DATA_VALUE_HANDLERS+0Ah	;@0B463
	mov	es, ax	;@0B466
	call	FOR_EACH_MEMBER	;@0B468
	mov	word ptr ds:[DATA_ITEM_COUNT], ax	;@0B46B
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx	;@0B46E
	call	STRUC_FILL_GAP	;@0B472
	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B475
	call	NEXT_TOKEN	;@0B479
	jne	@@19	;@0B47C
	cmp	ax, word ptr ds:[SYM_GT]	; ">"	;@0B47E
	jne	@@18	;@0B482
	add	si, 2	;@0B484
	xor	al, al	;@0B487
	jmp	DATA_DUP_COUNT	;@0B489
@@18:	mov	cx, 52h	;@0B48C
	jmp	short @@20	;@0B48F
@@19:	mov	cx, 9	;@0B491
@@20:	call	ERROR_REPORT	;@0B494
	xor	al, al	;@0B497
	jmp	DATA_DUP_COUNT	;@0B499
@@21:	ret	;@0B49C
; INIT_NEXT_FIELD, INIT_SKIP_COMMA, INIT_FIELD_DONE: RECORD_DEFAULT_VALUE's routine (SI = 0B49Dh,
; from RECORD_INIT_VALUE and the record value handler RECORD_VALUE_ITEM) for one field of a record's
; "<...>" initializer at INIT_TOKEN_POS: AX:DX (the field's default) replaced by the value given
; (PARSE_OPERAND_2, OPERAND_VALUE), or kept for an empty field (","), "?", ">" or the end of the
; line; INIT_SKIP_COMMA steps past a following ","; INIT_FIELD_DONE stores the place back in
; INIT_TOKEN_POS.
INIT_NEXT_FIELD:	push	ax	;@0B49D
	push	dx	;@0B49E
	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B49F
	call	NEXT_TOKEN	;@0B4A3
	jne	INIT_FIELD_DONE	;@0B4A6
	cmp	ax, word ptr ds:[SYM_GT]	; ">"	;@0B4A8
	je	INIT_FIELD_DONE	;@0B4AC
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0B4AE
	je	INIT_FIELD_POP	;@0B4B2
	cmp	ax, word ptr ds:[SYM_QUESTION]	; "?"	;@0B4B4
	je	INIT_SKIP_TOKEN	;@0B4B8
	call	PARSE_OPERAND_2	;@0B4BA
	jne	INIT_FIELD_DONE	;@0B4BD
	call	OPERAND_VALUE	;@0B4BF
	mov	dx, cx	;@0B4C2
	pop	cx	;@0B4C4
	pop	cx	;@0B4C5
INIT_SKIP_COMMA:	push	ax	;@0B4C6
	push	dx	;@0B4C7
	call	NEXT_TOKEN	;@0B4C8
	jne	INIT_FIELD_DONE	;@0B4CB
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0B4CD
	jne	INIT_FIELD_DONE	;@0B4D1
	add	si, 2	;@0B4D3
INIT_FIELD_DONE:	pop	dx	;@0B4D6
	pop	ax	;@0B4D7
	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0B4D8
	ret	;@0B4DC
; INIT_SKIP_TOKEN, INIT_FIELD_POP: INIT_NEXT_FIELD's "?" (INIT_SKIP_TOKEN steps over it) or empty
; field (","): the field's default AX:DX it saved is popped back unchanged, then INIT_SKIP_COMMA.
INIT_SKIP_TOKEN:	add	si, 2	;@0B4DD
INIT_FIELD_POP:	pop	dx	;@0B4E0
	pop	ax	;@0B4E1
	jmp	INIT_SKIP_COMMA	;@0B4E2
; STRUC_FILL_GAP, STRUC_FILL_GAP_2: in a structure instance, the bytes from the location counter
; up to a member reserved as a DUP of single bytes (NOTE_DUP_START, RESERVE_BYTES, NOTE_DUP_END;
; nothing when already there): STRUC_FILL_GAP up to the instance start (DUP_REPEAT_COUNT) plus the
; offset AX:DX; STRUC_FILL_GAP_2 up to DATA_ITEM_COUNT, ES kept, zero flag when done, and "One
; non-null field allowed per union expansion" (4Fh) with NZ when the location counter is already
; past it.
STRUC_FILL_GAP:	add	ax, word ptr ds:[DUP_REPEAT_COUNT]	;@0B4E4
	add	dx, word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B4E8
	sub	ax, word ptr ds:[LOCATION_COUNTER]	;@0B4EC
	sbb	dx, word ptr ds:[LOCATION_COUNTER+2]	;@0B4F0
	mov	cx, ax	;@0B4F4
	or	cx, dx	;@0B4F6
	jne	@@1	;@0B4F8
	ret	;@0B4FA
@@1:	mov	cx, dx	;@0B4FB
	call	NOTE_DUP_START	;@0B4FD
	mov	ax, 1	;@0B500
	call	RESERVE_BYTES	;@0B503
	jmp	NOTE_DUP_END	;@0B506
STRUC_FILL_GAP_2:	mov	ax, word ptr ds:[DATA_ITEM_COUNT]	;@0B509
	mov	cx, word ptr ds:[DATA_ITEM_COUNT+2]	;@0B50C
	sub	ax, word ptr ds:[LOCATION_COUNTER]	;@0B510
	sbb	cx, word ptr ds:[LOCATION_COUNTER+2]	;@0B514
	jb	@@2	;@0B518
	mov	bx, ax	;@0B51A
	or	bx, cx	;@0B51C
	jne	@@1	;@0B51E
	ret	;@0B520
@@1:	push	es	;@0B521
	call	NOTE_DUP_START	;@0B522
	mov	ax, 1	;@0B525
	call	RESERVE_BYTES	;@0B528
	call	NOTE_DUP_END	;@0B52B
	pop	es	;@0B52E
	xor	al, al	;@0B52F
	ret	;@0B531
@@2:	mov	cx, 4Fh	;@0B532
	call	ERROR_REPORT	;@0B535
	xor	al, al	;@0B538
	dec	al	;@0B53A
	ret	;@0B53C
; NEED_EXPRESSION: the value at INIT_TOKEN_POS parsed (PARSE_OPERAND_2) and INIT_TOKEN_POS moved
; past it; when there is none, "Need expression" (2) and an empty operand (NEW_OPERAND). AX and CX
; kept.
NEED_EXPRESSION:	push	ax	;@0B53D
	push	cx	;@0B53E
	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B53F
	call	PARSE_OPERAND_2	;@0B543
	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0B546
	je	@@1	;@0B54A
	mov	cx, 2	;@0B54C
	call	ERROR_REPORT	;@0B54F
	call	NEW_OPERAND	;@0B552
@@1:	pop	cx	;@0B555
	pop	ax	;@0B556
	ret	;@0B557
; STOP_MEMBER_WALK: a FOR_EACH_MEMBER routine that stops the walk (carry).
STOP_MEMBER_WALK:	stc	;@0B558
	ret	;@0B559
; INIT_UNION_DEFAULT: a union member in a structure instance: its own "<...>" initializer (or
; defaults) at the member's offset
; errors 4Dh, 52h, 9; INIT_TOKEN_POS moved past it.
INIT_UNION_DEFAULT:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]	;@0B55A
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B55E
	mov	word ptr ds:[DATA_ITEM_COUNT], bx	;@0B562
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx	;@0B566
	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B56A
	call	NEXT_TOKEN	;@0B56E
	jne	@@9	;@0B571
	cmp	ax, word ptr ds:[SYM_GT]	; ">"	;@0B573
	je	@@9	;@0B577
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0B579
	je	@@9	;@0B57D
	cmp	ax, word ptr ds:[SYM_QUESTION]	; "?"	;@0B57F
	je	@@8	;@0B583
	cmp	ax, word ptr ds:[SYM_LT]	; "<"	;@0B585
	jne	@@1	;@0B589
	add	si, 2	;@0B58B
	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0B58E
	jmp	short @@2	;@0B592
@@1:	mov	cx, 4Dh	;@0B594
	call	ERROR_REPORT	;@0B597
@@2:	call	STRUC_FILL_GAP_2	;@0B59A
	jne	@@3	;@0B59D
	mov	si, DATA_VALUE_HANDLERS+0Ah	;@0B59F
	call	FOR_EACH_MEMBER	;@0B5A2
	call	STRUC_FILL_GAP	;@0B5A5
	jmp	short @@4	;@0B5A8
@@3:	mov	si, DATA_VALUE_HANDLERS+46h	;@0B5AA
	call	FOR_EACH_MEMBER	;@0B5AD
@@4:	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B5B0
	call	NEXT_TOKEN	;@0B5B4
	jne	@@6	;@0B5B7
	cmp	ax, word ptr ds:[SYM_GT]	; ">"	;@0B5B9
	jne	@@5	;@0B5BD
	add	si, 2	;@0B5BF
	jmp	short @@12	;@0B5C2
@@5:	mov	cx, 52h	;@0B5C4
	jmp	short @@7	;@0B5C7
@@6:	mov	cx, 9	;@0B5C9
@@7:	call	ERROR_REPORT	;@0B5CC
	jmp	short @@12	;@0B5CF
@@8:	add	si, 2	;@0B5D1
	jmp	short @@12	;@0B5D4
@@9:	push	es	;@0B5D6
	mov	si, DATA_VALUE_HANDLERS+50h	;@0B5D7
	call	FOR_EACH_MEMBER	;@0B5DA
	pop	es	;@0B5DD
	jae	@@11	;@0B5DE
	call	STRUC_FILL_GAP_2	;@0B5E0
	jne	@@10	;@0B5E3
	mov	si, DATA_VALUE_HANDLERS+32h	;@0B5E5
	call	FOR_EACH_MEMBER	;@0B5E8
	call	STRUC_FILL_GAP	;@0B5EB
	jmp	short @@11	;@0B5EE
@@10:	mov	si, DATA_VALUE_HANDLERS+46h	;@0B5F0
	call	FOR_EACH_MEMBER	;@0B5F3
@@11:	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B5F6
@@12:	call	NEXT_TOKEN	;@0B5FA
	jne	@@13	;@0B5FD
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0B5FF
	jne	@@13	;@0B603
	add	si, 2	;@0B605
@@13:	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0B608
	clc	;@0B60C
	ret	;@0B60D
; INIT_DUP_BLOCK, INIT_UNION_DEFAULT, INIT_COPY_VALUE, INIT_RESERVED, INIT_ADDRESS: the table at
; 1F9Eh, walked by FOR_EACH_MEMBER over a structure's data entries against its "<...>" initializer
; (the structure value handler STRUC_VALUE_ITEM; INIT_UNION_DEFAULT for a nested list), one handler per
; entry kind in FOR_EACH_MEMBER's order: a DUP block (kind 2; each data line of a structure is
; one, of count 1), data bytes (3), reserved room (7), a fixup (6), a nested data list (1).
; INIT_DUP_BLOCK takes the next item at INIT_TOKEN_POS for the block at its offset BX:DX from the
; instance start (that place kept in DATA_ITEM_COUNT): none ("," ">" or the end): the block's
; defaults when it holds data (the table at 1FE4h; STRUC_FILL_GAP_2, then the table at 1FBCh);
; "?": nothing emitted; a value: the block's entries given it through the table at 1FA8h
; (INIT_MEMBER_COUNT and INIT_VALUE_LEFT saved and cleared; "Illegal override in structure" (50h)
; when value bytes are left over), or passed over (the table at 1FD0h) when the location counter
; is already past the block (4Fh from STRUC_FILL_GAP_2); then a "," skipped and carry clear,
; except when STRUC_FILL_GAP_2 fails in the defaults case: a plain return there, the "," not
; skipped. INIT_COPY_VALUE, INIT_RESERVED and INIT_ADDRESS emit their entry's default: the bytes
; copied, room reserved, the address noted as a fixup (formerly INIT_STRUC_DEFAULT).
INIT_DUP_BLOCK:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]	;@0B60E
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B612
	mov	word ptr ds:[DATA_ITEM_COUNT], bx	;@0B616
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx	;@0B61A
	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B61E
	call	NEXT_TOKEN	;@0B622
	jne	@@4	;@0B625
	cmp	ax, word ptr ds:[SYM_GT]	; ">"	;@0B627
	je	@@4	;@0B62B
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0B62D
	je	@@4	;@0B631
	cmp	ax, word ptr ds:[SYM_QUESTION]	; "?"	;@0B633
	je	@@3	;@0B637
	call	STRUC_FILL_GAP_2	;@0B639
	jne	@@2	;@0B63C
	push	word ptr ds:[INIT_MEMBER_COUNT]	;@0B63E
	push	word ptr ds:[INIT_VALUE_LEFT]	;@0B642
	mov	word ptr ds:[INIT_MEMBER_COUNT], 0	;@0B646
	mov	word ptr ds:[INIT_VALUE_LEFT], 0	;@0B64C
	mov	si, DATA_VALUE_HANDLERS+14h	;@0B652
	call	FOR_EACH_MEMBER	;@0B655
	cmp	word ptr ds:[INIT_VALUE_LEFT], 0	;@0B658
	je	@@1	;@0B65D
	mov	cx, 50h	;@0B65F
	call	ERROR_REPORT	;@0B662
@@1:	pop	word ptr ds:[INIT_VALUE_LEFT]	;@0B665
	pop	word ptr ds:[INIT_MEMBER_COUNT]	;@0B669
	jmp	short @@5	;@0B66D
@@2:	mov	si, DATA_VALUE_HANDLERS+3Ch	;@0B66F
	call	FOR_EACH_MEMBER	;@0B672
	jmp	short @@5	;@0B675
@@3:	add	si, 2	;@0B677
	jmp	short @@6	;@0B67A
@@4:	push	es	;@0B67C
	mov	si, DATA_VALUE_HANDLERS+50h	;@0B67D
	call	FOR_EACH_MEMBER	;@0B680
	pop	es	;@0B683
	jae	@@5	;@0B684
	call	STRUC_FILL_GAP_2	;@0B686
	jne	@@8	;@0B689
	mov	si, DATA_VALUE_HANDLERS+28h	;@0B68B
	call	FOR_EACH_MEMBER	;@0B68E
@@5:	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B691
@@6:	call	NEXT_TOKEN	;@0B695
	jne	@@7	;@0B698
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0B69A
	jne	@@7	;@0B69E
	add	si, 2	;@0B6A0
@@7:	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0B6A3
	clc	;@0B6A7
@@8:	ret	;@0B6A8
; MEMBER_SIZE_DUP, MEMBER_SIZE_DATA, MEMBER_SIZE_SKIP: the table at 1FB2h (entry kinds as at
; 1F9Eh): an entry's size added to INIT_MEMBER_SIZE: a nested DUP block's entries' size times its
; count AX:CX (MUL_32_RESULT), data bytes or reserved room CX (the carry is added to the low word
; again at 0B6E0h, not to the high word), a fixup nothing (MEMBER_SIZE_SKIP); a nested data list
; stops the walk (STOP_MEMBER_WALK) (formerly MEMBER_SIZE_STRUC).
MEMBER_SIZE_DUP:	push	word ptr ds:[INIT_MEMBER_SIZE]	;@0B6A9
	push	word ptr ds:[INIT_MEMBER_SIZE+2]	;@0B6AD
	push	ax	;@0B6B1
	push	cx	;@0B6B2
	xor	ax, ax	;@0B6B3
	mov	word ptr ds:[INIT_MEMBER_SIZE], ax	;@0B6B5
	mov	word ptr ds:[INIT_MEMBER_SIZE+2], ax	;@0B6B8
	mov	si, DATA_VALUE_HANDLERS+1Eh	;@0B6BB
	call	FOR_EACH_MEMBER	;@0B6BE
	pop	di	;@0B6C1
	pop	si	;@0B6C2
	mov	bx, word ptr ds:[INIT_MEMBER_SIZE]	;@0B6C3
	mov	cx, word ptr ds:[INIT_MEMBER_SIZE+2]	;@0B6C7
	call	MUL_32_RESULT	;@0B6CB
	pop	dx	;@0B6CE
	pop	ax	;@0B6CF
	add	ax, bx	;@0B6D0
	adc	dx, cx	;@0B6D2
	mov	word ptr ds:[INIT_MEMBER_SIZE], ax	;@0B6D4
	mov	word ptr ds:[INIT_MEMBER_SIZE+2], dx	;@0B6D7
	ret	;@0B6DB
MEMBER_SIZE_DATA:	add	word ptr ds:[INIT_MEMBER_SIZE], cx	;@0B6DC
	adc	word ptr ds:[INIT_MEMBER_SIZE], 0	;@0B6E0
MEMBER_SIZE_SKIP:	ret	;@0B6E5
; INIT_DUP_VALUE, INIT_DATA_VALUE, INIT_ADDRESS_VALUE: the table at 1FA8h (entry kinds as at
; 1F9Eh), walked over the entries of a DUP block given a value (INIT_DUP_BLOCK): the first data
; entry takes the value (NEED_EXPRESSION, then INIT_VALUE_HANDLERS by the entry's size CX,
; ERROR_STRUCT_OVERRIDE for a size no data item has), the entries its extra bytes cover are
; skipped (INIT_VALUE_LEFT), and the rest get their defaults (INIT_DATA_DEFAULT,
; EMIT_DUP_DEFAULTS; INIT_MEMBER_COUNT counts the entries done). INIT_DUP_VALUE, a nested DUP
; block: as the first entry only a DUP of single bytes takes the value (DATA_ITEM_DB, so a
; string), the rest of its count filled with its defaults; otherwise, or when value bytes are left
; over, "Illegal override in structure" (50h) and its defaults. INIT_ADDRESS_VALUE: a fixup noted
; only once the value is placed (INIT_MEMBER_COUNT not zero). A nested data list stops the walk
; (formerly INIT_STRUC_VALUE).
INIT_DUP_VALUE:	cmp	word ptr ds:[INIT_VALUE_LEFT], 0	;@0B6E6
	jne	@@2	;@0B6EB
	cmp	word ptr ds:[INIT_MEMBER_COUNT], 0	;@0B6ED
	jne	@@3	;@0B6F2
	push	ax	;@0B6F4
	push	cx	;@0B6F5
	push	es	;@0B6F6
	xor	ax, ax	;@0B6F7
	mov	word ptr ds:[INIT_MEMBER_SIZE], ax	;@0B6F9
	mov	word ptr ds:[INIT_MEMBER_SIZE+2], ax	;@0B6FC
	mov	si, DATA_VALUE_HANDLERS+1Eh	;@0B6FF
	call	FOR_EACH_MEMBER	;@0B702
	call	NEED_EXPRESSION	;@0B705
	cmp	word ptr ds:[INIT_MEMBER_SIZE+2], 0	;@0B708
	jne	@@1	;@0B70D
	cmp	word ptr ds:[INIT_MEMBER_SIZE], 1	;@0B70F
	jne	@@1	;@0B714
	call	DATA_ITEM_DB	;@0B716
	pop	es	;@0B719
	mov	dx, ax	;@0B71A
	pop	cx	;@0B71C
	pop	ax	;@0B71D
	sub	ax, dx	;@0B71E
	sbb	cx, 0	;@0B720
	jb	@@2	;@0B723
	jne	@@3	;@0B725
	and	ax, ax	;@0B727
	jne	@@3	;@0B729
	inc	word ptr ds:[INIT_MEMBER_COUNT]	;@0B72B
	ret	;@0B72F
@@1:	pop	es	;@0B730
	pop	cx	;@0B731
	pop	ax	;@0B732
@@2:	mov	word ptr ds:[INIT_VALUE_LEFT], 0	;@0B733
	push	cx	;@0B739
	mov	cx, 50h	;@0B73A
	call	ERROR_REPORT	;@0B73D
	pop	cx	;@0B740
@@3:	inc	word ptr ds:[INIT_MEMBER_COUNT]	;@0B741
	jmp	short EMIT_DUP_DEFAULTS	;@0B745
INIT_DATA_VALUE:	mov	ax, word ptr ds:[INIT_VALUE_LEFT]	;@0B747
	and	ax, ax	;@0B74A
	jne	@@1	;@0B74C
	cmp	word ptr ds:[INIT_MEMBER_COUNT], 0	;@0B74E
	jne	INIT_DATA_DEFAULT	;@0B753
	call	NEED_EXPRESSION	;@0B755
	inc	word ptr ds:[INIT_MEMBER_COUNT]	;@0B758
	cmp	cx, 0Bh	;@0B75C
	jae	ERROR_STRUCT_OVERRIDE	;@0B75F
	mov	bx, cx	;@0B761
	shl	bx, 1	;@0B763
	push	cx	;@0B765
	call	word ptr [bx+INIT_VALUE_HANDLERS]	;@0B766
	pop	cx	;@0B76A
@@1:	sub	ax, cx	;@0B76B
	mov	word ptr ds:[INIT_VALUE_LEFT], ax	;@0B76D
	ret	;@0B770
; ERROR_STRUCT_OVERRIDE: "Illegal override in structure" (50h; CX kept), then on into
; INIT_DATA_DEFAULT; INIT_VALUE_HANDLERS's entry for the sizes no data item has, also jumped to by
; INIT_DATA_VALUE for a size of 0Bh or more. Both come after NEED_EXPRESSION, so ES is the parsed
; operand by then, not the entry, and the CX bytes INIT_COPY_VALUE copies from ES:DI are not the
; entry's default bytes (inferred).
ERROR_STRUCT_OVERRIDE:	push	cx	;@0B771
	mov	cx, 50h	;@0B772
	call	ERROR_REPORT	;@0B775
	pop	cx	;@0B778
; INIT_DATA_DEFAULT: a data entry (bytes or reserved room) of a DUP block given a value, once the
; value has been placed (INIT_DATA_VALUE with INIT_MEMBER_COUNT not zero) or after
; ERROR_STRUCT_OVERRIDE: counted (INIT_MEMBER_COUNT), and CX bytes at ES:DI emitted
; (INIT_COPY_VALUE). From INIT_DATA_VALUE for data bytes, that is the entry's default (ES the
; entry, DI = 0Eh from FOR_EACH_MEMBER). FOR_EACH_MEMBER does not load DI for reserved room, and
; after ERROR_STRUCT_OVERRIDE ES is the parsed operand. In MASM mode a one-byte entry gets a blank
; instead (ES:DI = SS:1FEEh, the word 20h after the tables at 1F94h), so a short string is padded
; with blanks (inferred); carry clear (formerly INIT_DATA_TEXT).
INIT_DATA_DEFAULT:	inc	word ptr ds:[INIT_MEMBER_COUNT]	;@0B779
	cmp	cx, 1	;@0B77D
	jne	@@1	;@0B780
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0B782
	je	@@2	;@0B788
@@1:	call	INIT_COPY_VALUE	;@0B78A
	clc	;@0B78D
	ret	;@0B78E
@@2:	push	ss	;@0B78F
	pop	es	;@0B790
	mov	di, DATA_VALUE_HANDLERS+5Ah	;@0B791
	jmp	@@1	;@0B794
; INIT_ADDRESS_VALUE: an address member given a value: INIT_ADDRESS when INIT_MEMBER_COUNT is not
; zero.
INIT_ADDRESS_VALUE:	cmp	word ptr ds:[INIT_MEMBER_COUNT], 0	;@0B796
	jne	INIT_ADDRESS	;@0B79B
	ret	;@0B79D
; EMIT_DUP_DEFAULTS, EMIT_STRUC_MEMBER, EMIT_UNION_MEMBER: entries emitted with their defaults
; only (no initializer is read). The table at 1FBCh (kinds as at 1F9Eh: EMIT_DUP_DEFAULTS,
; INIT_COPY_VALUE, INIT_RESERVED, INIT_ADDRESS, STOP_MEMBER_WALK) emits a DUP block's contents;
; EMIT_DUP_DEFAULTS, its entry for a nested DUP block, wraps them in NOTE_DUP_START (count AX:CX)
; and NOTE_DUP_END. The table at 1FC6h (INIT_UNION_DEFAULT's defaults for a nested data list)
; places each entry at its offset BX:DX from the instance start: EMIT_STRUC_MEMBER a DUP block,
; EMIT_UNION_MEMBER a nested list (then filled up to its end, STRUC_FILL_GAP), each only when it
; holds data (the table at 1FE4h) and after STRUC_FILL_GAP_2 (which reports a second non-null
; field of a union, 4Fh) (formerly EMIT_STRUC_DEFAULTS).
EMIT_DUP_DEFAULTS:	push	es	;@0B79E
	call	NOTE_DUP_START	;@0B79F
	pop	es	;@0B7A2
	mov	si, DATA_VALUE_HANDLERS+28h	;@0B7A3
	call	FOR_EACH_MEMBER	;@0B7A6
	call	NOTE_DUP_END	;@0B7A9
	clc	;@0B7AC
	ret	;@0B7AD
; INIT_RESERVED: a member of no value ("?"): CX bytes reserved (RESERVE_BYTES); carry clear to go
; on.
INIT_RESERVED:	mov	ax, cx	;@0B7AE
	call	RESERVE_BYTES	;@0B7B0
	clc	;@0B7B3
	ret	;@0B7B4
; INIT_ADDRESS: an address member: its offset BX:DX plus the instance start (DUP_REPEAT_COUNT) noted
; as a fixup.
INIT_ADDRESS:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]	;@0B7B5
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B7B9
	call	NOTE_ADDRESS_FIXUP	;@0B7BD
	clc	;@0B7C0
	ret	;@0B7C1
EMIT_UNION_MEMBER:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]	;@0B7C2
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B7C6
	mov	word ptr ds:[DATA_ITEM_COUNT], bx	;@0B7CA
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx	;@0B7CE
	push	es	;@0B7D2
	mov	si, DATA_VALUE_HANDLERS+50h	;@0B7D3
	call	FOR_EACH_MEMBER	;@0B7D6
	pop	es	;@0B7D9
	jae	EMIT_STRUC_MEMBER_RET	;@0B7DA
	call	STRUC_FILL_GAP_2	;@0B7DC
	jne	EMIT_STRUC_MEMBER_RET	;@0B7DF
	mov	si, DATA_VALUE_HANDLERS+28h	;@0B7E1
	call	FOR_EACH_MEMBER	;@0B7E4
	call	STRUC_FILL_GAP	;@0B7E7
	clc	;@0B7EA
	ret	;@0B7EB
EMIT_STRUC_MEMBER:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]	;@0B7EC
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B7F0
	mov	word ptr ds:[DATA_ITEM_COUNT], bx	;@0B7F4
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx	;@0B7F8
	push	es	;@0B7FC
	mov	si, DATA_VALUE_HANDLERS+50h	;@0B7FD
	call	FOR_EACH_MEMBER	;@0B800
	pop	es	;@0B803
	jae	EMIT_STRUC_MEMBER_RET	;@0B804
	call	STRUC_FILL_GAP_2	;@0B806
	jne	EMIT_STRUC_MEMBER_RET	;@0B809
	mov	si, DATA_VALUE_HANDLERS+28h	;@0B80B
	call	FOR_EACH_MEMBER	;@0B80E
	clc	;@0B811
; EMIT_STRUC_MEMBER_RET: return: the end of EMIT_STRUC_MEMBER, also taken by EMIT_STRUC_MEMBER and
; EMIT_UNION_MEMBER when the entry holds no data or STRUC_FILL_GAP_2 fails (formerly
; ERROR_STRUCT_OVERRIDE_RET).
EMIT_STRUC_MEMBER_RET:	ret	;@0B812
; SKIP_INIT_VALUE, SKIP_INIT_STRUC, SKIP_INIT_UNION: the tables at 1FD0h and 1FDAh: a member's value
; in the initializer passed over (a nested "<...>" too; "Need angle brackets for structure fill").
SKIP_INIT_VALUE:	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B813
	call	PARSE_OPERAND_2	;@0B817
	jne	@@1	;@0B81A
	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0B81C
@@1:	ret	;@0B820
SKIP_INIT_UNION:	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B821
	call	NEXT_TOKEN	;@0B825
	jne	@@7	;@0B828
	cmp	ax, word ptr ds:[SYM_GT]	; ">"	;@0B82A
	je	@@7	;@0B82E
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0B830
	je	@@7	;@0B834
	cmp	ax, word ptr ds:[SYM_QUESTION]	; "?"	;@0B836
	je	@@6	;@0B83A
	cmp	ax, word ptr ds:[SYM_LT]	; "<"	;@0B83C
	jne	@@1	;@0B840
	add	si, 2	;@0B842
	jmp	short @@2	;@0B845
@@1:	mov	cx, 4Dh	;@0B847
	call	ERROR_REPORT	;@0B84A
@@2:	mov	si, DATA_VALUE_HANDLERS+3Ch	;@0B84D
	call	FOR_EACH_MEMBER	;@0B850
	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B853
	call	NEXT_TOKEN	;@0B857
	jne	@@4	;@0B85A
	cmp	ax, word ptr ds:[SYM_GT]	; ">"	;@0B85C
	jne	@@3	;@0B860
	add	si, 2	;@0B862
	jmp	short @@7	;@0B865
@@3:	mov	cx, 52h	;@0B867
	jmp	short @@5	;@0B86A
@@4:	mov	cx, 9	;@0B86C
@@5:	call	ERROR_REPORT	;@0B86F
	jmp	short @@7	;@0B872
@@6:	add	si, 2	;@0B874
@@7:	call	NEXT_TOKEN	;@0B877
	jne	@@8	;@0B87A
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0B87C
	jne	@@8	;@0B880
	add	si, 2	;@0B882
@@8:	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0B885
; CONTINUE_MEMBER_WALK: a FOR_EACH_MEMBER routine that goes on to the next member (no carry).
CONTINUE_MEMBER_WALK:	clc	;@0B889
	ret	;@0B88A
SKIP_INIT_STRUC:	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B88B
	call	NEXT_TOKEN	;@0B88F
	jne	@@4	;@0B892
	cmp	ax, word ptr ds:[SYM_GT]	; ">"	;@0B894
	je	@@4	;@0B898
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0B89A
	je	@@4	;@0B89E
	cmp	ax, word ptr ds:[SYM_QUESTION]	; "?"	;@0B8A0
	je	@@1	;@0B8A4
	mov	si, DATA_VALUE_HANDLERS+3Ch	;@0B8A6
	call	FOR_EACH_MEMBER	;@0B8A9
	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B8AC
	jmp	short @@2	;@0B8B0
@@1:	add	si, 2	;@0B8B2
@@2:	call	NEXT_TOKEN	;@0B8B5
	jne	@@3	;@0B8B8
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0B8BA
	jne	@@3	;@0B8BE
	add	si, 2	;@0B8C0
@@3:	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0B8C3
	clc	;@0B8C7
@@4:	ret	;@0B8C8
; STRUC_HAS_DATA: the table at 1FE4h: carry when a member holds data (a nested structure asks its
; own members).
STRUC_HAS_DATA:	mov	si, DATA_VALUE_HANDLERS+50h	;@0B8C9
	jmp	FOR_EACH_MEMBER	;@0B8CC
; MEMBER_HAS_DATA, MEMBER_HAS_NO_DATA: STRUC_HAS_DATA's answers for one member.
MEMBER_HAS_DATA:	stc	;@0B8CF
	ret	;@0B8D0
MEMBER_HAS_NO_DATA:	clc	;@0B8D1
	ret	;@0B8D2
	db	0	; a 0 to an even address: TLINK's fill before a word-aligned segment piece, so likely a boundary of Borland's modules (inferred)	;@0B8D3
; INS_CWDE: the CWDE instruction.
INS_CWDE:	mov	al, 98h	;@0B8D4
	jmp	short ENC_386_NO_OPERANDS	;@0B8D6
; INS_CMPSD: the CMPSD instruction.
INS_CMPSD:	mov	al, 0A7h	;@0B8D8
	jmp	short ENC_386_NO_OPERANDS	;@0B8DA
; INS_CDQ: the CDQ instruction.
INS_CDQ:	mov	al, 99h	;@0B8DC
	jmp	short ENC_386_NO_OPERANDS	;@0B8DE
; INS_INSD: the INSD instruction.
INS_INSD:	mov	al, 6Dh	;@0B8E0
	jmp	short ENC_386_NO_OPERANDS	;@0B8E2
; INS_IRETD: the IRETD instruction.
INS_IRETD:	mov	al, 0CFh	;@0B8E4
	jmp	short ENC_386_NO_OPERANDS	;@0B8E6
; INS_LODSD: the LODSD instruction.
INS_LODSD:	mov	al, 0ADh	;@0B8E8
	jmp	short ENC_386_NO_OPERANDS	;@0B8EA
; INS_MOVSD: the MOVSD instruction.
INS_MOVSD:	mov	al, 0A5h	;@0B8EC
	jmp	short ENC_386_NO_OPERANDS	;@0B8EE
; INS_OUTSD: the OUTSD instruction.
INS_OUTSD:	mov	al, 6Fh	;@0B8F0
	jmp	short ENC_386_NO_OPERANDS	;@0B8F2
; INS_POPAD: the POPAD instruction.
INS_POPAD:	mov	al, 61h	;@0B8F4
	jmp	short ENC_386_NO_OPERANDS	;@0B8F6
; INS_POPFD: the POPFD instruction.
INS_POPFD:	mov	al, 9Dh	;@0B8F8
	jmp	short ENC_386_NO_OPERANDS	;@0B8FA
; INS_PUSHAD: the PUSHAD instruction.
INS_PUSHAD:	mov	al, 60h	;@0B8FC
	jmp	short ENC_386_NO_OPERANDS	;@0B8FE
; INS_PUSHFD: the PUSHFD instruction.
INS_PUSHFD:	mov	al, 9Ch	;@0B900
	jmp	short ENC_386_NO_OPERANDS	;@0B902
; INS_SCASD: the SCASD instruction.
INS_SCASD:	mov	al, 0AFh	;@0B904
	jmp	short ENC_386_NO_OPERANDS	;@0B906
; INS_LEAVED: the LEAVED instruction.
INS_LEAVED:	mov	al, 0C9h	;@0B908
	jmp	short ENC_386_NO_OPERANDS	;@0B90A
; INS_STOSD: the STOSD instruction.
INS_STOSD:	mov	al, 0ABh	;@0B90C
; ENC_386_NO_OPERANDS: the encoder of the 386 instructions without operands: CDQ, CMPSD, CWDE,
; INSD, IRETD, LEAVED, LODSD, MOVSD, OUTSD, POPAD, POPFD, PUSHAD, PUSHFD, SCASD and STOSD (AL the
; opcode, kept in ENCODER_CODE): after EMIT_PENDING_PROLOG, ENC_386_NO_OPERANDS_BODY, or
; ERROR_PROCESSOR when .386 is not on (MODE_FLAGS bit 8).
ENC_386_NO_OPERANDS:	mov	byte ptr ds:[ENCODER_CODE], al	;@0B90E
	call	EMIT_PENDING_PROLOG	;@0B911
	jne	ENC_386_NO_OPERANDS_SKIP	;@0B914
	test	word ptr ds:[MODE_FLAGS], 8	;@0B916
	je	ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR	;@0B91C
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0B91E
	call	ENC_386_NO_OPERANDS_BODY	;@0B922
	jmp	END_OF_STATEMENT	;@0B925
; ENC_386_NO_OPERANDS_SKIP: skip the rest of the line: a jump island placed after ENC_386_NO_OPERANDS.
ENC_386_NO_OPERANDS_SKIP:	jmp	SKIP_REST_OF_LINE	;@0B928
; ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after ENC_386_NO_OPERANDS.
ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0B92B
; INS_LSS: the LSS instruction.
INS_LSS:	mov	al, 0B2h	;@0B92E
	jmp	short ENC_LOAD_FAR_386	;@0B930
; INS_LFS: the LFS instruction.
INS_LFS:	mov	al, 0B4h	;@0B932
	jmp	short ENC_LOAD_FAR_386	;@0B934
; INS_LGS: the LGS instruction.
INS_LGS:	mov	al, 0B5h	;@0B936
; ENC_LOAD_FAR_386: the encoder of the loads of a far pointer into FS, GS or SS: LFS, LGS and
; LSS.
ENC_LOAD_FAR_386:	mov	byte ptr ds:[ENCODER_CODE], al	;@0B938
	call	EMIT_PENDING_PROLOG	;@0B93B
	jne	ENC_386_NO_OPERANDS_SKIP	;@0B93E
	test	word ptr ds:[MODE_FLAGS], 8	;@0B940
	je	ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR	;@0B946
	call	PARSE_TWO_OPERANDS	;@0B948
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0B94B
	call	ENC_LOAD_FAR_386_BODY	;@0B94F
	jmp	END_OF_STATEMENT	;@0B952
; INS_BT: the BT instruction.
INS_BT:	mov	al, 20h	;@0B955
	jmp	short ENC_BIT_TEST	;@0B957
; INS_BTC: the BTC instruction.
INS_BTC:	mov	al, 38h	;@0B959
	jmp	short ENC_BIT_TEST	;@0B95B
; INS_BTR: the BTR instruction.
INS_BTR:	mov	al, 30h	;@0B95D
	jmp	short ENC_BIT_TEST	;@0B95F
; INS_BTS: the BTS instruction.
INS_BTS:	mov	al, 28h	;@0B961
; ENC_BIT_TEST: the encoder of the bit tests: BT, BTC, BTR and BTS.
ENC_BIT_TEST:	mov	byte ptr ds:[ENCODER_CODE], al	;@0B963
	call	EMIT_PENDING_PROLOG	;@0B966
	jne	ENC_386_NO_OPERANDS_SKIP	;@0B969
	test	word ptr ds:[MODE_FLAGS], 8	;@0B96B
	je	ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR	;@0B971
	call	PARSE_TWO_OPERANDS	;@0B973
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0B976
	call	ENC_BIT_TEST_BODY	;@0B97A
	jmp	END_OF_STATEMENT	;@0B97D
; INS_BSF: the BSF instruction.
INS_BSF:	mov	al, 0BCh	;@0B980
	jmp	short ENC_BIT_SCAN	;@0B982
; INS_BSR: the BSR instruction.
INS_BSR:	mov	al, 0BDh	;@0B984
; ENC_BIT_SCAN: the encoder of the bit scans: BSF and BSR.
ENC_BIT_SCAN:	mov	byte ptr ds:[ENCODER_CODE], al	;@0B986
	call	EMIT_PENDING_PROLOG	;@0B989
	jne	ENC_386_NO_OPERANDS_SKIP	;@0B98C
	test	word ptr ds:[MODE_FLAGS], 8	;@0B98E
	je	ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR	;@0B994
	call	PARSE_TWO_OPERANDS	;@0B996
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0B999
	call	ENC_BIT_SCAN_BODY	;@0B99D
	jmp	END_OF_STATEMENT	;@0B9A0
; INS_MOVSX: the MOVSX instruction.
INS_MOVSX:	mov	al, 0BEh	;@0B9A3
	jmp	short ENC_MOVE_EXTEND	;@0B9A5
; INS_MOVZX: the MOVZX instruction.
INS_MOVZX:	mov	al, 0B6h	;@0B9A7
; ENC_MOVE_EXTEND: the encoder of the moves with sign or zero extension: MOVSX and MOVZX.
ENC_MOVE_EXTEND:	mov	byte ptr ds:[ENCODER_CODE], al	;@0B9A9
	call	EMIT_PENDING_PROLOG	;@0B9AC
	jne	ENC_DOUBLE_SHIFT_SKIP	;@0B9AF
	test	word ptr ds:[MODE_FLAGS], 8	;@0B9B1
	je	ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR	;@0B9B7
	call	PARSE_TWO_OPERANDS	;@0B9B9
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0B9BC
	call	ENC_MOVE_EXTEND_BODY	;@0B9C0
	jmp	END_OF_STATEMENT	;@0B9C3
; INS_SHLD: the SHLD instruction.
INS_SHLD:	mov	al, 0A4h	;@0B9C6
	jmp	short ENC_DOUBLE_SHIFT	;@0B9C8
; INS_SHRD: the SHRD instruction.
INS_SHRD:	mov	al, 0ACh	;@0B9CA
; ENC_DOUBLE_SHIFT: the encoder of the double-precision shifts: SHLD and SHRD.
ENC_DOUBLE_SHIFT:	mov	byte ptr ds:[ENCODER_CODE], al	;@0B9CC
	call	EMIT_PENDING_PROLOG	;@0B9CF
	jne	ENC_DOUBLE_SHIFT_SKIP	;@0B9D2
	test	word ptr ds:[MODE_FLAGS], 8	;@0B9D4
	je	ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR	;@0B9DA
	call	PARSE_THREE_OPERANDS	;@0B9DC
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0B9DF
	call	ENC_DOUBLE_SHIFT_BODY_2	;@0B9E3
	jmp	END_OF_STATEMENT	;@0B9E6
; ENC_DOUBLE_SHIFT_SKIP: skip the rest of the line: a jump island placed after ENC_DOUBLE_SHIFT.
ENC_DOUBLE_SHIFT_SKIP:	jmp	SKIP_REST_OF_LINE	;@0B9E9
; ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after ENC_DOUBLE_SHIFT.
ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0B9EC
; INS_SETA: the SETA and SETNBE instructions.
INS_SETA:	mov	al, 97h	;@0B9EF
	jmp	short ENC_SETCC	;@0B9F1
; INS_SETAE: the SETAE, SETNB and SETNC instructions.
INS_SETAE:	mov	al, 93h	;@0B9F3
	jmp	short ENC_SETCC	;@0B9F5
; INS_SETB: the SETB, SETC and SETNAE instructions.
INS_SETB:	mov	al, 92h	;@0B9F7
	jmp	short ENC_SETCC	;@0B9F9
; INS_SETBE: the SETBE and SETNA instructions.
INS_SETBE:	mov	al, 96h	;@0B9FB
	jmp	short ENC_SETCC	;@0B9FD
; INS_SETE: the SETE and SETZ instructions.
INS_SETE:	mov	al, 94h	;@0B9FF
	jmp	short ENC_SETCC	;@0BA01
; INS_SETG: the SETG and SETNLE instructions.
INS_SETG:	mov	al, 9Fh	;@0BA03
	jmp	short ENC_SETCC	;@0BA05
; INS_SETGE: the SETGE and SETNL instructions.
INS_SETGE:	mov	al, 9Dh	;@0BA07
	jmp	short ENC_SETCC	;@0BA09
; INS_SETL: the SETL and SETNGE instructions.
INS_SETL:	mov	al, 9Ch	;@0BA0B
	jmp	short ENC_SETCC	;@0BA0D
; INS_SETLE: the SETLE and SETNG instructions.
INS_SETLE:	mov	al, 9Eh	;@0BA0F
	jmp	short ENC_SETCC	;@0BA11
; INS_SETNE: the SETNE and SETNZ instructions.
INS_SETNE:	mov	al, 95h	;@0BA13
	jmp	short ENC_SETCC	;@0BA15
; INS_SETNO: the SETNO instruction.
INS_SETNO:	mov	al, 91h	;@0BA17
	jmp	short ENC_SETCC	;@0BA19
; INS_SETNP: the SETNP and SETPO instructions.
INS_SETNP:	mov	al, 9Bh	;@0BA1B
	jmp	short ENC_SETCC	;@0BA1D
; INS_SETNS: the SETNS instruction.
INS_SETNS:	mov	al, 99h	;@0BA1F
	jmp	short ENC_SETCC	;@0BA21
; INS_SETO: the SETO instruction.
INS_SETO:	mov	al, 90h	;@0BA23
	jmp	short ENC_SETCC	;@0BA25
; INS_SETP: the SETP and SETPE instructions.
INS_SETP:	mov	al, 9Ah	;@0BA27
	jmp	short ENC_SETCC	;@0BA29
; INS_SETS: the SETS instruction.
INS_SETS:	mov	al, 98h	;@0BA2B
; ENC_SETCC: the encoder of the byte sets on condition: SETA, SETAE, SETB, SETBE, SETE, SETG,
; SETGE, SETL, SETLE, SETNE, SETNO, SETNP, SETNS, SETO, SETP and SETS.
ENC_SETCC:	mov	byte ptr ds:[ENCODER_CODE], al	;@0BA2D
	call	EMIT_PENDING_PROLOG	;@0BA30
	jne	ENC_DOUBLE_SHIFT_SKIP	;@0BA33
	test	word ptr ds:[MODE_FLAGS], 8	;@0BA35
	je	ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR	;@0BA3B
	call	NEED_OPERAND	;@0BA3D
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0BA40
	call	ENC_SETCC_BODY	;@0BA44
	jmp	END_OF_STATEMENT	;@0BA47
; INS_JECXZ: the JECXZ instruction.
INS_JECXZ:	mov	al, 0E3h	;@0BA4A
	jmp	short ENC_LOOP_32	;@0BA4C
; INS_LOOPD: the LOOPD instruction.
INS_LOOPD:	mov	al, 0E2h	;@0BA4E
	jmp	short ENC_LOOP_32	;@0BA50
; INS_LOOPDE: the LOOPDE and LOOPDZ instructions.
INS_LOOPDE:	mov	al, 0E1h	;@0BA52
	jmp	short ENC_LOOP_32	;@0BA54
; INS_LOOPDNE: the LOOPDNE and LOOPDNZ instructions.
INS_LOOPDNE:	mov	al, 0E0h	;@0BA56
; ENC_LOOP_32: the encoder of the 32-bit-count loops and jumps: JECXZ, LOOPD, LOOPDE and
; LOOPDNE.
ENC_LOOP_32:	mov	byte ptr ds:[ENCODER_CODE], al	;@0BA58
	call	EMIT_PENDING_PROLOG	;@0BA5B
	jne	ENC_DOUBLE_SHIFT_SKIP	;@0BA5E
	test	word ptr ds:[MODE_FLAGS], 8	;@0BA60
	je	ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR	;@0BA66
	call	NEED_OPERAND	;@0BA68
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0BA6B
	call	ENC_LOOP_32_BODY	;@0BA6F
	jmp	END_OF_STATEMENT	;@0BA72
; INS_BSWAP: the BSWAP instruction.
INS_BSWAP:	call	EMIT_PENDING_PROLOG	;@0BA75
	jne	INS_CLTS_SKIP	;@0BA78
	test	word ptr ds:[MODE_FLAGS], 10h	;@0BA7A
	je	INS_CLTS_TO_ERROR_PROCESSOR	;@0BA80
	call	NEED_OPERAND	;@0BA82
	call	ENC_BSWAP	;@0BA85
	jmp	END_OF_STATEMENT	;@0BA88
; INS_XADD: the XADD instruction.
INS_XADD:	mov	al, 0C0h	;@0BA8B
	jmp	short ENC_EXCHANGE_ADD	;@0BA8D
; INS_CMPXCHG: the CMPXCHG instruction.
INS_CMPXCHG:	mov	al, 0A6h	;@0BA8F
; ENC_EXCHANGE_ADD: the encoder of the 486 exchange instructions: CMPXCHG and XADD.
ENC_EXCHANGE_ADD:	mov	byte ptr ds:[ENCODER_CODE], al	;@0BA91
	call	EMIT_PENDING_PROLOG	;@0BA94
	jne	INS_CLTS_SKIP	;@0BA97
	test	word ptr ds:[MODE_FLAGS], 10h	;@0BA99
	je	INS_CLTS_TO_ERROR_PROCESSOR	;@0BA9F
	call	PARSE_TWO_OPERANDS	;@0BAA1
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0BAA4
	call	ENC_EXCHANGE_ADD_BODY	;@0BAA8
	jmp	END_OF_STATEMENT	;@0BAAB
; INS_ARPL: the ARPL instruction.
INS_ARPL:	call	EMIT_PENDING_PROLOG	;@0BAAE
	jne	INS_CLTS_SKIP	;@0BAB1
	test	word ptr ds:[MODE_FLAGS], 80h	;@0BAB3
	je	INS_CLTS_TO_ERROR_PROCESSOR	;@0BAB9
	call	PARSE_TWO_OPERANDS	;@0BABB
	push	es	;@0BABE
	mov	es, ax	;@0BABF
	pop	ax	;@0BAC1
	mov	cl, 63h	;@0BAC2
	call	INS_ARPL_BODY	;@0BAC4
	jmp	END_OF_STATEMENT	;@0BAC7
; INS_CLTS: the CLTS instruction.
INS_CLTS:	call	EMIT_PENDING_PROLOG	;@0BACA
	jne	INS_CLTS_SKIP	;@0BACD
	test	word ptr ds:[MODE_FLAGS], 80h	;@0BACF
	je	INS_CLTS_TO_ERROR_PROCESSOR	;@0BAD5
	mov	cx, 60Fh	;@0BAD7
	call	EMIT_OPCODES_CL_CH	;@0BADA
	jmp	END_OF_STATEMENT	;@0BADD
; INS_CLTS_SKIP: skip the rest of the line: a jump island placed after INS_CLTS.
INS_CLTS_SKIP:	jmp	SKIP_REST_OF_LINE	;@0BAE0
; INS_CLTS_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after INS_CLTS.
INS_CLTS_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0BAE3
; INS_LAR: the LAR instruction.
INS_LAR:	mov	al, 2	;@0BAE6
	jmp	short ENC_LOAD_ACCESS	;@0BAE8
; INS_LSL: the LSL instruction.
INS_LSL:	mov	al, 3	;@0BAEA
; ENC_LOAD_ACCESS: the encoder of the access-rights and segment-limit loads: LAR and LSL.
ENC_LOAD_ACCESS:	mov	byte ptr ds:[ENCODER_CODE], al	;@0BAEC
	call	EMIT_PENDING_PROLOG	;@0BAEF
	jne	INS_CLTS_SKIP	;@0BAF2
	test	word ptr ds:[MODE_FLAGS], 80h	;@0BAF4
	je	INS_CLTS_TO_ERROR_PROCESSOR	;@0BAFA
	call	PARSE_TWO_OPERANDS	;@0BAFC
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0BAFF
	call	ENC_LOAD_ACCESS_BODY	;@0BB03
	jmp	END_OF_STATEMENT	;@0BB06
; INS_LGDT: the LGDT instruction.
INS_LGDT:	mov	al, 10h	;@0BB09
	jmp	short ENC_DESCRIPTOR_TABLE	;@0BB0B
; INS_LIDT: the LIDT instruction.
INS_LIDT:	mov	al, 18h	;@0BB0D
	jmp	short ENC_DESCRIPTOR_TABLE	;@0BB0F
; INS_SGDT: the SGDT instruction.
INS_SGDT:	mov	al, 0	;@0BB11
	jmp	short ENC_DESCRIPTOR_TABLE	;@0BB13
; INS_SIDT: the SIDT instruction.
INS_SIDT:	mov	al, 8	;@0BB15
; ENC_DESCRIPTOR_TABLE: the encoder of the descriptor-table register loads and stores: LGDT,
; LIDT, SGDT and SIDT.
ENC_DESCRIPTOR_TABLE:	mov	ah, 1	;@0BB17
	mov	word ptr ds:[ENCODER_CODE], ax	;@0BB19
	call	EMIT_PENDING_PROLOG	;@0BB1C
	jne	INS_CLTS_SKIP	;@0BB1F
	test	word ptr ds:[MODE_FLAGS], 80h	;@0BB21
	je	INS_CLTS_TO_ERROR_PROCESSOR	;@0BB27
	call	NEED_OPERAND	;@0BB29
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0BB2C
	call	ENC_DESCRIPTOR_TABLE_BODY	;@0BB30
	jmp	END_OF_STATEMENT	;@0BB33
; INS_LLDT: the LLDT instruction.
INS_LLDT:	mov	al, 10h	;@0BB36
	jmp	short ENC_SYSTEM_SEGMENT	;@0BB38
; INS_LMSW: the LMSW instruction.
INS_LMSW:	mov	al, 30h	;@0BB3A
	jmp	short ENC_MACHINE_STATUS	;@0BB3C
; INS_LTR: the LTR instruction.
INS_LTR:	mov	al, 18h	;@0BB3E
	jmp	short ENC_SYSTEM_SEGMENT	;@0BB40
; INS_SLDT: the SLDT instruction.
INS_SLDT:	mov	al, 0	;@0BB42
	jmp	short ENC_SYSTEM_SEGMENT	;@0BB44
; INS_SMSW: the SMSW instruction.
INS_SMSW:	mov	al, 20h	;@0BB46
	jmp	short ENC_MACHINE_STATUS	;@0BB48
; INS_STR: the STR instruction.
INS_STR:	mov	al, 8	;@0BB4A
	jmp	short ENC_SYSTEM_SEGMENT	;@0BB4C
; INS_VERR: the VERR instruction.
INS_VERR:	mov	al, 20h	;@0BB4E
	jmp	short ENC_SYSTEM_SEGMENT	;@0BB50
; INS_VERW: the VERW instruction.
INS_VERW:	mov	al, 28h	;@0BB52
; ENC_SYSTEM_SEGMENT: the encoder of the system segment instructions: LLDT, LTR, SLDT, STR,
; VERR and VERW.
ENC_SYSTEM_SEGMENT:	xor	ah, ah	;@0BB54
	jmp	short ENC_SYSTEM_SEGMENT_BODY	;@0BB56
; ENC_MACHINE_STATUS: the encoder of the machine status word instructions: LMSW and SMSW.
ENC_MACHINE_STATUS:	mov	ah, 1	;@0BB58
; ENC_SYSTEM_SEGMENT_BODY: the common tail of ENC_SYSTEM_SEGMENT and ENC_MACHINE_STATUS: AX (AL =
; the reg field, AH = 0 for opcode 0F 00 or 1 for 0F 01) saved in ENCODER_CODE; needs privileged
; instructions (MODE_FLAGS 80h, else ERROR_PROCESSOR) and an operand, then
; ENC_SYSTEM_SEGMENT_BODY_2 with CX = ENCODER_CODE.
ENC_SYSTEM_SEGMENT_BODY:	mov	word ptr ds:[ENCODER_CODE], ax	;@0BB5A
	call	EMIT_PENDING_PROLOG	;@0BB5D
	jne	INS_INVLPG_SKIP	;@0BB60
	test	word ptr ds:[MODE_FLAGS], 80h	;@0BB62
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0BB68
	call	NEED_OPERAND	;@0BB6A
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0BB6D
	call	ENC_SYSTEM_SEGMENT_BODY_2	;@0BB71
	jmp	END_OF_STATEMENT	;@0BB74
; INS_INVD: the INVD instruction.
INS_INVD:	mov	al, 8	;@0BB77
	jmp	short ENC_CACHE	;@0BB79
; INS_WBINVD: the WBINVD instruction.
INS_WBINVD:	mov	al, 9	;@0BB7B
; ENC_CACHE: the encoder of the 486 cache instructions: INVD and WBINVD.
ENC_CACHE:	mov	ah, al	;@0BB7D
	mov	al, 0Fh	;@0BB7F
	mov	word ptr ds:[ENCODER_CODE], ax	;@0BB81
	call	EMIT_PENDING_PROLOG	;@0BB84
	jne	INS_INVLPG_SKIP	;@0BB87
	test	word ptr ds:[MODE_FLAGS], 10h	;@0BB89
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0BB8F
	test	word ptr ds:[MODE_FLAGS], 80h	;@0BB91
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0BB97
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0BB99
	call	EMIT_OPCODES_CL_CH	;@0BB9D
	jmp	END_OF_STATEMENT	;@0BBA0
; INS_INVLPG: the INVLPG instruction.
INS_INVLPG:	call	EMIT_PENDING_PROLOG	;@0BBA3
	jne	INS_INVLPG_SKIP	;@0BBA6
	test	word ptr ds:[MODE_FLAGS], 10h	;@0BBA8
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0BBAE
	test	word ptr ds:[MODE_FLAGS], 80h	;@0BBB0
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0BBB6
	call	NEED_OPERAND	;@0BBB8
	call	ENC_INVLPG	;@0BBBB
	jmp	END_OF_STATEMENT	;@0BBBE
; INS_INVLPG_SKIP: skip the rest of the line: a jump island placed after INS_INVLPG.
INS_INVLPG_SKIP:	jmp	SKIP_REST_OF_LINE	;@0BBC1
; INS_INVLPG_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after INS_INVLPG.
INS_INVLPG_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0BBC4
; INS_BOUND: the BOUND instruction.
INS_BOUND:	call	EMIT_PENDING_PROLOG	;@0BBC7
	jne	INS_INVLPG_SKIP	;@0BBCA
	test	word ptr ds:[MODE_FLAGS], 2	;@0BBCC
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0BBD2
	call	PARSE_TWO_OPERANDS	;@0BBD4
	mov	cl, 62h	;@0BBD7
	call	ENC_BOUND	;@0BBD9
	jmp	END_OF_STATEMENT	;@0BBDC
; INS_ENTER: the ENTER instruction.
INS_ENTER:	call	EMIT_PENDING_PROLOG	;@0BBDF
	jne	INS_INVLPG_SKIP	;@0BBE2
	test	word ptr ds:[MODE_FLAGS], 2	;@0BBE4
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0BBEA
	call	PARSE_TWO_OPERANDS	;@0BBEC
	call	ENC_ENTER	;@0BBEF
	jmp	END_OF_STATEMENT	;@0BBF2
; INS_ENTERW: the ENTERW instruction.
INS_ENTERW:	call	EMIT_PENDING_PROLOG	;@0BBF5
	jne	INS_INVLPG_SKIP	;@0BBF8
	call	PARSE_TWO_OPERANDS	;@0BBFA
	call	ENC_ENTERW	;@0BBFD
	jmp	END_OF_STATEMENT	;@0BC00
; INS_ENTERD: the ENTERD instruction.
INS_ENTERD:	call	EMIT_PENDING_PROLOG	;@0BC03
	jne	INS_INVLPG_SKIP	;@0BC06
	test	word ptr ds:[MODE_FLAGS], 8	;@0BC08
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0BC0E
	call	PARSE_TWO_OPERANDS	;@0BC10
	call	ENC_ENTERD	;@0BC13
	jmp	END_OF_STATEMENT	;@0BC16
; INS_INS: the INS instruction.
INS_INS:	call	EMIT_PENDING_PROLOG	;@0BC19
	jne	INS_INVLPG_SKIP	;@0BC1C
	test	word ptr ds:[MODE_FLAGS], 2	;@0BC1E
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0BC24
	call	DEFAULT_SEG_ES	;@0BC26
	call	PARSE_TWO_OPERANDS	;@0BC29
	mov	cl, 6Ch	;@0BC2C
	call	ENC_INS	;@0BC2E
	call	DEFAULT_SEG_DS	;@0BC31
	jmp	END_OF_STATEMENT	;@0BC34
; INS_OUTS: the OUTS instruction.
INS_OUTS:	call	EMIT_PENDING_PROLOG	;@0BC37
	jne	INS_INVLPG_SKIP	;@0BC3A
	test	word ptr ds:[MODE_FLAGS], 2	;@0BC3C
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0BC42
	call	PARSE_TWO_OPERANDS	;@0BC44
	push	es	;@0BC47
	mov	es, ax	;@0BC48
	pop	ax	;@0BC4A
	mov	cl, 6Eh	;@0BC4B
	call	ENC_INS	;@0BC4D
	jmp	END_OF_STATEMENT	;@0BC50
; INS_INSB: the INSB instruction.
INS_INSB:	mov	al, 6Ch	;@0BC53
	jmp	short ENC_186_NO_OPERANDS	;@0BC55
; INS_OUTSB: the OUTSB instruction.
INS_OUTSB:	mov	al, 6Eh	;@0BC57
	jmp	short ENC_186_NO_OPERANDS	;@0BC59
; INS_LEAVE: the LEAVE instruction.
INS_LEAVE:	mov	al, 0C9h	;@0BC5B
; ENC_186_NO_OPERANDS: the encoder of the 186 instructions without operands (byte forms):
; INSB, LEAVE and OUTSB.
ENC_186_NO_OPERANDS:	mov	byte ptr ds:[ENCODER_CODE], al	;@0BC5D
	call	EMIT_PENDING_PROLOG	;@0BC60
	jne	ENC_FPU_BCD_SKIP	;@0BC63
	test	word ptr ds:[MODE_FLAGS], 2	;@0BC65
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR	;@0BC6B
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0BC6D
	call	EMIT_OPCODE_CL	;@0BC71
	jmp	END_OF_STATEMENT	;@0BC74
; INS_PUSHA: the PUSHA instruction.
INS_PUSHA:	mov	al, 60h	;@0BC77
	jmp	short ENC_186_NO_OPERANDS_W	;@0BC79
; INS_POPA: the POPA instruction.
INS_POPA:	mov	al, 61h	;@0BC7B
	jmp	short ENC_186_NO_OPERANDS_W	;@0BC7D
; INS_INSW: the INSW instruction.
INS_INSW:	mov	al, 6Dh	;@0BC7F
	jmp	short ENC_186_NO_OPERANDS_W	;@0BC81
; INS_OUTSW: the OUTSW instruction.
INS_OUTSW:	mov	al, 6Fh	;@0BC83
; ENC_186_NO_OPERANDS_W: the encoder of the 186 instructions without operands (word forms):
; INSW, OUTSW, POPA and PUSHA.
ENC_186_NO_OPERANDS_W:	mov	byte ptr ds:[ENCODER_CODE], al	;@0BC85
	call	EMIT_PENDING_PROLOG	;@0BC88
	jne	ENC_FPU_BCD_SKIP	;@0BC8B
	test	word ptr ds:[MODE_FLAGS], 2	;@0BC8D
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR	;@0BC93
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0BC95
	call	ENC_NO_OPERANDS_W_BODY	;@0BC99
	jmp	END_OF_STATEMENT	;@0BC9C
; INS_FBLD: the FBLD instruction.
INS_FBLD:	mov	al, 20h	;@0BC9F
	jmp	short ENC_FPU_BCD	;@0BCA1
; INS_FBSTP: the FBSTP instruction.
INS_FBSTP:	mov	al, 30h	;@0BCA3
; ENC_FPU_BCD: the encoder of the packed-BCD loads and stores: FBLD and FBSTP.
ENC_FPU_BCD:	mov	byte ptr ds:[ENCODER_CODE], al	;@0BCA5
	call	EMIT_PENDING_PROLOG	;@0BCA8
	jne	ENC_FPU_BCD_SKIP	;@0BCAB
	test	word ptr ds:[MODE_FLAGS], 100h	;@0BCAD
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR	;@0BCB3
	call	NEED_OPERAND	;@0BCB5
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0BCB8
	mov	ch, 0DFh	;@0BCBC
	call	FPU_TBYTE_OPERAND	;@0BCBE
	jmp	END_OF_STATEMENT	;@0BCC1
; ENC_FPU_BCD_SKIP: skip the rest of the line: a jump island placed after ENC_FPU_BCD.
ENC_FPU_BCD_SKIP:	jmp	SKIP_REST_OF_LINE	;@0BCC4
; ENC_FPU_BCD_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after ENC_FPU_BCD.
ENC_FPU_BCD_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0BCC7
; INS_FWAIT: the FWAIT instruction.
INS_FWAIT:	call	EMIT_PENDING_PROLOG	;@0BCCA
	jne	ENC_FPU_BCD_SKIP	;@0BCCD
	test	word ptr ds:[MODE_FLAGS], 100h	;@0BCCF
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR	;@0BCD5
	call	EMIT_FWAIT	;@0BCD7
	jmp	END_OF_STATEMENT	;@0BCDA
; INS_FLD: the FLD instruction.
INS_FLD:	mov	ax, 28h	;@0BCDD
	jmp	short ENC_FPU_LOAD_STORE	;@0BCE0
; INS_FSTP: the FSTP instruction.
INS_FSTP:	mov	ax, 1838h	;@0BCE2
; ENC_FPU_LOAD_STORE: the encoder of the real loads and stores: FLD and FSTP.
ENC_FPU_LOAD_STORE:	mov	word ptr ds:[ENCODER_CODE], ax	;@0BCE5
	call	EMIT_PENDING_PROLOG	;@0BCE8
	jne	ENC_FPU_BCD_SKIP	;@0BCEB
	test	word ptr ds:[MODE_FLAGS], 100h	;@0BCED
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR	;@0BCF3
	call	PARSE_ST	;@0BCF5
	je	@@1	;@0BCF8
	call	PARSE_OPERAND	;@0BCFA
	jne	@@3	;@0BCFD
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0BCFF
	call	FPU_LOAD_STORE_REAL	;@0BD03
	jmp	END_OF_STATEMENT	;@0BD06
@@1:	mov	ch, 0D9h	;@0BD09
	mov	cl, byte ptr ds:[ENCODER_CODE+1]	;@0BD0B
	and	cl, cl	;@0BD0F
	je	@@2	;@0BD11
	or	ch, 4	;@0BD13
@@2:	call	FPU_ONE_OPERAND	;@0BD16
	jmp	END_OF_STATEMENT	;@0BD19
@@3:	mov	cl, byte ptr ds:[ENCODER_CODE+1]	;@0BD1C
	mov	ch, 0D9h	;@0BD20
	and	cl, cl	;@0BD22
	je	@@4	;@0BD24
	or	ch, 4	;@0BD26
@@4:	or	cl, 0C1h	;@0BD29
	call	FPU_NO_OPERANDS_BODY	;@0BD2C
	jmp	END_OF_STATEMENT	;@0BD2F
; INS_FILD: the FILD instruction.
INS_FILD:	mov	ax, 28h	;@0BD32
	jmp	short ENC_FPU_INT_LOAD_STORE	;@0BD35
; INS_FISTP: the FISTP instruction.
INS_FISTP:	mov	ax, 1838h	;@0BD37
; ENC_FPU_INT_LOAD_STORE: the encoder of the integer loads and stores: FILD and FISTP.
ENC_FPU_INT_LOAD_STORE:	mov	word ptr ds:[ENCODER_CODE], ax	;@0BD3A
	call	EMIT_PENDING_PROLOG	;@0BD3D
	jne	ENC_FPU_INT_LOAD_STORE_SKIP	;@0BD40
	test	word ptr ds:[MODE_FLAGS], 100h	;@0BD42
	je	ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR	;@0BD48
	call	NEED_OPERAND	;@0BD4A
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0BD4D
	call	FPU_INTEGER_LOAD_STORE	;@0BD51
	jmp	END_OF_STATEMENT	;@0BD54
; ENC_FPU_INT_LOAD_STORE_SKIP: skip the rest of the line: a jump island placed after ENC_FPU_INT_LOAD_STORE.
ENC_FPU_INT_LOAD_STORE_SKIP:	jmp	SKIP_REST_OF_LINE	;@0BD57
; ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after ENC_FPU_INT_LOAD_STORE.
ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0BD5A
; INS_FLDENV: the FLDENV instruction.
INS_FLDENV:	mov	ax, 0D920h	;@0BD5D
	jmp	short ENC_FPU_ENVIRONMENT	;@0BD60
; INS_FRSTOR: the FRSTOR instruction.
INS_FRSTOR:	mov	ax, 0DD20h	;@0BD62
	jmp	short ENC_FPU_ENVIRONMENT	;@0BD65
; INS_FSAVE: the FSAVE instruction.
INS_FSAVE:	mov	ax, 0DD30h	;@0BD67
	jmp	short ENC_FPU_ENVIRONMENT	;@0BD6A
; INS_FSTENV: the FSTENV instruction.
INS_FSTENV:	mov	ax, 0D930h	;@0BD6C
; ENC_FPU_ENVIRONMENT: the encoder of the environment and state saves and restores: FLDENV,
; FRSTOR, FSAVE and FSTENV.
ENC_FPU_ENVIRONMENT:	mov	word ptr ds:[ENCODER_CODE], ax	;@0BD6F
	call	EMIT_PENDING_PROLOG	;@0BD72
	jne	ENC_FPU_INT_LOAD_STORE_SKIP	;@0BD75
	test	word ptr ds:[MODE_FLAGS], 100h	;@0BD77
	je	ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR	;@0BD7D
	call	NEED_OPERAND	;@0BD7F
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0BD82
	call	FPU_MEMORY_OPERAND	;@0BD86
	jmp	END_OF_STATEMENT	;@0BD89
; INS_FNSAVE: the FNSAVE instruction.
INS_FNSAVE:	mov	ax, 0DD30h	;@0BD8C
	jmp	short ENC_FPU_ENVIRONMENT_NW	;@0BD8F
; INS_FNSTENV: the FNSTENV instruction.
INS_FNSTENV:	mov	ax, 0D930h	;@0BD91
; ENC_FPU_ENVIRONMENT_NW: the encoder of the no-wait environment and state saves: FNSAVE and
; FNSTENV.
ENC_FPU_ENVIRONMENT_NW:	mov	word ptr ds:[ENCODER_CODE], ax	;@0BD94
	call	EMIT_PENDING_PROLOG	;@0BD97
	jne	ENC_FPU_INT_LOAD_STORE_SKIP	;@0BD9A
	test	word ptr ds:[MODE_FLAGS], 100h	;@0BD9C
	je	ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR	;@0BDA2
	call	NEED_OPERAND	;@0BDA4
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0BDA7
	call	FPU_MEMORY_NOWAIT	;@0BDAB
	jmp	END_OF_STATEMENT	;@0BDAE
; INS_FSTSW: the FSTSW instruction.
INS_FSTSW:	call	EMIT_PENDING_PROLOG	;@0BDB1
	jne	ENC_FPU_INT_LOAD_STORE_SKIP	;@0BDB4
	test	word ptr ds:[MODE_FLAGS], 100h	;@0BDB6
	je	ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR	;@0BDBC
	call	NEED_OPERAND	;@0BDBE
	mov	cx, 0DD38h	;@0BDC1
	call	ENC_FSTSW	;@0BDC4
	jmp	END_OF_STATEMENT	;@0BDC7
; INS_FLDCW: the FLDCW instruction.
INS_FLDCW:	mov	ax, 0D928h	;@0BDCA
	jmp	short ENC_FPU_CONTROL_WORD	;@0BDCD
; INS_FSTCW: the FSTCW instruction.
INS_FSTCW:	mov	ax, 0D938h	;@0BDCF
; ENC_FPU_CONTROL_WORD: the encoder of the control word loads and stores: FLDCW and FSTCW.
ENC_FPU_CONTROL_WORD:	mov	word ptr ds:[ENCODER_CODE], ax	;@0BDD2
	call	EMIT_PENDING_PROLOG	;@0BDD5
	jne	INS_FNSTCW_SKIP	;@0BDD8
	test	word ptr ds:[MODE_FLAGS], 100h	;@0BDDA
	je	INS_FNSTCW_TO_ERROR_PROCESSOR	;@0BDE0
	call	NEED_OPERAND	;@0BDE2
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0BDE5
	call	FPU_WORD_OPERAND	;@0BDE9
	jmp	END_OF_STATEMENT	;@0BDEC
; INS_FNSTSW: the FNSTSW instruction.
INS_FNSTSW:	call	EMIT_PENDING_PROLOG	;@0BDEF
	jne	INS_FNSTCW_SKIP	;@0BDF2
	test	word ptr ds:[MODE_FLAGS], 100h	;@0BDF4
	je	INS_FNSTCW_TO_ERROR_PROCESSOR	;@0BDFA
	call	NEED_OPERAND	;@0BDFC
	mov	cx, 0DD38h	;@0BDFF
	call	ENC_FNSTSW	;@0BE02
	jmp	END_OF_STATEMENT	;@0BE05
; INS_FNSTCW: the FNSTCW instruction.
INS_FNSTCW:	mov	ax, 0D938h	;@0BE08
	mov	word ptr ds:[ENCODER_CODE], ax	;@0BE0B
	call	EMIT_PENDING_PROLOG	;@0BE0E
	jne	INS_FNSTCW_SKIP	;@0BE11
	test	word ptr ds:[MODE_FLAGS], 100h	;@0BE13
	je	INS_FNSTCW_TO_ERROR_PROCESSOR	;@0BE19
	call	NEED_OPERAND	;@0BE1B
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0BE1E
	call	FPU_WORD_NOWAIT	;@0BE22
	jmp	END_OF_STATEMENT	;@0BE25
; INS_FNSTCW_SKIP: skip the rest of the line: a jump island placed after INS_FNSTCW.
INS_FNSTCW_SKIP:	jmp	SKIP_REST_OF_LINE	;@0BE28
; INS_FNSTCW_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after INS_FNSTCW.
INS_FNSTCW_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0BE2B
; INS_F2XM1: the F2XM1 instruction.
INS_F2XM1:	mov	ax, 0D9F0h	;@0BE2E
	jmp	ENC_FPU_NO_OPERANDS	;@0BE31
; INS_FABS: the FABS instruction.
INS_FABS:	mov	ax, 0D9E1h	;@0BE34
	jmp	ENC_FPU_NO_OPERANDS	;@0BE37
; INS_FCHS: the FCHS instruction.
INS_FCHS:	mov	ax, 0D9E0h	;@0BE3A
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE3D
; INS_FCLEX: the FCLEX instruction.
INS_FCLEX:	mov	ax, 0DBE2h	;@0BE3F
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE42
; INS_FDECSTP: the FDECSTP instruction.
INS_FDECSTP:	mov	ax, 0D9F6h	;@0BE44
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE47
; INS_FDISI: the FDISI instruction.
INS_FDISI:	mov	ax, 0DBE1h	;@0BE49
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE4C
; INS_FENI: the FENI instruction.
INS_FENI:	mov	ax, 0DBE0h	;@0BE4E
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE51
; INS_FINCSTP: the FINCSTP instruction.
INS_FINCSTP:	mov	ax, 0D9F7h	;@0BE53
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE56
; INS_FINIT: the FINIT instruction.
INS_FINIT:	mov	ax, 0DBE3h	;@0BE58
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE5B
; INS_FLD1: the FLD1 instruction.
INS_FLD1:	mov	ax, 0D9E8h	;@0BE5D
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE60
; INS_FLDL2E: the FLDL2E instruction.
INS_FLDL2E:	mov	ax, 0D9EAh	;@0BE62
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE65
; INS_FLDL2T: the FLDL2T instruction.
INS_FLDL2T:	mov	ax, 0D9E9h	;@0BE67
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE6A
; INS_FLDLG2: the FLDLG2 instruction.
INS_FLDLG2:	mov	ax, 0D9ECh	;@0BE6C
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE6F
; INS_FLDLN2: the FLDLN2 instruction.
INS_FLDLN2:	mov	ax, 0D9EDh	;@0BE71
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE74
; INS_FLDPI: the FLDPI instruction.
INS_FLDPI:	mov	ax, 0D9EBh	;@0BE76
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE79
; INS_FLDZ: the FLDZ instruction.
INS_FLDZ:	mov	ax, 0D9EEh	;@0BE7B
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE7E
; INS_FNOP: the FNOP instruction.
INS_FNOP:	mov	ax, 0D9D0h	;@0BE80
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE83
; INS_FPATAN: the FPATAN instruction.
INS_FPATAN:	mov	ax, 0D9F3h	;@0BE85
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE88
; INS_FPREM: the FPREM instruction.
INS_FPREM:	mov	ax, 0D9F8h	;@0BE8A
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE8D
; INS_FPTAN: the FPTAN instruction.
INS_FPTAN:	mov	ax, 0D9F2h	;@0BE8F
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE92
; INS_FRNDINT: the FRNDINT instruction.
INS_FRNDINT:	mov	ax, 0D9FCh	;@0BE94
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE97
; INS_FSCALE: the FSCALE instruction.
INS_FSCALE:	mov	ax, 0D9FDh	;@0BE99
	jmp	short ENC_FPU_NO_OPERANDS	;@0BE9C
; INS_FSQRT: the FSQRT instruction.
INS_FSQRT:	mov	ax, 0D9FAh	;@0BE9E
	jmp	short ENC_FPU_NO_OPERANDS	;@0BEA1
; INS_FTST: the FTST instruction.
INS_FTST:	mov	ax, 0D9E4h	;@0BEA3
	jmp	short ENC_FPU_NO_OPERANDS	;@0BEA6
; INS_FXAM: the FXAM instruction.
INS_FXAM:	mov	ax, 0D9E5h	;@0BEA8
	jmp	short ENC_FPU_NO_OPERANDS	;@0BEAB
; INS_FXTRACT: the FXTRACT instruction.
INS_FXTRACT:	mov	ax, 0D9F4h	;@0BEAD
	jmp	short ENC_FPU_NO_OPERANDS	;@0BEB0
; INS_FYL2X: the FYL2X instruction.
INS_FYL2X:	mov	ax, 0D9F1h	;@0BEB2
	jmp	short ENC_FPU_NO_OPERANDS	;@0BEB5
; INS_FYL2XP1: the FYL2XP1 instruction.
INS_FYL2XP1:	mov	ax, 0D9F9h	;@0BEB7
; ENC_FPU_NO_OPERANDS: the encoder of the coprocessor instructions without operands: F2XM1,
; FABS, FCHS, FCLEX, FDECSTP, FDISI, FENI, FINCSTP, FINIT, FLD1, FLDL2E, FLDL2T, FLDLG2,
; FLDLN2, FLDPI, FLDZ, FNOP, FPATAN, FPREM, FPTAN, FRNDINT, FSCALE, FSQRT, FTST, FXAM,
; FXTRACT, FYL2X and FYL2XP1.
ENC_FPU_NO_OPERANDS:	mov	word ptr ds:[ENCODER_CODE], ax	;@0BEBA
	call	EMIT_PENDING_PROLOG	;@0BEBD
	jne	INS_FSETPM_SKIP	;@0BEC0
	test	word ptr ds:[MODE_FLAGS], 100h	;@0BEC2
; ENC_FPU_NO_OPERANDS_TAIL: the common end of the coprocessor instructions without operands
; (ENC_FPU_NO_OPERANDS, ENC_387_NO_OPERANDS, INS_FSETPM), entered with the zero flag of the
; caller's MODE_FLAGS test of its coprocessor bit (100h 8087, 800h 387, 400h 287): zero goes to
; ERROR_PROCESSOR; else FPU_NO_OPERANDS_BODY emits the opcode bytes in ENCODER_CODE (CX).
; (formerly ENC_FSETPM).
ENC_FPU_NO_OPERANDS_TAIL:	je	INS_FSETPM_TO_ERROR_PROCESSOR	;@0BEC8
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0BECA
	call	FPU_NO_OPERANDS_BODY	;@0BECE
	jmp	END_OF_STATEMENT	;@0BED1
; INS_FPREM1: the FPREM1 instruction.
INS_FPREM1:	mov	ax, 0D9F5h	;@0BED4
	jmp	short ENC_387_NO_OPERANDS	;@0BED7
; INS_FCOS: the FCOS instruction.
INS_FCOS:	mov	ax, 0D9FFh	;@0BED9
	jmp	short ENC_387_NO_OPERANDS	;@0BEDC
; INS_FSIN: the FSIN instruction.
INS_FSIN:	mov	ax, 0D9FEh	;@0BEDE
	jmp	short ENC_387_NO_OPERANDS	;@0BEE1
; INS_FSINCOS: the FSINCOS instruction.
INS_FSINCOS:	mov	ax, 0D9FBh	;@0BEE3
	jmp	short ENC_387_NO_OPERANDS	;@0BEE6
; INS_FUCOMPP: the FUCOMPP instruction.
INS_FUCOMPP:	mov	ax, 0DAE9h	;@0BEE8
; ENC_387_NO_OPERANDS: the encoder of the 387 instructions without operands: FCOS, FPREM1,
; FSIN, FSINCOS and FUCOMPP.
ENC_387_NO_OPERANDS:	mov	word ptr ds:[ENCODER_CODE], ax	;@0BEEB
	call	EMIT_PENDING_PROLOG	;@0BEEE
	jne	INS_FSETPM_SKIP	;@0BEF1
	test	word ptr ds:[MODE_FLAGS], 800h	;@0BEF3
	jmp	ENC_FPU_NO_OPERANDS_TAIL	;@0BEF9
; INS_FSETPM: the FSETPM instruction.
INS_FSETPM:	mov	word ptr ds:[ENCODER_CODE], 0DBE4h	;@0BEFB
	call	EMIT_PENDING_PROLOG	;@0BF01
	jne	INS_FSETPM_SKIP	;@0BF04
	test	word ptr ds:[MODE_FLAGS], 400h	;@0BF06
	jmp	ENC_FPU_NO_OPERANDS_TAIL	;@0BF0C
; INS_FSETPM_SKIP: skip the rest of the line: a jump island placed after INS_FSETPM.
INS_FSETPM_SKIP:	jmp	SKIP_REST_OF_LINE	;@0BF0E
; INS_FSETPM_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after INS_FSETPM.
INS_FSETPM_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0BF11
; INS_FNCLEX: the FNCLEX instruction.
INS_FNCLEX:	mov	ax, 0DBE2h	;@0BF14
	jmp	short ENC_FPU_NO_WAIT	;@0BF17
; INS_FNDISI: the FNDISI instruction.
INS_FNDISI:	mov	ax, 0DBE1h	;@0BF19
	jmp	short ENC_FPU_NO_WAIT	;@0BF1C
; INS_FNENI: the FNENI instruction.
INS_FNENI:	mov	ax, 0DBE0h	;@0BF1E
	jmp	short ENC_FPU_NO_WAIT	;@0BF21
; INS_FNINIT: the FNINIT instruction.
INS_FNINIT:	mov	ax, 0DBE3h	;@0BF23
; ENC_FPU_NO_WAIT: the encoder of the no-wait coprocessor instructions: FNCLEX, FNDISI, FNENI
; and FNINIT.
ENC_FPU_NO_WAIT:	mov	word ptr ds:[ENCODER_CODE], ax	;@0BF26
	call	EMIT_PENDING_PROLOG	;@0BF29
	jne	INS_FSETPM_SKIP	;@0BF2C
	test	word ptr ds:[MODE_FLAGS], 100h	;@0BF2E
	je	INS_FSETPM_TO_ERROR_PROCESSOR	;@0BF34
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0BF36
	call	EMIT_CH_CL	;@0BF3A
	jmp	END_OF_STATEMENT	;@0BF3D
; INS_FADDP: the FADDP instruction.
INS_FADDP:	mov	al, 0	;@0BF40
	jmp	short ENC_FPU_POP	;@0BF42
; INS_FDIVP: the FDIVP instruction.
INS_FDIVP:	mov	al, 38h	;@0BF44
	jmp	short ENC_FPU_POP	;@0BF46
; INS_FDIVRP: the FDIVRP instruction.
INS_FDIVRP:	mov	al, 30h	;@0BF48
	jmp	short ENC_FPU_POP	;@0BF4A
; INS_FMULP: the FMULP instruction.
INS_FMULP:	mov	al, 8	;@0BF4C
	jmp	short ENC_FPU_POP	;@0BF4E
; INS_FSUBP: the FSUBP instruction.
INS_FSUBP:	mov	al, 28h	;@0BF50
	jmp	short ENC_FPU_POP	;@0BF52
; INS_FSUBRP: the FSUBRP instruction.
INS_FSUBRP:	mov	al, 20h	;@0BF54
	jmp	short ENC_FPU_POP	;@0BF56
; INS_FCOMPP: the FCOMPP instruction.
INS_FCOMPP:	mov	al, 18h	;@0BF58
; ENC_FPU_POP: the encoder of the coprocessor arithmetic with pop: FADDP, FCOMPP, FDIVP,
; FDIVRP, FMULP, FSUBP and FSUBRP.
ENC_FPU_POP:	mov	byte ptr ds:[ENCODER_CODE], al	;@0BF5A
	call	EMIT_PENDING_PROLOG	;@0BF5D
	jne	INS_FSETPM_SKIP	;@0BF60
	test	word ptr ds:[MODE_FLAGS], 100h	;@0BF62
	je	INS_FSETPM_TO_ERROR_PROCESSOR	;@0BF68
	call	PARSE_ST	;@0BF6A
	jne	@@3	;@0BF6D
	call	NEXT_TOKEN	;@0BF6F
	jne	@@2	;@0BF72
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0BF74
	jne	@@2	;@0BF78
	add	si, 2	;@0BF7A
	push	es	;@0BF7D
	call	PARSE_ST	;@0BF7E
	pop	ax	;@0BF81
@@1:	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0BF82
	mov	ch, 0DEh	;@0BF86
	call	ENC_FPU_POP_BODY	;@0BF88
	jmp	END_OF_STATEMENT	;@0BF8B
@@2:	push	es	;@0BF8E
	call	NEW_OPERAND	;@0BF8F
	pop	ax	;@0BF92
	jmp	@@1	;@0BF93
@@3:	mov	ch, 0DEh	;@0BF95
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0BF97
	or	cl, 0C1h	;@0BF9B
	call	FPU_NO_OPERANDS_BODY	;@0BF9E
	jmp	END_OF_STATEMENT	;@0BFA1
; INS_FUCOM: the FUCOM instruction.
INS_FUCOM:	mov	ax, 0DD20h	;@0BFA4
	jmp	short ENC_FPU_UNORDERED	;@0BFA7
; INS_FUCOMP: the FUCOMP instruction.
INS_FUCOMP:	mov	ax, 0DD28h	;@0BFA9
; ENC_FPU_UNORDERED: the encoder of the unordered compares: FUCOM and FUCOMP.
ENC_FPU_UNORDERED:	mov	word ptr ds:[ENCODER_CODE], ax	;@0BFAC
	call	EMIT_PENDING_PROLOG	;@0BFAF
	jne	ENC_FPU_UNORDERED_BODY_SKIP	;@0BFB2
	test	word ptr ds:[MODE_FLAGS], 800h	;@0BFB4
	jmp	short ENC_FPU_UNORDERED_BODY	;@0BFBA
; INS_FFREE: the FFREE instruction.
INS_FFREE:	mov	ax, 0DD00h	;@0BFBC
	jmp	short ENC_FPU_STACK_REGISTER	;@0BFBF
; INS_FXCH: the FXCH instruction.
INS_FXCH:	mov	ax, 0D908h	;@0BFC1
; ENC_FPU_STACK_REGISTER: the encoder of the coprocessor instructions on a stack register:
; FFREE and FXCH.
ENC_FPU_STACK_REGISTER:	mov	word ptr ds:[ENCODER_CODE], ax	;@0BFC4
	call	EMIT_PENDING_PROLOG	;@0BFC7
	jne	ENC_FPU_UNORDERED_BODY_SKIP	;@0BFCA
	test	word ptr ds:[MODE_FLAGS], 100h	;@0BFCC
; ENC_FPU_UNORDERED_BODY: the common tail of ENC_FPU_UNORDERED (FUCOM, FUCOMP) and
; ENC_FPU_STACK_REGISTER (FFREE, FXCH), entered with the zero flag of the caller's MODE_FLAGS test
; (zero: ERROR_PROCESSOR): an ST(i) operand goes to FPU_ONE_OPERAND with CX = ENCODER_CODE; with
; no stack operand, ST(1) is meant: ENCODER_CODE with CL or 0C1h to FPU_NO_OPERANDS_BODY.
ENC_FPU_UNORDERED_BODY:	je	ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR	;@0BFD2
	call	PARSE_ST	;@0BFD4
	je	@@1	;@0BFD7
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0BFD9
	or	cl, 0C1h	;@0BFDD
	call	FPU_NO_OPERANDS_BODY	;@0BFE0
	jmp	END_OF_STATEMENT	;@0BFE3
@@1:	mov	cx, word ptr ds:[ENCODER_CODE]	;@0BFE6
	call	FPU_ONE_OPERAND	;@0BFEA
	jmp	END_OF_STATEMENT	;@0BFED
; ENC_FPU_UNORDERED_BODY_SKIP: skip the rest of the line: a jump island placed after ENC_FPU_UNORDERED_BODY.
ENC_FPU_UNORDERED_BODY_SKIP:	jmp	SKIP_REST_OF_LINE	;@0BFF0
; ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after ENC_FPU_UNORDERED_BODY.
ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0BFF3
; INS_FIADD: the FIADD instruction.
INS_FIADD:	mov	ax, 0DA00h	;@0BFF6
	jmp	short ENC_FPU_INTEGER	;@0BFF9
; INS_FICOM: the FICOM instruction.
INS_FICOM:	mov	ax, 0DA10h	;@0BFFB
	jmp	short ENC_FPU_INTEGER	;@0BFFE
; INS_FICOMP: the FICOMP instruction.
INS_FICOMP:	mov	ax, 0DA18h	;@0C000
	jmp	short ENC_FPU_INTEGER	;@0C003
; INS_FIDIV: the FIDIV instruction.
INS_FIDIV:	mov	ax, 0DA30h	;@0C005
	jmp	short ENC_FPU_INTEGER	;@0C008
; INS_FIDIVR: the FIDIVR instruction.
INS_FIDIVR:	mov	ax, 0DA38h	;@0C00A
	jmp	short ENC_FPU_INTEGER	;@0C00D
; INS_FIMUL: the FIMUL instruction.
INS_FIMUL:	mov	ax, 0DA08h	;@0C00F
	jmp	short ENC_FPU_INTEGER	;@0C012
; INS_FIST: the FIST instruction.
INS_FIST:	mov	ax, 0DB10h	;@0C014
	jmp	short ENC_FPU_INTEGER	;@0C017
; INS_FISUB: the FISUB instruction.
INS_FISUB:	mov	ax, 0DA20h	;@0C019
	jmp	short ENC_FPU_INTEGER	;@0C01C
; INS_FISUBR: the FISUBR instruction.
INS_FISUBR:	mov	ax, 0DA28h	;@0C01E
; ENC_FPU_INTEGER: the encoder of the coprocessor integer arithmetic: FIADD, FICOM, FICOMP,
; FIDIV, FIDIVR, FIMUL, FIST, FISUB and FISUBR.
ENC_FPU_INTEGER:	mov	word ptr ds:[ENCODER_CODE], ax	;@0C021
	call	EMIT_PENDING_PROLOG	;@0C024
	jne	ENC_FPU_UNORDERED_BODY_SKIP	;@0C027
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C029
	je	ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR	;@0C02F
; FPU_INTEGER_STATEMENT: the rest of ENC_FPU_INTEGER past its coprocessor check (nothing else
; refers to this label): needs an operand, then FPU_INTEGER_OPERAND with CX = ENCODER_CODE (CH =
; the escape byte DAh/DBh, CL = the reg field), then END_OF_STATEMENT.
FPU_INTEGER_STATEMENT:	call	NEED_OPERAND	;@0C031
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C034
	call	FPU_INTEGER_OPERAND	;@0C038
	jmp	END_OF_STATEMENT	;@0C03B
; INS_FADD: the FADD instruction.
INS_FADD:	mov	ax, 0	;@0C03E
	jmp	short ENC_FPU_ARITHMETIC	;@0C041
; INS_FMUL: the FMUL instruction.
INS_FMUL:	mov	ax, 808h	;@0C043
	jmp	short ENC_FPU_ARITHMETIC	;@0C046
; INS_FDIV: the FDIV instruction.
INS_FDIV:	mov	ax, 3038h	;@0C048
	jmp	short ENC_FPU_ARITHMETIC	;@0C04B
; INS_FDIVR: the FDIVR instruction.
INS_FDIVR:	mov	ax, 3830h	;@0C04D
	jmp	short ENC_FPU_ARITHMETIC	;@0C050
; INS_FSUB: the FSUB instruction.
INS_FSUB:	mov	ax, 2028h	;@0C052
	jmp	short ENC_FPU_ARITHMETIC	;@0C055
; INS_FSUBR: the FSUBR instruction.
INS_FSUBR:	mov	ax, 2820h	;@0C057
	jmp	short ENC_FPU_ARITHMETIC	;@0C05A
; ENC_FPU_ARITHMETIC: the encoder of the coprocessor arithmetic FADD, FDIV, FDIVR, FMUL, FSUB and
; FSUBR, AX from the keyword (AH = the reg field of the memory form and of the D8h register form,
; AL = that of the DCh register form and of the DEh pop form): a memory operand goes to
; FPU_REAL_OPERAND (CH = D8h, CL = AH); no operand means the pop form on ST(1) (DEh, AL or 0C1h,
; FPU_NO_OPERANDS_BODY); two stack registers go to FPU_TWO_OPERANDS with CX = ENCODER_CODE, DH =
; AH, CH = D8h (D8h with AH when the first is ST, DCh with AL when the second is ST), with "Too
; few operands to" if the comma is missing and "Need stack argument" if the second operand is not
; a stack register. (formerly FPU_STACK_FORM).
ENC_FPU_ARITHMETIC:	mov	word ptr ds:[ENCODER_CODE], ax	;@0C05C
	call	EMIT_PENDING_PROLOG	;@0C05F
	jne	ENC_FPU_UNORDERED_BODY_SKIP	;@0C062
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C064
	je	ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR	;@0C06A
	call	PARSE_ST	;@0C06C
	je	@@1	;@0C06F
	call	PARSE_OPERAND	;@0C071
	jne	@@4	;@0C074
	mov	ch, 0D8h	;@0C076
	mov	cl, byte ptr ds:[ENCODER_CODE+1]	;@0C078
	call	FPU_REAL_OPERAND	;@0C07C
	jmp	END_OF_STATEMENT	;@0C07F
@@1:	call	NEXT_TOKEN	;@0C082
	jne	@@3	;@0C085
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0C087
	jne	@@3	;@0C08B
	add	si, 2	;@0C08D
	push	es	;@0C090
	call	PARSE_ST	;@0C091
	pop	ax	;@0C094
	je	@@2	;@0C095
	mov	cx, 12h	;@0C097
	push	ax	;@0C09A
	call	ERROR_REPORT	;@0C09B
	call	NEW_OPERAND	;@0C09E
	pop	ax	;@0C0A1
@@2:	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C0A2
	mov	dh, ch	;@0C0A6
	mov	ch, 0D8h	;@0C0A8
	call	FPU_TWO_OPERANDS	;@0C0AA
	jmp	END_OF_STATEMENT	;@0C0AD
@@3:	mov	cx, 0Dh	;@0C0B0
	call	ERROR_REPORT	;@0C0B3
	push	es	;@0C0B6
	call	NEW_OPERAND	;@0C0B7
	pop	ax	;@0C0BA
	jmp	@@2	;@0C0BB
@@4:	mov	ch, 0DEh	;@0C0BD
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C0BF
	or	cl, 0C1h	;@0C0C3
	call	FPU_NO_OPERANDS_BODY	;@0C0C6
	jmp	END_OF_STATEMENT	;@0C0C9
; INS_FST: the FST instruction.
INS_FST:	mov	ax, 0D910h	;@0C0CC
	jmp	short ENC_FPU_COMPARE_STORE	;@0C0CF
; INS_FCOM: the FCOM instruction.
INS_FCOM:	mov	ax, 0D810h	;@0C0D1
	jmp	short ENC_FPU_COMPARE_STORE	;@0C0D4
; INS_FCOMP: the FCOMP instruction.
INS_FCOMP:	mov	ax, 0D818h	;@0C0D6
; ENC_FPU_COMPARE_STORE: the encoder of the coprocessor compare and store: FCOM, FCOMP and FST (AX
; the opcode word, kept in ENCODER_CODE). Without a coprocessor (MODE_FLAGS 100h clear) "Illegal
; instruction for currently selected processor(s)". A stack register operand goes to
; FPU_ONE_OPERAND, a memory operand to FPU_REAL_OPERAND, no operand means ST(1) (CL or 0C1h,
; FPU_NO_OPERANDS_BODY); in the register forms FST's D9h becomes DDh.
ENC_FPU_COMPARE_STORE:	mov	word ptr ds:[ENCODER_CODE], ax	;@0C0D9
	call	EMIT_PENDING_PROLOG	;@0C0DC
	jne	ENC_FPU_COMPARE_STORE_SKIP	;@0C0DF
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C0E1
	je	ENC_FPU_COMPARE_STORE_TO_ERROR_PROCESSOR	;@0C0E7
	call	PARSE_ST	;@0C0E9
	je	@@1	;@0C0EC
	call	PARSE_OPERAND	;@0C0EE
	jne	@@3	;@0C0F1
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C0F3
	call	FPU_REAL_OPERAND	;@0C0F7
	jmp	END_OF_STATEMENT	;@0C0FA
@@1:	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C0FD
	test	ch, 1	;@0C101
	je	@@2	;@0C104
	or	ch, 4	;@0C106
@@2:	call	FPU_ONE_OPERAND	;@0C109
	jmp	END_OF_STATEMENT	;@0C10C
@@3:	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C10F
	test	ch, 1	;@0C113
	je	@@4	;@0C116
	or	ch, 4	;@0C118
@@4:	or	cl, 0C1h	;@0C11B
	call	FPU_NO_OPERANDS_BODY	;@0C11E
	jmp	END_OF_STATEMENT	;@0C121
; ENC_FPU_COMPARE_STORE_SKIP: skip the rest of the line: a jump island placed after ENC_FPU_COMPARE_STORE.
ENC_FPU_COMPARE_STORE_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C124
; ENC_FPU_COMPARE_STORE_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after ENC_FPU_COMPARE_STORE.
ENC_FPU_COMPARE_STORE_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0C127
; INS_XCHG: the XCHG instruction.
INS_XCHG:	call	EMIT_PENDING_PROLOG	;@0C12A
	jne	ENC_FPU_COMPARE_STORE_SKIP	;@0C12D
	call	PARSE_TWO_OPERANDS	;@0C12F
	call	ENC_XCHG	;@0C132
	jmp	END_OF_STATEMENT	;@0C135
; INS_TEST: the TEST instruction.
INS_TEST:	call	EMIT_PENDING_PROLOG	;@0C138
	jne	ENC_FPU_COMPARE_STORE_SKIP	;@0C13B
	call	PARSE_TWO_OPERANDS	;@0C13D
	call	ENC_TEST	;@0C140
	jmp	END_OF_STATEMENT	;@0C143
; INS_ADD: the ADD instruction.
INS_ADD:	xor	al, al	;@0C146
	jmp	short ENC_ARITHMETIC	;@0C148
; INS_OR: the OR instruction.
INS_OR:	mov	al, 8	;@0C14A
	jmp	short ENC_ARITHMETIC	;@0C14C
; INS_ADC: the ADC instruction.
INS_ADC:	mov	al, 10h	;@0C14E
	jmp	short ENC_ARITHMETIC	;@0C150
; INS_SBB: the SBB instruction.
INS_SBB:	mov	al, 18h	;@0C152
	jmp	short ENC_ARITHMETIC	;@0C154
; INS_AND: the AND instruction.
INS_AND:	mov	al, 20h	;@0C156
	jmp	short ENC_ARITHMETIC	;@0C158
; INS_SUB: the SUB instruction.
INS_SUB:	mov	al, 28h	;@0C15A
	jmp	short ENC_ARITHMETIC	;@0C15C
; INS_XOR: the XOR instruction.
INS_XOR:	mov	al, 30h	;@0C15E
	jmp	short ENC_ARITHMETIC	;@0C160
; INS_CMP: the CMP instruction.
INS_CMP:	mov	al, 38h	;@0C162
; ENC_ARITHMETIC: the encoder of the two-operand arithmetic and logic: ADC, ADD, AND, CMP, OR,
; SBB, SUB and XOR.
ENC_ARITHMETIC:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C164
	call	EMIT_PENDING_PROLOG	;@0C167
	jne	ENC_FPU_COMPARE_STORE_SKIP	;@0C16A
	call	PARSE_TWO_OPERANDS	;@0C16C
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C16F
	call	ENC_ARITHMETIC_BODY	;@0C173
	jmp	END_OF_STATEMENT	;@0C176
; INS_INT: the INT instruction.
INS_INT:	call	EMIT_PENDING_PROLOG	;@0C179
	jne	ENC_FPU_COMPARE_STORE_SKIP	;@0C17C
	call	NEED_OPERAND	;@0C17E
	call	ENC_INT	;@0C181
	jmp	END_OF_STATEMENT	;@0C184
; INS_ESC: the ESC instruction.
INS_ESC:	call	EMIT_PENDING_PROLOG	;@0C187
	jne	INS_POP_SKIP	;@0C18A
	call	PARSE_TWO_OPERANDS	;@0C18C
	call	ENC_ESC	;@0C18F
	jmp	END_OF_STATEMENT	;@0C192
; INS_INC: the INC instruction.
INS_INC:	xor	al, al	;@0C195
	jmp	short ENC_INC_DEC	;@0C197
; INS_DEC: the DEC instruction.
INS_DEC:	mov	al, 8	;@0C199
; ENC_INC_DEC: the encoder of the increments and decrements: DEC and INC.
ENC_INC_DEC:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C19B
	call	EMIT_PENDING_PROLOG	;@0C19E
	jne	INS_POP_SKIP	;@0C1A1
	call	NEED_OPERAND	;@0C1A3
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C1A6
	call	ENC_INC_DEC_BODY	;@0C1AA
	jmp	END_OF_STATEMENT	;@0C1AD
; INS_PUSH: the PUSH instruction.
INS_PUSH:	call	EMIT_PENDING_PROLOG	;@0C1B0
	jne	INS_POP_SKIP	;@0C1B3
	call	NEED_OPERAND	;@0C1B5
@@1:	call	ENC_PUSH	;@0C1B8
	call	PARSE_OPERAND	;@0C1BB
	je	@@1	;@0C1BE
	jmp	END_OF_STATEMENT	;@0C1C0
; INS_POP: the POP instruction.
INS_POP:	call	EMIT_PENDING_PROLOG	;@0C1C3
	jne	INS_POP_SKIP	;@0C1C6
	call	NEED_OPERAND	;@0C1C8
@@1:	call	ENC_POP	;@0C1CB
	call	PARSE_OPERAND	;@0C1CE
	je	@@1	;@0C1D1
	jmp	END_OF_STATEMENT	;@0C1D3
; INS_POP_SKIP: skip the rest of the line: a jump island placed after INS_POP.
INS_POP_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C1D6
; INS_AAD: the AAD instruction.
INS_AAD:	mov	al, 0D5h	;@0C1D9
	jmp	short ENC_ASCII_ADJUST	;@0C1DB
; INS_AAM: the AAM instruction.
INS_AAM:	mov	al, 0D4h	;@0C1DD
; ENC_ASCII_ADJUST: the encoder of the ASCII adjusts with a base: AAD and AAM.
ENC_ASCII_ADJUST:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C1DF
	call	EMIT_PENDING_PROLOG	;@0C1E2
	jne	INS_POP_SKIP	;@0C1E5
	call	PARSE_OPERAND	;@0C1E7
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C1EA
	jne	@@1	;@0C1EE
	call	ENC_ASCII_ADJUST_BODY	;@0C1F0
	jmp	END_OF_STATEMENT	;@0C1F3
@@1:	mov	ch, 0Ah	;@0C1F6
	call	EMIT_OPCODES_CL_CH	;@0C1F8
	jmp	END_OF_STATEMENT	;@0C1FB
; INS_IN: the IN instruction.
INS_IN:	call	EMIT_PENDING_PROLOG	;@0C1FE
	jne	INS_POP_SKIP	;@0C201
	call	PARSE_TWO_OPERANDS	;@0C203
	mov	cl, 0E4h	;@0C206
	call	ENC_IN_OUT	;@0C208
	jmp	END_OF_STATEMENT	;@0C20B
; INS_OUT: the OUT instruction.
INS_OUT:	call	EMIT_PENDING_PROLOG	;@0C20E
	jne	INS_POP_SKIP	;@0C211
	call	PARSE_TWO_OPERANDS	;@0C213
	push	es	;@0C216
	mov	es, ax	;@0C217
	pop	ax	;@0C219
	mov	cl, 0E6h	;@0C21A
	call	ENC_IN_OUT	;@0C21C
	jmp	END_OF_STATEMENT	;@0C21F
; INS_LEA: the LEA instruction.
INS_LEA:	call	EMIT_PENDING_PROLOG	;@0C222
	jne	INS_IMUL_SKIP	;@0C225
	call	PARSE_TWO_OPERANDS	;@0C227
	call	ENC_LEA	;@0C22A
	jmp	END_OF_STATEMENT	;@0C22D
; INS_LDS: the LDS instruction.
INS_LDS:	mov	al, 0C5h	;@0C230
	jmp	short ENC_LOAD_FAR	;@0C232
; INS_LES: the LES instruction.
INS_LES:	mov	al, 0C4h	;@0C234
; ENC_LOAD_FAR: the encoder of the loads of a far pointer: LDS and LES.
ENC_LOAD_FAR:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C236
	call	EMIT_PENDING_PROLOG	;@0C239
	jne	INS_IMUL_SKIP	;@0C23C
	call	PARSE_TWO_OPERANDS	;@0C23E
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C241
	call	ENC_LOAD_FAR_BODY	;@0C245
	jmp	END_OF_STATEMENT	;@0C248
; INS_IMUL: the IMUL instruction.
INS_IMUL:	call	EMIT_PENDING_PROLOG	;@0C24B
	jne	INS_IMUL_SKIP	;@0C24E
	call	NEED_OPERAND	;@0C250
	test	word ptr ds:[MODE_FLAGS], 2	;@0C253
	je	@@2	;@0C259
	call	NEXT_TOKEN	;@0C25B
	jne	@@2	;@0C25E
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0C260
	jne	@@2	;@0C264
	add	si, 2	;@0C266
	push	es	;@0C269
	call	NEED_OPERAND	;@0C26A
	call	NEXT_TOKEN	;@0C26D
	pop	dx	;@0C270
	jne	@@1	;@0C271
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0C273
	jne	@@1	;@0C277
	add	si, 2	;@0C279
	push	dx	;@0C27C
	push	es	;@0C27D
	call	NEED_OPERAND	;@0C27E
	pop	ax	;@0C281
	pop	dx	;@0C282
	call	INS_IMUL_3_OPERANDS	;@0C283
	jmp	END_OF_STATEMENT	;@0C286
@@1:	mov	ax, dx	;@0C289
	call	INS_IMUL_2_OPERANDS	;@0C28B
	jmp	END_OF_STATEMENT	;@0C28E
@@2:	mov	cl, 28h	;@0C291
	call	ENC_ONE_OPERAND_BODY	;@0C293
	jmp	END_OF_STATEMENT	;@0C296
; INS_IMUL_SKIP: skip the rest of the line: a jump island placed after INS_IMUL.
INS_IMUL_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C299
; INS_DIV: the DIV instruction.
INS_DIV:	mov	al, 30h	;@0C29C
	jmp	short ENC_ONE_OPERAND	;@0C29E
; INS_MUL: the MUL instruction.
INS_MUL:	mov	al, 20h	;@0C2A0
	jmp	short ENC_ONE_OPERAND	;@0C2A2
; INS_IDIV: the IDIV instruction.
INS_IDIV:	mov	al, 38h	;@0C2A4
	jmp	short ENC_ONE_OPERAND	;@0C2A6
; INS_NEG: the NEG instruction.
INS_NEG:	mov	al, 18h	;@0C2A8
	jmp	short ENC_ONE_OPERAND	;@0C2AA
; INS_NOT: the NOT instruction.
INS_NOT:	mov	al, 10h	;@0C2AC
; ENC_ONE_OPERAND: the encoder of the one-operand arithmetic: DIV, IDIV, MUL, NEG and NOT.
ENC_ONE_OPERAND:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C2AE
	call	EMIT_PENDING_PROLOG	;@0C2B1
	jne	INS_IMUL_SKIP	;@0C2B4
	call	NEED_OPERAND	;@0C2B6
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C2B9
	call	ENC_ONE_OPERAND_BODY	;@0C2BD
	jmp	END_OF_STATEMENT	;@0C2C0
; INS_ROL: the ROL instruction.
INS_ROL:	mov	al, 0	;@0C2C3
	jmp	short ENC_SHIFT_ROTATE	;@0C2C5
; INS_ROR: the ROR instruction.
INS_ROR:	mov	al, 8	;@0C2C7
	jmp	short ENC_SHIFT_ROTATE	;@0C2C9
; INS_SAL: the SAL and SHL instructions.
INS_SAL:	mov	al, 20h	;@0C2CB
	jmp	short ENC_SHIFT_ROTATE	;@0C2CD
; INS_SAR: the SAR instruction.
INS_SAR:	mov	al, 38h	;@0C2CF
	jmp	short ENC_SHIFT_ROTATE	;@0C2D1
; INS_SHR: the SHR instruction.
INS_SHR:	mov	al, 28h	;@0C2D3
	jmp	short ENC_SHIFT_ROTATE	;@0C2D5
; INS_RCL: the RCL instruction.
INS_RCL:	mov	al, 10h	;@0C2D7
	jmp	short ENC_SHIFT_ROTATE	;@0C2D9
; INS_RCR: the RCR instruction.
INS_RCR:	mov	al, 18h	;@0C2DB
; ENC_SHIFT_ROTATE: the encoder of the shifts and rotates: RCL, RCR, ROL, ROR, SAL, SAR and
; SHR.
ENC_SHIFT_ROTATE:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C2DD
	call	EMIT_PENDING_PROLOG	;@0C2E0
	jne	INS_IMUL_SKIP	;@0C2E3
	call	PARSE_TWO_OPERANDS	;@0C2E5
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C2E8
	call	ENC_SHIFT_ROTATE_BODY	;@0C2EC
	jmp	END_OF_STATEMENT	;@0C2EF
; INS_STOS: the STOS instruction.
INS_STOS:	mov	cl, 0AAh	;@0C2F2
	jmp	short ENC_STRING_STORE_SCAN	;@0C2F4
; INS_SCAS: the SCAS instruction.
INS_SCAS:	mov	cl, 0AEh	;@0C2F6
; ENC_STRING_STORE_SCAN: the encoder of the string stores and scans with an operand: SCAS and
; STOS.
ENC_STRING_STORE_SCAN:	call	DEFAULT_SEG_ES	;@0C2F8
	call	ENC_STRING_LOAD	;@0C2FB
	jmp	DEFAULT_SEG_DS	;@0C2FE
; INS_LODS: the LODS instruction.
INS_LODS:	mov	cl, 0ACh	;@0C301
; ENC_STRING_LOAD: the encoder of the string instructions with an operand: LODS, and SCAS and STOS
; through ENC_STRING_STORE_SCAN (which makes ES the default segment around it).
ENC_STRING_LOAD:	mov	byte ptr ds:[ENCODER_CODE], cl	;@0C303
	call	EMIT_PENDING_PROLOG	;@0C307
	jne	INS_IMUL_SKIP	;@0C30A
	call	NEED_OPERAND	;@0C30C
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C30F
	call	ENC_STRING_LOAD_BODY	;@0C313
	jmp	END_OF_STATEMENT	;@0C316
; INS_XLAT: the XLAT instruction.
INS_XLAT:	call	EMIT_PENDING_PROLOG	;@0C319
	jne	INS_CMPS_SKIP	;@0C31C
	call	PARSE_OPERAND	;@0C31E
	je	@@1	;@0C321
	mov	cl, 0D7h	;@0C323
	call	EMIT_OPCODE_CL	;@0C325
	jmp	END_OF_STATEMENT	;@0C328
@@1:	call	ENC_XLAT_OPERAND	;@0C32B
	jmp	END_OF_STATEMENT	;@0C32E
; INS_MOVS: the MOVS instruction.
INS_MOVS:	call	EMIT_PENDING_PROLOG	;@0C331
	jne	INS_CMPS_SKIP	;@0C334
	call	DEFAULT_SEG_ES	;@0C336
	call	PARSE_OPERAND	;@0C339
	call	DEFAULT_SEG_DS	;@0C33C
	call	PARSE_SECOND_OPERAND	;@0C33F
	mov	cl, 0A4h	;@0C342
	call	ENC_MOVS	;@0C344
	jmp	END_OF_STATEMENT	;@0C347
; INS_CMPS: the CMPS instruction.
INS_CMPS:	call	EMIT_PENDING_PROLOG	;@0C34A
	jne	INS_CMPS_SKIP	;@0C34D
	call	PARSE_OPERAND	;@0C34F
	call	DEFAULT_SEG_ES	;@0C352
	call	PARSE_SECOND_OPERAND	;@0C355
	push	ax	;@0C358
	call	DEFAULT_SEG_DS	;@0C359
	mov	ax, es	;@0C35C
	pop	es	;@0C35E
	mov	cl, 0A6h	;@0C35F
	call	ENC_MOVS	;@0C361
	jmp	END_OF_STATEMENT	;@0C364
; INS_CMPS_SKIP: skip the rest of the line: a jump island placed after INS_CMPS.
INS_CMPS_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C367
; INS_AAA: the AAA instruction.
INS_AAA:	mov	al, 37h	;@0C36A
	jmp	short ENC_NO_OPERANDS	;@0C36C
; INS_AAS: the AAS instruction.
INS_AAS:	mov	al, 3Fh	;@0C36E
	jmp	short ENC_NO_OPERANDS	;@0C370
; INS_CLC: the CLC instruction.
INS_CLC:	mov	al, 0F8h	;@0C372
	jmp	short ENC_NO_OPERANDS	;@0C374
; INS_CLD: the CLD instruction.
INS_CLD:	mov	al, 0FCh	;@0C376
	jmp	short ENC_NO_OPERANDS	;@0C378
; INS_CLI: the CLI instruction.
INS_CLI:	mov	al, 0FAh	;@0C37A
	jmp	short ENC_NO_OPERANDS	;@0C37C
; INS_CMC: the CMC instruction.
INS_CMC:	mov	al, 0F5h	;@0C37E
	jmp	short ENC_NO_OPERANDS	;@0C380
; INS_CMPSB: the CMPSB instruction.
INS_CMPSB:	mov	al, 0A6h	;@0C382
	jmp	short ENC_NO_OPERANDS	;@0C384
; INS_DAA: the DAA instruction.
INS_DAA:	mov	al, 27h	;@0C386
	jmp	short ENC_NO_OPERANDS	;@0C388
; INS_DAS: the DAS instruction.
INS_DAS:	mov	al, 2Fh	;@0C38A
	jmp	short ENC_NO_OPERANDS	;@0C38C
; INS_HLT: the HLT instruction.
INS_HLT:	mov	al, 0F4h	;@0C38E
	jmp	short ENC_NO_OPERANDS	;@0C390
; INS_INTO: the INTO instruction.
INS_INTO:	mov	al, 0CEh	;@0C392
	jmp	short ENC_NO_OPERANDS	;@0C394
; INS_LAHF: the LAHF instruction.
INS_LAHF:	mov	al, 9Fh	;@0C396
	jmp	short ENC_NO_OPERANDS	;@0C398
; INS_LODSB: the LODSB instruction.
INS_LODSB:	mov	al, 0ACh	;@0C39A
	jmp	short ENC_NO_OPERANDS	;@0C39C
; INS_MOVSB: the MOVSB instruction.
INS_MOVSB:	mov	al, 0A4h	;@0C39E
	jmp	short ENC_NO_OPERANDS	;@0C3A0
; INS_SAHF: the SAHF instruction.
INS_SAHF:	mov	al, 9Eh	;@0C3A2
	jmp	short ENC_NO_OPERANDS	;@0C3A4
; INS_SCASB: the SCASB instruction.
INS_SCASB:	mov	al, 0AEh	;@0C3A6
	jmp	short ENC_NO_OPERANDS	;@0C3A8
; INS_STC: the STC instruction.
INS_STC:	mov	al, 0F9h	;@0C3AA
	jmp	short ENC_NO_OPERANDS	;@0C3AC
; INS_STD: the STD instruction.
INS_STD:	mov	al, 0FDh	;@0C3AE
	jmp	short ENC_NO_OPERANDS	;@0C3B0
; INS_STI: the STI instruction.
INS_STI:	mov	al, 0FBh	;@0C3B2
	jmp	short ENC_NO_OPERANDS	;@0C3B4
; INS_STOSB: the STOSB instruction.
INS_STOSB:	mov	al, 0AAh	;@0C3B6
	jmp	short ENC_NO_OPERANDS	;@0C3B8
; INS_WAIT: the WAIT instruction.
INS_WAIT:	mov	al, 9Bh	;@0C3BA
	jmp	short ENC_NO_OPERANDS	;@0C3BC
; INS_XLATB: the XLATB instruction.
INS_XLATB:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0C3BE
	je	@@1	;@0C3C4
	mov	al, 0D7h	;@0C3C6
	jmp	short ENC_NO_OPERANDS	;@0C3C8
@@1:	jmp	INS_XLAT	;@0C3CA
; INS_NOP: the NOP instruction.
INS_NOP:	mov	al, 90h	;@0C3CD
; ENC_NO_OPERANDS: the encoder of the instructions without operands: AAA, AAS, CLC, CLD, CLI,
; CMC, CMPSB, DAA, DAS, HLT, INTO, LAHF, LODSB, MOVSB, NOP, SAHF, SCASB, STC, STD, STI, STOSB,
; WAIT and XLATB.
ENC_NO_OPERANDS:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C3CF
	call	EMIT_PENDING_PROLOG	;@0C3D2
	jne	INS_CMPS_SKIP	;@0C3D5
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C3D7
	call	EMIT_OPCODE_CL	;@0C3DB
	jmp	END_OF_STATEMENT	;@0C3DE
; INS_CBW: the CBW instruction.
INS_CBW:	mov	al, 98h	;@0C3E1
	jmp	short ENC_NO_OPERANDS_W	;@0C3E3
; INS_CMPSW: the CMPSW instruction.
INS_CMPSW:	mov	al, 0A7h	;@0C3E5
	jmp	short ENC_NO_OPERANDS_W	;@0C3E7
; INS_CWD: the CWD instruction.
INS_CWD:	mov	al, 99h	;@0C3E9
	jmp	short ENC_NO_OPERANDS_W	;@0C3EB
; INS_LODSW: the LODSW instruction.
INS_LODSW:	mov	al, 0ADh	;@0C3ED
	jmp	short ENC_NO_OPERANDS_W	;@0C3EF
; INS_MOVSW: the MOVSW instruction.
INS_MOVSW:	mov	al, 0A5h	;@0C3F1
	jmp	short ENC_NO_OPERANDS_W	;@0C3F3
; INS_POPF: the POPF instruction.
INS_POPF:	mov	al, 9Dh	;@0C3F5
	jmp	short ENC_NO_OPERANDS_W	;@0C3F7
; INS_PUSHF: the PUSHF instruction.
INS_PUSHF:	mov	al, 9Ch	;@0C3F9
	jmp	short ENC_NO_OPERANDS_W	;@0C3FB
; INS_IRET: the IRET instruction.
INS_IRET:	mov	al, 0CFh	;@0C3FD
	jmp	short ENC_NO_OPERANDS_W	;@0C3FF
; INS_SCASW: the SCASW instruction.
INS_SCASW:	mov	al, 0AFh	;@0C401
	jmp	short ENC_NO_OPERANDS_W	;@0C403
; INS_LEAVEW: the LEAVEW instruction.
INS_LEAVEW:	mov	al, 0C9h	;@0C405
	jmp	short ENC_NO_OPERANDS_W	;@0C407
; INS_STOSW: the STOSW instruction.
INS_STOSW:	mov	al, 0ABh	;@0C409
; ENC_NO_OPERANDS_W: the encoder of the 16-bit instructions without operands: CBW, CMPSW, CWD,
; IRET, LEAVEW, LODSW, MOVSW, POPF, PUSHF, SCASW and STOSW.
ENC_NO_OPERANDS_W:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C40B
	call	EMIT_PENDING_PROLOG	;@0C40E
	jne	@@1	;@0C411
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C413
	call	ENC_NO_OPERANDS_W_BODY	;@0C417
	jmp	END_OF_STATEMENT	;@0C41A
@@1:	jmp	SKIP_REST_OF_LINE	;@0C41D
; INS_LOCK: the LOCK instruction.
INS_LOCK:	mov	al, 0F0h	;@0C420
	jmp	short ENC_PREFIX	;@0C422
; INS_REP: the REP, REPE and REPZ instructions.
INS_REP:	mov	al, 0F3h	;@0C424
	jmp	short ENC_PREFIX	;@0C426
; INS_REPNE: the REPNE and REPNZ instructions.
INS_REPNE:	mov	al, 0F2h	;@0C428
; ENC_PREFIX: the encoder of the prefixes: LOCK, REP and REPNE (AL the prefix byte); after the
; byte PREFIX_EMITTED is set and the rest of the line is dispatched as a statement of its own
; (STATEMENT_DISPATCHER).
ENC_PREFIX:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C42A
	call	EMIT_PENDING_PROLOG	;@0C42D
	jne	@@1	;@0C430
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C432
	call	ENC_PREFIX_BODY	;@0C436
	mov	byte ptr ds:[PREFIX_EMITTED], 0FFh	;@0C439
@@1:	jmp	word ptr ds:[STATEMENT_DISPATCHER]	;@0C43E
; INS_SEGCS: the SEGCS instruction.
INS_SEGCS:	mov	al, 2Eh	;@0C442
	jmp	short ENC_SEGMENT_PREFIX	;@0C444
; INS_SEGDS: the SEGDS instruction.
INS_SEGDS:	mov	al, 3Eh	;@0C446
	jmp	short ENC_SEGMENT_PREFIX	;@0C448
; INS_SEGSS: the SEGSS instruction.
INS_SEGSS:	mov	al, 36h	;@0C44A
	jmp	short ENC_SEGMENT_PREFIX	;@0C44C
; INS_SEGES: the SEGES instruction.
INS_SEGES:	mov	al, 26h	;@0C44E
	jmp	short ENC_SEGMENT_PREFIX	;@0C450
; INS_SEGFS: the SEGFS instruction.
INS_SEGFS:	mov	al, 64h	;@0C452
	jmp	short ENC_SEGMENT_PREFIX	;@0C454
; INS_SEGGS: the SEGGS instruction.
INS_SEGGS:	mov	al, 65h	;@0C456
; ENC_SEGMENT_PREFIX: the encoder of the segment-override prefixes: SEGCS, SEGDS, SEGES, SEGFS,
; SEGGS and SEGSS; the rest of the line is then dispatched as a statement of its own.
ENC_SEGMENT_PREFIX:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C458
	call	EMIT_PENDING_PROLOG	;@0C45B
	jne	@@1	;@0C45E
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C460
	call	ENC_SEGMENT_PREFIX_BODY	;@0C464
	mov	byte ptr ds:[PREFIX_EMITTED], 0FFh	;@0C467
@@1:	jmp	word ptr ds:[STATEMENT_DISPATCHER]	;@0C46C
; INS_RET: the RET instruction: near or far by the current procedure (RADIX_AND_STACK_FLAGS 10h).
; With an operand RET_OPERAND emits the pop-count form (C2h/CAh); without one, inside a procedure
; (RADIX_AND_STACK_FLAGS 20h) with a language (PROC_LANGUAGE_FLAGS 10h) the procedure's exit code
; (EMIT_EPILOG), otherwise C3h/CBh.
INS_RET:	call	EMIT_PENDING_PROLOG	;@0C470
	jne	INS_RET_SKIP	;@0C473
	call	PARSE_OPERAND	;@0C475
	jne	@@3	;@0C478
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@0C47A
	jne	@@1	;@0C47F
	mov	cl, 0C2h	;@0C481
	jmp	short @@2	;@0C483
@@1:	mov	cl, 0CAh	;@0C485
@@2:	call	RET_OPERAND	;@0C487
	jmp	END_OF_STATEMENT	;@0C48A
@@3:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 20h	;@0C48D
	je	@@4	;@0C492
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 10h	;@0C494
	je	@@4	;@0C499
	call	EMIT_EPILOG	;@0C49B
	jmp	END_OF_STATEMENT	;@0C49E
@@4:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@0C4A1
	jne	@@5	;@0C4A6
	mov	cl, 0C3h	;@0C4A8
	jmp	short @@6	;@0C4AA
@@5:	mov	cl, 0CBh	;@0C4AC
@@6:	call	EMIT_OPCODE_CL	;@0C4AE
	jmp	END_OF_STATEMENT	;@0C4B1
; INS_RET_SKIP: skip the rest of the line: a jump island placed after INS_RET.
INS_RET_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C4B4
; INS_RETCODE: the RETCODE instruction: RETF when the model has far code (MODEL_AND_LANGUAGE 2:
; MEDIUM, LARGE, HUGE, TCHUGE and TPASCAL), else RETN.
INS_RETCODE:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 2	;@0C4B7
	jne	INS_RETF	;@0C4BC
; INS_RETN: the RETN instruction.
INS_RETN:	mov	al, 0C2h	;@0C4BE
	jmp	short ENC_EXPLICIT_RET	;@0C4C0
; INS_RETF: the RETF instruction.
INS_RETF:	mov	al, 0CAh	;@0C4C2
; ENC_EXPLICIT_RET: the encoder of the returns with a stated distance: RETN (AL 0C2h), RETF (AL
; 0CAh), and RETCODE through one of them. With an operand RET_OPERAND emits the pop-count form
; (C2h/CAh); without one the plain return (C3h/CBh). Unlike INS_RET it never emits the procedure's
; exit code (formerly ENC_FAR_RETURN).
ENC_EXPLICIT_RET:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C4C4
	call	EMIT_PENDING_PROLOG	;@0C4C7
	jne	INS_RET_SKIP	;@0C4CA
	call	PARSE_OPERAND	;@0C4CC
	jne	@@1	;@0C4CF
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C4D1
	call	RET_OPERAND	;@0C4D5
	jmp	END_OF_STATEMENT	;@0C4D8
@@1:	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C4DB
	or	cl, 1	;@0C4DF
	call	EMIT_OPCODE_CL	;@0C4E2
	jmp	END_OF_STATEMENT	;@0C4E5
; INS_JMP: the JMP instruction.
INS_JMP:	call	EMIT_PENDING_PROLOG	;@0C4E8
	jne	INS_RET_SKIP	;@0C4EB
	call	NEED_OPERAND	;@0C4ED
	call	ENC_JMP	;@0C4F0
	jmp	END_OF_STATEMENT	;@0C4F3
; INS_JA: the JA and JNBE instructions.
INS_JA:	mov	al, 77h	;@0C4F6
	jmp	short ENC_JCC	;@0C4F8
; INS_JBE: the JBE and JNA instructions.
INS_JBE:	mov	al, 76h	;@0C4FA
	jmp	short ENC_JCC	;@0C4FC
; INS_JB: the JB, JNAE and JC instructions.
INS_JB:	mov	al, 72h	;@0C4FE
	jmp	short ENC_JCC	;@0C500
; INS_JAE: the JAE, JNB and JNC instructions.
INS_JAE:	mov	al, 73h	;@0C502
	jmp	short ENC_JCC	;@0C504
; INS_JE: the JE and JZ instructions.
INS_JE:	mov	al, 74h	;@0C506
	jmp	short ENC_JCC	;@0C508
; INS_JNE: the JNE and JNZ instructions.
INS_JNE:	mov	al, 75h	;@0C50A
	jmp	short ENC_JCC	;@0C50C
; INS_JG: the JG and JNLE instructions.
INS_JG:	mov	al, 7Fh	;@0C50E
	jmp	short ENC_JCC	;@0C510
; INS_JLE: the JLE and JNG instructions.
INS_JLE:	mov	al, 7Eh	;@0C512
	jmp	short ENC_JCC	;@0C514
; INS_JL: the JL and JNGE instructions.
INS_JL:	mov	al, 7Ch	;@0C516
	jmp	short ENC_JCC	;@0C518
; INS_JGE: the JGE and JNL instructions.
INS_JGE:	mov	al, 7Dh	;@0C51A
	jmp	short ENC_JCC	;@0C51C
; INS_JO: the JO instruction.
INS_JO:	mov	al, 70h	;@0C51E
	jmp	short ENC_JCC	;@0C520
; INS_JNO: the JNO instruction.
INS_JNO:	mov	al, 71h	;@0C522
	jmp	short ENC_JCC	;@0C524
; INS_JS: the JS instruction.
INS_JS:	mov	al, 78h	;@0C526
	jmp	short ENC_JCC	;@0C528
; INS_JNS: the JNS instruction.
INS_JNS:	mov	al, 79h	;@0C52A
	jmp	short ENC_JCC	;@0C52C
; INS_JNP: the JNP and JPO instructions.
INS_JNP:	mov	al, 7Bh	;@0C52E
	jmp	short ENC_JCC	;@0C530
; INS_JP: the JP and JPE instructions.
INS_JP:	mov	al, 7Ah	;@0C532
; ENC_JCC: the encoder of the conditional jumps: JA, JAE, JB, JBE, JE, JG, JGE, JL, JLE, JNE,
; JNO, JNP, JNS, JO, JP and JS.
ENC_JCC:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C534
	call	EMIT_PENDING_PROLOG	;@0C537
	jne	ENC_LOOP_SKIP	;@0C53A
	call	NEED_OPERAND	;@0C53C
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C53F
	call	ENC_JCC_BODY	;@0C543
	jmp	END_OF_STATEMENT	;@0C546
; INS_LOOP: the LOOP instruction.
INS_LOOP:	mov	al, 0E2h	;@0C549
	jmp	short ENC_LOOP	;@0C54B
; INS_LOOPE: the LOOPE and LOOPZ instructions.
INS_LOOPE:	mov	al, 0E1h	;@0C54D
	jmp	short ENC_LOOP	;@0C54F
; INS_LOOPNE: the LOOPNE and LOOPNZ instructions.
INS_LOOPNE:	mov	al, 0E0h	;@0C551
; ENC_LOOP: the encoder of the loops: LOOP, LOOPE and LOOPNE.
ENC_LOOP:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C553
	call	EMIT_PENDING_PROLOG	;@0C556
	jne	ENC_LOOP_SKIP	;@0C559
	call	NEED_OPERAND	;@0C55B
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C55E
	call	ENC_LOOP_BODY	;@0C562
	jmp	END_OF_STATEMENT	;@0C565
; ENC_LOOP_SKIP: skip the rest of the line: a jump island placed after ENC_LOOP.
ENC_LOOP_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C568
; INS_JCXZ: the JCXZ instruction.
INS_JCXZ:	mov	al, 0E3h	;@0C56B
	jmp	short ENC_LOOP_16	;@0C56D
; INS_LOOPW: the LOOPW instruction.
INS_LOOPW:	mov	al, 0E2h	;@0C56F
	jmp	short ENC_LOOP_16	;@0C571
; INS_LOOPWE: the LOOPWE and LOOPWZ instructions.
INS_LOOPWE:	mov	al, 0E1h	;@0C573
	jmp	short ENC_LOOP_16	;@0C575
; INS_LOOPWNE: the LOOPWNE and LOOPWNZ instructions.
INS_LOOPWNE:	mov	al, 0E0h	;@0C577
; ENC_LOOP_16: the encoder of the 16-bit-count loops and jumps: JCXZ, LOOPW, LOOPWE and
; LOOPWNE.
ENC_LOOP_16:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C579
	call	EMIT_PENDING_PROLOG	;@0C57C
	jne	ENC_LOOP_SKIP	;@0C57F
	call	NEED_OPERAND	;@0C581
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C584
	call	ENC_LOOP_16_BODY	;@0C588
	jmp	END_OF_STATEMENT	;@0C58B
; INS_MOV: the MOV instruction.
INS_MOV:	call	EMIT_PENDING_PROLOG	;@0C58E
	jne	ENC_LOOP_SKIP	;@0C591
	call	PARSE_TWO_OPERANDS	;@0C593
	call	ENC_MOV	;@0C596
	jmp	END_OF_STATEMENT	;@0C599
; DIR_PCT_NEWPAGE: the %NEWPAGE directive.
DIR_PCT_NEWPAGE:	call	DIRECTIVE_START_LIST	;@0C59C
	jne	DIR_PAGE_SKIP	;@0C59F
	push	si	;@0C5A1
	call	far ptr LIST_PAGE_BREAK	;@0C5A2
	pop	si	;@0C5A7
	jmp	END_OF_STATEMENT	;@0C5A8
; DIR_PAGE: the PAGE directive.
DIR_PAGE:	call	DIRECTIVE_START_LIST	;@0C5AB
	jne	DIR_PAGE_SKIP	;@0C5AE
	call	NEXT_TOKEN	;@0C5B0
	jne	@@2	;@0C5B3
	cmp	ax, word ptr ds:[KW_PLUS]	; "+"	;@0C5B5
	jne	PAGE_SIZE	;@0C5B9
	add	si, 2	;@0C5BB
	call	NEXT_TOKEN	;@0C5BE
	jne	@@1	;@0C5C1
	sub	si, 2	;@0C5C3
	jmp	short PAGE_SIZE	;@0C5C6
@@1:	push	si	;@0C5C8
	call	far ptr LIST_NEXT_SECTION	;@0C5C9
	pop	si	;@0C5CE
	jmp	END_OF_STATEMENT	;@0C5CF
@@2:	push	si	;@0C5D2
	call	far ptr LIST_PAGE_BREAK	;@0C5D3
	pop	si	;@0C5D8
	jmp	END_OF_STATEMENT	;@0C5D9
; DIR_PAGE_SKIP: skip the rest of the line: a jump island placed after DIR_PAGE.
DIR_PAGE_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C5DC
; DIR_PCT_PAGESIZE: the %PAGESIZE directive.
DIR_PCT_PAGESIZE:	call	DIRECTIVE_START_LIST	;@0C5DF
	jne	DIR_PAGE_SKIP	;@0C5E2
; PAGE_SIZE: PAGE's operands: the page length, then (after a comma) its width.
PAGE_SIZE:	call	PARSE_OPERAND	;@0C5E4
	jne	@@1	;@0C5E7
	call	OPERAND_VALUE	;@0C5E9
	push	si	;@0C5EC
	mov	cx, ax	;@0C5ED
	call	far ptr SET_PAGE_LENGTH	;@0C5EF
	pop	si	;@0C5F4
@@1:	call	NEXT_TOKEN	;@0C5F5
	jne	DIR_PAGE_SKIP	;@0C5F8
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0C5FA
	jne	@@2	;@0C5FE
	add	si, 2	;@0C600
	call	PARSE_OPERAND	;@0C603
	jne	@@2	;@0C606
	call	OPERAND_VALUE	;@0C608
	push	si	;@0C60B
	mov	cx, ax	;@0C60C
	call	far ptr SET_PAGE_WIDTH	;@0C60E
	pop	si	;@0C613
@@2:	jmp	END_OF_STATEMENT	;@0C614
; DIR_TITLE: the TITLE directive.
DIR_TITLE:	call	DIRECTIVE_START_CTL	;@0C617
	jne	ERROR_NEED_QUOTED_RET	;@0C61A
	call	RESTART_STATEMENT	;@0C61C
	call	REST_OF_LINE	;@0C61F
	je	TITLE_TEXT	;@0C622
	xor	cx, cx	;@0C624
	jmp	short TITLE_TEXT	;@0C626
; DIR_PCT_TITLE: the %TITLE directive.
DIR_PCT_TITLE:	call	DIRECTIVE_START_CTL	;@0C628
	jne	DIR_PAGE_SKIP	;@0C62B
	call	NEXT_TOKEN	;@0C62D
	jne	ERROR_NEED_QUOTED	;@0C630
	call	NOT_A_NAME_2	;@0C632
	jne	ERROR_NEED_QUOTED	;@0C635
	add	si, 2	;@0C637
	mov	es, ax	;@0C63A
	call	SYMBOL_NAME	;@0C63C
	xor	ah, ah	;@0C63F
	call	NUMBER_VALUE	;@0C641
; TITLE_TEXT, SUBTITLE_TEXT: TITLE's and SUBTTL's text: kept (the title at 51ABh) and given to
; the listing.
TITLE_TEXT:	push	si	;@0C644
	mov	si, bx	;@0C645
	push	ss	;@0C647
	pop	es	;@0C648
	mov	di, SIMPLIFIED_SEG_DEPTH+1	;@0C649
	mov	word ptr ds:[TITLE_LENGTH], cx	;@0C64C
	shr	cx, 1	;@0C650
	rep movsw	;@0C652
	rcl	cx, 1	;@0C654
	rep movsb	;@0C656
	pop	si	;@0C658
	jmp	END_OF_STATEMENT	;@0C659
; ERROR_NEED_QUOTED: "Need quoted string".
ERROR_NEED_QUOTED:	mov	cx, 7Ch	;@0C65C
	call	ERROR_REPORT	;@0C65F
	jmp	END_OF_STATEMENT	;@0C662
; ERROR_NEED_QUOTED_RET: return: a jump island placed after ERROR_NEED_QUOTED.
ERROR_NEED_QUOTED_RET:	ret	;@0C665
; DIR_SUBTTL: the SUBTTL directive.
DIR_SUBTTL:	call	DIRECTIVE_START_LIST	;@0C666
	jne	ERROR_NEED_QUOTED_RET	;@0C669
	call	RESTART_STATEMENT	;@0C66B
	call	REST_OF_LINE	;@0C66E
	je	SUBTITLE_TEXT	;@0C671
	xor	cx, cx	;@0C673
	jmp	short SUBTITLE_TEXT	;@0C675
; DIR_PCT_SUBTTL: the %SUBTTL directive.
DIR_PCT_SUBTTL:	call	DIRECTIVE_START_LIST	;@0C677
	jne	DIR_PCT_BIN_SKIP	;@0C67A
	call	NEXT_TOKEN	;@0C67C
	jne	ERROR_NEED_QUOTED	;@0C67F
	call	NOT_A_NAME_2	;@0C681
	jne	ERROR_NEED_QUOTED	;@0C684
	add	si, 2	;@0C686
	mov	es, ax	;@0C689
	call	SYMBOL_NAME	;@0C68B
	xor	ah, ah	;@0C68E
	call	NUMBER_VALUE	;@0C690
SUBTITLE_TEXT:	mov	di, bx	;@0C693
	push	ss	;@0C695
	pop	es	;@0C696
	call	far ptr SET_SUBTITLE	;@0C697
	jmp	END_OF_STATEMENT	;@0C69C
; DIR_PCT_DEPTH: the %DEPTH directive.
DIR_PCT_DEPTH:	call	DIRECTIVE_START_LIST	;@0C69F
	jne	DIR_PCT_BIN_SKIP	;@0C6A2
	call	NEED_OPERAND	;@0C6A4
	call	OPERAND_VALUE	;@0C6A7
	push	si	;@0C6AA
	mov	cx, ax	;@0C6AB
	call	far ptr SET_DEPTH_WIDTH	;@0C6AD
	pop	si	;@0C6B2
	jmp	END_OF_STATEMENT	;@0C6B3
; DIR_PCT_LINUM: the %LINUM directive.
DIR_PCT_LINUM:	call	DIRECTIVE_START_LIST	;@0C6B6
	jne	DIR_PCT_BIN_SKIP	;@0C6B9
	call	NEED_OPERAND	;@0C6BB
	call	OPERAND_VALUE	;@0C6BE
	push	si	;@0C6C1
	mov	cx, ax	;@0C6C2
	call	far ptr SET_LINUM_WIDTH	;@0C6C4
	pop	si	;@0C6C9
	jmp	END_OF_STATEMENT	;@0C6CA
; DIR_PCT_PCNT: the %PCNT directive.
DIR_PCT_PCNT:	call	DIRECTIVE_START_LIST	;@0C6CD
	jne	DIR_PCT_BIN_SKIP	;@0C6D0
	call	NEED_OPERAND	;@0C6D2
	call	OPERAND_VALUE	;@0C6D5
	push	si	;@0C6D8
	mov	cx, ax	;@0C6D9
	call	far ptr SET_PCNT_WIDTH	;@0C6DB
	pop	si	;@0C6E0
	jmp	END_OF_STATEMENT	;@0C6E1
; DIR_PCT_BIN: the %BIN directive.
DIR_PCT_BIN:	call	DIRECTIVE_START_LIST	;@0C6E4
	jne	DIR_PCT_BIN_SKIP	;@0C6E7
	call	NEED_OPERAND	;@0C6E9
	call	OPERAND_VALUE	;@0C6EC
	push	si	;@0C6EF
	mov	cx, ax	;@0C6F0
	call	far ptr SET_BIN_WIDTH	;@0C6F2
	pop	si	;@0C6F7
	jmp	END_OF_STATEMENT	;@0C6F8
; DIR_PCT_BIN_SKIP: skip the rest of the line: a jump island placed after DIR_PCT_BIN.
DIR_PCT_BIN_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C6FB
; DIR_PCT_TEXT: the %TEXT directive.
DIR_PCT_TEXT:	call	DIRECTIVE_START_LIST	;@0C6FE
	jne	DIR_PCT_BIN_SKIP	;@0C701
	call	NEED_OPERAND	;@0C703
	call	OPERAND_VALUE	;@0C706
	push	si	;@0C709
	mov	cx, ax	;@0C70A
	call	far ptr SET_TEXT_WIDTH	;@0C70C
	pop	si	;@0C711
	jmp	END_OF_STATEMENT	;@0C712
; DIR_PCT_TABSIZE: the %TABSIZE directive.
DIR_PCT_TABSIZE:	call	DIRECTIVE_START_LIST	;@0C715
	jne	DIR_PCT_BIN_SKIP	;@0C718
	call	NEED_OPERAND	;@0C71A
	call	OPERAND_VALUE	;@0C71D
	push	si	;@0C720
	mov	cx, ax	;@0C721
	call	far ptr SET_TAB_SIZE	;@0C723
	pop	si	;@0C728
	jmp	END_OF_STATEMENT	;@0C729
; DIR_PCT_TRUNC: the %TRUNC directive.
DIR_PCT_TRUNC:	call	DIRECTIVE_START_CTL	;@0C72C
	jne	DIR_PCT_BIN_SKIP	;@0C72F
	or	word ptr ds:[LISTING_FLAGS], 40h	;@0C731
	jmp	END_OF_STATEMENT	;@0C736
; DIR_PCT_NOTRUNC: the %NOTRUNC directive.
DIR_PCT_NOTRUNC:	call	DIRECTIVE_START_CTL	;@0C739
	jne	DIR_PCT_BIN_SKIP	;@0C73C
	and	word ptr ds:[LISTING_FLAGS], -41h	;@0C73E
	jmp	END_OF_STATEMENT	;@0C743
; DIR_PCT_SYMS: the %SYMS directive.
DIR_PCT_SYMS:	call	DIRECTIVE_START_CTL	;@0C746
	jne	DIR_PCT_CREFUREF_SKIP	;@0C749
	or	word ptr ds:[LISTING_FLAGS], 80h	;@0C74B
	jmp	END_OF_STATEMENT	;@0C751
; DIR_PCT_NOSYMS: the %NOSYMS directive.
DIR_PCT_NOSYMS:	call	DIRECTIVE_START_CTL	;@0C754
	jne	DIR_PCT_CREFUREF_SKIP	;@0C757
	and	word ptr ds:[LISTING_FLAGS], 0FF7Fh	;@0C759
	jmp	END_OF_STATEMENT	;@0C75F
; DIR_PCT_CREFALL: the %CREFALL directive.
DIR_PCT_CREFALL:	call	DIRECTIVE_START_CTL	;@0C762
	jne	DIR_PCT_CREFUREF_SKIP	;@0C765
	and	word ptr ds:[LISTING_FLAGS], 0FCFFh	;@0C767
	jmp	END_OF_STATEMENT	;@0C76D
; DIR_PCT_CREFREF: the %CREFREF directive.
DIR_PCT_CREFREF:	call	DIRECTIVE_START_CTL	;@0C770
	jne	DIR_PCT_CREFUREF_SKIP	;@0C773
	and	word ptr ds:[LISTING_FLAGS], 0FEFFh	;@0C775
	or	word ptr ds:[LISTING_FLAGS], 200h	;@0C77B
	jmp	END_OF_STATEMENT	;@0C781
; DIR_PCT_CREFUREF: the %CREFUREF directive.
DIR_PCT_CREFUREF:	call	DIRECTIVE_START_CTL	;@0C784
	jne	DIR_PCT_CREFUREF_SKIP	;@0C787
	and	word ptr ds:[LISTING_FLAGS], 0FDFFh	;@0C789
	or	word ptr ds:[LISTING_FLAGS], 100h	;@0C78F
	jmp	END_OF_STATEMENT	;@0C795
; DIR_PCT_CREFUREF_SKIP: skip the rest of the line: a jump island placed after DIR_PCT_CREFUREF.
DIR_PCT_CREFUREF_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C798
; DIR_PCT_CREF: the %CREF and .CREF directives.
DIR_PCT_CREF:	call	DIRECTIVE_START_CTL	;@0C79B
	jne	DIR_PCT_CREFUREF_SKIP	;@0C79E
	or	word ptr ds:[LISTING_FLAGS], 0C00h	;@0C7A0
	jmp	END_OF_STATEMENT	;@0C7A6
; DIR_PCT_NOCREF: the %NOCREF and .XCREF directives.
DIR_PCT_NOCREF:	call	DIRECTIVE_START_CTL	;@0C7A9
	jne	DIR_PCT_CREFUREF_SKIP	;@0C7AC
	call	NEXT_TOKEN_RAW	;@0C7AE
	jne	NOCREF_ALL	;@0C7B1
	call	NOT_A_NAME	;@0C7B3
	je	NOCREF_ALL	;@0C7B6
	test	byte ptr ds:[PASS_FLAGS], 1	;@0C7B8
	je	DIR_PCT_CREFUREF_SKIP	;@0C7BD
	mov	bx, offset NOCREF_NAME	;@0C7BF
	call	PARSE_LIST	;@0C7C2
	jmp	END_OF_STATEMENT	;@0C7C5
; RETURN_NOT_ZERO_2: return with the zero flag clear.
RETURN_NOT_ZERO_2:	xor	al, al	;@0C7C8
	dec	al	;@0C7CA
; DIR_PCT_NOCREF_RET: return: a jump island placed after DIR_PCT_NOCREF.
DIR_PCT_NOCREF_RET:	ret	;@0C7CC
; NOCREF_ALL, NOCREF_NAME: %NOCREF without names: cross-referencing stopped (LISTING_FLAGS 400h
; cleared); NOCREF_NAME: the PARSE_LIST item routine for %NOCREF's names (BX 0C7D6h, in the
; listing pass only): each name gets a cross-reference entry of kind 2 (FAR_XREF_NOTE_KIND_2),
; zero flag set; zero flag clear at the end of the line or for a word that is not a name.
NOCREF_ALL:	and	word ptr ds:[LISTING_FLAGS], 0FBFFh	;@0C7CD
	jmp	END_OF_STATEMENT	;@0C7D3
NOCREF_NAME:	call	NEXT_TOKEN_RAW	;@0C7D6
	jne	DIR_PCT_NOCREF_RET	;@0C7D9
	mov	ax, dx	;@0C7DB
	call	NOT_A_NAME	;@0C7DD
	je	RETURN_NOT_ZERO_2	;@0C7E0
	add	si, 2	;@0C7E2
	push	si	;@0C7E5
	call	far ptr FAR_XREF_NOTE_KIND_2	;@0C7E6
	pop	si	;@0C7EB
	xor	al, al	;@0C7EC
	ret	;@0C7EE
; DIR_PCT_TOC: the %TOC directive.
DIR_PCT_TOC:	call	DIRECTIVE_START_CTL	;@0C7EF
	jne	DIR_PCT_PUSHLCTL_SKIP	;@0C7F2
	or	word ptr ds:[LISTING_FLAGS], 1000h	;@0C7F4
	jmp	END_OF_STATEMENT	;@0C7FA
; DIR_PCT_NOTOC: the %NOTOC directive.
DIR_PCT_NOTOC:	call	DIRECTIVE_START_CTL	;@0C7FD
	jne	DIR_PCT_PUSHLCTL_SKIP	;@0C800
	and	word ptr ds:[LISTING_FLAGS], 0EFFFh	;@0C802
	jmp	END_OF_STATEMENT	;@0C808
; DIR_PCT_PUSHLCTL: the %PUSHLCTL directive.
DIR_PCT_PUSHLCTL:	call	DIRECTIVE_START_LIST	;@0C80B
	jne	DIR_PCT_PUSHLCTL_SKIP	;@0C80E
	mov	al, byte ptr ds:[LISTCTL_DEPTH]	;@0C810
	cmp	al, 10h	;@0C813
	je	DIR_PCT_PUSHLCTL_DONE	;@0C815
	xor	ah, ah	;@0C817
	shl	ax, 1	;@0C819
	mov	bx, ax	;@0C81B
	mov	ax, word ptr ds:[LISTING_FLAGS]	;@0C81D
	mov	word ptr [bx+LISTING_CONTROL_STACK], ax	;@0C820
	inc	byte ptr ds:[LISTCTL_DEPTH]	;@0C824
; DIR_PCT_PUSHLCTL_DONE: end the statement: a jump island placed after DIR_PCT_PUSHLCTL.
DIR_PCT_PUSHLCTL_DONE:	jmp	END_OF_STATEMENT	;@0C828
; DIR_PCT_PUSHLCTL_SKIP: skip the rest of the line: a jump island placed after DIR_PCT_PUSHLCTL.
DIR_PCT_PUSHLCTL_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C82B
; DIR_PCT_POPLCTL: the %POPLCTL directive.
DIR_PCT_POPLCTL:	call	DIRECTIVE_START_LIST	;@0C82E
	jne	DIR_PCT_PUSHLCTL_SKIP	;@0C831
	mov	al, byte ptr ds:[LISTCTL_DEPTH]	;@0C833
	and	al, al	;@0C836
	je	DIR_PCT_PUSHLCTL_DONE	;@0C838
	dec	al	;@0C83A
	xor	ah, ah	;@0C83C
	shl	ax, 1	;@0C83E
	mov	bx, ax	;@0C840
	mov	ax, word ptr [bx+LISTING_CONTROL_STACK]	;@0C842
	mov	word ptr ds:[LISTING_FLAGS], ax	;@0C846
	dec	byte ptr ds:[LISTCTL_DEPTH]	;@0C849
	jmp	END_OF_STATEMENT	;@0C84D
; DIR_DOT_XALL: the .XALL directive.
DIR_DOT_XALL:	call	DIRECTIVE_START_CTL	;@0C850
	jne	DIR_PCT_PUSHLCTL_SKIP	;@0C853
	or	word ptr ds:[LISTING_FLAGS], 8	;@0C855
	and	word ptr ds:[LISTING_FLAGS], -21h	;@0C85A
	jmp	END_OF_STATEMENT	;@0C85F
; DIR_PCT_MACS: the %MACS and .LALL directives.
DIR_PCT_MACS:	call	DIRECTIVE_START_CTL	;@0C862
	jne	DIR_PCT_PUSHLCTL_SKIP	;@0C865
	or	word ptr ds:[LISTING_FLAGS], 28h	;@0C867
	jmp	END_OF_STATEMENT	;@0C86C
; DIR_PCT_NOMACS: the %NOMACS and .SALL directives.
DIR_PCT_NOMACS:	call	DIRECTIVE_START_CTL	;@0C86F
	jne	DIR_PCT_PUSHLCTL_SKIP	;@0C872
	and	word ptr ds:[LISTING_FLAGS], -9	;@0C874
	jmp	END_OF_STATEMENT	;@0C879
; DIR_PCT_CTLS: the %CTLS directive.
DIR_PCT_CTLS:	call	DIRECTIVE_START_CTL	;@0C87C
	jne	DIR_PCT_PUSHLCTL_SKIP	;@0C87F
	or	word ptr ds:[LISTING_FLAGS], 2	;@0C881
	jmp	END_OF_STATEMENT	;@0C886
; DIR_PCT_NOCTLS: the %NOCTLS directive.
DIR_PCT_NOCTLS:	call	DIRECTIVE_START_CTL	;@0C889
	jne	DIR_PCT_PUSHLCTL_SKIP	;@0C88C
	and	word ptr ds:[LISTING_FLAGS], -3	;@0C88E
	jmp	END_OF_STATEMENT	;@0C893
; DIR_PCT_CONDS: the %CONDS and .LFCOND directives.
DIR_PCT_CONDS:	call	DIRECTIVE_START_CTL	;@0C896
	jne	DIR_PCT_NOINCL_SKIP	;@0C899
	or	word ptr ds:[LISTING_FLAGS], 10h	;@0C89B
	jmp	END_OF_STATEMENT	;@0C8A0
; DIR_PCT_NOCONDS: the %NOCONDS and .SFCOND directives.
DIR_PCT_NOCONDS:	call	DIRECTIVE_START_CTL	;@0C8A3
	jne	DIR_PCT_NOINCL_SKIP	;@0C8A6
	and	word ptr ds:[LISTING_FLAGS], -11h	;@0C8A8
	jmp	END_OF_STATEMENT	;@0C8AD
; DIR_DOT_TFCOND: the .TFCOND directive.
DIR_DOT_TFCOND:	call	DIRECTIVE_START_CTL	;@0C8B0
	jne	DIR_PCT_NOINCL_SKIP	;@0C8B3
	xor	word ptr ds:[LISTING_FLAGS], 10h	;@0C8B5
	jmp	END_OF_STATEMENT	;@0C8BA
; DIR_PCT_INCL: the %INCL directive.
DIR_PCT_INCL:	call	DIRECTIVE_START_CTL	;@0C8BD
	jne	DIR_PCT_NOINCL_SKIP	;@0C8C0
	or	word ptr ds:[LISTING_FLAGS], 4	;@0C8C2
	jmp	END_OF_STATEMENT	;@0C8C7
; DIR_PCT_NOINCL: the %NOINCL directive.
DIR_PCT_NOINCL:	call	DIRECTIVE_START_CTL	;@0C8CA
	jne	DIR_PCT_NOINCL_SKIP	;@0C8CD
	and	word ptr ds:[LISTING_FLAGS], -5	;@0C8CF
	jmp	END_OF_STATEMENT	;@0C8D4
; DIR_PCT_NOINCL_SKIP: skip the rest of the line: a jump island placed after DIR_PCT_NOINCL.
DIR_PCT_NOINCL_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C8D7
; DIR_PCT_LIST: the %LIST and .LIST directives.
DIR_PCT_LIST:	call	DIRECTIVE_START_CTL	;@0C8DA
	jne	DIR_PCT_NOINCL_SKIP	;@0C8DD
	or	word ptr ds:[LISTING_FLAGS], 1	;@0C8DF
	jmp	END_OF_STATEMENT	;@0C8E4
; DIR_PCT_NOLIST: the %NOLIST and .XLIST directives.
DIR_PCT_NOLIST:	call	DIRECTIVE_START_CTL	;@0C8E7
	jne	DIR_PCT_NOINCL_SKIP	;@0C8EA
	and	word ptr ds:[LISTING_FLAGS], -2	;@0C8EC
	jmp	END_OF_STATEMENT	;@0C8F1
; DIR_DOSSEG: the DOSSEG directive.
DIR_DOSSEG:	call	DIRECTIVE_START	;@0C8F4
	jne	DIR_PCT_NOINCL_SKIP	;@0C8F7
	call	NOTE_DOSSEG	;@0C8F9
	jmp	END_OF_STATEMENT	;@0C8FC
; DIR_STARTUPCODE: the STARTUPCODE and .STARTUP directives.
DIR_STARTUPCODE:	call	DIRECTIVE_START	;@0C8FF
	jne	DIR_PCT_NOINCL_SKIP	;@0C902
	cmp	byte ptr ds:[STARTUP_SEEN], 0	;@0C904
	jne	@@1	;@0C909
	call	EMIT_STARTUP	;@0C90B
	mov	byte ptr ds:[STARTUP_SEEN], 0FFh	;@0C90E
	jmp	END_OF_STATEMENT	;@0C913
@@1:	mov	cx, 86h	;@0C916
	call	ERROR_REPORT	;@0C919
	jmp	END_OF_STATEMENT	;@0C91C
; DIR_MODEL: the MODEL and .MODEL directives.
DIR_MODEL:	call	DIRECTIVE_START	;@0C91F
	jne	DIR_PCT_NOINCL_SKIP	;@0C922
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0C924
	je	@@1	;@0C929
	mov	cx, 49h	;@0C92B
	jmp	ERROR_REPORT	;@0C92E
@@1:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 0	;@0C931
	mov	byte ptr ds:[MODEL_PROLOG_TYPE], 0	;@0C936
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], 3Fh	;@0C93B
; MODEL_ARGUMENTS: the MODEL directive's words: the next word is looked up among the 10 keywords
; at 57ACh (FARSTACK, NEARSTACK, TINY, SMALL, MEDIUM, COMPACT, LARGE, HUGE, TCHUGE, TPASCAL) and
; its handler in MODEL_WORD_HANDLERS (2056h) is jumped to. FARSTACK and NEARSTACK come back here
; for the next word; the models other than TPASCAL go on at MODEL_DGROUP, which after a comma
; parses the prolog type and language (and after a second comma a stack option); TPASCAL sets up
; its segments itself and ends the statement. A missing or unknown word is "Invalid model type".
MODEL_ARGUMENTS:	call	NEXT_TOKEN	;@0C940
	jne	@@1	;@0C943
	add	si, 2	;@0C945
	push	ss	;@0C948
	pop	es	;@0C949
	mov	di, SYM_DGROUP+28h	;@0C94A
	mov	cx, 0Ah	;@0C94D
	repne scasw	;@0C950
	jne	@@1	;@0C952
	mov	bx, 9	;@0C954
	sub	bx, cx	;@0C957
	shl	bx, 1	;@0C959
	jmp	word ptr [bx+MODEL_WORD_HANDLERS]	;@0C95B
@@1:	mov	cx, 5Bh	;@0C95F
	jmp	ERROR_REPORT	;@0C962
; MODEL_FARSTACK: the model or option FARSTACK of the MODEL directive.
MODEL_FARSTACK:	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], 40h	;@0C965
	jmp	MODEL_ARGUMENTS	;@0C96A
; MODEL_NEARSTACK: the model or option NEARSTACK of the MODEL directive.
MODEL_NEARSTACK:	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], 0BFh	;@0C96C
	jmp	MODEL_ARGUMENTS	;@0C971
; MODEL_TINY: the model or option TINY of the MODEL directive.
MODEL_TINY:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 5	;@0C973
	mov	byte ptr ds:[CODESIZE_TEXT], 30h	;@0C978
	mov	byte ptr ds:[DATASIZE_TEXT], 30h	;@0C97D
	mov	byte ptr ds:[MODEL_TEXT], 31h	;@0C982
	jmp	MODEL_DGROUP	;@0C987
; MODEL_SMALL: the model or option SMALL of the MODEL directive.
MODEL_SMALL:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@0C98A
	mov	byte ptr ds:[CODESIZE_TEXT], 30h	;@0C98F
	mov	byte ptr ds:[DATASIZE_TEXT], 30h	;@0C994
	mov	byte ptr ds:[MODEL_TEXT], 32h	;@0C999
	jmp	short MODEL_DGROUP	;@0C99E
; MODEL_MEDIUM: the model or option MEDIUM of the MODEL directive.
MODEL_MEDIUM:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 3	;@0C9A0
	mov	byte ptr ds:[CODESIZE_TEXT], 31h	;@0C9A5
	mov	byte ptr ds:[DATASIZE_TEXT], 30h	;@0C9AA
	mov	byte ptr ds:[MODEL_TEXT], 34h	;@0C9AF
	jmp	short MODEL_DGROUP	;@0C9B4
; MODEL_COMPACT: the model or option COMPACT of the MODEL directive.
MODEL_COMPACT:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 9	;@0C9B6
	mov	byte ptr ds:[CODESIZE_TEXT], 30h	;@0C9BB
	mov	byte ptr ds:[DATASIZE_TEXT], 31h	;@0C9C0
	mov	byte ptr ds:[MODEL_TEXT], 33h	;@0C9C5
	jmp	short MODEL_DGROUP	;@0C9CA
; MODEL_LARGE: the model or option LARGE of the MODEL directive.
MODEL_LARGE:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 0Bh	;@0C9CC
	mov	byte ptr ds:[CODESIZE_TEXT], 31h	;@0C9D1
	mov	byte ptr ds:[DATASIZE_TEXT], 31h	;@0C9D6
	mov	byte ptr ds:[MODEL_TEXT], 35h	;@0C9DB
	jmp	short MODEL_DGROUP	;@0C9E0
; MODEL_HUGE: the model or option HUGE of the MODEL directive.
MODEL_HUGE:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 0Bh	;@0C9E2
	mov	byte ptr ds:[CODESIZE_TEXT], 31h	;@0C9E7
	mov	byte ptr ds:[DATASIZE_TEXT], 32h	;@0C9EC
	mov	byte ptr ds:[MODEL_TEXT], 36h	;@0C9F1
	jmp	short MODEL_DGROUP	;@0C9F6
; MODEL_TCHUGE: the model or option TCHUGE of the MODEL directive.
MODEL_TCHUGE:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 8Bh	;@0C9F8
	mov	byte ptr ds:[CODESIZE_TEXT], 31h	;@0C9FD
	mov	byte ptr ds:[DATASIZE_TEXT], 32h	;@0CA02
	mov	byte ptr ds:[MODEL_TEXT], 37h	;@0CA07
; MODEL_DGROUP: the common end of the MODEL handlers other than TPASCAL: the model's text equates
; (MODEL_SYMBOLS); unless TCHUGE (MODEL_AND_LANGUAGE 80h), the group DGROUP defined
; (CHECK_GROUP_NAME; when the name DGROUP is taken by another kind of symbol all the segment work
; below is skipped) and @data set to it; @code set to DGROUP (kept only in the tiny model, where
; OPEN_CODESEG does not reset it); the code and data segments opened and closed again and the
; @-equates updated. Then the optional ", language" (with its prolog type: MODEL_PROLOG_TYPE, the
; language bits ORed into MODEL_AND_LANGUAGE, PROC_LANGUAGE_FLAGS; else "Missing or illegal
; language ID") and after it ", FARSTACK" or ", NEARSTACK" (through MODEL_STACKOPT_HANDLERS; else
; "Invalid model type"), ending in MODEL_ASSUMES.
MODEL_DGROUP:	call	MODEL_SYMBOLS	;@0CA0C
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 80h	;@0CA0F
	jne	@@1	;@0CA14
	mov	es, word ptr ds:[SYM_DGROUP]	; "DGROUP"	;@0CA16
	call	CHECK_GROUP_NAME	;@0CA1A
	jne	@@2	;@0CA1D
	call	XREF_DEF_IF_LISTING	;@0CA1F
	call	DEFINE_GROUP_SYMBOL	;@0CA22
	mov	es, word ptr ds:[SYM_DATA]	; "@data"	;@0CA25
	mov	ax, word ptr ds:[SYM_DGROUP]	; "DGROUP"	;@0CA29
	call	SET_TEXT_EQUATE	;@0CA2C
@@1:	mov	es, word ptr ds:[SYM_CODE]	; "@code"	;@0CA2F
	mov	ax, word ptr ds:[SYM_DGROUP]	; "DGROUP"	;@0CA33
	call	SET_TEXT_EQUATE	;@0CA36
	call	OPEN_CODESEG	;@0CA39
	call	OPEN_DATASEG	;@0CA3C
	call	CLOSE_SIMPLIFIED_SEGMENT	;@0CA3F
	call	UPDATE_SEGMENT_EQUATES	;@0CA42
@@2:	call	NEXT_TOKEN	;@0CA45
	jne	MODEL_ASSUMES	;@0CA48
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0CA4A
	jne	MODEL_ASSUMES	;@0CA4E
	add	si, 2	;@0CA50
	call	PARSE_PROLOG_TYPE_TOKEN	;@0CA53
	call	PARSE_LANGUAGE_TOKEN	;@0CA56
	jne	@@3	;@0CA59
	mov	al, byte ptr ds:[PARSED_PROLOG_TYPE]	;@0CA5B
	mov	byte ptr ds:[MODEL_PROLOG_TYPE], al	;@0CA5E
	mov	al, byte ptr ds:[PARSED_LANGUAGE]	;@0CA61
	or	byte ptr ds:[MODEL_AND_LANGUAGE], al	;@0CA64
	and	al, 30h	;@0CA68
	or	al, byte ptr ds:[MODEL_PROLOG_TYPE]	;@0CA6A
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], al	;@0CA6E
	call	NEXT_TOKEN	;@0CA71
	jne	MODEL_ASSUMES	;@0CA74
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0CA76
	jne	MODEL_ASSUMES	;@0CA7A
	add	si, 2	;@0CA7C
	call	NEXT_TOKEN	;@0CA7F
	jne	@@4	;@0CA82
	push	ss	;@0CA84
	pop	es	;@0CA85
	mov	di, SYM_DGROUP+28h	;@0CA86
	mov	cx, 2	;@0CA89
	repne scasw	;@0CA8C
	jne	@@4	;@0CA8E
	add	si, 2	;@0CA90
	mov	bx, 1	;@0CA93
	sub	bx, cx	;@0CA96
	shl	bx, 1	;@0CA98
	jmp	word ptr [bx+MODEL_STACKOPT_HANDLERS]	;@0CA9A
@@3:	mov	cx, 77h	;@0CA9E
	jmp	ERROR_REPORT	;@0CAA1
@@4:	mov	cx, 5Bh	;@0CAA4
	jmp	ERROR_REPORT	;@0CAA7
; STACKOPT_NEARSTACK: the stack option NEARSTACK.
STACKOPT_NEARSTACK:	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], 0BFh	;@0CAAA
	jmp	short MODEL_ASSUMES	;@0CAAF
; STACKOPT_FARSTACK: the stack option FARSTACK.
STACKOPT_FARSTACK:	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], 40h	;@0CAB1
; MODEL_ASSUMES: after MODEL: ASSUME DS and SS to DGROUP (SS to nothing with FARSTACK), and CS too
; in the tiny model (MODEL_AND_LANGUAGE 4); in the TCHUGE model (MODEL_AND_LANGUAGE 80h) DS and SS
; to nothing.
MODEL_ASSUMES:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 80h	;@0CAB6
	jne	@@4	;@0CABB
	mov	ax, word ptr ds:[SYM_DGROUP]	; "DGROUP"	;@0CABD
	mov	dx, ax	;@0CAC0
	call	TERM_SYMBOL	;@0CAC2
	push	es	;@0CAC5
	mov	cx, word ptr ds:[REGISTER_SYMBOLS+82]	; "DS"	;@0CAC6
	call	ASSUME_ITEM_VALUE	;@0CACA
	pop	es	;@0CACD
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 40h	;@0CACE
	jne	@@1	;@0CAD3
	push	es	;@0CAD5
	mov	cx, word ptr ds:[REGISTER_SYMBOLS+80]	; "SS"	;@0CAD6
	call	ASSUME_ITEM_VALUE	;@0CADA
	pop	es	;@0CADD
	jmp	short @@2	;@0CADE
@@1:	push	es	;@0CAE0
	call	NEW_OPERAND	;@0CAE1
	mov	cx, word ptr ds:[REGISTER_SYMBOLS+80]	; "SS"	;@0CAE4
	call	ASSUME_ITEM_VALUE	;@0CAE8
	pop	es	;@0CAEB
@@2:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 4	;@0CAEC
	je	@@3	;@0CAF1
	mov	cx, word ptr ds:[REGISTER_SYMBOLS+78]	; "CS"	;@0CAF3
	call	ASSUME_ITEM_VALUE	;@0CAF7
@@3:	jmp	END_OF_STATEMENT	;@0CAFA
@@4:	call	NEW_OPERAND	;@0CAFD
	mov	cx, word ptr ds:[REGISTER_SYMBOLS+82]	; "DS"	;@0CB00
	push	es	;@0CB04
	call	ASSUME_ITEM_VALUE	;@0CB05
	pop	es	;@0CB08
	mov	cx, word ptr ds:[REGISTER_SYMBOLS+80]	; "SS"	;@0CB09
	call	ASSUME_ITEM_VALUE	;@0CB0D
	jmp	END_OF_STATEMENT	;@0CB10
; MODEL_TPASCAL: the model or option TPASCAL of the MODEL directive.
MODEL_TPASCAL:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 33h	;@0CB13
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0CB18
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], 30h	;@0CB1D
	mov	byte ptr ds:[MODEL_PROLOG_TYPE], 0	;@0CB22
	mov	byte ptr ds:[CODESIZE_TEXT], 30h	;@0CB27
	mov	byte ptr ds:[DATASIZE_TEXT], 31h	;@0CB2C
	mov	byte ptr ds:[MODEL_TEXT], 30h	;@0CB31
	call	MODEL_SYMBOLS	;@0CB36
	call	OPEN_CODESEG	;@0CB39
	call	OPEN_DATASEG	;@0CB3C
	call	CLOSE_SIMPLIFIED_SEGMENT	;@0CB3F
	call	UPDATE_SEGMENT_EQUATES	;@0CB42
	mov	es, word ptr ds:[SYM_DATA]	; "@data"	;@0CB45
	mov	ax, word ptr ds:[SYM_DATA_CLASS]	; "DATA"	;@0CB49
	call	SET_TEXT_EQUATE	;@0CB4C
	mov	ax, word ptr ds:[SYM_DATA_CLASS]	; "DATA"	;@0CB4F
	mov	dx, ax	;@0CB52
	call	TERM_SYMBOL	;@0CB54
	mov	cx, word ptr ds:[REGISTER_SYMBOLS+82]	; "DS"	;@0CB57
	call	ASSUME_ITEM_VALUE	;@0CB5B
	jmp	END_OF_STATEMENT	;@0CB5E
; MODEL_SYMBOLS: after MODEL: the text equates @CodeSize, @DataSize and @Model, each from the
; one-digit text the model handler stored at CODESIZE_TEXT, DATASIZE_TEXT and MODEL_TEXT.
MODEL_SYMBOLS:	mov	bx, CODESIZE_TEXT	;@0CB61
	mov	cx, 1	;@0CB64
	call	ADD_SYMBOL_KIND_0B	;@0CB67
	mov	es, word ptr ds:[SYM_CODESIZE]	; "@CodeSize"	;@0CB6A
	call	SET_TEXT_EQUATE	;@0CB6E
	mov	bx, DATASIZE_TEXT	;@0CB71
	mov	cx, 1	;@0CB74
	call	ADD_SYMBOL_KIND_0B	;@0CB77
	mov	es, word ptr ds:[SYM_DATASIZE]	; "@DataSize"	;@0CB7A
	call	SET_TEXT_EQUATE	;@0CB7E
	mov	bx, MODEL_TEXT	;@0CB81
	mov	cx, 1	;@0CB84
	call	ADD_SYMBOL_KIND_0B	;@0CB87
	mov	es, word ptr ds:[SYM_MODEL]	; "@Model"	;@0CB8A
	jmp	SET_TEXT_EQUATE	;@0CB8E
; DIR_CODESEG: the CODESEG and .CODE directives.
DIR_CODESEG:	call	DIRECTIVE_START	;@0CB91
	jne	DIR_FARDATA_SKIP	;@0CB94
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0CB96
	jne	DIR_FARDATA_ERROR_2	;@0CB9B
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@0CB9D
	je	DIR_FARDATA_ERROR	;@0CBA2
	call	OPEN_CODESEG	;@0CBA4
	call	UPDATE_SEGMENT_EQUATES	;@0CBA7
	jmp	END_OF_STATEMENT	;@0CBAA
; DIR_STACK: the STACK and .STACK directives.
DIR_STACK:	call	DIRECTIVE_START	;@0CBAD
	jne	DIR_FARDATA_SKIP	;@0CBB0
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0CBB2
	jne	DIR_FARDATA_ERROR_2	;@0CBB7
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@0CBB9
	je	DIR_FARDATA_ERROR	;@0CBBE
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0CBC0
	je	@@1	;@0CBC6
	call	CLOSE_SIMPLIFIED_SEGMENT	;@0CBC8
@@1:	call	OPEN_STACKSEG	;@0CBCB
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0CBCE
	jne	@@2	;@0CBD4
	call	CLOSE_SIMPLIFIED_SEGMENT	;@0CBD6
@@2:	call	UPDATE_SEGMENT_EQUATES	;@0CBD9
	jmp	END_OF_STATEMENT	;@0CBDC
; DIR_FARDATA: the FARDATA and .FARDATA directives.
DIR_FARDATA:	call	DIRECTIVE_START	;@0CBDF
	jne	DIR_FARDATA_SKIP	;@0CBE2
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0CBE4
	jne	DIR_FARDATA_ERROR_2	;@0CBE9
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@0CBEB
	je	DIR_FARDATA_ERROR	;@0CBF0
	call	OPEN_FARDATA	;@0CBF2
	call	UPDATE_SEGMENT_EQUATES	;@0CBF5
	jmp	END_OF_STATEMENT	;@0CBF8
; DIR_FARDATA_ERROR: report the error 70h: a jump island placed after DIR_FARDATA.
DIR_FARDATA_ERROR:	mov	cx, 70h	;@0CBFB
	jmp	ERROR_REPORT	;@0CBFE
; DIR_FARDATA_ERROR_2: report the error 49h: a jump island placed after DIR_FARDATA.
DIR_FARDATA_ERROR_2:	mov	cx, 49h	;@0CC01
	jmp	ERROR_REPORT	;@0CC04
; DIR_FARDATA_SKIP: skip the rest of the line: a jump island placed after DIR_FARDATA.
DIR_FARDATA_SKIP:	jmp	SKIP_REST_OF_LINE	;@0CC07
; DIR_UFARDATA: the UFARDATA and .FARDATA? directives.
DIR_UFARDATA:	call	DIRECTIVE_START	;@0CC0A
	jne	DIR_FARDATA_SKIP	;@0CC0D
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0CC0F
	jne	DIR_FARDATA_ERROR_2	;@0CC14
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@0CC16
	je	DIR_FARDATA_ERROR	;@0CC1B
	call	OPEN_UFARDATA	;@0CC1D
	call	UPDATE_SEGMENT_EQUATES	;@0CC20
	jmp	END_OF_STATEMENT	;@0CC23
; DIR_DATASEG: the DATASEG and .DATA directives.
DIR_DATASEG:	call	DIRECTIVE_START	;@0CC26
	jne	DIR_FARDATA_SKIP	;@0CC29
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0CC2B
	jne	DIR_FARDATA_ERROR_2	;@0CC30
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@0CC32
	je	DIR_FARDATA_ERROR	;@0CC37
	call	OPEN_DATASEG	;@0CC39
	call	UPDATE_SEGMENT_EQUATES	;@0CC3C
	jmp	END_OF_STATEMENT	;@0CC3F
; DIR_UDATASEG: the UDATASEG and .DATA? directives.
DIR_UDATASEG:	call	DIRECTIVE_START	;@0CC42
	jne	DIR_FARDATA_SKIP	;@0CC45
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0CC47
	jne	DIR_FARDATA_ERROR_2	;@0CC4C
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@0CC4E
	je	DIR_FARDATA_ERROR	;@0CC53
	call	OPEN_UDATASEG	;@0CC55
	call	UPDATE_SEGMENT_EQUATES	;@0CC58
	jmp	END_OF_STATEMENT	;@0CC5B
; DIR_CONST: the CONST and .CONST directives.
DIR_CONST:	call	DIRECTIVE_START	;@0CC5E
	jne	DIR_FARDATA_SKIP	;@0CC61
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0CC63
	jne	DIR_FARDATA_ERROR_2	;@0CC68
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@0CC6A
	je	DIR_FARDATA_ERROR	;@0CC6F
	call	OPEN_CONST	;@0CC71
	call	UPDATE_SEGMENT_EQUATES	;@0CC74
	jmp	END_OF_STATEMENT	;@0CC77
; CLOSE_SIMPLIFIED_SEGMENT: end the segment a simplified directive opened ([51AAh]).
CLOSE_SIMPLIFIED_SEGMENT:	cmp	byte ptr ds:[SIMPLIFIED_SEG_DEPTH], 0	;@0CC7A
	je	@@1	;@0CC7F
	dec	byte ptr ds:[SIMPLIFIED_SEG_DEPTH]	;@0CC81
	jmp	CLOSE_SEGMENT	;@0CC85
@@1:	ret	;@0CC88
; OPEN_CODESEG, OPEN_STACKSEG: open the code and the stack segment (for CODESEG/.CODE,
; STACK/.STACK and MODEL); the other simplified segments are opened by OPEN_FARDATA,
; OPEN_UFARDATA, OPEN_DATASEG, OPEN_UDATASEG and OPEN_CONST. OPEN_CODESEG closes the open
; simplified segment, then opens _TEXT of class CODE, word aligned public (dword under .386); with
; far code (MODEL_AND_LANGUAGE 2) the name given or else name_TEXT from @FileName (a name given
; with near code: "Segment name is superfluous"); in the tiny model (4) it is added to DGROUP,
; otherwise @code is set to it and CS assumed to it; in the Turbo Pascal model it opens CODE, byte
; aligned, with no class. OPEN_STACKSEG (ignored in the Turbo Pascal model): segment STACK of
; class STACK, paragraph aligned, combine type stack, added to DGROUP unless FARSTACK or TCHUGE
; (warning class 2000h held off meanwhile); the optional size operand (default 400h) raises the
; location counter to that size when it is below it. It does not close any simplified segment
; itself: DIR_STACK closes the open one first in IDEAL mode (MODE_FLAGS 1000h), and otherwise
; closes STACK again right after.
OPEN_CODESEG:	call	CLOSE_SIMPLIFIED_SEGMENT	;@0CC89
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0CC8C
	jne	@@5	;@0CC91
	call	NEXT_TOKEN	;@0CC93
	jne	@@2	;@0CC96
	call	NOT_A_NAME	;@0CC98
	je	@@2	;@0CC9B
	add	si, 2	;@0CC9D
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 2	;@0CCA0
	jne	@@3	;@0CCA5
	mov	cx, 8081h	;@0CCA7
	call	ERROR_REPORT	;@0CCAA
@@1:	mov	ax, word ptr ds:[SYM_TEXT_SEGMENT]	; "_TEXT"	;@0CCAD
	mov	dx, ax	;@0CCB0
	jmp	short @@3	;@0CCB2
@@2:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 2	;@0CCB4
	je	@@1	;@0CCB9
	mov	ax, word ptr ds:[SYM_TEXT_SEGMENT]	; "_TEXT"	;@0CCBB
	call	FILE_SEGMENT_NAME	;@0CCBE
@@3:	mov	cx, word ptr ds:[SYM_CODE_CLASS]	; "CODE"	;@0CCC1
	mov	bl, 48h	;@0CCC5
	test	byte ptr ds:[MODE_FLAGS], 8	;@0CCC7
	je	@@4	;@0CCCC
	and	bl, 1Fh	;@0CCCE
	or	bl, 0A0h	;@0CCD1
@@4:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 4	;@0CCD4
	je	@@6	;@0CCD9
	mov	ax, dx	;@0CCDB
	mov	di, 2	;@0CCDD
	jmp	OPEN_IN_GROUP	;@0CCE0
@@5:	mov	ax, word ptr ds:[SYM_CODE_CLASS]	; "CODE"	;@0CCE3
	mov	dx, ax	;@0CCE6
	xor	cx, cx	;@0CCE8
	mov	bl, 28h	;@0CCEA
@@6:	push	ax	;@0CCEC
	push	dx	;@0CCED
	mov	ax, dx	;@0CCEE
	mov	di, 2	;@0CCF0
	call	OPEN_SIMPLIFIED_SEGMENT	;@0CCF3
	mov	es, word ptr ds:[SYM_CODE]	; "@code"	;@0CCF6
	pop	ax	;@0CCFA
	push	ax	;@0CCFB
	call	SET_TEXT_EQUATE	;@0CCFC
	pop	dx	;@0CCFF
	pop	ax	;@0CD00
	call	TERM_SYMBOL	;@0CD01
	mov	cx, word ptr ds:[REGISTER_SYMBOLS+78]	; "CS"	;@0CD04
	jmp	ASSUME_ITEM_VALUE	;@0CD08
OPEN_STACKSEG:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0CD0B
	jne	@@5	;@0CD10
	push	word ptr ds:[WARNING_FLAGS]	;@0CD12
	and	word ptr ds:[WARNING_FLAGS], 0DFFFh	;@0CD16
	mov	ax, word ptr ds:[SYM_STACK]	; "STACK"	;@0CD1C
	mov	cx, ax	;@0CD1F
	mov	bl, 74h	;@0CD21
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 40h	;@0CD23
	mov	dx, offset OPEN_SIMPLIFIED_SEGMENT	;@0CD28
	jne	@@1	;@0CD2B
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 80h	;@0CD2D
	jne	@@1	;@0CD32
	mov	dx, offset OPEN_IN_GROUP	;@0CD34
@@1:	mov	di, 3	;@0CD37
	call	dx	;@0CD3A
	pop	word ptr ds:[WARNING_FLAGS]	;@0CD3C
	call	PARSE_OPERAND	;@0CD40
	je	@@2	;@0CD43
	call	NEW_OPERAND	;@0CD45
@@2:	call	OPERAND_VALUE	;@0CD48
	mov	dx, cx	;@0CD4B
	or	cx, ax	;@0CD4D
	jne	@@3	;@0CD4F
	mov	ax, 400h	;@0CD51
@@3:	sub	ax, word ptr ds:[LOCATION_COUNTER]	;@0CD54
	sbb	dx, word ptr ds:[LOCATION_COUNTER+2]	;@0CD58
	jb	@@4	;@0CD5C
	add	word ptr ds:[LOCATION_COUNTER], ax	;@0CD5E
	adc	word ptr ds:[LOCATION_COUNTER+2], dx	;@0CD62
@@4:	ret	;@0CD66
@@5:	jmp	short WARN_TPASCAL_IGNORED	;@0CD67
; OPEN_FARDATA: the FARDATA directive: segment FAR_DATA, its @fardata equate; ignored in the Turbo
; Pascal model.
OPEN_FARDATA:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0CD69
	jne	WARN_TPASCAL_IGNORED	;@0CD6E
	call	CLOSE_SIMPLIFIED_SEGMENT	;@0CD70
	mov	ax, word ptr ds:[SYM_FAR_DATA]	; "FAR_DATA"	;@0CD73
	mov	cx, ax	;@0CD76
	mov	di, word ptr ds:[SYM_FARDATA]	; "@fardata"	;@0CD78
	jmp	short SIMPLIFIED_SEGMENT_NAME	;@0CD7C
; OPEN_UFARDATA: the UFARDATA directive: segment FAR_BSS, its @fardata? equate; ignored in the Turbo
; Pascal model.
OPEN_UFARDATA:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0CD7E
	jne	WARN_TPASCAL_IGNORED	;@0CD83
	call	CLOSE_SIMPLIFIED_SEGMENT	;@0CD85
	mov	ax, word ptr ds:[SYM_FAR_BSS]	; "FAR_BSS"	;@0CD88
	mov	cx, ax	;@0CD8B
	mov	di, word ptr ds:[SYM_FARDATA_UNINIT]	; "@fardata?"	;@0CD8D
; SIMPLIFIED_SEGMENT_NAME: the end of FARDATA, UFARDATA and the TCHUGE data segment: AX the
; default segment name, CX its class, DI its @-equate (@fardata, @fardata?, @data); a name given
; on the line replaces AX; the equate DI is set to the name, then the segment is opened paragraph
; aligned, private (BL 60h, access DI 3) by OPEN_SIMPLIFIED_SEGMENT.
SIMPLIFIED_SEGMENT_NAME:	mov	bl, 60h	;@0CD91
	push	ax	;@0CD93
	push	bx	;@0CD94
	push	cx	;@0CD95
	push	di	;@0CD96
	call	NEXT_TOKEN	;@0CD97
	pop	di	;@0CD9A
	pop	cx	;@0CD9B
	pop	bx	;@0CD9C
	pop	ax	;@0CD9D
	jne	@@1	;@0CD9E
	push	ax	;@0CDA0
	mov	ax, dx	;@0CDA1
	call	NOT_A_NAME	;@0CDA3
	pop	ax	;@0CDA6
	je	@@1	;@0CDA7
	add	si, 2	;@0CDA9
	mov	ax, dx	;@0CDAC
@@1:	push	ax	;@0CDAE
	push	bx	;@0CDAF
	push	cx	;@0CDB0
	mov	es, di	;@0CDB1
	call	SET_TEXT_EQUATE	;@0CDB3
	pop	cx	;@0CDB6
	pop	bx	;@0CDB7
	pop	ax	;@0CDB8
	mov	di, 3	;@0CDB9
	jmp	OPEN_SIMPLIFIED_SEGMENT	;@0CDBC
; WARN_TPASCAL_IGNORED: "Directive ignored in Turbo Pascal model", in that model.
WARN_TPASCAL_IGNORED:	test	word ptr ds:[WARNING_FLAGS], 4000h	;@0CDBF
	je	@@1	;@0CDC5
	mov	cx, 807Fh	;@0CDC7
	call	ERROR_REPORT	;@0CDCA
@@1:	ret	;@0CDCD
; OPEN_DATASEG: the DATASEG (.DATA) directive: close the open simplified segment, then _DATA of
; class DATA in DGROUP; in the TCHUGE model (MODEL_AND_LANGUAGE 80h) the module's own name_DATA
; outside DGROUP instead (at 0CE38); in the Turbo Pascal model the segment DATA with no class.
OPEN_DATASEG:	call	CLOSE_SIMPLIFIED_SEGMENT	;@0CDCE
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0CDD1
	jne	@@1	;@0CDD6
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 80h	;@0CDD8
	jne	OPEN_TCHUGE_DATASEG	;@0CDDD
	mov	ax, word ptr ds:[SYM_DATA_SEGMENT]	; "_DATA"	;@0CDDF
	mov	cx, word ptr ds:[SYM_DATA_CLASS]	; "DATA"	;@0CDE2
	jmp	short OPEN_IN_DGROUP	;@0CDE6
@@1:	mov	bl, 48h	;@0CDE8
	mov	ax, word ptr ds:[SYM_DATA_CLASS]	; "DATA"	;@0CDEA
	xor	cx, cx	;@0CDED
	mov	di, 3	;@0CDEF
	jmp	short OPEN_SIMPLIFIED_SEGMENT	;@0CDF2
; OPEN_UDATASEG: the UDATASEG (.DATA?) directive: _BSS of class BSS in DGROUP; ignored in the Turbo
; Pascal model.
OPEN_UDATASEG:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0CDF4
	jne	WARN_TPASCAL_IGNORED	;@0CDF9
	call	CLOSE_SIMPLIFIED_SEGMENT	;@0CDFB
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 80h	;@0CDFE
	jne	OPEN_TCHUGE_DATASEG	;@0CE03
	mov	ax, word ptr ds:[SYM_BSS_SEGMENT]	; "_BSS"	;@0CE05
	mov	cx, word ptr ds:[SYM_BSS_CLASS]	; "BSS"	;@0CE08
	jmp	short OPEN_IN_DGROUP	;@0CE0C
; OPEN_CONST: the CONST directive: close the open simplified segment, then segment CONST of class
; DATA in DGROUP (warning class 2000h held off meanwhile); in the TCHUGE model the module's own
; name_DATA instead (at 0CE38); ignored in the Turbo Pascal model.
OPEN_CONST:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0CE0E
	jne	WARN_TPASCAL_IGNORED	;@0CE13
	call	CLOSE_SIMPLIFIED_SEGMENT	;@0CE15
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 80h	;@0CE18
	jne	OPEN_TCHUGE_DATASEG	;@0CE1D
	push	word ptr ds:[WARNING_FLAGS]	;@0CE1F
	and	word ptr ds:[WARNING_FLAGS], 0DFFFh	;@0CE23
	mov	ax, word ptr ds:[SYM_CONST]	; "CONST"	;@0CE29
	mov	cx, word ptr ds:[SYM_DATA_CLASS]	; "DATA"	;@0CE2C
	call	OPEN_IN_DGROUP	;@0CE30
	pop	word ptr ds:[WARNING_FLAGS]	;@0CE33
	ret	;@0CE37
; OPEN_TCHUGE_DATASEG, OPEN_IN_DGROUP, OPEN_IN_GROUP: OPEN_TCHUGE_DATASEG: DATASEG, UDATASEG and
; CONST in the TCHUGE model (MODEL_AND_LANGUAGE 80h): the module's own segment name_DATA (from
; @FileName), or the name given, of class DATA, paragraph aligned and not in DGROUP, with @data
; set to it (through SIMPLIFIED_SEGMENT_NAME). OPEN_IN_DGROUP: the segment AX of class CX (_DATA,
; _BSS, CONST) word aligned public, dword aligned under .386, access DI 3, into OPEN_IN_GROUP.
; OPEN_IN_GROUP: add the segment AX to DGROUP, then open it with the caller's BL and DI
; (OPEN_SIMPLIFIED_SEGMENT); also used for the tiny model's code segment and the near STACK.
; (formerly OPEN_DATA_GROUP_SEGMENT).
OPEN_TCHUGE_DATASEG:	mov	ax, word ptr ds:[SYM_DATA_SEGMENT]	; "_DATA"	;@0CE38
	call	FILE_SEGMENT_NAME	;@0CE3B
	mov	ax, dx	;@0CE3E
	mov	cx, word ptr ds:[SYM_DATA_CLASS]	; "DATA"	;@0CE40
	mov	di, word ptr ds:[SYM_DATA]	; "@data"	;@0CE44
	jmp	SIMPLIFIED_SEGMENT_NAME	;@0CE48
OPEN_IN_DGROUP:	mov	bl, 48h	;@0CE4B
	test	word ptr ds:[MODE_FLAGS], 8	;@0CE4D
	je	@@1	;@0CE53
	and	bl, 1Fh	;@0CE55
	or	bl, 0A0h	;@0CE58
@@1:	mov	di, 3	;@0CE5B
OPEN_IN_GROUP:	mov	es, ax	;@0CE5E
	push	ax	;@0CE60
	push	bx	;@0CE61
	push	cx	;@0CE62
	push	di	;@0CE63
	mov	ax, word ptr ds:[SYM_DGROUP]	; "DGROUP"	;@0CE64
	call	ADD_TO_GROUP	;@0CE67
	pop	di	;@0CE6A
	pop	cx	;@0CE6B
	pop	bx	;@0CE6C
	pop	ax	;@0CE6D
; OPEN_SIMPLIFIED_SEGMENT: open the segment AX (STATEMENT_NAME_SYMBOL) of class CX for a
; simplified segment directive: an existing segment keeps its own attributes (SEGMENT_FIELDS); a
; new one gets the attribute byte BL (SEGMENT_ATTR_FLAGS) and the access word DI
; (SEGMENT_FRAME_ACCESS: 2 code, 3 data), with USE32 added (BL bit 0, DI bit 2) under .386 outside
; IDEAL mode (MODE_FLAGS 1000h). Counts SIMPLIFIED_SEG_DEPTH up, then goes on into the SEGMENT
; directive's open at DEFINE_AND_OPEN_SEGMENT. Adding to DGROUP is done before, by OPEN_IN_GROUP.
OPEN_SIMPLIFIED_SEGMENT:	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], ax	;@0CE6E
	mov	word ptr ds:[SEGMENT_CLASS_NAME], cx	;@0CE71
	call	IS_SEGMENT	;@0CE75
	jne	@@1	;@0CE78
	mov	es, ax	;@0CE7A
	call	SEGMENT_FIELDS	;@0CE7C
	mov	byte ptr ds:[SEGMENT_ATTR_FLAGS], cl	;@0CE7F
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], ax	;@0CE83
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0FFh	;@0CE86
	jmp	short @@3	;@0CE8B
@@1:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0CE8D
	jne	@@2	;@0CE93
	test	word ptr ds:[MODE_FLAGS], 8	;@0CE95
	je	@@2	;@0CE9B
	or	bl, 1	;@0CE9D
	or	di, 4	;@0CEA0
@@2:	mov	word ptr ds:[SEGMENT_CLASS_NAME], cx	;@0CEA3
	mov	byte ptr ds:[SEGMENT_ATTR_FLAGS], bl	;@0CEA7
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], di	;@0CEAB
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0	;@0CEAF
@@3:	inc	byte ptr ds:[SIMPLIFIED_SEG_DEPTH]	;@0CEB4
	jmp	DEFINE_AND_OPEN_SEGMENT	;@0CEB8
; FILE_SEGMENT_NAME: DX = the symbol named by @FileName's text followed by the name of the symbol
; AX: name_TEXT for the far code models (OPEN_CODESEG), name_DATA for the TCHUGE data segment.
; (formerly CODE_SEGMENT_NAME).
FILE_SEGMENT_NAME:	push	ax	;@0CEBB
	mov	dx, word ptr ds:[SYM_FILENAME]	; "@FileName"	;@0CEBC
	call	NAME_SYMBOL	;@0CEC0
	mov	ax, dx	;@0CEC3
	mov	es, ax	;@0CEC5
	call	SYMBOL_NAME	;@0CEC7
	call	far ptr ADDRESS_HANDLE	;@0CECA
	call	far ptr HANDLE_ADDRESS	;@0CECF
	xor	bx, bx	;@0CED4
	call	APPEND_STRING	;@0CED6
	mov	bx, cx	;@0CED9
	pop	ax	;@0CEDB
	mov	es, ax	;@0CEDC
	call	SYMBOL_NAME	;@0CEDE
	call	APPEND_STRING	;@0CEE1
	jmp	FIND_OR_ADD_SYMBOL	;@0CEE4
; PROCESSOR_386, PROCESSOR_87, PROCESSOR_86: the P386/P486 (with their 32-bit registers made
; known), P8087/PNO87, and P186/P286 directives' common parts, into SET_PROCESSOR.
PROCESSOR_386:	mov	dx, ax	;@0CEE7
	call	DIRECTIVE_START	;@0CEE9
	jne	TOKENIZE_REST_JUMP	;@0CEEC
	mov	byte ptr ds:[USED_386], 0FFh	;@0CEEE
	push	dx	;@0CEF3
	call	ASSUME_NOTHING_FS_GS	;@0CEF4
	pop	dx	;@0CEF7
	jmp	short SET_CPU	;@0CEF8
; SELECT_COPROCESSOR: P287 (BX 4) and P387 (BX 8): when the processor bit BX (286, 386) is clear
; in MODE_FLAGS, warning "Auxiliary processor incompatible with main processor"; the coprocessor
; is set either way (SET_COPROCESSOR). P8087 and PNO87 go through PROCESSOR_87, below, without the
; check.
SELECT_COPROCESSOR:	mov	dx, ax	;@0CEFA
	push	bx	;@0CEFC
	call	DIRECTIVE_START	;@0CEFD
	pop	bx	;@0CF00
	jne	TOKENIZE_REST_JUMP	;@0CF01
	test	word ptr ds:[MODE_FLAGS], bx	;@0CF03
	jne	SET_COPROCESSOR	;@0CF07
	push	dx	;@0CF09
	mov	cx, 808Dh	;@0CF0A
	call	ERROR_REPORT	;@0CF0D
	pop	dx	;@0CF10
	jmp	short SET_COPROCESSOR	;@0CF11
PROCESSOR_87:	mov	dx, ax	;@0CF13
	call	DIRECTIVE_START	;@0CF15
	jne	TOKENIZE_REST_JUMP	;@0CF18
; SET_COPROCESSOR, SET_CPU: the processor flags at [5160h] given DX, into SET_PROCESSOR:
; SET_COPROCESSOR replaces the coprocessor bits (0D00h: 100h 8087, 500h 287, 0D00h 387, 0 none);
; SET_CPU replaces the processor bits (2 186, 4 286, 8 386, 10h 486, 80h protected mode) together
; with the coprocessor bits, so P8086/P186 also select the 8087, P286 the 287 and P386/P486 the
; 387.
SET_COPROCESSOR:	mov	ax, word ptr ds:[MODE_FLAGS]	;@0CF1A
	and	ax, 0F2FFh	;@0CF1D
	jmp	short SET_PROCESSOR	;@0CF20
PROCESSOR_86:	mov	dx, ax	;@0CF22
	call	DIRECTIVE_START	;@0CF24
	jne	TOKENIZE_REST_JUMP	;@0CF27
SET_CPU:	mov	ax, word ptr ds:[MODE_FLAGS]	;@0CF29
	and	ax, 0F261h	;@0CF2C
; SET_PROCESSOR: the processor directives' common end: the processor flags ([5160h]) = AX or DX,
; @Cpu updated (SET_CPU_EQUATE), @WordSize set to 4 under .386 (MODE_FLAGS 8) or else 2; then
; END_OF_STATEMENT.
SET_PROCESSOR:	or	ax, dx	;@0CF2F
	mov	word ptr ds:[MODE_FLAGS], ax	;@0CF31
	call	SET_CPU_EQUATE	;@0CF34
	test	word ptr ds:[MODE_FLAGS], 8	;@0CF37
	mov	bx, WORDSIZE_TEXT	;@0CF3D
	mov	byte ptr [bx], 32h	;@0CF40
	je	@@1	;@0CF43
	mov	byte ptr [bx], 34h	;@0CF45
@@1:	mov	cx, 1	;@0CF48
	call	ADD_SYMBOL_KIND_0B	;@0CF4B
	mov	es, word ptr ds:[SYM_WORDSIZE]	; "@WordSize"	;@0CF4E
	call	SET_TEXT_EQUATE	;@0CF52
	jmp	END_OF_STATEMENT	;@0CF55
; TOKENIZE_REST_JUMP: a jump island on to SKIP_REST_OF_LINE (for the processor, WARN, NOWARN, MASM51
; and NOMASM51 directives).
TOKENIZE_REST_JUMP:	jmp	SKIP_REST_OF_LINE	;@0CF58
; DIR_P8086: the P8086 and .8086 directives.
DIR_P8086:	mov	ax, 100h	;@0CF5B
	jmp	PROCESSOR_86	;@0CF5E
; DIR_P186: the P186 and .186 directives.
DIR_P186:	mov	ax, 102h	;@0CF60
	jmp	PROCESSOR_86	;@0CF63
; DIR_P286N: the P286N, .286 and .286C directives.
DIR_P286N:	mov	ax, 506h	;@0CF65
	jmp	PROCESSOR_86	;@0CF68
; DIR_P286: the P286 and .286P directives.
DIR_P286:	mov	ax, 586h	;@0CF6A
	jmp	PROCESSOR_86	;@0CF6D
; DIR_P386N: the P386N, .386 and .386C directives.
DIR_P386N:	mov	ax, 0D0Eh	;@0CF6F
	jmp	PROCESSOR_386	;@0CF72
; DIR_P386: the P386 and .386P directives.
DIR_P386:	mov	ax, 0D8Eh	;@0CF75
	jmp	PROCESSOR_386	;@0CF78
; DIR_P486N: the P486N, .486 and .486C directives.
DIR_P486N:	mov	ax, 0D1Eh	;@0CF7B
	jmp	PROCESSOR_386	;@0CF7E
; DIR_P486: the P486 and .486P directives.
DIR_P486:	mov	ax, 0D9Eh	;@0CF81
	jmp	PROCESSOR_386	;@0CF84
; DIR_PNO87: the PNO87 directive.
DIR_PNO87:	xor	ax, ax	;@0CF87
	jmp	PROCESSOR_87	;@0CF89
; DIR_P8087: the P8087 and .8087 directives.
DIR_P8087:	mov	ax, 100h	;@0CF8B
	jmp	PROCESSOR_87	;@0CF8E
; DIR_P287: the P287 and .287 directives.
DIR_P287:	mov	ax, 500h	;@0CF90
	mov	bx, 4	;@0CF93
	jmp	SELECT_COPROCESSOR	;@0CF96
; DIR_P387: the P387 and .387 directives.
DIR_P387:	mov	ax, 0D00h	;@0CF99
	mov	bx, 8	;@0CF9C
	jmp	SELECT_COPROCESSOR	;@0CF9F
; DIR_WARN: the WARN directive.
DIR_WARN:	call	DIRECTIVE_START	;@0CFA2
	jne	TOKENIZE_REST_JUMP	;@0CFA5
	call	WARNING_CLASS	;@0CFA7
	or	word ptr ds:[WARNING_FLAGS], ax	;@0CFAA
	jmp	END_OF_STATEMENT	;@0CFAE
; DIR_NOWARN: the NOWARN directive.
DIR_NOWARN:	call	DIRECTIVE_START	;@0CFB1
	jne	TOKENIZE_REST_JUMP	;@0CFB4
	call	WARNING_CLASS	;@0CFB6
	not	ax	;@0CFB9
	and	word ptr ds:[WARNING_FLAGS], ax	;@0CFBB
	jmp	END_OF_STATEMENT	;@0CFBF
; DIR_MASM51: the MASM51 directive.
DIR_MASM51:	call	DIRECTIVE_START	;@0CFC2
	jne	TOKENIZE_REST_JUMP	;@0CFC5
	and	word ptr ds:[MODE_FLAGS], 0BFFFh	;@0CFC7
	call	SELECT_DISPATCHER	;@0CFCD
	jmp	END_OF_STATEMENT	;@0CFD0
; DIR_NOMASM51: the NOMASM51 directive.
DIR_NOMASM51:	call	DIRECTIVE_START	;@0CFD3
	jne	TOKENIZE_REST_JUMP	;@0CFD6
	or	word ptr ds:[MODE_FLAGS], 4000h	;@0CFD8
	call	SELECT_DISPATCHER	;@0CFDE
	jmp	END_OF_STATEMENT	;@0CFE1
; DIR_MULTERRS: the MULTERRS directive.
DIR_MULTERRS:	call	DIRECTIVE_START	;@0CFE4
	jne	DIR_QUIRKS_SKIP	;@0CFE7
	or	word ptr ds:[MODE_FLAGS], 200h	;@0CFE9
	jmp	END_OF_STATEMENT	;@0CFEF
; DIR_NOMULTERRS: the NOMULTERRS directive.
DIR_NOMULTERRS:	call	DIRECTIVE_START	;@0CFF2
	jne	DIR_QUIRKS_SKIP	;@0CFF5
	and	word ptr ds:[MODE_FLAGS], 0FDFFh	;@0CFF7
	jmp	END_OF_STATEMENT	;@0CFFD
; DIR_EMUL: the EMUL directive.
DIR_EMUL:	call	DIRECTIVE_START	;@0D000
	jne	DIR_QUIRKS_SKIP	;@0D003
	or	word ptr ds:[MODE_FLAGS], 40h	;@0D005
	jmp	END_OF_STATEMENT	;@0D00A
; DIR_NOEMUL: the NOEMUL directive.
DIR_NOEMUL:	call	DIRECTIVE_START	;@0D00D
	jne	DIR_QUIRKS_SKIP	;@0D010
	and	word ptr ds:[MODE_FLAGS], -41h	;@0D012
	jmp	END_OF_STATEMENT	;@0D017
; DIR_IDEAL: the IDEAL directive.
DIR_IDEAL:	call	DIRECTIVE_START	;@0D01A
	jne	DIR_QUIRKS_SKIP	;@0D01D
	or	word ptr ds:[MODE_FLAGS], 0B000h	;@0D01F
	call	SELECT_DISPATCHER	;@0D025
	jmp	END_OF_STATEMENT	;@0D028
	jmp	SKIP_REST_OF_LINE	;@0D02B
; DIR_MASM: the MASM directive.
DIR_MASM:	call	DIRECTIVE_START	;@0D02E
	jne	DIR_QUIRKS_SKIP	;@0D031
	and	word ptr ds:[MODE_FLAGS], 6FFFh	;@0D033
	or	word ptr ds:[MODE_FLAGS], 2000h	;@0D039
	call	SELECT_DISPATCHER	;@0D03F
	jmp	END_OF_STATEMENT	;@0D042
; DIR_QUIRKS: the QUIRKS directive.
DIR_QUIRKS:	call	DIRECTIVE_START	;@0D045
	jne	DIR_QUIRKS_SKIP	;@0D048
	and	word ptr ds:[MODE_FLAGS], 4FFFh	;@0D04A
	call	SELECT_DISPATCHER	;@0D050
	jmp	END_OF_STATEMENT	;@0D053
; DIR_QUIRKS_SKIP: skip the rest of the line: a jump island placed after DIR_QUIRKS.
DIR_QUIRKS_SKIP:	jmp	SKIP_REST_OF_LINE	;@0D056
; DIR_JUMPS: the JUMPS directive.
DIR_JUMPS:	call	DIRECTIVE_START	;@0D059
	jne	DIR_QUIRKS_SKIP	;@0D05C
	or	word ptr ds:[MODE_FLAGS], 1	;@0D05E
	jmp	END_OF_STATEMENT	;@0D063
; DIR_NOJUMPS: the NOJUMPS directive.
DIR_NOJUMPS:	call	DIRECTIVE_START	;@0D066
	jne	DIR_QUIRKS_SKIP	;@0D069
	and	word ptr ds:[MODE_FLAGS], -2	;@0D06B
	jmp	END_OF_STATEMENT	;@0D070
; DIR_SMART: the SMART directive.
DIR_SMART:	call	DIRECTIVE_START	;@0D073
	jne	DIR_QUIRKS_SKIP	;@0D076
	or	word ptr ds:[MODE_FLAGS], 20h	;@0D078
	jmp	END_OF_STATEMENT	;@0D07D
; DIR_NOSMART: the NOSMART directive.
DIR_NOSMART:	call	DIRECTIVE_START	;@0D080
	jne	DIR_QUIRKS_SKIP	;@0D083
	and	word ptr ds:[MODE_FLAGS], -21h	;@0D085
	jmp	END_OF_STATEMENT	;@0D08A
; DIR_LOCALS: the LOCALS directive.
DIR_LOCALS:	call	DIRECTIVE_START	;@0D08D
	jne	DIR_QUIRKS_SKIP	;@0D090
	or	word ptr ds:[MODE_FLAGS], 8000h	;@0D092
	call	NEXT_TOKEN	;@0D098
	jne	@@2	;@0D09B
	mov	ax, dx	;@0D09D
	call	NOT_A_NAME	;@0D09F
	je	@@1	;@0D0A2
	add	si, 2	;@0D0A4
	mov	es, ax	;@0D0A7
	call	SYMBOL_NAME	;@0D0A9
	cmp	cl, 2	;@0D0AC
	jne	@@1	;@0D0AF
	mov	ax, word ptr es:[di]	;@0D0B1
	mov	word ptr ds:[LOCAL_PREFIX], ax	;@0D0B4
	jmp	END_OF_STATEMENT	;@0D0B7
@@1:	mov	cx, 29h	;@0D0BA
	call	ERROR_REPORT	;@0D0BD
@@2:	jmp	END_OF_STATEMENT	;@0D0C0
; DIR_NOLOCALS: the NOLOCALS directive.
DIR_NOLOCALS:	call	DIRECTIVE_START	;@0D0C3
	jne	DIR_QUIRKS_SKIP	;@0D0C6
	and	word ptr ds:[MODE_FLAGS], 7FFFh	;@0D0C8
	jmp	END_OF_STATEMENT	;@0D0CE
; DIR_PCT_OUT: the %OUT directive.
DIR_PCT_OUT:	call	DIRECTIVE_START	;@0D0D1
	jne	@@1	;@0D0D4
	call	RESTART_STATEMENT	;@0D0D6
	call	REST_OF_LINE	;@0D0D9
	jmp	short OUT_TEXT	;@0D0DC
@@1:	ret	;@0D0DE
; DIR_DISPLAY: the DISPLAY directive.
DIR_DISPLAY:	call	DIRECTIVE_START	;@0D0DF
	jne	ERROR_NEED_QUOTED_2_SKIP	;@0D0E2
	call	NEXT_TOKEN	;@0D0E4
	jne	ERROR_NEED_QUOTED_2	;@0D0E7
	call	NOT_A_NAME_2	;@0D0E9
	jne	ERROR_NEED_QUOTED_2	;@0D0EC
	add	si, 2	;@0D0EE
	mov	es, ax	;@0D0F1
	call	SYMBOL_NAME	;@0D0F3
	xor	ah, ah	;@0D0F6
	call	NUMBER_VALUE	;@0D0F8
; OUT_TEXT: the end of %OUT and DISPLAY: the text at BX (CX bytes), zero-terminated, written to
; the screen (WRITE_OUT_LINE_NEAR); skipped when PASS_FLAGS bit 0 or 1 is set, so it appears in
; one pass only.
OUT_TEXT:	test	byte ptr ds:[PASS_FLAGS], 3	;@0D0FB
	jne	ERROR_NEED_QUOTED_2_SKIP	;@0D100
	push	si	;@0D102
	mov	si, bx	;@0D103
	add	si, cx	;@0D105
	mov	byte ptr [si], 0	;@0D107
	mov	di, cx	;@0D10A
	inc	di	;@0D10C
	call	WRITE_OUT_LINE_NEAR	;@0D10D
	pop	si	;@0D110
	jmp	END_OF_STATEMENT	;@0D111
; ERROR_NEED_QUOTED_2: "Need quoted string" (another copy).
ERROR_NEED_QUOTED_2:	mov	cx, 7Ch	;@0D114
	call	ERROR_REPORT	;@0D117
	jmp	END_OF_STATEMENT	;@0D11A
; ERROR_NEED_QUOTED_2_SKIP: skip the rest of the line: a jump island placed after ERROR_NEED_QUOTED_2.
ERROR_NEED_QUOTED_2_SKIP:	jmp	SKIP_REST_OF_LINE	;@0D11D
; DIR_RADIX: the RADIX and .RADIX directives.
DIR_RADIX:	call	DIRECTIVE_START	;@0D120
	jne	ERROR_NEED_QUOTED_2_SKIP	;@0D123
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], 0F0h	;@0D125
	call	PARSE_VALUE	;@0D12A
	and	cx, cx	;@0D12D
	jne	@@2	;@0D12F
	cmp	ax, 11h	;@0D131
	jae	@@2	;@0D134
	cmp	al, 10h	;@0D136
	je	@@1	;@0D138
	cmp	al, 0Ah	;@0D13A
	je	@@1	;@0D13C
	cmp	al, 8	;@0D13E
	je	@@1	;@0D140
	cmp	al, 2	;@0D142
	jne	@@2	;@0D144
@@1:	dec	al	;@0D146
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], al	;@0D148
	jmp	END_OF_STATEMENT	;@0D14C
@@2:	mov	cx, 3Ah	;@0D14F
	call	ERROR_REPORT	;@0D152
	jmp	END_OF_STATEMENT	;@0D155
; DIR_COMMENT: the COMMENT directive.
DIR_COMMENT:	call	RESTART_STATEMENT	;@0D158
	call	COMMENT_DELIMITER	;@0D15B
	jcxz	@@3	;@0D15E
	mov	al, byte ptr [bx]	;@0D160
	inc	bx	;@0D162
	dec	cx	;@0D163
@@1:	and	cx, cx	;@0D164
	jne	@@2	;@0D166
	push	ax	;@0D168
	call	NEXT_LINE	;@0D169
	pop	ax	;@0D16C
	push	ax	;@0D16D
	call	COMMENT_DELIMITER	;@0D16E
	pop	ax	;@0D171
	jmp	@@1	;@0D172
@@2:	cmp	al, byte ptr [bx]	;@0D174
	je	@@3	;@0D176
	inc	bx	;@0D178
	dec	cx	;@0D179
	jmp	@@1	;@0D17A
@@3:	ret	;@0D17C
; DIR_ALIGN: the ALIGN directive.
DIR_ALIGN:	call	DIRECTIVE_START	;@0D17D
	jne	TOKENIZE_REST_JUMP_2	;@0D180
	call	PARSE_OPERAND	;@0D182
	jne	@@1	;@0D185
	call	OPERAND_VALUE	;@0D187
	jcxz	ALIGN_TO	;@0D18A
@@1:	test	word ptr ds:[MODE_FLAGS], 8	;@0D18C
	mov	ax, 4	;@0D192
	jne	ALIGN_TO	;@0D195
	mov	ax, 2	;@0D197
; ALIGN_TO: ALIGN and EVEN with the alignment AX: inside a structure "Directive not allowed inside
; structure definition", outside a segment "Code or data emission to undeclared segment"; AX 0 or
; not a power of two: warning "Segment alignment not strict enough" and no padding; otherwise CX =
; AX-1, BL = log2 AX, and ALIGN_BY_SEGMENT checks the segment's own alignment and pads the
; location counter to a multiple of AX (NOPs when the segment's SEG_USED flag is set, zero bytes
; otherwise).
ALIGN_TO:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0D19A
	jne	ERROR_ALIGN_IN_STRUC	;@0D19F
	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@0D1A1
	jcxz	ERROR_NO_SEGMENT_ALIGN	;@0D1A5
	mov	es, cx	;@0D1A7
	mov	cx, ax	;@0D1A9
	dec	cx	;@0D1AB
	xor	bx, bx	;@0D1AC
@@1:	shr	ax, 1	;@0D1AE
	jb	ALIGN_BY_SEGMENT	;@0D1B0
	inc	bl	;@0D1B2
	cmp	bl, 10h	;@0D1B4
	jne	@@1	;@0D1B7
; WARN_ALIGNMENT: "Segment alignment not strict enough" (warning 59h) when that warning class (2) is
; on.
WARN_ALIGNMENT:	test	word ptr ds:[WARNING_FLAGS], 2	;@0D1B9
	jne	@@1	;@0D1BF
	ret	;@0D1C1
@@1:	mov	cx, 8059h	;@0D1C2
	jmp	ERROR_REPORT	;@0D1C5
; ALIGN_BY_SEGMENT: ALIGN_TO's next step: AX left nonzero (the alignment not a power of two) gives
; the warning; else the mask CX is pushed and the segment check is chosen by BL, log2 of the
; alignment asked for, from ALIGN_CHECK_HANDLERS (the table at 1FF0h: ALIGN 1, 2, 4, 8, 16),
; ALIGN_CHECK_PARA for BL 5 and up.
ALIGN_BY_SEGMENT:	and	ax, ax	;@0D1C8
	jne	WARN_ALIGNMENT	;@0D1CA
	push	cx	;@0D1CC
	cmp	bl, 5	;@0D1CD
	jae	ALIGN_CHECK_PARA	;@0D1D0
	shl	bx, 1	;@0D1D2
	jmp	word ptr [bx+ALIGN_CHECK_HANDLERS]	;@0D1D4
; ERROR_NO_SEGMENT_ALIGN, ERROR_ALIGN_IN_STRUC, ERROR_REPORT_END: ALIGN and EVEN's errors "Code or
; data emission to undeclared segment" and "Directive not allowed inside structure definition".
ERROR_NO_SEGMENT_ALIGN:	mov	cx, 30h	;@0D1D8
	jmp	short ERROR_REPORT_END	;@0D1DB
ERROR_ALIGN_IN_STRUC:	mov	cx, 49h	;@0D1DD
ERROR_REPORT_END:	call	ERROR_REPORT	;@0D1E0
	jmp	END_OF_STATEMENT	;@0D1E3
; TOKENIZE_REST_JUMP_2: a jump island on to SKIP_REST_OF_LINE.
TOKENIZE_REST_JUMP_2:	jmp	SKIP_REST_OF_LINE	;@0D1E6
; ALIGN_CHECK_NONE: ALIGN 1 (table entry 0): nothing to check or pad; the mask is popped and the
; statement ends.
ALIGN_CHECK_NONE:	pop	cx	;@0D1E9
; END_STATEMENT_JUMP: a jump island on to END_OF_STATEMENT.
END_STATEMENT_JUMP:	jmp	END_OF_STATEMENT	;@0D1EA
; ALIGN_CHECK_BYTE, ALIGN_CHECK_WORD, ALIGN_CHECK_DWORD, ALIGN_CHECK_PARA, ALIGN_CHECK: ALIGN's
; warning "Segment alignment not strict enough" when the segment's own alignment is weaker than
; asked for (ALIGN 2 in a byte aligned segment, ALIGN 4 in a byte or word one, ALIGN 8 or 16 in
; one up to dword, ALIGN 32 and more in one up to paragraph); then the mask CX popped and the
; location counter padded until it is a multiple: zero bytes when the segment's SEG_USED flag is
; clear, else 87h DBh (XCHG BX,BX) while two bytes or more remain and 90h (NOP) for the last.
ALIGN_CHECK_BYTE:	call	SEGMENT_BYTE_ALIGNED	;@0D1ED
	jmp	short ALIGN_CHECK	;@0D1F0
ALIGN_CHECK_WORD:	call	SEGMENT_WORD_ALIGNED	;@0D1F2
	jmp	short ALIGN_CHECK	;@0D1F5
ALIGN_CHECK_DWORD:	call	SEGMENT_DWORD_ALIGNED	;@0D1F7
	jmp	short ALIGN_CHECK	;@0D1FA
ALIGN_CHECK_PARA:	call	SEGMENT_PARA_ALIGNED	;@0D1FC
ALIGN_CHECK:	jne	@@1	;@0D1FF
	call	WARN_ALIGNMENT	;@0D201
@@1:	pop	cx	;@0D204
@@2:	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0D205
	test	ax, cx	;@0D208
	je	END_STATEMENT_JUMP	;@0D20A
	mov	es, word ptr ds:[CURRENT_SEGMENT]	;@0D20C
	call	SEGMENT_USED	;@0D210
	jne	@@4	;@0D213
	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@0D215
	jne	@@3	;@0D21A
	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0D21C
@@3:	push	cx	;@0D221
	xor	cl, cl	;@0D222
	call	EMIT_OPCODE	;@0D224
	pop	cx	;@0D227
	jmp	@@2	;@0D228
@@4:	inc	ax	;@0D22A
	test	ax, cx	;@0D22B
	je	@@5	;@0D22D
	push	cx	;@0D22F
	mov	cl, 87h	;@0D230
	call	EMIT_OPCODE_CL	;@0D232
	mov	cl, 0DBh	;@0D235
	call	EMIT_OPCODE_CL	;@0D237
	pop	cx	;@0D23A
	jmp	@@2	;@0D23B
@@5:	push	cx	;@0D23D
	mov	cl, 90h	;@0D23E
	call	EMIT_OPCODE_CL	;@0D240
	pop	cx	;@0D243
	jmp	@@2	;@0D244
; DIR_EVEN: the EVEN directive.
DIR_EVEN:	call	DIRECTIVE_START	;@0D246
	jne	TOKENIZE_REST_JUMP_2	;@0D249
	mov	ax, 2	;@0D24B
	jmp	ALIGN_TO	;@0D24E
; DIR_EVENDATA: the EVENDATA directive.
DIR_EVENDATA:	call	DIRECTIVE_START	;@0D251
	jne	TOKENIZE_REST_JUMP_2	;@0D254
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0D256
	jne	ERROR_ALIGN_IN_STRUC	;@0D25B
	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@0D25D
	jcxz	@@2	;@0D261
	test	byte ptr ds:[LOCATION_COUNTER], 1	;@0D263
	je	@@1	;@0D268
	mov	ax, 1	;@0D26A
	call	RESERVE_BYTES	;@0D26D
@@1:	jmp	END_OF_STATEMENT	;@0D270
@@2:	jmp	ERROR_NO_SEGMENT_ALIGN	;@0D273
; DIR_EXITM: the EXITM directive.
DIR_EXITM:	call	DIRECTIVE_START	;@0D276
	jne	DIR_NAME_SKIP	;@0D279
	push	si	;@0D27B
	call	far ptr END_MACRO_SOURCE	;@0D27C
	pop	si	;@0D281
	jmp	END_OF_STATEMENT	;@0D282
; DIR_ENDM: the ENDM directive met outside a macro or repeat block: "Can't use this outside
; macro".
DIR_ENDM:	call	DIRECTIVE_START	;@0D285
	jne	DIR_NAME_SKIP	;@0D288
	mov	cx, 28h	;@0D28A
	call	ERROR_REPORT	;@0D28D
	jmp	END_OF_STATEMENT	;@0D290
; DIR_NAME: the NAME directive: the module name, noted (NOTE_MODULE) only in IDEAL mode
; (MODE_FLAGS 1000h) and ignored in MASM mode; no name: "Missing module name".
DIR_NAME:	call	DIRECTIVE_START	;@0D293
	jne	DIR_NAME_SKIP	;@0D296
	call	NEXT_TOKEN	;@0D298
	jne	@@2	;@0D29B
	mov	ax, dx	;@0D29D
	call	NOT_A_NAME	;@0D29F
	je	@@2	;@0D2A2
	add	si, 2	;@0D2A4
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0D2A7
	je	@@1	;@0D2AD
	mov	es, ax	;@0D2AF
	call	SYMBOL_NAME	;@0D2B1
	call	NOTE_MODULE	;@0D2B4
@@1:	jmp	END_OF_STATEMENT	;@0D2B7
@@2:	mov	cx, 74h	;@0D2BA
	call	ERROR_REPORT	;@0D2BD
	jmp	END_OF_STATEMENT	;@0D2C0
; DIR_NAME_SKIP: skip the rest of the line: a jump island placed after DIR_NAME.
DIR_NAME_SKIP:	jmp	SKIP_REST_OF_LINE	;@0D2C3
; DIR_ORG: the ORG directive.
DIR_ORG:	call	DIRECTIVE_START	;@0D2C6
	jne	DIR_NAME_SKIP	;@0D2C9
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0D2CB
	je	@@1	;@0D2D0
	mov	cx, 49h	;@0D2D2
	jmp	ERROR_REPORT	;@0D2D5
@@1:	call	PARSE_OPERAND	;@0D2D8
	jne	@@2	;@0D2DB
	call	ORG_ADDRESS	;@0D2DD
	mov	dx, cx	;@0D2E0
	call	SET_LOCATION	;@0D2E2
	jmp	END_OF_STATEMENT	;@0D2E5
@@2:	mov	cx, 2	;@0D2E8
	jmp	ERROR_REPORT	;@0D2EB
; DIR_ERR: the .ERR and ERR directives.
DIR_ERR:	call	DIRECTIVE_START	;@0D2EE
	jne	DIR_NAME_SKIP	;@0D2F1
; USER_ERROR: "User generated error" (the ERR and .ERR directives).
USER_ERROR:	mov	cx, 3Bh	;@0D2F3
	call	ERROR_REPORT	;@0D2F6
	jmp	END_OF_STATEMENT	;@0D2F9
; DIR_ERRIF: the .ERRNZ and ERRIF directives.
DIR_ERRIF:	call	DIRECTIVE_START	;@0D2FC
	jne	DIR_ERRIFDEF_SKIP	;@0D2FF
	call	IF_VALUE	;@0D301
	jne	USER_ERROR	;@0D304
	jmp	END_OF_STATEMENT	;@0D306
; DIR_ERRIFE: the .ERRE and ERRIFE directives.
DIR_ERRIFE:	call	DIRECTIVE_START	;@0D309
	jne	DIR_ERRIFDEF_SKIP	;@0D30C
	call	IF_VALUE	;@0D30E
	je	USER_ERROR	;@0D311
	jmp	END_OF_STATEMENT	;@0D313
; DIR_ERRIF1: the .ERR1 and ERRIF1 directives.
DIR_ERRIF1:	call	DIRECTIVE_START	;@0D316
	jne	DIR_ERRIFDEF_SKIP	;@0D319
	test	byte ptr ds:[PASS_FLAGS], 8	;@0D31B
	je	USER_ERROR	;@0D320
	jmp	END_OF_STATEMENT	;@0D322
; DIR_ERRIF2: the .ERR2 and ERRIF2 directives: "User generated error" when PASS_FLAGS bit 3 is set
; (not the first pass, as in IF1); in the first pass another pass is asked for
; (ANOTHER_PASS_NEEDED) while passes are left, or with none left the warning "Pass-dependent
; construction encountered" (warning class 10h).
DIR_ERRIF2:	call	DIRECTIVE_START	;@0D325
	jne	DIR_ERRIFDEF_SKIP	;@0D328
	test	byte ptr ds:[PASS_FLAGS], 8	;@0D32A
	jne	USER_ERROR	;@0D32F
	cmp	word ptr ds:[PASSES_LEFT], 0	;@0D331
	je	@@1	;@0D336
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED], 0FFh	;@0D338
	jmp	short @@2	;@0D33D
@@1:	test	word ptr ds:[WARNING_FLAGS], 10h	;@0D33F
	je	@@2	;@0D345
	mov	cx, 805Ch	;@0D347
	call	ERROR_REPORT	;@0D34A
@@2:	jmp	END_OF_STATEMENT	;@0D34D
; DIR_ERRIFDEF: the .ERRDEF and ERRIFDEF directives.
DIR_ERRIFDEF:	call	DIRECTIVE_START	;@0D350
	jne	DIR_ERRIFDEF_SKIP	;@0D353
	call	IS_DEFINED_NAME	;@0D355
	je	@@1	;@0D358
	jmp	USER_ERROR	;@0D35A
@@1:	jmp	END_OF_STATEMENT	;@0D35C
; DIR_ERRIFDEF_SKIP: skip the rest of the line: a jump island placed after DIR_ERRIFDEF.
DIR_ERRIFDEF_SKIP:	jmp	SKIP_REST_OF_LINE	;@0D35F
; DIR_ERRIFNDEF: the .ERRNDEF and ERRIFNDEF directives.
DIR_ERRIFNDEF:	call	DIRECTIVE_START	;@0D362
	jne	DIR_ERRIFDEF_SKIP	;@0D365
	call	IS_DEFINED_NAME	;@0D367
	jne	@@1	;@0D36A
	jmp	USER_ERROR	;@0D36C
@@1:	jmp	END_OF_STATEMENT	;@0D36E
; DIR_ERRIFDIF: the .ERRDIF and ERRIFDIF directives.
DIR_ERRIFDIF:	call	DIRECTIVE_START	;@0D371
	jne	DIR_ERRIFIDN_RET	;@0D374
	call	COMPARE_TEXT_ARGS	;@0D376
	je	@@1	;@0D379
	jmp	USER_ERROR	;@0D37B
@@1:	jmp	END_OF_STATEMENT	;@0D37E
; DIR_ERRIFIDN: the .ERRIDN and ERRIFIDN directives.
DIR_ERRIFIDN:	call	DIRECTIVE_START	;@0D381
	jne	DIR_ERRIFIDN_RET	;@0D384
	call	COMPARE_TEXT_ARGS	;@0D386
	jne	@@1	;@0D389
	jmp	USER_ERROR	;@0D38B
@@1:	jmp	END_OF_STATEMENT	;@0D38E
; DIR_ERRIFIDN_RET: return: a jump island placed after DIR_ERRIFIDN.
DIR_ERRIFIDN_RET:	ret	;@0D391
; DIR_ERRIFDIFI: the .ERRDIFI and ERRIFDIFI directives.
DIR_ERRIFDIFI:	call	DIRECTIVE_START	;@0D392
	jne	DIR_ERRIFIDN_RET	;@0D395
	call	COMPARE_TEXT_ARGS_I	;@0D397
	je	@@1	;@0D39A
	jmp	USER_ERROR	;@0D39C
@@1:	jmp	END_OF_STATEMENT	;@0D39F
; DIR_ERRIFIDNI: the .ERRIDNI and ERRIFIDNI directives.
DIR_ERRIFIDNI:	call	DIRECTIVE_START	;@0D3A2
	jne	DIR_ERRIFIDN_RET	;@0D3A5
	call	COMPARE_TEXT_ARGS_I	;@0D3A7
	jne	@@1	;@0D3AA
	jmp	USER_ERROR	;@0D3AC
@@1:	jmp	END_OF_STATEMENT	;@0D3AF
; DIR_ERRIFB: the .ERRB and ERRIFB directives.
DIR_ERRIFB:	call	DIRECTIVE_START	;@0D3B2
	jne	DIR_ERRIFIDN_RET	;@0D3B5
	call	TEXT_ARG_BLANK	;@0D3B7
	jne	DIR_ERRIFIDN_RET	;@0D3BA
	mov	cx, 3Bh	;@0D3BC
	jmp	ERROR_REPORT	;@0D3BF
; DIR_ERRIFNB: the .ERRNB and ERRIFNB directives.
DIR_ERRIFNB:	call	DIRECTIVE_START	;@0D3C2
	jne	DIR_ERRIFIDN_RET	;@0D3C5
	call	TEXT_ARG_BLANK	;@0D3C7
	je	DIR_ERRIFIDN_RET	;@0D3CA
	mov	cx, 3Bh	;@0D3CC
	jmp	ERROR_REPORT	;@0D3CF
; DIR_IF: the IF directive.
DIR_IF:	call	DIRECTIVE_START_COND	;@0D3D2
	jne	IF_SKIPPED	;@0D3D5
	call	IF_VALUE	;@0D3D7
	jne	IF_TRUE	;@0D3DA
	jmp	short IF_FALSE	;@0D3DC
; DIR_IFE: the IFE directive.
DIR_IFE:	call	DIRECTIVE_START_COND	;@0D3DE
	jne	IF_SKIPPED	;@0D3E1
	call	IF_VALUE	;@0D3E3
	je	IF_TRUE	;@0D3E6
	jmp	short IF_FALSE	;@0D3E8
; DIR_IF1: the IF1 directive.
DIR_IF1:	call	DIRECTIVE_START_COND	;@0D3EA
	jne	IF_SKIPPED	;@0D3ED
	test	byte ptr ds:[PASS_FLAGS], 8	;@0D3EF
	jne	IF_FALSE	;@0D3F4
	call	NOTE_PASS_DEPENDENT_2	;@0D3F6
	jmp	short IF_TRUE	;@0D3F9
; DIR_IF2: the IF2 directive.
DIR_IF2:	call	DIRECTIVE_START_COND	;@0D3FB
	jne	IF_SKIPPED	;@0D3FE
	test	byte ptr ds:[PASS_FLAGS], 8	;@0D400
	jne	IF_TRUE	;@0D405
	call	NOTE_PASS_DEPENDENT_2	;@0D407
	jmp	short IF_FALSE	;@0D40A
; DIR_IFDEF: the IFDEF directive.
DIR_IFDEF:	call	DIRECTIVE_START_COND	;@0D40C
	jne	IF_SKIPPED	;@0D40F
	call	IS_DEFINED_NAME	;@0D411
	jne	IF_TRUE	;@0D414
; IF_FALSE, IF_SKIPPED, IF_TRUE: a conditional begins, one level deeper (COND_DEPTH): IF_FALSE
; turns assembly off from this level (COND_FALSE_LEVEL := the depth, COND_TRUE_LEVEL := 0);
; IF_TRUE notes this level's block as true (COND_TRUE_LEVEL := the depth), so a later ELSE or
; ELSEIF is false; IF_SKIPPED (inside a false block already) only counts the level. IF_FALSE and
; IF_TRUE then check the rest of the line (END_OF_STATEMENT) unless QUIRKS is on (MODE_FLAGS bit
; 2000h, cleared only by QUIRKS).
IF_FALSE:	mov	al, byte ptr ds:[COND_DEPTH]	;@0D416
	inc	al	;@0D419
	mov	byte ptr ds:[COND_DEPTH], al	;@0D41B
	mov	byte ptr ds:[COND_FALSE_LEVEL], al	;@0D41E
	mov	byte ptr ds:[COND_TRUE_LEVEL], 0	;@0D421
	test	word ptr ds:[MODE_FLAGS], 2000h	;@0D426
	je	IF_TRUE_RET	;@0D42C
	jmp	END_OF_STATEMENT	;@0D42E
IF_SKIPPED:	inc	byte ptr ds:[COND_DEPTH]	;@0D431
	ret	;@0D435
IF_TRUE:	mov	al, byte ptr ds:[COND_DEPTH]	;@0D436
	inc	al	;@0D439
	mov	byte ptr ds:[COND_DEPTH], al	;@0D43B
	mov	byte ptr ds:[COND_TRUE_LEVEL], al	;@0D43E
	test	word ptr ds:[MODE_FLAGS], 2000h	;@0D441
	je	IF_TRUE_RET	;@0D447
	jmp	END_OF_STATEMENT	;@0D449
; IF_TRUE_RET: return: a jump island placed after IF_TRUE.
IF_TRUE_RET:	ret	;@0D44C
; DIR_IFNDEF: the IFNDEF directive.
DIR_IFNDEF:	call	DIRECTIVE_START_COND	;@0D44D
	jne	IF_SKIPPED	;@0D450
	call	IS_DEFINED_NAME	;@0D452
	je	IF_TRUE	;@0D455
	jmp	IF_FALSE	;@0D457
; DIR_IFDIF: the IFDIF directive.
DIR_IFDIF:	call	DIRECTIVE_START_COND	;@0D459
	jne	IF_SKIPPED	;@0D45C
	call	COMPARE_TEXT_ARGS	;@0D45E
	jne	IF_TRUE	;@0D461
	jmp	IF_FALSE	;@0D463
; DIR_IFIDN: the IFIDN directive.
DIR_IFIDN:	call	DIRECTIVE_START_COND	;@0D465
	jne	IF_SKIPPED	;@0D468
	call	COMPARE_TEXT_ARGS	;@0D46A
	je	IF_TRUE	;@0D46D
	jmp	IF_FALSE	;@0D46F
; DIR_IFDIFI: the IFDIFI directive.
DIR_IFDIFI:	call	DIRECTIVE_START_COND	;@0D471
	jne	IF_SKIPPED	;@0D474
	call	COMPARE_TEXT_ARGS_I	;@0D476
	jne	IF_TRUE	;@0D479
	jmp	IF_FALSE	;@0D47B
; DIR_IFIDNI: the IFIDNI directive.
DIR_IFIDNI:	call	DIRECTIVE_START_COND	;@0D47D
	jne	IF_SKIPPED	;@0D480
	call	COMPARE_TEXT_ARGS_I	;@0D482
	je	IF_TRUE	;@0D485
	jmp	IF_FALSE	;@0D487
; DIR_IFB: the IFB directive.
DIR_IFB:	call	DIRECTIVE_START_COND	;@0D489
	jne	IF_SKIPPED	;@0D48C
	call	TEXT_ARG_BLANK	;@0D48E
	je	IF_TRUE	;@0D491
	jmp	IF_FALSE	;@0D493
; DIR_IFNB: the IFNB directive.
DIR_IFNB:	call	DIRECTIVE_START_COND	;@0D495
	jne	IF_SKIPPED	;@0D498
	call	TEXT_ARG_BLANK	;@0D49A
	jne	IF_TRUE	;@0D49D
	jmp	IF_FALSE	;@0D49F
; NOTE_PASS_DEPENDENT_2: a pass-dependent construct: another pass asked for when passes are left,
; else warning 5Ch.
NOTE_PASS_DEPENDENT_2:	cmp	word ptr ds:[PASSES_LEFT], 0	;@0D4A2
	je	@@2	;@0D4A7
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED], 0FFh	;@0D4A9
@@1:	ret	;@0D4AE
@@2:	test	word ptr ds:[WARNING_FLAGS], 10h	;@0D4AF
	je	@@1	;@0D4B5
	mov	cx, 805Ch	;@0D4B7
	jmp	ERROR_REPORT	;@0D4BA
; IF_VALUE: the expression of an IF: zero flag when it is 0.
IF_VALUE:	call	PARSE_OPERAND	;@0D4BD
	jne	@@1	;@0D4C0
	call	OPERAND_VALUE	;@0D4C2
	or	ax, cx	;@0D4C5
	ret	;@0D4C7
@@1:	xor	ax, ax	;@0D4C8
	ret	;@0D4CA
; IS_DEFINED_NAME: IFDEF's and ERRIFDEF's test: zero flag clear when the name is a defined symbol
; or a register.
IS_DEFINED_NAME:	call	NEXT_TOKEN_RAW	;@0D4CB
	jne	@@3	;@0D4CE
	add	si, 2	;@0D4D0
	push	dx	;@0D4D3
	call	REGISTER_INDEX	;@0D4D4
	pop	ax	;@0D4D7
	jae	@@1	;@0D4D8
	jmp	IS_DEFINED_BODY	;@0D4DA
@@1:	xor	al, al	;@0D4DD
	dec	al	;@0D4DF
@@2:	ret	;@0D4E1
@@3:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0D4E2
	je	@@2	;@0D4E8
	mov	cx, 0Dh	;@0D4EA
	call	ERROR_REPORT	;@0D4ED
	xor	al, al	;@0D4F0
	ret	;@0D4F2
; COMPARE_TEXT_ARGS: IFIDN's test: the two <text> arguments compared exactly (zero flag when equal).
COMPARE_TEXT_ARGS:	call	TWO_TEXT_ARGS	;@0D4F3
	jne	COMPARE_TEXT_ARGS_RET	;@0D4F6
	repe cmpsb	;@0D4F8
; COMPARE_TEXT_ARGS_RET: return: a jump island placed after COMPARE_TEXT_ARGS.
COMPARE_TEXT_ARGS_RET:	ret	;@0D4FA
; COMPARE_TEXT_ARGS_I: IFIDNI's test: the two <text> arguments compared ignoring case (zero flag
; when equal).
COMPARE_TEXT_ARGS_I:	call	TWO_TEXT_ARGS	;@0D4FB
	jne	COMPARE_TEXT_ARGS_RET	;@0D4FE
	jcxz	COMPARE_TEXT_ARGS_RET	;@0D500
@@1:	lodsb	;@0D502
	cmp	al, 61h	;@0D503
	jb	@@2	;@0D505
	cmp	al, 7Bh	;@0D507
	jae	@@2	;@0D509
	sub	al, 20h	;@0D50B
@@2:	mov	ah, byte ptr es:[di]	;@0D50D
	inc	di	;@0D510
	cmp	ah, 61h	;@0D511
	jb	@@3	;@0D514
	cmp	ah, 7Bh	;@0D516
	jae	@@3	;@0D519
	sub	ah, 20h	;@0D51B
@@3:	cmp	al, ah	;@0D51E
	jne	COMPARE_TEXT_ARGS_RET	;@0D520
	loop	@@1	;@0D522
	ret	;@0D524
; TWO_TEXT_ARGS: the two <text> arguments of COMPARE_TEXT_ARGS and COMPARE_TEXT_ARGS_I, separated
; by a comma (in MASM mode the statement is tokenized again first, RESTART_STATEMENT): SI the
; first, ES:DI the second (ES = SS), CX their length, zero flag set when both are there and of
; equal length; zero flag clear when the lengths differ, or, after "Missing argument or <" (error
; 83h), when an argument or the comma is missing.
TWO_TEXT_ARGS:	call	RESTART_STATEMENT	;@0D525
	call	TEXT_ARGUMENT	;@0D528
	jne	@@1	;@0D52B
	push	bx	;@0D52D
	push	cx	;@0D52E
	call	NEXT_TOKEN	;@0D52F
	pop	cx	;@0D532
	pop	bx	;@0D533
	jne	@@1	;@0D534
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0D536
	je	@@2	;@0D53A
@@1:	mov	cx, 83h	;@0D53C
	call	ERROR_REPORT	;@0D53F
	xor	al, al	;@0D542
	dec	al	;@0D544
	ret	;@0D546
@@2:	add	si, 2	;@0D547
	push	cx	;@0D54A
	push	bx	;@0D54B
	call	TEXT_ARGUMENT	;@0D54C
	pop	si	;@0D54F
	pop	ax	;@0D550
	jne	@@1	;@0D551
	xor	ax, cx	;@0D553
	jne	@@3	;@0D555
	mov	di, bx	;@0D557
	push	ss	;@0D559
	pop	es	;@0D55A
@@3:	ret	;@0D55B
; TEXT_ARG_BLANK: the <text> argument of IFB, IFNB, ERRIFB and ERRIFNB (in MASM mode the statement
; is tokenized again first, RESTART_STATEMENT): zero flag when it is blank (CX 0); with no <text>
; "Missing argument or <" (error 83h) and zero flag set, so it counts as blank.
TEXT_ARG_BLANK:	call	RESTART_STATEMENT	;@0D55C
	call	TEXT_ARGUMENT	;@0D55F
	jne	@@1	;@0D562
	and	cx, cx	;@0D564
	ret	;@0D566
@@1:	mov	cx, 83h	;@0D567
	call	ERROR_REPORT	;@0D56A
	xor	al, al	;@0D56D
	ret	;@0D56F
; DIR_ELSEIF: the ELSEIF directive.
DIR_ELSEIF:	mov	bx, offset DIR_IF	;@0D570
	jmp	short ELSEIF_COMMON	;@0D573
; DIR_ELSEIFE: the ELSEIFE directive.
DIR_ELSEIFE:	mov	bx, offset DIR_IFE	;@0D575
	jmp	short ELSEIF_COMMON	;@0D578
; DIR_ELSEIF1: the ELSEIF1 directive.
DIR_ELSEIF1:	mov	bx, offset DIR_IF1	;@0D57A
	jmp	short ELSEIF_COMMON	;@0D57D
; DIR_ELSEIF2: the ELSEIF2 directive.
DIR_ELSEIF2:	mov	bx, offset DIR_IF2	;@0D57F
	jmp	short ELSEIF_COMMON	;@0D582
; DIR_ELSEIFDEF: the ELSEIFDEF directive.
DIR_ELSEIFDEF:	mov	bx, offset DIR_IFDEF	;@0D584
	jmp	short ELSEIF_COMMON	;@0D587
; DIR_ELSEIFNDEF: the ELSEIFNDEF directive.
DIR_ELSEIFNDEF:	mov	bx, offset DIR_IFNDEF	;@0D589
	jmp	short ELSEIF_COMMON	;@0D58C
; DIR_ELSEIFDIF: the ELSEIFDIF directive.
DIR_ELSEIFDIF:	mov	bx, offset DIR_IFDIF	;@0D58E
	jmp	short ELSEIF_COMMON	;@0D591
; DIR_ELSEIFIDN: the ELSEIFIDN directive.
DIR_ELSEIFIDN:	mov	bx, offset DIR_IFIDN	;@0D593
	jmp	short ELSEIF_COMMON	;@0D596
; DIR_ELSEIFDIFI: the ELSEIFDIFI directive.
DIR_ELSEIFDIFI:	mov	bx, offset DIR_IFDIFI	;@0D598
	jmp	short ELSEIF_COMMON	;@0D59B
; DIR_ELSEIFIDNI: the ELSEIFIDNI directive.
DIR_ELSEIFIDNI:	mov	bx, offset DIR_IFIDNI	;@0D59D
	jmp	short ELSEIF_COMMON	;@0D5A0
; DIR_ELSEIFB: the ELSEIFB directive.
DIR_ELSEIFB:	mov	bx, offset DIR_IFB	;@0D5A2
	jmp	short ELSEIF_COMMON	;@0D5A5
; DIR_ELSEIFNB: the ELSEIFNB directive.
DIR_ELSEIFNB:	mov	bx, offset DIR_IFNB	;@0D5A7
; ELSEIF_COMMON: the ELSEIFxx directives, BX the matching IFxx handler (DIR_IF .. DIR_IFNB): with
; no open conditional "ELSE or ENDIF without IF" (ERROR_NO_IF); when this level's block was true
; (COND_DEPTH = COND_TRUE_LEVEL) the rest of it is turned off (SET_IF_STATE); when this level is
; the false one (COND_DEPTH = COND_FALSE_LEVEL) assembly is turned back on, the level closed and
; the IF handler BX jumped to, which reopens it with its own test; inside an outer false block
; nothing is done (formerly ELSE_CHECK).
ELSEIF_COMMON:	push	bx	;@0D5AA
	call	DIRECTIVE_START_COND	;@0D5AB
	pop	bx	;@0D5AE
	mov	al, byte ptr ds:[COND_DEPTH]	;@0D5AF
	and	al, al	;@0D5B2
	je	ERROR_NO_IF	;@0D5B4
	cmp	al, byte ptr ds:[COND_TRUE_LEVEL]	;@0D5B6
	je	SET_IF_STATE	;@0D5BA
	cmp	al, byte ptr ds:[COND_FALSE_LEVEL]	;@0D5BC
	jne	DIR_ELSE_RET	;@0D5C0
	mov	byte ptr ds:[COND_FALSE_LEVEL], 0	;@0D5C2
	dec	byte ptr ds:[COND_DEPTH]	;@0D5C7
	jmp	bx	;@0D5CB
; DIR_ELSE: the ELSE directive.
DIR_ELSE:	call	DIRECTIVE_START_COND	;@0D5CD
	mov	al, byte ptr ds:[COND_DEPTH]	;@0D5D0
	and	al, al	;@0D5D3
	je	ERROR_NO_IF	;@0D5D5
	cmp	al, byte ptr ds:[COND_TRUE_LEVEL]	;@0D5D7
	je	SET_IF_STATE	;@0D5DB
	cmp	al, byte ptr ds:[COND_FALSE_LEVEL]	;@0D5DD
	je	@@1	;@0D5E1
	ret	;@0D5E3
@@1:	mov	byte ptr ds:[COND_TRUE_LEVEL], al	;@0D5E4
	mov	byte ptr ds:[COND_FALSE_LEVEL], 0	;@0D5E7
	jmp	END_OF_STATEMENT	;@0D5EC
; SET_IF_STATE: COND_FALSE_LEVEL := AL (the current depth), turning assembly off from this level,
; for an ELSE or ELSEIF after a block that was true; then return.
SET_IF_STATE:	mov	byte ptr ds:[COND_FALSE_LEVEL], al	;@0D5EF
; DIR_ELSE_RET: return: a jump island placed after DIR_ELSE.
DIR_ELSE_RET:	ret	;@0D5F2
; ERROR_NO_IF: "ELSE or ENDIF without IF" (error 37h).
ERROR_NO_IF:	mov	cx, 37h	;@0D5F3
	jmp	ERROR_REPORT	;@0D5F6
; DIR_ENDIF: the ENDIF directive.
DIR_ENDIF:	call	DIRECTIVE_START_COND	;@0D5F9
	mov	al, byte ptr ds:[COND_DEPTH]	;@0D5FC
	and	al, al	;@0D5FF
	je	ERROR_NO_IF	;@0D601
	dec	byte ptr ds:[COND_DEPTH]	;@0D603
	cmp	al, byte ptr ds:[COND_FALSE_LEVEL]	;@0D607
	jne	@@1	;@0D60B
	mov	byte ptr ds:[COND_FALSE_LEVEL], 0	;@0D60D
@@1:	cmp	byte ptr ds:[COND_FALSE_LEVEL], 0	;@0D612
	jne	@@2	;@0D617
	mov	al, byte ptr ds:[COND_DEPTH]	;@0D619
	mov	byte ptr ds:[COND_TRUE_LEVEL], al	;@0D61C
@@2:	jmp	END_OF_STATEMENT	;@0D61F
; DIR_INCLUDE: the INCLUDE directive.
DIR_INCLUDE:	call	DIRECTIVE_START	;@0D622
	jne	INCLUDE_SKIP_LINE	;@0D625
	call	PARSE_FILE_NAME	;@0D627
	jne	ERROR_NEED_FILE_NAME	;@0D62A
	push	si	;@0D62C
	call	far ptr FIND_INCLUDE	;@0D62D
	call	far ptr BEGIN_SOURCE_FILE	;@0D632
	pop	si	;@0D637
	jmp	END_OF_STATEMENT	;@0D638
; INCLUDE_SKIP_LINE: INCLUDE and INCLUDELIB inside a false conditional (DIRECTIVE_START zero flag
; clear): the file name passed over with PARSE_FILE_NAME, then the rest of the line tokenized
; (SKIP_REST_OF_LINE); with no file name it just returns. No error is reported (formerly
; INCLUDE_FILE_NAME).
INCLUDE_SKIP_LINE:	call	PARSE_FILE_NAME	;@0D63B
	jne	ERROR_NEED_FILE_NAME_RET	;@0D63E
	jmp	SKIP_REST_OF_LINE	;@0D640
; ERROR_NEED_FILE_NAME: "Need file name after INCLUDE" (error 11h).
ERROR_NEED_FILE_NAME:	mov	cx, 11h	;@0D643
	call	ERROR_REPORT	;@0D646
; ERROR_NEED_FILE_NAME_RET: return: a jump island placed after ERROR_NEED_FILE_NAME.
ERROR_NEED_FILE_NAME_RET:	ret	;@0D649
; DIR_INCLUDELIB: the INCLUDELIB directive.
DIR_INCLUDELIB:	call	DIRECTIVE_START	;@0D64A
	jne	INCLUDE_SKIP_LINE	;@0D64D
	call	PARSE_FILE_NAME	;@0D64F
	jne	ERROR_NEED_FILE_NAME	;@0D652
	call	NOTE_INCLUDELIB	;@0D654
	jmp	END_OF_STATEMENT	;@0D657
; PARSE_FILE_NAME: the file name of INCLUDE or INCLUDELIB: BX its characters, CX its length, zero
; flag set; zero flag clear when there is none (the callers then report "Need file name after
; INCLUDE", ERROR_NEED_FILE_NAME, or, inside a false conditional, just return). In MASM mode the
; statement is tokenized again from its start (RESTART_STATEMENT) and the name is the characters
; up to a blank, a comma or the end (FILE_NAME_TEXT); in Ideal mode (MODE_FLAGS 1000h) it is the
; next token, which must be a kind 0Bh token (NOT_A_NAME_2), a quoted string, whose characters
; NUMBER_VALUE copies without the quotes into NUMBER_BUFFER (QUOTED_VALUE_2: BX = 53C2h, CX the
; count). A number token gives its value there instead (CX 1).
PARSE_FILE_NAME:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0D65A
	jne	@@1	;@0D660
	call	RESTART_STATEMENT	;@0D662
	call	FILE_NAME_TEXT	;@0D665
	jne	@@2	;@0D668
	ret	;@0D66A
@@1:	call	NEXT_TOKEN	;@0D66B
	jne	@@2	;@0D66E
	call	NOT_A_NAME_2	;@0D670
	jne	@@2	;@0D673
	add	si, 2	;@0D675
	mov	es, ax	;@0D678
	call	SYMBOL_NAME	;@0D67A
	xor	ah, ah	;@0D67D
	call	NUMBER_VALUE	;@0D67F
	xor	al, al	;@0D682
@@2:	ret	;@0D684
; DIR_DOT_ALPHA: the .ALPHA directive.
DIR_DOT_ALPHA:	call	DIRECTIVE_START	;@0D685
	jne	DIR_QDEBUG_SKIP	;@0D688
	or	word ptr ds:[OPTION_FLAGS], 10h	;@0D68A
	jmp	END_OF_STATEMENT	;@0D68F
; DIR_DOT_SEQ: the .SEQ directive.
DIR_DOT_SEQ:	call	DIRECTIVE_START	;@0D692
	jne	DIR_QDEBUG_SKIP	;@0D695
	and	word ptr ds:[OPTION_FLAGS], -11h	;@0D697
	jmp	END_OF_STATEMENT	;@0D69C
; DIR_QDEBUG: the ?DEBUG directive.
DIR_QDEBUG:	call	DIRECTIVE_START	;@0D69F
	jne	DIR_QDEBUG_SKIP	;@0D6A2
	test	word ptr ds:[OPTION_FLAGS], 4008h	;@0D6A4
	jne	DIR_QDEBUG_SKIP	;@0D6AA
	call	NEXT_TOKEN_RAW	;@0D6AC
	jne	DIR_QDEBUG_SKIP	;@0D6AF
	push	ss	;@0D6B1
	pop	es	;@0D6B2
	mov	di, SYM_DGROUP+3Ch	;@0D6B3
	mov	cx, 6	;@0D6B6
	repne scasw	;@0D6B9
	jne	DIR_QDEBUG_SKIP	;@0D6BB
	add	si, 2	;@0D6BD
	mov	bx, 5	;@0D6C0
	sub	bx, cx	;@0D6C3
	shl	bx, 1	;@0D6C5
	jmp	word ptr [bx+QDEBUG_HANDLERS]	;@0D6C7
; DIR_QDEBUG_SKIP: skip the rest of the line: a jump island placed after DIR_QDEBUG.
DIR_QDEBUG_SKIP:	jmp	SKIP_REST_OF_LINE	;@0D6CB
; QDEBUG_C: the ?DEBUG option C.
QDEBUG_C:	call	NEXT_TOKEN	;@0D6CE
	jne	DIR_QDEBUG_SKIP	;@0D6D1
	add	si, 2	;@0D6D3
	mov	es, ax	;@0D6D6
	call	SYMBOL_NAME	;@0D6D8
	call	far ptr ADDRESS_HANDLE	;@0D6DB
	call	QDEBUG_DATA_FIXUP	;@0D6E0
	call	NEXT_TOKEN	;@0D6E3
	jne	@@1	;@0D6E6
	cmp	ax, word ptr ds:[KW_PLUS]	; "+"	;@0D6E8
	je	DIR_QDEBUG_SKIP	;@0D6EC
@@1:	jmp	QDEBUG_DATA_ENTRY	;@0D6EE
; QDEBUG_L: the ?DEBUG option L.
QDEBUG_L:	call	PARSE_OPERAND	;@0D6F1
	jne	DIR_QDEBUG_SKIP	;@0D6F4
	call	OPERAND_VALUE	;@0D6F6
	dec	ax	;@0D6F9
	jmp	NOTE_QDEBUG_LINE	;@0D6FA
; QDEBUG_S: the ?DEBUG option S.
QDEBUG_S:	call	NEXT_TOKEN	;@0D6FD
	jne	DIR_QDEBUG_SKIP	;@0D700
	add	si, 2	;@0D702
	mov	es, ax	;@0D705
	call	SYMBOL_NAME	;@0D707
	xor	ah, ah	;@0D70A
	call	NUMBER_VALUE	;@0D70C
	call	FIND_SYMBOL_OR_NUMBER	;@0D70F
	mov	es, dx	;@0D712
	call	SYMBOL_NAME	;@0D714
	mov	byte ptr ds:[QDEBUG_MODULE_SET], 0FFh	;@0D717
	jmp	NOTE_MODULE	;@0D71C
; QDEBUG_F: the ?DEBUG option F.
QDEBUG_F:	call	NEXT_TOKEN	;@0D71F
	jne	DIR_QDEBUG_SKIP	;@0D722
	mov	ax, dx	;@0D724
	push	dx	;@0D726
	call	SYMBOL_KIND	;@0D727
	test	al, 20h	;@0D72A
	je	@@2	;@0D72C
	add	si, 2	;@0D72E
	call	PARSE_OPERAND	;@0D731
	jne	@@2	;@0D734
	call	OPERAND_VALUE	;@0D736
	push	ax	;@0D739
	call	PARSE_OPERAND	;@0D73A
	jne	@@1	;@0D73D
	call	OPERAND_VALUE	;@0D73F
	mov	ch, al	;@0D742
	pop	bx	;@0D744
	pop	ax	;@0D745
	mov	es, ax	;@0D746
	push	bx	;@0D748
	push	cx	;@0D749
	push	si	;@0D74A
	call	LABEL_LOCATION	;@0D74B
	mov	di, si	;@0D74E
	pop	si	;@0D750
	pop	cx	;@0D751
	pop	bx	;@0D752
	jmp	NOTE_QDEBUG_SYMBOL	;@0D753
@@1:	pop	bx	;@0D756
@@2:	pop	dx	;@0D757
	ret	;@0D758
; INS_CALL: the CALL instruction.
INS_CALL:	call	EMIT_PENDING_PROLOG	;@0D759
	jne	@@3	;@0D75C
	mov	word ptr ds:[ITEM_NAME_SYMBOL], si	;@0D75E
	call	PARSE_OPERAND	;@0D762
	jne	@@2	;@0D765
	mov	word ptr ds:[ITEM_NAME_TOKEN], si	;@0D767
	call	NEXT_TOKEN	;@0D76B
	je	@@4	;@0D76E
@@1:	call	ENC_CALL	;@0D770
	jmp	END_OF_STATEMENT	;@0D773
@@2:	mov	cx, 0Dh	;@0D776
	call	ERROR_REPORT	;@0D779
	call	NEW_OPERAND	;@0D77C
	jmp	@@1	;@0D77F
@@3:	jmp	SKIP_REST_OF_LINE	;@0D781
@@4:	push	es	;@0D784
	call	PARSE_PROLOG_TYPE_TOKEN	;@0D785
	call	PARSE_LANGUAGE_TOKEN	;@0D788
	pop	es	;@0D78B
	call	NEXT_TOKEN	;@0D78C
	jne	@@1	;@0D78F
	test	byte ptr ds:[PARSED_LANGUAGE], 10h	;@0D791
	je	@@1	;@0D796
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0D798
	jne	@@1	;@0D79C
	add	si, 2	;@0D79E
	push	si	;@0D7A1
	call	SKIP_REST_OF_LINE	;@0D7A2
	push	ss	;@0D7A5
	pop	es	;@0D7A6
	mov	di, CALLPROC_NAME	;@0D7A7
	mov	cx, 8	;@0D7AA
	call	far ptr PUSH_SOURCE	;@0D7AD
	pop	si	;@0D7B2
	mov	word ptr ds:[FRAME_OFFSET], 0	;@0D7B3
	mov	bx, offset CALL_ARGUMENTS	;@0D7B9
	test	byte ptr ds:[PARSED_LANGUAGE], 20h	;@0D7BC
	jne	@@5	;@0D7C1
	mov	bx, offset CALL_ARGUMENTS_REVERSED	;@0D7C3
@@5:	call	bx	;@0D7C6
	push	ss	;@0D7C8
	pop	es	;@0D7C9
	push	si	;@0D7CA
	mov	di, PASS_EXPECTED_LOCATION+4	;@0D7CB
	mov	si, CALL_TEXT	;@0D7CE
	call	COPY_STRING_2	;@0D7D1
	mov	si, word ptr ds:[ITEM_NAME_SYMBOL]	;@0D7D4
	mov	bx, word ptr ds:[ITEM_NAME_TOKEN]	;@0D7D8
	call	CALL_ARG_TEXT	;@0D7DC
	mov	al, 0Dh	;@0D7DF
	stosb	;@0D7E1
	mov	bx, PASS_EXPECTED_LOCATION+4	;@0D7E2
	call	far ptr QUEUE_TEXT_LINE	;@0D7E5
	test	byte ptr ds:[PARSED_LANGUAGE], 20h	;@0D7EA
	jne	@@6	;@0D7EF
	mov	ax, word ptr ds:[FRAME_OFFSET]	;@0D7F1
	and	ax, ax	;@0D7F4
	je	@@6	;@0D7F6
	push	ss	;@0D7F8
	pop	es	;@0D7F9
	mov	di, ADD_SP_VALUE	;@0D7FA
	call	PUT_HEX_WORD	;@0D7FD
	mov	bx, ADD_SP_TEXT	;@0D800
	call	far ptr QUEUE_TEXT_LINE	;@0D803
@@6:	call	far ptr START_QUEUED_TEXT	;@0D808
	pop	si	;@0D80D
	jmp	END_OF_STATEMENT	;@0D80E
; CALL_ARGUMENTS, CALL_PUSH_ARGUMENT: the extended CALL's argument list (CALL proc language,
; arg, ...): a "PUSH arg" line queued for each (in the language's order), and ADD SP,n after for
; the C conventions.
CALL_ARGUMENTS:	mov	bx, offset CALL_PUSH_ARGUMENT	;@0D811
	jmp	PARSE_LIST	;@0D814
; CALL_ARGUMENTS_REVERSED: the CALL argument list pushed last first (the languages without
; PARSED_LANGUAGE 20h).
CALL_ARGUMENTS_REVERSED	equ	$	; equ $, not a label, to keep the @@ scope
@@4:	push	si	;@0D817
	call	NEXT_TOKEN	;@0D818
	je	@@1	;@0D81B
	mov	cx, 10h	;@0D81D
	call	ERROR_REPORT	;@0D820
	pop	ax	;@0D823
	ret	;@0D824
@@1:	add	si, 2	;@0D825
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0D828
	je	@@2	;@0D82C
	call	NEXT_TOKEN	;@0D82E
	je	@@1	;@0D831
	mov	word ptr ds:[ITEM_TYPE_STRUC], si	;@0D833
	jmp	short @@3	;@0D837
@@2:	call	@@4	;@0D839
@@3:	pop	si	;@0D83C
	call	CALL_PUSH_ARGUMENT	;@0D83D
	mov	si, word ptr ds:[ITEM_TYPE_STRUC]	;@0D840
	ret	;@0D844
CALL_PUSH_ARGUMENT:	push	si	;@0D845
	push	ss	;@0D846
	pop	es	;@0D847
	mov	di, PASS_EXPECTED_LOCATION+4	;@0D848
	mov	si, PUSH_TEXT	;@0D84B
	call	COPY_STRING_2	;@0D84E
	pop	si	;@0D851
	push	es	;@0D852
	push	di	;@0D853
	push	si	;@0D854
	call	PARSE_OPERAND	;@0D855
	je	@@1	;@0D858
	pop	ax	;@0D85A
	pop	ax	;@0D85B
	pop	ax	;@0D85C
	ret	;@0D85D
@@1:	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0D85E
	call	PUSH_ARGUMENT_SIZE	;@0D863
	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0	;@0D866
	add	word ptr ds:[FRAME_OFFSET], ax	;@0D86B
	mov	bx, si	;@0D86F
	pop	si	;@0D871
	pop	di	;@0D872
	pop	es	;@0D873
	call	CALL_ARG_TEXT	;@0D874
	push	es	;@0D877
	push	di	;@0D878
	push	si	;@0D879
	call	PARSE_OPERAND	;@0D87A
	je	@@1	;@0D87D
	pop	ax	;@0D87F
	pop	di	;@0D880
	pop	es	;@0D881
	mov	al, 0Dh	;@0D882
	stosb	;@0D884
	push	si	;@0D885
	mov	bx, PASS_EXPECTED_LOCATION+4	;@0D886
	call	far ptr QUEUE_TEXT_LINE	;@0D889
	pop	si	;@0D88E
	xor	al, al	;@0D88F
	ret	;@0D891
; CALL_ARG_TEXT: the tokens from SI up to BX written as text at ES:DI (DI advanced): each name as
; its symbol's name followed by a blank, any other token as its character; used for the extended
; CALL's queued "CALL target" and "PUSH arg" lines.
CALL_ARG_TEXT:	push	es	;@0D892
	push	di	;@0D893
	push	bx	;@0D894
	call	NEXT_TOKEN	;@0D895
	pop	bx	;@0D898
	mov	ax, dx	;@0D899
	pop	di	;@0D89B
	pop	es	;@0D89C
	and	ah, ah	;@0D89D
	je	@@1	;@0D89F
	push	bx	;@0D8A1
	push	si	;@0D8A2
	call	COPY_SYMBOL_NAME	;@0D8A3
	pop	si	;@0D8A6
	pop	bx	;@0D8A7
	mov	al, 20h	;@0D8A8
	stosb	;@0D8AA
	jmp	short @@2	;@0D8AB
@@1:	stosb	;@0D8AD
@@2:	add	si, 2	;@0D8AE
	cmp	si, bx	;@0D8B1
	jne	CALL_ARG_TEXT	;@0D8B3
	ret	;@0D8B5
; DIR_LOCAL: the LOCAL directive.
DIR_LOCAL:	call	DIRECTIVE_START	;@0D8B6
	jne	@@2	;@0D8B9
	call	NOTE_FRAME_NEEDED	;@0D8BB
	call	LOCAL_START_OFFSET	;@0D8BE
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 80h	;@0D8C1
	je	@@1	;@0D8C6
	sub	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@0D8C8
	sbb	dx, word ptr ds:[PROC_LOCAL_SIZE+2]	;@0D8CC
@@1:	mov	word ptr ds:[FRAME_OFFSET], ax	;@0D8D0
	mov	word ptr ds:[FRAME_OFFSET+2], dx	;@0D8D3
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 20h	;@0D8D7
	je	@@3	;@0D8DC
	push	si	;@0D8DE
	mov	bx, offset LOCAL_ITEM	;@0D8DF
	call	PARSE_LIST	;@0D8E2
	pop	si	;@0D8E5
	push	word ptr ds:[FRAME_OFFSET]	;@0D8E6
	push	word ptr ds:[FRAME_OFFSET+2]	;@0D8EA
	mov	bx, offset LOCAL_ITEM_2	;@0D8EE
	call	PARSE_LIST	;@0D8F1
	pop	word ptr ds:[FRAME_OFFSET+2]	;@0D8F4
	pop	word ptr ds:[FRAME_OFFSET]	;@0D8F8
	jmp	short @@4	;@0D8FC
@@2:	jmp	SKIP_REST_OF_LINE	;@0D8FE
@@3:	mov	bx, offset LOCAL_ITEM_3	;@0D901
	call	PARSE_LIST	;@0D904
@@4:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 80h	;@0D907
	je	@@5	;@0D90C
	call	LOCAL_START_OFFSET	;@0D90E
	sub	ax, word ptr ds:[FRAME_OFFSET]	;@0D911
	sbb	dx, word ptr ds:[FRAME_OFFSET+2]	;@0D915
	mov	word ptr ds:[PROC_LOCAL_SIZE], ax	;@0D919
	mov	word ptr ds:[PROC_LOCAL_SIZE+2], dx	;@0D91C
@@5:	call	NEXT_TOKEN	;@0D920
	jne	@@6	;@0D923
	cmp	ax, word ptr ds:[KW_EQUALS]	; "="	;@0D925
	jne	@@6	;@0D929
	add	si, 2	;@0D92B
	call	NEXT_TOKEN	;@0D92E
	jne	@@7	;@0D931
	mov	ax, dx	;@0D933
	call	NOT_A_NAME	;@0D935
	je	@@7	;@0D938
	add	si, 2	;@0D93A
	mov	cx, ax	;@0D93D
	call	LOCAL_START_OFFSET	;@0D93F
	sub	ax, word ptr ds:[FRAME_OFFSET]	;@0D942
	sbb	dx, word ptr ds:[FRAME_OFFSET+2]	;@0D946
	call	NUMBER_EQUALS_VALUE	;@0D94A
@@6:	jmp	END_OF_STATEMENT	;@0D94D
@@7:	mov	cx, 5Ah	;@0D950
	call	ERROR_REPORT	;@0D953
	jmp	END_OF_STATEMENT	;@0D956
; LOCAL_ITEM, LOCAL_ITEM_2, LOCAL_ITEM_3: DIR_LOCAL's routines for each name (through PARSE_LIST),
; chosen by the procedure's language, not by the item: with PROC_LANGUAGE_FLAGS bit 20h (the
; language that pushes arguments in order and pops them itself, as in INS_CALL) LOCAL_ITEM first
; moves the frame offset down by every item's size without defining anything, then LOCAL_ITEM_2
; defines each name from there counting up (FRAME_ITEM_UP); otherwise LOCAL_ITEM_3 defines each
; below the last (FRAME_ITEM_DOWN). An item whose type is a forward reference ([ITEM_TYPE_SYMBOL]
; set) is "Illegal forward reference" (ERROR_FORWARD_REF_2) in LOCAL_ITEM and LOCAL_ITEM_3, and
; passed over in LOCAL_ITEM_2.
LOCAL_ITEM:	call	ITEM_SIZE	;@0D959
	jne	DIR_LOCAL_RET	;@0D95C
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0	;@0D95E
	jne	DIR_LOCAL_RET_TO_ERROR_FORWARD_REF_2	;@0D963
	sub	word ptr ds:[FRAME_OFFSET], bx	;@0D965
	sbb	word ptr ds:[FRAME_OFFSET+2], cx	;@0D969
; RETURN_ZERO, RETURN_ZERO_2: return with the zero flag set.
RETURN_ZERO:	xor	al, al	;@0D96D
; DIR_LOCAL_RET: return: a jump island placed after DIR_LOCAL.
DIR_LOCAL_RET:	ret	;@0D96F
; DIR_LOCAL_RET_TO_ERROR_FORWARD_REF_2: go on at ERROR_FORWARD_REF_2: a jump island placed after DIR_LOCAL_RET.
DIR_LOCAL_RET_TO_ERROR_FORWARD_REF_2:	jmp	ERROR_FORWARD_REF_2	;@0D970
LOCAL_ITEM_2:	call	ITEM_SIZE	;@0D973
	jne	DIR_LOCAL_RET	;@0D976
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0	;@0D978
	jne	RETURN_ZERO	;@0D97D
	jmp	FRAME_ITEM_UP	;@0D97F
LOCAL_ITEM_3:	call	ITEM_SIZE	;@0D982
	jne	DIR_LOCAL_RET	;@0D985
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0	;@0D987
	jne	DIR_LOCAL_RET_TO_ERROR_FORWARD_REF_2	;@0D98C
	jmp	FRAME_ITEM_DOWN	;@0D98E
; LOCAL_START_OFFSET: DX:AX = where LOCAL's frame items start below BP: 0, or -2 when the MODEL's
; default prolog type (MODEL_PROLOG_TYPE) is 1, WINDOWS (whose prolog saves DS below BP;
; inferred). It tests the MODEL default, not the procedure's own prolog type.
LOCAL_START_OFFSET:	xor	ax, ax	;@0D991
	mov	dx, ax	;@0D993
	cmp	byte ptr ds:[MODEL_PROLOG_TYPE], 1	;@0D995
	jne	@@1	;@0D99A
	mov	ax, 0FFFEh	;@0D99C
	cwd	;@0D99F
@@1:	ret	;@0D9A0
; DIR_ARG: the ARG directive.
DIR_ARG:	call	DIRECTIVE_START	;@0D9A1
	jne	DIR_ARG_SKIP	;@0D9A4
; ARG_LIST: the arguments of ARG and of a PROC line (from USES_LIST_TO_ARG_LIST): the first
; argument's frame offset (ARG_FRAME_START) is 2 for the saved BP plus the return address (2, or 4
; in a USE32 segment, doubled with RADIX_AND_STACK_FLAGS bit 10h, a far procedure; inferred);
; while the procedure's prolog is pending (PROC_LANGUAGE_FLAGS bit 80h) the items go above the
; arguments already declared (PROC_ARG_SIZE). Then RETURNS (PARSE_RETURNS) or the items: with
; PROC_LANGUAGE_FLAGS bit 20h all sizes added first (ARG_ITEM_SKIP), then each name defined from
; the top down (ARG_ITEM_DOWN); otherwise each upward (ARG_ITEMS, ARG_ITEM); then ARG_TOTALS.
ARG_LIST:	call	NOTE_FRAME_NEEDED	;@0D9A6
	mov	dx, 2	;@0D9A9
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0D9AC
	and	ax, ax	;@0D9AF
	je	@@1	;@0D9B1
	call	SEGMENT_USE32_FLAG	;@0D9B3
	mov	ax, 4	;@0D9B6
	jne	@@2	;@0D9B9
@@1:	mov	ax, 2	;@0D9BB
@@2:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@0D9BE
	je	@@3	;@0D9C3
	shl	ax, 1	;@0D9C5
@@3:	add	ax, dx	;@0D9C7
	mov	word ptr ds:[ARG_FRAME_START], ax	;@0D9C9
	mov	word ptr ds:[FRAME_OFFSET], ax	;@0D9CC
	mov	word ptr ds:[FRAME_OFFSET+2], 0	;@0D9CF
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 80h	;@0D9D5
	je	@@4	;@0D9DA
	mov	ax, word ptr ds:[PROC_ARG_SIZE]	;@0D9DC
	mov	cx, word ptr ds:[PROC_ARG_SIZE+2]	;@0D9DF
	mov	bx, ax	;@0D9E3
	or	bx, cx	;@0D9E5
	je	@@4	;@0D9E7
	add	word ptr ds:[FRAME_OFFSET], ax	;@0D9E9
	adc	word ptr ds:[FRAME_OFFSET+2], cx	;@0D9ED
@@4:	call	NEXT_TOKEN	;@0D9F1
	jne	@@5	;@0D9F4
	cmp	ax, word ptr ds:[SYM_RETURNS]	; "RETURNS"	;@0D9F6
	je	PARSE_RETURNS	;@0D9FA
@@5:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 20h	;@0D9FC
	je	ARG_ITEMS	;@0DA01
	push	si	;@0DA03
	mov	bx, offset ARG_ITEM_SKIP	;@0DA04
	call	PARSE_LIST	;@0DA07
	pop	si	;@0DA0A
	push	word ptr ds:[FRAME_OFFSET]	;@0DA0B
	push	word ptr ds:[FRAME_OFFSET+2]	;@0DA0F
	mov	bx, offset ARG_ITEM_DOWN	;@0DA13
	call	PARSE_LIST	;@0DA16
	pop	word ptr ds:[FRAME_OFFSET+2]	;@0DA19
	pop	word ptr ds:[FRAME_OFFSET]	;@0DA1D
	jmp	short ARG_TOTALS	;@0DA21
; DIR_ARG_SKIP: skip the rest of the line: a jump island placed after DIR_ARG.
DIR_ARG_SKIP:	jmp	SKIP_REST_OF_LINE	;@0DA23
; ARG_ITEMS: ARG's list, each item through ARG_ITEM.
ARG_ITEMS:	mov	bx, offset ARG_ITEM	;@0DA26
	call	PARSE_LIST	;@0DA29
; ARG_TOTALS: after ARG's or PROC's arguments: while the procedure's prolog is pending
; (PROC_LANGUAGE_FLAGS bit 80h) PROC_ARG_SIZE := the frame offset minus ARG_FRAME_START, the
; arguments' total size (for RET n); then an optional "= name" defines name as that size
; (NUMBER_EQUALS_VALUE; no name is "Missing argument size variable", ERROR_ARG_SIZE); then RETURNS
; (PARSE_RETURNS).
ARG_TOTALS:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 80h	;@0DA2C
	je	@@1	;@0DA31
	mov	ax, word ptr ds:[FRAME_OFFSET]	;@0DA33
	mov	dx, word ptr ds:[FRAME_OFFSET+2]	;@0DA36
	sub	ax, word ptr ds:[ARG_FRAME_START]	;@0DA3A
	sbb	dx, 0	;@0DA3E
	mov	word ptr ds:[PROC_ARG_SIZE], ax	;@0DA41
	mov	word ptr ds:[PROC_ARG_SIZE+2], dx	;@0DA44
@@1:	call	NEXT_TOKEN	;@0DA48
	jne	END_STATEMENT_JUMP_2	;@0DA4B
	cmp	ax, word ptr ds:[KW_EQUALS]	; "="	;@0DA4D
	jne	PARSE_RETURNS	;@0DA51
	add	si, 2	;@0DA53
	call	NEXT_TOKEN	;@0DA56
	jne	ERROR_ARG_SIZE	;@0DA59
	mov	ax, dx	;@0DA5B
	call	NOT_A_NAME	;@0DA5D
	je	ERROR_ARG_SIZE	;@0DA60
	add	si, 2	;@0DA62
	mov	cx, ax	;@0DA65
	mov	ax, word ptr ds:[FRAME_OFFSET]	;@0DA67
	mov	dx, word ptr ds:[FRAME_OFFSET+2]	;@0DA6A
	sub	ax, word ptr ds:[ARG_FRAME_START]	;@0DA6E
	sbb	dx, 0	;@0DA72
	call	NUMBER_EQUALS_VALUE	;@0DA75
; PARSE_RETURNS: ARG's RETURNS part: the arguments that stay on the stack.
PARSE_RETURNS:	call	NEXT_TOKEN	;@0DA78
	jne	END_STATEMENT_JUMP_2	;@0DA7B
	cmp	ax, word ptr ds:[SYM_RETURNS]	; "RETURNS"	;@0DA7D
	jne	END_STATEMENT_JUMP_2	;@0DA81
	add	si, 2	;@0DA83
	mov	bx, offset ARG_ITEM	;@0DA86
	call	PARSE_LIST	;@0DA89
; END_STATEMENT_JUMP_2: a jump island on to END_OF_STATEMENT.
END_STATEMENT_JUMP_2:	jmp	END_OF_STATEMENT	;@0DA8C
; ERROR_ARG_SIZE: "Missing argument size variable".
ERROR_ARG_SIZE:	mov	cx, 5Ah	;@0DA8F
	call	ERROR_REPORT	;@0DA92
	jmp	END_OF_STATEMENT	;@0DA95
; ARG_ITEM_SKIP: an ARG item only skipped: the frame offset moved up by its size (a typed one is a
; forward reference).
ARG_ITEM_SKIP:	call	ITEM_SIZE	;@0DA98
	jne	ERROR_ARG_SIZE_RET	;@0DA9B
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0	;@0DA9D
	jne	ERROR_ARG_SIZE_RET_TO_ERROR_FORWARD_REF_2	;@0DAA2
	add	word ptr ds:[FRAME_OFFSET], bx	;@0DAA4
	adc	word ptr ds:[FRAME_OFFSET+2], cx	;@0DAA8
	xor	al, al	;@0DAAC
	ret	;@0DAAE
; ARG_ITEM_DOWN: an ARG item defined below the frame offset (FRAME_ITEM_DOWN); one with a type
; symbol is passed over.
ARG_ITEM_DOWN:	call	ITEM_SIZE	;@0DAAF
	jne	ERROR_ARG_SIZE_RET	;@0DAB2
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0	;@0DAB4
	jne	RETURN_ZERO_2	;@0DAB9
; FRAME_ITEM_DOWN, FRAME_ITEM_UP: a frame item defined below the offset (which moves down first),
; or at it (which then moves up).
FRAME_ITEM_DOWN:	sub	word ptr ds:[FRAME_OFFSET], bx	;@0DABB
	sbb	word ptr ds:[FRAME_OFFSET+2], cx	;@0DABF
	call	DEFINE_FRAME_ITEM	;@0DAC3
	xor	al, al	;@0DAC6
	ret	;@0DAC8
; ARG_ITEM, ARG_ITEM_DOWN, ARG_ITEM_SKIP: ARG's (and RETURNS') routines for each name: defined at
; the frame offset, which moves up (or down) by its size; or only the offset moved.
ARG_ITEM:	call	ITEM_SIZE	;@0DAC9
	jne	ERROR_ARG_SIZE_RET	;@0DACC
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0	;@0DACE
	jne	ERROR_ARG_SIZE_RET_TO_ERROR_FORWARD_REF_2	;@0DAD3
FRAME_ITEM_UP:	push	bx	;@0DAD5
	push	cx	;@0DAD6
	call	DEFINE_FRAME_ITEM	;@0DAD7
	pop	cx	;@0DADA
	pop	bx	;@0DADB
	add	word ptr ds:[FRAME_OFFSET], bx	;@0DADC
	adc	word ptr ds:[FRAME_OFFSET+2], cx	;@0DAE0
; RETURN_ZERO_2: return with the zero flag set.
RETURN_ZERO_2:	xor	al, al	;@0DAE4
; ERROR_ARG_SIZE_RET: return: a jump island placed after ERROR_ARG_SIZE.
ERROR_ARG_SIZE_RET:	ret	;@0DAE6
; ERROR_ARG_SIZE_RET_TO_ERROR_FORWARD_REF_2: go on at ERROR_FORWARD_REF_2: a jump island placed after ERROR_ARG_SIZE_RET.
ERROR_ARG_SIZE_RET_TO_ERROR_FORWARD_REF_2:	jmp	ERROR_FORWARD_REF_2	;@0DAE7
; DIR_USES: the USES directive.
DIR_USES:	call	DIRECTIVE_START	;@0DAEA
	jne	@@3	;@0DAED
	call	NOTE_FRAME_NEEDED	;@0DAEF
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 10h	;@0DAF2
	jne	@@1	;@0DAF7
	mov	cx, 8085h	;@0DAF9
	call	ERROR_REPORT	;@0DAFC
@@1:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 80h	;@0DAFF
	jne	@@2	;@0DB04
	mov	byte ptr ds:[USES_COUNT], 0	;@0DB06
@@2:	mov	bx, offset USES_REGISTER	;@0DB0B
	call	PARSE_LIST	;@0DB0E
	jmp	END_OF_STATEMENT	;@0DB11
@@3:	jmp	SKIP_REST_OF_LINE	;@0DB14
; USES_REGISTER: one register of a USES list (eight at most).
USES_REGISTER:	call	NEXT_TOKEN	;@0DB17
	jne	@@3	;@0DB1A
	call	NOT_A_NAME	;@0DB1C
	je	@@2	;@0DB1F
	add	si, 2	;@0DB21
	mov	ax, dx	;@0DB24
	mov	bl, byte ptr ds:[USES_COUNT]	;@0DB26
	cmp	bl, 8	;@0DB2A
	je	@@1	;@0DB2D
	inc	byte ptr ds:[USES_COUNT]	;@0DB2F
	xor	bh, bh	;@0DB33
	shl	bx, 1	;@0DB35
	mov	word ptr [bx+USES_REGISTERS], ax	;@0DB37
	xor	al, al	;@0DB3B
	ret	;@0DB3D
@@1:	mov	cx, 82h	;@0DB3E
	call	ERROR_REPORT	;@0DB41
	xor	al, al	;@0DB44
	ret	;@0DB46
@@2:	xor	al, al	;@0DB47
	dec	al	;@0DB49
@@3:	ret	;@0DB4B
; DIR_EXTRN: the EXTRN directive.
DIR_EXTRN:	call	DIRECTIVE_START	;@0DB4C
	jne	@@1	;@0DB4F
	call	RESTART_STATEMENT	;@0DB51
	mov	bx, offset EXTRN_PARSE_ITEM	;@0DB54
	call	PARSE_LIST	;@0DB57
	jmp	END_OF_STATEMENT	;@0DB5A
@@1:	jmp	SKIP_REST_OF_LINE	;@0DB5D
; EXTRN_PARSE_ITEM: one EXTRN item parsed (language, name, type), then EXTRN_ITEM.
EXTRN_PARSE_ITEM:	call	NAME_TYPE_LANG	;@0DB60
	jne	DIR_EXTRN_RET	;@0DB63
; EXTRN_ITEM: one name of an EXTRN list (after EXTRN_PARSE_ITEM), or a GLOBAL name not defined in
; this module (GLOBAL_ITEM): made an external of its type ([ITEM_TYPE_CODE], [ITEM_TYPE_STRUC]): a
; type without bit 20h through EXTRN_DEFINE (CHECK_EXTERN_NAME, DEFINE_EXTERN_SYMBOL); with bit
; 20h an external label (CHECK_LABEL_NAME, DEFINE_EXTRN_LABEL) given its type's size and count
; ([ITEM_COUNT], SET_SYMBOL_SIZE_LENGTH). Nothing is done when the type is a forward reference
; ([ITEM_TYPE_SYMBOL] set). Zero flag set on return.
EXTRN_ITEM:	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0	;@0DB65
	jne	@@1	;@0DB6A
	mov	es, word ptr ds:[ITEM_NAME_SYMBOL]	;@0DB6C
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]	;@0DB70
	mov	di, word ptr ds:[ITEM_TYPE_STRUC]	;@0DB74
	test	bl, 20h	;@0DB78
	jne	@@2	;@0DB7B
; EXTRN_DEFINE: define the EXTRN symbol unless CHECK_EXTERN_NAME refuses it (inferred).
EXTRN_DEFINE	label	near
	call	CHECK_EXTERN_NAME	;@0DB7D
	jne	@@1	;@0DB80
	call	XREF_DEF_IF_LISTING	;@0DB82
	call	DEFINE_EXTERN_SYMBOL	;@0DB85
@@1:	xor	al, al	;@0DB88
	ret	;@0DB8A
@@2:	mov	ax, di	;@0DB8B
	or	bl, 10h	;@0DB8D
	call	CHECK_LABEL_NAME	;@0DB90
	jne	@@1	;@0DB93
	call	XREF_DEF_IF_LISTING	;@0DB95
	call	DEFINE_EXTRN_LABEL	;@0DB98
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]	;@0DB9B
	mov	cx, word ptr ds:[ITEM_TYPE_STRUC]	;@0DB9F
	call	TYPE_SIZE	;@0DBA3
	mov	cx, word ptr ds:[ITEM_COUNT]	;@0DBA6
	mov	di, word ptr ds:[ITEM_COUNT+2]	;@0DBAA
	call	SET_SYMBOL_SIZE_LENGTH	;@0DBAE
	xor	al, al	;@0DBB1
; DIR_EXTRN_RET: return: a jump island placed after DIR_EXTRN.
DIR_EXTRN_RET:	ret	;@0DBB3
; DIR_COMM: the COMM directive.
DIR_COMM:	call	DIRECTIVE_START	;@0DBB4
	jne	@@1	;@0DBB7
	call	RESTART_STATEMENT	;@0DBB9
	mov	bx, offset COMM_ITEM	;@0DBBC
	call	PARSE_LIST	;@0DBBF
	jmp	END_OF_STATEMENT	;@0DBC2
@@1:	jmp	SKIP_REST_OF_LINE	;@0DBC5
; COMM_ITEM: DIR_COMM's PARSE_LIST item routine.
COMM_ITEM	equ	$	; equ $, not a label, to keep the @@ scope
	push	word ptr ds:[MODE_FLAGS]	;@0DBC8
	or	word ptr ds:[MODE_FLAGS], 8	;@0DBCC
	call	COMM_ITEM_TYPE	;@0DBD1
	pop	word ptr ds:[MODE_FLAGS]	;@0DBD4
	jne	@@4	;@0DBD8
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0	;@0DBDA
	jne	@@3	;@0DBDF
	mov	cx, word ptr ds:[ITEM_NAME_SYMBOL]	;@0DBE1
	jcxz	@@3	;@0DBE5
	mov	es, cx	;@0DBE7
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]	;@0DBE9
	mov	di, word ptr ds:[ITEM_TYPE_STRUC]	;@0DBED
	test	bl, 20h	;@0DBF1
	jne	@@2	;@0DBF4
	jmp	short EXTRN_DEFINE	;@0DBF6
@@2:	mov	ax, di	;@0DBF8
	or	bl, 10h	;@0DBFA
	call	CHECK_LABEL_NAME	;@0DBFD
	jne	@@3	;@0DC00
	call	XREF_DEF_IF_LISTING	;@0DC02
	push	si	;@0DC05
	push	ax	;@0DC06
	push	bx	;@0DC07
	mov	cx, ax	;@0DC08
	call	TYPE_SIZE	;@0DC0A
	mov	cx, word ptr ds:[ITEM_BRACKET_COUNT]	;@0DC0D
	mov	di, word ptr ds:[ITEM_BRACKET_COUNT+2]	;@0DC11
	call	MUL_CHECKED	;@0DC15
	mov	dx, word ptr [bx]	;@0DC18
	mov	si, word ptr [bx+2]	;@0DC1A
	pop	bx	;@0DC1D
	pop	ax	;@0DC1E
	mov	cx, word ptr ds:[ITEM_COUNT]	;@0DC1F
	mov	di, word ptr ds:[ITEM_COUNT+2]	;@0DC23
	mov	bh, byte ptr ds:[COMM_DISTANCE]	;@0DC27
	call	DEFINE_COMM_SYMBOL	;@0DC2B
	pop	si	;@0DC2E
@@3:	xor	al, al	;@0DC2F
@@4:	ret	;@0DC31
; DIR_GLOBAL: the GLOBAL directive.
DIR_GLOBAL:	call	DIRECTIVE_START	;@0DC32
	jne	@@1	;@0DC35
	call	RESTART_STATEMENT	;@0DC37
	mov	bx, offset GLOBAL_ITEM	;@0DC3A
	call	PARSE_LIST	;@0DC3D
	jmp	END_OF_STATEMENT	;@0DC40
@@1:	jmp	SKIP_REST_OF_LINE	;@0DC43
; GLOBAL_ITEM: one name of a GLOBAL list (only GLOBAL; PUBLIC uses PUBLIC_ITEM), its language and
; type parsed (NAME_TYPE_LANG). A name not yet defined: while PASS_FLAGS bits 0Bh are clear (the
; first pass) declared GLOBAL with its type (MAKE_GLOBAL, unless the type is a forward reference)
; and the line marked as having a forward reference; in a later pass made an external (EXTRN_ITEM)
; if it was used in this module (GLOBAL_WAS_USED: UNDEF_FLAGS bit 80h, set when its type or
; length was asked for, GLOBAL_TYPE and SYMBOL_LENGTH), else left alone. A defined name is made
; public (MARK_PUBLIC): an external label (kind with bits 20h and 10h) goes to EXTRN_ITEM instead;
; a text macro (kind 1) is "Can't make variable public"; an external (9) is left alone; a label
; whose kind (type code), structure or count (SYMBOL_LENGTH) differs from the GLOBAL's, or an
; equate (8, 0Ch) given a type, gets the warning "Global type doesn't match symbol type" (when
; WARNING_FLAGS bit 20h).
GLOBAL_ITEM:	call	NAME_TYPE_LANG	;@0DC46
	jne	@@2	;@0DC49
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]	;@0DC4B
	call	SYMBOL_KIND	;@0DC4E
	mov	bh, al	;@0DC51
	and	bh, 3Fh	;@0DC53
	cmp	bh, 0	;@0DC56
	jne	@@5	;@0DC59
	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@0DC5B
	jne	@@3	;@0DC60
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0	;@0DC62
	jne	@@1	;@0DC67
	mov	es, word ptr ds:[ITEM_NAME_SYMBOL]	;@0DC69
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]	;@0DC6D
	mov	ax, word ptr ds:[ITEM_TYPE_STRUC]	;@0DC71
	call	MAKE_GLOBAL	;@0DC74
@@1:	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0DC77
	xor	al, al	;@0DC7C
@@2:	ret	;@0DC7E
@@3:	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]	;@0DC7F
	call	GLOBAL_WAS_USED	;@0DC82
	je	@@10	;@0DC85
@@4:	jmp	EXTRN_ITEM	;@0DC87
@@5:	test	bh, 20h	;@0DC8A
	je	@@6	;@0DC8D
	test	bh, 10h	;@0DC8F
	jne	@@4	;@0DC92
	and	bh, bh	;@0DC94
	je	@@9	;@0DC96
	cmp	bh, byte ptr ds:[ITEM_TYPE_CODE]	;@0DC98
	jne	@@8	;@0DC9C
	cmp	di, word ptr ds:[ITEM_TYPE_STRUC]	;@0DC9E
	jne	@@8	;@0DCA2
	mov	es, word ptr ds:[ITEM_NAME_SYMBOL]	;@0DCA4
	call	SYMBOL_LENGTH	;@0DCA8
	cmp	ax, word ptr ds:[ITEM_COUNT]	;@0DCAB
	jne	@@8	;@0DCAF
	cmp	dx, word ptr ds:[ITEM_COUNT+2]	;@0DCB1
	jne	@@8	;@0DCB5
	jmp	short @@9	;@0DCB7
@@6:	and	bh, 1Fh	;@0DCB9
	cmp	bh, 1	;@0DCBC
	je	@@11	;@0DCBF
	cmp	bh, 9	;@0DCC1
	je	@@10	;@0DCC4
	cmp	bh, 8	;@0DCC6
	je	@@7	;@0DCC9
	cmp	bh, 0Ch	;@0DCCB
	jne	@@9	;@0DCCE
@@7:	cmp	byte ptr ds:[ITEM_TYPE_CODE], 0	;@0DCD0
	je	@@9	;@0DCD5
@@8:	test	word ptr ds:[WARNING_FLAGS], 20h	;@0DCD7
	je	@@9	;@0DCDD
	mov	di, word ptr ds:[ITEM_NAME_SYMBOL]	;@0DCDF
	mov	cx, 908Ah	;@0DCE3
	call	ERROR_REPORT	;@0DCE6
@@9:	mov	es, word ptr ds:[ITEM_NAME_SYMBOL]	;@0DCE9
	call	MARK_PUBLIC	;@0DCED
@@10:	xor	al, al	;@0DCF0
	ret	;@0DCF2
@@11:	mov	di, word ptr ds:[ITEM_NAME_SYMBOL]	;@0DCF3
	mov	cx, 1013h	;@0DCF7
	call	ERROR_REPORT	;@0DCFA
	xor	al, al	;@0DCFD
	ret	;@0DCFF
; DIR_PUBLIC: the PUBLIC directive.
DIR_PUBLIC:	call	DIRECTIVE_START	;@0DD00
	jne	@@1	;@0DD03
	call	RESTART_STATEMENT	;@0DD05
	mov	bx, offset PUBLIC_ITEM	;@0DD08
	call	PARSE_LIST	;@0DD0B
	jmp	END_OF_STATEMENT	;@0DD0E
@@1:	jmp	SKIP_REST_OF_LINE	;@0DD11
; PUBLIC_ITEM, PUBLICDLL_ITEM: one name of a PUBLIC or PUBLICDLL list (its language first,
; PARSE_LANG_MODIFIERS), made public through MAKE_PUBLIC or MAKE_PUBLICDLL (AX its token, DX its
; symbol).
PUBLIC_ITEM:	call	PARSE_LANG_MODIFIERS	;@0DD14
	jne	@@1	;@0DD17
	mov	ax, word ptr ds:[ITEM_NAME_TOKEN]	;@0DD19
	mov	dx, word ptr ds:[ITEM_NAME_SYMBOL]	;@0DD1C
	call	MAKE_PUBLIC	;@0DD20
	xor	al, al	;@0DD23
@@1:	ret	;@0DD25
; DIR_PUBLICDLL: the PUBLICDLL directive.
DIR_PUBLICDLL:	call	DIRECTIVE_START	;@0DD26
	jne	@@1	;@0DD29
	call	RESTART_STATEMENT	;@0DD2B
	mov	bx, offset PUBLICDLL_ITEM	;@0DD2E
	call	PARSE_LIST	;@0DD31
	jmp	END_OF_STATEMENT	;@0DD34
@@1:	jmp	SKIP_REST_OF_LINE	;@0DD37
PUBLICDLL_ITEM:	call	PARSE_LANG_MODIFIERS	;@0DD3A
	jne	@@1	;@0DD3D
	mov	ax, word ptr ds:[ITEM_NAME_TOKEN]	;@0DD3F
	mov	dx, word ptr ds:[ITEM_NAME_SYMBOL]	;@0DD42
	call	MAKE_PUBLICDLL	;@0DD46
	xor	al, al	;@0DD49
@@1:	ret	;@0DD4B
; DIR_ASSUME: the ASSUME directive.
DIR_ASSUME:	call	DIRECTIVE_START	;@0DD4C
	jne	@@1	;@0DD4F
	mov	bx, offset ASSUME_ITEM	;@0DD51
	call	PARSE_LIST	;@0DD54
	jmp	END_OF_STATEMENT	;@0DD57
@@1:	jmp	SKIP_REST_OF_LINE	;@0DD5A
; ASSUME_ITEM: one item of an ASSUME: a segment register, a colon, and a segment, group or
; NOTHING.
ASSUME_ITEM:	call	NEXT_TOKEN	;@0DD5D
	jne	@@7	;@0DD60
	cmp	ax, word ptr ds:[KW_NOTHING]	; "NOTHING"	;@0DD62
	je	@@1	;@0DD66
	call	NOT_A_NAME	;@0DD68
	jne	@@2	;@0DD6B
	xor	al, al	;@0DD6D
	dec	al	;@0DD6F
	ret	;@0DD71
@@1:	call	ASSUME_NOTHING_ALL	;@0DD72
	add	si, 2	;@0DD75
	xor	al, al	;@0DD78
	ret	;@0DD7A
@@2:	add	si, 2	;@0DD7B
	push	ax	;@0DD7E
	call	NEXT_TOKEN	;@0DD7F
	pop	bx	;@0DD82
	jne	@@7	;@0DD83
	cmp	ax, word ptr ds:[KW_COLON]	; ":"	;@0DD85
	mov	ax, bx	;@0DD89
	je	@@3	;@0DD8B
	mov	cx, 0Bh	;@0DD8D
	call	ERROR_REPORT	;@0DD90
	jmp	short @@4	;@0DD93
@@3:	add	si, 2	;@0DD95
@@4:	push	ax	;@0DD98
	call	PARSE_OPERAND	;@0DD99
	pop	ax	;@0DD9C
	je	@@5	;@0DD9D
	mov	cx, 2	;@0DD9F
	call	ERROR_REPORT	;@0DDA2
	push	ax	;@0DDA5
	call	NEW_OPERAND	;@0DDA6
	pop	ax	;@0DDA9
@@5:	call	IS_REGISTER_SYMBOL	;@0DDAA
	je	@@6	;@0DDAD
	mov	cx, 63h	;@0DDAF
	call	ERROR_REPORT	;@0DDB2
	xor	al, al	;@0DDB5
	ret	;@0DDB7
@@6:	mov	cx, ax	;@0DDB8
	jmp	ASSUME_ITEM_VALUE	;@0DDBA
@@7:	ret	;@0DDBD
; DIR_PURGE: the PURGE directive.
DIR_PURGE:	call	DIRECTIVE_START	;@0DDBE
	jne	@@4	;@0DDC1
@@1:	call	@@5	;@0DDC3
	je	@@2	;@0DDC6
	mov	cx, 10h	;@0DDC8
	call	ERROR_REPORT	;@0DDCB
@@2:	call	NEXT_TOKEN	;@0DDCE
	jne	@@3	;@0DDD1
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0DDD3
	jne	@@3	;@0DDD7
	add	si, 2	;@0DDD9
	jmp	@@1	;@0DDDC
@@3:	jmp	END_OF_STATEMENT	;@0DDDE
@@4:	jmp	SKIP_REST_OF_LINE	;@0DDE1
@@5:	call	NEXT_TOKEN_RAW	;@0DDE4
	jne	@@8	;@0DDE7
	call	NOT_A_NAME	;@0DDE9
	je	@@7	;@0DDEC
	add	si, 2	;@0DDEE
	mov	es, ax	;@0DDF1
	push	es	;@0DDF3
	call	IS_MACRO_WITH_BODY	;@0DDF4
	pop	es	;@0DDF7
	jne	@@6	;@0DDF8
	call	CHECK_MACRO_NAME	;@0DDFA
	jne	@@6	;@0DDFD
	call	DEFINE_MACRO_SYMBOL	;@0DDFF
@@6:	xor	al, al	;@0DE02
	ret	;@0DE04
@@7:	xor	al, al	;@0DE05
	dec	al	;@0DE07
@@8:	ret	;@0DE09
; DIR_PCT: the % directive.
DIR_PCT:	call	RESTART_STATEMENT	;@0DE0A
	call	NEW_REPEAT_BLOCK	;@0DE0D
	call	TOKEN_POSITION	;@0DE10
	push	cx	;@0DE13
	call	NEXT_TOKEN_RAW_8	;@0DE14
	pop	si	;@0DE17
	push	es	;@0DE18
	call	MACRO_STORE_LINE	;@0DE19
	pop	es	;@0DE1C
	mov	ax, word ptr ds:[SYM_MACRO]	; "MACRO"	;@0DE1D
	push	es	;@0DE20
	call	EXPAND_PCT_LINE	;@0DE21
	pop	es	;@0DE24
	jmp	FREE_PARAGRAPH	;@0DE25
; DIR_REPT: the REPT directive.
DIR_REPT:	call	DIRECTIVE_START	;@0DE28
	jne	@@3	;@0DE2B
	call	PARSE_OPERAND	;@0DE2D
	je	@@2	;@0DE30
	test	word ptr ds:[MODE_FLAGS], 2000h	;@0DE32
	jne	@@1	;@0DE38
	mov	cx, 2	;@0DE3A
	call	ERROR_REPORT	;@0DE3D
@@1:	call	NEW_OPERAND	;@0DE40
@@2:	call	OPERAND_VALUE	;@0DE43
	mov	word ptr ds:[REPT_COUNT], ax	;@0DE46
	mov	word ptr ds:[REPT_COUNT+2], cx	;@0DE49
	call	END_OF_STATEMENT	;@0DE4D
	call	NEW_REPEAT_BLOCK	;@0DE50
	mov	word ptr ds:[MACRO_BLOCK], es	;@0DE53
	call	MACRO_BODY_START	;@0DE57
	mov	bx, word ptr ds:[REPT_COUNT]	;@0DE5A
	mov	dx, word ptr ds:[REPT_COUNT+2]	;@0DE5E
	mov	ax, word ptr ds:[SYM_REPT]	; "REPT"	;@0DE62
	mov	es, word ptr ds:[MACRO_BLOCK]	;@0DE65
	call	EXPAND_REPT	;@0DE69
	mov	es, word ptr ds:[MACRO_BLOCK]	;@0DE6C
	jmp	FREE_PARAGRAPH	;@0DE70
@@3:	jmp	SKIP_MACRO_BODY	;@0DE73
; DIR_IRP: the IRP directive.
DIR_IRP:	call	DIRECTIVE_START	;@0DE76
	jne	@@4	;@0DE79
	call	NEW_REPEAT_BLOCK	;@0DE7B
	mov	word ptr ds:[MACRO_BLOCK], es	;@0DE7E
	call	NEXT_TOKEN_RAW	;@0DE82
	jne	@@3	;@0DE85
	mov	ax, dx	;@0DE87
	call	NOT_A_NAME	;@0DE89
	je	@@3	;@0DE8C
	mov	es, word ptr ds:[MACRO_BLOCK]	;@0DE8E
	call	ADD_MACRO_ARG	;@0DE92
	add	si, 2	;@0DE95
	call	NEXT_TOKEN	;@0DE98
	jne	@@2	;@0DE9B
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0DE9D
	jne	@@2	;@0DEA1
	add	si, 2	;@0DEA3
	call	PARSE_IRP	;@0DEA6
	call	MACRO_BODY_START	;@0DEA9
	mov	es, word ptr ds:[MACRO_BLOCK]	;@0DEAC
	mov	ax, word ptr ds:[SYM_IRP]	; "IRP"	;@0DEB0
	call	EXPAND_IRP	;@0DEB3
@@1:	mov	es, word ptr ds:[MACRO_BLOCK]	;@0DEB6
	jmp	FREE_PARAGRAPH	;@0DEBA
@@2:	mov	cx, 48h	;@0DEBD
	call	ERROR_REPORT	;@0DEC0
	jmp	@@1	;@0DEC3
@@3:	mov	cx, 47h	;@0DEC5
	call	ERROR_REPORT	;@0DEC8
	jmp	@@1	;@0DECB
@@4:	jmp	SKIP_MACRO_BODY	;@0DECD
; DIR_IRPC: the IRPC directive.
DIR_IRPC:	call	DIRECTIVE_START	;@0DED0
	jne	@@4	;@0DED3
	call	NEW_REPEAT_BLOCK	;@0DED5
	mov	word ptr ds:[MACRO_BLOCK], es	;@0DED8
	call	NEXT_TOKEN_RAW	;@0DEDC
	jne	@@3	;@0DEDF
	mov	ax, dx	;@0DEE1
	call	NOT_A_NAME	;@0DEE3
	je	@@3	;@0DEE6
	mov	es, word ptr ds:[MACRO_BLOCK]	;@0DEE8
	call	ADD_MACRO_ARG	;@0DEEC
	add	si, 2	;@0DEEF
	call	NEXT_TOKEN	;@0DEF2
	jne	@@2	;@0DEF5
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0DEF7
	jne	@@2	;@0DEFB
	add	si, 2	;@0DEFD
	call	PARSE_IRPC	;@0DF00
	call	MACRO_BODY_START	;@0DF03
	mov	es, word ptr ds:[MACRO_BLOCK]	;@0DF06
	mov	ax, word ptr ds:[SYM_IRPC]	; "IRPC"	;@0DF0A
	call	EXPAND_IRPC	;@0DF0D
@@1:	mov	es, word ptr ds:[MACRO_BLOCK]	;@0DF10
	jmp	FREE_PARAGRAPH	;@0DF14
@@2:	mov	cx, 48h	;@0DF17
	call	ERROR_REPORT	;@0DF1A
	jmp	@@1	;@0DF1D
@@3:	mov	cx, 47h	;@0DF1F
	call	ERROR_REPORT	;@0DF22
	jmp	@@1	;@0DF25
@@4:	jmp	SKIP_MACRO_BODY	;@0DF27
; NAMED_MACRO: name MACRO (MASM's order), into DEFINE_MACRO.
NAMED_MACRO:	call	DIRECTIVE_START	;@0DF2A
	jne	ERROR_MACRO_ID_TO_SKIP_MACRO_BODY	;@0DF2D
	call	NAME_SYMBOL	;@0DF2F
	sub	si, 2	;@0DF32
	mov	ax, dx	;@0DF35
	jmp	short DEFINE_MACRO	;@0DF37
; DIR_MACRO: the MACRO directive.
DIR_MACRO:	call	DIRECTIVE_START	;@0DF39
	jne	ERROR_MACRO_ID_TO_SKIP_MACRO_BODY	;@0DF3C
	call	NEXT_TOKEN_RAW	;@0DF3E
	jne	ERROR_MACRO_ID	;@0DF41
	call	NOT_A_NAME	;@0DF43
	je	ERROR_MACRO_ID	;@0DF46
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0DF48
	jne	DEFINE_MACRO	;@0DF4E
	mov	cx, 6Fh	;@0DF50
	jmp	ERROR_REPORT	;@0DF53
; DEFINE_MACRO: MACRO with its name (AX): the symbol made a macro, then its dummy arguments and
; its body stored.
DEFINE_MACRO:	mov	es, ax	;@0DF56
	call	CHECK_MACRO_NAME	;@0DF58
	jne	ERROR_MACRO_ID_TO_SKIP_MACRO_BODY	;@0DF5B
	call	XREF_DEF_IF_LISTING	;@0DF5D
	call	DEFINE_MACRO_SYMBOL_2	;@0DF60
	mov	word ptr ds:[MACRO_BLOCK], es	;@0DF63
@@1:	add	si, 2	;@0DF67
	call	NEXT_TOKEN_RAW	;@0DF6A
	jne	MACRO_BODY_START	;@0DF6D
	mov	ax, dx	;@0DF6F
	call	NOT_A_NAME	;@0DF71
	je	@@2	;@0DF74
	add	si, 2	;@0DF76
	mov	es, word ptr ds:[MACRO_BLOCK]	;@0DF79
	call	ADD_MACRO_ARG	;@0DF7D
	call	NEXT_TOKEN_RAW	;@0DF80
	jne	MACRO_BODY_START	;@0DF83
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0DF85
	je	@@1	;@0DF89
@@2:	mov	cx, 43h	;@0DF8B
	call	ERROR_REPORT	;@0DF8E
	jmp	short MACRO_BODY_START	;@0DF91
; ERROR_MACRO_ID: "Missing macro ID".
ERROR_MACRO_ID:	mov	cx, 45h	;@0DF93
	call	ERROR_REPORT	;@0DF96
; ERROR_MACRO_ID_TO_SKIP_MACRO_BODY: go on at SKIP_MACRO_BODY, the macro's body passed over: a
; jump island placed after ERROR_MACRO_ID, which falls into it; NAMED_MACRO and DIR_MACRO jump
; here in a false conditional, DEFINE_MACRO when the name is refused (formerly
; ERROR_MACRO_ID_TO_MACRO_READ_BODY).
ERROR_MACRO_ID_TO_SKIP_MACRO_BODY:	jmp	SKIP_MACRO_BODY	;@0DF99
; MACRO_BODY_START: a macro's body begins (nesting 1), then its lines are read.
MACRO_BODY_START:	mov	word ptr ds:[MACRO_NESTING], 1	;@0DF9C
; MACRO_BODY_LINE, MACRO_KEEP_LINE: read a macro's body: its LOCAL lines first (each name added),
; then each line kept until the ENDM that closes it (a nested MACRO counted).
MACRO_BODY_LINE:	call	NEXT_LINE	;@0DFA2
	mov	word ptr ds:[MACRO_LINE_START], si	;@0DFA5
	xor	si, si	;@0DFA9
	call	TOKEN_POSITION	;@0DFAB
	push	cx	;@0DFAE
	call	NEXT_TOKEN_RAW_8	;@0DFAF
	pop	cx	;@0DFB2
	jne	MACRO_KEEP_LINE	;@0DFB3
	cmp	ax, word ptr ds:[SYM_LOCAL]	; "LOCAL"	;@0DFB5
	jne	MACRO_LINE_KIND	;@0DFB9
; MACRO_LOCAL_NEXT, MACRO_LOCAL_NAME: a macro body's LOCAL line: each name added as a local.
MACRO_LOCAL_NEXT:	add	si, 2	;@0DFBB
	call	NEXT_TOKEN_RAW	;@0DFBE
	jne	MACRO_BODY_LINE	;@0DFC1
	mov	ax, dx	;@0DFC3
MACRO_LOCAL_NAME:	call	NOT_A_NAME	;@0DFC5
	je	@@1	;@0DFC8
	add	si, 2	;@0DFCA
	mov	es, word ptr ds:[MACRO_BLOCK]	;@0DFCD
	call	ADD_MACRO_LOCAL	;@0DFD1
	call	NEXT_TOKEN_RAW	;@0DFD4
	jne	MACRO_BODY_LINE	;@0DFD7
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0DFD9
	je	MACRO_LOCAL_NEXT	;@0DFDD
@@1:	mov	cx, 44h	;@0DFDF
	call	ERROR_REPORT	;@0DFE2
	jmp	MACRO_BODY_LINE	;@0DFE5
; MACRO_BODY_END: return from the body reader (MACRO_BODY_START, MACRO_BODY_LINE) once the closing
; ENDM is found (MACRO_LINE_KIND); a jump island placed after MACRO_LOCAL_NAME (formerly
; ERROR_MACRO_ID_RET).
MACRO_BODY_END:	ret	;@0DFE7
MACRO_KEEP_LINE:	mov	es, word ptr ds:[MACRO_BLOCK]	;@0DFE8
	mov	si, word ptr ds:[MACRO_LINE_START]	;@0DFEC
	call	MACRO_STORE_LINE	;@0DFF0
	call	NEXT_LINE	;@0DFF3
	mov	word ptr ds:[MACRO_LINE_START], si	;@0DFF6
	xor	si, si	;@0DFFA
; MACRO_KEEP_TOKEN, MACRO_LINE_KIND: a macro body line kept; its first word checked for nested
; MACRO/REPT/IRP/ENDM.
MACRO_KEEP_TOKEN:	call	TOKEN_POSITION	;@0DFFC
	push	cx	;@0DFFF
	call	NEXT_TOKEN_RAW_8	;@0E000
	pop	cx	;@0E003
	jne	MACRO_KEEP_LINE	;@0E004
MACRO_LINE_KIND:	mov	word ptr ds:[MACRO_LINE_TOKEN_POS], cx	;@0E006
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0E00A
	jne	@@1	;@0E010
	push	ax	;@0E012
	add	si, 2	;@0E013
	call	NEXT_TOKEN_RAW_8	;@0E016
	mov	dx, ax	;@0E019
	pop	ax	;@0E01B
	jne	@@1	;@0E01C
	cmp	dx, word ptr ds:[SYM_MACRO]	; "MACRO"	;@0E01E
	je	@@3	;@0E022
	cmp	dx, word ptr ds:[KW_COLON]	; ":"	;@0E024
	jne	@@1	;@0E028
	add	si, 2	;@0E02A
	jmp	MACRO_KEEP_TOKEN	;@0E02D
@@1:	cmp	ax, word ptr ds:[SYM_PERCENT]	; "%"	;@0E02F
	jne	@@2	;@0E033
	mov	ax, dx	;@0E035
@@2:	cmp	ax, word ptr ds:[SYM_MACRO]	; "MACRO"	;@0E037
	je	@@3	;@0E03B
	cmp	ax, word ptr ds:[SYM_REPT]	; "REPT"	;@0E03D
	je	@@3	;@0E041
	cmp	ax, word ptr ds:[SYM_IRP]	; "IRP"	;@0E043
	je	@@3	;@0E047
	cmp	ax, word ptr ds:[SYM_IRPC]	; "IRPC"	;@0E049
	je	@@3	;@0E04D
	cmp	ax, word ptr ds:[SYM_ENDM]	; "ENDM"	;@0E04F
	jne	MACRO_KEEP_LINE	;@0E053
	dec	word ptr ds:[MACRO_NESTING]	;@0E055
	jne	MACRO_KEEP_LINE	;@0E059
	mov	si, word ptr ds:[MACRO_LINE_START]	;@0E05B
	mov	bx, word ptr ds:[MACRO_LINE_TOKEN_POS]	;@0E05F
	cmp	si, bx	;@0E063
	je	MACRO_BODY_END	;@0E065
	mov	al, byte ptr [bx]	;@0E067
	push	ax	;@0E069
	push	bx	;@0E06A
	mov	byte ptr [bx], 0Dh	;@0E06B
	mov	es, word ptr ds:[MACRO_BLOCK]	;@0E06E
	call	MACRO_STORE_LINE	;@0E072
	pop	bx	;@0E075
	pop	ax	;@0E076
	mov	byte ptr [bx], al	;@0E077
	jmp	MACRO_BODY_END	;@0E079
@@3:	inc	word ptr ds:[MACRO_NESTING]	;@0E07C
	jmp	MACRO_KEEP_LINE	;@0E080
; SKIP_MACRO_BODY: pass over a macro's or repeat block's body without storing it: lines are read
; (NEXT_LINE, each through DIRECTIVE_START for the listing) up to the ENDM that closes it, nested
; MACRO, REPT, IRP and IRPC blocks counted (MACRO_NESTING; in MASM mode "name MACRO" and a leading
; "label:" are recognized, a leading % passed over). Used for REPT, IRP, IRPC and MACRO in a false
; conditional, and for a MACRO whose name is missing or refused (formerly MACRO_READ_BODY).
SKIP_MACRO_BODY:	mov	word ptr ds:[MACRO_NESTING], 1	;@0E083
@@1:	call	NEXT_LINE	;@0E089
	call	DIRECTIVE_START	;@0E08C
	xor	si, si	;@0E08F
@@2:	call	NEXT_TOKEN_RAW_8	;@0E091
	jne	@@1	;@0E094
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0E096
	jne	@@3	;@0E09C
	push	ax	;@0E09E
	add	si, 2	;@0E09F
	call	NEXT_TOKEN_RAW_8	;@0E0A2
	mov	dx, ax	;@0E0A5
	pop	ax	;@0E0A7
	jne	@@3	;@0E0A8
	cmp	dx, word ptr ds:[SYM_MACRO]	; "MACRO"	;@0E0AA
	je	@@5	;@0E0AE
	cmp	dx, word ptr ds:[KW_COLON]	; ":"	;@0E0B0
	jne	@@3	;@0E0B4
	add	si, 2	;@0E0B6
	jmp	@@2	;@0E0B9
@@3:	cmp	ax, word ptr ds:[SYM_PERCENT]	; "%"	;@0E0BB
	jne	@@4	;@0E0BF
	mov	ax, dx	;@0E0C1
@@4:	cmp	ax, word ptr ds:[SYM_MACRO]	; "MACRO"	;@0E0C3
	je	@@5	;@0E0C7
	cmp	ax, word ptr ds:[SYM_REPT]	; "REPT"	;@0E0C9
	je	@@5	;@0E0CD
	cmp	ax, word ptr ds:[SYM_IRP]	; "IRP"	;@0E0CF
	je	@@5	;@0E0D3
	cmp	ax, word ptr ds:[SYM_IRPC]	; "IRPC"	;@0E0D5
	jne	@@6	;@0E0D9
@@5:	inc	word ptr ds:[MACRO_NESTING]	;@0E0DB
	jmp	@@1	;@0E0DF
@@6:	cmp	ax, word ptr ds:[SYM_ENDM]	; "ENDM"	;@0E0E1
	jne	@@1	;@0E0E5
	dec	word ptr ds:[MACRO_NESTING]	;@0E0E7
	jne	@@1	;@0E0EB
	ret	;@0E0ED
; DIR_END: the END directive.
DIR_END:	call	DIRECTIVE_START	;@0E0EE
	jne	@@5	;@0E0F1
	call	PARSE_OPERAND	;@0E0F3
	je	@@1	;@0E0F6
	cmp	byte ptr ds:[STARTUP_SEEN], 0	;@0E0F8
	je	@@2	;@0E0FD
	call	EMIT_STARTUP_END	;@0E0FF
	jmp	short @@4	;@0E102
@@1:	call	END_START_ADDRESS	;@0E104
	jmp	short @@3	;@0E107
@@2:	call	NO_START_ADDRESS	;@0E109
@@3:	mov	byte ptr ds:[END_SEEN], 0FFh	;@0E10C
@@4:	jmp	END_OF_STATEMENT	;@0E111
@@5:	jmp	SKIP_REST_OF_LINE	;@0E114
; DIR_PROC: the PROC directive.
DIR_PROC:	call	DIRECTIVE_START	;@0E117
	jne	@@3	;@0E11A
	call	RESTART_STATEMENT	;@0E11C
	call	PARSE_LANG_MODIFIERS	;@0E11F
	jne	@@2	;@0E122
	call	TYPE_PREFIX_TOKEN	;@0E124
	je	@@1	;@0E127
	call	TYPE_PROC	;@0E129
@@1:	jmp	short PROC_DEFINE_LABEL	;@0E12C
@@2:	mov	cx, 4Ah	;@0E12E
	call	ERROR_REPORT	;@0E131
	jmp	END_OF_STATEMENT	;@0E134
@@3:	jmp	SKIP_REST_OF_LINE	;@0E137
; NAMED_PROC: name PROC (MASM's order): its language, distance and prolog type, then PROC_BODY.
NAMED_PROC:	call	DIRECTIVE_START	;@0E13A
	jne	@@4	;@0E13D
	push	dx	;@0E13F
	call	PARSE_PROLOG_TYPE_TOKEN	;@0E140
	call	PARSE_LANGUAGE_TOKEN	;@0E143
	call	TYPE_PREFIX_TOKEN	;@0E146
	jne	@@1	;@0E149
	test	word ptr ds:[MODE_FLAGS], 6000h	;@0E14B
	jne	@@2	;@0E151
	push	es	;@0E153
	mov	al, byte ptr ds:[PARSED_LANGUAGE]	;@0E154
	push	ax	;@0E157
	call	PARSE_LANGUAGE_TOKEN	;@0E158
	pop	ax	;@0E15B
	pop	es	;@0E15C
	xchg	byte ptr ds:[PARSED_LANGUAGE], al	;@0E15D
	jne	@@2	;@0E161
	xchg	byte ptr ds:[PARSED_LANGUAGE], al	;@0E163
	jmp	short @@2	;@0E167
@@1:	call	TYPE_PROC	;@0E169
@@2:	pop	dx	;@0E16C
	push	es	;@0E16D
	test	byte ptr ds:[PARSED_LANGUAGE], 10h	;@0E16E
	je	@@3	;@0E173
	test	word ptr ds:[MODE_FLAGS], 6000h	;@0E175
	jne	@@3	;@0E17B
	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]	;@0E17D
	push	ax	;@0E180
	and	byte ptr ds:[MODEL_AND_LANGUAGE], 8Fh	;@0E181
	mov	al, byte ptr ds:[PARSED_LANGUAGE]	;@0E186
	or	byte ptr ds:[MODEL_AND_LANGUAGE], al	;@0E189
	call	DECORATE_PROC_NAME	;@0E18D
	pop	ax	;@0E190
	mov	byte ptr ds:[MODEL_AND_LANGUAGE], al	;@0E191
@@3:	call	NAME_SYMBOL	;@0E194
	pop	es	;@0E197
	mov	word ptr ds:[ITEM_NAME_SYMBOL], dx	;@0E198
	mov	word ptr ds:[ITEM_NAME_TOKEN], ax	;@0E19C
	jmp	short PROC_DEFINE_LABEL	;@0E19F
@@4:	jmp	SKIP_REST_OF_LINE	;@0E1A1
; ERROR_NEED_POINTER_TYPE: "Expecting pointer type" for PROC's distance.
ERROR_NEED_POINTER_TYPE:	mov	cx, 42h	;@0E1A4
	call	ERROR_REPORT	;@0E1A7
	jmp	short PROC_BODY	;@0E1AA
; PROC_DEFINE_LABEL: a procedure's name defined as a label at the location counter, its distance
; from the PROC statement or the model.
PROC_DEFINE_LABEL:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0E1AC
	jne	PROC_BODY_ERROR	;@0E1B1
	call	TYPE_OPERAND	;@0E1B3
	and	ax, ax	;@0E1B6
	jne	PROC_BODY	;@0E1B8
	test	bl, 20h	;@0E1BA
	je	ERROR_NEED_POINTER_TYPE	;@0E1BD
	mov	es, word ptr ds:[ITEM_NAME_SYMBOL]	;@0E1BF
	mov	ax, di	;@0E1C3
	call	CHECK_LABEL_NAME	;@0E1C5
	jne	PROC_BODY	;@0E1C8
	call	DEFINE_HERE	;@0E1CA
	test	byte ptr ds:[PASS_FLAGS], 1	;@0E1CD
	je	PROC_BODY	;@0E1D2
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0E1D4
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@0E1D7
	call	NOTE_LABEL_DEFINED	;@0E1DB
; PROC_BODY: a PROC's attributes taken: the procedure opened (OPEN_PROCEDURE), its prolog type and
; language set in PROC_LANGUAGE_FLAGS; with a language under MASM51 and QUIRKS together
; (MODE_FLAGS 6000h clear) the name is made public (MAKE_PUBLIC). Then the rest of the line:
; nothing (PROC_FRAME_CHECK), USES (USES_LIST), or the arguments (ARG_LIST, past a comma if there
; is one).
PROC_BODY:	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]	;@0E1DE
	call	OPEN_PROCEDURE	;@0E1E1
	and	byte ptr ds:[PROC_LANGUAGE_FLAGS], 0C8h	;@0E1E4
	mov	al, byte ptr ds:[PARSED_PROLOG_TYPE]	;@0E1E9
	or	byte ptr ds:[PROC_LANGUAGE_FLAGS], al	;@0E1EC
	mov	al, byte ptr ds:[PARSED_LANGUAGE]	;@0E1F0
	and	al, 30h	;@0E1F3
	or	byte ptr ds:[PROC_LANGUAGE_FLAGS], al	;@0E1F5
	test	al, 10h	;@0E1F9
	je	@@1	;@0E1FB
	test	word ptr ds:[MODE_FLAGS], 6000h	;@0E1FD
	jne	@@1	;@0E203
	mov	ax, word ptr ds:[ITEM_NAME_TOKEN]	;@0E205
	mov	dx, word ptr ds:[ITEM_NAME_SYMBOL]	;@0E208
	call	MAKE_PUBLIC	;@0E20C
@@1:	call	NEXT_TOKEN	;@0E20F
	jne	PROC_FRAME_CHECK	;@0E212
	cmp	ax, word ptr ds:[KW_USES]	; "USES"	;@0E214
	je	USES_LIST	;@0E218
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0E21A
	jne	USES_LIST_TO_ARG_LIST	;@0E21E
	jmp	short PROC_ARG_AFTER_COMMA	;@0E220
; PROC_BODY_ERROR: report the error 49h: a jump island placed after PROC_BODY.
PROC_BODY_ERROR:	mov	cx, 49h	;@0E222
	jmp	ERROR_REPORT	;@0E225
; USES_LIST: the registers of a USES list (which need a language to take effect).
USES_LIST:	call	NOTE_FRAME_NEEDED	;@0E228
	add	si, 2	;@0E22B
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 10h	;@0E22E
	jne	@@1	;@0E233
	mov	cx, 8085h	;@0E235
	call	ERROR_REPORT	;@0E238
@@1:	call	USES_REGISTER	;@0E23B
	je	@@1	;@0E23E
	call	NEXT_TOKEN	;@0E240
	jne	USES_LIST_DONE	;@0E243
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0E245
	jne	USES_LIST_DONE	;@0E249
; PROC_ARG_AFTER_COMMA: step past the comma, then PROC's arguments through ARG_LIST (after PROC's
; attributes or its USES list). PROC_FRAME_CHECK: the end of PROC's line: NOTE_FRAME_NEEDED when
; the prolog type ([PROC_LANGUAGE_FLAGS] low 3 bits) is not NORMAL (WINDOWS, ODDNEAR, ODDFAR),
; then END_OF_STATEMENT. (formerly PROC_USES_LIST).
PROC_ARG_AFTER_COMMA:	add	si, 2	;@0E24B
; USES_LIST_TO_ARG_LIST: go on at ARG_LIST: a jump island placed after USES_LIST.
USES_LIST_TO_ARG_LIST:	jmp	ARG_LIST	;@0E24E
PROC_FRAME_CHECK:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 7	;@0E251
	je	USES_LIST_DONE	;@0E256
	call	NOTE_FRAME_NEEDED	;@0E258
; USES_LIST_DONE: end the statement: a jump island placed after USES_LIST.
USES_LIST_DONE:	jmp	END_OF_STATEMENT	;@0E25B
; DIR_ENDP: the ENDP directive.
DIR_ENDP:	call	DIRECTIVE_START	;@0E25E
	jne	CHECK_ENDP_MATCH_SKIP	;@0E261
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0E263
	jne	PROC_BODY_ERROR	;@0E268
	call	NEXT_TOKEN	;@0E26A
	jne	ENDP_CLOSE	;@0E26D
	add	si, 2	;@0E26F
	jmp	short CHECK_ENDP_MATCH	;@0E272
; NAMED_ENDP, NAMED_GROUP, NAMED_LABEL, NAMED_SEGMENT: name ENDP, name GROUP, name LABEL and name
; SEGMENT (MASM's order): the name resolved, then the statement.
NAMED_ENDP:	call	DIRECTIVE_START	;@0E274
	jne	CHECK_ENDP_MATCH_SKIP	;@0E277
	call	NAME_SYMBOL	;@0E279
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0E27C
	jne	CHECK_ENDP_MATCH_ERROR	;@0E281
; CHECK_ENDP_MATCH: ENDP's name must be the open procedure's: else "Unmatched ENDP".
CHECK_ENDP_MATCH:	cmp	dx, word ptr ds:[CURRENT_PROC]	;@0E283
	je	ENDP_CLOSE	;@0E287
	mov	cx, 1039h	;@0E289
	mov	di, dx	;@0E28C
	call	ERROR_REPORT	;@0E28E
; ENDP_CLOSE: ENDP's end: the procedure closed.
ENDP_CLOSE:	call	CLOSE_PROCEDURE	;@0E291
	jmp	END_OF_STATEMENT	;@0E294
; CHECK_ENDP_MATCH_ERROR: report the error 49h: a jump island placed after CHECK_ENDP_MATCH.
CHECK_ENDP_MATCH_ERROR:	mov	cx, 49h	;@0E297
	jmp	ERROR_REPORT	;@0E29A
; CHECK_ENDP_MATCH_SKIP: skip the rest of the line: a jump island placed after CHECK_ENDP_MATCH.
CHECK_ENDP_MATCH_SKIP:	jmp	SKIP_REST_OF_LINE	;@0E29D
; DIR_GROUP: the GROUP directive.
DIR_GROUP:	call	DIRECTIVE_START	;@0E2A0
	jne	GROUP_STATEMENT_SKIP	;@0E2A3
	call	NEXT_TOKEN	;@0E2A5
	jne	@@1	;@0E2A8
	call	NOT_A_NAME	;@0E2AA
	je	@@1	;@0E2AD
	add	si, 2	;@0E2AF
	jmp	short GROUP_STATEMENT	;@0E2B2
@@1:	mov	cx, 4Ah	;@0E2B4
	call	ERROR_REPORT	;@0E2B7
	jmp	END_OF_STATEMENT	;@0E2BA
NAMED_GROUP:	call	DIRECTIVE_START	;@0E2BD
	jne	GROUP_STATEMENT_SKIP	;@0E2C0
	call	NAME_SYMBOL	;@0E2C2
; GROUP_STATEMENT, GROUP_MEMBER: name GROUP seg, ...: the group, and each segment added to it.
GROUP_STATEMENT:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0E2C5
	jne	@@2	;@0E2CA
@@1:	mov	es, dx	;@0E2CC
	call	CHECK_GROUP_NAME	;@0E2CE
	jne	GROUP_STATEMENT_SKIP	;@0E2D1
	call	XREF_DEF_IF_LISTING	;@0E2D3
	call	DEFINE_GROUP_SYMBOL	;@0E2D6
	mov	bx, offset GROUP_MEMBER	;@0E2D9
	call	PARSE_LIST	;@0E2DC
	jmp	END_OF_STATEMENT	;@0E2DF
@@2:	test	word ptr ds:[WARNING_FLAGS], 4000h	;@0E2E2
	je	@@1	;@0E2E8
	mov	cx, 807Fh	;@0E2EA
	push	dx	;@0E2ED
	call	ERROR_REPORT	;@0E2EE
	pop	dx	;@0E2F1
	jmp	@@1	;@0E2F2
; GROUP_STATEMENT_SKIP: skip the rest of the line: a jump island placed after GROUP_STATEMENT.
GROUP_STATEMENT_SKIP:	jmp	SKIP_REST_OF_LINE	;@0E2F4
GROUP_MEMBER:	call	NEXT_TOKEN	;@0E2F7
	jne	@@1	;@0E2FA
	call	NOT_A_NAME	;@0E2FC
	je	RETURN_NOT_ZERO	;@0E2FF
	add	si, 2	;@0E301
	mov	bx, dx	;@0E304
	call	XREF_NOTE_USE	;@0E306
	push	es	;@0E309
	push	dx	;@0E30A
	mov	ax, es	;@0E30B
	mov	es, dx	;@0E30D
	call	ADD_TO_GROUP	;@0E30F
	pop	dx	;@0E312
	pop	es	;@0E313
	je	NOTE_UNDEFINED_2	;@0E314
	xor	al, al	;@0E316
@@1:	ret	;@0E318
; RETURN_NOT_ZERO: return with the zero flag clear.
RETURN_NOT_ZERO:	xor	al, al	;@0E319
	dec	al	;@0E31B
	ret	;@0E31D
; NOTE_UNDEFINED_2: an undefined symbol: marked as a forward reference in the first pass, else
; "Undefined symbol" (DX).
NOTE_UNDEFINED_2:	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@0E31E
	jne	@@1	;@0E323
	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0E325
	xor	al, al	;@0E32A
	ret	;@0E32C
@@1:	mov	di, dx	;@0E32D
	mov	cx, 102Bh	;@0E32F
	call	ERROR_REPORT	;@0E332
	xor	al, al	;@0E335
; NOTE_UNDEFINED_2_RET: return: a jump island placed after NOTE_UNDEFINED_2.
NOTE_UNDEFINED_2_RET:	ret	;@0E337
; NOTE_UNDEFINED_2_ERROR: report the error 49h: a jump island placed after NOTE_UNDEFINED_2.
NOTE_UNDEFINED_2_ERROR:	mov	cx, 49h	;@0E338
	jmp	ERROR_REPORT	;@0E33B
; NAMED_COLON_SKIP: NAMED_COLON inside a false conditional: no label defined; the second colon of
; a "name::" skipped (MASM51 and QUIRKS together, MODE_FLAGS 6000h clear), then the rest of the
; line through the dispatcher ([STATEMENT_DISPATCHER]). (formerly NAMED_COLON_BODY).
NAMED_COLON_SKIP:	test	word ptr ds:[MODE_FLAGS], 6000h	;@0E33E
	jne	@@1	;@0E344
	call	NEXT_TOKEN_RAW	;@0E346
	jne	@@1	;@0E349
	cmp	ax, word ptr ds:[KW_COLON]	; ":"	;@0E34B
	jne	@@1	;@0E34F
	add	si, 2	;@0E351
@@1:	jmp	word ptr ds:[STATEMENT_DISPATCHER]	;@0E354
; NAMED_COLON, NAMED_EQU: the "name:" and "name EQU ..." statements (the table at 2114h).
NAMED_COLON:	call	DIRECTIVE_START	;@0E358
	jne	NAMED_COLON_SKIP	;@0E35B
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0E35D
	jne	NOTE_UNDEFINED_2_ERROR	;@0E362
	call	near ptr EMIT_PROLOG_IF_PENDING	;@0E364
	jne	NOTE_UNDEFINED_2_RET	;@0E367
	call	NAME_SYMBOL	;@0E369
	cmp	ax, word ptr ds:[SYM_AT_AT]	; "@@"	;@0E36C
	je	@@4	;@0E370
@@1:	mov	es, dx	;@0E372
	test	word ptr ds:[MODE_FLAGS], 6000h	;@0E374
	jne	@@6	;@0E37A
	call	TOKEN_POSITION	;@0E37C
	push	cx	;@0E37F
	call	NEXT_TOKEN_RAW	;@0E380
	pop	cx	;@0E383
	jne	@@3	;@0E384
	cmp	ax, word ptr ds:[KW_COLON]	; ":"	;@0E386
	jne	@@2	;@0E38A
	add	si, 2	;@0E38C
	jmp	short @@7	;@0E38F
@@2:	mov	ax, cx	;@0E391
	call	RESTART_LINE	;@0E393
@@3:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 10h	;@0E396
	je	@@6	;@0E39B
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 20h	;@0E39D
	je	@@6	;@0E3A2
	call	near ptr CHECK_FIELD_NAME_KIND	;@0E3A4
	jne	@@8	;@0E3A7
	push	es	;@0E3A9
	call	near ptr NEW_RECORD_FIELD	;@0E3AA
	pop	es	;@0E3AD
	xor	ax, ax	;@0E3AE
	mov	bl, 28h	;@0E3B0
	call	DEBUG_TYPE	;@0E3B2
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0E3B5
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@0E3B8
	call	near ptr NOTE_MLABEL_DEFINED	;@0E3BC
	jmp	word ptr ds:[STATEMENT_DISPATCHER]	;@0E3BF
@@4:	test	word ptr ds:[MODE_FLAGS], 6000h	;@0E3C3
	jne	@@5	;@0E3C9
	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]	;@0E3CB
	push	si	;@0E3CE
	call	MAKE_NUMBERED_NAME	;@0E3CF
	pop	si	;@0E3D2
	inc	word ptr ds:[ANON_LABEL_COUNTER]	;@0E3D3
@@5:	jmp	@@1	;@0E3D7
@@6:	mov	ax, es	;@0E3D9
	call	IS_SCOPED_SYMBOL	;@0E3DB
	jne	@@7	;@0E3DE
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 20h	;@0E3E0
	jne	@@7	;@0E3E5
	push	ax	;@0E3E7
	call	END_LOCAL_SCOPE	;@0E3E8
	pop	ax	;@0E3EB
	call	near ptr SET_LOCAL_SCOPE_PROC	;@0E3EC
@@7:	mov	bl, 28h	;@0E3EF
	xor	ax, ax	;@0E3F1
	call	CHECK_LABEL_NAME	;@0E3F3
	jne	@@8	;@0E3F6
	call	DEFINE_HERE	;@0E3F8
	mov	bl, 28h	;@0E3FB
	xor	ax, ax	;@0E3FD
	call	DEBUG_TYPE	;@0E3FF
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0E402
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@0E405
	call	NOTE_LABEL_DEFINED	;@0E409
@@8:	jmp	word ptr ds:[STATEMENT_DISPATCHER]	;@0E40C
; NAMED_EQU: name EQU: an alias for a lone name, a number when the rest parses as an expression,
; else a text equate of the rest of the line (always text in Ideal mode).
NAMED_EQU:	call	DIRECTIVE_START	;@0E410
	jne	@@2	;@0E413
	push	dx	;@0E415
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0E416
	jne	@@4	;@0E41C
	call	TOKEN_POSITION	;@0E41E
	mov	word ptr ds:[EQU_START_POS], cx	;@0E421
	call	NEXT_TOKEN	;@0E425
	jne	@@4	;@0E428
	call	NOT_A_NAME	;@0E42A
	je	@@3	;@0E42D
	cmp	ax, word ptr ds:[KW_DOLLAR]	; "$"	;@0E42F
	je	@@3	;@0E433
	push	si	;@0E435
	push	dx	;@0E436
	add	si, 2	;@0E437
	call	NEXT_TOKEN	;@0E43A
	pop	ax	;@0E43D
	pop	si	;@0E43E
	je	@@3	;@0E43F
	test	word ptr ds:[MODE_FLAGS], 4000h	;@0E441
	jne	@@1	;@0E447
	call	SYMBOL_REDEFINABLE	;@0E449
	jne	@@4	;@0E44C
@@1:	add	si, 2	;@0E44E
	pop	dx	;@0E451
	mov	es, dx	;@0E452
	call	CHECK_ALIAS_NAME	;@0E454
	jne	@@2	;@0E457
	call	XREF_DEF_IF_LISTING	;@0E459
	jmp	DEFINE_EQU	;@0E45C
@@2:	ret	;@0E45F
@@3:	call	TRY_EXPRESSION	;@0E460
	jne	@@4	;@0E463
	pop	cx	;@0E465
	jmp	near ptr NUMERIC_EQU_VALUE	;@0E466
@@4:	pop	dx	;@0E469
	mov	es, dx	;@0E46A
	call	CHECK_TEXT_NAME	;@0E46C
	jne	@@2	;@0E46F
	call	XREF_DEF_IF_LISTING	;@0E471
	test	byte ptr ds:[PASS_FLAGS], 2	;@0E474
	jne	@@2	;@0E479
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0E47B
	jne	@@5	;@0E481
	mov	ax, word ptr ds:[EQU_START_POS]	;@0E483
	call	RESTART_LINE	;@0E486
@@5:	call	TEXT_ARGUMENT	;@0E489
	jne	@@6	;@0E48C
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0E48E
	jne	@@7	;@0E494
	push	bx	;@0E496
	push	cx	;@0E497
	call	NEXT_TOKEN_RAW	;@0E498
	pop	cx	;@0E49B
	pop	bx	;@0E49C
	jne	@@7	;@0E49D
	mov	ax, word ptr ds:[EQU_START_POS]	;@0E49F
	call	RESTART_LINE	;@0E4A2
@@6:	call	REST_OF_LINE	;@0E4A5
@@7:	call	LIST_EQUATE_2	;@0E4A8
	jmp	STORE_TEXT_MACRO	;@0E4AB
; NAMED_EQUALS: name = expression: the value given to the name ("Need expression" and 0 when
; missing).
NAMED_EQUALS:	call	DIRECTIVE_START	;@0E4AE
	jne	@@2	;@0E4B1
	push	dx	;@0E4B3
	call	PARSE_OPERAND_2	;@0E4B4
	pop	ax	;@0E4B7
	je	@@1	;@0E4B8
	mov	cx, 2	;@0E4BA
	call	ERROR_REPORT	;@0E4BD
	push	ax	;@0E4C0
	call	NEW_OPERAND	;@0E4C1
	pop	ax	;@0E4C4
@@1:	mov	cx, ax	;@0E4C5
	call	EQUALS_VALUE	;@0E4C7
	jmp	END_OF_STATEMENT	;@0E4CA
@@2:	jmp	SKIP_REST_OF_LINE	;@0E4CD
; NAMED_SIZESTR, NAMED_CATSTR, NAMED_SUBSTR, NAMED_INSTR, NAMED_EQUALS: the statements whose
; name comes first (name SIZESTR ..., name = ...), picked from the table at 2114h by the
; keyword's place in the table at 5800h.
NAMED_SIZESTR:	call	DIRECTIVE_START	;@0E4D0
	jne	SIZESTR_TEXT	;@0E4D3
	call	NAME_SYMBOL	;@0E4D5
	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx	;@0E4D8
	call	TEXT_ARGUMENT	;@0E4DC
	jne	ERROR_TEXT_MACRO	;@0E4DF
	mov	ax, cx	;@0E4E1
	xor	dx, dx	;@0E4E3
	mov	cx, word ptr ds:[STATEMENT_NAME_SYMBOL]	;@0E4E5
	call	NUMBER_EQUALS_VALUE	;@0E4E9
	jmp	END_OF_STATEMENT	;@0E4EC
; ERROR_TEXT_MACRO: "Missing text macro".
ERROR_TEXT_MACRO:	mov	cx, 7Ah	;@0E4EF
	jmp	ERROR_REPORT	;@0E4F2
; SIZESTR_TEXT: NAMED_SIZESTR inside a false conditional: its text argument read past
; (TEXT_ARGUMENT), the rest of the line skipped (SKIP_REST_OF_LINE); nothing defined.
SIZESTR_TEXT:	call	TEXT_ARGUMENT	;@0E4F5
	jmp	SKIP_REST_OF_LINE	;@0E4F8
NAMED_CATSTR:	call	DIRECTIVE_START	;@0E4FB
	jne	NAMED_CATSTR_RET	;@0E4FE
	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx	;@0E500
	test	byte ptr ds:[PASS_FLAGS], 2	;@0E504
	jne	DEFINE_TEXT_MACRO	;@0E509
	mov	word ptr ds:[TEXT_STRING_LENGTH], 0	;@0E50B
@@1:	call	TEXT_ARGUMENT	;@0E511
	jne	ERROR_NEED_TEXT_MACRO	;@0E514
	mov	di, bx	;@0E516
	push	ss	;@0E518
	pop	es	;@0E519
	mov	bx, word ptr ds:[TEXT_STRING_LENGTH]	;@0E51A
	call	APPEND_STRING	;@0E51E
	mov	word ptr ds:[TEXT_STRING_POS], bx	;@0E521
	mov	word ptr ds:[TEXT_STRING_LENGTH], cx	;@0E525
	call	NEXT_TOKEN	;@0E529
	jne	DEFINE_TEXT_MACRO	;@0E52C
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0E52E
	jne	DEFINE_TEXT_MACRO	;@0E532
	add	si, 2	;@0E534
	jmp	@@1	;@0E537
; NAMED_CATSTR_RET: return: a jump island placed after NAMED_CATSTR.
NAMED_CATSTR_RET:	ret	;@0E539
; ERROR_NEED_TEXT_MACRO: CATSTR's "Missing text macro" (the text emptied).
ERROR_NEED_TEXT_MACRO:	mov	cx, 7Ah	;@0E53A
	call	ERROR_REPORT	;@0E53D
	mov	word ptr ds:[TEXT_STRING_LENGTH], 0	;@0E540
; DEFINE_TEXT_MACRO: CATSTR's end: make the name ([STATEMENT_NAME_SYMBOL], CHECK_TEXT_NAME) a text
; macro of the text built (TEXT_STRING_POS, TEXT_STRING_LENGTH), cross-referenced
; (XREF_DEF_IF_LISTING), listed (LIST_EQUATE_2) and stored (STORE_TEXT_MACRO); in the end-of-pass
; replay (PASS_FLAGS bit 1) the name is only checked and cross-referenced. (SUBSTR and EQU store
; their text themselves.)
DEFINE_TEXT_MACRO:	mov	es, word ptr ds:[STATEMENT_NAME_SYMBOL]	;@0E546
	call	CHECK_TEXT_NAME	;@0E54A
	jne	NAMED_CATSTR_RET	;@0E54D
	call	XREF_DEF_IF_LISTING	;@0E54F
	test	byte ptr ds:[PASS_FLAGS], 2	;@0E552
	jne	NAMED_CATSTR_RET	;@0E557
	mov	bx, word ptr ds:[TEXT_STRING_POS]	;@0E559
	mov	cx, word ptr ds:[TEXT_STRING_LENGTH]	;@0E55D
	call	LIST_EQUATE_2	;@0E561
	jmp	STORE_TEXT_MACRO	;@0E564
NAMED_SUBSTR:	call	DIRECTIVE_START	;@0E567
	jne	NAMED_CATSTR_RET	;@0E56A
	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx	;@0E56C
	test	byte ptr ds:[PASS_FLAGS], 2	;@0E570
	jne	@@4	;@0E575
	call	TEXT_ARGUMENT	;@0E577
	jne	@@3	;@0E57A
	mov	word ptr ds:[TEXT_STRING_BASE], bx	;@0E57C
	mov	word ptr ds:[TEXT_STRING_POS], 0	;@0E580
	mov	word ptr ds:[TEXT_STRING_LENGTH], cx	;@0E586
	call	NEXT_TOKEN	;@0E58A
	jne	@@4	;@0E58D
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0E58F
	jne	@@4	;@0E593
	add	si, 2	;@0E595
	call	PARSE_COUNT	;@0E598
	and	cx, cx	;@0E59B
	jne	@@1	;@0E59D
	dec	ax	;@0E59F
	cmp	ax, word ptr ds:[TEXT_STRING_LENGTH]	;@0E5A0
	jb	@@2	;@0E5A4
@@1:	mov	ax, word ptr ds:[TEXT_STRING_LENGTH]	;@0E5A6
@@2:	mov	word ptr ds:[TEXT_STRING_POS], ax	;@0E5A9
	sub	word ptr ds:[TEXT_STRING_LENGTH], ax	;@0E5AC
	call	NEXT_TOKEN	;@0E5B0
	jne	@@4	;@0E5B3
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0E5B5
	jne	@@4	;@0E5B9
	add	si, 2	;@0E5BB
	call	PARSE_VALUE	;@0E5BE
	and	cx, cx	;@0E5C1
	jne	@@4	;@0E5C3
	cmp	ax, word ptr ds:[TEXT_STRING_LENGTH]	;@0E5C5
	jae	@@4	;@0E5C9
	mov	word ptr ds:[TEXT_STRING_LENGTH], ax	;@0E5CB
	jmp	short @@4	;@0E5CE
@@3:	mov	cx, 7Ah	;@0E5D0
	call	ERROR_REPORT	;@0E5D3
	mov	word ptr ds:[TEXT_STRING_LENGTH], 0	;@0E5D6
@@4:	mov	es, word ptr ds:[STATEMENT_NAME_SYMBOL]	;@0E5DC
	call	CHECK_TEXT_NAME	;@0E5E0
	jne	NAMED_SUBSTR_RET	;@0E5E3
	call	XREF_DEF_IF_LISTING	;@0E5E5
	test	byte ptr ds:[PASS_FLAGS], 2	;@0E5E8
	jne	NAMED_SUBSTR_RET	;@0E5ED
	mov	bx, word ptr ds:[TEXT_STRING_BASE]	;@0E5EF
	add	bx, word ptr ds:[TEXT_STRING_POS]	;@0E5F3
	mov	cx, word ptr ds:[TEXT_STRING_LENGTH]	;@0E5F7
	call	LIST_EQUATE_2	;@0E5FB
	jmp	STORE_TEXT_MACRO	;@0E5FE
; NAMED_SUBSTR_RET: return: a jump island placed after NAMED_SUBSTR.
NAMED_SUBSTR_RET:	ret	;@0E601
; NAMED_INSTR: name INSTR [start,] text1, text2: the position of text2 in text1 (0 when absent) as a
; number.
NAMED_INSTR:	call	DIRECTIVE_START	;@0E602
	jne	NAMED_SUBSTR_RET	;@0E605
	call	NAME_SYMBOL	;@0E607
	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx	;@0E60A
	mov	word ptr ds:[TEXT_STRING_POS], 0	;@0E60E
	call	TEXT_ARGUMENT	;@0E614
	je	@@2	;@0E617
	call	PARSE_COUNT	;@0E619
	dec	ax	;@0E61C
	mov	word ptr ds:[TEXT_STRING_POS], ax	;@0E61D
	call	NEXT_TOKEN	;@0E620
	jne	@@1	;@0E623
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0E625
	jne	@@1	;@0E629
	add	si, 2	;@0E62B
	call	TEXT_ARGUMENT	;@0E62E
	je	@@2	;@0E631
@@1:	jmp	ERROR_TEXT_MACRO	;@0E633
@@2:	mov	ax, ss	;@0E636
	mov	es, ax	;@0E638
	mov	di, bx	;@0E63A
	xor	bx, bx	;@0E63C
	call	APPEND_STRING	;@0E63E
	mov	word ptr ds:[TEXT_STRING_BASE], bx	;@0E641
	cmp	word ptr ds:[TEXT_STRING_POS], cx	;@0E645
	jb	@@3	;@0E649
	mov	word ptr ds:[TEXT_STRING_POS], cx	;@0E64B
@@3:	sub	cx, word ptr ds:[TEXT_STRING_POS]	;@0E64F
	inc	cx	;@0E653
	mov	word ptr ds:[TEXT_STRING_LENGTH], cx	;@0E654
	add	word ptr ds:[TEXT_STRING_POS], bx	;@0E658
	call	NEXT_TOKEN	;@0E65C
	jne	@@1	;@0E65F
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0E661
	jne	@@1	;@0E665
	add	si, 2	;@0E667
	call	TEXT_ARGUMENT	;@0E66A
	jne	@@1	;@0E66D
	push	si	;@0E66F
	jcxz	@@5	;@0E670
	sub	word ptr ds:[TEXT_STRING_LENGTH], cx	;@0E672
	jb	@@5	;@0E676
@@4:	push	cx	;@0E678
	mov	si, bx	;@0E679
	mov	cx, word ptr ds:[TEXT_STRING_LENGTH]	;@0E67B
	lodsb	;@0E67F
	mov	di, word ptr ds:[TEXT_STRING_POS]	;@0E680
	repne scasb	;@0E684
	mov	word ptr ds:[TEXT_STRING_LENGTH], cx	;@0E686
	mov	word ptr ds:[TEXT_STRING_POS], di	;@0E68A
	pop	cx	;@0E68E
	jne	@@5	;@0E68F
	push	cx	;@0E691
	dec	cx	;@0E692
	repe cmpsb	;@0E693
	pop	cx	;@0E695
	jne	@@4	;@0E696
	mov	ax, word ptr ds:[TEXT_STRING_POS]	;@0E698
	sub	ax, word ptr ds:[TEXT_STRING_BASE]	;@0E69B
	jmp	short @@6	;@0E69F
@@5:	xor	ax, ax	;@0E6A1
@@6:	pop	si	;@0E6A3
	xor	dx, dx	;@0E6A4
	mov	cx, word ptr ds:[STATEMENT_NAME_SYMBOL]	;@0E6A6
	call	NUMBER_EQUALS_VALUE	;@0E6AA
	jmp	END_OF_STATEMENT	;@0E6AD
; DIR_LABEL: the LABEL directive.
DIR_LABEL:	call	DIRECTIVE_START	;@0E6B0
	jne	DIR_LABEL_SKIP	;@0E6B3
	call	NEXT_TOKEN	;@0E6B5
	jne	@@1	;@0E6B8
	call	NOT_A_NAME	;@0E6BA
	je	@@1	;@0E6BD
	add	si, 2	;@0E6BF
	jmp	short LABEL_STATEMENT	;@0E6C2
@@1:	mov	cx, 4Ah	;@0E6C4
	call	ERROR_REPORT	;@0E6C7
	jmp	END_OF_STATEMENT	;@0E6CA
; DIR_LABEL_SKIP: skip the rest of the line: a jump island placed after DIR_LABEL.
DIR_LABEL_SKIP:	jmp	SKIP_REST_OF_LINE	;@0E6CD
; NAMED_LABEL: name LABEL type: the LABEL directive with its name first (LABEL_STATEMENT).
NAMED_LABEL:	call	DIRECTIVE_START	;@0E6D0
	jne	DIR_LABEL_SKIP	;@0E6D3
	call	NAME_SYMBOL	;@0E6D5
; LABEL_STATEMENT: name LABEL type: the name (DX) defined as a label of that type at the location
; counter (CHECK_LABEL_NAME, DEFINE_HERE, DEBUG_TYPE, NOTE_LABEL_DEFINED). "Missing or illegal
; type specifier" without a type, "Expecting pointer type" for a type that is not a distance or
; pointer (TYPE_OPERAND's BL bit 20h clear), error 49h inside a structure definition.
LABEL_STATEMENT:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0E6D8
	jne	@@4	;@0E6DD
	push	dx	;@0E6DF
	call	TYPE_OR_NAME	;@0E6E0
	pop	ax	;@0E6E3
	je	@@1	;@0E6E4
	mov	cx, 7	;@0E6E6
	call	ERROR_REPORT	;@0E6E9
	push	ax	;@0E6EC
	call	NEW_MEMORY_OPERAND	;@0E6ED
	pop	ax	;@0E6F0
@@1:	push	ax	;@0E6F1
	call	TYPE_OPERAND	;@0E6F2
	pop	dx	;@0E6F5
	mov	es, dx	;@0E6F6
	and	ax, ax	;@0E6F8
	jne	@@2	;@0E6FA
	test	bl, 20h	;@0E6FC
	je	@@3	;@0E6FF
	mov	ax, di	;@0E701
	call	CHECK_LABEL_NAME	;@0E703
	jne	@@2	;@0E706
	push	ax	;@0E708
	push	bx	;@0E709
	call	DEFINE_HERE	;@0E70A
	pop	bx	;@0E70D
	pop	ax	;@0E70E
	call	DEBUG_TYPE	;@0E70F
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0E712
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@0E715
	call	NOTE_LABEL_DEFINED	;@0E719
@@2:	jmp	END_OF_STATEMENT	;@0E71C
@@3:	mov	cx, 42h	;@0E71F
	call	ERROR_REPORT	;@0E722
	jmp	END_OF_STATEMENT	;@0E725
@@4:	mov	cx, 49h	;@0E728
	jmp	ERROR_REPORT	;@0E72B
; DIR_SEGMENT: the SEGMENT directive.
DIR_SEGMENT:	call	DIRECTIVE_START	;@0E72E
	jne	DIR_SEGMENT_SKIP	;@0E731
	call	NEXT_TOKEN	;@0E733
	jne	@@1	;@0E736
	call	NOT_A_NAME	;@0E738
	je	@@1	;@0E73B
	add	si, 2	;@0E73D
	jmp	short SEGMENT_STATEMENT	;@0E740
@@1:	mov	cx, 4Ah	;@0E742
	call	ERROR_REPORT	;@0E745
	jmp	END_OF_STATEMENT	;@0E748
; DIR_SEGMENT_SKIP: skip the rest of the line: a jump island placed after DIR_SEGMENT.
DIR_SEGMENT_SKIP:	jmp	SKIP_REST_OF_LINE	;@0E74B
; SEGMENT_IN_TPASCAL: SEGMENT under the TPASCAL model (RADIX_AND_STACK_FLAGS bit 7): the warning
; "Directive ignored in Turbo Pascal model" (807Fh, when WARNING_FLAGS 4000h enables it), then its
; attributes as usual (SEGMENT_ATTRIBUTES). (formerly SEGMENT_IN_STRUC).
SEGMENT_IN_TPASCAL:	test	word ptr ds:[WARNING_FLAGS], 4000h	;@0E74E
	je	SEGMENT_ATTRIBUTES	;@0E754
	mov	cx, 807Fh	;@0E756
	push	dx	;@0E759
	call	ERROR_REPORT	;@0E75A
	pop	dx	;@0E75D
	jmp	short SEGMENT_ATTRIBUTES	;@0E75E
; NAMED_SEGMENT: name SEGMENT attributes: the SEGMENT directive with its name first
; (SEGMENT_STATEMENT).
NAMED_SEGMENT:	call	DIRECTIVE_START	;@0E760
	jne	DIR_SEGMENT_SKIP	;@0E763
	call	NAME_SYMBOL	;@0E765
; SEGMENT_STATEMENT, ENDS_STATEMENT: name SEGMENT attributes, and name ENDS.
SEGMENT_STATEMENT:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0E768
	jne	SEGMENT_IN_TPASCAL	;@0E76D
; SEGMENT_ATTRIBUTES: a SEGMENT statement's attributes, each through the table at 2024h.
SEGMENT_ATTRIBUTES:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0E76F
	je	@@1	;@0E774
	mov	cx, 49h	;@0E776
	jmp	ERROR_REPORT	;@0E779
@@1:	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx	;@0E77C
	mov	ax, dx	;@0E780
	call	IS_SEGMENT	;@0E782
	jne	@@2	;@0E785
	mov	es, dx	;@0E787
	call	SEGMENT_FIELDS	;@0E789
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0FFh	;@0E78C
	mov	word ptr ds:[SEGMENT_CLASS_NAME], di	;@0E791
	mov	byte ptr ds:[SEGMENT_ATTR_FLAGS], cl	;@0E795
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], ax	;@0E799
	jmp	short @@3	;@0E79C
@@2:	xor	ax, ax	;@0E79E
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], al	;@0E7A0
	mov	word ptr ds:[SEGMENT_CLASS_NAME], ax	;@0E7A3
	mov	byte ptr ds:[SEGMENT_ATTR_FLAGS], 60h	;@0E7A6
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], 0	;@0E7AB
	test	word ptr ds:[MODE_FLAGS], 8	;@0E7B1
	je	@@3	;@0E7B7
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0E7B9
	jne	@@3	;@0E7BF
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 1	;@0E7C1
@@3:	call	NEXT_TOKEN_RAW	;@0E7C6
	jne	@@10	;@0E7C9
	call	NOT_A_NAME_2	;@0E7CB
	jne	@@8	;@0E7CE
	add	si, 2	;@0E7D0
	mov	es, ax	;@0E7D3
	call	SYMBOL_NAME	;@0E7D5
	xor	ah, ah	;@0E7D8
	call	NUMBER_VALUE	;@0E7DA
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0E7DD
	jne	@@6	;@0E7E3
	add	bx, cx	;@0E7E5
	jcxz	@@7	;@0E7E7
@@4:	cmp	byte ptr [bx-1], 20h	;@0E7E9
	ja	@@5	;@0E7ED
	dec	bx	;@0E7EF
	loop	@@4	;@0E7F0
@@5:	sub	bx, cx	;@0E7F2
@@6:	jcxz	@@7	;@0E7F4
	call	FIND_SYMBOL_OR_NUMBER	;@0E7F6
	call	NAME_SYMBOL	;@0E7F9
	mov	word ptr ds:[SEGMENT_CLASS_NAME], dx	;@0E7FC
	jmp	@@3	;@0E800
@@7:	mov	word ptr ds:[SEGMENT_CLASS_NAME], cx	;@0E802
	jmp	@@3	;@0E806
@@8:	push	ss	;@0E808
	pop	es	;@0E809
	mov	di, SYM_DGROUP+2	;@0E80A
	mov	cx, 13h	;@0E80D
	repne scasw	;@0E810
	jne	@@9	;@0E812
	inc	cx	;@0E814
	mov	bx, 13h	;@0E815
	sub	bx, cx	;@0E818
	add	si, 2	;@0E81A
	shl	bx, 1	;@0E81D
	call	word ptr [bx+SEGMENT_ATTR_HANDLERS]	;@0E81F
	jmp	@@3	;@0E823
@@9:	mov	cx, 102Fh	;@0E825
	mov	di, ax	;@0E828
	call	ERROR_REPORT	;@0E82A
	add	si, 2	;@0E82D
	jmp	@@3	;@0E830
@@10:	call	DEFINE_AND_OPEN_SEGMENT	;@0E832
	jmp	UPDATE_SEGMENT_EQUATES	;@0E835
; SEGATTR_BYTE: the SEGMENT attribute BYTE.
SEGATTR_BYTE:	mov	al, 20h	;@0E838
	jmp	short SET_SEGMENT_ALIGN_BITS	;@0E83A
; SEGATTR_WORD: the SEGMENT attribute WORD.
SEGATTR_WORD:	mov	al, 40h	;@0E83C
	jmp	short SET_SEGMENT_ALIGN_BITS	;@0E83E
; SEGATTR_DWORD: the SEGMENT attribute DWORD.
SEGATTR_DWORD:	mov	al, 0A0h	;@0E840
	jmp	short SET_SEGMENT_ALIGN_BITS	;@0E842
; SEGATTR_PARA: the SEGMENT attribute PARA.
SEGATTR_PARA:	mov	al, 60h	;@0E844
	jmp	short SET_SEGMENT_ALIGN_BITS	;@0E846
; SEGATTR_PAGE: the SEGMENT attribute PAGE.
SEGATTR_PAGE:	mov	al, 80h	;@0E848
	jmp	short SET_SEGMENT_ALIGN_BITS	;@0E84A
; SEGATTR_MEMPAGE: the SEGMENT attribute MEMPAGE.
SEGATTR_MEMPAGE:	mov	al, 0C0h	;@0E84C
; SET_SEGMENT_ALIGN_BITS: a segment attribute that sets the alignment, bits 5-7 of
; SEGMENT_ATTR_FLAGS (AL: BYTE 20h, WORD 40h, PARA 60h, PAGE 80h, DWORD 0A0h, MEMPAGE 0C0h),
; clearing SEGMENT_FRAME_ACCESS if no alignment was set yet.
SET_SEGMENT_ALIGN_BITS:	test	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E0h	;@0E84E
	jne	@@1	;@0E853
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], 0	;@0E855
@@1:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 1Fh	;@0E85B
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], al	;@0E860
	ret	;@0E864
; SEGATTR_PRIVATE: the SEGMENT attribute PRIVATE.
SEGATTR_PRIVATE:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h	;@0E865
	ret	;@0E86A
; SEGATTR_MEMORY: the SEGMENT attribute MEMORY.
SEGATTR_MEMORY:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h	;@0E86B
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 4	;@0E870
	ret	;@0E875
; SEGATTR_PUBLIC: the SEGMENT attribute PUBLIC.
SEGATTR_PUBLIC:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h	;@0E876
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 8	;@0E87B
	ret	;@0E880
; SEGATTR_STACK: the SEGMENT attribute STACK.
SEGATTR_STACK:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h	;@0E881
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 14h	;@0E886
	ret	;@0E88B
; SEGATTR_COMMON: the SEGMENT attribute COMMON.
SEGATTR_COMMON:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h	;@0E88C
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 18h	;@0E891
	ret	;@0E896
; SEGATTR_AT: the SEGMENT attribute AT.
SEGATTR_AT:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 3	;@0E897
	call	PARSE_VALUE	;@0E89C
	and	cx, cx	;@0E89F
	jne	@@2	;@0E8A1
	test	byte ptr ds:[SEGMENT_ATTR_FLAGS], 2	;@0E8A3
	jne	@@1	;@0E8A8
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], ax	;@0E8AA
@@1:	xor	al, al	;@0E8AD
	ret	;@0E8AF
@@2:	mov	cx, 87h	;@0E8B0
	call	ERROR_REPORT	;@0E8B3
	jmp	@@1	;@0E8B6
; SEGATTR_USE16: the SEGMENT attribute USE16.
SEGATTR_USE16:	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0FFh	;@0E8B8
	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0FEh	;@0E8BD
	ret	;@0E8C2
; SEGATTR_USE32: the SEGMENT attribute USE32.
SEGATTR_USE32:	test	word ptr ds:[MODE_FLAGS], 8	;@0E8C3
	je	@@2	;@0E8C9
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0FFh	;@0E8CB
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 1	;@0E8D0
	test	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E0h	;@0E8D5
	jne	@@1	;@0E8DA
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 60h	;@0E8DC
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], 0	;@0E8E1
@@1:	or	word ptr ds:[SEGMENT_FRAME_ACCESS], 4	;@0E8E7
	ret	;@0E8EC
@@2:	mov	cx, 7Eh	;@0E8ED
	jmp	ERROR_REPORT	;@0E8F0
; SEGATTR_VIRTUAL: the SEGMENT attribute VIRTUAL.
SEGATTR_VIRTUAL:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0E8F3
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], ax	;@0E8F6
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 2	;@0E8F9
	ret	;@0E8FE
; SEGATTR_READONLY: the SEGMENT attribute READONLY.
SEGATTR_READONLY:	mov	al, 0	;@0E8FF
	jmp	short SET_SEGMENT_ACCESS_BITS	;@0E901
; SEGATTR_EXECONLY: the SEGMENT attribute EXECONLY.
SEGATTR_EXECONLY:	mov	al, 1	;@0E903
	jmp	short SET_SEGMENT_ACCESS_BITS	;@0E905
; SEGATTR_EXECREAD: the SEGMENT attribute EXECREAD.
SEGATTR_EXECREAD:	mov	al, 2	;@0E907
	jmp	short SET_SEGMENT_ACCESS_BITS	;@0E909
; SEGATTR_READWRITE: the SEGMENT attribute READWRITE.
SEGATTR_READWRITE:	mov	al, 3	;@0E90B
; SET_SEGMENT_ACCESS_BITS: a segment attribute that sets the access type (AL: READONLY 0, EXECONLY
; 1, EXECREAD 2, READWRITE 3) in the low bits of SEGMENT_FRAME_ACCESS, with bit 2; PARA alignment
; first if none was given.
SET_SEGMENT_ACCESS_BITS:	test	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E0h	;@0E90D
	jne	@@1	;@0E912
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 60h	;@0E914
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], 0	;@0E919
@@1:	xor	ah, ah	;@0E91F
	and	word ptr ds:[SEGMENT_FRAME_ACCESS], -4	;@0E921
	or	ax, 4	;@0E926
	or	word ptr ds:[SEGMENT_FRAME_ACCESS], ax	;@0E929
	ret	;@0E92D
; DEFINE_AND_OPEN_SEGMENT: the end of SEGMENT (and of the simplified segment directives):
; "Assuming segment is 32-bit" (8073h) for a new segment under .386 in MASM mode without USE16 or
; USE32 (SEGMENT_USE_GIVEN 0), when that warning is on (WARNING_FLAGS 40h); then, if
; CHECK_SEGMENT_NAME accepts [STATEMENT_NAME_SYMBOL], the segment defined with the collected class
; (SEGMENT_CLASS_NAME), attributes (SEGMENT_ATTR_FLAGS, SEGMENT_USE_GIVEN) and frame/access
; (SEGMENT_FRAME_ACCESS) (DEFINE_SEGMENT) and made current (SWITCH_SEGMENT). (formerly
; WARN_ASSUME_32BIT).
DEFINE_AND_OPEN_SEGMENT:	test	word ptr ds:[MODE_FLAGS], 8	;@0E92E
	je	@@1	;@0E934
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0E936
	jne	@@1	;@0E93C
	cmp	byte ptr ds:[SEGMENT_USE_GIVEN], 0	;@0E93E
	jne	@@1	;@0E943
	test	word ptr ds:[WARNING_FLAGS], 40h	;@0E945
	je	@@1	;@0E94B
	mov	cx, 8073h	;@0E94D
	call	ERROR_REPORT	;@0E950
@@1:	mov	es, word ptr ds:[STATEMENT_NAME_SYMBOL]	;@0E953
	call	CHECK_SEGMENT_NAME	;@0E957
	jne	@@2	;@0E95A
	mov	ax, word ptr ds:[SEGMENT_CLASS_NAME]	;@0E95C
	call	XREF_DEF_IF_LISTING	;@0E95F
	mov	bl, byte ptr ds:[SEGMENT_ATTR_FLAGS]	;@0E962
	mov	bh, byte ptr ds:[SEGMENT_USE_GIVEN]	;@0E966
	mov	di, word ptr ds:[SEGMENT_FRAME_ACCESS]	;@0E96A
	call	DEFINE_SEGMENT	;@0E96E
	mov	ax, word ptr ds:[STATEMENT_NAME_SYMBOL]	;@0E971
	jmp	SWITCH_SEGMENT	;@0E974
@@2:	ret	;@0E977
; DIR_ENDS: the ENDS directive.
DIR_ENDS:	call	DIRECTIVE_START	;@0E978
	jne	CHECK_ENDS_STRUCTURE_SKIP	;@0E97B
	call	NEXT_TOKEN	;@0E97D
	jne	@@1	;@0E980
	add	si, 2	;@0E982
	jmp	short CHECK_ENDS_MATCH	;@0E985
@@1:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0E987
	je	ENDS_CLOSE_SEGMENT	;@0E98C
	jmp	short ENDS_CLOSE_STRUCTURE	;@0E98E
; ENDS_STATEMENT: name ENDS: the ENDS directive with its name first (CHECK_ENDS_MATCH).
ENDS_STATEMENT:	call	DIRECTIVE_START	;@0E990
	jne	CHECK_ENDS_STRUCTURE_SKIP	;@0E993
	call	NAME_SYMBOL	;@0E995
; CHECK_ENDS_MATCH, CHECK_ENDS_STRUCTURE: ENDS's name must be the open segment's (or
; structure's): else "Unmatched ENDS".
CHECK_ENDS_MATCH:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0E998
	jne	CHECK_ENDS_STRUCTURE	;@0E99D
	cmp	dx, word ptr ds:[CURRENT_SEGMENT]	;@0E99F
	je	ENDS_CLOSE_SEGMENT	;@0E9A3
	mov	cx, 902Eh	;@0E9A5
	mov	di, dx	;@0E9A8
	call	ERROR_REPORT	;@0E9AA
; ENDS_CLOSE_SEGMENT, ENDS_CLOSE_STRUCTURE: ENDS's end: the segment closed, or the structure's
; definition finished.
ENDS_CLOSE_SEGMENT:	call	CLOSE_SEGMENT	;@0E9AD
	call	UPDATE_SEGMENT_EQUATES	;@0E9B0
	jmp	END_OF_STATEMENT	;@0E9B3
CHECK_ENDS_STRUCTURE:	cmp	dx, word ptr ds:[CURRENT_STRUCTURE]	;@0E9B6
	je	ENDS_CLOSE_STRUCTURE	;@0E9BA
	mov	cx, 902Eh	;@0E9BC
	mov	di, dx	;@0E9BF
	call	ERROR_REPORT	;@0E9C1
ENDS_CLOSE_STRUCTURE:	call	FINISH_STRUCTURE	;@0E9C4
	jmp	END_OF_STATEMENT	;@0E9C7
; CHECK_ENDS_STRUCTURE_SKIP: skip the rest of the line: a jump island placed after CHECK_ENDS_STRUCTURE.
CHECK_ENDS_STRUCTURE_SKIP:	jmp	SKIP_REST_OF_LINE	;@0E9CA
; DIR_RECORD: the RECORD directive.
DIR_RECORD:	call	DIRECTIVE_START	;@0E9CD
	jne	@@1	;@0E9D0
	call	NEXT_TOKEN	;@0E9D2
	jne	@@4	;@0E9D5
	call	NOT_A_NAME	;@0E9D7
	je	@@4	;@0E9DA
	mov	dx, ax	;@0E9DC
	add	si, 2	;@0E9DE
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0E9E1
	jne	@@2	;@0E9E7
	mov	cx, 6Fh	;@0E9E9
	call	ERROR_REPORT	;@0E9EC
	jmp	END_OF_STATEMENT	;@0E9EF
@@1:	jmp	SKIP_REST_OF_LINE	;@0E9F2
; NAMED_RECORD: name RECORD.
NAMED_RECORD	label	near
	call	DIRECTIVE_START	;@0E9F5
	jne	@@1	;@0E9F8
@@2:	call	NAME_SYMBOL	;@0E9FA
	push	dx	;@0E9FD
	mov	es, dx	;@0E9FE
	call	CHECK_RECORD_NAME	;@0EA00
	jne	@@3	;@0EA03
	call	XREF_DEF_IF_LISTING	;@0EA05
	call	DEFINE_RECORD_SYMBOL_2	;@0EA08
	mov	word ptr ds:[MACRO_BLOCK], es	;@0EA0B
	mov	word ptr ds:[RECORD_WIDTH], 0	;@0EA0F
	push	es	;@0EA15
	mov	bx, offset RECORD_FIELD	;@0EA16
	call	PARSE_LIST	;@0EA19
	pop	es	;@0EA1C
	mov	ax, word ptr ds:[RECORD_WIDTH]	;@0EA1D
	pop	dx	;@0EA20
	call	SET_RECORD_WIDTH	;@0EA21
	jmp	END_OF_STATEMENT	;@0EA24
@@3:	pop	dx	;@0EA27
	ret	;@0EA28
@@4:	mov	cx, 4Ah	;@0EA29
	call	ERROR_REPORT	;@0EA2C
	jmp	END_OF_STATEMENT	;@0EA2F
; RECORD_FIELD: one field of a RECORD (PARSE_LIST's item routine, BX 0EA32h): name:width[=value];
; "Need colon" without the colon; "Record field too large" (width 0) when the fields' total passes
; 32 bits or the width's upper word (PARSE_VALUE's CX, nonzero only under .386 or Ideal) is not
; zero; the field defined and added to the record ([MACRO_BLOCK]) at bit RECORD_WIDTH. Zero flag
; clear when there is no name.
RECORD_FIELD:	call	NEXT_TOKEN	;@0EA32
	jne	@@2	;@0EA35
	mov	ax, dx	;@0EA37
	call	NOT_A_NAME	;@0EA39
	je	@@1	;@0EA3C
	add	si, 2	;@0EA3E
	mov	word ptr ds:[RECORD_FIELD_NAME], ax	;@0EA41
	mov	ax, word ptr ds:[RECORD_WIDTH]	;@0EA44
	mov	word ptr ds:[RECORD_FIELD_BIT_POS], ax	;@0EA47
	call	NEXT_TOKEN	;@0EA4A
	jne	@@3	;@0EA4D
	cmp	ax, word ptr ds:[KW_COLON]	; ":"	;@0EA4F
	jne	@@3	;@0EA53
	add	si, 2	;@0EA55
	jmp	short @@4	;@0EA58
@@1:	xor	al, al	;@0EA5A
	dec	al	;@0EA5C
@@2:	ret	;@0EA5E
@@3:	mov	cx, 0Bh	;@0EA5F
	call	ERROR_REPORT	;@0EA62
@@4:	call	PARSE_VALUE	;@0EA65
	and	cx, cx	;@0EA68
	jne	@@5	;@0EA6A
	mov	cx, word ptr ds:[RECORD_WIDTH]	;@0EA6C
	add	cx, ax	;@0EA70
	jb	@@5	;@0EA72
	cmp	cx, 21h	;@0EA74
	jae	@@5	;@0EA77
	mov	word ptr ds:[RECORD_WIDTH], cx	;@0EA79
	mov	word ptr ds:[RECORD_FIELD_WIDTH], ax	;@0EA7D
	jmp	short @@6	;@0EA80
@@5:	mov	word ptr ds:[RECORD_FIELD_WIDTH], 0	;@0EA82
	mov	di, word ptr ds:[RECORD_FIELD_NAME]	;@0EA88
	mov	cx, 1057h	;@0EA8C
	call	ERROR_REPORT	;@0EA8F
@@6:	xor	ax, ax	;@0EA92
	mov	word ptr ds:[RECORD_FIELD_VALUE], ax	;@0EA94
	mov	word ptr ds:[RECORD_FIELD_VALUE+2], ax	;@0EA97
	call	NEXT_TOKEN	;@0EA9A
	jne	@@7	;@0EA9D
	cmp	ax, word ptr ds:[KW_EQUALS]	; "="	;@0EA9F
	jne	@@7	;@0EAA3
	add	si, 2	;@0EAA5
	call	PARSE_VALUE	;@0EAA8
	mov	word ptr ds:[RECORD_FIELD_VALUE], ax	;@0EAAB
	mov	word ptr ds:[RECORD_FIELD_VALUE+2], cx	;@0EAAE
@@7:	mov	es, word ptr ds:[RECORD_FIELD_NAME]	;@0EAB2
	call	CHECK_FIELD_NAME	;@0EAB6
	jne	@@8	;@0EAB9
	call	XREF_DEF_IF_LISTING	;@0EABB
	mov	dl, byte ptr ds:[RECORD_FIELD_BIT_POS]	;@0EABE
	mov	dh, byte ptr ds:[RECORD_FIELD_WIDTH]	;@0EAC2
	mov	ax, word ptr ds:[MACRO_BLOCK]	;@0EAC6
	call	DEFINE_RECORD_FIELD_2	;@0EAC9
	mov	es, word ptr ds:[MACRO_BLOCK]	;@0EACC
	mov	cx, word ptr ds:[RECORD_FIELD_VALUE]	;@0EAD0
	mov	di, word ptr ds:[RECORD_FIELD_VALUE+2]	;@0EAD4
	mov	ax, word ptr ds:[RECORD_FIELD_NAME]	;@0EAD8
	mov	bl, byte ptr ds:[RECORD_FIELD_WIDTH]	;@0EADB
	call	ADD_RECORD_FIELD	;@0EADF
@@8:	xor	al, al	;@0EAE2
	ret	;@0EAE4
; NAMED_STRUC, NAMED_UNION: name STRUC and name UNION (MASM's order; AL 1 for UNION), into
; OPEN_STRUCTURE.
NAMED_STRUC:	xor	al, al	;@0EAE5
	jmp	short @@1	;@0EAE7
NAMED_UNION	label	near
	mov	al, 1	;@0EAE9
@@1:	mov	byte ptr ds:[STRUC_KIND], al	;@0EAEB
	call	DIRECTIVE_START	;@0EAEE
	jne	DIR_STRUC_SKIP	;@0EAF1
	call	NAME_SYMBOL	;@0EAF3
	jmp	short OPEN_STRUCTURE	;@0EAF6
; DIR_STRUC, DIR_UNION: the STRUC and UNION directives (AL 1 for UNION).
DIR_STRUC:	xor	al, al	;@0EAF8
	jmp	short @@1	;@0EAFA
DIR_UNION	label	near
	mov	al, 1	;@0EAFC
@@1:	mov	byte ptr ds:[STRUC_KIND], al	;@0EAFE
	call	DIRECTIVE_START	;@0EB01
	jne	DIR_STRUC_SKIP	;@0EB04
	call	NEXT_TOKEN	;@0EB06
	jne	ERROR_NEEDS_NAME	;@0EB09
	call	NOT_A_NAME	;@0EB0B
	je	ERROR_NEEDS_NAME	;@0EB0E
	add	si, 2	;@0EB10
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0EB13
	jne	OPEN_STRUCTURE	;@0EB19
	mov	cx, 6Fh	;@0EB1B
	call	ERROR_REPORT	;@0EB1E
	jmp	END_OF_STATEMENT	;@0EB21
; OPEN_STRUCTURE: begin a structure or union definition (inside another one it is an error): its
; symbol, its debug type, its member list.
OPEN_STRUCTURE:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0EB24
	je	@@1	;@0EB29
	mov	cx, 49h	;@0EB2B
	call	ERROR_REPORT	;@0EB2E
	jmp	short STRUC_START_DATA	;@0EB31
@@1:	push	dx	;@0EB33
	mov	es, dx	;@0EB34
	call	CHECK_STRUC_NAME	;@0EB36
	pop	ax	;@0EB39
	jne	DIR_STRUC_SKIP	;@0EB3A
	mov	word ptr ds:[CURRENT_STRUCTURE], ax	;@0EB3C
	call	XREF_DEF_IF_LISTING	;@0EB3F
	call	STRUC_TYPE_ITEM	;@0EB42
	mov	bl, byte ptr ds:[STRUC_KIND]	;@0EB45
	call	PUSH_STRUCTURE	;@0EB49
	xor	ax, ax	;@0EB4C
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@0EB4E
	mov	word ptr ds:[LOCATION_COUNTER+2], ax	;@0EB51
	mov	word ptr ds:[UNION_START_LOCATION], ax	;@0EB54
	mov	word ptr ds:[UNION_START_LOCATION+2], ax	;@0EB57
	jmp	END_OF_STATEMENT	;@0EB5A
; DIR_STRUC_SKIP: skip the rest of the line: a jump island placed after DIR_STRUC.
DIR_STRUC_SKIP:	jmp	SKIP_REST_OF_LINE	;@0EB5D
; ERROR_NEEDS_NAME: "Declaration needs name", outside a structure definition.
ERROR_NEEDS_NAME:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0EB60
	jne	STRUC_START_DATA	;@0EB65
	mov	cx, 4Ah	;@0EB67
	call	ERROR_REPORT	;@0EB6A
	jmp	END_OF_STATEMENT	;@0EB6D
; STRUC_START_DATA: STRUC or UNION met inside a structure's definition (unnamed, or named after
; error 49h): a data entry of its kind (BL = STRUC_KIND [56E6h]: 0 STRUC, 1 UNION) in the
; structure at the location counter (NEW_DATA_HERE), opening the nested block.
STRUC_START_DATA:	mov	bl, byte ptr ds:[STRUC_KIND]	;@0EB70
	call	NEW_DATA_HERE	;@0EB74
	jmp	END_OF_STATEMENT	;@0EB77
; PARSE_VALUE, PARSE_COUNT: an operand that must be a number (or a positive count): "Need
; expression" when missing.
PARSE_VALUE:	call	PARSE_OPERAND	;@0EB7A
	je	@@1	;@0EB7D
	mov	cx, 2	;@0EB7F
	call	ERROR_REPORT	;@0EB82
	call	NEW_OPERAND	;@0EB85
@@1:	jmp	OPERAND_VALUE	;@0EB88
PARSE_COUNT:	call	PARSE_OPERAND	;@0EB8B
	je	@@1	;@0EB8E
	mov	cx, 2	;@0EB90
	call	ERROR_REPORT	;@0EB93
	call	NEW_OPERAND	;@0EB96
@@1:	jmp	OPERAND_COUNT	;@0EB99
; WARNING_CLASS: the warning class name after WARN or NOWARN (BRK, PRO, ICG, ...): AX its bit
; (WARNING_CLASS_BITS); AX 0FFFFh (every class) when no name follows; "Illegal warning ID" and AX
; 0 for an unknown name.
WARNING_CLASS:	call	NEXT_TOKEN	;@0EB9C
	jne	@@1	;@0EB9F
	add	si, 2	;@0EBA1
	mov	cx, ss	;@0EBA4
	mov	es, cx	;@0EBA6
	mov	di, SYM_DGROUP+48h	;@0EBA8
	mov	cx, 10h	;@0EBAB
	repne scasw	;@0EBAE
	jne	@@2	;@0EBB0
	mov	bx, 0Fh	;@0EBB2
	sub	bx, cx	;@0EBB5
	shl	bx, 1	;@0EBB7
	mov	ax, word ptr [bx+WARNING_CLASS_BITS]	;@0EBB9
	ret	;@0EBBD
@@1:	mov	ax, 0FFFFh	;@0EBBE
	ret	;@0EBC1
@@2:	mov	cx, 72h	;@0EBC2
	call	ERROR_REPORT	;@0EBC5
	xor	ax, ax	;@0EBC8
	ret	;@0EBCA
; UPDATE_SEGMENT_EQUATES: after a segment change: @curseg, and @WordSize ("2", or "4" in a USE32
; segment).
UPDATE_SEGMENT_EQUATES:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0EBCB
	and	ax, ax	;@0EBCE
	je	@@2	;@0EBD0
	mov	byte ptr ds:[WORDSIZE_TEXT], 32h	;@0EBD2
	call	SEGMENT_USE32_FLAG	;@0EBD7
	je	@@1	;@0EBDA
	mov	byte ptr ds:[WORDSIZE_TEXT], 34h	;@0EBDC
@@1:	mov	es, word ptr ds:[SYM_CURSEG]	; "@curseg"	;@0EBE1
	call	SET_TEXT_EQUATE	;@0EBE5
	mov	bx, WORDSIZE_TEXT	;@0EBE8
	mov	cx, 1	;@0EBEB
	call	ADD_SYMBOL_KIND_0B	;@0EBEE
	mov	es, word ptr ds:[SYM_WORDSIZE]	; "@WordSize"	;@0EBF1
	jmp	SET_TEXT_EQUATE	;@0EBF5
@@2:	ret	;@0EBF8
; PARSE_LIST: call the routine BX for each item of a comma-separated list; a missing item is
; "Missing term in list" in Ideal mode.
PARSE_LIST:	mov	word ptr ds:[LIST_ITEM_ROUTINE], bx	;@0EBF9
@@1:	call	word ptr ds:[LIST_ITEM_ROUTINE]	;@0EBFD
	je	@@2	;@0EC01
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0EC03
	je	@@3	;@0EC09
	mov	cx, 10h	;@0EC0B
	jmp	ERROR_REPORT	;@0EC0E
@@2:	call	NEXT_TOKEN	;@0EC11
	jne	@@3	;@0EC14
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0EC16
	jne	@@3	;@0EC1A
	add	si, 2	;@0EC1C
	jmp	@@1	;@0EC1F
@@3:	ret	;@0EC21
; PARSE_PROLOG_TYPE_TOKEN, PARSE_LANGUAGE_TOKEN: PARSE_PROLOG_TYPE and PARSE_LANGUAGE on the next
; token.
PARSE_PROLOG_TYPE_TOKEN:	mov	di, offset NEXT_TOKEN	;@0EC22
; PARSE_PROLOG_TYPE, PARSE_LANGUAGE, PARSE_LANG_MODIFIERS: an optional prolog type (NORMAL,
; WINDOWS, ODDNEAR, ODDFAR: [56DEh], default the model's) and an optional language (C, BASIC,
; FORTRAN, PASCAL, NOLANGUAGE, PROLOG: [56DDh], default the model's), each token read by the
; routine DI (NEXT_TOKEN for the _TOKEN entries, NEXT_TOKEN_1, NEXT_TOKEN_RAW's second half, for
; PARSE_LANG_MODIFIERS); zero flag when the keyword was there. PARSE_LANG_MODIFIERS then takes the
; name that follows: ITEM_NAME_TOKEN and ITEM_NAME_SYMBOL set, the name decorated for the language
; (DECORATE_PUBLIC_NAME), zero flag; without a name it goes back to its first token, which is
; taken as the name if it can be one, else zero flag clear.
PARSE_PROLOG_TYPE:	mov	al, byte ptr ds:[MODEL_PROLOG_TYPE]	;@0EC25
	mov	byte ptr ds:[PARSED_PROLOG_TYPE], al	;@0EC28
	call	di	;@0EC2B
	jne	@@1	;@0EC2D
	push	ds	;@0EC2F
	pop	es	;@0EC30
	mov	cx, 4	;@0EC31
	mov	di, SYM_DGROUP+74h	;@0EC34
	repne scasw	;@0EC37
	jne	@@1	;@0EC39
	neg	cx	;@0EC3B
	db	81h, 0C1h, 4, 0	; add cx, 4 (the word-immediate form, which TASM would shorten)	;@0EC3D
	dec	cx	;@0EC41
	mov	byte ptr ds:[PARSED_PROLOG_TYPE], cl	;@0EC42
	add	si, 2	;@0EC46
	xor	al, al	;@0EC49
@@1:	ret	;@0EC4B
PARSE_LANGUAGE_TOKEN:	mov	di, offset NEXT_TOKEN	;@0EC4C
PARSE_LANGUAGE:	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]	;@0EC4F
	and	al, 70h	;@0EC52
	mov	byte ptr ds:[PARSED_LANGUAGE], al	;@0EC54
	call	di	;@0EC57
	jne	@@1	;@0EC59
	push	ds	;@0EC5B
	pop	es	;@0EC5C
	mov	cx, 6	;@0EC5D
	mov	di, SYM_DGROUP+68h	;@0EC60
	repne scasw	;@0EC63
	jne	@@1	;@0EC65
	neg	cx	;@0EC67
	db	81h, 0C1h, 6, 0	; add cx, 6 (the word-immediate form, which TASM would shorten)	;@0EC69
	dec	cx	;@0EC6D
	mov	bx, cx	;@0EC6E
	mov	al, byte ptr [bx+LANGUAGE_CODES]	;@0EC70
	and	byte ptr ds:[PARSED_LANGUAGE], 8Fh	;@0EC74
	or	byte ptr ds:[PARSED_LANGUAGE], al	;@0EC79
	add	si, 2	;@0EC7D
	xor	al, al	;@0EC80
@@1:	ret	;@0EC82
PARSE_LANG_MODIFIERS:	push	si	;@0EC83
	mov	di, offset NEXT_TOKEN_1	;@0EC84
	call	TOKEN_POSITION	;@0EC87
	push	cx	;@0EC8A
	push	di	;@0EC8B
	call	PARSE_PROLOG_TYPE	;@0EC8C
	pop	di	;@0EC8F
	pop	cx	;@0EC90
	jne	@@1	;@0EC91
	call	TOKEN_POSITION	;@0EC93
@@1:	push	cx	;@0EC96
	push	di	;@0EC97
	call	PARSE_LANGUAGE	;@0EC98
	pop	di	;@0EC9B
	pop	cx	;@0EC9C
	jne	@@2	;@0EC9D
	call	TOKEN_POSITION	;@0EC9F
@@2:	push	cx	;@0ECA2
	call	di	;@0ECA3
	pop	cx	;@0ECA5
	pop	di	;@0ECA6
	jne	@@4	;@0ECA7
	call	NOT_A_NAME	;@0ECA9
	je	@@4	;@0ECAC
	mov	bl, byte ptr ds:[MODEL_AND_LANGUAGE]	;@0ECAE
	push	bx	;@0ECB2
	mov	bl, byte ptr ds:[PARSED_LANGUAGE]	;@0ECB3
	and	byte ptr ds:[MODEL_AND_LANGUAGE], 8Fh	;@0ECB7
	or	byte ptr ds:[MODEL_AND_LANGUAGE], bl	;@0ECBC
	call	DECORATE_PUBLIC_NAME	;@0ECC0
	pop	bx	;@0ECC3
	mov	byte ptr ds:[MODEL_AND_LANGUAGE], bl	;@0ECC4
@@3:	add	si, 2	;@0ECC8
	mov	word ptr ds:[ITEM_NAME_TOKEN], ax	;@0ECCB
	mov	word ptr ds:[ITEM_NAME_SYMBOL], dx	;@0ECCE
	xor	al, al	;@0ECD2
	ret	;@0ECD4
@@4:	mov	si, di	;@0ECD5
	call	NEXT_TOKEN_RAW	;@0ECD7
	call	NOT_A_NAME	;@0ECDA
	jne	@@3	;@0ECDD
	xor	al, al	;@0ECDF
	dec	al	;@0ECE1
	ret	;@0ECE3
; ERROR_FORWARD_REF_2: "Illegal forward reference" (the symbol at [56CAh]).
ERROR_FORWARD_REF_2:	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0	;@0ECE4
	mov	di, word ptr ds:[ITEM_TYPE_SYMBOL]	;@0ECE9
	mov	cx, 102Dh	;@0ECED
	call	ERROR_REPORT	;@0ECF0
	xor	al, al	;@0ECF3
	ret	;@0ECF5
; ITEM_SIZE: an ARG or LOCAL item's size: its count times its type's size (a byte argument takes a
; word).
ITEM_SIZE:	call	PARSE_NAME_TYPE	;@0ECF6
	jne	@@2	;@0ECF9
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]	;@0ECFB
	mov	cx, word ptr ds:[ITEM_TYPE_STRUC]	;@0ECFF
	and	bl, 0Fh	;@0ED03
	cmp	byte ptr ds:[ITEM_COUNT_GIVEN], 0	;@0ED06
	jne	@@1	;@0ED0B
	cmp	bl, 1	;@0ED0D
	jne	@@1	;@0ED10
	inc	byte ptr ds:[ITEM_COUNT]	;@0ED12
@@1:	call	TYPE_SIZE	;@0ED16
	mov	cx, dx	;@0ED19
	mov	bx, ax	;@0ED1B
	mov	ax, word ptr ds:[ITEM_COUNT]	;@0ED1D
	mov	di, word ptr ds:[ITEM_COUNT+2]	;@0ED20
	push	si	;@0ED24
	mov	si, ax	;@0ED25
	call	MUL_32_RESULT	;@0ED27
	pop	si	;@0ED2A
	xor	al, al	;@0ED2B
@@2:	ret	;@0ED2D
; DEFINE_FRAME_ITEM: define an ARG or LOCAL name at its frame offset ([56E2h]) from BP.
DEFINE_FRAME_ITEM:	call	@@1	;@0ED2E
	mov	cx, word ptr ds:[FRAME_OFFSET]	;@0ED31
	mov	dx, word ptr ds:[FRAME_OFFSET+2]	;@0ED35
	push	cx	;@0ED39
	push	dx	;@0ED3A
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]	;@0ED3B
	push	ax	;@0ED3E
	mov	es, ax	;@0ED3F
	mov	ax, cx	;@0ED41
	call	NOTE_FRAME_ITEM_DEFINED	;@0ED43
	pop	cx	;@0ED46
	pop	dx	;@0ED47
	pop	ax	;@0ED48
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]	;@0ED49
	mov	di, word ptr ds:[ITEM_TYPE_STRUC]	;@0ED4D
	jmp	FRAME_ITEM_OPERAND	;@0ED51
@@1:	mov	bl, byte ptr ds:[ITEM_PTR_KIND]	;@0ED54
	xor	bh, bh	;@0ED58
	shl	bx, 1	;@0ED5A
	call	word ptr [bx+FRAME_ITEM_HANDLERS]	;@0ED5C
	mov	ax, word ptr ds:[ITEM_COUNT]	;@0ED60
	mov	dx, word ptr ds:[ITEM_COUNT+2]	;@0ED63
	cmp	ax, 1	;@0ED67
	jne	@@2	;@0ED6A
	and	dx, dx	;@0ED6C
	jne	@@2	;@0ED6E
	ret	;@0ED70
@@2:	push	ax	;@0ED71
	push	bx	;@0ED72
	push	dx	;@0ED73
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]	;@0ED74
	mov	cx, word ptr ds:[ITEM_TYPE_STRUC]	;@0ED78
	and	bl, 0Fh	;@0ED7C
	call	TYPE_SIZE	;@0ED7F
	pop	cx	;@0ED82
	pop	bx	;@0ED83
	pop	bp	;@0ED84
	jmp	NOTE_ARRAY_TYPE	;@0ED85
; NAMED_DEBUG_TYPE, NAMED_DEBUG_NEAR_PTR, NAMED_DEBUG_FAR_PTR, NAMED_DEBUG_NEAR32_PTR,
; NAMED_DEBUG_FAR32_PTR: the debug type index (BX) of an ARG or LOCAL item's type, picked by
; ITEM_PTR_KIND from the table at 1FFAh (FRAME_ITEM_HANDLERS) by DEFINE_FRAME_ITEM: the type
; itself (DEBUG_TYPE: ITEM_TYPE_CODE, ITEM_TYPE_STRUC), or a near, far, near 32-bit or far 48-bit
; pointer to ITEM_PTR_TARGET_TYPE (ITEM_PTR_TARGET_STRUC).
NAMED_DEBUG_TYPE:	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]	;@0ED88
	mov	ax, word ptr ds:[ITEM_TYPE_STRUC]	;@0ED8C
	jmp	DEBUG_TYPE	;@0ED8F
NAMED_DEBUG_NEAR_PTR:	mov	bl, byte ptr ds:[ITEM_PTR_TARGET_TYPE]	;@0ED92
	mov	ax, word ptr ds:[ITEM_PTR_TARGET_STRUC]	;@0ED96
	jmp	DEBUG_NEAR_PTR_TYPE	;@0ED99
NAMED_DEBUG_FAR_PTR:	mov	bl, byte ptr ds:[ITEM_PTR_TARGET_TYPE]	;@0ED9C
	mov	ax, word ptr ds:[ITEM_PTR_TARGET_STRUC]	;@0EDA0
	jmp	DEBUG_FAR_PTR_TYPE	;@0EDA3
NAMED_DEBUG_NEAR32_PTR:	mov	bl, byte ptr ds:[ITEM_PTR_TARGET_TYPE]	;@0EDA6
	mov	ax, word ptr ds:[ITEM_PTR_TARGET_STRUC]	;@0EDAA
	jmp	DEBUG_NEAR32_PTR_TYPE	;@0EDAD
NAMED_DEBUG_FAR32_PTR:	mov	bl, byte ptr ds:[ITEM_PTR_TARGET_TYPE]	;@0EDB0
	mov	ax, word ptr ds:[ITEM_PTR_TARGET_STRUC]	;@0EDB4
	jmp	DEBUG_FAR32_PTR_TYPE	;@0EDB7
; PARSE_NAME_TYPE, PARSE_COUNT_TYPE: an ARG, LOCAL, EXTRN or COMM item: its name, then [count]
; and :type (count 1 by default; the counts multiplied).
PARSE_NAME_TYPE:	call	NEXT_TOKEN_RAW	;@0EDBA
	jne	NAME_TYPE_DONE	;@0EDBD
	call	NOT_A_NAME	;@0EDBF
	je	@@1	;@0EDC2
	add	si, 2	;@0EDC4
	mov	word ptr ds:[ITEM_NAME_TOKEN], ax	;@0EDC7
	mov	word ptr ds:[ITEM_NAME_SYMBOL], dx	;@0EDCA
	jmp	short NAME_TYPE_COUNT	;@0EDCE
@@1:	xor	al, al	;@0EDD0
	dec	al	;@0EDD2
	ret	;@0EDD4
; NAME_TYPE_LANG, NAME_TYPE_COUNT, NAME_TYPE_DONE: PARSE_NAME_TYPE's parts: the language, the
; count and type, the end.
NAME_TYPE_LANG:	call	PARSE_LANG_MODIFIERS	;@0EDD5
	jne	NAME_TYPE_DONE	;@0EDD8
NAME_TYPE_COUNT:	call	PARSE_COUNT_TYPE	;@0EDDA
	jne	NAME_TYPE_DONE	;@0EDDD
	mov	cx, word ptr ds:[ITEM_BRACKET_COUNT]	;@0EDDF
	mov	di, word ptr ds:[ITEM_BRACKET_COUNT+2]	;@0EDE3
	mov	ax, word ptr ds:[ITEM_COUNT]	;@0EDE7
	mov	dx, word ptr ds:[ITEM_COUNT+2]	;@0EDEA
	call	MUL_CHECKED	;@0EDEE
	mov	ax, word ptr [bx]	;@0EDF1
	mov	word ptr ds:[ITEM_COUNT], ax	;@0EDF3
	mov	ax, word ptr [bx+2]	;@0EDF6
	mov	word ptr ds:[ITEM_COUNT+2], ax	;@0EDF9
	xor	al, al	;@0EDFC
NAME_TYPE_DONE:	ret	;@0EDFE
; COMM_ITEM_TYPE: a COMM item's language, NEAR or FAR, size and count.
COMM_ITEM_TYPE:	xor	al, al	;@0EDFF
	mov	byte ptr ds:[COMM_DISTANCE], al	;@0EE01
	call	PARSE_LANG_MODIFIERS	;@0EE04
	jne	NAME_TYPE_DONE	;@0EE07
	mov	ax, word ptr ds:[ITEM_NAME_TOKEN]	;@0EE09
	cmp	ax, word ptr ds:[KW_NEAR]	; "NEAR"	;@0EE0C
	je	@@1	;@0EE10
	mov	byte ptr ds:[COMM_DISTANCE], 8	;@0EE12
	cmp	ax, word ptr ds:[KW_FAR]	; "FAR"	;@0EE17
	je	@@1	;@0EE1B
	mov	bl, byte ptr ds:[MODEL_AND_LANGUAGE]	;@0EE1D
	and	bl, 8	;@0EE21
	mov	byte ptr ds:[COMM_DISTANCE], bl	;@0EE24
	jmp	short PARSE_COUNT_TYPE	;@0EE28
@@1:	call	PARSE_LANG_MODIFIERS	;@0EE2A
	je	PARSE_COUNT_TYPE	;@0EE2D
	mov	cx, 0Eh	;@0EE2F
	call	ERROR_REPORT	;@0EE32
	mov	word ptr ds:[ITEM_NAME_SYMBOL], 0	;@0EE35
PARSE_COUNT_TYPE:	mov	ax, 1	;@0EE3B
	mov	word ptr ds:[ITEM_COUNT], ax	;@0EE3E
	mov	word ptr ds:[ITEM_BRACKET_COUNT], ax	;@0EE41
	xor	ax, ax	;@0EE44
	mov	word ptr ds:[ITEM_COUNT+2], ax	;@0EE46
	mov	word ptr ds:[ITEM_BRACKET_COUNT+2], ax	;@0EE49
	mov	byte ptr ds:[ITEM_PTR_KIND], al	;@0EE4C
	mov	byte ptr ds:[ITEM_COUNT_GIVEN], al	;@0EE4F
	call	NEXT_TOKEN	;@0EE52
	jne	@@5	;@0EE55
	cmp	ax, word ptr ds:[KW_LBRACKET]	; "["	;@0EE57
	jne	@@4	;@0EE5B
	add	si, 2	;@0EE5D
	call	PARSE_OPERAND	;@0EE60
	je	@@1	;@0EE63
	mov	cx, 2	;@0EE65
	call	ERROR_REPORT	;@0EE68
	call	NEW_OPERAND	;@0EE6B
@@1:	call	OPERAND_VALUE	;@0EE6E
	mov	byte ptr ds:[ITEM_COUNT_GIVEN], 0FFh	;@0EE71
	mov	word ptr ds:[ITEM_BRACKET_COUNT], ax	;@0EE76
	mov	word ptr ds:[ITEM_BRACKET_COUNT+2], cx	;@0EE79
	call	NEXT_TOKEN	;@0EE7D
	jne	@@2	;@0EE80
	cmp	ax, word ptr ds:[KW_RBRACKET]	; "]"	;@0EE82
	je	@@3	;@0EE86
@@2:	mov	cx, 9	;@0EE88
	call	ERROR_REPORT	;@0EE8B
	jmp	short @@4	;@0EE8E
@@3:	add	si, 2	;@0EE90
	call	NEXT_TOKEN	;@0EE93
	jne	@@5	;@0EE96
@@4:	cmp	ax, word ptr ds:[KW_COLON]	; ":"	;@0EE98
	jne	@@5	;@0EE9C
	add	si, 2	;@0EE9E
	jmp	short @@7	;@0EEA1
@@5:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0EEA3
	jne	@@6	;@0EEA9
	call	@@23	;@0EEAB
	xor	ax, ax	;@0EEAE
	jmp	short @@9	;@0EEB0
@@6:	mov	cx, 0Bh	;@0EEB2
	call	ERROR_REPORT	;@0EEB5
@@7:	call	@@10	;@0EEB8
	call	NEXT_TOKEN	;@0EEBB
	jne	@@9	;@0EEBE
	cmp	ax, word ptr ds:[KW_COLON]	; ":"	;@0EEC0
	jne	@@9	;@0EEC4
	add	si, 2	;@0EEC6
	call	PARSE_OPERAND	;@0EEC9
	je	@@8	;@0EECC
	mov	cx, 2	;@0EECE
	call	ERROR_REPORT	;@0EED1
	call	NEW_OPERAND	;@0EED4
@@8:	call	OPERAND_VALUE	;@0EED7
	mov	word ptr ds:[ITEM_COUNT], ax	;@0EEDA
	mov	word ptr ds:[ITEM_COUNT+2], cx	;@0EEDD
	mov	byte ptr ds:[ITEM_COUNT_GIVEN], 0FFh	;@0EEE1
@@9:	xor	al, al	;@0EEE6
	ret	;@0EEE8
@@10:	call	NEXT_TOKEN	;@0EEE9
	jne	@@18	;@0EEEC
	cmp	ax, word ptr ds:[KW_NEAR]	; "NEAR"	;@0EEEE
	je	@@12	;@0EEF2
	cmp	ax, word ptr ds:[KW_FAR]	; "FAR"	;@0EEF4
	je	@@13	;@0EEF8
	cmp	ax, word ptr ds:[KW_ABS]	; "ABS"	;@0EEFA
	je	@@16	;@0EEFE
	cmp	ax, word ptr ds:[KW_PTR]	; "PTR"	;@0EF00
	je	@@19	;@0EF04
@@11:	call	TYPE_OR_NAME	;@0EF06
	jne	@@18	;@0EF09
	call	TYPE_OPERAND	;@0EF0B
	mov	byte ptr ds:[ITEM_TYPE_CODE], bl	;@0EF0E
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax	;@0EF12
	mov	word ptr ds:[ITEM_TYPE_STRUC], di	;@0EF15
	ret	;@0EF19
@@12:	xor	al, al	;@0EF1A
	jmp	short @@14	;@0EF1C
@@13:	mov	al, 8	;@0EF1E
@@14:	push	ax	;@0EF20
	add	si, 2	;@0EF21
	call	NEXT_TOKEN	;@0EF24
	jne	@@15	;@0EF27
	cmp	ax, word ptr ds:[KW_PTR]	; "PTR"	;@0EF29
	jne	@@15	;@0EF2D
	pop	ax	;@0EF2F
	jmp	short @@20	;@0EF30
@@15:	pop	ax	;@0EF32
	sub	si, 2	;@0EF33
	jmp	@@11	;@0EF36
@@16:	add	si, 2	;@0EF38
	xor	ax, ax	;@0EF3B
	mov	byte ptr ds:[ITEM_TYPE_CODE], al	;@0EF3D
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax	;@0EF40
	mov	word ptr ds:[ITEM_TYPE_STRUC], ax	;@0EF43
@@17:	ret	;@0EF46
@@18:	mov	cx, 7	;@0EF47
	call	ERROR_REPORT	;@0EF4A
	jmp	short @@23	;@0EF4D
@@19:	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]	;@0EF4F
	and	al, 8	;@0EF52
@@20:	add	si, 2	;@0EF54
	test	word ptr ds:[MODE_FLAGS], 8	;@0EF57
	jne	@@21	;@0EF5D
	mov	bx, 122h	;@0EF5F
	and	al, al	;@0EF62
	je	@@22	;@0EF64
	mov	bx, 223h	;@0EF66
	jmp	short @@22	;@0EF69
@@21:	mov	bx, 323h	;@0EF6B
	and	al, al	;@0EF6E
	je	@@22	;@0EF70
	mov	bx, 429h	;@0EF72
@@22:	mov	byte ptr ds:[ITEM_TYPE_CODE], bl	;@0EF75
	mov	byte ptr ds:[ITEM_PTR_KIND], bh	;@0EF79
	xor	ax, ax	;@0EF7D
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax	;@0EF7F
	mov	word ptr ds:[ITEM_TYPE_STRUC], ax	;@0EF82
	call	TYPE_OR_NAME	;@0EF85
	jne	@@17	;@0EF88
	call	TYPE_OPERAND	;@0EF8A
	mov	byte ptr ds:[ITEM_PTR_TARGET_TYPE], bl	;@0EF8D
	mov	word ptr ds:[ITEM_PTR_TARGET_STRUC], di	;@0EF91
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax	;@0EF95
	ret	;@0EF98
@@23:	mov	al, 22h	;@0EF99
	test	word ptr ds:[MODE_FLAGS], 8	;@0EF9B
	je	@@24	;@0EFA1
	mov	al, 23h	;@0EFA3
@@24:	mov	byte ptr ds:[ITEM_TYPE_CODE], al	;@0EFA5
	xor	ax, ax	;@0EFA8
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax	;@0EFAA
	mov	word ptr ds:[ITEM_TYPE_STRUC], ax	;@0EFAD
	ret	;@0EFB0
; NOTE_FRAME_NEEDED: inside a procedure (RADIX_AND_STACK_FLAGS bit 5) with a language
; (PROC_LANGUAGE_FLAGS bit 4), mark its entry code pending ([51A3h] bit 7, emitted later by
; EMIT_PENDING_PROLOG) only while nothing is recorded yet: argument size, local size and USES
; count all zero, so on the first ARG, LOCAL or USES, or at the end of a PROC line with a
; non-NORMAL prolog.
NOTE_FRAME_NEEDED:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 10h	;@0EFB1
	je	@@1	;@0EFB6
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 20h	;@0EFB8
	je	@@1	;@0EFBD
	mov	ax, word ptr ds:[PROC_ARG_SIZE]	;@0EFBF
	or	ax, word ptr ds:[PROC_ARG_SIZE+2]	;@0EFC2
	or	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@0EFC6
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]	;@0EFCA
	jne	@@1	;@0EFCE
	cmp	byte ptr ds:[USES_COUNT], 0	;@0EFD0
	jne	@@1	;@0EFD5
	or	byte ptr ds:[PROC_LANGUAGE_FLAGS], 80h	;@0EFD7
@@1:	ret	;@0EFDC
	db	0	; a 0 to an even address: TLINK's fill before a word-aligned segment piece, so likely a boundary of Borland's modules (inferred)	;@0EFDD
; ASSEMBLE_INIT: before each source file (M1's FAR_ASSEMBLE_INIT, ahead of that file's /i and /d
; options and ASSEMBLE): AX the version (TASM_VERSION), BX the hash table size, DI the banner, DH
; the INIT_MEMORY_FLAGS (bit 0: INIT_DATA_AREAS and 20A0h given to the heap first; bit 1: 20A8h
; given after the keywords are loaded). The state is cleared, every part of TASM started, and the
; keywords loaded: the 530 names of instructions and directives (2568h), then the other lists.
ASSEMBLE_INIT:	mov	word ptr ds:[TASM_VERSION], ax	;@0EFDE
	mov	byte ptr ds:[INIT_MEMORY_FLAGS], dh	;@0EFE1
	mov	byte ptr ds:[PASS_FLAGS], 0	;@0EFE5
	mov	word ptr ds:[HASH_TABLE_SIZE], bx	;@0EFEA
	xor	ax, ax	;@0EFEE
	mov	byte ptr ds:[LISTING_FILE_OPEN], al	;@0EFF0
	mov	byte ptr ds:[OBJ_FILE_OPEN], al	;@0EFF3
	mov	byte ptr ds:[FATAL_ERROR_CODE], al	;@0EFF6
	mov	byte ptr ds:[PASS_FLAGS], al	;@0EFF9
	mov	byte ptr ds:[TRIAL_PARSE_ACTIVE], al	;@0EFFC
	mov	byte ptr ds:[ERRORS_HELD_OFF], al	;@0EFFF
	mov	word ptr ds:[BANNER_STRING_PTR], di	;@0F002
	mov	byte ptr ds:[USED_386], al	;@0F006
	mov	byte ptr ds:[QDEBUG_MODULE_SET], al	;@0F009
	test	byte ptr ds:[INIT_MEMORY_FLAGS], 1	;@0F00C
	je	@@1	;@0F011
	mov	si, INIT_DATA_AREAS	;@0F013
	call	MEMORY_PARAGRAPHS	;@0F016
	mov	si, INIT_DATA_AREAS+8	;@0F019
	call	MEMORY_PARAGRAPHS	;@0F01C
@@1:	call	far ptr INCLUDE_PATHS_INIT	;@0F01F
	call	far ptr SOURCE_INIT	;@0F024
	call	far ptr SYMBOLS_INIT	;@0F029
	call	PASS_LIST_INIT	;@0F02E
	call	TOKENS_RESET	;@0F031
	call	PASS_STATE_INIT	;@0F034
	call	far ptr OBJ_INIT	;@0F037
	call	far ptr XREF_POOL_FORGET	;@0F03C
	call	far ptr ERRORS_INIT	;@0F041
	call	HOOK_DIVIDE	;@0F046
	call	OPERANDS_INIT	;@0F049
	mov	ax, word ptr ds:[HASH_TABLE_SIZE]	;@0F04C
	call	far ptr ALLOC_HASH_TABLE	;@0F04F
	mov	bx, STATEMENT_KEYWORDS	;@0F054
	mov	cx, 212h	;@0F057
	call	LOAD_KEYWORDS	;@0F05A
	mov	word ptr ds:[FIRST_KEYWORD_SYMBOL], ax	;@0F05D
	add	ax, 22h	;@0F060
	mov	word ptr ds:[IDEAL_FIRST_KEYWORD], ax	;@0F063
	call	REGISTERS_INIT	;@0F066
	mov	di, SYM_LT	;@0F069
	mov	bx, MACRO_KEYWORDS	;@0F06C
	mov	cx, 61h	;@0F06F
	xor	al, al	;@0F072
	call	FIND_KEYWORDS	;@0F074
	mov	di, SYM_DGROUP+7Ch	;@0F077
	mov	bx, NAMED_KEYWORDS	;@0F07A
	mov	cx, 53h	;@0F07D
	mov	al, 0FFh	;@0F080
	call	FIND_KEYWORDS	;@0F082
	test	byte ptr ds:[INIT_MEMORY_FLAGS], 2	;@0F085
	je	@@2	;@0F08A
	mov	si, INIT_DATA_AREAS+10h	;@0F08C
	jmp	MEMORY_PARAGRAPHS	;@0F08F
@@2:	ret	;@0F092
; ASSEMBLE_DONE: after assembling: the divide hook given back, the tables freed.
ASSEMBLE_DONE:	call	UNHOOK_DIVIDE	;@0F093
	call	far ptr FREE_HASH_TABLE	;@0F096
	call	far ptr CLOSE_ALL_SOURCES	;@0F09B
	ret	;@0F0A0
; RECLAIM_MEMORY, FREE_ALL_POOLS: when the heap runs out, give back the pools' unused space (one
; at a time, or all).
RECLAIM_MEMORY:	push	ax	;@0F0A1
	push	cx	;@0F0A2
	push	si	;@0F0A3
	push	di	;@0F0A4
	push	bp	;@0F0A5
	call	far ptr RECLAIM_SOURCE_BLOCK	;@0F0A6
	jae	@@1	;@0F0AB
	call	far ptr RECLAIM_SOURCE_POOL	;@0F0AD
	jae	@@1	;@0F0B2
	call	far ptr RECLAIM_SYMBOL_POOLS	;@0F0B4
	jae	@@1	;@0F0B9
	call	RECLAIM_PASS_BLOCK	;@0F0BB
	jae	@@1	;@0F0BE
	call	FREE_KEPT_OPERANDS	;@0F0C0
	jae	@@1	;@0F0C3
	call	far ptr OBJ_FREE_POOL	;@0F0C5
	jae	@@1	;@0F0CA
	call	far ptr XREF_POOL_FREE	;@0F0CC
@@1:	pop	bp	;@0F0D1
	pop	di	;@0F0D2
	pop	si	;@0F0D3
	pop	cx	;@0F0D4
	pop	ax	;@0F0D5
	retf	;@0F0D6
; ASSEMBLE: the assembly itself: the passes over the source (more when /m asks and the module
; is pass dependent), with the listing, the object file and the totals.
ASSEMBLE:	xor	al, al	;@0F0D7
	mov	byte ptr ds:[OBJ_FILE_OPEN], al	;@0F0D9
	mov	byte ptr ds:[LISTING_FILE_OPEN], al	;@0F0DC
	mov	byte ptr ds:[OBJ_FILE_WRITTEN], al	;@0F0DF
	mov	word ptr ds:[MODULE_NAME_PTR], cx	;@0F0E2
	mov	word ptr ds:[SOURCE_FILE_NAME_PTR], bx	;@0F0E6
	mov	word ptr ds:[OBJ_FILE_NAME_PTR], dx	;@0F0EA
	mov	word ptr ds:[LIST_FILE_NAME_PTR], si	;@0F0EE
	mov	word ptr ds:[XREF_FILE_NAME_PTR], di	;@0F0F2
	push	word ptr ds:[FATAL_EXIT_SP]	;@0F0F6
	push	cs	;@0F0FA
	call	@@5	;@0F0FB
	pop	word ptr ds:[FATAL_EXIT_SP]	;@0F0FE
	jb	@@1	;@0F102
	ret	;@0F104
@@1:	cmp	byte ptr ds:[OBJ_FILE_OPEN], 0	;@0F105
	je	@@2	;@0F10A
	call	far ptr FAR_OBJ_FILE_DONE	;@0F10C
@@2:	cmp	byte ptr ds:[LISTING_FILE_OPEN], 0	;@0F111
	je	@@3	;@0F116
	call	far ptr LIST_CLOSE	;@0F118
@@3:	cmp	byte ptr ds:[OBJ_FILE_WRITTEN], 0	;@0F11D
	je	@@4	;@0F122
	mov	dx, word ptr ds:[OBJ_FILE_NAME_PTR]	;@0F124
	call	far ptr DOS_DELETE	;@0F128
@@4:	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@0F12D
	stc	;@0F131
	retf	;@0F132
@@5:	mov	word ptr ds:[FATAL_EXIT_SP], sp	;@0F133
	mov	word ptr ds:[MAIN_SOURCE_HANDLE], 0	;@0F137
	mov	ax, word ptr ds:[MODE_FLAGS]	;@0F13D
	mov	word ptr ds:[START_PROCESSOR_FLAGS], ax	;@0F140
	mov	ax, word ptr ds:[WARNING_FLAGS]	;@0F143
	mov	word ptr ds:[START_WARNING_FLAGS], ax	;@0F146
	mov	ax, word ptr ds:[LISTING_FLAGS]	;@0F149
	mov	word ptr ds:[START_LIST_FLAGS], ax	;@0F14C
	call	FREE_PENDING_LISTS	;@0F14F
	call	PASS_STATE_INIT	;@0F152
	mov	ax, word ptr ds:[START_PROCESSOR_FLAGS]	;@0F155
	mov	word ptr ds:[MODE_FLAGS], ax	;@0F158
	call	SELECT_DISPATCHER	;@0F15B
	mov	ax, word ptr ds:[START_WARNING_FLAGS]	;@0F15E
	mov	word ptr ds:[WARNING_FLAGS], ax	;@0F161
	mov	ax, word ptr ds:[START_LIST_FLAGS]	;@0F164
	mov	word ptr ds:[LISTING_FLAGS], ax	;@0F167
	call	SET_DATE_TIME_EQUATES	;@0F16A
	mov	bx, word ptr ds:[SOURCE_FILE_NAME_PTR]	;@0F16D
	call	far ptr BEGIN_SOURCE_FILE	;@0F171
	mov	word ptr ds:[MAIN_SOURCE_HANDLE], ax	;@0F176
	xor	ax, ax	;@0F179
	mov	byte ptr ds:[LOCATION_CHANGED], al	;@0F17B
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED], al	;@0F17E
	dec	word ptr ds:[PASSES_LEFT]	;@0F181
@@6:	call	READ_SOURCE_LINE	;@0F185
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0F188
	mov	word ptr ds:[LINE_START_LOCATION], ax	;@0F18B
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@0F18E
	mov	word ptr ds:[LINE_START_LOCATION+2], ax	;@0F191
	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]	;@0F194
	mov	word ptr ds:[LINE_START_ANON_LABEL], ax	;@0F197
	xor	ax, ax	;@0F19A
	mov	byte ptr ds:[LINE_STATUS_FLAGS], al	;@0F19C
	mov	si, ax	;@0F19F
	call	word ptr ds:[STATEMENT_DISPATCHER]	;@0F1A1
	test	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0F1A5
	jne	@@9	;@0F1AA
@@7:	cmp	byte ptr ds:[END_SEEN], 0	;@0F1AC
	je	@@6	;@0F1B1
	call	CHECK_OPEN_BLOCKS	;@0F1B3
@@8:	or	byte ptr ds:[PASS_FLAGS], 2	;@0F1B6
	call	near ptr END_PASS_DATA_CHAINS	;@0F1BB
	call	far ptr FLUSH_ALL_SEGMENTS	;@0F1BE
	call	far ptr ERRORS_REWIND	;@0F1C3
	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0	;@0F1C8
	cmp	byte ptr ds:[ANOTHER_PASS_NEEDED], 0	;@0F1CD
	jne	@@11	;@0F1D2
	mov	si, offset ASSEMBLE_STATEMENT_2	;@0F1D4
	push	word ptr ds:[SOURCE_LINE_NUMBER]	;@0F1D7
	push	word ptr ds:[LINE_SOURCE]	;@0F1DB
	call	PASS_REPLAY_LIST	;@0F1DF
	pop	word ptr ds:[LINE_SOURCE]	;@0F1E2
	pop	word ptr ds:[SOURCE_LINE_NUMBER]	;@0F1E6
	call	far ptr FLUSH_ALL_SEGMENTS_2	;@0F1EA
	cmp	byte ptr ds:[LOCATION_CHANGED], 0	;@0F1EF
	je	@@10	;@0F1F4
	call	far ptr OBJ_NEXT_PASS	;@0F1F6
	call	far ptr DROP_PASS_ERRORS	;@0F1FB
	call	near ptr RESET_DATA_CHAINS	;@0F200
	and	byte ptr ds:[PASS_FLAGS], 0FDh	;@0F203
	or	byte ptr ds:[PASS_FLAGS], 4	;@0F208
	mov	byte ptr ds:[LOCATION_CHANGED], 0	;@0F20D
	dec	word ptr ds:[PASSES_LEFT]	;@0F212
	mov	dx, word ptr ds:[MAIN_SOURCE_HANDLE]	;@0F216
	mov	si, offset PASS_LINE_CALLBACK	;@0F21A
	mov	di, offset PASS_STOP_TEST	;@0F21D
	call	PASS_RUN	;@0F220
	jmp	@@8	;@0F223
@@9:	call	PASS_NOTE_LINE	;@0F225
	jmp	@@7	;@0F228
@@10:	and	byte ptr ds:[PASS_FLAGS], 0E3h	;@0F22A
	call	FOR_EACH_PUBLIC	;@0F22F
	call	FOR_EACH_REFERENCED	;@0F232
	and	byte ptr ds:[PASS_FLAGS], 0FDh	;@0F235
	jmp	@@16	;@0F23A
@@11:	call	far ptr FLUSH_ALL_SEGMENTS_2	;@0F23D
	test	word ptr ds:[WARNING_FLAGS], 80h	;@0F242
	je	@@12	;@0F248
	mov	cx, 808Bh	;@0F24A
	call	ERROR_REPORT	;@0F24D
@@12:	call	near ptr RESET_DATA_CHAINS	;@0F250
	call	far ptr OBJ_NEXT_PASS	;@0F253
	call	far ptr DROP_PASS_ERRORS	;@0F258
	mov	byte ptr ds:[PASS_FLAGS], 8	;@0F25D
	dec	word ptr ds:[PASSES_LEFT]	;@0F262
	mov	si, word ptr ds:[LIST_FILE_NAME_PTR]	;@0F266
	cmp	byte ptr [si], 0	;@0F26A
	je	@@13	;@0F26D
	or	byte ptr ds:[PASS_FLAGS], 10h	;@0F26F
	mov	di, word ptr ds:[SOURCE_FILE_NAME_PTR]	;@0F274
	mov	dx, word ptr ds:[LIST_FILE_NAME_PTR]	;@0F278
	mov	bx, word ptr ds:[BANNER_STRING_PTR]	;@0F27C
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0FFh	;@0F280
	call	far ptr LIST_INIT	;@0F285
	mov	si, offset LIST_ASSEMBLE_STATEMENT	;@0F28A
	mov	di, offset FINISH_LINE	;@0F28D
	jmp	short @@14	;@0F290
@@13:	mov	si, offset ASSEMBLE_STATEMENT	;@0F292
	mov	di, offset PASS_STOP_TEST	;@0F295
@@14:	mov	dx, word ptr ds:[MAIN_SOURCE_HANDLE]	;@0F298
	call	PASS_RUN_2	;@0F29C
	or	byte ptr ds:[PASS_FLAGS], 2	;@0F29F
	call	far ptr FLUSH_ALL_SEGMENTS	;@0F2A4
	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0	;@0F2A9
	call	far ptr FLUSH_ALL_SEGMENTS_2	;@0F2AE
	test	byte ptr ds:[PASS_FLAGS], 10h	;@0F2B3
	je	@@15	;@0F2B8
	call	far ptr LIST_TABLES	;@0F2BA
	xor	al, al	;@0F2BF
	mov	byte ptr ds:[PASS_FLAGS], al	;@0F2C1
	mov	byte ptr ds:[LISTING_FILE_OPEN], al	;@0F2C4
	mov	si, word ptr ds:[LIST_FILE_NAME_PTR]	;@0F2C7
	mov	byte ptr [si], al	;@0F2CB
@@15:	jmp	@@10	;@0F2CD
@@16:	mov	si, word ptr ds:[OBJ_FILE_NAME_PTR]	;@0F2D0
	cmp	byte ptr [si], 0	;@0F2D4
	je	@@17	;@0F2D7
	mov	dx, si	;@0F2D9
	mov	si, word ptr ds:[SOURCE_FILE_NAME_PTR]	;@0F2DB
	mov	bx, word ptr ds:[BANNER_STRING_PTR]	;@0F2DF
	mov	byte ptr ds:[OBJ_FILE_OPEN], 0FFh	;@0F2E3
	call	far ptr WRITE_OBJECT_MODULE	;@0F2E8
	mov	byte ptr ds:[OBJ_FILE_OPEN], 0	;@0F2ED
	mov	byte ptr ds:[OBJ_FILE_WRITTEN], 0FFh	;@0F2F2
@@17:	mov	si, word ptr ds:[LIST_FILE_NAME_PTR]	;@0F2F7
	cmp	byte ptr [si], 0	;@0F2FB
	je	@@18	;@0F2FE
	call	far ptr OBJ_FREE_ALL	;@0F300
	mov	byte ptr ds:[PASS_FLAGS], 11h	;@0F305
	mov	di, word ptr ds:[SOURCE_FILE_NAME_PTR]	;@0F30A
	mov	dx, word ptr ds:[LIST_FILE_NAME_PTR]	;@0F30E
	mov	bx, word ptr ds:[BANNER_STRING_PTR]	;@0F312
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0FFh	;@0F316
	call	far ptr LIST_INIT	;@0F31B
	call	near ptr END_PASS_DATA_CHAINS	;@0F320
	call	far ptr ERRORS_REWIND	;@0F323
	mov	dx, word ptr ds:[MAIN_SOURCE_HANDLE]	;@0F328
	mov	si, offset LIST_ASSEMBLE_STATEMENT	;@0F32C
	mov	di, offset FINISH_LINE	;@0F32F
	call	PASS_RUN_2	;@0F332
	call	far ptr LIST_TABLES	;@0F335
	xor	al, al	;@0F33A
	mov	byte ptr ds:[PASS_FLAGS], al	;@0F33C
	mov	byte ptr ds:[LISTING_FILE_OPEN], al	;@0F33F
@@18:	mov	si, word ptr ds:[XREF_FILE_NAME_PTR]	;@0F342
	cmp	byte ptr [si], 0	;@0F346
	je	@@19	;@0F349
	mov	dx, si	;@0F34B
	mov	si, word ptr ds:[MODULE_NAME_PTR]	;@0F34D
	mov	bx, word ptr ds:[BANNER_STRING_PTR]	;@0F351
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0FFh	;@0F355
	call	far ptr WRITE_XREF_FILE	;@0F35A
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0	;@0F35F
@@19:	clc	;@0F364
	retf	;@0F365
; PASS_LINE_CALLBACK, PASS_STOP_TEST: the routines ASSEMBLE gives PASS_RUN: a line assembled
; from its start (through [5734h]); zero flag when the pass goes on ([51A0h] clear).
PASS_LINE_CALLBACK:	xor	si, si	;@0F366
	jmp	word ptr ds:[STATEMENT_DISPATCHER]	;@0F368
PASS_STOP_TEST:	cmp	byte ptr ds:[END_SEEN], 0	;@0F36C
	ret	;@0F371
; ADD_INCLUDE_PATH_DX: ADD_INCLUDE_PATH for the name at DX.
ADD_INCLUDE_PATH_DX:	mov	bx, dx	;@0F372
	call	far ptr ADD_INCLUDE_PATH	;@0F374
	ret	;@0F379
; ASSEMBLE_LINE: tokenize and assemble the one line at ES:DI (a /d option's text, or one of the ??
; equates' EQU lines); a forward reference left unresolved is "Illegal forward reference".
ASSEMBLE_LINE:	call	SET_SOURCE_LINE	;@0F37A
	call	ASSEMBLE_STATEMENT	;@0F37D
	test	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0F380
	je	@@1	;@0F385
	mov	cx, 2Dh	;@0F387
	jmp	ERROR_REPORT	;@0F38A
@@1:	ret	;@0F38D
	call	far ptr SOURCE_FILE_LINE	;@0F38E
	call	far ptr SOURCE_CONTEXT_NAME
	ret
; FREE_ALL_POOLS: give back every pool's unused space (source, symbol, pass, operand,
; object)
; then AX = HEAP_FREE_PARAS.
FREE_ALL_POOLS:	call	far ptr RECLAIM_SOURCE_BLOCK	;@0F399
	jae	FREE_ALL_POOLS	;@0F39E
@@1:	call	far ptr RECLAIM_SOURCE_POOL	;@0F3A0
	jae	@@1	;@0F3A5
@@2:	call	far ptr RECLAIM_SYMBOL_POOLS	;@0F3A7
	jae	@@2	;@0F3AC
@@3:	call	RECLAIM_PASS_BLOCK	;@0F3AE
	jae	@@3	;@0F3B1
@@4:	call	FREE_KEPT_OPERANDS	;@0F3B3
	jae	@@4	;@0F3B6
@@5:	call	far ptr OBJ_FREE_POOL	;@0F3B8
	jae	@@5	;@0F3BD
	call	far ptr HEAP_FREE_PARAS	;@0F3BF
	ret	;@0F3C4
; SELECT_DISPATCHER: the statement dispatcher for the mode ([5734h]: STATEMENT_IDEAL at 0F77Fh in
; Ideal mode, else STATEMENT_MASM at 0F633h); for MASM mode also the dispatch limits: QUIRKS
; (MODE_FLAGS 2000h clear) gives MASM_KEYWORD_LIMIT 60h and NAMED_HANDLER_BASE 16h (else 64h,
; 17h), and MASM51 (4000h clear) the named-statement keyword table 5800h with 4 more entries (else
; 5808h) in NAMED_KEYWORD_TABLE and NAMED_KEYWORD_COUNT.
SELECT_DISPATCHER:	mov	ax, word ptr ds:[MODE_FLAGS]	;@0F3C5
	test	ax, 1000h	;@0F3C8
	jne	@@4	;@0F3CB
	mov	word ptr ds:[STATEMENT_DISPATCHER], offset STATEMENT_MASM	;@0F3CD
	test	ax, 2000h	;@0F3D3
	jne	@@2	;@0F3D6
	mov	word ptr ds:[MASM_KEYWORD_LIMIT], 60h	;@0F3D8
	mov	word ptr ds:[NAMED_HANDLER_BASE], 16h	;@0F3DE
	test	ax, 4000h	;@0F3E4
	je	@@1	;@0F3E7
	mov	word ptr ds:[NAMED_KEYWORD_TABLE], KW_COLON	;@0F3E9
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 13h	;@0F3EF
	ret	;@0F3F5
@@1:	mov	word ptr ds:[NAMED_KEYWORD_TABLE], SYM_DGROUP+7Ch	;@0F3F6
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 17h	;@0F3FC
	ret	;@0F402
@@2:	mov	word ptr ds:[MASM_KEYWORD_LIMIT], 64h	;@0F403
	mov	word ptr ds:[NAMED_HANDLER_BASE], 17h	;@0F409
	test	ax, 4000h	;@0F40F
	je	@@3	;@0F412
	mov	word ptr ds:[NAMED_KEYWORD_TABLE], KW_COLON	;@0F414
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 14h	;@0F41A
	ret	;@0F420
@@3:	mov	word ptr ds:[NAMED_KEYWORD_TABLE], SYM_DGROUP+7Ch	;@0F421
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 18h	;@0F427
	ret	;@0F42D
@@4:	mov	word ptr ds:[STATEMENT_DISPATCHER], offset STATEMENT_IDEAL	;@0F42E
	ret	;@0F434
; MEMORY_PARAGRAPHS: the whole paragraphs between two far pointers at SI given to the heap
; (FREE_BLOCK).
MEMORY_PARAGRAPHS:	mov	cl, 4	;@0F435
	mov	ax, word ptr [si]	;@0F437
	add	ax, 0Fh	;@0F439
	shr	ax, cl	;@0F43C
	add	ax, word ptr [si+2]	;@0F43E
	mov	dx, word ptr [si+4]	;@0F441
	shr	dx, cl	;@0F444
	add	dx, word ptr [si+6]	;@0F446
	sub	dx, ax	;@0F449
	jbe	@@1	;@0F44B
	call	far ptr FREE_BLOCK	;@0F44D
@@1:	ret	;@0F452
; SET_DATE_TIME_EQUATES: fill in the texts of ??date (DOS's date in the country's order), ??time
; (DOS's time), both with the country's separators, ??filename (the module name, blank-padded to
; 8) and ??version (TASM_VERSION); set @FileName (SET_TEXT_EQUATE, unless the name is empty) and
; @Cpu, then assemble the four EQU lines.
SET_DATE_TIME_EQUATES:	call	far ptr GET_DATE	;@0F453
	mov	byte ptr ds:[DATE_EQU_SEPARATOR1], al	;@0F458
	mov	byte ptr ds:[DATE_EQU_SEPARATOR2], al	;@0F45B
	mov	al, ch	;@0F45E
	call	@@5	;@0F460
	mov	word ptr ds:[DATE_TEXT], ax	;@0F463
	mov	al, cl	;@0F466
	call	@@5	;@0F468
	mov	word ptr ds:[DATE_EQU_FIELD2], ax	;@0F46B
	mov	al, dh	;@0F46E
	call	@@5	;@0F470
	mov	word ptr ds:[DATE_EQU_FIELD3], ax	;@0F473
	call	far ptr GET_TIME	;@0F476
	mov	byte ptr ds:[TIME_EQU_SEPARATOR1], al	;@0F47B
	mov	byte ptr ds:[TIME_EQU_SEPARATOR2], al	;@0F47E
	mov	al, ch	;@0F481
	call	@@5	;@0F483
	mov	word ptr ds:[TIME_EQU_HOURS], ax	;@0F486
	mov	al, cl	;@0F489
	call	@@5	;@0F48B
	mov	word ptr ds:[TIME_EQU_MINUTES], ax	;@0F48E
	mov	al, dh	;@0F491
	call	@@5	;@0F493
	mov	word ptr ds:[TIME_EQU_SECONDS], ax	;@0F496
	mov	di, FILENAME_EQU_NAME	;@0F499
	mov	si, word ptr ds:[MODULE_NAME_PTR]	;@0F49C
	mov	cx, 8	;@0F4A0
	xor	dx, dx	;@0F4A3
	push	ss	;@0F4A5
	pop	es	;@0F4A6
@@1:	lodsb	;@0F4A7
	and	al, al	;@0F4A8
	je	@@2	;@0F4AA
	stosb	;@0F4AC
	inc	dx	;@0F4AD
	loop	@@1	;@0F4AE
	jmp	short @@3	;@0F4B0
@@2:	mov	al, 20h	;@0F4B2
	rep stosb	;@0F4B4
@@3:	mov	bx, word ptr ds:[MODULE_NAME_PTR]	;@0F4B6
	mov	cx, dx	;@0F4BA
	jcxz	@@4	;@0F4BC
	call	FIND_SYMBOL_OR_NUMBER	;@0F4BE
	mov	es, word ptr ds:[SYM_FILENAME]	; "@FileName"	;@0F4C1
	mov	ax, dx	;@0F4C5
	call	SET_TEXT_EQUATE	;@0F4C7
@@4:	call	SET_CPU_EQUATE	;@0F4CA
	mov	al, byte ptr ds:[TASM_VERSION]	;@0F4CD
	call	@@5	;@0F4D0
	mov	word ptr ds:[VERSION_EQU_MINOR], ax	;@0F4D3
	mov	al, byte ptr ds:[TASM_VERSION+1]	;@0F4D6
	call	@@5	;@0F4D9
	mov	word ptr ds:[VERSION_EQU_MAJOR], ax	;@0F4DC
	push	ds	;@0F4DF
	pop	es	;@0F4E0
	mov	di, DATE_EQU_TEXT	;@0F4E1
	call	ASSEMBLE_LINE	;@0F4E4
	push	ds	;@0F4E7
	pop	es	;@0F4E8
	mov	di, TIME_EQU_TEXT	;@0F4E9
	call	ASSEMBLE_LINE	;@0F4EC
	push	ds	;@0F4EF
	pop	es	;@0F4F0
	mov	di, FILENAME_EQU_TEXT	;@0F4F1
	call	ASSEMBLE_LINE	;@0F4F4
	push	ds	;@0F4F7
	pop	es	;@0F4F8
	mov	di, VERSION_EQU_TEXT	;@0F4F9
	jmp	ASSEMBLE_LINE	;@0F4FC
@@5:	mov	ah, 2Fh	;@0F4FF
@@6:	inc	ah	;@0F501
	sub	al, 0Ah	;@0F503
	jae	@@6	;@0F505
	add	al, 3Ah	;@0F507
	xchg	al, ah	;@0F509
	ret	;@0F50B
; SET_CPU_EQUATE: @Cpu's value from the processor flags, as text.
SET_CPU_EQUATE:	mov	ax, word ptr ds:[MODE_FLAGS]	;@0F50C
	mov	cx, ax	;@0F50F
	and	ax, 0D9Eh	;@0F511
	or	al, 1	;@0F514
	mov	bx, CPU_EQU_VALUE_TEXT	;@0F516
	call	PUT_HEX_WORD_2	;@0F519
	mov	bx, CPU_EQU_VALUE_TEXT	;@0F51C
	mov	cx, 5	;@0F51F
	call	ADD_SYMBOL_KIND_0B	;@0F522
	mov	es, word ptr ds:[SYM_CPU]	; "@Cpu"	;@0F525
; SET_TEXT_EQUATE: make the symbol ES a text macro whose text is the one token AX (a symbol, its
; name the text: DGROUP for @data, the module name for @FileName, the digits for @Cpu and
; @CodeSize, ...), unless it is already something else.
SET_TEXT_EQUATE:	push	ax	;@0F529
	call	CHECK_TEXT_NAME	;@0F52A
	pop	ax	;@0F52D
	jne	@@1	;@0F52E
	call	XREF_DEF_IF_LISTING	;@0F530
	jmp	DEFINE_TEXT_SYMBOL	;@0F533
@@1:	ret	;@0F536
; PUT_HEX_WORD_2: AX in four hex digits at DS:[BX] (another copy).
PUT_HEX_WORD_2:	push	ax	;@0F537
	mov	al, ah	;@0F538
	call	@@1	;@0F53A
	pop	ax	;@0F53D
@@1:	mov	ah, al	;@0F53E
	mov	cl, 4	;@0F540
	shr	al, cl	;@0F542
	call	@@2	;@0F544
	mov	al, ah	;@0F547
	and	al, 0Fh	;@0F549
@@2:	add	al, 30h	;@0F54B
	cmp	al, 39h	;@0F54D
	jbe	@@3	;@0F54F
	add	al, 7	;@0F551
@@3:	mov	byte ptr [bx], al	;@0F553
	inc	bx	;@0F555
	ret	;@0F556
; NEXT_LINE: finish the last line (in the listing pass) and read the next.
NEXT_LINE:	test	byte ptr ds:[PASS_FLAGS], 10h	;@0F557
	jne	@@1	;@0F55C
	jmp	READ_SOURCE_LINE	;@0F55E
@@1:	call	FINISH_LINE	;@0F561
	call	READ_SOURCE_LINE	;@0F564
	push	si	;@0F567
	call	@@3	;@0F568
	pop	si	;@0F56B
	test	word ptr ds:[LISTING_FLAGS], 1	;@0F56C
	jne	@@2	;@0F572
	call	far ptr UNLIST_LINE	;@0F574
@@2:	ret	;@0F579
@@3:	mov	byte ptr ds:[LOCATION_LISTED], 0	;@0F57A
	push	si	;@0F57F
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@0F580
	mov	dx, word ptr ds:[LINE_SOURCE]	;@0F583
	call	far ptr SOURCE_FILE_LINE	;@0F587
	push	ax	;@0F58C
	call	far ptr SOURCE_CONTEXT_NAME	;@0F58D
	pop	ax	;@0F592
	call	far ptr LIST_LOCATION_RETF	;@0F593
	mov	dx, word ptr ds:[LINE_SOURCE]	;@0F598
	call	far ptr SOURCE_CONTEXT_NAME	;@0F59C
	pop	bx	;@0F5A1
	cmp	dl, 1	;@0F5A2
	jne	@@4	;@0F5A5
	call	far ptr LIST_TEXT	;@0F5A7
	call	far ptr FAR_SOURCE_DEPTH	;@0F5AC
	call	far ptr LIST_DEPTH	;@0F5B1
	test	word ptr ds:[LISTING_FLAGS], 8	;@0F5B6
	jne	@@5	;@0F5BC
	call	far ptr UNLIST_LINE	;@0F5BE
	ret	;@0F5C3
@@4:	call	far ptr LIST_TEXT	;@0F5C4
	call	far ptr FAR_SOURCE_DEPTH	;@0F5C9
	and	ax, ax	;@0F5CE
	je	@@5	;@0F5D0
	call	far ptr LIST_DEPTH	;@0F5D2
	test	word ptr ds:[LISTING_FLAGS], 4	;@0F5D7
	jne	@@5	;@0F5DD
	call	far ptr UNLIST_LINE	;@0F5DF
@@5:	ret	;@0F5E4
; LIST_ASSEMBLE_STATEMENT: the listing pass line routine: the line listed (@@3 above), then
; ASSEMBLE_STATEMENT.
LIST_ASSEMBLE_STATEMENT	equ	$	; equ $, not a label, to keep the @@ scope
	call	@@3	;@0F5E5
; ASSEMBLE_STATEMENT: assemble the tokenized line through the dispatcher.
ASSEMBLE_STATEMENT:	xor	ax, ax	;@0F5E8
	mov	byte ptr ds:[LINE_STATUS_FLAGS], al	;@0F5EA
	mov	si, ax	;@0F5ED
	jmp	word ptr ds:[STATEMENT_DISPATCHER]	;@0F5EF
	nop	;@0F5F3
; ASSEMBLE_STATEMENT_2: a copy of ASSEMBLE_STATEMENT, the line routine (PASS_RUN SI) of a pass that
; is not the listing pass.
ASSEMBLE_STATEMENT_2	equ	$	; equ $, not a label, to keep the @@ scope
	xor	ax, ax	;@0F5F4
	mov	byte ptr ds:[LINE_STATUS_FLAGS], al	;@0F5F6
	mov	si, ax	;@0F5F9
	jmp	word ptr ds:[STATEMENT_DISPATCHER]	;@0F5FB
; FINISH_LINE: after a line in the listing pass: its errors put in the listing
; (REPORT_ERRORS_HERE), its listing line written (LIST_SOURCE_LINE; a line of a context with DL
; bit 0 whose location was not listed is unlisted unless LISTING_FLAGS 20h); zero flag while END
; has not been seen. Also PASS_RUN_2's stop routine in the listing pass (DI 0F5FFh) and called by
; NEXT_LINE.
FINISH_LINE:	call	far ptr REPORT_ERRORS_HERE	;@0F5FF
	cmp	byte ptr ds:[LOCATION_LISTED], 0	;@0F604
	je	@@2	;@0F609
@@1:	call	far ptr FAR_LIST_SOURCE_LINE	;@0F60B
	cmp	byte ptr ds:[END_SEEN], 0	;@0F610
	ret	;@0F615
@@2:	test	word ptr ds:[LISTING_FLAGS], 20h	;@0F616
	jne	@@1	;@0F61C
	mov	dx, word ptr ds:[LINE_SOURCE]	;@0F61E
	call	far ptr SOURCE_CONTEXT_NAME	;@0F622
	test	dl, 1	;@0F627
	je	@@1	;@0F62A
	call	far ptr UNLIST_LINE	;@0F62C
	jmp	@@1	;@0F631
; STATEMENT_MASM at 0F633h and STATEMENT_IDEAL at 0F77Fh (decoded by tools/decode.py), the
; statement dispatchers that SELECT_DISPATCHER puts in [5734h] for the mode: a statement's keyword
; symbol, less the first keyword's segment ([572Eh]; Ideal mode [572Ch], past the 17 MASM-only
; ones), is twice its number, and picks its handler (DIR_..., INS_...) from the word table at
; DGROUP:2144h; the keywords whose symbols are in the table at 5800h go through 2114h.
STATEMENT_MASM	equ	$	; equ $, not a label, to keep the @@ scope
	call	RESET_OPERANDS	;@0F633
	call	TOKEN_POSITION	;@0F636
	push	cx	;@0F639
	call	NEXT_TOKEN_RAW_8	;@0F63A
	pop	cx	;@0F63D
	jne	@@5	;@0F63E
@@3:	mov	bx, ax	;@0F640
	add	si, 2	;@0F642
	and	ah, ah	;@0F645
	je	@@4	;@0F647
	mov	word ptr ds:[STATEMENT_NAME_POS], cx	;@0F649
	push	bx	;@0F64D
	push	dx	;@0F64E
	call	TOKEN_POSITION	;@0F64F
	mov	word ptr ds:[STATEMENT_RESTART_POS], cx	;@0F652
	call	NEXT_TOKEN_RAW_8	;@0F656
	mov	cx, ax	;@0F659
	mov	di, dx	;@0F65B
	pop	dx	;@0F65D
	pop	bx	;@0F65E
	jne	@@8	;@0F65F
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0F661
	jne	@@12	;@0F666
	mov	ax, bx	;@0F668
	sub	ax, word ptr ds:[FIRST_KEYWORD_SYMBOL]	;@0F66A
	jb	@@11	;@0F66E
	cmp	ax, word ptr ds:[MASM_KEYWORD_LIMIT]	;@0F670
	jae	@@11	;@0F674
	cmp	cx, word ptr ds:[KW_COLON]	; ":"	;@0F676
	je	@@12	;@0F67A
	cmp	cx, word ptr ds:[KW_EQUALS]	; "="	;@0F67C
	je	@@12	;@0F680
	jmp	short @@10	;@0F682
@@4:	jmp	@@20	;@0F684
@@5:	jmp	DIRECTIVE_START	;@0F687
@@6:	add	si, 2	;@0F68A
	jmp	near ptr NAMED_STRUC_OR_RECORD_DATA	;@0F68D
@@7:	jmp	near ptr STRUC_OR_RECORD_DATA	;@0F690
@@8:	mov	ax, dx	;@0F693
	call	IS_MACRO_WITH_BODY	;@0F695
	je	@@15	;@0F698
@@9:	mov	ax, dx	;@0F69A
	call	IS_RECORD_OR_STRUC	;@0F69C
	je	@@7	;@0F69F
	mov	ax, bx	;@0F6A1
	sub	ax, word ptr ds:[FIRST_KEYWORD_SYMBOL]	;@0F6A3
	jb	@@16	;@0F6A7
	cmp	ax, 424h	;@0F6A9
	jae	@@16	;@0F6AC
@@10:	mov	di, ax	;@0F6AE
	mov	es, bx	;@0F6B0
	call	NOTE_UNDEFINED_REF	;@0F6B2
	jmp	word ptr [di+STATEMENT_HANDLER_TABLE]	;@0F6B5
	ret	;@0F6B9
@@11:	mov	ax, dx	;@0F6BA
	call	IS_MACRO_WITH_BODY	;@0F6BC
	je	@@15	;@0F6BF
@@12:	mov	ax, di	;@0F6C1
	and	ah, ah	;@0F6C3
	je	@@13	;@0F6C5
	call	IS_RECORD_OR_STRUC	;@0F6C7
	je	@@6	;@0F6CA
@@13:	mov	ax, cx	;@0F6CC
	push	ss	;@0F6CE
	pop	es	;@0F6CF
	mov	di, word ptr ds:[NAMED_KEYWORD_TABLE]	;@0F6D0
	mov	cx, word ptr ds:[NAMED_KEYWORD_COUNT]	;@0F6D4
	repne scasw	;@0F6D8
	jne	@@9	;@0F6DA
	add	si, 2	;@0F6DC
	mov	di, word ptr ds:[NAMED_HANDLER_BASE]	;@0F6DF
	sub	di, cx	;@0F6E3
	shl	di, 1	;@0F6E5
	jmp	word ptr [di+NAMED_STATEMENT_TABLE]	;@0F6E7
@@14:	ret	;@0F6EB
@@15:	cmp	cx, word ptr ds:[SYM_MACRO]	; "MACRO"	;@0F6EC
	je	@@12	;@0F6F0
	test	byte ptr ds:[PASS_FLAGS], 2	;@0F6F2
	jne	@@14	;@0F6F7
	mov	bx, dx	;@0F6F9
	call	DIRECTIVE_START	;@0F6FB
	jne	@@14	;@0F6FE
	call	XREF_NOTE_USE	;@0F700
	call	RESTART_STATEMENT	;@0F703
	mov	byte ptr ds:[LOCATION_LISTED], 0FFh	;@0F706
	mov	ax, dx	;@0F70B
	jmp	near ptr START_MACRO_BODY	;@0F70D
@@16:	call	DIRECTIVE_START	;@0F710
	jne	@@19	;@0F713
	mov	ax, dx	;@0F715
	call	near ptr IS_TEXT_OR_ALIAS	;@0F717
	jne	@@17	;@0F71A
	call	RESTART_STATEMENT	;@0F71C
	sub	si, 2	;@0F71F
	call	NEXT_TOKEN	;@0F722
	jne	@@19	;@0F725
	call	near ptr RESTART_AT_STATEMENT_NAME	;@0F727
	call	TOKEN_POSITION	;@0F72A
	push	cx	;@0F72D
	call	NEXT_TOKEN	;@0F72E
	pop	cx	;@0F731
	jmp	@@3	;@0F732
@@17:	call	NEXT_TOKEN_RAW_8	;@0F735
	jne	@@18	;@0F738
	and	ah, ah	;@0F73A
	je	@@18	;@0F73C
	mov	ax, dx	;@0F73E
	call	IS_TEXT_MACRO	;@0F740
	jne	@@18	;@0F743
	call	RESTART_STATEMENT	;@0F745
	call	NEXT_TOKEN	;@0F748
	sub	si, 2	;@0F74B
	call	near ptr RESTART_AT_STATEMENT_NAME	;@0F74E
	call	TOKEN_POSITION	;@0F751
	push	cx	;@0F754
	call	NEXT_TOKEN_RAW	;@0F755
	pop	cx	;@0F758
	jmp	@@3	;@0F759
@@18:	push	ax	;@0F75C
	sub	si, 2	;@0F75D
	call	NEXT_TOKEN_RAW_8	;@0F760
	pop	cx	;@0F763
	mov	ax, dx	;@0F764
	call	IS_MACRO_WITH_BODY	;@0F766
	je	@@15	;@0F769
	mov	es, ax	;@0F76B
	jmp	@@29	;@0F76D
@@19:	jmp	SKIP_REST_OF_LINE	;@0F770
@@20:	call	DIRECTIVE_START	;@0F773
	jne	@@21	;@0F776
	mov	cx, 61h	;@0F778
	jmp	ERROR_REPORT	;@0F77B
@@21:	ret	;@0F77E
; STATEMENT_IDEAL: the Ideal mode statement dispatcher (SELECT_DISPATCHER).
STATEMENT_IDEAL	equ	$	; equ $, not a label, to keep the @@ scope
	call	RESET_OPERANDS	;@0F77F
	call	NEXT_TOKEN_RAW	;@0F782
	jne	@@23	;@0F785
	and	ah, ah	;@0F787
	je	@@20	;@0F789
	mov	bx, ax	;@0F78B
	mov	ax, dx	;@0F78D
	call	IS_MACRO_WITH_BODY	;@0F78F
	je	@@22	;@0F792
	mov	ax, bx	;@0F794
	sub	ax, word ptr ds:[IDEAL_FIRST_KEYWORD]	;@0F796
	jb	@@25	;@0F79A
	cmp	ax, 3B8h	;@0F79C
	jae	@@25	;@0F79F
	add	si, 2	;@0F7A1
	mov	di, ax	;@0F7A4
	mov	es, dx	;@0F7A6
	call	NOTE_UNDEFINED_REF	;@0F7A8
	jmp	word ptr [di+STATEMENT_HANDLER_TABLE+22h]	;@0F7AB
@@22:	mov	bx, dx	;@0F7AF
	call	DIRECTIVE_START	;@0F7B1
	jne	@@24	;@0F7B4
	add	si, 2	;@0F7B6
	test	byte ptr ds:[PASS_FLAGS], 2	;@0F7B9
	jne	@@24	;@0F7BE
	call	XREF_NOTE_USE	;@0F7C0
	mov	ax, dx	;@0F7C3
	jmp	near ptr START_MACRO_BODY	;@0F7C5
@@23:	jmp	DIRECTIVE_START	;@0F7C8
@@24:	ret	;@0F7CB
@@25:	mov	ax, dx	;@0F7CC
	call	IS_RECORD_OR_STRUC	;@0F7CE
	je	@@26	;@0F7D1
	push	bx	;@0F7D3
	push	dx	;@0F7D4
	add	si, 2	;@0F7D5
	call	NEXT_TOKEN_RAW	;@0F7D8
	pop	cx	;@0F7DB
	pop	bx	;@0F7DC
	jne	@@28	;@0F7DD
	push	dx	;@0F7DF
	mov	dx, cx	;@0F7E0
	push	ss	;@0F7E2
	pop	es	;@0F7E3
	mov	di, SYM_DGROUP+7Ch	;@0F7E4
	mov	cx, 0Eh	;@0F7E7
	repne scasw	;@0F7EA
	pop	ax	;@0F7EC
	jne	@@27	;@0F7ED
	add	si, 2	;@0F7EF
	mov	di, 0Dh	;@0F7F2
	sub	di, cx	;@0F7F5
	shl	di, 1	;@0F7F7
	jmp	word ptr [di+NAMED_STATEMENT_TABLE]	;@0F7F9
@@26:	add	si, 2	;@0F7FD
	jmp	near ptr STRUC_OR_RECORD_DATA	;@0F800
@@27:	and	ah, ah	;@0F803
	je	@@28	;@0F805
	call	IS_RECORD_OR_STRUC	;@0F807
	jne	@@28	;@0F80A
	add	si, 2	;@0F80C
	jmp	near ptr NAMED_STRUC_OR_RECORD_DATA	;@0F80F
@@28:	call	DIRECTIVE_START	;@0F812
	jne	@@30	;@0F815
	mov	es, dx	;@0F817
@@29:	call	NOTE_UNDEFINED_REF	;@0F819
	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@0F81C
	jne	@@31	;@0F821
	or	byte ptr ds:[LINE_STATUS_FLAGS], 3	;@0F823
@@30:	jmp	SKIP_REST_OF_LINE	;@0F828
@@31:	mov	cx, 8	;@0F82B
	call	ERROR_REPORT	;@0F82E
	jmp	SKIP_REST_OF_LINE	;@0F831
; ERROR_PROCESSOR: "Illegal instruction for currently selected processor(s)".
ERROR_PROCESSOR:	mov	cx, 68h	;@0F834
	jmp	ERROR_REPORT	;@0F837
; END_OF_STATEMENT: anything left on the line is "Extra characters on line".
END_OF_STATEMENT:	call	NEXT_TOKEN	;@0F83A
	jne	@@1	;@0F83D
	call	SKIP_REST_OF_LINE	;@0F83F
	mov	cx, 6	;@0F842
	jmp	ERROR_REPORT	;@0F845
@@1:	ret	;@0F848
; DECORATE_PROC_NAME: DECORATE_PUBLIC_NAME for the procedure's name ([5730h]).
DECORATE_PROC_NAME:	mov	cx, word ptr ds:[STATEMENT_NAME_POS]	;@0F849
	jmp	DECORATE_PUBLIC_NAME	;@0F84D
; RESTART_AT_STATEMENT_NAME: tokenize again from the statement's name ([5730h]) (inferred).
RESTART_AT_STATEMENT_NAME	label	near
	mov	ax, word ptr ds:[STATEMENT_NAME_POS]	;@0F850
	jmp	RESTART_LINE	;@0F853
; RESTART_STATEMENT: (MASM mode) tokenize the statement again from its saved start ([5732h]).
RESTART_STATEMENT:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0F856
	jne	@@1	;@0F85C
	mov	ax, word ptr ds:[STATEMENT_RESTART_POS]	;@0F85E
	jmp	RESTART_LINE	;@0F861
@@1:	ret	;@0F864
; EMIT_PENDING_PROLOG: before the first instruction of a procedure that needs one ([51A3h] bit
; 7), emit its entry code (EMIT_PROLOG); zero flag when assembly goes on.
EMIT_PENDING_PROLOG:	call	DIRECTIVE_START	;@0F865
	jne	@@1	;@0F868
; EMIT_PROLOG_IF_PENDING: EMIT_PENDING_PROLOG past its DIRECTIVE_START test (inferred).
EMIT_PROLOG_IF_PENDING	label	near
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 80h	;@0F86A
	jne	@@2	;@0F86F
@@1:	ret	;@0F871
@@2:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0F872
	jne	@@3	;@0F877
	and	byte ptr ds:[PROC_LANGUAGE_FLAGS], 7Fh	;@0F879
	push	bx	;@0F87E
	push	cx	;@0F87F
	push	dx	;@0F880
	call	SKIP_REST_OF_LINE	;@0F881
	call	EMIT_PROLOG	;@0F884
	pop	dx	;@0F887
	pop	cx	;@0F888
	pop	bx	;@0F889
	xor	al, al	;@0F88A
	dec	al	;@0F88C
	ret	;@0F88E
@@3:	xor	al, al	;@0F88F
	ret	;@0F891
; DIRECTIVE_START_CTL: DIRECTIVE_START for the listing-control directives (%LIST, %MACS, %CREF,
; %CONDS, TITLE, ...): in the listing-only pass the line is listed only under %CTLS (LISTING_FLAGS
; 2); zero flag clear inside a false conditional. (formerly DIRECTIVE_START_MACRO).
DIRECTIVE_START_CTL:	test	byte ptr ds:[PASS_FLAGS], 1	;@0F892
	je	IN_FALSE_CONDITIONAL	;@0F897
	test	word ptr ds:[LISTING_FLAGS], 2	;@0F899
	jne	IN_FALSE_CONDITIONAL	;@0F89F
	call	far ptr UNLIST_LINE	;@0F8A1
	jmp	short IN_FALSE_CONDITIONAL	;@0F8A6
; DIRECTIVE_START_LIST: DIRECTIVE_START for the listing format directives (PAGE, SUBTTL, %NEWPAGE,
; %PAGESIZE, %BIN, %PUSHLCTL, ...): zero flag clear (skipped) outside the listing-only pass
; (PASS_FLAGS bit 0); in it the line is listed only under %CTLS (LISTING_FLAGS 2), and skipped
; inside a false conditional.
DIRECTIVE_START_LIST:	test	byte ptr ds:[PASS_FLAGS], 1	;@0F8A8
	je	@@1	;@0F8AD
	test	word ptr ds:[LISTING_FLAGS], 2	;@0F8AF
	jne	IN_FALSE_CONDITIONAL	;@0F8B5
	call	far ptr UNLIST_LINE	;@0F8B7
	jmp	short IN_FALSE_CONDITIONAL	;@0F8BC
@@1:	xor	al, al	;@0F8BE
	dec	al	;@0F8C0
	ret	;@0F8C2
; DIRECTIVE_START_COND: DIRECTIVE_START for conditional directives: listed only when the list
; control's bit 10h says so.
DIRECTIVE_START_COND:	test	byte ptr ds:[PASS_FLAGS], 1	;@0F8C3
	je	IN_FALSE_CONDITIONAL	;@0F8C8
	test	word ptr ds:[LISTING_FLAGS], 10h	;@0F8CA
	jne	DIRECTIVE_START	;@0F8D0
	call	far ptr UNLIST_LINE	;@0F8D2
; DIRECTIVE_START (and the _COND, _MACRO, _LIST forms): every directive handler begins here: in
; the listing pass the line is kept out of the listing unless the list control ([5198h]: bit 1,
; 10h, 2) says to show such lines; then zero flag clear (skip the directive) inside a false
; conditional.
DIRECTIVE_START:	test	byte ptr ds:[PASS_FLAGS], 1	;@0F8D7
	je	IN_FALSE_CONDITIONAL	;@0F8DC
	test	word ptr ds:[LISTING_FLAGS], 1	;@0F8DE
	jne	IN_FALSE_CONDITIONAL	;@0F8E4
	call	far ptr UNLIST_LINE	;@0F8E6
; IN_FALSE_CONDITIONAL: zero flag clear while assembly is off in a false conditional ([51A7h]).
IN_FALSE_CONDITIONAL:	cmp	byte ptr ds:[COND_FALSE_LEVEL], 0	;@0F8EB
	jne	@@1	;@0F8F0
	ret	;@0F8F2
@@1:	test	byte ptr ds:[PASS_FLAGS], 1	;@0F8F3
	je	@@2	;@0F8F8
	test	word ptr ds:[LISTING_FLAGS], 10h	;@0F8FA
	jne	@@3	;@0F900
	call	far ptr UNLIST_LINE	;@0F902
@@2:	xor	al, al	;@0F907
	dec	al	;@0F909
@@3:	ret	;@0F90B
; NEED_OPERAND: an instruction with no operand left is "Too few operands to instruction".
NEED_OPERAND:	call	PARSE_OPERAND	;@0F90C
	jne	@@1	;@0F90F
	ret	;@0F911
@@1:	call	NEW_OPERAND	;@0F912
	mov	cx, 0Dh	;@0F915
	jmp	ERROR_REPORT	;@0F918
; PARSE_TWO_OPERANDS: an instruction's two operands "op1, op2": AX the first operand, ES the
; second (both PARSE_OPERAND); "Too few operands to instruction" when the first or the comma is
; missing, "Need address or register" when the second is (an empty operand made in each case). The
; callers encode afterwards. (formerly ENC_REG_RM).
PARSE_TWO_OPERANDS:	call	PARSE_OPERAND	;@0F91B
; PARSE_SECOND_OPERAND: PARSE_TWO_OPERANDS after its first PARSE_OPERAND (flags and ES from it):
; the comma and the second operand, AX the first and ES the second; MOVS and CMPS enter here after
; parsing their first operand themselves, so that they can change the default segment
; (DEFAULT_SEG_DS / DEFAULT_SEG_ES) between the two operands. (formerly ENC_MOVS_CMPS).
PARSE_SECOND_OPERAND:	jne	@@1	;@0F91E
	call	NEXT_TOKEN	;@0F920
	jne	@@2	;@0F923
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0F925
	jne	@@2	;@0F929
	add	si, 2	;@0F92B
	push	es	;@0F92E
	call	PARSE_OPERAND	;@0F92F
	pop	ax	;@0F932
	jne	@@3	;@0F933
	ret	;@0F935
@@1:	call	NEW_OPERAND	;@0F936
@@2:	push	es	;@0F939
	call	NEW_OPERAND	;@0F93A
	pop	ax	;@0F93D
	mov	cx, 0Dh	;@0F93E
	jmp	ERROR_REPORT	;@0F941
@@3:	push	ax	;@0F944
	call	NEW_OPERAND	;@0F945
	pop	ax	;@0F948
	mov	cx, 0Ah	;@0F949
	test	word ptr ds:[MODE_FLAGS], 2000h	;@0F94C
	jne	@@4	;@0F952
	or	cx, 8000h	;@0F954
@@4:	call	ERROR_REPORT	;@0F958
	ret	;@0F95B
; PARSE_THREE_OPERANDS: SHLD's and SHRD's three operands "op1, op2, op3": DX the first, AX the
; second, ES the third; "Too few operands to instruction" when the first operand or a comma is
; missing, "Need address or register" when the second or third is (empty operands made);
; ENC_DOUBLE_SHIFT encodes afterwards (ENC_DOUBLE_SHIFT_BODY_2). The code continues past the
; module's end at 0F9B0 (M1). (formerly ENC_DOUBLE_SHIFT_BODY).
PARSE_THREE_OPERANDS:	call	PARSE_OPERAND	;@0F95C
	jne	@@1	;@0F95F
	call	NEXT_TOKEN	;@0F961
	jne	@@2	;@0F964
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0F966
	jne	@@2	;@0F96A
	add	si, 2	;@0F96C
	push	es	;@0F96F
	call	PARSE_OPERAND	;@0F970
	pop	ax	;@0F973
	jne	@@4	;@0F974
	push	ax	;@0F976
	call	NEXT_TOKEN	;@0F977
	pop	dx	;@0F97A
	jne	@@3	;@0F97B
	cmp	ax, word ptr ds:[KW_COMMA]	; ","	;@0F97D
	jne	@@3	;@0F981
	add	si, 2	;@0F983
	push	es	;@0F986
	push	dx	;@0F987
	call	PARSE_OPERAND	;@0F988
	pop	dx	;@0F98B
	pop	ax	;@0F98C
	jne	@@5	;@0F98D
	ret	;@0F98F
@@1:	call	NEW_OPERAND	;@0F990
@@2:	push	es	;@0F993
	call	NEW_OPERAND	;@0F994
	pop	ax	;@0F997
@@3:	push	ax	;@0F998
	push	es	;@0F999
	call	NEW_OPERAND	;@0F99A
	pop	ax	;@0F99D
	pop	dx	;@0F99E
	mov	cx, 0Dh	;@0F99F
	push	dx	;@0F9A2
	call	ERROR_REPORT	;@0F9A3
	pop	dx	;@0F9A6
	ret	;@0F9A7
@@4:	push	ax	;@0F9A8
	call	NEW_OPERAND	;@0F9A9
	pop	dx	;@0F9AC
	mov	ax, es	;@0F9AD
@@5:	push	dx	;@0F9AF
CODE0	ends
	end
