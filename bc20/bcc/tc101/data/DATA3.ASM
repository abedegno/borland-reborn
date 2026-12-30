; Turbo C++ 1.01 TCC.EXE: DGROUP 2C3Eh-5899h, the data from the start-up overlays on.
; Written once from the original by a tool, then kept as source. Far pointers are the
; functions they point at; a word that may be a near pointer to data is still a number.
DGROUP		group	_DATA
		extrn	ASM_ADD_JUMP:far
		extrn	ASM_ADD_LINE_NUMBER:far
		extrn	ASM_ALIGN_SEGMENT:far
		extrn	ASM_DEFINE_LABEL:far
		extrn	ASM_DEFINE_LOCAL_LABEL:far
		extrn	ASM_DEFINE_SYMBOL:far
		extrn	ASM_END_PROC:far
		extrn	ASM_ENTER_SCOPE:far
		extrn	ASM_FINISH_OUTPUT:far
		extrn	ASM_JUMP_CS_BX:far
		extrn	ASM_JUMP_TO_BLOCK:far
		extrn	ASM_LEAVE_SCOPE:far
		extrn	ASM_LOAD_DATA_SEGMENT:far
		extrn	ASM_LOAD_SWITCH_TABLE:far
		extrn	ASM_PUSH_RETURN_ADDRESS:far
		extrn	ASM_PUT_DATA_BYTE:far
		extrn	ASM_PUT_FAR_ADDRESS:far
		extrn	ASM_PUT_INSTRUCTION:far
		extrn	ASM_PUT_NEAR_ADDRESS:far
		extrn	ASM_RESERVE_BYTES:far
		extrn	ASM_SELECT_SEGMENT:far
		extrn	ASM_SWITCH_JUMP:far
		extrn	ASM_THIS_ADJUST_THUNK:far
		extrn	ASM_WRITE_DEPENDENCY:far
		extrn	BCC_NAME_COMPARE:far
		extrn	C_ADDRESS_OF:far
		extrn	C_BASIC_TYPE:far
		extrn	C_BEGIN_OUTPUT:far
		extrn	C_CALL_CONVENTION:far
		extrn	C_COUNT_PARAMETERS:far
		extrn	C_DEBUG_GLOBALS:far
		extrn	C_DEBUG_PARAMETERS:far
		extrn	C_DEBUG_SCOPE_START:far
		extrn	C_DEBUG_SCOPE_SYMBOLS:far
		extrn	C_DECLARE_RUNTIME_SYMBOL:far
		extrn	C_ENCODE_ASM_SYMBOL:far
		extrn	C_END_COMPILE:far
		extrn	C_EVAL_PP_CONDITION:far
		extrn	C_EXPAND_COMPOUND_ASSIGN:far
		extrn	C_EXPAND_POST_INC_DEC:far
		extrn	C_FIND_FUNCTION:far
		extrn	C_FUNCTION_FLAGS:far
		extrn	C_HAS_SIDE_EFFECTS:far
		extrn	C_IS_BASED_POINTER:far
		extrn	C_IS_STRING_LITERAL:far
		extrn	C_LITERAL_SYMBOL:far
		extrn	C_MARK_HAS_FRAME:far
		extrn	C_NEW_BITFIELD_NODE:far
		extrn	C_NEW_CONSTANT_NODE:far
		extrn	C_NEW_NODE:far
		extrn	C_NEW_NODE_WITH_FLAGS:far
		extrn	C_NEW_TEMPORARY:far
		extrn	C_PARSE_ASM_JUMP:far
		extrn	C_PARSE_ASM_MEMBER:far
		extrn	C_POINTER_MODE:far
		extrn	C_PUT_SYMBOL_NAME:far
		extrn	C_RESET_NODES:far
		extrn	C_SET_SYMBOL_OFFSET:far
		extrn	C_SET_SYMBOL_REGISTER:far
		extrn	C_SET_SYMBOL_SEGMENT:far
		extrn	C_SET_SYMBOL_VAR_ENTRY:far
		extrn	C_SIZE_OF_TYPE:far
		extrn	C_SYMBOL_CLASS:far
		extrn	C_SYMBOL_ELEMENT_KIND:far
		extrn	C_SYMBOL_OFFSET:far
		extrn	C_SYMBOL_SEGMENT:far
		extrn	C_SYMBOL_TYPE:far
		extrn	C_SYMBOL_VAR_ENTRY:far
		extrn	C_TRUNCATE_CONSTANT:far
		extrn	C_TYPE_ALIGNMENT:far
		extrn	C_TYPE_KIND:far
		extrn	C_WRITE_ASM_EXTERNALS:far
		extrn	C_WRITE_DEBUG_BYTES:far
		extrn	C_WRITE_OBJ_SYMBOLS:far
		extrn	OBJ_ADD_JUMP:far
		extrn	OBJ_ADD_LINE_NUMBER:far
		extrn	OBJ_ALIGN_SEGMENT:far
		extrn	OBJ_DEFINE_LABEL:far
		extrn	OBJ_DEFINE_LOCAL_LABEL:far
		extrn	OBJ_DEFINE_SYMBOL:far
		extrn	OBJ_END_PROC:far
		extrn	OBJ_ENTER_SCOPE:far
		extrn	OBJ_FINISH_OUTPUT:far
		extrn	OBJ_JUMP_CS_BX:far
		extrn	OBJ_JUMP_TO_BLOCK:far
		extrn	OBJ_LEAVE_SCOPE:far
		extrn	OBJ_LOAD_DATA_SEGMENT:far
		extrn	OBJ_LOAD_SWITCH_TABLE:far
		extrn	OBJ_PUSH_RETURN_ADDRESS:far
		extrn	OBJ_PUT_DATA_BYTE:far
		extrn	OBJ_PUT_FAR_ADDRESS:far
		extrn	OBJ_PUT_INSTRUCTION:far
		extrn	OBJ_PUT_NEAR_ADDRESS:far
		extrn	OBJ_RESERVE_BYTES:far
		extrn	OBJ_SELECT_SEGMENT:far
		extrn	OBJ_SWITCH_JUMP:far
		extrn	OBJ_THIS_ADJUST_THUNK:far
		extrn	OBJ_WRITE_DEPENDENCY:far
		public	ASM_KEYWORD_COMPARE_FUNC,ASM_OPERAND_FORMAT_MAP,ASM_TEXT_DEFAULT_HOOKS
		public	ASM_TYPE_NAME_TABLE,BCC_DEBUG_EMPTY,BCC_ENUM_LIMIT_LO
		public	BCC_ENUM_MAX_LO,BCC_ENUM_MIN_LO,BINARY_PRIORITY_BY_TOKEN
		public	BITFIELD_UNIT_BYTES,CODE_OP_INFO_TABLE,CONVERSION_RULES
		public	CTYPE_BY_CHAR,C_FRONTEND_HOOK_TABLE,DATA_3F66
		public	DATA_3F6C,DATA_3F72,DATA_3F78
		public	DATA_3F84,DATA_54E7,DATA_54EE
		public	DATA_54F5,DATA_54FC,DATA_5503
		public	DATA_550A,DATA_5511,DATA_5518
		public	DATA_551F,DEBUG_STATE,EVAL_STACK_MAX
		public	EVAL_STACK_SPILLED,EVAL_STACK_TOP,EXPR_NARROW_SHAPE
		public	EXPR_OP_HAS_EFFECT,EXPR_RETYPE_SHAPE,FIXUP_CODE_TABLE
		public	FREE_SPILL_TEMP_TOP,INITIAL_TYPE_POOL_IMAGE,INTRINSIC_TABLE
		public	INT_LIMIT,INVERTED_JUMP_KIND,INVERT_COMPARE_TABLE
		public	JUMP_CONDITION_INVERSE_TABLE,JUMP_KIND_REMAP_TABLE,JUMP_MNEMONIC_TEXT
		public	JUMP_OPCODE_BYTE,KIND_INFO_TABLE,KIND_SIZE_TABLE
		public	LEAF_OPCODE_KIND_OFFSET,LEVEL_ASSOCIATIVITY,LONG_MAX_VALUE
		public	LONG_MIN_DIGITS,MASK_B,MASK_C
		public	MIRROR_COMPARE_TABLE,OBJ_OUTPUT_DEFAULT_HOOKS,OPCODE_BASE_BY_OPERATOR
		public	OPCODE_DESCRIPTOR_TABLE,OPCODE_DESC_BYTE8,OPERAND_KIND_MASK
		public	OPERAND_KIND_MESSAGE,OPERATOR_BY_TOKEN,OPERATOR_CLASS_TABLE
		public	OPERATOR_HELPER_NAME_TABLE,OPERATOR_RULES,OPER_OPCODE_KIND_OFFSET
		public	OUTPUT_FILE_HANDLE,POST_TO_ASSIGN_OP,POW10_LARGE
		public	POW10_SMALL,REGISTER_ARGUMENT_MASKS,REGISTER_ARGUMENT_OPS
		public	REGISTER_ENCODING_TABLE,REGISTER_MASK_TABLE,REGISTER_NEED_TABLE
		public	REG_CLASS_IS_WORD,REG_CLASS_MASK_TABLE,REG_MASK_BX_SI_DI
		public	REG_MASK_CX,REG_MASK_ES,REG_MASK_HIGH_BYTES
		public	REG_MASK_LOW_BYTES,REG_MASK_SI_DI,SCRATCH_TEMP_VARIABLE
		public	SEARCH_PATH_NAME,SEARCH_SEPARATOR,SIGNED_COMPARE_JUMPS
		public	STORAGE_CLASS_NAMES,STR_0,STR_01
		public	STR_286,STR_286P,STR_287
		public	STR_ADD_SS_BX,STR_ARRAY_BOUNDS_2,STR_ASM_2
		public	STR_ASM_STATEMENT_CRLF,STR_ASSUME_CS,STR_ASSUME_CS_2
		public	STR_AX_AX,STR_B,STR_BP
		public	STR_BREAK,STR_BRKLVL,STR_BX
		public	STR_BYTE,STR_BYTE_2,STR_B_LABEL_BYTE_B_W_LABEL_WORD
		public	STR_COLON_2,STR_COLON_CR_NL,STR_CONTINUE
		public	STR_CRLF_2,STR_CRLF_3,STR_CR_NL
		public	STR_CS_DGROUP,STR_C_5,STR_C_6
		public	STR_D,STR_DB,STR_DB_0CBH
		public	STR_DB_2,STR_DB_LINE_CRLF,STR_DD
		public	STR_DEBUG_B,STR_DEBUG_C,STR_DEBUG_C_2
		public	STR_DEBUG_C_3,STR_DEBUG_C_4,STR_DEBUG_C_E9
		public	STR_DEBUG_E,STR_DEBUG_F,STR_DEBUG_L
		public	STR_DGROUP_2,STR_DO_WHILE_2,STR_DS
		public	STR_DUP,STR_DUP_0,STR_DW
		public	STR_DWORD,STR_DW_2,STR_D_LABEL_BYTE_D_W_LABEL_WORD
		public	STR_EMIT,STR_ENDP,STR_ENDS
		public	STR_END_CRLF_EOF,STR_EQU,STR_EQU_S
		public	STR_EXTRN,STR_EXTRN_DGROUP_WORD,STR_EXTRN_TURBOFLOAT_WORD
		public	STR_F,STR_FAR_2,STR_FAR_5
		public	STR_FAR_PTR,STR_FCOMPP,STR_FOR_2
		public	STR_FRIEND_4,STR_FTOL,STR_GOTO_2
		public	STR_GROUP,STR_IFNDEF_VERSION_DEBUG_MACRO_E,STR_IF_4
		public	STR_JMP,STR_JMP_FAR_PTR,STR_JMP_NEAR_PTR
		public	STR_JMP_WORD_PTR_CS,STR_JMP_WORD_PTR_CS_BX,STR_LABEL
		public	STR_LABEL_WORD,STR_MAIN,STR_MOV
		public	STR_MOV_BX_OFFSET,STR_MOV_BX_SP,STR_MOV_CX_OFFSET_7_PUSH
		public	STR_N,STR_NEAR_2,STR_NEAR_3
		public	STR_NEAR_6,STR_NEAR_PTR,STR_OBJ_3
		public	STR_OPERATOR_5,STR_OPERATOR_DELETE,STR_OPERATOR_NEW
		public	STR_OVERFLOW,STR_PARA,STR_PCMP
		public	STR_PDEA,STR_PINA,STR_PROC
		public	STR_PUBLIC,STR_PUBLIC_2,STR_PUSH_CS_CALL
		public	STR_PUSH_OFFSET_6,STR_P_ST,STR_QUOTE_CR_NL
		public	STR_QWORD,STR_RBRACKET_COMMA,STR_RETURN
		public	STR_RPAREN,STR_S,STR_SCOPY
		public	STR_SCOPY_2,STR_SEG,STR_SEGMENT
		public	STR_SEGMENT_VIRTUAL,STR_SETARGV,STR_SETARGV_2
		public	STR_SETENVP,STR_SETENVP_2,STR_SHORT
		public	STR_SLXMUL,STR_SPUSH,STR_STATIC_2
		public	STR_STKLEN_2,STR_ST_0,STR_ST_0_ST
		public	STR_SUBSCRIPTING_2,STR_SWITCH_2,STR_S_LABEL_BYTE
		public	STR_TAB_AT_AT,STR_TBYTE,STR_TC86_BORLAND_TURBO_C_2_0
		public	STR_TEXT,STR_TURBOFLOAT_2,STR_VIRTUAL_4
		public	STR_WHILE_2,STR_WORD,SWITCH_SELECTOR_UNSIGNED
		public	TERNARY_ELSE_LEVEL,TYPECHECK_OP_FLAGS,TYPE_RANGE_TABLE
		public	UNSIGNED_COMPARE_JUMPS,_CTYPE
