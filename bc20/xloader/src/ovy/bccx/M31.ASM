	.286p
	locals
S0000	segment at 0
	org	38Bh
PM_0038B	label	far
S0000	ends
S0008	segment at 8
	org	0BFh
PM_000BF	label	far
S0008	ends
S0020	segment at 20h
	org	0C6h
PM_005D6	label	far
	org	10Dh
PM_0061D	label	far
S0020	ends
S0058	segment at 58h
	org	62h
PM_05DF2	label	far
	org	12Dh
PM_05EBD	label	far
S0058	ends
S0168	segment at 168h
	org	3
PM_0AAA3	label	far
S0168	ends
S0490	segment at 490h
	org	61h
PM_0C321	label	far
S0490	ends
S0498	segment at 498h
	org	20h
PM_0C2E0_498	label	far
	org	2Ah
PM_0C2EA_498	label	far
	org	34h
PM_0C2F4_498	label	far
S0498	ends
S04A0	segment at 4A0h
	org	34h
PM_0C344	label	far
	org	3Eh
PM_0C34E	label	far
	org	4Dh
PM_0C35D	label	far
S04A0	ends
S04E8	segment at 4E8h
	org	25h
PM_0C445_4E8	label	far
S04E8	ends
S04F0	segment at 4F0h
	org	4Dh
PM_0C4BD	label	far
S04F0	ends
S05A8	segment at 5A8h
	org	25h
PM_0C755_5A8	label	far
S05A8	ends

O172	segment para public 'CODE'
	assume	cs:O172
OPERAND_TREES_EQUAL:	push	bp	;@75C30
	mov	bp, sp	;@75C31
	sub	sp, 6	;@75C33
	push	si	;@75C36
	push	di	;@75C37
	cmp	word ptr [bp+8], 0	;@75C38
	jne	@@2	;@75C3C
	cmp	word ptr [bp+6], 0	;@75C3E
	jne	@@1	;@75C42
	mov	ax, 1	;@75C44
	jmp	@@17	;@75C47
@@1:	jmp	@@16	;@75C4A
	db	0E9h, 6Dh, 1	;@75C4D
@@2:	cmp	word ptr [bp+6], 0	;@75C50
	jne	@@3	;@75C54
	xor	ax, ax	;@75C56
	jmp	@@17	;@75C58
@@3:	mov	ax, word ptr [bp+8]	;@75C5B
	shl	ax, 1	;@75C5E
	shl	ax, 1	;@75C60
	mov	si, ax	;@75C62
	mov	ax, word ptr [bp+6]	;@75C64
	shl	ax, 1	;@75C67
	shl	ax, 1	;@75C69
	mov	di, ax	;@75C6B
	mov	es, word ptr ds:[889Ch]	;@75C6D
	test	byte ptr es:[si+1], 1	;@75C71
	jne	@@5	;@75C76
	test	byte ptr es:[di+1], 1	;@75C78
	jne	@@5	;@75C7D
	mov	al, byte ptr es:[si+2]	;@75C7F
	cmp	al, byte ptr es:[di+2]	;@75C83
	jne	@@4	;@75C87
	mov	ax, 1	;@75C89
	jmp	@@17	;@75C8C
@@4:	jmp	@@16	;@75C8F
	db	0E9h, 28h, 1	;@75C92
@@5:	mov	es, word ptr ds:[889Ch]	;@75C95
	mov	al, byte ptr es:[si]	;@75C99
	cmp	al, byte ptr es:[di]	;@75C9C
	jne	@@6	;@75C9F
	mov	al, byte ptr es:[si+1]	;@75CA1
	cmp	al, byte ptr es:[di+1]	;@75CA5
	jne	@@6	;@75CA9
	mov	al, byte ptr es:[si+2]	;@75CAB
	cmp	al, byte ptr es:[di+2]	;@75CAF
	je	@@7	;@75CB3
@@6:	xor	ax, ax	;@75CB5
	jmp	@@17	;@75CB7
@@7:	mov	es, word ptr ds:[889Ch]	;@75CBA
	mov	al, byte ptr es:[si]	;@75CBE
	mov	ah, 0	;@75CC1
	mov	dx, 13h	;@75CC3
	imul	dx	;@75CC6
	add	ax, 3FB8h	;@75CC8
	mov	word ptr [bp-6], ax	;@75CCB
	mov	bx, word ptr [bp-6]	;@75CCE
	mov	ax, word ptr [bx+3]	;@75CD1
	and	ax, 1	;@75CD4
	or	ax, 0	;@75CD7
	je	@@11	;@75CDA
	mov	es, word ptr ds:[88B4h]	;@75CDC
	mov	ax, word ptr es:[si]	;@75CE0
	mov	word ptr [bp-2], ax	;@75CE3
	mov	ax, word ptr es:[di]	;@75CE6
	mov	word ptr [bp-4], ax	;@75CE9
	mov	bx, word ptr [bp-2]	;@75CEC
	mov	es, word ptr ds:[888Ah]	;@75CEF
	test	byte ptr es:[bx+0Eh], 2	;@75CF3
	je	@@9	;@75CF8
	mov	bx, word ptr [bp-4]	;@75CFA
	test	byte ptr es:[bx+0Eh], 2	;@75CFD
	je	@@9	;@75D02
	mov	bx, word ptr [bp-2]	;@75D04
	mov	al, byte ptr es:[bx+7]	;@75D07
	mov	bx, word ptr [bp-4]	;@75D0B
	cmp	al, byte ptr es:[bx+7]	;@75D0E
	jne	@@8	;@75D12
	mov	ax, 1	;@75D14
	jmp	@@17	;@75D17
@@8:	jmp	@@16	;@75D1A
	db	0E9h, 9Dh, 0	;@75D1D
@@9:	mov	ax, word ptr [bp-2]	;@75D20
	cmp	ax, word ptr [bp-4]	;@75D23
	jne	@@10	;@75D26
	mov	es, word ptr ds:[88B4h]	;@75D28
	mov	ax, word ptr es:[si+2]	;@75D2C
	cmp	ax, word ptr es:[di+2]	;@75D30
	jne	@@10	;@75D34
	mov	ax, 1	;@75D36
	jmp	@@17	;@75D39
@@10:	jmp	short @@16	;@75D3C
	db	0EBh, 7Dh	;@75D3E
@@11:	mov	bx, word ptr [bp-6]	;@75D40
	mov	ax, word ptr [bx+3]	;@75D43
	and	ax, 8	;@75D46
	or	ax, 0	;@75D49
	je	@@13	;@75D4C
	mov	es, word ptr ds:[88B4h]	;@75D4E
	mov	ax, word ptr es:[si+2]	;@75D52
	mov	dx, word ptr es:[si]	;@75D56
	cmp	ax, word ptr es:[di+2]	;@75D59
	jne	@@12	;@75D5D
	cmp	dx, word ptr es:[di]	;@75D5F
	jne	@@12	;@75D62
	mov	ax, 1	;@75D64
	jmp	short @@17	;@75D67
@@12:	jmp	short @@16	;@75D69
	db	0EBh, 50h	;@75D6B
@@13:	mov	bx, word ptr [bp-6]	;@75D6D
	mov	ax, word ptr [bx+3]	;@75D70
	and	ax, 20h	;@75D73
	or	ax, 0	;@75D76
	je	@@15	;@75D79
	mov	es, word ptr ds:[88B4h]	;@75D7B
	mov	ax, word ptr es:[si]	;@75D7F
	cmp	ax, word ptr es:[di]	;@75D82
	jne	@@14	;@75D85
	mov	ax, 1	;@75D87
	jmp	short @@17	;@75D8A
@@14:	jmp	short @@16	;@75D8C
	db	0EBh, 2Dh	;@75D8E
@@15:	mov	es, word ptr ds:[88B4h]	;@75D90
	push	word ptr es:[si]	;@75D94
	push	word ptr es:[di]	;@75D97
	push	cs	;@75D9A
	call	OPERAND_TREES_EQUAL	;@75D9B
	or	ax, ax	;@75D9E
	je	@@16	;@75DA0
	mov	es, word ptr ds:[88B4h]	;@75DA2
	push	word ptr es:[si+2]	;@75DA6
	push	word ptr es:[di+2]	;@75DAA
	push	cs	;@75DAE
	call	OPERAND_TREES_EQUAL	;@75DAF
	or	ax, ax	;@75DB2
	je	@@16	;@75DB4
	mov	ax, 1	;@75DB6
	jmp	short @@17	;@75DB9
@@16:	xor	ax, ax	;@75DBB
@@17:	pop	di	;@75DBD
	pop	si	;@75DBE
	mov	sp, bp	;@75DBF
	pop	bp	;@75DC1
	retf	4	;@75DC2
COUNT_BLOCK_HISTORY_ENTRIES:	push	bp	;@75DC5
	mov	bp, sp	;@75DC6
	dec	sp	;@75DC8
	dec	sp	;@75DC9
	push	si	;@75DCA
	push	di	;@75DCB
	mov	dx, word ptr [bp+6]	;@75DCC
	mov	bx, dx	;@75DCF
	mov	es, word ptr ds:[8870h]	;@75DD1
	mov	ax, word ptr es:[bx+4]	;@75DD5
	mov	cx, ax	;@75DD9
	add	ax, word ptr es:[bx+6]	;@75DDB
	dec	ax	;@75DDF
	mov	word ptr [bp-2], ax	;@75DE0
	mov	si, word ptr es:[bx+0Ah]	;@75DE3
	xor	di, di	;@75DE7
	jmp	short @@2	;@75DE9
@@1:	add	si, 9	;@75DEB
	inc	di	;@75DEE
@@2:	cmp	si, word ptr ds:[8886h]	;@75DEF
	jae	@@3	;@75DF3
	mov	es, word ptr ds:[8882h]	;@75DF5
	mov	ax, word ptr es:[si+3]	;@75DF9
	cmp	ax, cx	;@75DFD
	jb	@@3	;@75DFF
	mov	ax, word ptr es:[si+3]	;@75E01
	cmp	ax, word ptr [bp-2]	;@75E05
	jbe	@@1	;@75E08
@@3:	mov	ax, di	;@75E0A
	pop	di	;@75E0C
	pop	si	;@75E0D
	mov	sp, bp	;@75E0E
	pop	bp	;@75E10
	retf	2	;@75E11
SPLIT_COMMON_TAIL:	push	bp	;@75E14
	mov	bp, sp	;@75E15
	sub	sp, 18h	;@75E17
	push	si	;@75E1A
	push	di	;@75E1B
	mov	bx, word ptr [bp+8]	;@75E1C
	mov	es, word ptr ds:[8870h]	;@75E1F
	mov	ax, word ptr es:[bx+6]	;@75E23
	mov	word ptr [bp-0Ah], ax	;@75E27
	mov	bx, word ptr [bp+6]	;@75E2A
	mov	ax, word ptr es:[bx+6]	;@75E2D
	mov	word ptr [bp-0Ch], ax	;@75E31
	mov	bx, word ptr [bp+8]	;@75E34
	mov	ax, word ptr es:[bx+4]	;@75E37
	add	ax, word ptr [bp-0Ah]	;@75E3B
	dec	ax	;@75E3E
	shl	ax, 1	;@75E3F
	shl	ax, 1	;@75E41
	mov	word ptr [bp-2], ax	;@75E43
	mov	bx, word ptr [bp+6]	;@75E46
	mov	ax, word ptr es:[bx+4]	;@75E49
	add	ax, word ptr [bp-0Ch]	;@75E4D
	dec	ax	;@75E50
	shl	ax, 1	;@75E51
	shl	ax, 1	;@75E53
	mov	word ptr [bp-4], ax	;@75E55
	push	word ptr [bp+8]	;@75E58
	push	cs	;@75E5B
	call	COUNT_BLOCK_HISTORY_ENTRIES	;@75E5C
	mov	word ptr [bp-0Eh], ax	;@75E5F
	push	word ptr [bp+6]	;@75E62
	push	cs	;@75E65
	call	COUNT_BLOCK_HISTORY_ENTRIES	;@75E66
	mov	word ptr [bp-10h], ax	;@75E69
	mov	bx, word ptr [bp+8]	;@75E6C
	mov	es, word ptr ds:[8870h]	;@75E6F
	mov	ax, word ptr es:[bx+0Ah]	;@75E73
	push	ax	;@75E77
	mov	ax, word ptr [bp-0Eh]	;@75E78
	mov	dx, 9	;@75E7B
	imul	dx	;@75E7E
	pop	dx	;@75E80
	add	dx, ax	;@75E81
	add	dx, -9	;@75E83
	mov	di, dx	;@75E86
	mov	bx, word ptr [bp+6]	;@75E88
	mov	ax, word ptr es:[bx+0Ah]	;@75E8B
	push	ax	;@75E8F
	mov	ax, word ptr [bp-10h]	;@75E90
	mov	dx, 9	;@75E93
	imul	dx	;@75E96
	pop	dx	;@75E98
	add	dx, ax	;@75E99
	add	dx, -9	;@75E9B
	mov	si, dx	;@75E9E
	mov	word ptr [bp-6], 0	;@75EA0
	jmp	@@28	;@75EA5
@@1:	mov	bx, word ptr [bp-2]	;@75EA8
	mov	es, word ptr ds:[889Ch]	;@75EAB
	test	byte ptr es:[bx+1], 40h	;@75EAF
	je	@@2	;@75EB4
	sub	word ptr [bp-2], 4	;@75EB6
	dec	word ptr [bp-0Ah]	;@75EBA
	jmp	@@28	;@75EBD
@@2:	mov	bx, word ptr [bp-4]	;@75EC0
	mov	es, word ptr ds:[889Ch]	;@75EC3
	test	byte ptr es:[bx+1], 40h	;@75EC7
	je	@@3	;@75ECC
	sub	word ptr [bp-4], 4	;@75ECE
	dec	word ptr [bp-0Ch]	;@75ED2
	jmp	@@28	;@75ED5
@@3:	mov	es, word ptr ds:[889Ch]	;@75ED8
	mov	bx, word ptr [bp-2]	;@75EDC
	mov	al, byte ptr es:[bx]	;@75EDF
	mov	bx, word ptr [bp-4]	;@75EE2
	cmp	al, byte ptr es:[bx]	;@75EE5
	je	@@4	;@75EE8
	jmp	@@29	;@75EEA
@@4:	mov	bx, word ptr [bp-2]	;@75EED
	mov	al, byte ptr es:[bx+1]	;@75EF0
	mov	bx, word ptr [bp-4]	;@75EF4
	cmp	al, byte ptr es:[bx+1]	;@75EF7
	je	@@5	;@75EFB
	jmp	@@29	;@75EFD
@@5:	mov	bx, word ptr [bp-2]	;@75F00
	mov	al, byte ptr es:[bx+2]	;@75F03
	mov	bx, word ptr [bp-4]	;@75F07
	cmp	al, byte ptr es:[bx+2]	;@75F0A
	je	@@6	;@75F0E
	jmp	@@29	;@75F10
@@6:	mov	es, word ptr ds:[889Ch]	;@75F13
	mov	bx, word ptr [bp-2]	;@75F17
	mov	al, byte ptr es:[bx]	;@75F1A
	mov	ah, 0	;@75F1D
	mov	dx, 13h	;@75F1F
	imul	dx	;@75F22
	add	ax, 3FB8h	;@75F24
	mov	word ptr [bp-14h], ax	;@75F27
	mov	bx, word ptr [bp-14h]	;@75F2A
	mov	ax, word ptr [bx+3]	;@75F2D
	and	ax, 1	;@75F30
	or	ax, 0	;@75F33
	je	@@11	;@75F36
	mov	es, word ptr ds:[88B4h]	;@75F38
	mov	bx, word ptr [bp-2]	;@75F3C
	mov	ax, word ptr es:[bx]	;@75F3F
	mov	word ptr [bp-16h], ax	;@75F42
	mov	bx, word ptr [bp-4]	;@75F45
	mov	ax, word ptr es:[bx]	;@75F48
	mov	word ptr [bp-18h], ax	;@75F4B
	mov	bx, word ptr [bp-16h]	;@75F4E
	mov	es, word ptr ds:[888Ah]	;@75F51
	test	byte ptr es:[bx+0Eh], 2	;@75F55
	je	@@8	;@75F5A
	mov	bx, word ptr [bp-18h]	;@75F5C
	test	byte ptr es:[bx+0Eh], 2	;@75F5F
	je	@@8	;@75F64
	mov	bx, word ptr [bp-16h]	;@75F66
	mov	al, byte ptr es:[bx+7]	;@75F69
	mov	bx, word ptr [bp-18h]	;@75F6D
	cmp	al, byte ptr es:[bx+7]	;@75F70
	jne	@@7	;@75F74
	jmp	@@16	;@75F76
@@7:	jmp	@@29	;@75F79
@@8:	mov	ax, word ptr [bp-16h]	;@75F7C
	cmp	ax, word ptr [bp-18h]	;@75F7F
	je	@@9	;@75F82
	jmp	@@29	;@75F84
@@9:	mov	es, word ptr ds:[88B4h]	;@75F87
	mov	bx, word ptr [bp-2]	;@75F8B
	mov	ax, word ptr es:[bx+2]	;@75F8E
	mov	bx, word ptr [bp-4]	;@75F92
	cmp	ax, word ptr es:[bx+2]	;@75F95
	jne	@@10	;@75F99
	jmp	@@16	;@75F9B
