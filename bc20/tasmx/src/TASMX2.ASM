; TASMX2.ASM: the rest of SEG1, from 0A8AAh (TASMX1.ASM is the part before it). SEG2 to SEG4 are
; TASMX2B.ASM: as one module the two left DOS TASM 11 KB of memory.
	.286p
	locals
	include	DGROUP.INC
; DGROUP: the variables and tables of TASMX3.ASM this module uses (offsets fixed at link time)
	extrn	ADD_SP_TEXT:abs, ADD_SP_VALUE:abs, ALIGN_CHECK_HANDLERS:abs, ANON_LABEL_COUNTER:abs
	extrn	ANOTHER_PASS_NEEDED:abs, ARG_FRAME_START:abs, BANNER_STRING_PTR:abs, CALLPROC_NAME:abs
	extrn	CALL_TEXT:abs, CODESIZE_TEXT:abs, COMM_DISTANCE:abs, COND_DEPTH:abs, COND_FALSE_LEVEL:abs
	extrn	COND_TRUE_LEVEL:abs, CPU_EQU_VALUE_TEXT:abs, CURRENT_PROC:abs, CURRENT_SEGMENT:abs
	extrn	CURRENT_STRUCTURE:abs, DATASIZE_TEXT:abs, DATA_DEBUG_TYPE_INDEX:abs
	extrn	DATA_FIRST_TOKEN_HANDLER:abs, DATA_ITEM_COUNT:abs, DATA_ITEM_HANDLERS:abs
	extrn	DATA_NAME_SYMBOL:abs, DATA_PTR_TARGET:abs, DATA_PTR_TARGET_CODE:abs
	extrn	DATA_RESERVE_HANDLERS:abs, DATA_TYPE_CODE:abs, DATA_TYPE_SYMBOL:abs, DATA_UNINIT_HANDLER:abs
	extrn	DATA_VALUE_HANDLER:abs, DATA_VALUE_HANDLERS:abs, DATA_VALUE_KIND:abs, DATE_EQU_FIELD2:abs
	extrn	DATE_EQU_FIELD3:abs, DATE_EQU_SEPARATOR1:abs, DATE_EQU_SEPARATOR2:abs, DATE_EQU_TEXT:abs
	extrn	DATE_TEXT:abs, DUP_REPEAT_COUNT:abs, ENCODER_CODE:abs, END_SEEN:abs, EQU_START_POS:abs
	extrn	ERRORS_HELD_OFF:abs, EXPR_STACK_LIMIT:abs, FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs
	extrn	FILENAME_EQU_NAME:abs, FILENAME_EQU_TEXT:abs, FIRST_KEYWORD_SYMBOL:abs
	extrn	FRAME_ITEM_HANDLERS:abs, FRAME_OFFSET:abs, HASH_TABLE_SIZE:abs, IDEAL_FIRST_KEYWORD:abs
	extrn	INIT_MEMBER_COUNT:abs, INIT_MEMBER_SIZE:abs, INIT_MEMORY_FLAGS:abs, INIT_STRUC_TYPE:abs
	extrn	INIT_TOKEN_POS:abs, INIT_VALUE_HANDLERS:abs, INIT_VALUE_LEFT:abs, ITEM_BRACKET_COUNT:abs
	extrn	ITEM_COUNT:abs, ITEM_COUNT_GIVEN:abs, ITEM_NAME_SYMBOL:abs, ITEM_NAME_TOKEN:abs
	extrn	ITEM_PTR_KIND:abs, ITEM_PTR_TARGET_STRUC:abs, ITEM_PTR_TARGET_TYPE:abs, ITEM_TYPE_CODE:abs
	extrn	ITEM_TYPE_STRUC:abs, ITEM_TYPE_SYMBOL:abs, KW_ABS:abs, KW_AND:abs, KW_COLON:abs
	extrn	KW_COMMA:abs, KW_DOLLAR:abs, KW_DOT:abs, KW_DOT_TYPE:abs, KW_DUP:abs, KW_EQUALS:abs
	extrn	KW_FAR:abs, KW_HIGH:abs, KW_LARGE:abs, KW_LBRACKET:abs, KW_LOW:abs, KW_LPAREN:abs
	extrn	KW_MINUS:abs, KW_NEAR:abs, KW_NOT:abs, KW_NOTHING:abs, KW_OFFSET:abs, KW_OR:abs, KW_PLUS:abs
	extrn	KW_PTR:abs, KW_RBRACKET:abs, KW_RPAREN:abs, KW_SHORT:abs, KW_SMALL:abs, KW_ST:abs
	extrn	KW_SYMTYPE:abs, KW_TYPE:abs, KW_USES:abs, KW_XOR:abs, LANGUAGE_CODES:abs, LINE_SOURCE:abs
	extrn	LINE_START_ANON_LABEL:abs, LINE_START_LOCATION:abs, LINE_STATUS_FLAGS:abs, LISTCTL_DEPTH:abs
	extrn	LISTING_CONTROL_STACK:abs, LISTING_FILE_OPEN:abs, LISTING_FLAGS:abs, LIST_FILE_NAME_PTR:abs
	extrn	LIST_ITEM_ROUTINE:abs, LOCAL_PREFIX:abs, LOCATION_CHANGED:abs, LOCATION_COUNTER:abs
	extrn	LOCATION_LISTED:abs, MACRO_BLOCK:abs, MACRO_KEYWORDS:abs, MACRO_LINE_START:abs
	extrn	MACRO_LINE_TOKEN_POS:abs, MACRO_NESTING:abs, MAIN_SOURCE_HANDLE:abs, MASM_KEYWORD_LIMIT:abs
	extrn	MEMBER_CHAIN_HANDLERS:abs, MEMBER_DATA_ROUTINES:abs, MEMBER_EMIT_ROUTINES:abs
	extrn	MEMBER_INIT_ROUTINES:abs, MEMBER_SIZE_ROUTINES:abs, MEMBER_SKIP_ROUTINES:abs
	extrn	MEMBER_VALUE_ROUTINES:abs, MODEL_AND_LANGUAGE:abs, MODEL_PROLOG_TYPE:abs
	extrn	MODEL_STACKOPT_HANDLERS:abs, MODEL_TEXT:abs, MODEL_WORD_HANDLERS:abs, MODE_FLAGS:abs
	extrn	MODULE_NAME_PTR:abs, MUL_OP_HANDLERS:abs, NAMED_HANDLER_BASE:abs, NAMED_KEYWORDS:abs
	extrn	NAMED_KEYWORD_COUNT:abs, NAMED_KEYWORD_TABLE:abs, NAMED_STATEMENT_TABLE:abs
	extrn	NESTED_SKIP_ROUTINES:abs, OBJ_FILE_NAME_PTR:abs, OBJ_FILE_OPEN:abs, OBJ_FILE_WRITTEN:abs
	extrn	OPTION_FLAGS:abs, PARSED_LANGUAGE:abs, PARSED_PROLOG_TYPE:abs, PASSES_LEFT:abs
	extrn	PASS_EXPECTED_LOCATION:abs, PASS_FLAGS:abs, PREFIX_EMITTED:abs, PROC_ARG_SIZE:abs
	extrn	PROC_LANGUAGE_FLAGS:abs, PROC_LOCAL_SIZE:abs, PUSH_TEXT:abs, QDEBUG_HANDLERS:abs
	extrn	QDEBUG_MODULE_SET:abs, RADIX_AND_STACK_FLAGS:abs, RECORD_FIELD_BIT_POS:abs
	extrn	RECORD_FIELD_NAME:abs, RECORD_FIELD_VALUE:abs, RECORD_FIELD_WIDTH:abs, RECORD_WIDTH:abs
	extrn	REGISTER_SYMBOLS:abs, RELATIONAL_OP_HANDLERS:abs, REPT_COUNT:abs, SEGMENT_ATTR_FLAGS:abs
	extrn	SEGMENT_ATTR_HANDLERS:abs, SEGMENT_CLASS_NAME:abs, SEGMENT_FRAME_ACCESS:abs
	extrn	SEGMENT_USE_GIVEN:abs, SIMPLIFIED_SEG_DEPTH:abs, SIZE_CODES_BY_TYPE:abs
	extrn	SIZE_CODES_SPECIAL:abs, SOURCE_FILE_NAME_PTR:abs, SOURCE_LINE_NUMBER:abs, STARTUP_SEEN:abs
	extrn	START_LIST_FLAGS:abs, START_PROCESSOR_FLAGS:abs, START_WARNING_FLAGS:abs
	extrn	STATEMENT_DISPATCHER:abs, STATEMENT_HANDLER_TABLE:abs, STATEMENT_KEYWORDS:abs
	extrn	STATEMENT_NAME_POS:abs, STATEMENT_NAME_SYMBOL:abs, STATEMENT_RESTART_POS:abs
	extrn	STRUC_DEFAULT_ROUTINES:abs, STRUC_KIND:abs, SYM_AT_AT:abs, SYM_BSS_CLASS:abs
	extrn	SYM_BSS_SEGMENT:abs, SYM_CODE:abs, SYM_CODESIZE:abs, SYM_CODE_CLASS:abs, SYM_CONST:abs
	extrn	SYM_CPU:abs, SYM_CURSEG:abs, SYM_DATA:abs, SYM_DATASIZE:abs, SYM_DATA_CLASS:abs
	extrn	SYM_DATA_SEGMENT:abs, SYM_DGROUP:abs, SYM_ENDM:abs, SYM_FARDATA:abs, SYM_FARDATA_UNINIT:abs
	extrn	SYM_FAR_BSS:abs, SYM_FAR_DATA:abs, SYM_FILENAME:abs, SYM_GT:abs, SYM_IRP:abs, SYM_IRPC:abs
	extrn	SYM_LOCAL:abs, SYM_LT:abs, SYM_MACRO:abs, SYM_MODEL:abs, SYM_PERCENT:abs, SYM_QUESTION:abs
	extrn	SYM_REPT:abs, SYM_RETURNS:abs, SYM_STACK:abs, SYM_TEXT_SEGMENT:abs, SYM_WORDSIZE:abs
	extrn	TASM_VERSION:abs, TERM_OP_HANDLERS:abs, TEXT_STRING_BASE:abs, TEXT_STRING_LENGTH:abs
	extrn	TEXT_STRING_POS:abs, TIME_EQU_HOURS:abs, TIME_EQU_MINUTES:abs, TIME_EQU_SECONDS:abs
	extrn	TIME_EQU_SEPARATOR1:abs, TIME_EQU_SEPARATOR2:abs, TIME_EQU_TEXT:abs, TITLE_LENGTH:abs
	extrn	TRIAL_PARSE_ACTIVE:abs, TRIAL_PARSE_SP:abs, TYPE_PREFIX_HANDLERS:abs, UNARY_OP_HANDLERS:abs
	extrn	UNION_START_LOCATION:abs, USED_386:abs, USES_COUNT:abs, USES_REGISTERS:abs
	extrn	VERSION_EQU_MAJOR:abs, VERSION_EQU_MINOR:abs, VERSION_EQU_TEXT:abs, WARNING_CLASS_BITS:abs
	extrn	WARNING_FLAGS:abs, WORDSIZE_TEXT:abs, XREF_FILE_NAME_PTR:abs

	public	EMULATOR_FIXUP
	public	SIZE_FROM_TYPE
	public	OPERAND_FRAME
	public	ERROR_CLEAR_REGISTERS
	public	ERROR_REPORT_CLEAR
	public	CHECK_UNSIGNED_16
	public	CHECK_SIGNED_16
	public	CHECK_RANGE_32
	public	VALUE_ERROR
	public	CHECK_VALUE_SIGN
	public	RESOLVE_OPERAND
	public	PARSE_OPERAND
	public	RECORD_INIT_VALUE
	public	ASSEMBLE_INIT
	public	ASSEMBLE_DONE
	public	ASSEMBLE
	public	ADD_INCLUDE_PATH_DX
	public	ASSEMBLE_LINE
	public	FREE_ALL_POOLS
	public	SELECT_DISPATCHER
	public	EMIT_PENDING_PROLOG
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
	public	EMIT_STRUC_MEMBER
	public	EMIT_UNION_MEMBER
	public	ENDS_STATEMENT
	public	ERROR_STRUCT_OVERRIDE
	public	INIT_ADDRESS
	public	INIT_ADDRESS_VALUE
	public	EMIT_DUP_DEFAULTS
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
	public	QDEBUG_C
	public	QDEBUG_F
	public	QDEBUG_L
	public	QDEBUG_S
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
	public	TERM_LENGTH
	public	TERM_MASK
	public	TERM_OFFSET
	public	TERM_PAREN
	public	TERM_SEG
	public	TERM_SIZE
	public	TERM_THIS
	public	TERM_WIDTH
	public	UNARY_HIGH
	public	UNARY_LOW
	public	UNARY_OFFSET
	public	UNARY_SEG
	public	UNARY_THIS
	public	UNARY_TYPE
	public	NOTE_FIXUP
	public	SEGREG_REACHES_OPERAND
	public	RECLAIM_MEMORY
	public	RETURN_CARRY_FAR
	extrn	WRITE_OUT_LINE_NEAR:near
	extrn	TYPE_SIZE:near
	extrn	SYMBOL_LENGTH:near
	extrn	MARK_PUBLIC:near
	extrn	MARK_REFERENCED:near
	extrn	FOR_EACH_PUBLIC:near
	extrn	FOR_EACH_REFERENCED:near
	extrn	RESET_DATA_CHAINS:near
	extrn	END_PASS_DATA_CHAINS:near
	extrn	FIND_SYMBOL_OR_NUMBER:near
	extrn	ADD_SYMBOL_KIND_0B:near
	extrn	FIND_OR_ADD_SYMBOL:near
	extrn	LOAD_KEYWORDS:near
	extrn	FIND_KEYWORDS:near
	extrn	SYMBOL_NAME:near
	extrn	SYMBOL_KIND:near
	extrn	DEBUG_TYPE:near
	extrn	DEBUG_NEAR_PTR_TYPE:near
	extrn	DEBUG_FAR_PTR_TYPE:near
	extrn	DEBUG_NEAR32_PTR_TYPE:near
	extrn	DEBUG_FAR32_PTR_TYPE:near
	extrn	NOTE_UNDEFINED_REF:near
	extrn	NOT_A_NAME:near
	extrn	NOT_A_NAME_2:near
	extrn	NAME_SYMBOL:near
	extrn	GLOBAL_WAS_USED:near
	extrn	SEGMENT_USED:near
	extrn	SEGMENT_BYTE_ALIGNED:near
	extrn	SEGMENT_WORD_ALIGNED:near
	extrn	SEGMENT_DWORD_ALIGNED:near
	extrn	SEGMENT_PARA_ALIGNED:near
	extrn	SEGMENT_USE32_FLAG:near
	extrn	IS_SEGMENT:near
	extrn	IS_ADDRESS_SYMBOL:near
	extrn	IS_DEFINED_BODY:near
	extrn	IS_SCOPED_SYMBOL:near
	extrn	SYMBOL_REDEFINABLE:near
	extrn	IS_REGISTER_SYMBOL:near
	extrn	IS_RECORD:near
	extrn	IS_TEXT_OR_ALIAS:near
	extrn	IS_TEXT_MACRO:near
	extrn	IS_RECORD_OR_STRUC:near
	extrn	IS_MACRO_WITH_BODY:near
	extrn	MAKE_GLOBAL:near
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
	extrn	CHECK_FIELD_NAME:near
	extrn	DEFINE_RECORD_FIELD_2:near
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
	extrn	CHECK_FIELD_NAME_KIND:near
	extrn	NEW_RECORD_FIELD:near
	extrn	CHECK_LABEL_NAME:near
	extrn	DEFINE_COMM_SYMBOL:near
	extrn	DEFINE_EXTRN_LABEL:near
	extrn	DEFINE_HERE:near
	extrn	SET_SYMBOL_SIZE_LENGTH:near
	extrn	LABEL_LOCATION:near
	extrn	CHECK_GROUP_NAME:near
	extrn	DEFINE_GROUP_SYMBOL:near
	extrn	CHECK_SEGMENT_NAME:near
	extrn	DEFINE_SEGMENT:near
	extrn	ADD_TO_GROUP:near
	extrn	SEGMENT_FRAME_SYMBOL:near
	extrn	OUTERMOST_SEGMENT:near
	extrn	SEGMENT_FIELDS:near
	extrn	CHECK_EXTERN_NAME:near
	extrn	DEFINE_EXTERN_SYMBOL:near
	extrn	CHECK_ALIAS_NAME:near
	extrn	DEFINE_EQU:near
	extrn	CHECK_TEXT_NAME:near
	extrn	STORE_TEXT_MACRO:near
	extrn	DEFINE_TEXT_SYMBOL:near
	extrn	TOKENS_RESET:near
	extrn	MAKE_NUMBERED_NAME:near
	extrn	REST_OF_LINE:near
	extrn	COMMENT_DELIMITER:near
	extrn	TEXT_ARGUMENT:near
	extrn	FILE_NAME_TEXT:near
	extrn	TOKEN_POSITION:near
	extrn	NEXT_TOKEN_RAW_8:near
	extrn	NEXT_TOKEN_RAW:near
	extrn	NEXT_TOKEN_4:near
	extrn	DECORATE_PUBLIC_NAME:near
	extrn	RESTART_LINE:near
	extrn	START_MACRO_BODY:near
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
	extrn	ERROR_REPORT:near
	extrn	STRUCTURE_SIZE:near
	extrn	FOR_EACH_MEMBER:near
	extrn	PASS_STATE_INIT:near
	extrn	FREE_PENDING_LISTS:near
	extrn	CHECK_OPEN_BLOCKS:near
	extrn	NOTE_DATA_DEBUG:near
	extrn	NOTE_MLABEL_DEFINED:near
	extrn	NOTE_LABEL_DEFINED:near
	extrn	NOTE_FRAME_ITEM_DEFINED:near
	extrn	XREF_DEF_IF_LISTING:near
	extrn	XREF_NOTE_USE:near
	extrn	NOTE_ARRAY_TYPE:near
	extrn	LIST_EQUATE_2:near
	extrn	CLEAR_EMITTED:near
	extrn	INIT_COPY_VALUE:near
	extrn	NOTE_ADDRESS_FIXUP:near
	extrn	NOTE_EMULATOR_FIXUP:near
	extrn	NOTE_FIXUP_KIND:near
	extrn	NEW_DATA_HERE:near
	extrn	PUSH_STRUCTURE:near
	extrn	FINISH_STRUCTURE:near
	extrn	END_DATA_STRUCTURE:near
	extrn	NOTE_DOSSEG:near
	extrn	NOTE_INCLUDELIB:near
	extrn	QDEBUG_DATA_FIXUP:near
	extrn	QDEBUG_DATA_ENTRY:near
	extrn	NOTE_QDEBUG_SYMBOL:near
	extrn	NOTE_QDEBUG_LINE:near
	extrn	NOTE_DUP_START:near
	extrn	NOTE_DUP_END:near
	extrn	OPEN_PROCEDURE:near
	extrn	SET_LOCAL_SCOPE_PROC:near
	extrn	CLOSE_PROCEDURE:near
	extrn	END_LOCAL_SCOPE:near
	extrn	NOTE_MODULE:near
	extrn	SET_LOCATION:near
	extrn	SWITCH_SEGMENT:near
	extrn	CLOSE_SEGMENT:near
	extrn	RESERVE_BYTES:near
	extrn	PASS_LIST_INIT:near
	extrn	RECLAIM_PASS_BLOCK:near
	extrn	PASS_NOTE_LINE:near
	extrn	PASS_REPLAY_LIST:near
	extrn	PASS_RUN:near
	extrn	PASS_RUN_2:near
	extrn	HOOK_DIVIDE:near
	extrn	UNHOOK_DIVIDE:near
	extrn	NUMBER_VALUE_BUFFER:near
	extrn	NUMBER_VALUE:near
	extrn	APPEND_STRING:near
	extrn	MUL_CHECKED:near
	extrn	MUL_32_RESULT:near
	extrn	PUT_HEX_WORD:near
	extrn	COPY_SYMBOL_NAME:near
	extrn	COPY_STRING_2:near
	extrn	OPERANDS_INIT:near
	extrn	REGISTERS_INIT:near
	extrn	FREE_KEPT_OPERANDS:near
	extrn	RESET_OPERANDS:near
	extrn	DEFAULT_SEG_ES:near
	extrn	DEFAULT_SEG_DS:near
	extrn	NEW_OPERAND:near
	extrn	NEW_MEMORY_OPERAND:near
	extrn	NEW_OPERAND_AX_DX:near
	extrn	REGISTER_INDEX:near
	extrn	RESOLVE_REGISTER_OPERAND:near
	extrn	CHECK_UNDEFINED_OPERAND:near
	extrn	EVAL_TYPE:near
	extrn	OPERAND_MARK_BRACKETED:near
	extrn	OPERAND_RESOLVE:near
	extrn	OPERAND_RESOLVE_2:near
	extrn	CONVERT_TO_MEMORY:near
	extrn	OPERAND_SMALL:near
	extrn	OPERAND_LARGE:near
	extrn	OPERAND_MAKE_TYPE:near
	extrn	OPERAND_MEMBER_ACCESS:near
	extrn	OPERAND_PTR_MASM:near
	extrn	OPERAND_PTR_MEMORY:near
	extrn	OPERAND_TYPE_HIGH:near
	extrn	OPERAND_TYPE_LOW:near
	extrn	TYPE_PROC:near
	extrn	OPERAND_STRUC_TYPE:near
	extrn	OPERAND_SIZED_TYPE:near
	extrn	OPERAND_UNDEFINED_TYPE:near
	extrn	OPERAND_DOT_MEMBER:near
	extrn	TRIAL_FAIL_OR_COLON:near
	extrn	EVAL_SYMTYPE:near
	extrn	EVAL_DOT_TYPE:near
	extrn	EXPR_OR:near
	extrn	EXPR_XOR:near
	extrn	EXPR_AND:near
	extrn	EXPR_NOT:near
	extrn	EXPR_EQ:near
	extrn	EXPR_NE:near
	extrn	EXPR_LT:near
	extrn	EXPR_LE:near
	extrn	EXPR_GT:near
	extrn	EXPR_GE:near
	extrn	EXPR_ADD:near
	extrn	EXPR_SUB:near
	extrn	EXPR_MUL:near
	extrn	EXPR_DIV:near
	extrn	EXPR_MOD:near
	extrn	EXPR_SHR:near
	extrn	EXPR_SHL:near
	extrn	NEGATE_OPERAND:near
	extrn	HIGH_OPERAND:near
	extrn	HIGH_BODY:near
	extrn	LOW_OPERAND:near
	extrn	LOW_BODY:near
	extrn	EVAL_OFFSET:near
	extrn	OFFSET_OPERAND:near
	extrn	SEG_OPERAND:near
	extrn	EVAL_SEG:near
	extrn	EVAL_SIZE:near
	extrn	EVAL_LENGTH:near
	extrn	EVAL_MASK:near
	extrn	EVAL_WIDTH:near
	extrn	THIS_TYPE:near
	extrn	TERM_DOLLAR:near
	extrn	TERM_LOCATION:near
	extrn	TERM_SYMBOL:near
	extrn	PUSH_ARGUMENT_SIZE:near
	extrn	ASSUME_NOTHING_FS_GS:near
	extrn	ASSUME_NOTHING_ALL:near
	extrn	EMIT_PROLOG:near
	extrn	EMIT_EPILOG:near
	extrn	EMIT_STARTUP:near
	extrn	EMIT_STARTUP_END:near
	extrn	MAKE_PUBLICDLL:near
	extrn	MAKE_PUBLIC:near
	extrn	FRAME_ITEM_OPERAND:near
	extrn	NUMBER_EQUALS_VALUE:near
	extrn	EQUALS_VALUE:near
	extrn	NUMERIC_EQU_VALUE:near
	extrn	ASSUME_ITEM_VALUE:near
	extrn	END_START_ADDRESS:near
	extrn	NO_START_ADDRESS:near
	extrn	ORG_ADDRESS:near
	extrn	OPERAND_VALUE:near
	extrn	OPERAND_COUNT:near
	extrn	TYPE_OPERAND:near
	extrn	DATA_ITEM_DB:near
	extrn	EMIT_OPCODE:near
	extrn	EMIT_FWAIT:near
	extrn	FPU_TBYTE_OPERAND:near
	extrn	FPU_MEMORY_OPERAND:near
	extrn	FPU_MEMORY_NOWAIT:near
	extrn	ENC_FNSTSW:near
	extrn	ENC_FSTSW:near
	extrn	FPU_WORD_OPERAND:near
	extrn	FPU_WORD_NOWAIT:near
	extrn	FPU_REAL_OPERAND:near
	extrn	FPU_LOAD_STORE_REAL:near
	extrn	FPU_INTEGER_LOAD_STORE:near
	extrn	EMIT_CH_CL:near
	extrn	EMIT_OPCODES_CL_CH:near
	extrn	EMIT_OPCODE_CL:near
	extrn	ENC_386_NO_OPERANDS_BODY:near
	extrn	ENC_ARITHMETIC_BODY:near
	extrn	ENC_ASCII_ADJUST_BODY:near
	extrn	ENC_BIT_SCAN_BODY:near
	extrn	ENC_BIT_TEST_BODY:near
	extrn	ENC_BOUND:near
	extrn	ENC_BSWAP:near
	extrn	ENC_CALL:near
	extrn	ENC_DESCRIPTOR_TABLE_BODY:near
	extrn	ENC_DOUBLE_SHIFT_BODY_2:near
	extrn	ENC_ENTER:near
	extrn	ENC_ENTERD:near
	extrn	ENC_ENTERW:near
	extrn	ENC_ESC:near
	extrn	ENC_EXCHANGE_ADD_BODY:near
	extrn	ENC_FPU_POP_BODY:near
	extrn	ENC_INC_DEC_BODY:near
	extrn	ENC_INS:near
	extrn	ENC_INT:near
	extrn	ENC_INVLPG:near
	extrn	ENC_IN_OUT:near
	extrn	ENC_JCC_BODY:near
	extrn	ENC_JMP:near
	extrn	ENC_LEA:near
	extrn	ENC_LOAD_ACCESS_BODY:near
	extrn	ENC_LOAD_FAR_386_BODY:near
	extrn	ENC_LOAD_FAR_BODY:near
	extrn	ENC_LOOP_16_BODY:near
	extrn	ENC_LOOP_32_BODY:near
	extrn	ENC_LOOP_BODY:near
	extrn	ENC_MOV:near
	extrn	ENC_MOVE_EXTEND_BODY:near
	extrn	ENC_MOVS:near
	extrn	ENC_NO_OPERANDS_W_BODY:near
	extrn	ENC_ONE_OPERAND_BODY:near
	extrn	ENC_POP:near
	extrn	ENC_PREFIX_BODY:near
	extrn	ENC_PUSH:near
	extrn	ENC_SEGMENT_PREFIX_BODY:near
	extrn	ENC_SETCC_BODY:near
	extrn	ENC_STRING_LOAD_BODY:near
	extrn	ENC_SYSTEM_SEGMENT_BODY_2:near
	extrn	ENC_TEST:near
	extrn	ENC_XCHG:near
	extrn	ENC_XLAT_OPERAND:near
	extrn	FPU_INTEGER_OPERAND:near
	extrn	FPU_NO_OPERANDS_BODY:near
	extrn	FPU_ONE_OPERAND:near
	extrn	FPU_TWO_OPERANDS:near
	extrn	INS_ARPL_BODY:near
	extrn	INS_IMUL_2_OPERANDS:near
	extrn	INS_IMUL_3_OPERANDS:near
	extrn	RET_OPERAND:near
	extrn	ENC_SHIFT_ROTATE_BODY:near
	extrn	NEXT_TOKEN_RAW_2:near
	extrn	ADDRESS_HANDLE:near
	extrn	ADD_INCLUDE_PATH:near
	extrn	ALLOC_HASH_TABLE:near
	extrn	BEGIN_SOURCE_FILE:near
	extrn	CLOSE_ALL_SOURCES:near
	extrn	DOS_DELETE:near
	extrn	DROP_PASS_ERRORS:near
	extrn	END_MACRO_SOURCE:near
	extrn	ERRORS_INIT:near
	extrn	ERRORS_REWIND:near
	extrn	FAR_LIST_SOURCE_LINE:near
	extrn	FAR_OBJ_FILE_DONE:near
	extrn	FAR_SOURCE_DEPTH:near
	extrn	FAR_XREF_NOTE_KIND_2:near
	extrn	FIND_INCLUDE:near
	extrn	FLUSH_ALL_SEGMENTS:near
	extrn	FLUSH_ALL_SEGMENTS_2:near
	extrn	FREE_HASH_TABLE:near
	extrn	GET_DATE:near
	extrn	GET_TIME:near
	extrn	HANDLE_ADDRESS:near
	extrn	HEAP_FREE_SPACE:near
	extrn	INCLUDE_PATHS_INIT:near
	extrn	LIST_CLOSE:near
	extrn	LIST_DEPTH:near
	extrn	LIST_INIT:near
	extrn	LIST_LOCATION_RETF:near
	extrn	LIST_NEXT_SECTION:near
	extrn	LIST_PAGE_BREAK:near
	extrn	LIST_TABLES:near
	extrn	LIST_TEXT:near
	extrn	NEW_OBJ_EXTERN:near
	extrn	OBJ_FREE_ALL:near
	extrn	OBJ_FREE_POOL:near
	extrn	OBJ_INIT:near
	extrn	OBJ_NEXT_PASS:near
	extrn	PUSH_SOURCE:near
	extrn	QUEUE_TEXT_LINE:near
	extrn	RECLAIM_SOURCE_BLOCK:near
	extrn	RECLAIM_SOURCE_POOL:near
	extrn	RECLAIM_SYMBOL_POOLS:near
	extrn	REPORT_ERRORS_HERE:near
	extrn	SET_BIN_WIDTH:near
	extrn	SET_DEPTH_WIDTH:near
	extrn	SET_LINUM_WIDTH:near
	extrn	SET_PAGE_LENGTH:near
	extrn	SET_PAGE_WIDTH:near
	extrn	SET_PCNT_WIDTH:near
	extrn	SET_SUBTITLE:near
	extrn	SET_TAB_SIZE:near
	extrn	SET_TEXT_WIDTH:near
	extrn	SMALL_ADDRESS_HANDLE:near
	extrn	SMALL_HANDLE_ADDRESS:near
	extrn	SOURCE_CONTEXT_NAME:near
	extrn	SOURCE_FILE_LINE:near
	extrn	SOURCE_INIT:near
	extrn	START_QUEUED_TEXT:near
	extrn	SYMBOLS_INIT:near
	extrn	UNLIST_LINE:near
	extrn	WRITE_OBJECT_MODULE:near
	extrn	WRITE_XREF_FILE:near
	extrn	XREF_POOL_FORGET:near
	extrn	XREF_POOL_FREE:near
SEG1	segment word public 'CODE'	; the rest of SEG1, from 0A8AAh (word aligned, for EVEN)
	assume	cs:SEG1

; SEGREG_REACHES_OPERAND: zero flag when a segment register whose ASSUME value is the operand record
; of handle AX reaches the memory operand ES:BP: the operand's segment word (OPND_FIELD_16) must
; equal the value; a value that is not relocatable reaches only an operand that is not an address
; (OPND_RELOC kind not 2 or 3); a relocatable value reaches an address whose frame's outermost
; segment is the assumed segment, or whose outermost segment's frame symbol is, or, in MASM mode
; with MODEL_AND_LANGUAGE bit 0, whose frame is the assumed segment's frame symbol; in the last two
; cases OPND_FRAME is set to the assumed segment. Used by OPERAND_SEGMENT. (formerly
; OVERRIDE_DEFAULT_SEGMENT).
SEGREG_REACHES_OPERAND:	push	di	;@0A8AA
	push	es	;@0A8AB
	push	bp	;@0A8AC
	call	far ptr HANDLE_ADDRESS	;@0A8AD
	mov	di, bp	;@0A8B2
	push	es	;@0A8B4
	pop	ds	;@0A8B5
	pop	bp	;@0A8B6
	pop	es	;@0A8B7
	mov	ax, word ptr es:[bp+OPND_FIELD_16]	;@0A8B8
	cwd	;@0A8BC
	nop	;@0A8BD
	cmp	ax, word ptr [di+OPND_VALUE]	;@0A8BE
	jne	@@4	;@0A8C1
	cmp	dx, word ptr [di+OPND_VALUE_HIGH]	;@0A8C3
	jne	@@4	;@0A8C6
	cmp	dl, byte ptr [di+OPND_VALUE_TOP]	;@0A8C8
	jne	@@4	;@0A8CB
	test	byte ptr [di+OPND_FLAGS], 4	;@0A8CD
	je	@@5	;@0A8D1
	mov	al, byte ptr es:[bp+OPND_RELOC]	;@0A8D3
	and	al, 7	;@0A8D7
	cmp	al, 3	;@0A8D9
	je	@@1	;@0A8DB
	cmp	al, 2	;@0A8DD
	jne	@@4	;@0A8DF
@@1:	mov	ax, word ptr es:[bp+OPND_FRAME]	;@0A8E1
	push	es	;@0A8E5
	push	bp	;@0A8E6
	call	far ptr HANDLE_ADDRESS	;@0A8E7
	call	OUTERMOST_SEGMENT	;@0A8EC
	pop	bp	;@0A8EF
	pop	es	;@0A8F0
	cmp	ax, word ptr [di+OPND_SEGMENT]	;@0A8F1
	je	@@4	;@0A8F4
	push	es	;@0A8F6
	push	bp	;@0A8F7
	call	far ptr HANDLE_ADDRESS	;@0A8F8
	call	SEGMENT_FRAME_SYMBOL	;@0A8FD
	pop	bp	;@0A900
	pop	es	;@0A901
	cmp	ax, word ptr [di+OPND_SEGMENT]	;@0A902
	je	@@2	;@0A905
	test	word ptr ss:[MODE_FLAGS], 1000h	;@0A907
	jne	@@4	;@0A90E
	test	byte ptr ss:[MODEL_AND_LANGUAGE], 1	;@0A910
	je	@@3	;@0A916
	mov	ax, word ptr [di+OPND_SEGMENT]	;@0A918
	push	es	;@0A91B
	push	bp	;@0A91C
	call	far ptr HANDLE_ADDRESS	;@0A91D
	call	SEGMENT_FRAME_SYMBOL	;@0A922
	pop	bp	;@0A925
	pop	es	;@0A926
	cmp	ax, word ptr es:[bp+OPND_FRAME]	;@0A927
	jne	@@4	;@0A92B
@@2:	mov	ax, word ptr [di+OPND_SEGMENT]	;@0A92D
	mov	word ptr es:[bp+OPND_FRAME], ax	;@0A930
	jmp	short @@4	;@0A934
@@3:	xor	al, al	;@0A936
	dec	al	;@0A938
@@4:	push	ss	;@0A93A
	pop	ds	;@0A93B
	pop	di	;@0A93C
	ret	;@0A93D
@@5:	mov	al, byte ptr es:[bp+OPND_RELOC]	;@0A93E
	and	al, 7	;@0A942
	cmp	al, 3	;@0A944
	je	@@3	;@0A946
	cmp	al, 2	;@0A948
	je	@@3	;@0A94A
	xor	al, al	;@0A94C
	jmp	@@4	;@0A94E

; EMULATOR_FIXUP: the fixup to one of the emulator's names (FIWRQQ ..., the slot at DI) for /e.
EMULATOR_FIXUP:	mov	ax, word ptr [di+2Ah]	;@0A950
	and	ax, ax	;@0A953
	jne	@@1	;@0A955
	push	es	;@0A957
	push	bp	;@0A958
	push	cx	;@0A959
	push	si	;@0A95A
	push	di	;@0A95B
	mov	ax, word ptr [di]	;@0A95C
	call	far ptr HANDLE_ADDRESS	;@0A95E
	call	SYMBOL_NAME	;@0A963
	call	far ptr SMALL_ADDRESS_HANDLE	;@0A966
	xor	bp, bp	;@0A96B
	call	far ptr NEW_OBJ_EXTERN	;@0A96D
	pop	di	;@0A972
	pop	si	;@0A973
	pop	cx	;@0A974
	pop	bp	;@0A975
	pop	es	;@0A976
	mov	word ptr [di+2Ah], ax	;@0A977
@@1:	push	es	;@0A97A
	push	bp	;@0A97B
	call	NOTE_EMULATOR_FIXUP	;@0A97C
	pop	bp	;@0A97F
	pop	es	;@0A980
	ret	;@0A981

; NOTE_FIXUP: a relocatable operand's fixup recorded for the bytes about to be emitted (DH of them).
NOTE_FIXUP:	test	byte ptr es:[bp+OPND_FLAGS], 4	;@0A982
	jne	@@2	;@0A987
@@1:	ret	;@0A989
@@2:	test	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0A98A
	jne	@@1	;@0A98F
	mov	bx, word ptr es:[bp+OPND_FRAME]	;@0A991
	mov	di, word ptr es:[bp+OPND_SEGMENT]	;@0A995
	mov	al, byte ptr es:[bp+OPND_RELOC]	;@0A999
	test	word ptr ds:[OPTION_FLAGS], 800h	;@0A99D
	jne	@@4	;@0A9A3
	and	al, 0EFh	;@0A9A5
@@3:	push	es	;@0A9A7
	push	bp	;@0A9A8
	call	NOTE_FIXUP_KIND	;@0A9A9
	pop	bp	;@0A9AC
	pop	es	;@0A9AD
	ret	;@0A9AE
@@4:	cmp	al, 11h	;@0A9AF
	je	@@5	;@0A9B1
	cmp	al, 13h	;@0A9B3
	jne	@@3	;@0A9B5
@@5:	push	es	;@0A9B7
	push	bp	;@0A9B8
	push	ax	;@0A9B9
	mov	ax, word ptr es:[bp+OPND_STRUC]	;@0A9BA
	call	far ptr HANDLE_ADDRESS	;@0A9BE
	pop	ax	;@0A9C3
	call	MARK_REFERENCED	;@0A9C4
	pop	bp	;@0A9C7
	pop	es	;@0A9C8
	jmp	@@3	;@0A9C9

; SIZE_FROM_TYPE: the size code for the type AX (the table at SIZE_CODES_BY_TYPE).
SIZE_FROM_TYPE:	test	ah, 80h	;@0A9CB
	jne	@@1	;@0A9CE
	cmp	ax, 0Bh	;@0A9D0
	jae	@@2	;@0A9D3
	mov	bx, ax	;@0A9D5
	mov	al, byte ptr [bx+SIZE_CODES_BY_TYPE]	;@0A9D7
	ret	;@0A9DB
@@1:	not	ax	;@0A9DC
	cmp	ax, 3	;@0A9DE
	jae	@@2	;@0A9E1
	mov	bx, ax	;@0A9E3
	mov	al, byte ptr [bx+SIZE_CODES_SPECIAL]	;@0A9E5
	ret	;@0A9E9
@@2:	mov	al, 0	;@0A9EA
	ret	;@0A9EC
	even	;@0A9ED

; OPERAND_FRAME, OPERAND_FRAME_GROUP, OPERAND_FRAME_TYPE, OPERAND_FRAME_CHECK, OPERAND_NO_FRAME:
; whether a relocatable operand ES:BP (OPND_FLAGS 4) keeps its fixup; no frame is chosen here. An
; operand with an undefined symbol loses it (OPERAND_NO_FRAME: OPND_FLAGS 4, OPND_RELOC,
; OPND_SEGMENT and OPND_FRAME cleared). A self-relative one (OPND_RELOC bit 3) is looked at further
; only when its segment is the current one and its frame is that segment, its outermost segment or
; that one's frame symbol; any other only when its frame is its own segment. Then
; (OPERAND_FRAME_CHECK), for OPND_RELOC kinds 1, 3, 5 and 6, when the reference is self-relative or
; the frame is not an address symbol (IS_ADDRESS_SYMBOL zero flag), an OPND_RELOC of 3 becomes 2 and
; any other loses its fixup; in all other cases the fixup is kept.
OPERAND_FRAME:	test	byte ptr es:[bp+OPND_FLAGS], 4	;@0A9EE
	je	SIZE_FROM_TYPE_RET	;@0A9F3
	cmp	word ptr es:[bp+OPND_SYMBOL], 0	;@0A9F5
	jne	OPERAND_NO_FRAME	;@0A9FA
	mov	bx, word ptr es:[bp+OPND_FRAME]	;@0A9FC
	test	byte ptr es:[bp+OPND_RELOC], 8	;@0AA00
	je	OPERAND_FRAME_TYPE	;@0AA05
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0AA07
	cmp	ax, word ptr es:[bp+OPND_SEGMENT]	;@0AA0A
	jne	SIZE_FROM_TYPE_RET	;@0AA0E
	cmp	ax, bx	;@0AA10
OPERAND_FRAME_GROUP	label	near
	je	OPERAND_FRAME_CHECK	;@0AA12
	push	es	;@0AA14
	push	bp	;@0AA15
	call	far ptr HANDLE_ADDRESS	;@0AA16
	call	OUTERMOST_SEGMENT	;@0AA1B
	pop	bp	;@0AA1E
	pop	es	;@0AA1F
	cmp	ax, bx	;@0AA20
	je	OPERAND_FRAME_CHECK	;@0AA22
	push	es	;@0AA24
	push	bp	;@0AA25
	call	far ptr HANDLE_ADDRESS	;@0AA26
	call	SEGMENT_FRAME_SYMBOL	;@0AA2B
	pop	bp	;@0AA2E
	pop	es	;@0AA2F
	cmp	ax, bx	;@0AA30
	je	OPERAND_FRAME_CHECK	;@0AA32
; SIZE_FROM_TYPE_RET: return: a jump island placed after SIZE_FROM_TYPE.
SIZE_FROM_TYPE_RET	label	near
@@1:	ret	;@0AA34
OPERAND_FRAME_TYPE	label	near
@@2:	cmp	bx, word ptr es:[bp+OPND_SEGMENT]	;@0AA35
	jne	SIZE_FROM_TYPE_RET_2	;@0AA39
OPERAND_FRAME_CHECK	label	near
@@3:	mov	al, byte ptr es:[bp+OPND_RELOC]	;@0AA3B
	and	al, 7	;@0AA3F
	cmp	al, 1	;@0AA41
	je	@@4	;@0AA43
	cmp	al, 5	;@0AA45
	je	@@4	;@0AA47
	cmp	al, 6	;@0AA49
	je	@@4	;@0AA4B
	cmp	al, 3	;@0AA4D
	jne	SIZE_FROM_TYPE_RET_2	;@0AA4F
@@4:	mov	ax, bx	;@0AA51
	call	IS_ADDRESS_SYMBOL	;@0AA53
	je	@@5	;@0AA56
	test	byte ptr es:[bp+OPND_RELOC], 8	;@0AA58
	je	SIZE_FROM_TYPE_RET_2	;@0AA5D
@@5:	cmp	byte ptr es:[bp+OPND_RELOC], 3	;@0AA5F
	jne	OPERAND_NO_FRAME	;@0AA64
	sub	byte ptr es:[bp+OPND_RELOC], 1	;@0AA66
	ret	;@0AA6B
OPERAND_NO_FRAME	label	near
@@6:	and	byte ptr es:[bp+OPND_FLAGS], 0FBh	;@0AA6C
	xor	ax, ax	;@0AA71
	mov	byte ptr es:[bp+OPND_RELOC], al	;@0AA73
	mov	word ptr es:[bp+OPND_SEGMENT], ax	;@0AA77
	mov	word ptr es:[bp+OPND_FRAME], ax	;@0AA7B
; SIZE_FROM_TYPE_RET_2: return: a jump island placed after SIZE_FROM_TYPE.
SIZE_FROM_TYPE_RET_2	label	near
@@7:	ret	;@0AA7F

; ERROR_CLEAR_REGISTERS: the operand ES:BP's register parts dropped (OPND_FLAGS bits 70h, OPND_BASE
; and OPND_INDEX cleared, OPND_SCALE 1), then ERROR_REPORT of CX (CHECK_SEGMENT_QUANTITY gives
; "Illegal use of register"). (formerly ERROR_FRAME_CLEAR).
ERROR_CLEAR_REGISTERS:	and	byte ptr es:[bp+OPND_FLAGS], 8Fh	;@0AA80
	xor	ax, ax	;@0AA85
	mov	word ptr es:[bp+OPND_BASE], ax	;@0AA87
	mov	word ptr es:[bp+OPND_INDEX], ax	;@0AA8B
	mov	word ptr es:[bp+OPND_SCALE], 1	;@0AA8F
	jmp	ERROR_REPORT	;@0AA95

; ERROR_REPORT_CLEAR: clear the operand ES:BP's address part (its memory flag, OPND_RELOC, OPND_FRAME,
; OPND_SEGMENT), then ERROR_REPORT.
ERROR_REPORT_CLEAR:	and	byte ptr es:[bp+OPND_FLAGS], 0FBh	;@0AA98
	xor	ax, ax	;@0AA9D
	mov	byte ptr es:[bp+OPND_RELOC], al	;@0AA9F
	mov	word ptr es:[bp+OPND_FRAME], ax	;@0AAA3
	mov	word ptr es:[bp+OPND_SEGMENT], ax	;@0AAA7
	jmp	ERROR_REPORT	;@0AAAB

; CHECK_UNSIGNED_16, CHECK_SIGNED_16: "Value out of range" unless the value fits 16 bits (unsigned,
; or signed).
CHECK_UNSIGNED_16:	xor	ax, ax	;@0AAAE
	cmp	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@0AAB0
	jne	ERROR_OUT_OF_RANGE	;@0AAB4
	cmp	byte ptr es:[bp+OPND_VALUE_TOP], al	;@0AAB6
	jne	ERROR_OUT_OF_RANGE	;@0AABA
	ret	;@0AABC
CHECK_SIGNED_16:	mov	al, byte ptr es:[bp+OPND_VALUE+1]	;@0AABD
	cbw	;@0AAC1
	cwd	;@0AAC2
	cmp	dx, word ptr es:[bp+OPND_VALUE_HIGH]	;@0AAC3
	jne	ERROR_OUT_OF_RANGE	;@0AAC7
	xor	ah, byte ptr es:[bp+OPND_VALUE_TOP]	;@0AAC9
	jne	ERROR_OUT_OF_RANGE	;@0AACD
	ret	;@0AACF

; CHECK_RANGE_32: a value's 33rd bit must match its sign: else "Value out of range".
CHECK_RANGE_32:	mov	al, byte ptr es:[bp+OPND_VALUE_HIGH+1]	;@0AAD0
	cbw	;@0AAD4
	xor	ah, byte ptr es:[bp+OPND_VALUE_TOP]	;@0AAD5
	jne	ERROR_OUT_OF_RANGE	;@0AAD9
	ret	;@0AADB
; CHECK_OVERFLOW: the value's overflow byte (+24h) made its sign (and +0Ch too, unless
; [MODE_FLAGS] 1008h); warns "Arithmetic overflow" when that warning is on.
CHECK_OVERFLOW:	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]	;@0AADC
	cbw	;@0AAE0
	mov	byte ptr es:[bp+OPND_VALUE_TOP], ah	;@0AAE1
	test	word ptr ds:[MODE_FLAGS], 1008h	;@0AAE5
	jne	@@1	;@0AAEB
	mov	al, ah	;@0AAED
	cbw	;@0AAEF
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@0AAF0
@@1:	test	word ptr ds:[WARNING_FLAGS], 1000h	;@0AAF4
	je	@@2	;@0AAFA
	mov	cx, 802Ch	;@0AAFC
	jmp	ERROR_REPORT	;@0AAFF
@@2:	ret	;@0AB02
; ERROR_OUT_OF_RANGE: "Value out of range" (14h), the value cleared (VALUE_ERROR).
ERROR_OUT_OF_RANGE:	mov	cx, 14h	;@0AB03

; VALUE_ERROR: the operand ES:BP's value cleared, then ERROR_REPORT of CX.
VALUE_ERROR:	xor	ax, ax	;@0AB06
	mov	word ptr es:[bp+OPND_VALUE], ax	;@0AB08
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@0AB0C
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al	;@0AB10
	jmp	ERROR_REPORT	;@0AB14

; CHECK_VALUE_SIGN: a value's upper part must be its sign: else CHECK_OVERFLOW.
CHECK_VALUE_SIGN:	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]	;@0AB17
	and	al, al	;@0AB1B
	je	@@1	;@0AB1D
	cmp	al, 0FFh	;@0AB1F
	jne	CHECK_OVERFLOW	;@0AB21
@@1:	test	word ptr ds:[MODE_FLAGS], 1008h	;@0AB23
	jne	@@2	;@0AB29
	cbw	;@0AB2B
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]	;@0AB2C
	jne	CHECK_OVERFLOW	;@0AB30
@@2:	ret	;@0AB32
	even	;@0AB33

; RESOLVE_OPERAND: an operand whose number is still text (OPND_FLAGS bit 0, OPND_NUMBER_NAME the
; kind 0Bh symbol named by the number) gets its value: NUMBER_VALUE_BUFFER (AH = OPND_FLAGS bit 1)
; converts the text into OPND_VALUE, OPND_VALUE_HIGH and OPND_VALUE_TOP, and OPND_NUMBER_NAME and
; the flag are cleared; any other operand is left as it is.
RESOLVE_OPERAND:	test	byte ptr es:[bp+OPND_FLAGS], 1	;@0AB34
	je	@@1	;@0AB39
	mov	ah, byte ptr es:[bp+OPND_FLAGS]	;@0AB3B
	and	ah, 2	;@0AB3F
	push	es	;@0AB42
	push	bp	;@0AB43
	push	ax	;@0AB44
	mov	ax, word ptr es:[bp+8]	;@0AB45
	call	far ptr HANDLE_ADDRESS	;@0AB49
	pop	ax	;@0AB4E
	call	SYMBOL_NAME	;@0AB4F
	call	NUMBER_VALUE_BUFFER	;@0AB52
	pop	bp	;@0AB55
	pop	es	;@0AB56
	mov	ax, word ptr [bx]	;@0AB57
	mov	word ptr es:[bp+OPND_VALUE], ax	;@0AB59
	mov	al, byte ptr [bx+4]	;@0AB5D
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al	;@0AB60
	mov	ax, word ptr [bx+2]	;@0AB64
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax	;@0AB67
	mov	word ptr es:[bp+OPND_NUMBER_NAME], 0	;@0AB6B
	and	byte ptr es:[bp+OPND_FLAGS], 0FEh	;@0AB71
@@1:	ret	;@0AB76
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)	;@0AB77

; TRY_EXPRESSION: parse a MASM expression on trial (TRIAL_PARSE_ACTIVE set, SP saved in
; TRIAL_PARSE_SP, so an error gives the parse up with carry instead of being reported); it must give
; an operand that RESOLVE_REGISTER_OPERAND accepts and leave no token on the line. Success: AL 0
; with zero flag, CHECK_UNDEFINED_OPERAND done. Failure: SI restored, LINE_STATUS_FLAGS bit 0
; cleared, AL FFh with zero flag clear.
TRY_EXPRESSION:	mov	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0FFh	;@0AB78
	push	si	;@0AB7D
	call	@@2	;@0AB7E
	jb	@@1	;@0AB81
	jne	@@1	;@0AB83
	call	RESOLVE_REGISTER_OPERAND	;@0AB85
	jb	@@1	;@0AB88
	jne	@@1	;@0AB8A
	call	NEXT_TOKEN	;@0AB8C
	je	@@1	;@0AB8F
	mov	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0	;@0AB91
	call	CHECK_UNDEFINED_OPERAND	;@0AB96
	xor	al, al	;@0AB99
	pop	dx	;@0AB9B
	ret	;@0AB9C
@@1:	and	byte ptr ds:[LINE_STATUS_FLAGS], 0FEh	;@0AB9D
	pop	si	;@0ABA2
	xor	al, al	;@0ABA3
	mov	byte ptr ds:[TRIAL_PARSE_ACTIVE], al	;@0ABA5
	dec	al	;@0ABA8
	ret	;@0ABAA
@@2:	mov	word ptr ds:[TRIAL_PARSE_SP], sp	;@0ABAB
	jmp	PARSE_EXPR_MASM	;@0ABAF

; PARSE_OPERAND_2: see the comment at PARSE_OPERAND, below.
PARSE_OPERAND_2:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0ABB2
	jne	PARSE_EXPR_IDEAL	;@0ABB8
	call	PARSE_EXPR_MASM	;@0ABBA
	jne	PARSE_OPERAND_RET	;@0ABBD
	jmp	OPERAND_RESOLVE_2	;@0ABBF

; PARSE_OPERAND, PARSE_OPERAND_2: an instruction's or directive's operand: an expression (by
; Ideal's or MASM's rules, PARSE_EXPR_IDEAL or PARSE_EXPR_MASM), then made an operand.
PARSE_OPERAND:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0ABC2
	jne	PARSE_EXPR_IDEAL	;@0ABC8
	call	PARSE_EXPR_MASM	;@0ABCA
	jne	PARSE_OPERAND_RET	;@0ABCD
	jmp	OPERAND_RESOLVE	;@0ABCF
; PARSE_OPERAND_RET: the return for an expression that failed (zero flag clear).
PARSE_OPERAND_RET:	ret	;@0ABD2

; PARSE_EXPR_IDEAL, PARSE_EXPR_MASM: an expression, by the grammar of the mode.
PARSE_EXPR_IDEAL:	call	NEXT_TOKEN	;@0ABD3
	jne	@@9	;@0ABD6
	and	ah, ah	;@0ABD8
	je	@@3	;@0ABDA
	add	si, 2	;@0ABDC
	push	ax	;@0ABDF
	push	dx	;@0ABE0
	call	NEXT_TOKEN	;@0ABE1
	jne	@@1	;@0ABE4
	cmp	ax, word ptr ds:[KW_COMMA]	;@0ABE6
	je	@@1	;@0ABEA
	cmp	ax, word ptr ds:[KW_RBRACKET]	;@0ABEC
	je	@@1	;@0ABF0
	cmp	ax, word ptr ds:[KW_RPAREN]	;@0ABF2
	jne	@@2	;@0ABF6
@@1:	sub	si, 2	;@0ABF8
	pop	dx	;@0ABFB
	pop	ax	;@0ABFC
	jmp	EXPR_TERM	;@0ABFD
@@2:	sub	si, 2	;@0AC00
	pop	dx	;@0AC03
	pop	ax	;@0AC04
@@3:	test	word ptr ds:[MODE_FLAGS], 8	;@0AC05
	je	@@4	;@0AC0B
	cmp	ax, word ptr ds:[KW_SMALL]	;@0AC0D
	je	@@5	;@0AC11
	cmp	ax, word ptr ds:[KW_LARGE]	;@0AC13
	je	@@7	;@0AC17
@@4:	call	EXPR_TYPE_PREFIX	;@0AC19
	je	@@10	;@0AC1C
	jmp	EXPR_DOT_CHAIN	;@0AC1E
@@5:	add	si, 2	;@0AC21
	call	PARSE_EXPR_IDEAL	;@0AC24
	je	@@6	;@0AC27
	call	ERROR_NEED_EXPRESSION	;@0AC29
@@6:	jmp	OPERAND_SMALL	;@0AC2C
@@7:	add	si, 2	;@0AC2F
	call	PARSE_EXPR_IDEAL	;@0AC32
	je	@@8	;@0AC35
	call	ERROR_NEED_EXPRESSION	;@0AC37
@@8:	jmp	OPERAND_LARGE	;@0AC3A
@@9:	ret	;@0AC3D
@@10:	call	NEXT_TOKEN	;@0AC3E
	jne	@@11	;@0AC41
	cmp	ax, word ptr ds:[KW_PTR]	;@0AC43
	jne	@@13	;@0AC47
	add	si, 2	;@0AC49
@@11:	push	es	;@0AC4C
	push	bp	;@0AC4D
	call	PARSE_EXPR_IDEAL	;@0AC4E
	pop	di	;@0AC51
	pop	ax	;@0AC52
	je	@@12	;@0AC53
	call	ERROR_NEED_POINTER_EXPR	;@0AC55
@@12:	jmp	OPERAND_PTR_MEMORY	;@0AC58
@@13:	cmp	ax, word ptr ds:[KW_HIGH]	;@0AC5B
	jne	@@15	;@0AC5F
	add	si, 2	;@0AC61
	push	es	;@0AC64
	push	bp	;@0AC65
	call	PARSE_EXPR_IDEAL	;@0AC66
	pop	di	;@0AC69
	pop	ax	;@0AC6A
	je	@@14	;@0AC6B
	call	ERROR_NEED_POINTER_EXPR	;@0AC6D
@@14:	jmp	OPERAND_TYPE_HIGH	;@0AC70
@@15:	cmp	ax, word ptr ds:[KW_LOW]	;@0AC73
	jne	@@11	;@0AC77
	add	si, 2	;@0AC79
	push	es	;@0AC7C
	push	bp	;@0AC7D
	call	PARSE_EXPR_IDEAL	;@0AC7E
	pop	di	;@0AC81
	pop	ax	;@0AC82
	je	@@16	;@0AC83
	call	ERROR_NEED_POINTER_EXPR	;@0AC85
@@16:	jmp	OPERAND_TYPE_LOW	;@0AC88

; PARSE_ST: a coprocessor stack operand: ST or ST(i).
PARSE_ST:	call	NEXT_TOKEN	;@0AC8B
	jne	@@1	;@0AC8E
	cmp	ax, word ptr ds:[KW_ST]	;@0AC90
	jne	@@1	;@0AC94
	add	si, 2	;@0AC96
	call	PARSE_OPERAND_2	;@0AC99
	jne	@@2	;@0AC9C
@@1:	ret	;@0AC9E
@@2:	call	NEW_OPERAND	;@0AC9F
	xor	al, al	;@0ACA2
	ret	;@0ACA4

; TYPE_OR_NAME: the next token as a type: a type prefix (EXPR_TYPE_PREFIX: a type keyword, a
; record or a structure name), or else any other name made an operand that refers to it as an
; undefined symbol (OPERAND_UNDEFINED_TYPE: OPND_SYMBOL set, LINE_STATUS_FLAGS bit 0 set unless
; PASS_FLAGS 0Bh); AL FFh with zero flag clear when the token is no name (NOT_A_NAME); zero flag
; clear (AL not set) when there is no token.
TYPE_OR_NAME:	call	NEXT_TOKEN	;@0ACA5
	jne	PARSE_ST_RET	;@0ACA8
	call	EXPR_TYPE_PREFIX	;@0ACAA
	jne	@@1	;@0ACAD
	ret	;@0ACAF
@@1:	call	NOT_A_NAME	;@0ACB0
	je	@@2	;@0ACB3
	add	si, 2	;@0ACB5
	jmp	OPERAND_UNDEFINED_TYPE	;@0ACB8
@@2:	xor	al, al	;@0ACBB
	dec	al	;@0ACBD
; PARSE_ST_RET: the return shared by TYPE_OR_NAME and TYPE_PREFIX_TOKEN (no type found).
PARSE_ST_RET:	ret	;@0ACBF

; TYPE_PREFIX_TOKEN: EXPR_TYPE_PREFIX on the next token.
TYPE_PREFIX_TOKEN:	call	NEXT_TOKEN	;@0ACC0
	jne	PARSE_ST_RET	;@0ACC3

; EXPR_TYPE_PREFIX: a type before an operand: a type keyword (BYTE, WORD, ... the 14 keywords at
; 586Ch, handlers in TYPE_PREFIX_HANDLERS, the table at 1F48h), in Ideal mode TYPE followed by an
; expression, or a record name (OPERAND_SIZED_TYPE) or structure name (OPERAND_STRUC_TYPE); zero
; flag clear when the token is none of these.
EXPR_TYPE_PREFIX:	push	ss	;@0ACC5
	pop	es	;@0ACC6
	mov	di, KW_PTR+02h	;@0ACC7
	mov	cx, 0Eh	;@0ACCA
	repne scasw	;@0ACCD
	jne	@@1	;@0ACCF
	add	si, 2	;@0ACD1
	mov	bx, 0Dh	;@0ACD4
	sub	bx, cx	;@0ACD7
	shl	bx, 1	;@0ACD9
	jmp	word ptr [bx+TYPE_PREFIX_HANDLERS]	;@0ACDB
@@1:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0ACDF
	je	@@3	;@0ACE5
	cmp	ax, word ptr ds:[KW_TYPE]	;@0ACE7
	jne	@@3	;@0ACEB
	add	si, 2	;@0ACED
	call	PARSE_EXPR_IDEAL	;@0ACF0
	je	@@2	;@0ACF3
	call	ERROR_NEED_POINTER_EXPR	;@0ACF5
@@2:	xor	al, al	;@0ACF8
	ret	;@0ACFA
@@3:	and	dh, dh	;@0ACFB
	je	@@5	;@0ACFD
	mov	ax, dx	;@0ACFF
	call	IS_RECORD_OR_STRUC	;@0AD01
	jne	@@6	;@0AD04
	add	si, 2	;@0AD06
	call	IS_RECORD	;@0AD09
	je	@@4	;@0AD0C
	jmp	OPERAND_STRUC_TYPE	;@0AD0E
@@4:	jmp	OPERAND_SIZED_TYPE	;@0AD11
@@5:	xor	al, al	;@0AD14
	dec	al	;@0AD16
@@6:	ret	;@0AD18

; EXPR_DOT_CHAIN: Ideal mode's expression below the type prefixes: an expression from
; EXPR_OR_LEVEL down, with any SYMTYPE in front (EVAL_SYMTYPE) and any "segment:"
; override (TRIAL_FAIL_OR_COLON), followed by any ".member" names (OPERAND_DOT_MEMBER; "Need
; structure member name" when no name follows the dot).
EXPR_DOT_CHAIN:	call	NEXT_TOKEN	;@0AD19
	jne	@@4	;@0AD1C
	call	@@6	;@0AD1E
	jne	@@4	;@0AD21
@@1:	call	NEXT_TOKEN	;@0AD23
	jne	@@3	;@0AD26
	cmp	ax, word ptr ds:[KW_DOT]	;@0AD28
	jne	@@3	;@0AD2C
	add	si, 2	;@0AD2E
	call	NEXT_TOKEN	;@0AD31
	jne	@@2	;@0AD34
	mov	ax, dx	;@0AD36
	call	NOT_A_NAME	;@0AD38
	je	@@2	;@0AD3B
	add	si, 2	;@0AD3D
	call	OPERAND_DOT_MEMBER	;@0AD40
	jmp	@@1	;@0AD43
@@2:	mov	cx, 0Ch	;@0AD45
	call	ERROR_REPORT	;@0AD48
@@3:	xor	al, al	;@0AD4B
@@4:	ret	;@0AD4D
@@5:	call	NEXT_TOKEN	;@0AD4E
	jne	@@9	;@0AD51
@@6:	call	@@11	;@0AD53
	jne	@@9	;@0AD56
	call	NEXT_TOKEN	;@0AD58
	jne	@@8	;@0AD5B
	cmp	ax, word ptr ds:[KW_COLON]	;@0AD5D
	jne	@@8	;@0AD61
	add	si, 2	;@0AD63
	push	es	;@0AD66
	push	bp	;@0AD67
	call	@@5	;@0AD68
	pop	di	;@0AD6B
	pop	ax	;@0AD6C
	je	@@7	;@0AD6D
	call	ERROR_NEED_POINTER_EXPR	;@0AD6F
@@7:	jmp	TRIAL_FAIL_OR_COLON	;@0AD72
@@8:	xor	al, al	;@0AD75
@@9:	ret	;@0AD77
@@10:	call	NEXT_TOKEN	;@0AD78
	jne	@@13	;@0AD7B
@@11:	cmp	ax, word ptr ds:[KW_SYMTYPE]	;@0AD7D
	jne	EXPR_OR_LEVEL	;@0AD81
	add	si, 2	;@0AD83
	call	@@10	;@0AD86
	je	@@12	;@0AD89
	call	ERROR_NEED_EXPRESSION	;@0AD8B
@@12:	jmp	EVAL_SYMTYPE	;@0AD8E
@@13:	ret	;@0AD91
; EXPR_OR_LEVEL: an expression at the lowest precedence, for both modes: terms joined by OR and XOR
; (EXPR_OR, EXPR_XOR); its local labels parse the levels below it: terms joined by AND (EXPR_AND), a
; NOT prefix (EXPR_NOT), and an EXPR_ADD_LOOP expression with any relational operators
; (EXPR_RELATIONAL). A missing operand after an operator is "Need expression"
; (ERROR_NEED_EXPRESSION).
EXPR_OR_LEVEL:	call	@@8	;@0AD92
	jne	@@6	;@0AD95
@@1:	call	NEXT_TOKEN	;@0AD97
	jne	@@5	;@0AD9A
	cmp	ax, word ptr ds:[KW_OR]	;@0AD9C
	jne	@@3	;@0ADA0
	add	si, 2	;@0ADA2
	push	es	;@0ADA5
	push	bp	;@0ADA6
	call	@@7	;@0ADA7
	pop	di	;@0ADAA
	pop	ax	;@0ADAB
	je	@@2	;@0ADAC
	call	ERROR_NEED_EXPRESSION	;@0ADAE
@@2:	call	EXPR_OR	;@0ADB1
	jmp	@@1	;@0ADB4
@@3:	cmp	ax, word ptr ds:[KW_XOR]	;@0ADB6
	jne	@@5	;@0ADBA
	add	si, 2	;@0ADBC
	push	es	;@0ADBF
	push	bp	;@0ADC0
	call	@@7	;@0ADC1
	pop	di	;@0ADC4
	pop	ax	;@0ADC5
	je	@@4	;@0ADC6
	call	ERROR_NEED_EXPRESSION	;@0ADC8
@@4:	call	EXPR_XOR	;@0ADCB
	jmp	@@1	;@0ADCE
@@5:	xor	al, al	;@0ADD0
@@6:	ret	;@0ADD2
@@7:	call	NEXT_TOKEN	;@0ADD3
	jne	@@12	;@0ADD6
@@8:	call	@@14	;@0ADD8
	jne	@@12	;@0ADDB
@@9:	call	NEXT_TOKEN	;@0ADDD
	jne	@@11	;@0ADE0
	cmp	ax, word ptr ds:[KW_AND]	;@0ADE2
	jne	@@11	;@0ADE6
	add	si, 2	;@0ADE8
	push	es	;@0ADEB
	push	bp	;@0ADEC
	call	@@13	;@0ADED
	pop	di	;@0ADF0
	pop	ax	;@0ADF1
	je	@@10	;@0ADF2
	call	ERROR_NEED_EXPRESSION	;@0ADF4
@@10:	call	EXPR_AND	;@0ADF7
	jmp	@@9	;@0ADFA
@@11:	xor	al, al	;@0ADFC
@@12:	ret	;@0ADFE
@@13:	call	NEXT_TOKEN	;@0ADFF
	jne	@@16	;@0AE02
@@14:	cmp	ax, word ptr ds:[KW_NOT]	;@0AE04
	jne	@@17	;@0AE08
	add	si, 2	;@0AE0A
	call	@@13	;@0AE0D
	je	@@15	;@0AE10
	call	ERROR_NEED_EXPRESSION	;@0AE12
@@15:	jmp	EXPR_NOT	;@0AE15
@@16:	ret	;@0AE18
@@17:	call	EXPR_ADD_LOOP	;@0AE19
	jne	EXPR_RELATIONAL_RET	;@0AE1C
; EXPR_RELATIONAL, EXPR_RELATIONAL_OP: a relational operator (EQ ... GE) and its right operand, by
; RELATIONAL_OP_HANDLERS.
EXPR_RELATIONAL	label	near
@@18:	call	NEXT_TOKEN	;@0AE1E
	jne	@@19	;@0AE21
	mov	bx, es	;@0AE23
	push	ss	;@0AE25
	pop	es	;@0AE26
	mov	di, KW_NOT+02h	;@0AE27
	mov	cx, 6	;@0AE2A
	repne scasw	;@0AE2D
	mov	es, bx	;@0AE2F
	je	EXPR_RELATIONAL_OP	;@0AE31
@@19:	xor	al, al	;@0AE33
; EXPR_RELATIONAL_RET: return: a jump island placed after EXPR_RELATIONAL.
EXPR_RELATIONAL_RET	label	near
@@20:	ret	;@0AE35
EXPR_RELATIONAL_OP	label	near
@@21:	add	si, 2	;@0AE36
	mov	bx, 5	;@0AE39
	sub	bx, cx	;@0AE3C
	shl	bx, 1	;@0AE3E
	jmp	word ptr [bx+RELATIONAL_OP_HANDLERS]	;@0AE40
OP_EQ	label	near
	push	es	;@0AE44
	push	bp	;@0AE45
	call	EXPR_ADD_LEVEL	;@0AE46
	pop	di	;@0AE49
	pop	ax	;@0AE4A
	je	@@22	;@0AE4B
	call	ERROR_NEED_EXPRESSION	;@0AE4D
@@22:	call	EXPR_EQ	;@0AE50
	jmp	EXPR_RELATIONAL	;@0AE53
OP_NE	label	near
	push	es	;@0AE55
	push	bp	;@0AE56
	call	EXPR_ADD_LEVEL	;@0AE57
	pop	di	;@0AE5A
	pop	ax	;@0AE5B
	je	@@23	;@0AE5C
	call	ERROR_NEED_EXPRESSION	;@0AE5E
@@23:	call	EXPR_NE	;@0AE61
	jmp	EXPR_RELATIONAL	;@0AE64
OP_LT	label	near
	push	es	;@0AE66
	push	bp	;@0AE67
	call	EXPR_ADD_LEVEL	;@0AE68
	pop	di	;@0AE6B
	pop	ax	;@0AE6C
	je	@@24	;@0AE6D
	call	ERROR_NEED_EXPRESSION	;@0AE6F
@@24:	call	EXPR_LT	;@0AE72
	jmp	EXPR_RELATIONAL	;@0AE75
OP_LE	label	near
	push	es	;@0AE77
	push	bp	;@0AE78
	call	EXPR_ADD_LEVEL	;@0AE79
	pop	di	;@0AE7C
	pop	ax	;@0AE7D
	je	@@25	;@0AE7E
	call	ERROR_NEED_EXPRESSION	;@0AE80
@@25:	call	EXPR_LE	;@0AE83
	jmp	EXPR_RELATIONAL	;@0AE86
OP_GT	label	near
	push	es	;@0AE88
	push	bp	;@0AE89
	call	EXPR_ADD_LEVEL	;@0AE8A
	pop	di	;@0AE8D
	pop	ax	;@0AE8E
	je	@@26	;@0AE8F
	call	ERROR_NEED_EXPRESSION	;@0AE91
@@26:	call	EXPR_GT	;@0AE94
	jmp	EXPR_RELATIONAL	;@0AE97
OP_GE	label	near
	push	es	;@0AE99
	push	bp	;@0AE9A
	call	EXPR_ADD_LEVEL	;@0AE9B
	pop	di	;@0AE9E
	pop	ax	;@0AE9F
	je	@@27	;@0AEA0
	call	ERROR_NEED_EXPRESSION	;@0AEA2
@@27:	call	EXPR_GE	;@0AEA5
	jmp	EXPR_RELATIONAL	;@0AEA8
; EXPR_ADD_LEVEL: terms joined by + and -.
EXPR_ADD_LEVEL	label	near
@@28:	call	NEXT_TOKEN	;@0AEAB
	jne	EXPR_ADD_LOOP_RET	;@0AEAE
; EXPR_ADD_LOOP: terms at the multiplication level joined by + and - (EXPR_ADD, EXPR_SUB), from the
; current token.
EXPR_ADD_LOOP	label	near
@@29:	call	EXPR_MUL_TERM	;@0AEB0
	jne	EXPR_ADD_LOOP_RET	;@0AEB3
@@30:	call	NEXT_TOKEN	;@0AEB5
	jne	@@34	;@0AEB8
	cmp	ax, word ptr ds:[KW_PLUS]	;@0AEBA
	jne	@@32	;@0AEBE
	add	si, 2	;@0AEC0
	push	es	;@0AEC3
	push	bp	;@0AEC4
	call	EXPR_MUL_NEXT	;@0AEC5
	pop	di	;@0AEC8
	pop	ax	;@0AEC9
	je	@@31	;@0AECA
	call	ERROR_NEED_EXPRESSION	;@0AECC
@@31:	call	EXPR_ADD	;@0AECF
	jmp	@@30	;@0AED2
@@32:	cmp	ax, word ptr ds:[KW_MINUS]	;@0AED4
	jne	@@34	;@0AED8
	add	si, 2	;@0AEDA
	push	es	;@0AEDD
	push	bp	;@0AEDE
	call	EXPR_MUL_NEXT	;@0AEDF
	pop	di	;@0AEE2
	pop	ax	;@0AEE3
	je	@@33	;@0AEE4
	call	ERROR_NEED_EXPRESSION	;@0AEE6
@@33:	call	EXPR_SUB	;@0AEE9
	jmp	@@30	;@0AEEC
@@34:	xor	al, al	;@0AEEE
; EXPR_ADD_LOOP_RET: return: a jump island placed after EXPR_ADD_LOOP.
EXPR_ADD_LOOP_RET	label	near
@@35:	ret	;@0AEF0

; EXPR_MUL_NEXT, EXPR_MUL_TERM: EXPR_ADD_LOOP's next operand: a token, then a term at the
; multiplication level.
EXPR_MUL_NEXT:	call	NEXT_TOKEN	;@0AEF1
	jne	EXPR_MUL_LEVEL_RET	;@0AEF4
EXPR_MUL_TERM:	call	EXPR_UNARY_2	;@0AEF6
	jne	OP_DIV_RET	;@0AEF9
; EXPR_MUL_LEVEL: the multiplication level after a term: while the next token is *, /, MOD, SHL
; or SHR (the 5 words at 58AAh), its handler (MUL_OP_HANDLERS).
EXPR_MUL_LEVEL:	call	NEXT_TOKEN	;@0AEFB
	jne	@@1	;@0AEFE
	mov	bx, es	;@0AF00
	push	ss	;@0AF02
	pop	es	;@0AF03
	mov	di, KW_MINUS+02h	;@0AF04
	mov	cx, 5	;@0AF07
	repne scasw	;@0AF0A
	mov	es, bx	;@0AF0C
	je	EXPR_MUL_OP	;@0AF0E
@@1:	xor	al, al	;@0AF10
; EXPR_MUL_LEVEL_RET: the return shared by EXPR_MUL_NEXT and EXPR_MUL_LEVEL (zero flag when done).
EXPR_MUL_LEVEL_RET:	ret	;@0AF12
; EXPR_MUL_OP: the operator token found: past it, then a jump to its handler (MUL_OP_HANDLERS)
; by its place in the table.
EXPR_MUL_OP:	add	si, 2	;@0AF13
	mov	bx, 4	;@0AF16
	sub	bx, cx	;@0AF19
	shl	bx, 1	;@0AF1B
	jmp	word ptr [bx+MUL_OP_HANDLERS]	;@0AF1D

; OP_MUL: the operator *.
OP_MUL:	push	es	;@0AF21
	push	bp	;@0AF22
	call	EXPR_UNARY	;@0AF23
	pop	di	;@0AF26
	pop	ax	;@0AF27
	je	@@1	;@0AF28
	call	ERROR_NEED_EXPRESSION	;@0AF2A
@@1:	call	EXPR_MUL	;@0AF2D
	jmp	EXPR_MUL_LEVEL	;@0AF30

; OP_DIV: the operator /.
OP_DIV:	push	es	;@0AF32
	push	bp	;@0AF33
	call	EXPR_UNARY	;@0AF34
	pop	di	;@0AF37
	pop	ax	;@0AF38
	je	@@2	;@0AF39
	call	ERROR_NEED_EXPRESSION	;@0AF3B
@@2:	call	EXPR_DIV	;@0AF3E
	jmp	EXPR_MUL_LEVEL	;@0AF41
; OP_DIV_RET: a return placed after OP_DIV: EXPR_MUL_TERM's exit when no term was parsed.
OP_DIV_RET:	ret	;@0AF43

; OP_MOD: the operator MOD.
OP_MOD:	push	es	;@0AF44
	push	bp	;@0AF45
	call	EXPR_UNARY	;@0AF46
	pop	di	;@0AF49
	pop	ax	;@0AF4A
	je	@@1	;@0AF4B
	call	ERROR_NEED_EXPRESSION	;@0AF4D
@@1:	call	EXPR_MOD	;@0AF50
	jmp	EXPR_MUL_LEVEL	;@0AF53

; OP_SHR: the operator SHR.
OP_SHR:	push	es	;@0AF55
	push	bp	;@0AF56
	call	EXPR_UNARY	;@0AF57
	pop	di	;@0AF5A
	pop	ax	;@0AF5B
	je	@@2	;@0AF5C
	call	ERROR_NEED_EXPRESSION	;@0AF5E
@@2:	call	EXPR_SHR	;@0AF61
	jmp	EXPR_MUL_LEVEL	;@0AF64

; OP_SHL: the operator SHL.
OP_SHL:	push	es	;@0AF66
	push	bp	;@0AF67
	call	EXPR_UNARY	;@0AF68
	pop	di	;@0AF6B
	pop	ax	;@0AF6C
	je	@@3	;@0AF6D
	call	ERROR_NEED_EXPRESSION	;@0AF6F
@@3:	call	EXPR_SHL	;@0AF72
	jmp	EXPR_MUL_LEVEL	;@0AF75

; EXPR_UNARY, EXPR_UNARY_2: a term at the unary level: in Ideal mode one with any leading + and -
; signs (EXPR_SIGNED, EXPR_UNARY_PLUS), in MASM mode one with the unary operators TYPE, HIGH, LOW,
; OFFSET, SEG and THIS (EXPR_UNARY_OPS, EXPR_UNARY_OPS_2); EXPR_UNARY reads the next token first,
; EXPR_UNARY_2 starts from the token in AX.
EXPR_UNARY:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0AF77
	jne	EXPR_SIGNED	;@0AF7D
	jmp	EXPR_UNARY_OPS	;@0AF7F
EXPR_UNARY_2:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0AF82
	jne	EXPR_UNARY_PLUS	;@0AF88
	jmp	EXPR_UNARY_OPS_2	;@0AF8A

; EXPR_SIGNED, EXPR_UNARY_PLUS, EXPR_UNARY_MINUS: a term with any leading unary + and - signs (-
; through NEGATE_OPERAND; "Need expression" when nothing follows a sign); EXPR_UNARY_PLUS and
; EXPR_UNARY_MINUS start with the token already in AX. After the signs, in Ideal mode (MODE_FLAGS
; bit 1000h) HIGH and LOW (HIGH_BODY, LOW_BODY), the keyword operators OFFSET, SEG, THIS, "[",
; "(", LENGTH, SIZE, MASK and WIDTH (EXPR_TERM_OP), else EXPR_TERM; in MASM mode
; EXPR_MEMBER_CHAIN. NZ when there is no term.
EXPR_SIGNED:	call	NEXT_TOKEN	;@0AF8D
	jne	EXPR_UNARY_2_RET	;@0AF90
EXPR_UNARY_PLUS:	cmp	ax, word ptr ds:[KW_PLUS]	;@0AF92
	jne	EXPR_UNARY_MINUS	;@0AF96
	add	si, 2	;@0AF98
	call	EXPR_SIGNED	;@0AF9B
	je	EXPR_UNARY_2_RET	;@0AF9E
	jmp	ERROR_NEED_EXPRESSION	;@0AFA0
; EXPR_UNARY_2_RET: the return shared by EXPR_SIGNED and EXPR_UNARY_PLUS (no token, or a + term
; parsed).
EXPR_UNARY_2_RET:	ret	;@0AFA3
EXPR_UNARY_MINUS:	cmp	ax, word ptr ds:[KW_MINUS]	;@0AFA4
	jne	@@2	;@0AFA8
	add	si, 2	;@0AFAA
	call	EXPR_SIGNED	;@0AFAD
	je	@@1	;@0AFB0
	call	ERROR_NEED_EXPRESSION	;@0AFB2
@@1:	jmp	NEGATE_OPERAND	;@0AFB5
@@2:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0AFB8
	jne	@@4	;@0AFBE
	jmp	EXPR_MEMBER_CHAIN	;@0AFC0
@@3:	call	NEXT_TOKEN	;@0AFC3
	jne	@@8	;@0AFC6
@@4:	cmp	ax, word ptr ds:[KW_HIGH]	;@0AFC8
	jne	@@6	;@0AFCC
	add	si, 2	;@0AFCE
	call	@@3	;@0AFD1
	je	@@5	;@0AFD4
	call	ERROR_NEED_EXPRESSION	;@0AFD6
@@5:	jmp	HIGH_BODY	;@0AFD9
@@6:	cmp	ax, word ptr ds:[KW_LOW]	;@0AFDC
	jne	@@9	;@0AFE0
	add	si, 2	;@0AFE2
	call	@@3	;@0AFE5
	je	@@7	;@0AFE8
	call	ERROR_NEED_EXPRESSION	;@0AFEA
@@7:	jmp	LOW_BODY	;@0AFED
@@8:	ret	;@0AFF0
@@9:	push	ss	;@0AFF1
	pop	es	;@0AFF2
	mov	di, KW_OFFSET	;@0AFF3
	mov	cx, 9	;@0AFF6
	repne scasw	;@0AFF9
	je	EXPR_TERM_OP	;@0AFFB

; EXPR_TERM: a term's symbol: $, NOTHING, or a symbol's value.
EXPR_TERM:	and	ah, ah	;@0AFFD
	je	@@3	;@0AFFF
	add	si, 2	;@0B001
	cmp	ax, word ptr ds:[KW_DOLLAR]	;@0B004
	je	@@1	;@0B008
	cmp	ax, word ptr ds:[KW_NOTHING]	;@0B00A
	je	@@2	;@0B00E
	jmp	TERM_SYMBOL	;@0B010
@@1:	jmp	TERM_DOLLAR	;@0B013
@@2:	jmp	NEW_OPERAND	;@0B016
@@3:	xor	al, al	;@0B019
	dec	al	;@0B01B
	ret	;@0B01D

; EXPR_TERM_OP: a term's keyword operator (the table at TERM_OP_HANDLERS).
EXPR_TERM_OP:	add	si, 2	;@0B01E
	mov	bx, 8	;@0B021
	sub	bx, cx	;@0B024
	shl	bx, 1	;@0B026
	jmp	word ptr [bx+TERM_OP_HANDLERS]	;@0B028

; TERM_OFFSET, TERM_SEG, TERM_THIS, TERM_LENGTH, TERM_SIZE, TERM_MASK, TERM_WIDTH: a term's
; operator (the table at TERM_OP_HANDLERS, by the keywords at KW_OFFSET): its operand parsed, then its value.
TERM_OFFSET:	call	PARSE_EXPR_IDEAL	;@0B02C
	je	@@1	;@0B02F
	call	ERROR_NEED_POINTER_EXPR	;@0B031
@@1:	jmp	EVAL_OFFSET	;@0B034
TERM_SEG:	call	PARSE_EXPR_IDEAL	;@0B037
	je	@@1	;@0B03A
	call	ERROR_NEED_POINTER_EXPR	;@0B03C
@@1:	jmp	EVAL_SEG	;@0B03F
TERM_SIZE:	call	NEXT_TOKEN	;@0B042
	jne	TERM_RETRY_SYMBOL	;@0B045
	mov	ax, dx	;@0B047
	call	NOT_A_NAME	;@0B049
	je	TERM_RETRY_SYMBOL	;@0B04C
	add	si, 2	;@0B04E
	jmp	EVAL_SIZE	;@0B051
TERM_LENGTH:	call	NEXT_TOKEN	;@0B054
	jne	TERM_RETRY_SYMBOL	;@0B057
	mov	ax, dx	;@0B059
	call	NOT_A_NAME	;@0B05B
	je	TERM_RETRY_SYMBOL	;@0B05E
	add	si, 2	;@0B060
	jmp	EVAL_LENGTH	;@0B063

; TERM_RETRY_SYMBOL, TERM_RETRY_SYMBOL_2: back up a token and take it as a plain symbol term.
TERM_RETRY_SYMBOL:	sub	si, 2	;@0B066
	call	NEXT_TOKEN	;@0B069
	add	si, 2	;@0B06C
	jmp	TERM_SYMBOL	;@0B06F
TERM_MASK:	call	NEXT_TOKEN	;@0B072
	jne	TERM_RETRY_SYMBOL	;@0B075
	mov	ax, dx	;@0B077
	call	NOT_A_NAME	;@0B079
	je	TERM_RETRY_SYMBOL	;@0B07C
	add	si, 2	;@0B07E
	jmp	EVAL_MASK	;@0B081
TERM_WIDTH:	call	NEXT_TOKEN	;@0B084
	jne	TERM_RETRY_SYMBOL	;@0B087
	mov	ax, dx	;@0B089
	call	NOT_A_NAME	;@0B08B
	je	TERM_RETRY_SYMBOL	;@0B08E
	add	si, 2	;@0B090
	jmp	EVAL_WIDTH	;@0B093
TERM_THIS:	call	TYPE_PREFIX_TOKEN	;@0B096
	je	@@1	;@0B099
	mov	cx, 7	;@0B09B
	call	PARSE_ERROR	;@0B09E
	call	NEW_MEMORY_OPERAND	;@0B0A1
@@1:	jmp	TERM_LOCATION	;@0B0A4

; TERM_BRACKET: the term "[...]".
TERM_BRACKET:	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]	;@0B0A7
	jb	IDEAL_EXPR_TOO_COMPLEX	;@0B0AB
	call	PARSE_EXPR_IDEAL	;@0B0AD
	je	@@2	;@0B0B0
	call	ERROR_NEED_POINTER_EXPR	;@0B0B2
@@2:	call	NEXT_TOKEN	;@0B0B5
	jne	@@3	;@0B0B8
	cmp	ax, word ptr ds:[KW_RBRACKET]	;@0B0BA
	jne	@@3	;@0B0BE
	add	si, 2	;@0B0C0
	jmp	short @@4	;@0B0C3
@@3:	call	ERROR_NEED_BRACKET	;@0B0C5
@@4:	jmp	CONVERT_TO_MEMORY	;@0B0C8
TERM_PAREN	label	near
	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]	;@0B0CB
	jb	IDEAL_EXPR_TOO_COMPLEX	;@0B0CF
	call	PARSE_EXPR_IDEAL	;@0B0D1
	je	@@5	;@0B0D4
	call	ERROR_NEED_EXPRESSION	;@0B0D6
@@5:	call	NEXT_TOKEN	;@0B0D9
	jne	@@6	;@0B0DC
	cmp	ax, word ptr ds:[KW_RPAREN]	;@0B0DE
	jne	@@6	;@0B0E2
	add	si, 2	;@0B0E4
	jmp	short @@7	;@0B0E7
@@6:	call	ERROR_NEED_PAREN	;@0B0E9
@@7:	xor	al, al	;@0B0EC
	ret	;@0B0EE
; IDEAL_EXPR_TOO_COMPLEX: "Expression too complex" (error 75h), when the Ideal expression parser
; would run past EXPR_STACK_LIMIT.
IDEAL_EXPR_TOO_COMPLEX	label	near
@@8:	mov	cx, 4075h	;@0B0EF
	jmp	ERROR_REPORT	;@0B0F2

; PARSE_EXPR_MASM: see the comment at PARSE_EXPR_IDEAL, above.
PARSE_EXPR_MASM:	call	NEXT_TOKEN	;@0B0F5
	jne	@@5	;@0B0F8
	and	ah, ah	;@0B0FA
	je	@@3	;@0B0FC
	add	si, 2	;@0B0FE
	push	ax	;@0B101
	push	dx	;@0B102
	call	NEXT_TOKEN	;@0B103
	jne	@@1	;@0B106
	cmp	ax, word ptr ds:[KW_COMMA]	;@0B108
	je	@@1	;@0B10C
	cmp	ax, word ptr ds:[KW_RBRACKET]	;@0B10E
	je	@@1	;@0B112
	cmp	ax, word ptr ds:[KW_RPAREN]	;@0B114
	jne	@@2	;@0B118
@@1:	sub	si, 2	;@0B11A
	pop	dx	;@0B11D
	pop	ax	;@0B11E
	jmp	EXPR_TERM	;@0B11F
@@2:	sub	si, 2	;@0B122
	pop	dx	;@0B125
	pop	ax	;@0B126
@@3:	cmp	ax, word ptr ds:[KW_SHORT]	;@0B127
	je	@@6	;@0B12B
	cmp	ax, word ptr ds:[KW_DOT_TYPE]	;@0B12D
	je	@@8	;@0B131
	test	word ptr ds:[MODE_FLAGS], 8	;@0B133
	je	@@4	;@0B139
	cmp	ax, word ptr ds:[KW_SMALL]	;@0B13B
	je	@@10	;@0B13F
	cmp	ax, word ptr ds:[KW_LARGE]	;@0B141
	je	@@12	;@0B145
@@4:	jmp	EXPR_OR_LEVEL	;@0B147
@@5:	ret	;@0B14A
@@6:	add	si, 2	;@0B14B
	call	PARSE_EXPR_MASM	;@0B14E
	je	@@7	;@0B151
	call	ERROR_NEED_EXPRESSION	;@0B153
@@7:	jmp	OPERAND_MAKE_TYPE	;@0B156
@@8:	add	si, 2	;@0B159
	mov	al, byte ptr ds:[ERRORS_HELD_OFF]	;@0B15C
	push	ax	;@0B15F
	mov	byte ptr ds:[ERRORS_HELD_OFF], 0FFh	;@0B160
	call	PARSE_EXPR_MASM	;@0B165
	pop	ax	;@0B168
	mov	byte ptr ds:[ERRORS_HELD_OFF], 0	;@0B169
	je	@@9	;@0B16E
	call	ERROR_NEED_EXPRESSION	;@0B170
@@9:	jmp	EVAL_DOT_TYPE	;@0B173
@@10:	add	si, 2	;@0B176
	call	PARSE_EXPR_MASM	;@0B179
	je	@@11	;@0B17C
	call	ERROR_NEED_EXPRESSION	;@0B17E
@@11:	jmp	OPERAND_SMALL	;@0B181
@@12:	add	si, 2	;@0B184
	call	PARSE_EXPR_MASM	;@0B187
	je	@@13	;@0B18A
	call	ERROR_NEED_EXPRESSION	;@0B18C
@@13:	jmp	OPERAND_LARGE	;@0B18F

; EXPR_UNARY_OPS, EXPR_UNARY_OPS_2: MASM mode's unary level: the unary operators TYPE, HIGH, LOW,
; OFFSET, SEG and THIS (the keywords at 58B4h, KW_TYPE on; the handlers in UNARY_OP_HANDLERS, the
; table at 1F14h, UNARY_OP_DISPATCH); otherwise a term with its ":" overrides (EXPR_COLON_CHAIN),
; and when PTR follows it, "type PTR expression" (PTR_OPERAND). EXPR_UNARY_OPS_2 starts with the
; token already in AX. NZ when there is no term.
EXPR_UNARY_OPS:	call	NEXT_TOKEN	;@0B192
	jne	EXPR_UNARY_OPS_2_RET	;@0B195
EXPR_UNARY_OPS_2:	push	ss	;@0B197
	pop	es	;@0B198
	mov	di, KW_TYPE	;@0B199
	mov	cx, 6	;@0B19C
	repne scasw	;@0B19F
	je	UNARY_OP_DISPATCH	;@0B1A1
	call	EXPR_COLON_CHAIN	;@0B1A3
	jne	EXPR_UNARY_OPS_2_RET	;@0B1A6
	call	NEXT_TOKEN	;@0B1A8
	jne	@@1	;@0B1AB
	cmp	ax, word ptr ds:[KW_PTR]	;@0B1AD
	je	PTR_OPERAND	;@0B1B1
@@1:	xor	al, al	;@0B1B3
; EXPR_UNARY_OPS_2_RET: the return shared by EXPR_UNARY_OPS and EXPR_UNARY_OPS_2 (zero flag when a
; term was parsed).
EXPR_UNARY_OPS_2_RET:	ret	;@0B1B5
; UNARY_OP_DISPATCH: a unary operator keyword found: past it, then a jump to its handler
; (UNARY_OP_HANDLERS) by its place in the table.
UNARY_OP_DISPATCH:	add	si, 2	;@0B1B6
	mov	bx, 5	;@0B1B9
	sub	bx, cx	;@0B1BC
	shl	bx, 1	;@0B1BE
	jmp	word ptr [bx+UNARY_OP_HANDLERS]	;@0B1C0
; PTR_OPERAND: MASM's "type PTR expression", reached from EXPR_UNARY_OPS_2 when PTR follows the left
; term: PTR stepped over, the right operand parsed (UNARY_OPERAND; "Need expression" when missing),
; then OPERAND_PTR_MASM gives it the left operand's size (formerly SHORT_OPERAND).
PTR_OPERAND:	add	si, 2	;@0B1C4
	push	es	;@0B1C7
	push	bp	;@0B1C8
	call	UNARY_OPERAND	;@0B1C9
	pop	di	;@0B1CC
	pop	ax	;@0B1CD
	je	@@1	;@0B1CE
	call	ERROR_NEED_EXPRESSION	;@0B1D0
@@1:	jmp	OPERAND_PTR_MASM	;@0B1D3

; UNARY_HIGH: see the comment at UNARY_TYPE, below.
UNARY_HIGH:	call	UNARY_OPERAND	;@0B1D6
	je	@@2	;@0B1D9
	call	ERROR_NEED_EXPRESSION	;@0B1DB
@@2:	jmp	HIGH_OPERAND	;@0B1DE

; UNARY_LOW: see the comment at UNARY_TYPE, below.
UNARY_LOW:	call	UNARY_OPERAND	;@0B1E1
	je	@@3	;@0B1E4
	call	ERROR_NEED_EXPRESSION	;@0B1E6
@@3:	jmp	LOW_OPERAND	;@0B1E9

; UNARY_OFFSET: see the comment at UNARY_TYPE, below.
UNARY_OFFSET:	call	UNARY_OPERAND	;@0B1EC
	je	@@4	;@0B1EF
	call	ERROR_NEED_EXPRESSION	;@0B1F1
@@4:	jmp	OFFSET_OPERAND	;@0B1F4

; UNARY_SEG: see the comment at UNARY_TYPE, below.
UNARY_SEG:	call	UNARY_OPERAND	;@0B1F7
	je	@@5	;@0B1FA
	call	ERROR_NEED_EXPRESSION	;@0B1FC
@@5:	jmp	SEG_OPERAND	;@0B1FF

; UNARY_THIS: see the comment at UNARY_TYPE, below.
UNARY_THIS:	call	UNARY_OPERAND	;@0B202
	je	@@6	;@0B205
	call	ERROR_NEED_EXPRESSION	;@0B207
@@6:	jmp	THIS_TYPE	;@0B20A

; UNARY_TYPE, UNARY_HIGH, UNARY_LOW, UNARY_OFFSET, UNARY_SEG, UNARY_THIS: each unary operator's
; operand parsed, then its value.
UNARY_TYPE:	call	UNARY_OPERAND	;@0B20D
	je	@@1	;@0B210
	call	ERROR_NEED_EXPRESSION	;@0B212
@@1:	jmp	EVAL_TYPE	;@0B215

; UNARY_OPERAND: an operand in MASM mode: a unary operator's operand (UNARY_TYPE .. UNARY_THIS),
; the right side of PTR (PTR_OPERAND) and a member after "." (EXPR_MEMBER_CHAIN): a name followed
; by ",", "]" or ")" is a plain term (EXPR_TERM); anything else goes through EXPR_UNARY_OPS_2, so
; unary operators nest. NZ when there is no token.
UNARY_OPERAND:	call	NEXT_TOKEN	;@0B218
	jne	@@4	;@0B21B
	and	ah, ah	;@0B21D
	je	@@3	;@0B21F
	add	si, 2	;@0B221
	push	ax	;@0B224
	push	dx	;@0B225
	call	NEXT_TOKEN	;@0B226
	jne	@@1	;@0B229
	cmp	ax, word ptr ds:[KW_COMMA]	;@0B22B
	je	@@1	;@0B22F
	cmp	ax, word ptr ds:[KW_RBRACKET]	;@0B231
	je	@@1	;@0B235
	cmp	ax, word ptr ds:[KW_RPAREN]	;@0B237
	jne	@@2	;@0B23B
@@1:	sub	si, 2	;@0B23D
	pop	dx	;@0B240
	pop	ax	;@0B241
	jmp	EXPR_TERM	;@0B242
@@2:	sub	si, 2	;@0B245
	pop	dx	;@0B248
	pop	ax	;@0B249
@@3:	jmp	EXPR_UNARY_OPS_2	;@0B24A
@@4:	ret	;@0B24D

; EXPR_COLON_CHAIN: a term and any "segment:" overrides after it.
EXPR_COLON_CHAIN:	call	EXPR_UNARY_PLUS	;@0B24E
	jne	@@5	;@0B251
@@1:	call	NEXT_TOKEN	;@0B253
	jne	@@2	;@0B256
	cmp	ax, word ptr ds:[KW_COLON]	;@0B258
	je	@@3	;@0B25C
@@2:	xor	al, al	;@0B25E
	ret	;@0B260
@@3:	add	si, 2	;@0B261
	push	es	;@0B264
	push	bp	;@0B265
	call	EXPR_SIGNED	;@0B266
	pop	di	;@0B269
	pop	ax	;@0B26A
	je	@@4	;@0B26B
	call	ERROR_NEED_EXPRESSION	;@0B26D
@@4:	call	TRIAL_FAIL_OR_COLON	;@0B270
	jmp	@@1	;@0B273
@@5:	ret	;@0B275

; EXPR_MEMBER_CHAIN: a term and any "." members or "[...]" indexes after it.
EXPR_MEMBER_CHAIN:	call	@@8	;@0B276
	jne	@@7	;@0B279
@@1:	call	NEXT_TOKEN	;@0B27B
	jne	@@2	;@0B27E
	cmp	ax, word ptr ds:[KW_DOT]	;@0B280
	je	@@5	;@0B284
	cmp	ax, word ptr ds:[KW_LBRACKET]	;@0B286
	je	@@3	;@0B28A
	cmp	ax, word ptr ds:[KW_LPAREN]	;@0B28C
	je	@@3	;@0B290
@@2:	xor	al, al	;@0B292
	ret	;@0B294
@@3:	push	es	;@0B295
	push	bp	;@0B296
	call	@@8	;@0B297
	pop	di	;@0B29A
	pop	ax	;@0B29B
	je	@@4	;@0B29C
	mov	es, ax	;@0B29E
	mov	bp, di	;@0B2A0
	jmp	@@2	;@0B2A2
@@4:	call	EXPR_ADD	;@0B2A4
	jmp	@@1	;@0B2A7
@@5:	add	si, 2	;@0B2A9
	push	es	;@0B2AC
	push	bp	;@0B2AD
	call	UNARY_OPERAND	;@0B2AE
	pop	di	;@0B2B1
	pop	ax	;@0B2B2
	je	@@6	;@0B2B3
	call	ERROR_NEED_EXPRESSION	;@0B2B5
@@6:	call	EXPR_ADD	;@0B2B8
	jmp	OPERAND_MEMBER_ACCESS	;@0B2BB
@@7:	ret	;@0B2BE
@@8:	push	ss	;@0B2BF
	pop	es	;@0B2C0
	mov	di, KW_LBRACKET	;@0B2C1
	mov	cx, 6	;@0B2C4
	repne scasw	;@0B2C7
	je	@@9	;@0B2C9
	jmp	EXPR_TERM	;@0B2CB
@@9:	add	si, 2	;@0B2CE
	mov	bx, 5	;@0B2D1
	sub	bx, cx	;@0B2D4
	shl	bx, 1	;@0B2D6
	jmp	word ptr [bx+MEMBER_CHAIN_HANDLERS]	;@0B2D8

; OP_BRACKET: MASM's "[...]", as a term or after one (MEMBER_CHAIN_HANDLERS, from
; EXPR_MEMBER_CHAIN, which adds it to the term before it with EXPR_ADD): the expression up to "]"
; (PARSE_EXPR_MASM; "Need expression", "Need right square bracket"; "Expression too complex" past
; EXPR_STACK_LIMIT), then OPERAND_MARK_BRACKETED.
OP_BRACKET:	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]	;@0B2DC
	jb	MASM_EXPR_TOO_COMPLEX	;@0B2E0
	call	PARSE_EXPR_MASM	;@0B2E2
	je	@@10	;@0B2E5
	call	ERROR_NEED_EXPRESSION	;@0B2E7
@@10:	call	NEXT_TOKEN	;@0B2EA
	jne	@@11	;@0B2ED
	cmp	ax, word ptr ds:[KW_RBRACKET]	;@0B2EF
	jne	@@11	;@0B2F3
	add	si, 2	;@0B2F5
	jmp	short @@12	;@0B2F8
@@11:	call	ERROR_NEED_BRACKET	;@0B2FA
@@12:	jmp	OPERAND_MARK_BRACKETED	;@0B2FD
; MASM_EXPR_TOO_COMPLEX: "Expression too complex" (error 75h), when the MASM expression parser would
; run past EXPR_STACK_LIMIT.
MASM_EXPR_TOO_COMPLEX	label	near
@@13:	mov	cx, 4075h	;@0B300
	jmp	ERROR_REPORT	;@0B303
; OP_PAREN: MASM's "(...)", as a term or after one (as OP_BRACKET): the expression up to ")"
; (PARSE_EXPR_MASM; "Need expression", "Need right parenthesis"; "Expression too complex" past
; EXPR_STACK_LIMIT); zero flag.
OP_PAREN	label	near
	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]	;@0B306
	jb	MASM_EXPR_TOO_COMPLEX	;@0B30A
	call	PARSE_EXPR_MASM	;@0B30C
	je	@@14	;@0B30F
	call	ERROR_NEED_EXPRESSION	;@0B311
@@14:	call	NEXT_TOKEN	;@0B314
	jne	@@15	;@0B317
	cmp	ax, word ptr ds:[KW_RPAREN]	;@0B319
	jne	@@15	;@0B31D
	add	si, 2	;@0B31F
	jmp	short @@16	;@0B322
@@15:	call	ERROR_NEED_PAREN	;@0B324
@@16:	xor	al, al	;@0B327
	ret	;@0B329

; OP_LENGTH: the operator LENGTH.
OP_LENGTH:	call	NEXT_TOKEN	;@0B32A
	jne	TERM_RETRY_SYMBOL_2	;@0B32D
	mov	ax, dx	;@0B32F
	call	NOT_A_NAME	;@0B331
	je	TERM_RETRY_SYMBOL_2	;@0B334
	add	si, 2	;@0B336
	jmp	EVAL_LENGTH	;@0B339
; TERM_RETRY_SYMBOL_2: LENGTH, WIDTH, SIZE ... with no name after them: the operator keyword itself
; taken as the term (TERM_SYMBOL).
TERM_RETRY_SYMBOL_2:	sub	si, 2	;@0B33C
	call	NEXT_TOKEN	;@0B33F
	add	si, 2	;@0B342
	jmp	TERM_SYMBOL	;@0B345

; OP_WIDTH: the operator WIDTH.
OP_WIDTH:	call	NEXT_TOKEN	;@0B348
	jne	TERM_RETRY_SYMBOL_2	;@0B34B
	mov	ax, dx	;@0B34D
	call	NOT_A_NAME	;@0B34F
	je	TERM_RETRY_SYMBOL_2	;@0B352
	add	si, 2	;@0B354
	jmp	EVAL_WIDTH	;@0B357

; OP_SIZE: the operator SIZE.
OP_SIZE:	call	NEXT_TOKEN	;@0B35A
	jne	TERM_RETRY_SYMBOL_2	;@0B35D
	mov	ax, dx	;@0B35F
	call	NOT_A_NAME	;@0B361
	je	TERM_RETRY_SYMBOL_2	;@0B364
	add	si, 2	;@0B366
	jmp	EVAL_SIZE	;@0B369

; OP_MASK: the operator MASK.
OP_MASK:	call	NEXT_TOKEN	;@0B36C
	jne	TERM_RETRY_SYMBOL_2	;@0B36F
	mov	ax, dx	;@0B371
	call	NOT_A_NAME	;@0B373
	je	TERM_RETRY_SYMBOL_2	;@0B376
	add	si, 2	;@0B378
	jmp	EVAL_MASK	;@0B37B

; ERROR_NEED_EXPRESSION, ERROR_NEED_POINTER_EXPR: "Need expression" or "Need pointer expression",
; and an empty operand in its place.
ERROR_NEED_EXPRESSION:	mov	cx, 2	;@0B37E
	call	PARSE_ERROR	;@0B381
	push	ax	;@0B384
	push	di	;@0B385
	call	NEW_OPERAND	;@0B386
	pop	di	;@0B389
	pop	ax	;@0B38A
	ret	;@0B38B
ERROR_NEED_POINTER_EXPR:	mov	cx, 3	;@0B38C
	call	PARSE_ERROR	;@0B38F
	push	ax	;@0B392
	push	di	;@0B393
	call	NEW_MEMORY_OPERAND	;@0B394
	pop	di	;@0B397
	pop	ax	;@0B398
	ret	;@0B399

; ERROR_NEED_BRACKET, ERROR_NEED_PAREN: "Need right square bracket", "Need right parenthesis"
; (quietly failing an expression parsed on trial).
ERROR_NEED_BRACKET:	mov	cx, 1	;@0B39A
	jmp	short PARSE_ERROR	;@0B39D
ERROR_NEED_PAREN:	mov	cx, 0	;@0B39F

; PARSE_ERROR: the expression error CX: reported, or (in a trial parse, [TRIAL_PARSE_ACTIVE]) the parse given up
; back to its start.
PARSE_ERROR:	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0	;@0B3A2
	jne	@@1	;@0B3A7
	jmp	ERROR_REPORT	;@0B3A9
@@1:	and	byte ptr ds:[LINE_STATUS_FLAGS], 0FEh	;@0B3AC
	stc	;@0B3B1
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]	;@0B3B2
	ret	;@0B3B6
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)	;@0B3B7

; RECORD_INIT_VALUE: a record's initial value "<...>": its fields' values packed together.
RECORD_INIT_VALUE:	call	far ptr HANDLE_ADDRESS	;@0B3B8
	call	NEXT_TOKEN	;@0B3BD
	jne	@@1	;@0B3C0
	cmp	ax, word ptr ds:[SYM_LT]	;@0B3C2
	je	@@2	;@0B3C6
@@1:	ret	;@0B3C8
@@2:	add	si, 2	;@0B3C9
	push	word ptr ds:[INIT_TOKEN_POS]	;@0B3CC
	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0B3D0
	mov	si, offset INIT_NEXT_FIELD	;@0B3D4
	call	RECORD_DEFAULT_VALUE	;@0B3D7
	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B3DA
	pop	word ptr ds:[INIT_TOKEN_POS]	;@0B3DE
	push	ax	;@0B3E2
	push	dx	;@0B3E3
	call	NEXT_TOKEN	;@0B3E4
	jne	@@4	;@0B3E7
	cmp	ax, word ptr ds:[SYM_GT]	;@0B3E9
	jne	@@5	;@0B3ED
	add	si, 2	;@0B3EF
	xor	al, al	;@0B3F2
@@3:	pop	dx	;@0B3F4
	pop	ax	;@0B3F5
	ret	;@0B3F6
@@4:	mov	cx, 9	;@0B3F7
	jmp	short @@6	;@0B3FA
@@5:	mov	cx, 52h	;@0B3FC
@@6:	call	ERROR_REPORT	;@0B3FF
	xor	al, al	;@0B402
	jmp	@@3	;@0B404
; STRUC_OR_RECORD_DATA: a data definition whose directive is the structure or record name AX,
; without a name (DX zero), like DIR_DB.
STRUC_OR_RECORD_DATA:	xor	dx, dx	;@0B406
; NAMED_STRUC_OR_RECORD_DATA: the same with the name DX, like NAMED_DB: a record (IS_RECORD) by its
; type code and debug type (RECORD_TYPE_INFO's BL and BP), a structure as size code 0Ah (error 49h
; for the structure being defined), each with its value handlers, then DEFINE_DATA.
NAMED_STRUC_OR_RECORD_DATA:	mov	word ptr ds:[DATA_TYPE_SYMBOL], ax	;@0B408
	mov	word ptr ds:[INIT_STRUC_TYPE], ax	;@0B40B
	push	ax	;@0B40E
	call	DIRECTIVE_START	;@0B40F
	pop	bx	;@0B412
	jne	@@2	;@0B413
	call	XREF_NOTE_USE	;@0B415
	mov	ax, bx	;@0B418
	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], offset NEXT_TOKEN	;@0B41A
	call	IS_RECORD	;@0B420
	je	@@3	;@0B423
	cmp	ax, word ptr ds:[CURRENT_STRUCTURE]	;@0B425
	jne	@@1	;@0B429
	and	ax, ax	;@0B42B
	je	@@1	;@0B42D
	mov	cx, 49h	;@0B42F
	jmp	ERROR_REPORT	;@0B432
@@1:	mov	word ptr ds:[DATA_VALUE_HANDLER], offset STRUC_VALUE_ITEM	;@0B435
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset STRUC_RESERVE_ITEM	;@0B43B
	mov	word ptr ds:[DATA_DEBUG_TYPE_INDEX], 0	;@0B441
	mov	al, 0Ah	;@0B447
	jmp	DEFINE_DATA	;@0B449
@@2:	jmp	SKIP_REST_OF_LINE	;@0B44C
@@3:	mov	word ptr ds:[DATA_TYPE_SYMBOL], 0	;@0B44F
	call	far ptr HANDLE_ADDRESS	;@0B455
	push	dx	;@0B45A
	call	RECORD_TYPE_INFO	;@0B45B
	pop	dx	;@0B45E
	mov	word ptr ds:[DATA_DEBUG_TYPE_INDEX], bp	;@0B45F
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset RECORD_VALUE_ITEM	;@0B463
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset DATA_RESERVE_ITEM	;@0B469
	mov	al, bl	;@0B46F
	and	al, 0Fh	;@0B471
	jmp	short DEFINE_DATA	;@0B473

; DIR_DB: the DB directive.
DIR_DB:	xor	dx, dx	;@0B475

; NAMED_DB: name DB.
NAMED_DB:	mov	al, 1	;@0B477
	jmp	short DATA_DIRECTIVE	;@0B479

; DIR_DW: the DW directive.
DIR_DW:	xor	dx, dx	;@0B47B

; NAMED_DW: name DW.
NAMED_DW:	mov	al, 2	;@0B47D
	jmp	short DATA_DIRECTIVE	;@0B47F

; DIR_DD: the DD directive.
DIR_DD:	xor	dx, dx	;@0B481

; NAMED_DD: name DD.
NAMED_DD:	mov	al, 3	;@0B483
	jmp	short DEFINE_DATA_REAL	;@0B485

; DIR_DQ: the DQ directive.
DIR_DQ:	xor	dx, dx	;@0B487

; NAMED_DQ: name DQ.
NAMED_DQ:	mov	al, 4	;@0B489
	jmp	short DEFINE_DATA_REAL	;@0B48B

; DIR_DP: the DP and DF directives.
DIR_DP:	xor	dx, dx	;@0B48D

; NAMED_DP: name DP and name DF.
NAMED_DP:	mov	al, 5	;@0B48F
	jmp	short DATA_DIRECTIVE	;@0B491

; DIR_DT: the DT directive.
DIR_DT:	xor	dx, dx	;@0B493

; NAMED_DT: name DT.
NAMED_DT:	mov	al, 6	;@0B495
	jmp	short DEFINE_DATA_REAL	;@0B497

; DATA_DIRECTIVE: the common start of DB, DW and DP/DF (AL 1, 2, 5; DD, DQ and DT go through
; DEFINE_DATA_REAL): plain data (DATA_TYPE_SYMBOL and DATA_DEBUG_TYPE_INDEX 0), the item handlers
; set (first token NEXT_TOKEN, value 0B369h, "?" 0B33Dh), then DEFINE_DATA.
DATA_DIRECTIVE:	xor	cx, cx	;@0B499
	mov	word ptr ds:[DATA_TYPE_SYMBOL], cx	;@0B49B
	mov	word ptr ds:[DATA_DEBUG_TYPE_INDEX], cx	;@0B49F
	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], offset NEXT_TOKEN	;@0B4A3
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset DATA_VALUE_ITEM	;@0B4A9
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset DATA_RESERVE_ITEM	;@0B4AF
	jmp	short DEFINE_DATA	;@0B4B5

; DEFINE_DATA_REAL: the common start of DD, DQ and DT (AL 3, 4, 6), whose values may be real
; numbers: as DATA_DIRECTIVE, but the first token of each item comes from the handler at 0B76Bh
; (NEXT_TOKEN in Ideal mode, else NEXT_TOKEN_4, the lexer with LEXER_FLAGS 4), and in MASM mode
; without a name the statement is first tokenized again (RESTART_STATEMENT); then DEFINE_DATA.
DEFINE_DATA_REAL:	xor	cx, cx	;@0B4B7
	mov	word ptr ds:[DATA_TYPE_SYMBOL], cx	;@0B4B9
	mov	word ptr ds:[DATA_DEBUG_TYPE_INDEX], cx	;@0B4BD
	and	dx, dx	;@0B4C1
	jne	@@1	;@0B4C3
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0B4C5
	jne	@@1	;@0B4CB
	push	ax	;@0B4CD
	call	RESTART_STATEMENT	;@0B4CE
	pop	ax	;@0B4D1
@@1:	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], offset DATA_REAL_FIRST_TOKEN	;@0B4D2
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset DATA_VALUE_ITEM	;@0B4D8
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset DATA_RESERVE_ITEM	;@0B4DE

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
DEFINE_DATA:	or	byte ptr ds:[LINE_STATUS_FLAGS], 8	;@0B4E4
	or	al, 20h	;@0B4E9
	mov	byte ptr ds:[DATA_TYPE_CODE], al	;@0B4EB
	and	dx, dx	;@0B4EE
	je	@@1	;@0B4F0
	call	NAME_SYMBOL	;@0B4F2
@@1:	mov	word ptr ds:[DATA_NAME_SYMBOL], dx	;@0B4F5
	call	DIRECTIVE_START	;@0B4F9
	jne	@@4	;@0B4FC
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0B4FE
	jne	@@5	;@0B503
	cmp	word ptr ds:[DATA_NAME_SYMBOL], 0	;@0B505
	je	@@3	;@0B50A
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]	;@0B50C
	call	far ptr HANDLE_ADDRESS	;@0B50F
	mov	ax, word ptr ds:[DATA_TYPE_SYMBOL]	;@0B514
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]	;@0B517
	call	CHECK_LABEL_NAME	;@0B51B
	jne	@@2	;@0B51E
	call	DEFINE_HERE	;@0B520
	push	word ptr ds:[LOCATION_COUNTER]	;@0B523
	push	word ptr ds:[LOCATION_COUNTER+2]	;@0B527
	call	@@8	;@0B52B
	call	DATA_ITEM_DEBUG_TYPE	;@0B52E
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]	;@0B531
	call	far ptr HANDLE_ADDRESS	;@0B534
	pop	dx	;@0B539
	pop	ax	;@0B53A
	call	NOTE_LABEL_DEFINED	;@0B53B
	jmp	END_OF_STATEMENT	;@0B53E
@@2:	mov	word ptr ds:[DATA_NAME_SYMBOL], 0	;@0B541
@@3:	call	@@8	;@0B547
	jmp	END_OF_STATEMENT	;@0B54A
@@4:	jmp	SKIP_REST_OF_LINE	;@0B54D
@@5:	cmp	word ptr ds:[DATA_NAME_SYMBOL], 0	;@0B550
	je	@@6	;@0B555
	mov	ax, word ptr ds:[CURRENT_STRUCTURE]	;@0B557
	call	far ptr HANDLE_ADDRESS	;@0B55A
	mov	dx, word ptr ds:[DATA_TYPE_SYMBOL]	;@0B55F
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]	;@0B563
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]	;@0B566
	call	ADD_STRUC_MEMBER	;@0B56A
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0B56D
	jne	@@6	;@0B573
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]	;@0B575
	call	far ptr HANDLE_ADDRESS	;@0B578
	call	CHECK_STRUC_MEMBER_NAME	;@0B57D
	jne	@@6	;@0B580
	call	XREF_DEF_IF_LISTING	;@0B582
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]	;@0B585
	mov	cx, word ptr ds:[DATA_TYPE_SYMBOL]	;@0B589
	call	DEFINE_STRUC_MEMBER	;@0B58D
@@6:	push	word ptr ds:[LOCATION_COUNTER]	;@0B590
	push	word ptr ds:[LOCATION_COUNTER+2]	;@0B594
	mov	ax, 1	;@0B598
	xor	cx, cx	;@0B59B
	call	NOTE_DUP_START	;@0B59D
	call	@@8	;@0B5A0
	call	NOTE_DUP_END	;@0B5A3
	call	END_DATA_STRUCTURE	;@0B5A6
	call	DATA_ITEM_DEBUG_TYPE	;@0B5A9
	mov	cx, word ptr ds:[DATA_NAME_SYMBOL]	;@0B5AC
	pop	dx	;@0B5B0
	pop	ax	;@0B5B1
	call	NOTE_DATA_DEBUG	;@0B5B2
	mov	al, byte ptr ds:[LINE_STATUS_FLAGS]	;@0B5B5
	test	al, 1	;@0B5B8
	je	@@7	;@0B5BA
	and	byte ptr ds:[LINE_STATUS_FLAGS], 0FEh	;@0B5BC
	mov	cx, 2Dh	;@0B5C1
	call	ERROR_REPORT	;@0B5C4
@@7:	jmp	END_OF_STATEMENT	;@0B5C7
@@8:	call	DEFINE_DATA_ITEMS	;@0B5CA
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]	;@0B5CD
	and	ax, ax	;@0B5D0
	je	@@9	;@0B5D2
	call	far ptr HANDLE_ADDRESS	;@0B5D4
	mov	ax, word ptr ds:[DATA_ITEM_COUNT]	;@0B5D9
	mov	dx, word ptr ds:[DATA_ITEM_COUNT+2]	;@0B5DC
	mov	cx, word ptr ds:[DUP_REPEAT_COUNT]	;@0B5E0
	mov	di, word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B5E4
	jmp	SET_SYMBOL_SIZE_LENGTH	;@0B5E8
@@9:	ret	;@0B5EB
; DEFINE_DATA_ITEMS: a data definition's comma-separated items, each through DATA_FIRST_TOKEN_HANDLER
; ("?" or a value), the item and DUP counts and pointer target saved around the list.
DEFINE_DATA_ITEMS:	call	@@3	;@0B5EC
	push	word ptr ds:[DATA_ITEM_COUNT]	;@0B5EF
	push	word ptr ds:[DATA_ITEM_COUNT+2]	;@0B5F3
	push	word ptr ds:[DUP_REPEAT_COUNT]	;@0B5F7
	push	word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B5FB
	push	word ptr ds:[DATA_PTR_TARGET_CODE]	;@0B5FF
	push	word ptr ds:[DATA_PTR_TARGET]	;@0B603
@@1:	call	NEXT_TOKEN	;@0B607
	jne	@@2	;@0B60A
	cmp	ax, word ptr ds:[KW_COMMA]	;@0B60C
	jne	@@2	;@0B610
	add	si, 2	;@0B612
	call	@@3	;@0B615
	jmp	@@1	;@0B618
@@2:	xor	al, al	;@0B61A
	pop	word ptr ds:[DATA_PTR_TARGET]	;@0B61C
	pop	word ptr ds:[DATA_PTR_TARGET_CODE]	;@0B620
	pop	word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B624
	pop	word ptr ds:[DUP_REPEAT_COUNT]	;@0B628
	pop	word ptr ds:[DATA_ITEM_COUNT+2]	;@0B62C
	pop	word ptr ds:[DATA_ITEM_COUNT]	;@0B630
	ret	;@0B634
@@3:	call	word ptr ds:[DATA_FIRST_TOKEN_HANDLER]	;@0B635
	jne	ERROR_DATA_ITEM	;@0B639
	cmp	ax, word ptr ds:[SYM_QUESTION]	;@0B63B
	jne	DATA_ITEM_VALUE	;@0B63F
	add	si, 2	;@0B641
	call	NEXT_TOKEN	;@0B644
	jne	DATA_ITEM_UNINIT	;@0B647
	cmp	ax, word ptr ds:[KW_COMMA]	;@0B649
	je	DATA_ITEM_UNINIT	;@0B64D
	cmp	ax, word ptr ds:[KW_RPAREN]	;@0B64F
	jne	DATA_ITEM_BACK	;@0B653

; DATA_ITEM_UNINIT, ERROR_DATA_ITEM, DATA_ITEM_BACK, DATA_ITEM_VALUE, DATA_ITEM_DONE: the end of one
; item of DEFINE_DATA_ITEMS. DATA_ITEM_UNINIT: an uninitialized item ("?" alone before ",", ")" or
; the end, or a value that does not parse): the "?" handler (DATA_UNINIT_HANDLER, [56D2h]), pointer
; kind 0, then DATA_ITEM_DONE. ERROR_DATA_ITEM: no first token: "Missing operand - trailing ?
; assumed" (8084h), then as "?". DATA_ITEM_BACK: a "?" followed by more is backed up over and taken
; as a value. DATA_ITEM_VALUE: the value through DATA_VALUE_HANDLER ([56CEh]), as "?" when it fails
; (NZ). DATA_ITEM_DONE (also the value handlers' end): the item's count AX:CX kept in
; DATA_ITEM_COUNT, then DATA_DUP_COUNT (formerly DATA_ITEM_NEXT).
DATA_ITEM_UNINIT:	call	word ptr ds:[DATA_UNINIT_HANDLER]	;@0B655
	mov	byte ptr ds:[DATA_VALUE_KIND], 0	;@0B659
	jmp	short DATA_ITEM_DONE	;@0B65E
ERROR_DATA_ITEM:	mov	cx, 8084h	;@0B660
	call	ERROR_REPORT	;@0B663
	jmp	DATA_ITEM_UNINIT	;@0B666
DATA_ITEM_BACK:	sub	si, 2	;@0B668
DATA_ITEM_VALUE:	call	word ptr ds:[DATA_VALUE_HANDLER]	;@0B66B
	jne	DATA_ITEM_UNINIT	;@0B66F
	ret	;@0B671
DATA_ITEM_DONE:	mov	word ptr ds:[DATA_ITEM_COUNT], ax	;@0B672
	mov	word ptr ds:[DATA_ITEM_COUNT+2], cx	;@0B675

; DATA_DUP_COUNT: DUP_REPEAT_COUNT reset to 1 (an item that is not a DUP); PARSE_DUP sets the
; count before DUP.
DATA_DUP_COUNT:	mov	word ptr ds:[DUP_REPEAT_COUNT], 1	;@0B679
	mov	word ptr ds:[DUP_REPEAT_COUNT+2], 0	;@0B67F
	ret	;@0B685
; PARSE_DUP: "count DUP (items)" with the DUP word current: the count (OPERAND_COUNT) kept in
; DUP_REPEAT_COUNT, the item list in parentheses (DEFINE_DATA_ITEMS, nesting) between NOTE_DUP_START
; and NOTE_DUP_END; error 4075h when nesting reaches EXPR_STACK_LIMIT, 5 with no "(", 0 with no ")".
PARSE_DUP:	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]	;@0B686
	jb	@@1	;@0B68A
	add	si, 2	;@0B68C
	call	OPERAND_COUNT	;@0B68F
	mov	word ptr ds:[DUP_REPEAT_COUNT], ax	;@0B692
	mov	word ptr ds:[DUP_REPEAT_COUNT+2], cx	;@0B695
	call	NOTE_DUP_START	;@0B699
	call	NEXT_TOKEN	;@0B69C
	jne	@@2	;@0B69F
	cmp	ax, word ptr ds:[KW_LPAREN]	;@0B6A1
	jne	@@2	;@0B6A5
	add	si, 2	;@0B6A7
	jmp	short @@3	;@0B6AA
@@1:	mov	cx, 4075h	;@0B6AC
	jmp	ERROR_REPORT	;@0B6AF
@@2:	mov	cx, 5	;@0B6B2
	call	ERROR_REPORT	;@0B6B5
@@3:	push	word ptr ds:[DUP_REPEAT_COUNT]	;@0B6B8
	push	word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B6BC
	call	DEFINE_DATA_ITEMS	;@0B6C0
	pop	word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B6C3
	pop	word ptr ds:[DUP_REPEAT_COUNT]	;@0B6C7
	call	NEXT_TOKEN	;@0B6CB
	jne	@@4	;@0B6CE
	cmp	ax, word ptr ds:[KW_RPAREN]	;@0B6D0
	jne	@@4	;@0B6D4
	add	si, 2	;@0B6D6
	jmp	short @@5	;@0B6D9
@@4:	mov	cx, 0	;@0B6DB
	call	ERROR_REPORT	;@0B6DE
@@5:	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0B6E1
	mov	word ptr ds:[DATA_ITEM_COUNT], ax	;@0B6E4
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@0B6E7
	mov	word ptr ds:[DATA_ITEM_COUNT+2], ax	;@0B6EA
	call	NOTE_DUP_END	;@0B6ED
	xor	al, al	;@0B6F0
	ret	;@0B6F2

; DATA_ITEM_DEBUG_TYPE: after a data definition's items, BX = the debug type index of its data:
; through the table at 1F92h (DATA_VALUE_HANDLERS) by the pointer kind DATA_VALUE_KIND ([56D7h];
; DATA_DEBUG_TYPE .. DATA_DEBUG_FAR32_PTR), then an array type of it (DATA_ARRAY_TYPE,
; NOTE_ARRAY_TYPE) when the DUP count is not 1, or for DB when DATA_ITEM_COUNT is not 1 (a string).
; It parses no value (formerly DATA_VALUE).
DATA_ITEM_DEBUG_TYPE:	mov	bl, byte ptr ds:[DATA_VALUE_KIND]	;@0B6F3
	xor	bh, bh	;@0B6F7
	shl	bx, 1	;@0B6F9
	call	word ptr [bx+DATA_VALUE_HANDLERS]	;@0B6FB
	mov	ax, word ptr ds:[DUP_REPEAT_COUNT]	;@0B6FF
	mov	dx, word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B702
	cmp	ax, 1	;@0B706
	jne	DATA_ARRAY_TYPE	;@0B709
	and	dx, dx	;@0B70B
	jne	DATA_ARRAY_TYPE	;@0B70D
	cmp	byte ptr ds:[DATA_TYPE_CODE], 21h	;@0B70F
	je	@@1	;@0B714
	ret	;@0B716
@@1:	cmp	word ptr ds:[DATA_ITEM_COUNT], 1	;@0B717
	jne	DATA_ARRAY_TYPE	;@0B71C
	cmp	word ptr ds:[DATA_ITEM_COUNT+2], 0	;@0B71E
	jne	DATA_ARRAY_TYPE	;@0B723

; DATA_ITEM_DEBUG_TYPE_RET: return: a jump island placed after DATA_ITEM_DEBUG_TYPE (formerly
; DATA_VALUE_RET).
DATA_ITEM_DEBUG_TYPE_RET:	ret	;@0B725

; DATA_ARRAY_TYPE: a DUP's array type for the debug information.
DATA_ARRAY_TYPE:	mov	bp, word ptr ds:[DATA_ITEM_COUNT]	;@0B726
	mov	cx, word ptr ds:[DATA_ITEM_COUNT+2]	;@0B72A
	jmp	NOTE_ARRAY_TYPE	;@0B72E

; DATA_DEBUG_TYPE, DATA_DEBUG_NEAR_PTR, DATA_DEBUG_FAR_PTR, DATA_DEBUG_NEAR32_PTR,
; DATA_DEBUG_FAR32_PTR: DATA_ITEM_DEBUG_TYPE's table at 1F92h: BX = the data's debug type, by its
; pointer kind (DATA_DEBUG_TYPE: DATA_DEBUG_TYPE_INDEX when already known, else DEBUG_TYPE of
; DATA_TYPE_CODE and DATA_TYPE_SYMBOL; the others a pointer type to DATA_PTR_TARGET_CODE and
; DATA_PTR_TARGET). After them come the item handlers the data directives store:
; DATA_REAL_FIRST_TOKEN (DD, DQ, DT: an item's first token, NEXT_TOKEN in Ideal mode, else NEXT_TOKEN_4); DATA_RESERVE_ITEM
; (the "?" of plain data and of a record: DATA_RESERVE_HANDLERS by DATA_TYPE_CODE); STRUC_RESERVE_ITEM (a
; structure's "?": its size reserved as a DUP); DATA_VALUE_ITEM (a plain value, parsed with MODE_FLAGS bit 8
; set: "count DUP" to PARSE_DUP, else DATA_ITEM_HANDLERS by DATA_TYPE_CODE, with "Directive ignored
; in Turbo Pascal model" (807Fh) in the segment named DATA outside a structure under
; RADIX_AND_STACK_FLAGS bit 80h when WARNING_FLAGS bit 4000h is on); RECORD_VALUE_ITEM (a record's value:
; "<...>" through RECORD_DEFAULT_VALUE with INIT_NEXT_FIELD, then emitted as DATA_VALUE_ITEM emits a value
; ("Too many initial values" (52h), "Need right angle bracket" (9)), or an expression before DUP;
; else "Need angle brackets for structure fill" (4Dh)); STRUC_VALUE_ITEM (a structure's value: "<...>" through
; FOR_EACH_MEMBER with the table at 1F9Ch from the location counter (kept in DUP_REPEAT_COUNT), then
; STRUC_FILL_GAP to its size (52h, 9 as for a record); without "<" as RECORD_VALUE_ITEM without "<").
DATA_DEBUG_TYPE:	mov	bx, word ptr ds:[DATA_DEBUG_TYPE_INDEX]	;@0B731
	and	bx, bx	;@0B735
	jne	DATA_ITEM_DEBUG_TYPE_RET	;@0B737
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]	;@0B739
	mov	ax, word ptr ds:[DATA_TYPE_SYMBOL]	;@0B73D
	jmp	DEBUG_TYPE	;@0B740
DATA_DEBUG_NEAR_PTR:	mov	bl, byte ptr ds:[DATA_PTR_TARGET_CODE]	;@0B743
	mov	ax, word ptr ds:[DATA_PTR_TARGET]	;@0B747
	jmp	DEBUG_NEAR_PTR_TYPE	;@0B74A
DATA_DEBUG_FAR_PTR:	mov	bl, byte ptr ds:[DATA_PTR_TARGET_CODE]	;@0B74D
	mov	ax, word ptr ds:[DATA_PTR_TARGET]	;@0B751
	jmp	DEBUG_FAR_PTR_TYPE	;@0B754
DATA_DEBUG_NEAR32_PTR:	mov	bl, byte ptr ds:[DATA_PTR_TARGET_CODE]	;@0B757
	mov	ax, word ptr ds:[DATA_PTR_TARGET]	;@0B75B
	jmp	DEBUG_NEAR32_PTR_TYPE	;@0B75E
DATA_DEBUG_FAR32_PTR:	mov	bl, byte ptr ds:[DATA_PTR_TARGET_CODE]	;@0B761
	mov	ax, word ptr ds:[DATA_PTR_TARGET]	;@0B765
	jmp	DEBUG_FAR32_PTR_TYPE	;@0B768
DATA_REAL_FIRST_TOKEN	label	near	; DATA_FIRST_TOKEN_HANDLER of DD, DQ, DT (see the comment at DATA_DEBUG_TYPE)
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0B76B
	je	@@1	;@0B771
	jmp	NEXT_TOKEN	;@0B773
@@1:	call	NEXT_TOKEN_4	;@0B776
	jne	@@5	;@0B779
	push	si	;@0B77B
	push	ax	;@0B77C
@@2:	and	ah, ah	;@0B77D
	jne	@@3	;@0B77F
	call	NEXT_TOKEN_4	;@0B781
	jne	@@4	;@0B784
	add	si, 2	;@0B786
	jmp	@@2	;@0B789
@@3:	xor	al, al	;@0B78B
@@4:	pop	ax	;@0B78D
	pop	si	;@0B78E
@@5:	ret	;@0B78F
DATA_RESERVE_ITEM	label	near	; DATA_UNINIT_HANDLER of plain data and records (see the comment at DATA_DEBUG_TYPE)
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]	;@0B790
	sub	bl, 21h	;@0B794
	xor	bh, bh	;@0B797
	shl	bx, 1	;@0B799
	jmp	word ptr [bx+DATA_RESERVE_HANDLERS]	;@0B79B
STRUC_RESERVE_ITEM	label	near	; DATA_UNINIT_HANDLER of a structure (see the comment at DATA_DEBUG_TYPE)
	mov	ax, word ptr ds:[INIT_STRUC_TYPE]	;@0B79F
	call	far ptr HANDLE_ADDRESS	;@0B7A2
	call	STRUC_DATA_ITEM	;@0B7A7
	call	STRUCTURE_SIZE	;@0B7AA
	mov	cx, dx	;@0B7AD
	push	ax	;@0B7AF
	push	cx	;@0B7B0
	call	NOTE_DUP_START	;@0B7B1
	mov	ax, 1	;@0B7B4
	call	RESERVE_BYTES	;@0B7B7
	call	NOTE_DUP_END	;@0B7BA
	pop	cx	;@0B7BD
	pop	ax	;@0B7BE
	ret	;@0B7BF
DATA_VALUE_ITEM	label	near	; DATA_VALUE_HANDLER of plain data (see the comment at DATA_DEBUG_TYPE)
	push	word ptr ds:[MODE_FLAGS]	;@0B7C0
	or	word ptr ds:[MODE_FLAGS], 8	;@0B7C4
	call	PARSE_OPERAND_2	;@0B7C9
	pop	word ptr ds:[MODE_FLAGS]	;@0B7CC
	jne	@@8	;@0B7D0
	call	NEXT_TOKEN	;@0B7D2
	jne	@@6	;@0B7D5
	cmp	ax, word ptr ds:[KW_DUP]	;@0B7D7
	je	@@10	;@0B7DB
@@6:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0B7DD
	jne	@@9	;@0B7E2
@@7:	mov	bl, byte ptr ds:[DATA_TYPE_CODE]	;@0B7E4
	sub	bl, 21h	;@0B7E8
	xor	bh, bh	;@0B7EB
	shl	bx, 1	;@0B7ED
	call	word ptr [bx+DATA_ITEM_HANDLERS]	;@0B7EF
	xor	cx, cx	;@0B7F3
	mov	word ptr ds:[DATA_PTR_TARGET_CODE], bx	;@0B7F5
	mov	word ptr ds:[DATA_PTR_TARGET], di	;@0B7F9
	jmp	DATA_ITEM_DONE	;@0B7FD
@@8:	ret	;@0B800
@@9:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0B801
	jne	@@7	;@0B806
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0B808
	cmp	ax, word ptr ds:[SYM_DATA_CLASS]	;@0B80B
	jne	@@7	;@0B80F
	test	word ptr ds:[WARNING_FLAGS], 4000h	;@0B811
	je	@@7	;@0B817
	mov	cx, 807Fh	;@0B819
	call	ERROR_REPORT	;@0B81C
	jmp	@@7	;@0B81F
@@10:	jmp	PARSE_DUP	;@0B821
RECORD_VALUE_ITEM	label	near	; DATA_VALUE_HANDLER of a record (see the comment at DATA_DEBUG_TYPE)
	mov	byte ptr ds:[DATA_VALUE_KIND], 0	;@0B824
	call	NEXT_TOKEN	;@0B829
	jne	@@12	;@0B82C
	cmp	ax, word ptr ds:[SYM_LT]	;@0B82E
	jne	@@16	;@0B832
	add	si, 2	;@0B834
	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0B837
	mov	si, offset INIT_NEXT_FIELD	;@0B83B
	mov	ax, word ptr ds:[INIT_STRUC_TYPE]	;@0B83E
	call	far ptr HANDLE_ADDRESS	;@0B841
	call	RECORD_DEFAULT_VALUE	;@0B846
	call	NEW_OPERAND_AX_DX	;@0B849
	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B84C
	call	NEXT_TOKEN	;@0B850
	jne	@@14	;@0B853
	cmp	ax, word ptr ds:[SYM_GT]	;@0B855
	jne	@@13	;@0B859
	add	si, 2	;@0B85B
@@11:	call	@@6	;@0B85E
	xor	al, al	;@0B861
@@12:	ret	;@0B863
@@13:	mov	cx, 52h	;@0B864
	jmp	short @@15	;@0B867
@@14:	mov	cx, 9	;@0B869
@@15:	call	ERROR_REPORT	;@0B86C
	jmp	@@11	;@0B86F
@@16:	call	PARSE_OPERAND_2	;@0B871
	jne	@@12	;@0B874
	call	NEXT_TOKEN	;@0B876
	jne	@@17	;@0B879
	cmp	ax, word ptr ds:[KW_DUP]	;@0B87B
	jne	@@17	;@0B87F
	jmp	PARSE_DUP	;@0B881
@@17:	mov	cx, 4Dh	;@0B884
	call	ERROR_REPORT	;@0B887
	xor	ax, ax	;@0B88A
	xor	cx, cx	;@0B88C
	jmp	DATA_ITEM_DONE	;@0B88E
STRUC_VALUE_ITEM	label	near	; DATA_VALUE_HANDLER of a structure (see the comment at DATA_DEBUG_TYPE)
	mov	byte ptr ds:[DATA_VALUE_KIND], 0	;@0B891
	call	NEXT_TOKEN	;@0B896
	jne	@@21	;@0B899
	cmp	ax, word ptr ds:[SYM_LT]	;@0B89B
	jne	@@16	;@0B89F
	add	si, 2	;@0B8A1
	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0B8A4
	mov	ax, word ptr ds:[INIT_STRUC_TYPE]	;@0B8A8
	call	far ptr HANDLE_ADDRESS	;@0B8AB
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0B8B0
	mov	word ptr ds:[DUP_REPEAT_COUNT], ax	;@0B8B3
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@0B8B6
	mov	word ptr ds:[DUP_REPEAT_COUNT+2], ax	;@0B8B9
	call	CLEAR_EMITTED	;@0B8BC
	call	STRUC_DATA_ITEM	;@0B8BF
	mov	si, MEMBER_INIT_ROUTINES	;@0B8C2
	call	far ptr HANDLE_ADDRESS	;@0B8C5
	call	FOR_EACH_MEMBER	;@0B8CA
	mov	word ptr ds:[DATA_ITEM_COUNT], ax	;@0B8CD
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx	;@0B8D0
	call	STRUC_FILL_GAP	;@0B8D4
	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B8D7
	call	NEXT_TOKEN	;@0B8DB
	jne	@@19	;@0B8DE
	cmp	ax, word ptr ds:[SYM_GT]	;@0B8E0
	jne	@@18	;@0B8E4
	add	si, 2	;@0B8E6
	xor	al, al	;@0B8E9
	jmp	DATA_DUP_COUNT	;@0B8EB
@@18:	mov	cx, 52h	;@0B8EE
	jmp	short @@20	;@0B8F1
@@19:	mov	cx, 9	;@0B8F3
@@20:	call	ERROR_REPORT	;@0B8F6
	xor	al, al	;@0B8F9
	jmp	DATA_DUP_COUNT	;@0B8FB
@@21:	ret	;@0B8FE

; INIT_NEXT_FIELD, INIT_SKIP_COMMA, INIT_FIELD_DONE: RECORD_DEFAULT_VALUE's routine (SI = 0B49Dh,
; from RECORD_INIT_VALUE and the record value handler at 0B3CDh) for one field of a record's
; "<...>" initializer at INIT_TOKEN_POS: AX:DX (the field's default) replaced by the value given
; (PARSE_OPERAND_2, OPERAND_VALUE), or kept for an empty field (","), "?", ">" or the end of the
; line; INIT_SKIP_COMMA steps past a following ","; INIT_FIELD_DONE stores the place back in
; INIT_TOKEN_POS.
INIT_NEXT_FIELD:	push	ax	;@0B8FF
	push	dx	;@0B900
	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B901
	call	NEXT_TOKEN	;@0B905
	jne	INIT_FIELD_DONE	;@0B908
	cmp	ax, word ptr ds:[SYM_GT]	;@0B90A
	je	INIT_FIELD_DONE	;@0B90E
	cmp	ax, word ptr ds:[KW_COMMA]	;@0B910
	je	INIT_FIELD_POP	;@0B914
	cmp	ax, word ptr ds:[SYM_QUESTION]	;@0B916
	je	INIT_SKIP_TOKEN	;@0B91A
	call	PARSE_OPERAND_2	;@0B91C
	jne	INIT_FIELD_DONE	;@0B91F
	call	OPERAND_VALUE	;@0B921
	mov	dx, cx	;@0B924
	pop	cx	;@0B926
	pop	cx	;@0B927
INIT_SKIP_COMMA:	push	ax	;@0B928
	push	dx	;@0B929
	call	NEXT_TOKEN	;@0B92A
	jne	INIT_FIELD_DONE	;@0B92D
	cmp	ax, word ptr ds:[KW_COMMA]	;@0B92F
	jne	INIT_FIELD_DONE	;@0B933
	add	si, 2	;@0B935
INIT_FIELD_DONE:	pop	dx	;@0B938
	pop	ax	;@0B939
	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0B93A
	ret	;@0B93E

; INIT_SKIP_TOKEN, INIT_FIELD_POP: INIT_NEXT_FIELD's "?" (INIT_SKIP_TOKEN steps over it) or empty
; field (","): the field's default AX:DX it saved is popped back unchanged, then INIT_SKIP_COMMA.
INIT_SKIP_TOKEN:	add	si, 2	;@0B93F
INIT_FIELD_POP:	pop	dx	;@0B942
	pop	ax	;@0B943
	jmp	INIT_SKIP_COMMA	;@0B944

; STRUC_FILL_GAP, STRUC_FILL_GAP_2: in a structure instance, the bytes from the location counter
; up to a member reserved as a DUP of single bytes (NOTE_DUP_START, RESERVE_BYTES, NOTE_DUP_END;
; nothing when already there): STRUC_FILL_GAP up to the instance start (DUP_REPEAT_COUNT) plus the
; offset AX:DX; STRUC_FILL_GAP_2 up to DATA_ITEM_COUNT, ES kept, zero flag when done, and "One
; non-null field allowed per union expansion" (4Fh) with NZ when the location counter is already
; past it.
STRUC_FILL_GAP:	add	ax, word ptr ds:[DUP_REPEAT_COUNT]	;@0B946
	add	dx, word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B94A
	sub	ax, word ptr ds:[LOCATION_COUNTER]	;@0B94E
	sbb	dx, word ptr ds:[LOCATION_COUNTER+2]	;@0B952
	mov	cx, ax	;@0B956
	or	cx, dx	;@0B958
	jne	@@1	;@0B95A
	ret	;@0B95C
@@1:	mov	cx, dx	;@0B95D
	call	NOTE_DUP_START	;@0B95F
	mov	ax, 1	;@0B962
	call	RESERVE_BYTES	;@0B965
	jmp	NOTE_DUP_END	;@0B968
STRUC_FILL_GAP_2:	mov	ax, word ptr ds:[DATA_ITEM_COUNT]	;@0B96B
	mov	cx, word ptr ds:[DATA_ITEM_COUNT+2]	;@0B96E
	sub	ax, word ptr ds:[LOCATION_COUNTER]	;@0B972
	sbb	cx, word ptr ds:[LOCATION_COUNTER+2]	;@0B976
	jb	@@2	;@0B97A
	mov	bx, ax	;@0B97C
	or	bx, cx	;@0B97E
	jne	@@1	;@0B980
	ret	;@0B982
@@1:	push	es	;@0B983
	push	bp	;@0B984
	call	NOTE_DUP_START	;@0B985
	mov	ax, 1	;@0B988
	call	RESERVE_BYTES	;@0B98B
	call	NOTE_DUP_END	;@0B98E
	pop	bp	;@0B991
	pop	es	;@0B992
	xor	al, al	;@0B993
	ret	;@0B995
@@2:	mov	cx, 4Fh	;@0B996
	call	ERROR_REPORT	;@0B999
	xor	al, al	;@0B99C
	dec	al	;@0B99E
	ret	;@0B9A0

; NEED_EXPRESSION: the value at INIT_TOKEN_POS parsed (PARSE_OPERAND_2) and INIT_TOKEN_POS moved
; past it; when there is none, "Need expression" (2) and an empty operand (NEW_OPERAND). AX and CX
; kept.
NEED_EXPRESSION:	push	ax	;@0B9A1
	push	cx	;@0B9A2
	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B9A3
	call	PARSE_OPERAND_2	;@0B9A7
	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0B9AA
	je	@@1	;@0B9AE
	mov	cx, 2	;@0B9B0
	call	ERROR_REPORT	;@0B9B3
	call	NEW_OPERAND	;@0B9B6
@@1:	pop	cx	;@0B9B9
	pop	ax	;@0B9BA
	ret	;@0B9BB

; STOP_MEMBER_WALK: a FOR_EACH_MEMBER routine that stops the walk (carry).
STOP_MEMBER_WALK:	stc	;@0B9BC
	ret	;@0B9BD

; INIT_UNION_DEFAULT: the 1F9Ch table's entry for a nested data list (kind 1; see INIT_DUP_BLOCK
; below), at its offset BX:DX from the instance start (kept in DATA_ITEM_COUNT), taking the next
; item at INIT_TOKEN_POS: none ("," ">" or the end): its defaults when it holds data (the table at
; 1FE2h; then 1FC4h after STRUC_FILL_GAP_2, or 1FD8h passing it over when that fails); "?":
; nothing; else a "<...>" (4Dh when the "<" is missing) whose items go through the table at 1F9Ch
; again (or are passed over with 1FD8h when STRUC_FILL_GAP_2 fails), then its ">" (52h, or 9 at
; the end); a following "," skipped, carry clear.
INIT_UNION_DEFAULT:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]	;@0B9BE
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]	;@0B9C2
	mov	word ptr ds:[DATA_ITEM_COUNT], bx	;@0B9C6
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx	;@0B9CA
	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0B9CE
	call	NEXT_TOKEN	;@0B9D2
	jne	@@10	;@0B9D5
	cmp	ax, word ptr ds:[SYM_GT]	;@0B9D7
	je	@@10	;@0B9DB
	cmp	ax, word ptr ds:[KW_COMMA]	;@0B9DD
	je	@@10	;@0B9E1
	cmp	ax, word ptr ds:[SYM_QUESTION]	;@0B9E3
	je	@@9	;@0B9E7
	cmp	ax, word ptr ds:[SYM_LT]	;@0B9E9
	jne	@@2	;@0B9ED
	add	si, 2	;@0B9EF
	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0B9F2
	jmp	short @@3	;@0B9F6
@@2:	mov	cx, 4Dh	;@0B9F8
	call	ERROR_REPORT	;@0B9FB
@@3:	call	STRUC_FILL_GAP_2	;@0B9FE
	jne	@@4	;@0BA01
	mov	si, MEMBER_INIT_ROUTINES	;@0BA03
	call	FOR_EACH_MEMBER	;@0BA06
	call	STRUC_FILL_GAP	;@0BA09
	jmp	short @@5	;@0BA0C
@@4:	mov	si, NESTED_SKIP_ROUTINES	;@0BA0E
	call	FOR_EACH_MEMBER	;@0BA11
@@5:	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0BA14
	call	NEXT_TOKEN	;@0BA18
	jne	@@7	;@0BA1B
	cmp	ax, word ptr ds:[SYM_GT]	;@0BA1D
	jne	@@6	;@0BA21
	add	si, 2	;@0BA23
	jmp	short @@13	;@0BA26
@@6:	mov	cx, 52h	;@0BA28
	jmp	short @@8	;@0BA2B
@@7:	mov	cx, 9	;@0BA2D
@@8:	call	ERROR_REPORT	;@0BA30
	jmp	short @@13	;@0BA33
@@9:	add	si, 2	;@0BA35
	jmp	short @@13	;@0BA38
@@10:	push	es	;@0BA3A
	push	bp	;@0BA3B
	mov	si, MEMBER_DATA_ROUTINES	;@0BA3C
	call	FOR_EACH_MEMBER	;@0BA3F
	pop	bp	;@0BA42
	pop	es	;@0BA43
	jae	@@12	;@0BA44
	call	STRUC_FILL_GAP_2	;@0BA46
	jne	@@11	;@0BA49
	mov	si, MEMBER_EMIT_ROUTINES	;@0BA4B
	call	FOR_EACH_MEMBER	;@0BA4E
	call	STRUC_FILL_GAP	;@0BA51
	jmp	short @@12	;@0BA54
@@11:	mov	si, NESTED_SKIP_ROUTINES	;@0BA56
	call	FOR_EACH_MEMBER	;@0BA59
@@12:	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0BA5C
@@13:	call	NEXT_TOKEN	;@0BA60
	jne	@@14	;@0BA63
	cmp	ax, word ptr ds:[KW_COMMA]	;@0BA65
	jne	@@14	;@0BA69
	add	si, 2	;@0BA6B
@@14:	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0BA6E
	clc	;@0BA72
	ret	;@0BA73
; INIT_DUP_BLOCK, INIT_UNION_DEFAULT, INIT_COPY_VALUE, INIT_RESERVED, INIT_ADDRESS: the table at
; 1F9Ch, walked by FOR_EACH_MEMBER over a structure's data entries against its "<...>" initializer
; (the structure value handler at STRUC_VALUE_ITEM; INIT_UNION_DEFAULT for a nested list), one handler per
; entry kind in FOR_EACH_MEMBER's order: a DUP block (kind 2; each data line of a structure is one,
; of count 1), data bytes (3), reserved room (7), a fixup (6), a nested data list (1).
; INIT_DUP_BLOCK takes the next item at INIT_TOKEN_POS for the block at its offset BX:DX from the
; instance start (that place kept in DATA_ITEM_COUNT): none ("," ">" or the end): the block's
; defaults when it holds data (the table at 1FE2h; STRUC_FILL_GAP_2, then the table at 1FBAh); "?":
; nothing emitted; a value: the block's entries given it through the table at 1FA6h
; (INIT_MEMBER_COUNT and INIT_VALUE_LEFT saved and cleared; "Illegal override in structure" (50h)
; when value bytes are left over), or passed over (the table at 1FCEh) when the location counter is
; already past the block (4Fh from STRUC_FILL_GAP_2); then a "," skipped and carry clear, except
; when STRUC_FILL_GAP_2 fails in the defaults case: a plain return there, the "," not skipped.
; INIT_COPY_VALUE, INIT_RESERVED and INIT_ADDRESS emit their entry's default: the bytes copied, room
; reserved, the address noted as a fixup (formerly INIT_STRUC_DEFAULT).
INIT_DUP_BLOCK:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]	;@0BA74
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]	;@0BA78
	mov	word ptr ds:[DATA_ITEM_COUNT], bx	;@0BA7C
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx	;@0BA80
	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0BA84
	call	NEXT_TOKEN	;@0BA88
	jne	@@18	;@0BA8B
	cmp	ax, word ptr ds:[SYM_GT]	;@0BA8D
	je	@@18	;@0BA91
	cmp	ax, word ptr ds:[KW_COMMA]	;@0BA93
	je	@@18	;@0BA97
	cmp	ax, word ptr ds:[SYM_QUESTION]	;@0BA99
	je	@@17	;@0BA9D
	call	STRUC_FILL_GAP_2	;@0BA9F
	jne	@@16	;@0BAA2
	push	word ptr ds:[INIT_MEMBER_COUNT]	;@0BAA4
	push	word ptr ds:[INIT_VALUE_LEFT]	;@0BAA8
	mov	word ptr ds:[INIT_MEMBER_COUNT], 0	;@0BAAC
	mov	word ptr ds:[INIT_VALUE_LEFT], 0	;@0BAB2
	mov	si, MEMBER_VALUE_ROUTINES	;@0BAB8
	call	FOR_EACH_MEMBER	;@0BABB
	cmp	word ptr ds:[INIT_VALUE_LEFT], 0	;@0BABE
	je	@@15	;@0BAC3
	mov	cx, 50h	;@0BAC5
	call	ERROR_REPORT	;@0BAC8
@@15:	pop	word ptr ds:[INIT_VALUE_LEFT]	;@0BACB
	pop	word ptr ds:[INIT_MEMBER_COUNT]	;@0BACF
	jmp	short @@19	;@0BAD3
@@16:	mov	si, MEMBER_SKIP_ROUTINES	;@0BAD5
	call	FOR_EACH_MEMBER	;@0BAD8
	jmp	short @@19	;@0BADB
@@17:	add	si, 2	;@0BADD
	jmp	short @@20	;@0BAE0
@@18:	push	es	;@0BAE2
	push	bp	;@0BAE3
	mov	si, MEMBER_DATA_ROUTINES	;@0BAE4
	call	FOR_EACH_MEMBER	;@0BAE7
	pop	bp	;@0BAEA
	pop	es	;@0BAEB
	jae	@@19	;@0BAEC
	call	STRUC_FILL_GAP_2	;@0BAEE
	jne	@@22	;@0BAF1
	mov	si, STRUC_DEFAULT_ROUTINES	;@0BAF3
	call	FOR_EACH_MEMBER	;@0BAF6
@@19:	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0BAF9
@@20:	call	NEXT_TOKEN	;@0BAFD
	jne	@@21	;@0BB00
	cmp	ax, word ptr ds:[KW_COMMA]	;@0BB02
	jne	@@21	;@0BB06
	add	si, 2	;@0BB08
@@21:	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0BB0B
	clc	;@0BB0F
@@22:	ret	;@0BB10

; MEMBER_SIZE_DUP, MEMBER_SIZE_DATA, MEMBER_SIZE_SKIP: the table at 1FB0h (entry kinds as at 1F9Ch):
; an entry's size added to INIT_MEMBER_SIZE: a nested DUP block's entries' size times its count
; AX:CX (MUL_32_RESULT), data bytes or reserved room CX (the carry is added to the low word again at
; 0BB48h, not to the high word), a fixup nothing (MEMBER_SIZE_SKIP); a nested data list stops the
; walk (STOP_MEMBER_WALK) (formerly MEMBER_SIZE_STRUC).
MEMBER_SIZE_DUP:	push	word ptr ds:[INIT_MEMBER_SIZE]	;@0BB11
	push	word ptr ds:[INIT_MEMBER_SIZE+2]	;@0BB15
	push	ax	;@0BB19
	push	cx	;@0BB1A
	xor	ax, ax	;@0BB1B
	mov	word ptr ds:[INIT_MEMBER_SIZE], ax	;@0BB1D
	mov	word ptr ds:[INIT_MEMBER_SIZE+2], ax	;@0BB20
	mov	si, MEMBER_SIZE_ROUTINES	;@0BB23
	call	FOR_EACH_MEMBER	;@0BB26
	pop	di	;@0BB29
	pop	si	;@0BB2A
	mov	bx, word ptr ds:[INIT_MEMBER_SIZE]	;@0BB2B
	mov	cx, word ptr ds:[INIT_MEMBER_SIZE+2]	;@0BB2F
	call	MUL_32_RESULT	;@0BB33
	pop	dx	;@0BB36
	pop	ax	;@0BB37
	add	ax, bx	;@0BB38
	adc	dx, cx	;@0BB3A
	mov	word ptr ds:[INIT_MEMBER_SIZE], ax	;@0BB3C
	mov	word ptr ds:[INIT_MEMBER_SIZE+2], dx	;@0BB3F
	ret	;@0BB43
MEMBER_SIZE_DATA:	add	word ptr ds:[INIT_MEMBER_SIZE], cx	;@0BB44
	adc	word ptr ds:[INIT_MEMBER_SIZE], 0	;@0BB48
MEMBER_SIZE_SKIP:	ret	;@0BB4D

; INIT_DUP_VALUE, INIT_DATA_VALUE, INIT_ADDRESS_VALUE: the table at 1FA6h (entry kinds as at 1F9Ch),
; walked over the entries of a DUP block given a value (INIT_DUP_BLOCK): the first data entry takes
; the value (NEED_EXPRESSION, then INIT_VALUE_HANDLERS by the entry's size CX, ERROR_STRUCT_OVERRIDE
; for a size no data item has), the entries its extra bytes cover are skipped (INIT_VALUE_LEFT), and
; the rest get their defaults (INIT_DATA_DEFAULT, EMIT_DUP_DEFAULTS; INIT_MEMBER_COUNT counts the
; entries done). INIT_DUP_VALUE, a nested DUP block: as the first entry only a DUP of single bytes
; takes the value (DATA_ITEM_DB, so a string), the rest of its count filled with its defaults;
; otherwise, or when value bytes are left over, "Illegal override in structure" (50h) and its
; defaults. INIT_ADDRESS_VALUE: a fixup noted only once the value is placed (INIT_MEMBER_COUNT not
; zero). A nested data list stops the walk (formerly INIT_STRUC_VALUE).
INIT_DUP_VALUE:	cmp	word ptr ds:[INIT_VALUE_LEFT], 0	;@0BB4E
	jne	@@24	;@0BB53
	cmp	word ptr ds:[INIT_MEMBER_COUNT], 0	;@0BB55
	jne	@@25	;@0BB5A
	push	ax	;@0BB5C
	push	cx	;@0BB5D
	push	es	;@0BB5E
	push	bp	;@0BB5F
	xor	ax, ax	;@0BB60
	mov	word ptr ds:[INIT_MEMBER_SIZE], ax	;@0BB62
	mov	word ptr ds:[INIT_MEMBER_SIZE+2], ax	;@0BB65
	mov	si, MEMBER_SIZE_ROUTINES	;@0BB68
	call	FOR_EACH_MEMBER	;@0BB6B
	call	NEED_EXPRESSION	;@0BB6E
	cmp	word ptr ds:[INIT_MEMBER_SIZE+2], 0	;@0BB71
	jne	@@23	;@0BB76
	cmp	word ptr ds:[INIT_MEMBER_SIZE], 1	;@0BB78
	jne	@@23	;@0BB7D
	call	DATA_ITEM_DB	;@0BB7F
	pop	bp	;@0BB82
	pop	es	;@0BB83
	mov	dx, ax	;@0BB84
	pop	cx	;@0BB86
	pop	ax	;@0BB87
	sub	ax, dx	;@0BB88
	sbb	cx, 0	;@0BB8A
	jb	@@24	;@0BB8D
	jne	@@25	;@0BB8F
	and	ax, ax	;@0BB91
	jne	@@25	;@0BB93
	inc	word ptr ds:[INIT_MEMBER_COUNT]	;@0BB95
	ret	;@0BB99
@@23:	pop	bp	;@0BB9A
	pop	es	;@0BB9B
	pop	cx	;@0BB9C
	pop	ax	;@0BB9D
@@24:	mov	word ptr ds:[INIT_VALUE_LEFT], 0	;@0BB9E
	push	cx	;@0BBA4
	mov	cx, 50h	;@0BBA5
	call	ERROR_REPORT	;@0BBA8
	pop	cx	;@0BBAB
@@25:	inc	word ptr ds:[INIT_MEMBER_COUNT]	;@0BBAC
	jmp	short EMIT_DUP_DEFAULTS	;@0BBB0
INIT_DATA_VALUE:	mov	ax, word ptr ds:[INIT_VALUE_LEFT]	;@0BBB2
	and	ax, ax	;@0BBB5
	jne	@@1	;@0BBB7
	cmp	word ptr ds:[INIT_MEMBER_COUNT], 0	;@0BBB9
	jne	INIT_DATA_DEFAULT	;@0BBBE
	call	NEED_EXPRESSION	;@0BBC0
	inc	word ptr ds:[INIT_MEMBER_COUNT]	;@0BBC3
	cmp	cx, 0Bh	;@0BBC7
	jae	ERROR_STRUCT_OVERRIDE	;@0BBCA
	mov	bx, cx	;@0BBCC
	shl	bx, 1	;@0BBCE
	push	cx	;@0BBD0
	call	word ptr [bx+INIT_VALUE_HANDLERS]	;@0BBD1
	pop	cx	;@0BBD5
@@1:	sub	ax, cx	;@0BBD6
	mov	word ptr ds:[INIT_VALUE_LEFT], ax	;@0BBD8
	ret	;@0BBDB

; ERROR_STRUCT_OVERRIDE: "Illegal override in structure" (50h; CX kept), then on into
; INIT_DATA_DEFAULT; INIT_VALUE_HANDLERS's entry for the sizes no data item has, also jumped to by
; INIT_DATA_VALUE for a size of 0Bh or more. Both come after NEED_EXPRESSION, so ES is the parsed
; operand by then, not the entry, and the CX bytes INIT_COPY_VALUE copies from ES:DI are not the
; entry's default bytes (inferred).
ERROR_STRUCT_OVERRIDE:	push	cx	;@0BBDC
	mov	cx, 50h	;@0BBDD
	call	ERROR_REPORT	;@0BBE0
	pop	cx	;@0BBE3

; INIT_DATA_DEFAULT: a data entry (bytes or reserved room) of a DUP block given a value, once the
; value has been placed (INIT_DATA_VALUE with INIT_MEMBER_COUNT not zero) or after
; ERROR_STRUCT_OVERRIDE: counted (INIT_MEMBER_COUNT), and CX bytes at ES:DI emitted
; (INIT_COPY_VALUE). From INIT_DATA_VALUE for data bytes, that is the entry's default (ES the
; entry, DI = 0Eh from FOR_EACH_MEMBER). FOR_EACH_MEMBER does not load DI for reserved room, and
; after ERROR_STRUCT_OVERRIDE ES is the parsed operand. In MASM mode a one-byte entry gets a blank
; instead (ES:DI = SS:1FEEh, the word 20h after the tables at 1F94h), so a short string is padded
; with blanks (inferred); carry clear (formerly INIT_DATA_TEXT).
INIT_DATA_DEFAULT:	inc	word ptr ds:[INIT_MEMBER_COUNT]	;@0BBE4
	cmp	cx, 1	;@0BBE8
	jne	@@1	;@0BBEB
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0BBED
	je	@@2	;@0BBF3
@@1:	call	INIT_COPY_VALUE	;@0BBF5
	clc	;@0BBF8
	ret	;@0BBF9
@@2:	push	ss	;@0BBFA
	pop	es	;@0BBFB
	mov	di, MEMBER_DATA_ROUTINES+0Ah	;@0BBFC
	jmp	@@1	;@0BBFF
INIT_ADDRESS_VALUE:	cmp	word ptr ds:[INIT_MEMBER_COUNT], 0	;@0BC01
	jne	INIT_ADDRESS	;@0BC06
	ret	;@0BC08

; EMIT_DUP_DEFAULTS, EMIT_STRUC_MEMBER, EMIT_UNION_MEMBER: entries emitted with their defaults only
; (no initializer is read). The table at 1FBAh (kinds as at 1F9Ch: EMIT_DUP_DEFAULTS,
; INIT_COPY_VALUE, INIT_RESERVED, INIT_ADDRESS, STOP_MEMBER_WALK) emits a DUP block's contents;
; EMIT_DUP_DEFAULTS, its entry for a nested DUP block, wraps them in NOTE_DUP_START (count AX:CX)
; and NOTE_DUP_END. The table at 1FC4h (INIT_UNION_DEFAULT's defaults for a nested data list) places
; each entry at its offset BX:DX from the instance start: EMIT_STRUC_MEMBER a DUP block,
; EMIT_UNION_MEMBER a nested list (then filled up to its end, STRUC_FILL_GAP), each only when it
; holds data (the table at 1FE2h) and after STRUC_FILL_GAP_2 (which reports a second non-null field
; of a union, 4Fh) (formerly EMIT_STRUC_DEFAULTS).
EMIT_DUP_DEFAULTS:	push	es	;@0BC09
	push	bp	;@0BC0A
	call	NOTE_DUP_START	;@0BC0B
	pop	bp	;@0BC0E
	pop	es	;@0BC0F
	mov	si, STRUC_DEFAULT_ROUTINES	;@0BC10
	call	FOR_EACH_MEMBER	;@0BC13
	call	NOTE_DUP_END	;@0BC16
	clc	;@0BC19
	ret	;@0BC1A

; INIT_RESERVED: a reserved-room entry ("?"): CX bytes reserved (RESERVE_BYTES); carry clear to go
; on.
INIT_RESERVED:	mov	ax, cx	;@0BC1B
	call	RESERVE_BYTES	;@0BC1D
	clc	;@0BC20
	ret	;@0BC21

; INIT_ADDRESS: a fixup entry: its offset BX:DX plus the instance start (DUP_REPEAT_COUNT) noted as
; a fixup (NOTE_ADDRESS_FIXUP); carry clear to go on.
INIT_ADDRESS:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]	;@0BC22
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]	;@0BC26
	call	NOTE_ADDRESS_FIXUP	;@0BC2A
	clc	;@0BC2D
	ret	;@0BC2E
EMIT_UNION_MEMBER:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]	;@0BC2F
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]	;@0BC33
	mov	word ptr ds:[DATA_ITEM_COUNT], bx	;@0BC37
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx	;@0BC3B
	push	es	;@0BC3F
	push	bp	;@0BC40
	mov	si, MEMBER_DATA_ROUTINES	;@0BC41
	call	FOR_EACH_MEMBER	;@0BC44
	pop	bp	;@0BC47
	pop	es	;@0BC48
	jae	EMIT_STRUC_MEMBER_RET	;@0BC49
	call	STRUC_FILL_GAP_2	;@0BC4B
	jne	EMIT_STRUC_MEMBER_RET	;@0BC4E
	mov	si, STRUC_DEFAULT_ROUTINES	;@0BC50
	call	FOR_EACH_MEMBER	;@0BC53
	call	STRUC_FILL_GAP	;@0BC56
	clc	;@0BC59
	ret	;@0BC5A
EMIT_STRUC_MEMBER	label	near
	add	bx, word ptr ds:[DUP_REPEAT_COUNT]	;@0BC5B
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]	;@0BC5F
	mov	word ptr ds:[DATA_ITEM_COUNT], bx	;@0BC63
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx	;@0BC67
	push	es	;@0BC6B
	push	bp	;@0BC6C
	mov	si, MEMBER_DATA_ROUTINES	;@0BC6D
	call	FOR_EACH_MEMBER	;@0BC70
	pop	bp	;@0BC73
	pop	es	;@0BC74
	jae	EMIT_STRUC_MEMBER_RET	;@0BC75
	call	STRUC_FILL_GAP_2	;@0BC77
	jne	EMIT_STRUC_MEMBER_RET	;@0BC7A
	mov	si, STRUC_DEFAULT_ROUTINES	;@0BC7C
	call	FOR_EACH_MEMBER	;@0BC7F
	clc	;@0BC82
; EMIT_STRUC_MEMBER_RET: return: the end of EMIT_STRUC_MEMBER, also taken by EMIT_STRUC_MEMBER and
; EMIT_UNION_MEMBER when the entry holds no data or STRUC_FILL_GAP_2 fails (formerly
; ERROR_STRUCT_OVERRIDE_RET).
EMIT_STRUC_MEMBER_RET	label	near
@@1:	ret	;@0BC83

; SKIP_INIT_VALUE, SKIP_INIT_STRUC, SKIP_INIT_UNION: the tables at 1FCEh and 1FD8h: a member's value
; in the initializer passed over (a nested "<...>" too; "Need angle brackets for structure fill").
SKIP_INIT_VALUE:	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0BC84
	call	PARSE_OPERAND_2	;@0BC88
	jne	@@1	;@0BC8B
	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0BC8D
@@1:	ret	;@0BC91
SKIP_INIT_UNION:	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0BC92
	call	NEXT_TOKEN	;@0BC96
	jne	@@8	;@0BC99
	cmp	ax, word ptr ds:[SYM_GT]	;@0BC9B
	je	@@8	;@0BC9F
	cmp	ax, word ptr ds:[KW_COMMA]	;@0BCA1
	je	@@8	;@0BCA5
	cmp	ax, word ptr ds:[SYM_QUESTION]	;@0BCA7
	je	@@7	;@0BCAB
	cmp	ax, word ptr ds:[SYM_LT]	;@0BCAD
	jne	@@2	;@0BCB1
	add	si, 2	;@0BCB3
	jmp	short @@3	;@0BCB6
@@2:	mov	cx, 4Dh	;@0BCB8
	call	ERROR_REPORT	;@0BCBB
@@3:	mov	si, MEMBER_SKIP_ROUTINES	;@0BCBE
	call	FOR_EACH_MEMBER	;@0BCC1
	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0BCC4
	call	NEXT_TOKEN	;@0BCC8
	jne	@@5	;@0BCCB
	cmp	ax, word ptr ds:[SYM_GT]	;@0BCCD
	jne	@@4	;@0BCD1
	add	si, 2	;@0BCD3
	jmp	short @@8	;@0BCD6
@@4:	mov	cx, 52h	;@0BCD8
	jmp	short @@6	;@0BCDB
@@5:	mov	cx, 9	;@0BCDD
@@6:	call	ERROR_REPORT	;@0BCE0
	jmp	short @@8	;@0BCE3
@@7:	add	si, 2	;@0BCE5
@@8:	call	NEXT_TOKEN	;@0BCE8
	jne	@@9	;@0BCEB
	cmp	ax, word ptr ds:[KW_COMMA]	;@0BCED
	jne	@@9	;@0BCF1
	add	si, 2	;@0BCF3
@@9:	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0BCF6

; CONTINUE_MEMBER_WALK: a FOR_EACH_MEMBER routine that goes on to the next member (no carry).
CONTINUE_MEMBER_WALK:	clc	;@0BCFA
	ret	;@0BCFB
SKIP_INIT_STRUC:	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0BCFC
	call	NEXT_TOKEN	;@0BD00
	jne	@@4	;@0BD03
	cmp	ax, word ptr ds:[SYM_GT]	;@0BD05
	je	@@4	;@0BD09
	cmp	ax, word ptr ds:[KW_COMMA]	;@0BD0B
	je	@@4	;@0BD0F
	cmp	ax, word ptr ds:[SYM_QUESTION]	;@0BD11
	je	@@1	;@0BD15
	mov	si, MEMBER_SKIP_ROUTINES	;@0BD17
	call	FOR_EACH_MEMBER	;@0BD1A
	mov	si, word ptr ds:[INIT_TOKEN_POS]	;@0BD1D
	jmp	short @@2	;@0BD21
@@1:	add	si, 2	;@0BD23
@@2:	call	NEXT_TOKEN	;@0BD26
	jne	@@3	;@0BD29
	cmp	ax, word ptr ds:[KW_COMMA]	;@0BD2B
	jne	@@3	;@0BD2F
	add	si, 2	;@0BD31
@@3:	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0BD34
	clc	;@0BD38
@@4:	ret	;@0BD39

; STRUC_HAS_DATA: the table at 1FE2h: carry when a member holds data (a nested structure asks its
; own members).
STRUC_HAS_DATA:	mov	si, MEMBER_DATA_ROUTINES	;@0BD3A
	jmp	FOR_EACH_MEMBER	;@0BD3D

; MEMBER_HAS_DATA, MEMBER_HAS_NO_DATA: STRUC_HAS_DATA's answers for one member.
MEMBER_HAS_DATA:	stc	;@0BD40
	ret	;@0BD41
MEMBER_HAS_NO_DATA:	clc	;@0BD42
	ret	;@0BD43

; INS_CWDE: the CWDE instruction.
INS_CWDE:	mov	al, 98h	;@0BD44
	jmp	short ENC_386_NO_OPERANDS	;@0BD46

; INS_CMPSD: the CMPSD instruction.
INS_CMPSD:	mov	al, 0A7h	;@0BD48
	jmp	short ENC_386_NO_OPERANDS	;@0BD4A

; INS_CDQ: the CDQ instruction.
INS_CDQ:	mov	al, 99h	;@0BD4C
	jmp	short ENC_386_NO_OPERANDS	;@0BD4E

; INS_INSD: the INSD instruction.
INS_INSD:	mov	al, 6Dh	;@0BD50
	jmp	short ENC_386_NO_OPERANDS	;@0BD52

; INS_IRETD: the IRETD instruction.
INS_IRETD:	mov	al, 0CFh	;@0BD54
	jmp	short ENC_386_NO_OPERANDS	;@0BD56

; INS_LODSD: the LODSD instruction.
INS_LODSD:	mov	al, 0ADh	;@0BD58
	jmp	short ENC_386_NO_OPERANDS	;@0BD5A

; INS_MOVSD: the MOVSD instruction.
INS_MOVSD:	mov	al, 0A5h	;@0BD5C
	jmp	short ENC_386_NO_OPERANDS	;@0BD5E

; INS_OUTSD: the OUTSD instruction.
INS_OUTSD:	mov	al, 6Fh	;@0BD60
	jmp	short ENC_386_NO_OPERANDS	;@0BD62

; INS_POPAD: the POPAD instruction.
INS_POPAD:	mov	al, 61h	;@0BD64
	jmp	short ENC_386_NO_OPERANDS	;@0BD66

; INS_POPFD: the POPFD instruction.
INS_POPFD:	mov	al, 9Dh	;@0BD68
	jmp	short ENC_386_NO_OPERANDS	;@0BD6A

; INS_PUSHAD: the PUSHAD instruction.
INS_PUSHAD:	mov	al, 60h	;@0BD6C
	jmp	short ENC_386_NO_OPERANDS	;@0BD6E

; INS_PUSHFD: the PUSHFD instruction.
INS_PUSHFD:	mov	al, 9Ch	;@0BD70
	jmp	short ENC_386_NO_OPERANDS	;@0BD72

; INS_SCASD: the SCASD instruction.
INS_SCASD:	mov	al, 0AFh	;@0BD74
	jmp	short ENC_386_NO_OPERANDS	;@0BD76

; INS_LEAVED: the LEAVED instruction.
INS_LEAVED:	mov	al, 0C9h	;@0BD78
	jmp	short ENC_386_NO_OPERANDS	;@0BD7A

; INS_STOSD: the STOSD instruction.
INS_STOSD:	mov	al, 0ABh	;@0BD7C

; ENC_386_NO_OPERANDS: the encoder of the 386 instructions without operands: CDQ, CMPSD, CWDE,
; INSD, IRETD, LEAVED, LODSD, MOVSD, OUTSD, POPAD, POPFD, PUSHAD, PUSHFD, SCASD and STOSD (AL the
; opcode, kept in ENCODER_CODE): after EMIT_PENDING_PROLOG, ENC_386_NO_OPERANDS_BODY, or
; ERROR_PROCESSOR when .386 is not on (MODE_FLAGS bit 8).
ENC_386_NO_OPERANDS:	mov	byte ptr ds:[ENCODER_CODE], al	;@0BD7E
	call	EMIT_PENDING_PROLOG	;@0BD81
	jne	ENC_386_NO_OPERANDS_SKIP	;@0BD84
	test	word ptr ds:[MODE_FLAGS], 8	;@0BD86
	je	ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR	;@0BD8C
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0BD8E
	call	ENC_386_NO_OPERANDS_BODY	;@0BD92
	jmp	END_OF_STATEMENT	;@0BD95

; ENC_386_NO_OPERANDS_SKIP: skip the rest of the line: a jump island placed after ENC_386_NO_OPERANDS.
ENC_386_NO_OPERANDS_SKIP:	jmp	SKIP_REST_OF_LINE	;@0BD98

; ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after ENC_386_NO_OPERANDS.
ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0BD9B

; INS_LSS: the LSS instruction.
INS_LSS:	mov	al, 0B2h	;@0BD9E
	jmp	short ENC_LOAD_FAR_386	;@0BDA0

; INS_LFS: the LFS instruction.
INS_LFS:	mov	al, 0B4h	;@0BDA2
	jmp	short ENC_LOAD_FAR_386	;@0BDA4

; INS_LGS: the LGS instruction.
INS_LGS:	mov	al, 0B5h	;@0BDA6

; ENC_LOAD_FAR_386: the encoder of the loads of a far pointer into FS, GS or SS: LFS, LGS and
; LSS.
ENC_LOAD_FAR_386:	mov	byte ptr ds:[ENCODER_CODE], al	;@0BDA8
	call	EMIT_PENDING_PROLOG	;@0BDAB
	jne	ENC_386_NO_OPERANDS_SKIP	;@0BDAE
	test	word ptr ds:[MODE_FLAGS], 8	;@0BDB0
	je	ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR	;@0BDB6
	call	PARSE_TWO_OPERANDS	;@0BDB8
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0BDBB
	call	ENC_LOAD_FAR_386_BODY	;@0BDBF
	jmp	END_OF_STATEMENT	;@0BDC2

; INS_BT: the BT instruction.
INS_BT:	mov	al, 20h	;@0BDC5
	jmp	short ENC_BIT_TEST	;@0BDC7

; INS_BTC: the BTC instruction.
INS_BTC:	mov	al, 38h	;@0BDC9
	jmp	short ENC_BIT_TEST	;@0BDCB

; INS_BTR: the BTR instruction.
INS_BTR:	mov	al, 30h	;@0BDCD
	jmp	short ENC_BIT_TEST	;@0BDCF

; INS_BTS: the BTS instruction.
INS_BTS:	mov	al, 28h	;@0BDD1

; ENC_BIT_TEST: the encoder of the bit tests: BT, BTC, BTR and BTS.
ENC_BIT_TEST:	mov	byte ptr ds:[ENCODER_CODE], al	;@0BDD3
	call	EMIT_PENDING_PROLOG	;@0BDD6
	jne	ENC_386_NO_OPERANDS_SKIP	;@0BDD9
	test	word ptr ds:[MODE_FLAGS], 8	;@0BDDB
	je	ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR	;@0BDE1
	call	PARSE_TWO_OPERANDS	;@0BDE3
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0BDE6
	call	ENC_BIT_TEST_BODY	;@0BDEA
	jmp	END_OF_STATEMENT	;@0BDED

; INS_BSF: the BSF instruction.
INS_BSF:	mov	al, 0BCh	;@0BDF0
	jmp	short ENC_BIT_SCAN	;@0BDF2

; INS_BSR: the BSR instruction.
INS_BSR:	mov	al, 0BDh	;@0BDF4

; ENC_BIT_SCAN: the encoder of the bit scans: BSF and BSR.
ENC_BIT_SCAN:	mov	byte ptr ds:[ENCODER_CODE], al	;@0BDF6
	call	EMIT_PENDING_PROLOG	;@0BDF9
	jne	ENC_386_NO_OPERANDS_SKIP	;@0BDFC
	test	word ptr ds:[MODE_FLAGS], 8	;@0BDFE
	je	ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR	;@0BE04
	call	PARSE_TWO_OPERANDS	;@0BE06
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0BE09
	call	ENC_BIT_SCAN_BODY	;@0BE0D
	jmp	END_OF_STATEMENT	;@0BE10

; INS_MOVSX: the MOVSX instruction.
INS_MOVSX:	mov	al, 0BEh	;@0BE13
	jmp	short ENC_MOVE_EXTEND	;@0BE15

; INS_MOVZX: the MOVZX instruction.
INS_MOVZX:	mov	al, 0B6h	;@0BE17

; ENC_MOVE_EXTEND: the encoder of the moves with sign or zero extension: MOVSX and MOVZX.
ENC_MOVE_EXTEND:	mov	byte ptr ds:[ENCODER_CODE], al	;@0BE19
	call	EMIT_PENDING_PROLOG	;@0BE1C
	jne	ENC_DOUBLE_SHIFT_SKIP	;@0BE1F
	test	word ptr ds:[MODE_FLAGS], 8	;@0BE21
	je	ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR	;@0BE27
	call	PARSE_TWO_OPERANDS	;@0BE29
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0BE2C
	call	ENC_MOVE_EXTEND_BODY	;@0BE30
	jmp	END_OF_STATEMENT	;@0BE33

; INS_SHLD: the SHLD instruction.
INS_SHLD:	mov	al, 0A4h	;@0BE36
	jmp	short ENC_DOUBLE_SHIFT	;@0BE38

; INS_SHRD: the SHRD instruction.
INS_SHRD:	mov	al, 0ACh	;@0BE3A

; ENC_DOUBLE_SHIFT: the encoder of the double-precision shifts: SHLD and SHRD.
ENC_DOUBLE_SHIFT:	mov	byte ptr ds:[ENCODER_CODE], al	;@0BE3C
	call	EMIT_PENDING_PROLOG	;@0BE3F
	jne	ENC_DOUBLE_SHIFT_SKIP	;@0BE42
	test	word ptr ds:[MODE_FLAGS], 8	;@0BE44
	je	ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR	;@0BE4A
	call	PARSE_THREE_OPERANDS	;@0BE4C
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0BE4F
	call	ENC_DOUBLE_SHIFT_BODY_2	;@0BE53
	jmp	END_OF_STATEMENT	;@0BE56

; ENC_DOUBLE_SHIFT_SKIP: skip the rest of the line: a jump island placed after ENC_DOUBLE_SHIFT.
ENC_DOUBLE_SHIFT_SKIP:	jmp	SKIP_REST_OF_LINE	;@0BE59

; ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after ENC_DOUBLE_SHIFT.
ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0BE5C

; INS_SETA: the SETA and SETNBE instructions.
INS_SETA:	mov	al, 97h	;@0BE5F
	jmp	short ENC_SETCC	;@0BE61

; INS_SETAE: the SETAE, SETNB and SETNC instructions.
INS_SETAE:	mov	al, 93h	;@0BE63
	jmp	short ENC_SETCC	;@0BE65

; INS_SETB: the SETB, SETC and SETNAE instructions.
INS_SETB:	mov	al, 92h	;@0BE67
	jmp	short ENC_SETCC	;@0BE69

; INS_SETBE: the SETBE and SETNA instructions.
INS_SETBE:	mov	al, 96h	;@0BE6B
	jmp	short ENC_SETCC	;@0BE6D

; INS_SETE: the SETE and SETZ instructions.
INS_SETE:	mov	al, 94h	;@0BE6F
	jmp	short ENC_SETCC	;@0BE71

; INS_SETG: the SETG and SETNLE instructions.
INS_SETG:	mov	al, 9Fh	;@0BE73
	jmp	short ENC_SETCC	;@0BE75

; INS_SETGE: the SETGE and SETNL instructions.
INS_SETGE:	mov	al, 9Dh	;@0BE77
	jmp	short ENC_SETCC	;@0BE79

; INS_SETL: the SETL and SETNGE instructions.
INS_SETL:	mov	al, 9Ch	;@0BE7B
	jmp	short ENC_SETCC	;@0BE7D

; INS_SETLE: the SETLE and SETNG instructions.
INS_SETLE:	mov	al, 9Eh	;@0BE7F
	jmp	short ENC_SETCC	;@0BE81

; INS_SETNE: the SETNE and SETNZ instructions.
INS_SETNE:	mov	al, 95h	;@0BE83
	jmp	short ENC_SETCC	;@0BE85

; INS_SETNO: the SETNO instruction.
INS_SETNO:	mov	al, 91h	;@0BE87
	jmp	short ENC_SETCC	;@0BE89

; INS_SETNP: the SETNP and SETPO instructions.
INS_SETNP:	mov	al, 9Bh	;@0BE8B
	jmp	short ENC_SETCC	;@0BE8D

; INS_SETNS: the SETNS instruction.
INS_SETNS:	mov	al, 99h	;@0BE8F
	jmp	short ENC_SETCC	;@0BE91

; INS_SETO: the SETO instruction.
INS_SETO:	mov	al, 90h	;@0BE93
	jmp	short ENC_SETCC	;@0BE95

; INS_SETP: the SETP and SETPE instructions.
INS_SETP:	mov	al, 9Ah	;@0BE97
	jmp	short ENC_SETCC	;@0BE99

; INS_SETS: the SETS instruction.
INS_SETS:	mov	al, 98h	;@0BE9B
; ENC_SETCC: a SETcc, its second opcode byte in AL: one operand encoded by ENC_SETCC_BODY, 386
; only ([MODE_FLAGS] bit 3), else "Illegal instruction for currently selected processor(s)".
ENC_SETCC:	mov	byte ptr ds:[ENCODER_CODE], al	;@0BE9D
	call	EMIT_PENDING_PROLOG	;@0BEA0
	jne	ENC_DOUBLE_SHIFT_SKIP	;@0BEA3
	test	word ptr ds:[MODE_FLAGS], 8	;@0BEA5
	je	ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR	;@0BEAB
	call	NEED_OPERAND	;@0BEAD
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0BEB0
	call	ENC_SETCC_BODY	;@0BEB4
	jmp	END_OF_STATEMENT	;@0BEB7

; INS_JECXZ: the JECXZ instruction.
INS_JECXZ:	mov	al, 0E3h	;@0BEBA
	jmp	short ENC_LOOP_32	;@0BEBC

; INS_LOOPD: the LOOPD instruction.
INS_LOOPD:	mov	al, 0E2h	;@0BEBE
	jmp	short ENC_LOOP_32	;@0BEC0

; INS_LOOPDE: the LOOPDE and LOOPDZ instructions.
INS_LOOPDE:	mov	al, 0E1h	;@0BEC2
	jmp	short ENC_LOOP_32	;@0BEC4

; INS_LOOPDNE: the LOOPDNE and LOOPDNZ instructions.
INS_LOOPDNE:	mov	al, 0E0h	;@0BEC6
; ENC_LOOP_32: a 386 LOOPD-family or JECXZ instruction, its opcode in AL: one operand encoded by
; ENC_LOOP_32_BODY (386 only, [MODE_FLAGS] bit 3).
ENC_LOOP_32:	mov	byte ptr ds:[ENCODER_CODE], al	;@0BEC8
	call	EMIT_PENDING_PROLOG	;@0BECB
	jne	ENC_DOUBLE_SHIFT_SKIP	;@0BECE
	test	word ptr ds:[MODE_FLAGS], 8	;@0BED0
	je	ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR	;@0BED6
	call	NEED_OPERAND	;@0BED8
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0BEDB
	call	ENC_LOOP_32_BODY	;@0BEDF
	jmp	END_OF_STATEMENT	;@0BEE2

; INS_BSWAP: the BSWAP instruction.
INS_BSWAP:	call	EMIT_PENDING_PROLOG	;@0BEE5
	jne	INS_CLTS_SKIP	;@0BEE8
	test	word ptr ds:[MODE_FLAGS], 10h	;@0BEEA
	je	INS_CLTS_TO_ERROR_PROCESSOR	;@0BEF0
	call	NEED_OPERAND	;@0BEF2
	call	ENC_BSWAP	;@0BEF5
	jmp	END_OF_STATEMENT	;@0BEF8

; INS_XADD: the XADD instruction.
INS_XADD:	mov	al, 0C0h	;@0BEFB
	jmp	short ENC_EXCHANGE_ADD	;@0BEFD

; INS_CMPXCHG: the CMPXCHG instruction.
INS_CMPXCHG:	mov	al, 0A6h	;@0BEFF
; ENC_EXCHANGE_ADD: a 486 XADD or CMPXCHG, its second opcode byte (even form) in AL: register and r/m
; operands encoded by ENC_EXCHANGE_ADD_BODY (486 only, [MODE_FLAGS] bit 4).
ENC_EXCHANGE_ADD:	mov	byte ptr ds:[ENCODER_CODE], al	;@0BF01
	call	EMIT_PENDING_PROLOG	;@0BF04
	jne	INS_CLTS_SKIP	;@0BF07
	test	word ptr ds:[MODE_FLAGS], 10h	;@0BF09
	je	INS_CLTS_TO_ERROR_PROCESSOR	;@0BF0F
	call	PARSE_TWO_OPERANDS	;@0BF11
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0BF14
	call	ENC_EXCHANGE_ADD_BODY	;@0BF18
	jmp	END_OF_STATEMENT	;@0BF1B

; INS_ARPL: the ARPL instruction.
INS_ARPL:	call	EMIT_PENDING_PROLOG	;@0BF1E
	jne	INS_CLTS_SKIP	;@0BF21
	test	word ptr ds:[MODE_FLAGS], 80h	;@0BF23
	je	INS_CLTS_TO_ERROR_PROCESSOR	;@0BF29
	call	PARSE_TWO_OPERANDS	;@0BF2B
	push	es	;@0BF2E
	push	bp	;@0BF2F
	mov	es, ax	;@0BF30
	mov	bp, di	;@0BF32
	pop	di	;@0BF34
	pop	ax	;@0BF35
	mov	cl, 63h	;@0BF36
	call	INS_ARPL_BODY	;@0BF38
	jmp	END_OF_STATEMENT	;@0BF3B

; INS_CLTS: the CLTS instruction.
INS_CLTS:	call	EMIT_PENDING_PROLOG	;@0BF3E
	jne	INS_CLTS_SKIP	;@0BF41
	test	word ptr ds:[MODE_FLAGS], 80h	;@0BF43
	je	INS_CLTS_TO_ERROR_PROCESSOR	;@0BF49
	mov	cx, 60Fh	;@0BF4B
	call	EMIT_OPCODES_CL_CH	;@0BF4E
	jmp	END_OF_STATEMENT	;@0BF51
; INS_CLTS_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump island for the
; system instructions.
INS_CLTS_SKIP:	jmp	SKIP_REST_OF_LINE	;@0BF54
; INS_CLTS_TO_ERROR_PROCESSOR: "Illegal instruction for currently selected processor(s)" (ERROR_PROCESSOR): a jump
; island for the system instructions.
INS_CLTS_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0BF57

; INS_LAR: the LAR instruction.
INS_LAR:	mov	al, 2	;@0BF5A
	jmp	short ENC_LOAD_ACCESS	;@0BF5C

; INS_LSL: the LSL instruction.
INS_LSL:	mov	al, 3	;@0BF5E
; ENC_LOAD_ACCESS: LAR or LSL with its opcode's low byte in AL: register and r/m operands encoded by
; ENC_LOAD_ACCESS_BODY (privileged instructions enabled only, [MODE_FLAGS] bit 7).
ENC_LOAD_ACCESS:	mov	byte ptr ds:[ENCODER_CODE], al	;@0BF60
	call	EMIT_PENDING_PROLOG	;@0BF63
	jne	INS_CLTS_SKIP	;@0BF66
	test	word ptr ds:[MODE_FLAGS], 80h	;@0BF68
	je	INS_CLTS_TO_ERROR_PROCESSOR	;@0BF6E
	call	PARSE_TWO_OPERANDS	;@0BF70
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0BF73
	call	ENC_LOAD_ACCESS_BODY	;@0BF77
	jmp	END_OF_STATEMENT	;@0BF7A

; INS_LGDT: the LGDT instruction.
INS_LGDT:	mov	al, 10h	;@0BF7D
	jmp	short ENC_DESCRIPTOR_TABLE	;@0BF7F

; INS_LIDT: the LIDT instruction.
INS_LIDT:	mov	al, 18h	;@0BF81
	jmp	short ENC_DESCRIPTOR_TABLE	;@0BF83

; INS_SGDT: the SGDT instruction.
INS_SGDT:	mov	al, 0	;@0BF85
	jmp	short ENC_DESCRIPTOR_TABLE	;@0BF87

; INS_SIDT: the SIDT instruction.
INS_SIDT:	mov	al, 8	;@0BF89

; ENC_DESCRIPTOR_TABLE: the encoder of the descriptor-table register loads and stores: LGDT,
; LIDT, SGDT and SIDT.
ENC_DESCRIPTOR_TABLE:	mov	ah, 1	;@0BF8B
	mov	word ptr ds:[ENCODER_CODE], ax	;@0BF8D
	call	EMIT_PENDING_PROLOG	;@0BF90
	jne	INS_CLTS_SKIP	;@0BF93
	test	word ptr ds:[MODE_FLAGS], 80h	;@0BF95
	je	INS_CLTS_TO_ERROR_PROCESSOR	;@0BF9B
	call	NEED_OPERAND	;@0BF9D
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0BFA0
	call	ENC_DESCRIPTOR_TABLE_BODY	;@0BFA4
	jmp	END_OF_STATEMENT	;@0BFA7

; INS_LLDT: the LLDT instruction.
INS_LLDT:	mov	al, 10h	;@0BFAA
	jmp	short ENC_SYSTEM_SEGMENT	;@0BFAC

; INS_LMSW: the LMSW instruction.
INS_LMSW:	mov	al, 30h	;@0BFAE
	jmp	short ENC_MACHINE_STATUS	;@0BFB0

; INS_LTR: the LTR instruction.
INS_LTR:	mov	al, 18h	;@0BFB2
	jmp	short ENC_SYSTEM_SEGMENT	;@0BFB4

; INS_SLDT: the SLDT instruction.
INS_SLDT:	mov	al, 0	;@0BFB6
	jmp	short ENC_SYSTEM_SEGMENT	;@0BFB8

; INS_SMSW: the SMSW instruction.
INS_SMSW:	mov	al, 20h	;@0BFBA
	jmp	short ENC_MACHINE_STATUS	;@0BFBC

; INS_STR: the STR instruction.
INS_STR:	mov	al, 8	;@0BFBE
	jmp	short ENC_SYSTEM_SEGMENT	;@0BFC0

; INS_VERR: the VERR instruction.
INS_VERR:	mov	al, 20h	;@0BFC2
	jmp	short ENC_SYSTEM_SEGMENT	;@0BFC4

; INS_VERW: the VERW instruction.
INS_VERW:	mov	al, 28h	;@0BFC6
; ENC_SYSTEM_SEGMENT: a 0F 00 system-segment instruction (LLDT, LTR, SLDT, STR, VERR, VERW), its reg field
; in AL: AH = 0, then ENC_SYSTEM_SEGMENT_BODY.
ENC_SYSTEM_SEGMENT:	xor	ah, ah	;@0BFC8
	jmp	short ENC_SYSTEM_SEGMENT_BODY	;@0BFCA
; ENC_MACHINE_STATUS: a 0F 01 machine-status-word instruction (LMSW, SMSW), its reg field in AL: AH = 1,
; then ENC_SYSTEM_SEGMENT_BODY.
ENC_MACHINE_STATUS:	mov	ah, 1	;@0BFCC
; ENC_SYSTEM_SEGMENT_BODY: the common tail of ENC_SYSTEM_SEGMENT and ENC_MACHINE_STATUS: AX (AL =
; the reg field, AH = 0 for opcode 0F 00 or 1 for 0F 01) saved in ENCODER_CODE; needs privileged
; instructions (MODE_FLAGS 80h, else ERROR_PROCESSOR) and an operand, then ENC_SYSTEM_SEGMENT_BODY_2
; with CX = ENCODER_CODE.
ENC_SYSTEM_SEGMENT_BODY:	mov	word ptr ds:[ENCODER_CODE], ax	;@0BFCE
	call	EMIT_PENDING_PROLOG	;@0BFD1
	jne	INS_INVLPG_SKIP	;@0BFD4
	test	word ptr ds:[MODE_FLAGS], 80h	;@0BFD6
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0BFDC
	call	NEED_OPERAND	;@0BFDE
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0BFE1
	call	ENC_SYSTEM_SEGMENT_BODY_2	;@0BFE5
	jmp	END_OF_STATEMENT	;@0BFE8

; INS_INVD: the INVD instruction.
INS_INVD:	mov	al, 8	;@0BFEB
	jmp	short ENC_CACHE	;@0BFED

; INS_WBINVD: the WBINVD instruction.
INS_WBINVD:	mov	al, 9	;@0BFEF

; ENC_CACHE: the encoder of the 486 cache instructions: INVD and WBINVD.
ENC_CACHE:	mov	ah, al	;@0BFF1
	mov	al, 0Fh	;@0BFF3
	mov	word ptr ds:[ENCODER_CODE], ax	;@0BFF5
	call	EMIT_PENDING_PROLOG	;@0BFF8
	jne	INS_INVLPG_SKIP	;@0BFFB
	test	word ptr ds:[MODE_FLAGS], 10h	;@0BFFD
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0C003
	test	word ptr ds:[MODE_FLAGS], 80h	;@0C005
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0C00B
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C00D
	call	EMIT_OPCODES_CL_CH	;@0C011
	jmp	END_OF_STATEMENT	;@0C014

; INS_INVLPG: the INVLPG instruction.
INS_INVLPG:	call	EMIT_PENDING_PROLOG	;@0C017
	jne	INS_INVLPG_SKIP	;@0C01A
	test	word ptr ds:[MODE_FLAGS], 10h	;@0C01C
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0C022
	test	word ptr ds:[MODE_FLAGS], 80h	;@0C024
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0C02A
	call	NEED_OPERAND	;@0C02C
	call	ENC_INVLPG	;@0C02F
	jmp	END_OF_STATEMENT	;@0C032
; INS_INVLPG_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump island for the
; system and 486 instructions.
INS_INVLPG_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C035
; INS_INVLPG_TO_ERROR_PROCESSOR: "Illegal instruction for currently selected processor(s)" (ERROR_PROCESSOR): a jump
; island for the system and 486 instructions.
INS_INVLPG_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0C038

; INS_BOUND: the BOUND instruction.
INS_BOUND:	call	EMIT_PENDING_PROLOG	;@0C03B
	jne	INS_INVLPG_SKIP	;@0C03E
	test	word ptr ds:[MODE_FLAGS], 2	;@0C040
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0C046
	call	PARSE_TWO_OPERANDS	;@0C048
	mov	cl, 62h	;@0C04B
	call	ENC_BOUND	;@0C04D
	jmp	END_OF_STATEMENT	;@0C050

; INS_ENTER: the ENTER instruction.
INS_ENTER:	call	EMIT_PENDING_PROLOG	;@0C053
	jne	INS_INVLPG_SKIP	;@0C056
	test	word ptr ds:[MODE_FLAGS], 2	;@0C058
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0C05E
	call	PARSE_TWO_OPERANDS	;@0C060
	call	ENC_ENTER	;@0C063
	jmp	END_OF_STATEMENT	;@0C066

; INS_ENTERW: the ENTERW instruction.
INS_ENTERW:	call	EMIT_PENDING_PROLOG	;@0C069
	jne	INS_INVLPG_SKIP	;@0C06C
	call	PARSE_TWO_OPERANDS	;@0C06E
	call	ENC_ENTERW	;@0C071
	jmp	END_OF_STATEMENT	;@0C074

; INS_ENTERD: the ENTERD instruction.
INS_ENTERD:	call	EMIT_PENDING_PROLOG	;@0C077
	jne	INS_INVLPG_SKIP	;@0C07A
	test	word ptr ds:[MODE_FLAGS], 8	;@0C07C
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0C082
	call	PARSE_TWO_OPERANDS	;@0C084
	call	ENC_ENTERD	;@0C087
	jmp	END_OF_STATEMENT	;@0C08A

; INS_INS: the INS instruction.
INS_INS:	call	EMIT_PENDING_PROLOG	;@0C08D
	jne	INS_INVLPG_SKIP	;@0C090
	test	word ptr ds:[MODE_FLAGS], 2	;@0C092
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0C098
	call	DEFAULT_SEG_ES	;@0C09A
	call	PARSE_TWO_OPERANDS	;@0C09D
	mov	cl, 6Ch	;@0C0A0
	call	ENC_INS	;@0C0A2
	call	DEFAULT_SEG_DS	;@0C0A5
	jmp	END_OF_STATEMENT	;@0C0A8

; INS_OUTS: the OUTS instruction.
INS_OUTS:	call	EMIT_PENDING_PROLOG	;@0C0AB
	jne	INS_INVLPG_SKIP	;@0C0AE
	test	word ptr ds:[MODE_FLAGS], 2	;@0C0B0
	je	INS_INVLPG_TO_ERROR_PROCESSOR	;@0C0B6
	call	PARSE_TWO_OPERANDS	;@0C0B8
	push	es	;@0C0BB
	push	bp	;@0C0BC
	mov	es, ax	;@0C0BD
	mov	bp, di	;@0C0BF
	pop	di	;@0C0C1
	pop	ax	;@0C0C2
	mov	cl, 6Eh	;@0C0C3
	call	ENC_INS	;@0C0C5
	jmp	END_OF_STATEMENT	;@0C0C8

; INS_INSB: the INSB instruction.
INS_INSB:	mov	al, 6Ch	;@0C0CB
	jmp	short ENC_186_NO_OPERANDS	;@0C0CD

; INS_OUTSB: the OUTSB instruction.
INS_OUTSB:	mov	al, 6Eh	;@0C0CF
	jmp	short ENC_186_NO_OPERANDS	;@0C0D1

; INS_LEAVE: the LEAVE instruction.
INS_LEAVE:	mov	al, 0C9h	;@0C0D3
; ENC_186_NO_OPERANDS: a one-byte 186 instruction, its opcode in AL (INSB, OUTSB, LEAVE): emitted, 186 and
; up only ([MODE_FLAGS] bit 1).
ENC_186_NO_OPERANDS:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C0D5
	call	EMIT_PENDING_PROLOG	;@0C0D8
	jne	ENC_FPU_BCD_SKIP	;@0C0DB
	test	word ptr ds:[MODE_FLAGS], 2	;@0C0DD
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR	;@0C0E3
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C0E5
	call	EMIT_OPCODE_CL	;@0C0E9
	jmp	END_OF_STATEMENT	;@0C0EC

; INS_PUSHA: the PUSHA instruction.
INS_PUSHA:	mov	al, 60h	;@0C0EF
	jmp	short ENC_186_NO_OPERANDS_W	;@0C0F1

; INS_POPA: the POPA instruction.
INS_POPA:	mov	al, 61h	;@0C0F3
	jmp	short ENC_186_NO_OPERANDS_W	;@0C0F5

; INS_INSW: the INSW instruction.
INS_INSW:	mov	al, 6Dh	;@0C0F7
	jmp	short ENC_186_NO_OPERANDS_W	;@0C0F9

; INS_OUTSW: the OUTSW instruction.
INS_OUTSW:	mov	al, 6Fh	;@0C0FB

; ENC_186_NO_OPERANDS_W: the encoder of the 186 instructions without operands (word forms):
; INSW, OUTSW, POPA and PUSHA.
ENC_186_NO_OPERANDS_W:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C0FD
	call	EMIT_PENDING_PROLOG	;@0C100
	jne	ENC_FPU_BCD_SKIP	;@0C103
	test	word ptr ds:[MODE_FLAGS], 2	;@0C105
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR	;@0C10B
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C10D
	call	ENC_NO_OPERANDS_W_BODY	;@0C111
	jmp	END_OF_STATEMENT	;@0C114

; INS_FBLD: the FBLD instruction.
INS_FBLD:	mov	al, 20h	;@0C117
	jmp	short ENC_FPU_BCD	;@0C119

; INS_FBSTP: the FBSTP instruction.
INS_FBSTP:	mov	al, 30h	;@0C11B

; ENC_FPU_BCD: the encoder of the packed-BCD loads and stores: FBLD and FBSTP.
ENC_FPU_BCD:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C11D
	call	EMIT_PENDING_PROLOG	;@0C120
	jne	ENC_FPU_BCD_SKIP	;@0C123
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C125
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR	;@0C12B
	call	NEED_OPERAND	;@0C12D
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C130
	mov	ch, 0DFh	;@0C134
	call	FPU_TBYTE_OPERAND	;@0C136
	jmp	END_OF_STATEMENT	;@0C139

; ENC_FPU_BCD_SKIP: skip the rest of the line: a jump island placed after ENC_FPU_BCD.
ENC_FPU_BCD_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C13C

; ENC_FPU_BCD_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after ENC_FPU_BCD.
ENC_FPU_BCD_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0C13F

; INS_FWAIT: the FWAIT instruction.
INS_FWAIT:	call	EMIT_PENDING_PROLOG	;@0C142
	jne	ENC_FPU_BCD_SKIP	;@0C145
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C147
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR	;@0C14D
	call	EMIT_FWAIT	;@0C14F
	jmp	END_OF_STATEMENT	;@0C152

; INS_FLD: the FLD instruction.
INS_FLD:	mov	ax, 28h	;@0C155
	jmp	short ENC_FPU_LOAD_STORE	;@0C158

; INS_FSTP: the FSTP instruction.
INS_FSTP:	mov	ax, 1838h	;@0C15A

; ENC_FPU_LOAD_STORE: the encoder of the real loads and stores: FLD and FSTP.
ENC_FPU_LOAD_STORE:	mov	word ptr ds:[ENCODER_CODE], ax	;@0C15D
	call	EMIT_PENDING_PROLOG	;@0C160
	jne	ENC_FPU_BCD_SKIP	;@0C163
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C165
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR	;@0C16B
	call	PARSE_ST	;@0C16D
	je	@@1	;@0C170
	call	PARSE_OPERAND	;@0C172
	jne	@@3	;@0C175
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C177
	call	FPU_LOAD_STORE_REAL	;@0C17B
	jmp	END_OF_STATEMENT	;@0C17E
@@1:	mov	ch, 0D9h	;@0C181
	mov	cl, byte ptr ds:[ENCODER_CODE+1]	;@0C183
	and	cl, cl	;@0C187
	je	@@2	;@0C189
	or	ch, 4	;@0C18B
@@2:	call	FPU_ONE_OPERAND	;@0C18E
	jmp	END_OF_STATEMENT	;@0C191
@@3:	mov	cl, byte ptr ds:[ENCODER_CODE+1]	;@0C194
	mov	ch, 0D9h	;@0C198
	and	cl, cl	;@0C19A
	je	@@4	;@0C19C
	or	ch, 4	;@0C19E
@@4:	or	cl, 0C1h	;@0C1A1
	call	FPU_NO_OPERANDS_BODY	;@0C1A4
	jmp	END_OF_STATEMENT	;@0C1A7

; INS_FILD: the FILD instruction.
INS_FILD:	mov	ax, 28h	;@0C1AA
	jmp	short ENC_FPU_INT_LOAD_STORE	;@0C1AD

; INS_FISTP: the FISTP instruction.
INS_FISTP:	mov	ax, 1838h	;@0C1AF

; ENC_FPU_INT_LOAD_STORE: the encoder of the integer loads and stores: FILD and FISTP.
ENC_FPU_INT_LOAD_STORE:	mov	word ptr ds:[ENCODER_CODE], ax	;@0C1B2
	call	EMIT_PENDING_PROLOG	;@0C1B5
	jne	ENC_FPU_INT_LOAD_STORE_SKIP	;@0C1B8
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C1BA
	je	ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR	;@0C1C0
	call	NEED_OPERAND	;@0C1C2
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C1C5
	call	FPU_INTEGER_LOAD_STORE	;@0C1C9
	jmp	END_OF_STATEMENT	;@0C1CC

; ENC_FPU_INT_LOAD_STORE_SKIP: skip the rest of the line: a jump island placed after ENC_FPU_INT_LOAD_STORE.
ENC_FPU_INT_LOAD_STORE_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C1CF

; ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after ENC_FPU_INT_LOAD_STORE.
ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0C1D2

; INS_FLDENV: the FLDENV instruction.
INS_FLDENV:	mov	ax, 0D920h	;@0C1D5
	jmp	short ENC_FPU_ENVIRONMENT	;@0C1D8

; INS_FRSTOR: the FRSTOR instruction.
INS_FRSTOR:	mov	ax, 0DD20h	;@0C1DA
	jmp	short ENC_FPU_ENVIRONMENT	;@0C1DD

; INS_FSAVE: the FSAVE instruction.
INS_FSAVE:	mov	ax, 0DD30h	;@0C1DF
	jmp	short ENC_FPU_ENVIRONMENT	;@0C1E2

; INS_FSTENV: the FSTENV instruction.
INS_FSTENV:	mov	ax, 0D930h	;@0C1E4

; ENC_FPU_ENVIRONMENT: the encoder of the environment and state saves and restores: FLDENV,
; FRSTOR, FSAVE and FSTENV.
ENC_FPU_ENVIRONMENT:	mov	word ptr ds:[ENCODER_CODE], ax	;@0C1E7
	call	EMIT_PENDING_PROLOG	;@0C1EA
	jne	ENC_FPU_INT_LOAD_STORE_SKIP	;@0C1ED
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C1EF
	je	ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR	;@0C1F5
	call	NEED_OPERAND	;@0C1F7
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C1FA
	call	FPU_MEMORY_OPERAND	;@0C1FE
	jmp	END_OF_STATEMENT	;@0C201

; INS_FNSAVE: the FNSAVE instruction.
INS_FNSAVE:	mov	ax, 0DD30h	;@0C204
	jmp	short ENC_FPU_ENVIRONMENT_NW	;@0C207

; INS_FNSTENV: the FNSTENV instruction.
INS_FNSTENV:	mov	ax, 0D930h	;@0C209

; ENC_FPU_ENVIRONMENT_NW: the encoder of the no-wait environment and state saves: FNSAVE and
; FNSTENV.
ENC_FPU_ENVIRONMENT_NW:	mov	word ptr ds:[ENCODER_CODE], ax	;@0C20C
	call	EMIT_PENDING_PROLOG	;@0C20F
	jne	ENC_FPU_INT_LOAD_STORE_SKIP	;@0C212
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C214
	je	ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR	;@0C21A
	call	NEED_OPERAND	;@0C21C
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C21F
	call	FPU_MEMORY_NOWAIT	;@0C223
	jmp	END_OF_STATEMENT	;@0C226

; INS_FSTSW: the FSTSW instruction.
INS_FSTSW:	call	EMIT_PENDING_PROLOG	;@0C229
	jne	ENC_FPU_INT_LOAD_STORE_SKIP	;@0C22C
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C22E
	je	ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR	;@0C234
	call	NEED_OPERAND	;@0C236
	mov	cx, 0DD38h	;@0C239
	call	ENC_FSTSW	;@0C23C
	jmp	END_OF_STATEMENT	;@0C23F

; INS_FLDCW: the FLDCW instruction.
INS_FLDCW:	mov	ax, 0D928h	;@0C242
	jmp	short ENC_FPU_CONTROL_WORD	;@0C245

; INS_FSTCW: the FSTCW instruction.
INS_FSTCW:	mov	ax, 0D938h	;@0C247

; ENC_FPU_CONTROL_WORD: the encoder of the control word loads and stores: FLDCW and FSTCW.
ENC_FPU_CONTROL_WORD:	mov	word ptr ds:[ENCODER_CODE], ax	;@0C24A
	call	EMIT_PENDING_PROLOG	;@0C24D
	jne	INS_FNSTCW_SKIP	;@0C250
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C252
	je	INS_FNSTCW_TO_ERROR_PROCESSOR	;@0C258
	call	NEED_OPERAND	;@0C25A
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C25D
	call	FPU_WORD_OPERAND	;@0C261
	jmp	END_OF_STATEMENT	;@0C264

; INS_FNSTSW: the FNSTSW instruction.
INS_FNSTSW:	call	EMIT_PENDING_PROLOG	;@0C267
	jne	INS_FNSTCW_SKIP	;@0C26A
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C26C
	je	INS_FNSTCW_TO_ERROR_PROCESSOR	;@0C272
	call	NEED_OPERAND	;@0C274
	mov	cx, 0DD38h	;@0C277
	call	ENC_FNSTSW	;@0C27A
	jmp	END_OF_STATEMENT	;@0C27D

; INS_FNSTCW: the FNSTCW instruction.
INS_FNSTCW:	mov	ax, 0D938h	;@0C280
	mov	word ptr ds:[ENCODER_CODE], ax	;@0C283
	call	EMIT_PENDING_PROLOG	;@0C286
	jne	INS_FNSTCW_SKIP	;@0C289
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C28B
	je	INS_FNSTCW_TO_ERROR_PROCESSOR	;@0C291
	call	NEED_OPERAND	;@0C293
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C296
	call	FPU_WORD_NOWAIT	;@0C29A
	jmp	END_OF_STATEMENT	;@0C29D

; INS_FNSTCW_SKIP: skip the rest of the line: a jump island placed after INS_FNSTCW.
INS_FNSTCW_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C2A0

; INS_FNSTCW_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after INS_FNSTCW.
INS_FNSTCW_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0C2A3

; INS_F2XM1: the F2XM1 instruction.
INS_F2XM1:	mov	ax, 0D9F0h	;@0C2A6
	jmp	ENC_FPU_NO_OPERANDS	;@0C2A9

; INS_FABS: the FABS instruction.
INS_FABS:	mov	ax, 0D9E1h	;@0C2AC
	jmp	ENC_FPU_NO_OPERANDS	;@0C2AF

; INS_FCHS: the FCHS instruction.
INS_FCHS:	mov	ax, 0D9E0h	;@0C2B2
	jmp	short ENC_FPU_NO_OPERANDS	;@0C2B5

; INS_FCLEX: the FCLEX instruction.
INS_FCLEX:	mov	ax, 0DBE2h	;@0C2B7
	jmp	short ENC_FPU_NO_OPERANDS	;@0C2BA

; INS_FDECSTP: the FDECSTP instruction.
INS_FDECSTP:	mov	ax, 0D9F6h	;@0C2BC
	jmp	short ENC_FPU_NO_OPERANDS	;@0C2BF

; INS_FDISI: the FDISI instruction.
INS_FDISI:	mov	ax, 0DBE1h	;@0C2C1
	jmp	short ENC_FPU_NO_OPERANDS	;@0C2C4

; INS_FENI: the FENI instruction.
INS_FENI:	mov	ax, 0DBE0h	;@0C2C6
	jmp	short ENC_FPU_NO_OPERANDS	;@0C2C9

; INS_FINCSTP: the FINCSTP instruction.
INS_FINCSTP:	mov	ax, 0D9F7h	;@0C2CB
	jmp	short ENC_FPU_NO_OPERANDS	;@0C2CE

; INS_FINIT: the FINIT instruction.
INS_FINIT:	mov	ax, 0DBE3h	;@0C2D0
	jmp	short ENC_FPU_NO_OPERANDS	;@0C2D3

; INS_FLD1: the FLD1 instruction.
INS_FLD1:	mov	ax, 0D9E8h	;@0C2D5
	jmp	short ENC_FPU_NO_OPERANDS	;@0C2D8

; INS_FLDL2E: the FLDL2E instruction.
INS_FLDL2E:	mov	ax, 0D9EAh	;@0C2DA
	jmp	short ENC_FPU_NO_OPERANDS	;@0C2DD

; INS_FLDL2T: the FLDL2T instruction.
INS_FLDL2T:	mov	ax, 0D9E9h	;@0C2DF
	jmp	short ENC_FPU_NO_OPERANDS	;@0C2E2

; INS_FLDLG2: the FLDLG2 instruction.
INS_FLDLG2:	mov	ax, 0D9ECh	;@0C2E4
	jmp	short ENC_FPU_NO_OPERANDS	;@0C2E7

; INS_FLDLN2: the FLDLN2 instruction.
INS_FLDLN2:	mov	ax, 0D9EDh	;@0C2E9
	jmp	short ENC_FPU_NO_OPERANDS	;@0C2EC

; INS_FLDPI: the FLDPI instruction.
INS_FLDPI:	mov	ax, 0D9EBh	;@0C2EE
	jmp	short ENC_FPU_NO_OPERANDS	;@0C2F1

; INS_FLDZ: the FLDZ instruction.
INS_FLDZ:	mov	ax, 0D9EEh	;@0C2F3
	jmp	short ENC_FPU_NO_OPERANDS	;@0C2F6

; INS_FNOP: the FNOP instruction.
INS_FNOP:	mov	ax, 0D9D0h	;@0C2F8
	jmp	short ENC_FPU_NO_OPERANDS	;@0C2FB

; INS_FPATAN: the FPATAN instruction.
INS_FPATAN:	mov	ax, 0D9F3h	;@0C2FD
	jmp	short ENC_FPU_NO_OPERANDS	;@0C300

; INS_FPREM: the FPREM instruction.
INS_FPREM:	mov	ax, 0D9F8h	;@0C302
	jmp	short ENC_FPU_NO_OPERANDS	;@0C305

; INS_FPTAN: the FPTAN instruction.
INS_FPTAN:	mov	ax, 0D9F2h	;@0C307
	jmp	short ENC_FPU_NO_OPERANDS	;@0C30A

; INS_FRNDINT: the FRNDINT instruction.
INS_FRNDINT:	mov	ax, 0D9FCh	;@0C30C
	jmp	short ENC_FPU_NO_OPERANDS	;@0C30F

; INS_FSCALE: the FSCALE instruction.
INS_FSCALE:	mov	ax, 0D9FDh	;@0C311
	jmp	short ENC_FPU_NO_OPERANDS	;@0C314

; INS_FSQRT: the FSQRT instruction.
INS_FSQRT:	mov	ax, 0D9FAh	;@0C316
	jmp	short ENC_FPU_NO_OPERANDS	;@0C319

; INS_FTST: the FTST instruction.
INS_FTST:	mov	ax, 0D9E4h	;@0C31B
	jmp	short ENC_FPU_NO_OPERANDS	;@0C31E

; INS_FXAM: the FXAM instruction.
INS_FXAM:	mov	ax, 0D9E5h	;@0C320
	jmp	short ENC_FPU_NO_OPERANDS	;@0C323

; INS_FXTRACT: the FXTRACT instruction.
INS_FXTRACT:	mov	ax, 0D9F4h	;@0C325
	jmp	short ENC_FPU_NO_OPERANDS	;@0C328

; INS_FYL2X: the FYL2X instruction.
INS_FYL2X:	mov	ax, 0D9F1h	;@0C32A
	jmp	short ENC_FPU_NO_OPERANDS	;@0C32D

; INS_FYL2XP1: the FYL2XP1 instruction.
INS_FYL2XP1:	mov	ax, 0D9F9h	;@0C32F

; ENC_FPU_NO_OPERANDS: the encoder of the coprocessor instructions without operands: F2XM1,
; FABS, FCHS, FCLEX, FDECSTP, FDISI, FENI, FINCSTP, FINIT, FLD1, FLDL2E, FLDL2T, FLDLG2,
; FLDLN2, FLDPI, FLDZ, FNOP, FPATAN, FPREM, FPTAN, FRNDINT, FSCALE, FSQRT, FTST, FXAM,
; FXTRACT, FYL2X and FYL2XP1.
ENC_FPU_NO_OPERANDS:	mov	word ptr ds:[ENCODER_CODE], ax	;@0C332
	call	EMIT_PENDING_PROLOG	;@0C335
	jne	INS_FSETPM_SKIP	;@0C338
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C33A

; ENC_FPU_NO_OPERANDS_TAIL: the common end of the coprocessor instructions without operands
; (ENC_FPU_NO_OPERANDS, ENC_387_NO_OPERANDS, INS_FSETPM), entered with the zero flag of the
; caller's MODE_FLAGS test of its coprocessor bit (100h 8087, 800h 387, 400h 287): zero goes to
; ERROR_PROCESSOR; else FPU_NO_OPERANDS_BODY emits the opcode bytes in ENCODER_CODE (CX).
; (formerly ENC_FSETPM).
ENC_FPU_NO_OPERANDS_TAIL:	je	INS_FSETPM_TO_ERROR_PROCESSOR	;@0C340
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C342
	call	FPU_NO_OPERANDS_BODY	;@0C346
	jmp	END_OF_STATEMENT	;@0C349

; INS_FPREM1: the FPREM1 instruction.
INS_FPREM1:	mov	ax, 0D9F5h	;@0C34C
	jmp	short ENC_387_NO_OPERANDS	;@0C34F

; INS_FCOS: the FCOS instruction.
INS_FCOS:	mov	ax, 0D9FFh	;@0C351
	jmp	short ENC_387_NO_OPERANDS	;@0C354

; INS_FSIN: the FSIN instruction.
INS_FSIN:	mov	ax, 0D9FEh	;@0C356
	jmp	short ENC_387_NO_OPERANDS	;@0C359

; INS_FSINCOS: the FSINCOS instruction.
INS_FSINCOS:	mov	ax, 0D9FBh	;@0C35B
	jmp	short ENC_387_NO_OPERANDS	;@0C35E

; INS_FUCOMPP: the FUCOMPP instruction.
INS_FUCOMPP:	mov	ax, 0DAE9h	;@0C360

; ENC_387_NO_OPERANDS: the encoder of the 387 instructions without operands: FCOS, FPREM1,
; FSIN, FSINCOS and FUCOMPP.
ENC_387_NO_OPERANDS:	mov	word ptr ds:[ENCODER_CODE], ax	;@0C363
	call	EMIT_PENDING_PROLOG	;@0C366
	jne	INS_FSETPM_SKIP	;@0C369
	test	word ptr ds:[MODE_FLAGS], 800h	;@0C36B
	jmp	ENC_FPU_NO_OPERANDS_TAIL	;@0C371

; INS_FSETPM: the FSETPM instruction.
INS_FSETPM:	mov	word ptr ds:[ENCODER_CODE], 0DBE4h	;@0C373
	call	EMIT_PENDING_PROLOG	;@0C379
	jne	INS_FSETPM_SKIP	;@0C37C
	test	word ptr ds:[MODE_FLAGS], 400h	;@0C37E
	jmp	ENC_FPU_NO_OPERANDS_TAIL	;@0C384

; INS_FSETPM_SKIP: skip the rest of the line: a jump island placed after INS_FSETPM.
INS_FSETPM_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C386

; INS_FSETPM_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after INS_FSETPM.
INS_FSETPM_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0C389

; INS_FNCLEX: the FNCLEX instruction.
INS_FNCLEX:	mov	ax, 0DBE2h	;@0C38C
	jmp	short ENC_FPU_NO_WAIT	;@0C38F

; INS_FNDISI: the FNDISI instruction.
INS_FNDISI:	mov	ax, 0DBE1h	;@0C391
	jmp	short ENC_FPU_NO_WAIT	;@0C394

; INS_FNENI: the FNENI instruction.
INS_FNENI:	mov	ax, 0DBE0h	;@0C396
	jmp	short ENC_FPU_NO_WAIT	;@0C399

; INS_FNINIT: the FNINIT instruction.
INS_FNINIT:	mov	ax, 0DBE3h	;@0C39B

; ENC_FPU_NO_WAIT: the encoder of the no-wait coprocessor instructions: FNCLEX, FNDISI, FNENI
; and FNINIT.
ENC_FPU_NO_WAIT:	mov	word ptr ds:[ENCODER_CODE], ax	;@0C39E
	call	EMIT_PENDING_PROLOG	;@0C3A1
	jne	INS_FSETPM_SKIP	;@0C3A4
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C3A6
	je	INS_FSETPM_TO_ERROR_PROCESSOR	;@0C3AC
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C3AE
	call	EMIT_CH_CL	;@0C3B2
	jmp	END_OF_STATEMENT	;@0C3B5

; INS_FADDP: the FADDP instruction.
INS_FADDP:	mov	al, 0	;@0C3B8
	jmp	short ENC_FPU_POP	;@0C3BA

; INS_FDIVP: the FDIVP instruction.
INS_FDIVP:	mov	al, 38h	;@0C3BC
	jmp	short ENC_FPU_POP	;@0C3BE

; INS_FDIVRP: the FDIVRP instruction.
INS_FDIVRP:	mov	al, 30h	;@0C3C0
	jmp	short ENC_FPU_POP	;@0C3C2

; INS_FMULP: the FMULP instruction.
INS_FMULP:	mov	al, 8	;@0C3C4
	jmp	short ENC_FPU_POP	;@0C3C6

; INS_FSUBP: the FSUBP instruction.
INS_FSUBP:	mov	al, 28h	;@0C3C8
	jmp	short ENC_FPU_POP	;@0C3CA

; INS_FSUBRP: the FSUBRP instruction.
INS_FSUBRP:	mov	al, 20h	;@0C3CC
	jmp	short ENC_FPU_POP	;@0C3CE

; INS_FCOMPP: the FCOMPP instruction.
INS_FCOMPP:	mov	al, 18h	;@0C3D0

; ENC_FPU_POP: the encoder of the coprocessor arithmetic with pop: FADDP, FCOMPP, FDIVP,
; FDIVRP, FMULP, FSUBP and FSUBRP.
ENC_FPU_POP:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C3D2
	call	EMIT_PENDING_PROLOG	;@0C3D5
	jne	INS_FSETPM_SKIP	;@0C3D8
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C3DA
	je	INS_FSETPM_TO_ERROR_PROCESSOR	;@0C3E0
	call	PARSE_ST	;@0C3E2
	jne	@@3	;@0C3E5
	call	NEXT_TOKEN	;@0C3E7
	jne	@@2	;@0C3EA
	cmp	ax, word ptr ds:[KW_COMMA]	;@0C3EC
	jne	@@2	;@0C3F0
	add	si, 2	;@0C3F2
	push	es	;@0C3F5
	push	bp	;@0C3F6
	call	PARSE_ST	;@0C3F7
	pop	di	;@0C3FA
	pop	ax	;@0C3FB
@@1:	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C3FC
	mov	ch, 0DEh	;@0C400
	call	ENC_FPU_POP_BODY	;@0C402
	jmp	END_OF_STATEMENT	;@0C405
@@2:	push	es	;@0C408
	push	bp	;@0C409
	call	NEW_OPERAND	;@0C40A
	pop	di	;@0C40D
	pop	ax	;@0C40E
	jmp	@@1	;@0C40F
@@3:	mov	ch, 0DEh	;@0C411
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C413
	or	cl, 0C1h	;@0C417
	call	FPU_NO_OPERANDS_BODY	;@0C41A
	jmp	END_OF_STATEMENT	;@0C41D

; INS_FUCOM: the FUCOM instruction.
INS_FUCOM:	mov	ax, 0DD20h	;@0C420
	jmp	short ENC_FPU_UNORDERED	;@0C423

; INS_FUCOMP: the FUCOMP instruction.
INS_FUCOMP:	mov	ax, 0DD28h	;@0C425

; ENC_FPU_UNORDERED: the encoder of the unordered compares: FUCOM and FUCOMP.
ENC_FPU_UNORDERED:	mov	word ptr ds:[ENCODER_CODE], ax	;@0C428
	call	EMIT_PENDING_PROLOG	;@0C42B
	jne	ENC_FPU_UNORDERED_BODY_SKIP	;@0C42E
	test	word ptr ds:[MODE_FLAGS], 800h	;@0C430
	jmp	short ENC_FPU_UNORDERED_BODY	;@0C436

; INS_FFREE: the FFREE instruction.
INS_FFREE:	mov	ax, 0DD00h	;@0C438
	jmp	short ENC_FPU_STACK_REGISTER	;@0C43B

; INS_FXCH: the FXCH instruction.
INS_FXCH:	mov	ax, 0D908h	;@0C43D

; ENC_FPU_STACK_REGISTER: the encoder of the coprocessor instructions on a stack register:
; FFREE and FXCH.
ENC_FPU_STACK_REGISTER:	mov	word ptr ds:[ENCODER_CODE], ax	;@0C440
	call	EMIT_PENDING_PROLOG	;@0C443
	jne	ENC_FPU_UNORDERED_BODY_SKIP	;@0C446
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C448

; ENC_FPU_UNORDERED_BODY: the common tail of ENC_FPU_UNORDERED (FUCOM, FUCOMP) and
; ENC_FPU_STACK_REGISTER (FFREE, FXCH), entered with the zero flag of the caller's MODE_FLAGS test
; (zero: ERROR_PROCESSOR): an ST(i) operand goes to FPU_ONE_OPERAND with CX = ENCODER_CODE; with
; no stack operand, ST(1) is meant: ENCODER_CODE with CL or 0C1h to FPU_NO_OPERANDS_BODY.
ENC_FPU_UNORDERED_BODY:	je	ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR	;@0C44E
	call	PARSE_ST	;@0C450
	je	@@1	;@0C453
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C455
	or	cl, 0C1h	;@0C459
	call	FPU_NO_OPERANDS_BODY	;@0C45C
	jmp	END_OF_STATEMENT	;@0C45F
@@1:	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C462
	call	FPU_ONE_OPERAND	;@0C466
	jmp	END_OF_STATEMENT	;@0C469
; ENC_FPU_UNORDERED_BODY_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump
; island for the coprocessor instructions.
ENC_FPU_UNORDERED_BODY_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C46C
; ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR: "Illegal instruction for currently selected processor(s)"
; (ERROR_PROCESSOR): a jump island for the coprocessor instructions.
ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0C46F

; INS_FIADD: the FIADD instruction.
INS_FIADD:	mov	ax, 0DA00h	;@0C472
	jmp	short ENC_FPU_INTEGER	;@0C475

; INS_FICOM: the FICOM instruction.
INS_FICOM:	mov	ax, 0DA10h	;@0C477
	jmp	short ENC_FPU_INTEGER	;@0C47A

; INS_FICOMP: the FICOMP instruction.
INS_FICOMP:	mov	ax, 0DA18h	;@0C47C
	jmp	short ENC_FPU_INTEGER	;@0C47F

; INS_FIDIV: the FIDIV instruction.
INS_FIDIV:	mov	ax, 0DA30h	;@0C481
	jmp	short ENC_FPU_INTEGER	;@0C484

; INS_FIDIVR: the FIDIVR instruction.
INS_FIDIVR:	mov	ax, 0DA38h	;@0C486
	jmp	short ENC_FPU_INTEGER	;@0C489

; INS_FIMUL: the FIMUL instruction.
INS_FIMUL:	mov	ax, 0DA08h	;@0C48B
	jmp	short ENC_FPU_INTEGER	;@0C48E

; INS_FIST: the FIST instruction.
INS_FIST:	mov	ax, 0DB10h	;@0C490
	jmp	short ENC_FPU_INTEGER	;@0C493

; INS_FISUB: the FISUB instruction.
INS_FISUB:	mov	ax, 0DA20h	;@0C495
	jmp	short ENC_FPU_INTEGER	;@0C498

; INS_FISUBR: the FISUBR instruction.
INS_FISUBR:	mov	ax, 0DA28h	;@0C49A

; ENC_FPU_INTEGER: the encoder of the coprocessor integer arithmetic: FIADD, FICOM, FICOMP,
; FIDIV, FIDIVR, FIMUL, FIST, FISUB and FISUBR.
ENC_FPU_INTEGER:	mov	word ptr ds:[ENCODER_CODE], ax	;@0C49D
	call	EMIT_PENDING_PROLOG	;@0C4A0
	jne	ENC_FPU_UNORDERED_BODY_SKIP	;@0C4A3
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C4A5
	je	ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR	;@0C4AB

; FPU_INTEGER_STATEMENT: the rest of ENC_FPU_INTEGER past its coprocessor check (nothing else
; refers to this label): needs an operand, then FPU_INTEGER_OPERAND with CX = ENCODER_CODE (CH =
; the escape byte DAh/DBh, CL = the reg field), then END_OF_STATEMENT.
FPU_INTEGER_STATEMENT:	call	NEED_OPERAND	;@0C4AD
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C4B0
	call	FPU_INTEGER_OPERAND	;@0C4B4
	jmp	END_OF_STATEMENT	;@0C4B7

; INS_FADD: the FADD instruction.
INS_FADD:	mov	ax, 0	;@0C4BA
	jmp	short ENC_FPU_ARITHMETIC	;@0C4BD

; INS_FMUL: the FMUL instruction.
INS_FMUL:	mov	ax, 808h	;@0C4BF
	jmp	short ENC_FPU_ARITHMETIC	;@0C4C2

; INS_FDIV: the FDIV instruction.
INS_FDIV:	mov	ax, 3038h	;@0C4C4
	jmp	short ENC_FPU_ARITHMETIC	;@0C4C7

; INS_FDIVR: the FDIVR instruction.
INS_FDIVR:	mov	ax, 3830h	;@0C4C9
	jmp	short ENC_FPU_ARITHMETIC	;@0C4CC

; INS_FSUB: the FSUB instruction.
INS_FSUB:	mov	ax, 2028h	;@0C4CE
	jmp	short ENC_FPU_ARITHMETIC	;@0C4D1

; INS_FSUBR: the FSUBR instruction.
INS_FSUBR:	mov	ax, 2820h	;@0C4D3
	jmp	short ENC_FPU_ARITHMETIC	;@0C4D6

; ENC_FPU_ARITHMETIC: the encoder of the coprocessor arithmetic FADD, FDIV, FDIVR, FMUL, FSUB and
; FSUBR, AX from the keyword (AH = the reg field of the memory form and of the D8h register form,
; AL = that of the DCh register form and of the DEh pop form): a memory operand goes to
; FPU_REAL_OPERAND (CH = D8h, CL = AH); no operand means the pop form on ST(1) (DEh, AL or 0C1h,
; FPU_NO_OPERANDS_BODY); two stack registers go to FPU_TWO_OPERANDS with CX = ENCODER_CODE, DH =
; AH, CH = D8h (D8h with AH when the first is ST, DCh with AL when the second is ST), with "Too
; few operands to" if the comma is missing and "Need stack argument" if the second operand is not
; a stack register. (formerly FPU_STACK_FORM).
ENC_FPU_ARITHMETIC:	mov	word ptr ds:[ENCODER_CODE], ax	;@0C4D8
	call	EMIT_PENDING_PROLOG	;@0C4DB
	jne	ENC_FPU_UNORDERED_BODY_SKIP	;@0C4DE
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C4E0
	je	ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR	;@0C4E6
	call	PARSE_ST	;@0C4E8
	je	@@1	;@0C4EB
	call	PARSE_OPERAND	;@0C4ED
	jne	@@4	;@0C4F0
	mov	ch, 0D8h	;@0C4F2
	mov	cl, byte ptr ds:[ENCODER_CODE+1]	;@0C4F4
	call	FPU_REAL_OPERAND	;@0C4F8
	jmp	END_OF_STATEMENT	;@0C4FB
@@1:	call	NEXT_TOKEN	;@0C4FE
	jne	@@3	;@0C501
	cmp	ax, word ptr ds:[KW_COMMA]	;@0C503
	jne	@@3	;@0C507
	add	si, 2	;@0C509
	push	es	;@0C50C
	push	bp	;@0C50D
	call	PARSE_ST	;@0C50E
	pop	di	;@0C511
	pop	ax	;@0C512
	je	@@2	;@0C513
	mov	cx, 12h	;@0C515
	push	ax	;@0C518
	push	di	;@0C519
	call	ERROR_REPORT	;@0C51A
	call	NEW_OPERAND	;@0C51D
	pop	di	;@0C520
	pop	ax	;@0C521
@@2:	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C522
	mov	dh, ch	;@0C526
	mov	ch, 0D8h	;@0C528
	call	FPU_TWO_OPERANDS	;@0C52A
	jmp	END_OF_STATEMENT	;@0C52D
@@3:	mov	cx, 0Dh	;@0C530
	call	ERROR_REPORT	;@0C533
	push	es	;@0C536
	push	bp	;@0C537
	call	NEW_OPERAND	;@0C538
	pop	di	;@0C53B
	pop	ax	;@0C53C
	jmp	@@2	;@0C53D
@@4:	mov	ch, 0DEh	;@0C53F
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C541
	or	cl, 0C1h	;@0C545
	call	FPU_NO_OPERANDS_BODY	;@0C548
	jmp	END_OF_STATEMENT	;@0C54B

; INS_FST: the FST instruction.
INS_FST:	mov	ax, 0D910h	;@0C54E
	jmp	short ENC_FPU_COMPARE_STORE	;@0C551

; INS_FCOM: the FCOM instruction.
INS_FCOM:	mov	ax, 0D810h	;@0C553
	jmp	short ENC_FPU_COMPARE_STORE	;@0C556

; INS_FCOMP: the FCOMP instruction.
INS_FCOMP:	mov	ax, 0D818h	;@0C558

; ENC_FPU_COMPARE_STORE: the encoder of the coprocessor compare and store: FCOM, FCOMP and FST (AX
; the opcode word, kept in ENCODER_CODE). Without a coprocessor (MODE_FLAGS 100h clear) "Illegal
; instruction for currently selected processor(s)". A stack register operand goes to
; FPU_ONE_OPERAND, a memory operand to FPU_REAL_OPERAND, no operand means ST(1) (CL or 0C1h,
; FPU_NO_OPERANDS_BODY); in the register forms FST's D9h becomes DDh.
ENC_FPU_COMPARE_STORE:	mov	word ptr ds:[ENCODER_CODE], ax	;@0C55B
	call	EMIT_PENDING_PROLOG	;@0C55E
	jne	ENC_FPU_COMPARE_STORE_SKIP	;@0C561
	test	word ptr ds:[MODE_FLAGS], 100h	;@0C563
	je	ENC_FPU_COMPARE_STORE_TO_ERROR_PROCESSOR	;@0C569
	call	PARSE_ST	;@0C56B
	je	@@1	;@0C56E
	call	PARSE_OPERAND	;@0C570
	jne	@@3	;@0C573
	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C575
	call	FPU_REAL_OPERAND	;@0C579
	jmp	END_OF_STATEMENT	;@0C57C
@@1:	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C57F
	test	ch, 1	;@0C583
	je	@@2	;@0C586
	or	ch, 4	;@0C588
@@2:	call	FPU_ONE_OPERAND	;@0C58B
	jmp	END_OF_STATEMENT	;@0C58E
@@3:	mov	cx, word ptr ds:[ENCODER_CODE]	;@0C591
	test	ch, 1	;@0C595
	je	@@4	;@0C598
	or	ch, 4	;@0C59A
@@4:	or	cl, 0C1h	;@0C59D
	call	FPU_NO_OPERANDS_BODY	;@0C5A0
	jmp	END_OF_STATEMENT	;@0C5A3

; ENC_FPU_COMPARE_STORE_SKIP: skip the rest of the line: a jump island placed after ENC_FPU_COMPARE_STORE.
ENC_FPU_COMPARE_STORE_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C5A6

; ENC_FPU_COMPARE_STORE_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after ENC_FPU_COMPARE_STORE.
ENC_FPU_COMPARE_STORE_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR	;@0C5A9

; INS_XCHG: the XCHG instruction.
INS_XCHG:	call	EMIT_PENDING_PROLOG	;@0C5AC
	jne	ENC_FPU_COMPARE_STORE_SKIP	;@0C5AF
	call	PARSE_TWO_OPERANDS	;@0C5B1
	call	ENC_XCHG	;@0C5B4
	jmp	END_OF_STATEMENT	;@0C5B7

; INS_TEST: the TEST instruction.
INS_TEST:	call	EMIT_PENDING_PROLOG	;@0C5BA
	jne	ENC_FPU_COMPARE_STORE_SKIP	;@0C5BD
	call	PARSE_TWO_OPERANDS	;@0C5BF
	call	ENC_TEST	;@0C5C2
	jmp	END_OF_STATEMENT	;@0C5C5

; INS_ADD: the ADD instruction.
INS_ADD:	xor	al, al	;@0C5C8
	jmp	short ENC_ARITHMETIC	;@0C5CA

; INS_OR: the OR instruction.
INS_OR:	mov	al, 8	;@0C5CC
	jmp	short ENC_ARITHMETIC	;@0C5CE

; INS_ADC: the ADC instruction.
INS_ADC:	mov	al, 10h	;@0C5D0
	jmp	short ENC_ARITHMETIC	;@0C5D2

; INS_SBB: the SBB instruction.
INS_SBB:	mov	al, 18h	;@0C5D4
	jmp	short ENC_ARITHMETIC	;@0C5D6

; INS_AND: the AND instruction.
INS_AND:	mov	al, 20h	;@0C5D8
	jmp	short ENC_ARITHMETIC	;@0C5DA

; INS_SUB: the SUB instruction.
INS_SUB:	mov	al, 28h	;@0C5DC
	jmp	short ENC_ARITHMETIC	;@0C5DE

; INS_XOR: the XOR instruction.
INS_XOR:	mov	al, 30h	;@0C5E0
	jmp	short ENC_ARITHMETIC	;@0C5E2

; INS_CMP: the CMP instruction.
INS_CMP:	mov	al, 38h	;@0C5E4
; ENC_ARITHMETIC: a two-operand arithmetic instruction, its opcode base in AL (ADD ... CMP): register
; and r/m operands encoded by ENC_ARITHMETIC_BODY.
ENC_ARITHMETIC:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C5E6
	call	EMIT_PENDING_PROLOG	;@0C5E9
	jne	ENC_FPU_COMPARE_STORE_SKIP	;@0C5EC
	call	PARSE_TWO_OPERANDS	;@0C5EE
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C5F1
	call	ENC_ARITHMETIC_BODY	;@0C5F5
	jmp	END_OF_STATEMENT	;@0C5F8

; INS_INT: the INT instruction.
INS_INT:	call	EMIT_PENDING_PROLOG	;@0C5FB
	jne	ENC_FPU_COMPARE_STORE_SKIP	;@0C5FE
	call	NEED_OPERAND	;@0C600
	call	ENC_INT	;@0C603
	jmp	END_OF_STATEMENT	;@0C606

; INS_ESC: the ESC instruction.
INS_ESC:	call	EMIT_PENDING_PROLOG	;@0C609
	jne	INS_POP_SKIP	;@0C60C
	call	PARSE_TWO_OPERANDS	;@0C60E
	call	ENC_ESC	;@0C611
	jmp	END_OF_STATEMENT	;@0C614

; INS_INC: the INC instruction.
INS_INC:	xor	al, al	;@0C617
	jmp	short ENC_INC_DEC	;@0C619

; INS_DEC: the DEC instruction.
INS_DEC:	mov	al, 8	;@0C61B
; ENC_INC_DEC: INC or DEC, the reg field in AL: one operand encoded by ENC_INC_DEC_BODY.
ENC_INC_DEC:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C61D
	call	EMIT_PENDING_PROLOG	;@0C620
	jne	INS_POP_SKIP	;@0C623
	call	NEED_OPERAND	;@0C625
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C628
	call	ENC_INC_DEC_BODY	;@0C62C
	jmp	END_OF_STATEMENT	;@0C62F

; INS_PUSH: the PUSH instruction.
INS_PUSH:	call	EMIT_PENDING_PROLOG	;@0C632
	jne	INS_POP_SKIP	;@0C635
	call	NEED_OPERAND	;@0C637
@@1:	call	ENC_PUSH	;@0C63A
	call	PARSE_OPERAND	;@0C63D
	je	@@1	;@0C640
	jmp	END_OF_STATEMENT	;@0C642

; INS_POP: the POP instruction.
INS_POP:	call	EMIT_PENDING_PROLOG	;@0C645
	jne	INS_POP_SKIP	;@0C648
	call	NEED_OPERAND	;@0C64A
@@1:	call	ENC_POP	;@0C64D
	call	PARSE_OPERAND	;@0C650
	je	@@1	;@0C653
	jmp	END_OF_STATEMENT	;@0C655
; INS_POP_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump island for the
; instructions near it.
INS_POP_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C658

; INS_AAD: the AAD instruction.
INS_AAD:	mov	al, 0D5h	;@0C65B
	jmp	short ENC_ASCII_ADJUST	;@0C65D

; INS_AAM: the AAM instruction.
INS_AAM:	mov	al, 0D4h	;@0C65F

; ENC_ASCII_ADJUST: the encoder of the ASCII adjusts with a base: AAD and AAM.
ENC_ASCII_ADJUST:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C661
	call	EMIT_PENDING_PROLOG	;@0C664
	jne	INS_POP_SKIP	;@0C667
	call	PARSE_OPERAND	;@0C669
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C66C
	jne	@@1	;@0C670
	call	ENC_ASCII_ADJUST_BODY	;@0C672
	jmp	END_OF_STATEMENT	;@0C675
@@1:	mov	ch, 0Ah	;@0C678
	call	EMIT_OPCODES_CL_CH	;@0C67A
	jmp	END_OF_STATEMENT	;@0C67D

; INS_IN: the IN instruction.
INS_IN:	call	EMIT_PENDING_PROLOG	;@0C680
	jne	INS_POP_SKIP	;@0C683
	call	PARSE_TWO_OPERANDS	;@0C685
	mov	cl, 0E4h	;@0C688
	call	ENC_IN_OUT	;@0C68A
	jmp	END_OF_STATEMENT	;@0C68D

; INS_OUT: the OUT instruction.
INS_OUT:	call	EMIT_PENDING_PROLOG	;@0C690
	jne	INS_POP_SKIP	;@0C693
	call	PARSE_TWO_OPERANDS	;@0C695
	push	es	;@0C698
	push	bp	;@0C699
	mov	es, ax	;@0C69A
	mov	bp, di	;@0C69C
	pop	di	;@0C69E
	pop	ax	;@0C69F
	mov	cl, 0E6h	;@0C6A0
	call	ENC_IN_OUT	;@0C6A2
	jmp	END_OF_STATEMENT	;@0C6A5

; INS_LEA: the LEA instruction.
INS_LEA:	call	EMIT_PENDING_PROLOG	;@0C6A8
	jne	INS_IMUL_SKIP	;@0C6AB
	call	PARSE_TWO_OPERANDS	;@0C6AD
	call	ENC_LEA	;@0C6B0
	jmp	END_OF_STATEMENT	;@0C6B3

; INS_LDS: the LDS instruction.
INS_LDS:	mov	al, 0C5h	;@0C6B6
	jmp	short ENC_LOAD_FAR	;@0C6B8

; INS_LES: the LES instruction.
INS_LES:	mov	al, 0C4h	;@0C6BA
; ENC_LOAD_FAR: LDS or LES, its opcode in AL: register and memory operands encoded by
; ENC_LOAD_FAR_BODY.
ENC_LOAD_FAR:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C6BC
	call	EMIT_PENDING_PROLOG	;@0C6BF
	jne	INS_IMUL_SKIP	;@0C6C2
	call	PARSE_TWO_OPERANDS	;@0C6C4
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C6C7
	call	ENC_LOAD_FAR_BODY	;@0C6CB
	jmp	END_OF_STATEMENT	;@0C6CE

; INS_IMUL: the IMUL instruction.
INS_IMUL:	call	EMIT_PENDING_PROLOG	;@0C6D1
	jne	INS_IMUL_SKIP	;@0C6D4
	call	NEED_OPERAND	;@0C6D6
	test	word ptr ds:[MODE_FLAGS], 2	;@0C6D9
	je	@@2	;@0C6DF
	call	NEXT_TOKEN	;@0C6E1
	jne	@@2	;@0C6E4
	cmp	ax, word ptr ds:[KW_COMMA]	;@0C6E6
	jne	@@2	;@0C6EA
	add	si, 2	;@0C6EC
	push	es	;@0C6EF
	push	bp	;@0C6F0
	call	NEED_OPERAND	;@0C6F1
	call	NEXT_TOKEN	;@0C6F4
	pop	bx	;@0C6F7
	pop	dx	;@0C6F8
	jne	@@1	;@0C6F9
	cmp	ax, word ptr ds:[KW_COMMA]	;@0C6FB
	jne	@@1	;@0C6FF
	add	si, 2	;@0C701
	push	dx	;@0C704
	push	bx	;@0C705
	push	es	;@0C706
	push	bp	;@0C707
	call	NEED_OPERAND	;@0C708
	pop	di	;@0C70B
	pop	ax	;@0C70C
	pop	bx	;@0C70D
	pop	dx	;@0C70E
	call	INS_IMUL_3_OPERANDS	;@0C70F
	jmp	END_OF_STATEMENT	;@0C712
@@1:	mov	ax, dx	;@0C715
	mov	di, bx	;@0C717
	call	INS_IMUL_2_OPERANDS	;@0C719
	jmp	END_OF_STATEMENT	;@0C71C
@@2:	mov	cl, 28h	;@0C71F
	call	ENC_ONE_OPERAND_BODY	;@0C721
	jmp	END_OF_STATEMENT	;@0C724
; INS_IMUL_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump island for the
; instructions near it.
INS_IMUL_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C727

; INS_DIV: the DIV instruction.
INS_DIV:	mov	al, 30h	;@0C72A
	jmp	short ENC_ONE_OPERAND	;@0C72C

; INS_MUL: the MUL instruction.
INS_MUL:	mov	al, 20h	;@0C72E
	jmp	short ENC_ONE_OPERAND	;@0C730

; INS_IDIV: the IDIV instruction.
INS_IDIV:	mov	al, 38h	;@0C732
	jmp	short ENC_ONE_OPERAND	;@0C734

; INS_NEG: the NEG instruction.
INS_NEG:	mov	al, 18h	;@0C736
	jmp	short ENC_ONE_OPERAND	;@0C738

; INS_NOT: the NOT instruction.
INS_NOT:	mov	al, 10h	;@0C73A

; ENC_ONE_OPERAND: the encoder of the one-operand arithmetic: DIV, IDIV, MUL, NEG and NOT.
ENC_ONE_OPERAND:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C73C
	call	EMIT_PENDING_PROLOG	;@0C73F
	jne	INS_IMUL_SKIP	;@0C742
	call	NEED_OPERAND	;@0C744
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C747
	call	ENC_ONE_OPERAND_BODY	;@0C74B
	jmp	END_OF_STATEMENT	;@0C74E

; INS_ROL: the ROL instruction.
INS_ROL:	mov	al, 0	;@0C751
	jmp	short ENC_SHIFT_ROTATE	;@0C753

; INS_ROR: the ROR instruction.
INS_ROR:	mov	al, 8	;@0C755
	jmp	short ENC_SHIFT_ROTATE	;@0C757

; INS_SAL: the SAL and SHL instructions.
INS_SAL:	mov	al, 20h	;@0C759
	jmp	short ENC_SHIFT_ROTATE	;@0C75B

; INS_SAR: the SAR instruction.
INS_SAR:	mov	al, 38h	;@0C75D
	jmp	short ENC_SHIFT_ROTATE	;@0C75F

; INS_SHR: the SHR instruction.
INS_SHR:	mov	al, 28h	;@0C761
	jmp	short ENC_SHIFT_ROTATE	;@0C763

; INS_RCL: the RCL instruction.
INS_RCL:	mov	al, 10h	;@0C765
	jmp	short ENC_SHIFT_ROTATE	;@0C767

; INS_RCR: the RCR instruction.
INS_RCR:	mov	al, 18h	;@0C769

; ENC_SHIFT_ROTATE: the encoder of the shifts and rotates: RCL, RCR, ROL, ROR, SAL, SAR and
; SHR.
ENC_SHIFT_ROTATE:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C76B
	call	EMIT_PENDING_PROLOG	;@0C76E
	jne	INS_IMUL_SKIP	;@0C771
	call	PARSE_TWO_OPERANDS	;@0C773
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C776
	call	ENC_SHIFT_ROTATE_BODY	;@0C77A
	jmp	END_OF_STATEMENT	;@0C77D

; INS_STOS: the STOS instruction.
INS_STOS:	mov	cl, 0AAh	;@0C780
	jmp	short ENC_STRING_STORE_SCAN	;@0C782

; INS_SCAS: the SCAS instruction.
INS_SCAS:	mov	cl, 0AEh	;@0C784

; ENC_STRING_STORE_SCAN: the encoder of the string stores and scans with an operand: SCAS and
; STOS.
ENC_STRING_STORE_SCAN:	call	DEFAULT_SEG_ES	;@0C786
	call	ENC_STRING_LOAD	;@0C789
	jmp	DEFAULT_SEG_DS	;@0C78C

; INS_LODS: the LODS instruction.
INS_LODS:	mov	cl, 0ACh	;@0C78F

; ENC_STRING_LOAD: the encoder of the string instructions with an operand: LODS, and SCAS and STOS
; through ENC_STRING_STORE_SCAN (which makes ES the default segment around it).
ENC_STRING_LOAD:	mov	byte ptr ds:[ENCODER_CODE], cl	;@0C791
	call	EMIT_PENDING_PROLOG	;@0C795
	jne	INS_IMUL_SKIP	;@0C798
	call	NEED_OPERAND	;@0C79A
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C79D
	call	ENC_STRING_LOAD_BODY	;@0C7A1
	jmp	END_OF_STATEMENT	;@0C7A4

; INS_XLAT: the XLAT instruction.
INS_XLAT:	call	EMIT_PENDING_PROLOG	;@0C7A7
	jne	INS_CMPS_SKIP	;@0C7AA
	call	PARSE_OPERAND	;@0C7AC
	je	@@1	;@0C7AF
	mov	cl, 0D7h	;@0C7B1
	call	EMIT_OPCODE_CL	;@0C7B3
	jmp	END_OF_STATEMENT	;@0C7B6
@@1:	call	ENC_XLAT_OPERAND	;@0C7B9
	jmp	END_OF_STATEMENT	;@0C7BC

; INS_MOVS: the MOVS instruction.
INS_MOVS:	call	EMIT_PENDING_PROLOG	;@0C7BF
	jne	INS_CMPS_SKIP	;@0C7C2
	call	DEFAULT_SEG_ES	;@0C7C4
	call	PARSE_OPERAND	;@0C7C7
	call	DEFAULT_SEG_DS	;@0C7CA
	call	PARSE_SECOND_OPERAND	;@0C7CD
	mov	cl, 0A4h	;@0C7D0
	call	ENC_MOVS	;@0C7D2
	jmp	END_OF_STATEMENT	;@0C7D5

; INS_CMPS: the CMPS instruction.
INS_CMPS:	call	EMIT_PENDING_PROLOG	;@0C7D8
	jne	INS_CMPS_SKIP	;@0C7DB
	call	PARSE_OPERAND	;@0C7DD
	call	DEFAULT_SEG_ES	;@0C7E0
	call	PARSE_SECOND_OPERAND	;@0C7E3
	push	ax	;@0C7E6
	push	di	;@0C7E7
	call	DEFAULT_SEG_DS	;@0C7E8
	mov	ax, es	;@0C7EB
	mov	di, bp	;@0C7ED
	pop	bp	;@0C7EF
	pop	es	;@0C7F0
	mov	cl, 0A6h	;@0C7F1
	call	ENC_MOVS	;@0C7F3
	jmp	END_OF_STATEMENT	;@0C7F6
; INS_CMPS_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump island for the
; string instructions.
INS_CMPS_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C7F9

; INS_AAA: the AAA instruction.
INS_AAA:	mov	al, 37h	;@0C7FC
	jmp	short ENC_NO_OPERANDS	;@0C7FE

; INS_AAS: the AAS instruction.
INS_AAS:	mov	al, 3Fh	;@0C800
	jmp	short ENC_NO_OPERANDS	;@0C802

; INS_CLC: the CLC instruction.
INS_CLC:	mov	al, 0F8h	;@0C804
	jmp	short ENC_NO_OPERANDS	;@0C806

; INS_CLD: the CLD instruction.
INS_CLD:	mov	al, 0FCh	;@0C808
	jmp	short ENC_NO_OPERANDS	;@0C80A

; INS_CLI: the CLI instruction.
INS_CLI:	mov	al, 0FAh	;@0C80C
	jmp	short ENC_NO_OPERANDS	;@0C80E

; INS_CMC: the CMC instruction.
INS_CMC:	mov	al, 0F5h	;@0C810
	jmp	short ENC_NO_OPERANDS	;@0C812

; INS_CMPSB: the CMPSB instruction.
INS_CMPSB:	mov	al, 0A6h	;@0C814
	jmp	short ENC_NO_OPERANDS	;@0C816

; INS_DAA: the DAA instruction.
INS_DAA:	mov	al, 27h	;@0C818
	jmp	short ENC_NO_OPERANDS	;@0C81A

; INS_DAS: the DAS instruction.
INS_DAS:	mov	al, 2Fh	;@0C81C
	jmp	short ENC_NO_OPERANDS	;@0C81E

; INS_HLT: the HLT instruction.
INS_HLT:	mov	al, 0F4h	;@0C820
	jmp	short ENC_NO_OPERANDS	;@0C822

; INS_INTO: the INTO instruction.
INS_INTO:	mov	al, 0CEh	;@0C824
	jmp	short ENC_NO_OPERANDS	;@0C826

; INS_LAHF: the LAHF instruction.
INS_LAHF:	mov	al, 9Fh	;@0C828
	jmp	short ENC_NO_OPERANDS	;@0C82A

; INS_LODSB: the LODSB instruction.
INS_LODSB:	mov	al, 0ACh	;@0C82C
	jmp	short ENC_NO_OPERANDS	;@0C82E

; INS_MOVSB: the MOVSB instruction.
INS_MOVSB:	mov	al, 0A4h	;@0C830
	jmp	short ENC_NO_OPERANDS	;@0C832

; INS_SAHF: the SAHF instruction.
INS_SAHF:	mov	al, 9Eh	;@0C834
	jmp	short ENC_NO_OPERANDS	;@0C836

; INS_SCASB: the SCASB instruction.
INS_SCASB:	mov	al, 0AEh	;@0C838
	jmp	short ENC_NO_OPERANDS	;@0C83A

; INS_STC: the STC instruction.
INS_STC:	mov	al, 0F9h	;@0C83C
	jmp	short ENC_NO_OPERANDS	;@0C83E

; INS_STD: the STD instruction.
INS_STD:	mov	al, 0FDh	;@0C840
	jmp	short ENC_NO_OPERANDS	;@0C842

; INS_STI: the STI instruction.
INS_STI:	mov	al, 0FBh	;@0C844
	jmp	short ENC_NO_OPERANDS	;@0C846

; INS_STOSB: the STOSB instruction.
INS_STOSB:	mov	al, 0AAh	;@0C848
	jmp	short ENC_NO_OPERANDS	;@0C84A

; INS_WAIT: the WAIT instruction.
INS_WAIT:	mov	al, 9Bh	;@0C84C
	jmp	short ENC_NO_OPERANDS	;@0C84E

; INS_XLATB: the XLATB instruction.
INS_XLATB:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0C850
	je	@@1	;@0C856
	mov	al, 0D7h	;@0C858
	jmp	short ENC_NO_OPERANDS	;@0C85A
@@1:	jmp	INS_XLAT	;@0C85C

; INS_NOP: the NOP instruction.
INS_NOP:	mov	al, 90h	;@0C85F

; ENC_NO_OPERANDS: the encoder of the instructions without operands: AAA, AAS, CLC, CLD, CLI,
; CMC, CMPSB, DAA, DAS, HLT, INTO, LAHF, LODSB, MOVSB, NOP, SAHF, SCASB, STC, STD, STI, STOSB,
; WAIT and XLATB.
ENC_NO_OPERANDS:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C861
	call	EMIT_PENDING_PROLOG	;@0C864
	jne	INS_CMPS_SKIP	;@0C867
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C869
	call	EMIT_OPCODE_CL	;@0C86D
	jmp	END_OF_STATEMENT	;@0C870

; INS_CBW: the CBW instruction.
INS_CBW:	mov	al, 98h	;@0C873
	jmp	short ENC_NO_OPERANDS_W	;@0C875

; INS_CMPSW: the CMPSW instruction.
INS_CMPSW:	mov	al, 0A7h	;@0C877
	jmp	short ENC_NO_OPERANDS_W	;@0C879

; INS_CWD: the CWD instruction.
INS_CWD:	mov	al, 99h	;@0C87B
	jmp	short ENC_NO_OPERANDS_W	;@0C87D

; INS_LODSW: the LODSW instruction.
INS_LODSW:	mov	al, 0ADh	;@0C87F
	jmp	short ENC_NO_OPERANDS_W	;@0C881

; INS_MOVSW: the MOVSW instruction.
INS_MOVSW:	mov	al, 0A5h	;@0C883
	jmp	short ENC_NO_OPERANDS_W	;@0C885

; INS_POPF: the POPF instruction.
INS_POPF:	mov	al, 9Dh	;@0C887
	jmp	short ENC_NO_OPERANDS_W	;@0C889

; INS_PUSHF: the PUSHF instruction.
INS_PUSHF:	mov	al, 9Ch	;@0C88B
	jmp	short ENC_NO_OPERANDS_W	;@0C88D

; INS_IRET: the IRET instruction.
INS_IRET:	mov	al, 0CFh	;@0C88F
	jmp	short ENC_NO_OPERANDS_W	;@0C891

; INS_SCASW: the SCASW instruction.
INS_SCASW:	mov	al, 0AFh	;@0C893
	jmp	short ENC_NO_OPERANDS_W	;@0C895

; INS_LEAVEW: the LEAVEW instruction.
INS_LEAVEW:	mov	al, 0C9h	;@0C897
	jmp	short ENC_NO_OPERANDS_W	;@0C899

; INS_STOSW: the STOSW instruction.
INS_STOSW:	mov	al, 0ABh	;@0C89B

; ENC_NO_OPERANDS_W: the encoder of the 16-bit instructions without operands: CBW, CMPSW, CWD,
; IRET, LEAVEW, LODSW, MOVSW, POPF, PUSHF, SCASW and STOSW.
ENC_NO_OPERANDS_W:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C89D
	call	EMIT_PENDING_PROLOG	;@0C8A0
	jne	@@1	;@0C8A3
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C8A5
	call	ENC_NO_OPERANDS_W_BODY	;@0C8A9
	jmp	END_OF_STATEMENT	;@0C8AC
@@1:	jmp	SKIP_REST_OF_LINE	;@0C8AF

; INS_LOCK: the LOCK instruction.
INS_LOCK:	mov	al, 0F0h	;@0C8B2
	jmp	short ENC_PREFIX	;@0C8B4

; INS_REP: the REP, REPE and REPZ instructions.
INS_REP:	mov	al, 0F3h	;@0C8B6
	jmp	short ENC_PREFIX	;@0C8B8

; INS_REPNE: the REPNE and REPNZ instructions.
INS_REPNE:	mov	al, 0F2h	;@0C8BA

; ENC_PREFIX: the encoder of the prefixes: LOCK, REP and REPNE (AL the prefix byte); after the
; byte PREFIX_EMITTED is set and the rest of the line is dispatched as a statement of its own
; (STATEMENT_DISPATCHER).
ENC_PREFIX:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C8BC
	call	EMIT_PENDING_PROLOG	;@0C8BF
	jne	@@1	;@0C8C2
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C8C4
	call	ENC_PREFIX_BODY	;@0C8C8
	mov	byte ptr ds:[PREFIX_EMITTED], 0FFh	;@0C8CB
@@1:	jmp	word ptr ds:[STATEMENT_DISPATCHER]	;@0C8D0

; INS_SEGCS: the SEGCS instruction.
INS_SEGCS:	mov	al, 2Eh	;@0C8D4
	jmp	short ENC_SEGMENT_PREFIX	;@0C8D6

; INS_SEGDS: the SEGDS instruction.
INS_SEGDS:	mov	al, 3Eh	;@0C8D8
	jmp	short ENC_SEGMENT_PREFIX	;@0C8DA

; INS_SEGSS: the SEGSS instruction.
INS_SEGSS:	mov	al, 36h	;@0C8DC
	jmp	short ENC_SEGMENT_PREFIX	;@0C8DE

; INS_SEGES: the SEGES instruction.
INS_SEGES:	mov	al, 26h	;@0C8E0
	jmp	short ENC_SEGMENT_PREFIX	;@0C8E2

; INS_SEGFS: the SEGFS instruction.
INS_SEGFS:	mov	al, 64h	;@0C8E4
	jmp	short ENC_SEGMENT_PREFIX	;@0C8E6

; INS_SEGGS: the SEGGS instruction.
INS_SEGGS:	mov	al, 65h	;@0C8E8

; ENC_SEGMENT_PREFIX: the encoder of the segment-override prefixes: SEGCS, SEGDS, SEGES, SEGFS,
; SEGGS and SEGSS; the rest of the line is then dispatched as a statement of its own.
ENC_SEGMENT_PREFIX:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C8EA
	call	EMIT_PENDING_PROLOG	;@0C8ED
	jne	@@1	;@0C8F0
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C8F2
	call	ENC_SEGMENT_PREFIX_BODY	;@0C8F6
	mov	byte ptr ds:[PREFIX_EMITTED], 0FFh	;@0C8F9
@@1:	jmp	word ptr ds:[STATEMENT_DISPATCHER]	;@0C8FE

; INS_RET: the RET instruction: near or far by the current procedure (RADIX_AND_STACK_FLAGS 10h).
; With an operand RET_OPERAND emits the pop-count form (C2h/CAh); without one, inside a procedure
; (RADIX_AND_STACK_FLAGS 20h) with a language (PROC_LANGUAGE_FLAGS 10h) the procedure's exit code
; (EMIT_EPILOG), otherwise C3h/CBh.
INS_RET:	call	EMIT_PENDING_PROLOG	;@0C902
	jne	INS_RET_SKIP	;@0C905
	call	PARSE_OPERAND	;@0C907
	jne	@@3	;@0C90A
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@0C90C
	jne	@@1	;@0C911
	mov	cl, 0C2h	;@0C913
	jmp	short @@2	;@0C915
@@1:	mov	cl, 0CAh	;@0C917
@@2:	call	RET_OPERAND	;@0C919
	jmp	END_OF_STATEMENT	;@0C91C
@@3:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 20h	;@0C91F
	je	@@4	;@0C924
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 10h	;@0C926
	je	@@4	;@0C92B
	call	EMIT_EPILOG	;@0C92D
	jmp	END_OF_STATEMENT	;@0C930
@@4:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@0C933
	jne	@@5	;@0C938
	mov	cl, 0C3h	;@0C93A
	jmp	short @@6	;@0C93C
@@5:	mov	cl, 0CBh	;@0C93E
@@6:	call	EMIT_OPCODE_CL	;@0C940
	jmp	END_OF_STATEMENT	;@0C943

; INS_RET_SKIP: skip the rest of the line: a jump island placed after INS_RET.
INS_RET_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C946

; INS_RETCODE: the RETCODE instruction: RETF when the model has far code (MODEL_AND_LANGUAGE 2:
; MEDIUM, LARGE, HUGE, TCHUGE and TPASCAL), else RETN.
INS_RETCODE:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 2	;@0C949
	jne	INS_RETF	;@0C94E

; INS_RETN: the RETN instruction.
INS_RETN:	mov	al, 0C2h	;@0C950
	jmp	short ENC_EXPLICIT_RET	;@0C952

; INS_RETF: the RETF instruction.
INS_RETF:	mov	al, 0CAh	;@0C954

; ENC_EXPLICIT_RET: the encoder of the returns with a stated distance: RETN (AL 0C2h), RETF (AL
; 0CAh), and RETCODE through one of them. With an operand RET_OPERAND emits the pop-count form
; (C2h/CAh); without one the plain return (C3h/CBh). Unlike INS_RET it never emits the procedure's
; exit code (formerly ENC_FAR_RETURN).
ENC_EXPLICIT_RET:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C956
	call	EMIT_PENDING_PROLOG	;@0C959
	jne	INS_RET_SKIP	;@0C95C
	call	PARSE_OPERAND	;@0C95E
	jne	@@1	;@0C961
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C963
	call	RET_OPERAND	;@0C967
	jmp	END_OF_STATEMENT	;@0C96A
@@1:	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C96D
	or	cl, 1	;@0C971
	call	EMIT_OPCODE_CL	;@0C974
	jmp	END_OF_STATEMENT	;@0C977

; INS_JMP: the JMP instruction.
INS_JMP:	call	EMIT_PENDING_PROLOG	;@0C97A
	jne	INS_RET_SKIP	;@0C97D
	call	NEED_OPERAND	;@0C97F
	call	ENC_JMP	;@0C982
	jmp	END_OF_STATEMENT	;@0C985

; INS_JA: the JA and JNBE instructions.
INS_JA:	mov	al, 77h	;@0C988
	jmp	short ENC_JCC	;@0C98A

; INS_JBE: the JBE and JNA instructions.
INS_JBE:	mov	al, 76h	;@0C98C
	jmp	short ENC_JCC	;@0C98E

; INS_JB: the JB, JNAE and JC instructions.
INS_JB:	mov	al, 72h	;@0C990
	jmp	short ENC_JCC	;@0C992

; INS_JAE: the JAE, JNB and JNC instructions.
INS_JAE:	mov	al, 73h	;@0C994
	jmp	short ENC_JCC	;@0C996

; INS_JE: the JE and JZ instructions.
INS_JE:	mov	al, 74h	;@0C998
	jmp	short ENC_JCC	;@0C99A

; INS_JNE: the JNE and JNZ instructions.
INS_JNE:	mov	al, 75h	;@0C99C
	jmp	short ENC_JCC	;@0C99E

; INS_JG: the JG and JNLE instructions.
INS_JG:	mov	al, 7Fh	;@0C9A0
	jmp	short ENC_JCC	;@0C9A2

; INS_JLE: the JLE and JNG instructions.
INS_JLE:	mov	al, 7Eh	;@0C9A4
	jmp	short ENC_JCC	;@0C9A6

; INS_JL: the JL and JNGE instructions.
INS_JL:	mov	al, 7Ch	;@0C9A8
	jmp	short ENC_JCC	;@0C9AA

; INS_JGE: the JGE and JNL instructions.
INS_JGE:	mov	al, 7Dh	;@0C9AC
	jmp	short ENC_JCC	;@0C9AE

; INS_JO: the JO instruction.
INS_JO:	mov	al, 70h	;@0C9B0
	jmp	short ENC_JCC	;@0C9B2

; INS_JNO: the JNO instruction.
INS_JNO:	mov	al, 71h	;@0C9B4
	jmp	short ENC_JCC	;@0C9B6

; INS_JS: the JS instruction.
INS_JS:	mov	al, 78h	;@0C9B8
	jmp	short ENC_JCC	;@0C9BA

; INS_JNS: the JNS instruction.
INS_JNS:	mov	al, 79h	;@0C9BC
	jmp	short ENC_JCC	;@0C9BE

; INS_JNP: the JNP and JPO instructions.
INS_JNP:	mov	al, 7Bh	;@0C9C0
	jmp	short ENC_JCC	;@0C9C2

; INS_JP: the JP and JPE instructions.
INS_JP:	mov	al, 7Ah	;@0C9C4
; ENC_JCC: a conditional jump, its opcode in AL: one operand encoded by ENC_JCC_BODY.
ENC_JCC:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C9C6
	call	EMIT_PENDING_PROLOG	;@0C9C9
	jne	ENC_LOOP_SKIP	;@0C9CC
	call	NEED_OPERAND	;@0C9CE
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C9D1
	call	ENC_JCC_BODY	;@0C9D5
	jmp	END_OF_STATEMENT	;@0C9D8

; INS_LOOP: the LOOP instruction.
INS_LOOP:	mov	al, 0E2h	;@0C9DB
	jmp	short ENC_LOOP	;@0C9DD

; INS_LOOPE: the LOOPE and LOOPZ instructions.
INS_LOOPE:	mov	al, 0E1h	;@0C9DF
	jmp	short ENC_LOOP	;@0C9E1

; INS_LOOPNE: the LOOPNE and LOOPNZ instructions.
INS_LOOPNE:	mov	al, 0E0h	;@0C9E3

; ENC_LOOP: the encoder of the loops: LOOP, LOOPE and LOOPNE.
ENC_LOOP:	mov	byte ptr ds:[ENCODER_CODE], al	;@0C9E5
	call	EMIT_PENDING_PROLOG	;@0C9E8
	jne	ENC_LOOP_SKIP	;@0C9EB
	call	NEED_OPERAND	;@0C9ED
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0C9F0
	call	ENC_LOOP_BODY	;@0C9F4
	jmp	END_OF_STATEMENT	;@0C9F7
; ENC_LOOP_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump island for the
; jumps, loops and MOV.
ENC_LOOP_SKIP:	jmp	SKIP_REST_OF_LINE	;@0C9FA

; INS_JCXZ: the JCXZ instruction.
INS_JCXZ:	mov	al, 0E3h	;@0C9FD
	jmp	short ENC_LOOP_16	;@0C9FF

; INS_LOOPW: the LOOPW instruction.
INS_LOOPW:	mov	al, 0E2h	;@0CA01
	jmp	short ENC_LOOP_16	;@0CA03

; INS_LOOPWE: the LOOPWE and LOOPWZ instructions.
INS_LOOPWE:	mov	al, 0E1h	;@0CA05
	jmp	short ENC_LOOP_16	;@0CA07

; INS_LOOPWNE: the LOOPWNE and LOOPWNZ instructions.
INS_LOOPWNE:	mov	al, 0E0h	;@0CA09
; ENC_LOOP_16: a 16-bit-address LOOPW-family or JCXZ instruction, its opcode in AL: one operand
; encoded by ENC_LOOP_16_BODY.
ENC_LOOP_16:	mov	byte ptr ds:[ENCODER_CODE], al	;@0CA0B
	call	EMIT_PENDING_PROLOG	;@0CA0E
	jne	ENC_LOOP_SKIP	;@0CA11
	call	NEED_OPERAND	;@0CA13
	mov	cl, byte ptr ds:[ENCODER_CODE]	;@0CA16
	call	ENC_LOOP_16_BODY	;@0CA1A
	jmp	END_OF_STATEMENT	;@0CA1D

; INS_MOV: the MOV instruction.
INS_MOV:	call	EMIT_PENDING_PROLOG	;@0CA20
	jne	ENC_LOOP_SKIP	;@0CA23
	call	PARSE_TWO_OPERANDS	;@0CA25
	call	ENC_MOV	;@0CA28
	jmp	END_OF_STATEMENT	;@0CA2B

; DIR_PCT_NEWPAGE: the %NEWPAGE directive.
DIR_PCT_NEWPAGE:	call	DIRECTIVE_START_LIST	;@0CA2E
	jne	DIR_PAGE_SKIP	;@0CA31
	push	si	;@0CA33
	call	far ptr LIST_PAGE_BREAK	;@0CA34
	pop	si	;@0CA39
	jmp	END_OF_STATEMENT	;@0CA3A

; DIR_PAGE: the PAGE directive.
DIR_PAGE:	call	DIRECTIVE_START_LIST	;@0CA3D
	jne	DIR_PAGE_SKIP	;@0CA40
	call	NEXT_TOKEN	;@0CA42
	jne	@@2	;@0CA45
	cmp	ax, word ptr ds:[KW_PLUS]	;@0CA47
	jne	PAGE_SIZE	;@0CA4B
	add	si, 2	;@0CA4D
	call	NEXT_TOKEN	;@0CA50
	jne	@@1	;@0CA53
	sub	si, 2	;@0CA55
	jmp	short PAGE_SIZE	;@0CA58
@@1:	push	si	;@0CA5A
	call	far ptr LIST_NEXT_SECTION	;@0CA5B
	pop	si	;@0CA60
	jmp	END_OF_STATEMENT	;@0CA61
@@2:	push	si	;@0CA64
	call	far ptr LIST_PAGE_BREAK	;@0CA65
	pop	si	;@0CA6A
	jmp	END_OF_STATEMENT	;@0CA6B
; DIR_PAGE_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START_LIST stops the directive (or after PAGE's
; operands): a jump island for PAGE and %PAGESIZE.
DIR_PAGE_SKIP:	jmp	SKIP_REST_OF_LINE	;@0CA6E

; DIR_PCT_PAGESIZE: the %PAGESIZE directive.
DIR_PCT_PAGESIZE:	call	DIRECTIVE_START_LIST	;@0CA71
	jne	DIR_PAGE_SKIP	;@0CA74

; PAGE_SIZE: PAGE's operands: the page length, then (after a comma) its width.
PAGE_SIZE:	call	PARSE_OPERAND	;@0CA76
	jne	@@1	;@0CA79
	call	OPERAND_VALUE	;@0CA7B
	push	si	;@0CA7E
	mov	cx, ax	;@0CA7F
	call	far ptr SET_PAGE_LENGTH	;@0CA81
	pop	si	;@0CA86
@@1:	call	NEXT_TOKEN	;@0CA87
	jne	DIR_PAGE_SKIP	;@0CA8A
	cmp	ax, word ptr ds:[KW_COMMA]	;@0CA8C
	jne	@@2	;@0CA90
	add	si, 2	;@0CA92
	call	PARSE_OPERAND	;@0CA95
	jne	@@2	;@0CA98
	call	OPERAND_VALUE	;@0CA9A
	push	si	;@0CA9D
	mov	cx, ax	;@0CA9E
	call	far ptr SET_PAGE_WIDTH	;@0CAA0
	pop	si	;@0CAA5
@@2:	jmp	END_OF_STATEMENT	;@0CAA6

; DIR_TITLE: the TITLE directive.
DIR_TITLE:	call	DIRECTIVE_START_CTL	;@0CAA9
	jne	ERROR_NEED_QUOTED_RET	;@0CAAC
	call	RESTART_STATEMENT	;@0CAAE
	call	REST_OF_LINE	;@0CAB1
	je	TITLE_TEXT	;@0CAB4
	xor	cx, cx	;@0CAB6
	jmp	short TITLE_TEXT	;@0CAB8

; DIR_PCT_TITLE: the %TITLE directive.
DIR_PCT_TITLE:	call	DIRECTIVE_START_CTL	;@0CABA
	jne	DIR_PAGE_SKIP	;@0CABD
	call	NEXT_TOKEN	;@0CABF
	jne	ERROR_NEED_QUOTED	;@0CAC2
	call	NOT_A_NAME_2	;@0CAC4
	jne	ERROR_NEED_QUOTED	;@0CAC7
	add	si, 2	;@0CAC9
	call	far ptr HANDLE_ADDRESS	;@0CACC
	call	SYMBOL_NAME	;@0CAD1
	xor	ah, ah	;@0CAD4
	call	NUMBER_VALUE	;@0CAD6

; TITLE_TEXT, SUBTITLE_TEXT: TITLE's and SUBTTL's text: kept (the title at 51C7h) and given to
; the listing.
TITLE_TEXT:	push	si	;@0CAD9
	mov	si, bx	;@0CADA
	push	ss	;@0CADC
	pop	es	;@0CADD
	mov	di, SIMPLIFIED_SEG_DEPTH+01h	;@0CADE
	mov	word ptr ds:[TITLE_LENGTH], cx	;@0CAE1
	shr	cx, 1	;@0CAE5
	rep movsw	;@0CAE7
	rcl	cx, 1	;@0CAE9
	rep movsb	;@0CAEB
	pop	si	;@0CAED
	jmp	END_OF_STATEMENT	;@0CAEE

; ERROR_NEED_QUOTED: "Need quoted string".
ERROR_NEED_QUOTED:	mov	cx, 7Ch	;@0CAF1
	call	ERROR_REPORT	;@0CAF4
	jmp	END_OF_STATEMENT	;@0CAF7
; ERROR_NEED_QUOTED_RET: a return placed after ERROR_NEED_QUOTED: TITLE's and SUBTTL's exit when
; DIRECTIVE_START_LIST stops the directive.
ERROR_NEED_QUOTED_RET:	ret	;@0CAFA

; DIR_SUBTTL: the SUBTTL directive.
DIR_SUBTTL:	call	DIRECTIVE_START_LIST	;@0CAFB
	jne	ERROR_NEED_QUOTED_RET	;@0CAFE
	call	RESTART_STATEMENT	;@0CB00
	call	REST_OF_LINE	;@0CB03
	je	SUBTITLE_TEXT	;@0CB06
	xor	cx, cx	;@0CB08
	jmp	short SUBTITLE_TEXT	;@0CB0A

; DIR_PCT_SUBTTL: the %SUBTTL directive.
DIR_PCT_SUBTTL:	call	DIRECTIVE_START_LIST	;@0CB0C
	je	@@1	;@0CB0F
	jmp	DIR_PCT_BIN_SKIP	;@0CB11
@@1:	call	NEXT_TOKEN	;@0CB14
	jne	ERROR_NEED_QUOTED	;@0CB17
	call	NOT_A_NAME_2	;@0CB19
	jne	ERROR_NEED_QUOTED	;@0CB1C
	add	si, 2	;@0CB1E
	call	far ptr HANDLE_ADDRESS	;@0CB21
	call	SYMBOL_NAME	;@0CB26
	xor	ah, ah	;@0CB29
	call	NUMBER_VALUE	;@0CB2B
SUBTITLE_TEXT:	mov	di, bx	;@0CB2E
	push	ss	;@0CB30
	pop	es	;@0CB31
	call	far ptr SET_SUBTITLE	;@0CB32
	jmp	END_OF_STATEMENT	;@0CB37

; DIR_PCT_DEPTH: the %DEPTH directive.
DIR_PCT_DEPTH:	call	DIRECTIVE_START_LIST	;@0CB3A
	jne	DIR_PCT_BIN_SKIP	;@0CB3D
	call	NEED_OPERAND	;@0CB3F
	call	OPERAND_VALUE	;@0CB42
	push	si	;@0CB45
	mov	cx, ax	;@0CB46
	call	far ptr SET_DEPTH_WIDTH	;@0CB48
	pop	si	;@0CB4D
	jmp	END_OF_STATEMENT	;@0CB4E

; DIR_PCT_LINUM: the %LINUM directive.
DIR_PCT_LINUM:	call	DIRECTIVE_START_LIST	;@0CB51
	jne	DIR_PCT_BIN_SKIP	;@0CB54
	call	NEED_OPERAND	;@0CB56
	call	OPERAND_VALUE	;@0CB59
	push	si	;@0CB5C
	mov	cx, ax	;@0CB5D
	call	far ptr SET_LINUM_WIDTH	;@0CB5F
	pop	si	;@0CB64
	jmp	END_OF_STATEMENT	;@0CB65

; DIR_PCT_PCNT: the %PCNT directive.
DIR_PCT_PCNT:	call	DIRECTIVE_START_LIST	;@0CB68
	jne	DIR_PCT_BIN_SKIP	;@0CB6B
	call	NEED_OPERAND	;@0CB6D
	call	OPERAND_VALUE	;@0CB70
	push	si	;@0CB73
	mov	cx, ax	;@0CB74
	call	far ptr SET_PCNT_WIDTH	;@0CB76
	pop	si	;@0CB7B
	jmp	END_OF_STATEMENT	;@0CB7C

; DIR_PCT_BIN: the %BIN directive.
DIR_PCT_BIN:	call	DIRECTIVE_START_LIST	;@0CB7F
	jne	DIR_PCT_BIN_SKIP	;@0CB82
	call	NEED_OPERAND	;@0CB84
	call	OPERAND_VALUE	;@0CB87
	push	si	;@0CB8A
	mov	cx, ax	;@0CB8B
	call	far ptr SET_BIN_WIDTH	;@0CB8D
	pop	si	;@0CB92
	jmp	END_OF_STATEMENT	;@0CB93
; DIR_PCT_BIN_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START_LIST stops the directive: a jump island
; for the listing-format directives (%SUBTTL, %PCNT, %BIN, %TEXT ...).
DIR_PCT_BIN_SKIP:	jmp	SKIP_REST_OF_LINE	;@0CB96

; DIR_PCT_TEXT: the %TEXT directive.
DIR_PCT_TEXT:	call	DIRECTIVE_START_LIST	;@0CB99
	jne	DIR_PCT_BIN_SKIP	;@0CB9C
	call	NEED_OPERAND	;@0CB9E
	call	OPERAND_VALUE	;@0CBA1
	push	si	;@0CBA4
	mov	cx, ax	;@0CBA5
	call	far ptr SET_TEXT_WIDTH	;@0CBA7
	pop	si	;@0CBAC
	jmp	END_OF_STATEMENT	;@0CBAD

; DIR_PCT_TABSIZE: the %TABSIZE directive.
DIR_PCT_TABSIZE:	call	DIRECTIVE_START_LIST	;@0CBB0
	jne	DIR_PCT_BIN_SKIP	;@0CBB3
	call	NEED_OPERAND	;@0CBB5
	call	OPERAND_VALUE	;@0CBB8
	push	si	;@0CBBB
	mov	cx, ax	;@0CBBC
	call	far ptr SET_TAB_SIZE	;@0CBBE
	pop	si	;@0CBC3
	jmp	END_OF_STATEMENT	;@0CBC4

; DIR_PCT_TRUNC: the %TRUNC directive.
DIR_PCT_TRUNC:	call	DIRECTIVE_START_CTL	;@0CBC7
	jne	DIR_PCT_BIN_SKIP	;@0CBCA
	or	word ptr ds:[LISTING_FLAGS], 40h	;@0CBCC
	jmp	END_OF_STATEMENT	;@0CBD1

; DIR_PCT_NOTRUNC: the %NOTRUNC directive.
DIR_PCT_NOTRUNC:	call	DIRECTIVE_START_CTL	;@0CBD4
	jne	DIR_PCT_BIN_SKIP	;@0CBD7
	and	word ptr ds:[LISTING_FLAGS], -41h	;@0CBD9
	jmp	END_OF_STATEMENT	;@0CBDE

; DIR_PCT_SYMS: the %SYMS directive.
DIR_PCT_SYMS:	call	DIRECTIVE_START_CTL	;@0CBE1
	jne	DIR_PCT_CREFUREF_SKIP	;@0CBE4
	or	word ptr ds:[LISTING_FLAGS], 80h	;@0CBE6
	jmp	END_OF_STATEMENT	;@0CBEC

; DIR_PCT_NOSYMS: the %NOSYMS directive.
DIR_PCT_NOSYMS:	call	DIRECTIVE_START_CTL	;@0CBEF
	jne	DIR_PCT_CREFUREF_SKIP	;@0CBF2
	and	word ptr ds:[LISTING_FLAGS], 0FF7Fh	;@0CBF4
	jmp	END_OF_STATEMENT	;@0CBFA

; DIR_PCT_CREFALL: the %CREFALL directive.
DIR_PCT_CREFALL:	call	DIRECTIVE_START_CTL	;@0CBFD
	jne	DIR_PCT_CREFUREF_SKIP	;@0CC00
	and	word ptr ds:[LISTING_FLAGS], 0FCFFh	;@0CC02
	jmp	END_OF_STATEMENT	;@0CC08

; DIR_PCT_CREFREF: the %CREFREF directive.
DIR_PCT_CREFREF:	call	DIRECTIVE_START_CTL	;@0CC0B
	jne	DIR_PCT_CREFUREF_SKIP	;@0CC0E
	and	word ptr ds:[LISTING_FLAGS], 0FEFFh	;@0CC10
	or	word ptr ds:[LISTING_FLAGS], 200h	;@0CC16
	jmp	END_OF_STATEMENT	;@0CC1C

; DIR_PCT_CREFUREF: the %CREFUREF directive.
DIR_PCT_CREFUREF:	call	DIRECTIVE_START_CTL	;@0CC1F
	jne	DIR_PCT_CREFUREF_SKIP	;@0CC22
	and	word ptr ds:[LISTING_FLAGS], 0FDFFh	;@0CC24
	or	word ptr ds:[LISTING_FLAGS], 100h	;@0CC2A
	jmp	END_OF_STATEMENT	;@0CC30
; DIR_PCT_CREFUREF_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START_CTL stops the directive (or %NOCREF
; names outside pass 1): a jump island for the %CREF directives.
DIR_PCT_CREFUREF_SKIP:	jmp	SKIP_REST_OF_LINE	;@0CC33

; DIR_PCT_CREF: the %CREF and .CREF directives.
DIR_PCT_CREF:	call	DIRECTIVE_START_CTL	;@0CC36
	jne	DIR_PCT_CREFUREF_SKIP	;@0CC39
	or	word ptr ds:[LISTING_FLAGS], 0C00h	;@0CC3B
	jmp	END_OF_STATEMENT	;@0CC41

; DIR_PCT_NOCREF: the %NOCREF and .XCREF directives.
DIR_PCT_NOCREF:	call	DIRECTIVE_START_CTL	;@0CC44
	jne	DIR_PCT_CREFUREF_SKIP	;@0CC47
	call	NEXT_TOKEN_RAW	;@0CC49
	jne	NOCREF_ALL	;@0CC4C
	call	NOT_A_NAME	;@0CC4E
	je	NOCREF_ALL	;@0CC51
	test	byte ptr ds:[PASS_FLAGS], 1	;@0CC53
	je	DIR_PCT_CREFUREF_SKIP	;@0CC58
	mov	bx, offset NOCREF_NAME	;@0CC5A
	call	PARSE_LIST	;@0CC5D
	jmp	END_OF_STATEMENT	;@0CC60

; RETURN_NOT_ZERO_2: return with the zero flag clear.
RETURN_NOT_ZERO_2:	xor	al, al	;@0CC63
	dec	al	;@0CC65
; DIR_PCT_NOCREF_RET: a return: NOCREF_NAME's exit at the end of the line.
DIR_PCT_NOCREF_RET:	ret	;@0CC67
; NOCREF_ALL: %NOCREF without names: cross-referencing stopped ([LISTING_FLAGS] bit 10
; cleared).
NOCREF_ALL:	and	word ptr ds:[LISTING_FLAGS], 0FBFFh	;@0CC68
	jmp	END_OF_STATEMENT	;@0CC6E

; NOCREF_NAME: the PARSE_LIST item routine for %NOCREF's names (BX 0CC71h, in the listing pass
; only): each name gets a cross-reference entry of kind 2 (FAR_XREF_NOTE_KIND_2), zero flag set;
; zero flag clear at the end of the line or for a word that is not a name.
NOCREF_NAME:	call	NEXT_TOKEN_RAW	;@0CC71
	jne	DIR_PCT_NOCREF_RET	;@0CC74
	mov	ax, dx	;@0CC76
	call	NOT_A_NAME	;@0CC78
	je	RETURN_NOT_ZERO_2	;@0CC7B
	add	si, 2	;@0CC7D
	push	si	;@0CC80
	call	far ptr FAR_XREF_NOTE_KIND_2	;@0CC81
	pop	si	;@0CC86
	xor	al, al	;@0CC87
	ret	;@0CC89

; DIR_PCT_TOC: the %TOC directive.
DIR_PCT_TOC:	call	DIRECTIVE_START_CTL	;@0CC8A
	jne	DIR_PCT_PUSHLCTL_SKIP	;@0CC8D
	or	word ptr ds:[LISTING_FLAGS], 1000h	;@0CC8F
	jmp	END_OF_STATEMENT	;@0CC95

; DIR_PCT_NOTOC: the %NOTOC directive.
DIR_PCT_NOTOC:	call	DIRECTIVE_START_CTL	;@0CC98
	jne	DIR_PCT_PUSHLCTL_SKIP	;@0CC9B
	and	word ptr ds:[LISTING_FLAGS], 0EFFFh	;@0CC9D
	jmp	END_OF_STATEMENT	;@0CCA3

; DIR_PCT_PUSHLCTL: the %PUSHLCTL directive.
DIR_PCT_PUSHLCTL:	call	DIRECTIVE_START_LIST	;@0CCA6
	jne	DIR_PCT_PUSHLCTL_SKIP	;@0CCA9
	mov	al, byte ptr ds:[LISTCTL_DEPTH]	;@0CCAB
	cmp	al, 10h	;@0CCAE
	je	DIR_PCT_PUSHLCTL_DONE	;@0CCB0
	xor	ah, ah	;@0CCB2
	shl	ax, 1	;@0CCB4
	mov	bx, ax	;@0CCB6
	mov	ax, word ptr ds:[LISTING_FLAGS]	;@0CCB8
	mov	word ptr [bx+LISTING_CONTROL_STACK], ax	;@0CCBB
	inc	byte ptr ds:[LISTCTL_DEPTH]	;@0CCBF
; DIR_PCT_PUSHLCTL_DONE: END_OF_STATEMENT: %PUSHLCTL's and %POPLCTL's exit (also when the stack is
; full or empty).
DIR_PCT_PUSHLCTL_DONE:	jmp	END_OF_STATEMENT	;@0CCC3
; DIR_PCT_PUSHLCTL_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START_CTL/LIST stops the directive: a jump
; island for the listing-control directives.
DIR_PCT_PUSHLCTL_SKIP:	jmp	SKIP_REST_OF_LINE	;@0CCC6

; DIR_PCT_POPLCTL: the %POPLCTL directive.
DIR_PCT_POPLCTL:	call	DIRECTIVE_START_LIST	;@0CCC9
	jne	DIR_PCT_PUSHLCTL_SKIP	;@0CCCC
	mov	al, byte ptr ds:[LISTCTL_DEPTH]	;@0CCCE
	and	al, al	;@0CCD1
	je	DIR_PCT_PUSHLCTL_DONE	;@0CCD3
	dec	al	;@0CCD5
	xor	ah, ah	;@0CCD7
	shl	ax, 1	;@0CCD9
	mov	bx, ax	;@0CCDB
	mov	ax, word ptr [bx+LISTING_CONTROL_STACK]	;@0CCDD
	mov	word ptr ds:[LISTING_FLAGS], ax	;@0CCE1
	dec	byte ptr ds:[LISTCTL_DEPTH]	;@0CCE4
	jmp	END_OF_STATEMENT	;@0CCE8

; DIR_DOT_XALL: the .XALL directive.
DIR_DOT_XALL:	call	DIRECTIVE_START_CTL	;@0CCEB
	jne	DIR_PCT_PUSHLCTL_SKIP	;@0CCEE
	or	word ptr ds:[LISTING_FLAGS], 8	;@0CCF0
	and	word ptr ds:[LISTING_FLAGS], -21h	;@0CCF5
	jmp	END_OF_STATEMENT	;@0CCFA

; DIR_PCT_MACS: the %MACS and .LALL directives.
DIR_PCT_MACS:	call	DIRECTIVE_START_CTL	;@0CCFD
	jne	DIR_PCT_PUSHLCTL_SKIP	;@0CD00
	or	word ptr ds:[LISTING_FLAGS], 28h	;@0CD02
	jmp	END_OF_STATEMENT	;@0CD07

; DIR_PCT_NOMACS: the %NOMACS and .SALL directives.
DIR_PCT_NOMACS:	call	DIRECTIVE_START_CTL	;@0CD0A
	jne	DIR_PCT_PUSHLCTL_SKIP	;@0CD0D
	and	word ptr ds:[LISTING_FLAGS], -9	;@0CD0F
	jmp	END_OF_STATEMENT	;@0CD14

; DIR_PCT_CTLS: the %CTLS directive.
DIR_PCT_CTLS:	call	DIRECTIVE_START_CTL	;@0CD17
	jne	DIR_PCT_PUSHLCTL_SKIP	;@0CD1A
	or	word ptr ds:[LISTING_FLAGS], 2	;@0CD1C
	jmp	END_OF_STATEMENT	;@0CD21

; DIR_PCT_NOCTLS: the %NOCTLS directive.
DIR_PCT_NOCTLS:	call	DIRECTIVE_START_CTL	;@0CD24
	jne	DIR_PCT_PUSHLCTL_SKIP	;@0CD27
	and	word ptr ds:[LISTING_FLAGS], -3	;@0CD29
	jmp	END_OF_STATEMENT	;@0CD2E

; DIR_PCT_CONDS: the %CONDS and .LFCOND directives.
DIR_PCT_CONDS:	call	DIRECTIVE_START_CTL	;@0CD31
	jne	DIR_PCT_NOINCL_SKIP	;@0CD34
	or	word ptr ds:[LISTING_FLAGS], 10h	;@0CD36
	jmp	END_OF_STATEMENT	;@0CD3B

; DIR_PCT_NOCONDS: the %NOCONDS and .SFCOND directives.
DIR_PCT_NOCONDS:	call	DIRECTIVE_START_CTL	;@0CD3E
	jne	DIR_PCT_NOINCL_SKIP	;@0CD41
	and	word ptr ds:[LISTING_FLAGS], -11h	;@0CD43
	jmp	END_OF_STATEMENT	;@0CD48

; DIR_DOT_TFCOND: the .TFCOND directive.
DIR_DOT_TFCOND:	call	DIRECTIVE_START_CTL	;@0CD4B
	jne	DIR_PCT_NOINCL_SKIP	;@0CD4E
	xor	word ptr ds:[LISTING_FLAGS], 10h	;@0CD50
	jmp	END_OF_STATEMENT	;@0CD55

; DIR_PCT_INCL: the %INCL directive.
DIR_PCT_INCL:	call	DIRECTIVE_START_CTL	;@0CD58
	jne	DIR_PCT_NOINCL_SKIP	;@0CD5B
	or	word ptr ds:[LISTING_FLAGS], 4	;@0CD5D
	jmp	END_OF_STATEMENT	;@0CD62

; DIR_PCT_NOINCL: the %NOINCL directive.
DIR_PCT_NOINCL:	call	DIRECTIVE_START_CTL	;@0CD65
	jne	DIR_PCT_NOINCL_SKIP	;@0CD68
	and	word ptr ds:[LISTING_FLAGS], -5	;@0CD6A
	jmp	END_OF_STATEMENT	;@0CD6F

; DIR_PCT_NOINCL_SKIP: skip the rest of the line: a jump island placed after DIR_PCT_NOINCL.
DIR_PCT_NOINCL_SKIP:	jmp	SKIP_REST_OF_LINE	;@0CD72

; DIR_PCT_LIST: the %LIST and .LIST directives.
DIR_PCT_LIST:	call	DIRECTIVE_START_CTL	;@0CD75
	jne	DIR_PCT_NOINCL_SKIP	;@0CD78
	or	word ptr ds:[LISTING_FLAGS], 1	;@0CD7A
	jmp	END_OF_STATEMENT	;@0CD7F

; DIR_PCT_NOLIST: the %NOLIST and .XLIST directives.
DIR_PCT_NOLIST:	call	DIRECTIVE_START_CTL	;@0CD82
	jne	DIR_PCT_NOINCL_SKIP	;@0CD85
	and	word ptr ds:[LISTING_FLAGS], -2	;@0CD87
	jmp	END_OF_STATEMENT	;@0CD8C

; DIR_DOSSEG: the DOSSEG directive.
DIR_DOSSEG:	call	DIRECTIVE_START	;@0CD8F
	jne	DIR_PCT_NOINCL_SKIP	;@0CD92
	call	NOTE_DOSSEG	;@0CD94
	jmp	END_OF_STATEMENT	;@0CD97

; DIR_STARTUPCODE: the STARTUPCODE and .STARTUP directives.
DIR_STARTUPCODE:	call	DIRECTIVE_START	;@0CD9A
	jne	DIR_PCT_NOINCL_SKIP	;@0CD9D
	cmp	byte ptr ds:[STARTUP_SEEN], 0	;@0CD9F
	jne	@@1	;@0CDA4
	call	EMIT_STARTUP	;@0CDA6
	mov	byte ptr ds:[STARTUP_SEEN], 0FFh	;@0CDA9
	jmp	END_OF_STATEMENT	;@0CDAE
@@1:	mov	cx, 86h	;@0CDB1
	call	ERROR_REPORT	;@0CDB4
	jmp	END_OF_STATEMENT	;@0CDB7

; DIR_MODEL: the MODEL and .MODEL directives.
DIR_MODEL:	call	DIRECTIVE_START	;@0CDBA
	jne	DIR_PCT_NOINCL_SKIP	;@0CDBD
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0CDBF
	je	@@1	;@0CDC4
	mov	cx, 49h	;@0CDC6
	jmp	ERROR_REPORT	;@0CDC9
@@1:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 0	;@0CDCC
	mov	byte ptr ds:[MODEL_PROLOG_TYPE], 0	;@0CDD1
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], 3Fh	;@0CDD6

; MODEL_ARGUMENTS: the MODEL directive's words: the next word is looked up among the 10 keywords at
; 57D2h (FARSTACK, NEARSTACK, TINY, SMALL, MEDIUM, COMPACT, LARGE, HUGE, TCHUGE, TPASCAL) and its
; handler in MODEL_WORD_HANDLERS (2054h) is jumped to. FARSTACK and NEARSTACK come back here for the
; next word; the models other than TPASCAL go on at MODEL_DGROUP, which after a comma parses the
; prolog type and language (and after a second comma a stack option); TPASCAL sets up its segments
; itself and ends the statement. A missing or unknown word is "Invalid model type".
MODEL_ARGUMENTS:	call	NEXT_TOKEN	;@0CDDB
	jne	@@1	;@0CDDE
	add	si, 2	;@0CDE0
	push	ss	;@0CDE3
	pop	es	;@0CDE4
	mov	di, SYM_DGROUP+028h	;@0CDE5
	mov	cx, 0Ah	;@0CDE8
	repne scasw	;@0CDEB
	jne	@@1	;@0CDED
	mov	bx, 9	;@0CDEF
	sub	bx, cx	;@0CDF2
	shl	bx, 1	;@0CDF4
	jmp	word ptr [bx+MODEL_WORD_HANDLERS]	;@0CDF6
@@1:	mov	cx, 5Bh	;@0CDFA
	jmp	ERROR_REPORT	;@0CDFD

; MODEL_FARSTACK: the model or option FARSTACK of the MODEL directive.
MODEL_FARSTACK:	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], 40h	;@0CE00
	jmp	MODEL_ARGUMENTS	;@0CE05

; MODEL_NEARSTACK: the model or option NEARSTACK of the MODEL directive.
MODEL_NEARSTACK:	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], 0BFh	;@0CE07
	jmp	MODEL_ARGUMENTS	;@0CE0C

; MODEL_TINY: the model or option TINY of the MODEL directive.
MODEL_TINY:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 5	;@0CE0E
	mov	byte ptr ds:[CODESIZE_TEXT], 30h	;@0CE13
	mov	byte ptr ds:[DATASIZE_TEXT], 30h	;@0CE18
	mov	byte ptr ds:[MODEL_TEXT], 31h	;@0CE1D
	jmp	MODEL_DGROUP	;@0CE22

; MODEL_SMALL: the model or option SMALL of the MODEL directive.
MODEL_SMALL:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@0CE25
	mov	byte ptr ds:[CODESIZE_TEXT], 30h	;@0CE2A
	mov	byte ptr ds:[DATASIZE_TEXT], 30h	;@0CE2F
	mov	byte ptr ds:[MODEL_TEXT], 32h	;@0CE34
	jmp	short MODEL_DGROUP	;@0CE39

; MODEL_MEDIUM: the model or option MEDIUM of the MODEL directive.
MODEL_MEDIUM:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 3	;@0CE3B
	mov	byte ptr ds:[CODESIZE_TEXT], 31h	;@0CE40
	mov	byte ptr ds:[DATASIZE_TEXT], 30h	;@0CE45
	mov	byte ptr ds:[MODEL_TEXT], 34h	;@0CE4A
	jmp	short MODEL_DGROUP	;@0CE4F

; MODEL_COMPACT: the model or option COMPACT of the MODEL directive.
MODEL_COMPACT:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 9	;@0CE51
	mov	byte ptr ds:[CODESIZE_TEXT], 30h	;@0CE56
	mov	byte ptr ds:[DATASIZE_TEXT], 31h	;@0CE5B
	mov	byte ptr ds:[MODEL_TEXT], 33h	;@0CE60
	jmp	short MODEL_DGROUP	;@0CE65

; MODEL_LARGE: the model or option LARGE of the MODEL directive.
MODEL_LARGE:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 0Bh	;@0CE67
	mov	byte ptr ds:[CODESIZE_TEXT], 31h	;@0CE6C
	mov	byte ptr ds:[DATASIZE_TEXT], 31h	;@0CE71
	mov	byte ptr ds:[MODEL_TEXT], 35h	;@0CE76
	jmp	short MODEL_DGROUP	;@0CE7B

; MODEL_HUGE: the model or option HUGE of the MODEL directive.
MODEL_HUGE:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 0Bh	;@0CE7D
	mov	byte ptr ds:[CODESIZE_TEXT], 31h	;@0CE82
	mov	byte ptr ds:[DATASIZE_TEXT], 32h	;@0CE87
	mov	byte ptr ds:[MODEL_TEXT], 36h	;@0CE8C
	jmp	short MODEL_DGROUP	;@0CE91

; MODEL_TCHUGE: the model or option TCHUGE of the MODEL directive.
MODEL_TCHUGE:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 8Bh	;@0CE93
	mov	byte ptr ds:[CODESIZE_TEXT], 31h	;@0CE98
	mov	byte ptr ds:[DATASIZE_TEXT], 32h	;@0CE9D
	mov	byte ptr ds:[MODEL_TEXT], 37h	;@0CEA2
; MODEL_DGROUP: the common end of the MODEL handlers other than TPASCAL: the model's text equates
; (MODEL_SYMBOLS); unless TCHUGE (MODEL_AND_LANGUAGE 80h), the group DGROUP defined
; (CHECK_GROUP_NAME; when the name DGROUP is taken by another kind of symbol all the segment work
; below is skipped) and @data set to it; @code set to DGROUP (kept only in the tiny model, where
; OPEN_CODESEG does not reset it); the code and data segments opened and closed again and the
; @-equates updated. Then the optional ", language" (with its prolog type: MODEL_PROLOG_TYPE, the
; language bits ORed into MODEL_AND_LANGUAGE, PROC_LANGUAGE_FLAGS; else "Missing or illegal language
; ID") and after it ", FARSTACK" or ", NEARSTACK" (through MODEL_STACKOPT_HANDLERS; else "Invalid
; model type"), ending in MODEL_ASSUMES.
MODEL_DGROUP:	call	MODEL_SYMBOLS	;@0CEA7
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 80h	;@0CEAA
	jne	@@1	;@0CEAF
	mov	ax, word ptr ds:[SYM_DGROUP]	;@0CEB1
	call	far ptr HANDLE_ADDRESS	;@0CEB4
	call	CHECK_GROUP_NAME	;@0CEB9
	jne	@@2	;@0CEBC
	call	XREF_DEF_IF_LISTING	;@0CEBE
	call	DEFINE_GROUP_SYMBOL	;@0CEC1
	mov	ax, word ptr ds:[SYM_DATA]	;@0CEC4
	call	far ptr HANDLE_ADDRESS	;@0CEC7
	mov	ax, word ptr ds:[SYM_DGROUP]	;@0CECC
	call	SET_TEXT_EQUATE	;@0CECF
@@1:	mov	ax, word ptr ds:[SYM_CODE]	;@0CED2
	call	far ptr HANDLE_ADDRESS	;@0CED5
	mov	ax, word ptr ds:[SYM_DGROUP]	;@0CEDA
	call	SET_TEXT_EQUATE	;@0CEDD
	call	OPEN_CODESEG	;@0CEE0
	call	OPEN_DATASEG	;@0CEE3
	call	CLOSE_SIMPLIFIED_SEGMENT	;@0CEE6
	call	UPDATE_SEGMENT_EQUATES	;@0CEE9
@@2:	call	NEXT_TOKEN	;@0CEEC
	jne	MODEL_ASSUMES	;@0CEEF
	cmp	ax, word ptr ds:[KW_COMMA]	;@0CEF1
	jne	MODEL_ASSUMES	;@0CEF5
	add	si, 2	;@0CEF7
	call	PARSE_PROLOG_TYPE_TOKEN	;@0CEFA
	call	PARSE_LANGUAGE_TOKEN	;@0CEFD
	jne	@@3	;@0CF00
	mov	al, byte ptr ds:[PARSED_PROLOG_TYPE]	;@0CF02
	mov	byte ptr ds:[MODEL_PROLOG_TYPE], al	;@0CF05
	mov	al, byte ptr ds:[PARSED_LANGUAGE]	;@0CF08
	or	byte ptr ds:[MODEL_AND_LANGUAGE], al	;@0CF0B
	and	al, 30h	;@0CF0F
	or	al, byte ptr ds:[MODEL_PROLOG_TYPE]	;@0CF11
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], al	;@0CF15
	call	NEXT_TOKEN	;@0CF18
	jne	MODEL_ASSUMES	;@0CF1B
	cmp	ax, word ptr ds:[KW_COMMA]	;@0CF1D
	jne	MODEL_ASSUMES	;@0CF21
	add	si, 2	;@0CF23
	call	NEXT_TOKEN	;@0CF26
	jne	@@4	;@0CF29
	push	ss	;@0CF2B
	pop	es	;@0CF2C
	mov	di, SYM_DGROUP+028h	;@0CF2D
	mov	cx, 2	;@0CF30
	repne scasw	;@0CF33
	jne	@@4	;@0CF35
	add	si, 2	;@0CF37
	mov	bx, 1	;@0CF3A
	sub	bx, cx	;@0CF3D
	shl	bx, 1	;@0CF3F
	jmp	word ptr [bx+MODEL_STACKOPT_HANDLERS]	;@0CF41
@@3:	mov	cx, 77h	;@0CF45
	jmp	ERROR_REPORT	;@0CF48
@@4:	mov	cx, 5Bh	;@0CF4B
	jmp	ERROR_REPORT	;@0CF4E
STACKOPT_NEARSTACK	label	near
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], 0BFh	;@0CF51
	jmp	short MODEL_ASSUMES	;@0CF56
STACKOPT_FARSTACK	label	near
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], 40h	;@0CF58
; MODEL_ASSUMES: after MODEL: ASSUME DS and SS to DGROUP (SS to nothing with FARSTACK), and CS too
; in the tiny model (MODEL_AND_LANGUAGE 4); in the TCHUGE model (MODEL_AND_LANGUAGE 80h) DS and SS
; to nothing.
MODEL_ASSUMES	label	near
@@5:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 80h	;@0CF5D
	jne	@@9	;@0CF62
	mov	ax, word ptr ds:[SYM_DGROUP]	;@0CF64
	mov	dx, ax	;@0CF67
	call	TERM_SYMBOL	;@0CF69
	push	es	;@0CF6C
	push	bp	;@0CF6D
	mov	cx, word ptr ds:[REGISTER_SYMBOLS+82]	;@0CF6E
	call	ASSUME_ITEM_VALUE	;@0CF72
	pop	bp	;@0CF75
	pop	es	;@0CF76
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 40h	;@0CF77
	jne	@@6	;@0CF7C
	push	es	;@0CF7E
	push	bp	;@0CF7F
	mov	cx, word ptr ds:[REGISTER_SYMBOLS+80]	;@0CF80
	call	ASSUME_ITEM_VALUE	;@0CF84
	pop	bp	;@0CF87
	pop	es	;@0CF88
	jmp	short @@7	;@0CF89
@@6:	push	es	;@0CF8B
	push	bp	;@0CF8C
	call	NEW_OPERAND	;@0CF8D
	mov	cx, word ptr ds:[REGISTER_SYMBOLS+80]	;@0CF90
	call	ASSUME_ITEM_VALUE	;@0CF94
	pop	bp	;@0CF97
	pop	es	;@0CF98
@@7:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 4	;@0CF99
	je	@@8	;@0CF9E
	mov	cx, word ptr ds:[REGISTER_SYMBOLS+78]	;@0CFA0
	call	ASSUME_ITEM_VALUE	;@0CFA4
@@8:	jmp	END_OF_STATEMENT	;@0CFA7
@@9:	call	NEW_OPERAND	;@0CFAA
	mov	cx, word ptr ds:[REGISTER_SYMBOLS+82]	;@0CFAD
	push	es	;@0CFB1
	push	bp	;@0CFB2
	call	ASSUME_ITEM_VALUE	;@0CFB3
	pop	bp	;@0CFB6
	pop	es	;@0CFB7
	mov	cx, word ptr ds:[REGISTER_SYMBOLS+80]	;@0CFB8
	call	ASSUME_ITEM_VALUE	;@0CFBC
	jmp	END_OF_STATEMENT	;@0CFBF

; MODEL_TPASCAL: the model or option TPASCAL of the MODEL directive.
MODEL_TPASCAL:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 33h	;@0CFC2
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0CFC7
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], 30h	;@0CFCC
	mov	byte ptr ds:[MODEL_PROLOG_TYPE], 0	;@0CFD1
	mov	byte ptr ds:[CODESIZE_TEXT], 30h	;@0CFD6
	mov	byte ptr ds:[DATASIZE_TEXT], 31h	;@0CFDB
	mov	byte ptr ds:[MODEL_TEXT], 30h	;@0CFE0
	call	MODEL_SYMBOLS	;@0CFE5
	call	OPEN_CODESEG	;@0CFE8
	call	OPEN_DATASEG	;@0CFEB
	call	CLOSE_SIMPLIFIED_SEGMENT	;@0CFEE
	call	UPDATE_SEGMENT_EQUATES	;@0CFF1
	mov	ax, word ptr ds:[SYM_DATA]	;@0CFF4
	call	far ptr HANDLE_ADDRESS	;@0CFF7
	mov	ax, word ptr ds:[SYM_DATA_CLASS]	;@0CFFC
	call	SET_TEXT_EQUATE	;@0CFFF
	mov	ax, word ptr ds:[SYM_DATA_CLASS]	;@0D002
	mov	dx, ax	;@0D005
	call	TERM_SYMBOL	;@0D007
	mov	cx, word ptr ds:[REGISTER_SYMBOLS+82]	;@0D00A
	call	ASSUME_ITEM_VALUE	;@0D00E
	jmp	END_OF_STATEMENT	;@0D011

; MODEL_SYMBOLS: after MODEL: the text equates @CodeSize, @DataSize and @Model, each from the
; one-digit text the model handler stored at CODESIZE_TEXT, DATASIZE_TEXT and MODEL_TEXT.
MODEL_SYMBOLS:	mov	bx, CODESIZE_TEXT	;@0D014
	mov	cx, 1	;@0D017
	call	ADD_SYMBOL_KIND_0B	;@0D01A
	push	ax	;@0D01D
	mov	ax, word ptr ds:[SYM_CODESIZE]	;@0D01E
	call	far ptr HANDLE_ADDRESS	;@0D021
	pop	ax	;@0D026
	call	SET_TEXT_EQUATE	;@0D027
	mov	bx, DATASIZE_TEXT	;@0D02A
	mov	cx, 1	;@0D02D
	call	ADD_SYMBOL_KIND_0B	;@0D030
	push	ax	;@0D033
	mov	ax, word ptr ds:[SYM_DATASIZE]	;@0D034
	call	far ptr HANDLE_ADDRESS	;@0D037
	pop	ax	;@0D03C
	call	SET_TEXT_EQUATE	;@0D03D
	mov	bx, MODEL_TEXT	;@0D040
	mov	cx, 1	;@0D043
	call	ADD_SYMBOL_KIND_0B	;@0D046
	push	ax	;@0D049
	mov	ax, word ptr ds:[SYM_MODEL]	;@0D04A
	call	far ptr HANDLE_ADDRESS	;@0D04D
	pop	ax	;@0D052
	jmp	SET_TEXT_EQUATE	;@0D053

; DIR_CODESEG: the CODESEG and .CODE directives.
DIR_CODESEG:	call	DIRECTIVE_START	;@0D056
	jne	DIR_FARDATA_SKIP	;@0D059
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0D05B
	jne	DIR_FARDATA_ERROR_2	;@0D060
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@0D062
	je	DIR_FARDATA_ERROR	;@0D067
	call	OPEN_CODESEG	;@0D069
	call	UPDATE_SEGMENT_EQUATES	;@0D06C
	jmp	END_OF_STATEMENT	;@0D06F

; DIR_STACK: the STACK and .STACK directives.
DIR_STACK:	call	DIRECTIVE_START	;@0D072
	jne	DIR_FARDATA_SKIP	;@0D075
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0D077
	jne	DIR_FARDATA_ERROR_2	;@0D07C
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@0D07E
	je	DIR_FARDATA_ERROR	;@0D083
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0D085
	je	@@1	;@0D08B
	call	CLOSE_SIMPLIFIED_SEGMENT	;@0D08D
@@1:	call	OPEN_STACKSEG	;@0D090
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0D093
	jne	@@2	;@0D099
	call	CLOSE_SIMPLIFIED_SEGMENT	;@0D09B
@@2:	call	UPDATE_SEGMENT_EQUATES	;@0D09E
	jmp	END_OF_STATEMENT	;@0D0A1

; DIR_FARDATA: the FARDATA and .FARDATA directives.
DIR_FARDATA:	call	DIRECTIVE_START	;@0D0A4
	jne	DIR_FARDATA_SKIP	;@0D0A7
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0D0A9
	jne	DIR_FARDATA_ERROR_2	;@0D0AE
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@0D0B0
	je	DIR_FARDATA_ERROR	;@0D0B5
	call	OPEN_FARDATA	;@0D0B7
	call	UPDATE_SEGMENT_EQUATES	;@0D0BA
	jmp	END_OF_STATEMENT	;@0D0BD
; DIR_FARDATA_ERROR: "Model must be specified first": the simplified segment directives with no
; MODEL yet.
DIR_FARDATA_ERROR:	mov	cx, 70h	;@0D0C0
	jmp	ERROR_REPORT	;@0D0C3
; DIR_FARDATA_ERROR_2: "Directive not allowed inside structure definition": the simplified segment
; directives inside a structure.
DIR_FARDATA_ERROR_2:	mov	cx, 49h	;@0D0C6
	jmp	ERROR_REPORT	;@0D0C9
; DIR_FARDATA_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START stops the directive: a jump island for
; the simplified segment directives.
DIR_FARDATA_SKIP:	jmp	SKIP_REST_OF_LINE	;@0D0CC

; DIR_UFARDATA: the UFARDATA and .FARDATA? directives.
DIR_UFARDATA:	call	DIRECTIVE_START	;@0D0CF
	jne	DIR_FARDATA_SKIP	;@0D0D2
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0D0D4
	jne	DIR_FARDATA_ERROR_2	;@0D0D9
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@0D0DB
	je	DIR_FARDATA_ERROR	;@0D0E0
	call	OPEN_UFARDATA	;@0D0E2
	call	UPDATE_SEGMENT_EQUATES	;@0D0E5
	jmp	END_OF_STATEMENT	;@0D0E8

; DIR_DATASEG: the DATASEG and .DATA directives.
DIR_DATASEG:	call	DIRECTIVE_START	;@0D0EB
	jne	DIR_FARDATA_SKIP	;@0D0EE
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0D0F0
	jne	DIR_FARDATA_ERROR_2	;@0D0F5
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@0D0F7
	je	DIR_FARDATA_ERROR	;@0D0FC
	call	OPEN_DATASEG	;@0D0FE
	call	UPDATE_SEGMENT_EQUATES	;@0D101
	jmp	END_OF_STATEMENT	;@0D104

; DIR_UDATASEG: the UDATASEG and .DATA? directives.
DIR_UDATASEG:	call	DIRECTIVE_START	;@0D107
	jne	DIR_FARDATA_SKIP	;@0D10A
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0D10C
	jne	DIR_FARDATA_ERROR_2	;@0D111
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@0D113
	je	DIR_FARDATA_ERROR	;@0D118
	call	OPEN_UDATASEG	;@0D11A
	call	UPDATE_SEGMENT_EQUATES	;@0D11D
	jmp	END_OF_STATEMENT	;@0D120

; DIR_CONST: the CONST and .CONST directives.
DIR_CONST:	call	DIRECTIVE_START	;@0D123
	jne	DIR_FARDATA_SKIP	;@0D126
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0D128
	jne	DIR_FARDATA_ERROR_2	;@0D12D
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@0D12F
	je	DIR_FARDATA_ERROR	;@0D134
	call	OPEN_CONST	;@0D136
	call	UPDATE_SEGMENT_EQUATES	;@0D139
	jmp	END_OF_STATEMENT	;@0D13C

; CLOSE_SIMPLIFIED_SEGMENT: end the segment a simplified directive opened ([SIMPLIFIED_SEG_DEPTH]).
CLOSE_SIMPLIFIED_SEGMENT:	cmp	byte ptr ds:[SIMPLIFIED_SEG_DEPTH], 0	;@0D13F
	je	@@1	;@0D144
	dec	byte ptr ds:[SIMPLIFIED_SEG_DEPTH]	;@0D146
	jmp	CLOSE_SEGMENT	;@0D14A
@@1:	ret	;@0D14D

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
OPEN_CODESEG:	call	CLOSE_SIMPLIFIED_SEGMENT	;@0D14E
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0D151
	jne	@@5	;@0D156
	call	NEXT_TOKEN	;@0D158
	jne	@@2	;@0D15B
	call	NOT_A_NAME	;@0D15D
	je	@@2	;@0D160
	add	si, 2	;@0D162
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 2	;@0D165
	jne	@@3	;@0D16A
	mov	cx, 8081h	;@0D16C
	call	ERROR_REPORT	;@0D16F
@@1:	mov	ax, word ptr ds:[SYM_TEXT_SEGMENT]	;@0D172
	mov	dx, ax	;@0D175
	jmp	short @@3	;@0D177
@@2:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 2	;@0D179
	je	@@1	;@0D17E
	mov	ax, word ptr ds:[SYM_TEXT_SEGMENT]	;@0D180
	call	FILE_SEGMENT_NAME	;@0D183
@@3:	mov	cx, word ptr ds:[SYM_CODE_CLASS]	;@0D186
	mov	bl, 48h	;@0D18A
	test	byte ptr ds:[MODE_FLAGS], 8	;@0D18C
	je	@@4	;@0D191
	and	bl, 1Fh	;@0D193
	or	bl, 0A0h	;@0D196
@@4:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 4	;@0D199
	je	@@6	;@0D19E
	mov	ax, dx	;@0D1A0
	mov	di, 2	;@0D1A2
	jmp	OPEN_IN_GROUP	;@0D1A5
@@5:	mov	ax, word ptr ds:[SYM_CODE_CLASS]	;@0D1A8
	mov	dx, ax	;@0D1AB
	xor	cx, cx	;@0D1AD
	mov	bl, 28h	;@0D1AF
@@6:	push	ax	;@0D1B1
	push	dx	;@0D1B2
	mov	ax, dx	;@0D1B3
	mov	di, 2	;@0D1B5
	call	OPEN_SIMPLIFIED_SEGMENT	;@0D1B8
	mov	ax, word ptr ds:[SYM_CODE]	;@0D1BB
	call	far ptr HANDLE_ADDRESS	;@0D1BE
	pop	ax	;@0D1C3
	push	ax	;@0D1C4
	call	SET_TEXT_EQUATE	;@0D1C5
	pop	dx	;@0D1C8
	pop	ax	;@0D1C9
	call	TERM_SYMBOL	;@0D1CA
	mov	cx, word ptr ds:[REGISTER_SYMBOLS+78]	;@0D1CD
	jmp	ASSUME_ITEM_VALUE	;@0D1D1
OPEN_STACKSEG:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0D1D4
	jne	@@5	;@0D1D9
	push	word ptr ds:[WARNING_FLAGS]	;@0D1DB
	and	word ptr ds:[WARNING_FLAGS], 0DFFFh	;@0D1DF
	mov	ax, word ptr ds:[SYM_STACK]	;@0D1E5
	mov	cx, ax	;@0D1E8
	mov	bl, 74h	;@0D1EA
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 40h	;@0D1EC
	mov	dx, offset OPEN_SIMPLIFIED_SEGMENT	;@0D1F1
	jne	@@1	;@0D1F4
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 80h	;@0D1F6
	jne	@@1	;@0D1FB
	mov	dx, offset OPEN_IN_GROUP	;@0D1FD
@@1:	mov	di, 3	;@0D200
	call	dx	;@0D203
	pop	word ptr ds:[WARNING_FLAGS]	;@0D205
	call	PARSE_OPERAND	;@0D209
	je	@@2	;@0D20C
	call	NEW_OPERAND	;@0D20E
@@2:	call	OPERAND_VALUE	;@0D211
	mov	dx, cx	;@0D214
	or	cx, ax	;@0D216
	jne	@@3	;@0D218
	mov	ax, 400h	;@0D21A
@@3:	sub	ax, word ptr ds:[LOCATION_COUNTER]	;@0D21D
	sbb	dx, word ptr ds:[LOCATION_COUNTER+2]	;@0D221
	jb	@@4	;@0D225
	add	word ptr ds:[LOCATION_COUNTER], ax	;@0D227
	adc	word ptr ds:[LOCATION_COUNTER+2], dx	;@0D22B
@@4:	ret	;@0D22F
@@5:	jmp	short WARN_TPASCAL_IGNORED	;@0D230
OPEN_FARDATA:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0D232
	jne	WARN_TPASCAL_IGNORED	;@0D237
	call	CLOSE_SIMPLIFIED_SEGMENT	;@0D239
	mov	ax, word ptr ds:[SYM_FAR_DATA]	;@0D23C
	mov	cx, ax	;@0D23F
	mov	di, word ptr ds:[SYM_FARDATA]	;@0D241
	jmp	short SIMPLIFIED_SEGMENT_NAME	;@0D245
OPEN_UFARDATA:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0D247
	jne	WARN_TPASCAL_IGNORED	;@0D24C
	call	CLOSE_SIMPLIFIED_SEGMENT	;@0D24E
	mov	ax, word ptr ds:[SYM_FAR_BSS]	;@0D251
	mov	cx, ax	;@0D254
	mov	di, word ptr ds:[SYM_FARDATA_UNINIT]	;@0D256

; SIMPLIFIED_SEGMENT_NAME: the end of FARDATA, UFARDATA and the TCHUGE data segment: AX the
; default segment name, CX its class, DI its @-equate (@fardata, @fardata?, @data); a name given
; on the line replaces AX; the equate DI is set to the name, then the segment is opened paragraph
; aligned, private (BL 60h, access DI 3) by OPEN_SIMPLIFIED_SEGMENT.
SIMPLIFIED_SEGMENT_NAME:	mov	bl, 60h	;@0D25A
	push	ax	;@0D25C
	push	bx	;@0D25D
	push	cx	;@0D25E
	push	di	;@0D25F
	call	NEXT_TOKEN	;@0D260
	pop	di	;@0D263
	pop	cx	;@0D264
	pop	bx	;@0D265
	pop	ax	;@0D266
	jne	@@1	;@0D267
	push	ax	;@0D269
	mov	ax, dx	;@0D26A
	call	NOT_A_NAME	;@0D26C
	pop	ax	;@0D26F
	je	@@1	;@0D270
	add	si, 2	;@0D272
	mov	ax, dx	;@0D275
@@1:	push	ax	;@0D277
	push	bx	;@0D278
	push	cx	;@0D279
	push	ax	;@0D27A
	mov	ax, di	;@0D27B
	call	far ptr HANDLE_ADDRESS	;@0D27D
	pop	ax	;@0D282
	call	SET_TEXT_EQUATE	;@0D283
	pop	cx	;@0D286
	pop	bx	;@0D287
	pop	ax	;@0D288
	mov	di, 3	;@0D289
	jmp	OPEN_SIMPLIFIED_SEGMENT	;@0D28C

; WARN_TPASCAL_IGNORED: "Directive ignored in Turbo Pascal model", in that model.
WARN_TPASCAL_IGNORED:	test	word ptr ds:[WARNING_FLAGS], 4000h	;@0D28F
	je	@@1	;@0D295
	mov	cx, 807Fh	;@0D297
	call	ERROR_REPORT	;@0D29A
@@1:	ret	;@0D29D

; OPEN_DATASEG: the DATASEG (.DATA) directive: close the open simplified segment, then _DATA of
; class DATA in DGROUP; in the TCHUGE model (MODEL_AND_LANGUAGE 80h) the module's own name_DATA
; outside DGROUP instead (OPEN_TCHUGE_DATASEG, 0D308h); in the Turbo Pascal model the segment DATA
; with no class.
OPEN_DATASEG:	call	CLOSE_SIMPLIFIED_SEGMENT	;@0D29E
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0D2A1
	jne	@@1	;@0D2A6
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 80h	;@0D2A8
	jne	OPEN_TCHUGE_DATASEG	;@0D2AD
	mov	ax, word ptr ds:[SYM_DATA_SEGMENT]	;@0D2AF
	mov	cx, word ptr ds:[SYM_DATA_CLASS]	;@0D2B2
	jmp	short OPEN_IN_DGROUP	;@0D2B6
@@1:	mov	bl, 48h	;@0D2B8
	mov	ax, word ptr ds:[SYM_DATA_CLASS]	;@0D2BA
	xor	cx, cx	;@0D2BD
	mov	di, 3	;@0D2BF
	jmp	short OPEN_SIMPLIFIED_SEGMENT	;@0D2C2

; OPEN_UDATASEG: see the comment at OPEN_CODESEG, above.
OPEN_UDATASEG:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0D2C4
	jne	WARN_TPASCAL_IGNORED	;@0D2C9
	call	CLOSE_SIMPLIFIED_SEGMENT	;@0D2CB
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 80h	;@0D2CE
	jne	OPEN_TCHUGE_DATASEG	;@0D2D3
	mov	ax, word ptr ds:[SYM_BSS_SEGMENT]	;@0D2D5
	mov	cx, word ptr ds:[SYM_BSS_CLASS]	;@0D2D8
	jmp	short OPEN_IN_DGROUP	;@0D2DC

; OPEN_CONST: the CONST directive: close the open simplified segment, then segment CONST of class
; DATA in DGROUP (warning class 2000h held off meanwhile); in the TCHUGE model the module's own
; name_DATA instead (OPEN_TCHUGE_DATASEG, 0D308h); ignored in the Turbo Pascal model.
OPEN_CONST:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0D2DE
	jne	WARN_TPASCAL_IGNORED	;@0D2E3
	call	CLOSE_SIMPLIFIED_SEGMENT	;@0D2E5
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 80h	;@0D2E8
	jne	OPEN_TCHUGE_DATASEG	;@0D2ED
	push	word ptr ds:[WARNING_FLAGS]	;@0D2EF
	and	word ptr ds:[WARNING_FLAGS], 0DFFFh	;@0D2F3
	mov	ax, word ptr ds:[SYM_CONST]	;@0D2F9
	mov	cx, word ptr ds:[SYM_DATA_CLASS]	;@0D2FC
	call	OPEN_IN_DGROUP	;@0D300
	pop	word ptr ds:[WARNING_FLAGS]	;@0D303
	ret	;@0D307

; OPEN_TCHUGE_DATASEG, OPEN_IN_DGROUP, OPEN_IN_GROUP: OPEN_TCHUGE_DATASEG: DATASEG, UDATASEG and
; CONST in the TCHUGE model (MODEL_AND_LANGUAGE 80h): the module's own segment name_DATA (from
; @FileName), or the name given, of class DATA, paragraph aligned and not in DGROUP, with @data
; set to it (through SIMPLIFIED_SEGMENT_NAME). OPEN_IN_DGROUP: the segment AX of class CX (_DATA,
; _BSS, CONST) word aligned public, dword aligned under .386, access DI 3, into OPEN_IN_GROUP.
; OPEN_IN_GROUP: add the segment AX to DGROUP, then open it with the caller's BL and DI
; (OPEN_SIMPLIFIED_SEGMENT); also used for the tiny model's code segment and the near STACK.
; (formerly OPEN_DATA_GROUP_SEGMENT).
OPEN_TCHUGE_DATASEG:	mov	ax, word ptr ds:[SYM_DATA_SEGMENT]	;@0D308
	call	FILE_SEGMENT_NAME	;@0D30B
	mov	ax, dx	;@0D30E
	mov	cx, word ptr ds:[SYM_DATA_CLASS]	;@0D310
	mov	di, word ptr ds:[SYM_DATA]	;@0D314
	jmp	SIMPLIFIED_SEGMENT_NAME	;@0D318
OPEN_IN_DGROUP:	mov	bl, 48h	;@0D31B
	test	word ptr ds:[MODE_FLAGS], 8	;@0D31D
	je	@@1	;@0D323
	and	bl, 1Fh	;@0D325
	or	bl, 0A0h	;@0D328
@@1:	mov	di, 3	;@0D32B
; OPEN_IN_GROUP: the simplified segment AX (attributes BL, @-symbol DI, class CX) added to
; DGROUP, then opened (OPEN_SIMPLIFIED_SEGMENT); the tiny model's code segment comes here too.
OPEN_IN_GROUP:	call	far ptr HANDLE_ADDRESS	;@0D32E
	push	ax	;@0D333
	push	bx	;@0D334
	push	cx	;@0D335
	push	di	;@0D336
	mov	ax, word ptr ds:[SYM_DGROUP]	;@0D337
	call	ADD_TO_GROUP	;@0D33A
	pop	di	;@0D33D
	pop	cx	;@0D33E
	pop	bx	;@0D33F
	pop	ax	;@0D340

; OPEN_SIMPLIFIED_SEGMENT: open the segment AX (STATEMENT_NAME_SYMBOL) of class CX for a
; simplified segment directive: an existing segment keeps its own attributes (SEGMENT_FIELDS); a
; new one gets the attribute byte BL (SEGMENT_ATTR_FLAGS) and the access word DI
; (SEGMENT_FRAME_ACCESS: 2 code, 3 data), with USE32 added (BL bit 0, DI bit 2) under .386 outside
; IDEAL mode (MODE_FLAGS 1000h). Counts SIMPLIFIED_SEG_DEPTH up, then goes on into the SEGMENT
; directive's open at DEFINE_AND_OPEN_SEGMENT. Adding to DGROUP is done before, by OPEN_IN_GROUP.
OPEN_SIMPLIFIED_SEGMENT:	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], ax	;@0D341
	mov	word ptr ds:[SEGMENT_CLASS_NAME], cx	;@0D344
	call	IS_SEGMENT	;@0D348
	jne	@@1	;@0D34B
	call	far ptr HANDLE_ADDRESS	;@0D34D
	call	SEGMENT_FIELDS	;@0D352
	mov	byte ptr ds:[SEGMENT_ATTR_FLAGS], cl	;@0D355
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], ax	;@0D359
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0FFh	;@0D35C
	jmp	short @@3	;@0D361
@@1:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0D363
	jne	@@2	;@0D369
	test	word ptr ds:[MODE_FLAGS], 8	;@0D36B
	je	@@2	;@0D371
	or	bl, 1	;@0D373
	or	di, 4	;@0D376
@@2:	mov	word ptr ds:[SEGMENT_CLASS_NAME], cx	;@0D379
	mov	byte ptr ds:[SEGMENT_ATTR_FLAGS], bl	;@0D37D
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], di	;@0D381
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0	;@0D385
@@3:	inc	byte ptr ds:[SIMPLIFIED_SEG_DEPTH]	;@0D38A
	jmp	DEFINE_AND_OPEN_SEGMENT	;@0D38E

; FILE_SEGMENT_NAME: DX = the symbol named by @FileName's text followed by the name of the symbol
; AX: name_TEXT for the far code models (OPEN_CODESEG), name_DATA for the TCHUGE data segment.
; (formerly CODE_SEGMENT_NAME).
FILE_SEGMENT_NAME:	push	ax	;@0D391
	mov	dx, word ptr ds:[SYM_FILENAME]	;@0D392
	call	NAME_SYMBOL	;@0D396
	mov	ax, dx	;@0D399
	call	far ptr HANDLE_ADDRESS	;@0D39B
	call	SYMBOL_NAME	;@0D3A0
	call	far ptr SMALL_ADDRESS_HANDLE	;@0D3A3
	call	far ptr SMALL_HANDLE_ADDRESS	;@0D3A8
	xor	bx, bx	;@0D3AD
	call	APPEND_STRING	;@0D3AF
	mov	bx, cx	;@0D3B2
	pop	ax	;@0D3B4
	call	far ptr HANDLE_ADDRESS	;@0D3B5
	call	SYMBOL_NAME	;@0D3BA
	call	APPEND_STRING	;@0D3BD
	jmp	FIND_OR_ADD_SYMBOL	;@0D3C0

; PROCESSOR_386, PROCESSOR_87, PROCESSOR_86: the P386/P486 (with their 32-bit registers made
; known), P8087/PNO87, and P186/P286 directives' common parts, into SET_PROCESSOR.
PROCESSOR_386:	mov	dx, ax	;@0D3C3
	call	DIRECTIVE_START	;@0D3C5
	jne	TOKENIZE_REST_JUMP	;@0D3C8
	mov	byte ptr ds:[USED_386], 0FFh	;@0D3CA
	push	dx	;@0D3CF
	call	ASSUME_NOTHING_FS_GS	;@0D3D0
	pop	dx	;@0D3D3
	jmp	short SET_CPU	;@0D3D4

; SELECT_COPROCESSOR: P287 (BX 4) and P387 (BX 8): when the processor bit BX (286, 386) is clear
; in MODE_FLAGS, warning "Auxiliary processor incompatible with main processor"; the coprocessor
; is set either way (SET_COPROCESSOR). P8087 and PNO87 go through PROCESSOR_87, below, without the
; check.
SELECT_COPROCESSOR:	mov	dx, ax	;@0D3D6
	push	bx	;@0D3D8
	call	DIRECTIVE_START	;@0D3D9
	pop	bx	;@0D3DC
	jne	TOKENIZE_REST_JUMP	;@0D3DD
	test	word ptr ds:[MODE_FLAGS], bx	;@0D3DF
	jne	SET_COPROCESSOR	;@0D3E3
	push	dx	;@0D3E5
	mov	cx, 808Dh	;@0D3E6
	call	ERROR_REPORT	;@0D3E9
	pop	dx	;@0D3EC
	jmp	short SET_COPROCESSOR	;@0D3ED
PROCESSOR_87:	mov	dx, ax	;@0D3EF
	call	DIRECTIVE_START	;@0D3F1
	jne	TOKENIZE_REST_JUMP	;@0D3F4

; SET_COPROCESSOR, SET_CPU: the processor flags at [517Ch] (MODE_FLAGS) given DX, into
; SET_PROCESSOR: SET_COPROCESSOR replaces the coprocessor bits (0D00h: 100h 8087, 500h 287, 0D00h
; 387, 0 none); SET_CPU replaces the processor bits (2 186, 4 286, 8 386, 10h 486, 80h protected
; mode) together with the coprocessor bits, so P8086/P186 also select the 8087, P286 the 287 and
; P386/P486 the 387.
SET_COPROCESSOR:	mov	ax, word ptr ds:[MODE_FLAGS]	;@0D3F6
	and	ax, 0F2FFh	;@0D3F9
	jmp	short SET_PROCESSOR	;@0D3FC
PROCESSOR_86:	mov	dx, ax	;@0D3FE
	call	DIRECTIVE_START	;@0D400
	jne	TOKENIZE_REST_JUMP	;@0D403
SET_CPU:	mov	ax, word ptr ds:[MODE_FLAGS]	;@0D405
	and	ax, 0F261h	;@0D408
; SET_PROCESSOR: [MODE_FLAGS] := AX (the kept bits) or DX; @Cpu updated (SET_CPU_EQUATE) and @WordSize
; set to 2, or 4 under .386.
SET_PROCESSOR:	or	ax, dx	;@0D40B
	mov	word ptr ds:[MODE_FLAGS], ax	;@0D40D
	call	SET_CPU_EQUATE	;@0D410
	test	word ptr ds:[MODE_FLAGS], 8	;@0D413
	mov	bx, WORDSIZE_TEXT	;@0D419
	mov	byte ptr [bx], 32h	;@0D41C
	je	@@1	;@0D41F
	mov	byte ptr [bx], 34h	;@0D421
@@1:	mov	cx, 1	;@0D424
	call	ADD_SYMBOL_KIND_0B	;@0D427
	push	ax	;@0D42A
	mov	ax, word ptr ds:[SYM_WORDSIZE]	;@0D42B
	call	far ptr HANDLE_ADDRESS	;@0D42E
	pop	ax	;@0D433
	call	SET_TEXT_EQUATE	;@0D434
	jmp	END_OF_STATEMENT	;@0D437
; TOKENIZE_REST_JUMP: SKIP_REST_OF_LINE when DIRECTIVE_START stops the directive: a jump island for
; the processor, WARN, NOWARN, MASM51 and NOMASM51 directives.
TOKENIZE_REST_JUMP:	jmp	SKIP_REST_OF_LINE	;@0D43A

; DIR_P8086: the P8086 and .8086 directives.
DIR_P8086:	mov	ax, 100h	;@0D43D
	jmp	PROCESSOR_86	;@0D440

; DIR_P186: the P186 and .186 directives.
DIR_P186:	mov	ax, 102h	;@0D442
	jmp	PROCESSOR_86	;@0D445

; DIR_P286N: the P286N, .286 and .286C directives.
DIR_P286N:	mov	ax, 506h	;@0D447
	jmp	PROCESSOR_86	;@0D44A

; DIR_P286: the P286 and .286P directives.
DIR_P286:	mov	ax, 586h	;@0D44C
	jmp	PROCESSOR_86	;@0D44F

; DIR_P386N: the P386N, .386 and .386C directives.
DIR_P386N:	mov	ax, 0D0Eh	;@0D451
	jmp	PROCESSOR_386	;@0D454

; DIR_P386: the P386 and .386P directives.
DIR_P386:	mov	ax, 0D8Eh	;@0D457
	jmp	PROCESSOR_386	;@0D45A

; DIR_P486N: the P486N, .486 and .486C directives.
DIR_P486N:	mov	ax, 0D1Eh	;@0D45D
	jmp	PROCESSOR_386	;@0D460

; DIR_P486: the P486 and .486P directives.
DIR_P486:	mov	ax, 0D9Eh	;@0D463
	jmp	PROCESSOR_386	;@0D466

; DIR_PNO87: the PNO87 directive.
DIR_PNO87:	xor	ax, ax	;@0D469
	jmp	PROCESSOR_87	;@0D46B

; DIR_P8087: the P8087 and .8087 directives.
DIR_P8087:	mov	ax, 100h	;@0D46D
	jmp	PROCESSOR_87	;@0D470

; DIR_P287: the P287 and .287 directives.
DIR_P287:	mov	ax, 500h	;@0D473
	mov	bx, 4	;@0D476
	jmp	SELECT_COPROCESSOR	;@0D479

; DIR_P387: the P387 and .387 directives.
DIR_P387:	mov	ax, 0D00h	;@0D47C
	mov	bx, 8	;@0D47F
	jmp	SELECT_COPROCESSOR	;@0D482

; DIR_WARN: the WARN directive.
DIR_WARN:	call	DIRECTIVE_START	;@0D485
	jne	TOKENIZE_REST_JUMP	;@0D488
	call	WARNING_CLASS	;@0D48A
	or	word ptr ds:[WARNING_FLAGS], ax	;@0D48D
	jmp	END_OF_STATEMENT	;@0D491

; DIR_NOWARN: the NOWARN directive.
DIR_NOWARN:	call	DIRECTIVE_START	;@0D494
	jne	TOKENIZE_REST_JUMP	;@0D497
	call	WARNING_CLASS	;@0D499
	not	ax	;@0D49C
	and	word ptr ds:[WARNING_FLAGS], ax	;@0D49E
	jmp	END_OF_STATEMENT	;@0D4A2

; DIR_MASM51: the MASM51 directive.
DIR_MASM51:	call	DIRECTIVE_START	;@0D4A5
	jne	TOKENIZE_REST_JUMP	;@0D4A8
	and	word ptr ds:[MODE_FLAGS], 0BFFFh	;@0D4AA
	call	SELECT_DISPATCHER	;@0D4B0
	jmp	END_OF_STATEMENT	;@0D4B3

; DIR_NOMASM51: the NOMASM51 directive.
DIR_NOMASM51:	call	DIRECTIVE_START	;@0D4B6
	je	@@1	;@0D4B9
	jmp	TOKENIZE_REST_JUMP	;@0D4BB
@@1:	or	word ptr ds:[MODE_FLAGS], 4000h	;@0D4BE
	call	SELECT_DISPATCHER	;@0D4C4
	jmp	END_OF_STATEMENT	;@0D4C7

; DIR_MULTERRS: the MULTERRS directive.
DIR_MULTERRS:	call	DIRECTIVE_START	;@0D4CA
	jne	DIR_QUIRKS_SKIP	;@0D4CD
	or	word ptr ds:[MODE_FLAGS], 200h	;@0D4CF
	jmp	END_OF_STATEMENT	;@0D4D5

; DIR_NOMULTERRS: the NOMULTERRS directive.
DIR_NOMULTERRS:	call	DIRECTIVE_START	;@0D4D8
	jne	DIR_QUIRKS_SKIP	;@0D4DB
	and	word ptr ds:[MODE_FLAGS], 0FDFFh	;@0D4DD
	jmp	END_OF_STATEMENT	;@0D4E3

; DIR_EMUL: the EMUL directive.
DIR_EMUL:	call	DIRECTIVE_START	;@0D4E6
	jne	DIR_QUIRKS_SKIP	;@0D4E9
	or	word ptr ds:[MODE_FLAGS], 40h	;@0D4EB
	jmp	END_OF_STATEMENT	;@0D4F0

; DIR_NOEMUL: the NOEMUL directive.
DIR_NOEMUL:	call	DIRECTIVE_START	;@0D4F3
	jne	DIR_QUIRKS_SKIP	;@0D4F6
	and	word ptr ds:[MODE_FLAGS], -41h	;@0D4F8
	jmp	END_OF_STATEMENT	;@0D4FD

; DIR_IDEAL: the IDEAL directive.
DIR_IDEAL:	call	DIRECTIVE_START	;@0D500
	jne	DIR_QUIRKS_SKIP	;@0D503
	or	word ptr ds:[MODE_FLAGS], 0B000h	;@0D505
	call	SELECT_DISPATCHER	;@0D50B
	jmp	END_OF_STATEMENT	;@0D50E
	jmp	SKIP_REST_OF_LINE	;@0D511

; DIR_MASM: the MASM directive.
DIR_MASM:	call	DIRECTIVE_START	;@0D514
	jne	DIR_QUIRKS_SKIP	;@0D517
	and	word ptr ds:[MODE_FLAGS], 6FFFh	;@0D519
	or	word ptr ds:[MODE_FLAGS], 2000h	;@0D51F
	call	SELECT_DISPATCHER	;@0D525
	jmp	END_OF_STATEMENT	;@0D528

; DIR_QUIRKS: the QUIRKS directive.
DIR_QUIRKS:	call	DIRECTIVE_START	;@0D52B
	jne	DIR_QUIRKS_SKIP	;@0D52E
	and	word ptr ds:[MODE_FLAGS], 4FFFh	;@0D530
	call	SELECT_DISPATCHER	;@0D536
	jmp	END_OF_STATEMENT	;@0D539
; DIR_QUIRKS_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START stops the directive: a jump island for
; the mode directives (IDEAL, MASM, QUIRKS, JUMPS ...).
DIR_QUIRKS_SKIP:	jmp	SKIP_REST_OF_LINE	;@0D53C

; DIR_JUMPS: the JUMPS directive.
DIR_JUMPS:	call	DIRECTIVE_START	;@0D53F
	jne	DIR_QUIRKS_SKIP	;@0D542
	or	word ptr ds:[MODE_FLAGS], 1	;@0D544
	jmp	END_OF_STATEMENT	;@0D549

; DIR_NOJUMPS: the NOJUMPS directive.
DIR_NOJUMPS:	call	DIRECTIVE_START	;@0D54C
	jne	DIR_QUIRKS_SKIP	;@0D54F
	and	word ptr ds:[MODE_FLAGS], -2	;@0D551
	jmp	END_OF_STATEMENT	;@0D556

; DIR_SMART: the SMART directive.
DIR_SMART:	call	DIRECTIVE_START	;@0D559
	jne	DIR_QUIRKS_SKIP	;@0D55C
	or	word ptr ds:[MODE_FLAGS], 20h	;@0D55E
	jmp	END_OF_STATEMENT	;@0D563

; DIR_NOSMART: the NOSMART directive.
DIR_NOSMART:	call	DIRECTIVE_START	;@0D566
	jne	DIR_QUIRKS_SKIP	;@0D569
	and	word ptr ds:[MODE_FLAGS], -21h	;@0D56B
	jmp	END_OF_STATEMENT	;@0D570

; DIR_LOCALS: the LOCALS directive.
DIR_LOCALS:	call	DIRECTIVE_START	;@0D573
	jne	DIR_QUIRKS_SKIP	;@0D576
	or	word ptr ds:[MODE_FLAGS], 8000h	;@0D578
	call	NEXT_TOKEN	;@0D57E
	jne	@@2	;@0D581
	mov	ax, dx	;@0D583
	call	NOT_A_NAME	;@0D585
	je	@@1	;@0D588
	add	si, 2	;@0D58A
	call	far ptr HANDLE_ADDRESS	;@0D58D
	call	SYMBOL_NAME	;@0D592
	cmp	cl, 2	;@0D595
	jne	@@1	;@0D598
	mov	ax, word ptr es:[di]	;@0D59A
	mov	word ptr ds:[LOCAL_PREFIX], ax	;@0D59D
	jmp	END_OF_STATEMENT	;@0D5A0
@@1:	mov	cx, 29h	;@0D5A3
	call	ERROR_REPORT	;@0D5A6
@@2:	jmp	END_OF_STATEMENT	;@0D5A9

; DIR_NOLOCALS: the NOLOCALS directive.
DIR_NOLOCALS:	call	DIRECTIVE_START	;@0D5AC
	jne	DIR_QUIRKS_SKIP	;@0D5AF
	and	word ptr ds:[MODE_FLAGS], 7FFFh	;@0D5B1
	jmp	END_OF_STATEMENT	;@0D5B7

; DIR_PCT_OUT: the %OUT directive.
DIR_PCT_OUT:	call	DIRECTIVE_START	;@0D5BA
	jne	@@1	;@0D5BD
	call	RESTART_STATEMENT	;@0D5BF
	call	REST_OF_LINE	;@0D5C2
	jmp	short OUT_TEXT	;@0D5C5
@@1:	ret	;@0D5C7

; DIR_DISPLAY: the DISPLAY directive.
DIR_DISPLAY:	call	DIRECTIVE_START	;@0D5C8
	jne	ERROR_NEED_QUOTED_2_SKIP	;@0D5CB
	call	NEXT_TOKEN	;@0D5CD
	jne	ERROR_NEED_QUOTED_2	;@0D5D0
	call	NOT_A_NAME_2	;@0D5D2
	jne	ERROR_NEED_QUOTED_2	;@0D5D5
	add	si, 2	;@0D5D7
	call	far ptr HANDLE_ADDRESS	;@0D5DA
	call	SYMBOL_NAME	;@0D5DF
	xor	ah, ah	;@0D5E2
	call	NUMBER_VALUE	;@0D5E4

; OUT_TEXT: the end of %OUT and DISPLAY: the text at BX (CX bytes), zero-terminated, written to
; the screen (WRITE_OUT_LINE_NEAR); skipped when PASS_FLAGS bit 0 or 1 is set, so it appears in
; one pass only.
OUT_TEXT:	test	byte ptr ds:[PASS_FLAGS], 3	;@0D5E7
	jne	ERROR_NEED_QUOTED_2_SKIP	;@0D5EC
	push	si	;@0D5EE
	mov	si, bx	;@0D5EF
	add	si, cx	;@0D5F1
	mov	byte ptr [si], 0	;@0D5F3
	mov	di, cx	;@0D5F6
	inc	di	;@0D5F8
	call	WRITE_OUT_LINE_NEAR	;@0D5F9
	pop	si	;@0D5FC
	jmp	END_OF_STATEMENT	;@0D5FD

; ERROR_NEED_QUOTED_2: "Need quoted string" (another copy).
ERROR_NEED_QUOTED_2:	mov	cx, 7Ch	;@0D600
	call	ERROR_REPORT	;@0D603
	jmp	END_OF_STATEMENT	;@0D606

; ERROR_NEED_QUOTED_2_SKIP: skip the rest of the line: a jump island placed after ERROR_NEED_QUOTED_2.
ERROR_NEED_QUOTED_2_SKIP:	jmp	SKIP_REST_OF_LINE	;@0D609

; DIR_RADIX: the RADIX and .RADIX directives.
DIR_RADIX:	call	DIRECTIVE_START	;@0D60C
	jne	ERROR_NEED_QUOTED_2_SKIP	;@0D60F
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], 0F0h	;@0D611
	call	PARSE_VALUE	;@0D616
	and	cx, cx	;@0D619
	jne	@@2	;@0D61B
	cmp	ax, 11h	;@0D61D
	jae	@@2	;@0D620
	cmp	al, 10h	;@0D622
	je	@@1	;@0D624
	cmp	al, 0Ah	;@0D626
	je	@@1	;@0D628
	cmp	al, 8	;@0D62A
	je	@@1	;@0D62C
	cmp	al, 2	;@0D62E
	jne	@@2	;@0D630
@@1:	dec	al	;@0D632
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], al	;@0D634
	jmp	END_OF_STATEMENT	;@0D638
@@2:	mov	cx, 3Ah	;@0D63B
	call	ERROR_REPORT	;@0D63E
	jmp	END_OF_STATEMENT	;@0D641

; DIR_COMMENT: the COMMENT directive.
DIR_COMMENT:	call	RESTART_STATEMENT	;@0D644
	call	COMMENT_DELIMITER	;@0D647
	jcxz	@@3	;@0D64A
	mov	al, byte ptr [bx]	;@0D64C
	inc	bx	;@0D64E
	dec	cx	;@0D64F
@@1:	and	cx, cx	;@0D650
	jne	@@2	;@0D652
	push	ax	;@0D654
	call	NEXT_LINE	;@0D655
	pop	ax	;@0D658
	push	ax	;@0D659
	call	COMMENT_DELIMITER	;@0D65A
	pop	ax	;@0D65D
	jmp	@@1	;@0D65E
@@2:	cmp	al, byte ptr [bx]	;@0D660
	je	@@3	;@0D662
	inc	bx	;@0D664
	dec	cx	;@0D665
	jmp	@@1	;@0D666
@@3:	ret	;@0D668

; DIR_ALIGN: the ALIGN directive.
DIR_ALIGN:	call	DIRECTIVE_START	;@0D669
	jne	TOKENIZE_REST_JUMP_2	;@0D66C
	call	PARSE_OPERAND	;@0D66E
	jne	@@1	;@0D671
	call	OPERAND_VALUE	;@0D673
	jcxz	ALIGN_TO	;@0D676
@@1:	test	word ptr ds:[MODE_FLAGS], 8	;@0D678
	mov	ax, 4	;@0D67E
	jne	ALIGN_TO	;@0D681
	mov	ax, 2	;@0D683
; ALIGN_TO: ALIGN and EVEN with the alignment AX: inside a structure "Directive not allowed inside
; structure definition", outside a segment "Code or data emission to undeclared segment"; AX 0 or
; not a power of two: warning "Segment alignment not strict enough" and no padding; otherwise CX =
; AX-1, BL = log2 AX, and ALIGN_BY_SEGMENT checks the segment's own alignment and pads the location
; counter to a multiple of AX (NOPs when the segment's SEG_USED flag is set, zero bytes otherwise).
ALIGN_TO:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0D686
	jne	ERROR_ALIGN_IN_STRUC	;@0D68B
	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@0D68D
	jcxz	ERROR_NO_SEGMENT_ALIGN	;@0D691
	push	ax	;@0D693
	mov	ax, cx	;@0D694
	call	far ptr HANDLE_ADDRESS	;@0D696
	pop	ax	;@0D69B
	mov	cx, ax	;@0D69C
	dec	cx	;@0D69E
	xor	bx, bx	;@0D69F
@@1:	shr	ax, 1	;@0D6A1
	jb	ALIGN_BY_SEGMENT	;@0D6A3
	inc	bl	;@0D6A5
	cmp	bl, 10h	;@0D6A7
	jne	@@1	;@0D6AA
; WARN_ALIGNMENT: "Segment alignment not strict enough", when that warning is on ([WARNING_FLAGS]
; bit 1).
WARN_ALIGNMENT:	test	word ptr ds:[WARNING_FLAGS], 2	;@0D6AC
	jne	@@1	;@0D6B2
	ret	;@0D6B4
@@1:	mov	cx, 8059h	;@0D6B5
	jmp	ERROR_REPORT	;@0D6B8

; ALIGN_BY_SEGMENT: ALIGN_TO's next step: AX left nonzero (the alignment not a power of two) gives
; the warning; else the mask CX is pushed and the segment check is chosen by BL, log2 of the
; alignment asked for, from ALIGN_CHECK_HANDLERS (the table at 1FEEh: ALIGN 1, 2, 4, 8, 16),
; ALIGN_CHECK_PARA for BL 5 and up.
ALIGN_BY_SEGMENT:	and	ax, ax	;@0D6BB
	jne	WARN_ALIGNMENT	;@0D6BD
	push	cx	;@0D6BF
	cmp	bl, 5	;@0D6C0
	jae	ALIGN_CHECK_PARA	;@0D6C3
	shl	bx, 1	;@0D6C5
	jmp	word ptr [bx+ALIGN_CHECK_HANDLERS]	;@0D6C7
; ERROR_NO_SEGMENT_ALIGN: "Code or data emission to undeclared segment" (ALIGN, EVEN, EVENDATA with no
; segment open).
ERROR_NO_SEGMENT_ALIGN:	mov	cx, 30h	;@0D6CB
	jmp	short ERROR_REPORT_END	;@0D6CE

; ERROR_NO_SEGMENT_ALIGN, ERROR_ALIGN_IN_STRUC, ERROR_REPORT_END: ALIGN and EVEN's errors "Code or
; data emission to undeclared segment" and "Directive not allowed inside structure definition".
ERROR_ALIGN_IN_STRUC:	mov	cx, 49h	;@0D6D0
; ERROR_REPORT_END: ERROR_REPORT of CX, then END_OF_STATEMENT.
ERROR_REPORT_END:	call	ERROR_REPORT	;@0D6D3
	jmp	END_OF_STATEMENT	;@0D6D6
; TOKENIZE_REST_JUMP_2: SKIP_REST_OF_LINE when DIRECTIVE_START stops the directive: a jump island
; for ALIGN, EVEN and EVENDATA.
TOKENIZE_REST_JUMP_2:	jmp	SKIP_REST_OF_LINE	;@0D6D9

; ALIGN_CHECK_NONE: ALIGN 1 (table entry 0): nothing to check or pad; the mask is popped and the
; statement ends.
ALIGN_CHECK_NONE:	pop	cx	;@0D6DC
; END_STATEMENT_JUMP: END_OF_STATEMENT: ALIGN's exit once the location is aligned.
END_STATEMENT_JUMP:	jmp	END_OF_STATEMENT	;@0D6DD

; ALIGN_CHECK_BYTE, ALIGN_CHECK_WORD, ALIGN_CHECK_DWORD, ALIGN_CHECK_PARA, ALIGN_CHECK: ALIGN's
; warning "Segment alignment not strict enough" when the segment's own alignment is weaker than
; asked for (ALIGN 2 in a byte aligned segment, ALIGN 4 in a byte or word one, ALIGN 8 or 16 in
; one up to dword, ALIGN 32 and more in one up to paragraph); then the mask CX popped and the
; location counter padded until it is a multiple: zero bytes when the segment's SEG_USED flag is
; clear, else 87h DBh (XCHG BX,BX) while two bytes or more remain and 90h (NOP) for the last.
ALIGN_CHECK_BYTE:	call	SEGMENT_BYTE_ALIGNED	;@0D6E0
	jmp	short ALIGN_CHECK	;@0D6E3
ALIGN_CHECK_WORD:	call	SEGMENT_WORD_ALIGNED	;@0D6E5
	jmp	short ALIGN_CHECK	;@0D6E8
ALIGN_CHECK_DWORD:	call	SEGMENT_DWORD_ALIGNED	;@0D6EA
	jmp	short ALIGN_CHECK	;@0D6ED
; ALIGN_CHECK_PARA: an alignment of 16 or more checked against a paragraph
; aligned segment (SEGMENT_PARA_ALIGNED).
ALIGN_CHECK_PARA:	call	SEGMENT_PARA_ALIGNED	;@0D6EF
; ALIGN_CHECK: WARN_ALIGNMENT unless the segment check passed, then the
; location padded to the mask CX: NOPs (87h DBh, 90h) in a code segment, else zero bytes.
ALIGN_CHECK:	jne	@@1	;@0D6F2
	call	WARN_ALIGNMENT	;@0D6F4
@@1:	pop	cx	;@0D6F7
@@2:	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0D6F8
	test	ax, cx	;@0D6FB
	je	END_STATEMENT_JUMP	;@0D6FD
	push	ax	;@0D6FF
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0D700
	call	far ptr HANDLE_ADDRESS	;@0D703
	call	SEGMENT_USED	;@0D708
	pop	ax	;@0D70B
	jne	@@4	;@0D70C
	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@0D70E
	jne	@@3	;@0D713
	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0D715
@@3:	push	cx	;@0D71A
	xor	cl, cl	;@0D71B
	call	EMIT_OPCODE	;@0D71D
	pop	cx	;@0D720
	jmp	@@2	;@0D721
@@4:	inc	ax	;@0D723
	test	ax, cx	;@0D724
	je	@@5	;@0D726
	push	cx	;@0D728
	mov	cl, 87h	;@0D729
	call	EMIT_OPCODE_CL	;@0D72B
	mov	cl, 0DBh	;@0D72E
	call	EMIT_OPCODE_CL	;@0D730
	pop	cx	;@0D733
	jmp	@@2	;@0D734
@@5:	push	cx	;@0D736
	mov	cl, 90h	;@0D737
	call	EMIT_OPCODE_CL	;@0D739
	pop	cx	;@0D73C
	jmp	@@2	;@0D73D

; DIR_EVEN: the EVEN directive.
DIR_EVEN:	call	DIRECTIVE_START	;@0D73F
	jne	TOKENIZE_REST_JUMP_2	;@0D742
	mov	ax, 2	;@0D744
	jmp	ALIGN_TO	;@0D747

; DIR_EVENDATA: the EVENDATA directive.
DIR_EVENDATA:	call	DIRECTIVE_START	;@0D74A
	jne	TOKENIZE_REST_JUMP_2	;@0D74D
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0D74F
	je	@@1	;@0D754
	jmp	ERROR_ALIGN_IN_STRUC	;@0D756
@@1:	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@0D759
	jcxz	@@3	;@0D75D
	test	byte ptr ds:[LOCATION_COUNTER], 1	;@0D75F
	je	@@2	;@0D764
	mov	ax, 1	;@0D766
	call	RESERVE_BYTES	;@0D769
@@2:	jmp	END_OF_STATEMENT	;@0D76C
@@3:	jmp	ERROR_NO_SEGMENT_ALIGN	;@0D76F

; DIR_EXITM: the EXITM directive.
DIR_EXITM:	call	DIRECTIVE_START	;@0D772
	jne	DIR_NAME_SKIP	;@0D775
	push	si	;@0D777
	call	far ptr END_MACRO_SOURCE	;@0D778
	pop	si	;@0D77D
	jmp	END_OF_STATEMENT	;@0D77E

; DIR_ENDM: the ENDM directive met outside a macro or repeat block: "Can't use this outside
; macro".
DIR_ENDM:	call	DIRECTIVE_START	;@0D781
	jne	DIR_NAME_SKIP	;@0D784
	mov	cx, 28h	;@0D786
	call	ERROR_REPORT	;@0D789
	jmp	END_OF_STATEMENT	;@0D78C

; DIR_NAME: the NAME directive: the module name, noted (NOTE_MODULE) only in IDEAL mode
; (MODE_FLAGS 1000h) and ignored in MASM mode; no name: "Missing module name".
DIR_NAME:	call	DIRECTIVE_START	;@0D78F
	jne	DIR_NAME_SKIP	;@0D792
	call	NEXT_TOKEN	;@0D794
	jne	@@2	;@0D797
	mov	ax, dx	;@0D799
	call	NOT_A_NAME	;@0D79B
	je	@@2	;@0D79E
	add	si, 2	;@0D7A0
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0D7A3
	je	@@1	;@0D7A9
	call	far ptr HANDLE_ADDRESS	;@0D7AB
	call	SYMBOL_NAME	;@0D7B0
	call	NOTE_MODULE	;@0D7B3
@@1:	jmp	END_OF_STATEMENT	;@0D7B6
@@2:	mov	cx, 74h	;@0D7B9
	call	ERROR_REPORT	;@0D7BC
	jmp	END_OF_STATEMENT	;@0D7BF
; DIR_NAME_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START stops the directive: a jump island for
; NAME, ORG and the directives before them.
DIR_NAME_SKIP:	jmp	SKIP_REST_OF_LINE	;@0D7C2

; DIR_ORG: the ORG directive.
DIR_ORG:	call	DIRECTIVE_START	;@0D7C5
	jne	DIR_NAME_SKIP	;@0D7C8
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0D7CA
	je	@@1	;@0D7CF
	mov	cx, 49h	;@0D7D1
	jmp	ERROR_REPORT	;@0D7D4
@@1:	call	PARSE_OPERAND	;@0D7D7
	jne	@@2	;@0D7DA
	call	ORG_ADDRESS	;@0D7DC
	mov	dx, cx	;@0D7DF
	call	SET_LOCATION	;@0D7E1
	jmp	END_OF_STATEMENT	;@0D7E4
@@2:	mov	cx, 2	;@0D7E7
	jmp	ERROR_REPORT	;@0D7EA

; DIR_ERR: the .ERR and ERR directives.
DIR_ERR:	call	DIRECTIVE_START	;@0D7ED
	jne	DIR_NAME_SKIP	;@0D7F0

; USER_ERROR: "User generated error" (the ERR and .ERR directives).
USER_ERROR:	mov	cx, 3Bh	;@0D7F2
	call	ERROR_REPORT	;@0D7F5
	jmp	END_OF_STATEMENT	;@0D7F8

; DIR_ERRIF: the .ERRNZ and ERRIF directives.
DIR_ERRIF:	call	DIRECTIVE_START	;@0D7FB
	jne	DIR_ERRIFDEF_SKIP	;@0D7FE
	call	IF_VALUE	;@0D800
	jne	USER_ERROR	;@0D803
	jmp	END_OF_STATEMENT	;@0D805

; DIR_ERRIFE: the .ERRE and ERRIFE directives.
DIR_ERRIFE:	call	DIRECTIVE_START	;@0D808
	jne	DIR_ERRIFDEF_SKIP	;@0D80B
	call	IF_VALUE	;@0D80D
	je	USER_ERROR	;@0D810
	jmp	END_OF_STATEMENT	;@0D812

; DIR_ERRIF1: the .ERR1 and ERRIF1 directives.
DIR_ERRIF1:	call	DIRECTIVE_START	;@0D815
	jne	DIR_ERRIFDEF_SKIP	;@0D818
	test	byte ptr ds:[PASS_FLAGS], 8	;@0D81A
	je	USER_ERROR	;@0D81F
	jmp	END_OF_STATEMENT	;@0D821

; DIR_ERRIF2: the .ERR2 and ERRIF2 directives: "User generated error" when PASS_FLAGS bit 3 is set
; (not the first pass, as in IF1); in the first pass another pass is asked for
; (ANOTHER_PASS_NEEDED) while passes are left, or with none left the warning "Pass-dependent
; construction encountered" (warning class 10h).
DIR_ERRIF2:	call	DIRECTIVE_START	;@0D824
	jne	DIR_ERRIFDEF_SKIP	;@0D827
	test	byte ptr ds:[PASS_FLAGS], 8	;@0D829
	jne	USER_ERROR	;@0D82E
	cmp	word ptr ds:[PASSES_LEFT], 0	;@0D830
	je	@@1	;@0D835
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED], 0FFh	;@0D837
	jmp	short @@2	;@0D83C
@@1:	test	word ptr ds:[WARNING_FLAGS], 10h	;@0D83E
	je	@@2	;@0D844
	mov	cx, 805Ch	;@0D846
	call	ERROR_REPORT	;@0D849
@@2:	jmp	END_OF_STATEMENT	;@0D84C

; DIR_ERRIFDEF: the .ERRDEF and ERRIFDEF directives.
DIR_ERRIFDEF:	call	DIRECTIVE_START	;@0D84F
	jne	DIR_ERRIFDEF_SKIP	;@0D852
	call	IS_DEFINED_NAME	;@0D854
	je	@@1	;@0D857
	jmp	USER_ERROR	;@0D859
@@1:	jmp	END_OF_STATEMENT	;@0D85B
; DIR_ERRIFDEF_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START stops the directive: a jump island for
; the .ERR directives.
DIR_ERRIFDEF_SKIP:	jmp	SKIP_REST_OF_LINE	;@0D85E

; DIR_ERRIFNDEF: the .ERRNDEF and ERRIFNDEF directives.
DIR_ERRIFNDEF:	call	DIRECTIVE_START	;@0D861
	jne	DIR_ERRIFDEF_SKIP	;@0D864
	call	IS_DEFINED_NAME	;@0D866
	jne	@@1	;@0D869
	jmp	USER_ERROR	;@0D86B
@@1:	jmp	END_OF_STATEMENT	;@0D86D

; DIR_ERRIFDIF: the .ERRDIF and ERRIFDIF directives.
DIR_ERRIFDIF:	call	DIRECTIVE_START	;@0D870
	jne	DIR_ERRIFIDN_RET	;@0D873
	call	COMPARE_TEXT_ARGS	;@0D875
	je	@@1	;@0D878
	jmp	USER_ERROR	;@0D87A
@@1:	jmp	END_OF_STATEMENT	;@0D87D

; DIR_ERRIFIDN: the .ERRIDN and ERRIFIDN directives.
DIR_ERRIFIDN:	call	DIRECTIVE_START	;@0D880
	jne	DIR_ERRIFIDN_RET	;@0D883
	call	COMPARE_TEXT_ARGS	;@0D885
	jne	@@1	;@0D888
	jmp	USER_ERROR	;@0D88A
@@1:	jmp	END_OF_STATEMENT	;@0D88D
; DIR_ERRIFIDN_RET: a plain return when DIRECTIVE_START stops the directive (no
; SKIP_REST_OF_LINE): for the text-comparing .ERR directives and those after them (inferred).
DIR_ERRIFIDN_RET:	ret	;@0D890

; DIR_ERRIFDIFI: the .ERRDIFI and ERRIFDIFI directives.
DIR_ERRIFDIFI:	call	DIRECTIVE_START	;@0D891
	jne	DIR_ERRIFIDN_RET	;@0D894
	call	COMPARE_TEXT_ARGS_I	;@0D896
	je	@@1	;@0D899
	jmp	USER_ERROR	;@0D89B
@@1:	jmp	END_OF_STATEMENT	;@0D89E

; DIR_ERRIFIDNI: the .ERRIDNI and ERRIFIDNI directives.
DIR_ERRIFIDNI:	call	DIRECTIVE_START	;@0D8A1
	jne	DIR_ERRIFIDN_RET	;@0D8A4
	call	COMPARE_TEXT_ARGS_I	;@0D8A6
	jne	@@1	;@0D8A9
	jmp	USER_ERROR	;@0D8AB
@@1:	jmp	END_OF_STATEMENT	;@0D8AE

; DIR_ERRIFB: the .ERRB and ERRIFB directives.
DIR_ERRIFB:	call	DIRECTIVE_START	;@0D8B1
	jne	DIR_ERRIFIDN_RET	;@0D8B4
	call	TEXT_ARG_BLANK	;@0D8B6
	jne	DIR_ERRIFIDN_RET	;@0D8B9
	mov	cx, 3Bh	;@0D8BB
	jmp	ERROR_REPORT	;@0D8BE

; DIR_ERRIFNB: the .ERRNB and ERRIFNB directives.
DIR_ERRIFNB:	call	DIRECTIVE_START	;@0D8C1
	jne	DIR_ERRIFIDN_RET	;@0D8C4
	call	TEXT_ARG_BLANK	;@0D8C6
	je	DIR_ERRIFIDN_RET	;@0D8C9
	mov	cx, 3Bh	;@0D8CB
	jmp	ERROR_REPORT	;@0D8CE

; DIR_IF: the IF directive.
DIR_IF:	call	DIRECTIVE_START_COND	;@0D8D1
	jne	IF_SKIPPED	;@0D8D4
	call	IF_VALUE	;@0D8D6
	jne	IF_TRUE	;@0D8D9
	jmp	short IF_FALSE	;@0D8DB

; DIR_IFE: the IFE directive.
DIR_IFE:	call	DIRECTIVE_START_COND	;@0D8DD
	jne	IF_SKIPPED	;@0D8E0
	call	IF_VALUE	;@0D8E2
	je	IF_TRUE	;@0D8E5
	jmp	short IF_FALSE	;@0D8E7

; DIR_IF1: the IF1 directive.
DIR_IF1:	call	DIRECTIVE_START_COND	;@0D8E9
	jne	IF_SKIPPED	;@0D8EC
	test	byte ptr ds:[PASS_FLAGS], 8	;@0D8EE
	jne	IF_FALSE	;@0D8F3
	call	NOTE_PASS_DEPENDENT_2	;@0D8F5
	jmp	short IF_TRUE	;@0D8F8

; DIR_IF2: the IF2 directive.
DIR_IF2:	call	DIRECTIVE_START_COND	;@0D8FA
	jne	IF_SKIPPED	;@0D8FD
	test	byte ptr ds:[PASS_FLAGS], 8	;@0D8FF
	jne	IF_TRUE	;@0D904
	call	NOTE_PASS_DEPENDENT_2	;@0D906
	jmp	short IF_FALSE	;@0D909

; DIR_IFDEF: the IFDEF directive.
DIR_IFDEF:	call	DIRECTIVE_START_COND	;@0D90B
	jne	IF_SKIPPED	;@0D90E
	call	IS_DEFINED_NAME	;@0D910
	jne	IF_TRUE	;@0D913

; IF_FALSE, IF_SKIPPED, IF_TRUE: a conditional begins, one level deeper (COND_DEPTH): IF_FALSE turns
; assembly off from this level (COND_FALSE_LEVEL := the depth, COND_TRUE_LEVEL := 0); IF_TRUE notes
; this level's block as true (COND_TRUE_LEVEL := the depth), so a later ELSE or ELSEIF is false;
; IF_SKIPPED (inside a false block already) only counts the level. IF_FALSE and IF_TRUE then check
; the rest of the line (END_OF_STATEMENT) unless QUIRKS is on (MODE_FLAGS bit 2000h, cleared only by
; QUIRKS).
IF_FALSE:	mov	al, byte ptr ds:[COND_DEPTH]	;@0D915
	inc	al	;@0D918
	mov	byte ptr ds:[COND_DEPTH], al	;@0D91A
	mov	byte ptr ds:[COND_FALSE_LEVEL], al	;@0D91D
	mov	byte ptr ds:[COND_TRUE_LEVEL], 0	;@0D920
	test	word ptr ds:[MODE_FLAGS], 2000h	;@0D925
	je	IF_TRUE_RET	;@0D92B
	jmp	END_OF_STATEMENT	;@0D92D
; IF_SKIPPED: a conditional inside a false block already (DIRECTIVE_START_COND says skip): only
; [COND_DEPTH] counted up.
IF_SKIPPED:	inc	byte ptr ds:[COND_DEPTH]	;@0D930
	ret	;@0D934
IF_TRUE:	mov	al, byte ptr ds:[COND_DEPTH]	;@0D935
	inc	al	;@0D938
	mov	byte ptr ds:[COND_DEPTH], al	;@0D93A
	mov	byte ptr ds:[COND_TRUE_LEVEL], al	;@0D93D
	test	word ptr ds:[MODE_FLAGS], 2000h	;@0D940
	je	IF_TRUE_RET	;@0D946
	jmp	END_OF_STATEMENT	;@0D948
; IF_TRUE_RET: the return shared by IF_FALSE and IF_TRUE (unless [MODE_FLAGS] bit 13, which checks
; the rest of the line with END_OF_STATEMENT).
IF_TRUE_RET:	ret	;@0D94B

; DIR_IFNDEF: the IFNDEF directive.
DIR_IFNDEF:	call	DIRECTIVE_START_COND	;@0D94C
	jne	IF_SKIPPED	;@0D94F
	call	IS_DEFINED_NAME	;@0D951
	je	IF_TRUE	;@0D954
	jmp	IF_FALSE	;@0D956

; DIR_IFDIF: the IFDIF directive.
DIR_IFDIF:	call	DIRECTIVE_START_COND	;@0D958
	jne	IF_SKIPPED	;@0D95B
	call	COMPARE_TEXT_ARGS	;@0D95D
	jne	IF_TRUE	;@0D960
	jmp	IF_FALSE	;@0D962

; DIR_IFIDN: the IFIDN directive.
DIR_IFIDN:	call	DIRECTIVE_START_COND	;@0D964
	jne	IF_SKIPPED	;@0D967
	call	COMPARE_TEXT_ARGS	;@0D969
	je	IF_TRUE	;@0D96C
	jmp	IF_FALSE	;@0D96E

; DIR_IFDIFI: the IFDIFI directive.
DIR_IFDIFI:	call	DIRECTIVE_START_COND	;@0D970
	jne	IF_SKIPPED	;@0D973
	call	COMPARE_TEXT_ARGS_I	;@0D975
	jne	IF_TRUE	;@0D978
	jmp	IF_FALSE	;@0D97A

; DIR_IFIDNI: the IFIDNI directive.
DIR_IFIDNI:	call	DIRECTIVE_START_COND	;@0D97C
	jne	IF_SKIPPED	;@0D97F
	call	COMPARE_TEXT_ARGS_I	;@0D981
	je	IF_TRUE	;@0D984
	jmp	IF_FALSE	;@0D986

; DIR_IFB: the IFB directive.
DIR_IFB:	call	DIRECTIVE_START_COND	;@0D988
	jne	IF_SKIPPED	;@0D98B
	call	TEXT_ARG_BLANK	;@0D98D
	je	IF_TRUE	;@0D990
	jmp	IF_FALSE	;@0D992

; DIR_IFNB: the IFNB directive.
DIR_IFNB:	call	DIRECTIVE_START_COND	;@0D994
	jne	IF_SKIPPED	;@0D997
	call	TEXT_ARG_BLANK	;@0D999
	jne	IF_TRUE	;@0D99C
	jmp	IF_FALSE	;@0D99E

; NOTE_PASS_DEPENDENT, NOTE_PASS_DEPENDENT_2: a construction whose result can change between
; passes: in a multipass assembly mark another pass as needed ([ANOTHER_PASS_NEEDED]), else warn.
NOTE_PASS_DEPENDENT_2:	cmp	word ptr ds:[PASSES_LEFT], 0	;@0D9A1
	je	@@2	;@0D9A6
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED], 0FFh	;@0D9A8
@@1:	ret	;@0D9AD
@@2:	test	word ptr ds:[WARNING_FLAGS], 10h	;@0D9AE
	je	@@1	;@0D9B4
	mov	cx, 805Ch	;@0D9B6
	jmp	ERROR_REPORT	;@0D9B9

; IF_VALUE: the expression of an IF: zero flag when it is 0.
IF_VALUE:	call	PARSE_OPERAND	;@0D9BC
	jne	@@1	;@0D9BF
	call	OPERAND_VALUE	;@0D9C1
	or	ax, cx	;@0D9C4
	ret	;@0D9C6
@@1:	xor	ax, ax	;@0D9C7
	ret	;@0D9C9

; IS_DEFINED_NAME: IFDEF's and ERRIFDEF's test: zero flag clear when the name is a defined symbol
; or a register.
IS_DEFINED_NAME:	call	NEXT_TOKEN_RAW	;@0D9CA
	jne	@@3	;@0D9CD
	add	si, 2	;@0D9CF
	push	dx	;@0D9D2
	call	REGISTER_INDEX	;@0D9D3
	pop	ax	;@0D9D6
	jae	@@1	;@0D9D7
	jmp	IS_DEFINED_BODY	;@0D9D9
@@1:	xor	al, al	;@0D9DC
	dec	al	;@0D9DE
@@2:	ret	;@0D9E0
@@3:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0D9E1
	je	@@2	;@0D9E7
	mov	cx, 0Dh	;@0D9E9
	call	ERROR_REPORT	;@0D9EC
	xor	al, al	;@0D9EF
	ret	;@0D9F1

; COMPARE_TEXT_ARGS: see the comment at TWO_TEXT_ARGS, below.
COMPARE_TEXT_ARGS:	call	TWO_TEXT_ARGS	;@0D9F2
	jne	COMPARE_TEXT_ARGS_RET	;@0D9F5
	repe cmpsb	;@0D9F7

; COMPARE_TEXT_ARGS_RET: return: a jump island placed after COMPARE_TEXT_ARGS.
COMPARE_TEXT_ARGS_RET:	ret	;@0D9F9

; COMPARE_TEXT_ARGS_I: see the comment at TWO_TEXT_ARGS, below.
COMPARE_TEXT_ARGS_I:	call	TWO_TEXT_ARGS	;@0D9FA
	jne	COMPARE_TEXT_ARGS_RET	;@0D9FD
	jcxz	COMPARE_TEXT_ARGS_RET	;@0D9FF
@@1:	lodsb	;@0DA01
	cmp	al, 61h	;@0DA02
	jb	@@2	;@0DA04
	cmp	al, 7Bh	;@0DA06
	jae	@@2	;@0DA08
	sub	al, 20h	;@0DA0A
@@2:	mov	ah, byte ptr es:[di]	;@0DA0C
	inc	di	;@0DA0F
	cmp	ah, 61h	;@0DA10
	jb	@@3	;@0DA13
	cmp	ah, 7Bh	;@0DA15
	jae	@@3	;@0DA18
	sub	ah, 20h	;@0DA1A
@@3:	cmp	al, ah	;@0DA1D
	jne	COMPARE_TEXT_ARGS_RET	;@0DA1F
	loop	@@1	;@0DA21
	ret	;@0DA23

; TWO_TEXT_ARGS: the two <text> arguments of COMPARE_TEXT_ARGS and COMPARE_TEXT_ARGS_I, separated
; by a comma (in MASM mode the statement is tokenized again first, RESTART_STATEMENT): SI the
; first, ES:DI the second (ES = SS), CX their length, zero flag set when both are there and of
; equal length; zero flag clear when the lengths differ, or, after "Missing argument or <" (error
; 83h), when an argument or the comma is missing.
TWO_TEXT_ARGS:	call	RESTART_STATEMENT	;@0DA24
	call	TEXT_ARGUMENT	;@0DA27
	jne	@@1	;@0DA2A
	push	bx	;@0DA2C
	push	cx	;@0DA2D
	call	NEXT_TOKEN	;@0DA2E
	pop	cx	;@0DA31
	pop	bx	;@0DA32
	jne	@@1	;@0DA33
	cmp	ax, word ptr ds:[KW_COMMA]	;@0DA35
	je	@@2	;@0DA39
@@1:	mov	cx, 83h	;@0DA3B
	call	ERROR_REPORT	;@0DA3E
	xor	al, al	;@0DA41
	dec	al	;@0DA43
	ret	;@0DA45
@@2:	add	si, 2	;@0DA46
	push	cx	;@0DA49
	push	bx	;@0DA4A
	call	TEXT_ARGUMENT	;@0DA4B
	pop	si	;@0DA4E
	pop	ax	;@0DA4F
	jne	@@1	;@0DA50
	xor	ax, cx	;@0DA52
	jne	@@3	;@0DA54
	mov	di, bx	;@0DA56
	push	ss	;@0DA58
	pop	es	;@0DA59
@@3:	ret	;@0DA5A

; TEXT_ARG_BLANK: the <text> argument of IFB, IFNB, ERRIFB and ERRIFNB (in MASM mode the statement
; is tokenized again first, RESTART_STATEMENT): zero flag when it is blank (CX 0); with no <text>
; "Missing argument or <" (error 83h) and zero flag set, so it counts as blank.
TEXT_ARG_BLANK:	call	RESTART_STATEMENT	;@0DA5B
	call	TEXT_ARGUMENT	;@0DA5E
	jne	@@1	;@0DA61
	and	cx, cx	;@0DA63
	ret	;@0DA65
@@1:	mov	cx, 83h	;@0DA66
	call	ERROR_REPORT	;@0DA69
	xor	al, al	;@0DA6C
	ret	;@0DA6E

; DIR_ELSEIF: the ELSEIF directive.
DIR_ELSEIF:	mov	bx, offset DIR_IF	;@0DA6F
	jmp	short ELSEIF_COMMON	;@0DA72

; DIR_ELSEIFE: the ELSEIFE directive.
DIR_ELSEIFE:	mov	bx, offset DIR_IFE	;@0DA74
	jmp	short ELSEIF_COMMON	;@0DA77

; DIR_ELSEIF1: the ELSEIF1 directive.
DIR_ELSEIF1:	mov	bx, offset DIR_IF1	;@0DA79
	jmp	short ELSEIF_COMMON	;@0DA7C

; DIR_ELSEIF2: the ELSEIF2 directive.
DIR_ELSEIF2:	mov	bx, offset DIR_IF2	;@0DA7E
	jmp	short ELSEIF_COMMON	;@0DA81

; DIR_ELSEIFDEF: the ELSEIFDEF directive.
DIR_ELSEIFDEF:	mov	bx, offset DIR_IFDEF	;@0DA83
	jmp	short ELSEIF_COMMON	;@0DA86

; DIR_ELSEIFNDEF: the ELSEIFNDEF directive.
DIR_ELSEIFNDEF:	mov	bx, offset DIR_IFNDEF	;@0DA88
	jmp	short ELSEIF_COMMON	;@0DA8B

; DIR_ELSEIFDIF: the ELSEIFDIF directive.
DIR_ELSEIFDIF:	mov	bx, offset DIR_IFDIF	;@0DA8D
	jmp	short ELSEIF_COMMON	;@0DA90

; DIR_ELSEIFIDN: the ELSEIFIDN directive.
DIR_ELSEIFIDN:	mov	bx, offset DIR_IFIDN	;@0DA92
	jmp	short ELSEIF_COMMON	;@0DA95

; DIR_ELSEIFDIFI: the ELSEIFDIFI directive.
DIR_ELSEIFDIFI:	mov	bx, offset DIR_IFDIFI	;@0DA97
	jmp	short ELSEIF_COMMON	;@0DA9A

; DIR_ELSEIFIDNI: the ELSEIFIDNI directive.
DIR_ELSEIFIDNI:	mov	bx, offset DIR_IFIDNI	;@0DA9C
	jmp	short ELSEIF_COMMON	;@0DA9F

; DIR_ELSEIFB: the ELSEIFB directive.
DIR_ELSEIFB:	mov	bx, offset DIR_IFB	;@0DAA1
	jmp	short ELSEIF_COMMON	;@0DAA4

; DIR_ELSEIFNB: the ELSEIFNB directive.
DIR_ELSEIFNB:	mov	bx, offset DIR_IFNB	;@0DAA6

; ELSEIF_COMMON: the ELSEIFxx directives, BX the matching IFxx handler (DIR_IF .. DIR_IFNB): with
; no open conditional "ELSE or ENDIF without IF" (ERROR_NO_IF); when this level's block was true
; (COND_DEPTH = COND_TRUE_LEVEL) the rest of it is turned off (SET_IF_STATE); when this level is
; the false one (COND_DEPTH = COND_FALSE_LEVEL) assembly is turned back on, the level closed and
; the IF handler BX jumped to, which reopens it with its own test; inside an outer false block
; nothing is done (formerly ELSE_CHECK).
ELSEIF_COMMON:	push	bx	;@0DAA9
	call	DIRECTIVE_START_COND	;@0DAAA
	pop	bx	;@0DAAD
	mov	al, byte ptr ds:[COND_DEPTH]	;@0DAAE
	and	al, al	;@0DAB1
	je	ERROR_NO_IF	;@0DAB3
	cmp	al, byte ptr ds:[COND_TRUE_LEVEL]	;@0DAB5
	je	SET_IF_STATE	;@0DAB9
	cmp	al, byte ptr ds:[COND_FALSE_LEVEL]	;@0DABB
	jne	DIR_ELSE_RET	;@0DABF
	mov	byte ptr ds:[COND_FALSE_LEVEL], 0	;@0DAC1
	dec	byte ptr ds:[COND_DEPTH]	;@0DAC6
	jmp	bx	;@0DACA

; DIR_ELSE: the ELSE directive.
DIR_ELSE:	call	DIRECTIVE_START_COND	;@0DACC
	mov	al, byte ptr ds:[COND_DEPTH]	;@0DACF
	and	al, al	;@0DAD2
	je	ERROR_NO_IF	;@0DAD4
	cmp	al, byte ptr ds:[COND_TRUE_LEVEL]	;@0DAD6
	je	SET_IF_STATE	;@0DADA
	cmp	al, byte ptr ds:[COND_FALSE_LEVEL]	;@0DADC
	je	@@1	;@0DAE0
	ret	;@0DAE2
@@1:	mov	byte ptr ds:[COND_TRUE_LEVEL], al	;@0DAE3
	mov	byte ptr ds:[COND_FALSE_LEVEL], 0	;@0DAE6
	jmp	END_OF_STATEMENT	;@0DAEB
; SET_IF_STATE: ELSE or ELSEIF after a true block: assembly turned off from this level
; ([COND_FALSE_LEVEL] := AL).
SET_IF_STATE:	mov	byte ptr ds:[COND_FALSE_LEVEL], al	;@0DAEE
; DIR_ELSE_RET: the return shared by ELSE and ELSEIF_COMMON (inside an outer false block: nothing
; to do).
DIR_ELSE_RET:	ret	;@0DAF1
; ERROR_NO_IF: "ELSE or ENDIF without IF" (no open conditional).
ERROR_NO_IF:	mov	cx, 37h	;@0DAF2
	jmp	ERROR_REPORT	;@0DAF5

; DIR_ENDIF: the ENDIF directive.
DIR_ENDIF:	call	DIRECTIVE_START_COND	;@0DAF8
	mov	al, byte ptr ds:[COND_DEPTH]	;@0DAFB
	and	al, al	;@0DAFE
	je	ERROR_NO_IF	;@0DB00
	dec	byte ptr ds:[COND_DEPTH]	;@0DB02
	cmp	al, byte ptr ds:[COND_FALSE_LEVEL]	;@0DB06
	jne	@@1	;@0DB0A
	mov	byte ptr ds:[COND_FALSE_LEVEL], 0	;@0DB0C
@@1:	cmp	byte ptr ds:[COND_FALSE_LEVEL], 0	;@0DB11
	jne	@@2	;@0DB16
	mov	al, byte ptr ds:[COND_DEPTH]	;@0DB18
	mov	byte ptr ds:[COND_TRUE_LEVEL], al	;@0DB1B
@@2:	jmp	END_OF_STATEMENT	;@0DB1E

; DIR_INCLUDE: the INCLUDE directive.
DIR_INCLUDE:	call	DIRECTIVE_START	;@0DB21
	jne	INCLUDE_SKIP_LINE	;@0DB24
	call	PARSE_FILE_NAME	;@0DB26
	jne	ERROR_NEED_FILE_NAME	;@0DB29
	push	si	;@0DB2B
	call	far ptr FIND_INCLUDE	;@0DB2C
	call	far ptr BEGIN_SOURCE_FILE	;@0DB31
	pop	si	;@0DB36
	jmp	END_OF_STATEMENT	;@0DB37

; INCLUDE_SKIP_LINE: INCLUDE and INCLUDELIB inside a false conditional (DIRECTIVE_START zero flag
; clear): the file name passed over with PARSE_FILE_NAME, then the rest of the line tokenized
; (SKIP_REST_OF_LINE); with no file name it just returns. No error is reported (formerly
; INCLUDE_FILE_NAME).
INCLUDE_SKIP_LINE:	call	PARSE_FILE_NAME	;@0DB3A
	jne	ERROR_NEED_FILE_NAME_RET	;@0DB3D
	jmp	SKIP_REST_OF_LINE	;@0DB3F

; ERROR_NEED_FILE_NAME: see the comment at PARSE_FILE_NAME, below.
ERROR_NEED_FILE_NAME:	mov	cx, 11h	;@0DB42
	call	ERROR_REPORT	;@0DB45
; ERROR_NEED_FILE_NAME_RET: the return placed after ERROR_NEED_FILE_NAME (INCLUDE_SKIP_LINE's exit
; when no file name was parsed).
ERROR_NEED_FILE_NAME_RET:	ret	;@0DB48

; DIR_INCLUDELIB: the INCLUDELIB directive.
DIR_INCLUDELIB:	call	DIRECTIVE_START	;@0DB49
	jne	INCLUDE_SKIP_LINE	;@0DB4C
	call	PARSE_FILE_NAME	;@0DB4E
	jne	ERROR_NEED_FILE_NAME	;@0DB51
	call	NOTE_INCLUDELIB	;@0DB53
	jmp	END_OF_STATEMENT	;@0DB56

; PARSE_FILE_NAME: the file name of INCLUDE or INCLUDELIB: BX its characters, CX its length, zero
; flag set; zero flag clear when there is none (the callers then report "Need file name after
; INCLUDE", ERROR_NEED_FILE_NAME, or, inside a false conditional, just return). In MASM mode the
; statement is tokenized again from its start (RESTART_STATEMENT) and the name is the characters up
; to a blank, a comma or the end (FILE_NAME_TEXT); in Ideal mode (MODE_FLAGS 1000h) it is the next
; token, which must be a kind 0Bh token (NOT_A_NAME_2), a quoted string, whose characters
; NUMBER_VALUE copies without the quotes into NUMBER_BUFFER (QUOTED_VALUE_2: BX = 53DEh, CX the
; count). A number token gives its value there instead (CX 1).
PARSE_FILE_NAME:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0DB59
	jne	@@1	;@0DB5F
	call	RESTART_STATEMENT	;@0DB61
	call	FILE_NAME_TEXT	;@0DB64
	jne	@@2	;@0DB67
	ret	;@0DB69
@@1:	call	NEXT_TOKEN	;@0DB6A
	jne	@@2	;@0DB6D
	call	NOT_A_NAME_2	;@0DB6F
	jne	@@2	;@0DB72
	add	si, 2	;@0DB74
	call	far ptr HANDLE_ADDRESS	;@0DB77
	call	SYMBOL_NAME	;@0DB7C
	xor	ah, ah	;@0DB7F
	call	NUMBER_VALUE	;@0DB81
	xor	al, al	;@0DB84
@@2:	ret	;@0DB86

; DIR_DOT_ALPHA: the .ALPHA directive.
DIR_DOT_ALPHA:	call	DIRECTIVE_START	;@0DB87
	jne	DIR_QDEBUG_SKIP	;@0DB8A
	or	word ptr ds:[OPTION_FLAGS], 10h	;@0DB8C
	jmp	END_OF_STATEMENT	;@0DB91

; DIR_DOT_SEQ: the .SEQ directive.
DIR_DOT_SEQ:	call	DIRECTIVE_START	;@0DB94
	jne	DIR_QDEBUG_SKIP	;@0DB97
	and	word ptr ds:[OPTION_FLAGS], -11h	;@0DB99
	jmp	END_OF_STATEMENT	;@0DB9E

; DIR_QDEBUG: the ?DEBUG directive.
DIR_QDEBUG:	call	DIRECTIVE_START	;@0DBA1
	jne	DIR_QDEBUG_SKIP	;@0DBA4
	test	word ptr ds:[OPTION_FLAGS], 4008h	;@0DBA6
	jne	DIR_QDEBUG_SKIP	;@0DBAC
	call	NEXT_TOKEN_RAW	;@0DBAE
	jne	DIR_QDEBUG_SKIP	;@0DBB1
	push	ss	;@0DBB3
	pop	es	;@0DBB4
	mov	di, SYM_DGROUP+03Ch	;@0DBB5
	mov	cx, 6	;@0DBB8
	repne scasw	;@0DBBB
	jne	DIR_QDEBUG_SKIP	;@0DBBD
	add	si, 2	;@0DBBF
	mov	bx, 5	;@0DBC2
	sub	bx, cx	;@0DBC5
	shl	bx, 1	;@0DBC7
	jmp	word ptr [bx+QDEBUG_HANDLERS]	;@0DBC9
; DIR_QDEBUG_SKIP: SKIP_REST_OF_LINE: ?DEBUG's line ignored (directive stopped, debug options set by
; [OPTION_FLAGS] 4008h, or no known option), and the island for the directives near it.
DIR_QDEBUG_SKIP:	jmp	SKIP_REST_OF_LINE	;@0DBCD

; QDEBUG_C: the ?DEBUG option C.
QDEBUG_C:	call	NEXT_TOKEN	;@0DBD0
	jne	DIR_QDEBUG_SKIP	;@0DBD3
	add	si, 2	;@0DBD5
	call	far ptr HANDLE_ADDRESS	;@0DBD8
	call	SYMBOL_NAME	;@0DBDD
	call	far ptr SMALL_ADDRESS_HANDLE	;@0DBE0
	call	QDEBUG_DATA_FIXUP	;@0DBE5
	call	NEXT_TOKEN	;@0DBE8
	jne	@@1	;@0DBEB
	cmp	ax, word ptr ds:[KW_PLUS]	;@0DBED
	je	DIR_QDEBUG_SKIP	;@0DBF1
@@1:	jmp	QDEBUG_DATA_ENTRY	;@0DBF3

; QDEBUG_L: the ?DEBUG option L.
QDEBUG_L:	call	PARSE_OPERAND	;@0DBF6
	jne	DIR_QDEBUG_SKIP	;@0DBF9
	call	OPERAND_VALUE	;@0DBFB
	dec	ax	;@0DBFE
	jmp	NOTE_QDEBUG_LINE	;@0DBFF

; QDEBUG_S: the ?DEBUG option S.
QDEBUG_S:	call	NEXT_TOKEN	;@0DC02
	jne	DIR_QDEBUG_SKIP	;@0DC05
	add	si, 2	;@0DC07
	call	far ptr HANDLE_ADDRESS	;@0DC0A
	call	SYMBOL_NAME	;@0DC0F
	xor	ah, ah	;@0DC12
	call	NUMBER_VALUE	;@0DC14
	call	FIND_SYMBOL_OR_NUMBER	;@0DC17
	mov	ax, dx	;@0DC1A
	call	far ptr HANDLE_ADDRESS	;@0DC1C
	call	SYMBOL_NAME	;@0DC21
	mov	byte ptr ds:[QDEBUG_MODULE_SET], 0FFh	;@0DC24
	jmp	NOTE_MODULE	;@0DC29

; QDEBUG_F: the ?DEBUG option F.
QDEBUG_F:	call	NEXT_TOKEN	;@0DC2C
	jne	DIR_QDEBUG_SKIP	;@0DC2F
	mov	ax, dx	;@0DC31
	push	dx	;@0DC33
	call	SYMBOL_KIND	;@0DC34
	test	al, 20h	;@0DC37
	je	@@2	;@0DC39
	add	si, 2	;@0DC3B
	call	PARSE_OPERAND	;@0DC3E
	jne	@@2	;@0DC41
	call	OPERAND_VALUE	;@0DC43
	push	ax	;@0DC46
	call	PARSE_OPERAND	;@0DC47
	jne	@@1	;@0DC4A
	call	OPERAND_VALUE	;@0DC4C
	mov	ch, al	;@0DC4F
	pop	bx	;@0DC51
	pop	ax	;@0DC52
	call	far ptr HANDLE_ADDRESS	;@0DC53
	push	bx	;@0DC58
	push	cx	;@0DC59
	push	si	;@0DC5A
	call	LABEL_LOCATION	;@0DC5B
	mov	di, si	;@0DC5E
	pop	si	;@0DC60
	pop	cx	;@0DC61
	pop	bx	;@0DC62
	jmp	NOTE_QDEBUG_SYMBOL	;@0DC63
@@1:	pop	bx	;@0DC66
@@2:	pop	dx	;@0DC67
	ret	;@0DC68

; INS_CALL: the CALL instruction.
INS_CALL:	call	EMIT_PENDING_PROLOG	;@0DC69
	jne	@@3	;@0DC6C
	mov	word ptr ds:[ITEM_NAME_SYMBOL], si	;@0DC6E
	call	PARSE_OPERAND	;@0DC72
	jne	@@2	;@0DC75
	mov	word ptr ds:[ITEM_NAME_TOKEN], si	;@0DC77
	call	NEXT_TOKEN	;@0DC7B
	je	@@4	;@0DC7E
@@1:	call	ENC_CALL	;@0DC80
	jmp	END_OF_STATEMENT	;@0DC83
@@2:	mov	cx, 0Dh	;@0DC86
	call	ERROR_REPORT	;@0DC89
	call	NEW_OPERAND	;@0DC8C
	jmp	@@1	;@0DC8F
@@3:	jmp	SKIP_REST_OF_LINE	;@0DC91
@@4:	push	es	;@0DC94
	call	PARSE_PROLOG_TYPE_TOKEN	;@0DC95
	call	PARSE_LANGUAGE_TOKEN	;@0DC98
	pop	es	;@0DC9B
	call	NEXT_TOKEN	;@0DC9C
	jne	@@1	;@0DC9F
	test	byte ptr ds:[PARSED_LANGUAGE], 10h	;@0DCA1
	je	@@1	;@0DCA6
	cmp	ax, word ptr ds:[KW_COMMA]	;@0DCA8
	jne	@@1	;@0DCAC
	add	si, 2	;@0DCAE
	push	si	;@0DCB1
	call	SKIP_REST_OF_LINE	;@0DCB2
	push	ss	;@0DCB5
	pop	es	;@0DCB6
	mov	di, CALLPROC_NAME	;@0DCB7
	mov	cx, 8	;@0DCBA
	call	far ptr PUSH_SOURCE	;@0DCBD
	pop	si	;@0DCC2
	mov	word ptr ds:[FRAME_OFFSET], 0	;@0DCC3
	mov	bx, offset CALL_ARGUMENTS	;@0DCC9
	test	byte ptr ds:[PARSED_LANGUAGE], 20h	;@0DCCC
	jne	@@5	;@0DCD1
	mov	bx, offset CALL_ARGUMENTS_REVERSE	;@0DCD3
@@5:	call	bx	;@0DCD6
	push	ss	;@0DCD8
	pop	es	;@0DCD9
	push	si	;@0DCDA
	mov	di, PASS_EXPECTED_LOCATION+04h	;@0DCDB
	mov	si, CALL_TEXT	;@0DCDE
	call	COPY_STRING_2	;@0DCE1
	mov	si, word ptr ds:[ITEM_NAME_SYMBOL]	;@0DCE4
	mov	bx, word ptr ds:[ITEM_NAME_TOKEN]	;@0DCE8
	call	CALL_ARG_TEXT	;@0DCEC
	mov	al, 0Dh	;@0DCEF
	stosb	;@0DCF1
	mov	bx, PASS_EXPECTED_LOCATION+04h	;@0DCF2
	call	far ptr QUEUE_TEXT_LINE	;@0DCF5
	test	byte ptr ds:[PARSED_LANGUAGE], 20h	;@0DCFA
	jne	@@6	;@0DCFF
	mov	ax, word ptr ds:[FRAME_OFFSET]	;@0DD01
	and	ax, ax	;@0DD04
	je	@@6	;@0DD06
	push	ss	;@0DD08
	pop	es	;@0DD09
	mov	di, ADD_SP_VALUE	;@0DD0A
	call	PUT_HEX_WORD	;@0DD0D
	mov	bx, ADD_SP_TEXT	;@0DD10
	call	far ptr QUEUE_TEXT_LINE	;@0DD13
@@6:	call	far ptr START_QUEUED_TEXT	;@0DD18
	pop	si	;@0DD1D
	jmp	END_OF_STATEMENT	;@0DD1E
; CALL_ARGUMENTS, CALL_PUSH_ARGUMENT: the extended CALL's argument list (CALL proc language,
; arg, ...): a "PUSH arg" line queued for each (in the language's order), and ADD SP,n after for
; the C conventions.
CALL_ARGUMENTS	label	near
	mov	bx, offset CALL_PUSH_ARGUMENT	;@0DD21
	jmp	PARSE_LIST	;@0DD24
CALL_ARGUMENTS_REVERSE	label	near	; the extended CALL's arguments pushed last first (PARSED_LANGUAGE bit 20h clear)
@@7:	push	si	;@0DD27
	call	NEXT_TOKEN	;@0DD28
	je	@@8	;@0DD2B
	mov	cx, 10h	;@0DD2D
	call	ERROR_REPORT	;@0DD30
	pop	ax	;@0DD33
	ret	;@0DD34
@@8:	add	si, 2	;@0DD35
	cmp	ax, word ptr ds:[KW_COMMA]	;@0DD38
	je	@@9	;@0DD3C
	call	NEXT_TOKEN	;@0DD3E
	je	@@8	;@0DD41
	mov	word ptr ds:[ITEM_TYPE_STRUC], si	;@0DD43
	jmp	short @@10	;@0DD47
@@9:	call	@@7	;@0DD49
@@10:	pop	si	;@0DD4C
	call	CALL_PUSH_ARGUMENT	;@0DD4D
	mov	si, word ptr ds:[ITEM_TYPE_STRUC]	;@0DD50
	ret	;@0DD54
CALL_PUSH_ARGUMENT:	push	si	;@0DD55
	push	ss	;@0DD56
	pop	es	;@0DD57
	mov	di, PASS_EXPECTED_LOCATION+04h	;@0DD58
	mov	si, PUSH_TEXT	;@0DD5B
	call	COPY_STRING_2	;@0DD5E
	pop	si	;@0DD61
	push	es	;@0DD62
	push	di	;@0DD63
	push	si	;@0DD64
	call	PARSE_OPERAND	;@0DD65
	je	@@1	;@0DD68
	pop	ax	;@0DD6A
	pop	ax	;@0DD6B
	pop	ax	;@0DD6C
	ret	;@0DD6D
@@1:	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0DD6E
	call	PUSH_ARGUMENT_SIZE	;@0DD73
	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0	;@0DD76
	add	word ptr ds:[FRAME_OFFSET], ax	;@0DD7B
	mov	bx, si	;@0DD7F
	pop	si	;@0DD81
	pop	di	;@0DD82
	pop	es	;@0DD83
	call	CALL_ARG_TEXT	;@0DD84
	push	es	;@0DD87
	push	di	;@0DD88
	push	si	;@0DD89
	call	PARSE_OPERAND	;@0DD8A
	je	@@1	;@0DD8D
	pop	ax	;@0DD8F
	pop	di	;@0DD90
	pop	es	;@0DD91
	mov	al, 0Dh	;@0DD92
	stosb	;@0DD94
	push	si	;@0DD95
	mov	bx, PASS_EXPECTED_LOCATION+04h	;@0DD96
	call	far ptr QUEUE_TEXT_LINE	;@0DD99
	pop	si	;@0DD9E
	xor	al, al	;@0DD9F
	ret	;@0DDA1

; CALL_ARG_TEXT: the tokens from SI up to BX written as text at ES:DI (DI advanced): each name as
; its symbol's name followed by a blank, any other token as its character; used for the extended
; CALL's queued "CALL target" and "PUSH arg" lines.
CALL_ARG_TEXT:	push	es	;@0DDA2
	push	di	;@0DDA3
	push	bx	;@0DDA4
	call	NEXT_TOKEN	;@0DDA5
	pop	bx	;@0DDA8
	mov	ax, dx	;@0DDA9
	pop	di	;@0DDAB
	pop	es	;@0DDAC
	and	ah, ah	;@0DDAD
	je	@@1	;@0DDAF
	push	bx	;@0DDB1
	push	si	;@0DDB2
	call	COPY_SYMBOL_NAME	;@0DDB3
	pop	si	;@0DDB6
	pop	bx	;@0DDB7
	mov	al, 20h	;@0DDB8
	stosb	;@0DDBA
	jmp	short @@2	;@0DDBB
@@1:	stosb	;@0DDBD
@@2:	add	si, 2	;@0DDBE
	cmp	si, bx	;@0DDC1
	jne	CALL_ARG_TEXT	;@0DDC3
	ret	;@0DDC5

; DIR_LOCAL: the LOCAL directive.
DIR_LOCAL:	call	DIRECTIVE_START	;@0DDC6
	jne	@@2	;@0DDC9
	call	NOTE_FRAME_NEEDED	;@0DDCB
	call	LOCAL_START_OFFSET	;@0DDCE
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 80h	;@0DDD1
	je	@@1	;@0DDD6
	sub	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@0DDD8
	sbb	dx, word ptr ds:[PROC_LOCAL_SIZE+2]	;@0DDDC
@@1:	mov	word ptr ds:[FRAME_OFFSET], ax	;@0DDE0
	mov	word ptr ds:[FRAME_OFFSET+2], dx	;@0DDE3
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 20h	;@0DDE7
	je	@@3	;@0DDEC
	push	si	;@0DDEE
	mov	bx, offset LOCAL_ITEM	;@0DDEF
	call	PARSE_LIST	;@0DDF2
	pop	si	;@0DDF5
	push	word ptr ds:[FRAME_OFFSET]	;@0DDF6
	push	word ptr ds:[FRAME_OFFSET+2]	;@0DDFA
	mov	bx, offset LOCAL_ITEM_2	;@0DDFE
	call	PARSE_LIST	;@0DE01
	pop	word ptr ds:[FRAME_OFFSET+2]	;@0DE04
	pop	word ptr ds:[FRAME_OFFSET]	;@0DE08
	jmp	short @@4	;@0DE0C
@@2:	jmp	SKIP_REST_OF_LINE	;@0DE0E
@@3:	mov	bx, offset LOCAL_ITEM_3	;@0DE11
	call	PARSE_LIST	;@0DE14
@@4:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 80h	;@0DE17
	je	@@5	;@0DE1C
	call	LOCAL_START_OFFSET	;@0DE1E
	sub	ax, word ptr ds:[FRAME_OFFSET]	;@0DE21
	sbb	dx, word ptr ds:[FRAME_OFFSET+2]	;@0DE25
	mov	word ptr ds:[PROC_LOCAL_SIZE], ax	;@0DE29
	mov	word ptr ds:[PROC_LOCAL_SIZE+2], dx	;@0DE2C
@@5:	call	NEXT_TOKEN	;@0DE30
	jne	@@6	;@0DE33
	cmp	ax, word ptr ds:[KW_EQUALS]	;@0DE35
	jne	@@6	;@0DE39
	add	si, 2	;@0DE3B
	call	NEXT_TOKEN	;@0DE3E
	jne	@@7	;@0DE41
	mov	ax, dx	;@0DE43
	call	NOT_A_NAME	;@0DE45
	je	@@7	;@0DE48
	add	si, 2	;@0DE4A
	mov	cx, ax	;@0DE4D
	call	LOCAL_START_OFFSET	;@0DE4F
	sub	ax, word ptr ds:[FRAME_OFFSET]	;@0DE52
	sbb	dx, word ptr ds:[FRAME_OFFSET+2]	;@0DE56
	call	NUMBER_EQUALS_VALUE	;@0DE5A
@@6:	jmp	END_OF_STATEMENT	;@0DE5D
@@7:	mov	cx, 5Ah	;@0DE60
	call	ERROR_REPORT	;@0DE63
	jmp	END_OF_STATEMENT	;@0DE66

; LOCAL_ITEM, LOCAL_ITEM_2, LOCAL_ITEM_3: DIR_LOCAL's routines for each name (through PARSE_LIST),
; chosen by the procedure's language, not by the item: with PROC_LANGUAGE_FLAGS bit 20h (the
; language that pushes arguments in order and pops them itself, as in INS_CALL) LOCAL_ITEM first
; moves the frame offset down by every item's size without defining anything, then LOCAL_ITEM_2
; defines each name from there counting up (FRAME_ITEM_UP); otherwise LOCAL_ITEM_3 defines each
; below the last (FRAME_ITEM_DOWN). An item whose type is a forward reference ([ITEM_TYPE_SYMBOL]
; set) is "Illegal forward reference" (ERROR_FORWARD_REF_2) in LOCAL_ITEM and LOCAL_ITEM_3, and
; passed over in LOCAL_ITEM_2.
LOCAL_ITEM:	call	ITEM_SIZE	;@0DE69
	jne	DIR_LOCAL_RET	;@0DE6C
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0	;@0DE6E
	jne	DIR_LOCAL_RET_TO_ERROR_FORWARD_REF_2	;@0DE73
	sub	word ptr ds:[FRAME_OFFSET], bx	;@0DE75
	sbb	word ptr ds:[FRAME_OFFSET+2], cx	;@0DE79
; RETURN_ZERO: return with AL = 0 (zero flag): the item done (LOCAL_ITEM, or LOCAL_ITEM_2 with
; [ITEM_TYPE_SYMBOL] set).
RETURN_ZERO:	xor	al, al	;@0DE7D
; DIR_LOCAL_RET: the return shared by the LOCAL_ITEM routines (ITEM_SIZE's failure kept).
DIR_LOCAL_RET:	ret	;@0DE7F
; DIR_LOCAL_RET_TO_ERROR_FORWARD_REF_2: ERROR_FORWARD_REF_2 for an item whose type is [ITEM_TYPE_SYMBOL] (LOCAL_ITEM and
; LOCAL_ITEM_3).
DIR_LOCAL_RET_TO_ERROR_FORWARD_REF_2:	jmp	ERROR_FORWARD_REF_2	;@0DE80
LOCAL_ITEM_2:	call	ITEM_SIZE	;@0DE83
	jne	DIR_LOCAL_RET	;@0DE86
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0	;@0DE88
	jne	RETURN_ZERO	;@0DE8D
	jmp	FRAME_ITEM_UP	;@0DE8F
LOCAL_ITEM_3:	call	ITEM_SIZE	;@0DE92
	jne	DIR_LOCAL_RET	;@0DE95
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0	;@0DE97
	jne	DIR_LOCAL_RET_TO_ERROR_FORWARD_REF_2	;@0DE9C
	jmp	FRAME_ITEM_DOWN	;@0DE9E

; LOCAL_START_OFFSET: DX:AX = where LOCAL's frame items start below BP: 0, or -2 when the MODEL's
; default prolog type (MODEL_PROLOG_TYPE) is 1, WINDOWS (whose prolog saves DS below BP; inferred).
; It tests the MODEL default, not the procedure's own prolog type.
LOCAL_START_OFFSET:	xor	ax, ax	;@0DEA1
	mov	dx, ax	;@0DEA3
	cmp	byte ptr ds:[MODEL_PROLOG_TYPE], 1	;@0DEA5
	jne	@@1	;@0DEAA
	mov	ax, 0FFFEh	;@0DEAC
	cwd	;@0DEAF
@@1:	ret	;@0DEB0

; DIR_ARG: the ARG directive.
DIR_ARG:	call	DIRECTIVE_START	;@0DEB1
	je	ARG_LIST	;@0DEB4
	db	0E9h	; jmp near ptr DIR_ARG_SKIP: a forward jump TASM would make short (EBh, nop), the displacement an expression	;@0DEB6
	dw	DIR_ARG_SKIP-($+2)

; ARG_LIST: the arguments of ARG and of a PROC line (from USES_LIST_TO_ARG_LIST): the first
; argument's frame offset (ARG_FRAME_START) is 2 for the saved BP plus the return address (2, or 4
; in a USE32 segment, doubled with RADIX_AND_STACK_FLAGS bit 10h, a far procedure; inferred);
; while the procedure's prolog is pending (PROC_LANGUAGE_FLAGS bit 80h) the items go above the
; arguments already declared (PROC_ARG_SIZE). Then RETURNS (PARSE_RETURNS) or the items: with
; PROC_LANGUAGE_FLAGS bit 20h all sizes added first (ARG_ITEM_SKIP), then each name defined from
; the top down (ARG_ITEM_DOWN); otherwise each upward (ARG_ITEMS, ARG_ITEM); then ARG_TOTALS.
ARG_LIST:	call	NOTE_FRAME_NEEDED	;@0DEB9
	mov	dx, 2	;@0DEBC
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0DEBF
	and	ax, ax	;@0DEC2
	je	@@1	;@0DEC4
	call	SEGMENT_USE32_FLAG	;@0DEC6
	mov	ax, 4	;@0DEC9
	jne	@@2	;@0DECC
@@1:	mov	ax, 2	;@0DECE
@@2:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 10h	;@0DED1
	je	@@3	;@0DED6
	shl	ax, 1	;@0DED8
@@3:	add	ax, dx	;@0DEDA
	mov	word ptr ds:[ARG_FRAME_START], ax	;@0DEDC
	mov	word ptr ds:[FRAME_OFFSET], ax	;@0DEDF
	mov	word ptr ds:[FRAME_OFFSET+2], 0	;@0DEE2
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 80h	;@0DEE8
	je	@@4	;@0DEED
	mov	ax, word ptr ds:[PROC_ARG_SIZE]	;@0DEEF
	mov	cx, word ptr ds:[PROC_ARG_SIZE+2]	;@0DEF2
	mov	bx, ax	;@0DEF6
	or	bx, cx	;@0DEF8
	je	@@4	;@0DEFA
	add	word ptr ds:[FRAME_OFFSET], ax	;@0DEFC
	adc	word ptr ds:[FRAME_OFFSET+2], cx	;@0DF00
@@4:	call	NEXT_TOKEN	;@0DF04
	jne	@@5	;@0DF07
	cmp	ax, word ptr ds:[SYM_RETURNS]	;@0DF09
	je	PARSE_RETURNS	;@0DF0D
@@5:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 20h	;@0DF0F
	je	ARG_ITEMS	;@0DF14
	push	si	;@0DF16
	mov	bx, offset ARG_ITEM_SKIP	;@0DF17
	call	PARSE_LIST	;@0DF1A
	pop	si	;@0DF1D
	push	word ptr ds:[FRAME_OFFSET]	;@0DF1E
	push	word ptr ds:[FRAME_OFFSET+2]	;@0DF22
	mov	bx, offset ARG_ITEM_DOWN	;@0DF26
	call	PARSE_LIST	;@0DF29
	pop	word ptr ds:[FRAME_OFFSET+2]	;@0DF2C
	pop	word ptr ds:[FRAME_OFFSET]	;@0DF30
	jmp	short ARG_TOTALS	;@0DF34
; DIR_ARG_SKIP: DIR_ARG's exit when DIRECTIVE_START declines the line: on to SKIP_REST_OF_LINE.
DIR_ARG_SKIP:	jmp	SKIP_REST_OF_LINE	;@0DF36

; ARG_ITEMS: ARG's list, each item through ARG_ITEM.
ARG_ITEMS:	mov	bx, offset ARG_ITEM	;@0DF39
	call	PARSE_LIST	;@0DF3C

; ARG_TOTALS: after ARG's or PROC's arguments: while the procedure's prolog is pending
; (PROC_LANGUAGE_FLAGS bit 80h) PROC_ARG_SIZE := the frame offset minus ARG_FRAME_START, the
; arguments' total size (for RET n); then an optional "= name" defines name as that size
; (NUMBER_EQUALS_VALUE; no name is "Missing argument size variable", ERROR_ARG_SIZE); then RETURNS
; (PARSE_RETURNS).
ARG_TOTALS:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 80h	;@0DF3F
	je	@@1	;@0DF44
	mov	ax, word ptr ds:[FRAME_OFFSET]	;@0DF46
	mov	dx, word ptr ds:[FRAME_OFFSET+2]	;@0DF49
	sub	ax, word ptr ds:[ARG_FRAME_START]	;@0DF4D
	sbb	dx, 0	;@0DF51
	mov	word ptr ds:[PROC_ARG_SIZE], ax	;@0DF54
	mov	word ptr ds:[PROC_ARG_SIZE+2], dx	;@0DF57
@@1:	call	NEXT_TOKEN	;@0DF5B
	jne	END_STATEMENT_JUMP_2	;@0DF5E
	cmp	ax, word ptr ds:[KW_EQUALS]	;@0DF60
	jne	PARSE_RETURNS	;@0DF64
	add	si, 2	;@0DF66
	call	NEXT_TOKEN	;@0DF69
	jne	ERROR_ARG_SIZE	;@0DF6C
	mov	ax, dx	;@0DF6E
	call	NOT_A_NAME	;@0DF70
	je	ERROR_ARG_SIZE	;@0DF73
	add	si, 2	;@0DF75
	mov	cx, ax	;@0DF78
	mov	ax, word ptr ds:[FRAME_OFFSET]	;@0DF7A
	mov	dx, word ptr ds:[FRAME_OFFSET+2]	;@0DF7D
	sub	ax, word ptr ds:[ARG_FRAME_START]	;@0DF81
	sbb	dx, 0	;@0DF85
	call	NUMBER_EQUALS_VALUE	;@0DF88

; PARSE_RETURNS: ARG's RETURNS part: the arguments that stay on the stack.
PARSE_RETURNS:	call	NEXT_TOKEN	;@0DF8B
	jne	END_STATEMENT_JUMP_2	;@0DF8E
	cmp	ax, word ptr ds:[SYM_RETURNS]	;@0DF90
	jne	END_STATEMENT_JUMP_2	;@0DF94
	add	si, 2	;@0DF96
	mov	bx, offset ARG_ITEM	;@0DF99
	call	PARSE_LIST	;@0DF9C
; END_STATEMENT_JUMP_2: ARG's exit, with or without a RETURNS part: on to END_OF_STATEMENT.
END_STATEMENT_JUMP_2:	jmp	END_OF_STATEMENT	;@0DF9F

; ERROR_ARG_SIZE: "Missing argument size variable".
ERROR_ARG_SIZE:	mov	cx, 5Ah	;@0DFA2
	call	ERROR_REPORT	;@0DFA5
	jmp	END_OF_STATEMENT	;@0DFA8

; ARG_ITEM_SKIP: see the comment at ARG_ITEM, below.
ARG_ITEM_SKIP:	call	ITEM_SIZE	;@0DFAB
	jne	ERROR_ARG_SIZE_RET	;@0DFAE
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0	;@0DFB0
	jne	ERROR_ARG_SIZE_RET_TO_ERROR_FORWARD_REF_2	;@0DFB5
	add	word ptr ds:[FRAME_OFFSET], bx	;@0DFB7
	adc	word ptr ds:[FRAME_OFFSET+2], cx	;@0DFBB
	xor	al, al	;@0DFBF
	ret	;@0DFC1

; ARG_ITEM_DOWN: see the comment at ARG_ITEM, below.
ARG_ITEM_DOWN:	call	ITEM_SIZE	;@0DFC2
	jne	ERROR_ARG_SIZE_RET	;@0DFC5
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0	;@0DFC7
	jne	RETURN_ZERO_2	;@0DFCC

; FRAME_ITEM_DOWN, FRAME_ITEM_UP: a frame item defined below the offset (which moves down first),
; or at it (which then moves up).
FRAME_ITEM_DOWN:	sub	word ptr ds:[FRAME_OFFSET], bx	;@0DFCE
	sbb	word ptr ds:[FRAME_OFFSET+2], cx	;@0DFD2
	call	DEFINE_FRAME_ITEM	;@0DFD6
	xor	al, al	;@0DFD9
	ret	;@0DFDB

; ARG_ITEM, ARG_ITEM_DOWN, ARG_ITEM_SKIP: ARG's (and RETURNS') routines for each name: defined at
; the frame offset, which moves up (or down) by its size; or only the offset moved.
ARG_ITEM:	call	ITEM_SIZE	;@0DFDC
	jne	ERROR_ARG_SIZE_RET	;@0DFDF
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0	;@0DFE1
	jne	ERROR_ARG_SIZE_RET_TO_ERROR_FORWARD_REF_2	;@0DFE6
FRAME_ITEM_UP:	push	bx	;@0DFE8
	push	cx	;@0DFE9
	call	DEFINE_FRAME_ITEM	;@0DFEA
	pop	cx	;@0DFED
	pop	bx	;@0DFEE
	add	word ptr ds:[FRAME_OFFSET], bx	;@0DFEF
	adc	word ptr ds:[FRAME_OFFSET+2], cx	;@0DFF3
; RETURN_ZERO_2: a frame item's success return (AL = 0); ARG_ITEM_DOWN comes here to skip an
; item whose type is a forward reference.
RETURN_ZERO_2:	xor	al, al	;@0DFF7
; ERROR_ARG_SIZE_RET: a frame item routine's plain return (ITEM_SIZE's failure flags kept).
ERROR_ARG_SIZE_RET:	ret	;@0DFF9
; ERROR_ARG_SIZE_RET_TO_ERROR_FORWARD_REF_2: a frame item whose type is a forward reference: ERROR_FORWARD_REF_2.
ERROR_ARG_SIZE_RET_TO_ERROR_FORWARD_REF_2:	jmp	ERROR_FORWARD_REF_2	;@0DFFA

; DIR_USES: the USES directive.
DIR_USES:	call	DIRECTIVE_START	;@0DFFD
	jne	@@3	;@0E000
	call	NOTE_FRAME_NEEDED	;@0E002
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 10h	;@0E005
	jne	@@1	;@0E00A
	mov	cx, 8085h	;@0E00C
	call	ERROR_REPORT	;@0E00F
@@1:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 80h	;@0E012
	jne	@@2	;@0E017
	mov	byte ptr ds:[USES_COUNT], 0	;@0E019
@@2:	mov	bx, offset USES_REGISTER	;@0E01E
	call	PARSE_LIST	;@0E021
	jmp	END_OF_STATEMENT	;@0E024
@@3:	jmp	SKIP_REST_OF_LINE	;@0E027

; USES_REGISTER: one register of a USES list (eight at most).
USES_REGISTER:	call	NEXT_TOKEN	;@0E02A
	jne	@@3	;@0E02D
	call	NOT_A_NAME	;@0E02F
	je	@@2	;@0E032
	add	si, 2	;@0E034
	mov	ax, dx	;@0E037
	mov	bl, byte ptr ds:[USES_COUNT]	;@0E039
	cmp	bl, 8	;@0E03D
	je	@@1	;@0E040
	inc	byte ptr ds:[USES_COUNT]	;@0E042
	xor	bh, bh	;@0E046
	shl	bx, 1	;@0E048
	mov	word ptr [bx+USES_REGISTERS], ax	;@0E04A
	xor	al, al	;@0E04E
	ret	;@0E050
@@1:	mov	cx, 82h	;@0E051
	call	ERROR_REPORT	;@0E054
	xor	al, al	;@0E057
	ret	;@0E059
@@2:	xor	al, al	;@0E05A
	dec	al	;@0E05C
@@3:	ret	;@0E05E

; DIR_EXTRN: the EXTRN directive.
DIR_EXTRN:	call	DIRECTIVE_START	;@0E05F
	jne	@@1	;@0E062
	call	RESTART_STATEMENT	;@0E064
	mov	bx, offset EXTRN_PARSE_ITEM	;@0E067
	call	PARSE_LIST	;@0E06A
	jmp	END_OF_STATEMENT	;@0E06D
@@1:	jmp	SKIP_REST_OF_LINE	;@0E070
; EXTRN_PARSE_ITEM: one EXTRN item parsed (language, name, type), then EXTRN_ITEM.
EXTRN_PARSE_ITEM	label	near
	call	NAME_TYPE_LANG	;@0E073
	jne	DIR_EXTRN_RET	;@0E076
; EXTRN_ITEM: one name of an EXTRN list (after EXTRN_PARSE_ITEM), or a GLOBAL name not defined in
; this module (GLOBAL_ITEM's later passes): made an external of its type ([ITEM_TYPE_CODE],
; [ITEM_TYPE_STRUC]): a label type (code bit 20h) at EXTRN_LABEL_ITEM, any other at EXTRN_DEFINE.
; Nothing is done when the type is a forward reference ([ITEM_TYPE_SYMBOL] set). Zero flag set on
; return.
EXTRN_ITEM:	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0	;@0E078
	jne	EXTRN_ITEM_DONE	;@0E07D
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]	;@0E07F
	call	far ptr HANDLE_ADDRESS	;@0E082
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]	;@0E087
	mov	di, word ptr ds:[ITEM_TYPE_STRUC]	;@0E08B
	test	bl, 20h	;@0E08F
	jne	EXTRN_LABEL_ITEM	;@0E092
; EXTRN_DEFINE: the symbol ES:BP made an external of a data type (CHECK_EXTERN_NAME, then
; DEFINE_EXTERN_SYMBOL); COMM's items come here too. AL = 0.
EXTRN_DEFINE:	call	CHECK_EXTERN_NAME	;@0E094
	jne	EXTRN_ITEM_DONE	;@0E097
	call	XREF_DEF_IF_LISTING	;@0E099
	call	DEFINE_EXTERN_SYMBOL	;@0E09C
; EXTRN_ITEM_DONE: an EXTRN item's success return (AL = 0), also when the item is skipped.
EXTRN_ITEM_DONE:	xor	al, al	;@0E09F
	ret	;@0E0A1
; EXTRN_LABEL_ITEM: the symbol ES:BP made an external label of the type BL (DEFINE_EXTRN_LABEL), its
; type and size from the item's type and count (SET_SYMBOL_SIZE_LENGTH). AL = 0.
EXTRN_LABEL_ITEM:	mov	ax, di	;@0E0A2
	or	bl, 10h	;@0E0A4
	call	CHECK_LABEL_NAME	;@0E0A7
	jne	EXTRN_ITEM_DONE	;@0E0AA
	call	XREF_DEF_IF_LISTING	;@0E0AC
	call	DEFINE_EXTRN_LABEL	;@0E0AF
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]	;@0E0B2
	mov	cx, word ptr ds:[ITEM_TYPE_STRUC]	;@0E0B6
	call	TYPE_SIZE	;@0E0BA
	mov	cx, word ptr ds:[ITEM_COUNT]	;@0E0BD
	mov	di, word ptr ds:[ITEM_COUNT+2]	;@0E0C1
	call	SET_SYMBOL_SIZE_LENGTH	;@0E0C5
	xor	al, al	;@0E0C8
; DIR_EXTRN_RET: an EXTRN item's return with NAME_TYPE_LANG's failure flags.
DIR_EXTRN_RET:	ret	;@0E0CA

; DIR_COMM: the COMM directive.
DIR_COMM:	call	DIRECTIVE_START	;@0E0CB
	jne	@@1	;@0E0CE
	call	RESTART_STATEMENT	;@0E0D0
	mov	bx, offset COMM_ITEM	;@0E0D3
	call	PARSE_LIST	;@0E0D6
	jmp	END_OF_STATEMENT	;@0E0D9
@@1:	jmp	SKIP_REST_OF_LINE	;@0E0DC
COMM_ITEM	label	near	; DIR_COMM's item routine for PARSE_LIST
	push	word ptr ds:[MODE_FLAGS]	;@0E0DF
	or	word ptr ds:[MODE_FLAGS], 8	;@0E0E3
	call	COMM_ITEM_TYPE	;@0E0E8
	pop	word ptr ds:[MODE_FLAGS]	;@0E0EB
	jne	@@4	;@0E0EF
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0	;@0E0F1
	jne	@@3	;@0E0F6
	mov	cx, word ptr ds:[ITEM_NAME_SYMBOL]	;@0E0F8
	jcxz	@@3	;@0E0FC
	mov	ax, cx	;@0E0FE
	call	far ptr HANDLE_ADDRESS	;@0E100
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]	;@0E105
	mov	di, word ptr ds:[ITEM_TYPE_STRUC]	;@0E109
	test	bl, 20h	;@0E10D
	jne	@@2	;@0E110
	jmp	EXTRN_DEFINE	;@0E112
@@2:	mov	ax, di	;@0E114
	or	bl, 10h	;@0E116
	call	CHECK_LABEL_NAME	;@0E119
	jne	@@3	;@0E11C
	call	XREF_DEF_IF_LISTING	;@0E11E
	push	si	;@0E121
	push	ax	;@0E122
	push	bx	;@0E123
	mov	cx, ax	;@0E124
	call	TYPE_SIZE	;@0E126
	mov	cx, word ptr ds:[ITEM_BRACKET_COUNT]	;@0E129
	mov	di, word ptr ds:[ITEM_BRACKET_COUNT+2]	;@0E12D
	call	MUL_CHECKED	;@0E131
	mov	dx, word ptr [bx]	;@0E134
	mov	si, word ptr [bx+2]	;@0E136
	pop	bx	;@0E139
	pop	ax	;@0E13A
	mov	cx, word ptr ds:[ITEM_COUNT]	;@0E13B
	mov	di, word ptr ds:[ITEM_COUNT+2]	;@0E13F
	mov	bh, byte ptr ds:[COMM_DISTANCE]	;@0E143
	call	DEFINE_COMM_SYMBOL	;@0E147
	pop	si	;@0E14A
@@3:	xor	al, al	;@0E14B
@@4:	ret	;@0E14D

; DIR_GLOBAL: the GLOBAL directive.
DIR_GLOBAL:	call	DIRECTIVE_START	;@0E14E
	jne	@@1	;@0E151
	call	RESTART_STATEMENT	;@0E153
	mov	bx, offset GLOBAL_ITEM	;@0E156
	call	PARSE_LIST	;@0E159
	jmp	END_OF_STATEMENT	;@0E15C
@@1:	jmp	SKIP_REST_OF_LINE	;@0E15F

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
GLOBAL_ITEM:	call	NAME_TYPE_LANG	;@0E162
	jne	@@2	;@0E165
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]	;@0E167
	call	SYMBOL_KIND	;@0E16A
	mov	bh, al	;@0E16D
	and	bh, 3Fh	;@0E16F
	cmp	bh, 0	;@0E172
	jne	@@5	;@0E175
	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@0E177
	jne	@@3	;@0E17C
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0	;@0E17E
	jne	@@1	;@0E183
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]	;@0E185
	call	far ptr HANDLE_ADDRESS	;@0E188
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]	;@0E18D
	mov	ax, word ptr ds:[ITEM_TYPE_STRUC]	;@0E191
	call	MAKE_GLOBAL	;@0E194
@@1:	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0E197
	xor	al, al	;@0E19C
@@2:	ret	;@0E19E
@@3:	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]	;@0E19F
	call	GLOBAL_WAS_USED	;@0E1A2
	je	@@10	;@0E1A5
@@4:	jmp	EXTRN_ITEM	;@0E1A7
@@5:	test	bh, 20h	;@0E1AA
	je	@@6	;@0E1AD
	test	bh, 10h	;@0E1AF
	jne	@@4	;@0E1B2
	and	bh, bh	;@0E1B4
	je	@@9	;@0E1B6
	cmp	bh, byte ptr ds:[ITEM_TYPE_CODE]	;@0E1B8
	jne	@@8	;@0E1BC
	cmp	di, word ptr ds:[ITEM_TYPE_STRUC]	;@0E1BE
	jne	@@8	;@0E1C2
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]	;@0E1C4
	call	far ptr HANDLE_ADDRESS	;@0E1C7
	call	SYMBOL_LENGTH	;@0E1CC
	cmp	ax, word ptr ds:[ITEM_COUNT]	;@0E1CF
	jne	@@8	;@0E1D3
	cmp	dx, word ptr ds:[ITEM_COUNT+2]	;@0E1D5
	jne	@@8	;@0E1D9
	jmp	short @@9	;@0E1DB
@@6:	and	bh, 1Fh	;@0E1DD
	cmp	bh, 1	;@0E1E0
	je	@@11	;@0E1E3
	cmp	bh, 9	;@0E1E5
	je	@@10	;@0E1E8
	cmp	bh, 8	;@0E1EA
	je	@@7	;@0E1ED
	cmp	bh, 0Ch	;@0E1EF
	jne	@@9	;@0E1F2
@@7:	cmp	byte ptr ds:[ITEM_TYPE_CODE], 0	;@0E1F4
	je	@@9	;@0E1F9
@@8:	test	word ptr ds:[WARNING_FLAGS], 20h	;@0E1FB
	je	@@9	;@0E201
	mov	di, word ptr ds:[ITEM_NAME_SYMBOL]	;@0E203
	mov	cx, 908Ah	;@0E207
	call	ERROR_REPORT	;@0E20A
@@9:	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]	;@0E20D
	call	far ptr HANDLE_ADDRESS	;@0E210
	call	MARK_PUBLIC	;@0E215
@@10:	xor	al, al	;@0E218
	ret	;@0E21A
@@11:	mov	di, word ptr ds:[ITEM_NAME_SYMBOL]	;@0E21B
	mov	cx, 1013h	;@0E21F
	call	ERROR_REPORT	;@0E222
	xor	al, al	;@0E225
	ret	;@0E227

; DIR_PUBLIC: the PUBLIC directive.
DIR_PUBLIC:	call	DIRECTIVE_START	;@0E228
	jne	@@1	;@0E22B
	call	RESTART_STATEMENT	;@0E22D
	mov	bx, offset PUBLIC_ITEM	;@0E230
	call	PARSE_LIST	;@0E233
	jmp	END_OF_STATEMENT	;@0E236
@@1:	jmp	SKIP_REST_OF_LINE	;@0E239

; PUBLIC_ITEM, PUBLICDLL_ITEM: one name of a PUBLIC or PUBLICDLL list (its language first,
; PARSE_LANG_MODIFIERS), made public through MAKE_PUBLIC or MAKE_PUBLICDLL (AX its token, DX its
; symbol).
PUBLIC_ITEM:	call	PARSE_LANG_MODIFIERS	;@0E23C
	jne	@@1	;@0E23F
	mov	ax, word ptr ds:[ITEM_NAME_TOKEN]	;@0E241
	mov	dx, word ptr ds:[ITEM_NAME_SYMBOL]	;@0E244
	call	MAKE_PUBLIC	;@0E248
	xor	al, al	;@0E24B
@@1:	ret	;@0E24D

; DIR_PUBLICDLL: the PUBLICDLL directive.
DIR_PUBLICDLL:	call	DIRECTIVE_START	;@0E24E
	jne	@@1	;@0E251
	call	RESTART_STATEMENT	;@0E253
	mov	bx, offset PUBLICDLL_ITEM	;@0E256
	call	PARSE_LIST	;@0E259
	jmp	END_OF_STATEMENT	;@0E25C
@@1:	jmp	SKIP_REST_OF_LINE	;@0E25F
PUBLICDLL_ITEM:	call	PARSE_LANG_MODIFIERS	;@0E262
	jne	@@1	;@0E265
	mov	ax, word ptr ds:[ITEM_NAME_TOKEN]	;@0E267
	mov	dx, word ptr ds:[ITEM_NAME_SYMBOL]	;@0E26A
	call	MAKE_PUBLICDLL	;@0E26E
	xor	al, al	;@0E271
@@1:	ret	;@0E273

; DIR_ASSUME: the ASSUME directive.
DIR_ASSUME:	call	DIRECTIVE_START	;@0E274
	jne	@@1	;@0E277
	mov	bx, offset ASSUME_ITEM	;@0E279
	call	PARSE_LIST	;@0E27C
	jmp	END_OF_STATEMENT	;@0E27F
@@1:	jmp	SKIP_REST_OF_LINE	;@0E282

; ASSUME_ITEM: one item of an ASSUME: a segment register, a colon, and a segment, group or
; NOTHING.
ASSUME_ITEM:	call	NEXT_TOKEN	;@0E285
	jne	@@7	;@0E288
	cmp	ax, word ptr ds:[KW_NOTHING]	;@0E28A
	je	@@1	;@0E28E
	call	NOT_A_NAME	;@0E290
	jne	@@2	;@0E293
	xor	al, al	;@0E295
	dec	al	;@0E297
	ret	;@0E299
@@1:	call	ASSUME_NOTHING_ALL	;@0E29A
	add	si, 2	;@0E29D
	xor	al, al	;@0E2A0
	ret	;@0E2A2
@@2:	add	si, 2	;@0E2A3
	push	ax	;@0E2A6
	call	NEXT_TOKEN	;@0E2A7
	pop	bx	;@0E2AA
	jne	@@7	;@0E2AB
	cmp	ax, word ptr ds:[KW_COLON]	;@0E2AD
	mov	ax, bx	;@0E2B1
	je	@@3	;@0E2B3
	mov	cx, 0Bh	;@0E2B5
	call	ERROR_REPORT	;@0E2B8
	jmp	short @@4	;@0E2BB
@@3:	add	si, 2	;@0E2BD
@@4:	push	ax	;@0E2C0
	call	PARSE_OPERAND	;@0E2C1
	pop	ax	;@0E2C4
	je	@@5	;@0E2C5
	mov	cx, 2	;@0E2C7
	call	ERROR_REPORT	;@0E2CA
	push	ax	;@0E2CD
	call	NEW_OPERAND	;@0E2CE
	pop	ax	;@0E2D1
@@5:	call	IS_REGISTER_SYMBOL	;@0E2D2
	je	@@6	;@0E2D5
	mov	cx, 63h	;@0E2D7
	call	ERROR_REPORT	;@0E2DA
	xor	al, al	;@0E2DD
	ret	;@0E2DF
@@6:	mov	cx, ax	;@0E2E0
	jmp	ASSUME_ITEM_VALUE	;@0E2E2
@@7:	ret	;@0E2E5

; DIR_PURGE: the PURGE directive.
DIR_PURGE:	call	DIRECTIVE_START	;@0E2E6
	jne	@@4	;@0E2E9
@@1:	call	@@5	;@0E2EB
	je	@@2	;@0E2EE
	mov	cx, 10h	;@0E2F0
	call	ERROR_REPORT	;@0E2F3
@@2:	call	NEXT_TOKEN	;@0E2F6
	jne	@@3	;@0E2F9
	cmp	ax, word ptr ds:[KW_COMMA]	;@0E2FB
	jne	@@3	;@0E2FF
	add	si, 2	;@0E301
	jmp	@@1	;@0E304
@@3:	jmp	END_OF_STATEMENT	;@0E306
@@4:	jmp	SKIP_REST_OF_LINE	;@0E309
@@5:	call	NEXT_TOKEN_RAW	;@0E30C
	jne	@@8	;@0E30F
	call	NOT_A_NAME	;@0E311
	je	@@7	;@0E314
	add	si, 2	;@0E316
	call	far ptr HANDLE_ADDRESS	;@0E319
	push	es	;@0E31E
	push	bp	;@0E31F
	call	IS_MACRO_WITH_BODY	;@0E320
	pop	bp	;@0E323
	pop	es	;@0E324
	jne	@@6	;@0E325
	call	CHECK_MACRO_NAME	;@0E327
	jne	@@6	;@0E32A
	call	DEFINE_MACRO_SYMBOL	;@0E32C
@@6:	xor	al, al	;@0E32F
	ret	;@0E331
@@7:	xor	al, al	;@0E332
	dec	al	;@0E334
@@8:	ret	;@0E336

; DIR_PCT: the % directive.
DIR_PCT:	call	RESTART_STATEMENT	;@0E337
	call	NEW_REPEAT_BLOCK	;@0E33A
	call	TOKEN_POSITION	;@0E33D
	push	cx	;@0E340
	call	NEXT_TOKEN_RAW_8	;@0E341
	pop	si	;@0E344
	push	es	;@0E345
	push	bp	;@0E346
	call	MACRO_STORE_LINE	;@0E347
	pop	bp	;@0E34A
	pop	es	;@0E34B
	mov	ax, word ptr ds:[SYM_MACRO]	;@0E34C
	push	es	;@0E34F
	push	bp	;@0E350
	call	EXPAND_PCT_LINE	;@0E351
	pop	bp	;@0E354
	pop	es	;@0E355
	jmp	FREE_PARAGRAPH	;@0E356

; DIR_REPT: the REPT directive.
DIR_REPT:	call	DIRECTIVE_START	;@0E359
	jne	@@3	;@0E35C
	call	PARSE_OPERAND	;@0E35E
	je	@@2	;@0E361
	test	word ptr ds:[MODE_FLAGS], 2000h	;@0E363
	jne	@@1	;@0E369
	mov	cx, 2	;@0E36B
	call	ERROR_REPORT	;@0E36E
@@1:	call	NEW_OPERAND	;@0E371
@@2:	call	OPERAND_VALUE	;@0E374
	mov	word ptr ds:[REPT_COUNT], ax	;@0E377
	mov	word ptr ds:[REPT_COUNT+2], cx	;@0E37A
	call	END_OF_STATEMENT	;@0E37E
	call	NEW_REPEAT_BLOCK	;@0E381
	mov	word ptr ds:[MACRO_BLOCK], bp	;@0E384
	mov	word ptr ds:[MACRO_BLOCK+2], es	;@0E388
	call	MACRO_BODY_START	;@0E38C
	mov	bx, word ptr ds:[REPT_COUNT]	;@0E38F
	mov	dx, word ptr ds:[REPT_COUNT+2]	;@0E393
	mov	ax, word ptr ds:[SYM_REPT]	;@0E397
	les	bp, dword ptr ds:[MACRO_BLOCK]	;@0E39A
	call	EXPAND_REPT	;@0E39E
	les	bp, dword ptr ds:[MACRO_BLOCK]	;@0E3A1
	jmp	FREE_PARAGRAPH	;@0E3A5
@@3:	jmp	SKIP_MACRO_BODY	;@0E3A8

; DIR_IRP: the IRP directive.
DIR_IRP:	call	DIRECTIVE_START	;@0E3AB
	jne	@@4	;@0E3AE
	call	NEW_REPEAT_BLOCK	;@0E3B0
	mov	word ptr ds:[MACRO_BLOCK], bp	;@0E3B3
	mov	word ptr ds:[MACRO_BLOCK+2], es	;@0E3B7
	call	NEXT_TOKEN_RAW	;@0E3BB
	jne	@@3	;@0E3BE
	mov	ax, dx	;@0E3C0
	call	NOT_A_NAME	;@0E3C2
	je	@@3	;@0E3C5
	les	bp, dword ptr ds:[MACRO_BLOCK]	;@0E3C7
	call	ADD_MACRO_ARG	;@0E3CB
	add	si, 2	;@0E3CE
	call	NEXT_TOKEN	;@0E3D1
	jne	@@2	;@0E3D4
	cmp	ax, word ptr ds:[KW_COMMA]	;@0E3D6
	jne	@@2	;@0E3DA
	add	si, 2	;@0E3DC
	call	PARSE_IRP	;@0E3DF
	call	MACRO_BODY_START	;@0E3E2
	les	bp, dword ptr ds:[MACRO_BLOCK]	;@0E3E5
	mov	ax, word ptr ds:[SYM_IRP]	;@0E3E9
	call	EXPAND_IRP	;@0E3EC
@@1:	les	bp, dword ptr ds:[MACRO_BLOCK]	;@0E3EF
	jmp	FREE_PARAGRAPH	;@0E3F3
@@2:	mov	cx, 48h	;@0E3F6
	call	ERROR_REPORT	;@0E3F9
	jmp	@@1	;@0E3FC
@@3:	mov	cx, 47h	;@0E3FE
	call	ERROR_REPORT	;@0E401
	jmp	@@1	;@0E404
@@4:	jmp	SKIP_MACRO_BODY	;@0E406

; DIR_IRPC: the IRPC directive.
DIR_IRPC:	call	DIRECTIVE_START	;@0E409
	jne	@@4	;@0E40C
	call	NEW_REPEAT_BLOCK	;@0E40E
	mov	word ptr ds:[MACRO_BLOCK], bp	;@0E411
	mov	word ptr ds:[MACRO_BLOCK+2], es	;@0E415
	call	NEXT_TOKEN_RAW	;@0E419
	jne	@@3	;@0E41C
	mov	ax, dx	;@0E41E
	call	NOT_A_NAME	;@0E420
	je	@@3	;@0E423
	les	bp, dword ptr ds:[MACRO_BLOCK]	;@0E425
	call	ADD_MACRO_ARG	;@0E429
	add	si, 2	;@0E42C
	call	NEXT_TOKEN	;@0E42F
	jne	@@2	;@0E432
	cmp	ax, word ptr ds:[KW_COMMA]	;@0E434
	jne	@@2	;@0E438
	add	si, 2	;@0E43A
	call	PARSE_IRPC	;@0E43D
	call	MACRO_BODY_START	;@0E440
	les	bp, dword ptr ds:[MACRO_BLOCK]	;@0E443
	mov	ax, word ptr ds:[SYM_IRPC]	;@0E447
	call	EXPAND_IRPC	;@0E44A
@@1:	les	bp, dword ptr ds:[MACRO_BLOCK]	;@0E44D
	jmp	FREE_PARAGRAPH	;@0E451
@@2:	mov	cx, 48h	;@0E454
	call	ERROR_REPORT	;@0E457
	jmp	@@1	;@0E45A
@@3:	mov	cx, 47h	;@0E45C
	call	ERROR_REPORT	;@0E45F
	jmp	@@1	;@0E462
@@4:	jmp	SKIP_MACRO_BODY	;@0E464

; NAMED_MACRO: name MACRO (MASM's order), into DEFINE_MACRO.
NAMED_MACRO:	call	DIRECTIVE_START	;@0E467
	jne	ERROR_MACRO_ID_TO_SKIP_MACRO_BODY	;@0E46A
	call	NAME_SYMBOL	;@0E46C
	sub	si, 2	;@0E46F
	mov	ax, dx	;@0E472
	jmp	short DEFINE_MACRO	;@0E474

; DIR_MACRO: the MACRO directive.
DIR_MACRO:	call	DIRECTIVE_START	;@0E476
	jne	ERROR_MACRO_ID_TO_SKIP_MACRO_BODY	;@0E479
	call	NEXT_TOKEN_RAW	;@0E47B
	jne	ERROR_MACRO_ID	;@0E47E
	call	NOT_A_NAME	;@0E480
	je	ERROR_MACRO_ID	;@0E483
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0E485
	jne	DEFINE_MACRO	;@0E48B
	mov	cx, 6Fh	;@0E48D
	jmp	ERROR_REPORT	;@0E490
; DEFINE_MACRO: the macro's name symbol AX checked and made a macro (DEFINE_MACRO_SYMBOL_2), its
; block kept at [MACRO_BLOCK]; then its parameters.
DEFINE_MACRO:	call	far ptr HANDLE_ADDRESS	;@0E493
	call	CHECK_MACRO_NAME	;@0E498
	jne	ERROR_MACRO_ID_TO_SKIP_MACRO_BODY	;@0E49B
	call	XREF_DEF_IF_LISTING	;@0E49D
	call	DEFINE_MACRO_SYMBOL_2	;@0E4A0
	mov	word ptr ds:[MACRO_BLOCK], bp	;@0E4A3
	mov	word ptr ds:[MACRO_BLOCK+2], es	;@0E4A7
@@1:	add	si, 2	;@0E4AB
	call	NEXT_TOKEN_RAW	;@0E4AE
	jne	MACRO_BODY_START	;@0E4B1
	mov	ax, dx	;@0E4B3
	call	NOT_A_NAME	;@0E4B5
	je	@@2	;@0E4B8
	add	si, 2	;@0E4BA
	les	bp, dword ptr ds:[MACRO_BLOCK]	;@0E4BD
	call	ADD_MACRO_ARG	;@0E4C1
	call	NEXT_TOKEN_RAW	;@0E4C4
	jne	MACRO_BODY_START	;@0E4C7
	cmp	ax, word ptr ds:[KW_COMMA]	;@0E4C9
	je	@@1	;@0E4CD
@@2:	mov	cx, 43h	;@0E4CF
	call	ERROR_REPORT	;@0E4D2
	jmp	short MACRO_BODY_START	;@0E4D5

; ERROR_MACRO_ID: "Missing macro ID".
ERROR_MACRO_ID:	mov	cx, 45h	;@0E4D7
	call	ERROR_REPORT	;@0E4DA
; ERROR_MACRO_ID_TO_SKIP_MACRO_BODY: go on at SKIP_MACRO_BODY, the macro's body passed over: a jump
; island placed after ERROR_MACRO_ID, which falls into it; NAMED_MACRO and DIR_MACRO jump here in a
; false conditional, DEFINE_MACRO when the name is refused (formerly
; ERROR_MACRO_ID_TO_MACRO_READ_BODY).
ERROR_MACRO_ID_TO_SKIP_MACRO_BODY:	jmp	SKIP_MACRO_BODY	;@0E4DD

; MACRO_BODY_START: a macro's body begins (nesting 1), then its lines are read.
MACRO_BODY_START:	mov	word ptr ds:[MACRO_NESTING], 1	;@0E4E0

; MACRO_BODY_LINE, MACRO_KEEP_LINE: read a macro's body: its LOCAL lines first (each name added),
; then each line kept until the ENDM that closes it (a nested MACRO counted).
MACRO_BODY_LINE:	call	NEXT_LINE	;@0E4E6
	mov	word ptr ds:[MACRO_LINE_START], si	;@0E4E9
	xor	si, si	;@0E4ED
	call	TOKEN_POSITION	;@0E4EF
	push	cx	;@0E4F2
	call	NEXT_TOKEN_RAW_8	;@0E4F3
	pop	cx	;@0E4F6
	jne	MACRO_KEEP_LINE	;@0E4F7
	cmp	ax, word ptr ds:[SYM_LOCAL]	;@0E4F9
	jne	MACRO_LINE_KIND	;@0E4FD
; MACRO_LOCAL_NEXT, MACRO_LOCAL_NAME: a macro body's LOCAL line: each name added as a local.
MACRO_LOCAL_NEXT	label	near
@@1:	add	si, 2	;@0E4FF
	call	NEXT_TOKEN_RAW	;@0E502
	jne	MACRO_BODY_LINE	;@0E505
	mov	ax, dx	;@0E507
MACRO_LOCAL_NAME	label	near
	call	NOT_A_NAME	;@0E509
	je	@@2	;@0E50C
	add	si, 2	;@0E50E
	les	bp, dword ptr ds:[MACRO_BLOCK]	;@0E511
	call	ADD_MACRO_LOCAL	;@0E515
	call	NEXT_TOKEN_RAW	;@0E518
	jne	MACRO_BODY_LINE	;@0E51B
	cmp	ax, word ptr ds:[KW_COMMA]	;@0E51D
	je	MACRO_LOCAL_NEXT	;@0E521
@@2:	mov	cx, 44h	;@0E523
	call	ERROR_REPORT	;@0E526
	jmp	MACRO_BODY_LINE	;@0E529
; MACRO_BODY_END: return from the body reader (MACRO_BODY_START, MACRO_BODY_LINE) once the closing
; ENDM is found (MACRO_LINE_KIND; any text before the ENDM kept as a last line); a jump island
; placed after MACRO_LOCAL_NAME (formerly ERROR_MACRO_ID_RET).
MACRO_BODY_END:	ret	;@0E52B
; MACRO_KEEP_LINE: keep the body line at [MACRO_LINE_START] (MACRO_STORE_LINE), then read the next
; one.
MACRO_KEEP_LINE:	les	bp, dword ptr ds:[MACRO_BLOCK]	;@0E52C
	mov	si, word ptr ds:[MACRO_LINE_START]	;@0E530
	call	MACRO_STORE_LINE	;@0E534
	call	NEXT_LINE	;@0E537
	mov	word ptr ds:[MACRO_LINE_START], si	;@0E53A
	xor	si, si	;@0E53E

; MACRO_KEEP_TOKEN, MACRO_LINE_KIND: a macro body line kept; its first word checked for nested
; MACRO/REPT/IRP/ENDM.
MACRO_KEEP_TOKEN:	call	TOKEN_POSITION	;@0E540
	push	cx	;@0E543
	call	NEXT_TOKEN_RAW_8	;@0E544
	pop	cx	;@0E547
	jne	MACRO_KEEP_LINE	;@0E548
MACRO_LINE_KIND:	mov	word ptr ds:[MACRO_LINE_TOKEN_POS], cx	;@0E54A
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0E54E
	jne	@@1	;@0E554
	push	ax	;@0E556
	add	si, 2	;@0E557
	call	NEXT_TOKEN_RAW_8	;@0E55A
	mov	dx, ax	;@0E55D
	pop	ax	;@0E55F
	jne	@@1	;@0E560
	cmp	dx, word ptr ds:[SYM_MACRO]	;@0E562
	je	@@3	;@0E566
	cmp	dx, word ptr ds:[KW_COLON]	;@0E568
	jne	@@1	;@0E56C
	add	si, 2	;@0E56E
	jmp	MACRO_KEEP_TOKEN	;@0E571
@@1:	cmp	ax, word ptr ds:[SYM_PERCENT]	;@0E573
	jne	@@2	;@0E577
	mov	ax, dx	;@0E579
@@2:	cmp	ax, word ptr ds:[SYM_MACRO]	;@0E57B
	je	@@3	;@0E57F
	cmp	ax, word ptr ds:[SYM_REPT]	;@0E581
	je	@@3	;@0E585
	cmp	ax, word ptr ds:[SYM_IRP]	;@0E587
	je	@@3	;@0E58B
	cmp	ax, word ptr ds:[SYM_IRPC]	;@0E58D
	je	@@3	;@0E591
	cmp	ax, word ptr ds:[SYM_ENDM]	;@0E593
	jne	MACRO_KEEP_LINE	;@0E597
	dec	word ptr ds:[MACRO_NESTING]	;@0E599
	jne	MACRO_KEEP_LINE	;@0E59D
	mov	si, word ptr ds:[MACRO_LINE_START]	;@0E59F
	mov	bx, word ptr ds:[MACRO_LINE_TOKEN_POS]	;@0E5A3
	cmp	si, bx	;@0E5A7
	je	MACRO_BODY_END	;@0E5A9
	mov	al, byte ptr [bx]	;@0E5AB
	push	ax	;@0E5AD
	push	bx	;@0E5AE
	mov	byte ptr [bx], 0Dh	;@0E5AF
	les	bp, dword ptr ds:[MACRO_BLOCK]	;@0E5B2
	call	MACRO_STORE_LINE	;@0E5B6
	pop	bx	;@0E5B9
	pop	ax	;@0E5BA
	mov	byte ptr [bx], al	;@0E5BB
	jmp	MACRO_BODY_END	;@0E5BD
@@3:	inc	word ptr ds:[MACRO_NESTING]	;@0E5C0
	jmp	MACRO_KEEP_LINE	;@0E5C4

; SKIP_MACRO_BODY: pass over a macro's or repeat block's body without storing it: lines are read
; (NEXT_LINE, each through DIRECTIVE_START for the listing) up to the ENDM that closes it, nested
; MACRO, REPT, IRP and IRPC blocks counted (MACRO_NESTING; in MASM mode "name MACRO" and a leading
; "label:" are recognized, a leading % passed over). Used for REPT, IRP, IRPC and MACRO in a false
; conditional, and for a MACRO whose name is missing or refused (formerly MACRO_READ_BODY).
SKIP_MACRO_BODY:	mov	word ptr ds:[MACRO_NESTING], 1	;@0E5C7
@@1:	call	NEXT_LINE	;@0E5CD
	call	DIRECTIVE_START	;@0E5D0
	xor	si, si	;@0E5D3
@@2:	call	NEXT_TOKEN_RAW_8	;@0E5D5
	jne	@@1	;@0E5D8
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0E5DA
	jne	@@3	;@0E5E0
	push	ax	;@0E5E2
	add	si, 2	;@0E5E3
	call	NEXT_TOKEN_RAW_8	;@0E5E6
	mov	dx, ax	;@0E5E9
	pop	ax	;@0E5EB
	jne	@@3	;@0E5EC
	cmp	dx, word ptr ds:[SYM_MACRO]	;@0E5EE
	je	@@5	;@0E5F2
	cmp	dx, word ptr ds:[KW_COLON]	;@0E5F4
	jne	@@3	;@0E5F8
	add	si, 2	;@0E5FA
	jmp	@@2	;@0E5FD
@@3:	cmp	ax, word ptr ds:[SYM_PERCENT]	;@0E5FF
	jne	@@4	;@0E603
	mov	ax, dx	;@0E605
@@4:	cmp	ax, word ptr ds:[SYM_MACRO]	;@0E607
	je	@@5	;@0E60B
	cmp	ax, word ptr ds:[SYM_REPT]	;@0E60D
	je	@@5	;@0E611
	cmp	ax, word ptr ds:[SYM_IRP]	;@0E613
	je	@@5	;@0E617
	cmp	ax, word ptr ds:[SYM_IRPC]	;@0E619
	jne	@@6	;@0E61D
@@5:	inc	word ptr ds:[MACRO_NESTING]	;@0E61F
	jmp	@@1	;@0E623
@@6:	cmp	ax, word ptr ds:[SYM_ENDM]	;@0E625
	jne	@@1	;@0E629
	dec	word ptr ds:[MACRO_NESTING]	;@0E62B
	jne	@@1	;@0E62F
	ret	;@0E631

; DIR_END: the END directive.
DIR_END:	call	DIRECTIVE_START	;@0E632
	jne	@@5	;@0E635
	call	PARSE_OPERAND	;@0E637
	je	@@1	;@0E63A
	cmp	byte ptr ds:[STARTUP_SEEN], 0	;@0E63C
	je	@@2	;@0E641
	call	EMIT_STARTUP_END	;@0E643
	jmp	short @@4	;@0E646
@@1:	call	END_START_ADDRESS	;@0E648
	jmp	short @@3	;@0E64B
@@2:	call	NO_START_ADDRESS	;@0E64D
@@3:	mov	byte ptr ds:[END_SEEN], 0FFh	;@0E650
@@4:	jmp	END_OF_STATEMENT	;@0E655
@@5:	jmp	SKIP_REST_OF_LINE	;@0E658

; DIR_PROC: the PROC directive.
DIR_PROC:	call	DIRECTIVE_START	;@0E65B
	jne	@@3	;@0E65E
	call	RESTART_STATEMENT	;@0E660
	call	PARSE_LANG_MODIFIERS	;@0E663
	jne	@@2	;@0E666
	call	TYPE_PREFIX_TOKEN	;@0E668
	je	@@1	;@0E66B
	call	TYPE_PROC	;@0E66D
@@1:	jmp	PROC_DEFINE_LABEL	;@0E670
@@2:	mov	cx, 4Ah	;@0E673
	call	ERROR_REPORT	;@0E676
	jmp	END_OF_STATEMENT	;@0E679
@@3:	jmp	SKIP_REST_OF_LINE	;@0E67C

; NAMED_PROC: name PROC (MASM's order): its language, distance and prolog type, then PROC_BODY.
NAMED_PROC:	call	DIRECTIVE_START	;@0E67F
	jne	@@4	;@0E682
	push	dx	;@0E684
	call	PARSE_PROLOG_TYPE_TOKEN	;@0E685
	call	PARSE_LANGUAGE_TOKEN	;@0E688
	call	TYPE_PREFIX_TOKEN	;@0E68B
	jne	@@1	;@0E68E
	test	word ptr ds:[MODE_FLAGS], 6000h	;@0E690
	jne	@@2	;@0E696
	push	es	;@0E698
	push	bp	;@0E699
	mov	al, byte ptr ds:[PARSED_LANGUAGE]	;@0E69A
	push	ax	;@0E69D
	call	PARSE_LANGUAGE_TOKEN	;@0E69E
	pop	ax	;@0E6A1
	pop	bp	;@0E6A2
	pop	es	;@0E6A3
	xchg	byte ptr ds:[PARSED_LANGUAGE], al	;@0E6A4
	jne	@@2	;@0E6A8
	xchg	byte ptr ds:[PARSED_LANGUAGE], al	;@0E6AA
	jmp	short @@2	;@0E6AE
@@1:	call	TYPE_PROC	;@0E6B0
@@2:	pop	dx	;@0E6B3
	push	es	;@0E6B4
	push	bp	;@0E6B5
	test	byte ptr ds:[PARSED_LANGUAGE], 10h	;@0E6B6
	je	@@3	;@0E6BB
	test	word ptr ds:[MODE_FLAGS], 6000h	;@0E6BD
	jne	@@3	;@0E6C3
	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]	;@0E6C5
	push	ax	;@0E6C8
	and	byte ptr ds:[MODEL_AND_LANGUAGE], 8Fh	;@0E6C9
	mov	al, byte ptr ds:[PARSED_LANGUAGE]	;@0E6CE
	or	byte ptr ds:[MODEL_AND_LANGUAGE], al	;@0E6D1
	call	DECORATE_PROC_NAME	;@0E6D5
	pop	ax	;@0E6D8
	mov	byte ptr ds:[MODEL_AND_LANGUAGE], al	;@0E6D9
@@3:	call	NAME_SYMBOL	;@0E6DC
	pop	bp	;@0E6DF
	pop	es	;@0E6E0
	mov	word ptr ds:[ITEM_NAME_SYMBOL], dx	;@0E6E1
	mov	word ptr ds:[ITEM_NAME_TOKEN], ax	;@0E6E5
	jmp	short PROC_DEFINE_LABEL	;@0E6E8
@@4:	jmp	SKIP_REST_OF_LINE	;@0E6EA

; ERROR_NEED_POINTER_TYPE: "Expecting pointer type" for PROC's distance.
ERROR_NEED_POINTER_TYPE:	mov	cx, 42h	;@0E6ED
	call	ERROR_REPORT	;@0E6F0
	jmp	short PROC_BODY	;@0E6F3
; PROC_DEFINE_LABEL: PROC's name taken: "Directive not allowed inside structure definition"
; in a structure; else the distance (TYPE_OPERAND, which must be a label type) and the name defined
; here as a label.
PROC_DEFINE_LABEL:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0E6F5
	jne	PROC_BODY_ERROR	;@0E6FA
	call	TYPE_OPERAND	;@0E6FC
	and	ax, ax	;@0E6FF
	jne	PROC_BODY	;@0E701
	test	bl, 20h	;@0E703
	je	ERROR_NEED_POINTER_TYPE	;@0E706
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]	;@0E708
	call	far ptr HANDLE_ADDRESS	;@0E70B
	mov	ax, di	;@0E710
	call	CHECK_LABEL_NAME	;@0E712
	jne	PROC_BODY	;@0E715
	call	DEFINE_HERE	;@0E717
	test	byte ptr ds:[PASS_FLAGS], 1	;@0E71A
	je	PROC_BODY	;@0E71F
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0E721
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@0E724
	call	NOTE_LABEL_DEFINED	;@0E728

; PROC_BODY: a PROC's attributes taken: the procedure opened (OPEN_PROCEDURE), its prolog type and
; language set in PROC_LANGUAGE_FLAGS; with a language under MASM51 and QUIRKS together
; (MODE_FLAGS 6000h clear) the name is made public (MAKE_PUBLIC). Then the rest of the line:
; nothing (PROC_FRAME_CHECK), USES (USES_LIST), or the arguments (ARG_LIST, past a comma if there
; is one).
PROC_BODY:	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]	;@0E72B
	call	OPEN_PROCEDURE	;@0E72E
	and	byte ptr ds:[PROC_LANGUAGE_FLAGS], 0C8h	;@0E731
	mov	al, byte ptr ds:[PARSED_PROLOG_TYPE]	;@0E736
	or	byte ptr ds:[PROC_LANGUAGE_FLAGS], al	;@0E739
	mov	al, byte ptr ds:[PARSED_LANGUAGE]	;@0E73D
	and	al, 30h	;@0E740
	or	byte ptr ds:[PROC_LANGUAGE_FLAGS], al	;@0E742
	test	al, 10h	;@0E746
	je	@@1	;@0E748
	test	word ptr ds:[MODE_FLAGS], 6000h	;@0E74A
	jne	@@1	;@0E750
	mov	ax, word ptr ds:[ITEM_NAME_TOKEN]	;@0E752
	mov	dx, word ptr ds:[ITEM_NAME_SYMBOL]	;@0E755
	call	MAKE_PUBLIC	;@0E759
@@1:	call	NEXT_TOKEN	;@0E75C
	jne	PROC_FRAME_CHECK	;@0E75F
	cmp	ax, word ptr ds:[KW_USES]	;@0E761
	je	USES_LIST	;@0E765
	cmp	ax, word ptr ds:[KW_COMMA]	;@0E767
	jne	USES_LIST_TO_ARG_LIST	;@0E76B
	jmp	short PROC_ARG_AFTER_COMMA	;@0E76D
; PROC_BODY_ERROR: "Directive not allowed inside structure definition" (PROC or ENDP inside a
; structure).
PROC_BODY_ERROR:	mov	cx, 49h	;@0E76F
	jmp	ERROR_REPORT	;@0E772

; USES_LIST: the registers of a USES list (which need a language to take effect).
USES_LIST:	call	NOTE_FRAME_NEEDED	;@0E775
	add	si, 2	;@0E778
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 10h	;@0E77B
	jne	@@1	;@0E780
	mov	cx, 8085h	;@0E782
	call	ERROR_REPORT	;@0E785
@@1:	call	USES_REGISTER	;@0E788
	je	@@1	;@0E78B
	call	NEXT_TOKEN	;@0E78D
	jne	USES_LIST_DONE	;@0E790
	cmp	ax, word ptr ds:[KW_COMMA]	;@0E792
	jne	USES_LIST_DONE	;@0E796
; PROC_ARG_AFTER_COMMA: step past the comma, then PROC's arguments through ARG_LIST (after PROC's
; attributes or its USES list). (formerly PROC_USES_LIST).
PROC_ARG_AFTER_COMMA:	add	si, 2	;@0E798
; USES_LIST_TO_ARG_LIST: PROC's arguments through ARG_LIST (no comma to step past).
USES_LIST_TO_ARG_LIST:	jmp	ARG_LIST	;@0E79B

; PROC_FRAME_CHECK: the end of PROC's line: the frame noted as needed (NOTE_FRAME_NEEDED) when the
; prolog type ([PROC_LANGUAGE_FLAGS] low 3 bits) is not NORMAL (WINDOWS, ODDNEAR, ODDFAR), then
; END_OF_STATEMENT.
PROC_FRAME_CHECK:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 7	;@0E79E
	je	USES_LIST_DONE	;@0E7A3
	call	NOTE_FRAME_NEEDED	;@0E7A5
; USES_LIST_DONE: PROC's line done: on to END_OF_STATEMENT.
USES_LIST_DONE:	jmp	END_OF_STATEMENT	;@0E7A8

; DIR_ENDP: the ENDP directive.
DIR_ENDP:	call	DIRECTIVE_START	;@0E7AB
	jne	CHECK_ENDP_MATCH_SKIP	;@0E7AE
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0E7B0
	jne	PROC_BODY_ERROR	;@0E7B5
	call	NEXT_TOKEN	;@0E7B7
	jne	ENDP_CLOSE	;@0E7BA
	add	si, 2	;@0E7BC
	jmp	short CHECK_ENDP_MATCH	;@0E7BF

; NAMED_ENDP, NAMED_GROUP, NAMED_LABEL, NAMED_SEGMENT: name ENDP, name GROUP, name LABEL and name
; SEGMENT (MASM's order): the name resolved, then the statement.
NAMED_ENDP:	call	DIRECTIVE_START	;@0E7C1
	jne	CHECK_ENDP_MATCH_SKIP	;@0E7C4
	call	NAME_SYMBOL	;@0E7C6
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0E7C9
	jne	CHECK_ENDP_MATCH_ERROR	;@0E7CE

; CHECK_ENDP_MATCH: ENDP's name must be the open procedure's: else "Unmatched ENDP".
CHECK_ENDP_MATCH:	cmp	dx, word ptr ds:[CURRENT_PROC]	;@0E7D0
	je	ENDP_CLOSE	;@0E7D4
	mov	cx, 1039h	;@0E7D6
	mov	di, dx	;@0E7D9
	call	ERROR_REPORT	;@0E7DB
; ENDP_CLOSE: close the open procedure (CLOSE_PROCEDURE) and end the statement.
ENDP_CLOSE:	call	CLOSE_PROCEDURE	;@0E7DE
	jmp	END_OF_STATEMENT	;@0E7E1
; CHECK_ENDP_MATCH_ERROR: "Directive not allowed inside structure definition" for name ENDP.
CHECK_ENDP_MATCH_ERROR:	mov	cx, 49h	;@0E7E4
	jmp	ERROR_REPORT	;@0E7E7
; CHECK_ENDP_MATCH_SKIP: ENDP's exit when DIRECTIVE_START declines the line: on to
; SKIP_REST_OF_LINE.
CHECK_ENDP_MATCH_SKIP:	jmp	SKIP_REST_OF_LINE	;@0E7EA

; DIR_GROUP: the GROUP directive.
DIR_GROUP:	call	DIRECTIVE_START	;@0E7ED
	jne	GROUP_STATEMENT_SKIP	;@0E7F0
	call	NEXT_TOKEN	;@0E7F2
	jne	@@1	;@0E7F5
	call	NOT_A_NAME	;@0E7F7
	je	@@1	;@0E7FA
	add	si, 2	;@0E7FC
	jmp	short GROUP_STATEMENT	;@0E7FF
@@1:	mov	cx, 4Ah	;@0E801
	call	ERROR_REPORT	;@0E804
	jmp	END_OF_STATEMENT	;@0E807
NAMED_GROUP	label	near
	call	DIRECTIVE_START	;@0E80A
	jne	GROUP_STATEMENT_SKIP	;@0E80D
	call	NAME_SYMBOL	;@0E80F
; GROUP_STATEMENT, GROUP_MEMBER: name GROUP seg, ...: the group, and each segment added to it.
GROUP_STATEMENT	label	near
@@2:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0E812
	jne	@@4	;@0E817
@@3:	mov	ax, dx	;@0E819
	call	far ptr HANDLE_ADDRESS	;@0E81B
	call	CHECK_GROUP_NAME	;@0E820
	jne	GROUP_STATEMENT_SKIP	;@0E823
	call	XREF_DEF_IF_LISTING	;@0E825
	call	DEFINE_GROUP_SYMBOL	;@0E828
	mov	bx, offset GROUP_MEMBER	;@0E82B
	call	PARSE_LIST	;@0E82E
	jmp	END_OF_STATEMENT	;@0E831
@@4:	test	word ptr ds:[WARNING_FLAGS], 4000h	;@0E834
	je	@@3	;@0E83A
	mov	cx, 807Fh	;@0E83C
	push	dx	;@0E83F
	call	ERROR_REPORT	;@0E840
	pop	dx	;@0E843
	jmp	@@3	;@0E844
; GROUP_STATEMENT_SKIP: skip the rest of the line: a jump island placed after GROUP_STATEMENT.
GROUP_STATEMENT_SKIP	label	near
@@5:	jmp	SKIP_REST_OF_LINE	;@0E846
GROUP_MEMBER	label	near
	call	NEXT_TOKEN	;@0E849
	jne	@@6	;@0E84C
	call	NOT_A_NAME	;@0E84E
	je	RETURN_NOT_ZERO	;@0E851
	add	si, 2	;@0E853
	mov	bx, dx	;@0E856
	call	XREF_NOTE_USE	;@0E858
	push	es	;@0E85B
	push	bp	;@0E85C
	push	dx	;@0E85D
	call	far ptr ADDRESS_HANDLE	;@0E85E
	push	ax	;@0E863
	mov	ax, dx	;@0E864
	call	far ptr HANDLE_ADDRESS	;@0E866
	pop	ax	;@0E86B
	call	ADD_TO_GROUP	;@0E86C
	pop	dx	;@0E86F
	pop	bp	;@0E870
	pop	es	;@0E871
	je	NOTE_UNDEFINED_2	;@0E872
	xor	al, al	;@0E874
@@6:	ret	;@0E876

; RETURN_NOT_ZERO: return with the zero flag clear.
RETURN_NOT_ZERO:	xor	al, al	;@0E877
	dec	al	;@0E879
	ret	;@0E87B

; NOTE_UNDEFINED, NOTE_UNDEFINED_2: an undefined symbol: in the first pass a forward reference
; (marked, [LINE_STATUS_FLAGS] bit 0), in the last "Undefined symbol".
NOTE_UNDEFINED_2:	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@0E87C
	jne	@@1	;@0E881
	or	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0E883
	xor	al, al	;@0E888
	ret	;@0E88A
@@1:	mov	di, dx	;@0E88B
	mov	cx, 102Bh	;@0E88D
	call	ERROR_REPORT	;@0E890
	xor	al, al	;@0E893
; NOTE_UNDEFINED_2_RET: a return; NAMED_COLON comes here when EMIT_PROLOG_IF_PENDING fails (zero
; flag clear).
NOTE_UNDEFINED_2_RET:	ret	;@0E895
; NOTE_UNDEFINED_2_ERROR: "Directive not allowed inside structure definition" for a "name:" label in a
; structure.
NOTE_UNDEFINED_2_ERROR:	mov	cx, 49h	;@0E896
	jmp	ERROR_REPORT	;@0E899

; NAMED_COLON_SKIP: NAMED_COLON inside a false conditional: no label defined; the second colon of
; a "name::" skipped (MASM51 and QUIRKS together, MODE_FLAGS 6000h clear), then the rest of the
; line through the dispatcher ([STATEMENT_DISPATCHER]). (formerly NAMED_COLON_BODY).
NAMED_COLON_SKIP:	test	word ptr ds:[MODE_FLAGS], 6000h	;@0E89C
	jne	@@1	;@0E8A2
	call	NEXT_TOKEN_RAW	;@0E8A4
	jne	@@1	;@0E8A7
	cmp	ax, word ptr ds:[KW_COLON]	;@0E8A9
	jne	@@1	;@0E8AD
	add	si, 2	;@0E8AF
@@1:	jmp	word ptr ds:[STATEMENT_DISPATCHER]	;@0E8B2

; NAMED_COLON, NAMED_EQU: the "name:" and "name EQU ..." statements (the table at NAMED_STATEMENT_TABLE).
NAMED_COLON:	call	DIRECTIVE_START	;@0E8B6
	jne	NAMED_COLON_SKIP	;@0E8B9
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0E8BB
	jne	NOTE_UNDEFINED_2_ERROR	;@0E8C0
	call	EMIT_PROLOG_IF_PENDING	;@0E8C2
	jne	NOTE_UNDEFINED_2_RET	;@0E8C5
	call	NAME_SYMBOL	;@0E8C7
	cmp	ax, word ptr ds:[SYM_AT_AT]	;@0E8CA
	je	@@5	;@0E8CE
@@2:	mov	ax, dx	;@0E8D0
	call	far ptr HANDLE_ADDRESS	;@0E8D2
	test	word ptr ds:[MODE_FLAGS], 6000h	;@0E8D7
	jne	@@7	;@0E8DD
	call	TOKEN_POSITION	;@0E8DF
	push	cx	;@0E8E2
	call	NEXT_TOKEN_RAW	;@0E8E3
	pop	cx	;@0E8E6
	jne	@@4	;@0E8E7
	cmp	ax, word ptr ds:[KW_COLON]	;@0E8E9
	jne	@@3	;@0E8ED
	add	si, 2	;@0E8EF
	jmp	short @@8	;@0E8F2
@@3:	mov	ax, cx	;@0E8F4
	call	RESTART_LINE	;@0E8F6
@@4:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 10h	;@0E8F9
	je	@@7	;@0E8FE
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 20h	;@0E900
	je	@@7	;@0E905
	call	CHECK_FIELD_NAME_KIND	;@0E907
	jne	@@9	;@0E90A
	push	es	;@0E90C
	push	bp	;@0E90D
	call	NEW_RECORD_FIELD	;@0E90E
	pop	bp	;@0E911
	pop	es	;@0E912
	xor	ax, ax	;@0E913
	mov	bl, 28h	;@0E915
	call	DEBUG_TYPE	;@0E917
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0E91A
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@0E91D
	call	NOTE_MLABEL_DEFINED	;@0E921
	jmp	word ptr ds:[STATEMENT_DISPATCHER]	;@0E924
@@5:	test	word ptr ds:[MODE_FLAGS], 6000h	;@0E928
	jne	@@6	;@0E92E
	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]	;@0E930
	push	si	;@0E933
	call	MAKE_NUMBERED_NAME	;@0E934
	pop	si	;@0E937
	inc	word ptr ds:[ANON_LABEL_COUNTER]	;@0E938
@@6:	jmp	@@2	;@0E93C
@@7:	call	far ptr ADDRESS_HANDLE	;@0E93E
	call	IS_SCOPED_SYMBOL	;@0E943
	jne	@@8	;@0E946
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 20h	;@0E948
	jne	@@8	;@0E94D
	push	ax	;@0E94F
	call	END_LOCAL_SCOPE	;@0E950
	pop	ax	;@0E953
	call	SET_LOCAL_SCOPE_PROC	;@0E954
@@8:	mov	bl, 28h	;@0E957
	xor	ax, ax	;@0E959
	call	CHECK_LABEL_NAME	;@0E95B
	jne	@@9	;@0E95E
	call	DEFINE_HERE	;@0E960
	mov	bl, 28h	;@0E963
	xor	ax, ax	;@0E965
	call	DEBUG_TYPE	;@0E967
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0E96A
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@0E96D
	call	NOTE_LABEL_DEFINED	;@0E971
@@9:	jmp	word ptr ds:[STATEMENT_DISPATCHER]	;@0E974
NAMED_EQU:	call	DIRECTIVE_START	;@0E978
	jne	@@2	;@0E97B
	push	dx	;@0E97D
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0E97E
	jne	@@4	;@0E984
	call	TOKEN_POSITION	;@0E986
	mov	word ptr ds:[EQU_START_POS], cx	;@0E989
	call	NEXT_TOKEN	;@0E98D
	jne	@@4	;@0E990
	call	NOT_A_NAME	;@0E992
	je	@@3	;@0E995
	cmp	ax, word ptr ds:[KW_DOLLAR]	;@0E997
	je	@@3	;@0E99B
	push	si	;@0E99D
	push	dx	;@0E99E
	add	si, 2	;@0E99F
	call	NEXT_TOKEN	;@0E9A2
	pop	ax	;@0E9A5
	pop	si	;@0E9A6
	je	@@3	;@0E9A7
	test	word ptr ds:[MODE_FLAGS], 4000h	;@0E9A9
	jne	@@1	;@0E9AF
	call	SYMBOL_REDEFINABLE	;@0E9B1
	jne	@@4	;@0E9B4
@@1:	add	si, 2	;@0E9B6
	pop	dx	;@0E9B9
	push	ax	;@0E9BA
	mov	ax, dx	;@0E9BB
	call	far ptr HANDLE_ADDRESS	;@0E9BD
	pop	ax	;@0E9C2
	call	CHECK_ALIAS_NAME	;@0E9C3
	jne	@@2	;@0E9C6
	call	XREF_DEF_IF_LISTING	;@0E9C8
	jmp	DEFINE_EQU	;@0E9CB
@@2:	ret	;@0E9CE
@@3:	call	TRY_EXPRESSION	;@0E9CF
	jne	@@4	;@0E9D2
	pop	cx	;@0E9D4
	jmp	NUMERIC_EQU_VALUE	;@0E9D5
@@4:	pop	dx	;@0E9D8
	mov	ax, dx	;@0E9D9
	call	far ptr HANDLE_ADDRESS	;@0E9DB
	call	CHECK_TEXT_NAME	;@0E9E0
	jne	@@2	;@0E9E3
	call	XREF_DEF_IF_LISTING	;@0E9E5
	test	byte ptr ds:[PASS_FLAGS], 2	;@0E9E8
	jne	@@2	;@0E9ED
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0E9EF
	jne	@@5	;@0E9F5
	mov	ax, word ptr ds:[EQU_START_POS]	;@0E9F7
	call	RESTART_LINE	;@0E9FA
@@5:	call	TEXT_ARGUMENT	;@0E9FD
	jne	@@6	;@0EA00
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0EA02
	jne	@@7	;@0EA08
	push	bx	;@0EA0A
	push	cx	;@0EA0B
	call	NEXT_TOKEN_RAW	;@0EA0C
	pop	cx	;@0EA0F
	pop	bx	;@0EA10
	jne	@@7	;@0EA11
	mov	ax, word ptr ds:[EQU_START_POS]	;@0EA13
	call	RESTART_LINE	;@0EA16
@@6:	call	REST_OF_LINE	;@0EA19
@@7:	call	LIST_EQUATE_2	;@0EA1C
	jmp	STORE_TEXT_MACRO	;@0EA1F

; NAMED_EQUALS: see the comment at NAMED_SIZESTR, below.
NAMED_EQUALS:	call	DIRECTIVE_START	;@0EA22
	jne	@@9	;@0EA25
	push	dx	;@0EA27
	call	PARSE_OPERAND_2	;@0EA28
	pop	ax	;@0EA2B
	je	@@8	;@0EA2C
	mov	cx, 2	;@0EA2E
	call	ERROR_REPORT	;@0EA31
	push	ax	;@0EA34
	call	NEW_OPERAND	;@0EA35
	pop	ax	;@0EA38
@@8:	mov	cx, ax	;@0EA39
	call	EQUALS_VALUE	;@0EA3B
	jmp	END_OF_STATEMENT	;@0EA3E
@@9:	jmp	SKIP_REST_OF_LINE	;@0EA41

; NAMED_SIZESTR, NAMED_CATSTR, NAMED_SUBSTR, NAMED_INSTR, NAMED_EQUALS: the statements whose
; name comes first (name SIZESTR ..., name = ...), picked from the table at NAMED_STATEMENT_TABLE by the
; keyword's place in the table at 5826h or 582Eh.
NAMED_SIZESTR:	call	DIRECTIVE_START	;@0EA44
	jne	SIZESTR_TEXT	;@0EA47
	call	NAME_SYMBOL	;@0EA49
	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx	;@0EA4C
	call	TEXT_ARGUMENT	;@0EA50
	jne	ERROR_TEXT_MACRO	;@0EA53
	mov	ax, cx	;@0EA55
	xor	dx, dx	;@0EA57
	mov	cx, word ptr ds:[STATEMENT_NAME_SYMBOL]	;@0EA59
	call	NUMBER_EQUALS_VALUE	;@0EA5D
	jmp	END_OF_STATEMENT	;@0EA60
; ERROR_TEXT_MACRO: "Missing text macro" for SIZESTR (and INSTR's text arguments).
ERROR_TEXT_MACRO:	mov	cx, 7Ah	;@0EA63
	jmp	ERROR_REPORT	;@0EA66
; SIZESTR_TEXT: SIZESTR when DIRECTIVE_START declines the line: its text argument passed over
; (TEXT_ARGUMENT), then SKIP_REST_OF_LINE.
SIZESTR_TEXT:	call	TEXT_ARGUMENT	;@0EA69
	jmp	SKIP_REST_OF_LINE	;@0EA6C
NAMED_CATSTR:	call	DIRECTIVE_START	;@0EA6F
	jne	NAMED_CATSTR_RET	;@0EA72
	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx	;@0EA74
	test	byte ptr ds:[PASS_FLAGS], 2	;@0EA78
	jne	DEFINE_TEXT_MACRO	;@0EA7D
	mov	word ptr ds:[TEXT_STRING_LENGTH], 0	;@0EA7F
@@1:	call	TEXT_ARGUMENT	;@0EA85
	jne	ERROR_NEED_TEXT_MACRO	;@0EA88
	mov	di, bx	;@0EA8A
	push	ss	;@0EA8C
	pop	es	;@0EA8D
	mov	bx, word ptr ds:[TEXT_STRING_LENGTH]	;@0EA8E
	call	APPEND_STRING	;@0EA92
	mov	word ptr ds:[TEXT_STRING_POS], bx	;@0EA95
	mov	word ptr ds:[TEXT_STRING_LENGTH], cx	;@0EA99
	call	NEXT_TOKEN	;@0EA9D
	jne	DEFINE_TEXT_MACRO	;@0EAA0
	cmp	ax, word ptr ds:[KW_COMMA]	;@0EAA2
	jne	DEFINE_TEXT_MACRO	;@0EAA6
	add	si, 2	;@0EAA8
	jmp	@@1	;@0EAAB
; NAMED_CATSTR_RET: a return: CATSTR (or SUBSTR) not taken by DIRECTIVE_START, or its name not a text
; macro, or a pass that only checks the name.
NAMED_CATSTR_RET:	ret	;@0EAAD
; ERROR_NEED_TEXT_MACRO: "Missing text macro" for a CATSTR argument: the text emptied, then DEFINE_TEXT_MACRO.
ERROR_NEED_TEXT_MACRO:	mov	cx, 7Ah	;@0EAAE
	call	ERROR_REPORT	;@0EAB1
	mov	word ptr ds:[TEXT_STRING_LENGTH], 0	;@0EAB4
; DEFINE_TEXT_MACRO: CATSTR's end: make the name ([STATEMENT_NAME_SYMBOL], CHECK_TEXT_NAME) a text
; macro of the text built (TEXT_STRING_POS, TEXT_STRING_LENGTH), cross-referenced
; (XREF_DEF_IF_LISTING), listed (LIST_EQUATE_2) and stored (STORE_TEXT_MACRO); in the end-of-pass
; replay (PASS_FLAGS bit 1) the name is only checked and cross-referenced. (SUBSTR and EQU store
; their text themselves.)
DEFINE_TEXT_MACRO:	mov	ax, word ptr ds:[STATEMENT_NAME_SYMBOL]	;@0EABA
	call	far ptr HANDLE_ADDRESS	;@0EABD
	call	CHECK_TEXT_NAME	;@0EAC2
	jne	NAMED_CATSTR_RET	;@0EAC5
	call	XREF_DEF_IF_LISTING	;@0EAC7
	test	byte ptr ds:[PASS_FLAGS], 2	;@0EACA
	jne	NAMED_CATSTR_RET	;@0EACF
	mov	bx, word ptr ds:[TEXT_STRING_POS]	;@0EAD1
	mov	cx, word ptr ds:[TEXT_STRING_LENGTH]	;@0EAD5
	call	LIST_EQUATE_2	;@0EAD9
	jmp	STORE_TEXT_MACRO	;@0EADC
NAMED_SUBSTR:	call	DIRECTIVE_START	;@0EADF
	jne	NAMED_CATSTR_RET	;@0EAE2
	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx	;@0EAE4
	test	byte ptr ds:[PASS_FLAGS], 2	;@0EAE8
	jne	@@4	;@0EAED
	call	TEXT_ARGUMENT	;@0EAEF
	jne	@@3	;@0EAF2
	mov	word ptr ds:[TEXT_STRING_BASE], bx	;@0EAF4
	mov	word ptr ds:[TEXT_STRING_POS], 0	;@0EAF8
	mov	word ptr ds:[TEXT_STRING_LENGTH], cx	;@0EAFE
	call	NEXT_TOKEN	;@0EB02
	jne	@@4	;@0EB05
	cmp	ax, word ptr ds:[KW_COMMA]	;@0EB07
	jne	@@4	;@0EB0B
	add	si, 2	;@0EB0D
	call	PARSE_COUNT	;@0EB10
	and	cx, cx	;@0EB13
	jne	@@1	;@0EB15
	dec	ax	;@0EB17
	cmp	ax, word ptr ds:[TEXT_STRING_LENGTH]	;@0EB18
	jb	@@2	;@0EB1C
@@1:	mov	ax, word ptr ds:[TEXT_STRING_LENGTH]	;@0EB1E
@@2:	mov	word ptr ds:[TEXT_STRING_POS], ax	;@0EB21
	sub	word ptr ds:[TEXT_STRING_LENGTH], ax	;@0EB24
	call	NEXT_TOKEN	;@0EB28
	jne	@@4	;@0EB2B
	cmp	ax, word ptr ds:[KW_COMMA]	;@0EB2D
	jne	@@4	;@0EB31
	add	si, 2	;@0EB33
	call	PARSE_VALUE	;@0EB36
	and	cx, cx	;@0EB39
	jne	@@4	;@0EB3B
	cmp	ax, word ptr ds:[TEXT_STRING_LENGTH]	;@0EB3D
	jae	@@4	;@0EB41
	mov	word ptr ds:[TEXT_STRING_LENGTH], ax	;@0EB43
	jmp	short @@4	;@0EB46
@@3:	mov	cx, 7Ah	;@0EB48
	call	ERROR_REPORT	;@0EB4B
	mov	word ptr ds:[TEXT_STRING_LENGTH], 0	;@0EB4E
@@4:	mov	ax, word ptr ds:[STATEMENT_NAME_SYMBOL]	;@0EB54
	call	far ptr HANDLE_ADDRESS	;@0EB57
	call	CHECK_TEXT_NAME	;@0EB5C
	jne	NAMED_SUBSTR_RET	;@0EB5F
	call	XREF_DEF_IF_LISTING	;@0EB61
	test	byte ptr ds:[PASS_FLAGS], 2	;@0EB64
	jne	NAMED_SUBSTR_RET	;@0EB69
	mov	bx, word ptr ds:[TEXT_STRING_BASE]	;@0EB6B
	add	bx, word ptr ds:[TEXT_STRING_POS]	;@0EB6F
	mov	cx, word ptr ds:[TEXT_STRING_LENGTH]	;@0EB73
	call	LIST_EQUATE_2	;@0EB77
	jmp	STORE_TEXT_MACRO	;@0EB7A
; NAMED_SUBSTR_RET: a return: SUBSTR (or INSTR) not taken by DIRECTIVE_START, or its name not a text
; macro, or a pass that only checks the name.
NAMED_SUBSTR_RET:	ret	;@0EB7D
NAMED_INSTR:	call	DIRECTIVE_START	;@0EB7E
	jne	NAMED_SUBSTR_RET	;@0EB81
	call	NAME_SYMBOL	;@0EB83
	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx	;@0EB86
	mov	word ptr ds:[TEXT_STRING_POS], 0	;@0EB8A
	call	TEXT_ARGUMENT	;@0EB90
	je	@@2	;@0EB93
	call	PARSE_COUNT	;@0EB95
	dec	ax	;@0EB98
	mov	word ptr ds:[TEXT_STRING_POS], ax	;@0EB99
	call	NEXT_TOKEN	;@0EB9C
	jne	@@1	;@0EB9F
	cmp	ax, word ptr ds:[KW_COMMA]	;@0EBA1
	jne	@@1	;@0EBA5
	add	si, 2	;@0EBA7
	call	TEXT_ARGUMENT	;@0EBAA
	je	@@2	;@0EBAD
@@1:	jmp	ERROR_TEXT_MACRO	;@0EBAF
@@2:	mov	ax, ss	;@0EBB2
	mov	es, ax	;@0EBB4
	mov	di, bx	;@0EBB6
	xor	bx, bx	;@0EBB8
	call	APPEND_STRING	;@0EBBA
	mov	word ptr ds:[TEXT_STRING_BASE], bx	;@0EBBD
	cmp	word ptr ds:[TEXT_STRING_POS], cx	;@0EBC1
	jb	@@3	;@0EBC5
	mov	word ptr ds:[TEXT_STRING_POS], cx	;@0EBC7
@@3:	sub	cx, word ptr ds:[TEXT_STRING_POS]	;@0EBCB
	inc	cx	;@0EBCF
	mov	word ptr ds:[TEXT_STRING_LENGTH], cx	;@0EBD0
	add	word ptr ds:[TEXT_STRING_POS], bx	;@0EBD4
	call	NEXT_TOKEN	;@0EBD8
	jne	@@1	;@0EBDB
	cmp	ax, word ptr ds:[KW_COMMA]	;@0EBDD
	jne	@@1	;@0EBE1
	add	si, 2	;@0EBE3
	call	TEXT_ARGUMENT	;@0EBE6
	jne	@@1	;@0EBE9
	push	si	;@0EBEB
	jcxz	@@5	;@0EBEC
	sub	word ptr ds:[TEXT_STRING_LENGTH], cx	;@0EBEE
	jb	@@5	;@0EBF2
@@4:	push	cx	;@0EBF4
	mov	si, bx	;@0EBF5
	mov	cx, word ptr ds:[TEXT_STRING_LENGTH]	;@0EBF7
	lodsb	;@0EBFB
	mov	di, word ptr ds:[TEXT_STRING_POS]	;@0EBFC
	repne scasb	;@0EC00
	mov	word ptr ds:[TEXT_STRING_LENGTH], cx	;@0EC02
	mov	word ptr ds:[TEXT_STRING_POS], di	;@0EC06
	pop	cx	;@0EC0A
	jne	@@5	;@0EC0B
	push	cx	;@0EC0D
	dec	cx	;@0EC0E
	repe cmpsb	;@0EC0F
	pop	cx	;@0EC11
	jne	@@4	;@0EC12
	mov	ax, word ptr ds:[TEXT_STRING_POS]	;@0EC14
	sub	ax, word ptr ds:[TEXT_STRING_BASE]	;@0EC17
	jmp	short @@6	;@0EC1B
@@5:	xor	ax, ax	;@0EC1D
@@6:	pop	si	;@0EC1F
	xor	dx, dx	;@0EC20
	mov	cx, word ptr ds:[STATEMENT_NAME_SYMBOL]	;@0EC22
	call	NUMBER_EQUALS_VALUE	;@0EC26
	jmp	END_OF_STATEMENT	;@0EC29

; DIR_LABEL: the LABEL directive.
DIR_LABEL:	call	DIRECTIVE_START	;@0EC2C
	jne	DIR_LABEL_SKIP	;@0EC2F
	call	NEXT_TOKEN	;@0EC31
	jne	@@1	;@0EC34
	call	NOT_A_NAME	;@0EC36
	je	@@1	;@0EC39
	add	si, 2	;@0EC3B
	jmp	short LABEL_STATEMENT	;@0EC3E
@@1:	mov	cx, 4Ah	;@0EC40
	call	ERROR_REPORT	;@0EC43
	jmp	END_OF_STATEMENT	;@0EC46
; DIR_LABEL_SKIP: LABEL's exit when DIRECTIVE_START declines the line: on to SKIP_REST_OF_LINE.
DIR_LABEL_SKIP:	jmp	SKIP_REST_OF_LINE	;@0EC49

; NAMED_LABEL: see the comment at NAMED_ENDP, above.
NAMED_LABEL:	call	DIRECTIVE_START	;@0EC4C
	jne	DIR_LABEL_SKIP	;@0EC4F
	call	NAME_SYMBOL	;@0EC51

; LABEL_STATEMENT: name LABEL type: the name (DX) defined as a label of that type at the location
; counter (CHECK_LABEL_NAME, DEFINE_HERE, DEBUG_TYPE, NOTE_LABEL_DEFINED). "Missing or illegal
; type specifier" without a type, "Expecting pointer type" for a type that is not a distance or
; pointer (TYPE_OPERAND's BL bit 20h clear), error 49h inside a structure definition.
LABEL_STATEMENT:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0EC54
	jne	@@4	;@0EC59
	push	dx	;@0EC5B
	call	TYPE_OR_NAME	;@0EC5C
	pop	ax	;@0EC5F
	je	@@1	;@0EC60
	mov	cx, 7	;@0EC62
	call	ERROR_REPORT	;@0EC65
	push	ax	;@0EC68
	call	NEW_MEMORY_OPERAND	;@0EC69
	pop	ax	;@0EC6C
@@1:	push	ax	;@0EC6D
	call	TYPE_OPERAND	;@0EC6E
	pop	dx	;@0EC71
	push	ax	;@0EC72
	mov	ax, dx	;@0EC73
	call	far ptr HANDLE_ADDRESS	;@0EC75
	pop	ax	;@0EC7A
	and	ax, ax	;@0EC7B
	jne	@@2	;@0EC7D
	test	bl, 20h	;@0EC7F
	je	@@3	;@0EC82
	mov	ax, di	;@0EC84
	call	CHECK_LABEL_NAME	;@0EC86
	jne	@@2	;@0EC89
	push	ax	;@0EC8B
	push	bx	;@0EC8C
	call	DEFINE_HERE	;@0EC8D
	pop	bx	;@0EC90
	pop	ax	;@0EC91
	call	DEBUG_TYPE	;@0EC92
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0EC95
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@0EC98
	call	NOTE_LABEL_DEFINED	;@0EC9C
@@2:	jmp	END_OF_STATEMENT	;@0EC9F
@@3:	mov	cx, 42h	;@0ECA2
	call	ERROR_REPORT	;@0ECA5
	jmp	END_OF_STATEMENT	;@0ECA8
@@4:	mov	cx, 49h	;@0ECAB
	jmp	ERROR_REPORT	;@0ECAE

; DIR_SEGMENT: the SEGMENT directive.
DIR_SEGMENT:	call	DIRECTIVE_START	;@0ECB1
	jne	DIR_SEGMENT_SKIP	;@0ECB4
	call	NEXT_TOKEN	;@0ECB6
	jne	@@1	;@0ECB9
	call	NOT_A_NAME	;@0ECBB
	je	@@1	;@0ECBE
	add	si, 2	;@0ECC0
	jmp	short SEGMENT_STATEMENT	;@0ECC3
@@1:	mov	cx, 4Ah	;@0ECC5
	call	ERROR_REPORT	;@0ECC8
	jmp	END_OF_STATEMENT	;@0ECCB
; DIR_SEGMENT_SKIP: SEGMENT's exit when DIRECTIVE_START declines the line: on to SKIP_REST_OF_LINE.
DIR_SEGMENT_SKIP:	jmp	SKIP_REST_OF_LINE	;@0ECCE

; SEGMENT_IN_TPASCAL: SEGMENT under the TPASCAL model (RADIX_AND_STACK_FLAGS bit 7): the warning
; "Directive ignored in Turbo Pascal model" (807Fh, when WARNING_FLAGS 4000h enables it), then its
; attributes as usual (SEGMENT_ATTRIBUTES). (formerly SEGMENT_IN_STRUC).
SEGMENT_IN_TPASCAL:	test	word ptr ds:[WARNING_FLAGS], 4000h	;@0ECD1
	je	SEGMENT_ATTRIBUTES	;@0ECD7
	mov	cx, 807Fh	;@0ECD9
	push	dx	;@0ECDC
	call	ERROR_REPORT	;@0ECDD
	pop	dx	;@0ECE0
	jmp	short SEGMENT_ATTRIBUTES	;@0ECE1

; NAMED_SEGMENT: see the comment at NAMED_ENDP, above.
NAMED_SEGMENT:	call	DIRECTIVE_START	;@0ECE3
	jne	DIR_SEGMENT_SKIP	;@0ECE6
	call	NAME_SYMBOL	;@0ECE8

; SEGMENT_STATEMENT, ENDS_STATEMENT: name SEGMENT attributes, and name ENDS.
SEGMENT_STATEMENT:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 80h	;@0ECEB
	jne	SEGMENT_IN_TPASCAL	;@0ECF0
; SEGMENT_ATTRIBUTES: the segment's name DX: "Directive not allowed inside structure definition" in
; a structure; else the attributes start from the segment's own (an existing segment) or the
; defaults.
SEGMENT_ATTRIBUTES:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0ECF2
	je	@@1	;@0ECF7
	mov	cx, 49h	;@0ECF9
	jmp	ERROR_REPORT	;@0ECFC
@@1:	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx	;@0ECFF
	mov	ax, dx	;@0ED03
	call	IS_SEGMENT	;@0ED05
	jne	@@2	;@0ED08
	mov	ax, dx	;@0ED0A
	call	far ptr HANDLE_ADDRESS	;@0ED0C
	call	SEGMENT_FIELDS	;@0ED11
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0FFh	;@0ED14
	mov	word ptr ds:[SEGMENT_CLASS_NAME], di	;@0ED19
	mov	byte ptr ds:[SEGMENT_ATTR_FLAGS], cl	;@0ED1D
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], ax	;@0ED21
	jmp	short @@3	;@0ED24
@@2:	xor	ax, ax	;@0ED26
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], al	;@0ED28
	mov	word ptr ds:[SEGMENT_CLASS_NAME], ax	;@0ED2B
	mov	byte ptr ds:[SEGMENT_ATTR_FLAGS], 60h	;@0ED2E
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], 0	;@0ED33
	test	word ptr ds:[MODE_FLAGS], 8	;@0ED39
	je	@@3	;@0ED3F
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0ED41
	jne	@@3	;@0ED47
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 1	;@0ED49
@@3:	call	NEXT_TOKEN_RAW	;@0ED4E
	jne	@@10	;@0ED51
	call	NOT_A_NAME_2	;@0ED53
	jne	@@8	;@0ED56
	add	si, 2	;@0ED58
	call	far ptr HANDLE_ADDRESS	;@0ED5B
	call	SYMBOL_NAME	;@0ED60
	xor	ah, ah	;@0ED63
	call	NUMBER_VALUE	;@0ED65
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0ED68
	jne	@@6	;@0ED6E
	add	bx, cx	;@0ED70
	jcxz	@@7	;@0ED72
@@4:	cmp	byte ptr [bx-1], 20h	;@0ED74
	ja	@@5	;@0ED78
	dec	bx	;@0ED7A
	loop	@@4	;@0ED7B
@@5:	sub	bx, cx	;@0ED7D
@@6:	jcxz	@@7	;@0ED7F
	call	FIND_SYMBOL_OR_NUMBER	;@0ED81
	call	NAME_SYMBOL	;@0ED84
	mov	word ptr ds:[SEGMENT_CLASS_NAME], dx	;@0ED87
	jmp	@@3	;@0ED8B
@@7:	mov	word ptr ds:[SEGMENT_CLASS_NAME], cx	;@0ED8D
	jmp	@@3	;@0ED91
@@8:	push	ss	;@0ED93
	pop	es	;@0ED94
	mov	di, SYM_DGROUP+02h	;@0ED95
	mov	cx, 13h	;@0ED98
	repne scasw	;@0ED9B
	jne	@@9	;@0ED9D
	inc	cx	;@0ED9F
	mov	bx, 13h	;@0EDA0
	sub	bx, cx	;@0EDA3
	add	si, 2	;@0EDA5
	shl	bx, 1	;@0EDA8
	call	word ptr [bx+SEGMENT_ATTR_HANDLERS]	;@0EDAA
	jmp	@@3	;@0EDAE
@@9:	mov	cx, 102Fh	;@0EDB0
	mov	di, ax	;@0EDB3
	call	ERROR_REPORT	;@0EDB5
	add	si, 2	;@0EDB8
	jmp	@@3	;@0EDBB
@@10:	call	DEFINE_AND_OPEN_SEGMENT	;@0EDBD
	jmp	UPDATE_SEGMENT_EQUATES	;@0EDC0

; SEGATTR_BYTE: the SEGMENT attribute BYTE.
SEGATTR_BYTE:	mov	al, 20h	;@0EDC3
	jmp	short SET_SEGMENT_ALIGN_BITS	;@0EDC5

; SEGATTR_WORD: the SEGMENT attribute WORD.
SEGATTR_WORD:	mov	al, 40h	;@0EDC7
	jmp	short SET_SEGMENT_ALIGN_BITS	;@0EDC9

; SEGATTR_DWORD: the SEGMENT attribute DWORD.
SEGATTR_DWORD:	mov	al, 0A0h	;@0EDCB
	jmp	short SET_SEGMENT_ALIGN_BITS	;@0EDCD

; SEGATTR_PARA: the SEGMENT attribute PARA.
SEGATTR_PARA:	mov	al, 60h	;@0EDCF
	jmp	short SET_SEGMENT_ALIGN_BITS	;@0EDD1

; SEGATTR_PAGE: the SEGMENT attribute PAGE.
SEGATTR_PAGE:	mov	al, 80h	;@0EDD3
	jmp	short SET_SEGMENT_ALIGN_BITS	;@0EDD5

; SEGATTR_MEMPAGE: the SEGMENT attribute MEMPAGE.
SEGATTR_MEMPAGE:	mov	al, 0C0h	;@0EDD7

; SET_SEGMENT_ALIGN_BITS: a segment attribute that sets the alignment, bits 5-7 of
; SEGMENT_ATTR_FLAGS (AL: BYTE 20h, WORD 40h, PARA 60h, PAGE 80h, DWORD 0A0h, MEMPAGE 0C0h),
; clearing SEGMENT_FRAME_ACCESS if no alignment was set yet.
SET_SEGMENT_ALIGN_BITS:	test	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E0h	;@0EDD9
	jne	@@1	;@0EDDE
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], 0	;@0EDE0
@@1:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 1Fh	;@0EDE6
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], al	;@0EDEB
	ret	;@0EDEF

; SEGATTR_PRIVATE: the SEGMENT attribute PRIVATE.
SEGATTR_PRIVATE:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h	;@0EDF0
	ret	;@0EDF5

; SEGATTR_MEMORY: the SEGMENT attribute MEMORY.
SEGATTR_MEMORY:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h	;@0EDF6
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 4	;@0EDFB
	ret	;@0EE00

; SEGATTR_PUBLIC: the SEGMENT attribute PUBLIC.
SEGATTR_PUBLIC:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h	;@0EE01
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 8	;@0EE06
	ret	;@0EE0B

; SEGATTR_STACK: the SEGMENT attribute STACK.
SEGATTR_STACK:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h	;@0EE0C
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 14h	;@0EE11
	ret	;@0EE16

; SEGATTR_COMMON: the SEGMENT attribute COMMON.
SEGATTR_COMMON:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h	;@0EE17
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 18h	;@0EE1C
	ret	;@0EE21

; SEGATTR_AT: the SEGMENT attribute AT.
SEGATTR_AT:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 3	;@0EE22
	call	PARSE_VALUE	;@0EE27
	and	cx, cx	;@0EE2A
	jne	@@2	;@0EE2C
	test	byte ptr ds:[SEGMENT_ATTR_FLAGS], 2	;@0EE2E
	jne	@@1	;@0EE33
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], ax	;@0EE35
@@1:	xor	al, al	;@0EE38
	ret	;@0EE3A
@@2:	mov	cx, 87h	;@0EE3B
	call	ERROR_REPORT	;@0EE3E
	jmp	@@1	;@0EE41

; SEGATTR_USE16: the SEGMENT attribute USE16.
SEGATTR_USE16:	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0FFh	;@0EE43
	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0FEh	;@0EE48
	ret	;@0EE4D

; SEGATTR_USE32: the SEGMENT attribute USE32.
SEGATTR_USE32:	test	word ptr ds:[MODE_FLAGS], 8	;@0EE4E
	je	@@2	;@0EE54
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0FFh	;@0EE56
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 1	;@0EE5B
	test	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E0h	;@0EE60
	jne	@@1	;@0EE65
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 60h	;@0EE67
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], 0	;@0EE6C
@@1:	or	word ptr ds:[SEGMENT_FRAME_ACCESS], 4	;@0EE72
	ret	;@0EE77
@@2:	mov	cx, 7Eh	;@0EE78
	jmp	ERROR_REPORT	;@0EE7B

; SEGATTR_VIRTUAL: the SEGMENT attribute VIRTUAL.
SEGATTR_VIRTUAL:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0EE7E
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], ax	;@0EE81
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 2	;@0EE84
	ret	;@0EE89

; SEGATTR_READONLY: the SEGMENT attribute READONLY.
SEGATTR_READONLY:	mov	al, 0	;@0EE8A
	jmp	short SET_SEGMENT_ACCESS_BITS	;@0EE8C

; SEGATTR_EXECONLY: the SEGMENT attribute EXECONLY.
SEGATTR_EXECONLY:	mov	al, 1	;@0EE8E
	jmp	short SET_SEGMENT_ACCESS_BITS	;@0EE90

; SEGATTR_EXECREAD: the SEGMENT attribute EXECREAD.
SEGATTR_EXECREAD:	mov	al, 2	;@0EE92
	jmp	short SET_SEGMENT_ACCESS_BITS	;@0EE94

; SEGATTR_READWRITE: the SEGMENT attribute READWRITE.
SEGATTR_READWRITE:	mov	al, 3	;@0EE96

; SET_SEGMENT_ACCESS_BITS: a segment attribute that sets the access type (AL: READONLY 0, EXECONLY
; 1, EXECREAD 2, READWRITE 3) in the low bits of SEGMENT_FRAME_ACCESS, with bit 2; PARA alignment
; first if none was given.
SET_SEGMENT_ACCESS_BITS:	test	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E0h	;@0EE98
	jne	@@1	;@0EE9D
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 60h	;@0EE9F
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], 0	;@0EEA4
@@1:	xor	ah, ah	;@0EEAA
	and	word ptr ds:[SEGMENT_FRAME_ACCESS], -4	;@0EEAC
	or	ax, 4	;@0EEB1
	or	word ptr ds:[SEGMENT_FRAME_ACCESS], ax	;@0EEB4
	ret	;@0EEB8

; DEFINE_AND_OPEN_SEGMENT: the end of SEGMENT (and of the simplified segment directives):
; "Assuming segment is 32-bit" (8073h) for a new segment under .386 in MASM mode without USE16 or
; USE32 (SEGMENT_USE_GIVEN 0), when that warning is on (WARNING_FLAGS 40h); then, if
; CHECK_SEGMENT_NAME accepts [STATEMENT_NAME_SYMBOL], the segment defined with the collected class
; (SEGMENT_CLASS_NAME), attributes (SEGMENT_ATTR_FLAGS, SEGMENT_USE_GIVEN) and frame/access
; (SEGMENT_FRAME_ACCESS) (DEFINE_SEGMENT) and made current (SWITCH_SEGMENT). (formerly
; WARN_ASSUME_32BIT).
DEFINE_AND_OPEN_SEGMENT:	test	word ptr ds:[MODE_FLAGS], 8	;@0EEB9
	je	@@1	;@0EEBF
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0EEC1
	jne	@@1	;@0EEC7
	cmp	byte ptr ds:[SEGMENT_USE_GIVEN], 0	;@0EEC9
	jne	@@1	;@0EECE
	test	word ptr ds:[WARNING_FLAGS], 40h	;@0EED0
	je	@@1	;@0EED6
	mov	cx, 8073h	;@0EED8
	call	ERROR_REPORT	;@0EEDB
@@1:	mov	ax, word ptr ds:[STATEMENT_NAME_SYMBOL]	;@0EEDE
	call	far ptr HANDLE_ADDRESS	;@0EEE1
	call	CHECK_SEGMENT_NAME	;@0EEE6
	jne	@@2	;@0EEE9
	mov	ax, word ptr ds:[SEGMENT_CLASS_NAME]	;@0EEEB
	call	XREF_DEF_IF_LISTING	;@0EEEE
	mov	bl, byte ptr ds:[SEGMENT_ATTR_FLAGS]	;@0EEF1
	mov	bh, byte ptr ds:[SEGMENT_USE_GIVEN]	;@0EEF5
	mov	di, word ptr ds:[SEGMENT_FRAME_ACCESS]	;@0EEF9
	call	DEFINE_SEGMENT	;@0EEFD
	mov	ax, word ptr ds:[STATEMENT_NAME_SYMBOL]	;@0EF00
	jmp	SWITCH_SEGMENT	;@0EF03
@@2:	ret	;@0EF06

; DIR_ENDS: the ENDS directive.
DIR_ENDS:	call	DIRECTIVE_START	;@0EF07
	jne	CHECK_ENDS_STRUCTURE_SKIP	;@0EF0A
	call	NEXT_TOKEN	;@0EF0C
	jne	@@1	;@0EF0F
	add	si, 2	;@0EF11
	jmp	short CHECK_ENDS_MATCH	;@0EF14
@@1:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0EF16
	je	ENDS_CLOSE_SEGMENT	;@0EF1B
	jmp	short ENDS_CLOSE_STRUCTURE	;@0EF1D

; ENDS_STATEMENT: see the comment at SEGMENT_STATEMENT, above.
ENDS_STATEMENT:	call	DIRECTIVE_START	;@0EF1F
	jne	CHECK_ENDS_STRUCTURE_SKIP	;@0EF22
	call	NAME_SYMBOL	;@0EF24

; CHECK_ENDS_MATCH, CHECK_ENDS_STRUCTURE: ENDS's name must be the open segment's (or
; structure's): else "Unmatched ENDS".
CHECK_ENDS_MATCH:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0EF27
	jne	CHECK_ENDS_STRUCTURE	;@0EF2C
	cmp	dx, word ptr ds:[CURRENT_SEGMENT]	;@0EF2E
	je	ENDS_CLOSE_SEGMENT	;@0EF32
	mov	cx, 902Eh	;@0EF34
	mov	di, dx	;@0EF37
	call	ERROR_REPORT	;@0EF39

; ENDS_CLOSE_SEGMENT, ENDS_CLOSE_STRUCTURE: ENDS's end: the segment closed, or the structure's
; definition finished.
ENDS_CLOSE_SEGMENT:	call	CLOSE_SEGMENT	;@0EF3C
	call	UPDATE_SEGMENT_EQUATES	;@0EF3F
	jmp	END_OF_STATEMENT	;@0EF42
CHECK_ENDS_STRUCTURE:	cmp	dx, word ptr ds:[CURRENT_STRUCTURE]	;@0EF45
	je	ENDS_CLOSE_STRUCTURE	;@0EF49
	mov	cx, 902Eh	;@0EF4B
	mov	di, dx	;@0EF4E
	call	ERROR_REPORT	;@0EF50
; ENDS_CLOSE_STRUCTURE: ENDS for the open structure: its definition finished (FINISH_STRUCTURE),
; then END_OF_STATEMENT.
ENDS_CLOSE_STRUCTURE:	call	FINISH_STRUCTURE	;@0EF53
	jmp	END_OF_STATEMENT	;@0EF56
; CHECK_ENDS_STRUCTURE_SKIP: name ENDS when DIRECTIVE_START declines the line: on to
; SKIP_REST_OF_LINE.
CHECK_ENDS_STRUCTURE_SKIP:	jmp	SKIP_REST_OF_LINE	;@0EF59

; DIR_RECORD: the RECORD directive.
DIR_RECORD:	call	DIRECTIVE_START	;@0EF5C
	jne	@@1	;@0EF5F
	call	NEXT_TOKEN	;@0EF61
	jne	@@4	;@0EF64
	call	NOT_A_NAME	;@0EF66
	je	@@4	;@0EF69
	mov	dx, ax	;@0EF6B
	add	si, 2	;@0EF6D
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0EF70
	jne	@@2	;@0EF76
	mov	cx, 6Fh	;@0EF78
	call	ERROR_REPORT	;@0EF7B
	jmp	END_OF_STATEMENT	;@0EF7E
@@1:	jmp	SKIP_REST_OF_LINE	;@0EF81
NAMED_RECORD	label	near
	call	DIRECTIVE_START	;@0EF84
	jne	@@1	;@0EF87
@@2:	call	NAME_SYMBOL	;@0EF89
	push	dx	;@0EF8C
	mov	ax, dx	;@0EF8D
	call	far ptr HANDLE_ADDRESS	;@0EF8F
	call	CHECK_RECORD_NAME	;@0EF94
	jne	@@3	;@0EF97
	call	XREF_DEF_IF_LISTING	;@0EF99
	call	DEFINE_RECORD_SYMBOL_2	;@0EF9C
	mov	word ptr ds:[MACRO_BLOCK], bp	;@0EF9F
	mov	word ptr ds:[MACRO_BLOCK+2], es	;@0EFA3
	mov	word ptr ds:[RECORD_WIDTH], 0	;@0EFA7
	push	es	;@0EFAD
	push	bp	;@0EFAE
	mov	bx, offset RECORD_FIELD	;@0EFAF
	call	PARSE_LIST	;@0EFB2
	pop	bp	;@0EFB5
	pop	es	;@0EFB6
	mov	ax, word ptr ds:[RECORD_WIDTH]	;@0EFB7
	pop	dx	;@0EFBA
	call	SET_RECORD_WIDTH	;@0EFBB
	jmp	END_OF_STATEMENT	;@0EFBE
@@3:	pop	dx	;@0EFC1
	ret	;@0EFC2
@@4:	mov	cx, 4Ah	;@0EFC3
	call	ERROR_REPORT	;@0EFC6
	jmp	END_OF_STATEMENT	;@0EFC9

; RECORD_FIELD: one field of a RECORD (PARSE_LIST's item routine, BX 0EFCCh): name:width[=value];
; "Need colon" without the colon; "Record field too large" (width 0) when the fields' total passes
; 32 bits or the width's upper word (PARSE_VALUE's CX, nonzero only under .386 or Ideal) is not
; zero; the field defined and added to the record ([MACRO_BLOCK]) at bit RECORD_WIDTH. Zero flag
; clear when there is no name.
RECORD_FIELD:	call	NEXT_TOKEN	;@0EFCC
	jne	@@2	;@0EFCF
	mov	ax, dx	;@0EFD1
	call	NOT_A_NAME	;@0EFD3
	je	@@1	;@0EFD6
	add	si, 2	;@0EFD8
	mov	word ptr ds:[RECORD_FIELD_NAME], ax	;@0EFDB
	mov	ax, word ptr ds:[RECORD_WIDTH]	;@0EFDE
	mov	word ptr ds:[RECORD_FIELD_BIT_POS], ax	;@0EFE1
	call	NEXT_TOKEN	;@0EFE4
	jne	@@3	;@0EFE7
	cmp	ax, word ptr ds:[KW_COLON]	;@0EFE9
	jne	@@3	;@0EFED
	add	si, 2	;@0EFEF
	jmp	short @@4	;@0EFF2
@@1:	xor	al, al	;@0EFF4
	dec	al	;@0EFF6
@@2:	ret	;@0EFF8
@@3:	mov	cx, 0Bh	;@0EFF9
	call	ERROR_REPORT	;@0EFFC
@@4:	call	PARSE_VALUE	;@0EFFF
	and	cx, cx	;@0F002
	jne	@@5	;@0F004
	mov	cx, word ptr ds:[RECORD_WIDTH]	;@0F006
	add	cx, ax	;@0F00A
	jb	@@5	;@0F00C
	cmp	cx, 21h	;@0F00E
	jae	@@5	;@0F011
	mov	word ptr ds:[RECORD_WIDTH], cx	;@0F013
	mov	word ptr ds:[RECORD_FIELD_WIDTH], ax	;@0F017
	jmp	short @@6	;@0F01A
@@5:	mov	word ptr ds:[RECORD_FIELD_WIDTH], 0	;@0F01C
	mov	di, word ptr ds:[RECORD_FIELD_NAME]	;@0F022
	mov	cx, 1057h	;@0F026
	call	ERROR_REPORT	;@0F029
@@6:	xor	ax, ax	;@0F02C
	mov	word ptr ds:[RECORD_FIELD_VALUE], ax	;@0F02E
	mov	word ptr ds:[RECORD_FIELD_VALUE+2], ax	;@0F031
	call	NEXT_TOKEN	;@0F034
	jne	@@7	;@0F037
	cmp	ax, word ptr ds:[KW_EQUALS]	;@0F039
	jne	@@7	;@0F03D
	add	si, 2	;@0F03F
	call	PARSE_VALUE	;@0F042
	mov	word ptr ds:[RECORD_FIELD_VALUE], ax	;@0F045
	mov	word ptr ds:[RECORD_FIELD_VALUE+2], cx	;@0F048
@@7:	mov	ax, word ptr ds:[RECORD_FIELD_NAME]	;@0F04C
	call	far ptr HANDLE_ADDRESS	;@0F04F
	call	CHECK_FIELD_NAME	;@0F054
	jne	@@8	;@0F057
	call	XREF_DEF_IF_LISTING	;@0F059
	mov	dl, byte ptr ds:[RECORD_FIELD_BIT_POS]	;@0F05C
	mov	dh, byte ptr ds:[RECORD_FIELD_WIDTH]	;@0F060
	mov	di, word ptr ds:[MACRO_BLOCK]	;@0F064
	mov	ax, word ptr ds:[MACRO_BLOCK+2]	;@0F068
	push	es	;@0F06B
	push	bp	;@0F06C
	mov	bp, di	;@0F06D
	mov	es, ax	;@0F06F
	call	far ptr ADDRESS_HANDLE	;@0F071
	pop	bp	;@0F076
	pop	es	;@0F077
	call	DEFINE_RECORD_FIELD_2	;@0F078
	les	bp, dword ptr ds:[MACRO_BLOCK]	;@0F07B
	mov	cx, word ptr ds:[RECORD_FIELD_VALUE]	;@0F07F
	mov	di, word ptr ds:[RECORD_FIELD_VALUE+2]	;@0F083
	mov	ax, word ptr ds:[RECORD_FIELD_NAME]	;@0F087
	mov	bl, byte ptr ds:[RECORD_FIELD_WIDTH]	;@0F08A
	call	ADD_RECORD_FIELD	;@0F08E
@@8:	xor	al, al	;@0F091
	ret	;@0F093

; NAMED_STRUC, NAMED_UNION: name STRUC and name UNION (MASM's order; AL 1 for UNION), into
; OPEN_STRUCTURE.
NAMED_STRUC:	xor	al, al	;@0F094
	jmp	short @@9	;@0F096
NAMED_UNION	label	near
	mov	al, 1	;@0F098
@@9:	mov	byte ptr ds:[STRUC_KIND], al	;@0F09A
	call	DIRECTIVE_START	;@0F09D
	jne	DIR_STRUC_SKIP	;@0F0A0
	call	NAME_SYMBOL	;@0F0A2
	jmp	short OPEN_STRUCTURE	;@0F0A5

; DIR_STRUC, DIR_UNION: the STRUC and UNION directives (AL 1 for UNION).
DIR_STRUC:	xor	al, al	;@0F0A7
	jmp	short @@1	;@0F0A9
DIR_UNION	label	near
	mov	al, 1	;@0F0AB
@@1:	mov	byte ptr ds:[STRUC_KIND], al	;@0F0AD
	call	DIRECTIVE_START	;@0F0B0
	jne	DIR_STRUC_SKIP	;@0F0B3
	call	NEXT_TOKEN	;@0F0B5
	jne	ERROR_NEEDS_NAME	;@0F0B8
	call	NOT_A_NAME	;@0F0BA
	je	ERROR_NEEDS_NAME	;@0F0BD
	add	si, 2	;@0F0BF
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0F0C2
	jne	OPEN_STRUCTURE	;@0F0C8
	mov	cx, 6Fh	;@0F0CA
	call	ERROR_REPORT	;@0F0CD
	jmp	END_OF_STATEMENT	;@0F0D0
; OPEN_STRUCTURE: the structure's name DX: "Directive not allowed inside structure definition" in a
; structure; else the name made the open structure ([CURRENT_STRUCTURE]) at offset 0.
OPEN_STRUCTURE:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0F0D3
	je	@@1	;@0F0D8
	mov	cx, 49h	;@0F0DA
	call	ERROR_REPORT	;@0F0DD
	jmp	short STRUC_START_DATA	;@0F0E0
@@1:	push	dx	;@0F0E2
	mov	ax, dx	;@0F0E3
	call	far ptr HANDLE_ADDRESS	;@0F0E5
	call	CHECK_STRUC_NAME	;@0F0EA
	pop	ax	;@0F0ED
	jne	DIR_STRUC_SKIP	;@0F0EE
	mov	word ptr ds:[CURRENT_STRUCTURE], ax	;@0F0F0
	call	XREF_DEF_IF_LISTING	;@0F0F3
	call	STRUC_TYPE_ITEM	;@0F0F6
	mov	bl, byte ptr ds:[STRUC_KIND]	;@0F0F9
	call	PUSH_STRUCTURE	;@0F0FD
	xor	ax, ax	;@0F100
	mov	word ptr ds:[LOCATION_COUNTER], ax	;@0F102
	mov	word ptr ds:[LOCATION_COUNTER+2], ax	;@0F105
	mov	word ptr ds:[UNION_START_LOCATION], ax	;@0F108
	mov	word ptr ds:[UNION_START_LOCATION+2], ax	;@0F10B
	jmp	END_OF_STATEMENT	;@0F10E
; DIR_STRUC_SKIP: STRUC's exit when DIRECTIVE_START declines the line (or the name is no structure's):
; on to SKIP_REST_OF_LINE.
DIR_STRUC_SKIP:	jmp	SKIP_REST_OF_LINE	;@0F111

; ERROR_NEEDS_NAME: "Declaration needs name", outside a structure definition.
ERROR_NEEDS_NAME:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0F114
	jne	STRUC_START_DATA	;@0F119
	mov	cx, 4Ah	;@0F11B
	call	ERROR_REPORT	;@0F11E
	jmp	END_OF_STATEMENT	;@0F121

; STRUC_START_DATA: STRUC or UNION met inside a structure's definition (unnamed, or named after
; error 49h): a data entry of its kind (BL = STRUC_KIND [570Ch]: 0 STRUC, 1 UNION) in the structure
; at the location counter (NEW_DATA_HERE), opening the nested block.
STRUC_START_DATA:	mov	bl, byte ptr ds:[STRUC_KIND]	;@0F124
	call	NEW_DATA_HERE	;@0F128
	jmp	END_OF_STATEMENT	;@0F12B

; PARSE_VALUE, PARSE_COUNT: an operand that must be a number (or a positive count): "Need
; expression" when missing.
PARSE_VALUE:	call	PARSE_OPERAND	;@0F12E
	je	@@1	;@0F131
	mov	cx, 2	;@0F133
	call	ERROR_REPORT	;@0F136
	call	NEW_OPERAND	;@0F139
@@1:	jmp	OPERAND_VALUE	;@0F13C
PARSE_COUNT:	call	PARSE_OPERAND	;@0F13F
	je	@@1	;@0F142
	mov	cx, 2	;@0F144
	call	ERROR_REPORT	;@0F147
	call	NEW_OPERAND	;@0F14A
@@1:	jmp	OPERAND_COUNT	;@0F14D

; WARNING_CLASS: the warning class name after WARN or NOWARN (BRK, PRO, ICG, ...): AX its bit
; (WARNING_CLASS_BITS); AX 0FFFFh (every class) when no name follows; "Illegal warning ID" and AX
; 0 for an unknown name.
WARNING_CLASS:	call	NEXT_TOKEN	;@0F150
	jne	@@1	;@0F153
	add	si, 2	;@0F155
	mov	cx, ss	;@0F158
	mov	es, cx	;@0F15A
	mov	di, SYM_DGROUP+048h	;@0F15C
	mov	cx, 10h	;@0F15F
	repne scasw	;@0F162
	jne	@@2	;@0F164
	mov	bx, 0Fh	;@0F166
	sub	bx, cx	;@0F169
	shl	bx, 1	;@0F16B
	mov	ax, word ptr [bx+WARNING_CLASS_BITS]	;@0F16D
	ret	;@0F171
@@1:	mov	ax, 0FFFFh	;@0F172
	ret	;@0F175
@@2:	mov	cx, 72h	;@0F176
	call	ERROR_REPORT	;@0F179
	xor	ax, ax	;@0F17C
	ret	;@0F17E

; UPDATE_SEGMENT_EQUATES: after a segment change: @curseg, and @WordSize ("2", or "4" in a USE32
; segment).
UPDATE_SEGMENT_EQUATES:	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0F17F
	and	ax, ax	;@0F182
	je	@@2	;@0F184
	mov	byte ptr ds:[WORDSIZE_TEXT], 32h	;@0F186
	call	SEGMENT_USE32_FLAG	;@0F18B
	je	@@1	;@0F18E
	mov	byte ptr ds:[WORDSIZE_TEXT], 34h	;@0F190
@@1:	push	ax	;@0F195
	mov	ax, word ptr ds:[SYM_CURSEG]	;@0F196
	call	far ptr HANDLE_ADDRESS	;@0F199
	pop	ax	;@0F19E
	call	SET_TEXT_EQUATE	;@0F19F
	mov	bx, WORDSIZE_TEXT	;@0F1A2
	mov	cx, 1	;@0F1A5
	call	ADD_SYMBOL_KIND_0B	;@0F1A8
	push	ax	;@0F1AB
	mov	ax, word ptr ds:[SYM_WORDSIZE]	;@0F1AC
	call	far ptr HANDLE_ADDRESS	;@0F1AF
	pop	ax	;@0F1B4
	jmp	SET_TEXT_EQUATE	;@0F1B5
@@2:	ret	;@0F1B8

; PARSE_LIST: call the routine BX for each item of a comma-separated list; a missing item is
; "Missing term in list" in Ideal mode.
PARSE_LIST:	mov	word ptr ds:[LIST_ITEM_ROUTINE], bx	;@0F1B9
@@1:	call	word ptr ds:[LIST_ITEM_ROUTINE]	;@0F1BD
	je	@@2	;@0F1C1
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0F1C3
	je	@@3	;@0F1C9
	mov	cx, 10h	;@0F1CB
	jmp	ERROR_REPORT	;@0F1CE
@@2:	call	NEXT_TOKEN	;@0F1D1
	jne	@@3	;@0F1D4
	cmp	ax, word ptr ds:[KW_COMMA]	;@0F1D6
	jne	@@3	;@0F1DA
	add	si, 2	;@0F1DC
	jmp	@@1	;@0F1DF
@@3:	ret	;@0F1E1

; PARSE_PROLOG_TYPE_TOKEN, PARSE_LANGUAGE_TOKEN: PARSE_PROLOG_TYPE and PARSE_LANGUAGE on the next
; token.
PARSE_PROLOG_TYPE_TOKEN:	mov	di, offset NEXT_TOKEN	;@0F1E2

; PARSE_PROLOG_TYPE, PARSE_LANGUAGE, PARSE_LANG_MODIFIERS: an optional prolog type (NORMAL, WINDOWS,
; ODDNEAR, ODDFAR: [5704h] PARSED_PROLOG_TYPE, default the model's) and an optional language (C,
; BASIC, FORTRAN, PASCAL, NOLANGUAGE, PROLOG: [5703h] PARSED_LANGUAGE, default the model's), each
; token read by the routine DI (NEXT_TOKEN for the _TOKEN entries, NEXT_TOKEN_RAW's second half,
; NEXT_TOKEN_RAW_2, for PARSE_LANG_MODIFIERS); zero flag when the keyword was there. PARSE_LANG_MODIFIERS then
; takes the name that follows: ITEM_NAME_TOKEN and ITEM_NAME_SYMBOL set, the name decorated for the
; language (DECORATE_PUBLIC_NAME), zero flag; without a name it goes back to its first token, which
; is taken as the name if it can be one, else zero flag clear.
PARSE_PROLOG_TYPE:	mov	al, byte ptr ds:[MODEL_PROLOG_TYPE]	;@0F1E5
	mov	byte ptr ds:[PARSED_PROLOG_TYPE], al	;@0F1E8
	call	di	;@0F1EB
	jne	@@1	;@0F1ED
	push	ds	;@0F1EF
	pop	es	;@0F1F0
	mov	cx, 4	;@0F1F1
	mov	di, SYM_DGROUP+074h	;@0F1F4
	repne scasw	;@0F1F7
	jne	@@1	;@0F1F9
	neg	cx	;@0F1FB
	db	81h, 0C1h, 4, 0	; add cx, 4 (the word-immediate form, which TASM would shorten)	;@0F1FD
	dec	cx	;@0F201
	mov	byte ptr ds:[PARSED_PROLOG_TYPE], cl	;@0F202
	add	si, 2	;@0F206
	xor	al, al	;@0F209
@@1:	ret	;@0F20B
PARSE_LANGUAGE_TOKEN:	mov	di, offset NEXT_TOKEN	;@0F20C
PARSE_LANGUAGE:	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]	;@0F20F
	and	al, 70h	;@0F212
	mov	byte ptr ds:[PARSED_LANGUAGE], al	;@0F214
	call	di	;@0F217
	jne	@@1	;@0F219
	push	ds	;@0F21B
	pop	es	;@0F21C
	mov	cx, 6	;@0F21D
	mov	di, SYM_DGROUP+068h	;@0F220
	repne scasw	;@0F223
	jne	@@1	;@0F225
	neg	cx	;@0F227
	db	81h, 0C1h, 6, 0	; add cx, 6 (the word-immediate form, which TASM would shorten)	;@0F229
	dec	cx	;@0F22D
	mov	bx, cx	;@0F22E
	mov	al, byte ptr [bx+LANGUAGE_CODES]	;@0F230
	and	byte ptr ds:[PARSED_LANGUAGE], 8Fh	;@0F234
	or	byte ptr ds:[PARSED_LANGUAGE], al	;@0F239
	add	si, 2	;@0F23D
	xor	al, al	;@0F240
@@1:	ret	;@0F242
PARSE_LANG_MODIFIERS:	push	si	;@0F243
	mov	di, offset NEXT_TOKEN_RAW_2	;@0F244
	call	TOKEN_POSITION	;@0F247
	push	cx	;@0F24A
	push	di	;@0F24B
	call	PARSE_PROLOG_TYPE	;@0F24C
	pop	di	;@0F24F
	pop	cx	;@0F250
	jne	@@1	;@0F251
	call	TOKEN_POSITION	;@0F253
@@1:	push	cx	;@0F256
	push	di	;@0F257
	call	PARSE_LANGUAGE	;@0F258
	pop	di	;@0F25B
	pop	cx	;@0F25C
	jne	@@2	;@0F25D
	call	TOKEN_POSITION	;@0F25F
@@2:	push	cx	;@0F262
	call	di	;@0F263
	pop	cx	;@0F265
	pop	di	;@0F266
	jne	@@4	;@0F267
	call	NOT_A_NAME	;@0F269
	je	@@4	;@0F26C
	mov	bl, byte ptr ds:[MODEL_AND_LANGUAGE]	;@0F26E
	push	bx	;@0F272
	mov	bl, byte ptr ds:[PARSED_LANGUAGE]	;@0F273
	and	byte ptr ds:[MODEL_AND_LANGUAGE], 8Fh	;@0F277
	or	byte ptr ds:[MODEL_AND_LANGUAGE], bl	;@0F27C
	call	DECORATE_PUBLIC_NAME	;@0F280
	pop	bx	;@0F283
	mov	byte ptr ds:[MODEL_AND_LANGUAGE], bl	;@0F284
@@3:	add	si, 2	;@0F288
	mov	word ptr ds:[ITEM_NAME_TOKEN], ax	;@0F28B
	mov	word ptr ds:[ITEM_NAME_SYMBOL], dx	;@0F28E
	xor	al, al	;@0F292
	ret	;@0F294
@@4:	mov	si, di	;@0F295
	call	NEXT_TOKEN_RAW	;@0F297
	call	NOT_A_NAME	;@0F29A
	jne	@@3	;@0F29D
	xor	al, al	;@0F29F
	dec	al	;@0F2A1
	ret	;@0F2A3

; ERROR_FORWARD_REF_2: "Illegal forward reference" (the symbol at [ITEM_TYPE_SYMBOL]).
ERROR_FORWARD_REF_2:	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0	;@0F2A4
	mov	di, word ptr ds:[ITEM_TYPE_SYMBOL]	;@0F2A9
	mov	cx, 102Dh	;@0F2AD
	call	ERROR_REPORT	;@0F2B0
	xor	al, al	;@0F2B3
	ret	;@0F2B5

; ITEM_SIZE: an ARG or LOCAL item's size: its count times its type's size (a byte argument takes a
; word).
ITEM_SIZE:	call	PARSE_NAME_TYPE	;@0F2B6
	jne	@@2	;@0F2B9
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]	;@0F2BB
	mov	cx, word ptr ds:[ITEM_TYPE_STRUC]	;@0F2BF
	and	bl, 0Fh	;@0F2C3
	cmp	byte ptr ds:[ITEM_COUNT_GIVEN], 0	;@0F2C6
	jne	@@1	;@0F2CB
	cmp	bl, 1	;@0F2CD
	jne	@@1	;@0F2D0
	inc	byte ptr ds:[ITEM_COUNT]	;@0F2D2
@@1:	call	TYPE_SIZE	;@0F2D6
	mov	cx, dx	;@0F2D9
	mov	bx, ax	;@0F2DB
	mov	ax, word ptr ds:[ITEM_COUNT]	;@0F2DD
	mov	di, word ptr ds:[ITEM_COUNT+2]	;@0F2E0
	push	si	;@0F2E4
	mov	si, ax	;@0F2E5
	call	MUL_32_RESULT	;@0F2E7
	pop	si	;@0F2EA
	xor	al, al	;@0F2EB
@@2:	ret	;@0F2ED

; DEFINE_FRAME_ITEM: define an ARG or LOCAL name at its frame offset ([FRAME_OFFSET]) from BP.
DEFINE_FRAME_ITEM:	call	@@1	;@0F2EE
	mov	cx, word ptr ds:[FRAME_OFFSET]	;@0F2F1
	mov	dx, word ptr ds:[FRAME_OFFSET+2]	;@0F2F5
	push	cx	;@0F2F9
	push	dx	;@0F2FA
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]	;@0F2FB
	push	ax	;@0F2FE
	call	far ptr HANDLE_ADDRESS	;@0F2FF
	mov	ax, cx	;@0F304
	call	NOTE_FRAME_ITEM_DEFINED	;@0F306
	pop	cx	;@0F309
	pop	dx	;@0F30A
	pop	ax	;@0F30B
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]	;@0F30C
	mov	di, word ptr ds:[ITEM_TYPE_STRUC]	;@0F310
	jmp	FRAME_ITEM_OPERAND	;@0F314
@@1:	mov	bl, byte ptr ds:[ITEM_PTR_KIND]	;@0F317
	xor	bh, bh	;@0F31B
	shl	bx, 1	;@0F31D
	call	word ptr [bx+FRAME_ITEM_HANDLERS]	;@0F31F
	mov	ax, word ptr ds:[ITEM_COUNT]	;@0F323
	mov	dx, word ptr ds:[ITEM_COUNT+2]	;@0F326
	cmp	ax, 1	;@0F32A
	jne	@@2	;@0F32D
	and	dx, dx	;@0F32F
	jne	@@2	;@0F331
	ret	;@0F333
@@2:	push	ax	;@0F334
	push	bx	;@0F335
	push	dx	;@0F336
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]	;@0F337
	mov	cx, word ptr ds:[ITEM_TYPE_STRUC]	;@0F33B
	and	bl, 0Fh	;@0F33F
	call	TYPE_SIZE	;@0F342
	pop	cx	;@0F345
	pop	bx	;@0F346
	pop	bp	;@0F347
	jmp	NOTE_ARRAY_TYPE	;@0F348

; NAMED_DEBUG_TYPE, NAMED_DEBUG_NEAR_PTR, NAMED_DEBUG_FAR_PTR, NAMED_DEBUG_NEAR32_PTR,
; NAMED_DEBUG_FAR32_PTR: the debug type index (BX) of an ARG or LOCAL item's type, picked by
; ITEM_PTR_KIND from the table at 1FF8h (FRAME_ITEM_HANDLERS) by DEFINE_FRAME_ITEM: the type itself
; (DEBUG_TYPE: ITEM_TYPE_CODE, ITEM_TYPE_STRUC), or a near, far, near 32-bit or far 48-bit pointer
; to ITEM_PTR_TARGET_TYPE (ITEM_PTR_TARGET_STRUC).
NAMED_DEBUG_TYPE:	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]	;@0F34B
	mov	ax, word ptr ds:[ITEM_TYPE_STRUC]	;@0F34F
	jmp	DEBUG_TYPE	;@0F352
NAMED_DEBUG_NEAR_PTR:	mov	bl, byte ptr ds:[ITEM_PTR_TARGET_TYPE]	;@0F355
	mov	ax, word ptr ds:[ITEM_PTR_TARGET_STRUC]	;@0F359
	jmp	DEBUG_NEAR_PTR_TYPE	;@0F35C
NAMED_DEBUG_FAR_PTR:	mov	bl, byte ptr ds:[ITEM_PTR_TARGET_TYPE]	;@0F35F
	mov	ax, word ptr ds:[ITEM_PTR_TARGET_STRUC]	;@0F363
	jmp	DEBUG_FAR_PTR_TYPE	;@0F366
NAMED_DEBUG_NEAR32_PTR:	mov	bl, byte ptr ds:[ITEM_PTR_TARGET_TYPE]	;@0F369
	mov	ax, word ptr ds:[ITEM_PTR_TARGET_STRUC]	;@0F36D
	jmp	DEBUG_NEAR32_PTR_TYPE	;@0F370
NAMED_DEBUG_FAR32_PTR:	mov	bl, byte ptr ds:[ITEM_PTR_TARGET_TYPE]	;@0F373
	mov	ax, word ptr ds:[ITEM_PTR_TARGET_STRUC]	;@0F377
	jmp	DEBUG_FAR32_PTR_TYPE	;@0F37A

; PARSE_NAME_TYPE, PARSE_COUNT_TYPE: an ARG, LOCAL, EXTRN or COMM item: its name, then [count]
; and :type (count 1 by default; the counts multiplied).
PARSE_NAME_TYPE:	call	NEXT_TOKEN_RAW	;@0F37D
	jne	NAME_TYPE_DONE	;@0F380
	call	NOT_A_NAME	;@0F382
	je	@@1	;@0F385
	add	si, 2	;@0F387
	mov	word ptr ds:[ITEM_NAME_TOKEN], ax	;@0F38A
	mov	word ptr ds:[ITEM_NAME_SYMBOL], dx	;@0F38D
	jmp	short NAME_TYPE_COUNT	;@0F391
@@1:	xor	al, al	;@0F393
	dec	al	;@0F395
	ret	;@0F397

; NAME_TYPE_LANG, NAME_TYPE_COUNT, NAME_TYPE_DONE: PARSE_NAME_TYPE's parts: the language, the
; count and type, the end.
NAME_TYPE_LANG:	call	PARSE_LANG_MODIFIERS	;@0F398
	jne	NAME_TYPE_DONE	;@0F39B
NAME_TYPE_COUNT:	call	PARSE_COUNT_TYPE	;@0F39D
	jne	NAME_TYPE_DONE	;@0F3A0
	mov	cx, word ptr ds:[ITEM_BRACKET_COUNT]	;@0F3A2
	mov	di, word ptr ds:[ITEM_BRACKET_COUNT+2]	;@0F3A6
	mov	ax, word ptr ds:[ITEM_COUNT]	;@0F3AA
	mov	dx, word ptr ds:[ITEM_COUNT+2]	;@0F3AD
	call	MUL_CHECKED	;@0F3B1
	mov	ax, word ptr [bx]	;@0F3B4
	mov	word ptr ds:[ITEM_COUNT], ax	;@0F3B6
	mov	ax, word ptr [bx+2]	;@0F3B9
	mov	word ptr ds:[ITEM_COUNT+2], ax	;@0F3BC
	xor	al, al	;@0F3BF
NAME_TYPE_DONE:	ret	;@0F3C1

; COMM_ITEM_TYPE: a COMM item's language, NEAR or FAR, size and count.
COMM_ITEM_TYPE:	xor	al, al	;@0F3C2
	mov	byte ptr ds:[COMM_DISTANCE], al	;@0F3C4
	call	PARSE_LANG_MODIFIERS	;@0F3C7
	jne	NAME_TYPE_DONE	;@0F3CA
	mov	ax, word ptr ds:[ITEM_NAME_TOKEN]	;@0F3CC
	cmp	ax, word ptr ds:[KW_NEAR]	;@0F3CF
	je	@@1	;@0F3D3
	mov	byte ptr ds:[COMM_DISTANCE], 8	;@0F3D5
	cmp	ax, word ptr ds:[KW_FAR]	;@0F3DA
	je	@@1	;@0F3DE
	mov	bl, byte ptr ds:[MODEL_AND_LANGUAGE]	;@0F3E0
	and	bl, 8	;@0F3E4
	mov	byte ptr ds:[COMM_DISTANCE], bl	;@0F3E7
	jmp	short PARSE_COUNT_TYPE	;@0F3EB
@@1:	call	PARSE_LANG_MODIFIERS	;@0F3ED
	je	PARSE_COUNT_TYPE	;@0F3F0
	mov	cx, 0Eh	;@0F3F2
	call	ERROR_REPORT	;@0F3F5
	mov	word ptr ds:[ITEM_NAME_SYMBOL], 0	;@0F3F8
PARSE_COUNT_TYPE:	mov	ax, 1	;@0F3FE
	mov	word ptr ds:[ITEM_COUNT], ax	;@0F401
	mov	word ptr ds:[ITEM_BRACKET_COUNT], ax	;@0F404
	xor	ax, ax	;@0F407
	mov	word ptr ds:[ITEM_COUNT+2], ax	;@0F409
	mov	word ptr ds:[ITEM_BRACKET_COUNT+2], ax	;@0F40C
	mov	byte ptr ds:[ITEM_PTR_KIND], al	;@0F40F
	mov	byte ptr ds:[ITEM_COUNT_GIVEN], al	;@0F412
	call	NEXT_TOKEN	;@0F415
	jne	@@5	;@0F418
	cmp	ax, word ptr ds:[KW_LBRACKET]	;@0F41A
	jne	@@4	;@0F41E
	add	si, 2	;@0F420
	call	PARSE_OPERAND	;@0F423
	je	@@1	;@0F426
	mov	cx, 2	;@0F428
	call	ERROR_REPORT	;@0F42B
	call	NEW_OPERAND	;@0F42E
@@1:	call	OPERAND_VALUE	;@0F431
	mov	byte ptr ds:[ITEM_COUNT_GIVEN], 0FFh	;@0F434
	mov	word ptr ds:[ITEM_BRACKET_COUNT], ax	;@0F439
	mov	word ptr ds:[ITEM_BRACKET_COUNT+2], cx	;@0F43C
	call	NEXT_TOKEN	;@0F440
	jne	@@2	;@0F443
	cmp	ax, word ptr ds:[KW_RBRACKET]	;@0F445
	je	@@3	;@0F449
@@2:	mov	cx, 9	;@0F44B
	call	ERROR_REPORT	;@0F44E
	jmp	short @@4	;@0F451
@@3:	add	si, 2	;@0F453
	call	NEXT_TOKEN	;@0F456
	jne	@@5	;@0F459
@@4:	cmp	ax, word ptr ds:[KW_COLON]	;@0F45B
	jne	@@5	;@0F45F
	add	si, 2	;@0F461
	jmp	short @@7	;@0F464
@@5:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0F466
	jne	@@6	;@0F46C
	call	@@23	;@0F46E
	xor	ax, ax	;@0F471
	jmp	short @@9	;@0F473
@@6:	mov	cx, 0Bh	;@0F475
	call	ERROR_REPORT	;@0F478
@@7:	call	@@10	;@0F47B
	call	NEXT_TOKEN	;@0F47E
	jne	@@9	;@0F481
	cmp	ax, word ptr ds:[KW_COLON]	;@0F483
	jne	@@9	;@0F487
	add	si, 2	;@0F489
	call	PARSE_OPERAND	;@0F48C
	je	@@8	;@0F48F
	mov	cx, 2	;@0F491
	call	ERROR_REPORT	;@0F494
	call	NEW_OPERAND	;@0F497
@@8:	call	OPERAND_VALUE	;@0F49A
	mov	word ptr ds:[ITEM_COUNT], ax	;@0F49D
	mov	word ptr ds:[ITEM_COUNT+2], cx	;@0F4A0
	mov	byte ptr ds:[ITEM_COUNT_GIVEN], 0FFh	;@0F4A4
@@9:	xor	al, al	;@0F4A9
	ret	;@0F4AB
@@10:	call	NEXT_TOKEN	;@0F4AC
	jne	@@18	;@0F4AF
	cmp	ax, word ptr ds:[KW_NEAR]	;@0F4B1
	je	@@12	;@0F4B5
	cmp	ax, word ptr ds:[KW_FAR]	;@0F4B7
	je	@@13	;@0F4BB
	cmp	ax, word ptr ds:[KW_ABS]	;@0F4BD
	je	@@16	;@0F4C1
	cmp	ax, word ptr ds:[KW_PTR]	;@0F4C3
	je	@@19	;@0F4C7
@@11:	call	TYPE_OR_NAME	;@0F4C9
	jne	@@18	;@0F4CC
	call	TYPE_OPERAND	;@0F4CE
	mov	byte ptr ds:[ITEM_TYPE_CODE], bl	;@0F4D1
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax	;@0F4D5
	mov	word ptr ds:[ITEM_TYPE_STRUC], di	;@0F4D8
	ret	;@0F4DC
@@12:	xor	al, al	;@0F4DD
	jmp	short @@14	;@0F4DF
@@13:	mov	al, 8	;@0F4E1
@@14:	push	ax	;@0F4E3
	add	si, 2	;@0F4E4
	call	NEXT_TOKEN	;@0F4E7
	jne	@@15	;@0F4EA
	cmp	ax, word ptr ds:[KW_PTR]	;@0F4EC
	jne	@@15	;@0F4F0
	pop	ax	;@0F4F2
	jmp	short @@20	;@0F4F3
@@15:	pop	ax	;@0F4F5
	sub	si, 2	;@0F4F6
	jmp	@@11	;@0F4F9
@@16:	add	si, 2	;@0F4FB
	xor	ax, ax	;@0F4FE
	mov	byte ptr ds:[ITEM_TYPE_CODE], al	;@0F500
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax	;@0F503
	mov	word ptr ds:[ITEM_TYPE_STRUC], ax	;@0F506
@@17:	ret	;@0F509
@@18:	mov	cx, 7	;@0F50A
	call	ERROR_REPORT	;@0F50D
	jmp	short @@23	;@0F510
@@19:	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]	;@0F512
	and	al, 8	;@0F515
@@20:	add	si, 2	;@0F517
	test	word ptr ds:[MODE_FLAGS], 8	;@0F51A
	jne	@@21	;@0F520
	mov	bx, 122h	;@0F522
	and	al, al	;@0F525
	je	@@22	;@0F527
	mov	bx, 223h	;@0F529
	jmp	short @@22	;@0F52C
@@21:	mov	bx, 323h	;@0F52E
	and	al, al	;@0F531
	je	@@22	;@0F533
	mov	bx, 429h	;@0F535
@@22:	mov	byte ptr ds:[ITEM_TYPE_CODE], bl	;@0F538
	mov	byte ptr ds:[ITEM_PTR_KIND], bh	;@0F53C
	xor	ax, ax	;@0F540
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax	;@0F542
	mov	word ptr ds:[ITEM_TYPE_STRUC], ax	;@0F545
	call	TYPE_OR_NAME	;@0F548
	jne	@@17	;@0F54B
	call	TYPE_OPERAND	;@0F54D
	mov	byte ptr ds:[ITEM_PTR_TARGET_TYPE], bl	;@0F550
	mov	word ptr ds:[ITEM_PTR_TARGET_STRUC], di	;@0F554
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax	;@0F558
	ret	;@0F55B
@@23:	mov	al, 22h	;@0F55C
	test	word ptr ds:[MODE_FLAGS], 8	;@0F55E
	je	@@24	;@0F564
	mov	al, 23h	;@0F566
@@24:	mov	byte ptr ds:[ITEM_TYPE_CODE], al	;@0F568
	xor	ax, ax	;@0F56B
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax	;@0F56D
	mov	word ptr ds:[ITEM_TYPE_STRUC], ax	;@0F570
	ret	;@0F573

; NOTE_FRAME_NEEDED: inside a procedure (RADIX_AND_STACK_FLAGS bit 5) with a language
; (PROC_LANGUAGE_FLAGS bit 4), mark its entry code pending ([PROC_LANGUAGE_FLAGS] bit 7, emitted
; later by EMIT_PENDING_PROLOG) only while nothing is recorded yet: argument size, local size and
; USES count all zero, so on the first ARG, LOCAL or USES, or at the end of a PROC line with a
; non-NORMAL prolog.
NOTE_FRAME_NEEDED:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 10h	;@0F574
	je	@@1	;@0F579
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], 20h	;@0F57B
	je	@@1	;@0F580
	mov	ax, word ptr ds:[PROC_ARG_SIZE]	;@0F582
	or	ax, word ptr ds:[PROC_ARG_SIZE+2]	;@0F585
	or	ax, word ptr ds:[PROC_LOCAL_SIZE]	;@0F589
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]	;@0F58D
	jne	@@1	;@0F591
	cmp	byte ptr ds:[USES_COUNT], 0	;@0F593
	jne	@@1	;@0F598
	or	byte ptr ds:[PROC_LANGUAGE_FLAGS], 80h	;@0F59A
@@1:	ret	;@0F59F

; ASSEMBLE_INIT: before each source file (FAR_ASSEMBLE_INIT, called by the main loop at 150BFh): AX
; the version (TASM_VERSION), BX the hash table size, DI the banner, DH the INIT_MEMORY_FLAGS
; (stored only: TASMX gives no memory to the heap by them, as TASM does). The state is cleared,
; every part of TASM started, the hash table allocated (ALLOC_HASH_TABLE), and the keywords loaded:
; the 530 names of instructions and directives (STATEMENT_KEYWORDS, 2566h), then the other lists.
ASSEMBLE_INIT:	mov	word ptr ds:[TASM_VERSION], ax	;@0F5A0
	mov	byte ptr ds:[INIT_MEMORY_FLAGS], dh	;@0F5A3
	mov	byte ptr ds:[PASS_FLAGS], 0	;@0F5A7
	mov	word ptr ds:[HASH_TABLE_SIZE], bx	;@0F5AC
	xor	ax, ax	;@0F5B0
	mov	byte ptr ds:[LISTING_FILE_OPEN], al	;@0F5B2
	mov	byte ptr ds:[OBJ_FILE_OPEN], al	;@0F5B5
	mov	byte ptr ds:[FATAL_ERROR_CODE], al	;@0F5B8
	mov	byte ptr ds:[PASS_FLAGS], al	;@0F5BB
	mov	byte ptr ds:[TRIAL_PARSE_ACTIVE], al	;@0F5BE
	mov	byte ptr ds:[ERRORS_HELD_OFF], al	;@0F5C1
	mov	word ptr ds:[BANNER_STRING_PTR], di	;@0F5C4
	mov	byte ptr ds:[USED_386], al	;@0F5C8
	mov	byte ptr ds:[QDEBUG_MODULE_SET], al	;@0F5CB
	call	far ptr INCLUDE_PATHS_INIT	;@0F5CE
	call	far ptr SOURCE_INIT	;@0F5D3
	call	far ptr SYMBOLS_INIT	;@0F5D8
	call	PASS_LIST_INIT	;@0F5DD
	call	TOKENS_RESET	;@0F5E0
	call	PASS_STATE_INIT	;@0F5E3
	call	far ptr OBJ_INIT	;@0F5E6
	call	far ptr XREF_POOL_FORGET	;@0F5EB
	call	far ptr ERRORS_INIT	;@0F5F0
	call	HOOK_DIVIDE	;@0F5F5
	call	OPERANDS_INIT	;@0F5F8
	mov	ax, word ptr ds:[HASH_TABLE_SIZE]	;@0F5FB
	call	far ptr ALLOC_HASH_TABLE	;@0F5FE
	mov	bx, STATEMENT_KEYWORDS	;@0F603
	mov	cx, 212h	;@0F606
	call	LOAD_KEYWORDS	;@0F609
	mov	word ptr ds:[FIRST_KEYWORD_SYMBOL], ax	;@0F60C
	add	ax, 22h	;@0F60F
	mov	word ptr ds:[IDEAL_FIRST_KEYWORD], ax	;@0F612
	call	REGISTERS_INIT	;@0F615
	mov	di, SYM_LT	;@0F618
	mov	bx, MACRO_KEYWORDS	;@0F61B
	mov	cx, 61h	;@0F61E
	xor	al, al	;@0F621
	call	FIND_KEYWORDS	;@0F623
	mov	di, SYM_DGROUP+07Ch	;@0F626
	mov	bx, NAMED_KEYWORDS	;@0F629
	mov	cx, 53h	;@0F62C
	mov	al, 0FFh	;@0F62F
	call	FIND_KEYWORDS	;@0F631
	ret	;@0F634

; ASSEMBLE_DONE: after assembling: the divide hook given back, the tables freed.
ASSEMBLE_DONE:	call	UNHOOK_DIVIDE	;@0F635
	call	far ptr FREE_HASH_TABLE	;@0F638
	call	far ptr CLOSE_ALL_SOURCES	;@0F63D
	ret	;@0F642
; RETURN_CARRY_FAR: a far return with carry set. DOS_ALLOC_SEGMENT and OBJ_FILE_INIT call it where
; TASM calls RECLAIM_MEMORY (in OBJ_FILE_INIT and ALLOC_EXACT), so their retry after a failed
; allocation is never taken.
RETURN_CARRY_FAR:	stc	;@0F643
	retf	;@0F644

; RECLAIM_MEMORY, FREE_ALL_POOLS: when the heap runs out, give back the pools' unused space (one
; at a time, or all).
RECLAIM_MEMORY:	push	ax	;@0F645
	push	cx	;@0F646
	push	si	;@0F647
	push	di	;@0F648
	push	bp	;@0F649
	call	far ptr RECLAIM_SOURCE_BLOCK	;@0F64A
	jae	@@1	;@0F64F
	call	far ptr RECLAIM_SOURCE_POOL	;@0F651
	jae	@@1	;@0F656
	call	far ptr RECLAIM_SYMBOL_POOLS	;@0F658
	jae	@@1	;@0F65D
	call	RECLAIM_PASS_BLOCK	;@0F65F
	jae	@@1	;@0F662
	call	FREE_KEPT_OPERANDS	;@0F664
	jae	@@1	;@0F667
	call	far ptr OBJ_FREE_POOL	;@0F669
	jae	@@1	;@0F66E
	call	far ptr XREF_POOL_FREE	;@0F670
@@1:	pop	bp	;@0F675
	pop	di	;@0F676
	pop	si	;@0F677
	pop	cx	;@0F678
	pop	ax	;@0F679
	retf	;@0F67A

; ASSEMBLE: the assembly itself: the passes over the source (more when /m asks and the module
; is pass dependent), with the listing, the object file and the totals.
ASSEMBLE:	xor	al, al	;@0F67B
	mov	byte ptr ds:[OBJ_FILE_OPEN], al	;@0F67D
	mov	byte ptr ds:[LISTING_FILE_OPEN], al	;@0F680
	mov	byte ptr ds:[OBJ_FILE_WRITTEN], al	;@0F683
	mov	word ptr ds:[MODULE_NAME_PTR], cx	;@0F686
	mov	word ptr ds:[SOURCE_FILE_NAME_PTR], bx	;@0F68A
	mov	word ptr ds:[OBJ_FILE_NAME_PTR], dx	;@0F68E
	mov	word ptr ds:[LIST_FILE_NAME_PTR], si	;@0F692
	mov	word ptr ds:[XREF_FILE_NAME_PTR], di	;@0F696
	push	word ptr ds:[FATAL_EXIT_SP]	;@0F69A
	push	cs	;@0F69E
	call	@@5	;@0F69F
	pop	word ptr ds:[FATAL_EXIT_SP]	;@0F6A2
	jb	@@1	;@0F6A6
	ret	;@0F6A8
@@1:	cmp	byte ptr ds:[OBJ_FILE_OPEN], 0	;@0F6A9
	je	@@2	;@0F6AE
	call	far ptr FAR_OBJ_FILE_DONE	;@0F6B0
@@2:	cmp	byte ptr ds:[LISTING_FILE_OPEN], 0	;@0F6B5
	je	@@3	;@0F6BA
	call	far ptr LIST_CLOSE	;@0F6BC
@@3:	cmp	byte ptr ds:[OBJ_FILE_WRITTEN], 0	;@0F6C1
	je	@@4	;@0F6C6
	mov	dx, word ptr ds:[OBJ_FILE_NAME_PTR]	;@0F6C8
	call	far ptr DOS_DELETE	;@0F6CC
@@4:	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@0F6D1
	stc	;@0F6D5
	retf	;@0F6D6
@@5:	mov	word ptr ds:[FATAL_EXIT_SP], sp	;@0F6D7
	mov	word ptr ds:[MAIN_SOURCE_HANDLE], 0	;@0F6DB
	mov	ax, word ptr ds:[MODE_FLAGS]	;@0F6E1
	mov	word ptr ds:[START_PROCESSOR_FLAGS], ax	;@0F6E4
	mov	ax, word ptr ds:[WARNING_FLAGS]	;@0F6E7
	mov	word ptr ds:[START_WARNING_FLAGS], ax	;@0F6EA
	mov	ax, word ptr ds:[LISTING_FLAGS]	;@0F6ED
	mov	word ptr ds:[START_LIST_FLAGS], ax	;@0F6F0
	call	FREE_PENDING_LISTS	;@0F6F3
	call	PASS_STATE_INIT	;@0F6F6
	mov	ax, word ptr ds:[START_PROCESSOR_FLAGS]	;@0F6F9
	mov	word ptr ds:[MODE_FLAGS], ax	;@0F6FC
	call	SELECT_DISPATCHER	;@0F6FF
	mov	ax, word ptr ds:[START_WARNING_FLAGS]	;@0F702
	mov	word ptr ds:[WARNING_FLAGS], ax	;@0F705
	mov	ax, word ptr ds:[START_LIST_FLAGS]	;@0F708
	mov	word ptr ds:[LISTING_FLAGS], ax	;@0F70B
	call	SET_DATE_TIME_EQUATES	;@0F70E
	mov	bx, word ptr ds:[SOURCE_FILE_NAME_PTR]	;@0F711
	call	far ptr BEGIN_SOURCE_FILE	;@0F715
	mov	word ptr ds:[MAIN_SOURCE_HANDLE], ax	;@0F71A
	xor	ax, ax	;@0F71D
	mov	byte ptr ds:[LOCATION_CHANGED], al	;@0F71F
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED], al	;@0F722
	dec	word ptr ds:[PASSES_LEFT]	;@0F725
@@6:	call	READ_SOURCE_LINE	;@0F729
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@0F72C
	mov	word ptr ds:[LINE_START_LOCATION], ax	;@0F72F
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@0F732
	mov	word ptr ds:[LINE_START_LOCATION+2], ax	;@0F735
	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]	;@0F738
	mov	word ptr ds:[LINE_START_ANON_LABEL], ax	;@0F73B
	xor	ax, ax	;@0F73E
	mov	byte ptr ds:[LINE_STATUS_FLAGS], al	;@0F740
	mov	si, ax	;@0F743
	call	word ptr ds:[STATEMENT_DISPATCHER]	;@0F745
	test	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0F749
	jne	@@9	;@0F74E
@@7:	cmp	byte ptr ds:[END_SEEN], 0	;@0F750
	je	@@6	;@0F755
	call	CHECK_OPEN_BLOCKS	;@0F757
@@8:	or	byte ptr ds:[PASS_FLAGS], 2	;@0F75A
	call	END_PASS_DATA_CHAINS	;@0F75F
	call	far ptr FLUSH_ALL_SEGMENTS	;@0F762
	call	far ptr ERRORS_REWIND	;@0F767
	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0	;@0F76C
	cmp	byte ptr ds:[ANOTHER_PASS_NEEDED], 0	;@0F771
	jne	@@11	;@0F776
	mov	si, offset ASSEMBLE_STATEMENT_2	;@0F778
	push	word ptr ds:[SOURCE_LINE_NUMBER]	;@0F77B
	push	word ptr ds:[LINE_SOURCE]	;@0F77F
	call	PASS_REPLAY_LIST	;@0F783
	pop	word ptr ds:[LINE_SOURCE]	;@0F786
	pop	word ptr ds:[SOURCE_LINE_NUMBER]	;@0F78A
	call	far ptr FLUSH_ALL_SEGMENTS_2	;@0F78E
	cmp	byte ptr ds:[LOCATION_CHANGED], 0	;@0F793
	je	@@10	;@0F798
	call	far ptr OBJ_NEXT_PASS	;@0F79A
	call	far ptr DROP_PASS_ERRORS	;@0F79F
	call	RESET_DATA_CHAINS	;@0F7A4
	and	byte ptr ds:[PASS_FLAGS], 0FDh	;@0F7A7
	or	byte ptr ds:[PASS_FLAGS], 4	;@0F7AC
	mov	byte ptr ds:[LOCATION_CHANGED], 0	;@0F7B1
	dec	word ptr ds:[PASSES_LEFT]	;@0F7B6
	mov	dx, word ptr ds:[MAIN_SOURCE_HANDLE]	;@0F7BA
	mov	si, offset PASS_LINE_CALLBACK	;@0F7BE
	mov	di, offset PASS_STOP_TEST	;@0F7C1
	call	PASS_RUN	;@0F7C4
	jmp	@@8	;@0F7C7
@@9:	call	PASS_NOTE_LINE	;@0F7C9
	jmp	@@7	;@0F7CC
@@10:	and	byte ptr ds:[PASS_FLAGS], 0E3h	;@0F7CE
	call	FOR_EACH_PUBLIC	;@0F7D3
	call	FOR_EACH_REFERENCED	;@0F7D6
	and	byte ptr ds:[PASS_FLAGS], 0FDh	;@0F7D9
	jmp	@@16	;@0F7DE
@@11:	call	far ptr FLUSH_ALL_SEGMENTS_2	;@0F7E1
	test	word ptr ds:[WARNING_FLAGS], 80h	;@0F7E6
	je	@@12	;@0F7EC
	mov	cx, 808Bh	;@0F7EE
	call	ERROR_REPORT	;@0F7F1
@@12:	call	RESET_DATA_CHAINS	;@0F7F4
	call	far ptr OBJ_NEXT_PASS	;@0F7F7
	call	far ptr DROP_PASS_ERRORS	;@0F7FC
	mov	byte ptr ds:[PASS_FLAGS], 8	;@0F801
	dec	word ptr ds:[PASSES_LEFT]	;@0F806
	mov	si, word ptr ds:[LIST_FILE_NAME_PTR]	;@0F80A
	cmp	byte ptr [si], 0	;@0F80E
	je	@@13	;@0F811
	or	byte ptr ds:[PASS_FLAGS], 10h	;@0F813
	mov	di, word ptr ds:[SOURCE_FILE_NAME_PTR]	;@0F818
	mov	dx, word ptr ds:[LIST_FILE_NAME_PTR]	;@0F81C
	mov	bx, word ptr ds:[BANNER_STRING_PTR]	;@0F820
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0FFh	;@0F824
	call	far ptr LIST_INIT	;@0F829
	mov	si, offset LIST_THEN_ASSEMBLE	;@0F82E
	mov	di, offset FINISH_LINE	;@0F831
	jmp	short @@14	;@0F834
@@13:	mov	si, offset ASSEMBLE_STATEMENT	;@0F836
	mov	di, offset PASS_STOP_TEST	;@0F839
@@14:	mov	dx, word ptr ds:[MAIN_SOURCE_HANDLE]	;@0F83C
	call	PASS_RUN_2	;@0F840
	or	byte ptr ds:[PASS_FLAGS], 2	;@0F843
	call	far ptr FLUSH_ALL_SEGMENTS	;@0F848
	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0	;@0F84D
	call	far ptr FLUSH_ALL_SEGMENTS_2	;@0F852
	test	byte ptr ds:[PASS_FLAGS], 10h	;@0F857
	je	@@15	;@0F85C
	call	far ptr LIST_TABLES	;@0F85E
	xor	al, al	;@0F863
	mov	byte ptr ds:[PASS_FLAGS], al	;@0F865
	mov	byte ptr ds:[LISTING_FILE_OPEN], al	;@0F868
	mov	si, word ptr ds:[LIST_FILE_NAME_PTR]	;@0F86B
	mov	byte ptr [si], al	;@0F86F
@@15:	jmp	@@10	;@0F871
@@16:	mov	si, word ptr ds:[OBJ_FILE_NAME_PTR]	;@0F874
	cmp	byte ptr [si], 0	;@0F878
	je	@@17	;@0F87B
	mov	dx, si	;@0F87D
	mov	si, word ptr ds:[SOURCE_FILE_NAME_PTR]	;@0F87F
	mov	bx, word ptr ds:[BANNER_STRING_PTR]	;@0F883
	mov	byte ptr ds:[OBJ_FILE_OPEN], 0FFh	;@0F887
	call	far ptr WRITE_OBJECT_MODULE	;@0F88C
	mov	byte ptr ds:[OBJ_FILE_OPEN], 0	;@0F891
	mov	byte ptr ds:[OBJ_FILE_WRITTEN], 0FFh	;@0F896
@@17:	mov	si, word ptr ds:[LIST_FILE_NAME_PTR]	;@0F89B
	cmp	byte ptr [si], 0	;@0F89F
	je	@@18	;@0F8A2
	call	far ptr OBJ_FREE_ALL	;@0F8A4
	mov	byte ptr ds:[PASS_FLAGS], 11h	;@0F8A9
	mov	di, word ptr ds:[SOURCE_FILE_NAME_PTR]	;@0F8AE
	mov	dx, word ptr ds:[LIST_FILE_NAME_PTR]	;@0F8B2
	mov	bx, word ptr ds:[BANNER_STRING_PTR]	;@0F8B6
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0FFh	;@0F8BA
	call	far ptr LIST_INIT	;@0F8BF
	call	END_PASS_DATA_CHAINS	;@0F8C4
	call	far ptr ERRORS_REWIND	;@0F8C7
	mov	dx, word ptr ds:[MAIN_SOURCE_HANDLE]	;@0F8CC
	mov	si, offset LIST_THEN_ASSEMBLE	;@0F8D0
	mov	di, offset FINISH_LINE	;@0F8D3
	call	PASS_RUN_2	;@0F8D6
	call	far ptr LIST_TABLES	;@0F8D9
	xor	al, al	;@0F8DE
	mov	byte ptr ds:[PASS_FLAGS], al	;@0F8E0
	mov	byte ptr ds:[LISTING_FILE_OPEN], al	;@0F8E3
@@18:	mov	si, word ptr ds:[XREF_FILE_NAME_PTR]	;@0F8E6
	cmp	byte ptr [si], 0	;@0F8EA
	je	@@19	;@0F8ED
	mov	dx, si	;@0F8EF
	mov	si, word ptr ds:[MODULE_NAME_PTR]	;@0F8F1
	mov	bx, word ptr ds:[BANNER_STRING_PTR]	;@0F8F5
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0FFh	;@0F8F9
	call	far ptr WRITE_XREF_FILE	;@0F8FE
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0	;@0F903
@@19:	clc	;@0F908
	retf	;@0F909
; PASS_LINE_CALLBACK, PASS_STOP_TEST: the routines ASSEMBLE gives PASS_RUN: a line assembled from
; its start (through [STATEMENT_DISPATCHER]); zero flag when the pass goes on ([END_SEEN] clear).
PASS_LINE_CALLBACK	label	near
	xor	si, si	;@0F90A
	jmp	word ptr ds:[STATEMENT_DISPATCHER]	;@0F90C
PASS_STOP_TEST	label	near
	cmp	byte ptr ds:[END_SEEN], 0	;@0F910
	ret	;@0F915

; ADD_INCLUDE_PATH_DX: ADD_INCLUDE_PATH for the name at DX.
ADD_INCLUDE_PATH_DX:	mov	bx, dx	;@0F916
	call	far ptr ADD_INCLUDE_PATH	;@0F918
	ret	;@0F91D

; ASSEMBLE_LINE: tokenize and assemble the one line at ES:DI (a /d option's text, or one of the ??
; equates' EQU lines); a forward reference left unresolved is "Illegal forward reference".
ASSEMBLE_LINE:	call	SET_SOURCE_LINE	;@0F91E
	call	ASSEMBLE_STATEMENT	;@0F921
	test	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0F924
	je	@@1	;@0F929
	mov	cx, 2Dh	;@0F92B
	jmp	ERROR_REPORT	;@0F92E
@@1:	ret	;@0F931
	call	far ptr SOURCE_FILE_LINE	;@0F932
	call	far ptr SOURCE_CONTEXT_NAME	;@0F937
	ret	;@0F93C

; FREE_ALL_POOLS: give back every pool's unused space (source, symbol, pass, operand, object), each
; pool's reclaim repeated while it succeeds, then AX = the heap's free paragraphs (HEAP_FREE_SPACE).
FREE_ALL_POOLS:	call	far ptr RECLAIM_SOURCE_BLOCK	;@0F93D
	jae	FREE_ALL_POOLS	;@0F942
@@1:	call	far ptr RECLAIM_SOURCE_POOL	;@0F944
	jae	@@1	;@0F949
@@2:	call	far ptr RECLAIM_SYMBOL_POOLS	;@0F94B
	jae	@@2	;@0F950
@@3:	call	RECLAIM_PASS_BLOCK	;@0F952
	jae	@@3	;@0F955
@@4:	call	FREE_KEPT_OPERANDS	;@0F957
	jae	@@4	;@0F95A
@@5:	call	far ptr OBJ_FREE_POOL	;@0F95C
	jae	@@5	;@0F961
	call	far ptr HEAP_FREE_SPACE	;@0F963
	ret	;@0F968

; SELECT_DISPATCHER: the statement dispatcher for the mode ([575Ah] STATEMENT_DISPATCHER:
; STATEMENT_IDEAL in Ideal mode, else STATEMENT_MASM); for MASM mode also the
; dispatch limits: QUIRKS (MODE_FLAGS 2000h clear) gives MASM_KEYWORD_LIMIT 60h and
; NAMED_HANDLER_BASE 16h (else 64h, 17h), and MASM51 (4000h clear) the named-statement keyword table
; 5826h with 4 more entries (else 582Eh) in NAMED_KEYWORD_TABLE and NAMED_KEYWORD_COUNT.
SELECT_DISPATCHER:	mov	ax, word ptr ds:[MODE_FLAGS]	;@0F969
	test	ax, 1000h	;@0F96C
	jne	@@4	;@0F96F
	mov	word ptr ds:[STATEMENT_DISPATCHER], offset STATEMENT_MASM	;@0F971
	test	ax, 2000h	;@0F977
	jne	@@2	;@0F97A
	mov	word ptr ds:[MASM_KEYWORD_LIMIT], 60h	;@0F97C
	mov	word ptr ds:[NAMED_HANDLER_BASE], 16h	;@0F982
	test	ax, 4000h	;@0F988
	je	@@1	;@0F98B
	mov	word ptr ds:[NAMED_KEYWORD_TABLE], KW_COLON	;@0F98D
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 13h	;@0F993
	ret	;@0F999
@@1:	mov	word ptr ds:[NAMED_KEYWORD_TABLE], SYM_DGROUP+07Ch	;@0F99A
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 17h	;@0F9A0
	ret	;@0F9A6
@@2:	mov	word ptr ds:[MASM_KEYWORD_LIMIT], 64h	;@0F9A7
	mov	word ptr ds:[NAMED_HANDLER_BASE], 17h	;@0F9AD
	test	ax, 4000h	;@0F9B3
	je	@@3	;@0F9B6
	mov	word ptr ds:[NAMED_KEYWORD_TABLE], KW_COLON	;@0F9B8
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 14h	;@0F9BE
	ret	;@0F9C4
@@3:	mov	word ptr ds:[NAMED_KEYWORD_TABLE], SYM_DGROUP+07Ch	;@0F9C5
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 18h	;@0F9CB
	ret	;@0F9D1
@@4:	mov	word ptr ds:[STATEMENT_DISPATCHER], offset STATEMENT_IDEAL	;@0F9D2
	ret	;@0F9D8

; SET_DATE_TIME_EQUATES: fill in the texts of ??date (DOS's date in the country's order), ??time
; (DOS's time), both with the country's separators, ??filename (the module name, blank-padded to
; 8) and ??version (TASM_VERSION); set @FileName (SET_TEXT_EQUATE, unless the name is empty) and
; @Cpu, then assemble the four EQU lines.
SET_DATE_TIME_EQUATES:	call	far ptr GET_DATE	;@0F9D9
	mov	byte ptr ds:[DATE_EQU_SEPARATOR1], al	;@0F9DE
	mov	byte ptr ds:[DATE_EQU_SEPARATOR2], al	;@0F9E1
	mov	al, ch	;@0F9E4
	call	@@5	;@0F9E6
	mov	word ptr ds:[DATE_TEXT], ax	;@0F9E9
	mov	al, cl	;@0F9EC
	call	@@5	;@0F9EE
	mov	word ptr ds:[DATE_EQU_FIELD2], ax	;@0F9F1
	mov	al, dh	;@0F9F4
	call	@@5	;@0F9F6
	mov	word ptr ds:[DATE_EQU_FIELD3], ax	;@0F9F9
	call	far ptr GET_TIME	;@0F9FC
	mov	byte ptr ds:[TIME_EQU_SEPARATOR1], al	;@0FA01
	mov	byte ptr ds:[TIME_EQU_SEPARATOR2], al	;@0FA04
	mov	al, ch	;@0FA07
	call	@@5	;@0FA09
	mov	word ptr ds:[TIME_EQU_HOURS], ax	;@0FA0C
	mov	al, cl	;@0FA0F
	call	@@5	;@0FA11
	mov	word ptr ds:[TIME_EQU_MINUTES], ax	;@0FA14
	mov	al, dh	;@0FA17
	call	@@5	;@0FA19
	mov	word ptr ds:[TIME_EQU_SECONDS], ax	;@0FA1C
	mov	di, FILENAME_EQU_NAME	;@0FA1F
	mov	si, word ptr ds:[MODULE_NAME_PTR]	;@0FA22
	mov	cx, 8	;@0FA26
	xor	dx, dx	;@0FA29
	push	ss	;@0FA2B
	pop	es	;@0FA2C
@@1:	lodsb	;@0FA2D
	and	al, al	;@0FA2E
	je	@@2	;@0FA30
	stosb	;@0FA32
	inc	dx	;@0FA33
	loop	@@1	;@0FA34
	jmp	short @@3	;@0FA36
@@2:	mov	al, 20h	;@0FA38
	rep stosb	;@0FA3A
@@3:	mov	bx, word ptr ds:[MODULE_NAME_PTR]	;@0FA3C
	mov	cx, dx	;@0FA40
	jcxz	@@4	;@0FA42
	call	FIND_SYMBOL_OR_NUMBER	;@0FA44
	mov	ax, word ptr ds:[SYM_FILENAME]	;@0FA47
	call	far ptr HANDLE_ADDRESS	;@0FA4A
	mov	ax, dx	;@0FA4F
	call	SET_TEXT_EQUATE	;@0FA51
@@4:	call	SET_CPU_EQUATE	;@0FA54
	mov	al, byte ptr ds:[TASM_VERSION]	;@0FA57
	call	@@5	;@0FA5A
	mov	word ptr ds:[VERSION_EQU_MINOR], ax	;@0FA5D
	mov	al, byte ptr ds:[TASM_VERSION+1]	;@0FA60
	call	@@5	;@0FA63
	mov	word ptr ds:[VERSION_EQU_MAJOR], ax	;@0FA66
	push	ds	;@0FA69
	pop	es	;@0FA6A
	mov	di, DATE_EQU_TEXT	;@0FA6B
	call	ASSEMBLE_LINE	;@0FA6E
	push	ds	;@0FA71
	pop	es	;@0FA72
	mov	di, TIME_EQU_TEXT	;@0FA73
	call	ASSEMBLE_LINE	;@0FA76
	push	ds	;@0FA79
	pop	es	;@0FA7A
	mov	di, FILENAME_EQU_TEXT	;@0FA7B
	call	ASSEMBLE_LINE	;@0FA7E
	push	ds	;@0FA81
	pop	es	;@0FA82
	mov	di, VERSION_EQU_TEXT	;@0FA83
	jmp	ASSEMBLE_LINE	;@0FA86
@@5:	mov	ah, 2Fh	;@0FA89
@@6:	inc	ah	;@0FA8B
	sub	al, 0Ah	;@0FA8D
	jae	@@6	;@0FA8F
	add	al, 3Ah	;@0FA91
	xchg	al, ah	;@0FA93
	ret	;@0FA95

; SET_CPU_EQUATE: @Cpu's value from the processor flags, as text.
SET_CPU_EQUATE:	mov	ax, word ptr ds:[MODE_FLAGS]	;@0FA96
	mov	cx, ax	;@0FA99
	and	ax, 0D9Eh	;@0FA9B
	or	al, 1	;@0FA9E
	mov	bx, CPU_EQU_VALUE_TEXT	;@0FAA0
	call	PUT_HEX_WORD_2	;@0FAA3
	mov	bx, CPU_EQU_VALUE_TEXT	;@0FAA6
	mov	cx, 5	;@0FAA9
	call	ADD_SYMBOL_KIND_0B	;@0FAAC
	push	ax	;@0FAAF
	mov	ax, word ptr ds:[SYM_CPU]	;@0FAB0
	call	far ptr HANDLE_ADDRESS	;@0FAB3
	pop	ax	;@0FAB8

; SET_TEXT_EQUATE: make the symbol ES:BP a text macro whose text is the one token AX (a symbol, its
; name the text: DGROUP for @data, the module name for @FileName, the digits for @Cpu and @CodeSize,
; ...), unless it is already something else.
SET_TEXT_EQUATE:	push	ax	;@0FAB9
	call	CHECK_TEXT_NAME	;@0FABA
	pop	ax	;@0FABD
	jne	@@1	;@0FABE
	call	XREF_DEF_IF_LISTING	;@0FAC0
	jmp	DEFINE_TEXT_SYMBOL	;@0FAC3
@@1:	ret	;@0FAC6

; PUT_HEX_WORD_2: AX in four hex digits at DS:[BX] (another copy).
PUT_HEX_WORD_2:	push	ax	;@0FAC7
	mov	al, ah	;@0FAC8
	call	@@1	;@0FACA
	pop	ax	;@0FACD
@@1:	mov	ah, al	;@0FACE
	mov	cl, 4	;@0FAD0
	shr	al, cl	;@0FAD2
	call	@@2	;@0FAD4
	mov	al, ah	;@0FAD7
	and	al, 0Fh	;@0FAD9
@@2:	add	al, 30h	;@0FADB
	cmp	al, 39h	;@0FADD
	jbe	@@3	;@0FADF
	add	al, 7	;@0FAE1
@@3:	mov	byte ptr [bx], al	;@0FAE3
	inc	bx	;@0FAE5
	ret	;@0FAE6

; NEXT_LINE: finish the last line (in the listing pass) and read the next.
NEXT_LINE:	test	byte ptr ds:[PASS_FLAGS], 10h	;@0FAE7
	jne	@@1	;@0FAEC
	jmp	READ_SOURCE_LINE	;@0FAEE
@@1:	call	FINISH_LINE	;@0FAF1
	call	READ_SOURCE_LINE	;@0FAF4
	push	si	;@0FAF7
	call	@@3	;@0FAF8
	pop	si	;@0FAFB
	test	word ptr ds:[LISTING_FLAGS], 1	;@0FAFC
	jne	@@2	;@0FB02
	call	far ptr UNLIST_LINE	;@0FB04
@@2:	ret	;@0FB09
@@3:	mov	byte ptr ds:[LOCATION_LISTED], 0	;@0FB0A
	push	si	;@0FB0F
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@0FB10
	mov	dx, word ptr ds:[LINE_SOURCE]	;@0FB13
	call	far ptr SOURCE_FILE_LINE	;@0FB17
	push	ax	;@0FB1C
	call	far ptr SOURCE_CONTEXT_NAME	;@0FB1D
	pop	ax	;@0FB22
	call	far ptr LIST_LOCATION_RETF	;@0FB23
	mov	dx, word ptr ds:[LINE_SOURCE]	;@0FB28
	call	far ptr SOURCE_CONTEXT_NAME	;@0FB2C
	pop	bx	;@0FB31
	cmp	dl, 1	;@0FB32
	jne	@@4	;@0FB35
	call	far ptr LIST_TEXT	;@0FB37
	call	far ptr FAR_SOURCE_DEPTH	;@0FB3C
	call	far ptr LIST_DEPTH	;@0FB41
	test	word ptr ds:[LISTING_FLAGS], 8	;@0FB46
	jne	@@5	;@0FB4C
	call	far ptr UNLIST_LINE	;@0FB4E
	ret	;@0FB53
@@4:	call	far ptr LIST_TEXT	;@0FB54
	call	far ptr FAR_SOURCE_DEPTH	;@0FB59
	and	ax, ax	;@0FB5E
	je	@@5	;@0FB60
	call	far ptr LIST_DEPTH	;@0FB62
	test	word ptr ds:[LISTING_FLAGS], 4	;@0FB67
	jne	@@5	;@0FB6D
	call	far ptr UNLIST_LINE	;@0FB6F
@@5:	ret	;@0FB74
LIST_THEN_ASSEMBLE	label	near	; the listing pass's line routine: the line's text listed (NEXT_LINE's @@3), then assembled
	call	@@3	;@0FB75

; ASSEMBLE_STATEMENT: assemble the tokenized line through the dispatcher.
ASSEMBLE_STATEMENT:	xor	ax, ax	;@0FB78
	mov	byte ptr ds:[LINE_STATUS_FLAGS], al	;@0FB7A
	mov	si, ax	;@0FB7D
	jmp	word ptr ds:[STATEMENT_DISPATCHER]	;@0FB7F
	even	;@0FB83
ASSEMBLE_STATEMENT_2	label	near	; ASSEMBLE_STATEMENT again, word aligned: the line routine of the passes that do not list
	xor	ax, ax	;@0FB84
	mov	byte ptr ds:[LINE_STATUS_FLAGS], al	;@0FB86
	mov	si, ax	;@0FB89
	jmp	word ptr ds:[STATEMENT_DISPATCHER]	;@0FB8B

; FINISH_LINE: after a line in the listing pass: its errors put in the listing (REPORT_ERRORS_HERE),
; its listing line written (LIST_SOURCE_LINE; a line of a context with DL bit 0 whose location was
; not listed is unlisted unless LISTING_FLAGS 20h); zero flag while END has not been seen. Also
; PASS_RUN_2's stop routine in the listing pass (DI 0FB8Fh) and called by NEXT_LINE.
FINISH_LINE:	call	far ptr REPORT_ERRORS_HERE	;@0FB8F
	cmp	byte ptr ds:[LOCATION_LISTED], 0	;@0FB94
	je	@@2	;@0FB99
@@1:	call	far ptr FAR_LIST_SOURCE_LINE	;@0FB9B
	cmp	byte ptr ds:[END_SEEN], 0	;@0FBA0
	ret	;@0FBA5
@@2:	test	word ptr ds:[LISTING_FLAGS], 20h	;@0FBA6
	jne	@@1	;@0FBAC
	mov	dx, word ptr ds:[LINE_SOURCE]	;@0FBAE
	call	far ptr SOURCE_CONTEXT_NAME	;@0FBB2
	test	dl, 1	;@0FBB7
	je	@@1	;@0FBBA
	call	far ptr UNLIST_LINE	;@0FBBC
	jmp	@@1	;@0FBC1
STATEMENT_MASM	label	near	; the statement dispatcher of MASM mode (STATEMENT_DISPATCHER, SELECT_DISPATCHER)
	call	RESET_OPERANDS	;@0FBC3
	call	TOKEN_POSITION	;@0FBC6
	push	cx	;@0FBC9
	call	NEXT_TOKEN_RAW_8	;@0FBCA
	pop	cx	;@0FBCD
	jne	@@5	;@0FBCE
@@3:	mov	bx, ax	;@0FBD0
	add	si, 2	;@0FBD2
	and	ah, ah	;@0FBD5
	je	@@4	;@0FBD7
	mov	word ptr ds:[STATEMENT_NAME_POS], cx	;@0FBD9
	push	bx	;@0FBDD
	push	dx	;@0FBDE
	call	TOKEN_POSITION	;@0FBDF
	mov	word ptr ds:[STATEMENT_RESTART_POS], cx	;@0FBE2
	call	NEXT_TOKEN_RAW_8	;@0FBE6
	mov	cx, ax	;@0FBE9
	mov	di, dx	;@0FBEB
	pop	dx	;@0FBED
	pop	bx	;@0FBEE
	jne	@@8	;@0FBEF
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0FBF1
	jne	@@12	;@0FBF6
	mov	ax, bx	;@0FBF8
	sub	ax, word ptr ds:[FIRST_KEYWORD_SYMBOL]	;@0FBFA
	jb	@@11	;@0FBFE
	cmp	ax, word ptr ds:[MASM_KEYWORD_LIMIT]	;@0FC00
	jae	@@11	;@0FC04
	cmp	cx, word ptr ds:[KW_COLON]	;@0FC06
	je	@@12	;@0FC0A
	cmp	cx, word ptr ds:[KW_EQUALS]	;@0FC0C
	je	@@12	;@0FC10
	jmp	short @@10	;@0FC12
@@4:	jmp	@@20	;@0FC14
@@5:	jmp	DIRECTIVE_START	;@0FC17
@@6:	add	si, 2	;@0FC1A
	jmp	NAMED_STRUC_OR_RECORD_DATA	;@0FC1D
@@7:	jmp	STRUC_OR_RECORD_DATA	;@0FC20
@@8:	mov	ax, dx	;@0FC23
	call	IS_MACRO_WITH_BODY	;@0FC25
	je	@@15	;@0FC28
@@9:	mov	ax, dx	;@0FC2A
	call	IS_RECORD_OR_STRUC	;@0FC2C
	je	@@7	;@0FC2F
	mov	ax, bx	;@0FC31
	sub	ax, word ptr ds:[FIRST_KEYWORD_SYMBOL]	;@0FC33
	jb	@@16	;@0FC37
	cmp	ax, 424h	;@0FC39
	jae	@@16	;@0FC3C
@@10:	mov	di, ax	;@0FC3E
	mov	ax, bx	;@0FC40
	call	far ptr HANDLE_ADDRESS	;@0FC42
	call	NOTE_UNDEFINED_REF	;@0FC47
	jmp	word ptr [di+STATEMENT_HANDLER_TABLE]	;@0FC4A
	ret	;@0FC4E
@@11:	mov	ax, dx	;@0FC4F
	call	IS_MACRO_WITH_BODY	;@0FC51
	je	@@15	;@0FC54
@@12:	mov	ax, di	;@0FC56
	and	ah, ah	;@0FC58
	je	@@13	;@0FC5A
	call	IS_RECORD_OR_STRUC	;@0FC5C
	je	@@6	;@0FC5F
@@13:	mov	ax, cx	;@0FC61
	push	ss	;@0FC63
	pop	es	;@0FC64
	mov	di, word ptr ds:[NAMED_KEYWORD_TABLE]	;@0FC65
	mov	cx, word ptr ds:[NAMED_KEYWORD_COUNT]	;@0FC69
	repne scasw	;@0FC6D
	jne	@@9	;@0FC6F
	add	si, 2	;@0FC71
	mov	di, word ptr ds:[NAMED_HANDLER_BASE]	;@0FC74
	sub	di, cx	;@0FC78
	shl	di, 1	;@0FC7A
	jmp	word ptr [di+NAMED_STATEMENT_TABLE]	;@0FC7C
@@14:	ret	;@0FC80
@@15:	cmp	cx, word ptr ds:[SYM_MACRO]	;@0FC81
	je	@@12	;@0FC85
	test	byte ptr ds:[PASS_FLAGS], 2	;@0FC87
	jne	@@14	;@0FC8C
	mov	bx, dx	;@0FC8E
	call	DIRECTIVE_START	;@0FC90
	jne	@@14	;@0FC93
	call	XREF_NOTE_USE	;@0FC95
	call	RESTART_STATEMENT	;@0FC98
	mov	byte ptr ds:[LOCATION_LISTED], 0FFh	;@0FC9B
	mov	ax, dx	;@0FCA0
	jmp	START_MACRO_BODY	;@0FCA2
@@16:	call	DIRECTIVE_START	;@0FCA5
	jne	@@19	;@0FCA8
	mov	ax, dx	;@0FCAA
	call	IS_TEXT_OR_ALIAS	;@0FCAC
	jne	@@17	;@0FCAF
	call	RESTART_STATEMENT	;@0FCB1
	sub	si, 2	;@0FCB4
	call	NEXT_TOKEN	;@0FCB7
	jne	@@19	;@0FCBA
	call	RESTART_AT_STATEMENT_NAME	;@0FCBC
	call	TOKEN_POSITION	;@0FCBF
	push	cx	;@0FCC2
	call	NEXT_TOKEN	;@0FCC3
	pop	cx	;@0FCC6
	jmp	@@3	;@0FCC7
@@17:	call	NEXT_TOKEN_RAW_8	;@0FCCA
	jne	@@18	;@0FCCD
	and	ah, ah	;@0FCCF
	je	@@18	;@0FCD1
	mov	ax, dx	;@0FCD3
	call	IS_TEXT_MACRO	;@0FCD5
	jne	@@18	;@0FCD8
	call	RESTART_STATEMENT	;@0FCDA
	call	NEXT_TOKEN	;@0FCDD
	sub	si, 2	;@0FCE0
	call	RESTART_AT_STATEMENT_NAME	;@0FCE3
	call	TOKEN_POSITION	;@0FCE6
	push	cx	;@0FCE9
	call	NEXT_TOKEN_RAW	;@0FCEA
	pop	cx	;@0FCED
	jmp	@@3	;@0FCEE
@@18:	push	ax	;@0FCF1
	sub	si, 2	;@0FCF2
	call	NEXT_TOKEN_RAW_8	;@0FCF5
	pop	cx	;@0FCF8
	mov	ax, dx	;@0FCF9
	call	IS_MACRO_WITH_BODY	;@0FCFB
	je	@@15	;@0FCFE
	call	far ptr HANDLE_ADDRESS	;@0FD00
	jmp	@@29	;@0FD05
@@19:	jmp	SKIP_REST_OF_LINE	;@0FD08
@@20:	call	DIRECTIVE_START	;@0FD0B
	jne	@@21	;@0FD0E
	mov	cx, 61h	;@0FD10
	jmp	ERROR_REPORT	;@0FD13
@@21:	ret	;@0FD16
STATEMENT_IDEAL	label	near	; the statement dispatcher of Ideal mode (STATEMENT_DISPATCHER, SELECT_DISPATCHER)
	call	RESET_OPERANDS	;@0FD17
	call	NEXT_TOKEN_RAW	;@0FD1A
	jne	@@23	;@0FD1D
	and	ah, ah	;@0FD1F
	je	@@20	;@0FD21
	mov	bx, ax	;@0FD23
	mov	ax, dx	;@0FD25
	call	IS_MACRO_WITH_BODY	;@0FD27
	je	@@22	;@0FD2A
	mov	ax, bx	;@0FD2C
	sub	ax, word ptr ds:[IDEAL_FIRST_KEYWORD]	;@0FD2E
	jb	@@25	;@0FD32
	cmp	ax, 3B8h	;@0FD34
	jae	@@25	;@0FD37
	add	si, 2	;@0FD39
	mov	di, ax	;@0FD3C
	mov	ax, dx	;@0FD3E
	call	far ptr HANDLE_ADDRESS	;@0FD40
	call	NOTE_UNDEFINED_REF	;@0FD45
	jmp	word ptr [di+STATEMENT_HANDLER_TABLE+22h]	;@0FD48
@@22:	mov	bx, dx	;@0FD4C
	call	DIRECTIVE_START	;@0FD4E
	jne	@@24	;@0FD51
	add	si, 2	;@0FD53
	test	byte ptr ds:[PASS_FLAGS], 2	;@0FD56
	jne	@@24	;@0FD5B
	call	XREF_NOTE_USE	;@0FD5D
	mov	ax, dx	;@0FD60
	jmp	START_MACRO_BODY	;@0FD62
@@23:	jmp	DIRECTIVE_START	;@0FD65
@@24:	ret	;@0FD68
@@25:	mov	ax, dx	;@0FD69
	call	IS_RECORD_OR_STRUC	;@0FD6B
	je	@@26	;@0FD6E
	push	bx	;@0FD70
	push	dx	;@0FD71
	add	si, 2	;@0FD72
	call	NEXT_TOKEN_RAW	;@0FD75
	pop	cx	;@0FD78
	pop	bx	;@0FD79
	jne	@@28	;@0FD7A
	push	dx	;@0FD7C
	mov	dx, cx	;@0FD7D
	push	ss	;@0FD7F
	pop	es	;@0FD80
	mov	di, SYM_DGROUP+07Ch	;@0FD81
	mov	cx, 0Eh	;@0FD84
	repne scasw	;@0FD87
	pop	ax	;@0FD89
	jne	@@27	;@0FD8A
	add	si, 2	;@0FD8C
	mov	di, 0Dh	;@0FD8F
	sub	di, cx	;@0FD92
	shl	di, 1	;@0FD94
	jmp	word ptr [di+NAMED_STATEMENT_TABLE]	;@0FD96
@@26:	add	si, 2	;@0FD9A
	jmp	STRUC_OR_RECORD_DATA	;@0FD9D
@@27:	and	ah, ah	;@0FDA0
	je	@@28	;@0FDA2
	call	IS_RECORD_OR_STRUC	;@0FDA4
	jne	@@28	;@0FDA7
	add	si, 2	;@0FDA9
	jmp	NAMED_STRUC_OR_RECORD_DATA	;@0FDAC
@@28:	call	DIRECTIVE_START	;@0FDAF
	jne	@@30	;@0FDB2
	mov	ax, dx	;@0FDB4
	call	far ptr HANDLE_ADDRESS	;@0FDB6
@@29:	call	NOTE_UNDEFINED_REF	;@0FDBB
	test	byte ptr ds:[PASS_FLAGS], 0Bh	;@0FDBE
	jne	@@31	;@0FDC3
	or	byte ptr ds:[LINE_STATUS_FLAGS], 3	;@0FDC5
@@30:	jmp	SKIP_REST_OF_LINE	;@0FDCA
@@31:	mov	cx, 8	;@0FDCD
	call	ERROR_REPORT	;@0FDD0
	jmp	SKIP_REST_OF_LINE	;@0FDD3
; ERROR_PROCESSOR: "Illegal instruction for currently selected processor(s)": the target of the
; encoders' and instructions' processor checks.
ERROR_PROCESSOR:	mov	cx, 68h	;@0FDD6
	jmp	ERROR_REPORT	;@0FDD9

; END_OF_STATEMENT: anything left on the line is "Extra characters on line".
END_OF_STATEMENT:	call	NEXT_TOKEN	;@0FDDC
	jne	@@1	;@0FDDF
	call	SKIP_REST_OF_LINE	;@0FDE1
	mov	cx, 6	;@0FDE4
	jmp	ERROR_REPORT	;@0FDE7
@@1:	ret	;@0FDEA

; DECORATE_PROC_NAME: DECORATE_PUBLIC_NAME for the procedure's name ([STATEMENT_NAME_POS]).
DECORATE_PROC_NAME:	mov	cx, word ptr ds:[STATEMENT_NAME_POS]	;@0FDEB
	jmp	DECORATE_PUBLIC_NAME	;@0FDEF
; RESTART_AT_STATEMENT_NAME: tokenize the line again from the statement's name ([STATEMENT_NAME_POS],
; RESTART_LINE).
RESTART_AT_STATEMENT_NAME:	mov	ax, word ptr ds:[STATEMENT_NAME_POS]	;@0FDF2
	jmp	RESTART_LINE	;@0FDF5

; RESTART_STATEMENT: (MASM mode) tokenize the statement again from its saved start ([STATEMENT_RESTART_POS]).
RESTART_STATEMENT:	test	word ptr ds:[MODE_FLAGS], 1000h	;@0FDF8
	jne	@@1	;@0FDFE
	mov	ax, word ptr ds:[STATEMENT_RESTART_POS]	;@0FE00
	jmp	RESTART_LINE	;@0FE03
@@1:	ret	;@0FE06

; EMIT_PENDING_PROLOG: before the first instruction of a procedure that needs one ([PROC_LANGUAGE_FLAGS] bit
; 7), emit its entry code (EMIT_PROLOG); zero flag when assembly goes on.
EMIT_PENDING_PROLOG:	call	DIRECTIVE_START	;@0FE07
	jne	EMIT_PROLOG_RET	;@0FE0A
; EMIT_PROLOG_IF_PENDING: EMIT_PENDING_PROLOG past its DIRECTIVE_START test: a procedure's entry
; code still due ([PROC_LANGUAGE_FLAGS] bit 7) emitted now, outside a structure; zero flag clear
; when it was.
EMIT_PROLOG_IF_PENDING:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 80h	;@0FE0C
	jne	EMIT_PROLOG_DUE	;@0FE11
; EMIT_PROLOG_RET: a return: no entry code due (or DIRECTIVE_START's flags kept).
EMIT_PROLOG_RET:	ret	;@0FE13
; EMIT_PROLOG_DUE: the entry code due: inside a structure only the zero flag set; else
; the bit cleared, the line tokenized and EMIT_PROLOG run, zero flag clear.
EMIT_PROLOG_DUE:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0	;@0FE14
	jne	@@1	;@0FE19
	and	byte ptr ds:[PROC_LANGUAGE_FLAGS], 7Fh	;@0FE1B
	push	bx	;@0FE20
	push	cx	;@0FE21
	push	dx	;@0FE22
	call	SKIP_REST_OF_LINE	;@0FE23
	call	EMIT_PROLOG	;@0FE26
	pop	dx	;@0FE29
	pop	cx	;@0FE2A
	pop	bx	;@0FE2B
	xor	al, al	;@0FE2C
	dec	al	;@0FE2E
	ret	;@0FE30
@@1:	xor	al, al	;@0FE31
	ret	;@0FE33
; DIRECTIVE_START_CTL: DIRECTIVE_START for the listing controls (%LIST, %MACS, %CREF, %CONDS, TITLE,
; %TRUNC, %SYMS, %CTLS ...): in the listing pass (PASS_FLAGS bit 0) the line kept out of the listing
; unless %CTLS ([LISTING_FLAGS] bit 1); then IN_FALSE_CONDITIONAL, zero flag clear inside a false
; conditional. (formerly DIRECTIVE_START_MACRO).
DIRECTIVE_START_CTL:	test	byte ptr ds:[PASS_FLAGS], 1	;@0FE34
	je	IN_FALSE_CONDITIONAL	;@0FE39
	test	word ptr ds:[LISTING_FLAGS], 2	;@0FE3B
	jne	IN_FALSE_CONDITIONAL	;@0FE41
	call	far ptr UNLIST_LINE	;@0FE43
	jmp	short IN_FALSE_CONDITIONAL	;@0FE48
; DIRECTIVE_START_LIST: DIRECTIVE_START for the page directives (PAGE, %NEWPAGE, SUBTTL ...): zero
; flag clear (skip) outside the listing pass; in it, the line unlisted unless %CTLS, then
; IN_FALSE_CONDITIONAL.
DIRECTIVE_START_LIST:	test	byte ptr ds:[PASS_FLAGS], 1	;@0FE4A
	je	@@1	;@0FE4F
	test	word ptr ds:[LISTING_FLAGS], 2	;@0FE51
	jne	IN_FALSE_CONDITIONAL	;@0FE57
	call	far ptr UNLIST_LINE	;@0FE59
	jmp	short IN_FALSE_CONDITIONAL	;@0FE5E
@@1:	xor	al, al	;@0FE60
	dec	al	;@0FE62
	ret	;@0FE64
; DIRECTIVE_START_COND: DIRECTIVE_START for the conditionals (IF, IFE, IF1 ...): in the listing pass
; the line kept out of the listing unless %CONDS ([LISTING_FLAGS] bit 4); then IN_FALSE_CONDITIONAL.
DIRECTIVE_START_COND:	test	byte ptr ds:[PASS_FLAGS], 1	;@0FE65
	je	IN_FALSE_CONDITIONAL	;@0FE6A
	test	word ptr ds:[LISTING_FLAGS], 10h	;@0FE6C
	jne	DIRECTIVE_START	;@0FE72
	call	far ptr UNLIST_LINE	;@0FE74

; DIRECTIVE_START (and the _COND, _MACRO, _LIST forms): every directive handler begins here: in
; the listing pass the line is kept out of the listing unless the list control ([LISTING_FLAGS]: bit 1,
; 10h, 2) says to show such lines; then zero flag clear (skip the directive) inside a false
; conditional.
DIRECTIVE_START:	test	byte ptr ds:[PASS_FLAGS], 1	;@0FE79
	je	IN_FALSE_CONDITIONAL	;@0FE7E
	test	word ptr ds:[LISTING_FLAGS], 1	;@0FE80
	jne	IN_FALSE_CONDITIONAL	;@0FE86
	call	far ptr UNLIST_LINE	;@0FE88

; IN_FALSE_CONDITIONAL: zero flag clear while assembly is off in a false conditional ([COND_FALSE_LEVEL]).
IN_FALSE_CONDITIONAL:	cmp	byte ptr ds:[COND_FALSE_LEVEL], 0	;@0FE8D
	jne	@@1	;@0FE92
	ret	;@0FE94
@@1:	test	byte ptr ds:[PASS_FLAGS], 1	;@0FE95
	je	@@2	;@0FE9A
	test	word ptr ds:[LISTING_FLAGS], 10h	;@0FE9C
	jne	@@3	;@0FEA2
	call	far ptr UNLIST_LINE	;@0FEA4
@@2:	xor	al, al	;@0FEA9
	dec	al	;@0FEAB
@@3:	ret	;@0FEAD

; NEED_OPERAND: an instruction with no operand left is "Too few operands to instruction".
NEED_OPERAND:	call	PARSE_OPERAND	;@0FEAE
	jne	@@1	;@0FEB1
	ret	;@0FEB3
@@1:	call	NEW_OPERAND	;@0FEB4
	mov	cx, 0Dh	;@0FEB7
	jmp	ERROR_REPORT	;@0FEBA

; PARSE_TWO_OPERANDS: an instruction's two operands "op1, op2": AX the first operand, ES the
; second (both PARSE_OPERAND); "Too few operands to instruction" when the first or the comma is
; missing, "Need address or register" when the second is (an empty operand made in each case). The
; callers encode afterwards. (formerly ENC_REG_RM).
PARSE_TWO_OPERANDS:	call	PARSE_OPERAND	;@0FEBD

; PARSE_SECOND_OPERAND: PARSE_TWO_OPERANDS after its first PARSE_OPERAND (flags and ES:BP from it):
; the comma and the second operand, AX:DI the first and ES:BP the second; MOVS and CMPS enter here
; after parsing their first operand themselves, so that they can change the default segment
; (DEFAULT_SEG_DS / DEFAULT_SEG_ES) between the two operands. (formerly ENC_MOVS_CMPS).
PARSE_SECOND_OPERAND:	jne	@@1	;@0FEC0
	call	NEXT_TOKEN	;@0FEC2
	jne	@@2	;@0FEC5
	cmp	ax, word ptr ds:[KW_COMMA]	;@0FEC7
	jne	@@2	;@0FECB
	add	si, 2	;@0FECD
	push	es	;@0FED0
	push	bp	;@0FED1
	call	PARSE_OPERAND	;@0FED2
	pop	di	;@0FED5
	pop	ax	;@0FED6
	jne	REPORT_OPERAND_ERROR	;@0FED7
	ret	;@0FED9
@@1:	call	NEW_OPERAND	;@0FEDA
@@2:	push	es	;@0FEDD
	push	bp	;@0FEDE
	call	NEW_OPERAND	;@0FEDF
	pop	di	;@0FEE2
	pop	ax	;@0FEE3
	mov	cx, 0Dh	;@0FEE4
	jmp	ERROR_REPORT	;@0FEE7
; REPORT_OPERAND_ERROR: "Need address or register" (a warning unless [MODE_FLAGS] bit 2000h), a new
; operand made for the missing one; AX:DI kept.
REPORT_OPERAND_ERROR:	push	ax	;@0FEEA
	push	di	;@0FEEB
	call	NEW_OPERAND	;@0FEEC
	pop	di	;@0FEEF
	pop	ax	;@0FEF0
	mov	cx, 0Ah	;@0FEF1
	test	word ptr ds:[MODE_FLAGS], 2000h	;@0FEF4
	jne	@@1	;@0FEFA
	or	cx, 8000h	;@0FEFC
@@1:	push	di	;@0FF00
	call	ERROR_REPORT	;@0FF01
	pop	di	;@0FF04
	ret	;@0FF05

; PARSE_THREE_OPERANDS: SHLD's and SHRD's three operands "op1, op2, op3": DX:BX the first, AX:DI the
; second, ES:BP the third; "Too few operands to instruction" when the first operand or a comma is
; missing, "Need address or register" (REPORT_OPERAND_ERROR) when the second or third is (empty
; operands made); ENC_DOUBLE_SHIFT encodes afterwards (ENC_DOUBLE_SHIFT_BODY_2). (formerly
; ENC_DOUBLE_SHIFT_BODY).
PARSE_THREE_OPERANDS:	call	PARSE_OPERAND	;@0FF06
	jne	@@1	;@0FF09
	call	NEXT_TOKEN	;@0FF0B
	jne	@@2	;@0FF0E
	cmp	ax, word ptr ds:[KW_COMMA]	;@0FF10
	jne	@@2	;@0FF14
	add	si, 2	;@0FF16
	push	es	;@0FF19
	push	bp	;@0FF1A
	call	PARSE_OPERAND	;@0FF1B
	pop	di	;@0FF1E
	pop	ax	;@0FF1F
	jne	@@4	;@0FF20
	push	ax	;@0FF22
	push	di	;@0FF23
	call	NEXT_TOKEN	;@0FF24
	pop	bx	;@0FF27
	pop	dx	;@0FF28
	jne	@@3	;@0FF29
	cmp	ax, word ptr ds:[KW_COMMA]	;@0FF2B
	jne	@@3	;@0FF2F
	add	si, 2	;@0FF31
	push	es	;@0FF34
	push	bp	;@0FF35
	push	dx	;@0FF36
	push	bx	;@0FF37
	call	PARSE_OPERAND	;@0FF38
	pop	bx	;@0FF3B
	pop	dx	;@0FF3C
	pop	di	;@0FF3D
	pop	ax	;@0FF3E
	jne	@@5	;@0FF3F
	ret	;@0FF41
@@1:	call	NEW_OPERAND	;@0FF42
@@2:	push	es	;@0FF45
	push	bp	;@0FF46
	call	NEW_OPERAND	;@0FF47
	pop	di	;@0FF4A
	pop	ax	;@0FF4B
@@3:	push	ax	;@0FF4C
	push	di	;@0FF4D
	push	es	;@0FF4E
	push	bp	;@0FF4F
	call	NEW_OPERAND	;@0FF50
	pop	di	;@0FF53
	pop	ax	;@0FF54
	pop	bx	;@0FF55
	pop	dx	;@0FF56
	mov	cx, 0Dh	;@0FF57
	push	dx	;@0FF5A
	push	bx	;@0FF5B
	push	di	;@0FF5C
	call	ERROR_REPORT	;@0FF5D
	pop	di	;@0FF60
	pop	bx	;@0FF61
	pop	dx	;@0FF62
	ret	;@0FF63
@@4:	push	ax	;@0FF64
	push	di	;@0FF65
	call	NEW_OPERAND	;@0FF66
	pop	bx	;@0FF69
	pop	dx	;@0FF6A
	mov	ax, es	;@0FF6B
	mov	di, bp	;@0FF6D
@@5:	push	dx	;@0FF6F
	push	bx	;@0FF70
	call	REPORT_OPERAND_ERROR	;@0FF71
	pop	bx	;@0FF74
	pop	dx	;@0FF75
	ret	;@0FF76
SEG1	ends

	end
