	.286p
	locals
C0D6D0	group	Y0D6D0
C0D700	group	Y0D700
C0D720	group	Y0D720
C0D790	group	Y0D790
C0D7B0	group	Y0D7B0
C0D820	group	Y0D820
C0D890	group	Y0D890
C0D920	group	Y0D920
C0D960	group	Y0D960
C0D9C0	group	Y0D9C0
C0D9F0	group	Y0D9F0
C0DA10	group	Y0DA10

Y0D6D0	segment byte public 'CODE'
	assume	cs:C0D6D0
OBJ_WRITE_MODULE:	int	3Fh	;@0D6D0
	dw	559h	;@0D6D2
	db	0
OBJ_PUT_NAME:	int	3Fh	;@0D6D5
	dw	54h	;@0D6D7
	db	0
OBJ_QUEUE_WORD:	int	3Fh	;@0D6DA
	dw	0EFh	;@0D6DC
	db	0
OBJ_RESET_RECORD:	int	3Fh	;@0D6DF
	dw	0	;@0D6E1
	db	0
OBJ_PUT_BYTE:	int	3Fh	;@0D6E4
	dw	0Bh	;@0D6E6
	db	0
OBJ_RECORD_LENGTH:	int	3Fh	;@0D6E9
	dw	49h	;@0D6EB
	db	0
OBJ_WRITE_RECORD:	int	3Fh	;@0D6EE
	dw	9Ah	;@0D6F0
	db	0
OBJ_WRITE_FILE_STAMP:	int	3Fh	;@0D6F3
	dw	4C1h	;@0D6F5
	db	0
OBJ_FLUSH_QUEUED_WORDS:	int	3Fh	;@0D6F8
	dw	112h	;@0D6FA
	db	0
OBJ_PUT_INDEX:	int	3Fh	;@0D6FD
	db	1Fh	;@0D6FF
Y0D6D0	ends

Y0D700	segment byte public 'CODE'
	assume	cs:C0D700
	db	0, 0	;@0D700
OBJ_RECORD_BUFFER:	int	3Fh	;@0D702
	dw	0DA1h	;@0D704
	db	0
OBJ_NOP:	int	3Fh	;@0D707
	dw	8BDh	;@0D709
	db	0
OBJ_WRITE_MODULE_HEADER:	int	3Fh	;@0D70C
	dw	447h	;@0D70E
	db	0
OBJ_WRITE_FILE_ENTRY:	int	3Fh	;@0D711
	dw	1AEh	;@0D713
	db	0
OBJ_PUT_WORD:	int	3Fh	;@0D716
	dw	7Fh	;@0D718
	db	0
	db	5 dup (0)	;@0D71B
Y0D700	ends

Y0D720	segment byte public 'CODE'
	assume	cs:C0D720
	db	0CDh, 3Fh, 0, 0, 0B0h, 0C3h, 4, 0, 53h, 7, 28h, 0, 0Fh, 0, 0, 0	;@0D720
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
ADD_RELOCATION:	int	3Fh	;@0D740
	dw	3CDh	;@0D742
	db	0
DEFINE_SEGMENT_FIXED_ID:	int	3Fh	;@0D745
	dw	150h	;@0D747
	db	0
ALIGN_SEGMENT_EVEN:	int	3Fh	;@0D74A
	dw	4F6h	;@0D74C
	db	0
EMIT_DATA_BYTE:	int	3Fh	;@0D74F
	dw	566h	;@0D751
	db	0
SET_SYMBOL_AT_CURRENT_POS:	int	3Fh	;@0D754
	dw	679h	;@0D756
	db	0
SELECT_SEGMENT:	int	3Fh	;@0D759
	dw	18Fh	;@0D75B
	db	0
ADD_JUMP_18_NEXT_FRAGMENT_ALT:	int	3Fh	;@0D75E
	dw	6A5h	;@0D760
	db	0
