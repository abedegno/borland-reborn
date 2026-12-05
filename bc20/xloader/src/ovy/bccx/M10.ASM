	.286p
	locals
C0D1D0	group	Y0D1D0
C0D200	group	Y0D200
C0D240	group	Y0D240
C0D270	group	Y0D270
C0D2A0	group	Y0D2A0
C0D300	group	Y0D300
C0D370	group	Y0D370
C0D3A0	group	Y0D3A0
C0D3E0	group	Y0D3E0
C0D480	group	Y0D480
C0D4B0	group	Y0D4B0
C0D520	group	Y0D520

Y0D1D0	segment byte public 'CODE'
	assume	cs:C0D1D0
	db	3, 1Eh, 0	;@0D1D1
BCC_STMT_BUILD:	int	3Fh	;@0D1D4
	dw	147h	;@0D1D6
	db	0
STBEGIN:	int	3Fh	;@0D1D9
	dw	1CF8h	;@0D1DB
	db	0
STINIT:	int	3Fh	;@0D1DE
	dw	1F8Fh	;@0D1E0
	db	0
BCC_STATEMENT_MAIN:	int	3Fh	;@0D1E3
	dw	0	;@0D1E5
	db	0
_REPORT_AND_SKIP:	int	3Fh	;@0D1E8
	dw	0EEFh	;@0D1EA
	db	0
BCC_STMT_ADD_FIELD:	int	3Fh	;@0D1ED
	dw	1D24h	;@0D1EF
	db	0
BCC_STMT_BIND_FIELD:	int	3Fh	;@0D1F2
	dw	1C5Dh	;@0D1F4
	db	0
	db	9 dup (0)	;@0D1F7
Y0D1D0	ends

Y0D200	segment byte public 'CODE'
	assume	cs:C0D200
	db	0CDh, 3Fh, 0, 0, 20h, 0EFh, 3, 0, 0D3h, 2Eh, 68h, 1, 0Eh, 0, 0	;@0D200
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
TYPECHECK_OPERATOR:	int	3Fh	;@0D220
	dw	1E42h	;@0D222
	db	0
PARSE_CONSTANT_EXPR:	int	3Fh	;@0D225
	dw	0DB0h	;@0D227
	db	0
PARSE_EXPRESSION:	int	3Fh	;@0D22A
	dw	0	;@0D22C
	db	0
STBIN9:	int	3Fh	;@0D22F
	dw	2E97h	;@0D231
	db	0
STBIN10:	int	3Fh	;@0D234
	dw	2EBCh	;@0D236
	db	0
PARSE_TYPE_NAME_PAREN:	int	3Fh	;@0D239
	dw	0D31h	;@0D23B
	db	0
IS_ADDRESSABLE_EXPR:	int	3Fh	;@0D23E
Y0D200	ends

Y0D240	segment byte public 'CODE'
	assume	cs:C0D240
	db	1Eh, 2Dh, 0	;@0D240
STCVTD:	int	3Fh	;@0D243
	dw	1DAFh	;@0D245
	db	0
STCVTA:	int	3Fh	;@0D248
	dw	1BF7h	;@0D24A
	db	0
APPLY_BASED_POINTER_C:	int	3Fh	;@0D24D
	dw	2DEFh	;@0D24F
	db	0
STASSIGN:	int	3Fh	;@0D252
	dw	1179h	;@0D254
	db	0
STCVT8:	int	3Fh	;@0D257
	dw	1BACh	;@0D259
	db	0
STBIN3:	int	3Fh	;@0D25C
	dw	2ABFh	;@0D25E
	db	0
STCVTC:	int	3Fh	;@0D261
	dw	1D46h	;@0D263
	db	0
	db	0Ah dup (0)	;@0D266
Y0D240	ends

Y0D270	segment byte public 'CODE'
	assume	cs:C0D270
	db	0CDh, 3Fh, 0, 0, 0B0h, 1Fh, 4, 0, 7Bh, 0, 8, 0, 2, 0, 0, 0, 0	;@0D270
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
PARSE_PP_IF_EXPRESSION:	int	3Fh	;@0D290
	dw	0	;@0D292
	db	0
FIND_NAMED_FUNCTION:	int	3Fh	;@0D295
	dw	0Eh	;@0D297
	db	0
	db	6 dup (0)	;@0D29A
