; TASMX3.ASM: TASMX's data segment (SEG5, DGROUP), kept apart from TASMX2.ASM, which leaves
; DOS TASM too little memory for it.
	.286p
	locals
	public	SEG5_START
	extrn	LIST_INIT:far, SYMBOLS_INIT:far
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
	extrn	EMIT_STRUC_MEMBER:near, EMIT_UNION_MEMBER:near, ENDS_STATEMENT:near
	extrn	EPILOG_NORMAL:near, EPILOG_ODDFAR:near, EPILOG_ODDNEAR:near, EPILOG_WINDOWS:near
	extrn	ERROR_STRUCT_OVERRIDE:near, HEADING_MACROS:near, HEADING_RECORDS:near
	extrn	HEADING_SEGMENTS:near, HEADING_STRUCTURES:near, INIT_ADDRESS:near
	extrn	INIT_ADDRESS_VALUE:near, INIT_COPY_VALUE:near, EMIT_DUP_DEFAULTS:near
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

; The data: every DGROUP.INC name is a label here, at its offset (SEG5 is DGROUP, from 0), with
; DGROUP.INC's description. Messages are one to a line and the tables that point at them are
; written as offsets. Names that DGROUP.INC does not have are this file's own (the code reaches
; these through immediate offsets): taken from the text they label, or "(inferred)".

; FRAG, n in an error message puts in MESSAGE_FRAGMENTS's entry n (0, 1, 2, 5 and 6 are empty).
F_ERROR	equ	3	; "**Error** "
F_WARNING	equ	4	; "*Warning* "
F_FATAL	equ	7	; "**Fatal** "
F_ILLEGAL	equ	8	; "Illegal "
F_MISSING	equ	9	; "Missing "
F_NEED	equ	0Ah	; "Need "
F_EXPECTING	equ	0Bh	; "Expecting "
F_REGISTER	equ	0Ch	; " register"
F_INSTRUCTION	equ	0Dh	; "instruction"
F_EXPRESSION	equ	0Eh	; "expression"
FRAG	equ	2

SEG5	segment para public 'DATA'
SEG5_START	db	0, 0, '$*$*$*', 4, 12h, 5, 2, 'TURBOASSEMBLER', 0

; EXIT_CODE: The worst error level so far, given to DOS when TASM exits.
EXIT_CODE	db	0	;@1672B

; ASSEMBLY_FAILED: Set (TASMX2 @1518F) when the assembly of a file stops with a fatal error;
; unlike ASSEMBLY_FATAL it is never cleared, and nothing reads it. Its offset 1Ch is also a field
; offset of other records (SRC_FILE_POS+2, OSEG_PENDING, LABEL_TYPE and more), so numeric 1Ch
; references are not this variable.
ASSEMBLY_FAILED	db	0	;@1672C

; SOURCE_FILE_COUNT: The number of source files still to assemble from the command line.
SOURCE_FILE_COUNT	db	0, 0	;@1672D

; LISTING_FILE_COUNT: The number of queued files that asked for a listing file.
LISTING_FILE_COUNT	db	0, 0	;@1672F

; EXT_ASM: the default extension of a source file
EXT_ASM	db	'.ASM', 0	;@16731

; EXT_OBJ: the default extension of an object file
EXT_OBJ	db	'.OBJ', 0	;@16736

; EXT_EXE: ".EXE" (inferred: TASM.EXE's own extension, nothing refers to it by its address)
EXT_EXE	db	'.EXE', 0	;@1673B

; NUL_NAME: "NUL": a listing or cross-reference file of this name is not written
NUL_NAME	db	'NUL', 0	;@16740

; READING_CONFIG_FILE: Set while TASM.CFG is read, so a missing file is not an error.
READING_CONFIG_FILE	db	0	;@16744

; STAR_NAME: "*", the default object file name: like the source's
STAR_NAME	db	'*', 0	;@16745
	db	'.OBJ', 0	;@16747
	db	'*.XRF', 0	;@1674C

; EMPTY_TEXT: an empty string: the default listing and cross-reference names
EMPTY_TEXT	db	0	;@16752

; EXT_LST: the default extension of a listing file
EXT_LST	db	'.LST', 0	;@16753

; EXT_XRF: the default extension of a cross-reference file
EXT_XRF	db	'.XRF', 0	;@16758

; NOWARN_TEXT: "NOWARN" and "WARN" (from 4Fh), padded, for the directive /w-xxx and /w+xxx jam in
NOWARN_TEXT	db	'NOWARN    ', 0	;@1675D
	db	0	;@16768

; WARN_CLASS_ICG: The warning class names the options give: ICG (/w, or /w with a nonzero level:
; OPT_W_LEVEL) and PRO (/p), 3 letters each.
WARN_CLASS_ICG	db	'ICG'	;@16769
; WARN_CLASS_PRO: The warning class name PRO, 3 letters (/p).
WARN_CLASS_PRO	db	'PRO'	;@1676C
; DEFAULT_LIST_NAME: "*.LST", the listing name given by /l, or by an empty listing field after a
; comma.
DEFAULT_LIST_NAME	db	'*.LST', 0	;@1676F

; BANNER_TEXT: The banner, also the listing's page heading.
BANNER_TEXT	db	'Turbo Assembler  Version 2.51', 0	;@16775

; EQU_OPEN_TEXT: The text /dSYM=VAL jams in: SYM equ <VAL>.
EQU_OPEN_TEXT	db	' equ <', 0	;@16793

; EQU_CLOSE_TEXT: The text ">".
EQU_CLOSE_TEXT	db	'>', 0	;@1679A

; EQU_EMPTY_TEXT: The text /dSYM jams in: SYM equ <>.
EQU_EMPTY_TEXT	db	' equ <>', 0	;@1679C

; CONSOLE_FLAGS: Bit 1 when the banner is printed and bit 2 when the file names line is printed.
CONSOLE_FLAGS	db	0, 0	;@167A4

; FILES_ASSEMBLED: The count of files assembled for the final totals.
FILES_ASSEMBLED	db	0, 0	;@167A6

; TOTAL_ERRORS: The errors of all files added up for the final totals.
TOTAL_ERRORS	db	0, 0	;@167A8

; TOTAL_WARNINGS: The warnings of all files added up for the final totals.
TOTAL_WARNINGS	db	0, 0	;@167AA

; TOTAL_FATAL_ERRORS: The count of fatal errors for the final totals.
TOTAL_FATAL_ERRORS	db	0, 0	;@167AC

; SOURCE_NAME_PTR: Points at the name of the file being assembled, or zero between files.
SOURCE_NAME_PTR	db	0, 0	;@167AE

; The console messages: the banner's copyright line, the per-file lines and the totals.
COPYRIGHT_TEXT	db	'  Copyright (c) 1988, 1991 Borland International', 0Dh, 0Ah, 0	;@167B0

; MSG_ERROR_OCCURRED: "**Fatal** Error occurred in ", printed by ASSEMBLE_FILE_SETS (TASMX2
; @15132) when a /d or /i option of the file's set fails; the switch and option letter
; (OPTION_SWITCH_TEXT), the text at LIST_FILE_NAME, ":  " and the fatal message follow. The
; console messages and totals texts follow it.
MSG_ERROR_OCCURRED	db	'**Fatal** Error occurred in ', 0	;@167E3

; CRLF_TEXT: A new line (0Dh, 0Ah).
CRLF_TEXT	db	0Dh, 0Ah, 0	;@16800

; TO_TEXT: The text "  to  ".
TO_TEXT	db	'  to  ', 0	;@16803

; ASSEMBLING_FILE_TEXT: The text "Assembling file:   ".
ASSEMBLING_FILE_TEXT	db	'Assembling file:   ', 0	;@1680A

; FILES_ASSEMBLED_TEXT: The text "Files assembled:  ".
FILES_ASSEMBLED_TEXT	db	'Files assembled:  ', 0	;@1681E

; FATAL_ERRORS_TEXT: The text "   Fatal errors:  ".
FATAL_ERRORS_TEXT	db	'   Fatal errors:  ', 0	;@16831

; ERRORS_TEXT: The text "   Errors:  ".
ERRORS_TEXT	db	'   Errors:  ', 0	;@16844

; WARNINGS_TEXT: The text "   Warnings:  ".
WARNINGS_TEXT	db	'   Warnings:  ', 0	;@16851

; ERROR_MESSAGES_TEXT: The text "Error messages:    ".
ERROR_MESSAGES_TEXT	db	'Error messages:    ', 0	;@16860

; WARNING_MESSAGES_TEXT: A new line, then "Warning messages:  " (before the file's warning count,
; M1 @14863).
WARNING_MESSAGES_TEXT	db	0Dh, 0Ah, 'Warning messages:  ', 0	;@16874

; PASSES_TEXT: A new line, then "Passes:            " (before the passes made, M1 @14870).
PASSES_TEXT	db	0Dh, 0Ah, 'Passes:            ', 0	;@1688A

; REMAINING_MEMORY_TEXT: A new line, then "Remaining memory:  " (before the free memory, M1
; @14881).
REMAINING_MEMORY_TEXT	db	0Dh, 0Ah, 'Remaining memory:  ', 0	;@168A0

; BYTES_TEXT: The text " bytes".
BYTES_TEXT	db	' bytes', 0Dh, 0Ah, 0	;@168B6

; KB_TEXT: The text "k".
KB_TEXT	db	'k', 0Dh, 0Ah, 0	;@168BF

; NONE_TEXT: The text "None".
NONE_TEXT	db	'None', 0	;@168C3

; COLON_TEXT: The text ":  ".
COLON_TEXT	db	':  ', 0	;@168C8

; FATAL_MESSAGE_TABLE: The fatal error messages indexed by the fatal error number.
FATAL_MESSAGE_TABLE	dw	offset MSG_FATAL_INTERNAL_UNDEFINED, offset MSG_FATAL_OUT_OF_MEMORY	;@168CC
	dw	offset MSG_FATAL_OUT_OF_STRING_SPACE, offset MSG_FATAL_EMPTY, offset MSG_FATAL_EMPTY_2
	dw	offset MSG_FATAL_FILE_WAS_CHANGED_OR, offset MSG_FATAL_ERROR_WRITING_OBJECT
	dw	offset MSG_FATAL_ERROR_WRITING_LIST, offset MSG_FATAL_INTERNAL_UNDEFINED
	dw	offset MSG_FATAL_TOO_MANY_ERRORS_FOUND, offset MSG_FATAL_EMPTY_3
	dw	offset MSG_FATAL_OUT_OF_HASH_SPACE, offset MSG_FATAL_C, offset MSG_FATAL_ERROR_WRITING_CROSS

MSG_FATAL_INTERNAL_UNDEFINED	db	'**Fatal** Internal undefined error', 0Dh, 0Ah, 0	;@168E8
MSG_FATAL_OUT_OF_STRING_SPACE	db	'**Fatal** Out of string space', 0Dh, 0Ah, 0	;@1690D
MSG_FATAL_EMPTY	db	0	;@1692D
MSG_FATAL_EMPTY_2	db	0	;@1692E
MSG_FATAL_FILE_WAS_CHANGED_OR	db	'**Fatal** File was changed or deleted while assembly in progress', 0Dh, 0Ah, 0	;@1692F
MSG_FATAL_ERROR_WRITING_OBJECT	db	'**Fatal** Error writing object file', 0Dh, 0Ah, 0	;@16972
MSG_FATAL_ERROR_WRITING_LIST	db	'**Fatal** Error writing list file', 0Dh, 0Ah, 0	;@16998
MSG_FATAL_TOO_MANY_ERRORS_FOUND	db	'**Fatal** Too many errors found', 0Dh, 0Ah	;@169BC
MSG_FATAL_EMPTY_3	db	0	;@169DD
MSG_FATAL_OUT_OF_HASH_SPACE	db	'**Fatal** Out of hash space', 0Dh, 0Ah, 0	;@169DE
MSG_FATAL_C	db	'^C', 0Dh, 0Ah, 0	;@169FC
MSG_FATAL_ERROR_WRITING_CROSS	db	'**Fatal** Error writing cross-reference file', 0Dh, 0Ah, 0	;@16A01

; MSG_FATAL_OUT_OF_MEMORY: The text "**Fatal** Out of memory".
MSG_FATAL_OUT_OF_MEMORY	db	'**Fatal** Out of memory', 0Dh, 0Ah, 0	;@16A30

; The characters that separate file names on the command line.
ARG_SEPARATORS	db	' ,;=+'	;@16A4A
; NAME_END_CHARS: The text "/+;[]|<>=,".
NAME_END_CHARS	db	'/+;[]|<>=,', 0	;@16A4F

; LAYOUT_PAGE_HEADINGS: The listing's layouts for SET_BUFFER_WIDTHS and FREE_TEXT_BUFFERS: 6-byte
; entries of a field record's address, its buffer size (a word, to +8), its column width (to +6) and
; the blanks after it (to +4), ended by 0FFFFh; LIST_OFFSET_FIELD_WIDTH and the other widths are
; bytes inside them that the code adjusts. This one: the page heading lines (banner, TITLE, SUBTTL,
; source name).
LAYOUT_PAGE_HEADINGS	db	3Eh, 39h, 0, 1, 3Ch, 2, 52h, 39h, 0, 1, 60h, 0, 5Ch, 39h, 0, 1, 60h, 0, 48h, 39h, 0, 1, 50h, 2	; (inferred name)	;@16A5A
	db	0FFh, 0FFh

; LAYOUT_SOURCE_LINE: The layout of a source line's columns: depth, line number, location, code,
; text, errors (its entries run on through LIST_OFFSET_FIELD_WIDTH and LIST_SOURCE_FIELD_WIDTH).
LAYOUT_SOURCE_LINE	db	0Ch, 39h, 6, 0, 1, 1, 16h, 39h, 6, 0, 5, 1, 20h, 39h, 8, 0	; (inferred name)	;@16A74

; LIST_OFFSET_FIELD_WIDTH: Width of the listing's offset column, 4 or 8 digits for 32 bit code.
LIST_OFFSET_FIELD_WIDTH	db	0, 2, 2Ah, 39h, 0, 14h, 15h, 2, 34h, 39h, 80h, 2	;@16A84

; LIST_SOURCE_FIELD_WIDTH: Width of the listing's source text column, made smaller with wide offsets.
LIST_SOURCE_FIELD_WIDTH	db	0, 0, 70h, 39h, 0, 1, 60h, 0, 0FFh, 0FFh	;@16A90

; LAYOUT_SYMBOL_TABLE: The symbol table's layout (%SYMS, LISTING_FLAGS 80h): its type-and-value
; (LIST_CODE_FIELD), name (LIST_TEXT_FIELD) and cross-reference (3966h) columns.
LAYOUT_SYMBOL_TABLE	db	2Ah, 39h, 0, 14h, 15h, 2, 34h, 39h, 80h, 2, 60h, 2, 66h, 39h, 0, 4, 0, 1, 0FFh, 0FFh	; (inferred name)	;@16A9A

; LAYOUT_ERROR_SUMMARY: The error summary's layout: one text column of the page width (its width the
; byte at +4, ERROR_SUMMARY_WIDTH).
LAYOUT_ERROR_SUMMARY	db	34h, 39h, 80h, 2	; (inferred name)	;@16AAE

; ERROR_SUMMARY_WIDTH: Width of the error summary's text column, set to the page width (byte +4 of
; LAYOUT_ERROR_SUMMARY).
ERROR_SUMMARY_WIDTH	db	60h, 2, 0FFh, 0FFh	;@16AB2

; FIXUP_MARK_SUFFIXES: the marks the listing puts after code bytes, by LIST_FIXUP_MARK: 16
; length-prefixed strings ("", "r", "so", "sr", "s", "r", "r", "", then with 8 set "", "e", "so",
; "se", "s", "e", "e", "").
FIXUP_MARK_SUFFIXES	db	0, 1, 72h, 2, 73h, 6Fh, 2, 73h, 72h, 1, 73h, 1, 72h, 1, 72h, 0, 0, 1, 65h, 2, 73h, 6Fh, 2, 73h	; (inferred name)	;@16AB6
	db	65h, 1, 73h, 1, 65h, 1, 65h, 0

; LAYOUT_SYMTAB_XREF: The symbol table's columns with cross-references (LIST_TABLE_FIELDS).
LAYOUT_SYMTAB_XREF	db	34h, 39h, 4Ch, 2, 20h, 11h, 2Ah, 39h, 90h, 1, 28h, 1Eh, 66h, 39h, 0FFh, 0FFh, 5, 14h	; (inferred name)	;@16AD6

; LAYOUT_SYMTAB_PLAIN: The symbol table's columns without them.
LAYOUT_SYMTAB_PLAIN	db	34h, 39h, 0FAh, 0, 20h, 14h, 2Ah, 39h, 0FFh, 0FFh, 4, 20h	; (inferred name)	;@16AE8

; SYMTAB_SECTIONS (inferred name): The symbol table's sections, 6 bytes each: the symbol kind, the routine that writes
; the section's heading and the routine that writes each symbol's line.
SYMTAB_SECTIONS	dw	2, offset HEADING_MACROS, offset LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE	;@16AF4
	dw	3, offset HEADING_STRUCTURES, offset SYMTAB_STRUCTURE_LINE
	dw	0Dh, offset HEADING_RECORDS, offset SYMTAB_RECORD_LINE
	dw	6, offset HEADING_SEGMENTS, offset SYMTAB_SEGMENT_LINE

