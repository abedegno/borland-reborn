	.286p
	locals
C0DF90	group	Y0DF90
C0DFD0	group	Y0DFD0
C0E000	group	Y0E000
C0E030	group	Y0E030
C0E050	group	Y0E050
C0E080	group	Y0E080
C0E0B0	group	Y0E0B0
C0E0F0	group	Y0E0F0
C0E120	group	Y0E120
C0E1B0	group	Y0E1B0
C0E220	group	Y0E220
C0E250	group	Y0E250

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

Y0E080	segment byte public 'CODE'
	assume	cs:C0E080
	db	0	;@0E080
ADD_JUMP_ASM:	int	3Fh	;@0E081
	dw	81h	;@0E083
	db	0
DEFINE_LABEL_ASM:	int	3Fh	;@0E086
	dw	72h	;@0E088
	db	0
EMIT_SWITCH_TABLE_LOAD_ASM:	int	3Fh	;@0E08B
	dw	4EDh	;@0E08D
	db	0
EMIT_ASM_HEADER_FAR:	int	3Fh	;@0E090
	dw	270h	;@0E092
	db	0
EMIT_PUSH_RETURN_ADDRESS_ASM:	int	3Fh	;@0E095
	dw	602h	;@0E097
	db	0
EMIT_THIS_ADJUST_THUNK_ASM:	int	3Fh	;@0E09A
	dw	96h	;@0E09C
	db	0
	int	3Fh	;@0E09F
	dw	61Eh	;@0E0A1
	db	0
	db	0Ch dup (0)	;@0E0A4
Y0E080	ends

Y0E0B0	segment byte public 'CODE'
	assume	cs:C0E0B0
	db	0CDh, 3Fh, 0, 0, 0C0h, 0Bh, 6, 0, 3Eh, 6, 7Ch, 0, 0Dh, 0, 0, 0	;@0E0B0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
EMIT_PROC_ENDP:	int	3Fh	;@0E0D0
	dw	341h	;@0E0D2
	db	0
EMIT_SIGNED_DECIMAL:	int	3Fh	;@0E0D5
	dw	5E3h	;@0E0D7
	db	0
ALIGN_ASM_DATA_EVEN:	int	3Fh	;@0E0DA
	dw	1B9h	;@0E0DC
	db	0
EMIT_DB_DATA:	int	3Fh	;@0E0DF
	dw	1E2h	;@0E0E1
	db	0
EMIT_DECIMAL:	int	3Fh	;@0E0E4
	dw	608h	;@0E0E6
	db	0
EMIT_PROC_OR_LABEL:	int	3Fh	;@0E0E9
	dw	24Ah	;@0E0EB
	db	0
EMIT_PROC_BEGIN:	int	3Fh	;@0E0EE
Y0E0B0	ends

Y0E0F0	segment byte public 'CODE'
	assume	cs:C0E0F0
	db	0, 0, 0	;@0E0F0
EMIT_LOCAL_LABEL:	int	3Fh	;@0E0F3
	dw	46Eh	;@0E0F5
	db	0
ADD_JUMP_18_NEXT_FRAGMENT:	int	3Fh	;@0E0F8
	dw	4A3h	;@0E0FA
	db	0
	int	3Fh	;@0E0FD
	dw	358h	;@0E0FF
	db	0
	int	3Fh	;@0E102
	dw	12Dh	;@0E104
	db	0
	int	3Fh	;@0E107
	dw	3E3h	;@0E109
	db	0
EMIT_ASM_LINE_MARK:	int	3Fh	;@0E10C
	dw	4CAh	;@0E10E
	db	0
	db	0Fh dup (0)	;@0E111
Y0E0F0	ends

Y0E120	segment byte public 'CODE'
	assume	cs:C0E120
	db	0CDh, 3Fh, 0, 0, 90h, 12h, 6, 0, 0C7h, 7, 62h, 0, 2, 0, 0, 0, 0	;@0E120
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
CHECK_EMIT_ARGUMENTS:	int	3Fh	;@0E140
	dw	73Dh	;@0E142
	db	0
GENERATE_INTRINSIC_CALL_STUB:	int	3Fh	;@0E145
	dw	0F2h	;@0E147
	db	0
	db	0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0C0h, 1Ah, 6, 0, 0C0h, 2, 28h	;@0E14A
	db	0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
EMIT_SEGMENT_PREFIX:	int	3Fh	;@0E170
	dw	1F0h	;@0E172
	db	0
ASM_COLON_LABEL_STUB:	int	3Fh	;@0E175
	dw	15Eh	;@0E177
	db	0
ASM_FLUSH_KIND2_STUB:	int	3Fh	;@0E17A
	dw	1E7h	;@0E17C
	db	0
EMIT_ASM_BYTE:	int	3Fh	;@0E17F
	dw	167h	;@0E181
	db	0
EMIT_ASM_FIXUP_OPERAND:	int	3Fh	;@0E184
	dw	192h	;@0E186
	db	0
	int	3Fh	;@0E189
	dw	0	;@0E18B
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@0E18E
	db	0, 0, 0, 0, 0, 6Ah, 8Eh, 0, 0, 0, 0, 0, 0
Y0E120	ends

Y0E1B0	segment byte public 'CODE'
	assume	cs:C0E1B0
	db	'Borland C++  Version 2.0 Copyright (c) 1991 Borlan', 'd International'	;@0E1B0
	db	0Dh, 0Ah, 0, 0Dh, 0Ah, 9, 'Available memory %ld', 0Dh, 0Ah, 0
	db	'Syntax is: BCC [ o'
Y0E1B0	ends

Y0E220	segment byte public 'CODE'
	assume	cs:C0E220
	db	'ptions ] file[s]     * = default; -x- = turn swi'	;@0E220
Y0E220	ends

Y0E250	segment byte public 'CODE'
	assume	cs:C0E250
	db	'tch x off', 0Dh, 0Ah, '  -1      80186/286 Instructions    -2      80286 '	;@0E250
	db	'Pro'
Y0E250	ends
	end