Y0D270	ends

Y0D2A0	segment byte public 'CODE'
	assume	cs:C0D2A0
	db	0CDh, 3Fh, 0, 0, 40h, 20h, 4, 0, 4Ah, 19h, 4Ch, 0, 5, 0, 0, 0	;@0D2A0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
LOG2_POWER_OF_TWO:	int	3Fh	;@0D2C0
	dw	164Bh	;@0D2C2
	db	0
NARROW_FAR_POINTER:	int	3Fh	;@0D2C5
	dw	16A0h	;@0D2C7
	db	0
FOLD_CONSTANT_NODE:	int	3Fh	;@0D2CA
	dw	0A26h	;@0D2CC
	db	0
FOLD_EXPRESSION:	int	3Fh	;@0D2CF
	dw	2E2h	;@0D2D1
	db	0
	int	3Fh	;@0D2D4
	dw	0	;@0D2D6
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0F0h, 39h, 4, 0, 7Bh, 0Eh	;@0D2D9
	db	4Ah, 0, 17h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0
Y0D2A0	ends

Y0D300	segment byte public 'CODE'
	assume	cs:C0D300
SET_SYMBOL_FLAG_20:	int	3Fh	;@0D300
	dw	0D95h	;@0D302
	db	0
BUILD_SYMBOL_OPERAND:	int	3Fh	;@0D305
	dw	0B87h	;@0D307
	db	0
LOOKUP_SYMBOL:	int	3Fh	;@0D30A
	dw	43h	;@0D30C
	db	0
GET_SYMBOL_WORD_10:	int	3Fh	;@0D30F
	dw	0E42h	;@0D311
	db	0
LOOKUP_MEMBER:	int	3Fh	;@0D314
	dw	8F5h	;@0D316
	db	0
SET_SYMBOL_OFFSET:	int	3Fh	;@0D319
	dw	0DD3h	;@0D31B
	db	0
WARN_UNUSED_SYMBOLS:	int	3Fh	;@0D31E
	dw	771h	;@0D320
	db	0
SET_SYMBOL_SEGMENT:	int	3Fh	;@0D323
	dw	0DEAh	;@0D325
	db	0
SET_SYMBOL_WORD_10:	int	3Fh	;@0D328
	dw	0E01h	;@0D32A
	db	0
GET_SYMBOL_KIND:	int	3Fh	;@0D32D
	dw	0E18h	;@0D32F
	db	0
GET_SYMBOL_TYPE:	int	3Fh	;@0D332
	dw	0E2Eh	;@0D334
	db	0
GET_STRING_LITERAL_SYMBOL:	int	3Fh	;@0D337
	dw	0E73h	;@0D339
	db	0
GET_SYMBOL_OFFSET:	int	3Fh	;@0D33C
	dw	0DABh	;@0D33E
	db	0
SET_SYMBOL_SEGMENT_FLAGGED:	int	3Fh	;@0D341
	dw	0E56h	;@0D343
	db	0
BCC_STMT_FIND2:	int	3Fh	;@0D346
	dw	0DDh	;@0D348
	db	0
DECLARE_NAMED_GLOBAL:	int	3Fh	;@0D34B
	dw	0C84h	;@0D34D
	db	0
SYMBOL_ELEMENT_KIND:	int	3Fh	;@0D350
	dw	0D68h	;@0D352
	db	0
GET_SYMBOL_SEGMENT:	int	3Fh	;@0D355
	dw	0DBFh	;@0D357
	db	0
DECLARE_SYMBOL:	int	3Fh	;@0D35A
	dw	16Bh	;@0D35C
	db	0
ADD_STRUCT_MEMBER:	int	3Fh	;@0D35F
	dw	0AF5h	;@0D361
	db	0
CREATE_SCOPE:	int	3Fh	;@0D364
	dw	0	;@0D366
	db	0
WARN_USE_BEFORE_ASSIGN:	int	3Fh	;@0D369
	dw	0D3Bh	;@0D36B
	db	0
DECLARE_UNNAMED_SYMBOL:	int	3Fh	;@0D36E
Y0D300	ends

Y0D370	segment byte public 'CODE'
	assume	cs:C0D370
	db	1Bh, 0Dh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh	;@0D370
	db	0, 0, 0C0h, 48h, 4, 0, 4Fh, 18h, 52h, 1, 3, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0D370	ends

