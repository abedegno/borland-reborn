	.286p
	locals
S0000	segment at 0
	org	38Bh
PM_0038B	label	far
	org	3A9h
PM_003A9	label	far
S0000	ends
S0020	segment at 20h
	org	10Dh
PM_0061D	label	far
S0020	ends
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
S0170	segment at 170h
	org	8
PM_0AAD8	label	far
S0170	ends
S01D8	segment at 1D8h
	org	2Ah
PM_0AC1A	label	far
S01D8	ends
S01F8	segment at 1F8h
	org	25h
PM_0ACD5	label	far
	org	2Ah
PM_0ACDA_1F8	label	far
	org	61h
PM_0AD11	label	far
S01F8	ends
S0210	segment at 210h
	org	20h
PM_0AD10	label	far
	org	25h
PM_0AD15	label	far
	org	2Fh
PM_0AD1F	label	far
S0210	ends
S0238	segment at 238h
	org	25h
PM_0ADB5	label	far
	org	2Fh
PM_0ADBF	label	far
	org	34h
PM_0ADC4	label	far
	org	43h
PM_0ADD3	label	far
	org	4Dh
PM_0ADDD	label	far
	org	5Ch
PM_0ADEC	label	far
	org	84h
PM_0AE14	label	far
	org	98h
PM_0AE28	label	far
	org	0A2h
PM_0AE32	label	far
	org	0B6h
PM_0AE46	label	far
	org	0C0h
PM_0AE50_238	label	far
	org	0C5h
PM_0AE55_238	label	far
	org	0CAh
PM_0AE5A_238	label	far
	org	0DEh
PM_0AE6E_238	label	far
	org	0EDh
PM_0AE7D	label	far
S0238	ends
S0288	segment at 288h
	org	2Ah
PM_0AECA	label	far
	org	3Eh
PM_0AEDE	label	far
	org	48h
PM_0AEE8	label	far
S0288	ends
S02C8	segment at 2C8h
	org	20h
PM_0B280	label	far
	org	39h
PM_0B299	label	far
	org	48h
PM_0B2A8	label	far
S02C8	ends
S02D8	segment at 2D8h
	org	25h
PM_0B3A5	label	far
	org	2Fh
PM_0B3AF_2D8	label	far
	org	39h
PM_0B3B9	label	far
	org	3Eh
PM_0B3BE	label	far
	org	43h
PM_0B3C3	label	far
	org	61h
PM_0B3E1	label	far
	org	66h
PM_0B3E6	label	far
	org	6Bh
PM_0B3EB	label	far
	org	7Fh
PM_0B3FF	label	far
	org	84h
PM_0B404	label	far
	org	8Eh
PM_0B40E	label	far
	org	93h
PM_0B413	label	far
	org	0ACh
PM_0B42C	label	far
	org	0B6h
PM_0B436	label	far
	org	0BBh
PM_0B43B	label	far
	org	0C0h
PM_0B440	label	far
	org	0C5h
PM_0B445	label	far
	org	0CAh
PM_0B44A	label	far
	org	0CFh
PM_0B44F	label	far
S02D8	ends
S0328	segment at 328h
	org	7Fh
PM_0B71F	label	far
	org	0C5h
PM_0B765	label	far
S0328	ends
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
S0480	segment at 480h
	org	52h
PM_0C212	label	far
S0480	ends
S0490	segment at 490h
	org	34h
PM_0C2F4	label	far
	org	39h
PM_0C2F9	label	far
	org	43h
PM_0C303	label	far
S0490	ends
S04C8	segment at 4C8h
	org	43h
PM_0C3E3	label	far
	org	52h
PM_0C3F2	label	far
S04C8	ends
S04E0	segment at 4E0h
	org	2Ah
PM_0C44A	label	far
S04E0	ends
S0540	segment at 540h
	org	2Fh
PM_0C5BF	label	far
S0540	ends
S0598	segment at 598h
	org	39h
PM_0C729	label	far
	org	3Eh
PM_0C72E	label	far
S0598	ends
S05A0	segment at 5A0h
	org	25h
PM_0C755	label	far
	org	34h
PM_0C764	label	far
S05A0	ends

O166	segment para public 'CODE'
	assume	cs:O166
STRIP_REFERENCE:	inc	bp	;@72A40
	push	bp	;@72A41
	mov	bp, sp	;@72A42
	push	si	;@72A44
	mov	si, word ptr [bp+4]	;@72A45
	mov	es, word ptr ds:[83A2h]	;@72A48
	mov	bx, word ptr es:[si+8]	;@72A4C
	mov	es, word ptr ds:[65B6h]	;@72A50
	mov	bx, word ptr es:[bx]	;@72A54
	test	byte ptr [bx+9EAh], 14h	;@72A57
	je	@@1	;@72A5C
	mov	es, word ptr ds:[83A2h]	;@72A5E
	mov	bx, word ptr es:[si+8]	;@72A62
	mov	es, word ptr ds:[65B6h]	;@72A66
	test	byte ptr es:[bx+2], 20h	;@72A6A
	je	@@1	;@72A6F
	mov	es, word ptr ds:[83A2h]	;@72A71
	mov	bx, word ptr es:[si+8]	;@72A75
	mov	es, word ptr ds:[65B6h]	;@72A79
	push	word ptr es:[bx+7]	;@72A7D
	mov	es, word ptr ds:[83A2h]	;@72A81
	mov	bx, word ptr es:[si+8]	;@72A85
	mov	es, word ptr ds:[65B6h]	;@72A89
	push	word ptr es:[bx]	;@72A8D
	mov	al, 0	;@72A90
	push	ax	;@72A92
	call	far ptr PM_0AD15	;@72A93
	mov	es, word ptr ds:[83A2h]	;@72A98
	mov	word ptr es:[si+8], ax	;@72A9C
@@1:	mov	ax, si	;@72AA0
	pop	si	;@72AA2
	pop	bp	;@72AA3
	dec	bp	;@72AA4
	ret	2	;@72AA5
MAKE_REFERENCE_O166:	push	bp	;@72AA8
	mov	bp, sp	;@72AA9
	push	si	;@72AAB
	push	di	;@72AAC
	mov	si, word ptr [bp+6]	;@72AAD
	mov	es, word ptr ds:[83A2h]	;@72AB0
	mov	bx, word ptr es:[si+8]	;@72AB4
	mov	es, word ptr ds:[65B6h]	;@72AB8
	mov	bx, word ptr es:[bx]	;@72ABC
	test	byte ptr [bx+9EAh], 14h	;@72ABF
	je	@@1	;@72AC4
	mov	es, word ptr ds:[83A2h]	;@72AC6
	mov	bx, word ptr es:[si+8]	;@72ACA
	mov	es, word ptr ds:[65B6h]	;@72ACE
	mov	al, byte ptr es:[bx+2]	;@72AD2
	mov	ah, 0	;@72AD6
	test	ax, 20h	;@72AD8
	jne	@@1	;@72ADB
	mov	es, word ptr ds:[83A2h]	;@72ADD
	mov	di, word ptr es:[si+8]	;@72AE1
	mov	es, word ptr ds:[65B6h]	;@72AE5
	push	word ptr es:[di+7]	;@72AE9
	push	word ptr es:[di]	;@72AED
	mov	al, 1	;@72AF0
	push	ax	;@72AF2
	call	far ptr PM_0AD15	;@72AF3
	mov	es, word ptr ds:[83A2h]	;@72AF8
	mov	word ptr es:[si+8], ax	;@72AFC
	mov	es, word ptr ds:[65B6h]	;@72B00
	mov	al, byte ptr es:[di+0Dh]	;@72B04
	mov	es, word ptr ds:[83A2h]	;@72B08
	mov	bx, word ptr es:[si+8]	;@72B0C
	mov	es, word ptr ds:[65B6h]	;@72B10
	mov	byte ptr es:[bx+0Dh], al	;@72B14
	mov	ax, word ptr es:[di+9]	;@72B18
	mov	es, word ptr ds:[83A2h]	;@72B1C
	mov	bx, word ptr es:[si+8]	;@72B20
	mov	es, word ptr ds:[65B6h]	;@72B24
	mov	word ptr es:[bx+9], ax	;@72B28
@@1:	mov	ax, si	;@72B2C
	pop	di	;@72B2E
	pop	si	;@72B2F
	pop	bp	;@72B30
	retf	2	;@72B31
DEREF_REFERENCE_EXPR_O166:	push	bp	;@72B34
	mov	bp, sp	;@72B35
	dec	sp	;@72B37
	dec	sp	;@72B38
	push	si	;@72B39
	mov	si, word ptr [bp+6]	;@72B3A
	or	si, si	;@72B3D
	jne	@@1	;@72B3F
	jmp	@@5	;@72B41
@@1:	mov	es, word ptr ds:[83A2h]	;@72B44
	cmp	word ptr es:[si], 1	;@72B48
	jne	@@2	;@72B4C
	mov	bx, word ptr es:[si+0Ah]	;@72B4E
	mov	es, word ptr ds:[662Ch]	;@72B52
	mov	al, byte ptr es:[bx+7]	;@72B56
	mov	ah, 0	;@72B5A
	sar	ax, 1	;@72B5C
	sar	ax, 1	;@72B5E
	sar	ax, 1	;@72B60
	cmp	ax, 0Eh	;@72B62
	jne	@@2	;@72B65
	mov	ax, 54h	;@72B67
	push	ax	;@72B6A
	push	si	;@72B6B
	call	far ptr PM_0B44F	;@72B6C
	jmp	@@6	;@72B71
@@2:	mov	es, word ptr ds:[83A2h]	;@72B74
	mov	bx, word ptr es:[si+8]	;@72B78
	mov	es, word ptr ds:[65B6h]	;@72B7C
	mov	bx, word ptr es:[bx]	;@72B80
	test	byte ptr [bx+9EAh], 14h	;@72B83
	je	@@5	;@72B88
	mov	es, word ptr ds:[83A2h]	;@72B8A
	mov	bx, word ptr es:[si+8]	;@72B8E
	mov	es, word ptr ds:[65B6h]	;@72B92
	test	byte ptr es:[bx+2], 20h	;@72B96
	je	@@5	;@72B9B
	mov	es, word ptr ds:[83A2h]	;@72B9D
	mov	bx, word ptr es:[si+8]	;@72BA1
	mov	es, word ptr ds:[65B6h]	;@72BA5
	mov	bx, word ptr es:[bx]	;@72BA9
	test	byte ptr [bx+9EAh], 14h	;@72BAC
	je	@@3	;@72BB1
	mov	es, word ptr ds:[83A2h]	;@72BB3
	mov	bx, word ptr es:[si+8]	;@72BB7
	mov	es, word ptr ds:[65B6h]	;@72BBB
	mov	bx, word ptr es:[bx+7]	;@72BBF
	cmp	word ptr es:[bx], 12h	;@72BC3
	je	@@5	;@72BC7
@@3:	mov	es, word ptr ds:[83A2h]	;@72BC9
	cmp	word ptr es:[si], 32h	;@72BCD
	jne	@@4	;@72BD1
	mov	bx, word ptr es:[si+8]	;@72BD3
	mov	es, word ptr ds:[65B6h]	;@72BD7
	mov	ax, word ptr es:[bx+7]	;@72BDB
	mov	es, word ptr ds:[83A2h]	;@72BDF
	mov	bx, word ptr es:[si+0Ah]	;@72BE3
	cmp	ax, word ptr es:[bx+8]	;@72BE7
	jne	@@4	;@72BEB
	mov	ax, word ptr es:[si+0Ah]	;@72BED
	mov	word ptr [bp-2], ax	;@72BF1
	push	si	;@72BF4
	call	far ptr PM_0B3EB	;@72BF5
	mov	si, word ptr [bp-2]	;@72BFA
	jmp	short @@5	;@72BFD
@@4:	push	si	;@72BFF
	call	far ptr PM_0AD11	;@72C00
	mov	si, ax	;@72C05
@@5:	mov	ax, si	;@72C07
@@6:	pop	si	;@72C09
	mov	sp, bp	;@72C0A
	pop	bp	;@72C0C
	retf	2	;@72C0D
MAKE_VBASE_POINTER_EXPR:	push	bp	;@72C10
	mov	bp, sp	;@72C11
	dec	sp	;@72C13
	dec	sp	;@72C14
	push	word ptr [bp+6]	;@72C15
	xor	ax, ax	;@72C18
	push	ax	;@72C1A
	mov	al, 0	;@72C1B
	push	ax	;@72C1D
	call	far ptr PM_0AD15	;@72C1E
	push	ax	;@72C23
	xor	ax, ax	;@72C24
	push	ax	;@72C26
	mov	al, 0	;@72C27
	push	ax	;@72C29
	call	far ptr PM_0AD15	;@72C2A
	mov	word ptr [bp-2], ax	;@72C2F
	mov	ax, 18h	;@72C32
	push	ax	;@72C35
	push	word ptr [bp-2]	;@72C36
	xor	ax, ax	;@72C39
	push	ax	;@72C3B
	call	far ptr PM_0B404	;@72C3C
	push	ax	;@72C41
	call	far ptr PM_0B3AF_2D8	;@72C42
	mov	sp, bp	;@72C47
	pop	bp	;@72C49
	retf	2	;@72C4A
BUILD_BASE_ADJUST_EXPR:	push	bp	;@72C4D
	mov	bp, sp	;@72C4E
	dec	sp	;@72C50
	dec	sp	;@72C51
	push	si	;@72C52
	push	di	;@72C53
	mov	si, word ptr [bp+0Ah]	;@72C54
	mov	di, word ptr [bp+6]	;@72C57
	push	word ptr ds:[6618h]	;@72C5A
	push	di	;@72C5E
	call	far ptr PM_0B404	;@72C5F
	mov	di, ax	;@72C64
	cmp	word ptr [bp+8], 0	;@72C66
	je	@@1	;@72C6A
	mov	ax, 16h	;@72C6C
	push	ax	;@72C6F
	push	di	;@72C70
	push	word ptr ds:[60E4h]	;@72C71
	mov	ax, word ptr [bp+8]	;@72C75
	cwd	;@72C78
	push	dx	;@72C79
	push	ax	;@72C7A
	call	far ptr PM_0B445	;@72C7B
	push	ax	;@72C80
	call	far ptr PM_0B43B	;@72C81
	mov	di, ax	;@72C86
@@1:	or	si, si	;@72C88
	jne	@@2	;@72C8A
	mov	ax, di	;@72C8C
	jmp	short @@5	;@72C8E
@@2:	mov	word ptr [bp-2], si	;@72C90
	jmp	short @@4	;@72C93
@@3:	mov	es, word ptr ds:[83A2h]	;@72C95
	mov	si, word ptr es:[si+0Ah]	;@72C99
@@4:	mov	es, word ptr ds:[83A2h]	;@72C9D
	cmp	word ptr es:[si], 35h	;@72CA1
	jne	@@3	;@72CA5
	cmp	word ptr es:[si+0Ah], 0	;@72CA7
	jne	@@3	;@72CAC
	mov	word ptr es:[si+0Ah], di	;@72CAE
	mov	ax, word ptr [bp-2]	;@72CB2
@@5:	pop	di	;@72CB5
	pop	si	;@72CB6
	mov	sp, bp	;@72CB7
	pop	bp	;@72CB9
	retf	6	;@72CBA
ACCUMULATE_BASE_OFFSET:	push	bp	;@72CBD
	mov	bp, sp	;@72CBE
	push	si	;@72CC0
	push	di	;@72CC1
	mov	di, word ptr [bp+14h]	;@72CC2
	les	bx, dword ptr [bp+6]	;@72CC5
	mov	byte ptr es:[bx], 0	;@72CC8
	cmp	word ptr [bp+12h], di	;@72CCC
	jne	@@1	;@72CCF
	jmp	@@7	;@72CD1
@@1:	mov	bx, word ptr [bp+12h]	;@72CD4
	mov	es, word ptr ds:[65B6h]	;@72CD7
	mov	bx, word ptr es:[bx+5]	;@72CDB
	mov	es, word ptr ds:[615Ah]	;@72CDF
	mov	si, word ptr es:[bx+0Ch]	;@72CE3
	mov	es, word ptr ds:[6624h]	;@72CE7
	mov	word ptr es:[2], di	;@72CEB
	jmp	short @@3	;@72CF0
@@2:	push	di	;@72CF2
	mov	es, word ptr ds:[6624h]	;@72CF3
	push	word ptr es:[si+2]	;@72CF7
	push	word ptr [bp+10h]	;@72CFB
	push	word ptr [bp+0Eh]	;@72CFE
	push	word ptr [bp+0Ch]	;@72D01
	push	word ptr [bp+0Ah]	;@72D04
	push	word ptr [bp+8]	;@72D07
	push	word ptr [bp+6]	;@72D0A
	push	cs	;@72D0D
	call	ACCUMULATE_BASE_OFFSET	;@72D0E
	les	bx, dword ptr [bp+6]	;@72D11
	cmp	byte ptr es:[bx], 0	;@72D14
	jne	@@4	;@72D18
	mov	es, word ptr ds:[6624h]	;@72D1A
	mov	si, word ptr es:[si]	;@72D1E
@@3:	mov	es, word ptr ds:[6624h]	;@72D21
	mov	bx, word ptr es:[si+2]	;@72D25
	mov	es, word ptr ds:[65B6h]	;@72D29
	mov	ax, word ptr es:[bx+5]	;@72D2D
	cmp	ax, word ptr es:[di+5]	;@72D31
	jne	@@2	;@72D35
@@4:	or	si, si	;@72D37
	jne	@@5	;@72D39
	les	bx, dword ptr [bp+6]	;@72D3B
	mov	byte ptr es:[bx], 0	;@72D3E
	jmp	short @@8	;@72D42
@@5:	mov	es, word ptr ds:[6624h]	;@72D44
	cmp	byte ptr es:[si+7], 0	;@72D48
	je	@@6	;@72D4D
	les	bx, dword ptr [bp+0Ah]	;@72D4F
	push	word ptr es:[bx]	;@72D52
	les	bx, dword ptr [bp+0Eh]	;@72D55
	push	word ptr es:[bx]	;@72D58
	mov	es, word ptr ds:[6624h]	;@72D5B
	push	word ptr es:[si+2]	;@72D5F
	push	cs	;@72D63
	call	MAKE_VBASE_POINTER_EXPR	;@72D64
	push	ax	;@72D67
	push	cs	;@72D68
	call	BUILD_BASE_ADJUST_EXPR	;@72D69
	les	bx, dword ptr [bp+0Ah]	;@72D6C
	mov	word ptr es:[bx], ax	;@72D6F
	les	bx, dword ptr [bp+0Eh]	;@72D72
	mov	word ptr es:[bx], 0	;@72D75
@@6:	mov	es, word ptr ds:[6624h]	;@72D7A
	push	es	;@72D7E
	les	bx, dword ptr [bp+0Eh]	;@72D7F
	mov	ax, word ptr es:[bx]	;@72D82
	pop	es	;@72D85
	add	ax, word ptr es:[si+4]	;@72D86
	mov	es, word ptr [bp+10h]	;@72D8A
	mov	word ptr es:[bx], ax	;@72D8D
@@7:	les	bx, dword ptr [bp+6]	;@72D90
	mov	byte ptr es:[bx], 1	;@72D93
@@8:	pop	di	;@72D97
	pop	si	;@72D98
	pop	bp	;@72D99
	retf	10h	;@72D9A
CONVERT_DERIVED_TO_BASE_O166:	push	bp	;@72D9D
	mov	bp, sp	;@72D9E
	sub	sp, 0Ah	;@72DA0
	push	si	;@72DA3
	push	di	;@72DA4
	mov	si, word ptr [bp+0Ch]	;@72DA5
	mov	di, word ptr [bp+0Ah]	;@72DA8
	cmp	di, word ptr [bp+0Eh]	;@72DAB
	jne	@@1	;@72DAE
	jmp	@@10	;@72DB0
