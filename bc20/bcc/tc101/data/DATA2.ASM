; Turbo C++ 1.01 TCC.EXE: DGROUP 10A6h-2C3Dh, the data of the overlays after MSGGET.
; Written once from the original by a tool, then kept as source. Far pointers are the
; functions they point at; a word that may be a near pointer to data is still a number.
DGROUP		group	_DATA
		extrn	FOLD_ADD_SIGNED:far
		extrn	FOLD_ADD_UNSIGNED:far
		extrn	FOLD_AND_LONG:far
		extrn	FOLD_DIV_SIGNED:far
		extrn	FOLD_DIV_UNSIGNED:far
		extrn	FOLD_MOD_SIGNED:far
		extrn	FOLD_MOD_UNSIGNED:far
		extrn	FOLD_MUL_SIGNED:far
		extrn	FOLD_MUL_UNSIGNED:far
		extrn	FOLD_OR_LONG:far
		extrn	FOLD_SHIFT_SIGNED:far
		extrn	FOLD_SHIFT_UNSIGNED:far
		extrn	FOLD_SUB_SIGNED:far
		extrn	FOLD_SUB_UNSIGNED:far
		extrn	FOLD_XOR_LONG:far
		extrn	NO_REAL_FOLD:far
		extrn	RTL_LDOUBLE_ADD:far
		extrn	RTL_LDOUBLE_DIV:far
		extrn	RTL_LDOUBLE_MUL:far
		extrn	RTL_LDOUBLE_SUB:far
		extrn	SCAN_EMIT_FAR:far
		extrn	SCAN_EMPTY:far
		public	ARGUMENT_LIST,ARGUMENT_LIST_TAIL,ASM_KEYWORD_TABLE
		public	ASM_STATEMENT_FLAG,ASM_TEXT_COMM,ASM_TEXT_DATA_PREFIX
		public	ASM_TEXT_EQU,ASM_TEXT_EQU_STATIC,ASM_TEXT_EXTERN
		public	ASM_TEXT_FAR_COMMA,ASM_TEXT_NEAR,ASM_TEXT_NEAR_COMMA
		public	ASM_TEXT_PLUS,ASM_TEXT_PUBLIC,ASM_TEXT_WORD_PLUS
		public	BCC_PACK_FLAG,BINARY_PRECEDENCE_BY_TOKEN,BSS_CLASS_OPTION
		public	BSS_GROUP_OPTION,BSS_NAME_OPTION,CHAR_CLASS
		public	CODE_CLASS_OPTION,CODE_GROUP_OPTION,CODE_NAME_OPTION
		public	COMMAND_LINE_TEXT,COMMAND_OPTION_TABLE,COMMENT_NESTED
		public	COMPARE_NEGATE_TABLE,COMPARE_NEGATION_TABLE,COMPILER_MODE
		public	CONFIG_FILE_PATH,CONFIG_FILE_TEXT,DATA_10B6
		public	DATA_10BC,DATA_10C2,DATA_10C8
		public	TOKEN_TEXTS,CPP_KEYWORD_TEXTS,DATA_159E
		public	DATA_15DA,DATA_15E6,DATA_15EE
		public	TOKEN_STAR,DATA_23FF,DATA_2408
		public	DATA_2652,DATA_265B,DATA_2665
		public	DATA_2670,DATA_267C,DATA_2686
		public	DATA_CLASS_OPTION,DATA_GROUP_OPTION,DATA_NAME_OPTION
		public	DEBUG_MORE,DEBUG_NODE_PREFIX,DEBUG_PREFIX
		public	DEBUG_SUFFIX,DEBUG_VERSION_C,DEBUG_VERSION_CPP
		public	DIRECTIVE_TABLE,DISCARD_CHAR_EMIT_FN,DLL_OPTION
		public	DOS_LIBRARIES,DOUBLED_CHAR_TOKEN_TABLE,EMS_PAGE_LIMIT
		public	EOF_BUFFER_TEXT,EXIT_CLASS_TEXT,EXIT_SEGMENT_TEXT
		public	EXT_MEMORY_BANK_SIZE,EXT_MEMORY_BASE,FAR_CLASS_OPTION
		public	FAR_GROUP_OPTION,FAR_NAME_OPTION,FOLD_ADD_SIGNED_FN
		public	FOLD_ADD_UNSIGNED_FN,FOLD_AND_LONG_FN,FOLD_DIV_SIGNED_FN
		public	FOLD_DIV_UNSIGNED_FN,FOLD_MOD_SIGNED_FN,FOLD_MOD_UNSIGNED_FN
		public	FOLD_MUL_SIGNED_FN,FOLD_MUL_UNSIGNED_FN,FOLD_OR_LONG_FN
		public	FOLD_SHIFT_SIGNED_FN,FOLD_SHIFT_UNSIGNED_FN,FOLD_SUB_SIGNED_FN
		public	FOLD_SUB_UNSIGNED_FN,FOLD_XOR_LONG_FN,HUGE_PTR_AHSHIFT_MODE
		public	INCLUDE_OPTION_TEXT_PTR,INIT_CLASS_TEXT,INIT_SEGMENT_TEXT
		public	INTEGRAL_PROMOTION_KIND,KEYWORD_GROUPS,LANGUAGE_MODE
		public	LEX_READ_MODE0_CLASSES,LEX_READ_MODE1_CLASSES,LINKER_SWITCH_FLAGS
		public	LINK_LIBRARY_ARG_SEEN,LINK_OUTPUT_NAME,LITERAL_CHAR_EMIT_PTR
		public	MEMBER_RECORD_SIZE,MEMORY_LIMIT_GIVEN,MIN_FREE_HEAP
		public	MODEL_INFO,MODULE_DEFINITION_FILE,MONTH_ABBREVIATIONS
		public	MULTITHREAD_OPTION,NAME_LIMIT,NEAR_HELPER_CALLS
		public	NO_REAL_FOLD_FN,OBJ_EXTERN_INDEX,OPTIMIZE_ENABLED
		public	OPTION_BLOCK,OPTION_CALLING_CONVENTION,OPTION_COMPILE_VIA_ASM
		public	OPTION_DS_NOT_SS,OPTION_ENUMS_AS_INT,OPTION_ERROR_LIMIT
		public	OPTION_EXPAND_INLINES,OPTION_FAST_FLOAT,OPTION_FLAGS
		public	OPTION_FLOAT_MODE,OPTION_LINE_NUMBERS,OPTION_LINK_OVERLAY
		public	OPTION_MEMORY_MODEL,OPTION_MERGE_STRINGS,OPTION_NO_AUTODEPEND
		public	OPTION_OBJECT_NAME,OPTION_OPTIMIZE_SPEED,OPTION_OUTPUT_DIR
		public	OPTION_OVERLAY_CODE,OPTION_REGISTER_VARS,OPTION_SOURCE_DEBUG
		public	OPTION_STACK_CHECK,OPTION_STANDARD_FRAME,OPTION_SUPPRESS_RELOADS
		public	OPTION_TARGET_CPU,OPTION_UNDERSCORES,OPTION_WARNING_LIMIT
		public	OP_ASSIGN_TOKEN_TABLE,OS2_DLL_EMULATOR,OS2_LIBRARIES
		public	OS2_OPTION,PRAGMA_TABLE,PREDEFINED_1
		public	PRED_NAME_1,PRED_NAME_2,PRED_NAME_3
		public	PRED_NAME_4,PRED_NAME_5,PRED_NAME_6
		public	PREFIX_PRECEDENCE_BY_TOKEN,PSEUDO_REGISTER_TABLE,REAL_ADD_FN
		public	REAL_DIV_FN,REAL_MUL_FN,REAL_SUB_FN
		public	SESSION_PHASE,SINGLE_CHAR_TOKEN_TABLE,SKIP_LINK
		public	STACK_PRECEDENCE_BY_OP,STR_0X0100,STR_0X0296
		public	STR_1,STR_AN_ARITHMETIC_TYPE,STR_AN_INTEGRAL_TYPE
		public	STR_ASM_EXT,STR_A_POINTER_TYPE,STR_A_SCALAR_TYPE
		public	STR_A_SIMPLE_TYPE,STR_A_STANDARD_CONVERSION,STR_BACKSLASH
		public	STR_BLANK_COMMENT_LINE,STR_BSS,STR_BSS_BASE_LABEL
		public	STR_CODE,STR_COLON_COLON,STR_COLON_CRLF
		public	STR_COMMENT_INDENT,STR_CONST,STR_CONST_2
		public	STR_CONST_3,STR_CPP,STR_CPP_EXT
		public	STR_CRLF_ECHO,STR_C_3,STR_C_4
		public	STR_C_EXT,STR_DATA,STR_DEF
		public	STR_DEFINE,STR_DEFINED,STR_DGROUP
		public	STR_DOSCALLS_LIB,STR_DOT_DOT_DOT,STR_DOUBLE_QUOTE
		public	STR_D_CDECL,STR_D_COMPACT,STR_D_FASTCALL
		public	STR_D_HUGE,STR_D_LARGE,STR_D_MEDIUM
		public	STR_D_PASCAL,STR_D_SMALL,STR_D_TINY
		public	STR_E,STR_EMPTY_3,STR_EMPTY_MACRO_VALUE
		public	STR_EMU2DLL_LIB,STR_EMU2STUB_LIB,STR_EMU2_LIB
		public	STR_EMU_LIB,STR_ENUM,STR_ENUM_2
		public	STR_FAR,STR_FAR_DATA,STR_FP87_LIB
		public	STR_FRIEND_3,STR_IF_2,STR_INCLUDE_GIVEN_MARK
		public	STR_LIB_EXT,STR_LINE,STR_LPAREN_RPAREN
		public	STR_MISSING_FUNCTION,STR_ML,STR_NEAR
		public	STR_NEWLINE_INPUT,STR_O,STR_OBJ_2
		public	STR_OPERATOR_3,STR_OPERATOR_4,STR_OVERLAY_LIB
		public	STR_O_3,STR_O_PLUS,STR_PASCAL_2
		public	STR_PLUS_CRLF,STR_PLUS_O,STR_PLUS_O_MINUS
		public	STR_PRAGMA,STR_PRAGMA_DIRECTIVE,STR_R
		public	STR_SLASH_2,STR_SPACE_COMMA,STR_SPACE_SLASH
		public	STR_SPACE_SPACE_SEMI,STR_STAR_RPAREN,STR_STRUCT
		public	STR_SUBSCRIPTING,STR_TEXT_2,STR_TLINK_EXE
		public	STR_TURBOC_LN,STR_TURBOC_LN_2,STR_TURBOFLOAT
		public	STR_TYPE_CONVERSION,STR_UNION,STR_VIRTUAL_3
		public	STR_VOID,STR_VOLATILE,STR_VOLATILE_2
		public	STR_VOLATILE_3,STR_X5F_2,STR_XFB
		public	STR_Y,STR_ZI,STR__
		public	STR__FAR,STR__TEXT,STR___CDECL__
		public	STR___DLL__,STR___FASTCALL__,STR___MSDOS__
		public	STR___MULTI_THREAD__,STR___OS2__,STR___OVERLAY__
		public	STR___PASCAL__,STR___SINGLE_THREAD__,STR___TCPLUSPLUS__
		public	STR___TURBOC__,SYMBOL_RECORD_SIZE,TASM_PROGRAM_NAME
		public	TOKEN_OPERATOR_CODE,TOKEN_START_FLAGS,TYPE_RECORD_SIZE
		public	UNSIGNED_CHAR,VTABLE_MODE
