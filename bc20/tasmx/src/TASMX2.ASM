; TASMX2.ASM: the assembler proper, second part: the parser of expressions, data and structures, one
; routine for each instruction (INS_) and directive (DIR_), and the assembly of a whole file
; (ASSEMBLE). It goes on in SEG1 where TASMX1.ASM ends; TASMX2B.ASM has the other segments. They are
; three files because DOS TASM has not enough memory for one.
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286p
	locals
	include	DGROUP.INC
	include	CONST.INC
	include	ERRNUM.INC
; what this module gives the others
	public	EMULATOR_FIXUP, SIZE_FROM_TYPE, OPERAND_FRAME, ERROR_CLEAR_REGISTERS, ERROR_REPORT_CLEAR
	public	CHECK_UNSIGNED_16, CHECK_SIGNED_16, CHECK_RANGE_32, VALUE_ERROR, CHECK_VALUE_SIGN
	public	RESOLVE_OPERAND, PARSE_OPERAND, RECORD_INIT_VALUE, ASSEMBLE_INIT, ASSEMBLE_DONE, ASSEMBLE
	public	ADD_INCLUDE_PATH_DX, ASSEMBLE_LINE, FREE_ALL_POOLS, SELECT_DISPATCHER, EMIT_PENDING_PROLOG
	public	ALIGN_CHECK_BYTE, ALIGN_CHECK_DWORD, ALIGN_CHECK_NONE, ALIGN_CHECK_WORD
	public	CONTINUE_MEMBER_WALK, DATA_DEBUG_FAR32_PTR, DATA_DEBUG_FAR_PTR, DATA_DEBUG_NEAR32_PTR
	public	DATA_DEBUG_NEAR_PTR, DATA_DEBUG_TYPE, DIR_ALIGN, DIR_ARG, DIR_ASSUME, DIR_CODESEG, DIR_COMM
	public	DIR_COMMENT, DIR_CONST, DIR_DATASEG, DIR_DB, DIR_DD, DIR_DISPLAY, DIR_DOSSEG, DIR_DOT_ALPHA
	public	DIR_DOT_SEQ, DIR_DOT_TFCOND, DIR_DOT_XALL, DIR_DP, DIR_DQ, DIR_DT, DIR_DW, DIR_ELSE
	public	DIR_ELSEIF, DIR_ELSEIF1, DIR_ELSEIF2, DIR_ELSEIFB, DIR_ELSEIFDEF, DIR_ELSEIFDIF
	public	DIR_ELSEIFDIFI, DIR_ELSEIFE, DIR_ELSEIFIDN, DIR_ELSEIFIDNI, DIR_ELSEIFNB, DIR_ELSEIFNDEF
	public	DIR_EMUL, DIR_END, DIR_ENDIF, DIR_ENDM, DIR_ENDP, DIR_ENDS, DIR_ERR, DIR_ERRIF, DIR_ERRIF1
	public	DIR_ERRIF2, DIR_ERRIFB, DIR_ERRIFDEF, DIR_ERRIFDIF, DIR_ERRIFDIFI, DIR_ERRIFE, DIR_ERRIFIDN
	public	DIR_ERRIFIDNI, DIR_ERRIFNB, DIR_ERRIFNDEF, DIR_EVEN, DIR_EVENDATA, DIR_EXITM, DIR_EXTRN
	public	DIR_FARDATA, DIR_GLOBAL, DIR_GROUP, DIR_IDEAL, DIR_IF, DIR_IF1, DIR_IF2, DIR_IFB, DIR_IFDEF
	public	DIR_IFDIF, DIR_IFDIFI, DIR_IFE, DIR_IFIDN, DIR_IFIDNI, DIR_IFNB, DIR_IFNDEF, DIR_INCLUDE
	public	DIR_INCLUDELIB, DIR_IRP, DIR_IRPC, DIR_JUMPS, DIR_LABEL, DIR_LOCAL, DIR_LOCALS, DIR_MACRO
	public	DIR_MASM, DIR_MASM51, DIR_MODEL, DIR_MULTERRS, DIR_NAME, DIR_NOEMUL, DIR_NOJUMPS
	public	DIR_NOLOCALS, DIR_NOMASM51, DIR_NOMULTERRS, DIR_NOSMART, DIR_NOWARN, DIR_ORG, DIR_P186
	public	DIR_P286, DIR_P286N, DIR_P287, DIR_P386, DIR_P386N, DIR_P387, DIR_P486, DIR_P486N, DIR_P8086
	public	DIR_P8087, DIR_PAGE, DIR_PCT, DIR_PCT_BIN, DIR_PCT_CONDS, DIR_PCT_CREF, DIR_PCT_CREFALL
	public	DIR_PCT_CREFREF, DIR_PCT_CREFUREF, DIR_PCT_CTLS, DIR_PCT_DEPTH, DIR_PCT_INCL, DIR_PCT_LINUM
	public	DIR_PCT_LIST, DIR_PCT_MACS, DIR_PCT_NEWPAGE, DIR_PCT_NOCONDS, DIR_PCT_NOCREF, DIR_PCT_NOCTLS
	public	DIR_PCT_NOINCL, DIR_PCT_NOLIST, DIR_PCT_NOMACS, DIR_PCT_NOSYMS, DIR_PCT_NOTOC
	public	DIR_PCT_NOTRUNC, DIR_PCT_OUT, DIR_PCT_PAGESIZE, DIR_PCT_PCNT, DIR_PCT_POPLCTL
	public	DIR_PCT_PUSHLCTL, DIR_PCT_SUBTTL, DIR_PCT_SYMS, DIR_PCT_TABSIZE, DIR_PCT_TEXT, DIR_PCT_TITLE
	public	DIR_PCT_TOC, DIR_PCT_TRUNC, DIR_PNO87, DIR_PROC, DIR_PUBLIC, DIR_PUBLICDLL, DIR_PURGE
	public	DIR_QDEBUG, DIR_QUIRKS, DIR_RADIX, DIR_RECORD, DIR_REPT, DIR_SEGMENT, DIR_SMART, DIR_STACK
	public	DIR_STARTUPCODE, DIR_STRUC, DIR_SUBTTL, DIR_TITLE, DIR_UDATASEG, DIR_UFARDATA, DIR_UNION
	public	DIR_USES, DIR_WARN, EMIT_STRUC_MEMBER, EMIT_UNION_MEMBER, ENDS_STATEMENT
	public	ERROR_STRUCT_OVERRIDE, INIT_ADDRESS, INIT_ADDRESS_VALUE, EMIT_DUP_DEFAULTS, INIT_DATA_VALUE
	public	INIT_RESERVED, INIT_DUP_BLOCK, INIT_DUP_VALUE, INIT_UNION_DEFAULT, INS_AAA, INS_AAD, INS_AAM
	public	INS_AAS, INS_ADC, INS_ADD, INS_AND, INS_ARPL, INS_BOUND, INS_BSF, INS_BSR, INS_BSWAP, INS_BT
	public	INS_BTC, INS_BTR, INS_BTS, INS_CALL, INS_CBW, INS_CDQ, INS_CLC, INS_CLD, INS_CLI, INS_CLTS
	public	INS_CMC, INS_CMP, INS_CMPS, INS_CMPSB, INS_CMPSD, INS_CMPSW, INS_CMPXCHG, INS_CWD, INS_CWDE
	public	INS_DAA, INS_DAS, INS_DEC, INS_DIV, INS_ENTER, INS_ENTERD, INS_ENTERW, INS_ESC, INS_F2XM1
	public	INS_FABS, INS_FADD, INS_FADDP, INS_FBLD, INS_FBSTP, INS_FCHS, INS_FCLEX, INS_FCOM, INS_FCOMP
	public	INS_FCOMPP, INS_FCOS, INS_FDECSTP, INS_FDISI, INS_FDIV, INS_FDIVP, INS_FDIVR, INS_FDIVRP
	public	INS_FENI, INS_FFREE, INS_FIADD, INS_FICOM, INS_FICOMP, INS_FIDIV, INS_FIDIVR, INS_FILD
	public	INS_FIMUL, INS_FINCSTP, INS_FINIT, INS_FIST, INS_FISTP, INS_FISUB, INS_FISUBR, INS_FLD
	public	INS_FLD1, INS_FLDCW, INS_FLDENV, INS_FLDL2E, INS_FLDL2T, INS_FLDLG2, INS_FLDLN2, INS_FLDPI
	public	INS_FLDZ, INS_FMUL, INS_FMULP, INS_FNCLEX, INS_FNDISI, INS_FNENI, INS_FNINIT, INS_FNOP
	public	INS_FNSAVE, INS_FNSTCW, INS_FNSTENV, INS_FNSTSW, INS_FPATAN, INS_FPREM, INS_FPREM1
	public	INS_FPTAN, INS_FRNDINT, INS_FRSTOR, INS_FSAVE, INS_FSCALE, INS_FSETPM, INS_FSIN, INS_FSINCOS
	public	INS_FSQRT, INS_FST, INS_FSTCW, INS_FSTENV, INS_FSTP, INS_FSTSW, INS_FSUB, INS_FSUBP
	public	INS_FSUBR, INS_FSUBRP, INS_FTST, INS_FUCOM, INS_FUCOMP, INS_FUCOMPP, INS_FWAIT, INS_FXAM
	public	INS_FXCH, INS_FXTRACT, INS_FYL2X, INS_FYL2XP1, INS_HLT, INS_IDIV, INS_IMUL, INS_IN, INS_INC
	public	INS_INS, INS_INSB, INS_INSD, INS_INSW, INS_INT, INS_INTO, INS_INVD, INS_INVLPG, INS_IRET
	public	INS_IRETD, INS_JA, INS_JAE, INS_JB, INS_JBE, INS_JCXZ, INS_JE, INS_JECXZ, INS_JG, INS_JGE
	public	INS_JL, INS_JLE, INS_JMP, INS_JNE, INS_JNO, INS_JNP, INS_JNS, INS_JO, INS_JP, INS_JS
	public	INS_LAHF, INS_LAR, INS_LDS, INS_LEA, INS_LEAVE, INS_LEAVED, INS_LEAVEW, INS_LES, INS_LFS
	public	INS_LGDT, INS_LGS, INS_LIDT, INS_LLDT, INS_LMSW, INS_LOCK, INS_LODS, INS_LODSB, INS_LODSD
	public	INS_LODSW, INS_LOOP, INS_LOOPD, INS_LOOPDE, INS_LOOPDNE, INS_LOOPE, INS_LOOPNE, INS_LOOPW
	public	INS_LOOPWE, INS_LOOPWNE, INS_LSL, INS_LSS, INS_LTR, INS_MOV, INS_MOVS, INS_MOVSB, INS_MOVSD
	public	INS_MOVSW, INS_MOVSX, INS_MOVZX, INS_MUL, INS_NEG, INS_NOP, INS_NOT, INS_OR, INS_OUT
	public	INS_OUTS, INS_OUTSB, INS_OUTSD, INS_OUTSW, INS_POP, INS_POPA, INS_POPAD, INS_POPF, INS_POPFD
	public	INS_PUSH, INS_PUSHA, INS_PUSHAD, INS_PUSHF, INS_PUSHFD, INS_RCL, INS_RCR, INS_REP, INS_REPNE
	public	INS_RET, INS_RETCODE, INS_RETF, INS_RETN, INS_ROL, INS_ROR, INS_SAHF, INS_SAL, INS_SAR
	public	INS_SBB, INS_SCAS, INS_SCASB, INS_SCASD, INS_SCASW, INS_SEGCS, INS_SEGDS, INS_SEGES
	public	INS_SEGFS, INS_SEGGS, INS_SEGSS, INS_SETA, INS_SETAE, INS_SETB, INS_SETBE, INS_SETE
	public	INS_SETG, INS_SETGE, INS_SETL, INS_SETLE, INS_SETNE, INS_SETNO, INS_SETNP, INS_SETNS
	public	INS_SETO, INS_SETP, INS_SETS, INS_SGDT, INS_SHLD, INS_SHR, INS_SHRD, INS_SIDT, INS_SLDT
	public	INS_SMSW, INS_STC, INS_STD, INS_STI, INS_STOS, INS_STOSB, INS_STOSD, INS_STOSW, INS_STR
	public	INS_SUB, INS_TEST, INS_VERR, INS_VERW, INS_WAIT, INS_WBINVD, INS_XADD, INS_XCHG, INS_XLAT
	public	INS_XLATB, INS_XOR, MEMBER_HAS_DATA, MEMBER_HAS_NO_DATA, MEMBER_SIZE_DATA, MEMBER_SIZE_SKIP
	public	MEMBER_SIZE_DUP, MODEL_COMPACT, MODEL_FARSTACK, MODEL_HUGE, MODEL_LARGE, MODEL_MEDIUM
	public	MODEL_NEARSTACK, MODEL_SMALL, MODEL_TCHUGE, MODEL_TINY, MODEL_TPASCAL, NAMED_CATSTR
	public	NAMED_COLON, NAMED_DB, NAMED_DD, NAMED_DEBUG_FAR32_PTR, NAMED_DEBUG_FAR_PTR
	public	NAMED_DEBUG_NEAR32_PTR, NAMED_DEBUG_NEAR_PTR, NAMED_DEBUG_TYPE, NAMED_DP, NAMED_DQ, NAMED_DT
	public	NAMED_DW, NAMED_ENDP, NAMED_EQU, NAMED_EQUALS, NAMED_GROUP, NAMED_INSTR, NAMED_LABEL
	public	NAMED_MACRO, NAMED_PROC, NAMED_RECORD, NAMED_SEGMENT, NAMED_SIZESTR, NAMED_STRUC
	public	NAMED_SUBSTR, NAMED_UNION, OP_BRACKET, OP_DIV, OP_EQ, OP_GE, OP_GT, OP_LE, OP_LENGTH, OP_LT
	public	OP_MASK, OP_MOD, OP_MUL, OP_NE, OP_PAREN, OP_SHL, OP_SHR, OP_SIZE, OP_WIDTH, QDEBUG_C
	public	QDEBUG_F, QDEBUG_L, QDEBUG_S, SEGATTR_AT, SEGATTR_BYTE, SEGATTR_COMMON, SEGATTR_DWORD
	public	SEGATTR_EXECONLY, SEGATTR_EXECREAD, SEGATTR_MEMORY, SEGATTR_MEMPAGE, SEGATTR_PAGE
	public	SEGATTR_PARA, SEGATTR_PRIVATE, SEGATTR_PUBLIC, SEGATTR_READONLY, SEGATTR_READWRITE
	public	SEGATTR_STACK, SEGATTR_USE16, SEGATTR_USE32, SEGATTR_VIRTUAL, SEGATTR_WORD, SKIP_INIT_STRUC
	public	SKIP_INIT_UNION, SKIP_INIT_VALUE, STACKOPT_FARSTACK, STACKOPT_NEARSTACK, STOP_MEMBER_WALK
	public	STRUC_HAS_DATA, TERM_BRACKET, TERM_LENGTH, TERM_MASK, TERM_OFFSET, TERM_PAREN, TERM_SEG
	public	TERM_SIZE, TERM_THIS, TERM_WIDTH, UNARY_HIGH, UNARY_LOW, UNARY_OFFSET, UNARY_SEG, UNARY_THIS
	public	UNARY_TYPE, NOTE_FIXUP, SEGREG_REACHES_OPERAND, RECLAIM_MEMORY, RETURN_CARRY_FAR
; routines of the other modules
	extrn	WRITE_OUT_LINE_NEAR:near, TYPE_SIZE:near, SYMBOL_LENGTH:near, MARK_PUBLIC:near
	extrn	MARK_REFERENCED:near, FOR_EACH_PUBLIC:near, FOR_EACH_REFERENCED:near, RESET_DATA_CHAINS:near
	extrn	END_PASS_DATA_CHAINS:near, FIND_SYMBOL_OR_NUMBER:near, ADD_DIGIT_NAME:near
	extrn	FIND_OR_ADD_SYMBOL:near, LOAD_KEYWORDS:near, FIND_KEYWORDS:near, SYMBOL_NAME:near
	extrn	SYMBOL_KIND:near, DEBUG_TYPE:near, DEBUG_NEAR_PTR_TYPE:near, DEBUG_FAR_PTR_TYPE:near
	extrn	DEBUG_NEAR32_PTR_TYPE:near, DEBUG_FAR32_PTR_TYPE:near, NOTE_UNDEFINED_REF:near
	extrn	NOT_A_NAME:near, LINE_END_OR_DIGIT_NAME:near, NAME_SYMBOL:near, GLOBAL_WAS_USED:near
	extrn	SEGMENT_USED:near, SEGMENT_BYTE_ALIGNED:near, SEGMENT_WORD_ALIGNED:near
	extrn	SEGMENT_DWORD_ALIGNED:near, SEGMENT_PARA_ALIGNED:near, SEGMENT_USE32_FLAG:near
	extrn	IS_SEGMENT:near, IS_ADDRESS_SYMBOL:near, IS_DEFINED_BODY:near, IS_SCOPED_SYMBOL:near
	extrn	SYMBOL_REDEFINABLE:near, IS_REGISTER_SYMBOL:near, IS_RECORD:near, IS_TEXT_OR_ALIAS:near
	extrn	IS_TEXT_MACRO:near, IS_RECORD_OR_STRUC:near, IS_MACRO_WITH_BODY:near, MAKE_GLOBAL:near
	extrn	CHECK_MACRO_NAME:near, NEW_REPEAT_BLOCK:near, FREE_PARAGRAPH:near, DEFINE_MACRO_SYMBOL:near
	extrn	DEFINE_MACRO_WITH_BODY:near, ADD_MACRO_ARG:near, ADD_MACRO_LOCAL:near, MACRO_STORE_LINE:near
	extrn	CHECK_STRUC_MEMBER_NAME:near, DEFINE_STRUC_MEMBER:near, CHECK_FIELD_NAME:near
	extrn	DEFINE_FIELD_SYMBOL:near, CHECK_RECORD_NAME:near, DEFINE_WHOLE_RECORD:near
	extrn	SET_RECORD_WIDTH:near, RECORD_DEFAULT_VALUE:near, RECORD_TYPE_INFO:near
	extrn	CHECK_STRUC_NAME:near, STRUC_TYPE_ITEM:near, STRUC_DATA_ITEM:near, ADD_RECORD_FIELD:near
	extrn	ADD_STRUC_MEMBER:near, CHECK_FIELD_NAME_KIND:near, NEW_RECORD_FIELD:near
	extrn	CHECK_LABEL_NAME:near, DEFINE_COMM_SYMBOL:near, DEFINE_EXTRN_LABEL:near, DEFINE_HERE:near
	extrn	SET_SYMBOL_SIZE_LENGTH:near, LABEL_LOCATION:near, CHECK_GROUP_NAME:near
	extrn	DEFINE_GROUP_SYMBOL:near, CHECK_SEGMENT_NAME:near, DEFINE_SEGMENT:near, ADD_TO_GROUP:near
	extrn	SEGMENT_FRAME_SYMBOL:near, OUTERMOST_SEGMENT:near, SEGMENT_FIELDS:near
	extrn	CHECK_EXTERN_NAME:near, DEFINE_EXTERN_SYMBOL:near, CHECK_ALIAS_NAME:near, DEFINE_EQU:near
	extrn	CHECK_TEXT_NAME:near, STORE_TEXT_MACRO:near, DEFINE_TEXT_SYMBOL:near, TOKENS_RESET:near
	extrn	MAKE_NUMBERED_NAME:near, REST_OF_LINE:near, COMMENT_DELIMITER:near, TEXT_ARGUMENT:near
	extrn	FILE_NAME_TEXT:near, TOKEN_POSITION:near, NEXT_TOKEN_RAW_BACKSLASH:near, NEXT_TOKEN_RAW:near
	extrn	NEXT_TOKEN_REAL:near, DECORATE_PUBLIC_NAME:near, RESTART_LINE:near, START_MACRO_BODY:near
	extrn	EXPAND_PCT_LINE:near, EXPAND_REPT:near, PARSE_IRP:near, PARSE_IRPC:near, EXPAND_IRP:near
	extrn	EXPAND_IRPC:near, SET_SOURCE_LINE:near, READ_SOURCE_LINE:near, SKIP_REST_OF_LINE:near
	extrn	NEXT_TOKEN:near, ERROR_REPORT:near, STRUCTURE_SIZE:near, FOR_EACH_MEMBER:near
	extrn	PASS_STATE_INIT:near, FREE_PENDING_LISTS:near, CHECK_OPEN_BLOCKS:near, NOTE_DATA_DEBUG:near
	extrn	NOTE_MLABEL_DEFINED:near, NOTE_LABEL_DEFINED:near, NOTE_FRAME_ITEM_DEFINED:near
	extrn	XREF_DEF_IF_LISTING:near, XREF_NOTE_USE:near, NOTE_ARRAY_TYPE:near, LIST_EQUATE_TEXT:near
	extrn	CLEAR_EMITTED:near, INIT_COPY_VALUE:near, NOTE_ADDRESS_FIXUP:near, NOTE_EMULATOR_FIXUP:near
	extrn	NOTE_FIXUP_KIND:near, NEW_DATA_HERE:near, PUSH_STRUCTURE:near, FINISH_STRUCTURE:near
	extrn	END_DATA_STRUCTURE:near, NOTE_DOSSEG:near, NOTE_INCLUDELIB:near, QDEBUG_DATA_FIXUP:near
	extrn	QDEBUG_DATA_ENTRY:near, NOTE_QDEBUG_SYMBOL:near, NOTE_QDEBUG_LINE:near, NOTE_DUP_START:near
	extrn	NOTE_DUP_END:near, OPEN_PROCEDURE:near, SET_LOCAL_SCOPE_PROC:near, CLOSE_PROCEDURE:near
	extrn	END_LOCAL_SCOPE:near, NOTE_MODULE:near, SET_LOCATION:near, SWITCH_SEGMENT:near
	extrn	CLOSE_SEGMENT:near, RESERVE_BYTES:near, PASS_LIST_INIT:near, RECLAIM_PASS_BLOCK:near
	extrn	PASS_NOTE_LINE:near, PASS_REPLAY_LIST:near, PASS_RUN:near, PASS_REPLAY_LINES:near
	extrn	HOOK_DIVIDE:near, UNHOOK_DIVIDE:near, NUMBER_VALUE_BUFFER:near, NUMBER_VALUE:near
	extrn	APPEND_STRING:near, MUL_CHECKED:near, MUL_32_RESULT:near, PUT_HEX_WORD:near
	extrn	COPY_SYMBOL_NAME:near, COPY_STRING_NO_END:near, OPERANDS_INIT:near, REGISTERS_INIT:near
	extrn	FREE_KEPT_OPERANDS:near, RESET_OPERANDS:near, DEFAULT_SEG_ES:near, DEFAULT_SEG_DS:near
	extrn	NEW_OPERAND:near, NEW_MEMORY_OPERAND:near, NEW_OPERAND_AX_DX:near, REGISTER_INDEX:near
	extrn	RESOLVE_REGISTER_OPERAND:near, CHECK_UNDEFINED_OPERAND:near, EVAL_TYPE:near
	extrn	OPERAND_MARK_BRACKETED:near, OPERAND_RESOLVE:near, RESOLVE_TYPE_ONLY:near
	extrn	CONVERT_TO_MEMORY:near, OPERAND_SMALL:near, OPERAND_LARGE:near, OPERAND_MAKE_TYPE:near
	extrn	OPERAND_MEMBER_ACCESS:near, OPERAND_PTR_MASM:near, OPERAND_PTR_MEMORY:near
	extrn	OPERAND_TYPE_HIGH:near, OPERAND_TYPE_LOW:near, TYPE_PROC:near, OPERAND_STRUC_TYPE:near
	extrn	OPERAND_SIZED_TYPE:near, OPERAND_UNDEFINED_TYPE:near, OPERAND_DOT_MEMBER:near
	extrn	TRIAL_FAIL_OR_COLON:near, EVAL_SYMTYPE:near, EVAL_DOT_TYPE:near, EXPR_OR:near, EXPR_XOR:near
	extrn	EXPR_AND:near, EXPR_NOT:near, EXPR_EQ:near, EXPR_NE:near, EXPR_LT:near, EXPR_LE:near
	extrn	EXPR_GT:near, EXPR_GE:near, EXPR_ADD:near, EXPR_SUB:near, EXPR_MUL:near, EXPR_DIV:near
	extrn	EXPR_MOD:near, EXPR_SHR:near, EXPR_SHL:near, NEGATE_OPERAND:near, HIGH_OPERAND:near
	extrn	HIGH_BODY:near, LOW_OPERAND:near, LOW_BODY:near, EVAL_OFFSET:near, OFFSET_OPERAND:near
	extrn	SEG_OPERAND:near, EVAL_SEG:near, EVAL_SIZE:near, EVAL_LENGTH:near, EVAL_MASK:near
	extrn	EVAL_WIDTH:near, THIS_TYPE:near, TERM_DOLLAR:near, TERM_LOCATION:near, TERM_SYMBOL:near
	extrn	PUSH_ARGUMENT_SIZE:near, ASSUME_NOTHING_FS_GS:near, ASSUME_NOTHING_ALL:near
	extrn	EMIT_PROLOG:near, EMIT_EPILOG:near, EMIT_STARTUP:near, EMIT_STARTUP_END:near
	extrn	MAKE_PUBLICDLL:near, MAKE_PUBLIC:near, FRAME_ITEM_OPERAND:near, NUMBER_EQUALS_VALUE:near
	extrn	EQUALS_VALUE:near, NUMERIC_EQU_VALUE:near, ASSUME_ITEM_VALUE:near, END_START_ADDRESS:near
	extrn	NO_START_ADDRESS:near, ORG_ADDRESS:near, OPERAND_VALUE:near, OPERAND_COUNT:near
	extrn	TYPE_OPERAND:near, DATA_ITEM_DB:near, EMIT_OPCODE:near, EMIT_FWAIT:near
	extrn	FPU_TBYTE_OPERAND:near, FPU_MEMORY_OPERAND:near, FPU_MEMORY_NOWAIT:near, ENC_FNSTSW:near
	extrn	ENC_FSTSW:near, FPU_WORD_OPERAND:near, FPU_WORD_NOWAIT:near, FPU_REAL_OPERAND:near
	extrn	FPU_LOAD_STORE_REAL:near, FPU_INTEGER_LOAD_STORE:near, EMIT_CH_CL:near
	extrn	EMIT_OPCODES_CL_CH:near, EMIT_OPCODE_CL:near, ENC_386_NO_OPERANDS_BODY:near
	extrn	ENC_ARITHMETIC_BODY:near, ENC_ASCII_ADJUST_BODY:near, ENC_BIT_SCAN_BODY:near
	extrn	ENC_BIT_TEST_BODY:near, ENC_BOUND:near, ENC_BSWAP:near, ENC_CALL:near
	extrn	ENC_DESCRIPTOR_TABLE_BODY:near, ENC_DOUBLE_SHIFT_EMIT:near, ENC_ENTER:near, ENC_ENTERD:near
	extrn	ENC_ENTERW:near, ENC_ESC:near, ENC_EXCHANGE_ADD_BODY:near, ENC_FPU_POP_BODY:near
	extrn	ENC_INC_DEC_BODY:near, ENC_INS:near, ENC_INT:near, ENC_INVLPG:near, ENC_IN_OUT:near
	extrn	ENC_JCC_BODY:near, ENC_JMP:near, ENC_LEA:near, ENC_LOAD_ACCESS_BODY:near
	extrn	ENC_LOAD_FAR_386_BODY:near, ENC_LOAD_FAR_BODY:near, ENC_LOOP_16_BODY:near
	extrn	ENC_LOOP_32_BODY:near, ENC_LOOP_BODY:near, ENC_MOV:near, ENC_MOVE_EXTEND_BODY:near
	extrn	ENC_MOVS:near, ENC_NO_OPERANDS_W_BODY:near, ENC_ONE_OPERAND_BODY:near, ENC_POP:near
	extrn	ENC_PREFIX_BODY:near, ENC_PUSH:near, ENC_SEGMENT_PREFIX_BODY:near, ENC_SETCC_BODY:near
	extrn	ENC_STRING_LOAD_BODY:near, ENC_SYSTEM_SEGMENT_EMIT:near, ENC_TEST:near, ENC_XCHG:near
	extrn	ENC_XLAT_OPERAND:near, FPU_INTEGER_OPERAND:near, FPU_NO_OPERANDS_BODY:near
	extrn	FPU_ONE_OPERAND:near, FPU_TWO_OPERANDS:near, INS_ARPL_BODY:near, INS_IMUL_2_OPERANDS:near
	extrn	INS_IMUL_3_OPERANDS:near, RET_OPERAND:near, ENC_SHIFT_ROTATE_BODY:near
	extrn	NEXT_TOKEN_DOTTED:near, ADDRESS_HANDLE:near, ADD_INCLUDE_PATH:near, ALLOC_HASH_TABLE:near
	extrn	BEGIN_SOURCE_FILE:near, CLOSE_ALL_SOURCES:near, DOS_DELETE:near, DROP_PASS_ERRORS:near
	extrn	END_MACRO_SOURCE:near, ERRORS_INIT:near, ERRORS_REWIND:near, FAR_LIST_SOURCE_LINE:near
	extrn	FAR_OBJ_FILE_DONE:near, FAR_SOURCE_DEPTH:near, FAR_XREF_NOTE_NOCREF:near, FIND_INCLUDE:near
	extrn	FLUSH_ALL_SEGMENTS:near, FLUSH_ALL_FIXUPS:near, FREE_HASH_TABLE:near, GET_DATE:near
	extrn	GET_TIME:near, HANDLE_ADDRESS:near, HEAP_FREE_SPACE:near, INCLUDE_PATHS_INIT:near
	extrn	LIST_CLOSE:near, LIST_DEPTH:near, LIST_INIT:near, LIST_LOCATION_RETF:near
	extrn	LIST_NEXT_SECTION:near, LIST_PAGE_BREAK:near, LIST_TABLES:near, LIST_TEXT:near
	extrn	NEW_OBJ_EXTERN:near, OBJ_FREE_ALL:near, OBJ_FREE_POOL:near, OBJ_INIT:near
	extrn	OBJ_NEXT_PASS:near, PUSH_SOURCE:near, QUEUE_TEXT_LINE:near, RECLAIM_SOURCE_BLOCK:near
	extrn	RECLAIM_SOURCE_POOL:near, RECLAIM_SYMBOL_POOLS:near, REPORT_ERRORS_HERE:near
	extrn	SET_BIN_WIDTH:near, SET_DEPTH_WIDTH:near, SET_LINUM_WIDTH:near, SET_PAGE_LENGTH:near
	extrn	SET_PAGE_WIDTH:near, SET_PCNT_WIDTH:near, SET_SUBTITLE:near, SET_TAB_SIZE:near
	extrn	SET_TEXT_WIDTH:near, SMALL_ADDRESS_HANDLE:near, SMALL_HANDLE_ADDRESS:near
	extrn	SOURCE_CONTEXT_NAME:near, SOURCE_FILE_LINE:near, SOURCE_INIT:near, START_QUEUED_TEXT:near
	extrn	SYMBOLS_INIT:near, UNLIST_LINE:near, WRITE_OBJECT_MODULE:near, WRITE_XREF_FILE:near
	extrn	XREF_POOL_FORGET:near, XREF_POOL_FREE:near
; the variables and tables of TASMX3.ASM this module uses
	extrn	ADD_SP_TEXT:abs, ADD_SP_VALUE:abs, ALIGN_CHECK_HANDLERS:abs, ANON_LABEL_COUNTER:abs
	extrn	ANOTHER_PASS_NEEDED:abs, ARG_FRAME_START:abs, BANNER_STRING_PTR:abs, BLANK_TEXT:abs
	extrn	CALLPROC_NAME:abs, CALL_TEXT:abs, CODESIZE_TEXT:abs, COMM_DISTANCE:abs, COND_DEPTH:abs
	extrn	COND_FALSE_LEVEL:abs, COND_TRUE_LEVEL:abs, CPU_EQU_VALUE_TEXT:abs, CURRENT_PROC:abs
	extrn	CURRENT_SEGMENT:abs, CURRENT_STRUCTURE:abs, DATASIZE_TEXT:abs, DATA_DEBUG_TYPE_INDEX:abs
	extrn	DATA_FIRST_TOKEN_HANDLER:abs, DATA_ITEM_COUNT:abs, DATA_ITEM_HANDLERS:abs
	extrn	DATA_NAME_SYMBOL:abs, DATA_PTR_TARGET:abs, DATA_PTR_TARGET_CODE:abs
	extrn	DATA_RESERVE_HANDLERS:abs, DATA_TYPE_CODE:abs, DATA_TYPE_SYMBOL:abs, DATA_UNINIT_HANDLER:abs
	extrn	DATA_VALUE_HANDLER:abs, DATA_VALUE_HANDLERS:abs, DATA_VALUE_KIND:abs, DATE_EQU_FIELD2:abs
	extrn	DATE_EQU_FIELD3:abs, DATE_EQU_SEPARATOR1:abs, DATE_EQU_SEPARATOR2:abs, DATE_EQU_TEXT:abs
	extrn	DATE_TEXT:abs, DUP_REPEAT_COUNT:abs, ENCODER_CODE:abs, END_SEEN:abs, EQU_START_POS:abs
	extrn	ERRORS_HELD_OFF:abs, EXPR_STACK_LIMIT:abs, FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs
	extrn	FILENAME_EQU_NAME:abs, FILENAME_EQU_TEXT:abs, FIRST_KEYWORD_SYMBOL:abs
	extrn	FRAME_ITEM_HANDLERS:abs, FRAME_OFFSET:abs, GENERATED_LINE:abs, HASH_TABLE_SIZE:abs
	extrn	IDEAL_FIRST_KEYWORD:abs, INIT_MEMBER_COUNT:abs, INIT_MEMBER_SIZE:abs, INIT_MEMORY_FLAGS:abs
	extrn	INIT_STRUC_TYPE:abs, INIT_TOKEN_POS:abs, INIT_VALUE_HANDLERS:abs, INIT_VALUE_LEFT:abs
	extrn	ITEM_BRACKET_COUNT:abs, ITEM_COUNT:abs, ITEM_COUNT_GIVEN:abs, ITEM_NAME_SYMBOL:abs
	extrn	ITEM_NAME_TOKEN:abs, ITEM_PTR_KIND:abs, ITEM_PTR_TARGET_STRUC:abs, ITEM_PTR_TARGET_TYPE:abs
	extrn	ITEM_TYPE_CODE:abs, ITEM_TYPE_STRUC:abs, ITEM_TYPE_SYMBOL:abs, KW_ABS:abs, KW_AND:abs
	extrn	KW_COLON:abs, KW_COMMA:abs, KW_DOLLAR:abs, KW_DOT:abs, KW_DOT_TYPE:abs, KW_DUP:abs
	extrn	KW_EQUALS:abs, KW_FAR:abs, KW_HIGH:abs, KW_LARGE:abs, KW_LBRACKET:abs, KW_LOW:abs
	extrn	KW_LPAREN:abs, KW_MINUS:abs, KW_NEAR:abs, KW_NOT:abs, KW_NOTHING:abs, KW_OFFSET:abs
	extrn	KW_OR:abs, KW_PLUS:abs, KW_PTR:abs, KW_RBRACKET:abs, KW_RPAREN:abs, KW_SHORT:abs
	extrn	KW_SMALL:abs, KW_ST:abs, KW_SYMTYPE:abs, KW_TYPE:abs, KW_USES:abs, KW_XOR:abs
	extrn	LANGUAGE_CODES:abs, LANGUAGE_SLOTS:abs, LINE_SOURCE:abs, LINE_START_ANON_LABEL:abs
	extrn	LINE_START_LOCATION:abs, LINE_STATUS_FLAGS:abs, LISTCTL_DEPTH:abs, LISTING_CONTROL_STACK:abs
	extrn	LISTING_FILE_OPEN:abs, LISTING_FLAGS:abs, LIST_FILE_NAME_PTR:abs, LIST_ITEM_ROUTINE:abs
	extrn	LOCAL_PREFIX:abs, LOCATION_CHANGED:abs, LOCATION_COUNTER:abs, LOCATION_LISTED:abs
	extrn	MACRO_BLOCK:abs, MACRO_KEYWORDS:abs, MACRO_LINE_START:abs, MACRO_LINE_TOKEN_POS:abs
	extrn	MACRO_NESTING:abs, MAIN_SOURCE_HANDLE:abs, MASM_KEYWORD_LIMIT:abs, MEMBER_CHAIN_HANDLERS:abs
	extrn	MEMBER_DATA_ROUTINES:abs, MEMBER_EMIT_ROUTINES:abs, MEMBER_INIT_ROUTINES:abs
	extrn	MEMBER_SIZE_ROUTINES:abs, MEMBER_SKIP_ROUTINES:abs, MEMBER_VALUE_ROUTINES:abs
	extrn	MODEL_AND_LANGUAGE:abs, MODEL_PROLOG_TYPE:abs, MODEL_SLOTS:abs, MODEL_STACKOPT_HANDLERS:abs
	extrn	MODEL_TEXT:abs, MODEL_WORD_HANDLERS:abs, MODE_FLAGS:abs, MODULE_NAME_PTR:abs
	extrn	MULTIPLY_SLOTS:abs, MUL_OP_HANDLERS:abs, NAMED_HANDLER_BASE:abs, NAMED_KEYWORDS:abs
	extrn	NAMED_KEYWORD_COUNT:abs, NAMED_KEYWORD_TABLE:abs, NAMED_SLOTS:abs, NAMED_STATEMENT_TABLE:abs
	extrn	NESTED_SKIP_ROUTINES:abs, OBJ_FILE_NAME_PTR:abs, OBJ_FILE_OPEN:abs, OBJ_FILE_WRITTEN:abs
	extrn	OPTION_FLAGS:abs, PAGE_TITLE:abs, PARSED_LANGUAGE:abs, PARSED_PROLOG_TYPE:abs
	extrn	PASSES_LEFT:abs, PASS_FLAGS:abs, PREFIX_EMITTED:abs, PROC_ARG_SIZE:abs
	extrn	PROC_LANGUAGE_FLAGS:abs, PROC_LOCAL_SIZE:abs, PROLOG_SLOTS:abs, PUSH_TEXT:abs
	extrn	QDEBUG_HANDLERS:abs, QDEBUG_MODULE_SET:abs, QDEBUG_SLOTS:abs, RADIX_AND_STACK_FLAGS:abs
	extrn	RECORD_FIELD_BIT_POS:abs, RECORD_FIELD_NAME:abs, RECORD_FIELD_VALUE:abs
	extrn	RECORD_FIELD_WIDTH:abs, RECORD_WIDTH:abs, REG_CS:abs, REG_DS:abs, REG_SS:abs
	extrn	RELATIONAL_OP_HANDLERS:abs, RELATION_SLOTS:abs, REPT_COUNT:abs, SEGMENT_ATTR_FLAGS:abs
	extrn	SEGMENT_ATTR_HANDLERS:abs, SEGMENT_ATTR_SLOTS:abs, SEGMENT_CLASS_NAME:abs
	extrn	SEGMENT_FRAME_ACCESS:abs, SEGMENT_USE_GIVEN:abs, SIMPLIFIED_SEG_DEPTH:abs
	extrn	SIZE_CODES_BY_TYPE:abs, SIZE_CODES_SPECIAL:abs, SOURCE_FILE_NAME_PTR:abs
	extrn	SOURCE_LINE_NUMBER:abs, STARTUP_SEEN:abs, START_LIST_FLAGS:abs, START_PROCESSOR_FLAGS:abs
	extrn	START_WARNING_FLAGS:abs, STATEMENT_DISPATCHER:abs, STATEMENT_HANDLER_TABLE:abs
	extrn	STATEMENT_KEYWORDS:abs, STATEMENT_NAME_POS:abs, STATEMENT_NAME_SYMBOL:abs
	extrn	STATEMENT_RESTART_POS:abs, STRUC_DEFAULT_ROUTINES:abs, STRUC_KIND:abs, SYM_AT_AT:abs
	extrn	SYM_BSS_CLASS:abs, SYM_BSS_SEGMENT:abs, SYM_CODE:abs, SYM_CODESIZE:abs, SYM_CODE_CLASS:abs
	extrn	SYM_CONST:abs, SYM_CPU:abs, SYM_CURSEG:abs, SYM_DATA:abs, SYM_DATASIZE:abs
	extrn	SYM_DATA_CLASS:abs, SYM_DATA_SEGMENT:abs, SYM_DGROUP:abs, SYM_ENDM:abs, SYM_FARDATA:abs
	extrn	SYM_FARDATA_UNINIT:abs, SYM_FAR_BSS:abs, SYM_FAR_DATA:abs, SYM_FILENAME:abs, SYM_GT:abs
	extrn	SYM_IRP:abs, SYM_IRPC:abs, SYM_LOCAL:abs, SYM_LT:abs, SYM_MACRO:abs, SYM_MODEL:abs
	extrn	SYM_PERCENT:abs, SYM_QUESTION:abs, SYM_REPT:abs, SYM_RETURNS:abs, SYM_STACK:abs
	extrn	SYM_TEXT_SEGMENT:abs, SYM_WORDSIZE:abs, TASM_VERSION:abs, TERM_OP_HANDLERS:abs
	extrn	TEXT_STRING_BASE:abs, TEXT_STRING_LENGTH:abs, TEXT_STRING_POS:abs, TIME_EQU_HOURS:abs
	extrn	TIME_EQU_MINUTES:abs, TIME_EQU_SECONDS:abs, TIME_EQU_SEPARATOR1:abs, TIME_EQU_SEPARATOR2:abs
	extrn	TIME_EQU_TEXT:abs, TITLE_LENGTH:abs, TRIAL_PARSE_ACTIVE:abs, TRIAL_PARSE_SP:abs
	extrn	TYPE_PREFIX_HANDLERS:abs, TYPE_SLOTS:abs, UNARY_OP_HANDLERS:abs, UNION_START_LOCATION:abs
	extrn	USED_386:abs, USES_COUNT:abs, USES_REGISTERS:abs, VERSION_EQU_MAJOR:abs
	extrn	VERSION_EQU_MINOR:abs, VERSION_EQU_TEXT:abs, WARNING_CLASS_BITS:abs, WARNING_FLAGS:abs
	extrn	WARNING_SLOTS:abs, WORDSIZE_TEXT:abs, XREF_FILE_NAME_PTR:abs
SEG1	segment word public 'CODE'	; the rest of SEG1, from SEGREG_REACHES_OPERAND (word aligned, for EVEN)
	assume	cs:SEG1

; SEGREG_REACHES_OPERAND: zero flag when a segment register whose ASSUME value is the operand record
; of handle AX reaches the memory operand ES:BP: the operand's segment word (OPND_FIELD_16) must
; equal the value; a value that is not relocatable reaches only an operand that is not an address
; (OPND_RELOC kind not 2 or 3); a relocatable value reaches an address whose frame's outermost
; segment is the assumed segment, or whose outermost segment's frame symbol is, or, in MASM mode
; with MODELF_GIVEN, whose frame is the assumed segment's frame symbol; in the last two
; cases OPND_FRAME is set to the assumed segment. Used by OPERAND_SEGMENT.
SEGREG_REACHES_OPERAND:	push	di
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	mov	di, bp
	push	es
	pop	ds
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+OPND_FIELD_16]
	cwd
	nop
	cmp	ax, word ptr [di+OPND_VALUE]
	jne	@@4
	cmp	dx, word ptr [di+OPND_VALUE_HIGH]
	jne	@@4
	cmp	dl, byte ptr [di+OPND_VALUE_TOP]
	jne	@@4
	test	byte ptr [di+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@5
	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 3
	je	@@1
	cmp	al, 2
	jne	@@4
@@1:	mov	ax, word ptr es:[bp+OPND_FRAME]
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	OUTERMOST_SEGMENT
	pop	bp
	pop	es
	cmp	ax, word ptr [di+OPND_SEGMENT]
	je	@@4
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_FRAME_SYMBOL
	pop	bp
	pop	es
	cmp	ax, word ptr [di+OPND_SEGMENT]
	je	@@2
	test	word ptr ss:[MODE_FLAGS], MODEF_IDEAL
	jne	@@4
	test	byte ptr ss:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	@@3
	mov	ax, word ptr [di+OPND_SEGMENT]
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_FRAME_SYMBOL
	pop	bp
	pop	es
	cmp	ax, word ptr es:[bp+OPND_FRAME]
	jne	@@4
@@2:	mov	ax, word ptr [di+OPND_SEGMENT]
	mov	word ptr es:[bp+OPND_FRAME], ax
	jmp	short @@4
@@3:	xor	al, al
	dec	al
@@4:	push	ss
	pop	ds
	pop	di
	ret
@@5:	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 3
	je	@@3
	cmp	al, 2
	je	@@3
	xor	al, al
	jmp	@@4

; EMULATOR_FIXUP: the fixup to one of the emulator's names (FIWRQQ ..., the slot at DI) for /e.
EMULATOR_FIXUP:	mov	ax, word ptr [di+2Ah]
	and	ax, ax
	jne	@@1
	push	es
	push	bp
	push	cx
	push	si
	push	di
	mov	ax, word ptr [di]
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	call	far ptr SMALL_ADDRESS_HANDLE
	xor	bp, bp
	call	far ptr NEW_OBJ_EXTERN
	pop	di
	pop	si
	pop	cx
	pop	bp
	pop	es
	mov	word ptr [di+2Ah], ax
@@1:	push	es
	push	bp
	call	NOTE_EMULATOR_FIXUP
	pop	bp
	pop	es
	ret

; NOTE_FIXUP: a relocatable operand's fixup recorded for the bytes about to be emitted (DH of them).
NOTE_FIXUP:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	jne	@@2
@@1:	ret
@@2:	test	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	jne	@@1
	mov	bx, word ptr es:[bp+OPND_FRAME]
	mov	di, word ptr es:[bp+OPND_SEGMENT]
	mov	al, byte ptr es:[bp+OPND_RELOC]
	test	word ptr ds:[OPTION_FLAGS], OPTF_OVERLAY_CODE
	jne	@@4
	and	al, 0EFh
@@3:	push	es
	push	bp
	call	NOTE_FIXUP_KIND
	pop	bp
	pop	es
	ret
@@4:	cmp	al, 11h
	je	@@5
	cmp	al, 13h
	jne	@@3
@@5:	push	es
	push	bp
	push	ax
	mov	ax, word ptr es:[bp+OPND_STRUC]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	MARK_REFERENCED
	pop	bp
	pop	es
	jmp	@@3

; SIZE_FROM_TYPE: the size code for the type AX (SIZE_CODES_BY_TYPE).
SIZE_FROM_TYPE:	test	ah, 80h
	jne	@@1
	cmp	ax, 0Bh
	jae	@@2
	mov	bx, ax
	mov	al, byte ptr [bx+SIZE_CODES_BY_TYPE]
	ret
@@1:	not	ax
	cmp	ax, 3
	jae	@@2
	mov	bx, ax
	mov	al, byte ptr [bx+SIZE_CODES_SPECIAL]
	ret
@@2:	mov	al, 0
	ret
	even

; OPERAND_FRAME, OPERAND_FRAME_GROUP, OPERAND_FRAME_TYPE, OPERAND_FRAME_CHECK, OPERAND_NO_FRAME:
; whether a relocatable operand ES:BP (OPNDF_RELOCATABLE) keeps its fixup; no frame is chosen here.
; An operand with an undefined symbol loses it (OPERAND_NO_FRAME: OPNDF_RELOCATABLE, OPND_RELOC,
; OPND_SEGMENT and OPND_FRAME cleared). A self-relative one (OPND_RELOC bit 3) is looked at further
; only when its segment is the current one and its frame is that segment, its outermost segment or
; that one's frame symbol; any other only when its frame is its own segment. Then
; (OPERAND_FRAME_CHECK), for OPND_RELOC kinds 1, 3, 5 and 6, when the reference is self-relative or
; the frame is not an address symbol (IS_ADDRESS_SYMBOL zero flag), an OPND_RELOC of 3 becomes 2 and
; any other loses its fixup; in all other cases the fixup is kept.
OPERAND_FRAME:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	SIZE_FROM_TYPE_RET
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	OPERAND_NO_FRAME
	mov	bx, word ptr es:[bp+OPND_FRAME]
	test	byte ptr es:[bp+OPND_RELOC], 8
	je	OPERAND_FRAME_TYPE
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	cmp	ax, word ptr es:[bp+OPND_SEGMENT]
	jne	SIZE_FROM_TYPE_RET
	cmp	ax, bx
OPERAND_FRAME_GROUP	label	near
	je	OPERAND_FRAME_CHECK
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	OUTERMOST_SEGMENT
	pop	bp
	pop	es
	cmp	ax, bx
	je	OPERAND_FRAME_CHECK
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_FRAME_SYMBOL
	pop	bp
	pop	es
	cmp	ax, bx
	je	OPERAND_FRAME_CHECK
; SIZE_FROM_TYPE_RET: return: a jump island placed after SIZE_FROM_TYPE.
SIZE_FROM_TYPE_RET	label	near
@@1:	ret
OPERAND_FRAME_TYPE	label	near
@@2:	cmp	bx, word ptr es:[bp+OPND_SEGMENT]
	jne	SIZE_FROM_TYPE_RET_2
OPERAND_FRAME_CHECK	label	near
@@3:	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 1
	je	@@4
	cmp	al, 5
	je	@@4
	cmp	al, 6
	je	@@4
	cmp	al, 3
	jne	SIZE_FROM_TYPE_RET_2
@@4:	mov	ax, bx
	call	IS_ADDRESS_SYMBOL
	je	@@5
	test	byte ptr es:[bp+OPND_RELOC], 8
	je	SIZE_FROM_TYPE_RET_2
@@5:	cmp	byte ptr es:[bp+OPND_RELOC], 3
	jne	OPERAND_NO_FRAME
	sub	byte ptr es:[bp+OPND_RELOC], 1
	ret
OPERAND_NO_FRAME	label	near
@@6:	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_RELOCATABLE
	xor	ax, ax
	mov	byte ptr es:[bp+OPND_RELOC], al
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	mov	word ptr es:[bp+OPND_FRAME], ax
; SIZE_FROM_TYPE_RET_2: return: a jump island placed after SIZE_FROM_TYPE.
SIZE_FROM_TYPE_RET_2	label	near
@@7:	ret

; ERROR_CLEAR_REGISTERS: the operand ES:BP's register parts dropped
; (OPNDF_INDEX+OPNDF_SCALE+OPNDF_REGISTER, OPND_BASE and OPND_INDEX cleared, OPND_SCALE 1), then
; ERROR_REPORT of CX (CHECK_SEGMENT_QUANTITY gives "Illegal use of register").
ERROR_CLEAR_REGISTERS:	and	byte ptr es:[bp+OPND_FLAGS], not (OPNDF_INDEX+OPNDF_SCALE+OPNDF_REGISTER)
	xor	ax, ax
	mov	word ptr es:[bp+OPND_BASE], ax
	mov	word ptr es:[bp+OPND_INDEX], ax
	mov	word ptr es:[bp+OPND_SCALE], 1
	jmp	ERROR_REPORT

; ERROR_REPORT_CLEAR: clear the operand ES:BP's address part (its memory flag, OPND_RELOC,
; OPND_FRAME, OPND_SEGMENT), then ERROR_REPORT.
ERROR_REPORT_CLEAR:	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_RELOCATABLE
	xor	ax, ax
	mov	byte ptr es:[bp+OPND_RELOC], al
	mov	word ptr es:[bp+OPND_FRAME], ax
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	jmp	ERROR_REPORT

; CHECK_UNSIGNED_16, CHECK_SIGNED_16: "Value out of range" unless the value fits 16 bits (unsigned,
; or signed).
CHECK_UNSIGNED_16:	xor	ax, ax
	cmp	word ptr es:[bp+OPND_VALUE_HIGH], ax
	jne	ERROR_OUT_OF_RANGE
	cmp	byte ptr es:[bp+OPND_VALUE_TOP], al
	jne	ERROR_OUT_OF_RANGE
	ret
CHECK_SIGNED_16:	mov	al, byte ptr es:[bp+OPND_VALUE+1]
	cbw
	cwd
	cmp	dx, word ptr es:[bp+OPND_VALUE_HIGH]
	jne	ERROR_OUT_OF_RANGE
	xor	ah, byte ptr es:[bp+OPND_VALUE_TOP]
	jne	ERROR_OUT_OF_RANGE
	ret

; CHECK_RANGE_32: a value's 33rd bit must match its sign: else "Value out of range".
CHECK_RANGE_32:	mov	al, byte ptr es:[bp+OPND_VALUE_HIGH+1]
	cbw
	xor	ah, byte ptr es:[bp+OPND_VALUE_TOP]
	jne	ERROR_OUT_OF_RANGE
	ret
; CHECK_OVERFLOW: the value's overflow byte (+24h) made its sign (and +0Ch too, unless
; MODEF_IDEAL or MODEF_P386); warns "Arithmetic overflow" when that warning is on.
CHECK_OVERFLOW:	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	cbw
	mov	byte ptr es:[bp+OPND_VALUE_TOP], ah
	test	word ptr ds:[MODE_FLAGS], MODEF_P386+MODEF_IDEAL
	jne	@@1
	mov	al, ah
	cbw
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax
@@1:	test	word ptr ds:[WARNING_FLAGS], WARNF_OVF
	je	@@2
	mov	cx, E_ARITHMETIC_OVERFLOW+ERRF_WARNING
	jmp	ERROR_REPORT
@@2:	ret
; ERROR_OUT_OF_RANGE: "Value out of range" (14h), the value cleared (VALUE_ERROR).
ERROR_OUT_OF_RANGE:	mov	cx, E_VALUE_OUT_OF_RANGE

; VALUE_ERROR: the operand ES:BP's value cleared, then ERROR_REPORT of CX.
VALUE_ERROR:	xor	ax, ax
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al
	jmp	ERROR_REPORT

; CHECK_VALUE_SIGN: a value's upper part must be its sign: else CHECK_OVERFLOW.
CHECK_VALUE_SIGN:	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	and	al, al
	je	@@1
	cmp	al, 0FFh
	jne	CHECK_OVERFLOW
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_P386+MODEF_IDEAL
	jne	@@2
	cbw
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	jne	CHECK_OVERFLOW
@@2:	ret
	even

; RESOLVE_OPERAND: an operand whose number is still text (OPNDF_NUMBER_IS_TEXT, OPND_NUMBER_NAME the
; kind 0Bh symbol named by the number) gets its value: NUMBER_VALUE_BUFFER (AH = OPNDF_NEGATIVE)
; converts the text into OPND_VALUE, OPND_VALUE_HIGH and OPND_VALUE_TOP, and OPND_NUMBER_NAME and
; the flag are cleared; any other operand is left as it is.
RESOLVE_OPERAND:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@1
	mov	ah, byte ptr es:[bp+OPND_FLAGS]
	and	ah, OPNDF_NEGATIVE
	push	es
	push	bp
	push	ax
	mov	ax, word ptr es:[bp+8]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	SYMBOL_NAME
	call	NUMBER_VALUE_BUFFER
	pop	bp
	pop	es
	mov	ax, word ptr [bx]
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	al, byte ptr [bx+4]
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al
	mov	ax, word ptr [bx+2]
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax
	mov	word ptr es:[bp+OPND_NUMBER_NAME], 0
	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_NUMBER_IS_TEXT
@@1:	ret
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)

; TRY_EXPRESSION: parse a MASM expression on trial (TRIAL_PARSE_ACTIVE set, SP saved in
; TRIAL_PARSE_SP, so an error gives the parse up with carry instead of being reported); it must give
; an operand that RESOLVE_REGISTER_OPERAND accepts and leave no token on the line. Success: AL 0
; with zero flag, CHECK_UNDEFINED_OPERAND done. Failure: SI restored, LINEF_FORWARD_REF
; cleared, AL FFh with zero flag clear.
TRY_EXPRESSION:	mov	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0FFh
	push	si
	call	@@2
	jb	@@1
	jne	@@1
	call	RESOLVE_REGISTER_OPERAND
	jb	@@1
	jne	@@1
	call	NEXT_TOKEN
	je	@@1
	mov	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0
	call	CHECK_UNDEFINED_OPERAND
	xor	al, al
	pop	dx
	ret
@@1:	and	byte ptr ds:[LINE_STATUS_FLAGS], not LINEF_FORWARD_REF
	pop	si
	xor	al, al
	mov	byte ptr ds:[TRIAL_PARSE_ACTIVE], al
	dec	al
	ret
@@2:	mov	word ptr ds:[TRIAL_PARSE_SP], sp
	jmp	PARSE_EXPR_MASM

; PARSE_OPERAND_RAW: see the comment at PARSE_OPERAND, below.
PARSE_OPERAND_RAW:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	PARSE_EXPR_IDEAL
	call	PARSE_EXPR_MASM
	jne	PARSE_OPERAND_RET
	jmp	RESOLVE_TYPE_ONLY

; PARSE_OPERAND, PARSE_OPERAND_RAW: an instruction's or directive's operand: an expression (by
; Ideal's or MASM's rules, PARSE_EXPR_IDEAL or PARSE_EXPR_MASM), then made an operand.
PARSE_OPERAND:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	PARSE_EXPR_IDEAL
	call	PARSE_EXPR_MASM
	jne	PARSE_OPERAND_RET
	jmp	OPERAND_RESOLVE
; PARSE_OPERAND_RET: the return for an expression that failed (zero flag clear).
PARSE_OPERAND_RET:	ret

; PARSE_EXPR_IDEAL, PARSE_EXPR_MASM: an expression, by the grammar of the mode.
PARSE_EXPR_IDEAL:	call	NEXT_TOKEN
	jne	@@9
	and	ah, ah
	je	@@3
	add	si, 2
	push	ax
	push	dx
	call	NEXT_TOKEN
	jne	@@1
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@1
	cmp	ax, word ptr ds:[KW_RBRACKET]
	je	@@1
	cmp	ax, word ptr ds:[KW_RPAREN]
	jne	@@2
@@1:	sub	si, 2
	pop	dx
	pop	ax
	jmp	EXPR_TERM
@@2:	sub	si, 2
	pop	dx
	pop	ax
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	cmp	ax, word ptr ds:[KW_SMALL]
	je	@@5
	cmp	ax, word ptr ds:[KW_LARGE]
	je	@@7
@@4:	call	EXPR_TYPE_PREFIX
	je	@@10
	jmp	EXPR_DOT_CHAIN
@@5:	add	si, 2
	call	PARSE_EXPR_IDEAL
	je	@@6
	call	ERROR_NEED_EXPRESSION
@@6:	jmp	OPERAND_SMALL
@@7:	add	si, 2
	call	PARSE_EXPR_IDEAL
	je	@@8
	call	ERROR_NEED_EXPRESSION
@@8:	jmp	OPERAND_LARGE
@@9:	ret
@@10:	call	NEXT_TOKEN
	jne	@@11
	cmp	ax, word ptr ds:[KW_PTR]
	jne	@@13
	add	si, 2
@@11:	push	es
	push	bp
	call	PARSE_EXPR_IDEAL
	pop	di
	pop	ax
	je	@@12
	call	ERROR_NEED_POINTER_EXPR
@@12:	jmp	OPERAND_PTR_MEMORY
@@13:	cmp	ax, word ptr ds:[KW_HIGH]
	jne	@@15
	add	si, 2
	push	es
	push	bp
	call	PARSE_EXPR_IDEAL
	pop	di
	pop	ax
	je	@@14
	call	ERROR_NEED_POINTER_EXPR
@@14:	jmp	OPERAND_TYPE_HIGH
@@15:	cmp	ax, word ptr ds:[KW_LOW]
	jne	@@11
	add	si, 2
	push	es
	push	bp
	call	PARSE_EXPR_IDEAL
	pop	di
	pop	ax
	je	@@16
	call	ERROR_NEED_POINTER_EXPR
@@16:	jmp	OPERAND_TYPE_LOW

; PARSE_ST: a coprocessor stack operand: ST or ST(i).
PARSE_ST:	call	NEXT_TOKEN
	jne	@@1
	cmp	ax, word ptr ds:[KW_ST]
	jne	@@1
	add	si, 2
	call	PARSE_OPERAND_RAW
	jne	@@2
@@1:	ret
@@2:	call	NEW_OPERAND
	xor	al, al
	ret

; TYPE_OR_NAME: the next token as a type: a type prefix (EXPR_TYPE_PREFIX: a type keyword, a
; record or a structure name), or else any other name made an operand that refers to it as an
; undefined symbol (OPERAND_UNDEFINED_TYPE: OPND_SYMBOL set, LINEF_FORWARD_REF set unless
; PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND); AL FFh with zero flag clear when the token is no name
; (NOT_A_NAME); zero flag clear (AL not set) when there is no token.
TYPE_OR_NAME:	call	NEXT_TOKEN
	jne	PARSE_ST_RET
	call	EXPR_TYPE_PREFIX
	jne	@@1
	ret
@@1:	call	NOT_A_NAME
	je	@@2
	add	si, 2
	jmp	OPERAND_UNDEFINED_TYPE
@@2:	xor	al, al
	dec	al
; PARSE_ST_RET: the return shared by TYPE_OR_NAME and TYPE_PREFIX_TOKEN (no type found).
PARSE_ST_RET:	ret

; TYPE_PREFIX_TOKEN: EXPR_TYPE_PREFIX on the next token.
TYPE_PREFIX_TOKEN:	call	NEXT_TOKEN
	jne	PARSE_ST_RET

; EXPR_TYPE_PREFIX: a type before an operand: a type keyword (BYTE, WORD, ... the 14 keywords at
; KW_OR, handlers in TYPE_PREFIX_HANDLERS, TYPE_PREFIX_HANDLERS), in Ideal mode TYPE followed by an
; expression, or a record name (OPERAND_SIZED_TYPE) or structure name (OPERAND_STRUC_TYPE); zero
; flag clear when the token is none of these.
EXPR_TYPE_PREFIX:	push	ss
	pop	es
	mov	di, TYPE_SLOTS
	mov	cx, 0Eh
	repne scasw
	jne	@@1
	add	si, 2
	mov	bx, 0Dh
	sub	bx, cx
	shl	bx, 1
	jmp	word ptr [bx+TYPE_PREFIX_HANDLERS]
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@3
	cmp	ax, word ptr ds:[KW_TYPE]
	jne	@@3
	add	si, 2
	call	PARSE_EXPR_IDEAL
	je	@@2
	call	ERROR_NEED_POINTER_EXPR
@@2:	xor	al, al
	ret
@@3:	and	dh, dh
	je	@@5
	mov	ax, dx
	call	IS_RECORD_OR_STRUC
	jne	@@6
	add	si, 2
	call	IS_RECORD
	je	@@4
	jmp	OPERAND_STRUC_TYPE
@@4:	jmp	OPERAND_SIZED_TYPE
@@5:	xor	al, al
	dec	al
@@6:	ret

; EXPR_DOT_CHAIN: Ideal mode's expression below the type prefixes: an expression from
; EXPR_OR_LEVEL down, with any SYMTYPE in front (EVAL_SYMTYPE) and any "segment:"
; override (TRIAL_FAIL_OR_COLON), followed by any ".member" names (OPERAND_DOT_MEMBER; "Need
; structure member name" when no name follows the dot).
EXPR_DOT_CHAIN:	call	NEXT_TOKEN
	jne	@@4
	call	@@6
	jne	@@4
@@1:	call	NEXT_TOKEN
	jne	@@3
	cmp	ax, word ptr ds:[KW_DOT]
	jne	@@3
	add	si, 2
	call	NEXT_TOKEN
	jne	@@2
	mov	ax, dx
	call	NOT_A_NAME
	je	@@2
	add	si, 2
	call	OPERAND_DOT_MEMBER
	jmp	@@1
@@2:	mov	cx, E_NEED_STRUCTURE_MEMBER_NAME
	call	ERROR_REPORT
@@3:	xor	al, al
@@4:	ret
@@5:	call	NEXT_TOKEN
	jne	@@9
@@6:	call	@@11
	jne	@@9
	call	NEXT_TOKEN
	jne	@@8
	cmp	ax, word ptr ds:[KW_COLON]
	jne	@@8
	add	si, 2
	push	es
	push	bp
	call	@@5
	pop	di
	pop	ax
	je	@@7
	call	ERROR_NEED_POINTER_EXPR
@@7:	jmp	TRIAL_FAIL_OR_COLON
@@8:	xor	al, al
@@9:	ret
@@10:	call	NEXT_TOKEN
	jne	@@13
@@11:	cmp	ax, word ptr ds:[KW_SYMTYPE]
	jne	EXPR_OR_LEVEL
	add	si, 2
	call	@@10
	je	@@12
	call	ERROR_NEED_EXPRESSION
@@12:	jmp	EVAL_SYMTYPE
@@13:	ret
; EXPR_OR_LEVEL: an expression at the lowest precedence, for both modes: terms joined by OR and XOR
; (EXPR_OR, EXPR_XOR); its local labels parse the levels below it: terms joined by AND (EXPR_AND), a
; NOT prefix (EXPR_NOT), and an EXPR_ADD_LOOP expression with any relational operators
; (EXPR_RELATIONAL). A missing operand after an operator is "Need expression"
; (ERROR_NEED_EXPRESSION).
EXPR_OR_LEVEL:	call	@@8
	jne	@@6
@@1:	call	NEXT_TOKEN
	jne	@@5
	cmp	ax, word ptr ds:[KW_OR]
	jne	@@3
	add	si, 2
	push	es
	push	bp
	call	@@7
	pop	di
	pop	ax
	je	@@2
	call	ERROR_NEED_EXPRESSION
@@2:	call	EXPR_OR
	jmp	@@1
@@3:	cmp	ax, word ptr ds:[KW_XOR]
	jne	@@5
	add	si, 2
	push	es
	push	bp
	call	@@7
	pop	di
	pop	ax
	je	@@4
	call	ERROR_NEED_EXPRESSION
@@4:	call	EXPR_XOR
	jmp	@@1
@@5:	xor	al, al
@@6:	ret
@@7:	call	NEXT_TOKEN
	jne	@@12
@@8:	call	@@14
	jne	@@12
@@9:	call	NEXT_TOKEN
	jne	@@11
	cmp	ax, word ptr ds:[KW_AND]
	jne	@@11
	add	si, 2
	push	es
	push	bp
	call	@@13
	pop	di
	pop	ax
	je	@@10
	call	ERROR_NEED_EXPRESSION
@@10:	call	EXPR_AND
	jmp	@@9
@@11:	xor	al, al
@@12:	ret
@@13:	call	NEXT_TOKEN
	jne	@@16
@@14:	cmp	ax, word ptr ds:[KW_NOT]
	jne	@@17
	add	si, 2
	call	@@13
	je	@@15
	call	ERROR_NEED_EXPRESSION
@@15:	jmp	EXPR_NOT
@@16:	ret
@@17:	call	EXPR_ADD_LOOP
	jne	EXPR_RELATIONAL_RET
; EXPR_RELATIONAL, EXPR_RELATIONAL_OP: a relational operator (EQ .. GE) and its right operand, by
; RELATIONAL_OP_HANDLERS.
EXPR_RELATIONAL	label	near
@@18:	call	NEXT_TOKEN
	jne	@@19
	mov	bx, es
	push	ss
	pop	es
	mov	di, RELATION_SLOTS
	mov	cx, 6
	repne scasw
	mov	es, bx
	je	EXPR_RELATIONAL_OP
@@19:	xor	al, al
; EXPR_RELATIONAL_RET: return: a jump island placed after EXPR_RELATIONAL.
EXPR_RELATIONAL_RET	label	near
@@20:	ret
EXPR_RELATIONAL_OP	label	near
@@21:	add	si, 2
	mov	bx, 5
	sub	bx, cx
	shl	bx, 1
	jmp	word ptr [bx+RELATIONAL_OP_HANDLERS]
OP_EQ	label	near
	push	es
	push	bp
	call	EXPR_ADD_LEVEL
	pop	di
	pop	ax
	je	@@22
	call	ERROR_NEED_EXPRESSION
@@22:	call	EXPR_EQ
	jmp	EXPR_RELATIONAL
OP_NE	label	near
	push	es
	push	bp
	call	EXPR_ADD_LEVEL
	pop	di
	pop	ax
	je	@@23
	call	ERROR_NEED_EXPRESSION
@@23:	call	EXPR_NE
	jmp	EXPR_RELATIONAL
OP_LT	label	near
	push	es
	push	bp
	call	EXPR_ADD_LEVEL
	pop	di
	pop	ax
	je	@@24
	call	ERROR_NEED_EXPRESSION
@@24:	call	EXPR_LT
	jmp	EXPR_RELATIONAL
OP_LE	label	near
	push	es
	push	bp
	call	EXPR_ADD_LEVEL
	pop	di
	pop	ax
	je	@@25
	call	ERROR_NEED_EXPRESSION
@@25:	call	EXPR_LE
	jmp	EXPR_RELATIONAL
OP_GT	label	near
	push	es
	push	bp
	call	EXPR_ADD_LEVEL
	pop	di
	pop	ax
	je	@@26
	call	ERROR_NEED_EXPRESSION
@@26:	call	EXPR_GT
	jmp	EXPR_RELATIONAL
OP_GE	label	near
	push	es
	push	bp
	call	EXPR_ADD_LEVEL
	pop	di
	pop	ax
	je	@@27
	call	ERROR_NEED_EXPRESSION
@@27:	call	EXPR_GE
	jmp	EXPR_RELATIONAL
; EXPR_ADD_LEVEL: terms joined by + and -.
EXPR_ADD_LEVEL	label	near
@@28:	call	NEXT_TOKEN
	jne	EXPR_ADD_LOOP_RET
; EXPR_ADD_LOOP: terms at the multiplication level joined by + and - (EXPR_ADD, EXPR_SUB), from the
; current token.
EXPR_ADD_LOOP	label	near
@@29:	call	EXPR_MUL_TERM
	jne	EXPR_ADD_LOOP_RET
@@30:	call	NEXT_TOKEN
	jne	@@34
	cmp	ax, word ptr ds:[KW_PLUS]
	jne	@@32
	add	si, 2
	push	es
	push	bp
	call	EXPR_MUL_NEXT
	pop	di
	pop	ax
	je	@@31
	call	ERROR_NEED_EXPRESSION
@@31:	call	EXPR_ADD
	jmp	@@30
@@32:	cmp	ax, word ptr ds:[KW_MINUS]
	jne	@@34
	add	si, 2
	push	es
	push	bp
	call	EXPR_MUL_NEXT
	pop	di
	pop	ax
	je	@@33
	call	ERROR_NEED_EXPRESSION
@@33:	call	EXPR_SUB
	jmp	@@30
@@34:	xor	al, al
; EXPR_ADD_LOOP_RET: return: a jump island placed after EXPR_ADD_LOOP.
EXPR_ADD_LOOP_RET	label	near
@@35:	ret

; EXPR_MUL_NEXT, EXPR_MUL_TERM: EXPR_ADD_LOOP's next operand: a token, then a term at the
; multiplication level.
EXPR_MUL_NEXT:	call	NEXT_TOKEN
	jne	EXPR_MUL_LEVEL_RET
EXPR_MUL_TERM:	call	EXPR_UNARY_TOKEN
	jne	OP_DIV_RET
; EXPR_MUL_LEVEL: the multiplication level after a term: while the next token is *, /, MOD, SHL
; or SHR (the 5 words at TASM_VERSION), its handler (MUL_OP_HANDLERS).
EXPR_MUL_LEVEL:	call	NEXT_TOKEN
	jne	@@1
	mov	bx, es
	push	ss
	pop	es
	mov	di, MULTIPLY_SLOTS
	mov	cx, 5
	repne scasw
	mov	es, bx
	je	EXPR_MUL_OP
@@1:	xor	al, al
; EXPR_MUL_LEVEL_RET: the return shared by EXPR_MUL_NEXT and EXPR_MUL_LEVEL (zero flag when done).
EXPR_MUL_LEVEL_RET:	ret
; EXPR_MUL_OP: the operator token found: past it, then a jump to its handler (MUL_OP_HANDLERS)
; by its place in the table.
EXPR_MUL_OP:	add	si, 2
	mov	bx, 4
	sub	bx, cx
	shl	bx, 1
	jmp	word ptr [bx+MUL_OP_HANDLERS]

; OP_MUL: the operator *.
OP_MUL:	push	es
	push	bp
	call	EXPR_UNARY
	pop	di
	pop	ax
	je	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	call	EXPR_MUL
	jmp	EXPR_MUL_LEVEL

; OP_DIV: the operator /.
OP_DIV:	push	es
	push	bp
	call	EXPR_UNARY
	pop	di
	pop	ax
	je	@@2
	call	ERROR_NEED_EXPRESSION
@@2:	call	EXPR_DIV
	jmp	EXPR_MUL_LEVEL
; OP_DIV_RET: a return placed after OP_DIV: EXPR_MUL_TERM's exit when no term was parsed.
OP_DIV_RET:	ret

; OP_MOD: the operator MOD.
OP_MOD:	push	es
	push	bp
	call	EXPR_UNARY
	pop	di
	pop	ax
	je	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	call	EXPR_MOD
	jmp	EXPR_MUL_LEVEL

; OP_SHR: the operator SHR.
OP_SHR:	push	es
	push	bp
	call	EXPR_UNARY
	pop	di
	pop	ax
	je	@@2
	call	ERROR_NEED_EXPRESSION
@@2:	call	EXPR_SHR
	jmp	EXPR_MUL_LEVEL

; OP_SHL: the operator SHL.
OP_SHL:	push	es
	push	bp
	call	EXPR_UNARY
	pop	di
	pop	ax
	je	@@3
	call	ERROR_NEED_EXPRESSION
@@3:	call	EXPR_SHL
	jmp	EXPR_MUL_LEVEL

; EXPR_UNARY, EXPR_UNARY_TOKEN: a term at the unary level: in Ideal mode one with any leading + and
; - signs (EXPR_SIGNED, EXPR_UNARY_PLUS), in MASM mode one with the unary operators TYPE, HIGH, LOW,
; OFFSET, SEG and THIS (EXPR_UNARY_OPS, EXPR_UNARY_OPS_TOKEN); EXPR_UNARY reads the next token
; first, EXPR_UNARY_TOKEN starts from the token in AX.
EXPR_UNARY:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	EXPR_SIGNED
	jmp	EXPR_UNARY_OPS
EXPR_UNARY_TOKEN:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	EXPR_UNARY_PLUS
	jmp	EXPR_UNARY_OPS_TOKEN

; EXPR_SIGNED, EXPR_UNARY_PLUS, EXPR_UNARY_MINUS: a term with any leading unary + and - signs (-
; through NEGATE_OPERAND; "Need expression" when nothing follows a sign); EXPR_UNARY_PLUS and
; EXPR_UNARY_MINUS start with the token already in AX. After the signs, in Ideal mode (MODEF_IDEAL)
; HIGH and LOW (HIGH_BODY, LOW_BODY), the keyword operators OFFSET, SEG, THIS, "[", "(", LENGTH,
; SIZE, MASK and WIDTH (EXPR_TERM_OP), else EXPR_TERM; in MASM mode EXPR_MEMBER_CHAIN. NZ when there
; is no term.
EXPR_SIGNED:	call	NEXT_TOKEN
	jne	EXPR_UNARY_TOKEN_RET
EXPR_UNARY_PLUS:	cmp	ax, word ptr ds:[KW_PLUS]
	jne	EXPR_UNARY_MINUS
	add	si, 2
	call	EXPR_SIGNED
	je	EXPR_UNARY_TOKEN_RET
	jmp	ERROR_NEED_EXPRESSION
; EXPR_UNARY_TOKEN_RET: the return shared by EXPR_SIGNED and EXPR_UNARY_PLUS (no token, or a + term
; parsed).
EXPR_UNARY_TOKEN_RET:	ret
EXPR_UNARY_MINUS:	cmp	ax, word ptr ds:[KW_MINUS]
	jne	@@2
	add	si, 2
	call	EXPR_SIGNED
	je	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	jmp	NEGATE_OPERAND
@@2:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@4
	jmp	EXPR_MEMBER_CHAIN
@@3:	call	NEXT_TOKEN
	jne	@@8
@@4:	cmp	ax, word ptr ds:[KW_HIGH]
	jne	@@6
	add	si, 2
	call	@@3
	je	@@5
	call	ERROR_NEED_EXPRESSION
@@5:	jmp	HIGH_BODY
@@6:	cmp	ax, word ptr ds:[KW_LOW]
	jne	@@9
	add	si, 2
	call	@@3
	je	@@7
	call	ERROR_NEED_EXPRESSION
@@7:	jmp	LOW_BODY
@@8:	ret
@@9:	push	ss
	pop	es
	mov	di, KW_OFFSET
	mov	cx, 9
	repne scasw
	je	EXPR_TERM_OP

; EXPR_TERM: a term's symbol: $, NOTHING, or a symbol's value.
EXPR_TERM:	and	ah, ah
	je	@@3
	add	si, 2
	cmp	ax, word ptr ds:[KW_DOLLAR]
	je	@@1
	cmp	ax, word ptr ds:[KW_NOTHING]
	je	@@2
	jmp	TERM_SYMBOL
@@1:	jmp	TERM_DOLLAR
@@2:	jmp	NEW_OPERAND
@@3:	xor	al, al
	dec	al
	ret

; EXPR_TERM_OP: a term's keyword operator (TERM_OP_HANDLERS).
EXPR_TERM_OP:	add	si, 2
	mov	bx, 8
	sub	bx, cx
	shl	bx, 1
	jmp	word ptr [bx+TERM_OP_HANDLERS]

; TERM_OFFSET, TERM_SEG, TERM_THIS, TERM_LENGTH, TERM_SIZE, TERM_MASK, TERM_WIDTH: a term's
; operator (TERM_OP_HANDLERS, by the keywords at KW_OFFSET): its operand parsed, then its value.
TERM_OFFSET:	call	PARSE_EXPR_IDEAL
	je	@@1
	call	ERROR_NEED_POINTER_EXPR
@@1:	jmp	EVAL_OFFSET
TERM_SEG:	call	PARSE_EXPR_IDEAL
	je	@@1
	call	ERROR_NEED_POINTER_EXPR
@@1:	jmp	EVAL_SEG
TERM_SIZE:	call	NEXT_TOKEN
	jne	TERM_RETRY_SYMBOL
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL
	add	si, 2
	jmp	EVAL_SIZE
TERM_LENGTH:	call	NEXT_TOKEN
	jne	TERM_RETRY_SYMBOL
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL
	add	si, 2
	jmp	EVAL_LENGTH

; TERM_RETRY_SYMBOL, TERM_RETRY_SYMBOL_OP: back up a token and take it as a plain symbol term.
TERM_RETRY_SYMBOL:	sub	si, 2
	call	NEXT_TOKEN
	add	si, 2
	jmp	TERM_SYMBOL
TERM_MASK:	call	NEXT_TOKEN
	jne	TERM_RETRY_SYMBOL
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL
	add	si, 2
	jmp	EVAL_MASK
TERM_WIDTH:	call	NEXT_TOKEN
	jne	TERM_RETRY_SYMBOL
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL
	add	si, 2
	jmp	EVAL_WIDTH
TERM_THIS:	call	TYPE_PREFIX_TOKEN
	je	@@1
	mov	cx, E_BAD_TYPE
	call	PARSE_ERROR
	call	NEW_MEMORY_OPERAND
@@1:	jmp	TERM_LOCATION

; TERM_BRACKET: the term "[...]".
TERM_BRACKET:	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]
	jb	IDEAL_EXPR_TOO_COMPLEX
	call	PARSE_EXPR_IDEAL
	je	@@2
	call	ERROR_NEED_POINTER_EXPR
@@2:	call	NEXT_TOKEN
	jne	@@3
	cmp	ax, word ptr ds:[KW_RBRACKET]
	jne	@@3
	add	si, 2
	jmp	short @@4
@@3:	call	ERROR_NEED_BRACKET
@@4:	jmp	CONVERT_TO_MEMORY
TERM_PAREN	label	near
	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]
	jb	IDEAL_EXPR_TOO_COMPLEX
	call	PARSE_EXPR_IDEAL
	je	@@5
	call	ERROR_NEED_EXPRESSION
@@5:	call	NEXT_TOKEN
	jne	@@6
	cmp	ax, word ptr ds:[KW_RPAREN]
	jne	@@6
	add	si, 2
	jmp	short @@7
@@6:	call	ERROR_NEED_PAREN
@@7:	xor	al, al
	ret
; IDEAL_EXPR_TOO_COMPLEX: "Expression too complex" (error E_EXPRESSION_TOO_COMPLEX), when the Ideal
; expression parser would run past EXPR_STACK_LIMIT.
IDEAL_EXPR_TOO_COMPLEX	label	near
@@8:	mov	cx, E_EXPRESSION_TOO_COMPLEX+ERRF_FATAL
	jmp	ERROR_REPORT

; PARSE_EXPR_MASM: see the comment at PARSE_EXPR_IDEAL, above.
PARSE_EXPR_MASM:	call	NEXT_TOKEN
	jne	@@5
	and	ah, ah
	je	@@3
	add	si, 2
	push	ax
	push	dx
	call	NEXT_TOKEN
	jne	@@1
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@1
	cmp	ax, word ptr ds:[KW_RBRACKET]
	je	@@1
	cmp	ax, word ptr ds:[KW_RPAREN]
	jne	@@2
@@1:	sub	si, 2
	pop	dx
	pop	ax
	jmp	EXPR_TERM
@@2:	sub	si, 2
	pop	dx
	pop	ax
@@3:	cmp	ax, word ptr ds:[KW_SHORT]
	je	@@6
	cmp	ax, word ptr ds:[KW_DOT_TYPE]
	je	@@8
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	cmp	ax, word ptr ds:[KW_SMALL]
	je	@@10
	cmp	ax, word ptr ds:[KW_LARGE]
	je	@@12
@@4:	jmp	EXPR_OR_LEVEL
@@5:	ret
@@6:	add	si, 2
	call	PARSE_EXPR_MASM
	je	@@7
	call	ERROR_NEED_EXPRESSION
@@7:	jmp	OPERAND_MAKE_TYPE
@@8:	add	si, 2
	mov	al, byte ptr ds:[ERRORS_HELD_OFF]
	push	ax
	mov	byte ptr ds:[ERRORS_HELD_OFF], 0FFh
	call	PARSE_EXPR_MASM
	pop	ax
	mov	byte ptr ds:[ERRORS_HELD_OFF], 0
	je	@@9
	call	ERROR_NEED_EXPRESSION
@@9:	jmp	EVAL_DOT_TYPE
@@10:	add	si, 2
	call	PARSE_EXPR_MASM
	je	@@11
	call	ERROR_NEED_EXPRESSION
@@11:	jmp	OPERAND_SMALL
@@12:	add	si, 2
	call	PARSE_EXPR_MASM
	je	@@13
	call	ERROR_NEED_EXPRESSION
@@13:	jmp	OPERAND_LARGE

; EXPR_UNARY_OPS, EXPR_UNARY_OPS_TOKEN: MASM mode's unary level: the unary operators TYPE, HIGH,
; LOW, OFFSET, SEG and THIS (the keywords at KW_TYPE, KW_TYPE on; the handlers in UNARY_OP_HANDLERS,
; the table at UNARY_OP_HANDLERS, UNARY_OP_DISPATCH); otherwise a term with its ":" overrides
; (EXPR_COLON_CHAIN), and when PTR follows it, "type PTR expression" (PTR_OPERAND).
; EXPR_UNARY_OPS_TOKEN starts with the token already in AX. NZ when there is no term.
EXPR_UNARY_OPS:	call	NEXT_TOKEN
	jne	EXPR_UNARY_OPS_TOKEN_RET
EXPR_UNARY_OPS_TOKEN:	push	ss
	pop	es
	mov	di, KW_TYPE
	mov	cx, 6
	repne scasw
	je	UNARY_OP_DISPATCH
	call	EXPR_COLON_CHAIN
	jne	EXPR_UNARY_OPS_TOKEN_RET
	call	NEXT_TOKEN
	jne	@@1
	cmp	ax, word ptr ds:[KW_PTR]
	je	PTR_OPERAND
@@1:	xor	al, al
; EXPR_UNARY_OPS_TOKEN_RET: the return shared by EXPR_UNARY_OPS and EXPR_UNARY_OPS_TOKEN (zero flag
; when a term was parsed).
EXPR_UNARY_OPS_TOKEN_RET:	ret
; UNARY_OP_DISPATCH: a unary operator keyword found: past it, then a jump to its handler
; (UNARY_OP_HANDLERS) by its place in the table.
UNARY_OP_DISPATCH:	add	si, 2
	mov	bx, 5
	sub	bx, cx
	shl	bx, 1
	jmp	word ptr [bx+UNARY_OP_HANDLERS]
; PTR_OPERAND: MASM's "type PTR expression", reached from EXPR_UNARY_OPS_TOKEN when PTR follows the
; left
; term: PTR stepped over, the right operand parsed (UNARY_OPERAND; "Need expression" when missing),
; then OPERAND_PTR_MASM gives it the left operand's size.
PTR_OPERAND:	add	si, 2
	push	es
	push	bp
	call	UNARY_OPERAND
	pop	di
	pop	ax
	je	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	jmp	OPERAND_PTR_MASM

; UNARY_HIGH: see the comment at UNARY_TYPE, below.
UNARY_HIGH:	call	UNARY_OPERAND
	je	@@2
	call	ERROR_NEED_EXPRESSION
@@2:	jmp	HIGH_OPERAND

; UNARY_LOW: see the comment at UNARY_TYPE, below.
UNARY_LOW:	call	UNARY_OPERAND
	je	@@3
	call	ERROR_NEED_EXPRESSION
@@3:	jmp	LOW_OPERAND

; UNARY_OFFSET: see the comment at UNARY_TYPE, below.
UNARY_OFFSET:	call	UNARY_OPERAND
	je	@@4
	call	ERROR_NEED_EXPRESSION
@@4:	jmp	OFFSET_OPERAND

; UNARY_SEG: see the comment at UNARY_TYPE, below.
UNARY_SEG:	call	UNARY_OPERAND
	je	@@5
	call	ERROR_NEED_EXPRESSION
@@5:	jmp	SEG_OPERAND

; UNARY_THIS: see the comment at UNARY_TYPE, below.
UNARY_THIS:	call	UNARY_OPERAND
	je	@@6
	call	ERROR_NEED_EXPRESSION
@@6:	jmp	THIS_TYPE

; UNARY_TYPE, UNARY_HIGH, UNARY_LOW, UNARY_OFFSET, UNARY_SEG, UNARY_THIS: each unary operator's
; operand parsed, then its value.
UNARY_TYPE:	call	UNARY_OPERAND
	je	@@1
	call	ERROR_NEED_EXPRESSION
@@1:	jmp	EVAL_TYPE

; UNARY_OPERAND: an operand in MASM mode: a unary operator's operand (UNARY_TYPE . UNARY_THIS),
; the right side of PTR (PTR_OPERAND) and a member after "." (EXPR_MEMBER_CHAIN): a name followed
; by ",", "]" or ")" is a plain term (EXPR_TERM); anything else goes through EXPR_UNARY_OPS_TOKEN,
; so unary operators nest. NZ when there is no token.
UNARY_OPERAND:	call	NEXT_TOKEN
	jne	@@4
	and	ah, ah
	je	@@3
	add	si, 2
	push	ax
	push	dx
	call	NEXT_TOKEN
	jne	@@1
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@1
	cmp	ax, word ptr ds:[KW_RBRACKET]
	je	@@1
	cmp	ax, word ptr ds:[KW_RPAREN]
	jne	@@2
@@1:	sub	si, 2
	pop	dx
	pop	ax
	jmp	EXPR_TERM
@@2:	sub	si, 2
	pop	dx
	pop	ax
@@3:	jmp	EXPR_UNARY_OPS_TOKEN
@@4:	ret

; EXPR_COLON_CHAIN: a term and any "segment:" overrides after it.
EXPR_COLON_CHAIN:	call	EXPR_UNARY_PLUS
	jne	@@5
@@1:	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_COLON]
	je	@@3
@@2:	xor	al, al
	ret
@@3:	add	si, 2
	push	es
	push	bp
	call	EXPR_SIGNED
	pop	di
	pop	ax
	je	@@4
	call	ERROR_NEED_EXPRESSION
@@4:	call	TRIAL_FAIL_OR_COLON
	jmp	@@1
@@5:	ret

; EXPR_MEMBER_CHAIN: a term and any "." members or "[...]" indexes after it.
EXPR_MEMBER_CHAIN:	call	@@8
	jne	@@7
@@1:	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_DOT]
	je	@@5
	cmp	ax, word ptr ds:[KW_LBRACKET]
	je	@@3
	cmp	ax, word ptr ds:[KW_LPAREN]
	je	@@3
@@2:	xor	al, al
	ret
@@3:	push	es
	push	bp
	call	@@8
	pop	di
	pop	ax
	je	@@4
	mov	es, ax
	mov	bp, di
	jmp	@@2
@@4:	call	EXPR_ADD
	jmp	@@1
@@5:	add	si, 2
	push	es
	push	bp
	call	UNARY_OPERAND
	pop	di
	pop	ax
	je	@@6
	call	ERROR_NEED_EXPRESSION
@@6:	call	EXPR_ADD
	jmp	OPERAND_MEMBER_ACCESS
@@7:	ret
@@8:	push	ss
	pop	es
	mov	di, KW_LBRACKET
	mov	cx, 6
	repne scasw
	je	@@9
	jmp	EXPR_TERM
@@9:	add	si, 2
	mov	bx, 5
	sub	bx, cx
	shl	bx, 1
	jmp	word ptr [bx+MEMBER_CHAIN_HANDLERS]

; OP_BRACKET: MASM's "[...]", as a term or after one (MEMBER_CHAIN_HANDLERS, from
; EXPR_MEMBER_CHAIN, which adds it to the term before it with EXPR_ADD): the expression up to "]"
; (PARSE_EXPR_MASM; "Need expression", "Need right square bracket"; "Expression too complex" past
; EXPR_STACK_LIMIT), then OPERAND_MARK_BRACKETED.
OP_BRACKET:	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]
	jb	MASM_EXPR_TOO_COMPLEX
	call	PARSE_EXPR_MASM
	je	@@10
	call	ERROR_NEED_EXPRESSION
@@10:	call	NEXT_TOKEN
	jne	@@11
	cmp	ax, word ptr ds:[KW_RBRACKET]
	jne	@@11
	add	si, 2
	jmp	short @@12
@@11:	call	ERROR_NEED_BRACKET
@@12:	jmp	OPERAND_MARK_BRACKETED
; MASM_EXPR_TOO_COMPLEX: "Expression too complex" (error E_EXPRESSION_TOO_COMPLEX), when the MASM
; expression parser would run past EXPR_STACK_LIMIT.
MASM_EXPR_TOO_COMPLEX	label	near
@@13:	mov	cx, E_EXPRESSION_TOO_COMPLEX+ERRF_FATAL
	jmp	ERROR_REPORT
; OP_PAREN: MASM's "(...)", as a term or after one (as OP_BRACKET): the expression up to ")"
; (PARSE_EXPR_MASM; "Need expression", "Need right parenthesis"; "Expression too complex" past
; EXPR_STACK_LIMIT); zero flag.
OP_PAREN	label	near
	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]
	jb	MASM_EXPR_TOO_COMPLEX
	call	PARSE_EXPR_MASM
	je	@@14
	call	ERROR_NEED_EXPRESSION
@@14:	call	NEXT_TOKEN
	jne	@@15
	cmp	ax, word ptr ds:[KW_RPAREN]
	jne	@@15
	add	si, 2
	jmp	short @@16
@@15:	call	ERROR_NEED_PAREN
@@16:	xor	al, al
	ret

; OP_LENGTH: the operator LENGTH.
OP_LENGTH:	call	NEXT_TOKEN
	jne	TERM_RETRY_SYMBOL_OP
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL_OP
	add	si, 2
	jmp	EVAL_LENGTH
; TERM_RETRY_SYMBOL_OP: LENGTH, WIDTH, SIZE ... with no name after them: the operator keyword itself
; taken as the term (TERM_SYMBOL).
TERM_RETRY_SYMBOL_OP:	sub	si, 2
	call	NEXT_TOKEN
	add	si, 2
	jmp	TERM_SYMBOL

; OP_WIDTH: the operator WIDTH.
OP_WIDTH:	call	NEXT_TOKEN
	jne	TERM_RETRY_SYMBOL_OP
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL_OP
	add	si, 2
	jmp	EVAL_WIDTH

; OP_SIZE: the operator SIZE.
OP_SIZE:	call	NEXT_TOKEN
	jne	TERM_RETRY_SYMBOL_OP
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL_OP
	add	si, 2
	jmp	EVAL_SIZE	; (*1)

; OP_MASK: the operator MASK.
OP_MASK:	call	NEXT_TOKEN
	jne	TERM_RETRY_SYMBOL_OP
	mov	ax, dx
	call	NOT_A_NAME
	je	TERM_RETRY_SYMBOL_OP
	add	si, 2
	jmp	EVAL_MASK

; ERROR_NEED_EXPRESSION, ERROR_NEED_POINTER_EXPR: "Need expression" or "Need pointer expression",
; and an empty operand in its place.
ERROR_NEED_EXPRESSION:	mov	cx, E_NEED_EXPRESSION
	call	PARSE_ERROR
	push	ax
	push	di
	call	NEW_OPERAND
	pop	di
	pop	ax
	ret
ERROR_NEED_POINTER_EXPR:	mov	cx, E_NEED_POINTER_EXPRESSION
	call	PARSE_ERROR
	push	ax
	push	di
	call	NEW_MEMORY_OPERAND
	pop	di
	pop	ax
	ret

; ERROR_NEED_BRACKET, ERROR_NEED_PAREN: "Need right square bracket", "Need right parenthesis"
; (quietly failing an expression parsed on trial).
ERROR_NEED_BRACKET:	mov	cx, E_NEED_RIGHT_SQUARE_BRACKET
	jmp	short PARSE_ERROR
ERROR_NEED_PAREN:	mov	cx, E_NEED_RIGHT_PARENTHESIS

; PARSE_ERROR: the expression error CX: reported, or (in a trial parse, [TRIAL_PARSE_ACTIVE]) the
; parse given up back to its start.
PARSE_ERROR:	cmp	byte ptr ds:[TRIAL_PARSE_ACTIVE], 0
	jne	@@1
	jmp	ERROR_REPORT
@@1:	and	byte ptr ds:[LINE_STATUS_FLAGS], not LINEF_FORWARD_REF
	stc
	mov	sp, word ptr ds:[TRIAL_PARSE_SP]
	ret
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)

; RECORD_INIT_VALUE: a record's initial value "<...>": its fields' values packed together.
RECORD_INIT_VALUE:	call	far ptr HANDLE_ADDRESS
	call	NEXT_TOKEN
	jne	@@1
	cmp	ax, word ptr ds:[SYM_LT]
	je	@@2
@@1:	ret
@@2:	add	si, 2
	push	word ptr ds:[INIT_TOKEN_POS]
	mov	word ptr ds:[INIT_TOKEN_POS], si
	mov	si, offset INIT_NEXT_FIELD
	call	RECORD_DEFAULT_VALUE
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	pop	word ptr ds:[INIT_TOKEN_POS]
	push	ax
	push	dx
	call	NEXT_TOKEN
	jne	@@4
	cmp	ax, word ptr ds:[SYM_GT]
	jne	@@5
	add	si, 2
	xor	al, al
@@3:	pop	dx
	pop	ax
	ret
@@4:	mov	cx, E_NEED_RIGHT_ANGLE_BRACKET
	jmp	short @@6
@@5:	mov	cx, E_TOO_MANY_INITIAL_VALUES
@@6:	call	ERROR_REPORT
	xor	al, al
	jmp	@@3
; STRUC_OR_RECORD_DATA: a data definition whose directive is the structure or record name AX,
; without a name (DX zero), like DIR_DB.
STRUC_OR_RECORD_DATA:	xor	dx, dx
; NAMED_STRUC_OR_RECORD_DATA: the same with the name DX, like NAMED_DB: a record (IS_RECORD) by its
; type code and debug type (RECORD_TYPE_INFO's BL and BP), a structure as size code 0Ah (error
; E_NOT_ALLOWED_IN_STRUCTURE for the structure being defined), each with its value handlers, then
; DEFINE_DATA.
NAMED_STRUC_OR_RECORD_DATA:	mov	word ptr ds:[DATA_TYPE_SYMBOL], ax
	mov	word ptr ds:[INIT_STRUC_TYPE], ax
	push	ax
	call	DIRECTIVE_START
	pop	bx
	jne	@@2
	call	XREF_NOTE_USE
	mov	ax, bx
	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], offset NEXT_TOKEN
	call	IS_RECORD
	je	@@3
	cmp	ax, word ptr ds:[CURRENT_STRUCTURE]
	jne	@@1
	and	ax, ax
	je	@@1
	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT
@@1:	mov	word ptr ds:[DATA_VALUE_HANDLER], offset STRUC_VALUE_ITEM
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset STRUC_RESERVE_ITEM
	mov	word ptr ds:[DATA_DEBUG_TYPE_INDEX], 0
	mov	al, 0Ah
	jmp	DEFINE_DATA
@@2:	jmp	SKIP_REST_OF_LINE
@@3:	mov	word ptr ds:[DATA_TYPE_SYMBOL], 0
	call	far ptr HANDLE_ADDRESS
	push	dx
	call	RECORD_TYPE_INFO
	pop	dx
	mov	word ptr ds:[DATA_DEBUG_TYPE_INDEX], bp
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset RECORD_VALUE_ITEM
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset DATA_RESERVE_ITEM
	mov	al, bl
	and	al, 0Fh
	jmp	short DEFINE_DATA

; DIR_DB: the DB directive.
DIR_DB:	xor	dx, dx

; NAMED_DB: name DB.
NAMED_DB:	mov	al, 1
	jmp	short DATA_DIRECTIVE

; DIR_DW: the DW directive.
DIR_DW:	xor	dx, dx

; NAMED_DW: name DW.
NAMED_DW:	mov	al, 2
	jmp	short DATA_DIRECTIVE

; DIR_DD: the DD directive.
DIR_DD:	xor	dx, dx

; NAMED_DD: name DD.
NAMED_DD:	mov	al, 3
	jmp	short DEFINE_DATA_REAL

; DIR_DQ: the DQ directive.
DIR_DQ:	xor	dx, dx

; NAMED_DQ: name DQ.
NAMED_DQ:	mov	al, 4
	jmp	short DEFINE_DATA_REAL

; DIR_DP: the DP and DF directives.
DIR_DP:	xor	dx, dx

; NAMED_DP: name DP and name DF.
NAMED_DP:	mov	al, 5
	jmp	short DATA_DIRECTIVE

; DIR_DT: the DT directive.
DIR_DT:	xor	dx, dx

; NAMED_DT: name DT.
NAMED_DT:	mov	al, 6
	jmp	short DEFINE_DATA_REAL

; DATA_DIRECTIVE: the common start of DB, DW and DP/DF (AL 1, 2, 5; DD, DQ and DT go through
; DEFINE_DATA_REAL): plain data (DATA_TYPE_SYMBOL and DATA_DEBUG_TYPE_INDEX 0), the item handlers
; set (first token NEXT_TOKEN, value DATA_VALUE_ITEM, "?" DATA_RESERVE_ITEM), then DEFINE_DATA.
DATA_DIRECTIVE:	xor	cx, cx
	mov	word ptr ds:[DATA_TYPE_SYMBOL], cx
	mov	word ptr ds:[DATA_DEBUG_TYPE_INDEX], cx
	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], offset NEXT_TOKEN
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset DATA_VALUE_ITEM
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset DATA_RESERVE_ITEM
	jmp	short DEFINE_DATA

; DEFINE_DATA_REAL: the common start of DD, DQ and DT (AL 3, 4, 6), whose values may be real
; numbers: as DATA_DIRECTIVE, but the first token of each item comes from DATA_REAL_FIRST_TOKEN
; (NEXT_TOKEN in Ideal mode, else NEXT_TOKEN_REAL, the lexer with LEXF_REAL), and in MASM mode
; without a name the statement is first tokenized again (RESTART_STATEMENT); then DEFINE_DATA.
DEFINE_DATA_REAL:	xor	cx, cx
	mov	word ptr ds:[DATA_TYPE_SYMBOL], cx
	mov	word ptr ds:[DATA_DEBUG_TYPE_INDEX], cx
	and	dx, dx
	jne	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	push	ax
	call	RESTART_STATEMENT
	pop	ax
@@1:	mov	word ptr ds:[DATA_FIRST_TOKEN_HANDLER], offset DATA_REAL_FIRST_TOKEN
	mov	word ptr ds:[DATA_VALUE_HANDLER], offset DATA_VALUE_ITEM
	mov	word ptr ds:[DATA_UNINIT_HANDLER], offset DATA_RESERVE_ITEM

; DEFINE_DATA: a data definition, DB to DT or a structure or record (AL the size code, 0Ah for a
; structure; kept with 20h in DATA_TYPE_CODE; DX the name symbol or 0; the item handlers already
; set): outside a structure the name (CHECK_LABEL_NAME) is given the current location
; (DEFINE_HERE), the items are parsed (DEFINE_DATA_ITEMS), the name's type set
; (SET_SYMBOL_SIZE_LENGTH) and the data's debug type noted (DATA_ITEM_DEBUG_TYPE,
; NOTE_LABEL_DEFINED); without a valid name only the items. Inside a structure the name is added
; as a member (ADD_STRUC_MEMBER; DEFINE_STRUC_MEMBER in MASM mode) and the items are held in a DUP
; block of count 1 (NOTE_DUP_START, NOTE_DUP_END), then END_DATA_STRUCTURE, the local symbol
; record (NOTE_DATA_DEBUG) and "Illegal forward reference" (2Dh) when the line had a forward
; reference (LINEF_FORWARD_REF).
DEFINE_DATA:	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_HAS_CODE
	or	al, 20h
	mov	byte ptr ds:[DATA_TYPE_CODE], al
	and	dx, dx
	je	@@1
	call	NAME_SYMBOL
@@1:	mov	word ptr ds:[DATA_NAME_SYMBOL], dx
	call	DIRECTIVE_START
	jne	@@4
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	@@5
	cmp	word ptr ds:[DATA_NAME_SYMBOL], 0
	je	@@3
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[DATA_TYPE_SYMBOL]
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	call	CHECK_LABEL_NAME
	jne	@@2
	call	DEFINE_HERE
	push	word ptr ds:[LOCATION_COUNTER]
	push	word ptr ds:[LOCATION_COUNTER+2]
	call	@@8
	call	DATA_ITEM_DEBUG_TYPE
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	pop	dx
	pop	ax
	call	NOTE_LABEL_DEFINED
	jmp	END_OF_STATEMENT
@@2:	mov	word ptr ds:[DATA_NAME_SYMBOL], 0
@@3:	call	@@8
	jmp	END_OF_STATEMENT
@@4:	jmp	SKIP_REST_OF_LINE
@@5:	cmp	word ptr ds:[DATA_NAME_SYMBOL], 0
	je	@@6
	mov	ax, word ptr ds:[CURRENT_STRUCTURE]
	call	far ptr HANDLE_ADDRESS
	mov	dx, word ptr ds:[DATA_TYPE_SYMBOL]
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	call	ADD_STRUC_MEMBER
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@6
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	CHECK_STRUC_MEMBER_NAME
	jne	@@6
	call	XREF_DEF_IF_LISTING
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	mov	cx, word ptr ds:[DATA_TYPE_SYMBOL]
	call	DEFINE_STRUC_MEMBER
@@6:	push	word ptr ds:[LOCATION_COUNTER]
	push	word ptr ds:[LOCATION_COUNTER+2]
	mov	ax, 1
	xor	cx, cx
	call	NOTE_DUP_START
	call	@@8
	call	NOTE_DUP_END
	call	END_DATA_STRUCTURE
	call	DATA_ITEM_DEBUG_TYPE
	mov	cx, word ptr ds:[DATA_NAME_SYMBOL]
	pop	dx
	pop	ax
	call	NOTE_DATA_DEBUG
	mov	al, byte ptr ds:[LINE_STATUS_FLAGS]
	test	al, LINEF_FORWARD_REF
	je	@@7
	and	byte ptr ds:[LINE_STATUS_FLAGS], not LINEF_FORWARD_REF
	mov	cx, E_ILLEGAL_FORWARD_REFERENCE
	call	ERROR_REPORT
@@7:	jmp	END_OF_STATEMENT
@@8:	call	DEFINE_DATA_ITEMS
	mov	ax, word ptr ds:[DATA_NAME_SYMBOL]
	and	ax, ax
	je	@@9
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[DATA_ITEM_COUNT]
	mov	dx, word ptr ds:[DATA_ITEM_COUNT+2]
	mov	cx, word ptr ds:[DUP_REPEAT_COUNT]
	mov	di, word ptr ds:[DUP_REPEAT_COUNT+2]
	jmp	SET_SYMBOL_SIZE_LENGTH
@@9:	ret
; DEFINE_DATA_ITEMS: a data definition's comma-separated items, each through
; DATA_FIRST_TOKEN_HANDLER ("?" or a value), the item and DUP counts and pointer target saved around
; the list.
DEFINE_DATA_ITEMS:	call	@@3
	push	word ptr ds:[DATA_ITEM_COUNT]
	push	word ptr ds:[DATA_ITEM_COUNT+2]
	push	word ptr ds:[DUP_REPEAT_COUNT]
	push	word ptr ds:[DUP_REPEAT_COUNT+2]
	push	word ptr ds:[DATA_PTR_TARGET_CODE]
	push	word ptr ds:[DATA_PTR_TARGET]
@@1:	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@2
	add	si, 2
	call	@@3
	jmp	@@1
@@2:	xor	al, al
	pop	word ptr ds:[DATA_PTR_TARGET]
	pop	word ptr ds:[DATA_PTR_TARGET_CODE]
	pop	word ptr ds:[DUP_REPEAT_COUNT+2]
	pop	word ptr ds:[DUP_REPEAT_COUNT]
	pop	word ptr ds:[DATA_ITEM_COUNT+2]
	pop	word ptr ds:[DATA_ITEM_COUNT]
	ret
@@3:	call	word ptr ds:[DATA_FIRST_TOKEN_HANDLER]
	jne	ERROR_DATA_ITEM
	cmp	ax, word ptr ds:[SYM_QUESTION]
	jne	DATA_ITEM_VALUE
	add	si, 2
	call	NEXT_TOKEN
	jne	DATA_ITEM_UNINIT
	cmp	ax, word ptr ds:[KW_COMMA]
	je	DATA_ITEM_UNINIT
	cmp	ax, word ptr ds:[KW_RPAREN]
	jne	DATA_ITEM_BACK

; DATA_ITEM_UNINIT, ERROR_DATA_ITEM, DATA_ITEM_BACK, DATA_ITEM_VALUE, DATA_ITEM_DONE: the end of one
; item of DEFINE_DATA_ITEMS. DATA_ITEM_UNINIT: an uninitialized item ("?" alone before ",", ")" or
; the end, or a value that does not parse): the "?" handler (DATA_UNINIT_HANDLER,
; DATA_UNINIT_HANDLER), pointer kind 0, then DATA_ITEM_DONE. ERROR_DATA_ITEM: no first token:
; "Missing operand - trailing ? assumed" (E_MISSING_OPERAND), then as "?". DATA_ITEM_BACK: a "?"
; followed by more is backed up over and taken as a value. DATA_ITEM_VALUE: the value through
; DATA_VALUE_HANDLER, as "?" when it fails (NZ). DATA_ITEM_DONE (also the value handlers' end): the
; item's count AX:CX kept in DATA_ITEM_COUNT, then DATA_DUP_COUNT.
DATA_ITEM_UNINIT:	call	word ptr ds:[DATA_UNINIT_HANDLER]
	mov	byte ptr ds:[DATA_VALUE_KIND], 0
	jmp	short DATA_ITEM_DONE
ERROR_DATA_ITEM:	mov	cx, E_MISSING_OPERAND+ERRF_WARNING
	call	ERROR_REPORT
	jmp	DATA_ITEM_UNINIT
DATA_ITEM_BACK:	sub	si, 2
DATA_ITEM_VALUE:	call	word ptr ds:[DATA_VALUE_HANDLER]
	jne	DATA_ITEM_UNINIT
	ret
DATA_ITEM_DONE:	mov	word ptr ds:[DATA_ITEM_COUNT], ax
	mov	word ptr ds:[DATA_ITEM_COUNT+2], cx

; DATA_DUP_COUNT: DUP_REPEAT_COUNT reset to 1 (an item that is not a DUP); PARSE_DUP sets the
; count before DUP.
DATA_DUP_COUNT:	mov	word ptr ds:[DUP_REPEAT_COUNT], 1
	mov	word ptr ds:[DUP_REPEAT_COUNT+2], 0
	ret
; PARSE_DUP: "count DUP (items)" with the DUP word current: the count (OPERAND_COUNT) kept in
; DUP_REPEAT_COUNT, the item list in parentheses (DEFINE_DATA_ITEMS, nesting) between NOTE_DUP_START
; and NOTE_DUP_END; error E_EXPRESSION_TOO_COMPLEX when nesting reaches EXPR_STACK_LIMIT, 5 with no
; "(", 0 with no ")".
PARSE_DUP:	cmp	sp, word ptr ds:[EXPR_STACK_LIMIT]
	jb	@@1
	add	si, 2
	call	OPERAND_COUNT
	mov	word ptr ds:[DUP_REPEAT_COUNT], ax
	mov	word ptr ds:[DUP_REPEAT_COUNT+2], cx
	call	NOTE_DUP_START
	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_LPAREN]
	jne	@@2
	add	si, 2
	jmp	short @@3
@@1:	mov	cx, E_EXPRESSION_TOO_COMPLEX+ERRF_FATAL
	jmp	ERROR_REPORT
@@2:	mov	cx, E_NEED_LEFT_PARENTHESIS
	call	ERROR_REPORT
@@3:	push	word ptr ds:[DUP_REPEAT_COUNT]
	push	word ptr ds:[DUP_REPEAT_COUNT+2]
	call	DEFINE_DATA_ITEMS
	pop	word ptr ds:[DUP_REPEAT_COUNT+2]
	pop	word ptr ds:[DUP_REPEAT_COUNT]
	call	NEXT_TOKEN
	jne	@@4
	cmp	ax, word ptr ds:[KW_RPAREN]
	jne	@@4
	add	si, 2
	jmp	short @@5
@@4:	mov	cx, E_NEED_RIGHT_PARENTHESIS
	call	ERROR_REPORT
@@5:	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr ds:[DATA_ITEM_COUNT], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr ds:[DATA_ITEM_COUNT+2], ax
	call	NOTE_DUP_END
	xor	al, al
	ret

; DATA_ITEM_DEBUG_TYPE: after a data definition's items, BX = the debug type index of its data:
; through DATA_VALUE_HANDLERS by the pointer kind DATA_VALUE_KIND (DATA_VALUE_KIND;
; DATA_DEBUG_TYPE . DATA_DEBUG_FAR32_PTR), then an array type of it (DATA_ARRAY_TYPE,
; NOTE_ARRAY_TYPE) when the DUP count is not 1, or for DB when DATA_ITEM_COUNT is not 1 (a string).
; It parses no value.
DATA_ITEM_DEBUG_TYPE:	mov	bl, byte ptr ds:[DATA_VALUE_KIND]
	xor	bh, bh
	shl	bx, 1
	call	word ptr [bx+DATA_VALUE_HANDLERS]
	mov	ax, word ptr ds:[DUP_REPEAT_COUNT]
	mov	dx, word ptr ds:[DUP_REPEAT_COUNT+2]
	cmp	ax, 1
	jne	DATA_ARRAY_TYPE
	and	dx, dx
	jne	DATA_ARRAY_TYPE
	cmp	byte ptr ds:[DATA_TYPE_CODE], KIND_LABEL+TC_BYTE
	je	@@1
	ret
@@1:	cmp	word ptr ds:[DATA_ITEM_COUNT], 1
	jne	DATA_ARRAY_TYPE
	cmp	word ptr ds:[DATA_ITEM_COUNT+2], 0
	jne	DATA_ARRAY_TYPE

; DATA_ITEM_DEBUG_TYPE_RET: return: a jump island placed after DATA_ITEM_DEBUG_TYPE.
DATA_ITEM_DEBUG_TYPE_RET:	ret

; DATA_ARRAY_TYPE: a DUP's array type for the debug information.
DATA_ARRAY_TYPE:	mov	bp, word ptr ds:[DATA_ITEM_COUNT]
	mov	cx, word ptr ds:[DATA_ITEM_COUNT+2]
	jmp	NOTE_ARRAY_TYPE

; DATA_DEBUG_TYPE, DATA_DEBUG_NEAR_PTR, DATA_DEBUG_FAR_PTR, DATA_DEBUG_NEAR32_PTR,
; DATA_DEBUG_FAR32_PTR: DATA_ITEM_DEBUG_TYPE's table at DATA_VALUE_HANDLERS: BX = the data's debug
; type, by its pointer kind (DATA_DEBUG_TYPE: DATA_DEBUG_TYPE_INDEX when already known, else
; DEBUG_TYPE of DATA_TYPE_CODE and DATA_TYPE_SYMBOL; the others a pointer type to
; DATA_PTR_TARGET_CODE and DATA_PTR_TARGET). After them come the item handlers the data directives
; store: DATA_REAL_FIRST_TOKEN (DD, DQ, DT: an item's first token, NEXT_TOKEN in Ideal mode, else
; NEXT_TOKEN_REAL); DATA_RESERVE_ITEM (the "?" of plain data and of a record: DATA_RESERVE_HANDLERS
; by DATA_TYPE_CODE); STRUC_RESERVE_ITEM (a structure's "?": its size reserved as a DUP);
; DATA_VALUE_ITEM (a plain value, parsed with MODEF_P8087
; set: "count DUP" to PARSE_DUP, else DATA_ITEM_HANDLERS by DATA_TYPE_CODE, with "Directive ignored
; in Turbo Pascal model" (E_IGNORED_IN_TPASCAL) in the segment named DATA outside a structure under
; RSF_TPASCAL when WARNF_TPI is on); RECORD_VALUE_ITEM (a record's value:
; "<...>" through RECORD_DEFAULT_VALUE with INIT_NEXT_FIELD, then emitted as DATA_VALUE_ITEM emits a
; value ("Too many initial values" (52h), "Need right angle bracket" (9)), or an expression before
; DUP; else "Need angle brackets for structure fill" (4Dh)); STRUC_VALUE_ITEM (a structure's value:
; "<...>" through FOR_EACH_MEMBER with MEMBER_INIT_ROUTINES from the location counter (kept in
; DUP_REPEAT_COUNT), then STRUC_FILL_GAP to its size (52h, 9 as for a record); without "<" as
; RECORD_VALUE_ITEM without "<").
DATA_DEBUG_TYPE:	mov	bx, word ptr ds:[DATA_DEBUG_TYPE_INDEX]
	and	bx, bx
	jne	DATA_ITEM_DEBUG_TYPE_RET
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	mov	ax, word ptr ds:[DATA_TYPE_SYMBOL]
	jmp	DEBUG_TYPE
DATA_DEBUG_NEAR_PTR:	mov	bl, byte ptr ds:[DATA_PTR_TARGET_CODE]
	mov	ax, word ptr ds:[DATA_PTR_TARGET]
	jmp	DEBUG_NEAR_PTR_TYPE
DATA_DEBUG_FAR_PTR:	mov	bl, byte ptr ds:[DATA_PTR_TARGET_CODE]
	mov	ax, word ptr ds:[DATA_PTR_TARGET]
	jmp	DEBUG_FAR_PTR_TYPE
DATA_DEBUG_NEAR32_PTR:	mov	bl, byte ptr ds:[DATA_PTR_TARGET_CODE]
	mov	ax, word ptr ds:[DATA_PTR_TARGET]
	jmp	DEBUG_NEAR32_PTR_TYPE
DATA_DEBUG_FAR32_PTR:	mov	bl, byte ptr ds:[DATA_PTR_TARGET_CODE]
	mov	ax, word ptr ds:[DATA_PTR_TARGET]
	jmp	DEBUG_FAR32_PTR_TYPE
DATA_REAL_FIRST_TOKEN	label	near	; DATA_FIRST_TOKEN_HANDLER of DD, DQ, DT (see the comment at DATA_DEBUG_TYPE)
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL	; (*1)
	je	@@1
	jmp	NEXT_TOKEN
@@1:	call	NEXT_TOKEN_REAL
	jne	@@5
	push	si
	push	ax
@@2:	and	ah, ah
	jne	@@3
	call	NEXT_TOKEN_REAL
	jne	@@4
	add	si, 2
	jmp	@@2
@@3:	xor	al, al
@@4:	pop	ax
	pop	si
@@5:	ret
DATA_RESERVE_ITEM	label	near	; DATA_UNINIT_HANDLER of plain data and records (see the comment at DATA_DEBUG_TYPE)
	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	sub	bl, 21h
	xor	bh, bh
	shl	bx, 1
	jmp	word ptr [bx+DATA_RESERVE_HANDLERS]
STRUC_RESERVE_ITEM	label	near	; DATA_UNINIT_HANDLER of a structure (see the comment at DATA_DEBUG_TYPE)
	mov	ax, word ptr ds:[INIT_STRUC_TYPE]
	call	far ptr HANDLE_ADDRESS
	call	STRUC_DATA_ITEM
	call	STRUCTURE_SIZE
	mov	cx, dx
	push	ax
	push	cx
	call	NOTE_DUP_START
	mov	ax, 1
	call	RESERVE_BYTES
	call	NOTE_DUP_END
	pop	cx
	pop	ax
	ret
DATA_VALUE_ITEM	label	near	; DATA_VALUE_HANDLER of plain data (see the comment at DATA_DEBUG_TYPE)
	push	word ptr ds:[MODE_FLAGS]
	or	word ptr ds:[MODE_FLAGS], MODEF_P386
	call	PARSE_OPERAND_RAW
	pop	word ptr ds:[MODE_FLAGS]
	jne	@@8
	call	NEXT_TOKEN
	jne	@@6
	cmp	ax, word ptr ds:[KW_DUP]
	je	@@10
@@6:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	@@9
@@7:	mov	bl, byte ptr ds:[DATA_TYPE_CODE]
	sub	bl, 21h
	xor	bh, bh
	shl	bx, 1
	call	word ptr [bx+DATA_ITEM_HANDLERS]
	xor	cx, cx
	mov	word ptr ds:[DATA_PTR_TARGET_CODE], bx
	mov	word ptr ds:[DATA_PTR_TARGET], di
	jmp	DATA_ITEM_DONE
@@8:	ret
@@9:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	@@7
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	cmp	ax, word ptr ds:[SYM_DATA_CLASS]
	jne	@@7
	test	word ptr ds:[WARNING_FLAGS], WARNF_TPI
	je	@@7
	mov	cx, E_IGNORED_IN_TPASCAL+ERRF_WARNING
	call	ERROR_REPORT
	jmp	@@7
@@10:	jmp	PARSE_DUP
RECORD_VALUE_ITEM	label	near	; DATA_VALUE_HANDLER of a record (see the comment at DATA_DEBUG_TYPE)
	mov	byte ptr ds:[DATA_VALUE_KIND], 0
	call	NEXT_TOKEN
	jne	@@12
	cmp	ax, word ptr ds:[SYM_LT]
	jne	@@16
	add	si, 2
	mov	word ptr ds:[INIT_TOKEN_POS], si
	mov	si, offset INIT_NEXT_FIELD
	mov	ax, word ptr ds:[INIT_STRUC_TYPE]
	call	far ptr HANDLE_ADDRESS
	call	RECORD_DEFAULT_VALUE
	call	NEW_OPERAND_AX_DX
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jne	@@14
	cmp	ax, word ptr ds:[SYM_GT]
	jne	@@13
	add	si, 2
@@11:	call	@@6
	xor	al, al
@@12:	ret
@@13:	mov	cx, E_TOO_MANY_INITIAL_VALUES
	jmp	short @@15
@@14:	mov	cx, E_NEED_RIGHT_ANGLE_BRACKET
@@15:	call	ERROR_REPORT
	jmp	@@11
@@16:	call	PARSE_OPERAND_RAW
	jne	@@12
	call	NEXT_TOKEN
	jne	@@17
	cmp	ax, word ptr ds:[KW_DUP]
	jne	@@17
	jmp	PARSE_DUP
@@17:	mov	cx, E_NEED_ANGLE_BRACKETS
	call	ERROR_REPORT
	xor	ax, ax
	xor	cx, cx
	jmp	DATA_ITEM_DONE
STRUC_VALUE_ITEM	label	near	; DATA_VALUE_HANDLER of a structure (see the comment at DATA_DEBUG_TYPE)
	mov	byte ptr ds:[DATA_VALUE_KIND], 0
	call	NEXT_TOKEN
	jne	@@21
	cmp	ax, word ptr ds:[SYM_LT]
	jne	@@16
	add	si, 2
	mov	word ptr ds:[INIT_TOKEN_POS], si
	mov	ax, word ptr ds:[INIT_STRUC_TYPE]
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr ds:[DUP_REPEAT_COUNT], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr ds:[DUP_REPEAT_COUNT+2], ax
	call	CLEAR_EMITTED
	call	STRUC_DATA_ITEM
	mov	si, MEMBER_INIT_ROUTINES
	call	far ptr HANDLE_ADDRESS
	call	FOR_EACH_MEMBER
	mov	word ptr ds:[DATA_ITEM_COUNT], ax
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx
	call	STRUC_FILL_GAP
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jne	@@19
	cmp	ax, word ptr ds:[SYM_GT]
	jne	@@18
	add	si, 2
	xor	al, al
	jmp	DATA_DUP_COUNT
@@18:	mov	cx, E_TOO_MANY_INITIAL_VALUES
	jmp	short @@20
@@19:	mov	cx, E_NEED_RIGHT_ANGLE_BRACKET
@@20:	call	ERROR_REPORT
	xor	al, al
	jmp	DATA_DUP_COUNT
@@21:	ret

; INIT_NEXT_FIELD, INIT_SKIP_COMMA, INIT_FIELD_DONE: RECORD_DEFAULT_VALUE's routine (in SI,
; from RECORD_INIT_VALUE and the record value handler) for one field of a record's
; "<...>" initializer at INIT_TOKEN_POS: AX:DX (the field's default) replaced by the value given
; (PARSE_OPERAND_RAW, OPERAND_VALUE), or kept for an empty field (","), "?", ">" or the end of the
; line; INIT_SKIP_COMMA steps past a following ","; INIT_FIELD_DONE stores the place back in
; INIT_TOKEN_POS.
INIT_NEXT_FIELD:	push	ax
	push	dx
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jne	INIT_FIELD_DONE
	cmp	ax, word ptr ds:[SYM_GT]
	je	INIT_FIELD_DONE
	cmp	ax, word ptr ds:[KW_COMMA]
	je	INIT_FIELD_POP
	cmp	ax, word ptr ds:[SYM_QUESTION]
	je	INIT_SKIP_TOKEN
	call	PARSE_OPERAND_RAW
	jne	INIT_FIELD_DONE
	call	OPERAND_VALUE
	mov	dx, cx
	pop	cx
	pop	cx
INIT_SKIP_COMMA:	push	ax
	push	dx
	call	NEXT_TOKEN
	jne	INIT_FIELD_DONE
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	INIT_FIELD_DONE
	add	si, 2
INIT_FIELD_DONE:	pop	dx
	pop	ax
	mov	word ptr ds:[INIT_TOKEN_POS], si
	ret

; INIT_SKIP_TOKEN, INIT_FIELD_POP: INIT_NEXT_FIELD's "?" (INIT_SKIP_TOKEN steps over it) or empty
; field (","): the field's default AX:DX it saved is popped back unchanged, then INIT_SKIP_COMMA.
INIT_SKIP_TOKEN:	add	si, 2
INIT_FIELD_POP:	pop	dx
	pop	ax
	jmp	INIT_SKIP_COMMA

; STRUC_FILL_GAP, FILL_TO_ITEM_COUNT: in a structure instance, the bytes from the location counter
; up to a member reserved as a DUP of single bytes (NOTE_DUP_START, RESERVE_BYTES, NOTE_DUP_END;
; nothing when already there): STRUC_FILL_GAP up to the instance start (DUP_REPEAT_COUNT) plus the
; offset AX:DX; FILL_TO_ITEM_COUNT up to DATA_ITEM_COUNT, ES kept, zero flag when done, and "One
; non-null field allowed per union expansion" (4Fh) with NZ when the location counter is already
; past it.
STRUC_FILL_GAP:	add	ax, word ptr ds:[DUP_REPEAT_COUNT]
	add	dx, word ptr ds:[DUP_REPEAT_COUNT+2]
	sub	ax, word ptr ds:[LOCATION_COUNTER]
	sbb	dx, word ptr ds:[LOCATION_COUNTER+2]
	mov	cx, ax
	or	cx, dx
	jne	@@1
	ret
@@1:	mov	cx, dx
	call	NOTE_DUP_START
	mov	ax, 1
	call	RESERVE_BYTES
	jmp	NOTE_DUP_END
FILL_TO_ITEM_COUNT:	mov	ax, word ptr ds:[DATA_ITEM_COUNT]
	mov	cx, word ptr ds:[DATA_ITEM_COUNT+2]
	sub	ax, word ptr ds:[LOCATION_COUNTER]
	sbb	cx, word ptr ds:[LOCATION_COUNTER+2]
	jb	@@2
	mov	bx, ax
	or	bx, cx
	jne	@@1
	ret
@@1:	push	es
	push	bp
	call	NOTE_DUP_START
	mov	ax, 1
	call	RESERVE_BYTES
	call	NOTE_DUP_END
	pop	bp
	pop	es
	xor	al, al
	ret
@@2:	mov	cx, E_ONE_FIELD_PER_UNION
	call	ERROR_REPORT
	xor	al, al
	dec	al
	ret

; NEED_EXPRESSION: the value at INIT_TOKEN_POS parsed (PARSE_OPERAND_RAW) and INIT_TOKEN_POS moved
; past it; when there is none, "Need expression" (2) and an empty operand (NEW_OPERAND). AX and CX
; kept.
NEED_EXPRESSION:	push	ax
	push	cx
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	PARSE_OPERAND_RAW
	mov	word ptr ds:[INIT_TOKEN_POS], si
	je	@@1
	mov	cx, E_NEED_EXPRESSION
	call	ERROR_REPORT
	call	NEW_OPERAND
@@1:	pop	cx
	pop	ax
	ret

; STOP_MEMBER_WALK: a FOR_EACH_MEMBER routine that stops the walk (carry).
STOP_MEMBER_WALK:	stc
	ret

; INIT_UNION_DEFAULT: the MEMBER_INIT_ROUTINES table's entry for a nested data list (kind 1; see
; INIT_DUP_BLOCK below), at its offset BX:DX from the instance start (kept in DATA_ITEM_COUNT),
; taking the next item at INIT_TOKEN_POS: none ("," ">" or the end): its defaults when it holds data
; ( MEMBER_DATA_ROUTINES; then MEMBER_EMIT_ROUTINES after FILL_TO_ITEM_COUNT, or
; NESTED_SKIP_ROUTINES passing it over when that fails); "?": nothing; else a "<...>" (4Dh when the
; "<" is missing) whose items go through MEMBER_INIT_ROUTINES again (or are passed over with
; NESTED_SKIP_ROUTINES when FILL_TO_ITEM_COUNT fails), then its ">" (52h, or 9 at the end); a
; following "," skipped, carry clear.
INIT_UNION_DEFAULT:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]
	mov	word ptr ds:[DATA_ITEM_COUNT], bx
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jne	@@10
	cmp	ax, word ptr ds:[SYM_GT]
	je	@@10
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@10
	cmp	ax, word ptr ds:[SYM_QUESTION]
	je	@@9
	cmp	ax, word ptr ds:[SYM_LT]
	jne	@@2
	add	si, 2
	mov	word ptr ds:[INIT_TOKEN_POS], si
	jmp	short @@3
@@2:	mov	cx, E_NEED_ANGLE_BRACKETS
	call	ERROR_REPORT
@@3:	call	FILL_TO_ITEM_COUNT
	jne	@@4
	mov	si, MEMBER_INIT_ROUTINES
	call	FOR_EACH_MEMBER
	call	STRUC_FILL_GAP
	jmp	short @@5
@@4:	mov	si, NESTED_SKIP_ROUTINES
	call	FOR_EACH_MEMBER
@@5:	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jne	@@7
	cmp	ax, word ptr ds:[SYM_GT]
	jne	@@6
	add	si, 2
	jmp	short @@13
@@6:	mov	cx, E_TOO_MANY_INITIAL_VALUES
	jmp	short @@8
@@7:	mov	cx, E_NEED_RIGHT_ANGLE_BRACKET
@@8:	call	ERROR_REPORT
	jmp	short @@13
@@9:	add	si, 2
	jmp	short @@13
@@10:	push	es
	push	bp
	mov	si, MEMBER_DATA_ROUTINES
	call	FOR_EACH_MEMBER
	pop	bp
	pop	es
	jae	@@12
	call	FILL_TO_ITEM_COUNT
	jne	@@11
	mov	si, MEMBER_EMIT_ROUTINES
	call	FOR_EACH_MEMBER
	call	STRUC_FILL_GAP
	jmp	short @@12
@@11:	mov	si, NESTED_SKIP_ROUTINES
	call	FOR_EACH_MEMBER
@@12:	mov	si, word ptr ds:[INIT_TOKEN_POS]
@@13:	call	NEXT_TOKEN
	jne	@@14
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@14
	add	si, 2
@@14:	mov	word ptr ds:[INIT_TOKEN_POS], si
	clc
	ret
; INIT_DUP_BLOCK, INIT_UNION_DEFAULT, INIT_COPY_VALUE, INIT_RESERVED, INIT_ADDRESS:
; MEMBER_INIT_ROUTINES, walked by FOR_EACH_MEMBER over a structure's data entries against its
; "<...>" initializer (the structure value handler at STRUC_VALUE_ITEM; INIT_UNION_DEFAULT for a
; nested list), one handler per entry kind in FOR_EACH_MEMBER's order: a DUP block (kind 2; each
; data line of a structure is one, of count 1), data bytes (3), reserved room (7), a fixup (6), a
; nested data list (1). INIT_DUP_BLOCK takes the next item at INIT_TOKEN_POS for the block at its
; offset BX:DX from the instance start (that place kept in DATA_ITEM_COUNT): none ("," ">" or the
; end): the block's defaults when it holds data (MEMBER_DATA_ROUTINES; FILL_TO_ITEM_COUNT, then
; STRUC_DEFAULT_ROUTINES); "?": nothing emitted; a value: the block's entries given it through
; MEMBER_VALUE_ROUTINES (INIT_MEMBER_COUNT and INIT_VALUE_LEFT saved and cleared; "Illegal override
; in structure" (50h) when value bytes are left over), or passed over (MEMBER_SKIP_ROUTINES) when
; the location counter is already past the block (4Fh from FILL_TO_ITEM_COUNT); then a "," skipped
; and carry clear, except when FILL_TO_ITEM_COUNT fails in the defaults case: a plain return there,
; the "," not skipped. INIT_COPY_VALUE, INIT_RESERVED and INIT_ADDRESS emit their entry's default:
; the bytes copied, room reserved, the address noted as a fixup.
INIT_DUP_BLOCK:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]
	mov	word ptr ds:[DATA_ITEM_COUNT], bx
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jne	@@18
	cmp	ax, word ptr ds:[SYM_GT]
	je	@@18
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@18
	cmp	ax, word ptr ds:[SYM_QUESTION]
	je	@@17
	call	FILL_TO_ITEM_COUNT
	jne	@@16
	push	word ptr ds:[INIT_MEMBER_COUNT]
	push	word ptr ds:[INIT_VALUE_LEFT]
	mov	word ptr ds:[INIT_MEMBER_COUNT], 0
	mov	word ptr ds:[INIT_VALUE_LEFT], 0
	mov	si, MEMBER_VALUE_ROUTINES
	call	FOR_EACH_MEMBER
	cmp	word ptr ds:[INIT_VALUE_LEFT], 0
	je	@@15
	mov	cx, E_ILLEGAL_STRUCTURE_OVERRIDE
	call	ERROR_REPORT
@@15:	pop	word ptr ds:[INIT_VALUE_LEFT]
	pop	word ptr ds:[INIT_MEMBER_COUNT]
	jmp	short @@19
@@16:	mov	si, MEMBER_SKIP_ROUTINES
	call	FOR_EACH_MEMBER
	jmp	short @@19
@@17:	add	si, 2
	jmp	short @@20
@@18:	push	es
	push	bp
	mov	si, MEMBER_DATA_ROUTINES
	call	FOR_EACH_MEMBER
	pop	bp
	pop	es
	jae	@@19
	call	FILL_TO_ITEM_COUNT
	jne	@@22
	mov	si, STRUC_DEFAULT_ROUTINES
	call	FOR_EACH_MEMBER
@@19:	mov	si, word ptr ds:[INIT_TOKEN_POS]
@@20:	call	NEXT_TOKEN
	jne	@@21
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@21
	add	si, 2
@@21:	mov	word ptr ds:[INIT_TOKEN_POS], si
	clc
@@22:	ret

; MEMBER_SIZE_DUP, MEMBER_SIZE_DATA, MEMBER_SIZE_SKIP: MEMBER_SIZE_ROUTINES (entry kinds as at
; MEMBER_INIT_ROUTINES): an entry's size added to INIT_MEMBER_SIZE: a nested DUP block's entries'
; size times its count AX:CX (MUL_32_RESULT), data bytes or reserved room CX (the carry is added to
; the low word again at MEMBER_SIZE_DATA (*1), not to the high word), a fixup nothing
; (MEMBER_SIZE_SKIP); a nested data list stops the walk (STOP_MEMBER_WALK).
MEMBER_SIZE_DUP:	push	word ptr ds:[INIT_MEMBER_SIZE]
	push	word ptr ds:[INIT_MEMBER_SIZE+2]
	push	ax
	push	cx
	xor	ax, ax
	mov	word ptr ds:[INIT_MEMBER_SIZE], ax
	mov	word ptr ds:[INIT_MEMBER_SIZE+2], ax
	mov	si, MEMBER_SIZE_ROUTINES
	call	FOR_EACH_MEMBER
	pop	di
	pop	si
	mov	bx, word ptr ds:[INIT_MEMBER_SIZE]
	mov	cx, word ptr ds:[INIT_MEMBER_SIZE+2]
	call	MUL_32_RESULT
	pop	dx
	pop	ax
	add	ax, bx
	adc	dx, cx
	mov	word ptr ds:[INIT_MEMBER_SIZE], ax
	mov	word ptr ds:[INIT_MEMBER_SIZE+2], dx
	ret
MEMBER_SIZE_DATA:	add	word ptr ds:[INIT_MEMBER_SIZE], cx
	adc	word ptr ds:[INIT_MEMBER_SIZE], 0	; (*1)
MEMBER_SIZE_SKIP:	ret

; INIT_DUP_VALUE, INIT_DATA_VALUE, INIT_ADDRESS_VALUE: MEMBER_VALUE_ROUTINES (entry kinds as at
; MEMBER_INIT_ROUTINES), walked over the entries of a DUP block given a value (INIT_DUP_BLOCK): the
; first data entry takes the value (NEED_EXPRESSION, then INIT_VALUE_HANDLERS by the entry's size
; CX, ERROR_STRUCT_OVERRIDE for a size no data item has), the entries its extra bytes cover are
; skipped (INIT_VALUE_LEFT), and the rest get their defaults (INIT_DATA_DEFAULT, EMIT_DUP_DEFAULTS;
; INIT_MEMBER_COUNT counts the entries done). INIT_DUP_VALUE, a nested DUP block: as the first entry
; only a DUP of single bytes takes the value (DATA_ITEM_DB, so a string), the rest of its count
; filled with its defaults; otherwise, or when value bytes are left over, "Illegal override in
; structure" (50h) and its defaults. INIT_ADDRESS_VALUE: a fixup noted only once the value is placed
; (INIT_MEMBER_COUNT not zero). A nested data list stops the walk.
INIT_DUP_VALUE:	cmp	word ptr ds:[INIT_VALUE_LEFT], 0
	jne	@@24
	cmp	word ptr ds:[INIT_MEMBER_COUNT], 0
	jne	@@25
	push	ax
	push	cx
	push	es
	push	bp
	xor	ax, ax
	mov	word ptr ds:[INIT_MEMBER_SIZE], ax
	mov	word ptr ds:[INIT_MEMBER_SIZE+2], ax
	mov	si, MEMBER_SIZE_ROUTINES
	call	FOR_EACH_MEMBER
	call	NEED_EXPRESSION
	cmp	word ptr ds:[INIT_MEMBER_SIZE+2], 0
	jne	@@23
	cmp	word ptr ds:[INIT_MEMBER_SIZE], 1
	jne	@@23
	call	DATA_ITEM_DB
	pop	bp
	pop	es
	mov	dx, ax
	pop	cx
	pop	ax
	sub	ax, dx
	sbb	cx, 0
	jb	@@24
	jne	@@25
	and	ax, ax
	jne	@@25
	inc	word ptr ds:[INIT_MEMBER_COUNT]
	ret
@@23:	pop	bp
	pop	es
	pop	cx
	pop	ax
@@24:	mov	word ptr ds:[INIT_VALUE_LEFT], 0
	push	cx
	mov	cx, E_ILLEGAL_STRUCTURE_OVERRIDE
	call	ERROR_REPORT
	pop	cx
@@25:	inc	word ptr ds:[INIT_MEMBER_COUNT]
	jmp	short EMIT_DUP_DEFAULTS
INIT_DATA_VALUE:	mov	ax, word ptr ds:[INIT_VALUE_LEFT]
	and	ax, ax
	jne	@@1
	cmp	word ptr ds:[INIT_MEMBER_COUNT], 0
	jne	INIT_DATA_DEFAULT
	call	NEED_EXPRESSION
	inc	word ptr ds:[INIT_MEMBER_COUNT]
	cmp	cx, 0Bh
	jae	ERROR_STRUCT_OVERRIDE
	mov	bx, cx
	shl	bx, 1
	push	cx
	call	word ptr [bx+INIT_VALUE_HANDLERS]
	pop	cx
@@1:	sub	ax, cx
	mov	word ptr ds:[INIT_VALUE_LEFT], ax
	ret

; ERROR_STRUCT_OVERRIDE: "Illegal override in structure" (50h; CX kept), then on into
; INIT_DATA_DEFAULT; INIT_VALUE_HANDLERS's entry for the sizes no data item has, also jumped to by
; INIT_DATA_VALUE for a size of 0Bh or more. Both come after NEED_EXPRESSION, so ES is the parsed
; operand by then, not the entry, and the CX bytes INIT_COPY_VALUE copies from ES:DI are not the
; entry's default bytes (inferred).
ERROR_STRUCT_OVERRIDE:	push	cx
	mov	cx, E_ILLEGAL_STRUCTURE_OVERRIDE
	call	ERROR_REPORT
	pop	cx

; INIT_DATA_DEFAULT: a data entry (bytes or reserved room) of a DUP block given a value, once the
; value has been placed (INIT_DATA_VALUE with INIT_MEMBER_COUNT not zero) or after
; ERROR_STRUCT_OVERRIDE: counted (INIT_MEMBER_COUNT), and CX bytes at ES:DI emitted
; (INIT_COPY_VALUE). From INIT_DATA_VALUE for data bytes, that is the entry's default (ES the
; entry, DI = 0Eh from FOR_EACH_MEMBER). FOR_EACH_MEMBER does not load DI for reserved room, and
; after ERROR_STRUCT_OVERRIDE ES is the parsed operand. In MASM mode a one-byte entry gets a blank
; instead (ES:DI = SS:BLANK_TEXT), so a short string is padded
; with blanks (inferred); carry clear.
INIT_DATA_DEFAULT:	inc	word ptr ds:[INIT_MEMBER_COUNT]
	cmp	cx, 1
	jne	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@2
@@1:	call	INIT_COPY_VALUE
	clc
	ret
@@2:	push	ss
	pop	es
	mov	di, BLANK_TEXT
	jmp	@@1
INIT_ADDRESS_VALUE:	cmp	word ptr ds:[INIT_MEMBER_COUNT], 0
	jne	INIT_ADDRESS
	ret

; EMIT_DUP_DEFAULTS, EMIT_STRUC_MEMBER, EMIT_UNION_MEMBER: entries emitted with their defaults only
; (no initializer is read). The table at STRUC_DEFAULT_ROUTINES (kinds as at MEMBER_INIT_ROUTINES:
; EMIT_DUP_DEFAULTS, INIT_COPY_VALUE, INIT_RESERVED, INIT_ADDRESS, STOP_MEMBER_WALK) emits a DUP
; block's contents; EMIT_DUP_DEFAULTS, its entry for a nested DUP block, wraps them in
; NOTE_DUP_START (count AX:CX) and NOTE_DUP_END. The table at MEMBER_EMIT_ROUTINES
; (INIT_UNION_DEFAULT's defaults for a nested data list) places each entry at its offset BX:DX from
; the instance start: EMIT_STRUC_MEMBER a DUP block, EMIT_UNION_MEMBER a nested list (then filled up
; to its end, STRUC_FILL_GAP), each only when it holds data (MEMBER_DATA_ROUTINES) and after
; FILL_TO_ITEM_COUNT (which reports a second non-null field of a union, 4Fh).
EMIT_DUP_DEFAULTS:	push	es
	push	bp
	call	NOTE_DUP_START
	pop	bp
	pop	es
	mov	si, STRUC_DEFAULT_ROUTINES
	call	FOR_EACH_MEMBER
	call	NOTE_DUP_END
	clc
	ret

; INIT_RESERVED: a reserved-room entry ("?"): CX bytes reserved (RESERVE_BYTES); carry clear to go
; on.
INIT_RESERVED:	mov	ax, cx
	call	RESERVE_BYTES
	clc
	ret

; INIT_ADDRESS: a fixup entry: its offset BX:DX plus the instance start (DUP_REPEAT_COUNT) noted as
; a fixup (NOTE_ADDRESS_FIXUP); carry clear to go on.
INIT_ADDRESS:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]
	call	NOTE_ADDRESS_FIXUP
	clc
	ret
EMIT_UNION_MEMBER:	add	bx, word ptr ds:[DUP_REPEAT_COUNT]
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]
	mov	word ptr ds:[DATA_ITEM_COUNT], bx
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx
	push	es
	push	bp
	mov	si, MEMBER_DATA_ROUTINES
	call	FOR_EACH_MEMBER
	pop	bp
	pop	es
	jae	EMIT_STRUC_MEMBER_RET
	call	FILL_TO_ITEM_COUNT
	jne	EMIT_STRUC_MEMBER_RET
	mov	si, STRUC_DEFAULT_ROUTINES
	call	FOR_EACH_MEMBER
	call	STRUC_FILL_GAP
	clc
	ret
EMIT_STRUC_MEMBER	label	near
	add	bx, word ptr ds:[DUP_REPEAT_COUNT]
	adc	dx, word ptr ds:[DUP_REPEAT_COUNT+2]
	mov	word ptr ds:[DATA_ITEM_COUNT], bx
	mov	word ptr ds:[DATA_ITEM_COUNT+2], dx
	push	es
	push	bp
	mov	si, MEMBER_DATA_ROUTINES
	call	FOR_EACH_MEMBER
	pop	bp
	pop	es
	jae	EMIT_STRUC_MEMBER_RET
	call	FILL_TO_ITEM_COUNT
	jne	EMIT_STRUC_MEMBER_RET
	mov	si, STRUC_DEFAULT_ROUTINES
	call	FOR_EACH_MEMBER
	clc
; EMIT_STRUC_MEMBER_RET: return: the end of EMIT_STRUC_MEMBER, also taken by EMIT_STRUC_MEMBER and
; EMIT_UNION_MEMBER when the entry holds no data or FILL_TO_ITEM_COUNT fails.
EMIT_STRUC_MEMBER_RET	label	near
@@1:	ret

; SKIP_INIT_VALUE, SKIP_INIT_STRUC, SKIP_INIT_UNION: MEMBER_SKIP_ROUTINES and NESTED_SKIP_ROUTINES:
; a member's value in the initializer passed over (a nested "<...>" too; "Need angle brackets for
; structure fill").
SKIP_INIT_VALUE:	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	PARSE_OPERAND_RAW
	jne	@@1
	mov	word ptr ds:[INIT_TOKEN_POS], si
@@1:	ret
SKIP_INIT_UNION:	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jne	@@8
	cmp	ax, word ptr ds:[SYM_GT]
	je	@@8
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@8
	cmp	ax, word ptr ds:[SYM_QUESTION]
	je	@@7
	cmp	ax, word ptr ds:[SYM_LT]
	jne	@@2
	add	si, 2
	jmp	short @@3
@@2:	mov	cx, E_NEED_ANGLE_BRACKETS
	call	ERROR_REPORT
@@3:	mov	si, MEMBER_SKIP_ROUTINES
	call	FOR_EACH_MEMBER
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jne	@@5
	cmp	ax, word ptr ds:[SYM_GT]
	jne	@@4
	add	si, 2
	jmp	short @@8
@@4:	mov	cx, E_TOO_MANY_INITIAL_VALUES
	jmp	short @@6
@@5:	mov	cx, E_NEED_RIGHT_ANGLE_BRACKET
@@6:	call	ERROR_REPORT
	jmp	short @@8
@@7:	add	si, 2
@@8:	call	NEXT_TOKEN
	jne	@@9
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@9
	add	si, 2
@@9:	mov	word ptr ds:[INIT_TOKEN_POS], si

; CONTINUE_MEMBER_WALK: a FOR_EACH_MEMBER routine that goes on to the next member (no carry).
CONTINUE_MEMBER_WALK:	clc
	ret
SKIP_INIT_STRUC:	mov	si, word ptr ds:[INIT_TOKEN_POS]
	call	NEXT_TOKEN
	jne	@@4
	cmp	ax, word ptr ds:[SYM_GT]
	je	@@4
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@4
	cmp	ax, word ptr ds:[SYM_QUESTION]
	je	@@1
	mov	si, MEMBER_SKIP_ROUTINES
	call	FOR_EACH_MEMBER
	mov	si, word ptr ds:[INIT_TOKEN_POS]
	jmp	short @@2
@@1:	add	si, 2
@@2:	call	NEXT_TOKEN
	jne	@@3
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@3
	add	si, 2
@@3:	mov	word ptr ds:[INIT_TOKEN_POS], si
	clc
@@4:	ret

; STRUC_HAS_DATA: MEMBER_DATA_ROUTINES: carry when a member holds data (a nested structure asks its
; own members).
STRUC_HAS_DATA:	mov	si, MEMBER_DATA_ROUTINES
	jmp	FOR_EACH_MEMBER

; MEMBER_HAS_DATA, MEMBER_HAS_NO_DATA: STRUC_HAS_DATA's answers for one member.
MEMBER_HAS_DATA:	stc
	ret
MEMBER_HAS_NO_DATA:	clc
	ret

; INS_CWDE: the CWDE instruction.
INS_CWDE:	mov	al, 98h
	jmp	short ENC_386_NO_OPERANDS

; INS_CMPSD: the CMPSD instruction.
INS_CMPSD:	mov	al, 0A7h
	jmp	short ENC_386_NO_OPERANDS

; INS_CDQ: the CDQ instruction.
INS_CDQ:	mov	al, 99h
	jmp	short ENC_386_NO_OPERANDS

; INS_INSD: the INSD instruction.
INS_INSD:	mov	al, 6Dh
	jmp	short ENC_386_NO_OPERANDS

; INS_IRETD: the IRETD instruction.
INS_IRETD:	mov	al, 0CFh
	jmp	short ENC_386_NO_OPERANDS

; INS_LODSD: the LODSD instruction.
INS_LODSD:	mov	al, 0ADh
	jmp	short ENC_386_NO_OPERANDS

; INS_MOVSD: the MOVSD instruction.
INS_MOVSD:	mov	al, 0A5h
	jmp	short ENC_386_NO_OPERANDS

; INS_OUTSD: the OUTSD instruction.
INS_OUTSD:	mov	al, 6Fh
	jmp	short ENC_386_NO_OPERANDS

; INS_POPAD: the POPAD instruction.
INS_POPAD:	mov	al, 61h
	jmp	short ENC_386_NO_OPERANDS

; INS_POPFD: the POPFD instruction.
INS_POPFD:	mov	al, 9Dh
	jmp	short ENC_386_NO_OPERANDS

; INS_PUSHAD: the PUSHAD instruction.
INS_PUSHAD:	mov	al, 60h
	jmp	short ENC_386_NO_OPERANDS

; INS_PUSHFD: the PUSHFD instruction.
INS_PUSHFD:	mov	al, 9Ch
	jmp	short ENC_386_NO_OPERANDS

; INS_SCASD: the SCASD instruction.
INS_SCASD:	mov	al, 0AFh
	jmp	short ENC_386_NO_OPERANDS

; INS_LEAVED: the LEAVED instruction.
INS_LEAVED:	mov	al, 0C9h
	jmp	short ENC_386_NO_OPERANDS

; INS_STOSD: the STOSD instruction.
INS_STOSD:	mov	al, 0ABh

; ENC_386_NO_OPERANDS: the encoder of the 386 instructions without operands: CDQ, CMPSD, CWDE,
; INSD, IRETD, LEAVED, LODSD, MOVSD, OUTSD, POPAD, POPFD, PUSHAD, PUSHFD, SCASD and STOSD (AL the
; opcode, kept in ENCODER_CODE): after EMIT_PENDING_PROLOG, ENC_386_NO_OPERANDS_BODY, or
; ERROR_PROCESSOR when .386 is not on (MODEF_P8087).
ENC_386_NO_OPERANDS:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_386_NO_OPERANDS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_386_NO_OPERANDS_BODY
	jmp	END_OF_STATEMENT

; ENC_386_NO_OPERANDS_SKIP: skip the rest of the line: a jump island placed after
; ENC_386_NO_OPERANDS.
ENC_386_NO_OPERANDS_SKIP:	jmp	SKIP_REST_OF_LINE

; ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after
; ENC_386_NO_OPERANDS.
ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_LSS: the LSS instruction.
INS_LSS:	mov	al, 0B2h
	jmp	short ENC_LOAD_FAR_386

; INS_LFS: the LFS instruction.
INS_LFS:	mov	al, 0B4h
	jmp	short ENC_LOAD_FAR_386

; INS_LGS: the LGS instruction.
INS_LGS:	mov	al, 0B5h

; ENC_LOAD_FAR_386: the encoder of the loads of a far pointer into FS, GS or SS: LFS, LGS and
; LSS.
ENC_LOAD_FAR_386:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_386_NO_OPERANDS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_LOAD_FAR_386_BODY
	jmp	END_OF_STATEMENT

; INS_BT: the BT instruction.
INS_BT:	mov	al, 20h
	jmp	short ENC_BIT_TEST

; INS_BTC: the BTC instruction.
INS_BTC:	mov	al, 38h
	jmp	short ENC_BIT_TEST

; INS_BTR: the BTR instruction.
INS_BTR:	mov	al, 30h
	jmp	short ENC_BIT_TEST

; INS_BTS: the BTS instruction.
INS_BTS:	mov	al, 28h

; ENC_BIT_TEST: the encoder of the bit tests: BT, BTC, BTR and BTS.
ENC_BIT_TEST:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_386_NO_OPERANDS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_BIT_TEST_BODY
	jmp	END_OF_STATEMENT

; INS_BSF: the BSF instruction.
INS_BSF:	mov	al, 0BCh
	jmp	short ENC_BIT_SCAN

; INS_BSR: the BSR instruction.
INS_BSR:	mov	al, 0BDh

; ENC_BIT_SCAN: the encoder of the bit scans: BSF and BSR.
ENC_BIT_SCAN:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_386_NO_OPERANDS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_BIT_SCAN_BODY
	jmp	END_OF_STATEMENT

; INS_MOVSX: the MOVSX instruction.
INS_MOVSX:	mov	al, 0BEh
	jmp	short ENC_MOVE_EXTEND

; INS_MOVZX: the MOVZX instruction.
INS_MOVZX:	mov	al, 0B6h

; ENC_MOVE_EXTEND: the encoder of the moves with sign or zero extension: MOVSX and MOVZX.
ENC_MOVE_EXTEND:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_DOUBLE_SHIFT_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_MOVE_EXTEND_BODY
	jmp	END_OF_STATEMENT

; INS_SHLD: the SHLD instruction.
INS_SHLD:	mov	al, 0A4h
	jmp	short ENC_DOUBLE_SHIFT

; INS_SHRD: the SHRD instruction.
INS_SHRD:	mov	al, 0ACh

; ENC_DOUBLE_SHIFT: the encoder of the double-precision shifts: SHLD and SHRD.
ENC_DOUBLE_SHIFT:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_DOUBLE_SHIFT_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR
	call	PARSE_THREE_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_DOUBLE_SHIFT_EMIT
	jmp	END_OF_STATEMENT

; ENC_DOUBLE_SHIFT_SKIP: skip the rest of the line: a jump island placed after ENC_DOUBLE_SHIFT.
ENC_DOUBLE_SHIFT_SKIP:	jmp	SKIP_REST_OF_LINE

; ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after
; ENC_DOUBLE_SHIFT.
ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_SETA: the SETA and SETNBE instructions.
INS_SETA:	mov	al, 97h
	jmp	short ENC_SETCC

; INS_SETAE: the SETAE, SETNB and SETNC instructions.
INS_SETAE:	mov	al, 93h
	jmp	short ENC_SETCC

; INS_SETB: the SETB, SETC and SETNAE instructions.
INS_SETB:	mov	al, 92h
	jmp	short ENC_SETCC

; INS_SETBE: the SETBE and SETNA instructions.
INS_SETBE:	mov	al, 96h
	jmp	short ENC_SETCC

; INS_SETE: the SETE and SETZ instructions.
INS_SETE:	mov	al, 94h
	jmp	short ENC_SETCC

; INS_SETG: the SETG and SETNLE instructions.
INS_SETG:	mov	al, 9Fh
	jmp	short ENC_SETCC

; INS_SETGE: the SETGE and SETNL instructions.
INS_SETGE:	mov	al, 9Dh
	jmp	short ENC_SETCC

; INS_SETL: the SETL and SETNGE instructions.
INS_SETL:	mov	al, 9Ch
	jmp	short ENC_SETCC

; INS_SETLE: the SETLE and SETNG instructions.
INS_SETLE:	mov	al, 9Eh
	jmp	short ENC_SETCC

; INS_SETNE: the SETNE and SETNZ instructions.
INS_SETNE:	mov	al, 95h
	jmp	short ENC_SETCC

; INS_SETNO: the SETNO instruction.
INS_SETNO:	mov	al, 91h
	jmp	short ENC_SETCC

; INS_SETNP: the SETNP and SETPO instructions.
INS_SETNP:	mov	al, 9Bh
	jmp	short ENC_SETCC

; INS_SETNS: the SETNS instruction.
INS_SETNS:	mov	al, 99h
	jmp	short ENC_SETCC

; INS_SETO: the SETO instruction.
INS_SETO:	mov	al, 90h
	jmp	short ENC_SETCC

; INS_SETP: the SETP and SETPE instructions.
INS_SETP:	mov	al, 9Ah
	jmp	short ENC_SETCC

; INS_SETS: the SETS instruction.
INS_SETS:	mov	al, 98h
; ENC_SETCC: a SETcc, its second opcode byte in AL: one operand encoded by ENC_SETCC_BODY, 386
; only ([MODE_FLAGS] bit 3), else "Illegal instruction for currently selected processor(s)".
ENC_SETCC:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_DOUBLE_SHIFT_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_SETCC_BODY
	jmp	END_OF_STATEMENT

; INS_JECXZ: the JECXZ instruction.
INS_JECXZ:	mov	al, 0E3h
	jmp	short ENC_LOOP_32

; INS_LOOPD: the LOOPD instruction.
INS_LOOPD:	mov	al, 0E2h
	jmp	short ENC_LOOP_32

; INS_LOOPDE: the LOOPDE and LOOPDZ instructions.
INS_LOOPDE:	mov	al, 0E1h
	jmp	short ENC_LOOP_32

; INS_LOOPDNE: the LOOPDNE and LOOPDNZ instructions.
INS_LOOPDNE:	mov	al, 0E0h
; ENC_LOOP_32: a 386 LOOPD-family or JECXZ instruction, its opcode in AL: one operand encoded by
; ENC_LOOP_32_BODY (386 only, [MODE_FLAGS] bit 3).
ENC_LOOP_32:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_DOUBLE_SHIFT_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_LOOP_32_BODY
	jmp	END_OF_STATEMENT

; INS_BSWAP: the BSWAP instruction.
INS_BSWAP:	call	EMIT_PENDING_PROLOG
	jne	INS_CLTS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P486
	je	INS_CLTS_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	call	ENC_BSWAP
	jmp	END_OF_STATEMENT

; INS_XADD: the XADD instruction.
INS_XADD:	mov	al, 0C0h
	jmp	short ENC_EXCHANGE_ADD

; INS_CMPXCHG: the CMPXCHG instruction.
INS_CMPXCHG:	mov	al, 0A6h
; ENC_EXCHANGE_ADD: a 486 XADD or CMPXCHG, its second opcode byte (even form) in AL: register and
; r/m operands encoded by ENC_EXCHANGE_ADD_BODY (486 only, [MODE_FLAGS] bit 4).
ENC_EXCHANGE_ADD:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_CLTS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P486
	je	INS_CLTS_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_EXCHANGE_ADD_BODY
	jmp	END_OF_STATEMENT

; INS_ARPL: the ARPL instruction.
INS_ARPL:	call	EMIT_PENDING_PROLOG
	jne	INS_CLTS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
	je	INS_CLTS_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	push	es
	push	bp
	mov	es, ax
	mov	bp, di
	pop	di
	pop	ax
	mov	cl, 63h
	call	INS_ARPL_BODY
	jmp	END_OF_STATEMENT

; INS_CLTS: the CLTS instruction.
INS_CLTS:	call	EMIT_PENDING_PROLOG
	jne	INS_CLTS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
	je	INS_CLTS_TO_ERROR_PROCESSOR
	mov	cx, 60Fh
	call	EMIT_OPCODES_CL_CH
	jmp	END_OF_STATEMENT
; INS_CLTS_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump island for the
; system instructions.
INS_CLTS_SKIP:	jmp	SKIP_REST_OF_LINE
; INS_CLTS_TO_ERROR_PROCESSOR: "Illegal instruction for currently selected processor(s)"
; (ERROR_PROCESSOR): a jump island for the system instructions.
INS_CLTS_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_LAR: the LAR instruction.
INS_LAR:	mov	al, 2
	jmp	short ENC_LOAD_ACCESS

; INS_LSL: the LSL instruction.
INS_LSL:	mov	al, 3
; ENC_LOAD_ACCESS: LAR or LSL with its opcode's low byte in AL: register and r/m operands encoded by
; ENC_LOAD_ACCESS_BODY (privileged instructions enabled only, [MODE_FLAGS] bit 7).
ENC_LOAD_ACCESS:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_CLTS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
	je	INS_CLTS_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_LOAD_ACCESS_BODY
	jmp	END_OF_STATEMENT

; INS_LGDT: the LGDT instruction.
INS_LGDT:	mov	al, 10h
	jmp	short ENC_DESCRIPTOR_TABLE

; INS_LIDT: the LIDT instruction.
INS_LIDT:	mov	al, 18h
	jmp	short ENC_DESCRIPTOR_TABLE

; INS_SGDT: the SGDT instruction.
INS_SGDT:	mov	al, 0
	jmp	short ENC_DESCRIPTOR_TABLE

; INS_SIDT: the SIDT instruction.
INS_SIDT:	mov	al, 8

; ENC_DESCRIPTOR_TABLE: the encoder of the descriptor-table register loads and stores: LGDT,
; LIDT, SGDT and SIDT.
ENC_DESCRIPTOR_TABLE:	mov	ah, 1
	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	INS_CLTS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
	je	INS_CLTS_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	ENC_DESCRIPTOR_TABLE_BODY
	jmp	END_OF_STATEMENT

; INS_LLDT: the LLDT instruction.
INS_LLDT:	mov	al, 10h
	jmp	short ENC_SYSTEM_SEGMENT

; INS_LMSW: the LMSW instruction.
INS_LMSW:	mov	al, 30h
	jmp	short ENC_MACHINE_STATUS

; INS_LTR: the LTR instruction.
INS_LTR:	mov	al, 18h
	jmp	short ENC_SYSTEM_SEGMENT

; INS_SLDT: the SLDT instruction.
INS_SLDT:	mov	al, 0
	jmp	short ENC_SYSTEM_SEGMENT

; INS_SMSW: the SMSW instruction.
INS_SMSW:	mov	al, 20h
	jmp	short ENC_MACHINE_STATUS

; INS_STR: the STR instruction.
INS_STR:	mov	al, 8
	jmp	short ENC_SYSTEM_SEGMENT

; INS_VERR: the VERR instruction.
INS_VERR:	mov	al, 20h
	jmp	short ENC_SYSTEM_SEGMENT

; INS_VERW: the VERW instruction.
INS_VERW:	mov	al, 28h
; ENC_SYSTEM_SEGMENT: a 0F 00 system-segment instruction (LLDT, LTR, SLDT, STR, VERR, VERW), its reg
; field in AL: AH = 0, then ENC_SYSTEM_SEGMENT_BODY.
ENC_SYSTEM_SEGMENT:	xor	ah, ah
	jmp	short ENC_SYSTEM_SEGMENT_BODY
; ENC_MACHINE_STATUS: a 0F 01 machine-status-word instruction (LMSW, SMSW), its reg field in AL: AH
; = 1, then ENC_SYSTEM_SEGMENT_BODY.
ENC_MACHINE_STATUS:	mov	ah, 1
; ENC_SYSTEM_SEGMENT_BODY: the common tail of ENC_SYSTEM_SEGMENT and ENC_MACHINE_STATUS: AX (AL =
; the reg field, AH = 0 for opcode 0F 00 or 1 for 0F 01) saved in ENCODER_CODE; needs privileged
; instructions (MODEF_PRIVILEGED, else ERROR_PROCESSOR) and an operand, then ENC_SYSTEM_SEGMENT_EMIT
; with CX = ENCODER_CODE.
ENC_SYSTEM_SEGMENT_BODY:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	INS_INVLPG_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	ENC_SYSTEM_SEGMENT_EMIT
	jmp	END_OF_STATEMENT

; INS_INVD: the INVD instruction.
INS_INVD:	mov	al, 8
	jmp	short ENC_CACHE

; INS_WBINVD: the WBINVD instruction.
INS_WBINVD:	mov	al, 9

; ENC_CACHE: the encoder of the 486 cache instructions: INVD and WBINVD.
ENC_CACHE:	mov	ah, al
	mov	al, 0Fh
	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	INS_INVLPG_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P486
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	test	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	EMIT_OPCODES_CL_CH
	jmp	END_OF_STATEMENT

; INS_INVLPG: the INVLPG instruction.
INS_INVLPG:	call	EMIT_PENDING_PROLOG
	jne	INS_INVLPG_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P486
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	test	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	call	ENC_INVLPG
	jmp	END_OF_STATEMENT
; INS_INVLPG_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump island for the
; system and 486 instructions.
INS_INVLPG_SKIP:	jmp	SKIP_REST_OF_LINE
; INS_INVLPG_TO_ERROR_PROCESSOR: "Illegal instruction for currently selected processor(s)"
; (ERROR_PROCESSOR): a jump island for the system and 486 instructions.
INS_INVLPG_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_BOUND: the BOUND instruction.
INS_BOUND:	call	EMIT_PENDING_PROLOG
	jne	INS_INVLPG_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	mov	cl, 62h
	call	ENC_BOUND
	jmp	END_OF_STATEMENT

; INS_ENTER: the ENTER instruction.
INS_ENTER:	call	EMIT_PENDING_PROLOG
	jne	INS_INVLPG_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	call	ENC_ENTER
	jmp	END_OF_STATEMENT

; INS_ENTERW: the ENTERW instruction.
INS_ENTERW:	call	EMIT_PENDING_PROLOG
	jne	INS_INVLPG_SKIP
	call	PARSE_TWO_OPERANDS
	call	ENC_ENTERW
	jmp	END_OF_STATEMENT

; INS_ENTERD: the ENTERD instruction.
INS_ENTERD:	call	EMIT_PENDING_PROLOG
	jne	INS_INVLPG_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	call	ENC_ENTERD
	jmp	END_OF_STATEMENT

; INS_INS: the INS instruction.
INS_INS:	call	EMIT_PENDING_PROLOG
	jne	INS_INVLPG_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	call	DEFAULT_SEG_ES
	call	PARSE_TWO_OPERANDS
	mov	cl, 6Ch
	call	ENC_INS
	call	DEFAULT_SEG_DS
	jmp	END_OF_STATEMENT

; INS_OUTS: the OUTS instruction.
INS_OUTS:	call	EMIT_PENDING_PROLOG
	jne	INS_INVLPG_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	push	es
	push	bp
	mov	es, ax
	mov	bp, di
	pop	di
	pop	ax
	mov	cl, 6Eh
	call	ENC_INS
	jmp	END_OF_STATEMENT

; INS_INSB: the INSB instruction.
INS_INSB:	mov	al, 6Ch
	jmp	short ENC_186_NO_OPERANDS

; INS_OUTSB: the OUTSB instruction.
INS_OUTSB:	mov	al, 6Eh
	jmp	short ENC_186_NO_OPERANDS

; INS_LEAVE: the LEAVE instruction.
INS_LEAVE:	mov	al, 0C9h
; ENC_186_NO_OPERANDS: a one-byte 186 instruction, its opcode in AL (INSB, OUTSB, LEAVE): emitted,
; 186 and up only ([MODE_FLAGS] bit 1).
ENC_186_NO_OPERANDS:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_BCD_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	EMIT_OPCODE_CL
	jmp	END_OF_STATEMENT

; INS_PUSHA: the PUSHA instruction.
INS_PUSHA:	mov	al, 60h
	jmp	short ENC_186_NO_OPERANDS_W

; INS_POPA: the POPA instruction.
INS_POPA:	mov	al, 61h
	jmp	short ENC_186_NO_OPERANDS_W

; INS_INSW: the INSW instruction.
INS_INSW:	mov	al, 6Dh
	jmp	short ENC_186_NO_OPERANDS_W

; INS_OUTSW: the OUTSW instruction.
INS_OUTSW:	mov	al, 6Fh

; ENC_186_NO_OPERANDS_W: the encoder of the 186 instructions without operands (word forms):
; INSW, OUTSW, POPA and PUSHA.
ENC_186_NO_OPERANDS_W:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_BCD_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_NO_OPERANDS_W_BODY
	jmp	END_OF_STATEMENT

; INS_FBLD: the FBLD instruction.
INS_FBLD:	mov	al, 20h
	jmp	short ENC_FPU_BCD

; INS_FBSTP: the FBSTP instruction.
INS_FBSTP:	mov	al, 30h

; ENC_FPU_BCD: the encoder of the packed-BCD loads and stores: FBLD and FBSTP.
ENC_FPU_BCD:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_BCD_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	mov	ch, 0DFh
	call	FPU_TBYTE_OPERAND
	jmp	END_OF_STATEMENT

; ENC_FPU_BCD_SKIP: skip the rest of the line: a jump island placed after ENC_FPU_BCD.
ENC_FPU_BCD_SKIP:	jmp	SKIP_REST_OF_LINE

; ENC_FPU_BCD_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after ENC_FPU_BCD.
ENC_FPU_BCD_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_FWAIT: the FWAIT instruction.
INS_FWAIT:	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_BCD_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR
	call	EMIT_FWAIT
	jmp	END_OF_STATEMENT

; INS_FLD: the FLD instruction.
INS_FLD:	mov	ax, 28h
	jmp	short ENC_FPU_LOAD_STORE

; INS_FSTP: the FSTP instruction.
INS_FSTP:	mov	ax, 1838h

; ENC_FPU_LOAD_STORE: the encoder of the real loads and stores: FLD and FSTP.
ENC_FPU_LOAD_STORE:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_BCD_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR
	call	PARSE_ST
	je	@@1
	call	PARSE_OPERAND
	jne	@@3
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_LOAD_STORE_REAL
	jmp	END_OF_STATEMENT
@@1:	mov	ch, 0D9h
	mov	cl, byte ptr ds:[ENCODER_CODE+1]
	and	cl, cl
	je	@@2
	or	ch, 4
@@2:	call	FPU_ONE_OPERAND
	jmp	END_OF_STATEMENT
@@3:	mov	cl, byte ptr ds:[ENCODER_CODE+1]
	mov	ch, 0D9h
	and	cl, cl
	je	@@4
	or	ch, 4
@@4:	or	cl, 0C1h
	call	FPU_NO_OPERANDS_BODY
	jmp	END_OF_STATEMENT

; INS_FILD: the FILD instruction.
INS_FILD:	mov	ax, 28h
	jmp	short ENC_FPU_INT_LOAD_STORE

; INS_FISTP: the FISTP instruction.
INS_FISTP:	mov	ax, 1838h

; ENC_FPU_INT_LOAD_STORE: the encoder of the integer loads and stores: FILD and FISTP.
ENC_FPU_INT_LOAD_STORE:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_INT_LOAD_STORE_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_INTEGER_LOAD_STORE
	jmp	END_OF_STATEMENT

; ENC_FPU_INT_LOAD_STORE_SKIP: skip the rest of the line: a jump island placed after
; ENC_FPU_INT_LOAD_STORE.
ENC_FPU_INT_LOAD_STORE_SKIP:	jmp	SKIP_REST_OF_LINE

; ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after
; ENC_FPU_INT_LOAD_STORE.
ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_FLDENV: the FLDENV instruction.
INS_FLDENV:	mov	ax, 0D920h
	jmp	short ENC_FPU_ENVIRONMENT

; INS_FRSTOR: the FRSTOR instruction.
INS_FRSTOR:	mov	ax, 0DD20h
	jmp	short ENC_FPU_ENVIRONMENT

; INS_FSAVE: the FSAVE instruction.
INS_FSAVE:	mov	ax, 0DD30h
	jmp	short ENC_FPU_ENVIRONMENT

; INS_FSTENV: the FSTENV instruction.
INS_FSTENV:	mov	ax, 0D930h

; ENC_FPU_ENVIRONMENT: the encoder of the environment and state saves and restores: FLDENV,
; FRSTOR, FSAVE and FSTENV.
ENC_FPU_ENVIRONMENT:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_INT_LOAD_STORE_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_MEMORY_OPERAND
	jmp	END_OF_STATEMENT

; INS_FNSAVE: the FNSAVE instruction.
INS_FNSAVE:	mov	ax, 0DD30h
	jmp	short ENC_FPU_ENVIRONMENT_NW

; INS_FNSTENV: the FNSTENV instruction.
INS_FNSTENV:	mov	ax, 0D930h

; ENC_FPU_ENVIRONMENT_NW: the encoder of the no-wait environment and state saves: FNSAVE and
; FNSTENV.
ENC_FPU_ENVIRONMENT_NW:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_INT_LOAD_STORE_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_MEMORY_NOWAIT
	jmp	END_OF_STATEMENT

; INS_FSTSW: the FSTSW instruction.
INS_FSTSW:	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_INT_LOAD_STORE_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cx, 0DD38h
	call	ENC_FSTSW
	jmp	END_OF_STATEMENT

; INS_FLDCW: the FLDCW instruction.
INS_FLDCW:	mov	ax, 0D928h
	jmp	short ENC_FPU_CONTROL_WORD

; INS_FSTCW: the FSTCW instruction.
INS_FSTCW:	mov	ax, 0D938h

; ENC_FPU_CONTROL_WORD: the encoder of the control word loads and stores: FLDCW and FSTCW.
ENC_FPU_CONTROL_WORD:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	INS_FNSTCW_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	INS_FNSTCW_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_WORD_OPERAND
	jmp	END_OF_STATEMENT

; INS_FNSTSW: the FNSTSW instruction.
INS_FNSTSW:	call	EMIT_PENDING_PROLOG
	jne	INS_FNSTCW_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	INS_FNSTCW_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cx, 0DD38h
	call	ENC_FNSTSW
	jmp	END_OF_STATEMENT

; INS_FNSTCW: the FNSTCW instruction.
INS_FNSTCW:	mov	ax, 0D938h
	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	INS_FNSTCW_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	INS_FNSTCW_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_WORD_NOWAIT
	jmp	END_OF_STATEMENT

; INS_FNSTCW_SKIP: skip the rest of the line: a jump island placed after INS_FNSTCW.
INS_FNSTCW_SKIP:	jmp	SKIP_REST_OF_LINE

; INS_FNSTCW_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after INS_FNSTCW.
INS_FNSTCW_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_F2XM1: the F2XM1 instruction.
INS_F2XM1:	mov	ax, 0D9F0h
	jmp	ENC_FPU_NO_OPERANDS

; INS_FABS: the FABS instruction.
INS_FABS:	mov	ax, 0D9E1h
	jmp	ENC_FPU_NO_OPERANDS

; INS_FCHS: the FCHS instruction.
INS_FCHS:	mov	ax, 0D9E0h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FCLEX: the FCLEX instruction.
INS_FCLEX:	mov	ax, 0DBE2h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FDECSTP: the FDECSTP instruction.
INS_FDECSTP:	mov	ax, 0D9F6h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FDISI: the FDISI instruction.
INS_FDISI:	mov	ax, 0DBE1h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FENI: the FENI instruction.
INS_FENI:	mov	ax, 0DBE0h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FINCSTP: the FINCSTP instruction.
INS_FINCSTP:	mov	ax, 0D9F7h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FINIT: the FINIT instruction.
INS_FINIT:	mov	ax, 0DBE3h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FLD1: the FLD1 instruction.
INS_FLD1:	mov	ax, 0D9E8h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FLDL2E: the FLDL2E instruction.
INS_FLDL2E:	mov	ax, 0D9EAh
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FLDL2T: the FLDL2T instruction.
INS_FLDL2T:	mov	ax, 0D9E9h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FLDLG2: the FLDLG2 instruction.
INS_FLDLG2:	mov	ax, 0D9ECh
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FLDLN2: the FLDLN2 instruction.
INS_FLDLN2:	mov	ax, 0D9EDh
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FLDPI: the FLDPI instruction.
INS_FLDPI:	mov	ax, 0D9EBh
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FLDZ: the FLDZ instruction.
INS_FLDZ:	mov	ax, 0D9EEh
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FNOP: the FNOP instruction.
INS_FNOP:	mov	ax, 0D9D0h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FPATAN: the FPATAN instruction.
INS_FPATAN:	mov	ax, 0D9F3h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FPREM: the FPREM instruction.
INS_FPREM:	mov	ax, 0D9F8h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FPTAN: the FPTAN instruction.
INS_FPTAN:	mov	ax, 0D9F2h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FRNDINT: the FRNDINT instruction.
INS_FRNDINT:	mov	ax, 0D9FCh
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FSCALE: the FSCALE instruction.
INS_FSCALE:	mov	ax, 0D9FDh
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FSQRT: the FSQRT instruction.
INS_FSQRT:	mov	ax, 0D9FAh
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FTST: the FTST instruction.
INS_FTST:	mov	ax, 0D9E4h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FXAM: the FXAM instruction.
INS_FXAM:	mov	ax, 0D9E5h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FXTRACT: the FXTRACT instruction.
INS_FXTRACT:	mov	ax, 0D9F4h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FYL2X: the FYL2X instruction.
INS_FYL2X:	mov	ax, 0D9F1h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FYL2XP1: the FYL2XP1 instruction.
INS_FYL2XP1:	mov	ax, 0D9F9h

; ENC_FPU_NO_OPERANDS: the encoder of the coprocessor instructions without operands: F2XM1,
; FABS, FCHS, FCLEX, FDECSTP, FDISI, FENI, FINCSTP, FINIT, FLD1, FLDL2E, FLDL2T, FLDLG2,
; FLDLN2, FLDPI, FLDZ, FNOP, FPATAN, FPREM, FPTAN, FRNDINT, FSCALE, FSQRT, FTST, FXAM,
; FXTRACT, FYL2X and FYL2XP1.
ENC_FPU_NO_OPERANDS:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	INS_FSETPM_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087

; ENC_FPU_NO_OPERANDS_TAIL: the common end of the coprocessor instructions without operands
; (ENC_FPU_NO_OPERANDS, ENC_387_NO_OPERANDS, INS_FSETPM), entered with the zero flag of the
; caller's MODE_FLAGS test of its coprocessor bit (100h 8087, 800h 387, 400h 287): zero goes to
; ERROR_PROCESSOR; else FPU_NO_OPERANDS_BODY emits the opcode bytes in ENCODER_CODE (CX).
ENC_FPU_NO_OPERANDS_TAIL:	je	INS_FSETPM_TO_ERROR_PROCESSOR
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_NO_OPERANDS_BODY
	jmp	END_OF_STATEMENT

; INS_FPREM1: the FPREM1 instruction.
INS_FPREM1:	mov	ax, 0D9F5h
	jmp	short ENC_387_NO_OPERANDS

; INS_FCOS: the FCOS instruction.
INS_FCOS:	mov	ax, 0D9FFh
	jmp	short ENC_387_NO_OPERANDS

; INS_FSIN: the FSIN instruction.
INS_FSIN:	mov	ax, 0D9FEh
	jmp	short ENC_387_NO_OPERANDS

; INS_FSINCOS: the FSINCOS instruction.
INS_FSINCOS:	mov	ax, 0D9FBh
	jmp	short ENC_387_NO_OPERANDS

; INS_FUCOMPP: the FUCOMPP instruction.
INS_FUCOMPP:	mov	ax, 0DAE9h

; ENC_387_NO_OPERANDS: the encoder of the 387 instructions without operands: FCOS, FPREM1,
; FSIN, FSINCOS and FUCOMPP.
ENC_387_NO_OPERANDS:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	INS_FSETPM_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P387
	jmp	ENC_FPU_NO_OPERANDS_TAIL

; INS_FSETPM: the FSETPM instruction.
INS_FSETPM:	mov	word ptr ds:[ENCODER_CODE], 0DBE4h
	call	EMIT_PENDING_PROLOG
	jne	INS_FSETPM_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P287
	jmp	ENC_FPU_NO_OPERANDS_TAIL

; INS_FSETPM_SKIP: skip the rest of the line: a jump island placed after INS_FSETPM.
INS_FSETPM_SKIP:	jmp	SKIP_REST_OF_LINE

; INS_FSETPM_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after INS_FSETPM.
INS_FSETPM_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_FNCLEX: the FNCLEX instruction.
INS_FNCLEX:	mov	ax, 0DBE2h
	jmp	short ENC_FPU_NO_WAIT

; INS_FNDISI: the FNDISI instruction.
INS_FNDISI:	mov	ax, 0DBE1h
	jmp	short ENC_FPU_NO_WAIT

; INS_FNENI: the FNENI instruction.
INS_FNENI:	mov	ax, 0DBE0h
	jmp	short ENC_FPU_NO_WAIT

; INS_FNINIT: the FNINIT instruction.
INS_FNINIT:	mov	ax, 0DBE3h

; ENC_FPU_NO_WAIT: the encoder of the no-wait coprocessor instructions: FNCLEX, FNDISI, FNENI
; and FNINIT.
ENC_FPU_NO_WAIT:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	INS_FSETPM_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	INS_FSETPM_TO_ERROR_PROCESSOR
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	EMIT_CH_CL
	jmp	END_OF_STATEMENT

; INS_FADDP: the FADDP instruction.
INS_FADDP:	mov	al, 0
	jmp	short ENC_FPU_POP

; INS_FDIVP: the FDIVP instruction.
INS_FDIVP:	mov	al, 38h
	jmp	short ENC_FPU_POP

; INS_FDIVRP: the FDIVRP instruction.
INS_FDIVRP:	mov	al, 30h
	jmp	short ENC_FPU_POP

; INS_FMULP: the FMULP instruction.
INS_FMULP:	mov	al, 8
	jmp	short ENC_FPU_POP

; INS_FSUBP: the FSUBP instruction.
INS_FSUBP:	mov	al, 28h
	jmp	short ENC_FPU_POP

; INS_FSUBRP: the FSUBRP instruction.
INS_FSUBRP:	mov	al, 20h
	jmp	short ENC_FPU_POP

; INS_FCOMPP: the FCOMPP instruction.
INS_FCOMPP:	mov	al, 18h

; ENC_FPU_POP: the encoder of the coprocessor arithmetic with pop: FADDP, FCOMPP, FDIVP,
; FDIVRP, FMULP, FSUBP and FSUBRP.
ENC_FPU_POP:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_FSETPM_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	INS_FSETPM_TO_ERROR_PROCESSOR
	call	PARSE_ST
	jne	@@3
	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@2
	add	si, 2
	push	es
	push	bp
	call	PARSE_ST
	pop	di
	pop	ax
@@1:	mov	cl, byte ptr ds:[ENCODER_CODE]
	mov	ch, 0DEh
	call	ENC_FPU_POP_BODY
	jmp	END_OF_STATEMENT
@@2:	push	es
	push	bp
	call	NEW_OPERAND
	pop	di
	pop	ax
	jmp	@@1
@@3:	mov	ch, 0DEh
	mov	cl, byte ptr ds:[ENCODER_CODE]
	or	cl, 0C1h
	call	FPU_NO_OPERANDS_BODY
	jmp	END_OF_STATEMENT

; INS_FUCOM: the FUCOM instruction.
INS_FUCOM:	mov	ax, 0DD20h
	jmp	short ENC_FPU_UNORDERED

; INS_FUCOMP: the FUCOMP instruction.
INS_FUCOMP:	mov	ax, 0DD28h

; ENC_FPU_UNORDERED: the encoder of the unordered compares: FUCOM and FUCOMP.
ENC_FPU_UNORDERED:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_UNORDERED_BODY_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P387
	jmp	short ENC_FPU_UNORDERED_BODY

; INS_FFREE: the FFREE instruction.
INS_FFREE:	mov	ax, 0DD00h
	jmp	short ENC_FPU_STACK_REGISTER

; INS_FXCH: the FXCH instruction.
INS_FXCH:	mov	ax, 0D908h

; ENC_FPU_STACK_REGISTER: the encoder of the coprocessor instructions on a stack register:
; FFREE and FXCH.
ENC_FPU_STACK_REGISTER:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_UNORDERED_BODY_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087

; ENC_FPU_UNORDERED_BODY: the common tail of ENC_FPU_UNORDERED (FUCOM, FUCOMP) and
; ENC_FPU_STACK_REGISTER (FFREE, FXCH), entered with the zero flag of the caller's MODE_FLAGS test
; (zero: ERROR_PROCESSOR): an ST(i) operand goes to FPU_ONE_OPERAND with CX = ENCODER_CODE; with
; no stack operand, ST(1) is meant: ENCODER_CODE with CL or 0C1h to FPU_NO_OPERANDS_BODY.
ENC_FPU_UNORDERED_BODY:	je	ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR
	call	PARSE_ST
	je	@@1
	mov	cx, word ptr ds:[ENCODER_CODE]
	or	cl, 0C1h
	call	FPU_NO_OPERANDS_BODY
	jmp	END_OF_STATEMENT
@@1:	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_ONE_OPERAND
	jmp	END_OF_STATEMENT
; ENC_FPU_UNORDERED_BODY_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump
; island for the coprocessor instructions.
ENC_FPU_UNORDERED_BODY_SKIP:	jmp	SKIP_REST_OF_LINE
; ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR: "Illegal instruction for currently selected
; processor(s)" (ERROR_PROCESSOR): a jump island for the coprocessor instructions.
ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_FIADD: the FIADD instruction.
INS_FIADD:	mov	ax, 0DA00h
	jmp	short ENC_FPU_INTEGER

; INS_FICOM: the FICOM instruction.
INS_FICOM:	mov	ax, 0DA10h
	jmp	short ENC_FPU_INTEGER

; INS_FICOMP: the FICOMP instruction.
INS_FICOMP:	mov	ax, 0DA18h
	jmp	short ENC_FPU_INTEGER

; INS_FIDIV: the FIDIV instruction.
INS_FIDIV:	mov	ax, 0DA30h
	jmp	short ENC_FPU_INTEGER

; INS_FIDIVR: the FIDIVR instruction.
INS_FIDIVR:	mov	ax, 0DA38h
	jmp	short ENC_FPU_INTEGER

; INS_FIMUL: the FIMUL instruction.
INS_FIMUL:	mov	ax, 0DA08h
	jmp	short ENC_FPU_INTEGER

; INS_FIST: the FIST instruction.
INS_FIST:	mov	ax, 0DB10h
	jmp	short ENC_FPU_INTEGER

; INS_FISUB: the FISUB instruction.
INS_FISUB:	mov	ax, 0DA20h
	jmp	short ENC_FPU_INTEGER

; INS_FISUBR: the FISUBR instruction.
INS_FISUBR:	mov	ax, 0DA28h

; ENC_FPU_INTEGER: the encoder of the coprocessor integer arithmetic: FIADD, FICOM, FICOMP,
; FIDIV, FIDIVR, FIMUL, FIST, FISUB and FISUBR.
ENC_FPU_INTEGER:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_UNORDERED_BODY_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR

; FPU_INTEGER_STATEMENT: the rest of ENC_FPU_INTEGER past its coprocessor check (nothing else
; refers to this label): needs an operand, then FPU_INTEGER_OPERAND with CX = ENCODER_CODE (CH =
; the escape byte DAh/DBh, CL = the reg field), then END_OF_STATEMENT.
FPU_INTEGER_STATEMENT:	call	NEED_OPERAND
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_INTEGER_OPERAND
	jmp	END_OF_STATEMENT

; INS_FADD: the FADD instruction.
INS_FADD:	mov	ax, 0
	jmp	short ENC_FPU_ARITHMETIC

; INS_FMUL: the FMUL instruction.
INS_FMUL:	mov	ax, 808h
	jmp	short ENC_FPU_ARITHMETIC

; INS_FDIV: the FDIV instruction.
INS_FDIV:	mov	ax, 3038h
	jmp	short ENC_FPU_ARITHMETIC

; INS_FDIVR: the FDIVR instruction.
INS_FDIVR:	mov	ax, 3830h
	jmp	short ENC_FPU_ARITHMETIC

; INS_FSUB: the FSUB instruction.
INS_FSUB:	mov	ax, 2028h
	jmp	short ENC_FPU_ARITHMETIC

; INS_FSUBR: the FSUBR instruction.
INS_FSUBR:	mov	ax, 2820h
	jmp	short ENC_FPU_ARITHMETIC

; ENC_FPU_ARITHMETIC: the encoder of the coprocessor arithmetic FADD, FDIV, FDIVR, FMUL, FSUB and
; FSUBR, AX from the keyword (AH = the reg field of the memory form and of the D8h register form,
; AL = that of the DCh register form and of the DEh pop form): a memory operand goes to
; FPU_REAL_OPERAND (CH = D8h, CL = AH); no operand means the pop form on ST(1) (DEh, AL or 0C1h,
; FPU_NO_OPERANDS_BODY); two stack registers go to FPU_TWO_OPERANDS with CX = ENCODER_CODE, DH =
; AH, CH = D8h (D8h with AH when the first is ST, DCh with AL when the second is ST), with "Too
; few operands to" if the comma is missing and "Need stack argument" if the second operand is not
; a stack register.
ENC_FPU_ARITHMETIC:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_UNORDERED_BODY_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR
	call	PARSE_ST
	je	@@1
	call	PARSE_OPERAND
	jne	@@4
	mov	ch, 0D8h
	mov	cl, byte ptr ds:[ENCODER_CODE+1]
	call	FPU_REAL_OPERAND
	jmp	END_OF_STATEMENT
@@1:	call	NEXT_TOKEN
	jne	@@3
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@3
	add	si, 2
	push	es
	push	bp
	call	PARSE_ST
	pop	di
	pop	ax
	je	@@2
	mov	cx, E_NEED_STACK_ARGUMENT
	push	ax
	push	di
	call	ERROR_REPORT
	call	NEW_OPERAND
	pop	di
	pop	ax
@@2:	mov	cx, word ptr ds:[ENCODER_CODE]
	mov	dh, ch
	mov	ch, 0D8h
	call	FPU_TWO_OPERANDS
	jmp	END_OF_STATEMENT
@@3:	mov	cx, E_TOO_FEW_OPERANDS
	call	ERROR_REPORT
	push	es
	push	bp
	call	NEW_OPERAND
	pop	di
	pop	ax
	jmp	@@2
@@4:	mov	ch, 0DEh
	mov	cl, byte ptr ds:[ENCODER_CODE]
	or	cl, 0C1h
	call	FPU_NO_OPERANDS_BODY
	jmp	END_OF_STATEMENT

; INS_FST: the FST instruction.
INS_FST:	mov	ax, 0D910h
	jmp	short ENC_FPU_COMPARE_STORE

; INS_FCOM: the FCOM instruction.
INS_FCOM:	mov	ax, 0D810h
	jmp	short ENC_FPU_COMPARE_STORE

; INS_FCOMP: the FCOMP instruction.
INS_FCOMP:	mov	ax, 0D818h

; ENC_FPU_COMPARE_STORE: the encoder of the coprocessor compare and store: FCOM, FCOMP and FST (AX
; the opcode word, kept in ENCODER_CODE). Without a coprocessor (MODEF_P8087 clear) "Illegal
; instruction for currently selected processor(s)". A stack register operand goes to
; FPU_ONE_OPERAND, a memory operand to FPU_REAL_OPERAND, no operand means ST(1) (CL or 0C1h,
; FPU_NO_OPERANDS_BODY); in the register forms FST's D9h becomes DDh.
ENC_FPU_COMPARE_STORE:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_COMPARE_STORE_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_COMPARE_STORE_TO_ERROR_PROCESSOR
	call	PARSE_ST
	je	@@1
	call	PARSE_OPERAND
	jne	@@3
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_REAL_OPERAND
	jmp	END_OF_STATEMENT
@@1:	mov	cx, word ptr ds:[ENCODER_CODE]
	test	ch, 1
	je	@@2
	or	ch, 4
@@2:	call	FPU_ONE_OPERAND
	jmp	END_OF_STATEMENT
@@3:	mov	cx, word ptr ds:[ENCODER_CODE]
	test	ch, 1
	je	@@4
	or	ch, 4
@@4:	or	cl, 0C1h
	call	FPU_NO_OPERANDS_BODY
	jmp	END_OF_STATEMENT

; ENC_FPU_COMPARE_STORE_SKIP: skip the rest of the line: a jump island placed after
; ENC_FPU_COMPARE_STORE.
ENC_FPU_COMPARE_STORE_SKIP:	jmp	SKIP_REST_OF_LINE

; ENC_FPU_COMPARE_STORE_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after
; ENC_FPU_COMPARE_STORE.
ENC_FPU_COMPARE_STORE_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_XCHG: the XCHG instruction.
INS_XCHG:	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_COMPARE_STORE_SKIP
	call	PARSE_TWO_OPERANDS
	call	ENC_XCHG
	jmp	END_OF_STATEMENT

; INS_TEST: the TEST instruction.
INS_TEST:	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_COMPARE_STORE_SKIP
	call	PARSE_TWO_OPERANDS
	call	ENC_TEST
	jmp	END_OF_STATEMENT

; INS_ADD: the ADD instruction.
INS_ADD:	xor	al, al
	jmp	short ENC_ARITHMETIC

; INS_OR: the OR instruction.
INS_OR:	mov	al, 8
	jmp	short ENC_ARITHMETIC

; INS_ADC: the ADC instruction.
INS_ADC:	mov	al, 10h
	jmp	short ENC_ARITHMETIC

; INS_SBB: the SBB instruction.
INS_SBB:	mov	al, 18h
	jmp	short ENC_ARITHMETIC

; INS_AND: the AND instruction.
INS_AND:	mov	al, 20h
	jmp	short ENC_ARITHMETIC

; INS_SUB: the SUB instruction.
INS_SUB:	mov	al, 28h
	jmp	short ENC_ARITHMETIC

; INS_XOR: the XOR instruction.
INS_XOR:	mov	al, 30h
	jmp	short ENC_ARITHMETIC

; INS_CMP: the CMP instruction.
INS_CMP:	mov	al, 38h
; ENC_ARITHMETIC: a two-operand arithmetic instruction, its opcode base in AL (ADD .. CMP): register
; and r/m operands encoded by ENC_ARITHMETIC_BODY.
ENC_ARITHMETIC:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_COMPARE_STORE_SKIP
	call	PARSE_TWO_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_ARITHMETIC_BODY
	jmp	END_OF_STATEMENT

; INS_INT: the INT instruction.
INS_INT:	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_COMPARE_STORE_SKIP
	call	NEED_OPERAND
	call	ENC_INT
	jmp	END_OF_STATEMENT

; INS_ESC: the ESC instruction.
INS_ESC:	call	EMIT_PENDING_PROLOG
	jne	INS_POP_SKIP
	call	PARSE_TWO_OPERANDS
	call	ENC_ESC
	jmp	END_OF_STATEMENT

; INS_INC: the INC instruction.
INS_INC:	xor	al, al
	jmp	short ENC_INC_DEC

; INS_DEC: the DEC instruction.
INS_DEC:	mov	al, 8
; ENC_INC_DEC: INC or DEC, the reg field in AL: one operand encoded by ENC_INC_DEC_BODY.
ENC_INC_DEC:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_POP_SKIP
	call	NEED_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_INC_DEC_BODY
	jmp	END_OF_STATEMENT

; INS_PUSH: the PUSH instruction.
INS_PUSH:	call	EMIT_PENDING_PROLOG
	jne	INS_POP_SKIP
	call	NEED_OPERAND
@@1:	call	ENC_PUSH
	call	PARSE_OPERAND
	je	@@1
	jmp	END_OF_STATEMENT

; INS_POP: the POP instruction.
INS_POP:	call	EMIT_PENDING_PROLOG
	jne	INS_POP_SKIP
	call	NEED_OPERAND
@@1:	call	ENC_POP
	call	PARSE_OPERAND
	je	@@1
	jmp	END_OF_STATEMENT
; INS_POP_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump island for the
; instructions near it.
INS_POP_SKIP:	jmp	SKIP_REST_OF_LINE

; INS_AAD: the AAD instruction.
INS_AAD:	mov	al, 0D5h
	jmp	short ENC_ASCII_ADJUST

; INS_AAM: the AAM instruction.
INS_AAM:	mov	al, 0D4h

; ENC_ASCII_ADJUST: the encoder of the ASCII adjusts with a base: AAD and AAM.
ENC_ASCII_ADJUST:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_POP_SKIP
	call	PARSE_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	jne	@@1
	call	ENC_ASCII_ADJUST_BODY
	jmp	END_OF_STATEMENT
@@1:	mov	ch, 0Ah
	call	EMIT_OPCODES_CL_CH
	jmp	END_OF_STATEMENT

; INS_IN: the IN instruction.
INS_IN:	call	EMIT_PENDING_PROLOG
	jne	INS_POP_SKIP
	call	PARSE_TWO_OPERANDS
	mov	cl, 0E4h
	call	ENC_IN_OUT
	jmp	END_OF_STATEMENT

; INS_OUT: the OUT instruction.
INS_OUT:	call	EMIT_PENDING_PROLOG
	jne	INS_POP_SKIP
	call	PARSE_TWO_OPERANDS
	push	es
	push	bp
	mov	es, ax
	mov	bp, di
	pop	di
	pop	ax
	mov	cl, 0E6h
	call	ENC_IN_OUT
	jmp	END_OF_STATEMENT

; INS_LEA: the LEA instruction.
INS_LEA:	call	EMIT_PENDING_PROLOG
	jne	INS_IMUL_SKIP
	call	PARSE_TWO_OPERANDS
	call	ENC_LEA
	jmp	END_OF_STATEMENT

; INS_LDS: the LDS instruction.
INS_LDS:	mov	al, 0C5h
	jmp	short ENC_LOAD_FAR

; INS_LES: the LES instruction.
INS_LES:	mov	al, 0C4h
; ENC_LOAD_FAR: LDS or LES, its opcode in AL: register and memory operands encoded by
; ENC_LOAD_FAR_BODY.
ENC_LOAD_FAR:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_IMUL_SKIP
	call	PARSE_TWO_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_LOAD_FAR_BODY
	jmp	END_OF_STATEMENT

; INS_IMUL: the IMUL instruction.
INS_IMUL:	call	EMIT_PENDING_PROLOG
	jne	INS_IMUL_SKIP
	call	NEED_OPERAND
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	@@2
	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@2
	add	si, 2
	push	es
	push	bp
	call	NEED_OPERAND
	call	NEXT_TOKEN
	pop	bx
	pop	dx
	jne	@@1
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@1
	add	si, 2
	push	dx
	push	bx
	push	es
	push	bp
	call	NEED_OPERAND
	pop	di
	pop	ax
	pop	bx
	pop	dx
	call	INS_IMUL_3_OPERANDS
	jmp	END_OF_STATEMENT
@@1:	mov	ax, dx
	mov	di, bx
	call	INS_IMUL_2_OPERANDS
	jmp	END_OF_STATEMENT
@@2:	mov	cl, 28h
	call	ENC_ONE_OPERAND_BODY
	jmp	END_OF_STATEMENT
; INS_IMUL_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump island for the
; instructions near it.
INS_IMUL_SKIP:	jmp	SKIP_REST_OF_LINE

; INS_DIV: the DIV instruction.
INS_DIV:	mov	al, 30h
	jmp	short ENC_ONE_OPERAND

; INS_MUL: the MUL instruction.
INS_MUL:	mov	al, 20h
	jmp	short ENC_ONE_OPERAND

; INS_IDIV: the IDIV instruction.
INS_IDIV:	mov	al, 38h
	jmp	short ENC_ONE_OPERAND

; INS_NEG: the NEG instruction.
INS_NEG:	mov	al, 18h
	jmp	short ENC_ONE_OPERAND

; INS_NOT: the NOT instruction.
INS_NOT:	mov	al, 10h

; ENC_ONE_OPERAND: the encoder of the one-operand arithmetic: DIV, IDIV, MUL, NEG and NOT.
ENC_ONE_OPERAND:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_IMUL_SKIP
	call	NEED_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_ONE_OPERAND_BODY
	jmp	END_OF_STATEMENT

; INS_ROL: the ROL instruction.
INS_ROL:	mov	al, 0
	jmp	short ENC_SHIFT_ROTATE

; INS_ROR: the ROR instruction.
INS_ROR:	mov	al, 8
	jmp	short ENC_SHIFT_ROTATE

; INS_SAL: the SAL and SHL instructions.
INS_SAL:	mov	al, 20h
	jmp	short ENC_SHIFT_ROTATE

; INS_SAR: the SAR instruction.
INS_SAR:	mov	al, 38h
	jmp	short ENC_SHIFT_ROTATE

; INS_SHR: the SHR instruction.
INS_SHR:	mov	al, 28h
	jmp	short ENC_SHIFT_ROTATE

; INS_RCL: the RCL instruction.
INS_RCL:	mov	al, 10h
	jmp	short ENC_SHIFT_ROTATE

; INS_RCR: the RCR instruction.
INS_RCR:	mov	al, 18h

; ENC_SHIFT_ROTATE: the encoder of the shifts and rotates: RCL, RCR, ROL, ROR, SAL, SAR and
; SHR.
ENC_SHIFT_ROTATE:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_IMUL_SKIP
	call	PARSE_TWO_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_SHIFT_ROTATE_BODY
	jmp	END_OF_STATEMENT

; INS_STOS: the STOS instruction.
INS_STOS:	mov	cl, 0AAh
	jmp	short ENC_STRING_STORE_SCAN

; INS_SCAS: the SCAS instruction.
INS_SCAS:	mov	cl, 0AEh

; ENC_STRING_STORE_SCAN: the encoder of the string stores and scans with an operand: SCAS and
; STOS.
ENC_STRING_STORE_SCAN:	call	DEFAULT_SEG_ES
	call	ENC_STRING_LOAD
	jmp	DEFAULT_SEG_DS

; INS_LODS: the LODS instruction.
INS_LODS:	mov	cl, 0ACh

; ENC_STRING_LOAD: the encoder of the string instructions with an operand: LODS, and SCAS and STOS
; through ENC_STRING_STORE_SCAN (which makes ES the default segment around it).
ENC_STRING_LOAD:	mov	byte ptr ds:[ENCODER_CODE], cl
	call	EMIT_PENDING_PROLOG
	jne	INS_IMUL_SKIP
	call	NEED_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_STRING_LOAD_BODY
	jmp	END_OF_STATEMENT

; INS_XLAT: the XLAT instruction.
INS_XLAT:	call	EMIT_PENDING_PROLOG
	jne	INS_CMPS_SKIP
	call	PARSE_OPERAND
	je	@@1
	mov	cl, 0D7h
	call	EMIT_OPCODE_CL
	jmp	END_OF_STATEMENT
@@1:	call	ENC_XLAT_OPERAND
	jmp	END_OF_STATEMENT

; INS_MOVS: the MOVS instruction.
INS_MOVS:	call	EMIT_PENDING_PROLOG
	jne	INS_CMPS_SKIP
	call	DEFAULT_SEG_ES
	call	PARSE_OPERAND
	call	DEFAULT_SEG_DS
	call	PARSE_SECOND_OPERAND
	mov	cl, 0A4h
	call	ENC_MOVS
	jmp	END_OF_STATEMENT

; INS_CMPS: the CMPS instruction.
INS_CMPS:	call	EMIT_PENDING_PROLOG
	jne	INS_CMPS_SKIP
	call	PARSE_OPERAND
	call	DEFAULT_SEG_ES
	call	PARSE_SECOND_OPERAND
	push	ax
	push	di
	call	DEFAULT_SEG_DS
	mov	ax, es
	mov	di, bp
	pop	bp
	pop	es
	mov	cl, 0A6h
	call	ENC_MOVS
	jmp	END_OF_STATEMENT
; INS_CMPS_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump island for the
; string instructions.
INS_CMPS_SKIP:	jmp	SKIP_REST_OF_LINE

; INS_AAA: the AAA instruction.
INS_AAA:	mov	al, 37h
	jmp	short ENC_NO_OPERANDS

; INS_AAS: the AAS instruction.
INS_AAS:	mov	al, 3Fh
	jmp	short ENC_NO_OPERANDS

; INS_CLC: the CLC instruction.
INS_CLC:	mov	al, 0F8h
	jmp	short ENC_NO_OPERANDS

; INS_CLD: the CLD instruction.
INS_CLD:	mov	al, 0FCh
	jmp	short ENC_NO_OPERANDS

; INS_CLI: the CLI instruction.
INS_CLI:	mov	al, 0FAh
	jmp	short ENC_NO_OPERANDS

; INS_CMC: the CMC instruction.
INS_CMC:	mov	al, 0F5h
	jmp	short ENC_NO_OPERANDS

; INS_CMPSB: the CMPSB instruction.
INS_CMPSB:	mov	al, 0A6h
	jmp	short ENC_NO_OPERANDS

; INS_DAA: the DAA instruction.
INS_DAA:	mov	al, 27h
	jmp	short ENC_NO_OPERANDS

; INS_DAS: the DAS instruction.
INS_DAS:	mov	al, 2Fh
	jmp	short ENC_NO_OPERANDS

; INS_HLT: the HLT instruction.
INS_HLT:	mov	al, 0F4h
	jmp	short ENC_NO_OPERANDS

; INS_INTO: the INTO instruction.
INS_INTO:	mov	al, 0CEh
	jmp	short ENC_NO_OPERANDS

; INS_LAHF: the LAHF instruction.
INS_LAHF:	mov	al, 9Fh
	jmp	short ENC_NO_OPERANDS

; INS_LODSB: the LODSB instruction.
INS_LODSB:	mov	al, 0ACh
	jmp	short ENC_NO_OPERANDS

; INS_MOVSB: the MOVSB instruction.
INS_MOVSB:	mov	al, 0A4h
	jmp	short ENC_NO_OPERANDS

; INS_SAHF: the SAHF instruction.
INS_SAHF:	mov	al, 9Eh
	jmp	short ENC_NO_OPERANDS

; INS_SCASB: the SCASB instruction.
INS_SCASB:	mov	al, 0AEh
	jmp	short ENC_NO_OPERANDS

; INS_STC: the STC instruction.
INS_STC:	mov	al, 0F9h
	jmp	short ENC_NO_OPERANDS

; INS_STD: the STD instruction.
INS_STD:	mov	al, 0FDh
	jmp	short ENC_NO_OPERANDS

; INS_STI: the STI instruction.
INS_STI:	mov	al, 0FBh
	jmp	short ENC_NO_OPERANDS

; INS_STOSB: the STOSB instruction.
INS_STOSB:	mov	al, 0AAh
	jmp	short ENC_NO_OPERANDS

; INS_WAIT: the WAIT instruction.
INS_WAIT:	mov	al, 9Bh
	jmp	short ENC_NO_OPERANDS

; INS_XLATB: the XLATB instruction.
INS_XLATB:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@1
	mov	al, 0D7h
	jmp	short ENC_NO_OPERANDS
@@1:	jmp	INS_XLAT

; INS_NOP: the NOP instruction.
INS_NOP:	mov	al, 90h

; ENC_NO_OPERANDS: the encoder of the instructions without operands: AAA, AAS, CLC, CLD, CLI,
; CMC, CMPSB, DAA, DAS, HLT, INTO, LAHF, LODSB, MOVSB, NOP, SAHF, SCASB, STC, STD, STI, STOSB,
; WAIT and XLATB.
ENC_NO_OPERANDS:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_CMPS_SKIP
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	EMIT_OPCODE_CL
	jmp	END_OF_STATEMENT

; INS_CBW: the CBW instruction.
INS_CBW:	mov	al, 98h
	jmp	short ENC_NO_OPERANDS_W

; INS_CMPSW: the CMPSW instruction.
INS_CMPSW:	mov	al, 0A7h
	jmp	short ENC_NO_OPERANDS_W

; INS_CWD: the CWD instruction.
INS_CWD:	mov	al, 99h
	jmp	short ENC_NO_OPERANDS_W

; INS_LODSW: the LODSW instruction.
INS_LODSW:	mov	al, 0ADh
	jmp	short ENC_NO_OPERANDS_W

; INS_MOVSW: the MOVSW instruction.
INS_MOVSW:	mov	al, 0A5h
	jmp	short ENC_NO_OPERANDS_W

; INS_POPF: the POPF instruction.
INS_POPF:	mov	al, 9Dh
	jmp	short ENC_NO_OPERANDS_W

; INS_PUSHF: the PUSHF instruction.
INS_PUSHF:	mov	al, 9Ch
	jmp	short ENC_NO_OPERANDS_W

; INS_IRET: the IRET instruction.
INS_IRET:	mov	al, 0CFh
	jmp	short ENC_NO_OPERANDS_W

; INS_SCASW: the SCASW instruction.
INS_SCASW:	mov	al, 0AFh
	jmp	short ENC_NO_OPERANDS_W

; INS_LEAVEW: the LEAVEW instruction.
INS_LEAVEW:	mov	al, 0C9h
	jmp	short ENC_NO_OPERANDS_W

; INS_STOSW: the STOSW instruction.
INS_STOSW:	mov	al, 0ABh

; ENC_NO_OPERANDS_W: the encoder of the 16-bit instructions without operands: CBW, CMPSW, CWD,
; IRET, LEAVEW, LODSW, MOVSW, POPF, PUSHF, SCASW and STOSW.
ENC_NO_OPERANDS_W:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	@@1
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_NO_OPERANDS_W_BODY
	jmp	END_OF_STATEMENT
@@1:	jmp	SKIP_REST_OF_LINE

; INS_LOCK: the LOCK instruction.
INS_LOCK:	mov	al, 0F0h
	jmp	short ENC_PREFIX

; INS_REP: the REP, REPE and REPZ instructions.
INS_REP:	mov	al, 0F3h
	jmp	short ENC_PREFIX

; INS_REPNE: the REPNE and REPNZ instructions.
INS_REPNE:	mov	al, 0F2h

; ENC_PREFIX: the encoder of the prefixes: LOCK, REP and REPNE (AL the prefix byte); after the
; byte PREFIX_EMITTED is set and the rest of the line is dispatched as a statement of its own
; (STATEMENT_DISPATCHER).
ENC_PREFIX:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	@@1
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_PREFIX_BODY
	mov	byte ptr ds:[PREFIX_EMITTED], 0FFh
@@1:	jmp	word ptr ds:[STATEMENT_DISPATCHER]

; INS_SEGCS: the SEGCS instruction.
INS_SEGCS:	mov	al, 2Eh
	jmp	short ENC_SEGMENT_PREFIX

; INS_SEGDS: the SEGDS instruction.
INS_SEGDS:	mov	al, 3Eh
	jmp	short ENC_SEGMENT_PREFIX

; INS_SEGSS: the SEGSS instruction.
INS_SEGSS:	mov	al, 36h
	jmp	short ENC_SEGMENT_PREFIX

; INS_SEGES: the SEGES instruction.
INS_SEGES:	mov	al, 26h
	jmp	short ENC_SEGMENT_PREFIX

; INS_SEGFS: the SEGFS instruction.
INS_SEGFS:	mov	al, 64h
	jmp	short ENC_SEGMENT_PREFIX

; INS_SEGGS: the SEGGS instruction.
INS_SEGGS:	mov	al, 65h

; ENC_SEGMENT_PREFIX: the encoder of the segment-override prefixes: SEGCS, SEGDS, SEGES, SEGFS,
; SEGGS and SEGSS; the rest of the line is then dispatched as a statement of its own.
ENC_SEGMENT_PREFIX:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	@@1
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_SEGMENT_PREFIX_BODY
	mov	byte ptr ds:[PREFIX_EMITTED], 0FFh
@@1:	jmp	word ptr ds:[STATEMENT_DISPATCHER]

; INS_RET: the RET instruction: near or far by the current procedure (RSF_FAR_PROC).
; With an operand RET_OPERAND emits the pop-count form (C2h/CAh); without one, inside a procedure
; (RSF_IN_PROC) with a language (PROCF_LANGUAGE_GIVEN) the procedure's exit code
; (EMIT_EPILOG), otherwise C3h/CBh.
INS_RET:	call	EMIT_PENDING_PROLOG
	jne	INS_RET_SKIP
	call	PARSE_OPERAND
	jne	@@3
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	jne	@@1
	mov	cl, 0C2h
	jmp	short @@2
@@1:	mov	cl, 0CAh
@@2:	call	RET_OPERAND
	jmp	END_OF_STATEMENT
@@3:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_IN_PROC
	je	@@4
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_LANGUAGE_GIVEN
	je	@@4
	call	EMIT_EPILOG
	jmp	END_OF_STATEMENT
@@4:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	jne	@@5
	mov	cl, 0C3h
	jmp	short @@6
@@5:	mov	cl, 0CBh
@@6:	call	EMIT_OPCODE_CL
	jmp	END_OF_STATEMENT

; INS_RET_SKIP: skip the rest of the line: a jump island placed after INS_RET.
INS_RET_SKIP:	jmp	SKIP_REST_OF_LINE

; INS_RETCODE: the RETCODE instruction: RETF when the model has far code (MODELF_FAR_CODE:
; MEDIUM, LARGE, HUGE, TCHUGE and TPASCAL), else RETN.
INS_RETCODE:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_FAR_CODE
	jne	INS_RETF

; INS_RETN: the RETN instruction.
INS_RETN:	mov	al, 0C2h
	jmp	short ENC_EXPLICIT_RET

; INS_RETF: the RETF instruction.
INS_RETF:	mov	al, 0CAh

; ENC_EXPLICIT_RET: the encoder of the returns with a stated distance: RETN (AL 0C2h), RETF (AL
; 0CAh), and RETCODE through one of them. With an operand RET_OPERAND emits the pop-count form
; (C2h/CAh); without one the plain return (C3h/CBh). Unlike INS_RET it never emits the procedure's
; exit code.
ENC_EXPLICIT_RET:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_RET_SKIP
	call	PARSE_OPERAND
	jne	@@1
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	RET_OPERAND
	jmp	END_OF_STATEMENT
@@1:	mov	cl, byte ptr ds:[ENCODER_CODE]
	or	cl, 1
	call	EMIT_OPCODE_CL
	jmp	END_OF_STATEMENT

; INS_JMP: the JMP instruction.
INS_JMP:	call	EMIT_PENDING_PROLOG
	jne	INS_RET_SKIP
	call	NEED_OPERAND
	call	ENC_JMP
	jmp	END_OF_STATEMENT

; INS_JA: the JA and JNBE instructions.
INS_JA:	mov	al, 77h
	jmp	short ENC_JCC

; INS_JBE: the JBE and JNA instructions.
INS_JBE:	mov	al, 76h
	jmp	short ENC_JCC

; INS_JB: the JB, JNAE and JC instructions.
INS_JB:	mov	al, 72h
	jmp	short ENC_JCC

; INS_JAE: the JAE, JNB and JNC instructions.
INS_JAE:	mov	al, 73h
	jmp	short ENC_JCC

; INS_JE: the JE and JZ instructions.
INS_JE:	mov	al, 74h
	jmp	short ENC_JCC

; INS_JNE: the JNE and JNZ instructions.
INS_JNE:	mov	al, 75h
	jmp	short ENC_JCC

; INS_JG: the JG and JNLE instructions.
INS_JG:	mov	al, 7Fh
	jmp	short ENC_JCC

; INS_JLE: the JLE and JNG instructions.
INS_JLE:	mov	al, 7Eh
	jmp	short ENC_JCC

; INS_JL: the JL and JNGE instructions.
INS_JL:	mov	al, 7Ch
	jmp	short ENC_JCC

; INS_JGE: the JGE and JNL instructions.
INS_JGE:	mov	al, 7Dh
	jmp	short ENC_JCC

; INS_JO: the JO instruction.
INS_JO:	mov	al, 70h
	jmp	short ENC_JCC

; INS_JNO: the JNO instruction.
INS_JNO:	mov	al, 71h
	jmp	short ENC_JCC

; INS_JS: the JS instruction.
INS_JS:	mov	al, 78h
	jmp	short ENC_JCC

; INS_JNS: the JNS instruction.
INS_JNS:	mov	al, 79h
	jmp	short ENC_JCC

; INS_JNP: the JNP and JPO instructions.
INS_JNP:	mov	al, 7Bh
	jmp	short ENC_JCC

; INS_JP: the JP and JPE instructions.
INS_JP:	mov	al, 7Ah
; ENC_JCC: a conditional jump, its opcode in AL: one operand encoded by ENC_JCC_BODY.
ENC_JCC:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_LOOP_SKIP
	call	NEED_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_JCC_BODY
	jmp	END_OF_STATEMENT

; INS_LOOP: the LOOP instruction.
INS_LOOP:	mov	al, 0E2h
	jmp	short ENC_LOOP

; INS_LOOPE: the LOOPE and LOOPZ instructions.
INS_LOOPE:	mov	al, 0E1h
	jmp	short ENC_LOOP

; INS_LOOPNE: the LOOPNE and LOOPNZ instructions.
INS_LOOPNE:	mov	al, 0E0h

; ENC_LOOP: the encoder of the loops: LOOP, LOOPE and LOOPNE.
ENC_LOOP:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_LOOP_SKIP
	call	NEED_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_LOOP_BODY
	jmp	END_OF_STATEMENT
; ENC_LOOP_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump island for the
; jumps, loops and MOV.
ENC_LOOP_SKIP:	jmp	SKIP_REST_OF_LINE

; INS_JCXZ: the JCXZ instruction.
INS_JCXZ:	mov	al, 0E3h
	jmp	short ENC_LOOP_16

; INS_LOOPW: the LOOPW instruction.
INS_LOOPW:	mov	al, 0E2h
	jmp	short ENC_LOOP_16

; INS_LOOPWE: the LOOPWE and LOOPWZ instructions.
INS_LOOPWE:	mov	al, 0E1h
	jmp	short ENC_LOOP_16

; INS_LOOPWNE: the LOOPWNE and LOOPWNZ instructions.
INS_LOOPWNE:	mov	al, 0E0h
; ENC_LOOP_16: a 16-bit-address LOOPW-family or JCXZ instruction, its opcode in AL: one operand
; encoded by ENC_LOOP_16_BODY.
ENC_LOOP_16:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_LOOP_SKIP
	call	NEED_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_LOOP_16_BODY
	jmp	END_OF_STATEMENT

; INS_MOV: the MOV instruction.
INS_MOV:	call	EMIT_PENDING_PROLOG
	jne	ENC_LOOP_SKIP
	call	PARSE_TWO_OPERANDS
	call	ENC_MOV
	jmp	END_OF_STATEMENT

; DIR_PCT_NEWPAGE: the %NEWPAGE directive.
DIR_PCT_NEWPAGE:	call	DIRECTIVE_START_LIST
	jne	DIR_PAGE_SKIP
	push	si
	call	far ptr LIST_PAGE_BREAK
	pop	si
	jmp	END_OF_STATEMENT

; DIR_PAGE: the PAGE directive.
DIR_PAGE:	call	DIRECTIVE_START_LIST
	jne	DIR_PAGE_SKIP
	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_PLUS]
	jne	PAGE_SIZE
	add	si, 2
	call	NEXT_TOKEN
	jne	@@1
	sub	si, 2
	jmp	short PAGE_SIZE
@@1:	push	si
	call	far ptr LIST_NEXT_SECTION
	pop	si
	jmp	END_OF_STATEMENT
@@2:	push	si
	call	far ptr LIST_PAGE_BREAK
	pop	si
	jmp	END_OF_STATEMENT
; DIR_PAGE_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START_LIST stops the directive (or after PAGE's
; operands): a jump island for PAGE and %PAGESIZE.
DIR_PAGE_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_PCT_PAGESIZE: the %PAGESIZE directive.
DIR_PCT_PAGESIZE:	call	DIRECTIVE_START_LIST
	jne	DIR_PAGE_SKIP

; PAGE_SIZE: PAGE's operands: the page length, then (after a comma) its width.
PAGE_SIZE:	call	PARSE_OPERAND
	jne	@@1
	call	OPERAND_VALUE
	push	si
	mov	cx, ax
	call	far ptr SET_PAGE_LENGTH
	pop	si
@@1:	call	NEXT_TOKEN
	jne	DIR_PAGE_SKIP
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@2
	add	si, 2
	call	PARSE_OPERAND
	jne	@@2
	call	OPERAND_VALUE
	push	si
	mov	cx, ax
	call	far ptr SET_PAGE_WIDTH
	pop	si
@@2:	jmp	END_OF_STATEMENT

; DIR_TITLE: the TITLE directive.
DIR_TITLE:	call	DIRECTIVE_START_CTL
	jne	ERROR_NEED_QUOTED_RET
	call	RESTART_STATEMENT
	call	REST_OF_LINE
	je	TITLE_TEXT
	xor	cx, cx
	jmp	short TITLE_TEXT

; DIR_PCT_TITLE: the %TITLE directive.
DIR_PCT_TITLE:	call	DIRECTIVE_START_CTL
	jne	DIR_PAGE_SKIP
	call	NEXT_TOKEN
	jne	ERROR_NEED_QUOTED
	call	LINE_END_OR_DIGIT_NAME
	jne	ERROR_NEED_QUOTED
	add	si, 2
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	xor	ah, ah
	call	NUMBER_VALUE

; TITLE_TEXT, SUBTITLE_TEXT: TITLE's and SUBTTL's text: kept (the title at PAGE_TITLE) and given to
; the listing.
TITLE_TEXT:	push	si
	mov	si, bx
	push	ss
	pop	es
	mov	di, PAGE_TITLE
	mov	word ptr ds:[TITLE_LENGTH], cx
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	pop	si
	jmp	END_OF_STATEMENT

; ERROR_NEED_QUOTED: "Need quoted string".
ERROR_NEED_QUOTED:	mov	cx, E_NEED_QUOTED_STRING
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
; ERROR_NEED_QUOTED_RET: a return placed after ERROR_NEED_QUOTED: TITLE's and SUBTTL's exit when
; DIRECTIVE_START_LIST stops the directive.
ERROR_NEED_QUOTED_RET:	ret

; DIR_SUBTTL: the SUBTTL directive.
DIR_SUBTTL:	call	DIRECTIVE_START_LIST
	jne	ERROR_NEED_QUOTED_RET
	call	RESTART_STATEMENT
	call	REST_OF_LINE
	je	SUBTITLE_TEXT
	xor	cx, cx
	jmp	short SUBTITLE_TEXT

; DIR_PCT_SUBTTL: the %SUBTTL directive.
DIR_PCT_SUBTTL:	call	DIRECTIVE_START_LIST
	je	@@1
	jmp	DIR_PCT_BIN_SKIP
@@1:	call	NEXT_TOKEN
	jne	ERROR_NEED_QUOTED
	call	LINE_END_OR_DIGIT_NAME
	jne	ERROR_NEED_QUOTED
	add	si, 2
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	xor	ah, ah
	call	NUMBER_VALUE
SUBTITLE_TEXT:	mov	di, bx
	push	ss
	pop	es
	call	far ptr SET_SUBTITLE
	jmp	END_OF_STATEMENT

; DIR_PCT_DEPTH: the %DEPTH directive.
DIR_PCT_DEPTH:	call	DIRECTIVE_START_LIST
	jne	DIR_PCT_BIN_SKIP
	call	NEED_OPERAND
	call	OPERAND_VALUE
	push	si
	mov	cx, ax
	call	far ptr SET_DEPTH_WIDTH
	pop	si
	jmp	END_OF_STATEMENT

; DIR_PCT_LINUM: the %LINUM directive.
DIR_PCT_LINUM:	call	DIRECTIVE_START_LIST
	jne	DIR_PCT_BIN_SKIP
	call	NEED_OPERAND
	call	OPERAND_VALUE
	push	si
	mov	cx, ax
	call	far ptr SET_LINUM_WIDTH
	pop	si
	jmp	END_OF_STATEMENT

; DIR_PCT_PCNT: the %PCNT directive.
DIR_PCT_PCNT:	call	DIRECTIVE_START_LIST
	jne	DIR_PCT_BIN_SKIP
	call	NEED_OPERAND
	call	OPERAND_VALUE
	push	si
	mov	cx, ax
	call	far ptr SET_PCNT_WIDTH
	pop	si
	jmp	END_OF_STATEMENT

; DIR_PCT_BIN: the %BIN directive.
DIR_PCT_BIN:	call	DIRECTIVE_START_LIST
	jne	DIR_PCT_BIN_SKIP
	call	NEED_OPERAND
	call	OPERAND_VALUE
	push	si
	mov	cx, ax
	call	far ptr SET_BIN_WIDTH
	pop	si
	jmp	END_OF_STATEMENT
; DIR_PCT_BIN_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START_LIST stops the directive: a jump island
; for the listing-format directives (%SUBTTL, %PCNT, %BIN, %TEXT ...).
DIR_PCT_BIN_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_PCT_TEXT: the %TEXT directive.
DIR_PCT_TEXT:	call	DIRECTIVE_START_LIST
	jne	DIR_PCT_BIN_SKIP
	call	NEED_OPERAND
	call	OPERAND_VALUE
	push	si
	mov	cx, ax
	call	far ptr SET_TEXT_WIDTH
	pop	si
	jmp	END_OF_STATEMENT

; DIR_PCT_TABSIZE: the %TABSIZE directive.
DIR_PCT_TABSIZE:	call	DIRECTIVE_START_LIST
	jne	DIR_PCT_BIN_SKIP
	call	NEED_OPERAND
	call	OPERAND_VALUE
	push	si
	mov	cx, ax
	call	far ptr SET_TAB_SIZE
	pop	si
	jmp	END_OF_STATEMENT

; DIR_PCT_TRUNC: the %TRUNC directive.
DIR_PCT_TRUNC:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_BIN_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_TRUNCATE
	jmp	END_OF_STATEMENT

; DIR_PCT_NOTRUNC: the %NOTRUNC directive.
DIR_PCT_NOTRUNC:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_BIN_SKIP
	and	word ptr ds:[LISTING_FLAGS], not LISTF_TRUNCATE
	jmp	END_OF_STATEMENT

; DIR_PCT_SYMS: the %SYMS directive.
DIR_PCT_SYMS:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_CREFUREF_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_SYMBOLS
	jmp	END_OF_STATEMENT

; DIR_PCT_NOSYMS: the %NOSYMS directive.
DIR_PCT_NOSYMS:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_CREFUREF_SKIP
	and	word ptr ds:[LISTING_FLAGS], not LISTF_SYMBOLS
	jmp	END_OF_STATEMENT

; DIR_PCT_CREFALL: the %CREFALL directive.
DIR_PCT_CREFALL:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_CREFUREF_SKIP
	and	word ptr ds:[LISTING_FLAGS], not (LISTF_ONLY_UNREFERENCED+LISTF_ONLY_REFERENCED)
	jmp	END_OF_STATEMENT

; DIR_PCT_CREFREF: the %CREFREF directive.
DIR_PCT_CREFREF:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_CREFUREF_SKIP
	and	word ptr ds:[LISTING_FLAGS], not LISTF_ONLY_UNREFERENCED
	or	word ptr ds:[LISTING_FLAGS], LISTF_ONLY_REFERENCED
	jmp	END_OF_STATEMENT

; DIR_PCT_CREFUREF: the %CREFUREF directive.
DIR_PCT_CREFUREF:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_CREFUREF_SKIP
	and	word ptr ds:[LISTING_FLAGS], not LISTF_ONLY_REFERENCED
	or	word ptr ds:[LISTING_FLAGS], LISTF_ONLY_UNREFERENCED
	jmp	END_OF_STATEMENT
; DIR_PCT_CREFUREF_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START_CTL stops the directive (or %NOCREF
; names outside pass 1): a jump island for the %CREF directives.
DIR_PCT_CREFUREF_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_PCT_CREF: the %CREF and .CREF directives.
DIR_PCT_CREF:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_CREFUREF_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_CREF+LISTF_CREF_COLUMN
	jmp	END_OF_STATEMENT

; DIR_PCT_NOCREF: the %NOCREF and .XCREF directives.
DIR_PCT_NOCREF:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_CREFUREF_SKIP
	call	NEXT_TOKEN_RAW
	jne	NOCREF_ALL
	call	NOT_A_NAME
	je	NOCREF_ALL
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	DIR_PCT_CREFUREF_SKIP
	mov	bx, offset NOCREF_NAME
	call	PARSE_LIST
	jmp	END_OF_STATEMENT

; RETURN_NOT_ZERO_2: return with the zero flag clear.
RETURN_NOT_ZERO_2:	xor	al, al
	dec	al
; DIR_PCT_NOCREF_RET: a return: NOCREF_NAME's exit at the end of the line.
DIR_PCT_NOCREF_RET:	ret
; NOCREF_ALL: %NOCREF without names: cross-referencing stopped ([LISTING_FLAGS] bit 10
; cleared).
NOCREF_ALL:	and	word ptr ds:[LISTING_FLAGS], not LISTF_CREF
	jmp	END_OF_STATEMENT

; NOCREF_NAME: the PARSE_LIST item routine for %NOCREF's names (BX NOCREF_NAME, in the listing pass
; only): each name gets a cross-reference entry of kind 2 (FAR_XREF_NOTE_NOCREF), zero flag set;
; zero flag clear at the end of the line or for a word that is not a name.
NOCREF_NAME:	call	NEXT_TOKEN_RAW
	jne	DIR_PCT_NOCREF_RET
	mov	ax, dx
	call	NOT_A_NAME
	je	RETURN_NOT_ZERO_2
	add	si, 2
	push	si
	call	far ptr FAR_XREF_NOTE_NOCREF
	pop	si
	xor	al, al
	ret

; DIR_PCT_TOC: the %TOC directive.
DIR_PCT_TOC:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_PUSHLCTL_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_TOC
	jmp	END_OF_STATEMENT

; DIR_PCT_NOTOC: the %NOTOC directive.
DIR_PCT_NOTOC:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_PUSHLCTL_SKIP
	and	word ptr ds:[LISTING_FLAGS], not LISTF_TOC
	jmp	END_OF_STATEMENT

; DIR_PCT_PUSHLCTL: the %PUSHLCTL directive.
DIR_PCT_PUSHLCTL:	call	DIRECTIVE_START_LIST
	jne	DIR_PCT_PUSHLCTL_SKIP
	mov	al, byte ptr ds:[LISTCTL_DEPTH]
	cmp	al, 10h
	je	DIR_PCT_PUSHLCTL_DONE
	xor	ah, ah
	shl	ax, 1
	mov	bx, ax
	mov	ax, word ptr ds:[LISTING_FLAGS]
	mov	word ptr [bx+LISTING_CONTROL_STACK], ax
	inc	byte ptr ds:[LISTCTL_DEPTH]
; DIR_PCT_PUSHLCTL_DONE: END_OF_STATEMENT: %PUSHLCTL's and %POPLCTL's exit (also when the stack is
; full or empty).
DIR_PCT_PUSHLCTL_DONE:	jmp	END_OF_STATEMENT
; DIR_PCT_PUSHLCTL_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START_CTL/LIST stops the directive: a jump
; island for the listing-control directives.
DIR_PCT_PUSHLCTL_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_PCT_POPLCTL: the %POPLCTL directive.
DIR_PCT_POPLCTL:	call	DIRECTIVE_START_LIST
	jne	DIR_PCT_PUSHLCTL_SKIP
	mov	al, byte ptr ds:[LISTCTL_DEPTH]
	and	al, al
	je	DIR_PCT_PUSHLCTL_DONE
	dec	al
	xor	ah, ah
	shl	ax, 1
	mov	bx, ax
	mov	ax, word ptr [bx+LISTING_CONTROL_STACK]
	mov	word ptr ds:[LISTING_FLAGS], ax
	dec	byte ptr ds:[LISTCTL_DEPTH]
	jmp	END_OF_STATEMENT

; DIR_DOT_XALL: the .XALL directive.
DIR_DOT_XALL:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_PUSHLCTL_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_MACROS
	and	word ptr ds:[LISTING_FLAGS], not LISTF_ALL_MACRO_LINES
	jmp	END_OF_STATEMENT

; DIR_PCT_MACS: the %MACS and .LALL directives.
DIR_PCT_MACS:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_PUSHLCTL_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_MACROS+LISTF_ALL_MACRO_LINES
	jmp	END_OF_STATEMENT

; DIR_PCT_NOMACS: the %NOMACS and .SALL directives.
DIR_PCT_NOMACS:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_PUSHLCTL_SKIP
	and	word ptr ds:[LISTING_FLAGS], -9
	jmp	END_OF_STATEMENT

; DIR_PCT_CTLS: the %CTLS directive.
DIR_PCT_CTLS:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_PUSHLCTL_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_CONTROLS
	jmp	END_OF_STATEMENT

; DIR_PCT_NOCTLS: the %NOCTLS directive.
DIR_PCT_NOCTLS:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_PUSHLCTL_SKIP
	and	word ptr ds:[LISTING_FLAGS], -3
	jmp	END_OF_STATEMENT

; DIR_PCT_CONDS: the %CONDS and .LFCOND directives.
DIR_PCT_CONDS:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_NOINCL_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_FALSE_CONDS
	jmp	END_OF_STATEMENT

; DIR_PCT_NOCONDS: the %NOCONDS and .SFCOND directives.
DIR_PCT_NOCONDS:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_NOINCL_SKIP
	and	word ptr ds:[LISTING_FLAGS], not LISTF_FALSE_CONDS
	jmp	END_OF_STATEMENT

; DIR_DOT_TFCOND: the .TFCOND directive.
DIR_DOT_TFCOND:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_NOINCL_SKIP
	xor	word ptr ds:[LISTING_FLAGS], LISTF_FALSE_CONDS
	jmp	END_OF_STATEMENT

; DIR_PCT_INCL: the %INCL directive.
DIR_PCT_INCL:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_NOINCL_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_INCLUDES
	jmp	END_OF_STATEMENT

; DIR_PCT_NOINCL: the %NOINCL directive.
DIR_PCT_NOINCL:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_NOINCL_SKIP
	and	word ptr ds:[LISTING_FLAGS], -5
	jmp	END_OF_STATEMENT

; DIR_PCT_NOINCL_SKIP: skip the rest of the line: a jump island placed after DIR_PCT_NOINCL.
DIR_PCT_NOINCL_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_PCT_LIST: the %LIST and .LIST directives.
DIR_PCT_LIST:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_NOINCL_SKIP
	or	word ptr ds:[LISTING_FLAGS], LISTF_LIST
	jmp	END_OF_STATEMENT

; DIR_PCT_NOLIST: the %NOLIST and .XLIST directives.
DIR_PCT_NOLIST:	call	DIRECTIVE_START_CTL
	jne	DIR_PCT_NOINCL_SKIP
	and	word ptr ds:[LISTING_FLAGS], -2
	jmp	END_OF_STATEMENT

; DIR_DOSSEG: the DOSSEG directive.
DIR_DOSSEG:	call	DIRECTIVE_START
	jne	DIR_PCT_NOINCL_SKIP
	call	NOTE_DOSSEG
	jmp	END_OF_STATEMENT

; DIR_STARTUPCODE: the STARTUPCODE and .STARTUP directives.
DIR_STARTUPCODE:	call	DIRECTIVE_START
	jne	DIR_PCT_NOINCL_SKIP
	cmp	byte ptr ds:[STARTUP_SEEN], 0
	jne	@@1
	call	EMIT_STARTUP
	mov	byte ptr ds:[STARTUP_SEEN], 0FFh
	jmp	END_OF_STATEMENT
@@1:	mov	cx, E_SECOND_STARTUPCODE
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT

; DIR_MODEL: the MODEL and .MODEL directives.
DIR_MODEL:	call	DIRECTIVE_START
	jne	DIR_PCT_NOINCL_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	@@1
	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT
@@1:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], 0
	mov	byte ptr ds:[MODEL_PROLOG_TYPE], 0
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], not (RSF_FARSTACK+RSF_TPASCAL)

; MODEL_ARGUMENTS: the MODEL directive's words: the next word is looked up among the 10 keywords at
; MODEL_SLOTS (FARSTACK, NEARSTACK, TINY, SMALL, MEDIUM, COMPACT, LARGE, HUGE, TCHUGE, TPASCAL) and
; its handler in MODEL_WORD_HANDLERS is jumped to. FARSTACK and NEARSTACK come back here for the
; next word; the models other than TPASCAL go on at MODEL_DGROUP, which after a comma parses the
; prolog type and language (and after a second comma a stack option); TPASCAL sets up its segments
; itself and ends the statement. A missing or unknown word is "Invalid model type".
MODEL_ARGUMENTS:	call	NEXT_TOKEN
	jne	@@1
	add	si, 2
	push	ss
	pop	es
	mov	di, MODEL_SLOTS
	mov	cx, E_NEED_ADDRESS_OR_REGISTER
	repne scasw
	jne	@@1
	mov	bx, 9
	sub	bx, cx
	shl	bx, 1
	jmp	word ptr [bx+MODEL_WORD_HANDLERS]
@@1:	mov	cx, E_INVALID_MODEL_TYPE
	jmp	ERROR_REPORT

; MODEL_FARSTACK: the model or option FARSTACK of the MODEL directive.
MODEL_FARSTACK:	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FARSTACK
	jmp	MODEL_ARGUMENTS

; MODEL_NEARSTACK: the model or option NEARSTACK of the MODEL directive.
MODEL_NEARSTACK:	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], not RSF_FARSTACK
	jmp	MODEL_ARGUMENTS

; MODEL_TINY: the model or option TINY of the MODEL directive.
MODEL_TINY:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN+MODELF_TINY
	mov	byte ptr ds:[CODESIZE_TEXT], '0'
	mov	byte ptr ds:[DATASIZE_TEXT], '0'
	mov	byte ptr ds:[MODEL_TEXT], '1'
	jmp	MODEL_DGROUP

; MODEL_SMALL: the model or option SMALL of the MODEL directive.
MODEL_SMALL:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	mov	byte ptr ds:[CODESIZE_TEXT], '0'
	mov	byte ptr ds:[DATASIZE_TEXT], '0'
	mov	byte ptr ds:[MODEL_TEXT], '2'
	jmp	short MODEL_DGROUP

; MODEL_MEDIUM: the model or option MEDIUM of the MODEL directive.
MODEL_MEDIUM:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN+MODELF_FAR_CODE
	mov	byte ptr ds:[CODESIZE_TEXT], '1'
	mov	byte ptr ds:[DATASIZE_TEXT], '0'
	mov	byte ptr ds:[MODEL_TEXT], '4'
	jmp	short MODEL_DGROUP

; MODEL_COMPACT: the model or option COMPACT of the MODEL directive.
MODEL_COMPACT:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN+MODELF_FAR_DATA
	mov	byte ptr ds:[CODESIZE_TEXT], '0'
	mov	byte ptr ds:[DATASIZE_TEXT], '1'
	mov	byte ptr ds:[MODEL_TEXT], '3'
	jmp	short MODEL_DGROUP

; MODEL_LARGE: the model or option LARGE of the MODEL directive.
MODEL_LARGE:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN+MODELF_FAR_CODE+MODELF_FAR_DATA
	mov	byte ptr ds:[CODESIZE_TEXT], '1'
	mov	byte ptr ds:[DATASIZE_TEXT], '1'
	mov	byte ptr ds:[MODEL_TEXT], '5'
	jmp	short MODEL_DGROUP

; MODEL_HUGE: the model or option HUGE of the MODEL directive.
MODEL_HUGE:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN+MODELF_FAR_CODE+MODELF_FAR_DATA
	mov	byte ptr ds:[CODESIZE_TEXT], '1'
	mov	byte ptr ds:[DATASIZE_TEXT], '2'
	mov	byte ptr ds:[MODEL_TEXT], '6'
	jmp	short MODEL_DGROUP

; MODEL_TCHUGE: the model or option TCHUGE of the MODEL directive.
MODEL_TCHUGE:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN+MODELF_FAR_CODE+MODELF_FAR_DATA+MODELF_TCHUGE
	mov	byte ptr ds:[CODESIZE_TEXT], '1'
	mov	byte ptr ds:[DATASIZE_TEXT], '2'
	mov	byte ptr ds:[MODEL_TEXT], '7'
; MODEL_DGROUP: the common end of the MODEL handlers other than TPASCAL: the model's text equates
; (MODEL_SYMBOLS); unless TCHUGE (MODELF_TCHUGE), the group DGROUP defined
; (CHECK_GROUP_NAME; when the name DGROUP is taken by another kind of symbol all the segment work
; below is skipped) and @data set to it; @code set to DGROUP (kept only in the tiny model, where
; OPEN_CODESEG does not reset it); the code and data segments opened and closed again and the
; @-equates updated. Then the optional ", language" (with its prolog type: MODEL_PROLOG_TYPE, the
; language bits ORed into MODEL_AND_LANGUAGE, PROC_LANGUAGE_FLAGS; else "Missing or illegal language
; ID") and after it ", FARSTACK" or ", NEARSTACK" (through MODEL_STACKOPT_HANDLERS; else "Invalid
; model type"), ending in MODEL_ASSUMES.
MODEL_DGROUP:	call	MODEL_SYMBOLS
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TCHUGE
	jne	@@1
	mov	ax, word ptr ds:[SYM_DGROUP]
	call	far ptr HANDLE_ADDRESS
	call	CHECK_GROUP_NAME
	jne	@@2
	call	XREF_DEF_IF_LISTING
	call	DEFINE_GROUP_SYMBOL
	mov	ax, word ptr ds:[SYM_DATA]
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[SYM_DGROUP]
	call	SET_TEXT_EQUATE
@@1:	mov	ax, word ptr ds:[SYM_CODE]
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[SYM_DGROUP]
	call	SET_TEXT_EQUATE
	call	OPEN_CODESEG
	call	OPEN_DATASEG
	call	CLOSE_SIMPLIFIED_SEGMENT
	call	UPDATE_SEGMENT_EQUATES
@@2:	call	NEXT_TOKEN
	jne	MODEL_ASSUMES
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	MODEL_ASSUMES
	add	si, 2
	call	PARSE_PROLOG_TYPE_TOKEN
	call	PARSE_LANGUAGE_TOKEN
	jne	@@3
	mov	al, byte ptr ds:[PARSED_PROLOG_TYPE]
	mov	byte ptr ds:[MODEL_PROLOG_TYPE], al
	mov	al, byte ptr ds:[PARSED_LANGUAGE]
	or	byte ptr ds:[MODEL_AND_LANGUAGE], al
	and	al, MODELF_LANGUAGE_GIVEN+MODELF_CALLEE_POPS
	or	al, byte ptr ds:[MODEL_PROLOG_TYPE]
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], al
	call	NEXT_TOKEN
	jne	MODEL_ASSUMES
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	MODEL_ASSUMES
	add	si, 2
	call	NEXT_TOKEN
	jne	@@4
	push	ss
	pop	es
	mov	di, MODEL_SLOTS
	mov	cx, E_NEED_EXPRESSION
	repne scasw
	jne	@@4
	add	si, 2
	mov	bx, 1
	sub	bx, cx
	shl	bx, 1
	jmp	word ptr [bx+MODEL_STACKOPT_HANDLERS]
@@3:	mov	cx, E_BAD_LANGUAGE
	jmp	ERROR_REPORT
@@4:	mov	cx, E_INVALID_MODEL_TYPE
	jmp	ERROR_REPORT
STACKOPT_NEARSTACK	label	near
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], not RSF_FARSTACK
	jmp	short MODEL_ASSUMES
STACKOPT_FARSTACK	label	near
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FARSTACK
; MODEL_ASSUMES: after MODEL: ASSUME DS and SS to DGROUP (SS to nothing with FARSTACK), and CS too
; in the tiny model (MODELF_TINY); in the TCHUGE model (MODELF_TCHUGE) DS and SS
; to nothing.
MODEL_ASSUMES	label	near
@@5:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TCHUGE
	jne	@@9
	mov	ax, word ptr ds:[SYM_DGROUP]
	mov	dx, ax
	call	TERM_SYMBOL
	push	es
	push	bp
	mov	cx, word ptr ds:[REG_DS]
	call	ASSUME_ITEM_VALUE
	pop	bp
	pop	es
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FARSTACK
	jne	@@6
	push	es
	push	bp
	mov	cx, word ptr ds:[REG_SS]
	call	ASSUME_ITEM_VALUE
	pop	bp
	pop	es
	jmp	short @@7
@@6:	push	es
	push	bp
	call	NEW_OPERAND
	mov	cx, word ptr ds:[REG_SS]
	call	ASSUME_ITEM_VALUE
	pop	bp
	pop	es
@@7:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TINY
	je	@@8
	mov	cx, word ptr ds:[REG_CS]
	call	ASSUME_ITEM_VALUE
@@8:	jmp	END_OF_STATEMENT
@@9:	call	NEW_OPERAND
	mov	cx, word ptr ds:[REG_DS]
	push	es
	push	bp
	call	ASSUME_ITEM_VALUE
	pop	bp
	pop	es
	mov	cx, word ptr ds:[REG_SS]
	call	ASSUME_ITEM_VALUE
	jmp	END_OF_STATEMENT

; MODEL_TPASCAL: the model or option TPASCAL of the MODEL directive.
MODEL_TPASCAL:	mov	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN+MODELF_FAR_CODE+MODELF_LANGUAGE_GIVEN+MODELF_CALLEE_POPS
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_LANGUAGE_GIVEN+PROCF_CALLEE_POPS
	mov	byte ptr ds:[MODEL_PROLOG_TYPE], 0
	mov	byte ptr ds:[CODESIZE_TEXT], '0'
	mov	byte ptr ds:[DATASIZE_TEXT], '1'
	mov	byte ptr ds:[MODEL_TEXT], '0'
	call	MODEL_SYMBOLS
	call	OPEN_CODESEG
	call	OPEN_DATASEG
	call	CLOSE_SIMPLIFIED_SEGMENT
	call	UPDATE_SEGMENT_EQUATES
	mov	ax, word ptr ds:[SYM_DATA]
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[SYM_DATA_CLASS]
	call	SET_TEXT_EQUATE
	mov	ax, word ptr ds:[SYM_DATA_CLASS]
	mov	dx, ax
	call	TERM_SYMBOL
	mov	cx, word ptr ds:[REG_DS]
	call	ASSUME_ITEM_VALUE
	jmp	END_OF_STATEMENT

; MODEL_SYMBOLS: after MODEL: the text equates @CodeSize, @DataSize and @Model, each from the
; one-digit text the model handler stored at CODESIZE_TEXT, DATASIZE_TEXT and MODEL_TEXT.
MODEL_SYMBOLS:	mov	bx, CODESIZE_TEXT
	mov	cx, 1
	call	ADD_DIGIT_NAME
	push	ax
	mov	ax, word ptr ds:[SYM_CODESIZE]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	SET_TEXT_EQUATE
	mov	bx, DATASIZE_TEXT
	mov	cx, 1
	call	ADD_DIGIT_NAME
	push	ax
	mov	ax, word ptr ds:[SYM_DATASIZE]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	SET_TEXT_EQUATE
	mov	bx, MODEL_TEXT
	mov	cx, 1
	call	ADD_DIGIT_NAME
	push	ax
	mov	ax, word ptr ds:[SYM_MODEL]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	jmp	SET_TEXT_EQUATE

; DIR_CODESEG: the CODESEG and .CODE directives.
DIR_CODESEG:	call	DIRECTIVE_START
	jne	DIR_FARDATA_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	DIR_FARDATA_ERROR_2
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	DIR_FARDATA_ERROR
	call	OPEN_CODESEG
	call	UPDATE_SEGMENT_EQUATES
	jmp	END_OF_STATEMENT

; DIR_STACK: the STACK and .STACK directives.
DIR_STACK:	call	DIRECTIVE_START
	jne	DIR_FARDATA_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	DIR_FARDATA_ERROR_2
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	DIR_FARDATA_ERROR
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@1
	call	CLOSE_SIMPLIFIED_SEGMENT
@@1:	call	OPEN_STACKSEG
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@2
	call	CLOSE_SIMPLIFIED_SEGMENT
@@2:	call	UPDATE_SEGMENT_EQUATES
	jmp	END_OF_STATEMENT

; DIR_FARDATA: the FARDATA and .FARDATA directives.
DIR_FARDATA:	call	DIRECTIVE_START
	jne	DIR_FARDATA_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	DIR_FARDATA_ERROR_2
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	DIR_FARDATA_ERROR
	call	OPEN_FARDATA
	call	UPDATE_SEGMENT_EQUATES
	jmp	END_OF_STATEMENT
; DIR_FARDATA_ERROR: "Model must be specified first": the simplified segment directives with no
; MODEL yet.
DIR_FARDATA_ERROR:	mov	cx, E_MODEL_MUST_BE_SPECIFIED
	jmp	ERROR_REPORT
; DIR_FARDATA_ERROR_2: "Directive not allowed inside structure definition": the simplified segment
; directives inside a structure.
DIR_FARDATA_ERROR_2:	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT
; DIR_FARDATA_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START stops the directive: a jump island for
; the simplified segment directives.
DIR_FARDATA_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_UFARDATA: the UFARDATA and .FARDATA? directives.
DIR_UFARDATA:	call	DIRECTIVE_START
	jne	DIR_FARDATA_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	DIR_FARDATA_ERROR_2
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	DIR_FARDATA_ERROR
	call	OPEN_UFARDATA
	call	UPDATE_SEGMENT_EQUATES
	jmp	END_OF_STATEMENT

; DIR_DATASEG: the DATASEG and .DATA directives.
DIR_DATASEG:	call	DIRECTIVE_START
	jne	DIR_FARDATA_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	DIR_FARDATA_ERROR_2
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	DIR_FARDATA_ERROR
	call	OPEN_DATASEG
	call	UPDATE_SEGMENT_EQUATES
	jmp	END_OF_STATEMENT

; DIR_UDATASEG: the UDATASEG and .DATA? directives.
DIR_UDATASEG:	call	DIRECTIVE_START
	jne	DIR_FARDATA_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	DIR_FARDATA_ERROR_2
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	DIR_FARDATA_ERROR
	call	OPEN_UDATASEG
	call	UPDATE_SEGMENT_EQUATES
	jmp	END_OF_STATEMENT

; DIR_CONST: the CONST and .CONST directives.
DIR_CONST:	call	DIRECTIVE_START
	jne	DIR_FARDATA_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	DIR_FARDATA_ERROR_2
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	DIR_FARDATA_ERROR
	call	OPEN_CONST
	call	UPDATE_SEGMENT_EQUATES
	jmp	END_OF_STATEMENT

; CLOSE_SIMPLIFIED_SEGMENT: end the segment a simplified directive opened ([SIMPLIFIED_SEG_DEPTH]).
CLOSE_SIMPLIFIED_SEGMENT:	cmp	byte ptr ds:[SIMPLIFIED_SEG_DEPTH], 0
	je	@@1
	dec	byte ptr ds:[SIMPLIFIED_SEG_DEPTH]
	jmp	CLOSE_SEGMENT
@@1:	ret

; OPEN_CODESEG, OPEN_STACKSEG: open the code and the stack segment (for CODESEG/.CODE,
; STACK/.STACK and MODEL); the other simplified segments are opened by OPEN_FARDATA,
; OPEN_UFARDATA, OPEN_DATASEG, OPEN_UDATASEG and OPEN_CONST. OPEN_CODESEG closes the open
; simplified segment, then opens _TEXT of class CODE, word aligned public (dword under .386); with
; far code (MODELF_FAR_CODE) the name given or else name_TEXT from @FileName (a name given
; with near code: "Segment name is superfluous"); in the tiny model (4) it is added to DGROUP,
; otherwise @code is set to it and CS assumed to it; in the Turbo Pascal model it opens CODE, byte
; aligned, with no class. OPEN_STACKSEG (ignored in the Turbo Pascal model): segment STACK of
; class STACK, paragraph aligned, combine type stack, added to DGROUP unless FARSTACK or TCHUGE
; (warning class WARNF_RES held off meanwhile); the optional size operand (default 400h) raises the
; location counter to that size when it is below it. It does not close any simplified segment
; itself: DIR_STACK closes the open one first in IDEAL mode (MODEF_IDEAL), and otherwise
; closes STACK again right after.
OPEN_CODESEG:	call	CLOSE_SIMPLIFIED_SEGMENT
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	@@5
	call	NEXT_TOKEN
	jne	@@2
	call	NOT_A_NAME
	je	@@2
	add	si, 2
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_FAR_CODE
	jne	@@3
	mov	cx, E_SEGMENT_NAME_IS_SUPERFLUOUS+ERRF_WARNING
	call	ERROR_REPORT
@@1:	mov	ax, word ptr ds:[SYM_TEXT_SEGMENT]
	mov	dx, ax
	jmp	short @@3
@@2:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_FAR_CODE
	je	@@1
	mov	ax, word ptr ds:[SYM_TEXT_SEGMENT]
	call	FILE_SEGMENT_NAME
@@3:	mov	cx, word ptr ds:[SYM_CODE_CLASS]
	mov	bl, 48h
	test	byte ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	and	bl, 1Fh
	or	bl, 0A0h
@@4:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TINY
	je	@@6
	mov	ax, dx
	mov	di, 2
	jmp	OPEN_IN_GROUP
@@5:	mov	ax, word ptr ds:[SYM_CODE_CLASS]
	mov	dx, ax
	xor	cx, cx
	mov	bl, 28h
@@6:	push	ax
	push	dx
	mov	ax, dx
	mov	di, 2
	call	OPEN_SIMPLIFIED_SEGMENT
	mov	ax, word ptr ds:[SYM_CODE]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	push	ax
	call	SET_TEXT_EQUATE
	pop	dx
	pop	ax
	call	TERM_SYMBOL
	mov	cx, word ptr ds:[REG_CS]
	jmp	ASSUME_ITEM_VALUE
OPEN_STACKSEG:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	@@5
	push	word ptr ds:[WARNING_FLAGS]
	and	word ptr ds:[WARNING_FLAGS], not WARNF_RES
	mov	ax, word ptr ds:[SYM_STACK]
	mov	cx, ax
	mov	bl, 74h
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FARSTACK
	mov	dx, offset OPEN_SIMPLIFIED_SEGMENT
	jne	@@1
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TCHUGE
	jne	@@1
	mov	dx, offset OPEN_IN_GROUP
@@1:	mov	di, 3
	call	dx
	pop	word ptr ds:[WARNING_FLAGS]
	call	PARSE_OPERAND
	je	@@2
	call	NEW_OPERAND
@@2:	call	OPERAND_VALUE
	mov	dx, cx
	or	cx, ax
	jne	@@3
	mov	ax, 400h
@@3:	sub	ax, word ptr ds:[LOCATION_COUNTER]
	sbb	dx, word ptr ds:[LOCATION_COUNTER+2]
	jb	@@4
	add	word ptr ds:[LOCATION_COUNTER], ax
	adc	word ptr ds:[LOCATION_COUNTER+2], dx
@@4:	ret
@@5:	jmp	short WARN_TPASCAL_IGNORED
OPEN_FARDATA:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	WARN_TPASCAL_IGNORED
	call	CLOSE_SIMPLIFIED_SEGMENT
	mov	ax, word ptr ds:[SYM_FAR_DATA]
	mov	cx, ax
	mov	di, word ptr ds:[SYM_FARDATA]
	jmp	short SIMPLIFIED_SEGMENT_NAME
OPEN_UFARDATA:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	WARN_TPASCAL_IGNORED
	call	CLOSE_SIMPLIFIED_SEGMENT
	mov	ax, word ptr ds:[SYM_FAR_BSS]
	mov	cx, ax
	mov	di, word ptr ds:[SYM_FARDATA_UNINIT]

; SIMPLIFIED_SEGMENT_NAME: the end of FARDATA, UFARDATA and the TCHUGE data segment: AX the
; default segment name, CX its class, DI its @-equate (@fardata, @fardata?, @data); a name given
; on the line replaces AX; the equate DI is set to the name, then the segment is opened paragraph
; aligned, private (BL 60h, access DI 3) by OPEN_SIMPLIFIED_SEGMENT.
SIMPLIFIED_SEGMENT_NAME:	mov	bl, 60h
	push	ax
	push	bx
	push	cx
	push	di
	call	NEXT_TOKEN
	pop	di
	pop	cx
	pop	bx
	pop	ax
	jne	@@1
	push	ax
	mov	ax, dx
	call	NOT_A_NAME
	pop	ax
	je	@@1
	add	si, 2
	mov	ax, dx
@@1:	push	ax
	push	bx
	push	cx
	push	ax
	mov	ax, di
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	SET_TEXT_EQUATE
	pop	cx
	pop	bx
	pop	ax
	mov	di, 3
	jmp	OPEN_SIMPLIFIED_SEGMENT

; WARN_TPASCAL_IGNORED: "Directive ignored in Turbo Pascal model", in that model.
WARN_TPASCAL_IGNORED:	test	word ptr ds:[WARNING_FLAGS], WARNF_TPI
	je	@@1
	mov	cx, E_IGNORED_IN_TPASCAL+ERRF_WARNING
	call	ERROR_REPORT
@@1:	ret

; OPEN_DATASEG: the DATASEG (.DATA) directive: close the open simplified segment, then _DATA of
; class DATA in DGROUP; in the TCHUGE model (MODELF_TCHUGE) the module's own name_DATA
; outside DGROUP instead (OPEN_TCHUGE_DATASEG, OPEN_TCHUGE_DATASEG); in the Turbo Pascal model the
; segment DATA with no class.
OPEN_DATASEG:	call	CLOSE_SIMPLIFIED_SEGMENT
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	@@1
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TCHUGE
	jne	OPEN_TCHUGE_DATASEG
	mov	ax, word ptr ds:[SYM_DATA_SEGMENT]
	mov	cx, word ptr ds:[SYM_DATA_CLASS]
	jmp	short OPEN_IN_DGROUP
@@1:	mov	bl, 48h
	mov	ax, word ptr ds:[SYM_DATA_CLASS]
	xor	cx, cx
	mov	di, 3
	jmp	short OPEN_SIMPLIFIED_SEGMENT

; OPEN_UDATASEG: see the comment at OPEN_CODESEG, above.
OPEN_UDATASEG:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	WARN_TPASCAL_IGNORED
	call	CLOSE_SIMPLIFIED_SEGMENT
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TCHUGE
	jne	OPEN_TCHUGE_DATASEG
	mov	ax, word ptr ds:[SYM_BSS_SEGMENT]
	mov	cx, word ptr ds:[SYM_BSS_CLASS]
	jmp	short OPEN_IN_DGROUP

; OPEN_CONST: the CONST directive: close the open simplified segment, then segment CONST of class
; DATA in DGROUP (warning class WARNF_RES held off meanwhile); in the TCHUGE model the module's own
; name_DATA instead (OPEN_TCHUGE_DATASEG, OPEN_TCHUGE_DATASEG); ignored in the Turbo Pascal model.
OPEN_CONST:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	WARN_TPASCAL_IGNORED
	call	CLOSE_SIMPLIFIED_SEGMENT
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_TCHUGE
	jne	OPEN_TCHUGE_DATASEG
	push	word ptr ds:[WARNING_FLAGS]
	and	word ptr ds:[WARNING_FLAGS], not WARNF_RES
	mov	ax, word ptr ds:[SYM_CONST]
	mov	cx, word ptr ds:[SYM_DATA_CLASS]
	call	OPEN_IN_DGROUP
	pop	word ptr ds:[WARNING_FLAGS]
	ret

; OPEN_TCHUGE_DATASEG, OPEN_IN_DGROUP, OPEN_IN_GROUP: OPEN_TCHUGE_DATASEG: DATASEG, UDATASEG and
; CONST in the TCHUGE model (MODELF_TCHUGE): the module's own segment name_DATA (from
; @FileName), or the name given, of class DATA, paragraph aligned and not in DGROUP, with @data
; set to it (through SIMPLIFIED_SEGMENT_NAME). OPEN_IN_DGROUP: the segment AX of class CX (_DATA,
; _BSS, CONST) word aligned public, dword aligned under .386, access DI 3, into OPEN_IN_GROUP.
; OPEN_IN_GROUP: add the segment AX to DGROUP, then open it with the caller's BL and DI
; (OPEN_SIMPLIFIED_SEGMENT); also used for the tiny model's code segment and the near STACK.
OPEN_TCHUGE_DATASEG:	mov	ax, word ptr ds:[SYM_DATA_SEGMENT]
	call	FILE_SEGMENT_NAME
	mov	ax, dx
	mov	cx, word ptr ds:[SYM_DATA_CLASS]
	mov	di, word ptr ds:[SYM_DATA]
	jmp	SIMPLIFIED_SEGMENT_NAME
OPEN_IN_DGROUP:	mov	bl, 48h
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@1
	and	bl, 1Fh
	or	bl, 0A0h
@@1:	mov	di, 3
; OPEN_IN_GROUP: the simplified segment AX (attributes BL, @-symbol DI, class CX) added to
; DGROUP, then opened (OPEN_SIMPLIFIED_SEGMENT); the tiny model's code segment comes here too.
OPEN_IN_GROUP:	call	far ptr HANDLE_ADDRESS
	push	ax
	push	bx
	push	cx
	push	di
	mov	ax, word ptr ds:[SYM_DGROUP]
	call	ADD_TO_GROUP
	pop	di
	pop	cx
	pop	bx
	pop	ax

; OPEN_SIMPLIFIED_SEGMENT: open the segment AX (STATEMENT_NAME_SYMBOL) of class CX for a
; simplified segment directive: an existing segment keeps its own attributes (SEGMENT_FIELDS); a
; new one gets the attribute byte BL (SEGMENT_ATTR_FLAGS) and the access word DI
; (SEGMENT_FRAME_ACCESS: 2 code, 3 data), with USE32 added (BL bit 0, DI bit 2) under .386 outside
; IDEAL mode (MODEF_IDEAL). Counts SIMPLIFIED_SEG_DEPTH up, then goes on into the SEGMENT
; directive's open at DEFINE_AND_OPEN_SEGMENT. Adding to DGROUP is done before, by OPEN_IN_GROUP.
OPEN_SIMPLIFIED_SEGMENT:	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], ax
	mov	word ptr ds:[SEGMENT_CLASS_NAME], cx
	call	IS_SEGMENT
	jne	@@1
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_FIELDS
	mov	byte ptr ds:[SEGMENT_ATTR_FLAGS], cl
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], ax
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0FFh
	jmp	short @@3
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@2
	or	bl, 1
	or	di, 4
@@2:	mov	word ptr ds:[SEGMENT_CLASS_NAME], cx
	mov	byte ptr ds:[SEGMENT_ATTR_FLAGS], bl
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], di
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0
@@3:	inc	byte ptr ds:[SIMPLIFIED_SEG_DEPTH]
	jmp	DEFINE_AND_OPEN_SEGMENT

; FILE_SEGMENT_NAME: DX = the symbol named by @FileName's text followed by the name of the symbol
; AX: name_TEXT for the far code models (OPEN_CODESEG), name_DATA for the TCHUGE data segment.
FILE_SEGMENT_NAME:	push	ax
	mov	dx, word ptr ds:[SYM_FILENAME]
	call	NAME_SYMBOL
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	call	far ptr SMALL_ADDRESS_HANDLE
	call	far ptr SMALL_HANDLE_ADDRESS
	xor	bx, bx
	call	APPEND_STRING
	mov	bx, cx
	pop	ax
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	call	APPEND_STRING
	jmp	FIND_OR_ADD_SYMBOL

; PROCESSOR_386, PROCESSOR_87, PROCESSOR_86: the P386/P486 (with their 32-bit registers made
; known), P8087/PNO87, and P186/P286 directives' common parts, into SET_PROCESSOR.
PROCESSOR_386:	mov	dx, ax
	call	DIRECTIVE_START
	jne	TOKENIZE_REST_JUMP
	mov	byte ptr ds:[USED_386], 0FFh
	push	dx
	call	ASSUME_NOTHING_FS_GS
	pop	dx
	jmp	short SET_CPU

; SELECT_COPROCESSOR: P287 (BX 4) and P387 (BX 8): when the processor bit BX (286, 386) is clear
; in MODE_FLAGS, warning "Auxiliary processor incompatible with main processor"; the coprocessor
; is set either way (SET_COPROCESSOR). P8087 and PNO87 go through PROCESSOR_87, below, without the
; check.
SELECT_COPROCESSOR:	mov	dx, ax
	push	bx
	call	DIRECTIVE_START
	pop	bx
	jne	TOKENIZE_REST_JUMP
	test	word ptr ds:[MODE_FLAGS], bx
	jne	SET_COPROCESSOR
	push	dx
	mov	cx, E_COPROCESSOR_MISMATCH+ERRF_WARNING
	call	ERROR_REPORT
	pop	dx
	jmp	short SET_COPROCESSOR
PROCESSOR_87:	mov	dx, ax
	call	DIRECTIVE_START
	jne	TOKENIZE_REST_JUMP

; SET_COPROCESSOR, SET_CPU: the processor flags at MODE_FLAGS given DX, into
; SET_PROCESSOR: SET_COPROCESSOR replaces the coprocessor bits (0D00h: 100h 8087, 500h 287, 0D00h
; 387, 0 none); SET_CPU replaces the processor bits (2 186, 4 286, 8 386, 10h 486, 80h protected
; mode) together with the coprocessor bits, so P8086/P186 also select the 8087, P286 the 287 and
; P386/P486 the 387.
SET_COPROCESSOR:	mov	ax, word ptr ds:[MODE_FLAGS]
	and	ax, not MODEF_COPROCESSORS
	jmp	short SET_PROCESSOR
PROCESSOR_86:	mov	dx, ax
	call	DIRECTIVE_START
	jne	TOKENIZE_REST_JUMP
SET_CPU:	mov	ax, word ptr ds:[MODE_FLAGS]
	and	ax, not MODEF_PROCESSORS
; SET_PROCESSOR: [MODE_FLAGS] := AX (the kept bits) or DX; @Cpu updated (SET_CPU_EQUATE) and
; @WordSize set to 2, or 4 under .386.
SET_PROCESSOR:	or	ax, dx
	mov	word ptr ds:[MODE_FLAGS], ax
	call	SET_CPU_EQUATE
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	mov	bx, WORDSIZE_TEXT
	mov	byte ptr [bx], '2'
	je	@@1
	mov	byte ptr [bx], '4'
@@1:	mov	cx, 1
	call	ADD_DIGIT_NAME
	push	ax
	mov	ax, word ptr ds:[SYM_WORDSIZE]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	SET_TEXT_EQUATE
	jmp	END_OF_STATEMENT
; TOKENIZE_REST_JUMP: SKIP_REST_OF_LINE when DIRECTIVE_START stops the directive: a jump island for
; the processor, WARN, NOWARN, MASM51 and NOMASM51 directives.
TOKENIZE_REST_JUMP:	jmp	SKIP_REST_OF_LINE

; DIR_P8086: the P8086 and .8086 directives.
DIR_P8086:	mov	ax, MODEF_P8087
	jmp	PROCESSOR_86

; DIR_P186: the P186 and .186 directives.
DIR_P186:	mov	ax, MODEF_P186+MODEF_P8087
	jmp	PROCESSOR_86

; DIR_P286N: the P286N, .286 and .286C directives.
DIR_P286N:	mov	ax, MODEF_P186+MODEF_P286+MODEF_P8087+MODEF_P287
	jmp	PROCESSOR_86

; DIR_P286: the P286 and .286P directives.
DIR_P286:	mov	ax, MODEF_P186+MODEF_P286+MODEF_PRIVILEGED+MODEF_P8087+MODEF_P287
	jmp	PROCESSOR_86

; DIR_P386N: the P386N, .386 and .386C directives.
DIR_P386N:	mov	ax, MODEF_P186+MODEF_P286+MODEF_P386+MODEF_P8087+MODEF_P287+MODEF_P387
	jmp	PROCESSOR_386

; DIR_P386: the P386 and .386P directives.
DIR_P386:	mov	ax, MODEF_P186+MODEF_P286+MODEF_P386+MODEF_PRIVILEGED+MODEF_P8087+MODEF_P287+MODEF_P387
	jmp	PROCESSOR_386

; DIR_P486N: the P486N, .486 and .486C directives.
DIR_P486N:	mov	ax, MODEF_P186+MODEF_P286+MODEF_P386+MODEF_P486+MODEF_P8087+MODEF_P287+MODEF_P387
	jmp	PROCESSOR_386

; DIR_P486: the P486 and .486P directives.
DIR_P486:	mov	ax, MODEF_PROCESSORS
	jmp	PROCESSOR_386

; DIR_PNO87: the PNO87 directive.
DIR_PNO87:	xor	ax, ax
	jmp	PROCESSOR_87

; DIR_P8087: the P8087 and .8087 directives.
DIR_P8087:	mov	ax, MODEF_P8087
	jmp	PROCESSOR_87

; DIR_P287: the P287 and .287 directives.
DIR_P287:	mov	ax, MODEF_P8087+MODEF_P287
	mov	bx, 4
	jmp	SELECT_COPROCESSOR

; DIR_P387: the P387 and .387 directives.
DIR_P387:	mov	ax, MODEF_P8087+MODEF_P287+MODEF_P387
	mov	bx, 8
	jmp	SELECT_COPROCESSOR

; DIR_WARN: the WARN directive.
DIR_WARN:	call	DIRECTIVE_START
	jne	TOKENIZE_REST_JUMP
	call	WARNING_CLASS
	or	word ptr ds:[WARNING_FLAGS], ax
	jmp	END_OF_STATEMENT

; DIR_NOWARN: the NOWARN directive.
DIR_NOWARN:	call	DIRECTIVE_START
	jne	TOKENIZE_REST_JUMP
	call	WARNING_CLASS
	not	ax
	and	word ptr ds:[WARNING_FLAGS], ax
	jmp	END_OF_STATEMENT

; DIR_MASM51: the MASM51 directive.
DIR_MASM51:	call	DIRECTIVE_START
	jne	TOKENIZE_REST_JUMP
	and	word ptr ds:[MODE_FLAGS], not MODEF_NOMASM51
	call	SELECT_DISPATCHER
	jmp	END_OF_STATEMENT

; DIR_NOMASM51: the NOMASM51 directive.
DIR_NOMASM51:	call	DIRECTIVE_START
	je	@@1
	jmp	TOKENIZE_REST_JUMP
@@1:	or	word ptr ds:[MODE_FLAGS], MODEF_NOMASM51
	call	SELECT_DISPATCHER
	jmp	END_OF_STATEMENT

; DIR_MULTERRS: the MULTERRS directive.
DIR_MULTERRS:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	or	word ptr ds:[MODE_FLAGS], MODEF_MULTERRS
	jmp	END_OF_STATEMENT

; DIR_NOMULTERRS: the NOMULTERRS directive.
DIR_NOMULTERRS:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	and	word ptr ds:[MODE_FLAGS], not MODEF_MULTERRS
	jmp	END_OF_STATEMENT

; DIR_EMUL: the EMUL directive.
DIR_EMUL:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	or	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	jmp	END_OF_STATEMENT

; DIR_NOEMUL: the NOEMUL directive.
DIR_NOEMUL:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	and	word ptr ds:[MODE_FLAGS], not MODEF_EMUL
	jmp	END_OF_STATEMENT

; DIR_IDEAL: the IDEAL directive.
DIR_IDEAL:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	or	word ptr ds:[MODE_FLAGS], MODEF_IDEAL+MODEF_NOQUIRKS+MODEF_LOCALS
	call	SELECT_DISPATCHER
	jmp	END_OF_STATEMENT
	jmp	SKIP_REST_OF_LINE

; DIR_MASM: the MASM directive.
DIR_MASM:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	and	word ptr ds:[MODE_FLAGS], not (MODEF_IDEAL+MODEF_LOCALS)
	or	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	call	SELECT_DISPATCHER
	jmp	END_OF_STATEMENT

; DIR_QUIRKS: the QUIRKS directive.
DIR_QUIRKS:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	and	word ptr ds:[MODE_FLAGS], not (MODEF_IDEAL+MODEF_NOQUIRKS+MODEF_LOCALS)
	call	SELECT_DISPATCHER
	jmp	END_OF_STATEMENT
; DIR_QUIRKS_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START stops the directive: a jump island for
; the mode directives (IDEAL, MASM, QUIRKS, JUMPS ...).
DIR_QUIRKS_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_JUMPS: the JUMPS directive.
DIR_JUMPS:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	or	word ptr ds:[MODE_FLAGS], MODEF_JUMPS
	jmp	END_OF_STATEMENT

; DIR_NOJUMPS: the NOJUMPS directive.
DIR_NOJUMPS:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	and	word ptr ds:[MODE_FLAGS], -2
	jmp	END_OF_STATEMENT

; DIR_SMART: the SMART directive.
DIR_SMART:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	or	word ptr ds:[MODE_FLAGS], MODEF_SMART
	jmp	END_OF_STATEMENT

; DIR_NOSMART: the NOSMART directive.
DIR_NOSMART:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	and	word ptr ds:[MODE_FLAGS], not MODEF_SMART
	jmp	END_OF_STATEMENT

; DIR_LOCALS: the LOCALS directive.
DIR_LOCALS:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	or	word ptr ds:[MODE_FLAGS], MODEF_LOCALS
	call	NEXT_TOKEN
	jne	@@2
	mov	ax, dx
	call	NOT_A_NAME
	je	@@1
	add	si, 2
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	cmp	cl, 2
	jne	@@1
	mov	ax, word ptr es:[di]
	mov	word ptr ds:[LOCAL_PREFIX], ax
	jmp	END_OF_STATEMENT
@@1:	mov	cx, E_ILLEGAL_LOCAL_SYMBOL_PREFIX
	call	ERROR_REPORT
@@2:	jmp	END_OF_STATEMENT

; DIR_NOLOCALS: the NOLOCALS directive.
DIR_NOLOCALS:	call	DIRECTIVE_START
	jne	DIR_QUIRKS_SKIP
	and	word ptr ds:[MODE_FLAGS], not MODEF_LOCALS
	jmp	END_OF_STATEMENT

; DIR_PCT_OUT: the %OUT directive.
DIR_PCT_OUT:	call	DIRECTIVE_START
	jne	@@1
	call	RESTART_STATEMENT
	call	REST_OF_LINE
	jmp	short OUT_TEXT
@@1:	ret

; DIR_DISPLAY: the DISPLAY directive.
DIR_DISPLAY:	call	DIRECTIVE_START
	jne	ERROR_NEED_QUOTED_2_SKIP
	call	NEXT_TOKEN
	jne	ERROR_NEED_QUOTED_2
	call	LINE_END_OR_DIGIT_NAME
	jne	ERROR_NEED_QUOTED_2
	add	si, 2
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	xor	ah, ah
	call	NUMBER_VALUE

; OUT_TEXT: the end of %OUT and DISPLAY: the text at BX (CX bytes), zero-terminated, written to
; the screen (WRITE_OUT_LINE_NEAR); skipped when PASSF_LISTONLY or PASSF_REPLAY is set, so it
; appears in one pass only.
OUT_TEXT:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	ERROR_NEED_QUOTED_2_SKIP
	push	si
	mov	si, bx
	add	si, cx
	mov	byte ptr [si], 0
	mov	di, cx
	inc	di
	call	WRITE_OUT_LINE_NEAR
	pop	si
	jmp	END_OF_STATEMENT

; ERROR_NEED_QUOTED_2: "Need quoted string" (another copy).
ERROR_NEED_QUOTED_2:	mov	cx, E_NEED_QUOTED_STRING
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT

; ERROR_NEED_QUOTED_2_SKIP: skip the rest of the line: a jump island placed after
; ERROR_NEED_QUOTED_2.
ERROR_NEED_QUOTED_2_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_RADIX: the RADIX and .RADIX directives.
DIR_RADIX:	call	DIRECTIVE_START
	jne	ERROR_NEED_QUOTED_2_SKIP
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], not RSF_RADIX
	call	PARSE_VALUE
	and	cx, cx
	jne	@@2
	cmp	ax, 11h
	jae	@@2
	cmp	al, 10h
	je	@@1
	cmp	al, 0Ah
	je	@@1
	cmp	al, 8
	je	@@1
	cmp	al, 2
	jne	@@2
@@1:	dec	al
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], al
	jmp	END_OF_STATEMENT
@@2:	mov	cx, E_ILLEGAL_RADIX
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT

; DIR_COMMENT: the COMMENT directive.
DIR_COMMENT:	call	RESTART_STATEMENT
	call	COMMENT_DELIMITER
	jcxz	@@3
	mov	al, byte ptr [bx]
	inc	bx
	dec	cx
@@1:	and	cx, cx
	jne	@@2
	push	ax
	call	NEXT_LINE
	pop	ax
	push	ax
	call	COMMENT_DELIMITER
	pop	ax
	jmp	@@1
@@2:	cmp	al, byte ptr [bx]
	je	@@3
	inc	bx
	dec	cx
	jmp	@@1
@@3:	ret

; DIR_ALIGN: the ALIGN directive.
DIR_ALIGN:	call	DIRECTIVE_START
	jne	TOKENIZE_REST_JUMP_2
	call	PARSE_OPERAND
	jne	@@1
	call	OPERAND_VALUE
	jcxz	ALIGN_TO
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	mov	ax, 4
	jne	ALIGN_TO
	mov	ax, 2
; ALIGN_TO: ALIGN and EVEN with the alignment AX: inside a structure "Directive not allowed inside
; structure definition", outside a segment "Code or data emission to undeclared segment"; AX 0 or
; not a power of two: warning "Segment alignment not strict enough" and no padding; otherwise CX =
; AX-1, BL = log2 AX, and ALIGN_BY_SEGMENT checks the segment's own alignment and pads the location
; counter to a multiple of AX (NOPs when the segment's SEG_USED flag is set, zero bytes otherwise).
ALIGN_TO:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	ERROR_ALIGN_IN_STRUC
	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	jcxz	ERROR_NO_SEGMENT_ALIGN
	push	ax
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	mov	cx, ax
	dec	cx
	xor	bx, bx
@@1:	shr	ax, 1
	jb	ALIGN_BY_SEGMENT
	inc	bl
	cmp	bl, 10h
	jne	@@1
; WARN_ALIGNMENT: "Segment alignment not strict enough", when that warning is on ([WARNING_FLAGS]
; bit 1).
WARN_ALIGNMENT:	test	word ptr ds:[WARNING_FLAGS], WARNF_ALN
	jne	@@1
	ret
@@1:	mov	cx, E_ALIGNMENT_NOT_STRICT_ENOUGH+ERRF_WARNING
	jmp	ERROR_REPORT

; ALIGN_BY_SEGMENT: ALIGN_TO's next step: AX left nonzero (the alignment not a power of two) gives
; the warning; else the mask CX is pushed and the segment check is chosen by BL, log2 of the
; alignment asked for, from ALIGN_CHECK_HANDLERS (ALIGN_CHECK_HANDLERS: ALIGN 1, 2, 4, 8, 16),
; ALIGN_CHECK_PARA for BL 5 and up.
ALIGN_BY_SEGMENT:	and	ax, ax
	jne	WARN_ALIGNMENT
	push	cx
	cmp	bl, 5
	jae	ALIGN_CHECK_PARA
	shl	bx, 1
	jmp	word ptr [bx+ALIGN_CHECK_HANDLERS]
; ERROR_NO_SEGMENT_ALIGN: "Code or data emission to undeclared segment" (ALIGN, EVEN, EVENDATA with
; no segment open).
ERROR_NO_SEGMENT_ALIGN:	mov	cx, E_NO_SEGMENT_OPEN
	jmp	short ERROR_REPORT_END

; ERROR_NO_SEGMENT_ALIGN, ERROR_ALIGN_IN_STRUC, ERROR_REPORT_END: ALIGN and EVEN's errors "Code or
; data emission to undeclared segment" and "Directive not allowed inside structure definition".
ERROR_ALIGN_IN_STRUC:	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
; ERROR_REPORT_END: ERROR_REPORT of CX, then END_OF_STATEMENT.
ERROR_REPORT_END:	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
; TOKENIZE_REST_JUMP_2: SKIP_REST_OF_LINE when DIRECTIVE_START stops the directive: a jump island
; for ALIGN, EVEN and EVENDATA.
TOKENIZE_REST_JUMP_2:	jmp	SKIP_REST_OF_LINE

; ALIGN_CHECK_NONE: ALIGN 1 (table entry 0): nothing to check or pad; the mask is popped and the
; statement ends.
ALIGN_CHECK_NONE:	pop	cx
; END_STATEMENT_JUMP: END_OF_STATEMENT: ALIGN's exit once the location is aligned.
END_STATEMENT_JUMP:	jmp	END_OF_STATEMENT

; ALIGN_CHECK_BYTE, ALIGN_CHECK_WORD, ALIGN_CHECK_DWORD, ALIGN_CHECK_PARA, ALIGN_CHECK: ALIGN's
; warning "Segment alignment not strict enough" when the segment's own alignment is weaker than
; asked for (ALIGN 2 in a byte aligned segment, ALIGN 4 in a byte or word one, ALIGN 8 or 16 in
; one up to dword, ALIGN 32 and more in one up to paragraph); then the mask CX popped and the
; location counter padded until it is a multiple: zero bytes when the segment's SEG_USED flag is
; clear, else 87h DBh (XCHG BX,BX) while two bytes or more remain and 90h (NOP) for the last.
ALIGN_CHECK_BYTE:	call	SEGMENT_BYTE_ALIGNED
	jmp	short ALIGN_CHECK
ALIGN_CHECK_WORD:	call	SEGMENT_WORD_ALIGNED
	jmp	short ALIGN_CHECK
ALIGN_CHECK_DWORD:	call	SEGMENT_DWORD_ALIGNED
	jmp	short ALIGN_CHECK
; ALIGN_CHECK_PARA: an alignment of 16 or more checked against a paragraph
; aligned segment (SEGMENT_PARA_ALIGNED).
ALIGN_CHECK_PARA:	call	SEGMENT_PARA_ALIGNED
; ALIGN_CHECK: WARN_ALIGNMENT unless the segment check passed, then the
; location padded to the mask CX: NOPs (87h DBh, 90h) in a code segment, else zero bytes.
ALIGN_CHECK:	jne	@@1
	call	WARN_ALIGNMENT
@@1:	pop	cx
@@2:	mov	ax, word ptr ds:[LOCATION_COUNTER]
	test	ax, cx
	je	END_STATEMENT_JUMP
	push	ax
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_USED
	pop	ax
	jne	@@4
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	@@3
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
@@3:	push	cx
	xor	cl, cl
	call	EMIT_OPCODE
	pop	cx
	jmp	@@2
@@4:	inc	ax
	test	ax, cx
	je	@@5
	push	cx
	mov	cl, 87h
	call	EMIT_OPCODE_CL
	mov	cl, 0DBh
	call	EMIT_OPCODE_CL
	pop	cx
	jmp	@@2
@@5:	push	cx
	mov	cl, 90h
	call	EMIT_OPCODE_CL
	pop	cx
	jmp	@@2

; DIR_EVEN: the EVEN directive.
DIR_EVEN:	call	DIRECTIVE_START
	jne	TOKENIZE_REST_JUMP_2
	mov	ax, 2
	jmp	ALIGN_TO

; DIR_EVENDATA: the EVENDATA directive.
DIR_EVENDATA:	call	DIRECTIVE_START
	jne	TOKENIZE_REST_JUMP_2
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	@@1
	jmp	ERROR_ALIGN_IN_STRUC
@@1:	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	jcxz	@@3
	test	byte ptr ds:[LOCATION_COUNTER], 1
	je	@@2
	mov	ax, 1
	call	RESERVE_BYTES
@@2:	jmp	END_OF_STATEMENT
@@3:	jmp	ERROR_NO_SEGMENT_ALIGN

; DIR_EXITM: the EXITM directive.
DIR_EXITM:	call	DIRECTIVE_START
	jne	DIR_NAME_SKIP
	push	si
	call	far ptr END_MACRO_SOURCE
	pop	si
	jmp	END_OF_STATEMENT

; DIR_ENDM: the ENDM directive met outside a macro or repeat block: "Can't use this outside
; macro".
DIR_ENDM:	call	DIRECTIVE_START
	jne	DIR_NAME_SKIP
	mov	cx, E_ONLY_IN_MACRO
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT

; DIR_NAME: the NAME directive: the module name, noted (NOTE_MODULE) only in IDEAL mode
; (MODEF_IDEAL) and ignored in MASM mode; no name: "Missing module name".
DIR_NAME:	call	DIRECTIVE_START
	jne	DIR_NAME_SKIP
	call	NEXT_TOKEN
	jne	@@2
	mov	ax, dx
	call	NOT_A_NAME
	je	@@2
	add	si, 2
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@1
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	call	NOTE_MODULE
@@1:	jmp	END_OF_STATEMENT
@@2:	mov	cx, E_MISSING_MODULE_NAME
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
; DIR_NAME_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START stops the directive: a jump island for
; NAME, ORG and the directives before them.
DIR_NAME_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_ORG: the ORG directive.
DIR_ORG:	call	DIRECTIVE_START
	jne	DIR_NAME_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	@@1
	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT
@@1:	call	PARSE_OPERAND
	jne	@@2
	call	ORG_ADDRESS
	mov	dx, cx
	call	SET_LOCATION
	jmp	END_OF_STATEMENT
@@2:	mov	cx, E_NEED_EXPRESSION
	jmp	ERROR_REPORT

; DIR_ERR: the .ERR and ERR directives.
DIR_ERR:	call	DIRECTIVE_START
	jne	DIR_NAME_SKIP

; USER_ERROR: "User generated error" (the ERR and .ERR directives).
USER_ERROR:	mov	cx, E_USER_GENERATED_ERROR
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT

; DIR_ERRIF: the .ERRNZ and ERRIF directives.
DIR_ERRIF:	call	DIRECTIVE_START
	jne	DIR_ERRIFDEF_SKIP
	call	IF_VALUE
	jne	USER_ERROR
	jmp	END_OF_STATEMENT

; DIR_ERRIFE: the .ERRE and ERRIFE directives.
DIR_ERRIFE:	call	DIRECTIVE_START
	jne	DIR_ERRIFDEF_SKIP
	call	IF_VALUE
	je	USER_ERROR
	jmp	END_OF_STATEMENT

; DIR_ERRIF1: the .ERR1 and ERRIF1 directives.
DIR_ERRIF1:	call	DIRECTIVE_START
	jne	DIR_ERRIFDEF_SKIP
	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	je	USER_ERROR
	jmp	END_OF_STATEMENT

; DIR_ERRIF2: the .ERR2 and ERRIF2 directives: "User generated error" when PASSF_SECOND is set
; (not the first pass, as in IF1); in the first pass another pass is asked for
; (ANOTHER_PASS_NEEDED) while passes are left, or with none left the warning "Pass-dependent
; construction encountered" (warning class WARNF_PDC).
DIR_ERRIF2:	call	DIRECTIVE_START
	jne	DIR_ERRIFDEF_SKIP
	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	jne	USER_ERROR
	cmp	word ptr ds:[PASSES_LEFT], 0
	je	@@1
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED], 0FFh
	jmp	short @@2
@@1:	test	word ptr ds:[WARNING_FLAGS], WARNF_PDC
	je	@@2
	mov	cx, E_PASS_DEPENDENT+ERRF_WARNING
	call	ERROR_REPORT
@@2:	jmp	END_OF_STATEMENT

; DIR_ERRIFDEF: the .ERRDEF and ERRIFDEF directives.
DIR_ERRIFDEF:	call	DIRECTIVE_START
	jne	DIR_ERRIFDEF_SKIP
	call	IS_DEFINED_NAME
	je	@@1
	jmp	USER_ERROR
@@1:	jmp	END_OF_STATEMENT
; DIR_ERRIFDEF_SKIP: SKIP_REST_OF_LINE when DIRECTIVE_START stops the directive: a jump island for
; the .ERR directives.
DIR_ERRIFDEF_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_ERRIFNDEF: the .ERRNDEF and ERRIFNDEF directives.
DIR_ERRIFNDEF:	call	DIRECTIVE_START
	jne	DIR_ERRIFDEF_SKIP
	call	IS_DEFINED_NAME
	jne	@@1
	jmp	USER_ERROR
@@1:	jmp	END_OF_STATEMENT

; DIR_ERRIFDIF: the .ERRDIF and ERRIFDIF directives.
DIR_ERRIFDIF:	call	DIRECTIVE_START
	jne	DIR_ERRIFIDN_RET
	call	COMPARE_TEXT_ARGS
	je	@@1
	jmp	USER_ERROR
@@1:	jmp	END_OF_STATEMENT

; DIR_ERRIFIDN: the .ERRIDN and ERRIFIDN directives.
DIR_ERRIFIDN:	call	DIRECTIVE_START
	jne	DIR_ERRIFIDN_RET
	call	COMPARE_TEXT_ARGS
	jne	@@1
	jmp	USER_ERROR
@@1:	jmp	END_OF_STATEMENT
; DIR_ERRIFIDN_RET: a plain return when DIRECTIVE_START stops the directive (no
; SKIP_REST_OF_LINE): for the text-comparing .ERR directives and those after them (inferred).
DIR_ERRIFIDN_RET:	ret

; DIR_ERRIFDIFI: the .ERRDIFI and ERRIFDIFI directives.
DIR_ERRIFDIFI:	call	DIRECTIVE_START
	jne	DIR_ERRIFIDN_RET
	call	COMPARE_TEXT_ARGS_I
	je	@@1
	jmp	USER_ERROR
@@1:	jmp	END_OF_STATEMENT

; DIR_ERRIFIDNI: the .ERRIDNI and ERRIFIDNI directives.
DIR_ERRIFIDNI:	call	DIRECTIVE_START
	jne	DIR_ERRIFIDN_RET
	call	COMPARE_TEXT_ARGS_I
	jne	@@1
	jmp	USER_ERROR
@@1:	jmp	END_OF_STATEMENT

; DIR_ERRIFB: the .ERRB and ERRIFB directives.
DIR_ERRIFB:	call	DIRECTIVE_START
	jne	DIR_ERRIFIDN_RET
	call	TEXT_ARG_BLANK
	jne	DIR_ERRIFIDN_RET
	mov	cx, E_USER_GENERATED_ERROR
	jmp	ERROR_REPORT

; DIR_ERRIFNB: the .ERRNB and ERRIFNB directives.
DIR_ERRIFNB:	call	DIRECTIVE_START
	jne	DIR_ERRIFIDN_RET
	call	TEXT_ARG_BLANK
	je	DIR_ERRIFIDN_RET
	mov	cx, E_USER_GENERATED_ERROR
	jmp	ERROR_REPORT

; DIR_IF: the IF directive.
DIR_IF:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	IF_VALUE
	jne	IF_TRUE
	jmp	short IF_FALSE

; DIR_IFE: the IFE directive.
DIR_IFE:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	IF_VALUE
	je	IF_TRUE
	jmp	short IF_FALSE

; DIR_IF1: the IF1 directive.
DIR_IF1:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	jne	IF_FALSE
	call	NOTE_PASS_DEPENDENT_IF
	jmp	short IF_TRUE

; DIR_IF2: the IF2 directive.
DIR_IF2:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	jne	IF_TRUE
	call	NOTE_PASS_DEPENDENT_IF
	jmp	short IF_FALSE

; DIR_IFDEF: the IFDEF directive.
DIR_IFDEF:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	IS_DEFINED_NAME
	jne	IF_TRUE

; IF_FALSE, IF_SKIPPED, IF_TRUE: a conditional begins, one level deeper (COND_DEPTH): IF_FALSE turns
; assembly off from this level (COND_FALSE_LEVEL := the depth, COND_TRUE_LEVEL := 0); IF_TRUE notes
; this level's block as true (COND_TRUE_LEVEL := the depth), so a later ELSE or ELSEIF is false;
; IF_SKIPPED (inside a false block already) only counts the level. IF_FALSE and IF_TRUE then check
; the rest of the line (END_OF_STATEMENT) unless QUIRKS is on (MODEF_NOQUIRKS, cleared only by
; QUIRKS).
IF_FALSE:	mov	al, byte ptr ds:[COND_DEPTH]
	inc	al
	mov	byte ptr ds:[COND_DEPTH], al
	mov	byte ptr ds:[COND_FALSE_LEVEL], al
	mov	byte ptr ds:[COND_TRUE_LEVEL], 0
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	je	IF_TRUE_RET
	jmp	END_OF_STATEMENT
; IF_SKIPPED: a conditional inside a false block already (DIRECTIVE_START_COND says skip): only
; [COND_DEPTH] counted up.
IF_SKIPPED:	inc	byte ptr ds:[COND_DEPTH]
	ret
IF_TRUE:	mov	al, byte ptr ds:[COND_DEPTH]
	inc	al
	mov	byte ptr ds:[COND_DEPTH], al
	mov	byte ptr ds:[COND_TRUE_LEVEL], al
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	je	IF_TRUE_RET
	jmp	END_OF_STATEMENT
; IF_TRUE_RET: the return shared by IF_FALSE and IF_TRUE (unless [MODE_FLAGS] bit 13, which checks
; the rest of the line with END_OF_STATEMENT).
IF_TRUE_RET:	ret

; DIR_IFNDEF: the IFNDEF directive.
DIR_IFNDEF:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	IS_DEFINED_NAME
	je	IF_TRUE
	jmp	IF_FALSE

; DIR_IFDIF: the IFDIF directive.
DIR_IFDIF:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	COMPARE_TEXT_ARGS
	jne	IF_TRUE
	jmp	IF_FALSE

; DIR_IFIDN: the IFIDN directive.
DIR_IFIDN:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	COMPARE_TEXT_ARGS
	je	IF_TRUE
	jmp	IF_FALSE

; DIR_IFDIFI: the IFDIFI directive.
DIR_IFDIFI:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	COMPARE_TEXT_ARGS_I
	jne	IF_TRUE
	jmp	IF_FALSE

; DIR_IFIDNI: the IFIDNI directive.
DIR_IFIDNI:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	COMPARE_TEXT_ARGS_I
	je	IF_TRUE
	jmp	IF_FALSE

; DIR_IFB: the IFB directive.
DIR_IFB:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	TEXT_ARG_BLANK
	je	IF_TRUE
	jmp	IF_FALSE

; DIR_IFNB: the IFNB directive.
DIR_IFNB:	call	DIRECTIVE_START_COND
	jne	IF_SKIPPED
	call	TEXT_ARG_BLANK
	jne	IF_TRUE
	jmp	IF_FALSE

; NOTE_PASS_DEPENDENT, NOTE_PASS_DEPENDENT_IF: a construction whose result can change between
; passes: in a multipass assembly mark another pass as needed ([ANOTHER_PASS_NEEDED]), else warn.
NOTE_PASS_DEPENDENT_IF:	cmp	word ptr ds:[PASSES_LEFT], 0
	je	@@2
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED], 0FFh
@@1:	ret
@@2:	test	word ptr ds:[WARNING_FLAGS], WARNF_PDC
	je	@@1
	mov	cx, E_PASS_DEPENDENT+ERRF_WARNING
	jmp	ERROR_REPORT

; IF_VALUE: the expression of an IF: zero flag when it is 0.
IF_VALUE:	call	PARSE_OPERAND
	jne	@@1
	call	OPERAND_VALUE
	or	ax, cx
	ret
@@1:	xor	ax, ax
	ret

; IS_DEFINED_NAME: IFDEF's and ERRIFDEF's test: zero flag clear when the name is a defined symbol
; or a register.
IS_DEFINED_NAME:	call	NEXT_TOKEN_RAW
	jne	@@3
	add	si, 2
	push	dx
	call	REGISTER_INDEX
	pop	ax
	jae	@@1
	jmp	IS_DEFINED_BODY
@@1:	xor	al, al
	dec	al
@@2:	ret
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@2
	mov	cx, E_TOO_FEW_OPERANDS
	call	ERROR_REPORT
	xor	al, al
	ret

; COMPARE_TEXT_ARGS: see the comment at TWO_TEXT_ARGS, below.
COMPARE_TEXT_ARGS:	call	TWO_TEXT_ARGS
	jne	COMPARE_TEXT_ARGS_RET
	repe cmpsb

; COMPARE_TEXT_ARGS_RET: return: a jump island placed after COMPARE_TEXT_ARGS.
COMPARE_TEXT_ARGS_RET:	ret

; COMPARE_TEXT_ARGS_I: see the comment at TWO_TEXT_ARGS, below.
COMPARE_TEXT_ARGS_I:	call	TWO_TEXT_ARGS
	jne	COMPARE_TEXT_ARGS_RET
	jcxz	COMPARE_TEXT_ARGS_RET
@@1:	lodsb
	cmp	al, 'a'
	jb	@@2
	cmp	al, 'z'+1
	jae	@@2
	sub	al, 'a'-'A'
@@2:	mov	ah, byte ptr es:[di]
	inc	di
	cmp	ah, 'a'
	jb	@@3
	cmp	ah, 'z'+1
	jae	@@3
	sub	ah, 'a'-'A'
@@3:	cmp	al, ah
	jne	COMPARE_TEXT_ARGS_RET
	loop	@@1
	ret

; TWO_TEXT_ARGS: the two <text> arguments of COMPARE_TEXT_ARGS and COMPARE_TEXT_ARGS_I, separated
; by a comma (in MASM mode the statement is tokenized again first, RESTART_STATEMENT): SI the
; first, ES:DI the second (ES = SS), CX their length, zero flag set when both are there and of
; equal length; zero flag clear when the lengths differ, or, after "Missing argument or <" (error
; 83h), when an argument or the comma is missing.
TWO_TEXT_ARGS:	call	RESTART_STATEMENT
	call	TEXT_ARGUMENT
	jne	@@1
	push	bx
	push	cx
	call	NEXT_TOKEN
	pop	cx
	pop	bx
	jne	@@1
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@2
@@1:	mov	cx, E_MISSING_ARGUMENT
	call	ERROR_REPORT
	xor	al, al
	dec	al
	ret
@@2:	add	si, 2
	push	cx
	push	bx
	call	TEXT_ARGUMENT
	pop	si
	pop	ax
	jne	@@1
	xor	ax, cx
	jne	@@3
	mov	di, bx
	push	ss
	pop	es
@@3:	ret

; TEXT_ARG_BLANK: the <text> argument of IFB, IFNB, ERRIFB and ERRIFNB (in MASM mode the statement
; is tokenized again first, RESTART_STATEMENT): zero flag when it is blank (CX 0); with no <text>
; "Missing argument or <" (error E_MISSING_ARGUMENT) and zero flag set, so it counts as blank.
TEXT_ARG_BLANK:	call	RESTART_STATEMENT
	call	TEXT_ARGUMENT
	jne	@@1
	and	cx, cx
	ret
@@1:	mov	cx, E_MISSING_ARGUMENT
	call	ERROR_REPORT
	xor	al, al
	ret

; DIR_ELSEIF: the ELSEIF directive.
DIR_ELSEIF:	mov	bx, offset DIR_IF
	jmp	short ELSEIF_COMMON

; DIR_ELSEIFE: the ELSEIFE directive.
DIR_ELSEIFE:	mov	bx, offset DIR_IFE
	jmp	short ELSEIF_COMMON

; DIR_ELSEIF1: the ELSEIF1 directive.
DIR_ELSEIF1:	mov	bx, offset DIR_IF1
	jmp	short ELSEIF_COMMON

; DIR_ELSEIF2: the ELSEIF2 directive.
DIR_ELSEIF2:	mov	bx, offset DIR_IF2
	jmp	short ELSEIF_COMMON

; DIR_ELSEIFDEF: the ELSEIFDEF directive.
DIR_ELSEIFDEF:	mov	bx, offset DIR_IFDEF
	jmp	short ELSEIF_COMMON

; DIR_ELSEIFNDEF: the ELSEIFNDEF directive.
DIR_ELSEIFNDEF:	mov	bx, offset DIR_IFNDEF
	jmp	short ELSEIF_COMMON

; DIR_ELSEIFDIF: the ELSEIFDIF directive.
DIR_ELSEIFDIF:	mov	bx, offset DIR_IFDIF
	jmp	short ELSEIF_COMMON

; DIR_ELSEIFIDN: the ELSEIFIDN directive.
DIR_ELSEIFIDN:	mov	bx, offset DIR_IFIDN
	jmp	short ELSEIF_COMMON

; DIR_ELSEIFDIFI: the ELSEIFDIFI directive.
DIR_ELSEIFDIFI:	mov	bx, offset DIR_IFDIFI
	jmp	short ELSEIF_COMMON

; DIR_ELSEIFIDNI: the ELSEIFIDNI directive.
DIR_ELSEIFIDNI:	mov	bx, offset DIR_IFIDNI
	jmp	short ELSEIF_COMMON

; DIR_ELSEIFB: the ELSEIFB directive.
DIR_ELSEIFB:	mov	bx, offset DIR_IFB
	jmp	short ELSEIF_COMMON

; DIR_ELSEIFNB: the ELSEIFNB directive.
DIR_ELSEIFNB:	mov	bx, offset DIR_IFNB

; ELSEIF_COMMON: the ELSEIFxx directives, BX the matching IFxx handler (DIR_IF . DIR_IFNB): with
; no open conditional "ELSE or ENDIF without IF" (ERROR_NO_IF); when this level's block was true
; (COND_DEPTH = COND_TRUE_LEVEL) the rest of it is turned off (SET_IF_STATE); when this level is
; the false one (COND_DEPTH = COND_FALSE_LEVEL) assembly is turned back on, the level closed and
; the IF handler BX jumped to, which reopens it with its own test; inside an outer false block
; nothing is done.
ELSEIF_COMMON:	push	bx
	call	DIRECTIVE_START_COND
	pop	bx
	mov	al, byte ptr ds:[COND_DEPTH]
	and	al, al
	je	ERROR_NO_IF
	cmp	al, byte ptr ds:[COND_TRUE_LEVEL]
	je	SET_IF_STATE
	cmp	al, byte ptr ds:[COND_FALSE_LEVEL]
	jne	DIR_ELSE_RET
	mov	byte ptr ds:[COND_FALSE_LEVEL], 0
	dec	byte ptr ds:[COND_DEPTH]
	jmp	bx

; DIR_ELSE: the ELSE directive.
DIR_ELSE:	call	DIRECTIVE_START_COND
	mov	al, byte ptr ds:[COND_DEPTH]
	and	al, al
	je	ERROR_NO_IF
	cmp	al, byte ptr ds:[COND_TRUE_LEVEL]
	je	SET_IF_STATE
	cmp	al, byte ptr ds:[COND_FALSE_LEVEL]
	je	@@1
	ret
@@1:	mov	byte ptr ds:[COND_TRUE_LEVEL], al
	mov	byte ptr ds:[COND_FALSE_LEVEL], 0
	jmp	END_OF_STATEMENT
; SET_IF_STATE: ELSE or ELSEIF after a true block: assembly turned off from this level
; ([COND_FALSE_LEVEL] := AL).
SET_IF_STATE:	mov	byte ptr ds:[COND_FALSE_LEVEL], al
; DIR_ELSE_RET: the return shared by ELSE and ELSEIF_COMMON (inside an outer false block: nothing
; to do).
DIR_ELSE_RET:	ret
; ERROR_NO_IF: "ELSE or ENDIF without IF" (no open conditional).
ERROR_NO_IF:	mov	cx, E_ELSE_WITHOUT_IF
	jmp	ERROR_REPORT

; DIR_ENDIF: the ENDIF directive.
DIR_ENDIF:	call	DIRECTIVE_START_COND
	mov	al, byte ptr ds:[COND_DEPTH]
	and	al, al
	je	ERROR_NO_IF
	dec	byte ptr ds:[COND_DEPTH]
	cmp	al, byte ptr ds:[COND_FALSE_LEVEL]
	jne	@@1
	mov	byte ptr ds:[COND_FALSE_LEVEL], 0
@@1:	cmp	byte ptr ds:[COND_FALSE_LEVEL], 0
	jne	@@2
	mov	al, byte ptr ds:[COND_DEPTH]
	mov	byte ptr ds:[COND_TRUE_LEVEL], al
@@2:	jmp	END_OF_STATEMENT

; DIR_INCLUDE: the INCLUDE directive.
DIR_INCLUDE:	call	DIRECTIVE_START
	jne	INCLUDE_SKIP_LINE
	call	PARSE_FILE_NAME
	jne	ERROR_NEED_FILE_NAME
	push	si
	call	far ptr FIND_INCLUDE
	call	far ptr BEGIN_SOURCE_FILE
	pop	si
	jmp	END_OF_STATEMENT

; INCLUDE_SKIP_LINE: INCLUDE and INCLUDELIB inside a false conditional (DIRECTIVE_START zero flag
; clear): the file name passed over with PARSE_FILE_NAME, then the rest of the line tokenized
; (SKIP_REST_OF_LINE); with no file name it just returns. No error is reported.
INCLUDE_SKIP_LINE:	call	PARSE_FILE_NAME
	jne	ERROR_NEED_FILE_NAME_RET
	jmp	SKIP_REST_OF_LINE

; ERROR_NEED_FILE_NAME: see the comment at PARSE_FILE_NAME, below.
ERROR_NEED_FILE_NAME:	mov	cx, E_NEED_INCLUDE_FILE_NAME
	call	ERROR_REPORT
; ERROR_NEED_FILE_NAME_RET: the return placed after ERROR_NEED_FILE_NAME (INCLUDE_SKIP_LINE's exit
; when no file name was parsed).
ERROR_NEED_FILE_NAME_RET:	ret

; DIR_INCLUDELIB: the INCLUDELIB directive.
DIR_INCLUDELIB:	call	DIRECTIVE_START
	jne	INCLUDE_SKIP_LINE
	call	PARSE_FILE_NAME
	jne	ERROR_NEED_FILE_NAME
	call	NOTE_INCLUDELIB
	jmp	END_OF_STATEMENT

; PARSE_FILE_NAME: the file name of INCLUDE or INCLUDELIB: BX its characters, CX its length, zero
; flag set; zero flag clear when there is none (the callers then report "Need file name after
; INCLUDE", ERROR_NEED_FILE_NAME, or, inside a false conditional, just return). In MASM mode the
; statement is tokenized again from its start (RESTART_STATEMENT) and the name is the characters up
; to a blank, a comma or the end (FILE_NAME_TEXT); in Ideal mode (MODEF_IDEAL) it is the next
; token, which must be a kind 0Bh token (LINE_END_OR_DIGIT_NAME), a quoted string, whose characters
; NUMBER_VALUE copies without the quotes into NUMBER_BUFFER (QUOTED_STRING_VALUE: BX =
; NUMBER_BUFFER, CX the count). A number token gives its value there instead (CX 1).
PARSE_FILE_NAME:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	call	RESTART_STATEMENT
	call	FILE_NAME_TEXT
	jne	@@2
	ret
@@1:	call	NEXT_TOKEN
	jne	@@2
	call	LINE_END_OR_DIGIT_NAME
	jne	@@2
	add	si, 2
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	xor	ah, ah
	call	NUMBER_VALUE
	xor	al, al
@@2:	ret

; DIR_DOT_ALPHA: the .ALPHA directive.
DIR_DOT_ALPHA:	call	DIRECTIVE_START
	jne	DIR_QDEBUG_SKIP
	or	word ptr ds:[OPTION_FLAGS], OPTF_ALPHABETIC
	jmp	END_OF_STATEMENT

; DIR_DOT_SEQ: the .SEQ directive.
DIR_DOT_SEQ:	call	DIRECTIVE_START
	jne	DIR_QDEBUG_SKIP
	and	word ptr ds:[OPTION_FLAGS], not OPTF_ALPHABETIC
	jmp	END_OF_STATEMENT

; DIR_QDEBUG: the ?DEBUG directive.
DIR_QDEBUG:	call	DIRECTIVE_START
	jne	DIR_QDEBUG_SKIP
	test	word ptr ds:[OPTION_FLAGS], OPTF_LINE_NUMBERS+OPTF_SYMBOLS
	jne	DIR_QDEBUG_SKIP
	call	NEXT_TOKEN_RAW
	jne	DIR_QDEBUG_SKIP
	push	ss
	pop	es
	mov	di, QDEBUG_SLOTS
	mov	cx, 6
	repne scasw
	jne	DIR_QDEBUG_SKIP
	add	si, 2
	mov	bx, 5
	sub	bx, cx
	shl	bx, 1
	jmp	word ptr [bx+QDEBUG_HANDLERS]
; DIR_QDEBUG_SKIP: SKIP_REST_OF_LINE: ?DEBUG's line ignored (directive stopped, debug options set by
; [OPTION_FLAGS] 4008h, or no known option), and the island for the directives near it.
DIR_QDEBUG_SKIP:	jmp	SKIP_REST_OF_LINE

; QDEBUG_C: the ?DEBUG option C.
QDEBUG_C:	call	NEXT_TOKEN
	jne	DIR_QDEBUG_SKIP
	add	si, 2
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	call	far ptr SMALL_ADDRESS_HANDLE
	call	QDEBUG_DATA_FIXUP
	call	NEXT_TOKEN
	jne	@@1
	cmp	ax, word ptr ds:[KW_PLUS]
	je	DIR_QDEBUG_SKIP
@@1:	jmp	QDEBUG_DATA_ENTRY

; QDEBUG_L: the ?DEBUG option L.
QDEBUG_L:	call	PARSE_OPERAND
	jne	DIR_QDEBUG_SKIP
	call	OPERAND_VALUE
	dec	ax
	jmp	NOTE_QDEBUG_LINE

; QDEBUG_S: the ?DEBUG option S.
QDEBUG_S:	call	NEXT_TOKEN
	jne	DIR_QDEBUG_SKIP
	add	si, 2
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	xor	ah, ah
	call	NUMBER_VALUE
	call	FIND_SYMBOL_OR_NUMBER
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	mov	byte ptr ds:[QDEBUG_MODULE_SET], 0FFh
	jmp	NOTE_MODULE

; QDEBUG_F: the ?DEBUG option F.
QDEBUG_F:	call	NEXT_TOKEN
	jne	DIR_QDEBUG_SKIP
	mov	ax, dx
	push	dx
	call	SYMBOL_KIND
	test	al, 20h
	je	@@2
	add	si, 2
	call	PARSE_OPERAND
	jne	@@2
	call	OPERAND_VALUE
	push	ax
	call	PARSE_OPERAND
	jne	@@1
	call	OPERAND_VALUE
	mov	ch, al
	pop	bx
	pop	ax
	call	far ptr HANDLE_ADDRESS
	push	bx
	push	cx
	push	si
	call	LABEL_LOCATION
	mov	di, si
	pop	si
	pop	cx
	pop	bx
	jmp	NOTE_QDEBUG_SYMBOL
@@1:	pop	bx
@@2:	pop	dx
	ret

; INS_CALL: the CALL instruction.
INS_CALL:	call	EMIT_PENDING_PROLOG
	jne	@@3
	mov	word ptr ds:[ITEM_NAME_SYMBOL], si
	call	PARSE_OPERAND
	jne	@@2
	mov	word ptr ds:[ITEM_NAME_TOKEN], si
	call	NEXT_TOKEN
	je	@@4
@@1:	call	ENC_CALL
	jmp	END_OF_STATEMENT
@@2:	mov	cx, E_TOO_FEW_OPERANDS
	call	ERROR_REPORT
	call	NEW_OPERAND
	jmp	@@1
@@3:	jmp	SKIP_REST_OF_LINE
@@4:	push	es
	call	PARSE_PROLOG_TYPE_TOKEN
	call	PARSE_LANGUAGE_TOKEN
	pop	es
	call	NEXT_TOKEN
	jne	@@1
	test	byte ptr ds:[PARSED_LANGUAGE], MODELF_LANGUAGE_GIVEN
	je	@@1
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@1
	add	si, 2
	push	si
	call	SKIP_REST_OF_LINE
	push	ss
	pop	es
	mov	di, CALLPROC_NAME
	mov	cx, 8
	call	far ptr PUSH_SOURCE
	pop	si
	mov	word ptr ds:[FRAME_OFFSET], 0
	mov	bx, offset CALL_ARGUMENTS
	test	byte ptr ds:[PARSED_LANGUAGE], MODELF_CALLEE_POPS
	jne	@@5
	mov	bx, offset CALL_ARGUMENTS_REVERSE
@@5:	call	bx
	push	ss
	pop	es
	push	si
	mov	di, GENERATED_LINE
	mov	si, CALL_TEXT
	call	COPY_STRING_NO_END
	mov	si, word ptr ds:[ITEM_NAME_SYMBOL]
	mov	bx, word ptr ds:[ITEM_NAME_TOKEN]
	call	CALL_ARG_TEXT
	mov	al, 0Dh
	stosb
	mov	bx, GENERATED_LINE
	call	far ptr QUEUE_TEXT_LINE
	test	byte ptr ds:[PARSED_LANGUAGE], MODELF_CALLEE_POPS
	jne	@@6
	mov	ax, word ptr ds:[FRAME_OFFSET]
	and	ax, ax
	je	@@6
	push	ss
	pop	es
	mov	di, ADD_SP_VALUE
	call	PUT_HEX_WORD
	mov	bx, ADD_SP_TEXT
	call	far ptr QUEUE_TEXT_LINE
@@6:	call	far ptr START_QUEUED_TEXT
	pop	si
	jmp	END_OF_STATEMENT
; CALL_ARGUMENTS, CALL_PUSH_ARGUMENT: the extended CALL's argument list (CALL proc language,
; arg, ...): a "PUSH arg" line queued for each (in the language's order), and ADD SP,n after for
; the C conventions.
CALL_ARGUMENTS	label	near
	mov	bx, offset CALL_PUSH_ARGUMENT
	jmp	PARSE_LIST
CALL_ARGUMENTS_REVERSE	label	near	; the extended CALL's arguments pushed last first (PARSED_LANGUAGE bit 20h clear)
@@7:	push	si
	call	NEXT_TOKEN
	je	@@8
	mov	cx, E_MISSING_TERM_IN_LIST
	call	ERROR_REPORT
	pop	ax
	ret
@@8:	add	si, 2
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@9
	call	NEXT_TOKEN
	je	@@8
	mov	word ptr ds:[ITEM_TYPE_STRUC], si
	jmp	short @@10
@@9:	call	@@7
@@10:	pop	si
	call	CALL_PUSH_ARGUMENT
	mov	si, word ptr ds:[ITEM_TYPE_STRUC]
	ret
CALL_PUSH_ARGUMENT:	push	si
	push	ss
	pop	es
	mov	di, GENERATED_LINE
	mov	si, PUSH_TEXT
	call	COPY_STRING_NO_END
	pop	si
	push	es
	push	di
	push	si
	call	PARSE_OPERAND
	je	@@1
	pop	ax
	pop	ax
	pop	ax
	ret
@@1:	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	call	PUSH_ARGUMENT_SIZE
	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0
	add	word ptr ds:[FRAME_OFFSET], ax
	mov	bx, si
	pop	si
	pop	di
	pop	es
	call	CALL_ARG_TEXT
	push	es
	push	di
	push	si
	call	PARSE_OPERAND
	je	@@1
	pop	ax
	pop	di
	pop	es
	mov	al, CR
	stosb
	push	si
	mov	bx, GENERATED_LINE
	call	far ptr QUEUE_TEXT_LINE
	pop	si
	xor	al, al
	ret

; CALL_ARG_TEXT: the tokens from SI up to BX written as text at ES:DI (DI advanced): each name as
; its symbol's name followed by a blank, any other token as its character; used for the extended
; CALL's queued "CALL target" and "PUSH arg" lines.
CALL_ARG_TEXT:	push	es
	push	di
	push	bx
	call	NEXT_TOKEN
	pop	bx
	mov	ax, dx
	pop	di
	pop	es
	and	ah, ah
	je	@@1
	push	bx
	push	si
	call	COPY_SYMBOL_NAME
	pop	si
	pop	bx
	mov	al, ' '
	stosb
	jmp	short @@2
@@1:	stosb
@@2:	add	si, 2
	cmp	si, bx
	jne	CALL_ARG_TEXT
	ret

; DIR_LOCAL: the LOCAL directive.
DIR_LOCAL:	call	DIRECTIVE_START
	jne	@@2
	call	NOTE_FRAME_NEEDED
	call	LOCAL_START_OFFSET
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_PROLOG_PENDING
	je	@@1
	sub	ax, word ptr ds:[PROC_LOCAL_SIZE]
	sbb	dx, word ptr ds:[PROC_LOCAL_SIZE+2]
@@1:	mov	word ptr ds:[FRAME_OFFSET], ax
	mov	word ptr ds:[FRAME_OFFSET+2], dx
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_CALLEE_POPS
	je	@@3
	push	si
	mov	bx, offset LOCAL_ITEM_SIZE
	call	PARSE_LIST
	pop	si
	push	word ptr ds:[FRAME_OFFSET]
	push	word ptr ds:[FRAME_OFFSET+2]
	mov	bx, offset LOCAL_ITEM_UP
	call	PARSE_LIST
	pop	word ptr ds:[FRAME_OFFSET+2]
	pop	word ptr ds:[FRAME_OFFSET]
	jmp	short @@4
@@2:	jmp	SKIP_REST_OF_LINE
@@3:	mov	bx, offset LOCAL_ITEM_DOWN
	call	PARSE_LIST
@@4:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_PROLOG_PENDING
	je	@@5
	call	LOCAL_START_OFFSET
	sub	ax, word ptr ds:[FRAME_OFFSET]
	sbb	dx, word ptr ds:[FRAME_OFFSET+2]
	mov	word ptr ds:[PROC_LOCAL_SIZE], ax
	mov	word ptr ds:[PROC_LOCAL_SIZE+2], dx
@@5:	call	NEXT_TOKEN
	jne	@@6
	cmp	ax, word ptr ds:[KW_EQUALS]
	jne	@@6
	add	si, 2
	call	NEXT_TOKEN
	jne	@@7
	mov	ax, dx
	call	NOT_A_NAME
	je	@@7
	add	si, 2
	mov	cx, ax
	call	LOCAL_START_OFFSET
	sub	ax, word ptr ds:[FRAME_OFFSET]
	sbb	dx, word ptr ds:[FRAME_OFFSET+2]
	call	NUMBER_EQUALS_VALUE
@@6:	jmp	END_OF_STATEMENT
@@7:	mov	cx, E_MISSING_ARGUMENT_SIZE
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT

; LOCAL_ITEM_SIZE, LOCAL_ITEM_UP, LOCAL_ITEM_DOWN: DIR_LOCAL's routines for each name (through
; PARSE_LIST), chosen by the procedure's language, not by the item: with PROCF_CALLEE_POPS (the
; language that pushes arguments in order and pops them itself, as in INS_CALL) LOCAL_ITEM_SIZE
; first moves the frame offset down by every item's size without defining anything, then
; LOCAL_ITEM_UP defines each name from there counting up (FRAME_ITEM_UP); otherwise LOCAL_ITEM_DOWN
; defines each below the last (FRAME_ITEM_DOWN). An item whose type is a forward reference
; ([ITEM_TYPE_SYMBOL] set) is "Illegal forward reference" (ERROR_ITEM_FORWARD_REF) in
; LOCAL_ITEM_SIZE and LOCAL_ITEM_DOWN, and passed over in LOCAL_ITEM_UP.
LOCAL_ITEM_SIZE:	call	ITEM_SIZE
	jne	DIR_LOCAL_RET
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0
	jne	LOCAL_ITEM_FORWARD_REF
	sub	word ptr ds:[FRAME_OFFSET], bx
	sbb	word ptr ds:[FRAME_OFFSET+2], cx
; RETURN_ZERO: return with AL = 0 (zero flag): the item done (LOCAL_ITEM_SIZE, or LOCAL_ITEM_UP with
; [ITEM_TYPE_SYMBOL] set).
RETURN_ZERO:	xor	al, al
; DIR_LOCAL_RET: the return shared by the LOCAL_ITEM_SIZE routines (ITEM_SIZE's failure kept).
DIR_LOCAL_RET:	ret
; LOCAL_ITEM_FORWARD_REF: ERROR_ITEM_FORWARD_REF for an item whose type is [ITEM_TYPE_SYMBOL]
; (LOCAL_ITEM_SIZE and LOCAL_ITEM_DOWN).
LOCAL_ITEM_FORWARD_REF:	jmp	ERROR_ITEM_FORWARD_REF
LOCAL_ITEM_UP:	call	ITEM_SIZE
	jne	DIR_LOCAL_RET
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0
	jne	RETURN_ZERO
	jmp	FRAME_ITEM_UP
LOCAL_ITEM_DOWN:	call	ITEM_SIZE
	jne	DIR_LOCAL_RET
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0
	jne	LOCAL_ITEM_FORWARD_REF
	jmp	FRAME_ITEM_DOWN

; LOCAL_START_OFFSET: DX:AX = where LOCAL's frame items start below BP: 0, or -2 when the MODEL's
; default prolog type (MODEL_PROLOG_TYPE) is 1, WINDOWS (whose prolog saves DS below BP; inferred).
; It tests the MODEL default, not the procedure's own prolog type.
LOCAL_START_OFFSET:	xor	ax, ax
	mov	dx, ax
	cmp	byte ptr ds:[MODEL_PROLOG_TYPE], 1
	jne	@@1
	mov	ax, 0FFFEh
	cwd
@@1:	ret

; DIR_ARG: the ARG directive.
DIR_ARG:	call	DIRECTIVE_START
	je	ARG_LIST
	db	0E9h	; jmp near ptr DIR_ARG_SKIP: a forward jump TASM would make short (EBh, nop), the displacement an expression
	dw	DIR_ARG_SKIP-($+2)

; ARG_LIST: the arguments of ARG and of a PROC line (from USES_LIST_TO_ARG_LIST): the first
; argument's frame offset (ARG_FRAME_START) is 2 for the saved BP plus the return address (2, or 4
; in a USE32 segment, doubled with RSF_FAR_PROC, a far procedure; inferred);
; while the procedure's prolog is pending (PROCF_PROLOG_PENDING) the items go above the
; arguments already declared (PROC_ARG_SIZE). Then RETURNS (PARSE_RETURNS) or the items: with
; PROCF_CALLEE_POPS all sizes added first (ARG_ITEM_SKIP), then each name defined from
; the top down (ARG_ITEM_DOWN); otherwise each upward (ARG_ITEMS, ARG_ITEM); then ARG_TOTALS.
ARG_LIST:	call	NOTE_FRAME_NEEDED
	mov	dx, 2
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@1
	call	SEGMENT_USE32_FLAG
	mov	ax, 4
	jne	@@2
@@1:	mov	ax, 2
@@2:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	je	@@3
	shl	ax, 1
@@3:	add	ax, dx
	mov	word ptr ds:[ARG_FRAME_START], ax
	mov	word ptr ds:[FRAME_OFFSET], ax
	mov	word ptr ds:[FRAME_OFFSET+2], 0
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_PROLOG_PENDING
	je	@@4
	mov	ax, word ptr ds:[PROC_ARG_SIZE]
	mov	cx, word ptr ds:[PROC_ARG_SIZE+2]
	mov	bx, ax
	or	bx, cx
	je	@@4
	add	word ptr ds:[FRAME_OFFSET], ax
	adc	word ptr ds:[FRAME_OFFSET+2], cx
@@4:	call	NEXT_TOKEN
	jne	@@5
	cmp	ax, word ptr ds:[SYM_RETURNS]
	je	PARSE_RETURNS
@@5:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_CALLEE_POPS
	je	ARG_ITEMS
	push	si
	mov	bx, offset ARG_ITEM_SKIP
	call	PARSE_LIST
	pop	si
	push	word ptr ds:[FRAME_OFFSET]
	push	word ptr ds:[FRAME_OFFSET+2]
	mov	bx, offset ARG_ITEM_DOWN
	call	PARSE_LIST
	pop	word ptr ds:[FRAME_OFFSET+2]
	pop	word ptr ds:[FRAME_OFFSET]
	jmp	short ARG_TOTALS
; DIR_ARG_SKIP: DIR_ARG's exit when DIRECTIVE_START declines the line: on to SKIP_REST_OF_LINE.
DIR_ARG_SKIP:	jmp	SKIP_REST_OF_LINE

; ARG_ITEMS: ARG's list, each item through ARG_ITEM.
ARG_ITEMS:	mov	bx, offset ARG_ITEM
	call	PARSE_LIST

; ARG_TOTALS: after ARG's or PROC's arguments: while the procedure's prolog is pending
; (PROCF_PROLOG_PENDING) PROC_ARG_SIZE := the frame offset minus ARG_FRAME_START, the
; arguments' total size (for RET n); then an optional "= name" defines name as that size
; (NUMBER_EQUALS_VALUE; no name is "Missing argument size variable", ERROR_ARG_SIZE); then RETURNS
; (PARSE_RETURNS).
ARG_TOTALS:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_PROLOG_PENDING
	je	@@1
	mov	ax, word ptr ds:[FRAME_OFFSET]
	mov	dx, word ptr ds:[FRAME_OFFSET+2]
	sub	ax, word ptr ds:[ARG_FRAME_START]
	sbb	dx, 0
	mov	word ptr ds:[PROC_ARG_SIZE], ax
	mov	word ptr ds:[PROC_ARG_SIZE+2], dx
@@1:	call	NEXT_TOKEN
	jne	END_STATEMENT_JUMP_2
	cmp	ax, word ptr ds:[KW_EQUALS]
	jne	PARSE_RETURNS
	add	si, 2
	call	NEXT_TOKEN
	jne	ERROR_ARG_SIZE
	mov	ax, dx
	call	NOT_A_NAME
	je	ERROR_ARG_SIZE
	add	si, 2
	mov	cx, ax
	mov	ax, word ptr ds:[FRAME_OFFSET]
	mov	dx, word ptr ds:[FRAME_OFFSET+2]
	sub	ax, word ptr ds:[ARG_FRAME_START]
	sbb	dx, 0
	call	NUMBER_EQUALS_VALUE

; PARSE_RETURNS: ARG's RETURNS part: the arguments that stay on the stack.
PARSE_RETURNS:	call	NEXT_TOKEN
	jne	END_STATEMENT_JUMP_2
	cmp	ax, word ptr ds:[SYM_RETURNS]
	jne	END_STATEMENT_JUMP_2
	add	si, 2
	mov	bx, offset ARG_ITEM
	call	PARSE_LIST
; END_STATEMENT_JUMP_2: ARG's exit, with or without a RETURNS part: on to END_OF_STATEMENT.
END_STATEMENT_JUMP_2:	jmp	END_OF_STATEMENT

; ERROR_ARG_SIZE: "Missing argument size variable".
ERROR_ARG_SIZE:	mov	cx, E_MISSING_ARGUMENT_SIZE
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT

; ARG_ITEM_SKIP: see the comment at ARG_ITEM, below.
ARG_ITEM_SKIP:	call	ITEM_SIZE
	jne	ERROR_ARG_SIZE_RET
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0
	jne	ARG_ITEM_FORWARD_REF
	add	word ptr ds:[FRAME_OFFSET], bx
	adc	word ptr ds:[FRAME_OFFSET+2], cx
	xor	al, al
	ret

; ARG_ITEM_DOWN: see the comment at ARG_ITEM, below.
ARG_ITEM_DOWN:	call	ITEM_SIZE
	jne	ERROR_ARG_SIZE_RET
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0
	jne	RETURN_ZERO_2

; FRAME_ITEM_DOWN, FRAME_ITEM_UP: a frame item defined below the offset (which moves down first),
; or at it (which then moves up).
FRAME_ITEM_DOWN:	sub	word ptr ds:[FRAME_OFFSET], bx
	sbb	word ptr ds:[FRAME_OFFSET+2], cx
	call	DEFINE_FRAME_ITEM
	xor	al, al
	ret

; ARG_ITEM, ARG_ITEM_DOWN, ARG_ITEM_SKIP: ARG's (and RETURNS') routines for each name: defined at
; the frame offset, which moves up (or down) by its size; or only the offset moved.
ARG_ITEM:	call	ITEM_SIZE
	jne	ERROR_ARG_SIZE_RET
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0
	jne	ARG_ITEM_FORWARD_REF
FRAME_ITEM_UP:	push	bx
	push	cx
	call	DEFINE_FRAME_ITEM
	pop	cx
	pop	bx
	add	word ptr ds:[FRAME_OFFSET], bx
	adc	word ptr ds:[FRAME_OFFSET+2], cx
; RETURN_ZERO_2: a frame item's success return (AL = 0); ARG_ITEM_DOWN comes here to skip an
; item whose type is a forward reference.
RETURN_ZERO_2:	xor	al, al
; ERROR_ARG_SIZE_RET: a frame item routine's plain return (ITEM_SIZE's failure flags kept).
ERROR_ARG_SIZE_RET:	ret
; ARG_ITEM_FORWARD_REF: a frame item whose type is a forward reference: ERROR_ITEM_FORWARD_REF.
ARG_ITEM_FORWARD_REF:	jmp	ERROR_ITEM_FORWARD_REF

; DIR_USES: the USES directive.
DIR_USES:	call	DIRECTIVE_START
	jne	@@3
	call	NOTE_FRAME_NEEDED
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_LANGUAGE_GIVEN
	jne	@@1
	mov	cx, E_USES_WITHOUT_LANGUAGE+ERRF_WARNING
	call	ERROR_REPORT
@@1:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_PROLOG_PENDING
	jne	@@2
	mov	byte ptr ds:[USES_COUNT], 0
@@2:	mov	bx, offset USES_REGISTER
	call	PARSE_LIST
	jmp	END_OF_STATEMENT
@@3:	jmp	SKIP_REST_OF_LINE

; USES_REGISTER: one register of a USES list (eight at most).
USES_REGISTER:	call	NEXT_TOKEN
	jne	@@3
	call	NOT_A_NAME
	je	@@2
	add	si, 2
	mov	ax, dx
	mov	bl, byte ptr ds:[USES_COUNT]
	cmp	bl, 8
	je	@@1
	inc	byte ptr ds:[USES_COUNT]
	xor	bh, bh
	shl	bx, 1
	mov	word ptr [bx+USES_REGISTERS], ax
	xor	al, al
	ret
@@1:	mov	cx, E_TOO_MANY_USES_REGISTERS
	call	ERROR_REPORT
	xor	al, al
	ret
@@2:	xor	al, al
	dec	al
@@3:	ret

; DIR_EXTRN: the EXTRN directive.
DIR_EXTRN:	call	DIRECTIVE_START
	jne	@@1
	call	RESTART_STATEMENT
	mov	bx, offset EXTRN_PARSE_ITEM
	call	PARSE_LIST
	jmp	END_OF_STATEMENT
@@1:	jmp	SKIP_REST_OF_LINE
; EXTRN_PARSE_ITEM: one EXTRN item parsed (language, name, type), then EXTRN_ITEM.
EXTRN_PARSE_ITEM	label	near
	call	NAME_TYPE_LANG
	jne	DIR_EXTRN_RET
; EXTRN_ITEM: one name of an EXTRN list (after EXTRN_PARSE_ITEM), or a GLOBAL name not defined in
; this module (GLOBAL_ITEM's later passes): made an external of its type ([ITEM_TYPE_CODE],
; [ITEM_TYPE_STRUC]): a label type (code bit 20h) at EXTRN_LABEL_ITEM, any other at EXTRN_DEFINE.
; Nothing is done when the type is a forward reference ([ITEM_TYPE_SYMBOL] set). Zero flag set on
; return.
EXTRN_ITEM:	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0
	jne	EXTRN_ITEM_DONE
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]
	mov	di, word ptr ds:[ITEM_TYPE_STRUC]
	test	bl, KIND_LABEL
	jne	EXTRN_LABEL_ITEM
; EXTRN_DEFINE: the symbol ES:BP made an external of a data type (CHECK_EXTERN_NAME, then
; DEFINE_EXTERN_SYMBOL); COMM's items come here too. AL = 0.
EXTRN_DEFINE:	call	CHECK_EXTERN_NAME
	jne	EXTRN_ITEM_DONE
	call	XREF_DEF_IF_LISTING
	call	DEFINE_EXTERN_SYMBOL
; EXTRN_ITEM_DONE: an EXTRN item's success return (AL = 0), also when the item is skipped.
EXTRN_ITEM_DONE:	xor	al, al
	ret
; EXTRN_LABEL_ITEM: the symbol ES:BP made an external label of the type BL (DEFINE_EXTRN_LABEL), its
; type and size from the item's type and count (SET_SYMBOL_SIZE_LENGTH). AL = 0.
EXTRN_LABEL_ITEM:	mov	ax, di
	or	bl, 10h
	call	CHECK_LABEL_NAME
	jne	EXTRN_ITEM_DONE
	call	XREF_DEF_IF_LISTING
	call	DEFINE_EXTRN_LABEL
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]
	mov	cx, word ptr ds:[ITEM_TYPE_STRUC]
	call	TYPE_SIZE
	mov	cx, word ptr ds:[ITEM_COUNT]
	mov	di, word ptr ds:[ITEM_COUNT+2]
	call	SET_SYMBOL_SIZE_LENGTH
	xor	al, al
; DIR_EXTRN_RET: an EXTRN item's return with NAME_TYPE_LANG's failure flags.
DIR_EXTRN_RET:	ret

; DIR_COMM: the COMM directive.
DIR_COMM:	call	DIRECTIVE_START
	jne	@@1
	call	RESTART_STATEMENT
	mov	bx, offset COMM_ITEM
	call	PARSE_LIST
	jmp	END_OF_STATEMENT
@@1:	jmp	SKIP_REST_OF_LINE
COMM_ITEM	label	near	; DIR_COMM's item routine for PARSE_LIST
	push	word ptr ds:[MODE_FLAGS]
	or	word ptr ds:[MODE_FLAGS], MODEF_P386
	call	COMM_ITEM_TYPE
	pop	word ptr ds:[MODE_FLAGS]
	jne	@@4
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0
	jne	@@3
	mov	cx, word ptr ds:[ITEM_NAME_SYMBOL]
	jcxz	@@3
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]
	mov	di, word ptr ds:[ITEM_TYPE_STRUC]
	test	bl, KIND_LABEL
	jne	@@2
	jmp	EXTRN_DEFINE
@@2:	mov	ax, di
	or	bl, 10h
	call	CHECK_LABEL_NAME
	jne	@@3
	call	XREF_DEF_IF_LISTING
	push	si
	push	ax
	push	bx
	mov	cx, ax
	call	TYPE_SIZE
	mov	cx, word ptr ds:[ITEM_BRACKET_COUNT]	; (*1)
	mov	di, word ptr ds:[ITEM_BRACKET_COUNT+2]
	call	MUL_CHECKED
	mov	dx, word ptr [bx]
	mov	si, word ptr [bx+2]
	pop	bx
	pop	ax
	mov	cx, word ptr ds:[ITEM_COUNT]
	mov	di, word ptr ds:[ITEM_COUNT+2]
	mov	bh, byte ptr ds:[COMM_DISTANCE]
	call	DEFINE_COMM_SYMBOL
	pop	si
@@3:	xor	al, al
@@4:	ret

; DIR_GLOBAL: the GLOBAL directive.
DIR_GLOBAL:	call	DIRECTIVE_START
	jne	@@1
	call	RESTART_STATEMENT
	mov	bx, offset GLOBAL_ITEM
	call	PARSE_LIST
	jmp	END_OF_STATEMENT
@@1:	jmp	SKIP_REST_OF_LINE

; GLOBAL_ITEM: one name of a GLOBAL list (only GLOBAL; PUBLIC uses PUBLIC_ITEM), its language and
; type parsed (NAME_TYPE_LANG). A name not yet defined: while
; PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND are clear (the first pass) declared GLOBAL with its type
; (MAKE_GLOBAL, unless the type is a forward reference) and the line marked as having a forward
; reference; in a later pass made an external (EXTRN_ITEM) if it was used in this module
; (GLOBAL_WAS_USED: UNDEF_FLAGS bit 80h, set when its type or length was asked for, GLOBAL_TYPE and
; SYMBOL_LENGTH), else left alone. A defined name is made public (MARK_PUBLIC): an external label
; (kind with bits 20h and 10h) goes to EXTRN_ITEM instead; a text macro (kind 1) is "Can't make
; variable public"; an external (9) is left alone; a label whose kind (type code), structure or
; count (SYMBOL_LENGTH) differs from the GLOBAL's, or an equate (8, 0Ch) given a type, gets the
; warning "Global type doesn't match symbol type" (when WARNF_GTP).
GLOBAL_ITEM:	call	NAME_TYPE_LANG
	jne	@@2
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]
	call	SYMBOL_KIND
	mov	bh, al
	and	bh, 3Fh
	cmp	bh, 0
	jne	@@5
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	@@3
	cmp	word ptr ds:[ITEM_TYPE_SYMBOL], 0
	jne	@@1
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]
	mov	ax, word ptr ds:[ITEM_TYPE_STRUC]
	call	MAKE_GLOBAL
@@1:	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	xor	al, al
@@2:	ret
@@3:	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]
	call	GLOBAL_WAS_USED
	je	@@10
@@4:	jmp	EXTRN_ITEM
@@5:	test	bh, 20h
	je	@@6
	test	bh, 10h
	jne	@@4
	and	bh, bh
	je	@@9
	cmp	bh, byte ptr ds:[ITEM_TYPE_CODE]
	jne	@@8
	cmp	di, word ptr ds:[ITEM_TYPE_STRUC]
	jne	@@8
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_LENGTH
	cmp	ax, word ptr ds:[ITEM_COUNT]
	jne	@@8
	cmp	dx, word ptr ds:[ITEM_COUNT+2]
	jne	@@8
	jmp	short @@9
@@6:	and	bh, 1Fh
	cmp	bh, 1
	je	@@11
	cmp	bh, 9
	je	@@10
	cmp	bh, 8
	je	@@7
	cmp	bh, 0Ch
	jne	@@9
@@7:	cmp	byte ptr ds:[ITEM_TYPE_CODE], TC_NONE
	je	@@9
@@8:	test	word ptr ds:[WARNING_FLAGS], WARNF_GTP
	je	@@9
	mov	di, word ptr ds:[ITEM_NAME_SYMBOL]
	mov	cx, E_GLOBAL_TYPE_MISMATCH+ERRF_WARNING+ERRF_SYMBOL
	call	ERROR_REPORT
@@9:	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	MARK_PUBLIC
@@10:	xor	al, al
	ret
@@11:	mov	di, word ptr ds:[ITEM_NAME_SYMBOL]
	mov	cx, E_CANT_MAKE_VARIABLE_PUBLIC+ERRF_SYMBOL
	call	ERROR_REPORT
	xor	al, al
	ret

; DIR_PUBLIC: the PUBLIC directive.
DIR_PUBLIC:	call	DIRECTIVE_START
	jne	@@1
	call	RESTART_STATEMENT
	mov	bx, offset PUBLIC_ITEM
	call	PARSE_LIST
	jmp	END_OF_STATEMENT
@@1:	jmp	SKIP_REST_OF_LINE

; PUBLIC_ITEM, PUBLICDLL_ITEM: one name of a PUBLIC or PUBLICDLL list (its language first,
; PARSE_LANG_MODIFIERS), made public through MAKE_PUBLIC or MAKE_PUBLICDLL (AX its token, DX its
; symbol).
PUBLIC_ITEM:	call	PARSE_LANG_MODIFIERS
	jne	@@1
	mov	ax, word ptr ds:[ITEM_NAME_TOKEN]
	mov	dx, word ptr ds:[ITEM_NAME_SYMBOL]
	call	MAKE_PUBLIC
	xor	al, al
@@1:	ret

; DIR_PUBLICDLL: the PUBLICDLL directive.
DIR_PUBLICDLL:	call	DIRECTIVE_START
	jne	@@1
	call	RESTART_STATEMENT
	mov	bx, offset PUBLICDLL_ITEM
	call	PARSE_LIST
	jmp	END_OF_STATEMENT
@@1:	jmp	SKIP_REST_OF_LINE
PUBLICDLL_ITEM:	call	PARSE_LANG_MODIFIERS
	jne	@@1
	mov	ax, word ptr ds:[ITEM_NAME_TOKEN]
	mov	dx, word ptr ds:[ITEM_NAME_SYMBOL]
	call	MAKE_PUBLICDLL
	xor	al, al
@@1:	ret

; DIR_ASSUME: the ASSUME directive.
DIR_ASSUME:	call	DIRECTIVE_START
	jne	@@1
	mov	bx, offset ASSUME_ITEM
	call	PARSE_LIST
	jmp	END_OF_STATEMENT
@@1:	jmp	SKIP_REST_OF_LINE

; ASSUME_ITEM: one item of an ASSUME: a segment register, a colon, and a segment, group or
; NOTHING.
ASSUME_ITEM:	call	NEXT_TOKEN
	jne	@@7
	cmp	ax, word ptr ds:[KW_NOTHING]
	je	@@1
	call	NOT_A_NAME
	jne	@@2
	xor	al, al
	dec	al
	ret
@@1:	call	ASSUME_NOTHING_ALL
	add	si, 2
	xor	al, al
	ret
@@2:	add	si, 2
	push	ax
	call	NEXT_TOKEN
	pop	bx
	jne	@@7
	cmp	ax, word ptr ds:[KW_COLON]
	mov	ax, bx
	je	@@3
	mov	cx, E_NEED_COLON
	call	ERROR_REPORT
	jmp	short @@4
@@3:	add	si, 2
@@4:	push	ax
	call	PARSE_OPERAND
	pop	ax
	je	@@5
	mov	cx, E_NEED_EXPRESSION
	call	ERROR_REPORT
	push	ax
	call	NEW_OPERAND
	pop	ax
@@5:	call	IS_REGISTER_SYMBOL
	je	@@6
	mov	cx, E_ASSUME_NEEDS_SEGREG
	call	ERROR_REPORT
	xor	al, al
	ret
@@6:	mov	cx, ax
	jmp	ASSUME_ITEM_VALUE
@@7:	ret

; DIR_PURGE: the PURGE directive.
DIR_PURGE:	call	DIRECTIVE_START
	jne	@@4
@@1:	call	@@5
	je	@@2
	mov	cx, E_MISSING_TERM_IN_LIST
	call	ERROR_REPORT
@@2:	call	NEXT_TOKEN
	jne	@@3
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@3
	add	si, 2
	jmp	@@1
@@3:	jmp	END_OF_STATEMENT
@@4:	jmp	SKIP_REST_OF_LINE
@@5:	call	NEXT_TOKEN_RAW
	jne	@@8
	call	NOT_A_NAME
	je	@@7
	add	si, 2
	call	far ptr HANDLE_ADDRESS
	push	es
	push	bp
	call	IS_MACRO_WITH_BODY
	pop	bp
	pop	es
	jne	@@6
	call	CHECK_MACRO_NAME
	jne	@@6
	call	DEFINE_MACRO_SYMBOL
@@6:	xor	al, al
	ret
@@7:	xor	al, al
	dec	al
@@8:	ret

; DIR_PCT: the % directive.
DIR_PCT:	call	RESTART_STATEMENT
	call	NEW_REPEAT_BLOCK
	call	TOKEN_POSITION
	push	cx
	call	NEXT_TOKEN_RAW_BACKSLASH
	pop	si
	push	es
	push	bp
	call	MACRO_STORE_LINE
	pop	bp
	pop	es
	mov	ax, word ptr ds:[SYM_MACRO]
	push	es
	push	bp
	call	EXPAND_PCT_LINE
	pop	bp
	pop	es
	jmp	FREE_PARAGRAPH

; DIR_REPT: the REPT directive.
DIR_REPT:	call	DIRECTIVE_START
	jne	@@3
	call	PARSE_OPERAND
	je	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	jne	@@1
	mov	cx, E_NEED_EXPRESSION
	call	ERROR_REPORT
@@1:	call	NEW_OPERAND
@@2:	call	OPERAND_VALUE
	mov	word ptr ds:[REPT_COUNT], ax
	mov	word ptr ds:[REPT_COUNT+2], cx
	call	END_OF_STATEMENT
	call	NEW_REPEAT_BLOCK
	mov	word ptr ds:[MACRO_BLOCK], bp
	mov	word ptr ds:[MACRO_BLOCK+2], es
	call	MACRO_BODY_START
	mov	bx, word ptr ds:[REPT_COUNT]
	mov	dx, word ptr ds:[REPT_COUNT+2]
	mov	ax, word ptr ds:[SYM_REPT]
	les	bp, dword ptr ds:[MACRO_BLOCK]
	call	EXPAND_REPT
	les	bp, dword ptr ds:[MACRO_BLOCK]
	jmp	FREE_PARAGRAPH
@@3:	jmp	SKIP_MACRO_BODY

; DIR_IRP: the IRP directive.
DIR_IRP:	call	DIRECTIVE_START
	jne	@@4
	call	NEW_REPEAT_BLOCK
	mov	word ptr ds:[MACRO_BLOCK], bp
	mov	word ptr ds:[MACRO_BLOCK+2], es
	call	NEXT_TOKEN_RAW
	jne	@@3
	mov	ax, dx
	call	NOT_A_NAME
	je	@@3
	les	bp, dword ptr ds:[MACRO_BLOCK]
	call	ADD_MACRO_ARG
	add	si, 2
	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@2
	add	si, 2
	call	PARSE_IRP
	call	MACRO_BODY_START
	les	bp, dword ptr ds:[MACRO_BLOCK]
	mov	ax, word ptr ds:[SYM_IRP]
	call	EXPAND_IRP
@@1:	les	bp, dword ptr ds:[MACRO_BLOCK]
	jmp	FREE_PARAGRAPH
@@2:	mov	cx, E_MISSING_ARGUMENT_LIST
	call	ERROR_REPORT
	jmp	@@1
@@3:	mov	cx, E_MISSING_DUMMY_ARGUMENT
	call	ERROR_REPORT
	jmp	@@1
@@4:	jmp	SKIP_MACRO_BODY

; DIR_IRPC: the IRPC directive.
DIR_IRPC:	call	DIRECTIVE_START
	jne	@@4
	call	NEW_REPEAT_BLOCK
	mov	word ptr ds:[MACRO_BLOCK], bp
	mov	word ptr ds:[MACRO_BLOCK+2], es
	call	NEXT_TOKEN_RAW
	jne	@@3
	mov	ax, dx
	call	NOT_A_NAME
	je	@@3
	les	bp, dword ptr ds:[MACRO_BLOCK]
	call	ADD_MACRO_ARG
	add	si, 2
	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@2
	add	si, 2
	call	PARSE_IRPC
	call	MACRO_BODY_START
	les	bp, dword ptr ds:[MACRO_BLOCK]
	mov	ax, word ptr ds:[SYM_IRPC]
	call	EXPAND_IRPC
@@1:	les	bp, dword ptr ds:[MACRO_BLOCK]
	jmp	FREE_PARAGRAPH
@@2:	mov	cx, E_MISSING_ARGUMENT_LIST
	call	ERROR_REPORT
	jmp	@@1
@@3:	mov	cx, E_MISSING_DUMMY_ARGUMENT
	call	ERROR_REPORT
	jmp	@@1
@@4:	jmp	SKIP_MACRO_BODY

; NAMED_MACRO: name MACRO (MASM's order), into DEFINE_MACRO.
NAMED_MACRO:	call	DIRECTIVE_START
	jne	ERROR_MACRO_ID_TO_SKIP_MACRO_BODY
	call	NAME_SYMBOL
	sub	si, 2
	mov	ax, dx
	jmp	short DEFINE_MACRO

; DIR_MACRO: the MACRO directive.
DIR_MACRO:	call	DIRECTIVE_START
	jne	ERROR_MACRO_ID_TO_SKIP_MACRO_BODY
	call	NEXT_TOKEN_RAW
	jne	ERROR_MACRO_ID
	call	NOT_A_NAME
	je	ERROR_MACRO_ID
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	DEFINE_MACRO
	mov	cx, E_NAME_MUST_COME_FIRST
	jmp	ERROR_REPORT
; DEFINE_MACRO: the macro's name symbol AX checked and made a macro (DEFINE_MACRO_WITH_BODY), its
; block kept at [MACRO_BLOCK]; then its parameters.
DEFINE_MACRO:	call	far ptr HANDLE_ADDRESS
	call	CHECK_MACRO_NAME
	jne	ERROR_MACRO_ID_TO_SKIP_MACRO_BODY
	call	XREF_DEF_IF_LISTING
	call	DEFINE_MACRO_WITH_BODY
	mov	word ptr ds:[MACRO_BLOCK], bp
	mov	word ptr ds:[MACRO_BLOCK+2], es
@@1:	add	si, 2
	call	NEXT_TOKEN_RAW
	jne	MACRO_BODY_START
	mov	ax, dx
	call	NOT_A_NAME
	je	@@2
	add	si, 2
	les	bp, dword ptr ds:[MACRO_BLOCK]
	call	ADD_MACRO_ARG
	call	NEXT_TOKEN_RAW
	jne	MACRO_BODY_START
	cmp	ax, word ptr ds:[KW_COMMA]
	je	@@1
@@2:	mov	cx, E_ILLEGAL_MACRO_ARGUMENT
	call	ERROR_REPORT
	jmp	short MACRO_BODY_START

; ERROR_MACRO_ID: "Missing macro ID".
ERROR_MACRO_ID:	mov	cx, E_MISSING_MACRO_ID
	call	ERROR_REPORT
; ERROR_MACRO_ID_TO_SKIP_MACRO_BODY: go on at SKIP_MACRO_BODY, the macro's body passed over: a jump
; island placed after ERROR_MACRO_ID, which falls into it; NAMED_MACRO and DIR_MACRO jump here in a
; false conditional, DEFINE_MACRO when the name is refused.
ERROR_MACRO_ID_TO_SKIP_MACRO_BODY:	jmp	SKIP_MACRO_BODY

; MACRO_BODY_START: a macro's body begins (nesting 1), then its lines are read.
MACRO_BODY_START:	mov	word ptr ds:[MACRO_NESTING], 1

; MACRO_BODY_LINE, MACRO_KEEP_LINE: read a macro's body: its LOCAL lines first (each name added),
; then each line kept until the ENDM that closes it (a nested MACRO counted).
MACRO_BODY_LINE:	call	NEXT_LINE
	mov	word ptr ds:[MACRO_LINE_START], si
	xor	si, si
	call	TOKEN_POSITION
	push	cx
	call	NEXT_TOKEN_RAW_BACKSLASH
	pop	cx
	jne	MACRO_KEEP_LINE
	cmp	ax, word ptr ds:[SYM_LOCAL]
	jne	MACRO_LINE_KIND
; MACRO_LOCAL_NEXT, MACRO_LOCAL_NAME: a macro body's LOCAL line: each name added as a local.
MACRO_LOCAL_NEXT	label	near
@@1:	add	si, 2
	call	NEXT_TOKEN_RAW
	jne	MACRO_BODY_LINE
	mov	ax, dx
MACRO_LOCAL_NAME	label	near
	call	NOT_A_NAME
	je	@@2
	add	si, 2
	les	bp, dword ptr ds:[MACRO_BLOCK]
	call	ADD_MACRO_LOCAL
	call	NEXT_TOKEN_RAW
	jne	MACRO_BODY_LINE
	cmp	ax, word ptr ds:[KW_COMMA]
	je	MACRO_LOCAL_NEXT
@@2:	mov	cx, E_ILLEGAL_LOCAL_ARGUMENT
	call	ERROR_REPORT
	jmp	MACRO_BODY_LINE
; MACRO_BODY_END: return from the body reader (MACRO_BODY_START, MACRO_BODY_LINE) once the closing
; ENDM is found (MACRO_LINE_KIND; any text before the ENDM kept as a last line); a jump island
; placed after MACRO_LOCAL_NAME.
MACRO_BODY_END:	ret
; MACRO_KEEP_LINE: keep the body line at [MACRO_LINE_START] (MACRO_STORE_LINE), then read the next
; one.
MACRO_KEEP_LINE:	les	bp, dword ptr ds:[MACRO_BLOCK]
	mov	si, word ptr ds:[MACRO_LINE_START]
	call	MACRO_STORE_LINE
	call	NEXT_LINE
	mov	word ptr ds:[MACRO_LINE_START], si
	xor	si, si

; MACRO_KEEP_TOKEN, MACRO_LINE_KIND: a macro body line kept; its first word checked for nested
; MACRO/REPT/IRP/ENDM.
MACRO_KEEP_TOKEN:	call	TOKEN_POSITION
	push	cx
	call	NEXT_TOKEN_RAW_BACKSLASH
	pop	cx
	jne	MACRO_KEEP_LINE
MACRO_LINE_KIND:	mov	word ptr ds:[MACRO_LINE_TOKEN_POS], cx
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	push	ax
	add	si, 2
	call	NEXT_TOKEN_RAW_BACKSLASH
	mov	dx, ax
	pop	ax
	jne	@@1
	cmp	dx, word ptr ds:[SYM_MACRO]
	je	@@3
	cmp	dx, word ptr ds:[KW_COLON]
	jne	@@1
	add	si, 2
	jmp	MACRO_KEEP_TOKEN
@@1:	cmp	ax, word ptr ds:[SYM_PERCENT]
	jne	@@2
	mov	ax, dx
@@2:	cmp	ax, word ptr ds:[SYM_MACRO]
	je	@@3
	cmp	ax, word ptr ds:[SYM_REPT]
	je	@@3
	cmp	ax, word ptr ds:[SYM_IRP]
	je	@@3
	cmp	ax, word ptr ds:[SYM_IRPC]
	je	@@3
	cmp	ax, word ptr ds:[SYM_ENDM]
	jne	MACRO_KEEP_LINE
	dec	word ptr ds:[MACRO_NESTING]
	jne	MACRO_KEEP_LINE
	mov	si, word ptr ds:[MACRO_LINE_START]
	mov	bx, word ptr ds:[MACRO_LINE_TOKEN_POS]
	cmp	si, bx
	je	MACRO_BODY_END
	mov	al, byte ptr [bx]
	push	ax
	push	bx
	mov	byte ptr [bx], CR
	les	bp, dword ptr ds:[MACRO_BLOCK]
	call	MACRO_STORE_LINE
	pop	bx
	pop	ax
	mov	byte ptr [bx], al
	jmp	MACRO_BODY_END
@@3:	inc	word ptr ds:[MACRO_NESTING]
	jmp	MACRO_KEEP_LINE

; SKIP_MACRO_BODY: pass over a macro's or repeat block's body without storing it: lines are read
; (NEXT_LINE, each through DIRECTIVE_START for the listing) up to the ENDM that closes it, nested
; MACRO, REPT, IRP and IRPC blocks counted (MACRO_NESTING; in MASM mode "name MACRO" and a leading
; "label:" are recognized, a leading % passed over). Used for REPT, IRP, IRPC and MACRO in a false
; conditional, and for a MACRO whose name is missing or refused.
SKIP_MACRO_BODY:	mov	word ptr ds:[MACRO_NESTING], 1
@@1:	call	NEXT_LINE
	call	DIRECTIVE_START
	xor	si, si
@@2:	call	NEXT_TOKEN_RAW_BACKSLASH
	jne	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@3
	push	ax
	add	si, 2
	call	NEXT_TOKEN_RAW_BACKSLASH
	mov	dx, ax
	pop	ax
	jne	@@3
	cmp	dx, word ptr ds:[SYM_MACRO]
	je	@@5
	cmp	dx, word ptr ds:[KW_COLON]
	jne	@@3
	add	si, 2
	jmp	@@2
@@3:	cmp	ax, word ptr ds:[SYM_PERCENT]
	jne	@@4
	mov	ax, dx
@@4:	cmp	ax, word ptr ds:[SYM_MACRO]
	je	@@5
	cmp	ax, word ptr ds:[SYM_REPT]
	je	@@5
	cmp	ax, word ptr ds:[SYM_IRP]
	je	@@5
	cmp	ax, word ptr ds:[SYM_IRPC]
	jne	@@6
@@5:	inc	word ptr ds:[MACRO_NESTING]
	jmp	@@1
@@6:	cmp	ax, word ptr ds:[SYM_ENDM]
	jne	@@1
	dec	word ptr ds:[MACRO_NESTING]
	jne	@@1
	ret

; DIR_END: the END directive.
DIR_END:	call	DIRECTIVE_START
	jne	@@5
	call	PARSE_OPERAND
	je	@@1
	cmp	byte ptr ds:[STARTUP_SEEN], 0
	je	@@2
	call	EMIT_STARTUP_END
	jmp	short @@4
@@1:	call	END_START_ADDRESS
	jmp	short @@3
@@2:	call	NO_START_ADDRESS
@@3:	mov	byte ptr ds:[END_SEEN], 0FFh
@@4:	jmp	END_OF_STATEMENT
@@5:	jmp	SKIP_REST_OF_LINE

; DIR_PROC: the PROC directive.
DIR_PROC:	call	DIRECTIVE_START
	jne	@@3
	call	RESTART_STATEMENT
	call	PARSE_LANG_MODIFIERS
	jne	@@2
	call	TYPE_PREFIX_TOKEN
	je	@@1
	call	TYPE_PROC
@@1:	jmp	PROC_DEFINE_LABEL
@@2:	mov	cx, E_DECLARATION_NEEDS_NAME
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
@@3:	jmp	SKIP_REST_OF_LINE

; NAMED_PROC: name PROC (MASM's order): its language, distance and prolog type, then PROC_BODY.
NAMED_PROC:	call	DIRECTIVE_START
	jne	@@4
	push	dx
	call	PARSE_PROLOG_TYPE_TOKEN
	call	PARSE_LANGUAGE_TOKEN
	call	TYPE_PREFIX_TOKEN
	jne	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS+MODEF_NOMASM51
	jne	@@2
	push	es
	push	bp
	mov	al, byte ptr ds:[PARSED_LANGUAGE]
	push	ax
	call	PARSE_LANGUAGE_TOKEN
	pop	ax
	pop	bp
	pop	es
	xchg	byte ptr ds:[PARSED_LANGUAGE], al
	jne	@@2
	xchg	byte ptr ds:[PARSED_LANGUAGE], al
	jmp	short @@2
@@1:	call	TYPE_PROC
@@2:	pop	dx
	push	es
	push	bp
	test	byte ptr ds:[PARSED_LANGUAGE], MODELF_LANGUAGE_GIVEN
	je	@@3
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS+MODEF_NOMASM51
	jne	@@3
	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]
	push	ax
	and	byte ptr ds:[MODEL_AND_LANGUAGE], not MODELF_LANGUAGE
	mov	al, byte ptr ds:[PARSED_LANGUAGE]
	or	byte ptr ds:[MODEL_AND_LANGUAGE], al
	call	DECORATE_PROC_NAME
	pop	ax
	mov	byte ptr ds:[MODEL_AND_LANGUAGE], al
@@3:	call	NAME_SYMBOL
	pop	bp
	pop	es
	mov	word ptr ds:[ITEM_NAME_SYMBOL], dx
	mov	word ptr ds:[ITEM_NAME_TOKEN], ax
	jmp	short PROC_DEFINE_LABEL
@@4:	jmp	SKIP_REST_OF_LINE

; ERROR_NEED_POINTER_TYPE: "Expecting pointer type" for PROC's distance.
ERROR_NEED_POINTER_TYPE:	mov	cx, E_NEED_POINTER_TYPE
	call	ERROR_REPORT
	jmp	short PROC_BODY
; PROC_DEFINE_LABEL: PROC's name taken: "Directive not allowed inside structure definition"
; in a structure; else the distance (TYPE_OPERAND, which must be a label type) and the name defined
; here as a label.
PROC_DEFINE_LABEL:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	PROC_BODY_ERROR
	call	TYPE_OPERAND
	and	ax, ax
	jne	PROC_BODY
	test	bl, 20h
	je	ERROR_NEED_POINTER_TYPE
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	mov	ax, di
	call	CHECK_LABEL_NAME
	jne	PROC_BODY
	call	DEFINE_HERE
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	PROC_BODY
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	NOTE_LABEL_DEFINED

; PROC_BODY: a PROC's attributes taken: the procedure opened (OPEN_PROCEDURE), its prolog type and
; language set in PROC_LANGUAGE_FLAGS; with a language under MASM51 and QUIRKS together
; (MODEF_NOQUIRKS+MODEF_NOMASM51 clear) the name is made public (MAKE_PUBLIC). Then the rest of the
; line: nothing (PROC_FRAME_CHECK), USES (USES_LIST), or the arguments (ARG_LIST, past a comma if
; there is one).
PROC_BODY:	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]
	call	OPEN_PROCEDURE
	and	byte ptr ds:[PROC_LANGUAGE_FLAGS], not (PROCF_LANGUAGE_GIVEN+PROCF_CALLEE_POPS+PROCF_PROLOG_TYPE)
	mov	al, byte ptr ds:[PARSED_PROLOG_TYPE]
	or	byte ptr ds:[PROC_LANGUAGE_FLAGS], al
	mov	al, byte ptr ds:[PARSED_LANGUAGE]
	and	al, MODELF_LANGUAGE_GIVEN+MODELF_CALLEE_POPS
	or	byte ptr ds:[PROC_LANGUAGE_FLAGS], al
	test	al, MODELF_LANGUAGE_GIVEN
	je	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS+MODEF_NOMASM51
	jne	@@1
	mov	ax, word ptr ds:[ITEM_NAME_TOKEN]
	mov	dx, word ptr ds:[ITEM_NAME_SYMBOL]
	call	MAKE_PUBLIC
@@1:	call	NEXT_TOKEN
	jne	PROC_FRAME_CHECK
	cmp	ax, word ptr ds:[KW_USES]
	je	USES_LIST
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	USES_LIST_TO_ARG_LIST
	jmp	short PROC_ARG_AFTER_COMMA
; PROC_BODY_ERROR: "Directive not allowed inside structure definition" (PROC or ENDP inside a
; structure).
PROC_BODY_ERROR:	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT

; USES_LIST: the registers of a USES list (which need a language to take effect).
USES_LIST:	call	NOTE_FRAME_NEEDED
	add	si, 2
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_LANGUAGE_GIVEN
	jne	@@1
	mov	cx, E_USES_WITHOUT_LANGUAGE+ERRF_WARNING
	call	ERROR_REPORT
@@1:	call	USES_REGISTER
	je	@@1
	call	NEXT_TOKEN
	jne	USES_LIST_DONE
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	USES_LIST_DONE
; PROC_ARG_AFTER_COMMA: step past the comma, then PROC's arguments through ARG_LIST (after PROC's
; attributes or its USES list).
PROC_ARG_AFTER_COMMA:	add	si, 2
; USES_LIST_TO_ARG_LIST: PROC's arguments through ARG_LIST (no comma to step past).
USES_LIST_TO_ARG_LIST:	jmp	ARG_LIST

; PROC_FRAME_CHECK: the end of PROC's line: the frame noted as needed (NOTE_FRAME_NEEDED) when the
; prolog type ([PROC_LANGUAGE_FLAGS] low 3 bits) is not NORMAL (WINDOWS, ODDNEAR, ODDFAR), then
; END_OF_STATEMENT.
PROC_FRAME_CHECK:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_PROLOG_TYPE
	je	USES_LIST_DONE
	call	NOTE_FRAME_NEEDED
; USES_LIST_DONE: PROC's line done: on to END_OF_STATEMENT.
USES_LIST_DONE:	jmp	END_OF_STATEMENT

; DIR_ENDP: the ENDP directive.
DIR_ENDP:	call	DIRECTIVE_START
	jne	CHECK_ENDP_MATCH_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	PROC_BODY_ERROR
	call	NEXT_TOKEN
	jne	ENDP_CLOSE
	add	si, 2
	jmp	short CHECK_ENDP_MATCH

; NAMED_ENDP, NAMED_GROUP, NAMED_LABEL, NAMED_SEGMENT: name ENDP, name GROUP, name LABEL and name
; SEGMENT (MASM's order): the name resolved, then the statement.
NAMED_ENDP:	call	DIRECTIVE_START
	jne	CHECK_ENDP_MATCH_SKIP
	call	NAME_SYMBOL
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	CHECK_ENDP_MATCH_ERROR

; CHECK_ENDP_MATCH: ENDP's name must be the open procedure's: else "Unmatched ENDP".
CHECK_ENDP_MATCH:	cmp	dx, word ptr ds:[CURRENT_PROC]
	je	ENDP_CLOSE
	mov	cx, E_UNMATCHED_ENDP+ERRF_SYMBOL
	mov	di, dx
	call	ERROR_REPORT
; ENDP_CLOSE: close the open procedure (CLOSE_PROCEDURE) and end the statement.
ENDP_CLOSE:	call	CLOSE_PROCEDURE
	jmp	END_OF_STATEMENT
; CHECK_ENDP_MATCH_ERROR: "Directive not allowed inside structure definition" for name ENDP.
CHECK_ENDP_MATCH_ERROR:	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT
; CHECK_ENDP_MATCH_SKIP: ENDP's exit when DIRECTIVE_START declines the line: on to
; SKIP_REST_OF_LINE.
CHECK_ENDP_MATCH_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_GROUP: the GROUP directive.
DIR_GROUP:	call	DIRECTIVE_START
	jne	GROUP_STATEMENT_SKIP
	call	NEXT_TOKEN
	jne	@@1
	call	NOT_A_NAME
	je	@@1
	add	si, 2
	jmp	short GROUP_STATEMENT
@@1:	mov	cx, E_DECLARATION_NEEDS_NAME
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
NAMED_GROUP	label	near
	call	DIRECTIVE_START
	jne	GROUP_STATEMENT_SKIP
	call	NAME_SYMBOL
; GROUP_STATEMENT, GROUP_MEMBER: name GROUP seg, ...: the group, and each segment added to it.
GROUP_STATEMENT	label	near
@@2:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	@@4
@@3:	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	CHECK_GROUP_NAME
	jne	GROUP_STATEMENT_SKIP
	call	XREF_DEF_IF_LISTING
	call	DEFINE_GROUP_SYMBOL
	mov	bx, offset GROUP_MEMBER
	call	PARSE_LIST
	jmp	END_OF_STATEMENT
@@4:	test	word ptr ds:[WARNING_FLAGS], WARNF_TPI
	je	@@3
	mov	cx, E_IGNORED_IN_TPASCAL+ERRF_WARNING
	push	dx
	call	ERROR_REPORT
	pop	dx
	jmp	@@3
; GROUP_STATEMENT_SKIP: skip the rest of the line: a jump island placed after GROUP_STATEMENT.
GROUP_STATEMENT_SKIP	label	near
@@5:	jmp	SKIP_REST_OF_LINE
GROUP_MEMBER	label	near
	call	NEXT_TOKEN
	jne	@@6
	call	NOT_A_NAME
	je	RETURN_NOT_ZERO
	add	si, 2
	mov	bx, dx
	call	XREF_NOTE_USE
	push	es
	push	bp
	push	dx
	call	far ptr ADDRESS_HANDLE
	push	ax
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	ADD_TO_GROUP
	pop	dx
	pop	bp
	pop	es
	je	NOTE_UNDEFINED_NAME
	xor	al, al
@@6:	ret

; RETURN_NOT_ZERO: return with the zero flag clear.
RETURN_NOT_ZERO:	xor	al, al
	dec	al
	ret

; NOTE_UNDEFINED, NOTE_UNDEFINED_NAME: an undefined symbol: in the first pass a forward reference
; (marked, [LINE_STATUS_FLAGS] bit 0), in the last "Undefined symbol".
NOTE_UNDEFINED_NAME:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	@@1
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	xor	al, al
	ret
@@1:	mov	di, dx
	mov	cx, E_UNDEFINED_SYMBOL+ERRF_SYMBOL
	call	ERROR_REPORT
	xor	al, al
; NOTE_UNDEFINED_NAME_RET: a return; NAMED_COLON comes here when EMIT_PROLOG_IF_PENDING fails (zero
; flag clear).
NOTE_UNDEFINED_NAME_RET:	ret
; NOTE_UNDEFINED_NAME_ERROR: "Directive not allowed inside structure definition" for a "name:" label
; in a structure.
NOTE_UNDEFINED_NAME_ERROR:	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT

; NAMED_COLON_SKIP: NAMED_COLON inside a false conditional: no label defined; the second colon of
; a "name::" skipped (MASM51 and QUIRKS together, MODEF_NOQUIRKS+MODEF_NOMASM51 clear), then the
; rest of the line through the dispatcher ([STATEMENT_DISPATCHER]).
NAMED_COLON_SKIP:	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS+MODEF_NOMASM51
	jne	@@1
	call	NEXT_TOKEN_RAW
	jne	@@1
	cmp	ax, word ptr ds:[KW_COLON]
	jne	@@1
	add	si, 2
@@1:	jmp	word ptr ds:[STATEMENT_DISPATCHER]

; NAMED_COLON, NAMED_EQU: the "name:" and "name EQU ..." statements (NAMED_STATEMENT_TABLE).
NAMED_COLON:	call	DIRECTIVE_START
	jne	NAMED_COLON_SKIP
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	NOTE_UNDEFINED_NAME_ERROR
	call	EMIT_PROLOG_IF_PENDING
	jne	NOTE_UNDEFINED_NAME_RET
	call	NAME_SYMBOL
	cmp	ax, word ptr ds:[SYM_AT_AT]
	je	@@5
@@2:	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS+MODEF_NOMASM51
	jne	@@7
	call	TOKEN_POSITION
	push	cx
	call	NEXT_TOKEN_RAW
	pop	cx
	jne	@@4
	cmp	ax, word ptr ds:[KW_COLON]
	jne	@@3
	add	si, 2
	jmp	short @@8
@@3:	mov	ax, cx
	call	RESTART_LINE
@@4:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_LANGUAGE_GIVEN
	je	@@7
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_IN_PROC
	je	@@7
	call	CHECK_FIELD_NAME_KIND
	jne	@@9
	push	es
	push	bp
	call	NEW_RECORD_FIELD
	pop	bp
	pop	es
	xor	ax, ax
	mov	bl, KIND_LABEL+TC_NEAR
	call	DEBUG_TYPE
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	NOTE_MLABEL_DEFINED
	jmp	word ptr ds:[STATEMENT_DISPATCHER]
@@5:	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS+MODEF_NOMASM51
	jne	@@6
	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]
	push	si
	call	MAKE_NUMBERED_NAME
	pop	si
	inc	word ptr ds:[ANON_LABEL_COUNTER]
@@6:	jmp	@@2
@@7:	call	far ptr ADDRESS_HANDLE
	call	IS_SCOPED_SYMBOL
	jne	@@8
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_IN_PROC
	jne	@@8
	push	ax
	call	END_LOCAL_SCOPE
	pop	ax
	call	SET_LOCAL_SCOPE_PROC
@@8:	mov	bl, 28h
	xor	ax, ax
	call	CHECK_LABEL_NAME
	jne	@@9
	call	DEFINE_HERE
	mov	bl, KIND_LABEL+TC_NEAR
	xor	ax, ax
	call	DEBUG_TYPE
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	NOTE_LABEL_DEFINED
@@9:	jmp	word ptr ds:[STATEMENT_DISPATCHER]
NAMED_EQU:	call	DIRECTIVE_START
	jne	@@2
	push	dx
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@4
	call	TOKEN_POSITION
	mov	word ptr ds:[EQU_START_POS], cx
	call	NEXT_TOKEN
	jne	@@4
	call	NOT_A_NAME
	je	@@3
	cmp	ax, word ptr ds:[KW_DOLLAR]
	je	@@3
	push	si
	push	dx
	add	si, 2
	call	NEXT_TOKEN
	pop	ax
	pop	si
	je	@@3
	test	word ptr ds:[MODE_FLAGS], MODEF_NOMASM51
	jne	@@1
	call	SYMBOL_REDEFINABLE
	jne	@@4
@@1:	add	si, 2
	pop	dx
	push	ax
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	CHECK_ALIAS_NAME
	jne	@@2
	call	XREF_DEF_IF_LISTING
	jmp	DEFINE_EQU
@@2:	ret
@@3:	call	TRY_EXPRESSION
	jne	@@4
	pop	cx
	jmp	NUMERIC_EQU_VALUE
@@4:	pop	dx
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	CHECK_TEXT_NAME
	jne	@@2
	call	XREF_DEF_IF_LISTING
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@5
	mov	ax, word ptr ds:[EQU_START_POS]
	call	RESTART_LINE
@@5:	call	TEXT_ARGUMENT
	jne	@@6
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@7
	push	bx
	push	cx
	call	NEXT_TOKEN_RAW
	pop	cx
	pop	bx
	jne	@@7
	mov	ax, word ptr ds:[EQU_START_POS]
	call	RESTART_LINE
@@6:	call	REST_OF_LINE
@@7:	call	LIST_EQUATE_TEXT
	jmp	STORE_TEXT_MACRO

; NAMED_EQUALS: see the comment at NAMED_SIZESTR, below.
NAMED_EQUALS:	call	DIRECTIVE_START
	jne	@@9
	push	dx
	call	PARSE_OPERAND_RAW
	pop	ax
	je	@@8
	mov	cx, E_NEED_EXPRESSION
	call	ERROR_REPORT
	push	ax
	call	NEW_OPERAND
	pop	ax
@@8:	mov	cx, ax
	call	EQUALS_VALUE
	jmp	END_OF_STATEMENT
@@9:	jmp	SKIP_REST_OF_LINE

; NAMED_SIZESTR, NAMED_CATSTR, NAMED_SUBSTR, NAMED_INSTR, NAMED_EQUALS: the statements whose
; name comes first (name SIZESTR ..., name = ...), picked from NAMED_STATEMENT_TABLE by the
; keyword's place in NAMED_SLOTS or KW_COLON.
NAMED_SIZESTR:	call	DIRECTIVE_START
	jne	SIZESTR_TEXT
	call	NAME_SYMBOL
	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx
	call	TEXT_ARGUMENT
	jne	ERROR_TEXT_MACRO
	mov	ax, cx
	xor	dx, dx
	mov	cx, word ptr ds:[STATEMENT_NAME_SYMBOL]
	call	NUMBER_EQUALS_VALUE
	jmp	END_OF_STATEMENT
; ERROR_TEXT_MACRO: "Missing text macro" for SIZESTR (and INSTR's text arguments).
ERROR_TEXT_MACRO:	mov	cx, E_MISSING_TEXT_MACRO
	jmp	ERROR_REPORT
; SIZESTR_TEXT: SIZESTR when DIRECTIVE_START declines the line: its text argument passed over
; (TEXT_ARGUMENT), then SKIP_REST_OF_LINE.
SIZESTR_TEXT:	call	TEXT_ARGUMENT
	jmp	SKIP_REST_OF_LINE
NAMED_CATSTR:	call	DIRECTIVE_START
	jne	NAMED_CATSTR_RET
	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	DEFINE_TEXT_MACRO
	mov	word ptr ds:[TEXT_STRING_LENGTH], 0
@@1:	call	TEXT_ARGUMENT
	jne	ERROR_NEED_TEXT_MACRO
	mov	di, bx
	push	ss
	pop	es
	mov	bx, word ptr ds:[TEXT_STRING_LENGTH]
	call	APPEND_STRING
	mov	word ptr ds:[TEXT_STRING_POS], bx
	mov	word ptr ds:[TEXT_STRING_LENGTH], cx
	call	NEXT_TOKEN
	jne	DEFINE_TEXT_MACRO
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	DEFINE_TEXT_MACRO
	add	si, 2
	jmp	@@1
; NAMED_CATSTR_RET: a return: CATSTR (or SUBSTR) not taken by DIRECTIVE_START, or its name not a
; text macro, or a pass that only checks the name.
NAMED_CATSTR_RET:	ret
; ERROR_NEED_TEXT_MACRO: "Missing text macro" for a CATSTR argument: the text emptied, then
; DEFINE_TEXT_MACRO.
ERROR_NEED_TEXT_MACRO:	mov	cx, E_MISSING_TEXT_MACRO
	call	ERROR_REPORT
	mov	word ptr ds:[TEXT_STRING_LENGTH], 0
; DEFINE_TEXT_MACRO: CATSTR's end: make the name ([STATEMENT_NAME_SYMBOL], CHECK_TEXT_NAME) a text
; macro of the text built (TEXT_STRING_POS, TEXT_STRING_LENGTH), cross-referenced
; (XREF_DEF_IF_LISTING), listed (LIST_EQUATE_TEXT) and stored (STORE_TEXT_MACRO); in the end-of-pass
; replay (PASSF_REPLAY) the name is only checked and cross-referenced. (SUBSTR and EQU store
; their text themselves.)
DEFINE_TEXT_MACRO:	mov	ax, word ptr ds:[STATEMENT_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	CHECK_TEXT_NAME
	jne	NAMED_CATSTR_RET
	call	XREF_DEF_IF_LISTING
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	NAMED_CATSTR_RET
	mov	bx, word ptr ds:[TEXT_STRING_POS]
	mov	cx, word ptr ds:[TEXT_STRING_LENGTH]
	call	LIST_EQUATE_TEXT
	jmp	STORE_TEXT_MACRO
NAMED_SUBSTR:	call	DIRECTIVE_START
	jne	NAMED_CATSTR_RET
	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@4
	call	TEXT_ARGUMENT
	jne	@@3
	mov	word ptr ds:[TEXT_STRING_BASE], bx
	mov	word ptr ds:[TEXT_STRING_POS], 0
	mov	word ptr ds:[TEXT_STRING_LENGTH], cx
	call	NEXT_TOKEN
	jne	@@4
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@4
	add	si, 2
	call	PARSE_COUNT
	and	cx, cx
	jne	@@1
	dec	ax
	cmp	ax, word ptr ds:[TEXT_STRING_LENGTH]
	jb	@@2
@@1:	mov	ax, word ptr ds:[TEXT_STRING_LENGTH]
@@2:	mov	word ptr ds:[TEXT_STRING_POS], ax
	sub	word ptr ds:[TEXT_STRING_LENGTH], ax
	call	NEXT_TOKEN
	jne	@@4
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@4
	add	si, 2
	call	PARSE_VALUE
	and	cx, cx
	jne	@@4
	cmp	ax, word ptr ds:[TEXT_STRING_LENGTH]
	jae	@@4
	mov	word ptr ds:[TEXT_STRING_LENGTH], ax
	jmp	short @@4
@@3:	mov	cx, E_MISSING_TEXT_MACRO
	call	ERROR_REPORT
	mov	word ptr ds:[TEXT_STRING_LENGTH], 0
@@4:	mov	ax, word ptr ds:[STATEMENT_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	CHECK_TEXT_NAME
	jne	NAMED_SUBSTR_RET
	call	XREF_DEF_IF_LISTING
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	NAMED_SUBSTR_RET
	mov	bx, word ptr ds:[TEXT_STRING_BASE]
	add	bx, word ptr ds:[TEXT_STRING_POS]
	mov	cx, word ptr ds:[TEXT_STRING_LENGTH]
	call	LIST_EQUATE_TEXT
	jmp	STORE_TEXT_MACRO
; NAMED_SUBSTR_RET: a return: SUBSTR (or INSTR) not taken by DIRECTIVE_START, or its name not a text
; macro, or a pass that only checks the name.
NAMED_SUBSTR_RET:	ret
NAMED_INSTR:	call	DIRECTIVE_START
	jne	NAMED_SUBSTR_RET
	call	NAME_SYMBOL
	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx
	mov	word ptr ds:[TEXT_STRING_POS], 0
	call	TEXT_ARGUMENT
	je	@@2
	call	PARSE_COUNT
	dec	ax
	mov	word ptr ds:[TEXT_STRING_POS], ax
	call	NEXT_TOKEN
	jne	@@1
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@1
	add	si, 2
	call	TEXT_ARGUMENT
	je	@@2
@@1:	jmp	ERROR_TEXT_MACRO
@@2:	mov	ax, ss
	mov	es, ax
	mov	di, bx
	xor	bx, bx
	call	APPEND_STRING
	mov	word ptr ds:[TEXT_STRING_BASE], bx
	cmp	word ptr ds:[TEXT_STRING_POS], cx
	jb	@@3
	mov	word ptr ds:[TEXT_STRING_POS], cx
@@3:	sub	cx, word ptr ds:[TEXT_STRING_POS]
	inc	cx
	mov	word ptr ds:[TEXT_STRING_LENGTH], cx
	add	word ptr ds:[TEXT_STRING_POS], bx
	call	NEXT_TOKEN
	jne	@@1
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@1
	add	si, 2
	call	TEXT_ARGUMENT
	jne	@@1
	push	si
	jcxz	@@5
	sub	word ptr ds:[TEXT_STRING_LENGTH], cx
	jb	@@5
@@4:	push	cx
	mov	si, bx
	mov	cx, word ptr ds:[TEXT_STRING_LENGTH]
	lodsb
	mov	di, word ptr ds:[TEXT_STRING_POS]
	repne scasb
	mov	word ptr ds:[TEXT_STRING_LENGTH], cx
	mov	word ptr ds:[TEXT_STRING_POS], di
	pop	cx
	jne	@@5
	push	cx
	dec	cx
	repe cmpsb
	pop	cx
	jne	@@4
	mov	ax, word ptr ds:[TEXT_STRING_POS]
	sub	ax, word ptr ds:[TEXT_STRING_BASE]
	jmp	short @@6
@@5:	xor	ax, ax
@@6:	pop	si
	xor	dx, dx
	mov	cx, word ptr ds:[STATEMENT_NAME_SYMBOL]
	call	NUMBER_EQUALS_VALUE
	jmp	END_OF_STATEMENT

; DIR_LABEL: the LABEL directive.
DIR_LABEL:	call	DIRECTIVE_START
	jne	DIR_LABEL_SKIP
	call	NEXT_TOKEN
	jne	@@1
	call	NOT_A_NAME
	je	@@1
	add	si, 2
	jmp	short LABEL_STATEMENT
@@1:	mov	cx, E_DECLARATION_NEEDS_NAME
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
; DIR_LABEL_SKIP: LABEL's exit when DIRECTIVE_START declines the line: on to SKIP_REST_OF_LINE.
DIR_LABEL_SKIP:	jmp	SKIP_REST_OF_LINE

; NAMED_LABEL: see the comment at NAMED_ENDP, above.
NAMED_LABEL:	call	DIRECTIVE_START
	jne	DIR_LABEL_SKIP
	call	NAME_SYMBOL

; LABEL_STATEMENT: name LABEL type: the name (DX) defined as a label of that type at the location
; counter (CHECK_LABEL_NAME, DEFINE_HERE, DEBUG_TYPE, NOTE_LABEL_DEFINED). "Missing or illegal
; type specifier" without a type, "Expecting pointer type" for a type that is not a distance or
; pointer (TYPE_OPERAND's BL bit 20h clear), error E_NOT_ALLOWED_IN_STRUCTURE inside a structure
; definition.
LABEL_STATEMENT:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	@@4
	push	dx
	call	TYPE_OR_NAME
	pop	ax
	je	@@1
	mov	cx, E_BAD_TYPE
	call	ERROR_REPORT
	push	ax
	call	NEW_MEMORY_OPERAND
	pop	ax
@@1:	push	ax
	call	TYPE_OPERAND
	pop	dx
	push	ax
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	and	ax, ax
	jne	@@2
	test	bl, 20h
	je	@@3
	mov	ax, di
	call	CHECK_LABEL_NAME
	jne	@@2
	push	ax
	push	bx
	call	DEFINE_HERE
	pop	bx
	pop	ax
	call	DEBUG_TYPE
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	NOTE_LABEL_DEFINED
@@2:	jmp	END_OF_STATEMENT
@@3:	mov	cx, E_NEED_POINTER_TYPE
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
@@4:	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT

; DIR_SEGMENT: the SEGMENT directive.
DIR_SEGMENT:	call	DIRECTIVE_START
	jne	DIR_SEGMENT_SKIP
	call	NEXT_TOKEN
	jne	@@1
	call	NOT_A_NAME
	je	@@1
	add	si, 2
	jmp	short SEGMENT_STATEMENT
@@1:	mov	cx, E_DECLARATION_NEEDS_NAME
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
; DIR_SEGMENT_SKIP: SEGMENT's exit when DIRECTIVE_START declines the line: on to SKIP_REST_OF_LINE.
DIR_SEGMENT_SKIP:	jmp	SKIP_REST_OF_LINE

; SEGMENT_IN_TPASCAL: SEGMENT under the TPASCAL model (RSF_TPASCAL): the warning
; "Directive ignored in Turbo Pascal model" (807Fh, when WARNF_TPI enables it), then its
; attributes as usual (SEGMENT_ATTRIBUTES).
SEGMENT_IN_TPASCAL:	test	word ptr ds:[WARNING_FLAGS], WARNF_TPI
	je	SEGMENT_ATTRIBUTES
	mov	cx, E_IGNORED_IN_TPASCAL+ERRF_WARNING
	push	dx
	call	ERROR_REPORT
	pop	dx
	jmp	short SEGMENT_ATTRIBUTES

; NAMED_SEGMENT: see the comment at NAMED_ENDP, above.
NAMED_SEGMENT:	call	DIRECTIVE_START
	jne	DIR_SEGMENT_SKIP
	call	NAME_SYMBOL

; SEGMENT_STATEMENT, ENDS_STATEMENT: name SEGMENT attributes, and name ENDS.
SEGMENT_STATEMENT:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_TPASCAL
	jne	SEGMENT_IN_TPASCAL
; SEGMENT_ATTRIBUTES: the segment's name DX: "Directive not allowed inside structure definition" in
; a structure; else the attributes start from the segment's own (an existing segment) or the
; defaults.
SEGMENT_ATTRIBUTES:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	@@1
	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT
@@1:	mov	word ptr ds:[STATEMENT_NAME_SYMBOL], dx
	mov	ax, dx
	call	IS_SEGMENT
	jne	@@2
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_FIELDS
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0FFh
	mov	word ptr ds:[SEGMENT_CLASS_NAME], di
	mov	byte ptr ds:[SEGMENT_ATTR_FLAGS], cl
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], ax
	jmp	short @@3
@@2:	xor	ax, ax
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], al
	mov	word ptr ds:[SEGMENT_CLASS_NAME], ax
	mov	byte ptr ds:[SEGMENT_ATTR_FLAGS], 60h
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], 0
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@3
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@3
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 1
@@3:	call	NEXT_TOKEN_RAW
	jne	@@10
	call	LINE_END_OR_DIGIT_NAME
	jne	@@8
	add	si, 2
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	xor	ah, ah
	call	NUMBER_VALUE
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@6
	add	bx, cx
	jcxz	@@7
@@4:	cmp	byte ptr [bx-1], 20h
	ja	@@5
	dec	bx
	loop	@@4
@@5:	sub	bx, cx
@@6:	jcxz	@@7
	call	FIND_SYMBOL_OR_NUMBER
	call	NAME_SYMBOL
	mov	word ptr ds:[SEGMENT_CLASS_NAME], dx
	jmp	@@3
@@7:	mov	word ptr ds:[SEGMENT_CLASS_NAME], cx
	jmp	@@3
@@8:	push	ss
	pop	es
	mov	di, SEGMENT_ATTR_SLOTS
	mov	cx, 13h
	repne scasw
	jne	@@9
	inc	cx
	mov	bx, 13h
	sub	bx, cx
	add	si, 2
	shl	bx, 1
	call	word ptr [bx+SEGMENT_ATTR_HANDLERS]
	jmp	@@3
@@9:	mov	cx, E_BAD_SEGMENT_KEYWORD+ERRF_SYMBOL
	mov	di, ax
	call	ERROR_REPORT
	add	si, 2
	jmp	@@3
@@10:	call	DEFINE_AND_OPEN_SEGMENT
	jmp	UPDATE_SEGMENT_EQUATES

; SEGATTR_BYTE: the SEGMENT attribute BYTE.
SEGATTR_BYTE:	mov	al, SEGA_BYTE
	jmp	short SET_SEGMENT_ALIGN_BITS

; SEGATTR_WORD: the SEGMENT attribute WORD.
SEGATTR_WORD:	mov	al, SEGA_WORD
	jmp	short SET_SEGMENT_ALIGN_BITS

; SEGATTR_DWORD: the SEGMENT attribute DWORD.
SEGATTR_DWORD:	mov	al, SEGA_DWORD
	jmp	short SET_SEGMENT_ALIGN_BITS

; SEGATTR_PARA: the SEGMENT attribute PARA.
SEGATTR_PARA:	mov	al, SEGA_PARA
	jmp	short SET_SEGMENT_ALIGN_BITS

; SEGATTR_PAGE: the SEGMENT attribute PAGE.
SEGATTR_PAGE:	mov	al, SEGA_PAGE
	jmp	short SET_SEGMENT_ALIGN_BITS

; SEGATTR_MEMPAGE: the SEGMENT attribute MEMPAGE.
SEGATTR_MEMPAGE:	mov	al, 0C0h

; SET_SEGMENT_ALIGN_BITS: a segment attribute that sets the alignment, bits 5-7 of
; SEGMENT_ATTR_FLAGS (AL: BYTE 20h, WORD 40h, PARA 60h, PAGE 80h, DWORD 0A0h, MEMPAGE 0C0h),
; clearing SEGMENT_FRAME_ACCESS if no alignment was set yet.
SET_SEGMENT_ALIGN_BITS:	test	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E0h
	jne	@@1
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], 0
@@1:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 1Fh
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], al
	ret

; SEGATTR_PRIVATE: the SEGMENT attribute PRIVATE.
SEGATTR_PRIVATE:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h
	ret

; SEGATTR_MEMORY: the SEGMENT attribute MEMORY.
SEGATTR_MEMORY:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 4
	ret

; SEGATTR_PUBLIC: the SEGMENT attribute PUBLIC.
SEGATTR_PUBLIC:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 8
	ret

; SEGATTR_STACK: the SEGMENT attribute STACK.
SEGATTR_STACK:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 14h
	ret

; SEGATTR_COMMON: the SEGMENT attribute COMMON.
SEGATTR_COMMON:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E3h
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 18h
	ret

; SEGATTR_AT: the SEGMENT attribute AT.
SEGATTR_AT:	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 3
	call	PARSE_VALUE
	and	cx, cx
	jne	@@2
	test	byte ptr ds:[SEGMENT_ATTR_FLAGS], 2
	jne	@@1
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], ax
@@1:	xor	al, al
	ret
@@2:	mov	cx, E_ILLEGAL_SEGMENT_ADDRESS
	call	ERROR_REPORT
	jmp	@@1

; SEGATTR_USE16: the SEGMENT attribute USE16.
SEGATTR_USE16:	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0FFh
	and	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0FEh
	ret

; SEGATTR_USE32: the SEGMENT attribute USE32.
SEGATTR_USE32:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@2
	mov	byte ptr ds:[SEGMENT_USE_GIVEN], 0FFh
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 1
	test	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E0h
	jne	@@1
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 60h
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], 0
@@1:	or	word ptr ds:[SEGMENT_FRAME_ACCESS], 4
	ret
@@2:	mov	cx, E_USE32_NEEDS_386
	jmp	ERROR_REPORT

; SEGATTR_VIRTUAL: the SEGMENT attribute VIRTUAL.
SEGATTR_VIRTUAL:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], ax
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 2
	ret

; SEGATTR_READONLY: the SEGMENT attribute READONLY.
SEGATTR_READONLY:	mov	al, 0
	jmp	short SET_SEGMENT_ACCESS_BITS

; SEGATTR_EXECONLY: the SEGMENT attribute EXECONLY.
SEGATTR_EXECONLY:	mov	al, 1
	jmp	short SET_SEGMENT_ACCESS_BITS

; SEGATTR_EXECREAD: the SEGMENT attribute EXECREAD.
SEGATTR_EXECREAD:	mov	al, 2
	jmp	short SET_SEGMENT_ACCESS_BITS

; SEGATTR_READWRITE: the SEGMENT attribute READWRITE.
SEGATTR_READWRITE:	mov	al, 3

; SET_SEGMENT_ACCESS_BITS: a segment attribute that sets the access type (AL: READONLY 0, EXECONLY
; 1, EXECREAD 2, READWRITE 3) in the low bits of SEGMENT_FRAME_ACCESS, with bit 2; PARA alignment
; first if none was given.
SET_SEGMENT_ACCESS_BITS:	test	byte ptr ds:[SEGMENT_ATTR_FLAGS], 0E0h
	jne	@@1
	or	byte ptr ds:[SEGMENT_ATTR_FLAGS], 60h
	mov	word ptr ds:[SEGMENT_FRAME_ACCESS], 0
@@1:	xor	ah, ah
	and	word ptr ds:[SEGMENT_FRAME_ACCESS], -4
	or	ax, 4
	or	word ptr ds:[SEGMENT_FRAME_ACCESS], ax
	ret

; DEFINE_AND_OPEN_SEGMENT: the end of SEGMENT (and of the simplified segment directives):
; "Assuming segment is 32-bit" (E_SEGMENT_ASSUMED_32_BIT) for a new segment under .386 in MASM mode
; without USE16 or USE32 (SEGMENT_USE_GIVEN 0), when that warning is on (WARNF_ASS); then, if
; CHECK_SEGMENT_NAME accepts [STATEMENT_NAME_SYMBOL], the segment defined with the collected class
; (SEGMENT_CLASS_NAME), attributes (SEGMENT_ATTR_FLAGS, SEGMENT_USE_GIVEN) and frame/access
; (SEGMENT_FRAME_ACCESS) (DEFINE_SEGMENT) and made current (SWITCH_SEGMENT).
DEFINE_AND_OPEN_SEGMENT:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	cmp	byte ptr ds:[SEGMENT_USE_GIVEN], 0
	jne	@@1
	test	word ptr ds:[WARNING_FLAGS], WARNF_ASS
	je	@@1
	mov	cx, E_SEGMENT_ASSUMED_32_BIT+ERRF_WARNING
	call	ERROR_REPORT
@@1:	mov	ax, word ptr ds:[STATEMENT_NAME_SYMBOL]
	call	far ptr HANDLE_ADDRESS
	call	CHECK_SEGMENT_NAME
	jne	@@2
	mov	ax, word ptr ds:[SEGMENT_CLASS_NAME]
	call	XREF_DEF_IF_LISTING
	mov	bl, byte ptr ds:[SEGMENT_ATTR_FLAGS]
	mov	bh, byte ptr ds:[SEGMENT_USE_GIVEN]
	mov	di, word ptr ds:[SEGMENT_FRAME_ACCESS]
	call	DEFINE_SEGMENT
	mov	ax, word ptr ds:[STATEMENT_NAME_SYMBOL]
	jmp	SWITCH_SEGMENT
@@2:	ret

; DIR_ENDS: the ENDS directive.
DIR_ENDS:	call	DIRECTIVE_START
	jne	CHECK_ENDS_STRUCTURE_SKIP
	call	NEXT_TOKEN
	jne	@@1
	add	si, 2
	jmp	short CHECK_ENDS_MATCH
@@1:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	ENDS_CLOSE_SEGMENT
	jmp	short ENDS_CLOSE_STRUCTURE

; ENDS_STATEMENT: see the comment at SEGMENT_STATEMENT, above.
ENDS_STATEMENT:	call	DIRECTIVE_START
	jne	CHECK_ENDS_STRUCTURE_SKIP
	call	NAME_SYMBOL

; CHECK_ENDS_MATCH, CHECK_ENDS_STRUCTURE: ENDS's name must be the open segment's (or
; structure's): else "Unmatched ENDS".
CHECK_ENDS_MATCH:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	CHECK_ENDS_STRUCTURE
	cmp	dx, word ptr ds:[CURRENT_SEGMENT]
	je	ENDS_CLOSE_SEGMENT
	mov	cx, E_UNMATCHED_ENDS+ERRF_WARNING+ERRF_SYMBOL
	mov	di, dx
	call	ERROR_REPORT

; ENDS_CLOSE_SEGMENT, ENDS_CLOSE_STRUCTURE: ENDS's end: the segment closed, or the structure's
; definition finished.
ENDS_CLOSE_SEGMENT:	call	CLOSE_SEGMENT
	call	UPDATE_SEGMENT_EQUATES
	jmp	END_OF_STATEMENT
CHECK_ENDS_STRUCTURE:	cmp	dx, word ptr ds:[CURRENT_STRUCTURE]
	je	ENDS_CLOSE_STRUCTURE
	mov	cx, E_UNMATCHED_ENDS+ERRF_WARNING+ERRF_SYMBOL
	mov	di, dx
	call	ERROR_REPORT
; ENDS_CLOSE_STRUCTURE: ENDS for the open structure: its definition finished (FINISH_STRUCTURE),
; then END_OF_STATEMENT.
ENDS_CLOSE_STRUCTURE:	call	FINISH_STRUCTURE
	jmp	END_OF_STATEMENT
; CHECK_ENDS_STRUCTURE_SKIP: name ENDS when DIRECTIVE_START declines the line: on to
; SKIP_REST_OF_LINE.
CHECK_ENDS_STRUCTURE_SKIP:	jmp	SKIP_REST_OF_LINE

; DIR_RECORD: the RECORD directive.
DIR_RECORD:	call	DIRECTIVE_START
	jne	@@1
	call	NEXT_TOKEN
	jne	@@4
	call	NOT_A_NAME
	je	@@4
	mov	dx, ax
	add	si, 2
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@2
	mov	cx, E_NAME_MUST_COME_FIRST
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
@@1:	jmp	SKIP_REST_OF_LINE
NAMED_RECORD	label	near
	call	DIRECTIVE_START
	jne	@@1
@@2:	call	NAME_SYMBOL
	push	dx
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	CHECK_RECORD_NAME
	jne	@@3
	call	XREF_DEF_IF_LISTING
	call	DEFINE_WHOLE_RECORD
	mov	word ptr ds:[MACRO_BLOCK], bp
	mov	word ptr ds:[MACRO_BLOCK+2], es
	mov	word ptr ds:[RECORD_WIDTH], 0
	push	es
	push	bp
	mov	bx, offset RECORD_FIELD
	call	PARSE_LIST
	pop	bp
	pop	es
	mov	ax, word ptr ds:[RECORD_WIDTH]
	pop	dx
	call	SET_RECORD_WIDTH
	jmp	END_OF_STATEMENT
@@3:	pop	dx
	ret
@@4:	mov	cx, E_DECLARATION_NEEDS_NAME
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT

; RECORD_FIELD: one field of a RECORD (PARSE_LIST's item routine, BX RECORD_FIELD):
; name:width[=value]; "Need colon" without the colon; "Record field too large" (width 0) when the
; fields' total passes 32 bits or the width's upper word (PARSE_VALUE's CX, nonzero only under .386
; or Ideal) is not zero; the field defined and added to the record ([MACRO_BLOCK]) at bit
; RECORD_WIDTH. Zero flag clear when there is no name.
RECORD_FIELD:	call	NEXT_TOKEN
	jne	@@2
	mov	ax, dx
	call	NOT_A_NAME
	je	@@1
	add	si, 2
	mov	word ptr ds:[RECORD_FIELD_NAME], ax
	mov	ax, word ptr ds:[RECORD_WIDTH]
	mov	word ptr ds:[RECORD_FIELD_BIT_POS], ax
	call	NEXT_TOKEN
	jne	@@3
	cmp	ax, word ptr ds:[KW_COLON]
	jne	@@3
	add	si, 2
	jmp	short @@4
@@1:	xor	al, al
	dec	al
@@2:	ret
@@3:	mov	cx, E_NEED_COLON
	call	ERROR_REPORT
@@4:	call	PARSE_VALUE
	and	cx, cx
	jne	@@5
	mov	cx, word ptr ds:[RECORD_WIDTH]
	add	cx, ax
	jb	@@5
	cmp	cx, 21h
	jae	@@5
	mov	word ptr ds:[RECORD_WIDTH], cx
	mov	word ptr ds:[RECORD_FIELD_WIDTH], ax
	jmp	short @@6
@@5:	mov	word ptr ds:[RECORD_FIELD_WIDTH], 0
	mov	di, word ptr ds:[RECORD_FIELD_NAME]
	mov	cx, E_RECORD_FIELD_TOO_LARGE+ERRF_SYMBOL
	call	ERROR_REPORT
@@6:	xor	ax, ax
	mov	word ptr ds:[RECORD_FIELD_VALUE], ax
	mov	word ptr ds:[RECORD_FIELD_VALUE+2], ax
	call	NEXT_TOKEN
	jne	@@7
	cmp	ax, word ptr ds:[KW_EQUALS]
	jne	@@7
	add	si, 2
	call	PARSE_VALUE
	mov	word ptr ds:[RECORD_FIELD_VALUE], ax
	mov	word ptr ds:[RECORD_FIELD_VALUE+2], cx
@@7:	mov	ax, word ptr ds:[RECORD_FIELD_NAME]
	call	far ptr HANDLE_ADDRESS
	call	CHECK_FIELD_NAME
	jne	@@8
	call	XREF_DEF_IF_LISTING
	mov	dl, byte ptr ds:[RECORD_FIELD_BIT_POS]
	mov	dh, byte ptr ds:[RECORD_FIELD_WIDTH]
	mov	di, word ptr ds:[MACRO_BLOCK]
	mov	ax, word ptr ds:[MACRO_BLOCK+2]
	push	es
	push	bp
	mov	bp, di
	mov	es, ax
	call	far ptr ADDRESS_HANDLE
	pop	bp
	pop	es
	call	DEFINE_FIELD_SYMBOL
	les	bp, dword ptr ds:[MACRO_BLOCK]
	mov	cx, word ptr ds:[RECORD_FIELD_VALUE]
	mov	di, word ptr ds:[RECORD_FIELD_VALUE+2]
	mov	ax, word ptr ds:[RECORD_FIELD_NAME]
	mov	bl, byte ptr ds:[RECORD_FIELD_WIDTH]
	call	ADD_RECORD_FIELD
@@8:	xor	al, al
	ret

; NAMED_STRUC, NAMED_UNION: name STRUC and name UNION (MASM's order; AL 1 for UNION), into
; OPEN_STRUCTURE.
NAMED_STRUC:	xor	al, al
	jmp	short @@9
NAMED_UNION	label	near
	mov	al, 1
@@9:	mov	byte ptr ds:[STRUC_KIND], al
	call	DIRECTIVE_START
	jne	DIR_STRUC_SKIP
	call	NAME_SYMBOL
	jmp	short OPEN_STRUCTURE

; DIR_STRUC, DIR_UNION: the STRUC and UNION directives (AL 1 for UNION).
DIR_STRUC:	xor	al, al
	jmp	short @@1
DIR_UNION	label	near
	mov	al, 1
@@1:	mov	byte ptr ds:[STRUC_KIND], al
	call	DIRECTIVE_START
	jne	DIR_STRUC_SKIP
	call	NEXT_TOKEN
	jne	ERROR_NEEDS_NAME
	call	NOT_A_NAME
	je	ERROR_NEEDS_NAME
	add	si, 2
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	OPEN_STRUCTURE
	mov	cx, E_NAME_MUST_COME_FIRST
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT
; OPEN_STRUCTURE: the structure's name DX: "Directive not allowed inside structure definition" in a
; structure; else the name made the open structure ([CURRENT_STRUCTURE]) at offset 0.
OPEN_STRUCTURE:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	@@1
	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	call	ERROR_REPORT
	jmp	short STRUC_START_DATA
@@1:	push	dx
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	CHECK_STRUC_NAME
	pop	ax
	jne	DIR_STRUC_SKIP
	mov	word ptr ds:[CURRENT_STRUCTURE], ax
	call	XREF_DEF_IF_LISTING
	call	STRUC_TYPE_ITEM
	mov	bl, byte ptr ds:[STRUC_KIND]
	call	PUSH_STRUCTURE
	xor	ax, ax
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	word ptr ds:[LOCATION_COUNTER+2], ax
	mov	word ptr ds:[UNION_START_LOCATION], ax
	mov	word ptr ds:[UNION_START_LOCATION+2], ax
	jmp	END_OF_STATEMENT
; DIR_STRUC_SKIP: STRUC's exit when DIRECTIVE_START declines the line (or the name is no
; structure's): on to SKIP_REST_OF_LINE.
DIR_STRUC_SKIP:	jmp	SKIP_REST_OF_LINE

; ERROR_NEEDS_NAME: "Declaration needs name", outside a structure definition.
ERROR_NEEDS_NAME:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	STRUC_START_DATA
	mov	cx, E_DECLARATION_NEEDS_NAME
	call	ERROR_REPORT
	jmp	END_OF_STATEMENT

; STRUC_START_DATA: STRUC or UNION met inside a structure's definition (unnamed, or named after
; error E_NOT_ALLOWED_IN_STRUCTURE): a data entry of its kind (BL = STRUC_KIND STRUC_KIND: 0 STRUC,
; 1 UNION) in the structure at the location counter (NEW_DATA_HERE), opening the nested block.
STRUC_START_DATA:	mov	bl, byte ptr ds:[STRUC_KIND]
	call	NEW_DATA_HERE
	jmp	END_OF_STATEMENT

; PARSE_VALUE, PARSE_COUNT: an operand that must be a number (or a positive count): "Need
; expression" when missing.
PARSE_VALUE:	call	PARSE_OPERAND
	je	@@1
	mov	cx, E_NEED_EXPRESSION
	call	ERROR_REPORT
	call	NEW_OPERAND
@@1:	jmp	OPERAND_VALUE
PARSE_COUNT:	call	PARSE_OPERAND
	je	@@1
	mov	cx, E_NEED_EXPRESSION
	call	ERROR_REPORT
	call	NEW_OPERAND
@@1:	jmp	OPERAND_COUNT

; WARNING_CLASS: the warning class name after WARN or NOWARN (BRK, PRO, ICG, ...): AX its bit
; (WARNING_CLASS_BITS); AX 0FFFFh (every class) when no name follows; "Illegal warning ID" and AX
; 0 for an unknown name.
WARNING_CLASS:	call	NEXT_TOKEN
	jne	@@1
	add	si, 2
	mov	cx, ss
	mov	es, cx
	mov	di, WARNING_SLOTS
	mov	cx, 10h
	repne scasw
	jne	@@2
	mov	bx, 0Fh
	sub	bx, cx
	shl	bx, 1
	mov	ax, word ptr [bx+WARNING_CLASS_BITS]
	ret
@@1:	mov	ax, 0FFFFh
	ret
@@2:	mov	cx, E_ILLEGAL_WARNING_ID
	call	ERROR_REPORT
	xor	ax, ax
	ret

; UPDATE_SEGMENT_EQUATES: after a segment change: @curseg, and @WordSize ("2", or "4" in a USE32
; segment).
UPDATE_SEGMENT_EQUATES:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@2
	mov	byte ptr ds:[WORDSIZE_TEXT], '2'
	call	SEGMENT_USE32_FLAG
	je	@@1
	mov	byte ptr ds:[WORDSIZE_TEXT], '4'
@@1:	push	ax
	mov	ax, word ptr ds:[SYM_CURSEG]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	SET_TEXT_EQUATE
	mov	bx, WORDSIZE_TEXT
	mov	cx, 1
	call	ADD_DIGIT_NAME
	push	ax
	mov	ax, word ptr ds:[SYM_WORDSIZE]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	jmp	SET_TEXT_EQUATE
@@2:	ret

; PARSE_LIST: call the routine BX for each item of a comma-separated list; a missing item is
; "Missing term in list" in Ideal mode.
PARSE_LIST:	mov	word ptr ds:[LIST_ITEM_ROUTINE], bx
@@1:	call	word ptr ds:[LIST_ITEM_ROUTINE]
	je	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@3
	mov	cx, E_MISSING_TERM_IN_LIST
	jmp	ERROR_REPORT
@@2:	call	NEXT_TOKEN
	jne	@@3
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@3
	add	si, 2
	jmp	@@1
@@3:	ret

; PARSE_PROLOG_TYPE_TOKEN, PARSE_LANGUAGE_TOKEN: PARSE_PROLOG_TYPE and PARSE_LANGUAGE on the next
; token.
PARSE_PROLOG_TYPE_TOKEN:	mov	di, offset NEXT_TOKEN

; PARSE_PROLOG_TYPE, PARSE_LANGUAGE, PARSE_LANG_MODIFIERS: an optional prolog type (NORMAL, WINDOWS,
; ODDNEAR, ODDFAR: PARSED_PROLOG_TYPE PARSED_PROLOG_TYPE, default the model's) and an optional
; language (C,
; BASIC, FORTRAN, PASCAL, NOLANGUAGE, PROLOG: PARSED_LANGUAGE PARSED_LANGUAGE, default the model's),
; each token read by the routine DI (NEXT_TOKEN for the _TOKEN entries, NEXT_TOKEN_RAW's second
; half, NEXT_TOKEN_DOTTED, for PARSE_LANG_MODIFIERS); zero flag when the keyword was there.
; PARSE_LANG_MODIFIERS then takes the name that follows: ITEM_NAME_TOKEN and ITEM_NAME_SYMBOL set,
; the name decorated for the language (DECORATE_PUBLIC_NAME), zero flag; without a name it goes back
; to its first token, which is taken as the name if it can be one, else zero flag clear.
PARSE_PROLOG_TYPE:	mov	al, byte ptr ds:[MODEL_PROLOG_TYPE]
	mov	byte ptr ds:[PARSED_PROLOG_TYPE], al
	call	di
	jne	@@1
	push	ds
	pop	es
	mov	cx, 4
	mov	di, PROLOG_SLOTS
	repne scasw
	jne	@@1
	neg	cx
	db	81h, 0C1h, 4, 0	; add cx, 4 (the word-immediate form, which TASM would shorten)
	dec	cx
	mov	byte ptr ds:[PARSED_PROLOG_TYPE], cl
	add	si, 2
	xor	al, al
@@1:	ret
PARSE_LANGUAGE_TOKEN:	mov	di, offset NEXT_TOKEN
PARSE_LANGUAGE:	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]
	and	al, MODELF_LANGUAGE
	mov	byte ptr ds:[PARSED_LANGUAGE], al
	call	di
	jne	@@1
	push	ds
	pop	es
	mov	cx, 6
	mov	di, LANGUAGE_SLOTS
	repne scasw
	jne	@@1
	neg	cx
	db	81h, 0C1h, 6, 0	; add cx, 6 (the word-immediate form, which TASM would shorten)
	dec	cx
	mov	bx, cx
	mov	al, byte ptr [bx+LANGUAGE_CODES]
	and	byte ptr ds:[PARSED_LANGUAGE], not MODELF_LANGUAGE
	or	byte ptr ds:[PARSED_LANGUAGE], al
	add	si, 2
	xor	al, al
@@1:	ret
PARSE_LANG_MODIFIERS:	push	si
	mov	di, offset NEXT_TOKEN_DOTTED
	call	TOKEN_POSITION
	push	cx
	push	di
	call	PARSE_PROLOG_TYPE
	pop	di
	pop	cx
	jne	@@1
	call	TOKEN_POSITION
@@1:	push	cx
	push	di
	call	PARSE_LANGUAGE
	pop	di
	pop	cx
	jne	@@2
	call	TOKEN_POSITION
@@2:	push	cx
	call	di
	pop	cx
	pop	di
	jne	@@4
	call	NOT_A_NAME
	je	@@4
	mov	bl, byte ptr ds:[MODEL_AND_LANGUAGE]
	push	bx
	mov	bl, byte ptr ds:[PARSED_LANGUAGE]
	and	byte ptr ds:[MODEL_AND_LANGUAGE], not MODELF_LANGUAGE
	or	byte ptr ds:[MODEL_AND_LANGUAGE], bl
	call	DECORATE_PUBLIC_NAME
	pop	bx
	mov	byte ptr ds:[MODEL_AND_LANGUAGE], bl
@@3:	add	si, 2
	mov	word ptr ds:[ITEM_NAME_TOKEN], ax
	mov	word ptr ds:[ITEM_NAME_SYMBOL], dx
	xor	al, al
	ret
@@4:	mov	si, di
	call	NEXT_TOKEN_RAW
	call	NOT_A_NAME
	jne	@@3
	xor	al, al
	dec	al
	ret

; ERROR_ITEM_FORWARD_REF: "Illegal forward reference" (the symbol at [ITEM_TYPE_SYMBOL]).
ERROR_ITEM_FORWARD_REF:	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0
	mov	di, word ptr ds:[ITEM_TYPE_SYMBOL]
	mov	cx, E_ILLEGAL_FORWARD_REFERENCE+ERRF_SYMBOL
	call	ERROR_REPORT
	xor	al, al
	ret

; ITEM_SIZE: an ARG or LOCAL item's size: its count times its type's size (a byte argument takes a
; word).
ITEM_SIZE:	call	PARSE_NAME_TYPE
	jne	@@2
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]
	mov	cx, word ptr ds:[ITEM_TYPE_STRUC]
	and	bl, TC_MASK
	cmp	byte ptr ds:[ITEM_COUNT_GIVEN], 0
	jne	@@1
	cmp	bl, TC_BYTE
	jne	@@1
	inc	byte ptr ds:[ITEM_COUNT]
@@1:	call	TYPE_SIZE
	mov	cx, dx
	mov	bx, ax
	mov	ax, word ptr ds:[ITEM_COUNT]
	mov	di, word ptr ds:[ITEM_COUNT+2]
	push	si
	mov	si, ax
	call	MUL_32_RESULT
	pop	si
	xor	al, al
@@2:	ret

; DEFINE_FRAME_ITEM: define an ARG or LOCAL name at its frame offset ([FRAME_OFFSET]) from BP.
DEFINE_FRAME_ITEM:	call	@@1
	mov	cx, word ptr ds:[FRAME_OFFSET]
	mov	dx, word ptr ds:[FRAME_OFFSET+2]
	push	cx
	push	dx
	mov	ax, word ptr ds:[ITEM_NAME_SYMBOL]
	push	ax
	call	far ptr HANDLE_ADDRESS
	mov	ax, cx
	call	NOTE_FRAME_ITEM_DEFINED
	pop	cx
	pop	dx
	pop	ax
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]
	mov	di, word ptr ds:[ITEM_TYPE_STRUC]
	jmp	FRAME_ITEM_OPERAND
@@1:	mov	bl, byte ptr ds:[ITEM_PTR_KIND]
	xor	bh, bh
	shl	bx, 1
	call	word ptr [bx+FRAME_ITEM_HANDLERS]
	mov	ax, word ptr ds:[ITEM_COUNT]
	mov	dx, word ptr ds:[ITEM_COUNT+2]
	cmp	ax, 1
	jne	@@2
	and	dx, dx
	jne	@@2
	ret
@@2:	push	ax
	push	bx
	push	dx
	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]
	mov	cx, word ptr ds:[ITEM_TYPE_STRUC]
	and	bl, TC_MASK
	call	TYPE_SIZE
	pop	cx
	pop	bx
	pop	bp
	jmp	NOTE_ARRAY_TYPE

; NAMED_DEBUG_TYPE, NAMED_DEBUG_NEAR_PTR, NAMED_DEBUG_FAR_PTR, NAMED_DEBUG_NEAR32_PTR,
; NAMED_DEBUG_FAR32_PTR: the debug type index (BX) of an ARG or LOCAL item's type, picked by
; ITEM_PTR_KIND from FRAME_ITEM_HANDLERS by DEFINE_FRAME_ITEM: the type itself
; (DEBUG_TYPE: ITEM_TYPE_CODE, ITEM_TYPE_STRUC), or a near, far, near 32-bit or far 48-bit pointer
; to ITEM_PTR_TARGET_TYPE (ITEM_PTR_TARGET_STRUC).
NAMED_DEBUG_TYPE:	mov	bl, byte ptr ds:[ITEM_TYPE_CODE]
	mov	ax, word ptr ds:[ITEM_TYPE_STRUC]
	jmp	DEBUG_TYPE
NAMED_DEBUG_NEAR_PTR:	mov	bl, byte ptr ds:[ITEM_PTR_TARGET_TYPE]
	mov	ax, word ptr ds:[ITEM_PTR_TARGET_STRUC]
	jmp	DEBUG_NEAR_PTR_TYPE
NAMED_DEBUG_FAR_PTR:	mov	bl, byte ptr ds:[ITEM_PTR_TARGET_TYPE]
	mov	ax, word ptr ds:[ITEM_PTR_TARGET_STRUC]
	jmp	DEBUG_FAR_PTR_TYPE
NAMED_DEBUG_NEAR32_PTR:	mov	bl, byte ptr ds:[ITEM_PTR_TARGET_TYPE]
	mov	ax, word ptr ds:[ITEM_PTR_TARGET_STRUC]
	jmp	DEBUG_NEAR32_PTR_TYPE
NAMED_DEBUG_FAR32_PTR:	mov	bl, byte ptr ds:[ITEM_PTR_TARGET_TYPE]
	mov	ax, word ptr ds:[ITEM_PTR_TARGET_STRUC]
	jmp	DEBUG_FAR32_PTR_TYPE

; PARSE_NAME_TYPE, PARSE_COUNT_TYPE: an ARG, LOCAL, EXTRN or COMM item: its name, then [count]
; and :type (count 1 by default; the counts multiplied).
PARSE_NAME_TYPE:	call	NEXT_TOKEN_RAW
	jne	NAME_TYPE_DONE
	call	NOT_A_NAME
	je	@@1
	add	si, 2
	mov	word ptr ds:[ITEM_NAME_TOKEN], ax
	mov	word ptr ds:[ITEM_NAME_SYMBOL], dx
	jmp	short NAME_TYPE_COUNT
@@1:	xor	al, al
	dec	al
	ret

; NAME_TYPE_LANG, NAME_TYPE_COUNT, NAME_TYPE_DONE: PARSE_NAME_TYPE's parts: the language, the
; count and type, the end.
NAME_TYPE_LANG:	call	PARSE_LANG_MODIFIERS
	jne	NAME_TYPE_DONE
NAME_TYPE_COUNT:	call	PARSE_COUNT_TYPE
	jne	NAME_TYPE_DONE
	mov	cx, word ptr ds:[ITEM_BRACKET_COUNT]
	mov	di, word ptr ds:[ITEM_BRACKET_COUNT+2]
	mov	ax, word ptr ds:[ITEM_COUNT]
	mov	dx, word ptr ds:[ITEM_COUNT+2]
	call	MUL_CHECKED
	mov	ax, word ptr [bx]
	mov	word ptr ds:[ITEM_COUNT], ax
	mov	ax, word ptr [bx+2]
	mov	word ptr ds:[ITEM_COUNT+2], ax
	xor	al, al
NAME_TYPE_DONE:	ret

; COMM_ITEM_TYPE: a COMM item's language, NEAR or FAR, size and count.
COMM_ITEM_TYPE:	xor	al, al
	mov	byte ptr ds:[COMM_DISTANCE], al
	call	PARSE_LANG_MODIFIERS
	jne	NAME_TYPE_DONE
	mov	ax, word ptr ds:[ITEM_NAME_TOKEN]
	cmp	ax, word ptr ds:[KW_NEAR]
	je	@@1
	mov	byte ptr ds:[COMM_DISTANCE], 8
	cmp	ax, word ptr ds:[KW_FAR]
	je	@@1
	mov	bl, byte ptr ds:[MODEL_AND_LANGUAGE]
	and	bl, MODELF_FAR_DATA
	mov	byte ptr ds:[COMM_DISTANCE], bl
	jmp	short PARSE_COUNT_TYPE
@@1:	call	PARSE_LANG_MODIFIERS
	je	PARSE_COUNT_TYPE
	mov	cx, E_MISSING_COMM_ID
	call	ERROR_REPORT
	mov	word ptr ds:[ITEM_NAME_SYMBOL], 0
PARSE_COUNT_TYPE:	mov	ax, 1
	mov	word ptr ds:[ITEM_COUNT], ax
	mov	word ptr ds:[ITEM_BRACKET_COUNT], ax
	xor	ax, ax
	mov	word ptr ds:[ITEM_COUNT+2], ax
	mov	word ptr ds:[ITEM_BRACKET_COUNT+2], ax
	mov	byte ptr ds:[ITEM_PTR_KIND], al
	mov	byte ptr ds:[ITEM_COUNT_GIVEN], al
	call	NEXT_TOKEN
	jne	@@5
	cmp	ax, word ptr ds:[KW_LBRACKET]
	jne	@@4
	add	si, 2
	call	PARSE_OPERAND
	je	@@1
	mov	cx, E_NEED_EXPRESSION
	call	ERROR_REPORT
	call	NEW_OPERAND
@@1:	call	OPERAND_VALUE
	mov	byte ptr ds:[ITEM_COUNT_GIVEN], 0FFh
	mov	word ptr ds:[ITEM_BRACKET_COUNT], ax
	mov	word ptr ds:[ITEM_BRACKET_COUNT+2], cx
	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_RBRACKET]
	je	@@3
@@2:	mov	cx, E_NEED_RIGHT_ANGLE_BRACKET
	call	ERROR_REPORT
	jmp	short @@4
@@3:	add	si, 2
	call	NEXT_TOKEN
	jne	@@5
@@4:	cmp	ax, word ptr ds:[KW_COLON]
	jne	@@5
	add	si, 2
	jmp	short @@7
@@5:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@6
	call	@@23
	xor	ax, ax
	jmp	short @@9
@@6:	mov	cx, E_NEED_COLON
	call	ERROR_REPORT
@@7:	call	@@10
	call	NEXT_TOKEN
	jne	@@9
	cmp	ax, word ptr ds:[KW_COLON]
	jne	@@9
	add	si, 2
	call	PARSE_OPERAND
	je	@@8
	mov	cx, E_NEED_EXPRESSION
	call	ERROR_REPORT
	call	NEW_OPERAND
@@8:	call	OPERAND_VALUE
	mov	word ptr ds:[ITEM_COUNT], ax
	mov	word ptr ds:[ITEM_COUNT+2], cx
	mov	byte ptr ds:[ITEM_COUNT_GIVEN], 0FFh
@@9:	xor	al, al
	ret
@@10:	call	NEXT_TOKEN
	jne	@@18
	cmp	ax, word ptr ds:[KW_NEAR]
	je	@@12
	cmp	ax, word ptr ds:[KW_FAR]
	je	@@13
	cmp	ax, word ptr ds:[KW_ABS]
	je	@@16
	cmp	ax, word ptr ds:[KW_PTR]
	je	@@19
@@11:	call	TYPE_OR_NAME
	jne	@@18
	call	TYPE_OPERAND
	mov	byte ptr ds:[ITEM_TYPE_CODE], bl
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax
	mov	word ptr ds:[ITEM_TYPE_STRUC], di
	ret
@@12:	xor	al, al
	jmp	short @@14
@@13:	mov	al, 8
@@14:	push	ax
	add	si, 2
	call	NEXT_TOKEN
	jne	@@15
	cmp	ax, word ptr ds:[KW_PTR]
	jne	@@15
	pop	ax
	jmp	short @@20
@@15:	pop	ax
	sub	si, 2
	jmp	@@11
@@16:	add	si, 2
	xor	ax, ax
	mov	byte ptr ds:[ITEM_TYPE_CODE], al
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax
	mov	word ptr ds:[ITEM_TYPE_STRUC], ax
@@17:	ret
@@18:	mov	cx, E_BAD_TYPE
	call	ERROR_REPORT
	jmp	short @@23
@@19:	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]
	and	al, MODELF_FAR_DATA
@@20:	add	si, 2
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@21
	mov	bx, 122h
	and	al, al
	je	@@22
	mov	bx, 223h
	jmp	short @@22
@@21:	mov	bx, 323h
	and	al, al
	je	@@22
	mov	bx, 429h
@@22:	mov	byte ptr ds:[ITEM_TYPE_CODE], bl
	mov	byte ptr ds:[ITEM_PTR_KIND], bh
	xor	ax, ax
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax
	mov	word ptr ds:[ITEM_TYPE_STRUC], ax
	call	TYPE_OR_NAME
	jne	@@17
	call	TYPE_OPERAND
	mov	byte ptr ds:[ITEM_PTR_TARGET_TYPE], bl
	mov	word ptr ds:[ITEM_PTR_TARGET_STRUC], di
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax
	ret
@@23:	mov	al, 22h
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@24
	mov	al, 23h
@@24:	mov	byte ptr ds:[ITEM_TYPE_CODE], al
	xor	ax, ax
	mov	word ptr ds:[ITEM_TYPE_SYMBOL], ax
	mov	word ptr ds:[ITEM_TYPE_STRUC], ax
	ret

; NOTE_FRAME_NEEDED: inside a procedure (RSF_IN_PROC) with a language
; (PROCF_LANGUAGE_GIVEN), mark its entry code pending ([PROC_LANGUAGE_FLAGS] bit 7, emitted
; later by EMIT_PENDING_PROLOG) only while nothing is recorded yet: argument size, local size and
; USES count all zero, so on the first ARG, LOCAL or USES, or at the end of a PROC line with a
; non-NORMAL prolog.
NOTE_FRAME_NEEDED:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_LANGUAGE_GIVEN
	je	@@1
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_IN_PROC
	je	@@1
	mov	ax, word ptr ds:[PROC_ARG_SIZE]
	or	ax, word ptr ds:[PROC_ARG_SIZE+2]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	jne	@@1
	cmp	byte ptr ds:[USES_COUNT], 0
	jne	@@1
	or	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_PROLOG_PENDING
@@1:	ret

; ASSEMBLE_INIT: before each source file (FAR_ASSEMBLE_INIT, called by the main loop): AX
; the version (TASM_VERSION), BX the hash table size, DI the banner, DH the INIT_MEMORY_FLAGS
; (stored only: TASMX gives no memory to the heap by them, as TASM does). The state is cleared,
; every part of TASM started, the hash table allocated (ALLOC_HASH_TABLE), and the keywords loaded:
; the 530 names of instructions and directives (STATEMENT_KEYWORDS), then the other lists.
ASSEMBLE_INIT:	mov	word ptr ds:[TASM_VERSION], ax
	mov	byte ptr ds:[INIT_MEMORY_FLAGS], dh
	mov	byte ptr ds:[PASS_FLAGS], 0
	mov	word ptr ds:[HASH_TABLE_SIZE], bx
	xor	ax, ax
	mov	byte ptr ds:[LISTING_FILE_OPEN], al
	mov	byte ptr ds:[OBJ_FILE_OPEN], al
	mov	byte ptr ds:[FATAL_ERROR_CODE], al
	mov	byte ptr ds:[PASS_FLAGS], al
	mov	byte ptr ds:[TRIAL_PARSE_ACTIVE], al
	mov	byte ptr ds:[ERRORS_HELD_OFF], al
	mov	word ptr ds:[BANNER_STRING_PTR], di
	mov	byte ptr ds:[USED_386], al
	mov	byte ptr ds:[QDEBUG_MODULE_SET], al
	call	far ptr INCLUDE_PATHS_INIT
	call	far ptr SOURCE_INIT
	call	far ptr SYMBOLS_INIT
	call	PASS_LIST_INIT
	call	TOKENS_RESET
	call	PASS_STATE_INIT
	call	far ptr OBJ_INIT
	call	far ptr XREF_POOL_FORGET
	call	far ptr ERRORS_INIT
	call	HOOK_DIVIDE
	call	OPERANDS_INIT
	mov	ax, word ptr ds:[HASH_TABLE_SIZE]
	call	far ptr ALLOC_HASH_TABLE
	mov	bx, STATEMENT_KEYWORDS
	mov	cx, 212h
	call	LOAD_KEYWORDS
	mov	word ptr ds:[FIRST_KEYWORD_SYMBOL], ax
	add	ax, 22h
	mov	word ptr ds:[IDEAL_FIRST_KEYWORD], ax
	call	REGISTERS_INIT
	mov	di, SYM_LT
	mov	bx, MACRO_KEYWORDS
	mov	cx, 61h
	xor	al, al
	call	FIND_KEYWORDS
	mov	di, NAMED_SLOTS
	mov	bx, NAMED_KEYWORDS
	mov	cx, 53h
	mov	al, 0FFh
	call	FIND_KEYWORDS
	ret

; ASSEMBLE_DONE: after assembling: the divide hook given back, the tables freed.
ASSEMBLE_DONE:	call	UNHOOK_DIVIDE
	call	far ptr FREE_HASH_TABLE
	call	far ptr CLOSE_ALL_SOURCES
	ret
; RETURN_CARRY_FAR: a far return with carry set. DOS_ALLOC_SEGMENT and OBJ_FILE_INIT call it where
; TASM calls RECLAIM_MEMORY (in OBJ_FILE_INIT and ALLOC_EXACT), so their retry after a failed
; allocation is never taken.
RETURN_CARRY_FAR:	stc
	retf

; RECLAIM_MEMORY, FREE_ALL_POOLS: when the heap runs out, give back the pools' unused space (one
; at a time, or all).
RECLAIM_MEMORY:	push	ax
	push	cx
	push	si
	push	di
	push	bp
	call	far ptr RECLAIM_SOURCE_BLOCK
	jae	@@1
	call	far ptr RECLAIM_SOURCE_POOL
	jae	@@1
	call	far ptr RECLAIM_SYMBOL_POOLS
	jae	@@1
	call	RECLAIM_PASS_BLOCK
	jae	@@1
	call	FREE_KEPT_OPERANDS
	jae	@@1
	call	far ptr OBJ_FREE_POOL
	jae	@@1
	call	far ptr XREF_POOL_FREE
@@1:	pop	bp
	pop	di
	pop	si
	pop	cx
	pop	ax
	retf

; ASSEMBLE: the assembly itself: the passes over the source (more when /m asks and the module
; is pass dependent), with the listing, the object file and the totals.
ASSEMBLE:	xor	al, al
	mov	byte ptr ds:[OBJ_FILE_OPEN], al
	mov	byte ptr ds:[LISTING_FILE_OPEN], al
	mov	byte ptr ds:[OBJ_FILE_WRITTEN], al
	mov	word ptr ds:[MODULE_NAME_PTR], cx
	mov	word ptr ds:[SOURCE_FILE_NAME_PTR], bx
	mov	word ptr ds:[OBJ_FILE_NAME_PTR], dx
	mov	word ptr ds:[LIST_FILE_NAME_PTR], si
	mov	word ptr ds:[XREF_FILE_NAME_PTR], di
	push	word ptr ds:[FATAL_EXIT_SP]
	push	cs
	call	@@5
	pop	word ptr ds:[FATAL_EXIT_SP]
	jb	@@1
	ret
@@1:	cmp	byte ptr ds:[OBJ_FILE_OPEN], 0
	je	@@2
	call	far ptr FAR_OBJ_FILE_DONE
@@2:	cmp	byte ptr ds:[LISTING_FILE_OPEN], 0
	je	@@3
	call	far ptr LIST_CLOSE
@@3:	cmp	byte ptr ds:[OBJ_FILE_WRITTEN], 0
	je	@@4
	mov	dx, word ptr ds:[OBJ_FILE_NAME_PTR]
	call	far ptr DOS_DELETE
@@4:	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	stc
	retf
@@5:	mov	word ptr ds:[FATAL_EXIT_SP], sp
	mov	word ptr ds:[MAIN_SOURCE_HANDLE], 0
	mov	ax, word ptr ds:[MODE_FLAGS]
	mov	word ptr ds:[START_PROCESSOR_FLAGS], ax
	mov	ax, word ptr ds:[WARNING_FLAGS]
	mov	word ptr ds:[START_WARNING_FLAGS], ax
	mov	ax, word ptr ds:[LISTING_FLAGS]
	mov	word ptr ds:[START_LIST_FLAGS], ax
	call	FREE_PENDING_LISTS
	call	PASS_STATE_INIT
	mov	ax, word ptr ds:[START_PROCESSOR_FLAGS]
	mov	word ptr ds:[MODE_FLAGS], ax
	call	SELECT_DISPATCHER
	mov	ax, word ptr ds:[START_WARNING_FLAGS]
	mov	word ptr ds:[WARNING_FLAGS], ax
	mov	ax, word ptr ds:[START_LIST_FLAGS]
	mov	word ptr ds:[LISTING_FLAGS], ax
	call	SET_DATE_TIME_EQUATES
	mov	bx, word ptr ds:[SOURCE_FILE_NAME_PTR]
	call	far ptr BEGIN_SOURCE_FILE
	mov	word ptr ds:[MAIN_SOURCE_HANDLE], ax
	xor	ax, ax
	mov	byte ptr ds:[LOCATION_CHANGED], al
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED], al
	dec	word ptr ds:[PASSES_LEFT]
@@6:	call	READ_SOURCE_LINE
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr ds:[LINE_START_LOCATION], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr ds:[LINE_START_LOCATION+2], ax
	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]
	mov	word ptr ds:[LINE_START_ANON_LABEL], ax
	xor	ax, ax
	mov	byte ptr ds:[LINE_STATUS_FLAGS], al
	mov	si, ax
	call	word ptr ds:[STATEMENT_DISPATCHER]
	test	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	jne	@@9
@@7:	cmp	byte ptr ds:[END_SEEN], 0
	je	@@6
	call	CHECK_OPEN_BLOCKS
@@8:	or	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	call	END_PASS_DATA_CHAINS
	call	far ptr FLUSH_ALL_SEGMENTS
	call	far ptr ERRORS_REWIND
	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0
	cmp	byte ptr ds:[ANOTHER_PASS_NEEDED], 0
	jne	@@11
	mov	si, offset ASSEMBLE_STATEMENT_QUIET
	push	word ptr ds:[SOURCE_LINE_NUMBER]
	push	word ptr ds:[LINE_SOURCE]
	call	PASS_REPLAY_LIST
	pop	word ptr ds:[LINE_SOURCE]
	pop	word ptr ds:[SOURCE_LINE_NUMBER]
	call	far ptr FLUSH_ALL_FIXUPS
	cmp	byte ptr ds:[LOCATION_CHANGED], 0
	je	@@10
	call	far ptr OBJ_NEXT_PASS
	call	far ptr DROP_PASS_ERRORS
	call	RESET_DATA_CHAINS
	and	byte ptr ds:[PASS_FLAGS], not PASSF_REPLAY
	or	byte ptr ds:[PASS_FLAGS], PASSF_MOVED
	mov	byte ptr ds:[LOCATION_CHANGED], 0
	dec	word ptr ds:[PASSES_LEFT]
	mov	dx, word ptr ds:[MAIN_SOURCE_HANDLE]
	mov	si, offset PASS_LINE_CALLBACK
	mov	di, offset PASS_STOP_TEST
	call	PASS_RUN
	jmp	@@8
@@9:	call	PASS_NOTE_LINE
	jmp	@@7
@@10:	and	byte ptr ds:[PASS_FLAGS], not (PASSF_MOVED+PASSF_SECOND+PASSF_LISTING)
	call	FOR_EACH_PUBLIC
	call	FOR_EACH_REFERENCED
	and	byte ptr ds:[PASS_FLAGS], not PASSF_REPLAY
	jmp	@@16
@@11:	call	far ptr FLUSH_ALL_FIXUPS
	test	word ptr ds:[WARNING_FLAGS], WARNF_MCP
	je	@@12
	mov	cx, E_MODULE_PASS_DEPENDENT+ERRF_WARNING
	call	ERROR_REPORT
@@12:	call	RESET_DATA_CHAINS
	call	far ptr OBJ_NEXT_PASS
	call	far ptr DROP_PASS_ERRORS
	mov	byte ptr ds:[PASS_FLAGS], PASSF_SECOND	; (*1)
	dec	word ptr ds:[PASSES_LEFT]
	mov	si, word ptr ds:[LIST_FILE_NAME_PTR]
	cmp	byte ptr [si], 0
	je	@@13
	or	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	mov	di, word ptr ds:[SOURCE_FILE_NAME_PTR]
	mov	dx, word ptr ds:[LIST_FILE_NAME_PTR]
	mov	bx, word ptr ds:[BANNER_STRING_PTR]
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0FFh
	call	far ptr LIST_INIT
	mov	si, offset LIST_THEN_ASSEMBLE
	mov	di, offset FINISH_LINE
	jmp	short @@14
@@13:	mov	si, offset ASSEMBLE_STATEMENT
	mov	di, offset PASS_STOP_TEST
@@14:	mov	dx, word ptr ds:[MAIN_SOURCE_HANDLE]
	call	PASS_REPLAY_LINES
	or	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	call	far ptr FLUSH_ALL_SEGMENTS
	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0
	call	far ptr FLUSH_ALL_FIXUPS
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	je	@@15
	call	far ptr LIST_TABLES
	xor	al, al
	mov	byte ptr ds:[PASS_FLAGS], al
	mov	byte ptr ds:[LISTING_FILE_OPEN], al
	mov	si, word ptr ds:[LIST_FILE_NAME_PTR]
	mov	byte ptr [si], al
@@15:	jmp	@@10
@@16:	mov	si, word ptr ds:[OBJ_FILE_NAME_PTR]
	cmp	byte ptr [si], 0
	je	@@17
	mov	dx, si
	mov	si, word ptr ds:[SOURCE_FILE_NAME_PTR]
	mov	bx, word ptr ds:[BANNER_STRING_PTR]
	mov	byte ptr ds:[OBJ_FILE_OPEN], 0FFh
	call	far ptr WRITE_OBJECT_MODULE
	mov	byte ptr ds:[OBJ_FILE_OPEN], 0
	mov	byte ptr ds:[OBJ_FILE_WRITTEN], 0FFh
@@17:	mov	si, word ptr ds:[LIST_FILE_NAME_PTR]
	cmp	byte ptr [si], 0
	je	@@18
	call	far ptr OBJ_FREE_ALL
	mov	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_LISTING
	mov	di, word ptr ds:[SOURCE_FILE_NAME_PTR]
	mov	dx, word ptr ds:[LIST_FILE_NAME_PTR]
	mov	bx, word ptr ds:[BANNER_STRING_PTR]
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0FFh
	call	far ptr LIST_INIT
	call	END_PASS_DATA_CHAINS
	call	far ptr ERRORS_REWIND
	mov	dx, word ptr ds:[MAIN_SOURCE_HANDLE]
	mov	si, offset LIST_THEN_ASSEMBLE
	mov	di, offset FINISH_LINE
	call	PASS_REPLAY_LINES
	call	far ptr LIST_TABLES
	xor	al, al
	mov	byte ptr ds:[PASS_FLAGS], al
	mov	byte ptr ds:[LISTING_FILE_OPEN], al
@@18:	mov	si, word ptr ds:[XREF_FILE_NAME_PTR]
	cmp	byte ptr [si], 0
	je	@@19
	mov	dx, si
	mov	si, word ptr ds:[MODULE_NAME_PTR]
	mov	bx, word ptr ds:[BANNER_STRING_PTR]
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0FFh
	call	far ptr WRITE_XREF_FILE
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0
@@19:	clc
	retf
; PASS_LINE_CALLBACK, PASS_STOP_TEST: the routines ASSEMBLE gives PASS_RUN: a line assembled from
; its start (through [STATEMENT_DISPATCHER]); zero flag when the pass goes on ([END_SEEN] clear).
PASS_LINE_CALLBACK	label	near
	xor	si, si
	jmp	word ptr ds:[STATEMENT_DISPATCHER]
PASS_STOP_TEST	label	near
	cmp	byte ptr ds:[END_SEEN], 0
	ret

; ADD_INCLUDE_PATH_DX: ADD_INCLUDE_PATH for the name at DX.
ADD_INCLUDE_PATH_DX:	mov	bx, dx
	call	far ptr ADD_INCLUDE_PATH
	ret

; ASSEMBLE_LINE: tokenize and assemble the one line at ES:DI (a /d option's text, or one of the ??
; equates' EQU lines); a forward reference left unresolved is "Illegal forward reference".
ASSEMBLE_LINE:	call	SET_SOURCE_LINE
	call	ASSEMBLE_STATEMENT
	test	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	je	@@1
	mov	cx, E_ILLEGAL_FORWARD_REFERENCE
	jmp	ERROR_REPORT
@@1:	ret
	call	far ptr SOURCE_FILE_LINE
	call	far ptr SOURCE_CONTEXT_NAME
	ret

; FREE_ALL_POOLS: give back every pool's unused space (source, symbol, pass, operand, object), each
; pool's reclaim repeated while it succeeds, then AX = the heap's free paragraphs (HEAP_FREE_SPACE).
FREE_ALL_POOLS:	call	far ptr RECLAIM_SOURCE_BLOCK
	jae	FREE_ALL_POOLS
@@1:	call	far ptr RECLAIM_SOURCE_POOL
	jae	@@1
@@2:	call	far ptr RECLAIM_SYMBOL_POOLS
	jae	@@2
@@3:	call	RECLAIM_PASS_BLOCK
	jae	@@3
@@4:	call	FREE_KEPT_OPERANDS
	jae	@@4
@@5:	call	far ptr OBJ_FREE_POOL
	jae	@@5
	call	far ptr HEAP_FREE_SPACE
	ret

; SELECT_DISPATCHER: the statement dispatcher for the mode (STATEMENT_DISPATCHER
; STATEMENT_DISPATCHER: STATEMENT_IDEAL in Ideal mode, else STATEMENT_MASM); for MASM mode also the
; dispatch limits: QUIRKS (MODEF_NOQUIRKS clear) gives MASM_KEYWORD_LIMIT 60h and
; NAMED_HANDLER_BASE 16h (else 64h, 17h), and MASM51 (4000h clear) the named-statement keyword table
; NAMED_SLOTS with 4 more entries (else KW_COLON) in NAMED_KEYWORD_TABLE and NAMED_KEYWORD_COUNT.
SELECT_DISPATCHER:	mov	ax, word ptr ds:[MODE_FLAGS]
	test	ax, MODEF_IDEAL
	jne	@@4
	mov	word ptr ds:[STATEMENT_DISPATCHER], offset STATEMENT_MASM
	test	ax, MODEF_NOQUIRKS
	jne	@@2
	mov	word ptr ds:[MASM_KEYWORD_LIMIT], 60h
	mov	word ptr ds:[NAMED_HANDLER_BASE], 16h
	test	ax, MODEF_NOMASM51
	je	@@1
	mov	word ptr ds:[NAMED_KEYWORD_TABLE], KW_COLON
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 13h
	ret
@@1:	mov	word ptr ds:[NAMED_KEYWORD_TABLE], NAMED_SLOTS
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 17h
	ret
@@2:	mov	word ptr ds:[MASM_KEYWORD_LIMIT], 64h
	mov	word ptr ds:[NAMED_HANDLER_BASE], 17h
	test	ax, 4000h
	je	@@3
	mov	word ptr ds:[NAMED_KEYWORD_TABLE], KW_COLON
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 14h
	ret
@@3:	mov	word ptr ds:[NAMED_KEYWORD_TABLE], NAMED_SLOTS
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 18h
	ret
@@4:	mov	word ptr ds:[STATEMENT_DISPATCHER], offset STATEMENT_IDEAL
	ret

; SET_DATE_TIME_EQUATES: fill in the texts of ??date (DOS's date in the country's order), ??time
; (DOS's time), both with the country's separators, ??filename (the module name, blank-padded to
; 8) and ??version (TASM_VERSION); set @FileName (SET_TEXT_EQUATE, unless the name is empty) and
; @Cpu, then assemble the four EQU lines.
SET_DATE_TIME_EQUATES:	call	far ptr GET_DATE
	mov	byte ptr ds:[DATE_EQU_SEPARATOR1], al
	mov	byte ptr ds:[DATE_EQU_SEPARATOR2], al
	mov	al, ch
	call	@@5
	mov	word ptr ds:[DATE_TEXT], ax
	mov	al, cl
	call	@@5
	mov	word ptr ds:[DATE_EQU_FIELD2], ax
	mov	al, dh
	call	@@5
	mov	word ptr ds:[DATE_EQU_FIELD3], ax
	call	far ptr GET_TIME
	mov	byte ptr ds:[TIME_EQU_SEPARATOR1], al
	mov	byte ptr ds:[TIME_EQU_SEPARATOR2], al
	mov	al, ch
	call	@@5
	mov	word ptr ds:[TIME_EQU_HOURS], ax
	mov	al, cl
	call	@@5
	mov	word ptr ds:[TIME_EQU_MINUTES], ax
	mov	al, dh
	call	@@5
	mov	word ptr ds:[TIME_EQU_SECONDS], ax
	mov	di, FILENAME_EQU_NAME
	mov	si, word ptr ds:[MODULE_NAME_PTR]
	mov	cx, 8
	xor	dx, dx
	push	ss
	pop	es
@@1:	lodsb
	and	al, al
	je	@@2
	stosb
	inc	dx
	loop	@@1
	jmp	short @@3
@@2:	mov	al, ' '
	rep stosb
@@3:	mov	bx, word ptr ds:[MODULE_NAME_PTR]
	mov	cx, dx
	jcxz	@@4
	call	FIND_SYMBOL_OR_NUMBER
	mov	ax, word ptr ds:[SYM_FILENAME]
	call	far ptr HANDLE_ADDRESS
	mov	ax, dx
	call	SET_TEXT_EQUATE
@@4:	call	SET_CPU_EQUATE
	mov	al, byte ptr ds:[TASM_VERSION]
	call	@@5
	mov	word ptr ds:[VERSION_EQU_MINOR], ax
	mov	al, byte ptr ds:[TASM_VERSION+1]
	call	@@5
	mov	word ptr ds:[VERSION_EQU_MAJOR], ax
	push	ds
	pop	es
	mov	di, DATE_EQU_TEXT
	call	ASSEMBLE_LINE
	push	ds
	pop	es
	mov	di, TIME_EQU_TEXT
	call	ASSEMBLE_LINE
	push	ds
	pop	es
	mov	di, FILENAME_EQU_TEXT
	call	ASSEMBLE_LINE
	push	ds
	pop	es
	mov	di, VERSION_EQU_TEXT
	jmp	ASSEMBLE_LINE
@@5:	mov	ah, '0'-1
@@6:	inc	ah
	sub	al, 0Ah
	jae	@@6
	add	al, '0'+10
	xchg	al, ah
	ret

; SET_CPU_EQUATE: @Cpu's value from the processor flags, as text.
SET_CPU_EQUATE:	mov	ax, word ptr ds:[MODE_FLAGS]
	mov	cx, ax
	and	ax, MODEF_PROCESSORS
	or	al, MODEF_JUMPS
	mov	bx, CPU_EQU_VALUE_TEXT
	call	PUT_HEX_WORD_AT_BX
	mov	bx, CPU_EQU_VALUE_TEXT
	mov	cx, 5
	call	ADD_DIGIT_NAME
	push	ax
	mov	ax, word ptr ds:[SYM_CPU]
	call	far ptr HANDLE_ADDRESS
	pop	ax

; SET_TEXT_EQUATE: make the symbol ES:BP a text macro whose text is the one token AX (a symbol, its
; name the text: DGROUP for @data, the module name for @FileName, the digits for @Cpu and @CodeSize,
; ...), unless it is already something else.
SET_TEXT_EQUATE:	push	ax
	call	CHECK_TEXT_NAME
	pop	ax
	jne	@@1
	call	XREF_DEF_IF_LISTING
	jmp	DEFINE_TEXT_SYMBOL
@@1:	ret

; PUT_HEX_WORD_AT_BX: AX in four hex digits at DS:[BX] (another copy).
PUT_HEX_WORD_AT_BX:	push	ax
	mov	al, ah
	call	@@1
	pop	ax
@@1:	mov	ah, al
	mov	cl, 4
	shr	al, cl
	call	@@2
	mov	al, ah
	and	al, 0Fh
@@2:	add	al, '0'
	cmp	al, '9'
	jbe	@@3
	add	al, 7
@@3:	mov	byte ptr [bx], al
	inc	bx
	ret

; NEXT_LINE: finish the last line (in the listing pass) and read the next.
NEXT_LINE:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	jmp	READ_SOURCE_LINE
@@1:	call	FINISH_LINE
	call	READ_SOURCE_LINE
	push	si
	call	@@3
	pop	si
	test	word ptr ds:[LISTING_FLAGS], LISTF_LIST
	jne	@@2
	call	far ptr UNLIST_LINE
@@2:	ret
@@3:	mov	byte ptr ds:[LOCATION_LISTED], 0
	push	si
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	dx, word ptr ds:[LINE_SOURCE]
	call	far ptr SOURCE_FILE_LINE
	push	ax
	call	far ptr SOURCE_CONTEXT_NAME
	pop	ax
	call	far ptr LIST_LOCATION_RETF
	mov	dx, word ptr ds:[LINE_SOURCE]
	call	far ptr SOURCE_CONTEXT_NAME
	pop	bx
	cmp	dl, 1
	jne	@@4
	call	far ptr LIST_TEXT
	call	far ptr FAR_SOURCE_DEPTH
	call	far ptr LIST_DEPTH
	test	word ptr ds:[LISTING_FLAGS], LISTF_MACROS
	jne	@@5
	call	far ptr UNLIST_LINE
	ret
@@4:	call	far ptr LIST_TEXT
	call	far ptr FAR_SOURCE_DEPTH
	and	ax, ax
	je	@@5
	call	far ptr LIST_DEPTH
	test	word ptr ds:[LISTING_FLAGS], LISTF_INCLUDES
	jne	@@5
	call	far ptr UNLIST_LINE
@@5:	ret
LIST_THEN_ASSEMBLE	label	near	; the listing pass's line routine: the line's text listed (NEXT_LINE's @@3), then assembled
	call	@@3

; ASSEMBLE_STATEMENT: assemble the tokenized line through the dispatcher.
ASSEMBLE_STATEMENT:	xor	ax, ax
	mov	byte ptr ds:[LINE_STATUS_FLAGS], al
	mov	si, ax
	jmp	word ptr ds:[STATEMENT_DISPATCHER]
	even
; ASSEMBLE_STATEMENT again, word aligned: the line routine of the passes that do not list
ASSEMBLE_STATEMENT_QUIET	label	near
	xor	ax, ax
	mov	byte ptr ds:[LINE_STATUS_FLAGS], al
	mov	si, ax
	jmp	word ptr ds:[STATEMENT_DISPATCHER]

; FINISH_LINE: after a line in the listing pass: its errors put in the listing (REPORT_ERRORS_HERE),
; its listing line written (LIST_SOURCE_LINE; a line of a context with DL bit 0 whose location was
; not listed is unlisted unless LISTF_ALL_MACRO_LINES); zero flag while END has not been seen. Also
; PASS_REPLAY_LINES's stop routine in the listing pass (DI FINISH_LINE) and called by NEXT_LINE.
FINISH_LINE:	call	far ptr REPORT_ERRORS_HERE
	cmp	byte ptr ds:[LOCATION_LISTED], 0
	je	@@2
@@1:	call	far ptr FAR_LIST_SOURCE_LINE
	cmp	byte ptr ds:[END_SEEN], 0
	ret
@@2:	test	word ptr ds:[LISTING_FLAGS], LISTF_ALL_MACRO_LINES
	jne	@@1
	mov	dx, word ptr ds:[LINE_SOURCE]
	call	far ptr SOURCE_CONTEXT_NAME
	test	dl, 1
	je	@@1
	call	far ptr UNLIST_LINE
	jmp	@@1
STATEMENT_MASM	label	near	; the statement dispatcher of MASM mode (STATEMENT_DISPATCHER, SELECT_DISPATCHER)
	call	RESET_OPERANDS
	call	TOKEN_POSITION
	push	cx
	call	NEXT_TOKEN_RAW_BACKSLASH
	pop	cx
	jne	@@5
@@3:	mov	bx, ax
	add	si, 2
	and	ah, ah
	je	@@4
	mov	word ptr ds:[STATEMENT_NAME_POS], cx
	push	bx
	push	dx
	call	TOKEN_POSITION
	mov	word ptr ds:[STATEMENT_RESTART_POS], cx
	call	NEXT_TOKEN_RAW_BACKSLASH
	mov	cx, ax
	mov	di, dx
	pop	dx
	pop	bx
	jne	@@8
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	@@12
	mov	ax, bx
	sub	ax, word ptr ds:[FIRST_KEYWORD_SYMBOL]
	jb	@@11
	cmp	ax, word ptr ds:[MASM_KEYWORD_LIMIT]
	jae	@@11
	cmp	cx, word ptr ds:[KW_COLON]
	je	@@12
	cmp	cx, word ptr ds:[KW_EQUALS]
	je	@@12
	jmp	short @@10
@@4:	jmp	@@20
@@5:	jmp	DIRECTIVE_START
@@6:	add	si, 2
	jmp	NAMED_STRUC_OR_RECORD_DATA
@@7:	jmp	STRUC_OR_RECORD_DATA
@@8:	mov	ax, dx
	call	IS_MACRO_WITH_BODY
	je	@@15
@@9:	mov	ax, dx
	call	IS_RECORD_OR_STRUC
	je	@@7
	mov	ax, bx
	sub	ax, word ptr ds:[FIRST_KEYWORD_SYMBOL]
	jb	@@16
	cmp	ax, 424h
	jae	@@16
@@10:	mov	di, ax
	mov	ax, bx
	call	far ptr HANDLE_ADDRESS
	call	NOTE_UNDEFINED_REF
	jmp	word ptr [di+STATEMENT_HANDLER_TABLE]
	ret
@@11:	mov	ax, dx
	call	IS_MACRO_WITH_BODY
	je	@@15
@@12:	mov	ax, di
	and	ah, ah
	je	@@13
	call	IS_RECORD_OR_STRUC
	je	@@6
@@13:	mov	ax, cx
	push	ss
	pop	es
	mov	di, word ptr ds:[NAMED_KEYWORD_TABLE]
	mov	cx, word ptr ds:[NAMED_KEYWORD_COUNT]
	repne scasw
	jne	@@9
	add	si, 2
	mov	di, word ptr ds:[NAMED_HANDLER_BASE]
	sub	di, cx
	shl	di, 1
	jmp	word ptr [di+NAMED_STATEMENT_TABLE]
@@14:	ret
@@15:	cmp	cx, word ptr ds:[SYM_MACRO]
	je	@@12
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@14
	mov	bx, dx
	call	DIRECTIVE_START
	jne	@@14
	call	XREF_NOTE_USE
	call	RESTART_STATEMENT
	mov	byte ptr ds:[LOCATION_LISTED], 0FFh
	mov	ax, dx
	jmp	START_MACRO_BODY
@@16:	call	DIRECTIVE_START
	jne	@@19
	mov	ax, dx
	call	IS_TEXT_OR_ALIAS
	jne	@@17
	call	RESTART_STATEMENT
	sub	si, 2
	call	NEXT_TOKEN
	jne	@@19
	call	RESTART_AT_STATEMENT_NAME
	call	TOKEN_POSITION
	push	cx
	call	NEXT_TOKEN
	pop	cx
	jmp	@@3
@@17:	call	NEXT_TOKEN_RAW_BACKSLASH
	jne	@@18
	and	ah, ah
	je	@@18
	mov	ax, dx
	call	IS_TEXT_MACRO
	jne	@@18
	call	RESTART_STATEMENT
	call	NEXT_TOKEN
	sub	si, 2
	call	RESTART_AT_STATEMENT_NAME
	call	TOKEN_POSITION
	push	cx
	call	NEXT_TOKEN_RAW
	pop	cx
	jmp	@@3
@@18:	push	ax
	sub	si, 2
	call	NEXT_TOKEN_RAW_BACKSLASH
	pop	cx
	mov	ax, dx
	call	IS_MACRO_WITH_BODY
	je	@@15
	call	far ptr HANDLE_ADDRESS
	jmp	@@29
@@19:	jmp	SKIP_REST_OF_LINE
@@20:	call	DIRECTIVE_START
	jne	@@21
	mov	cx, E_UNKNOWN_CHARACTER
	jmp	ERROR_REPORT
@@21:	ret
STATEMENT_IDEAL	label	near	; the statement dispatcher of Ideal mode (STATEMENT_DISPATCHER, SELECT_DISPATCHER)
	call	RESET_OPERANDS
	call	NEXT_TOKEN_RAW
	jne	@@23
	and	ah, ah
	je	@@20
	mov	bx, ax
	mov	ax, dx
	call	IS_MACRO_WITH_BODY
	je	@@22
	mov	ax, bx
	sub	ax, word ptr ds:[IDEAL_FIRST_KEYWORD]
	jb	@@25
	cmp	ax, 3B8h
	jae	@@25
	add	si, 2
	mov	di, ax
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	NOTE_UNDEFINED_REF
	jmp	word ptr [di+STATEMENT_HANDLER_TABLE+22h]
@@22:	mov	bx, dx
	call	DIRECTIVE_START
	jne	@@24
	add	si, 2
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@24
	call	XREF_NOTE_USE
	mov	ax, dx
	jmp	START_MACRO_BODY
@@23:	jmp	DIRECTIVE_START
@@24:	ret
@@25:	mov	ax, dx
	call	IS_RECORD_OR_STRUC
	je	@@26
	push	bx
	push	dx
	add	si, 2
	call	NEXT_TOKEN_RAW
	pop	cx
	pop	bx
	jne	@@28
	push	dx
	mov	dx, cx
	push	ss
	pop	es
	mov	di, NAMED_SLOTS
	mov	cx, 0Eh
	repne scasw
	pop	ax
	jne	@@27
	add	si, 2
	mov	di, 0Dh
	sub	di, cx
	shl	di, 1
	jmp	word ptr [di+NAMED_STATEMENT_TABLE]
@@26:	add	si, 2
	jmp	STRUC_OR_RECORD_DATA
@@27:	and	ah, ah
	je	@@28
	call	IS_RECORD_OR_STRUC
	jne	@@28
	add	si, 2
	jmp	NAMED_STRUC_OR_RECORD_DATA
@@28:	call	DIRECTIVE_START
	jne	@@30
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
@@29:	call	NOTE_UNDEFINED_REF
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	@@31
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF+LINEF_KEEP_TEXT
@@30:	jmp	SKIP_REST_OF_LINE
@@31:	mov	cx, E_ILLEGAL_INSTRUCTION
	call	ERROR_REPORT
	jmp	SKIP_REST_OF_LINE
; ERROR_PROCESSOR: "Illegal instruction for currently selected processor(s)": the target of the
; encoders' and instructions' processor checks.
ERROR_PROCESSOR:	mov	cx, E_WRONG_PROCESSOR
	jmp	ERROR_REPORT

; END_OF_STATEMENT: anything left on the line is "Extra characters on line".
END_OF_STATEMENT:	call	NEXT_TOKEN
	jne	@@1
	call	SKIP_REST_OF_LINE
	mov	cx, E_EXTRA_CHARACTERS_ON_LINE
	jmp	ERROR_REPORT
@@1:	ret

; DECORATE_PROC_NAME: DECORATE_PUBLIC_NAME for the procedure's name ([STATEMENT_NAME_POS]).
DECORATE_PROC_NAME:	mov	cx, word ptr ds:[STATEMENT_NAME_POS]
	jmp	DECORATE_PUBLIC_NAME
; RESTART_AT_STATEMENT_NAME: tokenize the line again from the statement's name
; ([STATEMENT_NAME_POS], RESTART_LINE).
RESTART_AT_STATEMENT_NAME:	mov	ax, word ptr ds:[STATEMENT_NAME_POS]
	jmp	RESTART_LINE

; RESTART_STATEMENT: (MASM mode) tokenize the statement again from its saved start
; ([STATEMENT_RESTART_POS]).
RESTART_STATEMENT:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	mov	ax, word ptr ds:[STATEMENT_RESTART_POS]
	jmp	RESTART_LINE
@@1:	ret

; EMIT_PENDING_PROLOG: before the first instruction of a procedure that needs one
; ([PROC_LANGUAGE_FLAGS] bit 7), emit its entry code (EMIT_PROLOG); zero flag when assembly goes on.
EMIT_PENDING_PROLOG:	call	DIRECTIVE_START
	jne	EMIT_PROLOG_RET
; EMIT_PROLOG_IF_PENDING: EMIT_PENDING_PROLOG past its DIRECTIVE_START test: a procedure's entry
; code still due ([PROC_LANGUAGE_FLAGS] bit 7) emitted now, outside a structure; zero flag clear
; when it was.
EMIT_PROLOG_IF_PENDING:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_PROLOG_PENDING
	jne	EMIT_PROLOG_DUE
; EMIT_PROLOG_RET: a return: no entry code due (or DIRECTIVE_START's flags kept).
EMIT_PROLOG_RET:	ret
; EMIT_PROLOG_DUE: the entry code due: inside a structure only the zero flag set; else
; the bit cleared, the line tokenized and EMIT_PROLOG run, zero flag clear.
EMIT_PROLOG_DUE:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	@@1
	and	byte ptr ds:[PROC_LANGUAGE_FLAGS], not PROCF_PROLOG_PENDING
	push	bx
	push	cx
	push	dx
	call	SKIP_REST_OF_LINE
	call	EMIT_PROLOG
	pop	dx
	pop	cx
	pop	bx
	xor	al, al
	dec	al
	ret
@@1:	xor	al, al
	ret
; DIRECTIVE_START_CTL: DIRECTIVE_START for the listing controls (%LIST, %MACS, %CREF, %CONDS, TITLE,
; %TRUNC, %SYMS, %CTLS ...): in the listing pass (PASSF_LISTONLY) the line kept out of the listing
; unless %CTLS ([LISTING_FLAGS] bit 1); then IN_FALSE_CONDITIONAL, zero flag clear inside a false
; conditional.
DIRECTIVE_START_CTL:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	IN_FALSE_CONDITIONAL
	test	word ptr ds:[LISTING_FLAGS], LISTF_CONTROLS
	jne	IN_FALSE_CONDITIONAL
	call	far ptr UNLIST_LINE
	jmp	short IN_FALSE_CONDITIONAL
; DIRECTIVE_START_LIST: DIRECTIVE_START for the page directives (PAGE, %NEWPAGE, SUBTTL ...): zero
; flag clear (skip) outside the listing pass; in it, the line unlisted unless %CTLS, then
; IN_FALSE_CONDITIONAL.
DIRECTIVE_START_LIST:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@1
	test	word ptr ds:[LISTING_FLAGS], LISTF_CONTROLS
	jne	IN_FALSE_CONDITIONAL
	call	far ptr UNLIST_LINE
	jmp	short IN_FALSE_CONDITIONAL
@@1:	xor	al, al
	dec	al
	ret
; DIRECTIVE_START_COND: DIRECTIVE_START for the conditionals (IF, IFE, IF1 ...): in the listing pass
; the line kept out of the listing unless %CONDS ([LISTING_FLAGS] bit 4); then IN_FALSE_CONDITIONAL.
DIRECTIVE_START_COND:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	IN_FALSE_CONDITIONAL
	test	word ptr ds:[LISTING_FLAGS], LISTF_FALSE_CONDS
	jne	DIRECTIVE_START
	call	far ptr UNLIST_LINE

; DIRECTIVE_START (and the _COND, _MACRO, _LIST forms): every directive handler begins here: in
; the listing pass the line is kept out of the listing unless the list control ([LISTING_FLAGS]: bit
; 1, 10h, 2) says to show such lines; then zero flag clear (skip the directive) inside a false
; conditional.
DIRECTIVE_START:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	IN_FALSE_CONDITIONAL
	test	word ptr ds:[LISTING_FLAGS], LISTF_LIST
	jne	IN_FALSE_CONDITIONAL
	call	far ptr UNLIST_LINE

; IN_FALSE_CONDITIONAL: zero flag clear while assembly is off in a false conditional
; ([COND_FALSE_LEVEL]).
IN_FALSE_CONDITIONAL:	cmp	byte ptr ds:[COND_FALSE_LEVEL], 0
	jne	@@1
	ret
@@1:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@2
	test	word ptr ds:[LISTING_FLAGS], LISTF_FALSE_CONDS
	jne	@@3
	call	far ptr UNLIST_LINE
@@2:	xor	al, al
	dec	al
@@3:	ret

; NEED_OPERAND: an instruction with no operand left is "Too few operands to instruction".
NEED_OPERAND:	call	PARSE_OPERAND
	jne	@@1
	ret
@@1:	call	NEW_OPERAND
	mov	cx, E_TOO_FEW_OPERANDS
	jmp	ERROR_REPORT

; PARSE_TWO_OPERANDS: an instruction's two operands "op1, op2": AX the first operand, ES the
; second (both PARSE_OPERAND); "Too few operands to instruction" when the first or the comma is
; missing, "Need address or register" when the second is (an empty operand made in each case). The
; callers encode afterwards.
PARSE_TWO_OPERANDS:	call	PARSE_OPERAND

; PARSE_SECOND_OPERAND: PARSE_TWO_OPERANDS after its first PARSE_OPERAND (flags and ES:BP from it):
; the comma and the second operand, AX:DI the first and ES:BP the second; MOVS and CMPS enter here
; after parsing their first operand themselves, so that they can change the default segment
; (DEFAULT_SEG_DS / DEFAULT_SEG_ES) between the two operands.
PARSE_SECOND_OPERAND:	jne	@@1
	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@2
	add	si, 2
	push	es
	push	bp
	call	PARSE_OPERAND
	pop	di
	pop	ax
	jne	REPORT_OPERAND_ERROR
	ret
@@1:	call	NEW_OPERAND
@@2:	push	es
	push	bp
	call	NEW_OPERAND
	pop	di
	pop	ax
	mov	cx, E_TOO_FEW_OPERANDS
	jmp	ERROR_REPORT
; REPORT_OPERAND_ERROR: "Need address or register" (a warning unless [MODE_FLAGS] bit 2000h), a new
; operand made for the missing one; AX:DI kept.
REPORT_OPERAND_ERROR:	push	ax
	push	di
	call	NEW_OPERAND
	pop	di
	pop	ax
	mov	cx, E_NEED_ADDRESS_OR_REGISTER
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	jne	@@1
	or	cx, 8000h
@@1:	push	di
	call	ERROR_REPORT
	pop	di
	ret

; PARSE_THREE_OPERANDS: SHLD's and SHRD's three operands "op1, op2, op3": DX:BX the first, AX:DI the
; second, ES:BP the third; "Too few operands to instruction" when the first operand or a comma is
; missing, "Need address or register" (REPORT_OPERAND_ERROR) when the second or third is (empty
; operands made); ENC_DOUBLE_SHIFT encodes afterwards (ENC_DOUBLE_SHIFT_EMIT).
PARSE_THREE_OPERANDS:	call	PARSE_OPERAND
	jne	@@1
	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@2
	add	si, 2
	push	es
	push	bp
	call	PARSE_OPERAND
	pop	di
	pop	ax
	jne	@@4
	push	ax
	push	di
	call	NEXT_TOKEN
	pop	bx
	pop	dx
	jne	@@3
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@3
	add	si, 2
	push	es
	push	bp
	push	dx
	push	bx
	call	PARSE_OPERAND
	pop	bx
	pop	dx
	pop	di
	pop	ax
	jne	@@5
	ret
@@1:	call	NEW_OPERAND
@@2:	push	es
	push	bp
	call	NEW_OPERAND
	pop	di
	pop	ax
@@3:	push	ax
	push	di
	push	es
	push	bp
	call	NEW_OPERAND
	pop	di
	pop	ax
	pop	bx
	pop	dx
	mov	cx, E_TOO_FEW_OPERANDS
	push	dx
	push	bx
	push	di
	call	ERROR_REPORT
	pop	di
	pop	bx
	pop	dx
	ret
@@4:	push	ax
	push	di
	call	NEW_OPERAND
	pop	bx
	pop	dx
	mov	ax, es
	mov	di, bp
@@5:	push	dx
	push	bx
	call	REPORT_OPERAND_ERROR
	pop	bx
	pop	dx
	ret
SEG1	ends

	end
