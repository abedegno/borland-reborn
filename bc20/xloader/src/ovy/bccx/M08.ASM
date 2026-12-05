	.286p
	locals
C0CA10	group	Y0CA10
C0CA90	group	Y0CA90
C0CAD0	group	Y0CAD0
C0CBC0	group	Y0CBC0
C0CBF0	group	Y0CBF0
C0CC50	group	Y0CC50
C0CC80	group	Y0CC80
C0CCE0	group	Y0CCE0
C0CD50	group	Y0CD50
C0CDB0	group	Y0CDB0
C0CDF0	group	Y0CDF0
C0CE40	group	Y0CE40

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

Y0CC50	segment byte public 'CODE'
	assume	cs:C0CC50
	db	0CDh, 3Fh, 0, 0, 0D0h, 0FDh, 2, 0, 8, 0Ch, 42h, 0, 0Ch, 0, 0, 0	;@0CC50
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
BCC_INPUT_BYTE:	int	3Fh	;@0CC70
	dw	33Dh	;@0CC72
	db	0
INPUT_POSITION:	int	3Fh	;@0CC75
	dw	0A32h	;@0CC77
	db	0
COPY_STRING_LITERAL:	int	3Fh	;@0CC7A
	dw	8EDh	;@0CC7C
	db	0
SEEK_ECHO_FILE:	int	3Fh	;@0CC7F
Y0CC50	ends

Y0CC80	segment byte public 'CODE'
	assume	cs:C0CC80
	db	6Fh, 0Ah, 0	;@0CC81
POP_INPUT_CONTEXT:	int	3Fh	;@0CC84
	dw	163h	;@0CC86
	db	0
DUMP_SOURCE_LINES:	int	3Fh	;@0CC89
	dw	0B33h	;@0CC8B
	db	0
INPUT_REFILL:	int	3Fh	;@0CC8E
	dw	546h	;@0CC90
	db	0
OPEN_SOURCE_FILE:	int	3Fh	;@0CC93
	dw	8Ah	;@0CC95
	db	0
PUSH_MACRO_EXPANSION:	int	3Fh	;@0CC98
	dw	26Bh	;@0CC9A
	db	0
BCC_INPUT_STRING_PTR:	int	3Fh	;@0CC9D
	dw	4F8h	;@0CC9F
	db	0
RESTORE_ECHO_POSITION:	int	3Fh	;@0CCA2
	dw	0BE8h	;@0CCA4
	db	0
BCC_INPUT_STRING:	int	3Fh	;@0CCA7
	dw	4A6h	;@0CCA9
	db	0
	db	0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 20h, 0Ah, 3, 0, 22h, 3, 20h, 0, 5	;@0CCAC
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
MACRO_DEFINED:	int	3Fh	;@0CCD0
	dw	21Eh	;@0CCD2
	db	0
MACRO_REMOVE:	int	3Fh	;@0CCD5
	dw	1FDh	;@0CCD7
	db	0
MACRO_DEFINE:	int	3Fh	;@0CCDA
	dw	7Ch	;@0CCDC
	db	0
BCC_SYMBOL_CURRENT_TEST:	int	3Fh	;@0CCDF
Y0CC80	ends

Y0CCE0	segment byte public 'CODE'
	assume	cs:C0CCE0
	db	73h, 2, 0	;@0CCE1
MACRO_LOOKUP:	int	3Fh	;@0CCE4
	dw	29Eh	;@0CCE6
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 70h, 0Dh, 3, 0, 4Fh, 12h	;@0CCE9
	db	0BAh, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0
NESTING_CHECK:	int	3Fh	;@0CD10
	dw	0E62h	;@0CD12
	db	0
PATH_PROCESS:	int	3Fh	;@0CD15
	dw	24Eh	;@0CD17
	db	0
RUN_LINKER:	int	3Fh	;@0CD1A
	dw	60Dh	;@0CD1C
	db	0
EXPAND_RESPONSE_FILES:	int	3Fh	;@0CD1F
	dw	102Fh	;@0CD21
	db	0
