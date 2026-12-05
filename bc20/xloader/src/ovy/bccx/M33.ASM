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
S0120	segment at 120h
	org	4
PM_0A764	label	far
S0120	ends
S0128	segment at 128h
	org	33h
PM_0A793	label	far
S0128	ends
S0148	segment at 148h
	org	0CEh
PM_0A84E	label	far
S0148	ends
S0160	segment at 160h
	org	4
PM_0AAA4	label	far
S0160	ends
S0168	segment at 168h
	org	3
PM_0AAA3	label	far
S0168	ends
S0170	segment at 170h
	org	8
PM_0AAD8	label	far
S0170	ends
S0340	segment at 340h
	org	20h
PM_0B6F0	label	far
S0340	ends
S0350	segment at 350h
	org	66h
PM_0B746	label	far
S0350	ends
S0368	segment at 368h
	org	20h
PM_0B700_368	label	far
S0368	ends
S03A8	segment at 3A8h
	org	25h
PM_0BDA5	label	far
	org	34h
PM_0BDB4	label	far
S03A8	ends
S03E0	segment at 3E0h
	org	34h
PM_0BF94	label	far
S03E0	ends
S03F8	segment at 3F8h
	org	20h
PM_0BFB0_3F8	label	far
S03F8	ends
S0400	segment at 400h
	org	39h
PM_0C009	label	far
S0400	ends
S0418	segment at 418h
	org	2Ah
PM_0C06A	label	far
	org	34h
PM_0C074	label	far
	org	7Ah
PM_0C0BA	label	far
S0418	ends
S0490	segment at 490h
	org	34h
PM_0C2F4	label	far
	org	39h
PM_0C2F9	label	far
	org	43h
PM_0C303	label	far
	org	61h
PM_0C321	label	far
S0490	ends
S04E0	segment at 4E0h
	org	2Ah
PM_0C44A	label	far
S04E0	ends
S04E8	segment at 4E8h
	org	25h
PM_0C445_4E8	label	far
S04E8	ends

G74DFC	segment byte public 'CODE'
	db	0FEh, 3, 0B9h, 3, 0AFh, 3, 0A4h, 3, 9Bh, 3, 86h, 3, 7Dh, 3, 76h	;@74DFC
	db	3, 69h, 3, 0Ah, 3, 0, 3, 0E8h, 2, 0DEh, 2, 0D5h, 2, 0A3h, 2, 8Bh
	db	2, 0FFh, 1, 0F5h, 1, 0E8h, 1, 0BCh, 1, 0ADh, 1, 73h, 1, 3Dh, 1
	db	2Fh, 1, 22h, 1, 0E2h, 0, 53h, 0, 33h, 0, 28h, 0, 10h, 0, 0C3h
	db	4, 0B8h, 4, 89h, 4, 83h, 4, 55h, 4, 26h, 4, 19h, 4, 10h, 4, 0
	db	0, 0, 0, 0, 0, 0, 0
G74DFC	ends

O170	segment para public 'CODE'
	assume	cs:O170
ENCODE_ASM_SYMBOL_O170:	push	bp	;@74E50
	mov	bp, sp	;@74E51
	sub	sp, 0Ch	;@74E53
	push	si	;@74E56
	push	di	;@74E57
	push	ds	;@74E58
	mov	ax, 69BAh	;@74E59
	push	ax	;@74E5C
	mov	ax, 31h	;@74E5D
	push	ax	;@74E60
	call	far ptr PM_0B6F0	;@74E61
	mov	word ptr [bp-0Ch], ax	;@74E66
	push	word ptr [bp-0Ch]	;@74E69
	push	word ptr ds:[69B8h]	;@74E6C
	mov	al, 0	;@74E70
	push	ax	;@74E72
	call	far ptr PM_0C06A	;@74E73
	mov	si, ax	;@74E78
	or	si, si	;@74E7A
	jne	@@1	;@74E7C
	jmp	@@14	;@74E7E
@@1:	mov	es, word ptr ds:[65DEh]	;@74E81
	or	word ptr es:[si+6], 0C0h	;@74E85
	test	word ptr es:[si+6], 8	;@74E8B
	jne	@@2	;@74E91
	or	word ptr es:[si+6], 100h	;@74E93
@@2:	mov	byte ptr ds:[69BAh], 0	;@74E99
	push	si	;@74E9E
	mov	al, 0	;@74E9F
	push	ax	;@74EA1
	mov	es, word ptr ds:[65DEh]	;@74EA2
	mov	al, byte ptr es:[si+6]	;@74EA6
	push	ax	;@74EAA
	call	far ptr PM_0C44A	;@74EAB
	mov	word ptr [bp-0Ah], ax	;@74EB0
	mov	bx, word ptr [bp-0Ah]	;@74EB3
	mov	es, word ptr ds:[888Ah]	;@74EB6
	inc	word ptr es:[bx+11h]	;@74EBA
	or	byte ptr es:[bx+0Eh], 4	;@74EBE
	mov	al, byte ptr ds:[1734h]	;@74EC3
	cbw	;@74EC6
	or	ax, ax	;@74EC7
	je	@@3	;@74EC9
	jmp	@@5	;@74ECB
@@3:	mov	es, word ptr ds:[65DEh]	;@74ECE
	mov	al, byte ptr es:[si+5]	;@74ED2
	mov	ah, 0	;@74ED6
	dec	ax	;@74ED8
	mov	bx, ax	;@74ED9
	cmp	bx, 8	;@74EDB
	jbe	@@4	;@74EDE
	jmp	@@14	;@74EE0
@@4:	shl	bx, 1	;@74EE3
	jmp	word ptr cs:[bx+2EBh]	;@74EE5
	mov	byte ptr ds:[69BAh], 40h	;@74EEA
	mov	byte ptr ds:[69BBh], 53h	;@74EEF
	mov	ax, si	;@74EF4
	mov	cl, 0Ch	;@74EF6
	shr	ax, cl	;@74EF8
	and	al, 0Fh	;@74EFA
	add	al, 61h	;@74EFC
	mov	byte ptr ds:[69BCh], al	;@74EFE
	mov	ax, si	;@74F01
	mov	cl, 8	;@74F03
	shr	ax, cl	;@74F05
	and	al, 0Fh	;@74F07
	add	al, 61h	;@74F09
	mov	byte ptr ds:[69BDh], al	;@74F0B
	mov	ax, si	;@74F0E
	mov	cl, 4	;@74F10
	shr	ax, cl	;@74F12
	and	al, 0Fh	;@74F14
	add	al, 61h	;@74F16
	mov	byte ptr ds:[69BEh], al	;@74F18
	mov	ax, si	;@74F1B
	and	al, 0Fh	;@74F1D
	add	al, 61h	;@74F1F
	mov	byte ptr ds:[69BFh], al	;@74F21
	mov	es, word ptr ds:[65DEh]	;@74F24
	push	word ptr es:[si+8]	;@74F28
	call	dword ptr ds:[8380h]	;@74F2C
	add	al, 61h	;@74F30
	mov	byte ptr ds:[69C0h], al	;@74F32
	mov	byte ptr ds:[69C1h], 0	;@74F35
	jmp	@@14	;@74F3A
	mov	byte ptr ds:[69BAh], 40h	;@74F3D
	mov	byte ptr ds:[69BBh], 56h	;@74F42
	mov	ax, word ptr [bp-0Ah]	;@74F47
	mov	cl, 0Ch	;@74F4A
	shr	ax, cl	;@74F4C
	and	al, 0Fh	;@74F4E
	add	al, 61h	;@74F50
	mov	byte ptr ds:[69BCh], al	;@74F52
	mov	ax, word ptr [bp-0Ah]	;@74F55
	mov	cl, 8	;@74F58
	shr	ax, cl	;@74F5A
	and	al, 0Fh	;@74F5C
	add	al, 61h	;@74F5E
	mov	byte ptr ds:[69BDh], al	;@74F60
	mov	ax, word ptr [bp-0Ah]	;@74F63
	mov	cl, 4	;@74F66
	shr	ax, cl	;@74F68
	and	al, 0Fh	;@74F6A
	add	al, 61h	;@74F6C
	mov	byte ptr ds:[69BEh], al	;@74F6E
	mov	ax, word ptr [bp-0Ah]	;@74F71
	and	al, 0Fh	;@74F74
	add	al, 61h	;@74F76
	mov	byte ptr ds:[69BFh], al	;@74F78
	mov	es, word ptr ds:[65DEh]	;@74F7B
	push	word ptr es:[si+8]	;@74F7F
	call	dword ptr ds:[8380h]	;@74F83
	add	al, 61h	;@74F87
	mov	byte ptr ds:[69C0h], al	;@74F89
	mov	byte ptr ds:[69C1h], 0	;@74F8C
	jmp	@@14	;@74F91
	mov	es, word ptr ds:[65DEh]	;@74F94
	push	word ptr es:[si+0Eh]	;@74F98
	push	ds	;@74F9C
	mov	ax, 69BAh	;@74F9D
	push	ax	;@74FA0
	call	far ptr PM_0A84E	;@74FA1
	jmp	@@14	;@74FA6
