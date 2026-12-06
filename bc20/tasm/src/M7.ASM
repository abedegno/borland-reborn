	.286
	locals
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
	extrn	EMIT_STRUC_DEFAULTS:near, EMIT_STRUC_MEMBER:near, EMIT_UNION_MEMBER:near
	extrn	ENDS_STATEMENT:near, EPILOG_NORMAL:near, EPILOG_ODDFAR:near, EPILOG_ODDNEAR:near
	extrn	EPILOG_WINDOWS:near, ERROR_STRUCT_OVERRIDE:near, HEADING_MACROS:near
	extrn	HEADING_RECORDS:near, HEADING_SEGMENTS:near, HEADING_STRUCTURES:near
	extrn	INIT_ADDRESS:near, INIT_ADDRESS_VALUE:near, INIT_COPY_VALUE:near
	extrn	INIT_DATA_VALUE:near, INIT_RESERVED:near, INIT_STRUC_DEFAULT:near
	extrn	INIT_STRUC_VALUE:near, INIT_UNION_DEFAULT:near, INS_AAA:near, INS_AAD:near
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
	extrn	MEMBER_SIZE_STRUC:near, MODEL_COMPACT:near, MODEL_FARSTACK:near, MODEL_HUGE:near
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

; DATA: TASM's initialized data (DGROUP from offset 1). Each DGROUP.INC name heads the bytes from
; its offset up to the next name; text is written as strings. Data the code reaches only through
; immediate offsets (most messages and tables) has no name of its own yet.
DATA	segment byte public 'DATA'
DATA_START	db	0, 0, 0, '$*$*$*', 4, 12h, 5, 2, 'TURBOASSEMBLER', 0

; EXIT_CODE (DGROUP:1Dh): The worst error level so far, given to DOS when TASM exits.
	db	0	;@15F7D

; ASSEMBLY_FAILED (DGROUP:1Eh): Set when an assembly stops with a fatal error; the offset is also a source record link field.
	db	0	;@15F7E

; SOURCE_FILE_COUNT (DGROUP:1Fh): The number of source files still to assemble from the command line.
	db	0, 0	;@15F7F

; LISTING_FILE_COUNT (DGROUP:21h): The number of queued files that asked for a listing file.
	db	0, 0, '.ASM', 0, '.OBJ', 0, '.EXE', 0, 'NUL', 0	;@15F81

; READING_CONFIG_FILE (DGROUP:36h): Set while TASM.CFG is read, so a missing file is not an error.
	db	0, 2Ah, 0, '.OBJ', 0, '*.XRF', 0, 0, '.LST', 0, '.XRF', 0, 'NOWARN    ', 0, 0	;@15F96
	db	'ICGPRO*.LST', 0, 'Turbo Assembler  Version 2.51', 0, ' equ <', 0, 3Eh, 0, ' equ <>', 0

; CONSOLE_FLAGS (DGROUP:96h): Bit 1 when the banner is printed and bit 2 when the file names line is printed.
	db	0, 0	;@15FF6

; FILES_ASSEMBLED (DGROUP:98h): The count of files assembled for the final totals.
	db	0, 0	;@15FF8

; TOTAL_ERRORS (DGROUP:9Ah): The errors of all files added up for the final totals.
	db	0, 0	;@15FFA

; TOTAL_WARNINGS (DGROUP:9Ch): The warnings of all files added up for the final totals.
	db	0, 0	;@15FFC

; TOTAL_FATAL_ERRORS (DGROUP:9Eh): The count of fatal errors for the final totals.
	db	0, 0	;@15FFE

; SOURCE_NAME_PTR (DGROUP:0A0h): Points at the name of the file being assembled, or zero between files.
	db	0, 0, '  Copyright (c) 1988, 1991 Borland International', 0Dh, 0Ah, 0	;@16000
	db	'**Fatal** Error occurred in ', 0, 0Dh, 0Ah, 0, '  to  ', 0, 'Assembling file:   ', 0
	db	'Files assembled:  ', 0, '   Fatal errors:  ', 0, '   Errors:  ', 0, '   Warnings:  ', 0
	db	'Error messages:    ', 0, 0Dh, 0Ah, 'Warning messages:  ', 0, 0Dh, 0Ah
	db	'Passes:            ', 0, 0Dh, 0Ah, 'Remaining memory:  ', 0, ' bytes', 0Dh, 0Ah, 0, 6Bh
	db	0Dh, 0Ah, 0, 'None', 0, ':  ', 0

; FATAL_MESSAGE_TABLE (DGROUP:1BEh): The fatal error messages indexed by the fatal error number.
	db	0DAh, 1, 22h, 3, 0FFh, 1, 1Fh, 2, 20h, 2, 21h, 2, 64h, 2, 8Ah, 2	;@1611E
	db	0DAh, 1, 0AEh, 2, 0CFh, 2, 0D0h, 2, 0EEh, 2, 0F3h, 2, '**Fatal** Internal undefined error'
	db	0Dh, 0Ah, 0, '**Fatal** Out of string space', 0Dh, 0Ah, 0, 0, 0
	db	'**Fatal** File was changed or deleted while assembly in prog', 'ress', 0Dh, 0Ah, 0
	db	'**Fatal** Error writing object file', 0Dh, 0Ah, 0, '**Fatal** Error writing list file'
	db	0Dh, 0Ah, 0, '**Fatal** Too many errors found', 0Dh, 0Ah, 0, '**Fatal** Out of hash space'
	db	0Dh, 0Ah, 0, 5Eh, 43h, 0Dh, 0Ah, 0, '**Fatal** Error writing cross-reference file', 0Dh
	db	0Ah, 0, '**Fatal** Out of memory', 0Dh, 0Ah, 0, ' ,;=+/+;[]|<>=,', 0, 24h, 39h, 0, 1, 3Ch
	db	2, 38h, 39h, 0, 1, 60h, 0, 42h, 39h, 0, 1, 60h, 0, 2Eh, 39h, 0
	db	1, 50h, 2, 0FFh, 0FFh, 0F2h, 38h, 6, 0, 1, 1, 0FCh, 38h, 6, 0, 5
	db	1, 6, 39h, 8, 0

; LIST_OFFSET_FIELD_WIDTH (DGROUP:376h): Width of the listing's offset column, 4 or 8 digits for 32 bit code.
	db	0, 2, 10h, 39h, 0, 14h, 15h, 2, 1Ah, 39h, 80h, 2	;@162D6

; LIST_SOURCE_FIELD_WIDTH (DGROUP:382h): Width of the listing's source text column, made smaller with wide offsets.
	db	0, 0, 56h, 39h, 0, 1, 60h, 0, 0FFh, 0FFh, 10h, 39h, 0, 14h, 15h, 2	;@162E2
	db	1Ah, 39h, 80h, 2, 60h, 2, 4Ch, 39h, 0, 4, 0, 1, 0FFh, 0FFh, 1Ah, 39h
	db	80h, 2

; SYMTAB_NAME_FIELD_WIDTH (DGROUP:3A4h): Width of the name column in the listing's symbol table.
	db	60h, 2, 0FFh, 0FFh, 0, 1, 72h, 2, 73h, 6Fh, 2, 73h, 72h, 1, 73h, 1	;@16304
	db	72h, 1, 72h, 0, 0, 1, 65h, 2, 73h, 6Fh, 2, 73h, 65h, 1, 73h, 1
	db	65h, 1, 65h, 0, 1Ah, 39h, 4Ch, 2, 20h, 11h, 10h, 39h, 90h, 1, 28h, 1Eh
	db	4Ch, 39h, 0FFh, 0FFh, 5, 14h, 1Ah, 39h, 0FAh, 0, 20h, 14h, 10h, 39h, 0FFh, 0FFh
	db	4, 20h

; DGROUP:3E6h: The symbol table's sections, 6 bytes each: the symbol kind, the routine that writes
; the section's heading and the routine that writes each symbol's line.
	dw	2, offset HEADING_MACROS, offset LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE	;@16346
	dw	3, offset HEADING_STRUCTURES, offset SYMTAB_STRUCTURE_LINE
	dw	0Dh, offset HEADING_RECORDS, offset SYMTAB_RECORD_LINE
	dw	6, offset HEADING_SEGMENTS, offset SYMTAB_SEGMENT_LINE
	db	76h, 4, 0AFh, 5, 0B7h, 5
	db	7Bh, 4, 83h, 4, 0BFh, 5, 93h, 4, 9Ch, 4, 0A5h, 4, 93h, 4, 93h, 4
	db	0AEh, 4, 0B7h, 4

; DGROUP:418h: The routine that writes a symbol's type and value columns in the symbol table, by
; its kind (zero for kinds that have none).
	dw	0, offset SYMTAB_TEXT, 0, 0, 0, 0, 0, 0, offset SYMTAB_NUMBER, offset SYMTAB_EXTERN	;@16378
	dw	0, 0, offset SYMTAB_NUMBER_2, 0, offset SYMTAB_ALIAS, offset SYMTAB_NEAR, 0
	db	0A7h, 5, 0AFh, 5, 0B7h, 5, 0BFh, 5, 0C7h, 5
	db	0CFh, 5, 0D7h, 5, 0DFh, 5, 0E7h, 5, 0EFh, 5, 0F7h, 5, 'Page ', 0, '(More Errors...)', 0
	db	'16  ', 0, '32  ', 0, '    ', 0, ' AT ', 0, 'Para   ', 0, 'Page   ', 0, 'Virt   ', 0
	db	'none    ', 0, 'Memory  ', 0, 'Public  ', 0, 'Stack   ', 0, 'Common  ', 0, 'Group', 0
	db	'Symbol Name', 0, 'Macro Name', 0, 'Groups & Segments', 0, 'Structure Name', 0
	db	'Record Name', 0, 'Type   Value', 0, 'Type  Offset', 0, 'Width Shift', 0
	db	'Bit Size Align  Combine Class', 0, 'Cref (defined at #)', 0, 'Symbol Table', 0
	db	'Error Summary', 0, '----', 0, '---- Extern ', 0, 'Text   ', 0, 'Alias  ', 0, 'Abs    ', 0
	db	'NoType ', 0, 'Byte   ', 0, 'Word   ', 0, 'Dword  ', 0, 'Qword  ', 0, 'Pword  ', 0
	db	'Tbyte  ', 0, 'Short  ', 0, 'Near   ', 0, 'Far    ', 0, 'Struct ', 0, 'Number ', 0, 0

