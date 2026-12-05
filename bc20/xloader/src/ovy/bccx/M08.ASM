	.286p
	locals
C0D300	group	Y0D300
C0D370	group	Y0D370
C0D3A0	group	Y0D3A0
C0D3E0	group	Y0D3E0
C0D480	group	Y0D480
C0D4B0	group	Y0D4B0
C0D520	group	Y0D520
C0D570	group	Y0D570
C0D5A0	group	Y0D5A0
C0D630	group	Y0D630
C0D670	group	Y0D670
C0D6A0	group	Y0D6A0

Y0D300	segment byte public 'CODE'
	assume	cs:C0D300
SET_SYMBOL_FLAG_20:	int	3Fh	;@0D300
	dw	0D95h	;@0D302
	db	0
BUILD_SYMBOL_OPERAND:	int	3Fh	;@0D305
	dw	0B87h	;@0D307
	db	0
LOOKUP_SYMBOL:	int	3Fh	;@0D30A
	dw	43h	;@0D30C
	db	0
GET_SYMBOL_WORD_10:	int	3Fh	;@0D30F
	dw	0E42h	;@0D311
	db	0
LOOKUP_MEMBER:	int	3Fh	;@0D314
	dw	8F5h	;@0D316
	db	0
SET_SYMBOL_OFFSET:	int	3Fh	;@0D319
	dw	0DD3h	;@0D31B
	db	0
WARN_UNUSED_SYMBOLS:	int	3Fh	;@0D31E
	dw	771h	;@0D320
	db	0
SET_SYMBOL_SEGMENT:	int	3Fh	;@0D323
	dw	0DEAh	;@0D325
	db	0
SET_SYMBOL_WORD_10:	int	3Fh	;@0D328
	dw	0E01h	;@0D32A
	db	0
GET_SYMBOL_KIND:	int	3Fh	;@0D32D
	dw	0E18h	;@0D32F
	db	0
GET_SYMBOL_TYPE:	int	3Fh	;@0D332
	dw	0E2Eh	;@0D334
	db	0
GET_STRING_LITERAL_SYMBOL:	int	3Fh	;@0D337
	dw	0E73h	;@0D339
	db	0
GET_SYMBOL_OFFSET:	int	3Fh	;@0D33C
	dw	0DABh	;@0D33E
	db	0
SET_SYMBOL_SEGMENT_FLAGGED:	int	3Fh	;@0D341
	dw	0E56h	;@0D343
	db	0
BCC_STMT_FIND2:	int	3Fh	;@0D346
	dw	0DDh	;@0D348
	db	0
DECLARE_NAMED_GLOBAL:	int	3Fh	;@0D34B
	dw	0C84h	;@0D34D
	db	0
SYMBOL_ELEMENT_KIND:	int	3Fh	;@0D350
	dw	0D68h	;@0D352
	db	0
GET_SYMBOL_SEGMENT:	int	3Fh	;@0D355
	dw	0DBFh	;@0D357
	db	0
DECLARE_SYMBOL:	int	3Fh	;@0D35A
	dw	16Bh	;@0D35C
	db	0
ADD_STRUCT_MEMBER:	int	3Fh	;@0D35F
	dw	0AF5h	;@0D361
	db	0
CREATE_SCOPE:	int	3Fh	;@0D364
	dw	0	;@0D366
	db	0
WARN_USE_BEFORE_ASSIGN:	int	3Fh	;@0D369
	dw	0D3Bh	;@0D36B
	db	0
DECLARE_UNNAMED_SYMBOL:	int	3Fh	;@0D36E
Y0D300	ends

Y0D370	segment byte public 'CODE'
	assume	cs:C0D370
	db	1Bh, 0Dh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh	;@0D370
	db	0, 0, 0C0h, 48h, 4, 0, 4Fh, 18h, 52h, 1, 3, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0D370	ends

Y0D3A0	segment byte public 'CODE'
	assume	cs:C0D3A0
