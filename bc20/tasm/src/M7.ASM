	.286
	locals
DATA_MODULE	equ	1
	include	DGROUP.INC
CODE0	segment byte public 'CODE'
CODE0	ends
DATA	segment byte public 'DATA'
DATA	ends
BSS	segment byte public 'BSS'
BSS	ends
DGROUP	group	DATA,BSS
	public	DATA_START
	public	STACK_AREA
	extrn	LIST_INIT:far
	extrn	SYMBOLS_INIT:far
	extrn	ALIGN_CHECK_BYTE:near, ALIGN_CHECK_DWORD:near, ALIGN_CHECK_NONE:near
	extrn	ALIGN_CHECK_WORD:near, CONTINUE_MEMBER_WALK:near, DATA_DEBUG_FAR32_PTR:near
	extrn	DATA_DEBUG_FAR_PTR:near, DATA_DEBUG_NEAR32_PTR:near, DATA_DEBUG_NEAR_PTR:near
	extrn	DATA_DEBUG_TYPE:near, DATA_ITEM_DB:near, DATA_ITEM_DD:near, DATA_ITEM_DF:near
	extrn	DATA_ITEM_DQ:near, DATA_ITEM_DT:near, DATA_ITEM_DW:near, DIR_ALIGN:near
	extrn	DIR_ARG:near, DIR_ASSUME:near, DIR_CODESEG:near, DIR_COMM:near, DIR_COMMENT:near
	extrn	DIR_CONST:near, DIR_DATASEG:near, DIR_DB:near, DIR_DD:near, DIR_DISPLAY:near
	extrn	DIR_DOSSEG:near, DIR_DOT_ALPHA:near, DIR_DOT_SEQ:near, DIR_DOT_TFCOND:near
	extrn	DIR_DOT_XALL:near, DIR_DP:near, DIR_DQ:near, DIR_DT:near, DIR_DW:near, DIR_ELSE:near
	extrn	DIR_ELSEIF:near, DIR_ELSEIF1:near, DIR_ELSEIF2:near, DIR_ELSEIFB:near
	extrn	DIR_ELSEIFDEF:near, DIR_ELSEIFDIF:near, DIR_ELSEIFDIFI:near, DIR_ELSEIFE:near
	extrn	DIR_ELSEIFIDN:near, DIR_ELSEIFIDNI:near, DIR_ELSEIFNB:near, DIR_ELSEIFNDEF:near
	extrn	DIR_EMUL:near, DIR_END:near, DIR_ENDIF:near, DIR_ENDM:near, DIR_ENDP:near
	extrn	DIR_ENDS:near, DIR_ERR:near, DIR_ERRIF:near, DIR_ERRIF1:near, DIR_ERRIF2:near
	extrn	DIR_ERRIFB:near, DIR_ERRIFDEF:near, DIR_ERRIFDIF:near, DIR_ERRIFDIFI:near
	extrn	DIR_ERRIFE:near, DIR_ERRIFIDN:near, DIR_ERRIFIDNI:near, DIR_ERRIFNB:near
	extrn	DIR_ERRIFNDEF:near, DIR_EVEN:near, DIR_EVENDATA:near, DIR_EXITM:near, DIR_EXTRN:near
	extrn	DIR_FARDATA:near, DIR_GLOBAL:near, DIR_GROUP:near, DIR_IDEAL:near, DIR_IF:near
	extrn	DIR_IF1:near, DIR_IF2:near, DIR_IFB:near, DIR_IFDEF:near, DIR_IFDIF:near
	extrn	DIR_IFDIFI:near, DIR_IFE:near, DIR_IFIDN:near, DIR_IFIDNI:near, DIR_IFNB:near
	extrn	DIR_IFNDEF:near, DIR_INCLUDE:near, DIR_INCLUDELIB:near, DIR_IRP:near, DIR_IRPC:near
	extrn	DIR_JUMPS:near, DIR_LABEL:near, DIR_LOCAL:near, DIR_LOCALS:near, DIR_MACRO:near
	extrn	DIR_MASM:near, DIR_MASM51:near, DIR_MODEL:near, DIR_MULTERRS:near, DIR_NAME:near
	extrn	DIR_NOEMUL:near, DIR_NOJUMPS:near, DIR_NOLOCALS:near, DIR_NOMASM51:near
	extrn	DIR_NOMULTERRS:near, DIR_NOSMART:near, DIR_NOWARN:near, DIR_ORG:near, DIR_P186:near
	extrn	DIR_P286:near, DIR_P286N:near, DIR_P287:near, DIR_P386:near, DIR_P386N:near
	extrn	DIR_P387:near, DIR_P486:near, DIR_P486N:near, DIR_P8086:near, DIR_P8087:near
	extrn	DIR_PAGE:near, DIR_PCT:near, DIR_PCT_BIN:near, DIR_PCT_CONDS:near, DIR_PCT_CREF:near
	extrn	DIR_PCT_CREFALL:near, DIR_PCT_CREFREF:near, DIR_PCT_CREFUREF:near, DIR_PCT_CTLS:near
	extrn	DIR_PCT_DEPTH:near, DIR_PCT_INCL:near, DIR_PCT_LINUM:near, DIR_PCT_LIST:near
	extrn	DIR_PCT_MACS:near, DIR_PCT_NEWPAGE:near, DIR_PCT_NOCONDS:near, DIR_PCT_NOCREF:near
	extrn	DIR_PCT_NOCTLS:near, DIR_PCT_NOINCL:near, DIR_PCT_NOLIST:near, DIR_PCT_NOMACS:near
	extrn	DIR_PCT_NOSYMS:near, DIR_PCT_NOTOC:near, DIR_PCT_NOTRUNC:near, DIR_PCT_OUT:near
	extrn	DIR_PCT_PAGESIZE:near, DIR_PCT_PCNT:near, DIR_PCT_POPLCTL:near
	extrn	DIR_PCT_PUSHLCTL:near, DIR_PCT_SUBTTL:near, DIR_PCT_SYMS:near, DIR_PCT_TABSIZE:near
	extrn	DIR_PCT_TEXT:near, DIR_PCT_TITLE:near, DIR_PCT_TOC:near, DIR_PCT_TRUNC:near
	extrn	DIR_PNO87:near, DIR_PROC:near, DIR_PUBLIC:near, DIR_PUBLICDLL:near, DIR_PURGE:near
	extrn	DIR_QDEBUG:near, DIR_QUIRKS:near, DIR_RADIX:near, DIR_RECORD:near, DIR_REPT:near
	extrn	DIR_SEGMENT:near, DIR_SMART:near, DIR_STACK:near, DIR_STARTUPCODE:near
	extrn	DIR_STRUC:near, DIR_SUBTTL:near, DIR_TITLE:near, DIR_UDATASEG:near
	extrn	DIR_UFARDATA:near, DIR_UNION:near, DIR_USES:near, DIR_WARN:near
	extrn	EMIT_DUP_DEFAULTS:near, EMIT_STRUC_MEMBER:near, EMIT_UNION_MEMBER:near
	extrn	ENDS_STATEMENT:near, EPILOG_NORMAL:near, EPILOG_ODDFAR:near, EPILOG_ODDNEAR:near
	extrn	EPILOG_WINDOWS:near, ERROR_STRUCT_OVERRIDE:near, HEADING_MACROS:near
	extrn	HEADING_RECORDS:near, HEADING_SEGMENTS:near, HEADING_STRUCTURES:near
	extrn	INIT_ADDRESS:near, INIT_ADDRESS_VALUE:near, INIT_COPY_VALUE:near
	extrn	INIT_DATA_VALUE:near, INIT_RESERVED:near, INIT_DUP_BLOCK:near
	extrn	INIT_DUP_VALUE:near, INIT_UNION_DEFAULT:near, INS_AAA:near, INS_AAD:near
	extrn	INS_AAM:near, INS_AAS:near, INS_ADC:near, INS_ADD:near, INS_AND:near, INS_ARPL:near
	extrn	INS_BOUND:near, INS_BSF:near, INS_BSR:near, INS_BSWAP:near, INS_BT:near
	extrn	INS_BTC:near, INS_BTR:near, INS_BTS:near, INS_CALL:near, INS_CBW:near, INS_CDQ:near
	extrn	INS_CLC:near, INS_CLD:near, INS_CLI:near, INS_CLTS:near, INS_CMC:near, INS_CMP:near
	extrn	INS_CMPS:near, INS_CMPSB:near, INS_CMPSD:near, INS_CMPSW:near, INS_CMPXCHG:near
	extrn	INS_CWD:near, INS_CWDE:near, INS_DAA:near, INS_DAS:near, INS_DEC:near, INS_DIV:near
	extrn	INS_ENTER:near, INS_ENTERD:near, INS_ENTERW:near, INS_ESC:near, INS_F2XM1:near
	extrn	INS_FABS:near, INS_FADD:near, INS_FADDP:near, INS_FBLD:near, INS_FBSTP:near
	extrn	INS_FCHS:near, INS_FCLEX:near, INS_FCOM:near, INS_FCOMP:near, INS_FCOMPP:near
	extrn	INS_FCOS:near, INS_FDECSTP:near, INS_FDISI:near, INS_FDIV:near, INS_FDIVP:near
	extrn	INS_FDIVR:near, INS_FDIVRP:near, INS_FENI:near, INS_FFREE:near, INS_FIADD:near
	extrn	INS_FICOM:near, INS_FICOMP:near, INS_FIDIV:near, INS_FIDIVR:near, INS_FILD:near
	extrn	INS_FIMUL:near, INS_FINCSTP:near, INS_FINIT:near, INS_FIST:near, INS_FISTP:near
	extrn	INS_FISUB:near, INS_FISUBR:near, INS_FLD:near, INS_FLD1:near, INS_FLDCW:near
	extrn	INS_FLDENV:near, INS_FLDL2E:near, INS_FLDL2T:near, INS_FLDLG2:near, INS_FLDLN2:near
	extrn	INS_FLDPI:near, INS_FLDZ:near, INS_FMUL:near, INS_FMULP:near, INS_FNCLEX:near
	extrn	INS_FNDISI:near, INS_FNENI:near, INS_FNINIT:near, INS_FNOP:near, INS_FNSAVE:near
	extrn	INS_FNSTCW:near, INS_FNSTENV:near, INS_FNSTSW:near, INS_FPATAN:near, INS_FPREM:near
	extrn	INS_FPREM1:near, INS_FPTAN:near, INS_FRNDINT:near, INS_FRSTOR:near, INS_FSAVE:near
	extrn	INS_FSCALE:near, INS_FSETPM:near, INS_FSIN:near, INS_FSINCOS:near, INS_FSQRT:near
	extrn	INS_FST:near, INS_FSTCW:near, INS_FSTENV:near, INS_FSTP:near, INS_FSTSW:near
	extrn	INS_FSUB:near, INS_FSUBP:near, INS_FSUBR:near, INS_FSUBRP:near, INS_FTST:near
	extrn	INS_FUCOM:near, INS_FUCOMP:near, INS_FUCOMPP:near, INS_FWAIT:near, INS_FXAM:near
	extrn	INS_FXCH:near, INS_FXTRACT:near, INS_FYL2X:near, INS_FYL2XP1:near, INS_HLT:near
	extrn	INS_IDIV:near, INS_IMUL:near, INS_IN:near, INS_INC:near, INS_INS:near, INS_INSB:near
	extrn	INS_INSD:near, INS_INSW:near, INS_INT:near, INS_INTO:near, INS_INVD:near
	extrn	INS_INVLPG:near, INS_IRET:near, INS_IRETD:near, INS_JA:near, INS_JAE:near
	extrn	INS_JB:near, INS_JBE:near, INS_JCXZ:near, INS_JE:near, INS_JECXZ:near, INS_JG:near
	extrn	INS_JGE:near, INS_JL:near, INS_JLE:near, INS_JMP:near, INS_JNE:near, INS_JNO:near
	extrn	INS_JNP:near, INS_JNS:near, INS_JO:near, INS_JP:near, INS_JS:near, INS_LAHF:near
	extrn	INS_LAR:near, INS_LDS:near, INS_LEA:near, INS_LEAVE:near, INS_LEAVED:near
	extrn	INS_LEAVEW:near, INS_LES:near, INS_LFS:near, INS_LGDT:near, INS_LGS:near
	extrn	INS_LIDT:near, INS_LLDT:near, INS_LMSW:near, INS_LOCK:near, INS_LODS:near
	extrn	INS_LODSB:near, INS_LODSD:near, INS_LODSW:near, INS_LOOP:near, INS_LOOPD:near
	extrn	INS_LOOPDE:near, INS_LOOPDNE:near, INS_LOOPE:near, INS_LOOPNE:near, INS_LOOPW:near
	extrn	INS_LOOPWE:near, INS_LOOPWNE:near, INS_LSL:near, INS_LSS:near, INS_LTR:near
	extrn	INS_MOV:near, INS_MOVS:near, INS_MOVSB:near, INS_MOVSD:near, INS_MOVSW:near
	extrn	INS_MOVSX:near, INS_MOVZX:near, INS_MUL:near, INS_NEG:near, INS_NOP:near
	extrn	INS_NOT:near, INS_OR:near, INS_OUT:near, INS_OUTS:near, INS_OUTSB:near
	extrn	INS_OUTSD:near, INS_OUTSW:near, INS_POP:near, INS_POPA:near, INS_POPAD:near
	extrn	INS_POPF:near, INS_POPFD:near, INS_PUSH:near, INS_PUSHA:near, INS_PUSHAD:near
	extrn	INS_PUSHF:near, INS_PUSHFD:near, INS_RCL:near, INS_RCR:near, INS_REP:near
	extrn	INS_REPNE:near, INS_RET:near, INS_RETCODE:near, INS_RETF:near, INS_RETN:near
	extrn	INS_ROL:near, INS_ROR:near, INS_SAHF:near, INS_SAL:near, INS_SAR:near, INS_SBB:near
	extrn	INS_SCAS:near, INS_SCASB:near, INS_SCASD:near, INS_SCASW:near, INS_SEGCS:near
	extrn	INS_SEGDS:near, INS_SEGES:near, INS_SEGFS:near, INS_SEGGS:near, INS_SEGSS:near
	extrn	INS_SETA:near, INS_SETAE:near, INS_SETB:near, INS_SETBE:near, INS_SETE:near
	extrn	INS_SETG:near, INS_SETGE:near, INS_SETL:near, INS_SETLE:near, INS_SETNE:near
	extrn	INS_SETNO:near, INS_SETNP:near, INS_SETNS:near, INS_SETO:near, INS_SETP:near
	extrn	INS_SETS:near, INS_SGDT:near, INS_SHLD:near, INS_SHR:near, INS_SHRD:near
	extrn	INS_SIDT:near, INS_SLDT:near, INS_SMSW:near, INS_STC:near, INS_STD:near
	extrn	INS_STI:near, INS_STOS:near, INS_STOSB:near, INS_STOSD:near, INS_STOSW:near
	extrn	INS_STR:near, INS_SUB:near, INS_TEST:near, INS_VERR:near, INS_VERW:near
	extrn	INS_WAIT:near, INS_WBINVD:near, INS_XADD:near, INS_XCHG:near, INS_XLAT:near
	extrn	INS_XLATB:near, INS_XOR:near, LEX_BACKSLASH:near, LEX_DOT:near, LEX_END_OF_LINE:near
	extrn	LEX_LETTER_A:near, LEX_LETTER_B:near, LEX_LETTER_C:near, LEX_LETTER_D:near
	extrn	LEX_LETTER_E:near, LEX_LETTER_J:near, LEX_LETTER_M:near, LEX_LETTER_P:near
	extrn	LEX_LETTER_S:near, LEX_NAME:near, LEX_NEXT:near, LEX_NUMBER:near
	extrn	LEX_PUNCTUATION:near, LEX_STRING:near, LEX_UPPER_A:near, LEX_UPPER_B:near
	extrn	LEX_UPPER_C:near, LEX_UPPER_D:near, LEX_UPPER_E:near, LEX_UPPER_J:near
	extrn	LEX_UPPER_M:near, LEX_UPPER_P:near, LEX_UPPER_S:near
	extrn	LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE:near, MEMBER_HAS_DATA:near
	extrn	MEMBER_HAS_NO_DATA:near, MEMBER_SIZE_DATA:near, MEMBER_SIZE_SKIP:near
	extrn	MEMBER_SIZE_DUP:near, MODEL_COMPACT:near, MODEL_FARSTACK:near, MODEL_HUGE:near
	extrn	MODEL_LARGE:near, MODEL_MEDIUM:near, MODEL_NEARSTACK:near, MODEL_SMALL:near
	extrn	MODEL_TCHUGE:near, MODEL_TINY:near, MODEL_TPASCAL:near, NAMED_CATSTR:near
	extrn	NAMED_COLON:near, NAMED_DB:near, NAMED_DD:near, NAMED_DEBUG_FAR32_PTR:near
	extrn	NAMED_DEBUG_FAR_PTR:near, NAMED_DEBUG_NEAR32_PTR:near, NAMED_DEBUG_NEAR_PTR:near
	extrn	NAMED_DEBUG_TYPE:near, NAMED_DP:near, NAMED_DQ:near, NAMED_DT:near, NAMED_DW:near
	extrn	NAMED_ENDP:near, NAMED_EQU:near, NAMED_EQUALS:near, NAMED_GROUP:near
	extrn	NAMED_INSTR:near, NAMED_LABEL:near, NAMED_MACRO:near, NAMED_PROC:near
	extrn	NAMED_RECORD:near, NAMED_SEGMENT:near, NAMED_SIZESTR:near, NAMED_STRUC:near
	extrn	NAMED_SUBSTR:near, NAMED_UNION:near, OP_BRACKET:near, OP_DIV:near, OP_EQ:near
	extrn	OP_GE:near, OP_GT:near, OP_LE:near, OP_LENGTH:near, OP_LT:near, OP_MASK:near
	extrn	OP_MOD:near, OP_MUL:near, OP_NE:near, OP_PAREN:near, OP_SHL:near, OP_SHR:near
	extrn	OP_SIZE:near, OP_WIDTH:near, PROLOG_NORMAL:near, PROLOG_ODDFAR:near
	extrn	PROLOG_ODDNEAR:near, PROLOG_WINDOWS:near, QDEBUG_B:near, QDEBUG_C:near
	extrn	QDEBUG_E:near, QDEBUG_F:near, QDEBUG_L:near, QDEBUG_S:near, RESERVE_1:near
	extrn	RESERVE_10:near, RESERVE_2:near, RESERVE_4:near, RESERVE_6:near, RESERVE_8:near
	extrn	SEGATTR_AT:near, SEGATTR_BYTE:near, SEGATTR_COMMON:near, SEGATTR_DWORD:near
	extrn	SEGATTR_EXECONLY:near, SEGATTR_EXECREAD:near, SEGATTR_MEMORY:near
	extrn	SEGATTR_MEMPAGE:near, SEGATTR_PAGE:near, SEGATTR_PARA:near, SEGATTR_PRIVATE:near
	extrn	SEGATTR_PUBLIC:near, SEGATTR_READONLY:near, SEGATTR_READWRITE:near
	extrn	SEGATTR_STACK:near, SEGATTR_USE16:near, SEGATTR_USE32:near, SEGATTR_VIRTUAL:near
	extrn	SEGATTR_WORD:near, SKIP_INIT_STRUC:near, SKIP_INIT_UNION:near, SKIP_INIT_VALUE:near
	extrn	STACKOPT_FARSTACK:near, STACKOPT_NEARSTACK:near, STOP_MEMBER_WALK:near
	extrn	STREAM_BEGIN_SCOPE:near, STREAM_COMMENT:near, STREAM_COMMENT_END:near
	extrn	STREAM_END_SCOPE:near, STREAM_LINE:near, STREAM_LINE_STEP:near, STREAM_LOCALS:near
	extrn	STREAM_LOCALS_2:near, STREAM_LOCALS_3:near, STRUC_HAS_DATA:near, SYMTAB_ALIAS:near
	extrn	SYMTAB_EXTERN:near, SYMTAB_NEAR:near, SYMTAB_NUMBER:near, SYMTAB_NUMBER_2:near
	extrn	SYMTAB_RECORD_LINE:near, SYMTAB_SEGMENT_LINE:near, SYMTAB_STRUCTURE_LINE:near
	extrn	SYMTAB_TEXT:near, TERM_BRACKET:near, TERM_DIGIT_NAME:near, TERM_EQUALS_VALUE:near
	extrn	TERM_EQU_VALUE:near, TERM_EXTERNAL:near, TERM_LENGTH:near, TERM_MASK:near
	extrn	TERM_NEAR_LABEL:near, TERM_OFFSET:near, TERM_PAREN:near, TERM_RECORD:near
	extrn	TERM_RECORD_FIELD:near, TERM_REGISTER_KIND:near, TERM_SEG:near
	extrn	TERM_SEGMENT_NAME:near, TERM_SEGMENT_OR_GROUP:near, TERM_SIZE:near
	extrn	TERM_STRUCTURE:near, TERM_STRUC_MEMBER:near, TERM_THIS:near, TERM_UNDEFINED:near
	extrn	TERM_WIDTH:near, TYPE_BYTE:near, TYPE_CODEPTR:near, TYPE_DATAPTR:near
	extrn	TYPE_DWORD:near, TYPE_FAR:near, TYPE_NEAR:near, TYPE_PROC:near, TYPE_PWORD:near
	extrn	TYPE_QWORD:near, TYPE_SHORT:near, TYPE_TBYTE:near, TYPE_UNKNOWN:near, TYPE_WORD:near
	extrn	UNARY_HIGH:near, UNARY_LOW:near, UNARY_OFFSET:near, UNARY_SEG:near, UNARY_THIS:near
	extrn	UNARY_TYPE:near, WRITE_NAME_PLUS_OFFSET:near, WRITE_OFFSET_OPERAND:near
	extrn	WRITE_SEGMENT_OPERAND:near