ADD_DEFAULT_EXTENSION:	int	3Fh	;@0CD24
	dw	12Eh	;@0CD26
	db	0
PROCESS_FILE_ARGUMENT:	int	3Fh	;@0CD29
	dw	1D3h	;@0CD2B
	db	0
BCC_STRING_FILE_APPEND:	int	3Fh	;@0CD2E
	dw	5B2h	;@0CD30
	db	0
FATAL_EXIT:	int	3Fh	;@0CD33
	dw	0E41h	;@0CD35
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 80h, 20h, 3, 0, 9Ch, 8	;@0CD38
	db	70h, 0, 9, 0, 0, 0
Y0CCE0	ends

Y0CD50	segment byte public 'CODE'
	assume	cs:C0CD50
	db	10h dup (0)	;@0CD50
ADD_STARTUP_ENTRY:	int	3Fh	;@0CD60
	dw	82Ch	;@0CD62
	db	0
REGISTER_NAME:	int	3Fh	;@0CD65
	dw	0	;@0CD67
	db	0
DEFINE_FAR_SEGMENT:	int	3Fh	;@0CD6A
	dw	68Eh	;@0CD6C
	db	0
PTR_SCALE_TYPE:	int	3Fh	;@0CD6F
	dw	78Eh	;@0CD71
	db	0
BCC_TOKEN_FLAG:	int	3Fh	;@0CD74
	dw	6Ch	;@0CD76
	db	0
INIT_SEGMENT_NAMES:	int	3Fh	;@0CD79
	dw	0A5h	;@0CD7B
	db	0
ADD_EXIT_ENTRY:	int	3Fh	;@0CD7E
	dw	864h	;@0CD80
	db	0
BCC_INTERN_STRING:	int	3Fh	;@0CD83
	dw	65Ah	;@0CD85
	db	0
EMIT_STARTUP_EXIT_RECORD:	int	3Fh	;@0CD88
	dw	7B2h	;@0CD8A
	db	0
	db	0, 0, 0, 0CDh, 3Fh, 0, 0, 0C0h, 29h, 3, 0, 22h, 5, 48h, 0, 1, 0	;@0CD8D
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0CD50	ends

Y0CDB0	segment byte public 'CODE'
	assume	cs:C0CDB0
	db	0CDh, 3Fh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh	;@0CDB0
	db	0, 0, 30h, 2Fh, 3, 0, 2Fh, 0, 2, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0
Y0CDB0	ends

Y0CDF0	segment byte public 'CODE'
	assume	cs:C0CDF0
	db	0CDh, 3Fh, 0, 0, 70h, 2Fh, 3, 0, 0FCh, 0, 0, 0, 1, 0, 0, 0, 0	;@0CDF0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 80h, 30h, 3
	db	0, 2Bh, 7, 5Eh, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0
Y0CDF0	ends

Y0CE40	segment byte public 'CODE'
	assume	cs:C0CE40
DEBUG_NUMBERS:	int	3Fh	;@0CE40
	dw	40h	;@0CE42
	db	0
C56_EMIT_NAME:	int	3Fh	;@0CE45
	dw	5F8h	;@0CE47
	db	0
DUMP_ALL:	int	3Fh	;@0CE4A
	dw	34Eh	;@0CE4C
	db	0
	db	0, 0CDh, 3Fh, 0, 0, 10h, 38h, 3, 0, 0B3h, 7, 0A2h, 0, 2, 0, 0	;@0CE4F
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
EMIT_EXTDEF_PUBDEF_RECORDS:	int	3Fh	;@0CE70
	dw	0	;@0CE72
	db	0
OBJ_PUT_SYMBOL_NAME:	int	3Fh	;@0CE75
	dw	6A8h	;@0CE77
	db	0
	db	0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 70h, 40h, 3, 0, 87h, 5, 0Ch	;@0CE7A
	db	0, 8, 0, 0, 0
Y0CE40	ends
	end