@@1:	cmp	byte ptr [bp+8], 0	;@72DB3
	je	@@2	;@72DB7
	mov	byte ptr [bp+6], 0	;@72DB9
@@2:	mov	word ptr [bp-2], 0	;@72DBD
	mov	word ptr [bp-4], 0	;@72DC2
	push	di	;@72DC7
	or	si, si	;@72DC8
	jne	@@3	;@72DCA
	mov	ax, word ptr [bp+0Eh]	;@72DCC
	jmp	short @@4	;@72DCF
@@3:	mov	ax, si	;@72DD1
@@4:	push	ax	;@72DD3
	push	ss	;@72DD4
	lea	ax, [bp-2]	;@72DD5
	push	ax	;@72DD8
	push	ss	;@72DD9
	lea	ax, [bp-4]	;@72DDA
	push	ax	;@72DDD
	push	ss	;@72DDE
	lea	ax, [bp-5]	;@72DDF
	push	ax	;@72DE2
	push	cs	;@72DE3
	call	ACCUMULATE_BASE_OFFSET	;@72DE4
	or	si, si	;@72DE7
	je	@@5	;@72DE9
	push	si	;@72DEB
	push	word ptr [bp+0Eh]	;@72DEC
	push	ss	;@72DEF
	lea	ax, [bp-2]	;@72DF0
	push	ax	;@72DF3
	push	ss	;@72DF4
	lea	ax, [bp-4]	;@72DF5
	push	ax	;@72DF8
	push	ss	;@72DF9
	lea	ax, [bp-5]	;@72DFA
	push	ax	;@72DFD
	push	cs	;@72DFE
	call	ACCUMULATE_BASE_OFFSET	;@72DFF
@@5:	cmp	word ptr [bp-2], 0	;@72E02
	jne	@@6	;@72E06
	cmp	word ptr [bp-4], 0	;@72E08
	jne	@@6	;@72E0C
	jmp	@@9	;@72E0E
@@6:	push	word ptr [bp+10h]	;@72E11
	call	STRIP_REFERENCE	;@72E14
	mov	word ptr [bp+10h], ax	;@72E17
	mov	word ptr [bp-0Ah], 0	;@72E1A
	cmp	byte ptr [bp+6], 0	;@72E1F
	je	@@7	;@72E23
	push	ss	;@72E25
	lea	ax, [bp+10h]	;@72E26
	push	ax	;@72E29
	push	ss	;@72E2A
	lea	ax, [bp-0Ah]	;@72E2B
	push	ax	;@72E2E
	call	far ptr PM_0B3E1	;@72E2F
@@7:	push	word ptr [bp-4]	;@72E34
	push	word ptr [bp-2]	;@72E37
	push	word ptr [bp+10h]	;@72E3A
	push	cs	;@72E3D
	call	BUILD_BASE_ADJUST_EXPR	;@72E3E
	mov	word ptr [bp-8], ax	;@72E41
	cmp	byte ptr [bp+6], 0	;@72E44
	je	@@8	;@72E48
	mov	ax, 20h	;@72E4A
	push	ax	;@72E4D
	push	word ptr [bp+10h]	;@72E4E
	call	far ptr PM_0B3E6	;@72E51
	push	ax	;@72E56
	push	word ptr [bp-8]	;@72E57
	push	word ptr ds:[6618h]	;@72E5A
	push	word ptr [bp+10h]	;@72E5E
	call	far ptr PM_0B3E6	;@72E61
	push	ax	;@72E66
	call	far ptr PM_0B404	;@72E67
	push	ax	;@72E6C
	call	far ptr PM_0B3B9	;@72E6D
	mov	word ptr [bp-8], ax	;@72E72
@@8:	push	word ptr [bp-0Ah]	;@72E75
	push	di	;@72E78
	xor	ax, ax	;@72E79
	push	ax	;@72E7B
	mov	al, 0	;@72E7C
	push	ax	;@72E7E
	call	far ptr PM_0AD15	;@72E7F
	push	ax	;@72E84
	push	word ptr [bp-8]	;@72E85
	call	far ptr PM_0B404	;@72E88
	push	ax	;@72E8D
	call	far ptr PM_0B3A5	;@72E8E
	mov	word ptr [bp+10h], ax	;@72E93
	push	word ptr [bp+10h]	;@72E96
	xor	ax, ax	;@72E99
	push	ax	;@72E9B
	push	ax	;@72E9C
	call	far ptr PM_0AC1A	;@72E9D
	mov	word ptr [bp+10h], ax	;@72EA2
	cmp	byte ptr [bp+8], 0	;@72EA5
	je	@@10	;@72EA9
	push	word ptr [bp+10h]	;@72EAB
	push	cs	;@72EAE
	call	MAKE_REFERENCE_O166	;@72EAF
	mov	word ptr [bp+10h], ax	;@72EB2
	jmp	short @@10	;@72EB5
@@9:	push	di	;@72EB7
	xor	ax, ax	;@72EB8
	push	ax	;@72EBA
	mov	al, byte ptr [bp+8]	;@72EBB
	push	ax	;@72EBE
	call	far ptr PM_0AD15	;@72EBF
	push	ax	;@72EC4
	push	word ptr [bp+10h]	;@72EC5
	call	far ptr PM_0B404	;@72EC8
	push	ax	;@72ECD
	call	far ptr PM_0ACD5	;@72ECE
	mov	word ptr [bp+10h], ax	;@72ED3
@@10:	mov	ax, word ptr [bp+10h]	;@72ED6
	pop	di	;@72ED9
	pop	si	;@72EDA
	mov	sp, bp	;@72EDB
	pop	bp	;@72EDD
	retf	0Ch	;@72EDE
CONVERT_BASE_TO_DERIVED_O166:	push	bp	;@72EE1
	mov	bp, sp	;@72EE2
	sub	sp, 8	;@72EE4
	push	si	;@72EE7
	push	di	;@72EE8
	mov	si, word ptr [bp+8]	;@72EE9
	mov	word ptr [bp-2], 0	;@72EEC
	mov	word ptr [bp-4], 0	;@72EF1
	push	word ptr [bp+0Ah]	;@72EF6
	push	si	;@72EF9
	push	ss	;@72EFA
	lea	ax, [bp-2]	;@72EFB
	push	ax	;@72EFE
	push	ss	;@72EFF
	lea	ax, [bp-4]	;@72F00
	push	ax	;@72F03
	push	ss	;@72F04
	lea	ax, [bp-5]	;@72F05
	push	ax	;@72F08
	push	cs	;@72F09
	call	ACCUMULATE_BASE_OFFSET	;@72F0A
	cmp	word ptr [bp-2], 0	;@72F0D
	jne	@@1	;@72F11
	jmp	@@3	;@72F13
@@1:	push	word ptr [bp+0Ch]	;@72F16
	call	STRIP_REFERENCE	;@72F19
	mov	word ptr [bp+0Ch], ax	;@72F1C
	push	ss	;@72F1F
	lea	ax, [bp+0Ch]	;@72F20
	push	ax	;@72F23
	push	ss	;@72F24
	lea	ax, [bp-8]	;@72F25
	push	ax	;@72F28
	call	far ptr PM_0B3E1	;@72F29
	xor	ax, ax	;@72F2E
	push	ax	;@72F30
	mov	ax, word ptr [bp-2]	;@72F31
	neg	ax	;@72F34
	push	ax	;@72F36
	push	word ptr [bp+0Ch]	;@72F37
	push	cs	;@72F3A
	call	BUILD_BASE_ADJUST_EXPR	;@72F3B
	mov	di, ax	;@72F3E
	mov	al, byte ptr [bp+6]	;@72F40
	mov	ah, 0	;@72F43
	or	ax, ax	;@72F45
	jne	@@2	;@72F47
	mov	ax, 20h	;@72F49
	push	ax	;@72F4C
	push	word ptr [bp+0Ch]	;@72F4D
	call	far ptr PM_0B3E6	;@72F50
	push	ax	;@72F55
	push	di	;@72F56
	push	word ptr ds:[6618h]	;@72F57
	push	word ptr [bp+0Ch]	;@72F5B
	call	far ptr PM_0B3E6	;@72F5E
	push	ax	;@72F63
	call	far ptr PM_0B404	;@72F64
	push	ax	;@72F69
	call	far ptr PM_0B3B9	;@72F6A
	mov	di, ax	;@72F6F
@@2:	push	word ptr [bp-8]	;@72F71
	push	si	;@72F74
	xor	ax, ax	;@72F75
	push	ax	;@72F77
	mov	al, 0	;@72F78
	push	ax	;@72F7A
	call	far ptr PM_0AD15	;@72F7B
	push	ax	;@72F80
	push	di	;@72F81
	call	far ptr PM_0B404	;@72F82
	push	ax	;@72F87
	call	far ptr PM_0B3A5	;@72F88
	mov	word ptr [bp+0Ch], ax	;@72F8D
	push	word ptr [bp+0Ch]	;@72F90
	xor	ax, ax	;@72F93
	push	ax	;@72F95
	push	ax	;@72F96
	call	far ptr PM_0AC1A	;@72F97
	mov	word ptr [bp+0Ch], ax	;@72F9C
	cmp	byte ptr [bp+6], 0	;@72F9F
	je	@@4	;@72FA3
	push	word ptr [bp+0Ch]	;@72FA5
	push	cs	;@72FA8
	call	MAKE_REFERENCE_O166	;@72FA9
	mov	word ptr [bp+0Ch], ax	;@72FAC
	jmp	short @@4	;@72FAF
@@3:	push	si	;@72FB1
	xor	ax, ax	;@72FB2
	push	ax	;@72FB4
	mov	al, byte ptr [bp+6]	;@72FB5
	push	ax	;@72FB8
	call	far ptr PM_0AD15	;@72FB9
	push	ax	;@72FBE
	push	word ptr [bp+0Ch]	;@72FBF
	call	far ptr PM_0B404	;@72FC2
	push	ax	;@72FC7
	call	far ptr PM_0ACD5	;@72FC8
	mov	word ptr [bp+0Ch], ax	;@72FCD
@@4:	mov	ax, word ptr [bp+0Ch]	;@72FD0
	pop	di	;@72FD3
	pop	si	;@72FD4
	mov	sp, bp	;@72FD5
	pop	bp	;@72FD7
	retf	8	;@72FD8
ADJUST_MEMBER_FUNC_PTR_BASE_O166:	push	bp	;@72FDB
	mov	bp, sp	;@72FDC
	sub	sp, 0Ah	;@72FDE
	push	si	;@72FE1
	push	di	;@72FE2
	mov	si, word ptr [bp+0Ch]	;@72FE3
	mov	word ptr [bp-4], 0	;@72FE6
	mov	word ptr [bp-6], 0	;@72FEB
	mov	byte ptr [bp-7], 0	;@72FF0
	mov	es, word ptr ds:[83A2h]	;@72FF4
	mov	ax, word ptr es:[si+8]	;@72FF8
	mov	word ptr [bp-2], ax	;@72FFC
	mov	di, si	;@72FFF
	mov	si, word ptr es:[di+0Ah]	;@73001
	push	di	;@73005
	call	far ptr PM_0B3EB	;@73006
	push	word ptr [bp+0Ah]	;@7300B
	push	word ptr [bp+8]	;@7300E
	mov	al, 0	;@73011
	push	ax	;@73013
	call	far ptr PM_0AE32	;@73014
	or	al, al	;@73019
	je	@@1	;@7301B
	push	word ptr [bp+0Ah]	;@7301D
	push	word ptr [bp+8]	;@73020
	push	ss	;@73023
	lea	ax, [bp-4]	;@73024
	push	ax	;@73027
	push	ss	;@73028
	lea	ax, [bp-6]	;@73029
	push	ax	;@7302C
	push	ss	;@7302D
	lea	ax, [bp-7]	;@7302E
	push	ax	;@73031
	push	cs	;@73032
	call	ACCUMULATE_BASE_OFFSET	;@73033
	jmp	short @@2	;@73036
@@1:	push	word ptr [bp+8]	;@73038
	push	word ptr [bp+0Ah]	;@7303B
	push	ss	;@7303E
	lea	ax, [bp-4]	;@7303F
	push	ax	;@73042
	push	ss	;@73043
	lea	ax, [bp-6]	;@73044
	push	ax	;@73047
	push	ss	;@73048
	lea	ax, [bp-7]	;@73049
	push	ax	;@7304C
	push	cs	;@7304D
	call	ACCUMULATE_BASE_OFFSET	;@7304E
	mov	ax, word ptr [bp-4]	;@73051
	neg	ax	;@73054
	mov	word ptr [bp-4], ax	;@73056
@@2:	cmp	word ptr [bp-4], 0	;@73059
	jne	@@3	;@7305D
	jmp	@@7	;@7305F
@@3:	mov	es, word ptr ds:[83A2h]	;@73062
	cmp	word ptr es:[si], 48h	;@73066
	jne	@@4	;@7306A
	mov	ax, word ptr [bp-4]	;@7306C
	add	word ptr es:[si+0Ah], ax	;@7306F
	jmp	@@7	;@73073
@@4:	cmp	word ptr [bp+6], 0	;@73076
	je	@@5	;@7307A
	push	word ptr [bp+6]	;@7307C
	call	far ptr PM_0B42C	;@7307F
	mov	ah, 0	;@73084
	or	ax, ax	;@73086
	jne	@@6	;@73088
@@5:	push	word ptr [bp-2]	;@7308A
	call	far ptr PM_0B440	;@7308D
	push	ax	;@73092
	call	far ptr PM_0B413	;@73093
	push	ax	;@73098
	xor	ax, ax	;@73099
	push	ax	;@7309B
	push	ax	;@7309C
	call	far ptr PM_0AC1A	;@7309D
	mov	word ptr [bp+6], ax	;@730A2
@@6:	push	word ptr [bp+6]	;@730A5
	call	far ptr PM_0B3E6	;@730A8
	mov	di, ax	;@730AD
	mov	es, word ptr ds:[83A2h]	;@730AF
	mov	ax, word ptr es:[si+8]	;@730B3
	mov	word ptr es:[di+8], ax	;@730B7
	mov	ax, 0Bh	;@730BB
	push	ax	;@730BE
	push	di	;@730BF
	push	si	;@730C0
	call	far ptr PM_0B43B	;@730C1
	mov	si, ax	;@730C6
	push	word ptr [bp+6]	;@730C8
	call	far ptr PM_0B3E6	;@730CB
	mov	di, ax	;@730D0
	mov	es, word ptr ds:[83A2h]	;@730D2
	mov	ax, word ptr ds:[6378h]	;@730D6
	mov	word ptr es:[di+8], ax	;@730D9
	mov	ax, 2Fh	;@730DD
	push	ax	;@730E0
	push	di	;@730E1
	push	word ptr ds:[64A4h]	;@730E2
	call	far ptr PM_0B3FF	;@730E6
	push	ax	;@730EB
	call	far ptr PM_0B43B	;@730EC
	mov	di, ax	;@730F1
	mov	ax, 20h	;@730F3
	push	ax	;@730F6
	push	word ptr [bp+6]	;@730F7
	call	far ptr PM_0B3E6	;@730FA
	push	ax	;@730FF
	push	word ptr ds:[60E4h]	;@73100
	mov	ax, word ptr [bp-4]	;@73104
	cwd	;@73107
	push	dx	;@73108
	push	ax	;@73109
	call	far ptr PM_0B445	;@7310A
	push	ax	;@7310F
	push	word ptr ds:[60E4h]	;@73110
	xor	ax, ax	;@73114
	xor	dx, dx	;@73116
	push	ax	;@73118
	push	dx	;@73119
	call	far ptr PM_0B445	;@7311A
	push	ax	;@7311F
	call	far ptr PM_0B3B9	;@73120
	mov	word ptr [bp-0Ah], ax	;@73125
	mov	ax, 0Ch	;@73128
	push	ax	;@7312B
	push	di	;@7312C
	push	word ptr [bp-0Ah]	;@7312D
	call	far ptr PM_0B43B	;@73130
	mov	di, ax	;@73135
	push	si	;@73137
	push	di	;@73138
	call	far ptr PM_0B3A5	;@73139
	mov	si, ax	;@7313E
	push	si	;@73140
	push	word ptr [bp+6]	;@73141
	call	far ptr PM_0B3E6	;@73144
	push	ax	;@73149
	call	far ptr PM_0B3A5	;@7314A
	push	ax	;@7314F
	xor	ax, ax	;@73150
	push	ax	;@73152
	push	ax	;@73153
	call	far ptr PM_0AC1A	;@73154
	mov	si, ax	;@73159
@@7:	mov	es, word ptr ds:[83A2h]	;@7315B
	mov	ax, word ptr [bp-2]	;@7315F
	mov	word ptr es:[si+8], ax	;@73162
	mov	ax, si	;@73166
	pop	di	;@73168
	pop	si	;@73169
	mov	sp, bp	;@7316A
	pop	bp	;@7316C
	retf	8	;@7316D
ADJUST_NODE_BASE_OFFSET_O166:	push	bp	;@73170
	mov	bp, sp	;@73171
	sub	sp, 8	;@73173
	push	si	;@73176
	push	di	;@73177
	mov	si, word ptr [bp+0Ah]	;@73178
	mov	word ptr [bp-2], 0	;@7317B
	mov	word ptr [bp-4], 0	;@73180
	mov	byte ptr [bp-5], 0	;@73185
	mov	es, word ptr ds:[83A2h]	;@73189
	mov	di, word ptr es:[si+8]	;@7318D
	mov	word ptr [bp-8], si	;@73191
	mov	bx, word ptr [bp-8]	;@73194
	mov	si, word ptr es:[bx+0Ah]	;@73197
	push	word ptr [bp-8]	;@7319B
	call	far ptr PM_0B3EB	;@7319E
	push	word ptr [bp+8]	;@731A3
	push	word ptr [bp+6]	;@731A6
	mov	al, 0	;@731A9
	push	ax	;@731AB
	call	far ptr PM_0AE32	;@731AC
	or	al, al	;@731B1
	je	@@1	;@731B3
	push	word ptr [bp+8]	;@731B5
	push	word ptr [bp+6]	;@731B8
	push	ss	;@731BB
	lea	ax, [bp-2]	;@731BC
	push	ax	;@731BF
	push	ss	;@731C0
	lea	ax, [bp-4]	;@731C1
	push	ax	;@731C4
	push	ss	;@731C5
	lea	ax, [bp-5]	;@731C6
	push	ax	;@731C9
	push	cs	;@731CA
	call	ACCUMULATE_BASE_OFFSET	;@731CB
	jmp	short @@2	;@731CE
@@1:	push	word ptr [bp+6]	;@731D0
	push	word ptr [bp+8]	;@731D3
	push	ss	;@731D6
	lea	ax, [bp-2]	;@731D7
	push	ax	;@731DA
	push	ss	;@731DB
	lea	ax, [bp-4]	;@731DC
	push	ax	;@731DF
	push	ss	;@731E0
	lea	ax, [bp-5]	;@731E1
	push	ax	;@731E4
	push	cs	;@731E5
	call	ACCUMULATE_BASE_OFFSET	;@731E6
	mov	ax, word ptr [bp-2]	;@731E9
	neg	ax	;@731EC
	mov	word ptr [bp-2], ax	;@731EE
@@2:	cmp	word ptr [bp-2], 0	;@731F1
	jne	@@4	;@731F5
@@3:	mov	es, word ptr ds:[83A2h]	;@731F7
	mov	word ptr es:[si+8], di	;@731FB
	mov	ax, si	;@731FF
	jmp	short @@6	;@73201
