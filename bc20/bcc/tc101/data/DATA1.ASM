; Turbo C++ 1.01 TCC.EXE: DGROUP 0B42h-10A5h, the data of the overlays before MSGGET.
; Written once from the original by a tool, then kept as source. Far pointers are the
; functions they point at; a word that may be a near pointer to data is still a number.
DGROUP		group	_DATA
		extrn	CPP_ADDRESS_OF:far
		extrn	CPP_BASIC_TYPE:far
		extrn	CPP_BEGIN_OUTPUT:far
		extrn	CPP_CALL_CONVENTION:far
		extrn	CPP_COUNT_PARAMETERS:far
		extrn	CPP_DEBUG_GLOBALS:far
		extrn	CPP_DEBUG_PARAMETERS:far
		extrn	CPP_DEBUG_SCOPE_START:far
		extrn	CPP_DEBUG_SCOPE_SYMBOLS:far
		extrn	CPP_DECLARE_RUNTIME_SYMBOL:far
		extrn	CPP_ENCODE_ASM_SYMBOL:far
		extrn	CPP_END_COMPILE:far
		extrn	CPP_EVAL_PP_CONDITION:far
		extrn	CPP_EXPAND_COMPOUND_ASSIGN:far
		extrn	CPP_EXPAND_POST_INC_DEC:far
		extrn	CPP_FIND_FUNCTION:far
		extrn	CPP_FUNCTION_FLAGS:far
		extrn	CPP_HAS_SIDE_EFFECTS:far
		extrn	CPP_IS_BASED_POINTER:far
		extrn	CPP_IS_STRING_LITERAL:far
		extrn	CPP_LITERAL_SYMBOL:far
		extrn	CPP_MARK_HAS_FRAME:far
		extrn	CPP_NEW_BITFIELD_NODE:far
		extrn	CPP_NEW_CONSTANT_NODE:far
		extrn	CPP_NEW_NODE:far
		extrn	CPP_NEW_NODE_WITH_FLAGS:far
		extrn	CPP_NEW_TEMPORARY:far
		extrn	CPP_PARSE_ASM_JUMP:far
		extrn	CPP_PARSE_ASM_MEMBER:far
		extrn	CPP_POINTER_MODE:far
		extrn	CPP_PUT_SYMBOL_NAME:far
		extrn	CPP_RESET_NODES:far
		extrn	CPP_SET_SYMBOL_OFFSET:far
		extrn	CPP_SET_SYMBOL_REGISTER:far
		extrn	CPP_SET_SYMBOL_SEGMENT:far
		extrn	CPP_SET_SYMBOL_VAR_ENTRY:far
		extrn	CPP_SIZE_OF_TYPE:far
		extrn	CPP_SYMBOL_CLASS:far
		extrn	CPP_SYMBOL_ELEMENT_KIND:far
		extrn	CPP_SYMBOL_OFFSET:far
		extrn	CPP_SYMBOL_SEGMENT:far
		extrn	CPP_SYMBOL_TYPE:far
		extrn	CPP_SYMBOL_VAR_ENTRY:far
		extrn	CPP_TRUNCATE_CONSTANT:far
		extrn	CPP_TYPE_ALIGNMENT:far
		extrn	CPP_TYPE_KIND:far
		extrn	CPP_WRITE_ASM_EXTERNALS:far
		extrn	CPP_WRITE_DEBUG_BYTES:far
		extrn	CPP_WRITE_OBJ_SYMBOLS:far
_DATA		segment byte public 'DATA'
		extrn	DATA_0B3E:byte