; TYPE_SIZE_TABLE (DGROUP:608h): The size in bytes of each type code.
	db	0, 1, 2, 4, 8, 6, 0Ah, 1, 2, 4	;@16568

; DEBUG_TYPE_INDEXES (DGROUP:612h): The debug type index of each basic type code.
	db	1, 0, 8, 0, 0Ah, 0, 0Ch, 0, 16h, 0, 18h, 0, 17h, 0, 19h, 0	;@16572
	db	19h, 0, 1Ah, 0, 1, 0, 8, 0, 0Ah, 0, 0Ch, 0, 16h, 0, 18h, 0
	db	17h, 0, 1Bh, 0, 1Bh, 0, 1Ch, 0, 1, 0, 8, 0, 0Ah, 0, 0Ch, 0
	db	16h, 0, 18h, 0, 17h, 0, 1Dh, 0, 1Dh, 0, 1Eh, 0, 0, 0CAh, 9Ah, 3Bh
	db	0, 0E1h, 0F5h, 5, 80h, 96h, 98h, 0, 40h, 42h, 0Fh, 0, 0A0h, 86h, 1, 0
	db	10h, 27h, 0, 0, 0E8h, 3, 0, 0, 64h, 0, 0, 0, 0Ah, 0, 0, 0
	db	1, 0, 0, 0, 0, 0, 0, 10h, 0, 0, 0, 1, 0, 0, 10h, 0
	db	0, 0, 1, 0, 0, 10h, 0, 0, 0, 1, 0, 0, 10h, 0, 0, 0
	db	1, 0, 0, 0, 0, 0, 0, 40h, 0, 0, 0, 8, 0, 0, 0, 1
	db	0, 0, 20h, 0, 0, 0, 4, 0, 0, 80h, 0, 0, 0, 10h, 0, 0
	db	0, 2, 0, 0, 40h, 0, 0, 0, 8, 0, 0, 0, 1, 0, 0, 0
	db	0, 0, 0, 80h, 0, 0, 0, 40h, 0, 0, 0, 20h, 0, 0, 0, 10h
	db	0, 0, 0, 8, 0, 0, 0, 4, 0, 0, 0, 2, 0, 0, 0, 1
	db	0, 0, 80h, 0, 0, 0, 40h, 0, 0, 0, 20h, 0, 0, 0, 10h, 0
	db	0, 0, 8, 0, 0, 0, 4, 0, 0, 0, 2, 0, 0, 0, 1, 0
	db	0, 80h, 0, 0, 0, 40h, 0, 0, 0, 20h, 0, 0, 0, 10h, 0, 0
	db	0, 8, 0, 0, 0, 4, 0, 0, 0, 2, 0, 0, 0, 1, 0, 0
	db	80h, 0, 0, 0, 40h, 0, 0, 0, 20h, 0, 0, 0, 10h, 0, 0, 0
	db	8, 0, 0, 0, 4, 0, 0, 0, 2, 0, 0, 0, 1, 0, 0, 0
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 8, 40h, 8, 80h, 80h, 80h, 40h, 8, 8, 8, 8, 8, 8, 4, 8
	db	10h, 10h, 10h, 10h, 10h, 10h, 10h, 10h, 10h, 10h, 8, 1, 8, 8, 8, 80h
	db	80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h
	db	80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 8, 0, 8, 8, 80h
	db	8, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h
	db	0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 8, 8, 8, 8
	db	8, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2

; LEX_CHAR_HANDLERS (DGROUP:842h): The lexer's handler for each character, one word per character.
	dw	offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT, offset LEX_NEXT	;@167A2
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
	db	'NUL', 0, 'Command line', 0, 0

; MESSAGE_FRAGMENTS (DGROUP:0A54h): The shared fragments that messages put in by number.
	db	0, 0, 0, 0, 0, 0, 0F1h, 19h, 0FCh, 19h, 0, 0, 0, 0, 7, 1Ah	;@169B4
	db	12h, 1Ah, 1Bh, 1Ah, 24h, 1Ah, 2Ah, 1Ah, 35h, 1Ah, 3Fh, 1Ah, 4Bh, 1Ah

; ERROR_KIND_PREFIXES (DGROUP:0A72h): The prefixes of error message lines by their kind.
	db	92h, 0Bh, 0A6h, 0Bh, 0BDh, 0Bh, 0C2h, 0Bh, 0CFh, 0Bh, 0D8h, 0Bh, 0EBh, 0Bh, 4, 0Ch	;@169D2
	db	20h, 0Ch, 25h, 0Ch, 3Bh, 0Ch, 4Ah, 0Ch, 52h, 0Ch, 6Ah, 0Ch, 81h, 0Ch, 47h, 14h
	db	8Bh, 0Ch, 9Ah, 0Ch, 0B4h, 0Ch, 0F1h, 0Ch, 5Dh, 14h, 0Ch, 0Dh, 1Ah, 0Dh, 98h, 0Fh
	db	47h, 0Dh, 71h, 0Dh, 7Ch, 0Dh, 95h, 0Dh, 0B2h, 0Dh, 0C4h, 0Dh, 0DAh, 0Dh, 0EDh, 0Dh
	db	0FAh, 0Dh, 17h, 0Eh, 27h, 0Eh, 40h, 0Eh, 15h, 0Fh, 27h, 0Fh, 42h, 0Fh, 70h, 14h
	db	65h, 0Fh, 82h, 0Fh, 53h, 0Dh, 0B9h, 0Fh, 0CAh, 0Fh, 0DEh, 0Fh, 0F2h, 0Fh, 1, 10h
	db	22h, 10h, 4Eh, 10h, 7Eh, 10h, 9Fh, 10h, 0BAh, 10h, 0E3h, 10h, 0F0h, 10h, 0FFh, 10h
	db	18h, 11h, 29h, 11h, 38h, 11h, 40h, 11h, 55h, 11h, 52h, 0Eh, 63h, 0Eh, 76h, 0Eh
	db	89h, 0Eh, 0A3h, 0Eh, 0BEh, 0Eh, 6Fh, 11h, 80h, 11h, 91h, 11h, 9Ch, 11h, 0B5h, 11h
	db	0C6h, 11h, 0D6h, 11h, 8, 12h, 1Fh, 12h, 0CDh, 0Eh, 39h, 12h, 5Dh, 12h, 78h, 12h
	db	0A7h, 12h, 0BFh, 12h, 0A1h, 14h, 0E8h, 0Eh, 0E6h, 12h, 0FFh, 12h, 15h, 13h, 31h, 13h
	db	0F9h, 0Eh, 48h, 13h, 6Ch, 13h, 85h, 13h, 98h, 13h, 0C0h, 13h, 0E4h, 13h, 0FEh, 13h
	db	29h, 14h, 0C5h, 0Ch, 0D7h, 0Ch, 0B9h, 14h, 0D2h, 14h, 0ECh, 14h, 0, 15h, 1Ah, 15h
	db	3Eh, 15h, 67h, 15h, 83h, 15h, 0A1h, 15h, 0CFh, 15h, 0E1h, 15h, 0FEh, 15h, 18h, 16h
	db	2Dh, 16h, 4Bh, 16h, 73h, 16h, 80h, 16h, 0E3h, 0Ch, 9Bh, 16h, 0B2h, 16h, 0BEh, 16h
	db	0D7h, 16h, 0FDh, 16h, 1Ah, 17h, 27h, 17h, 37h, 17h, 47h, 17h, 72h, 17h, 91h, 17h
	db	0B9h, 17h, 0E7h, 17h, 3, 18h, 14h, 18h, 24h, 18h, 43h, 18h, 67h, 18h, 89h, 18h
	db	9Bh, 18h, 0BDh, 18h, 0EEh, 18h, 14h, 19h, 4Bh, 19h, 71h, 19h, 0A6h, 19h, 0CFh, 19h
	db	2, 0Ah, 'right parenthesis', 0, 2, 0Ah, 'right square bracket', 0, 2, 0Ah, 2, 0Eh, 0, 2
	db	0Ah, 'pointer ', 2, 0Eh, 0, 2, 8, 'number', 0, 2, 0Ah, 'left parenthesis', 0
	db	'Extra characters on line', 0, 2, 9, 'or illegal type specifier', 0, 2, 8, 2, 0Dh, 0, 2
	db	0Ah, 'right angle bracket', 0, 2, 0Ah, 'address or', 2, 0Ch, 0, 2, 0Ah, 'colon', 0, 2, 0Ah
	db	'structure member name', 0, 'Too few operands to ', 2, 0Dh, 0, 2, 9, 'COMM ID', 0, 2, 9
	db	'term in list', 0, 2, 0Ah, 'file name after INCLUDE', 0, 2, 0Ah, 'stack argument', 0
	db	'Unknown character', 0, 2, 9, 'end quote', 0, 2, 9, 'module name', 0, 43h, 61h, 6Eh, 27h
	db	't make variable public', 0, 2, 0Bh, 'scalar type', 0, 'Argument to operation or ', 2, 0Dh
	db	' has illegal size', 0, 2, 8, 'immediate', 0, 'Symbol already different kind', 0, 2, 8
	db	'use of', 2, 0Ch, 0, 43h, 61h, 6Eh, 27h, 't convert to pointer', 0, 'Too many', 2, 0Ch
	db	' multipliers in ', 2, 0Eh, 0, 'Too many', 2, 0Ch, 's in ', 2, 0Eh, 0, 2, 8
	db	'register multiplier', 0, 2, 8, 'memory reference', 0, 2, 8, 'override', 2, 0Ch, 0
	db	'Argument needs type override', 0, 2, 8, 'indexing mode', 0, 'Invalid operand(s) to ', 2
	db	0Dh, 0, 2, 8, 'use of constant', 0, 2, 0Ah, 'register in ', 2, 0Eh, 0, 2, 8
	db	'use of segment', 2, 0Ch, 0, 'Constant too large', 0, 'Pointer ', 2, 0Eh
	db	' needs brackets', 0, 'Operand types do not match', 0, 2, 0Bh, 'pointer type', 0
	db	'ID not member of structure', 0, 2, 8, 'origin address', 0, 'Symbol has no width or mask'
	db	0, 43h, 61h, 6Eh, 27h, 't locate file', 0, 'Line too long - truncating', 0
	db	'Unexpected end of file encountered', 0, 43h, 61h, 6Eh, 27h, 't use this outside macro', 0
	db	2, 8, 'local symbol prefix', 0, 'Symbol already defined elsewhere', 0, 'Undefined symbol'
	db	0, 'Arithmetic overflow', 0, 2, 8, 'forward reference', 0, 'Unmatched ENDS', 0
	db	'Bad keyword in SEGMENT statement', 0, 'Code or data emission to undeclared segment', 0
	db	43h, 61h, 6Eh, 27h, 't address with currently ASSUMEd segment', 2, 0Ch, 73h, 0
	db	'Forward reference needs override', 0, 'Relative jump out of range', 0
	db	'Recursive definition not allowed for EQU', 0, 'Open segment', 0, 'Open procedure', 0
	db	'ELSE or ENDIF without IF', 0, 'Open conditional', 0, 'Unmatched ENDP', 0, 2, 8, 'radix'
	db	0, 'User generated error', 0, 43h, 61h, 6Eh, 27h, 't override ES segment', 0, 2, 8
	db	'macro argument', 0, 2, 8, 'local argument', 0, 2, 9, 'macro ID', 0
	db	'Duplicate dummy argument', 0, 2, 9, 'dummy argument', 0, 2, 9, 'argument list', 0
	db	'Directive not allowed inside structure definition', 0, 'Declaration needs name', 0
	db	'Open structure definition', 0, 2, 0Ah, 'angle brackets for structure fill', 0, 43h, 61h
	db	6Eh, 27h, 't use macro name in ', 2, 0Eh, 0
	db	'One non-null field allowed per union expansion', 0, 2, 8, 'override in structure', 0
	db	'Segment attributes illegally redefined', 0, 'CS not correctly assumed', 0, 43h, 61h, 6Eh
	db	27h, 't emulate 8087 ', 2, 0Dh, 0, 'Too many errors or warnings', 0
	db	'Record field too large', 0, 'Segment alignment not strict enough', 0, 2, 9
	db	'argument size variable', 0, 'Invalid model type', 0
	db	'Pass-dependent construction encountered', 0, 'CS unreachable from current segment', 0
	db	'Location counter overflow', 0, 'Instruction can be compacted with override', 0
	db	'CS override in protected mode', 0, 'Positive count needed', 0, 'Value out of range', 0
	db	'Symbol is not a segment or already part of group', 0, 'Too many initial values', 0
	db	'ASSUME must be segment', 2, 0Ch, 0, 'Register must be AL or AX', 0, 'Register must be DX'
	db	0, 'Rotate count out of range', 0, 'Rotate count must be constant or CL', 0, 2, 8, 2, 0Dh
	db	' for currently selected processor(s)', 0, 2, 0Bh, 'segment or group quantity', 0, 43h
	db	61h, 6Eh, 27h, 't add relative quantities', 0, 43h, 61h, 6Eh, 27h
	db	't subtract dissimilar relative quantities', 0, 2, 0Bh, 'offset quantity', 0, 2, 0Bh
	db	'offset or pointer quantity', 0, 'Relative quantity illegal', 0, 'Name must come first', 0
	db	'Model must be specified first', 0, 'Not expecting group or segment quantity', 0, 2, 8
	db	'warning ID', 0, 'Assuming segment is 32-bit', 0, 'Expression too complex', 0
	db	'Divide by 0', 0, 2, 9, 'or illegal language ID', 0
	db	'Maximum macro expansion size exceeded', 0, 'Reserved word used as symbol', 0, 2, 9
	db	'text macro', 0, 'String too long', 0, 2, 0Ah, 'quoted string', 0, 'Labels can', 27h
	db	't start with numeric characters', 0, 'USE32 not allowed without .386', 0
	db	'Directive ignored in Turbo Pascal model', 0
	db	'[Constant] assumed to mean immediate constant', 0, 'Segment name is superfluous', 0
	db	'Too many USES', 2, 0Ch, 73h, 0, 2, 9, 'argument or <', 0, 2, 9
	db	'operand - trailing ? assumed', 0, 'USES has no effect without language', 0
	db	'Only one startup sequence allowed', 0, 2, 8, 'segment address', 0
	db	'Near jump or call to different CS', 0, 'Text macro expansion exceeds maximum line length'
	db	0, 'Global type doesn', 27h, 't match symbol type', 0
	db	'Module is pass dependent - compatibility pass was done', 0
	db	'Smart code generation must be enabled', 0
	db	'Auxiliary processor incompatible with main processor', 0
	db	'Symbol redefined or moved between passes', 0, '32-bit value truncated to 16 bits', 0
	db	'**Error** ', 0, '*Warning* ', 0, '**Fatal** ', 0, 'Illegal ', 0, 'Missing ', 0, 'Need '
	db	0, 'Expecting ', 0, ' register', 0, 'instruction', 0, 'expression', 0, 2, 4, 0, 2, 3, 0, 2
	db	7, 0, 3Ah, 20h, 0, ' by ', 0, 'h bytes', 0, 0