@@4:	mov	es, word ptr ds:[83A2h]	;@73203
	cmp	word ptr es:[si], 2	;@73207
	jne	@@5	;@7320B
	mov	ax, word ptr [bp-2]	;@7320D
	cwd	;@73210
	add	word ptr es:[si+0Ah], ax	;@73211
	adc	word ptr es:[si+0Ch], dx	;@73215
	jmp	@@3	;@73219
@@5:	push	word ptr ds:[60E4h]	;@7321B
	push	si	;@7321F
	call	far ptr PM_0B404	;@73220
	mov	si, ax	;@73225
	mov	ax, 16h	;@73227
	push	ax	;@7322A
	push	si	;@7322B
	push	word ptr ds:[60E4h]	;@7322C
	mov	ax, word ptr [bp-2]	;@73230
	cwd	;@73233
	push	dx	;@73234
	push	ax	;@73235
	call	far ptr PM_0B445	;@73236
	push	ax	;@7323B
	call	far ptr PM_0B43B	;@7323C
	mov	si, ax	;@73241
	push	di	;@73243
	push	si	;@73244
	call	far ptr PM_0B404	;@73245
	mov	si, ax	;@7324A
	push	si	;@7324C
	push	di	;@7324D
	xor	ax, ax	;@7324E
	push	ax	;@73250
	call	far ptr PM_0AC1A	;@73251
@@6:	pop	di	;@73256
	pop	si	;@73257
	mov	sp, bp	;@73258
	pop	bp	;@7325A
	retf	6	;@7325B
GET_BASE_OFFSET_O166:	push	bp	;@7325E
	mov	bp, sp	;@7325F
	sub	sp, 8	;@73261
	push	si	;@73264
	push	di	;@73265
	mov	word ptr [bp-2], 0	;@73266
	mov	word ptr [bp-4], 0	;@7326B
	mov	byte ptr [bp-5], 0	;@73270
	push	word ptr [bp+8]	;@73274
	push	word ptr [bp+6]	;@73277
	push	ss	;@7327A
	lea	ax, [bp-2]	;@7327B
	push	ax	;@7327E
	push	ss	;@7327F
	lea	ax, [bp-4]	;@73280
	push	ax	;@73283
	push	ss	;@73284
	lea	ax, [bp-5]	;@73285
	push	ax	;@73288
	push	cs	;@73289
	call	ACCUMULATE_BASE_OFFSET	;@7328A
	mov	al, byte ptr [bp-5]	;@7328D
	mov	ah, 0	;@73290
	or	ax, ax	;@73292
	jne	@@1	;@73294
	xor	ax, ax	;@73296
	jmp	short @@6	;@73298
@@1:	cmp	word ptr [bp-4], 0	;@7329A
	jne	@@2	;@7329E
	mov	ax, word ptr [bp-2]	;@732A0
	jmp	short @@6	;@732A3
@@2:	push	word ptr [bp-4]	;@732A5
	call	far ptr PM_0B3C3	;@732A8
	push	word ptr [bp+6]	;@732AD
	call	far ptr PM_0AE5A_238	;@732B0
	mov	si, ax	;@732B5
	mov	word ptr [bp-8], 0	;@732B7
	jmp	short @@5	;@732BC
@@3:	mov	es, word ptr ds:[6624h]	;@732BE
	mov	bx, word ptr es:[si+2]	;@732C2
	mov	es, word ptr ds:[65B6h]	;@732C6
	mov	ax, word ptr es:[bx+5]	;@732CA
	mov	bx, word ptr [bp+8]	;@732CE
	cmp	ax, word ptr es:[bx+5]	;@732D1
	jne	@@4	;@732D5
	mov	es, word ptr ds:[6624h]	;@732D7
	mov	ax, word ptr es:[si+4]	;@732DB
	mov	word ptr [bp-8], ax	;@732DF
@@4:	mov	di, si	;@732E2
	mov	es, word ptr ds:[6624h]	;@732E4
	mov	si, word ptr es:[si]	;@732E8
	push	di	;@732EB
	call	far ptr PM_0AE6E_238	;@732EC
@@5:	or	si, si	;@732F1
	jne	@@3	;@732F3
	mov	ax, word ptr [bp-8]	;@732F5
@@6:	pop	di	;@732F8
	pop	si	;@732F9
	mov	sp, bp	;@732FA
	pop	bp	;@732FC
	retf	4	;@732FD
CONSTRUCT_TEMP_OBJECT_O166:	push	bp	;@73300
	mov	bp, sp	;@73301
	dec	sp	;@73303
	dec	sp	;@73304
	push	si	;@73305
	push	di	;@73306
	mov	si, word ptr [bp+6]	;@73307
	or	si, si	;@7330A
	je	@@2	;@7330C
	mov	es, word ptr ds:[83A2h]	;@7330E
	push	word ptr es:[si+8]	;@73312
	push	word ptr [bp+0Ah]	;@73316
	mov	ax, 1	;@73319
	push	ax	;@7331C
	call	far ptr PM_0AD10	;@7331D
	mov	ah, 0	;@73322
	or	ax, ax	;@73324
	je	@@1	;@73326
	push	si	;@73328
	call	far ptr PM_0B42C	;@73329
	mov	ah, 0	;@7332E
	or	ax, ax	;@73330
	jne	@@2	;@73332
@@1:	xor	si, si	;@73334
@@2:	or	si, si	;@73336
	jne	@@3	;@73338
	push	word ptr [bp+0Ah]	;@7333A
	call	far ptr PM_0B440	;@7333D
	push	ax	;@73342
	call	far ptr PM_0B413	;@73343
	jmp	short @@4	;@73348
@@3:	push	si	;@7334A
	call	far ptr PM_0B3E6	;@7334B
@@4:	mov	word ptr [bp-2], ax	;@73350
	push	word ptr [bp-2]	;@73353
	call	far ptr PM_0B3E6	;@73356
	mov	di, ax	;@7335B
	or	si, si	;@7335D
	jne	@@5	;@7335F
	mov	ax, 1Dh	;@73361
	push	ax	;@73364
	push	di	;@73365
	call	far ptr PM_0B3AF_2D8	;@73366
	mov	di, ax	;@7336B
@@5:	push	word ptr [bp-2]	;@7336D
	push	word ptr [bp+0Ah]	;@73370
	push	word ptr [bp+8]	;@73373
	call	far ptr PM_0ADEC	;@73376
	push	ax	;@7337B
	push	di	;@7337C
	call	far ptr PM_0B3A5	;@7337D
	mov	di, ax	;@73382
	or	si, si	;@73384
	jne	@@6	;@73386
	mov	ax, 18h	;@73388
	push	ax	;@7338B
	push	di	;@7338C
	call	far ptr PM_0B3AF_2D8	;@7338D
	mov	di, ax	;@73392
	push	word ptr [bp-2]	;@73394
	call	far ptr PM_0B3E6	;@73397
	push	ax	;@7339C
	push	word ptr [bp+0Ah]	;@7339D
	mov	bx, word ptr ds:[65B4h]	;@733A0
	mov	es, word ptr ds:[7A46h]	;@733A4
	push	word ptr es:[bx+10h]	;@733A8
	call	far ptr PM_0AE14	;@733AC
	mov	bx, word ptr ds:[65B4h]	;@733B1
	mov	es, word ptr ds:[7A46h]	;@733B5
	mov	word ptr es:[bx+10h], ax	;@733B9
@@6:	push	di	;@733BD
	xor	ax, ax	;@733BE
	push	ax	;@733C0
	push	ax	;@733C1
	call	far ptr PM_0AC1A	;@733C2
	pop	di	;@733C7
	pop	si	;@733C8
	mov	sp, bp	;@733C9
	pop	bp	;@733CB
	retf	6	;@733CC
IS_OBJECT_RVALUE_O166:	push	bp	;@733CF
	mov	bp, sp	;@733D0
	dec	sp	;@733D2
	dec	sp	;@733D3
	push	si	;@733D4
	push	di	;@733D5
	mov	si, word ptr [bp+6]	;@733D6
	mov	es, word ptr ds:[83A2h]	;@733D9
	mov	ax, word ptr es:[si]	;@733DD
	mov	word ptr [bp-2], ax	;@733E0
	mov	cx, 0Fh	;@733E3
	mov	bx, 0A54h	;@733E6
@@1:	mov	ax, word ptr cs:[bx]	;@733E9
	cmp	ax, word ptr [bp-2]	;@733EC
	je	@@2	;@733EF
	inc	bx	;@733F1
	inc	bx	;@733F2
	loop	@@1	;@733F3
	jmp	@@3	;@733F5
@@2:	jmp	word ptr cs:[bx+1Eh]	;@733F8
	db	8Eh, 6, 0A2h, 83h, 26h, 8Ah, 44h, 6, 0B4h, 0, 25h, 2, 0, 0F7h	;@733FC
	db	0D8h, 1Bh, 0C0h, 40h, 0EBh, 7Ch, 8Eh, 6, 0A2h, 83h, 26h, 0FFh
	db	74h, 0Ch, 9Ah, 0CAh, 0, 0D8h, 2, 0Ah, 0C0h, 75h, 10h, 8Eh, 6, 0A2h
	db	83h, 26h, 0FFh, 74h, 0Ch, 0Eh, 0E8h, 0A2h, 0FFh, 0Ah, 0C0h, 74h
	db	5, 0B8h, 1, 0, 0EBh, 4Eh, 0EBh, 4Ah, 0EBh, 4Ah, 8Eh, 6, 0A2h, 83h
	db	26h, 8Bh, 7Ch, 0Ch, 26h, 0FFh, 75h, 0Ah, 9Ah, 0CAh, 0, 0D8h, 2
	db	0Ah, 0C0h, 75h, 10h, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 75h, 0Ah, 0Eh
	db	0E8h, 74h, 0FFh, 0Ah, 0C0h, 74h, 23h, 8Eh, 6, 0A2h, 83h, 26h, 0FFh
	db	75h, 0Ch, 9Ah, 0CAh, 0, 0D8h, 2, 0Ah, 0C0h, 75h, 10h, 8Eh, 6, 0A2h
	db	83h, 26h, 0FFh, 75h, 0Ch, 0Eh, 0E8h, 53h, 0FFh, 0Ah, 0C0h, 74h
	db	2, 0EBh, 0AFh, 33h, 0C0h, 0EBh, 6, 0B0h, 1, 0EBh, 2
@@3:	mov	al, 0	;@7348A
	pop	di	;@7348C
	pop	si	;@7348D
	mov	sp, bp	;@7348E
	pop	bp	;@73490
	retf	2	;@73491
	db	12h, 0, 13h, 0, 14h, 0, 15h, 0, 16h, 0, 17h, 0, 18h, 0, 19h, 0	;@73494
	db	1Ah, 0, 1Bh, 0, 1Ch, 0, 25h, 0, 2Ah, 0, 3Fh, 0, 40h, 0, 46h, 0Ah
	db	46h, 0Ah, 46h, 0Ah, 46h, 0Ah, 46h, 0Ah, 46h, 0Ah, 46h, 0Ah, 46h
	db	0Ah, 46h, 0Ah, 46h, 0Ah, 46h, 0Ah, 0FAh, 9, 0D0h, 9, 0BCh, 9, 0BCh
	db	9
REWRITE_FOR_REFERENCE_BIND_O166:	push	bp	;@734D0
	mov	bp, sp	;@734D1
	sub	sp, 6	;@734D3
	push	si	;@734D6
	push	di	;@734D7
	mov	si, word ptr [bp+6]	;@734D8
	mov	es, word ptr ds:[83A2h]	;@734DB
	mov	ax, word ptr es:[si]	;@734DF
	mov	word ptr [bp-2], ax	;@734E2
	mov	bx, word ptr es:[si+8]	;@734E5
	mov	es, word ptr ds:[65B6h]	;@734E9
	mov	bx, word ptr es:[bx]	;@734ED
	test	byte ptr [bx+9EAh], 14h	;@734F0
	je	@@1	;@734F5
	mov	es, word ptr ds:[83A2h]	;@734F7
	mov	bx, word ptr es:[si+8]	;@734FB
	mov	es, word ptr ds:[65B6h]	;@734FF
	test	byte ptr es:[bx+2], 20h	;@73503
	jne	@@2	;@73508
@@1:	push	si	;@7350A
	call	far ptr PM_0B44A	;@7350B
	or	al, al	;@73510
	jne	@@2	;@73512
	push	si	;@73514
	push	cs	;@73515
	call	IS_OBJECT_RVALUE_O166	;@73516
	mov	ah, 0	;@73519
	or	ax, ax	;@7351B
	jne	@@3	;@7351D
@@2:	mov	ax, si	;@7351F
	jmp	@@7	;@73521
@@3:	cmp	word ptr [bp-2], 2Ah	;@73524
	jne	@@4	;@73528
	mov	es, word ptr ds:[83A2h]	;@7352A
	push	word ptr es:[si+0Ch]	;@7352E
	push	cs	;@73532
	call	REWRITE_FOR_REFERENCE_BIND_O166	;@73533
	push	ax	;@73536
	call	far ptr PM_0ACDA_1F8	;@73537
	mov	es, word ptr ds:[83A2h]	;@7353C
	mov	word ptr es:[si+0Ch], ax	;@73540
	jmp	@@6	;@73544
@@4:	cmp	word ptr [bp-2], 25h	;@73547
	jne	@@5	;@7354B
	mov	es, word ptr ds:[83A2h]	;@7354D
	mov	di, word ptr es:[si+0Ch]	;@73551
	push	word ptr es:[di+0Ah]	;@73555
	push	cs	;@73559
	call	REWRITE_FOR_REFERENCE_BIND_O166	;@7355A
	push	ax	;@7355D
	call	far ptr PM_0ACDA_1F8	;@7355E
	mov	es, word ptr ds:[83A2h]	;@73563
	mov	word ptr es:[di+0Ah], ax	;@73567
	push	word ptr es:[di+0Ch]	;@7356B
	push	cs	;@7356F
	call	REWRITE_FOR_REFERENCE_BIND_O166	;@73570
	push	ax	;@73573
	call	far ptr PM_0ACDA_1F8	;@73574
	mov	es, word ptr ds:[83A2h]	;@73579
	mov	word ptr es:[di+0Ch], ax	;@7357D
	jmp	short @@6	;@73581
@@5:	mov	es, word ptr ds:[83A2h]	;@73583
	mov	ax, word ptr es:[si+0Ah]	;@73587
	mov	word ptr [bp-4], ax	;@7358B
	mov	word ptr [bp-6], 0	;@7358E
	push	ss	;@73593
	lea	ax, [bp-4]	;@73594
	push	ax	;@73597
	push	ss	;@73598
	lea	ax, [bp-6]	;@73599
	push	ax	;@7359C
	call	far ptr PM_0B3E1	;@7359D
	push	word ptr [bp-4]	;@735A2
	xor	ax, ax	;@735A5
	push	ax	;@735A7
	push	ax	;@735A8
	call	far ptr PM_0AC1A	;@735A9
	mov	word ptr [bp-4], ax	;@735AE
	mov	es, word ptr ds:[83A2h]	;@735B1
	mov	word ptr es:[si+0Ah], ax	;@735B5
	push	word ptr [bp-6]	;@735B9
	push	si	;@735BC
	call	far ptr PM_0B3A5	;@735BD
	push	ax	;@735C2
	push	word ptr [bp-4]	;@735C3
	call	far ptr PM_0B3E6	;@735C6
	push	ax	;@735CB
	call	far ptr PM_0ACDA_1F8	;@735CC
	push	ax	;@735D1
	call	far ptr PM_0B3A5	;@735D2
	mov	si, ax	;@735D7
@@6:	mov	es, word ptr ds:[83A2h]	;@735D9
	and	byte ptr es:[si+6], 0FEh	;@735DD
	mov	ax, 18h	;@735E2
	push	ax	;@735E5
	push	si	;@735E6
	call	far ptr PM_0B3AF_2D8	;@735E7
	push	ax	;@735EC
	xor	ax, ax	;@735ED
	push	ax	;@735EF
	push	ax	;@735F0
	call	far ptr PM_0AC1A	;@735F1
@@7:	pop	di	;@735F6
	pop	si	;@735F7
	mov	sp, bp	;@735F8
	pop	bp	;@735FA
	retf	2	;@735FB
O166	ends

G735FE	segment byte public 'CODE'
	db	0F2h, 3, 44h, 2, 3Eh, 2, 22h, 2, 5, 2, 0FFh, 1, 0EDh, 1, 0E1h	;@735FE
	db	1, 0C3h, 1, 0B8h, 1, 2Fh, 1, 0B6h, 0, 56h, 0, 0F9h, 7, 0E3h, 7
	db	6Fh, 7, 61h, 7, 17h, 7, 0Dh, 7, 7, 7, 0FCh, 6, 0F3h, 6, 0E3h, 6
	db	0DDh, 6, 0CDh, 6, 0BDh, 6, 0AFh, 6, 0A9h, 6, 8Eh, 6, 84h, 6, 6Bh
	db	6, 60h, 6, 56h, 6, 50h, 6, 42h, 6, 0D7h, 5, 0C9h, 5, 8Bh, 5, 85h
	db	5, 7Ch, 5, 5Ah, 5, 4Bh, 5, 45h, 5, 3Eh, 5, 2Dh, 5, 27h, 5, 21h
	db	5, 13h, 5, 0ECh, 4, 91h, 4, 8Bh, 4, 82h, 4, 60h, 4, 51h, 4, 4Bh
	db	4, 42h, 4, 30h, 4, 2Ah, 4, 24h, 4, 14h, 4, 0B4h, 0Bh, 0AAh, 0Bh
	db	95h, 0Bh, 8Fh, 0Bh, 89h, 0Bh, 80h, 0Bh, 6Ch, 0Bh, 60h, 0Bh, 37h
	db	0Bh, 21h, 0Bh, 0FAh, 0Ah, 0CEh, 0Ah, 2Ah, 0Ah, 9, 0Ah, 0DBh, 9
	db	85h, 9, 6Fh, 9, 5Ah, 9, 50h, 9, 40h, 9, 39h, 9, 29h, 9, 19h, 9
	db	0Eh, 9, 6, 9, 0, 9, 0ECh, 8, 0E0h, 8, 0AFh, 8, 73h, 8, 6Bh, 8
	db	14h, 8, 8, 8, 0FFh, 7, 0, 0, 0, 0, 0, 0
G735FE	ends

O167	segment para public 'CODE'
	assume	cs:O167
CHECK_MEMBER_CLASS_CALLABLE:	inc	bp	;@736C0
	push	bp	;@736C1
	mov	bp, sp	;@736C2
	push	si	;@736C4
	push	di	;@736C5
	mov	si, word ptr [bp+0Ah]	;@736C6
	mov	es, word ptr ds:[65B6h]	;@736C9
	mov	al, byte ptr es:[si+2]	;@736CD
	mov	ah, 0	;@736D1
	test	ax, 4	;@736D3
	jne	@@1	;@736D6
	jmp	short @@8	;@736D8
@@1:	mov	es, word ptr ds:[65B6h]	;@736DA
	cmp	word ptr es:[si], 11h	;@736DE
	jne	@@6	;@736E2
	jmp	short @@3	;@736E4
@@2:	mov	es, word ptr ds:[65B6h]	;@736E6
	mov	si, word ptr es:[si+7]	;@736EA