PARSE_BLOCK_BODY:	int	3Fh	;@0D3A0
	dw	0	;@0D3A2
	db	0
CHECK_EXPRESSION_EFFECT:	int	3Fh	;@0D3A5
	dw	14C3h	;@0D3A7
	db	0
MARK_SYMBOLS_REFERENCED:	int	3Fh	;@0D3AA
	dw	15CCh	;@0D3AC
	db	0
	db	0, 0CDh, 3Fh, 0, 0, 80h, 62h, 4, 0, 89h, 0Fh, 34h, 0, 0Fh, 0, 0	;@0D3AF
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
NEW_REAL_CONSTANT_NODE:	int	3Fh	;@0D3D0
	dw	1E3h	;@0D3D2
	db	0
NEW_EXPR_LEAF:	int	3Fh	;@0D3D5
	dw	94h	;@0D3D7
	db	0
NEW_EXPR_NODE:	int	3Fh	;@0D3DA
	dw	24h	;@0D3DC
	db	0
EXPAND_COMPOUND_ASSIGN:	int	3Fh	;@0D3DF
Y0D3A0	ends

Y0D3E0	segment byte public 'CODE'
	assume	cs:C0D3E0
	db	30h, 0Bh, 0	;@0D3E1
NARROW_INTEGER_EXPR:	int	3Fh	;@0D3E4
	dw	0AA4h	;@0D3E6
	db	0
SEG_PTR_FROM_FAR_ADJUST:	int	3Fh	;@0D3E9
	dw	0EFEh	;@0D3EB
	db	0
IS_ADDRESSABLE_NODE:	int	3Fh	;@0D3EE
	dw	0AFBh	;@0D3F0
	db	0
EXPR_POOL_IS_RESET:	int	3Fh	;@0D3F3
	dw	0	;@0D3F5
	db	0
RESET_EXPR_POOL:	int	3Fh	;@0D3F8
	dw	13h	;@0D3FA
	db	0
NEW_CONSTANT_EXPR:	int	3Fh	;@0D3FD
	dw	175h	;@0D3FF
	db	0
NEW_BITFIELD_NODE:	int	3Fh	;@0D402
	dw	248h	;@0D404
	db	0
NEW_EXPR_NODE_MODE:	int	3Fh	;@0D407
	dw	103h	;@0D409
	db	0
TREE_HAS_SIDE_EFFECTS:	int	3Fh	;@0D40C
	dw	0E3Dh	;@0D40E
	db	0
CONVERT_EXPRESSION_TYPE:	int	3Fh	;@0D411
	dw	2A9h	;@0D413
	db	0
EXPAND_POST_INC_DEC:	int	3Fh	;@0D416
	dw	0B88h	;@0D418
	db	0
	db	0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 50h, 72h, 4, 0, 46h, 0Dh, 7Ah	;@0D41B
	db	0, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
BCC_STMT_BEGIN:	int	3Fh	;@0D440
	dw	60h	;@0D442
	db	0
BCC_STMT_BIND_TYPE:	int	3Fh	;@0D445
	dw	983h	;@0D447
	db	0
PARSE_PARAMETER_LIST:	int	3Fh	;@0D44A
	dw	5E6h	;@0D44C
	db	0
PARSE_PARAM_DECLARATOR:	int	3Fh	;@0D44F
	dw	31h	;@0D451
	db	0
PARSE_ABSTRACT_DECLARATOR:	int	3Fh	;@0D454
	dw	51h	;@0D456
	db	0
PTR_TYPE_FOR_MODIFIER:	int	3Fh	;@0D459
	dw	0C79h	;@0D45B
	db	0
BUILD_FUNCTION_TYPE:	int	3Fh	;@0D45E
	dw	0BE9h	;@0D460
	db	0
IS_BARE_DECLARATOR:	int	3Fh	;@0D463
	dw	0BCCh	;@0D465
	db	0