; DEBUG_STREAM_HANDLERS (DGROUP:1A70h): The writer of each kind of debug entry recorded by ?DEBUG.
	dw	offset STREAM_COMMENT, offset STREAM_COMMENT_END, offset STREAM_LINE	;@179D0
	dw	offset STREAM_LINE_STEP, offset STREAM_BEGIN_SCOPE, offset STREAM_END_SCOPE
	dw	offset STREAM_LOCALS, offset STREAM_LOCALS_2, offset STREAM_LOCALS_3
	db	0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 1, 0, 2, 2

; COMPILE_PARAM_TEXTS (DGROUP:1A90h): Address and length pairs of the compile parameter texts.
	db	0ACh, 1Ah, 4, 0, 0B0h, 1Ah, 5, 0, 0B5h, 1Ah, 5, 0, 0BAh, 1Ah, 7, 0	;@179F0
	db	0C1h, 1Ah, 7, 0, 0C8h, 1Ah, 7, 0, 0CFh, 1Ah, 7, 0, 0, 6, 0, 2Ah
	db	0, 0, 0, 24h, 0, 0, 0, 0, 24h, 1, 0, 0, 0, 23h, 0, 0
	db	0, 0, 0, 0, 23h, 0, 4, 0, 0, 0, 0, 23h, 0, 1, 0, 0
	db	0, 0, 23h, 0, 5, 0

; FIXUP_LOCATION_TYPES (DGROUP:1AD6h): The fixup location type and frame codes by kind of fixup.
	db	0, 0, 44h, 0, 48h, 2, 4Ch, 0, 48h, 0, 40h, 0, 50h, 0, 0, 0	;@17A36
	db	0, 0, 4, 0, 8, 2, 0Ch, 0, 8, 0, 0, 0, 10h, 0, 0, 0
	db	0, 0, 54h, 0, 48h, 2, 4Ch, 0, 48h, 0, 40h, 0, 50h, 0, 0, 0
	db	0, 0, 4, 0, 8, 2, 0Ch, 0, 8, 0, 0, 0, 10h, 0, 0, 0
	db	0, 0, 45h, 0, 48h, 4, 4Dh, 0, 48h, 0, 40h, 0, 50h, 0, 0, 0
	db	0, 0, 5, 0, 8, 4, 0Dh, 0, 8, 0, 0, 0, 10h, 0, 0, 0
	db	0, 0, 55h, 0, 48h, 4, 4Dh, 0, 48h, 0, 40h, 0, 50h, 0, 0, 0
	db	0, 0, 5, 0, 8, 4, 0Dh, 0, 8, 0, 0, 0, 10h, 0, 0, 0
	db	0, 0, 54h, 0, 48h, 4, 58h, 0, 48h, 0, 40h, 0, 50h, 0, 0, 0
	db	0, 0, 14h, 0, 8, 4, 18h, 0, 8, 0, 0, 0, 10h, 0, 0, 0
	db	0, 0, 54h, 0, 48h, 4, 58h, 0, 48h, 0, 40h, 0, 50h, 0, 0, 0
	db	0, 0, 14h, 0, 8, 4, 18h, 0, 8, 0, 0, 0, 10h, 0, 0, 0
	db	0CDh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0FCh, 3Fh, 0Bh, 0D7h, 0A3h, 70h, 3Dh, 0Ah
	db	0D7h, 0A3h, 0FAh, 3Fh, 2Ch, 65h, 19h, 0E2h, 58h, 17h, 0B7h, 0D1h, 0F5h, 3Fh, 0FDh, 0CEh
	db	61h, 84h, 11h, 77h, 0CCh, 0ABh, 0ECh, 3Fh, 5Ch, 0E1h, 4Dh, 0C4h, 0BEh, 94h, 95h, 0E6h
	db	0D9h, 3Fh, 0BAh, 94h, 39h, 45h, 0ADh, 1Eh, 0B1h, 0CFh, 0B4h, 3Fh, 0A5h, 0E9h, 39h, 0A5h
	db	27h, 0EAh, 7Fh, 0A8h, 6Ah, 3Fh, 0A1h, 0E4h, 0BCh, 64h, 7Ch, 46h, 0D0h, 0DDh, 0D5h, 3Eh
	db	3Ah, 19h, 'zc%C1', 0C0h, 0ACh, 3Dh, 1Ch, 0D2h, 23h, 0DBh, 32h, 0EEh, 49h, 90h, 5Ah, 3Bh
	db	0BEh, 0C0h, 57h, 0DAh, 0A5h, 82h, 0A6h, 0A2h, 0B5h, 36h, 0E4h, '-64OS', 0AEh, 0CEh, 6Bh
	db	2Dh, 0DEh, 9Fh, 0CEh, 0D2h, 0C8h, 4, 0DDh, 0A6h, 0D8h, 1Ah, 0, 0, 0, 0, 0
	db	0, 0, 0A0h, 1, 40h, 0, 0, 0, 0, 0, 0, 0, 0C8h, 3, 40h, 0
	db	0, 0, 0, 0, 0, 40h, 9Ch, 8, 40h, 0, 0, 0, 0, 0, 20h, 0BCh
	db	0BEh, 11h, 40h, 0, 0, 0, 4, 0BFh, 0C9h, 1Bh, 8Eh, 24h, 40h, 9Eh, 0B5h, 70h
	db	2Bh, 0A8h, 0ADh, 0C5h, 9Dh, 49h, 40h, 0D5h, 0A6h, 0CFh, 0FFh, 49h, 1Fh, 78h, 0C2h, 93h
	db	40h, 0E0h, 8Ch, 0E9h, 80h, 0C9h, 47h, 0BAh, 93h, 28h, 41h, 8Eh, 0DEh, 0F9h, 9Dh, 0FBh
	db	0EBh, 7Eh, 0AAh, 51h, 42h, 0C7h, 91h, 0Eh, 0A6h, 0AEh, 0A0h, 19h, 0E3h, 0A3h, 44h, 17h
	db	0Ch, 75h, 81h, 86h, 75h, 76h, 0C9h, 48h, 49h, 0E5h, 5Dh, 3Dh, 0C5h, 5Dh, 3Bh, 8Bh
	db	9Eh, 92h, 52h, 9Bh, 97h, 20h, 8Ah, 2, 52h, 60h, 0C4h, 25h, 65h, 1Ah, 21h, 0AFh
	db	7Fh, 0D1h, 0A1h, 0A3h, 96h, 4Ch, 8Ah, 5, '.TYPE', 0