EMIT_WORD_RELOC:	int	3Fh	;@0D763
	dw	6CCh	;@0D765
	db	0
RESERVE_BYTES:	int	3Fh	;@0D768
	dw	47Eh	;@0D76A
	db	0
EMIT_DWORD_RELOC:	int	3Fh	;@0D76D
	dw	6F2h	;@0D76F
	db	0
ADD_LINENUM_ENTRY:	int	3Fh	;@0D772
	dw	26Eh	;@0D774
	db	0
ANY_SEGMENT_HAS_DATA:	int	3Fh	;@0D777
	dw	726h	;@0D779
	db	0
CURRENT_SEGMENT_SIZE:	int	3Fh	;@0D77C
	dw	1B9h	;@0D77E
	db	0
FIND_SEGMENT:	int	3Fh	;@0D781
	dw	1CEh	;@0D783
	db	0
DEFINE_SEGMENT:	int	3Fh	;@0D786
	dw	0	;@0D788
	db	0
	db	5 dup (0)	;@0D78B
Y0D720	ends

Y0D790	segment byte public 'CODE'
	assume	cs:C0D790
	db	0CDh, 3Fh, 0, 0, 40h, 0CBh, 4, 0, 2Eh, 0Fh, 3Ch, 0, 14h, 0, 0	;@0D790
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0D790	ends

Y0D7B0	segment byte public 'CODE'
	assume	cs:C0D7B0
INIT_FUNCTION_STATE:	int	3Fh	;@0D7B0
	dw	100h	;@0D7B2
	db	0
INVERT_COMPARE_OP:	int	3Fh	;@0D7B5
	dw	0F0Eh	;@0D7B7
	db	0
MIRROR_COMPARE_OP:	int	3Fh	;@0D7BA
	dw	0F1Eh	;@0D7BC
	db	0
NEW_ASM_STATEMENT_BLOCK:	int	3Fh	;@0D7BF
	dw	3Bh	;@0D7C1
	db	0
NEW_JUMP_BLOCK:	int	3Fh	;@0D7C4
	dw	4D7h	;@0D7C6
	db	0
NEW_LABEL:	int	3Fh	;@0D7C9
	dw	55Bh	;@0D7CB
	db	0
LABEL_REGISTER_NEED:	int	3Fh	;@0D7CE
	dw	0B02h	;@0D7D0
	db	0
APPEND_BLOCK_CHAIN:	int	3Fh	;@0D7D3
	dw	587h	;@0D7D5
	db	0
NEW_BRANCH_BLOCK:	int	3Fh	;@0D7D8
	dw	6C2h	;@0D7DA
	db	0
JOIN_BLOCK_CHAINS:	int	3Fh	;@0D7DD
	dw	0E1Ah	;@0D7DF
	db	0
SET_BLOCK_1C_FLAG_1:	int	3Fh	;@0D7E2
	dw	571h	;@0D7E4
	db	0
SPLICE_BLOCK_CHAIN:	int	3Fh	;@0D7E7
	dw	460h	;@0D7E9
	db	0
NEW_RETURN_JUMP_BLOCK:	int	3Fh	;@0D7EC
	dw	614h	;@0D7EE
	db	0
NEW_BLOCK:	int	3Fh	;@0D7F1
	dw	0	;@0D7F3
	db	0
SET_SWITCH_BLOCK_INFO:	int	3Fh	;@0D7F6
	dw	38Ch	;@0D7F8
	db	0
NEW_SCOPE_EXIT_BLOCK:	int	3Fh	;@0D7FB
	dw	362h	;@0D7FD
	db	0
NEW_SWITCH_BLOCK:	int	3Fh	;@0D800
	dw	1CEh	;@0D802
	db	0
NEW_EXPRESSION_BLOCK:	int	3Fh	;@0D805
	dw	3C0h	;@0D807
	db	0
NEW_SCOPE_ENTER_BLOCK:	int	3Fh	;@0D80A
	dw	178h	;@0D80C
	db	0