; near functions of driver/OPTIONS.C and preproc/PREPROC.C: tools/tcc101.py takes their offsets from the objects
		extrn	ADD_NAME_LIST_OPTION:abs,BCC_PARSE_LINE:abs
		extrn	BCC_PARSE_MACRO:abs,BCC_SET_OPTION_INCLUDE:abs
		extrn	BCC_SET_OPTION_LIBRARY_PATH:abs,CHECK_NAME_CONTEXT:abs
		extrn	DEFINE_MACROS_OPTION:abs,DIRECTIVE_INCLUDE:abs
		extrn	HANDLE_EMS_OPTION:abs,HANDLE_EXT_MEMORY_OPTION:abs
		extrn	HANDLE_FLAG_OPTION:abs,HANDLE_NEGATED_FLAG_OPTION:abs
		extrn	HANDLE_SUBTABLE_OPTION:abs,HANDLE_WARNING_OPTION:abs
		extrn	IGNORE_OPTION:abs,KEEP_OPTION_VALUE:abs
		extrn	PARSE_CONDITIONAL:abs,PARSE_ELIF:abs
		extrn	PARSE_ELSE:abs,PARSE_ENDIF:abs
		extrn	PARSE_ERROR_DIRECTIVE:abs,PARSE_IFDEF_DIRECTIVE:abs
		extrn	PARSE_IFNDEF_DIRECTIVE:abs,PARSE_PRAGMA:abs
		extrn	PARSE_UNDEF:abs,PRAGMA_ARGSUSED:abs
		extrn	PRAGMA_CODESEG:abs,PRAGMA_EXIT:abs
		extrn	PRAGMA_NORETVAL:abs,PRAGMA_OPTION:abs
		extrn	PRAGMA_SAVEREGS:abs,PRAGMA_STARTUP:abs
		extrn	PRAGMA_WARN:abs,SET_BYTE_NUMBER_OPTION:abs
		extrn	SET_LINKER_SWITCHES_OPTION:abs,SET_OPTION_VALUE:abs
		extrn	SET_STRING_OPTION:abs,UNDEFINE_MACRO_OPTION:abs
; The options of the command line, and after them what may follow the letters that have a table of their own (OPTIONS.C). An option: its letter,
; or 0 for none; where it is allowed: 0 command line only, 1 also in #pragma option before any declaration, 2 also between functions; the
; function, its variable or table, and its value. The IDE sets directories, the linker and the assembler in its menus.
option		macro	letter,level,handler,variable,value
		db	letter,level
		dw	handler
		dw	variable
		dw	value
		endm
lastOption	macro
		db	8 dup (0)
		endm
ifdef	IDE
WORD_PAD	equ	0			; the IDE's records are not word-aligned
else
WORD_PAD	equ	1
endif
; a directive of the preprocessor: its name, number and function
directive	macro	name,number,function
		dw	name
		db	number
ifndef	IDE
		db	0
endif
		dw	function
		endm
; a register's name for C: the text, the number in an instruction, the type, the register class and the number of the code generator
pseudoRegister	macro	name,number,type,class,code
		dw	name,number
		db	type,class,code
ifndef	IDE
		db	0
endif
		endm
_DATA		segment byte public 'DATA'
		dd	DGROUP:DATA_10B6
		dd	DGROUP:DATA_10BC
		dd	DGROUP:DATA_10C2
		dd	DGROUP:DATA_10C8
DATA_10B6	label	byte
		db	' _es ',0
DATA_10BC	label	byte
		db	' _cs ',0
DATA_10C2	label	byte
		db	' _ss ',0
DATA_10C8	label	byte
		db	' _ds ',0
STR_VOID	label	byte
		db	'void',0
STR_DOT_DOT_DOT	label	byte
		db	'...',0
STR_CONST	label	byte
		db	'const ',0
STR_VOLATILE	label	byte
		db	'volatile ',0
STR_ENUM	label	byte
		db	'enum ',0
STR_ENUM_2	label	byte
		db	'enum',0
STR_FAR		label	byte
		db	' far ',0
STR_NEAR	label	byte
		db	' near ',0
STR_COLON_COLON	label	byte
		db	3Ah,3Ah,0
STR_STAR_RPAREN	label	byte
		db	2Ah,29h,0
STR_CONST_2	label	byte
		db	' const ',0
STR_VOLATILE_2	label	byte
		db	' volatile ',0
STR_STRUCT	label	byte
		db	'struct',0
STR_UNION	label	byte
		db	'union',0
STR_OPERATOR_3	label	byte
		db	'operator ',0
STR_LPAREN_RPAREN	label	byte
		db	28h,29h,0
STR_CONST_3	label	byte
		db	' const',0
STR_VOLATILE_3	label	byte
		db	' volatile',0
STR_OPERATOR_4	label	byte
		db	'operator=',0
STR_AN_INTEGRAL_TYPE	label	byte
		db	'an integral type',0
STR_A_POINTER_TYPE	label	byte
		db	'a pointer type',0
STR_A_SCALAR_TYPE	label	byte
		db	'a scalar type',0
STR_AN_ARITHMETIC_TYPE	label	byte
		db	'an arithmetic type',0
STR_A_SIMPLE_TYPE	label	byte
		db	'a simple type',0
STR_C_3		label	byte
		db	'C++',0
STR_C_4		label	byte
		db	43h,0
STR_PASCAL_2	label	byte
		db	'Pascal',0
STR_TYPE_CONVERSION	label	byte
		db	'type conversion',0
BINARY_PRECEDENCE_BY_TOKEN	label	byte
		db	7Eh,4,78h,6
		db	'x~~~(~~&&&&&&&&&&&'
		db	12h,12h,10h,10h,10h,1Ah,1Eh,1Ch,14h,14h
		db	'$*" '
		db	18h,18h,16h,16h,16h,16h,7Eh,7Eh,0Ah,0Ah,0Ah,6
		db	6
		db	'~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~'
		db	0Ah,0Eh,7Eh,0Eh,7Eh,7Eh,0Ah,7Eh,7Eh,0Ah
		db	'~~~~~~~~~~~~~~~~~~~~~'
STACK_PRECEDENCE_BY_OP	label	byte
		db	7Fh,7Ch,1,7Ah,1,7Fh,7Fh,7Fh,28h,7Fh,7Fh,27h
		db	27h,27h,27h,27h,27h,27h,27h,27h,27h,27h,12h,12h
		db	10h,10h,10h,1Ah,1Eh,1Ch,14h,14h
		db	'+*" '
		db	18h,18h,16h,16h,16h,16h,0Bh,0Bh,0Bh,0Bh,0Bh,6
		db	6,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh
		db	7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh
		db	7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh
		db	7Fh,7Fh,7Fh,7Fh,7Fh,5,5,0Bh,0Bh,0Bh,0Bh,1
		db	7Ah,0Bh,7Fh,0Bh,0Eh,7Fh,0Eh,7Fh,7Fh,0Bh,7Fh,7Fh
		db	0Ah,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh,7Fh
		db	7Fh,7Fh,7Fh,7Fh,7Fh
		db	'~~~~'
		db	7Fh
PREFIX_PRECEDENCE_BY_TOKEN	label	byte
		db	'~||||~~~|~~|||||||||||'
		db	0Ah,0Ah,0Ah,7Ch,7Ch,0Ah
		db	'||||||||||||||'
		db	0Ah,0Ah,0Ah,0Ah,0Ah
		db	'||~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~||'
		db	0Ah,0Ah,0Ah,0Ah
		db	'|||~~|~|~~'
		db	0Ah,7Eh,7Eh,0Ah
		db	'~~~~~~~~~~~~~~~~~~~~~'
STR_SUBSCRIPTING	label	byte
		db	'Subscripting',0
STR_FRIEND_3	label	byte
		db	'friend',0
STR_VIRTUAL_3	label	byte
		db	'virtual',0
TOKEN_OPERATOR_CODE	label	byte
		db	0,36h,0,3Ah,0,47h,0,0,2Ah,7,0,12h
		db	13h,14h,15h,16h,17h,1Ah,1Bh,1Ch,18h,19h,8,9
		db	0Ah,0Bh,0Ch,0Fh,10h,11h,0Dh,0Eh
		db	'%&('
		db	27h,1Dh,1Eh,20h,1Fh
		db	'"!0/D?@;='
		db	1,2,3
		db	43 dup (0)
		db	46h,0,0
COMPARE_NEGATION_TABLE	label	byte
		db	0,0,3Ch,0,3Eh,0,0,43h,0,45h,41h
		db	21 dup (0)
STR_IF_2	label	byte
		db	49h,66h,0,0
STR_A_STANDARD_CONVERSION	label	byte
		db	'a standard conversion',0
COMPARE_NEGATE_TABLE	label	byte
		db	1Eh,0,1Dh,0,22h,0,21h,0,20h,0,1Fh,0
FOLD_ADD_SIGNED_FN	label	byte
		dd	FOLD_ADD_SIGNED
FOLD_ADD_UNSIGNED_FN	label	byte
		dd	FOLD_ADD_UNSIGNED
FOLD_SUB_SIGNED_FN	label	byte
		dd	FOLD_SUB_SIGNED
FOLD_SUB_UNSIGNED_FN	label	byte
		dd	FOLD_SUB_UNSIGNED
FOLD_MUL_SIGNED_FN	label	byte
		dd	FOLD_MUL_SIGNED
FOLD_MUL_UNSIGNED_FN	label	byte
		dd	FOLD_MUL_UNSIGNED
FOLD_DIV_SIGNED_FN	label	byte
		dd	FOLD_DIV_SIGNED
FOLD_DIV_UNSIGNED_FN	label	byte
		dd	FOLD_DIV_UNSIGNED
FOLD_MOD_SIGNED_FN	label	byte
		dd	FOLD_MOD_SIGNED
FOLD_MOD_UNSIGNED_FN	label	byte
		dd	FOLD_MOD_UNSIGNED
FOLD_AND_LONG_FN	label	byte
		dd	FOLD_AND_LONG