; SIZE_CODES_BY_TYPE (DGROUP:1CABh): The size code for each type.
	db	0, 1, 2, 0, 3, 0, 5, 0, 4, 0, 6	;@17C0B

; SIZE_CODES_SPECIAL (DGROUP:1CB6h): The size code for the special negative type values.
	db	8, 9	;@17C16

; REGISTER_VALUES (DGROUP:1CB8h): The value of each register symbol as a term.
	db	1, 0, 2, 0, 4, 0, 8, 0, 6, 0, 6, 0, 0Ah, 0, 0FFh, 0FFh	;@17C18
	db	0FEh, 0FFh, 0, 0

; MOV_SPECIAL_OPCODES (DGROUP:1CCCh): The 0F opcodes MOV uses for control, debug and test registers.
	db	0, 20h, 10h, 20h, 18h, 20h, 0, 21h, 8, 21h, 10h, 21h, 18h, '!0!8!', 18h, '$ $($0$8$&.6>de'	;@17C2C

; FPU_SEG_FIXUPS_1 (DGROUP:1CEEh): The first emulator fixup for each segment override of an FPU instruction.
	db	'VVTVXVRV', 0, 0, 0, 0	;@17C4E

; FPU_SEG_FIXUPS_2 (DGROUP:1CFAh): The second emulator fixup for each segment override of an FPU instruction.
	db	0, 0, '`VbV^V', 0, 0, 0, 0, 80h, 80h, 80h, 3, 80h, 2, 0, 1, 80h	;@17C5A
	db	80h, 6, 4, 80h, 80h, 7, 5, 6, 7, 80h, 80h, 4, 5, 80h, 80h

; OPERAND_TEXT_HANDLERS (DGROUP:1D1Eh): The writer of an operand's listing text by its kind.
	dw	offset WRITE_OFFSET_OPERAND, offset WRITE_OFFSET_OPERAND	;@17C7E
	dw	offset WRITE_SEGMENT_OPERAND, offset WRITE_SEGMENT_OPERAND
	dw	offset WRITE_NAME_PLUS_OFFSET, offset WRITE_OFFSET_OPERAND
	dw	offset WRITE_OFFSET_OPERAND

; TERM_KIND_HANDLERS (DGROUP:1D2Ch): The term handler for each kind of symbol.
	dw	offset TERM_UNDEFINED, offset TERM_REGISTER_KIND, offset TERM_REGISTER_KIND	;@17C8C
	dw	offset TERM_STRUCTURE, offset TERM_STRUC_MEMBER, offset TERM_SEGMENT_OR_GROUP
	dw	offset TERM_SEGMENT_OR_GROUP, offset TERM_REGISTER_KIND, offset TERM_EQUALS_VALUE
	dw	offset TERM_EXTERNAL, offset TERM_RECORD_FIELD, offset TERM_DIGIT_NAME
	dw	offset TERM_EQU_VALUE, offset TERM_RECORD, offset TERM_REGISTER_KIND
	dw	offset TERM_NEAR_LABEL, offset TERM_SEGMENT_NAME
	db	'PROCBEGINPROCENDSTARTUPEND', 9, 'PUSH', 9, 42h, 50h, 0Dh, 9
	db	4Dh, 4Fh, 56h, 9, 'BP,SP', 0Dh, 9, 'PUSH', 9, 44h, 53h, 0Dh, 9, 50h, 4Fh, 50h
	db	9, 41h, 58h, 0Dh, 9, 'XCHG', 9, 'AX,AX', 0Dh, 9, 49h, 4Eh, 43h, 9, 42h, 50h
	db	0Dh, 9, 4Dh, 4Fh, 56h, 9, 'DS,AX', 0Dh, 9, 53h, 55h, 42h, 9, 'BP,2', 0Dh, 9
	db	50h, 4Fh, 50h, 9, 44h, 53h, 0Dh, 9, 44h, 45h, 43h, 9, 42h, 50h, 0Dh, 9
	db	53h, 55h, 42h, 9, 'SP,0000h', 0Dh, 9, 'ENTERW', 9, '0000h,0', 0Dh, 9, 'PUSH', 9, 0, 9
	db	50h, 4Fh, 50h, 9, 0, 9, 4Dh, 4Fh, 56h, 9, 'SP,BP', 0Dh, 9, 50h, 4Fh, 50h
	db	9, 42h, 50h, 0Dh, 9, 'LEAVEW', 0Dh, 9, 52h, 45h, 54h, 9, '0000h', 0Dh, 9, 4Fh
	db	52h, 47h, 9, '100h', 0Dh, 9, 'END @Startup', 0Dh, '@Startup:', 0Dh, 9, 4Dh, 4Fh, 56h, 9
	db	'DX,@data', 0Dh, 9, 4Dh, 4Fh, 56h, 9, 'DS,DX', 0Dh, 9, 4Dh, 4Fh, 56h, 9, 'BX,SS', 0Dh
	db	9, 53h, 55h, 42h, 9, 'BX,DX', 0Dh, 9, 53h, 48h, 4Ch, 9, 'BX,1', 0Dh, 9, 53h
	db	48h, 4Ch, 9, 'BX,4', 0Dh, 9, 43h, 4Ch, 49h, 0Dh, 9, 4Dh, 4Fh, 56h, 9, 'SS,DX'
	db	0Dh, 9, 41h, 44h, 44h, 9, 'SP,BX', 0Dh, 9, 53h, 54h, 49h, 0Dh, 68h, 1Dh, 71h
	db	1Dh, 0, 0, 7Ch, 1Dh, 85h, 1Dh, 8Dh, 1Dh, 99h, 1Dh, 68h, 1Dh, 71h, 1Dh, 7Ch
	db	1Dh, 0A1h, 1Dh, 0, 0, 99h, 1Dh, 68h, 1Dh, 71h, 1Dh, 0, 0, 0ACh, 1Dh, 0F1h
	db	1Dh, 0, 0, 0B6h, 1Dh, 0FCh, 1Dh, 0BEh, 1Dh, 0, 0, 17h, 1Eh, 2Fh, 1Eh, 0
	db	0, 2Fh, 1Eh, 39h, 1Eh, 47h, 1Eh, 0, 0, 52h, 1Eh, 5Dh, 1Eh, 68h, 1Eh, 68h
	db	1Eh, 68h, 1Eh, 68h, 1Eh, 7Ch, 1Eh, 81h, 1Eh, 8Ch, 1Eh, 97h, 1Eh, 0, 0, 52h
	db	1Eh, 5Dh, 1Eh, 72h, 1Eh, 81h, 1Eh, 8Ch, 1Eh, 0, 0

; PROLOG_HANDLERS (DGROUP:1EFAh): The entry code handler for each prolog type.
	dw	offset PROLOG_NORMAL, offset PROLOG_WINDOWS, offset PROLOG_ODDNEAR	;@17E5A
	dw	offset PROLOG_ODDFAR

; EPILOG_HANDLERS (DGROUP:1F02h): The exit code handler for each prolog type.
	dw	offset EPILOG_NORMAL, offset EPILOG_WINDOWS, offset EPILOG_ODDNEAR	;@17E62
	dw	offset EPILOG_ODDFAR

; MEMBER_CHAIN_HANDLERS (DGROUP:1F0Ah): The handlers for the member and index parts after a term.
	dw	offset OP_BRACKET, offset OP_PAREN, offset OP_LENGTH, offset OP_SIZE, offset OP_MASK	;@17E6A
	dw	offset OP_WIDTH

; UNARY_OP_HANDLERS (DGROUP:1F16h): The handler of each unary operator.
	dw	offset UNARY_TYPE, offset UNARY_HIGH, offset UNARY_LOW, offset UNARY_OFFSET	;@17E76
	dw	offset UNARY_SEG, offset UNARY_THIS

; TERM_OP_HANDLERS (DGROUP:1F22h): The handler of each keyword operator in a term.
	dw	offset TERM_OFFSET, offset TERM_SEG, offset TERM_THIS, offset TERM_BRACKET	;@17E82
	dw	offset TERM_PAREN, offset TERM_LENGTH, offset TERM_SIZE, offset TERM_MASK
	dw	offset TERM_WIDTH

; MUL_OP_HANDLERS (DGROUP:1F34h): The handler of each multiplying operator.
	dw	offset OP_MUL, offset OP_DIV, offset OP_MOD, offset OP_SHL, offset OP_SHR	;@17E94

; RELATIONAL_OP_HANDLERS (DGROUP:1F3Eh): The handler of each relational operator.
	dw	offset OP_EQ, offset OP_NE, offset OP_LT, offset OP_LE, offset OP_GT, offset OP_GE	;@17E9E

; TYPE_PREFIX_HANDLERS (DGROUP:1F4Ah): The handler of each type keyword before an operand.
	dw	offset TYPE_UNKNOWN, offset TYPE_BYTE, offset TYPE_WORD, offset TYPE_DWORD	;@17EAA
	dw	offset TYPE_QWORD, offset TYPE_PWORD, offset TYPE_PWORD, offset TYPE_TBYTE
	dw	offset TYPE_SHORT, offset TYPE_NEAR, offset TYPE_FAR, offset TYPE_PROC
	dw	offset TYPE_DATAPTR, offset TYPE_CODEPTR