ifdef	IDE
OP_INFO_FLAGS	equ	3
else
OP_INFO_FLAGS	equ	4
endif
; What the code generator knows of each operation (OPCODE.H): the mnemonic and its length, the flags (OPF_...), the classes of result and
; operands, the opcodes. The command line compiler has its data word-aligned, the IDE has not.
codeOp		macro	mnemonic,nameLength,flags,rest
		local	begin
		dw	mnemonic
		db	nameLength
ifndef	IDE
		db	0
endif
		dd	flags
begin		label	byte
		db	rest
if ($-begin) lt 12
		db	12-($-begin) dup (0)
endif
		endm
; the first types: kind and size
typeRecord	macro	kind,bytes
		db	kind
ifndef	IDE
		db	0
endif
		db	bytes,8 dup (0)
ifndef	IDE
		db	0
endif
		endm
_DATA		segment byte public 'DATA'
ASM_KEYWORD_COMPARE_FUNC	label	byte
		dd	BCC_NAME_COMPARE
		db	24h,0
		db	'aaa',0
		db	'aad',0
		db	'aam',0
		db	'aas',0
		db	'adc',0
		db	'add',0
		db	61h,68h,0,61h,6Ch,0
		db	'and',0
		db	61h,78h,0,62h,68h,0,62h,6Ch,0
		db	'bound',0
		db	62h,70h,0,62h,78h,0
		db	'call',0
		db	'cbw',0
		db	63h,68h,0,63h,6Ch,0
		db	'clc',0
		db	'cld',0
		db	'cli',0
		db	'cmc',0
		db	'cmp',0
		db	'cmps',0
		db	'cmpsb',0
		db	'cmpsw',0
		db	63h,73h,0
		db	'cwd',0
		db	63h,78h,0
		db	'daa',0
		db	'das',0
		db	64h,62h,0
		db	'dec',0
		db	64h,68h,0,64h,69h,0
		db	'div',0
		db	64h,6Ch,0,64h,73h,0,64h,77h,0
		db	'dword',0
		db	64h,78h,0
		db	'enter',0
		db	65h,73h,0
		db	'extrn',0
		db	'f2xm1',0
		db	'fabs',0
		db	'fadd',0
		db	'faddp',0
		db	'far',0
		db	'fbld',0
		db	'fbstp',0
		db	'fchs',0
		db	'fclex',0
		db	'fcom',0
		db	'fcomp',0
		db	'fcompp',0
		db	'fdecstp',0
		db	'fdisi',0
		db	'fdiv',0
		db	'fdivp',0
		db	'fdivr',0
		db	'fdivrp',0
		db	'feni',0
		db	'ffree',0
		db	'fiadd',0
		db	'ficom',0
		db	'ficomp',0
		db	'fidiv',0
		db	'fidivr',0
		db	'fild',0
		db	'fimul',0
		db	'fincstp',0
		db	'finit',0
		db	'fist',0
		db	'fistp',0
		db	'fisub',0
		db	'fisubr',0
		db	'fld',0
		db	'fld1',0
		db	'fldcw',0
		db	'fldenv',0
		db	'fldl2e',0
		db	'fldl2t',0
		db	'fldlg2',0
		db	'fldln2',0
		db	'fldpi',0
		db	'fldz',0
		db	'fmul',0
		db	'fmulp',0
		db	'fnclex',0
		db	'fndisi',0
		db	'fneni',0
		db	'fninit',0
		db	'fnop',0
		db	'fnsave',0
		db	'fnstcw',0
		db	'fnstenv',0
		db	'fnstsw',0
		db	'fpatan',0
		db	'fprem',0
		db	'fptan',0
		db	'frndint',0
		db	'frstor',0
		db	'fsave',0
		db	'fscale',0
		db	'fsqrt',0
		db	'fst',0
		db	'fstcw',0
		db	'fstenv',0
		db	'fstp',0
		db	'fstsw',0
		db	'fsub',0
		db	'fsubp',0
		db	'fsubr',0
		db	'fsubrp',0
		db	'ftst',0
		db	'fwait',0
		db	'fxam',0
		db	'fxch',0
		db	'fxtract',0
		db	'fyl2x',0
		db	'fyl2xp1',0
		db	'hlt',0
		db	69h,6Eh,0
		db	'inc',0
		db	'ins',0
		db	'insb',0
		db	'insw',0
		db	'into',0
		db	'iret',0
		db	6Ah,61h,0
		db	'jae',0
		db	6Ah,62h,0
		db	'jbe',0
		db	6Ah,63h,0
		db	'jcxz',0
		db	6Ah,65h,0,6Ah,67h,0
		db	'jge',0
		db	6Ah,6Ch,0
		db	'jle',0
		db	'jmp',0
		db	'jna',0
		db	'jnae',0
		db	'jnb',0
		db	'jnbe',0
		db	'jnc',0
		db	'jne',0
		db	'jng',0
		db	'jnge',0
		db	'jnl',0
		db	'jnle',0
		db	'jno',0
		db	'jnp',0
		db	'jns',0
		db	'jnz',0
		db	6Ah,6Fh,0,6Ah,70h,0
		db	'jpe',0
		db	'jpo',0
		db	6Ah,73h,0,6Ah,7Ah,0
		db	'lahf',0
		db	'lar',0
		db	'lds',0
		db	'lea',0
		db	'leave',0
		db	'les',0
		db	'lock',0
		db	'lods',0
		db	'lodsb',0
		db	'lodsw',0
		db	'loop',0
		db	'loope',0
		db	'loopne',0
		db	'loopnz',0
		db	'loopz',0
		db	'lsl',0
		db	'mov',0
		db	'movs',0
		db	'movsb',0
		db	'movsw',0
		db	'near',0
		db	'neg',0
		db	'not',0
		db	'out',0
		db	'outs',0
		db	'outsb',0
		db	'outsw',0
		db	'pop',0
		db	'popa',0
		db	'popf',0
		db	'ptr',0
		db	'push',0
		db	'pusha',0
		db	'pushf',0
		db	'rcl',0
		db	'rcr',0
		db	'rep',0
		db	'repe',0
		db	'repne',0
		db	'repnz',0
		db	'repz',0
		db	'rol',0
		db	'ror',0
		db	'sahf',0
		db	'sal',0
		db	'sar',0
		db	'sbb',0
		db	'scas',0
		db	'scasb',0
		db	'scasw',0
		db	'shl',0
		db	'short',0
		db	'shr',0
		db	'smsw',0
		db	73h,70h,0,73h,73h,0
		db	'stc',0
		db	'std',0
		db	'sti',0
		db	'stos',0
		db	'stosb',0
		db	'stosw',0
		db	'test',0
		db	'verr',0
		db	'verw',0
		db	'xchg',0
		db	'xlat',0
		db	'xor',0
STR_CRLF_2	label	byte
		db	0Dh,0Ah,0
STR_OPERATOR_NEW	label	byte
		db	'operator new',0
STR_OPERATOR_DELETE	label	byte
		db	'operator delete',0
		db	0
STR_FRIEND_4	label	byte
		db	'friend',0
STR_VIRTUAL_4	label	byte
		db	'virtual',0
STR_OPERATOR_5	label	byte
		db	'Operator'
		db	9,5Bh,5Dh,0
STR_STATIC_2	label	byte
		db	'static',0
BCC_DEBUG_EMPTY	label	byte
		db	0,0
BINARY_PRIORITY_BY_TOKEN	label	byte
		db	8 dup (0)
		db	1,0,0,2,2,2,2,2,2,2,2,2
		db	2,2,0Dh,0Dh,0Eh,0Eh,0Eh,9,7,8,0Ch,0Ch
TERNARY_ELSE_LEVEL	label	byte
		db	3,0,5,6,0Ah,0Ah,0Bh,0Bh,0Bh,0Bh
OPERATOR_BY_TOKEN	label	byte
		db	8 dup (0)
		db	2Ah,0,0,12h,13h,14h,15h,16h,17h,1Ah,1Bh,1Ch
		db	18h,19h,8,9,0Ah,0Bh,0Ch,0Fh,10h,11h,0Dh,0Eh
		db	'%&('
		db	27h,1Dh,1Eh,20h,1Fh,22h,21h
LEVEL_ASSOCIATIVITY	label	byte
ifdef	IDE
TYPECHECK_OP_FLAGS	equ	byte ptr LEVEL_ASSOCIATIVITY-1
else
TYPECHECK_OP_FLAGS	label	byte
endif
		db	0,1,2,2,2,1,1,1,1,1,1,1
		db	1,1,1
ifndef	IDE
		db	0