; DATA: TASM's initialized data, from DGROUP:1 (DGROUP:0 is the last byte of code). Every name
; here is a label; DGROUP.INC gives the other modules the same names as equates (M7 sets
; DATA_MODULE, which leaves those out), so their code keeps its plain offsets. Tables that point
; into DGROUP use DGROUP:name, the group offset. Messages are one to a line; in an error message
; 02h n puts message fragment n in (MESSAGE_FRAGMENTS). Keyword lists give each word's length
; (or 80h+1 and a punctuation character) before its letters.
DATA	segment byte public 'DATA'

; DATA_START: the start of DGROUP's initialized data (DGROUP:1; DGROUP:0 is the last byte of code).
; The bytes up to 1Dh are a signature: "$*$*$*", 4, 12h, 5, 2, "TURBOASSEMBLER" (inferred: a version
; stamp, nothing refers to it)
DATA_START	db	0, 0, 0, '$*$*$*', 4, 12h, 5, 2, 'TURBOASSEMBLER', 0	;@15F61
; DGROUP_BASE: DGROUP:0, for offsets in DGROUP written without a fixup (X-DGROUP_BASE).
DGROUP_BASE	equ	DATA_START-1

; EXIT_CODE: The worst error level so far, given to DOS when TASM exits.
EXIT_CODE	db	0	;@15F7D

; ASSEMBLY_FAILED: Set (M1 @147E5) when the assembly of a file stops with a fatal error; unlike
; ASSEMBLY_FATAL it is never cleared, and nothing reads it. Its offset 1Eh is also a source record
; link field, so numeric 1Eh references are not this variable.
ASSEMBLY_FAILED	db	0	;@15F7E

; SOURCE_FILE_COUNT: The number of source files still to assemble from the command line.
SOURCE_FILE_COUNT	db	0, 0	;@15F7F

; LISTING_FILE_COUNT: The number of queued files that asked for a listing file.
LISTING_FILE_COUNT	db	0, 0	;@15F81

; EXT_ASM: the default extension of a source file
EXT_ASM	db	'.ASM', 0	;@15F83

; EXT_OBJ: the default extension of an object file
EXT_OBJ	db	'.OBJ', 0	;@15F88