@@3:	mov	es, word ptr ds:[65B6h]	;@736EE
	cmp	word ptr es:[si], 11h	;@736F2
	je	@@2	;@736F6
	push	si	;@736F8
	mov	al, 1	;@736F9
	push	ax	;@736FB
	call	dword ptr [bp+4]	;@736FC
	mov	di, ax	;@736FF
	or	di, di	;@73701
	jne	@@5	;@73703
	mov	ax, 0CCh	;@73705
	push	ax	;@73708
	push	word ptr [bp+8]	;@73709
	mov	ax, 1	;@7370C
	push	ax	;@7370F
	push	si	;@73710
	call	far ptr PM_0B280	;@73711
@@4:	push	dx	;@73716
	push	ax	;@73717
	xor	ax, ax	;@73718
	xor	dx, dx	;@7371A
	push	ax	;@7371C
	push	dx	;@7371D
	call	far ptr PM_0AEDE	;@7371E
@@5:	mov	al, 0	;@73723
	jmp	short @@9	;@73725
@@6:	push	si	;@73727
	mov	al, 0	;@73728
	push	ax	;@7372A
	call	dword ptr [bp+4]	;@7372B
	mov	di, ax	;@7372E
	or	di, di	;@73730
	jne	@@7	;@73732
	jmp	short @@8	;@73734
@@7:	push	di	;@73736
	push	word ptr ds:[6654h]	;@73737
	call	far ptr PM_0C5BF	;@7373B
	mov	ah, 0	;@73740
	or	ax, ax	;@73742
	jne	@@8	;@73744
	mov	ax, 0B6h	;@73746
	push	ax	;@73749
	push	di	;@7374A
	call	far ptr PM_0B299	;@7374B
	jmp	@@4	;@73750
@@8:	mov	al, 1	;@73752
@@9:	pop	di	;@73754
	pop	si	;@73755
	pop	bp	;@73756
	dec	bp	;@73757
	ret	8	;@73758
CHECK_COPY_CTOR_MEMBERS:	inc	bp	;@7375B
	push	bp	;@7375C
	mov	bp, sp	;@7375D
	dec	sp	;@7375F
	dec	sp	;@73760
	push	si	;@73761
	push	di	;@73762
	mov	byte ptr [bp-1], 1	;@73763
	mov	bx, word ptr [bp+4]	;@73767
	mov	es, word ptr ds:[65B6h]	;@7376A
	mov	bx, word ptr es:[bx+5]	;@7376E
	mov	es, word ptr ds:[615Ah]	;@73772
	mov	di, word ptr es:[bx+0Ch]	;@73776
	jmp	short @@2	;@7377A
@@1:	mov	es, word ptr ds:[6624h]	;@7377C
	push	word ptr es:[di+2]	;@73780
	mov	ax, 5	;@73784
	push	ax	;@73787
	mov	ax, 238h	;@73788
	push	ax	;@7378B
	mov	ax, 3Eh	;@7378C
	push	ax	;@7378F
	call	CHECK_MEMBER_CLASS_CALLABLE	;@73790
	mov	dl, byte ptr [bp-1]	;@73793
	and	dl, al	;@73796
	mov	byte ptr [bp-1], dl	;@73798
	mov	es, word ptr ds:[6624h]	;@7379B
	mov	di, word ptr es:[di]	;@7379F
@@2:	or	di, di	;@737A2
	jne	@@1	;@737A4
	mov	bx, word ptr [bp+4]	;@737A6
	mov	es, word ptr ds:[65B6h]	;@737A9
	mov	bx, word ptr es:[bx+5]	;@737AD
	mov	es, word ptr ds:[615Ah]	;@737B1
	mov	si, word ptr es:[bx+2]	;@737B5
	jmp	short @@5	;@737B9
@@3:	mov	es, word ptr ds:[7AC0h]	;@737BB
	test	byte ptr es:[si+4], 3	;@737BF
	jne	@@4	;@737C4
	push	word ptr es:[si+8]	;@737C6
	mov	ax, 5	;@737CA
	push	ax	;@737CD
	mov	ax, 238h	;@737CE
	push	ax	;@737D1
	mov	ax, 3Eh	;@737D2
	push	ax	;@737D5
	call	CHECK_MEMBER_CLASS_CALLABLE	;@737D6
	mov	dl, byte ptr [bp-1]	;@737D9
	and	dl, al	;@737DC
	mov	byte ptr [bp-1], dl	;@737DE
@@4:	mov	es, word ptr ds:[7AC0h]	;@737E1
	mov	si, word ptr es:[si]	;@737E5
@@5:	or	si, si	;@737E8
	jne	@@3	;@737EA
	mov	al, byte ptr [bp-1]	;@737EC
	pop	di	;@737EF
	pop	si	;@737F0
	mov	sp, bp	;@737F1
	pop	bp	;@737F3
	dec	bp	;@737F4
	ret	2	;@737F5
CHECK_ASSIGN_MEMBERS:	inc	bp	;@737F8
	push	bp	;@737F9
	mov	bp, sp	;@737FA
	dec	sp	;@737FC
	dec	sp	;@737FD
	push	si	;@737FE
	push	di	;@737FF
	mov	byte ptr [bp-1], 1	;@73800
	mov	bx, word ptr [bp+4]	;@73804
	mov	es, word ptr ds:[65B6h]	;@73807
	mov	bx, word ptr es:[bx+5]	;@7380B
	mov	es, word ptr ds:[615Ah]	;@7380F
	mov	di, word ptr es:[bx+0Ch]	;@73813
	jmp	short @@2	;@73817
@@1:	mov	es, word ptr ds:[6624h]	;@73819
	push	word ptr es:[di+2]	;@7381D
	mov	ax, 0Bh	;@73821
	push	ax	;@73824
	mov	ax, 238h	;@73825
	push	ax	;@73828
	mov	ax, 70h	;@73829
	push	ax	;@7382C
	call	CHECK_MEMBER_CLASS_CALLABLE	;@7382D
	mov	dl, byte ptr [bp-1]	;@73830
	and	dl, al	;@73833
	mov	byte ptr [bp-1], dl	;@73835
	mov	es, word ptr ds:[6624h]	;@73838
	mov	di, word ptr es:[di]	;@7383C
@@2:	or	di, di	;@7383F
	jne	@@1	;@73841
	mov	bx, word ptr [bp+4]	;@73843
	mov	es, word ptr ds:[65B6h]	;@73846
	mov	bx, word ptr es:[bx+5]	;@7384A
	mov	es, word ptr ds:[615Ah]	;@7384E
	mov	si, word ptr es:[bx+2]	;@73852
	jmp	short @@5	;@73856
@@3:	mov	es, word ptr ds:[7AC0h]	;@73858
	test	byte ptr es:[si+4], 3	;@7385C
	jne	@@4	;@73861
	push	word ptr es:[si+8]	;@73863
	mov	ax, 0Bh	;@73867
	push	ax	;@7386A
	mov	ax, 238h	;@7386B
	push	ax	;@7386E
	mov	ax, 70h	;@7386F
	push	ax	;@73872
	call	CHECK_MEMBER_CLASS_CALLABLE	;@73873
	mov	dl, byte ptr [bp-1]	;@73876
	and	dl, al	;@73879
	mov	byte ptr [bp-1], dl	;@7387B
@@4:	mov	es, word ptr ds:[7AC0h]	;@7387E
	mov	si, word ptr es:[si]	;@73882
@@5:	or	si, si	;@73885
	jne	@@3	;@73887
	mov	al, byte ptr [bp-1]	;@73889
	pop	di	;@7388C
	pop	si	;@7388D
	mov	sp, bp	;@7388E
	pop	bp	;@73890
	dec	bp	;@73891
	ret	2	;@73892
MAKE_MEMBER_ACCESS:	inc	bp	;@73895
	push	bp	;@73896
	mov	bp, sp	;@73897
	mov	ax, 2Fh	;@73899
	push	ax	;@7389C
	push	word ptr [bp+4]	;@7389D
	call	far ptr PM_0B413	;@738A0
	push	ax	;@738A5
	push	word ptr [bp+6]	;@738A6
	call	far ptr PM_0B3FF	;@738A9
	push	ax	;@738AE
	call	far ptr PM_0B43B	;@738AF
	pop	bp	;@738B4
	dec	bp	;@738B5
	ret	4	;@738B6
INIT_VECTOR_ELEMENTS_O167:	push	bp	;@738B9
	mov	bp, sp	;@738BA
	sub	sp, 0Ah	;@738BC
	push	si	;@738BF
	push	di	;@738C0
	mov	si, word ptr [bp+6]	;@738C1
	mov	word ptr [bp-2], 0	;@738C4
	mov	word ptr [bp-4], 1	;@738C9
	jmp	short @@2	;@738CE
@@1:	mov	es, word ptr ds:[65B6h]	;@738D0
	mov	cx, word ptr es:[si+0Bh]	;@738D4
	mov	bx, word ptr es:[si+9]	;@738D8
	mov	dx, word ptr [bp-2]	;@738DC
	mov	ax, word ptr [bp-4]	;@738DF
	call	far ptr PM_003A9	;@738E2
	mov	word ptr [bp-2], dx	;@738E7
	mov	word ptr [bp-4], ax	;@738EA
	mov	es, word ptr ds:[65B6h]	;@738ED
	mov	si, word ptr es:[si+7]	;@738F1
@@2:	mov	es, word ptr ds:[65B6h]	;@738F5
	cmp	word ptr es:[si], 11h	;@738F9
	je	@@1	;@738FD
	mov	bx, word ptr es:[si+5]	;@738FF
	mov	es, word ptr ds:[615Ah]	;@73903
	test	word ptr es:[bx+18h], 4	;@73907
	je	@@3	;@7390D
	mov	ax, 1	;@7390F
	jmp	short @@4	;@73912
@@3:	xor	ax, ax	;@73914
@@4:	mov	byte ptr [bp-7], al	;@73916
	push	word ptr ds:[63A8h]	;@73919
	push	si	;@7391D
	call	far ptr PM_0B765	;@7391E
	mov	word ptr [bp-6], ax	;@73923
	cmp	word ptr [bp-6], 0	;@73926
	jne	@@5	;@7392A
	xor	ax, ax	;@7392C
	jmp	short @@6	;@7392E
@@5:	mov	bx, word ptr [bp-6]	;@73930
	mov	es, word ptr ds:[7AC0h]	;@73933
	mov	ax, word ptr es:[bx+6]	;@73937
@@6:	mov	di, ax	;@7393B
	jmp	short @@9	;@7393D
@@7:	mov	es, word ptr ds:[662Ch]	;@7393F
	mov	bx, word ptr es:[di+4]	;@73943
	mov	es, word ptr ds:[65B6h]	;@73947
	mov	ax, word ptr es:[bx+9]	;@7394B
	mov	word ptr [bp-0Ah], ax	;@7394F
	cmp	byte ptr [bp-7], 0	;@73952
	je	@@8	;@73956
	mov	es, word ptr ds:[6644h]	;@73958
	mov	bx, word ptr [bp-0Ah]	;@7395C
	mov	ax, word ptr es:[bx]	;@7395F
	mov	word ptr [bp-0Ah], ax	;@73962
@@8:	mov	es, word ptr ds:[6644h]	;@73965
	mov	bx, word ptr [bp-0Ah]	;@73969
	cmp	word ptr es:[bx], 0	;@7396C
	je	@@10	;@73970
	mov	es, word ptr ds:[662Ch]	;@73972
	mov	di, word ptr es:[di+13h]	;@73976
@@9:	or	di, di	;@7397A
	jne	@@7	;@7397C
@@10:	or	di, di	;@7397E
	jne	@@11	;@73980
	mov	ax, 0E1h	;@73982
	push	ax	;@73985
	mov	ax, 5	;@73986
	push	ax	;@73989
	xor	ax, ax	;@7398A
	push	ax	;@7398C
	push	si	;@7398D
	call	far ptr PM_0B280	;@7398E
	push	dx	;@73993
	push	ax	;@73994
	xor	ax, ax	;@73995
	xor	dx, dx	;@73997
	push	ax	;@73999
	push	dx	;@7399A
	push	ax	;@7399B
	call	far ptr PM_0B3BE	;@7399C
	jmp	short @@14	;@739A1
@@11:	cmp	byte ptr [bp-7], 0	;@739A3
	je	@@12	;@739A7
	mov	ax, word ptr ds:[6158h]	;@739A9
	jmp	short @@13	;@739AC
@@12:	mov	ax, word ptr ds:[60E0h]	;@739AE
@@13:	push	ax	;@739B1
	call	far ptr PM_0B413	;@739B2
	push	ax	;@739B7
	push	word ptr ds:[64B4h]	;@739B8
	mov	ax, 1Dh	;@739BC
	push	ax	;@739BF
	push	word ptr [bp+8]	;@739C0
	call	far ptr PM_0B3AF_2D8	;@739C3
	push	ax	;@739C8
	call	far ptr PM_0B404	;@739C9
	push	ax	;@739CE
	push	word ptr ds:[66B4h]	;@739CF
	push	si	;@739D3
	call	far ptr PM_0AD1F	;@739D4
	push	dx	;@739D9
	push	ax	;@739DA
	call	far ptr PM_0B445	;@739DB
	push	ax	;@739E0
	push	word ptr ds:[60E4h]	;@739E1
	push	word ptr [bp-2]	;@739E5
	push	word ptr [bp-4]	;@739E8
	call	far ptr PM_0B445	;@739EB
	push	ax	;@739F0
	push	word ptr ds:[60E4h]	;@739F1
	push	si	;@739F5
	push	di	;@739F6
	call	far ptr PM_0ADDD	;@739F7
	cwd	;@739FC
	push	dx	;@739FD
	push	ax	;@739FE
	call	far ptr PM_0B445	;@739FF
	push	ax	;@73A04
	mov	ax, 1Dh	;@73A05
	push	ax	;@73A08
	push	di	;@73A09
	call	far ptr PM_0B413	;@73A0A
	push	ax	;@73A0F
	call	far ptr PM_0B3AF_2D8	;@73A10
	push	ax	;@73A15
	call	far ptr PM_0B40E	;@73A16
@@14:	pop	di	;@73A1B
	pop	si	;@73A1C
	mov	sp, bp	;@73A1D
	pop	bp	;@73A1F
	retf	4	;@73A20
COPY_VECTOR_ELEMENTS:	inc	bp	;@73A23
	push	bp	;@73A24
	mov	bp, sp	;@73A25
	sub	sp, 10h	;@73A27
	push	si	;@73A2A
	push	di	;@73A2B
	mov	si, word ptr [bp+4]	;@73A2C
	mov	word ptr [bp-2], 0	;@73A2F
	mov	word ptr [bp-4], 1	;@73A34
	jmp	short @@2	;@73A39
@@1:	mov	es, word ptr ds:[65B6h]	;@73A3B
	mov	cx, word ptr es:[si+0Bh]	;@73A3F
	mov	bx, word ptr es:[si+9]	;@73A43
	mov	dx, word ptr [bp-2]	;@73A47
	mov	ax, word ptr [bp-4]	;@73A4A
	call	far ptr PM_003A9	;@73A4D
	mov	word ptr [bp-2], dx	;@73A52
	mov	word ptr [bp-4], ax	;@73A55
	mov	es, word ptr ds:[65B6h]	;@73A58
	mov	si, word ptr es:[si+7]	;@73A5C
@@2:	mov	es, word ptr ds:[65B6h]	;@73A60
	cmp	word ptr es:[si], 11h	;@73A64
	je	@@1	;@73A68
	mov	bx, word ptr es:[si+5]	;@73A6A
	mov	es, word ptr ds:[615Ah]	;@73A6E
	test	word ptr es:[bx+18h], 4	;@73A72
	je	@@3	;@73A78
	cmp	word ptr [bp+0Ah], 5	;@73A7A
	jne	@@3	;@73A7E
	mov	ax, 1	;@73A80
	jmp	short @@4	;@73A83
@@3:	xor	ax, ax	;@73A85
@@4:	mov	byte ptr [bp-5], al	;@73A87
	mov	bx, word ptr [bp+0Ah]	;@73A8A
	shl	bx, 1	;@73A8D
	push	word ptr [bx+639Eh]	;@73A8F
	push	si	;@73A93
	call	far ptr PM_0B765	;@73A94
	mov	word ptr [bp-0Ah], ax	;@73A99
	mov	bx, word ptr [bp-0Ah]	;@73A9C
	mov	es, word ptr ds:[7AC0h]	;@73A9F
	mov	di, word ptr es:[bx+6]	;@73AA3
	jmp	@@8	;@73AA7
@@5:	mov	es, word ptr ds:[662Ch]	;@73AAA
	mov	ax, word ptr es:[di+4]	;@73AAE
	mov	word ptr [bp-8], ax	;@73AB2
	mov	bx, word ptr [bp-8]	;@73AB5
	mov	es, word ptr ds:[65B6h]	;@73AB8
	mov	bx, word ptr es:[bx+9]	;@73ABC
	mov	es, word ptr ds:[6644h]	;@73AC0
	mov	ax, word ptr es:[bx]	;@73AC4
	mov	word ptr [bp-10h], ax	;@73AC7
	cmp	byte ptr [bp-5], 0	;@73ACA
	je	@@6	;@73ACE
	mov	bx, word ptr [bp-10h]	;@73AD0
	mov	ax, word ptr es:[bx]	;@73AD3
	mov	word ptr [bp-10h], ax	;@73AD6
@@6:	mov	bx, word ptr [bp-10h]	;@73AD9
	mov	es, word ptr ds:[6644h]	;@73ADC
	mov	ax, word ptr es:[bx+2]	;@73AE0
	mov	word ptr [bp-0Ch], ax	;@73AE4
	mov	es, word ptr ds:[65B6h]	;@73AE7
	mov	bx, word ptr [bp-0Ch]	;@73AEB
	mov	bx, word ptr es:[bx]	;@73AEE
	test	byte ptr [bx+9EAh], 14h	;@73AF1
	je	@@7	;@73AF6
	mov	bx, word ptr [bp-0Ch]	;@73AF8
	test	byte ptr es:[bx+2], 20h	;@73AFB
	je	@@7	;@73B00
	mov	es, word ptr ds:[6644h]	;@73B02
	mov	bx, word ptr [bp-10h]	;@73B06
	cmp	word ptr es:[bx], 0	;@73B09
	jne	@@7	;@73B0D
	mov	bx, word ptr [bp-0Ch]	;@73B0F
	mov	es, word ptr ds:[65B6h]	;@73B12
	push	word ptr es:[bx+7]	;@73B16
	push	si	;@73B1A
	mov	ax, 2	;@73B1B
	push	ax	;@73B1E
	call	far ptr PM_0AD10	;@73B1F
	or	al, al	;@73B24
	jne	@@9	;@73B26
@@7:	mov	es, word ptr ds:[662Ch]	;@73B28
	mov	di, word ptr es:[di+13h]	;@73B2C
@@8:	or	di, di	;@73B30
	je	@@9	;@73B32
	jmp	@@5	;@73B34
@@9:	or	di, di	;@73B37
	jne	@@10	;@73B39
	mov	ax, 0CCh	;@73B3B
	push	ax	;@73B3E
	push	word ptr [bp+0Ah]	;@73B3F
	mov	ax, 1	;@73B42
	push	ax	;@73B45
	push	si	;@73B46
	call	far ptr PM_0B280	;@73B47
	push	dx	;@73B4C
	push	ax	;@73B4D
	xor	ax, ax	;@73B4E
	xor	dx, dx	;@73B50
	push	ax	;@73B52
	push	dx	;@73B53
	push	ax	;@73B54
	call	far ptr PM_0B3BE	;@73B55
	jmp	@@13	;@73B5A
