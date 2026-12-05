	.286p
	locals
C0B6C0	group	Y0B6C0
C0B6D0	group	Y0B6D0
C0B6E0	group	Y0B6E0
C0B730	group	Y0B730
C0BD20	group	Y0BD20
C0BD30	group	Y0BD30
C0BD80	group	Y0BD80
C0BE20	group	Y0BE20
C0BEC0	group	Y0BEC0
C0BEF0	group	Y0BEF0
C0BF60	group	Y0BF60
C0BF90	group	Y0BF90

Y0B6C0	segment byte public 'CODE'
	assume	cs:C0B6C0
	db	3Fh, 1, 27h, 0, 1, 0, 0Dh, 0, 4Fh, 1, 0B9h, 2, 1, 0, 7, 0	;@0B6C0
Y0B6C0	ends

Y0B6D0	segment byte public 'CODE'
	assume	cs:C0B6D0
	db	5Fh, 1, 7Ch, 0, 1, 0, 9, 0, 6Fh, 1, 36h, 0, 1, 0, 0Ch, 0	;@0B6D0
Y0B6D0	ends

Y0B6E0	segment byte public 'CODE'
	assume	cs:C0B6E0
	db	7Fh, 1, 24h, 0, 1, 0, 6, 0, 8Fh, 1, 23h, 0, 1, 0, 4, 0, 0AFh, 1	;@0B6E0
	db	3, 0, 1, 0, 3, 0, 0AFh, 1, 64h, 0, 1, 0, 3, 0, 0BFh, 1, 5Eh, 0
	db	1, 0, 4, 0, 0CFh, 1, 38h, 0, 1, 0, 0Eh, 0, 0DFh, 1, 9Bh, 0, 1
	db	0, 8, 0, 0EFh, 1, 30h, 0, 1, 0, 0Bh, 0, 0FFh, 1, 23h, 0, 1, 0
	db	0, 0, 0Fh, 2, 22h, 0, 1, 0, 3, 0
Y0B6E0	ends

