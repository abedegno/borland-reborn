	.286p
	locals
	include	DGROUP.INC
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
	public	HEAP_INIT
	public	ALLOC_BLOCK
	public	FREE_BLOCK
	public	HANDLE_ADDRESS
	public	ADDRESS_HANDLE
	public	ALLOC_HANDLE
	public	FREE_HANDLE
	public	SMALL_HANDLE_ADDRESS
	public	SMALL_ADDRESS_HANDLE
	public	LIST_TEXT
	public	LIST_LOCATION
	public	UNLIST_LINE_ALWAYS
	public	LIST_HEX_WITH_SUFFIX
	public	LIST_RESERVED_BYTES
	public	LIST_SEGMENT_PREFIX
	public	LIST_SIZE_PREFIX
	public	LIST_REP_PREFIX
	public	PUT_CHAR_3910
	public	LIST_CODE_TEXT
	public	LIST_NUMBER
	public	LIST_DUP_COUNT
	public	LIST_CLOSE_PAREN
	public	FAR_XREF_NOTE_DEF
	public	FAR_XREF_NOTE_USE
	public	XREF_NOTE_NAME
	public	SYMTAB_VALUE_LINE
	public	SYMTAB_FIELD_LINE
	public	PUSH_SOURCE
	public	QUEUE_TEXT_LINE
	public	START_QUEUED_TEXT
	public	FAR_READ_CURRENT_LINE
	public	FAR_READ_SOURCE_LINE
	public	SOURCE_FILE_LINE
	public	FAR_SET_SOURCE
	public	COMPARE_SOURCE_POSITIONS
	public	ERROR_REPORT_FAR
	public	NEW_OBJ_RECORD_FIELD
	public	NEW_OBJ_STRUC_MEMBER
	public	NEW_OBJ_STRUC_TYPE
	public	NEW_OBJ_UNION_TYPE
	public	STREAM_NOTE_LINE
	public	DEBUG_ENTRY_COMMENT
	public	DEBUG_ENTRY_LOCALS
	public	DEBUG_ENTRY_LOCALS_2
	public	DEBUG_ENTRY_LOCALS_3
	public	DEBUG_ENTRY_BEGIN_SCOPE
	public	DEBUG_ENTRY_END_SCOPE
	public	DEBUG_ENTRY_COMMENT_END
	public	STREAM_NOTE_QDEBUG_LINE
	public	NEW_OBJ_DOSSEG
	public	NEW_OBJ_INCLUDELIB
	public	NEW_OBJ_DEPENDENCY
	public	NEW_OBJ_MODULE
	public	NEW_OBJ_GROUP
	public	NEW_OBJ_SEGMENT
	public	NEW_OBJ_EXTERN
	public	NEW_OBJ_COMM
	public	NEW_OBJ_PUBLIC
	public	NEW_OBJ_PUBLIC_REF
	public	NEW_OBJ_PUBLICDLL
	public	NEW_OBJ_LOCALS
	public	NEW_OBJ_LOCALS_2
	public	NEW_OBJ_LOCALS_3
	public	NEW_OBJ_MODEND
	public	SEGMENT_MOVE_TO
	public	SEGMENT_ORG_ENTRY
	public	NEW_DUP_ENTRY
	public	NEW_DATA_ENTRY
	public	NEW_OBJ_ARRAY_TYPE
	public	NEW_OBJ_NEAR_PTR_TYPE
	public	NEW_OBJ_FAR_PTR_TYPE
	public	NEW_OBJ_NEAR32_PTR_TYPE
	public	NEW_OBJ_FAR32_PTR_TYPE
	public	NEW_TYPE_INDEXES
	public	RESERVE_ENTRY
	public	STORE_DATA_BYTES
	public	TRIM_PENDING_DATA
	public	NOTE_DATA_FIXUP
	public	GROUP_ADD_SEGMENT
	public	FAR_FREE_OBJ_CHILDREN
	public	WRITE_OUT_LINE
	public	LIST_INIT, SYMBOLS_INIT	; for TASMX3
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
	public	HEADING_MACROS
	public	HEADING_RECORDS
	public	HEADING_SEGMENTS
	public	HEADING_STRUCTURES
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
	public	LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE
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
	public	STREAM_BEGIN_SCOPE
	public	STREAM_COMMENT
	public	STREAM_COMMENT_END
	public	STREAM_END_SCOPE
	public	STREAM_LINE
	public	STREAM_LINE_STEP
	public	STREAM_LOCALS
	public	STREAM_LOCALS_2
	public	STREAM_LOCALS_3
	public	STRUC_HAS_DATA
	public	SYMTAB_ALIAS
	public	SYMTAB_EXTERN
	public	SYMTAB_NEAR
	public	SYMTAB_NUMBER
	public	SYMTAB_NUMBER_2
	public	SYMTAB_RECORD_LINE
	public	SYMTAB_SEGMENT_LINE
	public	SYMTAB_STRUCTURE_LINE
	public	SYMTAB_TEXT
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
	extrn	WRITE_OUT_LINE_NEAR:near
	extrn	FAR_HEAP_INIT:far
	extrn	FAR_ASSEMBLE_INIT:far
	extrn	FAR_ASSEMBLE:far
	extrn	FAR_ADD_INCLUDE_PATH:far
	extrn	FAR_ASSEMBLE_LINE:far
	extrn	FAR_ASSEMBLE_DONE:far
	extrn	FAR_FREE_ALL_POOLS:far
	extrn	FAR_SYMBOL_NAME:far
	extrn	FAR_SYMBOL_NAME_TEXT:far
	extrn	FAR_SYMBOL_KIND:far
	extrn	FAR_LABEL_LOCATION:far
	extrn	FAR_LABEL_DEFINED_HERE:far
	extrn	FAR_SYMBOL_CURRENT_VALUE:far
	extrn	FAR_LOAD_EQUATE_VALUE:far
	extrn	FAR_TEXT_MACRO_VALUE:far
	extrn	FAR_ALIAS_TARGET:far
	extrn	FAR_SEGMENT_FIELDS:far
	extrn	FAR_SEGMENT_LOCATION:far
	extrn	FAR_FOR_EACH_STRUC_MEMBER:far
	extrn	FAR_FOR_EACH_RECORD_FIELD:far
	extrn	FAR_FOR_EACH_SYMBOL:far
	extrn	FAR_WRITE_OPERAND_TEXT:far
	extrn	FAR_RESET_OPERANDS:far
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
	extrn	FAR_CHECK_OPEN_BLOCKS:far
	extrn	FAR_NOTE_DEPENDENCY:far
	extrn	FAR_SYMBOL_NAME_2:far
	extrn	ERROR_REPORT:near
	extrn	FAR_MUL_32_RESULT:far
	extrn	STRUCTURE_SIZE:near
	extrn	FOR_EACH_MEMBER:near
	extrn	FAR_MUL_32_RESULT_2:far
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
	mov	ax, word ptr es:[bp+16h]	;@0A8B8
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
	mov	al, byte ptr es:[bp+1]	;@0A8D3
	and	al, 7	;@0A8D7
	cmp	al, 3	;@0A8D9
	je	@@1	;@0A8DB
	cmp	al, 2	;@0A8DD
	jne	@@4	;@0A8DF
@@1:	mov	ax, word ptr es:[bp+18h]	;@0A8E1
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
	cmp	ax, word ptr es:[bp+18h]	;@0A927
	jne	@@4	;@0A92B
@@2:	mov	ax, word ptr [di+OPND_SEGMENT]	;@0A92D
	mov	word ptr es:[bp+18h], ax	;@0A930
	jmp	short @@4	;@0A934
@@3:	xor	al, al	;@0A936
	dec	al	;@0A938
@@4:	push	ss	;@0A93A
	pop	ds	;@0A93B
	pop	di	;@0A93C
	ret	;@0A93D
@@5:	mov	al, byte ptr es:[bp+1]	;@0A93E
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
NOTE_FIXUP:	test	byte ptr es:[bp+4], 4	;@0A982
	jne	@@2	;@0A987
@@1:	ret	;@0A989
@@2:	test	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@0A98A
	jne	@@1	;@0A98F
	mov	bx, word ptr es:[bp+18h]	;@0A991
	mov	di, word ptr es:[bp+1Ah]	;@0A995
	mov	al, byte ptr es:[bp+1]	;@0A999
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
	mov	ax, word ptr es:[bp+26h]	;@0A9BA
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
OPERAND_FRAME:	test	byte ptr es:[bp+4], 4	;@0A9EE
	je	SIZE_FROM_TYPE_RET	;@0A9F3
	cmp	word ptr es:[bp+6], 0	;@0A9F5
	jne	OPERAND_NO_FRAME	;@0A9FA
	mov	bx, word ptr es:[bp+18h]	;@0A9FC
	test	byte ptr es:[bp+1], 8	;@0AA00
	je	OPERAND_FRAME_TYPE	;@0AA05
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@0AA07
	cmp	ax, word ptr es:[bp+1Ah]	;@0AA0A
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
@@2:	cmp	bx, word ptr es:[bp+1Ah]	;@0AA35
	jne	SIZE_FROM_TYPE_RET_2	;@0AA39
OPERAND_FRAME_CHECK	label	near
@@3:	mov	al, byte ptr es:[bp+1]	;@0AA3B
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
	test	byte ptr es:[bp+1], 8	;@0AA58
	je	SIZE_FROM_TYPE_RET_2	;@0AA5D
@@5:	cmp	byte ptr es:[bp+1], 3	;@0AA5F
	jne	OPERAND_NO_FRAME	;@0AA64
	sub	byte ptr es:[bp+1], 1	;@0AA66
	ret	;@0AA6B
OPERAND_NO_FRAME	label	near
@@6:	and	byte ptr es:[bp+4], 0FBh	;@0AA6C
	xor	ax, ax	;@0AA71
	mov	byte ptr es:[bp+1], al	;@0AA73
	mov	word ptr es:[bp+1Ah], ax	;@0AA77
	mov	word ptr es:[bp+18h], ax	;@0AA7B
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
CHECK_OVERFLOW:	mov	al, byte ptr es:[bp+24h]	;@0AADC
	cbw	;@0AAE0
	mov	byte ptr es:[bp+24h], ah	;@0AAE1
	test	word ptr ds:[MODE_FLAGS], 1008h	;@0AAE5
	jne	@@1	;@0AAEB
	mov	al, ah	;@0AAED
	cbw	;@0AAEF
	mov	word ptr es:[bp+0Ch], ax	;@0AAF0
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
CHECK_VALUE_SIGN:	mov	al, byte ptr es:[bp+24h]	;@0AB17
	and	al, al	;@0AB1B
	je	@@1	;@0AB1D
	cmp	al, 0FFh	;@0AB1F
	jne	CHECK_OVERFLOW	;@0AB21
@@1:	test	word ptr ds:[MODE_FLAGS], 1008h	;@0AB23
	jne	@@2	;@0AB29
	cbw	;@0AB2B
	cmp	ax, word ptr es:[bp+0Ch]	;@0AB2C
	jne	CHECK_OVERFLOW	;@0AB30
@@2:	ret	;@0AB32
	even	;@0AB33

; RESOLVE_OPERAND: an operand whose number is still text (OPND_FLAGS bit 0, OPND_NUMBER_NAME the
; kind 0Bh symbol named by the number) gets its value: NUMBER_VALUE_BUFFER (AH = OPND_FLAGS bit 1)
; converts the text into OPND_VALUE, OPND_VALUE_HIGH and OPND_VALUE_TOP, and OPND_NUMBER_NAME and
; the flag are cleared; any other operand is left as it is.
RESOLVE_OPERAND:	test	byte ptr es:[bp+4], 1	;@0AB34
	je	@@1	;@0AB39
	mov	ah, byte ptr es:[bp+4]	;@0AB3B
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
	mov	word ptr es:[bp+0Ah], ax	;@0AB59
	mov	al, byte ptr [bx+4]	;@0AB5D
	mov	byte ptr es:[bp+24h], al	;@0AB60
	mov	ax, word ptr [bx+2]	;@0AB64
	mov	word ptr es:[bp+0Ch], ax	;@0AB67
	mov	word ptr es:[bp+8], 0	;@0AB6B
	and	byte ptr es:[bp+4], 0FEh	;@0AB71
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
	mov	di, 586Ch	;@0ACC7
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
	mov	di, 589Ah	;@0AE27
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
	mov	di, 58AAh	;@0AF04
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
	mov	si, 0B8FFh	;@0B3D4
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
	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], 2924h	;@0B41A
	call	IS_RECORD	;@0B420
	je	@@3	;@0B423
	cmp	ax, word ptr ds:[CURRENT_STRUCTURE]	;@0B425
	jne	@@1	;@0B429
	and	ax, ax	;@0B42B
	je	@@1	;@0B42D
	mov	cx, 49h	;@0B42F
	jmp	ERROR_REPORT	;@0B432
@@1:	mov	word ptr ds:[DATA_VALUE_HANDLER], 0B891h	;@0B435
	mov	word ptr ds:[DATA_UNINIT_HANDLER], 0B79Fh	;@0B43B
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
	mov	word ptr ds:[DATA_VALUE_HANDLER], 0B824h	;@0B463
	mov	word ptr ds:[DATA_UNINIT_HANDLER], 0B790h	;@0B469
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
	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], 2924h	;@0B4A3
	mov	word ptr ds:[DATA_VALUE_HANDLER], 0B7C0h	;@0B4A9
	mov	word ptr ds:[DATA_UNINIT_HANDLER], 0B790h	;@0B4AF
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
@@1:	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], 0B76Bh	;@0B4D2
	mov	word ptr ds:[DATA_VALUE_HANDLER], 0B7C0h	;@0B4D8
	mov	word ptr ds:[DATA_UNINIT_HANDLER], 0B790h	;@0B4DE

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
; DATA_PTR_TARGET). After them come, without labels, the item handlers the data directives store:
; 0B76Bh (DD, DQ, DT: an item's first token, NEXT_TOKEN in Ideal mode, else NEXT_TOKEN_4); 0B790h
; (the "?" of plain data and of a record: DATA_RESERVE_HANDLERS by DATA_TYPE_CODE); 0B79Fh (a
; structure's "?": its size reserved as a DUP); 0B7C0h (a plain value, parsed with MODE_FLAGS bit 8
; set: "count DUP" to PARSE_DUP, else DATA_ITEM_HANDLERS by DATA_TYPE_CODE, with "Directive ignored
; in Turbo Pascal model" (807Fh) in the segment named DATA outside a structure under
; RADIX_AND_STACK_FLAGS bit 80h when WARNING_FLAGS bit 4000h is on); 0B824h (a record's value:
; "<...>" through RECORD_DEFAULT_VALUE with INIT_NEXT_FIELD, then emitted as 0B7C0h emits a value
; ("Too many initial values" (52h), "Need right angle bracket" (9)), or an expression before DUP;
; else "Need angle brackets for structure fill" (4Dh)); 0B891h (a structure's value: "<...>" through
; FOR_EACH_MEMBER with the table at 1F9Ch from the location counter (kept in DUP_REPEAT_COUNT), then
; STRUC_FILL_GAP to its size (52h, 9 as for a record); without "<" as 0B824h without "<").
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
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]	;@0B790
	sub	bl, 21h	;@0B794
	xor	bh, bh	;@0B797
	shl	bx, 1	;@0B799
	jmp	word ptr [bx+DATA_RESERVE_HANDLERS]	;@0B79B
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
	mov	byte ptr ds:[DATA_VALUE_KIND], 0	;@0B824
	call	NEXT_TOKEN	;@0B829
	jne	@@12	;@0B82C
	cmp	ax, word ptr ds:[SYM_LT]	;@0B82E
	jne	@@16	;@0B832
	add	si, 2	;@0B834
	mov	word ptr ds:[INIT_TOKEN_POS], si	;@0B837
	mov	si, 0B8FFh	;@0B83B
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
	mov	si, 1F9Ch	;@0B8C2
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
	mov	si, 1F9Ch	;@0BA03
	call	FOR_EACH_MEMBER	;@0BA06
	call	STRUC_FILL_GAP	;@0BA09
	jmp	short @@5	;@0BA0C
@@4:	mov	si, 1FD8h	;@0BA0E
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
	mov	si, 1FE2h	;@0BA3C
	call	FOR_EACH_MEMBER	;@0BA3F
	pop	bp	;@0BA42
	pop	es	;@0BA43
	jae	@@12	;@0BA44
	call	STRUC_FILL_GAP_2	;@0BA46
	jne	@@11	;@0BA49
	mov	si, 1FC4h	;@0BA4B
	call	FOR_EACH_MEMBER	;@0BA4E
	call	STRUC_FILL_GAP	;@0BA51
	jmp	short @@12	;@0BA54
@@11:	mov	si, 1FD8h	;@0BA56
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
; (the structure value handler at 0B891h; INIT_UNION_DEFAULT for a nested list), one handler per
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
	mov	si, 1FA6h	;@0BAB8
	call	FOR_EACH_MEMBER	;@0BABB
	cmp	word ptr ds:[INIT_VALUE_LEFT], 0	;@0BABE
	je	@@15	;@0BAC3
	mov	cx, 50h	;@0BAC5
	call	ERROR_REPORT	;@0BAC8
@@15:	pop	word ptr ds:[INIT_VALUE_LEFT]	;@0BACB
	pop	word ptr ds:[INIT_MEMBER_COUNT]	;@0BACF
	jmp	short @@19	;@0BAD3
@@16:	mov	si, 1FCEh	;@0BAD5
	call	FOR_EACH_MEMBER	;@0BAD8
	jmp	short @@19	;@0BADB
@@17:	add	si, 2	;@0BADD
	jmp	short @@20	;@0BAE0
@@18:	push	es	;@0BAE2
	push	bp	;@0BAE3
	mov	si, 1FE2h	;@0BAE4
	call	FOR_EACH_MEMBER	;@0BAE7
	pop	bp	;@0BAEA
	pop	es	;@0BAEB
	jae	@@19	;@0BAEC
	call	STRUC_FILL_GAP_2	;@0BAEE
	jne	@@22	;@0BAF1
	mov	si, 1FBAh	;@0BAF3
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
	mov	si, 1FB0h	;@0BB23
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
	mov	si, 1FB0h	;@0BB68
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
	mov	di, 1FECh	;@0BBFC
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
	mov	si, 1FBAh	;@0BC10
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
	mov	si, 1FE2h	;@0BC41
	call	FOR_EACH_MEMBER	;@0BC44
	pop	bp	;@0BC47
	pop	es	;@0BC48
	jae	EMIT_STRUC_MEMBER_RET	;@0BC49
	call	STRUC_FILL_GAP_2	;@0BC4B
	jne	EMIT_STRUC_MEMBER_RET	;@0BC4E
	mov	si, 1FBAh	;@0BC50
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
	mov	si, 1FE2h	;@0BC6D
	call	FOR_EACH_MEMBER	;@0BC70
	pop	bp	;@0BC73
	pop	es	;@0BC74
	jae	EMIT_STRUC_MEMBER_RET	;@0BC75
	call	STRUC_FILL_GAP_2	;@0BC77
	jne	EMIT_STRUC_MEMBER_RET	;@0BC7A
	mov	si, 1FBAh	;@0BC7C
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
@@3:	mov	si, 1FCEh	;@0BCBE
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
	mov	si, 1FCEh	;@0BD17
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
STRUC_HAS_DATA:	mov	si, 1FE2h	;@0BD3A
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
	mov	di, 51C7h	;@0CADE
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
	mov	bx, 0CC71h	;@0CC5A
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
	mov	di, 57D2h	;@0CDE5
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
	mov	di, 57D2h	;@0CF2D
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
MODEL_SYMBOLS:	mov	bx, 56E8h	;@0D014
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
	mov	dx, 0D341h	;@0D1F1
	jne	@@1	;@0D1F4
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 80h	;@0D1F6
	jne	@@1	;@0D1FB
	mov	dx, 0D32Eh	;@0D1FD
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
DIR_ELSEIF:	mov	bx, 0D8D1h	;@0DA6F
	jmp	short ELSEIF_COMMON	;@0DA72

; DIR_ELSEIFE: the ELSEIFE directive.
DIR_ELSEIFE:	mov	bx, 0D8DDh	;@0DA74
	jmp	short ELSEIF_COMMON	;@0DA77

; DIR_ELSEIF1: the ELSEIF1 directive.
DIR_ELSEIF1:	mov	bx, 0D8E9h	;@0DA79
	jmp	short ELSEIF_COMMON	;@0DA7C

; DIR_ELSEIF2: the ELSEIF2 directive.
DIR_ELSEIF2:	mov	bx, 0D8FAh	;@0DA7E
	jmp	short ELSEIF_COMMON	;@0DA81

; DIR_ELSEIFDEF: the ELSEIFDEF directive.
DIR_ELSEIFDEF:	mov	bx, 0D90Bh	;@0DA83
	jmp	short ELSEIF_COMMON	;@0DA86

; DIR_ELSEIFNDEF: the ELSEIFNDEF directive.
DIR_ELSEIFNDEF:	mov	bx, 0D94Ch	;@0DA88
	jmp	short ELSEIF_COMMON	;@0DA8B

; DIR_ELSEIFDIF: the ELSEIFDIF directive.
DIR_ELSEIFDIF:	mov	bx, 0D958h	;@0DA8D
	jmp	short ELSEIF_COMMON	;@0DA90

; DIR_ELSEIFIDN: the ELSEIFIDN directive.
DIR_ELSEIFIDN:	mov	bx, 0D964h	;@0DA92
	jmp	short ELSEIF_COMMON	;@0DA95

; DIR_ELSEIFDIFI: the ELSEIFDIFI directive.
DIR_ELSEIFDIFI:	mov	bx, 0D970h	;@0DA97
	jmp	short ELSEIF_COMMON	;@0DA9A

; DIR_ELSEIFIDNI: the ELSEIFIDNI directive.
DIR_ELSEIFIDNI:	mov	bx, 0D97Ch	;@0DA9C
	jmp	short ELSEIF_COMMON	;@0DA9F

; DIR_ELSEIFB: the ELSEIFB directive.
DIR_ELSEIFB:	mov	bx, 0D988h	;@0DAA1
	jmp	short ELSEIF_COMMON	;@0DAA4

; DIR_ELSEIFNB: the ELSEIFNB directive.
DIR_ELSEIFNB:	mov	bx, 0D994h	;@0DAA6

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
	mov	di, 57E6h	;@0DBB5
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
	mov	bx, 0DD21h	;@0DCC9
	test	byte ptr ds:[PARSED_LANGUAGE], 20h	;@0DCCC
	jne	@@5	;@0DCD1
	mov	bx, 0DD27h	;@0DCD3
@@5:	call	bx	;@0DCD6
	push	ss	;@0DCD8
	pop	es	;@0DCD9
	push	si	;@0DCDA
	mov	di, 52DEh	;@0DCDB
	mov	si, CALL_TEXT	;@0DCDE
	call	COPY_STRING_2	;@0DCE1
	mov	si, word ptr ds:[ITEM_NAME_SYMBOL]	;@0DCE4
	mov	bx, word ptr ds:[ITEM_NAME_TOKEN]	;@0DCE8
	call	CALL_ARG_TEXT	;@0DCEC
	mov	al, 0Dh	;@0DCEF
	stosb	;@0DCF1
	mov	bx, 52DEh	;@0DCF2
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
	mov	bx, 0DD55h	;@0DD21
	jmp	PARSE_LIST	;@0DD24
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
	mov	di, 52DEh	;@0DD58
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
	mov	bx, 52DEh	;@0DD96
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
	mov	bx, 0DE69h	;@0DDEF
	call	PARSE_LIST	;@0DDF2
	pop	si	;@0DDF5
	push	word ptr ds:[FRAME_OFFSET]	;@0DDF6
	push	word ptr ds:[FRAME_OFFSET+2]	;@0DDFA
	mov	bx, 0DE83h	;@0DDFE
	call	PARSE_LIST	;@0DE01
	pop	word ptr ds:[FRAME_OFFSET+2]	;@0DE04
	pop	word ptr ds:[FRAME_OFFSET]	;@0DE08
	jmp	short @@4	;@0DE0C
@@2:	jmp	SKIP_REST_OF_LINE	;@0DE0E
@@3:	mov	bx, 0DE92h	;@0DE11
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
	db	0E9h, 7Dh, 0	; jmp near ptr ARG_LIST_1: a forward jump TASM would make short (EBh, nop)	;@0DEB6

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
	mov	bx, 0DFABh	;@0DF17
	call	PARSE_LIST	;@0DF1A
	pop	si	;@0DF1D
	push	word ptr ds:[FRAME_OFFSET]	;@0DF1E
	push	word ptr ds:[FRAME_OFFSET+2]	;@0DF22
	mov	bx, 0DFC2h	;@0DF26
	call	PARSE_LIST	;@0DF29
	pop	word ptr ds:[FRAME_OFFSET+2]	;@0DF2C
	pop	word ptr ds:[FRAME_OFFSET]	;@0DF30
	jmp	short ARG_TOTALS	;@0DF34
; DIR_ARG_SKIP: DIR_ARG's exit when DIRECTIVE_START declines the line: on to SKIP_REST_OF_LINE.
DIR_ARG_SKIP:	jmp	SKIP_REST_OF_LINE	;@0DF36

; ARG_ITEMS: ARG's list, each item through ARG_ITEM.
ARG_ITEMS:	mov	bx, 0DFDCh	;@0DF39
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
	mov	bx, 0DFDCh	;@0DF99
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
@@2:	mov	bx, 0E02Ah	;@0E01E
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
	mov	bx, 0E073h	;@0E067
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
	mov	bx, 0E0DFh	;@0E0D3
	call	PARSE_LIST	;@0E0D6
	jmp	END_OF_STATEMENT	;@0E0D9
@@1:	jmp	SKIP_REST_OF_LINE	;@0E0DC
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
	mov	bx, 0E162h	;@0E156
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
	mov	bx, 0E23Ch	;@0E230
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
	mov	bx, 0E262h	;@0E256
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
	mov	bx, 0E285h	;@0E279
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
	mov	bx, 0E849h	;@0E82B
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
	mov	di, 57ACh	;@0ED95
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
	mov	bx, 0EFCCh	;@0EFAF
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
	mov	di, 57F2h	;@0F15C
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
PARSE_PROLOG_TYPE_TOKEN:	mov	di, 2924h	;@0F1E2

; PARSE_PROLOG_TYPE, PARSE_LANGUAGE, PARSE_LANG_MODIFIERS: an optional prolog type (NORMAL, WINDOWS,
; ODDNEAR, ODDFAR: [5704h] PARSED_PROLOG_TYPE, default the model's) and an optional language (C,
; BASIC, FORTRAN, PASCAL, NOLANGUAGE, PROLOG: [5703h] PARSED_LANGUAGE, default the model's), each
; token read by the routine DI (NEXT_TOKEN for the _TOKEN entries, NEXT_TOKEN_RAW's second half at
; 1FABh for PARSE_LANG_MODIFIERS); zero flag when the keyword was there. PARSE_LANG_MODIFIERS then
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
	mov	di, 581Eh	;@0F1F4
	repne scasw	;@0F1F7
	jne	@@1	;@0F1F9
	neg	cx	;@0F1FB
	db	81h, 0C1h, 4, 0	; add cx, 4 (the word-immediate form, which TASM would shorten)	;@0F1FD
	dec	cx	;@0F201
	mov	byte ptr ds:[PARSED_PROLOG_TYPE], cl	;@0F202
	add	si, 2	;@0F206
	xor	al, al	;@0F209
@@1:	ret	;@0F20B
PARSE_LANGUAGE_TOKEN:	mov	di, 2924h	;@0F20C
PARSE_LANGUAGE:	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]	;@0F20F
	and	al, 70h	;@0F212
	mov	byte ptr ds:[PARSED_LANGUAGE], al	;@0F214
	call	di	;@0F217
	jne	@@1	;@0F219
	push	ds	;@0F21B
	pop	es	;@0F21C
	mov	cx, 6	;@0F21D
	mov	di, 5812h	;@0F220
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
	mov	di, 1FABh	;@0F244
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
	mov	di, 5826h	;@0F626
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
	mov	si, 0FB84h	;@0F778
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
	mov	si, 0F90Ah	;@0F7BE
	mov	di, 0F910h	;@0F7C1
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
	mov	si, 0FB75h	;@0F82E
	mov	di, 0FB8Fh	;@0F831
	jmp	short @@14	;@0F834
@@13:	mov	si, 0FB78h	;@0F836
	mov	di, 0F910h	;@0F839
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
	mov	si, 0FB75h	;@0F8D0
	mov	di, 0FB8Fh	;@0F8D3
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
; STATEMENT_IDEAL at 0FD17h in Ideal mode, else STATEMENT_MASM at 0FBC3h); for MASM mode also the
; dispatch limits: QUIRKS (MODE_FLAGS 2000h clear) gives MASM_KEYWORD_LIMIT 60h and
; NAMED_HANDLER_BASE 16h (else 64h, 17h), and MASM51 (4000h clear) the named-statement keyword table
; 5826h with 4 more entries (else 582Eh) in NAMED_KEYWORD_TABLE and NAMED_KEYWORD_COUNT.
SELECT_DISPATCHER:	mov	ax, word ptr ds:[MODE_FLAGS]	;@0F969
	test	ax, 1000h	;@0F96C
	jne	@@4	;@0F96F
	mov	word ptr ds:[STATEMENT_DISPATCHER], 0FBC3h	;@0F971
	test	ax, 2000h	;@0F977
	jne	@@2	;@0F97A
	mov	word ptr ds:[MASM_KEYWORD_LIMIT], 60h	;@0F97C
	mov	word ptr ds:[NAMED_HANDLER_BASE], 16h	;@0F982
	test	ax, 4000h	;@0F988
	je	@@1	;@0F98B
	mov	word ptr ds:[NAMED_KEYWORD_TABLE], 582Eh	;@0F98D
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 13h	;@0F993
	ret	;@0F999
@@1:	mov	word ptr ds:[NAMED_KEYWORD_TABLE], 5826h	;@0F99A
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 17h	;@0F9A0
	ret	;@0F9A6
@@2:	mov	word ptr ds:[MASM_KEYWORD_LIMIT], 64h	;@0F9A7
	mov	word ptr ds:[NAMED_HANDLER_BASE], 17h	;@0F9AD
	test	ax, 4000h	;@0F9B3
	je	@@3	;@0F9B6
	mov	word ptr ds:[NAMED_KEYWORD_TABLE], 582Eh	;@0F9B8
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 14h	;@0F9BE
	ret	;@0F9C4
@@3:	mov	word ptr ds:[NAMED_KEYWORD_TABLE], 5826h	;@0F9C5
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 18h	;@0F9CB
	ret	;@0F9D1
@@4:	mov	word ptr ds:[STATEMENT_DISPATCHER], 0FD17h	;@0F9D2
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
	call	@@3	;@0FB75

; ASSEMBLE_STATEMENT: assemble the tokenized line through the dispatcher.
ASSEMBLE_STATEMENT:	xor	ax, ax	;@0FB78
	mov	byte ptr ds:[LINE_STATUS_FLAGS], al	;@0FB7A
	mov	si, ax	;@0FB7D
	jmp	word ptr ds:[STATEMENT_DISPATCHER]	;@0FB7F
	even	;@0FB83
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
	mov	di, 5826h	;@0FD81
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

SEG2	segment para public 'CODE'
	assume	cs:SEG2

; FAR_REPORT_ERRORS: a far entry reporting the recorded errors (to the screen).
FAR_REPORT_ERRORS:	mov	si, 0Dh	;@0FF80
	mov	word ptr ds:[FATAL_EXIT_SP], sp	;@0FF83
	push	cs	;@0FF87
	call	REPORT_ERRORS	;@0FF88
	clc	;@0FF8B
	retf	;@0FF8C
	call	far ptr PRINT_MESSAGE_LINE	;@0FF8D
	ret	;@0FF92
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)	;@0FF93
; HEAP_INIT: the heap started: HEAP_SEGMENTS and SMALL_HEAP_SEGMENTS cleared; a 0FFFh-paragraph
; block as HEAP_SEGMENTS entry 1 (one free block, handle 1000h) and a 64K block as small entry 0
; (one free block at offset 4, small handle 1).
HEAP_INIT:	push	ds	;@0FF94
	pop	es	;@0FF95
	xor	ax, ax	;@0FF96
	mov	di, HEAP_SEGMENTS	;@0FF98
	mov	cx, 10h	;@0FF9B
	rep stosw	;@0FF9E
	mov	di, SMALL_HEAP_SEGMENTS	;@0FFA0
	mov	cx, 4	;@0FFA3
	rep stosw	;@0FFA6
	mov	ax, 0FFFh	;@0FFA8
	push	cs	;@0FFAB
	call	DOS_ALLOC_SEGMENT	;@0FFAC
	mov	word ptr ds:[HEAP_SEGMENTS], 0	;@0FFAF
	mov	word ptr ds:[HEAP_SEGMENTS+2], ax	;@0FFB5
	mov	word ptr ds:[HEAP_SEGMENT_COUNT], 2	;@0FFB8
	mov	word ptr ds:[HEAP_FREE_CHAIN], 1000h	;@0FFBE
	mov	es, ax	;@0FFC4
	mov	word ptr es:[0], 0	;@0FFC6
	mov	word ptr es:[2], 0FFFh	;@0FFCD
	mov	ax, 1000h	;@0FFD4
	push	cs	;@0FFD7
	call	DOS_ALLOC_SEGMENT	;@0FFD8
	mov	word ptr ds:[SMALL_HEAP_SEGMENTS], ax	;@0FFDB
	mov	es, ax	;@0FFDE
	mov	ax, 1	;@0FFE0
	mov	word ptr ds:[SMALL_HEAP_SEGMENT_COUNT], ax	;@0FFE3
	mov	word ptr ds:[SMALL_HEAP_FREE_CHAIN], ax	;@0FFE6
	mov	word ptr es:[4], 0	;@0FFE9
	mov	word ptr es:[6], 3FFFh	;@0FFF0
	retf	;@0FFF7
; FREE_HEAP_SEGMENTS: give back the heap's blocks (HEAP_SEGMENTS 1 up) and the small block heap's,
; each through DOS_FREE_SEGMENT.
FREE_HEAP_SEGMENTS:	mov	si, HEAP_SEGMENTS+2	;@0FFF8
	mov	cx, word ptr ds:[HEAP_SEGMENT_COUNT]	;@0FFFB
	dec	cx	;@0FFFF
	call	@@1	;@10000
	mov	si, SMALL_HEAP_SEGMENTS	;@10003
	mov	cx, word ptr ds:[SMALL_HEAP_SEGMENT_COUNT]	;@10006
	call	@@1	;@1000A
; FAR_NULL_RETF: FREE_HEAP_SEGMENTS's far return. Nothing refers to the name here: TASM's main calls
; a lone RETF of this name where TASMX's calls FREE_HEAP_SEGMENTS (formerly
; FAR_RESET_OPERANDS_RETF).
FAR_NULL_RETF	label	near
	retf	;@1000D
@@1:	lodsw	;@1000E
	push	cs	;@1000F
	call	DOS_FREE_SEGMENT	;@10010
	cld	;@10013
	loop	@@1	;@10014
	ret	;@10016
; HEAP_FREE_SPACE: AX = the heap's free paragraphs: 1000h for each HEAP_SEGMENTS entry not yet
; allocated, plus the sizes of the free blocks on [HEAP_FREE_CHAIN].
HEAP_FREE_SPACE:	mov	cx, 10h	;@10017
	sub	cx, word ptr ds:[HEAP_SEGMENT_COUNT]	;@1001A
	shl	cx, 0Ch	;@1001E
	mov	ax, word ptr ds:[HEAP_FREE_CHAIN]	;@10021
@@1:	and	ax, ax	;@10024
	je	@@2	;@10026
	push	cs	;@10028
	call	HANDLE_ADDRESS	;@10029
	add	cx, word ptr es:[bp+2]	;@1002C
	mov	ax, word ptr es:[bp]	;@10030
	jmp	@@1	;@10034
@@2:	mov	ax, cx	;@10036
	retf	;@10038
; DOS_ALLOC_SEGMENT: AX = a selector to AX paragraphs of new memory (INT 21h function 48h); when
; there is none, the fatal error 1 ("Out of memory") back at [FATAL_EXIT_SP].
DOS_ALLOC_SEGMENT:	push	bx	;@10039
@@1:	push	ax	;@1003A
	mov	bx, ax	;@1003B
	mov	ax, 4800h	;@1003D
	int	21h	;@10040
	cld	;@10042
	jb	@@2	;@10043
	pop	bx	;@10045
	pop	bx	;@10046
	retf	;@10047
@@2:	push	cx	;@10048
	push	dx	;@10049
	push	es	;@1004A
	push	si	;@1004B
	push	di	;@1004C
	call	far ptr RETURN_CARRY_FAR	;@1004D
	pop	di	;@10052
	pop	si	;@10053
	pop	es	;@10054
	pop	dx	;@10055
	pop	cx	;@10056
	pop	ax	;@10057
	jae	@@1	;@10058
	mov	byte ptr ds:[FATAL_ERROR_CODE], 1	;@1005A
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@1005F
	retf	;@10063
; DOS_FREE_SEGMENT: give back the memory at the selector AX (INT 21h function 49h); ES = AX.
DOS_FREE_SEGMENT:	mov	es, ax	;@10064
	mov	ax, 4900h	;@10066
	int	21h	;@10069
	retf	;@1006B
; DOS_RESIZE_SEGMENT: the memory at the selector AX resized to CX paragraphs (INT 21h function 4Ah);
; ES = AX, carry when it fails.
DOS_RESIZE_SEGMENT:	push	bx	;@1006C
	push	ax	;@1006D
	mov	es, ax	;@1006E
	mov	bx, cx	;@10070
	mov	ah, 4Ah	;@10072
	int	21h	;@10074
	pop	ax	;@10076
	pop	bx	;@10077
	retf	;@10078
; DOS_LARGEST_BLOCK: AX = the largest memory DOS can allocate, in paragraphs (INT 21h function 48h
; for 0FFFFh paragraphs).
DOS_LARGEST_BLOCK:	mov	ax, 4800h	;@10079
	mov	bx, 0FFFFh	;@1007C
	int	21h	;@1007F
	cld	;@10081
	mov	ax, bx	;@10082
	retf	;@10084
; LARGEST_FREE_BLOCK: AX = the largest heap block ALLOC_BLOCK can give, in paragraphs: 1000h while a
; HEAP_SEGMENTS entry is unused, else the largest free block's size.
LARGEST_FREE_BLOCK:	cmp	word ptr ds:[HEAP_SEGMENT_COUNT], 10h	;@10085
	jne	@@4	;@1008A
	xor	cx, cx	;@1008C
	mov	ax, word ptr ds:[HEAP_FREE_CHAIN]	;@1008E
@@1:	and	ax, ax	;@10091
	je	@@3	;@10093
	push	cs	;@10095
	call	HANDLE_ADDRESS	;@10096
	mov	ax, word ptr es:[bp+2]	;@10099
	cmp	cx, ax	;@1009D
	jae	@@2	;@1009F
	mov	cx, ax	;@100A1
@@2:	mov	ax, word ptr es:[bp]	;@100A3
	jmp	@@1	;@100A7
@@3:	mov	ax, cx	;@100A9
	retf	;@100AB
@@4:	mov	ax, 1000h	;@100AC
	retf	;@100AF
; ALLOC_BLOCK: a heap block, first fit on AX paragraphs (the least wanted): from the first block on
; [HEAP_FREE_CHAIN] of at least AX paragraphs it takes CX paragraphs (the size wanted) from its top,
; or only AX when that block is smaller than CX (the whole block when it is exactly AX or CX). It
; returns AX = the block's handle and CX = the paragraphs given. When none fits, a new
; 0FFFh-paragraph block is added (HEAP_SEGMENTS entries 1 to 15: 15 at most, HEAP_INIT's included)
; and the search repeated, then RECLAIM_MEMORY, then fatal error 1 (out of memory) back at
; [FATAL_EXIT_SP].
ALLOC_BLOCK:	push	bx	;@100B0
	push	dx	;@100B1
	push	si	;@100B2
	push	bp	;@100B3
	push	es	;@100B4
	push	ds	;@100B5
@@1:	mov	bx, HEAP_FREE_CHAIN	;@100B6
@@2:	mov	dx, word ptr [bx]	;@100B9
	and	dx, dx	;@100BB
	je	@@3	;@100BD
	mov	si, dx	;@100BF
	rol	si, 4	;@100C1
	mov	bp, si	;@100C4
	and	bp, -10h	;@100C6
	and	si, 0Fh	;@100C9
	shl	si, 1	;@100CC
	mov	si, word ptr ss:[si+HEAP_SEGMENTS]	;@100CE
	mov	es, si	;@100D3
	cmp	word ptr es:[bp+2], ax	;@100D5
	je	@@5	;@100D9
	jae	@@7	;@100DB
	mov	ds, si	;@100DD
	mov	bx, bp	;@100DF
	jmp	@@2	;@100E1
@@3:	mov	si, word ptr ss:[HEAP_SEGMENT_COUNT]	;@100E3
	cmp	si, 10h	;@100E8
	je	@@4	;@100EB
	mov	dx, ds	;@100ED
	pop	ds	;@100EF
	push	ax	;@100F0
	mov	ax, 0FFFh	;@100F1
	push	cs	;@100F4
	call	DOS_ALLOC_SEGMENT	;@100F5
	push	es	;@100F8
	mov	es, ax	;@100F9
	mov	word ptr es:[0], 0	;@100FB
	mov	word ptr es:[2], 0FFFh	;@10102
	mov	es, dx	;@10109
	mov	word ptr es:[bx], si	;@1010B
	ror	word ptr es:[bx], 4	;@1010E
	pop	es	;@10112
	shl	si, 1	;@10113
	mov	word ptr [si+HEAP_SEGMENTS], ax	;@10115
	inc	word ptr ds:[HEAP_SEGMENT_COUNT]	;@10119
	pop	ax	;@1011D
	push	ds	;@1011E
	jmp	@@1	;@1011F
@@4:	pop	ds	;@10121
	push	ds	;@10122
	call	far ptr RECLAIM_MEMORY	;@10123
	jae	@@1	;@10128
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@1012A
	mov	byte ptr ds:[FATAL_ERROR_CODE], 1	;@1012E
	stc	;@10133
	retf	;@10134
@@5:	mov	cx, ax	;@10135
@@6:	mov	ax, word ptr es:[bp]	;@10137
	mov	word ptr [bx], ax	;@1013B
	mov	ax, dx	;@1013D
	jmp	short @@9	;@1013F
@@7:	cmp	word ptr es:[bp+2], cx	;@10141
	je	@@6	;@10145
	jae	@@8	;@10147
	mov	cx, ax	;@10149
@@8:	sub	word ptr es:[bp+2], cx	;@1014B
	mov	ax, dx	;@1014F
	add	ax, word ptr es:[bp+2]	;@10151
@@9:	pop	ds	;@10155
	pop	es	;@10156
	pop	bp	;@10157
	pop	si	;@10158
	pop	dx	;@10159
	pop	bx	;@1015A
	retf	;@1015B
; FREE_BLOCK: the heap block of handle AX, DX paragraphs, put back on [HEAP_FREE_CHAIN] in handle
; order, joined to the free blocks either side of it in the same selector's block.
FREE_BLOCK:	pusha	;@1015C
	push	es	;@1015D
	push	ds	;@1015E
	add	dx, ax	;@1015F
	mov	bx, HEAP_FREE_CHAIN	;@10161
@@1:	mov	cx, word ptr [bx]	;@10164
@@2:	mov	di, cx	;@10166
	jcxz	@@5	;@10168
	mov	si, cx	;@1016A
	rol	si, 4	;@1016C
	mov	bp, si	;@1016F
	and	bp, -10h	;@10171
	and	si, 0Fh	;@10174
	shl	si, 1	;@10177
	mov	si, word ptr ss:[si+HEAP_SEGMENTS]	;@10179
	mov	es, si	;@1017E
	cmp	dx, cx	;@10180
	jb	@@5	;@10182
	je	@@4	;@10184
	add	cx, word ptr es:[bp+2]	;@10186
	cmp	cx, ax	;@1018A
	je	@@3	;@1018C
	mov	cx, es	;@1018E
	mov	ds, cx	;@10190
	mov	bx, bp	;@10192
	jmp	@@1	;@10194
@@3:	xor	ch, ah	;@10196
	and	ch, 0F0h	;@10198
	jne	@@5	;@1019B
	mov	ax, di	;@1019D
	mov	cx, word ptr es:[bp]	;@1019F
	mov	word ptr [bx], cx	;@101A3
	jmp	@@2	;@101A5
@@4:	xor	ch, dh	;@101A7
	and	ch, 0F0h	;@101A9
	jne	@@5	;@101AC
	add	dx, word ptr es:[bp+2]	;@101AE
	mov	cx, word ptr es:[bp]	;@101B2
	mov	word ptr [bx], cx	;@101B6
	jmp	@@2	;@101B8
@@5:	mov	word ptr [bx], ax	;@101BA
	sub	dx, ax	;@101BC
	mov	si, ax	;@101BE
	rol	si, 4	;@101C0
	mov	bp, si	;@101C3
	and	bp, -10h	;@101C5
	and	si, 0Fh	;@101C8
	shl	si, 1	;@101CB
	mov	si, word ptr ss:[si+HEAP_SEGMENTS]	;@101CD
	mov	es, si	;@101D2
	mov	word ptr es:[bp+2], dx	;@101D4
	mov	word ptr es:[bp], di	;@101D8
	pop	ds	;@101DC
	pop	es	;@101DD
	popa	;@101DE
	retf	;@101DF
; HANDLE_ADDRESS: ES:BP = the address of the handle AX: the handle rotated left 4, its low 4 bits
; pick the selector from HEAP_SEGMENTS, the rest is the offset (the handle's low 12 bits times 16).
HANDLE_ADDRESS:	push	bx	;@101E0
	mov	bx, ax	;@101E1
	rol	bx, 4	;@101E3
	mov	bp, bx	;@101E6
	and	bp, -10h	;@101E8
	and	bx, 0Fh	;@101EB
	shl	bx, 1	;@101EE
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]	;@101F0
	pop	bx	;@101F5
	retf	;@101F6
; ADDRESS_HANDLE: AX = the handle of the address ES:BP (BP a paragraph boundary): ES's place in
; HEAP_SEGMENTS in the top 4 bits, BP / 16 in the low 12.
ADDRESS_HANDLE:	push	bx	;@101F7
	push	cx	;@101F8
	xor	cx, cx	;@101F9
	mov	bx, HEAP_SEGMENTS	;@101FB
	mov	ax, es	;@101FE
@@1:	cmp	ax, word ptr ss:[bx]	;@10200
	je	@@2	;@10203
	add	bx, 2	;@10205
	inc	cx	;@10208
	jmp	@@1	;@10209
@@2:	mov	ax, cx	;@1020B
	or	ax, bp	;@1020D
	ror	ax, 4	;@1020F
	pop	cx	;@10212
	pop	bx	;@10213
	retf	;@10214
; ALLOC_HANDLE: AX = the small handle of a new small heap block of AX bytes (rounded to 4 byte
; units), ES:DI its address: the first free block big enough, cut from its top; a new 64K block
; allocated when none is (at most 4); else the fatal error 2.
ALLOC_HANDLE:	push	bx	;@10215
	push	cx	;@10216
	push	dx	;@10217
	push	si	;@10218
	push	ds	;@10219
	add	ax, 3	;@1021A
	shr	ax, 2	;@1021D
@@1:	mov	bx, SMALL_HEAP_FREE_CHAIN	;@10220
@@2:	mov	dx, word ptr [bx]	;@10223
	and	dx, dx	;@10225
	je	@@3	;@10227
	mov	si, dx	;@10229
	rol	si, 2	;@1022B
	mov	di, si	;@1022E
	and	di, -4	;@10230
	and	si, 3	;@10233
	shl	si, 1	;@10236
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]	;@10238
	mov	es, si	;@1023D
	cmp	word ptr es:[di+2], ax	;@1023F
	je	@@5	;@10243
	jae	@@6	;@10245
	mov	ds, si	;@10247
	mov	bx, di	;@10249
	jmp	@@2	;@1024B
@@3:	mov	si, word ptr ss:[SMALL_HEAP_SEGMENT_COUNT]	;@1024D
	cmp	si, 4	;@10252
	je	@@4	;@10255
	mov	dx, ds	;@10257
	pop	ds	;@10259
	push	ax	;@1025A
	mov	ax, 1000h	;@1025B
	push	cs	;@1025E
	call	DOS_ALLOC_SEGMENT	;@1025F
	push	es	;@10262
	mov	es, ax	;@10263
	mov	word ptr es:[0], 0	;@10265
	mov	word ptr es:[2], 3FFFh	;@1026C
	mov	es, dx	;@10273
	mov	word ptr es:[bx], si	;@10275
	ror	word ptr es:[bx], 2	;@10278
	pop	es	;@1027C
	shl	si, 1	;@1027D
	mov	word ptr [si+SMALL_HEAP_SEGMENTS], ax	;@1027F
	inc	word ptr ds:[SMALL_HEAP_SEGMENT_COUNT]	;@10283
	pop	ax	;@10287
	push	ds	;@10288
	jmp	@@1	;@10289
@@4:	push	ss	;@1028B
	pop	ds	;@1028C
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@1028D
	mov	byte ptr ds:[FATAL_ERROR_CODE], 2	;@10291
	stc	;@10296
	retf	;@10297
@@5:	mov	cx, ax	;@10298
	mov	ax, word ptr es:[di]	;@1029A
	mov	word ptr [bx], ax	;@1029D
	mov	ax, dx	;@1029F
	jmp	short @@7	;@102A1
@@6:	sub	word ptr es:[di+2], ax	;@102A3
	mov	ax, dx	;@102A7
	add	ax, word ptr es:[di+2]	;@102A9
	mov	si, ax	;@102AD
	rol	si, 2	;@102AF
	mov	di, si	;@102B2
	and	di, -4	;@102B4
	and	si, 3	;@102B7
	shl	si, 1	;@102BA
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]	;@102BC
	mov	es, si	;@102C1
@@7:	pop	ds	;@102C3
	pop	si	;@102C4
	pop	dx	;@102C5
	pop	cx	;@102C6
	pop	bx	;@102C7
	retf	;@102C8
; FREE_HANDLE: the small heap block of small handle AX, DX bytes, put back on
; [SMALL_HEAP_FREE_CHAIN] in handle order, joined to the free blocks either side of it in the same
; 64K block.
FREE_HANDLE:	push	ax	;@102C9
	push	bx	;@102CA
	push	cx	;@102CB
	push	dx	;@102CC
	push	si	;@102CD
	push	di	;@102CE
	push	bp	;@102CF
	push	es	;@102D0
	push	ds	;@102D1
	add	dx, 3	;@102D2
	shr	dx, 2	;@102D5
	add	dx, ax	;@102D8
	mov	bx, SMALL_HEAP_FREE_CHAIN	;@102DA
@@1:	mov	cx, word ptr [bx]	;@102DD
@@2:	mov	di, cx	;@102DF
	jcxz	@@5	;@102E1
	mov	si, cx	;@102E3
	rol	si, 2	;@102E5
	mov	bp, si	;@102E8
	and	bp, -4	;@102EA
	and	si, 3	;@102ED
	shl	si, 1	;@102F0
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]	;@102F2
	mov	es, si	;@102F7
	cmp	dx, cx	;@102F9
	jb	@@5	;@102FB
	je	@@4	;@102FD
	add	cx, word ptr es:[bp+2]	;@102FF
	cmp	cx, ax	;@10303
	je	@@3	;@10305
	mov	cx, es	;@10307
	mov	ds, cx	;@10309
	mov	bx, bp	;@1030B
	jmp	@@1	;@1030D
@@3:	xor	ch, ah	;@1030F
	and	ch, 0C0h	;@10311
	jne	@@5	;@10314
	mov	ax, di	;@10316
	mov	cx, word ptr es:[bp]	;@10318
	mov	word ptr [bx], cx	;@1031C
	jmp	@@2	;@1031E
@@4:	xor	ch, dh	;@10320
	and	ch, 0C0h	;@10322
	jne	@@5	;@10325
	add	dx, word ptr es:[bp+2]	;@10327
	mov	cx, word ptr es:[bp]	;@1032B
	mov	word ptr [bx], cx	;@1032F
	jmp	@@2	;@10331
@@5:	mov	word ptr [bx], ax	;@10333
	sub	dx, ax	;@10335
	mov	si, ax	;@10337
	rol	si, 2	;@10339
	mov	bp, si	;@1033C
	and	bp, -4	;@1033E
	and	si, 3	;@10341
	shl	si, 1	;@10344
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]	;@10346
	mov	es, si	;@1034B
	mov	word ptr es:[bp+2], dx	;@1034D
	mov	word ptr es:[bp], di	;@10351
	pop	ds	;@10355
	pop	es	;@10356
	pop	bp	;@10357
	pop	di	;@10358
	pop	si	;@10359
	pop	dx	;@1035A
	pop	cx	;@1035B
	pop	bx	;@1035C
	pop	ax	;@1035D
	retf	;@1035E
; SMALL_HANDLE_ADDRESS: ES:DI = the address of the small handle AX: the handle rotated left 2, its
; low 2 bits pick the selector from SMALL_HEAP_SEGMENTS, the rest is the offset (the low 14 bits
; times 4).
SMALL_HANDLE_ADDRESS:	push	bx	;@1035F
	mov	bx, ax	;@10360
	rol	bx, 2	;@10362
	mov	di, bx	;@10365
	and	di, -4	;@10367
	and	bx, 3	;@1036A
	shl	bx, 1	;@1036D
	mov	es, word ptr [bx+SMALL_HEAP_SEGMENTS]	;@1036F
	pop	bx	;@10373
	retf	;@10374
; SMALL_ADDRESS_HANDLE: AX = the small handle of the address ES:DI (DI a multiple of 4): ES's place
; in SMALL_HEAP_SEGMENTS in the top 2 bits, DI / 4 in the low 14.
SMALL_ADDRESS_HANDLE:	push	bx	;@10375
	push	cx	;@10376
	xor	cx, cx	;@10377
	mov	bx, SMALL_HEAP_SEGMENTS	;@10379
	mov	ax, es	;@1037C
@@1:	cmp	ax, word ptr [bx]	;@1037E
	je	@@2	;@10380
	add	bx, 2	;@10382
	inc	cx	;@10385
	jmp	@@1	;@10386
@@2:	mov	ax, cx	;@10388
	or	ax, di	;@1038A
	ror	ax, 2	;@1038C
	pop	cx	;@1038F
	pop	bx	;@10390
	retf	;@10391
	retf	;@10392
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)	;@10393

; XREF_POOL_FORGET, XREF_POOL_FREE: the cross-reference entry pool forgotten (before a pass), or its
; unused part freed.
XREF_POOL_FORGET:	mov	word ptr ds:[XREF_POOL_LEFT], 0	;@10394
	retf	;@1039A
XREF_POOL_FREE:	mov	dx, word ptr ds:[XREF_POOL_LEFT]	;@1039B
	and	dx, dx	;@1039F
	je	@@1	;@103A1
	mov	word ptr ds:[XREF_POOL_LEFT], 0	;@103A3
	mov	ax, word ptr ds:[XREF_POOL_NEXT]	;@103A9
	push	cs	;@103AC
	call	FREE_BLOCK	;@103AD
	clc	;@103B0
	retf	;@103B1
@@1:	stc	;@103B2
	retf	;@103B3

; LIST_INIT: start the listing: its state cleared, the page 62 lines by 132 columns, tabs of 8. It
; allocates the output buffer (LIST_BUFFER), creates the listing file DX (fatal 7 when it cannot),
; and sets the offset and source column widths (wider offsets after P386). It sets up the page
; heading and source line fields, putting the banner BX with the date and time on the first
; heading line and the source file name DI on the second.
LIST_INIT:	mov	word ptr ds:[LIST_SOURCE_NAME_PTR], di	;@103B4
	mov	word ptr ds:[LIST_BANNER_PTR], bx	;@103B8
	xor	ax, ax	;@103BC
	mov	cx, 3Bh	;@103BE
	push	ds	;@103C1
	pop	es	;@103C2
	mov	di, LIST_OUT_POS	;@103C3
	rep stosb	;@103C6
	mov	word ptr ds:[LIST_PAGE_LENGTH], 3Eh	;@103C8
	mov	word ptr ds:[LIST_PAGE_WIDTH], 84h	;@103CE
	mov	byte ptr ds:[LIST_AT_PAGE_TOP], 1	;@103D4
	mov	word ptr ds:[LIST_TAB_SIZE], 8	;@103D9
	call	LIST_BUFFER	;@103DF
	push	cs	;@103E2
	call	DOS_CREATE	;@103E3
	jae	@@1	;@103E6
	jmp	FATAL_LIST_WRITE	;@103E8
@@1:	mov	word ptr ds:[LIST_FILE_HANDLE], bx	;@103EB
	mov	word ptr ds:[LIST_OUT_POS], 0	;@103EF
	mov	byte ptr ds:[LIST_OFFSET_FIELD_WIDTH], 4	;@103F5
	mov	byte ptr ds:[LIST_SOURCE_FIELD_WIDTH], 60h	;@103FA
	cmp	byte ptr ds:[USED_386], 0	;@103FF
	je	@@2	;@10404
	add	byte ptr ds:[LIST_OFFSET_FIELD_WIDTH], 4	;@10406
	sub	byte ptr ds:[LIST_SOURCE_FIELD_WIDTH], 4	;@1040B
@@2:	mov	si, LAYOUT_PAGE_HEADINGS	;@10410
	call	SET_BUFFER_WIDTHS	;@10413
	mov	si, LAYOUT_SOURCE_LINE	;@10416
	call	SET_BUFFER_WIDTHS	;@10419
	mov	ax, word ptr ds:[BANNER_FIELD_BUFFER]	;@1041C
	push	cs	;@1041F
	call	HANDLE_ADDRESS	;@10420
	mov	di, bp	;@10423
	add	di, 6	;@10425
	mov	si, word ptr ds:[LIST_BANNER_PTR]	;@10428
	call	COPY_STRING	;@1042C
	mov	al, 20h	;@1042F
	mov	cx, 8	;@10431
	rep stosb	;@10434
	call	LIST_GET_DATE	;@10436
	mov	al, 20h	;@10439
	stosb	;@1043B
	call	PUT_TIME	;@1043C
	sub	di, bp	;@1043F
	sub	di, 6	;@10441
	mov	word ptr es:[bp+2], di	;@10444
	mov	ax, word ptr ds:[SOURCE_FIELD_BUFFER]	;@10448
	push	cs	;@1044B
	call	HANDLE_ADDRESS	;@1044C
	mov	di, bp	;@1044F
	add	di, 6	;@10451
	mov	si, word ptr ds:[LIST_SOURCE_NAME_PTR]	;@10454
	call	COPY_STRING	;@10458
	sub	di, bp	;@1045B
	sub	di, 6	;@1045D
	mov	word ptr es:[bp+2], di	;@10460
	retf	;@10464

; LIST_BUFFER: the listing's output buffer: as much memory as there is, between 40h and 800h
; paragraphs.
LIST_BUFFER:	push	cs	;@10465
	call	DOS_LARGEST_BLOCK	;@10466
	cmp	ax, 800h	;@10469
	jae	@@1	;@1046C
	cmp	ax, 40h	;@1046E
	jae	@@2	;@10471
	mov	ax, 40h	;@10473
	jmp	short @@2	;@10476
@@1:	mov	ax, 800h	;@10478
@@2:	mov	cx, ax	;@1047B
	push	cs	;@1047D
	call	DOS_ALLOC_SEGMENT	;@1047E
	mov	word ptr ds:[LIST_OUT_POS+2], ax	;@10481
	mov	es, ax	;@10484
	xor	ax, ax	;@10486
	xor	di, di	;@10488
	mov	word ptr ds:[LIST_BUFFER_PARAS], cx	;@1048A
	shl	cx, 1	;@1048E
	shl	cx, 1	;@10490
	shl	cx, 1	;@10492
	push	cx	;@10494
	shl	cx, 1	;@10495
	mov	word ptr ds:[LIST_BUFFER_BYTES], cx	;@10497
	pop	cx	;@1049B
	rep stosw	;@1049C
	ret	;@1049E

; SET_BUFFER_WIDTHS, FREE_TEXT_BUFFERS: the listing's fields from the layout table at SI (ended by
; 0FFFFh). SET_BUFFER_WIDTHS sets each field's gap, width and buffer size and gives it a new first
; text buffer block. FREE_TEXT_BUFFERS frees every block of each field's chain (FREE_BLOCK).
; (formerly CLEAR_BUFFERS).
SET_BUFFER_WIDTHS:	mov	bx, word ptr [si]	;@1049F
	cmp	bx, -1	;@104A1
	je	@@1	;@104A4
	xor	ah, ah	;@104A6
	mov	al, byte ptr [si+4]	;@104A8
	mov	word ptr [bx+6], ax	;@104AB
	mov	al, byte ptr [si+5]	;@104AE
	mov	word ptr [bx+4], ax	;@104B1
	mov	ax, word ptr [si+2]	;@104B4
	mov	word ptr [bx+8], ax	;@104B7
	push	si	;@104BA
	call	NEW_TEXT_BUFFER	;@104BB
	pop	si	;@104BE
	mov	word ptr [bx], ax	;@104BF
	mov	word ptr [bx+2], ax	;@104C1
	add	si, 6	;@104C4
	jmp	SET_BUFFER_WIDTHS	;@104C7
@@1:	ret	;@104C9
FREE_TEXT_BUFFERS:	mov	bx, word ptr [si]	;@104CA
	cmp	bx, -1	;@104CC
	je	@@3	;@104CF
	mov	cx, word ptr [bx]	;@104D1
@@1:	jcxz	@@2	;@104D3
	mov	ax, cx	;@104D5
	push	cs	;@104D7
	call	HANDLE_ADDRESS	;@104D8
	push	word ptr es:[bp]	;@104DB
	mov	dx, word ptr [bx+8]	;@104DF
	add	dx, 15h	;@104E2
	mov	cl, 4	;@104E5
	shr	dx, cl	;@104E7
	push	cs	;@104E9
	call	FREE_BLOCK	;@104EA
	pop	cx	;@104ED
	jmp	@@1	;@104EE
@@2:	add	si, 6	;@104F0
	jmp	FREE_TEXT_BUFFERS	;@104F3
@@3:	ret	;@104F5

; NEW_TEXT_BUFFER: a listing text buffer block for the buffer BX's width.
NEW_TEXT_BUFFER:	mov	ax, word ptr [bx+8]	;@104F6
	add	ax, 15h	;@104F9
	mov	cl, 4	;@104FC
	shr	ax, cl	;@104FE
	mov	cx, ax	;@10500
	push	cs	;@10502
	call	ALLOC_BLOCK	;@10503
	push	cs	;@10506
	call	HANDLE_ADDRESS	;@10507
	xor	cx, cx	;@1050A
	mov	word ptr es:[bp], cx	;@1050C
	mov	word ptr es:[bp+2], cx	;@10510
	mov	cx, bp	;@10514
	add	cx, 6	;@10516
	mov	word ptr es:[bp+4], cx	;@10519
	ret	;@1051D

; LIST_CLOSE: free the listing's buffer and close its file.
LIST_CLOSE:	mov	ax, word ptr ds:[LIST_OUT_POS+2]	;@1051E
	and	ax, ax	;@10521
	je	@@1	;@10523
	mov	dx, word ptr ds:[LIST_BUFFER_PARAS]	;@10525
	push	cs	;@10529
	call	DOS_FREE_SEGMENT	;@1052A
	mov	word ptr ds:[LIST_OUT_POS+2], 0	;@1052D
@@1:	mov	bx, word ptr ds:[LIST_FILE_HANDLE]	;@10533
	and	bx, bx	;@10537
	jne	@@2	;@10539
	retf	;@1053B
@@2:	push	cs	;@1053C
	call	DOS_CLOSE	;@1053D
	mov	word ptr ds:[LIST_FILE_HANDLE], 0	;@10540
	retf	;@10546

; LIST_TABLES: the tables at the end of the listing. With %SYMS (LISTING_FLAGS 80h) it writes the
; symbol table (LIST_SYMBOLS) under the page heading "Symbol Table", with %TRUNC off and, without
; cross-referencing, %CREFREF/%CREFUREF off. Then it writes the error summary
; (LIST_RECORDED_ERRORS) under "Error Summary". Then it frees the fields' buffers and closes the
; listing (LIST_CLOSE; fatal 7 on failure).
LIST_TABLES:	call	LIST_TOP_OF_PAGE	;@10547
	mov	si, LAYOUT_SOURCE_LINE	;@1054A
	call	FREE_TEXT_BUFFERS	;@1054D
	mov	bx, 395Ch	;@10550
	call	BUFFER_CLEAR	;@10553
	test	word ptr ds:[LISTING_FLAGS], 80h	;@10556
	je	@@2	;@1055C
	mov	si, LAYOUT_SYMBOL_TABLE	;@1055E
	call	SET_BUFFER_WIDTHS	;@10561
	call	LIST_TABLE_FIELDS	;@10564
	mov	si, 560h	;@10567
	call	@@4	;@1056A
	test	word ptr ds:[LISTING_FLAGS], 400h	;@1056D
	jne	@@1	;@10573
	and	word ptr ds:[LISTING_FLAGS], 0FCFFh	;@10575
@@1:	and	word ptr ds:[LISTING_FLAGS], -41h	;@1057B
	call	LIST_SYMBOLS	;@10580
	call	LIST_TOP_OF_PAGE	;@10583
	mov	si, LAYOUT_SYMBOL_TABLE	;@10586
	call	FREE_TEXT_BUFFERS	;@10589
@@2:	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]	;@1058C
	mov	byte ptr ds:[ERROR_SUMMARY_WIDTH], al	;@1058F
	mov	si, LAYOUT_ERROR_SUMMARY	;@10592
	call	SET_BUFFER_WIDTHS	;@10595
	mov	si, 56Dh	;@10598
	call	@@4	;@1059B
	call	LIST_RECORDED_ERRORS	;@1059E
	cmp	byte ptr ds:[TABLE_HEADING_PENDING], 0	;@105A1
	je	@@3	;@105A6
	call	LIST_TOP_OF_PAGE	;@105A8
@@3:	mov	si, LAYOUT_ERROR_SUMMARY	;@105AB
	call	FREE_TEXT_BUFFERS	;@105AE
	mov	si, LAYOUT_PAGE_HEADINGS	;@105B1
	call	FREE_TEXT_BUFFERS	;@105B4
	push	cs	;@105B7
	call	LIST_CLOSE	;@105B8
	jb	FATAL_LIST_WRITE	;@105BB
	retf	;@105BD
@@4:	mov	bx, 3948h	;@105BE
	call	BUFFER_POINTER	;@105C1
	call	COPY_STRING	;@105C4
	jmp	BUFFER_SET_LENGTH	;@105C7

; FATAL_LIST_WRITE, FATAL_XREF_FILE_WRITE: fatal error 7 (error writing listing file: the listing
; could not be created, written or closed) and fatal error 0Dh (error writing cross reference
; file: the .XRF file could not be created, written or closed), through FATAL_EXIT_SP. (formerly
; FATAL_LIST_CREATE).
FATAL_LIST_WRITE:	mov	byte ptr ds:[FATAL_ERROR_CODE], 7	;@105CA
	stc	;@105CF
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@105D0
	retf	;@105D4

; WRITE_XREF_FILE: create the cross-reference file DX, write all of it (XREF_WRITE_RECORDS, with the
; module name SI) through the listing's output buffer, and close it. Fatal 0Dh when it cannot be
; created, written or closed. (formerly OPEN_LISTING).
WRITE_XREF_FILE:	push	si	;@105D5
	push	dx	;@105D6
	call	LIST_BUFFER	;@105D7
	pop	dx	;@105DA
	push	cs	;@105DB
	call	DOS_CREATE	;@105DC
	pop	si	;@105DF
	jb	FATAL_XREF_FILE_WRITE	;@105E0
	mov	word ptr ds:[LIST_FILE_HANDLE], bx	;@105E2
	xor	ax, ax	;@105E6
	mov	word ptr ds:[LIST_OUT_POS], ax	;@105E8
	mov	word ptr ds:[XREF_RECORD_START], ax	;@105EB
	call	XREF_WRITE_RECORDS	;@105EE
	push	cs	;@105F1
	call	LIST_CLOSE	;@105F2
	jb	FATAL_XREF_FILE_WRITE	;@105F5
	retf	;@105F7
FATAL_XREF_FILE_WRITE:	mov	byte ptr ds:[FATAL_ERROR_CODE], 0Dh	;@105F8
	stc	;@105FD
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@105FE
	retf	;@10602

; SET_PAGE_LENGTH, SET_PAGE_WIDTH: %PAGESIZE's rows ([LIST_PAGE_LENGTH]) and columns ([LIST_PAGE_WIDTH]).
SET_PAGE_WIDTH:	mov	byte ptr ds:[LIST_PAGE_WIDTH], cl	;@10603
	call	LIST_LAYOUT	;@10607
	retf	;@1060A
SET_PAGE_LENGTH:	mov	byte ptr ds:[LIST_PAGE_LENGTH], cl	;@1060B
	retf	;@1060F

; SET_SUBTITLE, SET_TITLE, SET_LIST_TEXT: the listing's subtitle (395Ch) or title (3952h): the
; CX characters at ES:DI (256 at most) into that text buffer.
SET_TITLE:	mov	bx, 3952h	;@10610
SET_LIST_TEXT:	cmp	cx, 100h	;@10613
	jb	@@1	;@10617
	mov	cx, 100h	;@10619
@@1:	mov	si, di	;@1061C
	push	es	;@1061E
	call	BUFFER_POINTER	;@1061F
	pop	ds	;@10622
	rep movsb	;@10623
	push	ss	;@10625
	pop	ds	;@10626
	call	BUFFER_SET_LENGTH	;@10627
	retf	;@1062A
SET_SUBTITLE:	mov	bx, 395Ch	;@1062B
	jmp	SET_LIST_TEXT	;@1062E

; LIST_NEXT_SECTION: PAGE +: the next section (LIST_SECTION_NUMBER), from page 0. It falls into
; LIST_PAGE_BREAK, so it also starts a new page.
LIST_NEXT_SECTION:	inc	word ptr ds:[LIST_SECTION_NUMBER]	;@10630
	mov	word ptr ds:[LIST_PAGE_NUMBER], 0	;@10634

; LIST_PAGE_BREAK, LIST_FORM_FEED, LIST_TOP_OF_PAGE: a form feed into the listing's output buffer,
; which marks the listing as at the top of a page (LIST_AT_PAGE_TOP) so that the next line gets
; the page heading. LIST_PAGE_BREAK (far) and LIST_TOP_OF_PAGE skip it when the listing is at the
; top of a page already, and LIST_FORM_FEED always writes it. LIST_TOP_OF_PAGE then writes the
; output buffer to the file (LIST_FLUSH).
LIST_PAGE_BREAK:	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 1	;@1063A
	je	@@1	;@1063F
	call	LIST_FORM_FEED	;@10641
@@1:	retf	;@10644
LIST_FORM_FEED:	mov	cx, 2	;@10645
	call	LIST_ROOM_FLUSH	;@10648
	mov	al, 0Ch	;@1064B
	stosb	;@1064D
	call	LIST_SET_OUT_POS	;@1064E
	mov	byte ptr ds:[LIST_AT_PAGE_TOP], 1	;@10651
	ret	;@10656
LIST_TOP_OF_PAGE:	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 0	;@10657
	jne	@@1	;@1065C
	call	LIST_FORM_FEED	;@1065E
@@1:	jmp	LIST_FLUSH	;@10661

; LIST_TEXT: the source text BX into the text field.
LIST_TEXT:	mov	si, bx	;@10664
	mov	bx, LIST_TEXT_FIELD	;@10666
	mov	cx, word ptr [bx+8]	;@10669
	call	BUFFER_POINTER	;@1066C
	call	EXPAND_TABS	;@1066F
	call	BUFFER_SET_LENGTH	;@10672
; TEXT_BUFFER_NEXT_BLOCK: after text was put in the field BX's current block ES:BP, make the block
; after it current ([BX+2]), allocating and linking a new block when there is none. The next text
; then goes on a line of its own. Far return, for LIST_TEXT and LIST_ERROR_TEXT. (formerly
; ENSURE_TEXT_BUFFER).
TEXT_BUFFER_NEXT_BLOCK:	mov	ax, word ptr es:[bp]	;@10675
	and	ax, ax	;@10679
	jne	@@1	;@1067B
	push	es	;@1067D
	push	bp	;@1067E
	call	NEW_TEXT_BUFFER	;@1067F
	pop	bp	;@10682
	pop	es	;@10683
	mov	word ptr es:[bp], ax	;@10684
@@1:	mov	word ptr [bx+2], ax	;@10688
	retf	;@1068B

; LIST_LOCATION: the location DX:AX as CX bytes of hex (2 or 4) into the location counter's field,
; unless that field already has text.
LIST_LOCATION:	mov	word ptr ds:[LIST_VALUE], ax	;@1068C
	mov	word ptr ds:[LIST_VALUE+2], dx	;@1068F
	mov	bx, 3920h	;@10693
	call	BUFFER_POINTER	;@10696
	cmp	word ptr es:[bp+2], 0	;@10699
	jne	@@1	;@1069E
	mov	si, LIST_VALUE	;@106A0
	call	PUT_HEX	;@106A3
	call	BUFFER_SET_LENGTH	;@106A6
@@1:	retf	;@106A9

; LIST_LOCATION_RETF: return (far): a jump island placed after LIST_LOCATION.
LIST_LOCATION_RETF:	retf	;@106AA

; LIST_ERROR_TEXT: an error message expanded into the listing's error buffer (LIST_ERROR_FIELD).
LIST_ERROR_TEXT:	mov	bx, 3970h	;@106AB
	call	BUFFER_POINTER	;@106AE
	push	es	;@106B1
	push	bp	;@106B2
	call	far ptr EXPAND_MESSAGE	;@106B3
	pop	bp	;@106B8
	pop	es	;@106B9
	call	BUFFER_SET_LENGTH	;@106BA
	jmp	TEXT_BUFFER_NEXT_BLOCK	;@106BD

; LIST_DEPTH: the nesting depth AX into its field (a blank for 0).
LIST_DEPTH:	mov	bx, 390Ch	;@106BF
	push	ax	;@106C2
	call	BUFFER_POINTER	;@106C3
	pop	ax	;@106C6
	or	ax, ax	;@106C7
	je	@@2	;@106C9
	mov	cx, ax	;@106CB
	call	PUT_DECIMAL	;@106CD
@@1:	call	BUFFER_SET_LENGTH	;@106D0
	retf	;@106D3
@@2:	mov	al, 20h	;@106D4
	stosb	;@106D6
	jmp	@@1	;@106D7

; UNLIST_LINE, UNLIST_LINE_ALWAYS: keep the current line out of the listing ([LIST_LINE_UNLISTED]), unless
; /la asked for everything.
UNLIST_LINE:	test	word ptr ds:[OPTION_FLAGS], 8000h	;@106D9
	jne	UNLIST_LINE_ALWAYS_RETF	;@106DF
UNLIST_LINE_ALWAYS:	mov	byte ptr ds:[LIST_LINE_UNLISTED], 1	;@106E1
; UNLIST_LINE_ALWAYS_RETF: a far return: UNLIST_LINE leaves the line listed under /la.
UNLIST_LINE_ALWAYS_RETF:	retf	;@106E6

; LIST_HEX_WITH_SUFFIX: the CX bytes at SI as hex in the code field, then the DL-th fixup mark
; (FIXUP_MARK_SUFFIXES: "r", "s", "e", ...) and a blank.
LIST_HEX_WITH_SUFFIX:	mov	bx, 392Ah	;@106E7
	call	BUFFER_POINTER	;@106EA
	call	PUT_HEX	;@106ED
	call	@@1	;@106F0
	call	BUFFER_ADVANCE	;@106F3
	retf	;@106F6
@@1:	mov	si, FIXUP_MARK_SUFFIXES	;@106F7
@@2:	cmp	dl, 0	;@106FA
	je	@@3	;@106FD
	mov	al, byte ptr [si]	;@106FF
	mov	ah, 0	;@10701
	inc	ax	;@10703
	add	si, ax	;@10704
	dec	dl	;@10706
	jmp	@@2	;@10708
@@3:	lodsb	;@1070A
	mov	cl, al	;@1070B
	mov	ch, 0	;@1070D
	rep movsb	;@1070F
	mov	al, 20h	;@10711
	stosb	;@10713
	ret	;@10714

; LIST_RESERVED_BYTES: CX "??" pairs and a blank in the code field: bytes reserved with no value
; ("?"), for RESERVE_BYTES.
LIST_RESERVED_BYTES:	mov	bx, 392Ah	;@10715
	call	BUFFER_POINTER	;@10718
	mov	ax, 3F3Fh	;@1071B
	rep stosw	;@1071E
	mov	al, 20h	;@10720
	stosb	;@10722
	call	BUFFER_ADVANCE	;@10723
	retf	;@10726

; LIST_SEGMENT_PREFIX, LIST_SIZE_PREFIX, LIST_REP_PREFIX: the prefix byte AL as two hex digits in
; the code field, followed by ": " for a segment override (EMIT_OVERRIDE_BYTE), "| " for an
; operand- or address-size prefix 66h/67h (EMIT_SIZE_PREFIX_BYTE), or "> " for LOCK, REP or REPNE
; (EMIT_PREFIX_BYTE). (formerly LIST_SEGMENT_PART, LIST_SIZE_PREFIX, LIST_REP_PREFIX).
LIST_SEGMENT_PREFIX:	mov	word ptr ds:[LIST_VALUE], ax	;@10727
	mov	bx, LIST_CODE_FIELD	;@1072A
	call	BUFFER_POINTER	;@1072D
	mov	si, LIST_VALUE	;@10730
	mov	cx, 1	;@10733
	call	PUT_HEX	;@10736
	mov	ax, 203Ah	;@10739
	stosw	;@1073C
	call	BUFFER_ADVANCE	;@1073D
	retf	;@10740
LIST_SIZE_PREFIX:	mov	word ptr ds:[LIST_VALUE], ax	;@10741
	mov	bx, LIST_CODE_FIELD	;@10744
	call	BUFFER_POINTER	;@10747
	mov	si, LIST_VALUE	;@1074A
	mov	cx, 1	;@1074D
	call	PUT_HEX	;@10750
	mov	ax, 207Ch	;@10753
	stosw	;@10756
	call	BUFFER_ADVANCE	;@10757
	retf	;@1075A
LIST_REP_PREFIX:	mov	word ptr ds:[LIST_VALUE], ax	;@1075B
	mov	bx, LIST_CODE_FIELD	;@1075E
	call	BUFFER_POINTER	;@10761
	mov	si, LIST_VALUE	;@10764
	mov	cx, 1	;@10767
	call	PUT_HEX	;@1076A
	mov	ax, 203Eh	;@1076D
	stosw	;@10770
	call	BUFFER_ADVANCE	;@10771
	retf	;@10774

; PUT_CHAR_3910: AL to the text buffer at LIST_CODE_FIELD.
PUT_CHAR_3910:	mov	bx, 392Ah	;@10775
	push	ax	;@10778
	call	BUFFER_POINTER	;@10779
	pop	ax	;@1077C
	stosb	;@1077D
	call	BUFFER_ADVANCE	;@1077E
	retf	;@10781

; LIST_CODE_TEXT: the CX characters at ES:DI into the code field.
LIST_CODE_TEXT:	push	ds	;@10782
	mov	si, di	;@10783
	push	es	;@10785
	push	cx	;@10786
	mov	bx, LIST_CODE_FIELD	;@10787
	call	BUFFER_POINTER	;@1078A
	pop	cx	;@1078D
	pop	ds	;@1078E
	rep movsb	;@1078F
	pop	ds	;@10791
	call	BUFFER_ADVANCE	;@10792
	retf	;@10795

; LIST_NUMBER: the number DX:AX (negative when CL is FFh) into the code field.
LIST_NUMBER:	mov	bx, 392Ah	;@10796
	push	ax	;@10799
	call	BUFFER_POINTER	;@1079A
	pop	ax	;@1079D
	cmp	cl, 0FFh	;@1079E
	jne	@@1	;@107A1
	not	ax	;@107A3
	not	dx	;@107A5
	add	ax, 1	;@107A7
	adc	dx, 0	;@107AA
	push	ax	;@107AD
	mov	al, 2Dh	;@107AE
	stosb	;@107B0
	pop	ax	;@107B1
@@1:	mov	word ptr ds:[LIST_VALUE], ax	;@107B2
	mov	cx, 2	;@107B5
	or	dx, dx	;@107B8
	je	@@2	;@107BA
	mov	word ptr ds:[LIST_VALUE+2], dx	;@107BC
	add	cx, cx	;@107C0
@@2:	mov	si, 3990h	;@107C2
	call	PUT_HEX	;@107C5
	call	BUFFER_ADVANCE	;@107C8
	retf	;@107CB

; LIST_DUP_COUNT: a DUP's repeat count DX:AX in hex (leading zero bytes left out) and "*(" in the
; listing's code field, for NOTE_DUP_START. LIST_CLOSE_PAREN writes the ")" at the DUP's end.
; (formerly LIST_DEPENDENCY_TIME).
LIST_DUP_COUNT:	mov	word ptr ds:[LIST_VALUE], ax	;@107CC
	mov	word ptr ds:[LIST_VALUE+2], dx	;@107CF
	mov	bx, LIST_CODE_FIELD	;@107D3
	call	BUFFER_POINTER	;@107D6
	mov	si, LIST_VALUE	;@107D9
	mov	cx, 4	;@107DC
	call	PUT_HEX_NZ	;@107DF
	mov	ax, 282Ah	;@107E2
	stosw	;@107E5
	call	BUFFER_ADVANCE	;@107E6
	retf	;@107E9

; LIST_CLOSE_PAREN: end the code field's group with ")".
LIST_CLOSE_PAREN:	mov	bx, 392Ah	;@107EA
	call	BUFFER_POINTER	;@107ED
	dec	di	;@107F0
	mov	ax, 2029h	;@107F1
	stosw	;@107F4
	call	BUFFER_ADVANCE	;@107F5
	retf	;@107F8

; FAR_LIST_SOURCE_LINE: a far entry (call and RETF) to LIST_SOURCE_LINE.
FAR_LIST_SOURCE_LINE:	call	LIST_SOURCE_LINE	;@107F9
	retf	;@107FC

; FAR_XREF_NOTE_DEF, FAR_XREF_NOTE_USE, FAR_XREF_NOTE_KIND_2: a cross-reference entry
; (NEW_XREF_ENTRY, XREF_ADD) for a symbol. FAR_XREF_NOTE_DEF records the definition (kind 1) of
; the symbol AX, and FAR_XREF_NOTE_USE a use of the symbol BX; both only with cross-referencing on
; (LISTING_FLAGS 400h). FAR_XREF_NOTE_KIND_2 always records a %NOCREF name AX (kind 2), after
; which the symbol's uses are no longer recorded.
FAR_XREF_NOTE_DEF:	test	word ptr ds:[LISTING_FLAGS], 400h	;@107FD
	je	@@1	;@10803
	mov	bx, ax	;@10805
	call	NEW_XREF_ENTRY	;@10807
	mov	byte ptr es:[bp+6], 1	;@1080A
	call	XREF_ADD	;@1080F
@@1:	retf	;@10812
FAR_XREF_NOTE_USE:	test	word ptr ds:[LISTING_FLAGS], 400h	;@10813
	je	@@1	;@10819
	call	NEW_XREF_ENTRY	;@1081B
	call	XREF_ADD	;@1081E
@@1:	retf	;@10821
FAR_XREF_NOTE_KIND_2:	mov	bx, ax	;@10822
	call	NEW_XREF_ENTRY	;@10824
	mov	byte ptr es:[bp+6], 2	;@10827
	call	XREF_ADD	;@1082C
	retf	;@1082F

; SET_DEPTH_WIDTH: see the comment at SET_FIELD_WIDTH, below.
SET_DEPTH_WIDTH:	mov	bx, 390Ch	;@10830

; SET_FIELD_WIDTH, SET_DEPTH_WIDTH, SET_LINUM_WIDTH, SET_PCNT_WIDTH: the width CL of a listing
; line's field: the nesting depth (390Ch, %DEPTH), the line number (LINUM_FIELD, %LINUM), the
; location counter (3920h, %PCNT). The code bytes are at LIST_CODE_FIELD (%BIN), the source text
; at LIST_TEXT_FIELD (%TEXT).
SET_FIELD_WIDTH:	xor	ch, ch	;@10833
	mov	word ptr [bx+6], cx	;@10835
	retf	;@10838
SET_LINUM_WIDTH:	mov	bx, 3916h	;@10839
	jmp	SET_FIELD_WIDTH	;@1083C
SET_PCNT_WIDTH:	mov	bx, 3920h	;@1083E
	jmp	SET_FIELD_WIDTH	;@10841

; SET_BIN_WIDTH, SET_TEXT_WIDTH: %BIN's and %TEXT's field widths.
SET_BIN_WIDTH:	mov	bx, 392Ah	;@10843
	jmp	SET_FIELD_WIDTH	;@10846
SET_TEXT_WIDTH:	mov	bx, 3934h	;@10848
	jmp	SET_FIELD_WIDTH	;@1084B

; SET_TAB_SIZE: %TABSIZE: the tab width CX ([LIST_TAB_SIZE]; 8 for 0 or above 15).
SET_TAB_SIZE:	jcxz	@@1	;@1084D
	cmp	cx, 10h	;@1084F
	jb	@@2	;@10852
@@1:	mov	cx, 8	;@10854
@@2:	mov	word ptr ds:[LIST_TAB_SIZE], cx	;@10857
	retf	;@1085B

; LIST_NEW_PAGE: when the listing is at the top of a page (LIST_AT_PAGE_TOP, set by a form feed),
; the page heading. It writes the banner line with date, time and "Page" with the page number
; (advanced here), the source name line, the TITLE line (copied again from the TITLE text), the
; SUBTTL line and a blank line, counted as 5 lines of the page. Does nothing elsewhere.
LIST_NEW_PAGE:	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 0	;@1085C
	je	@@1	;@10861
	push	si	;@10863
	mov	byte ptr ds:[LIST_AT_PAGE_TOP], 0	;@10864
	mov	word ptr ds:[LIST_PAGE_LINES], 0	;@10869
	inc	word ptr ds:[LIST_PAGE_NUMBER]	;@1086F
	mov	cx, word ptr ds:[BANNER_FIELD_WIDTH]	;@10873
	add	cx, 14h	;@10877
	call	LIST_ROOM	;@1087A
	mov	bx, 393Eh	;@1087D
	call	@@2	;@10880
	mov	si, PAGE_TEXT	;@10883
	call	COPY_STRING	;@10886
	call	PUT_PAGE_NUMBER	;@10889
	call	LIST_WRITE_LINE	;@1088C
	mov	cx, word ptr ds:[SOURCE_FIELD_WIDTH]	;@1088F
	call	LIST_ROOM	;@10893
	mov	bx, 3948h	;@10896
	call	@@3	;@10899
	call	LIST_WRITE_LINE	;@1089C
	push	ss	;@1089F
	pop	es	;@108A0
	mov	di, 51C7h	;@108A1
	mov	cx, word ptr ds:[TITLE_LENGTH]	;@108A4
	push	cs	;@108A8
	call	SET_TITLE	;@108A9
	mov	cx, word ptr ds:[TITLE_FIELD_WIDTH]	;@108AC
	call	LIST_ROOM	;@108B0
	mov	bx, 3952h	;@108B3
	call	@@3	;@108B6
	call	LIST_WRITE_LINE	;@108B9
	mov	cx, word ptr ds:[SUBTITLE_FIELD_WIDTH]	;@108BC
	call	LIST_ROOM	;@108C0
	mov	bx, 395Ch	;@108C3
	call	@@3	;@108C6
	call	LIST_WRITE_LINE	;@108C9
	xor	cx, cx	;@108CC
	call	LIST_ROOM	;@108CE
	call	LIST_WRITE_LINE	;@108D1
	add	word ptr ds:[LIST_PAGE_LINES], 5	;@108D4
	pop	si	;@108D9
@@1:	ret	;@108DA
@@2:	call	@@3	;@108DB
	mov	cx, dx	;@108DE
	mov	al, 20h	;@108E0
	rep stosb	;@108E2
	ret	;@108E4
@@3:	push	ds	;@108E5
	mov	dx, word ptr [bx+6]	;@108E6
	mov	ax, word ptr [bx]	;@108E9
	push	es	;@108EB
	push	cs	;@108EC
	call	HANDLE_ADDRESS	;@108ED
	push	es	;@108F0
	pop	ds	;@108F1
	pop	es	;@108F2
	mov	cx, word ptr ds:[bp+2]	;@108F3
	jcxz	@@5	;@108F7
	mov	si, word ptr ds:[bp+4]	;@108F9
	cmp	cx, dx	;@108FD
	jb	@@4	;@108FF
	mov	cx, word ptr ss:[bx+6]	;@10901
@@4:	sub	dx, cx	;@10905
	rep movsb	;@10907
@@5:	pop	ds	;@10909
	ret	;@1090A

; COPY_STRING: copy the zero-ended string at SI to DI, without the zero.
COPY_STRING:	lodsb	;@1090B
	or	al, al	;@1090C
	je	@@1	;@1090E
	stosb	;@10910
	jmp	COPY_STRING	;@10911
@@1:	ret	;@10913

; EXPAND_TABS: copy a source line (SI) to DI up to its CR, at most CX columns, with its tabs
; expanded to the tab size (LIST_TAB_SIZE) and its line feeds and end-of-file marks dropped.
EXPAND_TABS:	push	bx	;@10914
	mov	dx, di	;@10915
	mov	bx, cx	;@10917
@@1:	lodsb	;@10919
	cmp	al, 9	;@1091A
	je	@@2	;@1091C
	cmp	al, 0Ah	;@1091E
	je	@@1	;@10920
	cmp	al, 1Ah	;@10922
	je	@@1	;@10924
	cmp	al, 0Dh	;@10926
	je	@@4	;@10928
	mov	cx, di	;@1092A
	sub	cx, dx	;@1092C
	cmp	cx, bx	;@1092E
	jae	@@4	;@10930
	stosb	;@10932
	jmp	@@1	;@10933
@@2:	mov	cx, di	;@10935
	sub	cx, dx	;@10937
	mov	ax, word ptr ds:[LIST_TAB_SIZE]	;@10939
@@3:	sub	cx, ax	;@1093C
	jae	@@3	;@1093E
	add	cx, ax	;@10940
	neg	cx	;@10942
	add	cx, ax	;@10944
	mov	ax, di	;@10946
	sub	ax, dx	;@10948
	add	ax, cx	;@1094A
	cmp	ax, bx	;@1094C
	ja	@@4	;@1094E
	mov	al, 20h	;@10950
	rep stosb	;@10952
	jmp	@@1	;@10954
@@4:	pop	bx	;@10956
	ret	;@10957

; LIST_GET_DATE: the date for the listing's page heading.
LIST_GET_DATE:	push	es	;@10958
	push	di	;@10959
	push	cs	;@1095A
	call	GET_DATE	;@1095B
	pop	di	;@1095E
	pop	es	;@1095F

; PUT_THREE_NUMBERS, PUT_TIME: three two-digit numbers (CH, CL, DH) with separators AL between;
; PUT_TIME puts DOS's time so.
PUT_THREE_NUMBERS:	push	cx	;@10960
	mov	cl, ch	;@10961
	call	PUT_DECIMAL_99	;@10963
	stosb	;@10966
	pop	cx	;@10967
	call	PUT_DECIMAL_99	;@10968
	stosb	;@1096B
	mov	cl, dh	;@1096C
	jmp	PUT_DECIMAL_99	;@1096E
PUT_TIME:	push	es	;@10971
	push	di	;@10972
	push	cs	;@10973
	call	GET_TIME	;@10974
	pop	di	;@10977
	pop	es	;@10978
	jmp	PUT_THREE_NUMBERS	;@10979

; PUT_PAGE_NUMBER: "section-page" ([LIST_SECTION_NUMBER], [LIST_PAGE_NUMBER]; the section only when not 0).
PUT_PAGE_NUMBER:	mov	cx, word ptr ds:[LIST_SECTION_NUMBER]	;@1097B
	jcxz	@@1	;@1097F
	call	PUT_DECIMAL	;@10981
	mov	al, 2Dh	;@10984
	stosb	;@10986
@@1:	mov	cx, word ptr ds:[LIST_PAGE_NUMBER]	;@10987
	jmp	PUT_DECIMAL	;@1098B

; LIST_LINE_OUT: write a listing line made by the routine SI, with the page heading first when a
; page starts, and a form feed when the page is full ([LIST_PAGE_LINES] lines of [LIST_PAGE_LENGTH]).
LIST_LINE_OUT:	cmp	byte ptr ds:[LIST_LINE_UNLISTED], 0	;@1098E
	jne	@@2	;@10993
	call	LIST_NEW_PAGE	;@10995
	push	si	;@10998
	call	si	;@10999
	pop	si	;@1099B
	inc	word ptr ds:[LIST_PAGE_LINES]	;@1099C
	mov	ax, word ptr ds:[LIST_PAGE_LINES]	;@109A0
	cmp	ax, word ptr ds:[LIST_PAGE_LENGTH]	;@109A3
	jb	@@1	;@109A7
	push	si	;@109A9
	call	LIST_FORM_FEED	;@109AA
	pop	si	;@109AD
@@1:	test	word ptr ds:[LISTING_FLAGS], 40h	;@109AE
	jne	@@2	;@109B4
	cmp	byte ptr ds:[LIST_LINE_CONTINUES], 0	;@109B6
	je	@@2	;@109BB
	mov	byte ptr ds:[LIST_LINE_CONTINUES], 0	;@109BD
	jmp	LIST_LINE_OUT	;@109C2
@@2:	ret	;@109C4

; LIST_SOURCE_LINE: write the current line's listing line (LIST_FIELDS_LINE through LIST_LINE_OUT,
; with continuation lines, unless %TRUNC, for fields that do not fit), then its error messages,
; each on its own line (LIST_ERROR_LINE; under %TRUNC only the first). Then clear the fields and
; LIST_LINE_UNLISTED for the next line.
LIST_SOURCE_LINE:	mov	ax, word ptr ds:[LIST_TEXT_FIELD]	;@109C5
	mov	word ptr ds:[LIST_TEXT_FIELD+2], ax	;@109C8
	mov	ax, word ptr ds:[LIST_ERROR_FIELD]	;@109CB
	mov	word ptr ds:[LIST_ERROR_FIELD+2], ax	;@109CE
	mov	ax, word ptr ds:[LIST_CODE_FIELD]	;@109D1
	push	cs	;@109D4
	call	HANDLE_ADDRESS	;@109D5
	mov	ax, bp	;@109D8
	add	ax, 6	;@109DA
	mov	word ptr es:[bp+4], ax	;@109DD
	mov	si, 0ABCh	;@109E1
	call	LIST_LINE_OUT	;@109E4
	mov	ax, word ptr ds:[LIST_ERROR_FIELD]	;@109E7
	push	cs	;@109EA
	call	HANDLE_ADDRESS	;@109EB
	cmp	word ptr es:[bp+2], 0	;@109EE
	je	@@1	;@109F3
	mov	si, 0AA5h	;@109F5
	call	LIST_LINE_OUT	;@109F8
	mov	bx, LIST_ERROR_FIELD	;@109FB
	call	BUFFER_CLEAR	;@109FE
@@1:	mov	byte ptr ds:[LIST_LINE_UNLISTED], 0	;@10A01
	mov	bx, 390Ch	;@10A06
	call	BUFFER_CLEAR	;@10A09
	mov	bx, LINUM_FIELD	;@10A0C
	call	BUFFER_CLEAR	;@10A0F
	mov	bx, 3920h	;@10A12
	call	BUFFER_CLEAR	;@10A15
	mov	bx, LIST_CODE_FIELD	;@10A18
	call	BUFFER_CLEAR	;@10A1B
	mov	bx, LIST_TEXT_FIELD	;@10A1E
	call	BUFFER_CLEAR	;@10A21
	ret	;@10A24

; LIST_ERROR_LINE, LIST_FIELDS_LINE: the line routines LIST_SOURCE_LINE gives LIST_LINE_OUT.
; LIST_ERROR_LINE writes a line of the error message field, made as wide as the page.
; LIST_FIELDS_LINE writes a source line's listing line: the next listing line number
; (LIST_LINE_NUMBER), then the depth, line number and location fields right-aligned, the code
; bytes and the source text. (formerly LIST_HEADING_LINE).
LIST_ERROR_LINE:	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]	;@10A25
	mov	word ptr ds:[LIST_ERROR_FIELD+6], ax	;@10A28
	mov	cx, ax	;@10A2B
	add	cx, 3	;@10A2D
	call	LIST_ROOM	;@10A30
	mov	bx, LIST_ERROR_FIELD	;@10A33
	call	PUT_FIELD	;@10A36
	jmp	LIST_WRITE_LINE	;@10A39
LIST_FIELDS_LINE:	mov	ax, word ptr ds:[LINUM_FIELD]	;@10A3C
	mov	word ptr ds:[LINUM_FIELD+2], ax	;@10A3F
	mov	bx, LINUM_FIELD	;@10A42
	call	BUFFER_POINTER	;@10A45
	inc	word ptr ds:[LIST_LINE_NUMBER]	;@10A48
	mov	cx, word ptr ds:[LIST_LINE_NUMBER]	;@10A4C
	call	PUT_DECIMAL	;@10A50
	call	BUFFER_SET_LENGTH	;@10A53
	call	FIELDS_WIDTH_TEXT	;@10A56
	call	LIST_ROOM	;@10A59
	mov	bx, 390Ch	;@10A5C
	call	PUT_FIELD_RIGHT	;@10A5F
	mov	bx, LINUM_FIELD	;@10A62
	call	PUT_FIELD_RIGHT	;@10A65
	mov	bx, 3920h	;@10A68
	call	PUT_FIELD_RIGHT	;@10A6B
	mov	bx, LIST_CODE_FIELD	;@10A6E
	call	PUT_FIELD_PADDED	;@10A71
	mov	bx, LIST_TEXT_FIELD	;@10A74
	call	PUT_FIELD	;@10A77
	call	TRIM_BLANKS	;@10A7A
	jmp	LIST_WRITE_LINE	;@10A7D

; PUT_FIELD_PADDED, PUT_FIELD: the field BX's current text block into the listing line at ES:DI,
; at most the field's width, leaving DX = the columns left. A longer text is broken before a
; blank, "(", "[" or "+" or after a ",", and the line gets "+" in the field's last column; with no
; such place it is cut at the width, without the "+". Either way the rest is kept for a
; continuation line (LIST_LINE_CONTINUES). Text that fits moves the field on to its next non-empty
; block (BUFFER_NEXT_BLOCK). PUT_FIELD_PADDED then pads with blanks to the field's width plus its
; gap, unless the width is 0.
PUT_FIELD_PADDED:	call	PUT_FIELD	;@10A80
	cmp	word ptr [bx+6], 0	;@10A83
	je	@@1	;@10A87
	mov	cx, dx	;@10A89
	add	cx, word ptr [bx+4]	;@10A8B
	mov	al, 20h	;@10A8E
	rep stosb	;@10A90
@@1:	ret	;@10A92
PUT_FIELD:	mov	ax, word ptr [bx+2]	;@10A93
	mov	dx, word ptr [bx+6]	;@10A96
	and	ax, ax	;@10A99
	je	@@2	;@10A9B
	push	es	;@10A9D
	push	cs	;@10A9E
	call	HANDLE_ADDRESS	;@10A9F
	push	es	;@10AA2
	pop	ds	;@10AA3
	pop	es	;@10AA4
	and	dx, dx	;@10AA5
	je	@@2	;@10AA7
	mov	si, word ptr ds:[bp+4]	;@10AA9
	mov	cx, word ptr ds:[bp+2]	;@10AAD
	cmp	cx, dx	;@10AB1
	ja	@@3	;@10AB3
	sub	dx, cx	;@10AB5
	rep movsb	;@10AB7
@@1:	call	BUFFER_NEXT_BLOCK	;@10AB9
@@2:	push	ss	;@10ABC
	pop	ds	;@10ABD
	ret	;@10ABE
@@3:	mov	cx, dx	;@10ABF
	add	si, dx	;@10AC1
	dec	si	;@10AC3
	mov	al, byte ptr [si]	;@10AC4
	jmp	short @@5	;@10AC6
@@4:	dec	si	;@10AC8
	mov	al, byte ptr [si]	;@10AC9
	cmp	al, 2Ch	;@10ACB
	je	@@10	;@10ACD
@@5:	cmp	al, 20h	;@10ACF
	je	@@6	;@10AD1
	cmp	al, 28h	;@10AD3
	je	@@6	;@10AD5
	cmp	al, 5Bh	;@10AD7
	je	@@6	;@10AD9
	cmp	al, 2Bh	;@10ADB
	loopne	@@4	;@10ADD
	jcxz	@@11	;@10ADF
@@6:	mov	cx, si	;@10AE1
	mov	si, word ptr ds:[bp+4]	;@10AE3
	sub	cx, si	;@10AE7
	je	@@11	;@10AE9
	sub	dx, cx	;@10AEB
	mov	ax, cx	;@10AED
	rep movsb	;@10AEF
	mov	cx, word ptr ds:[bp+2]	;@10AF1
	sub	cx, ax	;@10AF5
@@7:	cmp	byte ptr [si], 20h	;@10AF7
	jne	@@8	;@10AFA
	inc	si	;@10AFC
	loop	@@7	;@10AFD
@@8:	sub	si, word ptr ds:[bp+4]	;@10AFF
	add	word ptr ds:[bp+4], si	;@10B03
	sub	word ptr ds:[bp+2], si	;@10B07
	je	@@1	;@10B0B
	mov	cx, dx	;@10B0D
	jcxz	@@9	;@10B0F
	dec	cx	;@10B11
	mov	al, 20h	;@10B12
	rep stosb	;@10B14
	mov	al, 2Bh	;@10B16
	stosb	;@10B18
	xor	dx, dx	;@10B19
@@9:	push	ss	;@10B1B
	pop	ds	;@10B1C
	mov	byte ptr ds:[LIST_LINE_CONTINUES], 1	;@10B1D
	ret	;@10B22
@@10:	inc	si	;@10B23
	jmp	@@6	;@10B24
@@11:	mov	cx, dx	;@10B26
	rep movsb	;@10B28
	xor	dx, dx	;@10B2A
	jmp	@@8	;@10B2C

; PUT_FIELD_RIGHT: the text buffer of the field BX into the listing line (ES:DI), right-aligned
; (blanks first); a text longer than the field keeps its end, its first character shown replaced
; by "*"; then the field's gap ([BX+4]) of blanks. A field with no buffer gives only blanks (width
; and gap); a field of width 0 gives nothing, not even its gap. For the depth, line number and
; location fields.
PUT_FIELD_RIGHT:	call	@@2	;@10B2E
	cmp	word ptr [bx+6], 0	;@10B31
	je	@@1	;@10B35
	mov	cx, dx	;@10B37
	add	cx, word ptr [bx+4]	;@10B39
	mov	al, 20h	;@10B3C
	rep stosb	;@10B3E
@@1:	ret	;@10B40
@@2:	mov	ax, word ptr [bx+2]	;@10B41
	mov	dx, word ptr [bx+6]	;@10B44
	and	ax, ax	;@10B47
	je	@@4	;@10B49
	push	es	;@10B4B
	push	cs	;@10B4C
	call	HANDLE_ADDRESS	;@10B4D
	push	es	;@10B50
	pop	ds	;@10B51
	pop	es	;@10B52
	and	dx, dx	;@10B53
	je	@@4	;@10B55
	mov	si, word ptr ds:[bp+4]	;@10B57
	mov	cx, word ptr ds:[bp+2]	;@10B5B
	cmp	cx, dx	;@10B5F
	ja	@@5	;@10B61
	sub	dx, cx	;@10B63
	xchg	dx, cx	;@10B65
	mov	al, 20h	;@10B67
	rep stosb	;@10B69
	mov	cx, dx	;@10B6B
	rep movsb	;@10B6D
@@3:	xor	dx, dx	;@10B6F
	call	BUFFER_NEXT_BLOCK	;@10B71
@@4:	push	ss	;@10B74
	pop	ds	;@10B75
	ret	;@10B76
@@5:	sub	cx, dx	;@10B77
	add	si, cx	;@10B79
	mov	byte ptr [si], 2Ah	;@10B7B
	mov	cx, dx	;@10B7E
	rep movsb	;@10B80
	jmp	@@3	;@10B82

; BUFFER_NEXT_BLOCK: after the text block DS:BP of the field BX was listed, make the field's next
; non-empty block current ([BX+2], 0 when there is none). When there is one, set
; LIST_LINE_CONTINUES so it is listed on a continuation line. (formerly BUFFER_LAST_BLOCK).
BUFFER_NEXT_BLOCK:	mov	ax, word ptr ds:[bp]	;@10B84
	and	ax, ax	;@10B88
	je	@@1	;@10B8A
	push	es	;@10B8C
	push	cs	;@10B8D
	call	HANDLE_ADDRESS	;@10B8E
	push	es	;@10B91
	pop	ds	;@10B92
	pop	es	;@10B93
	cmp	word ptr ds:[bp+2], 0	;@10B94
	je	BUFFER_NEXT_BLOCK	;@10B99
	mov	byte ptr ss:[LIST_LINE_CONTINUES], 1	;@10B9B
@@1:	mov	word ptr ss:[bx+2], ax	;@10BA1
	ret	;@10BA5

; TRIM_BLANKS: back DI over the trailing blanks of the text before it.
TRIM_BLANKS:	mov	cx, di	;@10BA6
	jcxz	@@1	;@10BA8
	dec	di	;@10BAA
	std	;@10BAB
	mov	al, 20h	;@10BAC
	repe scasb	;@10BAE
	cld	;@10BB0
	inc	di	;@10BB1
	inc	di	;@10BB2
@@1:	ret	;@10BB3

; FIELDS_WIDTH_ALL: see the comment at FIELDS_WIDTH, below.
FIELDS_WIDTH_ALL:	call	FIELDS_WIDTH_TEXT	;@10BB4
	add	cx, word ptr ds:[XREF_FIELD_WIDTH]	;@10BB7
	ret	;@10BBB

; FIELDS_WIDTH_TEXT: see the comment at FIELDS_WIDTH, below.
FIELDS_WIDTH_TEXT:	call	FIELDS_WIDTH	;@10BBC
	add	cx, word ptr ds:[LIST_TEXT_FIELD+6]	;@10BBF
	add	cx, 3	;@10BC3
	ret	;@10BC6

; FIELDS_WIDTH, FIELDS_WIDTH_TEXT, FIELDS_WIDTH_ALL: CX = the width of a listing line's fields:
; FIELDS_WIDTH the depth, line number, location and code fields with all the gaps (the text
; field's included) but not the text field's width; FIELDS_WIDTH_TEXT that plus the text field and
; 3; FIELDS_WIDTH_ALL that plus the cross-reference column.
FIELDS_WIDTH:	mov	cx, word ptr ds:[DEPTH_FIELD_WIDTH]	;@10BC7
	add	cx, word ptr ds:[LINUM_FIELD+6]	;@10BCB
	add	cx, word ptr ds:[PCNT_FIELD_WIDTH]	;@10BCF
	add	cx, word ptr ds:[LIST_CODE_FIELD+6]	;@10BD3
	add	cx, word ptr ds:[DEPTH_FIELD_GAP]	;@10BD7
	add	cx, word ptr ds:[LINUM_FIELD+4]	;@10BDB
	add	cx, word ptr ds:[PCNT_FIELD_GAP]	;@10BDF
	add	cx, word ptr ds:[LIST_CODE_FIELD+4]	;@10BE3
	add	cx, word ptr ds:[LIST_TEXT_FIELD+4]	;@10BE7
	ret	;@10BEB

; LIST_LAYOUT: the title and subtitle fields get the page width (79 below 60 columns), the text
; field what the other fields and the gaps (FIELDS_WIDTH, the text field's gap included) leave of
; it, 23 at least (an unsigned compare: a negative remainder wraps and is kept).
LIST_LAYOUT:	call	FIELDS_WIDTH	;@10BEC
	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]	;@10BEF
	cmp	ax, 3Ch	;@10BF2
	jae	@@1	;@10BF5
	mov	ax, 4Fh	;@10BF7
@@1:	mov	word ptr ds:[TITLE_FIELD_WIDTH], ax	;@10BFA
	mov	word ptr ds:[SUBTITLE_FIELD_WIDTH], ax	;@10BFD
	sub	ax, cx	;@10C00
	cmp	ax, 17h	;@10C02
	ja	@@2	;@10C05
	mov	ax, 17h	;@10C07
@@2:	mov	word ptr ds:[LIST_TEXT_FIELD+6], ax	;@10C0A
	ret	;@10C0D

; LIST_TABLE_FIELDS: the symbol table's column layout (3C6h with cross-references, else 3D8h).
LIST_TABLE_FIELDS:	test	word ptr ds:[LISTING_FLAGS], 800h	;@10C0E
	je	@@1	;@10C14
	mov	si, LAYOUT_SYMTAB_XREF	;@10C16
	jmp	short @@2	;@10C19
@@1:	mov	si, LAYOUT_SYMTAB_PLAIN	;@10C1B
@@2:	xor	di, di	;@10C1E
@@3:	cmp	word ptr [si+2], -1	;@10C20
	je	@@6	;@10C24
	mov	bx, 64h	;@10C26
	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]	;@10C29
	mul	bx	;@10C2C
	div	word ptr [si+2]	;@10C2E
	xor	bx, bx	;@10C31
	mov	bl, byte ptr [si+4]	;@10C33
	cmp	ax, bx	;@10C36
	ja	@@4	;@10C38
	mov	bl, byte ptr [si+5]	;@10C3A
	cmp	ax, bx	;@10C3D
	ja	@@5	;@10C3F
@@4:	mov	ax, bx	;@10C41
@@5:	mov	bx, word ptr [si]	;@10C43
	mov	word ptr [bx+6], ax	;@10C45
	add	di, ax	;@10C48
	add	si, 6	;@10C4A
	jmp	@@3	;@10C4D
@@6:	mov	cl, byte ptr [si+4]	;@10C4F
	xor	ch, ch	;@10C52
	add	di, cx	;@10C54
	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]	;@10C56
	sub	ax, di	;@10C59
	jb	@@7	;@10C5B
	mov	cl, byte ptr [si+5]	;@10C5D
	cmp	ax, cx	;@10C60
	ja	@@8	;@10C62
@@7:	mov	ax, cx	;@10C64
@@8:	mov	bx, word ptr [si]	;@10C66
	mov	word ptr [bx+6], ax	;@10C68
	ret	;@10C6B

; BUFFER_POINTER, BUFFER_ADVANCE: ES:DI = the write position of the text buffer BX; after
; writing, move it on to DI.
BUFFER_POINTER:	mov	ax, word ptr [bx+2]	;@10C6C
	push	cs	;@10C6F
	call	HANDLE_ADDRESS	;@10C70
	mov	di, word ptr es:[bp+4]	;@10C73
	ret	;@10C77

; BUFFER_SET_LENGTH: the text buffer ES now ends at DI.
BUFFER_SET_LENGTH:	sub	di, word ptr es:[bp+4]	;@10C78
	mov	word ptr es:[bp+2], di	;@10C7C
	ret	;@10C80
BUFFER_ADVANCE:	sub	di, word ptr es:[bp+4]	;@10C81
	add	word ptr es:[bp+2], di	;@10C85
	add	word ptr es:[bp+4], di	;@10C89
	ret	;@10C8D

; BUFFER_CLEAR: empty the chain of text buffers BX.
BUFFER_CLEAR:	mov	ax, word ptr [bx]	;@10C8E
	mov	word ptr [bx+2], ax	;@10C90
@@1:	push	cs	;@10C93
	call	HANDLE_ADDRESS	;@10C94
	mov	word ptr es:[bp+2], 0	;@10C97
	mov	ax, bp	;@10C9D
	add	ax, 6	;@10C9F
	mov	word ptr es:[bp+4], ax	;@10CA2
	mov	ax, word ptr es:[bp]	;@10CA6
	and	ax, ax	;@10CAA
	jne	@@1	;@10CAC
	ret	;@10CAE

; LIST_WRITE_LINE: end the listing line built at [LIST_LINE_START] (trailing blanks off, tabs for blanks
; when they line up) and keep it in the output buffer.
LIST_WRITE_LINE:	push	si	;@10CAF
	mov	si, word ptr ds:[LIST_LINE_START]	;@10CB0
	push	es	;@10CB4
	pop	ds	;@10CB5
	mov	cx, di	;@10CB6
	mov	di, si	;@10CB8
	sub	cx, si	;@10CBA
	xor	dx, dx	;@10CBC
	xor	bx, bx	;@10CBE
	jcxz	@@4	;@10CC0
@@1:	test	bl, 7	;@10CC2
	jne	@@2	;@10CC5
	and	dx, dx	;@10CC7
	je	@@2	;@10CC9
	mov	al, 9	;@10CCB
	stosb	;@10CCD
	xor	dx, dx	;@10CCE
@@2:	inc	bx	;@10CD0
	lodsb	;@10CD1
	cmp	al, 20h	;@10CD2
	je	@@3	;@10CD4
	push	cx	;@10CD6
	push	ax	;@10CD7
	mov	cx, dx	;@10CD8
	mov	al, 20h	;@10CDA
	rep stosb	;@10CDC
	pop	ax	;@10CDE
	pop	cx	;@10CDF
	xor	dx, dx	;@10CE0
	stosb	;@10CE2
	loop	@@1	;@10CE3
	jmp	short @@4	;@10CE5
@@3:	inc	dx	;@10CE7
	loop	@@1	;@10CE8
@@4:	pop	si	;@10CEA
	push	ss	;@10CEB
	pop	ds	;@10CEC
	mov	ax, 0A0Dh	;@10CED
	stosw	;@10CF0

; LIST_SET_OUT_POS: LIST_OUT_POS := DI, the new end of the text in the listing's output buffer
; (the end of LIST_WRITE_LINE; also after LIST_FORM_FEED's form feed). (formerly SET_TITLE_END).
LIST_SET_OUT_POS:	mov	word ptr ds:[LIST_OUT_POS], di	;@10CF1
	ret	;@10CF5

; LIST_ROOM, LIST_ROOM_FLUSH, LIST_FLUSH: ES:DI = where the next CX bytes go in the listing's
; output buffer (LIST_OUT_POS). When they do not fit, the buffered text is written to the file
; first, in whole 4 KB pieces when there is that much. LIST_ROOM counts 2 more for the CR LF and
; marks DI as the start of a new line (LIST_LINE_START). LIST_FLUSH writes the whole buffer. Fatal
; 7 on a write error.
LIST_ROOM:	add	cx, 2	;@10CF6
	call	LIST_ROOM_FLUSH	;@10CF9
	mov	word ptr ds:[LIST_LINE_START], di	;@10CFC
	ret	;@10D00
LIST_ROOM_FLUSH:	les	di, dword ptr ds:[LIST_OUT_POS]	;@10D01
	add	cx, di	;@10D05
	cmp	cx, word ptr ds:[LIST_BUFFER_BYTES]	;@10D07
	ja	@@1	;@10D0B
	ret	;@10D0D
@@1:	mov	ax, word ptr ds:[LIST_OUT_POS]	;@10D0E
	and	ax, 0F000h	;@10D11
	je	LIST_FLUSH	;@10D14
	mov	cx, ax	;@10D16
	mov	ax, word ptr ds:[LIST_OUT_POS+2]	;@10D18
	xor	dx, dx	;@10D1B
	mov	bx, word ptr ds:[LIST_FILE_HANDLE]	;@10D1D
	push	cx	;@10D21
	push	cs	;@10D22
	call	DOS_WRITE	;@10D23
	pop	si	;@10D26
	jb	@@2	;@10D27
	xor	di, di	;@10D29
	mov	cx, word ptr ds:[LIST_OUT_POS]	;@10D2B
	sub	cx, si	;@10D2F
	mov	ds, word ptr ds:[LIST_OUT_POS+2]	;@10D31
	push	ds	;@10D35
	pop	es	;@10D36
	shr	cx, 1	;@10D37
	rep movsw	;@10D39
	rcl	cx, 1	;@10D3B
	rep movsb	;@10D3D
	push	ss	;@10D3F
	pop	ds	;@10D40
	mov	word ptr ds:[LIST_OUT_POS], di	;@10D41
	ret	;@10D45
@@2:	jmp	FATAL_LIST_WRITE	;@10D46
LIST_FLUSH:	mov	cx, word ptr ds:[LIST_OUT_POS]	;@10D49
	mov	ax, word ptr ds:[LIST_OUT_POS+2]	;@10D4D
	xor	dx, dx	;@10D50
	mov	bx, word ptr ds:[LIST_FILE_HANDLE]	;@10D52
	push	cs	;@10D56
	call	DOS_WRITE	;@10D57
	jb	@@1	;@10D5A
	mov	es, word ptr ds:[LIST_OUT_POS+2]	;@10D5C
	xor	di, di	;@10D60
	mov	word ptr ds:[LIST_OUT_POS], di	;@10D62
	ret	;@10D66
@@1:	jmp	FATAL_LIST_WRITE	;@10D67

; PUT_DECIMAL, PUT_DIGIT, PUT_DECIMAL_99: CX in decimal at ES:DI, without leading zeros (or the
; two digits of a number to 99).
PUT_DECIMAL:	push	ax	;@10D6A
	push	si	;@10D6B
	mov	ah, 30h	;@10D6C
	mov	si, 2710h	;@10D6E
	call	PUT_DIGIT	;@10D71
	mov	si, 3E8h	;@10D74
	call	PUT_DIGIT	;@10D77
	mov	si, 64h	;@10D7A
	call	PUT_DIGIT	;@10D7D
	mov	si, 0Ah	;@10D80
	call	PUT_DIGIT	;@10D83
	mov	si, 1	;@10D86
	mov	ah, 0FFh	;@10D89
	call	PUT_DIGIT	;@10D8B
	pop	si	;@10D8E
	pop	ax	;@10D8F
	ret	;@10D90
PUT_DIGIT:	mov	al, 2Fh	;@10D91
@@1:	inc	al	;@10D93
	sub	cx, si	;@10D95
	jae	@@1	;@10D97
	add	cx, si	;@10D99
	cmp	al, ah	;@10D9B
	je	@@2	;@10D9D
	mov	ah, 0FFh	;@10D9F
	stosb	;@10DA1
@@2:	ret	;@10DA2
PUT_DECIMAL_99:	push	ax	;@10DA3
	push	si	;@10DA4
	mov	ah, 30h	;@10DA5
	cmp	cl, 63h	;@10DA7
	ja	@@1	;@10DAA
	mov	ch, 0	;@10DAC
	mov	ah, 0FFh	;@10DAE
	mov	si, 0Ah	;@10DB0
	call	PUT_DIGIT	;@10DB3
	mov	si, 1	;@10DB6
	call	PUT_DIGIT	;@10DB9
@@1:	pop	si	;@10DBC
	pop	ax	;@10DBD
	ret	;@10DBE

; PUT_HEX_NZ: see the comment at PUT_HEX, below.
PUT_HEX_NZ:	add	si, cx	;@10DBF
	dec	si	;@10DC1
	std	;@10DC2
@@1:	lodsb	;@10DC3
	or	al, al	;@10DC4
	loope	@@1	;@10DC6
	inc	cx	;@10DC8
	inc	si	;@10DC9
	jmp	short PUT_HEX_BYTE	;@10DCA

; PUT_HEX, PUT_HEX_NZ: the CX bytes at SI in hex, most significant first (PUT_HEX_NZ: without
; leading zero bytes).
PUT_HEX:	add	si, cx	;@10DCC
	dec	si	;@10DCE

; PUT_HEX_BACKWARD, PUT_HEX_BYTE: CX bytes as hex digits at ES:DI, from the byte at SI downward
; (the bytes of a number, most significant first). PUT_HEX_BACKWARD sets the direction flag, and
; PUT_HEX_BYTE is entered with it set already (PUT_HEX_NZ). The direction flag is clear on return.
PUT_HEX_BACKWARD:	std	;@10DCF
PUT_HEX_BYTE:	lodsb	;@10DD0
	cld	;@10DD1
	push	ax	;@10DD2
	shr	al, 1	;@10DD3
	shr	al, 1	;@10DD5
	shr	al, 1	;@10DD7
	shr	al, 1	;@10DD9
	call	@@1	;@10DDB
	pop	ax	;@10DDE
	call	@@1	;@10DDF
	loop	PUT_HEX_BACKWARD	;@10DE2
	ret	;@10DE4
@@1:	and	al, 0Fh	;@10DE5
	cmp	al, 0Ah	;@10DE7
	jae	@@2	;@10DE9
	add	al, 30h	;@10DEB
	stosb	;@10DED
	ret	;@10DEE
@@2:	add	al, 37h	;@10DEF
	stosb	;@10DF1
	ret	;@10DF2

; NEW_XREF_ENTRY, XREF_ADD: a cross-reference entry for the symbol BX (one paragraph from a pool
; of up to 100h paragraphs; ES:BP = it), holding the source, the source line and the listing
; line. XREF_ADD makes it the symbol's node in the name-ordered tree (XREF_TREE_ROOT), or appends
; it to the chain of the symbol's existing node. A use of a symbol marked by %NOCREF (node flag 2)
; is freed instead.
NEW_XREF_ENTRY:	cmp	word ptr ds:[XREF_POOL_LEFT], 0	;@10DF3
	jne	@@1	;@10DF8
	mov	ax, 1	;@10DFA
	mov	cx, 100h	;@10DFD
	push	cs	;@10E00
	call	ALLOC_BLOCK	;@10E01
	mov	word ptr ds:[XREF_POOL_NEXT], ax	;@10E04
	mov	word ptr ds:[XREF_POOL_LEFT], cx	;@10E07
@@1:	mov	ax, word ptr ds:[XREF_POOL_NEXT]	;@10E0B
	push	cs	;@10E0E
	call	HANDLE_ADDRESS	;@10E0F
	mov	ax, 1	;@10E12
	add	word ptr ds:[XREF_POOL_NEXT], ax	;@10E15
	sub	word ptr ds:[XREF_POOL_LEFT], ax	;@10E19
	xor	ax, ax	;@10E1D
	mov	di, bp	;@10E1F
	add	di, ax	;@10E21
	stosw	;@10E23
	stosw	;@10E24
	stosw	;@10E25
	stosw	;@10E26
	mov	word ptr es:[bp+8], bx	;@10E27
	mov	ax, word ptr ds:[LIST_LINE_NUMBER]	;@10E2B
	mov	word ptr es:[bp+0Eh], ax	;@10E2E
	mov	ax, word ptr ds:[LINE_SOURCE]	;@10E32
	mov	word ptr es:[bp+0Ah], ax	;@10E35
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@10E39
	mov	word ptr es:[bp+0Ch], ax	;@10E3C
	ret	;@10E40
XREF_ADD:	push	cs	;@10E41
	call	ADDRESS_HANDLE	;@10E42
	mov	bx, ax	;@10E45
	mov	cx, word ptr ds:[XREF_TREE_ROOT]	;@10E47
	jcxz	@@9	;@10E4B
@@1:	mov	dx, word ptr es:[bp+8]	;@10E4D
	mov	si, word ptr es:[bp+6]	;@10E51
	push	es	;@10E55
	push	bp	;@10E56
	mov	ax, cx	;@10E57
	push	cs	;@10E59
	call	HANDLE_ADDRESS	;@10E5A
	mov	ax, word ptr es:[bp+8]	;@10E5D
	cmp	ax, dx	;@10E61
	je	@@5	;@10E63
	push	es	;@10E65
	push	bp	;@10E66
	push	bx	;@10E67
	call	COMPARE_SYMBOL_NAMES	;@10E68
	pop	bx	;@10E6B
	pop	bp	;@10E6C
	pop	es	;@10E6D
	ja	@@3	;@10E6E
	mov	cx, word ptr es:[bp]	;@10E70
	jcxz	@@2	;@10E74
	pop	bp	;@10E76
	pop	es	;@10E77
	jmp	@@1	;@10E78
@@2:	pop	ax	;@10E7A
	pop	ax	;@10E7B
	mov	word ptr es:[bp], bx	;@10E7C
	ret	;@10E80
@@3:	mov	cx, word ptr es:[bp+2]	;@10E81
	jcxz	@@4	;@10E85
	pop	bp	;@10E87
	pop	es	;@10E88
	jmp	@@1	;@10E89
@@4:	pop	ax	;@10E8B
	pop	ax	;@10E8C
	mov	word ptr es:[bp+2], bx	;@10E8D
	ret	;@10E91
@@5:	pop	ax	;@10E92
	pop	ax	;@10E93
	test	byte ptr es:[bp+6], 2	;@10E94
	jne	@@8	;@10E99
	and	si, 2	;@10E9B
	or	word ptr es:[bp+6], si	;@10E9E
@@6:	mov	cx, word ptr es:[bp+4]	;@10EA2
	jcxz	@@7	;@10EA6
	mov	ax, cx	;@10EA8
	push	cs	;@10EAA
	call	HANDLE_ADDRESS	;@10EAB
	jmp	@@6	;@10EAE
@@7:	mov	word ptr es:[bp+4], bx	;@10EB0
	ret	;@10EB4
@@8:	test	si, 1	;@10EB5
	jne	@@6	;@10EB9
	mov	ax, bx	;@10EBB
	mov	dx, 1	;@10EBD
	push	cs	;@10EC0
	call	FREE_BLOCK	;@10EC1
	ret	;@10EC4
@@9:	mov	word ptr ds:[XREF_TREE_ROOT], bx	;@10EC5
	ret	;@10EC9

; COMPARE_SYMBOL_NAMES: the names of the symbols AX and DX compared (for sorting).
COMPARE_SYMBOL_NAMES:	push	cs	;@10ECA
	call	HANDLE_ADDRESS	;@10ECB
	call	far ptr FAR_SYMBOL_NAME	;@10ECE
	push	es	;@10ED3
	mov	si, di	;@10ED4
	mov	bx, cx	;@10ED6
	mov	ax, dx	;@10ED8
	push	cs	;@10EDA
	call	HANDLE_ADDRESS	;@10EDB
	call	far ptr FAR_SYMBOL_NAME	;@10EDE
	pop	ds	;@10EE3
	cmp	cx, bx	;@10EE4
	mov	bh, cl	;@10EE6
	jb	@@1	;@10EE8
	mov	cl, bl	;@10EEA
@@1:	repe cmpsb	;@10EEC
	je	@@2	;@10EEE
	push	ss	;@10EF0
	pop	ds	;@10EF1
	ret	;@10EF2
@@2:	cmp	bl, bh	;@10EF3
	push	ss	;@10EF5
	pop	ds	;@10EF6
	ret	;@10EF7

; NOTE_ALL_SYMBOL_NAMES: XREF_NOTE_NAME for every symbol (FOR_EACH_SYMBOL, with SI the near stub
; at CS:8Eh in TASMX1 that calls it), so that every symbol is in the cross-reference tree before
; LIST_SYMBOLS takes them out in name order. 8Eh is that code offset; the stub is unlabelled, so
; the number stays. (formerly FATAL_XREF_WRITE).
NOTE_ALL_SYMBOL_NAMES:	mov	si, 8Eh	;@10EF8
	call	far ptr FAR_FOR_EACH_SYMBOL	;@10EFB
	ret	;@10F00

; XREF_NOTE_NAME: put the symbol AX in the cross-reference tree, as a name-only entry (flag 4),
; when it has no node there yet (otherwise the entry is freed again). Not for .TYPE, undefined
; symbols, registers or names beginning with a digit. Called for every symbol before the symbol
; table is listed (NOTE_ALL_SYMBOL_NAMES), so the tree holds all of them in name order.
XREF_NOTE_NAME:	cmp	ax, word ptr ds:[KW_DOT_TYPE]	;@10F01
	je	@@2	;@10F05
	mov	bx, ax	;@10F07
	call	far ptr FAR_SYMBOL_KIND	;@10F09
	and	al, 3Fh	;@10F0E
	je	@@2	;@10F10
	test	al, 20h	;@10F12
	jne	@@1	;@10F14
	cmp	al, 0Bh	;@10F16
	je	@@2	;@10F18
	cmp	al, 7	;@10F1A
	je	@@2	;@10F1C
@@1:	call	NEW_XREF_ENTRY	;@10F1E
	mov	byte ptr es:[bp+6], 4	;@10F21
	call	@@3	;@10F26
@@2:	retf	;@10F29
@@3:	push	cs	;@10F2A
	call	ADDRESS_HANDLE	;@10F2B
	mov	bx, ax	;@10F2E
	mov	cx, word ptr ds:[XREF_TREE_ROOT]	;@10F30
	jcxz	@@9	;@10F34
@@4:	mov	dx, word ptr es:[bp+8]	;@10F36
	push	es	;@10F3A
	push	bp	;@10F3B
	mov	ax, cx	;@10F3C
	push	cs	;@10F3E
	call	HANDLE_ADDRESS	;@10F3F
	mov	ax, word ptr es:[bp+8]	;@10F42
	cmp	ax, dx	;@10F46
	je	@@8	;@10F48
	push	es	;@10F4A
	push	bp	;@10F4B
	push	bx	;@10F4C
	call	COMPARE_SYMBOL_NAMES	;@10F4D
	pop	bx	;@10F50
	pop	bp	;@10F51
	pop	es	;@10F52
	ja	@@6	;@10F53
	mov	cx, word ptr es:[bp]	;@10F55
	jcxz	@@5	;@10F59
	pop	bp	;@10F5B
	pop	es	;@10F5C
	jmp	@@4	;@10F5D
@@5:	pop	ax	;@10F5F
	pop	ax	;@10F60
	mov	word ptr es:[bp], bx	;@10F61
	ret	;@10F65
@@6:	mov	cx, word ptr es:[bp+2]	;@10F66
	jcxz	@@7	;@10F6A
	pop	bp	;@10F6C
	pop	es	;@10F6D
	jmp	@@4	;@10F6E
@@7:	pop	ax	;@10F70
	pop	ax	;@10F71
	mov	word ptr es:[bp+2], bx	;@10F72
	ret	;@10F76
@@8:	pop	ax	;@10F77
	pop	ax	;@10F78
	mov	ax, bx	;@10F79
	mov	dx, 1	;@10F7B
	push	cs	;@10F7E
	call	FREE_BLOCK	;@10F7F
	ret	;@10F82
@@9:	mov	word ptr ds:[XREF_TREE_ROOT], bx	;@10F83
	ret	;@10F87

; LIST_SYMBOLS: the symbol table. The symbols (all but .TYPE, undefined symbols, registers and
; names beginning with a digit) are put in the cross-reference tree (NOTE_ALL_SYMBOL_NAMES) and
; taken out in name order into the sorted list (SORTED_SYMBOLS). Each gets its line in the "Symbol
; Name" table (SYMTAB_SYMBOL_LINE, which leaves out symbols by %CREFREF and %CREFUREF, and kinds
; with their own tables). Then, through SYMTAB_SECTIONS, come the "Macro Name", "Structure Name",
; "Record Name" and "Groups & Segments" tables, each with its heading only when it has a symbol.
LIST_SYMBOLS:	call	NOTE_ALL_SYMBOL_NAMES	;@10F88
	call	HEADING_SYMBOLS	;@10F8B
	call	SYMTAB_START	;@10F8E
	call	@@11	;@10F91
	jcxz	@@2	;@10F94
	mov	word ptr ds:[SORTED_SYMBOLS], cx	;@10F96
	mov	word ptr ds:[SORTED_SYMBOLS_TAIL], cx	;@10F9A
	call	SYMTAB_SYMBOL_LINE	;@10F9E
@@1:	call	@@11	;@10FA1
	jcxz	@@2	;@10FA4
	mov	ax, word ptr ds:[SORTED_SYMBOLS_TAIL]	;@10FA6
	push	cs	;@10FA9
	call	HANDLE_ADDRESS	;@10FAA
	mov	word ptr es:[bp], cx	;@10FAD
	mov	word ptr ds:[SORTED_SYMBOLS_TAIL], cx	;@10FB1
	call	SYMTAB_SYMBOL_LINE	;@10FB5
	jmp	@@1	;@10FB8
@@2:	mov	word ptr ds:[SYMTAB_SECTION_PTR], 3E4h	;@10FBA
@@3:	cmp	word ptr ds:[SYMTAB_SECTION_PTR], 3FCh	;@10FC0
	je	@@6	;@10FC6
	mov	cx, word ptr ds:[SORTED_SYMBOLS]	;@10FC8
	mov	byte ptr ds:[TABLE_HEADING_PENDING], 1	;@10FCC
@@4:	jcxz	@@10	;@10FD1
	mov	ax, cx	;@10FD3
	push	cs	;@10FD5
	call	HANDLE_ADDRESS	;@10FD6
	push	es	;@10FD9
	push	bp	;@10FDA
	mov	word ptr ds:[SYMTAB_ENTRY], cx	;@10FDB
	mov	word ptr ds:[SORTED_SYMBOLS_TAIL], cx	;@10FDF
	mov	ax, word ptr es:[bp+8]	;@10FE3
	mov	word ptr ds:[SYMTAB_SYMBOL], ax	;@10FE7
	call	far ptr FAR_SYMBOL_KIND	;@10FEA
	mov	word ptr ds:[SYMTAB_SYMBOL_INFO], di	;@10FEF
	mov	byte ptr ds:[SYMTAB_SYMBOL_KIND], al	;@10FF3
	test	al, 20h	;@10FF6
	jne	@@5	;@10FF8
	mov	bx, word ptr ds:[SYMTAB_SECTION_PTR]	;@10FFA
	mov	ah, byte ptr [bx]	;@10FFE
	and	al, 1Fh	;@11000
	cmp	al, ah	;@11002
	je	@@8	;@11004
	cmp	ah, 6	;@11006
	je	@@7	;@11009
@@5:	pop	bp	;@1100B
	pop	es	;@1100C
	mov	cx, word ptr es:[bp]	;@1100D
	jmp	@@4	;@11011
@@6:	ret	;@11013
@@7:	cmp	al, 5	;@11014
	jne	@@5	;@11016
@@8:	cmp	byte ptr ds:[TABLE_HEADING_PENDING], 0	;@11018
	je	@@9	;@1101D
	mov	byte ptr ds:[TABLE_HEADING_PENDING], 0	;@1101F
	mov	bx, word ptr ds:[SYMTAB_SECTION_PTR]	;@11024
	call	word ptr [bx+2]	;@11028
	call	SYMTAB_START	;@1102B
@@9:	mov	bx, word ptr ds:[SYMTAB_SECTION_PTR]	;@1102E
	call	word ptr [bx+4]	;@11032
	jmp	@@5	;@11035
@@10:	add	word ptr ds:[SYMTAB_SECTION_PTR], 6	;@11037
	jmp	@@3	;@1103C
@@11:	mov	ax, word ptr ds:[XREF_TREE_PARENT]	;@1103E
	or	ax, ax	;@11041
	je	@@15	;@11043
	push	cs	;@11045
	call	HANDLE_ADDRESS	;@11046
	mov	cx, word ptr es:[bp+2]	;@11049
	jcxz	@@15	;@1104D
@@12:	mov	dx, es	;@1104F
	mov	di, bp	;@11051
	mov	ax, cx	;@11053
	push	cs	;@11055
	call	HANDLE_ADDRESS	;@11056
	mov	cx, word ptr es:[bp+2]	;@11059
	jcxz	@@13	;@1105D
	jmp	@@12	;@1105F
@@13:	mov	bx, word ptr es:[bp]	;@11061
	push	cs	;@11065
	call	ADDRESS_HANDLE	;@11066
	mov	cx, ax	;@11069
	mov	es, dx	;@1106B
	mov	word ptr es:[di+2], bx	;@1106D
	mov	bp, di	;@11071
	push	cs	;@11073
	call	ADDRESS_HANDLE	;@11074
	mov	word ptr ds:[XREF_TREE_PARENT], ax	;@11077
@@14:	mov	word ptr ds:[SYMTAB_ENTRY], cx	;@1107A
	ret	;@1107E
@@15:	mov	cx, word ptr ds:[XREF_TREE_ROOT]	;@1107F
	jcxz	@@14	;@11083
	mov	ax, cx	;@11085
	push	cs	;@11087
	call	HANDLE_ADDRESS	;@11088
	mov	cx, word ptr es:[bp+2]	;@1108B
	or	cx, cx	;@1108F
	jne	@@12	;@11091
	mov	cx, ax	;@11093
	mov	ax, word ptr es:[bp]	;@11095
	mov	word ptr ds:[XREF_TREE_ROOT], ax	;@11099
	mov	word ptr ds:[XREF_TREE_PARENT], ax	;@1109C
	jmp	@@14	;@1109F

; LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE: go on at SYMTAB_FINISH_LINE: a jump island placed after LIST_SYMBOLS.
LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE:	jmp	SYMTAB_FINISH_LINE	;@110A1

; SYMTAB_STRUCTURE_LINE, SYMTAB_RECORD_LINE, SYMTAB_SEGMENT_LINE: the symbol table's lines for a
; structure, a record, and a segment or group (the table at 3E4h, SYMTAB_SECTIONS: kind, heading,
; writer).
SYMTAB_SEGMENT_LINE:	mov	al, byte ptr ds:[SYMTAB_SYMBOL_KIND]	;@110A4
	and	al, 1Fh	;@110A7
	cmp	al, 6	;@110A9
	je	@@16	;@110AB
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@110AD
	push	cs	;@110B0
	call	HANDLE_ADDRESS	;@110B1
	call	far ptr FAR_SEGMENT_FIELDS	;@110B4
	or	bx, bx	;@110B9
	jne	@@17	;@110BB
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@110BD
	push	cs	;@110C0
	call	HANDLE_ADDRESS	;@110C1
	call	@@24	;@110C4
	jmp	SYMTAB_FINISH_LINE	;@110C7
@@16:	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@110CA
	mov	word ptr ds:[SYMTAB_GROUP], ax	;@110CD
	mov	bx, LIST_CODE_FIELD	;@110D0
	mov	si, 4BEh	;@110D3
	call	PUT_HEADING	;@110D6
	call	SYMTAB_FINISH_LINE	;@110D9
	call	@@18	;@110DC
@@17:	ret	;@110DF
@@18:	mov	cx, word ptr ds:[SORTED_SYMBOLS]	;@110E0
@@19:	jcxz	@@23	;@110E4
	mov	ax, cx	;@110E6
	push	cs	;@110E8
	call	HANDLE_ADDRESS	;@110E9
	mov	word ptr ds:[SYMTAB_ENTRY], cx	;@110EC
	mov	ax, word ptr es:[bp+8]	;@110F0
	mov	word ptr ds:[SYMTAB_SYMBOL], ax	;@110F4
	push	es	;@110F7
	push	bp	;@110F8
	call	far ptr FAR_SYMBOL_KIND	;@110F9
	pop	bp	;@110FE
	pop	es	;@110FF
	test	al, 20h	;@11100
	jne	@@20	;@11102
	and	al, 1Fh	;@11104
	cmp	al, 5	;@11106
	je	@@21	;@11108
@@20:	mov	cx, word ptr es:[bp]	;@1110A
	jmp	@@19	;@1110E
@@21:	push	es	;@11110
	push	bp	;@11111
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@11112
	push	cs	;@11115
	call	HANDLE_ADDRESS	;@11116
	call	far ptr FAR_SEGMENT_FIELDS	;@11119
	cmp	bx, word ptr ds:[SYMTAB_GROUP]	;@1111E
	jne	@@22	;@11122
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@11124
	push	cs	;@11127
	call	HANDLE_ADDRESS	;@11128
	mov	ax, 2	;@1112B
	push	es	;@1112E
	push	bp	;@1112F
	call	SYMTAB_NAME	;@11130
	pop	bp	;@11133
	pop	es	;@11134
	call	@@24	;@11135
	call	SYMTAB_XREF_FIELD	;@11138
@@22:	pop	bp	;@1113B
	pop	es	;@1113C
	jmp	@@20	;@1113D
@@23:	ret	;@1113F
@@24:	call	far ptr FAR_SEGMENT_LOCATION	;@11140
	mov	word ptr ds:[LIST_VALUE], ax	;@11145
	mov	word ptr ds:[LIST_VALUE+2], dx	;@11148
	call	far ptr FAR_SEGMENT_FIELDS	;@1114C
	mov	word ptr ds:[SYMTAB_SEGMENT_ATTRS], cx	;@11151
	push	di	;@11155
	push	ax	;@11156
	mov	bx, LIST_CODE_FIELD	;@11157
	call	BUFFER_POINTER	;@1115A
	test	word ptr ds:[SYMTAB_SEGMENT_ATTRS], 2	;@1115D
	je	@@25	;@11163
	mov	si, 46Fh	;@11165
	call	COPY_STRING	;@11168
	call	SYMTAB_HEX_VALUE	;@1116B
	mov	si, 489h	;@1116E
	call	COPY_STRING	;@11171
	pop	cx	;@11174
	pop	ax	;@11175
	jcxz	@@28	;@11176
	call	COPY_NAME_TO_LINE	;@11178
	jmp	short @@28	;@1117B
@@25:	test	word ptr ds:[SYMTAB_SEGMENT_ATTRS], 1	;@1117D
	mov	si, 465h	;@11183
	je	@@26	;@11186
	mov	si, 46Ah	;@11188
@@26:	call	COPY_STRING	;@1118B
	call	SYMTAB_HEX_VALUE	;@1118E
	mov	cl, 4	;@11191
	mov	si, word ptr ds:[SYMTAB_SEGMENT_ATTRS]	;@11193
	and	si, 0E0h	;@11197
	push	si	;@1119B
	shr	si, cl	;@1119C
	add	si, 3FCh	;@1119E
	mov	si, word ptr [si]	;@111A2
	call	COPY_STRING	;@111A4
	pop	cx	;@111A7
	pop	ax	;@111A8
	jcxz	@@27	;@111A9
	mov	si, word ptr ds:[SYMTAB_SEGMENT_ATTRS]	;@111AB
	and	si, 1Ch	;@111AF
	shr	si, 1	;@111B2
	add	si, 408h	;@111B4
	mov	si, word ptr [si]	;@111B8
	call	COPY_STRING	;@111BA
	pop	cx	;@111BD
	jcxz	@@28	;@111BE
	call	COPY_NAME_TO_LINE	;@111C0
	jmp	short @@28	;@111C3
@@27:	pop	si	;@111C5
	mov	word ptr ds:[LIST_VALUE], ax	;@111C6
	mov	word ptr ds:[LIST_VALUE+2], cx	;@111C9
	call	SYMTAB_HEX_VALUE	;@111CD
@@28:	jmp	BUFFER_SET_LENGTH	;@111D0

; SYMTAB_STRUCTURE_LINE: see the comment at SYMTAB_SEGMENT_LINE, above.
SYMTAB_STRUCTURE_LINE:	call	SYMTAB_FINISH_LINE	;@111D3
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@111D6
	push	cs	;@111D9
	call	HANDLE_ADDRESS	;@111DA
	mov	si, 82h	;@111DD
	call	far ptr FAR_FOR_EACH_STRUC_MEMBER	;@111E0
	ret	;@111E5

; SYMTAB_VALUE_LINE: a structure member's line in the symbol table (for FAR_FOR_EACH_STRUC_MEMBER,
; through the stub at CODE0:82h). It writes the member ES's name indented one column, its type
; (BL), its offset DX:AX in hex and, for a Struct type, the name of the structure CX. Far.
SYMTAB_VALUE_LINE:	mov	word ptr ds:[LIST_VALUE], ax	;@111E6
	mov	word ptr ds:[LIST_VALUE+2], dx	;@111E9
	mov	byte ptr ds:[SYMTAB_SYMBOL_KIND], bl	;@111ED
	mov	word ptr ds:[SYMTAB_SYMBOL_INFO], cx	;@111F1
	mov	ax, 1	;@111F5
	call	SYMTAB_NAME	;@111F8
	mov	bx, LIST_CODE_FIELD	;@111FB
	call	BUFFER_POINTER	;@111FE
	call	SYMTAB_TYPE_NAME	;@11201
	call	SYMTAB_HEX_VALUE	;@11204
	call	SYMTAB_STRUC_NAME	;@11207
	call	BUFFER_ADVANCE	;@1120A
	call	SYMTAB_LINE_OUT	;@1120D
	retf	;@11210

; SYMTAB_RECORD_LINE: see the comment at SYMTAB_SEGMENT_LINE, above.
SYMTAB_RECORD_LINE:	call	SYMTAB_FINISH_LINE	;@11211
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@11214
	push	cs	;@11217
	call	HANDLE_ADDRESS	;@11218
	mov	si, 88h	;@1121B
	call	far ptr FAR_FOR_EACH_RECORD_FIELD	;@1121E
	ret	;@11223

; SYMTAB_FIELD_LINE: a record field's line in the symbol table: its width and shift as hex.
SYMTAB_FIELD_LINE:	mov	word ptr ds:[LIST_VALUE], cx	;@11224
	mov	ax, 1	;@11228
	call	SYMTAB_NAME	;@1122B
	mov	bx, LIST_CODE_FIELD	;@1122E
	call	BUFFER_POINTER	;@11231
	mov	si, LIST_VALUE	;@11234
	mov	cx, 1	;@11237
	call	PUT_HEX	;@1123A
	mov	al, 20h	;@1123D
	mov	cx, 4	;@1123F
	rep stosb	;@11242
	mov	cx, 1	;@11244
	mov	si, 3991h	;@11247
	call	PUT_HEX	;@1124A
	call	BUFFER_ADVANCE	;@1124D
	call	SYMTAB_LINE_OUT	;@11250
	retf	;@11253

; SYMTAB_SYMBOL_LINE: the "Symbol Name" table's line for the sorted list entry CX (ES:BP = it), for
; LIST_SYMBOLS. It writes no line under %CREFUREF (LISTING_FLAGS 100h) when the entry has a
; chained entry after it ([ES:BP+4]), nor under %CREFREF (200h) when it has none. For a label it
; writes its type, its segment, its location (or "---- Extern ") and a Struct type's name. For
; other kinds it writes the type and value columns through SYMTAB_VALUE_WRITERS, and writes no
; line for kinds without a writer (among them macros, structures, records, segments and groups,
; which have tables of their own, and structure members and record fields, listed under theirs).
; The line is then finished (SYMTAB_FINISH_LINE). (formerly XREF_WANTED).
SYMTAB_SYMBOL_LINE:	mov	ax, cx	;@11254
	push	cs	;@11256
	call	HANDLE_ADDRESS	;@11257
	mov	ax, word ptr ds:[LISTING_FLAGS]	;@1125A
	cmp	word ptr es:[bp+4], 0	;@1125D
	je	@@1	;@11262
	test	ax, 100h	;@11264
	je	@@2	;@11267
	ret	;@11269
@@1:	test	ax, 200h	;@1126A
	jne	@@3	;@1126D
@@2:	mov	ax, word ptr es:[bp+8]	;@1126F
	mov	word ptr ds:[SYMTAB_SYMBOL], ax	;@11273
	call	far ptr FAR_SYMBOL_KIND	;@11276
	mov	byte ptr ds:[SYMTAB_SYMBOL_KIND], al	;@1127B
	test	al, 20h	;@1127E
	jne	@@4	;@11280
	and	al, 1Fh	;@11282
	mov	ah, 0	;@11284
	mov	si, SYMTAB_VALUE_WRITERS	;@11286
	add	si, ax	;@11289
	add	si, ax	;@1128B
	mov	bx, LIST_CODE_FIELD	;@1128D
	call	BUFFER_POINTER	;@11290
	cmp	word ptr [si], 0	;@11293
	je	@@3	;@11296
	call	word ptr [si]	;@11298
	jmp	short SYMTAB_FINISH_LINE	;@1129A
@@3:	ret	;@1129C
@@4:	mov	word ptr ds:[SYMTAB_SYMBOL_INFO], di	;@1129D
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@112A1
	push	cs	;@112A4
	call	HANDLE_ADDRESS	;@112A5
	call	far ptr FAR_LABEL_LOCATION	;@112A8
	mov	word ptr ds:[LIST_VALUE], ax	;@112AD
	mov	word ptr ds:[LIST_VALUE+2], dx	;@112B0
	mov	word ptr ds:[SYMTAB_SYMBOL_SEGMENT], di	;@112B4
	mov	bx, LIST_CODE_FIELD	;@112B8
	call	BUFFER_POINTER	;@112BB
	call	SYMTAB_TYPE_NAME	;@112BE
	call	SYMTAB_SEGMENT	;@112C1
	test	byte ptr ds:[SYMTAB_SYMBOL_KIND], 10h	;@112C4
	je	@@5	;@112C9
	mov	si, 580h	;@112CB
	call	COPY_STRING	;@112CE
	jmp	short @@6	;@112D1
@@5:	call	SYMTAB_HEX_VALUE	;@112D3
@@6:	call	SYMTAB_STRUC_NAME	;@112D6
	call	BUFFER_ADVANCE	;@112D9

; SYMTAB_FINISH_LINE: finish a symbol-table line. It puts the name of the symbol SYMTAB_SYMBOL in
; the name column (SYMTAB_NAME_NO_INDENT) and, when the table has a cross-reference column
; (LISTING_FLAGS 800h), its cross-references there (SYMTAB_XREF_FIELD), then writes the line
; (SYMTAB_LINE_OUT).
SYMTAB_FINISH_LINE:	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@112DC
	push	cs	;@112DF
	call	HANDLE_ADDRESS	;@112E0
	call	SYMTAB_NAME_NO_INDENT	;@112E3

; SYMTAB_XREF_FIELD: the line numbers of a symbol's cross-references, in the table's last column.
SYMTAB_XREF_FIELD:	test	word ptr ds:[LISTING_FLAGS], 800h	;@112E6
	je	@@4	;@112EC
	mov	bx, 3966h	;@112EE
	call	BUFFER_POINTER	;@112F1
@@1:	mov	ax, word ptr ds:[SYMTAB_ENTRY]	;@112F4
	or	ax, ax	;@112F7
	je	@@3	;@112F9
	mov	cx, di	;@112FB
	sub	cx, bp	;@112FD
	sub	cx, -2	;@112FF
	cmp	cx, word ptr [bx+8]	;@11302
	ja	@@3	;@11305
	push	es	;@11307
	push	bp	;@11308
	push	cs	;@11309
	call	HANDLE_ADDRESS	;@1130A
	mov	cx, word ptr es:[bp+0Eh]	;@1130D
	mov	ax, word ptr es:[bp+4]	;@11311
	mov	word ptr ds:[SYMTAB_ENTRY], ax	;@11315
	mov	al, byte ptr es:[bp+6]	;@11318
	pop	bp	;@1131C
	pop	es	;@1131D
	test	al, 4	;@1131E
	jne	@@3	;@11320
	test	al, 1	;@11322
	je	@@2	;@11324
	mov	al, 23h	;@11326
	stosb	;@11328
@@2:	inc	cx	;@11329
	call	PUT_DECIMAL	;@1132A
	mov	ax, 2020h	;@1132D
	stosw	;@11330
	jmp	@@1	;@11331
@@3:	call	BUFFER_SET_LENGTH	;@11333
@@4:	jmp	SYMTAB_LINE_OUT	;@11336

; SYMTAB_HEX_VALUE: the value at LIST_VALUE in hex (four or eight digits) and a blank.
SYMTAB_HEX_VALUE:	mov	si, 3990h	;@11339
	mov	cx, 2	;@1133C
	cmp	word ptr ds:[LIST_VALUE+2], 0	;@1133F
	je	@@1	;@11344
	add	cx, cx	;@11346
@@1:	call	PUT_HEX	;@11348
	mov	al, 20h	;@1134B
	stosb	;@1134D
	ret	;@1134E

; SYMTAB_TYPE_NAME: the name of a symbol's type ([SYMTAB_SYMBOL_KIND]), from the table at 438h.
SYMTAB_TYPE_NAME:	mov	al, byte ptr ds:[SYMTAB_SYMBOL_KIND]	;@1134F
	and	ax, 0Fh	;@11352
	mov	si, SYMTAB_TYPE_NAMES	;@11355
	add	si, ax	;@11358
	add	si, ax	;@1135A
	mov	si, word ptr [si]	;@1135C
	jmp	COPY_STRING	;@1135E

; SYMTAB_STRUC_NAME: after a label's or structure member's type, when that type is Struct (type
; code 0Ah), the name of its structure (SYMTAB_SYMBOL_INFO); nothing for other types. (formerly
; SYMTAB_FIELD_RECORD).
SYMTAB_STRUC_NAME:	mov	al, byte ptr ds:[SYMTAB_SYMBOL_KIND]	;@11361
	and	al, 0Fh	;@11364
	cmp	al, 0Ah	;@11366
	je	@@1	;@11368
	ret	;@1136A
@@1:	mov	cx, word ptr ds:[SYMTAB_SYMBOL_INFO]	;@1136B
	jmp	short COPY_NAME_TO_LINE	;@1136F

; SYMTAB_NAME_NO_INDENT: SYMTAB_NAME with no indent (AX = 0): the symbol ES's name at the start of
; the name column. (formerly SYMTAB_BLANK_NAME).
SYMTAB_NAME_NO_INDENT:	xor	ax, ax	;@11371

; SYMTAB_NAME: the symbol ES:BP's name in the symbol table's name column (LIST_TEXT_FIELD), after
; AX blanks of indent. When its stored name text (FAR_SYMBOL_NAME_TEXT) is at another address than
; its name (FAR_SYMBOL_NAME), that text follows in parentheses.
SYMTAB_NAME:	push	es	;@11373
	push	bp	;@11374
	push	ax	;@11375
	mov	bx, LIST_TEXT_FIELD	;@11376
	call	BUFFER_POINTER	;@11379
	pop	cx	;@1137C
	mov	al, 20h	;@1137D
	rep stosb	;@1137F
	mov	ax, es	;@11381
	pop	bp	;@11383
	pop	es	;@11384
	push	es	;@11385
	push	bp	;@11386
	push	ax	;@11387
	push	di	;@11388
	call	far ptr FAR_SYMBOL_NAME	;@11389
	mov	si, di	;@1138E
	push	es	;@11390
	pop	ds	;@11391
	pop	di	;@11392
	pop	es	;@11393
	mov	bx, si	;@11394
	mov	dx, ds	;@11396
	rep movsb	;@11398
	push	ss	;@1139A
	pop	ds	;@1139B
	pop	bp	;@1139C
	pop	ax	;@1139D
	push	di	;@1139E
	push	es	;@1139F
	mov	es, ax	;@113A0
	push	bx	;@113A2
	push	dx	;@113A3
	call	far ptr FAR_SYMBOL_NAME_TEXT	;@113A4
	pop	dx	;@113A9
	pop	bx	;@113AA
	mov	ax, es	;@113AB
	cmp	ax, dx	;@113AD
	jne	@@1	;@113AF
	cmp	di, bx	;@113B1
	jne	@@1	;@113B3
	pop	es	;@113B5
	pop	di	;@113B6
	jmp	short @@2	;@113B7
@@1:	mov	si, di	;@113B9
	mov	ds, ax	;@113BB
	pop	es	;@113BD
	pop	di	;@113BE
	mov	ax, 2820h	;@113BF
	stosw	;@113C2
	rep movsb	;@113C3
	mov	al, 29h	;@113C5
	stosb	;@113C7
	push	ss	;@113C8
	pop	ds	;@113C9
@@2:	mov	ax, word ptr ds:[LIST_TEXT_FIELD+2]	;@113CA
	push	cs	;@113CD
	call	HANDLE_ADDRESS	;@113CE
	jmp	BUFFER_SET_LENGTH	;@113D1

; COPY_NAME_TO_LINE: the name of the symbol CX copied to ES:DI (a listing line).
COPY_NAME_TO_LINE:	push	bx	;@113D4
	push	es	;@113D5
	push	bp	;@113D6
	push	di	;@113D7
	mov	ax, cx	;@113D8
	push	cs	;@113DA
	call	HANDLE_ADDRESS	;@113DB
	call	far ptr FAR_SYMBOL_NAME	;@113DE
	mov	si, di	;@113E3
	push	es	;@113E5
	pop	ds	;@113E6
	pop	di	;@113E7
	pop	bp	;@113E8
	pop	es	;@113E9
	rep movsb	;@113EA
	push	ss	;@113EC
	pop	ds	;@113ED
	pop	bx	;@113EE
	ret	;@113EF

; SYMTAB_SEGMENT: a symbol's segment and ":", or "----:" when it has none.
SYMTAB_SEGMENT:	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@113F0
	mov	cx, word ptr ds:[SYMTAB_SYMBOL_SEGMENT]	;@113F3
	jcxz	@@2	;@113F7
	cmp	ax, cx	;@113F9
	je	@@2	;@113FB
	call	COPY_NAME_TO_LINE	;@113FD
@@1:	mov	al, 3Ah	;@11400
	stosb	;@11402
	ret	;@11403
@@2:	mov	si, 57Bh	;@11404
	call	COPY_STRING	;@11407
	jmp	@@1	;@1140A

; SYMTAB_NEAR, SYMTAB_ALIAS, SYMTAB_TEXT, SYMTAB_EXTERN, SYMTAB_NUMBER, SYMTAB_NUMBER_2: the
; type and value columns of a symbol-table line, by the symbol's kind: "Near" and its address,
; "Alias" and its target, "Text" and the text macro's text, "Abs ---- Extern", "Number" and
; its value.
SYMTAB_NEAR:	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@1140C
	push	cs	;@1140F
	call	HANDLE_ADDRESS	;@11410
	call	far ptr FAR_LABEL_DEFINED_HERE	;@11413
	mov	word ptr ds:[LIST_VALUE], ax	;@11418
	mov	word ptr ds:[LIST_VALUE+2], dx	;@1141B
	mov	word ptr ds:[SYMTAB_SYMBOL_SEGMENT], di	;@1141F
	mov	bx, LIST_CODE_FIELD	;@11423
	call	BUFFER_POINTER	;@11426
	mov	si, TXT_NEAR	;@11429
	call	COPY_STRING	;@1142C
	call	SYMTAB_SEGMENT	;@1142F
	call	SYMTAB_HEX_VALUE	;@11432
	jmp	BUFFER_ADVANCE	;@11435
SYMTAB_ALIAS:	mov	si, 595h	;@11438
	call	COPY_STRING	;@1143B
	call	BUFFER_ADVANCE	;@1143E
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@11441
	push	cs	;@11444
	call	HANDLE_ADDRESS	;@11445
	call	far ptr FAR_ALIAS_TARGET	;@11448
	push	cs	;@1144D
	call	HANDLE_ADDRESS	;@1144E
	call	far ptr FAR_SYMBOL_NAME	;@11451
	mov	si, di	;@11456
	mov	dx, es	;@11458
	mov	bx, LIST_CODE_FIELD	;@1145A
	call	BUFFER_POINTER	;@1145D
	push	ds	;@11460
	mov	ds, dx	;@11461
	rep movsb	;@11463
	pop	ds	;@11465
	jmp	BUFFER_ADVANCE	;@11466
SYMTAB_TEXT:	mov	si, 58Dh	;@11469
	call	COPY_STRING	;@1146C
	call	BUFFER_ADVANCE	;@1146F
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@11472
	push	cs	;@11475
	call	HANDLE_ADDRESS	;@11476
	call	far ptr FAR_TEXT_MACRO_VALUE	;@11479
	push	cs	;@1147E
	call	SMALL_HANDLE_ADDRESS	;@1147F
	mov	si, di	;@11482
	mov	dx, es	;@11484
	mov	bx, LIST_CODE_FIELD	;@11486
	call	BUFFER_POINTER	;@11489
	push	ds	;@1148C
	mov	ds, dx	;@1148D
	rep movsb	;@1148F
	pop	ds	;@11491
	mov	al, 20h	;@11492
	stosb	;@11494
	call	BUFFER_ADVANCE	;@11495
	ret	;@11498
SYMTAB_EXTERN:	mov	si, 59Dh	;@11499
	call	COPY_STRING	;@1149C
	mov	si, 580h	;@1149F
	call	COPY_STRING	;@114A2
	call	BUFFER_ADVANCE	;@114A5
	ret	;@114A8
SYMTAB_NUMBER:	mov	si, 5FDh	;@114A9
	call	COPY_STRING	;@114AC
	call	BUFFER_ADVANCE	;@114AF
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@114B2
	push	cs	;@114B5
	call	HANDLE_ADDRESS	;@114B6
	call	far ptr FAR_SYMBOL_CURRENT_VALUE	;@114B9
	je	@@3	;@114BE
	push	cs	;@114C0
	call	HANDLE_ADDRESS	;@114C1
	call	far ptr FAR_WRITE_OPERAND_TEXT	;@114C4
	call	far ptr FAR_RESET_OPERANDS	;@114C9
@@3:	ret	;@114CE
SYMTAB_NUMBER_2:	mov	si, 5FDh	;@114CF
	call	COPY_STRING	;@114D2
	call	BUFFER_ADVANCE	;@114D5
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@114D8
	push	cs	;@114DB
	call	HANDLE_ADDRESS	;@114DC
	call	far ptr FAR_LOAD_EQUATE_VALUE	;@114DF
	push	cs	;@114E4
	call	HANDLE_ADDRESS	;@114E5
	call	far ptr FAR_WRITE_OPERAND_TEXT	;@114E8
	call	far ptr FAR_RESET_OPERANDS	;@114ED
	ret	;@114F2

; PUT_HEADING: the heading text SI into the listing text buffer BX.
PUT_HEADING:	call	BUFFER_POINTER	;@114F3
	call	COPY_STRING	;@114F6
	jmp	BUFFER_SET_LENGTH	;@114F9

; HEADING_SYMBOLS, HEADING_CREF, HEADING_MACROS, HEADING_STRUCTURES, HEADING_RECORDS,
; HEADING_SEGMENTS: the column headings of each table of the listing's symbol table ("Symbol
; Name", "Macro Name", "Structure Name", "Record Name", "Groups & Segments"), each with the
; cross-reference column ("Cref (defined at #)").
HEADING_SYMBOLS:	mov	bx, 3934h	;@114FC
	mov	si, 4C4h	;@114FF
	call	PUT_HEADING	;@11502
	mov	bx, LIST_CODE_FIELD	;@11505
	mov	si, 508h	;@11508
	call	PUT_HEADING	;@1150B
HEADING_CREF:	mov	bx, 3966h	;@1150E
	mov	si, 54Ch	;@11511
	call	PUT_HEADING	;@11514
	ret	;@11517
HEADING_MACROS:	mov	bx, 3934h	;@11518
	mov	si, 4D0h	;@1151B
	call	PUT_HEADING	;@1151E
	jmp	HEADING_CREF	;@11521
HEADING_STRUCTURES:	mov	bx, 3934h	;@11523
	mov	si, 4EDh	;@11526
	call	PUT_HEADING	;@11529
	mov	bx, LIST_CODE_FIELD	;@1152C
	mov	si, 515h	;@1152F
	call	PUT_HEADING	;@11532
	jmp	HEADING_CREF	;@11535
HEADING_RECORDS:	mov	bx, 3934h	;@11537
	mov	si, 4FCh	;@1153A
	call	PUT_HEADING	;@1153D
	mov	bx, LIST_CODE_FIELD	;@11540
	mov	si, 522h	;@11543
	call	PUT_HEADING	;@11546
	jmp	HEADING_CREF	;@11549
HEADING_SEGMENTS:	mov	bx, 3934h	;@1154B
	mov	si, 4DBh	;@1154E
	call	PUT_HEADING	;@11551
	mov	bx, LIST_CODE_FIELD	;@11554
	mov	si, 52Eh	;@11557
	call	PUT_HEADING	;@1155A
	jmp	HEADING_CREF	;@1155D

; SYMTAB_LINE_OUT: write the symbol-table line built in the text and code buffers.
SYMTAB_LINE_OUT:	mov	ax, word ptr ds:[LIST_CODE_FIELD]	;@1155F
	mov	word ptr ds:[LIST_CODE_FIELD+2], ax	;@11562
	push	cs	;@11565
	call	HANDLE_ADDRESS	;@11566
	mov	ax, bp	;@11569
	add	ax, 6	;@1156B
	mov	word ptr es:[bp+4], ax	;@1156E
	mov	si, 160Bh	;@11572
	call	LIST_LINE_OUT	;@11575
	mov	bx, LIST_TEXT_FIELD	;@11578
	call	BUFFER_CLEAR	;@1157B
	mov	bx, LIST_CODE_FIELD	;@1157E
	call	BUFFER_CLEAR	;@11581
	mov	bx, 3966h	;@11584
	call	BUFFER_CLEAR	;@11587
	ret	;@1158A

; SYMTAB_WRITE_LINE, LIST_WRITE_FIELD_LINE: a symbol table line of three fields, or of one, written.
SYMTAB_WRITE_LINE:	call	FIELDS_WIDTH_ALL	;@1158B
	call	LIST_ROOM	;@1158E
	mov	bx, LIST_TEXT_FIELD	;@11591
	call	PUT_FIELD_PADDED	;@11594
	mov	bx, LIST_CODE_FIELD	;@11597
	call	PUT_FIELD_PADDED	;@1159A
	mov	bx, 3966h	;@1159D
	call	PUT_FIELD	;@115A0
	call	TRIM_BLANKS	;@115A3
	jmp	LIST_WRITE_LINE	;@115A6

; SYMTAB_START: start a table of the symbol table. It starts a new page unless six more lines fit,
; writing the page heading when a page starts. Then it writes a blank line, the table's column
; headings (the name, type and, with cross-references, cross-reference fields set by the HEADING_
; routines) and a blank line, and clears those fields.
SYMTAB_START:	mov	es, word ptr ds:[LIST_OUT_POS+2]	;@115A9
	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 1	;@115AD
	je	@@1	;@115B2
	mov	ax, word ptr ds:[LIST_PAGE_LINES]	;@115B4
	add	ax, 6	;@115B7
	cmp	ax, word ptr ds:[LIST_PAGE_LENGTH]	;@115BA
	jbe	@@1	;@115BE
	call	LIST_FORM_FEED	;@115C0
@@1:	call	LIST_NEW_PAGE	;@115C3
	xor	cx, cx	;@115C6
	call	LIST_ROOM	;@115C8
	call	LIST_WRITE_LINE	;@115CB
	call	FIELDS_WIDTH_TEXT	;@115CE
	call	LIST_ROOM	;@115D1
	mov	bx, LIST_TEXT_FIELD	;@115D4
	call	PUT_FIELD_PADDED	;@115D7
	mov	bx, LIST_CODE_FIELD	;@115DA
	call	PUT_FIELD_PADDED	;@115DD
	test	word ptr ds:[LISTING_FLAGS], 800h	;@115E0
	je	@@2	;@115E6
	mov	bx, 3966h	;@115E8
	call	PUT_FIELD_PADDED	;@115EB
@@2:	call	TRIM_BLANKS	;@115EE
	call	LIST_WRITE_LINE	;@115F1
	xor	cx, cx	;@115F4
	call	LIST_ROOM	;@115F6
	call	LIST_WRITE_LINE	;@115F9
	add	word ptr ds:[LIST_PAGE_LINES], 3	;@115FC
	mov	bx, 3966h	;@11601
	call	BUFFER_CLEAR	;@11604
	mov	bx, LIST_CODE_FIELD	;@11607
	call	BUFFER_CLEAR	;@1160A
	mov	bx, LIST_TEXT_FIELD	;@1160D
	call	BUFFER_CLEAR	;@11610
	ret	;@11613

; LIST_RECORDED_ERRORS: the recorded errors written to the listing (REPORT_ERRORS, each line
; through LIST_MESSAGE_LINE: its message, and under /z its source line first; past the most errors
; allowed, message 56h and then only the records marked 4000h).
LIST_RECORDED_ERRORS:	mov	byte ptr ds:[TABLE_HEADING_PENDING], 0	;@11614
	mov	si, 16A1h	;@11619
	push	cs	;@1161C
	call	REPORT_ERRORS	;@1161D
	ret	;@11620
; LIST_MESSAGE_LINE: the message BX expanded on a line of its own in the listing.
LIST_MESSAGE_LINE	label	near
	mov	byte ptr ds:[TABLE_HEADING_PENDING], 1	;@11621
	mov	si, bx	;@11626
	mov	bx, LIST_TEXT_FIELD	;@11628
	call	BUFFER_POINTER	;@1162B
	push	es	;@1162E
	push	bp	;@1162F
	call	far ptr EXPAND_MESSAGE	;@11630
	pop	bp	;@11635
	pop	es	;@11636
	call	BUFFER_SET_LENGTH	;@11637
	mov	si, 16C6h	;@1163A
	call	LIST_LINE_OUT	;@1163D
	mov	bx, LIST_TEXT_FIELD	;@11640
	jmp	BUFFER_CLEAR	;@11643
LIST_WRITE_FIELD_LINE:	mov	cx, word ptr ds:[LIST_PAGE_WIDTH]	;@11646
	call	LIST_ROOM	;@1164A
	mov	bx, LIST_TEXT_FIELD	;@1164D
	call	PUT_FIELD	;@11650
	jmp	LIST_WRITE_LINE	;@11653

; XREF_WRITE_RECORDS: all the cross-reference file's records. It writes a type 0 record with the
; module name SI, a type 2 record for each source file (XREF_SOURCE_RECORD), a type 3 record for
; each symbol in the sorted list that has cross-reference entries (XREF_WRITE_ENTRIES, which skips
; name-only nodes) and a type 1 end record, then writes out the buffer (XREF_FLUSH_LAST).
; (formerly XREF_FILE_RECORD).
XREF_WRITE_RECORDS:	mov	ax, ds	;@11656
	mov	es, ax	;@11658
	mov	di, si	;@1165A
	mov	cx, 0FFFFh	;@1165C
	xor	al, al	;@1165F
	repne scasb	;@11661
	neg	cx	;@11663
	sub	cx, 2	;@11665
	mov	al, 0	;@11668
	call	XREF_BEGIN_RECORD	;@1166A
	mov	al, cl	;@1166D
	stosb	;@1166F
	rep movsb	;@11670
	call	XREF_END_RECORD	;@11672
	mov	word ptr ds:[XREF_SOURCE_NUMBER], 1	;@11675
	mov	si, 1713h	;@1167B
	mov	ax, cs	;@1167E
	push	cs	;@11680
	call	FOR_EACH_SOURCE_FILE	;@11681
	call	XREF_WRITE_ENTRIES	;@11684
	mov	al, 1	;@11687
	call	XREF_BEGIN_RECORD	;@11689
	call	XREF_END_RECORD	;@1168C
	call	XREF_FLUSH_LAST	;@1168F
	ret	;@11692
; XREF_SOURCE_RECORD: a source file's record in the cross-reference file (its number noted).
XREF_SOURCE_RECORD	label	near
	mov	ax, word ptr ds:[XREF_SOURCE_NUMBER]	;@11693
	push	cs	;@11696
	call	SET_SOURCE_INDEX	;@11697
	push	cs	;@1169A
	call	ADDRESS_HANDLE	;@1169B
	mov	dx, ax	;@1169E
	push	cs	;@116A0
	call	SOURCE_CONTEXT_NAME	;@116A1
	call	XREF_NAME_RECORD	;@116A4
	inc	word ptr ds:[XREF_SOURCE_NUMBER]	;@116A7
	retf	;@116AB
; XREF_WRITE_ENTRIES: every symbol's cross-reference entries written.
XREF_WRITE_ENTRIES	label	near
@@1:	mov	ax, word ptr ds:[SORTED_SYMBOLS]	;@116AC
@@2:	or	ax, ax	;@116AF
	je	@@3	;@116B1
	push	cs	;@116B3
	call	HANDLE_ADDRESS	;@116B4
	push	es	;@116B7
	push	bp	;@116B8
	call	@@4	;@116B9
	pop	bp	;@116BC
	pop	es	;@116BD
	mov	ax, word ptr es:[bp]	;@116BE
	jmp	@@2	;@116C2
@@3:	ret	;@116C4
@@4:	mov	word ptr ds:[SYMTAB_ENTRY], ax	;@116C5
	test	byte ptr es:[bp+6], 4	;@116C8
	je	@@5	;@116CD
	ret	;@116CF
@@5:	push	word ptr es:[bp+8]	;@116D0
	mov	al, 3	;@116D4
	call	XREF_BEGIN_RECORD	;@116D6
	pop	ax	;@116D9
	push	ax	;@116DA
	push	es	;@116DB
	push	di	;@116DC
	call	far ptr FAR_SYMBOL_KIND	;@116DD
	pop	di	;@116E2
	pop	es	;@116E3
	test	al, 80h	;@116E4
	jne	@@9	;@116E6
	test	al, 20h	;@116E8
	jne	@@7	;@116EA
	and	al, 1Fh	;@116EC
	cmp	al, 9	;@116EE
	je	@@8	;@116F0
@@6:	xor	al, al	;@116F2
	jmp	short @@10	;@116F4
@@7:	test	al, 10h	;@116F6
	je	@@6	;@116F8
@@8:	mov	al, 40h	;@116FA
	jmp	short @@10	;@116FC
@@9:	mov	al, 80h	;@116FE
@@10:	mov	byte ptr ds:[LIST_LINE_UNLISTED], al	;@11700
	stosb	;@11703
	mov	bx, es	;@11704
	mov	si, di	;@11706
	pop	ax	;@11708
	push	cs	;@11709
	call	HANDLE_ADDRESS	;@1170A
	call	far ptr FAR_SYMBOL_NAME_TEXT	;@1170D
	xchg	si, di	;@11712
	push	ds	;@11714
	push	es	;@11715
	pop	ds	;@11716
	mov	es, bx	;@11717
	mov	al, cl	;@11719
	stosb	;@1171B
	rep movsb	;@1171C
	pop	ds	;@1171E
@@11:	mov	cx, word ptr ds:[SYMTAB_ENTRY]	;@1171F
	jcxz	@@15	;@11723
	push	ds	;@11725
	push	es	;@11726
	mov	ax, cx	;@11727
	push	cs	;@11729
	call	HANDLE_ADDRESS	;@1172A
	push	es	;@1172D
	pop	ds	;@1172E
	pop	es	;@1172F
	xor	al, al	;@11730
	test	byte ptr ss:[LIST_LINE_UNLISTED], 40h	;@11732
	jne	@@12	;@11738
	mov	al, byte ptr ds:[bp+6]	;@1173A
	and	al, 1	;@1173E
@@12:	stosb	;@11740
	mov	ax, word ptr ds:[bp+0Ch]	;@11741
	mov	bx, word ptr ds:[bp+0Eh]	;@11745
	mov	dx, word ptr ds:[bp+0Ah]	;@11749
	pop	ds	;@1174D
	push	di	;@1174E
	push	cs	;@1174F
	call	SOURCE_FILE_LINE	;@11750
	pop	di	;@11753
	xchg	ax, cx	;@11754
	mov	es, word ptr ds:[LIST_OUT_POS+2]	;@11755
	cmp	ax, 7Fh	;@11759
	ja	@@13	;@1175C
	stosb	;@1175E
	jmp	short @@14	;@1175F
@@13:	or	ah, 80h	;@11761
	xchg	ah, al	;@11764
	stosw	;@11766
@@14:	mov	ax, cx	;@11767
	inc	ax	;@11769
	stosw	;@1176A
	mov	ax, bx	;@1176B
	inc	ax	;@1176D
	stosw	;@1176E
	push	es	;@1176F
	mov	ax, word ptr ds:[SYMTAB_ENTRY]	;@11770
	push	cs	;@11773
	call	HANDLE_ADDRESS	;@11774
	mov	cx, word ptr es:[bp+4]	;@11777
	mov	word ptr ds:[SYMTAB_ENTRY], cx	;@1177B
	pop	es	;@1177F
	jcxz	@@15	;@11780
	mov	ax, di	;@11782
	sub	ax, word ptr ds:[XREF_RECORD_START]	;@11784
	cmp	ax, 3FAh	;@11788
	jb	@@11	;@1178B
	call	XREF_END_RECORD	;@1178D
	mov	ax, word ptr ds:[SYMTAB_ENTRY]	;@11790
	push	cs	;@11793
	call	HANDLE_ADDRESS	;@11794
	jmp	@@5	;@11797
@@15:	call	XREF_END_RECORD	;@1179A
	ret	;@1179D

; XREF_END_RECORD, XREF_FLUSH, XREF_FLUSH_LAST, XREF_BEGIN_RECORD: the cross-reference file's
; records: one is closed with its length and started (type AL) in the buffer at [LIST_OUT_POS+2]; the
; buffer is written to the file when nearly full and at the end.
XREF_END_RECORD:	push	bx	;@1179E
	mov	bx, word ptr ds:[XREF_RECORD_START]	;@1179F
	mov	ax, di	;@117A3
	sub	ax, 3	;@117A5
	sub	ax, bx	;@117A8
	mov	word ptr es:[bx+1], ax	;@117AA
	pop	bx	;@117AE
	mov	ax, word ptr ds:[LIST_BUFFER_BYTES]	;@117AF
	sub	ax, 404h	;@117B2
	cmp	di, ax	;@117B5
	ja	XREF_FLUSH	;@117B7
	mov	word ptr ds:[XREF_RECORD_START], di	;@117B9
	ret	;@117BD
XREF_FLUSH:	push	bx	;@117BE
	push	si	;@117BF
	push	dx	;@117C0
	xor	dx, dx	;@117C1
	mov	cx, di	;@117C3
	sub	cx, dx	;@117C5
	mov	ax, es	;@117C7
	mov	bx, word ptr ds:[LIST_FILE_HANDLE]	;@117C9
	push	cs	;@117CD
	call	DOS_WRITE	;@117CE
	pop	dx	;@117D1
	pop	si	;@117D2
	pop	bx	;@117D3
	jae	@@1	;@117D4
	jmp	FATAL_XREF_FILE_WRITE	;@117D6
@@1:	mov	word ptr ds:[XREF_RECORD_START], 0	;@117D9
	ret	;@117DF
XREF_FLUSH_LAST:	mov	di, word ptr ds:[XREF_RECORD_START]	;@117E0
	mov	ax, di	;@117E4
	and	ax, ax	;@117E6
	je	@@1	;@117E8
	mov	es, word ptr ds:[LIST_OUT_POS+2]	;@117EA
	call	XREF_FLUSH	;@117EE
@@1:	ret	;@117F1

; XREF_NAME_RECORD: a cross-reference record of type 2 with the zero-ended name at DI.
XREF_NAME_RECORD:	mov	si, di	;@117F2
	mov	cx, 0FFFFh	;@117F4
	xor	al, al	;@117F7
	repne scasb	;@117F9
	neg	cx	;@117FB
	sub	cx, 2	;@117FD
	mov	al, 2	;@11800
	push	ds	;@11802
	push	es	;@11803
	call	XREF_BEGIN_RECORD	;@11804
	pop	ds	;@11807
	mov	al, cl	;@11808
	stosb	;@1180A
	rep movsb	;@1180B
	pop	ds	;@1180D
	jmp	XREF_END_RECORD	;@1180E
XREF_BEGIN_RECORD:	mov	es, word ptr ds:[LIST_OUT_POS+2]	;@11810
	mov	di, word ptr ds:[XREF_RECORD_START]	;@11814
	stosb	;@11818
	add	di, 2	;@11819
	ret	;@1181C

; SYMBOLS_INIT: clear the symbol tables' state before a source file is assembled (ASSEMBLE_INIT):
; the symbol and symbol data pools, the hash table, LEXER_FLAGS and the pointer type caches. It
; also keeps the significant name length (/mv) within 15..255 and sets SIGNIFICANT_NAME_END from
; it.
SYMBOLS_INIT:	xor	ax, ax	;@1181D
	mov	word ptr ds:[SYMBOL_POOL_LEFT], ax	;@1181F
	mov	word ptr ds:[SYMBOL_DATA_POOL_LEFT], ax	;@11822
	mov	word ptr ds:[HASH_TABLE_SEG], ax	;@11825
	mov	byte ptr ds:[LEXER_FLAGS], al	;@11828
	mov	bx, ax	;@1182B
	mov	cx, 0Ah	;@1182D
@@1:	mov	word ptr [bx+NEAR_PTR_TYPE_CACHE], ax	;@11830
	mov	word ptr [bx+FAR_PTR_TYPE_CACHE], ax	;@11834
	mov	word ptr [bx+NEAR32_PTR_TYPE_CACHE], ax	;@11838
	mov	word ptr [bx+FAR32_PTR_TYPE_CACHE], ax	;@1183C
	inc	bx	;@11840
	inc	bx	;@11841
	loop	@@1	;@11842
	mov	ax, word ptr ds:[SIGNIFICANT_LENGTH]	;@11844
	cmp	ax, 0Fh	;@11847
	jae	@@2	;@1184A
	mov	ax, 0Fh	;@1184C
@@2:	cmp	ax, 100h	;@1184F
	jb	@@3	;@11852
	mov	ax, 0FFh	;@11854
@@3:	mov	word ptr ds:[SIGNIFICANT_LENGTH], ax	;@11857
	add	ax, 3E26h	;@1185A
	mov	word ptr ds:[SIGNIFICANT_NAME_END], ax	;@1185D
	retf	;@11860

; FREE_HASH_TABLE: free the symbol hash table ([HASH_TABLE_SEG], [HASH_TABLE_PARAS] paragraphs).
FREE_HASH_TABLE:	mov	ax, word ptr ds:[HASH_TABLE_SEG]	;@11861
	and	ax, ax	;@11864
	je	@@1	;@11866
	mov	dx, word ptr ds:[HASH_TABLE_PARAS]	;@11868
	nosmart
	call	far ptr DOS_FREE_SEGMENT	;@1186C
	smart
@@1:	retf	;@11871

; ALLOC_HASH_TABLE: the symbol hash table made for the size from /kh (AX, kept between 1000 and
; 32767): the slot count is the power of two above AX's top bit (HASH_TABLE_SLOTS,
; HASH_SLOTS_LEFT), its byte-offset mask goes to [HASH_SLOT_MASK], and the table (slots/8
; paragraphs, HASH_TABLE_PARAS) is allocated by DOS_ALLOC_SEGMENT at HASH_TABLE_SEG and cleared
; (formerly SET_HASH_SIZE).
ALLOC_HASH_TABLE:	cmp	ax, 3E8h	;@11872
	jae	@@1	;@11875
	mov	ax, 3E8h	;@11877
@@1:	cmp	ax, 7FFFh	;@1187A
	jb	@@2	;@1187D
	mov	ax, 7FFFh	;@1187F
@@2:	mov	cl, 0FFh	;@11882
@@3:	inc	cl	;@11884
	shl	ax, 1	;@11886
	jae	@@3	;@11888
	mov	ax, 0FFFFh	;@1188A
	shr	ax, cl	;@1188D
	mov	word ptr ds:[HASH_SLOT_MASK], ax	;@1188F
	shl	word ptr ds:[HASH_SLOT_MASK], 1	;@11892
	inc	ax	;@11896
	mov	word ptr ds:[HASH_TABLE_SLOTS], ax	;@11897
	mov	word ptr ds:[HASH_SLOTS_LEFT], ax	;@1189A
	shr	ax, 1	;@1189D
	shr	ax, 1	;@1189F
	shr	ax, 1	;@118A1
	mov	word ptr ds:[HASH_TABLE_PARAS], ax	;@118A3
	nosmart
	call	far ptr DOS_ALLOC_SEGMENT	;@118A6
	smart
	mov	word ptr ds:[HASH_TABLE_SEG], ax	;@118AB
	mov	cx, word ptr ds:[HASH_TABLE_SLOTS]	;@118AE
	mov	es, word ptr ds:[HASH_TABLE_SEG]	;@118B2
	xor	ax, ax	;@118B6
	mov	bx, ax	;@118B8
@@4:	mov	word ptr es:[bx], ax	;@118BA
	inc	bx	;@118BD
	inc	bx	;@118BE
	loop	@@4	;@118BF
	retf	;@118C1

; RECLAIM_SYMBOL_POOLS: RECLAIM_MEMORY's step: the unused rest of the symbol data pool given back,
; or else the symbol block pool's (carry when neither has any left).
RECLAIM_SYMBOL_POOLS:	mov	dx, word ptr ds:[SYMBOL_DATA_POOL_LEFT]	;@118C2
	and	dx, dx	;@118C6
	je	@@1	;@118C8
	mov	word ptr ds:[SYMBOL_DATA_POOL_LEFT], 0	;@118CA
	mov	ax, word ptr ds:[SYMBOL_DATA_POOL_NEXT]	;@118D0
	nosmart
	call	far ptr FREE_BLOCK	;@118D3
	smart
	clc	;@118D8
	retf	;@118D9
@@1:	mov	dx, word ptr ds:[SYMBOL_POOL_LEFT]	;@118DA
	and	dx, dx	;@118DE
	je	@@2	;@118E0
	mov	word ptr ds:[SYMBOL_POOL_LEFT], 0	;@118E2
	mov	ax, word ptr ds:[SYMBOL_POOL_NEXT]	;@118E8
	nosmart
	call	far ptr FREE_BLOCK	;@118EB
	smart
	clc	;@118F0
	retf	;@118F1
@@2:	stc	;@118F2
	retf	;@118F3

; DOS_INIT: carry for DOS before 2.0; else the file handles DOS can still open counted (NUL opened
; up to 16 times, then closed) into [SPARE_FILE_HANDLES], and the country information (date format
; first) read into COUNTRY_INFO; from DOS 2.11 up (DOS 3 and later too) its date and time
; separators are then replaced by "/" and ":".
DOS_INIT:	push	ds	;@118F4
	pop	es	;@118F5
	mov	ah, 30h	;@118F6
	int	21h	;@118F8
	xchg	al, ah	;@118FA
	cmp	ax, 200h	;@118FC
	jb	@@5	;@118FF
	mov	di, COUNTRY_INFO	;@11901
	mov	si, di	;@11904
	xor	cx, cx	;@11906
@@1:	mov	dx, NUL_TEXT	;@11908
	mov	ax, 3D01h	;@1190B
	int	21h	;@1190E
	cld	;@11910
	jb	@@2	;@11911
	stosw	;@11913
	inc	cx	;@11914
	cmp	cx, 10h	;@11915
	jne	@@1	;@11918
@@2:	mov	word ptr ds:[SPARE_FILE_HANDLES], cx	;@1191A
	mov	dx, si	;@1191E
	jcxz	@@4	;@11920
@@3:	lodsw	;@11922
	mov	bx, ax	;@11923
	mov	ah, 3Eh	;@11925
	int	21h	;@11927
	cld	;@11929
	loop	@@3	;@1192A
@@4:	mov	di, dx	;@1192C
	mov	ax, 3800h	;@1192E
	int	21h	;@11931
	mov	ah, 30h	;@11933
	int	21h	;@11935
	xchg	al, ah	;@11937
	cld	;@11939
	cmp	ax, 20Bh	;@1193A
	cmc	;@1193D
	jae	@@5	;@1193E
	mov	byte ptr [di+0Bh], 2Fh	;@11940
	mov	byte ptr [di+0Dh], 3Ah	;@11944
	clc	;@11948
@@5:	retf	;@11949

; DOS_EXIT: end the program with the exit code AL.
DOS_EXIT:	mov	ah, 4Ch	;@1194A
	int	21h	;@1194C

; GET_SPARE_HANDLES: AX = [SPARE_FILE_HANDLES], the file handles DOS_INIT found DOS could still
; open: SOURCE_INIT's limit on open source files (less 2).
GET_SPARE_HANDLES:	mov	ax, word ptr ds:[SPARE_FILE_HANDLES]	;@1194E
	retf	;@11951

; FILE_GET_TIME: the date and time of the file BX (DOS 5700h).
FILE_GET_TIME:	mov	ax, 5700h	;@11952
	int	21h	;@11955
	cld	;@11957
	retf	;@11958

; GET_TIME: DOS's time (CH:CL:DH), AL the time separator.
GET_TIME:	mov	ah, 2Ch	;@11959
	int	21h	;@1195B
	cld	;@1195D
	mov	al, byte ptr ds:[COUNTRY_INFO+13]	;@1195E
	retf	;@11961

; GET_DATE: DOS's date as the country writes it: CH, CL, DH the three parts in the order of the
; country's date format (COUNTRY_INFO: 0 month, day, year; 1 day, month, year; 2 year, month,
; day), the year as two digits; AL the date separator.
GET_DATE:	mov	ah, 2Ah	;@11962
	int	21h	;@11964
	cld	;@11966
	sub	cx, 76Ch	;@11967
	cmp	cx, 64h	;@1196B
	jb	@@1	;@1196E
	sub	cx, 64h	;@11970
@@1:	mov	ch, cl	;@11973
	mov	cl, dh	;@11975
	mov	dh, dl	;@11977
	mov	ax, word ptr ds:[COUNTRY_INFO]	;@11979
	cmp	ax, 2	;@1197C
	je	@@3	;@1197F
	cmp	ax, 1	;@11981
	je	@@2	;@11984
	mov	dl, ch	;@11986
	mov	ch, cl	;@11988
	mov	cl, dh	;@1198A
	mov	dh, dl	;@1198C
	jmp	short @@3	;@1198E
@@2:	xchg	ch, dh	;@11990
@@3:	mov	al, byte ptr ds:[COUNTRY_INFO+11]	;@11992
	retf	;@11995

; DOS_OPEN, DOS_CREATE, DOS_CLOSE, DOS_READ, DOS_WRITE, DOS_SEEK, DOS_DELETE: the DOS file calls
; (handle in BX; DOS_OPEN and DOS_CREATE return the new handle in BX, DOS_CREATE with a normal
; attribute; DOS_READ and DOS_WRITE take the buffer at AX:DX, CX bytes; DOS_WRITE sets carry for a
; short write too).
DOS_OPEN:	mov	ah, 3Dh	;@11996
	int	21h	;@11998
	cld	;@1199A
	jb	@@1	;@1199B
	mov	bx, ax	;@1199D
@@1:	retf	;@1199F
DOS_CREATE:	xor	cx, cx	;@119A0
	mov	ah, 3Ch	;@119A2
	int	21h	;@119A4
	cld	;@119A6
	jb	@@1	;@119A7
	mov	bx, ax	;@119A9
@@1:	retf	;@119AB
DOS_CLOSE:	mov	ah, 3Eh	;@119AC
	int	21h	;@119AE
	cld	;@119B0
	retf	;@119B1
DOS_READ:	push	ds	;@119B2
	mov	ds, ax	;@119B3
	mov	ah, 3Fh	;@119B5
	int	21h	;@119B7
	cld	;@119B9
	pop	ds	;@119BA
	retf	;@119BB
DOS_WRITE:	push	ds	;@119BC
	mov	ds, ax	;@119BD
	mov	ah, 40h	;@119BF
	int	21h	;@119C1
	cld	;@119C3
	pop	ds	;@119C4
	jb	@@1	;@119C5
	cmp	ax, cx	;@119C7
@@1:	retf	;@119C9
DOS_SEEK:	mov	ah, 42h	;@119CA
	int	21h	;@119CC
	cld	;@119CE
	retf	;@119CF
DOS_DELETE:	mov	ah, 41h	;@119D0
	int	21h	;@119D2
	cld	;@119D4
	retf	;@119D5

; FIND_FIRST, FIND_NEXT: DOS's file search (the DTA at DI), the found name (DTA+1Eh, 14 bytes)
; copied down to the DTA's +17h (FIND_COMMON); carry when none.
FIND_FIRST:	push	di	;@119D6
	push	dx	;@119D7
	push	ds	;@119D8
	push	ss	;@119D9
	pop	ds	;@119DA
	mov	dx, di	;@119DB
	mov	ah, 1Ah	;@119DD
	int	21h	;@119DF
	pop	ds	;@119E1
	pop	dx	;@119E2
	mov	ah, 4Eh	;@119E3
	jmp	short FIND_COMMON	;@119E5
FIND_NEXT:	push	di	;@119E7
	mov	dx, di	;@119E8
	push	ss	;@119EA
	pop	ds	;@119EB
	mov	ah, 1Ah	;@119EC
	int	21h	;@119EE
	mov	ah, 4Fh	;@119F0
; FIND_COMMON: FIND_FIRST's and FIND_NEXT's end: INT 21h function AH (4Eh or 4Fh), then the found
; name (the DTA's +1Eh, 14 bytes) copied to the DTA's +17h; carry from DOS, DS = ES = SS.
FIND_COMMON:	int	21h	;@119F2
	cld	;@119F4
	pop	si	;@119F5
	mov	di, si	;@119F6
	push	ss	;@119F8
	pop	ds	;@119F9
	push	ds	;@119FA
	pop	es	;@119FB
	pushf	;@119FC
	add	di, 17h	;@119FD
	add	si, 1Eh	;@11A00
	mov	cx, 7	;@11A03
	rep movsw	;@11A06
	popf	;@11A08
	retf	;@11A09

; INCLUDE_PATHS_INIT: no include paths yet ([INCLUDE_PATH_HEAD], [INCLUDE_PATH_TAIL]).
INCLUDE_PATHS_INIT:	xor	ax, ax	;@11A0A
	mov	word ptr ds:[INCLUDE_PATH_HEAD], ax	;@11A0C
	mov	word ptr ds:[INCLUDE_PATH_TAIL], ax	;@11A0F
	retf	;@11A12

; ADD_INCLUDE_PATH: /i: add the directory at BX to the include path list.
ADD_INCLUDE_PATH:	mov	ax, 1	;@11A13
	mov	cx, ax	;@11A16
	nosmart
	call	far ptr ALLOC_BLOCK	;@11A18
	smart
	nosmart
	call	far ptr HANDLE_ADDRESS	;@11A1D
	smart
	mov	si, bx	;@11A22
	xor	cx, cx	;@11A24
@@1:	inc	cx	;@11A26
	inc	bx	;@11A27
	cmp	byte ptr [bx-1], 0	;@11A28
	jne	@@1	;@11A2C
	mov	word ptr es:[bp+6], cx	;@11A2E
	mov	ax, cx	;@11A32
	mov	dx, es	;@11A34
	nosmart
	call	far ptr ALLOC_HANDLE	;@11A36
	smart
	rep movsb	;@11A3B
	mov	es, dx	;@11A3D
	mov	word ptr es:[bp+4], ax	;@11A3F
	mov	cx, word ptr ds:[INCLUDE_PATH_TAIL]	;@11A43
	mov	word ptr es:[bp], cx	;@11A47
	mov	word ptr es:[bp+2], 0	;@11A4B
	nosmart
	call	far ptr ADDRESS_HANDLE	;@11A51
	smart
	mov	dx, ax	;@11A56
	mov	word ptr ds:[INCLUDE_PATH_TAIL], dx	;@11A58
	jcxz	@@2	;@11A5C
	push	ds	;@11A5E
	mov	ax, cx	;@11A5F
	nosmart
	call	far ptr HANDLE_ADDRESS	;@11A61
	smart
	push	es	;@11A66
	pop	ds	;@11A67
	mov	word ptr ds:[bp+2], dx	;@11A68
	pop	ds	;@11A6C
	retf	;@11A6D
@@2:	mov	word ptr ds:[INCLUDE_PATH_HEAD], dx	;@11A6E
	retf	;@11A72

; FIND_INCLUDE: find the include file named at BX (CX long) and return BX = 4E5Ah, the path to
; open: a name with a drive or directory (":", "\" or "/") is tried as given first, then its last
; part in each include directory (INCLUDE_PATH_HEAD, FIND_FIRST); a bare name is tried in the
; include directories only; when none is found 4E5Ah holds the name as given. Nothing is opened
; here.
FIND_INCLUDE:	push	bx	;@11A73
	push	cx	;@11A74
	push	ss	;@11A75
	pop	es	;@11A76
	mov	di, 4E5Ah	;@11A77
	mov	si, bx	;@11A7A
	rep movsb	;@11A7C
	mov	byte ptr [di], 0	;@11A7E
	mov	bx, di	;@11A81
	mov	cx, word ptr ds:[INCLUDE_PATH_HEAD]	;@11A83
@@1:	cmp	bx, 4E5Ah	;@11A87
	je	@@2	;@11A8B
	mov	al, byte ptr [bx-1]	;@11A8D
	cmp	al, 3Ah	;@11A90
	je	@@3	;@11A92
	cmp	al, 5Ch	;@11A94
	je	@@3	;@11A96
	cmp	al, 2Fh	;@11A98
	je	@@3	;@11A9A
	dec	bx	;@11A9C
	jmp	@@1	;@11A9D
@@2:	call	@@11	;@11A9F
	jmp	short @@5	;@11AA2
@@3:	call	@@11	;@11AA4
@@4:	push	cx	;@11AA7
	mov	dx, 4E5Ah	;@11AA8
	mov	di, 4EA7h	;@11AAB
	xor	cx, cx	;@11AAE
	nosmart
	nosmart
	call	far ptr FIND_FIRST	;@11AB0
	smart
	smart
	pop	cx	;@11AB5
	jae	@@9	;@11AB6
@@5:	jcxz	@@10	;@11AB8
	mov	ax, cx	;@11ABA
	nosmart
	call	far ptr HANDLE_ADDRESS	;@11ABC
	smart
	mov	ax, word ptr es:[bp+4]	;@11AC1
	push	es	;@11AC5
	push	bp	;@11AC6
	nosmart
	call	far ptr SMALL_HANDLE_ADDRESS	;@11AC7
	smart
	mov	bx, 4E5Ah	;@11ACC
@@6:	mov	al, byte ptr es:[di]	;@11ACF
	and	al, al	;@11AD2
	je	@@7	;@11AD4
	mov	byte ptr [bx], al	;@11AD6
	inc	bx	;@11AD8
	inc	di	;@11AD9
	jmp	@@6	;@11ADA
@@7:	mov	di, 4E9Ah	;@11ADC
@@8:	mov	al, byte ptr [di]	;@11ADF
	mov	byte ptr [bx], al	;@11AE1
	inc	bx	;@11AE3
	inc	di	;@11AE4
	and	al, al	;@11AE5
	jne	@@8	;@11AE7
	pop	bp	;@11AE9
	pop	es	;@11AEA
	mov	cx, word ptr es:[bp+2]	;@11AEB
	jmp	@@4	;@11AEF
@@9:	pop	ax	;@11AF1
	pop	ax	;@11AF2
	mov	bx, 4E5Ah	;@11AF3
	retf	;@11AF6
@@10:	pop	cx	;@11AF7
	pop	si	;@11AF8
	push	ss	;@11AF9
	pop	es	;@11AFA
	mov	di, 4E5Ah	;@11AFB
	mov	bx, di	;@11AFE
	rep movsb	;@11B00
	xor	al, al	;@11B02
	stosb	;@11B04
	retf	;@11B05
@@11:	mov	di, 4E9Ah	;@11B06
@@12:	mov	al, byte ptr [bx]	;@11B09
	mov	byte ptr [di], al	;@11B0B
	inc	bx	;@11B0D
	inc	di	;@11B0E
	and	al, al	;@11B0F
	jne	@@12	;@11B11
	ret	;@11B13

; SOURCE_INIT: the source reader set up for an assembly (from ASSEMBLE_INIT, before the first
; pass): no source current, no source records, buffered or open files; OPEN_FILES_LEFT the spare
; DOS handles less 2; SOURCE_PARAS_LEFT a quarter of HEAP_FREE_SPACE (at most 1200h paragraphs);
; SOURCE_READ_SIZE the bytes read into a buffer at a time (from that, at most 0FF1h paragraphs,
; less the 6-byte header).
SOURCE_INIT:	xor	ax, ax	;@11B14
	mov	word ptr ds:[SOURCE_STATE], ax	;@11B16
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax	;@11B19
	mov	word ptr ds:[SOURCE_LIST_HEAD], ax	;@11B1C
	mov	word ptr ds:[SOURCE_LIST_TAIL], ax	;@11B1F
	mov	word ptr ds:[SOURCE_POOL_LEFT], ax	;@11B22
	xor	ax, ax	;@11B25
	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], ax	;@11B27
	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], ax	;@11B2A
	xor	ax, ax	;@11B2D
	mov	word ptr ds:[OPEN_FILE_HEAD], ax	;@11B2F
	mov	word ptr ds:[OPEN_FILE_TAIL], ax	;@11B32
	push	cs	;@11B35
	call	GET_SPARE_HANDLES	;@11B36
	sub	ax, 2	;@11B39
	mov	word ptr ds:[OPEN_FILES_LEFT], ax	;@11B3C
	push	cs	;@11B3F
	call	HEAP_FREE_SPACE	;@11B40
	shr	ax, 1	;@11B43
	shr	ax, 1	;@11B45
	cmp	ax, 1200h	;@11B47
	jb	@@1	;@11B4A
	mov	ax, 1200h	;@11B4C
@@1:	mov	word ptr ds:[SOURCE_PARAS_LEFT], ax	;@11B4F
	cmp	ax, 0FF1h	;@11B52
	jb	@@2	;@11B55
	mov	ax, 0FF1h	;@11B57
@@2:	mov	cl, 4	;@11B5A
	shl	ax, cl	;@11B5C
	sub	ax, 6	;@11B5E
	mov	word ptr ds:[SOURCE_READ_SIZE], ax	;@11B61
	retf	;@11B64

; BEGIN_SOURCE_FILE: begin reading the source file named at BX, the main file or an INCLUDE
; (DIR_INCLUDE), at once: it becomes the current source (READ_SOURCE_SEGMENT), the source being
; read so far its parent, whose place is kept to return to (PARENT_SOURCE_PLACE); positioned at
; line 0. In a later pass the record the earlier pass made at this place (FIND_EARLIER_SOURCE:
; same parent and parent line) is used again; else a new record (kind 0) is made and the file's
; time given to FAR_NOTE_DEPENDENCY (fatal code 5 when the time cannot be read), whose result is
; kept at SRC_FILE_INDEX (XREF_SOURCE_RECORD later puts the file's number there). AX = its record
; (ADDRESS_HANDLE of ES:BP) (formerly OPEN_MAIN_SOURCE).
BEGIN_SOURCE_FILE:	call	FIND_EARLIER_SOURCE	;@11B65
	jb	@@1	;@11B68
	mov	word ptr ds:[READ_SOURCE_SEGMENT], cx	;@11B6A
	mov	word ptr ds:[SOURCE_LIST_TAIL], cx	;@11B6E
	xor	ax, ax	;@11B72
	mov	cx, ax	;@11B74
	mov	dx, ax	;@11B76
	call	SOURCE_SEEK_LINE	;@11B78
	jmp	short @@2	;@11B7B
@@1:	mov	di, bx	;@11B7D
	push	ds	;@11B7F
	pop	es	;@11B80
	xor	ax, ax	;@11B81
	mov	cx, 100h	;@11B83
	repne scasb	;@11B86
	neg	cx	;@11B88
	add	cx, 100h	;@11B8A
	mov	ax, cx	;@11B8E
	push	cs	;@11B90
	call	ALLOC_HANDLE	;@11B91
	mov	dx, cx	;@11B94
	mov	si, bx	;@11B96
	rep movsb	;@11B98
	mov	di, ax	;@11B9A
	mov	bp, 3	;@11B9C
	call	ALLOC_SOURCE_RECORD	;@11B9F
	xor	bl, bl	;@11BA2
	call	INIT_SOURCE_RECORD	;@11BA4
	mov	word ptr ds:[READ_SOURCE_SEGMENT], dx	;@11BA7
	xor	ax, ax	;@11BAB
	mov	cx, ax	;@11BAD
	mov	dx, ax	;@11BAF
	call	SOURCE_SEEK_LINE	;@11BB1
	mov	bx, word ptr es:[bp+26h]	;@11BB4
	push	cs	;@11BB8
	call	FILE_GET_TIME	;@11BB9
	jb	@@3	;@11BBC
	mov	bx, cx	;@11BBE
	mov	ax, word ptr es:[bp]	;@11BC0
	mov	cl, byte ptr es:[bp+2]	;@11BC4
	dec	cl	;@11BC8
	push	es	;@11BCA
	push	bp	;@11BCB
	call	far ptr FAR_NOTE_DEPENDENCY	;@11BCC
	pop	bp	;@11BD1
	pop	es	;@11BD2
	mov	word ptr es:[bp+16h], ax	;@11BD3
@@2:	call	PARENT_SOURCE_PLACE	;@11BD7
	push	cs	;@11BDA
	call	ADDRESS_HANDLE	;@11BDB
	retf	;@11BDE
@@3:	mov	byte ptr ds:[FATAL_ERROR_CODE], 5	;@11BDF
	stc	;@11BE4
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@11BE5
	retf	;@11BE9

; PUSH_SOURCE: a text source (kind 1: a macro expansion or generated lines) named at ES:DI (CX
; bytes), made the next source (NEXT_SOURCE) to receive the lines QUEUE_TEXT_LINE queues and to
; become current at START_QUEUED_TEXT, the current one kept to return to; COND_DEPTH and
; COND_TRUE_LEVEL are saved in it (+16h, +17h) for END_MACRO_SOURCE. In a later pass the earlier
; pass's record is used again, its old text freed.
PUSH_SOURCE:	mov	bx, es	;@11BEA
	mov	si, cx	;@11BEC
	call	FIND_EARLIER_SOURCE	;@11BEE
	jb	@@1	;@11BF1
	mov	word ptr ds:[NEXT_SOURCE], cx	;@11BF3
	mov	word ptr ds:[SOURCE_LIST_TAIL], cx	;@11BF7
	call	FREE_SOURCE_BLOCKS	;@11BFB
	mov	byte ptr es:[bp+3], 1	;@11BFE
	mov	word ptr es:[bp+0Eh], 0	;@11C03
	jmp	short @@2	;@11C09
@@1:	mov	ax, si	;@11C0B
	mov	cx, ax	;@11C0D
	mov	si, di	;@11C0F
	inc	ax	;@11C11
	mov	dx, ax	;@11C12
	push	cs	;@11C14
	call	ALLOC_HANDLE	;@11C15
	push	ds	;@11C18
	mov	ds, bx	;@11C19
	rep movsb	;@11C1B
	pop	ds	;@11C1D
	mov	byte ptr es:[di], 0	;@11C1E
	mov	di, ax	;@11C22
	mov	bp, 2	;@11C24
	call	ALLOC_SOURCE_RECORD	;@11C27
	mov	bl, 1	;@11C2A
	call	INIT_SOURCE_RECORD	;@11C2C
	mov	word ptr ds:[NEXT_SOURCE], dx	;@11C2F
@@2:	call	TEXT_QUEUE_RESET	;@11C33
	call	PARENT_SOURCE_PLACE	;@11C36
	mov	al, byte ptr ds:[COND_DEPTH]	;@11C39
	mov	byte ptr es:[bp+16h], al	;@11C3C
	mov	al, byte ptr ds:[COND_TRUE_LEVEL]	;@11C40
	mov	byte ptr es:[bp+17h], al	;@11C43
	retf	;@11C47

; QUEUE_TEXT_LINE: append the line at BX (ended by a carriage return, kept, with a line feed added
; after it) to the text of the source PUSH_SOURCE made (NEXT_SOURCE), in its chain of text blocks
; (a new block from TEXT_QUEUE_BLOCK, about 800h bytes or less, when the current one is full); the
; lines are assembled after START_QUEUED_TEXT.
QUEUE_TEXT_LINE:	mov	cx, 0FFFFh	;@11C48
	mov	di, bx	;@11C4B
	mov	al, 0Dh	;@11C4D
	push	ds	;@11C4F
	pop	es	;@11C50
	repne scasb	;@11C51
	neg	cx	;@11C53
	mov	si, bx	;@11C55
@@1:	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]	;@11C57
	and	ax, ax	;@11C5A
	je	@@2	;@11C5C
	push	cs	;@11C5E
	call	HANDLE_ADDRESS	;@11C5F
	mov	di, word ptr es:[bp+4]	;@11C62
	mov	ax, word ptr es:[bp+2]	;@11C66
	sub	ax, di	;@11C6A
	add	di, bp	;@11C6C
	cmp	ax, cx	;@11C6E
	jae	@@3	;@11C70
	sub	cx, ax	;@11C72
	add	word ptr es:[bp+4], ax	;@11C74
	push	cx	;@11C78
	mov	cx, ax	;@11C79
	shr	cx, 1	;@11C7B
	rep movsw	;@11C7D
	rcl	cx, 1	;@11C7F
	rep movsb	;@11C81
	pop	cx	;@11C83
	push	cx	;@11C84
	push	si	;@11C85
	call	TEXT_QUEUE_CLOSE	;@11C86
	pop	si	;@11C89
	pop	cx	;@11C8A
@@2:	push	cx	;@11C8B
	push	si	;@11C8C
	mov	ax, 800h	;@11C8D
	call	TEXT_QUEUE_BLOCK	;@11C90
	pop	si	;@11C93
	pop	cx	;@11C94
	jmp	@@1	;@11C95
@@3:	add	word ptr es:[bp+4], cx	;@11C97
	dec	cx	;@11C9B
	shr	cx, 1	;@11C9C
	rep movsw	;@11C9E
	rcl	cx, 1	;@11CA0
	rep movsb	;@11CA2
	mov	al, 0Ah	;@11CA4
	stosb	;@11CA6
	retf	;@11CA7

; START_QUEUED_TEXT: begin assembling the queued lines.
START_QUEUED_TEXT:	mov	ax, word ptr ds:[NEXT_SOURCE]	;@11CA8
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax	;@11CAB
	push	cs	;@11CAE
	call	HANDLE_ADDRESS	;@11CAF
	push	es	;@11CB2
	push	bp	;@11CB3
	call	TEXT_QUEUE_TRIM	;@11CB4
	pop	bp	;@11CB7
	pop	es	;@11CB8
	call	SOURCE_RESET_BUFFER	;@11CB9
	retf	;@11CBC

; END_MACRO_SOURCE: EXITM: the current text source (a macro expansion) ended: the conditional
; state saved by PUSH_SOURCE restored (COND_DEPTH, COND_TRUE_LEVEL), its blocks freed and its
; parent made current; in a file, error 28h "Can't use this outside macro".
END_MACRO_SOURCE:	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]	;@11CBD
	push	cs	;@11CC0
	call	HANDLE_ADDRESS	;@11CC1
	test	byte ptr es:[bp+SRC_KIND], 1	;@11CC4
	je	@@1	;@11CC9
	mov	al, byte ptr es:[bp+SRC_FILE_INDEX]	;@11CCB
	mov	byte ptr ds:[COND_DEPTH], al	;@11CCF
	mov	al, byte ptr es:[bp+SRC_FILE_INDEX_HIGH]	;@11CD2
	mov	byte ptr ds:[COND_TRUE_LEVEL], al	;@11CD6
	call	FREE_SOURCE_BLOCKS	;@11CD9
	mov	cx, word ptr es:[bp+SRC_PARENT]	;@11CDC
	mov	word ptr ds:[READ_SOURCE_SEGMENT], cx	;@11CE0
	retf	;@11CE4
@@1:	mov	cx, 28h	;@11CE5
	jmp	ERROR_REPORT_FAR	;@11CE8

; RECLAIM_SOURCE_BLOCK: RECLAIM_MEMORY's step: the oldest buffered source's buffer given back (not
; the one being read unless its block is over 20h); carry when there is none.
RECLAIM_SOURCE_BLOCK:	mov	cx, word ptr ds:[BUFFERED_SOURCE_HEAD]	;@11CEB
	jcxz	@@3	;@11CEF
	mov	ax, cx	;@11CF1
	push	cs	;@11CF3
	call	HANDLE_ADDRESS	;@11CF4
	cmp	cx, word ptr ds:[READ_SOURCE_SEGMENT]	;@11CF7
	je	@@2	;@11CFB
@@1:	call	RELEASE_SOURCE_BUFFER	;@11CFD
	clc	;@11D00
	retf	;@11D01
@@2:	push	es	;@11D02
	push	bp	;@11D03
	mov	ax, word ptr es:[bp+10h]	;@11D04
	push	cs	;@11D08
	call	HANDLE_ADDRESS	;@11D09
	cmp	word ptr es:[bp+2], 20h	;@11D0C
	pop	bp	;@11D11
	pop	es	;@11D12
	ja	@@1	;@11D13
@@3:	stc	;@11D15
	retf	;@11D16

; RECLAIM_SOURCE_POOL: RECLAIM_MEMORY's step: the unused rest of the source record pool
; (SOURCE_POOL_SEG, SOURCE_POOL_LEFT paragraphs) freed; carry when none is left (formerly
; RECLAIM_SOURCE_BUFFER).
RECLAIM_SOURCE_POOL:	mov	dx, word ptr ds:[SOURCE_POOL_LEFT]	;@11D17
	and	dx, dx	;@11D1B
	je	@@1	;@11D1D
	mov	word ptr ds:[SOURCE_POOL_LEFT], 0	;@11D1F
	mov	ax, word ptr ds:[SOURCE_POOL_SEG]	;@11D25
	push	cs	;@11D28
	call	FREE_BLOCK	;@11D29
	clc	;@11D2C
	retf	;@11D2D
@@1:	stc	;@11D2E
	retf	;@11D2F

; CLOSE_ALL_SOURCES: every open source file closed (CLOSE_LRU_FILE until none is left), then every
; source record's text blocks freed (FREE_SOURCE_BLOCKS over SOURCE_LIST_HEAD).
CLOSE_ALL_SOURCES:	cmp	word ptr ds:[OPEN_FILE_HEAD], 0	;@11D30
	je	@@1	;@11D35
	call	CLOSE_LRU_FILE	;@11D37
	jmp	CLOSE_ALL_SOURCES	;@11D3A
@@1:	mov	cx, word ptr ds:[SOURCE_LIST_HEAD]	;@11D3C
@@2:	jcxz	@@3	;@11D40
	mov	ax, cx	;@11D42
	push	cs	;@11D44
	call	HANDLE_ADDRESS	;@11D45
	call	FREE_SOURCE_BLOCKS	;@11D48
	mov	cx, word ptr es:[bp+SRC_NEXT]	;@11D4B
	jmp	@@2	;@11D4F
@@3:	retf	;@11D51

; FAR_READ_CURRENT_LINE: the current source's next line read (READ_LINE, again while it asks).
FAR_READ_CURRENT_LINE:	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]	;@11D52
	push	cs	;@11D55
	call	HANDLE_ADDRESS	;@11D56
	mov	ax, word ptr es:[bp+SRC_LINE]	;@11D59
	call	READ_LINE	;@11D5D
	jb	FAR_READ_CURRENT_LINE	;@11D60
	retf	;@11D62

; FAR_READ_SOURCE_LINE: the current source's place noted ([LINE_SOURCE], [SOURCE_LINE_NUMBER]) and its next line read.
FAR_READ_SOURCE_LINE:	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]	;@11D63
	push	bx	;@11D66
	mov	bx, ax	;@11D67
	rol	bx, 4	;@11D69
	mov	bp, bx	;@11D6C
	and	bp, -10h	;@11D6E
	and	bx, 0Fh	;@11D71
	shl	bx, 1	;@11D74
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]	;@11D76
	pop	bx	;@11D7B
	mov	word ptr ds:[LINE_SOURCE], ax	;@11D7C
	mov	ax, word ptr es:[bp+SRC_LINE]	;@11D7F
	mov	word ptr ds:[SOURCE_LINE_NUMBER], ax	;@11D83
	call	READ_LINE	;@11D86
	jb	FAR_READ_SOURCE_LINE	;@11D89
	retf	;@11D8B

; FAR_SOURCE_DEPTH: a far entry for SOURCE_DEPTH on the current source.
FAR_SOURCE_DEPTH:	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]	;@11D8C
	push	cs	;@11D8F
	call	HANDLE_ADDRESS	;@11D90
	call	SOURCE_DEPTH	;@11D93
	retf	;@11D96

; SET_SOURCE_INDEX: the source ES:BP's file number (+16h) := AX.
SET_SOURCE_INDEX:	mov	word ptr es:[bp+SRC_FILE_INDEX], ax	;@11D97
	retf	;@11D9B

; SOURCE_FILE_LINE: the file place of the line AX of the source context DX (through the macro
; expansions it is inside, each giving its parent's line where it began): DX = the file's source
; record (ES:BP its address) and AX its line there, CX = its file number (SRC_FILE_INDEX); DX and
; CX 0 for none (the command line).
SOURCE_FILE_LINE:	push	ax	;@11D9C
	mov	ax, dx	;@11D9D
	push	cs	;@11D9F
	call	HANDLE_ADDRESS	;@11DA0
	pop	ax	;@11DA3
	mov	cx, dx	;@11DA4
	jcxz	@@1	;@11DA6
	test	byte ptr es:[bp+SRC_KIND], 1	;@11DA8
	jne	@@2	;@11DAD
	mov	cx, word ptr es:[bp+SRC_FILE_INDEX]	;@11DAF
@@1:	retf	;@11DB3
@@2:	mov	ax, word ptr es:[bp+SRC_START_LINE]	;@11DB4
	dec	ax	;@11DB8
	mov	dx, word ptr es:[bp+SRC_PARENT]	;@11DB9
	jmp	SOURCE_FILE_LINE	;@11DBD

; SOURCE_CONTEXT_NAME: the name of the source context DX (a file's or macro's): ES:DI its text, CX
; its length (with its 0), DL 1 for a text source (a macro) and 0 for a file; "Command line" (DL
; 0) for none.
SOURCE_CONTEXT_NAME:	mov	cx, dx	;@11DBF
	jcxz	@@1	;@11DC1
	mov	ax, cx	;@11DC3
	push	cs	;@11DC5
	call	HANDLE_ADDRESS	;@11DC6
	mov	ax, word ptr es:[bp+SRC_NAME]	;@11DC9
	mov	cl, byte ptr es:[bp+SRC_NAME_LENGTH]	;@11DCD
	xor	ch, ch	;@11DD1
	mov	dl, byte ptr es:[bp+SRC_KIND]	;@11DD3
	and	dl, 1	;@11DD7
	jmp	SMALL_HANDLE_ADDRESS	;@11DDA
@@1:	push	ss	;@11DDD
	pop	es	;@11DDE
	mov	di, COMMAND_LINE_TEXT	;@11DDF
	xor	dl, dl	;@11DE2
	retf	;@11DE4

; SOURCE_GOTO_LINE: the source DX positioned at its line AX (SOURCE_SEEK_LINE, then FIND_LINE_END
; over the lines left), so that the next read gives that line again (for /z); DI:SI its file
; position.
SOURCE_GOTO_LINE:	push	ax	;@11DE5
	mov	ax, dx	;@11DE6
	push	cs	;@11DE8
	call	HANDLE_ADDRESS	;@11DE9
	pop	ax	;@11DEC
	cmp	ax, word ptr es:[bp+SRC_LINE]	;@11DED
	jb	@@4	;@11DF1
	sub	ax, word ptr es:[bp+SRC_LINE]	;@11DF3
	push	ax	;@11DF7
	mov	ax, word ptr es:[bp+SRC_LINE]	;@11DF8
	mov	dx, word ptr es:[bp+SRC_FILE_POS]	;@11DFC
	mov	cx, word ptr es:[bp+SRC_FILE_POS+2h]	;@11E00
	add	dx, word ptr es:[bp+SRC_BUFFER_POS]	;@11E04
	adc	cx, 0	;@11E08
@@1:	call	SOURCE_SEEK_LINE	;@11E0B
	pop	cx	;@11E0E
	push	cs	;@11E0F
	call	ADDRESS_HANDLE	;@11E10
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax	;@11E13
	mov	word ptr ds:[SOURCE_LIST_TAIL], ax	;@11E16
	mov	si, word ptr es:[bp+SRC_BUFFER_POS]	;@11E19
	mov	ax, word ptr es:[bp+SRC_BUFFER]	;@11E1D
	push	cs	;@11E21
	call	HANDLE_ADDRESS	;@11E22
	push	es	;@11E25
	pop	ds	;@11E26
	add	si, bp	;@11E27
	add	si, 6	;@11E29
	mov	dx, cx	;@11E2C
	jcxz	@@3	;@11E2E
	push	dx	;@11E30
@@2:	push	cx	;@11E31
	call	FIND_LINE_END	;@11E32
	pop	cx	;@11E35
	loop	@@2	;@11E36
	pop	dx	;@11E38
@@3:	sub	si, bp	;@11E39
	sub	si, 6	;@11E3B
	push	ss	;@11E3E
	pop	ds	;@11E3F
	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]	;@11E40
	push	cs	;@11E43
	call	HANDLE_ADDRESS	;@11E44
	add	word ptr es:[bp+SRC_LINE], dx	;@11E47
	mov	word ptr es:[bp+SRC_BUFFER_POS], si	;@11E4B
	xor	di, di	;@11E4F
	add	si, word ptr es:[bp+SRC_FILE_POS]	;@11E51
	adc	di, word ptr es:[bp+SRC_FILE_POS+2h]	;@11E55
	retf	;@11E59
@@4:	push	ax	;@11E5A
	xor	ax, ax	;@11E5B
	mov	cx, ax	;@11E5D
	mov	dx, ax	;@11E5F
	jmp	@@1	;@11E61

; FAR_SET_SOURCE: the source DX made current (READ_SOURCE_SEGMENT, SOURCE_LIST_TAIL) at line AX
; and place DI:CX (a file position, or a text source's segment and offset; SOURCE_SEEK_LINE).
FAR_SET_SOURCE:	push	ax	;@11E63
	mov	ax, dx	;@11E64
	push	cs	;@11E66
	call	HANDLE_ADDRESS	;@11E67
	pop	ax	;@11E6A
	mov	dx, cx	;@11E6B
	mov	cx, di	;@11E6D
	call	SOURCE_SEEK_LINE	;@11E6F
	push	cs	;@11E72
	call	ADDRESS_HANDLE	;@11E73
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax	;@11E76
	mov	word ptr ds:[SOURCE_LIST_TAIL], ax	;@11E79
	retf	;@11E7C

; FOR_EACH_SOURCE_FILE: the far routine at AX:SI called for every source file.
FOR_EACH_SOURCE_FILE:	mov	word ptr ds:[SOURCE_FILE_CALLBACK], si	;@11E7D
	mov	word ptr ds:[SOURCE_FILE_CALLBACK+2], ax	;@11E81
	mov	cx, word ptr ds:[SOURCE_LIST_HEAD]	;@11E84
@@1:	jcxz	@@3	;@11E88
	mov	ax, cx	;@11E8A
	push	cs	;@11E8C
	call	HANDLE_ADDRESS	;@11E8D
	test	byte ptr es:[bp+SRC_KIND], 1	;@11E90
	jne	@@2	;@11E95
	push	es	;@11E97
	push	bp	;@11E98
	call	dword ptr ds:[SOURCE_FILE_CALLBACK]	;@11E99
	pop	bp	;@11E9D
	pop	es	;@11E9E
@@2:	mov	cx, word ptr es:[bp+SRC_NEXT]	;@11E9F
	jmp	@@1	;@11EA3
@@3:	retf	;@11EA5

; COMPARE_SOURCE_POSITIONS: compare two places in the source, each a context (DX, DI: a file or
; macro expansion, nested through +0Ch, its line at +4) and a line (AX, CX); for different
; contexts they are compared at their common depth.
COMPARE_SOURCE_POSITIONS:	cmp	dx, di	;@11EA6
	jne	@@2	;@11EA8
	cmp	ax, cx	;@11EAA
	retf	;@11EAC
@@1:	cmp	dx, di	;@11EAD
	retf	;@11EAF
@@2:	or	dx, dx	;@11EB0
	je	@@1	;@11EB2
	or	di, di	;@11EB4
	je	@@1	;@11EB6
	push	es	;@11EB8
	push	bp	;@11EB9
	push	si	;@11EBA
	push	dx	;@11EBB
	push	bx	;@11EBC
	push	ax	;@11EBD
	mov	si, dx	;@11EBE
	mov	dx, ax	;@11EC0
	mov	ax, si	;@11EC2
	push	cs	;@11EC4
	call	HANDLE_ADDRESS	;@11EC5
	call	SOURCE_DEPTH	;@11EC8
	push	ax	;@11ECB
	mov	ax, di	;@11ECC
	push	cs	;@11ECE
	call	HANDLE_ADDRESS	;@11ECF
	call	SOURCE_DEPTH	;@11ED2
	pop	bx	;@11ED5
	push	ax	;@11ED6
	push	bx	;@11ED7
@@3:	cmp	ax, bx	;@11ED8
	je	@@5	;@11EDA
	ja	@@4	;@11EDC
	push	ax	;@11EDE
	mov	ax, si	;@11EDF
	push	cs	;@11EE1
	call	HANDLE_ADDRESS	;@11EE2
	pop	ax	;@11EE5
	mov	si, word ptr es:[bp+0Ch]	;@11EE6
	mov	dx, word ptr es:[bp+4]	;@11EEA
	dec	dx	;@11EEE
	dec	bx	;@11EEF
	jmp	@@3	;@11EF0
@@4:	push	ax	;@11EF2
	mov	ax, di	;@11EF3
	push	cs	;@11EF5
	call	HANDLE_ADDRESS	;@11EF6
	pop	ax	;@11EF9
	mov	di, word ptr es:[bp+0Ch]	;@11EFA
	mov	cx, word ptr es:[bp+4]	;@11EFE
	dec	cx	;@11F02
	dec	ax	;@11F03
	jmp	@@3	;@11F04
@@5:	cmp	si, di	;@11F06
	je	@@6	;@11F08
	mov	ax, si	;@11F0A
	push	cs	;@11F0C
	call	HANDLE_ADDRESS	;@11F0D
	mov	si, word ptr es:[bp+0Ch]	;@11F10
	mov	dx, word ptr es:[bp+4]	;@11F14
	dec	dx	;@11F18
	mov	ax, di	;@11F19
	push	cs	;@11F1B
	call	HANDLE_ADDRESS	;@11F1C
	mov	di, word ptr es:[bp+0Ch]	;@11F1F
	mov	cx, word ptr es:[bp+4]	;@11F23
	dec	cx	;@11F27
	jmp	@@5	;@11F28
@@6:	pop	bx	;@11F2A
	pop	ax	;@11F2B
	cmp	dx, cx	;@11F2C
	jne	@@7	;@11F2E
	cmp	bx, ax	;@11F30
@@7:	pop	ax	;@11F32
	pop	bx	;@11F33
	pop	dx	;@11F34
	pop	si	;@11F35
	pop	bp	;@11F36
	pop	es	;@11F37
	retf	;@11F38

; READ_LINE: the next line of the source context ES:BP into DI (CX at most), its line feed made a
; carriage return, reading the next block of the file when needed. In MASM51 mode (MODE_FLAGS 4000h
; clear) a line ending in "\" is joined to the next; a longer line gives "Line too long -
; truncating" (25h). At the end of a nested source (an included file, a macro) carry is set and its
; parent resumed at its place; at the end of the outermost one, "Unexpected end of file encountered"
; (4026h).
READ_LINE:	mov	ax, word ptr es:[bp+SRC_BUFFER]	;@11F39
	and	ax, ax	;@11F3D
	jne	@@1	;@11F3F
	jmp	@@6	;@11F41
@@1:	mov	si, word ptr es:[bp+SRC_BUFFER_POS]	;@11F44
	push	bx	;@11F48
	mov	bx, ax	;@11F49
	rol	bx, 4	;@11F4B
	mov	bp, bx	;@11F4E
	and	bp, -10h	;@11F50
	and	bx, 0Fh	;@11F53
	shl	bx, 1	;@11F56
	mov	ds, word ptr ss:[bx+HEAP_SEGMENTS]	;@11F58
	pop	bx	;@11F5D
	push	ss	;@11F5E
	pop	es	;@11F5F
	mov	dx, di	;@11F60
	add	si, bp	;@11F62
	add	si, 6	;@11F64
@@2:	mov	bx, word ptr ds:[bp+4]	;@11F67
	add	bx, bp	;@11F6B
	sub	bx, si	;@11F6D
	cmp	bx, cx	;@11F6F
	jb	@@10	;@11F71
	mov	ah, 0Ah	;@11F73
@@3:	lodsb	;@11F75
	stosb	;@11F76
	cmp	al, ah	;@11F77
	loopne	@@3	;@11F79
	je	@@4	;@11F7B
	jmp	@@13	;@11F7D
@@4:	mov	byte ptr es:[di-1], 0Dh	;@11F80
	cmp	word ptr es:[di-3], 0D5Ch	;@11F85
	je	@@9	;@11F8B
	cmp	byte ptr es:[di-2], 5Ch	;@11F8D
	je	@@8	;@11F92
@@5:	sub	si, bp	;@11F94
	sub	si, 6	;@11F96
	push	ds	;@11F99
	pop	es	;@11F9A
	push	cs	;@11F9B
	call	ADDRESS_HANDLE	;@11F9C
	push	ss	;@11F9F
	pop	ds	;@11FA0
	push	bx	;@11FA1
	mov	bx, word ptr ds:[READ_SOURCE_SEGMENT]	;@11FA2
	rol	bx, 4	;@11FA6
	mov	bp, bx	;@11FA9
	and	bp, -10h	;@11FAB
	and	bx, 0Fh	;@11FAE
	shl	bx, 1	;@11FB1
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]	;@11FB3
	pop	bx	;@11FB8
	mov	word ptr es:[bp+SRC_BUFFER], ax	;@11FB9
	mov	word ptr es:[bp+SRC_BUFFER_POS], si	;@11FBD
	inc	word ptr es:[bp+SRC_LINE]	;@11FC1
	clc	;@11FC5
	ret	;@11FC6
@@6:	push	cx	;@11FC7
	push	di	;@11FC8
	call	SOURCE_NEXT_BLOCK	;@11FC9
	pop	di	;@11FCC
	pop	cx	;@11FCD
	jb	@@7	;@11FCE
	jmp	READ_LINE	;@11FD0
@@7:	jmp	short @@16	;@11FD3
@@8:	inc	di	;@11FD5
	dec	cx	;@11FD6
@@9:	test	word ptr ss:[MODE_FLAGS], 4000h	;@11FD7
	jne	@@5	;@11FDE
	sub	di, 3	;@11FE0
	cmp	di, dx	;@11FE3
	jb	@@5	;@11FE5
	jmp	short @@14	;@11FE7
@@10:	and	bx, bx	;@11FE9
	je	@@12	;@11FEB
	xchg	cx, bx	;@11FED
	mov	ah, 0Ah	;@11FEF
@@11:	lodsb	;@11FF1
	stosb	;@11FF2
	dec	bx	;@11FF3
	cmp	al, ah	;@11FF4
	loopne	@@11	;@11FF6
	mov	cx, bx	;@11FF8
	je	@@4	;@11FFA
@@12:	push	cx	;@11FFC
	push	dx	;@11FFD
	call	NEXT_TEXT_BLOCK	;@11FFE
	pop	dx	;@12001
	pop	cx	;@12002
	jb	@@15	;@12003
	jcxz	@@13	;@12005
	jmp	@@2	;@12007
@@13:	push	cx	;@1200A
	push	dx	;@1200B
	call	@@21	;@1200C
	pop	dx	;@1200F
	pop	cx	;@12010
	jb	@@15	;@12011
	jmp	@@4	;@12013
@@14:	call	@@5	;@12016
	add	cx, 3	;@12019
	mov	ax, word ptr es:[bp+SRC_LINE]	;@1201C
	jmp	READ_LINE	;@12020
@@15:	push	ss	;@12023
	pop	ds	;@12024
@@16:	push	cx	;@12025
	push	di	;@12026
	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]	;@12027
	push	cs	;@1202A
	call	HANDLE_ADDRESS	;@1202B
	test	byte ptr es:[bp+SRC_KIND], 1	;@1202E
	je	@@17	;@12033
	call	FREE_SOURCE_BLOCKS	;@12035
	jmp	short @@19	;@12038
@@17:	call	UNLINK_SOURCE_BLOCK	;@1203A
	mov	cx, word ptr ds:[BUFFERED_SOURCE_HEAD]	;@1203D
	push	cs	;@12041
	call	ADDRESS_HANDLE	;@12042
	mov	dx, ax	;@12045
	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], dx	;@12047
	mov	word ptr es:[bp+SRC_BUFFERED_PREV], cx	;@1204B
	mov	word ptr es:[bp+SRC_BUFFERED_NEXT], 0	;@1204F
	jcxz	@@18	;@12055
	push	ds	;@12057
	push	bp	;@12058
	push	es	;@12059
	mov	ax, cx	;@1205A
	push	cs	;@1205C
	call	HANDLE_ADDRESS	;@1205D
	push	es	;@12060
	pop	ds	;@12061
	mov	word ptr ds:[bp+1Eh], dx	;@12062
	pop	es	;@12066
	pop	bp	;@12067
	pop	ds	;@12068
	jmp	short @@19	;@12069
@@18:	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], dx	;@1206B
@@19:	mov	bx, word ptr es:[bp+SRC_PARENT]	;@1206F
	or	bx, bx	;@12073
	je	@@20	;@12075
	mov	ax, word ptr es:[bp+SRC_PARENT_LINE]	;@12077
	mov	dx, word ptr es:[bp+SRC_PARENT_PLACE]	;@1207B
	mov	cx, word ptr es:[bp+SRC_PARENT_PLACE+2h]	;@1207F
	mov	word ptr ds:[READ_SOURCE_SEGMENT], bx	;@12083
	push	ax	;@12087
	mov	ax, bx	;@12088
	push	cs	;@1208A
	call	HANDLE_ADDRESS	;@1208B
	pop	ax	;@1208E
	call	SOURCE_SEEK_LINE	;@1208F
	pop	di	;@12092
	pop	cx	;@12093
	stc	;@12094
	ret	;@12095
@@20:	call	far ptr FAR_CHECK_OPEN_BLOCKS	;@12096
	mov	cx, 4026h	;@1209B
	jmp	ERROR_REPORT_FAR	;@1209E
@@21:	mov	al, 0Ah	;@120A1
	dec	di	;@120A3
	stosb	;@120A4
	mov	cx, 25h	;@120A5
	push	ds	;@120A8
	push	bp	;@120A9
	push	si	;@120AA
	push	es	;@120AB
	push	di	;@120AC
	push	ss	;@120AD
	pop	ds	;@120AE
	push	cs	;@120AF
	call	ERROR_REPORT_FAR	;@120B0
	pop	di	;@120B3
	pop	es	;@120B4
	pop	si	;@120B5
	pop	bp	;@120B6
	pop	ds	;@120B7

; FIND_LINE_END, NEXT_TEXT_BLOCK: the end of the line at DS:SI in a text block (its line feed);
; or the next block of a chained text.
FIND_LINE_END:	mov	cx, word ptr ds:[bp+4]	;@120B8
	add	cx, bp	;@120BC
	sub	cx, si	;@120BE
	je	@@2	;@120C0
	mov	ah, 0Ah	;@120C2
@@1:	lodsb	;@120C4
	cmp	al, ah	;@120C5
	loopne	@@1	;@120C7
	je	@@3	;@120C9
@@2:	call	NEXT_TEXT_BLOCK	;@120CB
	jae	FIND_LINE_END	;@120CE
@@3:	ret	;@120D0
NEXT_TEXT_BLOCK:	mov	cx, word ptr ds:[bp]	;@120D1
	jcxz	@@1	;@120D5
	push	es	;@120D7
	mov	ax, cx	;@120D8
	push	cs	;@120DA
	call	HANDLE_ADDRESS	;@120DB
	push	es	;@120DE
	pop	ds	;@120DF
	pop	es	;@120E0
	mov	si, bp	;@120E1
	add	si, 6	;@120E3
	clc	;@120E6
	ret	;@120E7
@@1:	sub	si, bp	;@120E8
	sub	si, 6	;@120EA
	push	ss	;@120ED
	pop	ds	;@120EE
	push	es	;@120EF
	push	di	;@120F0
	mov	ax, word ptr ss:[READ_SOURCE_SEGMENT]	;@120F1
	push	cs	;@120F5
	call	HANDLE_ADDRESS	;@120F6
	mov	word ptr es:[bp+12h], si	;@120F9
	call	SOURCE_NEXT_BLOCK	;@120FD
	jb	@@2	;@12100
	mov	ax, word ptr es:[bp+10h]	;@12102
	push	cs	;@12106
	call	HANDLE_ADDRESS	;@12107
	push	es	;@1210A
	pop	ds	;@1210B
	mov	si, bp	;@1210C
	add	si, 6	;@1210E
	clc	;@12111
@@2:	pop	di	;@12112
	pop	es	;@12113
	ret	;@12114

; SOURCE_DEPTH: AX = how deep the source context ES:BP is nested (its parents through +0Ch).
SOURCE_DEPTH:	xor	ax, ax	;@12115
@@1:	mov	bx, word ptr es:[bp+0Ch]	;@12117
	and	bx, bx	;@1211B
	je	@@2	;@1211D
	push	ax	;@1211F
	mov	ax, bx	;@12120
	push	cs	;@12122
	call	HANDLE_ADDRESS	;@12123
	pop	ax	;@12126
	inc	ax	;@12127
	jmp	@@1	;@12128
@@2:	ret	;@1212A

; TEXT_QUEUE_RESET, TEXT_QUEUE_CLOSE, TEXT_QUEUE_TRIM, TEXT_QUEUE_BLOCK: building the chain of
; text blocks of the source ES:BP (generated lines for QUEUE_TEXT_LINE, or a block read from a
; file by SOURCE_REOPEN), the block being filled at [TEXT_QUEUE_SEG]: RESET aims the chain at the
; source ES:BP's SRC_BLOCKS (nothing freed); CLOSE links the current block into the chain; TRIM
; frees the current block's unused end, links it and ends the chain; BLOCK allocates a new block
; for AX bytes after its 6-byte header, less when the largest free block is smaller (at least 2
; paragraphs) (+2 its size, +4 the offset filled to).
TEXT_QUEUE_RESET:	mov	word ptr ds:[TEXT_QUEUE_SEG], 0	;@1212B
	mov	word ptr ds:[TEXT_QUEUE_PTR], bp	;@12131
	add	word ptr ds:[TEXT_QUEUE_PTR], 10h	;@12135
	mov	word ptr ds:[TEXT_QUEUE_PTR+2], es	;@1213A
	ret	;@1213E
TEXT_QUEUE_CLOSE:	les	di, dword ptr ds:[TEXT_QUEUE_PTR]	;@1213F
	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]	;@12143
	stosw	;@12146
	push	cs	;@12147
	call	HANDLE_ADDRESS	;@12148
	mov	word ptr ds:[TEXT_QUEUE_PTR+2], es	;@1214B
	mov	word ptr ds:[TEXT_QUEUE_PTR], bp	;@1214F
	add	word ptr ds:[TEXT_QUEUE_PTR], 0	;@12153
	mov	word ptr ds:[TEXT_QUEUE_SEG], 0	;@12158
	ret	;@1215E
TEXT_QUEUE_TRIM:	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]	;@1215F
	and	ax, ax	;@12162
	je	@@2	;@12164
	push	cs	;@12166
	call	HANDLE_ADDRESS	;@12167
	mov	ax, word ptr es:[bp+4]	;@1216A
	add	ax, 0Fh	;@1216E
	mov	cl, 4	;@12171
	shr	ax, cl	;@12173
	mov	dx, word ptr es:[bp+2]	;@12175
	shr	dx, cl	;@12179
	sub	dx, ax	;@1217B
	je	@@1	;@1217D
	add	ax, word ptr ds:[TEXT_QUEUE_SEG]	;@1217F
	push	cs	;@12183
	call	FREE_BLOCK	;@12184
	shl	dx, cl	;@12187
	sub	word ptr es:[bp+2], dx	;@12189
@@1:	call	TEXT_QUEUE_CLOSE	;@1218D
@@2:	les	di, dword ptr ds:[TEXT_QUEUE_PTR]	;@12190
	xor	ax, ax	;@12194
	stosw	;@12196
	ret	;@12197
TEXT_QUEUE_BLOCK:	add	ax, 15h	;@12198
	mov	cl, 4	;@1219B
	shr	ax, cl	;@1219D
	push	ax	;@1219F
	push	cs	;@121A0
	call	LARGEST_FREE_BLOCK	;@121A1
	pop	cx	;@121A4
	cmp	ax, cx	;@121A5
	jb	@@1	;@121A7
	mov	ax, cx	;@121A9
@@1:	cmp	ax, 2	;@121AB
	jae	@@2	;@121AE
	mov	ax, 2	;@121B0
@@2:	mov	cx, ax	;@121B3
	push	cs	;@121B5
	call	ALLOC_BLOCK	;@121B6
	mov	word ptr ds:[TEXT_QUEUE_SEG], ax	;@121B9
	push	cs	;@121BC
	call	HANDLE_ADDRESS	;@121BD
	mov	ax, cx	;@121C0
	mov	cl, 4	;@121C2
	shl	ax, cl	;@121C4
	mov	word ptr es:[bp+2], ax	;@121C6
	mov	word ptr es:[bp+4], 6	;@121CA
	ret	;@121D0

; FREE_SOURCE_BLOCKS, SOURCE_RESET_BUFFER: the source ES:BP's chain of text blocks freed
; (SRC_BLOCKS and SRC_BUFFER cleared); or its reading set back to the start of its first text
; block (SRC_BUFFER := SRC_BLOCKS, offset 0).
FREE_SOURCE_BLOCKS:	xor	ax, ax	;@121D1
	mov	word ptr es:[bp+SRC_BUFFER], ax	;@121D3
	xchg	word ptr es:[bp+SRC_BLOCKS], ax	;@121D7
	push	es	;@121DB
	push	bp	;@121DC
@@1:	and	ax, ax	;@121DD
	je	@@2	;@121DF
	push	cs	;@121E1
	call	HANDLE_ADDRESS	;@121E2
	push	word ptr es:[bp]	;@121E5
	mov	dx, word ptr es:[bp+2]	;@121E9
	mov	cl, 4	;@121ED
	shr	dx, cl	;@121EF
	push	cs	;@121F1
	call	FREE_BLOCK	;@121F2
	pop	ax	;@121F5
	jmp	@@1	;@121F6
@@2:	pop	bp	;@121F8
	pop	es	;@121F9
	ret	;@121FA
SOURCE_RESET_BUFFER:	mov	ax, word ptr es:[bp+SRC_BLOCKS]	;@121FB
	mov	word ptr es:[bp+SRC_BUFFER], ax	;@121FF
	mov	word ptr es:[bp+SRC_BUFFER_POS], 0	;@12203
	ret	;@12209

; OPEN_SOURCE_FILE: (re)open the source context ES:BP's file, closing another when too many are
; open: "Can't locate file".
OPEN_SOURCE_FILE:	test	byte ptr es:[bp+SRC_KIND], 80h	;@1220A
	jne	@@2	;@1220F
	cmp	word ptr ds:[OPEN_FILES_LEFT], 0	;@12211
	jne	@@1	;@12216
	push	es	;@12218
	push	bp	;@12219
	call	CLOSE_LRU_FILE	;@1221A
	pop	bp	;@1221D
	pop	es	;@1221E
@@1:	push	es	;@1221F
	push	bp	;@12220
	mov	ax, word ptr es:[bp+SRC_NAME]	;@12221
	push	cs	;@12225
	call	SMALL_HANDLE_ADDRESS	;@12226
	push	ds	;@12229
	push	es	;@1222A
	pop	ds	;@1222B
	mov	dx, di	;@1222C
	mov	al, 0	;@1222E
	push	cs	;@12230
	call	DOS_OPEN	;@12231
	pop	ds	;@12234
	pop	bp	;@12235
	pop	es	;@12236
	jb	@@6	;@12237
	mov	word ptr es:[bp+SRC_HANDLE], bx	;@12239
	or	byte ptr es:[bp+SRC_KIND], 80h	;@1223D
	dec	word ptr ds:[OPEN_FILES_LEFT]	;@12242
	jmp	short @@3	;@12246
@@2:	call	UNLINK_OPEN_FILE	;@12248
@@3:	mov	cx, word ptr ds:[OPEN_FILE_TAIL]	;@1224B
	push	cs	;@1224F
	call	ADDRESS_HANDLE	;@12250
	mov	dx, ax	;@12253
	mov	word ptr ds:[OPEN_FILE_TAIL], dx	;@12255
	mov	word ptr es:[bp+SRC_OPEN_NEXT], cx	;@12259
	mov	word ptr es:[bp+SRC_OPEN_PREV], 0	;@1225D
	jcxz	@@4	;@12263
	push	ds	;@12265
	push	bp	;@12266
	push	es	;@12267
	mov	ax, cx	;@12268
	push	cs	;@1226A
	call	HANDLE_ADDRESS	;@1226B
	push	es	;@1226E
	pop	ds	;@1226F
	mov	word ptr ds:[bp+24h], dx	;@12270
	pop	es	;@12274
	pop	bp	;@12275
	pop	ds	;@12276
	jmp	short @@5	;@12277
@@4:	mov	word ptr ds:[OPEN_FILE_HEAD], dx	;@12279
@@5:	ret	;@1227D
@@6:	push	cs	;@1227E
	call	ADDRESS_HANDLE	;@1227F
	mov	di, ax	;@12282
	mov	cx, 6024h	;@12284
	jmp	ERROR_REPORT_FAR	;@12287

; RELEASE_SOURCE_BUFFER: the source ES:BP's buffer given up: its file position moved to the read
; point (SRC_FILE_POS += SRC_BUFFER_POS) so that it can be read again from there, the end-of-file
; bit (40h) cleared, its blocks freed and their paragraphs returned to SOURCE_PARAS_LEFT, and the
; source taken out of the list of buffered sources (into UNLINK_SOURCE_BLOCK) (formerly
; SOURCE_ADVANCE_POSITION).
RELEASE_SOURCE_BUFFER:	mov	ax, word ptr es:[bp+SRC_BUFFER_POS]	;@1228A
	add	word ptr es:[bp+SRC_FILE_POS], ax	;@1228E
	adc	word ptr es:[bp+SRC_FILE_POS+2h], 0	;@12292
	mov	word ptr es:[bp+SRC_BUFFER_POS], 0	;@12297
	and	byte ptr es:[bp+SRC_KIND], 0BFh	;@1229D
	push	es	;@122A2
	push	bp	;@122A3
	mov	ax, word ptr es:[bp+SRC_BLOCKS]	;@122A4
	push	cs	;@122A8
	call	HANDLE_ADDRESS	;@122A9
	mov	dx, word ptr es:[bp+2]	;@122AC
	pop	bp	;@122B0
	pop	es	;@122B1
	mov	cl, 4	;@122B2
	shr	dx, cl	;@122B4
	add	word ptr ds:[SOURCE_PARAS_LEFT], dx	;@122B6
	call	FREE_SOURCE_BLOCKS	;@122BA

; UNLINK_SOURCE_BLOCK, UNLINK_OPEN_FILE: the source ES:BP taken out of the list of buffered sources
; (+1Eh), or of open files (+22h).
UNLINK_SOURCE_BLOCK:	push	bp	;@122BD
	push	es	;@122BE
	mov	dx, word ptr es:[bp+SRC_BUFFERED_NEXT]	;@122BF
	mov	cx, word ptr es:[bp+SRC_BUFFERED_PREV]	;@122C3
	jcxz	@@1	;@122C7
	push	ds	;@122C9
	mov	ax, cx	;@122CA
	push	cs	;@122CC
	call	HANDLE_ADDRESS	;@122CD
	push	es	;@122D0
	pop	ds	;@122D1
	mov	word ptr ds:[bp+SRC_BUFFERED_NEXT], dx	;@122D2
	pop	ds	;@122D6
	jmp	short @@2	;@122D7
@@1:	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], dx	;@122D9
@@2:	and	dx, dx	;@122DD
	je	@@3	;@122DF
	push	ds	;@122E1
	mov	ax, dx	;@122E2
	push	cs	;@122E4
	call	HANDLE_ADDRESS	;@122E5
	push	es	;@122E8
	pop	ds	;@122E9
	mov	word ptr ds:[bp+SRC_BUFFERED_PREV], cx	;@122EA
	pop	ds	;@122EE
	jmp	short @@4	;@122EF
@@3:	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], cx	;@122F1
@@4:	pop	es	;@122F5
	pop	bp	;@122F6
	ret	;@122F7

; CLOSE_LRU_FILE: close the least recently used source file (it is reopened when needed).
CLOSE_LRU_FILE:	mov	ax, word ptr ds:[OPEN_FILE_HEAD]	;@122F8
	push	cs	;@122FB
	call	HANDLE_ADDRESS	;@122FC
	inc	word ptr ds:[OPEN_FILES_LEFT]	;@122FF
	and	byte ptr es:[bp+3], 7Fh	;@12303
	mov	bx, word ptr es:[bp+26h]	;@12308
	push	cs	;@1230C
	call	DOS_CLOSE	;@1230D
UNLINK_OPEN_FILE:	push	bp	;@12310
	push	es	;@12311
	mov	dx, word ptr es:[bp+SRC_OPEN_NEXT]	;@12312
	mov	cx, word ptr es:[bp+SRC_OPEN_PREV]	;@12316
	jcxz	@@1	;@1231A
	push	ds	;@1231C
	mov	ax, cx	;@1231D
	push	cs	;@1231F
	call	HANDLE_ADDRESS	;@12320
	push	es	;@12323
	pop	ds	;@12324
	mov	word ptr ds:[bp+SRC_OPEN_NEXT], dx	;@12325
	pop	ds	;@12329
	jmp	short @@2	;@1232A
@@1:	mov	word ptr ds:[OPEN_FILE_TAIL], dx	;@1232C
@@2:	and	dx, dx	;@12330
	je	@@3	;@12332
	push	ds	;@12334
	mov	ax, dx	;@12335
	push	cs	;@12337
	call	HANDLE_ADDRESS	;@12338
	push	es	;@1233B
	pop	ds	;@1233C
	mov	word ptr ds:[bp+SRC_OPEN_PREV], cx	;@1233D
	pop	ds	;@12341
	jmp	short @@4	;@12342
@@3:	mov	word ptr ds:[OPEN_FILE_HEAD], cx	;@12344
@@4:	pop	es	;@12348
	pop	bp	;@12349
	ret	;@1234A

; INIT_SOURCE_RECORD: a new source record at AX: its name handle DI, name length DL (with its 0)
; and kind BL; its parent the current source (READ_SOURCE_SEGMENT, with that one's line and
; SOURCE_LINE_NUMBER+1 noted); linked into the source list after SOURCE_LIST_TAIL and made the
; tail. DX = the record, ES:BP its address.
INIT_SOURCE_RECORD:	push	di	;@1234B
	push	cs	;@1234C
	call	HANDLE_ADDRESS	;@1234D
	mov	di, bp	;@12350
	push	es	;@12352
	pop	ds	;@12353
	mov	byte ptr [di+SRC_NAME_LENGTH], dl	;@12354
	pop	word ptr [di+SRC_NAME]	;@12357
	mov	byte ptr [di+SRC_KIND], bl	;@12359
	mov	dx, ax	;@1235C
	xor	ax, ax	;@1235E
	mov	word ptr [di+SRC_LINE], ax	;@12360
	mov	word ptr [di+SRC_BLOCKS], ax	;@12363
	mov	word ptr [di+SRC_PARENT_LINE], ax	;@12366
	mov	cx, word ptr ss:[READ_SOURCE_SEGMENT]	;@12369
	mov	word ptr [di+SRC_PARENT], cx	;@1236E
	jcxz	@@1	;@12371
	mov	ax, cx	;@12373
	push	cs	;@12375
	call	HANDLE_ADDRESS	;@12376
	mov	ax, word ptr es:[bp+SRC_LINE]	;@12379
	mov	word ptr [di+SRC_PARENT_LINE], ax	;@1237D
	mov	ax, word ptr ss:[SOURCE_LINE_NUMBER]	;@12380
	inc	ax	;@12384
	mov	word ptr [di+SRC_START_LINE], ax	;@12385
@@1:	mov	ax, ds	;@12388
	mov	es, ax	;@1238A
	mov	bp, di	;@1238C
	push	ss	;@1238E
	pop	ds	;@1238F
	mov	cx, word ptr ds:[SOURCE_LIST_TAIL]	;@12390
	jcxz	@@2	;@12394
	push	ds	;@12396
	push	bp	;@12397
	push	es	;@12398
	mov	ax, cx	;@12399
	push	cs	;@1239B
	call	HANDLE_ADDRESS	;@1239C
	mov	di, bp	;@1239F
	push	es	;@123A1
	pop	ds	;@123A2
	pop	es	;@123A3
	pop	bp	;@123A4
	mov	cx, word ptr [di+SRC_NEXT]	;@123A5
	mov	word ptr [di+SRC_NEXT], dx	;@123A8
	pop	ds	;@123AB
	jmp	short @@3	;@123AC
@@2:	mov	cx, word ptr ds:[SOURCE_LIST_HEAD]	;@123AE
	mov	word ptr ds:[SOURCE_LIST_HEAD], dx	;@123B2
@@3:	mov	word ptr es:[bp+SRC_NEXT], cx	;@123B6
	mov	word ptr ds:[SOURCE_LIST_TAIL], dx	;@123BA
	ret	;@123BE

; PARENT_SOURCE_PLACE: the source ES:BP's SRC_PARENT_PLACE (+6, +8) set to where its parent was
; reading: a text parent's offset and segment, or a file parent's file position at its read point
; (0 without a parent), for READ_LINE to return to; the parent's line is kept by
; INIT_SOURCE_RECORD.
PARENT_SOURCE_PLACE:	mov	cx, word ptr es:[bp+0Ch]	;@123BF
	xor	ax, ax	;@123C3
	jcxz	@@3	;@123C5
	push	es	;@123C7
	push	bp	;@123C8
	mov	ax, cx	;@123C9
	push	cs	;@123CB
	call	HANDLE_ADDRESS	;@123CC
	mov	ax, word ptr es:[bp+12h]	;@123CF
	test	byte ptr es:[bp+3], 1	;@123D3
	je	@@1	;@123D8
	mov	cx, word ptr es:[bp+14h]	;@123DA
	jmp	short @@2	;@123DE
@@1:	xor	cx, cx	;@123E0
	add	ax, word ptr es:[bp+1Ah]	;@123E2
	adc	cx, word ptr es:[bp+1Ch]	;@123E6
@@2:	pop	bp	;@123EA
	pop	es	;@123EB
@@3:	mov	word ptr es:[bp+6], ax	;@123EC
	mov	word ptr es:[bp+8], cx	;@123F0
	ret	;@123F4

; SOURCE_SEEK_LINE, SOURCE_NEXT_BLOCK, SOURCE_REOPEN_AT, SOURCE_REOPEN: the source ES:BP
; positioned at line AX and place CX:DX (a file position; for a text source its segment and
; offset): within the buffer when it holds that place, else the file (re)opened ("Can't locate
; file" when it cannot be: OPEN_SOURCE_FILE), sought and a block of up to SOURCE_READ_SIZE read
; (fatal code 5 when the seek or read fails; at the end of the file a line feed added and SRC_KIND
; 40h set), the block's paragraphs taken from SOURCE_PARAS_LEFT (the buffers first in
; BUFFERED_SOURCE_HEAD's list released while short) and the source made the newest buffered one.
; SOURCE_NEXT_BLOCK reads the next block from the read point; carry for a text source or after the
; end of the file. SOURCE_REOPEN_AT first gives up the old buffer.
SOURCE_SEEK_LINE:	mov	word ptr es:[bp+SRC_LINE], ax	;@123F5
	test	byte ptr es:[bp+SRC_KIND], 1	;@123F9
	jne	@@1	;@123FE
	cmp	word ptr es:[bp+SRC_BLOCKS], 0	;@12400
	je	SOURCE_REOPEN	;@12405
	mov	si, dx	;@12407
	mov	di, cx	;@12409
	sub	si, word ptr es:[bp+SRC_FILE_POS]	;@1240B
	sbb	di, word ptr es:[bp+SRC_FILE_POS+2h]	;@1240F
	jb	SOURCE_REOPEN_AT	;@12413
	and	di, di	;@12415
	jne	SOURCE_REOPEN_AT	;@12417
	push	es	;@12419
	push	bp	;@1241A
	mov	ax, word ptr es:[bp+SRC_BLOCKS]	;@1241B
	push	cs	;@1241F
	call	HANDLE_ADDRESS	;@12420
	mov	ax, word ptr es:[bp+4]	;@12423
	sub	ax, 6	;@12427
	cmp	si, ax	;@1242A
	pop	bp	;@1242C
	pop	es	;@1242D
	jae	SOURCE_REOPEN_AT	;@1242E
	mov	word ptr es:[bp+SRC_BUFFER_POS], si	;@12430
	ret	;@12434
@@1:	mov	word ptr es:[bp+SRC_BUFFER], cx	;@12435
	mov	word ptr es:[bp+SRC_BUFFER_POS], dx	;@12439
	ret	;@1243D
SOURCE_NEXT_BLOCK:	test	byte ptr es:[bp+SRC_KIND], 41h	;@1243E
	jne	@@1	;@12443
	mov	dx, word ptr es:[bp+SRC_FILE_POS]	;@12445
	mov	cx, word ptr es:[bp+SRC_FILE_POS+2h]	;@12449
	add	dx, word ptr es:[bp+SRC_BUFFER_POS]	;@1244D
	adc	cx, 0	;@12451
	call	@@2	;@12454
	clc	;@12457
	ret	;@12458
@@1:	stc	;@12459
	ret	;@1245A
@@2:	cmp	word ptr es:[bp+SRC_BLOCKS], 0	;@1245B
	je	SOURCE_REOPEN	;@12460
; SOURCE_REOPEN_AT: the source ES:BP's buffer given up first (RELEASE_SOURCE_BUFFER: its blocks
; freed), then SOURCE_REOPEN for the file position CX:DX.
SOURCE_REOPEN_AT:	push	cx	;@12462
	push	dx	;@12463
	call	RELEASE_SOURCE_BUFFER	;@12464
	pop	dx	;@12467
	pop	cx	;@12468
; SOURCE_REOPEN: the source ES:BP's buffer refilled from the file position CX:DX (kept at
; +1Ah): the file reopened, sought (DOS_SEEK) and read into a new text queue block; a seek or read
; error is the fatal error 5.
SOURCE_REOPEN:	mov	word ptr es:[bp+SRC_FILE_POS], dx	;@12469
	mov	word ptr es:[bp+SRC_FILE_POS+2h], cx	;@1246D
	call	TEXT_QUEUE_RESET	;@12471
	call	OPEN_SOURCE_FILE	;@12474
	xor	al, al	;@12477
	mov	bx, word ptr es:[bp+SRC_HANDLE]	;@12479
	mov	dx, word ptr es:[bp+SRC_FILE_POS]	;@1247D
	mov	cx, word ptr es:[bp+SRC_FILE_POS+2h]	;@12481
	push	cs	;@12485
	call	DOS_SEEK	;@12486
	jb	@@2	;@12489
	mov	bx, word ptr es:[bp+SRC_HANDLE]	;@1248B
	mov	si, word ptr es:[bp+SRC_FILE_POS]	;@1248F
	push	es	;@12493
	push	bp	;@12494
	mov	ax, word ptr ds:[SOURCE_READ_SIZE]	;@12495
	push	bx	;@12498
	push	si	;@12499
	call	TEXT_QUEUE_BLOCK	;@1249A
	pop	si	;@1249D
	pop	bx	;@1249E
	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]	;@1249F
	push	cs	;@124A2
	call	HANDLE_ADDRESS	;@124A3
	mov	cx, word ptr es:[bp+2]	;@124A6
	sub	cx, 6	;@124AA
	mov	ax, es	;@124AD
	mov	dx, bp	;@124AF
	add	dx, 6	;@124B1
	cmp	cx, 1000h	;@124B4
	jb	@@1	;@124B8
	add	cx, si	;@124BA
	and	cx, 0F000h	;@124BC
	sub	cx, si	;@124C0
@@1:	push	cs	;@124C2
	call	DOS_READ	;@124C3
	jae	@@3	;@124C6
@@2:	mov	byte ptr ds:[FATAL_ERROR_CODE], 5	;@124C8
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@124CD
	retf	;@124D1
@@3:	mov	si, ax	;@124D2
	add	si, 6	;@124D4
	mov	word ptr es:[bp+4], si	;@124D7
	or	ax, ax	;@124DB
	je	@@4	;@124DD
	cmp	ax, cx	;@124DF
	je	@@7	;@124E1
@@4:	mov	byte ptr es:[bp+si], 0Ah	;@124E3
	inc	word ptr es:[bp+4]	;@124E7
	pop	bp	;@124EB
	pop	es	;@124EC
	or	byte ptr es:[bp+SRC_KIND], 40h	;@124ED
	call	UNLINK_OPEN_FILE	;@124F2
	mov	cx, word ptr ds:[OPEN_FILE_HEAD]	;@124F5
	push	cs	;@124F9
	call	ADDRESS_HANDLE	;@124FA
	mov	dx, ax	;@124FD
	mov	word ptr ds:[OPEN_FILE_HEAD], dx	;@124FF
	mov	word ptr es:[bp+SRC_OPEN_PREV], cx	;@12503
	mov	word ptr es:[bp+SRC_OPEN_NEXT], 0	;@12507
	jcxz	@@5	;@1250D
	push	ds	;@1250F
	push	bp	;@12510
	push	es	;@12511
	mov	ax, cx	;@12512
	push	cs	;@12514
	call	HANDLE_ADDRESS	;@12515
	push	es	;@12518
	pop	ds	;@12519
	mov	word ptr ds:[bp+22h], dx	;@1251A
	pop	es	;@1251E
	pop	bp	;@1251F
	pop	ds	;@12520
	jmp	short @@6	;@12521
@@5:	mov	word ptr ds:[OPEN_FILE_TAIL], dx	;@12523
@@6:	jmp	short @@8	;@12527
@@7:	pop	bp	;@12529
	pop	es	;@1252A
	and	byte ptr es:[bp+SRC_KIND], 0BFh	;@1252B
@@8:	push	es	;@12530
	push	bp	;@12531
	call	TEXT_QUEUE_TRIM	;@12532
	pop	bp	;@12535
	pop	es	;@12536
	call	SOURCE_RESET_BUFFER	;@12537
	push	es	;@1253A
	push	bp	;@1253B
	mov	ax, word ptr es:[bp+SRC_BLOCKS]	;@1253C
	push	cs	;@12540
	call	HANDLE_ADDRESS	;@12541
	mov	ax, word ptr es:[bp+2]	;@12544
	mov	cl, 4	;@12548
	shr	ax, cl	;@1254A
@@9:	cmp	word ptr ds:[SOURCE_PARAS_LEFT], ax	;@1254C
	jb	@@12	;@12550
	sub	word ptr ds:[SOURCE_PARAS_LEFT], ax	;@12552
	pop	bp	;@12556
	pop	es	;@12557
	mov	cx, word ptr ds:[BUFFERED_SOURCE_TAIL]	;@12558
	push	cs	;@1255C
	call	ADDRESS_HANDLE	;@1255D
	mov	dx, ax	;@12560
	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], dx	;@12562
	mov	word ptr es:[bp+SRC_BUFFERED_NEXT], cx	;@12566
	mov	word ptr es:[bp+SRC_BUFFERED_PREV], 0	;@1256A
	jcxz	@@10	;@12570
	push	ds	;@12572
	push	bp	;@12573
	push	es	;@12574
	mov	ax, cx	;@12575
	push	cs	;@12577
	call	HANDLE_ADDRESS	;@12578
	push	es	;@1257B
	pop	ds	;@1257C
	mov	word ptr ds:[bp+20h], dx	;@1257D
	pop	es	;@12581
	pop	bp	;@12582
	pop	ds	;@12583
	jmp	short @@11	;@12584
@@10:	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], dx	;@12586
@@11:	ret	;@1258A
@@12:	push	ax	;@1258B
	mov	ax, word ptr ds:[BUFFERED_SOURCE_HEAD]	;@1258C
	push	cs	;@1258F
	call	HANDLE_ADDRESS	;@12590
	call	RELEASE_SOURCE_BUFFER	;@12593
	pop	ax	;@12596
	jmp	@@9	;@12597

; ALLOC_SOURCE_RECORD: AX = a block of BP paragraphs for a source record (3 for a file, 2 for a
; text source), carved from the source record pool (SOURCE_POOL_SEG; when it has too few left, its
; rest freed and a new pool of up to 200h paragraphs allocated) (formerly SOURCE_BUFFER_ALLOC).
ALLOC_SOURCE_RECORD:	cmp	word ptr ds:[SOURCE_POOL_LEFT], bp	;@12599
	jae	@@2	;@1259D
	push	dx	;@1259F
	mov	dx, word ptr ds:[SOURCE_POOL_LEFT]	;@125A0
	and	dx, dx	;@125A4
	je	@@1	;@125A6
	mov	word ptr ds:[SOURCE_POOL_LEFT], 0	;@125A8
	mov	ax, word ptr ds:[SOURCE_POOL_SEG]	;@125AE
	push	cs	;@125B1
	call	FREE_BLOCK	;@125B2
@@1:	pop	dx	;@125B5
	mov	ax, bp	;@125B6
	mov	cx, 200h	;@125B8
	push	cs	;@125BB
	call	ALLOC_BLOCK	;@125BC
	mov	word ptr ds:[SOURCE_POOL_LEFT], cx	;@125BF
	mov	word ptr ds:[SOURCE_POOL_SEG], ax	;@125C3
@@2:	mov	ax, word ptr ds:[SOURCE_POOL_SEG]	;@125C6
	add	word ptr ds:[SOURCE_POOL_SEG], bp	;@125C9
	sub	word ptr ds:[SOURCE_POOL_LEFT], bp	;@125CD
	ret	;@125D1

; FIND_EARLIER_SOURCE: in a later pass, the source record the earlier pass made at this place: CX
; = the record (ES:BP its address) after SOURCE_LIST_TAIL whose parent is the current source and
; whose parent line is its current line; carry in the first pass, with no current source, or when
; there is none (formerly NOTE_INCLUDE_PLACE).
FIND_EARLIER_SOURCE:	test	byte ptr ds:[PASS_FLAGS], 0Fh	;@125D2
	je	@@2	;@125D7
	mov	cx, word ptr ds:[READ_SOURCE_SEGMENT]	;@125D9
	jcxz	@@2	;@125DD
	mov	ax, cx	;@125DF
	push	cs	;@125E1
	call	HANDLE_ADDRESS	;@125E2
	mov	dx, cx	;@125E5
	mov	ax, word ptr es:[bp+SRC_LINE]	;@125E7
	push	ax	;@125EB
	mov	ax, word ptr ds:[SOURCE_LIST_TAIL]	;@125EC
	push	cs	;@125EF
	call	HANDLE_ADDRESS	;@125F0
	pop	ax	;@125F3
@@1:	mov	cx, word ptr es:[bp+SRC_NEXT]	;@125F4
	jcxz	@@2	;@125F8
	push	ax	;@125FA
	mov	ax, cx	;@125FB
	push	cs	;@125FD
	call	HANDLE_ADDRESS	;@125FE
	pop	ax	;@12601
	cmp	ax, word ptr es:[bp+SRC_PARENT_LINE]	;@12602
	jne	@@1	;@12606
	cmp	dx, word ptr es:[bp+SRC_PARENT]	;@12608
	jne	@@1	;@1260C
	ret	;@1260E
@@2:	stc	;@1260F
	ret	;@12610

; ERRORS_INIT: no errors recorded ([ERROR_LIST_HEAD] on).
ERRORS_INIT:	xor	ax, ax	;@12611
	mov	word ptr ds:[ERROR_LIST_HEAD], ax	;@12613
	mov	word ptr ds:[ERROR_LIST_TAIL], ax	;@12616
	mov	word ptr ds:[ERROR_MERGE_POS], ax	;@12619
	mov	word ptr ds:[NEXT_LISTED_ERROR], ax	;@1261C
	mov	word ptr ds:[RECORDED_ERROR_COUNT], ax	;@1261F
	mov	word ptr ds:[RECORDED_MESSAGE_COUNT], ax	;@12622
	retf	;@12625

; DROP_PASS_ERRORS: before another pass (after OBJ_NEXT_PASS), the errors recorded so far removed
; (unlinked, freed, RECORDED_ERROR_COUNT less 1 each), except fatal ones (4000h), those with no
; source (ERR_SOURCE 0) and codes 17h "Symbol already defined", 2Ah "Symbol already different
; kind", 3Bh "User generated error", 73h, 79h "Reserved word used as symbol" and 8Bh "Module is
; pass dependent"; then ERRORS_REWIND (formerly REPORT_PASS_ERRORS).
DROP_PASS_ERRORS:	mov	ax, word ptr ds:[ERROR_LIST_HEAD]	;@12626
@@1:	and	ax, ax	;@12629
	jne	@@2	;@1262B
	jmp	ERRORS_REWIND	;@1262D
@@2:	push	cs	;@12630
	call	HANDLE_ADDRESS	;@12631
	push	word ptr es:[bp+ERR_NEXT]	;@12634
	mov	cx, word ptr es:[bp+ERR_CODE]	;@12638
	test	cx, 4000h	;@1263C
	jne	@@7	;@12640
	and	cx, 7FFh	;@12642
	cmp	cx, 8Bh	;@12646
	je	@@7	;@1264A
	cmp	cx, 73h	;@1264C
	je	@@7	;@1264F
	cmp	cx, 79h	;@12651
	je	@@7	;@12654
	cmp	cx, 2Ah	;@12656
	je	@@7	;@12659
	cmp	cx, 17h	;@1265B
	je	@@7	;@1265E
	cmp	cx, 3Bh	;@12660
	je	@@7	;@12663
	cmp	word ptr es:[bp+ERR_SOURCE], 0	;@12665
	je	@@7	;@1266A
	push	ax	;@1266C
	push	bp	;@1266D
	push	es	;@1266E
	mov	dx, word ptr es:[bp+ERR_PREV]	;@1266F
	mov	cx, word ptr es:[bp+ERR_NEXT]	;@12673
	jcxz	@@3	;@12677
	push	ds	;@12679
	mov	ax, cx	;@1267A
	push	cs	;@1267C
	call	HANDLE_ADDRESS	;@1267D
	push	es	;@12680
	pop	ds	;@12681
	mov	word ptr ds:[bp+ERR_PREV], dx	;@12682
	pop	ds	;@12686
	jmp	short @@4	;@12687
@@3:	mov	word ptr ds:[ERROR_LIST_TAIL], dx	;@12689
@@4:	and	dx, dx	;@1268D
	je	@@5	;@1268F
	push	ds	;@12691
	mov	ax, dx	;@12692
	push	cs	;@12694
	call	HANDLE_ADDRESS	;@12695
	push	es	;@12698
	pop	ds	;@12699
	mov	word ptr ds:[bp+ERR_NEXT], cx	;@1269A
	pop	ds	;@1269E
	jmp	short @@6	;@1269F
@@5:	mov	word ptr ds:[ERROR_LIST_HEAD], cx	;@126A1
@@6:	pop	es	;@126A5
	pop	bp	;@126A6
	pop	ax	;@126A7
	mov	dx, 1	;@126A8
	push	cs	;@126AB
	call	FREE_BLOCK	;@126AC
	dec	word ptr ds:[RECORDED_ERROR_COUNT]	;@126AF
@@7:	pop	ax	;@126B3
	jmp	@@1	;@126B4

; ERROR_REPORT_FAR: record the error CX for the current line (DI, DX its operands): an error
; record in the list at ERROR_LIST_HEAD/ERROR_LIST_TAIL, or in a later pass merged in by place,
; replacing the same error recorded there before; a fatal error (4000h) is always recorded,
; otherwise it is dropped when the line has a forward reference pending (LINE_STATUS_FLAGS bit 0)
; or, for an error (not a warning, 8000h), when the line already has one (LINE_STATUS_FLAGS 4)
; and MULTERRS is off (MODE_FLAGS 200h); a fatal error then ends the assembly (FATAL_ERROR_CODE
; 0Ah, back to FATAL_EXIT_SP with carry).
ERROR_REPORT_FAR:	test	cx, 4000h	;@126B7
	jne	@@3	;@126BB
	test	cx, 8000h	;@126BD
	jne	@@1	;@126C1
	test	word ptr ds:[MODE_FLAGS], 200h	;@126C3
	jne	@@1	;@126C9
	test	byte ptr ds:[LINE_STATUS_FLAGS], 4	;@126CB
	je	@@1	;@126D0
	retf	;@126D2
@@1:	test	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@126D3
	je	@@2	;@126D8
	retf	;@126DA
@@2:	test	cx, 8000h	;@126DB
	jne	@@3	;@126DF
	or	byte ptr ds:[LINE_STATUS_FLAGS], 4	;@126E1
@@3:	push	es	;@126E6
	push	bp	;@126E7
	push	ax	;@126E8
	push	di	;@126E9
	push	si	;@126EA
	mov	ax, 1	;@126EB
	push	cx	;@126EE
	mov	cx, ax	;@126EF
	push	cs	;@126F1
	call	ALLOC_BLOCK	;@126F2
	pop	cx	;@126F5
	push	cs	;@126F6
	call	HANDLE_ADDRESS	;@126F7
	mov	si, bp	;@126FA
	mov	word ptr es:[si+ERR_CODE], cx	;@126FC
	mov	word ptr es:[si+ERR_ARG], di	;@12700
	mov	word ptr es:[si+ERR_ARG2], dx	;@12704
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@12708
	mov	word ptr es:[si+ERR_LINE], ax	;@1270B
	mov	ax, word ptr ds:[LINE_SOURCE]	;@1270F
	mov	word ptr es:[si+ERR_SOURCE], ax	;@12712
	test	byte ptr ds:[PASS_FLAGS], 0Fh	;@12716
	jne	@@6	;@1271B
	mov	bp, si	;@1271D
	mov	cx, word ptr ds:[ERROR_LIST_TAIL]	;@1271F
	push	cs	;@12723
	call	ADDRESS_HANDLE	;@12724
	mov	dx, ax	;@12727
	mov	word ptr ds:[ERROR_LIST_TAIL], dx	;@12729
	mov	word ptr es:[bp+ERR_PREV], cx	;@1272D
	mov	word ptr es:[bp+ERR_NEXT], 0	;@12731
	jcxz	@@4	;@12737
	push	ds	;@12739
	push	bp	;@1273A
	push	es	;@1273B
	mov	ax, cx	;@1273C
	push	cs	;@1273E
	call	HANDLE_ADDRESS	;@1273F
	push	es	;@12742
	pop	ds	;@12743
	mov	word ptr ds:[bp+ERR_NEXT], dx	;@12744
	pop	es	;@12748
	pop	bp	;@12749
	pop	ds	;@1274A
	jmp	short @@5	;@1274B
@@4:	mov	word ptr ds:[ERROR_LIST_HEAD], dx	;@1274D
@@5:	call	COUNT_ERROR	;@12751
	jmp	@@20	;@12754
@@6:	mov	bx, es	;@12757
	mov	bp, si	;@12759
@@7:	mov	ax, word ptr ds:[ERROR_MERGE_POS]	;@1275B
@@8:	and	ax, ax	;@1275E
	jne	@@9	;@12760
	jmp	@@15	;@12762
@@9:	mov	es, bx	;@12765
	mov	cx, word ptr es:[bp+ERR_LINE]	;@12767
	mov	di, word ptr es:[bp+ERR_SOURCE]	;@1276B
	push	bp	;@1276F
	push	cs	;@12770
	call	HANDLE_ADDRESS	;@12771
	mov	si, bp	;@12774
	pop	bp	;@12776
	mov	ax, word ptr es:[si+ERR_LINE]	;@12777
	mov	dx, word ptr es:[si+ERR_SOURCE]	;@1277B
	push	cs	;@1277F
	call	COMPARE_SOURCE_POSITIONS	;@12780
	ja	@@15	;@12783
	mov	ax, word ptr es:[si+ERR_NEXT]	;@12785
	mov	word ptr ds:[ERROR_MERGE_POS], ax	;@12788
	jne	@@8	;@1278B
	mov	ax, word ptr es:[si+ERR_CODE]	;@1278D
	mov	dx, word ptr es:[si+ERR_ARG]	;@12791
	mov	cx, es	;@12795
	mov	es, bx	;@12797
	cmp	ax, word ptr es:[bp+ERR_CODE]	;@12799
	jne	@@7	;@1279D
	test	ax, 1800h	;@1279F
	je	@@10	;@127A2
	cmp	dx, word ptr es:[bp+ERR_ARG]	;@127A4
	jne	@@7	;@127A8
@@10:	push	bp	;@127AA
	mov	es, cx	;@127AB
	mov	bp, si	;@127AD
	push	bp	;@127AF
	push	es	;@127B0
	mov	dx, word ptr es:[bp+ERR_PREV]	;@127B1
	mov	cx, word ptr es:[bp+ERR_NEXT]	;@127B5
	jcxz	@@11	;@127B9
	push	ds	;@127BB
	mov	ax, cx	;@127BC
	push	cs	;@127BE
	call	HANDLE_ADDRESS	;@127BF
	push	es	;@127C2
	pop	ds	;@127C3
	mov	word ptr ds:[bp+ERR_PREV], dx	;@127C4
	pop	ds	;@127C8
	jmp	short @@12	;@127C9
@@11:	mov	word ptr ds:[ERROR_LIST_TAIL], dx	;@127CB
@@12:	and	dx, dx	;@127CF
	je	@@13	;@127D1
	push	ds	;@127D3
	mov	ax, dx	;@127D4
	push	cs	;@127D6
	call	HANDLE_ADDRESS	;@127D7
	push	es	;@127DA
	pop	ds	;@127DB
	mov	word ptr ds:[bp+ERR_NEXT], cx	;@127DC
	pop	ds	;@127E0
	jmp	short @@14	;@127E1
@@13:	mov	word ptr ds:[ERROR_LIST_HEAD], cx	;@127E3
@@14:	pop	es	;@127E7
	pop	bp	;@127E8
	push	cs	;@127E9
	call	ADDRESS_HANDLE	;@127EA
	pop	bp	;@127ED
	mov	dx, 1	;@127EE
	push	cs	;@127F1
	call	FREE_BLOCK	;@127F2
@@15:	mov	cx, word ptr ds:[ERROR_MERGE_POS]	;@127F5
	mov	es, bx	;@127F9
	mov	si, bp	;@127FB
	push	bp	;@127FD
	push	es	;@127FE
	push	cs	;@127FF
	call	ADDRESS_HANDLE	;@12800
	mov	dx, ax	;@12803
	jcxz	@@16	;@12805
	push	ds	;@12807
	mov	ax, cx	;@12808
	push	cs	;@1280A
	call	HANDLE_ADDRESS	;@1280B
	push	es	;@1280E
	pop	ds	;@1280F
	mov	ax, word ptr ds:[bp+ERR_PREV]	;@12810
	mov	word ptr ds:[bp+ERR_PREV], dx	;@12814
	pop	ds	;@12818
	jmp	short @@17	;@12819
@@16:	mov	ax, word ptr ds:[ERROR_LIST_TAIL]	;@1281B
	mov	word ptr ds:[ERROR_LIST_TAIL], dx	;@1281E
@@17:	and	ax, ax	;@12822
	je	@@18	;@12824
	push	ds	;@12826
	push	cs	;@12827
	call	HANDLE_ADDRESS	;@12828
	push	es	;@1282B
	pop	ds	;@1282C
	mov	word ptr ds:[bp+ERR_NEXT], dx	;@1282D
	pop	ds	;@12831
	jmp	short @@19	;@12832
@@18:	mov	word ptr ds:[ERROR_LIST_HEAD], dx	;@12834
@@19:	pop	es	;@12838
	pop	bp	;@12839
	mov	word ptr es:[bp+ERR_PREV], ax	;@1283A
	mov	word ptr es:[bp+ERR_NEXT], cx	;@1283E
	call	COUNT_ERROR	;@12842
@@20:	mov	ax, word ptr ds:[ERROR_LIST_HEAD]	;@12845
	mov	word ptr ds:[NEXT_LISTED_ERROR], ax	;@12848
	test	word ptr es:[si+ERR_CODE], 4000h	;@1284B
	je	@@21	;@12851
	mov	byte ptr ds:[FATAL_ERROR_CODE], 0Ah	;@12853
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@12858
	stc	;@1285C
	retf	;@1285D
@@21:	pop	si	;@1285E
	pop	di	;@1285F
	pop	ax	;@12860
	pop	bp	;@12861
	pop	es	;@12862
	retf	;@12863

; ERRORS_REWIND: start from the first recorded error again, both for merging the next pass's
; errors (ERROR_MERGE_POS) and for putting them in the listing (NEXT_LISTED_ERROR).
ERRORS_REWIND:	mov	ax, word ptr ds:[ERROR_LIST_HEAD]	;@12864
	mov	word ptr ds:[ERROR_MERGE_POS], ax	;@12867
	mov	word ptr ds:[NEXT_LISTED_ERROR], ax	;@1286A
	retf	;@1286D

; REPORT_ERRORS_HERE: put the recorded errors of the current line into the listing (FORMAT_ERROR,
; LIST_ERROR_TEXT), passing over those of earlier lines unlisted and stopping at the first of a
; later line; NEXT_LISTED_ERROR moved on.
REPORT_ERRORS_HERE:	mov	cx, word ptr ds:[NEXT_LISTED_ERROR]	;@1286E
@@1:	jcxz	@@3	;@12872
	mov	ax, cx	;@12874
	push	cs	;@12876
	call	HANDLE_ADDRESS	;@12877
	mov	si, bp	;@1287A
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@1287C
	mov	dx, word ptr ds:[LINE_SOURCE]	;@1287F
	mov	cx, word ptr es:[si+ERR_LINE]	;@12883
	mov	di, word ptr es:[si+ERR_SOURCE]	;@12887
	push	cs	;@1288B
	call	COMPARE_SOURCE_POSITIONS	;@1288C
	jb	@@3	;@1288F
	jne	@@2	;@12891
	push	es	;@12893
	push	si	;@12894
	call	FORMAT_ERROR	;@12895
	mov	si, 4F04h	;@12898
	push	cs	;@1289B
	call	LIST_ERROR_TEXT	;@1289C
	pop	si	;@1289F
	pop	es	;@128A0
@@2:	mov	cx, word ptr es:[si+ERR_NEXT]	;@128A1
	mov	word ptr ds:[NEXT_LISTED_ERROR], cx	;@128A4
	jmp	@@1	;@128A8
@@3:	retf	;@128AA

; REPORT_ERRORS: report the recorded errors, each through PRINT_ERROR and the routine SI
; ([ERROR_PRINT_ROUTINE]), at most MAX_RECORDED_MESSAGES messages and MAX_RECORDED_ERRORS errors
; (warnings not counted); past a limit, error 56h ("Too many errors or warnings") at that place,
; then only the fatal ones.
REPORT_ERRORS:	mov	word ptr ds:[ERROR_PRINT_ROUTINE], si	;@128AB
	mov	ax, word ptr ds:[MAX_RECORDED_MESSAGES]	;@128AF
	mov	word ptr ds:[MESSAGES_TO_REPORT], ax	;@128B2
	mov	ax, word ptr ds:[MAX_RECORDED_ERRORS]	;@128B5
	mov	word ptr ds:[ERRORS_TO_REPORT], ax	;@128B8
	mov	cx, word ptr ds:[ERROR_LIST_HEAD]	;@128BB
@@1:	jcxz	@@3	;@128BF
	mov	ax, cx	;@128C1
	push	cs	;@128C3
	call	HANDLE_ADDRESS	;@128C4
	mov	si, bp	;@128C7
	cmp	word ptr ds:[MESSAGES_TO_REPORT], 0	;@128C9
	je	@@4	;@128CE
	test	word ptr es:[si+ERR_CODE], 8000h	;@128D0
	jne	@@2	;@128D6
	cmp	word ptr ds:[ERRORS_TO_REPORT], 0	;@128D8
	je	@@4	;@128DD
	dec	word ptr ds:[ERRORS_TO_REPORT]	;@128DF
@@2:	dec	word ptr ds:[MESSAGES_TO_REPORT]	;@128E3
	push	es	;@128E7
	push	si	;@128E8
	call	PRINT_ERROR	;@128E9
	pop	si	;@128EC
	pop	es	;@128ED
	mov	cx, word ptr es:[si+ERR_NEXT]	;@128EE
	jmp	@@1	;@128F1
@@3:	retf	;@128F3
@@4:	push	es	;@128F4
	push	si	;@128F5
	mov	ax, 1	;@128F6
	mov	cx, ax	;@128F9
	push	cs	;@128FB
	call	ALLOC_BLOCK	;@128FC
	push	cs	;@128FF
	call	HANDLE_ADDRESS	;@12900
	mov	si, bp	;@12903
	mov	word ptr es:[si+4], 56h	;@12905
	pop	bx	;@1290B
	pop	ds	;@1290C
	mov	ax, word ptr [bx+ERR_LINE]	;@1290D
	mov	word ptr es:[si+8], ax	;@12910
	mov	ax, word ptr [bx+ERR_SOURCE]	;@12914
	mov	word ptr es:[si+6], ax	;@12917
	push	ds	;@1291B
	push	bx	;@1291C
	push	ss	;@1291D
	pop	ds	;@1291E
	push	es	;@1291F
	push	si	;@12920
	call	PRINT_ERROR	;@12921
	pop	si	;@12924
	pop	es	;@12925
	mov	bp, si	;@12926
	push	cs	;@12928
	call	ADDRESS_HANDLE	;@12929
	mov	dx, 1	;@1292C
	push	cs	;@1292F
	call	FREE_BLOCK	;@12930
	pop	si	;@12933
	pop	es	;@12934
@@5:	test	word ptr es:[si+4], 4000h	;@12935
	je	@@6	;@1293B
	push	es	;@1293D
	push	si	;@1293E
	call	PRINT_ERROR	;@1293F
	pop	si	;@12942
	pop	es	;@12943
@@6:	mov	ax, word ptr es:[si]	;@12944
	and	ax, ax	;@12947
	je	@@3	;@12949
	push	cs	;@1294B
	call	HANDLE_ADDRESS	;@1294C
	mov	si, bp	;@1294F
	jmp	@@5	;@12951

; ERROR_SOURCE_LINE: (/z) the source line an error belongs to, read again from its file.
ERROR_SOURCE_LINE:	push	es	;@12953
	push	si	;@12954
	mov	dx, word ptr es:[si+ERR_SOURCE]	;@12955
	mov	ax, word ptr es:[si+ERR_LINE]	;@12959
	push	cs	;@1295D
	call	SOURCE_FILE_LINE	;@1295E
	and	dx, dx	;@12961
	je	@@3	;@12963
	push	cs	;@12965
	call	SOURCE_GOTO_LINE	;@12966
	mov	di, 4F04h	;@12969
	mov	cx, 100h	;@1296C
	push	cs	;@1296F
	call	FAR_READ_SOURCE_LINE	;@12970
	push	ds	;@12973
	pop	es	;@12974
	mov	si, 4F04h	;@12975
	mov	di, si	;@12978
@@1:	lodsb	;@1297A
	cmp	al, 0Dh	;@1297B
	je	@@4	;@1297D
	cmp	al, 9	;@1297F
	je	@@2	;@12981
	cmp	al, 20h	;@12983
	jb	@@1	;@12985
@@2:	stosb	;@12987
	jmp	@@1	;@12988
@@3:	push	ds	;@1298A
	pop	es	;@1298B
	mov	di, 4F04h	;@1298C
@@4:	xor	al, al	;@1298F
	stosb	;@12991
	pop	si	;@12992
	pop	es	;@12993
	ret	;@12994

; FORMAT_ERROR: the error ES:SI's message line at 4F04h: its kind's prefix (fatal 4000h, warning
; 8000h, else error), the file and line, the macro and its line when the error is inside a macro
; expansion, and the message (01h and a pointer to it), followed by the symbol's name (code
; 1000h), a source's name (2000h) or " by n bytes" (800h) from its operands; ended by 0, DI just
; past it.
FORMAT_ERROR:	mov	bp, si	;@12995
	mov	bx, 4F04h	;@12997
	test	word ptr es:[bp+ERR_CODE], 4000h	;@1299A
	mov	si, FATAL_PREFIX	;@129A0
	jne	@@1	;@129A3
	test	word ptr es:[bp+ERR_CODE], 8000h	;@129A5
	mov	si, ERROR_PREFIX	;@129AB
	je	@@1	;@129AE
	mov	si, WARNING_PREFIX	;@129B0
@@1:	call	APPEND_STRING_BX	;@129B3
	push	es	;@129B6
	push	bp	;@129B7
	mov	ax, word ptr es:[bp+ERR_LINE]	;@129B8
	mov	dx, word ptr es:[bp+ERR_SOURCE]	;@129BC
	push	cs	;@129C0
	call	SOURCE_FILE_LINE	;@129C1
	push	ax	;@129C4
	push	cs	;@129C5
	call	SOURCE_CONTEXT_NAME	;@129C6
	pop	ax	;@129C9
	call	APPEND_SOURCE_PLACE	;@129CA
	pop	bp	;@129CD
	pop	es	;@129CE
	push	es	;@129CF
	push	bp	;@129D0
	mov	ax, word ptr es:[bp+ERR_LINE]	;@129D1
	mov	dx, word ptr es:[bp+ERR_SOURCE]	;@129D5
	push	ax	;@129D9
	push	cs	;@129DA
	call	SOURCE_CONTEXT_NAME	;@129DB
	pop	ax	;@129DE
	and	dl, dl	;@129DF
	je	@@2	;@129E1
	call	APPEND_SOURCE_PLACE	;@129E3
@@2:	pop	bp	;@129E6
	pop	es	;@129E7
	mov	ax, word ptr es:[bp+ERR_CODE]	;@129E8
	and	ax, 7FFh	;@129EC
	shl	ax, 1	;@129EF
	mov	si, ax	;@129F1
	mov	si, word ptr [si+ERROR_MESSAGES]	;@129F3
	mov	byte ptr [bx], 1	;@129F7
	inc	bx	;@129FA
	mov	word ptr [bx], si	;@129FB
	add	bx, 2	;@129FD
	test	word ptr es:[bp+ERR_CODE], 1000h	;@12A00
	je	@@3	;@12A06
	mov	si, COLON_SPACE_TEXT	;@12A08
	call	APPEND_STRING_BX	;@12A0B
	push	es	;@12A0E
	push	bp	;@12A0F
	mov	ax, word ptr es:[bp+ERR_ARG]	;@12A10
	push	cs	;@12A14
	call	HANDLE_ADDRESS	;@12A15
	call	far ptr FAR_SYMBOL_NAME_2	;@12A18
	call	APPEND_TRIMMED	;@12A1D
	pop	bp	;@12A20
	pop	es	;@12A21
	jmp	short @@6	;@12A22
@@3:	test	word ptr es:[bp+ERR_CODE], 2000h	;@12A24
	je	@@4	;@12A2A
	mov	si, COLON_SPACE_TEXT	;@12A2C
	call	APPEND_STRING_BX	;@12A2F
	push	es	;@12A32
	push	bp	;@12A33
	mov	dx, word ptr es:[bp+ERR_ARG]	;@12A34
	push	cs	;@12A38
	call	SOURCE_CONTEXT_NAME	;@12A39
	mov	si, di	;@12A3C
	call	APPEND_ES_STRING	;@12A3E
	pop	bp	;@12A41
	pop	es	;@12A42
	jmp	short @@6	;@12A43
@@4:	test	word ptr es:[bp+ERR_CODE], 800h	;@12A45
	je	@@6	;@12A4B
	mov	si, BY_TEXT	;@12A4D
	call	APPEND_STRING_BX	;@12A50
	mov	cx, word ptr es:[bp+ERR_ARG2]	;@12A53
	jcxz	@@5	;@12A57
	mov	ax, cx	;@12A59
	call	APPEND_HEX_WORD	;@12A5B
@@5:	mov	ax, word ptr es:[bp+ERR_ARG]	;@12A5E
	call	APPEND_HEX_WORD	;@12A62
	mov	si, H_BYTES_TEXT	;@12A65
	call	APPEND_STRING_BX	;@12A68
@@6:	mov	byte ptr [bx], 0	;@12A6B
	inc	bx	;@12A6E
	mov	di, bx	;@12A6F
	ret	;@12A71

; APPEND_SOURCE_PLACE: append to the message line at [BX] the zero-ended name at ES:DI, then "(n)
; " where n is AX+1 (AX is a zero-based line), or ": " when ES is DGROUP (the "Command line" text
; from SOURCE_CONTEXT_NAME). BX is left past the text.
APPEND_SOURCE_PLACE:	mov	cx, ax	;@12A72
	mov	si, di	;@12A74
	call	APPEND_ES_STRING	;@12A76
	mov	ax, es	;@12A79
	mov	si, ds	;@12A7B
	cmp	ax, si	;@12A7D
	mov	al, 3Ah	;@12A7F
	je	@@1	;@12A81
	mov	byte ptr [bx], 28h	;@12A83
	inc	bx	;@12A86
	mov	ax, cx	;@12A87
	inc	ax	;@12A89
	call	APPEND_DECIMAL	;@12A8A
	mov	al, 29h	;@12A8D
@@1:	mov	byte ptr [bx], al	;@12A8F
	inc	bx	;@12A91
	mov	byte ptr [bx], 20h	;@12A92
	inc	bx	;@12A95
	ret	;@12A96

; APPEND_HEX_WORD, APPEND_DECIMAL: AX in hex, or in decimal, at [BX] on.
APPEND_HEX_WORD:	xchg	al, ah	;@12A97
	call	@@1	;@12A99
	mov	al, ah	;@12A9C
@@1:	mov	ch, al	;@12A9E
	mov	cl, 4	;@12AA0
	shr	al, cl	;@12AA2
	call	@@2	;@12AA4
	mov	al, ch	;@12AA7
	and	al, 0Fh	;@12AA9
@@2:	add	al, 30h	;@12AAB
	cmp	al, 39h	;@12AAD
	jbe	@@3	;@12AAF
	add	al, 7	;@12AB1
@@3:	mov	byte ptr [bx], al	;@12AB3
	inc	bx	;@12AB5
	ret	;@12AB6
APPEND_DECIMAL:	mov	ch, 30h	;@12AB7
	mov	si, 2710h	;@12AB9
	call	@@1	;@12ABC
	mov	si, 3E8h	;@12ABF
	call	@@1	;@12AC2
	mov	si, 64h	;@12AC5
	call	@@1	;@12AC8
	mov	si, 0Ah	;@12ACB
	call	@@1	;@12ACE
	mov	si, 1	;@12AD1
	mov	ch, 0FFh	;@12AD4
@@1:	mov	cl, 2Fh	;@12AD6
@@2:	inc	cl	;@12AD8
	sub	ax, si	;@12ADA
	jae	@@2	;@12ADC
	add	ax, si	;@12ADE
	cmp	cl, ch	;@12AE0
	je	@@3	;@12AE2
	mov	ch, 0FFh	;@12AE4
	mov	byte ptr [bx], cl	;@12AE6
	inc	bx	;@12AE8
@@3:	ret	;@12AE9

; APPEND_ES_STRING, APPEND_STRING_BX: copy the zero-ended string at ES:SI (or DS:SI) to [BX] on,
; BX left at its end (for building a message line).
APPEND_ES_STRING:	mov	al, byte ptr es:[si]	;@12AEA
	and	al, al	;@12AED
	je	APPEND_STRING_BX_RET	;@12AEF
	mov	byte ptr [bx], al	;@12AF1
	inc	bx	;@12AF3
	inc	si	;@12AF4
	jmp	APPEND_ES_STRING	;@12AF5
APPEND_STRING_BX:	mov	al, byte ptr [si]	;@12AF7
	and	al, al	;@12AF9
	je	APPEND_STRING_BX_RET	;@12AFB
	mov	byte ptr [bx], al	;@12AFD
	inc	bx	;@12AFF
	inc	si	;@12B00
	jmp	APPEND_STRING_BX	;@12B01

; APPEND_STRING_BX_RET: return: a jump island placed after APPEND_STRING_BX.
APPEND_STRING_BX_RET:	ret	;@12B03

; APPEND_TRIMMED: the CX characters at ES:DI to [BX] on, without leading blanks, controls as
; blanks.
APPEND_TRIMMED:	jcxz	@@4	;@12B04
@@1:	mov	al, byte ptr es:[di]	;@12B06
	cmp	al, 21h	;@12B09
	jae	@@3	;@12B0B
	inc	di	;@12B0D
	loop	@@1	;@12B0E
	ret	;@12B10
@@2:	mov	al, byte ptr es:[di]	;@12B11
	cmp	al, 20h	;@12B14
	jae	@@3	;@12B16
	mov	al, 20h	;@12B18
@@3:	mov	byte ptr [bx], al	;@12B1A
	inc	bx	;@12B1C
	inc	di	;@12B1D
	loop	@@2	;@12B1E
@@4:	ret	;@12B20

; COUNT_ERROR: count the error record ES:SI. RECORDED_MESSAGE_COUNT goes up by one, and so does
; RECORDED_ERROR_COUNT unless ERR_CODE has 8000h (a warning). Each count is kept no higher than
; its most allowed (MAX_RECORDED_MESSAGES, MAX_RECORDED_ERRORS).
COUNT_ERROR:	inc	word ptr ds:[RECORDED_MESSAGE_COUNT]	;@12B21
	mov	ax, word ptr ds:[MAX_RECORDED_MESSAGES]	;@12B25
	cmp	ax, word ptr ds:[RECORDED_MESSAGE_COUNT]	;@12B28
	jae	@@1	;@12B2C
	mov	word ptr ds:[RECORDED_MESSAGE_COUNT], ax	;@12B2E
@@1:	test	word ptr es:[si+4], 8000h	;@12B31
	jne	@@2	;@12B37
	inc	word ptr ds:[RECORDED_ERROR_COUNT]	;@12B39
	mov	ax, word ptr ds:[MAX_RECORDED_ERRORS]	;@12B3D
	cmp	ax, word ptr ds:[RECORDED_ERROR_COUNT]	;@12B40
	jae	@@2	;@12B44
	mov	word ptr ds:[RECORDED_ERROR_COUNT], ax	;@12B46
@@2:	ret	;@12B49

; PRINT_ERROR: one recorded error: its source line under /z, then the message line, through
; the routine at [ERROR_PRINT_ROUTINE].
PRINT_ERROR:	test	word ptr ds:[OPTION_FLAGS], 2000h	;@12B4A
	je	@@1	;@12B50
	call	ERROR_SOURCE_LINE	;@12B52
	mov	bx, 4F04h	;@12B55
	mov	cx, 0FFFFh	;@12B58
	sub	di, bx	;@12B5B
	push	es	;@12B5D
	push	si	;@12B5E
	call	word ptr ds:[ERROR_PRINT_ROUTINE]	;@12B5F
	pop	si	;@12B63
	pop	es	;@12B64
@@1:	push	si	;@12B65
	call	FORMAT_ERROR	;@12B66
	pop	si	;@12B69
	push	di	;@12B6A
	push	word ptr es:[si+ERR_CODE]	;@12B6B
	mov	ax, word ptr es:[si+ERR_LINE]	;@12B6F
	mov	dx, word ptr es:[si+ERR_SOURCE]	;@12B73
	push	cs	;@12B77
	call	SOURCE_FILE_LINE	;@12B78
	pop	cx	;@12B7B
	pop	di	;@12B7C
	mov	bx, 4F04h	;@12B7D
	sub	di, bx	;@12B80
	jmp	word ptr ds:[ERROR_PRINT_ROUTINE]	;@12B82

; OBJ_INIT: an empty object module.
OBJ_INIT:	xor	ax, ax	;@12B86
	mov	word ptr ds:[OBJ_POOL_LEFT], ax	;@12B88
	mov	word ptr ds:[OBJ_ITEM_HEAD], ax	;@12B8B
	mov	word ptr ds:[OBJ_ITEM_TAIL], ax	;@12B8E
	mov	word ptr ds:[OBJ_DATA_BLOCK], ax	;@12B91
	mov	word ptr ds:[DEBUG_STREAM_BLOCK], ax	;@12B94
	mov	word ptr ds:[LINE_SEGMENT], ax	;@12B97
	mov	word ptr ds:[NEXT_TYPE_INDEX], 1Fh	;@12B9A
	retf	;@12BA0

; NEW_OBJ_RECORD_FIELD, NEW_OBJ_STRUC_MEMBER, NEW_OBJ_STRUC_TYPE, NEW_OBJ_UNION_TYPE: object items
; for Turbo Debugger's type information: a record's field (kind 18h), a structure's member (17h), a
; structure or record type (19h), a union type (1Ah).
NEW_OBJ_RECORD_FIELD:	push	bp	;@12BA1
	call	NEW_OBJ_ITEM	;@12BA2
	mov	byte ptr es:[bp+OBJ_KIND], 18h	;@12BA5
	mov	byte ptr es:[bp+0Ch], bl	;@12BAA
	pop	word ptr es:[bp+OBJ_INDEX]	;@12BAE
	retf	;@12BB2
NEW_OBJ_STRUC_MEMBER:	push	bp	;@12BB3
	call	NEW_OBJ_ITEM	;@12BB4
	mov	byte ptr es:[bp+OBJ_KIND], 17h	;@12BB7
	mov	word ptr es:[bp+0Ch], si	;@12BBC
	mov	word ptr es:[bp+0Eh], di	;@12BC0
	pop	word ptr es:[bp+OBJ_INDEX]	;@12BC4
	retf	;@12BC8
NEW_OBJ_STRUC_TYPE:	push	bp	;@12BC9
	call	NEW_OBJ_ITEM	;@12BCA
	mov	byte ptr es:[bp+OBJ_KIND], 19h	;@12BCD
	mov	word ptr es:[bp+0Ch], si	;@12BD2
	mov	word ptr es:[bp+0Eh], di	;@12BD6
	pop	word ptr es:[bp+OBJ_INDEX]	;@12BDA
	retf	;@12BDE
NEW_OBJ_UNION_TYPE:	push	bp	;@12BDF
	call	NEW_OBJ_ITEM	;@12BE0
	mov	byte ptr es:[bp+OBJ_KIND], 1Ah	;@12BE3
	mov	word ptr es:[bp+0Ch], si	;@12BE8
	mov	word ptr es:[bp+0Eh], di	;@12BEC
	pop	word ptr es:[bp+OBJ_INDEX]	;@12BF0
	retf	;@12BF4

; STREAM_NOTE_LINE, STREAM_NOTE_QDEBUG_LINE: a line number noted: STREAM_NOTE_LINE in the line
; stream (DEBUG_STREAM_BLOCK, items of kind 4): a full entry (a 0 byte, file, segment, group,
; offset as two words, line) or, when the file, segment and group are the same and the line is
; 1-0Fh and the offset 0-0Fh past the last, one byte (line step << 4 | offset step), nothing when
; the line is unchanged; STREAM_NOTE_QDEBUG_LINE (below) in the debug entry stream.
STREAM_NOTE_LINE:	cmp	word ptr ds:[DEBUG_STREAM_BLOCK], 0	;@12BF5
	je	@@5	;@12BFA
@@1:	cmp	cx, word ptr ds:[LINE_SEGMENT]	;@12BFC
	jne	@@8	;@12C00
	cmp	bp, word ptr ds:[LINE_GROUP]	;@12C02
	jne	@@8	;@12C06
	cmp	ax, word ptr ds:[LINE_SOURCE_FILE]	;@12C08
	jne	@@8	;@12C0C
	sub	di, word ptr ds:[LINE_NUMBER]	;@12C0E
	je	@@4	;@12C12
	cmp	di, 0Fh	;@12C14
	ja	@@7	;@12C17
	sub	bx, word ptr ds:[LINE_OFFSET]	;@12C19
	sbb	dx, word ptr ds:[LINE_OFFSET+2]	;@12C1D
	jne	@@6	;@12C21
	cmp	bx, 0Fh	;@12C23
	ja	@@6	;@12C26
	add	word ptr ds:[LINE_NUMBER], di	;@12C28
	add	word ptr ds:[LINE_OFFSET], bx	;@12C2C
	adc	word ptr ds:[LINE_OFFSET+2], dx	;@12C30
	mov	ax, di	;@12C34
	mov	cl, 4	;@12C36
	shl	al, cl	;@12C38
	or	al, bl	;@12C3A
@@2:	push	ax	;@12C3C
	mov	ax, word ptr ds:[DEBUG_STREAM_BLOCK]	;@12C3D
	push	cs	;@12C40
	call	HANDLE_ADDRESS	;@12C41
	pop	ax	;@12C44
	mov	di, word ptr es:[bp+6]	;@12C45
	cmp	di, 3FFh	;@12C49
	ja	@@10	;@12C4D
	add	di, bp	;@12C4F
	stosb	;@12C51
@@3:	sub	di, bp	;@12C52
	mov	word ptr es:[bp+6], di	;@12C54
@@4:	retf	;@12C58
@@5:	push	ax	;@12C59
	call	@@12	;@12C5A
	pop	ax	;@12C5D
	jmp	@@1	;@12C5E
@@6:	add	bx, word ptr ds:[LINE_OFFSET]	;@12C60
	adc	dx, word ptr ds:[LINE_OFFSET+2]	;@12C64
@@7:	add	di, word ptr ds:[LINE_NUMBER]	;@12C68
@@8:	mov	word ptr ds:[LINE_SOURCE_FILE], ax	;@12C6C
	mov	word ptr ds:[LINE_SEGMENT], cx	;@12C6F
	mov	word ptr ds:[LINE_GROUP], bp	;@12C73
	mov	word ptr ds:[LINE_OFFSET], bx	;@12C77
	mov	word ptr ds:[LINE_OFFSET+2], dx	;@12C7B
	mov	word ptr ds:[LINE_NUMBER], di	;@12C7F
@@9:	push	di	;@12C83
	push	bp	;@12C84
	push	ax	;@12C85
	mov	ax, word ptr ds:[DEBUG_STREAM_BLOCK]	;@12C86
	push	cs	;@12C89
	call	HANDLE_ADDRESS	;@12C8A
	mov	di, word ptr es:[bp+6]	;@12C8D
	cmp	di, 3F3h	;@12C91
	ja	@@11	;@12C95
	add	di, bp	;@12C97
	xor	al, al	;@12C99
	stosb	;@12C9B
	pop	ax	;@12C9C
	stosw	;@12C9D
	mov	ax, cx	;@12C9E
	stosw	;@12CA0
	pop	ax	;@12CA1
	stosw	;@12CA2
	mov	ax, bx	;@12CA3
	stosw	;@12CA5
	mov	ax, dx	;@12CA6
	stosw	;@12CA8
	pop	ax	;@12CA9
	stosw	;@12CAA
	jmp	@@3	;@12CAB
@@10:	push	ax	;@12CAD
	call	OBJ_DATA_CLOSE_2	;@12CAE
	call	@@12	;@12CB1
	pop	ax	;@12CB4
	jmp	@@2	;@12CB5
@@11:	push	cx	;@12CB7
	push	dx	;@12CB8
	call	OBJ_DATA_CLOSE_2	;@12CB9
	pop	dx	;@12CBC
	pop	cx	;@12CBD
	call	@@12	;@12CBE
	pop	ax	;@12CC1
	pop	bp	;@12CC2
	pop	di	;@12CC3
	jmp	@@9	;@12CC4
@@12:	push	cx	;@12CC6
	push	dx	;@12CC7
	mov	dx, 40h	;@12CC8
	call	OBJ_ALLOC	;@12CCB
	pop	dx	;@12CCE
	pop	cx	;@12CCF
	mov	word ptr ds:[DEBUG_STREAM_BLOCK], ax	;@12CD0
	push	es	;@12CD3
	push	bp	;@12CD4
	push	cs	;@12CD5
	call	HANDLE_ADDRESS	;@12CD6
	mov	byte ptr es:[bp+4], 4	;@12CD9
	mov	byte ptr es:[bp+5], 40h	;@12CDE
	mov	word ptr es:[bp+6], 8	;@12CE3
	pop	bp	;@12CE9
	pop	es	;@12CEA
	ret	;@12CEB

; DEBUG_ENTRY_COMMENT, DEBUG_ENTRY_LOCALS, DEBUG_ENTRY_LOCALS_2, DEBUG_ENTRY_LOCALS_3,
; DEBUG_ENTRY_BEGIN_SCOPE, DEBUG_ENTRY_END_SCOPE, DEBUG_ENTRY_COMMENT_END: entries of the debug
; entry stream (object items of kind 5, written by WRITE_DEBUG_STREAMS through
; DEBUG_STREAM_HANDLERS), by kind (the entry's first byte): 0 a ?DEBUG C record's text (handle AX,
; length CL), 1 its end, 4 a scope begins, 5 a scope ends, 6-8 local symbols.
DEBUG_ENTRY_COMMENT:	push	ax	;@12CEC
	push	cx	;@12CED
	mov	cx, 4	;@12CEE
	call	OBJ_DATA_ROOM	;@12CF1
	pop	cx	;@12CF4
	pop	bx	;@12CF5
	mov	al, 0	;@12CF6
	stosb	;@12CF8
	mov	ax, bx	;@12CF9
	stosw	;@12CFB
	mov	al, cl	;@12CFC
	stosb	;@12CFE
	retf	;@12CFF
DEBUG_ENTRY_LOCALS:	push	di	;@12D00
	push	cx	;@12D01
	push	ax	;@12D02
	mov	cx, 0Fh	;@12D03
	call	OBJ_DATA_ROOM	;@12D06
	mov	al, 6	;@12D09
	stosb	;@12D0B
	pop	ax	;@12D0C
	stosw	;@12D0D
	pop	ax	;@12D0E
	stosw	;@12D0F
	mov	ax, bp	;@12D10
	stosw	;@12D12
	mov	ax, dx	;@12D13
	stosw	;@12D15
	mov	ax, bx	;@12D16
	stosw	;@12D18
	mov	ax, si	;@12D19
	stosw	;@12D1B
	pop	ax	;@12D1C
	stosw	;@12D1D
	retf	;@12D1E
DEBUG_ENTRY_LOCALS_2:	push	di	;@12D1F
	push	cx	;@12D20
	push	ax	;@12D21
	mov	cx, 0Ah	;@12D22
	call	OBJ_DATA_ROOM	;@12D25
	mov	al, 7	;@12D28
	stosb	;@12D2A
	pop	ax	;@12D2B
	stosw	;@12D2C
	pop	ax	;@12D2D
	stosb	;@12D2E
	mov	ax, bp	;@12D2F
	stosw	;@12D31
	mov	ax, si	;@12D32
	stosw	;@12D34
	pop	ax	;@12D35
	stosw	;@12D36
	retf	;@12D37
DEBUG_ENTRY_LOCALS_3:	push	cx	;@12D38
	push	ax	;@12D39
	mov	cx, 6	;@12D3A
	call	OBJ_DATA_ROOM	;@12D3D
	mov	al, 8	;@12D40
	stosb	;@12D42
	pop	ax	;@12D43
	stosw	;@12D44
	pop	ax	;@12D45
	stosb	;@12D46
	mov	ax, bp	;@12D47
	stosw	;@12D49
	retf	;@12D4A

; DEBUG_ENTRY_BEGIN_SCOPE: an entry of kind 4, a scope begins (?DEBUG B, or a PROC with /zi:
; SET_LOCAL_SCOPE_PROC): the data list AX (CURRENT_DATA_LIST) and the location BX:DX; far.
DEBUG_ENTRY_BEGIN_SCOPE:	push	ax	;@12D4B
	mov	cx, 7	;@12D4C
	call	OBJ_DATA_ROOM	;@12D4F
	pop	cx	;@12D52
	mov	al, 4	;@12D53
	stosb	;@12D55
	mov	ax, cx	;@12D56
	stosw	;@12D58
	mov	ax, bx	;@12D59
	stosw	;@12D5B
	mov	ax, dx	;@12D5C
	stosw	;@12D5E
	retf	;@12D5F

; DEBUG_ENTRY_END_SCOPE: an entry of kind 5, a scope ends (?DEBUG E, or ENDP: CLOSE_PROCEDURE): the
; location BX:DX; far.
DEBUG_ENTRY_END_SCOPE:	mov	cx, 5	;@12D60
	call	OBJ_DATA_ROOM	;@12D63
	mov	al, 5	;@12D66
	stosb	;@12D68
	mov	ax, bx	;@12D69
	stosw	;@12D6B
	mov	ax, dx	;@12D6C
	stosw	;@12D6E
	retf	;@12D6F

; DEBUG_ENTRY_COMMENT_END: a one-byte entry of kind 1 in the debug entry stream (OBJ_DATA_ROOM).
; It marks the end of a ?DEBUG C record (QDEBUG_DATA_ENTRY), where STREAM_COMMENT_END finishes the
; record; far.
DEBUG_ENTRY_COMMENT_END:	mov	cx, 1	;@12D70
	call	OBJ_DATA_ROOM	;@12D73
	mov	al, 1	;@12D76
	stosb	;@12D78
	retf	;@12D79

; STREAM_NOTE_QDEBUG_LINE: see the comment at STREAM_NOTE_LINE, above.
STREAM_NOTE_QDEBUG_LINE:	cmp	cx, word ptr ds:[LINE_SEGMENT]	;@12D7A
	jne	@@2	;@12D7E
	cmp	bp, word ptr ds:[LINE_GROUP]	;@12D80
	jne	@@2	;@12D84
	mov	ax, di	;@12D86
	sub	ax, word ptr ds:[LINE_NUMBER]	;@12D88
	cmp	ax, 100h	;@12D8C
	jae	@@2	;@12D8F
	sub	bx, word ptr ds:[LINE_OFFSET]	;@12D91
	sbb	dx, word ptr ds:[LINE_OFFSET+2]	;@12D95
	jne	@@1	;@12D99
	cmp	bx, 100h	;@12D9B
	jae	@@1	;@12D9F
	add	word ptr ds:[LINE_NUMBER], ax	;@12DA1
	add	word ptr ds:[LINE_OFFSET], bx	;@12DA5
	adc	word ptr ds:[LINE_OFFSET+2], dx	;@12DA9
	mov	ah, bl	;@12DAD
	mov	bx, ax	;@12DAF
	mov	cx, 3	;@12DB1
	call	OBJ_DATA_ROOM	;@12DB4
	mov	al, 3	;@12DB7
	stosb	;@12DB9
	mov	al, bl	;@12DBA
	stosb	;@12DBC
	mov	al, bh	;@12DBD
	stosb	;@12DBF
	retf	;@12DC0
@@1:	add	bx, word ptr ds:[LINE_OFFSET]	;@12DC1
	adc	dx, word ptr ds:[LINE_OFFSET+2]	;@12DC5
@@2:	mov	word ptr ds:[LINE_NUMBER], di	;@12DC9
	mov	word ptr ds:[LINE_OFFSET], bx	;@12DCD
	mov	word ptr ds:[LINE_OFFSET+2], dx	;@12DD1
	mov	word ptr ds:[LINE_SEGMENT], cx	;@12DD5
	mov	word ptr ds:[LINE_GROUP], bp	;@12DD9
	mov	cx, 0Bh	;@12DDD
	call	OBJ_DATA_ROOM	;@12DE0
	mov	al, 2	;@12DE3
	stosb	;@12DE5
	mov	ax, bp	;@12DE6
	stosw	;@12DE8
	mov	ax, word ptr ds:[LINE_SEGMENT]	;@12DE9
	stosw	;@12DEC
	mov	ax, word ptr ds:[LINE_NUMBER]	;@12DED
	stosw	;@12DF0
	mov	ax, bx	;@12DF1
	stosw	;@12DF3
	mov	ax, dx	;@12DF4
	stosw	;@12DF6
	retf	;@12DF7

; OBJ_DATA_ROOM: room for CX bytes in the open debug entry block (OBJ_DATA_BLOCK, an object item of
; kind 5; a new one past 400h): ES:DI where they go.
OBJ_DATA_ROOM:	push	bp	;@12DF8
	mov	ax, word ptr ds:[OBJ_DATA_BLOCK]	;@12DF9
	and	ax, ax	;@12DFC
	je	@@2	;@12DFE
	push	cs	;@12E00
	call	HANDLE_ADDRESS	;@12E01
	mov	ax, word ptr es:[bp+6]	;@12E04
	mov	di, bp	;@12E08
	add	di, ax	;@12E0A
	add	ax, cx	;@12E0C
	cmp	ax, 400h	;@12E0E
	ja	@@1	;@12E11
	mov	word ptr es:[bp+6], ax	;@12E13
	pop	bp	;@12E17
	ret	;@12E18
@@1:	push	cx	;@12E19
	push	dx	;@12E1A
	call	OBJ_DATA_CLOSE	;@12E1B
	pop	dx	;@12E1E
	pop	cx	;@12E1F
@@2:	push	cx	;@12E20
	push	dx	;@12E21
	mov	dx, 40h	;@12E22
	call	OBJ_ALLOC	;@12E25
	pop	dx	;@12E28
	pop	cx	;@12E29
	mov	word ptr ds:[OBJ_DATA_BLOCK], ax	;@12E2A
	push	cs	;@12E2D
	call	HANDLE_ADDRESS	;@12E2E
	mov	byte ptr es:[bp+4], 5	;@12E31
	mov	byte ptr es:[bp+5], 40h	;@12E36
	mov	word ptr es:[bp+6], 8	;@12E3B
	pop	bp	;@12E41
	jmp	OBJ_DATA_ROOM	;@12E42

; OBJ_DATA_CLOSE, OBJ_DATA_CLOSE_2, OBJ_DATA_LINK: the open debug entry block ([OBJ_DATA_BLOCK], or
; the line stream block [DEBUG_STREAM_BLOCK]) closed and linked into the item list.
OBJ_DATA_CLOSE_2:	mov	cx, word ptr ds:[DEBUG_STREAM_BLOCK]	;@12E44
	jcxz	OBJ_DATA_CLOSE_RET	;@12E48
	mov	word ptr ds:[DEBUG_STREAM_BLOCK], 0	;@12E4A
	jmp	short OBJ_DATA_LINK	;@12E50
OBJ_DATA_CLOSE:	mov	cx, word ptr ds:[OBJ_DATA_BLOCK]	;@12E52
	jcxz	OBJ_DATA_CLOSE_RET	;@12E56
	mov	word ptr ds:[OBJ_DATA_BLOCK], 0	;@12E58
; OBJ_DATA_LINK: link the block of handle CX at the end of the object item list ([OBJ_ITEM_TAIL],
; or [OBJ_ITEM_HEAD] when empty): its +0 the old tail, +2 zero.
OBJ_DATA_LINK:	mov	ax, cx	;@12E5E
	push	cs	;@12E60
	call	HANDLE_ADDRESS	;@12E61
	mov	cx, word ptr ds:[OBJ_ITEM_TAIL]	;@12E64
	push	cs	;@12E68
	call	ADDRESS_HANDLE	;@12E69
	mov	dx, ax	;@12E6C
	mov	word ptr ds:[OBJ_ITEM_TAIL], dx	;@12E6E
	mov	word ptr es:[bp], cx	;@12E72
	mov	word ptr es:[bp+2], 0	;@12E76
	jcxz	@@1	;@12E7C
	push	ds	;@12E7E
	push	bp	;@12E7F
	push	es	;@12E80
	mov	ax, cx	;@12E81
	push	cs	;@12E83
	call	HANDLE_ADDRESS	;@12E84
	push	es	;@12E87
	pop	ds	;@12E88
	mov	word ptr ds:[bp+OBJ_NEXT], dx	;@12E89
	pop	es	;@12E8D
	pop	bp	;@12E8E
	pop	ds	;@12E8F
	jmp	short OBJ_DATA_CLOSE_RET	;@12E90
@@1:	mov	word ptr ds:[OBJ_ITEM_HEAD], dx	;@12E92
; OBJ_DATA_CLOSE_RET: return: the end of OBJ_DATA_LINK. OBJ_DATA_CLOSE and OBJ_DATA_CLOSE_2 also
; jump here when no block is open (formerly OBJ_DATA_ROOM_RET).
OBJ_DATA_CLOSE_RET:	ret	;@12E96

; NEW_OBJ_DOSSEG, NEW_OBJ_INCLUDELIB, NEW_OBJ_DEPENDENCY, NEW_OBJ_MODULE, NEW_OBJ_GROUP,
; NEW_OBJ_SEGMENT, NEW_OBJ_EXTERN: object items of kinds 10h, 11h, 8, 9, 0Ah, 0 and 0Ch. As for
; NEW_OBJ_ITEM, AX is the handle of the name and CL its length; ES:BP is the item, and AX its
; handle (ADDRESS_HANDLE) except for DOSSEG and INCLUDELIB. A dependency gets the file time BX and
; date DX. A group gets an empty segment list. A segment gets its attributes DL, frame BX and
; class name SI (length CH), with an empty data stream and size 0. An external gets its debug
; type index BP. Far.
NEW_OBJ_DOSSEG:	call	NEW_OBJ_ITEM	;@12E97
	mov	byte ptr es:[bp+OBJ_KIND], 10h	;@12E9A
	retf	;@12E9F
NEW_OBJ_INCLUDELIB:	call	NEW_OBJ_ITEM	;@12EA0
	mov	byte ptr es:[bp+OBJ_KIND], 11h	;@12EA3
	retf	;@12EA8
NEW_OBJ_DEPENDENCY:	call	NEW_OBJ_ITEM	;@12EA9
	mov	byte ptr es:[bp+OBJ_KIND], 8	;@12EAC
	mov	word ptr es:[bp+ODEP_TIME], bx	;@12EB1
	mov	word ptr es:[bp+ODEP_DATE], dx	;@12EB5
	push	cs	;@12EB9
	call	ADDRESS_HANDLE	;@12EBA
	retf	;@12EBD
NEW_OBJ_MODULE:	call	NEW_OBJ_ITEM	;@12EBE
	mov	byte ptr es:[bp+OBJ_KIND], 9	;@12EC1
	push	cs	;@12EC6
	call	ADDRESS_HANDLE	;@12EC7
	retf	;@12ECA
NEW_OBJ_GROUP:	call	NEW_OBJ_ITEM	;@12ECB
	mov	byte ptr es:[bp+OBJ_KIND], 0Ah	;@12ECE
	mov	word ptr es:[bp+OGRP_SEGMENTS], 0	;@12ED3
	push	cs	;@12ED9
	call	ADDRESS_HANDLE	;@12EDA
	retf	;@12EDD
NEW_OBJ_SEGMENT:	call	NEW_OBJ_ITEM	;@12EDE
	mov	byte ptr es:[bp+OBJ_KIND], 0	;@12EE1
	mov	byte ptr es:[bp+OSEG_ATTR], dl	;@12EE6
	mov	word ptr es:[bp+OSEG_FRAME], bx	;@12EEA
	mov	word ptr es:[bp+OSEG_CLASS], si	;@12EEE
	mov	byte ptr es:[bp+OSEG_CLASS_LENGTH], ch	;@12EF2
	xor	ax, ax	;@12EF6
	mov	word ptr es:[bp+OSEG_GROUP_NEXT], ax	;@12EF8
	mov	word ptr es:[bp+OSEG_FIRST], ax	;@12EFC
	mov	word ptr es:[bp+OSEG_LAST], ax	;@12F00
	mov	word ptr es:[bp+OSEG_SIZE], ax	;@12F04
	mov	word ptr es:[bp+OSEG_SIZE_HIGH], ax	;@12F08
	mov	word ptr es:[bp+OSEG_FIXUPS], ax	;@12F0C
	mov	word ptr es:[bp+OSEG_PENDING], ax	;@12F10
	mov	word ptr es:[bp+OSEG_SEARCH], ax	;@12F14
	push	cs	;@12F18
	call	ADDRESS_HANDLE	;@12F19
	retf	;@12F1C
NEW_OBJ_EXTERN:	push	bp	;@12F1D
	call	NEW_OBJ_ITEM	;@12F1E
	mov	byte ptr es:[bp+OBJ_KIND], 0Ch	;@12F21
	pop	word ptr es:[bp+OEXT_TYPE]	;@12F26
	push	cs	;@12F2A
	call	ADDRESS_HANDLE	;@12F2B
	retf	;@12F2E

; NEW_OBJ_COMM, OBJ_WRITE_COMM: a communal variable's object item (kind 0Dh) and its record.
NEW_OBJ_COMM:	push	bp	;@12F2F
	call	NEW_OBJ_ITEM	;@12F30
	mov	byte ptr es:[bp+OBJ_KIND], 0Dh	;@12F33
	pop	word ptr es:[bp+OCOMM_TYPE]	;@12F38
	mov	word ptr es:[bp+OCOMM_COUNT], bx	;@12F3C
	mov	word ptr es:[bp+OCOMM_COUNT_HIGH], dx	;@12F40
	mov	word ptr es:[bp+OCOMM_SIZE], si	;@12F44
	mov	word ptr es:[bp+OCOMM_SIZE_HIGH], di	;@12F48
	mov	byte ptr es:[bp+OCOMM_FAR], ch	;@12F4C
	push	cs	;@12F50
	call	ADDRESS_HANDLE	;@12F51
	retf	;@12F54

; NEW_OBJ_PUBLIC, NEW_OBJ_PUBLICDLL, NEW_OBJ_PUBLIC_REF: an object item (kind 0Bh, 12h or 13h) for a
; public symbol, a PUBLICDLL one, or one only a fixup refers to: its name, segment, group and
; offset.
NEW_OBJ_PUBLIC:	push	bp	;@12F55
	call	NEW_OBJ_ITEM	;@12F56
	mov	byte ptr es:[bp+OBJ_KIND], 0Bh	;@12F59
; NEW_OBJ_PUBLIC_FIELDS: the public item ES:BP's fields filled: DX its segment (OPUB_GROUP), BX its
; group, SI:DI its offset, the stacked word the symbol's number (OPUB_NUMBER).
NEW_OBJ_PUBLIC_FIELDS:	mov	word ptr es:[bp+OPUB_GROUP], dx	;@12F5E
	mov	word ptr es:[bp+OPUB_SEGMENT], bx	;@12F62
	mov	word ptr es:[bp+OPUB_OFFSET], si	;@12F66
	mov	word ptr es:[bp+OPUB_OFFSET_HIGH], di	;@12F6A
	pop	word ptr es:[bp+OPUB_NUMBER]	;@12F6E
	retf	;@12F72
NEW_OBJ_PUBLIC_REF:	push	bp	;@12F73
	call	NEW_OBJ_ITEM	;@12F74
	mov	byte ptr es:[bp+OBJ_KIND], 13h	;@12F77
	jmp	NEW_OBJ_PUBLIC_FIELDS	;@12F7C
NEW_OBJ_PUBLICDLL:	push	bp	;@12F7E
	call	NEW_OBJ_ITEM	;@12F7F
	mov	byte ptr es:[bp+OBJ_KIND], 12h	;@12F82
	jmp	NEW_OBJ_PUBLIC_FIELDS	;@12F87

; NEW_OBJ_LOCALS, NEW_OBJ_LOCALS_2, NEW_OBJ_LOCALS_3, OBJ_WRITE_LOCALS_SEG: object items for Turbo
; Debugger's local symbols (kinds 14h, 15h, 16h), and the writer of kind 14h's.
NEW_OBJ_LOCALS:	push	bp	;@12F89
	call	NEW_OBJ_ITEM	;@12F8A
	mov	byte ptr es:[bp+OBJ_KIND], 14h	;@12F8D
	mov	word ptr es:[bp+0Ah], bx	;@12F92
	mov	word ptr es:[bp+10h], dx	;@12F96
	mov	word ptr es:[bp+0Ch], si	;@12F9A
	mov	word ptr es:[bp+0Eh], di	;@12F9E
	pop	word ptr es:[bp+OBJ_INDEX]	;@12FA2
	retf	;@12FA6
NEW_OBJ_LOCALS_2:	push	bp	;@12FA7
	call	NEW_OBJ_ITEM	;@12FA8
	mov	byte ptr es:[bp+OBJ_KIND], 15h	;@12FAB
	mov	word ptr es:[bp+0Ch], si	;@12FB0
	mov	word ptr es:[bp+0Eh], di	;@12FB4
	pop	word ptr es:[bp+OBJ_INDEX]	;@12FB8
	retf	;@12FBC
NEW_OBJ_LOCALS_3:	push	bp	;@12FBD
	call	NEW_OBJ_ITEM	;@12FBE
	mov	byte ptr es:[bp+OBJ_KIND], 16h	;@12FC1
	pop	word ptr es:[bp+OBJ_INDEX]	;@12FC6
	retf	;@12FCA

; NEW_OBJ_MODEND: the object item (kind 0Eh) for END and its start address. AL is the MODEND type,
; kept at +5: 0 for no start address, 0C1h with one (NOTE_START_ADDRESS). The start address BX:DX
; goes to +6 and +8, and its frame and target object items SI and DI (from SYMBOL_OBJ_ITEM) to +0Ah
; and +0Ch, over the name fields; far.
NEW_OBJ_MODEND:	mov	cx, ax	;@12FCB
	call	NEW_OBJ_ITEM	;@12FCD
	mov	byte ptr es:[bp+OBJ_KIND], 0Eh	;@12FD0
	mov	word ptr es:[bp+OBJ_NAME], bx	;@12FD5
	mov	word ptr es:[bp+OBJ_INDEX], dx	;@12FD9
	mov	word ptr es:[bp+0Ah], si	;@12FDD
	mov	word ptr es:[bp+0Ch], di	;@12FE1
	mov	byte ptr es:[bp+OBJ_NAME_LENGTH], cl	;@12FE5
	retf	;@12FE9

; FLUSH_ALL_SEGMENTS, FLUSH_ALL_SEGMENTS_2: every segment's pending data entries (after the open data
; blocks are closed), or its pending fixups, moved into its stream.
FLUSH_ALL_SEGMENTS:	call	OBJ_DATA_CLOSE	;@12FEA
	call	OBJ_DATA_CLOSE_2	;@12FED
	mov	al, 0	;@12FF0
	mov	bx, 392Bh	;@12FF2
	call	FOR_EACH_OF_KIND_2	;@12FF5
	retf	;@12FF8
; FLUSH_ALL_SEGMENTS_2: every segment's pending fixups moved into its stream
; (SEGMENT_FLUSH_FIXUPS through FOR_EACH_OF_KIND_2).
FLUSH_ALL_SEGMENTS_2:	mov	al, 0	;@12FF9
	mov	bx, 38E0h	;@12FFB
	call	FOR_EACH_OF_KIND_2	;@12FFE
	retf	;@13001

; SEGMENT_MOVE_TO, SEGMENT_ORG_ENTRY: the location in the data list AX (CURRENT_DATA_LIST) moves.
; SEGMENT_MOVE_TO (ORG; closing a segment or structure) raises the list's size (+10h, +12h) to
; DI:SI, the location being left, if that is larger. Outside the end-of-pass replay (PASS_FLAGS
; bit 1), it first flushes the list's pending entries when the new location BX:DX differs from
; DI:SI. SEGMENT_ORG_ENTRY (ORG, from SET_LOCATION) flushes the pending entries and adds a stream
; entry of kind 0Fh for the new location BX:DX (+6, +8). In the replay, it finds the kind 0Fh
; entry already at BX:DX and makes it the pending entry (+1Ch) and search position (+1Ah). Far.
; The store of the location's low word is written with the equate SENT_USED (+6), whose name is
; about a data entry's bytes in use; in a kind 0Fh entry that word is the location's low word.
SEGMENT_MOVE_TO:	push	cs	;@13002
	call	HANDLE_ADDRESS	;@13003
	test	byte ptr ds:[PASS_FLAGS], 2	;@13006
	jne	@@2	;@1300B
	cmp	dx, di	;@1300D
	jne	@@1	;@1300F
	cmp	bx, si	;@13011
	je	@@2	;@13013
@@1:	push	di	;@13015
	call	SEGMENT_FLUSH_PENDING	;@13016
	pop	di	;@13019
@@2:	mov	ax, word ptr es:[bp+10h]	;@1301A
	sub	ax, si	;@1301E
	mov	ax, word ptr es:[bp+12h]	;@13020
	sbb	ax, di	;@13024
	jae	@@3	;@13026
	mov	word ptr es:[bp+10h], si	;@13028
	mov	word ptr es:[bp+12h], di	;@1302C
@@3:	retf	;@13030
SEGMENT_ORG_ENTRY:	push	cs	;@13031
	call	HANDLE_ADDRESS	;@13032
	test	byte ptr ds:[PASS_FLAGS], 2	;@13035
	jne	@@1	;@1303A
	call	SEGMENT_FLUSH_PENDING	;@1303C
	call	SEGMENT_NEW_ENTRY	;@1303F
	mov	byte ptr es:[bp+OBJ_KIND], 0Fh	;@13042
	mov	word ptr es:[bp+SENT_USED], bx	;@13047
	mov	word ptr es:[bp+8], dx	;@1304B
	retf	;@1304F
@@1:	push	es	;@13050
	push	bp	;@13051
	call	SEGMENT_FLUSH_FIXUPS	;@13052
	mov	ax, word ptr es:[bp+1Ch]	;@13055
	or	ax, ax	;@13059
	jne	@@2	;@1305B
	mov	ax, word ptr es:[bp+0Ch]	;@1305D
	jmp	short @@4	;@13061
@@2:	push	cs	;@13063
	call	HANDLE_ADDRESS	;@13064
@@3:	mov	ax, word ptr es:[bp+2]	;@13067
@@4:	or	ax, ax	;@1306B
	je	@@5	;@1306D
	push	cs	;@1306F
	call	HANDLE_ADDRESS	;@13070
	cmp	byte ptr es:[bp+4], 0Fh	;@13073
	jne	@@3	;@13078
	cmp	dx, word ptr es:[bp+8]	;@1307A
	jne	@@3	;@1307E
	cmp	bx, word ptr es:[bp+6]	;@13080
	jne	@@3	;@13084
	push	cs	;@13086
	call	ADDRESS_HANDLE	;@13087
	pop	bp	;@1308A
	pop	es	;@1308B
	mov	word ptr es:[bp+1Ch], ax	;@1308C
	mov	word ptr es:[bp+1Ah], ax	;@13090
@@5:	retf	;@13094

; NEW_DUP_ENTRY: a DUP block's entry (kind 2) in the stream of the data list AX, added after the
; list's pending entries are flushed. It holds the location BX:DX (+6, +8), the count DI:SI (+14h,
; +16h), and an empty item list (+0Ch, which WRITE_DUP_BLOCK walks) with size 0 of its own. AX =
; the entry. In the end-of-pass replay (PASS_FLAGS bit 1), the pending fixups are placed first,
; then the kind 2 entry already at BX:DX is found (the search starts at +1Ch, or at the first
; entry) and made the pending entry and search position (+1Ch, +1Ah). AX = that entry, or 0 when
; there is none. Far. The store of the location's low word is written with the equate SENT_USED
; (+6), whose name is about a data entry's bytes in use; in a kind 2 entry that word is the
; location's low word.
NEW_DUP_ENTRY:	push	cs	;@13095
	call	HANDLE_ADDRESS	;@13096
	test	byte ptr ds:[PASS_FLAGS], 2	;@13099
	jne	@@1	;@1309E
	push	di	;@130A0
	call	SEGMENT_FLUSH_PENDING	;@130A1
	pop	di	;@130A4
	call	SEGMENT_NEW_ENTRY	;@130A5
	mov	byte ptr es:[bp+OBJ_KIND], 2	;@130A8
	mov	word ptr es:[bp+14h], si	;@130AD
	mov	word ptr es:[bp+16h], di	;@130B1
	mov	word ptr es:[bp+SENT_USED], bx	;@130B5
	mov	word ptr es:[bp+8], dx	;@130B9
	xor	ax, ax	;@130BD
	mov	word ptr es:[bp+0Ch], ax	;@130BF
	mov	word ptr es:[bp+0Eh], ax	;@130C3
	mov	word ptr es:[bp+10h], ax	;@130C7
	mov	word ptr es:[bp+12h], ax	;@130CB
	mov	word ptr es:[bp+1Ch], ax	;@130CF
	mov	word ptr es:[bp+1Eh], ax	;@130D3
	mov	word ptr es:[bp+1Ah], ax	;@130D7
	push	cs	;@130DB
	call	ADDRESS_HANDLE	;@130DC
	retf	;@130DF
@@1:	push	es	;@130E0
	push	bp	;@130E1
	call	SEGMENT_FLUSH_FIXUPS	;@130E2
	mov	ax, word ptr es:[bp+1Ch]	;@130E5
	or	ax, ax	;@130E9
	jne	@@4	;@130EB
	mov	ax, word ptr es:[bp+0Ch]	;@130ED
	jmp	short @@3	;@130F1
@@2:	mov	ax, word ptr es:[bp+2]	;@130F3
@@3:	or	ax, ax	;@130F7
	je	@@5	;@130F9
@@4:	push	cs	;@130FB
	call	HANDLE_ADDRESS	;@130FC
	cmp	byte ptr es:[bp+4], 2	;@130FF
	jne	@@2	;@13104
	cmp	dx, word ptr es:[bp+8]	;@13106
	jne	@@2	;@1310A
	cmp	bx, word ptr es:[bp+6]	;@1310C
	jne	@@2	;@13110
	push	cs	;@13112
	call	ADDRESS_HANDLE	;@13113
	pop	bp	;@13116
	pop	es	;@13117
	mov	word ptr es:[bp+1Ch], ax	;@13118
	mov	word ptr es:[bp+1Ah], ax	;@1311C
	retf	;@13120
@@5:	pop	bp	;@13121
	pop	es	;@13122
	retf	;@13123

; NEW_DATA_ENTRY, RESERVE_ENTRY, NEW_FIXUP_ENTRY: segment stream entries: a data list (kind 1,
; location BX:DX, given the next debug type index, two reserved; with AX 0 a stand-alone item, as
; STRUC_TYPE_ITEM makes, else a new entry in the data list AX's stream), room reserved (7), a
; fixup (6).
NEW_DATA_ENTRY:	or	ax, ax	;@13124
	je	@@1	;@13126
	push	cs	;@13128
	call	HANDLE_ADDRESS	;@13129
	call	SEGMENT_NEW_ENTRY	;@1312C
	jmp	short @@2	;@1312F
@@1:	mov	dx, 2	;@13131
	call	OBJ_ALLOC	;@13134
	push	cs	;@13137
	call	HANDLE_ADDRESS	;@13138
@@2:	mov	byte ptr es:[bp+4], 1	;@1313B
	mov	word ptr es:[bp+6], bx	;@13140
	mov	word ptr es:[bp+8], dx	;@13144
	xor	ax, ax	;@13148
	mov	word ptr es:[bp+0Ch], ax	;@1314A
	mov	word ptr es:[bp+0Eh], ax	;@1314E
	mov	word ptr es:[bp+10h], ax	;@13152
	mov	word ptr es:[bp+12h], ax	;@13156
	mov	word ptr es:[bp+1Ch], ax	;@1315A
	mov	word ptr es:[bp+1Eh], ax	;@1315E
	mov	word ptr es:[bp+16h], ax	;@13162
	mov	word ptr es:[bp+18h], ax	;@13166
	mov	word ptr es:[bp+0Ah], ax	;@1316A
	mov	word ptr es:[bp+1Ah], ax	;@1316E
	mov	ax, word ptr ds:[NEXT_TYPE_INDEX]	;@13172
	add	word ptr ds:[NEXT_TYPE_INDEX], 2	;@13175
	mov	word ptr es:[bp+14h], ax	;@1317A
	push	cs	;@1317E
	call	ADDRESS_HANDLE	;@1317F
	retf	;@13182

; NEW_OBJ_ARRAY_TYPE: an object item (kind 1Fh) for an array type (DUP): its count DX:AX and
; element type BX.
NEW_OBJ_ARRAY_TYPE:	call	NEW_OBJ_ITEM	;@13183
	mov	byte ptr es:[bp+OBJ_KIND], 1Fh	;@13186
	mov	word ptr es:[bp+OBJ_NAME], ax	;@1318B
	mov	word ptr es:[bp+OBJ_INDEX], dx	;@1318F
	and	dx, dx	;@13193
	je	SET_TYPE_INDEX	;@13195
	mov	word ptr es:[bp+16h], bx	;@13197
	mov	bx, word ptr ds:[NEXT_TYPE_INDEX]	;@1319B
	mov	word ptr es:[bp+14h], bx	;@1319F
	add	word ptr ds:[NEXT_TYPE_INDEX], 2	;@131A3
	retf	;@131A8

; NEW_OBJ_NEAR_PTR_TYPE, NEW_OBJ_FAR_PTR_TYPE, NEW_OBJ_NEAR32_PTR_TYPE, NEW_OBJ_FAR32_PTR_TYPE:
; object items (kinds 1Bh-1Eh) for a pointer type to the type BX (TD's types 15h, 16h, 18h, 19h),
; each given the next type index.
NEW_OBJ_NEAR_PTR_TYPE:	call	NEW_OBJ_ITEM	;@131A9
	mov	byte ptr es:[bp+OBJ_KIND], 1Bh	;@131AC
; SET_TYPE_INDEX: a type item ES:BP finished: the type BX at +16h, the next type index
; (counted up by one) at +14h; also NEW_OBJ_ARRAY_TYPE's for a count under 10000h.
SET_TYPE_INDEX:	mov	word ptr es:[bp+16h], bx	;@131B1
	mov	bx, word ptr ds:[NEXT_TYPE_INDEX]	;@131B5
	mov	word ptr es:[bp+14h], bx	;@131B9
	inc	word ptr ds:[NEXT_TYPE_INDEX]	;@131BD
	retf	;@131C1
NEW_OBJ_FAR_PTR_TYPE:	call	NEW_OBJ_ITEM	;@131C2
	mov	byte ptr es:[bp+OBJ_KIND], 1Ch	;@131C5
	jmp	SET_TYPE_INDEX	;@131CA
	retf	;@131CC
NEW_OBJ_NEAR32_PTR_TYPE:	call	NEW_OBJ_ITEM	;@131CD
	mov	byte ptr es:[bp+OBJ_KIND], 1Dh	;@131D0
	jmp	SET_TYPE_INDEX	;@131D5
NEW_OBJ_FAR32_PTR_TYPE:	call	NEW_OBJ_ITEM	;@131D7
	mov	byte ptr es:[bp+OBJ_KIND], 1Eh	;@131DA
	jmp	SET_TYPE_INDEX	;@131DF

; NEW_TYPE_INDEXES: BX = two new type indexes (the second for its pointer).
NEW_TYPE_INDEXES:	mov	bx, word ptr ds:[NEXT_TYPE_INDEX]	;@131E1
	add	word ptr ds:[NEXT_TYPE_INDEX], 2	;@131E5
	retf	;@131EA

; RESERVE_ENTRY: unless PASS_FLAGS bit 1 (2) is set (the end-of-pass replay), an entry of kind 7
; (room reserved: BX, DX, CX) added to the segment AX's data stream at its +1Ch, pending data
; flushed around it; far.
RESERVE_ENTRY:	test	byte ptr ds:[PASS_FLAGS], 2	;@131EB
	jne	@@1	;@131F0
	push	cs	;@131F2
	call	HANDLE_ADDRESS	;@131F3
	push	es	;@131F6
	push	bp	;@131F7
	call	SEGMENT_FLUSH_PENDING	;@131F8
	push	dx	;@131FB
	mov	dx, 1	;@131FC
	push	cx	;@131FF
	call	OBJ_ALLOC	;@13200
	pop	cx	;@13203
	push	cs	;@13204
	call	HANDLE_ADDRESS	;@13205
	mov	byte ptr es:[bp+4], 7	;@13208
	mov	byte ptr es:[bp+5], dl	;@1320D
	mov	di, bp	;@13211
	add	di, 8	;@13213
	mov	ax, bx	;@13216
	stosw	;@13218
	pop	ax	;@13219
	stosw	;@1321A
	mov	ax, cx	;@1321B
	stosw	;@1321D
	sub	di, bp	;@1321E
	mov	word ptr es:[bp+6], di	;@13220
	push	cs	;@13224
	call	ADDRESS_HANDLE	;@13225
	pop	bp	;@13228
	pop	es	;@13229
	mov	word ptr es:[bp+1Ch], ax	;@1322A
	call	SEGMENT_FLUSH_PENDING	;@1322E
@@1:	retf	;@13231
; STORE_IN_PLACE: STORE_DATA_BYTES in the end-of-pass replay (PASS_FLAGS bit 1): the CX bytes DS:SI
; written over the data entry (kind 3) already in the stream of the data list ES:BP that holds all
; of them at BX:DX (nothing written otherwise), the search starting at +1Ch (left at the entry
; reached) or the first entry (+0Ch), along each entry's +2.
STORE_IN_PLACE:	mov	ax, word ptr es:[bp+1Ch]	;@13232
	and	ax, ax	;@13236
	jne	@@1	;@13238
	mov	ax, word ptr es:[bp+0Ch]	;@1323A
	jmp	short @@6	;@1323E
@@1:	push	es	;@13240
	push	bp	;@13241
	push	cs	;@13242
	call	HANDLE_ADDRESS	;@13243
	cmp	byte ptr es:[bp+4], 3	;@13246
	jne	@@5	;@1324B
	sub	bx, word ptr es:[bp+8]	;@1324D
	sbb	dx, word ptr es:[bp+0Ah]	;@13251
	jb	@@2	;@13255
	jne	@@4	;@13257
	cmp	bx, word ptr es:[bp+0Ch]	;@13259
	jae	@@4	;@1325D
	mov	di, bp	;@1325F
	add	di, bx	;@13261
	add	di, 0Eh	;@13263
	add	bx, cx	;@13266
	cmp	word ptr es:[bp+0Ch], bx	;@13268
	jb	@@2	;@1326C
	shr	cx, 1	;@1326E
	rep movsw	;@13270
	rcl	cx, 1	;@13272
	rep movsb	;@13274
@@2:	pop	bp	;@13276
	pop	es	;@13277
@@3:	retf	;@13278
@@4:	add	bx, word ptr es:[bp+8]	;@13279
	adc	dx, word ptr es:[bp+0Ah]	;@1327D
@@5:	mov	ax, word ptr es:[bp+2]	;@13281
	pop	bp	;@13285
	pop	es	;@13286
@@6:	and	ax, ax	;@13287
	je	@@3	;@13289
	mov	word ptr es:[bp+1Ch], ax	;@1328B
	jmp	@@1	;@1328F
	even	;@13291

; STORE_DATA_BYTES: CX emitted bytes (DS:SI) at BX:DX stored in the data list AX: for a segment,
; added to its pending data entry (+1Ch) up to 1F2h bytes, else in a new data entry (kind 3); for
; another list, a data entry of their own; in the end-of-pass replay, written in place
; (STORE_IN_PLACE); far.
STORE_DATA_BYTES:	push	cs	;@13292
	call	HANDLE_ADDRESS	;@13293
	test	byte ptr ds:[PASS_FLAGS], 2	;@13296
	jne	STORE_IN_PLACE	;@1329B
	cmp	byte ptr es:[bp+4], 0	;@1329D
	jne	@@1	;@132A2
	mov	ax, word ptr es:[bp+1Ch]	;@132A4
	or	ax, ax	;@132A8
	je	@@3	;@132AA
	push	es	;@132AC
	push	bp	;@132AD
	push	cs	;@132AE
	call	HANDLE_ADDRESS	;@132AF
	sub	bx, word ptr es:[bp+8]	;@132B2
	mov	di, bp	;@132B6
	add	di, bx	;@132B8
	add	bx, cx	;@132BA
	cmp	bx, 1F2h	;@132BC
	ja	@@2	;@132C0
	add	di, 0Eh	;@132C2
	shr	cx, 1	;@132C5
	rep movsw	;@132C7
	rcl	cx, 1	;@132C9
	rep movsb	;@132CB
	sub	di, bp	;@132CD
	mov	word ptr es:[bp+0Ch], bx	;@132CF
	mov	word ptr es:[bp+6], di	;@132D3
	pop	bp	;@132D7
	pop	es	;@132D8
	retf	;@132D9
@@1:	mov	di, dx	;@132DA
	mov	dx, cx	;@132DC
	add	dx, 1Dh	;@132DE
	shr	dx, 1	;@132E1
	shr	dx, 1	;@132E3
	shr	dx, 1	;@132E5
	shr	dx, 1	;@132E7
	call	@@4	;@132E9
	call	SEGMENT_FLUSH_PENDING	;@132EC
	retf	;@132EF
@@2:	add	bx, word ptr es:[bp+8]	;@132F0
	sub	bx, cx	;@132F4
	pop	bp	;@132F6
	pop	es	;@132F7
	call	SEGMENT_FLUSH_PENDING	;@132F8
@@3:	mov	di, dx	;@132FB
	mov	dx, 20h	;@132FD
	call	@@4	;@13300
	retf	;@13303
@@4:	push	es	;@13304
	push	bp	;@13305
	push	cx	;@13306
	call	OBJ_ALLOC	;@13307
	pop	cx	;@1330A
	push	cs	;@1330B
	call	HANDLE_ADDRESS	;@1330C
	mov	byte ptr es:[bp+4], 3	;@1330F
	mov	byte ptr es:[bp+5], dl	;@13314
	push	di	;@13318
	mov	di, bp	;@13319
	add	di, 8	;@1331B
	mov	ax, bx	;@1331E
	stosw	;@13320
	pop	ax	;@13321
	stosw	;@13322
	mov	ax, cx	;@13323
	stosw	;@13325
	shr	cx, 1	;@13326
	rep movsw	;@13328
	rcl	cx, 1	;@1332A
	rep movsb	;@1332C
	sub	di, bp	;@1332E
	mov	word ptr es:[bp+6], di	;@13330
	push	cs	;@13334
	call	ADDRESS_HANDLE	;@13335
	pop	bp	;@13338
	pop	es	;@13339
	mov	word ptr es:[bp+1Ch], ax	;@1333A
	ret	;@1333E

; TRIM_PENDING_DATA: when the data list AX is a segment item (kind 0) with a pending data entry
; (+1Ch), cut that entry to end at the location BX: its byte count (+0Ch) becomes BX less its
; start (+8), and its used size (+6) follows. Otherwise it does nothing. Far. Its only caller is
; TRIM_DATA_AT_LOCATION, which PASS_RUN calls after each line with the location counter (formerly
; SET_STRUC_DATA_END).
TRIM_PENDING_DATA:	push	cs	;@1333F
	call	HANDLE_ADDRESS	;@13340
	cmp	byte ptr es:[bp+4], 0	;@13343
	jne	@@1	;@13348
	mov	ax, word ptr es:[bp+1Ch]	;@1334A
	or	ax, ax	;@1334E
	je	@@1	;@13350
	push	cs	;@13352
	call	HANDLE_ADDRESS	;@13353
	sub	bx, word ptr es:[bp+8]	;@13356
	mov	di, bx	;@1335A
	add	di, 0Eh	;@1335C
	mov	word ptr es:[bp+0Ch], bx	;@1335F
	mov	word ptr es:[bp+6], di	;@13363
@@1:	retf	;@13367
; FIXUP_NOT_FOUND: reached from FIXUP_FIND_BLOCK in the end-of-pass replay when the fixup at DX:BX
; lies before the fixup at DI of the fixup block ES:BP, so it is not in that block. DI is kept as
; the block's search position (+8), and the fixup is then added as a new one to the list's
; pending fixup block (FIXUP_ADD_SMALL) (formerly STORE_DATA_PLACE).
FIXUP_NOT_FOUND:	mov	word ptr es:[bp+8], di	;@13368
	pop	di	;@1336C
; FIXUP_ADD_SMALL: NOTE_DATA_FIXUP's adding of the fixup to the stream ES:BP (popped): appended
; to the pending fixup entry +1Eh (FIXUP_APPEND) or a new one; a list whose +4 is not 0 gets
; its own.
FIXUP_ADD_SMALL:	pop	bp	;@1336D
	pop	es	;@1336E
	cmp	byte ptr es:[bp+OBJ_KIND], 0	;@1336F
	jne	@@1	;@13374
	mov	ax, word ptr es:[bp+OSEG_FIXUPS]	;@13376
	and	ax, ax	;@1337A
	je	@@3	;@1337C
	push	es	;@1337E
	push	bp	;@1337F
	push	cs	;@13380
	call	HANDLE_ADDRESS	;@13381
	push	di	;@13384
	mov	ax, word ptr es:[bp+6]	;@13385
	mov	di, bp	;@13389
	add	di, ax	;@1338B
	add	ax, 9	;@1338D
	cmp	ax, 0D0h	;@13390
	ja	@@2	;@13393
	jmp	FIXUP_APPEND	;@13395
@@1:	mov	ax, dx	;@13398
	mov	dx, 2	;@1339A
	call	NEW_FIXUP_ENTRY	;@1339D
	call	SEGMENT_FLUSH_FIXUPS	;@133A0
	retf	;@133A3
@@2:	pop	di	;@133A4
	pop	bp	;@133A5
	pop	es	;@133A6
	call	SEGMENT_FLUSH_FIXUPS	;@133A7
@@3:	jmp	FIXUP_NEW_ENTRY_2	;@133AA
; FIXUP_FIND_BLOCK: NOTE_DATA_FIXUP's rewrite at a fixup entry ES:BP (kind 6): the 9-byte record
; at offset DX:BX, found from the cursor +8 on, rewritten with CL, DX:BX, SI and the stacked DI.
FIXUP_FIND_BLOCK:	push	di	;@133AD
	mov	di, word ptr es:[bp+6]	;@133AE
	sub	di, 9	;@133B2
	mov	ax, word ptr es:[bp+di+1]	;@133B5
	sub	ax, bx	;@133B9
	mov	ax, word ptr es:[bp+di+3]	;@133BB
	sbb	ax, dx	;@133BF
	jb	@@3	;@133C1
	mov	di, word ptr es:[bp+8]	;@133C3
@@1:	cmp	bx, word ptr es:[bp+di+1]	;@133C7
	mov	ax, dx	;@133CB
	sbb	ax, word ptr es:[bp+di+3]	;@133CD
	jb	FIXUP_NOT_FOUND	;@133D1
	jne	@@2	;@133D3
	cmp	bx, word ptr es:[bp+di+1]	;@133D5
	je	@@4	;@133D9
@@2:	add	di, 9	;@133DB
	jmp	@@1	;@133DE
@@3:	pop	di	;@133E0
	jmp	short FIXUP_ITEM_DONE	;@133E1
@@4:	mov	word ptr es:[bp+8], di	;@133E3
	add	di, bp	;@133E7
	mov	al, cl	;@133E9
	stosb	;@133EB
	mov	ax, bx	;@133EC
	stosw	;@133EE
	mov	ax, dx	;@133EF
	stosw	;@133F1
	mov	ax, si	;@133F2
	stosw	;@133F4
	pop	ax	;@133F5
	stosw	;@133F6
; FIXUP_FIND_DONE: pop the stream ES:BP, then a far return.
FIXUP_FIND_DONE:	pop	bp	;@133F7
	pop	es	;@133F8
; FIXUP_SEARCH_RETF: return (far): the end of FIXUP_FIND_DONE. FIXUP_LINK_NEXT also jumps here
; when FIXUP_IN_PLACE's search reaches the end of the stream (formerly NEW_OBJ_EXTERN_RETF).
FIXUP_SEARCH_RETF:	retf	;@133F9
; FIXUP_IN_PLACE: NOTE_DATA_FIXUP in the end-of-pass replay (PASS_FLAGS bit 1): the fixup at BX:DX
; looked for among the stream ES:BP's data entries (kind 3) and fixup blocks (kind 6), the search
; starting at the last place (its cursor +1Ah) or the first entry (+0Ch): one already at BX:DX is
; rewritten, else it is added as a new fixup (FIXUP_ADD_SMALL).
FIXUP_IN_PLACE:	mov	ax, word ptr es:[bp+1Ah]	;@133FA
	and	ax, ax	;@133FE
	jne	FIXUP_NEXT_ITEM	;@13400
	mov	ax, word ptr es:[bp+0Ch]	;@13402
	jmp	short FIXUP_LINK_NEXT	;@13406
; FIXUP_NEXT_ITEM: NOTE_DATA_FIXUP's rewrite at the entry AX: a fixup entry (kind 6) to
; FIXUP_FIND_BLOCK, a data entry (kind 3) to FIXUP_IN_DATA, any other passed by.
FIXUP_NEXT_ITEM:	push	es	;@13408
	push	bp	;@13409
	push	cs	;@1340A
	call	HANDLE_ADDRESS	;@1340B
	cmp	byte ptr es:[bp+4], 6	;@1340E
	je	FIXUP_FIND_BLOCK	;@13413
	cmp	byte ptr es:[bp+4], 3	;@13415
	je	FIXUP_IN_DATA	;@1341A
; FIXUP_ITEM_DONE: FIXUP_IN_PLACE's search going on to the entry's next (+2), the stream ES:BP
; popped.
FIXUP_ITEM_DONE:	mov	ax, word ptr es:[bp+2]	;@1341C
	pop	bp	;@13420
	pop	es	;@13421
; FIXUP_LINK_NEXT: NOTE_DATA_FIXUP's rewrite: the next entry AX, if any, kept as the stream's
; cursor (+1Ah) and looked at (FIXUP_NEXT_ITEM); none: return.
FIXUP_LINK_NEXT:	and	ax, ax	;@13422
	je	FIXUP_SEARCH_RETF	;@13424
	mov	word ptr es:[bp+1Ah], ax	;@13426
	jmp	FIXUP_NEXT_ITEM	;@1342A
; FIXUP_IN_DATA: NOTE_DATA_FIXUP's rewrite at a data entry (kind 3): offset DX:BX before it:
; done; within it: the fixup added (FIXUP_ADD_SMALL); past it: the pending fixups flushed, on
; to the next.
FIXUP_IN_DATA:	sub	bx, word ptr es:[bp+8]	;@1342C
	sbb	dx, word ptr es:[bp+0Ah]	;@13430
	jb	FIXUP_FIND_DONE	;@13434
	jne	@@1	;@13436
	cmp	bx, word ptr es:[bp+0Ch]	;@13438
	jae	@@1	;@1343C
	add	bx, word ptr es:[bp+8]	;@1343E
	adc	dx, word ptr es:[bp+0Ah]	;@13442
	jmp	FIXUP_ADD_SMALL	;@13446
@@1:	add	bx, word ptr es:[bp+8]	;@13449
	adc	dx, word ptr es:[bp+0Ah]	;@1344D
	push	cs	;@13451
	call	ADDRESS_HANDLE	;@13452
	pop	bp	;@13455
	pop	es	;@13456
	push	ax	;@13457
	call	SEGMENT_FLUSH_FIXUPS	;@13458
	pop	ax	;@1345B
	push	es	;@1345C
	push	bp	;@1345D
	push	cs	;@1345E
	call	HANDLE_ADDRESS	;@1345F
	jmp	FIXUP_ITEM_DONE	;@13462
; NOTE_DATA_FIXUP: note a fixup (9 bytes: CL its kind, DX:BX its location, SI and DI the object
; items it refers to) in the stream of the data list AX. For a segment item, the pending data
; entry is flushed first when more than 1F0h bytes of it are used. The fixup then goes at the end
; of the pending fixup block (+1Eh) while the block has room (at most 0D0h bytes). Otherwise the
; full block is flushed and a new one begun (FIXUP_FLUSH, FIXUP_NEW_ENTRY_2), and a new block is
; also begun when there is none. Another data list gets a fixup entry of its own
; (FIXUP_NEW_ENTRY). In the end-of-pass replay (PASS_FLAGS bit 1), the fixup is looked for in
; place (FIXUP_IN_PLACE). Far.
NOTE_DATA_FIXUP:	push	cs	;@13464
	call	HANDLE_ADDRESS	;@13465
	test	byte ptr ds:[PASS_FLAGS], 2	;@13468
	jne	FIXUP_IN_PLACE	;@1346D
	cmp	byte ptr es:[bp+OBJ_KIND], 0	;@1346F
	jne	FIXUP_NEW_ENTRY	;@13474
	mov	ax, word ptr es:[bp+OSEG_PENDING]	;@13476
	or	ax, ax	;@1347A
	je	@@1	;@1347C
	push	es	;@1347E
	push	bp	;@1347F
	push	cs	;@13480
	call	HANDLE_ADDRESS	;@13481
	cmp	word ptr es:[bp+6], 1F0h	;@13484
	pop	bp	;@1348A
	pop	es	;@1348B
	jbe	@@1	;@1348C
	push	di	;@1348E
	call	SEGMENT_FLUSH_PENDING	;@1348F
	pop	di	;@13492
@@1:	mov	ax, word ptr es:[bp+OSEG_FIXUPS]	;@13493
	or	ax, ax	;@13497
	je	FIXUP_NEW_ENTRY_2	;@13499
	push	es	;@1349B
	push	bp	;@1349C
	push	cs	;@1349D
	call	HANDLE_ADDRESS	;@1349E
	mov	ax, word ptr es:[bp+6]	;@134A1
	push	di	;@134A5
	mov	di, bp	;@134A6
	add	di, ax	;@134A8
	add	ax, 9	;@134AA
	cmp	ax, 0D0h	;@134AD
	ja	FIXUP_FLUSH	;@134B0
; FIXUP_APPEND: add a fixup as 9 bytes at DI, the end of the fixup block ES:BP, whose used size
; (+6) becomes AX. The bytes are CL, BX and DX (the location DX:BX), SI, and the caller's DI,
; which the caller pushed above the saved list ES:BP. ES:BP is popped back to the list; far return
; (formerly STORE_DATA_RECORD).
FIXUP_APPEND:	mov	word ptr es:[bp+6], ax	;@134B2
	mov	al, cl	;@134B6
	stosb	;@134B8
	mov	ax, bx	;@134B9
	stosw	;@134BB
	mov	ax, dx	;@134BC
	stosw	;@134BE
	mov	ax, si	;@134BF
	stosw	;@134C1
	pop	ax	;@134C2
	stosw	;@134C3
	pop	bp	;@134C4
	pop	es	;@134C5
	retf	;@134C6
; FIXUP_NEW_ENTRY: for a data list ES:BP that is not a segment item (from NOTE_DATA_FIXUP), the
; fixup gets a fixup entry of its own (NEW_FIXUP_ENTRY, 2 paragraphs), which is moved at once to
; the end of the list's stream (SEGMENT_FLUSH_LIST with DI 1Eh); far.
FIXUP_NEW_ENTRY:	mov	ax, dx	;@134C7
	mov	dx, 2	;@134C9
	call	NEW_FIXUP_ENTRY	;@134CC
	mov	di, 1Eh	;@134CF
	call	SEGMENT_FLUSH_LIST	;@134D2
	retf	;@134D5
; FIXUP_FLUSH: the pending fixup entry full: moved into the stream (SEGMENT_FLUSH_LIST of
; +1Eh), then FIXUP_NEW_ENTRY_2.
FIXUP_FLUSH:	pop	ax	;@134D6
	pop	bp	;@134D7
	pop	es	;@134D8
	push	ax	;@134D9
	mov	di, 1Eh	;@134DA
	call	SEGMENT_FLUSH_LIST	;@134DD
	pop	di	;@134E0
; FIXUP_NEW_ENTRY_2: the fixup put in a new fixup entry (NEW_FIXUP_ENTRY, 0Dh paragraphs), pending
; at +1Eh.
FIXUP_NEW_ENTRY_2:	mov	ax, dx	;@134E1
	mov	dx, 0Dh	;@134E3
	call	NEW_FIXUP_ENTRY	;@134E6
	retf	;@134E9

; NEW_FIXUP_ENTRY: see the comment at NEW_DATA_ENTRY, above.
NEW_FIXUP_ENTRY:	push	es	;@134EA
	push	bp	;@134EB
	push	ax	;@134EC
	push	cx	;@134ED
	call	OBJ_ALLOC	;@134EE
	pop	cx	;@134F1
	push	cs	;@134F2
	call	HANDLE_ADDRESS	;@134F3
	mov	byte ptr es:[bp+4], 6	;@134F6
	mov	byte ptr es:[bp+5], dl	;@134FB
	mov	dx, di	;@134FF
	mov	di, bp	;@13501
	add	di, 8	;@13503
	mov	ax, 0Ah	;@13506
	stosw	;@13509
	mov	al, cl	;@1350A
	stosb	;@1350C
	mov	ax, bx	;@1350D
	stosw	;@1350F
	pop	ax	;@13510
	stosw	;@13511
	mov	ax, si	;@13512
	stosw	;@13514
	mov	ax, dx	;@13515
	stosw	;@13517
	sub	di, bp	;@13518
	mov	word ptr es:[bp+6], di	;@1351A
	push	cs	;@1351E
	call	ADDRESS_HANDLE	;@1351F
	pop	bp	;@13522
	pop	es	;@13523
	mov	word ptr es:[bp+1Eh], ax	;@13524
	ret	;@13528

; GROUP_ADD_SEGMENT: the segment item CX linked in at the head of the group item AX's list of
; segments (OGRP_SEGMENTS).
GROUP_ADD_SEGMENT:	push	cs	;@13529
	call	HANDLE_ADDRESS	;@1352A
	mov	ax, word ptr es:[bp+OGRP_SEGMENTS]	;@1352D
	mov	word ptr es:[bp+OGRP_SEGMENTS], cx	;@13531
	push	ax	;@13535
	mov	ax, cx	;@13536
	push	cs	;@13538
	call	HANDLE_ADDRESS	;@13539
	pop	ax	;@1353C
	mov	word ptr es:[bp+OSEG_GROUP_NEXT], ax	;@1353D
	retf	;@13541

; FREE_OBJ_ITEM, FREE_OBJ_CHILDREN, OBJ_FREE_ALL: free an object item (with its data), an item's
; sub-items (+0Ch), or the whole list.
OBJ_FREE_ALL:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@13542
@@1:	jcxz	@@2	;@13546
	mov	ax, cx	;@13548
	push	cs	;@1354A
	call	HANDLE_ADDRESS	;@1354B
	push	word ptr es:[bp+OBJ_NEXT]	;@1354E
	call	FREE_OBJ_ITEM	;@13552
	pop	cx	;@13555
	jmp	@@1	;@13556
@@2:	mov	ax, word ptr ds:[OBJ_POOL_SEG]	;@13558
	mov	dx, word ptr ds:[OBJ_POOL_LEFT]	;@1355B
	and	dx, dx	;@1355F
	je	@@3	;@13561
	mov	word ptr ds:[OBJ_POOL_LEFT], 0	;@13563
	push	cs	;@13569
	call	FREE_BLOCK	;@1356A
@@3:	retf	;@1356D

; FAR_FREE_OBJ_CHILDREN, FAR_OBJ_FILE_DONE: far entries.
FAR_FREE_OBJ_CHILDREN:	push	cs	;@1356E
	call	HANDLE_ADDRESS	;@1356F
	call	FREE_OBJ_CHILDREN	;@13572
	retf	;@13575

; OBJ_NEXT_PASS: before another pass, forget the open debug blocks (OBJ_DATA_BLOCK,
; DEBUG_STREAM_BLOCK and LINE_SEGMENT cleared). Keep only the object items for segments, groups,
; externals, communals, dependencies, and pointer and array types (kinds 0, 0Ah, 0Ch, 0Dh, 8,
; 1Bh-1Fh); the segments have their data streams freed (FREE_OBJ_CHILDREN) and their search
; position (OSEG_SEARCH) cleared. Every other item is unlinked and freed. Far.
OBJ_NEXT_PASS:	xor	ax, ax	;@13576
	mov	word ptr ds:[OBJ_DATA_BLOCK], ax	;@13578
	mov	word ptr ds:[DEBUG_STREAM_BLOCK], ax	;@1357B
	mov	word ptr ds:[LINE_SEGMENT], ax	;@1357E
	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@13581
@@1:	jcxz	@@6	;@13585
	mov	ax, cx	;@13587
	push	cs	;@13589
	call	HANDLE_ADDRESS	;@1358A
	mov	al, byte ptr es:[bp+OBJ_KIND]	;@1358D
	cmp	al, 0	;@13591
	je	@@8	;@13593
	cmp	al, 0Ah	;@13595
	je	@@7	;@13597
	cmp	al, 0Ch	;@13599
	je	@@7	;@1359B
	cmp	al, 0Dh	;@1359D
	je	@@7	;@1359F
	cmp	al, 8	;@135A1
	je	@@7	;@135A3
	cmp	al, 1Bh	;@135A5
	je	@@7	;@135A7
	cmp	al, 1Ch	;@135A9
	je	@@7	;@135AB
	cmp	al, 1Dh	;@135AD
	je	@@7	;@135AF
	cmp	al, 1Eh	;@135B1
	je	@@7	;@135B3
	cmp	al, 1Fh	;@135B5
	je	@@7	;@135B7
	push	word ptr es:[bp+OBJ_NEXT]	;@135B9
	push	bp	;@135BD
	push	es	;@135BE
	mov	dx, word ptr es:[bp+OBJ_PREV]	;@135BF
	mov	cx, word ptr es:[bp+OBJ_NEXT]	;@135C3
	jcxz	@@2	;@135C7
	push	ds	;@135C9
	mov	ax, cx	;@135CA
	push	cs	;@135CC
	call	HANDLE_ADDRESS	;@135CD
	push	es	;@135D0
	pop	ds	;@135D1
	mov	word ptr ds:[bp+OBJ_PREV], dx	;@135D2
	pop	ds	;@135D6
	jmp	short @@3	;@135D7
@@2:	mov	word ptr ds:[OBJ_ITEM_TAIL], dx	;@135D9
@@3:	and	dx, dx	;@135DD
	je	@@4	;@135DF
	push	ds	;@135E1
	mov	ax, dx	;@135E2
	push	cs	;@135E4
	call	HANDLE_ADDRESS	;@135E5
	push	es	;@135E8
	pop	ds	;@135E9
	mov	word ptr ds:[bp+2], cx	;@135EA
	pop	ds	;@135EE
	jmp	short @@5	;@135EF
@@4:	mov	word ptr ds:[OBJ_ITEM_HEAD], cx	;@135F1
@@5:	pop	es	;@135F5
	pop	bp	;@135F6
	call	FREE_OBJ_ITEM	;@135F7
	pop	cx	;@135FA
	jmp	@@1	;@135FB
@@6:	retf	;@135FD
@@7:	mov	cx, word ptr es:[bp+OBJ_NEXT]	;@135FE
	jmp	@@1	;@13602
@@8:	call	FREE_OBJ_CHILDREN	;@13604
	mov	word ptr es:[bp+OSEG_SEARCH], ax	;@13607
	jmp	@@7	;@1360B

; OBJ_FREE_POOL: give the item pool's unused paragraphs ([OBJ_POOL_SEG], [OBJ_POOL_LEFT]) back to
; the heap. CF is clear when some were freed and set when there were none. Far.
OBJ_FREE_POOL:	mov	dx, word ptr ds:[OBJ_POOL_LEFT]	;@1360D
	and	dx, dx	;@13611
	je	@@1	;@13613
	mov	word ptr ds:[OBJ_POOL_LEFT], 0	;@13615
	mov	ax, word ptr ds:[OBJ_POOL_SEG]	;@1361B
	push	cs	;@1361E
	call	FREE_BLOCK	;@1361F
	clc	;@13622
	retf	;@13623
@@1:	stc	;@13624
	retf	;@13625

; WRITE_OBJECT_MODULE: write the object file from the item list: each kind's records in OMF's
; order, through FOR_EACH_OF_KIND and the OBJ_WRITE_... routines.
WRITE_OBJECT_MODULE:	xor	ax, ax	;@13626
	mov	word ptr ds:[SORTED_SEGMENT_HEAD], ax	;@13628
	mov	word ptr ds:[SORTED_SEGMENT_TAIL], ax	;@1362B
	mov	word ptr ds:[THEADR_TEXT_PTR], si	;@1362E
	call	OBJ_FILE_INIT	;@13632
	test	word ptr ds:[OPTION_FLAGS], 10h	;@13635
	je	@@1	;@1363B
	call	ORDER_SEGMENTS	;@1363D
@@1:	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0	;@13640
	mov	al, 9	;@13645
	mov	bx, 4005h	;@13647
	call	FOR_EACH_OF_KIND	;@1364A
	cmp	byte ptr ds:[KIND_ITEM_WRITTEN], 0	;@1364D
	jne	@@2	;@13652
	mov	si, word ptr ds:[THEADR_TEXT_PTR]	;@13654
	call	WRITE_THEADR_TEXT	;@13658
@@2:	cmp	byte ptr ds:[QDEBUG_MODULE_SET], 0	;@1365B
	jne	@@3	;@13660
	mov	al, 8	;@13662
	mov	bx, 39C0h	;@13664
	call	FOR_EACH_OF_KIND	;@13667
@@3:	xor	ax, ax	;@1366A
	xor	cl, cl	;@1366C
	call	WRITE_DEPENDENCY	;@1366E
	call	WRITE_EMPTY_LNAMES	;@13671
	call	WRITE_DEBUG_VERSION	;@13674
	mov	al, 10h	;@13677
	mov	bx, 4605h	;@13679
	call	FOR_EACH_OF_KIND	;@1367C
	mov	al, 11h	;@1367F
	mov	bx, 39D9h	;@13681
	call	FOR_EACH_OF_KIND	;@13684
	mov	al, 0	;@13687
	mov	bx, 4015h	;@13689
	call	FOR_EACH_OF_KIND	;@1368C
	mov	al, 0Ah	;@1368F
	mov	bx, 4046h	;@13691
	call	FOR_EACH_OF_KIND	;@13694
	call	END_EXTDEF	;@13697
	mov	al, 0Ch	;@1369A
	mov	bx, 40DBh	;@1369C
	call	FOR_EACH_OF_KIND	;@1369F
	call	FLUSH_PENDING_RECORD	;@136A2
	call	CLEAR_BEFORE_COMDEF	;@136A5
	mov	al, 0	;@136A8
	mov	bx, 40A7h	;@136AA
	call	FOR_EACH_OF_KIND	;@136AD
	mov	al, 0Dh	;@136B0
	mov	bx, 4079h	;@136B2
	call	FOR_EACH_OF_KIND	;@136B5
	call	FLUSH_PENDING_RECORD	;@136B8
	mov	al, 0Bh	;@136BB
	mov	bx, 411Ah	;@136BD
	call	FOR_EACH_OF_KIND	;@136C0
	mov	al, 13h	;@136C3
	mov	bx, 416Bh	;@136C5
	call	FOR_EACH_OF_KIND	;@136C8
	mov	al, 12h	;@136CB
	mov	bx, 4108h	;@136CD
	call	FOR_EACH_OF_KIND	;@136D0
	cmp	byte ptr ds:[QDEBUG_MODULE_SET], 0	;@136D3
	jne	@@4	;@136D8
	call	WRITE_PASS_SEPARATOR	;@136DA
@@4:	call	OBJ_WRITE_DEBUG	;@136DD
	call	WRITE_DEBUG_STREAMS	;@136E0
	call	OBJ_WRITE_LINE_NUMBERS	;@136E3
	mov	al, 15h	;@136E6
	mov	bx, 3EA2h	;@136E8
	call	FOR_EACH_OF_KIND	;@136EB
	mov	al, 16h	;@136EE
	mov	bx, 3EB9h	;@136F0
	call	FOR_EACH_OF_KIND	;@136F3
	mov	al, 14h	;@136F6
	mov	bx, 3E5Fh	;@136F8
	call	FOR_EACH_OF_KIND	;@136FB
	mov	al, 0	;@136FE
	mov	bx, 41EDh	;@13700
	call	FOR_EACH_OF_KIND	;@13703
	mov	al, 0Eh	;@13706
	mov	bx, 41A8h	;@13708
	call	FOR_EACH_OF_KIND	;@1370B
	call	OBJ_FILE_CLOSE	;@1370E
	retf	;@13711

; FAR_OBJ_FILE_DONE: see the comment at FAR_FREE_OBJ_CHILDREN, above.
FAR_OBJ_FILE_DONE:	call	OBJ_FILE_DONE	;@13712
	retf	;@13715

; SEGMENT_NEW_ENTRY: a new entry at the end of the segment ES:BP's data stream (+0Ch, +0Eh).
SEGMENT_NEW_ENTRY:	push	cx	;@13716
	push	dx	;@13717
	mov	dx, 2	;@13718
	call	OBJ_ALLOC	;@1371B
	pop	dx	;@1371E
	push	si	;@1371F
	mov	cx, es	;@13720
	mov	ds, cx	;@13722
	mov	si, bp	;@13724
	mov	cx, word ptr [si+0Eh]	;@13726
	jcxz	@@1	;@13729
	push	ax	;@1372B
	mov	ax, cx	;@1372C
	push	cs	;@1372E
	call	HANDLE_ADDRESS	;@1372F
	pop	ax	;@13732
	mov	word ptr es:[bp+2], ax	;@13733
	jmp	short @@2	;@13737
@@1:	mov	word ptr [si+0Ch], ax	;@13739
@@2:	mov	word ptr [si+0Eh], ax	;@1373C
	push	cs	;@1373F
	call	HANDLE_ADDRESS	;@13740
	mov	word ptr es:[bp], cx	;@13743
	xor	cx, cx	;@13747
	mov	word ptr es:[bp+2], cx	;@13749
	mov	word ptr es:[bp+1Ch], cx	;@1374D
	mov	word ptr es:[bp+1Eh], cx	;@13751
	mov	cx, ss	;@13755
	mov	ds, cx	;@13757
	pop	si	;@13759
	pop	cx	;@1375A
	ret	;@1375B

; NEW_OBJ_ITEM: a new item (2 paragraphs from OBJ_ALLOC) at the end of the object module's list
; ([OBJ_ITEM_HEAD], OBJ_ITEM_TAIL). AX is the handle of its name (+6) and CL its length (+5); +1Ch
; and +1Eh are cleared. ES:BP = the item; the caller sets its kind (+4). The kinds, and the records
; OBJ_WRITE writes for them: 0 a segment (SEGDEF), 8 a dependency (COMENT E9h), 9 the module
; (THEADR), 0Ah a group (GRPDEF), 0Ch an external (EXTDEF), 10h DOSSEG (COMENT 9Eh), 11h
; INCLUDELIB (COMENT 9Fh).
NEW_OBJ_ITEM:	push	ax	;@1375C
	push	cx	;@1375D
	push	dx	;@1375E
	mov	dx, 2	;@1375F
	call	OBJ_ALLOC	;@13762
	push	cs	;@13765
	call	HANDLE_ADDRESS	;@13766
	mov	cx, word ptr ds:[OBJ_ITEM_TAIL]	;@13769
	push	cs	;@1376D
	call	ADDRESS_HANDLE	;@1376E
	mov	dx, ax	;@13771
	mov	word ptr ds:[OBJ_ITEM_TAIL], dx	;@13773
	mov	word ptr es:[bp], cx	;@13777
	mov	word ptr es:[bp+2], 0	;@1377B
	jcxz	@@1	;@13781
	push	ds	;@13783
	push	bp	;@13784
	push	es	;@13785
	mov	ax, cx	;@13786
	push	cs	;@13788
	call	HANDLE_ADDRESS	;@13789
	push	es	;@1378C
	pop	ds	;@1378D
	mov	word ptr ds:[bp+OBJ_NEXT], dx	;@1378E
	pop	es	;@13792
	pop	bp	;@13793
	pop	ds	;@13794
	jmp	short @@2	;@13795
@@1:	mov	word ptr ds:[OBJ_ITEM_HEAD], dx	;@13797
@@2:	pop	dx	;@1379B
	xor	ax, ax	;@1379C
	mov	word ptr es:[bp+1Ch], ax	;@1379E
	mov	word ptr es:[bp+1Eh], ax	;@137A2
	pop	cx	;@137A6
	pop	ax	;@137A7
	mov	word ptr es:[bp+6], ax	;@137A8
	mov	byte ptr es:[bp+5], cl	;@137AC
	ret	;@137B0

; FREE_OBJ_CHILDREN: free the object item ES:BP's sub-items (the stream at +0Ch, each with
; FREE_OBJ_ITEM), and clear its stream ends (+0Ch, +0Eh), its size (+10h, +12h) and its pending
; entries (+1Ch, +1Eh). Returns AX = 0, which OBJ_NEXT_PASS stores as OSEG_SEARCH.
FREE_OBJ_CHILDREN:	mov	cx, word ptr es:[bp+0Ch]	;@137B1
	push	es	;@137B5
	push	bp	;@137B6
@@1:	jcxz	@@2	;@137B7
	mov	ax, cx	;@137B9
	push	cs	;@137BB
	call	HANDLE_ADDRESS	;@137BC
	push	word ptr es:[bp+2]	;@137BF
	call	FREE_OBJ_ITEM	;@137C3
	pop	cx	;@137C6
	jmp	@@1	;@137C7
@@2:	pop	bp	;@137C9
	pop	es	;@137CA
	xor	ax, ax	;@137CB
	mov	word ptr es:[bp+0Ch], ax	;@137CD
	mov	word ptr es:[bp+0Eh], ax	;@137D1
	mov	word ptr es:[bp+10h], ax	;@137D5
	mov	word ptr es:[bp+12h], ax	;@137D9
	mov	word ptr es:[bp+1Eh], ax	;@137DD
	mov	word ptr es:[bp+1Ch], ax	;@137E1
	ret	;@137E5

; FREE_OBJ_ITEM: see the comment at OBJ_FREE_ALL, above.
FREE_OBJ_ITEM:	mov	al, byte ptr es:[bp+4]	;@137E6
	cmp	al, 3	;@137EA
	jb	@@3	;@137EC
	cmp	al, 8	;@137EE
	jb	@@2	;@137F0
@@1:	push	cs	;@137F2
	call	ADDRESS_HANDLE	;@137F3
	mov	dx, 2	;@137F6
	push	cs	;@137F9
	call	FREE_BLOCK	;@137FA
	ret	;@137FD
@@2:	push	cs	;@137FE
	call	ADDRESS_HANDLE	;@137FF
	mov	dl, byte ptr es:[bp+5]	;@13802
	xor	dh, dh	;@13806
	push	cs	;@13808
	call	FREE_BLOCK	;@13809
	ret	;@1380C
@@3:	mov	cx, word ptr es:[bp+0Ch]	;@1380D
@@4:	jcxz	@@1	;@13811
	push	es	;@13813
	push	bp	;@13814
	mov	ax, cx	;@13815
	push	cs	;@13817
	call	HANDLE_ADDRESS	;@13818
	push	word ptr es:[bp+2]	;@1381B
	call	FREE_OBJ_ITEM	;@1381F
	pop	cx	;@13822
	pop	bp	;@13823
	pop	es	;@13824
	jmp	@@4	;@13825

; OBJ_ALLOC: DX paragraphs for an object item, from the item pool ([OBJ_POOL_SEG], [OBJ_POOL_LEFT] left).
OBJ_ALLOC:	cmp	word ptr ds:[OBJ_POOL_LEFT], dx	;@13827
	jae	@@2	;@1382B
	push	dx	;@1382D
	mov	dx, word ptr ds:[OBJ_POOL_LEFT]	;@1382E
	and	dx, dx	;@13832
	je	@@1	;@13834
	mov	ax, word ptr ds:[OBJ_POOL_SEG]	;@13836
	push	cs	;@13839
	call	FREE_BLOCK	;@1383A
	mov	word ptr ds:[OBJ_POOL_LEFT], 0	;@1383D
@@1:	pop	dx	;@13843
	mov	ax, dx	;@13844
	mov	cx, 100h	;@13846
	push	cs	;@13849
	call	ALLOC_BLOCK	;@1384A
	mov	word ptr ds:[OBJ_POOL_LEFT], cx	;@1384D
	mov	word ptr ds:[OBJ_POOL_SEG], ax	;@13851
@@2:	mov	ax, word ptr ds:[OBJ_POOL_SEG]	;@13854
	add	word ptr ds:[OBJ_POOL_SEG], dx	;@13857
	sub	word ptr ds:[OBJ_POOL_LEFT], dx	;@1385B
	ret	;@1385F

; SEGMENT_FLUSH_FIXUPS: put the data list ES:BP's pending fixup block (+1Eh) into its stream just
; before the entry at the end-of-pass replay's search position (+1Ah); the block becomes the list
; head (+0Ch) when that entry is first. The block is then shrunk to its contents (OBJ_SHRINK).
; Nothing is done when no block is pending.
SEGMENT_FLUSH_FIXUPS:	xor	ax, ax	;@13860
	xchg	word ptr es:[bp+1Eh], ax	;@13862
	or	ax, ax	;@13866
	je	@@3	;@13868
	push	si	;@1386A
	push	cx	;@1386B
	mov	cx, es	;@1386C
	mov	ds, cx	;@1386E
	mov	si, bp	;@13870
	push	cs	;@13872
	call	HANDLE_ADDRESS	;@13873
	mov	cx, word ptr [si+1Ah]	;@13876
	mov	word ptr es:[bp+2], cx	;@13879
	push	ax	;@1387D
	mov	ax, cx	;@1387E
	push	cs	;@13880
	call	HANDLE_ADDRESS	;@13881
	pop	ax	;@13884
	mov	cx, word ptr es:[bp]	;@13885
	mov	word ptr es:[bp], ax	;@13889
	jcxz	@@1	;@1388D
	push	ax	;@1388F
	mov	ax, cx	;@13890
	push	cs	;@13892
	call	HANDLE_ADDRESS	;@13893
	pop	ax	;@13896
	mov	word ptr es:[bp+2], ax	;@13897
	jmp	short @@2	;@1389B
@@1:	mov	word ptr [si+0Ch], ax	;@1389D
@@2:	push	cs	;@138A0
	call	HANDLE_ADDRESS	;@138A1
	mov	word ptr es:[bp], cx	;@138A4
	jmp	short OBJ_SHRINK	;@138A8
@@3:	ret	;@138AA

; SEGMENT_FLUSH_PENDING, SEGMENT_FLUSH_LIST: the segment ES:BP's pending entries (+1Eh, then +1Ch; or
; the list at DI) moved to the end of its data stream.
SEGMENT_FLUSH_PENDING:	mov	di, 1Eh	;@138AB
	call	SEGMENT_FLUSH_LIST	;@138AE
	mov	di, 1Ch	;@138B1
SEGMENT_FLUSH_LIST:	xor	ax, ax	;@138B4
	xchg	word ptr es:[bp+di], ax	;@138B6
	or	ax, ax	;@138B9
	je	OBJ_SHRINK_RET	;@138BB
	push	si	;@138BD
	push	cx	;@138BE
	mov	cx, es	;@138BF
	mov	ds, cx	;@138C1
	mov	si, bp	;@138C3
	mov	cx, word ptr [si+0Eh]	;@138C5
	jcxz	@@1	;@138C8
	push	ax	;@138CA
	mov	ax, cx	;@138CB
	push	cs	;@138CD
	call	HANDLE_ADDRESS	;@138CE
	pop	ax	;@138D1
	mov	word ptr es:[bp+2], ax	;@138D2
	jmp	short @@2	;@138D6
@@1:	mov	word ptr [si+0Ch], ax	;@138D8
@@2:	mov	word ptr [si+0Eh], ax	;@138DB
	push	cs	;@138DE
	call	HANDLE_ADDRESS	;@138DF
	mov	word ptr es:[bp], cx	;@138E2
	mov	word ptr es:[bp+2], 0	;@138E6
; OBJ_SHRINK: the entry ES:BP now linked into the stream: its block cut to its used length
; (+6 in paragraphs, the new size kept in +5), the rest freed (FREE_BLOCK); ES:BP the segment again.
OBJ_SHRINK:	mov	ax, word ptr es:[bp+6]	;@138EC
	add	ax, 0Fh	;@138F0
	mov	cl, 4	;@138F3
	shr	ax, cl	;@138F5
	push	dx	;@138F7
	mov	dx, ax	;@138F8
	xchg	byte ptr es:[bp+5], dl	;@138FA
	push	ax	;@138FE
	push	cs	;@138FF
	call	ADDRESS_HANDLE	;@13900
	mov	cx, ax	;@13903
	mov	ax, ds	;@13905
	mov	es, ax	;@13907
	mov	bp, si	;@13909
	mov	ax, ss	;@1390B
	mov	ds, ax	;@1390D
	pop	ax	;@1390F
	sub	dx, ax	;@13910
	je	@@1	;@13912
	add	ax, cx	;@13914
	push	cs	;@13916
	call	FREE_BLOCK	;@13917
@@1:	pop	dx	;@1391A
	pop	cx	;@1391B
	pop	si	;@1391C
; OBJ_SHRINK_RET: return: the end of OBJ_SHRINK. SEGMENT_FLUSH_LIST also jumps here when there is
; no entry at ES:BP+DI (the word there is 0) (formerly OBJ_ALLOC_RET).
OBJ_SHRINK_RET:	ret	;@1391D

; FOR_EACH_OF_KIND_2: FOR_EACH_OF_KIND again (another copy in this module).
FOR_EACH_OF_KIND_2:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@1391E
@@1:	jcxz	@@3	;@13922
	push	ax	;@13924
	mov	ax, cx	;@13925
	push	cs	;@13927
	call	HANDLE_ADDRESS	;@13928
	pop	ax	;@1392B
	push	word ptr es:[bp+OBJ_NEXT]	;@1392C
	cmp	byte ptr es:[bp+OBJ_KIND], al	;@13930
	jne	@@2	;@13934
	push	ax	;@13936
	push	bx	;@13937
	call	bx	;@13938
	pop	bx	;@1393A
	pop	ax	;@1393B
@@2:	pop	cx	;@1393C
	jmp	@@1	;@1393D
@@3:	ret	;@1393F
; OBJ_WRITE_DEPENDENCY: a dependency item's record (COMENT E9h): its name, file time and date,
; through WRITE_DEPENDENCY.
OBJ_WRITE_DEPENDENCY	label	near
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13940
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13944
	mov	bx, word ptr es:[bp+ODEP_TIME]	;@13948
	mov	dx, word ptr es:[bp+ODEP_DATE]	;@1394C
	mov	word ptr es:[bp+OBJ_INDEX], 0	;@13950
	jmp	WRITE_DEPENDENCY	;@13956
; OBJ_WRITE_INCLUDELIB: an INCLUDELIB item's record (COMENT 9Fh), through WRITE_INCLUDELIB.
OBJ_WRITE_INCLUDELIB	label	near
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13959
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@1395D
	jmp	WRITE_INCLUDELIB	;@13961

; OBJ_WRITE_LINE_NUMBERS, OBJ_WRITE_LINE_DELTAS: the line-number records. OBJ_WRITE_LINE_NUMBERS
; walks the line stream blocks (object items of kind 4, made by STREAM_NOTE_LINE) with
; OBJ_WRITE_LINE_DELTAS. When there were none and /zi (OPTION_FLAGS 4000h) is on, it writes
; instead the source file record (WRITE_SOURCE_FILE) of the first dependency item (kind 8),
; keeping its index at +8. OBJ_WRITE_LINE_DELTAS reads one block ES:BP. A nonzero byte is a step:
; its high nibble is added to the line and its low nibble to the offset. A 0 byte starts a full
; entry (source file item, segment, group, offset as two words, line); a change of file first
; writes that file's source file record (WRITE_SOURCE_FILE, its index kept at the item's +8). Each
; line is written by WRITE_LINE_ENTRY (formerly OBJ_WRITE_SOURCE_NAMES).
OBJ_WRITE_LINE_NUMBERS:	mov	word ptr ds:[LINE_SOURCE_FILE], 0	;@13964
	call	CLEAR_PENDING_RECORD	;@1396A
	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0	;@1396D
	mov	bx, 3A46h	;@13972
	mov	al, 4	;@13975
	call	FOR_EACH_OF_KIND	;@13977
	call	FLUSH_PENDING_RECORD	;@1397A
	cmp	byte ptr ds:[KIND_ITEM_WRITTEN], 0	;@1397D
	je	@@1	;@13982
	ret	;@13984
@@1:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@13985
	je	@@4	;@1398B
	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@1398D
@@2:	jcxz	@@4	;@13991
	mov	ax, cx	;@13993
	push	cs	;@13995
	call	HANDLE_ADDRESS	;@13996
	cmp	byte ptr es:[bp+OBJ_KIND], 8	;@13999
	je	@@3	;@1399E
	mov	cx, word ptr es:[bp+OBJ_NEXT]	;@139A0
	jmp	@@2	;@139A4
@@3:	push	es	;@139A6
	push	bp	;@139A7
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@139A8
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@139AC
	mov	bx, word ptr es:[bp+ODEP_TIME]	;@139B0
	mov	dx, word ptr es:[bp+ODEP_DATE]	;@139B4
	mov	bp, word ptr es:[bp+OBJ_INDEX]	;@139B8
	call	WRITE_SOURCE_FILE	;@139BC
	pop	bp	;@139BF
	pop	es	;@139C0
	mov	word ptr es:[bp+OBJ_INDEX], ax	;@139C1
@@4:	ret	;@139C5
OBJ_WRITE_LINE_DELTAS	label	near
	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0FFh	;@139C6
	mov	si, bp	;@139CB
	add	si, 8	;@139CD
	mov	cx, word ptr es:[bp+6]	;@139D0
	add	cx, bp	;@139D4
	cmp	cx, si	;@139D6
	je	@@6	;@139D8
@@5:	push	cx	;@139DA
	mov	al, byte ptr es:[si]	;@139DB
	inc	si	;@139DE
	and	al, al	;@139DF
	je	@@7	;@139E1
	mov	bl, al	;@139E3
	and	ax, 0Fh	;@139E5
	add	word ptr ds:[LINE_OFFSET], ax	;@139E8
	adc	word ptr ds:[LINE_OFFSET+2], 0	;@139EC
	mov	cl, 4	;@139F1
	shr	bl, cl	;@139F3
	and	bx, 0Fh	;@139F5
	add	word ptr ds:[LINE_NUMBER], bx	;@139F8
	jmp	short @@9	;@139FC
@@6:	ret	;@139FE
@@7:	mov	ax, word ptr es:[si]	;@139FF
	cmp	ax, word ptr ds:[LINE_SOURCE_FILE]	;@13A02
	je	@@8	;@13A06
	mov	word ptr ds:[LINE_SOURCE_FILE], ax	;@13A08
	push	es	;@13A0B
	push	bp	;@13A0C
	push	si	;@13A0D
	call	FLUSH_PENDING_RECORD	;@13A0E
	mov	ax, word ptr ds:[LINE_SOURCE_FILE]	;@13A11
	push	cs	;@13A14
	call	HANDLE_ADDRESS	;@13A15
	push	es	;@13A18
	push	bp	;@13A19
	mov	ax, word ptr es:[bp+6]	;@13A1A
	mov	cl, byte ptr es:[bp+5]	;@13A1E
	mov	bx, word ptr es:[bp+0Ah]	;@13A22
	mov	dx, word ptr es:[bp+0Ch]	;@13A26
	mov	bp, word ptr es:[bp+8]	;@13A2A
	call	WRITE_SOURCE_FILE	;@13A2E
	pop	bp	;@13A31
	pop	es	;@13A32
	mov	word ptr es:[bp+8], ax	;@13A33
	call	CLEAR_PENDING_RECORD	;@13A37
	pop	si	;@13A3A
	pop	bp	;@13A3B
	pop	es	;@13A3C
@@8:	mov	ax, word ptr es:[si+2]	;@13A3D
	mov	word ptr ds:[LINE_SEGMENT], ax	;@13A41
	mov	ax, word ptr es:[si+4]	;@13A44
	mov	word ptr ds:[LINE_GROUP], ax	;@13A48
	mov	ax, word ptr es:[si+6]	;@13A4B
	mov	word ptr ds:[LINE_OFFSET], ax	;@13A4F
	mov	ax, word ptr es:[si+8]	;@13A52
	mov	word ptr ds:[LINE_OFFSET+2], ax	;@13A56
	mov	ax, word ptr es:[si+0Ah]	;@13A59
	mov	word ptr ds:[LINE_NUMBER], ax	;@13A5D
	add	si, 0Ch	;@13A60
@@9:	call	WRITE_LINE_ENTRY	;@13A63
	pop	cx	;@13A66
	cmp	si, cx	;@13A67
	je	@@10	;@13A69
	jmp	@@5	;@13A6B
@@10:	ret	;@13A6E

; WRITE_DEBUG_STREAMS: the debug entry stream (object items of kind 5): ?DEBUG C records and ?DEBUG
; L lines, scopes (PROC/ENDP and ?DEBUG B/E), and local symbol records for labels, frame items and
; structure names; each entry written by its handler in the table DEBUG_STREAM_HANDLERS.
WRITE_DEBUG_STREAMS:	call	CLEAR_PENDING_RECORD	;@13A6F
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13A72
	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@13A77
@@1:	jcxz	@@3	;@13A7B
	mov	ax, cx	;@13A7D
	push	cs	;@13A7F
	call	HANDLE_ADDRESS	;@13A80
	cmp	byte ptr es:[bp+4], 5	;@13A83
	je	@@4	;@13A88
@@2:	mov	cx, word ptr es:[bp+2]	;@13A8A
	jmp	@@1	;@13A8E
@@3:	jmp	END_LINE_RECORD	;@13A90
@@4:	mov	si, bp	;@13A93
	add	si, 8	;@13A95
@@5:	mov	cx, word ptr es:[bp+6]	;@13A98
	add	cx, bp	;@13A9C
	cmp	si, cx	;@13A9E
	je	@@2	;@13AA0
	mov	bl, byte ptr es:[si]	;@13AA2
	xor	bh, bh	;@13AA5
	shl	bx, 1	;@13AA7
	call	word ptr [bx+DEBUG_STREAM_HANDLERS]	;@13AA9
	jmp	@@5	;@13AAD

; STREAM_COMMENT, STREAM_COMMENT_END: entries 0 and 1: a ?DEBUG C record's bytes (given in hex
; text) added to the pending record; the record ended.
STREAM_COMMENT:	call	END_LINES	;@13AAF
	mov	ax, word ptr es:[si+1]	;@13AB2
	mov	cl, byte ptr es:[si+3]	;@13AB6
	add	si, 4	;@13ABA
	push	si	;@13ABD
	push	es	;@13ABE
	push	bp	;@13ABF
	call	WRITE_HEX_BYTES	;@13AC0
	pop	bp	;@13AC3
	pop	es	;@13AC4
	pop	si	;@13AC5
	ret	;@13AC6
STREAM_COMMENT_END:	push	si	;@13AC7
	push	es	;@13AC8
	push	bp	;@13AC9
	call	FLUSH_PENDING_RECORD	;@13ACA
	pop	bp	;@13ACD
	pop	es	;@13ACE
	pop	si	;@13ACF
	add	si, 1	;@13AD0
	jmp	CLEAR_PENDING_RECORD	;@13AD3

; STREAM_BEGIN_SCOPE, STREAM_END_SCOPE: entries 4 and 5 (made by DEBUG_ENTRY_BEGIN_SCOPE and
; DEBUG_ENTRY_END_SCOPE). STREAM_BEGIN_SCOPE first looks ahead, across later kind 5 blocks. When
; nothing but nested begin and end pairs comes before its matching end, the scope is empty and is
; skipped whole, with ES:SI left past its end entry and nothing written. Otherwise it writes the
; scope-begin record (WRITE_BEGIN_SCOPE: AX the index (+8) of the entry's data list, BX:DX the
; offset). STREAM_END_SCOPE writes the scope-end record (WRITE_END_SCOPE_3, offset BX:DX). Each,
; when it writes its record, first ends the pending record (END_LINE_RECORD) and afterwards leaves
; no line record open (LINES_RECORD_OPEN 0).
STREAM_BEGIN_SCOPE:	push	es	;@13AD6
	push	bp	;@13AD7
	push	si	;@13AD8
	xor	cx, cx	;@13AD9
@@6:	mov	al, byte ptr es:[si]	;@13ADB
	cmp	al, 4	;@13ADE
	je	@@8	;@13AE0
	cmp	al, 5	;@13AE2
	je	@@9	;@13AE4
@@7:	pop	si	;@13AE6
	pop	bp	;@13AE7
	pop	es	;@13AE8
	call	END_LINE_RECORD	;@13AE9
	mov	ax, word ptr es:[si+1]	;@13AEC
	mov	bx, word ptr es:[si+3]	;@13AF0
	mov	dx, word ptr es:[si+5]	;@13AF4
	add	si, 7	;@13AF8
	push	es	;@13AFB
	push	bp	;@13AFC
	push	si	;@13AFD
	push	cs	;@13AFE
	call	HANDLE_ADDRESS	;@13AFF
	mov	ax, word ptr es:[bp+8]	;@13B02
	call	WRITE_BEGIN_SCOPE	;@13B06
	pop	si	;@13B09
	pop	bp	;@13B0A
	pop	es	;@13B0B
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13B0C
	jmp	CLEAR_PENDING_RECORD	;@13B11
@@8:	add	si, 7	;@13B14
	inc	cx	;@13B17
	jmp	short @@10	;@13B18
@@9:	add	si, 5	;@13B1A
	dec	cx	;@13B1D
	jne	@@10	;@13B1E
	pop	ax	;@13B20
	pop	ax	;@13B21
	pop	ax	;@13B22
	ret	;@13B23
@@10:	mov	ax, word ptr es:[bp+6]	;@13B24
	add	ax, bp	;@13B28
	cmp	si, ax	;@13B2A
	jne	@@6	;@13B2C
@@11:	mov	ax, word ptr es:[bp+2]	;@13B2E
	and	ax, ax	;@13B32
	je	@@7	;@13B34
	push	cs	;@13B36
	call	HANDLE_ADDRESS	;@13B37
	cmp	byte ptr es:[bp+4], 5	;@13B3A
	jne	@@11	;@13B3F
	mov	si, bp	;@13B41
	add	si, 8	;@13B43
	jmp	@@6	;@13B46
STREAM_END_SCOPE:	call	END_LINE_RECORD	;@13B48
	mov	bx, word ptr es:[si+1]	;@13B4B
	mov	dx, word ptr es:[si+3]	;@13B4F
	add	si, 5	;@13B53
	push	es	;@13B56
	push	bp	;@13B57
	push	si	;@13B58
	call	WRITE_END_SCOPE_3	;@13B59
	pop	si	;@13B5C
	pop	bp	;@13B5D
	pop	es	;@13B5E
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13B5F
	jmp	CLEAR_PENDING_RECORD	;@13B64

; STREAM_LOCALS, STREAM_LOCALS_2, STREAM_LOCALS_3: entries 6, 7 and 8: local symbols records.
STREAM_LOCALS:	call	END_LINE_RECORD	;@13B67
	xor	di, di	;@13B6A
	mov	cx, word ptr es:[si+7]	;@13B6C
	cmp	cx, word ptr es:[si+9]	;@13B70
	je	@@12	;@13B74
	push	es	;@13B76
	push	bp	;@13B77
	mov	ax, cx	;@13B78
	push	cs	;@13B7A
	call	HANDLE_ADDRESS	;@13B7B
	mov	di, word ptr es:[bp+8]	;@13B7E
	pop	bp	;@13B82
	pop	es	;@13B83
@@12:	push	es	;@13B84
	push	bp	;@13B85
	push	si	;@13B86
	mov	bx, word ptr es:[si+0Bh]	;@13B87
	mov	dx, word ptr es:[si+0Dh]	;@13B8B
	mov	bp, word ptr es:[si+5]	;@13B8F
	mov	ax, word ptr es:[si+1]	;@13B93
	mov	cl, byte ptr es:[si+3]	;@13B97
	mov	ch, byte ptr es:[si+4]	;@13B9B
	push	ax	;@13B9F
	push	bp	;@13BA0
	mov	ax, word ptr es:[si+9]	;@13BA1
	push	cs	;@13BA5
	call	HANDLE_ADDRESS	;@13BA6
	mov	si, word ptr es:[bp+8]	;@13BA9
	pop	bp	;@13BAD
	pop	ax	;@13BAE
	call	WRITE_LOCALS	;@13BAF
	pop	si	;@13BB2
	pop	bp	;@13BB3
	pop	es	;@13BB4
	add	si, 0Fh	;@13BB5
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13BB8
	jmp	CLEAR_PENDING_RECORD	;@13BBD
STREAM_LOCALS_2:	call	END_LINE_RECORD	;@13BC0
	push	es	;@13BC3
	push	bp	;@13BC4
	mov	bx, word ptr es:[si+6]	;@13BC5
	mov	dx, word ptr es:[si+8]	;@13BC9
	mov	bp, word ptr es:[si+4]	;@13BCD
	mov	ax, word ptr es:[si+1]	;@13BD1
	mov	cl, byte ptr es:[si+3]	;@13BD5
	add	si, 0Ah	;@13BD9
	push	si	;@13BDC
	call	WRITE_LOCALS_2	;@13BDD
	pop	si	;@13BE0
	pop	bp	;@13BE1
	pop	es	;@13BE2
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13BE3
	jmp	CLEAR_PENDING_RECORD	;@13BE8
STREAM_LOCALS_3:	call	END_LINE_RECORD	;@13BEB
	push	es	;@13BEE
	push	bp	;@13BEF
	mov	bp, word ptr es:[si+4]	;@13BF0
	mov	ax, word ptr es:[si+1]	;@13BF4
	mov	cl, byte ptr es:[si+3]	;@13BF8
	add	si, 6	;@13BFC
	push	si	;@13BFF
	call	WRITE_LOCALS_3	;@13C00
	pop	si	;@13C03
	pop	bp	;@13C04
	pop	es	;@13C05
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13C06
	jmp	CLEAR_PENDING_RECORD	;@13C0B

; STREAM_LINE, STREAM_LINE_STEP: entries 2 and 3: a line number and its offset (with the group and
; segment), or a step to the next (line and offset increments, a byte each), written as a line
; entry.
STREAM_LINE:	call	START_LINES	;@13C0E
	mov	ax, word ptr es:[si+1]	;@13C11
	mov	word ptr ds:[LINE_GROUP], ax	;@13C15
	mov	ax, word ptr es:[si+3]	;@13C18
	mov	word ptr ds:[LINE_SEGMENT], ax	;@13C1C
	mov	ax, word ptr es:[si+5]	;@13C1F
	mov	word ptr ds:[LINE_NUMBER], ax	;@13C23
	mov	ax, word ptr es:[si+7]	;@13C26
	mov	word ptr ds:[LINE_OFFSET], ax	;@13C2A
	mov	ax, word ptr es:[si+9]	;@13C2D
	mov	word ptr ds:[LINE_OFFSET+2], ax	;@13C31
	add	si, 0Bh	;@13C34
	jmp	short WRITE_LINE_ENTRY	;@13C37
STREAM_LINE_STEP:	call	START_LINES	;@13C39
	mov	al, byte ptr es:[si+1]	;@13C3C
	xor	ah, ah	;@13C40
	add	word ptr ds:[LINE_NUMBER], ax	;@13C42
	mov	al, byte ptr es:[si+2]	;@13C46
	add	word ptr ds:[LINE_OFFSET], ax	;@13C4A
	adc	word ptr ds:[LINE_OFFSET+2], 0	;@13C4E
	add	si, 3	;@13C53
	jmp	short WRITE_LINE_ENTRY	;@13C56

; END_LINE_RECORD, END_LINES, START_LINES: the pending record flushed before another kind of
; record; or ended if it holds line numbers ([LINES_RECORD_OPEN]); or a line-number record begun.
END_LINE_RECORD:	push	si	;@13C58
	push	es	;@13C59
	push	bp	;@13C5A
	cmp	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13C5B
	je	@@1	;@13C60
	call	FLUSH_PENDING_RECORD	;@13C62
	jmp	short @@2	;@13C65
@@1:	call	FLUSH_PENDING_RECORD	;@13C67
@@2:	pop	bp	;@13C6A
	pop	es	;@13C6B
	pop	si	;@13C6C
	ret	;@13C6D
END_LINES:	cmp	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13C6E
	je	@@1	;@13C73
	push	si	;@13C75
	push	es	;@13C76
	push	bp	;@13C77
	call	FLUSH_PENDING_RECORD	;@13C78
	pop	bp	;@13C7B
	pop	es	;@13C7C
	pop	si	;@13C7D
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13C7E
	jmp	CLEAR_PENDING_RECORD	;@13C83
@@1:	ret	;@13C86
START_LINES:	cmp	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13C87
	jne	@@1	;@13C8C
	push	si	;@13C8E
	push	es	;@13C8F
	push	bp	;@13C90
	call	FLUSH_PENDING_RECORD	;@13C91
	pop	bp	;@13C94
	pop	es	;@13C95
	pop	si	;@13C96
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0FFh	;@13C97
	jmp	CLEAR_PENDING_RECORD	;@13C9C
@@1:	ret	;@13C9F

; WRITE_LINE_ENTRY: the current line ([LINE_OFFSET] offset, [LINE_NUMBER] line) in the line-number record of
; segment [LINE_SEGMENT] (group [LINE_GROUP]).
WRITE_LINE_ENTRY:	push	es	;@13CA0
	push	bp	;@13CA1
	push	si	;@13CA2
	mov	bx, word ptr ds:[LINE_OFFSET]	;@13CA3
	mov	dx, word ptr ds:[LINE_OFFSET+2]	;@13CA7
	mov	ax, word ptr ds:[LINE_NUMBER]	;@13CAB
	mov	si, word ptr ds:[LINE_SEGMENT]	;@13CAE
	mov	di, word ptr ds:[LINE_GROUP]	;@13CB2
	cmp	si, di	;@13CB6
	push	ax	;@13CB8
	je	@@1	;@13CB9
	mov	ax, di	;@13CBB
	push	cs	;@13CBD
	call	HANDLE_ADDRESS	;@13CBE
	mov	di, word ptr es:[bp+8]	;@13CC1
	jmp	short @@2	;@13CC5
@@1:	xor	di, di	;@13CC7
@@2:	mov	ax, si	;@13CC9
	push	cs	;@13CCB
	call	HANDLE_ADDRESS	;@13CCC
	mov	si, word ptr es:[bp+8]	;@13CCF
	pop	ax	;@13CD3
	call	WRITE_LINNUM_ENTRY	;@13CD4
	pop	si	;@13CD7
	pop	bp	;@13CD8
	pop	es	;@13CD9
	ret	;@13CDA

; OBJ_WRITE_DEBUG: with debug information (/zi), first the compile-parameters record
; (WRITE_COMPILE_PARAMS). Then, in list order, the type records of the type items: array types
; (1Fh, WRITE_TYPEDEF_8), pointer types (1Bh-1Eh: WRITE_TYPEDEF_3, _5, _6, _7), structure or
; record types (19h, WRITE_TYPEDEF) and union types (1Ah, WRITE_TYPEDEF_2). A structure, record or
; union type is written after its member records: the record fields (18h, WRITE_RECORD_FIELD) and
; structure members (17h, WRITE_STRUC_MEMBER) that come before it in the list since the previous
; one, ended by END_STRUC_MEMBERS. LINE_NUMBER is borrowed as the cursor of that member walk.
OBJ_WRITE_DEBUG:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@13CDB
	je	@@1	;@13CE1
	call	WRITE_COMPILE_PARAMS	;@13CE3
@@1:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@13CE6
	mov	word ptr ds:[LINE_NUMBER], cx	;@13CEA
@@2:	jcxz	@@4	;@13CEE
	mov	ax, cx	;@13CF0
	push	cs	;@13CF2
	call	HANDLE_ADDRESS	;@13CF3
	mov	al, byte ptr es:[bp+OBJ_KIND]	;@13CF6
	push	es	;@13CFA
	push	bp	;@13CFB
	cmp	al, 1Fh	;@13CFC
	je	@@5	;@13CFE
	cmp	al, 1Bh	;@13D00
	je	@@6	;@13D02
	cmp	al, 1Ch	;@13D04
	je	@@7	;@13D06
	cmp	al, 1Dh	;@13D08
	je	@@8	;@13D0A
	cmp	al, 1Eh	;@13D0C
	je	@@9	;@13D0E
	cmp	al, 19h	;@13D10
	je	@@11	;@13D12
	cmp	al, 1Ah	;@13D14
	je	@@12	;@13D16
@@3:	pop	bp	;@13D18
	pop	es	;@13D19
	mov	cx, word ptr es:[bp+OBJ_NEXT]	;@13D1A
	jmp	@@2	;@13D1E
@@4:	ret	;@13D20
@@5:	mov	bx, word ptr es:[bp+16h]	;@13D21
	mov	ax, word ptr es:[bp+6]	;@13D25
	mov	dx, word ptr es:[bp+8]	;@13D29
	mov	bp, word ptr es:[bp+14h]	;@13D2D
	call	WRITE_TYPEDEF_8	;@13D31
	jmp	@@3	;@13D34
@@6:	mov	si, 490Ah	;@13D36
	jmp	short @@10	;@13D39
@@7:	mov	si, 4932h	;@13D3B
	jmp	short @@10	;@13D3E
@@8:	mov	si, 495Ah	;@13D40
	jmp	short @@10	;@13D43
@@9:	mov	si, 4982h	;@13D45
@@10:	mov	bx, word ptr es:[bp+16h]	;@13D48
	mov	bp, word ptr es:[bp+14h]	;@13D4C
	call	si	;@13D50
	jmp	@@3	;@13D52
@@11:	mov	si, 48C8h	;@13D54
	jmp	short @@13	;@13D57
@@12:	mov	si, 48E9h	;@13D59
@@13:	push	si	;@13D5C
	call	CLEAR_PENDING_RECORD	;@13D5D
	push	cs	;@13D60
	call	ADDRESS_HANDLE	;@13D61
@@14:	mov	cx, word ptr ds:[LINE_NUMBER]	;@13D64
	push	ax	;@13D68
	mov	ax, cx	;@13D69
	push	cs	;@13D6B
	call	HANDLE_ADDRESS	;@13D6C
	pop	ax	;@13D6F
	mov	dx, word ptr es:[bp+2]	;@13D70
	mov	word ptr ds:[LINE_NUMBER], dx	;@13D74
	cmp	ax, cx	;@13D78
	je	@@16	;@13D7A
	cmp	byte ptr es:[bp+4], 18h	;@13D7C
	jne	@@15	;@13D81
	push	ax	;@13D83
	mov	ax, word ptr es:[bp+6]	;@13D84
	mov	cl, byte ptr es:[bp+5]	;@13D88
	mov	bl, byte ptr es:[bp+0Ch]	;@13D8C
	mov	bp, word ptr es:[bp+8]	;@13D90
	call	WRITE_RECORD_FIELD	;@13D94
	pop	ax	;@13D97
	jmp	@@14	;@13D98
@@15:	cmp	byte ptr es:[bp+4], 17h	;@13D9A
	jne	@@14	;@13D9F
	push	ax	;@13DA1
	mov	ax, word ptr es:[bp+6]	;@13DA2
	mov	cl, byte ptr es:[bp+5]	;@13DA6
	mov	bx, word ptr es:[bp+0Ch]	;@13DAA
	mov	dx, word ptr es:[bp+0Eh]	;@13DAE
	mov	bp, word ptr es:[bp+8]	;@13DB2
	call	WRITE_STRUC_MEMBER	;@13DB6
	pop	ax	;@13DB9
	jmp	@@14	;@13DBA
@@16:	push	ax	;@13DBC
	call	END_STRUC_MEMBERS	;@13DBD
	pop	ax	;@13DC0
	push	cs	;@13DC1
	call	HANDLE_ADDRESS	;@13DC2
	mov	ax, word ptr es:[bp+6]	;@13DC5
	mov	cl, byte ptr es:[bp+5]	;@13DC9
	mov	bx, word ptr es:[bp+0Ch]	;@13DCD
	mov	dx, word ptr es:[bp+0Eh]	;@13DD1
	mov	bp, word ptr es:[bp+8]	;@13DD5
	pop	si	;@13DD9
	call	si	;@13DDA
	jmp	@@3	;@13DDC
; OBJ_WRITE_LOCALS_SEG: an item of kind 14h written as Turbo Debugger's local symbol record
; (WRITE_LOCALS), with the indexes of the items at +0Ah and +10h (segment and group, inferred).
OBJ_WRITE_LOCALS_SEG	label	near
	xor	di, di	;@13DDF
	mov	cx, word ptr es:[bp+10h]	;@13DE1
	cmp	cx, word ptr es:[bp+0Ah]	;@13DE5
	je	@@17	;@13DE9
	push	es	;@13DEB
	push	bp	;@13DEC
	mov	ax, cx	;@13DED
	push	cs	;@13DEF
	call	HANDLE_ADDRESS	;@13DF0
	mov	di, word ptr es:[bp+8]	;@13DF3
	pop	bp	;@13DF7
	pop	es	;@13DF8
@@17:	mov	bx, word ptr es:[bp+0Ch]	;@13DF9
	mov	dx, word ptr es:[bp+0Eh]	;@13DFD
	push	es	;@13E01
	push	bp	;@13E02
	mov	ax, word ptr es:[bp+0Ah]	;@13E03
	push	cs	;@13E07
	call	HANDLE_ADDRESS	;@13E08
	mov	si, word ptr es:[bp+8]	;@13E0B
	pop	bp	;@13E0F
	pop	es	;@13E10
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13E11
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13E15
	xor	ch, ch	;@13E19
	mov	bp, word ptr es:[bp+OBJ_INDEX]	;@13E1B
	jmp	WRITE_LOCALS	;@13E1F
; OBJ_WRITE_LOCALS, OBJ_WRITE_LOCALS_2: object items of kinds 15h and 16h: Turbo Debugger's local
; symbol records.
OBJ_WRITE_LOCALS	label	near
	mov	bx, word ptr es:[bp+0Ch]	;@13E22
	mov	dx, word ptr es:[bp+0Eh]	;@13E26
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13E2A
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13E2E
	mov	bp, word ptr es:[bp+OBJ_INDEX]	;@13E32
	jmp	WRITE_LOCALS_2	;@13E36
OBJ_WRITE_LOCALS_2	label	near
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13E39
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13E3D
	mov	bp, word ptr es:[bp+OBJ_INDEX]	;@13E41
	jmp	WRITE_LOCALS_3	;@13E45

; ORDER_SEGMENTS: with /a (alphabetic segment order), the segment items sorted by name.
ORDER_SEGMENTS:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@13E48
	jcxz	@@6	;@13E4C
@@1:	mov	ax, cx	;@13E4E
	push	cs	;@13E50
	call	HANDLE_ADDRESS	;@13E51
	cmp	byte ptr es:[bp+4], 0	;@13E54
	je	@@4	;@13E59
@@2:	mov	cx, word ptr es:[bp+2]	;@13E5B
@@3:	jcxz	@@5	;@13E5F
	jmp	@@1	;@13E61
@@4:	test	byte ptr es:[bp+19h], 2	;@13E63
	jne	@@2	;@13E68
	call	@@19	;@13E6A
	push	cs	;@13E6D
	call	ADDRESS_HANDLE	;@13E6E
	mov	dx, ax	;@13E71
	push	cx	;@13E73
	call	@@7	;@13E74
	pop	cx	;@13E77
	jmp	@@3	;@13E78
@@5:	mov	ax, word ptr ds:[SORTED_SEGMENT_HEAD]	;@13E7A
	and	ax, ax	;@13E7D
	je	@@6	;@13E7F
	xchg	word ptr ds:[OBJ_ITEM_HEAD], ax	;@13E81
	push	ax	;@13E85
	mov	ax, word ptr ds:[SORTED_SEGMENT_TAIL]	;@13E86
	push	cs	;@13E89
	call	HANDLE_ADDRESS	;@13E8A
	pop	ax	;@13E8D
	mov	word ptr es:[bp+OBJ_NEXT], ax	;@13E8E
	and	ax, ax	;@13E92
	je	@@6	;@13E94
	push	ax	;@13E96
	push	cs	;@13E97
	call	ADDRESS_HANDLE	;@13E98
	mov	cx, ax	;@13E9B
	pop	ax	;@13E9D
	push	cs	;@13E9E
	call	HANDLE_ADDRESS	;@13E9F
	mov	word ptr es:[bp], cx	;@13EA2
@@6:	ret	;@13EA6
@@7:	mov	cx, word ptr ds:[SORTED_SEGMENT_HEAD]	;@13EA7
@@8:	jcxz	@@9	;@13EAB
	push	cx	;@13EAD
	push	dx	;@13EAE
	mov	ax, cx	;@13EAF
	call	@@14	;@13EB1
	pop	dx	;@13EB4
	pop	cx	;@13EB5
	jae	@@9	;@13EB6
	mov	ax, cx	;@13EB8
	push	cs	;@13EBA
	call	HANDLE_ADDRESS	;@13EBB
	mov	cx, word ptr es:[bp+OBJ_NEXT]	;@13EBE
	jmp	@@8	;@13EC2
@@9:	mov	ax, dx	;@13EC4
	push	cs	;@13EC6
	call	HANDLE_ADDRESS	;@13EC7
	push	bp	;@13ECA
	push	es	;@13ECB
	push	cs	;@13ECC
	call	ADDRESS_HANDLE	;@13ECD
	mov	dx, ax	;@13ED0
	jcxz	@@10	;@13ED2
	push	ds	;@13ED4
	mov	ax, cx	;@13ED5
	push	cs	;@13ED7
	call	HANDLE_ADDRESS	;@13ED8
	push	es	;@13EDB
	pop	ds	;@13EDC
	mov	ax, word ptr ds:[bp+OBJ_PREV]	;@13EDD
	mov	word ptr ds:[bp+OBJ_PREV], dx	;@13EE1
	pop	ds	;@13EE5
	jmp	short @@11	;@13EE6
@@10:	mov	ax, word ptr ds:[SORTED_SEGMENT_TAIL]	;@13EE8
	mov	word ptr ds:[SORTED_SEGMENT_TAIL], dx	;@13EEB
@@11:	and	ax, ax	;@13EEF
	je	@@12	;@13EF1
	push	ds	;@13EF3
	push	cs	;@13EF4
	call	HANDLE_ADDRESS	;@13EF5
	push	es	;@13EF8
	pop	ds	;@13EF9
	mov	word ptr ds:[bp+2], dx	;@13EFA
	pop	ds	;@13EFE
	jmp	short @@13	;@13EFF
@@12:	mov	word ptr ds:[SORTED_SEGMENT_HEAD], dx	;@13F01
@@13:	pop	es	;@13F05
	pop	bp	;@13F06
	mov	word ptr es:[bp], ax	;@13F07
	mov	word ptr es:[bp+2], cx	;@13F0B
	ret	;@13F0F
@@14:	push	cs	;@13F10
	call	HANDLE_ADDRESS	;@13F11
	call	@@18	;@13F14
	push	es	;@13F17
	mov	si, di	;@13F18
	mov	bx, cx	;@13F1A
	mov	ax, dx	;@13F1C
	push	cs	;@13F1E
	call	HANDLE_ADDRESS	;@13F1F
	call	@@18	;@13F22
	pop	ds	;@13F25
	cmp	cx, bx	;@13F26
	mov	bh, cl	;@13F28
	jb	@@15	;@13F2A
	mov	cl, bl	;@13F2C
@@15:	repe cmpsb	;@13F2E
	je	@@17	;@13F30
@@16:	mov	ax, ss	;@13F32
	mov	ds, ax	;@13F34
	ret	;@13F36
@@17:	cmp	bl, bh	;@13F37
	jmp	@@16	;@13F39
@@18:	mov	ax, word ptr es:[bp+6]	;@13F3B
	mov	cl, byte ptr es:[bp+5]	;@13F3F
	mov	ch, 0	;@13F43
	push	cs	;@13F45
	call	SMALL_HANDLE_ADDRESS	;@13F46
	ret	;@13F49
@@19:	push	bp	;@13F4A
	push	es	;@13F4B
	mov	dx, word ptr es:[bp]	;@13F4C
	mov	cx, word ptr es:[bp+2]	;@13F50
	jcxz	@@20	;@13F54
	push	ds	;@13F56
	mov	ax, cx	;@13F57
	push	cs	;@13F59
	call	HANDLE_ADDRESS	;@13F5A
	push	es	;@13F5D
	pop	ds	;@13F5E
	mov	word ptr ds:[bp], dx	;@13F5F
	pop	ds	;@13F63
	jmp	short @@21	;@13F64
@@20:	mov	word ptr ds:[OBJ_ITEM_TAIL], dx	;@13F66
@@21:	and	dx, dx	;@13F6A
	je	@@22	;@13F6C
	push	ds	;@13F6E
	mov	ax, dx	;@13F6F
	push	cs	;@13F71
	call	HANDLE_ADDRESS	;@13F72
	push	es	;@13F75
	pop	ds	;@13F76
	mov	word ptr ds:[bp+2], cx	;@13F77
	pop	ds	;@13F7B
	jmp	short @@23	;@13F7C
@@22:	mov	word ptr ds:[OBJ_ITEM_HEAD], cx	;@13F7E
@@23:	pop	es	;@13F82
	pop	bp	;@13F83
	ret	;@13F84
; OBJ_WRITE_MODULE, OBJ_WRITE_DEPENDENCY, OBJ_WRITE_INCLUDELIB, OBJ_WRITE_GROUP, OBJ_WRITE_EXTERN,
; OBJ_WRITE_SEGMENT, OBJ_WRITE_SEGMENT_2: write an object item's records, called by
; WRITE_OBJECT_MODULE through FOR_EACH_OF_KIND. OBJ_WRITE_MODULE writes the module's THEADR
; (WRITE_THEADR) and sets KIND_ITEM_WRITTEN. OBJ_WRITE_SEGMENT writes, for a segment without
; OSEG_ATTR bit 1, its LNAMES and SEGDEF (WRITE_LNAMES_SEGDEF: name, frame, class, attributes,
; size), keeping its index at +8. OBJ_WRITE_GROUP writes a group's GRPDEF with its segments'
; indexes, keeping its index at +8. OBJ_WRITE_SEGMENT_2 writes a segment with OSEG_ATTR bit 1
; (placed in the segment OSEG_FRAME) as a COMDEF entry (WRITE_COMDEF with CH 2: the outer
; segment's index as the type, its size as the length), keeping its index ORed with 4000h at +8.
OBJ_WRITE_MODULE	label	near
	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0FFh	;@13F85
	mov	dx, word ptr es:[bp+OBJ_NAME]	;@13F8A
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13F8E
	jmp	WRITE_THEADR	;@13F92
OBJ_WRITE_SEGMENT	label	near
	mov	dl, byte ptr es:[bp+OSEG_ATTR]	;@13F95
	test	dl, 2	;@13F99
	jne	@@24	;@13F9C
	push	es	;@13F9E
	push	bp	;@13F9F
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13FA0
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13FA4
	mov	bx, word ptr es:[bp+OSEG_FRAME]	;@13FA8
	mov	si, word ptr es:[bp+OSEG_CLASS]	;@13FAC
	mov	dh, byte ptr es:[bp+OSEG_CLASS_LENGTH]	;@13FB0
	mov	di, word ptr es:[bp+OSEG_SIZE]	;@13FB4
	mov	bp, word ptr es:[bp+OSEG_SIZE_HIGH]	;@13FB8
	call	WRITE_LNAMES_SEGDEF	;@13FBC
	pop	bp	;@13FBF
	pop	es	;@13FC0
	mov	word ptr es:[bp+OBJ_INDEX], ax	;@13FC1
@@24:	ret	;@13FC5
OBJ_WRITE_GROUP	label	near
	push	es	;@13FC6
	push	bp	;@13FC7
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13FC8
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13FCC
	call	WRITE_GRPDEF	;@13FD0
	pop	bp	;@13FD3
	pop	es	;@13FD4
	mov	word ptr es:[bp+OBJ_INDEX], ax	;@13FD5
	mov	cx, word ptr es:[bp+OGRP_SEGMENTS]	;@13FD9
@@25:	jcxz	@@26	;@13FDD
	mov	ax, cx	;@13FDF
	push	cs	;@13FE1
	call	HANDLE_ADDRESS	;@13FE2
	push	es	;@13FE5
	push	bp	;@13FE6
	mov	ax, word ptr es:[bp+OBJ_INDEX]	;@13FE7
	call	WRITE_GROUP_MEMBER	;@13FEB
	pop	bp	;@13FEE
	pop	es	;@13FEF
	mov	cx, word ptr es:[bp+OSEG_GROUP_NEXT]	;@13FF0
	jmp	@@25	;@13FF4
@@26:	jmp	END_GROUP_RECORD	;@13FF6
; OBJ_WRITE_COMM: write a communal variable's COMDEF entry (WRITE_COMDEF): its name; CH 1 for FAR
; when OCOMM_FAR (+14h) is set, else 0 for NEAR; the element count DX:BX (+0Ch, +0Eh); and the
; element size DI:SI (+10h, +12h). The external index it gets is kept at +8.
OBJ_WRITE_COMM	label	near
	push	es	;@13FF9
	push	bp	;@13FFA
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13FFB
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13FFF
	mov	ch, byte ptr es:[bp+OCOMM_FAR]	;@14003
	and	ch, ch	;@14007
	je	@@27	;@14009
	mov	ch, 1	;@1400B
@@27:	mov	bx, word ptr es:[bp+OCOMM_COUNT]	;@1400D
	mov	dx, word ptr es:[bp+OCOMM_COUNT_HIGH]	;@14011
	mov	si, word ptr es:[bp+OCOMM_SIZE]	;@14015
	mov	di, word ptr es:[bp+OCOMM_SIZE_HIGH]	;@14019
	call	WRITE_COMDEF	;@1401D
	pop	bp	;@14020
	pop	es	;@14021
	mov	word ptr es:[bp+OBJ_INDEX], ax	;@14022
	ret	;@14026
OBJ_WRITE_SEGMENT_2	label	near
	test	byte ptr es:[bp+OSEG_ATTR], 2	;@14027
	je	@@28	;@1402C
	push	es	;@1402E
	push	bp	;@1402F
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@14030
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@14034
	mov	ch, 2	;@14038
	mov	si, word ptr es:[bp+OSEG_SIZE]	;@1403A
	mov	di, word ptr es:[bp+OSEG_SIZE_HIGH]	;@1403E
	mov	ax, word ptr es:[bp+OSEG_FRAME]	;@14042
	push	cs	;@14046
	call	HANDLE_ADDRESS	;@14047
	mov	bx, word ptr es:[bp+8]	;@1404A
	call	WRITE_COMDEF	;@1404E
	pop	bp	;@14051
	pop	es	;@14052
	or	ax, 4000h	;@14053
	mov	word ptr es:[bp+OBJ_INDEX], ax	;@14056
@@28:	ret	;@1405A
; OBJ_WRITE_EXTERN: an external's EXTDEF (index kept at +8); with /zi (OPTION_FLAGS 4000h) also its
; type record (WRITE_EXTERNAL_TYPE).
OBJ_WRITE_EXTERN	label	near
	push	es	;@1405B
	push	bp	;@1405C
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@1405D
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@14061
	call	WRITE_EXTDEF	;@14065
	pop	bp	;@14068
	pop	es	;@14069
	mov	word ptr es:[bp+OBJ_INDEX], ax	;@1406A
	test	word ptr ds:[OPTION_FLAGS], 4000h	;@1406E
	jne	@@29	;@14074
	ret	;@14076
@@29:	push	es	;@14077
	push	bp	;@14078
	call	FLUSH_PENDING_RECORD	;@14079
	pop	bp	;@1407C
	pop	es	;@1407D
	mov	ax, word ptr es:[bp+OEXT_TYPE]	;@1407E
	call	WRITE_EXTERNAL_TYPE	;@14082
	jmp	END_EXTDEF	;@14085
; OBJ_WRITE_PUBLICDLL, OBJ_WRITE_LPUBDEF: object items of kind 12h (a PUBLICDLL: PUBDEF and EXPDEF)
; and 13h (a symbol a fixup refers to that is not public: an LPUBDEF, B6h, a local public); kind
; 0Bh, a public, is written by the local @@30 just after.
OBJ_WRITE_PUBLICDLL	label	near
	push	es	;@14088
	push	bp	;@14089
	call	@@30	;@1408A
	pop	bp	;@1408D
	pop	es	;@1408E
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@1408F
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@14093
	jmp	WRITE_EXPDEF	;@14097
@@30:	xor	si, si	;@1409A
	xor	di, di	;@1409C
	mov	cx, word ptr es:[bp+OPUB_SEGMENT]	;@1409E
	jcxz	@@32	;@140A2
	mov	dx, word ptr es:[bp+OPUB_GROUP]	;@140A4
	push	es	;@140A8
	push	bp	;@140A9
	mov	ax, cx	;@140AA
	push	cs	;@140AC
	call	HANDLE_ADDRESS	;@140AD
	mov	si, word ptr es:[bp+8]	;@140B0
	cmp	dx, cx	;@140B4
	je	@@31	;@140B6
	mov	ax, dx	;@140B8
	push	cs	;@140BA
	call	HANDLE_ADDRESS	;@140BB
	mov	di, word ptr es:[bp+8]	;@140BE
@@31:	pop	bp	;@140C2
	pop	es	;@140C3
@@32:	mov	bx, word ptr es:[bp+OPUB_OFFSET]	;@140C4
	mov	dx, word ptr es:[bp+OPUB_OFFSET_HIGH]	;@140C8
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@140CC
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@140D0
	push	es	;@140D4
	push	bp	;@140D5
	call	WRITE_PUBDEF	;@140D6
	pop	bp	;@140D9
	pop	es	;@140DA
	test	word ptr ds:[OPTION_FLAGS], 4000h	;@140DB
	jne	@@33	;@140E1
	ret	;@140E3
@@33:	mov	ax, word ptr es:[bp+OPUB_NUMBER]	;@140E4
	jmp	WRITE_PUBLIC_TYPE	;@140E8
OBJ_WRITE_LPUBDEF	label	near
	xor	si, si	;@140EB
	xor	di, di	;@140ED
	mov	cx, word ptr es:[bp+OPUB_SEGMENT]	;@140EF
	jcxz	@@35	;@140F3
	mov	dx, word ptr es:[bp+OPUB_GROUP]	;@140F5
	push	es	;@140F9
	push	bp	;@140FA
	mov	ax, cx	;@140FB
	push	cs	;@140FD
	call	HANDLE_ADDRESS	;@140FE
	mov	si, word ptr es:[bp+8]	;@14101
	cmp	dx, cx	;@14105
	je	@@34	;@14107
	mov	ax, dx	;@14109
	push	cs	;@1410B
	call	HANDLE_ADDRESS	;@1410C
	mov	di, word ptr es:[bp+8]	;@1410F
@@34:	pop	bp	;@14113
	pop	es	;@14114
@@35:	mov	bx, word ptr es:[bp+OPUB_OFFSET]	;@14115
	mov	dx, word ptr es:[bp+OPUB_OFFSET_HIGH]	;@14119
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@1411D
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@14121
	jmp	WRITE_LPUBDEF	;@14125
; OBJ_WRITE_MODEND: the object item of kind 0Eh (END and its start address) as the MODEND record.
OBJ_WRITE_MODEND	label	near
	cmp	byte ptr es:[bp+5], 0	;@14128
	je	@@36	;@1412D
	mov	bx, 1A80h	;@1412F
	mov	ax, word ptr es:[bp+0Ah]	;@14132
	mov	dx, word ptr es:[bp+0Ch]	;@14136
	push	es	;@1413A
	push	bp	;@1413B
	push	cs	;@1413C
	call	HANDLE_ADDRESS	;@1413D
	mov	si, word ptr es:[bp+8]	;@14140
	mov	al, byte ptr es:[bp+4]	;@14144
	xlat	;@14148
	mov	cl, al	;@14149
	mov	ax, dx	;@1414B
	push	cs	;@1414D
	call	HANDLE_ADDRESS	;@1414E
	mov	di, word ptr es:[bp+8]	;@14151
	mov	al, byte ptr es:[bp+4]	;@14155
	xlat	;@14159
	mov	ch, al	;@1415A
	pop	bp	;@1415C
	pop	es	;@1415D
	mov	bx, word ptr es:[bp+6]	;@1415E
	mov	dx, word ptr es:[bp+8]	;@14162
@@36:	mov	al, byte ptr es:[bp+5]	;@14166
	jmp	WRITE_MODEND	;@1416A
; OBJ_WRITE_SEGMENT_DATA: write a segment's data stream as data records. Each run of data entries
; (kind 3, with the fixup blocks among them, up to 400h bytes) becomes one LEDATA record followed
; by the run's fixups. Each DUP entry (kind 2) becomes an LIDATA record (WRITE_DUP_BLOCK) followed
; by its fixups (DUP_BLOCK_FIXUPS). A DUP entry with an empty item list (+0Ch 0) ends the whole
; walk, so nothing after it is written. Other entries (room reserved, ORG marks) are passed over.
OBJ_WRITE_SEGMENT_DATA	label	near
	mov	ax, word ptr es:[bp+OBJ_INDEX]	;@1416D
	mov	word ptr ds:[DATA_SEGMENT_INDEX], ax	;@14171
	mov	ax, word ptr es:[bp+OSEG_FIRST]	;@14174
	and	ax, ax	;@14178
	je	@@39	;@1417A
@@37:	push	cs	;@1417C
	call	HANDLE_ADDRESS	;@1417D
	mov	al, byte ptr es:[bp+4]	;@14180
	cmp	al, 6	;@14184
	je	@@40	;@14186
	cmp	al, 3	;@14188
	je	@@40	;@1418A
	cmp	al, 2	;@1418C
	jne	@@38	;@1418E
	jmp	@@50	;@14190
@@38:	mov	ax, word ptr es:[bp+2]	;@14193
	and	ax, ax	;@14197
	jne	@@37	;@14199
@@39:	ret	;@1419B
@@40:	push	cs	;@1419C
	call	ADDRESS_HANDLE	;@1419D
	mov	word ptr ds:[DATA_RUN_START], ax	;@141A0
@@41:	cmp	byte ptr es:[bp+4], 3	;@141A3
	je	@@42	;@141A8
	mov	ax, word ptr es:[bp+2]	;@141AA
	push	cs	;@141AE
	call	HANDLE_ADDRESS	;@141AF
	jmp	@@41	;@141B2
@@42:	mov	bx, word ptr es:[bp+8]	;@141B4
	mov	ax, word ptr es:[bp+0Ah]	;@141B8
	mov	word ptr ds:[DATA_OFFSET], bx	;@141BC
	mov	word ptr ds:[DATA_OFFSET+2], ax	;@141C0
	mov	dx, word ptr ds:[DATA_SEGMENT_INDEX]	;@141C3
	push	es	;@141C7
	push	bp	;@141C8
	call	WRITE_LEDATA_BEGIN	;@141C9
	pop	bp	;@141CC
	pop	ds	;@141CD
	xor	dx, dx	;@141CE
@@43:	mov	si, bp	;@141D0
	add	si, 0Eh	;@141D2
	mov	cx, word ptr ds:[bp+0Ch]	;@141D5
	mov	di, dx	;@141D9
	add	dx, cx	;@141DB
	call	LEDATA_PUT_BYTES	;@141DD
	push	es	;@141E0
	push	ds	;@141E1
	pop	es	;@141E2
	push	cs	;@141E3
	call	ADDRESS_HANDLE	;@141E4
	mov	word ptr ss:[DATA_RUN_END], ax	;@141E7
	pop	es	;@141EB
@@44:	mov	ax, word ptr ds:[bp+2]	;@141EC
	and	ax, ax	;@141F0
	je	@@45	;@141F2
	push	es	;@141F4
	push	cs	;@141F5
	call	HANDLE_ADDRESS	;@141F6
	push	es	;@141F9
	pop	ds	;@141FA
	pop	es	;@141FB
	mov	al, byte ptr ds:[bp+4]	;@141FC
	cmp	al, 6	;@14200
	je	@@44	;@14202
	cmp	al, 3	;@14204
	jne	@@45	;@14206
	mov	ax, word ptr ds:[bp+0Ch]	;@14208
	add	ax, dx	;@1420C
	cmp	ax, 400h	;@1420E
	jb	@@43	;@14211
@@45:	mov	di, dx	;@14213
	mov	ax, ss	;@14215
	mov	ds, ax	;@14217
	call	WRITE_LEDATA_END	;@14219
	call	CLEAR_PENDING_RECORD	;@1421C
	mov	ax, word ptr ds:[DATA_RUN_START]	;@1421F
@@46:	cmp	ax, word ptr ds:[DATA_RUN_END]	;@14222
	je	@@49	;@14226
	push	cs	;@14228
	call	HANDLE_ADDRESS	;@14229
	cmp	byte ptr es:[bp+4], 6	;@1422C
	je	@@47	;@14231
	mov	ax, word ptr es:[bp+2]	;@14233
	jmp	@@46	;@14237
@@47:	mov	di, 0Ah	;@14239
@@48:	add	di, bp	;@1423C
	mov	ax, word ptr es:[di+1]	;@1423E
	sub	ax, word ptr ds:[DATA_OFFSET]	;@14242
	push	es	;@14246
	push	bp	;@14247
	push	di	;@14248
	call	OBJ_WRITE_FIXUP	;@14249
	pop	di	;@1424C
	pop	bp	;@1424D
	pop	es	;@1424E
	sub	di, bp	;@1424F
	add	di, 9	;@14251
	cmp	di, word ptr es:[bp+6]	;@14254
	jb	@@48	;@14258
	mov	ax, word ptr es:[bp+2]	;@1425A
	jmp	@@46	;@1425E
@@49:	call	FLUSH_PENDING_RECORD	;@14260
	mov	ax, word ptr ds:[DATA_RUN_END]	;@14263
	push	cs	;@14266
	call	HANDLE_ADDRESS	;@14267
	jmp	@@38	;@1426A
@@50:	push	cs	;@1426D
	call	ADDRESS_HANDLE	;@1426E
	mov	word ptr ds:[DATA_RUN_END], ax	;@14271
	cmp	word ptr es:[bp+0Ch], 0	;@14274
	je	@@52	;@14279
	call	@@53	;@1427B
	mov	dx, word ptr ds:[DATA_SEGMENT_INDEX]	;@1427E
	mov	bx, word ptr es:[bp+6]	;@14282
	mov	ax, word ptr es:[bp+8]	;@14286
	mov	word ptr ds:[DATA_OFFSET], bx	;@1428A
	mov	word ptr ds:[DATA_OFFSET+2], ax	;@1428E
	call	WRITE_LIDATA_BEGIN	;@14291
	mov	byte ptr ds:[LIDATA_RECORD_OPEN], 0	;@14294
	call	WRITE_DUP_BLOCK	;@14299
	cmp	byte ptr ds:[LIDATA_RECORD_OPEN], 0	;@1429C
	je	@@51	;@142A1
	call	END_LIDATA_RECORD	;@142A3
@@51:	mov	ax, word ptr es:[bp+10h]	;@142A6
	add	word ptr ds:[DATA_OFFSET], ax	;@142AA
	mov	ax, word ptr es:[bp+12h]	;@142AE
	adc	word ptr ds:[DATA_OFFSET+2], ax	;@142B2
	call	CLEAR_PENDING_RECORD	;@142B6
	call	LIDATA_HEADER_SIZES	;@142B9
	mov	word ptr ds:[LIDATA_BLOCK_HEADER], ax	;@142BC
	mov	word ptr ds:[LIDATA_LEAF_HEADER], bx	;@142BF
	xor	dx, dx	;@142C3
	call	DUP_BLOCK_FIXUPS	;@142C5
	call	FLUSH_PENDING_RECORD	;@142C8
	mov	ax, word ptr ds:[DATA_RUN_END]	;@142CB
	push	cs	;@142CE
	call	HANDLE_ADDRESS	;@142CF
	jmp	@@38	;@142D2
@@52:	ret	;@142D5
@@53:	xor	cl, cl	;@142D6
	cmp	word ptr es:[bp+8], 0	;@142D8
	jne	@@59	;@142DD
	cmp	word ptr es:[bp+16h], 0	;@142DF
	jne	@@59	;@142E4
@@54:	push	es	;@142E6
	push	bp	;@142E7
	mov	ax, word ptr es:[bp+0Ch]	;@142E8
	push	cs	;@142EC
	call	HANDLE_ADDRESS	;@142ED
@@55:	cmp	byte ptr es:[bp+4], 2	;@142F0
	jne	@@57	;@142F5
	cmp	word ptr es:[bp+16h], 0	;@142F7
	je	@@56	;@142FC
	mov	cl, 1	;@142FE
@@56:	call	@@54	;@14300
@@57:	mov	ax, word ptr es:[bp+2]	;@14303
	or	ax, ax	;@14307
	je	@@58	;@14309
	push	cs	;@1430B
	call	HANDLE_ADDRESS	;@1430C
	jmp	@@55	;@1430F
@@58:	pop	bp	;@14311
	pop	es	;@14312
	ret	;@14313
@@59:	mov	cl, 1	;@14314
	ret	;@14316
; WRITE_DUP_BLOCK, DUP_BLOCK_NEXT, DUP_BLOCK_ITEM, DUP_BLOCK_DONE, COUNT_DUP_ITEMS: a DUP block of a
; segment's data as a repeat block: its items (data, zeros, nested blocks) counted and written.
WRITE_DUP_BLOCK	label	near
@@60:	call	COUNT_DUP_ITEMS	;@14317
	jcxz	@@61	;@1431A
	mov	byte ptr ds:[LIDATA_RECORD_OPEN], 1	;@1431C
@@61:	add	cx, bx	;@14321
	mov	ax, word ptr es:[bp+14h]	;@14323
	mov	dx, word ptr es:[bp+16h]	;@14327
	call	WRITE_LIDATA_REPEAT	;@1432B
	push	es	;@1432E
	push	bp	;@1432F
	mov	ax, word ptr es:[bp+0Ch]	;@14330
	push	cs	;@14334
	call	HANDLE_ADDRESS	;@14335
	jmp	short DUP_BLOCK_ITEM	;@14338
DUP_BLOCK_NEXT	label	near
@@62:	mov	ax, word ptr es:[bp+2]	;@1433A
	or	ax, ax	;@1433E
	je	DUP_BLOCK_DONE	;@14340
	push	cs	;@14342
	call	HANDLE_ADDRESS	;@14343
DUP_BLOCK_ITEM	label	near
@@63:	mov	al, byte ptr es:[bp+4]	;@14346
	cmp	al, 3	;@1434A
	je	@@64	;@1434C
	cmp	al, 7	;@1434E
	je	@@65	;@14350
	cmp	al, 2	;@14352
	je	@@66	;@14354
	jmp	DUP_BLOCK_NEXT	;@14356
@@64:	mov	cx, word ptr es:[bp+0Ch]	;@14358
	mov	si, bp	;@1435C
	add	si, 0Eh	;@1435E
	call	WRITE_LIDATA_BYTES	;@14361
	jmp	DUP_BLOCK_NEXT	;@14364
@@65:	mov	cx, word ptr es:[bp+0Ch]	;@14366
	call	WRITE_LIDATA_ZEROS	;@1436A
	jmp	DUP_BLOCK_NEXT	;@1436D
@@66:	call	WRITE_DUP_BLOCK	;@1436F
	jmp	DUP_BLOCK_NEXT	;@14372
DUP_BLOCK_DONE	label	near
@@67:	pop	bp	;@14374
	pop	es	;@14375
	ret	;@14376
COUNT_DUP_ITEMS	label	near
@@68:	push	es	;@14377
	push	bp	;@14378
	xor	bx, bx	;@14379
	xor	cx, cx	;@1437B
	mov	ax, word ptr es:[bp+0Ch]	;@1437D
	or	ax, ax	;@14381
	je	@@72	;@14383
@@69:	push	cs	;@14385
	call	HANDLE_ADDRESS	;@14386
	mov	al, byte ptr es:[bp+4]	;@14389
	cmp	al, 3	;@1438D
	je	@@70	;@1438F
	cmp	al, 2	;@14391
	je	@@70	;@14393
	cmp	al, 7	;@14395
	jne	@@71	;@14397
	inc	bx	;@14399
	jmp	short @@71	;@1439A
@@70:	inc	cx	;@1439C
@@71:	mov	ax, word ptr es:[bp+2]	;@1439D
	or	ax, ax	;@143A1
	jne	@@69	;@143A3
@@72:	pop	bp	;@143A5
	pop	es	;@143A6
	ret	;@143A7
; DUP_BLOCK_FIXUPS: the fixups inside a DUP block written (their places relative to the block).
DUP_BLOCK_FIXUPS	label	near
@@73:	add	dx, word ptr ds:[LIDATA_BLOCK_HEADER]	;@143A8
	xor	cx, cx	;@143AC
	xor	bx, bx	;@143AE
	push	es	;@143B0
	push	bp	;@143B1
	mov	ax, word ptr es:[bp+0Ch]	;@143B2
	push	cs	;@143B6
	call	HANDLE_ADDRESS	;@143B7
	jmp	short @@75	;@143BA
@@74:	mov	ax, word ptr es:[bp+2]	;@143BC
	or	ax, ax	;@143C0
	je	@@79	;@143C2
	push	cs	;@143C4
	call	HANDLE_ADDRESS	;@143C5
@@75:	mov	al, byte ptr es:[bp+4]	;@143C8
	cmp	al, 3	;@143CC
	je	@@76	;@143CE
	cmp	al, 7	;@143D0
	je	@@76	;@143D2
	cmp	al, 6	;@143D4
	je	@@78	;@143D6
	cmp	al, 2	;@143D8
	je	@@77	;@143DA
	jmp	@@74	;@143DC
@@76:	add	dx, word ptr ds:[LIDATA_LEAF_HEADER]	;@143DE
	mov	ax, word ptr es:[bp+0Ch]	;@143E2
	add	dx, ax	;@143E6
	add	bx, ax	;@143E8
	adc	cx, 0	;@143EA
	jmp	@@74	;@143ED
@@77:	call	DUP_BLOCK_FIXUPS	;@143EF
	push	dx	;@143F2
	mov	si, word ptr es:[bp+10h]	;@143F3
	mov	di, word ptr es:[bp+12h]	;@143F7
	mov	bx, word ptr es:[bp+14h]	;@143FB
	mov	cx, word ptr es:[bp+16h]	;@143FF
	call	far ptr FAR_MUL_32_RESULT	;@14403
	add	bx, word ptr es:[bp+6]	;@14408
	adc	cx, word ptr es:[bp+8]	;@1440C
	pop	dx	;@14410
	jmp	@@74	;@14411
@@78:	push	bx	;@14413
	push	cx	;@14414
	push	dx	;@14415
	mov	di, bp	;@14416
	add	di, 0Ah	;@14418
	mov	ax, word ptr es:[di+1]	;@1441B
	sub	ax, bx	;@1441F
	add	ax, dx	;@14421
	add	ax, word ptr ds:[LIDATA_LEAF_HEADER]	;@14423
	push	es	;@14427
	push	bp	;@14428
	call	OBJ_WRITE_FIXUP	;@14429
	pop	bp	;@1442C
	pop	es	;@1442D
	pop	dx	;@1442E
	pop	cx	;@1442F
	pop	bx	;@14430
	jmp	@@74	;@14431
@@79:	pop	bp	;@14433
	pop	es	;@14434
	ret	;@14435
; OBJ_WRITE_FIXUP: write one fixup of a fixup block (ES:DI, 9 bytes) as a FIXUPP subrecord
; (WRITE_FIXUP) at the place AX in the data record. Its kind (+0) goes in DL, the object indexes
; (+8) of its two items (+5, +7) in SI and DI, and their methods, looked up by the items' kinds in
; the table at 1A80h, in CL and CH (formerly FIXUP_TARGET_METHODS).
OBJ_WRITE_FIXUP	label	near
@@80:	push	ax	;@14436
	mov	ax, word ptr es:[di+5]	;@14437
	mov	dx, word ptr es:[di+7]	;@1443B
	mov	ch, byte ptr es:[di]	;@1443F
	mov	bx, 1A80h	;@14442
	push	cs	;@14445
	call	HANDLE_ADDRESS	;@14446
	mov	si, word ptr es:[bp+8]	;@14449
	mov	al, byte ptr es:[bp+4]	;@1444D
	xlat	;@14451
	mov	cl, al	;@14452
	mov	ax, dx	;@14454
	push	cs	;@14456
	call	HANDLE_ADDRESS	;@14457
	mov	di, word ptr es:[bp+8]	;@1445A
	mov	al, byte ptr es:[bp+4]	;@1445E
	xlat	;@14462
	mov	dl, ch	;@14463
	mov	ch, al	;@14465
	pop	bx	;@14467
	jmp	WRITE_FIXUP	;@14468

; FOR_EACH_OF_KIND: call BX for each entry of the list at [OBJ_ITEM_HEAD] whose kind (+4) is AL.
FOR_EACH_OF_KIND:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@1446B
@@1:	jcxz	@@3	;@1446F
	push	ax	;@14471
	mov	ax, cx	;@14472
	push	cs	;@14474
	call	HANDLE_ADDRESS	;@14475
	pop	ax	;@14478
	push	word ptr es:[bp+OBJ_NEXT]	;@14479
	cmp	byte ptr es:[bp+OBJ_KIND], al	;@1447D
	jne	@@2	;@14481
	push	ax	;@14483
	push	bx	;@14484
	call	bx	;@14485
	pop	bx	;@14487
	pop	ax	;@14488
@@2:	pop	cx	;@14489
	jmp	@@1	;@1448A
@@3:	ret	;@1448C
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)	;@1448D

; OBJ_FILE_INIT: the record buffer's state cleared, BX kept as the translator text, the buffer taken
; from DOS (DOS_LARGEST_BLOCK, DOS_ALLOC_SEGMENT: 400h paragraphs, or what DOS has but at least 41h;
; the RETURN_CARRY_FAR retry never runs), and the object file DX created (DOS_CREATE;
; FATAL_OBJ_WRITE if it cannot be).
OBJ_FILE_INIT:	xor	ax, ax	;@1448E
	mov	cx, 1Fh	;@14490
	push	ss	;@14493
	pop	es	;@14494
	mov	di, PENDING_RECORD_END	;@14495
	rep stosb	;@14498
	mov	word ptr ds:[TRANSLATOR_TEXT], bx	;@1449A
	push	dx	;@1449E
@@1:	push	cs	;@1449F
	call	DOS_LARGEST_BLOCK	;@144A0
	cmp	ax, 400h	;@144A3
	jae	@@2	;@144A6
	call	far ptr RETURN_CARRY_FAR	;@144A8
	jae	@@1	;@144AD
	cmp	ax, 41h	;@144AF
	jae	@@3	;@144B2
	mov	ax, 41h	;@144B4
	jmp	short @@3	;@144B7
@@2:	mov	ax, 400h	;@144B9
@@3:	pop	dx	;@144BC
	mov	cx, ax	;@144BD
	push	cs	;@144BF
	call	DOS_ALLOC_SEGMENT	;@144C0
	mov	word ptr ds:[PENDING_RECORD_END+2], ax	;@144C3
	shl	cx, 1	;@144C6
	shl	cx, 1	;@144C8
	shl	cx, 1	;@144CA
	shl	cx, 1	;@144CC
	mov	word ptr ds:[OBJ_BUFFER_SIZE], cx	;@144CE
	push	cs	;@144D2
	call	DOS_CREATE	;@144D3
	jae	@@4	;@144D6
	jmp	FATAL_OBJ_WRITE	;@144D8
@@4:	mov	word ptr ds:[OBJ_FILE_HANDLE], bx	;@144DB
	ret	;@144DF

; OBJ_FILE_DONE, OBJ_FILE_CLOSE: the record buffer freed and the object file closed; or the
; buffer flushed first.
OBJ_FILE_DONE:	mov	ax, word ptr ds:[PENDING_RECORD_END+2]	;@144E0
	mov	dx, word ptr ds:[OBJ_BUFFER_SIZE]	;@144E3
	mov	cl, 4	;@144E7
	shr	dx, cl	;@144E9
	push	cs	;@144EB
	call	DOS_FREE_SEGMENT	;@144EC
	mov	bx, word ptr ds:[OBJ_FILE_HANDLE]	;@144EF
	and	bx, bx	;@144F3
	je	@@1	;@144F5
	push	cs	;@144F7
	call	DOS_CLOSE	;@144F8
	mov	word ptr ds:[OBJ_FILE_HANDLE], 0	;@144FB
@@1:	ret	;@14501
OBJ_FILE_CLOSE:	mov	di, word ptr ds:[OBJ_BUFFER_USED]	;@14502
	and	di, di	;@14506
	je	@@1	;@14508
	mov	es, word ptr ds:[PENDING_RECORD_END+2]	;@1450A
	call	FLUSH_OBJ_BUFFER	;@1450E
@@1:	call	OBJ_FILE_DONE	;@14511
	jb	@@2	;@14514
	ret	;@14516
@@2:	jmp	FATAL_OBJ_WRITE	;@14517

; WRITE_THEADR: the THEADR record of the module's name (handle DX, CL characters), then, through
; END_THEADR, the translator COMENT unless /q.
WRITE_THEADR:	mov	al, 80h	;@1451A
	call	OMF_BEGIN_RECORD	;@1451C
	mov	ax, dx	;@1451F
	call	OMF_PUT_NAME	;@14521

; END_THEADR: the THEADR record ended; unless /q, a COMENT with the text at [TRANSLATOR_TEXT] (the
; "Turbo Assembler" translator record) follows.
END_THEADR:	call	OMF_END_RECORD	;@14524
	test	word ptr ds:[OPTION_FLAGS], 4	;@14527
	jne	@@1	;@1452D
	mov	si, word ptr ds:[TRANSLATOR_TEXT]	;@1452F
	mov	al, byte ptr [si]	;@14533
	or	al, al	;@14535
	je	@@1	;@14537
	jmp	WRITE_TRANSLATOR	;@14539
@@1:	ret	;@1453C

; WRITE_EMPTY_LNAMES: an LNAMES record of one empty name (name index 1).
WRITE_EMPTY_LNAMES:	mov	al, 96h	;@1453D
	call	OMF_BEGIN_RECORD	;@1453F
	xor	al, al	;@14542
	stosb	;@14544
	inc	word ptr ds:[LNAMES_INDEX_COUNT]	;@14545
	jmp	OMF_END_RECORD	;@14549

; WRITE_THEADR_TEXT: a THEADR record of the zero-ended name at SI, then, through END_THEADR, the
; translator COMENT unless /q. Used by WRITE_OBJECT_MODULE when there is no module item
; (THEADR_TEXT_PTR).
WRITE_THEADR_TEXT:	mov	al, 80h	;@1454C
	call	OMF_BEGIN_RECORD	;@1454E
	mov	bx, di	;@14551
	inc	di	;@14553
@@1:	lodsb	;@14554
	or	al, al	;@14555
	je	@@2	;@14557
	stosb	;@14559
	jmp	@@1	;@1455A
@@2:	mov	ax, di	;@1455C
	sub	ax, bx	;@1455E
	dec	ax	;@14560
	mov	byte ptr es:[bx], al	;@14561
	jmp	END_THEADR	;@14564

; WRITE_DEBUG_VERSION, WRITE_PASS_SEPARATOR: COMENT records of class A1h (the debug information's
; style and version) and A2h (the link pass separator).
WRITE_DEBUG_VERSION:	mov	al, 88h	;@14566
	call	OMF_BEGIN_RECORD	;@14568
	mov	al, 40h	;@1456B
	stosb	;@1456D
	mov	al, 0A1h	;@1456E
	stosb	;@14570
	jmp	OMF_END_RECORD	;@14571
WRITE_PASS_SEPARATOR:	mov	al, 88h	;@14574
	call	OMF_BEGIN_RECORD	;@14576
	mov	al, 40h	;@14579
	stosb	;@1457B
	mov	al, 0A2h	;@1457C
	stosb	;@1457E
	mov	al, 1	;@1457F
	stosb	;@14581
	jmp	OMF_END_RECORD	;@14582

; WRITE_DOSSEG: see the comment at WRITE_INCLUDELIB, below.
WRITE_DOSSEG:	mov	al, 88h	;@14585
	call	OMF_BEGIN_RECORD	;@14587
	mov	al, 0C0h	;@1458A
	stosb	;@1458C
	mov	al, 9Eh	;@1458D
	stosb	;@1458F
	jmp	OMF_END_RECORD	;@14590

; WRITE_INCLUDELIB: a COMENT record of class 9Fh (a library to search): the library's name (handle
; AX, CL characters) copied without a count byte.
WRITE_INCLUDELIB:	mov	dx, ax	;@14593
	mov	al, 88h	;@14595
	call	OMF_BEGIN_RECORD	;@14597
	mov	al, 0C0h	;@1459A
	stosb	;@1459C
	mov	al, 9Fh	;@1459D
	stosb	;@1459F
	mov	ax, dx	;@145A0
	xor	ch, ch	;@145A2
	push	es	;@145A4
	push	di	;@145A5
	push	cs	;@145A6
	call	SMALL_HANDLE_ADDRESS	;@145A7
	mov	si, di	;@145AA
	mov	ax, es	;@145AC
	mov	ds, ax	;@145AE
	pop	di	;@145B0
	pop	es	;@145B1
	rep movsb	;@145B2
	mov	ax, ss	;@145B4
	mov	ds, ax	;@145B6
	jmp	OMF_END_RECORD	;@145B8

; WRITE_DEPENDENCY: a COMENT of class E9h for MAKE's dependency checks: a source file's time BX,
; date DX and name (handle AX, CL characters); with CL 0 an empty E9h, which ends the list.
; Nothing is written with /q.
WRITE_DEPENDENCY:	test	word ptr ds:[OPTION_FLAGS], 4	;@145BB
	jne	@@2	;@145C1
	push	ax	;@145C3
	mov	al, 88h	;@145C4
	call	OMF_BEGIN_RECORD	;@145C6
	mov	al, 40h	;@145C9
	stosb	;@145CB
	mov	al, 0E9h	;@145CC
	stosb	;@145CE
	pop	ax	;@145CF
	and	cl, cl	;@145D0
	je	@@1	;@145D2
	push	ax	;@145D4
	mov	ax, bx	;@145D5
	stosw	;@145D7
	mov	ax, dx	;@145D8
	stosw	;@145DA
	pop	ax	;@145DB
	call	OMF_PUT_NAME	;@145DC
@@1:	jmp	OMF_END_RECORD	;@145DF
@@2:	ret	;@145E2

; WRITE_SOURCE_FILE, WRITE_EXTERNAL_TYPE, WRITE_PUBLIC_TYPE, END_STRUC_MEMBERS,
; WRITE_BEGIN_SCOPE, WRITE_COMPILE_PARAMS: Turbo Debugger's COMENT records: class E8h (a source
; file), E0h (an external's type), E1h (a public's type), E2h (a structure member), E5h (a scope
; begins), EAh (the compile parameters).
WRITE_SOURCE_FILE:	push	ax	;@145E3
	mov	al, 88h	;@145E4
	call	OMF_BEGIN_RECORD	;@145E6
	mov	al, 40h	;@145E9
	stosb	;@145EB
	mov	al, 0E8h	;@145EC
	stosb	;@145EE
	mov	ax, bp	;@145EF
	call	OMF_PUT_INDEX	;@145F1
	pop	ax	;@145F4
	and	bp, bp	;@145F5
	jne	@@1	;@145F7
	call	OMF_PUT_NAME	;@145F9
	mov	ax, bx	;@145FC
	stosw	;@145FE
	mov	ax, dx	;@145FF
	stosw	;@14601
	call	OMF_END_RECORD	;@14602
	inc	word ptr ds:[SOURCE_FILE_INDEX_COUNT]	;@14605
	mov	ax, word ptr ds:[SOURCE_FILE_INDEX_COUNT]	;@14609
	ret	;@1460C
@@1:	call	OMF_END_RECORD	;@1460D
	mov	ax, bp	;@14610
	ret	;@14612
WRITE_EXTERNAL_TYPE:	mov	dx, ax	;@14613
	mov	al, 88h	;@14615
	call	OMF_BEGIN_RECORD	;@14617
	mov	al, 40h	;@1461A
	stosb	;@1461C
	mov	al, 0E0h	;@1461D
	stosb	;@1461F
	mov	ax, dx	;@14620
	and	ah, 0Fh	;@14622
	call	OMF_PUT_INDEX	;@14625
	jmp	OMF_END_RECORD	;@14628
WRITE_PUBLIC_TYPE:	mov	dx, ax	;@1462B
	mov	al, 88h	;@1462D
	call	OMF_BEGIN_RECORD	;@1462F
	mov	al, 40h	;@14632
	stosb	;@14634
	mov	al, 0E1h	;@14635
	stosb	;@14637
	mov	ax, dx	;@14638
	and	ah, 0Fh	;@1463A
	call	OMF_PUT_INDEX	;@1463D
	xor	al, al	;@14640
	test	dh, 40h	;@14642
	je	@@1	;@14645
	mov	al, 28h	;@14647
@@1:	stosb	;@14649
	jmp	OMF_END_RECORD	;@1464A

; CLEAR_PENDING_RECORD: forget the object record being built ([PENDING_RECORD_TYPE] = 0).
CLEAR_PENDING_RECORD:	mov	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@1464D
	ret	;@14652

; WRITE_LINNUM_ENTRY: one line-number entry (line AX+1, offset BX:DX) for segment index SI and
; group index DI (0 for none), added to the pending LINNUM record when it is for the same segment
; and group, else in a new one.
WRITE_LINNUM_ENTRY:	inc	ax	;@14653
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14654
	je	WRITE_LINNUM_3	;@14659
	cmp	si, word ptr ds:[PENDING_RECORD_KEY]	;@1465B
	jne	WRITE_LINNUM_2	;@1465F
	cmp	di, word ptr ds:[LINNUM_GROUP_INDEX]	;@14661
	jne	WRITE_LINNUM_2	;@14665

; LINNUM_APPEND_ENTRY: add the line entry AX, BX (BX:DX with DX not 0) to the pending LINNUM
; record: 4 bytes in a 94h record, or 6 bytes in a 95h record when DX is not 0; a record of the
; other kind, or one with no room left, is flushed and a new one begun (WRITE_LINNUM_2,
; WRITE_LINNUM). On the 32-bit full-record path DI was already overwritten by the LES, so the new
; record gets a wrong group index (an original bug). (formerly LINNUM_ENTRY_32).
LINNUM_APPEND_ENTRY:	mov	cx, word ptr ds:[OBJ_BUFFER_USED]	;@14667
	and	dx, dx	;@1466B
	je	@@1	;@1466D
	test	byte ptr ds:[PENDING_RECORD_TYPE], 1	;@1466F
	je	WRITE_LINNUM_2	;@14674
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14676
	add	cx, 3FAh	;@1467A
	cmp	di, cx	;@1467E
	ja	WRITE_LINNUM_2	;@14680
	stosw	;@14682
	mov	ax, bx	;@14683
	stosw	;@14685
	mov	ax, dx	;@14686
	stosw	;@14688
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14689
	ret	;@1468D
@@1:	test	byte ptr ds:[PENDING_RECORD_TYPE], 1	;@1468E
	jne	WRITE_LINNUM_2	;@14693
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14695
	add	cx, 3FCh	;@14699
	cmp	di, cx	;@1469D
	ja	WRITE_LINNUM	;@1469F
	stosw	;@146A1
	mov	ax, bx	;@146A2
	stosw	;@146A4
	mov	word ptr ds:[PENDING_RECORD_END], di	;@146A5
	ret	;@146A9

; WRITE_LINNUM: the pending LINNUM record is full: DI reloaded with its group index
; (LINNUM_GROUP_INDEX), the record flushed and a new one begun for the same segment and group
; (WRITE_LINNUM_2, WRITE_LINNUM_3).
WRITE_LINNUM:	mov	di, word ptr ds:[LINNUM_GROUP_INDEX]	;@146AA
; WRITE_LINNUM_2: a line-number entry that does not fit the pending record (another segment SI or
; group DI, another offset size, or full): the pending record finished first (FLUSH_PENDING_RECORD).
WRITE_LINNUM_2:	push	ax	;@146AE
	push	di	;@146AF
	call	FLUSH_PENDING_RECORD	;@146B0
	pop	di	;@146B3
	pop	ax	;@146B4
; WRITE_LINNUM_3: a new LINNUM record begun (94h, or 95h for an offset DX above 0FFFFh) for the
; group DI and segment SI, kept pending; then the entry AX, DX:BX into it.
WRITE_LINNUM_3:	mov	word ptr ds:[PENDING_RECORD_KEY], si	;@146B5
	mov	word ptr ds:[LINNUM_GROUP_INDEX], di	;@146B9
	push	ax	;@146BD
	mov	al, 94h	;@146BE
	and	dx, dx	;@146C0
	je	@@1	;@146C2
	or	al, 1	;@146C4
@@1:	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@146C6
	call	OMF_BEGIN_RECORD	;@146C9
	mov	ax, word ptr ds:[LINNUM_GROUP_INDEX]	;@146CC
	call	OMF_PUT_INDEX	;@146CF
	mov	ax, si	;@146D2
	call	OMF_PUT_INDEX	;@146D4
	mov	word ptr ds:[PENDING_RECORD_END], di	;@146D7
	pop	ax	;@146DB
	jmp	LINNUM_APPEND_ENTRY	;@146DC

; FLUSH_PENDING_RECORD: the object record being built, if any (PENDING_RECORD_TYPE not 0), ended
; at PENDING_RECORD_END (OMF_END_RECORD). PENDING_RECORD_TYPE is left set; callers clear it
; (CLEAR_PENDING_RECORD) or begin a new record.
FLUSH_PENDING_RECORD:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@146DE
	je	@@1	;@146E3
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@146E5
	jmp	OMF_END_RECORD	;@146E9
@@1:	ret	;@146EC

; WRITE_HEX_BYTES, HEX_DIGIT: the hex text (handle AX, CL digits) added as CL/2 bytes to the
; pending record, which is begun as a COMENT (88h, attribute 40h, the class byte coming from the
; text) when none is pending; the record is left open. With CL below 2, HEX_BYTES_SETUP returns
; with CX 0 and nothing set up, and the LOOP then runs 65536 times (an original bug, harmless if
; ?DEBUG C text always has digits). HEX_DIGIT: AL = the value of the hex digit at DS:SI (upper or
; lower case), SI advanced.
WRITE_HEX_BYTES:	call	HEX_BYTES_SETUP	;@146ED
@@1:	call	HEX_DIGIT	;@146F0
	shl	al, 1	;@146F3
	shl	al, 1	;@146F5
	shl	al, 1	;@146F7
	shl	al, 1	;@146F9
	mov	ah, al	;@146FB
	call	HEX_DIGIT	;@146FD
	or	al, ah	;@14700
	stosb	;@14702
	loop	@@1	;@14703
	mov	ax, ss	;@14705
	mov	ds, ax	;@14707
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14709
	ret	;@1470D
HEX_DIGIT:	lodsb	;@1470E
	cmp	al, 39h	;@1470F
	ja	@@1	;@14711
	sub	al, 30h	;@14713
	ret	;@14715
@@1:	cmp	al, 61h	;@14716
	jb	@@2	;@14718
	sub	al, 20h	;@1471A
@@2:	sub	al, 37h	;@1471C
	ret	;@1471E

; HEX_BYTES_SETUP: WRITE_HEX_BYTES's setup: CX = CL/2 (returns at once when 0), the pending record
; (a COMENT 88h with attribute 40h begun when none is pending) at ES:DI, and DS:SI = the hex text
; of the handle AX (formerly HEX_TO_RECORD).
HEX_BYTES_SETUP:	xor	ch, ch	;@1471F
	shr	cx, 1	;@14721
	jcxz	@@2	;@14723
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14725
	je	@@3	;@1472A
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@1472C
@@1:	push	es	;@14730
	push	di	;@14731
	push	cs	;@14732
	call	SMALL_HANDLE_ADDRESS	;@14733
	mov	si, di	;@14736
	mov	ax, es	;@14738
	mov	ds, ax	;@1473A
	pop	di	;@1473C
	pop	es	;@1473D
@@2:	ret	;@1473E
@@3:	push	ax	;@1473F
	push	cx	;@14740
	mov	al, 88h	;@14741
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@14743
	call	OMF_BEGIN_RECORD	;@14746
	mov	al, 40h	;@14749
	stosb	;@1474B
	pop	cx	;@1474C
	pop	ax	;@1474D
	jmp	@@1	;@1474E

; WRITE_BEGIN_SCOPE: see the comment at WRITE_SOURCE_FILE, above.
WRITE_BEGIN_SCOPE:	mov	cx, ax	;@14750
	mov	al, 88h	;@14752
	call	OMF_BEGIN_RECORD	;@14754
	mov	al, 40h	;@14757
	stosb	;@14759
	mov	al, 0E5h	;@1475A
	and	dx, dx	;@1475C
	je	@@1	;@1475E
	or	al, 10h	;@14760
@@1:	stosb	;@14762
	mov	ax, cx	;@14763
	call	OMF_PUT_INDEX	;@14765

; SCOPE_PUT_OFFSET: the shared tail of the scope records (E5h from WRITE_BEGIN_SCOPE, E7h from
; WRITE_END_SCOPE_3): the offset BX, and DX when it is not 0, stored, and the record ended
; (formerly WRITE_END_SCOPE).
SCOPE_PUT_OFFSET:	mov	ax, bx	;@14768
	stosw	;@1476A
	mov	ax, dx	;@1476B
; WRITE_END_SCOPE_2: the offset's high word AX stored when not 0, then the record ended
; (OMF_END_RECORD).
WRITE_END_SCOPE_2:	and	ax, ax	;@1476D
	je	@@1	;@1476F
	stosw	;@14771
@@1:	jmp	OMF_END_RECORD	;@14772
; WRITE_END_SCOPE_3: Turbo Debugger's COMENT of class E7h (F7h for a 32-bit offset), a scope ends at
; the offset DX:BX.
WRITE_END_SCOPE_3:	mov	al, 88h	;@14775
	call	OMF_BEGIN_RECORD	;@14777
	mov	al, 40h	;@1477A
	stosb	;@1477C
	mov	al, 0E7h	;@1477D
	and	dx, dx	;@1477F
	je	@@1	;@14781
	or	al, 10h	;@14783
@@1:	stosb	;@14785
	jmp	SCOPE_PUT_OFFSET	;@14786

; WRITE_LOCALS: Turbo Debugger's COMENT of class E6h (F6h when DX is not 0), a symbol with an
; address: the name (handle AX, CL characters), the type BP (low 12 bits), a byte 28h when BP has
; 1000h set (else 0), the group index DI (0 for none), the segment index SI and the offset BX (and
; DX when not 0).
WRITE_LOCALS:	push	di	;@14788
	push	ax	;@14789
	mov	al, 88h	;@1478A
	call	OMF_BEGIN_RECORD	;@1478C
	mov	al, 40h	;@1478F
	stosb	;@14791
	mov	al, 0E6h	;@14792
	and	dx, dx	;@14794
	je	@@1	;@14796
	or	al, 10h	;@14798
@@1:	stosb	;@1479A
	pop	ax	;@1479B
	call	OMF_PUT_NAME	;@1479C
	mov	ax, bp	;@1479F
	and	ah, 0Fh	;@147A1
	call	OMF_PUT_INDEX	;@147A4
	xor	al, al	;@147A7
	test	bp, 1000h	;@147A9
	je	@@2	;@147AD
	mov	al, 28h	;@147AF
@@2:	stosb	;@147B1
	pop	ax	;@147B2
	call	OMF_PUT_INDEX	;@147B3
	mov	ax, si	;@147B6
	call	OMF_PUT_INDEX	;@147B8
	mov	ax, bx	;@147BB
	stosw	;@147BD
	mov	ax, dx	;@147BE
	and	ax, ax	;@147C0
	je	@@3	;@147C2
	stosw	;@147C4
@@3:	jmp	OMF_END_RECORD	;@147C5
; WRITE_LOCALS_2: Turbo Debugger's COMENT of class E6h, a local symbol: the name AX, the type BP
; (low 12 bits), class 2 and the word BX (a stack offset, inferred).
WRITE_LOCALS_2:	push	ax	;@147C8
	mov	al, 88h	;@147C9
	call	OMF_BEGIN_RECORD	;@147CB
	mov	al, 40h	;@147CE
	stosb	;@147D0
	mov	al, 0E6h	;@147D1
	stosb	;@147D3
	pop	ax	;@147D4
	call	OMF_PUT_NAME	;@147D5
	mov	ax, bp	;@147D8
	and	ah, 0Fh	;@147DA
	call	OMF_PUT_INDEX	;@147DD
	mov	al, 2	;@147E0
	stosb	;@147E2
	mov	ax, bx	;@147E3
	stosw	;@147E5
	jmp	OMF_END_RECORD	;@147E6
; WRITE_LOCALS_3: Turbo Debugger's COMENT of class E6h, a structure's or record's name
; (NOTE_STRUC_DEBUG_NAME: through entry 8 of the debug entry stream, or an object item of kind 16h):
; the name AX, the type BP (low 12 bits) and class 7, no value.
WRITE_LOCALS_3:	push	ax	;@147E9
	mov	al, 88h	;@147EA
	call	OMF_BEGIN_RECORD	;@147EC
	mov	al, 40h	;@147EF
	stosb	;@147F1
	mov	al, 0E6h	;@147F2
	stosb	;@147F4
	pop	ax	;@147F5
	call	OMF_PUT_NAME	;@147F6
	mov	ax, bp	;@147F9
	and	ah, 0Fh	;@147FB
	call	OMF_PUT_INDEX	;@147FE
	mov	al, 7	;@14801
	stosb	;@14803
	jmp	OMF_END_RECORD	;@14804

; WRITE_COMPILE_PARAMS: see the comment at WRITE_SOURCE_FILE, above.
WRITE_COMPILE_PARAMS:	mov	al, 88h	;@14807
	call	OMF_BEGIN_RECORD	;@14809
	mov	al, 40h	;@1480C
	stosb	;@1480E
	mov	al, 0EAh	;@1480F
	stosb	;@14811
	mov	ax, 4	;@14812
	stosw	;@14815
	call	OMF_END_RECORD	;@14816
	xor	bx, bx	;@14819
@@1:	mov	al, 88h	;@1481B
	call	OMF_BEGIN_RECORD	;@1481D
	mov	al, 40h	;@14820
	stosb	;@14822
	mov	al, 0E3h	;@14823
	stosb	;@14825
	mov	ax, bx	;@14826
	add	ax, 18h	;@14828
	call	OMF_PUT_INDEX	;@1482B
	push	bx	;@1482E
	shl	bx, 1	;@1482F
	shl	bx, 1	;@14831
	mov	si, word ptr [bx+COMPILE_PARAM_TEXTS]	;@14833
	mov	cx, word ptr [bx+COMPILE_PARAM_TEXTS+2]	;@14837
	rep movsb	;@1483B
	call	OMF_END_RECORD	;@1483D
	pop	bx	;@14840
	inc	bx	;@14841
	cmp	bx, 7	;@14842
	jne	@@1	;@14845
	ret	;@14847

; WRITE_TYPEDEF: Turbo Debugger's COMENT E3h type: the index BP, the name (handle AX, CL
; characters), the word BX, code 20h (a structure or record, item kind 19h) and the word DX.
; Called through SI by OBJ_WRITE_DEBUG, which loads this routine's code offset 44E4h as a number,
; after the type's member records (WRITE_RECORD_FIELD, WRITE_STRUC_MEMBER, END_STRUC_MEMBERS);
; WRITE_TYPEDEF_2 to _8 write the other kinds.
WRITE_TYPEDEF:	push	ax	;@14848
	mov	al, 88h	;@14849
	call	OMF_BEGIN_RECORD	;@1484B
	mov	al, 40h	;@1484E
	stosb	;@14850
	mov	al, 0E3h	;@14851
	stosb	;@14853
	mov	ax, bp	;@14854
	call	OMF_PUT_INDEX	;@14856
	pop	ax	;@14859
	call	OMF_PUT_NAME	;@1485A
	mov	ax, bx	;@1485D
	stosw	;@1485F
	mov	al, 20h	;@14860
	stosb	;@14862
	mov	ax, dx	;@14863
	stosw	;@14865
	jmp	OMF_END_RECORD	;@14866
; WRITE_TYPEDEF_2: a COMENT E3h type for a union (item kind 1Ah; WRITE_TYPEDEF's code 20h is a
; structure's): the index BP, the name AX, the word BX, code 21h and the word DX.
WRITE_TYPEDEF_2:	push	ax	;@14869
	mov	al, 88h	;@1486A
	call	OMF_BEGIN_RECORD	;@1486C
	mov	al, 40h	;@1486F
	stosb	;@14871
	mov	al, 0E3h	;@14872
	stosb	;@14874
	mov	ax, bp	;@14875
	call	OMF_PUT_INDEX	;@14877
	pop	ax	;@1487A
	call	OMF_PUT_NAME	;@1487B
	mov	ax, bx	;@1487E
	stosw	;@14880
	mov	al, 21h	;@14881
	stosb	;@14883
	mov	ax, dx	;@14884
	stosw	;@14886
	jmp	OMF_END_RECORD	;@14887
; WRITE_TYPEDEF_3: a COMENT E3h type for a near pointer (item kind 1Bh): index BP, no name, size 2,
; code 15h, to the type BX.
WRITE_TYPEDEF_3:	mov	al, 88h	;@1488A
	call	OMF_BEGIN_RECORD	;@1488C
	mov	al, 40h	;@1488F
	stosb	;@14891
	mov	al, 0E3h	;@14892
	stosb	;@14894
	mov	ax, bp	;@14895
	call	OMF_PUT_INDEX	;@14897
	xor	al, al	;@1489A
	stosb	;@1489C
	mov	ax, 2	;@1489D
	stosw	;@148A0
	mov	al, 15h	;@148A1
	stosb	;@148A3
	mov	ax, bx	;@148A4
; WRITE_TYPEDEF_4: the type index AX (low 12 bits) and a zero byte stored, and the type record
; ended.
WRITE_TYPEDEF_4:	and	ah, 0Fh	;@148A6
	call	OMF_PUT_INDEX	;@148A9
	xor	al, al	;@148AC
	stosb	;@148AE
	jmp	OMF_END_RECORD	;@148AF
; WRITE_TYPEDEF_5: a COMENT E3h type for a far pointer (item kind 1Ch): index BP, no name, size 4,
; code 16h, to the type BX.
WRITE_TYPEDEF_5:	mov	al, 88h	;@148B2
	call	OMF_BEGIN_RECORD	;@148B4
	mov	al, 40h	;@148B7
	stosb	;@148B9
	mov	al, 0E3h	;@148BA
	stosb	;@148BC
	mov	ax, bp	;@148BD
	call	OMF_PUT_INDEX	;@148BF
	xor	al, al	;@148C2
	stosb	;@148C4
	mov	ax, 4	;@148C5
	stosw	;@148C8
	mov	al, 16h	;@148C9
	stosb	;@148CB
	mov	ax, bx	;@148CC
	and	ah, 0Fh	;@148CE
	call	OMF_PUT_INDEX	;@148D1
	xor	al, al	;@148D4
	stosb	;@148D6
	jmp	OMF_END_RECORD	;@148D7
; WRITE_TYPEDEF_6: a COMENT E3h type for a 32-bit near pointer (NEW_OBJ_NEAR32_PTR_TYPE's item kind
; 1Dh): index BP, no name, size 4, code 18h, to the type BX.
WRITE_TYPEDEF_6:	mov	al, 88h	;@148DA
	call	OMF_BEGIN_RECORD	;@148DC
	mov	al, 40h	;@148DF
	stosb	;@148E1
	mov	al, 0E3h	;@148E2
	stosb	;@148E4
	mov	ax, bp	;@148E5
	call	OMF_PUT_INDEX	;@148E7
	xor	al, al	;@148EA
	stosb	;@148EC
	mov	ax, 4	;@148ED
	stosw	;@148F0
	mov	al, 18h	;@148F1
	stosb	;@148F3
	mov	ax, bx	;@148F4
	and	ah, 0Fh	;@148F6
	call	OMF_PUT_INDEX	;@148F9
	xor	al, al	;@148FC
	stosb	;@148FE
	jmp	OMF_END_RECORD	;@148FF
; WRITE_TYPEDEF_7: a COMENT E3h type for a 32-bit far pointer (item kind 1Eh): index BP, no name,
; size 6, code 19h, to the type BX.
WRITE_TYPEDEF_7:	mov	al, 88h	;@14902
	call	OMF_BEGIN_RECORD	;@14904
	mov	al, 40h	;@14907
	stosb	;@14909
	mov	al, 0E3h	;@1490A
	stosb	;@1490C
	mov	ax, bp	;@1490D
	call	OMF_PUT_INDEX	;@1490F
	xor	al, al	;@14912
	stosb	;@14914
	mov	ax, 6	;@14915
	stosw	;@14918
	mov	al, 19h	;@14919
	stosb	;@1491B
	mov	ax, bx	;@1491C
	and	ah, 0Fh	;@1491E
	call	OMF_PUT_INDEX	;@14921
	xor	al, al	;@14924
	stosb	;@14926
	jmp	OMF_END_RECORD	;@14927
; WRITE_TYPEDEF_8: a COMENT E3h type for an array (item kind 1Fh): index BP, no name, the count AX,
; then code 1Ah and the type BX, or for a count above 0FFFFh code 1Bh, the high word DX and BX.
WRITE_TYPEDEF_8:	push	ax	;@1492A
	mov	al, 88h	;@1492B
	call	OMF_BEGIN_RECORD	;@1492D
	mov	al, 40h	;@14930
	stosb	;@14932
	mov	al, 0E3h	;@14933
	stosb	;@14935
	mov	ax, bp	;@14936
	call	OMF_PUT_INDEX	;@14938
	xor	al, al	;@1493B
	stosb	;@1493D
	pop	ax	;@1493E
	stosw	;@1493F
	and	dx, dx	;@14940
	jne	@@1	;@14942
	mov	al, 1Ah	;@14944
	stosb	;@14946
	mov	ax, bx	;@14947
	and	ah, 0Fh	;@14949
	call	OMF_PUT_INDEX	;@1494C
	jmp	OMF_END_RECORD	;@1494F
@@1:	mov	al, 1Bh	;@14952
	stosb	;@14954
	mov	ax, dx	;@14955
	stosw	;@14957
	mov	ax, bx	;@14958
	and	ah, 0Fh	;@1495A
	call	OMF_PUT_INDEX	;@1495D
	jmp	OMF_END_RECORD	;@14960

; WRITE_RECORD_FIELD, WRITE_STRUC_MEMBER: a record's field, or a structure's member, in the
; structure-member records being built (COMENT E2h).
WRITE_RECORD_FIELD:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14963
	je	@@3	;@14968
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@1496A
	mov	si, word ptr ds:[OBJ_BUFFER_USED]	;@1496E
	xor	ch, ch	;@14972
	sub	si, cx	;@14974
	add	si, 3FCh	;@14976
	cmp	di, si	;@1497A
	ja	@@2	;@1497C
	push	ax	;@1497E
	mov	al, bl	;@1497F
	mov	word ptr ds:[PENDING_RECORD_KEY], di	;@14981
	stosb	;@14985
	pop	ax	;@14986
	call	OMF_PUT_NAME	;@14987
	mov	ax, bp	;@1498A
	and	ah, 0Fh	;@1498C
	call	OMF_PUT_INDEX	;@1498F
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14992
	ret	;@14996
@@2:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14997
	push	ax	;@1499B
	push	cx	;@1499C
	call	OMF_END_RECORD	;@1499D
	pop	cx	;@149A0
	pop	ax	;@149A1
@@3:	push	ax	;@149A2
	mov	al, 88h	;@149A3
	call	OMF_BEGIN_RECORD	;@149A5
	mov	al, 40h	;@149A8
	stosb	;@149AA
	mov	al, 0E2h	;@149AB
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@149AD
	stosb	;@149B0
	pop	ax	;@149B1
	mov	word ptr ds:[PENDING_RECORD_END], di	;@149B2
	jmp	@@1	;@149B6
WRITE_STRUC_MEMBER:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@149B8
	je	@@3	;@149BD
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@149BF
	mov	si, word ptr ds:[OBJ_BUFFER_USED]	;@149C3
	xor	ch, ch	;@149C7
	sub	si, cx	;@149C9
	add	si, 3F6h	;@149CB
	cmp	di, si	;@149CF
	ja	@@2	;@149D1
	push	ax	;@149D3
	mov	al, 40h	;@149D4
	stosb	;@149D6
	mov	ax, bx	;@149D7
	stosw	;@149D9
	mov	ax, dx	;@149DA
	stosw	;@149DC
	mov	word ptr ds:[PENDING_RECORD_KEY], di	;@149DD
	xor	al, al	;@149E1
	stosb	;@149E3
	pop	ax	;@149E4
	call	OMF_PUT_NAME	;@149E5
	mov	ax, bp	;@149E8
	and	ah, 0Fh	;@149EA
	call	OMF_PUT_INDEX	;@149ED
	mov	word ptr ds:[PENDING_RECORD_END], di	;@149F0
	ret	;@149F4
@@2:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@149F5
	push	ax	;@149F9
	push	cx	;@149FA
	call	OMF_END_RECORD	;@149FB
	pop	cx	;@149FE
	pop	ax	;@149FF
@@3:	push	ax	;@14A00
	mov	al, 88h	;@14A01
	call	OMF_BEGIN_RECORD	;@14A03
	mov	al, 40h	;@14A06
	stosb	;@14A08
	mov	al, 0E2h	;@14A09
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@14A0B
	stosb	;@14A0E
	pop	ax	;@14A0F
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14A10
	jmp	@@1	;@14A14

; END_STRUC_MEMBERS: the pending structure-member record (COMENT E2h) ended, its last member
; marked (80h on the flag byte at PENDING_RECORD_KEY); an empty one is begun first when none is
; pending (formerly WRITE_STRUCT_MEMBER).
END_STRUC_MEMBERS:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14A16
	je	@@2	;@14A1B
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14A1D
	mov	si, word ptr ds:[PENDING_RECORD_KEY]	;@14A21
	or	byte ptr es:[si], 80h	;@14A25
	jmp	OMF_END_RECORD	;@14A29
@@2:	mov	al, 88h	;@14A2C
	call	OMF_BEGIN_RECORD	;@14A2E
	mov	al, 40h	;@14A31
	stosb	;@14A33
	mov	al, 0E2h	;@14A34
	stosb	;@14A36
	mov	word ptr ds:[PENDING_RECORD_KEY], di	;@14A37
	mov	al, 40h	;@14A3B
	stosb	;@14A3D
	xor	ax, ax	;@14A3E
	stosw	;@14A40
	stosw	;@14A41
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14A42
	jmp	@@1	;@14A46

; WRITE_GRPDEF, WRITE_GROUP_MEMBER: a group's name (LNAMES) and its GRPDEF record, and each
; segment in it.
WRITE_GRPDEF:	push	ax	;@14A48
	mov	al, 96h	;@14A49
	call	OMF_BEGIN_RECORD	;@14A4B
	pop	ax	;@14A4E
	call	OMF_PUT_NAME	;@14A4F
	inc	word ptr ds:[LNAMES_INDEX_COUNT]	;@14A52
	call	OMF_END_RECORD	;@14A56
	mov	al, 9Ah	;@14A59
	call	OMF_BEGIN_RECORD	;@14A5B
	mov	ax, word ptr ds:[LNAMES_INDEX_COUNT]	;@14A5E
	call	OMF_PUT_INDEX	;@14A61
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14A64
	inc	word ptr ds:[GROUP_INDEX_COUNT]	;@14A68
	mov	ax, word ptr ds:[GROUP_INDEX_COUNT]	;@14A6C
	ret	;@14A6F
WRITE_GROUP_MEMBER:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14A70
	mov	cx, ax	;@14A74
	mov	al, 0FFh	;@14A76
	stosb	;@14A78
	mov	ax, cx	;@14A79
	call	OMF_PUT_INDEX	;@14A7B
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14A7E
	ret	;@14A82

; END_GROUP_RECORD: the GRPDEF record ended.
END_GROUP_RECORD:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14A83
	jmp	OMF_END_RECORD	;@14A87

; WRITE_LNAMES_SEGDEF: a segment's LNAMES record (its name, handle AX, CL characters, and its
; class, handle SI, DH characters; DH 0 gives class name index 1, the empty name), then its SEGDEF
; record; returns AX = the segment's index (SEGMENT_INDEX_COUNT). DL is the ACBP byte and DI:BP
; the size (DI low): 99h with a 32-bit length when BP is not 0, except a size of exactly 10000h,
; which sets the B bit in a 98h record. An absolute segment (alignment 0) gets the frame BX and
; offset 0 and never an access byte. For other segments with /op (OPTION_FLAGS 100h), ACBP bit 0
; is cleared, and BL is added as an access byte when it has 4 set (the 4 is cleared for a USE16
; segment). The overlay name index is 1. Called by OBJ_WRITE_SEGMENT (formerly
; WRITE_SEGMENT_LNAMES).
WRITE_LNAMES_SEGDEF:	mov	word ptr ds:[SEGDEF_SIZE_LOW], di	;@14A8A
	push	ax	;@14A8E
	mov	al, 96h	;@14A8F
	call	OMF_BEGIN_RECORD	;@14A91
	pop	ax	;@14A94
	call	OMF_PUT_NAME	;@14A95
	inc	word ptr ds:[LNAMES_INDEX_COUNT]	;@14A98
	mov	ax, word ptr ds:[LNAMES_INDEX_COUNT]	;@14A9C
	mov	word ptr ds:[SEGDEF_NAME_INDEX], ax	;@14A9F
	mov	ax, si	;@14AA2
	or	dh, dh	;@14AA4
	jne	@@1	;@14AA6
	mov	ax, 1	;@14AA8
	jmp	short @@2	;@14AAB
@@1:	mov	cl, dh	;@14AAD
	xor	ch, ch	;@14AAF
	call	OMF_PUT_NAME	;@14AB1
	inc	word ptr ds:[LNAMES_INDEX_COUNT]	;@14AB4
	mov	ax, word ptr ds:[LNAMES_INDEX_COUNT]	;@14AB8
@@2:	mov	word ptr ds:[SEGDEF_CLASS_INDEX], ax	;@14ABB
	call	OMF_END_RECORD	;@14ABE
	xor	dh, dh	;@14AC1
	mov	si, word ptr ds:[SEGDEF_SIZE_LOW]	;@14AC3
	or	si, si	;@14AC7
	jne	@@3	;@14AC9
	cmp	bp, 1	;@14ACB
	jne	@@3	;@14ACE
	or	dl, 2	;@14AD0
	jmp	short @@4	;@14AD3
@@3:	or	bp, bp	;@14AD5
	je	@@4	;@14AD7
	mov	dh, 1	;@14AD9
@@4:	mov	al, 98h	;@14ADB
	or	al, dh	;@14ADD
	call	OMF_BEGIN_RECORD	;@14ADF
	mov	al, dl	;@14AE2
	test	al, 0E0h	;@14AE4
	jne	@@5	;@14AE6
	stosb	;@14AE8
	mov	ax, bx	;@14AE9
	stosw	;@14AEB
	xor	al, al	;@14AEC
	stosb	;@14AEE
	xor	bl, bl	;@14AEF
	jmp	short @@7	;@14AF1
@@5:	test	word ptr ds:[OPTION_FLAGS], 100h	;@14AF3
	je	@@6	;@14AF9
	and	al, 0FEh	;@14AFB
@@6:	stosb	;@14AFD
@@7:	mov	ax, si	;@14AFE
	stosw	;@14B00
	or	dh, dh	;@14B01
	je	@@8	;@14B03
	mov	ax, bp	;@14B05
	stosw	;@14B07
@@8:	mov	ax, word ptr ds:[SEGDEF_NAME_INDEX]	;@14B08
	call	OMF_PUT_INDEX	;@14B0B
	mov	ax, word ptr ds:[SEGDEF_CLASS_INDEX]	;@14B0E
	call	OMF_PUT_INDEX	;@14B11
	mov	ax, 1	;@14B14
	call	OMF_PUT_INDEX	;@14B17
	test	word ptr ds:[OPTION_FLAGS], 100h	;@14B1A
	je	@@10	;@14B20
	test	bl, 4	;@14B22
	je	@@10	;@14B25
	mov	al, bl	;@14B27
	test	dl, 1	;@14B29
	jne	@@9	;@14B2C
	and	al, 0FBh	;@14B2E
@@9:	stosb	;@14B30
@@10:	call	OMF_END_RECORD	;@14B31
	inc	word ptr ds:[SEGMENT_INDEX_COUNT]	;@14B34
	mov	ax, word ptr ds:[SEGMENT_INDEX_COUNT]	;@14B38
	ret	;@14B3B

; END_EXTDEF, CLEAR_BEFORE_COMDEF: no record pending (PENDING_RECORD_TYPE cleared; nothing is
; written). END_EXTDEF lets the next WRITE_EXTDEF begin a new EXTDEF record. CLEAR_BEFORE_COMDEF,
; sitting before WRITE_COMDEF, is called once while the object file is written, after the
; externals' EXTDEF record is flushed and before the COMDEF records (OBJ_WRITE_SEGMENT_2,
; OBJ_WRITE_COMM), so that WRITE_COMDEF begins a new record (formerly END_SEGDEF).
END_EXTDEF:	mov	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14B3C
	ret	;@14B41

; WRITE_EXTDEF: an external (its name, handle AX, CL characters, and type index 0) added to the
; pending EXTDEF record (8Ch), a new one begun when none is pending or it is full; the record is
; left open. Returns AX = the external's index (EXTERNAL_INDEX_COUNT).
WRITE_EXTDEF:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14B42
	je	@@3	;@14B47
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14B49
	xor	ch, ch	;@14B4D
	mov	si, word ptr ds:[OBJ_BUFFER_USED]	;@14B4F
	sub	si, cx	;@14B53
	add	si, 3FEh	;@14B55
	cmp	di, si	;@14B59
	ja	@@2	;@14B5B
	call	OMF_PUT_NAME	;@14B5D
	xor	al, al	;@14B60
	stosb	;@14B62
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14B63
	inc	word ptr ds:[EXTERNAL_INDEX_COUNT]	;@14B67
	mov	ax, word ptr ds:[EXTERNAL_INDEX_COUNT]	;@14B6B
	ret	;@14B6E
@@2:	push	ax	;@14B6F
	push	cx	;@14B70
	call	OMF_END_RECORD	;@14B71
	pop	cx	;@14B74
	pop	ax	;@14B75
@@3:	push	ax	;@14B76
	mov	al, 8Ch	;@14B77
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@14B79
	call	OMF_BEGIN_RECORD	;@14B7C
	pop	ax	;@14B7F
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14B80
	jmp	@@1	;@14B84
CLEAR_BEFORE_COMDEF:	mov	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14B86
	ret	;@14B8B

; WRITE_COMDEF: a communal's entry added to the pending COMDEF record (B0h; a new one begun when
; none is pending or it is full): the name (handle AX, CL characters), type index 0, a data type
; by CH and the lengths; returns AX = its index (EXTERNAL_INDEX_COUNT, shared with EXTDEF). SI is
; the size's low word and DI its high word, and DX:BX the count (DX high). CH 0 (near, 62h): one
; length, the size times the count (FAR_MUL_32_RESULT_2); CH 1 (far, 61h): the count, then the
; element size; any other CH (2 from OBJ_WRITE_SEGMENT_2): the data type BL and the size as the
; length. A length is one byte up to 80h, else 81h and a word, or 88h and a doubleword. Called by
; OBJ_WRITE_COMM and OBJ_WRITE_SEGMENT_2 (formerly WRITE_SEGDEF).
WRITE_COMDEF:	mov	byte ptr ds:[COMDEF_DATA_TYPE], ch	;@14B8C
	mov	word ptr ds:[COMDEF_LENGTH], si	;@14B90
	mov	word ptr ds:[COMDEF_LENGTH+2], di	;@14B94
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14B98
	je	@@5	;@14B9D
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14B9F
	xor	ch, ch	;@14BA3
	mov	si, word ptr ds:[OBJ_BUFFER_USED]	;@14BA5
	sub	si, cx	;@14BA9
	add	si, 3F3h	;@14BAB
	cmp	di, si	;@14BAF
	ja	@@4	;@14BB1
	call	OMF_PUT_NAME	;@14BB3
	xor	al, al	;@14BB6
	stosb	;@14BB8
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 0	;@14BB9
	mov	al, 62h	;@14BBE
	je	@@2	;@14BC0
	dec	al	;@14BC2
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 1	;@14BC4
	je	@@2	;@14BC9
	mov	al, bl	;@14BCB
@@2:	stosb	;@14BCD
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 0	;@14BCE
	je	@@6	;@14BD3
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 1	;@14BD5
	je	@@3	;@14BDA
	mov	ax, word ptr ds:[COMDEF_LENGTH]	;@14BDC
	mov	dx, word ptr ds:[COMDEF_LENGTH+2]	;@14BDF
	jmp	short @@7	;@14BE3
@@3:	mov	ax, bx	;@14BE5
	call	@@9	;@14BE7
	mov	ax, word ptr ds:[COMDEF_LENGTH]	;@14BEA
	mov	dx, word ptr ds:[COMDEF_LENGTH+2]	;@14BED
	call	@@9	;@14BF1
	jmp	short @@8	;@14BF4
@@4:	push	ax	;@14BF6
	push	cx	;@14BF7
	call	OMF_END_RECORD	;@14BF8
	pop	cx	;@14BFB
	pop	ax	;@14BFC
@@5:	push	ax	;@14BFD
	mov	al, 0B0h	;@14BFE
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@14C00
	call	OMF_BEGIN_RECORD	;@14C03
	pop	ax	;@14C06
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14C07
	jmp	@@1	;@14C0B
@@6:	push	di	;@14C0D
	mov	si, word ptr ds:[COMDEF_LENGTH]	;@14C0E
	mov	di, word ptr ds:[COMDEF_LENGTH+2]	;@14C12
	mov	cx, dx	;@14C16
	call	far ptr FAR_MUL_32_RESULT_2	;@14C18
	pop	di	;@14C1D
	mov	dx, cx	;@14C1E
	mov	ax, bx	;@14C20
@@7:	call	@@9	;@14C22
@@8:	mov	word ptr ds:[PENDING_RECORD_END], di	;@14C25
	inc	word ptr ds:[EXTERNAL_INDEX_COUNT]	;@14C29
	mov	ax, word ptr ds:[EXTERNAL_INDEX_COUNT]	;@14C2D
	ret	;@14C30
@@9:	and	dx, dx	;@14C31
	jne	@@11	;@14C33
	cmp	ax, 80h	;@14C35
	ja	@@10	;@14C38
	stosb	;@14C3A
	ret	;@14C3B
@@10:	mov	dx, ax	;@14C3C
	mov	al, 81h	;@14C3E
	stosb	;@14C40
	mov	ax, dx	;@14C41
	stosw	;@14C43
	ret	;@14C44
@@11:	push	ax	;@14C45
	mov	al, 88h	;@14C46
	stosb	;@14C48
	pop	ax	;@14C49
	stosw	;@14C4A
	mov	ax, dx	;@14C4B
	stosw	;@14C4D
	ret	;@14C4E

; WRITE_EXPDEF: a COMENT of class A0h, subtype 2 (EXPDEF): an export, for PUBLICDLL.
WRITE_EXPDEF:	push	ax	;@14C4F
	mov	al, 88h	;@14C50
	call	OMF_BEGIN_RECORD	;@14C52
	mov	al, 40h	;@14C55
	stosb	;@14C57
	mov	al, 0A0h	;@14C58
	stosb	;@14C5A
	mov	ax, 2	;@14C5B
	stosw	;@14C5E
	pop	ax	;@14C5F
	call	OMF_PUT_NAME	;@14C60
	xor	al, al	;@14C63
	stosb	;@14C65
	jmp	OMF_END_RECORD	;@14C66

; WRITE_PUBDEF: a public's PUBDEF record (90h, 91h when DX is not 0), one public per record: the
; group index DI, the segment index SI (with a frame word 0 when SI is 0), the name (handle AX, CL
; characters), the offset BX (and DX when not 0) and type index 0.
WRITE_PUBDEF:	push	ax	;@14C69
	push	di	;@14C6A
	mov	al, 90h	;@14C6B

; WRITE_PUBDEF_RECORD: a PUBDEF-shaped record of type AL (+1 for 32-bit offsets).
WRITE_PUBDEF_RECORD:	or	dx, dx	;@14C6D
	je	@@1	;@14C6F
	or	al, 1	;@14C71
@@1:	call	OMF_BEGIN_RECORD	;@14C73
	pop	ax	;@14C76
	call	OMF_PUT_INDEX	;@14C77
	mov	ax, si	;@14C7A
	call	OMF_PUT_INDEX	;@14C7C
	or	ax, ax	;@14C7F
	jne	@@2	;@14C81
	stosw	;@14C83
@@2:	pop	ax	;@14C84
	call	OMF_PUT_NAME	;@14C85
	mov	ax, bx	;@14C88
	stosw	;@14C8A
	or	dx, dx	;@14C8B
	je	@@3	;@14C8D
	mov	ax, dx	;@14C8F
	stosw	;@14C91
@@3:	xor	al, al	;@14C92
	stosb	;@14C94
	jmp	OMF_END_RECORD	;@14C95

; WRITE_LPUBDEF: WRITE_PUBDEF's body as record B6h.
WRITE_LPUBDEF:	push	ax	;@14C98
	push	di	;@14C99
	mov	al, 0B6h	;@14C9A
	jmp	WRITE_PUBDEF_RECORD	;@14C9C

; WRITE_LIDATA_BEGIN: an LIDATA record begun (A2h, or A3h when CL is 1, kept in OMF_RECORD_32BIT
; for its repeat counts): segment index DX, offset BX, AX the high word (written only in an A3h
; record).
WRITE_LIDATA_BEGIN:	mov	byte ptr ds:[OMF_RECORD_32BIT], cl	;@14C9E
	mov	si, ax	;@14CA2
	push	es	;@14CA4
	mov	word ptr ds:[DATA_RECORD_SEGMENT], dx	;@14CA5
	mov	al, 0A2h	;@14CA9
	or	al, cl	;@14CAB
	call	OMF_BEGIN_RECORD	;@14CAD
	mov	ax, dx	;@14CB0

; LIDATA_HEADER: an LIDATA record's segment index and offset (32-bit with CL).
LIDATA_HEADER:	call	OMF_PUT_INDEX	;@14CB2
	mov	ax, bx	;@14CB5
	stosw	;@14CB7
	and	cl, cl	;@14CB8
	je	@@1	;@14CBA
	mov	ax, si	;@14CBC
	stosw	;@14CBE
@@1:	mov	word ptr ds:[DATA_RECORD_START], di	;@14CBF
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14CC3
	pop	es	;@14CC7
	ret	;@14CC8

; WRITE_LIDATA_REPEAT: see the comment at WRITE_LIDATA_BYTES, below.
WRITE_LIDATA_REPEAT:	mov	bx, es	;@14CC9
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14CCB
	stosw	;@14CCF
	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0	;@14CD0
	je	@@1	;@14CD5
	mov	ax, dx	;@14CD7
	stosw	;@14CD9
@@1:	mov	ax, cx	;@14CDA
	stosw	;@14CDC
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14CDD
	mov	es, bx	;@14CE1
	ret	;@14CE3

; WRITE_LIDATA_BYTES, WRITE_LIDATA_ZEROS, END_LIDATA_RECORD: an LIDATA record's parts: a block
; repeated once (count 1, no nested blocks) of CL data bytes copied from ES:SI, or of CL zeros;
; and the record's end.
WRITE_LIDATA_BYTES:	mov	dx, ds	;@14CE4
	mov	bx, es	;@14CE6
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14CE8
	mov	ds, bx	;@14CEC
	mov	ax, 1	;@14CEE
	stosw	;@14CF1
	xor	ax, ax	;@14CF2
	cmp	byte ptr ss:[OMF_RECORD_32BIT], 0	;@14CF4
	je	@@1	;@14CFA
	stosw	;@14CFC
@@1:	stosw	;@14CFD
	mov	al, cl	;@14CFE
	stosb	;@14D00
	rep movsb	;@14D01
	mov	ds, dx	;@14D03
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14D05
	mov	es, bx	;@14D09
	ret	;@14D0B
WRITE_LIDATA_ZEROS:	mov	bx, es	;@14D0C
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14D0E
	mov	ax, 1	;@14D12
	stosw	;@14D15
	xor	ax, ax	;@14D16
	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0	;@14D18
	je	@@1	;@14D1D
	stosw	;@14D1F
@@1:	stosw	;@14D20
	mov	al, cl	;@14D21
	stosb	;@14D23
	xor	al, al	;@14D24
	rep stosb	;@14D26
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14D28
	mov	es, bx	;@14D2C
	ret	;@14D2E
END_LIDATA_RECORD:	push	es	;@14D2F
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14D30
	call	OMF_END_RECORD	;@14D34
	pop	es	;@14D37
	ret	;@14D38

; WRITE_LEDATA_BEGIN, LEDATA_PUT_BYTES, WRITE_LEDATA_END: an LEDATA record (A0h, A1h for a 32-bit
; offset): the segment index and offset, the CX data bytes, its end.
WRITE_LEDATA_BEGIN:	mov	word ptr ds:[DATA_RECORD_SEGMENT], dx	;@14D39
	mov	si, ax	;@14D3D
	xor	cl, cl	;@14D3F
	and	si, si	;@14D41
	je	@@1	;@14D43
	or	cl, 1	;@14D45
@@1:	mov	al, 0A0h	;@14D48
	or	al, cl	;@14D4A
	call	OMF_BEGIN_RECORD	;@14D4C
	mov	ax, word ptr ds:[DATA_RECORD_SEGMENT]	;@14D4F
	call	OMF_PUT_INDEX	;@14D52
	mov	ax, bx	;@14D55
	stosw	;@14D57
	and	cl, cl	;@14D58
	je	@@2	;@14D5A
	mov	ax, si	;@14D5C
	stosw	;@14D5E
@@2:	mov	word ptr ds:[DATA_RECORD_START], di	;@14D5F
	ret	;@14D63
LEDATA_PUT_BYTES:	add	di, word ptr ss:[DATA_RECORD_START]	;@14D64
	rep movsb	;@14D69
	ret	;@14D6B
WRITE_LEDATA_END:	add	di, word ptr ds:[DATA_RECORD_START]	;@14D6C
	jmp	OMF_END_RECORD	;@14D70

; LIDATA_HEADER_SIZES: BX, AX = a repeat block's header sizes (5 and 4, or 7 and 6 with 32-bit
; counts).
LIDATA_HEADER_SIZES:	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0	;@14D73
	jne	@@1	;@14D78
	mov	bx, 5	;@14D7A
	mov	ax, 4	;@14D7D
	ret	;@14D80
@@1:	mov	bx, 7	;@14D81
	mov	ax, 6	;@14D84
	ret	;@14D87

; WRITE_FIXUP: one fixup subrecord added to the pending FIXUPP record (9Ch, 9Dh when DL bit 0 is
; set; a new record is begun when none is pending or the pending one is of the other kind). BX is
; the data record offset, and DL's other bits are ORed with BH and 80h into the LOCAT high byte;
; CL and CH are the frame and target methods, SI and DI the frame and target indexes. When CL = CH
; and SI = DI the frame is method 5 (FIXDAT 54h or CH, no frame index); otherwise FIXDAT is CL shl
; 4 or CH or 4, followed by SI; then the target index DI, with no displacement. When the record is
; then past OBJ_BUFFER_USED + 3F6h it is ended and PENDING_RECORD_TYPE cleared.
WRITE_FIXUP:	push	di	;@14D88
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14D89
	je	@@11	;@14D8E
	mov	al, dl	;@14D90
	xor	al, byte ptr ds:[PENDING_RECORD_TYPE]	;@14D92
	and	al, 1	;@14D96
	jne	@@10	;@14D98
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14D9A
@@1:	and	dl, 0FEh	;@14D9E
	or	bh, 80h	;@14DA1
	or	bh, dl	;@14DA4
	mov	ax, bx	;@14DA6
	xchg	al, ah	;@14DA8
	stosw	;@14DAA
	pop	bx	;@14DAB
	cmp	cl, ch	;@14DAC
	jne	@@2	;@14DAE
	cmp	si, bx	;@14DB0
	je	@@5	;@14DB2
@@2:	mov	al, cl	;@14DB4
	mov	cl, 4	;@14DB6
	shl	al, cl	;@14DB8
	or	al, ch	;@14DBA
	or	al, 4	;@14DBC
	stosb	;@14DBE
	mov	ax, si	;@14DBF
	cmp	ax, 7Fh	;@14DC1
	ja	@@3	;@14DC4
	stosb	;@14DC6
	jmp	short @@4	;@14DC7
@@3:	or	ah, 80h	;@14DC9
	xchg	ah, al	;@14DCC
	stosw	;@14DCE
@@4:	jmp	short @@6	;@14DCF
@@5:	mov	al, ch	;@14DD1
	or	al, 54h	;@14DD3
	stosb	;@14DD5
@@6:	mov	ax, bx	;@14DD6
	cmp	ax, 7Fh	;@14DD8
	ja	@@7	;@14DDB
	stosb	;@14DDD
	jmp	short @@8	;@14DDE
@@7:	or	ah, 80h	;@14DE0
	xchg	ah, al	;@14DE3
	stosw	;@14DE5
@@8:	mov	word ptr ds:[PENDING_RECORD_END], di	;@14DE6
	mov	ax, word ptr ds:[OBJ_BUFFER_USED]	;@14DEA
	add	ax, 3F6h	;@14DED
	cmp	di, ax	;@14DF0
	ja	@@9	;@14DF2
	ret	;@14DF4
@@9:	call	FLUSH_PENDING_RECORD	;@14DF5
	jmp	CLEAR_PENDING_RECORD	;@14DF8
@@10:	push	cx	;@14DFB
	push	si	;@14DFC
	push	bx	;@14DFD
	push	dx	;@14DFE
	call	FLUSH_PENDING_RECORD	;@14DFF
	pop	dx	;@14E02
	pop	bx	;@14E03
	pop	si	;@14E04
	pop	cx	;@14E05
@@11:	mov	al, 9Ch	;@14E06
	mov	ah, dl	;@14E08
	and	ah, 1	;@14E0A
	or	al, ah	;@14E0D
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@14E0F
	call	OMF_BEGIN_RECORD	;@14E12
	jmp	@@1	;@14E15

; WRITE_TRANSLATOR: a COMENT record (class 0) of the zero-ended text at SI.
WRITE_TRANSLATOR:	mov	al, 88h	;@14E17
	call	OMF_BEGIN_RECORD	;@14E19
	xor	ax, ax	;@14E1C
	stosw	;@14E1E
@@1:	lodsb	;@14E1F
	or	al, al	;@14E20
	je	@@2	;@14E22
	stosb	;@14E24
	jmp	@@1	;@14E25
@@2:	jmp	short OMF_END_RECORD	;@14E27

; WRITE_MODEND: the MODEND record (8Ah, 8Bh with a 32-bit offset): AL the module type (0, or
; a main module with its start address: frame and target methods CL, CH, indexes SI, DI, offset
; DX:BX).
WRITE_MODEND:	push	di	;@14E29
	push	ax	;@14E2A
	mov	byte ptr ds:[OMF_RECORD_32BIT], 0	;@14E2B
	or	al, al	;@14E30
	je	@@1	;@14E32
	or	dx, dx	;@14E34
	je	@@1	;@14E36
	mov	byte ptr ds:[OMF_RECORD_32BIT], 1	;@14E38
@@1:	mov	al, 8Ah	;@14E3D
	or	al, byte ptr ds:[OMF_RECORD_32BIT]	;@14E3F
	call	OMF_BEGIN_RECORD	;@14E43
	pop	ax	;@14E46
	or	al, al	;@14E47
	stosb	;@14E49
	je	@@2	;@14E4A
	mov	al, cl	;@14E4C
	mov	cl, 4	;@14E4E
	shl	al, cl	;@14E50
	or	al, ch	;@14E52
	stosb	;@14E54
	mov	ax, si	;@14E55
	call	OMF_PUT_INDEX	;@14E57
	pop	ax	;@14E5A
	call	OMF_PUT_INDEX	;@14E5B
	mov	ax, bx	;@14E5E
	stosw	;@14E60
	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0	;@14E61
	je	@@3	;@14E66
	mov	ax, dx	;@14E68
	stosw	;@14E6A
	jmp	short @@3	;@14E6B
@@2:	pop	ax	;@14E6D
@@3:	jmp	short OMF_END_RECORD	;@14E6E

; FATAL_OBJ_WRITE: the object file could not be written (fatal 6).
FATAL_OBJ_WRITE:	mov	byte ptr ds:[FATAL_ERROR_CODE], 6	;@14E70
	stc	;@14E75
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@14E76
	retf	;@14E7A

; OMF_END_RECORD: finish the record in the buffer ES that starts at OBJ_BUFFER_USED and ends at
; DI: its length, then its checksum; then OBJ_BUFFER_USED = the new end, or, when that is past
; OBJ_BUFFER_SIZE - 404h, the buffer is written to the object file (FLUSH_OBJ_BUFFER).
; PENDING_RECORD_TYPE is not changed.
OMF_END_RECORD:	push	bx	;@14E7B
	push	si	;@14E7C
	mov	bx, word ptr ds:[OBJ_BUFFER_USED]	;@14E7D
	mov	ax, di	;@14E81
	sub	ax, 2	;@14E83
	sub	ax, bx	;@14E86
	mov	word ptr es:[bx+1], ax	;@14E88
	mov	cx, di	;@14E8C
	mov	si, word ptr ds:[OBJ_BUFFER_USED]	;@14E8E
	sub	cx, si	;@14E92
	mov	bx, ds	;@14E94
	mov	ax, es	;@14E96
	mov	ds, ax	;@14E98
	xor	ax, ax	;@14E9A
@@1:	lodsb	;@14E9C
	add	ah, al	;@14E9D
	loop	@@1	;@14E9F
	mov	ds, bx	;@14EA1
	mov	al, ah	;@14EA3
	neg	al	;@14EA5
	stosb	;@14EA7
	pop	si	;@14EA8
	pop	bx	;@14EA9
	mov	ax, word ptr ds:[OBJ_BUFFER_SIZE]	;@14EAA
	sub	ax, 404h	;@14EAD
	cmp	di, ax	;@14EB0
	ja	FLUSH_OBJ_BUFFER	;@14EB2
	mov	word ptr ds:[OBJ_BUFFER_USED], di	;@14EB4
	ret	;@14EB8

; FLUSH_OBJ_BUFFER: the record buffer (DI bytes at ES) written to the object file.
FLUSH_OBJ_BUFFER:	push	bx	;@14EB9
	push	si	;@14EBA
	push	dx	;@14EBB
	mov	cx, di	;@14EBC
	mov	ax, es	;@14EBE
	xor	dx, dx	;@14EC0
	mov	bx, word ptr ds:[OBJ_FILE_HANDLE]	;@14EC2
	push	cs	;@14EC6
	call	DOS_WRITE	;@14EC7
	pop	dx	;@14ECA
	pop	si	;@14ECB
	pop	bx	;@14ECC
	jae	@@1	;@14ECD
	jmp	FATAL_OBJ_WRITE	;@14ECF
@@1:	mov	word ptr ds:[OBJ_BUFFER_USED], 0	;@14ED1
	ret	;@14ED7

; OMF_PUT_INDEX: an OMF index AX at ES:DI: one byte below 80h, else two with 80h set.
OMF_PUT_INDEX:	cmp	ax, 7Fh	;@14ED8
	ja	@@1	;@14EDB
	stosb	;@14EDD
	ret	;@14EDE
@@1:	or	ah, 80h	;@14EDF
	xchg	ah, al	;@14EE2
	stosw	;@14EE4
	ret	;@14EE5

; OMF_PUT_NAME: a name (its handle AX, CL characters, 63 at most) as a counted name into the
; record at ES:DI.
OMF_PUT_NAME:	push	si	;@14EE6
	push	ds	;@14EE7
	push	es	;@14EE8
	xchg	si, di	;@14EE9
	cmp	cl, 3Fh	;@14EEB
	jb	@@1	;@14EEE
	mov	cl, 3Fh	;@14EF0
@@1:	push	cs	;@14EF2
	call	SMALL_HANDLE_ADDRESS	;@14EF3
	push	es	;@14EF6
	pop	ds	;@14EF7
	pop	es	;@14EF8
	xchg	di, si	;@14EF9
	xor	ch, ch	;@14EFB
	mov	al, cl	;@14EFD
	stosb	;@14EFF
	rep movsb	;@14F00
	pop	ds	;@14F02
	pop	si	;@14F03
	ret	;@14F04

; OMF_BEGIN_RECORD: start an object record of type AL in the record buffer ([5044h]:[OBJ_BUFFER_USED]),
; leaving room for its length.
OMF_BEGIN_RECORD:	mov	es, word ptr ds:[PENDING_RECORD_END+2]	;@14F05
	mov	di, word ptr ds:[OBJ_BUFFER_USED]	;@14F09
	stosb	;@14F0D
	add	di, 2	;@14F0E
	ret	;@14F11
SEG2	ends

SEG3	segment para public 'CODE'
	assume	cs:SEG3

; EXPAND_MESSAGE: copy a message to ES:DI, putting in its shared parts (01h and a string's
; address, 02h and a fragment's number).
EXPAND_MESSAGE:	lodsb	;@14F20
	cmp	al, 2	;@14F21
	jbe	@@1	;@14F23
	stosb	;@14F25
	jmp	EXPAND_MESSAGE	;@14F26
@@1:	cmp	al, 1	;@14F28
	je	@@2	;@14F2A
	cmp	al, 2	;@14F2C
	je	@@3	;@14F2E
	retf	;@14F30
@@2:	lodsw	;@14F31
	push	si	;@14F32
	push	ds	;@14F33
	mov	si, ax	;@14F34
	push	ss	;@14F36
	pop	ds	;@14F37
	push	cs	;@14F38
	call	EXPAND_MESSAGE	;@14F39
	pop	ds	;@14F3C
	pop	si	;@14F3D
	jmp	EXPAND_MESSAGE	;@14F3E
@@3:	lodsb	;@14F40
	xor	ah, ah	;@14F41
	push	si	;@14F43
	push	ds	;@14F44
	push	ss	;@14F45
	pop	ds	;@14F46
	xor	si, si	;@14F47
	cmp	al, 0Fh	;@14F49
	jae	@@4	;@14F4B
	mov	si, ax	;@14F4D
	shl	si, 1	;@14F4F
	mov	si, word ptr [si+MESSAGE_FRAGMENTS]	;@14F51
	push	cs	;@14F55
	call	EXPAND_MESSAGE	;@14F56
@@4:	pop	ds	;@14F59
	pop	si	;@14F5A
	jmp	EXPAND_MESSAGE	;@14F5B
SEG3	ends

SEG4	segment para public 'CODE'
	assume	cs:SEG4

; PRINT_TOTALS: reached by a jump from start once the command line is parsed: every file assembled
; (ASSEMBLE_FILE_SETS); then, when more than one file was assembled and the banner was printed
; (CONSOLE_FLAGS bit 0), the totals: "Files assembled", "Fatal errors", "Errors", "Warnings"; then
; the exit (EXIT_PROGRAM).
PRINT_TOTALS:	call	ASSEMBLE_FILE_SETS	;@14F60
	cmp	word ptr ds:[FILES_ASSEMBLED], 1	;@14F63
	jbe	EXIT_PROGRAM	;@14F68
	test	word ptr ds:[CONSOLE_FLAGS], 1	;@14F6A
	je	EXIT_PROGRAM	;@14F70
	push	ds	;@14F72
	pop	es	;@14F73
	mov	di, TOKEN_TABLE	;@14F74
	mov	dx, FILES_ASSEMBLED_TEXT	;@14F77
	mov	cx, word ptr ds:[FILES_ASSEMBLED]	;@14F7A
	call	@@1	;@14F7E
	mov	dx, FATAL_ERRORS_TEXT	;@14F81
	mov	cx, word ptr ds:[TOTAL_FATAL_ERRORS]	;@14F84
	call	@@1	;@14F88
	mov	dx, ERRORS_TEXT	;@14F8B
	mov	cx, word ptr ds:[TOTAL_ERRORS]	;@14F8E
	call	@@1	;@14F92
	mov	dx, WARNINGS_TEXT	;@14F95
	mov	cx, word ptr ds:[TOTAL_WARNINGS]	;@14F98
	call	@@1	;@14F9C
	mov	dx, CRLF_TEXT	;@14F9F
	call	PRINT	;@14FA2
	jmp	short EXIT_PROGRAM	;@14FA5
@@1:	push	cx	;@14FA7
	call	PRINT	;@14FA8
	mov	di, TOKEN_TABLE	;@14FAB
	pop	cx	;@14FAE
	call	PUT_DECIMAL_TEXT	;@14FAF
	mov	dx, TOKEN_TABLE	;@14FB2
	call	PRINT	;@14FB5
	ret	;@14FB8
; FATAL_OUT_OF_MEMORY: "**Fatal** Out of memory" (for the command line's option blocks), then exit code
; 2.
FATAL_OUT_OF_MEMORY:	mov	dx, MSG_FATAL_OUT_OF_MEMORY	;@14FB9
; PRINT_AND_FAIL: print the message DX, then exit code 2.
PRINT_AND_FAIL:	call	PRINT	;@14FBC
; EXIT_FAILURE: exit code 2 ([EXIT_CODE]), then the exit.
EXIT_FAILURE:	mov	byte ptr ds:[EXIT_CODE], 2	;@14FBF
; EXIT_PROGRAM: the exit to DOS with the code [EXIT_CODE] (DOS_EXIT).
EXIT_PROGRAM:	mov	al, byte ptr ds:[EXIT_CODE]	;@14FC4
	jmp	far ptr DOS_EXIT	;@14FC7

; ASSEMBLE_FILE_SETS: assemble each file of the command line's option sets in turn (from
; [FIRST_OPTION_SET]; a set starts with the word 1, its file entries of four zero-ended names each
; start at [set+0Eh] and end with a byte FFh). For each file: the file's error and warning counts
; cleared, the heap set up afresh (FAR_HEAP_INIT), the source, object, listing and xref names
; copied out, the module name (the source's base name, 8 characters, no extension) made at 383Fh,
; the set's flags, passes and symbol length taken, FAR_ASSEMBLE_INIT, the banner unless /t, the
; set's option texts applied (kind 1, the /d, /j, /p and /w lines, through FAR_ASSEMBLE_LINE;
; others, /i paths, through FAR_ADD_INCLUDE_PATH), FAR_ASSEMBLE, the errors and the file's summary
; printed, the totals added to, FAR_ASSEMBLE_DONE, the heap's blocks given back
; (FREE_HEAP_SEGMENTS), and the object file deleted after an error (DELETE_OBJECT_FILE). A fatal
; error before the assembly (heap, ASSEMBLE_INIT or an option text) returns carry set and ends the
; loop (formerly PRINT_FILE_NAMES).
ASSEMBLE_FILE_SETS:	les	di, dword ptr ds:[FIRST_OPTION_SET]	;@14FCC
@@1:	cmp	word ptr es:[di], 1	;@14FD0
	jne	@@3	;@14FD4
	mov	si, word ptr es:[di+0Eh]	;@14FD6
@@2:	call	@@4	;@14FDA
	jb	@@3	;@14FDD
	cmp	byte ptr es:[si], 0FFh	;@14FDF
	jne	@@2	;@14FE3
	inc	si	;@14FE5
	mov	di, si	;@14FE6
	jmp	@@1	;@14FE8
@@3:	ret	;@14FEA
@@4:	cmp	byte ptr es:[si], 0FFh	;@14FEB
	jne	@@5	;@14FEF
	ret	;@14FF1
@@5:	push	di	;@14FF2
	push	es	;@14FF3
	push	di	;@14FF4
	push	es	;@14FF5
	push	si	;@14FF6
	mov	word ptr ds:[FILE_ERROR_COUNT], 0	;@14FF7
	mov	word ptr ds:[FILE_WARNING_COUNT], 0	;@14FFD
	mov	word ptr ds:[SOURCE_NAME_PTR], 36FFh	;@15003
	mov	byte ptr ds:[DELETE_OBJECT_FILE], 0	;@15009
	and	word ptr ds:[CONSOLE_FLAGS], -3	;@1500E
	call	far ptr FAR_HEAP_INIT	;@15013
	jae	@@6	;@15018
	pop	si	;@1501A
	pop	es	;@1501B
	pop	di	;@1501C
	push	si	;@1501D
	call	FATAL_EXIT_MESSAGE	;@1501E
	mov	al, 2	;@15021
	call	NOTE_EXIT_CODE	;@15023
	stc	;@15026
	jmp	@@22	;@15027
@@6:	pop	si	;@1502A
	pop	ds	;@1502B
	push	ss	;@1502C
	pop	es	;@1502D
	mov	di, SOURCE_FILE_NAME	;@1502E
	call	COPY_STRING_Z	;@15031
	mov	di, OBJECT_FILE_NAME	;@15034
	call	COPY_STRING_Z	;@15037
	mov	di, LIST_FILE_NAME	;@1503A
	call	COPY_STRING_Z	;@1503D
	mov	di, XREF_FILE_NAME	;@15040
	call	COPY_STRING_Z	;@15043
	push	ds	;@15046
	push	si	;@15047
	push	ss	;@15048
	pop	ds	;@15049
	mov	si, SOURCE_FILE_NAME	;@1504A
	call	FILE_NAME_PART	;@1504D
	mov	cx, 4	;@15050
	mov	di, 383Fh	;@15053
	rep movsw	;@15056
	xor	al, al	;@15058
	stosb	;@1505A
	mov	si, 383Fh	;@1505B
	call	FIND_EXTENSION	;@1505E
	mov	byte ptr [si], 0	;@15061
	pop	si	;@15064
	pop	es	;@15065
	pop	di	;@15066
	push	si	;@15067
	mov	bx, word ptr es:[di+0Ah]	;@15068
	mov	ax, word ptr es:[di+2]	;@1506C
	mov	word ptr ds:[OPTION_FLAGS], ax	;@15070
	mov	ax, word ptr es:[di+4]	;@15073
	mov	word ptr ds:[PASSES_LEFT], ax	;@15077
	mov	word ptr ds:[MAX_PASSES], ax	;@1507A
	mov	ax, word ptr es:[di+6]	;@1507D
	mov	word ptr ds:[SIGNIFICANT_LENGTH], ax	;@15081
	mov	word ptr ds:[MAX_RECORDED_ERRORS], 64h	;@15084
	mov	word ptr ds:[MAX_RECORDED_MESSAGES], 0FFFFh	;@1508A
	push	ss	;@15090
	pop	es	;@15091
	mov	di, BANNER_TEXT	;@15092
	xor	dh, dh	;@15095
	dec	word ptr ds:[SOURCE_FILE_COUNT]	;@15097
	jne	@@7	;@1509B
	or	dh, 2	;@1509D
@@7:	cmp	word ptr ds:[LISTING_FILE_COUNT], 0	;@150A0
	jne	@@8	;@150A5
	or	dh, 1	;@150A7
@@8:	cmp	byte ptr ds:[LIST_FILE_NAME], 0	;@150AA
	je	@@9	;@150AF
	dec	word ptr ds:[LISTING_FILE_COUNT]	;@150B1
@@9:	push	es	;@150B5
	mov	ax, 5920h	;@150B6
	mov	word ptr ds:[EXPR_STACK_LIMIT], ax	;@150B9
	mov	ax, 205h	;@150BC
	call	far ptr FAR_ASSEMBLE_INIT	;@150BF
	pop	es	;@150C4
	mov	byte ptr ds:[ASSEMBLY_ACTIVE], 1	;@150C5
	jae	@@10	;@150CA
	call	FATAL_EXIT_MESSAGE	;@150CC
	mov	al, 2	;@150CF
	call	NOTE_EXIT_CODE	;@150D1
	stc	;@150D4
	jmp	@@20	;@150D5
@@10:	test	word ptr ds:[OPTION_FLAGS], 400h	;@150D8
	jne	@@11	;@150DE
	call	PRINT_BANNER	;@150E0
@@11:	pop	si	;@150E3
	pop	es	;@150E4
	pop	di	;@150E5
	push	di	;@150E6
	push	es	;@150E7
	push	si	;@150E8
	lea	si, [di+10h]	;@150E9
	push	es	;@150EC
	pop	ds	;@150ED
@@12:	cmp	si, word ptr es:[di+0Eh]	;@150EE
	jae	@@15	;@150F2
	lodsb	;@150F4
	push	ds	;@150F5
	push	es	;@150F6
	push	di	;@150F7
	push	ax	;@150F8
	push	ss	;@150F9
	pop	es	;@150FA
	mov	di, LINE_BUFFER	;@150FB
	mov	dx, di	;@150FE
	call	COPY_STRING_Z	;@15100
	push	ss	;@15103
	pop	ds	;@15104
	pop	ax	;@15105
	push	si	;@15106
	cmp	al, 1	;@15107
	je	@@13	;@15109
	mov	byte ptr ds:[OPTION_SWITCH_TEXT+1], 49h	;@1510B
	call	far ptr FAR_ADD_INCLUDE_PATH	;@15110
	jmp	short @@14	;@15115
@@13:	mov	byte ptr ds:[OPTION_SWITCH_TEXT+1], 44h	;@15117
	mov	di, dx	;@1511C
	call	far ptr FAR_ASSEMBLE_LINE	;@1511E
@@14:	pop	si	;@15123
	pop	di	;@15124
	pop	es	;@15125
	pop	ds	;@15126
	jae	@@12	;@15127
	mov	ax, ss	;@15129
	mov	ds, ax	;@1512B
	mov	es, ax	;@1512D
	call	@@23	;@1512F
	mov	dx, MSG_ERROR_OCCURRED	;@15132
	call	PRINT	;@15135
	mov	al, byte ptr ds:[SWITCH_CHAR]	;@15138
	mov	byte ptr ds:[OPTION_SWITCH_TEXT], al	;@1513B
	mov	byte ptr ds:[OPTION_SWITCH_TEXT+2], 0	;@1513E
	mov	dx, OPTION_SWITCH_TEXT	;@15143
	call	PRINT	;@15146
	mov	dx, LIST_FILE_NAME	;@15149
	call	PRINT	;@1514C
	mov	dx, COLON_TEXT	;@1514F
	call	PRINT	;@15152
	call	FATAL_EXIT_MESSAGE	;@15155
	mov	dx, CRLF_TEXT	;@15158
	call	PRINT	;@1515B
	stc	;@1515E
	jmp	short @@20	;@1515F
@@15:	mov	ax, ss	;@15161
	mov	ds, ax	;@15163
	mov	es, ax	;@15165
	mov	byte ptr ds:[ASSEMBLY_FATAL], 0	;@15167
	mov	bx, SOURCE_FILE_NAME	;@1516C
	mov	dx, OBJECT_FILE_NAME	;@1516F
	mov	si, LIST_FILE_NAME	;@15172
	mov	di, XREF_FILE_NAME	;@15175
	cmp	byte ptr [si], 0	;@15178
	jne	@@16	;@1517B
	mov	byte ptr [di], 0	;@1517D
@@16:	mov	cx, 383Fh	;@15180
	call	far ptr FAR_ASSEMBLE	;@15183
	jae	@@17	;@15188
	mov	byte ptr ds:[ASSEMBLY_FATAL], 1	;@1518A
	mov	byte ptr ds:[ASSEMBLY_FAILED], 1	;@1518F
@@17:	call	@@23	;@15194
	cmp	byte ptr ds:[ASSEMBLY_FATAL], 1	;@15197
	jne	@@18	;@1519C
	call	PRINT_BANNER	;@1519E
	call	FATAL_EXIT_MESSAGE	;@151A1
	inc	word ptr ds:[TOTAL_FATAL_ERRORS]	;@151A4
@@18:	test	word ptr ds:[CONSOLE_FLAGS], 2	;@151A8
	je	@@19	;@151AE
	mov	dx, CRLF_TEXT	;@151B0
	call	PRINT	;@151B3
@@19:	inc	word ptr ds:[FILES_ASSEMBLED]	;@151B6
	mov	ax, word ptr ds:[FILE_ERROR_COUNT]	;@151BA
	add	word ptr ds:[TOTAL_ERRORS], ax	;@151BD
	mov	ax, word ptr ds:[FILE_WARNING_COUNT]	;@151C1
	add	word ptr ds:[TOTAL_WARNINGS], ax	;@151C4
	clc	;@151C8
@@20:	pushf	;@151C9
	call	far ptr FAR_ASSEMBLE_DONE	;@151CA
	mov	byte ptr ds:[ASSEMBLY_ACTIVE], 0	;@151CF
	call	far ptr FREE_HEAP_SEGMENTS	;@151D4
	cmp	byte ptr ds:[DELETE_OBJECT_FILE], 1	;@151D9
	jne	@@21	;@151DE
	mov	dx, OBJECT_FILE_NAME	;@151E0
	call	far ptr DOS_DELETE	;@151E3
@@21:	popf	;@151E8
@@22:	pop	si	;@151E9
	pop	es	;@151EA
	pop	di	;@151EB
	mov	word ptr ds:[SOURCE_NAME_PTR], 0	;@151EC
	ret	;@151F2
@@23:	call	far ptr FAR_REPORT_ERRORS	;@151F3
	test	word ptr ds:[CONSOLE_FLAGS], 2	;@151F8
	je	@@26	;@151FE
	mov	dx, ERROR_MESSAGES_TEXT	;@15200
	call	PRINT	;@15203
	mov	cx, word ptr ds:[FILE_ERROR_COUNT]	;@15206
	call	@@27	;@1520A
	mov	dx, WARNING_MESSAGES_TEXT	;@1520D
	call	PRINT	;@15210
	mov	cx, word ptr ds:[FILE_WARNING_COUNT]	;@15213
	call	@@27	;@15217
	mov	dx, PASSES_TEXT	;@1521A
	call	PRINT	;@1521D
	mov	cx, word ptr ds:[MAX_PASSES]	;@15220
	sub	cx, word ptr ds:[PASSES_LEFT]	;@15224
	call	@@27	;@15228
	mov	dx, REMAINING_MEMORY_TEXT	;@1522B
	call	PRINT	;@1522E
	call	far ptr FAR_FREE_ALL_POOLS	;@15231
	cmp	ax, 0FFFh	;@15236
	ja	@@24	;@15239
	mov	cl, 4	;@1523B
	shl	ax, cl	;@1523D
	mov	dx, BYTES_TEXT	;@1523F
	jmp	short @@25	;@15242
@@24:	mov	cl, 6	;@15244
	shr	ax, cl	;@15246
	mov	dx, KB_TEXT	;@15248
@@25:	push	dx	;@1524B
	mov	cx, ax	;@1524C
	mov	di, ds	;@1524E
	mov	es, di	;@15250
	mov	di, LIST_FILE_NAME	;@15252
	mov	dx, di	;@15255
	call	PUT_DECIMAL_TEXT	;@15257
	call	PRINT	;@1525A
	pop	dx	;@1525D
	call	PRINT	;@1525E
@@26:	ret	;@15261
@@27:	jcxz	@@28	;@15262
	mov	dx, ds	;@15264
	mov	es, dx	;@15266
	mov	di, LIST_FILE_NAME	;@15268
	mov	dx, di	;@1526B
	call	PUT_DECIMAL_TEXT	;@1526D
	call	PRINT	;@15270
	ret	;@15273
@@28:	mov	dx, NONE_TEXT	;@15274
	call	PRINT	;@15277
	ret	;@1527A

; PRINT_MESSAGE_LINE: the banner and file line (PRINT_BANNER, each once), the message BX expanded
; (EXPAND_MESSAGE, into TOKEN_TABLE), a new line; far. CX says what it counts: -1 nothing; bit 15
; set a warning (FILE_WARNING_COUNT); otherwise an error: exit code at least 1, FILE_ERROR_COUNT
; one more, and DELETE_OBJECT_FILE set unless CX AND 7FFh is 24h. REPORT_ERRORS reaches it through
; the near stub at 0F9C3h (FAR_REPORT_ERRORS passes that stub's offset, 13h).
PRINT_MESSAGE_LINE:	push	es	;@1527B
	push	ds	;@1527C
	pop	es	;@1527D
	push	cx	;@1527E
	push	bx	;@1527F
	call	PRINT_BANNER	;@15280
	pop	si	;@15283
	mov	di, TOKEN_TABLE	;@15284
	push	di	;@15287
	call	far ptr EXPAND_MESSAGE	;@15288
	xor	al, al	;@1528D
	stosb	;@1528F
	pop	dx	;@15290
	call	PRINT	;@15291
	mov	dx, CRLF_TEXT	;@15294
	call	PRINT	;@15297
	pop	cx	;@1529A
	cmp	cx, -1	;@1529B
	je	@@1	;@1529E
	test	cx, 8000h	;@152A0
	je	@@2	;@152A4
	inc	word ptr ds:[FILE_WARNING_COUNT]	;@152A6
@@1:	clc	;@152AA
	pop	es	;@152AB
	retf	;@152AC
@@2:	mov	al, 1	;@152AD
	call	NOTE_EXIT_CODE	;@152AF
	inc	word ptr ds:[FILE_ERROR_COUNT]	;@152B2
	and	cx, 7FFh	;@152B6
	cmp	cx, 24h	;@152BA
	je	@@1	;@152BD
	mov	byte ptr ds:[DELETE_OBJECT_FILE], 1	;@152BF
	jmp	@@1	;@152C4

; TO_UPPER: AL in upper case.
TO_UPPER:	cmp	al, 61h	;@152C6
	jb	@@1	;@152C8
	cmp	al, 7Ah	;@152CA
	ja	@@1	;@152CC
	sub	al, 20h	;@152CE
@@1:	ret	;@152D0

; STRING_LENGTH: CX = the length of the zero-ended string at ES:DI.
STRING_LENGTH:	push	di	;@152D1
	push	di	;@152D2
	xor	al, al	;@152D3
	mov	cx, 0FFFFh	;@152D5
	repne scasb	;@152D8
	dec	di	;@152DA
	pop	ax	;@152DB
	sub	di, ax	;@152DC
	mov	cx, di	;@152DE
	pop	di	;@152E0
	ret	;@152E1

; COPY_STRING_Z: copy the zero-ended string at SI to DI, with its zero.
COPY_STRING_Z:	lodsb	;@152E2
	stosb	;@152E3
	or	al, al	;@152E4
	jne	COPY_STRING_Z	;@152E6
	ret	;@152E8

; FIND_CHAR: SI moved to the first character AL in the zero-ended string at SI (to its ending zero
; when AL is 0); when AL is not in it, SI is left where it was. AX kept. The flags give no useful
; result (zero flag clear after a find, from the DEC SI; set when not found); no caller tests
; them.
FIND_CHAR:	push	ax	;@152E9
	push	si	;@152EA
	mov	ah, al	;@152EB
@@1:	lodsb	;@152ED
	cmp	al, ah	;@152EE
	je	@@2	;@152F0
	or	al, al	;@152F2
	jne	@@1	;@152F4
	pop	si	;@152F6
	pop	ax	;@152F7
	ret	;@152F8
@@2:	dec	si	;@152F9
	pop	ax	;@152FA
	pop	ax	;@152FB
	ret	;@152FC

; MATCH_PREFIX: zero flag when the text at SI, up to and including its first zero or character AL,
; is the same as the text at ES:DI (ES:DI must have that ending character at the same place: with
; AL = ".", "FOO.ASM" matches "FOO.OBJ", while "FOO" matches neither "FOOBAR" nor "FOO.OBJ"). AH =
; the AL passed; SI and DI changed. PRINT_BANNER uses it to leave out the object name when that
; name is the source name (directories included) up to and including its first ".".
MATCH_PREFIX:	mov	ah, al	;@152FD
@@1:	lodsb	;@152FF
	or	al, al	;@15300
	je	@@2	;@15302
	cmp	al, ah	;@15304
	je	@@2	;@15306
	cmp	al, byte ptr es:[di]	;@15308
	jne	@@2	;@1530B
	inc	di	;@1530D
	jmp	@@1	;@1530E
@@2:	cmp	al, byte ptr es:[di]	;@15310
	ret	;@15313

; PUT_DECIMAL_TEXT: CX (unsigned) in decimal at ES:DI, without leading zeros (at least one digit),
; zero-ended; AX and DI kept, CX changed.
PUT_DECIMAL_TEXT:	push	ax	;@15314
	push	si	;@15315
	push	di	;@15316
	mov	ah, 30h	;@15317
	mov	si, 2710h	;@15319
	call	@@1	;@1531C
	mov	si, 3E8h	;@1531F
	call	@@1	;@15322
	mov	si, 64h	;@15325
	call	@@1	;@15328
	mov	si, 0Ah	;@1532B
	call	@@1	;@1532E
	mov	si, 1	;@15331
	mov	ah, 0FFh	;@15334
	call	@@1	;@15336
	xor	al, al	;@15339
	stosb	;@1533B
	pop	di	;@1533C
	pop	si	;@1533D
	pop	ax	;@1533E
	ret	;@1533F
@@1:	mov	al, 2Fh	;@15340
@@2:	inc	al	;@15342
	sub	cx, si	;@15344
	jae	@@2	;@15346
	add	cx, si	;@15348
	cmp	al, ah	;@1534A
	je	@@3	;@1534C
	mov	ah, 0FFh	;@1534E
	stosb	;@15350
@@3:	ret	;@15351

; IS_PATH_SEPARATOR: zero flag when AL is "\" or ":".
IS_PATH_SEPARATOR:	cmp	al, 5Ch	;@15352
	je	@@1	;@15354
	cmp	al, 3Ah	;@15356
@@1:	ret	;@15358

; FILE_NAME_PART, FIND_EXTENSION: SI at the name after a path's directories; then at its ".".
FILE_NAME_PART:	push	cx	;@15359
	push	di	;@1535A
	push	es	;@1535B
	mov	ax, ds	;@1535C
	mov	es, ax	;@1535E
	mov	di, si	;@15360
	xor	al, al	;@15362
	mov	cx, 0FFFFh	;@15364
	repne scasb	;@15367
	dec	di	;@15369
	std	;@1536A
	xchg	si, di	;@1536B
@@1:	lodsb	;@1536D
	call	IS_PATH_SEPARATOR	;@1536E
	je	@@2	;@15371
	cmp	si, di	;@15373
	jae	@@1	;@15375
	dec	si	;@15377
@@2:	inc	si	;@15378
	inc	si	;@15379
	cld	;@1537A
	pop	es	;@1537B
	pop	di	;@1537C
	pop	cx	;@1537D
	ret	;@1537E
FIND_EXTENSION:	lodsb	;@1537F
	or	al, al	;@15380
	je	@@1	;@15382
	cmp	al, 2Eh	;@15384
	jne	FIND_EXTENSION	;@15386
@@1:	dec	si	;@15388
	ret	;@15389

; PRINT, PRINT_CS, PRINT_STRING: write the zero-ended string at DX (in DS, or in CS) to the
; standard output.
PRINT:	push	es	;@1538A
	push	ds	;@1538B
	pop	es	;@1538C
	call	PRINT_STRING	;@1538D
	pop	es	;@15390
	ret	;@15391
PRINT_CS:	push	es	;@15392
	push	cs	;@15393
	pop	es	;@15394
	call	PRINT_STRING	;@15395
	pop	es	;@15398
	ret	;@15399
PRINT_STRING:	push	di	;@1539A
	mov	di, dx	;@1539B
	call	STRING_LENGTH	;@1539D
	mov	bx, 1	;@153A0
	mov	ax, es	;@153A3
	call	far ptr DOS_WRITE	;@153A5
	pop	di	;@153AA
	ret	;@153AB

; NOTE_EXIT_CODE: raise the exit code [1Dh] to AL.
NOTE_EXIT_CODE:	cmp	al, byte ptr ds:[EXIT_CODE]	;@153AC
	jbe	@@1	;@153B0
	mov	byte ptr ds:[EXIT_CODE], al	;@153B2
@@1:	ret	;@153B5

; FATAL_EXIT_MESSAGE: the fatal error [FATAL_ERROR_CODE]'s message (the table at FATAL_MESSAGE_TABLE); exit code 2.
FATAL_EXIT_MESSAGE:	push	ss	;@153B6
	pop	es	;@153B7
	mov	al, byte ptr ss:[FATAL_ERROR_CODE]	;@153B8
	cmp	al, 0Eh	;@153BC
	jb	@@1	;@153BE
	xor	al, al	;@153C0
@@1:	mov	bl, al	;@153C2
	xor	bh, bh	;@153C4
	shl	bx, 1	;@153C6
	mov	dx, word ptr [bx+FATAL_MESSAGE_TABLE]	;@153C8
	call	PRINT	;@153CC
	mov	al, 2	;@153CF
	call	NOTE_EXIT_CODE	;@153D1
	stc	;@153D4
	ret	;@153D5

; PRINT_BANNER: the banner (once), then "Assembling file:" with the source and object names.
PRINT_BANNER:	push	ds	;@153D6
	pop	es	;@153D7
	test	word ptr ds:[CONSOLE_FLAGS], 1	;@153D8
	jne	@@1	;@153DE
	or	word ptr ds:[CONSOLE_FLAGS], 1	;@153E0
	mov	dx, BANNER_TEXT	;@153E5
	call	PRINT	;@153E8
	mov	dx, COPYRIGHT_TEXT	;@153EB
	call	PRINT	;@153EE
@@1:	cmp	word ptr ds:[SOURCE_NAME_PTR], 0	;@153F1
	je	@@3	;@153F6
	test	word ptr ds:[CONSOLE_FLAGS], 2	;@153F8
	jne	@@3	;@153FE
	or	word ptr ds:[CONSOLE_FLAGS], 2	;@15400
	mov	dx, CRLF_TEXT	;@15405
	call	PRINT	;@15408
	mov	dx, ASSEMBLING_FILE_TEXT	;@1540B
	call	PRINT	;@1540E
	mov	dx, word ptr ds:[SOURCE_NAME_PTR]	;@15411
	call	PRINT	;@15415
	mov	si, word ptr ds:[SOURCE_NAME_PTR]	;@15418
	mov	di, OBJECT_FILE_NAME	;@1541C
	mov	al, 2Eh	;@1541F
	call	MATCH_PREFIX	;@15421
	je	@@2	;@15424
	cmp	byte ptr ds:[OBJECT_FILE_NAME], 0	;@15426
	je	@@2	;@1542B
	mov	dx, TO_TEXT	;@1542D
	call	PRINT	;@15430
	mov	dx, OBJECT_FILE_NAME	;@15433
	call	PRINT	;@15436
@@2:	mov	dx, CRLF_TEXT	;@15439
	call	PRINT	;@1543C
@@3:	ret	;@1543F

; WRITE_OUT_LINE: DI-1 characters at BX written to the standard output, then a new line (%OUT).
WRITE_OUT_LINE:	mov	dx, bx	;@15440
	mov	bx, 1	;@15442
	mov	ax, ds	;@15445
	mov	cx, di	;@15447
	dec	cx	;@15449
	call	far ptr DOS_WRITE	;@1544A
	mov	dx, CRLF_TEXT	;@1544F
	call	PRINT	;@15452
	retf	;@15455

; The fatal messages of the command line and the help screen, printed from CS (PRINT_CS).
MSG_INVALID_COMMAND_LINE	db	'**Fatal** Invalid command line', 0Dh, 0Ah, 0	;@15456
MSG_BAD_SWITCH	db	'**Fatal** Bad switch: ', 0	;@15477
MSG_SWITCH_CRLF	db	0Dh, 0Ah, 0	;@1548E
MSG_MISSING_SWITCH	db	'**Fatal** Missing switch character', 0Dh, 0Ah, 0	;@15491
MSG_INVALID_NUMBER	db	'**Fatal** Invalid number after ', 0	;@154B6
MSG_INVALID_ARGUMENT	db	'**Fatal** Invalid argument after ', 0	;@154D6
MSG_CANT_FIND_FILE	db	"**Fatal** Can't find @file ", 0	;@154F8
MSG_HELP	db	'Syntax:  TASM [options] source [,object] [,listing] [,xref]', 0Dh, 0Ah	;@15514
	db	'/a,/s         Alphabetic or Source-code segment ordering', 0Dh, 0Ah
	db	'/c            Generate cross-reference in listing', 0Dh, 0Ah
	db	'/dSYM[=VAL]   Define symbol SYM = 0, or = value VAL', 0Dh, 0Ah
	db	'/e,/r         Emulated or Real floating-point instructions', 0Dh, 0Ah
	db	'/h,/?         Display this help screen', 0Dh, 0Ah
	db	'/iPATH        Search PATH for include files', 0Dh, 0Ah
	db	'/jCMD         Jam in an assembler directive CMD (eg. /jIDEAL)', 0Dh, 0Ah
	db	'/kh#          Hash table capacity # symbols', 0Dh, 0Ah
	db	'/l,/la        Generate listing: l=normal listing, la=expanded listing', 0Dh, 0Ah
	db	'/ml,/mx,/mu   Case sensitivity on symbols: ml=all, mx=globals, mu=none', 0Dh, 0Ah
	db	'/mv#          Set maximum valid length for symbols', 0Dh, 0Ah
	db	'/m#           Allow # multiple passes to resolve forward references', 0Dh, 0Ah
	db	'/n            Suppress symbol tables in listing', 0Dh, 0Ah
	db	'/o,/op        Generate overlay object code, Phar Lap-style 32-bit fixups', 0Dh, 0Ah
	db	'/p            Check for code segment overrides in protected mode', 0Dh, 0Ah
	db	'/q            Suppress OBJ records not needed for linking', 0Dh, 0Ah
	db	'/t            Suppress messages if successful assembly', 0Dh, 0Ah
	db	'/w0,/w1,/w2   Set warning level: w0=none, w1=w2=warnings on', 0Dh, 0Ah
	db	'/w-xxx,/w+xxx Disable (-) or enable (+) warning xxx', 0Dh, 0Ah
	db	'/x            Include false conditionals in listing', 0Dh, 0Ah
	db	'/z            Display source line with error message', 0Dh, 0Ah
	db	'/zi,/zd       Debug info: zi=full, zd=line numbers only', 0

; start: the program's entry: DS = SS = SEG5, the command tail zero-ended, the program's path found
; after the environment (DOS 3 up); the command line parsed, then the files assembled
; (PRINT_TOTALS); no file: the banner and help.
start:	cld	;@15A3D
	mov	ax, SEG5	;@15A3E
	mov	ds, ax	;@15A41
	cli	;@15A43
	mov	ss, ax	;@15A44
	mov	sp, 5CE0h	;@15A46
	sti	;@15A49
	mov	bx, 81h	;@15A4A
	mov	word ptr ds:[COMMAND_TAIL_PTR], bx	;@15A4D
	mov	word ptr ds:[PSP_SEGMENT], es	;@15A51
	add	bl, byte ptr es:[80h]	;@15A55
	mov	byte ptr es:[bx], 0	;@15A5A
	mov	word ptr ds:[ENVIRONMENT_SEGMENT], 0	;@15A5E
	mov	ah, 30h	;@15A64
	int	21h	;@15A66
	cmp	al, 3	;@15A68
	jb	@@2	;@15A6A
	mov	ax, word ptr es:[2Ch]	;@15A6C
	mov	word ptr ds:[ENVIRONMENT_SEGMENT], ax	;@15A70
	push	ds	;@15A73
	mov	ds, ax	;@15A74
	xor	si, si	;@15A76
@@1:	xor	al, al	;@15A78
	call	FIND_CHAR	;@15A7A
	inc	si	;@15A7D
	cmp	byte ptr [si], 0	;@15A7E
	jne	@@1	;@15A81
	inc	si	;@15A83
	inc	si	;@15A84
	inc	si	;@15A85
	pop	ds	;@15A86
	mov	word ptr ds:[PROGRAM_PATH_OFFSET], si	;@15A87
@@2:	push	ss	;@15A8B
	pop	es	;@15A8C
	push	es	;@15A8D
	call	far ptr DOS_INIT	;@15A8E
	pop	es	;@15A93
	call	RESPONSE_INIT	;@15A94
	call	OPTION_SETS_INIT	;@15A97
	jmp	short @@3	;@15A9A
@@3:	call	PARSE_COMMAND_LINE	;@15A9C
	jb	@@5	;@15A9F
	cmp	word ptr ds:[SOURCE_FILE_COUNT], 0	;@15AA1
	je	@@4	;@15AA6
	mov	cl, 4	;@15AA8
	mov	ax, word ptr ds:[OPTION_BLOCK_END]	;@15AAA
	sub	ax, word ptr ds:[FIRST_OPTION_SET]	;@15AAD
	add	ax, 12h	;@15AB1
	shr	ax, cl	;@15AB4
	mov	cx, ax	;@15AB6
	mov	ax, word ptr ds:[FIRST_OPTION_SET+2]	;@15AB8
	push	es	;@15ABB
	call	far ptr DOS_RESIZE_SEGMENT	;@15ABC
	pop	es	;@15AC1
	jmp	PRINT_TOTALS	;@15AC2
@@4:	call	PRINT_BANNER	;@15AC5
	mov	dx, offset MSG_HELP	;@15AC8
	call	PRINT_CS	;@15ACB
	jmp	EXIT_PROGRAM	;@15ACE
@@5:	call	PRINT_BANNER	;@15AD1
	mov	dx, offset MSG_INVALID_COMMAND_LINE	;@15AD4
	call	PRINT_CS	;@15AD7
	jmp	EXIT_FAILURE	;@15ADA

; TO_LOWER: AL in lower case.
TO_LOWER:	cmp	al, 41h	;@15ADD
	jb	@@1	;@15ADF
	cmp	al, 5Ah	;@15AE1
	ja	@@1	;@15AE3
	add	al, 20h	;@15AE5
@@1:	ret	;@15AE7

; COPY_STRING_3: copy the zero-ended string at SI to DI, with its zero; unlike COPY_STRING_Z, SI
; and DI are kept.
COPY_STRING_3:	push	si	;@15AE8
	push	di	;@15AE9
@@1:	lodsb	;@15AEA
	stosb	;@15AEB
	or	al, al	;@15AEC
	jne	@@1	;@15AEE
	pop	di	;@15AF0
	pop	si	;@15AF1
	ret	;@15AF2

; APPEND_OPTION_TEXT: the zero-ended text at SI appended to the end of the zero-ended text at DI
; (COPY_STRING_3); AX, SI and DI kept.
APPEND_OPTION_TEXT:	push	ax	;@15AF3
	push	si	;@15AF4
	push	di	;@15AF5
	xchg	si, di	;@15AF6
	xor	al, al	;@15AF8
	call	FIND_CHAR	;@15AFA
	xchg	si, di	;@15AFD
	call	COPY_STRING_3	;@15AFF
	pop	di	;@15B02
	pop	si	;@15B03
	pop	ax	;@15B04
	ret	;@15B05

; IS_SWITCH_CHAR: zero flag when AL is "-" or "/" (the one used is noted at [SWITCH_CHAR]).
IS_SWITCH_CHAR:	cmp	al, 2Dh	;@15B06
	je	@@1	;@15B08
	cmp	al, 2Fh	;@15B0A
	je	@@1	;@15B0C
	ret	;@15B0E
@@1:	mov	byte ptr ds:[SWITCH_CHAR], al	;@15B0F
	ret	;@15B12

; HAS_WILDCARD: zero flag when the name at SI has a "?" or "*".
HAS_WILDCARD:	push	si	;@15B13
@@1:	lodsb	;@15B14
	or	al, al	;@15B15
	je	@@3	;@15B17
	cmp	al, 3Fh	;@15B19
	je	@@2	;@15B1B
	cmp	al, 2Ah	;@15B1D
	jne	@@1	;@15B1F
@@2:	pop	si	;@15B21
	ret	;@15B22
@@3:	inc	al	;@15B23
	pop	si	;@15B25
	ret	;@15B26

; IS_DIRECTORY_NAME, MAKE_FILE_NAME, DEFAULT_EXTENSION, START_FILE_SET, END_OPTION_SET,
; ADD_SOURCE_NAME, ADD_FILE_NAMES: parts of PARSE_COMMAND_LINE; all but the first have their
; own comments below. IS_DIRECTORY_NAME: zero flag when the file name at SI names a directory: it
; ends in "\" or ":", or DOS_OPEN of it (with AL, here the name's last character, as the open
; mode) fails with error 5 (access denied); a file that opens is closed again (zero flag clear).
; An empty name gives AL = 1, zero flag clear, carry set. PARSE_COMMAND_LINE uses it to turn a
; directory given for the object, listing or xref file into "dir\*" (formerly SPLIT_FILE_LIST).
IS_DIRECTORY_NAME:	cmp	byte ptr [si], 0	;@15B27
	je	@@4	;@15B2A
	push	dx	;@15B2C
	push	si	;@15B2D
@@1:	lodsb	;@15B2E
	or	al, al	;@15B2F
	jne	@@1	;@15B31
	dec	si	;@15B33
	dec	si	;@15B34
	lodsb	;@15B35
	pop	si	;@15B36
	call	IS_PATH_SEPARATOR	;@15B37
	je	@@3	;@15B3A
	mov	dx, si	;@15B3C
	call	far ptr DOS_OPEN	;@15B3E
	jb	@@2	;@15B43
	call	far ptr DOS_CLOSE	;@15B45
	xor	ax, ax	;@15B4A
@@2:	cmp	ax, 5	;@15B4C
@@3:	pop	dx	;@15B4F
	ret	;@15B50
@@4:	xor	al, al	;@15B51
	inc	al	;@15B53
	stc	;@15B55
	ret	;@15B56

; FILL_WILDCARDS: the name pattern at SI written to DI with its wildcards filled from the name at
; BX: a drive ("x:") copied first; "?" takes BX's next character; "*" takes BX's characters up to
; its "." or its end; any other character is copied and BX steps one character on; the result
; zero-ended. MAKE_FILE_NAME uses it to make "*.OBJ" and the like into a name from the source's
; (formerly WILDCARD_SCAN).
FILL_WILDCARDS:	cmp	byte ptr [si], 0	;@15B57
	je	@@1	;@15B5A
	cmp	byte ptr [si+1], 3Ah	;@15B5C
	jne	@@1	;@15B60
	movsb	;@15B62
	movsb	;@15B63
@@1:	lodsb	;@15B64
	or	al, al	;@15B65
	je	@@6	;@15B67
	cmp	al, 3Fh	;@15B69
	je	@@2	;@15B6B
	cmp	al, 2Ah	;@15B6D
	je	@@3	;@15B6F
	stosb	;@15B71
	cmp	byte ptr [bx], 0	;@15B72
	je	@@1	;@15B75
	inc	bx	;@15B77
	jmp	@@1	;@15B78
@@2:	mov	al, byte ptr [bx]	;@15B7A
	inc	bx	;@15B7C
	stosb	;@15B7D
	jmp	@@1	;@15B7E
@@3:	xchg	si, bx	;@15B80
@@4:	lodsb	;@15B82
	or	al, al	;@15B83
	je	@@5	;@15B85
	cmp	al, 2Eh	;@15B87
	je	@@5	;@15B89
	stosb	;@15B8B
	jmp	@@4	;@15B8C
@@5:	xchg	si, bx	;@15B8E
	dec	bx	;@15B90
	jmp	@@1	;@15B91
@@6:	xor	al, al	;@15B93
	stosb	;@15B95
	ret	;@15B96
; MAKE_FILE_NAME: the file name pattern SI (the object, listing or xref field of the command line)
; copied to DI; then the name part of the copy, after its directories (FILE_NAME_PART), rewritten
; from the pattern's name part with its wildcards filled from the name part of the source name BX
; (FILL_WILDCARDS): "dir\*" with the source "x\FOO.ASM" gives "dir\FOO".
MAKE_FILE_NAME:	push	si	;@15B97
	push	di	;@15B98
@@1:	lodsb	;@15B99
	stosb	;@15B9A
	or	al, al	;@15B9B
	jne	@@1	;@15B9D
	pop	di	;@15B9F
	pop	si	;@15BA0
	call	FILE_NAME_PART	;@15BA1
	push	si	;@15BA4
	mov	si, di	;@15BA5
	call	FILE_NAME_PART	;@15BA7
	mov	di, si	;@15BAA
	mov	si, bx	;@15BAC
	call	FILE_NAME_PART	;@15BAE
	mov	bx, si	;@15BB1
	pop	si	;@15BB3
	call	FILL_WILDCARDS	;@15BB4
	ret	;@15BB7

; DEFAULT_EXTENSION: the extension SI added to the file name DI when it is not empty and has none.
DEFAULT_EXTENSION:	cmp	byte ptr [di], 0	;@15BB8
	je	@@3	;@15BBB
	push	si	;@15BBD
	push	di	;@15BBE
	xchg	si, di	;@15BBF
	call	FILE_NAME_PART	;@15BC1
	call	FIND_EXTENSION	;@15BC4
	cmp	byte ptr [si], 0	;@15BC7
	jne	@@2	;@15BCA
	xchg	si, di	;@15BCC
@@1:	lodsb	;@15BCE
	stosb	;@15BCF
	or	al, al	;@15BD0
	jne	@@1	;@15BD2
@@2:	pop	di	;@15BD4
	pop	si	;@15BD5
@@3:	ret	;@15BD6

; DEFAULT_OPTIONS: TASM.CFG read, the default file names and options set.
DEFAULT_OPTIONS:	call	READ_CONFIG	;@15BD7
	mov	si, STAR_NAME	;@15BDA
	mov	di, NAME_BUFFER	;@15BDD
	call	COPY_STRING_3	;@15BE0
	mov	si, EMPTY_TEXT	;@15BE3
	mov	di, 4226h	;@15BE6
	call	COPY_STRING_3	;@15BE9
	mov	si, EMPTY_TEXT	;@15BEC
	mov	di, NUMBER_BUFFER	;@15BEF
	call	COPY_STRING_3	;@15BF2
	ret	;@15BF5

; IS_ARG_SEPARATOR, IS_NAME_END: AL ends an argument (blank, ",", ";", "=", "+", or a switch
; character), or a name in one.
IS_ARG_SEPARATOR:	cmp	al, 20h	;@15BF6
	ja	@@1	;@15BF8
	cmp	al, al	;@15BFA
	ret	;@15BFC
@@1:	push	cx	;@15BFD
	push	di	;@15BFE
	mov	di, ARG_SEPARATORS	;@15BFF
	mov	cx, 5	;@15C02
	repne scasb	;@15C05
	je	@@2	;@15C07
	call	IS_SWITCH_CHAR	;@15C09
@@2:	pop	di	;@15C0C
	pop	cx	;@15C0D
	ret	;@15C0E
IS_NAME_END:	cmp	al, 20h	;@15C0F
	jbe	@@1	;@15C11
	push	cx	;@15C13
	push	di	;@15C14
	mov	di, NAME_END_CHARS	;@15C15
	mov	cx, 0Ah	;@15C18
	repne scasb	;@15C1B
	pop	di	;@15C1D
	pop	cx	;@15C1E
	ret	;@15C1F
@@1:	cmp	al, al	;@15C20
	ret	;@15C22

; COPY_ARG_TEXT: the argument's text, up to a byte 20h or below or a character of NAME_END_CHARS
; (IS_NAME_END), copied to the buffer [ARG_TEXT_DEST] points at (ES:DI); when any was copied it is
; zero-ended and AL = 0 (zero flag set); when none, nothing is written and AL = 1 (zero flag
; clear).
COPY_ARG_TEXT:	mov	di, word ptr ds:[ARG_TEXT_DEST]	;@15C23
@@1:	call	PEEK_ARG_CHAR	;@15C27
	call	IS_NAME_END	;@15C2A
	je	@@2	;@15C2D
	call	NEXT_ARG_CHAR	;@15C2F
	stosb	;@15C32
	jmp	@@1	;@15C33
@@2:	cmp	di, word ptr ds:[ARG_TEXT_DEST]	;@15C35
	je	@@3	;@15C39
	mov	byte ptr es:[di], 0	;@15C3B
	xor	al, al	;@15C3F
	ret	;@15C41
@@3:	xor	al, al	;@15C42
	inc	al	;@15C44
	ret	;@15C46
; READ_ARG_TEXT: copy the argument text to [ARG_TEXT_DEST] (ES:DI) up to a "," or any byte 20h or
; below; when any was copied it is zero-ended and AL = 0 (zero flag set); when none, nothing is
; written and AL = 1.
READ_ARG_TEXT:	mov	di, word ptr ds:[ARG_TEXT_DEST]	;@15C47
@@1:	call	PEEK_ARG_CHAR	;@15C4B
	cmp	al, 20h	;@15C4E
	jbe	@@2	;@15C50
	cmp	al, 2Ch	;@15C52
	je	@@2	;@15C54
	call	NEXT_ARG_CHAR	;@15C56
	stosb	;@15C59
	jmp	@@1	;@15C5A
@@2:	cmp	di, word ptr ds:[ARG_TEXT_DEST]	;@15C5C
	je	@@3	;@15C60
	mov	byte ptr es:[di], 0	;@15C62
	xor	al, al	;@15C66
	ret	;@15C68
@@3:	xor	al, al	;@15C69
	inc	al	;@15C6B
	ret	;@15C6D

; SKIP_TO_ARG, SKIP_TO_ARG_2: past the blanks to the next argument, carrying out the options met
; on the way (DO_OPTION after a switch character); AX = 0 at the end of the arguments. SKIP_TO_ARG
; then copies a name (COPY_ARG_TEXT, to [ARG_TEXT_DEST]): AX = 1; when the next character ends a
; name instead, it is taken into ARG_DELIMITER and AX = 3. SKIP_TO_ARG_2 only looks: AX = 3 with
; the character in ARG_DELIMITER (not taken) when it ends a name, else AX = 1 (a name follows).
SKIP_TO_ARG:	call	PEEK_ARG_CHAR	;@15C6E
	or	al, al	;@15C71
	je	@@2	;@15C73
	cmp	al, 20h	;@15C75
	ja	@@1	;@15C77
	call	NEXT_ARG_CHAR	;@15C79
	jmp	SKIP_TO_ARG	;@15C7C
@@1:	call	IS_SWITCH_CHAR	;@15C7E
	je	@@3	;@15C81
	call	COPY_ARG_TEXT	;@15C83
	je	@@4	;@15C86
	call	NEXT_ARG_CHAR	;@15C88
	mov	byte ptr ds:[ARG_DELIMITER], al	;@15C8B
	mov	ax, 3	;@15C8E
	ret	;@15C91
@@2:	mov	ax, 0	;@15C92
	ret	;@15C95
@@3:	call	NEXT_ARG_CHAR	;@15C96
	push	word ptr ds:[ARG_TEXT_DEST]	;@15C99
	call	DO_OPTION	;@15C9D
	pop	word ptr ds:[ARG_TEXT_DEST]	;@15CA0
	jmp	SKIP_TO_ARG	;@15CA4
@@4:	mov	ax, 1	;@15CA6
	ret	;@15CA9
SKIP_TO_ARG_2:	call	PEEK_ARG_CHAR	;@15CAA
	or	al, al	;@15CAD
	je	@@3	;@15CAF
	cmp	al, 20h	;@15CB1
	ja	@@1	;@15CB3
	call	NEXT_ARG_CHAR	;@15CB5
	jmp	SKIP_TO_ARG_2	;@15CB8
@@1:	call	IS_SWITCH_CHAR	;@15CBA
	je	@@2	;@15CBD
	call	IS_NAME_END	;@15CBF
	jne	@@4	;@15CC2
	call	PEEK_ARG_CHAR	;@15CC4
	mov	byte ptr ds:[ARG_DELIMITER], al	;@15CC7
	mov	ax, 3	;@15CCA
	ret	;@15CCD
@@2:	call	NEXT_ARG_CHAR	;@15CCE
	push	word ptr ds:[ARG_TEXT_DEST]	;@15CD1
	call	DO_OPTION	;@15CD5
	pop	word ptr ds:[ARG_TEXT_DEST]	;@15CD8
	jmp	SKIP_TO_ARG_2	;@15CDC
@@3:	mov	ax, 0	;@15CDE
	ret	;@15CE1
@@4:	mov	ax, 1	;@15CE2
	ret	;@15CE5

; PARSE_ARG_NUMBER: AX = the number that comes next in the arguments (after /b, /kh, /ks, /m, /mv,
; /w): decimal, or hexadecimal when it ends in "h" (digits a-f need the "h"), at most 32 digits,
; followed by an argument separator (IS_ARG_SEPARATOR); carry set and AX = 0 when there is no such
; number.
PARSE_ARG_NUMBER:	push	bp	;@15CE6
	sub	sp, 20h	;@15CE7
	mov	bp, sp	;@15CEA
	push	si	;@15CEC
	call	PEEK_ARG_CHAR	;@15CED
	cmp	al, 30h	;@15CF0
	jb	@@8	;@15CF2
	cmp	al, 39h	;@15CF4
	ja	@@8	;@15CF6
	mov	bl, 0Ah	;@15CF8
	xor	si, si	;@15CFA
@@1:	push	si	;@15CFC
	call	PEEK_ARG_CHAR	;@15CFD
	call	TO_LOWER	;@15D00
	call	IS_ARG_SEPARATOR	;@15D03
	pop	si	;@15D06
	je	@@3	;@15D07
	cmp	si, 20h	;@15D09
	jae	@@8	;@15D0C
	cmp	al, 30h	;@15D0E
	jb	@@3	;@15D10
	cmp	al, 39h	;@15D12
	jbe	@@2	;@15D14
	cmp	al, 61h	;@15D16
	jb	@@3	;@15D18
	cmp	al, 66h	;@15D1A
	ja	@@3	;@15D1C
	mov	bl, 10h	;@15D1E
	sub	al, 27h	;@15D20
@@2:	sub	al, 30h	;@15D22
	mov	byte ptr [bp+si], al	;@15D24
	push	si	;@15D26
	call	NEXT_ARG_CHAR	;@15D27
	pop	si	;@15D2A
	inc	si	;@15D2B
	jmp	@@1	;@15D2C
@@3:	mov	byte ptr [bp+si], 0FFh	;@15D2E
	call	PEEK_ARG_CHAR	;@15D31
	call	TO_LOWER	;@15D34
	cmp	al, 68h	;@15D37
	jne	@@4	;@15D39
	call	NEXT_ARG_CHAR	;@15D3B
	mov	bl, 10h	;@15D3E
	jmp	short @@5	;@15D40
@@4:	cmp	bl, 10h	;@15D42
	je	@@8	;@15D45
@@5:	call	PEEK_ARG_CHAR	;@15D47
	call	IS_ARG_SEPARATOR	;@15D4A
	jne	@@8	;@15D4D
	xor	si, si	;@15D4F
	xor	bh, bh	;@15D51
	xor	ax, ax	;@15D53
@@6:	cmp	byte ptr [bp+si], 0FFh	;@15D55
	je	@@7	;@15D58
	mul	bx	;@15D5A
	add	al, byte ptr [bp+si]	;@15D5C
	adc	ah, 0	;@15D5E
	inc	si	;@15D61
	jmp	@@6	;@15D62
@@7:	or	si, si	;@15D64
	jne	@@9	;@15D66
@@8:	xor	ax, ax	;@15D68
	stc	;@15D6A
	jmp	short @@10	;@15D6B
@@9:	clc	;@15D6D
@@10:	pop	si	;@15D6E
	pushf	;@15D6F
	pop	bp	;@15D70
	add	sp, 20h	;@15D71
	push	bp	;@15D74
	popf	;@15D75
	pop	bp	;@15D76
	ret	;@15D77

; OPTION_SETS_INIT, RESPONSE_INIT: the option sets' memory and pointers, and the @file reader's
; state, set up.
OPTION_SETS_INIT:	mov	ax, 1000h	;@15D78
	call	far ptr DOS_ALLOC_SEGMENT	;@15D7B
	mov	word ptr ds:[CURRENT_OPTION_SET+2], ax	;@15D80
	mov	word ptr ds:[FIRST_OPTION_SET+2], ax	;@15D83
	xor	ax, ax	;@15D86
	mov	word ptr ds:[CURRENT_OPTION_SET], ax	;@15D88
	mov	word ptr ds:[FIRST_OPTION_SET], ax	;@15D8B
	mov	word ptr ds:[OPTION_BLOCK_LIMIT], 0FFFFh	;@15D8E
	ret	;@15D94

; START_FILE_SET: see the comment at IS_DIRECTORY_NAME, above.
START_FILE_SET:	push	es	;@15D95
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@15D96
	lea	ax, [di+10h]	;@15D9A
	cmp	ax, word ptr ds:[OPTION_BLOCK_LIMIT]	;@15D9D
	jae	@@1	;@15DA1
	mov	word ptr es:[di], 1	;@15DA3
	mov	word ptr es:[di+2], 40h	;@15DA8
	mov	word ptr es:[di+4], 1	;@15DAE
	mov	word ptr es:[di+6], 0FFh	;@15DB4
	mov	word ptr es:[di+8], 0	;@15DBA
	mov	word ptr es:[di+0Ah], 1FFFh	;@15DC0
	mov	word ptr es:[di+0Ch], ax	;@15DC6
	mov	word ptr es:[di+0Eh], ax	;@15DCA
	mov	word ptr ds:[OPTION_BLOCK_END], ax	;@15DCE
	pop	es	;@15DD1
	ret	;@15DD2
@@1:	jmp	FATAL_OUT_OF_MEMORY	;@15DD3

; END_OPTION_SET: the current option set ended with a byte FFh, and [CURRENT_OPTION_SET] moved
; past it to a zero word, which ends the list of sets unless START_FILE_SET begins another set
; there (out of memory when the block is full) (formerly ADD_OPTION_BYTES).
END_OPTION_SET:	push	es	;@15DD6
	mov	es, word ptr ds:[CURRENT_OPTION_SET+2]	;@15DD7
	mov	ax, word ptr ds:[OPTION_BLOCK_END]	;@15DDB
	mov	di, ax	;@15DDE
	add	ax, 3	;@15DE0
	jb	@@1	;@15DE3
	cmp	ax, word ptr ds:[OPTION_BLOCK_LIMIT]	;@15DE5
	jae	@@1	;@15DE9
	mov	al, 0FFh	;@15DEB
	stosb	;@15DED
	mov	word ptr ds:[CURRENT_OPTION_SET], di	;@15DEE
	mov	ax, 0	;@15DF2
	stosw	;@15DF5
	pop	es	;@15DF6
	ret	;@15DF7
@@1:	jmp	FATAL_OUT_OF_MEMORY	;@15DF8

; ADD_SOURCE_NAME: the source file name (SOURCE_FILE_NAME), if any, added to the option sets'
; block, and [SOURCE_FILE_COUNT] one more (out of memory when the block is full) (formerly
; NOTE_RESPONSE_NAME).
ADD_SOURCE_NAME:	cmp	byte ptr ds:[SOURCE_FILE_NAME], 0	;@15DFB
	je	@@1	;@15E00
	mov	di, SOURCE_FILE_NAME	;@15E02
	mov	si, di	;@15E05
	call	STRING_LENGTH	;@15E07
	inc	cx	;@15E0A
	push	es	;@15E0B
	mov	es, word ptr ds:[CURRENT_OPTION_SET+2]	;@15E0C
	mov	di, word ptr ds:[OPTION_BLOCK_END]	;@15E10
	add	cx, di	;@15E14
	jb	@@2	;@15E16
	cmp	cx, word ptr ds:[OPTION_BLOCK_LIMIT]	;@15E18
	jae	@@2	;@15E1C
	call	COPY_STRING_Z	;@15E1E
	pop	es	;@15E21
	mov	word ptr ds:[OPTION_BLOCK_END], di	;@15E22
	inc	word ptr ds:[SOURCE_FILE_COUNT]	;@15E26
@@1:	ret	;@15E2A
@@2:	jmp	FATAL_OUT_OF_MEMORY	;@15E2B

; ADD_FILE_NAMES: see the comment at IS_DIRECTORY_NAME, above.
ADD_FILE_NAMES:	mov	si, di	;@15E2E
	mov	di, OBJECT_FILE_NAME	;@15E30
	call	STRING_LENGTH	;@15E33
	mov	dx, cx	;@15E36
	mov	di, LIST_FILE_NAME	;@15E38
	call	STRING_LENGTH	;@15E3B
	add	dx, cx	;@15E3E
	mov	di, XREF_FILE_NAME	;@15E40
	call	STRING_LENGTH	;@15E43
	add	cx, dx	;@15E46
	add	cx, 3	;@15E48
	mov	es, word ptr ds:[CURRENT_OPTION_SET+2]	;@15E4B
	push	si	;@15E4F
	call	OPTION_ROOM	;@15E50
	pop	di	;@15E53
	mov	si, OBJECT_FILE_NAME	;@15E54
	call	COPY_STRING_Z	;@15E57
	mov	si, LIST_FILE_NAME	;@15E5A
	call	COPY_STRING_Z	;@15E5D
	mov	si, XREF_FILE_NAME	;@15E60
	call	COPY_STRING_Z	;@15E63
	cmp	byte ptr ds:[LIST_FILE_NAME], 0	;@15E66
	je	@@1	;@15E6B
	inc	word ptr ds:[LISTING_FILE_COUNT]	;@15E6D
@@1:	ret	;@15E71

; ADD_OPTION_TEXT: the byte AL and the zero-ended string SI inserted in the current option set at
; [set+0Ch] (OPTION_ROOM): after the texts ADD_OPTION_TEXT added earlier, but ahead of any /i
; paths from TASM.CFG, which ADD_OPTION_STRING keeps between [set+0Ch] and [set+0Eh]; [set+0Ch]
; moved past it, and [set+0Eh], where the set's file names start, moved up as much. AL is the
; text's kind: 1 for a line assembled before the source (/d, /j, /p, /w), 0 for an include path
; (/i).
ADD_OPTION_TEXT:	push	es	;@15E72
	push	si	;@15E73
	push	ax	;@15E74
	mov	di, si	;@15E75
	call	STRING_LENGTH	;@15E77
	inc	cx	;@15E7A
	inc	cx	;@15E7B
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@15E7C
	mov	si, word ptr es:[di+0Ch]	;@15E80
	push	si	;@15E84
	push	cx	;@15E85
	call	OPTION_ROOM	;@15E86
	pop	cx	;@15E89
	pop	di	;@15E8A
	pop	ax	;@15E8B
	pop	si	;@15E8C
	cld	;@15E8D
	stosb	;@15E8E
	call	COPY_STRING_Z	;@15E8F
	mov	si, word ptr ds:[CURRENT_OPTION_SET]	;@15E92
	mov	word ptr es:[si+0Ch], di	;@15E96
	add	word ptr es:[si+0Eh], cx	;@15E9A
	pop	es	;@15E9E
	ret	;@15E9F
; ADD_OPTION_STRING: the byte AL and the zero-ended string SI inserted in the current option set at
; [set+0Eh], after its option text (ADD_OPTION_TEXT inserts at [set+0Ch]); used for OPT_I_PATH's /i
; paths read from the configuration file (READING_CONFIG_FILE set).
ADD_OPTION_STRING:	push	es	;@15EA0
	push	si	;@15EA1
	push	ax	;@15EA2
	mov	di, si	;@15EA3
	call	STRING_LENGTH	;@15EA5
	inc	cx	;@15EA8
	inc	cx	;@15EA9
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@15EAA
	mov	si, word ptr es:[di+0Eh]	;@15EAE
	push	si	;@15EB2
	call	OPTION_ROOM	;@15EB3
	pop	di	;@15EB6
	pop	ax	;@15EB7
	pop	si	;@15EB8
	stosb	;@15EB9
	call	COPY_STRING_Z	;@15EBA
	mov	si, word ptr ds:[CURRENT_OPTION_SET]	;@15EBD
	mov	word ptr es:[si+0Eh], di	;@15EC1
	pop	es	;@15EC5
	ret	;@15EC6

; OPTION_ROOM: a gap of CX bytes opened at ES:SI in the option sets' block: the bytes from SI to
; [OPTION_BLOCK_END] moved up by CX and [OPTION_BLOCK_END] advanced by CX ("**Fatal** Out of
; memory" when the new end would reach [OPTION_BLOCK_LIMIT] or wrap); the callers then write into
; the gap at their own SI.
OPTION_ROOM:	mov	di, word ptr ds:[OPTION_BLOCK_END]	;@15EC7
	add	word ptr ds:[OPTION_BLOCK_END], cx	;@15ECB
	mov	ax, di	;@15ECF
	sub	ax, si	;@15ED1
	mov	si, di	;@15ED3
	add	di, cx	;@15ED5
	jb	@@2	;@15ED7
	cmp	di, word ptr ds:[OPTION_BLOCK_LIMIT]	;@15ED9
	jae	@@2	;@15EDD
	and	ax, ax	;@15EDF
	je	@@1	;@15EE1
	dec	si	;@15EE3
	dec	di	;@15EE4
	push	ds	;@15EE5
	mov	cx, ax	;@15EE6
	mov	ax, es	;@15EE8
	mov	ds, ax	;@15EEA
	std	;@15EEC
	rep movsb	;@15EED
	cld	;@15EEF
	pop	ds	;@15EF0
@@1:	ret	;@15EF1
@@2:	jmp	FATAL_OUT_OF_MEMORY	;@15EF2

; PARSE_COMMAND_LINE: the arguments: options, and the files (source, object, listing, xref),
; with TASM.CFG first and @files on the way.
PARSE_COMMAND_LINE:	mov	byte ptr ds:[LINE_BUFFER], 0	;@15EF5
	call	START_FILE_SET	;@15EFA
	call	DEFAULT_OPTIONS	;@15EFD
@@1:	call	SKIP_TO_ARG_2	;@15F00
	cmp	ax, 0	;@15F03
	je	@@3	;@15F06
	call	@@4	;@15F08
	jb	@@2	;@15F0B
	call	SKIP_TO_ARG_2	;@15F0D
	cmp	ax, 0	;@15F10
	je	@@3	;@15F13
	cmp	ax, 3	;@15F15
	jne	@@2	;@15F18
	cmp	byte ptr ds:[ARG_DELIMITER], 3Bh	;@15F1A
	jne	@@2	;@15F1F
	call	SKIP_TO_ARG	;@15F21
	call	END_OPTION_SET	;@15F24
	call	START_FILE_SET	;@15F27
	call	DEFAULT_OPTIONS	;@15F2A
	jmp	@@1	;@15F2D
@@2:	stc	;@15F2F
	ret	;@15F30
@@3:	call	END_OPTION_SET	;@15F31
	clc	;@15F34
	ret	;@15F35
@@4:	call	@@9	;@15F36
	jb	@@8	;@15F39
	call	SKIP_TO_ARG_2	;@15F3B
	cmp	ax, 3	;@15F3E
	jne	@@5	;@15F41
	cmp	byte ptr ds:[ARG_DELIMITER], 2Bh	;@15F43
	jne	@@5	;@15F48
	call	SKIP_TO_ARG	;@15F4A
	jmp	@@4	;@15F4D
@@5:	call	@@11	;@15F4F
	call	@@14	;@15F52
	call	@@18	;@15F55
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@15F58
	mov	di, word ptr ds:[OPTION_BLOCK_END]	;@15F5C
	lds	si, dword ptr ds:[CURRENT_OPTION_SET]	;@15F60
	mov	si, word ptr [si+0Eh]	;@15F64
@@6:	push	ss	;@15F67
	pop	es	;@15F68
	mov	di, SOURCE_FILE_NAME	;@15F69
	call	COPY_STRING_Z	;@15F6C
	push	si	;@15F6F
	push	ss	;@15F70
	pop	ds	;@15F71
	call	@@32	;@15F72
	pop	di	;@15F75
	call	ADD_FILE_NAMES	;@15F76
	cmp	di, word ptr ds:[OPTION_BLOCK_END]	;@15F79
	jae	@@7	;@15F7D
	mov	ds, word ptr ds:[CURRENT_OPTION_SET+2]	;@15F7F
	mov	si, di	;@15F83
	jmp	@@6	;@15F85
@@7:	mov	ax, ss	;@15F87
	mov	ds, ax	;@15F89
	mov	es, ax	;@15F8B
	clc	;@15F8D
@@8:	ret	;@15F8E
@@9:	call	SKIP_TO_ARG_2	;@15F8F
	cmp	ax, 1	;@15F92
	jne	@@10	;@15F95
	mov	word ptr ds:[ARG_TEXT_DEST], 3A24h	;@15F97
	call	SKIP_TO_ARG	;@15F9D
	mov	si, EXT_ASM	;@15FA0
	mov	di, LINE_BUFFER	;@15FA3
	call	DEFAULT_EXTENSION	;@15FA6
	call	@@25	;@15FA9
	clc	;@15FAC
	ret	;@15FAD
@@10:	stc	;@15FAE
	ret	;@15FAF
@@11:	mov	word ptr ds:[ARG_TEXT_DEST], 3E26h	;@15FB0
	call	SKIP_TO_ARG_2	;@15FB6
	cmp	ax, 3	;@15FB9
	jne	@@12	;@15FBC
	cmp	byte ptr ds:[ARG_DELIMITER], 2Ch	;@15FBE
	jne	@@12	;@15FC3
	call	SKIP_TO_ARG	;@15FC5
@@12:	call	@@23	;@15FC8
	cmp	byte ptr ds:[NAME_BUFFER], 0	;@15FCB
	jne	@@13	;@15FD0
	mov	si, STAR_NAME	;@15FD2
	mov	di, NAME_BUFFER	;@15FD5
	call	COPY_STRING_3	;@15FD8
	clc	;@15FDB
	ret	;@15FDC
@@13:	clc	;@15FDD
	ret	;@15FDE
@@14:	mov	word ptr ds:[ARG_DEFAULT_NAME], 0	;@15FDF
	mov	word ptr ds:[ARG_TEXT_DEST], 4226h	;@15FE5
	call	SKIP_TO_ARG_2	;@15FEB
	cmp	ax, 3	;@15FEE
	jne	@@15	;@15FF1
	cmp	byte ptr ds:[ARG_DELIMITER], 2Ch	;@15FF3
	jne	@@15	;@15FF8
	call	SKIP_TO_ARG	;@15FFA
	mov	word ptr ds:[ARG_DEFAULT_NAME], 5Fh	;@15FFD
@@15:	call	SKIP_TO_ARG_2	;@16003
	cmp	ax, 1	;@16006
	jne	@@16	;@16009
	call	@@23	;@1600B
	clc	;@1600E
	ret	;@1600F
@@16:	mov	si, word ptr ds:[ARG_DEFAULT_NAME]	;@16010
	or	si, si	;@16014
	je	@@17	;@16016
	mov	di, 4226h	;@16018
	call	COPY_STRING_3	;@1601B
@@17:	clc	;@1601E
	ret	;@1601F
@@18:	mov	word ptr ds:[ARG_DEFAULT_NAME], 0	;@16020
	mov	word ptr ds:[ARG_TEXT_DEST], 53DEh	;@16026
	call	SKIP_TO_ARG_2	;@1602C
	cmp	ax, 3	;@1602F
	jne	@@19	;@16032
	cmp	byte ptr ds:[ARG_DELIMITER], 2Ch	;@16034
	jne	@@19	;@16039
	call	SKIP_TO_ARG	;@1603B
	call	@@21	;@1603E
	mov	word ptr ds:[ARG_DEFAULT_NAME], 3Ch	;@16041
@@19:	call	SKIP_TO_ARG_2	;@16047
	cmp	ax, 1	;@1604A
	je	@@20	;@1604D
	mov	si, word ptr ds:[ARG_DEFAULT_NAME]	;@1604F
	or	si, si	;@16053
	je	@@22	;@16055
	mov	di, NUMBER_BUFFER	;@16057
	call	COPY_STRING_3	;@1605A
	jmp	short @@21	;@1605D
@@20:	call	@@23	;@1605F
@@21:	push	es	;@16062
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@16063
	or	word ptr es:[di+2], 20h	;@16067
	pop	es	;@1606C
@@22:	clc	;@1606D
	ret	;@1606E
@@23:	call	SKIP_TO_ARG_2	;@1606F
	cmp	ax, 1	;@16072
	jne	@@24	;@16075
	call	SKIP_TO_ARG	;@16077
	clc	;@1607A
	ret	;@1607B
@@24:	mov	di, word ptr ds:[ARG_TEXT_DEST]	;@1607C
	mov	byte ptr [di], 0	;@16080
	clc	;@16083
	ret	;@16084
@@25:	mov	si, 3A24h	;@16085
	call	HAS_WILDCARD	;@16088
	jne	@@26	;@1608B
	call	@@28	;@1608D
	mov	byte ptr ds:[LINE_BUFFER], 0	;@16090
	ret	;@16095
@@26:	cmp	byte ptr [si], 0	;@16096
	je	@@27	;@16099
	mov	si, LINE_BUFFER	;@1609B
	mov	di, SOURCE_FILE_NAME	;@1609E
	call	COPY_STRING_3	;@160A1
	call	@@31	;@160A4
@@27:	mov	byte ptr ds:[LINE_BUFFER], 0	;@160A7
	ret	;@160AC
@@28:	mov	si, 3A24h	;@160AD
	mov	di, SOURCE_FILE_NAME	;@160B0
	call	COPY_STRING_3	;@160B3
	mov	dx, LINE_BUFFER	;@160B6
	mov	di, 36A8h	;@160B9
	xor	cx, cx	;@160BC
	call	far ptr FIND_FIRST	;@160BE
	jb	@@30	;@160C3
@@29:	push	si	;@160C5
	mov	si, SOURCE_FILE_NAME	;@160C6
	call	FILE_NAME_PART	;@160C9
	mov	di, si	;@160CC
	mov	si, 36BFh	;@160CE
	call	COPY_STRING_3	;@160D1
	call	@@31	;@160D4
	pop	si	;@160D7
	jb	@@30	;@160D8
	mov	di, 36A8h	;@160DA
	call	far ptr FIND_NEXT	;@160DD
	jae	@@29	;@160E2
@@30:	clc	;@160E4
	ret	;@160E5
@@31:	mov	byte ptr ds:[OBJECT_FILE_NAME], 0	;@160E6
	mov	byte ptr ds:[LIST_FILE_NAME], 0	;@160EB
	mov	byte ptr ds:[XREF_FILE_NAME], 0	;@160F0
	call	ADD_SOURCE_NAME	;@160F5
	ret	;@160F8
@@32:	mov	si, 3E26h	;@160F9
	call	@@35	;@160FC
	mov	si, NAME_BUFFER	;@160FF
	mov	di, OBJECT_FILE_NAME	;@16102
	mov	bx, SOURCE_FILE_NAME	;@16105
	call	MAKE_FILE_NAME	;@16108
	mov	si, EXT_OBJ	;@1610B
	mov	di, OBJECT_FILE_NAME	;@1610E
	call	DEFAULT_EXTENSION	;@16111
	mov	si, OBJECT_FILE_NAME	;@16114
	call	@@38	;@16117
	jne	@@33	;@1611A
	mov	byte ptr ds:[OBJECT_FILE_NAME], 0	;@1611C
@@33:	mov	si, 4226h	;@16121
	call	@@35	;@16124
	mov	si, 4226h	;@16127
	mov	di, LIST_FILE_NAME	;@1612A
	mov	bx, SOURCE_FILE_NAME	;@1612D
	call	MAKE_FILE_NAME	;@16130
	mov	si, EXT_LST	;@16133
	mov	di, LIST_FILE_NAME	;@16136
	call	DEFAULT_EXTENSION	;@16139
	mov	si, LIST_FILE_NAME	;@1613C
	call	@@38	;@1613F
	mov	si, NUMBER_BUFFER	;@16142
	call	@@35	;@16145
	mov	si, NUMBER_BUFFER	;@16148
	mov	di, XREF_FILE_NAME	;@1614B
	mov	bx, SOURCE_FILE_NAME	;@1614E
	call	MAKE_FILE_NAME	;@16151
	mov	si, EXT_XRF	;@16154
	mov	di, XREF_FILE_NAME	;@16157
	call	DEFAULT_EXTENSION	;@1615A
	mov	si, XREF_FILE_NAME	;@1615D
	call	@@38	;@16160
	jne	@@34	;@16163
	mov	byte ptr ds:[XREF_FILE_NAME], 0	;@16165
@@34:	ret	;@1616A
@@35:	push	si	;@1616B
	call	IS_DIRECTORY_NAME	;@1616C
	pop	si	;@1616F
	jne	@@37	;@16170
	xor	al, al	;@16172
	call	FIND_CHAR	;@16174
	dec	si	;@16177
	lodsb	;@16178
	call	IS_PATH_SEPARATOR	;@16179
	je	@@36	;@1617C
	mov	byte ptr [si], 5Ch	;@1617E
	inc	si	;@16181
@@36:	mov	byte ptr [si], 2Ah	;@16182
	inc	si	;@16185
	mov	byte ptr [si], 0	;@16186
@@37:	ret	;@16189
@@38:	push	si	;@1618A
	mov	di, NUL_NAME	;@1618B
@@39:	lodsb	;@1618E
	cmp	byte ptr [di], 0	;@1618F
	je	@@40	;@16192
	call	TO_UPPER	;@16194
	cmp	al, byte ptr [di]	;@16197
	jne	@@41	;@16199
	inc	di	;@1619B
	jmp	@@39	;@1619C
@@40:	and	al, al	;@1619E
	je	@@41	;@161A0
	cmp	al, 2Eh	;@161A2
@@41:	pop	si	;@161A4
	ret	;@161A5

; RESPONSE_INIT: see the comment at OPTION_SETS_INIT, above.
RESPONSE_INIT:	mov	ax, word ptr ds:[COMMAND_TAIL_PTR]	;@161A6
	mov	word ptr ds:[ARG_POINTER], ax	;@161A9
	mov	ax, word ptr ds:[PSP_SEGMENT]	;@161AC
	mov	word ptr ds:[ARG_POINTER+2], ax	;@161AF
	xor	ax, ax	;@161B2
	mov	word ptr ds:[RESPONSE_HANDLE], ax	;@161B4
	mov	byte ptr ds:[PEEKED_ARG_CHAR], al	;@161B7
	mov	word ptr ds:[RESPONSE_STACK_TOP], 384Bh	;@161BA
	ret	;@161C0
CONFIG_FILE_NAME	db	'TASM.CFG', 0	;@161C1

; READ_CONFIG: read TASM.CFG, from the current directory or TASM's own.
READ_CONFIG:	push	ds	;@161CA
	push	es	;@161CB
	push	di	;@161CC
	push	cs	;@161CD
	push	ds	;@161CE
	pop	es	;@161CF
	pop	ds	;@161D0
	mov	di, SOURCE_FILE_NAME	;@161D1
	mov	si, offset CONFIG_FILE_NAME	;@161D4
	call	COPY_STRING_Z	;@161D7
	pop	di	;@161DA
	pop	es	;@161DB
	pop	ds	;@161DC
	mov	byte ptr ds:[READING_CONFIG_FILE], 1	;@161DD
	call	OPEN_RESPONSE_FILE	;@161E2
	je	@@2	;@161E5
	mov	ax, word ptr ds:[ENVIRONMENT_SEGMENT]	;@161E7
	and	ax, ax	;@161EA
	je	@@1	;@161EC
	push	ds	;@161EE
	push	es	;@161EF
	push	di	;@161F0
	mov	si, word ptr ds:[PROGRAM_PATH_OFFSET]	;@161F1
	mov	ds, ax	;@161F5
	push	ss	;@161F7
	pop	es	;@161F8
	mov	di, SOURCE_FILE_NAME	;@161F9
	call	COPY_STRING_Z	;@161FC
	push	es	;@161FF
	pop	ds	;@16200
	mov	si, SOURCE_FILE_NAME	;@16201
	call	FILE_NAME_PART	;@16204
	mov	di, si	;@16207
	push	cs	;@16209
	pop	ds	;@1620A
	mov	si, offset CONFIG_FILE_NAME	;@1620B
	call	COPY_STRING_Z	;@1620E
	pop	di	;@16211
	pop	es	;@16212
	pop	ds	;@16213
	call	OPEN_RESPONSE_FILE	;@16214
	je	@@2	;@16217
@@1:	mov	byte ptr ds:[READING_CONFIG_FILE], 0	;@16219
@@2:	ret	;@1621E

; OPEN_RESPONSE_FILE: open the file named at SOURCE_FILE_NAME (an @file, or TASM.CFG) as the
; source of the arguments: the current reader (its handle, and its file position or ARG_POINTER)
; pushed on the stack at RESPONSE_STACK_TOP (16 levels), the first 200h bytes read
; (READ_RESPONSE_BLOCK); zero flag set when opened. When it cannot be opened: while
; READING_CONFIG_FILE is set, return with the zero flag clear; otherwise, as when the stack is
; full, "**Fatal** Can't find @file" and the exit (ERROR_RESPONSE_FILE).
OPEN_RESPONSE_FILE:	cmp	word ptr ds:[RESPONSE_STACK_TOP], 38ABh	;@1621F
	je	ERROR_RESPONSE_FILE	;@16225
	mov	dx, SOURCE_FILE_NAME	;@16227
	xor	al, al	;@1622A
	call	far ptr DOS_OPEN	;@1622C
	jb	@@4	;@16231
	mov	si, word ptr ds:[RESPONSE_STACK_TOP]	;@16233
	add	word ptr ds:[RESPONSE_STACK_TOP], 6	;@16237
	mov	ax, word ptr ds:[RESPONSE_HANDLE]	;@1623C
	mov	word ptr [si], ax	;@1623F
	and	ax, ax	;@16241
	je	@@1	;@16243
	push	bx	;@16245
	mov	bx, ax	;@16246
	mov	al, 1	;@16248
	xor	cx, cx	;@1624A
	xor	dx, dx	;@1624C
	call	far ptr DOS_SEEK	;@1624E
	mov	bx, word ptr ds:[RESPONSE_BUFFER_END]	;@16253
	sub	bx, word ptr ds:[ARG_POINTER]	;@16257
	sub	ax, bx	;@1625B
	sbb	dx, 0	;@1625D
	mov	word ptr [si+2], ax	;@16260
	mov	word ptr [si+4], dx	;@16263
	pop	bx	;@16266
	jmp	short @@2	;@16267
@@1:	mov	ax, word ptr ds:[ARG_POINTER]	;@16269
	mov	word ptr [si+2], ax	;@1626C
	mov	ax, word ptr ds:[ARG_POINTER+2]	;@1626F
	mov	word ptr [si+4], ax	;@16272
@@2:	mov	word ptr ds:[RESPONSE_HANDLE], bx	;@16275
	mov	word ptr ds:[ARG_POINTER+2], ds	;@16279
	call	READ_RESPONSE_BLOCK	;@1627D
	xor	al, al	;@16280
@@3:	ret	;@16282
@@4:	cmp	byte ptr ds:[READING_CONFIG_FILE], 0	;@16283
	jne	@@3	;@16288

; ERROR_RESPONSE_FILE: "Can't find @file" with the file's name, then the exit.
ERROR_RESPONSE_FILE:	push	ds	;@1628A
	pop	es	;@1628B
	mov	dx, offset MSG_CANT_FIND_FILE	;@1628C
	call	PRINT_CS	;@1628F
	mov	dx, SOURCE_FILE_NAME	;@16292
	call	PRINT	;@16295
	mov	dx, CRLF_TEXT	;@16298
	jmp	PRINT_AND_FAIL	;@1629B

; READ_RESPONSE_BLOCK, END_RESPONSE_FILE: the next 200h bytes of the current @file read to 460Eh
; (ARG_POINTER set there, RESPONSE_BUFFER_END after them, a zero after a short read; a read error
; is "Can't find @file"). END_RESPONSE_FILE: at an @file's end, the file closed
; (READING_CONFIG_FILE cleared) and the reader it interrupted popped from RESPONSE_STACK_TOP: an
; enclosing @file (seeked back and read again) or the command line (ARG_POINTER). Zero flag set
; when no @file was open (the end of the arguments), clear after going back to the command line;
; after going back to an @file the flags are READ_RESPONSE_BLOCK's: clear after a short read, but
; set after a full 200h-byte read, so NEXT_ARG_CHAR then returns 0 as if the arguments had ended
; (a bug in TASM: when 200h or more bytes of the enclosing @file follow a nested @file, the parser
; stops there if it was between arguments, and the rest of the enclosing file is never read).
READ_RESPONSE_BLOCK:	mov	dx, 4628h	;@1629E
	mov	word ptr ds:[ARG_POINTER], dx	;@162A1
	mov	bx, word ptr ds:[RESPONSE_HANDLE]	;@162A5
	mov	cx, 200h	;@162A9
	mov	ax, ds	;@162AC
	call	far ptr DOS_READ	;@162AE
	jb	@@2	;@162B3
	add	dx, ax	;@162B5
	mov	word ptr ds:[RESPONSE_BUFFER_END], dx	;@162B7
	cmp	ax, cx	;@162BB
	je	@@1	;@162BD
	mov	bx, dx	;@162BF
	mov	byte ptr [bx], 0	;@162C1
@@1:	ret	;@162C4
@@2:	call	far ptr DOS_CLOSE	;@162C5
	jmp	ERROR_RESPONSE_FILE	;@162CA
END_RESPONSE_FILE:	mov	bx, word ptr ds:[RESPONSE_HANDLE]	;@162CC
	and	bx, bx	;@162D0
	je	@@2	;@162D2
	call	far ptr DOS_CLOSE	;@162D4
	mov	byte ptr ds:[READING_CONFIG_FILE], 0	;@162D9
	mov	si, word ptr ds:[RESPONSE_STACK_TOP]	;@162DE
	sub	si, 6	;@162E2
	mov	word ptr ds:[RESPONSE_STACK_TOP], si	;@162E5
	mov	ax, word ptr [si]	;@162E9
	mov	word ptr ds:[RESPONSE_HANDLE], ax	;@162EB
	mov	dx, word ptr [si+2]	;@162EE
	mov	cx, word ptr [si+4]	;@162F1
	and	ax, ax	;@162F4
	je	@@1	;@162F6
	mov	bx, ax	;@162F8
	xor	al, al	;@162FA
	call	far ptr DOS_SEEK	;@162FC
	jmp	READ_RESPONSE_BLOCK	;@16301
@@1:	mov	word ptr ds:[ARG_POINTER], dx	;@16303
	mov	word ptr ds:[ARG_POINTER+2], cx	;@16307
	and	cx, cx	;@1630B
@@2:	ret	;@1630D

; RESPONSE_READ_NAME: the name of an @file, the text after the "@" up to an argument separator
; (IS_ARG_SEPARATOR), read straight from the current arguments (ARG_POINTER: the command tail, or
; an @file's buffer, refilled at its end, 4828h) to SOURCE_FILE_NAME (36FFh) and zero-ended;
; ARG_POINTER left at the separator. Called by NEXT_ARG_CHAR on an "@", before OPEN_RESPONSE_FILE.
RESPONSE_READ_NAME:	push	di	;@1630E
	push	es	;@1630F
	push	ds	;@16310
	pop	es	;@16311
	mov	di, SOURCE_FILE_NAME	;@16312
@@1:	push	ds	;@16315
	lds	si, dword ptr ds:[ARG_POINTER]	;@16316
@@2:	cmp	si, 4828h	;@1631A
	je	@@3	;@1631E
	mov	al, byte ptr [si]	;@16320
	call	IS_ARG_SEPARATOR	;@16322
	je	@@4	;@16325
	movsb	;@16327
	jmp	@@2	;@16328
@@3:	pop	ds	;@1632A
	call	READ_RESPONSE_BLOCK	;@1632B
	jmp	@@1	;@1632E
@@4:	xor	al, al	;@16330
	stosb	;@16332
	pop	ds	;@16333
	mov	word ptr ds:[ARG_POINTER], si	;@16334
	pop	es	;@16338
	pop	di	;@16339
	ret	;@1633A

; NEXT_ARG_CHAR: the next character of the arguments (the command line, or an @file or the
; configuration file being read).
NEXT_ARG_CHAR:	mov	al, byte ptr ds:[PEEKED_ARG_CHAR]	;@1633B
	and	al, al	;@1633E
	jne	@@2	;@16340
@@1:	push	ds	;@16342
	lds	si, dword ptr ds:[ARG_POINTER]	;@16343
	cmp	si, 4828h	;@16347
	je	@@5	;@1634B
	lodsb	;@1634D
	pop	ds	;@1634E
	or	al, al	;@1634F
	je	@@3	;@16351
	mov	word ptr ds:[ARG_POINTER], si	;@16353
	cmp	al, 40h	;@16357
	je	@@4	;@16359
	ret	;@1635B
@@2:	mov	byte ptr ds:[PEEKED_ARG_CHAR], 0	;@1635C
	ret	;@16361
@@3:	push	bx	;@16362
	push	cx	;@16363
	push	dx	;@16364
	call	END_RESPONSE_FILE	;@16365
	pop	dx	;@16368
	pop	cx	;@16369
	pop	bx	;@1636A
	jne	NEXT_ARG_CHAR	;@1636B
	xor	al, al	;@1636D
	ret	;@1636F
@@4:	push	bx	;@16370
	push	cx	;@16371
	push	dx	;@16372
	call	RESPONSE_READ_NAME	;@16373
	call	OPEN_RESPONSE_FILE	;@16376
	pop	dx	;@16379
	pop	cx	;@1637A
	pop	bx	;@1637B
	jmp	NEXT_ARG_CHAR	;@1637C
@@5:	pop	ds	;@1637E
	push	bx	;@1637F
	push	cx	;@16380
	push	dx	;@16381
	call	READ_RESPONSE_BLOCK	;@16382
	pop	dx	;@16385
	pop	cx	;@16386
	pop	bx	;@16387
	jmp	@@1	;@16388

; PEEK_ARG_CHAR: the next character of the arguments, without taking it ([PEEKED_ARG_CHAR] holds it).
PEEK_ARG_CHAR:	mov	al, byte ptr ds:[PEEKED_ARG_CHAR]	;@1638A
	and	al, al	;@1638D
	je	@@1	;@1638F
	ret	;@16391
@@1:	call	NEXT_ARG_CHAR	;@16392
	mov	byte ptr ds:[PEEKED_ARG_CHAR], al	;@16395
	ret	;@16398

; FIND_OPTION: jump to the handler of the option letter AL in the table at CS:SI (OPTIONS):
; the table's first word is the handler of a letter it does not have.
FIND_OPTION:	mov	bx, word ptr cs:[si]	;@16399
	mov	cl, byte ptr cs:[si+2]	;@1639C
	xor	ch, ch	;@163A0
@@1:	add	si, 3	;@163A2
	cmp	al, byte ptr cs:[si]	;@163A5
	je	@@2	;@163A8
	loop	@@1	;@163AA
	jmp	bx	;@163AC
@@2:	mov	bx, word ptr cs:[si+1]	;@163AE
	clc	;@163B2
	jmp	bx	;@163B3
; ARG_ERROR: a command-line error: the message DX (in CS), the text SI (in DGROUP, the switch at
; OPTION_SWITCH_TEXT), a new line; carry set.
ARG_ERROR:	push	si	;@163B5
	call	PRINT_CS	;@163B6
	pop	dx	;@163B9
	call	PRINT	;@163BA
	mov	dx, CRLF_TEXT	;@163BD
	call	PRINT	;@163C0
	stc	;@163C3
	ret	;@163C4

; DO_OPTION: one option after the switch character: its letter, lower case, to FIND_OPTION.
DO_OPTION:	mov	al, byte ptr ds:[SWITCH_CHAR]	;@163C5
	mov	byte ptr ds:[OPTION_SWITCH_TEXT], al	;@163C8
	push	es	;@163CB
	call	NEXT_ARG_CHAR	;@163CC
	call	TO_LOWER	;@163CF
	mov	byte ptr ds:[OPTION_SWITCH_TEXT+1], al	;@163D2
	mov	si, 1487h	;@163D5
	call	FIND_OPTION	;@163D8
	pop	es	;@163DB
	jb	@@1	;@163DC
	ret	;@163DE
@@1:	mov	byte ptr ds:[EXIT_CODE], 1	;@163DF
	jmp	EXIT_PROGRAM	;@163E4

; OPTIONS: the command-line options: the handler for an unknown one, the count, then each
; option's letter and handler.
OPTIONS	dw	OPT_BAD_SWITCH	;@163E7
	db	24
	db	0
	dw	OPT_NO_LETTER
	db	'a'
	dw	OPT_A
	db	'b'
	dw	OPT_B
	db	'c'
	dw	OPT_C
	db	'd'
	dw	OPT_D
	db	'e'
	dw	OPT_E
	db	'h'
	dw	OPT_HELP
	db	'i'
	dw	OPT_I
	db	'j'
	dw	OPT_J
	db	'k'
	dw	OPT_K
	db	'l'
	dw	OPT_L
	db	'm'
	dw	OPT_M
	db	'n'
	dw	OPT_N
	db	'o'
	dw	OPT_O
	db	'p'
	dw	OPT_P
	db	'q'
	dw	OPT_Q
	db	'r'
	dw	OPT_R
	db	's'
	dw	OPT_S
	db	't'
	dw	OPT_T
	db	'v'
	dw	OPT_V
	db	'w'
	dw	OPT_W
	db	'x'
	dw	OPT_X
	db	'z'
	dw	OPT_Z
	db	'?'
	dw	OPT_HELP

; OPT_BAD_SWITCH: an unknown option letter: "**Fatal** Bad switch: ".
OPT_BAD_SWITCH:	mov	byte ptr ds:[OPTION_SWITCH_TEXT+2], 0	;@16432
	mov	dx, offset MSG_BAD_SWITCH	;@16437
	mov	si, OPTION_SWITCH_TEXT	;@1643A
	jmp	ARG_ERROR	;@1643D

; OPT_NO_LETTER: a switch character with nothing after it: "**Fatal** Missing switch character".
OPT_NO_LETTER:	mov	dx, offset MSG_MISSING_SWITCH	;@16440
	call	PRINT_CS	;@16443
	stc	;@16446
	ret	;@16447

; OPT_A: the option /a: alphabetic segment order.
OPT_A:	mov	ax, 10h	;@16448
	jmp	SET_OPTION_FLAGS	;@1644B

; OPT_B: the option /b, not on the help screen: a number must follow (PARSE_ARG_NUMBER, else
; "Invalid number after") and is ignored.
OPT_B:	mov	word ptr ds:[ARG_TEXT_DEST], 379Fh	;@1644E
	call	PARSE_ARG_NUMBER	;@16454
	jb	@@1	;@16457
	ret	;@16459
@@1:	jmp	ERROR_INVALID_NUMBER_ARG	;@1645A

; OPT_C: the option /c: cross-reference in the listing.
OPT_C:	mov	ax, 20h	;@1645D
	jmp	SET_OPTION_FLAGS	;@16460

; OPT_D: the option /d: define a symbol.
OPT_D:	mov	al, 1	;@16463
	jmp	OPT_DJ_TEXT	;@16465

; OPT_E: the option /e: emulated floating point.
OPT_E:	mov	ax, 240h	;@16468
	jmp	SET_OPTION_FLAGS	;@1646B

; OPT_HELP: the option /h, /?: help.
OPT_HELP:	call	PRINT_BANNER	;@1646E
	mov	dx, offset MSG_HELP	;@16471
	call	PRINT_CS	;@16474
	stc	;@16477
	ret	;@16478

; OPT_I: the option /i: include path.
OPT_I:	jmp	OPT_I_PATH	;@16479

; OPT_J: the option /j: jam in a directive.
OPT_J:	mov	al, 0	;@1647C
	jmp	OPT_DJ_TEXT	;@1647E

; OPT_K: the option /k: /kh# puts the hash table capacity # in the set's word at +0Ah (default
; 1FFFh; passed in BX to FAR_ASSEMBLE_INIT); /ks# puts # times 40h in the set's word at +8, which
; nothing reads (ASSEMBLE_FILE_SETS calls FAR_HEAP_INIT without it); another letter is "Bad
; switch", a bad number "Invalid number after".
OPT_K:	call	NEXT_ARG_CHAR	;@16481
	xor	ah, ah	;@16484
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax	;@16486
	mov	word ptr ds:[ARG_TEXT_DEST], 379Fh	;@16489
	mov	bx, ax	;@1648F
	mov	al, byte ptr ds:[OPTION_SWITCH_TEXT+2]	;@16491
	call	TO_LOWER	;@16494
	cmp	al, 68h	;@16497
	je	@@1	;@16499
	cmp	al, 73h	;@1649B
	je	@@2	;@1649D
	jmp	ERROR_BAD_SWITCH_ARG	;@1649F
@@1:	call	PARSE_ARG_NUMBER	;@164A2
	jb	@@3	;@164A5
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@164A7
	mov	word ptr es:[di+0Ah], ax	;@164AB
	clc	;@164AF
	ret	;@164B0
@@2:	call	PARSE_ARG_NUMBER	;@164B1
	jb	@@3	;@164B4
	mov	bx, 40h	;@164B6
	mul	bx	;@164B9
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@164BB
	mov	word ptr es:[di+8], ax	;@164BF
	clc	;@164C3
	ret	;@164C4
@@3:	jmp	ERROR_INVALID_NUMBER_ARG	;@164C5

; OPT_L: the option /l: listing (/la expanded).
OPT_L:	call	PEEK_ARG_CHAR	;@164C8
	call	TO_LOWER	;@164CB
	cmp	al, 61h	;@164CE
	jne	@@1	;@164D0
	call	NEXT_ARG_CHAR	;@164D2
	mov	ax, 8000h	;@164D5
	call	SET_OPTION_FLAGS	;@164D8
	mov	ax, ds	;@164DB
	mov	es, ax	;@164DD
@@1:	mov	si, DEFAULT_LIST_NAME	;@164DF
	mov	di, 4226h	;@164E2
	call	COPY_STRING_3	;@164E5
	clc	;@164E8
	ret	;@164E9

; OPT_M: the option /m: case sensitivity, symbol length and passes (/ml /mx /mu /mv# /m#).
OPT_M:	call	PEEK_ARG_CHAR	;@164EA
	call	TO_LOWER	;@164ED
	cmp	al, 6Ch	;@164F0
	je	@@3	;@164F2
	cmp	al, 75h	;@164F4
	je	@@4	;@164F6
	cmp	al, 78h	;@164F8
	je	@@5	;@164FA
	cmp	al, 76h	;@164FC
	je	@@6	;@164FE
	call	PARSE_ARG_NUMBER	;@16500
	jae	@@1	;@16503
	mov	ax, 5	;@16505
@@1:	and	ax, ax	;@16508
	jne	@@2	;@1650A
	inc	ax	;@1650C
@@2:	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@1650D
	mov	word ptr es:[di+4], ax	;@16511
	clc	;@16515
	ret	;@16516
@@3:	call	NEXT_ARG_CHAR	;@16517
	xor	ah, ah	;@1651A
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax	;@1651C
	mov	ax, 2	;@1651F
	jmp	SET_OPTION_FLAGS	;@16522
@@4:	call	NEXT_ARG_CHAR	;@16525
	xor	ah, ah	;@16528
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax	;@1652A
	mov	bx, 0FFFCh	;@1652D
	xor	ax, ax	;@16530
	jmp	MERGE_OPTION_FLAGS	;@16532
@@5:	call	NEXT_ARG_CHAR	;@16535
	xor	ah, ah	;@16538
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax	;@1653A
	mov	ax, 1	;@1653D
	jmp	SET_OPTION_FLAGS	;@16540
@@6:	call	NEXT_ARG_CHAR	;@16543
	call	PARSE_ARG_NUMBER	;@16546
	jae	@@7	;@16549
	mov	ax, 20h	;@1654B
@@7:	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@1654E
	mov	word ptr es:[di+6], ax	;@16552
	clc	;@16556
	ret	;@16557

; OPT_N: the option /n: no symbol tables in the listing.
OPT_N:	mov	ax, 80h	;@16558
	jmp	SET_OPTION_FLAGS	;@1655B

; OPT_O: the option /o: overlay object code (/op Phar Lap fixups).
OPT_O:	call	PEEK_ARG_CHAR	;@1655E
	call	TO_LOWER	;@16561
	cmp	al, 70h	;@16564
	je	@@1	;@16566
	mov	ax, 800h	;@16568
	jmp	short SET_OPTION_FLAGS	;@1656B
@@1:	call	NEXT_ARG_CHAR	;@1656D
	mov	ax, 100h	;@16570
	jmp	short SET_OPTION_FLAGS	;@16573

; OPT_P: the option /p: the protected-mode CS override check.
OPT_P:	mov	bx, 4Fh	;@16575
	mov	si, WARN_CLASS_PRO	;@16578
	mov	cx, 3	;@1657B
	jmp	OPT_TEXT_COPY	;@1657E

; OPT_Q: the option /q: only the records needed for linking.
OPT_Q:	mov	ax, 4	;@16581
	jmp	short SET_OPTION_FLAGS	;@16584

; OPT_R: the option /r: real floating point.
OPT_R:	mov	bx, 0FDFFh	;@16586
	mov	ax, 40h	;@16589
	jmp	short MERGE_OPTION_FLAGS	;@1658C

; OPT_S: the option /s: source segment order.
OPT_S:	mov	bx, 0FFEFh	;@1658E
	xor	ax, ax	;@16591
	jmp	short MERGE_OPTION_FLAGS	;@16593

; OPT_T: the option /t: terse: no messages on success.
OPT_T:	mov	ax, 400h	;@16595
	jmp	short SET_OPTION_FLAGS	;@16598

; OPT_V: the option /v, not on the help screen: accepted and ignored (carry clear).
OPT_V:	clc	;@1659A
	ret	;@1659B

; OPT_W: the option /w: warning level and warnings (/w0 /w1 /w2 /w-xxx /w+xxx).
OPT_W:	jmp	OPT_W_LEVEL	;@1659C

; OPT_X: the option /x: false conditionals in the listing.
OPT_X:	mov	ax, 1000h	;@1659F
	jmp	short SET_OPTION_FLAGS	;@165A2

; OPT_Z: the option /z: the source line with error messages.
OPT_Z:	call	PEEK_ARG_CHAR	;@165A4
	call	IS_ARG_SEPARATOR	;@165A7
	jne	OPT_Z_LETTER	;@165AA
	mov	ax, 2000h	;@165AC
	jmp	short SET_OPTION_FLAGS	;@165AF

; OPT_Z_LETTER: the letter after /z (kept at OPTION_SWITCH_TEXT+2 for messages): /zd sets the
; flags 8 (line numbers), /zi 4008h (full debug information), /zz 4000h (not on the help screen);
; any other letter is "Bad switch" (ERROR_BAD_SWITCH_ARG). Reached only from OPT_Z (formerly
; OPT_NUMBER_KIND).
OPT_Z_LETTER:	call	NEXT_ARG_CHAR	;@165B1
	xor	ah, ah	;@165B4
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax	;@165B6
	call	TO_LOWER	;@165B9
	cmp	al, 64h	;@165BC
	je	@@1	;@165BE
	cmp	al, 69h	;@165C0
	je	@@2	;@165C2
	cmp	al, 7Ah	;@165C4
	je	@@3	;@165C6
	jmp	short ERROR_BAD_SWITCH_ARG	;@165C8
@@1:	mov	ax, 8	;@165CA
	jmp	short SET_OPTION_FLAGS	;@165CD
@@2:	mov	ax, 4008h	;@165CF
	jmp	short SET_OPTION_FLAGS	;@165D2
@@3:	mov	ax, 4000h	;@165D4
	jmp	short SET_OPTION_FLAGS	;@165D7
; ERROR_INVALID_NUMBER_ARG: "**Fatal** Invalid number after " the option (/b, /kh, /ks), through
; ARG_ERROR.
ERROR_INVALID_NUMBER_ARG:	mov	dx, offset MSG_INVALID_NUMBER	;@165D9
	mov	si, OPTION_SWITCH_TEXT	;@165DC
	jmp	ARG_ERROR	;@165DF
; ERROR_BAD_SWITCH_ARG: "**Fatal** Bad switch: " the option with its second letter (/k, /z), through
; ARG_ERROR.
ERROR_BAD_SWITCH_ARG:	mov	dx, offset MSG_BAD_SWITCH	;@165E2
	mov	si, OPTION_SWITCH_TEXT	;@165E5
	jmp	ARG_ERROR	;@165E8

; SET_OPTION_FLAGS, MERGE_OPTION_FLAGS: the current option set's flags ([CURRENT_OPTION_SET]+2) given the
; bits AX (or kept under the mask BX, then given AX).
SET_OPTION_FLAGS:	mov	bx, 0FFFFh	;@165EB
MERGE_OPTION_FLAGS:	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@165EE
	and	word ptr es:[di+2], bx	;@165F2
	or	word ptr es:[di+2], ax	;@165F6
	clc	;@165FA
	ret	;@165FB

; OPT_I_PATH, OPT_DJ_TEXT: /i's path, and /d's or /j's text, added as option text.
OPT_I_PATH:	mov	word ptr ds:[ARG_TEXT_DEST], 379Fh	;@165FC
	push	word ptr ds:[READING_CONFIG_FILE]	;@16602
	call	COPY_ARG_TEXT	;@16606
	xor	al, al	;@16609
	mov	si, LIST_FILE_NAME	;@1660B
	call	FIND_CHAR	;@1660E
	cmp	si, LIST_FILE_NAME	;@16611
	je	@@1	;@16615
	mov	al, byte ptr [si-1]	;@16617
	call	IS_PATH_SEPARATOR	;@1661A
	je	@@2	;@1661D
@@1:	mov	word ptr [si], 5Ch	;@1661F
@@2:	mov	si, LIST_FILE_NAME	;@16623
	pop	ax	;@16626
	cmp	al, 0	;@16627
	jne	@@3	;@16629
	xor	al, al	;@1662B
	jmp	ADD_OPTION_TEXT	;@1662D
@@3:	xor	al, al	;@16630
	jmp	ADD_OPTION_STRING	;@16632
OPT_DJ_TEXT:	push	ax	;@16635
	mov	byte ptr ds:[LIST_FILE_NAME], 0	;@16636
	mov	word ptr ds:[ARG_TEXT_DEST], 379Fh	;@1663B
	call	COPY_ARG_TEXT	;@16641
	pop	ax	;@16644
	or	al, al	;@16645
	je	@@2	;@16647
	cmp	byte ptr ds:[LIST_FILE_NAME], 0	;@16649
	je	OPT_D_EMPTY_RET	;@1664E
	call	PEEK_ARG_CHAR	;@16650
	cmp	al, 3Dh	;@16653
	jne	@@1	;@16655
	call	NEXT_ARG_CHAR	;@16657
	mov	si, EQU_OPEN_TEXT	;@1665A
	mov	di, LIST_FILE_NAME	;@1665D
	call	APPEND_OPTION_TEXT	;@16660
	xor	al, al	;@16663
	mov	si, di	;@16665
	call	FIND_CHAR	;@16667
	mov	word ptr ds:[ARG_TEXT_DEST], si	;@1666A
	call	READ_ARG_TEXT	;@1666E
	mov	si, EQU_CLOSE_TEXT	;@16671
	mov	di, LIST_FILE_NAME	;@16674
	call	APPEND_OPTION_TEXT	;@16677
	jmp	short @@2	;@1667A
@@1:	mov	si, EQU_EMPTY_TEXT	;@1667C
	mov	di, LIST_FILE_NAME	;@1667F
	call	APPEND_OPTION_TEXT	;@16682
@@2:	mov	si, LIST_FILE_NAME	;@16685
	xor	al, al	;@16688
	call	FIND_CHAR	;@1668A
	mov	word ptr [si], 0Dh	;@1668D
	mov	si, LIST_FILE_NAME	;@16691
	mov	al, 1	;@16694
	jmp	ADD_OPTION_TEXT	;@16696
; OPT_D_EMPTY_RET: return: where OPT_DJ_TEXT ends (1664Eh) when /d has no symbol name, adding
; nothing; it follows OPT_DJ_TEXT (formerly OPT_Z_RET).
OPT_D_EMPTY_RET	label	near
@@3:	ret	;@16699

; OPT_W_LEVEL: /w's level or /w-xxx, /w+xxx warning name.
OPT_W_LEVEL:	call	PEEK_ARG_CHAR	;@1669A
	mov	si, NOWARN_TEXT	;@1669D
	cmp	al, 2Dh	;@166A0
	je	@@3	;@166A2
	cmp	al, 2Bh	;@166A4
	je	@@2	;@166A6
	call	IS_ARG_SEPARATOR	;@166A8
	je	@@1	;@166AB
	call	PARSE_ARG_NUMBER	;@166AD
	jb	@@7	;@166B0
	and	ax, ax	;@166B2
	je	@@4	;@166B4
@@1:	add	si, 2	;@166B6
	mov	bx, si	;@166B9
	mov	si, WARN_CLASS_ICG	;@166BB
	mov	cx, 3	;@166BE
	jmp	short OPT_TEXT_COPY	;@166C1
@@2:	add	si, 2	;@166C3
@@3:	push	si	;@166C6
	call	NEXT_ARG_CHAR	;@166C7
	pop	si	;@166CA
@@4:	mov	di, 54h	;@166CB
@@5:	push	si	;@166CE
	call	PEEK_ARG_CHAR	;@166CF
	call	IS_ARG_SEPARATOR	;@166D2
	je	@@6	;@166D5
	call	NEXT_ARG_CHAR	;@166D7
	pop	si	;@166DA
	db	81h, 0FFh, 57h, 0	; cmp di, 57h (the word-immediate form, which TASM would shorten)	;@166DB
	je	@@7	;@166DF
	stosb	;@166E1
	jmp	@@5	;@166E2
@@6:	pop	si	;@166E4
	jmp	short OPT_TEXT_END	;@166E5
@@7:	mov	dx, offset MSG_INVALID_ARGUMENT	;@166E7
	mov	si, OPTION_SWITCH_TEXT	;@166EA
	jmp	ARG_ERROR	;@166ED

; OPT_TEXT_COPY, OPT_TEXT_END: an option's text copied after its prefix, and ended (CR) as option
; text.
OPT_TEXT_COPY:	mov	di, 54h	;@166F0
	rep movsb	;@166F3
	mov	si, bx	;@166F5
; OPT_TEXT_END: the option text at SI ended at DI (CR and a zero) and added as option text of
; kind 1 (ADD_OPTION_TEXT); carry clear.
OPT_TEXT_END:	mov	ax, 0Dh	;@166F7
	stosw	;@166FA
	mov	al, 1	;@166FB
	call	ADD_OPTION_TEXT	;@166FD
	clc	;@16700
	ret	;@16701
SEG4	ends

SEG5	segment para public 'DATA'	; the data segment: TASMX3.ASM
SEG5	ends
	end	start