; DATA_ITEM_HANDLERS (DGROUP:1F66h): The routine that assembles one value of each data size, DB to DT, by the type code less 21h.
	dw	offset DATA_ITEM_DB, offset DATA_ITEM_DW, offset DATA_ITEM_DD, offset DATA_ITEM_DQ	;@17EC6
	dw	offset DATA_ITEM_DF, offset DATA_ITEM_DT

; DATA_RESERVE_HANDLERS (DGROUP:1F72h): The routine that reserves one uninitialized item of each data size, DB to DT, by the type code less 21h.
	dw	offset RESERVE_1, offset RESERVE_2, offset RESERVE_4, offset RESERVE_8	;@17ED2
	dw	offset RESERVE_6, offset RESERVE_10

; INIT_VALUE_HANDLERS (DGROUP:1F7Eh): The data value routine for a structure member of each size 0 to 10, ERROR_STRUCT_OVERRIDE for sizes no data item has.
	dw	offset ERROR_STRUCT_OVERRIDE, offset DATA_ITEM_DB, offset DATA_ITEM_DW	;@17EDE
	dw	offset ERROR_STRUCT_OVERRIDE, offset DATA_ITEM_DD, offset ERROR_STRUCT_OVERRIDE
	dw	offset DATA_ITEM_DF, offset ERROR_STRUCT_OVERRIDE, offset DATA_ITEM_DQ
	dw	offset ERROR_STRUCT_OVERRIDE, offset DATA_ITEM_DT

; DATA_VALUE_HANDLERS (DGROUP:1F94h): The handler of each kind of data definition value.
	dw	offset DATA_DEBUG_TYPE, offset DATA_DEBUG_NEAR_PTR, offset DATA_DEBUG_FAR_PTR	;@17EF4
	dw	offset DATA_DEBUG_NEAR32_PTR, offset DATA_DEBUG_FAR32_PTR

; DGROUP:1F9Eh: FOR_EACH_MEMBER's routines (SI) for members given no value, one per member kind:
; structure, data, "?", address, union.
	dw	offset INIT_STRUC_DEFAULT, offset INIT_COPY_VALUE, offset INIT_RESERVED	;@17EFE
	dw	offset INIT_ADDRESS, offset INIT_UNION_DEFAULT

; DGROUP:1FA8h: FOR_EACH_MEMBER's routines (SI) for members given a value, one per member kind:
; structure, data, "?", address, union.
	dw	offset INIT_STRUC_VALUE, offset INIT_DATA_VALUE, offset INIT_DATA_VALUE	;@17F08
	dw	offset INIT_ADDRESS_VALUE, offset STOP_MEMBER_WALK

; DGROUP:1FB2h: FOR_EACH_MEMBER's routines (SI) for the size of the members, one per member kind:
; structure, data, "?", address, union.
	dw	offset MEMBER_SIZE_STRUC, offset MEMBER_SIZE_DATA, offset MEMBER_SIZE_DATA	;@17F12
	dw	offset MEMBER_SIZE_SKIP, offset STOP_MEMBER_WALK

; DGROUP:1FBCh: FOR_EACH_MEMBER's routines (SI) for the defaults of a structure, one per member
; kind: structure, data, "?", address, union.
	dw	offset EMIT_STRUC_DEFAULTS, offset INIT_COPY_VALUE, offset INIT_RESERVED	;@17F1C
	dw	offset INIT_ADDRESS, offset STOP_MEMBER_WALK

; DGROUP:1FC6h: FOR_EACH_MEMBER's routines (SI) for the members emitted one by one, one per member
; kind: structure, data, "?", address, union.
	dw	offset EMIT_STRUC_MEMBER, offset INIT_COPY_VALUE, offset INIT_RESERVED	;@17F26
	dw	offset INIT_ADDRESS, offset EMIT_UNION_MEMBER

; DGROUP:1FD0h: FOR_EACH_MEMBER's routines (SI) for members skipped in the initializer, one per
; member kind: structure, data, "?", address, union.
	dw	offset SKIP_INIT_VALUE, offset SKIP_INIT_VALUE, offset SKIP_INIT_VALUE	;@17F30
	dw	offset INIT_ADDRESS_VALUE, offset STOP_MEMBER_WALK

; DGROUP:1FDAh: FOR_EACH_MEMBER's routines (SI) for nested initializers skipped, one per member
; kind: structure, data, "?", address, union.
	dw	offset SKIP_INIT_STRUC, offset CONTINUE_MEMBER_WALK, offset CONTINUE_MEMBER_WALK	;@17F3A
	dw	offset CONTINUE_MEMBER_WALK, offset SKIP_INIT_UNION

; DGROUP:1FE4h: FOR_EACH_MEMBER's routines (SI) for whether a member holds data, one per member
; kind: structure, data, "?", address, union.
	dw	offset STRUC_HAS_DATA, offset MEMBER_HAS_DATA, offset MEMBER_HAS_NO_DATA	;@17F44
	dw	offset MEMBER_HAS_DATA, offset STRUC_HAS_DATA
	db	20h, 0

; ALIGN_CHECK_HANDLERS (DGROUP:1FF0h): The alignment check for each segment alignment.
	dw	offset ALIGN_CHECK_NONE, offset ALIGN_CHECK_BYTE, offset ALIGN_CHECK_WORD	;@17F50
	dw	offset ALIGN_CHECK_DWORD, offset ALIGN_CHECK_DWORD

; FRAME_ITEM_HANDLERS (DGROUP:1FFAh): The handlers that define an ARG or LOCAL name by its kind.
	dw	offset NAMED_DEBUG_TYPE, offset NAMED_DEBUG_NEAR_PTR, offset NAMED_DEBUG_FAR_PTR	;@17F5A
	dw	offset NAMED_DEBUG_NEAR32_PTR, offset NAMED_DEBUG_FAR32_PTR

; WARNING_CLASS_BITS (DGROUP:2004h): The bit of each warning class name.
	db	1, 0, 4, 0, 8, 0, 10h, 0, 40h, 0, 0, 1, 0, 2, 0, 4	;@17F64
	db	0, 8, 0, 10h, 0, 20h, 0, 40h, 0, 80h, 2, 0, 20h, 0, 80h, 0

; SEGMENT_ATTR_HANDLERS (DGROUP:2024h): The handler of each SEGMENT attribute.
	dw	offset SEGATTR_BYTE, offset SEGATTR_WORD, offset SEGATTR_DWORD, offset SEGATTR_PARA	;@17F84
	dw	offset SEGATTR_PAGE, offset SEGATTR_PRIVATE, offset SEGATTR_PUBLIC
	dw	offset SEGATTR_STACK, offset SEGATTR_COMMON, offset SEGATTR_MEMORY
	dw	offset SEGATTR_AT, offset SEGATTR_USE16, offset SEGATTR_USE32
	dw	offset SEGATTR_VIRTUAL, offset SEGATTR_MEMPAGE, offset SEGATTR_READONLY
	dw	offset SEGATTR_EXECONLY, offset SEGATTR_EXECREAD, offset SEGATTR_READWRITE

; QDEBUG_HANDLERS (DGROUP:204Ah): The handler of each ?DEBUG directive word.
	dw	offset QDEBUG_C, offset QDEBUG_B, offset QDEBUG_E, offset QDEBUG_L, offset QDEBUG_S	;@17FAA
	dw	offset QDEBUG_F

; MODEL_WORD_HANDLERS (DGROUP:2056h): The handler of each MODEL model and stack option.
	dw	offset MODEL_FARSTACK, offset MODEL_NEARSTACK, offset MODEL_TINY, offset MODEL_SMALL	;@17FB6
	dw	offset MODEL_MEDIUM, offset MODEL_COMPACT, offset MODEL_LARGE, offset MODEL_HUGE
	dw	offset MODEL_TCHUGE, offset MODEL_TPASCAL

; MODEL_DGROUP_HANDLERS (DGROUP:206Ah): The DGROUP setup handlers chosen after MODEL.
	dw	offset STACKOPT_FARSTACK, offset STACKOPT_NEARSTACK	;@17FCA

; LANGUAGE_CODES (DGROUP:206Eh): The language code bits for each language name.
	db	'P000', 0, 10h, 'CALLPROC', 9, 'CALL', 9, 0, 9, 'PUSH', 9, 0, 9, 41h, 44h, 44h	;@17FCE
	db	9, 'SP,0000h', 0Dh, 4Ch, 3
	dw	DGROUP
	db	7, 6
	dw	DGROUP
	dd	LIST_INIT
	dd	SYMBOLS_INIT
	db	68h, 25h
	dw	DGROUP
	db	0A2h, 36h
	dw	DGROUP
	db	'??date equ "'

; DATE_TEXT (DGROUP:20BCh): The text of ??date, its month digits written first.
	db	6Dh, 6Dh	;@1801C

; DATE_EQU_SEPARATOR1 (DGROUP:20BEh): First date separator character in the ??date equate text, from the country settings.
	db	2Fh	;@1801E

; DATE_EQU_FIELD2 (DGROUP:20BFh): Second two digit field of the ??date equate text, in the country's date order.
	db	64h, 64h	;@1801F

; DATE_EQU_SEPARATOR2 (DGROUP:20C1h): Second date separator character in the ??date equate text.
	db	2Fh	;@18021

; DATE_EQU_FIELD3 (DGROUP:20C2h): Third two digit field of the ??date equate text, in the country's date order.
	db	79h, 79h, 22h, 0Dh, '??time equ "'	;@18022

; TIME_EQU_HOURS (DGROUP:20D2h): Hours digits of the ??time equate text.
	db	68h, 68h	;@18032

; TIME_EQU_SEPARATOR1 (DGROUP:20D4h): First time separator character in the ??time equate text.
	db	3Ah	;@18034

; TIME_EQU_MINUTES (DGROUP:20D5h): Minutes digits of the ??time equate text.
	db	6Dh, 6Dh	;@18035

; TIME_EQU_SEPARATOR2 (DGROUP:20D7h): Second time separator character in the ??time equate text.
	db	3Ah	;@18037

