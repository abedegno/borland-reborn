	.286p
	locals
C0C120	group	Y0C120
C0C150	group	Y0C150
C0C180	group	Y0C180
C0C1C0	group	Y0C1C0
C0C2C0	group	Y0C2C0
C0C310	group	Y0C310
C0C350	group	Y0C350
C0C3A0	group	Y0C3A0
C0C3E0	group	Y0C3E0
C0C420	group	Y0C420
C0C470	group	Y0C470
C0C4A0	group	Y0C4A0

Y0C120	segment byte public 'CODE'
	assume	cs:C0C120
	db	0	;@0C120
BUILD_TEMP_DESTRUCTORS:	int	3Fh	;@0C121
	dw	71Ah	;@0C123
	db	0
IS_UNIQUE_BASE:	int	3Fh	;@0C126
	dw	1084h	;@0C128
	db	0
BUILD_VBASE_DTORS:	int	3Fh	;@0C12B
	dw	8D6h	;@0C12D
	db	0
FIND_COPY_ASSIGN:	int	3Fh	;@0C130
	dw	125Bh	;@0C132
	db	0
COPY_MEMBER_RECORD:	int	3Fh	;@0C135
	dw	0C18h	;@0C137
	db	0
BUILD_THIS_ALLOC_IF_NULL:	int	3Fh	;@0C13A
	dw	892h	;@0C13C
	db	0
LIST_CONTAINS_VALUE:	int	3Fh	;@0C13F
	dw	2Dh	;@0C141
	db	0
REGISTER_TEMP_DESTRUCTOR:	int	3Fh	;@0C144
	dw	64Fh	;@0C146
	db	0
BCC_TYPE_PRED:	int	3Fh	;@0C149
	dw	1416h	;@0C14B
	db	0
ADD_THIS_PARAMETER:	int	3Fh	;@0C14E
Y0C120	ends

Y0C150	segment byte public 'CODE'
	assume	cs:C0C150
	db	0CAh, 13h, 0	;@0C150
BUILD_THIS_ALLOCATION:	int	3Fh	;@0C153
	dw	7F3h	;@0C155
	db	0
BUILD_SPECIAL_MEMBER_CALL:	int	3Fh	;@0C158
	dw	0C68h	;@0C15A
	db	0
FIND_DEFAULT_CTOR:	int	3Fh	;@0C15D
	dw	10ECh	;@0C15F
	db	0
IS_BASE_CLASS:	int	3Fh	;@0C162
	dw	0F2Dh	;@0C164
	db	0
IS_UNIQUE_NONVIRTUAL_BASE:	int	3Fh	;@0C167
	dw	1013h	;@0C169
	db	0
BUILD_BASE_CONSTRUCTOR_CALL:	int	3Fh	;@0C16C
	dw	0D16h	;@0C16E
	db	0
FREE_PARAM_LIST:	int	3Fh	;@0C171
	dw	0	;@0C173
	db	0
BUILD_BASE_ADDRESS:	int	3Fh	;@0C176
	dw	1D0h	;@0C178
	db	0
BUILD_THIS_NODE:	int	3Fh	;@0C17B
	dw	0B33h	;@0C17D
	db	0
Y0C150	ends

Y0C180	segment byte public 'CODE'
	assume	cs:C0C180
BUILD_INIT_CALL:	int	3Fh	;@0C180
	dw	0D7Ah	;@0C182
	db	0
BUILD_MEMBER_INITS:	int	3Fh	;@0C185
	dw	1788h	;@0C187
	db	0
COLLECT_VBASES:	int	3Fh	;@0C18A
	dw	1711h	;@0C18C
	db	0
CREATE_PARAM_RECORD:	int	3Fh	;@0C18F
	dw	12FBh	;@0C191
	db	0
ADD_HIDDEN_PARAMETER:	int	3Fh	;@0C194
	dw	20FDh	;@0C196
	db	0
ADD_UNIQUE_PARAM:	int	3Fh	;@0C199
	dw	2062h	;@0C19B
	db	0
FREE_PARAM_ITEM:	int	3Fh	;@0C19E
	dw	20E9h	;@0C1A0
	db	0
CANNOT_CONVERT_TYPES:	int	3Fh	;@0C1A3
	dw	14Ch	;@0C1A5
	db	0
ALLOC_TEMP_ENTRY:	int	3Fh	;@0C1A8
	dw	621h	;@0C1AA
	db	0
BUILD_VPTR_INITS:	int	3Fh	;@0C1AD
	dw	1F51h	;@0C1AF
	db	0
FREE_TEMP_ENTRY:	int	3Fh	;@0C1B2
	dw	63Bh	;@0C1B4
	db	0
	db	9 dup (0)	;@0C1B7
Y0C180	ends

Y0C1C0	segment byte public 'CODE'
	assume	cs:C0C1C0
	db	0CDh, 3Fh, 0, 0, 10h, 43h, 1, 0, 9Eh, 1Fh, 72h, 1, 8, 0, 0, 0	;@0C1C0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
PARSE_FUNCTION_DECLARATOR:	int	3Fh	;@0C1E0
	dw	85Ch	;@0C1E2
	db	0
