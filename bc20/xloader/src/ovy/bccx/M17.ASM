	.286p
	locals
S0000	segment at 0
	org	3C2h
PM_BCC_RUNTIME_BUILD	label	far
	org	402h
PM_BCC_RUNTIME_COPY	label	far
S0000	ends
S0020	segment at 20h
	org	0C6h
PM_005D6	label	far
	org	10Dh
PM_0061D	label	far
	org	16Fh
PM_0067F	label	far
S0020	ends
S0150	segment at 150h
	org	5
PM_0AA35	label	far
S0150	ends
S0168	segment at 168h
	org	3
PM_0AAA3	label	far
S0168	ends
S01C0	segment at 1C0h
	org	25h
PM_0ABE5	label	far
	org	3Eh
PM_0ABFE	label	far
S01C0	ends
S01D0	segment at 1D0h
	org	20h
PM_0AC10_1D0	label	far
	org	34h
PM_0AC24	label	far
	org	39h
PM_0AC29	label	far
	org	43h
PM_0AC33	label	far
	org	48h
PM_0AC38	label	far
S01D0	ends
S01D8	segment at 1D8h
	org	20h
PM_0AC10	label	far
	org	2Ah
PM_0AC1A	label	far
S01D8	ends
S0200	segment at 200h
	org	20h
PM_0ACF0_200	label	far
	org	34h
PM_0AD04	label	far
S0200	ends
S0210	segment at 210h
	org	25h
PM_0AD15	label	far
	org	2Fh
PM_0AD1F	label	far
S0210	ends
S0218	segment at 218h
	org	25h
PM_0AD15_218	label	far
	org	2Ah
PM_0AD1A	label	far
S0218	ends
S0228	segment at 228h
	org	20h
PM_0AD30_228	label	far
S0228	ends
S0238	segment at 238h
	org	20h
PM_0ADB0	label	far
	org	52h
PM_0ADE2	label	far
S0238	ends
S0240	segment at 240h
	org	34h
PM_0ADE4	label	far
	org	3Eh
PM_0ADEE	label	far
S0240	ends
S0288	segment at 288h
	org	20h
PM_0AEC0	label	far
	org	2Ah
PM_0AECA	label	far
	org	2Fh
PM_0AECF	label	far
	org	39h
PM_0AED9	label	far
	org	3Eh
PM_0AEDE	label	far
S0288	ends
S0290	segment at 290h
	org	20h
PM_0AEE0	label	far
	org	25h
PM_0AEE5_290	label	far
S0290	ends
S0298	segment at 298h
	org	34h
PM_0AEF4	label	far
S0298	ends
S02A0	segment at 2A0h
	org	20h
PM_0B170_2A0	label	far
	org	2Fh
PM_0B17F	label	far
	org	39h
PM_0B189	label	far
	org	4Dh
PM_0B19D	label	far
	org	52h
PM_0B1A2	label	far
	org	57h
PM_0B1A7	label	far
S02A0	ends
S02C8	segment at 2C8h
	org	39h
PM_0B299	label	far
S02C8	ends
S02D0	segment at 2D0h
	org	25h
PM_0B3A5_2D0	label	far
S02D0	ends
S02D8	segment at 2D8h
	org	34h
PM_0B3B4	label	far
	org	3Eh
PM_0B3BE	label	far
	org	43h
PM_0B3C3	label	far
	org	6Bh
PM_0B3EB	label	far
	org	93h
PM_0B413	label	far
	org	0A2h
PM_0B422	label	far
	org	0B6h
PM_0B436	label	far
	org	0CFh
PM_0B44F	label	far
S02D8	ends
S0318	segment at 318h
	org	61h
PM_0B551	label	far
S0318	ends
S0320	segment at 320h
	org	2Fh
PM_0B6CF	label	far
S0320	ends
S0328	segment at 328h
	org	4Dh
PM_0B6ED	label	far
	org	52h
PM_0B6F2	label	far
	org	66h
PM_0B706	label	far
	org	75h
PM_0B715	label	far
	org	0CAh
PM_0B76A	label	far
	org	0CFh
PM_0B76F	label	far
	org	0D9h
PM_0B779	label	far
S0328	ends
S0330	segment at 330h
	org	20h
PM_0B6E0	label	far
	org	25h
PM_0B6E5	label	far
	org	2Ah
PM_0B6EA	label	far
S0330	ends
S0340	segment at 340h
	org	20h
PM_0B6F0	label	far
S0340	ends
S0348	segment at 348h
	org	2Fh
PM_0B6FF	label	far
S0348	ends
S0350	segment at 350h
	org	66h
PM_0B746	label	far
S0350	ends
S03A8	segment at 3A8h
	org	2Ah
PM_0BDAA	label	far
S03A8	ends
S03B0	segment at 3B0h
	org	25h
PM_0BE45	label	far
	org	3Eh
PM_0BE5E	label	far
S03B0	ends
S03B8	segment at 3B8h
	org	20h
PM_0BE40_3B8	label	far
	org	39h
PM_0BE59	label	far
S03B8	ends
S03E0	segment at 3E0h
	org	25h
PM_0BF85	label	far
	org	2Fh
PM_0BF8F	label	far
S03E0	ends
S0500	segment at 500h
	org	20h
PM_0C4C0	label	far
S0500	ends
S0530	segment at 530h
	org	2Ah
PM_0C58A	label	far
S0530	ends
S0540	segment at 540h
	org	2Fh
PM_0C5BF	label	far
S0540	ends

O079	segment para public 'CODE'
	assume	cs:O079
MAKE_MEMBER_POINTER_O079:	push	bp	;@33890
	mov	bp, sp	;@33891
	sub	sp, 6	;@33893
	push	si	;@33896
	push	di	;@33897
	mov	al, byte ptr ds:[64BCh]	;@33898
	mov	ah, 0	;@3389B
	or	ax, ax	;@3389D
	jne	@@2	;@3389F
@@1:	mov	ax, word ptr [bp+8]	;@338A1
	jmp	@@10	;@338A4
@@2:	mov	bx, word ptr [bp+8]	;@338A7
	mov	es, word ptr ds:[83A2h]	;@338AA
	mov	di, word ptr es:[bx+0Ah]	;@338AE
	mov	ax, word ptr es:[di+0Ah]	;@338B2
	mov	word ptr [bp-4], ax	;@338B6
	cmp	byte ptr ds:[64BCh], 0	;@338B9
	je	@@3	;@338BE
	push	word ptr [bp-4]	;@338C0
	call	far ptr PM_0ADE2	;@338C3
@@3:	cmp	byte ptr [bp+6], 0	;@338C8
	jne	@@4	;@338CC
	mov	es, word ptr ds:[83A2h]	;@338CE
	mov	bx, word ptr es:[di+8]	;@338D2
	mov	es, word ptr ds:[65B6h]	;@338D6
	cmp	word ptr es:[bx+3], 0	;@338DA
	jne	@@5	;@338DF
@@4:	jmp	@@1	;@338E1
@@5:	push	word ptr [bp-4]	;@338E3
	push	word ptr ds:[6654h]	;@338E6
	call	far ptr PM_0C5BF	;@338EA
	mov	ah, 0	;@338EF
	or	ax, ax	;@338F1
	jne	@@6	;@338F3
	mov	ax, 0B6h	;@338F5
	push	ax	;@338F8
	push	word ptr [bp-4]	;@338F9
	call	far ptr PM_0B299	;@338FC
	push	dx	;@33901
	push	ax	;@33902
	xor	ax, ax	;@33903
	xor	dx, dx	;@33905
	push	ax	;@33907
	push	dx	;@33908
	push	word ptr [bp+8]	;@33909
	call	far ptr PM_0B3BE	;@3390C
	jmp	@@10	;@33911
@@6:	mov	es, word ptr ds:[83A2h]	;@33914
	cmp	word ptr es:[di+0Eh], 0	;@33918
	jne	@@7	;@3391D
	mov	ax, 0DEh	;@3391F
	push	ax	;@33922
	push	word ptr [bp+8]	;@33923
	call	far ptr PM_0B44F	;@33926
	jmp	@@10	;@3392B
@@7:	call	far ptr PM_0B422	;@3392E
	mov	si, ax	;@33933
	mov	es, word ptr ds:[83A2h]	;@33935
	mov	word ptr es:[si], 48h	;@33939
	push	word ptr es:[di+8]	;@3393E
	mov	ax, 0Dh	;@33942
	push	ax	;@33945
	mov	al, 0	;@33946
	push	ax	;@33948
	call	far ptr PM_0AD15	;@33949
	mov	es, word ptr ds:[83A2h]	;@3394E
	mov	word ptr es:[si+8], ax	;@33952
	mov	bx, word ptr es:[si+8]	;@33956
	mov	es, word ptr ds:[65B6h]	;@3395A
	mov	byte ptr es:[bx+0Dh], 0Bh	;@3395E
	mov	es, word ptr ds:[83A2h]	;@33963
	mov	ax, word ptr [bp-4]	;@33967
	mov	word ptr es:[si+0Eh], ax	;@3396A
	mov	es, word ptr ds:[662Ch]	;@3396E
	mov	bx, word ptr [bp-4]	;@33972
	mov	bx, word ptr es:[bx]	;@33975
	mov	ax, word ptr es:[bx+4]	;@33978
	mov	word ptr [bp-6], ax	;@3397C
	mov	es, word ptr ds:[83A2h]	;@3397F
	push	word ptr es:[di+0Eh]	;@33983
	push	word ptr [bp-6]	;@33987
	call	far ptr PM_0C58A	;@3398A
	mov	es, word ptr ds:[83A2h]	;@3398F
	mov	word ptr es:[si+0Ah], ax	;@33993
	mov	bx, word ptr [bp-4]	;@33997
	mov	es, word ptr ds:[662Ch]	;@3399A
	cmp	word ptr es:[bx+15h], 0	;@3399E
	je	@@8	;@339A3
	push	word ptr [bp-6]	;@339A5
	call	far ptr PM_0ADB0	;@339A8
	mov	word ptr [bp-2], ax	;@339AD
	mov	bx, word ptr [bp-2]	;@339B0
	mov	es, word ptr ds:[7AC0h]	;@339B3
	mov	ax, word ptr es:[bx+6]	;@339B7
	mov	es, word ptr ds:[83A2h]	;@339BB
	mov	word ptr es:[si+0Ch], ax	;@339BF
	jmp	short @@9	;@339C3
@@8:	mov	es, word ptr ds:[83A2h]	;@339C5
	mov	word ptr es:[si+0Ch], 0	;@339C9
@@9:	mov	es, word ptr ds:[83A2h]	;@339CF
	or	byte ptr es:[si+6], 1	;@339D3
	push	word ptr [bp+8]	;@339D8
	call	far ptr PM_0B3EB	;@339DB
	push	di	;@339E0
	call	far ptr PM_0B3EB	;@339E1
	mov	ax, si	;@339E6
@@10:	pop	di	;@339E8
	pop	si	;@339E9
	mov	sp, bp	;@339EA
	pop	bp	;@339EC
	retf	4	;@339ED
MAKE_INITIALIZED_TEMP_O079:	push	bp	;@339F0
	mov	bp, sp	;@339F1
	dec	sp	;@339F3
	dec	sp	;@339F4
	push	si	;@339F5
	push	di	;@339F6
	mov	si, word ptr [bp+6]	;@339F7
	mov	es, word ptr ds:[83A2h]	;@339FA
	push	word ptr es:[si+8]	;@339FE
	mov	al, 1	;@33A02
	push	ax	;@33A04
	call	far ptr PM_0B3B4	;@33A05
	mov	word ptr [bp-2], ax	;@33A0A
	cmp	byte ptr ds:[65CAh], 0	;@33A0D
	jne	@@1	;@33A12
	mov	ax, word ptr ds:[65B4h]	;@33A14
	cmp	ax, word ptr ds:[65DCh]	;@33A17
	jne	@@2	;@33A1B
@@1:	push	ds	;@33A1D
	mov	ax, 6162h	;@33A1E
	push	ax	;@33A21
	mov	ax, 6	;@33A22
	push	ax	;@33A25
	call	far ptr PM_0BF85	;@33A26
	mov	di, ax	;@33A2B
	mov	es, word ptr ds:[6162h]	;@33A2D
	mov	ax, word ptr ds:[6374h]	;@33A31
	mov	word ptr es:[di], ax	;@33A34
	mov	word ptr ds:[6374h], di	;@33A37
	mov	ax, word ptr [bp-2]	;@33A3B
	mov	word ptr es:[di+2], ax	;@33A3E
	push	si	;@33A42
	xor	ax, ax	;@33A43
	push	ax	;@33A45
	call	far ptr PM_0B436	;@33A46
	mov	si, ax	;@33A4B
	push	si	;@33A4D
	call	far ptr PM_0B6CF	;@33A4E
	mov	es, word ptr ds:[6162h]	;@33A53
	mov	word ptr es:[di+4], ax	;@33A57
@@2:	push	si	;@33A5B
	call	far ptr PM_0B3C3	;@33A5C
	push	word ptr [bp-2]	;@33A61
	call	far ptr PM_0B413	;@33A64
	push	ax	;@33A69
	xor	ax, ax	;@33A6A
	push	ax	;@33A6C
	push	ax	;@33A6D
	call	far ptr PM_0AC1A	;@33A6E
	pop	di	;@33A73
	pop	si	;@33A74
	mov	sp, bp	;@33A75
	pop	bp	;@33A77
	retf	2	;@33A78
O079	ends

G33A7B	segment byte public 'CODE'
	db	0E1h, 1, 0D7h, 1, 0CFh, 1, 0C1h, 1, 0B9h, 1, 99h, 1, 78h, 1, 54h	;@33A7B
	db	1, 4Eh, 1, 1Bh, 1, 0FDh, 0, 0BCh, 0, 0A1h, 0, 99h, 0, 7Fh, 0, 6Fh
	db	0, 5Dh, 0, 36h, 0, 0
G33A7B	ends

O080	segment para public 'CODE'
	assume	cs:O080
EVAL_CONSTANT_CONDITION_O080:	push	bp	;@33AA0
	mov	bp, sp	;@33AA1
	sub	sp, 16h	;@33AA3
	push	si	;@33AA6
	mov	al, byte ptr ds:[6156h]	;@33AA7
	mov	byte ptr [bp-1], al	;@33AAA
	mov	byte ptr ds:[79ECh], 1	;@33AAD
	call	far ptr PM_0B746	;@33AB2
	lea	ax, [bp-16h]	;@33AB7
	push	ss	;@33ABA
	push	ax	;@33ABB
	mov	ax, 659Eh	;@33ABC
	push	ds	;@33ABF
	push	ax	;@33AC0
	mov	cx, 13h	;@33AC1
	call	far ptr PM_BCC_RUNTIME_COPY	;@33AC4
	mov	ax, 659Eh	;@33AC9
	push	ds	;@33ACC
	push	ax	;@33ACD
	mov	ax, 847Ch	;@33ACE
	push	ds	;@33AD1
	push	ax	;@33AD2
	mov	cx, 13h	;@33AD3
	call	far ptr PM_BCC_RUNTIME_COPY	;@33AD6
	mov	byte ptr ds:[6156h], 0	;@33ADB
	mov	ax, word ptr ds:[659Eh]	;@33AE0
	mov	word ptr ds:[60DEh], ax	;@33AE3
	mov	word ptr ds:[847Ch], 82h	;@33AE6
	mov	ax, 0Ah	;@33AEC
	push	ax	;@33AEF
	call	far ptr PM_0B3A5_2D0	;@33AF0
	push	ax	;@33AF5
	push	word ptr ds:[64B8h]	;@33AF6
	call	far ptr PM_0AC10	;@33AFA
	push	ax	;@33AFF
	mov	al, 0	;@33B00
	push	ax	;@33B02
	call	far ptr PM_0B551	;@33B03
	mov	si, ax	;@33B08
	mov	byte ptr ds:[79ECh], 0	;@33B0A
	mov	ax, 659Eh	;@33B0F
	push	ds	;@33B12
	push	ax	;@33B13
	lea	ax, [bp-16h]	;@33B14
	push	ss	;@33B17
	push	ax	;@33B18
	mov	cx, 13h	;@33B19
	call	far ptr PM_BCC_RUNTIME_COPY	;@33B1C
	mov	ax, word ptr ds:[659Eh]	;@33B21
	mov	word ptr ds:[60DEh], ax	;@33B24
	mov	al, byte ptr [bp-1]	;@33B27
	mov	byte ptr ds:[6156h], al	;@33B2A
	mov	es, word ptr ds:[83A2h]	;@33B2D
	cmp	word ptr es:[si], 2	;@33B31
	jne	@@1	;@33B35
	mov	ax, word ptr es:[si+0Ch]	;@33B37
	mov	dx, word ptr es:[si+0Ah]	;@33B3B
	mov	word ptr ds:[8487h], ax	;@33B3F
	mov	word ptr ds:[8485h], dx	;@33B42
	push	si	;@33B46
	call	far ptr PM_0B3C3	;@33B47
	mov	ax, 1	;@33B4C
	jmp	short @@2	;@33B4F