; SEGMENT_ALIGN_NAMES: the segment table's alignment names (6, by SEG_ATTR bits 5-7) and then its
; combine names (7, SEGMENT_COMBINE_TEXTS from 408h, by bits 2-4).
SEGMENT_ALIGN_NAMES	dw	offset TXT_AT, offset TXT_BYTE, offset TXT_WORD, offset TXT_PARA, offset TXT_PAGE	; (inferred name)	;@16B0C
	dw	offset TXT_DWORD
SEGMENT_COMBINE_TEXTS	dw	offset TXT_NONE, offset TXT_MEMORY, offset TXT_PUBLIC, offset TXT_NONE, offset TXT_NONE	; (inferred name)	;@16B18
	dw	offset TXT_STACK, offset TXT_COMMON

; SYMTAB_VALUE_WRITERS (inferred name): The routine that writes a symbol's type and value columns in the symbol table, by
; its kind (zero for kinds that have none).
SYMTAB_VALUE_WRITERS	dw	0, offset SYMTAB_TEXT, 0, 0, 0, 0, 0, 0, offset SYMTAB_NUMBER, offset SYMTAB_EXTERN	;@16B26
	dw	0, 0, offset SYMTAB_NUMBER_2, 0, offset SYMTAB_ALIAS, offset SYMTAB_NEAR, 0

; The type texts of the symbol table, by type code (0-10).
SYMTAB_TYPE_NAMES	dw	offset TXT_NOTYPE, offset TXT_BYTE, offset TXT_WORD, offset TXT_DWORD, offset TXT_QWORD	; (inferred name)	;@16B48
	dw	offset TXT_PWORD, offset TXT_TBYTE, offset TXT_SHORT, offset TXT_NEAR, offset TXT_FAR
	dw	offset TXT_STRUCT

; The symbol table's texts: headings, columns and attributes.
PAGE_TEXT	db	'Page ', 0	;@16B5E
TXT_MORE_ERRORS	db	'(More Errors...)', 0	;@16B64
TXT_16	db	'16  ', 0	;@16B75
TXT_32	db	'32  ', 0	;@16B7A
TXT_BLANK	db	'    ', 0	;@16B7F
TXT_AT	db	' AT ', 0	;@16B84
TXT_PARA	db	'Para   ', 0	;@16B89
TXT_PAGE	db	'Page   ', 0	;@16B91
TXT_VIRT	db	'Virt   ', 0	;@16B99
TXT_NONE	db	'none    ', 0	;@16BA1
TXT_MEMORY	db	'Memory  ', 0	;@16BAA
TXT_PUBLIC	db	'Public  ', 0	;@16BB3
TXT_STACK	db	'Stack   ', 0	;@16BBC
TXT_COMMON	db	'Common  ', 0	;@16BC5
TXT_GROUP	db	'Group', 0	;@16BCE
TXT_SYMBOL_NAME	db	'Symbol Name', 0	;@16BD4
TXT_MACRO_NAME	db	'Macro Name', 0	;@16BE0
TXT_GROUPS_SEGMENTS	db	'Groups & Segments', 0	;@16BEB
TXT_STRUCTURE_NAME	db	'Structure Name', 0	;@16BFD
TXT_RECORD_NAME	db	'Record Name', 0	;@16C0C
TXT_TYPE_VALUE	db	'Type   Value', 0	;@16C18
TXT_TYPE_OFFSET	db	'Type  Offset', 0	;@16C25
TXT_WIDTH_SHIFT	db	'Width Shift', 0	;@16C32
TXT_BIT_SIZE_ALIGN_COMBINE	db	'Bit Size Align  Combine Class', 0	;@16C3E
TXT_CREF_DEFINED_AT	db	'Cref (defined at #)', 0	;@16C5C
TXT_SYMBOL_TABLE	db	'Symbol Table', 0	;@16C70
TXT_ERROR_SUMMARY	db	'Error Summary', 0	;@16C7D
TXT_DASHES	db	'----', 0	;@16C8B
TXT_EXTERN	db	'---- Extern ', 0	;@16C90
TXT_TEXT	db	'Text   ', 0	;@16C9D
TXT_ALIAS	db	'Alias  ', 0	;@16CA5
TXT_ABS	db	'Abs    ', 0	;@16CAD
TXT_NOTYPE	db	'NoType ', 0	;@16CB5
TXT_BYTE	db	'Byte   ', 0	;@16CBD
TXT_WORD	db	'Word   ', 0	;@16CC5
TXT_DWORD	db	'Dword  ', 0	;@16CCD
TXT_QWORD	db	'Qword  ', 0	;@16CD5
TXT_PWORD	db	'Pword  ', 0	;@16CDD
TXT_TBYTE	db	'Tbyte  ', 0	;@16CE5
TXT_SHORT	db	'Short  ', 0	;@16CED

; TXT_NEAR: The text "Near   ".
TXT_NEAR	db	'Near   ', 0	;@16CF5
TXT_FAR	db	'Far    ', 0	;@16CFD
TXT_STRUCT	db	'Struct ', 0	;@16D05
TXT_NUMBER	db	'Number ', 0	;@16D0D
LIST_TEXTS_END	db	0	; (inferred name: the end of the texts)	;@16D15

; TYPE_SIZE_TABLE: The size in bytes of each type code.
TYPE_SIZE_TABLE	db	0, 1, 2, 4, 8, 6, 0Ah, 1, 2, 4	;@16D16

; DEBUG_TYPE_INDEXES: The debug type index of each basic type code.
DEBUG_TYPE_INDEXES	dw	1, 8, 0Ah, 0Ch, 16h, 18h, 17h, 19h, 19h, 1Ah	;@16D20
DEBUG_TYPE_INDEXES_2	dw	1, 8, 0Ah, 0Ch, 16h, 18h, 17h, 1Bh, 1Bh, 1Ch	; (inferred name)	;@16D34
DEBUG_TYPE_INDEXES_3	dw	1, 8, 0Ah, 0Ch, 16h, 18h, 17h, 1Dh, 1Dh, 1Eh	; (inferred name)	;@16D48

; POWERS_OF_TEN: 10^9 down to 1 as doublewords, for writing a number in decimal.
POWERS_OF_TEN	dd	3B9ACA00h, 5F5E100h, 989680h, 0F4240h, 186A0h, 2710h, 3E8h, 64h, 0Ah, 1	;@16D5C

; POWERS_OF_16: 16^7 down to 1 as doublewords, for writing a number in hex; the octal (8^10.., 694h,
; BIT_MASKS_694) and binary (2^31.., 6C0h, BIT_MASKS_6C0) tables follow.
POWERS_OF_16	dd	10000000h, 1000000h, 100000h, 10000h, 1000h, 100h, 10h, 1	;@16D84
BIT_MASKS_694	dd	40000000h, 8000000h, 1000000h, 200000h, 40000h, 8000h, 1000h, 200h, 40h, 8, 1	;@16DA4
BIT_MASKS_6C0	dd	80000000h, 40000000h, 20000000h, 10000000h, 8000000h, 4000000h, 2000000h, 1000000h, 800000h	;@16DD0
	dd	400000h, 200000h, 100000h, 80000h, 40000h, 20000h, 10000h, 8000h, 4000h, 2000h, 1000h, 800h, 400h
	dd	200h, 100h, 80h, 40h, 20h, 10h, 8, 4, 2, 1

; Character classes, one byte per character (inferred name; read from 740h).
CHAR_CLASSES	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2	;@16E50
	db	2, 8, 40h, 8, 80h, 80h, 80h, 40h, 8, 8, 8, 8, 8, 8, 4, 8, 10h, 10h, 10h, 10h, 10h, 10h, 10h
	db	10h, 10h, 10h, 8, 1, 8, 8, 8, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h
	db	80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 8, 0, 8, 8, 80h, 8
	db	0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h
	db	0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 8, 8, 8, 8, 8, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2

; LEX_CHAR_HANDLERS: The lexer's handler for each character, one word per character.
LEX_CHAR_HANDLERS	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT	;@16F50
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_END_OF_LINE
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT
	dw	offset LEX_PUNCTUATION, offset LEX_STRING, offset LEX_PUNCTUATION, offset LEX_NAME
	dw	offset LEX_NAME, offset LEX_NAME, offset LEX_STRING, offset LEX_PUNCTUATION
	dw	offset LEX_PUNCTUATION, offset LEX_PUNCTUATION, offset LEX_PUNCTUATION
	dw	offset LEX_PUNCTUATION, offset LEX_PUNCTUATION, offset LEX_DOT
	dw	offset LEX_PUNCTUATION, offset LEX_NUMBER, offset LEX_NUMBER, offset LEX_NUMBER
	dw	offset LEX_NUMBER, offset LEX_NUMBER, offset LEX_NUMBER, offset LEX_NUMBER
	dw	offset LEX_NUMBER, offset LEX_NUMBER, offset LEX_NUMBER, offset LEX_PUNCTUATION
	dw	offset LEX_END_OF_LINE, offset LEX_PUNCTUATION, offset LEX_PUNCTUATION
	dw	offset LEX_PUNCTUATION, offset LEX_NAME, offset LEX_NAME, offset LEX_UPPER_A
	dw	offset LEX_UPPER_B, offset LEX_UPPER_C, offset LEX_UPPER_D, offset LEX_UPPER_E
	dw	offset LEX_NAME, offset LEX_NAME, offset LEX_NAME, offset LEX_NAME
	dw	offset LEX_UPPER_J, offset LEX_NAME, offset LEX_NAME, offset LEX_UPPER_M
	dw	offset LEX_NAME, offset LEX_NAME, offset LEX_UPPER_P, offset LEX_NAME
	dw	offset LEX_NAME, offset LEX_UPPER_S, offset LEX_NAME, offset LEX_NAME
	dw	offset LEX_NAME, offset LEX_NAME, offset LEX_NAME, offset LEX_NAME, offset LEX_NAME
	dw	offset LEX_PUNCTUATION, offset LEX_BACKSLASH, offset LEX_PUNCTUATION
	dw	offset LEX_PUNCTUATION, offset LEX_NAME, offset LEX_PUNCTUATION, offset LEX_LETTER_A
	dw	offset LEX_LETTER_B, offset LEX_LETTER_C, offset LEX_LETTER_D, offset LEX_LETTER_E
	dw	offset LEX_NAME, offset LEX_NAME, offset LEX_NAME, offset LEX_NAME
	dw	offset LEX_LETTER_J, offset LEX_NAME, offset LEX_NAME, offset LEX_LETTER_M
	dw	offset LEX_NAME, offset LEX_NAME, offset LEX_LETTER_P, offset LEX_NAME
	dw	offset LEX_NAME, offset LEX_LETTER_S, offset LEX_NAME, offset LEX_NAME
	dw	offset LEX_NAME, offset LEX_NAME, offset LEX_NAME, offset LEX_NAME, offset LEX_NAME
	dw	offset LEX_PUNCTUATION, offset LEX_PUNCTUATION, offset LEX_PUNCTUATION
	dw	offset LEX_PUNCTUATION, offset LEX_PUNCTUATION, offset LEX_NEXT, offset LEX_NEXT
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
	dw	offset LEX_NEXT

; NUL_TEXT: The text "NUL".
NUL_TEXT	db	'NUL', 0	;@17150

; COMMAND_LINE_TEXT: The "file name" of errors in the command line.
COMMAND_LINE_TEXT	db	'Command line', 0	;@17154
	db	0	;@17161

; MESSAGE_FRAGMENTS: The shared fragments that messages put in by number.
MESSAGE_FRAGMENTS	dw	0, 0, 0, offset FRAG_ERROR, offset FRAG_WARNING, 0, 0, offset FRAG_FATAL, offset FRAG_ILLEGAL	;@17162
	dw	offset FRAG_MISSING, offset FRAG_NEED, offset FRAG_EXPECTING, offset FRAG_REGISTER
	dw	offset FRAG_INSTRUCTION, offset FRAG_EXPRESSION