@@10:	jmp	@@29	;@75F9E
@@11:	mov	bx, word ptr [bp-14h]	;@75FA1
	mov	ax, word ptr [bx+3]	;@75FA4
	and	ax, 8	;@75FA7
	or	ax, 0	;@75FAA
	je	@@13	;@75FAD
	mov	es, word ptr ds:[88B4h]	;@75FAF
	mov	bx, word ptr [bp-2]	;@75FB3
	mov	ax, word ptr es:[bx+2]	;@75FB6
	mov	dx, word ptr es:[bx]	;@75FBA
	mov	bx, word ptr [bp-4]	;@75FBD
	cmp	ax, word ptr es:[bx+2]	;@75FC0
	je	@@12	;@75FC4
	jmp	@@29	;@75FC6
@@12:	cmp	dx, word ptr es:[bx]	;@75FC9
	je	@@16	;@75FCC
	jmp	@@29	;@75FCE
@@13:	mov	bx, word ptr [bp-14h]	;@75FD1
	mov	ax, word ptr [bx+3]	;@75FD4
	and	ax, 20h	;@75FD7
	or	ax, 0	;@75FDA
	je	@@14	;@75FDD
	mov	es, word ptr ds:[88B4h]	;@75FDF
	mov	bx, word ptr [bp-2]	;@75FE3
	mov	ax, word ptr es:[bx]	;@75FE6
	mov	bx, word ptr [bp-4]	;@75FE9
	cmp	ax, word ptr es:[bx]	;@75FEC
	je	@@16	;@75FEF
	jmp	@@29	;@75FF1
@@14:	mov	es, word ptr ds:[88B4h]	;@75FF4
	mov	bx, word ptr [bp-2]	;@75FF8
	push	word ptr es:[bx]	;@75FFB
	mov	bx, word ptr [bp-4]	;@75FFE
	push	word ptr es:[bx]	;@76001
	push	cs	;@76004
	call	OPERAND_TREES_EQUAL	;@76005
	or	ax, ax	;@76008
	jne	@@15	;@7600A
	jmp	@@29	;@7600C
@@15:	mov	es, word ptr ds:[88B4h]	;@7600F
	mov	bx, word ptr [bp-2]	;@76013
	push	word ptr es:[bx+2]	;@76016
	mov	bx, word ptr [bp-4]	;@7601A
	push	word ptr es:[bx+2]	;@7601D
	push	cs	;@76021
	call	OPERAND_TREES_EQUAL	;@76022
	or	ax, ax	;@76025
	jne	@@16	;@76027
	jmp	@@29	;@76029
@@16:	mov	word ptr [bp-8], 1	;@7602C
@@17:	cmp	word ptr [bp-0Eh], 0	;@76031
	je	@@18	;@76035
	mov	es, word ptr ds:[8882h]	;@76037
	mov	bx, word ptr [bp+8]	;@7603B
	push	es	;@7603E
	mov	es, word ptr ds:[8870h]	;@7603F
	mov	ax, word ptr es:[bx+4]	;@76043
	add	ax, word ptr [bp-0Ah]	;@76047
	dec	ax	;@7604A
	pop	es	;@7604B
	cmp	word ptr es:[di+3], ax	;@7604C
	je	@@22	;@76050
@@18:	cmp	word ptr [bp-10h], 0	;@76052
	je	@@19	;@76056
	mov	es, word ptr ds:[8882h]	;@76058
	mov	bx, word ptr [bp+6]	;@7605C
	push	es	;@7605F
	mov	es, word ptr ds:[8870h]	;@76060
	mov	ax, word ptr es:[bx+4]	;@76064
	add	ax, word ptr [bp-0Ch]	;@76068
	dec	ax	;@7606B
	pop	es	;@7606C
	cmp	word ptr es:[si+3], ax	;@7606D
	je	@@20	;@76071
@@19:	mov	ax, 1	;@76073
	jmp	short @@21	;@76076
@@20:	xor	ax, ax	;@76078
@@21:	mov	word ptr [bp-8], ax	;@7607A
	jmp	@@27	;@7607D
@@22:	cmp	word ptr [bp-10h], 0	;@76080
	je	@@23	;@76084
	mov	es, word ptr ds:[8882h]	;@76086
	mov	bx, word ptr [bp+6]	;@7608A
	push	es	;@7608D
	mov	es, word ptr ds:[8870h]	;@7608E
	mov	ax, word ptr es:[bx+4]	;@76092
	add	ax, word ptr [bp-0Ch]	;@76096
	dec	ax	;@76099
	pop	es	;@7609A
	cmp	word ptr es:[si+3], ax	;@7609B
	je	@@24	;@7609F
@@23:	mov	word ptr [bp-8], 0	;@760A1
	jmp	short @@27	;@760A6
@@24:	mov	es, word ptr ds:[8882h]	;@760A8
	mov	al, byte ptr es:[di]	;@760AC
	cmp	al, byte ptr es:[si]	;@760AF
	jne	@@25	;@760B2
	mov	al, byte ptr es:[di+1]	;@760B4
	cmp	al, byte ptr es:[si+1]	;@760B8
	jne	@@25	;@760BC
	mov	al, byte ptr es:[di+2]	;@760BE
	cmp	al, byte ptr es:[si+2]	;@760C2
	jne	@@25	;@760C6
	mov	bx, word ptr es:[di+5]	;@760C8
	shl	bx, 1	;@760CC
	shl	bx, 1	;@760CE
	mov	es, word ptr ds:[889Ch]	;@760D0
	mov	al, byte ptr es:[bx+2]	;@760D4
	mov	es, word ptr ds:[8882h]	;@760D8
	mov	bx, word ptr es:[si+5]	;@760DC
	shl	bx, 1	;@760E0
	shl	bx, 1	;@760E2
	mov	es, word ptr ds:[889Ch]	;@760E4
	cmp	al, byte ptr es:[bx+2]	;@760E8
	je	@@26	;@760EC
@@25:	mov	word ptr [bp-8], 0	;@760EE
	jmp	short @@27	;@760F3
@@26:	sub	di, 9	;@760F5
	sub	si, 9	;@760F8
	dec	word ptr [bp-0Eh]	;@760FB
	dec	word ptr [bp-10h]	;@760FE
	jmp	@@17	;@76101
@@27:	cmp	word ptr [bp-8], 0	;@76104
	je	@@29	;@76108
	dec	word ptr [bp-0Ah]	;@7610A
	sub	word ptr [bp-2], 4	;@7610D
	dec	word ptr [bp-0Ch]	;@76111
	sub	word ptr [bp-4], 4	;@76114
	mov	word ptr [bp-6], 1	;@76118
@@28:	cmp	word ptr [bp-0Ah], 0	;@7611D
	je	@@29	;@76121
	cmp	word ptr [bp-0Ch], 0	;@76123
	je	@@29	;@76127
	jmp	@@1	;@76129
@@29:	cmp	word ptr [bp-6], 0	;@7612C
	jne	@@30	;@76130
	jmp	@@36	;@76132
@@30:	call	far ptr PM_0C321	;@76135
	mov	word ptr [bp-12h], ax	;@7613A
	mov	es, word ptr ds:[8870h]	;@7613D
	mov	bx, word ptr [bp-12h]	;@76141
	mov	word ptr es:[bx], 0	;@76144
	mov	bx, word ptr [bp+6]	;@76149
	mov	ax, word ptr es:[bx+8]	;@7614C
	mov	bx, word ptr [bp-12h]	;@76150
	mov	word ptr es:[bx+8], ax	;@76153
	mov	bx, word ptr [bp+6]	;@76157
	mov	ax, word ptr es:[bx+10h]	;@7615A
	mov	bx, word ptr [bp-12h]	;@7615E
	mov	word ptr es:[bx+10h], ax	;@76161
	mov	bx, word ptr [bp+6]	;@76165
	mov	word ptr es:[bx+8], 0	;@76168
	mov	word ptr es:[bx+10h], 0	;@7616E
	mov	ax, word ptr es:[bx+6]	;@76174
	sub	ax, word ptr [bp-0Ch]	;@76178
	mov	bx, word ptr [bp-12h]	;@7617B
	mov	word ptr es:[bx+6], ax	;@7617E
	mov	bx, word ptr [bp+6]	;@76182
	mov	ax, word ptr es:[bx+4]	;@76185
	add	ax, word ptr [bp-0Ch]	;@76189
	mov	bx, word ptr [bp-12h]	;@7618C
	mov	word ptr es:[bx+4], ax	;@7618F
	mov	bx, word ptr [bp+6]	;@76193
	mov	ax, word ptr [bp-0Ch]	;@76196
	mov	word ptr es:[bx+6], ax	;@76199
	mov	bx, word ptr [bp+8]	;@7619D
	mov	ax, word ptr [bp-0Ah]	;@761A0
	mov	word ptr es:[bx+6], ax	;@761A3
	mov	bx, word ptr [bp+6]	;@761A7
	mov	ax, word ptr es:[bx+0Ch]	;@761AA
	mov	bx, word ptr [bp-12h]	;@761AE
	mov	word ptr es:[bx+0Ch], ax	;@761B1
	mov	bx, word ptr [bp+6]	;@761B5
	mov	si, word ptr es:[bx+0Ah]	;@761B8
	jmp	short @@32	;@761BC
@@31:	add	si, 9	;@761BE
@@32:	cmp	si, word ptr ds:[8886h]	;@761C1
	jae	@@33	;@761C5
	mov	es, word ptr ds:[8882h]	;@761C7
	cmp	word ptr es:[si+3], 0	;@761CB
	je	@@33	;@761D0
	mov	ax, word ptr es:[si+3]	;@761D2
	mov	bx, word ptr [bp-12h]	;@761D6
	mov	es, word ptr ds:[8870h]	;@761D9
	cmp	ax, word ptr es:[bx+4]	;@761DD
	jb	@@31	;@761E1
@@33:	mov	bx, word ptr [bp-12h]	;@761E3
	mov	es, word ptr ds:[8870h]	;@761E6
	mov	word ptr es:[bx+0Ah], si	;@761EA
	mov	bx, word ptr [bp+6]	;@761EE
	mov	ax, word ptr [bp-12h]	;@761F1
	mov	word ptr es:[bx+0Ch], ax	;@761F4
	mov	bx, word ptr [bp-12h]	;@761F8
	mov	bx, word ptr es:[bx+0Ch]	;@761FB
	mov	word ptr es:[bx+0Eh], ax	;@761FF
	mov	bx, word ptr [bp-12h]	;@76203
	mov	ax, word ptr [bp+6]	;@76206
	mov	word ptr es:[bx+0Eh], ax	;@76209
	mov	bx, word ptr [bp+8]	;@7620D
	mov	ax, word ptr [bp-12h]	;@76210
	mov	word ptr es:[bx+10h], ax	;@76213
	mov	bx, word ptr [bp-12h]	;@76217
	mov	word ptr es:[bx+1Ch], 10h	;@7621A
	cmp	word ptr [bp-0Ah], 0	;@76220
	je	@@34	;@76224
	cmp	word ptr [bp-0Ch], 0	;@76226
	jne	@@35	;@7622A
@@34:	mov	word ptr ds:[897Ah], 1	;@7622C
@@35:	mov	ax, word ptr [bp-12h]	;@76232
	jmp	short @@37	;@76235
@@36:	mov	ax, word ptr [bp+6]	;@76237
@@37:	pop	di	;@7623A
	pop	si	;@7623B
	mov	sp, bp	;@7623C
	pop	bp	;@7623E
	retf	4	;@7623F
CROSS_JUMP_PASS:	push	bp	;@76242
	mov	bp, sp	;@76243
	sub	sp, 8	;@76245
	push	si	;@76248
	push	di	;@76249
@@1:	cmp	word ptr ds:[5CC2h], 0	;@7624A
	je	@@2	;@7624F
	call	far ptr PM_000BF	;@76251
@@2:	mov	word ptr ds:[897Ah], 0	;@76256
	mov	ax, word ptr ds:[88FCh]	;@7625C
	jmp	short @@4	;@7625F
@@3:	mov	bx, word ptr [bp-2]	;@76261
	mov	es, word ptr ds:[8870h]	;@76264
	mov	word ptr es:[bx+20h], 0	;@76268
	mov	ax, word ptr es:[bx+0Ch]	;@7626E
@@4:	mov	word ptr [bp-2], ax	;@76272
	cmp	word ptr [bp-2], 0	;@76275
	jne	@@3	;@76279
	mov	ax, word ptr ds:[88FCh]	;@7627B
	jmp	@@20	;@7627E
@@5:	mov	es, word ptr ds:[8870h]	;@76281
	mov	bx, word ptr [bp-2]	;@76285
	cmp	word ptr es:[bx], 0	;@76288
	je	@@6	;@7628C
	jmp	@@19	;@7628E
@@6:	cmp	word ptr es:[bx+6], 0	;@76291
	jne	@@7	;@76296
	jmp	@@19	;@76298
@@7:	cmp	word ptr es:[bx+8], 1	;@7629B
	jne	@@8	;@762A0
	mov	si, word ptr es:[bx+10h]	;@762A2
	mov	word ptr [bp-8], 0	;@762A6
	jmp	short @@14	;@762AB
@@8:	mov	bx, word ptr [bp-2]	;@762AD
	mov	es, word ptr ds:[8870h]	;@762B0
	cmp	word ptr es:[bx+8], 0	;@762B4
	je	@@9	;@762B9
	jmp	@@19	;@762BB
@@9:	mov	si, word ptr es:[bx+0Ch]	;@762BE
	mov	word ptr [bp-8], 1	;@762C2
	or	si, si	;@762C7
	jne	@@14	;@762C9
	jmp	@@19	;@762CB
@@10:	mov	es, word ptr ds:[8870h]	;@762CE
	cmp	word ptr es:[si], 1	;@762D2
	je	@@11	;@762D6
	cmp	word ptr es:[si], 2	;@762D8
	jne	@@12	;@762DC
@@11:	mov	es, word ptr ds:[8870h]	;@762DE
	mov	si, word ptr es:[si+0Ch]	;@762E2
	jmp	short @@14	;@762E6
@@12:	mov	es, word ptr ds:[8870h]	;@762E8
	cmp	word ptr es:[si], 0	;@762EC
	jne	@@15	;@762F0
	cmp	word ptr es:[si+6], 0	;@762F2
	jne	@@15	;@762F7
	cmp	word ptr es:[si+8], 0	;@762F9
	jne	@@13	;@762FE
	mov	si, word ptr es:[si+0Ch]	;@76300
	jmp	short @@14	;@76304
@@13:	mov	es, word ptr ds:[8870h]	;@76306
	cmp	word ptr es:[si+8], 1	;@7630A
	jne	@@15	;@7630F
	mov	si, word ptr es:[si+10h]	;@76311
	mov	word ptr [bp-8], 0	;@76315
	jmp	short @@15	;@7631A
@@14:	mov	es, word ptr ds:[8870h]	;@7631C
	cmp	word ptr es:[si+0Ch], 0	;@76320
	jne	@@10	;@76325
@@15:	cmp	word ptr [bp-8], 0	;@76327
	jne	@@16	;@7632B
	mov	bx, word ptr [bp-2]	;@7632D
	mov	es, word ptr ds:[8870h]	;@76330
	mov	word ptr es:[bx+8], 1	;@76334
	mov	word ptr es:[bx+10h], si	;@7633A
@@16:	cmp	word ptr [bp-8], 0	;@7633E
	jne	@@17	;@76342
	mov	es, word ptr ds:[8870h]	;@76344
	cmp	word ptr es:[si+20h], 0	;@76348
	jne	@@18	;@7634D
@@17:	mov	es, word ptr ds:[8870h]	;@7634F
	mov	ax, word ptr es:[si+20h]	;@76353
	mov	bx, word ptr [bp-2]	;@76357
	mov	word ptr es:[bx+22h], ax	;@7635A
	mov	ax, word ptr [bp-2]	;@7635E
	mov	word ptr es:[si+20h], ax	;@76361
	jmp	short @@19	;@76365
@@18:	mov	es, word ptr ds:[8870h]	;@76367
	mov	bx, word ptr es:[si+20h]	;@7636B
	mov	ax, word ptr es:[bx+22h]	;@7636F
	mov	bx, word ptr [bp-2]	;@76373
	mov	word ptr es:[bx+22h], ax	;@76376
	mov	bx, word ptr es:[si+20h]	;@7637A
	mov	ax, word ptr [bp-2]	;@7637E
	mov	word ptr es:[bx+22h], ax	;@76381
@@19:	mov	bx, word ptr [bp-2]	;@76385
	mov	es, word ptr ds:[8870h]	;@76388
	mov	ax, word ptr es:[bx+0Ch]	;@7638C
@@20:	mov	word ptr [bp-2], ax	;@76390
	cmp	word ptr [bp-2], 0	;@76393
	je	@@21	;@76397
	jmp	@@5	;@76399
@@21:	mov	ax, word ptr ds:[88FCh]	;@7639C
	jmp	short @@30	;@7639F
@@22:	mov	bx, word ptr [bp-2]	;@763A1
	mov	es, word ptr ds:[8870h]	;@763A4
	mov	si, word ptr es:[bx+20h]	;@763A8
	jmp	short @@28	;@763AC
@@23:	cmp	byte ptr ds:[1722h], 0	;@763AE
	je	@@24	;@763B3
	mov	es, word ptr ds:[8870h]	;@763B5
	cmp	word ptr es:[si+8], 0	;@763B9
	jne	@@29	;@763BE