@@10:	push	word ptr ds:[64B4h]	;@73B5D
	mov	ax, 1Dh	;@73B61
	push	ax	;@73B64
	push	word ptr [bp+8]	;@73B65
	call	far ptr PM_0B3AF_2D8	;@73B68
	push	ax	;@73B6D
	call	far ptr PM_0B404	;@73B6E
	push	ax	;@73B73
	push	word ptr ds:[64B4h]	;@73B74
	mov	ax, 1Dh	;@73B78
	push	ax	;@73B7B
	push	word ptr [bp+6]	;@73B7C
	call	far ptr PM_0B3AF_2D8	;@73B7F
	push	ax	;@73B84
	call	far ptr PM_0B404	;@73B85
	push	ax	;@73B8A
	push	word ptr ds:[66B4h]	;@73B8B
	push	si	;@73B8F
	call	far ptr PM_0AD1F	;@73B90
	push	dx	;@73B95
	push	ax	;@73B96
	call	far ptr PM_0B445	;@73B97
	push	ax	;@73B9C
	push	word ptr ds:[60E4h]	;@73B9D
	push	word ptr [bp-2]	;@73BA1
	push	word ptr [bp-4]	;@73BA4
	call	far ptr PM_0B445	;@73BA7
	push	ax	;@73BAC
	push	word ptr ds:[60E4h]	;@73BAD
	push	si	;@73BB1
	push	di	;@73BB2
	call	far ptr PM_0ADDD	;@73BB3
	cwd	;@73BB8
	push	dx	;@73BB9
	push	ax	;@73BBA
	call	far ptr PM_0B445	;@73BBB
	push	ax	;@73BC0
	mov	ax, 1Dh	;@73BC1
	push	ax	;@73BC4
	push	di	;@73BC5
	call	far ptr PM_0B413	;@73BC6
	push	ax	;@73BCB
	call	far ptr PM_0B3AF_2D8	;@73BCC
	push	ax	;@73BD1
	call	far ptr PM_0B40E	;@73BD2
	mov	word ptr [bp-0Eh], ax	;@73BD7
	cmp	byte ptr [bp-5], 0	;@73BDA
	je	@@11	;@73BDE
	mov	ax, word ptr ds:[639Ah]	;@73BE0
	jmp	short @@12	;@73BE3
@@11:	mov	ax, word ptr ds:[637Eh]	;@73BE5
@@12:	push	ax	;@73BE8
	call	far ptr PM_0B413	;@73BE9
	push	ax	;@73BEE
	mov	bx, word ptr [bp-0Eh]	;@73BEF
	mov	es, word ptr ds:[83A2h]	;@73BF2
	push	word ptr es:[bx+0Ch]	;@73BF6
	call	far ptr PM_0B436	;@73BFA
	mov	bx, word ptr [bp-0Eh]	;@73BFF
	mov	es, word ptr ds:[83A2h]	;@73C02
	mov	word ptr es:[bx+0Ch], ax	;@73C06
	mov	ax, word ptr [bp-0Eh]	;@73C0A
@@13:	pop	di	;@73C0D
	pop	si	;@73C0E
	mov	sp, bp	;@73C0F
	pop	bp	;@73C11
	dec	bp	;@73C12
	ret	8	;@73C13
BUILD_ASSIGN_BODY:	push	bp	;@73C16
	mov	bp, sp	;@73C17
	sub	sp, 10h	;@73C19
	push	si	;@73C1C
	push	di	;@73C1D
	mov	byte ptr [bp-0Fh], 0A0h	;@73C1E
	mov	bx, word ptr [bp+6]	;@73C22
	mov	es, word ptr ds:[65B6h]	;@73C25
	mov	ax, word ptr es:[bx+9]	;@73C29
	mov	word ptr [bp-0Eh], ax	;@73C2D
	mov	bx, word ptr [bp-0Eh]	;@73C30
	mov	es, word ptr ds:[6644h]	;@73C33
	push	word ptr es:[bx+4]	;@73C37
	mov	bx, word ptr ds:[65B4h]	;@73C3B
	mov	es, word ptr ds:[7A46h]	;@73C3F
	push	word ptr es:[bx+4]	;@73C43
	call	far ptr PM_0B71F	;@73C47
	mov	word ptr [bp-4], ax	;@73C4C
	mov	es, word ptr ds:[6644h]	;@73C4F
	mov	bx, word ptr [bp-0Eh]	;@73C53
	mov	bx, word ptr es:[bx]	;@73C56
	push	word ptr es:[bx+4]	;@73C59
	mov	bx, word ptr ds:[65B4h]	;@73C5D
	mov	es, word ptr ds:[7A46h]	;@73C61
	push	word ptr es:[bx+4]	;@73C65
	call	far ptr PM_0B71F	;@73C69
	mov	word ptr [bp-2], ax	;@73C6E
	mov	word ptr [bp-6], 0	;@73C71
	mov	word ptr [bp-8], 0	;@73C76
	mov	bx, word ptr [bp+8]	;@73C7B
	mov	es, word ptr ds:[65B6h]	;@73C7E
	mov	bx, word ptr es:[bx+5]	;@73C82
	mov	es, word ptr ds:[615Ah]	;@73C86
	mov	si, word ptr es:[bx+0Ch]	;@73C8A
	jmp	@@6	;@73C8E
@@1:	mov	es, word ptr ds:[6624h]	;@73C91
	cmp	byte ptr es:[si+7], 0	;@73C95
	je	@@2	;@73C9A
	push	word ptr [bp-4]	;@73C9C
	call	far ptr PM_0B413	;@73C9F
	push	ax	;@73CA4
	mov	es, word ptr ds:[6624h]	;@73CA5
	push	word ptr es:[si+4]	;@73CA9
	push	word ptr es:[si+2]	;@73CAD
	call	far ptr PM_0ADB5	;@73CB1
	mov	word ptr [bp-0Ch], ax	;@73CB6
	mov	ax, 18h	;@73CB9
	push	ax	;@73CBC
	push	word ptr [bp-0Ch]	;@73CBD
	call	far ptr PM_0B3AF_2D8	;@73CC0
	mov	word ptr [bp-0Ch], ax	;@73CC5
	push	word ptr [bp-2]	;@73CC8
	call	far ptr PM_0B413	;@73CCB
	push	ax	;@73CD0
	mov	es, word ptr ds:[6624h]	;@73CD1
	push	word ptr es:[si+4]	;@73CD5
	push	word ptr es:[si+2]	;@73CD9
	call	far ptr PM_0ADB5	;@73CDD
	mov	word ptr [bp-0Ah], ax	;@73CE2
	mov	ax, 18h	;@73CE5
	push	ax	;@73CE8
	push	word ptr [bp-0Ah]	;@73CE9
	call	far ptr PM_0B3AF_2D8	;@73CEC
	jmp	short @@3	;@73CF1
@@2:	push	word ptr [bp-4]	;@73CF3
	call	far ptr PM_0B413	;@73CF6
	push	ax	;@73CFB
	mov	es, word ptr ds:[6624h]	;@73CFC
	push	word ptr es:[si+4]	;@73D00
	push	word ptr es:[si+2]	;@73D04
	call	far ptr PM_0AE46	;@73D08
	mov	word ptr [bp-0Ch], ax	;@73D0D
	push	word ptr [bp-2]	;@73D10
	call	far ptr PM_0B413	;@73D13
	push	ax	;@73D18
	mov	es, word ptr ds:[6624h]	;@73D19
	push	word ptr es:[si+4]	;@73D1D
	push	word ptr es:[si+2]	;@73D21
	call	far ptr PM_0AE46	;@73D25
@@3:	mov	word ptr [bp-0Ah], ax	;@73D2A
	mov	es, word ptr ds:[6624h]	;@73D2D
	mov	bx, word ptr es:[si+2]	;@73D31
	mov	es, word ptr ds:[65B6h]	;@73D35
	test	byte ptr es:[bx+2], 10h	;@73D39
	je	@@4	;@73D3E
	push	word ptr [bp-8]	;@73D40
	mov	ax, 0Bh	;@73D43
	push	ax	;@73D46
	push	word ptr [bp-0Ch]	;@73D47
	push	word ptr [bp-0Ah]	;@73D4A
	xor	ax, ax	;@73D4D
	push	ax	;@73D4F
	call	far ptr PM_0B436	;@73D50
	push	ax	;@73D55
	call	far ptr PM_0AE28	;@73D56
	push	ax	;@73D5B
	call	far ptr PM_0B3A5	;@73D5C
	mov	word ptr [bp-8], ax	;@73D61
	jmp	short @@5	;@73D64
@@4:	push	word ptr [bp-6]	;@73D66
	mov	ax, 0Bh	;@73D69
	push	ax	;@73D6C
	push	word ptr [bp-0Ch]	;@73D6D
	push	word ptr [bp-0Ah]	;@73D70
	call	far ptr PM_0B43B	;@73D73
	push	ax	;@73D78
	call	far ptr PM_0B3A5	;@73D79
	mov	word ptr [bp-6], ax	;@73D7E
@@5:	mov	es, word ptr ds:[6624h]	;@73D81
	mov	si, word ptr es:[si]	;@73D85
@@6:	or	si, si	;@73D88
	je	@@7	;@73D8A
	jmp	@@1	;@73D8C
@@7:	mov	bx, word ptr [bp+8]	;@73D8F
	mov	es, word ptr ds:[65B6h]	;@73D92
	mov	bx, word ptr es:[bx+5]	;@73D96
	mov	es, word ptr ds:[615Ah]	;@73D9A
	mov	di, word ptr es:[bx+2]	;@73D9E
	jmp	@@16	;@73DA2
@@8:	mov	es, word ptr ds:[7AC0h]	;@73DA5
	test	byte ptr es:[di+4], 3	;@73DA9
	je	@@9	;@73DAE
	jmp	@@15	;@73DB0
@@9:	mov	al, byte ptr es:[di+4]	;@73DB3
	and	al, byte ptr [bp-0Fh]	;@73DB7
	mov	ah, 0	;@73DBA
	or	ax, ax	;@73DBC
	je	@@10	;@73DBE
	mov	al, byte ptr es:[di+4]	;@73DC0
	and	al, byte ptr [bp-0Fh]	;@73DC4
	cmp	al, byte ptr [bp-0Fh]	;@73DC7
	je	@@10	;@73DCA
	jmp	@@15	;@73DCC
@@10:	push	di	;@73DCF
	push	word ptr [bp-4]	;@73DD0
	call	MAKE_MEMBER_ACCESS	;@73DD3
	mov	word ptr [bp-0Ch], ax	;@73DD6
	push	di	;@73DD9
	push	word ptr [bp-2]	;@73DDA
	call	MAKE_MEMBER_ACCESS	;@73DDD
	mov	word ptr [bp-0Ah], ax	;@73DE0
	mov	es, word ptr ds:[7AC0h]	;@73DE3
	mov	bx, word ptr es:[di+8]	;@73DE7
	mov	es, word ptr ds:[65B6h]	;@73DEB
	cmp	word ptr es:[bx], 11h	;@73DEF
	jne	@@13	;@73DF3
	mov	es, word ptr ds:[7AC0h]	;@73DF5
	mov	bx, word ptr es:[di+8]	;@73DF9
	mov	es, word ptr ds:[65B6h]	;@73DFD
	test	byte ptr es:[bx+2], 10h	;@73E01
	je	@@12	;@73E06
	push	word ptr [bp-8]	;@73E08
	mov	ax, 0Bh	;@73E0B
	push	ax	;@73E0E
	push	word ptr [bp-0Ch]	;@73E0F
	push	word ptr [bp-0Ah]	;@73E12
	mov	es, word ptr ds:[7AC0h]	;@73E15
	push	word ptr es:[di+8]	;@73E19
	call	COPY_VECTOR_ELEMENTS	;@73E1D
@@11:	push	ax	;@73E20
	call	far ptr PM_0B3A5	;@73E21
	mov	word ptr [bp-8], ax	;@73E26
	jmp	short @@15	;@73E29
@@12:	push	word ptr [bp-6]	;@73E2B
	mov	ax, 5	;@73E2E
	push	ax	;@73E31
	push	word ptr [bp-0Ch]	;@73E32
	push	word ptr [bp-0Ah]	;@73E35
	call	far ptr PM_0B43B	;@73E38
	push	ax	;@73E3D
	call	far ptr PM_0B3A5	;@73E3E
	mov	word ptr [bp-6], ax	;@73E43
	jmp	short @@15	;@73E46
@@13:	mov	es, word ptr ds:[7AC0h]	;@73E48
	mov	bx, word ptr es:[di+8]	;@73E4C
	mov	es, word ptr ds:[65B6h]	;@73E50
	test	byte ptr es:[bx+2], 10h	;@73E54
	je	@@14	;@73E59
	push	word ptr [bp-8]	;@73E5B
	mov	ax, 0Bh	;@73E5E
	push	ax	;@73E61
	push	word ptr [bp-0Ch]	;@73E62
	push	word ptr [bp-0Ah]	;@73E65
	xor	ax, ax	;@73E68
	push	ax	;@73E6A
	call	far ptr PM_0B436	;@73E6B
	push	ax	;@73E70
	call	far ptr PM_0AE28	;@73E71
	jmp	@@11	;@73E76
@@14:	push	word ptr [bp-6]	;@73E78
	mov	ax, 0Bh	;@73E7B
	push	ax	;@73E7E
	push	word ptr [bp-0Ch]	;@73E7F
	push	word ptr [bp-0Ah]	;@73E82
	call	far ptr PM_0B43B	;@73E85
	push	ax	;@73E8A
	call	far ptr PM_0B3A5	;@73E8B
	mov	word ptr [bp-6], ax	;@73E90
@@15:	mov	es, word ptr ds:[7AC0h]	;@73E93
	mov	di, word ptr es:[di]	;@73E97
@@16:	or	di, di	;@73E9A
	je	@@17	;@73E9C
	jmp	@@8	;@73E9E
@@17:	push	word ptr [bp-6]	;@73EA1
	push	word ptr [bp-8]	;@73EA4
	call	far ptr PM_0B3A5	;@73EA7
	push	ax	;@73EAC
	mov	ax, 1Dh	;@73EAD
	push	ax	;@73EB0
	push	word ptr [bp-4]	;@73EB1
	call	far ptr PM_0B413	;@73EB4
	push	ax	;@73EB9
	call	far ptr PM_0B3AF_2D8	;@73EBA
	push	ax	;@73EBF
	call	far ptr PM_0B3A5	;@73EC0
	pop	di	;@73EC5
	pop	si	;@73EC6
	mov	sp, bp	;@73EC7
	pop	bp	;@73EC9
	retf	4	;@73ECA
BUILD_COPY_CTOR_BODY:	push	bp	;@73ECD
	mov	bp, sp	;@73ECE
	sub	sp, 12h	;@73ED0
	push	si	;@73ED3
	push	di	;@73ED4
	mov	bx, word ptr [bp+6]	;@73ED5
	mov	es, word ptr ds:[65B6h]	;@73ED8
	mov	ax, word ptr es:[bx+9]	;@73EDC
	mov	word ptr [bp-12h], ax	;@73EE0
	mov	bx, word ptr [bp-12h]	;@73EE3
	mov	es, word ptr ds:[6644h]	;@73EE6
	push	word ptr es:[bx+4]	;@73EEA
	mov	bx, word ptr ds:[65B4h]	;@73EEE
	mov	es, word ptr ds:[7A46h]	;@73EF2
	push	word ptr es:[bx+4]	;@73EF6
	call	far ptr PM_0B71F	;@73EFA
	mov	word ptr [bp-6], ax	;@73EFF
	mov	es, word ptr ds:[6644h]	;@73F02
	mov	bx, word ptr [bp-12h]	;@73F06
	mov	ax, word ptr es:[bx]	;@73F09
	mov	word ptr [bp-12h], ax	;@73F0C
	mov	bx, word ptr [bp-12h]	;@73F0F
	push	word ptr es:[bx+4]	;@73F12
	mov	bx, word ptr ds:[65B4h]	;@73F16
	mov	es, word ptr ds:[7A46h]	;@73F1A
	push	word ptr es:[bx+4]	;@73F1E
	call	far ptr PM_0B71F	;@73F22
	mov	word ptr [bp-2], ax	;@73F27
	mov	bx, word ptr [bp+8]	;@73F2A
	mov	es, word ptr ds:[65B6h]	;@73F2D
	mov	bx, word ptr es:[bx+5]	;@73F31
	mov	es, word ptr ds:[615Ah]	;@73F35
	test	word ptr es:[bx+18h], 4	;@73F39
	je	@@1	;@73F3F
	mov	word ptr [bp-4], ax	;@73F41
	mov	es, word ptr ds:[6644h]	;@73F44
	mov	bx, word ptr [bp-12h]	;@73F48
	mov	bx, word ptr es:[bx]	;@73F4B
	push	word ptr es:[bx+4]	;@73F4E
	mov	bx, word ptr ds:[65B4h]	;@73F52
	mov	es, word ptr ds:[7A46h]	;@73F56
	push	word ptr es:[bx+4]	;@73F5A
	call	far ptr PM_0B71F	;@73F5E
	mov	word ptr [bp-2], ax	;@73F63
	jmp	short @@2	;@73F66
@@1:	mov	word ptr [bp-4], 0	;@73F68
@@2:	push	word ptr [bp-4]	;@73F6D
	xor	ax, ax	;@73F70
	push	ax	;@73F72
	call	far ptr PM_0ADD3	;@73F73
	mov	di, ax	;@73F78
	mov	bx, word ptr [bp+8]	;@73F7A
	mov	es, word ptr ds:[65B6h]	;@73F7D
	mov	bx, word ptr es:[bx+5]	;@73F81
	mov	es, word ptr ds:[615Ah]	;@73F85
	mov	si, word ptr es:[bx+0Ch]	;@73F89
	jmp	@@8	;@73F8D
@@3:	mov	es, word ptr ds:[6624h]	;@73F90
	mov	al, byte ptr es:[si+7]	;@73F94
	mov	ah, 0	;@73F98
	or	ax, ax	;@73F9A
	je	@@4	;@73F9C
	jmp	@@7	;@73F9E
@@4:	mov	bx, word ptr es:[si+2]	;@73FA1
	mov	es, word ptr ds:[65B6h]	;@73FA5
	test	byte ptr es:[bx+2], 4	;@73FA9
	je	@@5	;@73FAE
	push	word ptr [bp-6]	;@73FB0
	call	far ptr PM_0B413	;@73FB3
	jmp	short @@6	;@73FB8
@@5:	push	word ptr [bp-6]	;@73FBA
	call	far ptr PM_0B413	;@73FBD
	push	ax	;@73FC2
	mov	es, word ptr ds:[6624h]	;@73FC3
	push	word ptr es:[si+4]	;@73FC7
	push	word ptr es:[si+2]	;@73FCB
	call	far ptr PM_0AE46	;@73FCF
@@6:	mov	word ptr [bp-10h], ax	;@73FD4
	push	word ptr [bp-2]	;@73FD7
	call	far ptr PM_0B413	;@73FDA
	push	ax	;@73FDF
	mov	es, word ptr ds:[6624h]	;@73FE0
	push	word ptr es:[si+4]	;@73FE4
	push	word ptr es:[si+2]	;@73FE8
	call	far ptr PM_0AE46	;@73FEC
	mov	word ptr [bp-0Eh], ax	;@73FF1
	push	word ptr [bp-10h]	;@73FF4
	mov	es, word ptr ds:[6624h]	;@73FF7
	push	word ptr es:[si+2]	;@73FFB
	push	word ptr [bp-0Eh]	;@73FFF
	xor	ax, ax	;@74002
	push	ax	;@74004
	call	far ptr PM_0B436	;@74005
	push	ax	;@7400A
	mov	al, 0	;@7400B
	push	ax	;@7400D
	mov	al, 1	;@7400E
	push	ax	;@74010
	call	far ptr PM_0AE50_238	;@74011
	mov	word ptr [bp-8], ax	;@74016
	push	di	;@74019
	push	word ptr [bp-8]	;@7401A
	call	far ptr PM_0B3A5	;@7401D
	mov	di, ax	;@74022