@@1:	mov	ax, 0F1h	;@33B51
	push	ax	;@33B54
	call	far ptr PM_0061D	;@33B55
	pop	cx	;@33B5A
	push	si	;@33B5B
	call	far ptr PM_0B3C3	;@33B5C
	xor	ax, ax	;@33B61
@@2:	pop	si	;@33B63
	mov	sp, bp	;@33B64
	pop	bp	;@33B66
	retf	;@33B67
FIND_NAMED_FUNCTION_PREPARED_O080:	push	bp	;@33B68
	mov	bp, sp	;@33B69
	push	si	;@33B6B
	push	ds	;@33B6C
	mov	ax, 79BAh	;@33B6D
	push	ax	;@33B70
	xor	ax, ax	;@33B71
	push	ax	;@33B73
	call	far ptr PM_0B6F0	;@33B74
	push	ax	;@33B79
	call	far ptr PM_0B76A	;@33B7A
	mov	si, ax	;@33B7F
	or	si, si	;@33B81
	jne	@@1	;@33B83
	mov	ax, 5Ah	;@33B85
	push	ax	;@33B88
	push	ds	;@33B89
	mov	ax, 79BAh	;@33B8A
	push	ax	;@33B8D
	call	far ptr PM_0B6FF	;@33B8E
	mov	ax, 0FFFFh	;@33B93
	jmp	short @@4	;@33B96
@@1:	mov	es, word ptr ds:[662Ch]	;@33B98
	mov	bx, word ptr es:[si+4]	;@33B9C
	mov	es, word ptr ds:[65B6h]	;@33BA0
	cmp	word ptr es:[bx], 12h	;@33BA4
	jne	@@3	;@33BA8
	cmp	word ptr [bp+6], 0	;@33BAA
	jne	@@2	;@33BAE
	mov	es, word ptr ds:[662Ch]	;@33BB0
	mov	bx, word ptr es:[si+4]	;@33BB4
	mov	es, word ptr ds:[65B6h]	;@33BB8
	cmp	word ptr es:[bx+9], 0	;@33BBC
	jne	@@3	;@33BC1
@@2:	push	si	;@33BC3
	call	far ptr PM_0B706	;@33BC4
	jmp	short @@4	;@33BC9
@@3:	xor	ax, ax	;@33BCB
@@4:	pop	si	;@33BCD
	pop	bp	;@33BCE
	retf	2	;@33BCF
O080	ends

G33BD2	segment byte public 'CODE'
	db	27h, 1, 0F1h, 0, 0DDh, 0, 0D7h, 0, 0BFh, 0, 0B8h, 0, 0AAh, 0, 7Fh	;@33BD2
	db	0, 66h, 0, 5Dh, 0, 53h, 0, 39h, 0, 27h, 0, 15h, 0, 0, 0
G33BD2	ends

O081	segment para public 'CODE'
	assume	cs:O081
APPEND_NAME_BYTE:	inc	bp	;@33BF0
	push	bp	;@33BF1
	mov	bp, sp	;@33BF2
	les	bx, dword ptr [bp+4]	;@33BF4
	cmp	word ptr es:[bx], 1FFh	;@33BF7
	jae	@@1	;@33BFC
	mov	ax, word ptr es:[bx]	;@33BFE
	inc	word ptr es:[bx]	;@33C01
	add	bx, ax	;@33C04
	mov	al, byte ptr [bp+8]	;@33C06
	mov	byte ptr es:[bx+2], al	;@33C09
@@1:	pop	bp	;@33C0D
	dec	bp	;@33C0E
	ret	6	;@33C0F
APPEND_NAME_TEXT:	inc	bp	;@33C12
	push	bp	;@33C13
	mov	bp, sp	;@33C14
	dec	sp	;@33C16
	dec	sp	;@33C17
	jmp	short @@2	;@33C18
@@1:	mov	al, byte ptr [bp-1]	;@33C1A
	push	ax	;@33C1D
	push	word ptr [bp+6]	;@33C1E
	push	word ptr [bp+4]	;@33C21
	call	APPEND_NAME_BYTE	;@33C24
@@2:	les	bx, dword ptr [bp+8]	;@33C27
	inc	word ptr [bp+8]	;@33C2A
	mov	al, byte ptr es:[bx]	;@33C2D
	mov	byte ptr [bp-1], al	;@33C30
	or	al, al	;@33C33
	jne	@@1	;@33C35
	mov	sp, bp	;@33C37
	pop	bp	;@33C39
	dec	bp	;@33C3A
	ret	8	;@33C3B
REPORT_DIAGNOSTIC_AT_O081:	push	bp	;@33C3E
	mov	bp, sp	;@33C3F
	sub	sp, 6	;@33C41
	push	si	;@33C44
	mov	si, word ptr [bp+12h]	;@33C45
	mov	ax, word ptr ds:[68DAh]	;@33C48
	mov	word ptr [bp-2], ax	;@33C4B
	mov	ax, word ptr ds:[68DEh]	;@33C4E
	mov	dx, word ptr ds:[68DCh]	;@33C51
	mov	word ptr [bp-4], ax	;@33C55
	mov	word ptr [bp-6], dx	;@33C58
	cmp	si, 14Dh	;@33C5B
	jge	@@1	;@33C5F
	mov	byte ptr ds:[65CAh], 0	;@33C61
@@1:	mov	al, byte ptr ds:[6694h]	;@33C66
	mov	ah, 0	;@33C69
	or	ax, ax	;@33C6B
	je	@@2	;@33C6D
	cmp	si, 0Ah	;@33C6F
	jl	@@2	;@33C72
	jmp	@@11	;@33C74
@@2:	mov	ax, word ptr [bp+8]	;@33C77
	mov	word ptr ds:[68DAh], ax	;@33C7A
	cmp	word ptr ds:[60F8h], 0	;@33C7D
	je	@@5	;@33C82
	mov	al, byte ptr ds:[6142h]	;@33C84
	mov	ah, 0	;@33C87
	or	ax, ax	;@33C89
	jne	@@5	;@33C8B
	cmp	byte ptr ds:[64BCh], 0	;@33C8D
	je	@@3	;@33C92
	push	word ptr ds:[60F8h]	;@33C94
	call	far ptr PM_0B299	;@33C98
	jmp	short @@4	;@33C9D
@@3:	push	word ptr ds:[60F8h]	;@33C9F
	nop	;@33CA3
	push	cs	;@33CA4
	call	SYMBOL_NAME_TEXT_O081	;@33CA5
@@4:	mov	word ptr ds:[68DEh], dx	;@33CA8
	mov	word ptr ds:[68DCh], ax	;@33CAC
	jmp	short @@6	;@33CAF
@@5:	mov	word ptr ds:[68DEh], 0	;@33CB1
	mov	word ptr ds:[68DCh], 0	;@33CB7
@@6:	cmp	si, 0Ah	;@33CBD
	jge	@@7	;@33CC0
	push	word ptr [bp+0Ch]	;@33CC2
	push	word ptr [bp+0Ah]	;@33CC5
	push	word ptr [bp+10h]	;@33CC8
	push	word ptr [bp+0Eh]	;@33CCB
	push	si	;@33CCE
	call	far ptr PM_005D6	;@33CCF
	jmp	short @@9	;@33CD4
@@7:	cmp	si, 14Dh	;@33CD6
	jge	@@8	;@33CDA
	push	word ptr [bp+0Ch]	;@33CDC
	push	word ptr [bp+0Ah]	;@33CDF
	push	word ptr [bp+10h]	;@33CE2
	push	word ptr [bp+0Eh]	;@33CE5
	push	si	;@33CE8
	call	far ptr PM_0061D	;@33CE9
	jmp	short @@9	;@33CEE
@@8:	cmp	word ptr ds:[60E6h], 0	;@33CF0
	jne	@@10	;@33CF5
	push	word ptr [bp+0Ch]	;@33CF7
	push	word ptr [bp+0Ah]	;@33CFA
	push	word ptr [bp+10h]	;@33CFD
	push	word ptr [bp+0Eh]	;@33D00
	push	si	;@33D03
	call	far ptr PM_0067F	;@33D04
@@9:	add	sp, 0Ah	;@33D09
@@10:	mov	ax, word ptr [bp-2]	;@33D0C
	mov	word ptr ds:[68DAh], ax	;@33D0F
	mov	ax, word ptr [bp-4]	;@33D12
	mov	dx, word ptr [bp-6]	;@33D15
	mov	word ptr ds:[68DEh], ax	;@33D18
	mov	word ptr ds:[68DCh], dx	;@33D1B
@@11:	mov	word ptr ds:[616Ah], 0	;@33D1F
	pop	si	;@33D25
	mov	sp, bp	;@33D26
	pop	bp	;@33D28
	retf	0Eh	;@33D29
REPORT_DIAGNOSTIC_O081:	push	bp	;@33D2C
	mov	bp, sp	;@33D2D
	push	word ptr [bp+0Eh]	;@33D2F
	push	word ptr [bp+0Ch]	;@33D32
	push	word ptr [bp+0Ah]	;@33D35
	push	word ptr [bp+8]	;@33D38
	push	word ptr [bp+6]	;@33D3B
	push	word ptr ds:[65A3h]	;@33D3E
	push	word ptr ds:[65A5h]	;@33D42
	push	cs	;@33D46
	call	REPORT_DIAGNOSTIC_AT_O081	;@33D47
	pop	bp	;@33D4A
	retf	0Ah	;@33D4B
REPORT_DIAGNOSTIC_LINE_O081:	push	bp	;@33D4E
	mov	bp, sp	;@33D4F
	push	word ptr [bp+0Eh]	;@33D51
	push	word ptr [bp+0Ch]	;@33D54
	push	word ptr [bp+0Ah]	;@33D57
	push	word ptr [bp+8]	;@33D5A
	push	word ptr [bp+6]	;@33D5D
	push	word ptr ds:[65A3h]	;@33D60
	xor	ax, ax	;@33D64
	push	ax	;@33D66
	push	cs	;@33D67
	call	REPORT_DIAGNOSTIC_AT_O081	;@33D68
	pop	bp	;@33D6B
	retf	0Ah	;@33D6C
REPORT_NAME_DIAGNOSTIC_O081:	push	bp	;@33D6F
	mov	bp, sp	;@33D70
	push	word ptr [bp+8]	;@33D72
	push	word ptr [bp+6]	;@33D75
	nop	;@33D78
	push	cs	;@33D79
	call	NAME_TEXT_COPY_O081	;@33D7A
	push	dx	;@33D7D
	push	ax	;@33D7E
	xor	ax, ax	;@33D7F
	xor	dx, dx	;@33D81
	push	ax	;@33D83
	push	dx	;@33D84
	push	word ptr ds:[65A3h]	;@33D85
	push	word ptr ds:[65A5h]	;@33D89
	push	cs	;@33D8D
	call	REPORT_DIAGNOSTIC_AT_O081	;@33D8E
	pop	bp	;@33D91
	retf	4	;@33D92
REPORT_TOKEN_DIAGNOSTIC_O081:	push	bp	;@33D95
	mov	bp, sp	;@33D96
	push	word ptr [bp+6]	;@33D98
	les	bx, dword ptr [bp+8]	;@33D9B
	cmp	word ptr es:[bx], 31h	;@33D9E
	jne	@@1	;@33DA2
	mov	ax, word ptr es:[bx+9]	;@33DA4
	jmp	short @@2	;@33DA8
@@1:	les	bx, dword ptr [bp+8]	;@33DAA
	mov	bx, word ptr es:[bx]	;@33DAD
	shl	bx, 1	;@33DB0
	mov	ax, word ptr [bx+639Eh]	;@33DB2
@@2:	push	ax	;@33DB6
	nop	;@33DB7
	push	cs	;@33DB8
	call	NAME_TEXT_COPY_O081	;@33DB9
	push	dx	;@33DBC
	push	ax	;@33DBD
	xor	ax, ax	;@33DBE
	xor	dx, dx	;@33DC0
	push	ax	;@33DC2
	push	dx	;@33DC3
	les	bx, dword ptr [bp+8]	;@33DC4
	push	word ptr es:[bx+5]	;@33DC7
	push	word ptr es:[bx+7]	;@33DCB
	push	cs	;@33DCF
	call	REPORT_DIAGNOSTIC_AT_O081	;@33DD0
	pop	bp	;@33DD3
	retf	6	;@33DD4
REPORT_CURRENT_TOKEN_O081:	push	bp	;@33DD7
	mov	bp, sp	;@33DD8
	push	ds	;@33DDA
	mov	ax, 659Eh	;@33DDB
	push	ax	;@33DDE
	push	word ptr [bp+6]	;@33DDF
	push	cs	;@33DE2
	call	REPORT_TOKEN_DIAGNOSTIC_O081	;@33DE3
	pop	bp	;@33DE6
	retf	2	;@33DE7
SKIP_TO_SYNC_TOKEN_O081:	push	bp	;@33DEA
	mov	bp, sp	;@33DEB
	jmp	short @@2	;@33DED
@@1:	call	far ptr PM_0B6E5	;@33DEF
@@2:	mov	bx, word ptr ds:[60DEh]	;@33DF4
	shl	bx, 1	;@33DF8
	test	word ptr [bx+7D3h], 200h	;@33DFA
	jne	@@3	;@33E00
	mov	ax, word ptr ds:[60DEh]	;@33E02
	cmp	ax, word ptr [bp+6]	;@33E05
	jne	@@1	;@33E08
@@3:	pop	bp	;@33E0A
	retf	2	;@33E0B
SKIP_BRACE_GROUP_O081:	push	bp	;@33E0E
	mov	bp, sp	;@33E0F
	push	si	;@33E11
	xor	si, si	;@33E12
	mov	byte ptr ds:[6694h], 1	;@33E14
	jmp	short @@2	;@33E19
@@1:	call	far ptr PM_0B6E5	;@33E1B
@@2:	mov	bx, word ptr ds:[60DEh]	;@33E20
	shl	bx, 1	;@33E24
	test	word ptr [bx+7D3h], 1000h	;@33E26
	jne	@@1	;@33E2C
	cmp	word ptr ds:[60DEh], 5	;@33E2E
	jne	@@6	;@33E33
@@3:	cmp	word ptr ds:[60DEh], 5	;@33E35
	jne	@@4	;@33E3A
	inc	si	;@33E3C
@@4:	cmp	word ptr ds:[60DEh], 6	;@33E3D
	jne	@@5	;@33E42
	dec	si	;@33E44
@@5:	call	far ptr PM_0B6E5	;@33E45
	or	si, si	;@33E4A
	je	@@6	;@33E4C
	cmp	word ptr ds:[60DEh], 0	;@33E4E
	jne	@@3	;@33E53
@@6:	pop	si	;@33E55
	pop	bp	;@33E56
	retf	;@33E57
NAME_TEXT_COPY_O081:	push	bp	;@33E58
	mov	bp, sp	;@33E59
	sub	sp, 8	;@33E5B
	push	si	;@33E5E
	mov	si, word ptr [bp+6]	;@33E5F
	or	si, si	;@33E62
	jne	@@1	;@33E64
	mov	dx, ds	;@33E66
	mov	ax, 0FF4h	;@33E68
	jmp	short @@2	;@33E6B