@@24:	mov	word ptr [bp-4], si	;@763C0
	mov	word ptr [bp-6], si	;@763C3
	mov	es, word ptr ds:[8870h]	;@763C6
	mov	di, word ptr es:[si+22h]	;@763CA
	jmp	short @@27	;@763CE
@@25:	push	di	;@763D0
	push	word ptr [bp-4]	;@763D1
	push	cs	;@763D4
	call	SPLIT_COMMON_TAIL	;@763D5
	mov	word ptr [bp-4], ax	;@763D8
	cmp	word ptr [bp-4], si	;@763DB
	je	@@26	;@763DE
	mov	es, word ptr ds:[8870h]	;@763E0
	mov	di, word ptr es:[di+22h]	;@763E4
	mov	bx, word ptr [bp-6]	;@763E8
	mov	word ptr es:[bx+22h], di	;@763EB
	jmp	short @@27	;@763EF
@@26:	mov	word ptr [bp-6], di	;@763F1
	mov	es, word ptr ds:[8870h]	;@763F4
	mov	di, word ptr es:[di+22h]	;@763F8
@@27:	or	di, di	;@763FC
	jne	@@25	;@763FE
	mov	es, word ptr ds:[8870h]	;@76400
	mov	si, word ptr es:[si+22h]	;@76404
@@28:	or	si, si	;@76408
	jne	@@23	;@7640A
@@29:	mov	bx, word ptr [bp-2]	;@7640C
	mov	es, word ptr ds:[8870h]	;@7640F
	mov	ax, word ptr es:[bx+0Ch]	;@76413
@@30:	mov	word ptr [bp-2], ax	;@76417
	cmp	word ptr [bp-2], 0	;@7641A
	jne	@@22	;@7641E
	cmp	word ptr ds:[897Ah], 0	;@76420
	je	@@31	;@76425
	jmp	@@1	;@76427
@@31:	pop	di	;@7642A
	pop	si	;@7642B
	mov	sp, bp	;@7642C
	pop	bp	;@7642E
	retf	;@7642F
O172	ends

G76430	segment byte public 'CODE'
	db	24h, 6, 8, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@76430
G76430	ends

O173	segment para public 'CODE'
	assume	cs:O173
CLEAR_REGISTER_SLOTS:	inc	bp	;@76440
	push	bp	;@76441
	mov	bp, sp	;@76442
	push	si	;@76444
	mov	si, 897Eh	;@76445
	jmp	short @@2	;@76448
@@1:	mov	word ptr [si], 0	;@7644A
	add	si, 4	;@7644E
@@2:	cmp	si, 89BAh	;@76451
	jbe	@@1	;@76455
	mov	word ptr ds:[89DEh], 0	;@76457
	pop	si	;@7645D
	pop	bp	;@7645E
	dec	bp	;@7645F
	ret	;@76460
CLEAR_SLOTS_BY_MASK:	inc	bp	;@76461
	push	bp	;@76462
	mov	bp, sp	;@76463
	push	si	;@76465
	push	di	;@76466
	mov	di, word ptr [bp+4]	;@76467
	mov	si, 897Eh	;@7646A
	jmp	short @@3	;@7646D
@@1:	test	di, 1	;@7646F
	je	@@2	;@76473
	mov	word ptr [si], 0	;@76475
@@2:	add	si, 4	;@76479
	shr	di, 1	;@7647C
@@3:	or	di, di	;@7647E
	jne	@@1	;@76480
	pop	di	;@76482
	pop	si	;@76483
	pop	bp	;@76484
	dec	bp	;@76485
	ret	2	;@76486
REGISTER_HOLDS_VALUE:	inc	bp	;@76489
	push	bp	;@7648A
	mov	bp, sp	;@7648B
	push	si	;@7648D
	push	di	;@7648E
	cmp	word ptr [bp+8], 0	;@7648F
	jne	@@1	;@76493
	jmp	@@14	;@76495
@@1:	mov	ax, word ptr [bp+8]	;@76498
	shl	ax, 1	;@7649B
	shl	ax, 1	;@7649D
	mov	si, ax	;@7649F
	mov	ax, word ptr [bp+6]	;@764A1
	shl	ax, 1	;@764A4
	shl	ax, 1	;@764A6
	mov	di, ax	;@764A8
	mov	es, word ptr ds:[889Ch]	;@764AA
	mov	al, byte ptr es:[si]	;@764AE
	cmp	al, byte ptr es:[di]	;@764B1
	je	@@2	;@764B4
	jmp	@@14	;@764B6
@@2:	mov	es, word ptr ds:[889Ch]	;@764B9
	mov	al, byte ptr es:[si]	;@764BD
	mov	ah, 0	;@764C0
	mov	dx, 13h	;@764C2
	imul	dx	;@764C5
	mov	bx, ax	;@764C7
	mov	ax, word ptr [bx+3FBBh]	;@764C9
	and	ax, 400h	;@764CD
	or	ax, 0	;@764D0
	je	@@3	;@764D3
	jmp	@@14	;@764D5
@@3:	mov	es, word ptr ds:[889Ch]	;@764D8
	mov	al, byte ptr es:[si]	;@764DC
	mov	ah, 0	;@764DF
	mov	dx, 13h	;@764E1
	imul	dx	;@764E4
	mov	bx, ax	;@764E6
	mov	ax, word ptr [bx+3FBBh]	;@764E8
	and	ax, 1	;@764EC
	or	ax, 0	;@764EF
	jne	@@4	;@764F2
	jmp	@@11	;@764F4
@@4:	mov	es, word ptr ds:[88B4h]	;@764F7
	mov	ax, word ptr es:[si]	;@764FB
	cmp	ax, word ptr es:[di]	;@764FE
	jne	@@5	;@76501
	mov	ax, word ptr es:[si+2]	;@76503
	cmp	ax, word ptr es:[di+2]	;@76507
	je	@@6	;@7650B
@@5:	jmp	@@14	;@7650D
@@6:	mov	es, word ptr ds:[889Ch]	;@76510
	mov	al, byte ptr es:[si]	;@76514
	mov	ah, 0	;@76517
	mov	dx, 13h	;@76519
	imul	dx	;@7651C
	mov	bx, ax	;@7651E
	mov	ax, word ptr [bx+3FBBh]	;@76520
	and	ax, 8	;@76524
	or	ax, 0	;@76527
	je	@@7	;@7652A
	mov	ax, 1	;@7652C
	jmp	@@15	;@7652F
@@7:	mov	es, word ptr ds:[88B4h]	;@76532
	mov	ax, word ptr es:[si]	;@76536
	mov	cx, ax	;@76539
	mov	bx, cx	;@7653B
	mov	es, word ptr ds:[888Ah]	;@7653D
	mov	ax, word ptr es:[bx+19h]	;@76541
	cmp	ax, word ptr [bp+4]	;@76545
	jbe	@@8	;@76548
	jmp	short @@14	;@7654A
@@8:	mov	bx, cx	;@7654C
	mov	es, word ptr ds:[888Ah]	;@7654E
	test	byte ptr es:[bx+0Eh], 4	;@76552
	je	@@9	;@76557
	mov	ax, word ptr ds:[89DEh]	;@76559
	cmp	ax, word ptr [bp+4]	;@7655C
	jbe	@@9	;@7655F
	jmp	short @@14	;@76561
@@9:	mov	bx, cx	;@76563
	mov	es, word ptr ds:[888Ah]	;@76565
	test	byte ptr es:[bx+0Eh], 80h	;@76569
	je	@@10	;@7656E
	jmp	short @@14	;@76570
@@10:	mov	ax, 1	;@76572
	jmp	short @@15	;@76575
@@11:	mov	es, word ptr ds:[889Ch]	;@76577
	mov	al, byte ptr es:[si]	;@7657B
	mov	ah, 0	;@7657E
	mov	dx, 13h	;@76580
	imul	dx	;@76583
	mov	bx, ax	;@76585
	mov	ax, word ptr [bx+3FBBh]	;@76587
	and	ax, 8	;@7658B
	or	ax, 0	;@7658E
	je	@@14	;@76591
	mov	es, word ptr ds:[88B4h]	;@76593
	mov	ax, word ptr es:[si+2]	;@76597
	mov	dx, word ptr es:[si]	;@7659B
	cmp	ax, word ptr es:[di+2]	;@7659E
	jne	@@12	;@765A2
	cmp	dx, word ptr es:[di]	;@765A4
	jne	@@12	;@765A7
	mov	ax, 1	;@765A9
	jmp	short @@13	;@765AC
@@12:	xor	ax, ax	;@765AE
@@13:	jmp	short @@15	;@765B0
@@14:	xor	ax, ax	;@765B2
@@15:	pop	di	;@765B4
	pop	si	;@765B5
	pop	bp	;@765B6
	dec	bp	;@765B7
	ret	6	;@765B8
FIND_ASSIGNED_REGISTER:	inc	bp	;@765BB
	push	bp	;@765BC
	mov	bp, sp	;@765BD
	push	si	;@765BF
	push	di	;@765C0
	mov	di, word ptr [bp+4]	;@765C1
	mov	si, word ptr ds:[8886h]	;@765C4
	jmp	short @@4	;@765C8
@@1:	sub	si, 9	;@765CA
	mov	es, word ptr ds:[8882h]	;@765CD
	cmp	word ptr es:[si+3], di	;@765D1
	ja	@@4	;@765D5
	mov	es, word ptr ds:[8882h]	;@765D7
	cmp	word ptr es:[si+5], di	;@765DB
	jne	@@3	;@765DF
	cmp	byte ptr es:[si], 6	;@765E1
	jne	@@2	;@765E5
	mov	di, word ptr es:[si+7]	;@765E7
	jmp	short @@4	;@765EB
@@2:	mov	es, word ptr ds:[8882h]	;@765ED
	mov	al, byte ptr es:[si+2]	;@765F1
	jmp	short @@5	;@765F5
@@3:	mov	es, word ptr ds:[8882h]	;@765F7
	cmp	byte ptr es:[si], 6	;@765FB
	jne	@@4	;@765FF
	cmp	word ptr es:[si+7], di	;@76601
	jne	@@4	;@76605
	mov	di, word ptr es:[si+5]	;@76607
@@4:	or	si, si	;@7660B
	jne	@@1	;@7660D
	mov	bx, di	;@7660F
	shl	bx, 1	;@76611
	shl	bx, 1	;@76613
	mov	es, word ptr ds:[889Ch]	;@76615
	mov	al, byte ptr es:[bx+2]	;@76619
@@5:	pop	di	;@7661D
	pop	si	;@7661E
	pop	bp	;@7661F
	dec	bp	;@76620
	ret	2	;@76621
MARK_REDUNDANT_OPERAND:	push	bp	;@76624
	mov	bp, sp	;@76625
	sub	sp, 4	;@76627
	push	si	;@7662A
	push	di	;@7662B
	mov	bx, word ptr [bp+6]	;@7662C
	shl	bx, 1	;@7662F
	mov	ax, word ptr [bx+4F9Ah]	;@76631
	mov	word ptr [bp-2], ax	;@76635
	mov	si, 897Eh	;@76638
	mov	byte ptr [bp-3], 0	;@7663B
	jmp	short @@3	;@7663F
@@1:	test	word ptr [bp-2], 1	;@76641
	je	@@2	;@76646
	cmp	word ptr [si], 0	;@76648
	je	@@2	;@7664B
	push	word ptr [si]	;@7664D
	push	word ptr [bp+8]	;@7664F
	push	word ptr [si+2]	;@76652
	call	REGISTER_HOLDS_VALUE	;@76655
	or	ax, ax	;@76658
	je	@@2	;@7665A
	mov	ax, word ptr [bp+8]	;@7665C
	shl	ax, 1	;@7665F
	shl	ax, 1	;@76661
	mov	di, ax	;@76663
	push	word ptr [bp+8]	;@76665
	call	FIND_ASSIGNED_REGISTER	;@76668
	mov	es, word ptr ds:[889Ch]	;@7666B
	mov	byte ptr es:[di+2], al	;@7666F
	and	byte ptr es:[di+1], 1	;@76673
	or	byte ptr es:[di+1], 40h	;@76678
	jmp	short @@4	;@7667D
@@2:	add	si, 4	;@7667F
	inc	byte ptr [bp-3]	;@76682
	shr	word ptr [bp-2], 1	;@76685
@@3:	cmp	word ptr [bp-2], 0	;@76688
	jne	@@1	;@7668C
@@4:	pop	di	;@7668E
	pop	si	;@7668F
	mov	sp, bp	;@76690
	pop	bp	;@76692
	retf	4	;@76693
ELIMINATE_REDUNDANT_LOADS_O173:	push	bp	;@76696
	mov	bp, sp	;@76697
	sub	sp, 16h	;@76699
	push	si	;@7669C
	push	di	;@7669D
	call	CLEAR_REGISTER_SLOTS	;@7669E
	mov	word ptr ds:[897Ch], 0	;@766A1
	mov	word ptr [bp-8], 2	;@766A7
	jmp	short @@2	;@766AC
@@1:	mov	bx, word ptr [bp-8]	;@766AE
	mov	es, word ptr ds:[888Ah]	;@766B1
	mov	word ptr es:[bx+19h], 0	;@766B5
	add	word ptr [bp-8], 1Dh	;@766BB
@@2:	mov	ax, word ptr [bp-8]	;@766BF
	cmp	ax, word ptr ds:[888Eh]	;@766C2
	jb	@@1	;@766C6
	mov	ax, word ptr ds:[88FCh]	;@766C8
	jmp	@@35	;@766CB
@@3:	mov	bx, word ptr [bp-2]	;@766CE
	mov	es, word ptr ds:[8870h]	;@766D1
	test	word ptr es:[bx+1Ch], 10h	;@766D5
	je	@@4	;@766DB
	call	CLEAR_REGISTER_SLOTS	;@766DD
@@4:	mov	es, word ptr ds:[8870h]	;@766E0
	mov	bx, word ptr [bp-2]	;@766E4
	cmp	word ptr es:[bx], 5	;@766E7
	jne	@@5	;@766EB
	call	CLEAR_REGISTER_SLOTS	;@766ED
@@5:	mov	es, word ptr ds:[8870h]	;@766F0
	mov	bx, word ptr [bp-2]	;@766F4
	cmp	word ptr es:[bx], 0	;@766F7
	je	@@6	;@766FB
	cmp	word ptr es:[bx], 4	;@766FD
	je	@@6	;@76701
	jmp	@@34	;@76703
@@6:	mov	bx, word ptr [bp-2]	;@76706
	mov	es, word ptr ds:[8870h]	;@76709
	mov	ax, word ptr es:[bx+4]	;@7670D
	mov	word ptr [bp-0Ah], ax	;@76711
	mov	ax, word ptr es:[bx+6]	;@76714
	mov	word ptr [bp-10h], ax	;@76718
	mov	ax, word ptr [bp-0Ah]	;@7671B
	shl	ax, 1	;@7671E
	shl	ax, 1	;@76720
	mov	si, ax	;@76722
	mov	di, word ptr es:[bx+0Ah]	;@76724
	jmp	@@33	;@76728
@@7:	mov	es, word ptr ds:[8882h]	;@7672B
	mov	al, byte ptr es:[di]	;@7672F
	mov	ah, 0	;@76732
	cmp	ax, 2	;@76734
	je	@@9	;@76737
	cmp	ax, 3	;@76739
	je	@@9	;@7673C
	cmp	ax, 6	;@7673E
	je	@@8	;@76741
	jmp	short @@10	;@76743
@@8:	mov	es, word ptr ds:[8882h]	;@76745
	mov	ax, word ptr es:[di+5]	;@76749
	shl	ax, 1	;@7674D
	shl	ax, 1	;@7674F
	mov	word ptr [bp-4], ax	;@76751
	mov	bx, word ptr [bp-4]	;@76754
	mov	es, word ptr ds:[889Ch]	;@76757
	mov	al, byte ptr es:[bx+2]	;@7675B
	cbw	;@7675F
	shl	ax, 1	;@76760
	shl	ax, 1	;@76762
	mov	bx, ax	;@76764
	mov	word ptr [bx-7682h], 0	;@76766
@@9:	mov	es, word ptr ds:[8882h]	;@7676C
	mov	al, byte ptr es:[di+2]	;@76770
	cbw	;@76774
	shl	ax, 1	;@76775
	shl	ax, 1	;@76777
	mov	bx, ax	;@76779
	mov	word ptr [bx-7682h], 0	;@7677B
@@10:	add	di, 9	;@76781
@@11:	cmp	di, word ptr ds:[8886h]	;@76784
	jae	@@12	;@76788
	mov	es, word ptr ds:[8882h]	;@7678A
	mov	ax, word ptr es:[di+3]	;@7678E
	cmp	ax, word ptr [bp-0Ah]	;@76792
	je	@@7	;@76795
@@12:	mov	es, word ptr ds:[889Ch]	;@76797
	test	byte ptr es:[si+1], 41h	;@7679B
	je	@@13	;@767A0
	jmp	@@32	;@767A2