@@5:	mov	es, word ptr ds:[65DEh]	;@74FA9
	mov	al, byte ptr es:[si+5]	;@74FAD
	mov	ah, 0	;@74FB1
	dec	ax	;@74FB3
	mov	bx, ax	;@74FB4
	cmp	bx, 8	;@74FB6
	jbe	@@6	;@74FB9
	jmp	@@13	;@74FBB
@@6:	shl	bx, 1	;@74FBE
	jmp	word ptr cs:[bx+2D9h]	;@74FC0
	mov	es, word ptr ds:[65DEh]	;@74FC5
	mov	bx, word ptr es:[si+8]	;@74FC9
	mov	es, word ptr ds:[65B6h]	;@74FCD
	cmp	byte ptr es:[bx], 12h	;@74FD1
	je	@@7	;@74FD5
	cmp	word ptr ds:[8522h], 0	;@74FD7
	je	@@7	;@74FDC
	push	ds	;@74FDE
	mov	ax, 69BAh	;@74FDF
	push	ax	;@74FE2
	push	word ptr ds:[7A62h]	;@74FE3
	push	word ptr ds:[8522h]	;@74FE7
	call	far ptr PM_0AAA4	;@74FEB
	push	ds	;@74FF0
	mov	ax, 69BAh	;@74FF1
	push	ax	;@74FF4
	push	ds	;@74FF5
	mov	ax, 3918h	;@74FF6
	push	ax	;@74FF9
	call	far ptr PM_0AAD8	;@74FFA
@@7:	push	ds	;@74FFF
	mov	ax, 69BAh	;@75000
	push	ax	;@75003
	call	far ptr PM_0A764	;@75004
	add	ax, 69BAh	;@75009
	mov	di, ax	;@7500C
	mov	es, word ptr ds:[65DEh]	;@7500E
	mov	bx, word ptr es:[si+2]	;@75012
	mov	es, word ptr ds:[7A4Eh]	;@75016
	mov	bx, word ptr es:[bx+4]	;@7501A
	mov	ax, word ptr [bx]	;@7501E
	mov	es, word ptr ds:[65DEh]	;@75020
	mov	bx, word ptr es:[si+2]	;@75024
	mov	es, word ptr ds:[7A4Eh]	;@75028
	mov	dx, word ptr es:[bx+2]	;@7502C
	mov	word ptr [bp-6], ax	;@75030
	mov	word ptr [bp-8], dx	;@75033
	mov	es, word ptr ds:[65DEh]	;@75036
	test	word ptr es:[si+6], 400h	;@7503A
	je	@@10	;@75040
	jmp	short @@9	;@75042
@@8:	les	bx, dword ptr [bp-8]	;@75044
	inc	word ptr [bp-8]	;@75047
	mov	al, byte ptr es:[bx]	;@7504A
	cbw	;@7504D
	push	ax	;@7504E
	call	far ptr PM_0A793	;@7504F
	mov	byte ptr [di], al	;@75054
	inc	di	;@75056
@@9:	les	bx, dword ptr [bp-8]	;@75057
	cmp	byte ptr es:[bx], 0	;@7505A
	jne	@@8	;@7505E
	mov	byte ptr [di], 0	;@75060
	inc	di	;@75063
	jmp	@@14	;@75064
@@10:	mov	es, word ptr ds:[65DEh]	;@75067
	test	word ptr es:[si+6], 2000h	;@7506B
	je	@@11	;@75071
	mov	byte ptr [di], 40h	;@75073
	inc	di	;@75076
	push	ds	;@75077
	push	di	;@75078
	push	word ptr [bp-6]	;@75079
	push	word ptr [bp-8]	;@7507C
	call	far ptr PM_0AAA4	;@7507F
	push	ds	;@75084
	push	di	;@75085
	call	far ptr PM_0A764	;@75086
	add	di, ax	;@7508B
	jmp	@@14	;@7508D
@@11:	cmp	byte ptr ds:[1736h], 0	;@75090
	je	@@12	;@75095
	mov	byte ptr [di], 5Fh	;@75097
	inc	di	;@7509A
@@12:	push	ds	;@7509B
	push	di	;@7509C
	push	word ptr [bp-6]	;@7509D
	push	word ptr [bp-8]	;@750A0
	call	far ptr PM_0AAA4	;@750A3
	jmp	short @@14	;@750A8
	mov	byte ptr ds:[69BAh], 1Ah	;@750AA
	mov	ax, word ptr [bp-0Ah]	;@750AF
	mov	word ptr [bp-2], 0	;@750B2
	mov	word ptr [bp-4], ax	;@750B7
	mov	dx, word ptr [bp-2]	;@750BA
	mov	cl, 0Ch	;@750BD
	call	far ptr PM_0038B	;@750BF
	and	al, 0Fh	;@750C4
	add	al, 61h	;@750C6
	mov	byte ptr ds:[69BBh], al	;@750C8
	mov	dx, word ptr [bp-2]	;@750CB
	mov	ax, word ptr [bp-4]	;@750CE
	mov	cl, 8	;@750D1
	call	far ptr PM_0038B	;@750D3
	and	al, 0Fh	;@750D8
	add	al, 61h	;@750DA
	mov	byte ptr ds:[69BCh], al	;@750DC
	mov	dx, word ptr [bp-2]	;@750DF
	mov	ax, word ptr [bp-4]	;@750E2
	mov	cl, 4	;@750E5
	call	far ptr PM_0038B	;@750E7
	and	al, 0Fh	;@750EC
	add	al, 61h	;@750EE
	mov	byte ptr ds:[69BDh], al	;@750F0
	mov	al, byte ptr [bp-4]	;@750F3
	and	al, 0Fh	;@750F6
	add	al, 61h	;@750F8
	mov	byte ptr ds:[69BEh], al	;@750FA
	mov	byte ptr ds:[69BFh], 0	;@750FD
	jmp	short @@14	;@75102
	mov	es, word ptr ds:[65DEh]	;@75104
	push	word ptr es:[si+0Eh]	;@75108
	push	ds	;@7510C
	mov	ax, 69BAh	;@7510D
	push	ax	;@75110
	call	far ptr PM_0A84E	;@75111
	jmp	short @@14	;@75116
@@13:	mov	ax, 10h	;@75118
	push	ax	;@7511B
	call	far ptr PM_0061D	;@7511C
	inc	sp	;@75121
	inc	sp	;@75122