; ERROR_MESSAGES: The message of each error and warning, by its number (the low 11 bits of the code).
ERROR_MESSAGES	dw	offset ERR_NEED_RIGHT_PARENTHESIS	; 0	;@17180
	dw	offset ERR_NEED_RIGHT_SQUARE_BRACKET	; 1
	dw	offset ERR_NEED_EXPRESSION	; 2
	dw	offset ERR_NEED_POINTER_EXPRESSION	; 3
	dw	offset ERR_ILLEGAL_NUMBER	; 4
	dw	offset ERR_NEED_LEFT_PARENTHESIS	; 5
	dw	offset ERR_EXTRA_CHARACTERS_ON_LINE	; 6
	dw	offset ERR_MISSING_OR_ILLEGAL_TYPE	; 7
	dw	offset ERR_ILLEGAL_INSTRUCTION	; 8
	dw	offset ERR_NEED_RIGHT_ANGLE_BRACKET	; 9
	dw	offset ERR_NEED_ADDRESS_OR_REGISTER	; 0Ah
	dw	offset ERR_NEED_COLON	; 0Bh
	dw	offset ERR_NEED_STRUCTURE_MEMBER_NAME	; 0Ch
	dw	offset ERR_TOO_FEW_OPERANDS_TO	; 0Dh
	dw	offset ERR_MISSING_COMM_ID	; 0Eh
	dw	offset ERR_POSITIVE_COUNT_NEEDED	; 0Fh
	dw	offset ERR_MISSING_TERM_IN_LIST	; 10h
	dw	offset ERR_NEED_FILE_NAME_AFTER	; 11h
	dw	offset ERR_NEED_STACK_ARGUMENT	; 12h
	dw	offset ERR_CANT_MAKE_VARIABLE_PUBLIC	; 13h
	dw	offset ERR_VALUE_OUT_OF_RANGE	; 14h
	dw	offset ERR_EXPECTING_SCALAR_TYPE	; 15h
	dw	offset ERR_ARGUMENT_TO_OPERATION_OR	; 16h
	dw	offset ERR_SYMBOL_ALREADY_DEFINED	; 17h
	dw	offset ERR_ILLEGAL_IMMEDIATE	; 18h
	dw	offset ERR_ILLEGAL_USE_OF_REGISTER	; 19h
	dw	offset ERR_CANT_CONVERT_TO_POINTER	; 1Ah
	dw	offset ERR_TOO_MANY_REGISTER	; 1Bh
	dw	offset ERR_TOO_MANY_REGISTERS_IN	; 1Ch
	dw	offset ERR_ILLEGAL_REGISTER_MULTIPLIER	; 1Dh
	dw	offset ERR_ILLEGAL_MEMORY_REFERENCE	; 1Eh
	dw	offset ERR_ILLEGAL_OVERRIDE_REGISTER	; 1Fh
	dw	offset ERR_ARGUMENT_NEEDS_TYPE_OVERRIDE	; 20h
	dw	offset ERR_ILLEGAL_INDEXING_MODE	; 21h
	dw	offset ERR_INVALID_OPERAND_S_TO	; 22h
	dw	offset ERR_ILLEGAL_USE_OF_CONSTANT	; 23h
	dw	offset ERR_CANT_LOCATE_FILE	; 24h
	dw	offset ERR_LINE_TOO_LONG_TRUNCATING	; 25h
	dw	offset ERR_UNEXPECTED_END_OF_FILE	; 26h
	dw	offset ERR_SYMBOL_IS_NOT_A	; 27h
	dw	offset ERR_CANT_USE_THIS_OUTSIDE	; 28h
	dw	offset ERR_ILLEGAL_LOCAL_SYMBOL_PREFIX	; 29h
	dw	offset ERR_SYMBOL_ALREADY_DIFFERENT	; 2Ah
	dw	offset ERR_UNDEFINED_SYMBOL	; 2Bh
	dw	offset ERR_ARITHMETIC_OVERFLOW	; 2Ch
	dw	offset ERR_ILLEGAL_FORWARD_REFERENCE	; 2Dh
	dw	offset ERR_UNMATCHED_ENDS	; 2Eh
	dw	offset ERR_BAD_KEYWORD_IN_SEGMENT	; 2Fh
	dw	offset ERR_CODE_OR_DATA_EMISSION	; 30h
	dw	offset ERR_CANT_ADDRESS_WITH_CURRENTLY	; 31h
	dw	offset ERR_FORWARD_REFERENCE_NEEDS	; 32h
	dw	offset ERR_RELATIVE_JUMP_OUT_OF	; 33h
	dw	offset ERR_RECURSIVE_DEFINITION_NOT	; 34h
	dw	offset ERR_OPEN_SEGMENT	; 35h
	dw	offset ERR_OPEN_PROCEDURE	; 36h
	dw	offset ERR_ELSE_OR_ENDIF_WITHOUT	; 37h
	dw	offset ERR_OPEN_CONDITIONAL	; 38h
	dw	offset ERR_UNMATCHED_ENDP	; 39h
	dw	offset ERR_ILLEGAL_RADIX	; 3Ah
	dw	offset ERR_USER_GENERATED_ERROR	; 3Bh
	dw	offset ERR_CANT_OVERRIDE_ES_SEGMENT	; 3Ch
	dw	offset ERR_NEED_REGISTER_IN_EXPRESSION	; 3Dh
	dw	offset ERR_ILLEGAL_USE_OF_SEGMENT	; 3Eh
	dw	offset ERR_CONSTANT_TOO_LARGE	; 3Fh
	dw	offset ERR_POINTER_EXPRESSION_NEEDS	; 40h
	dw	offset ERR_OPERAND_TYPES_DO_NOT	; 41h
	dw	offset ERR_EXPECTING_POINTER_TYPE	; 42h
	dw	offset ERR_ILLEGAL_MACRO_ARGUMENT	; 43h
	dw	offset ERR_ILLEGAL_LOCAL_ARGUMENT	; 44h
	dw	offset ERR_MISSING_MACRO_ID	; 45h
	dw	offset ERR_DUPLICATE_DUMMY_ARGUMENT	; 46h
	dw	offset ERR_MISSING_DUMMY_ARGUMENT	; 47h
	dw	offset ERR_MISSING_ARGUMENT_LIST	; 48h
	dw	offset ERR_DIRECTIVE_NOT_ALLOWED_INSIDE	; 49h
	dw	offset ERR_DECLARATION_NEEDS_NAME	; 4Ah
	dw	offset ERR_OPEN_STRUCTURE_DEFINITION	; 4Bh
	dw	offset ERR_ID_NOT_MEMBER_OF	; 4Ch
	dw	offset ERR_NEED_ANGLE_BRACKETS_FOR	; 4Dh
	dw	offset ERR_CANT_USE_MACRO_NAME	; 4Eh
	dw	offset ERR_ONE_NON_NULL_FIELD	; 4Fh
	dw	offset ERR_ILLEGAL_OVERRIDE_IN	; 50h
	dw	offset ERR_SEGMENT_ATTRIBUTES_ILLEGALLY	; 51h
	dw	offset ERR_TOO_MANY_INITIAL_VALUES	; 52h
	dw	offset ERR_ILLEGAL_ORIGIN_ADDRESS	; 53h
	dw	offset ERR_CS_NOT_CORRECTLY_ASSUMED	; 54h
	dw	offset ERR_CANT_EMULATE_8087	; 55h
	dw	offset ERR_TOO_MANY_ERRORS_OR	; 56h
	dw	offset ERR_RECORD_FIELD_TOO_LARGE	; 57h
	dw	offset ERR_SYMBOL_HAS_NO_WIDTH	; 58h
	dw	offset ERR_SEGMENT_ALIGNMENT_NOT_STRICT	; 59h
	dw	offset ERR_MISSING_ARGUMENT_SIZE	; 5Ah
	dw	offset ERR_INVALID_MODEL_TYPE	; 5Bh
	dw	offset ERR_PASS_DEPENDENT_CONSTRUCTION	; 5Ch
	dw	offset ERR_CS_UNREACHABLE_FROM_CURRENT	; 5Dh
	dw	offset ERR_LOCATION_COUNTER_OVERFLOW	; 5Eh
	dw	offset ERR_INSTRUCTION_CAN_BE_COMPACTED	; 5Fh
	dw	offset ERR_CS_OVERRIDE_IN_PROTECTED	; 60h
	dw	offset ERR_UNKNOWN_CHARACTER	; 61h
	dw	offset ERR_MISSING_END_QUOTE	; 62h
	dw	offset ERR_ASSUME_MUST_BE_SEGMENT	; 63h
	dw	offset ERR_REGISTER_MUST_BE_AL	; 64h
	dw	offset ERR_REGISTER_MUST_BE_DX	; 65h
	dw	offset ERR_ROTATE_COUNT_OUT_OF	; 66h
	dw	offset ERR_ROTATE_COUNT_MUST_BE	; 67h
	dw	offset ERR_ILLEGAL_INSTRUCTION_FOR	; 68h
	dw	offset ERR_EXPECTING_SEGMENT_OR_GROUP	; 69h
	dw	offset ERR_CANT_ADD_RELATIVE_QUANTITIES	; 6Ah
	dw	offset ERR_CANT_SUBTRACT_DISSIMILAR	; 6Bh
	dw	offset ERR_EXPECTING_OFFSET_QUANTITY	; 6Ch
	dw	offset ERR_EXPECTING_OFFSET_OR_POINTER	; 6Dh
	dw	offset ERR_RELATIVE_QUANTITY_ILLEGAL	; 6Eh
	dw	offset ERR_NAME_MUST_COME_FIRST	; 6Fh
	dw	offset ERR_MODEL_MUST_BE_SPECIFIED	; 70h
	dw	offset ERR_NOT_EXPECTING_GROUP_OR	; 71h
	dw	offset ERR_ILLEGAL_WARNING_ID	; 72h
	dw	offset ERR_ASSUMING_SEGMENT_IS_32	; 73h
	dw	offset ERR_MISSING_MODULE_NAME	; 74h
	dw	offset ERR_EXPRESSION_TOO_COMPLEX	; 75h
	dw	offset ERR_DIVIDE_BY_0	; 76h
	dw	offset ERR_MISSING_OR_ILLEGAL_LANGUAGE	; 77h
	dw	offset ERR_MAXIMUM_MACRO_EXPANSION_SIZE	; 78h
	dw	offset ERR_RESERVED_WORD_USED_AS	; 79h
	dw	offset ERR_MISSING_TEXT_MACRO	; 7Ah
	dw	offset ERR_STRING_TOO_LONG	; 7Bh
	dw	offset ERR_NEED_QUOTED_STRING	; 7Ch
	dw	offset ERR_LABELS_CANT_START_WITH	; 7Dh
	dw	offset ERR_USE32_NOT_ALLOWED_WITHOUT	; 7Eh
	dw	offset ERR_DIRECTIVE_IGNORED_IN_TURBO	; 7Fh
	dw	offset ERR_CONSTANT_ASSUMED_TO_MEAN	; 80h
	dw	offset ERR_SEGMENT_NAME_IS_SUPERFLUOUS	; 81h
	dw	offset ERR_TOO_MANY_USES_REGISTERS	; 82h
	dw	offset ERR_MISSING_ARGUMENT_OR	; 83h
	dw	offset ERR_MISSING_OPERAND_TRAILING	; 84h
	dw	offset ERR_USES_HAS_NO_EFFECT	; 85h
	dw	offset ERR_ONLY_ONE_STARTUP_SEQUENCE	; 86h
	dw	offset ERR_ILLEGAL_SEGMENT_ADDRESS	; 87h
	dw	offset ERR_NEAR_JUMP_OR_CALL	; 88h
	dw	offset ERR_TEXT_MACRO_EXPANSION_EXCEEDS	; 89h
	dw	offset ERR_GLOBAL_TYPE_DOESNT_MATCH	; 8Ah
	dw	offset ERR_MODULE_IS_PASS_DEPENDENT	; 8Bh
	dw	offset ERR_SMART_CODE_GENERATION_MUST	; 8Ch
	dw	offset ERR_AUXILIARY_PROCESSOR	; 8Dh
	dw	offset ERR_SYMBOL_REDEFINED_OR_MOVED	; 8Eh
	dw	offset ERR_32_BIT_VALUE_TRUNCATED	; 8Fh

; The error and warning messages.
ERR_NEED_RIGHT_PARENTHESIS	db	FRAG, F_NEED, 'right parenthesis', 0	;@172A0
ERR_NEED_RIGHT_SQUARE_BRACKET	db	FRAG, F_NEED, 'right square bracket', 0	;@172B4
ERR_NEED_EXPRESSION	db	FRAG, F_NEED, FRAG, F_EXPRESSION, 0	;@172CB
ERR_NEED_POINTER_EXPRESSION	db	FRAG, F_NEED, 'pointer ', FRAG, F_EXPRESSION, 0	;@172D0
ERR_ILLEGAL_NUMBER	db	FRAG, F_ILLEGAL, 'number', 0	;@172DD
ERR_NEED_LEFT_PARENTHESIS	db	FRAG, F_NEED, 'left parenthesis', 0	;@172E6
ERR_EXTRA_CHARACTERS_ON_LINE	db	'Extra characters on line', 0	;@172F9
ERR_MISSING_OR_ILLEGAL_TYPE	db	FRAG, F_MISSING, 'or illegal type specifier', 0	;@17312
ERR_ILLEGAL_INSTRUCTION	db	FRAG, F_ILLEGAL, FRAG, F_INSTRUCTION, 0	;@1732E
ERR_NEED_RIGHT_ANGLE_BRACKET	db	FRAG, F_NEED, 'right angle bracket', 0	;@17333
ERR_NEED_ADDRESS_OR_REGISTER	db	FRAG, F_NEED, 'address or', FRAG, F_REGISTER, 0	;@17349
ERR_NEED_COLON	db	FRAG, F_NEED, 'colon', 0	;@17358
ERR_NEED_STRUCTURE_MEMBER_NAME	db	FRAG, F_NEED, 'structure member name', 0	;@17360
ERR_TOO_FEW_OPERANDS_TO	db	'Too few operands to ', FRAG, F_INSTRUCTION, 0	;@17378
ERR_MISSING_COMM_ID	db	FRAG, F_MISSING, 'COMM ID', 0	;@1738F
ERR_MISSING_TERM_IN_LIST	db	FRAG, F_MISSING, 'term in list', 0	;@17399
ERR_NEED_FILE_NAME_AFTER	db	FRAG, F_NEED, 'file name after INCLUDE', 0	;@173A8
ERR_NEED_STACK_ARGUMENT	db	FRAG, F_NEED, 'stack argument', 0	;@173C2
ERR_UNKNOWN_CHARACTER	db	'Unknown character', 0	;@173D3
ERR_MISSING_END_QUOTE	db	FRAG, F_MISSING, 'end quote', 0	;@173E5
ERR_MISSING_MODULE_NAME	db	FRAG, F_MISSING, 'module name', 0	;@173F1
ERR_CANT_MAKE_VARIABLE_PUBLIC	db	"Can't make variable public", 0	;@173FF
ERR_EXPECTING_SCALAR_TYPE	db	FRAG, F_EXPECTING, 'scalar type', 0	;@1741A
ERR_ARGUMENT_TO_OPERATION_OR	db	'Argument to operation or ', FRAG, F_INSTRUCTION, ' has illegal size', 0	;@17428
ERR_ILLEGAL_IMMEDIATE	db	FRAG, F_ILLEGAL, 'immediate', 0	;@17455
ERR_SYMBOL_ALREADY_DIFFERENT	db	'Symbol already different kind', 0	;@17461
ERR_ILLEGAL_USE_OF_REGISTER	db	FRAG, F_ILLEGAL, 'use of', FRAG, F_REGISTER, 0	;@1747F
ERR_CANT_CONVERT_TO_POINTER	db	"Can't convert to pointer", 0	;@1748A
ERR_TOO_MANY_REGISTER	db	'Too many', FRAG, F_REGISTER, ' multipliers in ', FRAG, F_EXPRESSION, 0	;@174A3
ERR_TOO_MANY_REGISTERS_IN	db	'Too many', FRAG, F_REGISTER, 's in ', FRAG, F_EXPRESSION, 0	;@174C0
ERR_ILLEGAL_REGISTER_MULTIPLIER	db	FRAG, F_ILLEGAL, 'register multiplier', 0	;@174D2
ERR_ILLEGAL_MEMORY_REFERENCE	db	FRAG, F_ILLEGAL, 'memory reference', 0	;@174E8
ERR_ILLEGAL_OVERRIDE_REGISTER	db	FRAG, F_ILLEGAL, 'override', FRAG, F_REGISTER, 0	;@174FB
ERR_ARGUMENT_NEEDS_TYPE_OVERRIDE	db	'Argument needs type override', 0	;@17508
ERR_ILLEGAL_INDEXING_MODE	db	FRAG, F_ILLEGAL, 'indexing mode', 0	;@17525
ERR_INVALID_OPERAND_S_TO	db	'Invalid operand(s) to ', FRAG, F_INSTRUCTION, 0	;@17535
ERR_ILLEGAL_USE_OF_CONSTANT	db	FRAG, F_ILLEGAL, 'use of constant', 0	;@1754E
ERR_NEED_REGISTER_IN_EXPRESSION	db	FRAG, F_NEED, 'register in ', FRAG, F_EXPRESSION, 0	;@17560
ERR_ILLEGAL_USE_OF_SEGMENT	db	FRAG, F_ILLEGAL, 'use of segment', FRAG, F_REGISTER, 0	;@17571
ERR_CONSTANT_TOO_LARGE	db	'Constant too large', 0	;@17584
ERR_POINTER_EXPRESSION_NEEDS	db	'Pointer ', FRAG, F_EXPRESSION, ' needs brackets', 0	;@17597
ERR_OPERAND_TYPES_DO_NOT	db	'Operand types do not match', 0	;@175B1
ERR_EXPECTING_POINTER_TYPE	db	FRAG, F_EXPECTING, 'pointer type', 0	;@175CC
ERR_ID_NOT_MEMBER_OF	db	'ID not member of structure', 0	;@175DB
ERR_ILLEGAL_ORIGIN_ADDRESS	db	FRAG, F_ILLEGAL, 'origin address', 0	;@175F6
ERR_SYMBOL_HAS_NO_WIDTH	db	'Symbol has no width or mask', 0	;@17607
ERR_CANT_LOCATE_FILE	db	"Can't locate file", 0	;@17623
ERR_LINE_TOO_LONG_TRUNCATING	db	'Line too long - truncating', 0	;@17635
ERR_UNEXPECTED_END_OF_FILE	db	'Unexpected end of file encountered', 0	;@17650
ERR_CANT_USE_THIS_OUTSIDE	db	"Can't use this outside macro", 0	;@17673
ERR_ILLEGAL_LOCAL_SYMBOL_PREFIX	db	FRAG, F_ILLEGAL, 'local symbol prefix', 0	;@17690
ERR_SYMBOL_ALREADY_DEFINED	db	'Sym'	;@176A6
TXT_BOL_ALREADY_DEFINED	db	'bol already defined elsewhere', 0	;@176A9
ERR_UNDEFINED_SYMBOL	db	'Undefined symbol', 0	;@176C7
ERR_ARITHMETIC_OVERFLOW	db	'Arithmetic overflow', 0	;@176D8
ERR_ILLEGAL_FORWARD_REFERENCE	db	FRAG, F_ILLEGAL, 'forward reference', 0	;@176EC
ERR_UNMATCHED_ENDS	db	'Unmatched ENDS', 0	;@17700
ERR_BAD_KEYWORD_IN_SEGMENT	db	'Bad keyword in SEGMENT statement', 0	;@1770F
ERR_CODE_OR_DATA_EMISSION	db	'Code or data emission to undeclared segment', 0	;@17730
ERR_CANT_ADDRESS_WITH_CURRENTLY	db	"Can't address with currently ASSUMEd segment", FRAG, F_REGISTER, 's', 0	;@1775C
ERR_FORWARD_REFERENCE_NEEDS	db	'Forward reference needs override', 0	;@1778C
ERR_RELATIVE_JUMP_OUT_OF	db	'Relative jump out of range', 0	;@177AD
ERR_RECURSIVE_DEFINITION_NOT	db	'Recursive definition not allowed for EQU', 0	;@177C8
ERR_OPEN_SEGMENT	db	'Open segment', 0	;@177F1
ERR_OPEN_PROCEDURE	db	'Open procedure', 0	;@177FE
ERR_ELSE_OR_ENDIF_WITHOUT	db	'ELSE or ENDIF without IF', 0	;@1780D
ERR_OPEN_CONDITIONAL	db	'Open conditional', 0	;@17826
ERR_UNMATCHED_ENDP	db	'Unmatched ENDP', 0	;@17837
ERR_ILLEGAL_RADIX	db	FRAG, F_ILLEGAL, 'radix', 0	;@17846
ERR_USER_GENERATED_ERROR	db	'User generated error', 0	;@1784E
ERR_CANT_OVERRIDE_ES_SEGMENT	db	"Can't override ES segment", 0	;@17863
ERR_ILLEGAL_MACRO_ARGUMENT	db	FRAG, F_ILLEGAL, 'macro argument', 0	;@1787D
ERR_ILLEGAL_LOCAL_ARGUMENT	db	FRAG, F_ILLEGAL, 'local argument', 0	;@1788E
ERR_MISSING_MACRO_ID	db	FRAG, F_MISSING, 'macro ID', 0	;@1789F
ERR_DUPLICATE_DUMMY_ARGUMENT	db	'Duplicate dummy argument', 0	;@178AA
ERR_MISSING_DUMMY_ARGUMENT	db	FRAG, F_MISSING, 'dummy argument', 0	;@178C3
ERR_MISSING_ARGUMENT_LIST	db	FRAG, F_MISSING, 'argument list', 0	;@178D4
ERR_DIRECTIVE_NOT_ALLOWED_INSIDE	db	'Directive not allowed inside structure definition', 0	;@178E4
ERR_DECLARATION_NEEDS_NAME	db	'Declaration needs name', 0	;@17916
ERR_OPEN_STRUCTURE_DEFINITION	db	'Open structure definition', 0	;@1792D
ERR_NEED_ANGLE_BRACKETS_FOR	db	FRAG, F_NEED, 'angle brackets for structure fill', 0	;@17947
ERR_CANT_USE_MACRO_NAME	db	"Can't use macro name in ", FRAG, F_EXPRESSION, 0	;@1796B
ERR_ONE_NON_NULL_FIELD	db	'One non-null field allowed per union expansion', 0	;@17986
ERR_ILLEGAL_OVERRIDE_IN	db	FRAG, F_ILLEGAL, 'override in structure', 0	;@179B5
ERR_SEGMENT_ATTRIBUTES_ILLEGALLY	db	'Segment attributes illegally redefined', 0	;@179CD
ERR_CS_NOT_CORRECTLY_ASSUMED	db	'CS not correctly assumed', 0	;@179F4
ERR_CANT_EMULATE_8087	db	"Can't emulate 8087 ", FRAG, F_INSTRUCTION, 0	;@17A0D
ERR_TOO_MANY_ERRORS_OR	db	'Too many errors or warnings', 0	;@17A23
ERR_RECORD_FIELD_TOO_LARGE	db	'Record field too large', 0	;@17A3F
ERR_SEGMENT_ALIGNMENT_NOT_STRICT	db	'Segment alignment not strict enough', 0	;@17A56
ERR_MISSING_ARGUMENT_SIZE	db	FRAG, F_MISSING, 'argument size variable', 0	;@17A7A
ERR_INVALID_MODEL_TYPE	db	'Invalid model type', 0	;@17A93
ERR_PASS_DEPENDENT_CONSTRUCTION	db	'Pass-dependent construction encountered', 0	;@17AA6
ERR_CS_UNREACHABLE_FROM_CURRENT	db	'CS unreachable from current segment', 0	;@17ACE
ERR_LOCATION_COUNTER_OVERFLOW	db	'Location counter overflow', 0	;@17AF2
ERR_INSTRUCTION_CAN_BE_COMPACTED	db	'Instruction can be compacted with override', 0	;@17B0C
ERR_CS_OVERRIDE_IN_PROTECTED	db	'CS override in protected mode', 0	;@17B37
ERR_POSITIVE_COUNT_NEEDED	db	'Positive count needed', 0	;@17B55
ERR_VALUE_OUT_OF_RANGE	db	'Value out of range', 0	;@17B6B
ERR_SYMBOL_IS_NOT_A	db	'Symbol is not a segment or already part of group', 0	;@17B7E
ERR_TOO_MANY_INITIAL_VALUES	db	'Too many initial values', 0	;@17BAF
ERR_ASSUME_MUST_BE_SEGMENT	db	'ASSUME must be segment', FRAG, F_REGISTER, 0	;@17BC7
ERR_REGISTER_MUST_BE_AL	db	'Register must be AL or AX', 0	;@17BE0
ERR_REGISTER_MUST_BE_DX	db	'Register must be DX', 0	;@17BFA
ERR_ROTATE_COUNT_OUT_OF	db	'Rotate count out of range', 0	;@17C0E
ERR_ROTATE_COUNT_MUST_BE	db	'Rotate count must be constant or CL', 0	;@17C28
ERR_ILLEGAL_INSTRUCTION_FOR	db	FRAG, F_ILLEGAL, FRAG, F_INSTRUCTION, ' for currently selected processor(s)', 0	;@17C4C
ERR_EXPECTING_SEGMENT_OR_GROUP	db	FRAG, F_EXPECTING, 'segment or group quantity', 0	;@17C75
ERR_CANT_ADD_RELATIVE_QUANTITIES	db	"Can't add relative quantities", 0	;@17C91
ERR_CANT_SUBTRACT_DISSIMILAR	db	"Can't subtract dissimilar relative quantities", 0	;@17CAF
ERR_EXPECTING_OFFSET_QUANTITY	db	FRAG, F_EXPECTING, 'offset quantity', 0	;@17CDD
ERR_EXPECTING_OFFSET_OR_POINTER	db	FRAG, F_EXPECTING, 'offset or pointer quantity', 0	;@17CEF
ERR_RELATIVE_QUANTITY_ILLEGAL	db	'Relative quantity illegal', 0	;@17D0C
ERR_NAME_MUST_COME_FIRST	db	'Name must come first', 0	;@17D26
ERR_MODEL_MUST_BE_SPECIFIED	db	'Model must be specified first', 0	;@17D3B
ERR_NOT_EXPECTING_GROUP_OR	db	'Not expecting group or segment quantity', 0	;@17D59
ERR_ILLEGAL_WARNING_ID	db	FRAG, F_ILLEGAL, 'warning ID', 0	;@17D81
ERR_ASSUMING_SEGMENT_IS_32	db	'Assuming segment is 32-bit', 0	;@17D8E
ERR_EXPRESSION_TOO_COMPLEX	db	'Expression too complex', 0	;@17DA9
ERR_DIVIDE_BY_0	db	'Divide by 0', 0	;@17DC0
ERR_MISSING_OR_ILLEGAL_LANGUAGE	db	FRAG, F_MISSING, 'or illegal language ID', 0	;@17DCC
ERR_MAXIMUM_MACRO_EXPANSION_SIZE	db	'Maximum macro expansion size exceeded', 0	;@17DE5
ERR_RESERVED_WORD_USED_AS	db	'Reserved word used as symbol', 0	;@17E0B
ERR_MISSING_TEXT_MACRO	db	FRAG, F_MISSING, 'text macro', 0	;@17E28
ERR_STRING_TOO_LONG	db	'String too long', 0	;@17E35
ERR_NEED_QUOTED_STRING	db	FRAG, F_NEED, 'quoted string', 0	;@17E45
ERR_LABELS_CANT_START_WITH	db	"Labels can't start with numeric characters", 0	;@17E55
ERR_USE32_NOT_ALLOWED_WITHOUT	db	'USE32 not allowed without .386', 0	;@17E80
ERR_DIRECTIVE_IGNORED_IN_TURBO	db	'Directive ignored in Turbo Pascal model', 0	;@17E9F
ERR_CONSTANT_ASSUMED_TO_MEAN	db	'[Constant] assumed to mean immediate constant', 0	;@17EC7
ERR_SEGMENT_NAME_IS_SUPERFLUOUS	db	'Segment name is superfluous', 0	;@17EF5
ERR_TOO_MANY_USES_REGISTERS	db	'Too many USES', FRAG, F_REGISTER, 's', 0	;@17F11
ERR_MISSING_ARGUMENT_OR	db	FRAG, F_MISSING, 'argument or <', 0	;@17F22
ERR_MISSING_OPERAND_TRAILING	db	FRAG, F_MISSING, 'operand - trailing ? assumed', 0	;@17F32
ERR_USES_HAS_NO_EFFECT	db	'USES has no effect without language', 0	;@17F51
ERR_ONLY_ONE_STARTUP_SEQUENCE	db	'Only one startup sequence allowed', 0	;@17F75
ERR_ILLEGAL_SEGMENT_ADDRESS	db	FRAG, F_ILLEGAL, 'segment address', 0	;@17F97
ERR_NEAR_JUMP_OR_CALL	db	'Near jump or call to different CS', 0	;@17FA9
ERR_TEXT_MACRO_EXPANSION_EXCEEDS	db	'Text macro expansion exceeds maximum line length', 0	;@17FCB
ERR_GLOBAL_TYPE_DOESNT_MATCH	db	"Global type doesn't match symbol type", 0	;@17FFC
ERR_MODULE_IS_PASS_DEPENDENT	db	'Module is pass dependent - compatibility pass was done', 0	;@18022
ERR_SMART_CODE_GENERATION_MUST	db	'Smart code generation must be enabled', 0	;@18059
ERR_AUXILIARY_PROCESSOR	db	'Auxiliary processor incompatible with main processor', 0	;@1807F
ERR_SYMBOL_REDEFINED_OR_MOVED	db	'Symbol redefined or moved between passes', 0	;@180B4
ERR_32_BIT_VALUE_TRUNCATED	db	'32-bit value truncated to 16 bits', 0	;@180DD