endif
		db	90h,'!',90h,20h,10h,20h,10h,20h
		db	0,20h,6,20h,6,20h
		db	6 dup (0)
		db	0D1h,81h,91h,80h,91h,80h,11h,80h,11h,80h,1,80h
		db	3,80h,3,80h,1,80h,1,80h,1,80h,98h,1
		db	98h,1,98h,1,98h,1,98h,1,98h,1,90h,80h
		db	90h,80h,0F0h,1,0F0h,1,90h,1,90h,1
		db	10 dup (0)
		db	10h,20h,0
OPERAND_KIND_MASK	label	byte
		db	20h,90h,1,80h,1
		db	0D0h,1,0,0,10h,10h,10h,20h,80h,0,80h,80h,80h,80h,'@@',0
ifndef	IDE
		db	0
endif
operandMessages	label	byte			; for the kinds from 9 on
OPERAND_KIND_MESSAGE	equ	byte ptr operandMessages-12h
		db	'.',0,'.',0,'.',0
		db	13h,0,12h,0,12h,0,12h,0,12h
POST_TO_ASSIGN_OP	label	byte
		db	0,12h,0,12h,0,53h,0,53h,0
STR_SUBSCRIPTING_2	label	byte
		db	'Subscripting',0
STR_ARRAY_BOUNDS_2	label	byte
		db	'Array bounds',0
		db	13h,14h
EXPR_OP_HAS_EFFECT	label	byte
		db	1
		db	17 dup (0)
		db	1,1,1,1,1,1,1,1,1,1,1
		db	6 dup (0)
		db	1,1,1,0,1,1,1,1
		db	9 dup (0)
		db	1,0,1
STR_IF_4	label	byte
		db	49h,66h,0
STR_FOR_2	label	byte
		db	'For',0
STR_DO_WHILE_2	label	byte
		db	'Do-while',0
STR_WHILE_2	label	byte
		db	'While',0
STR_SWITCH_2	label	byte
		db	'Switch',0
STR_BREAK	label	byte
		db	'Break',0
STR_CONTINUE	label	byte
		db	'Continue',0
STR_RETURN	label	byte
		db	'Return',0
STR_GOTO_2	label	byte
		db	'Goto',0
		db	0
C_FRONTEND_HOOK_TABLE	label	byte
		dd	C_WRITE_DEBUG_BYTES
		dd	C_NEW_BITFIELD_NODE
		dd	C_NEW_CONSTANT_NODE
		dd	C_NEW_NODE
		dd	C_NEW_NODE_WITH_FLAGS
		dd	C_PUT_SYMBOL_NAME
		dd	C_NEW_TEMPORARY
		dd	C_RESET_NODES
		dd	C_ENCODE_ASM_SYMBOL
		dd	C_COUNT_PARAMETERS
		dd	C_FUNCTION_FLAGS
		dd	C_DEBUG_PARAMETERS
		dd	C_END_COMPILE
		dd	C_TYPE_ALIGNMENT
		dd	C_FIND_FUNCTION
		dd	C_HAS_SIDE_EFFECTS
		dd	C_EVAL_PP_CONDITION
		dd	C_TRUNCATE_CONSTANT
		dd	C_IS_BASED_POINTER
		dd	C_IS_STRING_LITERAL
		dd	C_CALL_CONVENTION
		dd	C_BEGIN_OUTPUT
		dd	C_POINTER_MODE
		dd	C_BASIC_TYPE
		dd	C_DEBUG_GLOBALS
		dd	C_DEBUG_SCOPE_START
		dd	C_DEBUG_SCOPE_SYMBOLS
		dd	C_SYMBOL_OFFSET
		dd	C_WRITE_ASM_EXTERNALS
		dd	C_WRITE_OBJ_SYMBOLS
		dd	C_PARSE_ASM_MEMBER
		dd	C_PARSE_ASM_JUMP
		dd	C_EXPAND_COMPOUND_ASSIGN
		dd	C_EXPAND_POST_INC_DEC
		dd	C_SYMBOL_SEGMENT
		dd	C_MARK_HAS_FRAME
		dd	C_SET_SYMBOL_OFFSET
		dd	C_SET_SYMBOL_SEGMENT
		dd	C_SET_SYMBOL_REGISTER
		dd	C_SET_SYMBOL_VAR_ENTRY
		dd	C_DECLARE_RUNTIME_SYMBOL
		dd	C_SYMBOL_CLASS
		dd	C_LITERAL_SYMBOL
		dd	C_ADDRESS_OF
		dd	C_TYPE_KIND
		dd	C_SYMBOL_ELEMENT_KIND
		dd	C_SIZE_OF_TYPE
		dd	C_SYMBOL_TYPE
		dd	C_SYMBOL_VAR_ENTRY
INITIAL_TYPE_POOL_IMAGE	label	byte
		typeRecord	0,0
		typeRecord	1,2
		typeRecord	2,8
		typeRecord	3,4
		typeRecord	4,0Ah
		typeRecord	5,4
		typeRecord	6,0Ah
		typeRecord	7,6
		typeRecord	8,0Ch
		typeRecord	9,0Eh
		typeRecord	10,0Fh
		typeRecord	11,10h
		typeRecord	12,1
STR_S		label	byte
		db	73h,40h,0
STR_MAIN	label	byte
		db	'main',0
STR_SETARGV	label	byte
		db	'_setargv__',0
STR_SETARGV_2	label	byte
		db	'__setargv__',0
STR_SETENVP	label	byte
		db	'_setenvp__',0
STR_SETENVP_2	label	byte
		db	'__setenvp__',0
STORAGE_CLASS_NAMES	label	byte
		dw	0,0,DGROUP:SC_EXTERN,DGROUP:SC_STATIC,DGROUP:SC_STATIC,DGROUP:SC_AUTO,0,0,DGROUP:SC_TYPEDEF
		dw	0,0,0,0,DGROUP:SC_REGISTER
SC_EXTERN	label	byte
		db	'extern',0
SC_STATIC	label	byte
		db	'static',0
SC_AUTO	label	byte
		db	'auto',0
SC_TYPEDEF	label	byte
		db	'typedef',0
SC_REGISTER	label	byte
		db	'register',0
STR_DEBUG_C	label	byte
		db	9
		db	'?debug'
		db	9,43h,20h,0
STR_DEBUG_C_2	label	byte
		db	2Bh,0Dh,0Ah,9
		db	'?debug'
		db	9,43h,20h,0
STR_CR_NL	label	byte
		db	0Dh,0Ah,0
ifdef	IDE				; TCC.EXE has these in front of ASM_TEXT_EXTERN (DATA2.ASM)
STR_COMM	label	byte
		db	9
		db	'$comm'
		db	9,0
STR_FAR_4	label	byte
		db	'far,',0
STR_NEAR_5	label	byte
		db	'near,',0
endif
STR_EXTRN	label	byte
		db	9
		db	'extrn'
		db	9,0
STR_NEAR_3	label	byte
		db	'near',0
STR_PUBLIC_2	label	byte
		db	9
		db	'public'
		db	9,0
STR_EQU_S	label	byte
		db	9
		db	'equ'
		db	9
		db	's@+',0
STR_EQU		label	byte
		db	9
		db	'equ'
		db	9,0
STR_01		label	byte
		db	30h,31h,0
STR_DEBUG_F	label	byte
		db	9
		db	'?debug'
		db	9,46h,20h,0
STR_D		label	byte
		db	64h,40h,0
STR_B		label	byte
		db	62h,40h,0,0
STR_TURBOFLOAT_2	label	byte
		db	'__turboFloat',0
		db	0
EXPR_RETYPE_SHAPE	label	byte
		db	0,1,3,0,1,1,1,1,30h,30h,0,0
		db	0,10h,0
		db	'000',0
		db	18 dup (0)
		db	20h,30h,0,0,10h,20h,0,0,0,30h,30h
		db	5 dup (0)
		db	2,0
EXPR_NARROW_SHAPE	label	byte
		db	0
INVERT_COMPARE_TABLE	label	byte
		db	0,3
		db	10 dup (0)
MIRROR_COMPARE_TABLE	label	byte
		db	0,40h,0C0h,0C0h,0C0h
		db	19 dup (0)
		db	80h,0C0h,0,0,40h,80h,0,0,0,0C0h,0C0h
		db	5 dup (0)
		db	2,0
STR_COLON_2	label	byte
		db	3Ah,0
OUTPUT_FILE_HANDLE	label	byte
		db	0FFh,0FFh,1Eh,0,1Dh,0,22h,0,21h,0,20h,0
		db	1Fh,0,1Dh,0,1Eh,0,20h,0,1Fh,0,22h,0
		db	21h,0
JUMP_CONDITION_INVERSE_TABLE	label	byte
		db	1,0,7,6,9,8,3,2,5,4,0Bh,0Ah
		db	0Dh,0Ch,0Fh,0Eh,11h,10h,13h,12h
KIND_INFO_TABLE	label	byte
		db	0,0,0
KIND_SIZE_TABLE	label	byte
		db	0,1,1,1,1,2,1,1,1,3,3,2
BITFIELD_UNIT_BYTES	label	byte
		db	2,4,3,2,2,3,3,2,2,4,3,2
		db	2,7,7,2,4,8,7,2,4,9,9,2
		db	4,0Ah,0Ah,2,8,0Bh,0Bh,2,0Ah,0Ch,0Ch,1
		db	0,0Dh,3,2,2,0Eh,3,2,2,0Fh,7,2
		db	4,10h,7,2,4,11h,11h,1,0,12h,12h,1
		db	0,13h,13h,2,0
TYPE_RANGE_TABLE	label	byte
		db	14h,14h,2,0,15h,3,2,2
BCC_ENUM_MIN_LO	label	byte
		db	80h,0FFh,0FFh,0FFh
BCC_ENUM_MAX_LO	label	byte
		db	7Fh
		db	7 dup (0)
INT_LIMIT	label	byte
		db	0FFh,0,0,0,0,80h,0FFh,0FFh,0FFh,7Fh
		db	6 dup (0)
MASK_B		label	byte
		db	0FFh,0FFh,0,0,0,80h,0FFh,0FFh
BCC_ENUM_LIMIT_LO	label	byte
		db	0FFh,7Fh
		db	6 dup (0)
MASK_C		label	byte
		db	0FFh,0FFh,0,0,1,0,0,80h
LONG_MAX_VALUE	label	byte
		db	0FFh,0FFh,0FFh,7Fh