; TIME_EQU_SECONDS (DGROUP:20D8h): Seconds digits of the ??time equate text.
	db	73h, 73h, 22h, 0Dh, '??filename equ "nnnnnnnn"', 0Dh, '??version equ '	;@18038

; VERSION_EQU_MAJOR (DGROUP:2104h): Major version digits (the xx of xx*256+yy) in the ??version equate text.
	db	'xx*256+'	;@18064

; VERSION_EQU_MINOR (DGROUP:210Bh): Minor version digits (the yy of xx*256+yy) in the ??version equate text.
	db	79h, 79h, 0Dh, '0101H', 0	;@1806B

; NAMED_STATEMENT_TABLE (DGROUP:2114h): Jump table of handlers for statements whose name comes first, such as name EQU and name SIZESTR.
	dw	offset NAMED_SIZESTR, offset NAMED_CATSTR, offset NAMED_SUBSTR, offset NAMED_INSTR	;@18074
	dw	offset NAMED_COLON, offset NAMED_EQUALS, offset NAMED_DB, offset NAMED_DW
	dw	offset NAMED_DD, offset NAMED_EQU, offset NAMED_DQ, offset NAMED_DP, offset NAMED_DP
	dw	offset NAMED_DT, offset NAMED_PROC, offset NAMED_ENDP, offset NAMED_LABEL
	dw	offset NAMED_SEGMENT, offset ENDS_STATEMENT, offset NAMED_GROUP, offset NAMED_MACRO
	dw	offset NAMED_STRUC, offset NAMED_RECORD, offset NAMED_UNION