PARSE_POINTER_DECLARATOR:	int	3Fh	;@0C1E5
	dw	4CEh	;@0C1E7
	db	0
STRIP_CV_QUALIFIERS:	int	3Fh	;@0C1EA
	dw	18F4h	;@0C1EC
	db	0
NEW_RECORD_TYPE:	int	3Fh	;@0C1EF
	dw	1255h	;@0C1F1
	db	0
PARSE_DECL_SPECIFIERS:	int	3Fh	;@0C1F4
	dw	1D67h	;@0C1F6
	db	0
ADD_CV_QUALIFIERS:	int	3Fh	;@0C1F9
	dw	1853h	;@0C1FB
	db	0
PARSE_DECLARATOR:	int	3Fh	;@0C1FE
	dw	0E49h	;@0C200
	db	0
PARSE_TYPE_MODIFIERS:	int	3Fh	;@0C203
	dw	0CE8h	;@0C205
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 30h, 64h, 1, 0, 94h, 3	;@0C208
	db	20h, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0
DEFINE_HUGE_DATA_SEGMENTS:	int	3Fh	;@0C230
	dw	0FAh	;@0C232
	db	0
EMIT_HUGE_DATA:	int	3Fh	;@0C235
	dw	140h	;@0C237
	db	0
NEXT_DATA_BANK:	int	3Fh	;@0C23A
	dw	2CEh	;@0C23C
	db	0
EMIT_DATA_SPANS:	int	3Fh	;@0C23F
	dw	304h	;@0C241
	db	0
BEGIN_ARRAY_DATA:	int	3Fh	;@0C244
	dw	234h	;@0C246
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0F0h, 67h, 1, 0, 0B1h, 15h	;@0C249
	db	90h, 1, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0
TRY_BINARY_OPERATOR_CALL:	int	3Fh	;@0C270
	dw	7B4h	;@0C272
	db	0
VIRTUAL_TABLE_ENTRY:	int	3Fh	;@0C275
	dw	30Bh	;@0C277
	db	0
CONVERT_ARGUMENT:	int	3Fh	;@0C27A
	dw	1063h	;@0C27C
	db	0
PREPARE_CALL:	int	3Fh	;@0C27F
	dw	0EF5h	;@0C281
	db	0
LOWER_VIRTUAL_CALL:	int	3Fh	;@0C284
	dw	387h	;@0C286
	db	0
TRY_UNARY_OPERATOR_CALL:	int	3Fh	;@0C289
	dw	603h	;@0C28B
	db	0
DEFAULT_ARGUMENT:	int	3Fh	;@0C28E
	dw	1580h	;@0C290
	db	0
RESOLVE_OVERLOADED_CALL:	int	3Fh	;@0C293
	dw	1D1h	;@0C295
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 40h, 7Fh, 1, 0, 0CEh	;@0C298
	db	9, 0BEh, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0
Y0C1C0	ends

Y0C2C0	segment byte public 'CODE'
	assume	cs:C0C2C0
PARSE_NEW_EXPRESSION:	int	3Fh	;@0C2C0
	dw	8BCh	;@0C2C2
	db	0
PARSE_TYPE_CONSTRUCTOR_CALL:	int	3Fh	;@0C2C5
	dw	7E6h	;@0C2C7
	db	0
PARSE_QUALIFIED_NAME:	int	3Fh	;@0C2CA
	dw	2A1h	;@0C2CC
	db	0
	int	3Fh	;@0C2CF
	dw	0	;@0C2D1
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0D0h, 89h	;@0C2D4
	db	1, 0, 0A7h, 9, 9Ch, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0
ANALYZE_TEMP_OBJECT_NODE:	int	3Fh	;@0C300
	dw	20Fh	;@0C302
	db	0
CONVERT_CLASS_TO_INTEGRAL:	int	3Fh	;@0C305
	dw	7FFh	;@0C307
	db	0
CONVERT_CLASS_TO_SCALAR:	int	3Fh	;@0C30A
	dw	84Eh	;@0C30C
	db	0
CAST_EXPRESSION:	int	3Fh	;@0C30F
Y0C2C0	ends

Y0C310	segment byte public 'CODE'
	assume	cs:C0C310
	db	3Fh, 2, 0	;@0C311
	int	3Fh	;@0C314
	dw	0	;@0C316
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 20h, 94h, 1, 0, 0BBh, 1Dh	;@0C319
	db	52h, 2, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0
CHECK_CPP_ASSIGNMENT:	int	3Fh	;@0C340
	dw	0	;@0C342
	db	0
ANALYZE_NEW_EXPRESSION:	int	3Fh	;@0C345
	dw	169Fh	;@0C347
	db	0
ANALYZE_DELETE_EXPRESSION:	int	3Fh	;@0C34A
	dw	1B26h	;@0C34C
	db	0
COMPARE_MEMBER_POINTERS:	int	3Fh	;@0C34F
Y0C310	ends

Y0C350	segment byte public 'CODE'
	assume	cs:C0C350
	db	81h, 13h, 0	;@0C351