@@14:	pop	di	;@75123
	pop	si	;@75124
	mov	sp, bp	;@75125
	pop	bp	;@75127
	retf	;@75128
	db	75h, 1, 0AFh, 1, 5Ah, 2, 5Ah, 2, 5Ah, 2, 5Ah, 2, 0C8h, 2, 0C8h	;@75129
	db	2, 0B4h, 2
	db	9Ah, 0, 9Ah, 0, 9Ah, 0, 9Ah, 0, 0EDh, 0, 0EDh, 0, 0D3h, 2, 0D3h	;@7513B
	db	2, 44h, 1
PARSE_ASM_MEMBER_ALT:	push	bp	;@7514D
	mov	bp, sp	;@7514E
	sub	sp, 4	;@75150
	push	si	;@75153
	push	di	;@75154
	call	far ptr PM_0BDA5	;@75155
	mov	di, ax	;@7515A
	cmp	di, 1	;@7515C
	je	@@1	;@7515F
	jmp	@@8	;@75161
@@1:	cmp	byte ptr ds:[7A19h], 0	;@75164
	je	@@2	;@75169
	mov	byte ptr ds:[7A19h], 0	;@7516B
	mov	ax, word ptr ds:[847Ch]	;@75170
	jmp	short @@3	;@75173
@@2:	call	far ptr PM_0B746	;@75175
@@3:	push	ax	;@7517A
	call	far ptr PM_0BFB0_3F8	;@7517B
	or	ax, ax	;@75180
	jne	@@4	;@75182
	mov	ax, 2Bh	;@75184
	push	ax	;@75187
	call	far ptr PM_0061D	;@75188
	inc	sp	;@7518D
	inc	sp	;@7518E
	mov	ax, 2	;@7518F
	jmp	@@17	;@75192
@@4:	call	far ptr PM_0C009	;@75195
	mov	si, ax	;@7519A
	or	si, si	;@7519C
	jne	@@5	;@7519E
	xor	ax, ax	;@751A0
	jmp	@@17	;@751A2
@@5:	mov	es, word ptr ds:[65B6h]	;@751A5
	cmp	byte ptr es:[si], 13h	;@751A9
	je	@@6	;@751AD
	cmp	byte ptr es:[si], 14h	;@751AF
	je	@@6	;@751B3
	mov	ax, 14h	;@751B5
	push	ax	;@751B8
	call	far ptr PM_0061D	;@751B9
	inc	sp	;@751BE
	inc	sp	;@751BF
	xor	si, si	;@751C0
@@6:	cmp	word ptr ds:[847Ch], 31h	;@751C2
	je	@@7	;@751C7
	mov	ax, 18h	;@751C9
	push	ax	;@751CC
	call	far ptr PM_0061D	;@751CD
	inc	sp	;@751D2
	inc	sp	;@751D3
	mov	ax, 2	;@751D4
	jmp	@@17	;@751D7
@@7:	push	ds	;@751DA
	mov	ax, 69BAh	;@751DB
	push	ax	;@751DE
	mov	bx, word ptr ds:[8485h]	;@751DF
	mov	es, word ptr ds:[7A4Eh]	;@751E3
	mov	bx, word ptr es:[bx+4]	;@751E7
	push	word ptr [bx]	;@751EB
	mov	bx, word ptr ds:[8485h]	;@751ED
	push	word ptr es:[bx+2]	;@751F1
	call	far ptr PM_0AAA4	;@751F5
	mov	di, 31h	;@751FA
	jmp	short @@9	;@751FD
@@8:	xor	si, si	;@751FF
@@9:	mov	bx, di	;@75201
	cmp	bx, 7Bh	;@75203
	je	@@12	;@75206
	jg	@@11	;@75208
	cmp	bx, 77h	;@7520A
	je	@@12	;@7520D
	jg	@@10	;@7520F
	cmp	bx, 31h	;@75211
	je	@@12	;@75214
	cmp	bx, 74h	;@75216
	je	@@12	;@75219
	cmp	bx, 76h	;@7521B
	je	@@12	;@7521E
	jmp	short @@14	;@75220
@@10:	cmp	bx, 78h	;@75222
	je	@@12	;@75225
	cmp	bx, 79h	;@75227
	je	@@12	;@7522A
	cmp	bx, 7Ah	;@7522C
	je	@@12	;@7522F
	jmp	short @@14	;@75231
@@11:	sub	bx, 7Ch	;@75233
	cmp	bx, 5	;@75236
	ja	@@14	;@75239
	shl	bx, 1	;@7523B
	jmp	word ptr cs:[bx+462h]	;@7523D
@@12:	push	ds	;@75242
	mov	ax, 69BAh	;@75243
	push	ax	;@75246
	mov	ax, 31h	;@75247
	push	ax	;@7524A
	call	far ptr PM_0B6F0	;@7524B
	mov	word ptr [bp-2], ax	;@75250
	push	word ptr [bp-2]	;@75253
	push	word ptr ds:[69B8h]	;@75256
	push	si	;@7525A
	call	far ptr PM_0C074	;@7525B
	mov	word ptr [bp-4], ax	;@75260
	cmp	word ptr [bp-4], 0	;@75263
	je	@@13	;@75267
	mov	byte ptr ds:[69BAh], 2Bh	;@75269
	mov	bx, word ptr [bp-4]	;@7526E
	mov	es, word ptr ds:[7AC0h]	;@75271
	push	word ptr es:[bx+4]	;@75275
	push	ds	;@75279
	mov	ax, 69BBh	;@7527A
	push	ax	;@7527D
	call	far ptr PM_0A84E	;@7527E
	jmp	short @@16	;@75283
@@13:	mov	al, 2Eh	;@75285
	push	ax	;@75287
	call	far ptr PM_0BDB4	;@75288
	jmp	short @@16	;@7528D
@@14:	mov	al, 2Eh	;@7528F
	push	ax	;@75291
	call	far ptr PM_0BDB4	;@75292
	cmp	di, 7Ch	;@75297
	jne	@@15	;@7529A
	xor	ax, ax	;@7529C
	jmp	short @@17	;@7529E
@@15:	cmp	di, 7	;@752A0
	jne	@@16	;@752A3
	xor	ax, ax	;@752A5
	jmp	short @@17	;@752A7
@@16:	mov	ax, 1	;@752A9
@@17:	pop	di	;@752AC
	pop	si	;@752AD
	mov	sp, bp	;@752AE
	pop	bp	;@752B0
	retf	;@752B1
	db	0F2h, 3, 0F2h, 3, 0F2h, 3, 0F2h, 3, 0F2h, 3, 0F2h, 3	;@752B2
PARSE_ASM_JUMP_LABEL_ALT:	push	bp	;@752BE
	mov	bp, sp	;@752BF
	dec	sp	;@752C1
	dec	sp	;@752C2
	push	si	;@752C3
	push	di	;@752C4
	mov	al, 40h	;@752C5
	push	ax	;@752C7
	call	far ptr PM_0BDB4	;@752C8
	push	ds	;@752CD
	mov	ax, 69BAh	;@752CE
	push	ax	;@752D1
	mov	ax, 31h	;@752D2
	push	ax	;@752D5
	call	far ptr PM_0B6F0	;@752D6
	mov	word ptr [bp-2], ax	;@752DB
	push	word ptr [bp-2]	;@752DE
	push	word ptr ds:[8834h]	;@752E1
	mov	al, 1	;@752E5
	push	ax	;@752E7
	call	far ptr PM_0C06A	;@752E8
	mov	si, ax	;@752ED
	or	si, si	;@752EF
	jne	@@1	;@752F1
	push	word ptr [bp-2]	;@752F3
	push	word ptr ds:[8834h]	;@752F6
	mov	al, 1	;@752FA
	push	ax	;@752FC
	mov	ax, 3	;@752FD
	push	ax	;@75300
	xor	ax, ax	;@75301
	push	ax	;@75303
	push	ax	;@75304
	push	ax	;@75305
	call	far ptr PM_0C0BA	;@75306
	mov	si, ax	;@7530B
	call	far ptr PM_0C2F9	;@7530D
	mov	es, word ptr ds:[65DEh]	;@75312
	mov	word ptr es:[si+0Eh], ax	;@75316