FOLD_OR_LONG_FN	label	byte
		dd	FOLD_OR_LONG
FOLD_XOR_LONG_FN	label	byte
		dd	FOLD_XOR_LONG
FOLD_SHIFT_SIGNED_FN	label	byte
		dd	FOLD_SHIFT_SIGNED
FOLD_SHIFT_UNSIGNED_FN	label	byte
		dd	FOLD_SHIFT_UNSIGNED
REAL_MUL_FN	label	byte
		dd	RTL_LDOUBLE_MUL
REAL_DIV_FN	label	byte
		dd	RTL_LDOUBLE_DIV
REAL_ADD_FN	label	byte
		dd	RTL_LDOUBLE_ADD
REAL_SUB_FN	label	byte
		dd	RTL_LDOUBLE_SUB
NO_REAL_FOLD_FN	label	byte
		dd	NO_REAL_FOLD
TYPE_RECORD_SIZE	label	byte
		db	20h+2*WORD_PAD,20h+2*WORD_PAD,6,8,6,8
		db	6,8,6,8,6,8
		db	6,8,6,8,6,8
		db	6,8,6,8,6,8
		db	6,8,0Eh+2*WORD_PAD,0Eh+2*WORD_PAD,0Eh+2*WORD_PAD,0Eh+2*WORD_PAD
		db	0Eh+2*WORD_PAD,0Eh+2*WORD_PAD,0Eh+2*WORD_PAD,0Eh+2*WORD_PAD,0Eh,10h
		db	0Eh,0Eh,10h,20h+2*WORD_PAD,10h,20h+2*WORD_PAD
		db	10h,10h
MEMBER_RECORD_SIZE	label	byte
		db	0Ch,0Ch,8,8
SYMBOL_RECORD_SIZE	label	byte
		db	16h,16h,0Ch,0Ch,0Ch,0Ch,0Ch,0Ch,12h,12h,0Ah,0Ah
		db	0Ch,16h,0Eh,16h,0Ch,0Ch
SESSION_PHASE	label	byte
		db	0,0
		db	'$*$*$*'
		db	0Ch,8Ch,9,2
		db	'TURBOC',0
		db	0
; for the messages that name a token: its number and its text
TOKEN_TEXTS	label	byte
		dw	1,DGROUP:TOKEN_PARENTHESES	; ()
		dw	2,DGROUP:TOKEN_PARENTHESES+1	; )
		dw	3,DGROUP:TOKEN_BRACKETS	; []
		dw	4,DGROUP:TOKEN_BRACKETS+1	; ]
		dw	5,DGROUP:TOKEN_OPEN_BRACE	; {
		dw	6,DGROUP:TOKEN_CLOSE_BRACE	; }
		dw	7,DGROUP:TOKEN_SEMICOLON	; ;
		dw	8,DGROUP:TOKEN_COMMA	; ,
		dw	9,DGROUP:TOKEN_ELLIPSIS	; ...
		dw	11,DGROUP:TOKEN_ASSIGN	; =
		dw	12,DGROUP:TOKEN_ADD_ASSIGN	; +=
		dw	13,DGROUP:TOKEN_SUBTRACT_ASSIGN	; -=
		dw	14,DGROUP:TOKEN_MULTIPLY_ASSIGN	; *=
		dw	15,DGROUP:TOKEN_DIVIDE_ASSIGN	; /=
		dw	16,DGROUP:TOKEN_MODULO_ASSIGN	; %=
		dw	17,DGROUP:TOKEN_AND_ASSIGN	; &=
		dw	18,DGROUP:TOKEN_OR_ASSIGN	; |=
		dw	19,DGROUP:TOKEN_XOR_ASSIGN	; ^=
		dw	20,DGROUP:TOKEN_SHIFT_LEFT_ASSIGN	; <<=
		dw	21,DGROUP:TOKEN_SHIFT_RIGHT_ASSIGN	; >>=
		dw	22,DGROUP:TOKEN_PLUS	; +
		dw	23,DGROUP:TOKEN_MINUS	; -
		dw	24,DGROUP:TOKEN_STAR	; *
		dw	25,DGROUP:TOKEN_SLASH	; /
		dw	26,DGROUP:TOKEN_PERCENT	; %
		dw	27,DGROUP:TOKEN_AMPERSAND	; &
		dw	28,DGROUP:TOKEN_BAR	; |
		dw	29,DGROUP:TOKEN_CARET	; ^
		dw	30,DGROUP:TOKEN_SHIFT_LEFT	; <<
		dw	31,DGROUP:TOKEN_SHIFT_RIGHT	; >>
		dw	32,DGROUP:TOKEN_QUESTION	; ?
		dw	33,DGROUP:TOKEN_COLON	; :
		dw	34,DGROUP:TOKEN_LOGICAL_OR	; ||
		dw	35,DGROUP:TOKEN_LOGICAL_AND	; &&
		dw	36,DGROUP:TOKEN_EQUAL	; ==
		dw	37,DGROUP:TOKEN_NOT_EQUAL	; !=
		dw	38,DGROUP:TOKEN_SHIFT_LEFT+1	; <
		dw	39,DGROUP:TOKEN_SHIFT_RIGHT+1	; >
		dw	40,DGROUP:TOKEN_SHIFT_LEFT_ASSIGN+1	; <=
		dw	41,DGROUP:TOKEN_SHIFT_RIGHT_ASSIGN+1	; >=
		dw	42,DGROUP:TOKEN_NOT	; !
		dw	43,DGROUP:TOKEN_TILDE	; ~
		dw	45,DGROUP:TOKEN_INCREMENT	; ++
		dw	46,DGROUP:TOKEN_DECREMENT	; --
		dw	47,DGROUP:TOKEN_ELLIPSIS+2	; .
		dw	48,DGROUP:TOKEN_ARROW	; ->
		dw	100,DGROUP:TOKEN_DOT_STAR	; .*
		dw	102,DGROUP:TOKEN_ARROW_STAR	; ->*
		dw	103,DGROUP:TOKEN_SCOPE	; ::
CPP_KEYWORD_TEXTS	label	byte
		dw	104,DGROUP:TOKEN_CLASS	; class
		dw	105,DGROUP:TOKEN_DELETE	; delete
		dw	106,DGROUP:TOKEN_FRIEND	; friend
		dw	107,DGROUP:TOKEN_INLINE	; inline
		dw	108,DGROUP:TOKEN_NEW	; new
		dw	109,DGROUP:TOKEN_OPERATOR	; operator
		dw	110,DGROUP:TOKEN_OVERLOAD	; overload
		dw	111,DGROUP:TOKEN_PRIVATE	; private
		dw	112,DGROUP:TOKEN_PROTECTED	; protected
		dw	113,DGROUP:TOKEN_PUBLIC	; public
		dw	114,DGROUP:TOKEN_THIS	; this
		dw	115,DGROUP:TOKEN_VIRTUAL	; virtual
DATA_159E	label	byte
		db	51h,0,0E4h,1Bh,52h,0,0E8h,1Bh,53h,0,0ECh,1Bh
		db	55h,0,0F0h,1Bh,54h,0,0F5h,1Bh,57h,0,0F9h,1Bh
		db	48h,0,0FDh,1Bh,4Eh,0,3,1Ch,50h,0,0Bh,1Ch
		db	56h,0,0Fh,1Ch,46h,0,14h,1Ch,4Ch,0,1Eh,1Ch
		db	4Fh,0,26h,1Ch,47h,0,2Bh,1Ch,4Dh,0,32h,1Ch
DATA_15DA	label	byte
		db	4Ah,0,3Ch,1Ch,3Eh,0,42h,1Ch,4Bh,0,49h,1Ch
DATA_15E6	label	byte
		db	44h,0,52h,1Ch,45h,0,57h,1Ch
DATA_15EE	label	byte
		db	39h,0,5Ch,1Ch,60h,0,61h,1Ch,63h,0,67h,1Ch
		db	3Ah,0,6Ch,1Ch,61h,0,71h,1Ch,62h,0,7Ah,1Ch
		db	5Dh,0,82h,1Ch,41h,0,85h,1Ch,5Ah,0,8Ch,1Ch
		db	36h,0,91h,1Ch,40h,0,98h,1Ch,5Bh,0,9Eh,1Ch
		db	58h,0,0A2h,1Ch,59h,0,0A7h,1Ch,3Ch,0,0AAh,1Ch
		db	3Fh,0,0AEh,1Ch,38h,0,0B3h,1Ch,5Fh,0,0BCh,1Ch
		db	3Bh,0,0C3h,1Ch,2Ch,0,0C9h,1Ch,35h,0,0D0h,1Ch
		db	42h,0,0D7h,1Ch,5Eh,0,0DEh,1Ch,37h,0,0E5h,1Ch
		db	43h,0,0EDh,1Ch,3Dh,0,0F3h,1Ch,5Ch,0,0FCh,1Ch
KEYWORD_GROUPS	label	byte
		dd	DGROUP:DATA_159E
		db	0Fh,0
		dd	DGROUP:DATA_15DA
		db	3,0
		dd	DGROUP:DATA_15E6
		db	2,0
		dd	DGROUP:DATA_15EE
		db	1Bh,0
		dd	DGROUP:TOKEN_TEXTS
		db	31h,0
		dd	DGROUP:CPP_KEYWORD_TEXTS
		db	0Ch,0
OPTION_BLOCK	label	byte
		db	0
OPTION_MEMORY_MODEL	label	byte
		db	1
OPTION_TARGET_CPU	label	byte
		db	0
NEAR_HELPER_CALLS	label	byte
		db	0
BCC_PACK_FLAG	label	byte
		db	0
OPTION_FLOAT_MODE	label	byte
		db	1
OPTION_FAST_FLOAT	label	byte
		db	1
LANGUAGE_MODE	label	byte
		db	0
UNSIGNED_CHAR	label	byte
		db	0
COMMENT_NESTED	label	byte
		db	0,1
OPTION_ERROR_LIMIT	label	byte
		db	19h
OPTION_WARNING_LIMIT	label	byte
		db	64h
NAME_LIMIT	label	byte
		db	20h
SKIP_LINK	label	byte
		db	0,0
OPTION_NO_AUTODEPEND	label	byte
		db	0
OPTION_STACK_CHECK	label	byte
		db	0
OPTION_SOURCE_DEBUG	label	byte
ifdef	IDE
		db	1
else
		db	0
endif
OPTION_LINE_NUMBERS	label	byte
		db	0
OPTION_OPTIMIZE_SPEED	label	byte
		db	0
OPTIMIZE_ENABLED	label	byte
		db	0
OPTION_SUPPRESS_RELOADS	label	byte
		db	0
OPTION_CALLING_CONVENTION	label	byte
		db	0