OPERATOR_RULES	label	byte
		db	22 dup (0)
		db	2,2,2,2,2,2,3,3,2,2,2,33h
		db	2,2,3,3,2,2,5,5,0,6,6,6
		db	6,6,6,7,7
		db	'3333'
		db	6,6,7,7
		db	'3333',0
		db	'33333333'
		db	8,8,8
		db	'333333333'
		db	4,4,4,4,4,4,4,4,4,4,4,4
		db	4,4,4,4,4,4,4,4,4,0,2,2
		db	2,2,2,2,3,3,2,2,2,33h,2,2
		db	3,3,2,33h,9,9,0,2,2,2,2,2
		db	2,3,3,2,2,2,33h,2,2,3,3,33h
		db	33h,9,9
		db	'333333333333333333333',0
		db	0Ah,0Ah,0Ah,0Ah,0Ah,0Ah,0Bh,0Bh,0Ch,0Ch,0Ch,33h
		db	0Ah,33h,0Eh,0Fh
		db	'3333',0
		db	0Ah,0Ah,0Ah,0Ah,0Ah,0Ah,10h,10h,0Ch,0Ch,0Ch,33h
		db	0Ah,33h,0Eh,0Fh
		db	'3333',0
		db	33h,33h,11h,11h,11h,11h,12h,12h,0Ch,0Ch,0Ch
		db	'333333333',0
		db	33h,33h,13h,14h,13h,14h,33h,33h,0Ch,0Ch,0Ch
		db	'333333333',0
		db	33h,33h,13h,15h,13h,15h
		db	'33333333333333',0
		db	0Ah,0Ah,0Ah,0Ah,0Ah,0Ah,16h,16h
		db	'333333333333',0
		db	17h,0Ah,17h,0Ah,17h,0Ah,16h,16h
		db	'333333333333',0
		db	0Ah,0Ah,0Ah,0Ah,0Ah,0Ah,18h,18h
		db	'333333333333',0
		db	0Ah,0Ah,0Ah,0Ah,0Ah,0Ah,18h,18h
		db	'333333333333',0
		db	0Ah,0Ah,0Ah,0Ah,0Ah,0Ah,18h,18h
		db	'333333333333',0
		db	19h,19h,19h,19h,19h,19h,1Ah,1Ah,1Bh,1Bh,1Bh,33h
		db	19h,19h,1Ah,1Ah
		db	'3333',0
		db	19h,19h,19h,19h,19h,19h,1Ch,1Ch,0Dh,0Dh,0Dh,33h
		db	19h,33h,1Eh,1Fh
		db	'3333',0
		db	19h,19h,19h,19h,19h,19h,20h,20h,0Dh,0Dh,0Dh,33h
		db	19h,33h,1Eh,1Fh
		db	'3333',0
		db	'!!""""33'
		db	0Dh,0Dh,0Dh
		db	'333333333',0
		db	'#%333333'
		db	0Dh,0Dh,0Dh
		db	'333333333',0
		db	'$&333333333333333333',0
		db	19h,19h,19h,19h,19h,19h
		db	'33333333333333',0
		db	27h,19h,27h,19h,27h,19h
		db	'33333333333333',0
		db	19h,19h,19h,19h,19h,19h,1Dh,1Dh
		db	'333333333333',0
		db	19h,19h,19h,19h,19h,19h,1Dh,1Dh
		db	'333333333333',0
		db	19h,19h,19h,19h,19h,19h,1Dh,1Dh
		db	'333333333333333333333333333333333333333333333333333333333333'
		db	'333333333333333333333333333333333333333333333333333333333333'
		db	'333333333333333333333333333333333333333333333333333333333333'
		db	'333333333333333333333333333333333333333333333333333333333333'
		db	'333333333333333333333333((((((((((((((((((((()))))))))))))))'
		db	'))))))333333333333333333333',0
		db	'33*3*3+3333333333333',0
		db	'33333333333333,33333',0
		db	'------..///333333333',0
		db	'------00333333333333',0
		db	'111111333333333333333333333333333333333333333333333333333333'
		db	'33',0
		db	'33333333333333333333',0
		db	'33333333333333332333'
		db	1,1,1,1,1,1,1,1,1,1,1,1
		db	1,1,1,1,1,1,1,1,1
		db	'333333333333333333333'
CONVERSION_RULES	label	byte
		db	18 dup (0)
		db	1,1,3,3,3,3,4,4,5,5,5,1
		db	3,3,4,4,0,1,1,6,6,6,6,7
		db	7,8,8,8,1,6,6,7,7,0,1,1
		db	1,1,1,1,0Ah,0Ah,0Bh,0Bh,0Bh,1,1,1
		db	0Ah,0Ah,0,1,1,1,1,1,1,0Dh,0Dh,0Eh
		db	0Eh,0Eh,1,1,1,0Dh,0Dh,0,1,1,1,1
		db	1,1,0Ah,0Ah,0Bh,0Bh,0Bh,1,1,1,0Ah,0Ah
		db	0,1,1,1,1,1,1,0Dh,0Dh,0Eh,0Eh,0Eh
		db	1,1,1,0Dh,0Dh,0,0Fh,0Fh,9,9,9,9
		db	1,1,11h,11h,11h,1,9,10h,1,1,0,0Fh
		db	0Fh,9,9,9,9,1,1,12h,12h,12h,1,9
		db	10h,1,1,0,16h,16h,16h,16h,16h,16h,18h,18h
		db	1,1,1,1,16h,17h,18h,18h,0,16h,16h,16h
		db	16h,16h,16h,18h,18h,2,1,1,1,16h,17h,18h
		db	18h,0,16h,16h,16h,16h,16h,16h,18h,18h,2,2
		db	1,1,16h,17h,18h,18h,19h,19h,19h,19h,19h,19h
		db	19h,19h,19h,19h,19h,19h,19h,19h,19h,19h,19h,0
		db	1,1,1,1,1,1,13h,13h,14h,14h,14h,1
		db	1,1,13h,13h,0,1,1,1,1,1,1,15h
		db	15h,0Ch,0Ch,0Ch,1,1,1,15h,15h,0,0Fh,0Fh
		db	9,9,9,9,1,1,12h,12h,12h,1,9,10h
		db	1,1,0,0Fh,0Fh,9,9,9,9,1,1,12h
		db	12h,12h,1,9,10h,1,1
DATA_3F66	label	byte
		db	'padd@',0
DATA_3F6C	label	byte
		db	'psub@',0
DATA_3F72	label	byte
		db	'psba@',0
DATA_3F78	label	byte
		db	'pada@',0
DATA_3F84	label	byte
		db	'psbp@',0
STR_SCOPY_2	label	byte
		db	'scopy@',0
STR_FTOL	label	byte
		db	'ftol@',0
		db	0
OPCODE_DESCRIPTOR_TABLE	label	byte
		codeOp	MN_NOP,1,2000h,<0>