@@1:	mov	ax, word ptr ds:[616Ah]	;@33E6D
	add	ax, 616Ch	;@33E70
	mov	word ptr [bp-2], ds	;@33E73
	mov	word ptr [bp-4], ax	;@33E76
	mov	es, word ptr ds:[7A4Eh]	;@33E79
	mov	bx, word ptr es:[si+4]	;@33E7D
	mov	ax, word ptr [bx]	;@33E81
	mov	dx, word ptr es:[si+2]	;@33E83
	mov	word ptr [bp-6], ax	;@33E87
	mov	word ptr [bp-8], dx	;@33E8A
	push	word ptr [bp-6]	;@33E8D
	push	word ptr [bp-8]	;@33E90
	push	ds	;@33E93
	mov	ax, 616Ah	;@33E94
	push	ax	;@33E97
	call	APPEND_NAME_TEXT	;@33E98
	mov	al, 0	;@33E9B
	push	ax	;@33E9D
	push	ds	;@33E9E
	mov	ax, 616Ah	;@33E9F
	push	ax	;@33EA2
	call	APPEND_NAME_BYTE	;@33EA3
	mov	dx, word ptr [bp-2]	;@33EA6
	mov	ax, word ptr [bp-4]	;@33EA9
@@2:	pop	si	;@33EAC
	mov	sp, bp	;@33EAD
	pop	bp	;@33EAF
	retf	2	;@33EB0
SYMBOL_NAME_TEXT_O081:	push	bp	;@33EB3
	mov	bp, sp	;@33EB4
	push	si	;@33EB6
	mov	si, word ptr [bp+6]	;@33EB7
	mov	es, word ptr ds:[662Ch]	;@33EBA
	cmp	word ptr es:[si+2], 0	;@33EBE
	jne	@@1	;@33EC3
	mov	dx, ds	;@33EC5
	mov	ax, 0FF4h	;@33EC7
	jmp	short @@2	;@33ECA
@@1:	mov	es, word ptr ds:[662Ch]	;@33ECC
	push	word ptr es:[si+2]	;@33ED0
	push	cs	;@33ED4
	call	NAME_TEXT_COPY_O081	;@33ED5
@@2:	pop	si	;@33ED8
	pop	bp	;@33ED9
	retf	2	;@33EDA
MEMBER_NAME_TEXT_O081:	push	bp	;@33EDD
	mov	bp, sp	;@33EDE
	push	si	;@33EE0
	mov	si, word ptr [bp+6]	;@33EE1
	mov	es, word ptr ds:[7AC0h]	;@33EE4
	cmp	word ptr es:[si+2], 0	;@33EE8
	jne	@@1	;@33EED
	mov	dx, ds	;@33EEF
	mov	ax, 0FF4h	;@33EF1
	jmp	short @@2	;@33EF4
@@1:	mov	es, word ptr ds:[7AC0h]	;@33EF6
	push	word ptr es:[si+2]	;@33EFA
	push	cs	;@33EFE
	call	NAME_TEXT_COPY_O081	;@33EFF
@@2:	pop	si	;@33F02
	pop	bp	;@33F03
	retf	2	;@33F04
O081	ends

G33F07	segment byte public 'CODE'
	db	58h, 2, 2Eh, 2, 2, 2, 17h, 1, 0FCh, 0, 0E2h, 0, 0ABh, 0, 0, 0	;@33F07
	db	0, 0, 0, 0, 0, 0, 0, 0, 0
G33F07	ends

O082	segment para public 'CODE'
	assume	cs:O082
RECORD_INLINE_BODY_O082:	push	bp	;@33F20
	mov	bp, sp	;@33F21
	sub	sp, 6	;@33F23
	push	si	;@33F26
	push	di	;@33F27
	mov	si, word ptr [bp+6]	;@33F28
	mov	byte ptr [bp-6], 0	;@33F2B
	mov	byte ptr [bp-5], 0	;@33F2F
	or	si, si	;@33F33
	je	@@5	;@33F35
	mov	es, word ptr ds:[662Ch]	;@33F37
	mov	al, byte ptr es:[si+0Ch]	;@33F3B
	and	al, 0FCh	;@33F3F
	or	al, 1	;@33F41
	mov	byte ptr es:[si+0Ch], al	;@33F43
	mov	ax, word ptr ds:[6396h]	;@33F47
	mov	word ptr es:[si+0Dh], ax	;@33F4A
	or	byte ptr es:[si+6], 3	;@33F4E
	mov	al, byte ptr es:[si+7]	;@33F53
	and	al, 7	;@33F57
	or	al, 18h	;@33F59
	mov	byte ptr es:[si+7], al	;@33F5B
	db	26h, 81h, 4Ch, 0Ah, 4, 0	; or word ptr es:[si+0Ah], 4	;@33F5F
	db	26h, 8Bh, 5Ch, 4	; mov bx, word ptr es:[si+4]	;@33F65
	mov	es, word ptr ds:[65B6h]	;@33F69
	test	byte ptr es:[bx+0Ch], 4	;@33F6D
	jne	@@5	;@33F72
	mov	word ptr [bp-2], 0	;@33F74
	mov	es, word ptr ds:[662Ch]	;@33F79
	mov	bx, word ptr es:[si+4]	;@33F7D
	mov	es, word ptr ds:[65B6h]	;@33F81
	mov	ax, word ptr es:[bx+9]	;@33F85
	jmp	short @@2	;@33F89
@@1:	inc	word ptr [bp-2]	;@33F8B
	mov	es, word ptr ds:[6644h]	;@33F8E
	mov	bx, word ptr [bp-4]	;@33F92
	mov	ax, word ptr es:[bx]	;@33F95
@@2:	mov	word ptr [bp-4], ax	;@33F98
	cmp	word ptr [bp-4], 0	;@33F9B
	jne	@@1	;@33F9F
	cmp	word ptr [bp-2], 10h	;@33FA1
	jg	@@3	;@33FA5
	mov	ax, 1	;@33FA7
	jmp	short @@4	;@33FAA
@@3:	xor	ax, ax	;@33FAC
@@4:	mov	byte ptr [bp-5], al	;@33FAE
@@5:	mov	ax, word ptr ds:[639Ch]	;@33FB1
	mov	word ptr ds:[6384h], ax	;@33FB4
	push	word ptr ds:[639Ch]	;@33FB7
	push	word ptr ds:[6396h]	;@33FBB
	call	far ptr PM_0B1A7	;@33FBF
	push	word ptr ds:[639Ch]	;@33FC4
	push	ds	;@33FC8
	mov	ax, 659Eh	;@33FC9
	push	ax	;@33FCC
	call	far ptr PM_0B19D	;@33FCD
	mov	byte ptr ds:[6156h], 1	;@33FD2
	cmp	word ptr ds:[60DEh], 21h	;@33FD7
	jne	@@7	;@33FDC
	jmp	short @@6	;@33FDE
@@6:	call	far ptr PM_0B6E5	;@33FE0
	mov	bx, word ptr ds:[60DEh]	;@33FE5
	shl	bx, 1	;@33FE9
	test	word ptr [bx+7D3h], 800h	;@33FEB
	jne	@@6	;@33FF1
	cmp	word ptr ds:[60DEh], 8	;@33FF3
	je	@@6	;@33FF8
@@7:	cmp	word ptr ds:[60DEh], 5	;@33FFA
	je	@@8	;@33FFF
	jmp	@@17	;@34001
@@8:	xor	di, di	;@34004
@@9:	cmp	word ptr ds:[60DEh], 0	;@34006
	jne	@@10	;@3400B
	mov	ax, 1Dh	;@3400D
	push	ax	;@34010
	call	far ptr PM_0AED9	;@34011
	jmp	short @@17	;@34016
@@10:	cmp	word ptr ds:[60DEh], 5	;@34018
	jne	@@11	;@3401D
	inc	di	;@3401F
	jmp	short @@16	;@34020
@@11:	cmp	word ptr ds:[60DEh], 6	;@34022
	jne	@@12	;@34027
	dec	di	;@34029
	jne	@@16	;@3402A
	jmp	short @@17	;@3402C
@@12:	mov	bx, word ptr ds:[60DEh]	;@3402E
	shl	bx, 1	;@34032
	test	word ptr [bx+7D3h], 80h	;@34034
	je	@@16	;@3403A
	cmp	word ptr ds:[60DEh], 57h	;@3403C
	jne	@@14	;@34041
	mov	al, byte ptr [bp-6]	;@34043
	mov	ah, 0	;@34046
	or	ax, ax	;@34048
	jne	@@13	;@3404A
	mov	ax, 0D6h	;@3404C
	push	ax	;@3404F
	call	far ptr PM_0AED9	;@34050
	mov	byte ptr [bp-6], 1	;@34055
@@13:	call	far ptr PM_0BDAA	;@34059
	jmp	short @@15	;@3405E
@@14:	mov	ax, 159h	;@34060
	push	ax	;@34063
	mov	bx, word ptr ds:[60DEh]	;@34064
	shl	bx, 1	;@34068
	push	word ptr [bx+639Eh]	;@3406A
	call	far ptr PM_0AECA	;@3406E
	push	dx	;@34073
	push	ax	;@34074
	xor	ax, ax	;@34075
	xor	dx, dx	;@34077
	push	ax	;@34079
	push	dx	;@3407A
	call	far ptr PM_0AEDE	;@3407B
@@15:	mov	byte ptr [bp-5], 0	;@34080
@@16:	call	far ptr PM_0B6E5	;@34084
	jmp	@@9	;@34089
@@17:	or	si, si	;@3408C
	je	@@18	;@3408E
	mov	al, byte ptr [bp-5]	;@34090
	mov	ah, 0	;@34093
	or	ax, ax	;@34095
	jne	@@18	;@34097
	mov	es, word ptr ds:[662Ch]	;@34099
	db	26h, 81h, 64h, 0Ah, 0FBh, 0FFh	; and word ptr es:[si+0Ah], 0FFFBh	;@3409D
@@18:	db	0FFh, 36h, 9Ch, 63h	; push word ptr ds:[639Ch]	;@340A3
	push	ds	;@340A7
	mov	ax, 659Eh	;@340A8
	push	ax	;@340AB
	call	far ptr PM_0B19D	;@340AC
	push	word ptr ds:[639Ch]	;@340B1
	call	far ptr PM_0B189	;@340B5
	push	word ptr ds:[639Ch]	;@340BA
	call	far ptr PM_0B1A2	;@340BE
	mov	word ptr ds:[6396h], ax	;@340C3
	cmp	word ptr ds:[60DEh], 6	;@340C6
	jne	@@19	;@340CB
	call	far ptr PM_0B6E5	;@340CD
@@19:	pop	di	;@340D2
	pop	si	;@340D3
	mov	sp, bp	;@340D4
	pop	bp	;@340D6
	retf	2	;@340D7
COMPILE_INLINE_BODY_O082:	push	bp	;@340DA
	mov	bp, sp	;@340DB
	sub	sp, 88h	;@340DD
	push	si	;@340E1
	mov	si, word ptr [bp+8]	;@340E2
	lea	ax, [bp-24h]	;@340E5
	push	ss	;@340E8
	push	ax	;@340E9
	mov	ax, 659Eh	;@340EA
	push	ds	;@340ED
	push	ax	;@340EE
	mov	cx, 13h	;@340EF
	call	far ptr PM_BCC_RUNTIME_COPY	;@340F2
	lea	ax, [bp-38h]	;@340F7
	push	ss	;@340FA
	push	ax	;@340FB
	mov	ax, 847Ch	;@340FC
	push	ds	;@340FF
	push	ax	;@34100
	mov	cx, 13h	;@34101
	call	far ptr PM_BCC_RUNTIME_COPY	;@34104
	mov	ax, word ptr ds:[68E0h]	;@34109
	mov	word ptr [bp-4], ax	;@3410C
	mov	ax, word ptr ds:[68DEh]	;@3410F
	mov	dx, word ptr ds:[68DCh]	;@34112
	mov	word ptr [bp-6], ax	;@34116
	mov	word ptr [bp-8], dx	;@34119
	mov	es, word ptr ds:[662Ch]	;@3411C
	mov	al, byte ptr es:[si+6]	;@34120
	mov	ah, 0	;@34124
	mov	word ptr [bp-0Ah], ax	;@34126
	mov	al, byte ptr ds:[65CAh]	;@34129
	mov	byte ptr [bp-0Bh], al	;@3412C
	mov	al, byte ptr ds:[60DCh]	;@3412F
	mov	byte ptr [bp-0Ch], al	;@34132
	mov	ax, word ptr ds:[60C8h]	;@34135
	mov	word ptr [bp-0Eh], ax	;@34138
	mov	al, byte ptr ds:[6376h]	;@3413B
	mov	byte ptr [bp-0Fh], al	;@3413E
	cmp	byte ptr [bp-0Ch], 0	;@34141
	je	@@1	;@34145
	lea	ax, [bp-88h]	;@34147
	push	ss	;@3414B
	push	ax	;@3414C
	mov	ax, 60F8h	;@3414D
	push	ds	;@34150
	push	ax	;@34151
	mov	cx, 50h	;@34152
	call	far ptr PM_BCC_RUNTIME_COPY	;@34155
@@1:	mov	es, word ptr ds:[662Ch]	;@3415A
	and	byte ptr es:[si+6], 0FCh	;@3415E
	xor	ax, ax	;@34163
	push	ax	;@34165
	push	si	;@34166
	call	far ptr PM_0B76F	;@34167
	mov	word ptr ds:[64CAh], ax	;@3416C
	mov	bx, word ptr ds:[60C8h]	;@3416F
	shl	bx, 1	;@34173
	mov	ax, word ptr ds:[65FAh]	;@34175
	mov	word ptr [bx+614Ch], ax	;@34178
	inc	word ptr ds:[60C8h]	;@3417C
	push	word ptr ds:[65FAh]	;@34180
	push	word ptr ds:[639Ch]	;@34184
	call	far ptr PM_0B17F	;@34188
	push	word ptr ds:[65FAh]	;@3418D
	mov	es, word ptr ds:[662Ch]	;@34191
	push	word ptr es:[si+0Dh]	;@34195
	call	far ptr PM_0B1A7	;@34199
	push	word ptr ds:[65FAh]	;@3419E
	push	ds	;@341A2
	mov	ax, 659Eh	;@341A3
	push	ax	;@341A6
	call	far ptr PM_0B170_2A0	;@341A7
	mov	ax, word ptr ds:[659Eh]	;@341AC
	mov	word ptr ds:[60DEh], ax	;@341AF
	push	word ptr ds:[65FAh]	;@341B2
	push	ds	;@341B6
	mov	ax, 847Ch	;@341B7
	push	ax	;@341BA
	call	far ptr PM_0B170_2A0	;@341BB
	mov	al, byte ptr [bp+6]	;@341C0
	mov	byte ptr ds:[65CAh], al	;@341C3
	cmp	byte ptr ds:[6376h], 0	;@341C6
	je	@@2	;@341CB
	cmp	byte ptr [bp+6], 0	;@341CD
	je	@@2	;@341D1
	mov	ax, 1	;@341D3
	jmp	short @@3	;@341D6
@@2:	xor	ax, ax	;@341D8
@@3:	mov	byte ptr ds:[6376h], al	;@341DA
	mov	ax, word ptr ds:[65A3h]	;@341DD
	mov	word ptr ds:[613Eh], ax	;@341E0
	mov	ax, word ptr ds:[65A1h]	;@341E3
	mov	word ptr ds:[6140h], ax	;@341E6
	mov	word ptr ds:[613Ch], 0	;@341E9
	mov	word ptr ds:[613Ah], 0	;@341EF
	mov	es, word ptr ds:[662Ch]	;@341F5
	test	byte ptr es:[si+6], 10h	;@341F9
	je	@@4	;@341FE
	mov	bx, word ptr es:[si]	;@34200
	mov	ax, word ptr es:[bx+4]	;@34203
	jmp	short @@5	;@34207
@@4:	xor	ax, ax	;@34209
@@5:	mov	word ptr [bp-2], ax	;@3420B
	mov	es, word ptr ds:[662Ch]	;@3420E
	push	word ptr es:[si+4]	;@34212
	push	word ptr [bp-2]	;@34216
	push	word ptr es:[si+2]	;@34219
	push	word ptr es:[si+0Fh]	;@3421D
	mov	ax, 35h	;@34221
	push	ax	;@34224
	mov	al, 0	;@34225
	push	ax	;@34227
	mov	al, 1	;@34228
	push	ax	;@3422A
	call	far ptr PM_0AEF4	;@3422B
	mov	ax, word ptr [bp-0Eh]	;@34230
	mov	word ptr ds:[60C8h], ax	;@34233
	cmp	byte ptr [bp-0Ch], 0	;@34236
	je	@@6	;@3423A
	mov	ax, 60F8h	;@3423C
	push	ds	;@3423F
	push	ax	;@34240
	lea	ax, [bp-88h]	;@34241
	push	ss	;@34245
	push	ax	;@34246
	mov	cx, 50h	;@34247
	call	far ptr PM_BCC_RUNTIME_COPY	;@3424A