_DATA		ends
		public	CPP_FRONTEND_HOOK_TABLE,DATA_0DD8,DATA_0DDB
		public	DATA_0DDE,DATA_0DE0,DATA_0DE3
		public	DATA_0DE5,DATA_0DE8,DATA_0DEA
		public	DATA_0DED,DATA_0DEF,DATA_0DF1
		public	DATA_0DF3,DATA_0DF5,DATA_0DF8
		public	DATA_0DFB,DIAGNOSTIC_COUNT,EMPTY_NAME
		public	KIND_DEBUG_TYPES,MANGLE_BACKREF_CODES,MANGLE_TYPE_CODES
		public	OPERATOR_TOKENS,POINTER_QUALIFIER_TEXTS,RESERVED_NAME_TOKENS_END
		public	STATIC_TEXT,STR_ADD,STR_ADR
		public	STR_AND,STR_AROW,STR_ARRAY_BOUNDS
		public	STR_ARWM,STR_ASG,STR_A_MEMBER_FUNCTION
		public	STR_CALL,STR_CMP,STR_COLON
		public	STR_COLON_SPACE,STR_COMA,STR_CTR
		public	STR_DEC,STR_DELE,STR_DELETE
		public	STR_DELTA,STR_DIAG_NEWLINE,STR_DIV
		public	STR_DTR,STR_EMPTY_2,STR_EQL
		public	STR_ERROR,STR_ERRORS_IN_COMPILE,STR_FAR_FUNC
		public	STR_FATAL,STR_FMT_SPACE_LONG,STR_FMT_SPACE_STRING
		public	STR_FRIEND_2,STR_GEQ,STR_GTR
		public	STR_INC,STR_IND,STR_IN_FUNCTION
		public	STR_LAND,STR_LEQ,STR_LOCAL_DESTRUCTORS
		public	STR_LOR,STR_LSH,STR_LSS
		public	STR_MAIN_2,STR_MOD,STR_MUL
		public	STR_NEAR_FUNC,STR_NEQ,STR_NEW
		public	STR_NEW_2,STR_NOT,STR_OFFSET
		public	STR_OPERATOR,STR_OPERATOR_2,STR_OR
		public	STR_PAD,STR_QUEST,STR_RAND
		public	STR_RDIV,STR_REFERENCE,STR_RLSH
		public	STR_RMIN,STR_RMOD,STR_RMUL
		public	STR_ROR,STR_RPLU,STR_RRSH
		public	STR_RSH,STR_RXOR,STR_SUB
		public	STR_SUBS,STR_S_2,STR_VINDEX
		public	STR_VIRTUAL_2,STR_VSF,STR_VSN
		public	STR_WARNING,STR_X,STR_ZYXWVUTSRQPONMLKJIHGFEDC
		public	STR__FPURE_ERROR_,STR__NPURE_ERROR_,STR__SETARGV__
		public	STR__SETENVP__,STR__STCON_,STR__STDES_
		public	STR__VECTOR_APPLY_,STR__VECTOR_DELETE_,STR__VECTOR_NEW_
		public	STR__VECTOR_VAPPLY_,STR__VECTOR_VNEW_,STR___EMIT__
		public	STR___SETARGV__,STR___SETENVP__,TYPE_KIND_NAMES
_DATA		segment byte public 'DATA'
RESERVED_NAME_TOKENS_END	label	byte
		dd	DGROUP:DATA_0B3E
KIND_DEBUG_TYPES	label	byte
		db	0,2,8,4,0Ah,4,0Ah,6,0Ch,0Eh,0Fh,10h
		db	1
ifndef	IDE
		db	0				; to a word: TCC.EXE only
endif
TYPE_KIND_NAMES	label	byte
		db	0CAh,0Bh,0D4h,0Bh,0D9h,0Bh,0E7h,0Bh,0EDh,0Bh,0FCh,0Bh
		db	0,0Ch,0Dh,0Ch,12h,0Ch,20h,0Ch,26h,0Ch,2Dh,0Ch
		db	39h,0Ch,3Eh,0Ch,43h,0Ch,48h,0Ch,4Ch,0Ch,51h,0Ch
		db	59h,0Ch,6Dh,0Ch,75h,0Ch,7Ch,0Ch