@@1:	mov	es, word ptr ds:[65DEh]	;@7531A
	or	word ptr es:[si+6], 80h	;@7531E
	push	word ptr es:[si+0Eh]	;@75324
	push	word ptr ds:[847Fh]	;@75328
	push	word ptr ds:[8481h]	;@7532C
	push	word ptr ds:[847Fh]	;@75330
	push	word ptr ds:[8481h]	;@75334
	call	far ptr PM_0C2F4	;@75338
	mov	di, ax	;@7533D
	mov	es, word ptr ds:[8870h]	;@7533F
	mov	ax, word ptr [bp+6]	;@75343
	mov	word ptr es:[di+8], ax	;@75346
	or	word ptr es:[di+1Ch], 100h	;@7534A
	push	word ptr ds:[60F8h]	;@75350
	push	di	;@75354
	push	word ptr ds:[7A08h]	;@75355
	call	far ptr PM_0C303	;@75359
	pop	di	;@7535E
	pop	si	;@7535F
	mov	sp, bp	;@75360
	pop	bp	;@75362
	retf	2	;@75363
O170	ends

G75366	segment byte public 'CODE'
	db	0FEh, 3, 0A8h, 3, 80h, 3, 6Ch, 3, 48h, 3, 3Bh, 3, 2Eh, 3, 28h	;@75366
	db	3, 8, 3, 0CFh, 2, 0C4h, 2, 9Ah, 2, 86h, 2, 72h, 2, 56h, 2, 39h
	db	2, 32h, 2, 2, 2, 0B7h, 1, 0ADh, 1, 9Eh, 1, 54h, 1, 5Eh, 0, 26h
	db	0, 14h, 0, 0Ch, 5, 0EBh, 4, 0C0h, 4, 0B9h, 4, 9Bh, 4, 89h, 4, 7Bh
	db	4, 45h, 4, 3Bh, 4, 31h, 4, 0Eh, 4, 0, 0
G75366	ends

O171	segment para public 'CODE'
	assume	cs:O171
RESOLVE_JUMP_TARGETS:	push	bp	;@753B0
	mov	bp, sp	;@753B1
	dec	sp	;@753B3
	dec	sp	;@753B4
	push	si	;@753B5
	push	di	;@753B6
	mov	si, word ptr ds:[88FCh]	;@753B7
	jmp	@@5	;@753BB
@@1:	mov	es, word ptr ds:[8870h]	;@753BE
	mov	ax, word ptr es:[si+0Ch]	;@753C2
	mov	word ptr [bp-2], ax	;@753C6
	mov	bx, word ptr es:[si]	;@753C9
	cmp	bx, 5	;@753CC
	ja	@@4	;@753CF
	shl	bx, 1	;@753D1
	jmp	word ptr cs:[bx+117h]	;@753D3
	mov	es, word ptr ds:[8870h]	;@753D8
	mov	word ptr es:[si+2], 7FFFh	;@753DC
	mov	es, word ptr ds:[8870h]	;@753E2
	cmp	word ptr es:[si+8], 0	;@753E6
	je	@@4	;@753EB
	push	word ptr es:[si+10h]	;@753ED
	call	FIND_REAL_TARGET	;@753F1
	mov	es, word ptr ds:[8870h]	;@753F4
	mov	word ptr es:[si+10h], ax	;@753F8
	jmp	short @@4	;@753FC
	mov	es, word ptr ds:[8870h]	;@753FE
	push	word ptr es:[si+10h]	;@75402
	call	FIND_REAL_TARGET	;@75406
	mov	es, word ptr ds:[8870h]	;@75409
	mov	word ptr es:[si+10h], ax	;@7540D
	mov	di, word ptr es:[si+12h]	;@75411
	jmp	short @@3	;@75415
@@2:	mov	es, word ptr ds:[88A4h]	;@75417
	push	word ptr es:[di+6]	;@7541B
	call	FIND_REAL_TARGET	;@7541F
	mov	es, word ptr ds:[88A4h]	;@75422
	mov	word ptr es:[di+6], ax	;@75426
	mov	di, word ptr es:[di]	;@7542A
@@3:	or	di, di	;@7542D
	jne	@@2	;@7542F
	jmp	short @@4	;@75431
	mov	es, word ptr ds:[8870h]	;@75433
	mov	word ptr es:[si+2], 1	;@75437
@@4:	mov	si, word ptr [bp-2]	;@7543D
@@5:	or	si, si	;@75440
	je	@@6	;@75442
	jmp	@@1	;@75444
@@6:	mov	si, word ptr ds:[88FCh]	;@75447
	jmp	short @@12	;@7544B
@@7:	mov	es, word ptr ds:[8870h]	;@7544D
	mov	ax, word ptr es:[si+0Ch]	;@75451
	mov	word ptr [bp-2], ax	;@75455
	cmp	word ptr es:[si], 3	;@75458
	jne	@@11	;@7545C
	cmp	word ptr ds:[8932h], 0	;@7545E
	jne	@@13	;@75463
	mov	es, word ptr ds:[8870h]	;@75465
	cmp	word ptr es:[si+0Ch], 0	;@75469
	je	@@8	;@7546E
	mov	ax, word ptr es:[si+0Eh]	;@75470
	mov	bx, word ptr es:[si+0Ch]	;@75474
	mov	word ptr es:[bx+0Eh], ax	;@75478
	mov	es, word ptr ds:[8870h]	;@7547C
	cmp	word ptr es:[si+0Eh], 0	;@75480
	je	@@9	;@75485
	mov	ax, word ptr es:[si+0Ch]	;@75487
	mov	bx, word ptr es:[si+0Eh]	;@7548B
	mov	word ptr es:[bx+0Ch], ax	;@7548F
	jmp	short @@10	;@75493
@@8:	mov	es, word ptr ds:[8870h]	;@75495
	mov	word ptr es:[si], 0	;@75499
	inc	word ptr es:[si+2]	;@7549E
	jmp	short @@13	;@754A2
@@9:	mov	es, word ptr ds:[8870h]	;@754A4
	mov	ax, word ptr es:[si+0Ch]	;@754A8
	mov	word ptr ds:[88FCh], ax	;@754AC
@@10:	push	ds	;@754AF
	mov	ax, 8870h	;@754B0
	push	ax	;@754B3
	push	si	;@754B4
	call	far ptr PM_0BF94	;@754B5
@@11:	mov	si, word ptr [bp-2]	;@754BA
@@12:	or	si, si	;@754BD
	jne	@@7	;@754BF
@@13:	pop	di	;@754C1
	pop	si	;@754C2
	mov	sp, bp	;@754C3
	pop	bp	;@754C5
	retf	;@754C6
	db	32h, 0, 83h, 0, 83h, 0, 8Dh, 0, 4Eh, 0, 28h, 0	;@754C7
OPTIMIZE_JUMPS_O171:	push	bp	;@754D3
	mov	bp, sp	;@754D4
	sub	sp, 8	;@754D6
	push	si	;@754D9
	push	di	;@754DA
@@1:	mov	word ptr ds:[8934h], 0	;@754DB
	mov	si, word ptr ds:[88FCh]	;@754E1
	jmp	@@39	;@754E5
@@2:	call	far ptr PM_0B700_368	;@754E8
	mov	es, word ptr ds:[8870h]	;@754ED
	mov	ax, word ptr es:[si+0Ch]	;@754F1
	mov	word ptr [bp-6], ax	;@754F5
	jmp	short @@4	;@754F8
@@3:	push	si	;@754FA
	mov	es, word ptr ds:[8870h]	;@754FB
	mov	bx, word ptr es:[si+10h]	;@754FF
	push	word ptr es:[bx+0Ch]	;@75503
	call	RETARGET_JUMP	;@75507