; The message fragments (MESSAGE_FRAGMENTS).
FRAG_ERROR	db	'**Error** ', 0	;@180FF
FRAG_WARNING	db	'*Warning* ', 0	;@1810A
FRAG_FATAL	db	'**Fatal** ', 0	;@18115
FRAG_ILLEGAL	db	'Illegal ', 0	;@18120
FRAG_MISSING	db	'Missing ', 0	;@18129
FRAG_NEED	db	'Need ', 0	;@18132
FRAG_EXPECTING	db	'Expecting ', 0	;@18138
FRAG_REGISTER	db	' register', 0	;@18143
FRAG_INSTRUCTION	db	'instruction', 0	;@1814D
FRAG_EXPRESSION	db	'expression', 0	;@18159

; The prefixes of the error lines, and texts of the error and listing lines.
WARNING_PREFIX	db	FRAG, F_WARNING, 0	;@18164

; ERROR_PREFIX: Fragment 3, "**Error** ", as a message (02h, 3).
ERROR_PREFIX	db	FRAG, F_ERROR, 0	;@18167

; FATAL_PREFIX: Fragment 7, "**Fatal** ", as a message (02h, 7).
FATAL_PREFIX	db	FRAG, F_FATAL, 0	;@1816A

; COLON_SPACE_TEXT: The text ": ".
COLON_SPACE_TEXT	db	': ', 0	;@1816D

; BY_TEXT: The text " by ".
BY_TEXT	db	' by ', 0	;@18170

; H_BYTES_TEXT: The text "h bytes".
H_BYTES_TEXT	db	'h bytes', 0	;@18175
	db	0	;@1817D

; DEBUG_STREAM_HANDLERS: the writer of each kind of debug stream entry (object items of kind 5),
; by the entry's first byte (WRITE_DEBUG_STREAMS, TASMX2 @13AA9): ?DEBUG C comment bytes and
; their end, line numbers, scope begin and end (PROC/ENDP, ?DEBUG B/E), and three kinds of local
; symbol records. After it (DGROUP:1A80h, @18190) come 14 bytes, labelled DEBUG_STREAM_DATA here,
; the table OBJ_WRITE_FIXUP and OBJ_WRITE_MODEND read with XLAT by an object item's kind.
DEBUG_STREAM_HANDLERS	dw	offset STREAM_COMMENT, offset STREAM_COMMENT_END, offset STREAM_LINE	;@1817E
	dw	offset STREAM_LINE_STEP, offset STREAM_BEGIN_SCOPE, offset STREAM_END_SCOPE
	dw	offset STREAM_LOCALS, offset STREAM_LOCALS_2, offset STREAM_LOCALS_3
DEBUG_STREAM_DATA	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 2, 2	; (inferred name: the debug record writer passes 1A80h in BX)	;@18190

; COMPILE_PARAM_TEXTS: Address and length pairs of the compile parameter texts.
COMPILE_PARAM_TEXTS	dw	offset COMPILE_PARAM_1, 4	;@1819E
	dw	offset COMPILE_PARAM_2, 5
	dw	offset COMPILE_PARAM_3, 5
	dw	offset COMPILE_PARAM_4, 7
	dw	offset COMPILE_PARAM_5, 7
	dw	offset COMPILE_PARAM_6, 7
	dw	offset COMPILE_PARAM_7, 7

; COMPILE_PARAM_1..7: the bodies of the seven COMENT E3h records (Turbo Debugger type definitions of
; the types 18h to 1Eh) WRITE_COMPILE_PARAMS writes after the EAh record: no name, a size word, the
; type byte (2Ah, 24h, 23h) and any operands.
COMPILE_PARAM_1	db	0, 6, 0, 2Ah	;@181BA
COMPILE_PARAM_2	db	0, 0, 0, 24h, 0	;@181BE
COMPILE_PARAM_3	db	0, 0, 0, 24h, 1	;@181C3
COMPILE_PARAM_4	db	0, 0, 0, 23h, 0, 0, 0	;@181C8
COMPILE_PARAM_5	db	0, 0, 0, 23h, 0, 4, 0	;@181CF
COMPILE_PARAM_6	db	0, 0, 0, 23h, 0, 1, 0	;@181D6
COMPILE_PARAM_7	db	0, 0, 0, 23h, 0, 5, 0	;@181DD

; FIXUP_LOCATION_TYPES: The fixup location type and frame codes by kind of fixup (CL): three
; tables of 20h words, the first when DH is 2, the second otherwise, the third otherwise with /op
; (OPTION_FLAGS 100h) (NOTE_FIXUP_ITEMS, TASMX1 @03C0F).
FIXUP_LOCATION_TYPES	dw	0, 44h, 248h, 4Ch, 48h, 40h, 50h, 0, 0, 4, 208h, 0Ch, 8, 0, 10h, 0, 0, 54h, 248h, 4Ch, 48h, 40h	;@181E4
	dw	50h, 0, 0, 4, 208h, 0Ch, 8, 0, 10h, 0, 0, 45h, 448h, 4Dh, 48h, 40h, 50h, 0, 0, 5, 408h, 0Dh, 8, 0
	dw	10h, 0, 0, 55h, 448h, 4Dh, 48h, 40h, 50h, 0, 0, 5, 408h, 0Dh, 8, 0, 10h, 0, 0, 54h, 448h, 58h, 48h
	dw	40h, 50h, 0, 0, 14h, 408h, 18h, 8, 0, 10h, 0, 0, 54h, 448h, 58h, 48h, 40h, 50h, 0, 0, 14h, 408h
	dw	18h, 8, 0, 10h, 0

; FLOAT_POWERS: Powers of five as 10-byte reals by repeated squaring: 5^-1, 5^-2, 5^-4 .. 5^-4096
; (13, from 1B94h), then 5^1 .. 5^8192 (14, at 1C16h); with the decimal exponent also added to the
; binary one they scale by 10^n.
FLOAT_POWERS	db	0CDh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0FCh, 3Fh	;@182A4
	db	0Bh, 0D7h, 0A3h, 70h, 3Dh, 0Ah, 0D7h, 0A3h, 0FAh, 3Fh	;@182AE
	db	2Ch, 65h, 19h, 0E2h, 58h, 17h, 0B7h, 0D1h, 0F5h, 3Fh	;@182B8
	db	0FDh, 0CEh, 61h, 84h, 11h, 77h, 0CCh, 0ABh, 0ECh, 3Fh	;@182C2
	db	5Ch, 0E1h, 4Dh, 0C4h, 0BEh, 94h, 95h, 0E6h, 0D9h, 3Fh	;@182CC
	db	0BAh, 94h, 39h, 45h, 0ADh, 1Eh, 0B1h, 0CFh, 0B4h, 3Fh	;@182D6
	db	0A5h, 0E9h, 39h, 0A5h, 27h, 0EAh, 7Fh, 0A8h, 6Ah, 3Fh	;@182E0
	db	0A1h, 0E4h, 0BCh, 64h, 7Ch, 46h, 0D0h, 0DDh, 0D5h, 3Eh	;@182EA
	db	3Ah, 19h, 7Ah, 63h, 25h, 43h, 31h, 0C0h, 0ACh, 3Dh	;@182F4
	db	1Ch, 0D2h, 23h, 0DBh, 32h, 0EEh, 49h, 90h, 5Ah, 3Bh	;@182FE
	db	0BEh, 0C0h, 57h, 0DAh, 0A5h, 82h, 0A6h, 0A2h, 0B5h, 36h	;@18308
	db	0E4h, 2Dh, 36h, 34h, 4Fh, 53h, 0AEh, 0CEh, 6Bh, 2Dh	;@18312
	db	0DEh, 9Fh, 0CEh, 0D2h, 0C8h, 4, 0DDh, 0A6h, 0D8h, 1Ah	;@1831C
REAL_POS_POWERS	db	0, 0, 0, 0, 0, 0, 0, 0A0h, 1, 40h	;@18326
	db	0, 0, 0, 0, 0, 0, 0, 0C8h, 3, 40h	;@18330
	db	0, 0, 0, 0, 0, 0, 40h, 9Ch, 8, 40h	;@1833A
	db	0, 0, 0, 0, 0, 20h, 0BCh, 0BEh, 11h, 40h	;@18344
	db	0, 0, 0, 4, 0BFh, 0C9h, 1Bh, 8Eh, 24h, 40h	;@1834E
	db	9Eh, 0B5h, 70h, 2Bh, 0A8h, 0ADh, 0C5h, 9Dh, 49h, 40h	;@18358
	db	0D5h, 0A6h, 0CFh, 0FFh, 49h, 1Fh, 78h, 0C2h, 93h, 40h	;@18362
	db	0E0h, 8Ch, 0E9h, 80h, 0C9h, 47h, 0BAh, 93h, 28h, 41h	;@1836C
	db	8Eh, 0DEh, 0F9h, 9Dh, 0FBh, 0EBh, 7Eh, 0AAh, 51h, 42h	;@18376
	db	0C7h, 91h, 0Eh, 0A6h, 0AEh, 0A0h, 19h, 0E3h, 0A3h, 44h	;@18380
	db	17h, 0Ch, 75h, 81h, 86h, 75h, 76h, 0C9h, 48h, 49h	;@1838A
	db	0E5h, 5Dh, 3Dh, 0C5h, 5Dh, 3Bh, 8Bh, 9Eh, 92h, 52h	;@18394
	db	9Bh, 97h, 20h, 8Ah, 2, 52h, 60h, 0C4h, 25h, 65h	;@1839E
	db	1Ah, 21h, 0AFh, 7Fh, 0D1h, 0A1h, 0A3h, 96h, 4Ch, 8Ah	;@183A8

; A counted name, .TYPE, that REGISTERS_INIT makes a keyword (inferred name; it passes 1CA2h in BX
; and 1CA8h, the byte after, in SI).
DOT_TYPE_NAME	db	5, '.TYPE'	;@183B2
	db	0	;@183B8