@@13:	mov	es, word ptr ds:[889Ch]	;@767A5
	mov	al, byte ptr es:[si]	;@767A9
	mov	ah, 0	;@767AC
	mov	dx, 13h	;@767AE
	imul	dx	;@767B1
	add	ax, 3FB8h	;@767B3
	mov	word ptr [bp-14h], ax	;@767B6
	cmp	byte ptr es:[si+2], 0FFh	;@767B9
	je	@@16	;@767BE
	mov	ax, word ptr [bp-0Ah]	;@767C0
	mov	word ptr [bp-16h], ax	;@767C3
	push	word ptr [bp-0Ah]	;@767C6
	call	FIND_ASSIGNED_REGISTER	;@767C9
	cbw	;@767CC
	shl	ax, 1	;@767CD
	shl	ax, 1	;@767CF
	add	ax, 897Eh	;@767D1
	mov	word ptr [bp-12h], ax	;@767D4
	mov	es, word ptr ds:[889Ch]	;@767D7
	cmp	byte ptr es:[si], 97h	;@767DB
	jb	@@14	;@767DF
	cmp	byte ptr es:[si], 99h	;@767E1
	ja	@@14	;@767E5
	mov	es, word ptr ds:[88B4h]	;@767E7
	mov	ax, word ptr es:[si]	;@767EB
	mov	word ptr [bp-16h], ax	;@767EE
@@14:	mov	bx, word ptr [bp-12h]	;@767F1
	push	word ptr [bx]	;@767F4
	push	word ptr [bp-16h]	;@767F6
	push	word ptr [bx+2]	;@767F9
	call	REGISTER_HOLDS_VALUE	;@767FC
	or	ax, ax	;@767FF
	je	@@15	;@76801
	mov	es, word ptr ds:[889Ch]	;@76803
	or	byte ptr es:[si+1], 40h	;@76807
	jmp	short @@18	;@7680C
@@15:	mov	bx, word ptr [bp-12h]	;@7680E
	mov	ax, word ptr [bp-16h]	;@76811
	mov	word ptr [bx], ax	;@76814
	mov	ax, word ptr ds:[897Ch]	;@76816
	mov	word ptr [bx+2], ax	;@76819
	jmp	short @@18	;@7681C
@@16:	mov	bx, word ptr [bp-14h]	;@7681E
	mov	ax, word ptr [bx+3]	;@76821
	and	ax, 100h	;@76824
	or	ax, 0	;@76827
	je	@@18	;@7682A
	mov	es, word ptr ds:[88B4h]	;@7682C
	push	word ptr es:[si]	;@76830
	call	far ptr PM_0C445_4E8	;@76833
	mov	byte ptr [bp-15h], al	;@76838
	cmp	byte ptr [bp-15h], 0FFh	;@7683B
	je	@@18	;@7683F
	cbw	;@76841
	shl	ax, 1	;@76842
	shl	ax, 1	;@76844
	add	ax, 897Eh	;@76846
	mov	word ptr [bp-12h], ax	;@76849
	mov	bx, word ptr [bp-12h]	;@7684C
	push	word ptr [bx]	;@7684F
	push	word ptr [bp-0Ah]	;@76851
	push	word ptr [bx+2]	;@76854
	call	REGISTER_HOLDS_VALUE	;@76857
	or	ax, ax	;@7685A
	je	@@17	;@7685C
	mov	es, word ptr ds:[889Ch]	;@7685E
	or	byte ptr es:[si+1], 40h	;@76862
	jmp	short @@18	;@76867
@@17:	mov	bx, word ptr [bp-12h]	;@76869
	mov	ax, word ptr [bp-0Ah]	;@7686C
	mov	word ptr [bx], ax	;@7686F
	mov	ax, word ptr ds:[897Ch]	;@76871
	mov	word ptr [bx+2], ax	;@76874
@@18:	mov	es, word ptr ds:[889Ch]	;@76877
	test	byte ptr es:[si+1], 2	;@7687B
	jne	@@19	;@76880
	jmp	@@27	;@76882
@@19:	inc	word ptr ds:[897Ch]	;@76885
	mov	es, word ptr ds:[88B4h]	;@76889
	mov	ax, word ptr es:[si]	;@7688D
	shl	ax, 1	;@76890
	shl	ax, 1	;@76892
	mov	word ptr [bp-4], ax	;@76894
	mov	es, word ptr ds:[889Ch]	;@76897
	mov	bx, word ptr [bp-4]	;@7689B
	mov	al, byte ptr es:[bx]	;@7689E
	mov	ah, 0	;@768A1
	mov	dx, 13h	;@768A3
	imul	dx	;@768A6
	mov	bx, ax	;@768A8
	mov	ax, word ptr [bx+3FBBh]	;@768AA
	and	ax, 1	;@768AE
	or	ax, 0	;@768B1
	jne	@@20	;@768B4
	jmp	@@22	;@768B6
@@20:	mov	es, word ptr ds:[88B4h]	;@768B9
	mov	bx, word ptr [bp-4]	;@768BD
	mov	ax, word ptr es:[bx]	;@768C0
	mov	word ptr [bp-8], ax	;@768C3
	mov	bx, word ptr [bp-8]	;@768C6
	mov	es, word ptr ds:[888Ah]	;@768C9
	mov	ax, word ptr ds:[897Ch]	;@768CD
	mov	word ptr es:[bx+19h], ax	;@768D0
	test	byte ptr es:[bx+0Eh], 2	;@768D4
	je	@@21	;@768D9
	mov	al, byte ptr es:[bx+7]	;@768DB
	cbw	;@768DF
	shl	ax, 1	;@768E0
	shl	ax, 1	;@768E2
	mov	bx, ax	;@768E4
	mov	word ptr [bx-7682h], 0	;@768E6
@@21:	mov	es, word ptr ds:[88B4h]	;@768EC
	mov	ax, word ptr es:[si+2]	;@768F0
	mov	word ptr [bp-0Eh], ax	;@768F4
	shl	ax, 1	;@768F7
	shl	ax, 1	;@768F9
	mov	word ptr [bp-6], ax	;@768FB
	mov	bx, word ptr [bp-14h]	;@768FE
	mov	ax, word ptr [bx+3]	;@76901
	and	ax, 4	;@76904
	or	ax, 0	;@76907
	je	@@24	;@7690A
	cmp	word ptr [bp-0Eh], 0	;@7690C
	je	@@24	;@76910
	mov	bx, word ptr [bp-6]	;@76912
	mov	es, word ptr ds:[889Ch]	;@76915
	cmp	byte ptr es:[bx+2], 0FFh	;@76919
	je	@@24	;@7691E
	push	word ptr [bp-0Eh]	;@76920
	call	FIND_ASSIGNED_REGISTER	;@76923
	cbw	;@76926
	shl	ax, 1	;@76927
	shl	ax, 1	;@76929
	add	ax, 897Eh	;@7692B
	mov	word ptr [bp-12h], ax	;@7692E
	mov	es, word ptr ds:[88B4h]	;@76931
	mov	ax, word ptr es:[si]	;@76935
	mov	bx, word ptr [bp-12h]	;@76938
	mov	word ptr [bx], ax	;@7693B
	mov	ax, word ptr ds:[897Ch]	;@7693D
	mov	word ptr [bx+2], ax	;@76940
	jmp	short @@24	;@76943
@@22:	mov	es, word ptr ds:[889Ch]	;@76945
	mov	bx, word ptr [bp-4]	;@76949
	mov	al, byte ptr es:[bx]	;@7694C
	mov	ah, 0	;@7694F
	mov	dx, 13h	;@76951
	imul	dx	;@76954
	mov	bx, ax	;@76956
	mov	ax, word ptr [bx+3FBBh]	;@76958
	and	ax, 20h	;@7695C
	or	ax, 0	;@7695F
	je	@@23	;@76962
	mov	es, word ptr ds:[88B4h]	;@76964
	mov	bx, word ptr [bp-4]	;@76968
	mov	bx, word ptr es:[bx]	;@7696B
	shl	bx, 1	;@7696E
	shl	bx, 1	;@76970
	mov	word ptr [bx-7682h], 0	;@76972
	jmp	short @@24	;@76978
@@23:	mov	al, byte ptr ds:[1724h]	;@7697A
	cbw	;@7697D
	or	ax, ax	;@7697E
	jne	@@24	;@76980
	mov	ax, word ptr ds:[897Ch]	;@76982
	mov	word ptr ds:[89DEh], ax	;@76985
@@24:	mov	es, word ptr ds:[88B4h]	;@76988
	mov	ax, word ptr es:[si+2]	;@7698C
	mov	word ptr [bp-0Eh], ax	;@76990
	shl	ax, 1	;@76993
	shl	ax, 1	;@76995
	mov	word ptr [bp-6], ax	;@76997
	cmp	word ptr [bp-0Eh], 0	;@7699A
	jne	@@25	;@7699E
	jmp	@@30	;@769A0
@@25:	mov	bx, word ptr [bp-6]	;@769A3
	mov	es, word ptr ds:[889Ch]	;@769A6
	test	byte ptr es:[bx+1], 1	;@769AA
	jne	@@26	;@769AF
	jmp	@@30	;@769B1
@@26:	push	word ptr [bp-0Eh]	;@769B4
	mov	bx, word ptr [bp-14h]	;@769B7
	mov	al, byte ptr [bx+0Ah]	;@769BA
	mov	ah, 0	;@769BD
	push	ax	;@769BF
	push	cs	;@769C0
	call	MARK_REDUNDANT_OPERAND	;@769C1
	jmp	@@30	;@769C4
@@27:	mov	bx, word ptr [bp-14h]	;@769C7
	mov	ax, word ptr [bx+3]	;@769CA
	and	ax, 429h	;@769CD
	or	ax, 0	;@769D0
	jne	@@30	;@769D3
	mov	es, word ptr ds:[889Ch]	;@769D5
	cmp	byte ptr es:[si], 97h	;@769D9
	jb	@@28	;@769DD
	cmp	byte ptr es:[si], 99h	;@769DF
	jbe	@@30	;@769E3
@@28:	mov	es, word ptr ds:[88B4h]	;@769E5
	mov	ax, word ptr es:[si]	;@769E9
	mov	word ptr [bp-0Ch], ax	;@769EC
	shl	ax, 1	;@769EF
	shl	ax, 1	;@769F1
	mov	word ptr [bp-4], ax	;@769F3
	cmp	word ptr [bp-0Ch], 0	;@769F6
	je	@@29	;@769FA
	mov	bx, word ptr [bp-4]	;@769FC
	mov	es, word ptr ds:[889Ch]	;@769FF
	test	byte ptr es:[bx+1], 1	;@76A03
	je	@@29	;@76A08
	push	word ptr [bp-0Ch]	;@76A0A
	mov	bx, word ptr [bp-14h]	;@76A0D
	mov	al, byte ptr [bx+9]	;@76A10
	mov	ah, 0	;@76A13
	push	ax	;@76A15
	push	cs	;@76A16
	call	MARK_REDUNDANT_OPERAND	;@76A17
@@29:	mov	es, word ptr ds:[88B4h]	;@76A1A
	mov	ax, word ptr es:[si+2]	;@76A1E
	mov	word ptr [bp-0Eh], ax	;@76A22
	shl	ax, 1	;@76A25
	shl	ax, 1	;@76A27
	mov	word ptr [bp-6], ax	;@76A29
	cmp	word ptr [bp-0Eh], 0	;@76A2C
	je	@@30	;@76A30
	mov	bx, word ptr [bp-6]	;@76A32
	mov	es, word ptr ds:[889Ch]	;@76A35
	test	byte ptr es:[bx+1], 1	;@76A39
	je	@@30	;@76A3E
	push	word ptr [bp-0Eh]	;@76A40
	mov	bx, word ptr [bp-14h]	;@76A43
	mov	al, byte ptr [bx+0Ah]	;@76A46
	mov	ah, 0	;@76A49
	push	ax	;@76A4B
	push	cs	;@76A4C
	call	MARK_REDUNDANT_OPERAND	;@76A4D
@@30:	mov	bx, word ptr [bp-14h]	;@76A50
	mov	ax, word ptr [bx+3]	;@76A53
	and	ax, 400h	;@76A56
	or	ax, 0	;@76A59
	je	@@31	;@76A5C
	call	CLEAR_REGISTER_SLOTS	;@76A5E
	jmp	short @@32	;@76A61
@@31:	mov	bx, word ptr [bp-14h]	;@76A63
	cmp	byte ptr [bx+0Ch], 0	;@76A66
	je	@@32	;@76A6A
	mov	al, byte ptr [bx+0Ch]	;@76A6C
	mov	ah, 0	;@76A6F
	shl	ax, 1	;@76A71
	mov	bx, ax	;@76A73
	push	word ptr [bx+4FFDh]	;@76A75
	call	CLEAR_SLOTS_BY_MASK	;@76A79
@@32:	inc	word ptr [bp-0Ah]	;@76A7C
	dec	word ptr [bp-10h]	;@76A7F
	add	si, 4	;@76A82
@@33:	cmp	word ptr [bp-10h], 0	;@76A85
	je	@@34	;@76A89
	jmp	@@11	;@76A8B
@@34:	mov	bx, word ptr [bp-2]	;@76A8E
	mov	es, word ptr ds:[8870h]	;@76A91
	mov	ax, word ptr es:[bx+0Ch]	;@76A95
@@35:	mov	word ptr [bp-2], ax	;@76A99
	cmp	word ptr [bp-2], 0	;@76A9C
	je	@@36	;@76AA0
	jmp	@@3	;@76AA2
@@36:	pop	di	;@76AA5
	pop	si	;@76AA6
	mov	sp, bp	;@76AA7
	pop	bp	;@76AA9
	retf	;@76AAA
O173	ends

G76AAB	segment byte public 'CODE'
	db	0F6h, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@76AAB
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G76AAB	ends

O175	segment para public 'CODE'
	assume	cs:O175
EMIT_INITIALIZER_VALUE:	push	bp	;@76AD0
	mov	bp, sp	;@76AD1
	sub	sp, 1Ch	;@76AD3
	push	si	;@76AD6
	push	di	;@76AD7
	mov	di, word ptr [bp+8]	;@76AD8
	cmp	word ptr [bp+6], 0	;@76ADB
	je	@@1	;@76ADF
	mov	word ptr [bp-4], 4A8h	;@76AE1
	mov	word ptr [bp-6], 2Ah	;@76AE6
	jmp	short @@2	;@76AEB
@@1:	mov	ax, word ptr ds:[89FEh]	;@76AED
	mov	dx, word ptr ds:[89FCh]	;@76AF0
	mov	word ptr [bp-4], ax	;@76AF4
	mov	word ptr [bp-6], dx	;@76AF7
@@2:	mov	es, word ptr ds:[83A2h]	;@76AFA
	cmp	word ptr es:[di], 2	;@76AFE
	je	@@3	;@76B02
	jmp	@@5	;@76B04
@@3:	mov	bx, word ptr es:[di+2]	;@76B07
	dec	bx	;@76B0B
	cmp	bx, 14h	;@76B0C
	jbe	@@4	;@76B0F
	jmp	@@22	;@76B11
@@4:	shl	bx, 1	;@76B14
	jmp	word ptr cs:[bx+245h]	;@76B16
	mov	es, word ptr ds:[83A2h]	;@76B1B
	mov	al, byte ptr es:[di+0Ah]	;@76B1F
	push	ax	;@76B23
	call	dword ptr [bp-6]	;@76B24
	jmp	@@22	;@76B27
	mov	es, word ptr ds:[83A2h]	;@76B2A
	mov	al, byte ptr es:[di+0Ah]	;@76B2E
	push	ax	;@76B32
	call	dword ptr [bp-6]	;@76B33
	mov	es, word ptr ds:[83A2h]	;@76B36
	mov	dx, word ptr es:[di+0Ch]	;@76B3A
	mov	ax, word ptr es:[di+0Ah]	;@76B3E
	mov	cl, 8	;@76B42
	call	far ptr PM_0038B	;@76B44
	push	ax	;@76B49
	call	dword ptr [bp-6]	;@76B4A
	jmp	@@22	;@76B4D
	mov	es, word ptr ds:[83A2h]	;@76B50
	mov	al, byte ptr es:[di+0Ah]	;@76B54
	push	ax	;@76B58
	call	dword ptr [bp-6]	;@76B59
	mov	es, word ptr ds:[83A2h]	;@76B5C
	mov	dx, word ptr es:[di+0Ch]	;@76B60
	mov	ax, word ptr es:[di+0Ah]	;@76B64
	mov	cl, 8	;@76B68
	call	far ptr PM_0038B	;@76B6A
	push	ax	;@76B6F
	call	dword ptr [bp-6]	;@76B70
	mov	es, word ptr ds:[83A2h]	;@76B73
	mov	ax, word ptr es:[di+0Ch]	;@76B77
	cwd	;@76B7B
	push	ax	;@76B7C
	call	dword ptr [bp-6]	;@76B7D
	mov	es, word ptr ds:[83A2h]	;@76B80
	mov	dx, word ptr es:[di+0Ch]	;@76B84
	mov	ax, word ptr es:[di+0Ah]	;@76B88
	mov	cl, 18h	;@76B8C
	call	far ptr PM_0038B	;@76B8E
	push	ax	;@76B93
	call	dword ptr [bp-6]	;@76B94
	jmp	@@22	;@76B97
@@5:	mov	es, word ptr ds:[83A2h]	;@76B9A
	cmp	word ptr es:[di], 3	;@76B9E
	je	@@6	;@76BA2
	jmp	@@16	;@76BA4
@@6:	mov	ax, word ptr es:[di+2]	;@76BA7
	cmp	ax, 9	;@76BAB
	je	@@7	;@76BAE
	cmp	ax, 0Ah	;@76BB0
	je	@@10	;@76BB3
	cmp	ax, 0Bh	;@76BB5
	je	@@13	;@76BB8
	jmp	@@22	;@76BBA