@@7:	mov	es, word ptr ds:[6624h]	;@74024
	mov	si, word ptr es:[si]	;@74028
@@8:	or	si, si	;@7402B
	je	@@9	;@7402D
	jmp	@@3	;@7402F
@@9:	mov	bx, word ptr [bp+8]	;@74032
	mov	es, word ptr ds:[65B6h]	;@74035
	mov	bx, word ptr es:[bx+5]	;@74039
	mov	es, word ptr ds:[615Ah]	;@7403D
	mov	ax, word ptr es:[bx+2]	;@74041
	jmp	@@14	;@74045
@@10:	mov	bx, word ptr [bp-0Ah]	;@74048
	mov	es, word ptr ds:[7AC0h]	;@7404B
	test	byte ptr es:[bx+4], 3	;@7404F
	jne	@@13	;@74054
	mov	al, byte ptr es:[bx+4]	;@74056
	mov	ah, 0	;@7405A
	test	ax, 0A0h	;@7405C
	jne	@@13	;@7405F
	push	word ptr [bp-0Ah]	;@74061
	push	word ptr [bp-6]	;@74064
	call	MAKE_MEMBER_ACCESS	;@74067
	mov	word ptr [bp-10h], ax	;@7406A
	push	word ptr [bp-0Ah]	;@7406D
	push	word ptr [bp-2]	;@74070
	call	MAKE_MEMBER_ACCESS	;@74073
	mov	word ptr [bp-0Eh], ax	;@74076
	mov	bx, word ptr [bp-0Ah]	;@74079
	mov	es, word ptr ds:[7AC0h]	;@7407C
	mov	ax, word ptr es:[bx+8]	;@74080
	mov	word ptr [bp-0Ch], ax	;@74084
	mov	bx, word ptr [bp-0Ch]	;@74087
	mov	es, word ptr ds:[65B6h]	;@7408A
	test	byte ptr es:[bx+2], 4	;@7408E
	je	@@11	;@74093
	cmp	word ptr es:[bx], 11h	;@74095
	jne	@@11	;@74099
	push	di	;@7409B
	mov	ax, 5	;@7409C
	push	ax	;@7409F
	push	word ptr [bp-10h]	;@740A0
	push	word ptr [bp-0Eh]	;@740A3
	push	word ptr [bp-0Ch]	;@740A6
	call	COPY_VECTOR_ELEMENTS	;@740A9
	jmp	short @@12	;@740AC
@@11:	push	di	;@740AE
	push	word ptr [bp-10h]	;@740AF
	push	word ptr [bp-0Ch]	;@740B2
	push	word ptr [bp-0Eh]	;@740B5
	xor	ax, ax	;@740B8
	push	ax	;@740BA
	call	far ptr PM_0B436	;@740BB
	push	ax	;@740C0
	mov	al, 0	;@740C1
	push	ax	;@740C3
	push	ax	;@740C4
	call	far ptr PM_0AE50_238	;@740C5
@@12:	push	ax	;@740CA
	call	far ptr PM_0B3A5	;@740CB
	mov	di, ax	;@740D0
@@13:	mov	es, word ptr ds:[7AC0h]	;@740D2
	mov	bx, word ptr [bp-0Ah]	;@740D6
	mov	ax, word ptr es:[bx]	;@740D9
@@14:	mov	word ptr [bp-0Ah], ax	;@740DC
	cmp	word ptr [bp-0Ah], 0	;@740DF
	je	@@15	;@740E3
	jmp	@@10	;@740E5
@@15:	push	di	;@740E8
	push	word ptr [bp-6]	;@740E9
	push	word ptr [bp+8]	;@740EC
	call	far ptr PM_0AE7D	;@740EF
	push	ax	;@740F4
	call	far ptr PM_0B3A5	;@740F5
	mov	di, ax	;@740FA
	push	di	;@740FC
	mov	ax, 1Dh	;@740FD
	push	ax	;@74100
	push	word ptr [bp-6]	;@74101
	call	far ptr PM_0B413	;@74104
	push	ax	;@74109
	call	far ptr PM_0B3AF_2D8	;@7410A
	push	ax	;@7410F
	call	far ptr PM_0B3A5	;@74110
	mov	di, ax	;@74115
	pop	di	;@74117
	pop	si	;@74118
	mov	sp, bp	;@74119
	pop	bp	;@7411B
	retf	4	;@7411C
BUILD_DEFAULT_CTOR_BODY:	push	bp	;@7411F
	mov	bp, sp	;@74120
	sub	sp, 4	;@74122
	push	si	;@74125
	push	di	;@74126
	mov	bx, word ptr [bp+6]	;@74127
	mov	es, word ptr ds:[65B6h]	;@7412A
	mov	di, word ptr es:[bx+9]	;@7412E
	mov	es, word ptr ds:[6644h]	;@74132
	push	word ptr es:[di+4]	;@74136
	mov	bx, word ptr ds:[65B4h]	;@7413A
	mov	es, word ptr ds:[7A46h]	;@7413E
	push	word ptr es:[bx+4]	;@74142
	call	far ptr PM_0B71F	;@74146
	mov	word ptr [bp-2], ax	;@7414B
	mov	bx, word ptr [bp+8]	;@7414E
	mov	es, word ptr ds:[65B6h]	;@74151
	mov	bx, word ptr es:[bx+5]	;@74155
	mov	es, word ptr ds:[615Ah]	;@74159
	test	word ptr es:[bx+18h], 4	;@7415D
	je	@@1	;@74163
	mov	es, word ptr ds:[6644h]	;@74165
	mov	bx, word ptr es:[di]	;@74169
	push	word ptr es:[bx+4]	;@7416C
	mov	bx, word ptr ds:[65B4h]	;@74170
	mov	es, word ptr ds:[7A46h]	;@74174
	push	word ptr es:[bx+4]	;@74178
	call	far ptr PM_0B71F	;@7417C
	mov	word ptr [bp-4], ax	;@74181
	jmp	short @@2	;@74184
@@1:	mov	word ptr [bp-4], 0	;@74186
@@2:	push	word ptr [bp-4]	;@7418B
	xor	ax, ax	;@7418E
	push	ax	;@74190
	call	far ptr PM_0ADD3	;@74191
	mov	si, ax	;@74196
	or	si, si	;@74198
	je	@@3	;@7419A
	mov	ax, 6Bh	;@7419C
	push	ax	;@7419F
	push	word ptr [bp-4]	;@741A0
	call	far ptr PM_0B413	;@741A3
	push	ax	;@741A8
	push	word ptr ds:[60E4h]	;@741A9
	xor	ax, ax	;@741AD
	xor	dx, dx	;@741AF
	push	ax	;@741B1
	push	dx	;@741B2
	call	far ptr PM_0B445	;@741B3
	push	ax	;@741B8
	push	si	;@741B9
	call	far ptr PM_0B3B9	;@741BA
	mov	si, ax	;@741BF
@@3:	push	si	;@741C1
	mov	al, 0	;@741C2
	push	ax	;@741C4
	xor	ax, ax	;@741C5
	push	ax	;@741C7
	call	far ptr PM_0ADBF	;@741C8
	push	ax	;@741CD
	call	far ptr PM_0B3A5	;@741CE
	mov	si, ax	;@741D3
	push	si	;@741D5
	xor	ax, ax	;@741D6
	push	ax	;@741D8
	call	far ptr PM_0AE55_238	;@741D9
	push	ax	;@741DE
	call	far ptr PM_0B3A5	;@741DF
	mov	si, ax	;@741E4
	push	si	;@741E6
	push	word ptr [bp-2]	;@741E7
	push	word ptr [bp+8]	;@741EA
	call	far ptr PM_0AE7D	;@741ED
	push	ax	;@741F2
	call	far ptr PM_0B3A5	;@741F3
	mov	si, ax	;@741F8
	push	si	;@741FA
	mov	ax, 1Dh	;@741FB
	push	ax	;@741FE
	push	word ptr [bp-2]	;@741FF
	call	far ptr PM_0B413	;@74202
	push	ax	;@74207
	call	far ptr PM_0B3AF_2D8	;@74208
	push	ax	;@7420D
	call	far ptr PM_0B3A5	;@7420E
	mov	si, ax	;@74213
	pop	di	;@74215
	pop	si	;@74216
	mov	sp, bp	;@74217
	pop	bp	;@74219
	retf	4	;@7421A
BUILD_IMPLICIT_DESTRUCTOR:	push	bp	;@7421D
	mov	bp, sp	;@7421E
	sub	sp, 4	;@74220
	push	si	;@74223
	mov	bx, word ptr [bp+6]	;@74224
	mov	es, word ptr ds:[65B6h]	;@74227
	mov	si, word ptr es:[bx+9]	;@7422B
	mov	es, word ptr ds:[6644h]	;@7422F
	push	word ptr es:[si+4]	;@74233
	mov	bx, word ptr ds:[65B4h]	;@74237
	mov	es, word ptr ds:[7A46h]	;@7423B
	push	word ptr es:[bx+4]	;@7423F
	call	far ptr PM_0B71F	;@74243
	mov	word ptr [bp-2], ax	;@74248
	mov	es, word ptr ds:[6644h]	;@7424B
	mov	bx, word ptr es:[si]	;@7424F
	push	word ptr es:[bx+4]	;@74252
	mov	bx, word ptr ds:[65B4h]	;@74256
	mov	es, word ptr ds:[7A46h]	;@7425A
	push	word ptr es:[bx+4]	;@7425E
	call	far ptr PM_0B71F	;@74262
	mov	word ptr [bp-4], ax	;@74267
	push	word ptr [bp+8]	;@7426A
	push	word ptr [bp-2]	;@7426D
	mov	al, 1	;@74270
	push	ax	;@74272
	push	word ptr [bp-4]	;@74273
	call	far ptr PM_0ADC4	;@74276
	pop	si	;@7427B
	mov	sp, bp	;@7427C
	pop	bp	;@7427E
	retf	4	;@7427F
BUILD_SPECIAL_MEMBER_BODY_O167:	push	bp	;@74282
	mov	bp, sp	;@74283
	push	si	;@74285
	push	di	;@74286
	mov	si, word ptr [bp+6]	;@74287
	mov	es, word ptr ds:[662Ch]	;@7428A
	mov	bx, word ptr es:[si]	;@7428E
	mov	di, word ptr es:[bx+4]	;@74291
	mov	bx, word ptr es:[si+0Dh]	;@74295
	cmp	bx, 3	;@74299
	ja	@@6	;@7429C
	shl	bx, 1	;@7429E
	jmp	word ptr cs:[bx+0C48h]	;@742A0
	push	di	;@742A5
	call	CHECK_ASSIGN_MEMBERS	;@742A6
	or	al, al	;@742A9
	je	@@1	;@742AB
	push	di	;@742AD
	mov	es, word ptr ds:[662Ch]	;@742AE
	push	word ptr es:[si+4]	;@742B2
	push	cs	;@742B6
	call	BUILD_ASSIGN_BODY	;@742B7
	jmp	short @@3	;@742BA
@@1:	xor	ax, ax	;@742BC
	push	ax	;@742BE
	push	ax	;@742BF
	call	far ptr PM_0B44F	;@742C0
@@2:	jmp	short @@7	;@742C5
	push	di	;@742C7
	call	CHECK_COPY_CTOR_MEMBERS	;@742C8
	or	al, al	;@742CB
	je	@@4	;@742CD
	push	di	;@742CF
	mov	es, word ptr ds:[662Ch]	;@742D0
	push	word ptr es:[si+4]	;@742D4
	push	cs	;@742D8
	call	BUILD_COPY_CTOR_BODY	;@742D9
@@3:	jmp	@@2	;@742DC
@@4:	jmp	@@1	;@742DE
	db	0EBh, 0E3h	;@742E0
	push	di	;@742E2
	mov	es, word ptr ds:[662Ch]	;@742E3
	push	word ptr es:[si+4]	;@742E7
	push	cs	;@742EB
	call	BUILD_DEFAULT_CTOR_BODY	;@742EC
	jmp	short @@5	;@742EF
	push	di	;@742F1
	mov	es, word ptr ds:[662Ch]	;@742F2
	push	word ptr es:[si+4]	;@742F6
	push	cs	;@742FA
	call	BUILD_IMPLICIT_DESTRUCTOR	;@742FB
@@5:	jmp	short @@7	;@742FE
@@6:	xor	ax, ax	;@74300
@@7:	pop	di	;@74302
	pop	si	;@74303
	pop	bp	;@74304
	retf	2	;@74305
	db	0E5h, 0Bh, 7, 0Ch, 22h, 0Ch, 31h, 0Ch	;@74308
O167	ends

G74310	segment byte public 'CODE'
	db	0D7h, 3, 90h, 3, 59h, 3, 53h, 3, 4Dh, 3, 42h, 3, 3Ah, 3, 2Eh, 3	;@74310
	db	1Eh, 3, 17h, 3, 0Ch, 3, 6, 3, 0F5h, 2, 0DFh, 2, 0D1h, 2, 61h, 2
	db	25h, 2, 0F2h, 1, 0ECh, 1, 0E3h, 1, 0ACh, 1, 66h, 1, 0Fh, 1, 0C9h
	db	0, 8Eh, 0, 7Eh, 0, 61h, 0, 54h, 0, 0FDh, 7, 0F7h, 7, 0EAh, 7, 0CEh
	db	7, 0C8h, 7, 0B4h, 7, 0AEh, 7, 81h, 7, 7Bh, 7, 64h, 7, 0BCh, 6
	db	0B6h, 6, 9Fh, 6, 99h, 6, 93h, 6, 68h, 6, 56h, 6, 4Bh, 6, 39h, 6
	db	2Fh, 6, 20h, 6, 0Eh, 6, 3, 6, 0F4h, 5, 0E2h, 5, 0ACh, 5, 8Ah, 5
	db	3Dh, 5, 2Ch, 5, 15h, 5, 0Fh, 5, 9, 5, 0FEh, 4, 0F6h, 4, 0EAh, 4
	db	0DAh, 4, 0D3h, 4, 0C8h, 4, 0C2h, 4, 0B1h, 4, 0ABh, 4, 98h, 4, 8Ah
	db	4, 62h, 4, 0B9h, 0Bh, 0A5h, 0Bh, 86h, 0Bh, 51h, 0Bh, 4Bh, 0Bh
	db	45h, 0Bh, 36h, 0Bh, 30h, 0Bh, 22h, 0Bh, 1Ch, 0Bh, 11h, 0Bh, 0Bh
	db	0Bh, 0FDh, 0Ah, 0F6h, 0Ah, 0E6h, 0Ah, 0D4h, 0Ah, 0BFh, 0Ah, 89h
	db	0Ah, 53h, 0Ah, 4Dh, 0Ah, 47h, 0Ah, 38h, 0Ah, 32h, 0Ah, 0Eh, 0Ah
	db	8, 0Ah, 0FEh, 9, 60h, 9, 54h, 9, 48h, 9, 2Fh, 9, 1Dh, 9, 12h, 9
	db	0, 9, 0F6h, 8, 0B6h, 8, 0A1h, 8, 65h, 8, 3Dh, 8, 3, 8, 3, 0Ch
G74310	ends

O168	segment para public 'CODE'
	assume	cs:O168
MEMBER_RESULT_TYPE:	inc	bp	;@743F0
	push	bp	;@743F1
	mov	bp, sp	;@743F2
	push	si	;@743F4
	mov	si, word ptr [bp+4]	;@743F5
	mov	es, word ptr ds:[7AC0h]	;@743F8
	mov	al, byte ptr es:[si+4]	;@743FC
	mov	ah, 0	;@74400
	and	ax, 3	;@74402
	or	ax, ax	;@74405
	je	@@1	;@74407
	cmp	ax, 1	;@74409
	je	@@2	;@7440C
	jmp	short @@3	;@7440E
@@1:	mov	es, word ptr ds:[7AC0h]	;@74410
	mov	ax, word ptr es:[si+0Ah]	;@74414
	jmp	short @@4	;@74418
@@2:	jmp	@@1	;@7441A
@@3:	mov	es, word ptr ds:[7AC0h]	;@7441C
	mov	bx, word ptr es:[si+6]	;@74420
	mov	es, word ptr ds:[662Ch]	;@74424
	mov	bx, word ptr es:[bx]	;@74428
	mov	ax, word ptr es:[bx+4]	;@7442B
@@4:	pop	si	;@7442F
	pop	bp	;@74430
	dec	bp	;@74431
	ret	2	;@74432
FIND_MEMBER_IN_BASES_O168:	push	bp	;@74435
	mov	bp, sp	;@74436
	sub	sp, 0Ch	;@74438
	push	si	;@7443B
	push	di	;@7443C
	mov	word ptr [bp-2], 0	;@7443D
	push	word ptr [bp+14h]	;@74442
	push	word ptr [bp+12h]	;@74445
	call	far ptr PM_0B765	;@74448
	mov	si, ax	;@7444D
	mov	word ptr [bp-4], 0	;@7444F
	cmp	byte ptr ds:[64BCh], 0	;@74454
	jne	@@1	;@74459
	jmp	@@12	;@7445B
@@1:	or	si, si	;@7445E
	je	@@2	;@74460
	jmp	@@12	;@74462
@@2:	mov	bx, word ptr [bp+12h]	;@74465
	mov	es, word ptr ds:[65B6h]	;@74468
	mov	bx, word ptr es:[bx+5]	;@7446C
	mov	es, word ptr ds:[615Ah]	;@74470
	mov	di, word ptr es:[bx+0Ch]	;@74474
	jmp	@@11	;@74478
@@3:	push	word ptr [bp+14h]	;@7447B
	mov	es, word ptr ds:[6624h]	;@7447E
	push	word ptr es:[di+2]	;@74482
	push	ss	;@74486
	lea	ax, [bp-2]	;@74487
	push	ax	;@7448A
	push	ss	;@7448B
	lea	ax, [bp-6]	;@7448C
	push	ax	;@7448F
	push	ss	;@74490
	lea	ax, [bp-8]	;@74491
	push	ax	;@74494
	push	cs	;@74495
	call	FIND_MEMBER_IN_BASES_O168	;@74496
	cmp	word ptr [bp-2], 0	;@74499
	je	@@4	;@7449D
	mov	si, word ptr [bp-6]	;@7449F
	jmp	@@12	;@744A2
@@4:	cmp	word ptr [bp-6], 0	;@744A5
	jne	@@5	;@744A9
	jmp	@@10	;@744AB
@@5:	mov	es, word ptr ds:[6624h]	;@744AE
	mov	al, byte ptr es:[di+7]	;@744B2
	mov	ah, 0	;@744B6
	or	word ptr [bp-8], ax	;@744B8
	or	si, si	;@744BB
	jne	@@6	;@744BD
	mov	si, word ptr [bp-6]	;@744BF
	mov	ax, word ptr [bp-8]	;@744C2
	mov	word ptr [bp-4], ax	;@744C5
	jmp	@@10	;@744C8
@@6:	cmp	word ptr [bp-4], 0	;@744CB
	je	@@7	;@744CF
	cmp	si, word ptr [bp-6]	;@744D1
	je	@@10	;@744D4
