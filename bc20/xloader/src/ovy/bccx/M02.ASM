	.286p
	locals
C0BD30	group	Y0BD30
C0BD80	group	Y0BD80
C0BE20	group	Y0BE20
C0BEC0	group	Y0BEC0
C0BEF0	group	Y0BEF0
C0BF60	group	Y0BF60
C0BF90	group	Y0BF90
C0BFD0	group	Y0BFD0
C0C040	group	Y0C040
C0C080	group	Y0C080
C0C0B0	group	Y0C0B0
C0C0F0	group	Y0C0F0

Y0BD30	segment byte public 'CODE'
	assume	cs:C0BD30
	db	10h dup (0)	;@0BD30
FINISH_FUNCTION_STATE:	int	3Fh	;@0BD40
	dw	0BAh	;@0BD42
	db	0
SET_STREAM:	int	3Fh	;@0BD45
	dw	5ACh	;@0BD47
	db	0
APPEND_EXPRESSION_BLOCK:	int	3Fh	;@0BD4A
	dw	338h	;@0BD4C
	db	0
MAKE_EXPRESSION_BLOCK:	int	3Fh	;@0BD4F
	dw	2E6h	;@0BD51
	db	0
APPEND_SCOPE_EXIT_BLOCK:	int	3Fh	;@0BD54
	dw	128h	;@0BD56
	db	0
START_FUNCTION_STATE:	int	3Fh	;@0BD59
	dw	15h	;@0BD5B
	db	0
SPLICE_STATEMENT_CHAIN:	int	3Fh	;@0BD5E
	dw	387h	;@0BD60
	db	0
APPEND_SCOPE_ENTER_BLOCK:	int	3Fh	;@0BD63
	dw	0D7h	;@0BD65
	db	0
REGISTER_SYMBOL_VARIABLE:	int	3Fh	;@0BD68
	dw	4FCh	;@0BD6A
	db	0
EMIT_ZERO_BYTES:	int	3Fh	;@0BD6D
	dw	5C1h	;@0BD6F
	db	0
APPEND_BLOCK_IF_NONZERO:	int	3Fh	;@0BD72
	dw	44Ah	;@0BD74
	db	0
NEW_LABEL_IF_ENABLED:	int	3Fh	;@0BD77
	dw	0	;@0BD79
	db	0
SET_SWITCH_INFO_IF_ENABLED:	int	3Fh	;@0BD7C
	db	9Ah, 1	;@0BD7E
Y0BD30	ends

Y0BD80	segment byte public 'CODE'
	assume	cs:C0BD80
	db	0	;@0BD80
APPEND_SWITCH_BLOCK:	int	3Fh	;@0BD81
	dw	153h	;@0BD83
	db	0
APPEND_JUMP_BLOCK:	int	3Fh	;@0BD86
	dw	2ADh	;@0BD88
	db	0
EMIT_CONST_INIT_VALUE:	int	3Fh	;@0BD8B
	dw	5E2h	;@0BD8D
	db	0
APPEND_JUMP_IF_FALSE_BLOCK:	int	3Fh	;@0BD90
	dw	1B6h	;@0BD92
	db	0
APPEND_JUMP_IF_TRUE_BLOCK:	int	3Fh	;@0BD95
	dw	25Eh	;@0BD97
	db	0
MAKE_JUMP_IF_TRUE_BLOCK:	int	3Fh	;@0BD9A
	dw	204h	;@0BD9C
	db	0
EMIT_BYTE_IF_ENABLED:	int	3Fh	;@0BD9F
	dw	60Fh	;@0BDA1
	db	0
APPEND_RETURN_JUMP_BLOCK:	int	3Fh	;@0BDA4
	dw	402h	;@0BDA6
	db	0
SELECT_SYMBOL_STREAM:	int	3Fh	;@0BDA9
	dw	548h	;@0BDAB
	db	0
MAKE_RETURN_JUMP_BLOCK:	int	3Fh	;@0BDAE
	dw	3A4h	;@0BDB0
	db	0
APPEND_ANALYZED_EXPRESSION:	int	3Fh	;@0BDB3
	dw	496h	;@0BDB5
	db	0