CODE_OP_INFO_TABLE	equ	byte ptr OPCODE_DESCRIPTOR_TABLE+OP_INFO_FLAGS
OPCODE_DESC_BYTE8	equ	byte ptr CODE_OP_INFO_TABLE+5
		codeOp	0,0,0,<0>
		codeOp	0,0,40100h,<0,0,10h,0,10h>
		codeOp	0,0,40100h,<0,0,10h,0,10h>
		codeOp	0,0,30008h,<2,0,0,0,10h>
		codeOp	0,0,40008h,<0>
		codeOp	0,0,40008h,<0>
		codeOp	0,0,40020h,<1,0,0,0,0Ch>
		codeOp	0,0,40020h,<2,0,0,0,10h>
		codeOp	0,0,8,<1,0,0,0,0Ch>
		codeOp	0,0,8,<2,0,0,0,0Ah>
		codeOp	0,0,8,<3,0,0,0,0Ah>
		codeOp	0,0,9,<2,0,0,0,0Ah>
		codeOp	0,0,9,<2,0,0,0,0Ah>
		codeOp	0,0,8,<2,0,0,0,10h>
		codeOp	0,0,1,<1,0,0,0,0Ch>
		codeOp	0,0,1,<2,0,0,0,10h>
		codeOp	0,0,1,<2,0,0,0,10h>
		codeOp	0,0,3,<4>
		codeOp	0,0,3,<5>
		codeOp	0,0,3,<6>
		codeOp	0,0,30000h,<1,2,0Eh,15h,0Ch>
		codeOp	0,0,30000h,<2,2,0Eh,15h,10h>
		codeOp	0,0,30000h,<2,2,0Eh,15h,10h>
		codeOp	0,0,30002h,<4,2,0Eh,15h>
		codeOp	0,0,30002h,<5,2,0Eh,15h>
		codeOp	0,0,30002h,<6,2,0Eh,15h>
		codeOp	0,0,30000h,<2,2,0Eh,15h,10h>
		codeOp	MN_ADD,-2,34100h,<1,1,0Ch,0Ch,0Ch,0,0,0,0,0,4>
		codeOp	MN_ADD,-2,3C100h,<2,2,0Ah,0Ah,0Ah,0,0,0,1,0,5>
		codeOp	MN_ADD,-2,34110h,<1,1,0Ch,0Ch,0Ch,0,0,0,0,0,4>
		codeOp	MN_ADD,-2,3C110h,<2,2,0Ah,0Ah,0Ah,0,0,0,1,0,5>
		codeOp	MN_FADD,3,30012h,<4,4,0,0,0,0,0DEh,0C1h,0D8h,0C0h,0D8h>
		codeOp	MN_FADD,3,30012h,<5,5,0,0,0,0,0DEh,0C1h,0D8h,0C0h,0DCh>
		codeOp	MN_FADD,3,30012h,<6,6,0,0,0,0,0DEh,0C1h,0D8h,0C0h,0DCh>
		codeOp	MN_ADC,-2,34110h,<1,1,0Ch,0Ch,0Ch,0,0,0,10h,0,14h>
		codeOp	MN_ADC,-2,3C110h,<2,2,0Ah,0Ah,0Ah,0,0,0,11h,0,15h>
		codeOp	MN_SUB,-2,34100h,<1,1,0Ch,0Ch,0Ch,0,0,0,28h,0,2Ch>
		codeOp	MN_SUB,-2,3C100h,<2,2,0Ah,0Ah,0Ah,0,0,0,29h,0,2Dh>
		codeOp	MN_SUB,-2,34100h,<1,1,0Ch,0Ch,0Ch,0,0,0,28h,0,2Ch>
		codeOp	MN_SUB,-2,3C100h,<2,2,0Ah,0Ah,0Ah,0,0,0,29h,0,2Dh>
		codeOp	MN_FSUB,3,30002h,<4,4,0,0,0,0,0DEh,0E9h,0D8h,0E0h,0D8h,20h>
		codeOp	MN_FSUB,3,30002h,<5,5,0,0,0,0,0DEh,0E9h,0D8h,0E0h,0DCh,20h>
		codeOp	MN_FSUB,3,30002h,<6,6,0,0,0,0,0DEh,0E9h,0D8h,0E0h,0DCh,20h>
		codeOp	MN_FSUBR,3,30002h,<4,4,0,0,0,0,0DEh,0E1h,0D8h,0E8h,0D8h,28h>
		codeOp	MN_FSUBR,3,30002h,<5,5,0,0,0,0,0DEh,0E1h,0D8h,0E8h,0DCh,28h>
		codeOp	MN_FSUBR,3,30002h,<6,6,0,0,0,0,0DEh,0E1h,0D8h,0E8h,0DCh,28h>
		codeOp	MN_SBB,-2,34100h,<1,1,0Ch,0Ch,0Ch,0,0,0,18h,0,1Ch>
		codeOp	MN_SBB,-2,3C100h,<2,2,0Ah,0Ah,0Ah,0,0,0,19h,0,1Dh>
		codeOp	MN_IMUL,2,30010h,<1,1,1,1Bh,1,0,0F6h,0,28h>
		codeOp	MN_IMUL,2,30010h,<2,2,9,19h,9,1,0,0,28h>
		codeOp	MN_FMUL,3,30012h,<4,4,0,0,0,0,0DEh,0C9h,0D8h,0C8h,0D8h,8>
		codeOp	MN_FMUL,3,30012h,<5,5,0,0,0,0,0DEh,0C9h,0D8h,0C8h,0DCh,8>
		codeOp	MN_FMUL,3,30012h,<6,6,0,0,0,0,0DEh,0C9h,0D8h,0C8h,0DCh,8>
		codeOp	MN_IDIV,2,30000h,<1,1,9,1Ch,1,0,0F6h,0,38h>
		codeOp	MN_IDIV,2,30000h,<2,2,9,1Ah,9,1,0F7h,0,38h>
		codeOp	MN_FDIV,3,30002h,<4,4,0,0,0,0,0DEh,0F9h,0D8h,0F0h,0D8h,30h>
		codeOp	MN_FDIV,3,30002h,<5,5,0,0,0,0,0DEh,0F9h,0D8h,0F0h,0DCh,30h>
		codeOp	MN_FDIV,3,30002h,<6,6,0,0,0,0,0DEh,0F9h,0D8h,0F0h,0DCh,30h>
		codeOp	MN_FDIVR,3,30002h,<4,4,0,0,0,0,0DEh,0F1h,0D8h,0F8h,0D8h,38h>
		codeOp	MN_FDIVR,3,30002h,<5,5,0,0,0,0,0DEh,0F1h,0D8h,0F8h,0DCh,38h>
		codeOp	MN_FDIVR,3,30002h,<6,6,0,0,0,0,0DEh,0F1h,0D8h,0F8h,0DCh,38h>
		codeOp	MN_IDIV+1,2,30000h,<1,1,9,1Ch,9,1,0F6h,0,30h>
		codeOp	MN_IDIV+1,2,30000h,<2,2,9,1Ah,9,1,0F7h,0,30h>
		codeOp	MN_IDIV+1,2,30000h,<1,1,9,1Ch,1,1,0F6h,0,30h>
		codeOp	MN_IDIV+1,2,30000h,<2,2,9,1Ah,0Bh,2,0F7h,0,30h>
		codeOp	MN_IDIV,2,30000h,<1,1,9,1Ch,1,0,0F6h,0,38h>
		codeOp	MN_IDIV,2,30000h,<2,2,9,1Ah,0Bh,2,0F7h,0,38h>
		codeOp	MN_SHL,-2,30100h,<1,1,1Eh,7,0Ch,0,0,0,0,0,20h>
		codeOp	MN_SHL,-2,30100h,<2,2,1Dh,7,0Ah,0,0,0,1,0,20h>
		codeOp	MN_SHR,-2,30100h,<1,1,1Eh,7,0Ch,0,0,0,0,0,28h>
		codeOp	MN_SHR,-2,30100h,<2,2,1Dh,7,0Ah,0,0,0,1,0,28h>
		codeOp	MN_SAR,-2,30100h,<1,1,1Eh,7,0Ch,0,0,0,0,0,38h>
		codeOp	MN_SAR,-2,30100h,<2,2,1Dh,7,0Ah,0,0,0,1,0,38h>
		codeOp	MN_AND,-2,34110h,<1,1,0Ch,0Ch,0Ch,0,0,0,20h,0,24h>
		codeOp	MN_AND,-2,34110h,<2,2,0Ah,0Ah,0Ah,0,0,0,21h,0,25h>
		codeOp	MN_OR,-2,34110h,<1,1,0Ch,0Ch,0Ch,0,0,0,8,0,0Ch>
		codeOp	MN_OR,-2,34110h,<2,2,0Ah,0Ah,0Ah,0,0,0,9,0,0Dh>
		codeOp	MN_XOR,-2,34110h,<1,1,0Ch,0Ch,0Ch,0,0,0,30h,0,34h>
		codeOp	MN_XOR,-2,34110h,<2,2,0Ah,0Ah,0Ah,0,0,0,31h,0,35h>
		codeOp	MN_NEG,2,30100h,<1,1,0Ch,0,0Ch,0,0F6h,0,18h>
		codeOp	MN_NEG,2,30100h,<2,2,0Ah,0,0Ah,0,0F7h,0,18h>
		codeOp	MN_FCHS,3,30002h,<6,6,0,0,0,0,0D9h,0E0h>
		codeOp	MN_NOT,-2,30100h,<1,1,0Ch,0,0Ch,0,0F6h,0,10h>
		codeOp	MN_NOT,-2,30100h,<2,2,0Ah,0,0Ah,0,0F7h,0,10h>
		codeOp	MN_RCR,-2,30100h,<2,2,1Dh,7,0Ah,0,0,0,1,0,18h>
		codeOp	MN_RCL,-2,30100h,<2,2,1Dh,7,0Ah,0,0,0,1,0,10h>
		codeOp	MN_FWAIT,2,0,<0>
		codeOp	MN_INC,-1,30100h,<1,1,0Ch,0,0Ch>
		codeOp	MN_INC,-1,30100h,<2,2,0Ah,0,0Ah>
		codeOp	MN_DEC,-1,30100h,<1,1,0Ch,0,0Ch>
		codeOp	MN_DEC,-1,30100h,<2,2,0Ah,0,0Ah>
		codeOp	MN_FILD,3,2,<4,2,0,0,0,0,0,0,0,0,0DFh>
		codeOp	MN_FILD,3,2,<5,2,0,0,0,0,0,0,0,0,0DBh>
		codeOp	MN_FILD,3,2,<6,5,0,0,0,0,0,0,0,0,0DFh,28h>
		codeOp	MN_FISTP,3,30006h,<2,4,0,0,0,0,0,0,0,0,0DFh,18h>
		codeOp	MN_FISTP,3,30006h,<3,5,0,0,0,0,0,0,0,0,0DBh,18h>
		codeOp	MN_FISTP,3,30006h,<5,6,0,0,0,0,0,0,0,0,0DFh,38h>
		codeOp	MN_FIST,3,30006h,<2,2,0,0,0,0,0,0,0,0,0DFh,10h>
		codeOp	MN_FIST,3,30006h,<3,3,0,0,0,0,0,0,0,0,0DBh,18h>
		codeOp	MN_FIST,3,30006h,<5,5>
		codeOp	MN_FLD,3,2,<4,4,0,0,0,0,0,0,0D9h,0C0h,0D9h>
		codeOp	MN_FLD,3,2,<5,5,0,0,0,0,0,0,0D9h,0C0h,0DDh>
		codeOp	MN_FLD,3,2,<6,6,0,0,0,0,0,0,0D9h,0C0h,0DBh,28h>
		codeOp	MN_FST,3,6,<4,4,0,0,0,0,0,0,0DDh,0D0h,0D9h,10h>
		codeOp	MN_FST,3,6,<5,5,0,0,0,0,0,0,0DDh,0D0h,0DDh,10h>
		codeOp	MN_FSTP,3,6,<4,4,0,0,0,0,0,0,0DDh,0D8h,0D9h,18h>
		codeOp	MN_FSTP,3,6,<5,5,0,0,0,0,0,0,0DDh,0D8h,0DDh,18h>
		codeOp	MN_FSTP,3,6,<6,6,0,0,0,0,0,0,0DDh,0D8h,0DBh,38h>
		codeOp	0,0,30000h,<0,0,9,0,9,1>
		codeOp	MN_OUT,2,4000h,<2,2,0Bh,1>
		codeOp	MN_OUT,2,4000h,<2,2,0Bh,9>
		codeOp	MN_IN,2,4000h,<2,2,1,0Bh,1>
		codeOp	MN_IN,2,4000h,<2,2,9,0Bh,9>
		codeOp	MN_INT,2,8,<0>
		codeOp	MN_PUSHF,1,0,<0,0,0,0,0Ah,0,9Ch>
		codeOp	MN_CALL,2,40400h,<2,2,0Ah,0,9,0,0FFh,0,10h>
		codeOp	MN_CALL,2,40400h,<2,2,10h,10h,9,0,0FFh,0,18h>
		codeOp	MN_CALL,1,40409h,<2,0,0,0,9>
		codeOp	MN_CALL,3,40409h,<2,0,0,0,9>
		codeOp	MN_DW,2,8,<0>
		codeOp	MN_DB,1,8,<0>
		codeOp	MN_DW,2,9,<0>
		codeOp	MN_DW,2,9,<0>
		codeOp	0,0,30000h,<0>
		codeOp	MN_LEAVE,1,0,<0,0,0,0,0,0,0C9h>
		codeOp	MN_POP,-1,0,<2,2,0,0,10h>
		codeOp	MN_CMP,-2,44040h,<1,1,0Ch,0Ch,0,0,0,0,38h,0,3Ch>
		codeOp	MN_CMP,-2,4C040h,<2,2,0Ah,0Ah,0,0,0,0,39h,0,3Dh>
		codeOp	MN_FCOMP,3,40002h,<4,4,0,0,0,0,0DEh,0D9h,0D8h,0D8h,0D8h,18h>
		codeOp	MN_FCOMP,3,40002h,<5,5,0,0,0,0,0DEh,0D9h,0D8h,0D8h,0DCh,18h>
		codeOp	MN_FCOMP,3,40002h,<6,6,0,0,0,0,0DEh,0D9h,0D8h,0D8h,0DCh,18h>
		codeOp	MN_TEST,-2,44040h,<1,1,0Ch,0Ch,0,0,0,0,84h,0,0A8h>
		codeOp	MN_TEST,-2,44040h,<2,2,0Ah,0Ah,0,0,0,0,85h,0,0A9h>
		codeOp	MN_FTST,3,40002h,<4,4,0,0,0,0,0D9h,0E4h>
		codeOp	MN_FTST,3,40002h,<5,5,0,0,0,0,0D9h,0E4h>
		codeOp	MN_FTST,3,40002h,<6,6,0,0,0,0,0D9h,0E4h>
		codeOp	MN_FLDZ,3,2,<4,0,0,0,0,0,0D9h,0EEh>
		codeOp	MN_FLD1,3,2,<4,0,0,0,0,0,0D9h,0E8h>
		codeOp	MN_FLD,3,2,<6,6,0,0,0,0,0,0,0D9h,0C0h>
		codeOp	MN_FFREE,3,2,<6,6,0,0,0,0,0DDh,0C0h>
		codeOp	MN_FDECSP,3,2,<6,6,0,0,0,0,0D9h,0F6h>
		codeOp	MN_FSTSW,3,2,<2,2,0,0,0,0,0,0,0DFh,0E0h,0DDh,38h>
		codeOp	MN_FSTP_ST_0,2,2,<0,0,0,0,0,0,0DDh,0D8h>
		codeOp	MN_FXCH_ST_1,2,2,<0,0,0,0,0,0,0D9h,0C9h>
		codeOp	MN_ENTER,4,0,<0,0,0,0,0,0,0C8h>
		codeOp	MN_PUSH,-1,4040h,<0,1,0Ch>
		codeOp	MN_PUSH,-1,4040h,<0,2,0Ah>
		codeOp	MN_LEA,2,30000h,<2,2,0,0,0Ah,0,8Dh>
		codeOp	MN_LES,2,0,<2,3,0,0,0,0,0C4h>
		codeOp	MN_MOV,-2,34000h,<1,1,0Ch,0Ch,0Ch>
		codeOp	MN_MOV,-2,34000h,<2,2,0Ah,0Ah,10h>
		codeOp	MN_MOV,-2,34100h,<2,2,10h,10h,10h>
		codeOp	MN_XCHG,-2,30000h,<2,2,0Ah,0Ah,0Ah,0,0,0,85h>
		codeOp	MN_MOV,-2,34004h,<1,1,0Ch,0Ch,0Ch>
		codeOp	MN_MOV,-2,34004h,<2,2,10h,10h,10h>
		codeOp	MN_MOV,-2,34004h,<3,3>
		codeOp	MN_MOV,-2,30004h,<4,4>
		codeOp	MN_MOV,-2,30004h,<5,5>
		codeOp	MN_MOV,-2,30004h,<6,6>
		codeOp	MN_RET,1,0,<0,0,0,0,0,0,0,0,0CAh,0,0CBh>
		codeOp	MN_RET,1,0,<0,0,0,0,0,0,0,0,0C2h,0,0C3h>
		codeOp	MN_IRET,1,0,<0,0,0,0,0,0,0CFh>
		codeOp	MN_DW,2,0,<0>
		codeOp	MN_ADD+1,4,0,<0>
		codeOp	MN_CLI,1,0,<0,0,0,0,0,0,0FAh>
		codeOp	MN_STI,1,0,<0,0,0,0,0,0,0FBh>
		codeOp	MN_LAHF,1,0,<0,0,0,0,9,0,9Fh>
		codeOp	MN_SAHF,1,0,<0,0,2,0,9,0,9Eh>
		codeOp	MN_MOV,1,30100h,<2,1,0Ch,0,1Fh,0,98h>
		codeOp	MN_CBW,1,30100h,<2,1,1,0,9,0,98h>
		codeOp	MN_CWD,1,30100h,<3,2,9,0,9,1,99h>
		codeOp	0,0,40008h,<0>
		codeOp	0,0,40008h,<0>
		codeOp	0,0,8,<0>
		codeOp	0,0,8,<0,0,0,0,0,5>
		codeOp	0,0,42008h,<0>
		codeOp	0,0,8,<0>
		codeOp	0,0,2,<6,6>
		codeOp	0,0,40002h,<6,6>
		codeOp	0,0,42000h,<0,2,9,0Bh>
		codeOp	0,0,42000h,<0,2,0Dh,0Fh>
		codeOp	0,0,42000h,<0,2,9>
		codeOp	0,0,42000h,<0,2,0Bh>
		codeOp	0,0,42000h,<0,2,0Fh>
		codeOp	0,0,42000h,<0,1,1>
		codeOp	0,0,42000h,<0,1,3>
		codeOp	0,0,42000h,<0,1,5>
		codeOp	0,0,42000h,<0,1,7>
		codeOp	0,0,42000h,<0,2,0Dh,15h>
		codeOp	0,0,42000h,<0,2,11h,15h>
		codeOp	0,0,42000h,<0,2,12h,15h>
		codeOp	0,0,42000h,<0,2,12h>
		codeOp	0,0,42000h,<2,0,0,0,9>
		codeOp	0,0,42000h,<2,0,0,0,0Bh>
		codeOp	0,0,42000h,<2,0,0,0,0Fh>
		codeOp	0,0,42000h,<2,0,0,0,0Dh>
		codeOp	0,0,42000h,<2,0,0,0,12h>
		codeOp	0,0,42000h,<2,0,0,0,15h>
		codeOp	MN_REP,0,0,<0,0,0,0,0,0,0F3h>
		codeOp	MN_REPZ,0,0,<0,0,0,0,0,0,0F3h>
		codeOp	MN_REPNZ,0,0,<0,0,0,0,0,0,0F2h>
		codeOp	MN_SCASB,0,0,<0,0,0,0,0,0,0AEh>
		codeOp	MN_MOVSB,0,0,<0,0,0,0,0,0,0A4h>
		codeOp	MN_MOVSW,0,0,<0,0,0,0,0,0,0A5h>
		codeOp	MN_CMPSB,0,0,<0,0,0,0,0,0,0A6h>
		codeOp	MN_STOSB,0,0,<0,0,0,0,0,0,0AAh>
		codeOp	MN_STOSW,0,0,<0,0,0,0,0,0,0ABh>
		codeOp	MN_STD,0,0,<0,0,0,0,0,0,0FDh>
		codeOp	MN_CLD,0,0,<0,0,0,0,0,0,0FCh>
		codeOp	MN_ROL,-2,30100h,<2,2,1Dh,7,0Ah,0,0,0,1>
		codeOp	MN_ROR,-2,30100h,<2,2,1Dh,7,0Ah,0,0,0,1,0,8>
		codeOp	MN_FABS,3,30002h,<6,6,0,0,0,0,0D9h,0E1h>