Y0B730	segment byte public 'CODE'
	assume	cs:C0B730
	db	1Fh, 2, 22h, 0, 1, 0, 2, 0, 2Fh, 2, 89h, 0, 1, 0, 2, 0, 3Fh, 2	;@0B730
	db	2Ah, 0, 1, 0, 9, 0, 4Fh, 2, 74h, 0, 1, 0, 0Ah, 0, 5Fh, 2, 1Fh
	db	0, 1, 0, 4, 0, 6Fh, 2, 57h, 0, 1, 0, 0Fh, 0, 7Fh, 2, 2Dh, 0, 1
	db	0, 7, 0, 8Fh, 2, 2Dh, 0, 1, 0, 0Dh, 0, 9Fh, 2, 93h, 2, 1, 0, 0Dh
	db	0, 0AFh, 2, 0E5h, 0, 1, 0, 3, 0, 0BFh, 2, 33h, 0, 1, 0, 5, 0, 0CFh
	db	2, 24h, 1, 1, 0, 3, 0, 0DFh, 2, 83h, 0, 1, 0, 4, 0, 0EFh, 2, 58h
	db	0, 1, 0, 3, 0, 0FFh, 2, 98h, 0, 1, 0, 8, 0, 17h, 3, 0, 0, 0, 0
	db	0, 0, 17h, 3, 30h, 8, 0, 0, 0, 0, 27h, 3, 0FFh, 0FFh, 4, 0, 0
	db	0, 37h, 3, 0FFh, 0FFh, 4, 0, 0, 0, 47h, 3, 0FFh, 0FFh, 4, 0, 0
	db	0, 67h, 3, 0FFh, 0FFh, 4, 0, 0, 0, 67h, 3, 0FFh, 0FFh, 4, 0, 0
	db	0, 77h, 3, 0FFh, 0FFh, 4, 0, 0, 0, 8Fh, 3, 10h, 0, 1, 0, 0, 0
	db	9Fh, 3, 43h, 0, 3, 0, 0, 0, 0AFh, 3, 9Dh, 0, 3, 0, 0, 0, 0BFh
	db	3, 9Dh, 0, 3, 0, 0, 0, 0CFh, 3, 2Fh, 0, 3, 0, 0, 0, 0DFh, 3, 6Bh
	db	0, 3, 0, 0, 0, 0EFh, 3, 2Fh, 0, 3, 0, 0, 0, 0FFh, 3, 3Eh, 0, 3
	db	0, 0, 0, 0Fh, 4, 66h, 0, 3, 0, 0, 0, 1Fh, 4, 39h, 0, 3, 0, 0, 0
	db	2Fh, 4, 25h, 0, 3, 0, 0, 0, 3Fh, 4, 34h, 0, 3, 0, 0, 0, 4Fh, 4
	db	2Fh, 0, 3, 0, 0, 0, 5Fh, 4, 25h, 0, 3, 0, 0, 0, 6Fh, 4, 2Ah, 0
	db	3, 0, 0, 0, 7Fh, 4, 39h, 0, 3, 0, 0, 0, 8Fh, 4, 0F7h, 0, 3, 0
	db	0, 0, 9Fh, 4, 48h, 0, 3, 0, 0, 0, 0AFh, 4, 39h, 0, 3, 0, 0, 0
	db	0BFh, 4, 48h, 0, 3, 0, 0, 0, 0CFh, 4, 34h, 0, 3, 0, 0, 0, 0DFh
	db	4, 39h, 0, 3, 0, 0, 0, 0EFh, 4, 48h, 0, 3, 0, 0, 0, 0FFh, 4, 25h
	db	0, 3, 0, 0, 0, 0Fh, 5, 2Ah, 0, 3, 0, 0, 0, 1Fh, 5, 2Ah, 0, 3, 0
	db	0, 0, 2Fh, 5, 57h, 0, 3, 0, 0, 0, 3Fh, 5, 2Ah, 0, 3, 0, 0, 0, 4Fh
	db	5, 39h, 0, 3, 0, 0, 0, 5Fh, 5, 5Ch, 0, 3, 0, 0, 0, 6Fh, 5, 43h
	db	0, 3, 0, 0, 0, 7Fh, 5, 39h, 0, 3, 0, 0, 0, 8Fh, 5, 2Fh, 0, 3, 0
	db	0, 0, 9Fh, 5, 34h, 0, 3, 0, 0, 0, 0AFh, 5, 52h, 0, 3, 0, 0, 0
	db	0BFh, 5, 3Eh, 0, 3, 0, 0, 0, 0CFh, 5, 0D9h, 0, 3, 0, 0, 0, 0DFh
	db	5, 39h, 0, 3, 0, 0, 0, 0EFh, 5, 39h, 0, 3, 0, 0, 0, 0FFh, 5, 20h
	db	0, 3, 0, 0, 0, 0Fh, 6, 20h, 0, 3, 0, 0, 0, 1Fh, 6, 2Fh, 0, 3, 0
	db	0, 0, 2Fh, 6, 34h, 0, 3, 0, 0, 0, 3Fh, 6, 25h, 0, 3, 0, 0, 0, 4Fh
	db	6, 7Ah, 0, 3, 0, 0, 0, 5Fh, 6, 34h, 0, 3, 0, 0, 0, 6Fh, 6, 0E3h
	db	0, 3, 0, 0, 0, 7Fh, 6, 2Fh, 0, 3, 0, 0, 0, 8Fh, 6, 57h, 0, 3, 0
	db	0, 0, 9Fh, 6, 25h, 0, 3, 0, 0, 0, 0AFh, 6, 57h, 0, 3, 0, 0, 0
	db	0BFh, 6, 6Bh, 0, 3, 0, 0, 0, 0CFh, 6, 5Ch, 0, 3, 0, 0, 0, 0DFh
	db	6, 39h, 0, 3, 0, 0, 0, 0EFh, 6, 48h, 0, 3, 0, 0, 0, 0FFh, 6, 4Dh
	db	0, 3, 0, 0, 0, 0Fh, 7, 25h, 0, 3, 0, 0, 0, 1Fh, 7, 25h, 0, 3, 0
	db	0, 0, 2Fh, 7, 25h, 0, 3, 0, 0, 0, 3Fh, 7, 2Fh, 0, 3, 0, 0, 0, 4Fh
	db	7, 2Ah, 0, 3, 0, 0, 0, 5Fh, 7, 48h, 0, 3, 0, 0, 0, 6Fh, 7, 39h
	db	0, 3, 0, 0, 0, 7Fh, 7, 43h, 0, 3, 0, 0, 0, 8Fh, 7, 48h, 0, 3, 0
	db	0, 0, 9Fh, 7, 84h, 0, 3, 0, 0, 0, 0AFh, 7, 39h, 0, 3, 0, 0, 0
	db	0BFh, 7, 48h, 0, 3, 0, 0, 0, 0CFh, 7, 25h, 0, 3, 0, 0, 0, 0DFh
	db	7, 39h, 0, 3, 0, 0, 0, 0EFh, 7, 2Ah, 0, 3, 0, 0, 0, 0FFh, 7, 2Fh
	db	0, 3, 0, 0, 0, 0Fh, 8, 57h, 0, 3, 0, 0, 0, 1Fh, 8, 66h, 0, 3, 0
	db	0, 0, 2Fh, 8, 2Ah, 0, 3, 0, 0, 0, 3Fh, 8, 39h, 0, 3, 0, 0, 0, 4Fh
	db	8, 93h, 0, 3, 0, 0, 0, 5Fh, 8, 2Fh, 0, 3, 0, 0, 0, 6Fh, 8, 6Bh
	db	0, 3, 0, 0, 0, 7Fh, 8, 4Dh, 0, 3, 0, 0, 0, 8Fh, 8, 25h, 0, 3, 0
	db	0, 0, 9Fh, 8, 84h, 0, 3, 0, 0, 0, 0AFh, 8, 3Eh, 0, 3, 0, 0, 0
	db	0BFh, 8, 25h, 0, 3, 0, 0, 0, 0CFh, 8, 2Fh, 0, 3, 0, 0, 0, 0DFh
	db	8, 25h, 0, 3, 0, 0, 0, 0EFh, 8, 20h, 0, 3, 0, 0, 0, 0FFh, 8, 61h
	db	0, 3, 0, 0, 0, 0Fh, 9, 20h, 0, 3, 0, 0, 0, 1Fh, 9, 6Bh, 0, 3, 0
	db	0, 0, 2Fh, 9, 6Bh, 0, 3, 0, 0, 0, 3Fh, 9, 84h, 0, 3, 0, 0, 0, 4Fh
	db	9, 39h, 0, 3, 0, 0, 0, 5Fh, 9, 57h, 0, 3, 0, 0, 0, 6Fh, 9, 2Fh
	db	0, 3, 0, 0, 0, 7Fh, 9, 20h, 0, 3, 0, 0, 0, 8Fh, 9, 2Fh, 0, 3, 0
	db	0, 0, 9Fh, 9, 2Ah, 0, 3, 0, 0, 0, 0AFh, 9, 6Bh, 0, 3, 0, 0, 0
	db	0BFh, 9, 25h, 0, 3, 0, 0, 0, 0CFh, 9, 61h, 0, 3, 0, 0, 0, 0DFh
	db	9, 2Fh, 0, 3, 0, 0, 0, 0EFh, 9, 34h, 0, 3, 0, 0, 0, 0FFh, 9, 84h
	db	0, 3, 0, 0, 0, 0Fh, 0Ah, 3Eh, 0, 3, 0, 0, 0, 1Fh, 0Ah, 34h, 0
	db	3, 0, 0, 0, 2Fh, 0Ah, 61h, 0, 3, 0, 0, 0, 3Fh, 0Ah, 25h, 0, 3
	db	0, 0, 0, 4Fh, 0Ah, 25h, 0, 3, 0, 0, 0, 5Fh, 0Ah, 25h, 0, 3, 0
	db	0, 0, 6Fh, 0Ah, 43h, 0, 3, 0, 0, 0, 7Fh, 0Ah, 52h, 0, 3, 0, 0
	db	0, 8Fh, 0Ah, 2Ah, 0, 3, 0, 0, 0, 9Fh, 0Ah, 48h, 0, 3, 0, 0, 0
	db	0AFh, 0Ah, 2Fh, 0, 3, 0, 0, 0, 0BFh, 0Ah, 2Fh, 0, 3, 0, 0, 0, 0CFh
	db	0Ah, 39h, 0, 3, 0, 0, 0, 0DFh, 0Ah, 25h, 0, 3, 0, 0, 0, 0EFh, 0Ah
	db	25h, 0, 3, 0, 0, 0, 0FFh, 0Ah, 20h, 0, 3, 0, 0, 0, 0Fh, 0Bh, 25h
	db	0, 3, 0, 0, 0, 1Fh, 0Bh, 2Ah, 0, 3, 0, 0, 0, 2Fh, 0Bh, 39h, 0
	db	3, 0, 0, 0, 3Fh, 0Bh, 25h, 0, 3, 0, 0, 0, 4Fh, 0Bh, 84h, 0, 3
	db	0, 0, 0, 5Fh, 0Bh, 61h, 0, 3, 0, 0, 0, 6Fh, 0Bh, 2Ah, 0, 3, 0
	db	0, 0, 7Fh, 0Bh, 3Eh, 0, 3, 0, 0, 0, 87h, 0Bh, 4, 0A0h, 0, 0, 0
	db	0, 97h, 0Bh, 5, 0, 4, 0, 6, 0, 0A7h, 0Bh, 9, 0, 4, 0, 0Ah, 0, 0B7h
	db	0Bh, 0FFh, 0FFh, 4, 0, 0, 0, 0CFh, 0Bh, 4, 0, 1, 0, 4, 0, 'bccx.exe'
	db	0, 0, 0, 62h, 1Eh, 1, 0C7h, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 70h, 34h, 0, 0, 0A9h, 18h, 2Ah
	db	1, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