@@6:	push	word ptr ds:[64CAh]	;@3424F
	call	far ptr PM_0B779	;@34253
	mov	word ptr ds:[64CAh], 0	;@34258
	mov	ax, word ptr [bp-4]	;@3425E
	mov	word ptr ds:[68E0h], ax	;@34261
	mov	ax, 659Eh	;@34264
	push	ds	;@34267
	push	ax	;@34268
	lea	ax, [bp-24h]	;@34269
	push	ss	;@3426C
	push	ax	;@3426D
	mov	cx, 13h	;@3426E
	call	far ptr PM_BCC_RUNTIME_COPY	;@34271
	mov	ax, word ptr ds:[659Eh]	;@34276
	mov	word ptr ds:[60DEh], ax	;@34279
	mov	ax, 847Ch	;@3427C
	push	ds	;@3427F
	push	ax	;@34280
	lea	ax, [bp-38h]	;@34281
	push	ss	;@34284
	push	ax	;@34285
	mov	cx, 13h	;@34286
	call	far ptr PM_BCC_RUNTIME_COPY	;@34289
	cmp	byte ptr [bp-0Bh], 0	;@3428E
	je	@@7	;@34292
	cmp	word ptr ds:[8860h], 0	;@34294
	jne	@@7	;@34299
	mov	ax, 1	;@3429B
	jmp	short @@8	;@3429E
@@7:	xor	ax, ax	;@342A0
@@8:	mov	byte ptr ds:[65CAh], al	;@342A2
	mov	ax, word ptr [bp-6]	;@342A5
	mov	dx, word ptr [bp-8]	;@342A8
	mov	word ptr ds:[68DEh], ax	;@342AB
	mov	word ptr ds:[68DCh], dx	;@342AE
	mov	al, byte ptr [bp+6]	;@342B2
	mov	ah, 0	;@342B5
	or	ax, ax	;@342B7
	jne	@@9	;@342B9
	mov	es, word ptr ds:[662Ch]	;@342BB
	mov	al, byte ptr [bp-0Ah]	;@342BF
	mov	byte ptr es:[si+6], al	;@342C2
@@9:	mov	al, byte ptr [bp-0Fh]	;@342C6
	mov	byte ptr ds:[6376h], al	;@342C9
	pop	si	;@342CC
	mov	sp, bp	;@342CD
	pop	bp	;@342CF
	retf	4	;@342D0
O082	ends

G342D3	segment byte public 'CODE'
	db	6Ch, 3, 54h, 3, 36h, 3, 2Dh, 3, 0Eh, 3, 9Eh, 2, 8Ah, 2, 7Ch, 2	;@342D3
	db	6Bh, 2, 4Ah, 2, 38h, 2, 0E7h, 1, 0D5h, 1, 0B0h, 1, 0A1h, 1, 98h
	db	1, 8Fh, 1, 67h, 1, 5Eh, 1, 51h, 1, 3Ch, 1, 33h, 1, 0F4h, 0, 0C3h
	db	0, 0B0h, 0, 0A2h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G342D3	ends

O083	segment para public 'CODE'
	assume	cs:O083
PARSE_KR_PARAMETERS:	inc	bp	;@34310
	push	bp	;@34311
	mov	bp, sp	;@34312
	sub	sp, 1Ch	;@34314
	push	si	;@34317
	push	di	;@34318
	mov	di, word ptr [bp+4]	;@34319
	mov	es, word ptr ds:[65B6h]	;@3431C
	or	byte ptr es:[di+0Ch], 8	;@34320
	jmp	@@27	;@34325
@@1:	mov	ax, word ptr ds:[60E4h]	;@34328
	mov	word ptr [bp-4], ax	;@3432B
	xor	ax, ax	;@3432E
	push	ax	;@34330
	push	ss	;@34331
	lea	ax, [bp-2]	;@34332
	push	ax	;@34335
	push	ss	;@34336
	lea	ax, [bp-1Bh]	;@34337
	push	ax	;@3433A
	push	ss	;@3433B
	lea	ax, [bp-1Ch]	;@3433C
	push	ax	;@3433F
	push	ss	;@34340
	lea	ax, [bp-4]	;@34341
	push	ax	;@34344
	push	ss	;@34345
	lea	ax, [bp-12h]	;@34346
	push	ax	;@34349
	push	ss	;@3434A
	lea	ax, [bp-9]	;@3434B
	push	ax	;@3434E
	call	far ptr PM_0ADE4	;@3434F
	cmp	word ptr [bp-2], 82h	;@34354
	jne	@@2	;@34359
	jmp	@@25	;@3435B
@@2:	cmp	word ptr [bp-2], 38h	;@3435E
	jne	@@3	;@34362
	jmp	@@25	;@34364
@@3:	mov	al, byte ptr ds:[60E8h]	;@34367
	mov	ah, 0	;@3436A
	or	ax, ax	;@3436C
	je	@@4	;@3436E
	cmp	word ptr [bp-2], 37h	;@34370
	jne	@@4	;@34374
	jmp	@@25	;@34376
@@4:	mov	ax, 102h	;@34379
	push	ax	;@3437C
	mov	bx, word ptr [bp-2]	;@3437D
	shl	bx, 1	;@34380
	push	word ptr [bx+639Eh]	;@34382
	call	far ptr PM_0AECA	;@34386
	push	dx	;@3438B
	push	ax	;@3438C
	xor	ax, ax	;@3438D
	xor	dx, dx	;@3438F
	push	ax	;@34391
	push	dx	;@34392
	call	far ptr PM_0AEDE	;@34393
	jmp	@@25	;@34398
@@5:	lea	ax, [bp-16h]	;@3439B
	push	ss	;@3439E
	push	ax	;@3439F
	lea	ax, [bp-12h]	;@343A0
	push	ss	;@343A3
	push	ax	;@343A4
	mov	cx, 3	;@343A5
	call	far ptr PM_BCC_RUNTIME_COPY	;@343A8
	push	word ptr [bp-4]	;@343AD
	xor	ax, ax	;@343B0
	push	ax	;@343B2
	push	ss	;@343B3
	lea	ax, [bp-6]	;@343B4
	push	ax	;@343B7
	push	ss	;@343B8
	lea	ax, [bp-8]	;@343B9
	push	ax	;@343BC
	push	ss	;@343BD
	lea	ax, [bp-0Ch]	;@343BE
	push	ax	;@343C1
	push	ss	;@343C2
	lea	ax, [bp-0Eh]	;@343C3
	push	ax	;@343C6
	push	ss	;@343C7
	lea	ax, [bp-16h]	;@343C8
	push	ax	;@343CB
	push	ss	;@343CC
	lea	ax, [bp-1Ah]	;@343CD
	push	ax	;@343D0
	call	far ptr PM_0ADEE	;@343D1
	cmp	word ptr [bp-0Eh], 0	;@343D6
	je	@@6	;@343DA
	mov	ax, 96h	;@343DC
	push	ax	;@343DF
	push	word ptr [bp-8]	;@343E0
	call	far ptr PM_0AECF	;@343E3
@@6:	cmp	word ptr [bp-8], 0	;@343E8
	je	@@7	;@343EC
	cmp	word ptr [bp-0Ch], 0	;@343EE
	je	@@8	;@343F2
@@7:	mov	ax, 79h	;@343F4
	push	ax	;@343F7
	call	far ptr PM_0AED9	;@343F8
	jmp	@@23	;@343FD
@@8:	cmp	word ptr [bp-2], 37h	;@34400
	jne	@@9	;@34404
	push	word ptr [bp-6]	;@34406
	lea	ax, [bp-16h]	;@34409
	mov	dx, ss	;@3440C
	mov	cx, 4	;@3440E
	call	far ptr PM_BCC_RUNTIME_BUILD	;@34411
	push	word ptr [bp-8]	;@34416
	call	far ptr PM_0ABFE	;@34419
	jmp	@@23	;@3441E
@@9:	mov	es, word ptr ds:[65B6h]	;@34421
	mov	bx, word ptr [bp-6]	;@34425
	mov	bx, word ptr es:[bx]	;@34428
	test	byte ptr [bx+9EAh], 2	;@3442B
	je	@@10	;@34430
	mov	bx, word ptr [bp-6]	;@34432
	cmp	word ptr es:[bx], 0Ah	;@34435
	jge	@@10	;@34439
	mov	ax, word ptr ds:[64CEh]	;@3443B
	jmp	short @@14	;@3443E
@@10:	mov	es, word ptr ds:[65B6h]	;@34440
	mov	bx, word ptr [bp-6]	;@34444
	cmp	word ptr es:[bx], 12h	;@34447
	jne	@@11	;@3444B
	push	word ptr [bp-6]	;@3444D
	xor	ax, ax	;@34450
	jmp	short @@13	;@34452
@@11:	mov	es, word ptr ds:[65B6h]	;@34454
	mov	bx, word ptr [bp-6]	;@34458
	cmp	word ptr es:[bx], 11h	;@3445B
	jne	@@15	;@3445F
	push	word ptr es:[bx+7]	;@34461
	test	byte ptr es:[bx+2], 40h	;@34465
	je	@@12	;@3446A
	mov	ax, 10h	;@3446C
	jmp	short @@13	;@3446F
@@12:	xor	ax, ax	;@34471
@@13:	push	ax	;@34473
	mov	al, 0	;@34474
	push	ax	;@34476
	call	far ptr PM_0AD15	;@34477
@@14:	mov	word ptr [bp-6], ax	;@3447C
@@15:	mov	es, word ptr ds:[6644h]	;@3447F
	mov	ax, word ptr [bp-8]	;@34483
	mov	word ptr es:[4], ax	;@34486
	mov	es, word ptr ds:[65B6h]	;@3448A
	mov	si, word ptr es:[di+9]	;@3448E
	jmp	short @@17	;@34492
@@16:	mov	es, word ptr ds:[6644h]	;@34494
	mov	si, word ptr es:[si]	;@34498
@@17:	mov	es, word ptr ds:[6644h]	;@3449B
	mov	ax, word ptr es:[si+4]	;@3449F
	cmp	ax, word ptr [bp-8]	;@344A3
	jne	@@16	;@344A6
	or	si, si	;@344A8
	jne	@@18	;@344AA
	mov	ax, 95h	;@344AC
	push	ax	;@344AF
	push	word ptr [bp-8]	;@344B0
	call	far ptr PM_0AECF	;@344B3
	jmp	short @@23	;@344B8
@@18:	mov	es, word ptr ds:[6644h]	;@344BA
	cmp	word ptr es:[si+2], 0	;@344BE
	jne	@@19	;@344C3
	mov	ax, word ptr [bp-6]	;@344C5
	mov	word ptr es:[si+2], ax	;@344C8
	jmp	short @@20	;@344CC
@@19:	mov	ax, 0ADh	;@344CE
	push	ax	;@344D1
	push	word ptr [bp-8]	;@344D2
	call	far ptr PM_0AECF	;@344D5
@@20:	mov	es, word ptr ds:[6644h]	;@344DA
	push	es	;@344DE
	cmp	word ptr [bp-2], 38h	;@344DF
	jne	@@21	;@344E3
	mov	ax, 1	;@344E5
	jmp	short @@22	;@344E8
@@21:	xor	ax, ax	;@344EA
@@22:	pop	es	;@344EC
	mov	byte ptr es:[si+6], al	;@344ED
@@23:	cmp	word ptr ds:[60DEh], 8	;@344F1
	jne	@@24	;@344F6
	call	far ptr PM_0B6E5	;@344F8
	mov	bx, word ptr ds:[60DEh]	;@344FD
	shl	bx, 1	;@34501
	test	word ptr [bx+7D3h], 10h	;@34503
	jne	@@25	;@34509
	mov	ax, 0CDh	;@3450B
	push	ax	;@3450E
	call	far ptr PM_0AED9	;@3450F
	mov	byte ptr ds:[6694h], 1	;@34514
	call	far ptr PM_0B6E5	;@34519
	mov	ax, 7	;@3451E
	push	ax	;@34521
	call	far ptr PM_0AEC0	;@34522
	jmp	short @@25	;@34527
@@24:	cmp	word ptr ds:[60DEh], 7	;@34529
	je	@@25	;@3452E
	mov	ax, 0CAh	;@34530
	push	ax	;@34533
	call	far ptr PM_0AED9	;@34534
@@25:	mov	bx, word ptr ds:[60DEh]	;@34539
	shl	bx, 1	;@3453D
	test	word ptr [bx+7D3h], 10h	;@3453F
	je	@@26	;@34545
	jmp	@@5	;@34547
@@26:	mov	ax, 7	;@3454A
	push	ax	;@3454D
	mov	ax, 1Fh	;@3454E
	push	ax	;@34551
	call	far ptr PM_0BE5E	;@34552
@@27:	push	ds	;@34557
	mov	ax, 659Eh	;@34558
	push	ax	;@3455B
	call	far ptr PM_0BE45	;@3455C
	or	al, al	;@34561
	je	@@28	;@34563
	call	far ptr PM_0B6E0	;@34565
	cmp	word ptr ds:[847Ch], 67h	;@3456A
	je	@@28	;@3456F
	jmp	@@1	;@34571
@@28:	mov	es, word ptr ds:[65B6h]	;@34574
	mov	si, word ptr es:[di+9]	;@34578
	jmp	short @@31	;@3457C
@@29:	mov	es, word ptr ds:[6644h]	;@3457E
	cmp	word ptr es:[si+2], 0	;@34582
	jne	@@30	;@34587
	mov	ax, word ptr ds:[60E4h]	;@34589
	mov	word ptr es:[si+2], ax	;@3458C
@@30:	mov	es, word ptr ds:[6644h]	;@34590
	mov	si, word ptr es:[si]	;@34594
@@31:	or	si, si	;@34597
	jne	@@29	;@34599
	pop	di	;@3459B
	pop	si	;@3459C
	mov	sp, bp	;@3459D
	pop	bp	;@3459F
	dec	bp	;@345A0
	ret	2	;@345A1
COMPILE_FUNCTION_DEFINITION_O083:	push	bp	;@345A4
	mov	bp, sp	;@345A5
	sub	sp, 8	;@345A7
	push	si	;@345AA
	push	di	;@345AB
	mov	si, word ptr [bp+12h]	;@345AC
	mov	di, word ptr [bp+10h]	;@345AF
	mov	ax, word ptr ds:[7A4Ah]	;@345B2
	mov	word ptr [bp-6], ax	;@345B5
	mov	es, word ptr ds:[65B6h]	;@345B8
	test	byte ptr es:[si+2], 40h	;@345BC
	je	@@3	;@345C1
	push	si	;@345C3
	call	PARSE_KR_PARAMETERS	;@345C4
	cmp	word ptr ds:[60DEh], 5	;@345C7
	je	@@3	;@345CC
	mov	ax, 0CDh	;@345CE
	push	ax	;@345D1
	call	far ptr PM_0AED9	;@345D2
	mov	byte ptr ds:[6694h], 1	;@345D7
@@1:	mov	ax, 5	;@345DC
	push	ax	;@345DF
	call	far ptr PM_0AEC0	;@345E0
	cmp	word ptr ds:[60DEh], 7	;@345E5
	jne	@@2	;@345EA
	call	far ptr PM_0B6E5	;@345EC
@@2:	cmp	word ptr ds:[60DEh], 7	;@345F1
	je	@@1	;@345F6
@@3:	mov	word ptr ds:[6654h], di	;@345F8
	or	di, di	;@345FC
	je	@@4	;@345FE
	mov	al, byte ptr [bp+6]	;@34600
	mov	ah, 0	;@34603
	or	ax, ax	;@34605
	jne	@@4	;@34607
	push	di	;@34609
	push	si	;@3460A
	push	word ptr [bp+0Eh]	;@3460B
	push	ss	;@3460E
	lea	ax, [bp+0Ch]	;@3460F
	push	ax	;@34612
	mov	al, byte ptr [bp+8]	;@34613
	push	ax	;@34616
	call	far ptr PM_0BE40_3B8	;@34617