@@7:	push	ss	;@76BBD
	lea	ax, [bp-1Ch]	;@76BBE
	push	ax	;@76BC1
	push	word ptr ds:[83A2h]	;@76BC2
	mov	ax, di	;@76BC6
	add	ax, 0Ah	;@76BC8
	push	ax	;@76BCB
	mov	ax, 0Ah	;@76BCC
	push	ax	;@76BCF
	call	far ptr PM_0AAA3	;@76BD0
	push	ss	;@76BD5
	lea	ax, [bp-1Ch]	;@76BD6
	push	ax	;@76BD9
	push	ss	;@76BDA
	lea	ax, [bp-0Ah]	;@76BDB
	push	ax	;@76BDE
	call	far ptr PM_05DF2	;@76BDF
	xor	si, si	;@76BE4
	jmp	short @@9	;@76BE6
@@8:	mov	al, byte ptr [bp+si-0Ah]	;@76BE8
	push	ax	;@76BEB
	call	dword ptr [bp-6]	;@76BEC
	inc	si	;@76BEF
@@9:	cmp	si, 4	;@76BF0
	jl	@@8	;@76BF3
	jmp	@@22	;@76BF5
@@10:	push	ss	;@76BF8
	lea	ax, [bp-1Ch]	;@76BF9
	push	ax	;@76BFC
	push	word ptr ds:[83A2h]	;@76BFD
	mov	ax, di	;@76C01
	add	ax, 0Ah	;@76C03
	push	ax	;@76C06
	mov	ax, 0Ah	;@76C07
	push	ax	;@76C0A
	call	far ptr PM_0AAA3	;@76C0B
	push	ss	;@76C10
	lea	ax, [bp-1Ch]	;@76C11
	push	ax	;@76C14
	push	ss	;@76C15
	lea	ax, [bp-12h]	;@76C16
	push	ax	;@76C19
	call	far ptr PM_05EBD	;@76C1A
	xor	si, si	;@76C1F
	jmp	short @@12	;@76C21
@@11:	mov	al, byte ptr [bp+si-12h]	;@76C23
	push	ax	;@76C26
	call	dword ptr [bp-6]	;@76C27
	inc	si	;@76C2A
@@12:	cmp	si, 8	;@76C2B
	jl	@@11	;@76C2E
	jmp	@@22	;@76C30
@@13:	xor	si, si	;@76C33
	jmp	short @@15	;@76C35
@@14:	mov	bx, di	;@76C37
	add	bx, 0Ah	;@76C39
	mov	es, word ptr ds:[83A2h]	;@76C3C
	mov	al, byte ptr es:[bx+si]	;@76C40
	push	ax	;@76C43
	call	dword ptr [bp-6]	;@76C44
	inc	si	;@76C47
@@15:	cmp	si, 0Ah	;@76C48
	jl	@@14	;@76C4B
	jmp	@@22	;@76C4D
@@16:	mov	word ptr [bp-2], di	;@76C50
	jmp	short @@18	;@76C53
@@17:	mov	bx, word ptr [bp-2]	;@76C55
	mov	es, word ptr ds:[83A2h]	;@76C58
	mov	ax, word ptr es:[bx+0Ah]	;@76C5C
	mov	word ptr [bp-2], ax	;@76C60
@@18:	mov	es, word ptr ds:[83A2h]	;@76C63
	mov	bx, word ptr [bp-2]	;@76C67
	cmp	word ptr es:[bx], 35h	;@76C6A
	je	@@17	;@76C6E
	cmp	word ptr es:[bx], 32h	;@76C70
	jne	@@19	;@76C74
	mov	bx, word ptr es:[bx+0Ah]	;@76C76
	cmp	word ptr es:[bx], 1	;@76C7A
	je	@@20	;@76C7E
@@19:	jmp	short @@21	;@76C80
@@20:	mov	bx, word ptr [bp-2]	;@76C82
	mov	es, word ptr ds:[83A2h]	;@76C85
	mov	ax, word ptr es:[bx+0Ah]	;@76C89
	mov	word ptr [bp-2], ax	;@76C8D
	mov	bx, word ptr es:[di+2]	;@76C90
	sub	bx, 3	;@76C94
	cmp	bx, 12h	;@76C97
	ja	@@21	;@76C9A
	shl	bx, 1	;@76C9C
	jmp	word ptr cs:[bx+21Fh]	;@76C9E
	mov	ax, 38h	;@76CA3
	push	ax	;@76CA6
	call	far ptr PM_005D6	;@76CA7
	inc	sp	;@76CAC
	inc	sp	;@76CAD
	mov	bx, word ptr [bp-2]	;@76CAE
	mov	es, word ptr ds:[83A2h]	;@76CB1
	push	word ptr es:[bx+0Ah]	;@76CB5
	push	word ptr es:[bx+0Ch]	;@76CB9
	call	dword ptr ds:[8A00h]	;@76CBD
	jmp	short @@22	;@76CC1
	mov	bx, word ptr [bp-2]	;@76CC3
	mov	es, word ptr ds:[83A2h]	;@76CC6
	push	word ptr es:[bx+0Ah]	;@76CCA
	push	word ptr es:[bx+0Ch]	;@76CCE
	call	dword ptr ds:[8A04h]	;@76CD2
	jmp	short @@22	;@76CD6
@@21:	mov	ax, 38h	;@76CD8
	push	ax	;@76CDB
	call	far ptr PM_0061D	;@76CDC
	inc	sp	;@76CE1
	inc	sp	;@76CE2
@@22:	call	dword ptr ds:[82E4h]	;@76CE3
	pop	di	;@76CE7
	pop	si	;@76CE8
	mov	sp, bp	;@76CE9
	pop	bp	;@76CEB
	retf	4	;@76CEC
	db	0DEh, 1, 0DEh, 1, 0DEh, 1, 0DEh, 1, 0F3h, 1, 0F3h, 1, 8, 2, 8	;@76CEF
	db	2, 8, 2, 8, 2, 0DEh, 1, 0D3h, 1, 0F3h, 1, 0F3h, 1, 8, 2, 8, 2
	db	8, 2, 8, 2, 0DEh, 1
	db	4Bh, 0, 4Bh, 0, 5Ah, 0, 5Ah, 0, 5Ah, 0, 5Ah, 0, 80h, 0, 80h, 0	;@76D15
	db	13h, 2, 13h, 2, 13h, 2, 13h, 2, 5Ah, 0, 5Ah, 0, 80h, 0, 80h, 0
	db	13h, 2, 13h, 2, 13h, 2, 13h, 2, 5Ah, 0
O175	ends

G76D3F	segment byte public 'CODE'
	db	0Fh, 2, 0DAh, 1, 4Dh, 1, 3Eh, 1, 12h, 1, 3, 1, 0C1h, 0, 9Dh, 0	;@76D3F
	db	77h, 0, 14h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G76D3F	ends

O176	segment para public 'CODE'
	assume	cs:O176
CODE_OP_FOR_NODE_O176:	push	bp	;@76D60
	mov	bp, sp	;@76D61
	push	si	;@76D63
	push	di	;@76D64
	mov	di, word ptr [bp+6]	;@76D65
	mov	es, word ptr ds:[83A2h]	;@76D68
	mov	si, word ptr es:[di]	;@76D6C
	mov	ax, word ptr es:[di+2]	;@76D6F
	mov	cx, ax	;@76D73
	cmp	si, 7	;@76D75
	jle	@@1	;@76D78
	cmp	si, 31h	;@76D7A
	jne	@@2	;@76D7D
@@1:	mov	al, byte ptr [si+5009h]	;@76D7F
	mov	ah, 0	;@76D83
	mov	bx, cx	;@76D85
	mov	dl, byte ptr [bx+5040h]	;@76D87
	jmp	short @@3	;@76D8B
@@2:	mov	al, byte ptr [si+5009h]	;@76D8D
	mov	ah, 0	;@76D91
	mov	bx, cx	;@76D93
	mov	dl, byte ptr [bx+5056h]	;@76D95
@@3:	mov	dh, 0	;@76D99
	add	ax, dx	;@76D9B
	pop	di	;@76D9D
	pop	si	;@76D9E
	pop	bp	;@76D9F
	retf	2	;@76DA0
REFINE_KIND_10_OPERAND:	push	bp	;@76DA3
	mov	bp, sp	;@76DA4
	push	si	;@76DA6
	push	di	;@76DA7
	mov	di, word ptr [bp+8]	;@76DA8
	mov	cx, word ptr [bp+6]	;@76DAB
	cmp	di, 0Ah	;@76DAE
	je	@@1	;@76DB1
	mov	ax, di	;@76DB3
	jmp	@@10	;@76DB5
@@1:	or	cx, cx	;@76DB8
	jne	@@2	;@76DBA
	jmp	@@9	;@76DBC
@@2:	mov	ax, cx	;@76DBF
	shl	ax, 1	;@76DC1
	shl	ax, 1	;@76DC3
	mov	si, ax	;@76DC5
	mov	es, word ptr ds:[889Ch]	;@76DC7
	cmp	byte ptr es:[si], 10h	;@76DCB
	jne	@@5	;@76DCF
	mov	es, word ptr ds:[88B4h]	;@76DD1
	mov	bx, word ptr es:[si]	;@76DD5
	mov	es, word ptr ds:[888Ah]	;@76DD8
	test	byte ptr es:[bx+0Eh], 2	;@76DDC
	je	@@5	;@76DE1
	mov	es, word ptr ds:[88B4h]	;@76DE3
	mov	bx, word ptr es:[si]	;@76DE7
	mov	es, word ptr ds:[888Ah]	;@76DEA
	mov	al, byte ptr es:[bx+7]	;@76DEE
	mov	dl, al	;@76DF2
	cmp	dl, 8	;@76DF4
	je	@@3	;@76DF7
	cmp	dl, 9	;@76DF9
	jne	@@4	;@76DFC
@@3:	mov	ax, 0Dh	;@76DFE
	jmp	short @@10	;@76E01
@@4:	jmp	short @@9	;@76E03
@@5:	mov	es, word ptr ds:[889Ch]	;@76E05
	cmp	byte ptr es:[si], 8	;@76E09
	jne	@@7	;@76E0D
	mov	es, word ptr ds:[88B4h]	;@76E0F
	mov	al, byte ptr es:[si]	;@76E13
	mov	dl, al	;@76E16
	cmp	dl, 8	;@76E18
	je	@@6	;@76E1B
	cmp	dl, 9	;@76E1D
	jne	@@7	;@76E20
@@6:	mov	ax, 0Dh	;@76E22
	jmp	short @@10	;@76E25
@@7:	mov	es, word ptr ds:[889Ch]	;@76E27
	cmp	byte ptr es:[si], 0Dh	;@76E2B
	jne	@@9	;@76E2F
	mov	es, word ptr ds:[88B4h]	;@76E31
	mov	bx, word ptr es:[si]	;@76E35
	mov	es, word ptr ds:[888Ah]	;@76E38
	cmp	byte ptr es:[bx+0Dh], 5	;@76E3C
	je	@@8	;@76E41
	mov	es, word ptr ds:[88B4h]	;@76E43
	mov	bx, word ptr es:[si]	;@76E47
	mov	es, word ptr ds:[888Ah]	;@76E4A
	cmp	byte ptr es:[bx+0Dh], 6	;@76E4E
	jne	@@9	;@76E53
@@8:	mov	ax, 20h	;@76E55
	jmp	short @@10	;@76E58
@@9:	mov	ax, 0Eh	;@76E5A
@@10:	pop	di	;@76E5D
	pop	si	;@76E5E
	pop	bp	;@76E5F
	retf	4	;@76E60
O176	ends

G76E63	segment byte public 'CODE'
	db	0Dh dup (0)	;@76E63
G76E63	ends

O177	segment para public 'CODE'
	assume	cs:O177
GENERATE_BITFIELD_LOAD:	push	bp	;@76E70
	mov	bp, sp	;@76E71
	sub	sp, 0Eh	;@76E73
	push	si	;@76E76
	push	di	;@76E77
	mov	di, word ptr [bp+6]	;@76E78
	mov	es, word ptr ds:[83A2h]	;@76E7B
	mov	al, byte ptr es:[di+0Dh]	;@76E7F
	cbw	;@76E83
	mov	word ptr [bp-0Ah], ax	;@76E84
	mov	al, byte ptr es:[di+0Ch]	;@76E87
	cbw	;@76E8B
	mov	word ptr [bp-0Ch], ax	;@76E8C
	mov	ax, word ptr es:[di+0Ah]	;@76E8F
	mov	word ptr [bp-0Eh], ax	;@76E93
	mov	ax, word ptr [bp-0Ah]	;@76E96
	add	ax, word ptr [bp-0Ch]	;@76E99
	cmp	ax, 8	;@76E9C
	jg	@@1	;@76E9F
	mov	bx, word ptr [bp-0Eh]	;@76EA1
	mov	word ptr es:[bx+2], 1	;@76EA4
	mov	word ptr [bp-2], 0FFh	;@76EAA
	jmp	short @@2	;@76EAF
@@1:	mov	bx, word ptr [bp-0Eh]	;@76EB1
	mov	es, word ptr ds:[83A2h]	;@76EB4
	mov	word ptr es:[bx+2], 5	;@76EB8
	mov	word ptr [bp-2], 0FFFFh	;@76EBE
@@2:	push	word ptr [bp-0Eh]	;@76EC3
	mov	ax, 1	;@76EC6
	push	ax	;@76EC9
	call	far ptr PM_0C344	;@76ECA
	mov	word ptr [bp-4], dx	;@76ECF
	mov	word ptr [bp-6], ax	;@76ED2
	mov	es, word ptr ds:[83A2h]	;@76ED5
	mov	bx, word ptr es:[di+2]	;@76ED9
	mov	al, byte ptr [bx+9EAh]	;@76EDD
	mov	ah, 0	;@76EE1
	test	ax, 20h	;@76EE3
	jne	@@4	;@76EE6
	mov	ax, word ptr [bp-0Ah]	;@76EE8
	add	ax, word ptr [bp-0Ch]	;@76EEB
	mov	dx, 10h	;@76EEE
	sub	dx, ax	;@76EF1
	mov	si, dx	;@76EF3
	or	si, si	;@76EF5
	je	@@3	;@76EF7
	push	word ptr [bp-6]	;@76EF9
	mov	ax, 45h	;@76EFC
	push	ax	;@76EFF
	push	si	;@76F00
	nop	;@76F01
	push	cs	;@76F02
	call	NEW_SHIFT_NODE_O177	;@76F03
	mov	word ptr [bp-6], ax	;@76F06
@@3:	mov	ax, 10h	;@76F09
	sub	ax, word ptr [bp-0Ch]	;@76F0C
	mov	si, ax	;@76F0F
	or	si, si	;@76F11
	je	@@6	;@76F13
	push	word ptr [bp-6]	;@76F15
	mov	ax, 49h	;@76F18
	push	ax	;@76F1B
	push	si	;@76F1C
	nop	;@76F1D
	push	cs	;@76F1E
	call	NEW_SHIFT_NODE_O177	;@76F1F
	mov	word ptr [bp-6], ax	;@76F22
	jmp	short @@6	;@76F25
@@4:	mov	ax, 1	;@76F27
	mov	cl, byte ptr [bp-0Ch]	;@76F2A
	shl	ax, cl	;@76F2D
	dec	ax	;@76F2F
	mov	si, ax	;@76F30
	cmp	word ptr [bp-0Ah], 0	;@76F32
	je	@@5	;@76F36
	push	word ptr [bp-6]	;@76F38
	mov	ax, 47h	;@76F3B
	push	ax	;@76F3E
	push	word ptr [bp-0Ah]	;@76F3F
	nop	;@76F42
	push	cs	;@76F43
	call	NEW_SHIFT_NODE_O177	;@76F44
	mov	word ptr [bp-6], ax	;@76F47
@@5:	mov	ax, 0Ah	;@76F4A
	push	ax	;@76F4D
	mov	ax, si	;@76F4E
	and	ax, word ptr [bp-2]	;@76F50
	cwd	;@76F53
	push	dx	;@76F54
	push	ax	;@76F55
	call	far ptr PM_0C2E0_498	;@76F56
	mov	word ptr [bp-8], ax	;@76F5B
	mov	ax, 4Bh	;@76F5E
	push	ax	;@76F61
	mov	al, 0	;@76F62
	push	ax	;@76F64
	push	word ptr [bp-6]	;@76F65
	push	word ptr [bp-8]	;@76F68
	call	far ptr PM_0C2EA_498	;@76F6B
	mov	word ptr [bp-6], ax	;@76F70
@@6:	mov	dx, word ptr [bp-4]	;@76F73
	mov	ax, word ptr [bp-6]	;@76F76
	pop	di	;@76F79
	pop	si	;@76F7A
	mov	sp, bp	;@76F7B
	pop	bp	;@76F7D
	retf	2	;@76F7E