OPTION_STANDARD_FRAME	label	byte
		db	1
OPTION_REGISTER_VARS	label	byte
		db	1
OPTION_MERGE_STRINGS	label	byte
		db	0
OPTION_OVERLAY_CODE	label	byte
		db	0
ifndef	IDE
OS2_OPTION	label	byte
		db	0
MULTITHREAD_OPTION	label	byte
		db	0
DLL_OPTION	label	byte
		db	0
OS2_DLL_EMULATOR	label	byte
		db	0
MODULE_DEFINITION_FILE	label	byte
		db	0,0,0,0
endif
HUGE_PTR_AHSHIFT_MODE	label	byte
		db	0
OPTION_DS_NOT_SS	label	byte
		db	0
COMPILER_MODE	label	byte
		db	0
OPTION_COMPILE_VIA_ASM	label	byte
		db	0
OPTION_UNDERSCORES	label	byte
		db	1,0,0,0
CODE_NAME_OPTION	label	byte
ifdef	IDE
		dd	DGROUP:CODESEGMENTNAME
else
		dd	DGROUP:TOKEN_STAR
endif
CODE_GROUP_OPTION	label	byte
ifdef	IDE
		dd	DGROUP:CODEGROUPNAME
else
		dd	DGROUP:TOKEN_STAR
endif
CODE_CLASS_OPTION	label	byte
ifdef	IDE
		dd	DGROUP:CODECLASSNAME
else
		dd	DGROUP:TOKEN_STAR
endif
DATA_NAME_OPTION	label	byte
ifdef	IDE
		dd	DGROUP:DATASEGMENTNAME
else
		dd	DGROUP:TOKEN_STAR
endif
DATA_GROUP_OPTION	label	byte
ifdef	IDE
		dd	DGROUP:DATAGROUPNAME
else
		dd	DGROUP:TOKEN_STAR
endif
DATA_CLASS_OPTION	label	byte
ifdef	IDE
		dd	DGROUP:DATACLASSNAME
else
		dd	DGROUP:TOKEN_STAR
endif
BSS_NAME_OPTION	label	byte
ifdef	IDE
		dd	DGROUP:BSSSEGMENTNAME
else
		dd	DGROUP:TOKEN_STAR
endif
BSS_GROUP_OPTION	label	byte
ifdef	IDE
		dd	DGROUP:BSSGROUPNAME
else
		dd	DGROUP:TOKEN_STAR
endif
BSS_CLASS_OPTION	label	byte
ifdef	IDE
		dd	DGROUP:BSSCLASSNAME
else
		dd	DGROUP:TOKEN_STAR
endif
FAR_NAME_OPTION	label	byte
		dd	DGROUP:TOKEN_STAR
FAR_GROUP_OPTION	label	byte
		dd	DGROUP:TOKEN_STAR
FAR_CLASS_OPTION	label	byte
		dd	DGROUP:TOKEN_STAR
OPTION_OUTPUT_DIR	label	byte
ifdef	IDE
		dd	DGROUP:OUTPUTDIRECTORY
else
		dd	DGROUP:STR_EMPTY_MACRO_VALUE
endif
OPTION_OBJECT_NAME	label	byte
		db	0,0,0,0
ifdef	IDE
		dd	DGROUP:LIBRARYDIRECTORIES
else
		dd	DGROUP:STR_EMPTY_MACRO_VALUE
endif
INCLUDE_OPTION_TEXT_PTR	label	byte
ifdef	IDE
		dd	DGROUP:INCLUDEDIRECTORIES
else
		dd	DGROUP:STR_EMPTY_MACRO_VALUE
endif
ifdef	IDE
IDE_DEFINES	label	byte
		dd	DGROUP:DEFINESTEXT
else
		db	0,0,0,0
endif
LINK_OUTPUT_NAME	label	byte
		db	0,0,0,0
OPTION_FLAGS	label	byte
		db	0
VTABLE_MODE	label	byte
		db	3
OPTION_ENUMS_AS_INT	label	byte
		db	1,0
ifdef	IDE
IDE_EXTRA_OPTIONS	label	byte
		db	0,0,0,0
else
EMS_PAGE_LIMIT	label	byte
		db	0,0
EXT_MEMORY_BASE	label	byte
		db	0FFh,0FFh,0FFh,0FFh
EXT_MEMORY_BANK_SIZE	label	byte
		db	0,0,0,0
endif
OPTION_LINK_OVERLAY	label	byte
INOVERLAY	label	byte
		db	0
OPTION_EXPAND_INLINES	label	byte
ifdef	IDE
		db	0
else
		db	1
endif
MEMORY_LIMIT_GIVEN	label	byte
		db	1
ifndef	IDE
		db	0
endif
COMMAND_OPTION_TABLE	label	byte
		option	'A',2,HANDLE_SUBTABLE_OPTION,DGROUP:languageOptions,0
		option	'f',2,HANDLE_SUBTABLE_OPTION,DGROUP:floatOptions,0
		option	'm',1,HANDLE_SUBTABLE_OPTION,DGROUP:modelOptions,0
		option	'r',2,HANDLE_SUBTABLE_OPTION,DGROUP:registerOptions,0
		option	'z',2,HANDLE_SUBTABLE_OPTION,DGROUP:segmentOptions,0
		option	'1',2,HANDLE_FLAG_OPTION,DGROUP:OPTION_TARGET_CPU,0
		option	'2',2,SET_OPTION_VALUE,DGROUP:OPTION_TARGET_CPU,2
		option	'C',2,HANDLE_FLAG_OPTION,DGROUP:COMMENT_NESTED,0
		option	'G',2,HANDLE_FLAG_OPTION,DGROUP:OPTION_OPTIMIZE_SPEED,0
		option	'K',2,HANDLE_FLAG_OPTION,DGROUP:UNSIGNED_CHAR,0
		option	'N',2,HANDLE_FLAG_OPTION,DGROUP:OPTION_STACK_CHECK,0
		option	'O',2,HANDLE_SUBTABLE_OPTION,DGROUP:optimizeOptions,0
		option	'Z',2,HANDLE_FLAG_OPTION,DGROUP:OPTION_SUPPRESS_RELOADS,0
		option	'a',2,HANDLE_FLAG_OPTION,DGROUP:BCC_PACK_FLAG,0
		option	'b',2,HANDLE_FLAG_OPTION,DGROUP:OPTION_ENUMS_AS_INT,0
		option	'd',2,HANDLE_FLAG_OPTION,DGROUP:OPTION_MERGE_STRINGS,0
		option	'k',2,HANDLE_FLAG_OPTION,DGROUP:OPTION_STANDARD_FRAME,0
		option	'p',2,HANDLE_SUBTABLE_OPTION,DGROUP:callOptions,0
		option	'u',1,HANDLE_FLAG_OPTION,DGROUP:OPTION_UNDERSCORES,0
		option	'v',2,HANDLE_SUBTABLE_OPTION,DGROUP:debugOptions,0
		option	'y',2,HANDLE_FLAG_OPTION,DGROUP:OPTION_LINE_NUMBERS,0
		option	'n',1,SET_STRING_OPTION,DGROUP:OPTION_OUTPUT_DIR,0
		option	'o',1,SET_STRING_OPTION,DGROUP:OPTION_OBJECT_NAME,0
		option	'g',2,SET_BYTE_NUMBER_OPTION,DGROUP:OPTION_WARNING_LIMIT,255
		option	'i',1,SET_BYTE_NUMBER_OPTION,DGROUP:NAME_LIMIT,32
		option	'j',2,SET_BYTE_NUMBER_OPTION,DGROUP:OPTION_ERROR_LIMIT,255
		option	'w',2,HANDLE_WARNING_OPTION,0,0
		option	'Y',1,HANDLE_SUBTABLE_OPTION,DGROUP:overlayOptions,0
		option	'B',0,HANDLE_FLAG_OPTION,DGROUP:OPTION_COMPILE_VIA_ASM,0
		option	'S',0,HANDLE_FLAG_OPTION,DGROUP:COMPILER_MODE,0
ifndef	IDE
		option	'y',0,HANDLE_FLAG_OPTION,DGROUP:LINKER_SWITCH_FLAGS+11,0
		option	'E',0,SET_STRING_OPTION,DGROUP:TASM_PROGRAM_NAME,0
		option	'M',0,HANDLE_FLAG_OPTION,DGROUP:SKIP_LINK+1,1
		option	'M',0,HANDLE_FLAG_OPTION,DGROUP:LINKER_SWITCH_FLAGS+12,0
		option	'M',0,HANDLE_NEGATED_FLAG_OPTION,DGROUP:LINKER_SWITCH_FLAGS+23,0
		option	'c',0,HANDLE_FLAG_OPTION,DGROUP:SKIP_LINK,0
		option	'e',0,SET_STRING_OPTION,DGROUP:LINK_OUTPUT_NAME,0
		option	'D',0,DEFINE_MACROS_OPTION,0,0
		option	'I',0,BCC_SET_OPTION_INCLUDE,0,0
		option	'L',0,BCC_SET_OPTION_LIBRARY_PATH,0,0
		option	'U',0,UNDEFINE_MACRO_OPTION,0,0
		option	'l',0,SET_LINKER_SWITCHES_OPTION,0,0
endif
		option	'T',0,ADD_NAME_LIST_OPTION,0,0
ifdef	IDE
		option	'D',1,DEFINE_MACROS_OPTION,0,0
		option	'U',1,UNDEFINE_MACRO_OPTION,0,0
endif
		option	'P',0,HANDLE_FLAG_OPTION,DGROUP:OPTION_FLAGS,0
		option	'X',0,HANDLE_FLAG_OPTION,DGROUP:OPTION_NO_AUTODEPEND,0
		option	'V',0,HANDLE_SUBTABLE_OPTION,DGROUP:virtualTableOptions,0
ifndef	IDE
		option	'Q',0,HANDLE_SUBTABLE_OPTION,DGROUP:memoryOptions,0
endif
		lastOption
callOptions	label	byte			; -p
		option	0,2,SET_OPTION_VALUE,DGROUP:OPTION_CALLING_CONVENTION,1
		option	'-',2,SET_OPTION_VALUE,DGROUP:OPTION_CALLING_CONVENTION,0
		lastOption
overlayOptions	label	byte			; -Y
		option	0,1,SET_OPTION_VALUE,DGROUP:OPTION_OVERLAY_CODE,1
		option	'-',1,SET_OPTION_VALUE,DGROUP:OPTION_OVERLAY_CODE,0
		option	'f',1,SET_OPTION_VALUE,DGROUP:OPTION_OVERLAY_CODE,1
		option	'n',1,SET_OPTION_VALUE,DGROUP:OPTION_OVERLAY_CODE,2
		option	'o',1,HANDLE_FLAG_OPTION,DGROUP:OPTION_LINK_OVERLAY,0
		lastOption
