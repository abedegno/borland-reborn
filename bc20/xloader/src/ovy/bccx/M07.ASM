	.286p
	locals
C0C6C0	group	Y0C6C0
C0C6F0	group	Y0C6F0
C0C730	group	Y0C730
C0C790	group	Y0C790
C0C7D0	group	Y0C7D0
C0C8B0	group	Y0C8B0
C0C8F0	group	Y0C8F0
C0C930	group	Y0C930
C0C950	group	Y0C950
C0C970	group	Y0C970
C0C9A0	group	Y0C9A0
C0C9E0	group	Y0C9E0

Y0C6C0	segment byte public 'CODE'
	assume	cs:C0C6C0
	db	41h, 13h, 0	;@0C6C1
BUILD_IDENTIFIER_NODE:	int	3Fh	;@0C6C4
	dw	6D2h	;@0C6C6
	db	0
PARSE_TYPE_NAME:	int	3Fh	;@0C6C9
	dw	9E8h	;@0C6CB
	db	0
	db	0, 0, 0CDh, 3Fh, 0, 0, 0A0h, 0Ch, 2, 0, 71h, 17h, 54h, 0, 25h	;@0C6CE
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0C6C0	ends

Y0C6F0	segment byte public 'CODE'
	assume	cs:C0C6F0
PICK_WIDER_TYPE:	int	3Fh	;@0C6F0
	dw	0C52h	;@0C6F2
	db	0
JOIN_COMMA_EXPR:	int	3Fh	;@0C6F5
	dw	806h	;@0C6F7
	db	0
C7_TYPE_COMPAT:	int	3Fh	;@0C6FA
	dw	92Bh	;@0C6FC
	db	0
MAKE_UNARY_NODE:	int	3Fh	;@0C6FF
	dw	392h	;@0C701
	db	0
CREATE_TEMP_SYMBOL:	int	3Fh	;@0C704
	dw	5E0h	;@0C706
	db	0
MAKE_CONDITIONAL_NODE:	int	3Fh	;@0C709
	dw	403h	;@0C70B
	db	0
REPORT_EXPR_ERROR:	int	3Fh	;@0C70E
	dw	74Dh	;@0C710
	db	0
FREE_EXPR_TREE:	int	3Fh	;@0C713
	dw	0B5h	;@0C715
	db	0
SWAP_OPERANDS:	int	3Fh	;@0C718
	dw	7DAh	;@0C71A
	db	0
IS_LINK_TIME_CONSTANT:	int	3Fh	;@0C71D
	dw	0F9Ch	;@0C71F
	db	0
MAKE_MEMBER_NODE:	int	3Fh	;@0C722
	dw	273h	;@0C724
	db	0
IS_CONSTANT_EXPR:	int	3Fh	;@0C727
	dw	0E91h	;@0C729
	db	0
APPEND_TEMP_DESTRUCTORS:	int	3Fh	;@0C72C
	db	0C8h, 16h	;@0C72E
Y0C6F0	ends

Y0C730	segment byte public 'CODE'
	assume	cs:C0C730
	db	0	;@0C730
SAVE_EXPR_IN_TEMP:	int	3Fh	;@0C731
	dw	15BDh	;@0C733
	db	0
COPY_EXPR_TREE:	int	3Fh	;@0C736
	dw	1505h	;@0C738
	db	0
FREE_EXPR_NODE:	int	3Fh	;@0C73B
	dw	135h	;@0C73D
	db	0
RESET_EXPR_POOL_ALT:	int	3Fh	;@0C740
	dw	0A4h	;@0C742
	db	0
CHECK_NULL_CONSTANT:	int	3Fh	;@0C745
	dw	0C81h	;@0C747
	db	0
MAKE_MEMBER_NAME_NODE:	int	3Fh	;@0C74A
	dw	218h	;@0C74C
	db	0
MAKE_FIELD_REF_NODE:	int	3Fh	;@0C74F
	dw	24Ch	;@0C751
	db	0
MAKE_CAST_NODE:	int	3Fh	;@0C754
	dw	429h	;@0C756
	db	0
MAKE_ADDR_OF_CONTEXT_NODE:	int	3Fh	;@0C759
	dw	334h	;@0C75B
	db	0
MAKE_CALL_NODE:	int	3Fh	;@0C75E
	dw	479h	;@0C760
	db	0
MAKE_SYMBOL_NODE:	int	3Fh	;@0C763
	dw	1EBh	;@0C765
	db	0
MAKE_REAL_CONSTANT:	int	3Fh	;@0C768
	dw	1ACh	;@0C76A
	db	0
BUILD_SYMBOL_EXPR:	int	3Fh	;@0C76D
	dw	4F6h	;@0C76F
	db	0
ALLOC_EXPR_NODE:	int	3Fh	;@0C772
	dw	61h	;@0C774
	db	0