REG_CLASS_MASK_TABLE	label	byte
		db	0,0,1,0,2,0,4,0,8,0,10h,0
		db	20h,0,40h,0,80h,0,1,0,55h,7,4,0
		db	0FFh,0,10h,0,10h,3,40h,0,55h,0FFh,0,1
		db	0,2,0,4,0,8,0,10h,0,20h,0,40h
		db	0,80h,54h,7,50h,7,0FCh,0,0F0h,0,15h,7
		db	3Fh,0,55h,0,0,3
REG_CLASS_IS_WORD	label	byte
		db	9 dup (0)
		db	1,1,1,0,1,1,1,1,1,1,1,1
		db	1,1,1,1,1,1,0,0,1,0,1,1
		db	0
REGISTER_MASK_TABLE	label	byte
		db	0,0,4,0,1,0,55h,10h,1,0,10h,0
OPCODE_BASE_BY_OPERATOR	label	byte
		db	0,0Fh,9,0,0,0Fh,0Fh,0Fh,1Eh,27h
		db	'16BDFJLN'
		db	9Ah,1Eh,27h
		db	'16BDFJLN',0
		db	5 dup (0)
		db	1Eh,27h
		db	7 dup (0)
		db	27h,1Eh,50h,53h,0,15h
		db	5 dup (0)
LEAF_OPCODE_KIND_OFFSET	label	byte
		db	0,0,0,1,1,1,1,2,2,3,4,5
		db	1,1,1,2,2,0,1,1,1,1
OPER_OPCODE_KIND_OFFSET	label	byte
		db	0,0,0,1,1,1,1,1,1,2,3,4
		db	1,1,1,1,1,0,1,1,1,1
MN_NOP	label	byte
		db	'nop',0
MN_ADD	label	byte
		db	'add',0
MN_FADD	label	byte
		db	'FADD',0
MN_ADC	label	byte
		db	'adc',0
MN_SUB	label	byte
		db	'sub',0
MN_FSUB	label	byte
		db	'FSUB',0
MN_FSUBR	label	byte
		db	'FSUBR',0
MN_SBB	label	byte
		db	'sbb',0
MN_IMUL	label	byte
		db	'imul',0
MN_FMUL	label	byte
		db	'FMUL',0
MN_IDIV	label	byte
		db	'idiv',0
MN_FDIV	label	byte
		db	'FDIV',0
MN_FDIVR	label	byte
		db	'FDIVR',0
MN_SHL	label	byte
		db	'shl',0
MN_SHR	label	byte
		db	'shr',0
MN_SAR	label	byte
		db	'sar',0
MN_AND	label	byte
		db	'and',0
MN_OR	label	byte
		db	6Fh,72h,0
MN_XOR	label	byte
		db	'xor',0
MN_NEG	label	byte
		db	'neg',0
MN_FCHS	label	byte
		db	'FCHS',0
MN_NOT	label	byte
		db	'not',0
MN_RCR	label	byte
		db	'rcr',0
MN_RCL	label	byte
		db	'rcl',0
MN_FWAIT	label	byte
		db	'FWAIT',0
MN_INC	label	byte
		db	'inc',0
MN_DEC	label	byte
		db	'dec',0
MN_FILD	label	byte
		db	'FILD',0
MN_FISTP	label	byte
		db	'FISTP',0
MN_FIST	label	byte
		db	'FIST',0
MN_FLD	label	byte
		db	'FLD',0
MN_FST	label	byte
		db	'FST',0
MN_FSTP	label	byte
		db	'FSTP',0
MN_OUT	label	byte
		db	'out',0
MN_IN	label	byte
		db	69h,6Eh,0
MN_INT	label	byte
		db	'int',0
MN_PUSHF	label	byte
		db	'pushf',0
MN_CALL	label	byte
		db	'call',0
MN_DW	label	byte
		db	'dw',0
MN_DB	label	byte
		db	'db',0
MN_LEAVE	label	byte
		db	'leave',0
MN_POP	label	byte
		db	'pop',0
MN_CMP	label	byte
		db	'cmp',0
MN_FCOMP	label	byte
		db	'FCOMP',0
MN_TEST	label	byte
		db	'test',0
MN_FTST	label	byte
		db	'FTST',0
MN_FLDZ	label	byte
		db	'FLDZ',0
MN_FLD1	label	byte
		db	'FLD1',0
MN_FFREE	label	byte
		db	'FFREE',0
MN_FDECSP	label	byte
		db	'FDECSP',0
MN_FSTSW	label	byte
		db	'FSTSW',0
MN_FSTP_ST_0	label	byte
		db	'FSTP'
		db	9
		db	'st(0)',0
MN_FXCH_ST_1	label	byte
		db	'FXCH'
		db	9
		db	'st(1)',0
MN_ENTER	label	byte
		db	'enter',0
MN_PUSH	label	byte
		db	'push',0
MN_LEA	label	byte
		db	'lea',0
MN_LES	label	byte
		db	'les',0
MN_MOV	label	byte
		db	'mov',0
MN_XCHG	label	byte
		db	'xchg',0
MN_RET	label	byte
		db	'ret',0
MN_IRET	label	byte
		db	'iret',0
MN_CLI	label	byte
		db	'cli',0
MN_STI	label	byte
		db	'sti',0
MN_LAHF	label	byte
		db	'lahf',0
MN_SAHF	label	byte
		db	'sahf',0
MN_CBW	label	byte
		db	'cbw',0
MN_CWD	label	byte
		db	'cwd',0
MN_REP	label	byte
		db	'rep',0
MN_REPZ	label	byte
		db	'repz',0
MN_REPNZ	label	byte
		db	'repnz',0
MN_SCASB	label	byte
		db	'scasb',0
MN_MOVSB	label	byte
		db	'movsb',0
MN_MOVSW	label	byte
		db	'movsw',0
MN_CMPSB	label	byte
		db	'cmpsb',0
MN_STOSB	label	byte
		db	'stosb',0
MN_STOSW	label	byte
		db	'stosw',0
MN_STD	label	byte
		db	'std',0
MN_CLD	label	byte
		db	'cld',0
MN_ROL	label	byte
		db	'rol',0
MN_ROR	label	byte
		db	'ror',0
MN_FABS	label	byte
		db	'FABS'
REGISTER_NEED_TABLE	label	byte
		db	22 dup (0)
		db	1,1,1,1,1,1,2,2,1,1,1,1
		db	1,1,2,2,2,1,1,1,1,1,1,2
		db	2,2,2,5,5,1,1,1,1,2,2,5
		db	5,2,1,1,1,2,5,5,5,5,5,5
		db	5,5,5,5,5,5,5,5,5,5,5,5
		db	5,5,5,0
