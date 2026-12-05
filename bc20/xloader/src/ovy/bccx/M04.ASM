	.286p
	locals
C0C4D0	group	Y0C4D0
C0C500	group	Y0C500
C0C560	group	Y0C560
C0C590	group	Y0C590
C0C5D0	group	Y0C5D0
C0C630	group	Y0C630
C0C680	group	Y0C680
C0C6C0	group	Y0C6C0
C0C6F0	group	Y0C6F0
C0C730	group	Y0C730
C0C790	group	Y0C790
C0C7D0	group	Y0C7D0

Y0C4D0	segment byte public 'CODE'
	assume	cs:C0C4D0
	db	0CDh, 3Fh, 0, 0, 40h, 0CBh, 1, 0, 4, 8, 16h, 0, 0Ch, 0, 0, 0, 0	;@0C4D0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
STREAM_GET_TOKEN:	int	3Fh	;@0C4F0
	dw	6F9h	;@0C4F2
	db	0
READ_STREAM_CHAR:	int	3Fh	;@0C4F5
	dw	569h	;@0C4F7
	db	0
BCC_PARSE_PUSH:	int	3Fh	;@0C4FA
	dw	70Dh	;@0C4FC
	db	0
STREAM_COPY_STATE:	int	3Fh	;@0C4FF
Y0C4D0	ends

Y0C500	segment byte public 'CODE'
	assume	cs:C0C500
	db	0Dh, 6, 0	;@0C501
BCC_PARSE_POP:	int	3Fh	;@0C504
	dw	75Ah	;@0C506
	db	0
STREAM_PUT_END:	int	3Fh	;@0C509
	dw	28Ch	;@0C50B
	db	0
STREAM_CREATE:	int	3Fh	;@0C50E
	dw	58Fh	;@0C510
	db	0
BCC_PARSE_BEGIN:	int	3Fh	;@0C513
	dw	7D7h	;@0C515
	db	0
STREAM_PATCH_LITERAL:	int	3Fh	;@0C518
	dw	4EFh	;@0C51A
	db	0
STREAM_PUT_TOKEN:	int	3Fh	;@0C51D
	dw	6E5h	;@0C51F
	db	0
STREAM_TELL:	int	3Fh	;@0C522
	dw	6D1h	;@0C524
	db	0
STREAM_SEEK:	int	3Fh	;@0C527
	dw	62Ah	;@0C529
	db	0
	db	0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 70h, 0D3h, 1, 0, 77h, 8, 0DAh, 0	;@0C52C
	db	7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
PARSE_CONST_INITIALIZER:	int	3Fh	;@0C550
	dw	5DEh	;@0C552
	db	0
INIT_CLASS_OBJECT:	int	3Fh	;@0C555
	dw	478h	;@0C557
	db	0
PARSE_OBJECT_INIT:	int	3Fh	;@0C55A
	dw	3B1h	;@0C55C
	db	0
DEFINE_SCALAR_INITIALIZER:	int	3Fh	;@0C55F
Y0C500	ends

Y0C560	segment byte public 'CODE'
	assume	cs:C0C560
	db	4Eh, 5, 0	;@0C561
QUEUE_INIT_EXPR:	int	3Fh	;@0C564
	dw	0	;@0C566
	db	0
CONSTRUCT_ARRAY_ELEMENTS:	int	3Fh	;@0C569
	dw	6F3h	;@0C56B
	db	0
INIT_REFERENCE:	int	3Fh	;@0C56E
	dw	8Ch	;@0C570
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0D0h, 0DCh	;@0C573
	db	1, 0, 13h, 4, 40h, 0, 5, 0, 0, 0
Y0C560	ends

Y0C590	segment byte public 'CODE'
	assume	cs:C0C590
	db	10h dup (0)	;@0C590
IS_PAREN_TYPE_NAME:	int	3Fh	;@0C5A0
	dw	3BEh	;@0C5A2
	db	0
SCAN_TYPE_SPECIFIERS:	int	3Fh	;@0C5A5
	dw	8Dh	;@0C5A7
	db	0