; EXT_EXE: ".EXE" (inferred: TASM.EXE's own extension, nothing refers to it by its address)
EXT_EXE	db	'.EXE', 0	;@15F8D

; NUL_NAME: "NUL": a listing or cross-reference file of this name is not written
NUL_NAME	db	'NUL', 0	;@15F92

; READING_CONFIG_FILE: Set while TASM.CFG is read, so a missing file is not an error.
READING_CONFIG_FILE	db	0	;@15F96

; STAR_NAME: "*", the default object file name: like the source's
STAR_NAME	db	'*', 0	;@15F97
	db	'.OBJ', 0	;@15F99
	db	'*.XRF', 0	;@15F9E

; EMPTY_TEXT: an empty string: the default listing and cross-reference names
EMPTY_TEXT	db	0	;@15FA4

; EXT_LST: the default extension of a listing file
EXT_LST	db	'.LST', 0	;@15FA5

; EXT_XRF: the default extension of a cross-reference file
EXT_XRF	db	'.XRF', 0	;@15FAA

; NOWARN_TEXT: "NOWARN" and "WARN" (from 51h), padded, for the directive /w-xxx and /w+xxx jam in
NOWARN_TEXT	db	'NOWARN    ', 0	;@15FAF
	db	0	;@15FBA

; WARN_CLASS_ICG: The warning class names the options give: ICG (/w, or /w with a nonzero level:
; OPT_W_LEVEL) and PRO (/p), 3 letters each.
WARN_CLASS_ICG	db	49h, 43h, 47h	;@15FBB

; WARN_CLASS_PRO: The warning class name PRO, 3 letters (/p).
WARN_CLASS_PRO	db	'PRO'	;@15FBE

; DEFAULT_LIST_NAME: "*.LST", the listing name given by /l, or by an empty listing field after a
; comma.
DEFAULT_LIST_NAME	db	'*.LST', 0	;@15FC1

; BANNER_TEXT: the banner, also the listing's page heading
BANNER_TEXT	db	'Turbo Assembler  Version 2.51', 0	;@15FC7

; EQU_OPEN_TEXT: the text /dSYM=VAL jams in: SYM equ <VAL>
EQU_OPEN_TEXT	db	' equ <', 0	;@15FE5

; EQU_CLOSE_TEXT: The text ">".
EQU_CLOSE_TEXT	db	'>', 0	;@15FEC

; EQU_EMPTY_TEXT: the text /dSYM jams in: SYM equ <>
EQU_EMPTY_TEXT	db	' equ <>', 0	;@15FEE

; CONSOLE_FLAGS: Bit 1 when the banner is printed and bit 2 when the file names line is printed.
CONSOLE_FLAGS	dw	0	;@15FF6

; FILES_ASSEMBLED: The count of files assembled for the final totals.
FILES_ASSEMBLED	dw	0	;@15FF8

; TOTAL_ERRORS: The errors of all files added up for the final totals.
TOTAL_ERRORS	dw	0	;@15FFA

; TOTAL_WARNINGS: The warnings of all files added up for the final totals.
TOTAL_WARNINGS	dw	0	;@15FFC

; TOTAL_FATAL_ERRORS: The count of fatal errors for the final totals.
TOTAL_FATAL_ERRORS	dw	0	;@15FFE

; SOURCE_NAME_PTR: Points at the name of the file being assembled, or zero between files.
SOURCE_NAME_PTR	dw	0	;@16000

; COPYRIGHT_TEXT: the second line of the banner
COPYRIGHT_TEXT	db	'  Copyright (c) 1988, 1991 Borland International', 0Dh, 0Ah, 0	;@16002

; MSG_ERROR_OCCURRED: "**Fatal** Error occurred in ", printed by ASSEMBLE_FILE_SETS (M1 @14788) when
; a /d or /i option of the file's set fails; the switch and option letter (OPTION_SWITCH_TEXT),
; the text at LIST_FILE_NAME, ":  " and the fatal message follow. The console messages and totals
; texts follow it.
MSG_ERROR_OCCURRED	db	'**Fatal** Error occurred in ', 0	;@16035

; CRLF_TEXT: A new line (0Dh, 0Ah).
CRLF_TEXT	db	0Dh, 0Ah, 0	;@16052

; TO_TEXT: The text "  to  ".
TO_TEXT	db	'  to  ', 0	;@16055

; ASSEMBLING_FILE_TEXT: The text "Assembling file:   ".
ASSEMBLING_FILE_TEXT	db	'Assembling file:   ', 0	;@1605C

; FILES_ASSEMBLED_TEXT: The text "Files assembled:  ".
FILES_ASSEMBLED_TEXT	db	'Files assembled:  ', 0	;@16070

; FATAL_ERRORS_TEXT: The text "   Fatal errors:  ".
FATAL_ERRORS_TEXT	db	'   Fatal errors:  ', 0	;@16083

; ERRORS_TEXT: The text "   Errors:  ".
ERRORS_TEXT	db	'   Errors:  ', 0	;@16096

; WARNINGS_TEXT: The text "   Warnings:  ".
WARNINGS_TEXT	db	'   Warnings:  ', 0	;@160A3

; ERROR_MESSAGES_TEXT: The text "Error messages:    ".
ERROR_MESSAGES_TEXT	db	'Error messages:    ', 0	;@160B2

; WARNING_MESSAGES_TEXT: A new line, then "Warning messages:  " (before the file's warning count,
; M1 @14863).
WARNING_MESSAGES_TEXT	db	0Dh, 0Ah, 'Warning messages:  ', 0	;@160C6

; PASSES_TEXT: A new line, then "Passes:            " (before the passes made, M1 @14870).
PASSES_TEXT	db	0Dh, 0Ah, 'Passes:            ', 0	;@160DC

; REMAINING_MEMORY_TEXT: A new line, then "Remaining memory:  " (before the free memory, M1
; @14881).
REMAINING_MEMORY_TEXT	db	0Dh, 0Ah, 'Remaining memory:  ', 0	;@160F2

; BYTES_TEXT: The text " bytes".
BYTES_TEXT	db	' bytes', 0Dh, 0Ah, 0	;@16108

; KB_TEXT: The text "k".
KB_TEXT	db	'k', 0Dh, 0Ah, 0	;@16111

; NONE_TEXT: The text "None".
NONE_TEXT	db	'None', 0	;@16115

; COLON_TEXT: The text ":  ".
COLON_TEXT	db	':  ', 0	;@1611A

; FATAL_MESSAGE_TABLE: The fatal error messages indexed by the fatal error number.
FATAL_MESSAGE_TABLE	dw	DGROUP:MSG_FATAL_INTERNAL_UNDEFINED, DGROUP:MSG_FATAL_OUT_OF_MEMORY	;@1611E
	dw	DGROUP:MSG_FATAL_OUT_OF_STRING_SPACE, DGROUP:MSG_FATAL_EMPTY, DGROUP:MSG_FATAL_EMPTY_2
	dw	DGROUP:MSG_FATAL_FILE_WAS_CHANGED_OR, DGROUP:MSG_FATAL_ERROR_WRITING_OBJECT
	dw	DGROUP:MSG_FATAL_ERROR_WRITING_LIST, DGROUP:MSG_FATAL_INTERNAL_UNDEFINED
	dw	DGROUP:MSG_FATAL_TOO_MANY_ERRORS_FOUND, DGROUP:MSG_FATAL_EMPTY_3
	dw	DGROUP:MSG_FATAL_OUT_OF_HASH_SPACE, DGROUP:MSG_FATAL_C, DGROUP:MSG_FATAL_ERROR_WRITING_CROSS
MSG_FATAL_INTERNAL_UNDEFINED	db	'**Fatal** Internal undefined error', 0Dh, 0Ah, 0	;@1613A
MSG_FATAL_OUT_OF_STRING_SPACE	db	'**Fatal** Out of string space', 0Dh, 0Ah, 0	;@1615F
MSG_FATAL_EMPTY	db	0	;@1617F
MSG_FATAL_EMPTY_2	db	0	;@16180
MSG_FATAL_FILE_WAS_CHANGED_OR	db	'**Fatal** File was changed or deleted while assembly in progress', 0Dh, 0Ah, 0	;@16181
MSG_FATAL_ERROR_WRITING_OBJECT	db	'**Fatal** Error writing object file', 0Dh, 0Ah, 0	;@161C4
MSG_FATAL_ERROR_WRITING_LIST	db	'**Fatal** Error writing list file', 0Dh, 0Ah, 0	;@161EA
MSG_FATAL_TOO_MANY_ERRORS_FOUND	db	'**Fatal** Too many errors found', 0Dh, 0Ah	;@1620E
MSG_FATAL_EMPTY_3	db	0	;@1622F
MSG_FATAL_OUT_OF_HASH_SPACE	db	'**Fatal** Out of hash space', 0Dh, 0Ah, 0	;@16230
MSG_FATAL_C	db	'^C', 0Dh, 0Ah, 0	;@1624E
MSG_FATAL_ERROR_WRITING_CROSS	db	'**Fatal** Error writing cross-reference file', 0Dh, 0Ah, 0	;@16253

; MSG_FATAL_OUT_OF_MEMORY: The text "**Fatal** Out of memory".
MSG_FATAL_OUT_OF_MEMORY	db	'**Fatal** Out of memory', 0Dh, 0Ah, 0	;@16282

; ARG_SEPARATORS: the characters that end a command-line argument: blank , ; = + (5), and those that
; end a name in it (from 341h, 10)
ARG_SEPARATORS	db	' ,;=+'	;@1629C

; NAME_END_CHARS: The text "/+;[]|<>=,".
NAME_END_CHARS	db	'/+;[]|<>=,', 0	;@162A1

; LAYOUT_PAGE_HEADINGS: The listing's layouts for SET_BUFFER_WIDTHS and FREE_TEXT_BUFFERS: 6-byte
; entries of a field record's address, its buffer size (a word, to +8), its column width (to +6)
; and the blanks after it (to +4), ended by 0FFFFh. This one: the page heading lines (banner,
; TITLE, SUBTTL, source name).
LAYOUT_PAGE_HEADINGS	dw	3924h	;@162AC
	db	0, 1, 3Ch, 2
	dw	3938h
	db	0, 1, 60h, 0
	dw	3942h
	db	0, 1, 60h, 0
	dw	392Eh
	db	0, 1, 50h, 2
	dw	0FFFFh

; LAYOUT_SOURCE_LINE: The layout of a source line's columns: depth, line number, location, code,
; text, errors.
LAYOUT_SOURCE_LINE	dw	38F2h	;@162C6
	db	6, 0, 1, 1
	dw	LINUM_FIELD
	db	6, 0, 5, 1
; LIST_OFFSET_FIELD_WIDTH (DGROUP:376h) is the byte at +4 of this entry
	dw	3906h
	db	8, 0, 0, 2
	dw	LIST_CODE_FIELD
	db	0, 14h, 15h, 2
; LIST_SOURCE_FIELD_WIDTH (DGROUP:382h) is the byte at +4 of this entry
	dw	LIST_TEXT_FIELD
	db	80h, 2, 0, 0
	dw	LIST_ERROR_FIELD
	db	0, 1, 60h, 0
	dw	0FFFFh

; LAYOUT_SYMBOL_TABLE: The symbol table's layout (%SYMS, LISTING_FLAGS 80h): its type-and-value
; (LIST_CODE_FIELD), name (LIST_TEXT_FIELD) and cross-reference (394Ch) columns.
LAYOUT_SYMBOL_TABLE	dw	LIST_CODE_FIELD	;@162EC
	db	0, 14h, 15h, 2
	dw	LIST_TEXT_FIELD
	db	80h, 2, 60h, 2
	dw	394Ch
	db	0, 4, 0, 1
	dw	0FFFFh

; LAYOUT_ERROR_SUMMARY: the error summary's layout: one text column of the page width.
; ERROR_SUMMARY_WIDTH (DGROUP:3A4h) is the byte at +4 of this entry
LAYOUT_ERROR_SUMMARY	dw	LIST_TEXT_FIELD	;@16300
	db	80h, 2, 60h, 2
	dw	0FFFFh

; FIXUP_MARK_SUFFIXES: the marks the listing puts after code bytes, by LIST_FIXUP_MARK: 16
; length-prefixed strings ("", "r", "so", "sr", "s", "r", "r", "", then with 8 set "", "e", "so",
; "se", "s", "e", "e", "")
FIXUP_MARK_SUFFIXES	db	0, 1, 72h, 2, 73h, 6Fh, 2, 73h, 72h, 1, 73h, 1, 72h, 1, 72h, 0, 0, 1, 65h, 2, 73h, 6Fh, 2, 73h	;@16308
	db	65h, 1, 73h, 1, 65h, 1, 65h, 0

; LAYOUT_SYMTAB_XREF: the symbol table's columns with cross-references (LIST_TABLE_FIELDS)
LAYOUT_SYMTAB_XREF	dw	LIST_TEXT_FIELD	;@16328
	db	4Ch, 2, 20h, 11h
	dw	LIST_CODE_FIELD
	db	90h, 1, 28h, 1Eh
	dw	394Ch
	db	0FFh, 0FFh, 5, 14h

; LAYOUT_SYMTAB_PLAIN: the symbol table's columns without them
LAYOUT_SYMTAB_PLAIN	dw	LIST_TEXT_FIELD	;@1633A
	db	0FAh, 0, 20h, 14h
	dw	LIST_CODE_FIELD
	db	0FFh, 0FFh, 4, 20h

; SYMTAB_SECTIONS: the symbol table's sections, 6 bytes each: the symbol kind, the routine that
; writes the section's heading and the routine that writes each symbol's line
SYMTAB_SECTIONS	dw	2, offset HEADING_MACROS, offset LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE, 3	;@16346
	dw	offset HEADING_STRUCTURES, offset SYMTAB_STRUCTURE_LINE, 0Dh, offset HEADING_RECORDS
	dw	offset SYMTAB_RECORD_LINE, 6, offset HEADING_SEGMENTS, offset SYMTAB_SEGMENT_LINE

; SEGMENT_ALIGN_NAMES: the segment table's alignment names (6, by SEG_ATTR bits 5-7) and then its
; combine names (7, from 40Ah, by bits 2-4)
SEGMENT_ALIGN_NAMES	dw	DGROUP:TXT_AT, DGROUP:TXT_BYTE, DGROUP:TXT_WORD, DGROUP:TXT_PARA, DGROUP:TXT_PAGE	;@1635E
	dw	DGROUP:TXT_DWORD, DGROUP:TXT_NONE, DGROUP:TXT_MEMORY, DGROUP:TXT_PUBLIC, DGROUP:TXT_NONE
	dw	DGROUP:TXT_NONE, DGROUP:TXT_STACK, DGROUP:TXT_COMMON

; SYMTAB_VALUE_WRITERS: the routine that writes a symbol's type and value columns in the symbol
; table, by its kind (zero for kinds that have none)
SYMTAB_VALUE_WRITERS	dw	0, offset SYMTAB_TEXT, 0, 0, 0, 0, 0, 0, offset SYMTAB_NUMBER, offset SYMTAB_EXTERN, 0, 0	;@16378
	dw	offset SYMTAB_NUMBER_2, 0, offset SYMTAB_ALIAS, offset SYMTAB_NEAR, 0

; SYMTAB_TYPE_NAMES: the names of the types in the symbol table, by type code
SYMTAB_TYPE_NAMES	dw	DGROUP:TXT_NOTYPE, DGROUP:TXT_BYTE, DGROUP:TXT_WORD, DGROUP:TXT_DWORD, DGROUP:TXT_QWORD	;@1639A
	dw	DGROUP:TXT_PWORD, DGROUP:TXT_TBYTE, DGROUP:TXT_SHORT, DGROUP:TXT_NEAR, DGROUP:TXT_FAR
	dw	DGROUP:TXT_STRUCT

; PAGE_TEXT: the listing's texts
PAGE_TEXT	db	'Page ', 0	;@163B0
	db	'(More Errors...)', 0
	db	'16  ', 0
	db	'32  ', 0
	db	'    ', 0
TXT_AT	db	' AT ', 0	;@163D6
TXT_PARA	db	'Para   ', 0	;@163DB
TXT_PAGE	db	'Page   ', 0	;@163E3
	db	'Virt   ', 0
TXT_NONE	db	'none    ', 0	;@163F3
TXT_MEMORY	db	'Memory  ', 0	;@163FC
TXT_PUBLIC	db	'Public  ', 0	;@16405
TXT_STACK	db	'Stack   ', 0	;@1640E
TXT_COMMON	db	'Common  ', 0	;@16417
	db	'Group', 0
	db	'Symbol Name', 0
	db	'Macro Name', 0
	db	'Groups & Segments', 0
	db	'Structure Name', 0
	db	'Record Name', 0
	db	'Type   Value', 0
	db	'Type  Offset', 0
	db	'Width Shift', 0
	db	'Bit Size Align  Combine Class', 0
	db	'Cref (defined at #)', 0
	db	'Symbol Table', 0
	db	'Error Summary', 0
	db	'----', 0
	db	'---- Extern ', 0
	db	'Text   ', 0
	db	'Alias  ', 0
	db	'Abs    ', 0
TXT_NOTYPE	db	'NoType ', 0	;@16507
TXT_BYTE	db	'Byte   ', 0	;@1650F
TXT_WORD	db	'Word   ', 0	;@16517
TXT_DWORD	db	'Dword  ', 0	;@1651F
TXT_QWORD	db	'Qword  ', 0	;@16527
TXT_PWORD	db	'Pword  ', 0	;@1652F
TXT_TBYTE	db	'Tbyte  ', 0	;@16537
TXT_SHORT	db	'Short  ', 0	;@1653F

; TXT_NEAR: The text "Near   ".
TXT_NEAR	db	'Near   ', 0	;@16547
TXT_FAR	db	'Far    ', 0	;@1654F
TXT_STRUCT	db	'Struct ', 0, 'Number ', 0	;@16557

; LIST_TEXTS_END: the end of the listing's texts (INIT_DATA_AREAS points here)
LIST_TEXTS_END	db	0	;@16567

; TYPE_SIZE_TABLE: The size in bytes of each type code.
TYPE_SIZE_TABLE	db	0, 1, 2, 4, 8, 6, 0Ah, 1, 2, 4	;@16568

; DEBUG_TYPE_INDEXES: The debug type index of each basic type code.
DEBUG_TYPE_INDEXES	dw	1, 8, 0Ah, 0Ch, 16h, 18h, 17h, 19h, 19h, 1Ah, 1, 8, 0Ah, 0Ch, 16h, 18h, 17h, 1Bh, 1Bh, 1Ch, 1, 8	;@16572
	dw	0Ah, 0Ch, 16h, 18h, 17h, 1Dh, 1Dh, 1Eh

; POWERS_OF_TEN: 10^9 down to 1 as doublewords, for writing a number in decimal.
POWERS_OF_TEN	dw	0CA00h, 3B9Ah, 0E100h, 5F5h, 9680h, 98h, 4240h, 0Fh, 86A0h, 1, 2710h, 0, 3E8h, 0, 64h, 0, 0Ah, 0	;@165AE
	dw	1, 0

; POWERS_OF_16: 16^7 down to 1 as doublewords, for writing a number in hex; the octal (8^10..,
; 696h) and binary (2^31.., 6C2h) tables follow.
POWERS_OF_16	dw	0, 1000h, 0, 100h, 0, 10h, 0, 1, 1000h, 0, 100h, 0, 10h, 0, 1, 0, 0, 4000h, 0, 800h, 0, 100h, 0	;@165D6
	dw	20h, 0, 4, 8000h, 0, 1000h, 0, 200h, 0, 40h, 0, 8, 0, 1, 0, 0, 8000h, 0, 4000h, 0, 2000h, 0
	dw	1000h, 0, 800h, 0, 400h, 0, 200h, 0, 100h, 0, 80h, 0, 40h, 0, 20h, 0, 10h, 0, 8, 0, 4, 0, 2, 0
	dw	1, 8000h, 0, 4000h, 0, 2000h, 0, 1000h, 0, 800h, 0, 400h, 0, 200h, 0, 100h, 0, 80h, 0, 40h, 0
	dw	20h, 0, 10h, 0, 8, 0, 4, 0, 2, 0, 1, 0

; CHAR_CLASSES: the class bits of each character, for XLAT (2: a blank)
CHAR_CLASSES	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2	;@166A2
	db	2, 8, 40h, 8, 80h, 80h, 80h, 40h, 8, 8, 8, 8, 8, 8, 4, 8, 10h, 10h, 10h, 10h, 10h, 10h, 10h, 10h
	db	10h, 10h, 8, 1, 8, 8, 8, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h
	db	80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 8, 0, 8, 8, 80h, 8, 0A0h
	db	0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h
	db	0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 8, 8, 8, 8, 8, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2

; LEX_CHAR_HANDLERS: The lexer's handler for each character, one word per character.
LEX_CHAR_HANDLERS	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT	;@167A2
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_END_OF_LINE, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_PUNCTUATION, offset LEX_STRING
	dw	offset LEX_PUNCTUATION, offset LEX_NAME, offset LEX_NAME, offset LEX_NAME, offset LEX_STRING
	dw	offset LEX_PUNCTUATION, offset LEX_PUNCTUATION, offset LEX_PUNCTUATION, offset LEX_PUNCTUATION
	dw	offset LEX_PUNCTUATION, offset LEX_PUNCTUATION, offset LEX_DOT, offset LEX_PUNCTUATION
	dw	offset LEX_NUMBER, offset LEX_NUMBER, offset LEX_NUMBER, offset LEX_NUMBER, offset LEX_NUMBER
	dw	offset LEX_NUMBER, offset LEX_NUMBER, offset LEX_NUMBER, offset LEX_NUMBER, offset LEX_NUMBER
	dw	offset LEX_PUNCTUATION, offset LEX_END_OF_LINE, offset LEX_PUNCTUATION, offset LEX_PUNCTUATION
	dw	offset LEX_PUNCTUATION, offset LEX_NAME, offset LEX_NAME, offset LEX_UPPER_A, offset LEX_UPPER_B
	dw	offset LEX_UPPER_C, offset LEX_UPPER_D, offset LEX_UPPER_E, offset LEX_NAME, offset LEX_NAME
	dw	offset LEX_NAME, offset LEX_NAME, offset LEX_UPPER_J, offset LEX_NAME, offset LEX_NAME
	dw	offset LEX_UPPER_M, offset LEX_NAME, offset LEX_NAME, offset LEX_UPPER_P, offset LEX_NAME
	dw	offset LEX_NAME, offset LEX_UPPER_S, offset LEX_NAME, offset LEX_NAME, offset LEX_NAME
	dw	offset LEX_NAME, offset LEX_NAME, offset LEX_NAME, offset LEX_NAME, offset LEX_PUNCTUATION
	dw	offset LEX_BACKSLASH, offset LEX_PUNCTUATION, offset LEX_PUNCTUATION, offset LEX_NAME
	dw	offset LEX_PUNCTUATION, offset LEX_LETTER_A, offset LEX_LETTER_B, offset LEX_LETTER_C
	dw	offset LEX_LETTER_D, offset LEX_LETTER_E, offset LEX_NAME, offset LEX_NAME, offset LEX_NAME
	dw	offset LEX_NAME, offset LEX_LETTER_J, offset LEX_NAME, offset LEX_NAME, offset LEX_LETTER_M
	dw	offset LEX_NAME, offset LEX_NAME, offset LEX_LETTER_P, offset LEX_NAME, offset LEX_NAME
	dw	offset LEX_LETTER_S, offset LEX_NAME, offset LEX_NAME, offset LEX_NAME, offset LEX_NAME
	dw	offset LEX_NAME, offset LEX_NAME, offset LEX_NAME, offset LEX_PUNCTUATION
	dw	offset LEX_PUNCTUATION, offset LEX_PUNCTUATION, offset LEX_PUNCTUATION, offset LEX_PUNCTUATION
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT

; NUL_TEXT: The text "NUL".
NUL_TEXT	db	'NUL', 0	;@169A2

; COMMAND_LINE_TEXT: the "file name" of errors in the command line
COMMAND_LINE_TEXT	db	'Command line', 0	;@169A6
	db	0	;@169B3

; MESSAGE_FRAGMENTS: the message fragments, by number (a message writes 02h n to put fragment n in);
; 3 and 4 are the kinds "**Error** " and "*Warning* ", 7 "**Fatal** "
MESSAGE_FRAGMENTS	dw	0, 0, 0, DGROUP:FRAG_ERROR, DGROUP:FRAG_WARNING, 0, 0, DGROUP:FRAG_FATAL, DGROUP:FRAG_ILLEGAL	;@169B4
	dw	DGROUP:FRAG_MISSING, DGROUP:FRAG_NEED, DGROUP:FRAG_EXPECTING, DGROUP:FRAG_REGISTER
	dw	DGROUP:FRAG_INSTRUCTION, DGROUP:FRAG_EXPRESSION

; ERROR_MESSAGES: the message of each error number (CX and 7FFh)
ERROR_MESSAGES	dw	DGROUP:ERR_NEED_RIGHT_PARENTHESIS, DGROUP:ERR_NEED_RIGHT_SQUARE_BRACKET	;@169D2
	dw	DGROUP:ERR_NEED_EXPRESSION, DGROUP:ERR_NEED_POINTER_EXPRESSION, DGROUP:ERR_ILLEGAL_NUMBER
	dw	DGROUP:ERR_NEED_LEFT_PARENTHESIS, DGROUP:ERR_EXTRA_CHARACTERS_ON_LINE
	dw	DGROUP:ERR_MISSING_OR_ILLEGAL_TYPE, DGROUP:ERR_ILLEGAL_INSTRUCTION
	dw	DGROUP:ERR_NEED_RIGHT_ANGLE_BRACKET, DGROUP:ERR_NEED_ADDRESS_OR_REGISTER, DGROUP:ERR_NEED_COLON
	dw	DGROUP:ERR_NEED_STRUCTURE_MEMBER_NAME, DGROUP:ERR_TOO_FEW_OPERANDS_TO
	dw	DGROUP:ERR_MISSING_COMM_ID, DGROUP:ERR_POSITIVE_COUNT_NEEDED, DGROUP:ERR_MISSING_TERM_IN_LIST
	dw	DGROUP:ERR_NEED_FILE_NAME_AFTER, DGROUP:ERR_NEED_STACK_ARGUMENT
	dw	DGROUP:ERR_CANT_MAKE_VARIABLE_PUBLIC, DGROUP:ERR_VALUE_OUT_OF_RANGE
	dw	DGROUP:ERR_EXPECTING_SCALAR_TYPE, DGROUP:ERR_ARGUMENT_TO_OPERATION_OR
	dw	DGROUP:ERR_SYMBOL_ALREADY_DEFINED, DGROUP:ERR_ILLEGAL_IMMEDIATE
	dw	DGROUP:ERR_ILLEGAL_USE_OF_REGISTER, DGROUP:ERR_CANT_CONVERT_TO_POINTER
	dw	DGROUP:ERR_TOO_MANY_REGISTER, DGROUP:ERR_TOO_MANY_REGISTERS_IN
	dw	DGROUP:ERR_ILLEGAL_REGISTER_MULTIPLIER, DGROUP:ERR_ILLEGAL_MEMORY_REFERENCE
	dw	DGROUP:ERR_ILLEGAL_OVERRIDE_REGISTER, DGROUP:ERR_ARGUMENT_NEEDS_TYPE_OVERRIDE
	dw	DGROUP:ERR_ILLEGAL_INDEXING_MODE, DGROUP:ERR_INVALID_OPERAND_S_TO
	dw	DGROUP:ERR_ILLEGAL_USE_OF_CONSTANT, DGROUP:ERR_CANT_LOCATE_FILE
	dw	DGROUP:ERR_LINE_TOO_LONG_TRUNCATING, DGROUP:ERR_UNEXPECTED_END_OF_FILE
	dw	DGROUP:ERR_SYMBOL_IS_NOT_A, DGROUP:ERR_CANT_USE_THIS_OUTSIDE
	dw	DGROUP:ERR_ILLEGAL_LOCAL_SYMBOL_PREFIX, DGROUP:ERR_SYMBOL_ALREADY_DIFFERENT
	dw	DGROUP:ERR_UNDEFINED_SYMBOL, DGROUP:ERR_ARITHMETIC_OVERFLOW
	dw	DGROUP:ERR_ILLEGAL_FORWARD_REFERENCE, DGROUP:ERR_UNMATCHED_ENDS
	dw	DGROUP:ERR_BAD_KEYWORD_IN_SEGMENT, DGROUP:ERR_CODE_OR_DATA_EMISSION
	dw	DGROUP:ERR_CANT_ADDRESS_WITH_CURRENTLY, DGROUP:ERR_FORWARD_REFERENCE_NEEDS
	dw	DGROUP:ERR_RELATIVE_JUMP_OUT_OF, DGROUP:ERR_RECURSIVE_DEFINITION_NOT, DGROUP:ERR_OPEN_SEGMENT
	dw	DGROUP:ERR_OPEN_PROCEDURE, DGROUP:ERR_ELSE_OR_ENDIF_WITHOUT, DGROUP:ERR_OPEN_CONDITIONAL
	dw	DGROUP:ERR_UNMATCHED_ENDP, DGROUP:ERR_ILLEGAL_RADIX, DGROUP:ERR_USER_GENERATED_ERROR
	dw	DGROUP:ERR_CANT_OVERRIDE_ES_SEGMENT, DGROUP:ERR_NEED_REGISTER_IN_EXPRESSION
	dw	DGROUP:ERR_ILLEGAL_USE_OF_SEGMENT, DGROUP:ERR_CONSTANT_TOO_LARGE
	dw	DGROUP:ERR_POINTER_EXPRESSION_NEEDS, DGROUP:ERR_OPERAND_TYPES_DO_NOT
	dw	DGROUP:ERR_EXPECTING_POINTER_TYPE, DGROUP:ERR_ILLEGAL_MACRO_ARGUMENT
	dw	DGROUP:ERR_ILLEGAL_LOCAL_ARGUMENT, DGROUP:ERR_MISSING_MACRO_ID
	dw	DGROUP:ERR_DUPLICATE_DUMMY_ARGUMENT, DGROUP:ERR_MISSING_DUMMY_ARGUMENT
	dw	DGROUP:ERR_MISSING_ARGUMENT_LIST, DGROUP:ERR_DIRECTIVE_NOT_ALLOWED_INSIDE
	dw	DGROUP:ERR_DECLARATION_NEEDS_NAME, DGROUP:ERR_OPEN_STRUCTURE_DEFINITION
	dw	DGROUP:ERR_ID_NOT_MEMBER_OF, DGROUP:ERR_NEED_ANGLE_BRACKETS_FOR, DGROUP:ERR_CANT_USE_MACRO_NAME
	dw	DGROUP:ERR_ONE_NON_NULL_FIELD, DGROUP:ERR_ILLEGAL_OVERRIDE_IN
	dw	DGROUP:ERR_SEGMENT_ATTRIBUTES_ILLEGALLY, DGROUP:ERR_TOO_MANY_INITIAL_VALUES
	dw	DGROUP:ERR_ILLEGAL_ORIGIN_ADDRESS, DGROUP:ERR_CS_NOT_CORRECTLY_ASSUMED
	dw	DGROUP:ERR_CANT_EMULATE_8087, DGROUP:ERR_TOO_MANY_ERRORS_OR, DGROUP:ERR_RECORD_FIELD_TOO_LARGE
	dw	DGROUP:ERR_SYMBOL_HAS_NO_WIDTH, DGROUP:ERR_SEGMENT_ALIGNMENT_NOT_STRICT
	dw	DGROUP:ERR_MISSING_ARGUMENT_SIZE, DGROUP:ERR_INVALID_MODEL_TYPE
	dw	DGROUP:ERR_PASS_DEPENDENT_CONSTRUCTION, DGROUP:ERR_CS_UNREACHABLE_FROM_CURRENT
	dw	DGROUP:ERR_LOCATION_COUNTER_OVERFLOW, DGROUP:ERR_INSTRUCTION_CAN_BE_COMPACTED
	dw	DGROUP:ERR_CS_OVERRIDE_IN_PROTECTED, DGROUP:ERR_UNKNOWN_CHARACTER, DGROUP:ERR_MISSING_END_QUOTE
	dw	DGROUP:ERR_ASSUME_MUST_BE_SEGMENT, DGROUP:ERR_REGISTER_MUST_BE_AL
	dw	DGROUP:ERR_REGISTER_MUST_BE_DX, DGROUP:ERR_ROTATE_COUNT_OUT_OF, DGROUP:ERR_ROTATE_COUNT_MUST_BE
	dw	DGROUP:ERR_ILLEGAL_INSTRUCTION_FOR, DGROUP:ERR_EXPECTING_SEGMENT_OR_GROUP
	dw	DGROUP:ERR_CANT_ADD_RELATIVE_QUANTITIES, DGROUP:ERR_CANT_SUBTRACT_DISSIMILAR
	dw	DGROUP:ERR_EXPECTING_OFFSET_QUANTITY, DGROUP:ERR_EXPECTING_OFFSET_OR_POINTER
	dw	DGROUP:ERR_RELATIVE_QUANTITY_ILLEGAL, DGROUP:ERR_NAME_MUST_COME_FIRST
	dw	DGROUP:ERR_MODEL_MUST_BE_SPECIFIED, DGROUP:ERR_NOT_EXPECTING_GROUP_OR
	dw	DGROUP:ERR_ILLEGAL_WARNING_ID, DGROUP:ERR_ASSUMING_SEGMENT_IS_32, DGROUP:ERR_MISSING_MODULE_NAME
	dw	DGROUP:ERR_EXPRESSION_TOO_COMPLEX, DGROUP:ERR_DIVIDE_BY_0
	dw	DGROUP:ERR_MISSING_OR_ILLEGAL_LANGUAGE, DGROUP:ERR_MAXIMUM_MACRO_EXPANSION_SIZE
	dw	DGROUP:ERR_RESERVED_WORD_USED_AS, DGROUP:ERR_MISSING_TEXT_MACRO, DGROUP:ERR_STRING_TOO_LONG
	dw	DGROUP:ERR_NEED_QUOTED_STRING, DGROUP:ERR_LABELS_CANT_START_WITH
	dw	DGROUP:ERR_USE32_NOT_ALLOWED_WITHOUT, DGROUP:ERR_DIRECTIVE_IGNORED_IN_TURBO
	dw	DGROUP:ERR_CONSTANT_ASSUMED_TO_MEAN, DGROUP:ERR_SEGMENT_NAME_IS_SUPERFLUOUS
	dw	DGROUP:ERR_TOO_MANY_USES_REGISTERS, DGROUP:ERR_MISSING_ARGUMENT_OR
	dw	DGROUP:ERR_MISSING_OPERAND_TRAILING, DGROUP:ERR_USES_HAS_NO_EFFECT
	dw	DGROUP:ERR_ONLY_ONE_STARTUP_SEQUENCE, DGROUP:ERR_ILLEGAL_SEGMENT_ADDRESS
	dw	DGROUP:ERR_NEAR_JUMP_OR_CALL, DGROUP:ERR_TEXT_MACRO_EXPANSION_EXCEEDS
	dw	DGROUP:ERR_GLOBAL_TYPE_DOESNT_MATCH, DGROUP:ERR_MODULE_IS_PASS_DEPENDENT
	dw	DGROUP:ERR_SMART_CODE_GENERATION_MUST, DGROUP:ERR_AUXILIARY_PROCESSOR
	dw	DGROUP:ERR_SYMBOL_REDEFINED_OR_MOVED, DGROUP:ERR_32_BIT_VALUE_TRUNCATED

; ERR_NEED_RIGHT_PARENTHESIS: the error messages; 02h n puts fragment n in
ERR_NEED_RIGHT_PARENTHESIS	db	2, 0Ah, 'right parenthesis', 0	;@16AF2
ERR_NEED_RIGHT_SQUARE_BRACKET	db	2, 0Ah, 'right square bracket', 0	;@16B06
ERR_NEED_EXPRESSION	db	2, 0Ah, 2, 0Eh, 0	;@16B1D
ERR_NEED_POINTER_EXPRESSION	db	2, 0Ah, 'pointer ', 2, 0Eh, 0	;@16B22
ERR_ILLEGAL_NUMBER	db	2, 8, 'number', 0	;@16B2F
ERR_NEED_LEFT_PARENTHESIS	db	2, 0Ah, 'left parenthesis', 0	;@16B38
ERR_EXTRA_CHARACTERS_ON_LINE	db	'Extra characters on line', 0	;@16B4B
ERR_MISSING_OR_ILLEGAL_TYPE	db	2, 9, 'or illegal type specifier', 0	;@16B64
ERR_ILLEGAL_INSTRUCTION	db	2, 8, 2, 0Dh, 0	;@16B80
ERR_NEED_RIGHT_ANGLE_BRACKET	db	2, 0Ah, 'right angle bracket', 0	;@16B85
ERR_NEED_ADDRESS_OR_REGISTER	db	2, 0Ah, 'address or', 2, 0Ch, 0	;@16B9B
ERR_NEED_COLON	db	2, 0Ah, 'colon', 0	;@16BAA
ERR_NEED_STRUCTURE_MEMBER_NAME	db	2, 0Ah, 'structure member name', 0	;@16BB2
ERR_TOO_FEW_OPERANDS_TO	db	'Too few operands to ', 2, 0Dh, 0	;@16BCA
ERR_MISSING_COMM_ID	db	2, 9, 'COMM ID', 0	;@16BE1
ERR_MISSING_TERM_IN_LIST	db	2, 9, 'term in list', 0	;@16BEB
ERR_NEED_FILE_NAME_AFTER	db	2, 0Ah, 'file name after INCLUDE', 0	;@16BFA
ERR_NEED_STACK_ARGUMENT	db	2, 0Ah, 'stack argument', 0	;@16C14
ERR_UNKNOWN_CHARACTER	db	'Unknown character', 0	;@16C25
ERR_MISSING_END_QUOTE	db	2, 9, 'end quote', 0	;@16C37
ERR_MISSING_MODULE_NAME	db	2, 9, 'module name', 0	;@16C43
ERR_CANT_MAKE_VARIABLE_PUBLIC	db	"Can't make variable public", 0	;@16C51
ERR_EXPECTING_SCALAR_TYPE	db	2, 0Bh, 'scalar type', 0	;@16C6C
ERR_ARGUMENT_TO_OPERATION_OR	db	'Argument to operation or ', 2, 0Dh, ' has illegal size', 0	;@16C7A
ERR_ILLEGAL_IMMEDIATE	db	2, 8, 'immediate', 0	;@16CA7
ERR_SYMBOL_ALREADY_DIFFERENT	db	'Symbol already different kind', 0	;@16CB3
ERR_ILLEGAL_USE_OF_REGISTER	db	2, 8, 'use of', 2, 0Ch, 0	;@16CD1
ERR_CANT_CONVERT_TO_POINTER	db	"Can't convert to pointer", 0	;@16CDC
ERR_TOO_MANY_REGISTER	db	'Too many', 2, 0Ch, ' multipliers in ', 2, 0Eh, 0	;@16CF5
ERR_TOO_MANY_REGISTERS_IN	db	'Too many', 2, 0Ch, 's in ', 2, 0Eh, 0	;@16D12
ERR_ILLEGAL_REGISTER_MULTIPLIER	db	2, 8, 'register multiplier', 0	;@16D24
ERR_ILLEGAL_MEMORY_REFERENCE	db	2, 8, 'memory reference', 0	;@16D3A
ERR_ILLEGAL_OVERRIDE_REGISTER	db	2, 8, 'override', 2, 0Ch, 0	;@16D4D
ERR_ARGUMENT_NEEDS_TYPE_OVERRIDE	db	'Argument needs type override', 0	;@16D5A
ERR_ILLEGAL_INDEXING_MODE	db	2, 8, 'indexing mode', 0	;@16D77
ERR_INVALID_OPERAND_S_TO	db	'Invalid operand(s) to ', 2, 0Dh, 0	;@16D87
ERR_ILLEGAL_USE_OF_CONSTANT	db	2, 8, 'use of constant', 0	;@16DA0
ERR_NEED_REGISTER_IN_EXPRESSION	db	2, 0Ah, 'register in ', 2, 0Eh, 0	;@16DB2
ERR_ILLEGAL_USE_OF_SEGMENT	db	2, 8, 'use of segment', 2, 0Ch, 0	;@16DC3
ERR_CONSTANT_TOO_LARGE	db	'Constant too large', 0	;@16DD6
ERR_POINTER_EXPRESSION_NEEDS	db	'Pointer ', 2, 0Eh, ' needs brackets', 0	;@16DE9
ERR_OPERAND_TYPES_DO_NOT	db	'Operand types do not match', 0	;@16E03
ERR_EXPECTING_POINTER_TYPE	db	2, 0Bh, 'pointer type', 0	;@16E1E
ERR_ID_NOT_MEMBER_OF	db	'ID not member of structure', 0	;@16E2D
ERR_ILLEGAL_ORIGIN_ADDRESS	db	2, 8, 'origin address', 0	;@16E48
ERR_SYMBOL_HAS_NO_WIDTH	db	'Symbol has no width or mask', 0	;@16E59
ERR_CANT_LOCATE_FILE	db	"Can't locate file", 0	;@16E75
ERR_LINE_TOO_LONG_TRUNCATING	db	'Line too long - truncating', 0	;@16E87
ERR_UNEXPECTED_END_OF_FILE	db	'Unexpected end of file encountered', 0	;@16EA2
ERR_CANT_USE_THIS_OUTSIDE	db	"Can't use this outside macro", 0	;@16EC5
ERR_ILLEGAL_LOCAL_SYMBOL_PREFIX	db	2, 8, 'local symbol prefix', 0	;@16EE2
ERR_SYMBOL_ALREADY_DEFINED	db	'Sym'	;@16EF8
TXT_BOL_ALREADY_DEFINED	db	'bol already defined elsewhere', 0	;@16EFB
ERR_UNDEFINED_SYMBOL	db	'Undefined symbol', 0	;@16F19
ERR_ARITHMETIC_OVERFLOW	db	'Arithmetic overflow', 0	;@16F2A
ERR_ILLEGAL_FORWARD_REFERENCE	db	2, 8, 'forward reference', 0	;@16F3E
ERR_UNMATCHED_ENDS	db	'Unmatched ENDS', 0	;@16F52
ERR_BAD_KEYWORD_IN_SEGMENT	db	'Bad keyword in SEGMENT statement', 0	;@16F61
ERR_CODE_OR_DATA_EMISSION	db	'Code or data emission to undeclared segment', 0	;@16F82
ERR_CANT_ADDRESS_WITH_CURRENTLY	db	"Can't address with currently ASSUMEd segment", 2, 0Ch, 's', 0	;@16FAE
ERR_FORWARD_REFERENCE_NEEDS	db	'Forward reference needs override', 0	;@16FDE
ERR_RELATIVE_JUMP_OUT_OF	db	'Relative jump out of range', 0	;@16FFF
ERR_RECURSIVE_DEFINITION_NOT	db	'Recursive definition not allowed for EQU', 0	;@1701A
ERR_OPEN_SEGMENT	db	'Open segment', 0	;@17043
ERR_OPEN_PROCEDURE	db	'Open procedure', 0	;@17050
ERR_ELSE_OR_ENDIF_WITHOUT	db	'ELSE or ENDIF without IF', 0	;@1705F
ERR_OPEN_CONDITIONAL	db	'Open conditional', 0	;@17078
ERR_UNMATCHED_ENDP	db	'Unmatched ENDP', 0	;@17089
ERR_ILLEGAL_RADIX	db	2, 8, 'radix', 0	;@17098
ERR_USER_GENERATED_ERROR	db	'User generated error', 0	;@170A0
ERR_CANT_OVERRIDE_ES_SEGMENT	db	"Can't override ES segment", 0	;@170B5
ERR_ILLEGAL_MACRO_ARGUMENT	db	2, 8, 'macro argument', 0	;@170CF
ERR_ILLEGAL_LOCAL_ARGUMENT	db	2, 8, 'local argument', 0	;@170E0
ERR_MISSING_MACRO_ID	db	2, 9, 'macro ID', 0	;@170F1
ERR_DUPLICATE_DUMMY_ARGUMENT	db	'Duplicate dummy argument', 0	;@170FC
ERR_MISSING_DUMMY_ARGUMENT	db	2, 9, 'dummy argument', 0	;@17115
ERR_MISSING_ARGUMENT_LIST	db	2, 9, 'argument list', 0	;@17126
ERR_DIRECTIVE_NOT_ALLOWED_INSIDE	db	'Directive not allowed inside structure definition', 0	;@17136
ERR_DECLARATION_NEEDS_NAME	db	'Declaration needs name', 0	;@17168
ERR_OPEN_STRUCTURE_DEFINITION	db	'Open structure definition', 0	;@1717F
ERR_NEED_ANGLE_BRACKETS_FOR	db	2, 0Ah, 'angle brackets for structure fill', 0	;@17199
ERR_CANT_USE_MACRO_NAME	db	"Can't use macro name in ", 2, 0Eh, 0	;@171BD
ERR_ONE_NON_NULL_FIELD	db	'One non-null field allowed per union expansion', 0	;@171D8
ERR_ILLEGAL_OVERRIDE_IN	db	2, 8, 'override in structure', 0	;@17207
ERR_SEGMENT_ATTRIBUTES_ILLEGALLY	db	'Segment attributes illegally redefined', 0	;@1721F
ERR_CS_NOT_CORRECTLY_ASSUMED	db	'CS not correctly assumed', 0	;@17246
ERR_CANT_EMULATE_8087	db	"Can't emulate 8087 ", 2, 0Dh, 0	;@1725F
ERR_TOO_MANY_ERRORS_OR	db	'Too many errors or warnings', 0	;@17275
ERR_RECORD_FIELD_TOO_LARGE	db	'Record field too large', 0	;@17291
ERR_SEGMENT_ALIGNMENT_NOT_STRICT	db	'Segment alignment not strict enough', 0	;@172A8
ERR_MISSING_ARGUMENT_SIZE	db	2, 9, 'argument size variable', 0	;@172CC
ERR_INVALID_MODEL_TYPE	db	'Invalid model type', 0	;@172E5
ERR_PASS_DEPENDENT_CONSTRUCTION	db	'Pass-dependent construction encountered', 0	;@172F8
ERR_CS_UNREACHABLE_FROM_CURRENT	db	'CS unreachable from current segment', 0	;@17320
ERR_LOCATION_COUNTER_OVERFLOW	db	'Location counter overflow', 0	;@17344
ERR_INSTRUCTION_CAN_BE_COMPACTED	db	'Instruction can be compacted with override', 0	;@1735E
ERR_CS_OVERRIDE_IN_PROTECTED	db	'CS override in protected mode', 0	;@17389
ERR_POSITIVE_COUNT_NEEDED	db	'Positive count needed', 0	;@173A7
ERR_VALUE_OUT_OF_RANGE	db	'Value out of range', 0	;@173BD
ERR_SYMBOL_IS_NOT_A	db	'Symbol is not a segment or already part of group', 0	;@173D0
ERR_TOO_MANY_INITIAL_VALUES	db	'Too many initial values', 0	;@17401
ERR_ASSUME_MUST_BE_SEGMENT	db	'ASSUME must be segment', 2, 0Ch, 0	;@17419
ERR_REGISTER_MUST_BE_AL	db	'Register must be AL or AX', 0	;@17432
ERR_REGISTER_MUST_BE_DX	db	'Register must be DX', 0	;@1744C
ERR_ROTATE_COUNT_OUT_OF	db	'Rotate count out of range', 0	;@17460
ERR_ROTATE_COUNT_MUST_BE	db	'Rotate count must be constant or CL', 0	;@1747A
ERR_ILLEGAL_INSTRUCTION_FOR	db	2, 8, 2, 0Dh, ' for currently selected processor(s)', 0	;@1749E
ERR_EXPECTING_SEGMENT_OR_GROUP	db	2, 0Bh, 'segment or group quantity', 0	;@174C7
ERR_CANT_ADD_RELATIVE_QUANTITIES	db	"Can't add relative quantities", 0	;@174E3
ERR_CANT_SUBTRACT_DISSIMILAR	db	"Can't subtract dissimilar relative quantities", 0	;@17501
ERR_EXPECTING_OFFSET_QUANTITY	db	2, 0Bh, 'offset quantity', 0	;@1752F
ERR_EXPECTING_OFFSET_OR_POINTER	db	2, 0Bh, 'offset or pointer quantity', 0	;@17541
ERR_RELATIVE_QUANTITY_ILLEGAL	db	'Relative quantity illegal', 0	;@1755E
ERR_NAME_MUST_COME_FIRST	db	'Name must come first', 0	;@17578
ERR_MODEL_MUST_BE_SPECIFIED	db	'Model must be specified first', 0	;@1758D
ERR_NOT_EXPECTING_GROUP_OR	db	'Not expecting group or segment quantity', 0	;@175AB
ERR_ILLEGAL_WARNING_ID	db	2, 8, 'warning ID', 0	;@175D3
ERR_ASSUMING_SEGMENT_IS_32	db	'Assuming segment is 32-bit', 0	;@175E0
ERR_EXPRESSION_TOO_COMPLEX	db	'Expression too complex', 0	;@175FB
ERR_DIVIDE_BY_0	db	'Divide by 0', 0	;@17612
ERR_MISSING_OR_ILLEGAL_LANGUAGE	db	2, 9, 'or illegal language ID', 0	;@1761E
ERR_MAXIMUM_MACRO_EXPANSION_SIZE	db	'Maximum macro expansion size exceeded', 0	;@17637
ERR_RESERVED_WORD_USED_AS	db	'Reserved word used as symbol', 0	;@1765D
ERR_MISSING_TEXT_MACRO	db	2, 9, 'text macro', 0	;@1767A
ERR_STRING_TOO_LONG	db	'String too long', 0	;@17687
ERR_NEED_QUOTED_STRING	db	2, 0Ah, 'quoted string', 0	;@17697
ERR_LABELS_CANT_START_WITH	db	"Labels can't start with numeric characters", 0	;@176A7
ERR_USE32_NOT_ALLOWED_WITHOUT	db	'USE32 not allowed without .386', 0	;@176D2
ERR_DIRECTIVE_IGNORED_IN_TURBO	db	'Directive ignored in Turbo Pascal model', 0	;@176F1
ERR_CONSTANT_ASSUMED_TO_MEAN	db	'[Constant] assumed to mean immediate constant', 0	;@17719
ERR_SEGMENT_NAME_IS_SUPERFLUOUS	db	'Segment name is superfluous', 0	;@17747
ERR_TOO_MANY_USES_REGISTERS	db	'Too many USES', 2, 0Ch, 's', 0	;@17763
ERR_MISSING_ARGUMENT_OR	db	2, 9, 'argument or <', 0	;@17774
ERR_MISSING_OPERAND_TRAILING	db	2, 9, 'operand - trailing ? assumed', 0	;@17784
ERR_USES_HAS_NO_EFFECT	db	'USES has no effect without language', 0	;@177A3
ERR_ONLY_ONE_STARTUP_SEQUENCE	db	'Only one startup sequence allowed', 0	;@177C7
ERR_ILLEGAL_SEGMENT_ADDRESS	db	2, 8, 'segment address', 0	;@177E9
ERR_NEAR_JUMP_OR_CALL	db	'Near jump or call to different CS', 0	;@177FB
ERR_TEXT_MACRO_EXPANSION_EXCEEDS	db	'Text macro expansion exceeds maximum line length', 0	;@1781D
ERR_GLOBAL_TYPE_DOESNT_MATCH	db	"Global type doesn't match symbol type", 0	;@1784E
ERR_MODULE_IS_PASS_DEPENDENT	db	'Module is pass dependent - compatibility pass was done', 0	;@17874
ERR_SMART_CODE_GENERATION_MUST	db	'Smart code generation must be enabled', 0	;@178AB
ERR_AUXILIARY_PROCESSOR	db	'Auxiliary processor incompatible with main processor', 0	;@178D1
ERR_SYMBOL_REDEFINED_OR_MOVED	db	'Symbol redefined or moved between passes', 0	;@17906
ERR_32_BIT_VALUE_TRUNCATED	db	'32-bit value truncated to 16 bits', 0	;@1792F
FRAG_ERROR	db	'**Error** ', 0	;@17951
FRAG_WARNING	db	'*Warning* ', 0	;@1795C
FRAG_FATAL	db	'**Fatal** ', 0	;@17967
FRAG_ILLEGAL	db	'Illegal ', 0	;@17972
FRAG_MISSING	db	'Missing ', 0	;@1797B
FRAG_NEED	db	'Need ', 0	;@17984
FRAG_EXPECTING	db	'Expecting ', 0	;@1798A
FRAG_REGISTER	db	' register', 0	;@17995
FRAG_INSTRUCTION	db	'instruction', 0	;@1799F
FRAG_EXPRESSION	db	'expression', 0	;@179AB

; WARNING_PREFIX: the prefixes of error lines: fragments 4, 3 and 7
WARNING_PREFIX	db	2, 4, 0	;@179B6

; ERROR_PREFIX: Fragment 3, "**Error** ", as a message (02h, 3).
ERROR_PREFIX	db	2, 3, 0	;@179B9

; FATAL_PREFIX: Fragment 7, "**Fatal** ", as a message (02h, 7).
FATAL_PREFIX	db	2, 7, 0	;@179BC

; COLON_SPACE_TEXT: The text ": ".
COLON_SPACE_TEXT	db	': ', 0	;@179BF

; BY_TEXT: The text " by ".
BY_TEXT	db	' by ', 0	;@179C2

; H_BYTES_TEXT: The text "h bytes".
H_BYTES_TEXT	db	'h bytes', 0	;@179C7
	db	0	;@179CF

; DEBUG_STREAM_HANDLERS: the writer of each kind of debug stream entry (object items of kind 5),
; by the entry's first byte (WRITE_DEBUG_STREAMS, M4 @131A8): ?DEBUG C comment bytes and their
; end, line numbers, scope begin and end (PROC/ENDP, ?DEBUG B/E), and three kinds of local symbol
; records. After it (DGROUP:1A82h, @179E2) are 14 unlabeled bytes, the table OBJ_WRITE_FIXUP
; and OBJ_WRITE_MODEND read with XLAT by an object item's kind.
DEBUG_STREAM_HANDLERS	dw	offset STREAM_COMMENT, offset STREAM_COMMENT_END, offset STREAM_LINE, offset STREAM_LINE_STEP	;@179D0
	dw	offset STREAM_BEGIN_SCOPE, offset STREAM_END_SCOPE, offset STREAM_LOCALS, offset STREAM_LOCALS_2
	dw	offset STREAM_LOCALS_3
	dw	0, 0, 0, 0, 0, 1, 202h	;@179E2

; COMPILE_PARAM_TEXTS: Address and length pairs of the compile parameter texts.
COMPILE_PARAM_TEXTS	dw	DGROUP:COMPILE_PARAM_1, 4, DGROUP:COMPILE_PARAM_2, 5, DGROUP:COMPILE_PARAM_3, 5	;@179F0
	dw	DGROUP:COMPILE_PARAM_4, 7, DGROUP:COMPILE_PARAM_5, 7, DGROUP:COMPILE_PARAM_6, 7
	dw	DGROUP:COMPILE_PARAM_7, 7

; COMPILE_PARAM_1..7: the bodies of the seven COMENT E3h records (Turbo Debugger type definitions
; of the types 18h to 1Eh) WRITE_COMPILE_PARAMS writes after the EAh record: no name, a size word,
; the type byte (2Ah, 24h, 23h) and any operands
COMPILE_PARAM_1	db	0, 6, 0, 2Ah	;@17A0C
COMPILE_PARAM_2	db	0, 0, 0, 24h, 0	;@17A10
COMPILE_PARAM_3	db	0, 0, 0, 24h, 1	;@17A15
COMPILE_PARAM_4	db	0, 0, 0, 23h, 0, 0, 0	;@17A1A
COMPILE_PARAM_5	db	0, 0, 0, 23h, 0, 4, 0	;@17A21
COMPILE_PARAM_6	db	0, 0, 0, 23h, 0, 1, 0	;@17A28
COMPILE_PARAM_7	db	0, 0, 0, 23h, 0, 5, 0	;@17A2F

; FIXUP_LOCATION_TYPES: The fixup location type and frame codes by kind of fixup (CL): three
; tables of 20h words, the first when DH is 2, the second otherwise, the third otherwise with /op
; (OPTION_FLAGS 100h) (NOTE_FIXUP_ITEMS, M6 @03899).
FIXUP_LOCATION_TYPES	dw	0, 44h, 248h, 4Ch, 48h, 40h, 50h, 0, 0, 4, 208h, 0Ch, 8, 0, 10h, 0, 0, 54h, 248h, 4Ch, 48h, 40h	;@17A36
	dw	50h, 0, 0, 4, 208h, 0Ch, 8, 0, 10h, 0, 0, 45h, 448h, 4Dh, 48h, 40h, 50h, 0, 0, 5, 408h, 0Dh, 8
	dw	0, 10h, 0, 0, 55h, 448h, 4Dh, 48h, 40h, 50h, 0, 0, 5, 408h, 0Dh, 8, 0, 10h, 0, 0, 54h, 448h, 58h
	dw	48h, 40h, 50h, 0, 0, 14h, 408h, 18h, 8, 0, 10h, 0, 0, 54h, 448h, 58h, 48h, 40h, 50h, 0, 0, 14h
	dw	408h, 18h, 8, 0, 10h, 0

; FLOAT_POWERS: Powers of five as 10-byte reals by repeated squaring: 5^-1, 5^-2, 5^-4 .. 5^-4096
; (13), then 5^1 .. 5^8192 (14, at 1C18h); with the decimal exponent also added to the binary one
; they scale by 10^n.
FLOAT_POWERS	db	0CDh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0FCh, 3Fh	;@17AF6
	db	0Bh, 0D7h, 0A3h, 70h, 3Dh, 0Ah, 0D7h, 0A3h, 0FAh, 3Fh
	db	2Ch, 65h, 19h, 0E2h, 58h, 17h, 0B7h, 0D1h, 0F5h, 3Fh
	db	0FDh, 0CEh, 61h, 84h, 11h, 77h, 0CCh, 0ABh, 0ECh, 3Fh
	db	5Ch, 0E1h, 4Dh, 0C4h, 0BEh, 94h, 95h, 0E6h, 0D9h, 3Fh
	db	0BAh, 94h, 39h, 45h, 0ADh, 1Eh, 0B1h, 0CFh, 0B4h, 3Fh
	db	0A5h, 0E9h, 39h, 0A5h, 27h, 0EAh, 7Fh, 0A8h, 6Ah, 3Fh
	db	0A1h, 0E4h, 0BCh, 64h, 7Ch, 46h, 0D0h, 0DDh, 0D5h, 3Eh
	db	3Ah, 19h, 7Ah, 63h, 25h, 43h, 31h, 0C0h, 0ACh, 3Dh
	db	1Ch, 0D2h, 23h, 0DBh, 32h, 0EEh, 49h, 90h, 5Ah, 3Bh
	db	0BEh, 0C0h, 57h, 0DAh, 0A5h, 82h, 0A6h, 0A2h, 0B5h, 36h
	db	0E4h, 2Dh, 36h, 34h, 4Fh, 53h, 0AEh, 0CEh, 6Bh, 2Dh
	db	0DEh, 9Fh, 0CEh, 0D2h, 0C8h, 4, 0DDh, 0A6h, 0D8h, 1Ah
	db	0, 0, 0, 0, 0, 0, 0, 0A0h, 1, 40h
	db	0, 0, 0, 0, 0, 0, 0, 0C8h, 3, 40h
	db	0, 0, 0, 0, 0, 0, 40h, 9Ch, 8, 40h
	db	0, 0, 0, 0, 0, 20h, 0BCh, 0BEh, 11h, 40h
	db	0, 0, 0, 4, 0BFh, 0C9h, 1Bh, 8Eh, 24h, 40h
	db	9Eh, 0B5h, 70h, 2Bh, 0A8h, 0ADh, 0C5h, 9Dh, 49h, 40h
	db	0D5h, 0A6h, 0CFh, 0FFh, 49h, 1Fh, 78h, 0C2h, 93h, 40h
	db	0E0h, 8Ch, 0E9h, 80h, 0C9h, 47h, 0BAh, 93h, 28h, 41h
	db	8Eh, 0DEh, 0F9h, 9Dh, 0FBh, 0EBh, 7Eh, 0AAh, 51h, 42h
	db	0C7h, 91h, 0Eh, 0A6h, 0AEh, 0A0h, 19h, 0E3h, 0A3h, 44h
	db	17h, 0Ch, 75h, 81h, 86h, 75h, 76h, 0C9h, 48h, 49h
	db	0E5h, 5Dh, 3Dh, 0C5h, 5Dh, 3Bh, 8Bh, 9Eh, 92h, 52h
	db	9Bh, 97h, 20h, 8Ah, 2, 52h, 60h, 0C4h, 25h, 65h
	db	1Ah, 21h, 0AFh, 7Fh, 0D1h, 0A1h, 0A3h, 96h, 4Ch, 8Ah

; DOT_TYPE_NAME: ".TYPE", length first
DOT_TYPE_NAME	db	5, '.TYPE', 0	;@17C04

; SIZE_CODES_BY_TYPE: The size code for a type given as its size in bytes (0 to 10: BYTE 1, WORD
; 2, DWORD 4, PWORD 6, QWORD 8, TBYTE 10; 0 for other sizes), read by SIZE_FROM_TYPE (M6 @0A5D0);
; NEAR and FAR (-1, -2) use SIZE_CODES_SPECIAL.
SIZE_CODES_BY_TYPE	db	0, 1, 2, 0, 3, 0, 5, 0, 4, 0, 6	;@17C0B

; SIZE_CODES_SPECIAL: The size code for the special negative type values.
SIZE_CODES_SPECIAL	db	8, 9	;@17C16

; TYPE_NAME_VALUES: The value of each type name symbol as a term (TYPE_NAMES, indexed from
; FIRST_TYPE_SYMBOL by TERM_REGISTER_KIND and TERM_UNDEFINED): BYTE 1, WORD 2, DWORD 4, QWORD 8,
; PWORD 6, FWORD 6, TBYTE 10, NEAR 0FFFFh, FAR 0FFFEh, ? 0 (formerly REGISTER_VALUES).
TYPE_NAME_VALUES	dw	1, 2, 4, 8, 6, 6, 0Ah, 0FFFFh, 0FFFEh, 0	;@17C18

; MOV_SPECIAL_OPCODES: The 0F opcodes MOV uses for control, debug and test registers.
MOV_SPECIAL_OPCODES	dw	2000h, 2010h, 2018h, 2100h, 2108h, 2110h, 2118h, 2130h, 2138h, 2418h, 2420h, 2428h, 2430h, 2438h	;@17C2C

; SEGMENT_PREFIXES: the segment override prefix of each segment register: ES CS SS DS FS GS
SEGMENT_PREFIXES	db	26h, 2Eh, 36h, 3Eh, 64h, 65h	;@17C48

; FPU_SEG_FIXUPS_1: The first emulator fixup for each segment override of an FPU instruction.
FPU_SEG_FIXUPS_1	db	'VVTVXVRV', 0, 0, 0, 0	;@17C4E

; FPU_SEG_FIXUPS_2: The second emulator fixup for each segment override of an FPU instruction.
FPU_SEG_FIXUPS_2	db	0, 0, '`VbV^V', 0, 0, 0, 0	;@17C5A

; ADDR_REG_CODES: By register number AX..DI: SI 0, DI 1, BP 2, BX 3 (80h: not allowed), for XLAT;
; one register's r/m is its code XOR 4.
ADDR_REG_CODES	db	80h, 80h, 80h, 3, 80h, 2, 0, 1	;@17C66

; ADDR_RM_CODES: By index code*4 + base code: the pair's r/m XOR 4 (80h: not allowed), for XLAT.
ADDR_RM_CODES	db	80h, 80h, 6, 4, 80h, 80h, 7, 5, 6, 7, 80h, 80h, 4, 5, 80h, 80h	;@17C6E

; OPERAND_TEXT_HANDLERS: The writer of an operand's listing text by its kind.
OPERAND_TEXT_HANDLERS	dw	offset WRITE_OFFSET_OPERAND, offset WRITE_OFFSET_OPERAND, offset WRITE_SEGMENT_OPERAND	;@17C7E
	dw	offset WRITE_SEGMENT_OPERAND, offset WRITE_NAME_PLUS_OFFSET, offset WRITE_OFFSET_OPERAND
	dw	offset WRITE_OFFSET_OPERAND

; TERM_KIND_HANDLERS: The term handler for each kind of symbol.
TERM_KIND_HANDLERS	dw	offset TERM_UNDEFINED, offset TERM_REGISTER_KIND, offset TERM_REGISTER_KIND	;@17C8C
	dw	offset TERM_STRUCTURE, offset TERM_STRUC_MEMBER, offset TERM_SEGMENT_OR_GROUP
	dw	offset TERM_SEGMENT_OR_GROUP, offset TERM_REGISTER_KIND, offset TERM_EQUALS_VALUE
	dw	offset TERM_EXTERNAL, offset TERM_RECORD_FIELD, offset TERM_DIGIT_NAME, offset TERM_EQU_VALUE
	dw	offset TERM_RECORD, offset TERM_REGISTER_KIND, offset TERM_NEAR_LABEL, offset TERM_SEGMENT_NAME

; PROCBEGIN_NAME: The names of the source records the generated lines are read from: PROCBEGIN
; (entry code), PROCEND (exit code), STARTUP (STARTUPCODE), END (END @Startup).
PROCBEGIN_NAME	db	'PROCBEGIN'	;@17CAE

; PROCEND_NAME: "PROCEND", 7 letters: the exit code's source name.
PROCEND_NAME	db	'PROCEND'	;@17CB7

; STARTUP_NAME: "STARTUP", 7 letters: STARTUPCODE's.
STARTUP_NAME	db	'STARTUP'	;@17CBE

; END_NAME: "END", 3 letters: END @Startup's.
END_NAME	db	'END'	;@17CC5

; TXT_PUSH_BP: the lines of the entry and exit code and of STARTUPCODE that TASM queues as source
; text
TXT_PUSH_BP	db	9, 'PUSH', 9, 'BP', 0Dh	;@17CC8
TXT_MOV_BP_SP	db	9, 'MOV', 9, 'BP,SP', 0Dh	;@17CD1
TXT_PUSH_DS	db	9, 'PUSH', 9, 'DS', 0Dh	;@17CDC
TXT_POP_AX	db	9, 'POP', 9, 'AX', 0Dh	;@17CE5
TXT_XCHG_AX_AX	db	9, 'XCHG', 9, 'AX,AX', 0Dh	;@17CED
TXT_INC_BP	db	9, 'INC', 9, 'BP', 0Dh	;@17CF9
TXT_MOV_DS_AX	db	9, 'MOV', 9, 'DS,AX', 0Dh	;@17D01
TXT_SUB_BP_2	db	9, 'SUB', 9, 'BP,2', 0Dh	;@17D0C
TXT_POP_DS	db	9, 'POP', 9, 'DS', 0Dh	;@17D16
TXT_DEC_BP	db	9, 'DEC', 9, 'BP', 0Dh	;@17D1E
	db	9, 'SUB', 9, 'SP,'

; PROLOG_SUB_SP_VALUE: The hex digits of "SUB SP,0000h" in the entry code, filled in by
; PUT_HEX_WORD.
PROLOG_SUB_SP_VALUE	db	'0000h', 0Dh	;@17D2E
	db	9, 'ENTERW', 9

; PROLOG_ENTERW_VALUE: The hex digits of "ENTERW 0000h,0", filled in by PUT_HEX_WORD.
PROLOG_ENTERW_VALUE	db	'0000h,0', 0Dh	;@17D3C
	db	9, 'PUSH', 9, 0
	db	9, 'POP', 9, 0

; TXT_MOV_SP_BP: The text " MOV SP,BP".
TXT_MOV_SP_BP	db	9, 'MOV', 9, 'SP,BP', 0Dh	;@17D51

; TXT_POP_BP: The line "POP BP" (tab separated, ended by 0Dh) of the exit code; the same bytes go
; on with the line LEAVEW (DGROUP:1E04h, EPILOG_FRAME for 186 or later code, MODE_FLAGS 2) and
; "RET" plus a tab (1E0Ch, EPILOG_RET), whose operand is EPILOG_RET_VALUE.
TXT_POP_BP	db	9, 'POP', 9, 'BP', 0Dh, 9, 'LEAVEW', 0Dh, 9, 'RET', 9	;@17D5C

; EPILOG_RET_VALUE: The hex digits of "RET 0000h", filled in by PUT_HEX_WORD.
EPILOG_RET_VALUE	db	'0000h', 0Dh	;@17D71
TXT_ORG_100H	db	9, 'ORG', 9, '100h', 0Dh	;@17D77
	db	9, 'END @Startup', 0Dh
TXT_STARTUP	db	'@Startup:', 0Dh	;@17D8F
TXT_MOV_DX_DATA	db	9, 'MOV', 9, 'DX,@data', 0Dh	;@17D99
TXT_MOV_DS_DX	db	9, 'MOV', 9, 'DS,DX', 0Dh	;@17DA7
TXT_MOV_BX_SS	db	9, 'MOV', 9, 'BX,SS', 0Dh	;@17DB2
TXT_SUB_BX_DX	db	9, 'SUB', 9, 'BX,DX', 0Dh	;@17DBD
TXT_SHL_BX_1	db	9, 'SHL', 9, 'BX,1', 0Dh	;@17DC8
TXT_SHL_BX_4	db	9, 'SHL', 9, 'BX,4', 0Dh	;@17DD2
TXT_CLI	db	9, 'CLI', 0Dh	;@17DDC
TXT_MOV_SS_DX	db	9, 'MOV', 9, 'SS,DX', 0Dh	;@17DE1
TXT_ADD_SP_BX	db	9, 'ADD', 9, 'SP,BX', 0Dh	;@17DEC
TXT_STI	db	9, 'STI', 0Dh	;@17DF7

; PROLOG_FRAME_LINES: the line lists QUEUE_TEXT_LINES takes, each ended by 0: PUSH BP, MOV BP,SP
; (PROLOG_FRAME)
PROLOG_FRAME_LINES	dw	DGROUP:TXT_PUSH_BP, DGROUP:TXT_MOV_BP_SP, 0	;@17DFC

; PROLOG_WINDOWS_LINES: the Windows entry code (PROLOG_WINDOWS)
PROLOG_WINDOWS_LINES	dw	DGROUP:TXT_PUSH_DS, DGROUP:TXT_POP_AX, DGROUP:TXT_XCHG_AX_AX, DGROUP:TXT_INC_BP	;@17E02
	dw	DGROUP:TXT_PUSH_BP, DGROUP:TXT_MOV_BP_SP, DGROUP:TXT_PUSH_DS, DGROUP:TXT_MOV_DS_AX, 0

; PROLOG_INC_BP_LINES: INC BP, then the frame (PROLOG_INC_BP: the odd far entry codes)
PROLOG_INC_BP_LINES	dw	DGROUP:TXT_INC_BP, DGROUP:TXT_PUSH_BP, DGROUP:TXT_MOV_BP_SP, 0	;@17E14

; EPILOG_LOCALS_LINES: SUB BP,2 and MOV SP,BP: the start of a far WINDOWS procedure's exit when it
; has locals (EPILOG_WINDOWS).
EPILOG_LOCALS_LINES	dw	DGROUP:TXT_SUB_BP_2, DGROUP:TXT_MOV_SP_BP, 0	;@17E1C

; EPILOG_WINDOWS_LINES: The Windows exit code.
EPILOG_WINDOWS_LINES	dw	DGROUP:TXT_POP_DS, DGROUP:TXT_POP_BP, DGROUP:TXT_DEC_BP, 0	;@17E22

; STARTUP_TINY_LINES: STARTUPCODE in the tiny model: ORG 100h first (MODEL_AND_LANGUAGE 4)
STARTUP_TINY_LINES	dw	DGROUP:TXT_ORG_100H	;@17E2A

; STARTUP_LABEL_LINES: STARTUPCODE with only the label (MODEL_AND_LANGUAGE 80h)
STARTUP_LABEL_LINES	dw	DGROUP:TXT_STARTUP, 0	;@17E2C

; STARTUP_DS_LINES: STARTUPCODE: the label, DS loaded with @data
STARTUP_DS_LINES	dw	DGROUP:TXT_STARTUP, DGROUP:TXT_MOV_DX_DATA, DGROUP:TXT_MOV_DS_DX, 0	;@17E30

; STARTUP_SS_LINES: STARTUPCODE: SS made DGROUP (8086: four SHL BX,1)
STARTUP_SS_LINES	dw	DGROUP:TXT_MOV_BX_SS, DGROUP:TXT_SUB_BX_DX, DGROUP:TXT_SHL_BX_1, DGROUP:TXT_SHL_BX_1	;@17E38
	dw	DGROUP:TXT_SHL_BX_1, DGROUP:TXT_SHL_BX_1, DGROUP:TXT_CLI, DGROUP:TXT_MOV_SS_DX
	dw	DGROUP:TXT_ADD_SP_BX, DGROUP:TXT_STI, 0

; STARTUP_SS_286_LINES: the same with SHL BX,4 (MODE_FLAGS 2: 186 or later instructions)
STARTUP_SS_286_LINES	dw	DGROUP:TXT_MOV_BX_SS, DGROUP:TXT_SUB_BX_DX, DGROUP:TXT_SHL_BX_4, DGROUP:TXT_MOV_SS_DX	;@17E4E
	dw	DGROUP:TXT_ADD_SP_BX, 0

; PROLOG_HANDLERS: The entry code handler for each prolog type.
PROLOG_HANDLERS	dw	offset PROLOG_NORMAL, offset PROLOG_WINDOWS, offset PROLOG_ODDNEAR, offset PROLOG_ODDFAR	;@17E5A

; EPILOG_HANDLERS: The exit code handler for each prolog type.
EPILOG_HANDLERS	dw	offset EPILOG_NORMAL, offset EPILOG_WINDOWS, offset EPILOG_ODDNEAR, offset EPILOG_ODDFAR	;@17E62

; MEMBER_CHAIN_HANDLERS: The handlers of the words EXPR_MEMBER_CHAIN takes at the start of a term
; (the 6 keywords from KW_LBRACKET): "[" and "(" (also the index parts after a term), LENGTH,
; SIZE, MASK and WIDTH; any other token goes to EXPR_TERM. "." members do not go through it.
MEMBER_CHAIN_HANDLERS	dw	offset OP_BRACKET, offset OP_PAREN, offset OP_LENGTH, offset OP_SIZE, offset OP_MASK	;@17E6A
	dw	offset OP_WIDTH

; UNARY_OP_HANDLERS: The handler of each unary operator.
UNARY_OP_HANDLERS	dw	offset UNARY_TYPE, offset UNARY_HIGH, offset UNARY_LOW, offset UNARY_OFFSET, offset UNARY_SEG	;@17E76
	dw	offset UNARY_THIS

; TERM_OP_HANDLERS: The handler of each keyword operator in a term.
TERM_OP_HANDLERS	dw	offset TERM_OFFSET, offset TERM_SEG, offset TERM_THIS, offset TERM_BRACKET, offset TERM_PAREN	;@17E82
	dw	offset TERM_LENGTH, offset TERM_SIZE, offset TERM_MASK, offset TERM_WIDTH

; MUL_OP_HANDLERS: The handler of each multiplying operator.
MUL_OP_HANDLERS	dw	offset OP_MUL, offset OP_DIV, offset OP_MOD, offset OP_SHL, offset OP_SHR	;@17E94

; RELATIONAL_OP_HANDLERS: The handler of each relational operator.
RELATIONAL_OP_HANDLERS	dw	offset OP_EQ, offset OP_NE, offset OP_LT, offset OP_LE, offset OP_GT, offset OP_GE	;@17E9E

; TYPE_PREFIX_HANDLERS: The handler of each type keyword before an operand.
TYPE_PREFIX_HANDLERS	dw	offset TYPE_UNKNOWN, offset TYPE_BYTE, offset TYPE_WORD, offset TYPE_DWORD, offset TYPE_QWORD	;@17EAA
	dw	offset TYPE_PWORD, offset TYPE_PWORD, offset TYPE_TBYTE, offset TYPE_SHORT, offset TYPE_NEAR
	dw	offset TYPE_FAR, offset TYPE_PROC, offset TYPE_DATAPTR, offset TYPE_CODEPTR

; DATA_ITEM_HANDLERS: The routine that assembles one value of each data size, DB to DT, by the type
; code less 21h.
DATA_ITEM_HANDLERS	dw	offset DATA_ITEM_DB, offset DATA_ITEM_DW, offset DATA_ITEM_DD, offset DATA_ITEM_DQ	;@17EC6
	dw	offset DATA_ITEM_DF, offset DATA_ITEM_DT

; DATA_RESERVE_HANDLERS: The routine that reserves one uninitialized item of each data size, DB to
; DT, by the type code less 21h.
DATA_RESERVE_HANDLERS	dw	offset RESERVE_1, offset RESERVE_2, offset RESERVE_4, offset RESERVE_8, offset RESERVE_6	;@17ED2
	dw	offset RESERVE_10

; INIT_VALUE_HANDLERS: The data value routine for a structure member of each size 0 to 10,
; ERROR_STRUCT_OVERRIDE for sizes no data item has.
INIT_VALUE_HANDLERS	dw	offset ERROR_STRUCT_OVERRIDE, offset DATA_ITEM_DB, offset DATA_ITEM_DW	;@17EDE
	dw	offset ERROR_STRUCT_OVERRIDE, offset DATA_ITEM_DD, offset ERROR_STRUCT_OVERRIDE
	dw	offset DATA_ITEM_DF, offset ERROR_STRUCT_OVERRIDE, offset DATA_ITEM_DQ
	dw	offset ERROR_STRUCT_OVERRIDE, offset DATA_ITEM_DT

; DATA_VALUE_HANDLERS: Tables of handlers, five words each: at 1F94h the debug type routine of
; each pointer kind of data (DATA_VALUE_KIND; DATA_ITEM_DEBUG_TYPE); then FOR_EACH_MEMBER's
; routine tables by entry kind (DUP block, data bytes, reserved room, fixup, nested data list):
; 1F9Eh initialize from a "<...>" list, 1FA8h a DUP block given a value, 1FB2h sizes, 1FBCh and
; 1FC6h defaults, 1FD0h and 1FDAh pass an initializer over, 1FE4h holds data; and at 1FEEh the
; word 20h (a blank, INIT_DATA_DEFAULT).
DATA_VALUE_HANDLERS	dw	offset DATA_DEBUG_TYPE, offset DATA_DEBUG_NEAR_PTR, offset DATA_DEBUG_FAR_PTR	;@17EF4
	dw	offset DATA_DEBUG_NEAR32_PTR, offset DATA_DEBUG_FAR32_PTR, offset INIT_DUP_BLOCK
	dw	offset INIT_COPY_VALUE, offset INIT_RESERVED, offset INIT_ADDRESS, offset INIT_UNION_DEFAULT
	dw	offset INIT_DUP_VALUE, offset INIT_DATA_VALUE, offset INIT_DATA_VALUE
	dw	offset INIT_ADDRESS_VALUE, offset STOP_MEMBER_WALK, offset MEMBER_SIZE_DUP
	dw	offset MEMBER_SIZE_DATA, offset MEMBER_SIZE_DATA, offset MEMBER_SIZE_SKIP
	dw	offset STOP_MEMBER_WALK, offset EMIT_DUP_DEFAULTS, offset INIT_COPY_VALUE
	dw	offset INIT_RESERVED, offset INIT_ADDRESS, offset STOP_MEMBER_WALK, offset EMIT_STRUC_MEMBER
	dw	offset INIT_COPY_VALUE, offset INIT_RESERVED, offset INIT_ADDRESS, offset EMIT_UNION_MEMBER
	dw	offset SKIP_INIT_VALUE, offset SKIP_INIT_VALUE, offset SKIP_INIT_VALUE
	dw	offset INIT_ADDRESS_VALUE, offset STOP_MEMBER_WALK, offset SKIP_INIT_STRUC
	dw	offset CONTINUE_MEMBER_WALK, offset CONTINUE_MEMBER_WALK, offset CONTINUE_MEMBER_WALK
	dw	offset SKIP_INIT_UNION, offset STRUC_HAS_DATA, offset MEMBER_HAS_DATA, offset MEMBER_HAS_NO_DATA
	dw	offset MEMBER_HAS_DATA, offset STRUC_HAS_DATA
	dw	20h	;@17F4E

; ALIGN_CHECK_HANDLERS: The alignment check for each segment alignment.
ALIGN_CHECK_HANDLERS	dw	offset ALIGN_CHECK_NONE, offset ALIGN_CHECK_BYTE, offset ALIGN_CHECK_WORD	;@17F50
	dw	offset ALIGN_CHECK_DWORD, offset ALIGN_CHECK_DWORD

; FRAME_ITEM_HANDLERS: The debug type of an ARG or LOCAL item (DEFINE_FRAME_ITEM, M6 @0ED5C) by
; its pointer kind (ITEM_PTR_KIND): the plain type, or a near, far, near 32-bit or far 48-bit
; pointer to ITEM_PTR_TARGET_TYPE; each handler returns the type index in BX.
FRAME_ITEM_HANDLERS	dw	offset NAMED_DEBUG_TYPE, offset NAMED_DEBUG_NEAR_PTR, offset NAMED_DEBUG_FAR_PTR	;@17F5A
	dw	offset NAMED_DEBUG_NEAR32_PTR, offset NAMED_DEBUG_FAR32_PTR

; WARNING_CLASS_BITS: The bit of each warning class name.
WARNING_CLASS_BITS	dw	1, 4, 8, 10h, 40h, 100h, 200h, 400h, 800h, 1000h, 2000h, 4000h, 8000h, 2, 20h, 80h	;@17F64

; SEGMENT_ATTR_HANDLERS: The handler of each SEGMENT attribute.
SEGMENT_ATTR_HANDLERS	dw	offset SEGATTR_BYTE, offset SEGATTR_WORD, offset SEGATTR_DWORD, offset SEGATTR_PARA	;@17F84
	dw	offset SEGATTR_PAGE, offset SEGATTR_PRIVATE, offset SEGATTR_PUBLIC, offset SEGATTR_STACK
	dw	offset SEGATTR_COMMON, offset SEGATTR_MEMORY, offset SEGATTR_AT, offset SEGATTR_USE16
	dw	offset SEGATTR_USE32, offset SEGATTR_VIRTUAL, offset SEGATTR_MEMPAGE, offset SEGATTR_READONLY
	dw	offset SEGATTR_EXECONLY, offset SEGATTR_EXECREAD, offset SEGATTR_READWRITE

; QDEBUG_HANDLERS: The handler of each ?DEBUG directive word.
QDEBUG_HANDLERS	dw	offset QDEBUG_C, offset QDEBUG_B, offset QDEBUG_E, offset QDEBUG_L, offset QDEBUG_S	;@17FAA
	dw	offset QDEBUG_F

; MODEL_WORD_HANDLERS: The handler of each MODEL model and stack option.
MODEL_WORD_HANDLERS	dw	offset MODEL_FARSTACK, offset MODEL_NEARSTACK, offset MODEL_TINY, offset MODEL_SMALL	;@17FB6
	dw	offset MODEL_MEDIUM, offset MODEL_COMPACT, offset MODEL_LARGE, offset MODEL_HUGE
	dw	offset MODEL_TCHUGE, offset MODEL_TPASCAL

; MODEL_STACKOPT_HANDLERS: The handlers of the stack option (FARSTACK, NEARSTACK) that MODEL takes
; after its language field (MODEL_DGROUP, M6 @0CA9A): STACKOPT_FARSTACK and STACKOPT_NEARSTACK set
; or clear RADIX_AND_STACK_FLAGS 40h, then MODEL_ASSUMES (formerly MODEL_DGROUP_HANDLERS).
MODEL_STACKOPT_HANDLERS	dw	offset STACKOPT_FARSTACK, offset STACKOPT_NEARSTACK	;@17FCA

; LANGUAGE_CODES: The language code bits for each language name.
LANGUAGE_CODES	db	'P000', 0, 10h	;@17FCE

; CALLPROC_NAME: "CALLPROC", and the lines of the extended CALL TASM queues as source text
CALLPROC_NAME	db	'CALLPROC'	;@17FD4

; CALL_TEXT: The text " CALL ".
CALL_TEXT	db	9, 'CALL', 9, 0	;@17FDC

; PUSH_TEXT: The text " PUSH ".
PUSH_TEXT	db	9, 'PUSH', 9, 0	;@17FE3

; ADD_SP_TEXT: The text " ADD SP,0000h".
ADD_SP_TEXT	db	9, 'ADD', 9, 'SP,'	;@17FEA

; ADD_SP_VALUE: The hex digits of "ADD SP,0000h" after an extended CALL, filled in by PUT_HEX_WORD.
ADD_SP_VALUE	db	'0000h', 0Dh	;@17FF2

; INIT_DATA_AREAS: Pairs of far pointers to areas ASSEMBLE_INIT gives to the heap
; (MEMORY_PARAGRAPHS): with INIT_MEMORY_FLAGS bit 0 (no listing for this or any later file) the
; listing's tables and texts and the listing code (LIST_INIT..SYMBOLS_INIT); with bit 1 (the last
; source file) the keyword lists (2568h..36A2h) once loaded. The offsets are written as
; differences from DGROUP_BASE, which need no fixup, or as numbers
INIT_DATA_AREAS	dw	LAYOUT_PAGE_HEADINGS-DGROUP_BASE, DGROUP, LIST_TEXTS_END-DGROUP_BASE, DGROUP	;@17FF8
	dd	LIST_INIT, SYMBOLS_INIT
	dw	2568h, DGROUP, 36A2h, DGROUP	; STATEMENT_KEYWORDS, COMMAND_TAIL_PTR (forward references: a label here would move the fixups after it)

