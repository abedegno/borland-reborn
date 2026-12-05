	.286p
	locals
C0DDD0	group	Y0DDD0
C0DE00	group	Y0DE00
C0DE50	group	Y0DE50
C0DEB0	group	Y0DEB0
C0DEE0	group	Y0DEE0
C0DF30	group	Y0DF30
C0DF60	group	Y0DF60
C0DF90	group	Y0DF90
C0DFD0	group	Y0DFD0
C0E000	group	Y0E000
C0E030	group	Y0E030
C0E050	group	Y0E050

Y0DDD0	segment byte public 'CODE'
	assume	cs:C0DDD0
INIT_VECTOR_ELEMENTS:	int	3Fh	;@0DDD0
	dw	1F9h	;@0DDD2
	db	0
BUILD_SPECIAL_MEMBER_BODY:	int	3Fh	;@0DDD5
	dw	0BC2h	;@0DDD7
	db	0
	db	0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 40h, 0C2h, 5, 0, 17h, 5, 1Ch	;@0DDDA
	db	0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0DDD0	ends

Y0DE00	segment byte public 'CODE'
	assume	cs:C0DE00
IS_FRIEND:	int	3Fh	;@0DE00
	dw	2F3h	;@0DE02
	db	0
FIND_MEMBER_REPORT:	int	3Fh	;@0DE05
	dw	191h	;@0DE07
	db	0
FIND_MEMBER_IN_BASES:	int	3Fh	;@0DE0A
	dw	45h	;@0DE0C
	db	0
SYMBOL_ACCESSIBLE:	int	3Fh	;@0DE0F
	dw	4D0h	;@0DE11
	db	0
MEMBER_ACCESSIBLE:	int	3Fh	;@0DE14
	dw	465h	;@0DE16
	db	0
FIND_MEMBER_QUIET:	int	3Fh	;@0DE19
	dw	1DCh	;@0DE1B
	db	0
ACCESS_MODE_VIA_BASES_FAR:	int	3Fh	;@0DE1E
	dw	204h	;@0DE20
	db	0
	int	3Fh	;@0DE23
	dw	362h	;@0DE25
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 80h, 0C7h, 5, 0, 0CCh	;@0DE28
	db	4, 4Ch, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0
Y0DE00	ends

Y0DE50	segment byte public 'CODE'
	assume	cs:C0DE50
EMIT_ASM_EXTERNALS:	int	3Fh	;@0DE50
	dw	63h	;@0DE52
	db	0
EMIT_HEX_BYTE_LIST:	int	3Fh	;@0DE55
	dw	0	;@0DE57
	db	0
EMIT_ASM_SYMBOL_NAME:	int	3Fh	;@0DE5A
	dw	3D1h	;@0DE5C
	db	0
	db	0, 0CDh, 3Fh, 0, 0, 0A0h, 0CCh, 5, 0, 16h, 5, 48h, 0, 3, 0, 0	;@0DE5F
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
ENCODE_ASM_SYMBOL:	int	3Fh	;@0DE80
	dw	0	;@0DE82
	db	0
	int	3Fh	;@0DE85
	dw	2FDh	;@0DE87
	db	0
	int	3Fh	;@0DE8A
	dw	46Eh	;@0DE8C
	db	0
	db	0, 0CDh, 3Fh, 0, 0, 0, 0D2h, 5, 0, 68h, 8, 4, 0, 5, 0, 0, 0, 0	;@0DE8F
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0DE50	ends

Y0DEB0	segment byte public 'CODE'
	assume	cs:C0DEB0
UNLINK_NODE:	int	3Fh	;@0DEB0
	dw	798h	;@0DEB2
	db	0
IS_BLOCK_EMPTY:	int	3Fh	;@0DEB5
	dw	459h	;@0DEB7
	db	0
INVERT_JUMP_CONDITION:	int	3Fh	;@0DEBA
	dw	760h	;@0DEBC
	db	0
RESOLVE_JUMP_TARGETS_STUB:	int	3Fh	;@0DEBF
	dw	0	;@0DEC1
	db	0
OPTIMIZE_JUMPS:	int	3Fh	;@0DEC4
	dw	123h	;@0DEC6
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 80h, 0DAh, 5, 0, 0, 8, 4	;@0DEC9
	db	0, 1, 0, 0, 0
Y0DEB0	ends

Y0DEE0	segment byte public 'CODE'
	assume	cs:C0DEE0
	db	10h dup (0)	;@0DEE0