DECLARE_VARIABLE:	int	3Fh	;@0BC50
	dw	930h	;@0BC52
	db	0
DECLARE_FUNCTION:	int	3Fh	;@0BC55
	dw	687h	;@0BC57
	db	0
SET_FUNCTION_SYMBOL_TYPE:	int	3Fh	;@0BC5A
	dw	31Eh	;@0BC5C
	db	0
PARSE_EXTERNAL_DECLARATIONS:	int	3Fh	;@0BC5F
	dw	17BFh	;@0BC61
	db	0
PARSE_DECL_INITIALIZER:	int	3Fh	;@0BC64
	dw	1125h	;@0BC66
	db	0
MERGE_FUNCTION_DECLARATION:	int	3Fh	;@0BC69
	dw	435h	;@0BC6B
	db	0
DECLARE_TYPEDEF:	int	3Fh	;@0BC6E
	dw	784h	;@0BC70
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 50h, 4Eh	;@0BC73
	db	0, 0, 33h, 5, 20h, 0, 19h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0
IS_BASED_NEAR_PTR:	int	3Fh	;@0BCA0
	dw	271h	;@0BCA2
	db	0
STRING_LITERAL_STORAGE:	int	3Fh	;@0BCA5
	dw	3B9h	;@0BCA7
	db	0