; DATE_EQU_TEXT: the predefined equates, as source lines
DATE_EQU_TEXT	db	'??date equ "'	;@18010

; DATE_TEXT: The first two-digit field of ??date in the country's date order (month for the USA
; order).
DATE_TEXT	db	'mm'	;@1801C

; DATE_EQU_SEPARATOR1: First date separator character in the ??date equate text, from the country
; settings.
DATE_EQU_SEPARATOR1	db	'/'	;@1801E

; DATE_EQU_FIELD2: Second two digit field of the ??date equate text, in the country's date order.
DATE_EQU_FIELD2	db	'dd'	;@1801F

; DATE_EQU_SEPARATOR2: Second date separator character in the ??date equate text.
DATE_EQU_SEPARATOR2	db	'/'	;@18021

; DATE_EQU_FIELD3: Third two digit field of the ??date equate text, in the country's date order.
DATE_EQU_FIELD3	db	'yy"', 0Dh	;@18022

; TIME_EQU_TEXT: The text "??time equ "hh:mm:ss"".
TIME_EQU_TEXT	db	'??time equ "'	;@18026

; TIME_EQU_HOURS: Hours digits of the ??time equate text.
TIME_EQU_HOURS	db	'hh'	;@18032

; TIME_EQU_SEPARATOR1: First time separator character in the ??time equate text.
TIME_EQU_SEPARATOR1	db	':'	;@18034

