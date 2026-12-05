	.286p
	locals
C0DC80	group	Y0DC80
C0DCC0	group	Y0DCC0
C0DD00	group	Y0DD00
C0DD70	group	Y0DD70
C0DDA0	group	Y0DDA0
C0DDD0	group	Y0DDD0
C0DE00	group	Y0DE00
C0DE50	group	Y0DE50
C0DEB0	group	Y0DEB0
C0DEE0	group	Y0DEE0
C0DF30	group	Y0DF30
C0DF60	group	Y0DF60

Y0DC80	segment byte public 'CODE'
	assume	cs:C0DC80
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0	;@0DC80
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0A0h, 88h
	db	5, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0
Y0DC80	ends

Y0DCC0	segment byte public 'CODE'
	assume	cs:C0DCC0
	db	0CDh, 3Fh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh	;@0DCC0
	db	0, 0, 0B0h, 88h, 5, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0
Y0DCC0	ends

Y0DD00	segment byte public 'CODE'
	assume	cs:C0DD00
	db	0CDh, 3Fh, 0, 0, 0C0h, 88h, 5, 0, 6Dh, 1Eh, 58h, 1, 7, 0, 0, 0	;@0DD00
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
TRY_PCH_LOAD:	int	3Fh	;@0DD20
	dw	1DBAh	;@0DD22
	db	0
SAVE_WARNING_SWITCH:	int	3Fh	;@0DD25
	dw	18EDh	;@0DD27
	db	0
ADD_PCH_DEPENDENCY:	int	3Fh	;@0DD2A
	dw	0	;@0DD2C
	db	0
CONTEXT_DIAGNOSTIC:	int	3Fh	;@0DD2F
	dw	192Bh	;@0DD31
	db	0
SAVE_OPTION_STRING:	int	3Fh	;@0DD34
	dw	1935h	;@0DD36
	db	0
REPLAY_PREAMBLE:	int	3Fh	;@0DD39
	dw	1A23h	;@0DD3B
	db	0
INIT_PCH_STATE:	int	3Fh	;@0DD3E
	dw	1CFAh	;@0DD40
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 90h, 0A8h	;@0DD43
	db	5, 0, 0BEh, 0Bh, 0BCh, 0, 0Ah, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0
Y0DD00	ends

Y0DD70	segment byte public 'CODE'
	assume	cs:C0DD70
REWRITE_FOR_REFERENCE_BIND:	int	3Fh	;@0DD70
	dw	0A90h	;@0DD72
	db	0
CONVERT_DERIVED_TO_BASE:	int	3Fh	;@0DD75
	dw	35Dh	;@0DD77
	db	0
GET_BASE_OFFSET:	int	3Fh	;@0DD7A
	dw	81Eh	;@0DD7C
	db	0
CONVERT_BASE_TO_DERIVED:	int	3Fh	;@0DD7F
	dw	4A1h	;@0DD81
	db	0
CONSTRUCT_TEMP_OBJECT:	int	3Fh	;@0DD84
	dw	8C0h	;@0DD86
	db	0
MAKE_REFERENCE:	int	3Fh	;@0DD89
	dw	68h	;@0DD8B
	db	0
ADJUST_MEMBER_FUNC_PTR_BASE:	int	3Fh	;@0DD8E
	dw	59Bh	;@0DD90
	db	0
ADJUST_NODE_BASE_OFFSET:	int	3Fh	;@0DD93
	dw	730h	;@0DD95
	db	0
DEREF_REFERENCE_EXPR:	int	3Fh	;@0DD98
	dw	0F4h	;@0DD9A
	db	0
IS_OBJECT_RVALUE:	int	3Fh	;@0DD9D
	db	8Fh	;@0DD9F
Y0DD70	ends

Y0DDA0	segment byte public 'CODE'
	assume	cs:C0DDA0
	db	9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0	;@0DDA0
	db	10h, 0B5h, 5, 0, 50h, 0Ch, 0E0h, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0DDA0	ends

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
	end