STORAGE_INTRINSIC_NUMBER:	int	3Fh	;@0BCAA
	dw	0	;@0BCAC
	db	0
SET_STORAGE_SEGMENT_FLAG_8:	int	3Fh	;@0BCAF
	dw	203h	;@0BCB1
	db	0
STORAGE_SEGMENT:	int	3Fh	;@0BCB4
	dw	2Ah	;@0BCB6
	db	0
STORAGE_TYPE_CLASS:	int	3Fh	;@0BCB9
	dw	0D7h	;@0BCBB
	db	0
DECLARE_RUNTIME_SYMBOL:	int	3Fh	;@0BCBE
	dw	31Bh	;@0BCC0
	db	0
BASIC_TYPE_FOR_KIND:	int	3Fh	;@0BCC3
	dw	2EBh	;@0BCC5
	db	0
TEMP_STORAGE_FOR_TYPE:	int	3Fh	;@0BCC8
	dw	514h	;@0BCCA
	db	0
STORAGE_IDENTITY:	int	3Fh	;@0BCCD
	dw	529h	;@0BCCF
	db	0
SET_STORAGE_FLAG_20:	int	3Fh	;@0BCD2
	dw	177h	;@0BCD4
	db	0
TYPE_CLASS_BYTE:	int	3Fh	;@0BCD7
	dw	75h	;@0BCD9
	db	0
STORAGE_FIRST_WORD:	int	3Fh	;@0BCDC
	dw	14Fh	;@0BCDE
	db	0
TYPE_ATTR_BYTE_0B:	int	3Fh	;@0BCE1
	dw	2C8h	;@0BCE3
	db	0
SET_STORAGE_ARG_COUNT:	int	3Fh	;@0BCE6
	dw	1A5h	;@0BCE8
	db	0
NEAR_PTR_SUBKIND:	int	3Fh	;@0BCEB
	dw	295h	;@0BCED
	db	0
TYPE_ATTR_BYTE_0C:	int	3Fh	;@0BCF0
	dw	2B4h	;@0BCF2
	db	0
PARAMETER_COUNT:	int	3Fh	;@0BCF5
	dw	3C7h	;@0BCF7
	db	0
IS_STRING_LITERAL_STORAGE:	int	3Fh	;@0BCFA
	dw	39Dh	;@0BCFC
	db	0
SET_STORAGE_SEGMENT:	int	3Fh	;@0BCFF
	dw	1D4h	;@0BD01
	db	0
SET_STORAGE_FIRST_WORD:	int	3Fh	;@0BD04
	dw	244h	;@0BD06
	db	0
SYMBOL_CATEGORY:	int	3Fh	;@0BD09
	dw	54h	;@0BD0B
	db	0
SYMBOL_TYPE_OF_STORAGE:	int	3Fh	;@0BD0E
	dw	302h	;@0BD10
	db	0
STORAGE_TYPE_SIZE:	int	3Fh	;@0BD13
	dw	2DCh	;@0BD15
	db	0
MAKE_ADDRESS_OF_TYPED:	int	3Fh	;@0BD18
	dw	45Fh	;@0BD1A
	db	0
	db	0, 0, 0	;@0BD1D
Y0B730	ends

Y0BD20	segment byte public 'CODE'
	assume	cs:C0BD20
	db	0CDh, 3Fh, 0, 0, 0B0h, 53h, 0, 0, 2Ch, 6, 80h, 0, 19h, 0, 0, 0	;@0BD20
Y0BD20	ends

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
	end