CHECK_CPP_INITIALIZATION:	int	3Fh	;@0C354
	dw	27Eh	;@0C356
	db	0
ANALYZE_MEMBER_SELECT:	int	3Fh	;@0C359
	dw	0D18h	;@0C35B
	db	0
CHECK_CPP_RETURN_VALUE:	int	3Fh	;@0C35E
	dw	7A4h	;@0C360
	db	0
ANALYZE_DOT_STAR:	int	3Fh	;@0C363
	dw	1133h	;@0C365
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 30h, 0B4h, 1, 0, 8Eh	;@0C368
	db	2, 22h, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0
CHECK_FILE_SYMBOLS:	int	3Fh	;@0C390
	dw	286h	;@0C392
	db	0
	db	0Bh dup (0)	;@0C395
Y0C350	ends

Y0C3A0	segment byte public 'CODE'
	assume	cs:C0C3A0
	db	0CDh, 3Fh, 0, 0, 0E0h, 0B6h, 1, 0, 0EBh, 1, 24h, 0, 2, 0, 0, 0	;@0C3A0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
MAKE_MEMBER_POINTER:	int	3Fh	;@0C3C0
	dw	0	;@0C3C2
	db	0
MAKE_INITIALIZED_TEMP:	int	3Fh	;@0C3C5
	dw	160h	;@0C3C7
	db	0
	db	0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0F0h, 0B8h, 1, 0, 32h, 1, 1Ch	;@0C3CA
	db	0, 2, 0, 0, 0
Y0C3A0	ends

Y0C3E0	segment byte public 'CODE'
	assume	cs:C0C3E0
	db	10h dup (0)	;@0C3E0
FIND_NAMED_FUNCTION_PREPARED:	int	3Fh	;@0C3F0
	dw	0C8h	;@0C3F2
	db	0
EVAL_CONSTANT_CONDITION:	int	3Fh	;@0C3F5
	dw	0	;@0C3F7
	db	0
	db	0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 40h, 0BAh, 1, 0, 17h, 3, 0Eh	;@0C3FA
	db	0, 0Bh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0C3E0	ends

Y0C420	segment byte public 'CODE'
	assume	cs:C0C420
SKIP_TO_SYNC_TOKEN:	int	3Fh	;@0C420
	dw	1FAh	;@0C422
	db	0
SKIP_BRACE_GROUP:	int	3Fh	;@0C425
	dw	21Eh	;@0C427
	db	0
NAME_TEXT_COPY:	int	3Fh	;@0C42A
	dw	268h	;@0C42C
	db	0
REPORT_NAME_DIAGNOSTIC:	int	3Fh	;@0C42F
	dw	17Fh	;@0C431
	db	0
REPORT_TOKEN_DIAGNOSTIC:	int	3Fh	;@0C434
	dw	1A5h	;@0C436
	db	0
REPORT_CURRENT_TOKEN:	int	3Fh	;@0C439
	dw	1E7h	;@0C43B
	db	0
REPORT_DIAGNOSTIC:	int	3Fh	;@0C43E
	dw	13Ch	;@0C440
	db	0
REPORT_DIAGNOSTIC_LINE:	int	3Fh	;@0C443
	dw	15Eh	;@0C445
	db	0
MEMBER_NAME_TEXT:	int	3Fh	;@0C448
	dw	2EDh	;@0C44A
	db	0
SYMBOL_NAME_TEXT:	int	3Fh	;@0C44D
	dw	2C3h	;@0C44F
	db	0
REPORT_DIAGNOSTIC_AT:	int	3Fh	;@0C452
	dw	4Eh	;@0C454
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 70h, 0BDh, 1, 0, 0B3h	;@0C457
	db	3, 34h, 0, 2, 0, 0, 0
Y0C420	ends

Y0C470	segment byte public 'CODE'
	assume	cs:C0C470
	db	10h dup (0)	;@0C470
COMPILE_INLINE_BODY:	int	3Fh	;@0C480
	dw	1BAh	;@0C482
	db	0
RECORD_INLINE_BODY:	int	3Fh	;@0C485
	dw	0	;@0C487
	db	0
	db	0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 60h, 0C1h, 1, 0, 69h, 9, 6Eh	;@0C48A
	db	0, 5, 0, 0, 0
Y0C470	ends

Y0C4A0	segment byte public 'CODE'
	assume	cs:C0C4A0
	db	10h dup (0)	;@0C4A0
BEGIN_FUNCTION_BODY:	int	3Fh	;@0C4B0
	dw	74Fh	;@0C4B2
	db	0
END_FUNCTION_BODY:	int	3Fh	;@0C4B5
	dw	8EEh	;@0C4B7
	db	0
DECLARE_PARAMETERS:	int	3Fh	;@0C4BA
	dw	51Ah	;@0C4BC
	db	0
DECLARE_HIDDEN_RETURN_PARAM:	int	3Fh	;@0C4BF
	dw	6BAh	;@0C4C1
	db	0
COMPILE_FUNCTION_DEFINITION:	int	3Fh	;@0C4C4
	dw	294h	;@0C4C6
	db	0
	db	7 dup (0)	;@0C4C9
Y0C4A0	ends
	end