languageOptions	label	byte			; -A
		option	0,2,SET_OPTION_VALUE,DGROUP:LANGUAGE_MODE,1
		option	'+',2,SET_OPTION_VALUE,DGROUP:LANGUAGE_MODE,1
		option	'K',2,SET_OPTION_VALUE,DGROUP:LANGUAGE_MODE,3
		option	'T',2,SET_OPTION_VALUE,DGROUP:LANGUAGE_MODE,0
		option	'U',2,SET_OPTION_VALUE,DGROUP:LANGUAGE_MODE,2
		option	'-',2,SET_OPTION_VALUE,DGROUP:LANGUAGE_MODE,0
		option	'.',2,KEEP_OPTION_VALUE,DGROUP:LANGUAGE_MODE,0
		lastOption
floatOptions	label	byte			; -f
		option	0,1,SET_OPTION_VALUE,DGROUP:OPTION_FLOAT_MODE,1
		option	'+',1,SET_OPTION_VALUE,DGROUP:OPTION_FLOAT_MODE,1
		option	'2',1,SET_OPTION_VALUE,DGROUP:OPTION_FLOAT_MODE,3
		option	'8',1,SET_OPTION_VALUE,DGROUP:OPTION_FLOAT_MODE,2
		option	'-',1,SET_OPTION_VALUE,DGROUP:OPTION_FLOAT_MODE,0
		option	'.',1,KEEP_OPTION_VALUE,DGROUP:OPTION_FLOAT_MODE,0
		option	'f',2,HANDLE_FLAG_OPTION,DGROUP:OPTION_FAST_FLOAT,0
		lastOption
optimizeOptions	label	byte			; -O
		option	0,2,SET_OPTION_VALUE,DGROUP:OPTIMIZE_ENABLED,1
		option	'0',2,SET_OPTION_VALUE,DGROUP:OPTIMIZE_ENABLED,0
		option	'1',2,SET_OPTION_VALUE,DGROUP:OPTIMIZE_ENABLED,1
		option	'2',2,SET_OPTION_VALUE,DGROUP:OPTIMIZE_ENABLED,2
		option	'-',2,SET_OPTION_VALUE,DGROUP:OPTIMIZE_ENABLED,0
		option	'.',2,KEEP_OPTION_VALUE,DGROUP:OPTIMIZE_ENABLED,0
		lastOption
modelOptions	label	byte			; -m
		option	'c',1,SET_OPTION_VALUE,DGROUP:OPTION_MEMORY_MODEL,3
		option	'h',1,SET_OPTION_VALUE,DGROUP:OPTION_MEMORY_MODEL,5
		option	'l',1,SET_OPTION_VALUE,DGROUP:OPTION_MEMORY_MODEL,4
		option	'm',1,SET_OPTION_VALUE,DGROUP:OPTION_MEMORY_MODEL,2
		option	's',1,SET_OPTION_VALUE,DGROUP:OPTION_MEMORY_MODEL,1
		option	't',1,SET_OPTION_VALUE,DGROUP:OPTION_MEMORY_MODEL,0
		option	'm',1,HANDLE_SUBTABLE_OPTION,DGROUP:stackOptions,0
		option	's',1,HANDLE_SUBTABLE_OPTION,DGROUP:stackOptions,0
		option	't',1,HANDLE_SUBTABLE_OPTION,DGROUP:stackOptions,0
		lastOption
stackOptions	label	byte			; -ms and so on: is SS equal to DS?
		option	0,1,IGNORE_OPTION,0,0
		option	'!',1,HANDLE_FLAG_OPTION,DGROUP:OPTION_DS_NOT_SS,0
		lastOption
registerOptions	label	byte			; -r
		option	'd',2,SET_OPTION_VALUE,DGROUP:OPTION_REGISTER_VARS,2
		option	'-',2,SET_OPTION_VALUE,DGROUP:OPTION_REGISTER_VARS,0
		option	'+',2,SET_OPTION_VALUE,DGROUP:OPTION_REGISTER_VARS,1
		option	0,2,SET_OPTION_VALUE,DGROUP:OPTION_REGISTER_VARS,1
		option	'.',2,KEEP_OPTION_VALUE,DGROUP:OPTION_REGISTER_VARS,0
		lastOption
segmentOptions	label	byte			; -z
		option	'D',1,SET_STRING_OPTION,DGROUP:BSS_NAME_OPTION,0
		option	'G',1,SET_STRING_OPTION,DGROUP:BSS_GROUP_OPTION,0
		option	'B',1,SET_STRING_OPTION,DGROUP:BSS_CLASS_OPTION,0
		option	'C',1,SET_STRING_OPTION,DGROUP:CODE_NAME_OPTION,0
		option	'P',1,SET_STRING_OPTION,DGROUP:CODE_GROUP_OPTION,0
		option	'A',1,SET_STRING_OPTION,DGROUP:CODE_CLASS_OPTION,0
		option	'R',1,SET_STRING_OPTION,DGROUP:DATA_NAME_OPTION,0
		option	'S',1,SET_STRING_OPTION,DGROUP:DATA_GROUP_OPTION,0
		option	'T',1,SET_STRING_OPTION,DGROUP:DATA_CLASS_OPTION,0
		option	'E',2,SET_STRING_OPTION,DGROUP:FAR_NAME_OPTION,0
		option	'H',2,SET_STRING_OPTION,DGROUP:FAR_GROUP_OPTION,0
		option	'F',2,SET_STRING_OPTION,DGROUP:FAR_CLASS_OPTION,0
		lastOption
virtualTableOptions	label	byte			; -V
		option	0,0,SET_OPTION_VALUE,DGROUP:VTABLE_MODE,3
		option	'0',0,SET_OPTION_VALUE,DGROUP:VTABLE_MODE,1
		option	'1',0,SET_OPTION_VALUE,DGROUP:VTABLE_MODE,2
		option	's',0,SET_OPTION_VALUE,DGROUP:VTABLE_MODE,0
		lastOption
debugOptions	label	byte			; -v
		option	0,2,SET_OPTION_VALUE,DGROUP:OPTION_SOURCE_DEBUG,1
		option	'-',2,SET_OPTION_VALUE,DGROUP:OPTION_SOURCE_DEBUG,0
		option	'.',2,KEEP_OPTION_VALUE,DGROUP:OPTION_SOURCE_DEBUG,0
		option	0,2,SET_OPTION_VALUE,DGROUP:OPTION_EXPAND_INLINES,0
		option	'-',2,SET_OPTION_VALUE,DGROUP:OPTION_EXPAND_INLINES,1
		option	'.',2,KEEP_OPTION_VALUE,DGROUP:OPTION_EXPAND_INLINES,0
		option	'i',2,HANDLE_FLAG_OPTION,DGROUP:OPTION_EXPAND_INLINES,0
ifndef	IDE
		option	'-',0,SET_OPTION_VALUE,DGROUP:LINKER_SWITCH_FLAGS+21,0
		option	0,0,SET_OPTION_VALUE,DGROUP:LINKER_SWITCH_FLAGS+21,1
endif
		lastOption
ifndef	IDE
memoryOptions	label	byte			; -Q: only for the command line compiler
		option	'e',0,HANDLE_EMS_OPTION,0,0
		option	'x',0,HANDLE_EXT_MEMORY_OPTION,0,0
		option	's',0,0395h,DGROUP:MEMORY_LIMIT_GIVEN,0
		lastOption
endif
TOKEN_PARENTHESES	label	byte
		db	'()'
STR_EMPTY_MACRO_VALUE	label	byte
		db	0		; also the value of a macro that is defined without one
TOKEN_BRACKETS	label	byte
		db	'[]',0
TOKEN_OPEN_BRACE	label	byte
		db	'{',0
TOKEN_CLOSE_BRACE	label	byte
		db	'}',0
TOKEN_SEMICOLON	label	byte
		db	';',0
TOKEN_COMMA	label	byte
		db	',',0
TOKEN_ELLIPSIS	label	byte
		db	'...',0
TOKEN_ASSIGN	label	byte
		db	'=',0
TOKEN_ADD_ASSIGN	label	byte
		db	'+=',0
TOKEN_SUBTRACT_ASSIGN	label	byte
		db	'-=',0
TOKEN_MULTIPLY_ASSIGN	label	byte
		db	'*=',0
TOKEN_DIVIDE_ASSIGN	label	byte
		db	'/=',0
TOKEN_MODULO_ASSIGN	label	byte
		db	'%=',0
TOKEN_AND_ASSIGN	label	byte
		db	'&=',0
TOKEN_OR_ASSIGN	label	byte
		db	'|=',0
TOKEN_XOR_ASSIGN	label	byte
		db	'^=',0
TOKEN_SHIFT_LEFT_ASSIGN	label	byte
		db	'<<=',0
TOKEN_SHIFT_RIGHT_ASSIGN	label	byte
		db	'>>=',0
TOKEN_PLUS	label	byte
		db	'+',0
TOKEN_MINUS	label	byte
		db	'-',0
TOKEN_STAR	label	byte
		db	'*',0
TOKEN_SLASH	label	byte
		db	'/',0
TOKEN_PERCENT	label	byte
		db	'%',0
TOKEN_AMPERSAND	label	byte
		db	'&',0
TOKEN_BAR	label	byte
		db	'|',0
TOKEN_CARET	label	byte
		db	'^',0
TOKEN_SHIFT_LEFT	label	byte
		db	'<<',0
TOKEN_SHIFT_RIGHT	label	byte
		db	'>>',0
TOKEN_QUESTION	label	byte
		db	'?',0
TOKEN_COLON	label	byte
		db	':',0
TOKEN_LOGICAL_OR	label	byte
		db	'||',0
TOKEN_LOGICAL_AND	label	byte
		db	'&&',0
TOKEN_EQUAL	label	byte
		db	'==',0
TOKEN_NOT_EQUAL	label	byte
		db	'!=',0
TOKEN_NOT	label	byte
		db	'!',0
TOKEN_TILDE	label	byte
		db	'~',0
TOKEN_INCREMENT	label	byte
		db	'++',0
TOKEN_DECREMENT	label	byte
		db	'--',0
TOKEN_ARROW	label	byte
		db	'->',0
TOKEN_DOT_STAR	label	byte
		db	'.*',0
TOKEN_ARROW_STAR	label	byte
		db	'->*',0
TOKEN_SCOPE	label	byte
		db	'::',0
TOKEN_CLASS	label	byte
		db	'class',0
TOKEN_DELETE	label	byte
		db	'delete',0
TOKEN_FRIEND	label	byte
		db	'friend',0
TOKEN_INLINE	label	byte
		db	'inline',0
TOKEN_NEW	label	byte
		db	'new',0