@@4:	cmp	word ptr ds:[6654h], 0	;@3461C
	jne	@@5	;@34621
	mov	word ptr [bp-2], 0	;@34623
	jmp	short @@7	;@34628
@@5:	cmp	word ptr [bp+0Ah], 35h	;@3462A
	jne	@@6	;@3462E
	cmp	word ptr ds:[64CAh], 0	;@34630
	jne	@@6	;@34635
	mov	ax, 102h	;@34637
	push	ax	;@3463A
	push	ds	;@3463B
	mov	ax, 0FF6h	;@3463C
	push	ax	;@3463F
	xor	ax, ax	;@34640
	xor	dx, dx	;@34642
	push	ax	;@34644
	push	dx	;@34645
	call	far ptr PM_0AEDE	;@34646
@@6:	push	word ptr ds:[6654h]	;@3464B
	push	si	;@3464F
	push	word ptr [bp+0Eh]	;@34650
	push	word ptr [bp+0Ch]	;@34653
	call	far ptr PM_0BE59	;@34656
	mov	word ptr [bp-2], ax	;@3465B
@@7:	cmp	word ptr [bp-2], 0	;@3465E
	jne	@@8	;@34662
	push	si	;@34664
	push	word ptr [bp+0Eh]	;@34665
	push	word ptr [bp+0Ch]	;@34668
	push	word ptr [bp+0Ah]	;@3466B
	push	ss	;@3466E
	lea	ax, [bp-2]	;@3466F
	push	ax	;@34672
	push	ss	;@34673
	lea	ax, [bp-3]	;@34674
	push	ax	;@34677
	call	far ptr PM_0ABE5	;@34678
@@8:	mov	bx, word ptr [bp-2]	;@3467D
	mov	es, word ptr ds:[662Ch]	;@34680
	test	byte ptr es:[bx+6], 2	;@34684
	je	@@9	;@34689
	mov	ax, 0B0h	;@3468B
	push	ax	;@3468E
	call	far ptr PM_0AED9	;@3468F
@@9:	mov	word ptr ds:[616Ah], 0	;@34694
	mov	bx, word ptr [bp-2]	;@3469A
	mov	es, word ptr ds:[662Ch]	;@3469D
	push	word ptr es:[bx+2]	;@346A1
	call	far ptr PM_0AECA	;@346A5
	mov	word ptr ds:[68DEh], dx	;@346AA
	mov	word ptr ds:[68DCh], ax	;@346AE
	cmp	byte ptr ds:[65CAh], 0	;@346B1
	je	@@10	;@346B6
	cmp	byte ptr ds:[79F5h], 0	;@346B8
	je	@@10	;@346BD
	mov	es, word ptr ds:[65B6h]	;@346BF
	or	byte ptr es:[si+0Ch], 20h	;@346C3
	mov	byte ptr ds:[79F5h], 0	;@346C8
@@10:	mov	bx, word ptr [bp-2]	;@346CD
	mov	es, word ptr ds:[662Ch]	;@346D0
	or	byte ptr es:[bx+6], 3	;@346D4
	mov	al, byte ptr es:[bx+7]	;@346D9
	mov	ah, 0	;@346DD
	sar	ax, 1	;@346DF
	sar	ax, 1	;@346E1
	sar	ax, 1	;@346E3
	cmp	ax, 2	;@346E5
	jne	@@11	;@346E8
	mov	al, byte ptr es:[bx+7]	;@346EA
	and	al, 7	;@346EE
	or	al, 8	;@346F0
	mov	byte ptr es:[bx+7], al	;@346F2
@@11:	cmp	word ptr [bp+0Ah], 6Bh	;@346F6
	jne	@@13	;@346FA
	mov	bx, word ptr [bp-2]	;@346FC
	mov	es, word ptr ds:[662Ch]	;@346FF
	test	byte ptr es:[bx+6], 4	;@34703
	je	@@12	;@34708
	mov	ax, 0BAh	;@3470A
	push	ax	;@3470D
	call	far ptr PM_0AED9	;@3470E
@@12:	push	word ptr [bp-2]	;@34713
	call	far ptr PM_0AEE5_290	;@34716
	push	word ptr [bp-2]	;@3471B
	mov	al, 0	;@3471E
	push	ax	;@34720
	call	far ptr PM_0AEE0	;@34721
	jmp	@@27	;@34726
@@13:	cmp	byte ptr ds:[65CAh], 0	;@34729
	je	@@15	;@3472E
	push	word ptr [bp-2]	;@34730
	call	far ptr PM_0B706	;@34733
	mov	word ptr [bp-8], ax	;@34738
	cmp	byte ptr ds:[1783h], 3	;@3473B
	jne	@@14	;@34740
	push	word ptr [bp-8]	;@34742
	call	dword ptr ds:[8350h]	;@34745
	cmp	ax, 0FFFFh	;@34749
	jne	@@15	;@3474C
@@14:	push	word ptr [bp-8]	;@3474E
	push	word ptr ds:[8880h]	;@34751
	call	dword ptr ds:[835Ch]	;@34755
@@15:	push	word ptr [bp-2]	;@34759
	push	si	;@3475C
	nop	;@3475D
	push	cs	;@3475E
	call	BEGIN_FUNCTION_BODY_O083	;@3475F
	mov	bx, word ptr ds:[65B4h]	;@34762
	mov	es, word ptr ds:[7A46h]	;@34766
	mov	ax, word ptr ds:[6126h]	;@3476A
	inc	ax	;@3476D
	mov	word ptr es:[bx+2], ax	;@3476E
	cmp	word ptr ds:[6654h], 0	;@34772
	jne	@@19	;@34777
	cmp	word ptr [bp+0Ch], 3	;@34779
	jne	@@18	;@3477D
	cmp	word ptr ds:[60DEh], 21h	;@3477F
	jne	@@18	;@34784
	jmp	short @@17	;@34786
@@16:	call	far ptr PM_0B6E5	;@34788
@@17:	cmp	word ptr ds:[60DEh], 5	;@3478D
	je	@@18	;@34792
	cmp	word ptr ds:[60DEh], 0	;@34794
	jne	@@16	;@34799
@@18:	jmp	short @@22	;@3479B
@@19:	mov	ax, word ptr [bp+0Ch]	;@3479D
	cmp	ax, 3	;@347A0
	je	@@20	;@347A3
	cmp	ax, 4	;@347A5
	je	@@21	;@347A8
	jmp	short @@22	;@347AA
@@20:	call	far ptr PM_0AD15_218	;@347AC
	jmp	short @@23	;@347B1
@@21:	call	far ptr PM_0AD1A	;@347B3
	jmp	short @@23	;@347B8
@@22:	call	far ptr PM_0AD04	;@347BA
@@23:	nop	;@347BF
	push	cs	;@347C0
	call	END_FUNCTION_BODY_O083	;@347C1
	cmp	word ptr ds:[60DEh], 6	;@347C4
	jne	@@24	;@347C9
	call	far ptr PM_0B6E5	;@347CB
	jmp	short @@27	;@347D0
@@24:	mov	ax, 1Dh	;@347D2
	push	ax	;@347D5
	call	far ptr PM_0AED9	;@347D6
	mov	byte ptr ds:[6694h], 1	;@347DB
	jmp	short @@26	;@347E0
@@25:	call	far ptr PM_0B6E5	;@347E2
@@26:	mov	bx, word ptr ds:[60DEh]	;@347E7
	shl	bx, 1	;@347EB
	test	word ptr [bx+7D3h], 8	;@347ED
	jne	@@27	;@347F3
	mov	bx, word ptr ds:[60DEh]	;@347F5
	shl	bx, 1	;@347F9
	test	word ptr [bx+7D3h], 10h	;@347FB
	jne	@@27	;@34801
	cmp	word ptr ds:[60DEh], 0	;@34803
	jne	@@25	;@34808
@@27:	mov	word ptr ds:[7A4Ch], 0	;@3480A
	mov	ax, word ptr [bp-6]	;@34810
	mov	word ptr ds:[7A4Ah], ax	;@34813
	mov	word ptr ds:[68DEh], 0	;@34816
	mov	word ptr ds:[68DCh], 0	;@3481C
	pop	di	;@34822
	pop	si	;@34823
	mov	sp, bp	;@34824
	pop	bp	;@34826
	retf	0Eh	;@34827
DECLARE_PARAMETERS_O083:	push	bp	;@3482A
	mov	bp, sp	;@3482B
	sub	sp, 4	;@3482D
	push	si	;@34830
	push	di	;@34831
	mov	di, word ptr [bp+8]	;@34832
	mov	word ptr [bp-4], 0	;@34835
	jmp	@@14	;@3483A
@@1:	inc	word ptr [bp-4]	;@3483D
	mov	al, byte ptr ds:[64BCh]	;@34840
	mov	ah, 0	;@34843
	or	ax, ax	;@34845
	jne	@@2	;@34847
	mov	es, word ptr ds:[6644h]	;@34849
	cmp	word ptr es:[di+4], 0	;@3484D
	jne	@@2	;@34852
	mov	ax, 0C2h	;@34854
	push	ax	;@34857
	mov	ax, word ptr [bp-4]	;@34858
	cwd	;@3485B
	push	dx	;@3485C
	push	ax	;@3485D
	xor	ax, ax	;@3485E
	xor	dx, dx	;@34860
	push	ax	;@34862
	push	dx	;@34863
	call	far ptr PM_0AEDE	;@34864
@@2:	mov	es, word ptr ds:[6644h]	;@34869
	push	word ptr es:[di+4]	;@3486D
	mov	ax, 5	;@34871
	push	ax	;@34874
	call	far ptr PM_0B6ED	;@34875
	mov	si, ax	;@3487A
	mov	es, word ptr ds:[662Ch]	;@3487C
	or	byte ptr es:[si+6], 2	;@34880
	cmp	byte ptr ds:[79FBh], 0	;@34885
	jne	@@3	;@3488A
	cmp	byte ptr ds:[64BCh], 0	;@3488C
	je	@@4	;@34891
	mov	es, word ptr ds:[6644h]	;@34893
	cmp	byte ptr es:[di+7], 0	;@34897
	je	@@4	;@3489C
@@3:	mov	es, word ptr ds:[662Ch]	;@3489E
	or	byte ptr es:[si+6], 4	;@348A2
@@4:	cmp	byte ptr ds:[64BCh], 0	;@348A7
	je	@@5	;@348AC
	mov	es, word ptr ds:[6644h]	;@348AE
	mov	bx, word ptr es:[di+2]	;@348B2
	mov	es, word ptr ds:[65B6h]	;@348B6
	mov	bx, word ptr es:[bx]	;@348BA
	test	byte ptr [bx+9EAh], 40h	;@348BD
	je	@@5	;@348C2
	mov	es, word ptr ds:[6644h]	;@348C4
	mov	bx, word ptr es:[di+2]	;@348C8
	mov	es, word ptr ds:[65B6h]	;@348CC
	test	byte ptr es:[bx+2], 4	;@348D0
	je	@@5	;@348D5
	mov	es, word ptr ds:[6644h]	;@348D7
	push	word ptr es:[di+2]	;@348DB
	xor	ax, ax	;@348DF
	push	ax	;@348E1
	mov	al, 1	;@348E2
	push	ax	;@348E4
	call	far ptr PM_0AD15	;@348E5
	mov	es, word ptr ds:[662Ch]	;@348EA
	mov	word ptr es:[si+4], ax	;@348EE
	or	byte ptr es:[si+6], 20h	;@348F2
	jmp	short @@6	;@348F7
@@5:	mov	es, word ptr ds:[6644h]	;@348F9
	mov	ax, word ptr es:[di+2]	;@348FD
	mov	es, word ptr ds:[662Ch]	;@34901
	mov	word ptr es:[si+4], ax	;@34905
@@6:	mov	es, word ptr ds:[662Ch]	;@34909
	mov	al, byte ptr es:[si+7]	;@3490D
	and	al, 7	;@34911
	or	al, 30h	;@34913
	mov	byte ptr es:[si+7], al	;@34915
	mov	word ptr es:[si+8], 0	;@34919
	mov	es, word ptr ds:[6644h]	;@3491F
	cmp	byte ptr es:[di+6], 0	;@34923
	je	@@7	;@34928
	mov	es, word ptr ds:[662Ch]	;@3492A
	or	byte ptr es:[si+6], 8	;@3492E
@@7:	mov	al, byte ptr [bp+6]	;@34933
	mov	ah, 0	;@34936
	or	ax, ax	;@34938
	jne	@@8	;@3493A
	push	si	;@3493C
	call	far ptr PM_0AC38	;@3493D
@@8:	mov	es, word ptr ds:[6644h]	;@34942
	mov	ax, word ptr es:[di+2]	;@34946
	jmp	short @@10	;@3494A
@@9:	mov	bx, word ptr [bp-2]	;@3494C
	mov	es, word ptr ds:[65B6h]	;@3494F
	mov	ax, word ptr es:[bx+7]	;@34953
@@10:	mov	word ptr [bp-2], ax	;@34957
	mov	es, word ptr ds:[65B6h]	;@3495A
	mov	bx, word ptr [bp-2]	;@3495E
	mov	bx, word ptr es:[bx]	;@34961
	mov	al, byte ptr [bx+9EAh]	;@34964
	mov	ah, 0	;@34968
	test	ax, 14h	;@3496A
	jne	@@9	;@3496D
	mov	bx, word ptr [bp-2]	;@3496F
	cmp	word ptr es:[bx], 15h	;@34972
	jne	@@13	;@34976
	test	byte ptr es:[bx+2], 20h	;@34978
	je	@@13	;@3497D
	mov	bx, word ptr es:[bx+5]	;@3497F
	mov	es, word ptr ds:[615Ah]	;@34983
	mov	si, word ptr es:[bx+2]	;@34987
	jmp	short @@12	;@3498B
@@11:	mov	bx, word ptr ds:[65B4h]	;@3498D
	mov	es, word ptr ds:[7A46h]	;@34991
	mov	ax, word ptr es:[bx+4]	;@34995
	mov	es, word ptr ds:[662Ch]	;@34999
	mov	word ptr es:[si], ax	;@3499D
	mov	es, word ptr ds:[7A46h]	;@349A0
	mov	word ptr es:[bx+4], si	;@349A4
	mov	es, word ptr ds:[662Ch]	;@349A8
	mov	si, word ptr es:[si+0Ah]	;@349AC
@@12:	or	si, si	;@349B0
	jne	@@11	;@349B2
@@13:	mov	es, word ptr ds:[6644h]	;@349B4
	mov	di, word ptr es:[di]	;@349B8
@@14:	or	di, di	;@349BB
	je	@@15	;@349BD
	jmp	@@1	;@349BF
@@15:	pop	di	;@349C2
	pop	si	;@349C3
	mov	sp, bp	;@349C4
	pop	bp	;@349C6
	retf	4	;@349C7
DECLARE_HIDDEN_RETURN_PARAM_O083:	push	bp	;@349CA
	mov	bp, sp	;@349CB
	push	si	;@349CD
	push	di	;@349CE
	mov	si, word ptr [bp+8]	;@349CF
	mov	es, word ptr ds:[65B6h]	;@349D2
	cmp	word ptr es:[si], 0Dh	;@349D6
	jne	@@1	;@349DA
	cmp	byte ptr es:[si+0Dh], 0Bh	;@349DC
	jne	@@1	;@349E1
	mov	si, word ptr ds:[6378h]	;@349E3
@@1:	mov	es, word ptr ds:[65B6h]	;@349E7
	push	word ptr es:[si+7]	;@349EB
	call	far ptr PM_0AD1F	;@349EF
	mov	di, ax	;@349F4
	cmp	di, 1	;@349F6
	je	@@2	;@349F9
	cmp	di, 2	;@349FB
	je	@@2	;@349FE
	cmp	di, 4	;@34A00
	jne	@@3	;@34A03
@@2:	mov	es, word ptr ds:[65B6h]	;@34A05
	mov	bx, word ptr es:[si+7]	;@34A09
	mov	al, byte ptr es:[bx+2]	;@34A0D
	mov	ah, 0	;@34A11
	test	ax, 4	;@34A13
	je	@@4	;@34A16
