	.286p
	locals
C0C3A0	group	Y0C3A0
C0C3E0	group	Y0C3E0
C0C420	group	Y0C420
C0C470	group	Y0C470
C0C4A0	group	Y0C4A0
C0C4D0	group	Y0C4D0
C0C500	group	Y0C500
C0C560	group	Y0C560
C0C590	group	Y0C590
C0C5D0	group	Y0C5D0
C0C630	group	Y0C630
C0C680	group	Y0C680

Y0C3A0	segment byte public 'CODE'
	assume	cs:C0C3A0
	db	0CDh, 3Fh, 0, 0, 0E0h, 0B6h, 1, 0, 0EBh, 1, 24h, 0, 2, 0, 0, 0	;@0C3A0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
MAKE_MEMBER_POINTER:	int	3Fh	;@0C3C0
	dw	0	;@0C3C2
	db	0
MAKE_INITIALIZED_TEMP:	int	3Fh	;@0C3C5
	dw	160h	;@0C3C7
	db	0
	db	0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0F0h, 0B8h, 1, 0, 32h, 1, 1Ch	;@0C3CA
	db	0, 2, 0, 0, 0
Y0C3A0	ends

Y0C3E0	segment byte public 'CODE'
	assume	cs:C0C3E0
	db	10h dup (0)	;@0C3E0
FIND_NAMED_FUNCTION_PREPARED:	int	3Fh	;@0C3F0
	dw	0C8h	;@0C3F2
	db	0
EVAL_CONSTANT_CONDITION:	int	3Fh	;@0C3F5
	dw	0	;@0C3F7
	db	0
	db	0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 40h, 0BAh, 1, 0, 17h, 3, 0Eh	;@0C3FA
	db	0, 0Bh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0C3E0	ends

Y0C420	segment byte public 'CODE'
	assume	cs:C0C420
SKIP_TO_SYNC_TOKEN:	int	3Fh	;@0C420
	dw	1FAh	;@0C422
	db	0
SKIP_BRACE_GROUP:	int	3Fh	;@0C425
	dw	21Eh	;@0C427
	db	0
NAME_TEXT_COPY:	int	3Fh	;@0C42A
	dw	268h	;@0C42C
	db	0
REPORT_NAME_DIAGNOSTIC:	int	3Fh	;@0C42F
	dw	17Fh	;@0C431
	db	0
REPORT_TOKEN_DIAGNOSTIC:	int	3Fh	;@0C434
	dw	1A5h	;@0C436
	db	0
REPORT_CURRENT_TOKEN:	int	3Fh	;@0C439
	dw	1E7h	;@0C43B
	db	0
REPORT_DIAGNOSTIC:	int	3Fh	;@0C43E
	dw	13Ch	;@0C440
	db	0
REPORT_DIAGNOSTIC_LINE:	int	3Fh	;@0C443
	dw	15Eh	;@0C445
	db	0
MEMBER_NAME_TEXT:	int	3Fh	;@0C448
	dw	2EDh	;@0C44A
	db	0
SYMBOL_NAME_TEXT:	int	3Fh	;@0C44D
	dw	2C3h	;@0C44F
	db	0
REPORT_DIAGNOSTIC_AT:	int	3Fh	;@0C452
	dw	4Eh	;@0C454
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 70h, 0BDh, 1, 0, 0B3h	;@0C457
	db	3, 34h, 0, 2, 0, 0, 0
Y0C420	ends

Y0C470	segment byte public 'CODE'
	assume	cs:C0C470
	db	10h dup (0)	;@0C470
COMPILE_INLINE_BODY:	int	3Fh	;@0C480
	dw	1BAh	;@0C482
	db	0
RECORD_INLINE_BODY:	int	3Fh	;@0C485
	dw	0	;@0C487
	db	0
	db	0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 60h, 0C1h, 1, 0, 69h, 9, 6Eh	;@0C48A
	db	0, 5, 0, 0, 0
Y0C470	ends

Y0C4A0	segment byte public 'CODE'
	assume	cs:C0C4A0
	db	10h dup (0)	;@0C4A0
BEGIN_FUNCTION_BODY:	int	3Fh	;@0C4B0
	dw	74Fh	;@0C4B2
	db	0
END_FUNCTION_BODY:	int	3Fh	;@0C4B5
	dw	8EEh	;@0C4B7
	db	0
DECLARE_PARAMETERS:	int	3Fh	;@0C4BA
	dw	51Ah	;@0C4BC
	db	0
DECLARE_HIDDEN_RETURN_PARAM:	int	3Fh	;@0C4BF
	dw	6BAh	;@0C4C1
	db	0
COMPILE_FUNCTION_DEFINITION:	int	3Fh	;@0C4C4
	dw	294h	;@0C4C6
	db	0
	db	7 dup (0)	;@0C4C9
Y0C4A0	ends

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
	end
