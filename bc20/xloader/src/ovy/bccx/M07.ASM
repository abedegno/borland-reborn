	.286p
	locals
C0CF80	group	Y0CF80
C0CFD0	group	Y0CFD0
C0D010	group	Y0D010
C0D060	group	Y0D060
C0D0B0	group	Y0D0B0
C0D140	group	Y0D140
C0D180	group	Y0D180
C0D1D0	group	Y0D1D0
C0D200	group	Y0D200
C0D240	group	Y0D240
C0D270	group	Y0D270
C0D2A0	group	Y0D2A0

Y0CF80	segment byte public 'CODE'
	assume	cs:C0CF80
BCC_TYPE_NORMALIZE:	int	3Fh	;@0CF80
	dw	0D52h	;@0CF82
	db	0
BCC_TYPE_LINK:	int	3Fh	;@0CF85
	dw	284h	;@0CF87
	db	0
BCC_TYPE_COMPARE:	int	3Fh	;@0CF8A
	dw	34Dh	;@0CF8C
	db	0
DEFINE_STATIC_DATA_MEMBER:	int	3Fh	;@0CF8F
	dw	0F1h	;@0CF91
	db	0
BCC_TYPE_MATCH:	int	3Fh	;@0CF94
	dw	48Fh	;@0CF96
	db	0
TYPE_BUILD:	int	3Fh	;@0CF99
	dw	0B20h	;@0CF9B
	db	0
BCC_TYPE_RELATION:	int	3Fh	;@0CF9E
	dw	0	;@0CFA0
	db	0
BCC_TYPE_VALIDATE:	int	3Fh	;@0CFA3
	dw	661h	;@0CFA5
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 70h, 61h, 3, 0, 0F8h	;@0CFA8
	db	21h, 0C4h, 1, 14h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0
Y0CF80	ends

Y0CFD0	segment byte public 'CODE'
	assume	cs:C0CFD0
BCC_DECL_CASE0:	int	3Fh	;@0CFD0
	dw	1BE4h	;@0CFD2
	db	0
TYPE_ATTACH_FAR:	int	3Fh	;@0CFD5
	dw	21A3h	;@0CFD7
	db	0
TYPE_ENUM_FAR:	int	3Fh	;@0CFDA
	dw	1A5Ch	;@0CFDC
	db	0
TYPE_FINALIZE_FAR:	int	3Fh	;@0CFDF
	dw	0B6Fh	;@0CFE1
	db	0
TYPE_RELINK_FAR:	int	3Fh	;@0CFE4
	dw	18A1h	;@0CFE6
	db	0
BCC_DECL_CASE3:	int	3Fh	;@0CFE9
	dw	1CBDh	;@0CFEB
	db	0
TYPE_SCOPE_FAR:	int	3Fh	;@0CFEE
	dw	1A02h	;@0CFF0
	db	0
BCC_DECL_CASE2:	int	3Fh	;@0CFF3
	dw	1C15h	;@0CFF5
	db	0
TYPE_PATH_FAR:	int	3Fh	;@0CFF8
	dw	0D2h	;@0CFFA
	db	0
PARSE_STATE_CHECK:	int	3Fh	;@0CFFD
	dw	0	;@0CFFF
	db	0
BCC_TYPE_FINISH_FAR:	int	3Fh	;@0D002
	dw	2007h	;@0D004
	db	0
TYPE_OPERATOR_FAR:	int	3Fh	;@0D007
	dw	2E7h	;@0D009
	db	0
BCC_DECL_CASE4:	int	3Fh	;@0D00C
	db	9Fh, 17h	;@0D00E
Y0CFD0	ends

Y0D010	segment byte public 'CODE'
	assume	cs:C0D010
	db	0	;@0D010
BCC_TYPE_RESOLVE_NAME:	int	3Fh	;@0D011
	dw	3Eh	;@0D013
	db	0
TYPE_OFFSET_FAR:	int	3Fh	;@0D016
	dw	11F9h	;@0D018
	db	0
TYPE_DEFER_FAR:	int	3Fh	;@0D01B
	dw	1B1Dh	;@0D01D
	db	0
TYPE_DECLARE_FAR:	int	3Fh	;@0D020
	dw	0E13h	;@0D022
	db	0
TYPE_BASE_FAR:	int	3Fh	;@0D025
	dw	1989h	;@0D027
	db	0
TYPE_CLASSIFY_FAR:	int	3Fh	;@0D02A
	dw	1E42h	;@0D02C
	db	0
	int	3Fh	;@0D02F
	dw	148Bh	;@0D031
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 30h, 85h	;@0D034
	db	3, 0, 45h, 0Ch, 94h, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0
