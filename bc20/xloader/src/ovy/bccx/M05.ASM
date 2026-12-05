	.286p
	locals
C0BFD0	group	Y0BFD0
C0C040	group	Y0C040
C0C080	group	Y0C080
C0C0B0	group	Y0C0B0
C0C0F0	group	Y0C0F0
C0C120	group	Y0C120
C0C150	group	Y0C150
C0C180	group	Y0C180
C0C1C0	group	Y0C1C0
C0C2C0	group	Y0C2C0
C0C310	group	Y0C310
C0C350	group	Y0C350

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
	end