APPEND_BLOCK_AND_MARK:	int	3Fh	;@0BDB8
	dw	46Fh	;@0BDBA
	db	0
	db	0, 0, 0, 0CDh, 3Fh, 0, 0, 60h, 5Ah, 0, 0, 0ADh, 9, 6Ch, 0, 3, 0	;@0BDBD
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
ANALYZE_AND_DECAY:	int	3Fh	;@0BDE0
	dw	982h	;@0BDE2
	db	0
RESOLVE_SYMBOL_REFERENCE:	int	3Fh	;@0BDE5
	dw	0	;@0BDE7
	db	0
ANALYZE_EXPRESSION:	int	3Fh	;@0BDEA
	dw	5F4h	;@0BDEC
	db	0
	db	0, 0CDh, 3Fh, 0, 0, 90h, 64h, 0, 0, 54h, 1Bh, 3Eh, 1, 0Fh, 0, 0	;@0BDEF
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
CHECK_LOGICAL_OP:	int	3Fh	;@0BE10
	dw	16D1h	;@0BE12
	db	0
CHECK_RETURN_VALUE:	int	3Fh	;@0BE15
	dw	0BE1h	;@0BE17
	db	0
CHECK_COMPARISON:	int	3Fh	;@0BE1A
	dw	1840h	;@0BE1C
	db	0
CHECK_ADDITION:	int	3Fh	;@0BE1F
Y0BD80	ends

Y0BE20	segment byte public 'CODE'
	assume	cs:C0BE20
	db	24h, 13h, 0	;@0BE21
CHECK_ASSIGNMENT:	int	3Fh	;@0BE24
	dw	4A0h	;@0BE26
	db	0
CHECK_COMPOUND_ASSIGNMENT:	int	3Fh	;@0BE29
	dw	854h	;@0BE2B
	db	0
CHECK_SUBTRACTION:	int	3Fh	;@0BE2E
	dw	14CDh	;@0BE30
	db	0
CHECK_INITIALIZATION:	int	3Fh	;@0BE33
	dw	6C1h	;@0BE35
	db	0
CHECK_MULTIPLICATIVE_OP:	int	3Fh	;@0BE38
	dw	0D58h	;@0BE3A
	db	0
CHECK_DOT_MEMBER:	int	3Fh	;@0BE3D
	dw	10EEh	;@0BE3F
	db	0
ELIDE_COPY_ASSIGN:	int	3Fh	;@0BE42
	dw	3A4h	;@0BE44
	db	0
CHECK_INTEGRAL_OP:	int	3Fh	;@0BE47
	dw	0E5Dh	;@0BE49
	db	0
CHECK_SUBSCRIPT:	int	3Fh	;@0BE4C
	dw	0F13h	;@0BE4E
	db	0
ANALYZE_COMMA_EXPR:	int	3Fh	;@0BE51
	dw	19FFh	;@0BE53
	db	0
CHECK_POINTER_INDIRECTION:	int	3Fh	;@0BE56
	dw	1164h	;@0BE58
	db	0
	db	0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 30h, 81h, 0, 0, 0FBh, 0Ah, 88h	;@0BE5B
	db	0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
CHECK_CALL_ARGUMENTS:	int	3Fh	;@0BE80
	dw	634h	;@0BE82
	db	0
ANALYZE_CALL:	int	3Fh	;@0BE85
	dw	0A50h	;@0BE87
	db	0
REPORT_ARGUMENT_MISMATCH:	int	3Fh	;@0BE8A
	dw	3BFh	;@0BE8C
	db	0
	db	0, 0CDh, 3Fh, 0, 0, 0C0h, 8Ch, 0, 0, 0C6h, 0Ch, 64h, 0, 6, 0, 0	;@0BE8F
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
BUILD_UNARY_ARITH:	int	3Fh	;@0BEB0
	dw	0A1Ah	;@0BEB2
	db	0
BUILD_ADDRESS_OF:	int	3Fh	;@0BEB5
	dw	3ADh	;@0BEB7
	db	0
BUILD_DEREF:	int	3Fh	;@0BEBA
	dw	0E9h	;@0BEBC
	db	0
BUILD_LOGICAL_NOT:	int	3Fh	;@0BEBF
Y0BE20	ends

Y0BEC0	segment byte public 'CODE'
	assume	cs:C0BEC0
	db	0C6h, 0Bh, 0	;@0BEC1
BUILD_COMPLEMENT:	int	3Fh	;@0BEC4
	dw	0AFAh	;@0BEC6
	db	0