Y0D010	ends

Y0D060	segment byte public 'CODE'
	assume	cs:C0D060
TYPE_CLOSE:	int	3Fh	;@0D060
	dw	78Ah	;@0D062
	db	0
ENUM_BUILD:	int	3Fh	;@0D065
	dw	957h	;@0D067
	db	0
ADD_DATA_MEMBER:	int	3Fh	;@0D06A
	dw	206h	;@0D06C
	db	0
TYPE_LOOP_FAR:	int	3Fh	;@0D06F
	dw	555h	;@0D071
	db	0
TYPE_CHECK2:	int	3Fh	;@0D074
	dw	68Bh	;@0D076
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 10h, 92h, 3, 0, 19h, 22h	;@0D079
	db	1Ch, 2, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0
EMIT_DEBUG_SCOPE_SYMBOLS:	int	3Fh	;@0D0A0
	dw	1572h	;@0D0A2
	db	0
EMIT_DEBUG_BEGIN_SCOPE:	int	3Fh	;@0D0A5
	dw	1544h	;@0D0A7
	db	0
EMIT_DEBUG_GLOBALS:	int	3Fh	;@0D0AA
	dw	1AF4h	;@0D0AC
	db	0
EMIT_DEBUG_MEMBER_PTR_TYPE:	int	3Fh	;@0D0AF
Y0D060	ends

Y0D0B0	segment byte public 'CODE'
	assume	cs:C0D0B0
	db	5Ch, 0Bh, 0	;@0D0B1
EMIT_DEBUG_TYPE:	int	3Fh	;@0D0B4
	dw	685h	;@0D0B6
	db	0
EMIT_DEBUG_METHOD_TYPE:	int	3Fh	;@0D0B9
	dw	0C43h	;@0D0BB
	db	0
EMIT_DEBUG_TREE_LOCALS:	int	3Fh	;@0D0BE
	dw	1A31h	;@0D0C0
	db	0
BCC_SYMBOL_SWEEP:	int	3Fh	;@0D0C3
	dw	26h	;@0D0C5
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 50h, 0B6h, 3, 0, 1, 0	;@0D0C8
	db	0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0CDh, 3Fh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh
	db	0, 0, 60h, 0B6h, 3, 0, 51h, 1, 8, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
POOL_SET_USED:	int	3Fh	;@0D120
	dw	110h	;@0D122
	db	0
POOL_ALLOC_REUSE:	int	3Fh	;@0D125
	dw	0	;@0D127
	db	0
POOL_TRIM:	int	3Fh	;@0D12A
	dw	0E5h	;@0D12C
	db	0
POOL_ALLOC:	int	3Fh	;@0D12F
	dw	56h	;@0D131
	db	0
POOL_FREE_ITEM:	int	3Fh	;@0D134
	dw	36h	;@0D136
	db	0
	db	7 dup (0)	;@0D139
Y0D0B0	ends

Y0D140	segment byte public 'CODE'
	assume	cs:C0D140
	db	0CDh, 3Fh, 0, 0, 0C0h, 0B7h, 3, 0, 1, 0, 0, 0, 2, 0, 0, 0, 0, 0	;@0D140
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0, 0CDh
	db	3Fh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0D0h, 0B7h, 3
	db	0, 3Ch, 9, 88h, 0, 3, 0, 0, 0
Y0D140	ends

Y0D180	segment byte public 'CODE'
	assume	cs:C0D180
	db	10h dup (0)	;@0D180
COMPILE_C_SOURCE:	int	3Fh	;@0D190
	dw	0	;@0D192
	db	0
FINISH_COMPILATION:	int	3Fh	;@0D195
	dw	2Ch	;@0D197
	db	0
BEGIN_BACKEND_OUTPUT:	int	3Fh	;@0D19A
	dw	37Ch	;@0D19C
	db	0
	db	0, 0CDh, 3Fh, 0, 0, 0A0h, 0C1h, 3, 0, 0AFh, 2Bh, 0AAh, 1, 0Bh	;@0D19F
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
TOKEN_STARTS_TYPE:	int	3Fh	;@0D1C0
	dw	118h	;@0D1C2
	db	0
BCC_STMT_FUNCTION_NEAR:	int	3Fh	;@0D1C5
	dw	1C05h	;@0D1C7
	db	0
BCC_STMT_DECL_PARSE:	int	3Fh	;@0D1CA
	dw	0FDEh	;@0D1CC
	db	0
BCC_STMT_COUNT_NEAR:	int	3Fh	;@0D1CF
Y0D180	ends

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
	end