@@3:	mov	es, word ptr ds:[65B6h]	;@34A18
	push	word ptr es:[si+7]	;@34A1C
	mov	ax, 0Fh	;@34A20
	push	ax	;@34A23
	mov	al, 0	;@34A24
	push	ax	;@34A26
	call	far ptr PM_0AD15	;@34A27
	mov	bx, word ptr ds:[660Eh]	;@34A2C
	mov	es, word ptr ds:[6644h]	;@34A30
	mov	word ptr es:[bx+2], ax	;@34A34
	push	word ptr ds:[660Eh]	;@34A38
	mov	al, byte ptr [bp+6]	;@34A3C
	push	ax	;@34A3F
	push	cs	;@34A40
	call	DECLARE_PARAMETERS_O083	;@34A41
	mov	bx, word ptr ds:[65B4h]	;@34A44
	mov	es, word ptr ds:[7A46h]	;@34A48
	mov	bx, word ptr es:[bx+4]	;@34A4C
	mov	es, word ptr ds:[662Ch]	;@34A50
	or	byte ptr es:[bx+6], 4	;@34A54
@@4:	pop	di	;@34A59
	pop	si	;@34A5A
	pop	bp	;@34A5B
	retf	4	;@34A5C
BEGIN_FUNCTION_BODY_O083:	push	bp	;@34A5F
	mov	bp, sp	;@34A60
	sub	sp, 8	;@34A62
	push	si	;@34A65
	push	di	;@34A66
	mov	ax, word ptr ds:[6140h]	;@34A67
	mov	word ptr [bp-2], ax	;@34A6A
	mov	ax, word ptr ds:[613Eh]	;@34A6D
	mov	word ptr [bp-4], ax	;@34A70
	mov	ax, word ptr ds:[613Ch]	;@34A73
	mov	dx, word ptr ds:[613Ah]	;@34A76
	mov	word ptr [bp-6], ax	;@34A7A
	mov	word ptr [bp-8], dx	;@34A7D
	push	ds	;@34A80
	mov	ax, 60F8h	;@34A81
	push	ax	;@34A84
	xor	ax, ax	;@34A85
	push	ax	;@34A87
	mov	ax, 50h	;@34A88
	push	ax	;@34A8B
	call	far ptr PM_0AA35	;@34A8C
	inc	word ptr ds:[60DCh]	;@34A91
	mov	ax, word ptr [bp-2]	;@34A95
	mov	word ptr ds:[6140h], ax	;@34A98
	mov	ax, word ptr [bp-4]	;@34A9B
	mov	word ptr ds:[613Eh], ax	;@34A9E
	mov	ax, word ptr [bp-6]	;@34AA1
	mov	dx, word ptr [bp-8]	;@34AA4
	mov	word ptr ds:[613Ch], ax	;@34AA7
	mov	word ptr ds:[613Ah], dx	;@34AAA
	mov	ax, word ptr [bp+8]	;@34AAE
	mov	word ptr ds:[60F8h], ax	;@34AB1
	mov	word ptr ds:[6102h], 1	;@34AB4
	mov	ax, word ptr [bp+6]	;@34ABA
	mov	word ptr ds:[60FAh], ax	;@34ABD
	cmp	byte ptr ds:[64BCh], 0	;@34AC0
	je	@@4	;@34AC5
	mov	bx, word ptr ds:[65DCh]	;@34AC7
	mov	es, word ptr ds:[7A46h]	;@34ACB
	mov	ax, word ptr es:[bx+10h]	;@34ACF
	mov	word ptr ds:[610Eh], ax	;@34AD3
	mov	ax, word ptr es:[bx+10h]	;@34AD6
	mov	word ptr ds:[6119h], ax	;@34ADA
	mov	ax, word ptr es:[bx+10h]	;@34ADD
	mov	word ptr ds:[611Dh], ax	;@34AE1
	mov	di, word ptr ds:[60DAh]	;@34AE4
	jmp	short @@3	;@34AE8
@@1:	mov	es, word ptr ds:[66ACh]	;@34AEA
	mov	ax, word ptr es:[di+2]	;@34AEE
	cmp	ax, word ptr ds:[60F8h]	;@34AF2
	jne	@@2	;@34AF6
	mov	ax, word ptr es:[di+4]	;@34AF8
	mov	word ptr ds:[60FCh], ax	;@34AFC
	jmp	short @@4	;@34AFF
@@2:	mov	es, word ptr ds:[66ACh]	;@34B01
	mov	di, word ptr es:[di]	;@34B05
@@3:	or	di, di	;@34B08
	jne	@@1	;@34B0A
@@4:	mov	byte ptr ds:[6101h], 1	;@34B0C
	mov	word ptr ds:[6102h], 1	;@34B11
	mov	ax, word ptr ds:[65D2h]	;@34B17
	mov	word ptr ds:[6134h], ax	;@34B1A
	mov	ax, word ptr ds:[64AAh]	;@34B1D
	mov	word ptr ds:[6136h], ax	;@34B20
	call	far ptr PM_0AC29	;@34B23
	mov	al, 1	;@34B28
	push	ax	;@34B2A
	call	far ptr PM_0B6F2	;@34B2B
	mov	ax, word ptr ds:[65B4h]	;@34B30
	mov	word ptr ds:[60FEh], ax	;@34B33
	call	far ptr PM_0AC33	;@34B36
	mov	bx, word ptr [bp+6]	;@34B3B
	mov	es, word ptr ds:[65B6h]	;@34B3E
	mov	si, word ptr es:[bx+7]	;@34B42
	mov	bx, word ptr es:[si]	;@34B46
	test	byte ptr [bx+9EAh], 40h	;@34B49
	jne	@@5	;@34B4E
	mov	bx, word ptr es:[si]	;@34B50
	test	byte ptr [bx+9EAh], 14h	;@34B53
	je	@@6	;@34B58
	mov	bx, word ptr es:[si+7]	;@34B5A
	cmp	word ptr es:[bx], 12h	;@34B5E
	jne	@@6	;@34B62
	cmp	word ptr es:[si], 0Dh	;@34B64
	jne	@@6	;@34B68
	cmp	byte ptr es:[si+0Dh], 0Bh	;@34B6A
	jne	@@6	;@34B6F
@@5:	push	word ptr [bp+6]	;@34B71
	mov	al, 0	;@34B74
	push	ax	;@34B76
	push	cs	;@34B77
	call	DECLARE_HIDDEN_RETURN_PARAM_O083	;@34B78
@@6:	mov	bx, word ptr [bp+6]	;@34B7B
	mov	es, word ptr ds:[65B6h]	;@34B7E
	push	word ptr es:[bx+9]	;@34B82
	mov	al, 0	;@34B86
	push	ax	;@34B88
	push	cs	;@34B89
	call	DECLARE_PARAMETERS_O083	;@34B8A
	mov	bx, word ptr [bp+8]	;@34B8D
	mov	es, word ptr ds:[662Ch]	;@34B90
	mov	ax, word ptr es:[bx+2]	;@34B94
	cmp	ax, word ptr ds:[65D6h]	;@34B98
	jne	@@7	;@34B9C
	mov	al, byte ptr es:[bx+6]	;@34B9E
	mov	ah, 0	;@34BA2
	test	ax, 10h	;@34BA4
	jne	@@7	;@34BA7
	mov	al, byte ptr ds:[1796h]	;@34BA9
	cbw	;@34BAC
	or	ax, ax	;@34BAD
	jne	@@7	;@34BAF
	mov	bx, word ptr [bp+6]	;@34BB1
	mov	es, word ptr ds:[65B6h]	;@34BB4
	cmp	word ptr es:[bx+9], 0	;@34BB8
	je	@@7	;@34BBD
	mov	bx, word ptr ds:[60EAh]	;@34BBF
	mov	es, word ptr ds:[662Ch]	;@34BC3
	or	byte ptr es:[bx+6], 4	;@34BC7
	mov	bx, word ptr [bp+6]	;@34BCC
	mov	es, word ptr ds:[65B6h]	;@34BCF
	mov	bx, word ptr es:[bx+9]	;@34BD3
	mov	es, word ptr ds:[6644h]	;@34BD7
	mov	bx, word ptr es:[bx]	;@34BDB
	cmp	word ptr es:[bx], 0	;@34BDE
	je	@@7	;@34BE2
	mov	bx, word ptr ds:[60ECh]	;@34BE4
	mov	es, word ptr ds:[662Ch]	;@34BE8
	or	byte ptr es:[bx+6], 4	;@34BEC
@@7:	mov	byte ptr ds:[79FBh], 0	;@34BF1
	pop	di	;@34BF6
	pop	si	;@34BF7
	mov	sp, bp	;@34BF8
	pop	bp	;@34BFA
	retf	4	;@34BFB
END_FUNCTION_BODY_O083:	push	bp	;@34BFE
	mov	bp, sp	;@34BFF
	cmp	byte ptr ds:[64BCh], 0	;@34C01
	je	@@1	;@34C06
	mov	es, word ptr ds:[7A46h]	;@34C08
	mov	bx, word ptr ds:[65B4h]	;@34C0C
	mov	bx, word ptr es:[bx]	;@34C10
	push	word ptr es:[bx+10h]	;@34C13
	call	far ptr PM_0ACF0_200	;@34C17
	cmp	byte ptr ds:[65CAh], 0	;@34C1C
	je	@@1	;@34C21
	mov	al, 1	;@34C23
	push	ax	;@34C25
	call	far ptr PM_0AD30_228	;@34C26
@@1:	call	far ptr PM_0AC24	;@34C2B
	call	far ptr PM_0AC10_1D0	;@34C30
	mov	al, 0	;@34C35
	push	ax	;@34C37
	call	far ptr PM_0B715	;@34C38
	mov	word ptr ds:[6654h], 0	;@34C3D
	dec	word ptr ds:[60DCh]	;@34C43
	mov	word ptr ds:[60F8h], 0	;@34C47
	mov	word ptr ds:[612Eh], 0	;@34C4D
	mov	word ptr ds:[68DEh], 0	;@34C53
	mov	word ptr ds:[68DCh], 0	;@34C59
	mov	word ptr ds:[65D4h], 0	;@34C5F
	mov	ax, word ptr ds:[6134h]	;@34C65
	mov	word ptr ds:[65D2h], ax	;@34C68
	mov	word ptr ds:[64ACh], 0	;@34C6B
	mov	ax, word ptr ds:[6136h]	;@34C71
	mov	word ptr ds:[64AAh], ax	;@34C74
	pop	bp	;@34C77
	retf	;@34C78
O083	ends

G34C79	segment byte public 'CODE'
	db	98h, 3, 82h, 3, 6Bh, 3, 49h, 3, 39h, 3, 0Ah, 3, 0DFh, 2, 0D3h	;@34C79
	db	2, 0C5h, 2, 58h, 2, 4Fh, 2, 45h, 2, 27h, 2, 15h, 2, 0Ch, 2, 2
	db	2, 0EBh, 1, 0C8h, 1, 0A6h, 1, 6Ah, 1, 0Ch, 1, 4, 1, 0EBh, 0, 0D6h
	db	0, 0C4h, 0, 9Bh, 0, 86h, 0, 79h, 0, 42h, 0, 7Fh, 7, 1Ah, 7, 0E2h
	db	6, 30h, 6, 0D8h, 5, 68h, 5, 57h, 5, 0D5h, 4, 0C9h, 4, 0BEh, 4
	db	0ADh, 4, 0A6h, 4, 9Fh, 4, 7Bh, 4, 26h, 4, 14h, 4, 9, 4, 1, 4, 2Bh
	db	9, 23h, 9, 1Eh, 9, 19h, 9, 0Ah, 9, 29h, 8, 1Eh, 8, 16h, 8, 0, 0
	db	0, 0, 0, 0, 0, 0, 0
G34C79	ends

O084	segment para public 'CODE'
	assume	cs:O084
STREAM_PUT_BYTE:	push	bp	;@34CF0
	mov	bp, sp	;@34CF1
	push	si	;@34CF3
	mov	si, word ptr [bp+6]	;@34CF4
	mov	es, word ptr ds:[60EEh]	;@34CF7
	mov	ax, word ptr es:[si+6]	;@34CFB
	inc	word ptr es:[si+6]	;@34CFF
	mov	bx, word ptr es:[si+4]	;@34D03
	add	bx, ax	;@34D07
	mov	al, byte ptr [bp+8]	;@34D09
	mov	byte ptr es:[bx], al	;@34D0C
	inc	word ptr es:[si+8]	;@34D0F
	cmp	word ptr es:[si+6], 1FEh	;@34D13
	jne	@@2	;@34D19
	mov	es, word ptr ds:[60EEh]	;@34D1B
	mov	bx, word ptr es:[si+4]	;@34D1F
	cmp	word ptr es:[bx+1FEh], 0	;@34D23
	jne	@@1	;@34D29
	push	ds	;@34D2B
	mov	ax, 60EEh	;@34D2C
	push	ax	;@34D2F
	mov	ax, 200h	;@34D30
	push	ax	;@34D33
	call	far ptr PM_0BF8F	;@34D34
	mov	es, word ptr ds:[60EEh]	;@34D39
	mov	bx, word ptr es:[si+4]	;@34D3D
	mov	word ptr es:[bx+1FEh], ax	;@34D41
	mov	bx, word ptr es:[si+4]	;@34D46
	mov	bx, word ptr es:[bx+1FEh]	;@34D4A
	mov	word ptr es:[bx+1FEh], 0	;@34D4F
@@1:	mov	es, word ptr ds:[60EEh]	;@34D56
	mov	bx, word ptr es:[si+4]	;@34D5A
	mov	ax, word ptr es:[bx+1FEh]	;@34D5E
	mov	word ptr es:[si+4], ax	;@34D63
	mov	word ptr es:[si+6], 0	;@34D67
@@2:	pop	si	;@34D6D
	pop	bp	;@34D6E
	retf	4	;@34D6F
STREAM_PUT_INT:	push	bp	;@34D72
	mov	bp, sp	;@34D73
	dec	sp	;@34D75
	dec	sp	;@34D76
	push	si	;@34D77
	push	di	;@34D78
	mov	di, word ptr [bp+6]	;@34D79
	cmp	word ptr [bp+8], 0	;@34D7C
	jl	@@1	;@34D80
	cmp	word ptr [bp+8], 0FFh	;@34D82
	jge	@@1	;@34D87
	mov	al, byte ptr [bp+8]	;@34D89
	push	ax	;@34D8C
	push	di	;@34D8D
	push	cs	;@34D8E
	call	STREAM_PUT_BYTE	;@34D8F
	jmp	short @@4	;@34D92
@@1:	mov	al, 0FFh	;@34D94
	push	ax	;@34D96
	push	di	;@34D97
	push	cs	;@34D98
	call	STREAM_PUT_BYTE	;@34D99
	mov	ax, word ptr [bp+8]	;@34D9C
	mov	word ptr [bp-2], ax	;@34D9F
	xor	si, si	;@34DA2
	jmp	short @@3	;@34DA4
@@2:	mov	al, byte ptr [bp+si-2]	;@34DA6
	push	ax	;@34DA9
	push	di	;@34DAA
	push	cs	;@34DAB
	call	STREAM_PUT_BYTE	;@34DAC
	inc	si	;@34DAF
@@3:	cmp	si, 2	;@34DB0
	jl	@@2	;@34DB3
@@4:	pop	di	;@34DB5
	pop	si	;@34DB6
	mov	sp, bp	;@34DB7
	pop	bp	;@34DB9
	retf	4	;@34DBA
STREAM_PUT_LONG:	push	bp	;@34DBD
	mov	bp, sp	;@34DBE
	sub	sp, 4	;@34DC0
	push	si	;@34DC3
	push	di	;@34DC4
	mov	di, word ptr [bp+6]	;@34DC5
	cmp	word ptr [bp+0Ah], 0	;@34DC8
	jl	@@3	;@34DCC
	jne	@@1	;@34DCE
	cmp	word ptr [bp+8], 0	;@34DD0
	jb	@@3	;@34DD4
@@1:	cmp	word ptr [bp+0Ah], 0	;@34DD6
	jg	@@3	;@34DDA
	jl	@@2	;@34DDC
	cmp	word ptr [bp+8], 0FFh	;@34DDE
	jae	@@3	;@34DE3