BUILD_INCDEC:	int	3Fh	;@0BEC9
	dw	902h	;@0BECB
	db	0
	db	0, 0, 0CDh, 3Fh, 0, 0, 0F0h, 99h, 0, 0, 9Eh, 10h, 6Ch, 0, 0Eh	;@0BECE
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0BEC0	ends

Y0BEF0	segment byte public 'CODE'
	assume	cs:C0BEF0
CONVERT_EXPR_TO_TYPE:	int	3Fh	;@0BEF0
	dw	29Fh	;@0BEF2
	db	0
CHECK_CAST:	int	3Fh	;@0BEF5
	dw	8AAh	;@0BEF7
	db	0
MAKE_ADDRESS_OF:	int	3Fh	;@0BEFA
	dw	287h	;@0BEFC
	db	0
USUAL_ARITHMETIC_CONVERSIONS:	int	3Fh	;@0BEFF
	dw	0AB3h	;@0BF01
	db	0
IS_MODIFIABLE_NODE:	int	3Fh	;@0BF04
	dw	70Dh	;@0BF06
	db	0
IS_BIT_FIELD_NODE:	int	3Fh	;@0BF09
	dw	755h	;@0BF0B
	db	0
MAKE_DEREFERENCE:	int	3Fh	;@0BF0E
	dw	53h	;@0BF10
	db	0
BALANCE_BINARY_OPERANDS:	int	3Fh	;@0BF13
	dw	0CBFh	;@0BF15
	db	0
CONVERT_TO_RVALUE:	int	3Fh	;@0BF18
	dw	5C8h	;@0BF1A
	db	0
APPLY_BASED_POINTER:	int	3Fh	;@0BF1D
	dw	101Ch	;@0BF1F
	db	0
DECAY_TO_POINTER:	int	3Fh	;@0BF22
	dw	49Eh	;@0BF24
	db	0
ENUM_UNDERLYING_TYPE:	int	3Fh	;@0BF27
	dw	5EAh	;@0BF29
	db	0
NODE_ENUM_TO_INT:	int	3Fh	;@0BF2C
	dw	610h	;@0BF2E
	db	0
MAKE_DEREF_NODE:	int	3Fh	;@0BF31
	dw	0	;@0BF33
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0, 0ABh, 0, 0, 0A0h	;@0BF36
	db	26h, 0D8h, 2, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0
Y0BEF0	ends

Y0BF60	segment byte public 'CODE'
	assume	cs:C0BF60
RELEASE_SCOPE_OBJECTS:	int	3Fh	;@0BF60
	dw	0	;@0BF62
	db	0
PARSE_STATEMENT_LIST:	int	3Fh	;@0BF65
	dw	24DDh	;@0BF67
	db	0
CHECK_UNDEFINED_LABELS:	int	3Fh	;@0BF6A
	dw	0E08h	;@0BF6C
	db	0
PARSE_DECLARATION:	int	3Fh	;@0BF6F
	dw	496h	;@0BF71
	db	0
PARSE_FUNCTION_BODY:	int	3Fh	;@0BF74
	dw	25CFh	;@0BF76
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 80h, 0D4h, 0, 0, 37h, 10h	;@0BF79
	db	8Ah, 0, 1, 0, 0, 0
Y0BF60	ends

Y0BF90	segment byte public 'CODE'
	assume	cs:C0BF90
	db	10h dup (0)	;@0BF90
INIT_PARSER:	int	3Fh	;@0BFA0
	dw	0E75h	;@0BFA2
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 50h, 0E5h, 0	;@0BFA5
	db	0, 2Dh, 6, 8, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0
Y0BF90	ends

Y0BFD0	segment byte public 'CODE'
	assume	cs:C0BFD0
TYPES_COMPATIBLE:	int	3Fh	;@0BFD0
	dw	156h	;@0BFD2
	db	0
MAKE_POINTER_TYPE:	int	3Fh	;@0BFD5
	dw	0	;@0BFD7
	db	0
TYPE_ALIGNMENT:	int	3Fh	;@0BFDA
	dw	547h	;@0BFDC
	db	0
TYPE_SIZE:	int	3Fh	;@0BFDF
	dw	570h	;@0BFE1
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 90h, 0EBh	;@0BFE4
	db	0, 0, 77h, 8, 0D4h, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0