TOKEN_OPERATOR	label	byte
		db	'operator',0
TOKEN_OVERLOAD	label	byte
		db	'overload',0
TOKEN_PRIVATE	label	byte
		db	'private',0
TOKEN_PROTECTED	label	byte
		db	'protected',0
TOKEN_PUBLIC	label	byte
		db	'public',0
TOKEN_THIS	label	byte
		db	'this',0
TOKEN_VIRTUAL	label	byte
		db	'virtual',0
		db	'_cs',0
		db	'_ds',0
		db	'_es',0
		db	'_se'
STR_INCLUDE_GIVEN_MARK	label	byte
		db	67h,0
		db	'_ss',0
		db	'asm',0
		db	'cdecl',0
		db	'_export',0
		db	'far',0
		db	'huge',0
		db	'interrupt',0
		db	'_loadds',0
		db	'near',0
		db	'pascal',0
		db	'_saveregs',0
		db	'const',0
		db	'signed',0
		db	'volatile',0
		db	'enum',0
		db	'void',0
		db	'auto',0
		db	'break',0
		db	'case',0
		db	'char',0
		db	'continue',0
		db	'default',0
		db	64h,6Fh,0
		db	'double',0
		db	'else',0
		db	'extern',0
		db	'float',0
		db	'for',0
		db	'goto',0
		db	69h,66h,0
		db	'int',0
		db	'long',0
		db	'register',0
		db	'return',0
		db	'short',0
		db	'sizeof',0
		db	'static',0
		db	'struct',0
		db	'switch',0
		db	'typedef',0
		db	'union',0
		db	'unsigned',0
		db	'while',0
STR_CPP		label	byte
		db	'.cpp',0
STR_BACKSLASH	label	byte
ifndef	IDE
		db	5Ch
endif
		db	0
ifndef	IDE
		db	0
endif
DISCARD_CHAR_EMIT_FN	label	byte
		dd	SCAN_EMPTY
DIRECTIVE_TABLE	label	byte
		directive	DGROUP:STR_PRAGMA,0Bh,PARSE_PRAGMA
		directive	DGROUP:DIR_ERROR,0Ch,PARSE_ERROR_DIRECTIVE
		directive	DGROUP:DIR_INCLUDE,1,DIRECTIVE_INCLUDE
		directive	DGROUP:STR_DEFINE,2,BCC_PARSE_MACRO
		directive	DGROUP:DIR_UNDEF,3,PARSE_UNDEF
		directive	DGROUP:DIR_IF,7,PARSE_CONDITIONAL
		directive	DGROUP:DIR_IFDEF,4,PARSE_IFDEF_DIRECTIVE
		directive	DGROUP:DIR_IFNDEF,5,PARSE_IFNDEF_DIRECTIVE
		directive	DGROUP:DIR_ELSE,8,PARSE_ELSE
		directive	DGROUP:DIR_ELIF,0Ah,PARSE_ELIF
		directive	DGROUP:DIR_ENDIF,6,PARSE_ENDIF
		directive	DGROUP:STR_LINE,9,BCC_PARSE_LINE
PRAGMA_TABLE	label	byte
		dw	PRAGMA_WARN,offset DGROUP:PR_WARN
		dw	CHECK_NAME_CONTEXT,offset DGROUP:PR_INLINE
		dw	PRAGMA_SAVEREGS,offset DGROUP:PR_SAVEREGS
		dw	PRAGMA_OPTION,offset DGROUP:PR_OPTION
		dw	PRAGMA_STARTUP,offset DGROUP:PR_STARTUP
		dw	PRAGMA_EXIT,offset DGROUP:PR_EXIT
		dw	PRAGMA_ARGSUSED,offset DGROUP:PR_ARGSUSED
		dw	PRAGMA_NORETVAL,offset DGROUP:PR_NORETVAL
ifndef	IDE
		dw	PRAGMA_CODESEG,offset DGROUP:PR_CODESEG
endif
		dd	0
STR_PRAGMA	label	byte
		db	'pragma',0
DIR_ERROR	label	byte
		db	'error',0
DIR_INCLUDE	label	byte
		db	'include',0
STR_DEFINE	label	byte
		db	'define',0
DIR_UNDEF	label	byte
		db	'undef',0
DIR_IF	label	byte
		db	69h,66h,0
DIR_IFDEF	label	byte
		db	'ifdef',0
DIR_IFNDEF	label	byte
		db	'ifndef',0
DIR_ELSE	label	byte
		db	'else',0
DIR_ELIF	label	byte
		db	'elif',0
DIR_ENDIF	label	byte
		db	'endif',0
STR_LINE	label	byte
		db	'line',0
STR_MISSING_FUNCTION	label	byte
		db	'missing function identifier',0
STR_PRAGMA_DIRECTIVE	label	byte
		db	'pragma directive',0
ifdef	IDE
		db	'project override',0	; the options of one source in the project (PREPROC.C)
endif
PR_WARN	label	byte
		db	'warn',0
PR_INLINE	label	byte
		db	'inline',0
PR_SAVEREGS	label	byte
		db	'saveregs',0
PR_OPTION	label	byte
		db	'option',0
PR_STARTUP	label	byte
		db	'startup',0
PR_EXIT	label	byte
		db	'exit',0
PR_ARGSUSED	label	byte
		db	'argsused',0
PR_NORETVAL	label	byte
		db	'noretval',0
ifndef	IDE
PR_CODESEG	label	byte
		db	'codeseg',0
		db	0
endif
LITERAL_CHAR_EMIT_PTR	label	byte
		dd	SCAN_EMIT_FAR
MONTH_ABBREVIATIONS	label	byte
		db	'JanFebMarAprMayJunJulAugSepOctNovDec'
TOKEN_START_FLAGS	label	byte
		db	1,1,1,1,1,1,1,1,3,1,1,2
		db	2,2,2,2,2,2,2,2,2,2,2,2
		db	2,2,2,2,2,2,2,2,2,3,2,2
		db	2,2,2,2,2,2,2,2,2,2,2,2
		db	2,4,4,4,4,10h,10h,10h,10h,10h
		db	'            @@@@'
		db	0A0h,0A0h,80h,80h,80h,0C0h,0C0h,80h,80h,80h,80h,80h
		db	0C0h,8,8,8,8,8,8,8,8,8,8,8
		db	8,8,2,4,2,3,20h,2,10h,10h,2,20h
		db	10h,10h,10h,10h,4,10h
		db	13 dup (0)
SINGLE_CHAR_TOKEN_TABLE	label	byte
		db	2Ah,1Ah,1Bh,18h,16h,19h,1Dh,1Ch,0Bh
OP_ASSIGN_TOKEN_TABLE	label	byte
		db	25h,10h,11h,0Eh,0Ch,0Fh,13h,12h,24h
DOUBLED_CHAR_TOKEN_TABLE	label	byte
		db	0,0,23h,0,2Dh,0,0,22h
CHAR_CLASS	label	byte
		db	24h,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0F7h,0ECh
		db	0F7h,0F7h,0ECh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh
		db	0EEh,0EEh,0EEh,0E7h,0EEh,0EEh,0EEh,0EEh,0EEh,0F7h,0,0F4h
		db	0EEh,0EEh,0FFh,0FEh,0F2h,1,2,0FDh,0FCh,8,0F1h,0F0h
		db	0FBh,0F5h,0F5h,0F5h,0F5h,0F5h,0F5h,0F5h,0F5h,0F5h,0F5h,0DEh
		db	7,0EFh,0F8h,0EDh,20h,0EEh,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h
		db	0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h
		db	0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,3,0EAh,4,0FAh
		db	0F6h,0EEh,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h
		db	0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h
		db	0F6h,0F6h,0F6h,0F6h,5,0F9h,6,2Bh,0EEh,0EEh,0EEh,0EEh
		db	0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh
		db	0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh
		db	0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh
		db	0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh
		db	0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh
		db	0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh
		db	0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh
		db	0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh
		db	0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh
		db	0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh,0EEh
		db	0F7h,0EEh,0EEh,0EEh
LEX_READ_MODE0_CLASSES	label	byte
		db	0EEh,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0DFh,0ECh
		db	0DFh,0DFh,0ECh,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E7h,0E6h,0E6h,0E6h,0E6h,0E6h,0DFh,0E6h,0E1h
		db	0E3h,0E6h,0E6h,0E6h,0E1h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E2h,0F5h,0F5h,0F5h,0F5h,0F5h,0F5h,0F5h,0F5h,0F5h,0F5h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h
		db	0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h
		db	0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0E6h,0E4h,0E6h,0E6h
		db	0F6h,0E6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h
		db	0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h
		db	0F6h,0F6h,0F6h,0F6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h
LEX_READ_MODE1_CLASSES	label	byte
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0ECh
		db	0E6h,0E6h,0ECh,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,8,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E5h
		db	0E6h,0E6h,0E6h,0E6h,0E5h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E2h,0F5h,0F5h,0F5h,0F5h,0F5h,0F5h,0F5h,0F5h,0F5h,0F5h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h
		db	0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h
		db	0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0E6h,0E6h,0E6h,0E6h
		db	0F6h,0E6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h
		db	0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h,0F6h
		db	0F6h,0F6h,0F6h,0F6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h,0E6h
		db	0F7h,0E6h,0E6h,0E6h,0E6h
PREDEFINED_1	label	byte
		db	7 dup (0)
		db	80h,0FFh,7Fh
PRED_NAME_1	label	byte
		db	'STDC__',0
PRED_NAME_2	label	byte
		db	'cplusplus',0
PRED_NAME_3	label	byte
		db	'FILE__',0
PRED_NAME_4	label	byte
		db	'LINE__',0
PRED_NAME_5	label	byte
		db	'DATE__',0
PRED_NAME_6	label	byte
		db	'TIME__',0
STR_DEFINED	label	byte
		db	'defined',0
		db	0
EOF_BUFFER_TEXT	label	byte
		db	0Ah,1Ah
STR_NEWLINE_INPUT	label	byte
		db	0Ah,0
STR_DOUBLE_QUOTE	label	byte
		db	22h,0
STR_BLANK_COMMENT_LINE	label	byte
		db	'   ;'
		db	9
STR_CRLF_ECHO	label	byte
		db	0Dh,0Ah,0
STR_COMMENT_INDENT	label	byte
		db	'   ;'
		db	9,0
ARGUMENT_LIST	label	byte
		db	0,0,0,0
ARGUMENT_LIST_TAIL	label	byte
		db	0,0,0,0
DOS_LIBRARIES	label	byte
		db	0DAh,22h,0E2h,22h,0E9h,22h,0F3h,22h,0E2h,22h,0E9h,22h
		db	0FBh,22h,3,23h,0Ah,23h,14h,23h,1Ch
		db	'###-#5#<#F#N#U#'