; SIZE_CODES_BY_TYPE: The size code for a type given as its size in bytes (0 to 10: BYTE 1, WORD
; 2, DWORD 4, PWORD 6, QWORD 8, TBYTE 10; 0 for other sizes), read by SIZE_FROM_TYPE (M6 @0A5D0);
; NEAR and FAR (-1, -2) use SIZE_CODES_SPECIAL.
SIZE_CODES_BY_TYPE	db	0, 1, 2, 0, 3, 0, 5, 0, 4, 0, 6	;@183B9

; SIZE_CODES_SPECIAL: The size code for the special negative type values.
SIZE_CODES_SPECIAL	db	8, 9	;@183C4

; TYPE_NAME_VALUES: The value of each type name symbol as a term (TYPE_NAMES, indexed from
; FIRST_TYPE_SYMBOL by TERM_REGISTER_KIND and TERM_UNDEFINED): BYTE 1, WORD 2, DWORD 4, QWORD 8,
; PWORD 6, FWORD 6, TBYTE 10, NEAR 0FFFFh, FAR 0FFFEh, ? 0 (formerly REGISTER_VALUES).
TYPE_NAME_VALUES	dw	1, 2, 4, 8, 6, 6, 0Ah, 0FFFFh, 0FFFEh, 0	;@183C6

; MOV_SPECIAL_OPCODES: The 0F opcodes MOV uses for control, debug and test registers.
MOV_SPECIAL_OPCODES	dw	2000h, 2010h, 2018h, 2100h, 2108h, 2110h, 2118h, 2130h, 2138h, 2418h, 2420h, 2428h, 2430h, 2438h	;@183DA

; SEGMENT_PREFIXES: The segment override prefix of each segment register: ES CS SS DS FS GS.
SEGMENT_PREFIXES	db	26h, 2Eh, 36h, 3Eh, 64h, 65h	; (inferred name)	;@183F6

; FPU_SEG_FIXUPS_1: The first emulator fixup for each segment override of an FPU instruction.
FPU_SEG_FIXUPS_1	dw	567Ah, 5678h, 567Ch, 5676h, 0, 0	;@183FC

; FPU_SEG_FIXUPS_2: The second emulator fixup for each segment override of an FPU instruction.
FPU_SEG_FIXUPS_2	dw	0, 5684h, 5686h, 5682h, 0, 0	;@18408

; ADDR_REG_CODES: By register number AX..DI: SI 0, DI 1, BP 2, BX 3 (80h: not allowed), for XLAT;
; one register's r/m is its code XOR 4.
ADDR_REG_CODES	db	80h, 80h, 80h, 3, 80h, 2, 0, 1	; (inferred name)	;@18414

; ADDR_RM_CODES: By index code*4 + base code: the pair's r/m XOR 4 (80h: not allowed), for XLAT.
ADDR_RM_CODES	db	80h, 80h, 6, 4, 80h, 80h, 7, 5, 6, 7, 80h, 80h, 4, 5, 80h, 80h	; (inferred name)	;@1841C

; OPERAND_TEXT_HANDLERS: The writer of an operand's listing text by its kind.
OPERAND_TEXT_HANDLERS	dw	offset WRITE_OFFSET_OPERAND, offset WRITE_OFFSET_OPERAND	;@1842C
	dw	offset WRITE_SEGMENT_OPERAND, offset WRITE_SEGMENT_OPERAND
	dw	offset WRITE_NAME_PLUS_OFFSET, offset WRITE_OFFSET_OPERAND
	dw	offset WRITE_OFFSET_OPERAND

; TERM_KIND_HANDLERS: The term handler for each kind of symbol.
TERM_KIND_HANDLERS	dw	offset TERM_UNDEFINED, offset TERM_REGISTER_KIND, offset TERM_REGISTER_KIND	;@1843A
	dw	offset TERM_STRUCTURE, offset TERM_STRUC_MEMBER, offset TERM_SEGMENT_OR_GROUP
	dw	offset TERM_SEGMENT_OR_GROUP, offset TERM_REGISTER_KIND, offset TERM_EQUALS_VALUE
	dw	offset TERM_EXTERNAL, offset TERM_RECORD_FIELD, offset TERM_DIGIT_NAME
	dw	offset TERM_EQU_VALUE, offset TERM_RECORD, offset TERM_REGISTER_KIND
	dw	offset TERM_NEAR_LABEL, offset TERM_SEGMENT_NAME

; PROCBEGIN_NAME: The names of the source records the generated lines are read from: PROCBEGIN
; (entry code), PROCEND (exit code), STARTUP (STARTUPCODE), END (END @Startup).
PROCBEGIN_NAME	db	'PROCBEGIN'	;@1845C

; PROCEND_NAME: "PROCEND", 7 letters: the exit code's source name.
PROCEND_NAME	db	'PROCEND'	;@18465

; STARTUP_NAME: "STARTUP", 7 letters: STARTUPCODE's.
STARTUP_NAME	db	'STARTUP'	;@1846C

; END_NAME: "END", 3 letters: END @Startup's.
END_NAME	db	'END'	;@18473

; TXT_PUSH_BP: the code lines of the generated PROC entry and exit code and of STARTUPCODE that TASM
; queues as source text: each line ends in 0Dh; 0 marks where an operand goes.
TXT_PUSH_BP	db	9, 'PUSH', 9, 'BP', 0Dh	;@18476
TXT_MOV_BP_SP	db	9, 'MOV', 9, 'BP,SP', 0Dh	;@1847F
TXT_PUSH_DS	db	9, 'PUSH', 9, 'DS', 0Dh	;@1848A
TXT_POP_AX	db	9, 'POP', 9, 'AX', 0Dh	;@18493
TXT_XCHG_AX_AX	db	9, 'XCHG', 9, 'AX,AX', 0Dh	;@1849B
TXT_INC_BP	db	9, 'INC', 9, 'BP', 0Dh	;@184A7
TXT_MOV_DS_AX	db	9, 'MOV', 9, 'DS,AX', 0Dh	;@184AF
TXT_SUB_BP_2	db	9, 'SUB', 9, 'BP,2', 0Dh	;@184BA
TXT_POP_DS	db	9, 'POP', 9, 'DS', 0Dh	;@184C4
TXT_DEC_BP	db	9, 'DEC', 9, 'BP', 0Dh	;@184CC
TXT_SUB_SP	db	9, 'SUB', 9, 'SP,'	;@184D4
; PROLOG_SUB_SP_VALUE: The hex digits of "SUB SP,0000h" in the entry code, filled in by
; PUT_HEX_WORD.
PROLOG_SUB_SP_VALUE	db	'0000h', 0Dh	;@184DC
TXT_ENTERW	db	9, 'ENTERW', 9	;@184E2
; PROLOG_ENTERW_VALUE: The hex digits of "ENTERW 0000h,0", filled in by PUT_HEX_WORD.
PROLOG_ENTERW_VALUE	db	'0000h,0', 0Dh	;@184EA
TXT_PUSH	db	9, 'PUSH', 9, 0	;@184F2
TXT_POP	db	9, 'POP', 9, 0	;@184F9

; TXT_MOV_SP_BP: The text " MOV SP,BP".
TXT_MOV_SP_BP	db	9, 'MOV', 9, 'SP,BP', 0Dh	;@184FF

; TXT_POP_BP: The line "POP BP" (tab separated, ended by 0Dh) of the exit code. It goes on with
; the line LEAVEW (TXT_LEAVEW, 1E02h, EPILOG_FRAME for 186 or later code, MODE_FLAGS 2) and "RET"
; plus a tab (TXT_RET, 1E0Ah, EPILOG_RET), whose operand is EPILOG_RET_VALUE.
TXT_POP_BP	db	9, 'POP', 9, 'BP', 0Dh	;@1850A
TXT_LEAVEW	db	9, 'LEAVEW', 0Dh	;@18512
TXT_RET	db	9, 'RET', 9	;@1851A
; EPILOG_RET_VALUE: The hex digits of "RET 0000h", filled in by PUT_HEX_WORD.
EPILOG_RET_VALUE	db	'0000h', 0Dh	;@1851F
TXT_ORG_100H	db	9, 'ORG', 9, '100h', 0Dh	;@18525
TXT_END_STARTUP	db	9, 'END @Startup', 0Dh	;@1852F
TXT_STARTUP	db	'@Startup:', 0Dh	;@1853D
TXT_MOV_DX_DATA	db	9, 'MOV', 9, 'DX,@data', 0Dh	;@18547
TXT_MOV_DS_DX	db	9, 'MOV', 9, 'DS,DX', 0Dh	;@18555
TXT_MOV_BX_SS	db	9, 'MOV', 9, 'BX,SS', 0Dh	;@18560
TXT_SUB_BX_DX	db	9, 'SUB', 9, 'BX,DX', 0Dh	;@1856B
TXT_SHL_BX_1	db	9, 'SHL', 9, 'BX,1', 0Dh	;@18576
TXT_SHL_BX_4	db	9, 'SHL', 9, 'BX,4', 0Dh	;@18580
TXT_CLI	db	9, 'CLI', 0Dh	;@1858A
TXT_MOV_SS_DX	db	9, 'MOV', 9, 'SS,DX', 0Dh	;@1858F
TXT_ADD_SP_BX	db	9, 'ADD', 9, 'SP,BX', 0Dh	;@1859A
TXT_STI	db	9, 'STI', 0Dh	;@185A5

; The lists of those lines, each ending in 0; some lists start inside others (inferred names,
; from the lines they hold; the code passes these offsets in BX).
PROLOG_FRAME_LINES	dw	offset TXT_PUSH_BP, offset TXT_MOV_BP_SP, 0	;@185AA

; PROLOG_WINDOWS_LINES: The Windows entry code (PROLOG_WINDOWS).
PROLOG_WINDOWS_LINES	dw	offset TXT_PUSH_DS, offset TXT_POP_AX, offset TXT_XCHG_AX_AX, offset TXT_INC_BP, offset TXT_PUSH_BP	;@185B0
	dw	offset TXT_MOV_BP_SP, offset TXT_PUSH_DS, offset TXT_MOV_DS_AX, 0

; PROLOG_INC_BP_LINES: INC BP, then the frame (PROLOG_INC_BP: the odd far entry codes).
PROLOG_INC_BP_LINES	dw	offset TXT_INC_BP, offset TXT_PUSH_BP, offset TXT_MOV_BP_SP, 0	;@185C2

; EPILOG_LOCALS_LINES: SUB BP,2 and MOV SP,BP: the start of a far WINDOWS procedure's exit when it
; has locals (EPILOG_WINDOWS).
EPILOG_LOCALS_LINES	dw	offset TXT_SUB_BP_2, offset TXT_MOV_SP_BP, 0	;@185CA

; EPILOG_WINDOWS_LINES: The Windows exit code.
EPILOG_WINDOWS_LINES	dw	offset TXT_POP_DS	;@185D0
LINES_ODD_EPILOG	dw	offset TXT_POP_BP, offset TXT_DEC_BP, 0	;@185D2

; STARTUP_TINY_LINES: STARTUPCODE in the tiny model: ORG 100h first (MODEL_AND_LANGUAGE 4).
STARTUP_TINY_LINES	dw	offset TXT_ORG_100H	;@185D8

; STARTUP_LABEL_LINES: STARTUPCODE with only the label (MODEL_AND_LANGUAGE 80h).
STARTUP_LABEL_LINES	dw	offset TXT_STARTUP, 0	;@185DA

; STARTUP_DS_LINES: STARTUPCODE: the label, DS loaded with @data.
STARTUP_DS_LINES	dw	offset TXT_STARTUP, offset TXT_MOV_DX_DATA, offset TXT_MOV_DS_DX, 0	;@185DE

; STARTUP_SS_LINES: STARTUPCODE: SS made DGROUP (8086: four SHL BX,1).
STARTUP_SS_LINES	dw	offset TXT_MOV_BX_SS, offset TXT_SUB_BX_DX, offset TXT_SHL_BX_1, offset TXT_SHL_BX_1	;@185E6
	dw	offset TXT_SHL_BX_1, offset TXT_SHL_BX_1, offset TXT_CLI, offset TXT_MOV_SS_DX, offset TXT_ADD_SP_BX
	dw	offset TXT_STI, 0

; STARTUP_SS_286_LINES: The same with SHL BX,4 (MODE_FLAGS 2: 186 or later instructions).
STARTUP_SS_286_LINES	dw	offset TXT_MOV_BX_SS, offset TXT_SUB_BX_DX, offset TXT_SHL_BX_4, offset TXT_MOV_SS_DX	;@185FC
	dw	offset TXT_ADD_SP_BX, 0

; PROLOG_HANDLERS: The entry code handler for each prolog type.
PROLOG_HANDLERS	dw	offset PROLOG_NORMAL, offset PROLOG_WINDOWS, offset PROLOG_ODDNEAR	;@18608
	dw	offset PROLOG_ODDFAR

; EPILOG_HANDLERS: The exit code handler for each prolog type.
EPILOG_HANDLERS	dw	offset EPILOG_NORMAL, offset EPILOG_WINDOWS, offset EPILOG_ODDNEAR	;@18610
	dw	offset EPILOG_ODDFAR

; MEMBER_CHAIN_HANDLERS: The handlers of the words EXPR_MEMBER_CHAIN takes at the start of a term
; (the 6 keywords from KW_LBRACKET): "[" and "(" (also the index parts after a term), LENGTH,
; SIZE, MASK and WIDTH; any other token goes to EXPR_TERM. "." members do not go through it.
MEMBER_CHAIN_HANDLERS	dw	offset OP_BRACKET, offset OP_PAREN, offset OP_LENGTH, offset OP_SIZE, offset OP_MASK	;@18618
	dw	offset OP_WIDTH

; UNARY_OP_HANDLERS: The handler of each unary operator.
UNARY_OP_HANDLERS	dw	offset UNARY_TYPE, offset UNARY_HIGH, offset UNARY_LOW, offset UNARY_OFFSET	;@18624
	dw	offset UNARY_SEG, offset UNARY_THIS

; TERM_OP_HANDLERS: The handler of each keyword operator in a term.
TERM_OP_HANDLERS	dw	offset TERM_OFFSET, offset TERM_SEG, offset TERM_THIS, offset TERM_BRACKET	;@18630
	dw	offset TERM_PAREN, offset TERM_LENGTH, offset TERM_SIZE, offset TERM_MASK
	dw	offset TERM_WIDTH

; MUL_OP_HANDLERS: The handler of each multiplying operator.
MUL_OP_HANDLERS	dw	offset OP_MUL, offset OP_DIV, offset OP_MOD, offset OP_SHL, offset OP_SHR	;@18642

; RELATIONAL_OP_HANDLERS: The handler of each relational operator.
RELATIONAL_OP_HANDLERS	dw	offset OP_EQ, offset OP_NE, offset OP_LT, offset OP_LE, offset OP_GT, offset OP_GE	;@1864C

; TYPE_PREFIX_HANDLERS: The handler of each type keyword before an operand.
TYPE_PREFIX_HANDLERS	dw	offset TYPE_UNKNOWN, offset TYPE_BYTE, offset TYPE_WORD, offset TYPE_DWORD	;@18658
	dw	offset TYPE_QWORD, offset TYPE_PWORD, offset TYPE_PWORD, offset TYPE_TBYTE
	dw	offset TYPE_SHORT, offset TYPE_NEAR, offset TYPE_FAR, offset TYPE_PROC
	dw	offset TYPE_DATAPTR, offset TYPE_CODEPTR

; DATA_ITEM_HANDLERS: The routine that assembles one value of each data size, DB to DT, by the type code less 21h.
DATA_ITEM_HANDLERS	dw	offset DATA_ITEM_DB, offset DATA_ITEM_DW, offset DATA_ITEM_DD, offset DATA_ITEM_DQ	;@18674
	dw	offset DATA_ITEM_DF, offset DATA_ITEM_DT

; DATA_RESERVE_HANDLERS: The routine that reserves one uninitialized item of each data size, DB to DT, by the type code less 21h.
DATA_RESERVE_HANDLERS	dw	offset RESERVE_1, offset RESERVE_2, offset RESERVE_4, offset RESERVE_8	;@18680
	dw	offset RESERVE_6, offset RESERVE_10

; INIT_VALUE_HANDLERS: The data value routine for a structure member of each size 0 to 10, ERROR_STRUCT_OVERRIDE for sizes no data item has.
INIT_VALUE_HANDLERS	dw	offset ERROR_STRUCT_OVERRIDE, offset DATA_ITEM_DB, offset DATA_ITEM_DW	;@1868C
	dw	offset ERROR_STRUCT_OVERRIDE, offset DATA_ITEM_DD, offset ERROR_STRUCT_OVERRIDE
	dw	offset DATA_ITEM_DF, offset ERROR_STRUCT_OVERRIDE, offset DATA_ITEM_DQ
	dw	offset ERROR_STRUCT_OVERRIDE, offset DATA_ITEM_DT