Y0D3A0	segment byte public 'CODE'
	assume	cs:C0D3A0
PARSE_BLOCK_BODY:	int	3Fh	;@0D3A0
	dw	0	;@0D3A2
	db	0
CHECK_EXPRESSION_EFFECT:	int	3Fh	;@0D3A5
	dw	14C3h	;@0D3A7
	db	0
MARK_SYMBOLS_REFERENCED:	int	3Fh	;@0D3AA
	dw	15CCh	;@0D3AC
	db	0
	db	0, 0CDh, 3Fh, 0, 0, 80h, 62h, 4, 0, 89h, 0Fh, 34h, 0, 0Fh, 0, 0	;@0D3AF
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
NEW_REAL_CONSTANT_NODE:	int	3Fh	;@0D3D0
	dw	1E3h	;@0D3D2
	db	0
NEW_EXPR_LEAF:	int	3Fh	;@0D3D5
	dw	94h	;@0D3D7
	db	0
NEW_EXPR_NODE:	int	3Fh	;@0D3DA
	dw	24h	;@0D3DC
	db	0
EXPAND_COMPOUND_ASSIGN:	int	3Fh	;@0D3DF
Y0D3A0	ends

Y0D3E0	segment byte public 'CODE'
	assume	cs:C0D3E0
	db	30h, 0Bh, 0	;@0D3E1
NARROW_INTEGER_EXPR:	int	3Fh	;@0D3E4
	dw	0AA4h	;@0D3E6
	db	0
SEG_PTR_FROM_FAR_ADJUST:	int	3Fh	;@0D3E9
	dw	0EFEh	;@0D3EB
	db	0
IS_ADDRESSABLE_NODE:	int	3Fh	;@0D3EE
	dw	0AFBh	;@0D3F0
	db	0
EXPR_POOL_IS_RESET:	int	3Fh	;@0D3F3
	dw	0	;@0D3F5
	db	0
RESET_EXPR_POOL:	int	3Fh	;@0D3F8
	dw	13h	;@0D3FA
	db	0
NEW_CONSTANT_EXPR:	int	3Fh	;@0D3FD
	dw	175h	;@0D3FF
	db	0
NEW_BITFIELD_NODE:	int	3Fh	;@0D402
	dw	248h	;@0D404
	db	0
NEW_EXPR_NODE_MODE:	int	3Fh	;@0D407
	dw	103h	;@0D409
	db	0
TREE_HAS_SIDE_EFFECTS:	int	3Fh	;@0D40C
	dw	0E3Dh	;@0D40E
	db	0
CONVERT_EXPRESSION_TYPE:	int	3Fh	;@0D411
	dw	2A9h	;@0D413
	db	0
EXPAND_POST_INC_DEC:	int	3Fh	;@0D416
	dw	0B88h	;@0D418
	db	0
	db	0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 50h, 72h, 4, 0, 46h, 0Dh, 7Ah	;@0D41B
	db	0, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
BCC_STMT_BEGIN:	int	3Fh	;@0D440
	dw	60h	;@0D442
	db	0
BCC_STMT_BIND_TYPE:	int	3Fh	;@0D445
	dw	983h	;@0D447
	db	0
PARSE_PARAMETER_LIST:	int	3Fh	;@0D44A
	dw	5E6h	;@0D44C
	db	0
PARSE_PARAM_DECLARATOR:	int	3Fh	;@0D44F
	dw	31h	;@0D451
	db	0
PARSE_ABSTRACT_DECLARATOR:	int	3Fh	;@0D454
	dw	51h	;@0D456
	db	0
PTR_TYPE_FOR_MODIFIER:	int	3Fh	;@0D459
	dw	0C79h	;@0D45B
	db	0
BUILD_FUNCTION_TYPE:	int	3Fh	;@0D45E
	dw	0BE9h	;@0D460
	db	0
IS_BARE_DECLARATOR:	int	3Fh	;@0D463
	dw	0BCCh	;@0D465
	db	0
BCC_STMT_DECL_NEW:	int	3Fh	;@0D468
	dw	0	;@0D46A
	db	0
	db	0, 0, 0, 0CDh, 3Fh, 0, 0, 20h, 80h, 4, 0, 30h, 0, 0, 0, 1, 0, 0	;@0D46D
	db	0