OS2_LIBRARIES	label	byte
		db	'_#i#r#}#i#r#'
		db	87h,23h,91h,23h,9Ah,23h,0A5h,23h,0AFh,23h,0B8h,23h
		db	0C3h,23h,0CDh,23h,0D6h,23h,0E1h,23h,0EBh,23h,0F4h,23h
TASM_PROGRAM_NAME	label	byte
		dd	DGROUP:DATA_23FF
CONFIG_FILE_PATH	label	byte
		dd	DGROUP:DATA_2408
LINKER_SWITCH_FLAGS	label	byte
		db	0,0,1
		db	20 dup (0)
		db	1
		db	12 dup (0)
		db	'``````TC1.01',0
		db	0
LINK_LIBRARY_ARG_SEEN	label	byte
		db	0,0
		db	'c0t'
STR_OBJ_2	label	byte
		db	'.obj',0
		db	63h,73h
STR_LIB_EXT	label	byte
		db	'.lib',0
		db	'maths.lib',0
		db	'c0s.obj',0
		db	'c0m.obj',0
		db	'cm.lib',0
		db	'mathm.lib',0
		db	'c0c.obj',0
		db	'cc.lib',0
		db	'mathc.lib',0
		db	'c0l.obj',0
		db	'cl.lib',0
		db	'mathl.lib',0
		db	'c0h.obj',0
		db	'ch.lib',0
		db	'mathh.lib',0
		db	'c0t2s.obj',0
		db	'cs2s.lib',0
		db	'maths2.lib',0
		db	'c0s2s.obj',0
		db	'c0m2s.obj',0
		db	'cm2s.lib',0
		db	'mathm2.lib',0
		db	'c0c2s.obj',0
		db	'cc2s.lib',0
		db	'mathc2.lib',0
		db	'c0l2s.obj',0
		db	'cl2s.lib',0
		db	'mathl2.lib',0
		db	'c0h2s.obj',0
		db	'ch2s.lib',0
		db	'mathh2.lib',0
DATA_23FF	label	byte
		db	'tasm.exe',0
DATA_2408	label	byte
		db	'turboc.cfg',0
STR_COLON_CRLF	label	byte
		db	3Ah,0Dh,0Ah,0
STR_ASM_EXT	label	byte
		db	'.asm',0
STR_CPP_EXT	label	byte
		db	'.cpp',0
STR_C_EXT	label	byte
		db	2Eh,63h,0
STR_O		label	byte
		db	2Fh,6Fh,0
STR_D_TINY	label	byte
		db	'/D__TINY__ ',0
STR_D_SMALL	label	byte
		db	'/D__SMALL__ ',0
STR_D_MEDIUM	label	byte
		db	'/D__MEDIUM__ ',0
STR_D_COMPACT	label	byte
		db	'/D__COMPACT__ ',0
STR_D_LARGE	label	byte
		db	'/D__LARGE__ ',0
STR_D_HUGE	label	byte
		db	'/D__HUGE__ ',0
STR_D_PASCAL	label	byte
		db	'/D__PASCAL__ ',0
STR_D_FASTCALL	label	byte
		db	'/D__FASTCALL__ ',0
STR_D_CDECL	label	byte
		db	'/D__CDECL__ ',0
STR_E		label	byte
		db	2Fh,65h,0
STR_R		label	byte
		db	2Fh,72h,0
STR_ZI		label	byte
		db	'/zi',0
STR_ML		label	byte
		db	'/ml',0
STR_SPACE_SLASH	label	byte
		db	20h,2Fh,0
STR_SPACE_COMMA	label	byte
		db	20h,2Ch,0
STR_SPACE_SPACE_SEMI	label	byte
		db	'  ;',0
STR_PLUS_CRLF	label	byte
		db	2Bh,0Dh,0Ah,0
STR_TURBOC_LN	label	byte
		db	'turboc.$ln',0
STR_PLUS_O	label	byte
		db	2Bh,0Dh,0Ah,2Fh,4Fh,0
STR_PLUS_O_MINUS	label	byte
		db	2Bh,0Dh,0Ah
		db	'/O-',0
STR_SLASH_2	label	byte
		db	2Fh,32h,0
STR_Y		label	byte
		db	2Fh,79h,0
STR_O_PLUS	label	byte
		db	'/O+'
		db	0Dh,0Ah,0
STR_O_3		label	byte
		db	'/O-+'
		db	0Dh,0Ah,0
STR_OVERLAY_LIB	label	byte
		db	'OVERLAY.LIB',0
STR_EMU2DLL_LIB	label	byte
		db	'EMU2DLL.LIB',0
STR_EMU2_LIB	label	byte
		db	'EMU2.LIB',0
STR_EMU_LIB	label	byte
		db	'EMU.LIB',0
STR_FP87_LIB	label	byte
		db	'FP87.LIB',0
STR_EMU2STUB_LIB	label	byte
		db	'EMU2STUB.LIB',0
STR_DOSCALLS_LIB	label	byte
		db	'doscalls.lib',0
STR_DEF		label	byte
		db	'.def',0
STR_TLINK_EXE	label	byte
		db	'tlink.exe',0
STR_TURBOC_LN_2	label	byte
		db	' @turboc.$ln',0
INTEGRAL_PROMOTION_KIND	label	byte
		db	0,0,5,0,5,0,5,0,6
		db	15 dup (0)
		db	5
		db	19 dup (0)
ASM_STATEMENT_FLAG	label	byte
		db	0,0
MODEL_INFO	label	byte
		dd	DGROUP:DATA_2652
		db	0,0
		dd	DGROUP:DATA_265B
		db	0,0
		dd	DGROUP:DATA_2665
		db	0,1
		dd	DGROUP:DATA_2670
		db	1,0
		dd	DGROUP:DATA_267C
		db	1,1
		dd	DGROUP:DATA_2686
		db	1,1
PSEUDO_REGISTER_TABLE	label	byte
		pseudoRegister	DGROUP:REG_AX,0,6,0,0
		pseudoRegister	DGROUP:REG_DX,2,6,2,6
		pseudoRegister	DGROUP:REG_BX,4,6,3,2
		pseudoRegister	DGROUP:REG_CX,6,6,1,4
		pseudoRegister	DGROUP:REG_SI,8,6,6,0Ah
		pseudoRegister	DGROUP:REG_DI,9,6,7,0Ch
		pseudoRegister	DGROUP:REG_BP,0Ah,6,5,8
		pseudoRegister	DGROUP:REG_SP,0Bh,6,4,18h
		pseudoRegister	DGROUP:REG_ES,0Ch,6,10h,10h
		pseudoRegister	DGROUP:REG_DS,0Dh,6,13h,0Eh
		pseudoRegister	DGROUP:REG_CS,0Eh,6,11h,14h
		pseudoRegister	DGROUP:REG_SS,0Fh,6,12h,1Ah
		pseudoRegister	DGROUP:REG_AL,0,2,8,0
		pseudoRegister	DGROUP:REG_BL,4,2,0Bh,2
		pseudoRegister	DGROUP:REG_CL,6,2,9,4
		pseudoRegister	DGROUP:REG_DL,2,2,0Ah,6
		pseudoRegister	DGROUP:REG_AH,1,2,0Ch,1
		pseudoRegister	DGROUP:REG_BH,5,2,0Fh,3
		pseudoRegister	DGROUP:REG_CH,7,2,0Dh,5
		pseudoRegister	DGROUP:REG_DH,3,2,0Eh,7
		pseudoRegister	DGROUP:REG_FLAGS,0FFFFh,6,0,16h
		pseudoRegister	0,0,0,0,0
DATA_2652	label	byte
		db	'__TINY__'
STR_EMPTY_3	label	byte
		db	0
DATA_265B	label	byte
		db	'__SMALL__',0
DATA_2665	label	byte
		db	'__MEDIUM__',0
DATA_2670	label	byte
		db	'__COMPACT__',0
DATA_267C	label	byte
		db	'__LARGE__',0
DATA_2686	label	byte
		db	'__HUGE__',0
REG_AX	label	byte
		db	'_AX',0
REG_DX	label	byte
		db	'_DX',0
REG_BX	label	byte
		db	'_BX',0
REG_CX	label	byte
		db	'_CX',0
REG_SI	label	byte
		db	'_SI',0
REG_DI	label	byte
		db	'_DI',0
REG_BP	label	byte
		db	'_BP',0
REG_SP	label	byte
		db	'_SP',0
REG_ES	label	byte
		db	'_ES',0
REG_DS	label	byte
		db	'_DS',0
REG_CS	label	byte
		db	'_CS',0
REG_SS	label	byte
		db	'_SS',0
REG_AL	label	byte
		db	'_AL',0
REG_BL	label	byte
		db	'_BL',0
REG_CL	label	byte
		db	'_CL',0
REG_DL	label	byte
		db	'_DL',0
REG_AH	label	byte
		db	'_AH',0
REG_BH	label	byte
		db	'_BH',0
REG_CH	label	byte
		db	'_CH',0
REG_DH	label	byte
		db	'_DH',0
REG_FLAGS	label	byte
		db	'_FLAGS',0
STR__TEXT	label	byte
		db	'_TEXT',0
STR_CODE	label	byte
		db	'CODE',0
STR__		label	byte
		db	5Fh
STR_DATA	label	byte
		db	'data',0
STR_DGROUP	label	byte
		db	'dgroup',0
STR_X5F_2	label	byte
		db	5Fh
STR_BSS		label	byte
		db	'bss',0
STR_TEXT_2	label	byte
		db	'_text',0
STR_1		label	byte
		db	31h
STR_XFB		label	byte
		db	0FBh,0
STR___MULTI_THREAD__	label	byte
		db	'__MULTI_THREAD__',0
STR___SINGLE_THREAD__	label	byte
		db	'__SINGLE_THREAD__',0
STR___DLL__	label	byte
		db	'__DLL__',0
STR___OS2__	label	byte
		db	'__OS2__',0
STR___MSDOS__	label	byte
		db	'__MSDOS__',0
STR___TURBOC__	label	byte
		db	'__TURBOC__',0
STR_0X0296	label	byte
		db	'0x0296'
		db	0FBh,0
STR___TCPLUSPLUS__	label	byte
		db	'__TCPLUSPLUS__',0
STR_0X0100	label	byte
		db	'0x0100'
		db	0FBh,0
STR___OVERLAY__	label	byte
		db	'__OVERLAY__',0
STR___PASCAL__	label	byte
		db	'__PASCAL__',0
STR___FASTCALL__	label	byte
		db	'__FASTCALL__',0
STR___CDECL__	label	byte
		db	'__CDECL__',0
STR_FAR_DATA	label	byte
		db	'FAR_DATA',0