OPERATOR_TOKENS	label	byte
		db	81h
		db	'123111'
		db	9,16h,17h,18h,19h,1Ah,1Eh,1Fh,1Bh,1Ch,1Dh,0Bh
		db	0Ch,0Dh,0Eh,0Fh,10h,14h,15h,11h,12h,13h,24h,25h
		db	27h
		db	'&)('
		db	81h,81h
		db	' !#"'
		db	81h,8,81h,81h,81h,17h,2Bh,2Ah,18h,1Bh,81h,81h
		db	81h,81h,81h,81h,81h,3
		db	'/d0f-.l'
		db	1Bh
		db	'i,k'
		db	81h,5,81h,16h
		db	'undefined',0
		db	'char',0
		db	'unsigned char',0
		db	'short',0
		db	'unsigned short',0
		db	'int',0
		db	'unsigned int',0
		db	'long',0
		db	'unsigned long',0
		db	'float',0
		db	'double',0
		db	'long double',0
		db	'void',0
		db	'near',0
		db	'_seg',0
		db	'far',0
		db	'huge',0
		db	'array [',0
		db	'function returning'
		db	9,0
		db	'struct ',0
		db	'union ',0
		db	'enum ',0
STR___EMIT__	label	byte
		db	'__emit__',0
STR_S_2		label	byte
		db	73h,40h,0
STR_MAIN_2	label	byte
		db	'main',0
STR__SETARGV__	label	byte
		db	'_setargv__',0
STR___SETARGV__	label	byte
		db	'__setargv__',0
STR__SETENVP__	label	byte
		db	'_setenvp__',0
STR___SETENVP__	label	byte
		db	'__setenvp__',0
STR_NEW		label	byte
		db	'new',0
STR__VECTOR_NEW_	label	byte
		db	'_vector_new_',0
STR__VECTOR_VNEW_	label	byte
		db	'_vector_vnew_',0
STR_DELETE	label	byte
		db	'delete',0
STR__VECTOR_DELETE_	label	byte
		db	'_vector_delete_',0
STR__VECTOR_APPLY_	label	byte
		db	'_vector_apply_',0
STR__VECTOR_VAPPLY_	label	byte
		db	'_vector_vapply_',0
STR__FPURE_ERROR_	label	byte
		db	'_fpure_error_',0
STR__NPURE_ERROR_	label	byte
		db	'_npure_error_',0
STR_FAR_FUNC	label	byte
		db	'far_func',0
STR_NEAR_FUNC	label	byte
		db	'near_func',0
STR_DELTA	label	byte
		db	'delta',0
STR_VINDEX	label	byte
		db	'vindex',0
STR_OFFSET	label	byte
		db	'offset',0
STR_PAD		label	byte
		db	'pad',0
		db	0
STR_EMPTY_2	label	byte
		db	0,0
STR__STCON_	label	byte
		db	'_STCON_',0
STR__STDES_	label	byte
		db	'_STDES_',0
STR_VSF		label	byte
		db	'$vsf',0
STR_VSN		label	byte
		db	'$vsn',0
MANGLE_TYPE_CODES	label	byte
		dd	DGROUP:STR_QUEST
		dd	DGROUP:DATA_0DD8
		dd	DGROUP:DATA_0DDB
		dd	DGROUP:DATA_0DDE
		dd	DGROUP:DATA_0DE0
		dd	DGROUP:DATA_0DE3
		dd	DGROUP:DATA_0DE5
		dd	DGROUP:DATA_0DE8
		dd	DGROUP:DATA_0DEA
		dd	DGROUP:DATA_0DED
		dd	DGROUP:DATA_0DEF
		dd	DGROUP:DATA_0DF1
		dd	DGROUP:DATA_0DF3
		dd	DGROUP:STR_QUEST
		dd	DGROUP:DATA_0DF5
		dd	DGROUP:STR_QUEST
		dd	DGROUP:DATA_0DF8
		dd	DGROUP:STR_QUEST
		dd	DGROUP:STR_QUEST
		dd	DGROUP:STR_QUEST
		dd	DGROUP:STR_QUEST
		dd	DGROUP:STR_QUEST
MANGLE_BACKREF_CODES	label	byte
		dd	DGROUP:DATA_0DFB
STR_QUEST	label	byte
		db	3Fh,0