; DATA_VALUE_HANDLERS: Tables of handlers, five words each: here the debug type routine of each
; pointer kind of data (DATA_VALUE_KIND; DATA_ITEM_DEBUG_TYPE); then FOR_EACH_MEMBER's routine
; tables by entry kind (DUP block, data bytes, reserved room, fixup, nested data list), each with
; a label of its own in TASMX3: 1F9Ch initialize from a "<...>" list, 1FA6h a DUP block given a
; value, 1FB0h sizes, 1FBAh and 1FC4h defaults, 1FCEh and 1FD8h pass an initializer over, 1FE2h
; holds data; and at 1FECh the word 20h (a blank, INIT_DATA_DEFAULT).
DATA_VALUE_HANDLERS	dw	offset DATA_DEBUG_TYPE, offset DATA_DEBUG_NEAR_PTR, offset DATA_DEBUG_FAR_PTR	;@186A2
	dw	offset DATA_DEBUG_NEAR32_PTR, offset DATA_DEBUG_FAR32_PTR

; MEMBER_INIT_ROUTINES (inferred name): FOR_EACH_MEMBER's table at 1F9Ch (SI), one routine per
; entry kind (DUP block, data bytes, reserved room, fixup, nested data list): a structure's data
; entries initialized from its "<...>" list (the structure value handler, INIT_UNION_DEFAULT)
; (formerly MEMBER_DEFAULT_ROUTINES).
MEMBER_INIT_ROUTINES	dw	offset INIT_DUP_BLOCK, offset INIT_COPY_VALUE, offset INIT_RESERVED	;@186AC
	dw	offset INIT_ADDRESS, offset INIT_UNION_DEFAULT

; MEMBER_VALUE_ROUTINES (inferred name): FOR_EACH_MEMBER's table at 1FA6h (SI), one routine per
; entry kind as at 1F9Ch: the entries of a DUP block given a value (INIT_DUP_BLOCK).
MEMBER_VALUE_ROUTINES	dw	offset INIT_DUP_VALUE, offset INIT_DATA_VALUE, offset INIT_DATA_VALUE	;@186B6
	dw	offset INIT_ADDRESS_VALUE, offset STOP_MEMBER_WALK

; MEMBER_SIZE_ROUTINES (inferred name): FOR_EACH_MEMBER's table at 1FB0h (SI), one routine per
; entry kind as at 1F9Ch: the entries' sizes added up (INIT_MEMBER_SIZE).
MEMBER_SIZE_ROUTINES	dw	offset MEMBER_SIZE_DUP, offset MEMBER_SIZE_DATA, offset MEMBER_SIZE_DATA	;@186C0
	dw	offset MEMBER_SIZE_SKIP, offset STOP_MEMBER_WALK

; STRUC_DEFAULT_ROUTINES (inferred name): FOR_EACH_MEMBER's table at 1FBAh (SI), one routine per
; entry kind as at 1F9Ch: entries emitted with their defaults (a DUP block's contents; also used
; by INIT_DUP_BLOCK, EMIT_STRUC_MEMBER and EMIT_UNION_MEMBER).
STRUC_DEFAULT_ROUTINES	dw	offset EMIT_DUP_DEFAULTS, offset INIT_COPY_VALUE, offset INIT_RESERVED	;@186CA
	dw	offset INIT_ADDRESS, offset STOP_MEMBER_WALK

; MEMBER_EMIT_ROUTINES (inferred name): FOR_EACH_MEMBER's table at 1FC4h (SI), one routine per
; entry kind as at 1F9Ch: a nested data list's defaults (INIT_UNION_DEFAULT), each entry placed at
; its offset from the instance start.
MEMBER_EMIT_ROUTINES	dw	offset EMIT_STRUC_MEMBER, offset INIT_COPY_VALUE, offset INIT_RESERVED	;@186D4
	dw	offset INIT_ADDRESS, offset EMIT_UNION_MEMBER

; MEMBER_SKIP_ROUTINES (inferred name): FOR_EACH_MEMBER's table at 1FCEh (SI), one routine per
; entry kind as at 1F9Ch: the items for a DUP block's entries passed over (INIT_DUP_BLOCK, when the
; location counter is already past the block; SKIP_INIT_STRUC, SKIP_INIT_UNION).
MEMBER_SKIP_ROUTINES	dw	offset SKIP_INIT_VALUE, offset SKIP_INIT_VALUE, offset SKIP_INIT_VALUE	;@186DE
	dw	offset INIT_ADDRESS_VALUE, offset STOP_MEMBER_WALK

; NESTED_SKIP_ROUTINES (inferred name): FOR_EACH_MEMBER's table at 1FD8h (SI), one routine per
; entry kind as at 1F9Ch: a nested data list's initializer passed over (INIT_UNION_DEFAULT, when
; STRUC_FILL_GAP_2 fails).
NESTED_SKIP_ROUTINES	dw	offset SKIP_INIT_STRUC, offset CONTINUE_MEMBER_WALK, offset CONTINUE_MEMBER_WALK	;@186E8
	dw	offset CONTINUE_MEMBER_WALK, offset SKIP_INIT_UNION

; MEMBER_DATA_ROUTINES (inferred name): FOR_EACH_MEMBER's table at 1FE2h (SI), one routine per
; entry kind as at 1F9Ch: carry when the entries hold data (STRUC_HAS_DATA); then at 1FECh the
; word 20h (a blank, INIT_DATA_DEFAULT).
MEMBER_DATA_ROUTINES	dw	offset STRUC_HAS_DATA, offset MEMBER_HAS_DATA, offset MEMBER_HAS_NO_DATA	;@186F2
	dw	offset MEMBER_HAS_DATA, offset STRUC_HAS_DATA
	db	20h, 0

; ALIGN_CHECK_HANDLERS: The alignment check for each segment alignment.
ALIGN_CHECK_HANDLERS	dw	offset ALIGN_CHECK_NONE, offset ALIGN_CHECK_BYTE, offset ALIGN_CHECK_WORD	;@186FE
	dw	offset ALIGN_CHECK_DWORD, offset ALIGN_CHECK_DWORD

; FRAME_ITEM_HANDLERS: The debug type of an ARG or LOCAL item (DEFINE_FRAME_ITEM, M6 @0ED5C) by
; its pointer kind (ITEM_PTR_KIND): the plain type, or a near, far, near 32-bit or far 48-bit
; pointer to ITEM_PTR_TARGET_TYPE; each handler returns the type index in BX.
FRAME_ITEM_HANDLERS	dw	offset NAMED_DEBUG_TYPE, offset NAMED_DEBUG_NEAR_PTR, offset NAMED_DEBUG_FAR_PTR	;@18708
	dw	offset NAMED_DEBUG_NEAR32_PTR, offset NAMED_DEBUG_FAR32_PTR

; WARNING_CLASS_BITS: The bit of each warning class name.
WARNING_CLASS_BITS	db	1, 0, 4, 0, 8, 0, 10h, 0, 40h, 0, 0, 1, 0, 2, 0, 4	;@18712
	db	0, 8, 0, 10h, 0, 20h, 0, 40h, 0, 80h, 2, 0, 20h, 0, 80h, 0

; SEGMENT_ATTR_HANDLERS: The handler of each SEGMENT attribute.
SEGMENT_ATTR_HANDLERS	dw	offset SEGATTR_BYTE, offset SEGATTR_WORD, offset SEGATTR_DWORD, offset SEGATTR_PARA	;@18732
	dw	offset SEGATTR_PAGE, offset SEGATTR_PRIVATE, offset SEGATTR_PUBLIC
	dw	offset SEGATTR_STACK, offset SEGATTR_COMMON, offset SEGATTR_MEMORY
	dw	offset SEGATTR_AT, offset SEGATTR_USE16, offset SEGATTR_USE32
	dw	offset SEGATTR_VIRTUAL, offset SEGATTR_MEMPAGE, offset SEGATTR_READONLY
	dw	offset SEGATTR_EXECONLY, offset SEGATTR_EXECREAD, offset SEGATTR_READWRITE

; QDEBUG_HANDLERS: The handler of each ?DEBUG directive word.
QDEBUG_HANDLERS	dw	offset QDEBUG_C, offset QDEBUG_B, offset QDEBUG_E, offset QDEBUG_L, offset QDEBUG_S	;@18758
	dw	offset QDEBUG_F

; MODEL_WORD_HANDLERS: The handler of each MODEL model and stack option.
MODEL_WORD_HANDLERS	dw	offset MODEL_FARSTACK, offset MODEL_NEARSTACK, offset MODEL_TINY, offset MODEL_SMALL	;@18764
	dw	offset MODEL_MEDIUM, offset MODEL_COMPACT, offset MODEL_LARGE, offset MODEL_HUGE
	dw	offset MODEL_TCHUGE, offset MODEL_TPASCAL

; MODEL_STACKOPT_HANDLERS: The handlers of the stack option (FARSTACK, NEARSTACK) that MODEL takes
; after its language field (MODEL_DGROUP, M6 @0CA9A): STACKOPT_FARSTACK and STACKOPT_NEARSTACK set
; or clear RADIX_AND_STACK_FLAGS 40h, then MODEL_ASSUMES (formerly MODEL_DGROUP_HANDLERS).
MODEL_STACKOPT_HANDLERS	dw	offset STACKOPT_FARSTACK, offset STACKOPT_NEARSTACK	;@18778

; LANGUAGE_CODES: The language code bits for each language name.
LANGUAGE_CODES	db	50h, 30h, 30h, 30h, 0, 10h	;@1877C

; The CALL statement's name and code lines (inferred: CALL_STATEMENT uses 2072h-2088h).
CALLPROC_NAME	db	'CALLPROC'	;@18782

; CALL_TEXT: The text " CALL ".
CALL_TEXT	db	9, 'CALL', 9, 0	;@1878A

; PUSH_TEXT: The text " PUSH ".
PUSH_TEXT	db	9, 'PUSH', 9, 0	;@18791

; ADD_SP_TEXT: The text " ADD SP,0000h".
ADD_SP_TEXT	db	9, 'ADD', 9, 'SP,'	;@18798
; ADD_SP_VALUE: The hex digits of "ADD SP,0000h" after an extended CALL, filled in by PUT_HEX_WORD.
ADD_SP_VALUE	db	'0000h', 0Dh	;@187A0

; INIT_DATA_AREAS: pairs of far pointers to the areas TASM.EXE's ASSEMBLE_INIT gives to the heap
; after start-up (MEMORY_PARAGRAPHS, by INIT_MEMORY_FLAGS): DGROUP from LAYOUT_PAGE_HEADINGS up to
; 605h (the listing's tables and texts), the listing code (LIST_INIT..SYMBOLS_INIT), DGROUP from
; STATEMENT_KEYWORDS up to the end of the initialized data (the keyword lists). In TASMX no code
; reads them: ASSEMBLE_INIT stores INIT_MEMORY_FLAGS but never tests it.
INIT_DATA_AREAS	dw	offset LAYOUT_PAGE_HEADINGS, SEG5	;@187A6
	dw	offset LIST_TEXTS_END, SEG5
	dd	LIST_INIT
	dd	SYMBOLS_INIT
	dw	offset STATEMENT_KEYWORDS, SEG5
	dw	offset DATA_END, SEG5

; The texts of the predefined equates (??date, ??time, ??filename, ??version), filled in at the
; start of each assembly (labels inferred from the offsets the code fills).
DATE_EQU_TEXT	db	'??date equ "'	;@187BE

; DATE_TEXT: The first two-digit field of ??date in the country's date order (month for the USA
; order).
DATE_TEXT	db	'mm'	;@187CA

; DATE_EQU_SEPARATOR1: First date separator character in the ??date equate text, from the country settings.
DATE_EQU_SEPARATOR1	db	'/'	;@187CC

; DATE_EQU_FIELD2: Second two digit field of the ??date equate text, in the country's date order.
DATE_EQU_FIELD2	db	'dd'	;@187CD

; DATE_EQU_SEPARATOR2: Second date separator character in the ??date equate text.
DATE_EQU_SEPARATOR2	db	'/'	;@187CF

; DATE_EQU_FIELD3: Third two digit field of the ??date equate text, in the country's date order.
DATE_EQU_FIELD3	db	'yy"', 0Dh	;@187D0

; TIME_EQU_TEXT: The text "??time equ "hh:mm:ss"".
TIME_EQU_TEXT	db	'??time equ "'	;@187D4

; TIME_EQU_HOURS: Hours digits of the ??time equate text.
TIME_EQU_HOURS	db	'hh'	;@187E0

; TIME_EQU_SEPARATOR1: First time separator character in the ??time equate text.
TIME_EQU_SEPARATOR1	db	':'	;@187E2

; TIME_EQU_MINUTES: Minutes digits of the ??time equate text.
TIME_EQU_MINUTES	db	'mm'	;@187E3

; TIME_EQU_SEPARATOR2: Second time separator character in the ??time equate text.
TIME_EQU_SEPARATOR2	db	':'	;@187E5

; TIME_EQU_SECONDS: Seconds digits of the ??time equate text.
TIME_EQU_SECONDS	db	'ss"', 0Dh	;@187E6

; FILENAME_EQU_TEXT: The text "??filename equ "nnnnnnnn"".
FILENAME_EQU_TEXT	db	'??filename equ "'	;@187EA

; FILENAME_EQU_NAME: The 8 characters of the ??filename equate's value, filled in with the module name.
FILENAME_EQU_NAME	db	'nnnnnnnn"', 0Dh	;@187FA

; VERSION_EQU_TEXT: The text "??version equ xx*256+yy".
VERSION_EQU_TEXT	db	'??version equ '	;@18804

; VERSION_EQU_MAJOR: Major version digits (the xx of xx*256+yy) in the ??version equate text.
VERSION_EQU_MAJOR	db	'xx*256+'	;@18812

; VERSION_EQU_MINOR: Minor version digits (the yy of xx*256+yy) in the ??version equate text.
VERSION_EQU_MINOR	db	'yy', 0Dh	;@18819

; CPU_EQU_VALUE_TEXT: The text of @Cpu's value ("0101H" at first), written by SET_CPU_EQUATE with
; PUT_HEX_WORD_2.
CPU_EQU_VALUE_TEXT	db	'0101H', 0	;@1881C

; NAMED_STATEMENT_TABLE: Jump table of handlers for statements whose name comes first, such as name EQU and name SIZESTR.
NAMED_STATEMENT_TABLE	dw	offset NAMED_SIZESTR, offset NAMED_CATSTR, offset NAMED_SUBSTR, offset NAMED_INSTR	;@18822
	dw	offset NAMED_COLON, offset NAMED_EQUALS, offset NAMED_DB, offset NAMED_DW
	dw	offset NAMED_DD, offset NAMED_EQU, offset NAMED_DQ, offset NAMED_DP, offset NAMED_DP
	dw	offset NAMED_DT, offset NAMED_PROC, offset NAMED_ENDP, offset NAMED_LABEL
	dw	offset NAMED_SEGMENT, offset ENDS_STATEMENT, offset NAMED_GROUP, offset NAMED_MACRO
	dw	offset NAMED_STRUC, offset NAMED_RECORD, offset NAMED_UNION