OPERATOR_CLASS_TABLE	label	byte
		db	7 dup (0)
		db	1,1,2,2,2,2,2,1,1,1,1,1
		db	1,2,2,2,2,2,1,1,1,1,1,1
		db	1,1,1,1,1,0,1,1,1,1,0,0
		db	1,1,1,1,1,1,1,1,1,1,3
UNSIGNED_COMPARE_JUMPS	label	byte
		db	0Ah,0Bh,5,4,9,8
SIGNED_COMPARE_JUMPS	label	byte
		db	0Ah,0Bh,3,2,7,6,0
OPERATOR_HELPER_NAME_TABLE	label	byte
		db	8Dh,4Fh,8Dh,4Fh,94h,4Fh,9Ah,4Fh,0A1h,4Fh,0A7h,4Fh
		db	0AEh,4Fh,0AEh,4Fh,0B5h,4Fh,0BCh,4Fh
STR_PCMP	label	byte
		db	'pcmp@',0
STR_TEXT	label	byte
		db	'_TEXT',0
STR_STKLEN_2	label	byte
		db	'_stklen',0
STR_BRKLVL	label	byte
		db	'__brklvl',0
STR_OVERFLOW	label	byte
		db	'overflow@',0
STR_SPUSH	label	byte
		db	'spush@',0
STR_SCOPY	label	byte
		db	'scopy@',0
STR_N		label	byte
		db	4Eh,5Fh,0
STR_F		label	byte
		db	46h,5Fh,0
		db	'lxmul@',0
		db	'ldiv@',0
		db	'ludiv@',0
		db	'lmod@',0
		db	'lumod@',0
		db	'lxlsh@',0
		db	'lxrsh@',0
		db	'lxursh@',0
STR_PDEA	label	byte
		db	'pdea@',0
STR_PINA	label	byte
		db	'pina@',0
REGISTER_ARGUMENT_OPS	label	byte
		db	0,0B6h,0B7h,0B5h,0B8h,0,0B9h,0BAh,0BBh,0BCh
REGISTER_ARGUMENT_MASKS	label	byte
		db	1,0,4,0,10h,0,40h,0
EVAL_STACK_TOP	label	byte
		db	0FFh,0FFh
EVAL_STACK_MAX	label	byte
		db	0FFh,0FFh
EVAL_STACK_SPILLED	label	byte
		db	0FFh,0FFh
FREE_SPILL_TEMP_TOP	label	byte
		db	0FFh,0FFh
SCRATCH_TEMP_VARIABLE	label	byte
		db	0,0
JUMP_KIND_REMAP_TABLE	label	byte
		db	0,0FFh,0FFh,0FFh,5,4,0FFh,0FFh,9,8,0Ah,0Bh
		db	0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh
		db	0FFh,0
STR_SLXMUL	label	byte
		db	8
		db	'Plxmul@',0
		db	0
REG_MASK_ES	label	byte
		db	0,10h
REG_MASK_BX_SI_DI	label	byte
		db	10h,3
REG_MASK_SI_DI	label	byte
		db	0,3
REG_MASK_CX	label	byte
		db	40h,0
REG_MASK_HIGH_BYTES	label	byte
		db	0AAh,0
REG_MASK_LOW_BYTES	label	byte
		db	55h,0
SWITCH_SELECTOR_UNSIGNED	label	byte
		db	0,0
JUMP_MNEMONIC_TEXT	label	byte
		db	0,0
		db	'fPjPmPpPsPvPzP~P'
		db	82h,50h,86h,50h,89h,50h,8Dh,50h,90h,50h,94h,50h
		db	97h,50h,9Bh,50h,9Eh,50h,0A2h,50h,0A5h,50h,0A9h,50h
		db	0AFh,50h,0B6h,50h,0BBh,50h
JUMP_OPCODE_BYTE	label	byte
		db	0,0EBh,7Ch,7Fh
		db	'rw~}vsturspqxyz{'
		db	0E1h,0E0h,0E3h,0E2h
		db	'jmp',0
		db	6Ah,6Ch,0,6Ah,67h,0,6Ah,62h,0,6Ah,61h,0
		db	'jle',0
		db	'jge',0
		db	'jbe',0
		db	'jae',0
		db	6Ah,65h,0
		db	'jne',0
		db	6Ah,63h,0
		db	'jnc',0
		db	6Ah,6Fh,0
		db	'jno',0
		db	6Ah,73h,0
		db	'jns',0
		db	6Ah,70h,0
		db	'jnp',0
		db	'loopz',0
		db	'loopnz',0
		db	'jcxz',0
		db	'loop',0
STR_COLON_CR_NL	label	byte
		db	3Ah
STR_ASM_STATEMENT_CRLF	label	byte
		db	0Dh,0Ah,0
STR_DEBUG_L	label	byte
		db	9
		db	'?debug'
		db	9,4Ch,20h,0
STR_DW		label	byte
		db	64h,77h,9,0
STR_SHORT	label	byte
		db	'short ',0
STR_NEAR_PTR	label	byte
		db	'near ptr ',0
STR_FAR_PTR	label	byte
		db	'far ptr ',0
STR_TAB_AT_AT	label	byte
		db	9,40h,40h,0
STR_JMP		label	byte
		db	9
		db	'jmp'
		db	9,0
STR_BP		label	byte
		db	'[bp',0
		db	0
INVERTED_JUMP_KIND	label	byte
		db	1,0,0,0,7,0,6,0,9,0,8,0
		db	3,0,2,0,5,0,4,0,0Bh,0,0Ah,0
		db	0Dh,0,0Ch,0,0Fh,0,0Eh,0,11h,0,10h,0
		db	13h,0,12h,0
OBJ_OUTPUT_DEFAULT_HOOKS	label	byte
		dd	OBJ_WRITE_DEPENDENCY
		dd	OBJ_DEFINE_SYMBOL
		dd	OBJ_ALIGN_SEGMENT
		dd	OBJ_SELECT_SEGMENT
		dd	OBJ_RESERVE_BYTES
		dd	OBJ_PUT_DATA_BYTE
		dd	OBJ_PUT_NEAR_ADDRESS
		dd	OBJ_PUT_FAR_ADDRESS
		dd	OBJ_FINISH_OUTPUT
		dd	OBJ_ADD_LINE_NUMBER
		dd	OBJ_PUT_INSTRUCTION
		dd	OBJ_ENTER_SCOPE
		dd	OBJ_LEAVE_SCOPE
		dd	OBJ_LOAD_DATA_SEGMENT
		dd	OBJ_END_PROC
		dd	OBJ_DEFINE_LABEL
		dd	OBJ_ADD_JUMP
		dd	OBJ_JUMP_TO_BLOCK
		dd	OBJ_DEFINE_LOCAL_LABEL
		dd	OBJ_SWITCH_JUMP
		dd	OBJ_JUMP_CS_BX
		dd	OBJ_LOAD_SWITCH_TABLE
		dd	OBJ_PUSH_RETURN_ADDRESS
		dd	OBJ_THIS_ADJUST_THUNK
REGISTER_ENCODING_TABLE	label	byte
		db	0,4,2,6,3,7,1,5,6,7,5,4
STR_OBJ_3	label	byte
		db	'.obj',0
STR_DGROUP_2	label	byte
		db	'DGROUP@',0
DATA_54E7	label	byte
		db	'FIARQQ',0
DATA_54EE	label	byte
		db	'FJARQQ',0
DATA_54F5	label	byte
		db	'FIERQQ',0
DATA_54FC	label	byte
		db	'FISRQQ',0
DATA_5503	label	byte
		db	'FJSRQQ',0
DATA_550A	label	byte
		db	'FICRQQ',0
DATA_5511	label	byte
		db	'FJCRQQ',0
DATA_5518	label	byte
		db	'FIDRQQ',0
DATA_551F	label	byte
		db	'FIWRQQ',0
FIXUP_CODE_TABLE	label	byte
		db	0C4h,0C4h,0,0C8h,0,0C4h,84h,0CCh,0CCh,0C8h,0C8h,0C4h
		db	0,0,0,0,0C4h
STR_TC86_BORLAND_TURBO_C_2_0	label	byte
		db	'TC86 Borland Turbo C++ 1.01',0
		db	0
ASM_TEXT_DEFAULT_HOOKS	label	byte
		dd	ASM_WRITE_DEPENDENCY
		dd	ASM_DEFINE_SYMBOL
		dd	ASM_ALIGN_SEGMENT
		dd	ASM_SELECT_SEGMENT
		dd	ASM_RESERVE_BYTES
		dd	ASM_PUT_DATA_BYTE
		dd	ASM_PUT_NEAR_ADDRESS
		dd	ASM_PUT_FAR_ADDRESS
		dd	ASM_FINISH_OUTPUT
		dd	ASM_ADD_LINE_NUMBER
		dd	ASM_PUT_INSTRUCTION
		dd	ASM_ENTER_SCOPE
		dd	ASM_LEAVE_SCOPE
		dd	ASM_LOAD_DATA_SEGMENT
		dd	ASM_END_PROC
		dd	ASM_DEFINE_LABEL
		dd	ASM_ADD_JUMP
		dd	ASM_JUMP_TO_BLOCK
		dd	ASM_DEFINE_LOCAL_LABEL
		dd	ASM_SWITCH_JUMP
		dd	ASM_JUMP_CS_BX
		dd	ASM_LOAD_SWITCH_TABLE
		dd	ASM_PUSH_RETURN_ADDRESS
		dd	ASM_THIS_ADJUST_THUNK
ASM_OPERAND_FORMAT_MAP	label	byte
		db	0,1,5,7,9,0Ah,0Bh
STR_DEBUG_B	label	byte
		db	9
		db	'?debug'
		db	9,42h
STR_DB_LINE_CRLF	label	byte
		db	0Dh,0Ah,0
STR_DEBUG_E	label	byte
		db	9
		db	'?debug'
		db	9,45h,0Dh,0Ah,0
STR_MOV_BX_SP	label	byte
		db	9
		db	'mov'
		db	9
		db	'bx,sp'
		db	0Dh,0Ah,0
STR_ADD_SS_BX	label	byte
		db	9
		db	'add'
		db	9
		db	'ss:[bx+',0
STR_RBRACKET_COMMA	label	byte
		db	5Dh,2Ch,0
STR_JMP_FAR_PTR	label	byte
		db	0Dh,0Ah,9
		db	'jmp'
		db	9
		db	'far ptr ',0
STR_JMP_NEAR_PTR	label	byte
		db	0Dh,0Ah,9
		db	'jmp'
		db	9
		db	'near ptr ',0
STR_ASM_2	label	byte
		db	'.asm',0
STR_286		label	byte
		db	9
		db	'.286'
		db	0Dh,0Ah,0
STR_287		label	byte
		db	9
		db	'.287'
		db	0Dh,0Ah,0
STR_286P	label	byte
		db	9
		db	'.286p'
		db	0Dh,0Ah,0