SKIP_BALANCED_TOKENS:	int	3Fh	;@0C5AA
	dw	0	;@0C5AC
	db	0
SCAN_DECLARATOR:	int	3Fh	;@0C5AF
	dw	158h	;@0C5B1
	db	0
BCC_PARSE_QUERY:	int	3Fh	;@0C5B4
	dw	2F6h	;@0C5B6
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 30h, 0E1h, 1, 0, 2Ah, 4	;@0C5B9
	db	54h, 0, 3, 0, 0, 0
Y0C590	ends

Y0C5D0	segment byte public 'CODE'
	assume	cs:C0C5D0
	db	10h dup (0)	;@0C5D0
BEGIN_SESSION:	int	3Fh	;@0C5E0
	dw	0	;@0C5E2
	db	0
BEGIN_BACKEND_PHASE:	int	3Fh	;@0C5E5
	dw	154h	;@0C5E7
	db	0
END_SESSION:	int	3Fh	;@0C5EA
	dw	69h	;@0C5EC
	db	0
	db	0, 0CDh, 3Fh, 0, 0, 0B0h, 0E5h, 1, 0, 20h, 6, 5Ch, 0, 4, 0, 0	;@0C5EF
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
PARSE_ASM_MEMBER:	int	3Fh	;@0C610
	dw	3EEh	;@0C612
	db	0
PARSE_ASM_JUMP_LABEL:	int	3Fh	;@0C615
	dw	55Ch	;@0C617
	db	0
FIND_ASM_MEMBER:	int	3Fh	;@0C61A
	dw	0	;@0C61C
	db	0
ENCODE_ASM_SYMBOL_ALT:	int	3Fh	;@0C61F
	dw	0DAh	;@0C621
	db	0
	db	0Ch dup (0)	;@0C624
Y0C5D0	ends

Y0C630	segment byte public 'CODE'
	assume	cs:C0C630
	db	0CDh, 3Fh, 0, 0, 30h, 0ECh, 1, 0, 17h, 0Ch, 4, 0, 0Ah, 0, 0, 0	;@0C630
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
FORMAT_SPECIAL_MEMBER:	int	3Fh	;@0C650
	dw	996h	;@0C652
	db	0
LINKAGE_NAME:	int	3Fh	;@0C655
	dw	0ADAh	;@0C657
	db	0
REQUIRED_TYPE_TEXT:	int	3Fh	;@0C65A
	dw	0A80h	;@0C65C
	db	0
FORMAT_MEMBER_NAME:	int	3Fh	;@0C65F
	dw	0B0Ah	;@0C661
	db	0
FORMAT_CALL_SIGNATURE:	int	3Fh	;@0C664
	dw	684h	;@0C666
	db	0
FORMAT_SYMBOL:	int	3Fh	;@0C669
	dw	780h	;@0C66B
	db	0
FORMAT_MEMBER:	int	3Fh	;@0C66E
	dw	862h	;@0C670
	db	0
FORMAT_TYPE:	int	3Fh	;@0C673
	dw	0A4Ch	;@0C675
	db	0
CLASS_NAME_OF_TYPE:	int	3Fh	;@0C678
	dw	975h	;@0C67A
	db	0
SPELL_SYMBOL_WITH_TYPE:	int	3Fh	;@0C67D
	db	36h	;@0C67F
Y0C630	ends

Y0C680	segment byte public 'CODE'
	assume	cs:C0C680
	db	9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0	;@0C680
	db	50h, 0F8h, 1, 0, 73h, 13h, 0D8h, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
PARSE_COMMA_EXPRESSION:	int	3Fh	;@0C6B0
	dw	12A8h	;@0C6B2
	db	0
PARSE_ASSIGNMENT_EXPR:	int	3Fh	;@0C6B5
	dw	1298h	;@0C6B7
	db	0
PARSE_ARGUMENT_LIST:	int	3Fh	;@0C6BA
	dw	12B8h	;@0C6BC
	db	0
RESET_EXPR_PARSER:	int	3Fh	;@0C6BF
Y0C680	ends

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
	end