; STATEMENT_HANDLER_TABLE (DGROUP:2144h): Jump table of directive and instruction handlers indexed by keyword number.
	dw	offset DIR_COMMENT, offset DIR_ERR, offset DIR_ERRIF, offset DIR_ERRIFE	;@180A4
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
	db	7
	db	'COMMENT', 4, '.ERR', 6, '.ERRNZ', 5, '.ERRE', 5, '.ERR1', 5, '.ERR2', 5, '.ERRB', 7
	db	'.ERRDEF', 7, '.ERRDIF', 7, '.ERRIDN', 6, '.ERRNB', 8, '.ERRNDEF', 8, '.ERRDIFI', 8
	db	'.ERRIDNI', 4, '%OUT', 5, 'TITLE', 6, 'SUBTTL', 1, 25h, 2, 49h, 46h, 3, 49h, 46h, 45h
	db	3, 49h, 46h, 31h, 3, 49h, 46h, 32h, 3, 49h, 46h, 42h, 5, 'IFDEF', 5, 'IFDIF'
	db	5, 'IFIDN', 4, 'IFNB', 6, 'IFNDEF', 6, 'IFDIFI', 6, 'IFIDNI', 6, 'ELSEIF', 7, 'ELSEIFE', 7
	db	'ELSEIF1', 7, 'ELSEIF2', 7, 'ELSEIFB', 9, 'ELSEIFDEF', 9, 'ELSEIFDIF', 9, 'ELSEIFIDN', 8
	db	'ELSEIFNB', 0Ah, 'ELSEIFNDEF', 0Ah, 'ELSEIFDIFI', 0Ah, 'ELSEIFIDNI', 7, 'INCLUDE', 0Ah
	db	'INCLUDELIB', 4, 'NAME', 5, 'EXTRN', 6, 'PUBLIC', 4, 'COMM', 6, 'GLOBAL', 9, 'PUBLICDLL'
	db	2, 44h, 42h, 2, 44h, 57h, 2, 44h, 44h, 2, 44h, 51h, 2, 44h, 50h, 2
	db	44h, 46h, 2, 44h, 54h, 3, 41h, 44h, 44h, 2, 4Fh, 52h, 3, 41h, 44h, 43h
	db	3, 53h, 42h, 42h, 3, 41h, 4Eh, 44h, 3, 53h, 55h, 42h, 3, 58h, 4Fh, 52h
	db	3, 43h, 4Dh, 50h, 4, 'XCHG', 4, 'TEST', 3, 4Dh, 4Fh, 56h, 3, 45h, 53h, 43h
	db	3, 4Ah, 4Dh, 50h, 4, 'CALL', 3, 49h, 4Eh, 54h, 3, 49h, 4Eh, 43h, 3, 44h
	db	45h, 43h, 4, 'PUSH', 3, 50h, 4Fh, 50h, 3, 41h, 41h, 44h, 3, 41h, 41h, 4Dh
	db	2, 49h, 4Eh, 3, 4Fh, 55h, 54h, 3, 4Ch, 45h, 41h, 3, 4Ch, 44h, 53h, 3
	db	4Ch, 45h, 53h, 3, 44h, 49h, 56h, 3, 4Dh, 55h, 4Ch, 4, 'IDIV', 4, 'IMUL', 3
	db	4Eh, 45h, 47h, 3, 4Eh, 4Fh, 54h, 3, 52h, 4Fh, 4Ch, 3, 52h, 4Fh, 52h, 3
	db	53h, 41h, 4Ch, 3, 53h, 48h, 4Ch, 3, 53h, 41h, 52h, 3, 53h, 48h, 52h, 3
	db	52h, 43h, 4Ch, 3, 52h, 43h, 52h, 3, 41h, 41h, 41h, 3, 41h, 41h, 53h, 3
	db	43h, 42h, 57h, 3, 43h, 4Ch, 43h, 3, 43h, 4Ch, 44h, 3, 43h, 4Ch, 49h, 3
	db	43h, 4Dh, 43h, 5, 'CMPSB', 5, 'CMPSW', 3, 43h, 57h, 44h, 3, 44h, 41h, 41h, 3
	db	44h, 41h, 53h, 3, 48h, 4Ch, 54h, 4, 'INTO', 4, 'IRET', 4, 'LAHF', 5, 'LODSB', 5
	db	'LODSW', 5, 'MOVSB', 5, 'MOVSW', 3, 4Eh, 4Fh, 50h, 4, 'POPF', 5, 'PUSHF', 4, 'SAHF', 5
	db	'SCASB', 5, 'SCASW', 3, 53h, 54h, 43h, 3, 53h, 54h, 44h, 3, 53h, 54h, 49h, 5
	db	'STOSB', 5, 'STOSW', 4, 'WAIT', 5, 'XLATB', 4, 'STOS', 4, 'SCAS', 4, 'LODS', 4, 'XLAT', 4
	db	'MOVS', 4, 'CMPS', 4, 'LOCK', 3, 52h, 45h, 50h, 4, 'REPE', 4, 'REPZ', 5, 'REPNE', 5
	db	'REPNZ', 5, 'SEGCS', 5, 'SEGDS', 5, 'SEGSS', 5, 'SEGES', 5, 'SEGFS', 5, 'SEGGS', 3, 52h
	db	45h, 54h, 4, 'RETN', 4, 'RETF', 7, 'RETCODE', 2, 4Ah, 41h, 4, 'JNBE', 3, 4Ah, 41h
	db	45h, 3, 4Ah, 4Eh, 42h, 3, 4Ah, 4Eh, 43h, 2, 4Ah, 42h, 4, 'JNAE', 2, 4Ah
	db	43h, 3, 4Ah, 42h, 45h, 3, 4Ah, 4Eh, 41h, 4, 'JCXZ', 2, 4Ah, 45h, 2, 4Ah
	db	5Ah, 2, 4Ah, 47h, 4, 'JNLE', 3, 4Ah, 47h, 45h, 3, 4Ah, 4Eh, 4Ch, 2, 4Ah
	db	4Ch, 4, 'JNGE', 3, 4Ah, 4Ch, 45h, 3, 4Ah, 4Eh, 47h, 3, 4Ah, 4Eh, 45h, 3
	db	4Ah, 4Eh, 5Ah, 3, 4Ah, 4Eh, 4Fh, 3, 4Ah, 4Eh, 53h, 3, 4Ah, 4Eh, 50h, 3
	db	4Ah, 50h, 4Fh, 2, 4Ah, 4Fh, 2, 4Ah, 50h, 3, 4Ah, 50h, 45h, 2, 4Ah, 53h
	db	4, 'LOOP', 5, 'LOOPE', 5, 'LOOPZ', 6, 'LOOPNE', 6, 'LOOPNZ', 5, 'LOOPW', 6, 'LOOPWE', 6
	db	'LOOPWZ', 7, 'LOOPWNE', 7, 'LOOPWNZ', 4, 'FADD', 4, 'FDIV', 5, 'FDIVR', 4, 'FMUL', 4
	db	'FSUB', 5, 'FSUBR', 4, 'FCOM', 5, 'FCOMP', 3, 46h, 53h, 54h, 5, 'F2XM1', 4, 'FABS', 4
	db	'FCHS', 5, 'FCLEX', 7, 'FDECSTP', 5, 'FDISI', 4, 'FENI', 7, 'FINCSTP', 5, 'FINIT', 4
	db	'FLD1', 6, 'FLDL2E', 6, 'FLDL2T', 6, 'FLDLG2', 6, 'FLDLN2', 5, 'FLDPI', 4, 'FLDZ', 4
	db	'FNOP', 6, 'FPATAN', 5, 'FPREM', 5, 'FPTAN', 7, 'FRNDINT', 6, 'FSCALE', 5, 'FSQRT', 4
	db	'FTST', 4, 'FXAM', 7, 'FXTRACT', 5, 'FYL2X', 7, 'FYL2XP1', 6, 'FNCLEX', 6, 'FNDISI', 5
	db	'FNENI', 6, 'FNINIT', 5, 'FADDP', 5, 'FDIVP', 6, 'FDIVRP', 5, 'FMULP', 5, 'FSUBP', 6
	db	'FSUBRP', 4, 'FXCH', 6, 'FCOMPP', 5, 'FFREE', 5, 'FIADD', 5, 'FICOM', 6, 'FICOMP', 5
	db	'FIDIV', 6, 'FIDIVR', 5, 'FIMUL', 4, 'FIST', 5, 'FISUB', 6, 'FISUBR', 5, 'FLDCW', 5
	db	'FSTCW', 5, 'FSTSW', 6, 'FNSTCW', 6, 'FNSTSW', 6, 'FLDENV', 6, 'FRSTOR', 5, 'FSAVE', 6
	db	'FSTENV', 6, 'FNSAVE', 7, 'FNSTENV', 3, 46h, 4Ch, 44h, 4, 'FSTP', 4, 'FILD', 5, 'FISTP', 4
	db	'FBLD', 5, 'FBSTP', 5, 'FWAIT', 6, 'FSETPM', 5, 'FUCOM', 6, 'FUCOMP', 7, 'FUCOMPP', 6
	db	'FPREM1', 4, 'FCOS', 4, 'FSIN', 7, 'FSINCOS', 5, 'PUSHA', 4, 'POPA', 5, 'LEAVE', 4, 'INSB'
	db	4, 'INSW', 5, 'OUTSB', 5, 'OUTSW', 3, 49h, 4Eh, 53h, 4, 'OUTS', 5, 'BOUND', 5, 'ENTER'
	db	4, 'ARPL', 4, 'CLTS', 4, 'LLDT', 4, 'LMSW', 3, 4Ch, 54h, 52h, 4, 'SLDT', 4, 'SMSW'
	db	3, 53h, 54h, 52h, 4, 'VERR', 4, 'VERW', 4, 'LGDT', 4, 'LIDT', 4, 'SGDT', 4, 'SIDT'
	db	3, 4Ch, 41h, 52h, 3, 4Ch, 53h, 4Ch, 4, 'INVD', 6, 'WBINVD', 6, 'INVLPG', 2, 42h
	db	54h, 3, 42h, 54h, 43h, 3, 42h, 54h, 52h, 3, 42h, 54h, 53h, 3, 42h, 53h
	db	46h, 3, 42h, 53h, 52h, 5, 'MOVSX', 5, 'MOVZX', 4, 'SHLD', 4, 'SHRD', 4, 'SETA', 5
	db	'SETAE', 4, 'SETB', 5, 'SETBE', 4, 'SETC', 4, 'SETE', 4, 'SETG', 5, 'SETGE', 4, 'SETL', 5
	db	'SETLE', 5, 'SETNA', 6, 'SETNAE', 5, 'SETNB', 6, 'SETNBE', 5, 'SETNC', 5, 'SETNE', 5
	db	'SETNG', 6, 'SETNGE', 5, 'SETNL', 6, 'SETNLE', 5, 'SETNO', 5, 'SETNP', 5, 'SETNS', 5
	db	'SETNZ', 4, 'SETO', 4, 'SETP', 5, 'SETPE', 5, 'SETPO', 4, 'SETS', 4, 'SETZ', 4, 'CWDE', 5
	db	'CMPSD', 3, 43h, 44h, 51h, 4, 'INSD', 5, 'IRETD', 5, 'LODSD', 5, 'MOVSD', 5, 'OUTSD', 5
	db	'POPAD', 5, 'POPFD', 6, 'PUSHAD', 6, 'PUSHFD', 5, 'SCASD', 5, 'STOSD', 3, 4Ch, 53h, 53h, 3
	db	4Ch, 46h, 53h, 3, 4Ch, 47h, 53h, 5, 'LOOPD', 6, 'LOOPDE', 6, 'LOOPDZ', 7, 'LOOPDNE', 7
	db	'LOOPDNZ', 5, 'JECXZ', 6, 'ENTERW', 6, 'ENTERD', 6, 'LEAVEW', 6, 'LEAVED', 5, 'BSWAP', 4
	db	'XADD', 7, 'CMPXCHG', 6, '?DEBUG', 5, 'LOCAL', 3, 41h, 52h, 47h, 4, 'USES', 6, 'ASSUME', 5
	db	'ALIGN', 7, 'DISPLAY', 6, 'DOSSEG', 5, 'MODEL', 7, 'CODESEG', 5, 'STACK', 5, 'CONST', 7
	db	'DATASEG', 8, 'UDATASEG', 7, 'FARDATA', 8, 'UFARDATA', 0Bh, 'STARTUPCODE', 4, 'EVEN', 8
	db	'EVENDATA', 5, 'EXITM', 4, 'ENDM', 3, 45h, 52h, 52h, 5, 'ERRIF', 6, 'ERRIFE', 6, 'ERRIF1'
	db	6, 'ERRIF2', 6, 'ERRIFB', 8, 'ERRIFDEF', 8, 'ERRIFDIF', 8, 'ERRIFIDN', 7, 'ERRIFNB', 9
	db	'ERRIFNDEF', 9, 'ERRIFDIFI', 9, 'ERRIFIDNI', 4, 'ELSE', 5, 'ENDIF', 3, 4Fh, 52h, 47h, 5
	db	'RADIX', 5, 'P8086', 4, 'P186', 5, 'P286N', 4, 'P286', 5, 'P386N', 4, 'P386', 5, 'P486N'
	db	4, 'P486', 5, 'PNO87', 5, 'P8087', 4, 'P287', 4, 'P387', 8, 'MULTERRS', 0Ah, 'NOMULTERRS'
	db	4, 'WARN', 6, 'NOWARN', 6, 'MASM51', 8, 'NOMASM51', 4, 'EMUL', 6, 'NOEMUL', 5, 'IDEAL', 4
	db	'MASM', 6, 'QUIRKS', 5, 'JUMPS', 7, 'NOJUMPS', 5, 'SMART', 7, 'NOSMART', 6, 'LOCALS', 8
	db	'NOLOCALS', 5, 'MACRO', 4, 'REPT', 3, 49h, 52h, 50h, 4, 'IRPC', 5, 'PURGE', 5, 'STRUC', 5
	db	'UNION', 6, 'RECORD', 7, 'SEGMENT', 4, 'ENDS', 4, 'PROC', 4, 'ENDP', 5, 'LABEL', 5
	db	'GROUP', 3, 45h, 4Eh, 44h, 8, '%TABSIZE', 5, '%CREF', 5, '%LIST', 7, '%NOCREF', 7
	db	'%NOLIST', 5, '%MACS', 6, '%CONDS', 7, '%NOMACS', 8, '%NOCONDS', 5, '%INCL', 7, '%NOINCL'
	db	8, '%CREFALL', 8, '%CREFREF', 9, '%CREFUREF', 4, '%TOC', 6, '%NOTOC', 5, '%SYMS', 7
	db	'%NOSYMS', 5, '%CTLS', 7, '%NOCTLS', 6, '%TRUNC', 8, '%NOTRUNC', 9, '%PUSHLCTL', 8
	db	'%POPLCTL', 8, '%NEWPAGE', 9, '%PAGESIZE', 6, '%TITLE', 7, '%SUBTTL', 6, '%DEPTH', 6
	db	'%LINUM', 5, '%PCNT', 4, '%BIN', 5, '%TEXT', 5, '.8086', 4, '.186', 4, '.286', 5, '.286P'
	db	5, '.286C', 4, '.386', 5, '.386P', 5, '.386C', 4, '.486', 5, '.486P', 5, '.486C', 5
	db	'.8087', 4, '.287', 4, '.387', 4, 'PAGE', 5, '.LIST', 6, '.XLIST', 5, '.CREF', 6, '.XCREF'
	db	5, '.LALL', 5, '.XALL', 5, '.SALL', 7, '.LFCOND', 7, '.SFCOND', 7, '.TFCOND', 6, '.RADIX'
	db	6, '.MODEL', 6, '.STACK', 5, '.CODE', 5, '.DATA', 6, '.DATA?', 8, '.FARDATA', 9
	db	'.FARDATA?', 8, '.STARTUP', 6, '.CONST', 6, '.ALPHA', 4, '.SEQ', 81h, 3Ch, 81h, 3Eh, 1
	db	3Fh, 5, 'MACRO', 4, 'REPT', 3, 49h, 52h, 50h, 4, 'IRPC', 1, 25h, 4, 'ENDM', 5
	db	'LOCAL', 7, 'RETURNS', 2, 40h, 40h, 2, 40h, 42h, 2, 40h, 46h, 9, '@CodeSize', 9
	db	'@DataSize', 9, '@FileName', 4, '@Cpu', 9, '@WordSize', 6, '@Model', 7, '@curseg', 5
	db	'@code', 5, '@data', 8, '@fardata', 9, '@fardata?', 4, 'CODE', 4, 'DATA', 5, 'CONST', 3
	db	42h, 53h, 53h, 5, 'STACK', 8, 'FAR_DATA', 7, 'FAR_BSS', 5, '_TEXT', 5, '_DATA', 4, '_BSS'
	db	6, 'DGROUP', 4, 'BYTE', 4, 'WORD', 5, 'DWORD', 4, 'PARA', 4, 'PAGE', 7, 'PRIVATE', 6
	db	'PUBLIC', 5, 'STACK', 6, 'COMMON', 6, 'MEMORY', 2, 41h, 54h, 5, 'USE16', 5, 'USE32', 7
	db	'VIRTUAL', 7, 'MEMPAGE', 8, 'READONLY', 8, 'EXECONLY', 8, 'EXECREAD', 9, 'READWRITE', 8
	db	'FARSTACK', 9, 'NEARSTACK', 4, 'TINY', 5, 'SMALL', 6, 'MEDIUM', 7, 'COMPACT', 5, 'LARGE'
	db	4, 'HUGE', 6, 'TCHUGE', 7, 'TPASCAL', 1, 43h, 1, 42h, 1, 45h, 1, 4Ch, 1, 53h
	db	1, 46h, 3, 42h, 52h, 4Bh, 3, 50h, 52h, 4Fh, 3, 49h, 43h, 47h, 3, 50h
	db	44h, 43h, 3, 41h, 53h, 53h, 3, 4Fh, 50h, 53h, 3, 4Fh, 50h, 50h, 3, 4Fh
	db	50h, 49h, 3, 4Ch, 43h, 4Fh, 3, 4Fh, 56h, 46h, 3, 52h, 45h, 53h, 3, 54h
	db	50h, 49h, 3, 50h, 51h, 4Bh, 3, 41h, 4Ch, 4Eh, 3, 47h, 54h, 50h, 3, 4Dh
	db	43h, 50h, 1, 43h, 5, 'BASIC', 7, 'FORTRAN', 6, 'PASCAL', 0Ah, 'NOLANGUAGE', 6, 'PROLOG', 6
	db	'NORMAL', 7, 'WINDOWS', 7, 'ODDNEAR', 6, 'ODDFAR', 7, 'SIZESTR', 6, 'CATSTR', 6, 'SUBSTR'
	db	5, 'INSTR', 81h, 3Ah, 81h, 3Dh, 2, 44h, 42h, 2, 44h, 57h, 2, 44h, 44h, 3
	db	45h, 51h, 55h, 2, 44h, 51h, 2, 44h, 50h, 2, 44h, 46h, 2, 44h, 54h, 4
	db	'PROC', 4, 'ENDP', 5, 'LABEL', 7, 'SEGMENT', 4, 'ENDS', 5, 'GROUP', 5, 'MACRO', 5, 'STRUC'
	db	6, 'RECORD', 5, 'UNION', 81h, 5Dh, 3, 44h, 55h, 50h, 1, 2Eh, 81h, 29h, 81h, 2Ch
	db	1, 24h, 3, 41h, 42h, 53h, 4, 'USES', 2, 53h, 54h, 7, 'NOTHING', 3, 50h, 54h
	db	52h, 7, 'UNKNOWN', 4, 'BYTE', 4, 'WORD', 5, 'DWORD', 5, 'QWORD', 5, 'PWORD', 5, 'FWORD', 5
	db	'TBYTE', 5, 'SHORT', 4, 'NEAR', 3, 46h, 41h, 52h, 4, 'PROC', 7, 'DATAPTR', 7, 'CODEPTR', 5
	db	'.TYPE', 5, 'SHORT', 5, 'SMALL', 5, 'LARGE', 7, 'SYMTYPE', 2, 4Fh, 52h, 3, 58h, 4Fh, 52h
	db	3, 41h, 4Eh, 44h, 3, 4Eh, 4Fh, 54h, 2, 45h, 51h, 2, 4Eh, 45h, 2, 4Ch
	db	54h, 2, 4Ch, 45h, 2, 47h, 54h, 2, 47h, 45h, 81h, 2Bh, 81h, 2Dh, 81h, 2Ah
	db	81h, 2Fh, 3, 4Dh, 4Fh, 44h, 3, 53h, 48h, 4Ch, 3, 53h, 48h, 52h, 4, 'TYPE'
	db	4, 'HIGH', 3, 4Ch, 4Fh, 57h, 6, 'OFFSET', 3, 53h, 45h, 47h, 4, 'THIS', 81h, 5Bh
	db	81h, 28h, 6, 'LENGTH', 4, 'SIZE', 4, 'MASK', 5, 'WIDTH', 2, 41h, 4Ch, 2, 43h, 4Ch
	db	2, 44h, 4Ch, 2, 42h, 4Ch, 2, 41h, 48h, 2, 43h, 48h, 2, 44h, 48h, 2
	db	42h, 48h, 3, 45h, 41h, 58h, 3, 45h, 43h, 58h, 3, 45h, 44h, 58h, 3, 45h
	db	42h, 58h, 3, 45h, 53h, 50h, 3, 45h, 42h, 50h, 3, 45h, 53h, 49h, 3, 45h
	db	44h, 49h, 3, 43h, 52h, 30h, 3, 43h, 52h, 32h, 3, 43h, 52h, 33h, 3, 44h
	db	52h, 30h, 3, 44h, 52h, 31h, 3, 44h, 52h, 32h, 3, 44h, 52h, 33h, 3, 44h
	db	52h, 36h, 3, 44h, 52h, 37h, 3, 54h, 52h, 33h, 3, 54h, 52h, 34h, 3, 54h
	db	52h, 35h, 3, 54h, 52h, 36h, 3, 54h, 52h, 37h, 2, 41h, 58h, 2, 43h, 58h
	db	2, 44h, 58h, 2, 42h, 58h, 2, 53h, 50h, 2, 42h, 50h, 2, 53h, 49h, 2
	db	44h, 49h, 2, 45h, 53h, 2, 43h, 53h, 2, 53h, 53h, 2, 44h, 53h, 2, 46h
	db	53h, 2, 47h, 53h, 4, 'BYTE', 4, 'WORD', 5, 'DWORD', 5, 'QWORD', 5, 'PWORD', 5, 'FWORD'
	db	5, 'TBYTE', 4, 'NEAR', 3, 46h, 41h, 52h, 1, 3Fh, 2, 44h, 53h, 2, 53h, 53h
	db	2, 45h, 53h, 2, 43h, 53h, 2, 46h, 53h, 2, 47h, 53h, 6, 'FIWRQQ', 6, 'FIDRQQ'
	db	6, 'FIARQQ', 6, 'FICRQQ', 6, 'FIERQQ', 6, 'FISRQQ', 6, 'FIFRQQ', 6, 'FIGRQQ', 6, 'FJARQQ'
	db	6, 'FJCRQQ', 6, 'FJSRQQ', 6, 'FJFRQQ', 6, 'FJGRQQ', 3, 41h, 44h, 44h, 3, 53h, 55h, 42h
	db	3, 43h, 4Dh, 50h, 3, 4Dh, 4Fh, 56h, 3, 4Ah, 4Dh, 50h, 4, 'CALL', 4, 'PUSH'
	db	3, 'POP'