BCC_STMT_DECL_NEW:	int	3Fh	;@0D468
	dw	0	;@0D46A
	db	0
	db	0, 0, 0, 0CDh, 3Fh, 0, 0, 20h, 80h, 4, 0, 30h, 0, 0, 0, 1, 0, 0	;@0D46D
	db	0
Y0D3E0	ends

Y0D480	segment byte public 'CODE'
	assume	cs:C0D480
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0	;@0D480
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 60h, 80h
	db	4, 0, 0Bh, 0Bh, 3Ah, 0, 14h, 0, 0, 0
Y0D480	ends

Y0D4B0	segment byte public 'CODE'
	assume	cs:C0D4B0
	db	10h dup (0)	;@0D4B0
NEW_ARRAY_TYPE:	int	3Fh	;@0D4C0
	dw	11h	;@0D4C2
	db	0
NEW_STRUCT_TYPE:	int	3Fh	;@0D4C5
	dw	1B0h	;@0D4C7
	db	0
NEW_POINTER_TYPE:	int	3Fh	;@0D4CA
	dw	15Eh	;@0D4CC
	db	0
RESERVE_ARRAY_STORAGE:	int	3Fh	;@0D4CF
	dw	830h	;@0D4D1
	db	0
GET_TYPE_KIND:	int	3Fh	;@0D4D4
	dw	0AA2h	;@0D4D6
	db	0
ALLOC_ARRAY_SEGMENTS:	int	3Fh	;@0D4D9
	dw	7EAh	;@0D4DB
	db	0
NEW_FUNCTION_TYPE:	int	3Fh	;@0D4DE
	dw	10Eh	;@0D4E0
	db	0
GET_TYPE_QUALIFIERS:	int	3Fh	;@0D4E3
	dw	0A7Ch	;@0D4E5
	db	0
TYPE_ALIGNMENT_OR_HUGE_PAD:	int	3Fh	;@0D4E8
	dw	9F3h	;@0D4EA
	db	0
GET_TYPE_FLAGS:	int	3Fh	;@0D4ED
	dw	0A45h	;@0D4EF
	db	0
GET_TYPE_FLAGS_ALT:	int	3Fh	;@0D4F2
	dw	0A8Fh	;@0D4F4
	db	0
COUNT_PARAMETERS:	int	3Fh	;@0D4F7
	dw	0AB5h	;@0D4F9
	db	0
SIZE_OF_TYPE_CHECKED:	int	3Fh	;@0D4FC
	dw	1EBh	;@0D4FE
	db	0
IS_BASED_POINTER:	int	3Fh	;@0D501
	dw	0A58h	;@0D503
	db	0
TYPE_RECORDS_COMPATIBLE:	int	3Fh	;@0D506
	dw	321h	;@0D508
	db	0
BCC_INTEGER_COERCE:	int	3Fh	;@0D50B
	dw	60Fh	;@0D50D
	db	0
RESERVE_ARRAY_REMAINDER:	int	3Fh	;@0D510
	dw	927h	;@0D512
	db	0
ADVANCE_IF_SEGMENT_FULL:	int	3Fh	;@0D515
	dw	900h	;@0D517
	db	0
KIND_TIMES_10:	int	3Fh	;@0D51A
	dw	0	;@0D51C
	db	0
MAKE_ENUM_TYPE:	int	3Fh	;@0D51F
Y0D4B0	ends

Y0D520	segment byte public 'CODE'
	assume	cs:C0D520
	db	0CDh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0	;@0D521
	db	0B0h, 8Bh, 4, 0, 61h, 13h, 8Eh, 1, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0
EMIT_OBJ_SYMBOLS:	int	3Fh	;@0D550
	dw	0	;@0D552
	db	0
EMIT_LOCALS_DEBUG_INFO:	int	3Fh	;@0D555
	dw	0F74h	;@0D557
	db	0
WRITE_LINKER_NAME:	int	3Fh	;@0D55A
	dw	0BD7h	;@0D55C
	db	0