@@4:	push	si	;@7550A
	call	IS_SKIPPABLE_JUMP_TARGET	;@7550B
	or	ax, ax	;@7550E
	jne	@@3	;@75510
	mov	es, word ptr ds:[8870h]	;@75512
	cmp	word ptr es:[si], 0	;@75516
	je	@@5	;@7551A
	cmp	word ptr es:[si], 4	;@7551C
	jne	@@6	;@75520
@@5:	mov	es, word ptr ds:[8870h]	;@75522
	cmp	word ptr es:[si+8], 0	;@75526
	je	@@6	;@7552B
	push	word ptr es:[si+10h]	;@7552D
	call	IS_JUMP_ONLY_BLOCK	;@75531
	or	ax, ax	;@75534
	je	@@6	;@75536
	mov	es, word ptr ds:[8870h]	;@75538
	test	word ptr es:[si+1Ch], 100h	;@7553C
	jne	@@6	;@75542
	push	si	;@75544
	mov	bx, word ptr es:[si+10h]	;@75545
	push	word ptr es:[bx+10h]	;@75549
	call	RETARGET_JUMP	;@7554D
@@6:	push	si	;@75550
	call	NEXT_CODE_NODE	;@75551
	mov	word ptr [bp-2], ax	;@75554
	mov	es, word ptr ds:[8870h]	;@75557
	cmp	word ptr es:[si+8], 1	;@7555B
	jne	@@9	;@75560
	test	word ptr es:[si+1Ch], 100h	;@75562
	jne	@@9	;@75568
	jmp	short @@8	;@7556A
@@7:	push	word ptr [bp-2]	;@7556C
	nop	;@7556F
	push	cs	;@75570
	call	UNLINK_NODE_O171	;@75571
	mov	es, word ptr ds:[8870h]	;@75574
	mov	ax, word ptr es:[si+0Ch]	;@75578
	mov	word ptr [bp-6], ax	;@7557C
	push	si	;@7557F
	call	NEXT_CODE_NODE	;@75580
	mov	word ptr [bp-2], ax	;@75583
@@8:	cmp	word ptr [bp-2], 0	;@75586
	je	@@9	;@7558A
	mov	bx, word ptr [bp-2]	;@7558C
	mov	es, word ptr ds:[8870h]	;@7558F
	cmp	word ptr es:[bx+2], 0	;@75593
	je	@@7	;@75598
@@9:	mov	es, word ptr ds:[8870h]	;@7559A
	mov	ax, word ptr es:[si]	;@7559E
	or	ax, ax	;@755A1
	je	@@11	;@755A3
	cmp	ax, 4	;@755A5
	jne	@@10	;@755A8
	jmp	@@28	;@755AA
@@10:	cmp	ax, 5	;@755AD
	je	@@11	;@755B0
	jmp	@@38	;@755B2
@@11:	mov	es, word ptr ds:[8870h]	;@755B5
	cmp	word ptr es:[si+8], 0	;@755B9
	je	@@12	;@755BE
	jmp	@@20	;@755C0
@@12:	cmp	word ptr es:[si+6], 0	;@755C3
	jne	@@13	;@755C8
	cmp	word ptr es:[si], 0	;@755CA
	jne	@@13	;@755CE
	cmp	word ptr es:[si+2], 0	;@755D0
	jne	@@13	;@755D5
	push	si	;@755D7
	nop	;@755D8
	push	cs	;@755D9
	call	UNLINK_NODE_O171	;@755DA
	jmp	@@38	;@755DD
@@13:	mov	es, word ptr ds:[8870h]	;@755E0
	cmp	word ptr es:[si], 5	;@755E4
	jne	@@14	;@755E8
	jmp	@@38	;@755EA
@@14:	cmp	word ptr [bp-2], 0	;@755ED
	jne	@@15	;@755F1
	jmp	@@38	;@755F3
@@15:	mov	bx, word ptr [bp-2]	;@755F6
	cmp	word ptr es:[bx], 0	;@755F9
	je	@@16	;@755FD
	jmp	@@38	;@755FF
@@16:	cmp	word ptr es:[bx+6], 0	;@75602
	je	@@17	;@75607
	jmp	@@38	;@75609
@@17:	mov	ax, word ptr es:[bx+10h]	;@7560C
	cmp	ax, word ptr [bp-2]	;@75610
	jne	@@18	;@75613
	jmp	@@38	;@75615
@@18:	cmp	word ptr es:[bx+8], 1	;@75618
	je	@@19	;@7561D
	jmp	@@38	;@7561F
@@19:	mov	word ptr es:[si+8], 1	;@75622
	mov	ax, word ptr es:[bx+1Ch]	;@75628
	and	ax, 100h	;@7562C
	or	word ptr es:[si+1Ch], ax	;@7562F
	mov	ax, word ptr es:[bx+10h]	;@75633
	mov	word ptr es:[si+10h], ax	;@75637
	mov	bx, word ptr es:[si+10h]	;@7563B
	inc	word ptr es:[bx+2]	;@7563F
	mov	word ptr ds:[8934h], 1	;@75643
	jmp	@@38	;@75649
@@20:	mov	es, word ptr ds:[8870h]	;@7564C
	test	word ptr es:[si+1Ch], 100h	;@75650
	je	@@21	;@75656
	jmp	@@38	;@75658
@@21:	cmp	word ptr [bp-2], 0	;@7565B
	je	@@22	;@7565F
	mov	es, word ptr ds:[8870h]	;@75661
	mov	ax, word ptr es:[si+10h]	;@75665
	cmp	ax, word ptr [bp-2]	;@75669
	jne	@@22	;@7566C
	mov	bx, word ptr [bp-2]	;@7566E
	dec	word ptr es:[bx+2]	;@75671
	mov	word ptr es:[si+8], 0	;@75675
	mov	word ptr es:[si+10h], 0	;@7567B
	jmp	@@37	;@75681
@@22:	mov	es, word ptr ds:[8870h]	;@75684
	cmp	word ptr es:[si+8], 1	;@75688
	jne	@@24	;@7568D
	mov	ax, word ptr es:[si+10h]	;@7568F
	mov	word ptr [bp-2], ax	;@75693
	mov	bx, word ptr [bp-2]	;@75696
	cmp	word ptr es:[bx+2], 1	;@75699
	je	@@23	;@7569E
	jmp	@@38	;@756A0
@@23:	push	si	;@756A3
	push	word ptr [bp-2]	;@756A4
	call	MOVE_TARGET_AFTER_JUMP	;@756A7
	jmp	@@38	;@756AA
@@24:	cmp	word ptr [bp-2], 0	;@756AD
	jne	@@25	;@756B1
	jmp	@@38	;@756B3
@@25:	mov	bx, word ptr [bp-2]	;@756B6
	mov	es, word ptr ds:[8870h]	;@756B9
	cmp	word ptr es:[bx+8], 1	;@756BD
	je	@@26	;@756C2
	jmp	@@38	;@756C4
@@26:	push	word ptr [bp-2]	;@756C7
	nop	;@756CA
	push	cs	;@756CB
	call	IS_BLOCK_EMPTY_O171	;@756CC
	or	ax, ax	;@756CF
	jne	@@27	;@756D1
	jmp	@@38	;@756D3
@@27:	push	si	;@756D6
	push	word ptr [bp-2]	;@756D7
	call	MERGE_JUMP_OVER_JUMP	;@756DA
	mov	es, word ptr ds:[8870h]	;@756DD
	mov	ax, word ptr es:[si+0Ch]	;@756E1
	mov	word ptr [bp-6], ax	;@756E5
	jmp	@@38	;@756E8
@@28:	mov	word ptr [bp-8], 0	;@756EB
	mov	es, word ptr ds:[8870h]	;@756F0
	mov	di, word ptr es:[si+12h]	;@756F4
	jmp	@@35	;@756F8