; STATEMENT_HANDLER_TABLE: Jump table of directive and instruction handlers indexed by keyword number.
STATEMENT_HANDLER_TABLE	dw	offset DIR_COMMENT, offset DIR_ERR, offset DIR_ERRIF, offset DIR_ERRIFE	;@18852
	dw	offset DIR_ERRIF1, offset DIR_ERRIF2, offset DIR_ERRIFB, offset DIR_ERRIFDEF
	dw	offset DIR_ERRIFDIF, offset DIR_ERRIFIDN, offset DIR_ERRIFNB, offset DIR_ERRIFNDEF
	dw	offset DIR_ERRIFDIFI, offset DIR_ERRIFIDNI, offset DIR_PCT_OUT, offset DIR_TITLE
	dw	offset DIR_SUBTTL, offset DIR_PCT, offset DIR_IF, offset DIR_IFE, offset DIR_IF1
	dw	offset DIR_IF2, offset DIR_IFB, offset DIR_IFDEF, offset DIR_IFDIF, offset DIR_IFIDN
	dw	offset DIR_IFNB, offset DIR_IFNDEF, offset DIR_IFDIFI, offset DIR_IFIDNI
	dw	offset DIR_ELSEIF, offset DIR_ELSEIFE, offset DIR_ELSEIF1, offset DIR_ELSEIF2
	dw	offset DIR_ELSEIFB, offset DIR_ELSEIFDEF, offset DIR_ELSEIFDIF, offset DIR_ELSEIFIDN
	dw	offset DIR_ELSEIFNB, offset DIR_ELSEIFNDEF, offset DIR_ELSEIFDIFI
	dw	offset DIR_ELSEIFIDNI, offset DIR_INCLUDE, offset DIR_INCLUDELIB, offset DIR_NAME
	dw	offset DIR_EXTRN, offset DIR_PUBLIC, offset DIR_COMM, offset DIR_GLOBAL
	dw	offset DIR_PUBLICDLL, offset DIR_DB, offset DIR_DW, offset DIR_DD, offset DIR_DQ
	dw	offset DIR_DP, offset DIR_DP, offset DIR_DT, offset INS_ADD, offset INS_OR
	dw	offset INS_ADC, offset INS_SBB, offset INS_AND, offset INS_SUB, offset INS_XOR
	dw	offset INS_CMP, offset INS_XCHG, offset INS_TEST, offset INS_MOV, offset INS_ESC
	dw	offset INS_JMP, offset INS_CALL, offset INS_INT, offset INS_INC, offset INS_DEC
	dw	offset INS_PUSH, offset INS_POP, offset INS_AAD, offset INS_AAM, offset INS_IN
	dw	offset INS_OUT, offset INS_LEA, offset INS_LDS, offset INS_LES, offset INS_DIV
	dw	offset INS_MUL, offset INS_IDIV, offset INS_IMUL, offset INS_NEG, offset INS_NOT
	dw	offset INS_ROL, offset INS_ROR, offset INS_SAL, offset INS_SAL, offset INS_SAR
	dw	offset INS_SHR, offset INS_RCL, offset INS_RCR, offset INS_AAA, offset INS_AAS
	dw	offset INS_CBW, offset INS_CLC, offset INS_CLD, offset INS_CLI, offset INS_CMC
	dw	offset INS_CMPSB, offset INS_CMPSW, offset INS_CWD, offset INS_DAA, offset INS_DAS
	dw	offset INS_HLT, offset INS_INTO, offset INS_IRET, offset INS_LAHF, offset INS_LODSB
	dw	offset INS_LODSW, offset INS_MOVSB, offset INS_MOVSW, offset INS_NOP
	dw	offset INS_POPF, offset INS_PUSHF, offset INS_SAHF, offset INS_SCASB
	dw	offset INS_SCASW, offset INS_STC, offset INS_STD, offset INS_STI, offset INS_STOSB
	dw	offset INS_STOSW, offset INS_WAIT, offset INS_XLATB, offset INS_STOS
	dw	offset INS_SCAS, offset INS_LODS, offset INS_XLAT, offset INS_MOVS, offset INS_CMPS
	dw	offset INS_LOCK, offset INS_REP, offset INS_REP, offset INS_REP, offset INS_REPNE
	dw	offset INS_REPNE, offset INS_SEGCS, offset INS_SEGDS, offset INS_SEGSS
	dw	offset INS_SEGES, offset INS_SEGFS, offset INS_SEGGS, offset INS_RET
	dw	offset INS_RETN, offset INS_RETF, offset INS_RETCODE, offset INS_JA, offset INS_JA
	dw	offset INS_JAE, offset INS_JAE, offset INS_JAE, offset INS_JB, offset INS_JB
	dw	offset INS_JB, offset INS_JBE, offset INS_JBE, offset INS_JCXZ, offset INS_JE
	dw	offset INS_JE, offset INS_JG, offset INS_JG, offset INS_JGE, offset INS_JGE
	dw	offset INS_JL, offset INS_JL, offset INS_JLE, offset INS_JLE, offset INS_JNE
	dw	offset INS_JNE, offset INS_JNO, offset INS_JNS, offset INS_JNP, offset INS_JNP
	dw	offset INS_JO, offset INS_JP, offset INS_JP, offset INS_JS, offset INS_LOOP
	dw	offset INS_LOOPE, offset INS_LOOPE, offset INS_LOOPNE, offset INS_LOOPNE
	dw	offset INS_LOOPW, offset INS_LOOPWE, offset INS_LOOPWE, offset INS_LOOPWNE
	dw	offset INS_LOOPWNE, offset INS_FADD, offset INS_FDIV, offset INS_FDIVR
	dw	offset INS_FMUL, offset INS_FSUB, offset INS_FSUBR, offset INS_FCOM
	dw	offset INS_FCOMP, offset INS_FST, offset INS_F2XM1, offset INS_FABS, offset INS_FCHS
	dw	offset INS_FCLEX, offset INS_FDECSTP, offset INS_FDISI, offset INS_FENI
	dw	offset INS_FINCSTP, offset INS_FINIT, offset INS_FLD1, offset INS_FLDL2E
	dw	offset INS_FLDL2T, offset INS_FLDLG2, offset INS_FLDLN2, offset INS_FLDPI
	dw	offset INS_FLDZ, offset INS_FNOP, offset INS_FPATAN, offset INS_FPREM
	dw	offset INS_FPTAN, offset INS_FRNDINT, offset INS_FSCALE, offset INS_FSQRT
	dw	offset INS_FTST, offset INS_FXAM, offset INS_FXTRACT, offset INS_FYL2X
	dw	offset INS_FYL2XP1, offset INS_FNCLEX, offset INS_FNDISI, offset INS_FNENI
	dw	offset INS_FNINIT, offset INS_FADDP, offset INS_FDIVP, offset INS_FDIVRP
	dw	offset INS_FMULP, offset INS_FSUBP, offset INS_FSUBRP, offset INS_FXCH
	dw	offset INS_FCOMPP, offset INS_FFREE, offset INS_FIADD, offset INS_FICOM
	dw	offset INS_FICOMP, offset INS_FIDIV, offset INS_FIDIVR, offset INS_FIMUL
	dw	offset INS_FIST, offset INS_FISUB, offset INS_FISUBR, offset INS_FLDCW
	dw	offset INS_FSTCW, offset INS_FSTSW, offset INS_FNSTCW, offset INS_FNSTSW
	dw	offset INS_FLDENV, offset INS_FRSTOR, offset INS_FSAVE, offset INS_FSTENV
	dw	offset INS_FNSAVE, offset INS_FNSTENV, offset INS_FLD, offset INS_FSTP
	dw	offset INS_FILD, offset INS_FISTP, offset INS_FBLD, offset INS_FBSTP
	dw	offset INS_FWAIT, offset INS_FSETPM, offset INS_FUCOM, offset INS_FUCOMP
	dw	offset INS_FUCOMPP, offset INS_FPREM1, offset INS_FCOS, offset INS_FSIN
	dw	offset INS_FSINCOS, offset INS_PUSHA, offset INS_POPA, offset INS_LEAVE
	dw	offset INS_INSB, offset INS_INSW, offset INS_OUTSB, offset INS_OUTSW, offset INS_INS
	dw	offset INS_OUTS, offset INS_BOUND, offset INS_ENTER, offset INS_ARPL
	dw	offset INS_CLTS, offset INS_LLDT, offset INS_LMSW, offset INS_LTR, offset INS_SLDT
	dw	offset INS_SMSW, offset INS_STR, offset INS_VERR, offset INS_VERW, offset INS_LGDT
	dw	offset INS_LIDT, offset INS_SGDT, offset INS_SIDT, offset INS_LAR, offset INS_LSL
	dw	offset INS_INVD, offset INS_WBINVD, offset INS_INVLPG, offset INS_BT, offset INS_BTC
	dw	offset INS_BTR, offset INS_BTS, offset INS_BSF, offset INS_BSR, offset INS_MOVSX
	dw	offset INS_MOVZX, offset INS_SHLD, offset INS_SHRD, offset INS_SETA
	dw	offset INS_SETAE, offset INS_SETB, offset INS_SETBE, offset INS_SETB
	dw	offset INS_SETE, offset INS_SETG, offset INS_SETGE, offset INS_SETL
	dw	offset INS_SETLE, offset INS_SETBE, offset INS_SETB, offset INS_SETAE
	dw	offset INS_SETA, offset INS_SETAE, offset INS_SETNE, offset INS_SETLE
	dw	offset INS_SETL, offset INS_SETGE, offset INS_SETG, offset INS_SETNO
	dw	offset INS_SETNP, offset INS_SETNS, offset INS_SETNE, offset INS_SETO
	dw	offset INS_SETP, offset INS_SETP, offset INS_SETNP, offset INS_SETS, offset INS_SETE
	dw	offset INS_CWDE, offset INS_CMPSD, offset INS_CDQ, offset INS_INSD, offset INS_IRETD
	dw	offset INS_LODSD, offset INS_MOVSD, offset INS_OUTSD, offset INS_POPAD
	dw	offset INS_POPFD, offset INS_PUSHAD, offset INS_PUSHFD, offset INS_SCASD
	dw	offset INS_STOSD, offset INS_LSS, offset INS_LFS, offset INS_LGS, offset INS_LOOPD
	dw	offset INS_LOOPDE, offset INS_LOOPDE, offset INS_LOOPDNE, offset INS_LOOPDNE
	dw	offset INS_JECXZ, offset INS_ENTERW, offset INS_ENTERD, offset INS_LEAVEW
	dw	offset INS_LEAVED, offset INS_BSWAP, offset INS_XADD, offset INS_CMPXCHG
	dw	offset DIR_QDEBUG, offset DIR_LOCAL, offset DIR_ARG, offset DIR_USES
	dw	offset DIR_ASSUME, offset DIR_ALIGN, offset DIR_DISPLAY, offset DIR_DOSSEG
	dw	offset DIR_MODEL, offset DIR_CODESEG, offset DIR_STACK, offset DIR_CONST
	dw	offset DIR_DATASEG, offset DIR_UDATASEG, offset DIR_FARDATA, offset DIR_UFARDATA
	dw	offset DIR_STARTUPCODE, offset DIR_EVEN, offset DIR_EVENDATA, offset DIR_EXITM
	dw	offset DIR_ENDM, offset DIR_ERR, offset DIR_ERRIF, offset DIR_ERRIFE
	dw	offset DIR_ERRIF1, offset DIR_ERRIF2, offset DIR_ERRIFB, offset DIR_ERRIFDEF
	dw	offset DIR_ERRIFDIF, offset DIR_ERRIFIDN, offset DIR_ERRIFNB, offset DIR_ERRIFNDEF
	dw	offset DIR_ERRIFDIFI, offset DIR_ERRIFIDNI, offset DIR_ELSE, offset DIR_ENDIF
	dw	offset DIR_ORG, offset DIR_RADIX, offset DIR_P8086, offset DIR_P186
	dw	offset DIR_P286N, offset DIR_P286, offset DIR_P386N, offset DIR_P386
	dw	offset DIR_P486N, offset DIR_P486, offset DIR_PNO87, offset DIR_P8087
	dw	offset DIR_P287, offset DIR_P387, offset DIR_MULTERRS, offset DIR_NOMULTERRS
	dw	offset DIR_WARN, offset DIR_NOWARN, offset DIR_MASM51, offset DIR_NOMASM51
	dw	offset DIR_EMUL, offset DIR_NOEMUL, offset DIR_IDEAL, offset DIR_MASM
	dw	offset DIR_QUIRKS, offset DIR_JUMPS, offset DIR_NOJUMPS, offset DIR_SMART
	dw	offset DIR_NOSMART, offset DIR_LOCALS, offset DIR_NOLOCALS, offset DIR_MACRO
	dw	offset DIR_REPT, offset DIR_IRP, offset DIR_IRPC, offset DIR_PURGE, offset DIR_STRUC
	dw	offset DIR_UNION, offset DIR_RECORD, offset DIR_SEGMENT, offset DIR_ENDS
	dw	offset DIR_PROC, offset DIR_ENDP, offset DIR_LABEL, offset DIR_GROUP, offset DIR_END
	dw	offset DIR_PCT_TABSIZE, offset DIR_PCT_CREF, offset DIR_PCT_LIST
	dw	offset DIR_PCT_NOCREF, offset DIR_PCT_NOLIST, offset DIR_PCT_MACS
	dw	offset DIR_PCT_CONDS, offset DIR_PCT_NOMACS, offset DIR_PCT_NOCONDS
	dw	offset DIR_PCT_INCL, offset DIR_PCT_NOINCL, offset DIR_PCT_CREFALL
	dw	offset DIR_PCT_CREFREF, offset DIR_PCT_CREFUREF, offset DIR_PCT_TOC
	dw	offset DIR_PCT_NOTOC, offset DIR_PCT_SYMS, offset DIR_PCT_NOSYMS
	dw	offset DIR_PCT_CTLS, offset DIR_PCT_NOCTLS, offset DIR_PCT_TRUNC
	dw	offset DIR_PCT_NOTRUNC, offset DIR_PCT_PUSHLCTL, offset DIR_PCT_POPLCTL
	dw	offset DIR_PCT_NEWPAGE, offset DIR_PCT_PAGESIZE, offset DIR_PCT_TITLE
	dw	offset DIR_PCT_SUBTTL, offset DIR_PCT_DEPTH, offset DIR_PCT_LINUM
	dw	offset DIR_PCT_PCNT, offset DIR_PCT_BIN, offset DIR_PCT_TEXT, offset DIR_P8086
	dw	offset DIR_P186, offset DIR_P286N, offset DIR_P286, offset DIR_P286N
	dw	offset DIR_P386N, offset DIR_P386, offset DIR_P386N, offset DIR_P486N
	dw	offset DIR_P486, offset DIR_P486N, offset DIR_P8087, offset DIR_P287
	dw	offset DIR_P387, offset DIR_PAGE, offset DIR_PCT_LIST, offset DIR_PCT_NOLIST
	dw	offset DIR_PCT_CREF, offset DIR_PCT_NOCREF, offset DIR_PCT_MACS, offset DIR_DOT_XALL
	dw	offset DIR_PCT_NOMACS, offset DIR_PCT_CONDS, offset DIR_PCT_NOCONDS
	dw	offset DIR_DOT_TFCOND, offset DIR_RADIX, offset DIR_MODEL, offset DIR_STACK
	dw	offset DIR_CODESEG, offset DIR_DATASEG, offset DIR_UDATASEG, offset DIR_FARDATA
	dw	offset DIR_UFARDATA, offset DIR_STARTUPCODE, offset DIR_CONST, offset DIR_DOT_ALPHA
	dw	offset DIR_DOT_SEQ