FINISH_FUNCTION_BLOCKS:	int	3Fh	;@0D80F
	dw	2D0h	;@0D811
	db	0
	db	0Ch dup (0)	;@0D814
Y0D7B0	ends

Y0D820	segment byte public 'CODE'
	assume	cs:C0D820
	db	0CDh, 3Fh, 0, 0, 0D0h, 0DAh, 4, 0, 0B1h, 2, 12h, 0, 5, 0, 0, 0	;@0D820
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
NEW_CONSTANT_NODE:	int	3Fh	;@0D840
	dw	194h	;@0D842
	db	0
NEW_PLAIN_CODE_NODE:	int	3Fh	;@0D845
	dw	140h	;@0D847
	db	0
NEW_CODE_NODE:	int	3Fh	;@0D84A
	dw	0	;@0D84C
	db	0
MARK_VARIABLE_ACCESS:	int	3Fh	;@0D84F
	dw	1E8h	;@0D851
	db	0
NEW_VARIABLE_NODE:	int	3Fh	;@0D854
	dw	0D9h	;@0D856
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0A0h, 0DDh, 4, 0, 51h, 22h	;@0D859
	db	84h, 1, 0Bh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0
EMIT_TEST_ZERO:	int	3Fh	;@0D880
	dw	0AA6h	;@0D882
	db	0
EMIT_RETURN_VALUE:	int	3Fh	;@0D885
	dw	0A2Fh	;@0D887
	db	0
EMIT_COMPARE:	int	3Fh	;@0D88A
	dw	0CDDh	;@0D88C
	db	0
EMIT_OPERATOR_HELPER:	int	3Fh	;@0D88F
Y0D820	ends

Y0D890	segment byte public 'CODE'
	assume	cs:C0D890
	db	31h, 18h, 0	;@0D891
GENERATE_EXPRESSION:	int	3Fh	;@0D894
	dw	0	;@0D896
	db	0
EMIT_HELPER_CALL:	int	3Fh	;@0D899
	dw	17BEh	;@0D89B
	db	0
SEGMENT_REGISTER_CODE:	int	3Fh	;@0D89E
	dw	0CACh	;@0D8A0
	db	0
DEFAULT_SEGMENT_NODE:	int	3Fh	;@0D8A3
	dw	200Ch	;@0D8A5
	db	0
EMIT_STACK_CHECK:	int	3Fh	;@0D8A8
	dw	138Ah	;@0D8AA
	db	0
PUSH_STRUCT_VALUE:	int	3Fh	;@0D8AD
	dw	159Ch	;@0D8AF
	db	0
GENERATE_STRUCT_ASSIGN:	int	3Fh	;@0D8B2
	dw	163Ah	;@0D8B4
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 90h, 1, 5, 0, 0A5h	;@0D8B7
	db	0, 2, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0
MERGE_DUPLICATE_BYTES:	int	3Fh	;@0D8E0
	dw	2Bh	;@0D8E2
	db	0
BYTE_POOL_LENGTH:	int	3Fh	;@0D8E5
	dw	0	;@0D8E7
	db	0
EMIT_VALUE:	int	3Fh	;@0D8EA
	dw	8	;@0D8EC
	db	0
	db	0, 0CDh, 3Fh, 0, 0, 40h, 2, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@0D8EF
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 50h
	db	2, 5, 0, 54h, 1, 32h, 0, 3, 0, 0, 0
Y0D890	ends

Y0D920	segment byte public 'CODE'
	assume	cs:C0D920
	db	10h dup (0)	;@0D920
LOWER_SWITCHES:	int	3Fh	;@0D930
	dw	125h	;@0D932
	db	0
BACKEND_NOOP_HOOK:	int	3Fh	;@0D935
	dw	120h	;@0D937
	db	0