GENERATE_BITFIELD_STORE_O177:	push	bp	;@76F81
	mov	bp, sp	;@76F82
	sub	sp, 1Ch	;@76F84
	push	si	;@76F87
	push	di	;@76F88
	mov	di, word ptr [bp+0Ah]	;@76F89
	mov	si, word ptr [bp+8]	;@76F8C
	mov	es, word ptr ds:[83A2h]	;@76F8F
	mov	al, byte ptr es:[di+0Dh]	;@76F93
	cbw	;@76F97
	mov	word ptr [bp-16h], ax	;@76F98
	mov	al, byte ptr es:[di+0Ch]	;@76F9B
	cbw	;@76F9F
	mov	word ptr [bp-18h], ax	;@76FA0
	mov	ax, 1	;@76FA3
	mov	cl, byte ptr [bp-18h]	;@76FA6
	shl	ax, cl	;@76FA9
	dec	ax	;@76FAB
	mov	word ptr [bp-1Ah], ax	;@76FAC
	mov	cl, byte ptr [bp-16h]	;@76FAF
	shl	ax, cl	;@76FB2
	not	ax	;@76FB4
	mov	word ptr [bp-1Ch], ax	;@76FB6
	mov	ax, word ptr [bp-16h]	;@76FB9
	add	ax, word ptr [bp-18h]	;@76FBC
	cmp	ax, 8	;@76FBF
	jg	@@1	;@76FC2
	mov	bx, word ptr es:[di+0Ah]	;@76FC4
	mov	word ptr es:[bx+2], 1	;@76FC8
	mov	word ptr [bp-10h], 9	;@76FCE
	mov	word ptr [bp-12h], 4Ch	;@76FD3
	mov	word ptr [bp-14h], 4Ah	;@76FD8
	and	word ptr [bp-1Ch], 0FFh	;@76FDD
	and	word ptr [bp-1Ah], 0FFh	;@76FE2
	jmp	short @@2	;@76FE7
@@1:	mov	word ptr [bp-10h], 0Ah	;@76FE9
	mov	word ptr [bp-12h], 4Dh	;@76FEE
	mov	word ptr [bp-14h], 4Bh	;@76FF3
@@2:	cmp	word ptr [bp-18h], 1	;@76FF8
	je	@@3	;@76FFC
	jmp	@@7	;@76FFE
@@3:	mov	es, word ptr ds:[83A2h]	;@77001
	cmp	word ptr es:[si], 2	;@77005
	je	@@4	;@77009
	jmp	@@7	;@7700B
@@4:	push	word ptr es:[di+0Ah]	;@7700E
	mov	ax, 1	;@77012
	push	ax	;@77015
	call	far ptr PM_0C344	;@77016
	mov	word ptr [bp-6], dx	;@7701B
	mov	word ptr [bp-8], ax	;@7701E
	mov	es, word ptr ds:[83A2h]	;@77021
	db	26h, 81h, 64h, 0Ah, 1, 0	; and word ptr es:[si+0Ah], 1	;@77025
	db	26h, 81h, 64h, 0Ch, 0, 0	; and word ptr es:[si+0Ch], 0	;@7702B
	mov	ax, word ptr es:[si+0Ah]	;@77031
	or	ax, word ptr es:[si+0Ch]	;@77035
	je	@@5	;@77039
	push	word ptr [bp-10h]	;@7703B
	mov	ax, 1	;@7703E
	mov	cl, byte ptr [bp-16h]	;@77041
	shl	ax, cl	;@77044
	cwd	;@77046
	push	dx	;@77047
	push	ax	;@77048
	call	far ptr PM_0C2E0_498	;@77049
	mov	word ptr [bp-0Eh], ax	;@7704E
	push	word ptr [bp-12h]	;@77051
	jmp	short @@6	;@77054
@@5:	push	word ptr [bp-10h]	;@77056
	mov	ax, word ptr [bp-1Ch]	;@77059
	cwd	;@7705C
	push	dx	;@7705D
	push	ax	;@7705E
	call	far ptr PM_0C2E0_498	;@7705F
	mov	word ptr [bp-0Eh], ax	;@77064
	push	word ptr [bp-14h]	;@77067
@@6:	mov	al, 2	;@7706A
	push	ax	;@7706C
	push	word ptr [bp-8]	;@7706D
	push	word ptr [bp-0Eh]	;@77070
	call	far ptr PM_0C2EA_498	;@77073
	mov	word ptr [bp-8], ax	;@77078
	mov	ax, 0Ah	;@7707B
	push	ax	;@7707E
	mov	es, word ptr ds:[83A2h]	;@7707F
	push	word ptr es:[si+0Ch]	;@77083
	push	word ptr es:[si+0Ah]	;@77087
	call	far ptr PM_0C2E0_498	;@7708B
	mov	word ptr [bp-0Ch], ax	;@77090
	jmp	@@12	;@77093
@@7:	mov	es, word ptr ds:[83A2h]	;@77096
	cmp	word ptr es:[si], 2	;@7709A
	je	@@8	;@7709E
	push	si	;@770A0
	mov	ax, 1	;@770A1
	push	ax	;@770A4
	call	far ptr PM_0C344	;@770A5
	mov	word ptr [bp-2], dx	;@770AA
	mov	word ptr [bp-4], ax	;@770AD
	mov	ax, 4Bh	;@770B0
	push	ax	;@770B3
	mov	al, 0	;@770B4
	push	ax	;@770B6
	push	word ptr [bp-4]	;@770B7
	mov	ax, 0Ah	;@770BA
	push	ax	;@770BD
	mov	ax, word ptr [bp-1Ah]	;@770BE
	cwd	;@770C1
	push	dx	;@770C2
	push	ax	;@770C3
	call	far ptr PM_0C2E0_498	;@770C4
	push	ax	;@770C9
	call	far ptr PM_0C2EA_498	;@770CA
	mov	word ptr [bp-4], ax	;@770CF
@@8:	mov	es, word ptr ds:[83A2h]	;@770D2
	push	word ptr es:[di+0Ah]	;@770D6
	mov	ax, 1	;@770DA
	push	ax	;@770DD
	call	far ptr PM_0C344	;@770DE
	mov	word ptr [bp-6], dx	;@770E3
	mov	word ptr [bp-8], ax	;@770E6
	push	word ptr [bp-10h]	;@770E9
	mov	ax, word ptr [bp-1Ch]	;@770EC
	cwd	;@770EF
	push	dx	;@770F0
	push	ax	;@770F1
	call	far ptr PM_0C2E0_498	;@770F2
	mov	word ptr [bp-0Eh], ax	;@770F7
	push	word ptr [bp-14h]	;@770FA
	mov	al, 2	;@770FD
	push	ax	;@770FF
	push	word ptr [bp-8]	;@77100
	push	word ptr [bp-0Eh]	;@77103
	call	far ptr PM_0C2EA_498	;@77106
	mov	ax, word ptr [bp-16h]	;@7710B
	mov	word ptr [bp-1Ch], ax	;@7710E
	mov	es, word ptr ds:[83A2h]	;@77111
	cmp	word ptr es:[si], 2	;@77115
	jne	@@10	;@77119
	mov	ax, word ptr [bp-1Ah]	;@7711B
	cwd	;@7711E
	and	word ptr es:[si+0Ah], ax	;@7711F
	and	word ptr es:[si+0Ch], dx	;@77123
	mov	ax, word ptr es:[si+0Ah]	;@77127
	mov	cl, byte ptr [bp-1Ch]	;@7712B
	shl	ax, cl	;@7712E
	mov	word ptr [bp-1Ch], ax	;@77130
	cmp	word ptr [bp-1Ch], 0	;@77133
	je	@@9	;@77137
	push	word ptr [bp-10h]	;@77139
	cwd	;@7713C
	push	dx	;@7713D
	push	ax	;@7713E
	call	far ptr PM_0C2E0_498	;@7713F
	mov	word ptr [bp-4], ax	;@77144
	push	word ptr [bp-12h]	;@77147
	mov	al, 2	;@7714A
	push	ax	;@7714C
	push	word ptr [bp-8]	;@7714D
	push	word ptr [bp-4]	;@77150
	call	far ptr PM_0C2EA_498	;@77153
@@9:	cmp	word ptr [bp+6], 0	;@77158
	je	@@12	;@7715C
	mov	ax, 0Ah	;@7715E
	push	ax	;@77161
	mov	es, word ptr ds:[83A2h]	;@77162
	push	word ptr es:[si+0Ch]	;@77166
	push	word ptr es:[si+0Ah]	;@7716A
	call	far ptr PM_0C2E0_498	;@7716E
	mov	word ptr [bp-0Ch], ax	;@77173
	jmp	short @@12	;@77176
@@10:	cmp	word ptr [bp+6], 0	;@77178
	je	@@11	;@7717C
	mov	ax, 98h	;@7717E
	push	ax	;@77181
	mov	al, 0	;@77182
	push	ax	;@77184
	push	word ptr [bp-4]	;@77185
	xor	ax, ax	;@77188
	push	ax	;@7718A
	call	far ptr PM_0C2EA_498	;@7718B
	mov	word ptr [bp-0Ch], ax	;@77190
@@11:	push	word ptr [bp-4]	;@77193
	mov	ax, 45h	;@77196
	push	ax	;@77199
	push	word ptr [bp-1Ch]	;@7719A
	nop	;@7719D
	push	cs	;@7719E
	call	NEW_SHIFT_NODE_O177	;@7719F
	mov	word ptr [bp-4], ax	;@771A2
	push	word ptr [bp-12h]	;@771A5
	mov	al, 2	;@771A8
	push	ax	;@771AA
	push	word ptr [bp-8]	;@771AB
	push	word ptr [bp-4]	;@771AE
	call	far ptr PM_0C2EA_498	;@771B1
@@12:	mov	word ptr [bp-0Ah], 0	;@771B6
	mov	dx, word ptr [bp-0Ah]	;@771BB
	mov	ax, word ptr [bp-0Ch]	;@771BE
	pop	di	;@771C1
	pop	si	;@771C2
	mov	sp, bp	;@771C3
	pop	bp	;@771C5
	retf	6	;@771C6
GENERATE_BITFIELD_OP_ASSIGN_O177:	push	bp	;@771C9
	mov	bp, sp	;@771CA
	push	word ptr [bp+8]	;@771CC
	call	dword ptr ds:[8348h]	;@771CF
	push	ax	;@771D3
	push	word ptr [bp+6]	;@771D4
	call	far ptr PM_0C344	;@771D7
	pop	bp	;@771DC
	retf	4	;@771DD
GENERATE_BITFIELD_INC_DEC_O177:	push	bp	;@771E0
	mov	bp, sp	;@771E1
	sub	sp, 14h	;@771E3
	push	si	;@771E6
	push	di	;@771E7
	mov	si, word ptr [bp+8]	;@771E8
	mov	es, word ptr ds:[83A2h]	;@771EB
	mov	di, word ptr es:[si+0Ah]	;@771EF
	mov	ax, word ptr es:[di+0Ah]	;@771F3
	mov	word ptr [bp-14h], ax	;@771F7
	push	word ptr [bp-14h]	;@771FA
	call	dword ptr ds:[8304h]	;@771FD
	or	ax, ax	;@77201
	je	@@3	;@77203
	mov	es, word ptr ds:[83A2h]	;@77205
	cmp	word ptr es:[si], 13h	;@77209
	je	@@1	;@7720D
	cmp	word ptr es:[si], 14h	;@7720F
	jne	@@2	;@77213
@@1:	push	si	;@77215
	call	dword ptr ds:[8348h]	;@77216
	push	ax	;@7721A
	push	word ptr [bp+6]	;@7721B
	call	far ptr PM_0C344	;@7721E
	jmp	@@13	;@77223
@@2:	push	si	;@77226
	call	dword ptr ds:[834Ch]	;@77227
	push	ax	;@7722B
	push	word ptr [bp+6]	;@7722C
	call	far ptr PM_0C344	;@7722F
	jmp	@@13	;@77234
@@3:	mov	es, word ptr ds:[83A2h]	;@77237
	mov	cl, byte ptr es:[di+0Dh]	;@7723B
	mov	ax, 1	;@7723F
	shl	ax, cl	;@77242
	mov	word ptr [bp-2], ax	;@77244
	push	word ptr [bp-14h]	;@77247
	mov	ax, 1	;@7724A
	push	ax	;@7724D
	call	far ptr PM_0C344	;@7724E
	mov	word ptr [bp-6], dx	;@77253
	mov	word ptr [bp-8], ax	;@77256
	mov	es, word ptr ds:[83A2h]	;@77259
	mov	cl, byte ptr es:[di+0Ch]	;@7725D
	mov	ax, 1	;@77261
	shl	ax, cl	;@77264
	dec	ax	;@77266
	mov	cl, byte ptr es:[di+0Dh]	;@77267
	shl	ax, cl	;@7726B
	mov	word ptr [bp-12h], ax	;@7726D
	xor	ax, ax	;@77270
	mov	word ptr [bp-0Ah], ax	;@77272
	mov	word ptr [bp-0Eh], ax	;@77275
	mov	ax, 98h	;@77278
	push	ax	;@7727B
	mov	al, 0	;@7727C
	push	ax	;@7727E
	push	word ptr [bp-8]	;@7727F
	xor	ax, ax	;@77282
	push	ax	;@77284
	call	far ptr PM_0C2EA_498	;@77285
	mov	word ptr [bp-10h], ax	;@7728A
	cmp	word ptr [bp+6], 0	;@7728D
	je	@@4	;@77291
	mov	es, word ptr ds:[83A2h]	;@77293
	cmp	word ptr es:[si], 14h	;@77297
	jle	@@4	;@7729B
	mov	ax, 98h	;@7729D
	push	ax	;@772A0
	mov	al, 0	;@772A1
	push	ax	;@772A3
	push	word ptr [bp-10h]	;@772A4
	xor	ax, ax	;@772A7
	push	ax	;@772A9
	call	far ptr PM_0C2EA_498	;@772AA
	mov	word ptr [bp-0Ch], ax	;@772AF
@@4:	mov	es, word ptr ds:[83A2h]	;@772B2
	cmp	word ptr es:[si], 23h	;@772B6
	je	@@5	;@772BA
	cmp	word ptr es:[si], 13h	;@772BC
	jne	@@6	;@772C0
@@5:	mov	word ptr [bp-4], 1Fh	;@772C2
	jmp	short @@7	;@772C7
@@6:	mov	word ptr [bp-4], 28h	;@772C9
@@7:	push	word ptr [bp-4]	;@772CE
	mov	al, 0	;@772D1
	push	ax	;@772D3
	push	word ptr [bp-10h]	;@772D4
	mov	ax, 0Ah	;@772D7
	push	ax	;@772DA
	mov	ax, word ptr [bp-2]	;@772DB
	cwd	;@772DE
	push	dx	;@772DF
	push	ax	;@772E0
	call	far ptr PM_0C2E0_498	;@772E1
	push	ax	;@772E6
	call	far ptr PM_0C2EA_498	;@772E7
	mov	word ptr [bp-10h], ax	;@772EC
	mov	ax, 4Bh	;@772EF
	push	ax	;@772F2
	mov	al, 0	;@772F3
	push	ax	;@772F5
	push	word ptr [bp-10h]	;@772F6
	mov	ax, 0Ah	;@772F9
	push	ax	;@772FC
	xor	ax, ax	;@772FD
	push	ax	;@772FF
	push	word ptr [bp-12h]	;@77300
	call	far ptr PM_0C2E0_498	;@77303
	push	ax	;@77308
	call	far ptr PM_0C2EA_498	;@77309
	mov	word ptr [bp-10h], ax	;@7730E
	push	word ptr [bp-14h]	;@77311
	mov	ax, 1	;@77314
	push	ax	;@77317
	call	far ptr PM_0C344	;@77318
	mov	word ptr [bp-6], dx	;@7731D
	mov	word ptr [bp-8], ax	;@77320
	mov	ax, 4Bh	;@77323
	push	ax	;@77326
	mov	al, 2	;@77327
	push	ax	;@77329
	push	word ptr [bp-8]	;@7732A
	mov	ax, 0Ah	;@7732D
	push	ax	;@77330
	mov	ax, word ptr [bp-12h]	;@77331
	not	ax	;@77334
	xor	dx, dx	;@77336
	push	dx	;@77338
	push	ax	;@77339
	call	far ptr PM_0C2E0_498	;@7733A
	push	ax	;@7733F
	call	far ptr PM_0C2EA_498	;@77340
	push	word ptr [bp-14h]	;@77345
	mov	ax, 1	;@77348
	push	ax	;@7734B
	call	far ptr PM_0C344	;@7734C
	mov	word ptr [bp-6], dx	;@77351
	mov	word ptr [bp-8], ax	;@77354
	mov	ax, 4Dh	;@77357
	push	ax	;@7735A
	mov	al, 2	;@7735B
	push	ax	;@7735D
	push	word ptr [bp-8]	;@7735E
	push	word ptr [bp-10h]	;@77361
	call	far ptr PM_0C2EA_498	;@77364
	cmp	word ptr [bp+6], 0	;@77369
	jne	@@8	;@7736D
	jmp	@@12	;@7736F
@@8:	mov	es, word ptr ds:[83A2h]	;@77372
	cmp	word ptr es:[si], 14h	;@77376
	jg	@@9	;@7737A
	mov	ax, word ptr [bp-10h]	;@7737C
	mov	word ptr [bp-0Ch], ax	;@7737F