EMIT_SCOPE_DEBUG_INFO:	int	3Fh	;@0D55F
	dw	0D03h	;@0D561
	db	0
BCC_DEBUG_VALUE_MARK:	int	3Fh	;@0D564
	dw	0CD5h	;@0D566
	db	0
EMIT_GLOBALS_DEBUG_INFO:	int	3Fh	;@0D569
	dw	10CEh	;@0D56B
	db	0
	db	0, 0	;@0D56E
Y0D520	ends

Y0D570	segment byte public 'CODE'
	assume	cs:C0D570
	db	0CDh, 3Fh, 0, 0, 0B0h, 0A0h, 4, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0	;@0D570
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0D570	ends

Y0D5A0	segment byte public 'CODE'
	assume	cs:C0D5A0
	db	0CDh, 3Fh, 0, 0, 0C0h, 0A0h, 4, 0, 9Ch, 1, 2Ah, 0, 3, 0, 0, 0	;@0D5A0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
CLEAR_BACKEND_STATE:	int	3Fh	;@0D5C0
	dw	0	;@0D5C2
	db	0
SHUT_DOWN_BACKEND:	int	3Fh	;@0D5C5
	dw	15Bh	;@0D5C7
	db	0
INIT_BACKEND:	int	3Fh	;@0D5CA
	dw	16h	;@0D5CC
	db	0
	db	0, 0CDh, 3Fh, 0, 0, 90h, 0A2h, 4, 0, 0FBh, 1, 24h, 0, 1, 0, 0	;@0D5CF
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0B0h, 0A4h
	db	4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0C0h, 0A4h, 4, 0, 0C4h, 10h, 44h
	db	0, 0Dh, 0, 0, 0
Y0D5A0	ends

Y0D630	segment byte public 'CODE'
	assume	cs:C0D630
	db	10h dup (0)	;@0D630
EMIT_CODE_BYTE:	int	3Fh	;@0D640
	dw	0	;@0D642
	db	0
OPEN_OUTPUT_FILE:	int	3Fh	;@0D645
	dw	218h	;@0D647
	db	0
EMIT_SWITCH_JUMP:	int	3Fh	;@0D64A
	dw	29Ch	;@0D64C
	db	0
DEFINE_ASM_LABEL:	int	3Fh	;@0D64F
	dw	0B5h	;@0D651
	db	0
ADD_ASM_JUMP:	int	3Fh	;@0D654
	dw	0C4h	;@0D656
	db	0
EMIT_SWITCH_TABLE_LOAD:	int	3Fh	;@0D659
	dw	2C8h	;@0D65B
	db	0
EMIT_PUSH_RETURN_ADDRESS:	int	3Fh	;@0D65E
	dw	348h	;@0D660
	db	0
EMIT_THIS_ADJUST_THUNK:	int	3Fh	;@0D663
	dw	137h	;@0D665
	db	0
ADD_NAMED_FIXUP:	int	3Fh	;@0D668
	dw	3CDh	;@0D66A
	db	0
EMIT_CS_JMP_BX_DISP:	int	3Fh	;@0D66D
	db	92h	;@0D66F
Y0D630	ends

Y0D670	segment byte public 'CODE'
	assume	cs:C0D670
	db	3, 0	;@0D670
EMIT_LOAD_DATA_SEGMENT:	int	3Fh	;@0D672
	dw	2E6h	;@0D674
	db	0
ENCODE_ASM_INSTRUCTION:	int	3Fh	;@0D677
	dw	3E6h	;@0D679
	db	0
EMIT_CODE_WORD:	int	3Fh	;@0D67C
	dw	50h	;@0D67E
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0D0h	;@0D681
	db	0B5h, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0D670	ends

Y0D6A0	segment byte public 'CODE'
	assume	cs:C0D6A0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0	;@0D6A0
	db	0E0h, 0B5h, 4, 0, 0A9h, 0Dh, 20h, 0, 0Fh, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0D6A0	ends
	end