; TIME_EQU_MINUTES: Minutes digits of the ??time equate text.
TIME_EQU_MINUTES	db	'mm'	;@18035

; TIME_EQU_SEPARATOR2: Second time separator character in the ??time equate text.
TIME_EQU_SEPARATOR2	db	':'	;@18037

; TIME_EQU_SECONDS: Seconds digits of the ??time equate text.
TIME_EQU_SECONDS	db	'ss"', 0Dh	;@18038

; FILENAME_EQU_TEXT: The text "??filename equ "nnnnnnnn"".
FILENAME_EQU_TEXT	db	'??filename equ "'	;@1803C

; FILENAME_EQU_NAME: The 8 characters of the ??filename equate's value, filled in with the module
; name.
FILENAME_EQU_NAME	db	'nnnnnnnn"', 0Dh	;@1804C

; VERSION_EQU_TEXT: The text "??version equ xx*256+yy".
VERSION_EQU_TEXT	db	'??version equ '	;@18056

; VERSION_EQU_MAJOR: Major version digits (the xx of xx*256+yy) in the ??version equate text.
VERSION_EQU_MAJOR	db	'xx*256+'	;@18064

; VERSION_EQU_MINOR: Minor version digits (the yy of xx*256+yy) in the ??version equate text.
VERSION_EQU_MINOR	db	'yy', 0Dh	;@1806B