@@2:	mov	al, byte ptr [bp+8]	;@34DE5
	push	ax	;@34DE8
	push	di	;@34DE9
	push	cs	;@34DEA
	call	STREAM_PUT_BYTE	;@34DEB
	jmp	short @@6	;@34DEE
@@3:	mov	al, 0FFh	;@34DF0
	push	ax	;@34DF2
	push	di	;@34DF3
	push	cs	;@34DF4
	call	STREAM_PUT_BYTE	;@34DF5
	mov	ax, word ptr [bp+0Ah]	;@34DF8
	mov	dx, word ptr [bp+8]	;@34DFB
	mov	word ptr [bp-2], ax	;@34DFE
	mov	word ptr [bp-4], dx	;@34E01
	xor	si, si	;@34E04
	jmp	short @@5	;@34E06
@@4:	mov	al, byte ptr [bp+si-4]	;@34E08
	push	ax	;@34E0B
	push	di	;@34E0C
	push	cs	;@34E0D
	call	STREAM_PUT_BYTE	;@34E0E
	inc	si	;@34E11
@@5:	cmp	si, 4	;@34E12
	jl	@@4	;@34E15
@@6:	pop	di	;@34E17
	pop	si	;@34E18
	mov	sp, bp	;@34E19
	pop	bp	;@34E1B
	retf	6	;@34E1C
STREAM_PUT_REAL:	push	bp	;@34E1F
	mov	bp, sp	;@34E20
	sub	sp, 0Ah	;@34E22
	push	si	;@34E25
	push	di	;@34E26
	mov	di, word ptr [bp+6]	;@34E27
	push	ss	;@34E2A
	lea	ax, [bp-0Ah]	;@34E2B
	push	ax	;@34E2E
	mov	ax, word ptr [bp+8]	;@34E2F
	add	ax, 9	;@34E32
	push	word ptr [bp+0Ah]	;@34E35
	push	ax	;@34E38
	mov	ax, 0Ah	;@34E39
	push	ax	;@34E3C
	call	far ptr PM_0AAA3	;@34E3D
	xor	si, si	;@34E42
	jmp	short @@2	;@34E44
@@1:	mov	al, byte ptr [bp+si-0Ah]	;@34E46
	push	ax	;@34E49
	push	di	;@34E4A
	push	cs	;@34E4B
	call	STREAM_PUT_BYTE	;@34E4C
	inc	si	;@34E4F
@@2:	cmp	si, 0Ah	;@34E50
	jl	@@1	;@34E53
	les	bx, dword ptr [bp+8]	;@34E55
	mov	al, byte ptr es:[bx+2]	;@34E58
	push	ax	;@34E5C
	push	di	;@34E5D
	push	cs	;@34E5E
	call	STREAM_PUT_BYTE	;@34E5F
	pop	di	;@34E62
	pop	si	;@34E63
	mov	sp, bp	;@34E64
	pop	bp	;@34E66
	retf	6	;@34E67
STREAM_ENCODE_TOKEN:	push	bp	;@34E6A
	mov	bp, sp	;@34E6B
	dec	sp	;@34E6D
	dec	sp	;@34E6E
	push	si	;@34E6F
	mov	si, word ptr [bp+6]	;@34E70
	mov	es, word ptr ds:[60EEh]	;@34E73
	mov	ax, word ptr es:[si+2]	;@34E77
	les	bx, dword ptr [bp+8]	;@34E7B
	cmp	ax, word ptr es:[bx+3]	;@34E7E
	je	@@1	;@34E82
	mov	al, 84h	;@34E84
	push	ax	;@34E86
	push	si	;@34E87
	push	cs	;@34E88
	call	STREAM_PUT_BYTE	;@34E89
	les	bx, dword ptr [bp+8]	;@34E8C
	push	word ptr es:[bx+3]	;@34E8F
	push	si	;@34E93
	push	cs	;@34E94
	call	STREAM_PUT_INT	;@34E95
	les	bx, dword ptr [bp+8]	;@34E98
	mov	ax, word ptr es:[bx+3]	;@34E9B
	mov	es, word ptr ds:[60EEh]	;@34E9F
	mov	word ptr es:[si+2], ax	;@34EA3
@@1:	mov	es, word ptr ds:[60EEh]	;@34EA7
	mov	ax, word ptr es:[si]	;@34EAB
	les	bx, dword ptr [bp+8]	;@34EAE
	cmp	ax, word ptr es:[bx+5]	;@34EB1
	je	@@2	;@34EB5
	mov	al, 83h	;@34EB7
	push	ax	;@34EB9
	push	si	;@34EBA
	push	cs	;@34EBB
	call	STREAM_PUT_BYTE	;@34EBC
	les	bx, dword ptr [bp+8]	;@34EBF
	mov	ax, word ptr es:[bx+5]	;@34EC2
	mov	es, word ptr ds:[60EEh]	;@34EC6
	sub	ax, word ptr es:[si]	;@34ECA
	push	ax	;@34ECD
	push	si	;@34ECE
	push	cs	;@34ECF
	call	STREAM_PUT_INT	;@34ED0
	les	bx, dword ptr [bp+8]	;@34ED3
	mov	ax, word ptr es:[bx+5]	;@34ED6
	mov	es, word ptr ds:[60EEh]	;@34EDA
	mov	word ptr es:[si], ax	;@34EDE
@@2:	les	bx, dword ptr [bp+8]	;@34EE1
	mov	al, byte ptr es:[bx]	;@34EE4
	push	ax	;@34EE7
	push	si	;@34EE8
	push	cs	;@34EE9
	call	STREAM_PUT_BYTE	;@34EEA
	les	bx, dword ptr [bp+8]	;@34EED
	push	word ptr es:[bx+7]	;@34EF0
	push	si	;@34EF4
	push	cs	;@34EF5
	call	STREAM_PUT_INT	;@34EF6
	les	bx, dword ptr [bp+8]	;@34EF9
	mov	ax, word ptr es:[bx]	;@34EFC
	mov	word ptr [bp-2], ax	;@34EFF
	mov	cx, 5	;@34F02
	mov	bx, 278h	;@34F05
@@3:	mov	ax, word ptr cs:[bx]	;@34F08
	cmp	ax, word ptr [bp-2]	;@34F0B
	je	@@4	;@34F0E
	inc	bx	;@34F10
	inc	bx	;@34F11
	loop	@@3	;@34F12
	jmp	short @@5	;@34F14
@@4:	jmp	word ptr cs:[bx+0Ah]	;@34F16
	db	0C4h, 5Eh, 8, 26h, 0FFh, 77h, 9, 56h, 0Eh, 0E8h, 4Ch, 0FEh, 0EBh	;@34F1A
	db	39h, 0C4h, 5Eh, 8, 26h, 0FFh, 77h, 0Bh, 26h, 0FFh, 77h, 9, 56h
	db	0Eh, 0E8h, 85h, 0FEh, 0C4h, 5Eh, 8, 26h, 8Ah, 47h, 2, 50h, 56h
	db	0Eh, 0E8h, 0ABh, 0FDh, 0EBh, 0DFh, 56h, 90h, 0Eh, 0E8h, 74h, 4
	db	0A3h, 0CCh, 68h, 0B8h, 0FFh, 0FFh, 50h, 0EBh, 0CBh, 0FFh, 76h
	db	0Ah, 0FFh, 76h, 8, 56h, 0Eh, 0E8h, 0BEh, 0FEh
@@5:	pop	si	;@34F61
	mov	sp, bp	;@34F62
	pop	bp	;@34F64
	retf	6	;@34F65
	db	31h, 0, 32h, 0, 33h, 0, 34h, 0, 65h, 0, 2Ah, 2, 38h, 2, 66h, 2	;@34F68
	db	57h, 2, 38h, 2
STREAM_PUT_END_O084:	push	bp	;@34F7C
	mov	bp, sp	;@34F7D
	mov	al, 82h	;@34F7F
	push	ax	;@34F81
	push	word ptr [bp+6]	;@34F82
	push	cs	;@34F85
	call	STREAM_PUT_BYTE	;@34F86
	mov	byte ptr ds:[6156h], 0	;@34F89
	pop	bp	;@34F8E
	retf	2	;@34F8F
STREAM_GET_BYTE:	push	bp	;@34F92
	mov	bp, sp	;@34F93
	dec	sp	;@34F95
	dec	sp	;@34F96
	push	si	;@34F97
	mov	si, word ptr [bp+6]	;@34F98
	mov	es, word ptr ds:[60EEh]	;@34F9B
	mov	ax, word ptr es:[si+6]	;@34F9F
	inc	word ptr es:[si+6]	;@34FA3
	mov	bx, word ptr es:[si+4]	;@34FA7
	add	bx, ax	;@34FAB
	mov	al, byte ptr es:[bx]	;@34FAD
	mov	byte ptr [bp-1], al	;@34FB0
	inc	word ptr es:[si+8]	;@34FB3
	cmp	word ptr es:[si+6], 1FEh	;@34FB7
	je	@@1	;@34FBD
	jmp	short @@3	;@34FBF
@@1:	mov	es, word ptr ds:[60EEh]	;@34FC1
	mov	bx, word ptr es:[si+4]	;@34FC5
	cmp	word ptr es:[bx+1FEh], 0	;@34FC9
	jne	@@2	;@34FCF
	push	ds	;@34FD1
	mov	ax, 60EEh	;@34FD2
	push	ax	;@34FD5
	mov	ax, 200h	;@34FD6
	push	ax	;@34FD9
	call	far ptr PM_0BF8F	;@34FDA
	mov	es, word ptr ds:[60EEh]	;@34FDF
	mov	bx, word ptr es:[si+4]	;@34FE3
	mov	word ptr es:[bx+1FEh], ax	;@34FE7
	mov	bx, word ptr es:[si+4]	;@34FEC
	mov	bx, word ptr es:[bx+1FEh]	;@34FF0
	mov	word ptr es:[bx+1FEh], 0	;@34FF5
@@2:	mov	es, word ptr ds:[60EEh]	;@34FFC
	mov	bx, word ptr es:[si+4]	;@35000
	mov	ax, word ptr es:[bx+1FEh]	;@35004
	mov	word ptr es:[si+4], ax	;@35009
	mov	word ptr es:[si+6], 0	;@3500D
@@3:	mov	al, byte ptr [bp-1]	;@35013
	pop	si	;@35016
	mov	sp, bp	;@35017
	pop	bp	;@35019
	retf	2	;@3501A
STREAM_GET_INT:	push	bp	;@3501D
	mov	bp, sp	;@3501E
	dec	sp	;@35020
	dec	sp	;@35021
	push	si	;@35022
	push	di	;@35023
	mov	di, word ptr [bp+6]	;@35024
	push	di	;@35027
	push	cs	;@35028
	call	STREAM_GET_BYTE	;@35029
	mov	ah, 0	;@3502C
	mov	word ptr [bp-2], ax	;@3502E
	cmp	word ptr [bp-2], 0FFh	;@35031
	jne	@@3	;@35036
	xor	si, si	;@35038
	jmp	short @@2	;@3503A
@@1:	push	di	;@3503C
	push	cs	;@3503D
	call	STREAM_GET_BYTE	;@3503E
	mov	byte ptr [bp+si-2], al	;@35041
	inc	si	;@35044
@@2:	cmp	si, 2	;@35045
	jl	@@1	;@35048
@@3:	mov	ax, word ptr [bp-2]	;@3504A
	pop	di	;@3504D
	pop	si	;@3504E
	mov	sp, bp	;@3504F
	pop	bp	;@35051
	retf	2	;@35052
STREAM_GET_LONG:	push	bp	;@35055
	mov	bp, sp	;@35056
	sub	sp, 4	;@35058
	push	si	;@3505B
	push	di	;@3505C
	mov	di, word ptr [bp+6]	;@3505D
	push	di	;@35060
	push	cs	;@35061
	call	STREAM_GET_BYTE	;@35062
	mov	ah, 0	;@35065
	mov	word ptr [bp-2], 0	;@35067
	mov	word ptr [bp-4], ax	;@3506C
	cmp	word ptr [bp-2], 0	;@3506F
	jne	@@3	;@35073
	cmp	word ptr [bp-4], 0FFh	;@35075
	jne	@@3	;@3507A
	xor	si, si	;@3507C
	jmp	short @@2	;@3507E
@@1:	push	di	;@35080
	push	cs	;@35081
	call	STREAM_GET_BYTE	;@35082
	mov	byte ptr [bp+si-4], al	;@35085
	inc	si	;@35088
@@2:	cmp	si, 4	;@35089
	jl	@@1	;@3508C
@@3:	mov	dx, word ptr [bp-2]	;@3508E
	mov	ax, word ptr [bp-4]	;@35091
	pop	di	;@35094
	pop	si	;@35095
	mov	sp, bp	;@35096
	pop	bp	;@35098
	retf	2	;@35099
STREAM_GET_REAL:	push	bp	;@3509C
	mov	bp, sp	;@3509D
	sub	sp, 0Ah	;@3509F
	push	si	;@350A2
	xor	si, si	;@350A3
	jmp	short @@2	;@350A5
@@1:	push	word ptr [bp+6]	;@350A7
	push	cs	;@350AA
	call	STREAM_GET_BYTE	;@350AB
	mov	byte ptr [bp+si-0Ah], al	;@350AE
	inc	si	;@350B1
@@2:	cmp	si, 0Ah	;@350B2
	jl	@@1	;@350B5
	push	word ptr [bp+0Ah]	;@350B7
	push	word ptr [bp+8]	;@350BA
	push	ss	;@350BD
	lea	ax, [bp-0Ah]	;@350BE
	push	ax	;@350C1
	mov	ax, 0Ah	;@350C2
	push	ax	;@350C5
	call	far ptr PM_0AAA3	;@350C6
	pop	si	;@350CB
	mov	sp, bp	;@350CC
	pop	bp	;@350CE
	retf	6	;@350CF
STREAM_DECODE_TOKEN:	push	bp	;@350D2
	mov	bp, sp	;@350D3
	sub	sp, 4	;@350D5
	push	si	;@350D8
	mov	si, word ptr [bp+6]	;@350D9
@@1:	push	si	;@350DC
	push	cs	;@350DD
	call	STREAM_GET_BYTE	;@350DE
	mov	byte ptr [bp-1], al	;@350E1
	cmp	byte ptr [bp-1], 84h	;@350E4
	jne	@@2	;@350E8
	push	si	;@350EA
	push	cs	;@350EB
	call	STREAM_GET_INT	;@350EC
	mov	es, word ptr ds:[60EEh]	;@350EF
	mov	word ptr es:[si+2], ax	;@350F3
	push	word ptr es:[si+2]	;@350F7
	call	far ptr PM_0C4C0	;@350FB
	mov	es, word ptr ds:[83AAh]	;@35100
	mov	bx, ax	;@35104
	mov	ax, word ptr es:[bx]	;@35106
	mov	word ptr ds:[68E0h], ax	;@35109
	jmp	@@1	;@3510C
@@2:	cmp	byte ptr [bp-1], 83h	;@3510E
	jne	@@3	;@35112
	push	si	;@35114
	push	cs	;@35115
	call	STREAM_GET_INT	;@35116
	mov	es, word ptr ds:[60EEh]	;@35119
	add	word ptr es:[si], ax	;@3511D
	jmp	@@1	;@35120
@@3:	mov	es, word ptr ds:[60EEh]	;@35122
	mov	ax, word ptr es:[si]	;@35126
	les	bx, dword ptr [bp+8]	;@35129
	mov	word ptr es:[bx+5], ax	;@3512C
	mov	es, word ptr ds:[60EEh]	;@35130
	mov	ax, word ptr es:[si+2]	;@35134
	mov	es, word ptr [bp+0Ah]	;@35138
	mov	word ptr es:[bx+3], ax	;@3513B
	mov	al, byte ptr [bp-1]	;@3513F
	mov	ah, 0	;@35142
	mov	word ptr es:[bx], ax	;@35144
	push	si	;@35147
	push	cs	;@35148
	call	STREAM_GET_INT	;@35149
	les	bx, dword ptr [bp+8]	;@3514C
	mov	word ptr es:[bx+7], ax	;@3514F
	mov	al, byte ptr [bp-1]	;@35153
	mov	ah, 0	;@35156
	mov	word ptr [bp-4], ax	;@35158
	mov	cx, 5	;@3515B
	mov	bx, 4DBh	;@3515E