PARSE_MEMBER_INITIALIZERS:	int	3Fh	;@0C010
	dw	30Bh	;@0C012
	db	0
COMPILE_CONSTRUCTOR:	int	3Fh	;@0C015
	dw	4E0h	;@0C017
	db	0
COMPILE_DESTRUCTOR:	int	3Fh	;@0C01A
	dw	764h	;@0C01C
	db	0
	db	0, 0CDh, 3Fh, 0, 0, 0E0h, 0F4h, 0, 0, 0C7h, 0Ch, 72h, 0, 1, 0	;@0C01F
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0BFD0	ends

Y0C040	segment byte public 'CODE'
	assume	cs:C0C040
DECLARE_IMPLICIT_MEMBERS:	int	3Fh	;@0C040
	dw	821h	;@0C042
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 20h, 2, 1, 0	;@0C045
	db	0F0h, 10h, 0B6h, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0
FLUSH_PENDING_INITIALIZERS:	int	3Fh	;@0C070
	dw	2DDh	;@0C072
	db	0
PROCESS_DEFERRED_DECLS:	int	3Fh	;@0C075
	dw	1072h	;@0C077
	db	0
	db	6 dup (0)	;@0C07A
Y0C040	ends

Y0C080	segment byte public 'CODE'
	assume	cs:C0C080
	db	0CDh, 3Fh, 0, 0, 0D0h, 13h, 1, 0, 19h, 0Ch, 0Ch, 0, 5, 0, 0, 0	;@0C080
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
MANGLE_MEMBER_NAME:	int	3Fh	;@0C0A0
	dw	0B95h	;@0C0A2
	db	0
APPEND_DECIMAL:	int	3Fh	;@0C0A5
	dw	0A0h	;@0C0A7
	db	0
MANGLE_SYMBOL_NAME:	int	3Fh	;@0C0AA
	dw	0B69h	;@0C0AC
	db	0
MANGLE_FUNCTION_PREFIX:	int	3Fh	;@0C0AF
Y0C080	ends

Y0C0B0	segment byte public 'CODE'
	assume	cs:C0C0B0
	db	0DAh, 8, 0	;@0C0B1
MANGLE_PLAIN_NAME:	int	3Fh	;@0C0B4
	dw	1BEh	;@0C0B6
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0, 20h, 1, 0, 51h, 21h, 0A4h	;@0C0B9
	db	1, 2Bh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
BCC_MEMBER_LOOKUP:	int	3Fh	;@0C0E0
	dw	0BB1h	;@0C0E2
	db	0
BUILD_VBASE_ADDRESS:	int	3Fh	;@0C0E5
	dw	249h	;@0C0E7
	db	0
COPY_PARAM_QUALIFIERS:	int	3Fh	;@0C0EA
	dw	1271h	;@0C0EC
	db	0
BUILD_BASE_INITS:	int	3Fh	;@0C0EF
Y0C0B0	ends

Y0C0F0	segment byte public 'CODE'
	assume	cs:C0C0F0
	db	0B1h, 19h, 0	;@0C0F1
BUILD_DESTRUCTOR_BODY:	int	3Fh	;@0C0F4
	dw	95Ah	;@0C0F6
	db	0
ALLOC_INIT_ENTRY:	int	3Fh	;@0C0F9
	dw	191Eh	;@0C0FB
	db	0
FIND_COPY_CTOR:	int	3Fh	;@0C0FE
	dw	1245h	;@0C100
	db	0
BUILD_VBASE_INITS:	int	3Fh	;@0C103
	dw	1C5Ah	;@0C105
	db	0
SAME_SIGNATURE:	int	3Fh	;@0C108
	dw	14AFh	;@0C10A
	db	0
DESTRUCTOR_CALL_FLAGS:	int	3Fh	;@0C10D
	dw	799h	;@0C10F
	db	0
QUEUE_DEFERRED_SYMBOL:	int	3Fh	;@0C112
	dw	6Dh	;@0C114
	db	0
BUILD_DESTRUCTOR_CALL:	int	3Fh	;@0C117
	dw	312h	;@0C119
	db	0
BUILD_CONSTRUCTOR_CALL:	int	3Fh	;@0C11C
	db	0CDh, 0Ch	;@0C11E
Y0C0F0	ends
	end