Y0D3E0	ends

Y0D480	segment byte public 'CODE'
	assume	cs:C0D480
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0	;@0D480
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 60h, 80h
	db	4, 0, 0Bh, 0Bh, 3Ah, 0, 14h, 0, 0, 0
Y0D480	ends

Y0D4B0	segment byte public 'CODE'
	assume	cs:C0D4B0
	db	10h dup (0)	;@0D4B0
NEW_ARRAY_TYPE:	int	3Fh	;@0D4C0
	dw	11h	;@0D4C2
	db	0
NEW_STRUCT_TYPE:	int	3Fh	;@0D4C5
	dw	1B0h	;@0D4C7
	db	0
NEW_POINTER_TYPE:	int	3Fh	;@0D4CA
	dw	15Eh	;@0D4CC
	db	0
RESERVE_ARRAY_STORAGE:	int	3Fh	;@0D4CF
	dw	830h	;@0D4D1
	db	0
GET_TYPE_KIND:	int	3Fh	;@0D4D4
	dw	0AA2h	;@0D4D6
	db	0
ALLOC_ARRAY_SEGMENTS:	int	3Fh	;@0D4D9
	dw	7EAh	;@0D4DB
	db	0
NEW_FUNCTION_TYPE:	int	3Fh	;@0D4DE
	dw	10Eh	;@0D4E0
	db	0
GET_TYPE_QUALIFIERS:	int	3Fh	;@0D4E3
	dw	0A7Ch	;@0D4E5
	db	0
TYPE_ALIGNMENT_OR_HUGE_PAD:	int	3Fh	;@0D4E8
	dw	9F3h	;@0D4EA
	db	0
GET_TYPE_FLAGS:	int	3Fh	;@0D4ED
	dw	0A45h	;@0D4EF
	db	0
GET_TYPE_FLAGS_ALT:	int	3Fh	;@0D4F2
	dw	0A8Fh	;@0D4F4
	db	0
COUNT_PARAMETERS:	int	3Fh	;@0D4F7
	dw	0AB5h	;@0D4F9
	db	0
SIZE_OF_TYPE_CHECKED:	int	3Fh	;@0D4FC
	dw	1EBh	;@0D4FE
	db	0
IS_BASED_POINTER:	int	3Fh	;@0D501
	dw	0A58h	;@0D503
	db	0
TYPE_RECORDS_COMPATIBLE:	int	3Fh	;@0D506
	dw	321h	;@0D508
	db	0
BCC_INTEGER_COERCE:	int	3Fh	;@0D50B
	dw	60Fh	;@0D50D
	db	0
RESERVE_ARRAY_REMAINDER:	int	3Fh	;@0D510
	dw	927h	;@0D512
	db	0
ADVANCE_IF_SEGMENT_FULL:	int	3Fh	;@0D515
	dw	900h	;@0D517
	db	0
KIND_TIMES_10:	int	3Fh	;@0D51A
	dw	0	;@0D51C
	db	0
MAKE_ENUM_TYPE:	int	3Fh	;@0D51F
Y0D4B0	ends

Y0D520	segment byte public 'CODE'
	assume	cs:C0D520
	db	0CDh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0	;@0D521
	db	0B0h, 8Bh, 4, 0, 61h, 13h, 8Eh, 1, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0
EMIT_OBJ_SYMBOLS:	int	3Fh	;@0D550
	dw	0	;@0D552
	db	0
EMIT_LOCALS_DEBUG_INFO:	int	3Fh	;@0D555
	dw	0F74h	;@0D557
	db	0
WRITE_LINKER_NAME:	int	3Fh	;@0D55A
	dw	0BD7h	;@0D55C
	db	0
EMIT_SCOPE_DEBUG_INFO:	int	3Fh	;@0D55F
	dw	0D03h	;@0D561
	db	0
BCC_DEBUG_VALUE_MARK:	int	3Fh	;@0D564
	dw	0CD5h	;@0D566
	db	0
EMIT_GLOBALS_DEBUG_INFO:	int	3Fh	;@0D569
	dw	10CEh	;@0D56B
	db	0
	db	0, 0	;@0D56E
Y0D520	ends
	end