IS_NAMED_OBJECT_EXPR:	int	3Fh	;@0C777
	dw	1147h	;@0C779
	db	0
IS_SIDE_EFFECT_FREE:	int	3Fh	;@0C77C
	dw	0DFAh	;@0C77E
	db	0
EXPRESSIONS_EQUAL:	int	3Fh	;@0C781
	dw	1220h	;@0C783
	db	0
MAKE_LIST_NODE:	int	3Fh	;@0C786
	dw	149h	;@0C788
	db	0
MAKE_BINARY_NODE:	int	3Fh	;@0C78B
	dw	3CAh	;@0C78D
	db	0
Y0C730	ends

Y0C790	segment byte public 'CODE'
	assume	cs:C0C790
CREATE_LOCAL_TEMP:	int	3Fh	;@0C790
	dw	66Bh	;@0C792
	db	0
MAKE_INT_CONSTANT:	int	3Fh	;@0C795
	dw	178h	;@0C797
	db	0
IS_LVALUE:	int	3Fh	;@0C79A
	dw	0D61h	;@0C79C
	db	0
REPORT_EXPR_ERROR_PLAIN:	int	3Fh	;@0C79F
	dw	7C1h	;@0C7A1
	db	0
NULL_CONSTANT_TO_POINTER:	int	3Fh	;@0C7A4
	dw	0CDCh	;@0C7A6
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 70h, 24h, 2, 0, 55h, 0Fh	;@0C7A9
	db	0CCh, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0
Y0C790	ends

Y0C7D0	segment byte public 'CODE'
	assume	cs:C0C7D0
IS_CONSTANT_INITIALIZER:	int	3Fh	;@0C7D0
	dw	8Fh	;@0C7D2
	db	0
PARSE_SCALAR_INITIALIZER:	int	3Fh	;@0C7D5
	dw	0EC6h	;@0C7D7
	db	0
INIT_SCALAR:	int	3Fh	;@0C7DA
	dw	15Eh	;@0C7DC
	db	0
INIT_OBJECT:	int	3Fh	;@0C7DF
	dw	0C08h	;@0C7E1
	db	0
INIT_DECLARATOR:	int	3Fh	;@0C7E4
	dw	0D6Eh	;@0C7E6
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0A0h, 34h, 2, 0, 12h, 16h	;@0C7E9
	db	4, 1, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0
PARSE_INLINE_BLOCK:	int	3Fh	;@0C810
	dw	595h	;@0C812
	db	0
PARSE_INLINE_STATEMENT:	int	3Fh	;@0C815
	dw	3B4h	;@0C817
	db	0
SUBSTITUTE_LVALUE_PARAM:	int	3Fh	;@0C81A
	dw	628h	;@0C81C
	db	0
EXPAND_INLINE_CALL:	int	3Fh	;@0C81F
	dw	1380h	;@0C821
	db	0
SUBSTITUTE_PARAMETERS:	int	3Fh	;@0C824
	dw	89Eh	;@0C826
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0C0h, 4Bh, 2, 0, 0, 0, 0	;@0C829
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
BCC_MESSAGE_IMAGE:	int	3Fh	;@0C850
	dw	0	;@0C852
	db	0
	db	0, 0, 0, 5Eh, 34h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@0C855
	db	0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0D0h, 4Bh, 2, 0, 0F9h, 1
	db	8, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0
PLACE_STRUCT_MEMBER:	int	3Fh	;@0C890
	dw	0	;@0C892
	db	0
PLACE_BITFIELD_MEMBER:	int	3Fh	;@0C895
	dw	89h	;@0C897
	db	0
MAKE_RETURN_SLOT:	int	3Fh	;@0C89A
	dw	151h	;@0C89C
	db	0
	db	0, 0CDh, 3Fh, 0, 0, 0E0h, 4Dh, 2, 0, 50h, 11h, 54h, 0, 4, 0, 0	;@0C89F
	db	0
Y0C7D0	ends

Y0C8B0	segment byte public 'CODE'
	assume	cs:C0C8B0
	db	10h dup (0)	;@0C8B0
APPLY_CONVERSION_FUNCTION:	int	3Fh	;@0C8C0
	dw	109Eh	;@0C8C2
	db	0
FIND_USER_CONVERSION:	int	3Fh	;@0C8C5
	dw	0F04h	;@0C8C7
	db	0
FIND_MATCHING_OVERLOAD:	int	3Fh	;@0C8CA
	dw	35Fh	;@0C8CC
	db	0
SELECT_OVERLOAD:	int	3Fh	;@0C8CF
	dw	0BE7h	;@0C8D1
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 90h, 5Fh	;@0C8D4
	db	2, 0, 49h, 6, 32h, 0, 1, 0, 0, 0
Y0C8B0	ends