@@29:	mov	es, word ptr ds:[88A4h]	;@756FB
	mov	ax, word ptr es:[di+6]	;@756FF
	mov	word ptr [bp-4], ax	;@75703
	push	word ptr [bp-4]	;@75706
	call	IS_JUMP_ONLY_BLOCK	;@75709
	or	ax, ax	;@7570C
	je	@@30	;@7570E
	mov	bx, word ptr [bp-4]	;@75710
	mov	es, word ptr ds:[8870h]	;@75713
	dec	word ptr es:[bx+2]	;@75717
	mov	ax, word ptr es:[bx+10h]	;@7571B
	mov	es, word ptr ds:[88A4h]	;@7571F
	mov	word ptr es:[di+6], ax	;@75723
	mov	bx, word ptr es:[di+6]	;@75727
	mov	es, word ptr ds:[8870h]	;@7572B
	inc	word ptr es:[bx+2]	;@7572F
	mov	es, word ptr ds:[88A4h]	;@75733
	mov	ax, word ptr es:[di+6]	;@75737
	mov	word ptr [bp-4], ax	;@7573B
	mov	word ptr ds:[8934h], 1	;@7573E
@@30:	mov	es, word ptr ds:[8870h]	;@75744
	mov	ax, word ptr es:[si+10h]	;@75748
	cmp	ax, word ptr [bp-4]	;@7574C
	jne	@@33	;@7574F
	mov	bx, word ptr [bp-4]	;@75751
	dec	word ptr es:[bx+2]	;@75754
	cmp	word ptr [bp-8], 0	;@75758
	je	@@31	;@7575C
	mov	es, word ptr ds:[88A4h]	;@7575E
	mov	ax, word ptr es:[di]	;@75762
	mov	bx, word ptr [bp-8]	;@75765
	mov	word ptr es:[bx], ax	;@75768
	jmp	short @@32	;@7576B
@@31:	mov	es, word ptr ds:[88A4h]	;@7576D
	mov	ax, word ptr es:[di]	;@75771
	mov	es, word ptr ds:[8870h]	;@75774
	mov	word ptr es:[si+12h], ax	;@75778
@@32:	mov	word ptr ds:[8934h], 1	;@7577C
	jmp	short @@34	;@75782
@@33:	mov	word ptr [bp-8], di	;@75784
@@34:	mov	es, word ptr ds:[88A4h]	;@75787
	mov	di, word ptr es:[di]	;@7578B
@@35:	or	di, di	;@7578E
	je	@@36	;@75790
	jmp	@@29	;@75792
@@36:	mov	es, word ptr ds:[8870h]	;@75795
	cmp	word ptr es:[si+12h], 0	;@75799
	jne	@@38	;@7579E
	mov	word ptr es:[si], 0	;@757A0
	mov	word ptr es:[si+8], 1	;@757A5
@@37:	mov	word ptr ds:[8934h], 1	;@757AB
@@38:	mov	si, word ptr [bp-6]	;@757B1
@@39:	or	si, si	;@757B4
	je	@@40	;@757B6
	jmp	@@2	;@757B8
@@40:	cmp	word ptr ds:[8934h], 0	;@757BB
	je	@@41	;@757C0
	jmp	@@1	;@757C2
@@41:	pop	di	;@757C5
	pop	si	;@757C6
	mov	sp, bp	;@757C7
	pop	bp	;@757C9
	retf	;@757CA
IS_JUMP_ONLY_BLOCK:	inc	bp	;@757CB
	push	bp	;@757CC
	mov	bp, sp	;@757CD
	push	si	;@757CF
	mov	si, word ptr [bp+4]	;@757D0
	or	si, si	;@757D3
	je	@@1	;@757D5
	mov	es, word ptr ds:[8870h]	;@757D7
	cmp	word ptr es:[si], 0	;@757DB
	jne	@@1	;@757DF
	cmp	word ptr es:[si+8], 1	;@757E1
	jne	@@1	;@757E6
	push	si	;@757E8
	nop	;@757E9
	push	cs	;@757EA
	call	IS_BLOCK_EMPTY_O171	;@757EB
	or	ax, ax	;@757EE
	je	@@1	;@757F0
	mov	es, word ptr ds:[8870h]	;@757F2
	cmp	word ptr es:[si+10h], si	;@757F6
	je	@@1	;@757FA
	mov	ax, 1	;@757FC
	jmp	short @@2	;@757FF
@@1:	xor	ax, ax	;@75801
@@2:	pop	si	;@75803
	pop	bp	;@75804
	dec	bp	;@75805
	ret	2	;@75806
IS_BLOCK_EMPTY_O171:	push	bp	;@75809
	mov	bp, sp	;@7580A
	sub	sp, 4	;@7580C
	push	si	;@7580F
	push	di	;@75810
	mov	si, word ptr [bp+6]	;@75811
	mov	es, word ptr ds:[8870h]	;@75814
	cmp	word ptr es:[si], 0	;@75818
	je	@@1	;@7581C
	xor	ax, ax	;@7581E
	jmp	@@8	;@75820
@@1:	mov	es, word ptr ds:[8870h]	;@75823
	cmp	word ptr es:[si+6], 0	;@75827
	jne	@@2	;@7582C
	jmp	short @@7	;@7582E
@@2:	mov	es, word ptr ds:[8870h]	;@75830
	cmp	word ptr es:[si+6], 1	;@75834
	jne	@@3	;@75839
	cmp	word ptr es:[si+2], 0	;@7583B
	jne	@@3	;@75840
	mov	ax, word ptr es:[si+4]	;@75842
	shl	ax, 1	;@75846
	shl	ax, 1	;@75848
	mov	word ptr [bp-2], ax	;@7584A
	mov	es, word ptr ds:[889Ch]	;@7584D
	mov	bx, word ptr [bp-2]	;@75851
	mov	al, byte ptr es:[bx]	;@75854
	mov	ah, 0	;@75857
	mov	dx, 13h	;@75859
	imul	dx	;@7585C
	add	ax, 3FB8h	;@7585E
	mov	word ptr [bp-4], ax	;@75861
	mov	bx, word ptr [bp-4]	;@75864
	mov	ax, word ptr [bx+3]	;@75867
	or	ax, word ptr [bx+5]	;@7586A
	jne	@@3	;@7586D
	jmp	short @@7	;@7586F
@@3:	mov	es, word ptr ds:[8870h]	;@75871
	mov	ax, word ptr es:[si+6]	;@75875
	mov	cx, ax	;@75879
	mov	ax, word ptr es:[si+4]	;@7587B
	shl	ax, 1	;@7587F
	shl	ax, 1	;@75881
	mov	di, ax	;@75883
	jmp	short @@6	;@75885
@@4:	mov	es, word ptr ds:[889Ch]	;@75887
	mov	al, byte ptr es:[di+1]	;@7588B
	mov	ah, 0	;@7588F
	test	ax, 40h	;@75891
	jne	@@5	;@75894
	xor	ax, ax	;@75896
	jmp	short @@8	;@75898
@@5:	dec	cx	;@7589A
	add	di, 4	;@7589B
@@6:	or	cx, cx	;@7589E
	jne	@@4	;@758A0
@@7:	mov	ax, 1	;@758A2
@@8:	pop	di	;@758A5
	pop	si	;@758A6
	mov	sp, bp	;@758A7
	pop	bp	;@758A9
	retf	2	;@758AA
IS_SKIPPABLE_JUMP_TARGET:	inc	bp	;@758AD
	push	bp	;@758AE
	mov	bp, sp	;@758AF
	push	si	;@758B1
	mov	si, word ptr [bp+4]	;@758B2
	or	si, si	;@758B5
	je	@@1	;@758B7
	mov	es, word ptr ds:[8870h]	;@758B9
	cmp	word ptr es:[si+8], 0	;@758BD
	jne	@@2	;@758C2
@@1:	jmp	short @@5	;@758C4
@@2:	mov	es, word ptr ds:[8870h]	;@758C6
	mov	si, word ptr es:[si+10h]	;@758CA
	cmp	word ptr es:[si], 1	;@758CE
	je	@@3	;@758D2
	cmp	word ptr es:[si], 2	;@758D4
	jne	@@4	;@758D8