; COMMAND_TAIL_PTR (DGROUP:36A2h): Offset of the DOS command tail in the PSP, where argument reading starts.
	db	0, 0	;@19602

; PSP_SEGMENT (DGROUP:36A4h): Segment of the program segment prefix, also the command tail's segment.
	db	0, 0	;@19604

; PROGRAM_PATH_OFFSET (DGROUP:36A6h): Offset of TASM's own path in the environment block, used to find TASM.CFG.
	db	0, 0	;@19606

; ENVIRONMENT_SEGMENT (DGROUP:36A8h): Segment of the DOS environment block, zero before DOS 3.
	db	0, 0	;@19608

; SAVED_INT18_VECTOR (DGROUP:36AAh): Original INT 18h vector saved by HOOK_INT18 and restored at exit.
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@1960A
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; SWITCH_CHAR (DGROUP:36D9h): The switch character last seen on the command line, a slash or a hyphen.
	db	0	;@19639

; ASSEMBLY_FATAL (DGROUP:36DAh): Set when the assembly of the current file ended in a fatal error.
	db	0	;@1963A

; ASSEMBLY_ACTIVE (DGROUP:36DBh): Set while a file is being assembled, so Ctrl C can finish the assembly.
	db	0	;@1963B

; DELETE_OBJECT_FILE (DGROUP:36DCh): Set when an error was reported, so the object file is deleted afterwards.
	db	0, 0	;@1963C

; OPTION_BLOCK_LIMIT (DGROUP:36DEh): Size in bytes of the memory block holding the option sets.
	db	0, 0	;@1963E

; FIRST_OPTION_SET (DGROUP:36E0h): Far pointer to the first option set of the command line.
	db	0, 0, 0, 0	;@19640

; CURRENT_OPTION_SET (DGROUP:36E4h): Far pointer to the option set the options now being parsed go into.
	db	0, 0, 0, 0	;@19644

; OPTION_BLOCK_END (DGROUP:36E8h): Offset of the first free byte in the option sets block.
	db	0, 0	;@19648

; FREE_MEMORY_SEGMENT (DGROUP:36EAh): First free paragraph above DGROUP and the stack, given to the heap.
	db	0, 0	;@1964A

; FREE_MEMORY_PARAS (DGROUP:36ECh): Number of free paragraphs from the free memory segment to the top of memory.
	db	0, 0	;@1964C

; STARTUP_CODE_SEGMENT (DGROUP:36EEh): Segment of the startup code area given back to the heap once assembly starts.
	db	0, 0	;@1964E

; STARTUP_CODE_PARAS (DGROUP:36F0h): Size in paragraphs of the startup code area given back to the heap.
	db	0, 0	;@19650

; ARG_POINTER (DGROUP:36F2h): Far pointer to the next character of the arguments, in the command tail or a response file buffer.
	db	0, 0, 0, 0	;@19652

; RESPONSE_HANDLE (DGROUP:36F6h): DOS handle of the response file being read, zero for the command line.
	db	0, 0	;@19656

; RESPONSE_STACK_TOP (DGROUP:36F8h): Top of the stack of suspended argument sources for nested response files.
	db	0, 0	;@19658

; RESPONSE_BUFFER_END (DGROUP:36FAh): End of the data read into the response file buffer.
	db	0, 0	;@1965A

; PEEKED_ARG_CHAR (DGROUP:36FCh): Argument character read ahead by PEEK_ARG_CHAR, zero when none.
	db	0	;@1965C

; ARG_DELIMITER (DGROUP:36FDh): The character that ended the last file name argument, such as a comma or semicolon.
	db	0	;@1965D

; ARG_TEXT_DEST (DGROUP:36FEh): Where COPY_ARG_TEXT puts the text of the current argument.
	db	0, 0	;@1965E

; FILE_ERROR_COUNT (DGROUP:3700h): Errors reported for the file being assembled, shown as Error messages.
	db	0, 0	;@19660

; FILE_WARNING_COUNT (DGROUP:3702h): Warnings reported for the file being assembled, shown as Warning messages.
	db	0, 0	;@19662

; MAX_PASSES (DGROUP:3704h): Number of passes allowed by the /m option, used to show the passes made.
	db	0, 0	;@19664

; ARG_DEFAULT_NAME (DGROUP:3706h): Default file name used when a listing or cross reference field is left empty after a comma.
	db	0, 0	;@19666

; OPTION_SWITCH_TEXT (DGROUP:3708h): Text of the option being handled, switch character first, for error messages.
	db	0, 0, 0, 0, 0	;@19668

; SOURCE_FILE_NAME (DGROUP:370Dh): Name of the source file, also used for response file names.
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@1966D
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; OBJECT_FILE_NAME (DGROUP:375Dh): Name of the object file, with .OBJ by default.
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@196BD
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; LIST_FILE_NAME (DGROUP:37ADh): Name of the listing file, also used as a scratch text buffer.
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@1970D
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; XREF_FILE_NAME (DGROUP:37FDh): Name of the cross reference file, with .XRF by default.
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@1975D
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
DATA	ends

BSS	segment byte public 'BSS'
	db	1FF7h dup (?)	;@19819
BSS	ends

STK	segment para stack 'STACK'
; STACK_AREA: the program's stack.
STACK_AREA	db	40Ah dup (?)	;@1B810
STK	ends
	end
