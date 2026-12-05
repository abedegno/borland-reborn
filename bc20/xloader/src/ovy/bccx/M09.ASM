	.286p
	locals
C0CE90	group	Y0CE90
C0CEC0	group	Y0CEC0
C0CEF0	group	Y0CEF0
C0CF20	group	Y0CF20
C0CF50	group	Y0CF50
C0CF80	group	Y0CF80
C0CFD0	group	Y0CFD0
C0D010	group	Y0D010
C0D060	group	Y0D060
C0D0B0	group	Y0D0B0
C0D140	group	Y0D140
C0D180	group	Y0D180

Y0CE90	segment byte public 'CODE'
	assume	cs:C0CE90
	db	10h dup (0)	;@0CE90
NEW_BITFIELD_NODE_ALT:	int	3Fh	;@0CEA0
	dw	161h	;@0CEA2
	db	0
BCC_NODE_MODE:	int	3Fh	;@0CEA5
	dw	81h	;@0CEA7
	db	0
TREE_HAS_SIDE_EFFECTS_ALT:	int	3Fh	;@0CEAA
	dw	4C9h	;@0CEAC
	db	0
BCC_NODE_CONVERT:	int	3Fh	;@0CEAF
	dw	21Ah	;@0CEB1
	db	0
BCC_NODE_BINARY:	int	3Fh	;@0CEB4
	dw	11h	;@0CEB6
	db	0
EXPAND_COMPOUND_ASSIGN_ALT:	int	3Fh	;@0CEB9
	dw	1C2h	;@0CEBB
	db	0
BCC_NODE_RESET:	int	3Fh	;@0CEBE
Y0CE90	ends

Y0CEC0	segment byte public 'CODE'
	assume	cs:C0CEC0
	db	0, 0, 0	;@0CEC0
BCC_NODE_INTEGER:	int	3Fh	;@0CEC3
	dw	0F3h	;@0CEC5
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 10h, 46h, 3, 0, 0A5h	;@0CEC8
	db	9, 50h, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0
Y0CEC0	ends

Y0CEF0	segment byte public 'CODE'
	assume	cs:C0CEF0
BCC_NAME_COMPARE:	int	3Fh	;@0CEF0
	dw	48h	;@0CEF2
	db	0
SCAN_ASM_TOKEN:	int	3Fh	;@0CEF5
	dw	61h	;@0CEF7
	db	0
BCC_LEX_SKIP:	int	3Fh	;@0CEFA
	dw	8E8h	;@0CEFC
	db	0
PARSE_ASM_STATEMENT:	int	3Fh	;@0CEFF
	dw	3D1h	;@0CF01
	db	0
BCC_LEX_SPECIAL:	int	3Fh	;@0CF04
	dw	8BCh	;@0CF06
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 20h, 50h, 3, 0, 5Dh, 2, 2Ch	;@0CF09
	db	0, 7, 0, 0, 0
Y0CEF0	ends

Y0CF20	segment byte public 'CODE'
	assume	cs:C0CF20
	db	10h dup (0)	;@0CF20
C11_EXPECT:	int	3Fh	;@0CF30
	dw	0	;@0CF32
	db	0
TOKEN_IS_TYPE_START:	int	3Fh	;@0CF35
	dw	26h	;@0CF37
	db	0
TYPE_LOOKUP_FAR:	int	3Fh	;@0CF3A
	dw	7Bh	;@0CF3C
	db	0
PARSE_CONSTANT_EXPR_VALUE:	int	3Fh	;@0CF3F
	dw	1EAh	;@0CF41
	db	0
EXPECT_TOKEN_ELSE_REPORT:	int	3Fh	;@0CF44
	dw	134h	;@0CF46
	db	0
COLLECT_STRING_LITERAL:	int	3Fh	;@0CF49
	dw	163h	;@0CF4B
	db	0
REQUIRE_TOKEN_ELSE_ERROR:	int	3Fh	;@0CF4E
Y0CF20	ends

Y0CF50	segment byte public 'CODE'
	assume	cs:C0CF50
	db	16h, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0	;@0CF50
	db	0, 0B0h, 52h, 3, 0, 2Fh, 0Eh, 90h, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0CF50	ends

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
	end