Y0C8F0	segment byte public 'CODE'
	assume	cs:C0C8F0
	db	10h dup (0)	;@0C8F0
LOWER_EXPRESSION:	int	3Fh	;@0C900
	dw	634h	;@0C902
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 10h, 66h, 2	;@0C905
	db	0, 0D4h, 2Eh, 18h, 1, 12h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0
Y0C8F0	ends

Y0C930	segment byte public 'CODE'
	assume	cs:C0C930
FOLD_ADD_UNSIGNED:	int	3Fh	;@0C930
	dw	13h	;@0C932
	db	0
FOLD_OR_LONG:	int	3Fh	;@0C935
	dw	11Dh	;@0C937
	db	0
FOLD_ADD_SIGNED:	int	3Fh	;@0C93A
	dw	0	;@0C93C
	db	0
FOLD_AND_LONG:	int	3Fh	;@0C93F
	dw	10Ah	;@0C941
	db	0
FOLD_XOR_LONG:	int	3Fh	;@0C944
	dw	130h	;@0C946
	db	0
FOLD_DIV_UNSIGNED:	int	3Fh	;@0C949
	dw	0A4h	;@0C94B
	db	0
FOLD_SUB_UNSIGNED:	int	3Fh	;@0C94E
Y0C930	ends

Y0C950	segment byte public 'CODE'
	assume	cs:C0C950
	db	39h, 0, 0	;@0C950
FOLD_MUL_UNSIGNED:	int	3Fh	;@0C953
	dw	64h	;@0C955
	db	0
FOLD_MOD_UNSIGNED:	int	3Fh	;@0C958
	dw	0E4h	;@0C95A
	db	0
FOLD_SHIFT_UNSIGNED:	int	3Fh	;@0C95D
	dw	178h	;@0C95F
	db	0
NO_REAL_FOLD:	int	3Fh	;@0C962
	dw	217h	;@0C964
	db	0
FOLD_SHIFT_SIGNED:	int	3Fh	;@0C967
	dw	143h	;@0C969
	db	0
FOLD_DIV_SIGNED:	int	3Fh	;@0C96C
	db	7Ch, 0	;@0C96E
Y0C950	ends

Y0C970	segment byte public 'CODE'
	assume	cs:C0C970
	db	0	;@0C970
SIMPLIFY_EXPRESSION:	int	3Fh	;@0C971
	dw	2EA4h	;@0C973
	db	0
FOLD_SUB_SIGNED:	int	3Fh	;@0C976
	dw	26h	;@0C978
	db	0
FOLD_MUL_SIGNED:	int	3Fh	;@0C97B
	dw	4Ch	;@0C97D
	db	0
FOLD_MOD_SIGNED:	int	3Fh	;@0C980
	dw	0CCh	;@0C982
	db	0
CONSTANT_TRUTH_VALUE:	int	3Fh	;@0C985
	dw	276h	;@0C987
	db	0
	db	0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0, 96h, 2, 0, 0B1h, 4, 1Ah	;@0C98A
	db	0, 4, 0, 0, 0
Y0C970	ends

Y0C9A0	segment byte public 'CODE'
	assume	cs:C0C9A0
	db	10h dup (0)	;@0C9A0
EXPR_BANK_MARK:	int	3Fh	;@0C9B0
	dw	496h	;@0C9B2
	db	0
EXPR_BANK_RESET:	int	3Fh	;@0C9B5
	dw	49Eh	;@0C9B7
	db	0
UNPACK_EXPR_TREE:	int	3Fh	;@0C9BA
	dw	28Ah	;@0C9BC
	db	0
	int	3Fh	;@0C9BF
	dw	0	;@0C9C1
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0D0h, 9Ah	;@0C9C4
	db	2, 0, 17h, 11h, 46h, 0, 27h, 0, 0, 0
Y0C9A0	ends

Y0C9E0	segment byte public 'CODE'
	assume	cs:C0C9E0
	db	10h dup (0)	;@0C9E0
ALLOC_JUMP_RECORD:	int	3Fh	;@0C9F0
	dw	0D4Fh	;@0C9F2
	db	0
ALLOC_LABEL_RECORD:	int	3Fh	;@0C9F5
	dw	0D11h	;@0C9F7
	db	0
LIST_CONS_ALT:	int	3Fh	;@0C9FA
	dw	108Dh	;@0C9FC
	db	0
CREATE_TYPE:	int	3Fh	;@0C9FF
	dw	35Bh	;@0CA01
	db	0
SET_PREPARED_SYMBOL_FLAGS:	int	3Fh	;@0CA04
	dw	1018h	;@0CA06
	db	0
BCC_TYPE_PRIMARY:	int	3Fh	;@0CA09
	dw	849h	;@0CA0B
	db	0
C9_ALLOC_MEMBER:	int	3Fh	;@0CA0E
Y0C9E0	ends
	end