; CPU_EQU_VALUE_TEXT: The text of @Cpu's value ("0101H" at first), written by SET_CPU_EQUATE with
; PUT_HEX_WORD_2.
CPU_EQU_VALUE_TEXT	db	'0101H', 0	;@1806E

; NAMED_STATEMENT_TABLE: Jump table of handlers for statements whose name comes first, such as name
; EQU and name SIZESTR.
NAMED_STATEMENT_TABLE	dw	offset NAMED_SIZESTR, offset NAMED_CATSTR, offset NAMED_SUBSTR, offset NAMED_INSTR	;@18074
	dw	offset NAMED_COLON, offset NAMED_EQUALS, offset NAMED_DB, offset NAMED_DW, offset NAMED_DD
	dw	offset NAMED_EQU, offset NAMED_DQ, offset NAMED_DP, offset NAMED_DP, offset NAMED_DT
	dw	offset NAMED_PROC, offset NAMED_ENDP, offset NAMED_LABEL, offset NAMED_SEGMENT
	dw	offset ENDS_STATEMENT, offset NAMED_GROUP, offset NAMED_MACRO, offset NAMED_STRUC
	dw	offset NAMED_RECORD, offset NAMED_UNION

; STATEMENT_HANDLER_TABLE: Jump table of directive and instruction handlers indexed by keyword
; number.
STATEMENT_HANDLER_TABLE	dw	offset DIR_COMMENT, offset DIR_ERR, offset DIR_ERRIF, offset DIR_ERRIFE, offset DIR_ERRIF1	;@180A4
	dw	offset DIR_ERRIF2, offset DIR_ERRIFB, offset DIR_ERRIFDEF, offset DIR_ERRIFDIF
	dw	offset DIR_ERRIFIDN, offset DIR_ERRIFNB, offset DIR_ERRIFNDEF, offset DIR_ERRIFDIFI
	dw	offset DIR_ERRIFIDNI, offset DIR_PCT_OUT, offset DIR_TITLE, offset DIR_SUBTTL, offset DIR_PCT
	dw	offset DIR_IF, offset DIR_IFE, offset DIR_IF1, offset DIR_IF2, offset DIR_IFB, offset DIR_IFDEF
	dw	offset DIR_IFDIF, offset DIR_IFIDN, offset DIR_IFNB, offset DIR_IFNDEF, offset DIR_IFDIFI
	dw	offset DIR_IFIDNI, offset DIR_ELSEIF, offset DIR_ELSEIFE, offset DIR_ELSEIF1, offset DIR_ELSEIF2
	dw	offset DIR_ELSEIFB, offset DIR_ELSEIFDEF, offset DIR_ELSEIFDIF, offset DIR_ELSEIFIDN
	dw	offset DIR_ELSEIFNB, offset DIR_ELSEIFNDEF, offset DIR_ELSEIFDIFI, offset DIR_ELSEIFIDNI
	dw	offset DIR_INCLUDE, offset DIR_INCLUDELIB, offset DIR_NAME, offset DIR_EXTRN, offset DIR_PUBLIC
	dw	offset DIR_COMM, offset DIR_GLOBAL, offset DIR_PUBLICDLL, offset DIR_DB, offset DIR_DW
	dw	offset DIR_DD, offset DIR_DQ, offset DIR_DP, offset DIR_DP, offset DIR_DT, offset INS_ADD
	dw	offset INS_OR, offset INS_ADC, offset INS_SBB, offset INS_AND, offset INS_SUB, offset INS_XOR
	dw	offset INS_CMP, offset INS_XCHG, offset INS_TEST, offset INS_MOV, offset INS_ESC, offset INS_JMP
	dw	offset INS_CALL, offset INS_INT, offset INS_INC, offset INS_DEC, offset INS_PUSH, offset INS_POP
	dw	offset INS_AAD, offset INS_AAM, offset INS_IN, offset INS_OUT, offset INS_LEA, offset INS_LDS
	dw	offset INS_LES, offset INS_DIV, offset INS_MUL, offset INS_IDIV, offset INS_IMUL, offset INS_NEG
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
	dw	offset INS_RETF, offset INS_RETCODE, offset INS_JA, offset INS_JA, offset INS_JAE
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
	dw	offset INS_INVD, offset INS_WBINVD, offset INS_INVLPG, offset INS_BT, offset INS_BTC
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
	dw	offset INS_JECXZ, offset INS_ENTERW, offset INS_ENTERD, offset INS_LEAVEW, offset INS_LEAVED
	dw	offset INS_BSWAP, offset INS_XADD, offset INS_CMPXCHG, offset DIR_QDEBUG, offset DIR_LOCAL
	dw	offset DIR_ARG, offset DIR_USES, offset DIR_ASSUME, offset DIR_ALIGN, offset DIR_DISPLAY
	dw	offset DIR_DOSSEG, offset DIR_MODEL, offset DIR_CODESEG, offset DIR_STACK, offset DIR_CONST
	dw	offset DIR_DATASEG, offset DIR_UDATASEG, offset DIR_FARDATA, offset DIR_UFARDATA
	dw	offset DIR_STARTUPCODE, offset DIR_EVEN, offset DIR_EVENDATA, offset DIR_EXITM, offset DIR_ENDM
	dw	offset DIR_ERR, offset DIR_ERRIF, offset DIR_ERRIFE, offset DIR_ERRIF1, offset DIR_ERRIF2
	dw	offset DIR_ERRIFB, offset DIR_ERRIFDEF, offset DIR_ERRIFDIF, offset DIR_ERRIFIDN
	dw	offset DIR_ERRIFNB, offset DIR_ERRIFNDEF, offset DIR_ERRIFDIFI, offset DIR_ERRIFIDNI
	dw	offset DIR_ELSE, offset DIR_ENDIF, offset DIR_ORG, offset DIR_RADIX, offset DIR_P8086
	dw	offset DIR_P186, offset DIR_P286N, offset DIR_P286, offset DIR_P386N, offset DIR_P386
	dw	offset DIR_P486N, offset DIR_P486, offset DIR_PNO87, offset DIR_P8087, offset DIR_P287
	dw	offset DIR_P387, offset DIR_MULTERRS, offset DIR_NOMULTERRS, offset DIR_WARN, offset DIR_NOWARN
	dw	offset DIR_MASM51, offset DIR_NOMASM51, offset DIR_EMUL, offset DIR_NOEMUL, offset DIR_IDEAL
	dw	offset DIR_MASM, offset DIR_QUIRKS, offset DIR_JUMPS, offset DIR_NOJUMPS, offset DIR_SMART
	dw	offset DIR_NOSMART, offset DIR_LOCALS, offset DIR_NOLOCALS, offset DIR_MACRO, offset DIR_REPT
	dw	offset DIR_IRP, offset DIR_IRPC, offset DIR_PURGE, offset DIR_STRUC, offset DIR_UNION
	dw	offset DIR_RECORD, offset DIR_SEGMENT, offset DIR_ENDS, offset DIR_PROC, offset DIR_ENDP
	dw	offset DIR_LABEL, offset DIR_GROUP, offset DIR_END, offset DIR_PCT_TABSIZE, offset DIR_PCT_CREF
	dw	offset DIR_PCT_LIST, offset DIR_PCT_NOCREF, offset DIR_PCT_NOLIST, offset DIR_PCT_MACS
	dw	offset DIR_PCT_CONDS, offset DIR_PCT_NOMACS, offset DIR_PCT_NOCONDS, offset DIR_PCT_INCL
	dw	offset DIR_PCT_NOINCL, offset DIR_PCT_CREFALL, offset DIR_PCT_CREFREF, offset DIR_PCT_CREFUREF
	dw	offset DIR_PCT_TOC, offset DIR_PCT_NOTOC, offset DIR_PCT_SYMS, offset DIR_PCT_NOSYMS
	dw	offset DIR_PCT_CTLS, offset DIR_PCT_NOCTLS, offset DIR_PCT_TRUNC, offset DIR_PCT_NOTRUNC
	dw	offset DIR_PCT_PUSHLCTL, offset DIR_PCT_POPLCTL, offset DIR_PCT_NEWPAGE, offset DIR_PCT_PAGESIZE
	dw	offset DIR_PCT_TITLE, offset DIR_PCT_SUBTTL, offset DIR_PCT_DEPTH, offset DIR_PCT_LINUM
	dw	offset DIR_PCT_PCNT, offset DIR_PCT_BIN, offset DIR_PCT_TEXT, offset DIR_P8086, offset DIR_P186
	dw	offset DIR_P286N, offset DIR_P286, offset DIR_P286N, offset DIR_P386N, offset DIR_P386
	dw	offset DIR_P386N, offset DIR_P486N, offset DIR_P486, offset DIR_P486N, offset DIR_P8087
	dw	offset DIR_P287, offset DIR_P387, offset DIR_PAGE, offset DIR_PCT_LIST, offset DIR_PCT_NOLIST
	dw	offset DIR_PCT_CREF, offset DIR_PCT_NOCREF, offset DIR_PCT_MACS, offset DIR_DOT_XALL
	dw	offset DIR_PCT_NOMACS, offset DIR_PCT_CONDS, offset DIR_PCT_NOCONDS, offset DIR_DOT_TFCOND
	dw	offset DIR_RADIX, offset DIR_MODEL, offset DIR_STACK, offset DIR_CODESEG, offset DIR_DATASEG
	dw	offset DIR_UDATASEG, offset DIR_FARDATA, offset DIR_UFARDATA, offset DIR_STARTUPCODE
	dw	offset DIR_CONST, offset DIR_DOT_ALPHA, offset DIR_DOT_SEQ