@@3:	mov	ax, 1	;@758DA
	jmp	short @@6	;@758DD
@@4:	mov	es, word ptr ds:[8870h]	;@758DF
	cmp	word ptr es:[si], 0	;@758E3
	jne	@@5	;@758E7
	push	si	;@758E9
	push	cs	;@758EA
	call	IS_BLOCK_EMPTY_O171	;@758EB
	or	ax, ax	;@758EE
	je	@@5	;@758F0
	mov	es, word ptr ds:[8870h]	;@758F2
	cmp	word ptr es:[si+8], 0	;@758F6
	jne	@@5	;@758FB
	cmp	word ptr es:[si+0Ch], 0	;@758FD
	je	@@5	;@75902
	mov	ax, 1	;@75904
	jmp	short @@6	;@75907
@@5:	xor	ax, ax	;@75909
@@6:	pop	si	;@7590B
	pop	bp	;@7590C
	dec	bp	;@7590D
	ret	2	;@7590E
FIND_REAL_TARGET:	inc	bp	;@75911
	push	bp	;@75912
	mov	bp, sp	;@75913
	push	si	;@75915
	mov	si, word ptr [bp+4]	;@75916
	jmp	short @@3	;@75919
@@1:	mov	es, word ptr ds:[8870h]	;@7591B
	cmp	word ptr es:[si], 3	;@7591F
	je	@@2	;@75923
	cmp	word ptr es:[si], 1	;@75925
	je	@@2	;@75929
	cmp	word ptr es:[si], 2	;@7592B
	je	@@2	;@7592F
	mov	es, word ptr ds:[8870h]	;@75931
	cmp	word ptr es:[si], 0	;@75935
	jne	@@4	;@75939
	cmp	word ptr es:[si+8], 0	;@7593B
	jne	@@4	;@75940
	push	si	;@75942
	push	cs	;@75943
	call	IS_BLOCK_EMPTY_O171	;@75944
	or	ax, ax	;@75947
	je	@@4	;@75949
@@2:	mov	es, word ptr ds:[8870h]	;@7594B
	mov	si, word ptr es:[si+0Ch]	;@7594F
@@3:	or	si, si	;@75953
	jne	@@1	;@75955
@@4:	or	si, si	;@75957
	jne	@@5	;@75959
	mov	si, word ptr ds:[88FEh]	;@7595B
@@5:	mov	es, word ptr ds:[8870h]	;@7595F
	inc	word ptr es:[si+2]	;@75963
	db	26h, 81h, 4Ch, 1Ch, 10h, 0	; or word ptr es:[si+1Ch], 10h	;@75967
	db	8Bh, 0C6h	; mov ax, si	;@7596D
	pop	si	;@7596F
	pop	bp	;@75970
	dec	bp	;@75971
	ret	2	;@75972
ADD_TARGET_REF:	inc	bp	;@75975
	push	bp	;@75976
	mov	bp, sp	;@75977
	push	si	;@75979
	push	di	;@7597A
	mov	si, word ptr [bp+4]	;@7597B
	mov	es, word ptr ds:[8870h]	;@7597E
	mov	di, word ptr es:[si+10h]	;@75982
	inc	word ptr es:[di+2]	;@75986
	pop	di	;@7598A
	pop	si	;@7598B
	pop	bp	;@7598C
	dec	bp	;@7598D
	ret	2	;@7598E
DROP_TARGET_REF:	inc	bp	;@75991
	push	bp	;@75992
	mov	bp, sp	;@75993
	push	si	;@75995
	mov	si, word ptr [bp+4]	;@75996
	mov	es, word ptr ds:[8870h]	;@75999
	mov	bx, word ptr es:[si+10h]	;@7599D
	dec	word ptr es:[bx+2]	;@759A1
	pop	si	;@759A5
	pop	bp	;@759A6
	dec	bp	;@759A7
	ret	2	;@759A8
MOVE_TARGET_AFTER_JUMP:	inc	bp	;@759AB
	push	bp	;@759AC
	mov	bp, sp	;@759AD
	sub	sp, 6	;@759AF
	push	si	;@759B2
	push	di	;@759B3
	mov	si, word ptr [bp+4]	;@759B4
	push	si	;@759B7
	call	PREV_CODE_NODE	;@759B8
	mov	word ptr [bp-2], ax	;@759BB
	cmp	word ptr [bp-2], 0	;@759BE
	jne	@@1	;@759C2
	jmp	@@12	;@759C4
@@1:	mov	bx, word ptr [bp-2]	;@759C7
	mov	es, word ptr ds:[8870h]	;@759CA
	cmp	word ptr es:[bx+8], 1	;@759CE
	je	@@2	;@759D3
	jmp	@@12	;@759D5
@@2:	mov	es, word ptr ds:[8870h]	;@759D8
	mov	di, word ptr es:[si+0Ch]	;@759DC
	jmp	short @@5	;@759E0
@@3:	mov	es, word ptr ds:[8870h]	;@759E2
	cmp	word ptr es:[di+2], 0	;@759E6
	je	@@4	;@759EB
	jmp	@@12	;@759ED
@@4:	mov	es, word ptr ds:[8870h]	;@759F0
	cmp	word ptr es:[di+8], 1	;@759F4
	je	@@6	;@759F9
	mov	es, word ptr ds:[8870h]	;@759FB
	mov	di, word ptr es:[di+0Ch]	;@759FF
@@5:	or	di, di	;@75A03
	jne	@@3	;@75A05
@@6:	or	di, di	;@75A07
	jne	@@7	;@75A09
	jmp	@@12	;@75A0B
@@7:	cmp	di, word ptr [bp+6]	;@75A0E
	jne	@@10	;@75A11
@@8:	push	si	;@75A13
	call	NEXT_CODE_NODE	;@75A14
	mov	di, ax	;@75A17
	mov	es, word ptr ds:[8870h]	;@75A19
	cmp	word ptr es:[si+8], 0	;@75A1D
	je	@@9	;@75A22
	cmp	word ptr es:[si+8], 1	;@75A24
	je	@@9	;@75A29
	mov	bx, word ptr es:[si+10h]	;@75A2B
	dec	word ptr es:[bx+2]	;@75A2F
@@9:	push	si	;@75A33
	nop	;@75A34
	push	cs	;@75A35
	call	UNLINK_NODE_O171	;@75A36
	cmp	si, word ptr [bp+6]	;@75A39
	je	@@12	;@75A3C
	mov	si, di	;@75A3E
	jmp	@@8	;@75A40
@@10:	mov	bx, word ptr [bp+6]	;@75A42
	mov	es, word ptr ds:[8870h]	;@75A45
	mov	ax, word ptr es:[bx+0Ch]	;@75A49
	mov	word ptr [bp-6], ax	;@75A4D
	mov	ax, word ptr es:[di+0Ch]	;@75A50
	mov	word ptr [bp-4], ax	;@75A54
	mov	ax, word ptr es:[si+0Eh]	;@75A57
	mov	word ptr [bp-2], ax	;@75A5B
	mov	bx, word ptr [bp-2]	;@75A5E
	mov	ax, word ptr [bp-4]	;@75A61
	mov	word ptr es:[bx+0Ch], ax	;@75A64
	cmp	word ptr [bp-4], 0	;@75A68
	je	@@11	;@75A6C
	mov	bx, word ptr [bp-4]	;@75A6E
	mov	ax, word ptr [bp-2]	;@75A71
	mov	word ptr es:[bx+0Eh], ax	;@75A74