DATA_0DD8	label	byte
		db	7Ah,63h,0
DATA_0DDB	label	byte
		db	75h,63h,0
DATA_0DDE	label	byte
		db	73h,0
DATA_0DE0	label	byte
		db	75h,73h,0
DATA_0DE3	label	byte
		db	69h,0
DATA_0DE5	label	byte
		db	75h,69h,0
DATA_0DE8	label	byte
		db	6Ch,0
DATA_0DEA	label	byte
		db	75h,6Ch,0
DATA_0DED	label	byte
		db	66h,0
DATA_0DEF	label	byte
		db	64h,0
DATA_0DF1	label	byte
		db	67h,0
DATA_0DF3	label	byte
		db	76h,0
DATA_0DF5	label	byte
		db	75h,72h,0
DATA_0DF8	label	byte
		db	75h,70h,0
DATA_0DFB	label	byte
		db	'0123456789abcdefghijklmnopqrstuvwxyz',0
STR_ADD		label	byte
		db	'add',0
STR_SUB		label	byte
		db	'sub',0
STR_MUL		label	byte
		db	'mul',0
STR_DIV		label	byte
		db	'div',0
STR_MOD		label	byte
		db	'mod',0
STR_X		label	byte
		db	78h
STR_OR		label	byte
		db	6Fh,72h,0
STR_AND		label	byte
		db	'and',0
STR_CMP		label	byte
		db	'cmp',0
STR_ASG		label	byte
		db	'asg',0
STR_LSS		label	byte
		db	'lss',0
STR_GTR		label	byte
		db	'gtr',0
STR_RPLU	label	byte
		db	'rplu',0
STR_RMIN	label	byte
		db	'rmin',0
STR_RMUL	label	byte
		db	'rmul',0
STR_RDIV	label	byte
		db	'rdiv',0
STR_RMOD	label	byte
		db	'rmod',0
STR_RXOR	label	byte
		db	'rxor',0
STR_RAND	label	byte
		db	'rand',0
STR_ROR		label	byte
		db	'ror',0
STR_LSH		label	byte
		db	'lsh',0
STR_RSH		label	byte
		db	'rsh',0
STR_RLSH	label	byte
		db	'rlsh',0
STR_RRSH	label	byte
		db	'rrsh',0
STR_EQL		label	byte
		db	'eql',0
STR_NEQ		label	byte
		db	'neq',0
STR_LEQ		label	byte
		db	'leq',0
STR_GEQ		label	byte
		db	'geq',0
STR_LAND	label	byte
		db	'land',0
STR_LOR		label	byte
		db	'lor',0
STR_CALL	label	byte
		db	'call',0
STR_SUBS	label	byte
		db	'subs',0
STR_NEW_2	label	byte
		db	'new',0
STR_DELE	label	byte
		db	'dele',0
STR_AROW	label	byte
		db	'arow',0
STR_COMA	label	byte
		db	'coma',0
STR_ARWM	label	byte
		db	'arwm',0
STR_IND		label	byte
		db	'ind',0
STR_ADR		label	byte
		db	'adr',0
STR_NOT		label	byte
		db	'not',0
STR_INC		label	byte
		db	'inc',0
STR_DEC		label	byte
		db	'dec',0
STR_CTR		label	byte
		db	'ctr',0
STR_DTR		label	byte
		db	'dtr',0
STR_ZYXWVUTSRQPONMLKJIHGFEDC	label	byte
		db	'zyxwvutsrqponmlkjihgfedcba0123456789ABCDEFGHIJKLMNOPQRSTUVWX'
		db	'YZ_',0
STR_LOCAL_DESTRUCTORS	label	byte
		db	'local destructors',0
STR_ARRAY_BOUNDS	label	byte
		db	'Array bounds',0
		db	0
STR_A_MEMBER_FUNCTION	label	byte
		db	'a member function',0
STR_FRIEND_2	label	byte
		db	'friend',0
STR_VIRTUAL_2	label	byte
		db	'virtual',0
STR_OPERATOR	label	byte
		db	'Operator []',0
