	.286p
	locals
C0CC50	group	Y0CC50
C0CC80	group	Y0CC80
C0CCE0	group	Y0CCE0
C0CD50	group	Y0CD50
C0CDB0	group	Y0CDB0
C0CDF0	group	Y0CDF0
C0CE40	group	Y0CE40
C0CE90	group	Y0CE90
C0CEC0	group	Y0CEC0
C0CEF0	group	Y0CEF0
C0CF20	group	Y0CF20
C0CF50	group	Y0CF50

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
	end