; STATEMENT_KEYWORDS: the keywords, each its length (or 80h and one character) then its letters, as
; LOAD_KEYWORDS reads them: first the 212h statement words, in the order of STATEMENT_HANDLER_TABLE
STATEMENT_KEYWORDS	db	7, 'COMMENT', 4, '.ERR', 6, '.ERRNZ', 5, '.ERRE', 5, '.ERR1', 5, '.ERR2', 5, '.ERRB'	;@184C8
	db	7, '.ERRDEF', 7, '.ERRDIF', 7, '.ERRIDN', 6, '.ERRNB', 8, '.ERRNDEF', 8, '.ERRDIFI'
	db	8, '.ERRIDNI', 4, '%OUT', 5, 'TITLE', 6, 'SUBTTL', 1, '%', 2, 'IF', 3, 'IFE', 3, 'IF1', 3, 'IF2'
	db	3, 'IFB', 5, 'IFDEF', 5, 'IFDIF', 5, 'IFIDN', 4, 'IFNB', 6, 'IFNDEF', 6, 'IFDIFI', 6, 'IFIDNI'
	db	6, 'ELSEIF', 7, 'ELSEIFE', 7, 'ELSEIF1', 7, 'ELSEIF2', 7, 'ELSEIFB', 9, 'ELSEIFDEF'
	db	9, 'ELSEIFDIF', 9, 'ELSEIFIDN', 8, 'ELSEIFNB', 0Ah, 'ELSEIFNDEF', 0Ah, 'ELSEIFDIFI'
	db	0Ah, 'ELSEIFIDNI', 7, 'INCLUDE', 0Ah, 'INCLUDELIB', 4, 'NAME', 5, 'EXTRN', 6, 'PUBLIC'
	db	4, 'COMM', 6, 'GLOBAL', 9, 'PUBLICDLL', 2, 'DB', 2, 'DW', 2, 'DD', 2, 'DQ', 2, 'DP', 2, 'DF'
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
	db	4, 'RETF', 7, 'RETCODE', 2, 'JA', 4, 'JNBE', 3, 'JAE', 3, 'JNB', 3, 'JNC', 2, 'JB', 4, 'JNAE'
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
	db	3, 'LAR', 3, 'LSL', 4, 'INVD', 6, 'WBINVD', 6, 'INVLPG', 2, 'BT', 3, 'BTC', 3, 'BTR', 3, 'BTS'
	db	3, 'BSF', 3, 'BSR', 5, 'MOVSX', 5, 'MOVZX', 4, 'SHLD', 4, 'SHRD', 4, 'SETA', 5, 'SETAE'
	db	4, 'SETB', 5, 'SETBE', 4, 'SETC', 4, 'SETE', 4, 'SETG', 5, 'SETGE', 4, 'SETL', 5, 'SETLE'
	db	5, 'SETNA', 6, 'SETNAE', 5, 'SETNB', 6, 'SETNBE', 5, 'SETNC', 5, 'SETNE', 5, 'SETNG'
	db	6, 'SETNGE', 5, 'SETNL', 6, 'SETNLE', 5, 'SETNO', 5, 'SETNP', 5, 'SETNS', 5, 'SETNZ', 4, 'SETO'
	db	4, 'SETP', 5, 'SETPE', 5, 'SETPO', 4, 'SETS', 4, 'SETZ', 4, 'CWDE', 5, 'CMPSD', 3, 'CDQ'
	db	4, 'INSD', 5, 'IRETD', 5, 'LODSD', 5, 'MOVSD', 5, 'OUTSD', 5, 'POPAD', 5, 'POPFD', 6, 'PUSHAD'
	db	6, 'PUSHFD', 5, 'SCASD', 5, 'STOSD', 3, 'LSS', 3, 'LFS', 3, 'LGS', 5, 'LOOPD', 6, 'LOOPDE'
	db	6, 'LOOPDZ', 7, 'LOOPDNE', 7, 'LOOPDNZ', 5, 'JECXZ', 6, 'ENTERW', 6, 'ENTERD', 6, 'LEAVEW'
	db	6, 'LEAVED', 5, 'BSWAP', 4, 'XADD', 7, 'CMPXCHG', 6, '?DEBUG', 5, 'LOCAL', 3, 'ARG', 4, 'USES'
	db	6, 'ASSUME', 5, 'ALIGN', 7, 'DISPLAY', 6, 'DOSSEG', 5, 'MODEL', 7, 'CODESEG', 5, 'STACK'
	db	5, 'CONST', 7, 'DATASEG', 8, 'UDATASEG', 7, 'FARDATA', 8, 'UFARDATA', 0Bh, 'STARTUPCODE'
	db	4, 'EVEN', 8, 'EVENDATA', 5, 'EXITM', 4, 'ENDM', 3, 'ERR', 5, 'ERRIF', 6, 'ERRIFE', 6, 'ERRIF1'
	db	6, 'ERRIF2', 6, 'ERRIFB', 8, 'ERRIFDEF', 8, 'ERRIFDIF', 8, 'ERRIFIDN', 7, 'ERRIFNB'
	db	9, 'ERRIFNDEF', 9, 'ERRIFDIFI', 9, 'ERRIFIDNI', 4, 'ELSE', 5, 'ENDIF', 3, 'ORG', 5, 'RADIX'
	db	5, 'P8086', 4, 'P186', 5, 'P286N', 4, 'P286', 5, 'P386N', 4, 'P386', 5, 'P486N', 4, 'P486'
	db	5, 'PNO87', 5, 'P8087', 4, 'P287', 4, 'P387', 8, 'MULTERRS', 0Ah, 'NOMULTERRS', 4, 'WARN'
	db	6, 'NOWARN', 6, 'MASM51', 8, 'NOMASM51', 4, 'EMUL', 6, 'NOEMUL', 5, 'IDEAL', 4, 'MASM'
	db	6, 'QUIRKS', 5, 'JUMPS', 7, 'NOJUMPS', 5, 'SMART', 7, 'NOSMART', 6, 'LOCALS', 8, 'NOLOCALS'
	db	5, 'MACRO', 4, 'REPT', 3, 'IRP', 4, 'IRPC', 5, 'PURGE', 5, 'STRUC', 5, 'UNION', 6, 'RECORD'
	db	7, 'SEGMENT', 4, 'ENDS', 4, 'PROC', 4, 'ENDP', 5, 'LABEL', 5, 'GROUP', 3, 'END', 8, '%TABSIZE'
	db	5, '%CREF', 5, '%LIST', 7, '%NOCREF', 7, '%NOLIST', 5, '%MACS', 6, '%CONDS', 7, '%NOMACS'
	db	8, '%NOCONDS', 5, '%INCL', 7, '%NOINCL', 8, '%CREFALL', 8, '%CREFREF', 9, '%CREFUREF', 4, '%TOC'
	db	6, '%NOTOC', 5, '%SYMS', 7, '%NOSYMS', 5, '%CTLS', 7, '%NOCTLS', 6, '%TRUNC', 8, '%NOTRUNC'
	db	9, '%PUSHLCTL', 8, '%POPLCTL', 8, '%NEWPAGE', 9, '%PAGESIZE', 6, '%TITLE', 7, '%SUBTTL'
	db	6, '%DEPTH', 6, '%LINUM', 5, '%PCNT', 4, '%BIN', 5, '%TEXT', 5, '.8086', 4, '.186', 4, '.286'
	db	5, '.286P', 5, '.286C', 4, '.386', 5, '.386P', 5, '.386C', 4, '.486', 5, '.486P', 5, '.486C'
	db	5, '.8087', 4, '.287', 4, '.387', 4, 'PAGE', 5, '.LIST', 6, '.XLIST', 5, '.CREF', 6, '.XCREF'
	db	5, '.LALL', 5, '.XALL', 5, '.SALL', 7, '.LFCOND', 7, '.SFCOND', 7, '.TFCOND', 6, '.RADIX'
	db	6, '.MODEL', 6, '.STACK', 5, '.CODE', 5, '.DATA', 6, '.DATA?', 8, '.FARDATA', 9, '.FARDATA?'
	db	8, '.STARTUP', 6, '.CONST', 6, '.ALPHA', 4, '.SEQ'

