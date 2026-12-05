	.286p
	locals
C0C8B0	group	Y0C8B0
C0C8F0	group	Y0C8F0
C0C930	group	Y0C930
C0C950	group	Y0C950
C0C970	group	Y0C970
C0C9A0	group	Y0C9A0
C0C9E0	group	Y0C9E0
C0CA10	group	Y0CA10
C0CA90	group	Y0CA90
C0CAD0	group	Y0CAD0
C0CBC0	group	Y0CBC0
C0CBF0	group	Y0CBF0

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

Y0CA10	segment byte public 'CODE'
	assume	cs:C0CA10
	db	0, 0, 0	;@0CA10
ALLOC_SCOPE:	int	3Fh	;@0CA13
	dw	9F7h	;@0CA15
	db	0
GET_TYPE_DEBUG_ID:	int	3Fh	;@0CA18
	dw	397h	;@0CA1A
	db	0
BCC_TYPE_CREATE:	int	3Fh	;@0CA1D
	dw	49Ch	;@0CA1F
	db	0
PUSH_SCOPE:	int	3Fh	;@0CA22
	dw	0A58h	;@0CA24
	db	0
C56_NAME_FLAGS:	int	3Fh	;@0CA27
	dw	1033h	;@0CA29
	db	0
COPY_TYPE_RECORD:	int	3Fh	;@0CA2C
	dw	35h	;@0CA2E
	db	0
C0FIND:	int	3Fh	;@0CA31
	dw	618h	;@0CA33
	db	0
PREPARE_SYMBOL:	int	3Fh	;@0CA36
	dw	0D87h	;@0CA38
	db	0
GET_PREPARED_SYMBOL:	int	3Fh	;@0CA3B
	dw	0FB9h	;@0CA3D
	db	0
CLEAR_PREPARED_FLAGS:	int	3Fh	;@0CA40
	dw	0FE2h	;@0CA42
	db	0
POP_SCOPE:	int	3Fh	;@0CA45
	dw	0A88h	;@0CA47
	db	0
TOKEN_FROM_NAME:	int	3Fh	;@0CA4A
	dw	25Eh	;@0CA4C
	db	0
FIND_NAME_IN_LIST:	int	3Fh	;@0CA4F
	dw	662h	;@0CA51
	db	0
SET_PREPARED_FLAGS:	int	3Fh	;@0CA54
	dw	0F8Bh	;@0CA56
	db	0
GET_PREPARED_FLAGS:	int	3Fh	;@0CA59
	dw	0F62h	;@0CA5B
	db	0
DECLARE_MEMBER:	int	3Fh	;@0CA5E
	dw	8B5h	;@0CA60
	db	0
C9_CLEAR_MEMBER_TABLES:	int	3Fh	;@0CA63
	dw	74Fh	;@0CA65
	db	0
DECLARE_TAG:	int	3Fh	;@0CA68
	dw	536h	;@0CA6A
	db	0
DECLARE_GLOBAL_SYMBOL:	int	3Fh	;@0CA6D
	dw	964h	;@0CA6F
	db	0
CACHE_MEMBER_LOOKUP:	int	3Fh	;@0CA72
	dw	79Ah	;@0CA74
	db	0
SET_TYPE_DEBUG_ID:	int	3Fh	;@0CA77
	dw	3ECh	;@0CA79
	db	0
DECLARE_MEMBER_ALIAS:	int	3Fh	;@0CA7C
	dw	5CDh	;@0CA7E
	db	0
FIND_SYMBOL_IN_SCOPES:	int	3Fh	;@0CA81
	dw	6AEh	;@0CA83
	db	0
ALLOC_SYMBOL_ENTRY:	int	3Fh	;@0CA86
	dw	446h	;@0CA88
	db	0
FIND_EQUIVALENT_TYPE:	int	3Fh	;@0CA8B
	dw	7Ah	;@0CA8D
	db	0
Y0CA10	ends

Y0CA90	segment byte public 'CODE'
	assume	cs:C0CA90
INTERN_QUALIFIED_TYPE:	int	3Fh	;@0CA90
	dw	117h	;@0CA92
	db	0
FIND_MEMBER_BY_NAME:	int	3Fh	;@0CA95
	dw	7E1h	;@0CA97
	db	0
LOOKUP_NAME:	int	3Fh	;@0CA9A
	dw	713h	;@0CA9C
	db	0
LIST_CONS:	int	3Fh	;@0CA9F
	dw	104Dh	;@0CAA1
	db	0
C0MARK:	int	3Fh	;@0CAA4
	dw	10B9h	;@0CAA6
	db	0
LIST_CELL_FREE:	int	3Fh	;@0CAA9
	dw	1079h	;@0CAAB
	db	0
ALLOC_FORMAL_RECORD:	int	3Fh	;@0CAAE
	dw	10EDh	;@0CAB0
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 40h, 0ACh	;@0CAB3
	db	2, 0, 16h, 1, 10h, 0, 3, 0, 0, 0
Y0CA90	ends

Y0CAD0	segment byte public 'CODE'
	assume	cs:C0CAD0
	db	10h dup (0)	;@0CAD0
PEEK_TOKEN:	int	3Fh	;@0CAE0
	dw	2Dh	;@0CAE2
	db	0
ADVANCE_TOKEN:	int	3Fh	;@0CAE5
	dw	0A3h	;@0CAE7
	db	0
NEXT_LITERAL_CHAR:	int	3Fh	;@0CAEA
	dw	0	;@0CAEC
	db	0
	db	0, 0CDh, 3Fh, 0, 0, 70h, 0ADh, 2, 0, 0C7h, 10h, 9Ah, 0, 0Bh, 0	;@0CAEF
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
DEFINE_COMMAND_LINE_MACROS:	int	3Fh	;@0CB10
	dw	0EB1h	;@0CB12
	db	0