CROSS_JUMP_PASS_STUB:	int	3Fh	;@0DEF0
	dw	612h	;@0DEF2
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 90h, 0E2h, 5	;@0DEF5
	db	0, 6Bh, 6, 2, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0
ELIMINATE_REDUNDANT_LOADS:	int	3Fh	;@0DF20
	dw	256h	;@0DF22
	db	0
	db	0Bh dup (0)	;@0DF25
Y0DEE0	ends

Y0DF30	segment byte public 'CODE'
	assume	cs:C0DF30
	db	0CDh, 3Fh, 0, 0, 10h, 0E9h, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@0DF30
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 20h
	db	0E9h, 5, 0, 6Fh, 2, 14h, 0, 1, 0, 0, 0
Y0DF30	ends

Y0DF60	segment byte public 'CODE'
	assume	cs:C0DF60
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0	;@0DF60
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0B0h, 0EBh
	db	5, 0, 3, 1, 0, 0, 2, 0, 0, 0
Y0DF60	ends

Y0DF90	segment byte public 'CODE'
	assume	cs:C0DF90
	db	10h dup (0)	;@0DF90
REFINE_KIND_10_OPERAND_STUB:	int	3Fh	;@0DFA0
	dw	43h	;@0DFA2
	db	0
CODE_OP_FOR_NODE:	int	3Fh	;@0DFA5
	dw	0	;@0DFA7
	db	0
	db	0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0C0h, 0ECh, 5, 0, 0F5h, 5, 4Ch	;@0DFAA
	db	0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0DF90	ends

Y0DFD0	segment byte public 'CODE'
	assume	cs:C0DFD0
GENERATE_BITFIELD_INC_DEC:	int	3Fh	;@0DFD0
	dw	370h	;@0DFD2
	db	0
GENERATE_BITFIELD_STORE:	int	3Fh	;@0DFD5
	dw	111h	;@0DFD7
	db	0
NEW_SHIFT_NODE:	int	3Fh	;@0DFDA
	dw	5C1h	;@0DFDC
	db	0
GENERATE_BITFIELD_OP_ASSIGN:	int	3Fh	;@0DFDF
	dw	359h	;@0DFE1
	db	0
	int	3Fh	;@0DFE4
	dw	0	;@0DFE6
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 10h, 0F3h, 5, 0, 9Dh, 6	;@0DFE9
	db	54h, 0, 1, 0, 0, 0
Y0DFD0	ends

Y0E000	segment byte public 'CODE'
	assume	cs:C0E000
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0	;@0E000
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 10h, 0FAh
	db	5, 0, 57h, 10h, 4Ah, 1, 14h, 0, 0, 0
Y0E000	ends

Y0E030	segment byte public 'CODE'
	assume	cs:C0E030
	db	10h dup (0)	;@0E030
EMIT_CS_JMP_BX_DISP_ASM:	int	3Fh	;@0E040
	dw	5CDh	;@0E042
	db	0
EMIT_LOAD_DATA_SEGMENT_ASM:	int	3Fh	;@0E045
	dw	52Ch	;@0E047
	db	0
EMIT_ASM_INSTRUCTION:	int	3Fh	;@0E04A
	dw	838h	;@0E04C
	db	0
EMIT_DB_LINE:	int	3Fh	;@0E04F
Y0E030	ends

Y0E050	segment byte public 'CODE'
	assume	cs:C0E050
	db	22h, 0Fh, 0	;@0E051
CREATE_ASM_OUTPUT_FAR:	int	3Fh	;@0E054
	dw	103h	;@0E056
	db	0
EMIT_HEX_BYTE:	int	3Fh	;@0E059
	dw	0	;@0E05B
	db	0
EMIT_COMM_DECLARATION:	int	3Fh	;@0E05E
	dw	0F48h	;@0E060
	db	0
EMIT_GROUP_PREFIX:	int	3Fh	;@0E063
	dw	0EDAh	;@0E065
	db	0
EMIT_ASM_TRAILER:	int	3Fh	;@0E068
	dw	35Dh	;@0E06A
	db	0
	int	3Fh	;@0E06D
	dw	6E6h	;@0E06F
	db	0
EMIT_DEBUG_E_DIRECTIVE:	int	3Fh	;@0E072
	dw	59h	;@0E074
	db	0
EMIT_DEBUG_B_DIRECTIVE:	int	3Fh	;@0E077
	dw	4Ah	;@0E079
	db	0
EMIT_SWITCH_JUMP_ASM:	int	3Fh	;@0E07C
	db	0A5h, 4	;@0E07E
Y0E050	ends
	end