GENERATE_FUNCTION_CODE:	int	3Fh	;@0D93A
	dw	0	;@0D93C
	db	0
	db	0, 0CDh, 3Fh, 0, 0, 0E0h, 3, 5, 0, 0EEh, 0Bh, 0ACh, 0, 2, 0, 0	;@0D93F
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0D920	ends

Y0D960	segment byte public 'CODE'
	assume	cs:C0D960
EMIT_SWITCH_TABLES:	int	3Fh	;@0D960
	dw	0BC1h	;@0D962
	db	0
LOWER_SWITCH:	int	3Fh	;@0D965
	dw	1Dh	;@0D967
	db	0
	db	0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 80h, 10h, 5, 0, 0EBh, 0Ch, 8Ah	;@0D96A
	db	0, 0Fh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
START_NEXT_FRAGMENT:	int	3Fh	;@0D990
	dw	0D7h	;@0D992
	db	0
BEGIN_CODE_STREAM:	int	3Fh	;@0D995
	dw	0	;@0D997
	db	0
ADD_JUMP:	int	3Fh	;@0D99A
	dw	1CFh	;@0D99C
	db	0
ADD_FIXUP:	int	3Fh	;@0D99F
	dw	125h	;@0D9A1
	db	0
INSERT_NODE_MARK_FRAGMENT:	int	3Fh	;@0D9A4
	dw	18Ch	;@0D9A6
	db	0
INSERT_OFFSET_MARK_FRAGMENT:	int	3Fh	;@0D9A9
	dw	16Bh	;@0D9AB
	db	0
EMIT_ASM_STATEMENT:	int	3Fh	;@0D9AE
	dw	935h	;@0D9B0
	db	0
PUT_CODE_CHAR:	int	3Fh	;@0D9B3
	dw	8D2h	;@0D9B5
	db	0
DEFINE_LABEL_ENTRY:	int	3Fh	;@0D9B8
	dw	1C0h	;@0D9BA
	db	0
DEFINE_LABEL:	int	3Fh	;@0D9BD
	db	6Ch	;@0D9BF
Y0D960	ends

Y0D9C0	segment byte public 'CODE'
	assume	cs:C0D9C0
	db	2, 0	;@0D9C0
PUT_CODE_STRING:	int	3Fh	;@0D9C2
	dw	0C4Ch	;@0D9C4
	db	0
SHRINK_JUMPS_AND_EMIT:	int	3Fh	;@0D9C7
	dw	787h	;@0D9C9
	db	0
CLOSE_CODE_FRAGMENT:	int	3Fh	;@0D9CC
	dw	95h	;@0D9CE
	db	0
NEW_CODE_FRAGMENT:	int	3Fh	;@0D9D1
	dw	36h	;@0D9D3
	db	0
PUT_FAR_STRING:	int	3Fh	;@0D9D6
	dw	0C94h	;@0D9D8
	db	0
	db	0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 10h, 1Eh, 5, 0, 0B1h, 2, 0, 0	;@0D9DB
	db	1, 0, 0, 0
Y0D9C0	ends

Y0D9F0	segment byte public 'CODE'
	assume	cs:C0D9F0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0	;@0D9F0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0D9F0	ends

Y0DA10	segment byte public 'CODE'
	assume	cs:C0DA10
	db	0CDh, 3Fh, 0, 0, 0D0h, 20h, 5, 0, 6Dh, 10h, 0, 0, 0Dh, 0, 0, 0	;@0DA10
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
BYTE_REGISTERS_MASK:	int	3Fh	;@0DA30
	dw	2AFh	;@0DA32
	db	0
IS_MARKED_MEM_OPERAND:	int	3Fh	;@0DA35
	dw	2F9h	;@0DA37
	db	0
SIMPLIFY_ZERO_CONST_INSNS:	int	3Fh	;@0DA3A
	dw	0	;@0DA3C
	db	0
RESERVE_ALL_REGISTERS:	int	3Fh	;@0DA3F
Y0DA10	ends
	end
