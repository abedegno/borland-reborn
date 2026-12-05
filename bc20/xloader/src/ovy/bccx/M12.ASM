	.286p
	locals
C0E080	group	Y0E080
C0E0B0	group	Y0E0B0
C0E0F0	group	Y0E0F0
C0E120	group	Y0E120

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
	db	0, 0	;@0E18E
Y0E120	ends

; BCCX.OVY's data segment (DGROUP, at 0E190h) follows: ../../../../bcc/src/data/DGROUP.ASM,
; assembled with /dBCCX by tools/bccx_link.py
	end