@@9:	mov	es, word ptr ds:[83A2h]	;@77382
	mov	bx, word ptr es:[di+2]	;@77386
	test	byte ptr [bx+9EAh], 20h	;@7738A
	je	@@10	;@7738F
	mov	cl, byte ptr es:[di+0Ch]	;@77391
	mov	ax, 1	;@77395
	shl	ax, cl	;@77398
	dec	ax	;@7739A
	mov	word ptr [bp-2], ax	;@7739B
	push	word ptr [bp-0Ch]	;@7739E
	mov	ax, 47h	;@773A1
	push	ax	;@773A4
	mov	al, byte ptr es:[di+0Dh]	;@773A5
	cbw	;@773A9
	push	ax	;@773AA
	nop	;@773AB
	push	cs	;@773AC
	call	NEW_SHIFT_NODE_O177	;@773AD
	mov	word ptr [bp-0Ch], ax	;@773B0
	mov	ax, 4Bh	;@773B3
	push	ax	;@773B6
	mov	al, 0	;@773B7
	push	ax	;@773B9
	push	word ptr [bp-0Ch]	;@773BA
	mov	ax, 0Ah	;@773BD
	push	ax	;@773C0
	mov	ax, word ptr [bp-2]	;@773C1
	cwd	;@773C4
	push	dx	;@773C5
	push	ax	;@773C6
	call	far ptr PM_0C2E0_498	;@773C7
	push	ax	;@773CC
	call	far ptr PM_0C2EA_498	;@773CD
	jmp	short @@11	;@773D2
@@10:	mov	es, word ptr ds:[83A2h]	;@773D4
	mov	al, byte ptr es:[di+0Dh]	;@773D8
	cbw	;@773DC
	push	ax	;@773DD
	mov	al, byte ptr es:[di+0Ch]	;@773DE
	cbw	;@773E2
	pop	dx	;@773E3
	add	dx, ax	;@773E4
	mov	ax, 10h	;@773E6
	sub	ax, dx	;@773E9
	mov	word ptr [bp-2], ax	;@773EB
	push	word ptr [bp-0Ch]	;@773EE
	mov	ax, 45h	;@773F1
	push	ax	;@773F4
	push	word ptr [bp-2]	;@773F5
	nop	;@773F8
	push	cs	;@773F9
	call	NEW_SHIFT_NODE_O177	;@773FA
	mov	word ptr [bp-0Ch], ax	;@773FD
	mov	es, word ptr ds:[83A2h]	;@77400
	mov	al, byte ptr es:[di+0Ch]	;@77404
	cbw	;@77408
	mov	dx, 10h	;@77409
	sub	dx, ax	;@7740C
	mov	word ptr [bp-2], dx	;@7740E
	push	word ptr [bp-0Ch]	;@77411
	mov	ax, 49h	;@77414
	push	ax	;@77417
	push	word ptr [bp-2]	;@77418
	nop	;@7741B
	push	cs	;@7741C
	call	NEW_SHIFT_NODE_O177	;@7741D
@@11:	mov	word ptr [bp-0Ch], ax	;@77420
@@12:	mov	dx, word ptr [bp-0Ah]	;@77423
	mov	ax, word ptr [bp-0Ch]	;@77426
@@13:	pop	di	;@77429
	pop	si	;@7742A
	mov	sp, bp	;@7742B
	pop	bp	;@7742D
	retf	4	;@7742E
NEW_SHIFT_NODE_O177:	push	bp	;@77431
	mov	bp, sp	;@77432
	push	si	;@77434
	push	di	;@77435
	mov	si, word ptr [bp+0Ah]	;@77436
	mov	di, word ptr [bp+6]	;@77439
	or	di, di	;@7743C
	jne	@@1	;@7743E
	mov	ax, si	;@77440
	jmp	short @@2	;@77442
@@1:	push	word ptr [bp+8]	;@77444
	mov	al, 0	;@77447
	push	ax	;@77449
	push	si	;@7744A
	mov	ax, 9	;@7744B
	push	ax	;@7744E
	mov	ax, di	;@7744F
	cwd	;@77451
	push	dx	;@77452
	push	ax	;@77453
	call	far ptr PM_0C2E0_498	;@77454
	push	ax	;@77459
	call	far ptr PM_0C2EA_498	;@7745A
@@2:	pop	di	;@7745F
	pop	si	;@77460
	pop	bp	;@77461
	retf	6	;@77462
O177	ends

G77465	segment byte public 'CODE'
	db	0E1h, 3, 0C2h, 3, 0B1h, 3, 6Ah, 3, 44h, 3, 1Eh, 3, 1, 3, 0E6h	;@77465
	db	2, 0D2h, 2, 99h, 2, 85h, 2, 71h, 2, 5Dh, 2, 57h, 2, 38h, 2, 1Eh
	db	2, 6, 2, 0F2h, 1, 0DCh, 1, 0A9h, 1, 0FEh, 0, 0E9h, 0, 5Dh, 0, 0EDh
	db	5, 0E7h, 5, 60h, 5, 5Ah, 5, 0F7h, 4, 0DFh, 4, 0D3h, 4, 0CDh, 4
	db	0ABh, 4, 9Ch, 4, 96h, 4, 7Ah, 4, 74h, 4, 3Dh, 4, 18h, 4, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G77465	ends

O178	segment para public 'CODE'
	assume	cs:O178
GENERATE_CALL:	push	bp	;@774C0
	mov	bp, sp	;@774C1
	sub	sp, 0Eh	;@774C3
	push	si	;@774C6
	push	di	;@774C7
	mov	si, word ptr [bp+8]	;@774C8
	push	si	;@774CB
	push	word ptr [bp+6]	;@774CC
	call	far ptr PM_0C755_5A8	;@774CF
	mov	word ptr [bp-0Ch], dx	;@774D4
	mov	word ptr [bp-0Eh], ax	;@774D7
	cmp	word ptr [bp-0Eh], 0	;@774DA
	je	@@1	;@774DE
	jmp	@@8	;@774E0
@@1:	mov	es, word ptr ds:[83A2h]	;@774E3
	mov	bx, word ptr es:[si+0Ah]	;@774E7
	push	word ptr es:[bx+8]	;@774EB
	call	dword ptr ds:[8318h]	;@774EF
	mov	word ptr [bp-2], ax	;@774F3
	mov	es, word ptr ds:[83A2h]	;@774F6
	mov	bx, word ptr es:[si+0Ah]	;@774FA
	push	word ptr es:[bx+8]	;@774FE
	call	dword ptr ds:[82ECh]	;@77502
	mov	word ptr ds:[8AD6h], ax	;@77506
	xor	ax, ax	;@77509
	mov	word ptr [bp-6], ax	;@7750B
	mov	word ptr [bp-4], ax	;@7750E
	mov	es, word ptr ds:[83A2h]	;@77511
	mov	ax, word ptr es:[si+0Ch]	;@77515
	mov	word ptr [bp-8], ax	;@77519
	xor	di, di	;@7751C
	mov	ax, 6	;@7751E
	push	ax	;@77521
	xor	ax, ax	;@77522
	mov	dx, 1055h	;@77524
	push	ax	;@77527
	push	dx	;@77528
	call	far ptr PM_0C2E0_498	;@77529
	mov	es, word ptr ds:[83A2h]	;@7752E
	cmp	word ptr es:[si+0Ch], 0	;@77532
	je	@@5	;@77537
	cmp	word ptr [bp-2], 1	;@77539
	je	@@4	;@7753D
	push	word ptr [bp-8]	;@7753F
	call	SPLIT_ARG_LIST_BY_COUNT	;@77542
	mov	di, ax	;@77545
	cmp	word ptr ds:[8AD6h], 0	;@77547
	jge	@@3	;@7754C
	mov	es, word ptr ds:[83A2h]	;@7754E
	cmp	word ptr es:[di], 2Bh	;@77552
	jne	@@2	;@77556
	mov	word ptr [bp-0Ah], di	;@77558
	mov	bx, word ptr [bp-0Ah]	;@7755B
	mov	di, word ptr es:[bx+0Ah]	;@7755E
	mov	word ptr es:[bx+0Ah], 0	;@77562
	jmp	short @@4	;@77568
@@2:	xor	di, di	;@7756A
	jmp	short @@4	;@7756C
@@3:	mov	word ptr [bp-8], 0	;@7756E
@@4:	push	word ptr [bp-8]	;@77573
	call	PUSH_ARGUMENT_LIST	;@77576
	add	word ptr [bp-6], ax	;@77579
	push	di	;@7757C
	call	PUSH_ARGUMENT_CHAIN	;@7757D
	add	word ptr [bp-4], ax	;@77580
@@5:	mov	es, word ptr ds:[83A2h]	;@77583
	push	word ptr es:[si+0Ah]	;@77587
	call	EMIT_CALL_INSTRUCTION	;@7758B
	mov	word ptr [bp-0Eh], ax	;@7758E
	mov	word ptr [bp-0Ch], 0	;@77591
	mov	es, word ptr ds:[83A2h]	;@77596
	mov	bx, word ptr es:[si+2]	;@7759A
	sub	bx, 7	;@7759E
	cmp	bx, 9	;@775A1
	ja	@@6	;@775A4
	shl	bx, 1	;@775A6
	jmp	word ptr cs:[bx+14Ch]	;@775A8
	mov	ax, 0C3h	;@775AD
	push	ax	;@775B0
	xor	ax, ax	;@775B1
	xor	dx, dx	;@775B3
	push	ax	;@775B5
	push	dx	;@775B6
	call	far ptr PM_0C2E0_498	;@775B7
	mov	word ptr [bp-0Ch], ax	;@775BC
	jmp	short @@6	;@775BF
	mov	ax, 0B3h	;@775C1
	push	ax	;@775C4
	mov	al, 0	;@775C5
	push	ax	;@775C7
	xor	ax, ax	;@775C8
	push	ax	;@775CA
	push	ax	;@775CB
	call	far ptr PM_0C2EA_498	;@775CC
	mov	word ptr [bp-0Eh], ax	;@775D1
@@6:	cmp	word ptr [bp-4], 0	;@775D4
	je	@@7	;@775D8
	mov	ax, 0AEh	;@775DA
	push	ax	;@775DD
	mov	ax, word ptr [bp-4]	;@775DE
	cwd	;@775E1
	push	dx	;@775E2
	push	ax	;@775E3
	call	far ptr PM_0C2E0_498	;@775E4
@@7:	cmp	word ptr [bp-6], 0	;@775E9
	je	@@8	;@775ED
	mov	ax, 0ADh	;@775EF
	push	ax	;@775F2
	mov	ax, word ptr [bp-6]	;@775F3
	cwd	;@775F6
	push	dx	;@775F7
	push	ax	;@775F8
	call	far ptr PM_0C2E0_498	;@775F9
@@8:	mov	dx, word ptr [bp-0Ch]	;@775FE
	mov	ax, word ptr [bp-0Eh]	;@77601
	pop	di	;@77604
	pop	si	;@77605
	mov	sp, bp	;@77606
	pop	bp	;@77608
	retf	4	;@77609
	db	0EDh, 0, 0EDh, 0, 1, 1, 1, 1, 1, 1, 14h, 1, 14h, 1, 14h, 1, 0EDh	;@7760C
	db	0, 0EDh, 0
SPLIT_ARG_LIST_BY_COUNT:	inc	bp	;@77620
	push	bp	;@77621
	mov	bp, sp	;@77622
	dec	sp	;@77624
	dec	sp	;@77625
	push	si	;@77626
	mov	si, word ptr [bp+4]	;@77627
	mov	es, word ptr ds:[83A2h]	;@7762A
	cmp	word ptr es:[si], 2Bh	;@7762E
	jne	@@2	;@77632
	push	word ptr es:[si+0Ah]	;@77634
	call	SPLIT_ARG_LIST_BY_COUNT	;@77638
	mov	word ptr [bp-2], ax	;@7763B
	cmp	word ptr ds:[8AD6h], 0	;@7763E
	jl	@@1	;@77643
	jmp	short @@2	;@77645
@@1:	mov	ax, word ptr [bp-2]	;@77647
	jmp	short @@3	;@7764A
@@2:	dec	word ptr ds:[8AD6h]	;@7764C
	mov	ax, si	;@77650
@@3:	pop	si	;@77652
	mov	sp, bp	;@77653
	pop	bp	;@77655
	dec	bp	;@77656
	ret	2	;@77657
PUSH_ARGUMENT_LIST:	inc	bp	;@7765A
	push	bp	;@7765B
	mov	bp, sp	;@7765C
	push	si	;@7765E
	push	di	;@7765F
	mov	si, word ptr [bp+4]	;@77660
	or	si, si	;@77663
	jne	@@1	;@77665
	xor	ax, ax	;@77667
	jmp	short @@4	;@77669
@@1:	mov	es, word ptr ds:[83A2h]	;@7766B
	cmp	word ptr es:[si], 2Bh	;@7766F
	jne	@@2	;@77673
	push	word ptr es:[si+0Ch]	;@77675
	call	PUSH_ARGUMENT_LIST	;@77679
	mov	di, ax	;@7767C
	mov	es, word ptr ds:[83A2h]	;@7767E
	push	word ptr es:[si+0Ah]	;@77682
	call	PUSH_ARGUMENT_LIST	;@77686
	add	di, ax	;@77689
	jmp	short @@3	;@7768B
@@2:	push	si	;@7768D
	call	ARGUMENT_STACK_SIZE	;@7768E
	mov	di, ax	;@77691
	push	si	;@77693
	call	PUSH_ARGUMENT	;@77694
	test	di, 1	;@77697
	je	@@3	;@7769B
	inc	di	;@7769D
@@3:	mov	ax, di	;@7769E
@@4:	pop	di	;@776A0
	pop	si	;@776A1
	pop	bp	;@776A2
	dec	bp	;@776A3
	ret	2	;@776A4
PUSH_ARGUMENT_CHAIN:	inc	bp	;@776A7
	push	bp	;@776A8
	mov	bp, sp	;@776A9
	push	si	;@776AB
	push	di	;@776AC
	mov	si, word ptr [bp+4]	;@776AD
	or	si, si	;@776B0
	jne	@@1	;@776B2
	xor	ax, ax	;@776B4
	jmp	short @@5	;@776B6
@@1:	mov	es, word ptr ds:[83A2h]	;@776B8
	cmp	word ptr es:[si], 2Bh	;@776BC
	jne	@@2	;@776C0
	push	word ptr es:[si+0Ah]	;@776C2
	call	PUSH_ARGUMENT_CHAIN	;@776C6
	mov	di, ax	;@776C9
	mov	es, word ptr ds:[83A2h]	;@776CB
	push	word ptr es:[si+0Ch]	;@776CF
	call	PUSH_ARGUMENT_CHAIN	;@776D3
	add	di, ax	;@776D6
	jmp	short @@4	;@776D8
@@2:	mov	es, word ptr ds:[83A2h]	;@776DA
	cmp	byte ptr es:[si+7], 0	;@776DE
	je	@@3	;@776E3
	xor	ax, ax	;@776E5
	jmp	short @@5	;@776E7
@@3:	push	si	;@776E9
	call	ARGUMENT_STACK_SIZE	;@776EA
	mov	di, ax	;@776ED
	push	si	;@776EF
	call	PUSH_ARGUMENT	;@776F0
	test	di, 1	;@776F3
	je	@@4	;@776F7
	inc	di	;@776F9
@@4:	mov	ax, di	;@776FA
@@5:	pop	di	;@776FC
	pop	si	;@776FD
	pop	bp	;@776FE
	dec	bp	;@776FF
	ret	2	;@77700
EMIT_CALL_INSTRUCTION:	inc	bp	;@77703
	push	bp	;@77704
	mov	bp, sp	;@77705
	sub	sp, 0Ch	;@77707
	push	si	;@7770A
	push	di	;@7770B
	mov	si, word ptr [bp+4]	;@7770C
	mov	es, word ptr ds:[83A2h]	;@7770F
	push	word ptr es:[si+8]	;@77713
	call	dword ptr ds:[8318h]	;@77717
	mov	word ptr [bp-8], ax	;@7771B
	mov	es, word ptr ds:[83A2h]	;@7771E
	push	word ptr es:[si+8]	;@77722
	call	dword ptr ds:[82F0h]	;@77726
	and	ax, 1	;@7772A
	mov	word ptr [bp-0Ah], ax	;@7772D
	mov	es, word ptr ds:[83A2h]	;@77730
	cmp	word ptr es:[si], 31h	;@77734
	je	@@1	;@77738
	jmp	@@8	;@7773A
@@1:	mov	si, word ptr es:[si+0Ah]	;@7773D
	mov	ax, 5	;@77741
	push	ax	;@77744
	xor	ax, ax	;@77745
	mov	dx, 1055h	;@77747
	push	ax	;@7774A
	push	dx	;@7774B
	call	far ptr PM_0C2E0_498	;@7774C
	push	si	;@77751
	mov	ax, 1	;@77752
	push	ax	;@77755
	call	far ptr PM_0C344	;@77756
	mov	word ptr [bp-4], dx	;@7775B
	mov	word ptr [bp-6], ax	;@7775E
	cmp	word ptr [bp-8], 4	;@77761
	jne	@@2	;@77765
	mov	ax, 73h	;@77767
	push	ax	;@7776A
	mov	al, 0	;@7776B
	push	ax	;@7776D
	xor	ax, ax	;@7776E
	push	ax	;@77770
	push	ax	;@77771
	call	far ptr PM_0C2EA_498	;@77772
@@2:	mov	es, word ptr ds:[83A2h]	;@77777
	cmp	word ptr es:[si+2], 0Dh	;@7777B
	jne	@@4	;@77780
	cmp	word ptr [bp-0Ah], 0	;@77782
	je	@@3	;@77786
	mov	ax, 94h	;@77788
	push	ax	;@7778B
	mov	al, 0	;@7778C
	push	ax	;@7778E
	mov	ax, 8	;@7778F
	push	ax	;@77792
	mov	al, 0	;@77793
	push	ax	;@77795
	mov	ax, 0Eh	;@77796
	push	ax	;@77799
	xor	ax, ax	;@7779A
	push	ax	;@7779C
	call	far ptr PM_0C2EA_498	;@7779D
	push	ax	;@777A2
	xor	ax, ax	;@777A3
	push	ax	;@777A5
	call	far ptr PM_0C2EA_498	;@777A6