@@7:	mov	ax, word ptr [bp-4]	;@744D6
	cmp	ax, word ptr [bp-8]	;@744D9
	je	@@9	;@744DC
	mov	es, word ptr ds:[7AC0h]	;@744DE
	mov	al, byte ptr es:[si+4]	;@744E2
	mov	ah, 0	;@744E6
	and	ax, 3	;@744E8
	cmp	ax, 3	;@744EB
	jne	@@9	;@744EE
	mov	bx, word ptr [bp-6]	;@744F0
	mov	al, byte ptr es:[bx+4]	;@744F3
	mov	ah, 0	;@744F7
	and	ax, 3	;@744F9
	cmp	ax, 3	;@744FC
	jne	@@9	;@744FF
	push	si	;@74501
	call	MEMBER_RESULT_TYPE	;@74502
	mov	word ptr [bp-0Ah], ax	;@74505
	push	word ptr [bp-6]	;@74508
	call	MEMBER_RESULT_TYPE	;@7450B
	mov	word ptr [bp-0Ch], ax	;@7450E
	cmp	word ptr [bp-8], 0	;@74511
	je	@@8	;@74515
	push	word ptr [bp-0Ch]	;@74517
	push	word ptr [bp-0Ah]	;@7451A
	mov	al, 0	;@7451D
	push	ax	;@7451F
	call	far ptr PM_0AE32	;@74520
	or	al, al	;@74525
	jne	@@10	;@74527
@@8:	cmp	word ptr [bp-4], 0	;@74529
	je	@@9	;@7452D
	push	word ptr [bp-0Ah]	;@7452F
	push	word ptr [bp-0Ch]	;@74532
	mov	al, 0	;@74535
	push	ax	;@74537
	call	far ptr PM_0AE32	;@74538
	or	al, al	;@7453D
	je	@@9	;@7453F
	mov	si, word ptr [bp-6]	;@74541
	mov	word ptr [bp-4], 0	;@74544
	jmp	short @@10	;@74549
@@9:	mov	ax, word ptr [bp+12h]	;@7454B
	mov	word ptr [bp-2], ax	;@7454E
	jmp	short @@12	;@74551
@@10:	mov	es, word ptr ds:[6624h]	;@74553
	mov	di, word ptr es:[di]	;@74557
@@11:	or	di, di	;@7455A
	je	@@12	;@7455C
	jmp	@@3	;@7455E
@@12:	les	bx, dword ptr [bp+0Ah]	;@74561
	mov	word ptr es:[bx], si	;@74564
	les	bx, dword ptr [bp+0Eh]	;@74567
	mov	ax, word ptr [bp-2]	;@7456A
	mov	word ptr es:[bx], ax	;@7456D
	les	bx, dword ptr [bp+6]	;@74570
	mov	ax, word ptr [bp-4]	;@74573
	mov	word ptr es:[bx], ax	;@74576
	pop	di	;@74579
	pop	si	;@7457A
	mov	sp, bp	;@7457B
	pop	bp	;@7457D
	retf	10h	;@7457E
FIND_MEMBER_REPORT_O168:	push	bp	;@74581
	mov	bp, sp	;@74582
	sub	sp, 6	;@74584
	push	word ptr [bp+8]	;@74587
	push	word ptr [bp+6]	;@7458A
	push	ss	;@7458D
	lea	ax, [bp-4]	;@7458E
	push	ax	;@74591
	push	ss	;@74592
	lea	ax, [bp-2]	;@74593
	push	ax	;@74596
	push	ss	;@74597
	lea	ax, [bp-6]	;@74598
	push	ax	;@7459B
	push	cs	;@7459C
	call	FIND_MEMBER_IN_BASES_O168	;@7459D
	cmp	word ptr [bp-4], 0	;@745A0
	je	@@1	;@745A4
	mov	ax, 65h	;@745A6
	push	ax	;@745A9
	push	word ptr [bp-2]	;@745AA
	call	far ptr PM_0AEE8	;@745AD
	push	dx	;@745B2
	push	ax	;@745B3
	push	word ptr [bp-4]	;@745B4
	call	far ptr PM_0B2A8	;@745B7
	push	dx	;@745BC
	push	ax	;@745BD
	call	far ptr PM_0AEDE	;@745BE
@@1:	mov	ax, word ptr [bp-2]	;@745C3
	mov	sp, bp	;@745C6
	pop	bp	;@745C8
	retf	4	;@745C9
FIND_MEMBER_QUIET_O168:	push	bp	;@745CC
	mov	bp, sp	;@745CD
	sub	sp, 6	;@745CF
	push	word ptr [bp+8]	;@745D2
	push	word ptr [bp+6]	;@745D5
	push	ss	;@745D8
	lea	ax, [bp-4]	;@745D9
	push	ax	;@745DC
	push	ss	;@745DD
	lea	ax, [bp-2]	;@745DE
	push	ax	;@745E1
	push	ss	;@745E2
	lea	ax, [bp-6]	;@745E3
	push	ax	;@745E6
	push	cs	;@745E7
	call	FIND_MEMBER_IN_BASES_O168	;@745E8
	mov	ax, word ptr [bp-2]	;@745EB
	mov	sp, bp	;@745EE
	pop	bp	;@745F0
	retf	4	;@745F1
ACCESS_MODE_VIA_BASES:	push	bp	;@745F4
	mov	bp, sp	;@745F5
	sub	sp, 6	;@745F7
	push	si	;@745FA
	push	di	;@745FB
	mov	di, word ptr [bp+6]	;@745FC
	push	di	;@745FF
	push	word ptr [bp+8]	;@74600
	mov	ax, 1	;@74603
	push	ax	;@74606
	call	far ptr PM_0AD10	;@74607
	or	al, al	;@7460C
	jne	@@1	;@7460E
	push	word ptr [bp+8]	;@74610
	push	di	;@74613
	mov	al, 0	;@74614
	push	ax	;@74616
	call	far ptr PM_0AE32	;@74617
	mov	ah, 0	;@7461C
	or	ax, ax	;@7461E
	jne	@@2	;@74620
@@1:	mov	ax, word ptr [bp+0Ch]	;@74622
	jmp	@@12	;@74625
@@2:	mov	es, word ptr ds:[65B6h]	;@74628
	mov	bx, word ptr es:[di+5]	;@7462C
	mov	es, word ptr ds:[615Ah]	;@74630
	mov	ax, word ptr es:[bx+0Eh]	;@74634
	mov	word ptr [bp-6], ax	;@74638
	mov	es, word ptr ds:[65FEh]	;@7463B
	mov	ax, word ptr [bp+0Ah]	;@7463F
	mov	word ptr es:[2], ax	;@74642
	jmp	short @@4	;@74646
@@3:	mov	es, word ptr ds:[65FEh]	;@74648
	mov	bx, word ptr [bp-6]	;@7464C
	mov	ax, word ptr es:[bx]	;@7464F
	mov	word ptr [bp-6], ax	;@74652
@@4:	mov	bx, word ptr [bp-6]	;@74655
	mov	es, word ptr ds:[65FEh]	;@74658
	mov	ax, word ptr es:[bx+2]	;@7465C
	cmp	ax, word ptr [bp+0Ah]	;@74660
	jne	@@3	;@74663
	cmp	word ptr [bp-6], 0	;@74665
	je	@@5	;@74669
	jmp	@@1	;@7466B
@@5:	mov	word ptr [bp-2], 3	;@7466D
	mov	es, word ptr ds:[65B6h]	;@74672
	mov	bx, word ptr es:[di+5]	;@74676
	mov	es, word ptr ds:[615Ah]	;@7467A
	mov	si, word ptr es:[bx+0Ch]	;@7467E
	jmp	short @@10	;@74682
@@6:	push	word ptr [bp+0Ch]	;@74684
	push	word ptr [bp+0Ah]	;@74687
	push	word ptr [bp+8]	;@7468A
	mov	es, word ptr ds:[6624h]	;@7468D
	push	word ptr es:[si+2]	;@74691
	push	cs	;@74695
	call	ACCESS_MODE_VIA_BASES	;@74696
	mov	word ptr [bp-4], ax	;@74699
	cmp	word ptr [bp-4], 1	;@7469C
	jle	@@7	;@746A0
	mov	word ptr [bp-4], 3	;@746A2
	jmp	short @@8	;@746A7
@@7:	mov	es, word ptr ds:[6624h]	;@746A9
	mov	al, byte ptr es:[si+6]	;@746AD
	mov	ah, 0	;@746B1
	or	ax, ax	;@746B3
	jne	@@8	;@746B5
	mov	word ptr [bp-4], 2	;@746B7
@@8:	mov	ax, word ptr [bp-4]	;@746BC
	cmp	ax, word ptr [bp-2]	;@746BF
	jge	@@9	;@746C2
	mov	word ptr [bp-2], ax	;@746C4
@@9:	mov	es, word ptr ds:[6624h]	;@746C7
	mov	si, word ptr es:[si]	;@746CB
@@10:	or	si, si	;@746CE
	je	@@11	;@746D0
	cmp	word ptr [bp-2], 0	;@746D2
	jg	@@6	;@746D6
@@11:	mov	ax, word ptr [bp-2]	;@746D8
@@12:	pop	di	;@746DB
	pop	si	;@746DC
	mov	sp, bp	;@746DD
	pop	bp	;@746DF
	retf	8	;@746E0
IS_FRIEND_O168:	push	bp	;@746E3
	mov	bp, sp	;@746E4
	push	si	;@746E6
	push	di	;@746E7
	mov	di, word ptr [bp+6]	;@746E8
	mov	si, word ptr ds:[60FCh]	;@746EB
	mov	es, word ptr ds:[6606h]	;@746EF
	mov	word ptr es:[2], di	;@746F3
	mov	si, word ptr ds:[60FCh]	;@746F8
	jmp	short @@2	;@746FC
@@1:	mov	es, word ptr ds:[6606h]	;@746FE
	mov	si, word ptr es:[si]	;@74702
@@2:	mov	es, word ptr ds:[6606h]	;@74705
	cmp	word ptr es:[si+2], di	;@74709
	jne	@@1	;@7470D
	or	si, si	;@7470F
	jne	@@5	;@74711
	cmp	word ptr ds:[6654h], 0	;@74713
	je	@@5	;@74718
	mov	bx, word ptr ds:[6654h]	;@7471A
	mov	es, word ptr ds:[65B6h]	;@7471E
	mov	bx, word ptr es:[bx+5]	;@74722
	mov	es, word ptr ds:[615Ah]	;@74726
	mov	si, word ptr es:[bx+0Ah]	;@7472A
	jmp	short @@4	;@7472E
@@3:	mov	es, word ptr ds:[6606h]	;@74730
	mov	si, word ptr es:[si]	;@74734
@@4:	mov	es, word ptr ds:[6606h]	;@74737
	cmp	word ptr es:[si+2], di	;@7473B
	jne	@@3	;@7473F
@@5:	or	si, si	;@74741
	je	@@6	;@74743
	mov	ax, 1	;@74745
	jmp	short @@7	;@74748
@@6:	xor	ax, ax	;@7474A
@@7:	pop	di	;@7474C
	pop	si	;@7474D
	pop	bp	;@7474E
	retf	2	;@7474F
ACCESS_ALLOWED:	push	bp	;@74752
	mov	bp, sp	;@74753
	push	si	;@74755
	push	di	;@74756
	mov	si, word ptr [bp+0Ah]	;@74757
	mov	di, word ptr [bp+8]	;@7475A
	or	di, di	;@7475D
	je	@@1	;@7475F
	cmp	si, 4	;@74761
	jne	@@2	;@74764
@@1:	mov	al, 1	;@74766
	jmp	@@17	;@74768
@@2:	mov	es, word ptr ds:[65B6h]	;@7476B
	mov	bx, word ptr es:[di+5]	;@7476F
	mov	es, word ptr ds:[615Ah]	;@74773
	push	word ptr es:[bx+6]	;@74777
	push	cs	;@7477B
	call	IS_FRIEND_O168	;@7477C
	or	al, al	;@7477F
	je	@@6	;@74781
	cmp	word ptr [bp+6], 0	;@74783
	je	@@3	;@74787
	push	di	;@74789
	push	word ptr [bp+6]	;@7478A
	mov	al, 0	;@7478D
	push	ax	;@7478F
	call	far ptr PM_0AE32	;@74790
	or	al, al	;@74795
	je	@@6	;@74797
@@3:	cmp	si, 3	;@74799
	je	@@5	;@7479C
@@4:	mov	ax, 1	;@7479E
	jmp	@@15	;@747A1
@@5:	jmp	@@14	;@747A4
	db	0E9h, 0A1h, 0	;@747A7
@@6:	push	si	;@747AA
	push	word ptr [bp+0Ch]	;@747AB
	push	di	;@747AE
	push	word ptr [bp+6]	;@747AF
	push	cs	;@747B2
	call	ACCESS_MODE_VIA_BASES	;@747B3
	mov	si, ax	;@747B6
	or	si, si	;@747B8
	jne	@@7	;@747BA
	jmp	@@1	;@747BC
@@7:	cmp	word ptr ds:[6654h], 0	;@747BE
	je	@@13	;@747C3
	push	word ptr ds:[6654h]	;@747C5
	push	di	;@747C9
	mov	ax, 1	;@747CA
	push	ax	;@747CD
	call	far ptr PM_0AD10	;@747CE
	or	al, al	;@747D3
	jne	@@8	;@747D5
	push	word ptr ds:[6654h]	;@747D7
	push	word ptr [bp+6]	;@747DB
	mov	ax, 1	;@747DE
	push	ax	;@747E1
	call	far ptr PM_0AD10	;@747E2
	or	al, al	;@747E7
	je	@@11	;@747E9
@@8:	cmp	si, 3	;@747EB
	je	@@10	;@747EE
@@9:	jmp	@@4	;@747F0
@@10:	jmp	short @@14	;@747F2
	db	0EBh, 55h	;@747F4
@@11:	push	di	;@747F6
	push	word ptr ds:[6654h]	;@747F7
	mov	al, 0	;@747FB
	push	ax	;@747FD
	call	far ptr PM_0AE32	;@747FE
	or	al, al	;@74803
	je	@@13	;@74805
	push	word ptr ds:[6654h]	;@74807
	push	word ptr [bp+6]	;@7480B
	mov	ax, 1	;@7480E
	push	ax	;@74811
	call	far ptr PM_0AD10	;@74812
	or	al, al	;@74817
	je	@@13	;@74819
	cmp	si, 1	;@7481B
	jg	@@12	;@7481E
	jmp	@@4	;@74820
@@12:	jmp	short @@14	;@74823
	db	0EBh, 24h	;@74825
@@13:	mov	bx, word ptr [bp+6]	;@74827
	mov	es, word ptr ds:[65B6h]	;@7482A
	mov	bx, word ptr es:[bx+5]	;@7482E
	mov	es, word ptr ds:[615Ah]	;@74832
	push	word ptr es:[bx+6]	;@74836
	push	cs	;@7483A
	call	IS_FRIEND_O168	;@7483B
	or	al, al	;@7483E
	je	@@16	;@74840
	cmp	si, 3	;@74842
	je	@@14	;@74845
	jmp	@@9	;@74847
@@14:	xor	ax, ax	;@74849
@@15:	jmp	short @@17	;@7484B
@@16:	mov	al, 0	;@7484D
@@17:	pop	di	;@7484F
	pop	si	;@74850
	pop	bp	;@74851
	retf	8	;@74852
MEMBER_ACCESSIBLE_O168:	push	bp	;@74855
	mov	bp, sp	;@74856
	push	si	;@74858
	push	di	;@74859
	mov	si, word ptr [bp+8]	;@7485A
	mov	es, word ptr ds:[7AC0h]	;@7485D
	mov	al, byte ptr es:[si+4]	;@74861
	mov	ah, 0	;@74865
	and	ax, 3	;@74867
	mov	bx, ax	;@7486A
	cmp	bx, 3	;@7486C
	ja	@@2	;@7486F
	shl	bx, 1	;@74871
	jmp	word ptr cs:[bx+4C8h]	;@74873
@@1:	mov	es, word ptr ds:[7AC0h]	;@74878
	mov	di, word ptr es:[si+0Ah]	;@7487C
	jmp	short @@2	;@74880
	jmp	@@1	;@74882
	mov	es, word ptr ds:[7AC0h]	;@74884
	mov	bx, word ptr es:[si+6]	;@74888
	mov	es, word ptr ds:[662Ch]	;@7488C
	mov	bx, word ptr es:[bx]	;@74890
	mov	di, word ptr es:[bx+4]	;@74893
@@2:	push	si	;@74897
	mov	es, word ptr ds:[7AC0h]	;@74898
	mov	al, byte ptr es:[si+4]	;@7489C
	mov	ah, 0	;@748A0
	sar	ax, 1	;@748A2
	sar	ax, 1	;@748A4
	and	ax, 7	;@748A6
	push	ax	;@748A9
	push	di	;@748AA
	push	word ptr [bp+6]	;@748AB
	push	cs	;@748AE
	call	ACCESS_ALLOWED	;@748AF
	pop	di	;@748B2
	pop	si	;@748B3
	pop	bp	;@748B4
	retf	4	;@748B5
	db	88h, 4, 92h, 4, 94h, 4, 94h, 4	;@748B8
SYMBOL_ACCESSIBLE_O168:	push	bp	;@748C0
	mov	bp, sp	;@748C1
	dec	sp	;@748C3
	dec	sp	;@748C4
	push	si	;@748C5
	mov	si, word ptr [bp+8]	;@748C6
	mov	es, word ptr ds:[662Ch]	;@748C9
	push	word ptr es:[si+2]	;@748CD
	mov	bx, word ptr es:[si]	;@748D1
	push	word ptr es:[bx+4]	;@748D4
	call	far ptr PM_0B765	;@748D8
	mov	word ptr [bp-2], ax	;@748DD
	push	word ptr [bp-2]	;@748E0
	mov	es, word ptr ds:[662Ch]	;@748E3
	mov	al, byte ptr es:[si+0Ch]	;@748E7
	mov	ah, 0	;@748EB
	sar	ax, 1	;@748ED
	sar	ax, 1	;@748EF
	push	ax	;@748F1
	mov	bx, word ptr es:[si]	;@748F2
	push	word ptr es:[bx+4]	;@748F5
	push	word ptr [bp+6]	;@748F9
	push	cs	;@748FC
	call	ACCESS_ALLOWED	;@748FD
	pop	si	;@74900
	mov	sp, bp	;@74901
	pop	bp	;@74903
	retf	4	;@74904
O168	ends

G74907	segment byte public 'CODE'
	db	0F5h, 3, 0E1h, 3, 0A3h, 3, 2Ah, 2, 1Ah, 2, 0D1h, 1, 0CAh, 1, 0C0h	;@74907
	db	1, 4Bh, 1, 33h, 1, 5Bh, 0, 0EBh, 4, 25h, 4, 11h, 4, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0
G74907	ends

O169	segment para public 'CODE'
	assume	cs:O169
EMIT_HEX_BYTE_LIST_O169:	push	bp	;@74930
	mov	bp, sp	;@74931
	dec	sp	;@74933
	dec	sp	;@74934
	push	si	;@74935
	push	di	;@74936
	mov	ax, word ptr ds:[5944h]	;@74937
	mov	word ptr [bp-2], ax	;@7493A
	call	far ptr PM_0C212	;@7493D
	inc	ax	;@74942
	mov	si, ax	;@74943
	cmp	byte ptr [si], 0E6h	;@74945
	je	@@1	;@74948
	mov	word ptr ds:[5944h], 0FFFFh	;@7494A
@@1:	push	ds	;@74950
	mov	ax, 383Ah	;@74951
@@2:	push	ax	;@74954
	call	far ptr PM_0C3F2	;@74955
	xor	di, di	;@7495A
@@3:	mov	al, byte ptr [si]	;@7495C
	cbw	;@7495E
	push	ax	;@7495F
	call	far ptr PM_0C729	;@74960
	inc	di	;@74965
	inc	si	;@74966
	dec	word ptr [bp+6]	;@74967
	cmp	word ptr [bp+6], 1	;@7496A
	jle	@@4	;@7496E
	cmp	di, 14h	;@74970
	jl	@@3	;@74973
	push	ds	;@74975
	mov	ax, 3845h	;@74976
	jmp	@@2	;@74979