STR__FAR	label	byte
		db	'_FAR',0
INIT_SEGMENT_TEXT	label	byte
		db	'_INIT_',0
INIT_CLASS_TEXT	label	byte
		db	'INITDATA',0
EXIT_SEGMENT_TEXT	label	byte
		db	'_EXIT_',0
EXIT_CLASS_TEXT	label	byte
		db	'EXITDATA',0
		db	0
MIN_FREE_HEAP	label	byte
		db	0FFh,0FFh,0Fh,0
COMMAND_LINE_TEXT	label	byte
		db	'command line',0
CONFIG_FILE_TEXT	label	byte
		db	'configuration file',0
DEBUG_PREFIX	label	byte
		db	9
		db	'?debug'
		db	9,43h,20h,0
DEBUG_MORE	label	byte
		db	2Bh,0Dh,0Ah,9
		db	'?debug'
		db	9,43h,20h,0
DEBUG_SUFFIX	label	byte
		db	0Dh,0Ah,0
ASM_TEXT_COMM	label	byte
		db	9
		db	'$comm'
		db	9,0
ASM_TEXT_FAR_COMMA	label	byte
		db	'far,',0
ASM_TEXT_NEAR_COMMA	label	byte
		db	'near,',0
ASM_TEXT_EXTERN	label	byte
		db	9
		db	'extrn'
		db	9,0
ASM_TEXT_NEAR	label	byte
		db	'near',0
ASM_TEXT_PUBLIC	label	byte
		db	9
		db	'public'
		db	9,0
ASM_TEXT_EQU_STATIC	label	byte
		db	9
		db	'equ'
		db	9,73h,40h
ASM_TEXT_PLUS	label	byte
		db	2Bh,0
ASM_TEXT_EQU	label	byte
		db	9
		db	'equ'
		db	9,0
DEBUG_NODE_PREFIX	label	byte
		db	9
		db	'?debug'
		db	9,46h,20h,0
DEBUG_VERSION_CPP	label	byte
		db	30h,35h,0
DEBUG_VERSION_C	label	byte
		db	30h,31h,0
ASM_TEXT_DATA_PREFIX	label	byte
		db	64h,40h,0
STR_BSS_BASE_LABEL	label	byte
		db	62h,40h,0
ASM_TEXT_WORD_PLUS	label	byte
		db	77h,2Bh,0
OBJ_EXTERN_INDEX	label	byte
		db	0,0
STR_TURBOFLOAT	label	byte
		db	'__turboFloat',0
		db	0
ASM_KEYWORD_TABLE	label	byte
		db	'B,y',0
		db	'D,t',0
		db	'H,t',0
		db	'L,t',0
		db	'P,t',0
		db	'T,t',0
		db	'X,t',0
		db	'\,y',0
		db	'_,y',0
		db	'b,t',0
		db	'f,y',0
		db	'i,y',0
		db	'l,y',0
		db	'o,t',0
		db	'u,y',0
		db	'x,y',0
		db	'{,t',0
		db	80h,2Ch,74h,0,84h,2Ch,79h,0,87h,2Ch,79h,0
		db	8Ah,2Ch,74h,0,8Eh,2Ch,74h,0,92h,2Ch,74h,0
		db	96h,2Ch,74h,0,9Ah,2Ch,74h,0,9Eh,2Ch,76h,0
		db	0A3h,2Ch,76h,0,0A9h,2Ch,76h,0,0AFh,2Ch,79h,0
		db	0B2h,2Ch,74h,0,0B6h,2Ch,79h,0,0B9h,2Ch,74h,0
		db	0BDh,2Ch,74h,0,0C1h,2Ch,74h,0
		db	'Y,t',0
		db	0C4h,2Ch,74h,0,0C8h,2Ch,79h,0,0CBh,2Ch,79h,0
		db	0CEh,2Ch,74h,0,0D2h,2Ch,79h,0,0D5h,2Ch,79h,0
		db	0D8h,2Ch,74h,0,0DBh,2Ch,78h,0,0E1h,2Ch,79h,0
		db	0E4h,2Ch,74h,0,0EAh,2Ch,79h,0,0EDh,2Ch,74h,0
		db	0F3h,2Ch,74h,0,0F9h,2Ch,74h,0,0FEh,2Ch,74h,0
		db	3,2Dh,74h,0,9,2Dh,7Dh,0,0Dh,2Dh,74h,0
		db	12h,2Dh,74h,0,18h,2Dh,74h,0,1Dh,2Dh,74h,0
		db	'#-t',0
		db	'(-t',0
		db	'.-t',0
		db	'5-t',0
		db	'=-t',0
		db	'C-t',0
		db	'H-t',0
		db	'N-t',0
		db	'T-t',0
		db	'[-t',0
		db	'`-t',0
		db	'f-t',0
		db	'l-t',0
		db	'r-t',0
		db	'y-t',0
		db	7Fh,2Dh,74h,0,86h,2Dh,74h,0,8Bh,2Dh,74h,0
		db	91h,2Dh,74h,0,99h,2Dh,74h,0,9Fh,2Dh,74h,0
		db	0A4h,2Dh,74h,0,0AAh,2Dh,74h,0,0B0h,2Dh,74h,0
		db	0B7h,2Dh,74h,0,0BBh,2Dh,74h,0,0C0h,2Dh,74h,0
		db	0C6h,2Dh,74h,0,0CDh,2Dh,74h,0,0D4h,2Dh,74h,0
		db	0DBh,2Dh,74h,0,0E2h,2Dh,74h,0,0E9h,2Dh,74h,0
		db	0EFh,2Dh,74h,0,0F4h,2Dh,74h,0,0F9h,2Dh,74h,0
		db	0FFh,2Dh,74h,0,6,2Eh,74h,0,0Dh,2Eh,74h,0
		db	13h,2Eh,74h,0,1Ah,2Eh,74h,0,1Fh,2Eh,74h,0
		db	'&.t',0
		db	'-.t',0
		db	'5.t',0
		db	'<.t',0
		db	'C.t',0
		db	'I.t',0
		db	'O.t',0
		db	'W.t',0
		db	'^.t',0
		db	'd.t',0
		db	'k.t',0
		db	'q.t',0
		db	'u.t',0
		db	'{.t',0
		db	82h,2Eh,74h,0,87h,2Eh,74h,0,8Dh,2Eh,74h,0
		db	92h,2Eh,74h,0,98h,2Eh,74h,0,9Eh,2Eh,74h,0
		db	0A5h,2Eh,74h,0,0AAh,2Eh,74h,0,0B0h,2Eh,74h,0
		db	0B5h,2Eh,74h,0,0BAh,2Eh,74h,0,0C2h,2Eh,74h,0
		db	0C8h,2Eh,74h,0,0D0h,2Eh,74h,0
		db	'z-t',0
		db	8Ch,2Dh,74h,0,0D4h,2Eh,74h,0,0D7h,2Eh,74h,0
		db	0DBh,2Eh,76h,0,0DFh,2Eh,76h,0,0E4h,2Eh,76h,0
		db	'S.t',0
		db	0E9h,2Eh,74h,0,0EEh,2Eh,74h,0,0F3h,2Eh,77h,5
		db	0F6h,2Eh,77h,9,0FAh,2Eh,77h,4,0FDh,2Eh,77h,8
		db	1,2Fh,77h,0Ch,4,2Fh,77h,16h,9,2Fh,77h,0Ah
		db	0Ch,2Fh,77h,3,0Fh,2Fh,77h,7,13h,2Fh,77h,2
		db	16h,2Fh,77h,6,1Ah,2Fh,77h,1,1Eh,2Fh,77h,8
		db	'"/w'
		db	4,27h,2Fh,77h,9
		db	'+/w'
		db	5
		db	'0/w'
		db	0Dh
		db	'4/w'
		db	0Bh
		db	'8/w'
		db	6
		db	'</w'
		db	2
		db	'A/w'
		db	7
		db	'E/w'
		db	3
		db	'J/w'
		db	0Fh
		db	'N/w'
		db	13h
		db	'R/w'
		db	11h
		db	'V/w'
		db	0Bh
		db	'Z/w'
		db	0Eh
		db	']/w'
		db	12h
		db	'`/w'
		db	12h
		db	'd/w'
		db	13h
		db	'h/w'
		db	10h
		db	'k/w'
		db	0Ah
		db	'n/t',0
		db	's/t',0
		db	'w/t',0
		db	'{/t',0
		db	7Fh,2Fh,74h,0,85h,2Fh,74h,0,89h,2Fh,7Ch,0
		db	8Eh,2Fh,76h,0,93h,2Fh,76h,0,99h,2Fh,76h,0
		db	9Fh,2Fh,77h,17h,0A4h,2Fh,77h,14h,0AAh,2Fh,77h,15h
		db	0B1h,2Fh,77h,15h,0B8h,2Fh,77h,14h,0BEh,2Fh,74h,0
		db	0C2h,2Fh,74h,0,0C6h,2Fh,76h,0,0CBh,2Fh,76h,0
		db	0D1h,2Fh,76h,0,8Dh,2Dh,74h,0,0D7h,2Fh,7Eh,0
		db	0DCh,2Fh,74h,0,0E0h,2Fh,74h,0
		db	'[.t',0
		db	0E4h,2Fh,74h,0,0E8h,2Fh,76h,0,0EDh,2Fh,76h,0
		db	0F3h,2Fh,76h,0,0F9h,2Fh,74h,0,0FDh,2Fh,74h,0
		db	2,30h,74h,0,7,30h,80h,0,0Bh,30h,74h,0
		db	10h,30h,74h,0,16h,30h,74h,0,1Ch,30h,74h,0
		db	' 0t',0
		db	'$0u',0
		db	'(0u',0
		db	'-0u',0
		db	'30u',0
		db	'90u',0
		db	0EFh,2Eh,74h,0
		db	'>0t',0
		db	'B0t',0
		db	'F0t',0
		db	'K0t',0
		db	'O0t',0
		db	'S0t',0
		db	'W0v',0
		db	'\0v',0
		db	'b0v',0
		db	'h0t',0
		db	6Ch,30h,7Fh,0
		db	'r0t',0
		db	'@-y',0
		db	'v0t',0
		db	'{0y',0
		db	'~0y',0
		db	81h,30h,74h,0,85h,30h,74h,0,89h,30h,74h,0
		db	8Dh,30h,76h,0,92h,30h,76h,0,98h,30h,76h,0
		db	0ACh,2Dh,74h,0,9Eh,30h,74h,0,0A3h,30h,74h,0
		db	0A8h,30h,74h,0,0ABh,2Eh,74h,0,0DCh,2Ch,78h,0
		db	0ADh,30h,74h,0,0B2h,30h,74h,0,0B7h,30h,74h,0
_DATA		ends
		end