BCC_REVERSE_PATHS:	int	3Fh	;@0CB15
	dw	0CEAh	;@0CB17
	db	0
COMPILE_ONE_FILE:	int	3Fh	;@0CB1A
	dw	0	;@0CB1C
	db	0
MODE_FALLBACK:	int	3Fh	;@0CB1F
	dw	235h	;@0CB21
	db	0
REMOVE_COMMAND_LINE_MACRO:	int	3Fh	;@0CB24
	dw	0C5Dh	;@0CB26
	db	0
SAVE_WARNINGS_AS_DEFAULT:	int	3Fh	;@0CB29
	dw	2FBh	;@0CB2B
	db	0
RESET_WARNINGS_TO_DEFAULT:	int	3Fh	;@0CB2E
	dw	2DCh	;@0CB30
	db	0
RECORD_SOURCE_NAME:	int	3Fh	;@0CB33
	dw	249h	;@0CB35
	db	0
OPEN_INCLUDE_FILE:	int	3Fh	;@0CB38
	dw	0E49h	;@0CB3A
	db	0
APPLY_OPTION:	int	3Fh	;@0CB3D
	dw	31Ah	;@0CB3F
	db	0
ADD_COMMAND_LINE_MACRO:	int	3Fh	;@0CB42
	dw	0AD6h	;@0CB44
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0E0h, 0BEh, 2, 0, 0F2h	;@0CB47
	db	1, 0Ch, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0
BCC_SYMBOL_CREATE:	int	3Fh	;@0CB70
	dw	79h	;@0CB72
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0E0h, 0C0h, 2	;@0CB75
	db	0, 0A3h, 15h, 0DAh, 0, 0Bh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0
COMMENT_LINE:	int	3Fh	;@0CBA0
	dw	1536h	;@0CBA2
	db	0
SCAN_NEXT:	int	3Fh	;@0CBA5
	dw	1167h	;@0CBA7
	db	0
SCAN_WRITE:	int	3Fh	;@0CBAA
	dw	110Ah	;@0CBAC
	db	0
REPORT_PRAGMA_ERROR:	int	3Fh	;@0CBAF
	dw	0	;@0CBB1
	db	0
SCAN_EMPTY:	int	3Fh	;@0CBB4
	dw	159Ch	;@0CBB6
	db	0
DIRECTIVE_START:	int	3Fh	;@0CBB9
	dw	1Fh	;@0CBBB
	db	0
BCC_SCAN_FINISH_FAR:	int	3Fh	;@0CBBE
Y0CAD0	ends

Y0CBC0	segment byte public 'CODE'
	assume	cs:C0CBC0
	db	6Bh, 13h, 0	;@0CBC0
COMMENT_BLOCK:	int	3Fh	;@0CBC3
	dw	1483h	;@0CBC5
	db	0
SCAN_TOKEN:	int	3Fh	;@0CBC8
	dw	0F2Eh	;@0CBCA
	db	0
TOKEN_TRIM:	int	3Fh	;@0CBCD
	dw	92Bh	;@0CBCF
	db	0
SCAN_EMIT_FAR:	int	3Fh	;@0CBD2
	dw	112Dh	;@0CBD4
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0C0h, 0D7h, 2, 0, 5Ah	;@0CBD7
	db	24h, 94h, 1, 0Fh, 0, 0, 0
Y0CBC0	ends

Y0CBF0	segment byte public 'CODE'
	assume	cs:C0CBF0
	db	10h dup (0)	;@0CBF0
INIT_LEXER_STATE:	int	3Fh	;@0CC00
	dw	0BAh	;@0CC02
	db	0
FLUSH_PENDING_POOL:	int	3Fh	;@0CC05
	dw	23B0h	;@0CC07
	db	0
NAME_VALIDATE:	int	3Fh	;@0CC0A
	dw	0CDFh	;@0CC0C
	db	0
LEX_IDENTIFIER:	int	3Fh	;@0CC0F
	dw	1284h	;@0CC11
	db	0
LEX_WHITESPACE:	int	3Fh	;@0CC14
	dw	11F6h	;@0CC16
	db	0
INIT_LEXER_POOLS:	int	3Fh	;@0CC19
	dw	0	;@0CC1B
	db	0
LEX_COMPARE:	int	3Fh	;@0CC1E
	dw	1A24h	;@0CC20
	db	0
NEXT_POOL_CHARACTER:	int	3Fh	;@0CC23
	dw	22F4h	;@0CC25
	db	0
LEX_READ:	int	3Fh	;@0CC28
	dw	0A83h	;@0CC2A
	db	0
LEX_NEWLINE:	int	3Fh	;@0CC2D
	dw	118Ch	;@0CC2F
	db	0
DECODE_ESCAPE_CHAR:	int	3Fh	;@0CC32
	dw	1CF0h	;@0CC34
	db	0
BCC_LEX_RESTORE:	int	3Fh	;@0CC37
	dw	217Fh	;@0CC39
	db	0
CLASSIFY_IDENTIFIER:	int	3Fh	;@0CC3C
	dw	1333h	;@0CC3E
	db	0
LEX_HASH:	int	3Fh	;@0CC41
	dw	0A52h	;@0CC43
	db	0
LEX_NEXT_TOKEN:	int	3Fh	;@0CC46
	dw	101h	;@0CC48
	db	0
	db	5 dup (0)	;@0CC4B
Y0CBF0	ends
	end