@@4:	push	ds	;@7497B
	mov	ax, 3853h	;@7497C
	push	ax	;@7497F
	call	far ptr PM_0C3F2	;@74980
	mov	ax, word ptr [bp-2]	;@74985
	mov	word ptr ds:[5944h], ax	;@74988
	pop	di	;@7498B
	pop	si	;@7498C
	mov	sp, bp	;@7498D
	pop	bp	;@7498F
	retf	2	;@74990
EMIT_ASM_EXTERNALS_O169:	push	bp	;@74993
	mov	bp, sp	;@74994
	sub	sp, 0Ch	;@74996
	push	si	;@74999
	push	di	;@7499A
	mov	bx, word ptr ds:[8810h]	;@7499B
	mov	es, word ptr ds:[7A46h]	;@7499F
	mov	ax, word ptr es:[bx+6]	;@749A3
	mov	word ptr [bp-8], ax	;@749A7
	mov	si, word ptr [bp-8]	;@749AA
	jmp	@@27	;@749AD
@@1:	mov	es, word ptr ds:[65DEh]	;@749B0
	test	word ptr es:[si+6], 0C0h	;@749B4
	jne	@@2	;@749BA
	jmp	@@26	;@749BC
@@2:	mov	es, word ptr ds:[65DEh]	;@749BF
	mov	al, byte ptr es:[si+5]	;@749C3
	mov	ah, 0	;@749C7
	cmp	ax, 1	;@749C9
	jne	@@3	;@749CC
	jmp	@@13	;@749CE
@@3:	cmp	ax, 2	;@749D1
	je	@@5	;@749D4
	cmp	ax, 3	;@749D6
	jne	@@4	;@749D9
	jmp	@@16	;@749DB
@@4:	jmp	@@18	;@749DE
@@5:	mov	es, word ptr ds:[65DEh]	;@749E1
	test	word ptr es:[si+6], 800h	;@749E5
	je	@@10	;@749EB
	mov	di, word ptr es:[si+8]	;@749ED
	mov	word ptr [bp-4], 0	;@749F1
	mov	word ptr [bp-6], 1	;@749F6
	jmp	short @@7	;@749FB
@@6:	mov	es, word ptr ds:[65B6h]	;@749FD
	mov	cx, word ptr es:[di+5]	;@74A01
	mov	bx, word ptr es:[di+3]	;@74A05
	mov	dx, word ptr [bp-4]	;@74A09
	mov	ax, word ptr [bp-6]	;@74A0C
	call	far ptr PM_003A9	;@74A0F
	mov	word ptr [bp-4], dx	;@74A14
	mov	word ptr [bp-6], ax	;@74A17
	mov	es, word ptr ds:[65B6h]	;@74A1A
	mov	di, word ptr es:[di+7]	;@74A1E
@@7:	mov	es, word ptr ds:[65B6h]	;@74A22
	cmp	byte ptr es:[di], 11h	;@74A26
	je	@@6	;@74A2A
	push	si	;@74A2C
	mov	es, word ptr ds:[65DEh]	;@74A2D
	mov	ax, word ptr es:[si+0Ch]	;@74A31
	cmp	ax, word ptr ds:[886Eh]	;@74A35
	je	@@8	;@74A39
	mov	ax, 1	;@74A3B
	jmp	short @@9	;@74A3E
@@8:	xor	ax, ax	;@74A40
@@9:	push	ax	;@74A42
	push	di	;@74A43
	call	dword ptr ds:[8380h]	;@74A44
	push	ax	;@74A48
	push	word ptr [bp-4]	;@74A49
	push	word ptr [bp-6]	;@74A4C
	call	far ptr PM_0C72E	;@74A4F
	jmp	@@17	;@74A54
@@10:	push	ds	;@74A57
	mov	ax, 3856h	;@74A58
	push	ax	;@74A5B
	call	far ptr PM_0C3F2	;@74A5C
	push	si	;@74A61
	call	dword ptr ds:[82DCh]	;@74A62
	mov	ax, 3Ah	;@74A66
	push	ax	;@74A69
	call	far ptr PM_0C3E3	;@74A6A
	push	si	;@74A6F
	call	dword ptr ds:[837Ch]	;@74A70
	mov	ah, 0	;@74A74
	mov	word ptr [bp-2], ax	;@74A76
	cmp	word ptr [bp-2], 12h	;@74A79
	jne	@@11	;@74A7D
	mov	es, word ptr ds:[65DEh]	;@74A7F
	cmp	word ptr es:[si+0Ch], -1	;@74A83
	je	@@11	;@74A88
	push	ds	;@74A8A
	mov	ax, 385Eh	;@74A8B
	push	ax	;@74A8E
	jmp	short @@12	;@74A8F
@@11:	mov	bx, word ptr [bp-2]	;@74A91
	shl	bx, 1	;@74A94
	shl	bx, 1	;@74A96
	push	word ptr [bx+5944h]	;@74A98
	push	word ptr [bx+5942h]	;@74A9C
@@12:	call	far ptr PM_0C3F2	;@74AA0
	jmp	@@17	;@74AA5
	db	0EBh, 7Dh	;@74AA8
@@13:	mov	es, word ptr ds:[65DEh]	;@74AAA
	mov	bx, word ptr es:[si+8]	;@74AAE
	mov	es, word ptr ds:[65B6h]	;@74AB2
	cmp	byte ptr es:[bx], 12h	;@74AB6
	jne	@@14	;@74ABA
	mov	es, word ptr ds:[65DEh]	;@74ABC
	mov	bx, word ptr es:[si+8]	;@74AC0
	mov	es, word ptr ds:[65B6h]	;@74AC4
	test	byte ptr es:[bx+8], 80h	;@74AC8
	je	@@14	;@74ACD
	push	ds	;@74ACF
	mov	ax, 3863h	;@74AD0
	jmp	short @@15	;@74AD3
@@14:	push	ds	;@74AD5
	mov	ax, 386Fh	;@74AD6
@@15:	push	ax	;@74AD9
	call	far ptr PM_0C3F2	;@74ADA
	push	si	;@74ADF
	call	dword ptr ds:[82DCh]	;@74AE0
	push	ds	;@74AE4
	mov	ax, 3853h	;@74AE5
	push	ax	;@74AE8
	call	far ptr PM_0C3F2	;@74AE9
@@16:	mov	es, word ptr ds:[65DEh]	;@74AEE
	cmp	word ptr es:[si+0Ch], 0	;@74AF2
	jne	@@18	;@74AF7
	mov	es, word ptr ds:[65DEh]	;@74AF9
	mov	bx, word ptr es:[si+8]	;@74AFD
	mov	es, word ptr ds:[65B6h]	;@74B01
	cmp	byte ptr es:[bx], 12h	;@74B05
	je	@@18	;@74B09
	push	si	;@74B0B
	call	dword ptr ds:[82DCh]	;@74B0C
	push	ds	;@74B10
	mov	ax, 3878h	;@74B11
	push	ax	;@74B14
	call	far ptr PM_0C3F2	;@74B15
	mov	es, word ptr ds:[65DEh]	;@74B1A
	push	word ptr es:[si+0Eh]	;@74B1E
	call	far ptr PM_0C755	;@74B22
@@17:	push	ds	;@74B27
	mov	ax, 3853h	;@74B28
	push	ax	;@74B2B
	call	far ptr PM_0C3F2	;@74B2C
@@18:	mov	es, word ptr ds:[65DEh]	;@74B31
	cmp	byte ptr es:[si+5], 3	;@74B35
	je	@@19	;@74B3A
	jmp	@@26	;@74B3C
@@19:	cmp	word ptr es:[si+0Ch], 0	;@74B3F
	jne	@@20	;@74B44
	jmp	@@26	;@74B46
@@20:	test	word ptr es:[si+6], 400h	;@74B49
	je	@@24	;@74B4F
	mov	bx, word ptr es:[si+2]	;@74B51
	mov	es, word ptr ds:[7A4Eh]	;@74B55
	mov	bx, word ptr es:[bx+4]	;@74B59
	mov	ax, word ptr [bx]	;@74B5D
	mov	es, word ptr ds:[65DEh]	;@74B5F
	mov	bx, word ptr es:[si+2]	;@74B63
	mov	es, word ptr ds:[7A4Eh]	;@74B67
	mov	dx, word ptr es:[bx+2]	;@74B6B
	mov	word ptr [bp-0Ah], ax	;@74B6F
	mov	word ptr [bp-0Ch], dx	;@74B72
	jmp	short @@22	;@74B75
@@21:	les	bx, dword ptr [bp-0Ch]	;@74B77
	mov	al, byte ptr es:[bx]	;@74B7A
	cbw	;@74B7D
	mov	bx, ax	;@74B7E
	test	byte ptr [bx+5BA1h], 8	;@74B80
	jne	@@23	;@74B85
	inc	word ptr [bp-0Ch]	;@74B87
@@22:	les	bx, dword ptr [bp-0Ch]	;@74B8A
	cmp	byte ptr es:[bx], 0	;@74B8D
	jne	@@21	;@74B91
@@23:	les	bx, dword ptr [bp-0Ch]	;@74B93
	cmp	byte ptr es:[bx], 0	;@74B96
	jne	@@25	;@74B9A
	jmp	short @@26	;@74B9C
@@24:	cmp	byte ptr ds:[1736h], 0	;@74B9E
	je	@@26	;@74BA3
@@25:	mov	es, word ptr ds:[65DEh]	;@74BA5
	mov	byte ptr es:[si+5], 1	;@74BA9
	push	si	;@74BAE
	call	dword ptr ds:[82DCh]	;@74BAF
	push	ds	;@74BB3
	mov	ax, 3881h	;@74BB4
	push	ax	;@74BB7
	call	far ptr PM_0C3F2	;@74BB8
	mov	es, word ptr ds:[65DEh]	;@74BBD
	mov	byte ptr es:[si+5], 3	;@74BC1
	push	si	;@74BC6
	call	dword ptr ds:[82DCh]	;@74BC7
	push	ds	;@74BCB
	mov	ax, 3853h	;@74BCC
	push	ax	;@74BCF
	call	far ptr PM_0C3F2	;@74BD0
@@26:	mov	es, word ptr ds:[65DEh]	;@74BD5
	mov	si, word ptr es:[si]	;@74BD9
@@27:	or	si, si	;@74BDC
	je	@@28	;@74BDE
	jmp	@@1	;@74BE0
@@28:	cmp	byte ptr ds:[1720h], 0	;@74BE3
	je	@@29	;@74BE8
	push	word ptr [bp-8]	;@74BEA
	call	EMIT_ASM_FUNCTION_DEBUG	;@74BED
@@29:	pop	di	;@74BF0
	pop	si	;@74BF1
	mov	sp, bp	;@74BF2
	pop	bp	;@74BF4
	retf	;@74BF5
EMIT_ASM_FUNCTION_DEBUG:	inc	bp	;@74BF6
	push	bp	;@74BF7
	mov	bp, sp	;@74BF8
	dec	sp	;@74BFA
	dec	sp	;@74BFB
	push	si	;@74BFC
	push	ds	;@74BFD
	mov	ax, 383Ah	;@74BFE
	push	ax	;@74C01
	call	far ptr PM_0C3F2	;@74C02
	mov	ax, 0EAh	;@74C07
	push	ax	;@74C0A
	call	far ptr PM_0C729	;@74C0B
	push	ds	;@74C10
	mov	ax, 3887h	;@74C11
	push	ax	;@74C14
	call	far ptr PM_0C3F2	;@74C15
	mov	al, byte ptr ds:[1736h]	;@74C1A
	cbw	;@74C1D
	shl	ax, 1	;@74C1E
	shl	ax, 1	;@74C20
	shl	ax, 1	;@74C22
	push	ax	;@74C24
	mov	al, byte ptr ds:[170Fh]	;@74C25
	cbw	;@74C28
	pop	dx	;@74C29
	or	ax, dx	;@74C2A
	push	ax	;@74C2C
	call	far ptr PM_0C729	;@74C2D
	push	ds	;@74C32
	mov	ax, 3853h	;@74C33
	push	ax	;@74C36
	call	far ptr PM_0C3F2	;@74C37
	call	dword ptr ds:[8328h]	;@74C3C
	mov	si, word ptr [bp+4]	;@74C40
	jmp	@@8	;@74C43
@@1:	mov	es, word ptr ds:[65DEh]	;@74C46
	cmp	byte ptr es:[si+5], 3	;@74C4A
	je	@@2	;@74C4F
	jmp	@@7	;@74C51
@@2:	mov	es, word ptr ds:[65DEh]	;@74C54
	mov	bx, word ptr es:[si+8]	;@74C58
	mov	es, word ptr ds:[65B6h]	;@74C5C
	cmp	byte ptr es:[bx], 12h	;@74C60
	je	@@3	;@74C64
	jmp	@@7	;@74C66
@@3:	mov	byte ptr [bp-1], 0	;@74C69
	mov	es, word ptr ds:[65DEh]	;@74C6D
	test	word ptr es:[si+6], 20h	;@74C71
	je	@@6	;@74C77
	mov	bx, word ptr es:[si+8]	;@74C79
	mov	es, word ptr ds:[65B6h]	;@74C7D
	cmp	byte ptr es:[bx+7], 4	;@74C81
	jne	@@4	;@74C86
	mov	al, 98h	;@74C88
	jmp	short @@5	;@74C8A
@@4:	mov	al, 18h	;@74C8C
@@5:	or	byte ptr [bp-1], al	;@74C8E
@@6:	push	ds	;@74C91
	mov	ax, 388Ah	;@74C92
	push	ax	;@74C95
	call	far ptr PM_0C3F2	;@74C96
	mov	es, word ptr ds:[65DEh]	;@74C9B
	push	word ptr es:[si+2]	;@74C9F
	call	far ptr PM_0AECA	;@74CA3
	push	dx	;@74CA8
	push	ax	;@74CA9
	call	far ptr PM_0C3F2	;@74CAA
	mov	ax, 20h	;@74CAF
	push	ax	;@74CB2
	call	far ptr PM_0C3E3	;@74CB3
	mov	es, word ptr ds:[65DEh]	;@74CB8
	mov	bx, word ptr es:[si+8]	;@74CBC
	mov	es, word ptr ds:[65B6h]	;@74CC0
	push	word ptr es:[bx+1]	;@74CC4
	call	far ptr PM_0C764	;@74CC8
	mov	ax, 20h	;@74CCD
	push	ax	;@74CD0
	call	far ptr PM_0C3E3	;@74CD1
	mov	al, byte ptr [bp-1]	;@74CD6
	mov	ah, 0	;@74CD9
	push	ax	;@74CDB
	call	far ptr PM_0C764	;@74CDC
	push	ds	;@74CE1
	mov	ax, 3853h	;@74CE2
	push	ax	;@74CE5
	call	far ptr PM_0C3F2	;@74CE6
@@7:	mov	es, word ptr ds:[65DEh]	;@74CEB
	mov	si, word ptr es:[si]	;@74CEF
@@8:	or	si, si	;@74CF2
	je	@@9	;@74CF4
	jmp	@@1	;@74CF6
@@9:	pop	si	;@74CF9
	mov	sp, bp	;@74CFA
	pop	bp	;@74CFC
	dec	bp	;@74CFD
	ret	2	;@74CFE
EMIT_ASM_SYMBOL_NAME_O169:	push	bp	;@74D01
	mov	bp, sp	;@74D02
	sub	sp, 4	;@74D04
	push	si	;@74D07
	mov	si, word ptr [bp+6]	;@74D08
	mov	es, word ptr ds:[65DEh]	;@74D0B
	cmp	byte ptr es:[si+5], 4	;@74D0F
	jne	@@4	;@74D14
	mov	ax, word ptr es:[si+0Ch]	;@74D16
	cmp	ax, word ptr ds:[88E4h]	;@74D1A
	jne	@@1	;@74D1E
	push	ds	;@74D20
	mov	ax, 3895h	;@74D21
	jmp	short @@2	;@74D24
@@1:	push	ds	;@74D26
	mov	ax, 3898h	;@74D27
@@2:	push	ax	;@74D2A
	call	far ptr PM_0C3F2	;@74D2B
	push	si	;@74D30
	call	dword ptr ds:[837Ch]	;@74D31
	cmp	al, 2	;@74D35
	jbe	@@3	;@74D37
	mov	ax, 77h	;@74D39
	push	ax	;@74D3C
	call	far ptr PM_0C3E3	;@74D3D
@@3:	mov	ax, 2Bh	;@74D42
	push	ax	;@74D45
	call	far ptr PM_0C3E3	;@74D46
	mov	es, word ptr ds:[65DEh]	;@74D4B
	push	word ptr es:[si+0Eh]	;@74D4F
	call	far ptr PM_0C764	;@74D53
	jmp	@@12	;@74D58
@@4:	push	ds	;@74D5B
	mov	ax, 616Ch	;@74D5C
	push	ax	;@74D5F
	mov	es, word ptr ds:[65DEh]	;@74D60
	mov	bx, word ptr es:[si+2]	;@74D64
	mov	es, word ptr ds:[7A4Eh]	;@74D68
	mov	bx, word ptr es:[bx+4]	;@74D6C
	push	word ptr [bx]	;@74D70
	mov	es, word ptr ds:[65DEh]	;@74D72
	mov	bx, word ptr es:[si+2]	;@74D76
	mov	es, word ptr ds:[7A4Eh]	;@74D7A
	push	word ptr es:[bx+2]	;@74D7E
	call	far ptr PM_0AAA4	;@74D82
	mov	word ptr [bp-2], dx	;@74D87
	mov	word ptr [bp-4], ax	;@74D8A
	mov	es, word ptr ds:[65DEh]	;@74D8D
	cmp	byte ptr es:[si+5], 3	;@74D91
	jne	@@5	;@74D96
	jmp	short @@11	;@74D98
@@5:	mov	es, word ptr ds:[65DEh]	;@74D9A
	test	word ptr es:[si+6], 400h	;@74D9E
	je	@@8	;@74DA4
	jmp	short @@7	;@74DA6
@@6:	les	bx, dword ptr [bp-4]	;@74DA8
	mov	al, byte ptr es:[bx]	;@74DAB
	cbw	;@74DAE
	push	ax	;@74DAF
	call	far ptr PM_0A793	;@74DB0
	push	ax	;@74DB5
	call	far ptr PM_0C3E3	;@74DB6
	inc	word ptr [bp-4]	;@74DBB
@@7:	les	bx, dword ptr [bp-4]	;@74DBE
	cmp	byte ptr es:[bx], 0	;@74DC1
	jne	@@6	;@74DC5
	jmp	short @@12	;@74DC7
@@8:	mov	es, word ptr ds:[65DEh]	;@74DC9
	test	word ptr es:[si+6], 2000h	;@74DCD
	je	@@9	;@74DD3
	mov	ax, 40h	;@74DD5
	jmp	short @@10	;@74DD8
@@9:	cmp	byte ptr ds:[1736h], 0	;@74DDA
	je	@@11	;@74DDF
	mov	ax, 5Fh	;@74DE1
@@10:	push	ax	;@74DE4
	call	far ptr PM_0C3E3	;@74DE5
@@11:	push	word ptr [bp-2]	;@74DEA
	push	word ptr [bp-4]	;@74DED
	call	far ptr PM_0C3F2	;@74DF0
@@12:	pop	si	;@74DF5
	mov	sp, bp	;@74DF6
	pop	bp	;@74DF8
	retf	2	;@74DF9
O169	ends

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
	end