@@4:	mov	ax, word ptr cs:[bx]	;@35161
	cmp	ax, word ptr [bp-4]	;@35164
	je	@@5	;@35167
	inc	bx	;@35169
	inc	bx	;@3516A
	loop	@@4	;@3516B
	jmp	short @@6	;@3516D
@@5:	jmp	word ptr cs:[bx+0Ah]	;@3516F
	db	56h, 0Eh, 0E8h, 0A5h, 0FEh, 0EBh, 43h, 56h, 0Eh, 0E8h, 0D6h, 0FEh	;@35173
	db	0C4h, 5Eh, 8, 26h, 89h, 57h, 0Bh, 26h, 89h, 47h, 9, 56h, 0Eh, 0E8h
	db	3, 0FEh, 0C4h, 5Eh, 8, 26h, 88h, 47h, 2, 0EBh, 2Ch, 8Bh, 46h, 8
	db	5, 9, 0, 0FFh, 76h, 0Ah, 50h, 56h, 0Eh, 0E8h, 0F5h, 0FEh, 56h
	db	0Eh, 0E8h, 0E6h, 0FDh, 0C4h, 5Eh, 8, 26h, 88h, 47h, 2, 0EBh, 0Fh
	db	56h, 0Eh, 0E8h, 63h, 0FEh, 0F7h, 0D8h, 48h, 0C4h, 5Eh, 8, 26h
	db	89h, 47h, 9
@@6:	pop	si	;@351C4
	mov	sp, bp	;@351C5
	pop	bp	;@351C7
	retf	6	;@351C8
	db	31h, 0, 32h, 0, 33h, 0, 34h, 0, 65h, 0, 83h, 4, 8Ah, 4, 0A8h, 4	;@351CB
	db	0C5h, 4, 8Ah, 4
STREAM_PATCH_LITERAL_O084:	push	bp	;@351DF
	mov	bp, sp	;@351E0
	sub	sp, 6	;@351E2
	push	si	;@351E5
	xor	si, si	;@351E6
	jmp	short @@2	;@351E8
@@1:	mov	al, byte ptr [bp-2]	;@351EA
	push	ax	;@351ED
	push	word ptr ds:[6384h]	;@351EE
	push	cs	;@351F2
	call	STREAM_PUT_BYTE	;@351F3
	inc	si	;@351F6
@@2:	push	si	;@351F7
	call	far ptr PM_0B6EA	;@351F8
	mov	word ptr [bp-2], ax	;@351FD
	cmp	ax, 0FFFFh	;@35200
	jne	@@1	;@35203
	push	word ptr ds:[6384h]	;@35205
	nop	;@35209
	push	cs	;@3520A
	call	STREAM_TELL_O084	;@3520B
	mov	word ptr [bp-4], ax	;@3520E
	mov	es, word ptr ds:[60EEh]	;@35211
	mov	bx, word ptr ds:[6384h]	;@35215
	mov	ax, word ptr es:[bx]	;@35219
	mov	word ptr [bp-6], ax	;@3521C
	push	word ptr ds:[6384h]	;@3521F
	push	word ptr ds:[68CCh]	;@35223
	nop	;@35227
	push	cs	;@35228
	call	STREAM_SEEK_O084	;@35229
	mov	ax, si	;@3522C
	neg	ax	;@3522E
	dec	ax	;@35230
	push	ax	;@35231
	push	word ptr ds:[6384h]	;@35232
	push	cs	;@35236
	call	STREAM_PUT_INT	;@35237
	push	word ptr ds:[6384h]	;@3523A
	push	word ptr [bp-4]	;@3523E
	nop	;@35241
	push	cs	;@35242
	call	STREAM_SEEK_O084	;@35243
	mov	es, word ptr ds:[60EEh]	;@35246
	mov	bx, word ptr ds:[6384h]	;@3524A
	mov	ax, word ptr [bp-6]	;@3524E
	mov	word ptr es:[bx], ax	;@35251
	pop	si	;@35254
	mov	sp, bp	;@35255
	pop	bp	;@35257
	retf	;@35258
READ_STREAM_CHAR_O084:	push	bp	;@35259
	mov	bp, sp	;@3525A
	mov	ax, word ptr ds:[65A7h]	;@3525C
	dec	word ptr ds:[65A7h]	;@3525F
	or	ax, ax	;@35263
	jne	@@1	;@35265
	mov	ax, 0FFFFh	;@35267
	jmp	short @@2	;@3526A
@@1:	mov	bx, word ptr ds:[60C8h]	;@3526C
	dec	bx	;@35270
	shl	bx, 1	;@35271
	push	word ptr [bx+614Ch]	;@35273
	push	cs	;@35277
	call	STREAM_GET_BYTE	;@35278
	mov	ah, 0	;@3527B
@@2:	pop	bp	;@3527D
	retf	;@3527E
STREAM_CREATE_O084:	push	bp	;@3527F
	mov	bp, sp	;@35280
	push	si	;@35282
	push	di	;@35283
	mov	di, word ptr [bp+6]	;@35284
	push	ds	;@35287
	mov	ax, 60EEh	;@35288
	push	ax	;@3528B
	mov	ax, 0Ch	;@3528C
	push	ax	;@3528F
	call	far ptr PM_0BF8F	;@35290
	mov	si, ax	;@35295
	mov	es, word ptr ds:[60EEh]	;@35297
	mov	word ptr es:[si], 0	;@3529B
	mov	word ptr es:[si+2], 0	;@352A0
	or	di, di	;@352A6
	jne	@@1	;@352A8
	push	ds	;@352AA
	mov	ax, 60EEh	;@352AB
	push	ax	;@352AE
	mov	ax, 200h	;@352AF
	push	ax	;@352B2
	call	far ptr PM_0BF8F	;@352B3
	mov	es, word ptr ds:[60EEh]	;@352B8
	mov	word ptr es:[si+0Ah], ax	;@352BC
	mov	bx, word ptr es:[si+0Ah]	;@352C0
	mov	word ptr es:[bx+1FEh], 0	;@352C4
	jmp	short @@2	;@352CB
@@1:	mov	es, word ptr ds:[60EEh]	;@352CD
	mov	ax, word ptr es:[di+0Ah]	;@352D1
	mov	word ptr es:[si+0Ah], ax	;@352D5
@@2:	mov	es, word ptr ds:[60EEh]	;@352D9
	mov	ax, word ptr es:[si+0Ah]	;@352DD
	mov	word ptr es:[si+4], ax	;@352E1
	mov	word ptr es:[si+8], 0	;@352E5
	mov	word ptr es:[si+6], 0	;@352EB
	les	bx, dword ptr [bp+8]	;@352F1
	mov	word ptr es:[bx], si	;@352F4
	pop	di	;@352F7
	pop	si	;@352F8
	pop	bp	;@352F9
	retf	6	;@352FA
STREAM_COPY_STATE_O084:	push	bp	;@352FD
	mov	bp, sp	;@352FE
	push	word ptr ds:[60EEh]	;@35300
	push	word ptr [bp+8]	;@35304
	push	word ptr ds:[60EEh]	;@35307
	push	word ptr [bp+6]	;@3530B
	mov	cx, 0Ch	;@3530E
	call	far ptr PM_BCC_RUNTIME_COPY	;@35311
	pop	bp	;@35316
	retf	4	;@35317
STREAM_SEEK_O084:	push	bp	;@3531A
	mov	bp, sp	;@3531B
	dec	sp	;@3531D
	dec	sp	;@3531E
	push	si	;@3531F
	push	di	;@35320
	mov	si, word ptr [bp+8]	;@35321
	mov	es, word ptr ds:[60EEh]	;@35324
	mov	word ptr es:[si], 0	;@35328
	mov	word ptr es:[si+2], 0FFFFh	;@3532D
	mov	ax, word ptr es:[si+8]	;@35333
	mov	bx, 1FEh	;@35337
	cwd	;@3533A
	idiv	bx	;@3533B
	mov	di, ax	;@3533D
	mov	ax, word ptr [bp+6]	;@3533F
	mov	word ptr es:[si+8], ax	;@35342
	cwd	;@35346
	idiv	bx	;@35347
	mov	word ptr [bp-2], ax	;@35349
	mov	ax, word ptr [bp+6]	;@3534C
	cwd	;@3534F
	idiv	bx	;@35350
	mov	word ptr es:[si+6], dx	;@35352
	cmp	di, word ptr [bp-2]	;@35356
	jle	@@3	;@35359
	xor	di, di	;@3535B
	mov	ax, word ptr es:[si+0Ah]	;@3535D
	mov	word ptr es:[si+4], ax	;@35361
	jmp	short @@3	;@35365
@@1:	mov	es, word ptr ds:[60EEh]	;@35367
	mov	bx, word ptr es:[si+4]	;@3536B
	cmp	word ptr es:[bx+1FEh], 0	;@3536F
	jne	@@2	;@35375
	push	ds	;@35377
	mov	ax, 60EEh	;@35378
	push	ax	;@3537B
	mov	ax, 200h	;@3537C
	push	ax	;@3537F
	call	far ptr PM_0BF8F	;@35380
	mov	es, word ptr ds:[60EEh]	;@35385
	mov	bx, word ptr es:[si+4]	;@35389
	mov	word ptr es:[bx+1FEh], ax	;@3538D
	mov	bx, word ptr es:[si+4]	;@35392
	mov	bx, word ptr es:[bx+1FEh]	;@35396
	mov	word ptr es:[bx+1FEh], 0	;@3539B
@@2:	mov	es, word ptr ds:[60EEh]	;@353A2
	mov	bx, word ptr es:[si+4]	;@353A6
	mov	ax, word ptr es:[bx+1FEh]	;@353AA
	mov	word ptr es:[si+4], ax	;@353AF
	inc	di	;@353B3
@@3:	cmp	word ptr [bp-2], di	;@353B4
	jg	@@1	;@353B7
	pop	di	;@353B9
	pop	si	;@353BA
	mov	sp, bp	;@353BB
	pop	bp	;@353BD
	retf	4	;@353BE
STREAM_TELL_O084:	push	bp	;@353C1
	mov	bp, sp	;@353C2
	push	si	;@353C4
	mov	si, word ptr [bp+6]	;@353C5
	mov	es, word ptr ds:[60EEh]	;@353C8
	mov	ax, word ptr es:[si+8]	;@353CC
	pop	si	;@353D0
	pop	bp	;@353D1
	retf	2	;@353D2
STREAM_PUT_TOKEN_O084:	push	bp	;@353D5
	mov	bp, sp	;@353D6
	push	word ptr [bp+8]	;@353D8
	push	word ptr [bp+6]	;@353DB
	push	word ptr [bp+0Ah]	;@353DE
	push	cs	;@353E1
	call	STREAM_ENCODE_TOKEN	;@353E2
	pop	bp	;@353E5
	retf	6	;@353E6
STREAM_GET_TOKEN_O084:	push	bp	;@353E9
	mov	bp, sp	;@353EA
	push	word ptr [bp+8]	;@353EC
	push	word ptr [bp+6]	;@353EF
	push	word ptr [bp+0Ah]	;@353F2
	push	cs	;@353F5
	call	STREAM_DECODE_TOKEN	;@353F6
	pop	bp	;@353F9
	retf	6	;@353FA
BCC_PARSE_PUSH_O084:	push	bp	;@353FD
	mov	bp, sp	;@353FE
	push	si	;@35400
	mov	si, word ptr [bp+6]	;@35401
	mov	bx, si	;@35404
	shl	bx, 1	;@35406
	push	word ptr [bx+663Ah]	;@35408
	xor	ax, ax	;@3540C
	push	ax	;@3540E
	push	cs	;@3540F
	call	STREAM_SEEK_O084	;@35410
	mov	byte ptr ds:[6156h], 1	;@35413
	mov	bx, si	;@35418
	shl	bx, 1	;@3541A
	mov	ax, word ptr [bx+663Ah]	;@3541C
	mov	word ptr ds:[6384h], ax	;@35420
	mov	bx, si	;@35423
	shl	bx, 1	;@35425
	push	word ptr [bx+663Ah]	;@35427
	push	ds	;@3542B
	mov	ax, 659Eh	;@3542C
	push	ax	;@3542F
	push	cs	;@35430
	call	STREAM_PUT_TOKEN_O084	;@35431
	mov	bx, si	;@35434
	shl	bx, 1	;@35436
	push	word ptr [bx+663Ah]	;@35438
	push	ds	;@3543C
	mov	ax, 847Ch	;@3543D
	push	ax	;@35440
	push	cs	;@35441
	call	STREAM_PUT_TOKEN_O084	;@35442
	pop	si	;@35445
	pop	bp	;@35446
	retf	2	;@35447
BCC_PARSE_POP_O084:	push	bp	;@3544A
	mov	bp, sp	;@3544B
	push	si	;@3544D
	mov	si, word ptr [bp+6]	;@3544E
	cmp	byte ptr ds:[637Ch], 0	;@35451
	je	@@1	;@35456
	push	cs	;@35458
	call	STREAM_PATCH_LITERAL_O084	;@35459
@@1:	cmp	word ptr ds:[847Ch], 34h	;@3545C
	jne	@@2	;@35461
	call	far ptr PM_0B6E5	;@35463
	push	cs	;@35468
	call	STREAM_PATCH_LITERAL_O084	;@35469
@@2:	push	word ptr ds:[6384h]	;@3546C
	push	cs	;@35470
	call	STREAM_PUT_END_O084	;@35471
	inc	word ptr ds:[60C8h]	;@35474
	mov	bx, si	;@35478
	shl	bx, 1	;@3547A
	mov	ax, word ptr [bx+663Ah]	;@3547C
	mov	bx, word ptr ds:[60C8h]	;@35480
	dec	bx	;@35484
	shl	bx, 1	;@35485
	mov	word ptr [bx+614Ch], ax	;@35487
	mov	bx, si	;@3548B
	shl	bx, 1	;@3548D
	push	word ptr [bx+663Ah]	;@3548F
	xor	ax, ax	;@35493
	push	ax	;@35495
	push	cs	;@35496
	call	STREAM_SEEK_O084	;@35497
	mov	bx, si	;@3549A
	shl	bx, 1	;@3549C
	push	word ptr [bx+663Ah]	;@3549E
	push	ds	;@354A2
	mov	ax, 659Eh	;@354A3
	push	ax	;@354A6
	push	cs	;@354A7
	call	STREAM_GET_TOKEN_O084	;@354A8
	mov	ax, word ptr ds:[659Eh]	;@354AB
	mov	word ptr ds:[60DEh], ax	;@354AE
	mov	bx, si	;@354B1
	shl	bx, 1	;@354B3
	push	word ptr [bx+663Ah]	;@354B5
	push	ds	;@354B9
	mov	ax, 847Ch	;@354BA
	push	ax	;@354BD
	push	cs	;@354BE
	call	STREAM_GET_TOKEN_O084	;@354BF
	pop	si	;@354C2
	pop	bp	;@354C3
	retf	2	;@354C4
BCC_PARSE_BEGIN_O084:	push	bp	;@354C7
	mov	bp, sp	;@354C8
	push	si	;@354CA
	xor	si, si	;@354CB
	jmp	short @@3	;@354CD
@@1:	mov	bx, si	;@354CF
	shl	bx, 1	;@354D1
	mov	ax, word ptr [bx+614Ch]	;@354D3
	mov	bx, word ptr [bp+6]	;@354D7
	shl	bx, 1	;@354DA
	cmp	ax, word ptr [bx+663Ah]	;@354DC
	jne	@@2	;@354E0
	mov	al, 0	;@354E2
	jmp	short @@4	;@354E4
@@2:	inc	si	;@354E6
@@3:	cmp	si, word ptr ds:[60C8h]	;@354E7
	jb	@@1	;@354EB
	mov	al, 1	;@354ED
@@4:	pop	si	;@354EF
	pop	bp	;@354F0
	retf	2	;@354F1
O084	ends

G354F4	segment byte public 'CODE'
	db	0D9h, 3, 0EDh, 2, 50h, 1, 47h, 0, 76h, 7, 93h, 6, 24h, 6, 0C6h	;@354F4
	db	5, 0A3h, 5, 0Bh, 5, 0Eh, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G354F4	ends
	end