; MACRO_KEYWORDS: 61h words for the slots at SYM_LT on (FIND_KEYWORDS): macro, segment, model,
; language and other words
MACRO_KEYWORDS	db	81h, '<', 81h, '>', 1, '?', 5, 'MACRO', 4, 'REPT', 3, 'IRP', 4, 'IRPC', 1, '%', 4, 'ENDM'	;@190F8
	db	5, 'LOCAL', 7, 'RETURNS', 2, '@@', 2, '@B', 2, '@F', 9, '@CodeSize', 9, '@DataSize'
	db	9, '@FileName', 4, '@Cpu', 9, '@WordSize', 6, '@Model', 7, '@curseg', 5, '@code', 5, '@data'
	db	8, '@fardata', 9, '@fardata?', 4, 'CODE', 4, 'DATA', 5, 'CONST', 3, 'BSS', 5, 'STACK'
	db	8, 'FAR_DATA', 7, 'FAR_BSS', 5, '_TEXT', 5, '_DATA', 4, '_BSS', 6, 'DGROUP', 4, 'BYTE'
	db	4, 'WORD', 5, 'DWORD', 4, 'PARA', 4, 'PAGE', 7, 'PRIVATE', 6, 'PUBLIC', 5, 'STACK', 6, 'COMMON'
	db	6, 'MEMORY', 2, 'AT', 5, 'USE16', 5, 'USE32', 7, 'VIRTUAL', 7, 'MEMPAGE', 8, 'READONLY'
	db	8, 'EXECONLY', 8, 'EXECREAD', 9, 'READWRITE', 8, 'FARSTACK', 9, 'NEARSTACK', 4, 'TINY'
	db	5, 'SMALL', 6, 'MEDIUM', 7, 'COMPACT', 5, 'LARGE', 4, 'HUGE', 6, 'TCHUGE', 7, 'TPASCAL', 1, 'C'
	db	1, 'B', 1, 'E', 1, 'L', 1, 'S', 1, 'F', 3, 'BRK', 3, 'PRO', 3, 'ICG', 3, 'PDC', 3, 'ASS'
	db	3, 'OPS', 3, 'OPP', 3, 'OPI', 3, 'LCO', 3, 'OVF', 3, 'RES', 3, 'TPI', 3, 'PQK', 3, 'ALN'
	db	3, 'GTP', 3, 'MCP', 1, 'C', 5, 'BASIC', 7, 'FORTRAN', 6, 'PASCAL', 0Ah, 'NOLANGUAGE'
	db	6, 'PROLOG', 6, 'NORMAL', 7, 'WINDOWS', 7, 'ODDNEAR', 6, 'ODDFAR'

; NAMED_KEYWORDS: 53h words for the slots at 5800h on: words after a name, operators and types
NAMED_KEYWORDS	db	7, 'SIZESTR', 6, 'CATSTR', 6, 'SUBSTR', 5, 'INSTR', 81h, ':', 81h, '=', 2, 'DB', 2, 'DW'	;@19329
	db	2, 'DD', 3, 'EQU', 2, 'DQ', 2, 'DP', 2, 'DF', 2, 'DT', 4, 'PROC', 4, 'ENDP', 5, 'LABEL'
	db	7, 'SEGMENT', 4, 'ENDS', 5, 'GROUP', 5, 'MACRO', 5, 'STRUC', 6, 'RECORD', 5, 'UNION', 81h, ']'
	db	3, 'DUP', 1, '.', 81h, ')', 81h, ',', 1, '$', 3, 'ABS', 4, 'USES', 2, 'ST', 7, 'NOTHING'
	db	3, 'PTR', 7, 'UNKNOWN', 4, 'BYTE', 4, 'WORD', 5, 'DWORD', 5, 'QWORD', 5, 'PWORD', 5, 'FWORD'
	db	5, 'TBYTE', 5, 'SHORT', 4, 'NEAR', 3, 'FAR', 4, 'PROC', 7, 'DATAPTR', 7, 'CODEPTR', 5, '.TYPE'
	db	5, 'SHORT', 5, 'SMALL', 5, 'LARGE', 7, 'SYMTYPE', 2, 'OR', 3, 'XOR', 3, 'AND', 3, 'NOT', 2, 'EQ'
	db	2, 'NE', 2, 'LT', 2, 'LE', 2, 'GT', 2, 'GE', 81h, '+', 81h, '-', 81h, '*', 81h, '/', 3, 'MOD'
	db	3, 'SHL', 3, 'SHR', 4, 'TYPE', 4, 'HIGH', 3, 'LOW', 6, 'OFFSET', 3, 'SEG', 4, 'THIS', 81h, '['
	db	81h, '(', 6, 'LENGTH', 4, 'SIZE', 4, 'MASK', 5, 'WIDTH'

; REGISTER_NAMES: 2Ch register names, for the slots at REGISTER_SYMBOLS on
REGISTER_NAMES	db	2, 'AL', 2, 'CL', 2, 'DL', 2, 'BL', 2, 'AH', 2, 'CH', 2, 'DH', 2, 'BH', 3, 'EAX', 3, 'ECX'	;@194A6
	db	3, 'EDX', 3, 'EBX', 3, 'ESP', 3, 'EBP', 3, 'ESI', 3, 'EDI', 3, 'CR0', 3, 'CR2', 3, 'CR3'
	db	3, 'DR0', 3, 'DR1', 3, 'DR2', 3, 'DR3', 3, 'DR6', 3, 'DR7', 3, 'TR3', 3, 'TR4', 3, 'TR5'
	db	3, 'TR6', 3, 'TR7', 2, 'AX', 2, 'CX', 2, 'DX', 2, 'BX', 2, 'SP', 2, 'BP', 2, 'SI', 2, 'DI'
	db	2, 'ES', 2, 'CS', 2, 'SS', 2, 'DS', 2, 'FS', 2, 'GS'

; TYPE_NAMES: 0Ah type names
TYPE_NAMES	db	4, 'BYTE', 4, 'WORD', 5, 'DWORD', 5, 'QWORD', 5, 'PWORD', 5, 'FWORD', 5, 'TBYTE', 4, 'NEAR'	;@19540
	db	3, 'FAR', 1, '?'

; SEGREG_AND_FPU_NAMES: 1Bh words: segment registers, the emulator fixup names, and instructions
SEGREG_AND_FPU_NAMES	db	2, 'DS', 2, 'SS', 2, 'ES', 2, 'CS', 2, 'FS', 2, 'GS', 6, 'FIWRQQ', 6, 'FIDRQQ', 6, 'FIARQQ'	;@19573
	db	6, 'FICRQQ', 6, 'FIERQQ', 6, 'FISRQQ', 6, 'FIFRQQ', 6, 'FIGRQQ', 6, 'FJARQQ', 6, 'FJCRQQ'
	db	6, 'FJSRQQ', 6, 'FJFRQQ', 6, 'FJGRQQ', 3, 'ADD', 3, 'SUB', 3, 'CMP', 3, 'MOV', 3, 'JMP'
	db	4, 'CALL', 4, 'PUSH', 3, 'POP'

; COMMAND_TAIL_PTR: Offset of the DOS command tail in the PSP, where argument reading starts.
COMMAND_TAIL_PTR	db	0, 0	;@19602

; PSP_SEGMENT: Segment of the program segment prefix, also the command tail's segment.
PSP_SEGMENT	db	0, 0	;@19604

; PROGRAM_PATH_OFFSET: Offset of TASM's own path in the environment block, used to find TASM.CFG.
PROGRAM_PATH_OFFSET	db	0, 0	;@19606

; ENVIRONMENT_SEGMENT: Segment of the DOS environment block, zero before DOS 3.
ENVIRONMENT_SEGMENT	db	0, 0	;@19608

; SAVED_INT18_VECTOR: Original INT 18h vector saved by HOOK_INT18 and restored at exit (4 bytes).
; The 43 bytes after it (DGROUP:36AEh) are the DTA of the wildcard search for source names
; (FIND_FIRST, FIND_NEXT, M1 @158E8), the found name at 36C5h.
SAVED_INT18_VECTOR	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@1960A
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; SWITCH_CHAR: The switch character last seen on the command line, a slash or a hyphen.
SWITCH_CHAR	db	0	;@19639

; ASSEMBLY_FATAL: Set when the assembly of the current file ended in a fatal error.
ASSEMBLY_FATAL	db	0	;@1963A

; ASSEMBLY_ACTIVE: Set while a file is being assembled, so Ctrl C can finish the assembly.
ASSEMBLY_ACTIVE	db	0	;@1963B

; DELETE_OBJECT_FILE: Set when an error other than 24h ("Can't locate file") is reported, so the
; object file is deleted after the file's assembly; cleared for each file.
DELETE_OBJECT_FILE	db	0, 0	;@1963C

; OPTION_BLOCK_LIMIT: Size in bytes of the memory block holding the option sets.
OPTION_BLOCK_LIMIT	db	0, 0	;@1963E

; FIRST_OPTION_SET: Far pointer to the first option set of the command line.
FIRST_OPTION_SET	db	0, 0, 0, 0	;@19640

; CURRENT_OPTION_SET: Far pointer to the option set the options now being parsed go into.
CURRENT_OPTION_SET	db	0, 0, 0, 0	;@19644

; OPTION_BLOCK_END: Offset of the first free byte in the option sets block.
OPTION_BLOCK_END	db	0, 0	;@19648

; FREE_MEMORY_SEGMENT: First free paragraph above DGROUP and the stack, given to the heap.
FREE_MEMORY_SEGMENT	db	0, 0	;@1964A

; FREE_MEMORY_PARAS: Number of free paragraphs from the free memory segment to the top of memory.
FREE_MEMORY_PARAS	db	0, 0	;@1964C

; STARTUP_CODE_SEGMENT: Segment of the startup code area given back to the heap once assembly
; starts.
STARTUP_CODE_SEGMENT	db	0, 0	;@1964E

; STARTUP_CODE_PARAS: Size in paragraphs of the startup code area given back to the heap.
STARTUP_CODE_PARAS	db	0, 0	;@19650

; ARG_POINTER: Far pointer to the next character of the arguments, in the command tail or a response
; file buffer.
ARG_POINTER	db	0, 0, 0, 0	;@19652

; RESPONSE_HANDLE: DOS handle of the response file being read, zero for the command line.
RESPONSE_HANDLE	db	0, 0	;@19656

; RESPONSE_STACK_TOP: Top of the stack of suspended argument sources for nested response files.
RESPONSE_STACK_TOP	db	0, 0	;@19658

; RESPONSE_BUFFER_END: End of the data read into the response file buffer.
RESPONSE_BUFFER_END	db	0, 0	;@1965A

; PEEKED_ARG_CHAR: Argument character read ahead by PEEK_ARG_CHAR, zero when none.
PEEKED_ARG_CHAR	db	0	;@1965C

; ARG_DELIMITER: The character that ended the last file name argument, such as a comma or semicolon.
ARG_DELIMITER	db	0	;@1965D

; ARG_TEXT_DEST: Where COPY_ARG_TEXT puts the text of the current argument.
ARG_TEXT_DEST	db	0, 0	;@1965E

; FILE_ERROR_COUNT: Errors reported for the file being assembled, shown as Error messages.
FILE_ERROR_COUNT	db	0, 0	;@19660

; FILE_WARNING_COUNT: Warnings reported for the file being assembled, shown as Warning messages.
FILE_WARNING_COUNT	db	0, 0	;@19662

; MAX_PASSES: Number of passes allowed by the /m option, used to show the passes made.
MAX_PASSES	db	0, 0	;@19664

; ARG_DEFAULT_NAME: Default file name used when a listing or cross reference field is left empty
; after a comma.
ARG_DEFAULT_NAME	db	0, 0	;@19666

; OPTION_SWITCH_TEXT: Text of the option being handled, switch character first, for error messages.
OPTION_SWITCH_TEXT	db	0, 0, 0, 0, 0	;@19668

; SOURCE_FILE_NAME: Name of the source file, also used for response file names.
SOURCE_FILE_NAME	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@1966D
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; OBJECT_FILE_NAME: Name of the object file, with .OBJ by default.
OBJECT_FILE_NAME	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@196BD
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; LIST_FILE_NAME: Name of the listing file, also used as a scratch text buffer.
LIST_FILE_NAME	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@1970D
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; XREF_FILE_NAME: Name of the cross reference file, with .XRF by default.
XREF_FILE_NAME	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@1975D
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
DATA	ends

BSS	segment byte public 'BSS'
	db	1FF7h dup (?)	;@19819
BSS	ends

STK	segment para stack 'STACK'
; STACK_AREA: the program's stack.
STACK_AREA	db	40Ah dup (?)	;@1B810
STK	ends
	end