STR_OPERATOR_2	label	byte
		db	'Operator'
		db	9,5Bh,5Dh,0,0
STR_REFERENCE	label	byte
		db	'reference',0
EMPTY_NAME	label	byte
		db	0,0
STATIC_TEXT	label	byte
		db	'static',0
		db	0
CPP_FRONTEND_HOOK_TABLE	label	byte
		dd	CPP_WRITE_DEBUG_BYTES
		dd	CPP_NEW_BITFIELD_NODE
		dd	CPP_NEW_CONSTANT_NODE
		dd	CPP_NEW_NODE
		dd	CPP_NEW_NODE_WITH_FLAGS
		dd	CPP_PUT_SYMBOL_NAME
		dd	CPP_NEW_TEMPORARY
		dd	CPP_RESET_NODES
		dd	CPP_ENCODE_ASM_SYMBOL
		dd	CPP_COUNT_PARAMETERS
		dd	CPP_FUNCTION_FLAGS
		dd	CPP_DEBUG_PARAMETERS
		dd	CPP_END_COMPILE
		dd	CPP_TYPE_ALIGNMENT
		dd	CPP_FIND_FUNCTION
		dd	CPP_HAS_SIDE_EFFECTS
		dd	CPP_EVAL_PP_CONDITION
		dd	CPP_TRUNCATE_CONSTANT
		dd	CPP_IS_BASED_POINTER
		dd	CPP_IS_STRING_LITERAL
		dd	CPP_CALL_CONVENTION
		dd	CPP_BEGIN_OUTPUT
		dd	CPP_POINTER_MODE
		dd	CPP_BASIC_TYPE
		dd	CPP_DEBUG_GLOBALS
		dd	CPP_DEBUG_SCOPE_START
		dd	CPP_DEBUG_SCOPE_SYMBOLS
		dd	CPP_SYMBOL_OFFSET
		dd	CPP_WRITE_ASM_EXTERNALS
		dd	CPP_WRITE_OBJ_SYMBOLS
		dd	CPP_PARSE_ASM_MEMBER
		dd	CPP_PARSE_ASM_JUMP
		dd	CPP_EXPAND_COMPOUND_ASSIGN
		dd	CPP_EXPAND_POST_INC_DEC
		dd	CPP_SYMBOL_SEGMENT
		dd	CPP_MARK_HAS_FRAME
		dd	CPP_SET_SYMBOL_OFFSET
		dd	CPP_SET_SYMBOL_SEGMENT
		dd	CPP_SET_SYMBOL_REGISTER
		dd	CPP_SET_SYMBOL_VAR_ENTRY
		dd	CPP_DECLARE_RUNTIME_SYMBOL
		dd	CPP_SYMBOL_CLASS
		dd	CPP_LITERAL_SYMBOL
		dd	CPP_ADDRESS_OF
		dd	CPP_TYPE_KIND
		dd	CPP_SYMBOL_ELEMENT_KIND
		dd	CPP_SIZE_OF_TYPE
		dd	CPP_SYMBOL_TYPE
		dd	CPP_SYMBOL_VAR_ENTRY
STR_COLON	label	byte
		db	3Ah,0
STR_ERRORS_IN_COMPILE	label	byte
		db	'*** %d errors in Compile ***'
		db	0Ah,0
STR_FATAL	label	byte
		db	'Fatal',0
STR_IN_FUNCTION	label	byte
		db	' in function %s',0
STR_WARNING	label	byte
		db	'Warning',0
STR_ERROR	label	byte
		db	'Error',0
DIAGNOSTIC_COUNT	label	byte
		db	0,0
STR_FMT_SPACE_STRING	label	byte
		db	' %s',0
STR_FMT_SPACE_LONG	label	byte
		db	' %ld',0
STR_COLON_SPACE	label	byte
		db	3Ah,20h,0
STR_DIAG_NEWLINE	label	byte
		db	0Ah,0
POINTER_QUALIFIER_TEXTS	label	byte
		db	0,0,0,0
_DATA		ends
		end