@@3:	mov	ax, 75h	;@777AB
	push	ax	;@777AE
	mov	al, 0	;@777AF
	push	ax	;@777B1
	push	word ptr [bp-6]	;@777B2
	xor	ax, ax	;@777B5
	push	ax	;@777B7
	call	far ptr PM_0C2EA_498	;@777B8
	jmp	@@12	;@777BD
@@4:	cmp	word ptr [bp-0Ah], 0	;@777C0
	jne	@@5	;@777C4
	mov	ax, 75h	;@777C6
	push	ax	;@777C9
	mov	al, 0	;@777CA
	push	ax	;@777CC
	push	word ptr [bp-6]	;@777CD
	xor	ax, ax	;@777D0
	push	ax	;@777D2
	call	far ptr PM_0C2EA_498	;@777D3
	jmp	@@12	;@777D8
@@5:	mov	ax, word ptr [bp-6]	;@777DB
	shl	ax, 1	;@777DE
	shl	ax, 1	;@777E0
	mov	di, ax	;@777E2
	mov	es, word ptr ds:[889Ch]	;@777E4
	cmp	byte ptr es:[di], 10h	;@777E8
	je	@@6	;@777EC
	cmp	byte ptr es:[di], 11h	;@777EE
	jne	@@7	;@777F2
@@6:	mov	es, word ptr ds:[88B4h]	;@777F4
	mov	ax, word ptr es:[di]	;@777F8
	mov	word ptr [bp-0Ch], ax	;@777FB
	mov	bx, word ptr [bp-0Ch]	;@777FE
	mov	es, word ptr ds:[888Ah]	;@77801
	or	byte ptr es:[bx+0Eh], 4	;@77805
@@7:	mov	ax, 76h	;@7780A
	push	ax	;@7780D
	mov	al, 0	;@7780E
	push	ax	;@77810
	push	word ptr [bp-6]	;@77811
	push	word ptr [bp-4]	;@77814
	call	far ptr PM_0C2EA_498	;@77817
	mov	word ptr [bp-2], ax	;@7781C
	jmp	short @@13	;@7781F
@@8:	cmp	word ptr [bp-8], 4	;@77821
	jne	@@9	;@77825
	mov	ax, 73h	;@77827
	push	ax	;@7782A
	mov	al, 0	;@7782B
	push	ax	;@7782D
	xor	ax, ax	;@7782E
	push	ax	;@77830
	push	ax	;@77831
	call	far ptr PM_0C2EA_498	;@77832
@@9:	cmp	word ptr [bp-0Ah], 0	;@77837
	je	@@10	;@7783B
	mov	ax, 78h	;@7783D
	jmp	short @@11	;@77840
@@10:	mov	ax, 77h	;@77842
@@11:	push	ax	;@77845
	mov	es, word ptr ds:[83A2h]	;@77846
	push	word ptr es:[si+0Ah]	;@7784A
	mov	ax, 1055h	;@7784E
	push	ax	;@77851
	mov	al, byte ptr es:[si+4]	;@77852
	push	ax	;@77856
	call	far ptr PM_0C2F4_498	;@77857
@@12:	mov	word ptr [bp-2], ax	;@7785C
@@13:	mov	ax, word ptr [bp-2]	;@7785F
	pop	di	;@77862
	pop	si	;@77863
	mov	sp, bp	;@77864
	pop	bp	;@77866
	dec	bp	;@77867
	ret	2	;@77868
ARGUMENT_STACK_SIZE:	inc	bp	;@7786B
	push	bp	;@7786C
	mov	bp, sp	;@7786D
	push	si	;@7786F
	mov	si, word ptr [bp+4]	;@77870
	mov	es, word ptr ds:[83A2h]	;@77873
	push	word ptr es:[si+8]	;@77877
	call	dword ptr ds:[8380h]	;@7787B
	inc	ax	;@7787F
	and	ax, 0FFFEh	;@77880
	pop	si	;@77883
	pop	bp	;@77884
	dec	bp	;@77885
	ret	2	;@77886
PUSH_ARGUMENT:	inc	bp	;@77889
	push	bp	;@7788A
	mov	bp, sp	;@7788B
	sub	sp, 6	;@7788D
	push	si	;@77890
	mov	si, word ptr [bp+4]	;@77891
	mov	es, word ptr ds:[83A2h]	;@77894
	cmp	word ptr es:[si], 32h	;@77898
	jne	@@1	;@7789C
	mov	bx, word ptr es:[si+0Ah]	;@7789E
	mov	bx, word ptr es:[bx+2]	;@778A2
	test	byte ptr [bx+9EAh], 2	;@778A6
	je	@@1	;@778AB
	db	81h, 0Eh, 0EEh, 88h, 2, 0	; or word ptr ds:[88EEh], 2	;@778AD
@@1:	db	8Eh, 6, 0A2h, 83h	; mov es, word ptr ds:[83A2h]	;@778B3
	mov	bx, word ptr es:[si+2]	;@778B7
	dec	bx	;@778BB
	cmp	bx, 13h	;@778BC
	jbe	@@2	;@778BF
	jmp	@@7	;@778C1
@@2:	shl	bx, 1	;@778C4
	jmp	word ptr cs:[bx+5ADh]	;@778C6
	mov	es, word ptr ds:[83A2h]	;@778CB
	cmp	word ptr es:[si], 32h	;@778CF
	jne	@@3	;@778D3
	push	word ptr es:[si+0Ah]	;@778D5
	call	PUSH_ADDRESS_ARGUMENT	;@778D9
	jmp	@@7	;@778DC
@@3:	mov	es, word ptr ds:[83A2h]	;@778DF
	cmp	word ptr es:[si], 2Dh	;@778E3
	jne	@@4	;@778E7
	push	word ptr es:[si+0Ah]	;@778E9
	call	PUSH_ARGUMENT	;@778ED
	mov	es, word ptr ds:[83A2h]	;@778F0
	push	word ptr es:[si+0Ch]	;@778F4
	call	PUSH_ARGUMENT	;@778F8
	jmp	@@7	;@778FB
@@4:	mov	es, word ptr ds:[83A2h]	;@778FE
	cmp	word ptr es:[si], 35h	;@77902
	jne	@@5	;@77906
	mov	bx, word ptr es:[si+0Ah]	;@77908
	cmp	word ptr es:[bx+2], 0Dh	;@7790C
	jne	@@5	;@77911
	mov	si, word ptr es:[si+0Ah]	;@77913
	push	word ptr es:[si+8]	;@77917
	call	dword ptr ds:[8320h]	;@7791B
	push	ax	;@7791F
	call	far ptr PM_0C34E	;@77920
	mov	byte ptr [bp-1], al	;@77925
	mov	ax, 94h	;@77928
	push	ax	;@7792B
	mov	al, 0	;@7792C
	push	ax	;@7792E
	mov	ax, 8	;@7792F
	push	ax	;@77932
	mov	al, 0	;@77933
	push	ax	;@77935
	mov	al, byte ptr [bp-1]	;@77936
	cbw	;@77939
	push	ax	;@7793A
	xor	ax, ax	;@7793B
	push	ax	;@7793D
	call	far ptr PM_0C2EA_498	;@7793E
	push	ax	;@77943
	xor	ax, ax	;@77944
	push	ax	;@77946
	call	far ptr PM_0C2EA_498	;@77947
	push	si	;@7794C
	mov	ax, 1	;@7794D
	push	ax	;@77950
	call	far ptr PM_0C344	;@77951
	mov	word ptr [bp-4], dx	;@77956
	mov	word ptr [bp-6], ax	;@77959
	mov	ax, 94h	;@7795C
	push	ax	;@7795F
	mov	al, 0	;@77960
	push	ax	;@77962
	push	word ptr [bp-6]	;@77963
	xor	ax, ax	;@77966
	push	ax	;@77968
	call	far ptr PM_0C2EA_498	;@77969
	jmp	@@7	;@7796E
@@5:	mov	es, word ptr ds:[83A2h]	;@77971
	cmp	word ptr es:[si], 35h	;@77975
	jne	@@6	;@77979
	mov	bx, word ptr es:[si+0Ah]	;@7797B
	cmp	word ptr es:[bx+2], 0Eh	;@7797F
	jne	@@6	;@77984
	push	word ptr es:[si+0Ah]	;@77986
	mov	ax, 1	;@7798A
	push	ax	;@7798D
	call	far ptr PM_0C344	;@7798E
	mov	word ptr [bp-4], dx	;@77993
	mov	word ptr [bp-6], ax	;@77996
	mov	ax, 94h	;@77999
	push	ax	;@7799C
	mov	al, 0	;@7799D
	push	ax	;@7799F
	push	word ptr [bp-6]	;@779A0
	xor	ax, ax	;@779A3
	push	ax	;@779A5
	call	far ptr PM_0C2EA_498	;@779A6
	mov	ax, 0Ah	;@779AB
	push	ax	;@779AE
	xor	ax, ax	;@779AF
	xor	dx, dx	;@779B1
	push	ax	;@779B3
	push	dx	;@779B4
	call	far ptr PM_0C2E0_498	;@779B5
	mov	word ptr [bp-6], ax	;@779BA
	mov	ax, 94h	;@779BD
	push	ax	;@779C0
	mov	al, 0	;@779C1
	push	ax	;@779C3
	push	word ptr [bp-6]	;@779C4
	xor	ax, ax	;@779C7
	push	ax	;@779C9
	call	far ptr PM_0C2EA_498	;@779CA
	jmp	@@7	;@779CF
@@6:	push	si	;@779D2
	mov	ax, 1	;@779D3
	push	ax	;@779D6
	call	far ptr PM_0C344	;@779D7
	mov	word ptr [bp-4], dx	;@779DC
	mov	word ptr [bp-6], ax	;@779DF
	mov	ax, 94h	;@779E2
	push	ax	;@779E5
	mov	al, 0	;@779E6
	push	ax	;@779E8
	push	word ptr [bp-4]	;@779E9
	xor	ax, ax	;@779EC
	push	ax	;@779EE
	call	far ptr PM_0C2EA_498	;@779EF
	mov	ax, 94h	;@779F4
	push	ax	;@779F7
	mov	al, 0	;@779F8
	push	ax	;@779FA
	push	word ptr [bp-6]	;@779FB
	xor	ax, ax	;@779FE
	push	ax	;@77A00
	call	far ptr PM_0C2EA_498	;@77A01
	jmp	short @@7	;@77A06
	push	si	;@77A08
	mov	ax, 1	;@77A09
	push	ax	;@77A0C
	call	far ptr PM_0C344	;@77A0D
	mov	word ptr [bp-4], dx	;@77A12
	mov	word ptr [bp-6], ax	;@77A15
	mov	ax, 94h	;@77A18
	push	ax	;@77A1B
	mov	al, 0	;@77A1C
	push	ax	;@77A1E
	push	word ptr [bp-6]	;@77A1F
	xor	ax, ax	;@77A22
	push	ax	;@77A24
	call	far ptr PM_0C2EA_498	;@77A25
	jmp	short @@7	;@77A2A
	push	si	;@77A2C
	mov	ax, 1	;@77A2D
	push	ax	;@77A30
	call	far ptr PM_0C344	;@77A31
	mov	word ptr [bp-4], dx	;@77A36
	mov	word ptr [bp-6], ax	;@77A39
	mov	ax, 93h	;@77A3C
	push	ax	;@77A3F
	mov	al, 0	;@77A40
	push	ax	;@77A42
	push	word ptr [bp-6]	;@77A43
	xor	ax, ax	;@77A46
	push	ax	;@77A48
	call	far ptr PM_0C2EA_498	;@77A49
	jmp	short @@7	;@77A4E
	push	si	;@77A50
	call	far ptr PM_0C4BD	;@77A51
	jmp	short @@7	;@77A56
	push	si	;@77A58
	call	far ptr PM_0C35D	;@77A59
	or	ax, ax	;@77A5E
	je	@@7	;@77A60
	jmp	@@1	;@77A62
@@7:	pop	si	;@77A65
	mov	sp, bp	;@77A66
	pop	bp	;@77A68
	dec	bp	;@77A69
	ret	2	;@77A6A
	db	6Ch, 5, 6Ch, 5, 48h, 5, 48h, 5, 48h, 5, 48h, 5, 3Eh, 4, 3Eh, 4	;@77A6D
	db	90h, 5, 90h, 5, 90h, 5, 0A5h, 5, 48h, 5, 48h, 5, 0Bh, 4, 0Bh, 4
	db	0A5h, 5, 0A5h, 5, 98h, 5, 98h, 5
PUSH_ADDRESS_ARGUMENT:	inc	bp	;@77A95
	push	bp	;@77A96
	mov	bp, sp	;@77A97
	push	si	;@77A99
	push	di	;@77A9A
	mov	si, word ptr [bp+4]	;@77A9B
	mov	es, word ptr ds:[83A2h]	;@77A9E
	cmp	word ptr es:[si], 1	;@77AA2
	jne	@@1	;@77AA6
	mov	ax, 0Ch	;@77AA8
	push	ax	;@77AAB
	push	word ptr es:[si+0Ah]	;@77AAC
	xor	ax, ax	;@77AB0
	push	ax	;@77AB2
	mov	al, byte ptr es:[si+4]	;@77AB3
	push	ax	;@77AB7
	call	far ptr PM_0C2F4_498	;@77AB8
	mov	di, ax	;@77ABD
	mov	ax, 94h	;@77ABF
	push	ax	;@77AC2
	mov	al, 0	;@77AC3
	push	ax	;@77AC5
	push	di	;@77AC6
	jmp	short @@3	;@77AC7
@@1:	mov	es, word ptr ds:[83A2h]	;@77AC9
	cmp	word ptr es:[si], 7	;@77ACD
	jne	@@2	;@77AD1
	mov	ax, 94h	;@77AD3
	push	ax	;@77AD6
	mov	al, 0	;@77AD7
	push	ax	;@77AD9
	mov	ax, 8	;@77ADA
	push	ax	;@77ADD
	mov	al, 0	;@77ADE
	push	ax	;@77AE0
	mov	ax, 0Fh	;@77AE1
	push	ax	;@77AE4
	xor	ax, ax	;@77AE5
	push	ax	;@77AE7
	call	far ptr PM_0C2EA_498	;@77AE8
	push	ax	;@77AED
	xor	ax, ax	;@77AEE
	push	ax	;@77AF0
	call	far ptr PM_0C2EA_498	;@77AF1
	mov	ax, 0Eh	;@77AF6
	push	ax	;@77AF9
	xor	ax, ax	;@77AFA
	xor	dx, dx	;@77AFC
	push	ax	;@77AFE
	push	dx	;@77AFF
	call	far ptr PM_0C2E0_498	;@77B00
	jmp	short @@4	;@77B05
@@2:	mov	ax, 94h	;@77B07
	push	ax	;@77B0A
	mov	al, 0	;@77B0B
	push	ax	;@77B0D
	mov	ax, 8	;@77B0E
	push	ax	;@77B11
	mov	al, 0	;@77B12
	push	ax	;@77B14
	mov	ax, 0Fh	;@77B15
	push	ax	;@77B18
	xor	ax, ax	;@77B19
	push	ax	;@77B1B
	call	far ptr PM_0C2EA_498	;@77B1C
	push	ax	;@77B21
@@3:	xor	ax, ax	;@77B22
	push	ax	;@77B24
	call	far ptr PM_0C2EA_498	;@77B25
	mov	ax, 0Dh	;@77B2A
	push	ax	;@77B2D
	mov	es, word ptr ds:[83A2h]	;@77B2E
	push	word ptr es:[si+0Ah]	;@77B32
	push	word ptr es:[si+0Ch]	;@77B36
	mov	al, byte ptr es:[si+4]	;@77B3A
	push	ax	;@77B3E
	call	far ptr PM_0C2F4_498	;@77B3F
@@4:	mov	di, ax	;@77B44
	mov	ax, 94h	;@77B46
	push	ax	;@77B49
	mov	al, 0	;@77B4A
	push	ax	;@77B4C
	push	di	;@77B4D
	xor	ax, ax	;@77B4E
	push	ax	;@77B50
	call	far ptr PM_0C2EA_498	;@77B51
	pop	di	;@77B56
	pop	si	;@77B57
	pop	bp	;@77B58
	dec	bp	;@77B59
	ret	2	;@77B5A
O178	ends

G77B5D	segment byte public 'CODE'
	db	9Ah, 3, 75h, 3, 5Ah, 3, 16h, 3, 0FBh, 2, 0E9h, 2, 0E0h, 2, 0B5h	;@77B5D
	db	2, 99h, 2, 8Fh, 2, 3Ch, 1, 27h, 1, 0Fh, 1, 0FAh, 0, 6Ch, 0, 12h
	db	0, 94h, 6, 82h, 6, 68h, 6, 5Fh, 6, 43h, 6, 34h, 6, 2Bh, 6, 0FBh
	db	5, 9Ch, 5, 94h, 5, 8Ch, 5, 74h, 5, 68h, 5, 50h, 5, 44h, 5, 32h
	db	5, 1Ah, 5, 0Dh, 5, 0F8h, 4, 0E9h, 4, 0D1h, 4, 0ACh, 4, 94h, 4
	db	8Ah, 4, 81h, 4, 63h, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0
G77B5D	ends
	end