@@11:	mov	es, word ptr ds:[8870h]	;@75A78
	mov	ax, word ptr [bp-6]	;@75A7C
	mov	word ptr es:[di+0Ch], ax	;@75A7F
	mov	bx, word ptr [bp-6]	;@75A83
	mov	word ptr es:[bx+0Eh], di	;@75A86
	mov	bx, word ptr [bp+6]	;@75A8A
	mov	word ptr es:[bx+0Ch], si	;@75A8D
	mov	ax, word ptr [bp+6]	;@75A91
	mov	word ptr es:[si+0Eh], ax	;@75A94
	mov	word ptr es:[bx+8], 0	;@75A98
	mov	word ptr es:[bx+10h], 0	;@75A9E
@@12:	pop	di	;@75AA4
	pop	si	;@75AA5
	mov	sp, bp	;@75AA6
	pop	bp	;@75AA8
	dec	bp	;@75AA9
	ret	4	;@75AAA
MERGE_JUMP_OVER_JUMP:	inc	bp	;@75AAD
	push	bp	;@75AAE
	mov	bp, sp	;@75AAF
	dec	sp	;@75AB1
	dec	sp	;@75AB2
	push	si	;@75AB3
	push	di	;@75AB4
	mov	si, word ptr [bp+6]	;@75AB5
	mov	di, word ptr [bp+4]	;@75AB8
	push	di	;@75ABB
	call	NEXT_CODE_NODE	;@75ABC
	mov	word ptr [bp-2], ax	;@75ABF
	cmp	word ptr [bp-2], 0	;@75AC2
	je	@@1	;@75AC6
	mov	es, word ptr ds:[8870h]	;@75AC8
	mov	ax, word ptr es:[si+10h]	;@75ACC
	cmp	ax, word ptr [bp-2]	;@75AD0
	jne	@@1	;@75AD3
	mov	bx, word ptr [bp-2]	;@75AD5
	mov	es, word ptr ds:[8870h]	;@75AD8
	dec	word ptr es:[bx+2]	;@75ADC
	mov	ax, word ptr es:[di+10h]	;@75AE0
	mov	word ptr es:[si+10h], ax	;@75AE4
	mov	bx, word ptr es:[si+10h]	;@75AE8
	inc	word ptr es:[bx+2]	;@75AEC
	push	word ptr es:[si+8]	;@75AF0
	nop	;@75AF4
	push	cs	;@75AF5
	call	INVERT_JUMP_CONDITION_O171	;@75AF6
	mov	es, word ptr ds:[8870h]	;@75AF9
	mov	word ptr es:[si+8], ax	;@75AFD
	push	di	;@75B01
	nop	;@75B02
	push	cs	;@75B03
	call	UNLINK_NODE_O171	;@75B04
@@1:	pop	di	;@75B07
	pop	si	;@75B08
	mov	sp, bp	;@75B09
	pop	bp	;@75B0B
	dec	bp	;@75B0C
	ret	4	;@75B0D
INVERT_JUMP_CONDITION_O171:	push	bp	;@75B10
	mov	bp, sp	;@75B11
	push	si	;@75B13
	mov	si, word ptr [bp+6]	;@75B14
	mov	al, byte ptr [si+3934h]	;@75B17
	cbw	;@75B1B
	pop	si	;@75B1C
	pop	bp	;@75B1D
	retf	2	;@75B1E
RETARGET_JUMP:	inc	bp	;@75B21
	push	bp	;@75B22
	mov	bp, sp	;@75B23
	push	si	;@75B25
	mov	si, word ptr [bp+6]	;@75B26
	push	si	;@75B29
	call	DROP_TARGET_REF	;@75B2A
	mov	es, word ptr ds:[8870h]	;@75B2D
	mov	ax, word ptr [bp+4]	;@75B31
	mov	word ptr es:[si+10h], ax	;@75B34
	push	si	;@75B38
	call	ADD_TARGET_REF	;@75B39
	mov	word ptr ds:[8934h], 1	;@75B3C
	pop	si	;@75B42
	pop	bp	;@75B43
	dec	bp	;@75B44
	ret	4	;@75B45
UNLINK_NODE_O171:	push	bp	;@75B48
	mov	bp, sp	;@75B49
	push	si	;@75B4B
	mov	si, word ptr [bp+6]	;@75B4C
	cmp	si, word ptr ds:[88FCh]	;@75B4F
	jne	@@1	;@75B53
	mov	es, word ptr ds:[8870h]	;@75B55
	mov	ax, word ptr es:[si+0Ch]	;@75B59
	mov	word ptr ds:[88FCh], ax	;@75B5D
@@1:	cmp	si, word ptr ds:[88FEh]	;@75B60
	jne	@@2	;@75B64
	mov	es, word ptr ds:[8870h]	;@75B66
	mov	ax, word ptr es:[si+0Eh]	;@75B6A
	mov	word ptr ds:[88FEh], ax	;@75B6E
@@2:	push	si	;@75B71
	call	IS_JUMP_ONLY_BLOCK	;@75B72
	or	ax, ax	;@75B75
	je	@@3	;@75B77
	push	si	;@75B79
	call	DROP_TARGET_REF	;@75B7A
@@3:	mov	es, word ptr ds:[8870h]	;@75B7D
	cmp	word ptr es:[si+0Eh], 0	;@75B81
	je	@@4	;@75B86
	mov	ax, word ptr es:[si+0Ch]	;@75B88
	mov	bx, word ptr es:[si+0Eh]	;@75B8C
	mov	word ptr es:[bx+0Ch], ax	;@75B90
@@4:	mov	es, word ptr ds:[8870h]	;@75B94
	cmp	word ptr es:[si+0Ch], 0	;@75B98
	je	@@5	;@75B9D
	mov	ax, word ptr es:[si+0Eh]	;@75B9F
	mov	bx, word ptr es:[si+0Ch]	;@75BA3
	mov	word ptr es:[bx+0Eh], ax	;@75BA7
@@5:	mov	word ptr ds:[8934h], 1	;@75BAB
	pop	si	;@75BB1
	pop	bp	;@75BB2
	retf	2	;@75BB3
NEXT_CODE_NODE:	inc	bp	;@75BB6
	push	bp	;@75BB7
	mov	bp, sp	;@75BB8
	push	si	;@75BBA
	mov	si, word ptr [bp+4]	;@75BBB
@@1:	mov	es, word ptr ds:[8870h]	;@75BBE
	mov	si, word ptr es:[si+0Ch]	;@75BC2
	or	si, si	;@75BC6
	jne	@@2	;@75BC8
	jmp	short @@3	;@75BCA
@@2:	mov	es, word ptr ds:[8870h]	;@75BCC
	mov	ax, word ptr es:[si]	;@75BD0
	cmp	ax, 1	;@75BD3
	je	@@1	;@75BD6
	cmp	ax, 2	;@75BD8
	je	@@1	;@75BDB
	jmp	short @@3	;@75BDD
@@3:	mov	ax, si	;@75BDF
	pop	si	;@75BE1
	pop	bp	;@75BE2
	dec	bp	;@75BE3
	ret	2	;@75BE4
PREV_CODE_NODE:	inc	bp	;@75BE7
	push	bp	;@75BE8
	mov	bp, sp	;@75BE9
	push	si	;@75BEB
	mov	si, word ptr [bp+4]	;@75BEC
@@1:	mov	es, word ptr ds:[8870h]	;@75BEF
	mov	si, word ptr es:[si+0Eh]	;@75BF3
	or	si, si	;@75BF7
	jne	@@2	;@75BF9
	jmp	short @@3	;@75BFB
@@2:	mov	es, word ptr ds:[8870h]	;@75BFD
	mov	ax, word ptr es:[si]	;@75C01
	cmp	ax, 1	;@75C04
	je	@@1	;@75C07
	cmp	ax, 2	;@75C09
	je	@@1	;@75C0C
	jmp	short @@3	;@75C0E
@@3:	mov	ax, si	;@75C10
	pop	si	;@75C12
	pop	bp	;@75C13
	dec	bp	;@75C14
	ret	2	;@75C15
O171	ends

G75C18	segment byte public 'CODE'
	db	3Bh, 1, 8, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@75C18
	db	0, 0, 0
G75C18	ends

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
	end