; STATEMENT_KEYWORDS: the 530 directive and instruction names, each counted, in
; STATEMENT_HANDLER_TABLE's order (ASSEMBLE_INIT loads them as keyword symbols; inferred name).
STATEMENT_KEYWORDS	db	7, 'COMMENT', 4, '.ERR', 6, '.ERRNZ', 5, '.ERRE', 5, '.ERR1', 5, '.ERR2', 5, '.ERRB', 7, '.ERRDEF'	;@18C76
	db	7, '.ERRDIF', 7, '.ERRIDN', 6, '.ERRNB', 8, '.ERRNDEF', 8, '.ERRDIFI', 8, '.ERRIDNI', 4, '%OUT'
	db	5, 'TITLE', 6, 'SUBTTL', 1, '%', 2, 'IF', 3, 'IFE', 3, 'IF1', 3, 'IF2', 3, 'IFB', 5, 'IFDEF'
	db	5, 'IFDIF', 5, 'IFIDN', 4, 'IFNB', 6, 'IFNDEF', 6, 'IFDIFI', 6, 'IFIDNI', 6, 'ELSEIF'
	db	7, 'ELSEIFE', 7, 'ELSEIF1', 7, 'ELSEIF2', 7, 'ELSEIFB', 9, 'ELSEIFDEF', 9, 'ELSEIFDIF'
	db	9, 'ELSEIFIDN', 8, 'ELSEIFNB', 0Ah, 'ELSEIFNDEF', 0Ah, 'ELSEIFDIFI', 0Ah, 'ELSEIFIDNI'
	db	7, 'INCLUDE', 0Ah, 'INCLUDELIB', 4, 'NAME', 5, 'EXTRN', 6, 'PUBLIC', 4, 'COMM', 6, 'GLOBAL'
	db	9, 'PUBLICDLL', 2, 'DB', 2, 'DW', 2, 'DD', 2, 'DQ', 2, 'DP', 2, 'DF', 2, 'DT', 3, 'ADD', 2, 'OR'
	db	3, 'ADC', 3, 'SBB', 3, 'AND', 3, 'SUB', 3, 'XOR', 3, 'CMP', 4, 'XCHG', 4, 'TEST', 3, 'MOV'
	db	3, 'ESC', 3, 'JMP', 4, 'CALL', 3, 'INT', 3, 'INC', 3, 'DEC', 4, 'PUSH', 3, 'POP', 3, 'AAD'
	db	3, 'AAM', 2, 'IN', 3, 'OUT', 3, 'LEA', 3, 'LDS', 3, 'LES', 3, 'DIV', 3, 'MUL', 4, 'IDIV'
	db	4, 'IMUL', 3, 'NEG', 3, 'NOT', 3, 'ROL', 3, 'ROR', 3, 'SAL', 3, 'SHL', 3, 'SAR', 3, 'SHR'
	db	3, 'RCL', 3, 'RCR', 3, 'AAA', 3, 'AAS', 3, 'CBW', 3, 'CLC', 3, 'CLD', 3, 'CLI', 3, 'CMC'
	db	5, 'CMPSB', 5, 'CMPSW', 3, 'CWD', 3, 'DAA', 3, 'DAS', 3, 'HLT', 4, 'INTO', 4, 'IRET', 4, 'LAHF'
	db	5, 'LODSB', 5, 'LODSW', 5, 'MOVSB', 5, 'MOVSW', 3, 'NOP', 4, 'POPF', 5, 'PUSHF', 4, 'SAHF'
	db	5, 'SCASB', 5, 'SCASW', 3, 'STC', 3, 'STD', 3, 'STI', 5, 'STOSB', 5, 'STOSW', 4, 'WAIT'
	db	5, 'XLATB', 4, 'STOS', 4, 'SCAS', 4, 'LODS', 4, 'XLAT', 4, 'MOVS', 4, 'CMPS', 4, 'LOCK', 3, 'REP'
	db	4, 'REPE', 4, 'REPZ', 5, 'REPNE', 5, 'REPNZ', 5, 'SEGCS', 5, 'SEGDS', 5, 'SEGSS', 5, 'SEGES'
	db	5, 'SEGFS', 5, 'SEGGS', 3, 'RET', 4, 'RETN', 4, 'RETF', 7, 'RETCODE', 2, 'JA', 4, 'JNBE', 3, 'JAE'
	db	3, 'JNB', 3, 'JNC', 2, 'JB', 4, 'JNAE', 2, 'JC', 3, 'JBE', 3, 'JNA', 4, 'JCXZ', 2, 'JE', 2, 'JZ'
	db	2, 'JG', 4, 'JNLE', 3, 'JGE', 3, 'JNL', 2, 'JL', 4, 'JNGE', 3, 'JLE', 3, 'JNG', 3, 'JNE', 3, 'JNZ'
	db	3, 'JNO', 3, 'JNS', 3, 'JNP', 3, 'JPO', 2, 'JO', 2, 'JP', 3, 'JPE', 2, 'JS', 4, 'LOOP', 5, 'LOOPE'
	db	5, 'LOOPZ', 6, 'LOOPNE', 6, 'LOOPNZ', 5, 'LOOPW', 6, 'LOOPWE', 6, 'LOOPWZ', 7, 'LOOPWNE'
	db	7, 'LOOPWNZ', 4, 'FADD', 4, 'FDIV', 5, 'FDIVR', 4, 'FMUL', 4, 'FSUB', 5, 'FSUBR', 4, 'FCOM'
	db	5, 'FCOMP', 3, 'FST', 5, 'F2XM1', 4, 'FABS', 4, 'FCHS', 5, 'FCLEX', 7, 'FDECSTP', 5, 'FDISI'
	db	4, 'FENI', 7, 'FINCSTP', 5, 'FINIT', 4, 'FLD1', 6, 'FLDL2E', 6, 'FLDL2T', 6, 'FLDLG2', 6, 'FLDLN2'
	db	5, 'FLDPI', 4, 'FLDZ', 4, 'FNOP', 6, 'FPATAN', 5, 'FPREM', 5, 'FPTAN', 7, 'FRNDINT', 6, 'FSCALE'
	db	5, 'FSQRT', 4, 'FTST', 4, 'FXAM', 7, 'FXTRACT', 5, 'FYL2X', 7, 'FYL2XP1', 6, 'FNCLEX', 6, 'FNDISI'
	db	5, 'FNENI', 6, 'FNINIT', 5, 'FADDP', 5, 'FDIVP', 6, 'FDIVRP', 5, 'FMULP', 5, 'FSUBP', 6, 'FSUBRP'
	db	4, 'FXCH', 6, 'FCOMPP', 5, 'FFREE', 5, 'FIADD', 5, 'FICOM', 6, 'FICOMP', 5, 'FIDIV', 6, 'FIDIVR'
	db	5, 'FIMUL', 4, 'FIST', 5, 'FISUB', 6, 'FISUBR', 5, 'FLDCW', 5, 'FSTCW', 5, 'FSTSW', 6, 'FNSTCW'
	db	6, 'FNSTSW', 6, 'FLDENV', 6, 'FRSTOR', 5, 'FSAVE', 6, 'FSTENV', 6, 'FNSAVE', 7, 'FNSTENV'
	db	3, 'FLD', 4, 'FSTP', 4, 'FILD', 5, 'FISTP', 4, 'FBLD', 5, 'FBSTP', 5, 'FWAIT', 6, 'FSETPM'
	db	5, 'FUCOM', 6, 'FUCOMP', 7, 'FUCOMPP', 6, 'FPREM1', 4, 'FCOS', 4, 'FSIN', 7, 'FSINCOS', 5, 'PUSHA'
	db	4, 'POPA', 5, 'LEAVE', 4, 'INSB', 4, 'INSW', 5, 'OUTSB', 5, 'OUTSW', 3, 'INS', 4, 'OUTS'
	db	5, 'BOUND', 5, 'ENTER', 4, 'ARPL', 4, 'CLTS', 4, 'LLDT', 4, 'LMSW', 3, 'LTR', 4, 'SLDT', 4, 'SMSW'
	db	3, 'STR', 4, 'VERR', 4, 'VERW', 4, 'LGDT', 4, 'LIDT', 4, 'SGDT', 4, 'SIDT', 3, 'LAR', 3, 'LSL'
	db	4, 'INVD', 6, 'WBINVD', 6, 'INVLPG', 2, 'BT', 3, 'BTC', 3, 'BTR', 3, 'BTS', 3, 'BSF', 3, 'BSR'
	db	5, 'MOVSX', 5, 'MOVZX', 4, 'SHLD', 4, 'SHRD', 4, 'SETA', 5, 'SETAE', 4, 'SETB', 5, 'SETBE'
	db	4, 'SETC', 4, 'SETE', 4, 'SETG', 5, 'SETGE', 4, 'SETL', 5, 'SETLE', 5, 'SETNA', 6, 'SETNAE'
	db	5, 'SETNB', 6, 'SETNBE', 5, 'SETNC', 5, 'SETNE', 5, 'SETNG', 6, 'SETNGE', 5, 'SETNL', 6, 'SETNLE'
	db	5, 'SETNO', 5, 'SETNP', 5, 'SETNS', 5, 'SETNZ', 4, 'SETO', 4, 'SETP', 5, 'SETPE', 5, 'SETPO'
	db	4, 'SETS', 4, 'SETZ', 4, 'CWDE', 5, 'CMPSD', 3, 'CDQ', 4, 'INSD', 5, 'IRETD', 5, 'LODSD'
	db	5, 'MOVSD', 5, 'OUTSD', 5, 'POPAD', 5, 'POPFD', 6, 'PUSHAD', 6, 'PUSHFD', 5, 'SCASD', 5, 'STOSD'
	db	3, 'LSS', 3, 'LFS', 3, 'LGS', 5, 'LOOPD', 6, 'LOOPDE', 6, 'LOOPDZ', 7, 'LOOPDNE', 7, 'LOOPDNZ'
	db	5, 'JECXZ', 6, 'ENTERW', 6, 'ENTERD', 6, 'LEAVEW', 6, 'LEAVED', 5, 'BSWAP', 4, 'XADD'
	db	7, 'CMPXCHG', 6, '?DEBUG', 5, 'LOCAL', 3, 'ARG', 4, 'USES', 6, 'ASSUME', 5, 'ALIGN', 7, 'DISPLAY'
	db	6, 'DOSSEG', 5, 'MODEL', 7, 'CODESEG', 5, 'STACK', 5, 'CONST', 7, 'DATASEG', 8, 'UDATASEG'
	db	7, 'FARDATA', 8, 'UFARDATA', 0Bh, 'STARTUPCODE', 4, 'EVEN', 8, 'EVENDATA', 5, 'EXITM', 4, 'ENDM'
	db	3, 'ERR', 5, 'ERRIF', 6, 'ERRIFE', 6, 'ERRIF1', 6, 'ERRIF2', 6, 'ERRIFB', 8, 'ERRIFDEF'
	db	8, 'ERRIFDIF', 8, 'ERRIFIDN', 7, 'ERRIFNB', 9, 'ERRIFNDEF', 9, 'ERRIFDIFI', 9, 'ERRIFIDNI'
	db	4, 'ELSE', 5, 'ENDIF', 3, 'ORG', 5, 'RADIX', 5, 'P8086', 4, 'P186', 5, 'P286N', 4, 'P286'
	db	5, 'P386N', 4, 'P386', 5, 'P486N', 4, 'P486', 5, 'PNO87', 5, 'P8087', 4, 'P287', 4, 'P387'
	db	8, 'MULTERRS', 0Ah, 'NOMULTERRS', 4, 'WARN', 6, 'NOWARN', 6, 'MASM51', 8, 'NOMASM51', 4, 'EMUL'
	db	6, 'NOEMUL', 5, 'IDEAL', 4, 'MASM', 6, 'QUIRKS', 5, 'JUMPS', 7, 'NOJUMPS', 5, 'SMART'
	db	7, 'NOSMART', 6, 'LOCALS', 8, 'NOLOCALS', 5, 'MACRO', 4, 'REPT', 3, 'IRP', 4, 'IRPC', 5, 'PURGE'
	db	5, 'STRUC', 5, 'UNION', 6, 'RECORD', 7, 'SEGMENT', 4, 'ENDS', 4, 'PROC', 4, 'ENDP', 5, 'LABEL'
	db	5, 'GROUP', 3, 'END', 8, '%TABSIZE', 5, '%CREF', 5, '%LIST', 7, '%NOCREF', 7, '%NOLIST'
	db	5, '%MACS', 6, '%CONDS', 7, '%NOMACS', 8, '%NOCONDS', 5, '%INCL', 7, '%NOINCL', 8, '%CREFALL'
	db	8, '%CREFREF', 9, '%CREFUREF', 4, '%TOC', 6, '%NOTOC', 5, '%SYMS', 7, '%NOSYMS', 5, '%CTLS'
	db	7, '%NOCTLS', 6, '%TRUNC', 8, '%NOTRUNC', 9, '%PUSHLCTL', 8, '%POPLCTL', 8, '%NEWPAGE'
	db	9, '%PAGESIZE', 6, '%TITLE', 7, '%SUBTTL', 6, '%DEPTH', 6, '%LINUM', 5, '%PCNT', 4, '%BIN'
	db	5, '%TEXT', 5, '.8086', 4, '.186', 4, '.286', 5, '.286P', 5, '.286C', 4, '.386', 5, '.386P'
	db	5, '.386C', 4, '.486', 5, '.486P', 5, '.486C', 5, '.8087', 4, '.287', 4, '.387', 4, 'PAGE'
	db	5, '.LIST', 6, '.XLIST', 5, '.CREF', 6, '.XCREF', 5, '.LALL', 5, '.XALL', 5, '.SALL', 7, '.LFCOND'
	db	7, '.SFCOND', 7, '.TFCOND', 6, '.RADIX', 6, '.MODEL', 6, '.STACK', 5, '.CODE', 5, '.DATA'
	db	6, '.DATA?', 8, '.FARDATA', 9, '.FARDATA?', 8, '.STARTUP', 6, '.CONST', 6, '.ALPHA', 4, '.SEQ'

; MACRO_KEYWORDS: the 97 names whose keyword symbols ASSEMBLE_INIT finds into the table at
; SYM_LT (5764h); a count with bit 7 set marks a punctuation keyword (inferred name).
MACRO_KEYWORDS	db	81h, '<', 81h, '>', 1, '?', 5, 'MACRO', 4, 'REPT', 3, 'IRP', 4, 'IRPC', 1, '%', 4, 'ENDM'	;@198A6
	db	5, 'LOCAL', 7, 'RETURNS', 2, '@@', 2, '@B', 2, '@F', 9, '@CodeSize', 9, '@DataSize'
	db	9, '@FileName', 4, '@Cpu', 9, '@WordSize', 6, '@Model', 7, '@curseg', 5, '@code', 5, '@data'
	db	8, '@fardata', 9, '@fardata?', 4, 'CODE', 4, 'DATA', 5, 'CONST', 3, 'BSS', 5, 'STACK'
	db	8, 'FAR_DATA', 7, 'FAR_BSS', 5, '_TEXT', 5, '_DATA', 4, '_BSS', 6, 'DGROUP', 4, 'BYTE', 4, 'WORD'
	db	5, 'DWORD', 4, 'PARA', 4, 'PAGE', 7, 'PRIVATE', 6, 'PUBLIC', 5, 'STACK', 6, 'COMMON', 6, 'MEMORY'
	db	2, 'AT', 5, 'USE16', 5, 'USE32', 7, 'VIRTUAL', 7, 'MEMPAGE', 8, 'READONLY', 8, 'EXECONLY'
	db	8, 'EXECREAD', 9, 'READWRITE', 8, 'FARSTACK', 9, 'NEARSTACK', 4, 'TINY', 5, 'SMALL', 6, 'MEDIUM'
	db	7, 'COMPACT', 5, 'LARGE', 4, 'HUGE', 6, 'TCHUGE', 7, 'TPASCAL', 1, 'C', 1, 'B', 1, 'E', 1, 'L'
	db	1, 'S', 1, 'F', 3, 'BRK', 3, 'PRO', 3, 'ICG', 3, 'PDC', 3, 'ASS', 3, 'OPS', 3, 'OPP', 3, 'OPI'
	db	3, 'LCO', 3, 'OVF', 3, 'RES', 3, 'TPI', 3, 'PQK', 3, 'ALN', 3, 'GTP', 3, 'MCP', 1, 'C', 5, 'BASIC'
	db	7, 'FORTRAN', 6, 'PASCAL', 0Ah, 'NOLANGUAGE', 6, 'PROLOG', 6, 'NORMAL', 7, 'WINDOWS', 7, 'ODDNEAR'
	db	6, 'ODDFAR'

; NAMED_KEYWORDS: the 83 names whose symbols ASSEMBLE_INIT finds into the table at 5826h, for
; NAMED_KEYWORD_TABLE: the words that may follow a name (inferred name).
NAMED_KEYWORDS	db	7, 'SIZESTR', 6, 'CATSTR', 6, 'SUBSTR', 5, 'INSTR', 81h, ':', 81h, '=', 2, 'DB', 2, 'DW', 2, 'DD'	;@19AD7
	db	3, 'EQU', 2, 'DQ', 2, 'DP', 2, 'DF', 2, 'DT', 4, 'PROC', 4, 'ENDP', 5, 'LABEL', 7, 'SEGMENT'
	db	4, 'ENDS', 5, 'GROUP', 5, 'MACRO', 5, 'STRUC', 6, 'RECORD', 5, 'UNION', 81h, ']', 3, 'DUP', 1, '.'
	db	81h, ')', 81h, ',', 1, '$', 3, 'ABS', 4, 'USES', 2, 'ST', 7, 'NOTHING', 3, 'PTR', 7, 'UNKNOWN'
	db	4, 'BYTE', 4, 'WORD', 5, 'DWORD', 5, 'QWORD', 5, 'PWORD', 5, 'FWORD', 5, 'TBYTE', 5, 'SHORT'
	db	4, 'NEAR', 3, 'FAR', 4, 'PROC', 7, 'DATAPTR', 7, 'CODEPTR', 5, '.TYPE', 5, 'SHORT', 5, 'SMALL'
	db	5, 'LARGE', 7, 'SYMTYPE', 2, 'OR', 3, 'XOR', 3, 'AND', 3, 'NOT', 2, 'EQ', 2, 'NE', 2, 'LT'
	db	2, 'LE', 2, 'GT', 2, 'GE', 81h, '+', 81h, '-', 81h, '*', 81h, '/', 3, 'MOD', 3, 'SHL', 3, 'SHR'
	db	4, 'TYPE', 4, 'HIGH', 3, 'LOW', 6, 'OFFSET', 3, 'SEG', 4, 'THIS', 81h, '[', 81h, '(', 6, 'LENGTH'
	db	4, 'SIZE', 4, 'MASK', 5, 'WIDTH'

; REGISTER_NAMES: the 44 register names, loaded and found into REGISTER_SYMBOLS by
; REGISTERS_INIT (inferred name).
REGISTER_NAMES	db	2, 'AL', 2, 'CL', 2, 'DL', 2, 'BL', 2, 'AH', 2, 'CH', 2, 'DH', 2, 'BH', 3, 'EAX', 3, 'ECX'	;@19C54
	db	3, 'EDX', 3, 'EBX', 3, 'ESP', 3, 'EBP', 3, 'ESI', 3, 'EDI', 3, 'CR0', 3, 'CR2', 3, 'CR3', 3, 'DR0'
	db	3, 'DR1', 3, 'DR2', 3, 'DR3', 3, 'DR6', 3, 'DR7', 3, 'TR3', 3, 'TR4', 3, 'TR5', 3, 'TR6', 3, 'TR7'
	db	2, 'AX', 2, 'CX', 2, 'DX', 2, 'BX', 2, 'SP', 2, 'BP', 2, 'SI', 2, 'DI', 2, 'ES', 2, 'CS', 2, 'SS'
	db	2, 'DS', 2, 'FS', 2, 'GS'

; TYPE_NAMES: the 10 type names REGISTERS_INIT loads after the registers (FIRST_TYPE_SYMBOL;
; inferred name).
TYPE_NAMES	db	4, 'BYTE', 4, 'WORD', 5, 'DWORD', 5, 'QWORD', 5, 'PWORD', 5, 'FWORD', 5, 'TBYTE', 4, 'NEAR'	;@19CEE
	db	3, 'FAR', 1, '?'

; SEGREG_AND_FPU_NAMES: the 27 names whose symbols REGISTERS_INIT finds into the table at 5666h:
; the segment registers, the emulator fixup names and SYMBOL_ADD to SYMBOL_POP (inferred name).
SEGREG_AND_FPU_NAMES	db	2, 'DS', 2, 'SS', 2, 'ES', 2, 'CS', 2, 'FS', 2, 'GS', 6, 'FIWRQQ', 6, 'FIDRQQ', 6, 'FIARQQ'	;@19D21
	db	6, 'FICRQQ', 6, 'FIERQQ', 6, 'FISRQQ', 6, 'FIFRQQ', 6, 'FIGRQQ', 6, 'FJARQQ', 6, 'FJCRQQ'
	db	6, 'FJSRQQ', 6, 'FJFRQQ', 6, 'FJGRQQ', 3, 'ADD', 3, 'SUB', 3, 'CMP', 3, 'MOV', 3, 'JMP', 4, 'CALL'
	db	4, 'PUSH', 3, 'POP'

; The uninitialized data and the stack (DGROUP.INC names them by offset).
DATA_END	db	2640h dup (?)	;@19DB0
SEG5	ends

	end