STR_IFNDEF_VERSION_DEBUG_MACRO_E	label	byte
		db	9
		db	'ifndef'
		db	9
		db	'??version'
		db	0Dh,0Ah
		db	'?debug'
		db	9
		db	'macro'
		db	0Dh,0Ah,9
		db	'endm'
		db	0Dh,0Ah
		db	'$comm'
		db	9
		db	'macro'
		db	9
		db	'name,dist,size,count'
		db	0Dh,0Ah,9
		db	'comm'
		db	9
		db	'dist name:BYTE:count*size'
		db	0Dh,0Ah,9
		db	'endm'
		db	0Dh,0Ah,9
		db	'else'
		db	0Dh,0Ah
		db	'$comm'
		db	9
		db	'macro'
		db	9
		db	'name,dist,size,count'
		db	0Dh,0Ah,9
		db	'comm'
		db	9
		db	'dist name[size]:BYTE:count'
		db	0Dh,0Ah,9
		db	'endm'
		db	0Dh,0Ah,9
		db	'endif'
		db	0Dh,0Ah,9
		db	'?debug'
		db	9
		db	'S "',0
STR_QUOTE_CR_NL	label	byte
		db	22h,0Dh,0Ah,0
STR_GROUP	label	byte
		db	9
		db	'group'
		db	9,0
STR_ASSUME_CS_2	label	byte
		db	9
		db	'assume'
		db	9
		db	'cs:',0
STR_DS		label	byte
		db	',ds:',0
STR_D_LABEL_BYTE_D_W_LABEL_WORD	label	byte
		db	64h,40h,9
		db	'label'
		db	9
		db	'byte'
		db	0Dh,0Ah
		db	'd@w'
		db	9
		db	'label'
		db	9
		db	'word'
		db	0Dh,0Ah,0
STR_B_LABEL_BYTE_B_W_LABEL_WORD	label	byte
		db	62h,40h,9
		db	'label'
		db	9
		db	'byte'
		db	0Dh,0Ah
		db	'b@w'
		db	9
		db	'label'
		db	9
		db	'word'
		db	0Dh,0Ah,0
STR_DEBUG_C_E9	label	byte
		db	9
		db	'?debug'
		db	9
		db	'C E9'
		db	0Dh,0Ah,0
STR_S_LABEL_BYTE	label	byte
		db	73h,40h,9
		db	'label'
		db	9
		db	'byte'
		db	0Dh,0Ah,0
STR_DB		label	byte
		db	9,64h,62h,9,0
STR_EXTRN_DGROUP_WORD	label	byte
		db	9
		db	'extrn'
		db	9
		db	'DGROUP@:word'
		db	0Dh,0Ah,0
STR_EXTRN_TURBOFLOAT_WORD	label	byte
		db	9
		db	'extrn'
		db	9
		db	'__turboFloat:word'
		db	0Dh,0Ah,0
STR_END_CRLF_EOF	label	byte
		db	9
		db	'end'
		db	0Dh,0Ah,1Ah,0
STR_JMP_WORD_PTR_CS	label	byte
		db	9
		db	'jmp'
		db	9
		db	'word ptr cs:@',0
STR_C_6		label	byte
		db	40h,43h,0
STR_BX		label	byte
		db	'[bx]'
		db	0Dh,0Ah,0
STR_MOV_BX_OFFSET	label	byte
		db	9
		db	'mov'
		db	9
		db	'bx,offset ',0
STR_MOV		label	byte
		db	9
		db	'mov'
		db	9,0
STR_CS_DGROUP	label	byte
		db	',cs:DGROUP@'
		db	0Dh,0Ah,0
STR_JMP_WORD_PTR_CS_BX	label	byte
		db	9
		db	'jmp'
		db	9
		db	'word ptr cs:[bx+',0
STR_MOV_CX_OFFSET_7_PUSH	label	byte
		db	9
		db	'mov'
		db	9
		db	'cx,offset $+7'
		db	0Dh,0Ah,9
		db	'push'
		db	9,63h,78h,0Dh,0Ah,0
STR_PUSH_OFFSET_6	label	byte
		db	9
		db	'push'
		db	9
		db	'offset $+6'
		db	0Dh,0Ah,0
STR_DEBUG_C_3	label	byte
		db	9
		db	'?debug'
		db	9,43h,20h,0
STR_DEBUG_C_4	label	byte
		db	2Bh,0Dh,0Ah,9
		db	'?debug'
		db	9,43h,20h,0
STR_PUSH_CS_CALL	label	byte
		db	'push'
		db	9,63h,73h,0Dh,0Ah,9
		db	'call'
		db	9,0
STR_DB_0CBH	label	byte
		db	64h,62h,9
		db	'0cbh'
		db	0Dh,0Ah,0
STR_FCOMPP	label	byte
		db	'FCOMPP'
		db	0Dh,0Ah,0
STR_P_ST	label	byte
		db	50h,9
		db	'st(',0
STR_ST_0	label	byte
		db	'),st(0)'
		db	0Dh,0Ah,0
STR_ST_0_ST	label	byte
		db	'st(0),st(',0
STR_0		label	byte
		db	2Ch,30h,0Dh,0Ah,0
STR_AX_AX	label	byte
		db	'ax,ax,',0
STR_RPAREN	label	byte
		db	29h,0
STR_SEG		label	byte
		db	'seg ',0
STR_BYTE_2	label	byte
		db	'byte',0
STR_QWORD	label	byte
		db	'qword',0
STR_DWORD	label	byte
		db	'dword',0
STR_TBYTE	label	byte
		db	'tbyte',0
STR_FAR_5	label	byte
		db	'far',0
STR_NEAR_6	label	byte
		db	'near',0
		db	0
DEBUG_STATE	label	byte
ASM_TYPE_NAME_TABLE	label	byte
		dw	-1,DGROUP:STR_BYTE,DGROUP:STR_BYTE,DGROUP:STR_WORD
		dw	DGROUP:STR_WORD,DGROUP:STR_WORD,DGROUP:STR_WORD,DGROUP:STR_WORD
		dw	DGROUP:STR_WORD,DGROUP:STR_TYPE_DWORD,DGROUP:STR_TYPE_QWORD,DGROUP:STR_TYPE_QWORD
		dw	DGROUP:STR_WORD,DGROUP:STR_WORD,DGROUP:STR_WORD,DGROUP:STR_TYPE_DWORD
		dw	DGROUP:STR_TYPE_DWORD,0,DGROUP:STR_FAR_2,DGROUP:STR_WORD
		dw	DGROUP:STR_WORD,DGROUP:STR_WORD
STR_BYTE	label	byte
		db	'byte',0
STR_WORD	label	byte
		db	'word',0
STR_TYPE_DWORD	label	byte
		db	'dword',0
STR_TYPE_QWORD	label	byte
		db	'qword',0
STR_FAR_2	label	byte
		db	'far',0
STR_SEGMENT	label	byte
		db	9
		db	'segment ',0
STR_PARA	label	byte
		db	'para',0
STR_PUBLIC	label	byte
		db	' public ',0
STR_CRLF_3	label	byte
		db	0Dh,0Ah,0
STR_SEGMENT_VIRTUAL	label	byte
		db	9
		db	'segment'
		db	9
		db	'virtual'
		db	0Dh,0Ah,0
STR_DB_2	label	byte
		db	9,64h,62h,9,0
STR_DUP_0	label	byte
		db	' dup (0)'
		db	0Dh,0Ah,0
STR_DUP		label	byte
		db	' dup (?)'
		db	0Dh,0Ah,0
STR_ASSUME_CS	label	byte
		db	9
		db	'assume'
		db	9
		db	'cs:',0
STR_PROC	label	byte
		db	9
		db	'proc'
		db	9,0
STR_NEAR_2	label	byte
		db	'near',0
STR_LABEL	label	byte
		db	9
		db	'label'
		db	9,0
STR_ENDP	label	byte
		db	9
		db	'endp'
		db	0Dh,0Ah,0
STR_DW_2	label	byte
		db	9,64h,77h,9,0
STR_DD		label	byte
		db	9,64h,64h,9,0
STR_C_5		label	byte
		db	40h,43h,0
STR_LABEL_WORD	label	byte
		db	9
		db	'label'
		db	9
		db	'word'
		db	0Dh,0Ah,0
STR_ENDS	label	byte
		db	9
		db	'ends'
		db	0Dh,0Ah,0
INTRINSIC_TABLE	label	byte
		db	0B4h,56h,0Ch,0,1,0,5,0,0,0,0BCh,56h
		db	5,0,1,0,5,0,0,0,0C4h,56h,0Ch,0
		db	2,0,5,2,0,0,0D1h,56h,2,0,1,0
		db	5,0,0,0,0DDh,56h,0Ch,0,2,0,5,6
		db	0,0,0EAh,56h,6,0,1,0,5,0,0,0
		db	0F6h,56h,0Ch,0,0FFh
		db	15 dup (0)
		db	'__int__',0
		db	'__abs__',0
		db	'__outportb__',0
		db	'__inportb__',0
		db	'__outportw__',0
		db	'__inportw__',0
STR_EMIT	label	byte
		db	'__emit__',0
		db	0
POW10_SMALL	label	byte
		db	1,0,0,0,0Ah,0,0,0,64h,0,0,0
		db	0E8h,3,0,0,10h,27h,0,0,0A0h,86h,1,0
		db	40h,42h,0Fh,0,80h,96h,98h,0
POW10_LARGE	label	byte
		db	5 dup (0)
		db	20h,0BCh,0BEh,19h,40h,0,0,0,4,0BFh,0C9h,1Bh
		db	8Eh,34h,40h,9Eh,0B5h,70h,2Bh,0A8h,0ADh,0C5h,9Dh,69h
		db	40h,0D5h,0A6h,0CFh,0FFh,49h,1Fh,78h,0C2h,0D3h,40h,0E0h
		db	8Ch,0E9h,80h,0C9h,47h,0BAh,93h,0A8h,41h,8Eh,0DEh,0F9h
		db	9Dh,0FBh,0EBh,7Eh,0AAh,51h,43h,0C7h,91h,0Eh,0A6h,0AEh
		db	0A0h,19h,0E3h,0A3h,46h,17h,0Ch,75h,81h,86h,75h,76h
		db	0C9h,48h,4Dh,0E5h,5Dh,3Dh,0C5h,5Dh,3Bh,8Bh,9Eh,92h
		db	5Ah,9Bh,97h,20h,8Ah,2,52h,60h,0C4h,25h,75h
_CTYPE		label	byte
		db	0
CTYPE_BY_CHAR	label	byte
		db	'         !!                     '
		db	1
		db	15 dup (0)
		db	2,2,2,2,2,2,2,2,2,2
		db	7 dup (0)
		db	14h,14h,14h,14h,14h,14h,4,4,4,4,4,4
		db	4,4,4,4,4,4,4,4,4,4,4,4
		db	4,4
		db	6 dup (0)
		db	18h,18h,18h,18h,18h,18h,8,8,8,8,8,8
		db	8,8,8,8,8,8,8,8,8,8,8,8
		db	8,8,0,0,0,0,20h
		db	129 dup (0)
LONG_MIN_DIGITS	label	byte
		db	'2147483648',0
		db	0
SEARCH_PATH_NAME	label	byte
		db	'PATH',0
SEARCH_SEPARATOR	label	byte
		db	2Fh,0,0
_DATA		ends
		end
