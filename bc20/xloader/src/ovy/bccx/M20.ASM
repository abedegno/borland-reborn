	.286p
	locals
S0000	segment at 0
	org	2C9h
PM_002C9	label	far
	org	2CDh
PM_002CD	label	far
	org	2D2h
PM_002D2	label	far
	org	2D7h
PM_002D7	label	far
	org	36Ch
PM_0036C	label	far
	org	38Bh
PM_0038B	label	far
	org	3A9h
PM_003A9	label	far
	org	3E3h
PM_003E3	label	far
	org	402h
PM_BCC_RUNTIME_COPY	label	far
S0000	ends
S0010	segment at 10h
	org	1D7Bh
PM_01E7B	label	far
	org	2100h
PM_02200	label	far
	org	225Dh
PM_0235D	label	far
	org	2A85h
PM_02B85	label	far
	org	2DEEh
PM_02EEE	label	far
	org	2E02h
PM_02F02	label	far
	org	2E11h
PM_02F11	label	far
	org	5102h
PM_05202	label	far
	org	5129h
PM_05229	label	far
S0010	ends
S0020	segment at 20h
	org	0C6h
PM_005D6	label	far
	org	16Fh
PM_0067F	label	far
S0020	ends
S0028	segment at 28h
	org	0F3h
PM_00603	label	far
	org	0FEh
PM_0060E	label	far
	org	10Fh
PM_0061F	label	far
S0028	ends
S0050	segment at 50h
	org	6
PM_05D96	label	far
S0050	ends
S0060	segment at 60h
	org	10Fh
PM_0606F	label	far
	org	143h
PM_060A3	label	far
	org	171h
PM_060D1	label	far
	org	19Fh
PM_060FF	label	far
S0060	ends
S0078	segment at 78h
	org	0Bh
PM_0613B	label	far
S0078	ends
S0098	segment at 98h
	org	3Bh
PM_07A9B	label	far
S0098	ends
S0110	segment at 110h
	org	9
PM_0A709	label	far
S0110	ends
S0118	segment at 118h
	org	0Ah
PM_0A70A	label	far
S0118	ends
S0120	segment at 120h
	org	4
PM_0A764	label	far
S0120	ends
S0128	segment at 128h
	org	0Fh
PM_0A76F	label	far
S0128	ends
S0150	segment at 150h
	org	5
PM_0AA35	label	far
S0150	ends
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
S01F8	segment at 1F8h
	org	20h
PM_0ACD0	label	far
	org	2Ah
PM_0ACDA_1F8	label	far
	org	3Eh
PM_0ACEE	label	far
S01F8	ends
S0210	segment at 210h
	org	25h
PM_0AD15	label	far
	org	2Fh
PM_0AD1F	label	far
S0210	ends
S0238	segment at 238h
	org	0F2h
PM_0AE82	label	far
S0238	ends
S0288	segment at 288h
	org	2Ah
PM_0AECA	label	far
	org	2Fh
PM_0AECF	label	far
	org	3Eh
PM_0AEDE	label	far
	org	4Dh
PM_0AEED	label	far
	org	52h
PM_0AEF2	label	far
S0288	ends
S02A0	segment at 2A0h
	org	20h
PM_0B170_2A0	label	far
	org	25h
PM_0B175_2A0	label	far
	org	48h
PM_0B198	label	far
	org	4Dh
PM_0B19D	label	far
S02A0	ends
S02B8	segment at 2B8h
	org	20h
PM_0B250_2B8	label	far
S02B8	ends
S02D8	segment at 2D8h
	org	20h
PM_0B3A0	label	far
	org	43h
PM_0B3C3	label	far
	org	48h
PM_0B3C8	label	far
	org	6Bh
PM_0B3EB	label	far
	org	98h
PM_0B418	label	far
	org	0A2h
PM_0B422	label	far
	org	0ACh
PM_0B42C	label	far
	org	0B1h
PM_0B431	label	far
	org	0BBh
PM_0B43B	label	far
	org	0C5h
PM_0B445	label	far
	org	0CFh
PM_0B44F	label	far
S02D8	ends
S0340	segment at 340h
	org	20h
PM_0B6F0	label	far
S0340	ends
S0350	segment at 350h
	org	43h
PM_0B723_350	label	far
	org	66h
PM_0B746	label	far
S0350	ends
S0358	segment at 358h
	org	34h
PM_0B714	label	far
	org	43h
PM_0B723	label	far
S0358	ends
S0360	segment at 360h
	org	2Ah
PM_0B70A	label	far
S0360	ends
S0368	segment at 368h
	org	25h
PM_0B705_368	label	far
S0368	ends
S0370	segment at 370h
	org	2Ah
PM_0B75A	label	far
S0370	ends
S03E0	segment at 3E0h
	org	25h
PM_0BF85	label	far
	org	2Fh
PM_0BF8F	label	far
	org	34h
PM_0BF94	label	far
S03E0	ends
S03F0	segment at 3F0h
	org	20h
PM_0BFB0	label	far
S03F0	ends
S0528	segment at 528h
	org	2Ah
PM_0C52A	label	far
S0528	ends

O099	segment para public 'CODE'
	assume	cs:O099
FOLD_ADD_SIGNED_O099:	push	bp	;@3E7C0
	mov	bp, sp	;@3E7C1
	mov	dx, word ptr [bp+0Ch]	;@3E7C3
	mov	ax, word ptr [bp+0Ah]	;@3E7C6
	add	ax, word ptr [bp+6]	;@3E7C9
	adc	dx, word ptr [bp+8]	;@3E7CC
	pop	bp	;@3E7CF
	retf	8	;@3E7D0
FOLD_ADD_UNSIGNED_O099:	push	bp	;@3E7D3
	mov	bp, sp	;@3E7D4
	mov	dx, word ptr [bp+0Ch]	;@3E7D6
	mov	ax, word ptr [bp+0Ah]	;@3E7D9
	add	ax, word ptr [bp+6]	;@3E7DC
	adc	dx, word ptr [bp+8]	;@3E7DF
	pop	bp	;@3E7E2
	retf	8	;@3E7E3
FOLD_SUB_SIGNED_O099:	push	bp	;@3E7E6
	mov	bp, sp	;@3E7E7
	mov	dx, word ptr [bp+0Ch]	;@3E7E9
	mov	ax, word ptr [bp+0Ah]	;@3E7EC
	sub	ax, word ptr [bp+6]	;@3E7EF
	sbb	dx, word ptr [bp+8]	;@3E7F2
	pop	bp	;@3E7F5
	retf	8	;@3E7F6
FOLD_SUB_UNSIGNED_O099:	push	bp	;@3E7F9
	mov	bp, sp	;@3E7FA
	mov	dx, word ptr [bp+0Ch]	;@3E7FC
	mov	ax, word ptr [bp+0Ah]	;@3E7FF
	sub	ax, word ptr [bp+6]	;@3E802
	sbb	dx, word ptr [bp+8]	;@3E805
	pop	bp	;@3E808
	retf	8	;@3E809
FOLD_MUL_SIGNED_O099:	push	bp	;@3E80C
	mov	bp, sp	;@3E80D
	mov	cx, word ptr [bp+0Ch]	;@3E80F
	mov	bx, word ptr [bp+0Ah]	;@3E812
	mov	dx, word ptr [bp+8]	;@3E815
	mov	ax, word ptr [bp+6]	;@3E818
	call	far ptr PM_003A9	;@3E81B
	pop	bp	;@3E820
	retf	8	;@3E821
FOLD_MUL_UNSIGNED_O099:	push	bp	;@3E824
	mov	bp, sp	;@3E825
	mov	cx, word ptr [bp+0Ch]	;@3E827
	mov	bx, word ptr [bp+0Ah]	;@3E82A
	mov	dx, word ptr [bp+8]	;@3E82D
	mov	ax, word ptr [bp+6]	;@3E830
	call	far ptr PM_003A9	;@3E833
	pop	bp	;@3E838
	retf	8	;@3E839
FOLD_DIV_SIGNED_O099:	push	bp	;@3E83C
	mov	bp, sp	;@3E83D
	mov	ax, word ptr [bp+6]	;@3E83F
	or	ax, word ptr [bp+8]	;@3E842
	jne	@@1	;@3E845
	mov	dx, word ptr [bp+0Ch]	;@3E847
	mov	ax, word ptr [bp+0Ah]	;@3E84A
	jmp	short @@2	;@3E84D
@@1:	push	word ptr [bp+8]	;@3E84F
	push	word ptr [bp+6]	;@3E852
	push	word ptr [bp+0Ch]	;@3E855
	push	word ptr [bp+0Ah]	;@3E858
	call	far ptr PM_002C9	;@3E85B
@@2:	pop	bp	;@3E860
	retf	8	;@3E861
FOLD_DIV_UNSIGNED_O099:	push	bp	;@3E864
	mov	bp, sp	;@3E865
	mov	ax, word ptr [bp+6]	;@3E867
	or	ax, word ptr [bp+8]	;@3E86A
	jne	@@1	;@3E86D
	mov	dx, word ptr [bp+0Ch]	;@3E86F
	mov	ax, word ptr [bp+0Ah]	;@3E872
	jmp	short @@2	;@3E875
@@1:	push	word ptr [bp+8]	;@3E877
	push	word ptr [bp+6]	;@3E87A
	push	word ptr [bp+0Ch]	;@3E87D
	push	word ptr [bp+0Ah]	;@3E880
	call	far ptr PM_002CD	;@3E883
@@2:	pop	bp	;@3E888
	retf	8	;@3E889
FOLD_MOD_SIGNED_O099:	push	bp	;@3E88C
	mov	bp, sp	;@3E88D
	push	word ptr [bp+8]	;@3E88F
	push	word ptr [bp+6]	;@3E892
	push	word ptr [bp+0Ch]	;@3E895
	push	word ptr [bp+0Ah]	;@3E898
	call	far ptr PM_002D2	;@3E89B
	pop	bp	;@3E8A0
	retf	8	;@3E8A1
FOLD_MOD_UNSIGNED_O099:	push	bp	;@3E8A4
	mov	bp, sp	;@3E8A5
	mov	ax, word ptr [bp+6]	;@3E8A7
	or	ax, word ptr [bp+8]	;@3E8AA
	jne	@@1	;@3E8AD
	xor	dx, dx	;@3E8AF
	xor	ax, ax	;@3E8B1
	jmp	short @@2	;@3E8B3
@@1:	push	word ptr [bp+8]	;@3E8B5
	push	word ptr [bp+6]	;@3E8B8
	push	word ptr [bp+0Ch]	;@3E8BB
	push	word ptr [bp+0Ah]	;@3E8BE
	call	far ptr PM_002D7	;@3E8C1
@@2:	pop	bp	;@3E8C6
	retf	8	;@3E8C7
FOLD_AND_LONG_O099:	push	bp	;@3E8CA
	mov	bp, sp	;@3E8CB
	mov	dx, word ptr [bp+0Ch]	;@3E8CD
	mov	ax, word ptr [bp+0Ah]	;@3E8D0
	and	ax, word ptr [bp+6]	;@3E8D3
	and	dx, word ptr [bp+8]	;@3E8D6
	pop	bp	;@3E8D9
	retf	8	;@3E8DA
FOLD_OR_LONG_O099:	push	bp	;@3E8DD
	mov	bp, sp	;@3E8DE
	mov	dx, word ptr [bp+0Ch]	;@3E8E0
	mov	ax, word ptr [bp+0Ah]	;@3E8E3
	or	ax, word ptr [bp+6]	;@3E8E6
	or	dx, word ptr [bp+8]	;@3E8E9
	pop	bp	;@3E8EC
	retf	8	;@3E8ED
FOLD_XOR_LONG_O099:	push	bp	;@3E8F0
	mov	bp, sp	;@3E8F1
	mov	dx, word ptr [bp+0Ch]	;@3E8F3
	mov	ax, word ptr [bp+0Ah]	;@3E8F6
	xor	ax, word ptr [bp+6]	;@3E8F9
	xor	dx, word ptr [bp+8]	;@3E8FC
	pop	bp	;@3E8FF
	retf	8	;@3E900
FOLD_SHIFT_SIGNED_O099:	push	bp	;@3E903
	mov	bp, sp	;@3E904
	cmp	word ptr [bp+8], 0	;@3E906
	jg	@@2	;@3E90A
	jl	@@1	;@3E90C
	cmp	word ptr [bp+6], 0	;@3E90E
	jae	@@2	;@3E912
@@1:	mov	cl, byte ptr [bp+6]	;@3E914
	neg	cl	;@3E917
	mov	dx, word ptr [bp+0Ch]	;@3E919
	mov	ax, word ptr [bp+0Ah]	;@3E91C
	call	far ptr PM_0038B	;@3E91F
	jmp	short @@3	;@3E924
@@2:	mov	dx, word ptr [bp+0Ch]	;@3E926
	mov	ax, word ptr [bp+0Ah]	;@3E929
	mov	cl, byte ptr [bp+6]	;@3E92C
	call	far ptr PM_0036C	;@3E92F
@@3:	pop	bp	;@3E934
	retf	8	;@3E935
FOLD_SHIFT_UNSIGNED_O099:	push	bp	;@3E938
	mov	bp, sp	;@3E939
	cmp	word ptr [bp+8], 0	;@3E93B
	jg	@@2	;@3E93F
	jl	@@1	;@3E941
	cmp	word ptr [bp+6], 0	;@3E943
	jae	@@2	;@3E947
@@1:	mov	cl, byte ptr [bp+6]	;@3E949
	neg	cl	;@3E94C
	mov	dx, word ptr [bp+0Ch]	;@3E94E
	mov	ax, word ptr [bp+0Ah]	;@3E951
	call	far ptr PM_003E3	;@3E954
	jmp	short @@3	;@3E959
@@2:	mov	dx, word ptr [bp+0Ch]	;@3E95B
	mov	ax, word ptr [bp+0Ah]	;@3E95E
	mov	cl, byte ptr [bp+6]	;@3E961
	call	far ptr PM_0036C	;@3E964
@@3:	pop	bp	;@3E969
	retf	8	;@3E96A
COMPARE_SIGNED_LONG:	push	bp	;@3E96D
	mov	bp, sp	;@3E96E
	mov	ax, word ptr [bp+0Ch]	;@3E970
	mov	dx, word ptr [bp+0Ah]	;@3E973
	cmp	ax, word ptr [bp+8]	;@3E976
	jne	@@1	;@3E979
	cmp	dx, word ptr [bp+6]	;@3E97B
	jne	@@1	;@3E97E
	xor	ax, ax	;@3E980
	jmp	short @@4	;@3E982
@@1:	mov	ax, word ptr [bp+0Ch]	;@3E984
	mov	dx, word ptr [bp+0Ah]	;@3E987
	cmp	ax, word ptr [bp+8]	;@3E98A
	jg	@@3	;@3E98D
	jl	@@2	;@3E98F
	cmp	dx, word ptr [bp+6]	;@3E991
	jae	@@3	;@3E994
@@2:	mov	ax, 0FFFFh	;@3E996
	jmp	short @@4	;@3E999
@@3:	mov	ax, 1	;@3E99B
@@4:	pop	bp	;@3E99E
	retf	8	;@3E99F
COMPARE_UNSIGNED_LONG:	push	bp	;@3E9A2
	mov	bp, sp	;@3E9A3
	mov	ax, word ptr [bp+0Ch]	;@3E9A5
	mov	dx, word ptr [bp+0Ah]	;@3E9A8
	cmp	ax, word ptr [bp+8]	;@3E9AB
	jne	@@1	;@3E9AE
	cmp	dx, word ptr [bp+6]	;@3E9B0
	jne	@@1	;@3E9B3
	xor	ax, ax	;@3E9B5
	jmp	short @@4	;@3E9B7
@@1:	mov	ax, word ptr [bp+0Ch]	;@3E9B9
	mov	dx, word ptr [bp+0Ah]	;@3E9BC
	cmp	ax, word ptr [bp+8]	;@3E9BF
	ja	@@3	;@3E9C2
	jb	@@2	;@3E9C4
	cmp	dx, word ptr [bp+6]	;@3E9C6
	jae	@@3	;@3E9C9
@@2:	mov	ax, 0FFFFh	;@3E9CB
	jmp	short @@4	;@3E9CE
@@3:	mov	ax, 1	;@3E9D0
@@4:	pop	bp	;@3E9D3
	retf	8	;@3E9D4
NO_REAL_FOLD_O099:	push	bp	;@3E9D7
	mov	bp, sp	;@3E9D8
	pop	bp	;@3E9DA
	retf	8	;@3E9DB
POWER_OF_TWO_SHIFT:	inc	bp	;@3E9DE
	push	bp	;@3E9DF
	mov	bp, sp	;@3E9E0
	push	si	;@3E9E2
	xor	si, si	;@3E9E3
	jmp	short @@2	;@3E9E5
@@1:	mov	ax, word ptr [bp+0Eh]	;@3E9E7
	mov	dx, word ptr [bp+0Ch]	;@3E9EA
	sar	ax, 1	;@3E9ED
	rcr	dx, 1	;@3E9EF
	mov	word ptr [bp+0Eh], ax	;@3E9F1
	mov	word ptr [bp+0Ch], dx	;@3E9F4
	inc	si	;@3E9F7
@@2:	cmp	word ptr [bp+0Eh], 0	;@3E9F8
	jl	@@4	;@3E9FC
	jg	@@3	;@3E9FE
	cmp	word ptr [bp+0Ch], 0	;@3EA00
	jbe	@@4	;@3EA04
@@3:	mov	ax, word ptr [bp+0Ch]	;@3EA06
	and	ax, 1	;@3EA09
	or	ax, 0	;@3EA0C
	je	@@1	;@3EA0F
@@4:	cmp	word ptr [bp+0Eh], 0	;@3EA11
	jne	@@5	;@3EA15
	cmp	word ptr [bp+0Ch], 1	;@3EA17
	jne	@@5	;@3EA1B
	mov	ax, 1	;@3EA1D
	jmp	short @@6	;@3EA20
@@5:	xor	ax, ax	;@3EA22
@@6:	les	bx, dword ptr [bp+8]	;@3EA24
	mov	byte ptr es:[bx], al	;@3EA27
	les	bx, dword ptr [bp+4]	;@3EA2A
	mov	word ptr es:[bx], si	;@3EA2D
	pop	si	;@3EA30
	pop	bp	;@3EA31
	dec	bp	;@3EA32
	ret	0Ch	;@3EA33
CONSTANT_TRUTH_VALUE_O099:	push	bp	;@3EA36
	mov	bp, sp	;@3EA37
	sub	sp, 0Ah	;@3EA39
	push	si	;@3EA3C
	mov	si, word ptr [bp+6]	;@3EA3D
	or	si, si	;@3EA40
	je	@@7	;@3EA42
	mov	es, word ptr ds:[83A2h]	;@3EA44
	cmp	word ptr es:[si], 2	;@3EA48
	jne	@@3	;@3EA4C
	mov	ax, word ptr es:[si+0Ah]	;@3EA4E
	or	ax, word ptr es:[si+0Ch]	;@3EA52
	jne	@@2	;@3EA56
@@1:	xor	ax, ax	;@3EA58
	jmp	short @@8	;@3EA5A
@@2:	jmp	short @@6	;@3EA5C
@@3:	mov	es, word ptr ds:[83A2h]	;@3EA5E
	cmp	word ptr es:[si], 3	;@3EA62
	jne	@@5	;@3EA66
	push	ss	;@3EA68
	lea	ax, [bp-0Ah]	;@3EA69
	push	ax	;@3EA6C
	push	word ptr ds:[83A2h]	;@3EA6D
	mov	ax, si	;@3EA71
	add	ax, 0Ah	;@3EA73
	push	ax	;@3EA76
	mov	ax, 0Ah	;@3EA77
	push	ax	;@3EA7A
	call	far ptr PM_0AAA3	;@3EA7B
	push	ss	;@3EA80
	lea	ax, [bp-0Ah]	;@3EA81
	push	ax	;@3EA84
	push	ds	;@3EA85
	mov	ax, 9CDh	;@3EA86
	push	ax	;@3EA89
	call	far ptr PM_05D96	;@3EA8A
	or	ax, ax	;@3EA8F
	jne	@@4	;@3EA91
	jmp	@@1	;@3EA93
@@4:	jmp	short @@6	;@3EA95
@@5:	mov	es, word ptr ds:[83A2h]	;@3EA97
	cmp	word ptr es:[si], 32h	;@3EA9B
	jne	@@7	;@3EA9F
	mov	bx, word ptr es:[si+0Ah]	;@3EAA1
	cmp	word ptr es:[bx], 1	;@3EAA5
	jne	@@7	;@3EAA9
@@6:	mov	ax, 1	;@3EAAB
	jmp	short @@8	;@3EAAE
@@7:	mov	ax, 2	;@3EAB0
@@8:	pop	si	;@3EAB3
	mov	sp, bp	;@3EAB4
	pop	bp	;@3EAB6
	retf	2	;@3EAB7
REPLACE_WITH_INT_CONSTANT:	inc	bp	;@3EABA
	push	bp	;@3EABB
	mov	bp, sp	;@3EABC
	dec	sp	;@3EABE
	dec	sp	;@3EABF
	push	word ptr ds:[60E4h]	;@3EAC0
	push	word ptr [bp+8]	;@3EAC4
	push	word ptr [bp+6]	;@3EAC7
	call	far ptr PM_0B445	;@3EACA
	mov	word ptr [bp-2], ax	;@3EACF
	push	word ptr [bp+4]	;@3EAD2
	call	far ptr PM_0B3C3	;@3EAD5
	mov	ax, word ptr [bp-2]	;@3EADA
	mov	sp, bp	;@3EADD
	pop	bp	;@3EADF
	dec	bp	;@3EAE0
	ret	6	;@3EAE1
REPLACE_WITH_TYPED_CONSTANT:	inc	bp	;@3EAE4
	push	bp	;@3EAE5
	mov	bp, sp	;@3EAE6
	dec	sp	;@3EAE8
	dec	sp	;@3EAE9
	push	si	;@3EAEA
	mov	si, word ptr [bp+4]	;@3EAEB
	mov	es, word ptr ds:[83A2h]	;@3EAEE
	push	word ptr es:[si+8]	;@3EAF2
	push	word ptr [bp+8]	;@3EAF6
	push	word ptr [bp+6]	;@3EAF9
	call	far ptr PM_0B445	;@3EAFC
	mov	word ptr [bp-2], ax	;@3EB01
	push	si	;@3EB04
	call	far ptr PM_0B3C3	;@3EB05
	mov	ax, word ptr [bp-2]	;@3EB0A
	pop	si	;@3EB0D
	mov	sp, bp	;@3EB0E
	pop	bp	;@3EB10
	dec	bp	;@3EB11
	ret	6	;@3EB12
REPLACE_WITH_LEFT:	inc	bp	;@3EB15
	push	bp	;@3EB16
	mov	bp, sp	;@3EB17
	dec	sp	;@3EB19
	dec	sp	;@3EB1A
	push	si	;@3EB1B
	mov	si, word ptr [bp+4]	;@3EB1C
	mov	es, word ptr ds:[83A2h]	;@3EB1F
	mov	ax, word ptr es:[si+0Ah]	;@3EB23
	mov	word ptr [bp-2], ax	;@3EB27
	push	word ptr es:[si+0Ch]	;@3EB2A
	call	far ptr PM_0B3C3	;@3EB2E
	push	si	;@3EB33
	call	far ptr PM_0B3EB	;@3EB34
	mov	ax, word ptr [bp-2]	;@3EB39
	pop	si	;@3EB3C
	mov	sp, bp	;@3EB3D
	pop	bp	;@3EB3F
	dec	bp	;@3EB40
	ret	2	;@3EB41
NEGATE_CONSTANT:	inc	bp	;@3EB44
	push	bp	;@3EB45
	mov	bp, sp	;@3EB46
	sub	sp, 0Ah	;@3EB48
	push	si	;@3EB4B
	mov	si, word ptr [bp+4]	;@3EB4C
	mov	es, word ptr ds:[83A2h]	;@3EB4F
	cmp	word ptr es:[si], 2	;@3EB53
	jne	@@1	;@3EB57
	mov	ax, word ptr es:[si+0Ch]	;@3EB59
	mov	dx, word ptr es:[si+0Ah]	;@3EB5D
	neg	ax	;@3EB61
	neg	dx	;@3EB63
	sbb	ax, 0	;@3EB65
	push	ax	;@3EB68
	push	dx	;@3EB69
	mov	bx, word ptr es:[si+8]	;@3EB6A
	mov	es, word ptr ds:[65B6h]	;@3EB6E
	push	word ptr es:[bx]	;@3EB72
	call	dword ptr ds:[830Ch]	;@3EB75
	mov	es, word ptr ds:[83A2h]	;@3EB79
	mov	word ptr es:[si+0Ch], dx	;@3EB7D
	mov	word ptr es:[si+0Ah], ax	;@3EB81
	jmp	short @@2	;@3EB85
@@1:	mov	es, word ptr ds:[83A2h]	;@3EB87
	cmp	word ptr es:[si], 3	;@3EB8B
	jne	@@2	;@3EB8F
	push	ss	;@3EB91
	lea	ax, [bp-0Ah]	;@3EB92
	push	ax	;@3EB95
	push	word ptr ds:[83A2h]	;@3EB96
	mov	ax, si	;@3EB9A
	add	ax, 0Ah	;@3EB9C
	push	ax	;@3EB9F
	mov	ax, 0Ah	;@3EBA0
	push	ax	;@3EBA3
	call	far ptr PM_0AAA3	;@3EBA4
	xor	word ptr [bp-2], 8000h	;@3EBA9
	push	word ptr ds:[83A2h]	;@3EBAE
	mov	ax, si	;@3EBB2
	add	ax, 0Ah	;@3EBB4
	push	ax	;@3EBB7
	push	ss	;@3EBB8
	lea	ax, [bp-0Ah]	;@3EBB9
	push	ax	;@3EBBC
	mov	ax, 0Ah	;@3EBBD
	push	ax	;@3EBC0
	call	far ptr PM_0AAA3	;@3EBC1
@@2:	pop	si	;@3EBC6
	mov	sp, bp	;@3EBC7
	pop	bp	;@3EBC9
	dec	bp	;@3EBCA
	ret	2	;@3EBCB
WRAP_IN_UNARY_NODE:	inc	bp	;@3EBCE
	push	bp	;@3EBCF
	mov	bp, sp	;@3EBD0
	push	si	;@3EBD2
	push	di	;@3EBD3
	mov	di, word ptr [bp+4]	;@3EBD4
	call	far ptr PM_0B422	;@3EBD7
	mov	si, ax	;@3EBDC
	push	word ptr ds:[83A2h]	;@3EBDE
	push	si	;@3EBE2
	push	word ptr ds:[83A2h]	;@3EBE3
	push	di	;@3EBE7
	mov	cx, 1Ah	;@3EBE8
	call	far ptr PM_BCC_RUNTIME_COPY	;@3EBEB
	mov	es, word ptr ds:[83A2h]	;@3EBF0
	mov	ax, word ptr [bp+6]	;@3EBF4
	mov	word ptr es:[si], ax	;@3EBF7
	mov	word ptr es:[si+0Ah], di	;@3EBFA
	mov	word ptr es:[si+0Ch], 0	;@3EBFE
	mov	ax, si	;@3EC04
	pop	di	;@3EC06
	pop	si	;@3EC07
	pop	bp	;@3EC08
	dec	bp	;@3EC09
	ret	4	;@3EC0A
SIMPLIFY_CALL:	inc	bp	;@3EC0D
	push	bp	;@3EC0E
	mov	bp, sp	;@3EC0F
	dec	sp	;@3EC11
	dec	sp	;@3EC12
	push	si	;@3EC13
	push	di	;@3EC14
	mov	si, word ptr [bp+4]	;@3EC15
	mov	es, word ptr ds:[83A2h]	;@3EC18
	push	word ptr es:[si+0Ah]	;@3EC1C
	mov	ax, 4	;@3EC20
	push	ax	;@3EC23
	mov	ax, 2	;@3EC24
	push	ax	;@3EC27
	call	SIMPLIFY_NODE	;@3EC28
	mov	es, word ptr ds:[83A2h]	;@3EC2B
	mov	word ptr es:[si+0Ah], ax	;@3EC2F
	mov	bx, word ptr es:[si+0Ah]	;@3EC33
	cmp	word ptr es:[bx], 0	;@3EC37
	jne	@@1	;@3EC3B
	mov	ax, 1	;@3EC3D
	jmp	short @@2	;@3EC40
@@1:	xor	ax, ax	;@3EC42
@@2:	mov	byte ptr [bp-1], al	;@3EC44
	mov	es, word ptr ds:[83A2h]	;@3EC47
	mov	di, word ptr es:[si+0Ch]	;@3EC4B
	jmp	short @@7	;@3EC4F
@@3:	mov	es, word ptr ds:[83A2h]	;@3EC51
	push	word ptr es:[di+0Ch]	;@3EC55
	mov	ax, 4	;@3EC59
	push	ax	;@3EC5C
	mov	ax, 1	;@3EC5D
	push	ax	;@3EC60
	call	SIMPLIFY_NODE	;@3EC61
	mov	es, word ptr ds:[83A2h]	;@3EC64
	mov	word ptr es:[di+0Ch], ax	;@3EC68
	mov	al, byte ptr [bp-1]	;@3EC6C
	mov	ah, 0	;@3EC6F
	or	ax, ax	;@3EC71
	jne	@@6	;@3EC73
	cmp	word ptr es:[di+0Ch], 0	;@3EC75
	je	@@6	;@3EC7A
	mov	bx, word ptr es:[di+0Ch]	;@3EC7C
	cmp	word ptr es:[bx], 0	;@3EC80
	jne	@@4	;@3EC84
	mov	ax, 1	;@3EC86
	jmp	short @@5	;@3EC89
@@4:	xor	ax, ax	;@3EC8B
@@5:	mov	byte ptr [bp-1], al	;@3EC8D
@@6:	mov	es, word ptr ds:[83A2h]	;@3EC90
	mov	di, word ptr es:[di+0Ah]	;@3EC94
@@7:	or	di, di	;@3EC98
	jne	@@3	;@3EC9A
	cmp	byte ptr [bp-1], 0	;@3EC9C
	je	@@8	;@3ECA0
	xor	ax, ax	;@3ECA2
	push	ax	;@3ECA4
	push	si	;@3ECA5
	call	far ptr PM_0B44F	;@3ECA6
	mov	si, ax	;@3ECAB
@@8:	mov	ax, si	;@3ECAD
	pop	di	;@3ECAF
	pop	si	;@3ECB0
	mov	sp, bp	;@3ECB1
	pop	bp	;@3ECB3
	dec	bp	;@3ECB4
	ret	2	;@3ECB5
SIMPLIFY_CAST:	inc	bp	;@3ECB8
	push	bp	;@3ECB9
	mov	bp, sp	;@3ECBA
	sub	sp, 0Eh	;@3ECBC
	push	si	;@3ECBF
	push	di	;@3ECC0
	mov	si, word ptr [bp+8]	;@3ECC1
	xor	di, di	;@3ECC4
	mov	es, word ptr ds:[83A2h]	;@3ECC6
	push	word ptr es:[si+0Ah]	;@3ECCA
	push	word ptr [bp+6]	;@3ECCE
	push	word ptr [bp+4]	;@3ECD1
	call	SIMPLIFY_NODE	;@3ECD4
	mov	es, word ptr ds:[83A2h]	;@3ECD7
	mov	word ptr es:[si+0Ah], ax	;@3ECDB
	cmp	word ptr es:[si+0Ah], 0	;@3ECDF
	jne	@@1	;@3ECE4
	push	si	;@3ECE6
	call	far ptr PM_0B3EB	;@3ECE7
	xor	si, si	;@3ECEC
	jmp	@@21	;@3ECEE
@@1:	mov	es, word ptr ds:[83A2h]	;@3ECF1
	mov	ax, word ptr es:[si+8]	;@3ECF5
	mov	bx, word ptr es:[si+0Ah]	;@3ECF9
	cmp	ax, word ptr es:[bx+8]	;@3ECFD
	je	@@2	;@3ED01
	mov	bx, word ptr es:[si+0Ah]	;@3ED03
	cmp	word ptr es:[bx], 0	;@3ED07
	jne	@@3	;@3ED0B
@@2:	jmp	short @@6	;@3ED0D
@@3:	mov	es, word ptr ds:[83A2h]	;@3ED0F
	mov	bx, word ptr es:[si+8]	;@3ED13
	mov	es, word ptr ds:[65B6h]	;@3ED17
	mov	ax, word ptr es:[bx]	;@3ED1B
	mov	word ptr [bp-2], ax	;@3ED1E
	mov	es, word ptr ds:[83A2h]	;@3ED21
	mov	bx, word ptr es:[si+0Ah]	;@3ED25
	mov	ax, word ptr es:[bx]	;@3ED29
	mov	word ptr [bp-4], ax	;@3ED2C
	mov	bx, word ptr es:[si+0Ah]	;@3ED2F
	cmp	word ptr es:[bx], 2	;@3ED33
	je	@@4	;@3ED37
	mov	bx, word ptr es:[si+0Ah]	;@3ED39
	cmp	word ptr es:[bx], 3	;@3ED3D
	je	@@4	;@3ED41
	jmp	@@19	;@3ED43
@@4:	mov	bx, word ptr [bp-2]	;@3ED46
	test	byte ptr [bx+9EAh], 1	;@3ED49
	je	@@5	;@3ED4E
	cmp	word ptr [bp-4], 2	;@3ED50
	jne	@@5	;@3ED54
	mov	di, si	;@3ED56
	mov	es, word ptr ds:[83A2h]	;@3ED58
	mov	si, word ptr es:[si+0Ah]	;@3ED5C
	jmp	@@12	;@3ED60
@@5:	mov	bx, word ptr [bp-2]	;@3ED63
	test	byte ptr [bx+9EAh], 2	;@3ED66
	je	@@7	;@3ED6B
	cmp	word ptr [bp-4], 3	;@3ED6D
	jne	@@7	;@3ED71
@@6:	mov	di, si	;@3ED73
	mov	es, word ptr ds:[83A2h]	;@3ED75
	mov	si, word ptr es:[si+0Ah]	;@3ED79
	jmp	@@21	;@3ED7D
@@7:	mov	bx, word ptr [bp-2]	;@3ED80
	test	byte ptr [bx+9EAh], 1	;@3ED83
	jne	@@8	;@3ED88
	jmp	@@13	;@3ED8A
@@8:	cmp	word ptr [bp-4], 3	;@3ED8D
	je	@@9	;@3ED91
	jmp	@@13	;@3ED93
@@9:	mov	di, si	;@3ED96
	mov	es, word ptr ds:[83A2h]	;@3ED98
	mov	si, word ptr es:[di+0Ah]	;@3ED9C
	mov	word ptr es:[si], 2	;@3EDA0
	push	ss	;@3EDA5
	lea	ax, [bp-0Eh]	;@3EDA6
	push	ax	;@3EDA9
	push	word ptr ds:[83A2h]	;@3EDAA
	mov	ax, si	;@3EDAE
	add	ax, 0Ah	;@3EDB0
	push	ax	;@3EDB3
	mov	ax, 0Ah	;@3EDB4
	push	ax	;@3EDB7
	call	far ptr PM_0AAA3	;@3EDB8
	mov	es, word ptr ds:[83A2h]	;@3EDBD
	mov	bx, word ptr es:[si+8]	;@3EDC1
	mov	es, word ptr ds:[65B6h]	;@3EDC5
	mov	bx, word ptr es:[bx]	;@3EDC9
	test	byte ptr [bx+9EAh], 20h	;@3EDCC
	je	@@10	;@3EDD1
	push	ss	;@3EDD3
	lea	ax, [bp-0Eh]	;@3EDD4
	push	ax	;@3EDD7
	call	far ptr PM_060A3	;@3EDD8
	jmp	short @@11	;@3EDDD
@@10:	push	ss	;@3EDDF
	lea	ax, [bp-0Eh]	;@3EDE0
	push	ax	;@3EDE3
	call	far ptr PM_0606F	;@3EDE4
@@11:	mov	es, word ptr ds:[83A2h]	;@3EDE9
	mov	word ptr es:[si+0Ch], dx	;@3EDED
	mov	word ptr es:[si+0Ah], ax	;@3EDF1
@@12:	mov	es, word ptr ds:[83A2h]	;@3EDF5
	push	word ptr es:[si+0Ch]	;@3EDF9
	push	word ptr es:[si+0Ah]	;@3EDFD
	push	word ptr [bp-2]	;@3EE01
	call	dword ptr ds:[830Ch]	;@3EE04
	mov	es, word ptr ds:[83A2h]	;@3EE08
	mov	word ptr es:[si+0Ch], dx	;@3EE0C
	mov	word ptr es:[si+0Ah], ax	;@3EE10
	jmp	@@21	;@3EE14
@@13:	mov	bx, word ptr [bp-2]	;@3EE17
	test	byte ptr [bx+9EAh], 2	;@3EE1A
	je	@@16	;@3EE1F
	cmp	word ptr [bp-4], 2	;@3EE21
	jne	@@16	;@3EE25
	mov	di, si	;@3EE27
	mov	es, word ptr ds:[83A2h]	;@3EE29
	mov	si, word ptr es:[di+0Ah]	;@3EE2D
	mov	word ptr es:[si], 3	;@3EE31
	mov	bx, word ptr es:[si+8]	;@3EE36
	mov	es, word ptr ds:[65B6h]	;@3EE3A
	mov	bx, word ptr es:[bx]	;@3EE3E
	test	byte ptr [bx+9EAh], 20h	;@3EE41
	je	@@14	;@3EE46
	mov	es, word ptr ds:[83A2h]	;@3EE48
	push	word ptr es:[si+0Ch]	;@3EE4C
	push	word ptr es:[si+0Ah]	;@3EE50
	push	ss	;@3EE54
	lea	ax, [bp-0Eh]	;@3EE55
	push	ax	;@3EE58
	call	far ptr PM_060FF	;@3EE59
	jmp	short @@15	;@3EE5E
@@14:	mov	es, word ptr ds:[83A2h]	;@3EE60
	push	word ptr es:[si+0Ch]	;@3EE64
	push	word ptr es:[si+0Ah]	;@3EE68
	push	ss	;@3EE6C
	lea	ax, [bp-0Eh]	;@3EE6D
	push	ax	;@3EE70
	call	far ptr PM_060D1	;@3EE71
@@15:	push	word ptr ds:[83A2h]	;@3EE76
	mov	ax, si	;@3EE7A
	add	ax, 0Ah	;@3EE7C
	push	ax	;@3EE7F
	push	ss	;@3EE80
	lea	ax, [bp-0Eh]	;@3EE81
	push	ax	;@3EE84
	mov	ax, 0Ah	;@3EE85
	push	ax	;@3EE88
	call	far ptr PM_0AAA3	;@3EE89
	jmp	@@21	;@3EE8E
@@16:	mov	bx, word ptr [bp-2]	;@3EE91
	test	byte ptr [bx+9EAh], 15h	;@3EE94
	jne	@@17	;@3EE99
	jmp	@@21	;@3EE9B
@@17:	cmp	word ptr [bp-4], 2	;@3EE9E
	je	@@18	;@3EEA2
	jmp	@@21	;@3EEA4
@@18:	mov	es, word ptr ds:[83A2h]	;@3EEA7
	push	word ptr es:[si+8]	;@3EEAB
	call	far ptr PM_0AD1F	;@3EEAF
	push	ax	;@3EEB4
	push	dx	;@3EEB5
	mov	es, word ptr ds:[83A2h]	;@3EEB6
	mov	bx, word ptr es:[si+0Ah]	;@3EEBA
	push	word ptr es:[bx+8]	;@3EEBE
	call	far ptr PM_0AD1F	;@3EEC2
	pop	bx	;@3EEC7
	cmp	bx, dx	;@3EEC8
	pop	dx	;@3EECA
	jne	@@21	;@3EECB
	cmp	dx, ax	;@3EECD
	jne	@@21	;@3EECF
	mov	di, si	;@3EED1
	mov	es, word ptr ds:[83A2h]	;@3EED3
	mov	si, word ptr es:[di+0Ah]	;@3EED7
	jmp	short @@21	;@3EEDB
@@19:	mov	es, word ptr ds:[83A2h]	;@3EEDD
	mov	bx, word ptr es:[si+8]	;@3EEE1
	mov	es, word ptr ds:[65B6h]	;@3EEE5
	mov	bx, word ptr es:[bx]	;@3EEE9
	test	byte ptr [bx+9EAh], 14h	;@3EEEC
	je	@@20	;@3EEF1
	mov	es, word ptr ds:[83A2h]	;@3EEF3
	mov	bx, word ptr es:[si+8]	;@3EEF7
	mov	es, word ptr ds:[65B6h]	;@3EEFB
	mov	bx, word ptr es:[bx+7]	;@3EEFF
	cmp	word ptr es:[bx], 12h	;@3EF03
	jne	@@20	;@3EF07
	cmp	word ptr [bp-4], 32h	;@3EF09
	je	@@21	;@3EF0D
@@20:	mov	bx, word ptr [bp-2]	;@3EF0F
	test	byte ptr [bx+9EAh], 14h	;@3EF12
	je	@@21	;@3EF17
	mov	es, word ptr ds:[83A2h]	;@3EF19
	mov	bx, word ptr es:[si+0Ah]	;@3EF1D
	mov	bx, word ptr es:[bx+8]	;@3EF21
	mov	es, word ptr ds:[65B6h]	;@3EF25
	mov	ax, word ptr es:[bx]	;@3EF29
	cmp	ax, word ptr [bp-2]	;@3EF2C
	jne	@@21	;@3EF2F
	mov	di, si	;@3EF31
	mov	es, word ptr ds:[83A2h]	;@3EF33
	mov	si, word ptr es:[di+0Ah]	;@3EF37
@@21:	or	di, di	;@3EF3B
	je	@@22	;@3EF3D
	mov	es, word ptr ds:[83A2h]	;@3EF3F
	mov	ax, word ptr es:[di+8]	;@3EF43
	mov	word ptr es:[si+8], ax	;@3EF47
	push	di	;@3EF4B
	call	far ptr PM_0B3EB	;@3EF4C
@@22:	mov	ax, si	;@3EF51
	pop	di	;@3EF53
	pop	si	;@3EF54
	mov	sp, bp	;@3EF55
	pop	bp	;@3EF57
	dec	bp	;@3EF58
	ret	6	;@3EF59
SIMPLIFY_NOT:	inc	bp	;@3EF5C
	push	bp	;@3EF5D
	mov	bp, sp	;@3EF5E
	dec	sp	;@3EF60
	dec	sp	;@3EF61
	push	si	;@3EF62
	push	di	;@3EF63
	mov	di, word ptr [bp+4]	;@3EF64
	mov	es, word ptr ds:[83A2h]	;@3EF67
	mov	si, word ptr es:[di+0Ah]	;@3EF6B
	push	si	;@3EF6F
	push	cs	;@3EF70
	call	CONSTANT_TRUTH_VALUE_O099	;@3EF71
	or	ax, ax	;@3EF74
	je	@@1	;@3EF76
	cmp	ax, 1	;@3EF78
	je	@@3	;@3EF7B
	jmp	short @@4	;@3EF7D
@@1:	xor	ax, ax	;@3EF7F
	mov	dx, 1	;@3EF81
@@2:	push	ax	;@3EF84
	push	dx	;@3EF85
	push	di	;@3EF86
	call	REPLACE_WITH_INT_CONSTANT	;@3EF87
	jmp	@@7	;@3EF8A
@@3:	xor	ax, ax	;@3EF8D
	xor	dx, dx	;@3EF8F
	jmp	@@2	;@3EF91
@@4:	mov	es, word ptr ds:[83A2h]	;@3EF93
	mov	ax, word ptr es:[si]	;@3EF97
	mov	word ptr [bp-2], ax	;@3EF9A
	cmp	word ptr [bp-2], 1Dh	;@3EF9D
	jl	@@6	;@3EFA1
	cmp	word ptr [bp-2], 22h	;@3EFA3
	jg	@@6	;@3EFA7
	cmp	word ptr [bp-2], 1Eh	;@3EFA9
	jne	@@5	;@3EFAD
	mov	bx, word ptr es:[si+0Ah]	;@3EFAF
	mov	bx, word ptr es:[bx+8]	;@3EFB3
	mov	es, word ptr ds:[65B6h]	;@3EFB7
	cmp	word ptr es:[bx], 7	;@3EFBB
	jge	@@5	;@3EFBF
	mov	es, word ptr ds:[83A2h]	;@3EFC1
	mov	bx, word ptr es:[si+0Ch]	;@3EFC5
	cmp	word ptr es:[bx], 2	;@3EFC9
	jne	@@5	;@3EFCD
	mov	bx, word ptr es:[si+0Ch]	;@3EFCF
	mov	ax, word ptr es:[bx+0Ah]	;@3EFD3
	or	ax, word ptr es:[bx+0Ch]	;@3EFD7
	jne	@@5	;@3EFDB
	mov	ax, word ptr es:[si+0Ah]	;@3EFDD
	mov	word ptr es:[di+0Ah], ax	;@3EFE1
	push	word ptr es:[si+0Ch]	;@3EFE5
	call	far ptr PM_0B3EB	;@3EFE9
	push	si	;@3EFEE
	call	far ptr PM_0B3EB	;@3EFEF
	jmp	short @@6	;@3EFF4
@@5:	push	di	;@3EFF6
	call	far ptr PM_0B3EB	;@3EFF7
	mov	es, word ptr ds:[83A2h]	;@3EFFC
	mov	bx, word ptr es:[si]	;@3F000
	shl	bx, 1	;@3F003
	mov	ax, word ptr [bx+1440h]	;@3F005
	mov	word ptr es:[si], ax	;@3F009
	mov	di, si	;@3F00C
@@6:	mov	ax, di	;@3F00E
@@7:	pop	di	;@3F010
	pop	si	;@3F011
	mov	sp, bp	;@3F012
	pop	bp	;@3F014
	dec	bp	;@3F015
	ret	2	;@3F016
SIMPLIFY_UNARY:	inc	bp	;@3F019
	push	bp	;@3F01A
	mov	bp, sp	;@3F01B
	sub	sp, 8	;@3F01D
	push	si	;@3F020
	push	di	;@3F021
	mov	si, word ptr [bp+8]	;@3F022
	mov	word ptr [bp-2], 0	;@3F025
	mov	word ptr [bp-4], 1	;@3F02A
	mov	es, word ptr ds:[83A2h]	;@3F02F
	cmp	word ptr es:[si], 32h	;@3F033
	jne	@@1	;@3F037
	cmp	word ptr [bp+4], 2	;@3F039
	jne	@@1	;@3F03D
	mov	word ptr [bp-4], 2	;@3F03F
@@1:	mov	es, word ptr ds:[83A2h]	;@3F044
	cmp	word ptr es:[si], 31h	;@3F048
	jne	@@2	;@3F04C
	mov	bx, word ptr es:[si+0Ah]	;@3F04E
	cmp	word ptr es:[bx], 35h	;@3F052
	je	@@2	;@3F056
	mov	di, word ptr es:[si+0Ah]	;@3F058
	jmp	short @@7	;@3F05C
@@2:	mov	word ptr [bp-8], 4	;@3F05E
	mov	es, word ptr ds:[83A2h]	;@3F063
	cmp	word ptr es:[si], 32h	;@3F067
	je	@@3	;@3F06B
	cmp	word ptr es:[si], 3Fh	;@3F06D
	je	@@3	;@3F071
	cmp	word ptr es:[si], 40h	;@3F073
	jne	@@5	;@3F077
@@3:	mov	es, word ptr ds:[83A2h]	;@3F079
	mov	bx, word ptr es:[si+8]	;@3F07D
	mov	es, word ptr ds:[65B6h]	;@3F081
	mov	bx, word ptr es:[bx]	;@3F085
	test	byte ptr [bx+9EAh], 14h	;@3F088
	je	@@4	;@3F08D
	mov	es, word ptr ds:[83A2h]	;@3F08F
	mov	bx, word ptr es:[si+8]	;@3F093
	mov	es, word ptr ds:[65B6h]	;@3F097
	mov	bx, word ptr es:[bx+7]	;@3F09B
	cmp	word ptr es:[bx], 12h	;@3F09F
	je	@@6	;@3F0A3
@@4:	mov	word ptr [bp-8], 6	;@3F0A5
	jmp	short @@6	;@3F0AA
@@5:	cmp	word ptr [bp+4], 0	;@3F0AC
	jne	@@6	;@3F0B0
	mov	word ptr [bp-8], 0	;@3F0B2
@@6:	mov	es, word ptr ds:[83A2h]	;@3F0B7
	push	word ptr es:[si+0Ah]	;@3F0BB
	push	word ptr [bp-8]	;@3F0BF
	push	word ptr [bp-4]	;@3F0C2
	call	SIMPLIFY_NODE	;@3F0C5
	mov	di, ax	;@3F0C8
@@7:	mov	es, word ptr ds:[83A2h]	;@3F0CA
	cmp	word ptr es:[di], 0	;@3F0CE
	jne	@@8	;@3F0D2
	mov	word ptr [bp-2], si	;@3F0D4
	mov	si, di	;@3F0D7
	jmp	@@12	;@3F0D9
@@8:	mov	es, word ptr ds:[83A2h]	;@3F0DC
	mov	word ptr es:[si+0Ah], di	;@3F0E0
	mov	ax, word ptr es:[si]	;@3F0E4
	mov	word ptr [bp-6], ax	;@3F0E7
	mov	cx, 8	;@3F0EA
	mov	bx, 0A98h	;@3F0ED
@@9:	mov	ax, word ptr cs:[bx]	;@3F0F0
	cmp	ax, word ptr [bp-6]	;@3F0F3
	je	@@10	;@3F0F6
	inc	bx	;@3F0F8
	inc	bx	;@3F0F9
	loop	@@9	;@3F0FA
	jmp	@@11	;@3F0FC
@@10:	jmp	word ptr cs:[bx+10h]	;@3F0FF
	db	83h, 7Eh, 4, 0, 75h, 13h, 56h, 9Ah, 6Bh, 0, 0D8h, 2, 57h, 33h	;@3F103
	db	0C0h, 50h, 0FFh, 76h, 4, 0E8h, 56h, 23h, 0E9h, 0Ch, 1, 8Eh, 6
	db	0A2h, 83h, 26h, 83h, '=2u', 13h, 89h, 76h, 0FEh, 26h, 8Bh, 75h
	db	0Ah, 57h, 9Ah, 6Bh, 0, 0D8h, 2, 56h, 0FFh, 76h, 6, 0EBh, 0DAh
	db	57h, 0B8h, 4, 0, 50h, 0FFh, 76h, 4, 0E8h, 2Bh, 23h, 8Bh, 0F8h
	db	8Eh, 6, 0A2h, 83h, 26h, 89h, 44h, 0Ah, 26h, 83h, '=2t', 3, 0E9h
	db	0D3h, 0, 89h, 76h, 0FEh, 26h, 8Bh, 75h, 0Ah, 57h, 9Ah, 6Bh, 0
	db	0D8h, 2, 0E9h, 0C3h, 0, 83h, 7Eh, 4, 0, 75h, 9, 56h, 9Ah, 6Bh
	db	0, 0D8h, 2, 0E9h, 0AAh, 0, 8Eh, 6, 0A2h, 83h, 26h, 83h, '=1t'
	db	3, 0E9h, 0A7h, 0, 89h, 76h, 0FEh, 26h, 8Bh, 75h, 0Ah, 57h, 9Ah
	db	6Bh, 0, 0D8h, 2, 0E9h, 97h, 0, 83h, 7Eh, 4, 0, 74h, 3, 0E9h, 8Eh
	db	0, 8Eh, 6, 0A2h, 83h, 26h, 80h, 64h, 6, 0FDh, 0E9h, 82h, 0, 8Eh
	db	6, 0A2h, 83h, 26h, 83h, 3Dh, 2, 74h, 6, 26h, 83h, 3Dh, 3, 75h
	db	0Bh, 89h, 76h, 0FEh, 8Bh, 0F7h, 56h, 0E8h, 83h, 0F9h, 0EBh, 67h
	db	8Eh, 6, 0A2h, 83h, 26h, 83h, '=.u]V', 9Ah, 6Bh, 0, 0D8h, 2, 8Eh
	db	6, 0A2h, 83h, 26h, 8Bh, 75h, 0Ah, 89h, 7Eh, 0FEh, 0EBh, 4Ah, 8Eh
	db	6, 0A2h, 83h, 26h, 83h, 3Dh, 2, 75h, 40h, 89h, 76h, 0FEh, 8Bh
	db	0F7h, 26h, 8Bh, 44h, 0Ch, 26h, 8Bh, 54h, 0Ah, 0F7h, 0D2h, 0F7h
	db	0D0h, 50h, 52h, 8Bh, 5Eh, 0FEh, 26h, 8Bh, 5Fh, 8, 8Eh, 6, 0B6h
	db	65h, 26h, 0FFh, 37h, 0FFh, 1Eh, 0Ch, 83h, 8Eh, 6, 0A2h, 83h, 26h
	db	89h, 54h, 0Ch, 26h, 89h, 44h, 0Ah, 0EBh, 0Dh, 89h, 76h, 0FEh, 8Bh
	db	0F7h, 0EBh, 6, 56h, 0E8h, 34h, 0FDh, 8Bh, 0F0h
@@11:	cmp	word ptr [bp-2], 0	;@3F22A
	je	@@12	;@3F22E
	mov	bx, word ptr [bp-2]	;@3F230
	mov	es, word ptr ds:[83A2h]	;@3F233
	mov	ax, word ptr es:[bx+8]	;@3F237
	mov	word ptr es:[si+8], ax	;@3F23B
@@12:	cmp	word ptr [bp-2], 0	;@3F23F
	je	@@13	;@3F243
	push	word ptr [bp-2]	;@3F245
	call	far ptr PM_0B3EB	;@3F248
@@13:	mov	ax, si	;@3F24D
	pop	di	;@3F24F
	pop	si	;@3F250
	mov	sp, bp	;@3F251
	pop	bp	;@3F253
	dec	bp	;@3F254
	ret	6	;@3F255
	db	2Eh, 0, 2Fh, 0, 30h, 0, 31h, 0, 32h, 0, 3Fh, 0, 40h, 0, 49h, 0	;@3F258
	db	0E8h, 9, 20h, 0Ah, 64h, 0Ah, 43h, 9, 0A7h, 9, 0D3h, 9, 0D3h, 9
	db	5Dh, 0Ah
APPLY_CONSTANT_OP:	inc	bp	;@3F278
	push	bp	;@3F279
	mov	bp, sp	;@3F27A
	sub	sp, 1Ah	;@3F27C
	push	si	;@3F27F
	push	di	;@3F280
	mov	si, word ptr [bp+14h]	;@3F281
	mov	di, word ptr [bp+12h]	;@3F284
	mov	es, word ptr ds:[83A2h]	;@3F287
	cmp	word ptr es:[si], 2	;@3F28B
	jne	@@3	;@3F28F
	mov	es, word ptr ds:[65B6h]	;@3F291
	mov	bx, word ptr [bp+10h]	;@3F295
	mov	bx, word ptr es:[bx]	;@3F298
	test	byte ptr [bx+9EAh], 20h	;@3F29B
	je	@@1	;@3F2A0
	mov	es, word ptr ds:[83A2h]	;@3F2A2
	push	word ptr es:[si+0Ch]	;@3F2A6
	push	word ptr es:[si+0Ah]	;@3F2AA
	push	word ptr es:[di+0Ch]	;@3F2AE
	push	word ptr es:[di+0Ah]	;@3F2B2
	call	dword ptr [bp+0Ch]	;@3F2B6
	jmp	short @@2	;@3F2B9
@@1:	mov	es, word ptr ds:[83A2h]	;@3F2BB
	push	word ptr es:[si+0Ch]	;@3F2BF
	push	word ptr es:[si+0Ah]	;@3F2C3
	push	word ptr es:[di+0Ch]	;@3F2C7
	push	word ptr es:[di+0Ah]	;@3F2CB
	call	dword ptr [bp+8]	;@3F2CF
@@2:	mov	word ptr [bp-2], dx	;@3F2D2
	mov	word ptr [bp-4], ax	;@3F2D5
	push	word ptr [bp+10h]	;@3F2D8
	push	word ptr [bp-2]	;@3F2DB
	push	word ptr [bp-4]	;@3F2DE
	mov	es, word ptr ds:[65B6h]	;@3F2E1
	mov	bx, word ptr [bp+10h]	;@3F2E5
	push	word ptr es:[bx]	;@3F2E8
	call	dword ptr ds:[830Ch]	;@3F2EB
	push	dx	;@3F2EF
	push	ax	;@3F2F0
	call	far ptr PM_0B445	;@3F2F1
	jmp	short @@4	;@3F2F6
@@3:	push	ss	;@3F2F8
	lea	ax, [bp-0Eh]	;@3F2F9
	push	ax	;@3F2FC
	push	word ptr ds:[83A2h]	;@3F2FD
	mov	ax, si	;@3F301
	add	ax, 0Ah	;@3F303
	push	ax	;@3F306
	mov	ax, 0Ah	;@3F307
	push	ax	;@3F30A
	call	far ptr PM_0AAA3	;@3F30B
	push	ss	;@3F310
	lea	ax, [bp-18h]	;@3F311
	push	ax	;@3F314
	push	word ptr ds:[83A2h]	;@3F315
	mov	ax, di	;@3F319
	add	ax, 0Ah	;@3F31B
	push	ax	;@3F31E
	mov	ax, 0Ah	;@3F31F
	push	ax	;@3F322
	call	far ptr PM_0AAA3	;@3F323
	push	ss	;@3F328
	lea	ax, [bp-0Eh]	;@3F329
	push	ax	;@3F32C
	push	ss	;@3F32D
	lea	ax, [bp-18h]	;@3F32E
	push	ax	;@3F331
	call	dword ptr [bp+4]	;@3F332
	push	word ptr [bp+10h]	;@3F335
	push	ss	;@3F338
	lea	ax, [bp-0Eh]	;@3F339
	push	ax	;@3F33C
	call	far ptr PM_0B418	;@3F33D
@@4:	mov	word ptr [bp-1Ah], ax	;@3F342
	push	di	;@3F345
	call	far ptr PM_0B3EB	;@3F346
	push	si	;@3F34B
	call	far ptr PM_0B3EB	;@3F34C
	mov	ax, word ptr [bp-1Ah]	;@3F351
	pop	di	;@3F354
	pop	si	;@3F355
	mov	sp, bp	;@3F356
	pop	bp	;@3F358
	dec	bp	;@3F359
	ret	12h	;@3F35A
FOLD_CONSTANT_OPERANDS:	inc	bp	;@3F35D
	push	bp	;@3F35E
	mov	bp, sp	;@3F35F
	sub	sp, 4	;@3F361
	push	si	;@3F364
	push	di	;@3F365
	mov	si, word ptr [bp+10h]	;@3F366
	mov	es, word ptr ds:[83A2h]	;@3F369
	mov	di, word ptr es:[si+0Ah]	;@3F36D
	mov	ax, word ptr es:[si+0Ch]	;@3F371
	mov	word ptr [bp-4], ax	;@3F375
	mov	ax, word ptr es:[di]	;@3F378
	mov	bx, word ptr [bp-4]	;@3F37B
	cmp	ax, word ptr es:[bx]	;@3F37E
	jne	@@1	;@3F381
	mov	word ptr [bp-2], si	;@3F383
	push	di	;@3F386
	push	word ptr [bp-4]	;@3F387
	push	word ptr es:[si+8]	;@3F38A
	push	word ptr [bp+0Eh]	;@3F38E
	push	word ptr [bp+0Ch]	;@3F391
	push	word ptr [bp+0Ah]	;@3F394
	push	word ptr [bp+8]	;@3F397
	push	word ptr [bp+6]	;@3F39A
	push	word ptr [bp+4]	;@3F39D
	call	APPLY_CONSTANT_OP	;@3F3A0
	mov	si, ax	;@3F3A3
	push	word ptr [bp-2]	;@3F3A5
	call	far ptr PM_0B3EB	;@3F3A8
@@1:	mov	ax, si	;@3F3AD
	pop	di	;@3F3AF
	pop	si	;@3F3B0
	mov	sp, bp	;@3F3B1
	pop	bp	;@3F3B3
	dec	bp	;@3F3B4
	ret	0Eh	;@3F3B5
SIMPLIFY_MEMBER:	inc	bp	;@3F3B8
	push	bp	;@3F3B9
	mov	bp, sp	;@3F3BA
	sub	sp, 6	;@3F3BC
	push	si	;@3F3BF
	push	di	;@3F3C0
	mov	bx, word ptr [bp+6]	;@3F3C1
	mov	es, word ptr ds:[83A2h]	;@3F3C4
	mov	si, word ptr es:[bx+0Ah]	;@3F3C8
	mov	ax, word ptr es:[bx+0Ch]	;@3F3CC
	mov	word ptr [bp-2], ax	;@3F3D0
	mov	bx, word ptr [bp-2]	;@3F3D3
	cmp	word ptr es:[bx], 1	;@3F3D6
	jne	@@1	;@3F3DA
	xor	ax, ax	;@3F3DC
	push	ax	;@3F3DE
	push	word ptr [bp+6]	;@3F3DF
	call	far ptr PM_0B44F	;@3F3E2
	jmp	@@21	;@3F3E7
@@1:	mov	es, word ptr ds:[83A2h]	;@3F3EA
	cmp	word ptr es:[si], 25h	;@3F3EE
	je	@@2	;@3F3F2
	cmp	word ptr es:[si], 12h	;@3F3F4
	je	@@2	;@3F3F8
	cmp	word ptr es:[si], 48h	;@3F3FA
	jne	@@3	;@3F3FE
@@2:	mov	ax, 1	;@3F400
	jmp	short @@4	;@3F403
@@3:	xor	ax, ax	;@3F405
@@4:	mov	byte ptr [bp-3], al	;@3F407
	mov	es, word ptr ds:[83A2h]	;@3F40A
	cmp	word ptr es:[si], 31h	;@3F40E
	jne	@@5	;@3F412
	mov	bx, word ptr es:[si+0Ah]	;@3F414
	mov	bx, word ptr es:[bx+8]	;@3F418
	mov	es, word ptr ds:[65B6h]	;@3F41C
	cmp	word ptr es:[bx], 0Eh	;@3F420
	jne	@@5	;@3F424
	mov	ax, 1	;@3F426
	jmp	short @@6	;@3F429
@@5:	xor	ax, ax	;@3F42B
@@6:	mov	byte ptr [bp-4], al	;@3F42D
	mov	es, word ptr ds:[83A2h]	;@3F430
	cmp	word ptr es:[si], 31h	;@3F434
	jne	@@7	;@3F438
	mov	bx, word ptr es:[si+0Ah]	;@3F43A
	mov	bx, word ptr es:[bx+8]	;@3F43E
	mov	es, word ptr ds:[65B6h]	;@3F442
	cmp	word ptr es:[bx], 10h	;@3F446
	jne	@@7	;@3F44A
	mov	ax, 1	;@3F44C
	jmp	short @@8	;@3F44F
@@7:	xor	ax, ax	;@3F451
@@8:	mov	byte ptr [bp-5], al	;@3F453
	mov	es, word ptr ds:[83A2h]	;@3F456
	cmp	word ptr es:[si], 1	;@3F45A
	jne	@@9	;@3F45E
	mov	bx, word ptr [bp-2]	;@3F460
	mov	ax, word ptr es:[bx+0Ah]	;@3F463
	add	word ptr es:[si+0Ch], ax	;@3F467
	jmp	@@18	;@3F46B
@@9:	mov	bx, word ptr [bp-2]	;@3F46E
	mov	es, word ptr ds:[83A2h]	;@3F471
	cmp	word ptr es:[bx+0Ah], 0	;@3F475
	jne	@@10	;@3F47A
	cmp	byte ptr [bp-4], 0	;@3F47C
	jne	@@10	;@3F480
	cmp	byte ptr [bp-3], 0	;@3F482
	jne	@@10	;@3F486
	jmp	@@18	;@3F488
@@10:	push	si	;@3F48B
	call	far ptr PM_0ACDA_1F8	;@3F48C
	mov	di, ax	;@3F491
	mov	al, byte ptr [bp-3]	;@3F493
	mov	ah, 0	;@3F496
	or	ax, ax	;@3F498
	je	@@11	;@3F49A
	jmp	@@17	;@3F49C
@@11:	mov	ax, 16h	;@3F49F
	push	ax	;@3F4A2
	push	di	;@3F4A3
	cmp	byte ptr [bp-5], 0	;@3F4A4
	je	@@12	;@3F4A8
	mov	ax, word ptr ds:[64B8h]	;@3F4AA
	jmp	short @@13	;@3F4AD
@@12:	mov	ax, word ptr ds:[66B4h]	;@3F4AF
@@13:	push	ax	;@3F4B2
	mov	bx, word ptr [bp-2]	;@3F4B3
	mov	es, word ptr ds:[83A2h]	;@3F4B6
	xor	ax, ax	;@3F4BA
	push	ax	;@3F4BC
	push	word ptr es:[bx+0Ah]	;@3F4BD
	call	far ptr PM_0B445	;@3F4C1
	push	ax	;@3F4C6
	call	far ptr PM_0B43B	;@3F4C7
	mov	di, ax	;@3F4CC
	mov	es, word ptr ds:[83A2h]	;@3F4CE
	mov	bx, word ptr es:[di+0Ah]	;@3F4D2
	mov	ax, word ptr es:[bx+8]	;@3F4D6
	mov	word ptr es:[di+8], ax	;@3F4DA
	cmp	byte ptr [bp-4], 0	;@3F4DE
	je	@@14	;@3F4E2
	mov	word ptr es:[di], 2Dh	;@3F4E4
	mov	bx, word ptr es:[di+8]	;@3F4E9
	mov	es, word ptr ds:[65B6h]	;@3F4ED
	push	word ptr es:[bx+7]	;@3F4F1
	mov	ax, 0Fh	;@3F4F5
	push	ax	;@3F4F8
	mov	al, 0	;@3F4F9
	push	ax	;@3F4FB
	call	far ptr PM_0AD15	;@3F4FC
	mov	es, word ptr ds:[83A2h]	;@3F501
	mov	word ptr es:[di+8], ax	;@3F505
@@14:	mov	es, word ptr ds:[83A2h]	;@3F509
	mov	byte ptr es:[di+6], 1	;@3F50D
	push	di	;@3F512
	call	far ptr PM_0ACEE	;@3F513
	push	ax	;@3F518
	cmp	word ptr [bp+4], 0	;@3F519
	jne	@@15	;@3F51D
	xor	ax, ax	;@3F51F
	jmp	short @@16	;@3F521
@@15:	mov	ax, 4	;@3F523
@@16:	push	ax	;@3F526
	push	word ptr [bp+4]	;@3F527
	call	SIMPLIFY_NODE	;@3F52A
	mov	si, ax	;@3F52D
	jmp	short @@18	;@3F52F
@@17:	push	di	;@3F531
	call	far ptr PM_0ACDA_1F8	;@3F532
	mov	si, ax	;@3F537
	mov	es, word ptr ds:[83A2h]	;@3F539
	mov	byte ptr es:[si+6], 1	;@3F53D
@@18:	mov	bx, word ptr [bp+6]	;@3F542
	mov	es, word ptr ds:[83A2h]	;@3F545
	mov	ax, word ptr es:[bx+8]	;@3F549
	mov	word ptr es:[si+8], ax	;@3F54D
	mov	bx, word ptr [bp-2]	;@3F551
	test	byte ptr es:[bx+6], 4	;@3F554
	je	@@19	;@3F559
	mov	word ptr es:[bx+0Ah], 0	;@3F55B
	mov	bx, word ptr [bp+6]	;@3F561
	mov	word ptr es:[bx+0Ah], si	;@3F564
	jmp	short @@20	;@3F568
@@19:	push	word ptr [bp-2]	;@3F56A
	call	far ptr PM_0B3EB	;@3F56D
	push	word ptr [bp+6]	;@3F572
	call	far ptr PM_0B3EB	;@3F575
	mov	word ptr [bp+6], si	;@3F57A
@@20:	mov	ax, word ptr [bp+6]	;@3F57D
@@21:	pop	di	;@3F580
	pop	si	;@3F581
	mov	sp, bp	;@3F582
	pop	bp	;@3F584
	dec	bp	;@3F585
	ret	4	;@3F586
SIMPLIFY_MULTIPLY:	inc	bp	;@3F589
	push	bp	;@3F58A
	mov	bp, sp	;@3F58B
	sub	sp, 1Ah	;@3F58D
	push	si	;@3F590
	push	di	;@3F591
	mov	si, word ptr [bp+6]	;@3F592
	mov	es, word ptr ds:[83A2h]	;@3F595
	mov	bx, word ptr es:[si+0Ah]	;@3F599
	cmp	word ptr es:[bx], 2	;@3F59D
	je	@@1	;@3F5A1
	mov	bx, word ptr es:[si+0Ah]	;@3F5A3
	cmp	word ptr es:[bx], 3	;@3F5A7
	jne	@@2	;@3F5AB
@@1:	push	si	;@3F5AD
	call	far ptr PM_0B3C8	;@3F5AE
	mov	si, ax	;@3F5B3
@@2:	mov	es, word ptr ds:[83A2h]	;@3F5B5
	mov	bx, word ptr es:[si+0Ah]	;@3F5B9
	cmp	word ptr es:[bx], 2	;@3F5BD
	je	@@3	;@3F5C1
	mov	bx, word ptr es:[si+0Ah]	;@3F5C3
	cmp	word ptr es:[bx], 3	;@3F5C7
	jne	@@4	;@3F5CB
@@3:	push	si	;@3F5CD
	push	word ptr ds:[149Ch]	;@3F5CE
	push	word ptr ds:[149Ah]	;@3F5D2
	push	word ptr ds:[1498h]	;@3F5D6
	push	word ptr ds:[1496h]	;@3F5DA
	push	word ptr ds:[14C4h]	;@3F5DE
	push	word ptr ds:[14C2h]	;@3F5E2
	call	FOLD_CONSTANT_OPERANDS	;@3F5E6
	jmp	@@27	;@3F5E9
@@4:	mov	es, word ptr ds:[83A2h]	;@3F5EC
	mov	bx, word ptr es:[si+0Ch]	;@3F5F0
	cmp	word ptr es:[bx], 2	;@3F5F4
	je	@@5	;@3F5F8
	mov	bx, word ptr es:[si+0Ch]	;@3F5FA
	cmp	word ptr es:[bx], 3	;@3F5FE
	je	@@5	;@3F602
	jmp	@@28	;@3F604
@@5:	mov	es, word ptr ds:[83A2h]	;@3F607
	mov	ax, word ptr es:[si+0Ch]	;@3F60B
	mov	word ptr [bp-2], ax	;@3F60F
	mov	bx, word ptr [bp-2]	;@3F612
	cmp	word ptr es:[bx], 3	;@3F615
	je	@@6	;@3F619
	jmp	@@10	;@3F61B
@@6:	push	ss	;@3F61E
	lea	ax, [bp-1Ah]	;@3F61F
	push	ax	;@3F622
	push	word ptr ds:[83A2h]	;@3F623
	mov	ax, word ptr [bp-2]	;@3F627
	add	ax, 0Ah	;@3F62A
	push	ax	;@3F62D
	mov	ax, 0Ah	;@3F62E
	push	ax	;@3F631
	call	far ptr PM_0AAA3	;@3F632
	push	ss	;@3F637
	lea	ax, [bp-1Ah]	;@3F638
	push	ax	;@3F63B
	push	ds	;@3F63C
	mov	ax, 9CDh	;@3F63D
	push	ax	;@3F640
	call	far ptr PM_05D96	;@3F641
	or	ax, ax	;@3F646
	jne	@@7	;@3F648
	mov	es, word ptr ds:[83A2h]	;@3F64A
	push	word ptr es:[si+8]	;@3F64E
	push	ds	;@3F652
	mov	ax, 9CDh	;@3F653
	push	ax	;@3F656
	call	far ptr PM_0B418	;@3F657
	mov	word ptr [bp-0Eh], ax	;@3F65C
	push	si	;@3F65F
	call	far ptr PM_0B3C3	;@3F660
	mov	si, word ptr [bp-0Eh]	;@3F665
	jmp	@@28	;@3F668
@@7:	push	ss	;@3F66B
	lea	ax, [bp-1Ah]	;@3F66C
	push	ax	;@3F66F
	push	ds	;@3F670
	mov	ax, 9D7h	;@3F671
	push	ax	;@3F674
	call	far ptr PM_05D96	;@3F675
	or	ax, ax	;@3F67A
	jne	@@8	;@3F67C
	push	si	;@3F67E
	call	REPLACE_WITH_LEFT	;@3F67F
	jmp	@@27	;@3F682
@@8:	push	ss	;@3F685
	lea	ax, [bp-1Ah]	;@3F686
	push	ax	;@3F689
	push	ds	;@3F68A
	mov	ax, 9E1h	;@3F68B
	push	ax	;@3F68E
	call	far ptr PM_05D96	;@3F68F
	or	ax, ax	;@3F694
	je	@@9	;@3F696
	jmp	@@28	;@3F698
@@9:	mov	ax, 2Eh	;@3F69B
	push	ax	;@3F69E
	push	si	;@3F69F
	call	REPLACE_WITH_LEFT	;@3F6A0
	push	ax	;@3F6A3
	call	WRAP_IN_UNARY_NODE	;@3F6A4
	mov	si, ax	;@3F6A7
	jmp	@@28	;@3F6A9
@@10:	mov	es, word ptr ds:[83A2h]	;@3F6AC
	mov	bx, word ptr [bp-2]	;@3F6B0
	cmp	word ptr es:[bx], 2	;@3F6B3
	je	@@11	;@3F6B7
	jmp	@@28	;@3F6B9
@@11:	mov	ax, word ptr es:[si+0Ah]	;@3F6BC
	mov	word ptr [bp-8], ax	;@3F6C0
	mov	bx, word ptr [bp-8]	;@3F6C3
	cmp	word ptr es:[bx], 8	;@3F6C6
	jne	@@12	;@3F6CA
	mov	bx, word ptr es:[bx+0Ch]	;@3F6CC
	cmp	word ptr es:[bx], 2	;@3F6D0
	jne	@@12	;@3F6D4
	mov	ax, 1	;@3F6D6
	jmp	short @@13	;@3F6D9
@@12:	xor	ax, ax	;@3F6DB
@@13:	mov	byte ptr [bp-0Fh], al	;@3F6DD
	mov	bx, word ptr [bp-2]	;@3F6E0
	mov	es, word ptr ds:[83A2h]	;@3F6E3
	mov	ax, word ptr es:[bx+0Ch]	;@3F6E7
	mov	dx, word ptr es:[bx+0Ah]	;@3F6EB
	mov	word ptr [bp-4], ax	;@3F6EF
	mov	word ptr [bp-6], dx	;@3F6F2
	cmp	byte ptr [bp-0Fh], 0	;@3F6F5
	jne	@@14	;@3F6F9
	jmp	@@18	;@3F6FB
@@14:	cmp	word ptr [bp+4], 2	;@3F6FE
	je	@@15	;@3F702
	jmp	@@18	;@3F704
@@15:	mov	di, word ptr es:[si+0Ch]	;@3F707
	mov	word ptr [bp-0Eh], si	;@3F70B
	mov	si, word ptr es:[si+0Ah]	;@3F70E
	mov	ax, word ptr es:[si+0Ah]	;@3F712
	mov	bx, word ptr [bp-0Eh]	;@3F716
	mov	word ptr es:[bx+0Ah], ax	;@3F719
	mov	bx, word ptr es:[si+8]	;@3F71D
	mov	es, word ptr ds:[65B6h]	;@3F721
	mov	bx, word ptr es:[bx]	;@3F725
	test	byte ptr [bx+9EAh], 20h	;@3F728
	je	@@16	;@3F72D
	push	word ptr [bp-4]	;@3F72F
	push	word ptr [bp-6]	;@3F732
	mov	es, word ptr ds:[83A2h]	;@3F735
	push	word ptr es:[di+0Ch]	;@3F739
	push	word ptr es:[di+0Ah]	;@3F73D
	push	cs	;@3F741
	call	FOLD_MUL_UNSIGNED_O099	;@3F742
	jmp	short @@17	;@3F745
@@16:	push	word ptr [bp-4]	;@3F747
	push	word ptr [bp-6]	;@3F74A
	mov	es, word ptr ds:[83A2h]	;@3F74D
	push	word ptr es:[di+0Ch]	;@3F751
	push	word ptr es:[di+0Ah]	;@3F755
	push	cs	;@3F759
	call	FOLD_MUL_SIGNED_O099	;@3F75A
@@17:	mov	es, word ptr ds:[83A2h]	;@3F75D
	mov	word ptr es:[di+0Ch], dx	;@3F761
	mov	word ptr es:[di+0Ah], ax	;@3F765
	mov	es, word ptr ds:[83A2h]	;@3F769
	push	word ptr es:[di+0Ch]	;@3F76D
	push	word ptr es:[di+0Ah]	;@3F771
	mov	bx, word ptr es:[di+8]	;@3F775
	mov	es, word ptr ds:[65B6h]	;@3F779
	push	word ptr es:[bx]	;@3F77D
	call	dword ptr ds:[830Ch]	;@3F780
	mov	es, word ptr ds:[83A2h]	;@3F784
	mov	word ptr es:[di+0Ch], dx	;@3F788
	mov	word ptr es:[di+0Ah], ax	;@3F78C
	push	word ptr [bp-0Eh]	;@3F790
	push	word ptr [bp+4]	;@3F793
	call	SIMPLIFY_MULTIPLY	;@3F796
	mov	es, word ptr ds:[83A2h]	;@3F799
	mov	word ptr es:[si+0Ah], ax	;@3F79D
	jmp	@@28	;@3F7A1
@@18:	cmp	word ptr [bp-4], 0	;@3F7A4
	jg	@@20	;@3F7A8
	jl	@@19	;@3F7AA
	cmp	word ptr [bp-6], 0	;@3F7AC
	jae	@@20	;@3F7B0
@@19:	mov	es, word ptr ds:[83A2h]	;@3F7B2
	mov	bx, word ptr es:[si+8]	;@3F7B6
	mov	es, word ptr ds:[65B6h]	;@3F7BA
	mov	bx, word ptr es:[bx]	;@3F7BE
	mov	al, byte ptr [bx+9EAh]	;@3F7C1
	mov	ah, 0	;@3F7C5
	test	ax, 20h	;@3F7C7
	jne	@@20	;@3F7CA
	mov	byte ptr [bp-9], 1	;@3F7CC
	mov	ax, word ptr [bp-4]	;@3F7D0
	mov	dx, word ptr [bp-6]	;@3F7D3
	neg	ax	;@3F7D6
	neg	dx	;@3F7D8
	sbb	ax, 0	;@3F7DA
	mov	word ptr [bp-4], ax	;@3F7DD
	mov	word ptr [bp-6], dx	;@3F7E0
	jmp	short @@21	;@3F7E3
@@20:	mov	byte ptr [bp-9], 0	;@3F7E5
@@21:	mov	ax, word ptr [bp-6]	;@3F7E9
	or	ax, word ptr [bp-4]	;@3F7EC
	jne	@@23	;@3F7EF
	xor	ax, ax	;@3F7F1
	xor	dx, dx	;@3F7F3
	push	ax	;@3F7F5
	push	dx	;@3F7F6
	push	si	;@3F7F7
	call	REPLACE_WITH_TYPED_CONSTANT	;@3F7F8
@@22:	mov	si, ax	;@3F7FB
	jmp	short @@26	;@3F7FD
@@23:	cmp	word ptr [bp-4], 0	;@3F7FF
	jne	@@24	;@3F803
	cmp	word ptr [bp-6], 1	;@3F805
	jne	@@24	;@3F809
	push	si	;@3F80B
	call	REPLACE_WITH_LEFT	;@3F80C
	jmp	@@22	;@3F80F
@@24:	push	word ptr [bp-4]	;@3F811
	push	word ptr [bp-6]	;@3F814
	push	ss	;@3F817
	lea	ax, [bp-0Ah]	;@3F818
	push	ax	;@3F81B
	push	ss	;@3F81C
	lea	ax, [bp-0Ch]	;@3F81D
	push	ax	;@3F820
	call	POWER_OF_TWO_SHIFT	;@3F821
	cmp	byte ptr [bp-0Ah], 0	;@3F824
	je	@@25	;@3F828
	mov	es, word ptr ds:[83A2h]	;@3F82A
	mov	word ptr es:[si], 0Dh	;@3F82E
	les	bx, dword ptr ds:[6638h]	;@3F833
	mov	ax, word ptr es:[bx+4]	;@3F837
	mov	bx, word ptr [bp-2]	;@3F83B
	mov	es, word ptr ds:[83A2h]	;@3F83E
	mov	word ptr es:[bx+8], ax	;@3F842
	mov	ax, word ptr [bp-0Ch]	;@3F846
	cwd	;@3F849
	mov	word ptr es:[bx+0Ch], dx	;@3F84A
	mov	word ptr es:[bx+0Ah], ax	;@3F84E
	jmp	short @@26	;@3F852
@@25:	mov	byte ptr [bp-9], 0	;@3F854
@@26:	cmp	byte ptr [bp-9], 0	;@3F858
	je	@@28	;@3F85C
	mov	ax, 2Eh	;@3F85E
	push	ax	;@3F861
	push	si	;@3F862
	call	WRAP_IN_UNARY_NODE	;@3F863
@@27:	mov	si, ax	;@3F866
@@28:	mov	ax, si	;@3F868
	pop	di	;@3F86A
	pop	si	;@3F86B
	mov	sp, bp	;@3F86C
	pop	bp	;@3F86E
	dec	bp	;@3F86F
	ret	4	;@3F870
SIMPLIFY_DIVIDE:	inc	bp	;@3F873
	push	bp	;@3F874
	mov	bp, sp	;@3F875
	sub	sp, 0Eh	;@3F877
	push	si	;@3F87A
	push	di	;@3F87B
	mov	si, word ptr [bp+4]	;@3F87C
	mov	es, word ptr ds:[83A2h]	;@3F87F
	mov	di, word ptr es:[si+0Ch]	;@3F883
	cmp	word ptr es:[di], 2	;@3F887
	je	@@1	;@3F88B
	cmp	word ptr es:[di], 3	;@3F88D
	je	@@1	;@3F891
	jmp	@@12	;@3F893
@@1:	push	di	;@3F896
	push	cs	;@3F897
	call	CONSTANT_TRUTH_VALUE_O099	;@3F898
	or	ax, ax	;@3F89B
	jne	@@3	;@3F89D
	mov	es, word ptr ds:[83A2h]	;@3F89F
	mov	bx, word ptr es:[si+8]	;@3F8A3
	mov	es, word ptr ds:[65B6h]	;@3F8A7
	mov	bx, word ptr es:[bx]	;@3F8AB
	mov	al, byte ptr [bx+9EAh]	;@3F8AE
	mov	ah, 0	;@3F8B2
	test	ax, 2	;@3F8B4
	jne	@@3	;@3F8B7
	mov	ax, 0A7h	;@3F8B9
	push	ax	;@3F8BC
	push	si	;@3F8BD
	call	far ptr PM_0B44F	;@3F8BE
@@2:	mov	si, ax	;@3F8C3
	jmp	@@12	;@3F8C5
@@3:	mov	es, word ptr ds:[83A2h]	;@3F8C8
	mov	bx, word ptr es:[si+0Ah]	;@3F8CC
	cmp	word ptr es:[bx], 2	;@3F8D0
	je	@@4	;@3F8D4
	mov	bx, word ptr es:[si+0Ah]	;@3F8D6
	cmp	word ptr es:[bx], 3	;@3F8DA
	jne	@@5	;@3F8DE
@@4:	push	si	;@3F8E0
	push	word ptr ds:[14A4h]	;@3F8E1
	push	word ptr ds:[14A2h]	;@3F8E5
	push	word ptr ds:[14A0h]	;@3F8E9
	push	word ptr ds:[149Eh]	;@3F8ED
	push	word ptr ds:[14C8h]	;@3F8F1
	push	word ptr ds:[14C6h]	;@3F8F5
	call	FOLD_CONSTANT_OPERANDS	;@3F8F9
	jmp	@@2	;@3F8FC
@@5:	mov	es, word ptr ds:[83A2h]	;@3F8FE
	cmp	word ptr es:[di], 3	;@3F902
	jne	@@8	;@3F906
	push	ss	;@3F908
	lea	ax, [bp-0Eh]	;@3F909
	push	ax	;@3F90C
	push	word ptr ds:[83A2h]	;@3F90D
	mov	ax, di	;@3F911
	add	ax, 0Ah	;@3F913
	push	ax	;@3F916
	mov	ax, 0Ah	;@3F917
	push	ax	;@3F91A
	call	far ptr PM_0AAA3	;@3F91B
	push	ss	;@3F920
	lea	ax, [bp-0Eh]	;@3F921
	push	ax	;@3F924
	push	ds	;@3F925
	mov	ax, 9D7h	;@3F926
	push	ax	;@3F929
	call	far ptr PM_05D96	;@3F92A
	or	ax, ax	;@3F92F
	jne	@@6	;@3F931
	jmp	short @@9	;@3F933
@@6:	push	ss	;@3F935
	lea	ax, [bp-0Eh]	;@3F936
	push	ax	;@3F939
	push	ds	;@3F93A
	mov	ax, 9E1h	;@3F93B
	push	ax	;@3F93E
	call	far ptr PM_05D96	;@3F93F
	or	ax, ax	;@3F944
	je	@@7	;@3F946
	jmp	@@12	;@3F948
@@7:	mov	ax, 2Eh	;@3F94B
	push	ax	;@3F94E
	push	si	;@3F94F
	call	REPLACE_WITH_LEFT	;@3F950
	push	ax	;@3F953
	call	WRAP_IN_UNARY_NODE	;@3F954
	mov	si, ax	;@3F957
	jmp	@@12	;@3F959
@@8:	mov	es, word ptr ds:[83A2h]	;@3F95C
	cmp	word ptr es:[di+0Ch], 0	;@3F960
	jne	@@10	;@3F965
	cmp	word ptr es:[di+0Ah], 1	;@3F967
	jne	@@10	;@3F96C
@@9:	push	si	;@3F96E
	call	REPLACE_WITH_LEFT	;@3F96F
	jmp	@@2	;@3F972
@@10:	mov	es, word ptr ds:[83A2h]	;@3F975
	cmp	word ptr es:[di+0Ch], -1	;@3F979
	jne	@@11	;@3F97E
	cmp	word ptr es:[di+0Ah], -1	;@3F980
	jne	@@11	;@3F985
	mov	ax, 2Eh	;@3F987
	push	ax	;@3F98A
	push	si	;@3F98B
	call	REPLACE_WITH_LEFT	;@3F98C
	push	ax	;@3F98F
	call	WRAP_IN_UNARY_NODE	;@3F990
	jmp	@@2	;@3F993
@@11:	mov	es, word ptr ds:[83A2h]	;@3F996
	mov	bx, word ptr es:[si+8]	;@3F99A
	mov	es, word ptr ds:[65B6h]	;@3F99E
	mov	bx, word ptr es:[bx]	;@3F9A2
	test	byte ptr [bx+9EAh], 20h	;@3F9A5
	je	@@12	;@3F9AA
	mov	es, word ptr ds:[83A2h]	;@3F9AC
	push	word ptr es:[di+0Ch]	;@3F9B0
	push	word ptr es:[di+0Ah]	;@3F9B4
	push	ss	;@3F9B8
	lea	ax, [bp-1]	;@3F9B9
	push	ax	;@3F9BC
	push	ss	;@3F9BD
	lea	ax, [bp-4]	;@3F9BE
	push	ax	;@3F9C1
	call	POWER_OF_TWO_SHIFT	;@3F9C2
	cmp	byte ptr [bp-1], 0	;@3F9C5
	je	@@12	;@3F9C9
	mov	es, word ptr ds:[83A2h]	;@3F9CB
	mov	word ptr es:[si], 0Eh	;@3F9CF
	mov	ax, word ptr [bp-4]	;@3F9D4
	cwd	;@3F9D7
	mov	word ptr es:[di+0Ch], dx	;@3F9D8
	mov	word ptr es:[di+0Ah], ax	;@3F9DC
	les	bx, dword ptr ds:[6638h]	;@3F9E0
	mov	ax, word ptr es:[bx+4]	;@3F9E4
	mov	es, word ptr ds:[83A2h]	;@3F9E8
	mov	word ptr es:[di+8], ax	;@3F9EC
@@12:	mov	ax, si	;@3F9F0
	pop	di	;@3F9F2
	pop	si	;@3F9F3
	mov	sp, bp	;@3F9F4
	pop	bp	;@3F9F6
	dec	bp	;@3F9F7
	ret	2	;@3F9F8
SIMPLIFY_MODULO:	inc	bp	;@3F9FB
	push	bp	;@3F9FC
	mov	bp, sp	;@3F9FD
	sub	sp, 4	;@3F9FF
	push	si	;@3FA02
	push	di	;@3FA03
	mov	si, word ptr [bp+4]	;@3FA04
	mov	es, word ptr ds:[83A2h]	;@3FA07
	mov	di, word ptr es:[si+0Ch]	;@3FA0B
	cmp	word ptr es:[di], 2	;@3FA0F
	je	@@1	;@3FA13
	cmp	word ptr es:[di], 3	;@3FA15
	je	@@1	;@3FA19
	jmp	@@7	;@3FA1B
@@1:	push	di	;@3FA1E
	push	cs	;@3FA1F
	call	CONSTANT_TRUTH_VALUE_O099	;@3FA20
	or	ax, ax	;@3FA23
	jne	@@3	;@3FA25
	mov	ax, 0A7h	;@3FA27
	push	ax	;@3FA2A
	push	si	;@3FA2B
	call	far ptr PM_0B44F	;@3FA2C
@@2:	mov	si, ax	;@3FA31
	jmp	@@7	;@3FA33
@@3:	mov	es, word ptr ds:[83A2h]	;@3FA36
	mov	bx, word ptr es:[si+0Ah]	;@3FA3A
	cmp	word ptr es:[bx], 2	;@3FA3E
	je	@@4	;@3FA42
	mov	bx, word ptr es:[si+0Ah]	;@3FA44
	cmp	word ptr es:[bx], 3	;@3FA48
	jne	@@5	;@3FA4C
@@4:	push	si	;@3FA4E
	push	word ptr ds:[14ACh]	;@3FA4F
	push	word ptr ds:[14AAh]	;@3FA53
	push	word ptr ds:[14A8h]	;@3FA57
	push	word ptr ds:[14A6h]	;@3FA5B
	push	word ptr ds:[14D4h]	;@3FA5F
	push	word ptr ds:[14D2h]	;@3FA63
	call	FOLD_CONSTANT_OPERANDS	;@3FA67
	jmp	@@2	;@3FA6A
@@5:	mov	es, word ptr ds:[83A2h]	;@3FA6C
	mov	bx, word ptr es:[si+0Ch]	;@3FA70
	cmp	word ptr es:[bx], 2	;@3FA74
	jne	@@7	;@3FA78
	cmp	word ptr es:[di+0Ch], 0	;@3FA7A
	jne	@@6	;@3FA7F
	cmp	word ptr es:[di+0Ah], 1	;@3FA81
	jne	@@6	;@3FA86
	xor	ax, ax	;@3FA88
	xor	dx, dx	;@3FA8A
	push	ax	;@3FA8C
	push	dx	;@3FA8D
	push	si	;@3FA8E
	call	REPLACE_WITH_TYPED_CONSTANT	;@3FA8F
	jmp	@@2	;@3FA92
@@6:	mov	es, word ptr ds:[83A2h]	;@3FA94
	mov	bx, word ptr es:[si+8]	;@3FA98
	mov	es, word ptr ds:[65B6h]	;@3FA9C
	mov	bx, word ptr es:[bx]	;@3FAA0
	test	byte ptr [bx+9EAh], 20h	;@3FAA3
	je	@@7	;@3FAA8
	mov	es, word ptr ds:[83A2h]	;@3FAAA
	push	word ptr es:[di+0Ch]	;@3FAAE
	push	word ptr es:[di+0Ah]	;@3FAB2
	push	ss	;@3FAB6
	lea	ax, [bp-1]	;@3FAB7
	push	ax	;@3FABA
	push	ss	;@3FABB
	lea	ax, [bp-4]	;@3FABC
	push	ax	;@3FABF
	call	POWER_OF_TWO_SHIFT	;@3FAC0
	cmp	byte ptr [bp-1], 0	;@3FAC3
	je	@@7	;@3FAC7
	mov	es, word ptr ds:[83A2h]	;@3FAC9
	mov	word ptr es:[si], 0Fh	;@3FACD
	sub	word ptr es:[di+0Ah], 1	;@3FAD2
	sbb	word ptr es:[di+0Ch], 0	;@3FAD7
@@7:	mov	ax, si	;@3FADC
	pop	di	;@3FADE
	pop	si	;@3FADF
	mov	sp, bp	;@3FAE0
	pop	bp	;@3FAE2
	dec	bp	;@3FAE3
	ret	2	;@3FAE4
BOTH_SAME_KIND_CONSTANT:	inc	bp	;@3FAE7
	push	bp	;@3FAE8
	mov	bp, sp	;@3FAE9
	push	si	;@3FAEB
	push	di	;@3FAEC
	mov	si, word ptr [bp+6]	;@3FAED
	mov	di, word ptr [bp+4]	;@3FAF0
	mov	es, word ptr ds:[83A2h]	;@3FAF3
	cmp	word ptr es:[si], 2	;@3FAF7
	je	@@1	;@3FAFB
	cmp	word ptr es:[si], 3	;@3FAFD
	jne	@@2	;@3FB01
@@1:	mov	es, word ptr ds:[83A2h]	;@3FB03
	mov	ax, word ptr es:[si]	;@3FB07
	cmp	ax, word ptr es:[di]	;@3FB0A
	jne	@@2	;@3FB0D
	mov	ax, 1	;@3FB0F
	jmp	short @@3	;@3FB12
@@2:	xor	ax, ax	;@3FB14
@@3:	pop	di	;@3FB16
	pop	si	;@3FB17
	pop	bp	;@3FB18
	dec	bp	;@3FB19
	ret	4	;@3FB1A
SIMPLIFY_ADD:	inc	bp	;@3FB1D
	push	bp	;@3FB1E
	mov	bp, sp	;@3FB1F
	sub	sp, 0Ch	;@3FB21
	push	si	;@3FB24
	push	di	;@3FB25
	mov	bx, word ptr [bp+4]	;@3FB26
	mov	es, word ptr ds:[83A2h]	;@3FB29
	mov	bx, word ptr es:[bx+0Ah]	;@3FB2D
	cmp	word ptr es:[bx], 2	;@3FB31
	je	@@1	;@3FB35
	mov	bx, word ptr [bp+4]	;@3FB37
	mov	bx, word ptr es:[bx+0Ah]	;@3FB3A
	cmp	word ptr es:[bx], 3	;@3FB3E
	jne	@@2	;@3FB42
@@1:	push	word ptr [bp+4]	;@3FB44
	call	far ptr PM_0B3C8	;@3FB47
	mov	word ptr [bp+4], ax	;@3FB4C
@@2:	mov	bx, word ptr [bp+4]	;@3FB4F
	mov	es, word ptr ds:[83A2h]	;@3FB52
	mov	si, word ptr es:[bx+0Ah]	;@3FB56
	mov	di, word ptr es:[bx+0Ch]	;@3FB5A
	mov	ax, word ptr es:[bx+8]	;@3FB5E
	mov	word ptr [bp-8], ax	;@3FB62
	push	word ptr [bp-8]	;@3FB65
	call	far ptr PM_0AD1F	;@3FB68
	mov	word ptr [bp-0Ch], ax	;@3FB6D
	mov	byte ptr [bp-5], 0	;@3FB70
	mov	byte ptr [bp-6], 0	;@3FB74
	mov	es, word ptr ds:[65B6h]	;@3FB78
	mov	bx, word ptr [bp-8]	;@3FB7C
	mov	bx, word ptr es:[bx]	;@3FB7F
	test	byte ptr [bx+9EAh], 1	;@3FB82
	jne	@@3	;@3FB87
	jmp	@@19	;@3FB89
@@3:	mov	es, word ptr ds:[83A2h]	;@3FB8C
	cmp	word ptr es:[si], 8	;@3FB90
	jne	@@7	;@3FB94
	mov	bx, word ptr es:[si+0Ch]	;@3FB96
	cmp	word ptr es:[bx], 2	;@3FB9A
	je	@@4	;@3FB9E
	mov	bx, word ptr es:[si+0Ch]	;@3FBA0
	cmp	word ptr es:[bx], 3	;@3FBA4
	jne	@@6	;@3FBA8
@@4:	mov	es, word ptr ds:[83A2h]	;@3FBAA
	mov	bx, word ptr es:[si+0Ch]	;@3FBAE
	mov	bx, word ptr es:[bx+8]	;@3FBB2
	mov	es, word ptr ds:[65B6h]	;@3FBB6
	mov	bx, word ptr es:[bx]	;@3FBBA
	test	byte ptr [bx+9EAh], 1	;@3FBBD
	je	@@6	;@3FBC2
	mov	es, word ptr ds:[83A2h]	;@3FBC4
	mov	bx, word ptr es:[si+0Ch]	;@3FBC8
	push	word ptr es:[bx+8]	;@3FBCC
	call	far ptr PM_0AD1F	;@3FBD0
	cmp	ax, word ptr [bp-0Ch]	;@3FBD5
	jne	@@6	;@3FBD8
@@5:	mov	ax, 1	;@3FBDA
	jmp	short @@10	;@3FBDD
@@6:	jmp	short @@9	;@3FBDF
	db	0EBh, 52h	;@3FBE1
@@7:	mov	es, word ptr ds:[83A2h]	;@3FBE3
	cmp	word ptr es:[si], 9	;@3FBE7
	jne	@@11	;@3FBEB
	mov	bx, word ptr es:[si+0Ah]	;@3FBED
	cmp	word ptr es:[bx], 2	;@3FBF1
	je	@@8	;@3FBF5
	mov	bx, word ptr es:[si+0Ah]	;@3FBF7
	cmp	word ptr es:[bx], 3	;@3FBFB
	jne	@@9	;@3FBFF
@@8:	mov	es, word ptr ds:[83A2h]	;@3FC01
	mov	bx, word ptr es:[si+0Ah]	;@3FC05
	mov	bx, word ptr es:[bx+8]	;@3FC09
	mov	es, word ptr ds:[65B6h]	;@3FC0D
	mov	bx, word ptr es:[bx]	;@3FC11
	test	byte ptr [bx+9EAh], 1	;@3FC14
	je	@@9	;@3FC19
	mov	es, word ptr ds:[83A2h]	;@3FC1B
	mov	bx, word ptr es:[si+0Ah]	;@3FC1F
	push	word ptr es:[bx+8]	;@3FC23
	call	far ptr PM_0AD1F	;@3FC27
	cmp	ax, word ptr [bp-0Ch]	;@3FC2C
	jne	@@9	;@3FC2F
	jmp	@@5	;@3FC31
@@9:	xor	ax, ax	;@3FC33
@@10:	mov	byte ptr [bp-5], al	;@3FC35
@@11:	mov	es, word ptr ds:[83A2h]	;@3FC38
	cmp	word ptr es:[di], 8	;@3FC3C
	jne	@@15	;@3FC40
	mov	bx, word ptr es:[di+0Ch]	;@3FC42
	cmp	word ptr es:[bx], 2	;@3FC46
	je	@@12	;@3FC4A
	mov	bx, word ptr es:[di+0Ch]	;@3FC4C
	cmp	word ptr es:[bx], 3	;@3FC50
	jne	@@14	;@3FC54
@@12:	mov	es, word ptr ds:[83A2h]	;@3FC56
	mov	bx, word ptr es:[di+0Ch]	;@3FC5A
	mov	bx, word ptr es:[bx+8]	;@3FC5E
	mov	es, word ptr ds:[65B6h]	;@3FC62
	mov	bx, word ptr es:[bx]	;@3FC66
	test	byte ptr [bx+9EAh], 1	;@3FC69
	je	@@14	;@3FC6E
	mov	es, word ptr ds:[83A2h]	;@3FC70
	mov	bx, word ptr es:[di+0Ch]	;@3FC74
	push	word ptr es:[bx+8]	;@3FC78
	call	far ptr PM_0AD1F	;@3FC7C
	cmp	ax, word ptr [bp-0Ch]	;@3FC81
	jne	@@14	;@3FC84
@@13:	mov	ax, 1	;@3FC86
	jmp	short @@18	;@3FC89
@@14:	jmp	short @@17	;@3FC8B
	db	0EBh, 52h	;@3FC8D
@@15:	mov	es, word ptr ds:[83A2h]	;@3FC8F
	cmp	word ptr es:[di], 9	;@3FC93
	jne	@@19	;@3FC97
	mov	bx, word ptr es:[di+0Ah]	;@3FC99
	cmp	word ptr es:[bx], 2	;@3FC9D
	je	@@16	;@3FCA1
	mov	bx, word ptr es:[di+0Ah]	;@3FCA3
	cmp	word ptr es:[bx], 3	;@3FCA7
	jne	@@17	;@3FCAB
@@16:	mov	es, word ptr ds:[83A2h]	;@3FCAD
	mov	bx, word ptr es:[di+0Ah]	;@3FCB1
	mov	bx, word ptr es:[bx+8]	;@3FCB5
	mov	es, word ptr ds:[65B6h]	;@3FCB9
	mov	bx, word ptr es:[bx]	;@3FCBD
	test	byte ptr [bx+9EAh], 1	;@3FCC0
	je	@@17	;@3FCC5
	mov	es, word ptr ds:[83A2h]	;@3FCC7
	mov	bx, word ptr es:[di+0Ah]	;@3FCCB
	push	word ptr es:[bx+8]	;@3FCCF
	call	far ptr PM_0AD1F	;@3FCD3
	cmp	ax, word ptr [bp-0Ch]	;@3FCD8
	jne	@@17	;@3FCDB
	jmp	@@13	;@3FCDD
@@17:	xor	ax, ax	;@3FCDF
@@18:	mov	byte ptr [bp-6], al	;@3FCE1
@@19:	push	si	;@3FCE4
	push	di	;@3FCE5
	call	BOTH_SAME_KIND_CONSTANT	;@3FCE6
	or	al, al	;@3FCE9
	je	@@20	;@3FCEB
	push	word ptr [bp+4]	;@3FCED
	call	far ptr PM_0B3EB	;@3FCF0
	push	si	;@3FCF5
	push	di	;@3FCF6
	push	word ptr [bp-8]	;@3FCF7
	push	word ptr ds:[148Ch]	;@3FCFA
	push	word ptr ds:[148Ah]	;@3FCFE
	push	word ptr ds:[1488h]	;@3FD02
	push	word ptr ds:[1486h]	;@3FD06
	push	word ptr ds:[14CCh]	;@3FD0A
	push	word ptr ds:[14CAh]	;@3FD0E
	call	APPLY_CONSTANT_OP	;@3FD12
	jmp	@@48	;@3FD15
@@20:	mov	es, word ptr ds:[83A2h]	;@3FD18
	cmp	word ptr es:[di], 2	;@3FD1C
	je	@@21	;@3FD20
	cmp	word ptr es:[di], 3	;@3FD22
	je	@@21	;@3FD26
	jmp	@@30	;@3FD28
@@21:	push	di	;@3FD2B
	push	cs	;@3FD2C
	call	CONSTANT_TRUTH_VALUE_O099	;@3FD2D
	or	ax, ax	;@3FD30
	jne	@@22	;@3FD32
	push	word ptr [bp+4]	;@3FD34
	call	REPLACE_WITH_LEFT	;@3FD37
	jmp	@@48	;@3FD3A
@@22:	cmp	byte ptr [bp-5], 0	;@3FD3D
	jne	@@23	;@3FD41
	jmp	@@27	;@3FD43
@@23:	mov	es, word ptr ds:[83A2h]	;@3FD46
	cmp	word ptr es:[si], 8	;@3FD4A
	jne	@@25	;@3FD4E
	push	word ptr es:[si+0Ch]	;@3FD50
	push	di	;@3FD54
	call	BOTH_SAME_KIND_CONSTANT	;@3FD55
	or	al, al	;@3FD58
	jne	@@24	;@3FD5A
	jmp	@@47	;@3FD5C
@@24:	mov	es, word ptr ds:[83A2h]	;@3FD5F
	push	word ptr es:[si+0Ch]	;@3FD63
	push	di	;@3FD67
	push	word ptr [bp-8]	;@3FD68
	push	word ptr ds:[148Ch]	;@3FD6B
	push	word ptr ds:[148Ah]	;@3FD6F
	push	word ptr ds:[1488h]	;@3FD73
	push	word ptr ds:[1486h]	;@3FD77
	push	word ptr ds:[14CCh]	;@3FD7B
	push	word ptr ds:[14CAh]	;@3FD7F
	call	APPLY_CONSTANT_OP	;@3FD83
	mov	es, word ptr ds:[83A2h]	;@3FD86
	mov	word ptr es:[si+0Ch], ax	;@3FD8A
	push	word ptr [bp+4]	;@3FD8E
	call	far ptr PM_0B3EB	;@3FD91
	mov	word ptr [bp+4], si	;@3FD96
	jmp	@@47	;@3FD99
@@25:	mov	es, word ptr ds:[83A2h]	;@3FD9C
	push	word ptr es:[si+0Ah]	;@3FDA0
	push	di	;@3FDA4
	call	BOTH_SAME_KIND_CONSTANT	;@3FDA5
	or	al, al	;@3FDA8
	jne	@@26	;@3FDAA
	jmp	@@47	;@3FDAC
@@26:	mov	es, word ptr ds:[83A2h]	;@3FDAF
	push	word ptr es:[si+0Ah]	;@3FDB3
	push	di	;@3FDB7
	push	word ptr [bp-8]	;@3FDB8
	push	word ptr ds:[148Ch]	;@3FDBB
	push	word ptr ds:[148Ah]	;@3FDBF
	push	word ptr ds:[1488h]	;@3FDC3
	push	word ptr ds:[1486h]	;@3FDC7
	push	word ptr ds:[14CCh]	;@3FDCB
	push	word ptr ds:[14CAh]	;@3FDCF
	call	APPLY_CONSTANT_OP	;@3FDD3
	mov	es, word ptr ds:[83A2h]	;@3FDD6
	mov	word ptr es:[si+0Ah], ax	;@3FDDA
	push	word ptr [bp+4]	;@3FDDE
	call	far ptr PM_0B3EB	;@3FDE1
	mov	word ptr [bp+4], si	;@3FDE6
	jmp	@@47	;@3FDE9
@@27:	mov	es, word ptr ds:[83A2h]	;@3FDEC
	cmp	word ptr es:[si], 32h	;@3FDF0
	je	@@28	;@3FDF4
	jmp	@@47	;@3FDF6
@@28:	mov	bx, word ptr es:[si+0Ah]	;@3FDF9
	cmp	word ptr es:[bx], 1	;@3FDFD
	je	@@29	;@3FE01
	jmp	@@47	;@3FE03
@@29:	mov	ax, word ptr es:[di+0Ah]	;@3FE06
	mov	bx, word ptr es:[si+0Ah]	;@3FE0A
	add	word ptr es:[bx+0Ch], ax	;@3FE0E
	push	word ptr [bp+4]	;@3FE12
	call	far ptr PM_0B3EB	;@3FE15
	push	di	;@3FE1A
	call	far ptr PM_0B3EB	;@3FE1B
	mov	word ptr [bp+4], si	;@3FE20
	jmp	@@47	;@3FE23
@@30:	mov	al, byte ptr [bp-5]	;@3FE26
	cmp	al, byte ptr [bp-6]	;@3FE29
	je	@@33	;@3FE2C
	cmp	byte ptr [bp-6], 0	;@3FE2E
	je	@@31	;@3FE32
	push	word ptr [bp+4]	;@3FE34
	call	far ptr PM_0B3C8	;@3FE37
	mov	word ptr [bp+4], ax	;@3FE3C
@@31:	mov	bx, word ptr [bp+4]	;@3FE3F
	mov	es, word ptr ds:[83A2h]	;@3FE42
	mov	ax, word ptr es:[bx+0Ch]	;@3FE46
	mov	word ptr [bp-0Ah], ax	;@3FE4A
	mov	bx, word ptr es:[bx+0Ah]	;@3FE4D
	cmp	word ptr es:[bx], 8	;@3FE51
	jne	@@32	;@3FE55
	mov	bx, word ptr [bp+4]	;@3FE57
	mov	bx, word ptr es:[bx+0Ah]	;@3FE5A
	mov	ax, word ptr es:[bx+0Ch]	;@3FE5E
	mov	bx, word ptr [bp+4]	;@3FE62
	mov	word ptr es:[bx+0Ch], ax	;@3FE65
	mov	bx, word ptr es:[bx+0Ah]	;@3FE69
	jmp	@@46	;@3FE6D
@@32:	mov	bx, word ptr [bp+4]	;@3FE70
	mov	es, word ptr ds:[83A2h]	;@3FE73
	mov	bx, word ptr es:[bx+0Ah]	;@3FE77
	mov	ax, word ptr es:[bx+0Ah]	;@3FE7B
	mov	bx, word ptr [bp+4]	;@3FE7F
	mov	word ptr es:[bx+0Ch], ax	;@3FE82
	mov	bx, word ptr es:[bx+0Ah]	;@3FE86
	mov	ax, word ptr [bp-0Ah]	;@3FE8A
	mov	word ptr es:[bx+0Ah], ax	;@3FE8D
	jmp	@@47	;@3FE91
@@33:	cmp	byte ptr [bp-5], 0	;@3FE94
	jne	@@34	;@3FE98
	jmp	@@47	;@3FE9A
@@34:	cmp	byte ptr [bp-6], 0	;@3FE9D
	jne	@@35	;@3FEA1
	jmp	@@47	;@3FEA3
@@35:	mov	es, word ptr ds:[83A2h]	;@3FEA6
	cmp	word ptr es:[si], 9	;@3FEAA
	jne	@@36	;@3FEAE
	mov	ax, word ptr es:[si+0Ah]	;@3FEB0
	jmp	short @@37	;@3FEB4
@@36:	mov	es, word ptr ds:[83A2h]	;@3FEB6
	mov	ax, word ptr es:[si+0Ch]	;@3FEBA
@@37:	mov	word ptr [bp-2], ax	;@3FEBE
	mov	es, word ptr ds:[83A2h]	;@3FEC1
	cmp	word ptr es:[di], 9	;@3FEC5
	jne	@@38	;@3FEC9
	mov	ax, word ptr es:[di+0Ah]	;@3FECB
	jmp	short @@39	;@3FECF
@@38:	mov	es, word ptr ds:[83A2h]	;@3FED1
	mov	ax, word ptr es:[di+0Ch]	;@3FED5
@@39:	mov	word ptr [bp-4], ax	;@3FED9
	push	word ptr [bp-2]	;@3FEDC
	push	word ptr [bp-4]	;@3FEDF
	call	BOTH_SAME_KIND_CONSTANT	;@3FEE2
	or	al, al	;@3FEE5
	jne	@@40	;@3FEE7
	jmp	@@47	;@3FEE9
@@40:	push	word ptr [bp-2]	;@3FEEC
	push	word ptr [bp-4]	;@3FEEF
	mov	bx, word ptr [bp-2]	;@3FEF2
	mov	es, word ptr ds:[83A2h]	;@3FEF5
	push	word ptr es:[bx+8]	;@3FEF9
	mov	bx, word ptr [bp-4]	;@3FEFD
	push	word ptr es:[bx+8]	;@3FF00
	call	far ptr PM_0B3A0	;@3FF04
	push	ax	;@3FF09
	push	word ptr ds:[148Ch]	;@3FF0A
	push	word ptr ds:[148Ah]	;@3FF0E
	push	word ptr ds:[1488h]	;@3FF12
	push	word ptr ds:[1486h]	;@3FF16
	push	word ptr ds:[14CCh]	;@3FF1A
	push	word ptr ds:[14CAh]	;@3FF1E
	call	APPLY_CONSTANT_OP	;@3FF22
	mov	word ptr [bp-0Ah], ax	;@3FF25
	mov	es, word ptr ds:[83A2h]	;@3FF28
	cmp	word ptr es:[si], 9	;@3FF2C
	jne	@@41	;@3FF30
	cmp	word ptr es:[di], 9	;@3FF32
	jne	@@41	;@3FF36
	mov	ax, word ptr es:[si+0Ch]	;@3FF38
	mov	word ptr es:[di+0Ah], ax	;@3FF3C
	mov	word ptr es:[di], 8	;@3FF40
	mov	bx, word ptr [bp+4]	;@3FF45
	push	word ptr es:[bx+0Ah]	;@3FF48
	call	far ptr PM_0B3EB	;@3FF4C
	mov	bx, word ptr [bp+4]	;@3FF51
	mov	es, word ptr ds:[83A2h]	;@3FF54
	mov	ax, word ptr [bp-0Ah]	;@3FF58
	mov	word ptr es:[bx+0Ah], ax	;@3FF5B
	mov	word ptr es:[bx], 9	;@3FF5F
	jmp	short @@47	;@3FF64
@@41:	mov	es, word ptr ds:[83A2h]	;@3FF66
	cmp	word ptr es:[si], 8	;@3FF6A
	jne	@@44	;@3FF6E
	cmp	word ptr es:[di], 8	;@3FF70
	jne	@@42	;@3FF74
	mov	ax, word ptr es:[di+0Ah]	;@3FF76
	jmp	short @@43	;@3FF7A
@@42:	mov	es, word ptr ds:[83A2h]	;@3FF7C
	mov	ax, word ptr es:[di+0Ch]	;@3FF80
@@43:	mov	es, word ptr ds:[83A2h]	;@3FF84
	mov	word ptr es:[si+0Ch], ax	;@3FF88
	mov	es, word ptr ds:[83A2h]	;@3FF8C
	mov	ax, word ptr es:[di]	;@3FF90
	mov	word ptr es:[si], ax	;@3FF93
	jmp	short @@45	;@3FF96
@@44:	mov	es, word ptr ds:[83A2h]	;@3FF98
	mov	ax, word ptr es:[di+0Ah]	;@3FF9C
	mov	word ptr es:[si+0Ah], ax	;@3FFA0
@@45:	push	di	;@3FFA4
	call	far ptr PM_0B3EB	;@3FFA5
	mov	bx, word ptr [bp+4]	;@3FFAA
@@46:	mov	es, word ptr ds:[83A2h]	;@3FFAD
	mov	ax, word ptr [bp-0Ah]	;@3FFB1
	mov	word ptr es:[bx+0Ch], ax	;@3FFB4
@@47:	mov	ax, word ptr [bp+4]	;@3FFB8
@@48:	pop	di	;@3FFBB
	pop	si	;@3FFBC
	mov	sp, bp	;@3FFBD
	pop	bp	;@3FFBF
	dec	bp	;@3FFC0
	ret	2	;@3FFC1
FOLD_FAR_POINTER_CONSTANT:	inc	bp	;@3FFC4
	push	bp	;@3FFC5
	mov	bp, sp	;@3FFC6
	push	si	;@3FFC8
	mov	si, word ptr [bp+4]	;@3FFC9
	mov	es, word ptr ds:[83A2h]	;@3FFCC
	mov	bx, word ptr es:[si+0Ah]	;@3FFD0
	cmp	word ptr es:[bx], 2	;@3FFD4
	jne	@@1	;@3FFD8
	mov	bx, word ptr es:[si+0Ch]	;@3FFDA
	cmp	word ptr es:[bx], 2	;@3FFDE
	jne	@@1	;@3FFE2
	mov	bx, word ptr es:[si+0Ah]	;@3FFE4
	mov	ax, word ptr es:[bx+0Ah]	;@3FFE8
	xor	dx, dx	;@3FFEC
	mov	bx, word ptr es:[si+0Ch]	;@3FFEE
	add	dx, word ptr es:[bx+0Ah]	;@3FFF2
	adc	ax, word ptr es:[bx+0Ch]	;@3FFF6
	push	ax	;@3FFFA
	push	dx	;@3FFFB
	push	si	;@3FFFC
	call	REPLACE_WITH_TYPED_CONSTANT	;@3FFFD
	jmp	short @@2	;@40000
@@1:	mov	ax, si	;@40002
@@2:	pop	si	;@40004
	pop	bp	;@40005
	dec	bp	;@40006
	ret	2	;@40007
SIMPLIFY_SUBTRACT:	inc	bp	;@4000A
	push	bp	;@4000B
	mov	bp, sp	;@4000C
	sub	sp, 0Ch	;@4000E
	push	si	;@40011
	push	di	;@40012
	mov	bx, word ptr [bp+4]	;@40013
	mov	es, word ptr ds:[83A2h]	;@40016
	mov	di, word ptr es:[bx+0Ah]	;@4001A
	mov	si, word ptr es:[bx+0Ch]	;@4001E
	cmp	word ptr es:[di], 2	;@40022
	je	@@1	;@40026
	cmp	word ptr es:[di], 3	;@40028
	jne	@@2	;@4002C
@@1:	mov	ax, 1	;@4002E
	jmp	short @@3	;@40031
@@2:	xor	ax, ax	;@40033
@@3:	mov	byte ptr [bp-1], al	;@40035
	mov	es, word ptr ds:[83A2h]	;@40038
	cmp	word ptr es:[si], 2	;@4003C
	je	@@4	;@40040
	cmp	word ptr es:[si], 3	;@40042
	jne	@@5	;@40046
@@4:	mov	ax, 1	;@40048
	jmp	short @@6	;@4004B
@@5:	xor	ax, ax	;@4004D
@@6:	mov	byte ptr [bp-2], al	;@4004F
	mov	bx, word ptr [bp+4]	;@40052
	mov	es, word ptr ds:[83A2h]	;@40055
	push	word ptr es:[bx+8]	;@40059
	call	far ptr PM_0AD1F	;@4005D
	mov	word ptr [bp-0Ch], ax	;@40062
	mov	byte ptr [bp-3], 0	;@40065
	mov	byte ptr [bp-4], 0	;@40069
	mov	bx, word ptr [bp+4]	;@4006D
	mov	es, word ptr ds:[83A2h]	;@40070
	mov	bx, word ptr es:[bx+8]	;@40074
	mov	es, word ptr ds:[65B6h]	;@40078
	mov	bx, word ptr es:[bx]	;@4007C
	test	byte ptr [bx+9EAh], 1	;@4007F
	jne	@@7	;@40084
	jmp	@@25	;@40086
@@7:	mov	es, word ptr ds:[83A2h]	;@40089
	mov	bx, word ptr es:[di+8]	;@4008D
	mov	es, word ptr ds:[65B6h]	;@40091
	mov	bx, word ptr es:[bx]	;@40095
	test	byte ptr [bx+9EAh], 1	;@40098
	jne	@@8	;@4009D
	jmp	@@25	;@4009F
@@8:	mov	es, word ptr ds:[83A2h]	;@400A2
	mov	bx, word ptr es:[si+8]	;@400A6
	mov	es, word ptr ds:[65B6h]	;@400AA
	mov	bx, word ptr es:[bx]	;@400AE
	test	byte ptr [bx+9EAh], 1	;@400B1
	jne	@@9	;@400B6
	jmp	@@25	;@400B8
@@9:	mov	es, word ptr ds:[83A2h]	;@400BB
	cmp	word ptr es:[di], 8	;@400BF
	jne	@@13	;@400C3
	mov	bx, word ptr es:[di+0Ch]	;@400C5
	cmp	word ptr es:[bx], 2	;@400C9
	je	@@10	;@400CD
	mov	bx, word ptr es:[di+0Ch]	;@400CF
	cmp	word ptr es:[bx], 3	;@400D3
	jne	@@12	;@400D7
@@10:	mov	es, word ptr ds:[83A2h]	;@400D9
	mov	bx, word ptr es:[di+0Ch]	;@400DD
	mov	bx, word ptr es:[bx+8]	;@400E1
	mov	es, word ptr ds:[65B6h]	;@400E5
	mov	bx, word ptr es:[bx]	;@400E9
	test	byte ptr [bx+9EAh], 1	;@400EC
	je	@@12	;@400F1
	mov	es, word ptr ds:[83A2h]	;@400F3
	mov	bx, word ptr es:[di+0Ch]	;@400F7
	push	word ptr es:[bx+8]	;@400FB
	call	far ptr PM_0AD1F	;@400FF
	cmp	ax, word ptr [bp-0Ch]	;@40104
	jne	@@12	;@40107
@@11:	mov	ax, 1	;@40109
	jmp	short @@16	;@4010C
@@12:	jmp	short @@15	;@4010E
	db	0EBh, 52h	;@40110
@@13:	mov	es, word ptr ds:[83A2h]	;@40112
	cmp	word ptr es:[di], 9	;@40116
	jne	@@17	;@4011A
	mov	bx, word ptr es:[di+0Ah]	;@4011C
	cmp	word ptr es:[bx], 2	;@40120
	je	@@14	;@40124
	mov	bx, word ptr es:[di+0Ah]	;@40126
	cmp	word ptr es:[bx], 3	;@4012A
	jne	@@15	;@4012E
@@14:	mov	es, word ptr ds:[83A2h]	;@40130
	mov	bx, word ptr es:[di+0Ah]	;@40134
	mov	bx, word ptr es:[bx+8]	;@40138
	mov	es, word ptr ds:[65B6h]	;@4013C
	mov	bx, word ptr es:[bx]	;@40140
	test	byte ptr [bx+9EAh], 1	;@40143
	je	@@15	;@40148
	mov	es, word ptr ds:[83A2h]	;@4014A
	mov	bx, word ptr es:[di+0Ah]	;@4014E
	push	word ptr es:[bx+8]	;@40152
	call	far ptr PM_0AD1F	;@40156
	cmp	ax, word ptr [bp-0Ch]	;@4015B
	jne	@@15	;@4015E
	jmp	@@11	;@40160
@@15:	xor	ax, ax	;@40162
@@16:	mov	byte ptr [bp-3], al	;@40164
@@17:	mov	es, word ptr ds:[83A2h]	;@40167
	cmp	word ptr es:[si], 8	;@4016B
	jne	@@21	;@4016F
	mov	bx, word ptr es:[si+0Ch]	;@40171
	cmp	word ptr es:[bx], 2	;@40175
	je	@@18	;@40179
	mov	bx, word ptr es:[si+0Ch]	;@4017B
	cmp	word ptr es:[bx], 3	;@4017F
	jne	@@20	;@40183
@@18:	mov	es, word ptr ds:[83A2h]	;@40185
	mov	bx, word ptr es:[si+0Ch]	;@40189
	mov	bx, word ptr es:[bx+8]	;@4018D
	mov	es, word ptr ds:[65B6h]	;@40191
	mov	bx, word ptr es:[bx]	;@40195
	test	byte ptr [bx+9EAh], 1	;@40198
	je	@@20	;@4019D
	mov	es, word ptr ds:[83A2h]	;@4019F
	mov	bx, word ptr es:[si+0Ch]	;@401A3
	push	word ptr es:[bx+8]	;@401A7
	call	far ptr PM_0AD1F	;@401AB
	cmp	ax, word ptr [bp-0Ch]	;@401B0
	jne	@@20	;@401B3
@@19:	mov	ax, 1	;@401B5
	jmp	short @@24	;@401B8
@@20:	jmp	short @@23	;@401BA
	db	0EBh, 52h	;@401BC
@@21:	mov	es, word ptr ds:[83A2h]	;@401BE
	cmp	word ptr es:[si], 9	;@401C2
	jne	@@25	;@401C6
	mov	bx, word ptr es:[si+0Ah]	;@401C8
	cmp	word ptr es:[bx], 2	;@401CC
	je	@@22	;@401D0
	mov	bx, word ptr es:[si+0Ah]	;@401D2
	cmp	word ptr es:[bx], 3	;@401D6
	jne	@@23	;@401DA
@@22:	mov	es, word ptr ds:[83A2h]	;@401DC
	mov	bx, word ptr es:[si+0Ah]	;@401E0
	mov	bx, word ptr es:[bx+8]	;@401E4
	mov	es, word ptr ds:[65B6h]	;@401E8
	mov	bx, word ptr es:[bx]	;@401EC
	test	byte ptr [bx+9EAh], 1	;@401EF
	je	@@23	;@401F4
	mov	es, word ptr ds:[83A2h]	;@401F6
	mov	bx, word ptr es:[si+0Ah]	;@401FA
	push	word ptr es:[bx+8]	;@401FE
	call	far ptr PM_0AD1F	;@40202
	cmp	ax, word ptr [bp-0Ch]	;@40207
	jne	@@23	;@4020A
	jmp	@@19	;@4020C
@@23:	xor	ax, ax	;@4020E
@@24:	mov	byte ptr [bp-4], al	;@40210
@@25:	cmp	byte ptr [bp-4], 0	;@40213
	je	@@26	;@40217
	mov	al, byte ptr [bp-1]	;@40219
	mov	ah, 0	;@4021C
	or	ax, ax	;@4021E
	je	@@28	;@40220
@@26:	cmp	byte ptr [bp-3], 0	;@40222
	jne	@@27	;@40226
	jmp	@@35	;@40228
@@27:	mov	al, byte ptr [bp-2]	;@4022B
	mov	ah, 0	;@4022E
	or	ax, ax	;@40230
	je	@@28	;@40232
	jmp	@@35	;@40234
@@28:	cmp	byte ptr [bp-4], 0	;@40237
	jne	@@29	;@4023B
	jmp	@@32	;@4023D
@@29:	mov	es, word ptr ds:[83A2h]	;@40240
	cmp	word ptr es:[si], 9	;@40244
	jne	@@30	;@40248
	mov	ax, word ptr es:[si+0Ah]	;@4024A
	mov	word ptr [bp-0Ah], ax	;@4024E
	mov	word ptr es:[si+0Ah], di	;@40251
	mov	word ptr es:[si], 8	;@40255
	jmp	short @@31	;@4025A
@@30:	mov	es, word ptr ds:[83A2h]	;@4025C
	mov	ax, word ptr es:[si+0Ch]	;@40260
	mov	word ptr [bp-0Ah], ax	;@40264
	mov	word ptr es:[si+0Ch], di	;@40267
	mov	word ptr es:[si], 9	;@4026B
	push	si	;@40270
	call	far ptr PM_0B3C8	;@40271
	mov	bx, word ptr [bp+4]	;@40276
	mov	es, word ptr ds:[83A2h]	;@40279
	mov	word ptr es:[bx+0Ch], ax	;@4027D
@@31:	mov	bx, word ptr [bp+4]	;@40281
	mov	es, word ptr ds:[83A2h]	;@40284
	push	word ptr es:[bx+0Ch]	;@40288
	xor	ax, ax	;@4028C
	push	ax	;@4028E
	mov	ax, 1	;@4028F
	push	ax	;@40292
	call	SIMPLIFY_NODE	;@40293
	mov	bx, word ptr [bp+4]	;@40296
	mov	es, word ptr ds:[83A2h]	;@40299
	mov	word ptr es:[bx+0Ch], ax	;@4029D
	mov	ax, word ptr [bp-0Ah]	;@402A1
	mov	word ptr es:[bx+0Ah], ax	;@402A4
	push	word ptr [bp+4]	;@402A8
	call	far ptr PM_0B3C8	;@402AB
	mov	word ptr [bp+4], ax	;@402B0
	mov	byte ptr [bp-2], 1	;@402B3
	mov	byte ptr [bp-4], 0	;@402B7
	push	word ptr [bp-0Ah]	;@402BB
	jmp	short @@36	;@402BE
@@32:	mov	es, word ptr ds:[83A2h]	;@402C0
	cmp	word ptr es:[di], 9	;@402C4
	jne	@@33	;@402C8
	mov	ax, word ptr es:[di+0Ah]	;@402CA
	mov	word ptr [bp-0Ah], ax	;@402CE
	mov	word ptr es:[di+0Ah], si	;@402D1
	mov	word ptr es:[di], 8	;@402D5
	mov	bx, word ptr [bp+4]	;@402DA
	mov	word ptr es:[bx+0Ch], ax	;@402DD
	push	word ptr [bp+4]	;@402E1
	call	far ptr PM_0B3C8	;@402E4
	mov	word ptr [bp+4], ax	;@402E9
	jmp	short @@34	;@402EC
@@33:	mov	es, word ptr ds:[83A2h]	;@402EE
	mov	ax, word ptr es:[di+0Ch]	;@402F2
	mov	word ptr [bp-0Ah], ax	;@402F6
	mov	word ptr es:[di+0Ch], si	;@402F9
	mov	word ptr es:[di], 9	;@402FD
	mov	bx, word ptr [bp+4]	;@40302
	mov	word ptr es:[bx+0Ch], ax	;@40305
	mov	word ptr es:[bx], 8	;@40309
	mov	byte ptr [bp-2], 1	;@4030E
@@34:	mov	byte ptr [bp-3], 0	;@40312
	jmp	short @@37	;@40316
@@35:	cmp	byte ptr [bp-2], 0	;@40318
	je	@@37	;@4031C
	push	si	;@4031E
@@36:	call	NEGATE_CONSTANT	;@4031F
	mov	es, word ptr ds:[83A2h]	;@40322
	mov	bx, word ptr [bp+4]	;@40326
	mov	word ptr es:[bx], 8	;@40329
@@37:	cmp	byte ptr [bp-2], 0	;@4032E
	je	@@38	;@40332
	mov	es, word ptr ds:[83A2h]	;@40334
	mov	bx, word ptr [bp+4]	;@40338
	cmp	word ptr es:[bx], 8	;@4033B
	jne	@@38	;@4033F
	push	word ptr [bp+4]	;@40341
	call	SIMPLIFY_ADD	;@40344
	mov	word ptr [bp+4], ax	;@40347
	jmp	@@60	;@4034A
@@38:	cmp	byte ptr [bp-1], 0	;@4034D
	jne	@@39	;@40351
	jmp	@@46	;@40353
@@39:	cmp	byte ptr [bp-4], 0	;@40356
	jne	@@40	;@4035A
	jmp	@@44	;@4035C
@@40:	mov	es, word ptr ds:[83A2h]	;@4035F
	cmp	word ptr es:[si], 8	;@40363
	jne	@@41	;@40367
	mov	ax, word ptr es:[si+0Ch]	;@40369
	mov	word ptr [bp-6], ax	;@4036D
	mov	ax, word ptr es:[si+0Ah]	;@40370
	mov	bx, word ptr [bp+4]	;@40374
	mov	word ptr es:[bx+0Ch], ax	;@40377
	jmp	short @@42	;@4037B
@@41:	mov	es, word ptr ds:[83A2h]	;@4037D
	mov	ax, word ptr es:[si+0Ah]	;@40381
	mov	word ptr [bp-6], ax	;@40385
	mov	ax, word ptr es:[si+0Ch]	;@40388
	mov	bx, word ptr [bp+4]	;@4038C
	mov	word ptr es:[bx+0Ch], ax	;@4038F
	mov	word ptr es:[bx], 8	;@40393
@@42:	push	di	;@40398
	push	word ptr [bp-6]	;@40399
	mov	es, word ptr ds:[83A2h]	;@4039C
	push	word ptr es:[di+8]	;@403A0
	mov	bx, word ptr [bp-6]	;@403A4
	push	word ptr es:[bx+8]	;@403A7
	call	far ptr PM_0B3A0	;@403AB
	push	ax	;@403B0
	push	word ptr ds:[1494h]	;@403B1
	push	word ptr ds:[1492h]	;@403B5
	push	word ptr ds:[1490h]	;@403B9
	push	word ptr ds:[148Eh]	;@403BD
	push	word ptr ds:[14D0h]	;@403C1
	push	word ptr ds:[14CEh]	;@403C5
	call	APPLY_CONSTANT_OP	;@403C9
	mov	bx, word ptr [bp+4]	;@403CC
	mov	es, word ptr ds:[83A2h]	;@403CF
	mov	word ptr es:[bx+0Ah], ax	;@403D3
	push	si	;@403D7
	call	far ptr PM_0B3EB	;@403D8
	mov	es, word ptr ds:[83A2h]	;@403DD
	mov	bx, word ptr [bp+4]	;@403E1
	cmp	word ptr es:[bx], 8	;@403E4
	je	@@43	;@403E8
	jmp	@@60	;@403EA
@@43:	push	word ptr [bp+4]	;@403ED
	call	far ptr PM_0B3C8	;@403F0
	mov	word ptr [bp+4], ax	;@403F5
	jmp	@@60	;@403F8
@@44:	push	di	;@403FB
	push	cs	;@403FC
	call	CONSTANT_TRUTH_VALUE_O099	;@403FD
	or	ax, ax	;@40400
	je	@@45	;@40402
	jmp	@@60	;@40404
@@45:	push	di	;@40407
	call	far ptr PM_0B3EB	;@40408
	push	word ptr [bp+4]	;@4040D
	call	far ptr PM_0B3EB	;@40410
	mov	ax, 2Eh	;@40415
	push	ax	;@40418
	push	si	;@40419
	call	WRAP_IN_UNARY_NODE	;@4041A
	mov	word ptr [bp+4], ax	;@4041D
	jmp	@@60	;@40420
@@46:	cmp	byte ptr [bp-3], 0	;@40423
	jne	@@47	;@40427
	jmp	@@60	;@40429
@@47:	cmp	byte ptr [bp-4], 0	;@4042C
	jne	@@48	;@40430
	jmp	@@60	;@40432
@@48:	mov	es, word ptr ds:[83A2h]	;@40435
	cmp	word ptr es:[di], 9	;@40439
	jne	@@49	;@4043D
	mov	ax, word ptr es:[di+0Ah]	;@4043F
	jmp	short @@50	;@40443
@@49:	mov	es, word ptr ds:[83A2h]	;@40445
	mov	ax, word ptr es:[di+0Ch]	;@40449
@@50:	mov	word ptr [bp-8], ax	;@4044D
	mov	es, word ptr ds:[83A2h]	;@40450
	cmp	word ptr es:[si], 9	;@40454
	jne	@@51	;@40458
	mov	ax, word ptr es:[si+0Ah]	;@4045A
	jmp	short @@52	;@4045E
@@51:	mov	es, word ptr ds:[83A2h]	;@40460
	mov	ax, word ptr es:[si+0Ch]	;@40464
@@52:	mov	word ptr [bp-6], ax	;@40468
	push	word ptr [bp-8]	;@4046B
	push	word ptr [bp-6]	;@4046E
	call	BOTH_SAME_KIND_CONSTANT	;@40471
	or	al, al	;@40474
	jne	@@53	;@40476
	jmp	@@60	;@40478
@@53:	push	word ptr [bp-8]	;@4047B
	push	word ptr [bp-6]	;@4047E
	mov	bx, word ptr [bp-8]	;@40481
	mov	es, word ptr ds:[83A2h]	;@40484
	push	word ptr es:[bx+8]	;@40488
	mov	bx, word ptr [bp-6]	;@4048C
	push	word ptr es:[bx+8]	;@4048F
	call	far ptr PM_0B3A0	;@40493
	push	ax	;@40498
	push	word ptr ds:[1494h]	;@40499
	push	word ptr ds:[1492h]	;@4049D
	push	word ptr ds:[1490h]	;@404A1
	push	word ptr ds:[148Eh]	;@404A5
	push	word ptr ds:[14D0h]	;@404A9
	push	word ptr ds:[14CEh]	;@404AD
	call	APPLY_CONSTANT_OP	;@404B1
	mov	word ptr [bp-0Ah], ax	;@404B4
	mov	es, word ptr ds:[83A2h]	;@404B7
	cmp	word ptr es:[di], 9	;@404BB
	jne	@@56	;@404BF
	cmp	word ptr es:[si], 8	;@404C1
	jne	@@54	;@404C5
	mov	ax, word ptr es:[di+0Ch]	;@404C7
	mov	word ptr es:[si+0Ch], ax	;@404CB
	jmp	short @@55	;@404CF
@@54:	mov	es, word ptr ds:[83A2h]	;@404D1
	mov	ax, word ptr es:[di+0Ch]	;@404D5
	mov	word ptr es:[si+0Ah], ax	;@404D9
@@55:	push	di	;@404DD
	call	far ptr PM_0B3EB	;@404DE
	mov	bx, word ptr [bp+4]	;@404E3
	mov	es, word ptr ds:[83A2h]	;@404E6
	mov	ax, word ptr [bp-0Ah]	;@404EA
	mov	word ptr es:[bx+0Ah], ax	;@404ED
	jmp	short @@59	;@404F1
@@56:	mov	es, word ptr ds:[83A2h]	;@404F3
	mov	bx, word ptr [bp+4]	;@404F7
	mov	word ptr es:[bx], 8	;@404FA
	cmp	word ptr es:[si], 8	;@404FF
	jne	@@57	;@40503
	mov	ax, word ptr es:[si+0Ah]	;@40505
	mov	word ptr es:[di+0Ch], ax	;@40509
	mov	word ptr es:[di], 9	;@4050D
	jmp	short @@58	;@40512
@@57:	mov	es, word ptr ds:[83A2h]	;@40514
	mov	ax, word ptr es:[si+0Ch]	;@40518
	mov	word ptr es:[di+0Ch], ax	;@4051C
@@58:	push	word ptr [bp-0Ah]	;@40520
	call	NEGATE_CONSTANT	;@40523
@@59:	push	si	;@40526
	call	far ptr PM_0B3EB	;@40527
	mov	bx, word ptr [bp+4]	;@4052C
	mov	es, word ptr ds:[83A2h]	;@4052F
	mov	ax, word ptr [bp-0Ah]	;@40533
	mov	word ptr es:[bx+0Ch], ax	;@40536
@@60:	mov	ax, word ptr [bp+4]	;@4053A
	pop	di	;@4053D
	pop	si	;@4053E
	mov	sp, bp	;@4053F
	pop	bp	;@40541
	dec	bp	;@40542
	ret	2	;@40543
SIMPLIFY_AND:	inc	bp	;@40546
	push	bp	;@40547
	mov	bp, sp	;@40548
	push	si	;@4054A
	mov	si, word ptr [bp+4]	;@4054B
	mov	es, word ptr ds:[83A2h]	;@4054E
	mov	bx, word ptr es:[si+0Ah]	;@40552
	cmp	word ptr es:[bx], 2	;@40556
	je	@@1	;@4055A
	mov	bx, word ptr es:[si+0Ah]	;@4055C
	cmp	word ptr es:[bx], 3	;@40560
	jne	@@2	;@40564
@@1:	push	si	;@40566
	call	far ptr PM_0B3C8	;@40567
	mov	si, ax	;@4056C
@@2:	mov	es, word ptr ds:[83A2h]	;@4056E
	mov	bx, word ptr es:[si+0Ah]	;@40572
	cmp	word ptr es:[bx], 2	;@40576
	je	@@3	;@4057A
	mov	bx, word ptr es:[si+0Ah]	;@4057C
	cmp	word ptr es:[bx], 3	;@40580
	jne	@@4	;@40584
@@3:	push	si	;@40586
	push	word ptr ds:[14B0h]	;@40587
	push	word ptr ds:[14AEh]	;@4058B
	push	word ptr ds:[14B0h]	;@4058F
	push	word ptr ds:[14AEh]	;@40593
	push	word ptr ds:[14D4h]	;@40597
	push	word ptr ds:[14D2h]	;@4059B
	call	FOLD_CONSTANT_OPERANDS	;@4059F
	jmp	short @@6	;@405A2
@@4:	mov	es, word ptr ds:[83A2h]	;@405A4
	mov	bx, word ptr es:[si+0Ch]	;@405A8
	cmp	word ptr es:[bx], 2	;@405AC
	jne	@@7	;@405B0
	mov	bx, word ptr es:[si+0Ch]	;@405B2
	mov	ax, word ptr es:[bx+0Ah]	;@405B6
	or	ax, word ptr es:[bx+0Ch]	;@405BA
	jne	@@5	;@405BE
	xor	ax, ax	;@405C0
	xor	dx, dx	;@405C2
	push	ax	;@405C4
	push	dx	;@405C5
	push	si	;@405C6
	call	REPLACE_WITH_TYPED_CONSTANT	;@405C7
	jmp	short @@6	;@405CA
@@5:	mov	es, word ptr ds:[83A2h]	;@405CC
	mov	bx, word ptr es:[si+0Ch]	;@405D0
	cmp	word ptr es:[bx+0Ch], -1	;@405D4
	jne	@@7	;@405D9
	cmp	word ptr es:[bx+0Ah], -1	;@405DB
	jne	@@7	;@405E0
	push	si	;@405E2
	call	REPLACE_WITH_LEFT	;@405E3
@@6:	mov	si, ax	;@405E6
@@7:	mov	ax, si	;@405E8
	pop	si	;@405EA
	pop	bp	;@405EB
	dec	bp	;@405EC
	ret	2	;@405ED
SIMPLIFY_OR:	inc	bp	;@405F0
	push	bp	;@405F1
	mov	bp, sp	;@405F2
	push	si	;@405F4
	mov	si, word ptr [bp+4]	;@405F5
	mov	es, word ptr ds:[83A2h]	;@405F8
	mov	bx, word ptr es:[si+0Ah]	;@405FC
	cmp	word ptr es:[bx], 2	;@40600
	je	@@1	;@40604
	mov	bx, word ptr es:[si+0Ah]	;@40606
	cmp	word ptr es:[bx], 3	;@4060A
	jne	@@2	;@4060E
@@1:	push	si	;@40610
	call	far ptr PM_0B3C8	;@40611
	mov	si, ax	;@40616
@@2:	mov	es, word ptr ds:[83A2h]	;@40618
	mov	bx, word ptr es:[si+0Ah]	;@4061C
	cmp	word ptr es:[bx], 2	;@40620
	je	@@3	;@40624
	mov	bx, word ptr es:[si+0Ah]	;@40626
	cmp	word ptr es:[bx], 3	;@4062A
	jne	@@4	;@4062E
@@3:	push	si	;@40630
	push	word ptr ds:[14B4h]	;@40631
	push	word ptr ds:[14B2h]	;@40635
	push	word ptr ds:[14B4h]	;@40639
	push	word ptr ds:[14B2h]	;@4063D
	push	word ptr ds:[14D4h]	;@40641
	push	word ptr ds:[14D2h]	;@40645
	call	FOLD_CONSTANT_OPERANDS	;@40649
	jmp	short @@6	;@4064C
@@4:	mov	es, word ptr ds:[83A2h]	;@4064E
	mov	bx, word ptr es:[si+0Ch]	;@40652
	cmp	word ptr es:[bx], 2	;@40656
	jne	@@7	;@4065A
	mov	bx, word ptr es:[si+0Ch]	;@4065C
	mov	ax, word ptr es:[bx+0Ah]	;@40660
	or	ax, word ptr es:[bx+0Ch]	;@40664
	jne	@@5	;@40668
	push	si	;@4066A
	call	REPLACE_WITH_LEFT	;@4066B
	jmp	short @@6	;@4066E
@@5:	mov	es, word ptr ds:[83A2h]	;@40670
	mov	bx, word ptr es:[si+0Ch]	;@40674
	cmp	word ptr es:[bx+0Ch], -1	;@40678
	jne	@@7	;@4067D
	cmp	word ptr es:[bx+0Ah], -1	;@4067F
	jne	@@7	;@40684
	mov	ax, 0FFFFh	;@40686
	mov	dx, 0FFFFh	;@40689
	push	ax	;@4068C
	push	dx	;@4068D
	push	si	;@4068E
	call	REPLACE_WITH_TYPED_CONSTANT	;@4068F
@@6:	mov	si, ax	;@40692
@@7:	mov	ax, si	;@40694
	pop	si	;@40696
	pop	bp	;@40697
	dec	bp	;@40698
	ret	2	;@40699
SIMPLIFY_XOR:	inc	bp	;@4069C
	push	bp	;@4069D
	mov	bp, sp	;@4069E
	push	si	;@406A0
	mov	si, word ptr [bp+4]	;@406A1
	mov	es, word ptr ds:[83A2h]	;@406A4
	mov	bx, word ptr es:[si+0Ah]	;@406A8
	cmp	word ptr es:[bx], 2	;@406AC
	je	@@1	;@406B0
	mov	bx, word ptr es:[si+0Ah]	;@406B2
	cmp	word ptr es:[bx], 3	;@406B6
	jne	@@2	;@406BA
@@1:	push	si	;@406BC
	call	far ptr PM_0B3C8	;@406BD
	mov	si, ax	;@406C2
@@2:	mov	es, word ptr ds:[83A2h]	;@406C4
	mov	bx, word ptr es:[si+0Ah]	;@406C8
	cmp	word ptr es:[bx], 2	;@406CC
	je	@@3	;@406D0
	mov	bx, word ptr es:[si+0Ah]	;@406D2
	cmp	word ptr es:[bx], 3	;@406D6
	jne	@@4	;@406DA
@@3:	push	si	;@406DC
	push	word ptr ds:[14B8h]	;@406DD
	push	word ptr ds:[14B6h]	;@406E1
	push	word ptr ds:[14B8h]	;@406E5
	push	word ptr ds:[14B6h]	;@406E9
	push	word ptr ds:[14D4h]	;@406ED
	push	word ptr ds:[14D2h]	;@406F1
	call	FOLD_CONSTANT_OPERANDS	;@406F5
	jmp	short @@6	;@406F8
@@4:	mov	es, word ptr ds:[83A2h]	;@406FA
	mov	bx, word ptr es:[si+0Ch]	;@406FE
	cmp	word ptr es:[bx], 2	;@40702
	jne	@@7	;@40706
	mov	bx, word ptr es:[si+0Ch]	;@40708
	mov	ax, word ptr es:[bx+0Ah]	;@4070C
	or	ax, word ptr es:[bx+0Ch]	;@40710
	jne	@@5	;@40714
	push	si	;@40716
	call	REPLACE_WITH_LEFT	;@40717
	jmp	short @@6	;@4071A
@@5:	mov	es, word ptr ds:[83A2h]	;@4071C
	mov	bx, word ptr es:[si+0Ch]	;@40720
	cmp	word ptr es:[bx+0Ch], -1	;@40724
	jne	@@7	;@40729
	cmp	word ptr es:[bx+0Ah], -1	;@4072B
	jne	@@7	;@40730
	mov	ax, 2Fh	;@40732
	push	ax	;@40735
	push	si	;@40736
	call	REPLACE_WITH_LEFT	;@40737
	push	ax	;@4073A
	call	WRAP_IN_UNARY_NODE	;@4073B
@@6:	mov	si, ax	;@4073E
@@7:	mov	ax, si	;@40740
	pop	si	;@40742
	pop	bp	;@40743
	dec	bp	;@40744
	ret	2	;@40745
SIMPLIFY_SHIFT:	inc	bp	;@40748
	push	bp	;@40749
	mov	bp, sp	;@4074A
	sub	sp, 8	;@4074C
	push	si	;@4074F
	push	di	;@40750
	mov	si, word ptr [bp+6]	;@40751
	mov	di, word ptr [bp+4]	;@40754
	mov	es, word ptr ds:[83A2h]	;@40757
	mov	bx, word ptr es:[si+0Ah]	;@4075B
	cmp	word ptr es:[bx], 2	;@4075F
	je	@@1	;@40763
	mov	bx, word ptr es:[si+0Ah]	;@40765
	cmp	word ptr es:[bx], 3	;@40769
	jne	@@4	;@4076D
@@1:	mov	es, word ptr ds:[83A2h]	;@4076F
	mov	bx, word ptr es:[si+0Ch]	;@40773
	cmp	word ptr es:[bx], 2	;@40777
	je	@@2	;@4077B
	mov	bx, word ptr es:[si+0Ch]	;@4077D
	cmp	word ptr es:[bx], 3	;@40781
	jne	@@4	;@40785
@@2:	mov	es, word ptr ds:[83A2h]	;@40787
	mov	bx, word ptr es:[si+0Ch]	;@4078B
	cmp	word ptr es:[bx], 2	;@4078F
	jne	@@3	;@40793
	mov	ax, di	;@40795
	cwd	;@40797
	mov	bx, word ptr es:[si+0Ch]	;@40798
	push	ax	;@4079C
	push	dx	;@4079D
	mov	dx, word ptr es:[bx+0Ch]	;@4079E
	mov	ax, word ptr es:[bx+0Ah]	;@407A2
	pop	cx	;@407A6
	pop	bx	;@407A7
	call	far ptr PM_003A9	;@407A8
	mov	es, word ptr ds:[83A2h]	;@407AD
	mov	bx, word ptr es:[si+0Ch]	;@407B1
	mov	word ptr es:[bx+0Ch], dx	;@407B5
	mov	word ptr es:[bx+0Ah], ax	;@407B9
@@3:	push	si	;@407BD
	push	word ptr ds:[14C0h]	;@407BE
	push	word ptr ds:[14BEh]	;@407C2
	push	word ptr ds:[14BCh]	;@407C6
	push	word ptr ds:[14BAh]	;@407CA
	push	word ptr ds:[14D4h]	;@407CE
	push	word ptr ds:[14D2h]	;@407D2
	call	FOLD_CONSTANT_OPERANDS	;@407D6
	jmp	@@13	;@407D9
@@4:	mov	es, word ptr ds:[83A2h]	;@407DC
	mov	bx, word ptr es:[si+0Ch]	;@407E0
	cmp	word ptr es:[bx], 2	;@407E4
	je	@@5	;@407E8
	jmp	@@14	;@407EA
@@5:	mov	bx, word ptr es:[si+0Ch]	;@407ED
	mov	ax, word ptr es:[bx+0Ch]	;@407F1
	mov	dx, word ptr es:[bx+0Ah]	;@407F5
	mov	word ptr [bp-6], ax	;@407F9
	mov	word ptr [bp-8], dx	;@407FC
	cmp	word ptr [bp-6], 0	;@407FF
	jl	@@7	;@40803
	jne	@@6	;@40805
	cmp	word ptr [bp-8], 0	;@40807
	jb	@@7	;@4080B
@@6:	mov	dx, word ptr [bp-6]	;@4080D
	mov	ax, word ptr [bp-8]	;@40810
	jmp	short @@8	;@40813
@@7:	mov	dx, word ptr [bp-6]	;@40815
	mov	ax, word ptr [bp-8]	;@40818
	neg	dx	;@4081B
	neg	ax	;@4081D
	sbb	dx, 0	;@4081F
@@8:	mov	word ptr [bp-2], dx	;@40822
	mov	word ptr [bp-4], ax	;@40825
	or	ax, word ptr [bp-2]	;@40828
	jne	@@9	;@4082B
	push	si	;@4082D
	call	REPLACE_WITH_LEFT	;@4082E
	jmp	short @@13	;@40831
@@9:	mov	es, word ptr ds:[83A2h]	;@40833
	push	word ptr es:[si+8]	;@40837
	call	far ptr PM_0AD1F	;@4083B
	mov	cl, 3	;@40840
	call	far ptr PM_0036C	;@40842
	cmp	dx, word ptr [bp-2]	;@40847
	ja	@@14	;@4084A
	jb	@@10	;@4084C
	cmp	ax, word ptr [bp-4]	;@4084E
	jae	@@14	;@40851
@@10:	mov	ax, di	;@40853
	cwd	;@40855
	push	ax	;@40856
	push	dx	;@40857
	mov	dx, word ptr [bp-6]	;@40858
	mov	ax, word ptr [bp-8]	;@4085B
	pop	cx	;@4085E
	pop	bx	;@4085F
	call	far ptr PM_003A9	;@40860
	or	dx, dx	;@40865
	jl	@@12	;@40867
	jne	@@11	;@40869
	or	ax, ax	;@4086B
	jb	@@12	;@4086D
@@11:	mov	es, word ptr ds:[83A2h]	;@4086F
	mov	bx, word ptr es:[si+8]	;@40873
	mov	es, word ptr ds:[65B6h]	;@40877
	mov	bx, word ptr es:[bx]	;@4087B
	test	byte ptr [bx+9EAh], 20h	;@4087E
	je	@@14	;@40883
@@12:	xor	ax, ax	;@40885
	xor	dx, dx	;@40887
	push	ax	;@40889
	push	dx	;@4088A
	push	si	;@4088B
	call	REPLACE_WITH_TYPED_CONSTANT	;@4088C
@@13:	mov	si, ax	;@4088F
@@14:	mov	ax, si	;@40891
	pop	di	;@40893
	pop	si	;@40894
	mov	sp, bp	;@40895
	pop	bp	;@40897
	dec	bp	;@40898
	ret	4	;@40899
CHECK_COMPARE_RANGE:	inc	bp	;@4089C
	push	bp	;@4089D
	mov	bp, sp	;@4089E
	sub	sp, 8	;@408A0
	push	si	;@408A3
	push	di	;@408A4
	mov	si, word ptr [bp+4]	;@408A5
	mov	es, word ptr ds:[83A2h]	;@408A8
	mov	ax, word ptr es:[si]	;@408AC
	mov	word ptr [bp-6], ax	;@408AF
	mov	bx, word ptr es:[si+0Ah]	;@408B2
	cmp	word ptr es:[bx], 2	;@408B6
	jne	@@1	;@408BA
	mov	bx, word ptr es:[si+0Ah]	;@408BC
	mov	ax, word ptr es:[bx+0Ch]	;@408C0
	mov	dx, word ptr es:[bx+0Ah]	;@408C4
	mov	word ptr [bp-2], ax	;@408C8
	mov	word ptr [bp-4], dx	;@408CB
	mov	bx, word ptr es:[si+0Ch]	;@408CE
	mov	bx, word ptr es:[bx+8]	;@408D2
	mov	es, word ptr ds:[65B6h]	;@408D6
	mov	di, word ptr es:[bx]	;@408DA
	mov	bx, word ptr [bp-6]	;@408DD
	shl	bx, 1	;@408E0
	mov	ax, word ptr [bx+147Ah]	;@408E2
	mov	word ptr [bp-6], ax	;@408E6
	jmp	short @@2	;@408E9
@@1:	mov	es, word ptr ds:[83A2h]	;@408EB
	mov	bx, word ptr es:[si+0Ch]	;@408EF
	mov	ax, word ptr es:[bx+0Ch]	;@408F3
	mov	dx, word ptr es:[bx+0Ah]	;@408F7
	mov	word ptr [bp-2], ax	;@408FB
	mov	word ptr [bp-4], dx	;@408FE
	mov	bx, word ptr es:[si+0Ah]	;@40901
	mov	bx, word ptr es:[bx+8]	;@40905
	mov	es, word ptr ds:[65B6h]	;@40909
	mov	di, word ptr es:[bx]	;@4090D
@@2:	cmp	di, 7	;@40910
	jl	@@3	;@40913
	jmp	@@14	;@40915
@@3:	test	byte ptr [di+9EAh], 20h	;@40918
	je	@@9	;@4091D
	mov	ax, word ptr [bp-4]	;@4091F
	mov	word ptr [bp-8], ax	;@40922
	xor	dx, dx	;@40925
	mov	bx, di	;@40927
	shl	bx, 1	;@40929
	shl	bx, 1	;@4092B
	shl	bx, 1	;@4092D
	cmp	dx, word ptr [bx+399Eh]	;@4092F
	jg	@@8	;@40933
	jne	@@4	;@40935
	cmp	ax, word ptr [bx+399Ch]	;@40937
	ja	@@8	;@4093B
@@4:	cmp	word ptr [bp-6], 21h	;@4093D
	jne	@@5	;@40941
	mov	ax, word ptr [bp-4]	;@40943
	or	ax, word ptr [bp-2]	;@40946
	je	@@8	;@40949
@@5:	cmp	word ptr [bp-6], 22h	;@4094B
	je	@@6	;@4094F
	jmp	@@14	;@40951
@@6:	mov	ax, word ptr [bp-8]	;@40954
	xor	dx, dx	;@40957
	mov	bx, di	;@40959
	shl	bx, 1	;@4095B
	shl	bx, 1	;@4095D
	shl	bx, 1	;@4095F
	cmp	dx, word ptr [bx+399Eh]	;@40961
	jge	@@7	;@40965
	jmp	@@14	;@40967
@@7:	jne	@@8	;@4096A
	cmp	ax, word ptr [bx+399Ch]	;@4096C
	jae	@@8	;@40970
	jmp	@@14	;@40972
@@8:	mov	ax, 16Ch	;@40975
	push	ax	;@40978
	xor	ax, ax	;@40979
	xor	dx, dx	;@4097B
	push	ax	;@4097D
	push	dx	;@4097E
	push	ax	;@4097F
	push	dx	;@40980
	mov	es, word ptr ds:[83A2h]	;@40981
	push	word ptr es:[si+16h]	;@40985
	push	ax	;@40989
	call	far ptr PM_0AEF2	;@4098A
	jmp	@@14	;@4098F
@@9:	mov	bx, di	;@40992
	shl	bx, 1	;@40994
	shl	bx, 1	;@40996
	shl	bx, 1	;@40998
	mov	ax, word ptr [bx+399Eh]	;@4099A
	mov	dx, word ptr [bx+399Ch]	;@4099E
	cmp	ax, word ptr [bp-2]	;@409A2
	jl	@@13	;@409A5
	jne	@@10	;@409A7
	cmp	dx, word ptr [bp-4]	;@409A9
	jb	@@13	;@409AC
@@10:	mov	bx, di	;@409AE
	shl	bx, 1	;@409B0
	shl	bx, 1	;@409B2
	shl	bx, 1	;@409B4
	mov	ax, word ptr [bx+399Ah]	;@409B6
	mov	dx, word ptr [bx+3998h]	;@409BA
	cmp	ax, word ptr [bp-2]	;@409BE
	jg	@@13	;@409C1
	jne	@@11	;@409C3
	cmp	dx, word ptr [bp-4]	;@409C5
	ja	@@13	;@409C8
@@11:	cmp	word ptr [bp-6], 21h	;@409CA
	jne	@@12	;@409CE
	mov	bx, di	;@409D0
	shl	bx, 1	;@409D2
	shl	bx, 1	;@409D4
	shl	bx, 1	;@409D6
	mov	ax, word ptr [bx+399Ah]	;@409D8
	mov	dx, word ptr [bx+3998h]	;@409DC
	cmp	ax, word ptr [bp-2]	;@409E0
	jne	@@12	;@409E3
	cmp	dx, word ptr [bp-4]	;@409E5
	je	@@13	;@409E8
@@12:	cmp	word ptr [bp-6], 22h	;@409EA
	jne	@@14	;@409EE
	mov	bx, di	;@409F0
	shl	bx, 1	;@409F2
	shl	bx, 1	;@409F4
	shl	bx, 1	;@409F6
	mov	ax, word ptr [bx+399Eh]	;@409F8
	mov	dx, word ptr [bx+399Ch]	;@409FC
	cmp	ax, word ptr [bp-2]	;@40A00
	jne	@@14	;@40A03
	cmp	dx, word ptr [bp-4]	;@40A05
	jne	@@14	;@40A08
@@13:	mov	ax, 16Ch	;@40A0A
	push	ax	;@40A0D
	xor	ax, ax	;@40A0E
	xor	dx, dx	;@40A10
	push	ax	;@40A12
	push	dx	;@40A13
	push	ax	;@40A14
	push	dx	;@40A15
	mov	es, word ptr ds:[83A2h]	;@40A16
	push	word ptr es:[si+16h]	;@40A1A
	push	ax	;@40A1E
	call	far ptr PM_0AEF2	;@40A1F
@@14:	pop	di	;@40A24
	pop	si	;@40A25
	mov	sp, bp	;@40A26
	pop	bp	;@40A28
	dec	bp	;@40A29
	ret	2	;@40A2A
SIMPLIFY_COMPARISON:	inc	bp	;@40A2D
	push	bp	;@40A2E
	mov	bp, sp	;@40A2F
	sub	sp, 16h	;@40A31
	push	si	;@40A34
	push	di	;@40A35
	mov	bx, word ptr [bp+8]	;@40A36
	mov	es, word ptr ds:[83A2h]	;@40A39
	mov	si, word ptr es:[bx+0Ah]	;@40A3D
	mov	di, word ptr es:[bx+0Ch]	;@40A41
	cmp	word ptr es:[si], 2	;@40A45
	je	@@1	;@40A49
	cmp	word ptr es:[di], 2	;@40A4B
	jne	@@2	;@40A4F
@@1:	push	word ptr [bp+8]	;@40A51
	call	CHECK_COMPARE_RANGE	;@40A54
@@2:	push	si	;@40A57
	push	di	;@40A58
	mov	al, 0	;@40A59
	push	ax	;@40A5B
	call	far ptr PM_0B431	;@40A5C
	or	al, al	;@40A61
	je	@@3	;@40A63
	mov	al, byte ptr [bp+6]	;@40A65
	mov	ah, 0	;@40A68
	cwd	;@40A6A
	push	dx	;@40A6B
	push	ax	;@40A6C
	push	word ptr [bp+8]	;@40A6D
	call	REPLACE_WITH_INT_CONSTANT	;@40A70
	jmp	@@18	;@40A73
@@3:	mov	es, word ptr ds:[83A2h]	;@40A76
	cmp	word ptr es:[si], 2	;@40A7A
	je	@@4	;@40A7E
	cmp	word ptr es:[si], 3	;@40A80
	je	@@4	;@40A84
	jmp	@@17	;@40A86
@@4:	mov	es, word ptr ds:[83A2h]	;@40A89
	mov	ax, word ptr es:[si]	;@40A8D
	cmp	ax, word ptr es:[di]	;@40A90
	je	@@5	;@40A93
	jmp	@@17	;@40A95
@@5:	cmp	word ptr es:[si], 2	;@40A98
	jne	@@8	;@40A9C
	mov	bx, word ptr es:[si+8]	;@40A9E
	mov	es, word ptr ds:[65B6h]	;@40AA2
	mov	bx, word ptr es:[bx]	;@40AA6
	test	byte ptr [bx+9EAh], 20h	;@40AA9
	jne	@@6	;@40AAE
	mov	es, word ptr ds:[83A2h]	;@40AB0
	mov	bx, word ptr es:[di+8]	;@40AB4
	mov	es, word ptr ds:[65B6h]	;@40AB8
	mov	bx, word ptr es:[bx]	;@40ABC
	test	byte ptr [bx+9EAh], 20h	;@40ABF
	je	@@7	;@40AC4
@@6:	mov	es, word ptr ds:[83A2h]	;@40AC6
	push	word ptr es:[si+0Ch]	;@40ACA
	push	word ptr es:[si+0Ah]	;@40ACE
	push	word ptr es:[di+0Ch]	;@40AD2
	push	word ptr es:[di+0Ah]	;@40AD6
	push	cs	;@40ADA
	call	COMPARE_UNSIGNED_LONG	;@40ADB
	jmp	short @@9	;@40ADE
@@7:	mov	es, word ptr ds:[83A2h]	;@40AE0
	push	word ptr es:[si+0Ch]	;@40AE4
	push	word ptr es:[si+0Ah]	;@40AE8
	push	word ptr es:[di+0Ch]	;@40AEC
	push	word ptr es:[di+0Ah]	;@40AF0
	push	cs	;@40AF4
	call	COMPARE_SIGNED_LONG	;@40AF5
	mov	word ptr [bp-2], ax	;@40AF8
	jmp	short @@10	;@40AFB
@@8:	push	ss	;@40AFD
	lea	ax, [bp-0Ch]	;@40AFE
	push	ax	;@40B01
	push	word ptr ds:[83A2h]	;@40B02
	mov	ax, si	;@40B06
	add	ax, 0Ah	;@40B08
	push	ax	;@40B0B
	mov	ax, 0Ah	;@40B0C
	push	ax	;@40B0F
	call	far ptr PM_0AAA3	;@40B10
	push	ss	;@40B15
	lea	ax, [bp-16h]	;@40B16
	push	ax	;@40B19
	push	word ptr ds:[83A2h]	;@40B1A
	mov	ax, di	;@40B1E
	add	ax, 0Ah	;@40B20
	push	ax	;@40B23
	mov	ax, 0Ah	;@40B24
	push	ax	;@40B27
	call	far ptr PM_0AAA3	;@40B28
	push	ss	;@40B2D
	lea	ax, [bp-0Ch]	;@40B2E
	push	ax	;@40B31
	push	ss	;@40B32
	lea	ax, [bp-16h]	;@40B33
	push	ax	;@40B36
	call	far ptr PM_05D96	;@40B37
@@9:	mov	word ptr [bp-2], ax	;@40B3C
@@10:	cmp	word ptr [bp+4], 0	;@40B3F
	jne	@@13	;@40B43
	mov	al, byte ptr [bp+6]	;@40B45
	mov	ah, 0	;@40B48
	or	ax, ax	;@40B4A
	jne	@@13	;@40B4C
	cmp	word ptr [bp-2], 0	;@40B4E
	je	@@12	;@40B52
@@11:	mov	ax, 1	;@40B54
	jmp	short @@16	;@40B57
@@12:	jmp	short @@15	;@40B59
	db	0EBh, 18h	;@40B5B
@@13:	mov	ax, word ptr [bp-2]	;@40B5D
	cmp	ax, word ptr [bp+4]	;@40B60
	je	@@14	;@40B63
	cmp	word ptr [bp-2], 0	;@40B65
	jne	@@15	;@40B69
	cmp	byte ptr [bp+6], 0	;@40B6B
	je	@@15	;@40B6F
@@14:	jmp	@@11	;@40B71
@@15:	xor	ax, ax	;@40B73
@@16:	cwd	;@40B75
	push	dx	;@40B76
	push	ax	;@40B77
	push	word ptr [bp+8]	;@40B78
	call	REPLACE_WITH_INT_CONSTANT	;@40B7B
	mov	word ptr [bp+8], ax	;@40B7E
@@17:	mov	ax, word ptr [bp+8]	;@40B81
@@18:	pop	di	;@40B84
	pop	si	;@40B85
	mov	sp, bp	;@40B86
	pop	bp	;@40B88
	dec	bp	;@40B89
	ret	6	;@40B8A
SIMPLIFY_LOGICAL_AND:	inc	bp	;@40B8D
	push	bp	;@40B8E
	mov	bp, sp	;@40B8F
	dec	sp	;@40B91
	dec	sp	;@40B92
	push	si	;@40B93
	push	di	;@40B94
	mov	si, word ptr [bp+6]	;@40B95
	cmp	word ptr [bp+4], 0	;@40B98
	jne	@@1	;@40B9C
	xor	ax, ax	;@40B9E
	jmp	short @@2	;@40BA0
@@1:	mov	ax, 4	;@40BA2
@@2:	mov	word ptr [bp-2], ax	;@40BA5
	mov	es, word ptr ds:[83A2h]	;@40BA8
	push	word ptr es:[si+0Ah]	;@40BAC
	push	word ptr [bp-2]	;@40BB0
	mov	ax, 1	;@40BB3
	push	ax	;@40BB6
	call	SIMPLIFY_NODE	;@40BB7
	mov	es, word ptr ds:[83A2h]	;@40BBA
	mov	word ptr es:[si+0Ah], ax	;@40BBE
	cmp	word ptr es:[si+0Ah], 0	;@40BC2
	je	@@4	;@40BC7
	mov	bx, word ptr es:[si+0Ah]	;@40BC9
	cmp	word ptr es:[bx], 0	;@40BCD
	jne	@@4	;@40BD1
	mov	di, word ptr es:[si+0Ah]	;@40BD3
	push	word ptr es:[si+0Ch]	;@40BD7
@@3:	call	far ptr PM_0B3C3	;@40BDB
	push	si	;@40BE0
	call	far ptr PM_0B3EB	;@40BE1
	mov	ax, di	;@40BE6
	jmp	@@14	;@40BE8
@@4:	mov	es, word ptr ds:[83A2h]	;@40BEB
	push	word ptr es:[si+0Ah]	;@40BEF
	push	cs	;@40BF3
	call	CONSTANT_TRUTH_VALUE_O099	;@40BF4
	or	ax, ax	;@40BF7
	jne	@@5	;@40BF9
	xor	ax, ax	;@40BFB
	xor	dx, dx	;@40BFD
	push	ax	;@40BFF
	push	dx	;@40C00
	push	si	;@40C01
	call	REPLACE_WITH_INT_CONSTANT	;@40C02
	jmp	@@14	;@40C05
@@5:	mov	es, word ptr ds:[83A2h]	;@40C08
	push	word ptr es:[si+0Ch]	;@40C0C
	push	word ptr [bp-2]	;@40C10
	push	word ptr [bp+4]	;@40C13
	call	SIMPLIFY_NODE	;@40C16
	mov	es, word ptr ds:[83A2h]	;@40C19
	mov	word ptr es:[si+0Ch], ax	;@40C1D
	cmp	word ptr es:[si+0Ch], 0	;@40C21
	je	@@6	;@40C26
	mov	bx, word ptr es:[si+0Ch]	;@40C28
	cmp	word ptr es:[bx], 0	;@40C2C
	jne	@@6	;@40C30
	mov	di, word ptr es:[si+0Ch]	;@40C32
	push	word ptr es:[di+0Ah]	;@40C36
	jmp	@@3	;@40C3A
@@6:	mov	es, word ptr ds:[83A2h]	;@40C3C
	push	word ptr es:[si+0Ah]	;@40C40
	push	cs	;@40C44
	call	CONSTANT_TRUTH_VALUE_O099	;@40C45
	cmp	ax, 1	;@40C48
	je	@@7	;@40C4B
	cmp	ax, 2	;@40C4D
	je	@@11	;@40C50
	jmp	short @@13	;@40C52
@@7:	mov	es, word ptr ds:[83A2h]	;@40C54
	push	word ptr es:[si+0Ch]	;@40C58
	push	cs	;@40C5C
	call	CONSTANT_TRUTH_VALUE_O099	;@40C5D
	or	ax, ax	;@40C60
	je	@@8	;@40C62
	cmp	ax, 1	;@40C64
	je	@@10	;@40C67
	jmp	short @@13	;@40C69
@@8:	xor	ax, ax	;@40C6B
	xor	dx, dx	;@40C6D
@@9:	push	ax	;@40C6F
	push	dx	;@40C70
	push	si	;@40C71
	call	REPLACE_WITH_INT_CONSTANT	;@40C72
	mov	si, ax	;@40C75
	jmp	short @@13	;@40C77
@@10:	xor	ax, ax	;@40C79
	mov	dx, 1	;@40C7B
	jmp	@@9	;@40C7E
@@11:	mov	es, word ptr ds:[83A2h]	;@40C80
	push	word ptr es:[si+0Ch]	;@40C84
	push	cs	;@40C88
	call	CONSTANT_TRUTH_VALUE_O099	;@40C89
	or	ax, ax	;@40C8C
	jne	@@13	;@40C8E
	mov	es, word ptr ds:[83A2h]	;@40C90
	push	word ptr es:[si+0Ah]	;@40C94
	call	far ptr PM_0B42C	;@40C98
	or	al, al	;@40C9D
	je	@@12	;@40C9F
	jmp	@@8	;@40CA1
@@12:	mov	es, word ptr ds:[83A2h]	;@40CA3
	mov	word ptr es:[si], 2Ah	;@40CA7
	xor	ax, ax	;@40CAC
	xor	dx, dx	;@40CAE
	push	ax	;@40CB0
	push	dx	;@40CB1
	push	word ptr es:[si+0Ch]	;@40CB2
	call	REPLACE_WITH_INT_CONSTANT	;@40CB6
	mov	es, word ptr ds:[83A2h]	;@40CB9
	mov	word ptr es:[si+0Ch], ax	;@40CBD
@@13:	mov	ax, si	;@40CC1
@@14:	pop	di	;@40CC3
	pop	si	;@40CC4
	mov	sp, bp	;@40CC5
	pop	bp	;@40CC7
	dec	bp	;@40CC8
	ret	4	;@40CC9
SIMPLIFY_LOGICAL_OR:	inc	bp	;@40CCC
	push	bp	;@40CCD
	mov	bp, sp	;@40CCE
	dec	sp	;@40CD0
	dec	sp	;@40CD1
	push	si	;@40CD2
	push	di	;@40CD3
	mov	si, word ptr [bp+6]	;@40CD4
	cmp	word ptr [bp+4], 0	;@40CD7
	jne	@@1	;@40CDB
	xor	ax, ax	;@40CDD
	jmp	short @@2	;@40CDF
@@1:	mov	ax, 4	;@40CE1
@@2:	mov	word ptr [bp-2], ax	;@40CE4
	mov	es, word ptr ds:[83A2h]	;@40CE7
	push	word ptr es:[si+0Ah]	;@40CEB
	push	word ptr [bp-2]	;@40CEF
	mov	ax, 1	;@40CF2
	push	ax	;@40CF5
	call	SIMPLIFY_NODE	;@40CF6
	mov	es, word ptr ds:[83A2h]	;@40CF9
	mov	word ptr es:[si+0Ah], ax	;@40CFD
	cmp	word ptr es:[si+0Ah], 0	;@40D01
	je	@@4	;@40D06
	mov	bx, word ptr es:[si+0Ah]	;@40D08
	cmp	word ptr es:[bx], 0	;@40D0C
	jne	@@4	;@40D10
	mov	di, word ptr es:[si+0Ah]	;@40D12
	push	word ptr es:[si+0Ch]	;@40D16
@@3:	call	far ptr PM_0B3C3	;@40D1A
	push	si	;@40D1F
	call	far ptr PM_0B3EB	;@40D20
	mov	ax, di	;@40D25
	jmp	@@16	;@40D27
@@4:	mov	es, word ptr ds:[83A2h]	;@40D2A
	push	word ptr es:[si+0Ah]	;@40D2E
	push	cs	;@40D32
	call	CONSTANT_TRUTH_VALUE_O099	;@40D33
	cmp	ax, 1	;@40D36
	jne	@@5	;@40D39
	xor	ax, ax	;@40D3B
	mov	dx, 1	;@40D3D
	push	ax	;@40D40
	push	dx	;@40D41
	push	si	;@40D42
	call	REPLACE_WITH_INT_CONSTANT	;@40D43
	jmp	@@16	;@40D46
@@5:	mov	es, word ptr ds:[83A2h]	;@40D49
	push	word ptr es:[si+0Ch]	;@40D4D
	push	word ptr [bp-2]	;@40D51
	push	word ptr [bp+4]	;@40D54
	call	SIMPLIFY_NODE	;@40D57
	mov	es, word ptr ds:[83A2h]	;@40D5A
	mov	word ptr es:[si+0Ch], ax	;@40D5E
	cmp	word ptr es:[si+0Ch], 0	;@40D62
	je	@@6	;@40D67
	mov	bx, word ptr es:[si+0Ch]	;@40D69
	cmp	word ptr es:[bx], 0	;@40D6D
	jne	@@6	;@40D71
	mov	di, word ptr es:[si+0Ch]	;@40D73
	push	word ptr es:[di+0Ah]	;@40D77
	jmp	@@3	;@40D7B
@@6:	mov	es, word ptr ds:[83A2h]	;@40D7D
	push	word ptr es:[si+0Ah]	;@40D81
	push	cs	;@40D85
	call	CONSTANT_TRUTH_VALUE_O099	;@40D86
	or	ax, ax	;@40D89
	je	@@7	;@40D8B
	cmp	ax, 2	;@40D8D
	je	@@11	;@40D90
	jmp	short @@15	;@40D92
@@7:	mov	es, word ptr ds:[83A2h]	;@40D94
	push	word ptr es:[si+0Ch]	;@40D98
	push	cs	;@40D9C
	call	CONSTANT_TRUTH_VALUE_O099	;@40D9D
	or	ax, ax	;@40DA0
	je	@@8	;@40DA2
	cmp	ax, 1	;@40DA4
	je	@@10	;@40DA7
	jmp	short @@15	;@40DA9
@@8:	xor	ax, ax	;@40DAB
	xor	dx, dx	;@40DAD
@@9:	push	ax	;@40DAF
	push	dx	;@40DB0
	push	si	;@40DB1
	call	REPLACE_WITH_INT_CONSTANT	;@40DB2
	mov	si, ax	;@40DB5
	jmp	short @@15	;@40DB7
@@10:	jmp	short @@13	;@40DB9
@@11:	mov	es, word ptr ds:[83A2h]	;@40DBB
	push	word ptr es:[si+0Ch]	;@40DBF
	push	cs	;@40DC3
	call	CONSTANT_TRUTH_VALUE_O099	;@40DC4
	or	ax, ax	;@40DC7
	je	@@15	;@40DC9
	cmp	ax, 1	;@40DCB
	je	@@12	;@40DCE
	cmp	ax, 2	;@40DD0
	je	@@15	;@40DD3
	jmp	short @@15	;@40DD5
@@12:	mov	es, word ptr ds:[83A2h]	;@40DD7
	push	word ptr es:[si+0Ah]	;@40DDB
	call	far ptr PM_0B42C	;@40DDF
	or	al, al	;@40DE4
	je	@@14	;@40DE6
@@13:	xor	ax, ax	;@40DE8
	mov	dx, 1	;@40DEA
	jmp	@@9	;@40DED
@@14:	mov	es, word ptr ds:[83A2h]	;@40DEF
	mov	word ptr es:[si], 2Ah	;@40DF3
	xor	ax, ax	;@40DF8
	mov	dx, 1	;@40DFA
	push	ax	;@40DFD
	push	dx	;@40DFE
	push	word ptr es:[si+0Ch]	;@40DFF
	call	REPLACE_WITH_INT_CONSTANT	;@40E03
	mov	es, word ptr ds:[83A2h]	;@40E06
	mov	word ptr es:[si+0Ch], ax	;@40E0A
	jmp	short @@15	;@40E0E
@@15:	mov	ax, si	;@40E10
@@16:	pop	di	;@40E12
	pop	si	;@40E13
	mov	sp, bp	;@40E14
	pop	bp	;@40E16
	dec	bp	;@40E17
	ret	4	;@40E18
SIMPLIFY_ASSIGN:	inc	bp	;@40E1B
	push	bp	;@40E1C
	mov	bp, sp	;@40E1D
	push	si	;@40E1F
	push	di	;@40E20
	mov	si, word ptr [bp+4]	;@40E21
	mov	es, word ptr ds:[83A2h]	;@40E24
	push	word ptr es:[si+0Ah]	;@40E28
	push	word ptr es:[si+0Ch]	;@40E2C
	mov	al, 0	;@40E30
	push	ax	;@40E32
	call	far ptr PM_0B431	;@40E33
	or	al, al	;@40E38
	je	@@1	;@40E3A
	mov	di, si	;@40E3C
	mov	es, word ptr ds:[83A2h]	;@40E3E
	mov	si, word ptr es:[di+0Ah]	;@40E42
	mov	word ptr es:[di+0Ah], 0	;@40E46
	push	di	;@40E4C
	call	far ptr PM_0B3C3	;@40E4D
@@1:	mov	ax, si	;@40E52
	pop	di	;@40E54
	pop	si	;@40E55
	pop	bp	;@40E56
	dec	bp	;@40E57
	ret	2	;@40E58
SIMPLIFY_COMMA:	inc	bp	;@40E5B
	push	bp	;@40E5C
	mov	bp, sp	;@40E5D
	sub	sp, 8	;@40E5F
	push	si	;@40E62
	push	di	;@40E63
	mov	si, word ptr [bp+6]	;@40E64
	mov	word ptr [bp-2], 0	;@40E67
	mov	word ptr [bp-4], 0	;@40E6C
	mov	byte ptr [bp-7], 0	;@40E71
@@1:	mov	byte ptr [bp-8], 0	;@40E75
@@2:	mov	al, byte ptr [bp-8]	;@40E79
	mov	ah, 0	;@40E7C
	or	ax, ax	;@40E7E
	jne	@@4	;@40E80
	mov	al, byte ptr [bp-7]	;@40E82
	mov	ah, 0	;@40E85
	or	ax, ax	;@40E87
	jne	@@4	;@40E89
	mov	es, word ptr ds:[83A2h]	;@40E8B
	mov	di, word ptr es:[si+0Ah]	;@40E8F
	or	di, di	;@40E93
	je	@@3	;@40E95
	cmp	word ptr es:[di], 2Ah	;@40E97
	jne	@@3	;@40E9B
	mov	ax, word ptr [bp-2]	;@40E9D
	mov	word ptr es:[si+0Ah], ax	;@40EA0
	mov	word ptr [bp-2], si	;@40EA4
	mov	si, di	;@40EA7
	jmp	@@2	;@40EA9
@@3:	push	di	;@40EAB
	xor	ax, ax	;@40EAC
	push	ax	;@40EAE
	push	ax	;@40EAF
	call	SIMPLIFY_NODE	;@40EB0
	mov	es, word ptr ds:[83A2h]	;@40EB3
	mov	word ptr es:[si+0Ah], ax	;@40EB7
@@4:	mov	al, byte ptr [bp-7]	;@40EBB
	mov	ah, 0	;@40EBE
	or	ax, ax	;@40EC0
	jne	@@10	;@40EC2
	mov	es, word ptr ds:[83A2h]	;@40EC4
	mov	di, word ptr es:[si+0Ch]	;@40EC8
	or	di, di	;@40ECC
	je	@@5	;@40ECE
	cmp	word ptr es:[di], 2Ah	;@40ED0
	jne	@@5	;@40ED4
	mov	ax, word ptr [bp-4]	;@40ED6
	mov	word ptr es:[si+0Ch], ax	;@40ED9
	mov	word ptr [bp-4], si	;@40EDD
	mov	si, di	;@40EE0
	or	byte ptr es:[si+6], 80h	;@40EE2
	jmp	@@1	;@40EE7
@@5:	push	di	;@40EE9
	cmp	word ptr [bp-2], 0	;@40EEA
	je	@@6	;@40EEE
	cmp	word ptr [bp+4], 0	;@40EF0
	je	@@6	;@40EF4
	mov	ax, 4	;@40EF6
	jmp	short @@7	;@40EF9
@@6:	xor	ax, ax	;@40EFB
@@7:	push	ax	;@40EFD
	cmp	word ptr [bp-2], 0	;@40EFE
	je	@@8	;@40F02
	xor	ax, ax	;@40F04
	jmp	short @@9	;@40F06
@@8:	mov	ax, word ptr [bp+4]	;@40F08
@@9:	push	ax	;@40F0B
	call	SIMPLIFY_NODE	;@40F0C
	mov	es, word ptr ds:[83A2h]	;@40F0F
	mov	word ptr es:[si+0Ch], ax	;@40F13
@@10:	mov	es, word ptr ds:[83A2h]	;@40F17
	mov	al, byte ptr es:[si+6]	;@40F1B
	mov	ah, 0	;@40F1F
	and	ax, 80h	;@40F21
	mov	word ptr [bp-6], ax	;@40F24
	and	byte ptr es:[si+6], 7Fh	;@40F27
	cmp	word ptr es:[si+0Ah], 0	;@40F2C
	jne	@@11	;@40F31
	mov	di, si	;@40F33
	mov	si, word ptr es:[si+0Ch]	;@40F35
	jmp	short @@12	;@40F39
@@11:	mov	es, word ptr ds:[83A2h]	;@40F3B
	cmp	word ptr es:[si+0Ch], 0	;@40F3F
	jne	@@13	;@40F44
	mov	di, si	;@40F46
	mov	si, word ptr es:[si+0Ah]	;@40F48
@@12:	push	di	;@40F4C
	call	far ptr PM_0B3EB	;@40F4D
@@13:	cmp	word ptr [bp-6], 0	;@40F52
	je	@@14	;@40F56
	mov	ax, word ptr [bp-4]	;@40F58
	mov	dx, ax	;@40F5B
	mov	bx, dx	;@40F5D
	mov	es, word ptr ds:[83A2h]	;@40F5F
	mov	ax, word ptr es:[bx+0Ch]	;@40F63
	mov	word ptr [bp-4], ax	;@40F67
	mov	word ptr es:[bx+0Ch], si	;@40F6A
	mov	si, dx	;@40F6E
	mov	byte ptr [bp-7], 1	;@40F70
	jmp	@@2	;@40F74
@@14:	cmp	word ptr [bp-2], 0	;@40F77
	je	@@15	;@40F7B
	mov	ax, word ptr [bp-2]	;@40F7D
	mov	dx, ax	;@40F80
	mov	bx, dx	;@40F82
	mov	es, word ptr ds:[83A2h]	;@40F84
	mov	ax, word ptr es:[bx+0Ah]	;@40F88
	mov	word ptr [bp-2], ax	;@40F8C
	mov	word ptr es:[bx+0Ah], si	;@40F8F
	mov	si, dx	;@40F93
	mov	byte ptr [bp-8], 1	;@40F95
	mov	byte ptr [bp-7], 0	;@40F99
	jmp	@@2	;@40F9D
@@15:	mov	ax, si	;@40FA0
	pop	di	;@40FA2
	pop	si	;@40FA3
	mov	sp, bp	;@40FA4
	pop	bp	;@40FA6
	dec	bp	;@40FA7
	ret	4	;@40FA8
SIMPLIFY_BINARY:	inc	bp	;@40FAB
	push	bp	;@40FAC
	mov	bp, sp	;@40FAD
	sub	sp, 6	;@40FAF
	push	si	;@40FB2
	push	di	;@40FB3
	mov	si, word ptr [bp+8]	;@40FB4
	xor	di, di	;@40FB7
	mov	es, word ptr ds:[83A2h]	;@40FB9
	mov	bx, word ptr es:[si]	;@40FBD
	mov	al, byte ptr [bx+788h]	;@40FC0
	and	al, 1	;@40FC4
	mov	byte ptr [bp-5], al	;@40FC6
	cmp	word ptr [bp+4], 0	;@40FC9
	jne	@@1	;@40FCD
	mov	ah, 0	;@40FCF
	or	ax, ax	;@40FD1
	jne	@@1	;@40FD3
	xor	ax, ax	;@40FD5
	jmp	short @@2	;@40FD7
@@1:	mov	ax, 4	;@40FD9
@@2:	mov	word ptr [bp-4], ax	;@40FDC
	mov	es, word ptr ds:[83A2h]	;@40FDF
	cmp	word ptr es:[si], 3Bh	;@40FE3
	jne	@@3	;@40FE7
	mov	ax, word ptr [bp+4]	;@40FE9
	mov	word ptr [bp-2], ax	;@40FEC
	jmp	short @@5	;@40FEF
@@3:	cmp	byte ptr [bp-5], 0	;@40FF1
	je	@@4	;@40FF5
	mov	word ptr [bp-2], 2	;@40FF7
	jmp	short @@5	;@40FFC
@@4:	mov	word ptr [bp-2], 1	;@40FFE
@@5:	mov	es, word ptr ds:[83A2h]	;@41003
	cmp	word ptr es:[si], 12h	;@41007
	jne	@@6	;@4100B
	db	81h, 4Eh, 6, 2, 0	; or word ptr [bp+6], 2	;@4100D
	jmp	short @@8	;@41012
@@6:	cmp	byte ptr [bp-5], 0	;@41014
	je	@@7	;@41018
	mov	word ptr [bp+6], 6	;@4101A
	jmp	short @@8	;@4101F
@@7:	mov	es, word ptr ds:[83A2h]	;@41021
	cmp	word ptr es:[si], 3Bh	;@41025
	je	@@8	;@41029
	mov	ax, word ptr [bp-4]	;@4102B
	mov	word ptr [bp+6], ax	;@4102E
@@8:	mov	es, word ptr ds:[83A2h]	;@41031
	push	word ptr es:[si+0Ah]	;@41035
	push	word ptr [bp+6]	;@41039
	push	word ptr [bp-2]	;@4103C
	call	SIMPLIFY_NODE	;@4103F
	mov	es, word ptr ds:[83A2h]	;@41042
	mov	word ptr es:[si+0Ah], ax	;@41046
	cmp	word ptr es:[si], 27h	;@4104A
	je	@@9	;@4104E
	cmp	word ptr es:[si], 28h	;@41050
	jne	@@10	;@41054
@@9:	mov	ax, word ptr [bp+4]	;@41056
	mov	word ptr [bp-2], ax	;@41059
	jmp	short @@11	;@4105C
@@10:	mov	word ptr [bp-2], 1	;@4105E
@@11:	mov	es, word ptr ds:[83A2h]	;@41063
	push	word ptr es:[si+0Ch]	;@41067
	push	word ptr [bp-4]	;@4106B
	push	word ptr [bp-2]	;@4106E
	call	SIMPLIFY_NODE	;@41071
	mov	es, word ptr ds:[83A2h]	;@41074
	mov	word ptr es:[si+0Ch], ax	;@41078
	cmp	word ptr es:[si+0Ah], 0	;@4107C
	je	@@12	;@41081
	mov	bx, word ptr es:[si+0Ah]	;@41083
	cmp	word ptr es:[bx], 0	;@41087
	jne	@@12	;@4108B
	mov	di, si	;@4108D
	mov	si, word ptr es:[di+0Ah]	;@4108F
	push	word ptr es:[di+0Ch]	;@41093
	call	far ptr PM_0B3C3	;@41097
@@12:	mov	es, word ptr ds:[83A2h]	;@4109C
	cmp	word ptr es:[si], 0	;@410A0
	je	@@13	;@410A4
	cmp	word ptr es:[si+0Ch], 0	;@410A6
	je	@@13	;@410AB
	mov	bx, word ptr es:[si+0Ch]	;@410AD
	cmp	word ptr es:[bx], 0	;@410B1
	jne	@@13	;@410B5
	mov	di, si	;@410B7
	mov	si, word ptr es:[di+0Ch]	;@410B9
	push	word ptr es:[di+0Ah]	;@410BD
	call	far ptr PM_0B3C3	;@410C1
@@13:	mov	es, word ptr ds:[83A2h]	;@410C6
	cmp	word ptr es:[si], 0	;@410CA
	jne	@@14	;@410CE
	jmp	@@23	;@410D0
@@14:	mov	bx, word ptr es:[si]	;@410D3
	sub	bx, 8	;@410D6
	cmp	bx, 33h	;@410D9
	jbe	@@15	;@410DC
	jmp	@@23	;@410DE
@@15:	shl	bx, 1	;@410E1
	jmp	word ptr cs:[bx+29C2h]	;@410E3
	push	si	;@410E8
	push	word ptr [bp+4]	;@410E9
	call	SIMPLIFY_MEMBER	;@410EC
@@16:	jmp	short @@22	;@410EF
	push	si	;@410F1
	push	word ptr [bp+4]	;@410F2
	call	SIMPLIFY_MULTIPLY	;@410F5
	jmp	@@16	;@410F8
	push	si	;@410FA
	call	SIMPLIFY_DIVIDE	;@410FB
	jmp	short @@22	;@410FE
	push	si	;@41100
	call	SIMPLIFY_MODULO	;@41101
	jmp	short @@22	;@41104
	push	si	;@41106
	call	SIMPLIFY_ADD	;@41107
	jmp	short @@22	;@4110A
	push	si	;@4110C
	call	FOLD_FAR_POINTER_CONSTANT	;@4110D
	jmp	short @@22	;@41110
	push	si	;@41112
	call	SIMPLIFY_SUBTRACT	;@41113
	jmp	short @@22	;@41116
	push	si	;@41118
	call	SIMPLIFY_AND	;@41119
	jmp	short @@22	;@4111C
	push	si	;@4111E
	call	SIMPLIFY_XOR	;@4111F
	jmp	short @@22	;@41122
	push	si	;@41124
	call	SIMPLIFY_OR	;@41125
	jmp	short @@22	;@41128
	push	si	;@4112A
	mov	ax, 1	;@4112B
	jmp	short @@17	;@4112E
	push	si	;@41130
	mov	ax, 0FFFFh	;@41131
@@17:	push	ax	;@41134
	call	SIMPLIFY_SHIFT	;@41135
	jmp	@@16	;@41138
	push	si	;@4113A
	mov	al, 0	;@4113B
@@18:	push	ax	;@4113D
	mov	ax, 0FFFFh	;@4113E
	jmp	short @@21	;@41141
	push	si	;@41143
	mov	al, 0	;@41144
	jmp	short @@19	;@41146
	push	si	;@41148
	mov	al, 1	;@41149
	jmp	@@18	;@4114B
	push	si	;@4114D
	mov	al, 1	;@4114E
@@19:	push	ax	;@41150
	mov	ax, 1	;@41151
	jmp	short @@21	;@41154
	push	si	;@41156
	mov	al, 1	;@41157
	jmp	short @@20	;@41159
	push	si	;@4115B
	mov	al, 0	;@4115C
@@20:	push	ax	;@4115E
	xor	ax, ax	;@4115F
@@21:	push	ax	;@41161
	call	SIMPLIFY_COMPARISON	;@41162
	jmp	short @@22	;@41165
	push	si	;@41167
	call	SIMPLIFY_ASSIGN	;@41168
@@22:	mov	si, ax	;@4116B
@@23:	or	di, di	;@4116D
	je	@@24	;@4116F
	push	di	;@41171
	call	far ptr PM_0B3EB	;@41172
@@24:	mov	ax, si	;@41177
	pop	di	;@41179
	pop	si	;@4117A
	mov	sp, bp	;@4117B
	pop	bp	;@4117D
	dec	bp	;@4117E
	ret	6	;@4117F
	db	'F)R)1):)@)j)p)X)d)^)', 0A7h, 29h, 0ADh, 29h, 0ADh, 29h, 0ADh	;@41182
	db	29h, 0ADh, 29h, 0ADh, 29h, 0ADh, 29h, 0ADh, 29h, 0ADh, 29h, 0ADh
	db	29h, 0ADh, 29h, 96h, 29h, 9Bh, 29h, 83h, ')z)', 8Dh, 29h, 88h
	db	29h, 0ADh, 29h, 0ADh, 29h, 0ADh, 29h, 0ADh, 29h, 0ADh, 29h, 0ADh
	db	29h, 0ADh, 29h, 0ADh, 29h, 0ADh, 29h, 0ADh, ')L)', 0ADh, 29h, 0ADh
	db	29h, 0ADh, 29h, 0ADh, 29h, 0ADh, 29h, 0ADh, 29h, 0ADh, 29h, 0ADh
	db	29h, 0ADh, 29h, 0ADh, 29h, 0ADh, 29h, 0ADh, 29h, 0ADh, ')()'
SIMPLIFY_CONDITION_TEST:	inc	bp	;@411EA
	push	bp	;@411EB
	mov	bp, sp	;@411EC
	push	word ptr ds:[64BAh]	;@411EE
	push	word ptr ds:[60E4h]	;@411F2
	xor	ax, ax	;@411F6
	xor	dx, dx	;@411F8
	push	ax	;@411FA
	push	dx	;@411FB
	call	far ptr PM_0B445	;@411FC
	push	ax	;@41201
	xor	ax, ax	;@41202
	push	ax	;@41204
	call	far ptr PM_0ACD0	;@41205
	pop	bp	;@4120A
	dec	bp	;@4120B
	ret	;@4120C
SIMPLIFY_CONDITIONAL:	inc	bp	;@4120D
	push	bp	;@4120E
	mov	bp, sp	;@4120F
	sub	sp, 4	;@41211
	push	si	;@41214
	push	di	;@41215
	mov	si, word ptr [bp+6]	;@41216
	cmp	word ptr [bp+4], 0	;@41219
	jne	@@1	;@4121D
	xor	ax, ax	;@4121F
	jmp	short @@2	;@41221
@@1:	mov	ax, 4	;@41223
@@2:	mov	word ptr [bp-4], ax	;@41226
	mov	es, word ptr ds:[83A2h]	;@41229
	push	word ptr es:[si+0Ah]	;@4122D
	mov	ax, 4	;@41231
	push	ax	;@41234
	mov	ax, 1	;@41235
	push	ax	;@41238
	call	SIMPLIFY_NODE	;@41239
	mov	es, word ptr ds:[83A2h]	;@4123C
	mov	word ptr es:[si+0Ah], ax	;@41240
	mov	bx, word ptr es:[si+0Ah]	;@41244
	cmp	word ptr es:[bx], 0	;@41248
	jne	@@3	;@4124C
	mov	ax, 1	;@4124E
	jmp	short @@4	;@41251
@@3:	xor	ax, ax	;@41253
@@4:	mov	byte ptr [bp-1], al	;@41255
	mov	es, word ptr ds:[83A2h]	;@41258
	push	word ptr es:[si+0Ah]	;@4125C
	push	cs	;@41260
	call	CONSTANT_TRUTH_VALUE_O099	;@41261
	or	ax, ax	;@41264
	je	@@5	;@41266
	cmp	ax, 1	;@41268
	je	@@7	;@4126B
	cmp	ax, 2	;@4126D
	je	@@8	;@41270
	jmp	@@20	;@41272
@@5:	mov	di, si	;@41275
	mov	es, word ptr ds:[83A2h]	;@41277
	mov	bx, word ptr es:[di+0Ch]	;@4127B
	push	word ptr es:[bx+0Ch]	;@4127F
	push	word ptr [bp-4]	;@41283
	push	word ptr [bp+4]	;@41286
	call	SIMPLIFY_NODE	;@41289
	mov	si, ax	;@4128C
	mov	es, word ptr ds:[83A2h]	;@4128E
	mov	bx, word ptr es:[di+0Ch]	;@41292
	mov	word ptr es:[bx+0Ch], 0	;@41296
@@6:	push	di	;@4129C
	call	far ptr PM_0B3C3	;@4129D
	jmp	@@20	;@412A2
@@7:	mov	di, si	;@412A5
	mov	es, word ptr ds:[83A2h]	;@412A7
	mov	bx, word ptr es:[di+0Ch]	;@412AB
	push	word ptr es:[bx+0Ah]	;@412AF
	push	word ptr [bp-4]	;@412B3
	push	word ptr [bp+4]	;@412B6
	call	SIMPLIFY_NODE	;@412B9
	mov	si, ax	;@412BC
	mov	es, word ptr ds:[83A2h]	;@412BE
	mov	bx, word ptr es:[di+0Ch]	;@412C2
	mov	word ptr es:[bx+0Ah], 0	;@412C6
	jmp	@@6	;@412CC
@@8:	mov	al, byte ptr [bp-1]	;@412CE
	mov	ah, 0	;@412D1
	or	ax, ax	;@412D3
	je	@@9	;@412D5
	jmp	@@20	;@412D7
@@9:	mov	es, word ptr ds:[83A2h]	;@412DA
	mov	bx, word ptr es:[si+0Ch]	;@412DE
	push	word ptr es:[bx+0Ah]	;@412E2
	push	word ptr [bp-4]	;@412E6
	push	word ptr [bp+4]	;@412E9
	call	SIMPLIFY_NODE	;@412EC
	mov	es, word ptr ds:[83A2h]	;@412EF
	mov	bx, word ptr es:[si+0Ch]	;@412F3
	mov	word ptr es:[bx+0Ah], ax	;@412F7
	mov	bx, word ptr es:[si+0Ch]	;@412FB
	cmp	word ptr es:[bx+0Ah], 0	;@412FF
	je	@@12	;@41304
	mov	bx, word ptr es:[si+0Ch]	;@41306
	mov	bx, word ptr es:[bx+0Ah]	;@4130A
	cmp	word ptr es:[bx], 0	;@4130E
	jne	@@10	;@41312
	mov	ax, 1	;@41314
	jmp	short @@11	;@41317
@@10:	xor	ax, ax	;@41319
@@11:	mov	byte ptr [bp-1], al	;@4131B
@@12:	mov	al, byte ptr [bp-1]	;@4131E
	mov	ah, 0	;@41321
	or	ax, ax	;@41323
	jne	@@15	;@41325
	mov	es, word ptr ds:[83A2h]	;@41327
	mov	bx, word ptr es:[si+0Ch]	;@4132B
	push	word ptr es:[bx+0Ch]	;@4132F
	push	word ptr [bp-4]	;@41333
	push	word ptr [bp+4]	;@41336
	call	SIMPLIFY_NODE	;@41339
	mov	es, word ptr ds:[83A2h]	;@4133C
	mov	bx, word ptr es:[si+0Ch]	;@41340
	mov	word ptr es:[bx+0Ch], ax	;@41344
	mov	bx, word ptr es:[si+0Ch]	;@41348
	cmp	word ptr es:[bx+0Ch], 0	;@4134C
	je	@@15	;@41351
	mov	bx, word ptr es:[si+0Ch]	;@41353
	mov	bx, word ptr es:[bx+0Ch]	;@41357
	cmp	word ptr es:[bx], 0	;@4135B
	jne	@@13	;@4135F
	mov	ax, 1	;@41361
	jmp	short @@14	;@41364
@@13:	xor	ax, ax	;@41366
@@14:	mov	byte ptr [bp-1], al	;@41368
@@15:	mov	al, byte ptr [bp-1]	;@4136B
	mov	ah, 0	;@4136E
	or	ax, ax	;@41370
	je	@@16	;@41372
	jmp	@@20	;@41374
@@16:	mov	es, word ptr ds:[83A2h]	;@41377
	mov	bx, word ptr es:[si+0Ch]	;@4137B
	cmp	word ptr es:[bx+0Ah], 0	;@4137F
	jne	@@17	;@41384
	call	SIMPLIFY_CONDITION_TEST	;@41386
	mov	es, word ptr ds:[83A2h]	;@41389
	mov	bx, word ptr es:[si+0Ch]	;@4138D
	mov	word ptr es:[bx+0Ah], ax	;@41391
@@17:	mov	es, word ptr ds:[83A2h]	;@41395
	mov	bx, word ptr es:[si+0Ch]	;@41399
	cmp	word ptr es:[bx+0Ch], 0	;@4139D
	jne	@@18	;@413A2
	call	SIMPLIFY_CONDITION_TEST	;@413A4
	mov	es, word ptr ds:[83A2h]	;@413A7
	mov	bx, word ptr es:[si+0Ch]	;@413AB
	mov	word ptr es:[bx+0Ch], ax	;@413AF
@@18:	mov	es, word ptr ds:[83A2h]	;@413B3
	mov	bx, word ptr es:[si+0Ch]	;@413B7
	push	word ptr es:[bx+0Ah]	;@413BB
	mov	bx, word ptr es:[si+0Ch]	;@413BF
	push	word ptr es:[bx+0Ch]	;@413C3
	mov	al, 1	;@413C7
	push	ax	;@413C9
	call	far ptr PM_0B431	;@413CA
	or	al, al	;@413CF
	je	@@19	;@413D1
	mov	es, word ptr ds:[83A2h]	;@413D3
	mov	di, word ptr es:[si+0Ch]	;@413D7
	mov	ax, word ptr es:[di+0Ch]	;@413DB
	mov	word ptr es:[si+0Ch], ax	;@413DF
	mov	word ptr es:[di+0Ch], 0	;@413E3
	mov	word ptr es:[si], 2Ah	;@413E9
	push	di	;@413EE
	call	far ptr PM_0B3C3	;@413EF
	push	si	;@413F4
	push	word ptr [bp-4]	;@413F5
	push	word ptr [bp+4]	;@413F8
	call	SIMPLIFY_NODE	;@413FB
	mov	si, ax	;@413FE
	jmp	short @@20	;@41400
@@19:	cmp	word ptr [bp+4], 0	;@41402
	jne	@@20	;@41406
	push	word ptr ds:[64BAh]	;@41408
	mov	es, word ptr ds:[83A2h]	;@4140C
	mov	bx, word ptr es:[si+0Ch]	;@41410
	push	word ptr es:[bx+0Ah]	;@41414
	xor	ax, ax	;@41418
	push	ax	;@4141A
	call	far ptr PM_0ACD0	;@4141B
	mov	es, word ptr ds:[83A2h]	;@41420
	mov	bx, word ptr es:[si+0Ch]	;@41424
	mov	word ptr es:[bx+0Ah], ax	;@41428
	push	word ptr ds:[64BAh]	;@4142C
	mov	bx, word ptr es:[si+0Ch]	;@41430
	push	word ptr es:[bx+0Ch]	;@41434
	xor	ax, ax	;@41438
	push	ax	;@4143A
	call	far ptr PM_0ACD0	;@4143B
	mov	es, word ptr ds:[83A2h]	;@41440
	mov	bx, word ptr es:[si+0Ch]	;@41444
	mov	word ptr es:[bx+0Ch], ax	;@41448
	mov	ax, word ptr ds:[64BAh]	;@4144C
	mov	word ptr es:[si+8], ax	;@4144F
@@20:	cmp	byte ptr [bp-1], 0	;@41453
	je	@@21	;@41457
	xor	ax, ax	;@41459
	push	ax	;@4145B
	push	si	;@4145C
	call	far ptr PM_0B44F	;@4145D
	mov	si, ax	;@41462
@@21:	mov	ax, si	;@41464
	pop	di	;@41466
	pop	si	;@41467
	mov	sp, bp	;@41468
	pop	bp	;@4146A
	dec	bp	;@4146B
	ret	4	;@4146C
SIMPLIFY_NODE:	inc	bp	;@4146F
	push	bp	;@41470
	mov	bp, sp	;@41471
	push	si	;@41473
	push	di	;@41474
	mov	si, word ptr [bp+8]	;@41475
	mov	di, word ptr [bp+4]	;@41478
	cmp	sp, 912Ch	;@4147B
	jae	@@1	;@4147F
	mov	ax, 6	;@41481
	push	ax	;@41484
	call	far ptr PM_005D6	;@41485
	pop	cx	;@4148A
@@1:	or	si, si	;@4148B
	jne	@@2	;@4148D
	jmp	@@9	;@4148F
@@2:	mov	es, word ptr ds:[83A2h]	;@41492
	mov	bx, word ptr es:[si]	;@41496
	dec	bx	;@41499
	cmp	bx, 48h	;@4149A
	jbe	@@3	;@4149D
	jmp	@@9	;@4149F
@@3:	shl	bx, 1	;@414A2
	jmp	word ptr cs:[bx+2E12h]	;@414A4
	push	si	;@414A9
	call	SIMPLIFY_CALL	;@414AA
@@4:	mov	si, ax	;@414AD
	jmp	@@9	;@414AF
	push	si	;@414B2
	push	word ptr [bp+6]	;@414B3
	push	di	;@414B6
	call	SIMPLIFY_CAST	;@414B7
	jmp	short @@5	;@414BA
	push	si	;@414BC
	push	word ptr [bp+6]	;@414BD
	push	di	;@414C0
	call	SIMPLIFY_UNARY	;@414C1
	jmp	short @@5	;@414C4
	push	si	;@414C6
	push	word ptr [bp+6]	;@414C7
	push	di	;@414CA
	call	SIMPLIFY_BINARY	;@414CB
@@5:	jmp	@@4	;@414CE
	push	si	;@414D0
	push	di	;@414D1
	call	SIMPLIFY_LOGICAL_AND	;@414D2
	jmp	short @@6	;@414D5
	push	si	;@414D7
	push	di	;@414D8
	call	SIMPLIFY_LOGICAL_OR	;@414D9
	jmp	short @@6	;@414DC
	push	si	;@414DE
	push	di	;@414DF
	call	SIMPLIFY_CONDITIONAL	;@414E0
	jmp	short @@6	;@414E3
	push	si	;@414E5
	push	di	;@414E6
	call	SIMPLIFY_COMMA	;@414E7
@@6:	jmp	@@4	;@414EA
	mov	es, word ptr ds:[83A2h]	;@414EC
	mov	bx, word ptr es:[si+0Ah]	;@414F0
	mov	es, word ptr ds:[662Ch]	;@414F4
	mov	al, byte ptr es:[bx+7]	;@414F8
	mov	ah, 0	;@414FC
	sar	ax, 1	;@414FE
	sar	ax, 1	;@41500
	sar	ax, 1	;@41502
	dec	ax	;@41504
	mov	bx, ax	;@41505
	cmp	bx, 9	;@41507
	ja	@@7	;@4150A
	shl	bx, 1	;@4150C
	jmp	word ptr cs:[bx+2DFEh]	;@4150E
@@7:	mov	es, word ptr ds:[83A2h]	;@41513
	mov	bx, word ptr es:[si+8]	;@41517
	mov	es, word ptr ds:[65B6h]	;@4151B
	cmp	word ptr es:[bx], 12h	;@4151F
	jne	@@8	;@41523
	db	81h, 66h, 6, 0FDh, 0FFh	; and word ptr [bp+6], 0FFFDh	;@41525
@@8:	db	8Eh, 6, 0A2h, 83h	; mov es, word ptr ds:[83A2h]	;@4152A
	mov	bx, word ptr es:[si+0Ah]	;@4152E
	mov	es, word ptr ds:[662Ch]	;@41532
	mov	al, byte ptr [bp+6]	;@41536
	or	byte ptr es:[bx+6], al	;@41539
	cmp	word ptr ds:[6102h], 1	;@4153D
	jne	@@9	;@41542
	test	word ptr [bp+6], 4	;@41544
	je	@@9	;@41549
	mov	es, word ptr ds:[83A2h]	;@4154B
	mov	bx, word ptr es:[si+0Ah]	;@4154F
	mov	es, word ptr ds:[662Ch]	;@41553
	mov	al, byte ptr es:[bx+6]	;@41557
	mov	ah, 0	;@4155B
	test	ax, 2	;@4155D
	jne	@@9	;@41560
	mov	ax, 16Bh	;@41562
	push	ax	;@41565
	mov	es, word ptr ds:[83A2h]	;@41566
	push	word ptr es:[si+0Ah]	;@4156A
	call	far ptr PM_0AEED	;@4156E
	push	dx	;@41573
	push	ax	;@41574
	xor	ax, ax	;@41575
	xor	dx, dx	;@41577
	push	ax	;@41579
	push	dx	;@4157A
	mov	es, word ptr ds:[83A2h]	;@4157B
	push	word ptr es:[si+16h]	;@4157F
	push	word ptr es:[si+18h]	;@41583
	call	far ptr PM_0AEF2	;@41587
	mov	es, word ptr ds:[83A2h]	;@4158C
	mov	bx, word ptr es:[si+0Ah]	;@41590
	mov	es, word ptr ds:[662Ch]	;@41594
	or	byte ptr es:[bx+6], 2	;@41598
	jmp	short @@9	;@4159D
@@9:	or	di, di	;@4159F
	jne	@@10	;@415A1
	push	si	;@415A3
	call	far ptr PM_0B42C	;@415A4
	or	al, al	;@415A9
	je	@@10	;@415AB
	push	si	;@415AD
	call	far ptr PM_0B3C3	;@415AE
	xor	si, si	;@415B3
@@10:	mov	ax, si	;@415B5
	pop	di	;@415B7
	pop	si	;@415B8
	pop	bp	;@415B9
	dec	bp	;@415BA
	ret	6	;@415BB
	db	0DFh, 2Dh, 0DFh, 2Dh, 0DFh, '-S-S-S-', 0DFh, '-S-S-', 0DFh, 2Dh	;@415BE
	db	2Ch, 2Dh, 0DFh, 2Dh, 0DFh, 2Dh, 0DFh, 2Dh, 0DFh, 2Dh, 0DFh, 2Dh	;@415D2
	db	0DFh, 2Dh, 6, 2Dh, 6, 2Dh, 6, 2Dh, 6, 2Dh, 6, 2Dh, 6, 2Dh, 6, 2Dh
	db	6, 2Dh, 6, 2Dh, 6, 2Dh, 6, 2Dh, 6, 2Dh, 6, 2Dh, 6, 2Dh, 6, 2Dh
	db	6, 2Dh, 6, 2Dh, 6, 2Dh, 6, 2Dh, 6, 2Dh, 6, 2Dh, 6, 2Dh, 6, 2Dh
	db	6, 2Dh, 6, 2Dh, 6, 2Dh, 6, 2Dh, 0DFh, 2Dh, 0DFh, 2Dh, 1Eh, 2Dh
	db	0DFh, 2Dh, 10h, 2Dh, 17h, 2Dh, 0DFh, '-%-', 6, 2Dh, 0DFh, 2Dh
	db	6, 2Dh, 0FCh, 2Ch, 0FCh, 2Ch, 0FCh, 2Ch, 0FCh, 2Ch, 0FCh, 2Ch
	db	0DFh, 2Dh, 0DFh, 2Dh, 0F2h, 2Ch, 0E9h, 2Ch, 0DFh, 2Dh, 0DFh, 2Dh
	db	0DFh, 2Dh, 0DFh, 2Dh, 6, 2Dh, 0DFh, 2Dh, 0DFh, 2Dh, 0DFh, 2Dh
	db	0FCh, 2Ch, 0FCh, 2Ch, 0DFh, 2Dh, 0DFh, 2Dh, 0DFh, 2Dh, 0DFh, 2Dh
	db	0DFh, 2Dh, 0DFh, 2Dh, 0DFh, 2Dh, 0DFh, 2Dh, 0FCh, 2Ch
SIMPLIFY_EXPRESSION_O099:	push	bp	;@41664
	mov	bp, sp	;@41665
	push	si	;@41667
	push	di	;@41668
	mov	si, word ptr [bp+8]	;@41669
	cmp	byte ptr [bp+6], 0	;@4166C
	je	@@1	;@41670
	xor	di, di	;@41672
	jmp	short @@2	;@41674
@@1:	mov	di, 1	;@41676
@@2:	push	si	;@41679
	cmp	byte ptr [bp+6], 0	;@4167A
	je	@@3	;@4167E
	xor	ax, ax	;@41680
	jmp	short @@4	;@41682
@@3:	mov	ax, 4	;@41684
@@4:	push	ax	;@41687
	push	di	;@41688
	call	SIMPLIFY_NODE	;@41689
	mov	si, ax	;@4168C
	pop	di	;@4168E
	pop	si	;@4168F
	pop	bp	;@41690
	retf	4	;@41691
O099	ends

G41694	segment byte public 'CODE'
	db	0E7h, 3, 77h, 3, 71h, 3, 48h, 3, 3Fh, 3, 18h, 3, 0Dh, 3, 0CDh	;@41694
	db	2, 0BEh, 2, 0A7h, 1, 97h, 1, 72h, 1, 62h, 1, 4, 1, 0DEh, 0, 0C6h
	db	0, 9Eh, 0, 76h, 0, 5Eh, 0, 8Fh, 7, 5, 7, 0F2h, 6, 0CCh, 6, 0B4h
	db	6, 9Ch, 6, 27h, 6, 1Bh, 6, 0FBh, 5, 2Ah, 5, 0E9h, 4, 2Eh, 4, 1Ah
	db	4, 4, 4, 0EBh, 0Bh, 8Fh, 0Bh, 89h, 0Bh, 80h, 0Bh, 66h, 0Bh, 4Eh
	db	0Bh, 34h, 0Bh, 8Bh, 0Ah, 11h, 0Ah, 0CEh, 9, 0B1h, 9, 0A2h, 9, 71h
	db	9, 4Dh, 9, 3Ah, 8, 32h, 8, 2Ch, 8, 0D2h, 0Eh, 0B8h, 0Eh, 0A3h
	db	0Eh, 9Ah, 0Eh, 84h, 0Eh, 75h, 0Eh, 0F1h, 0Dh, 0B8h, 0Dh, 0B0h
	db	0Dh, 75h, 0Dh, 56h, 0Dh, 3Fh, 0Dh, 0Ah, 0Dh, 4, 0Dh, 0CFh, 0Ch
	db	25h, 0Ch, 0ABh, 13h, 8Ah, 13h, 6Fh, 12h, 82h, 11h, 6Dh, 11h, 5Eh
	db	11h, 1, 11h, 0E8h, 17h, 8Fh, 17h, 47h, 17h, 7Ah, 16h, 5Eh, 16h
	db	58h, 16h, 24h, 16h, 0D4h, 15h, 33h, 15h, 16h, 15h, 0BFh, 14h, 6Ah
	db	14h, 13h, 14h, 0EEh, 1Bh, 27h, 1Bh, 0EEh, 1Ah, 0B4h, 1Ah, 45h
	db	1Ah, 0EEh, 19h, 99h, 19h, 42h, 19h, 0A0h, 18h, 0EBh, 1Fh, 0, 1Fh
	db	54h, 1Eh, 0AAh, 1Dh, 6Ah, 1Dh, 21h, 1Dh, 0D6h, 1Ch, 53h, 1Ch, 4Bh
	db	1Ch, 33h, 1Ch, 1Bh, 1Ch, 'z#k#S#', 9Fh, '"b"', 0CDh, 21h, 0A3h
	db	20h, 85h, ' ~ ', 90h, 27h, 90h, '&v&"&c%]%', 0DBh, '$$$', 1Eh
	db	24h, 0E0h, '*H*?*', 0B5h, 29h, 4, 29h, 0DAh, 28h, 0F1h, 2Dh, 0E7h
	db	2Dh, 0CAh, 2Dh, 0B1h, 2Dh, 0C8h, 2Ch, 0A0h, ',~,^,2,', 0Dh, 2Ch
	db	0, 0, 0, 0
G41694	ends

O100	segment para public 'CODE'
	assume	cs:O100
PACK_EXPR_TREE:	push	bp	;@417B0
	mov	bp, sp	;@417B1
	dec	sp	;@417B3
	dec	sp	;@417B4
	push	si	;@417B5
	push	di	;@417B6
	mov	di, word ptr [bp+6]	;@417B7
	or	di, di	;@417BA
	je	@@1	;@417BC
	mov	es, word ptr ds:[83A2h]	;@417BE
	cmp	word ptr es:[di], 0	;@417C2
	jne	@@2	;@417C6
@@1:	xor	ax, ax	;@417C8
	jmp	@@6	;@417CA
@@2:	mov	es, word ptr ds:[83A2h]	;@417CD
	mov	ax, word ptr es:[di]	;@417D1
	mov	word ptr [bp-2], ax	;@417D4
	mov	cx, 8	;@417D7
	mov	bx, 26Ah	;@417DA
@@3:	mov	ax, word ptr cs:[bx]	;@417DD
	cmp	ax, word ptr [bp-2]	;@417E0
	je	@@4	;@417E3
	inc	bx	;@417E5
	inc	bx	;@417E6
	loop	@@3	;@417E7
	jmp	@@5	;@417E9
@@4:	jmp	word ptr cs:[bx+10h]	;@417EC
	db	1Eh, 0B8h, 'LfP', 0B8h, 0Eh, 0, 50h, 9Ah, 2Fh, 0, 0E0h, 3, 8Bh	;@417F0
	db	0F0h, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 45h, 0Ch, 26h, 8Bh, 55h, 0Ah
	db	8Eh, 6, 'Lf&', 89h, 44h, 0Ch, 26h, 89h, 54h, 0Ah, 0E9h, 0ABh, 1
	db	1Eh, 0B8h, 'LfP', 0B8h, 14h, 0, 50h, 9Ah, 2Fh, 0, 0E0h, 3, 8Bh
	db	0F0h, 0FFh, '6Lf', 5, 0Ah, 0, 50h, 0FFh, 36h, 0A2h, 83h, 8Bh, 0C7h
	db	5, 0Ah, 0, 50h, 0B8h, 0Ah, 0, 50h, 9Ah, 3, 0, 68h, 1, 0E9h, 7Dh
	db	1, 1Eh, 0B8h, 'LfP', 0B8h, 10h, 0, 50h, 9Ah, 2Fh, 0, 0E0h, 3, 8Bh
	db	0F0h, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 45h, 0Ah, 8Eh, 6, 'Lf&', 89h
	db	44h, 0Ah, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 45h, 0Ch, 8Eh, 6, 'Lf&'
	db	89h, 44h, 0Ch, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 45h, 0Eh, 8Eh, 6, 'Lf&'
	db	89h, 44h, 0Eh, 0E9h, 3Ah, 1, 1Eh, 0B8h, 'LfP', 0B8h, 10h, 0, 50h
	db	9Ah, 2Fh, 0, 0E0h, 3, 8Bh, 0F0h, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 45h
	db	0Ah, 8Eh, 6, 'Lf&', 89h, 44h, 0Ah, 8Eh, 6, 0A2h, 83h, 26h, 8Bh
	db	45h, 0Ch, 8Eh, 6, 'Lf&', 89h, 44h, 0Ch, 8Eh, 6, 0A2h, 83h, 26h
	db	8Bh, 45h, 0Eh, 8Eh, 6, 'Lf&', 89h, 44h, 0Eh, 0E9h, 0F7h, 0, 1Eh
	db	0B8h, 'LfP', 0B8h, 12h, 0, 50h, 9Ah, 2Fh, 0, 0E0h, 3, 8Bh, 0F0h
	db	8Eh, 6, 0A2h, 83h, 26h, 8Bh, 45h, 0Ah, 8Eh, 6, 'Lf&', 89h, 44h
	db	0Ah, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 45h, 0Ch, 8Eh, 6, 'Lf&', 89h
	db	44h, 0Ch, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 45h, 0Eh, 8Eh, 6, 'Lf&'
	db	89h, 44h, 0Eh, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 45h, 10h, 8Eh, 6, 'Lf&'
	db	89h, 44h, 10h, 0E9h, 0A4h, 0, 1Eh, 0B8h, 'LfP', 0B8h, 0Eh, 0, 50h
	db	9Ah, 2Fh, 0, 0E0h, 3, 8Bh, 0F0h, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 45h
	db	0Ah, 8Eh, 6, 'Lf&', 89h, 44h, 0Ah, 8Eh, 6, 0A2h, 83h, 26h, 8Bh
	db	45h, 0Ch, 0EBh, 72h, 1Eh, 0B8h, 'LfP', 0B8h, 0Eh, 0, 50h, 9Ah
	db	2Fh, 0, 0E0h, 3, 8Bh, 0F0h, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 45h, 0Ah
	db	8Eh, 6, 'Lf&', 89h, 44h, 0Ah, 8Eh, 6, 0A2h, 83h, 26h, 8Ah, 45h
	db	0Ch, 8Eh, 6, 'Lf&', 88h, 44h, 0Ch, 8Eh, 6, 0A2h, 83h, 26h, 8Ah
	db	45h, 0Dh, 8Eh, 6, 'Lf&', 88h, 44h, 0Dh, 0EBh, 38h
@@5:	push	ds	;@4198E
	mov	ax, 664Ch	;@4198F
	push	ax	;@41992
	mov	ax, 0Eh	;@41993
	push	ax	;@41996
	call	far ptr PM_0BF8F	;@41997
	mov	si, ax	;@4199C
	mov	es, word ptr ds:[83A2h]	;@4199E
	push	word ptr es:[di+0Ah]	;@419A2
	push	cs	;@419A6
	call	PACK_EXPR_TREE	;@419A7
	mov	es, word ptr ds:[664Ch]	;@419AA
	mov	word ptr es:[si+0Ah], ax	;@419AE
	mov	es, word ptr ds:[83A2h]	;@419B2
	push	word ptr es:[di+0Ch]	;@419B6
	push	cs	;@419BA
	call	PACK_EXPR_TREE	;@419BB
	mov	es, word ptr ds:[664Ch]	;@419BE
	mov	word ptr es:[si+0Ch], ax	;@419C2
	mov	es, word ptr ds:[83A2h]	;@419C6
	mov	al, byte ptr es:[di]	;@419CA
	mov	es, word ptr ds:[664Ch]	;@419CD
	mov	byte ptr es:[si], al	;@419D1
	mov	es, word ptr ds:[83A2h]	;@419D4
	mov	al, byte ptr es:[di+6]	;@419D8
	mov	es, word ptr ds:[664Ch]	;@419DC
	mov	byte ptr es:[si+1], al	;@419E0
	mov	es, word ptr ds:[83A2h]	;@419E4
	mov	ax, word ptr es:[di+8]	;@419E8
	mov	es, word ptr ds:[664Ch]	;@419EC
	mov	word ptr es:[si+2], ax	;@419F0
	mov	ax, si	;@419F4
	add	ax, 4	;@419F6
	push	word ptr ds:[664Ch]	;@419F9
	push	ax	;@419FD
	mov	ax, di	;@419FE
	add	ax, 14h	;@41A00
	push	word ptr ds:[83A2h]	;@41A03
	push	ax	;@41A07
	mov	cx, 6	;@41A08
	call	far ptr PM_BCC_RUNTIME_COPY	;@41A0B
	mov	ax, si	;@41A10
@@6:	pop	di	;@41A12
	pop	si	;@41A13
	mov	sp, bp	;@41A14
	pop	bp	;@41A16
	retf	2	;@41A17
	db	1, 0, 2, 0, 3, 0, 7, 0, 38h, 0, 39h, 0, 48h, 0, 4Ah, 0, 0DCh, 0	;@41A1A
	db	40h, 0, 6Bh, 0, 0DCh, 0, 1Fh, 1, 9Ch, 1, 99h, 0, 72h, 1
UNPACK_EXPR_TREE_O100:	push	bp	;@41A3A
	mov	bp, sp	;@41A3B
	dec	sp	;@41A3D
	dec	sp	;@41A3E
	push	si	;@41A3F
	push	di	;@41A40
	mov	si, word ptr [bp+6]	;@41A41
	or	si, si	;@41A44
	jne	@@1	;@41A46
	xor	ax, ax	;@41A48
	jmp	@@5	;@41A4A
@@1:	call	far ptr PM_0B422	;@41A4D
	mov	di, ax	;@41A52
	mov	es, word ptr ds:[664Ch]	;@41A54
	mov	al, byte ptr es:[si]	;@41A58
	mov	ah, 0	;@41A5B
	mov	es, word ptr ds:[83A2h]	;@41A5D
	mov	word ptr es:[di], ax	;@41A61
	mov	es, word ptr ds:[664Ch]	;@41A64
	mov	al, byte ptr es:[si+1]	;@41A68
	mov	es, word ptr ds:[83A2h]	;@41A6C
	mov	byte ptr es:[di+6], al	;@41A70
	mov	es, word ptr ds:[664Ch]	;@41A74
	mov	ax, word ptr es:[si+2]	;@41A78
	mov	es, word ptr ds:[83A2h]	;@41A7C
	mov	word ptr es:[di+8], ax	;@41A80
	mov	ax, di	;@41A84
	add	ax, 14h	;@41A86
	push	word ptr ds:[83A2h]	;@41A89
	push	ax	;@41A8D
	mov	ax, si	;@41A8E
	add	ax, 4	;@41A90
	push	word ptr ds:[664Ch]	;@41A93
	push	ax	;@41A97
	mov	cx, 6	;@41A98
	call	far ptr PM_BCC_RUNTIME_COPY	;@41A9B
	mov	es, word ptr ds:[664Ch]	;@41AA0
	mov	al, byte ptr es:[si]	;@41AA4
	mov	ah, 0	;@41AA7
	mov	word ptr [bp-2], ax	;@41AA9
	mov	cx, 8	;@41AAC
	mov	bx, 476h	;@41AAF
@@2:	mov	ax, word ptr cs:[bx]	;@41AB2
	cmp	ax, word ptr [bp-2]	;@41AB5
	je	@@3	;@41AB8
	inc	bx	;@41ABA
	inc	bx	;@41ABB
	loop	@@2	;@41ABC
	jmp	@@4	;@41ABE
@@3:	jmp	word ptr cs:[bx+10h]	;@41AC1
	db	8Eh, 6, 'Lf&', 8Bh, 44h, 0Ch, 26h, 8Bh, 54h, 0Ah, 8Eh, 6, 0A2h	;@41AC5
	db	83h, 26h, 89h, 45h, 0Ch, 26h, 89h, 55h, 0Ah, 0E9h, 3Ch, 1, 0FFh
	db	36h, 0A2h, 83h, 8Bh, 0C7h, 5, 0Ah, 0, 50h, 0FFh, '6Lf', 8Bh, 0C6h
	db	5, 0Ah, 0, 50h, 0B8h, 0Ah, 0, 50h, 9Ah, 3, 0, 68h, 1, 0E9h, 1Ch
	db	1, 8Eh, 6, 'Lf&', 8Bh, 44h, 0Ah, 8Eh, 6, 0A2h, 83h, 26h, 89h, 45h
	db	0Ah, 8Eh, 6, 'Lf&', 8Bh, 44h, 0Ch, 8Eh, 6, 0A2h, 83h, 26h, 89h
	db	45h, 0Ch, 8Eh, 6, 'Lf&', 8Bh, 44h, 0Eh, 8Eh, 6, 0A2h, 83h, 26h
	db	89h, 45h, 0Eh, 0E9h, 0E9h, 0, 8Eh, 6, 'Lf&', 8Bh, 44h, 0Ah, 8Eh
	db	6, 0A2h, 83h, 26h, 89h, 45h, 0Ah, 8Eh, 6, 'Lf&', 8Bh, 44h, 0Ch
	db	8Eh, 6, 0A2h, 83h, 26h, 89h, 45h, 0Ch, 8Eh, 6, 'Lf&', 8Bh, 44h
	db	0Eh, 8Eh, 6, 0A2h, 83h, 26h, 89h, 45h, 0Eh, 0E9h, 0B6h, 0, 8Eh
	db	6, 'Lf&', 8Bh, 44h, 0Ah, 8Eh, 6, 0A2h, 83h, 26h, 89h, 45h, 0Ah
	db	8Eh, 6, 'Lf&', 8Bh, 44h, 0Ch, 8Eh, 6, 0A2h, 83h, 26h, 89h, 45h
	db	0Ch, 8Eh, 6, 'Lf&', 8Bh, 44h, 0Eh, 8Eh, 6, 0A2h, 83h, 26h, 89h
	db	45h, 0Eh, 8Eh, 6, 'Lf&', 8Bh, 44h, 10h, 8Eh, 6, 0A2h, 83h, 26h
	db	89h, 45h, 10h, 0EBh, 74h, 8Eh, 6, 'Lf&', 8Bh, 44h, 0Ah, 8Eh, 6
	db	0A2h, 83h, 26h, 89h, 45h, 0Ah, 8Eh, 6, 'Lf&', 8Bh, 44h, 0Ch, 0EBh
	db	52h, 8Eh, 6, 'Lf&', 8Bh, 44h, 0Ah, 8Eh, 6, 0A2h, 83h, 26h, 89h
	db	45h, 0Ah, 8Eh, 6, 'Lf&', 8Ah, 44h, 0Ch, 8Eh, 6, 0A2h, 83h, 26h
	db	88h, 45h, 0Ch, 8Eh, 6, 'Lf&', 8Ah, 44h, 0Dh, 8Eh, 6, 0A2h, 83h
	db	26h, 88h, 45h, 0Dh, 0EBh, 28h
@@4:	mov	es, word ptr ds:[664Ch]	;@41BF4
	push	word ptr es:[si+0Ah]	;@41BF8
	push	cs	;@41BFC
	call	UNPACK_EXPR_TREE_O100	;@41BFD
	mov	es, word ptr ds:[83A2h]	;@41C00
	mov	word ptr es:[di+0Ah], ax	;@41C04
	mov	es, word ptr ds:[664Ch]	;@41C08
	push	word ptr es:[si+0Ch]	;@41C0C
	push	cs	;@41C10
	call	UNPACK_EXPR_TREE_O100	;@41C11
	mov	es, word ptr ds:[83A2h]	;@41C14
	mov	word ptr es:[di+0Ch], ax	;@41C18
	mov	ax, di	;@41C1C
@@5:	pop	di	;@41C1E
	pop	si	;@41C1F
	mov	sp, bp	;@41C20
	pop	bp	;@41C22
	retf	2	;@41C23
	db	1, 0, 2, 0, 3, 0, 7, 0, 38h, 0, 39h, 0, 48h, 0, 4Ah, 0, 83h, 3	;@41C26
	db	15h, 3, 30h, 3, 83h, 3, 0B6h, 3, 12h, 4, 50h, 3, 0F8h, 3
EXPR_BANK_MARK_O100:	push	bp	;@41C46
	mov	bp, sp	;@41C47
	mov	ax, word ptr ds:[6650h]	;@41C49
	pop	bp	;@41C4C
	retf	;@41C4D
EXPR_BANK_RESET_O100:	push	bp	;@41C4E
	mov	bp, sp	;@41C4F
	mov	word ptr ds:[6652h], 0	;@41C51
	mov	ax, word ptr [bp+6]	;@41C57
	mov	word ptr ds:[6650h], ax	;@41C5A
	pop	bp	;@41C5D
	retf	2	;@41C5E
O100	ends

G41C61	segment byte public 'CODE'
	db	4Bh, 3, 0EEh, 2, 0A0h, 2, 5Eh, 2, 0EAh, 1, 0A8h, 1, 7Eh, 1, 2Bh	;@41C61
	db	1, 0E8h, 0, 0A5h, 0, 94h, 0, 77h, 0, 4Ch, 0, 0, 0, 0, 0, 0
G41C61	ends

O101	segment para public 'CODE'
	assume	cs:O101
C9_ALLOC_MEMBER_O101:	push	bp	;@41C80
	mov	bp, sp	;@41C81
	push	si	;@41C83
	push	di	;@41C84
	mov	si, word ptr [bp+6]	;@41C85
	push	ds	;@41C88
	mov	ax, 7AC0h	;@41C89
	push	ax	;@41C8C
	mov	al, byte ptr [si+14ECh]	;@41C8D
	cbw	;@41C91
	push	ax	;@41C92
	call	far ptr PM_0BF8F	;@41C93
	mov	di, ax	;@41C98
	push	word ptr ds:[7AC0h]	;@41C9A
	push	di	;@41C9E
	xor	ax, ax	;@41C9F
	push	ax	;@41CA1
	mov	al, byte ptr [si+14ECh]	;@41CA2
	cbw	;@41CA6
	push	ax	;@41CA7
	call	far ptr PM_0AA35	;@41CA8
	mov	ax, di	;@41CAD
	pop	di	;@41CAF
	pop	si	;@41CB0
	pop	bp	;@41CB1
	retf	2	;@41CB2
COPY_TYPE_RECORD_O101:	push	bp	;@41CB5
	mov	bp, sp	;@41CB6
	push	si	;@41CB8
	push	di	;@41CB9
	mov	si, word ptr [bp+6]	;@41CBA
	push	ds	;@41CBD
	mov	ax, 65B6h	;@41CBE
	push	ax	;@41CC1
	mov	es, word ptr ds:[65B6h]	;@41CC2
	mov	bx, word ptr es:[si]	;@41CC6
	mov	al, byte ptr [bx+14D6h]	;@41CC9
	cbw	;@41CCD
	push	ax	;@41CCE
	call	far ptr PM_0BF8F	;@41CCF
	mov	di, ax	;@41CD4
	push	word ptr ds:[65B6h]	;@41CD6
	push	di	;@41CDA
	push	word ptr ds:[65B6h]	;@41CDB
	push	si	;@41CDF
	mov	es, word ptr ds:[65B6h]	;@41CE0
	mov	bx, word ptr es:[si]	;@41CE4
	mov	al, byte ptr [bx+14D6h]	;@41CE7
	cbw	;@41CEB
	push	ax	;@41CEC
	call	far ptr PM_0AAA3	;@41CED
	mov	ax, di	;@41CF2
	pop	di	;@41CF4
	pop	si	;@41CF5
	pop	bp	;@41CF6
	retf	2	;@41CF7
FIND_EQUIVALENT_TYPE_O101:	push	bp	;@41CFA
	mov	bp, sp	;@41CFB
	push	si	;@41CFD
	push	di	;@41CFE
	mov	ax, word ptr [bp+6]	;@41CFF
	or	ax, ax	;@41D02
	je	@@1	;@41D04
	mov	es, word ptr ds:[65B6h]	;@41D06
	mov	di, ax	;@41D0A
	mov	bl, byte ptr es:[di]	;@41D0C
	mov	bh, 0	;@41D0F
	test	byte ptr [bx+9EAh], 14h	;@41D11
	je	@@1	;@41D16
	and	word ptr es:[di+0Dh], 0FF7Fh	;@41D18
	cmp	word ptr ds:[60DCh], 0	;@41D1E
	je	@@2	;@41D23
@@1:	jmp	@@8	;@41D25
@@2:	push	ds	;@41D28
	mov	ds, word ptr ds:[65B6h]	;@41D29
	mov	ah, 0	;@41D2D
	mov	cl, bl	;@41D2F
	mov	ch, byte ptr [di+2]	;@41D31
	mov	dx, word ptr [di+7]	;@41D34
	mov	si, 0Fh	;@41D37
@@3:	mov	bl, byte ptr [si]	;@41D3A
	cmp	bl, cl	;@41D3C
	jne	@@4	;@41D3E
	cmp	dx, word ptr [si+7]	;@41D40
	je	@@7	;@41D43
@@4:	mov	al, byte ptr ss:[bx+14D6h]	;@41D45
	add	si, ax	;@41D4A
	cmp	si, word ptr ss:[65BAh]	;@41D4C
	jb	@@3	;@41D51
@@5:	pop	ds	;@41D53
	mov	ax, word ptr [bp+6]	;@41D54
	jmp	short @@8	;@41D57
@@6:	mov	ah, 0	;@41D59
	jmp	@@4	;@41D5B
@@7:	mov	al, byte ptr [si+0Dh]	;@41D5D
	cmp	al, byte ptr [di+0Dh]	;@41D60
	jne	@@4	;@41D63
	cmp	ch, byte ptr [si+2]	;@41D65
	jne	@@4	;@41D68
	mov	ax, word ptr [si+3]	;@41D6A
	cmp	ax, word ptr [di+3]	;@41D6D
	jne	@@6	;@41D70
	mov	ax, word ptr [di+7]	;@41D72
	cmp	ax, word ptr [si+7]	;@41D75
	jne	@@6	;@41D78
	cmp	si, di	;@41D7A
	je	@@5	;@41D7C
	or	word ptr [di+0Dh], 80h	;@41D7E
	pop	ds	;@41D83
	mov	ax, word ptr ds:[14F0h]	;@41D84
	mov	word ptr es:[di+3], ax	;@41D87
	mov	word ptr ds:[14F0h], di	;@41D8B
	mov	ax, si	;@41D8F
@@8:	pop	di	;@41D91
	pop	si	;@41D92
	pop	bp	;@41D93
	retf	2	;@41D94
INTERN_QUALIFIED_TYPE_O101:	push	bp	;@41D97
	mov	bp, sp	;@41D98
	sub	sp, 6	;@41D9A
	push	si	;@41D9D
	push	di	;@41D9E
	mov	si, word ptr ds:[65B6h]	;@41D9F
	mov	di, word ptr [bp+8]	;@41DA3
	mov	es, si	;@41DA6
	mov	ax, word ptr es:[di]	;@41DA8
	mov	word ptr [bp-4], ax	;@41DAB
	mov	al, byte ptr es:[di+2]	;@41DAE
	mov	ah, 0	;@41DB2
	and	ax, 0FFFCh	;@41DB4
	or	word ptr [bp+6], ax	;@41DB7
	mov	word ptr [bp-2], 0Fh	;@41DBA
	jmp	@@8	;@41DBF
@@1:	mov	ax, word ptr [bp-2]	;@41DC2
	mov	cx, ax	;@41DC5
	mov	es, si	;@41DC7
	mov	bx, cx	;@41DC9
	mov	ax, word ptr es:[bx]	;@41DCB
	mov	word ptr [bp-6], ax	;@41DCE
	cmp	ax, word ptr [bp-4]	;@41DD1
	je	@@2	;@41DD4
	jmp	@@7	;@41DD6
@@2:	mov	al, byte ptr es:[bx+2]	;@41DD9
	mov	ah, 0	;@41DDD
	cmp	ax, word ptr [bp+6]	;@41DDF
	je	@@3	;@41DE2
	jmp	@@7	;@41DE4
@@3:	mov	ax, word ptr es:[bx+3]	;@41DE7
	cmp	ax, word ptr es:[di+3]	;@41DEB
	je	@@4	;@41DEF
	jmp	@@7	;@41DF1
@@4:	mov	bx, word ptr [bp-4]	;@41DF4
	sub	bx, 11h	;@41DF7
	cmp	bx, 4	;@41DFA
	ja	@@6	;@41DFD
	shl	bx, 1	;@41DFF
	jmp	word ptr cs:[bx+254h]	;@41E01
	mov	bx, cx	;@41E06
	mov	es, si	;@41E08
	mov	ax, word ptr es:[bx+5]	;@41E0A
	cmp	ax, word ptr es:[di+5]	;@41E0E
	je	@@5	;@41E12
	jmp	@@7	;@41E14
@@5:	mov	ax, word ptr [bp-2]	;@41E17
	jmp	@@10	;@41E1A
	mov	bx, cx	;@41E1D
	mov	es, si	;@41E1F
	mov	ax, word ptr es:[bx+7]	;@41E21
	cmp	ax, word ptr es:[di+7]	;@41E25
	jne	@@7	;@41E29
	mov	ax, word ptr es:[bx+9]	;@41E2B
	cmp	ax, word ptr es:[di+9]	;@41E2F
	jne	@@7	;@41E33
	jmp	@@5	;@41E35
	mov	bx, cx	;@41E37
	mov	es, si	;@41E39
	mov	ax, word ptr es:[bx+5]	;@41E3B
	cmp	ax, word ptr es:[di+5]	;@41E3F
	jne	@@7	;@41E43
	jmp	@@5	;@41E45
	mov	bx, cx	;@41E47
	mov	es, si	;@41E49
	mov	ax, word ptr es:[bx+7]	;@41E4B
	cmp	ax, word ptr es:[di+7]	;@41E4F
	jne	@@7	;@41E53
	mov	ax, word ptr es:[bx+0Bh]	;@41E55
	mov	dx, word ptr es:[bx+9]	;@41E59
	cmp	ax, word ptr es:[di+0Bh]	;@41E5D
	jne	@@7	;@41E61
	cmp	dx, word ptr es:[di+9]	;@41E63
	jne	@@7	;@41E67
	jmp	@@5	;@41E69
@@6:	mov	bx, cx	;@41E6B
	mov	es, si	;@41E6D
	mov	ax, word ptr es:[bx+7]	;@41E6F
	cmp	ax, word ptr es:[di+7]	;@41E73
	jne	@@7	;@41E77
	mov	al, byte ptr es:[bx+0Dh]	;@41E79
	cmp	al, byte ptr es:[di+0Dh]	;@41E7D
	jne	@@7	;@41E81
	mov	ax, word ptr es:[bx+9]	;@41E83
	cmp	ax, word ptr es:[di+9]	;@41E87
	jne	@@7	;@41E8B
	mov	ax, word ptr es:[bx+0Bh]	;@41E8D
	cmp	ax, word ptr es:[di+0Bh]	;@41E91
	jne	@@7	;@41E95
	jmp	@@5	;@41E97
@@7:	mov	bx, word ptr [bp-6]	;@41E9A
	mov	al, byte ptr [bx+14D6h]	;@41E9D
	cbw	;@41EA1
	add	word ptr [bp-2], ax	;@41EA2
@@8:	mov	ax, word ptr [bp-2]	;@41EA5
	cmp	ax, word ptr ds:[65BAh]	;@41EA8
	jae	@@9	;@41EAC
	jmp	@@1	;@41EAE
@@9:	push	word ptr [bp+8]	;@41EB1
	push	cs	;@41EB4
	call	COPY_TYPE_RECORD_O101	;@41EB5
	mov	word ptr [bp+8], ax	;@41EB8
	mov	bx, word ptr [bp+8]	;@41EBB
	mov	es, word ptr ds:[65B6h]	;@41EBE
	mov	al, byte ptr [bp+6]	;@41EC2
	mov	byte ptr es:[bx+2], al	;@41EC5
	mov	ax, word ptr [bp+8]	;@41EC9
@@10:	pop	di	;@41ECC
	pop	si	;@41ECD
	mov	sp, bp	;@41ECE
	pop	bp	;@41ED0
	retf	4	;@41ED1
	db	0C7h, 1, 9Dh, 1, 86h, 1, 86h, 1, 0B7h, 1	;@41ED4
TOKEN_FROM_NAME_O101:	push	bp	;@41EDE
	mov	bp, sp	;@41EDF
	sub	sp, 4	;@41EE1
	push	si	;@41EE4
	mov	si, word ptr [bp+6]	;@41EE5
	mov	word ptr ds:[0A00h], si	;@41EE8
	mov	ax, word ptr ds:[0BBAh]	;@41EEC
	mov	dx, word ptr ds:[0BB8h]	;@41EEF
	mov	word ptr [bp-2], ax	;@41EF3
	mov	word ptr [bp-4], dx	;@41EF6
	jmp	short @@2	;@41EF9
@@1:	sub	word ptr [bp-4], 4	;@41EFB
@@2:	les	bx, dword ptr [bp-4]	;@41EFF
	cmp	word ptr es:[bx], si	;@41F02
	jne	@@1	;@41F05
	mov	ax, word ptr es:[bx+2]	;@41F07
	pop	si	;@41F0B
	mov	sp, bp	;@41F0C
	pop	bp	;@41F0E
	retf	2	;@41F0F
ALLOC_TYPE_RECORD:	inc	bp	;@41F12
	push	bp	;@41F13
	mov	bp, sp	;@41F14
	push	si	;@41F16
	push	di	;@41F17
	mov	si, word ptr [bp+4]	;@41F18
	cmp	word ptr ds:[60DCh], 0	;@41F1B
	jne	@@1	;@41F20
	test	byte ptr [si+9EAh], 14h	;@41F22
	je	@@1	;@41F27
	cmp	word ptr ds:[14F0h], 0	;@41F29
	je	@@1	;@41F2E
	mov	di, word ptr ds:[14F0h]	;@41F30
	mov	es, word ptr ds:[65B6h]	;@41F34
	mov	ax, word ptr es:[di+3]	;@41F38
	mov	word ptr ds:[14F0h], ax	;@41F3C
	jmp	short @@2	;@41F3F
@@1:	push	ds	;@41F41
	mov	ax, 65B6h	;@41F42
	push	ax	;@41F45
	mov	al, byte ptr [si+14D6h]	;@41F46
	cbw	;@41F4A
	push	ax	;@41F4B
	call	far ptr PM_0BF8F	;@41F4C
	mov	di, ax	;@41F51
@@2:	push	word ptr ds:[65B6h]	;@41F53
	push	di	;@41F57
	xor	ax, ax	;@41F58
	push	ax	;@41F5A
	mov	al, byte ptr [si+14D6h]	;@41F5B
	cbw	;@41F5F
	push	ax	;@41F60
	call	far ptr PM_0AA35	;@41F61
	mov	es, word ptr ds:[65B6h]	;@41F66
	mov	word ptr es:[di], si	;@41F6A
	mov	ax, di	;@41F6D
	pop	di	;@41F6F
	pop	si	;@41F70
	pop	bp	;@41F71
	dec	bp	;@41F72
	ret	2	;@41F73
ALLOC_ENUM_LINK:	inc	bp	;@41F76
	push	bp	;@41F77
	mov	bp, sp	;@41F78
	push	si	;@41F7A
	push	ds	;@41F7B
	mov	ax, 615Ah	;@41F7C
	push	ax	;@41F7F
	mov	ax, 8	;@41F80
	push	ax	;@41F83
	call	far ptr PM_0BF8F	;@41F84
	mov	si, ax	;@41F89
	push	word ptr ds:[615Ah]	;@41F8B
	push	si	;@41F8F
	xor	ax, ax	;@41F90
	push	ax	;@41F92
	mov	ax, 8	;@41F93
	push	ax	;@41F96
	call	far ptr PM_0AA35	;@41F97
	mov	ax, si	;@41F9C
	pop	si	;@41F9E
	pop	bp	;@41F9F
	dec	bp	;@41FA0
	ret	;@41FA1
ALLOC_STRUCT_LINK:	inc	bp	;@41FA2
	push	bp	;@41FA3
	mov	bp, sp	;@41FA4
	push	si	;@41FA6
	push	di	;@41FA7
	cmp	byte ptr ds:[64BCh], 0	;@41FA8
	je	@@1	;@41FAD
	mov	ax, 1Ch	;@41FAF
	jmp	short @@2	;@41FB2
@@1:	mov	ax, 8	;@41FB4
@@2:	mov	si, ax	;@41FB7
	push	ds	;@41FB9
	mov	ax, 615Ah	;@41FBA
	push	ax	;@41FBD
	push	si	;@41FBE
	call	far ptr PM_0BF8F	;@41FBF
	mov	di, ax	;@41FC4
	push	word ptr ds:[615Ah]	;@41FC6
	push	di	;@41FCA
	xor	ax, ax	;@41FCB
	push	ax	;@41FCD
	push	si	;@41FCE
	call	far ptr PM_0AA35	;@41FCF
	mov	ax, di	;@41FD4
	pop	di	;@41FD6
	pop	si	;@41FD7
	pop	bp	;@41FD8
	dec	bp	;@41FD9
	ret	;@41FDA
CREATE_TYPE_O101:	push	bp	;@41FDB
	mov	bp, sp	;@41FDC
	push	si	;@41FDE
	push	di	;@41FDF
	mov	di, word ptr [bp+6]	;@41FE0
	push	di	;@41FE3
	call	ALLOC_TYPE_RECORD	;@41FE4
	mov	si, ax	;@41FE7
	mov	es, word ptr ds:[65B6h]	;@41FE9
	mov	word ptr es:[si], di	;@41FED
	cmp	di, 15h	;@41FF0
	jne	@@1	;@41FF3
	call	ALLOC_ENUM_LINK	;@41FF5
	jmp	short @@3	;@41FF8
@@1:	cmp	di, 13h	;@41FFA
	je	@@2	;@41FFD
	cmp	di, 14h	;@41FFF
	jne	@@4	;@42002
@@2:	call	ALLOC_STRUCT_LINK	;@42004
@@3:	mov	es, word ptr ds:[65B6h]	;@42007
	mov	word ptr es:[si+5], ax	;@4200B
@@4:	mov	ax, si	;@4200F
	pop	di	;@42011
	pop	si	;@42012
	pop	bp	;@42013
	retf	2	;@42014
GET_TYPE_DEBUG_ID_O101:	push	bp	;@42017
	mov	bp, sp	;@42018
	push	si	;@4201A
	mov	si, word ptr [bp+6]	;@4201B
	mov	es, word ptr ds:[65B6h]	;@4201E
	mov	bx, word ptr es:[si]	;@42022
	sub	bx, 0Dh	;@42025
	cmp	bx, 8	;@42028
	ja	@@2	;@4202B
	shl	bx, 1	;@4202D
	jmp	word ptr cs:[bx+3DAh]	;@4202F
	jmp	short @@2	;@42034
	jmp	short @@2	;@42036
	jmp	short @@2	;@42038
@@1:	mov	es, word ptr ds:[65B6h]	;@4203A
	mov	bx, word ptr es:[si+5]	;@4203E
	mov	es, word ptr ds:[615Ah]	;@42042
	mov	ax, word ptr es:[bx]	;@42046
	jmp	short @@3	;@42049
	jmp	@@1	;@4204B
@@2:	mov	es, word ptr ds:[65B6h]	;@4204D
	mov	ax, word ptr es:[si+5]	;@42051
@@3:	pop	si	;@42055
	pop	bp	;@42056
	retf	2	;@42057
	db	0B4h, 3, 0B4h, 3, 0CDh, 3, 0B4h, 3, 0B6h, 3, 0B8h, 3, 0BAh, 3	;@4205A
	db	0BAh, 3, 0CBh, 3
SET_TYPE_DEBUG_ID_O101:	push	bp	;@4206C
	mov	bp, sp	;@4206D
	push	si	;@4206F
	push	di	;@42070
	mov	si, word ptr [bp+8]	;@42071
	mov	di, word ptr [bp+6]	;@42074
	mov	es, word ptr ds:[65B6h]	;@42077
	mov	bx, word ptr es:[si]	;@4207B
	sub	bx, 0Dh	;@4207E
	cmp	bx, 8	;@42081
	ja	@@2	;@42084
	shl	bx, 1	;@42086
	jmp	word ptr cs:[bx+434h]	;@42088
	jmp	short @@2	;@4208D
	jmp	short @@2	;@4208F
	jmp	short @@2	;@42091
@@1:	mov	es, word ptr ds:[65B6h]	;@42093
	mov	bx, word ptr es:[si+5]	;@42097
	mov	es, word ptr ds:[615Ah]	;@4209B
	mov	word ptr es:[bx], di	;@4209F
	jmp	short @@3	;@420A2
	jmp	@@1	;@420A4
@@2:	mov	es, word ptr ds:[65B6h]	;@420A6
	mov	word ptr es:[si+5], di	;@420AA
@@3:	pop	di	;@420AE
	pop	si	;@420AF
	pop	bp	;@420B0
	retf	4	;@420B1
	db	0Dh, 4, 0Dh, 4, 26h, 4, 0Dh, 4, 0Fh, 4, 11h, 4, 13h, 4, 13h, 4	;@420B4
	db	24h, 4
ALLOC_SYMBOL_ENTRY_O101:	push	bp	;@420C6
	mov	bp, sp	;@420C7
	push	si	;@420C9
	push	di	;@420CA
	mov	di, word ptr [bp+6]	;@420CB
	push	ds	;@420CE
	mov	ax, 662Ch	;@420CF
	push	ax	;@420D2
	mov	bx, di	;@420D3
	shl	bx, 1	;@420D5
	mov	al, byte ptr ds:[64BCh]	;@420D7
	mov	ah, 0	;@420DA
	add	bx, ax	;@420DC
	mov	al, byte ptr [bx+14F2h]	;@420DE
	cbw	;@420E2
	push	ax	;@420E3
	call	far ptr PM_0BF8F	;@420E4
	mov	si, ax	;@420E9
	push	word ptr ds:[662Ch]	;@420EB
	push	si	;@420EF
	xor	ax, ax	;@420F0
	push	ax	;@420F2
	mov	bx, di	;@420F3
	shl	bx, 1	;@420F5
	mov	al, byte ptr ds:[64BCh]	;@420F7
	mov	ah, 0	;@420FA
	add	bx, ax	;@420FC
	mov	al, byte ptr [bx+14F2h]	;@420FE
	cbw	;@42102
	push	ax	;@42103
	call	far ptr PM_0AA35	;@42104
	mov	es, word ptr ds:[662Ch]	;@42109
	mov	ax, word ptr [bp+8]	;@4210D
	mov	word ptr es:[si+2], ax	;@42110
	mov	ax, si	;@42114
	pop	di	;@42116
	pop	si	;@42117
	pop	bp	;@42118
	retf	4	;@42119
BCC_TYPE_CREATE_O101:	push	bp	;@4211C
	mov	bp, sp	;@4211D
	dec	sp	;@4211F
	dec	sp	;@42120
	push	si	;@42121
	push	di	;@42122
	mov	di, word ptr [bp+8]	;@42123
	push	di	;@42126
	push	word ptr [bp+6]	;@42127
	push	cs	;@4212A
	call	ALLOC_SYMBOL_ENTRY_O101	;@4212B
	mov	si, ax	;@4212E
	mov	bx, word ptr ds:[65B4h]	;@42130
	mov	es, word ptr ds:[7A46h]	;@42134
	mov	ax, word ptr es:[bx+4]	;@42138
	mov	word ptr [bp-2], ax	;@4213C
	or	di, di	;@4213F
	je	@@1	;@42141
	push	di	;@42143
	push	word ptr [bp-2]	;@42144
	nop	;@42147
	push	cs	;@42148
	call	FIND_NAME_IN_LIST_O101	;@42149
	or	ax, ax	;@4214C
	je	@@1	;@4214E
	mov	ax, 0ADh	;@42150
	push	ax	;@42153
	push	di	;@42154
	call	far ptr PM_0AECF	;@42155
@@1:	mov	ax, word ptr [bp-2]	;@4215A
	cmp	ax, word ptr ds:[65F8h]	;@4215D
	jne	@@2	;@42161
	mov	es, word ptr ds:[662Ch]	;@42163
	mov	bx, word ptr es:[si+2]	;@42167
	mov	es, word ptr ds:[7A4Eh]	;@4216B
	mov	ax, word ptr es:[bx]	;@4216F
	mov	es, word ptr ds:[662Ch]	;@42172
	mov	word ptr es:[si], ax	;@42176
	mov	bx, word ptr es:[si+2]	;@42179
	mov	es, word ptr ds:[7A4Eh]	;@4217D
	mov	word ptr es:[bx], si	;@42181
	mov	es, word ptr ds:[662Ch]	;@42184
	mov	al, byte ptr es:[si+7]	;@42188
	and	al, 0F8h	;@4218C
	or	al, 1	;@4218E
	mov	byte ptr es:[si+7], al	;@42190
	jmp	short @@3	;@42194
@@2:	mov	es, word ptr ds:[662Ch]	;@42196
	mov	ax, word ptr [bp-2]	;@4219A
	mov	word ptr es:[si], ax	;@4219D
	mov	bx, word ptr ds:[65B4h]	;@421A0
	mov	es, word ptr ds:[7A46h]	;@421A4
	mov	word ptr es:[bx+4], si	;@421A8
@@3:	mov	ax, si	;@421AC
	pop	di	;@421AE
	pop	si	;@421AF
	mov	sp, bp	;@421B0
	pop	bp	;@421B2
	retf	4	;@421B3
DECLARE_TAG_O101:	push	bp	;@421B6
	mov	bp, sp	;@421B7
	dec	sp	;@421B9
	dec	sp	;@421BA
	push	si	;@421BB
	push	di	;@421BC
	mov	di, word ptr [bp+6]	;@421BD
	push	di	;@421C0
	mov	ax, 1	;@421C1
	push	ax	;@421C4
	push	cs	;@421C5
	call	ALLOC_SYMBOL_ENTRY_O101	;@421C6
	mov	si, ax	;@421C9
	mov	bx, word ptr ds:[65B4h]	;@421CB
	mov	es, word ptr ds:[7A46h]	;@421CF
	mov	ax, word ptr es:[bx+6]	;@421D3
	mov	word ptr [bp-2], ax	;@421D7
	push	di	;@421DA
	push	word ptr [bp-2]	;@421DB
	nop	;@421DE
	push	cs	;@421DF
	call	FIND_NAME_IN_LIST_O101	;@421E0
	or	ax, ax	;@421E3
	je	@@1	;@421E5
	mov	ax, 0ADh	;@421E7
	push	ax	;@421EA
	push	di	;@421EB
	call	far ptr PM_0AECF	;@421EC
@@1:	mov	ax, word ptr [bp-2]	;@421F1
	cmp	ax, word ptr ds:[60E2h]	;@421F4
	jne	@@2	;@421F8
	mov	es, word ptr ds:[662Ch]	;@421FA
	mov	bx, word ptr es:[si+2]	;@421FE
	mov	es, word ptr ds:[7A4Eh]	;@42202
	mov	ax, word ptr es:[bx]	;@42206
	mov	es, word ptr ds:[662Ch]	;@42209
	mov	word ptr es:[si], ax	;@4220D
	mov	bx, word ptr es:[si+2]	;@42210
	mov	es, word ptr ds:[7A4Eh]	;@42214
	mov	word ptr es:[bx], si	;@42218
	mov	es, word ptr ds:[662Ch]	;@4221B
	mov	al, byte ptr es:[si+7]	;@4221F
	and	al, 0F8h	;@42223
	or	al, 2	;@42225
	mov	byte ptr es:[si+7], al	;@42227
	jmp	short @@3	;@4222B
@@2:	mov	es, word ptr ds:[662Ch]	;@4222D
	mov	ax, word ptr [bp-2]	;@42231
	mov	word ptr es:[si], ax	;@42234
	mov	bx, word ptr ds:[65B4h]	;@42237
	mov	es, word ptr ds:[7A46h]	;@4223B
	mov	word ptr es:[bx+6], si	;@4223F
@@3:	mov	ax, si	;@42243
	pop	di	;@42245
	pop	si	;@42246
	mov	sp, bp	;@42247
	pop	bp	;@42249
	retf	2	;@4224A
DECLARE_MEMBER_ALIAS_O101:	push	bp	;@4224D
	mov	bp, sp	;@4224E
	push	si	;@42250
	push	di	;@42251
	mov	di, word ptr [bp+8]	;@42252
	mov	es, word ptr ds:[7AC0h]	;@42255
	push	word ptr es:[di+2]	;@42259
	mov	ax, 8	;@4225D
	push	ax	;@42260
	push	cs	;@42261
	call	BCC_TYPE_CREATE_O101	;@42262
	mov	si, ax	;@42265
	mov	es, word ptr ds:[662Ch]	;@42267
	mov	al, byte ptr es:[si+7]	;@4226B
	and	al, 7	;@4226F
	or	al, 70h	;@42271
	mov	byte ptr es:[si+7], al	;@42273
	mov	es, word ptr ds:[7AC0h]	;@42277
	mov	ax, word ptr es:[di+8]	;@4227B
	mov	es, word ptr ds:[662Ch]	;@4227F
	mov	word ptr es:[si+4], ax	;@42283
	mov	word ptr es:[si+8], di	;@42287
	mov	ax, word ptr [bp+6]	;@4228B
	mov	word ptr es:[si+0Ah], ax	;@4228E
	pop	di	;@42292
	pop	si	;@42293
	pop	bp	;@42294
	retf	4	;@42295
C0FIND_O101:	push	bp	;@42298
	mov	bp, sp	;@42299
	push	si	;@4229B
	push	di	;@4229C
	mov	di, word ptr [bp+8]	;@4229D
	mov	dx, word ptr [bp+6]	;@422A0
	mov	es, word ptr ds:[7A4Eh]	;@422A3
	mov	si, word ptr es:[di]	;@422A7
	mov	es, word ptr ds:[662Ch]	;@422AA
	mov	al, byte ptr es:[si+7]	;@422AE
	mov	ah, 0	;@422B2
	and	ax, 7	;@422B4
	cmp	ax, dx	;@422B7
	jne	@@1	;@422B9
	jmp	short @@3	;@422BB
@@1:	mov	es, word ptr ds:[662Ch]	;@422BD
	mov	si, word ptr es:[si]	;@422C1
	mov	al, byte ptr es:[si+7]	;@422C4
	mov	ah, 0	;@422C8
	and	ax, 7	;@422CA
	cmp	ax, dx	;@422CD
	jne	@@2	;@422CF
	jmp	short @@3	;@422D1
@@2:	mov	es, word ptr ds:[662Ch]	;@422D3
	mov	si, word ptr es:[si]	;@422D7
@@3:	mov	ax, si	;@422DA
	pop	di	;@422DC
	pop	si	;@422DD
	pop	bp	;@422DE
	retf	4	;@422DF
FIND_NAME_IN_LIST_O101:	push	bp	;@422E2
	mov	bp, sp	;@422E3
	push	si	;@422E5
	push	di	;@422E6
	mov	di, word ptr [bp+8]	;@422E7
	mov	si, word ptr [bp+6]	;@422EA
	cmp	si, word ptr ds:[65F8h]	;@422ED
	jne	@@2	;@422F1
	push	di	;@422F3
	mov	ax, 1	;@422F4
@@1:	push	ax	;@422F7
	push	cs	;@422F8
	call	C0FIND_O101	;@422F9
	jmp	short @@6	;@422FC
@@2:	cmp	si, word ptr ds:[60E2h]	;@422FE
	jne	@@3	;@42302
	push	di	;@42304
	mov	ax, 2	;@42305
	jmp	@@1	;@42308
@@3:	mov	es, word ptr ds:[662Ch]	;@4230A
	mov	word ptr es:[2], di	;@4230E
	jmp	short @@5	;@42313
@@4:	mov	es, word ptr ds:[662Ch]	;@42315
	mov	si, word ptr es:[si]	;@42319
@@5:	mov	es, word ptr ds:[662Ch]	;@4231C
	cmp	word ptr es:[si+2], di	;@42320
	jne	@@4	;@42324
	mov	ax, si	;@42326
@@6:	pop	di	;@42328
	pop	si	;@42329
	pop	bp	;@4232A
	retf	4	;@4232B
FIND_SYMBOL_IN_SCOPES_O101:	push	bp	;@4232E
	mov	bp, sp	;@4232F
	push	si	;@42331
	push	di	;@42332
	xor	di, di	;@42333
	mov	si, word ptr ds:[65B4h]	;@42335
	jmp	short @@4	;@42339
@@1:	push	word ptr [bp+6]	;@4233B
	mov	es, word ptr ds:[7A46h]	;@4233E
	push	word ptr es:[si+4]	;@42342
	push	cs	;@42346
	call	FIND_NAME_IN_LIST_O101	;@42347
	mov	di, ax	;@4234A
	cmp	byte ptr ds:[64BCh], 0	;@4234C
	je	@@2	;@42351
	or	di, di	;@42353
	jne	@@2	;@42355
	push	word ptr [bp+6]	;@42357
	mov	es, word ptr ds:[7A46h]	;@4235A
	push	word ptr es:[si+6]	;@4235E
	push	cs	;@42362
	call	FIND_NAME_IN_LIST_O101	;@42363
	mov	di, ax	;@42366
@@2:	or	di, di	;@42368
	jne	@@5	;@4236A
	cmp	byte ptr ds:[64BCh], 0	;@4236C
	je	@@3	;@42371
	mov	es, word ptr ds:[7A46h]	;@42373
	cmp	byte ptr es:[si+14h], 0	;@42377
	jne	@@5	;@4237C
@@3:	mov	es, word ptr ds:[7A46h]	;@4237E
	mov	si, word ptr es:[si]	;@42382
@@4:	cmp	si, word ptr ds:[65DCh]	;@42385
	jne	@@1	;@42389
@@5:	mov	ax, di	;@4238B
	pop	di	;@4238D
	pop	si	;@4238E
	pop	bp	;@4238F
	retf	2	;@42390
LOOKUP_NAME_O101:	push	bp	;@42393
	mov	bp, sp	;@42394
	push	si	;@42396
	push	di	;@42397
	mov	di, word ptr [bp+6]	;@42398
	push	di	;@4239B
	push	cs	;@4239C
	call	FIND_SYMBOL_IN_SCOPES_O101	;@4239D
	mov	si, ax	;@423A0
	or	si, si	;@423A2
	jne	@@1	;@423A4
	push	di	;@423A6
	push	word ptr ds:[65F8h]	;@423A7
	push	cs	;@423AB
	call	FIND_NAME_IN_LIST_O101	;@423AC
	mov	si, ax	;@423AF
@@1:	cmp	byte ptr ds:[64BCh], 0	;@423B1
	je	@@2	;@423B6
	or	si, si	;@423B8
	jne	@@2	;@423BA
	push	di	;@423BC
	push	word ptr ds:[60E2h]	;@423BD
	push	cs	;@423C1
	call	FIND_NAME_IN_LIST_O101	;@423C2
	mov	si, ax	;@423C5
@@2:	mov	ax, si	;@423C7
	pop	di	;@423C9
	pop	si	;@423CA
	pop	bp	;@423CB
	retf	2	;@423CC
C9_CLEAR_MEMBER_TABLES_O101:	push	bp	;@423CF
	mov	bp, sp	;@423D0
	sub	sp, 0Ch	;@423D2
	mov	word ptr [bp-2], ds	;@423D5
	mov	word ptr [bp-4], 68F6h	;@423D8
	mov	word ptr [bp-6], ds	;@423DD
	mov	word ptr [bp-8], 6936h	;@423E0
	mov	word ptr [bp-0Ah], ds	;@423E5
	mov	word ptr [bp-0Ch], 6976h	;@423E8
	jmp	short @@2	;@423ED
@@1:	les	bx, dword ptr [bp-0Ch]	;@423EF
	xor	ax, ax	;@423F2
	mov	word ptr es:[bx], ax	;@423F4
	les	bx, dword ptr [bp-8]	;@423F7
	mov	word ptr es:[bx], ax	;@423FA
	les	bx, dword ptr [bp-4]	;@423FD
	mov	word ptr es:[bx], ax	;@42400
	add	word ptr [bp-4], 2	;@42403
	add	word ptr [bp-8], 2	;@42407
	add	word ptr [bp-0Ch], 2	;@4240B
@@2:	cmp	word ptr [bp-4], 6936h	;@4240F
	jb	@@1	;@42414
	mov	sp, bp	;@42416
	pop	bp	;@42418
	retf	;@42419
CACHE_MEMBER_LOOKUP_O101:	push	bp	;@4241A
	mov	bp, sp	;@4241B
	dec	sp	;@4241D
	dec	sp	;@4241E
	push	si	;@4241F
	push	di	;@42420
	mov	si, word ptr [bp+0Ah]	;@42421
	mov	di, word ptr [bp+8]	;@42424
	mov	ax, si	;@42427
	xor	ax, di	;@42429
	mov	cl, 4	;@4242B
	shr	ax, cl	;@4242D
	mov	dx, si	;@4242F
	xor	dx, di	;@42431
	add	dx, ax	;@42433
	and	dx, 1Fh	;@42435
	mov	word ptr [bp-2], dx	;@42438
	mov	bx, word ptr [bp-2]	;@4243B
	shl	bx, 1	;@4243E
	mov	word ptr [bx+68F6h], di	;@42440
	mov	bx, word ptr [bp-2]	;@42444
	shl	bx, 1	;@42447
	mov	word ptr [bx+6936h], si	;@42449
	mov	bx, word ptr [bp-2]	;@4244D
	shl	bx, 1	;@42450
	mov	ax, word ptr [bp+6]	;@42452
	mov	word ptr [bx+6976h], ax	;@42455
	pop	di	;@42459
	pop	si	;@4245A
	mov	sp, bp	;@4245B
	pop	bp	;@4245D
	retf	6	;@4245E
FIND_MEMBER_BY_NAME_O101:	push	bp	;@42461
	mov	bp, sp	;@42462
	push	si	;@42464
	push	di	;@42465
	mov	ax, word ptr [bp+8]	;@42466
	mov	di, ax	;@42469
	mov	si, word ptr [bp+6]	;@4246B
	xor	ax, si	;@4246E
	mov	bx, ax	;@42470
	mov	cl, 4	;@42472
	shr	ax, cl	;@42474
	add	bx, ax	;@42476
	and	bx, 1Fh	;@42478
	shl	bx, 1	;@4247B
	cmp	di, word ptr [bx+6936h]	;@4247D
	jne	@@1	;@42481
	cmp	si, word ptr [bx+68F6h]	;@42483
	jne	@@1	;@42487
	mov	ax, word ptr [bx+6976h]	;@42489
	jmp	short @@4	;@4248D
@@1:	mov	word ptr [bx+6936h], di	;@4248F
	mov	word ptr [bx+68F6h], si	;@42493
	xchg	bx, si	;@42497
	mov	es, word ptr ds:[65B6h]	;@42499
	mov	bx, word ptr es:[bx+5]	;@4249D
	mov	es, word ptr ds:[615Ah]	;@424A1
	mov	bx, word ptr es:[bx+2]	;@424A5
	mov	es, word ptr ds:[7AC0h]	;@424A9
	mov	word ptr es:[2], di	;@424AD
	jmp	short @@3	;@424B2
@@2:	mov	bx, word ptr es:[bx]	;@424B4
@@3:	cmp	di, word ptr es:[bx+2]	;@424B7
	jne	@@2	;@424BB
	mov	ax, bx	;@424BD
	mov	word ptr [si+6976h], ax	;@424BF
@@4:	pop	di	;@424C3
	pop	si	;@424C4
	pop	bp	;@424C5
	retf	4	;@424C6
BCC_TYPE_PRIMARY_O101:	push	bp	;@424C9
	mov	bp, sp	;@424CA
	push	si	;@424CC
	push	di	;@424CD
	mov	di, word ptr ds:[65B4h]	;@424CE
	jmp	short @@3	;@424D2
@@1:	push	word ptr [bp+6]	;@424D4
	mov	es, word ptr ds:[7A46h]	;@424D7
	push	word ptr es:[di+6]	;@424DB
	push	cs	;@424DF
	call	FIND_NAME_IN_LIST_O101	;@424E0
	mov	si, ax	;@424E3
	or	si, si	;@424E5
	je	@@2	;@424E7
	jmp	short @@6	;@424E9
@@2:	mov	es, word ptr ds:[7A46h]	;@424EB
	mov	di, word ptr es:[di]	;@424EF
@@3:	cmp	di, word ptr ds:[65DCh]	;@424F2
	jne	@@1	;@424F6
	mov	es, word ptr ds:[662Ch]	;@424F8
	mov	al, byte ptr es:[7]	;@424FC
	and	al, 0F8h	;@42500
	or	al, 2	;@42502
	mov	byte ptr es:[7], al	;@42504
	mov	es, word ptr ds:[7A4Eh]	;@42508
	mov	bx, word ptr [bp+6]	;@4250C
	mov	si, word ptr es:[bx]	;@4250F
	jmp	short @@5	;@42512
@@4:	mov	es, word ptr ds:[662Ch]	;@42514
	mov	si, word ptr es:[si]	;@42518
@@5:	mov	es, word ptr ds:[662Ch]	;@4251B
	mov	al, byte ptr es:[si+7]	;@4251F
	mov	ah, 0	;@42523
	and	ax, 7	;@42525
	cmp	ax, 2	;@42528
	jne	@@4	;@4252B
@@6:	mov	ax, si	;@4252D
	pop	di	;@4252F
	pop	si	;@42530
	pop	bp	;@42531
	retf	2	;@42532
DECLARE_MEMBER_O101:	push	bp	;@42535
	mov	bp, sp	;@42536
	push	si	;@42538
	push	di	;@42539
	mov	di, word ptr [bp+8]	;@4253A
	push	di	;@4253D
	push	word ptr ds:[6504h]	;@4253E
	push	cs	;@42542
	call	FIND_MEMBER_BY_NAME_O101	;@42543
	mov	si, ax	;@42546
	or	si, si	;@42548
	je	@@1	;@4254A
	mov	es, word ptr ds:[7AC0h]	;@4254C
	mov	al, byte ptr es:[si+4]	;@42550
	mov	ah, 0	;@42554
	test	ax, 80h	;@42556
	jne	@@1	;@42559
	mov	ax, 0ADh	;@4255B
	push	ax	;@4255E
	push	di	;@4255F
	call	far ptr PM_0AECF	;@42560
@@1:	push	word ptr [bp+6]	;@42565
	push	cs	;@42568
	call	C9_ALLOC_MEMBER_O101	;@42569
	mov	si, ax	;@4256C
	mov	bx, word ptr ds:[6504h]	;@4256E
	mov	es, word ptr ds:[65B6h]	;@42572
	mov	bx, word ptr es:[bx+5]	;@42576
	mov	es, word ptr ds:[615Ah]	;@4257A
	mov	ax, word ptr es:[bx+2]	;@4257E
	mov	es, word ptr ds:[7AC0h]	;@42582
	mov	word ptr es:[si], ax	;@42586
	mov	bx, word ptr ds:[6504h]	;@42589
	mov	es, word ptr ds:[65B6h]	;@4258D
	mov	bx, word ptr es:[bx+5]	;@42591
	mov	es, word ptr ds:[615Ah]	;@42595
	mov	word ptr es:[bx+2], si	;@42599
	mov	es, word ptr ds:[7AC0h]	;@4259D
	mov	word ptr es:[si+2], di	;@425A1
	push	di	;@425A5
	push	word ptr ds:[6504h]	;@425A6
	push	si	;@425AA
	push	cs	;@425AB
	call	CACHE_MEMBER_LOOKUP_O101	;@425AC
	mov	es, word ptr ds:[7AC0h]	;@425AF
	mov	al, byte ptr es:[si+4]	;@425B3
	and	al, 0FCh	;@425B7
	mov	dl, byte ptr [bp+6]	;@425B9
	and	dl, 3	;@425BC
	or	al, dl	;@425BF
	mov	byte ptr es:[si+4], al	;@425C1
	mov	al, byte ptr es:[si+4]	;@425C5
	and	al, 0E3h	;@425C9
	mov	dl, byte ptr ds:[6510h]	;@425CB
	and	dl, 7	;@425CF
	shl	dl, 1	;@425D2
	shl	dl, 1	;@425D4
	or	al, dl	;@425D6
	mov	byte ptr es:[si+4], al	;@425D8
	mov	ax, si	;@425DC
	pop	di	;@425DE
	pop	si	;@425DF
	pop	bp	;@425E0
	retf	4	;@425E1
DECLARE_GLOBAL_SYMBOL_O101:	push	bp	;@425E4
	mov	bp, sp	;@425E5
	push	si	;@425E7
	push	word ptr [bp+0Eh]	;@425E8
	push	word ptr [bp+0Ch]	;@425EB
	xor	ax, ax	;@425EE
	push	ax	;@425F0
	call	far ptr PM_0B6F0	;@425F1
	push	ax	;@425F6
	mov	ax, 6	;@425F7
	push	ax	;@425FA
	push	cs	;@425FB
	call	ALLOC_SYMBOL_ENTRY_O101	;@425FC
	mov	si, ax	;@425FF
	mov	es, word ptr ds:[662Ch]	;@42601
	mov	al, byte ptr es:[si+7]	;@42605
	and	al, 0F8h	;@42609
	or	al, 1	;@4260B
	mov	byte ptr es:[si+7], al	;@4260D
	mov	al, byte ptr es:[si+7]	;@42611
	and	al, 7	;@42615
	or	al, 10h	;@42617
	mov	byte ptr es:[si+7], al	;@42619
	mov	bx, word ptr es:[si+2]	;@4261D
	mov	es, word ptr ds:[7A4Eh]	;@42621
	mov	ax, word ptr es:[bx]	;@42625
	mov	es, word ptr ds:[662Ch]	;@42628
	mov	word ptr es:[si], ax	;@4262C
	mov	bx, word ptr es:[si+2]	;@4262F
	mov	es, word ptr ds:[7A4Eh]	;@42633
	mov	word ptr es:[bx], si	;@42637
	mov	es, word ptr ds:[662Ch]	;@4263A
	mov	ax, word ptr [bp+0Ah]	;@4263E
	mov	word ptr es:[si+4], ax	;@42641
	mov	word ptr es:[si+8], 0	;@42645
	mov	ax, word ptr [bp+8]	;@4264B
	mov	word ptr es:[si+0Ah], ax	;@4264E
	cmp	byte ptr ds:[64BCh], 0	;@42652
	je	@@1	;@42657
	mov	ax, word ptr [bp+6]	;@42659
	mov	word ptr es:[si+0Fh], ax	;@4265C
	mov	word ptr es:[si+11h], 1	;@42660
	mov	al, byte ptr es:[si+0Ch]	;@42666
	and	al, 0FCh	;@4266A
	mov	byte ptr es:[si+0Ch], al	;@4266C
@@1:	mov	ax, si	;@42670
	pop	si	;@42672
	pop	bp	;@42673
	retf	0Ah	;@42674
ALLOC_SCOPE_O101:	push	bp	;@42677
	mov	bp, sp	;@42678
	push	si	;@4267A
	push	ds	;@4267B
	mov	ax, 7A46h	;@4267C
	push	ax	;@4267F
	mov	ax, 15h	;@42680
	push	ax	;@42683
	call	far ptr PM_0BF8F	;@42684
	mov	si, ax	;@42689
	mov	es, word ptr ds:[7A46h]	;@4268B
	mov	word ptr es:[si], 0	;@4268F
	mov	word ptr es:[si+4], 0	;@42694
	mov	word ptr es:[si+6], 0	;@4269A
	mov	ax, word ptr ds:[6630h]	;@426A0
	mov	word ptr es:[si+0Ah], ax	;@426A3
	mov	ax, word ptr ds:[65BAh]	;@426A7
	mov	word ptr es:[si+0Ch], ax	;@426AA
	mov	ax, word ptr ds:[6126h]	;@426AE
	mov	word ptr es:[si+2], ax	;@426B1
	mov	word ptr es:[si+8], 0	;@426B5
	mov	word ptr es:[si+0Eh], 0	;@426BB
	mov	ax, word ptr ds:[6128h]	;@426C1
	mov	word ptr es:[si+12h], ax	;@426C4
	mov	word ptr es:[si+10h], 0	;@426C8
	mov	byte ptr es:[si+14h], 0	;@426CE
	mov	ax, si	;@426D3
	pop	si	;@426D5
	pop	bp	;@426D6
	retf	;@426D7
PUSH_SCOPE_O101:	push	bp	;@426D8
	mov	bp, sp	;@426D9
	push	si	;@426DB
	push	cs	;@426DC
	call	ALLOC_SCOPE_O101	;@426DD
	mov	si, ax	;@426E0
	mov	bx, word ptr ds:[65B4h]	;@426E2
	mov	es, word ptr ds:[7A46h]	;@426E6
	mov	ax, word ptr es:[bx+10h]	;@426EA
	mov	word ptr es:[si+10h], ax	;@426EE
	mov	al, byte ptr [bp+6]	;@426F2
	mov	byte ptr es:[si+14h], al	;@426F5
	mov	ax, word ptr ds:[65B4h]	;@426F9
	mov	word ptr es:[si], ax	;@426FC
	mov	word ptr ds:[65B4h], si	;@426FF
	pop	si	;@42703
	pop	bp	;@42704
	retf	2	;@42705
POP_SCOPE_O101:	push	bp	;@42708
	mov	bp, sp	;@42709
	sub	sp, 0Ah	;@4270B
	push	si	;@4270E
	push	di	;@4270F
	mov	di, word ptr ds:[65B4h]	;@42710
	cmp	di, word ptr ds:[60FEh]	;@42714
	je	@@1	;@42718
	cmp	byte ptr ds:[64BCh], 0	;@4271A
	je	@@2	;@4271F
	mov	es, word ptr ds:[7A46h]	;@42721
	cmp	byte ptr es:[di+14h], 0	;@42725
	je	@@2	;@4272A
@@1:	mov	ax, 1	;@4272C
	jmp	short @@3	;@4272F
@@2:	xor	ax, ax	;@42731
@@3:	mov	byte ptr [bp-5], al	;@42733
	mov	al, byte ptr [bp+6]	;@42736
	mov	ah, 0	;@42739
	or	ax, ax	;@4273B
	je	@@4	;@4273D
	jmp	@@15	;@4273F
@@4:	mov	es, word ptr ds:[7A46h]	;@42742
	mov	si, word ptr es:[di+4]	;@42746
	jmp	@@14	;@4274A
@@5:	mov	es, word ptr ds:[662Ch]	;@4274D
	cmp	word ptr es:[si+2], 0	;@42751
	jne	@@6	;@42756
	jmp	@@13	;@42758
@@6:	mov	word ptr [bp-0Ah], 0	;@4275B
	mov	al, byte ptr es:[si+7]	;@42760
	mov	ah, 0	;@42764
	sar	ax, 1	;@42766
	sar	ax, 1	;@42768
	sar	ax, 1	;@4276A
	cmp	ax, 4	;@4276C
	je	@@8	;@4276F
	cmp	ax, 5	;@42771
	je	@@8	;@42774
	cmp	ax, 6	;@42776
	je	@@7	;@42779
	jmp	short @@12	;@4277B
@@7:	mov	es, word ptr ds:[662Ch]	;@4277D
	mov	al, byte ptr es:[si+6]	;@42781
	mov	ah, 0	;@42785
	test	ax, 4	;@42787
	jne	@@12	;@4278A
	mov	word ptr [bp-0Ah], 163h	;@4278C
	jmp	short @@12	;@42791
@@8:	mov	es, word ptr ds:[662Ch]	;@42793
	mov	al, byte ptr es:[si+6]	;@42797
	mov	ah, 0	;@4279B
	test	ax, 7	;@4279D
	jne	@@9	;@427A0
	mov	word ptr [bp-0Ah], 17Ch	;@427A2
	jmp	short @@12	;@427A7
@@9:	mov	es, word ptr ds:[662Ch]	;@427A9
	mov	al, byte ptr es:[si+6]	;@427AD
	mov	ah, 0	;@427B1
	test	ax, 4	;@427B3
	jne	@@12	;@427B6
	mov	bx, word ptr es:[si+4]	;@427B8
	mov	es, word ptr ds:[65B6h]	;@427BC
	mov	bx, word ptr es:[bx]	;@427C0
	test	byte ptr [bx+9EAh], 14h	;@427C3
	je	@@10	;@427C8
	mov	es, word ptr ds:[662Ch]	;@427CA
	mov	bx, word ptr es:[si+4]	;@427CE
	mov	es, word ptr ds:[65B6h]	;@427D2
	test	byte ptr es:[bx+2], 20h	;@427D6
	je	@@10	;@427DB
	mov	ax, 17Ch	;@427DD
	jmp	short @@11	;@427E0
@@10:	mov	ax, 173h	;@427E2
@@11:	mov	word ptr [bp-0Ah], ax	;@427E5
@@12:	cmp	word ptr [bp-0Ah], 0	;@427E8
	je	@@13	;@427EC
	push	word ptr [bp-0Ah]	;@427EE
	mov	es, word ptr ds:[662Ch]	;@427F1
	push	word ptr es:[si+2]	;@427F5
	call	far ptr PM_0AECA	;@427F9
	push	dx	;@427FE
	push	ax	;@427FF
	xor	ax, ax	;@42800
	xor	dx, dx	;@42802
	push	ax	;@42804
	push	dx	;@42805
	call	far ptr PM_0AEDE	;@42806
@@13:	mov	es, word ptr ds:[662Ch]	;@4280B
	mov	si, word ptr es:[si]	;@4280F
@@14:	or	si, si	;@42812
	je	@@15	;@42814
	jmp	@@5	;@42816
@@15:	mov	ax, word ptr ds:[6124h]	;@42819
	jmp	@@24	;@4281C
@@16:	cmp	byte ptr [bp-5], 0	;@4281F
	je	@@20	;@42823
	mov	al, byte ptr [bp+6]	;@42825
	mov	ah, 0	;@42828
	or	ax, ax	;@4282A
	jne	@@20	;@4282C
	cmp	byte ptr ds:[64BCh], 0	;@4282E
	jne	@@17	;@42833
	jmp	@@23	;@42835
@@17:	jmp	short @@19	;@42838
@@18:	mov	bx, word ptr [bp-4]	;@4283A
	mov	es, word ptr ds:[65CEh]	;@4283D
	mov	ax, word ptr es:[bx+0Bh]	;@42841
	mov	word ptr [bp-2], ax	;@42845
	mov	es, word ptr ds:[65C2h]	;@42848
	mov	bx, word ptr [bp-2]	;@4284C
	mov	ax, word ptr es:[bx]	;@4284F
	mov	bx, word ptr [bp-4]	;@42852
	mov	es, word ptr ds:[65CEh]	;@42855
	mov	word ptr es:[bx+0Bh], ax	;@42859
	push	word ptr [bp-2]	;@4285D
	call	far ptr PM_0AE82	;@42860
@@19:	mov	bx, word ptr [bp-4]	;@42865
	mov	es, word ptr ds:[65CEh]	;@42868
	cmp	word ptr es:[bx+0Bh], 0	;@4286C
	jne	@@18	;@42871
	jmp	short @@23	;@42873
@@20:	mov	bx, word ptr [bp-4]	;@42875
	mov	es, word ptr ds:[65CEh]	;@42878
	mov	ax, word ptr es:[bx+8]	;@4287C
	mov	es, word ptr ds:[7A46h]	;@42880
	cmp	ax, word ptr es:[di+12h]	;@42884
	jle	@@21	;@42888
	mov	es, word ptr ds:[65CEh]	;@4288A
	mov	ax, word ptr es:[bx+8]	;@4288E
	cmp	ax, word ptr ds:[6128h]	;@42892
	jle	@@22	;@42896
@@21:	mov	bx, word ptr [bp-4]	;@42898
	mov	es, word ptr ds:[65CEh]	;@4289B
	mov	ax, word ptr es:[bx+6]	;@4289F
	mov	es, word ptr ds:[7A46h]	;@428A3
	cmp	ax, word ptr es:[di+12h]	;@428A7
	jle	@@23	;@428AB
	mov	es, word ptr ds:[65CEh]	;@428AD
	mov	ax, word ptr es:[bx+6]	;@428B1
	cmp	ax, word ptr ds:[6128h]	;@428B5
	jg	@@23	;@428B9
@@22:	mov	es, word ptr ds:[7A46h]	;@428BB
	mov	ax, word ptr es:[di+12h]	;@428BF
	mov	bx, word ptr [bp-4]	;@428C3
	mov	es, word ptr ds:[65CEh]	;@428C6
	mov	word ptr es:[bx+8], ax	;@428CA
@@23:	mov	es, word ptr ds:[65CEh]	;@428CE
	mov	bx, word ptr [bp-4]	;@428D2
	mov	ax, word ptr es:[bx]	;@428D5
@@24:	mov	word ptr [bp-4], ax	;@428D8
	cmp	word ptr [bp-4], 0	;@428DB
	je	@@25	;@428DF
	jmp	@@16	;@428E1
@@25:	mov	es, word ptr ds:[7A46h]	;@428E4
	mov	ax, word ptr es:[di+12h]	;@428E8
	mov	word ptr ds:[6128h], ax	;@428EC
	mov	ax, word ptr es:[di]	;@428EF
	mov	word ptr ds:[65B4h], ax	;@428F2
	cmp	byte ptr [bp+6], 0	;@428F5
	je	@@26	;@428F9
	mov	ax, word ptr es:[di+10h]	;@428FB
	mov	bx, word ptr ds:[65B4h]	;@428FF
	mov	word ptr es:[bx+10h], ax	;@42903
	jmp	short @@30	;@42907
@@26:	mov	es, word ptr ds:[7A46h]	;@42909
	mov	si, word ptr es:[di+4]	;@4290D
	jmp	short @@29	;@42911
@@27:	mov	es, word ptr ds:[662Ch]	;@42913
	mov	ax, word ptr es:[si]	;@42917
	mov	word ptr [bp-8], ax	;@4291A
	mov	al, byte ptr es:[si+7]	;@4291D
	mov	ah, 0	;@42921
	sar	ax, 1	;@42923
	sar	ax, 1	;@42925
	sar	ax, 1	;@42927
	cmp	ax, 2	;@42929
	jne	@@28	;@4292C
	mov	al, byte ptr es:[si+7]	;@4292E
	and	al, 0F8h	;@42932
	mov	byte ptr es:[si+7], al	;@42934
	mov	bx, word ptr es:[si+2]	;@42938
	mov	es, word ptr ds:[7A4Eh]	;@4293C
	mov	ax, word ptr es:[bx]	;@42940
	mov	es, word ptr ds:[662Ch]	;@42943
	mov	word ptr es:[si], ax	;@42947
	mov	bx, word ptr es:[si+2]	;@4294A
	mov	es, word ptr ds:[7A4Eh]	;@4294E
	mov	word ptr es:[bx], si	;@42952
@@28:	mov	si, word ptr [bp-8]	;@42955
@@29:	or	si, si	;@42958
	jne	@@27	;@4295A
@@30:	cmp	byte ptr [bp-5], 0	;@4295C
	je	@@31	;@42960
	mov	al, byte ptr [bp+6]	;@42962
	mov	ah, 0	;@42965
	or	ax, ax	;@42967
	jne	@@31	;@42969
	mov	word ptr ds:[6632h], 0	;@4296B
	mov	es, word ptr ds:[7A46h]	;@42971
	mov	ax, word ptr es:[di+0Ah]	;@42975
	mov	word ptr ds:[6630h], ax	;@42979
	mov	word ptr ds:[65BCh], 0	;@4297C
	mov	ax, word ptr es:[di+0Ch]	;@42982
	mov	word ptr ds:[65BAh], ax	;@42986
@@31:	pop	di	;@42989
	pop	si	;@4298A
	mov	sp, bp	;@4298B
	pop	bp	;@4298D
	retf	2	;@4298E
ALLOC_LABEL_RECORD_O101:	push	bp	;@42991
	mov	bp, sp	;@42992
	push	si	;@42994
	push	ds	;@42995
	mov	ax, 65CEh	;@42996
	push	ax	;@42999
	mov	ax, 0Dh	;@4299A
	push	ax	;@4299D
	call	far ptr PM_0BF8F	;@4299E
	mov	si, ax	;@429A3
	push	word ptr ds:[65CEh]	;@429A5
	push	si	;@429A9
	xor	ax, ax	;@429AA
	push	ax	;@429AC
	mov	ax, 0Dh	;@429AD
	push	ax	;@429B0
	call	far ptr PM_0AA35	;@429B1
	mov	es, word ptr ds:[65CEh]	;@429B6
	mov	ax, word ptr ds:[6124h]	;@429BA
	mov	word ptr es:[si], ax	;@429BD
	mov	word ptr ds:[6124h], si	;@429C0
	mov	word ptr es:[si+8], 7FFFh	;@429C4
	mov	ax, si	;@429CA
	pop	si	;@429CC
	pop	bp	;@429CD
	retf	;@429CE
ALLOC_JUMP_RECORD_O101:	push	bp	;@429CF
	mov	bp, sp	;@429D0
	push	si	;@429D2
	push	ds	;@429D3
	mov	ax, 65CEh	;@429D4
	push	ax	;@429D7
	mov	ax, 0Ah	;@429D8
	push	ax	;@429DB
	call	far ptr PM_0BF8F	;@429DC
	mov	si, ax	;@429E1
	push	word ptr ds:[65CEh]	;@429E3
	push	si	;@429E7
	xor	ax, ax	;@429E8
	push	ax	;@429EA
	mov	ax, 0Ah	;@429EB
	push	ax	;@429EE
	call	far ptr PM_0AA35	;@429EF
	mov	es, word ptr ds:[65CEh]	;@429F4
	mov	ax, word ptr ds:[6122h]	;@429F8
	mov	word ptr es:[si], ax	;@429FB
	mov	word ptr ds:[6122h], si	;@429FE
	mov	ax, si	;@42A02
	pop	si	;@42A04
	pop	bp	;@42A05
	retf	;@42A06
PREPARE_SYMBOL_O101:	push	bp	;@42A07
	mov	bp, sp	;@42A08
	sub	sp, 10h	;@42A0A
	push	si	;@42A0D
	push	di	;@42A0E
	mov	si, word ptr [bp+6]	;@42A0F
	mov	es, word ptr ds:[662Ch]	;@42A12
	mov	al, byte ptr es:[si+7]	;@42A16
	mov	ah, 0	;@42A1A
	sar	ax, 1	;@42A1C
	sar	ax, 1	;@42A1E
	sar	ax, 1	;@42A20
	cmp	ax, 0Eh	;@42A22
	jne	@@1	;@42A25
	push	word ptr es:[si+0Ah]	;@42A27
	push	cs	;@42A2B
	call	PREPARE_SYMBOL_O101	;@42A2C
	jmp	@@24	;@42A2F
@@1:	mov	es, word ptr ds:[662Ch]	;@42A32
	cmp	word ptr es:[si+8], 0	;@42A36
	je	@@2	;@42A3B
	jmp	@@23	;@42A3D
@@2:	mov	es, word ptr ds:[662Ch]	;@42A40
	mov	di, word ptr es:[si+4]	;@42A44
	mov	al, byte ptr es:[si+6]	;@42A48
	mov	byte ptr [bp-1], al	;@42A4C
	mov	al, byte ptr es:[si+7]	;@42A4F
	mov	ah, 0	;@42A53
	sar	ax, 1	;@42A55
	sar	ax, 1	;@42A57
	sar	ax, 1	;@42A59
	mov	word ptr [bp-4], ax	;@42A5B
	push	ss	;@42A5E
	lea	ax, [bp-0Eh]	;@42A5F
	push	ax	;@42A62
	xor	ax, ax	;@42A63
	push	ax	;@42A65
	mov	ax, 0Ah	;@42A66
	push	ax	;@42A69
	call	far ptr PM_0AA35	;@42A6A
	mov	es, word ptr ds:[65B6h]	;@42A6F
	cmp	word ptr es:[di], 12h	;@42A73
	jne	@@5	;@42A77
	test	byte ptr [bp-1], 80h	;@42A79
	je	@@3	;@42A7D
	mov	ax, 0FFFFh	;@42A7F
	jmp	short @@4	;@42A82
@@3:	mov	ax, word ptr ds:[8880h]	;@42A84
@@4:	jmp	short @@13	;@42A87
@@5:	mov	bx, word ptr [bp-4]	;@42A89
	dec	bx	;@42A8C
	cmp	bx, 3	;@42A8D
	ja	@@12	;@42A90
	shl	bx, 1	;@42A92
	jmp	word ptr cs:[bx+0F5Ah]	;@42A94
	test	byte ptr [bp-1], 80h	;@42A99
	jne	@@6	;@42A9D
	cmp	word ptr ds:[8502h], 0	;@42A9F
	je	@@7	;@42AA4
@@6:	mov	word ptr [bp-0Ch], 0FFFFh	;@42AA6
	jmp	short @@14	;@42AAB
@@7:	mov	es, word ptr ds:[65B6h]	;@42AAD
	cmp	word ptr es:[di], 11h	;@42AB1
	jne	@@8	;@42AB5
	test	byte ptr es:[di+2], 40h	;@42AB7
	je	@@8	;@42ABC
	jmp	@@6	;@42ABE
@@8:	test	byte ptr [bp-1], 80h	;@42AC0
	je	@@9	;@42AC4
	call	far ptr PM_0B75A	;@42AC6
	jmp	short @@13	;@42ACB
@@9:	test	byte ptr [bp-1], 1	;@42ACD
	je	@@10	;@42AD1
	mov	ax, word ptr ds:[88E4h]	;@42AD3
	jmp	short @@11	;@42AD6
@@10:	mov	ax, word ptr ds:[886Eh]	;@42AD8
@@11:	mov	word ptr [bp-0Ch], ax	;@42ADB
	jmp	short @@14	;@42ADE
@@12:	mov	ax, word ptr ds:[886Eh]	;@42AE0
@@13:	mov	word ptr [bp-0Ch], ax	;@42AE3
@@14:	mov	es, word ptr ds:[65B6h]	;@42AE6
	cmp	word ptr es:[di], 12h	;@42AEA
	jne	@@15	;@42AEE
	mov	es, word ptr ds:[662Ch]	;@42AF0
	mov	al, byte ptr es:[si+0Ch]	;@42AF4
	mov	ah, 0	;@42AF8
	and	ax, 3	;@42AFA
	cmp	ax, 3	;@42AFD
	jne	@@15	;@42B00
	mov	ax, word ptr es:[si+0Dh]	;@42B02
	mov	word ptr [bp-0Ah], ax	;@42B06
@@15:	mov	word ptr [bp-8], si	;@42B09
	test	byte ptr [bp-1], 80h	;@42B0C
	je	@@16	;@42B10
	mov	ax, 10h	;@42B12
	jmp	short @@17	;@42B15
@@16:	mov	ax, 4	;@42B17
@@17:	mov	dl, byte ptr [bp-1]	;@42B1A
	mov	dh, 0	;@42B1D
	and	dx, 40h	;@42B1F
	or	dx, ax	;@42B22
	mov	word ptr [bp-6], dx	;@42B24
	mov	es, word ptr ds:[65B6h]	;@42B27
	test	byte ptr es:[di+2], 1	;@42B2B
	je	@@18	;@42B30
	or	word ptr [bp-6], 1	;@42B32
@@18:	mov	es, word ptr ds:[65B6h]	;@42B36
	test	byte ptr es:[di+2], 2	;@42B3A
	je	@@19	;@42B3F
	or	word ptr [bp-6], 2	;@42B41
@@19:	mov	es, word ptr ds:[65B6h]	;@42B45
	cmp	word ptr es:[di], 12h	;@42B49
	jne	@@20	;@42B4D
	test	byte ptr es:[di+0Ch], 80h	;@42B4F
	je	@@20	;@42B54
	or	word ptr [bp-6], 200h	;@42B56
@@20:	cmp	word ptr [bp-4], 5	;@42B5B
	je	@@21	;@42B5F
	cmp	word ptr [bp-4], 6	;@42B61
	jne	@@22	;@42B65
@@21:	push	ds	;@42B67
	mov	ax, 64A6h	;@42B68
	push	ax	;@42B6B
	mov	ax, 0Ah	;@42B6C
	push	ax	;@42B6F
	call	far ptr PM_0BF8F	;@42B70
	mov	word ptr [bp-10h], ax	;@42B75
	mov	es, word ptr ds:[662Ch]	;@42B78
	or	ax, 1	;@42B7C
	mov	word ptr es:[si+8], ax	;@42B7F
	push	word ptr ds:[64A6h]	;@42B83
	push	word ptr [bp-10h]	;@42B87
	lea	ax, [bp-0Eh]	;@42B8A
	push	ss	;@42B8D
	push	ax	;@42B8E
	mov	cx, 0Ah	;@42B8F
	call	far ptr PM_BCC_RUNTIME_COPY	;@42B92
	jmp	short @@23	;@42B97
@@22:	push	ds	;@42B99
	mov	ax, 65DEh	;@42B9A
	push	ax	;@42B9D
	mov	ax, 0Ah	;@42B9E
	push	ax	;@42BA1
	call	far ptr PM_0BF8F	;@42BA2
	mov	word ptr [bp-10h], ax	;@42BA7
	inc	word ptr ds:[669Ch]	;@42BAA
	mov	es, word ptr ds:[662Ch]	;@42BAE
	mov	word ptr es:[si+8], ax	;@42BB2
	push	word ptr ds:[65DEh]	;@42BB6
	push	word ptr [bp-10h]	;@42BBA
	lea	ax, [bp-0Eh]	;@42BBD
	push	ss	;@42BC0
	push	ax	;@42BC1
	mov	cx, 0Ah	;@42BC2
	call	far ptr PM_BCC_RUNTIME_COPY	;@42BC5
@@23:	mov	es, word ptr ds:[662Ch]	;@42BCA
	mov	ax, word ptr es:[si+8]	;@42BCE
@@24:	pop	di	;@42BD2
	pop	si	;@42BD3
	mov	sp, bp	;@42BD4
	pop	bp	;@42BD6
	retf	2	;@42BD7
	db	2Dh, 0Eh, 19h, 0Eh, 2Dh, 0Eh, 2Dh, 0Eh	;@42BDA
GET_PREPARED_FLAGS_O101:	push	bp	;@42BE2
	mov	bp, sp	;@42BE3
	push	si	;@42BE5
	mov	si, word ptr [bp+6]	;@42BE6
	test	si, 1	;@42BE9
	je	@@1	;@42BED
	mov	bx, si	;@42BEF
	and	bx, -2	;@42BF1
	mov	es, word ptr ds:[64A6h]	;@42BF4
	mov	ax, word ptr es:[bx+8]	;@42BF8
	jmp	short @@2	;@42BFC
@@1:	mov	es, word ptr ds:[65DEh]	;@42BFE
	mov	ax, word ptr es:[si+8]	;@42C02
@@2:	pop	si	;@42C06
	pop	bp	;@42C07
	retf	2	;@42C08
SET_PREPARED_FLAGS_O101:	push	bp	;@42C0B
	mov	bp, sp	;@42C0C
	push	si	;@42C0E
	push	di	;@42C0F
	mov	si, word ptr [bp+8]	;@42C10
	mov	di, word ptr [bp+6]	;@42C13
	test	si, 1	;@42C16
	je	@@1	;@42C1A
	mov	bx, si	;@42C1C
	and	bx, -2	;@42C1E
	mov	es, word ptr ds:[64A6h]	;@42C21
	or	word ptr es:[bx+8], di	;@42C25
	jmp	short @@2	;@42C29
@@1:	mov	es, word ptr ds:[65DEh]	;@42C2B
	or	word ptr es:[si+8], di	;@42C2F
@@2:	pop	di	;@42C33
	pop	si	;@42C34
	pop	bp	;@42C35
	retf	4	;@42C36
GET_PREPARED_SYMBOL_O101:	push	bp	;@42C39
	mov	bp, sp	;@42C3A
	push	si	;@42C3C
	mov	si, word ptr [bp+6]	;@42C3D
	test	si, 1	;@42C40
	je	@@1	;@42C44
	mov	bx, si	;@42C46
	and	bx, -2	;@42C48
	mov	es, word ptr ds:[64A6h]	;@42C4B
	mov	ax, word ptr es:[bx+6]	;@42C4F
	jmp	short @@2	;@42C53
@@1:	mov	es, word ptr ds:[65DEh]	;@42C55
	mov	ax, word ptr es:[si+6]	;@42C59
@@2:	pop	si	;@42C5D
	pop	bp	;@42C5E
	retf	2	;@42C5F
CLEAR_PREPARED_FLAGS_O101:	push	bp	;@42C62
	mov	bp, sp	;@42C63
	push	si	;@42C65
	push	di	;@42C66
	mov	si, word ptr [bp+8]	;@42C67
	mov	di, word ptr [bp+6]	;@42C6A
	test	si, 1	;@42C6D
	je	@@1	;@42C71
	mov	bx, si	;@42C73
	and	bx, -2	;@42C75
	mov	es, word ptr ds:[64A6h]	;@42C78
	mov	ax, di	;@42C7C
	not	ax	;@42C7E
	and	word ptr es:[bx+8], ax	;@42C80
	jmp	short @@2	;@42C84
@@1:	mov	es, word ptr ds:[65DEh]	;@42C86
	mov	ax, di	;@42C8A
	not	ax	;@42C8C
	and	word ptr es:[si+8], ax	;@42C8E
@@2:	pop	di	;@42C92
	pop	si	;@42C93
	pop	bp	;@42C94
	retf	4	;@42C95
SET_PREPARED_SYMBOL_FLAGS_O101:	push	bp	;@42C98
	mov	bp, sp	;@42C99
	push	word ptr [bp+8]	;@42C9B
	push	cs	;@42C9E
	call	GET_PREPARED_SYMBOL_O101	;@42C9F
	mov	es, word ptr ds:[662Ch]	;@42CA2
	mov	dl, byte ptr [bp+6]	;@42CA6
	mov	bx, ax	;@42CA9
	or	byte ptr es:[bx+6], dl	;@42CAB
	pop	bp	;@42CAF
	retf	4	;@42CB0
C56_NAME_FLAGS_O101:	push	bp	;@42CB3
	mov	bp, sp	;@42CB4
	push	word ptr [bp+6]	;@42CB6
	push	cs	;@42CB9
	call	GET_PREPARED_SYMBOL_O101	;@42CBA
	mov	es, word ptr ds:[662Ch]	;@42CBD
	mov	bx, ax	;@42CC1
	mov	al, byte ptr es:[bx+6]	;@42CC3
	mov	ah, 0	;@42CC7
	pop	bp	;@42CC9
	retf	2	;@42CCA
LIST_CONS_O101:	push	bp	;@42CCD
	mov	bp, sp	;@42CCE
	push	si	;@42CD0
	push	ds	;@42CD1
	mov	ax, 6606h	;@42CD2
	push	ax	;@42CD5
	mov	ax, 4	;@42CD6
	push	ax	;@42CD9
	call	far ptr PM_0BF85	;@42CDA
	mov	si, ax	;@42CDF
	mov	es, word ptr ds:[6606h]	;@42CE1
	mov	ax, word ptr [bp+8]	;@42CE5
	mov	word ptr es:[si], ax	;@42CE8
	mov	ax, word ptr [bp+6]	;@42CEB
	mov	word ptr es:[si+2], ax	;@42CEE
	mov	ax, si	;@42CF2
	pop	si	;@42CF4
	pop	bp	;@42CF5
	retf	4	;@42CF6
LIST_CELL_FREE_O101:	push	bp	;@42CF9
	mov	bp, sp	;@42CFA
	push	ds	;@42CFC
	mov	ax, 6606h	;@42CFD
	push	ax	;@42D00
	push	word ptr [bp+6]	;@42D01
	call	far ptr PM_0BF94	;@42D04
	pop	bp	;@42D09
	retf	2	;@42D0A
LIST_CONS_ALT_O101:	push	bp	;@42D0D
	mov	bp, sp	;@42D0E
	push	si	;@42D10
	push	ds	;@42D11
	mov	ax, 65FEh	;@42D12
	push	ax	;@42D15
	mov	ax, 4	;@42D16
	push	ax	;@42D19
	call	far ptr PM_0BF85	;@42D1A
	mov	si, ax	;@42D1F
	mov	es, word ptr ds:[65FEh]	;@42D21
	mov	ax, word ptr [bp+8]	;@42D25
	mov	word ptr es:[si], ax	;@42D28
	mov	ax, word ptr [bp+6]	;@42D2B
	mov	word ptr es:[si+2], ax	;@42D2E
	mov	ax, si	;@42D32
	pop	si	;@42D34
	pop	bp	;@42D35
	retf	4	;@42D36
C0MARK_O101:	push	bp	;@42D39
	mov	bp, sp	;@42D3A
	push	si	;@42D3C
	mov	si, word ptr ds:[65B4h]	;@42D3D
	jmp	short @@3	;@42D41
@@1:	mov	es, word ptr ds:[7A46h]	;@42D43
	mov	ax, word ptr ds:[6630h]	;@42D47
	mov	word ptr es:[si+0Ah], ax	;@42D4A
	cmp	byte ptr [bp+6], 0	;@42D4E
	je	@@2	;@42D52
	mov	ax, word ptr ds:[65BAh]	;@42D54
	mov	word ptr es:[si+0Ch], ax	;@42D57
@@2:	mov	es, word ptr ds:[7A46h]	;@42D5B
	mov	si, word ptr es:[si]	;@42D5F
@@3:	cmp	si, word ptr ds:[65DCh]	;@42D62
	jne	@@1	;@42D66
	pop	si	;@42D68
	pop	bp	;@42D69
	retf	2	;@42D6A
ALLOC_FORMAL_RECORD_O101:	push	bp	;@42D6D
	mov	bp, sp	;@42D6E
	push	si	;@42D70
	push	ds	;@42D71
	mov	ax, 6644h	;@42D72
	push	ax	;@42D75
	mov	ax, 0Ah	;@42D76
	push	ax	;@42D79
	call	far ptr PM_0BF8F	;@42D7A
	mov	si, ax	;@42D7F
	push	word ptr ds:[6644h]	;@42D81
	push	si	;@42D85
	xor	ax, ax	;@42D86
	push	ax	;@42D88
	mov	ax, 0Ah	;@42D89
	push	ax	;@42D8C
	call	far ptr PM_0AA35	;@42D8D
	mov	ax, si	;@42D92
	pop	si	;@42D94
	pop	bp	;@42D95
	retf	;@42D96
O101	ends

G42D97	segment byte public 'CODE'
	db	16h, 0, 2Bh, 0, 52h, 0, 70h, 0, 0CFh, 2, 0E4h, 2, 7, 3, 1Ah, 3	;@42D97
	db	42h, 3, 52h, 3, 67h, 4, 87h, 4, 0D8h, 4, 6Fh, 5, 0E3h, 8, 74h
	db	9, 7, 0Ah, 7Ch, 0Bh, 89h, 0Bh, 0E3h, 0Bh, 21h, 0Dh, 34h, 0Dh, 5Fh
	db	0Dh, 72h, 0Dh, 0EDh, 0Dh, 49h, 0Eh, 0F3h, 0Eh, 15h, 0Fh, 25h, 0Fh
	db	48h, 0Fh, 5Dh, 10h, 87h, 10h, 9Dh, 10h, 0FDh, 10h, 10h, 11h, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G42D97	ends

O102	segment para public 'CODE'
	assume	cs:O102
NEXT_LITERAL_CHAR_O102:	push	bp	;@42DF0
	mov	bp, sp	;@42DF1
	push	si	;@42DF3
	cmp	word ptr ds:[60C8h], 0	;@42DF4
	jbe	@@1	;@42DF9
	call	far ptr PM_0B175_2A0	;@42DFB
	jmp	short @@2	;@42E00
@@1:	push	word ptr [bp+6]	;@42E02
	call	far ptr PM_0B723_350	;@42E05
@@2:	mov	si, ax	;@42E0A
	cmp	si, -1	;@42E0C
	jne	@@3	;@42E0F
	mov	byte ptr ds:[637Ch], 0	;@42E11
@@3:	mov	ax, si	;@42E16
	pop	si	;@42E18
	pop	bp	;@42E19
	retf	2	;@42E1A
PEEK_TOKEN_O102:	push	bp	;@42E1D
	mov	bp, sp	;@42E1E
	cmp	word ptr ds:[847Ch], 82h	;@42E20
	jne	@@7	;@42E26
	cmp	word ptr ds:[60C8h], 0	;@42E28
	jbe	@@4	;@42E2D
	jmp	short @@2	;@42E2F
@@1:	dec	word ptr ds:[60C8h]	;@42E31
	mov	ax, word ptr ds:[60C8h]	;@42E35
	or	ax, ax	;@42E38
	je	@@3	;@42E3A
@@2:	mov	bx, word ptr ds:[60C8h]	;@42E3C
	dec	bx	;@42E40
	shl	bx, 1	;@42E41
	push	word ptr [bx+614Ch]	;@42E43
	push	ds	;@42E47
	mov	ax, 847Ch	;@42E48
	push	ax	;@42E4B
	call	far ptr PM_0B170_2A0	;@42E4C
	cmp	word ptr ds:[847Ch], 82h	;@42E51
	je	@@1	;@42E57
@@3:	cmp	word ptr ds:[847Ch], 82h	;@42E59
	jne	@@6	;@42E5F
	call	far ptr PM_0B746	;@42E61
	jmp	short @@6	;@42E66
@@4:	cmp	byte ptr ds:[64B2h], 0	;@42E68
	je	@@5	;@42E6D
	mov	word ptr ds:[847Ch], 0	;@42E6F
	jmp	short @@6	;@42E75
@@5:	call	far ptr PM_0B746	;@42E77
@@6:	cmp	byte ptr ds:[6156h], 0	;@42E7C
	je	@@7	;@42E81
	push	word ptr ds:[6384h]	;@42E83
	push	ds	;@42E87
	mov	ax, 847Ch	;@42E88
	push	ax	;@42E8B
	call	far ptr PM_0B19D	;@42E8C
@@7:	pop	bp	;@42E91
	retf	;@42E92
ADVANCE_TOKEN_O102:	push	bp	;@42E93
	mov	bp, sp	;@42E94
	push	si	;@42E96
	cmp	byte ptr ds:[637Ch], 0	;@42E97
	je	@@2	;@42E9C
	xor	si, si	;@42E9E
	cmp	byte ptr ds:[6156h], 0	;@42EA0
	je	@@1	;@42EA5
	call	far ptr PM_0B198	;@42EA7
	jmp	short @@2	;@42EAC
@@1:	mov	ax, si	;@42EAE
	inc	si	;@42EB0
	push	ax	;@42EB1
	push	cs	;@42EB2
	call	NEXT_LITERAL_CHAR_O102	;@42EB3
	cmp	ax, 0FFFFh	;@42EB6
	jne	@@1	;@42EB9
@@2:	cmp	word ptr ds:[60DEh], 0	;@42EBB
	jne	@@3	;@42EC0
	mov	al, byte ptr ds:[64B2h]	;@42EC2
	mov	ah, 0	;@42EC5
	or	ax, ax	;@42EC7
	jne	@@3	;@42EC9
	mov	byte ptr ds:[64B2h], 1	;@42ECB
@@3:	push	cs	;@42ED0
	call	PEEK_TOKEN_O102	;@42ED1
	mov	ax, 659Eh	;@42ED4
	push	ds	;@42ED7
	push	ax	;@42ED8
	mov	ax, 847Ch	;@42ED9
	push	ds	;@42EDC
	push	ax	;@42EDD
	mov	cx, 13h	;@42EDE
	call	far ptr PM_BCC_RUNTIME_COPY	;@42EE1
	mov	word ptr ds:[847Ch], 82h	;@42EE6
	mov	ax, word ptr ds:[659Eh]	;@42EEC
	mov	word ptr ds:[60DEh], ax	;@42EEF
	cmp	word ptr ds:[60DEh], 34h	;@42EF2
	jne	@@4	;@42EF7
	mov	ax, 1	;@42EF9
	jmp	short @@5	;@42EFC
@@4:	xor	ax, ax	;@42EFE
@@5:	mov	byte ptr ds:[637Ch], al	;@42F00
	pop	si	;@42F03
	pop	bp	;@42F04
	retf	;@42F05
O102	ends

G42F06	segment byte public 'CODE'
	db	0F4h, 0, 0BAh, 0, 9Fh, 0, 8Ah, 0, 74h, 0, 5Fh, 0, 18h, 0, 0Eh	;@42F06
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G42F06	ends

O103	segment para public 'CODE'
	assume	cs:O103
COMPILE_ONE_FILE_O103:	push	bp	;@42F20
	mov	bp, sp	;@42F21
	sub	sp, 52h	;@42F23
	push	si	;@42F26
	push	di	;@42F27
	push	word ptr [bp+8]	;@42F28
	push	word ptr [bp+6]	;@42F2B
	xor	ax, ax	;@42F2E
	xor	dx, dx	;@42F30
	push	ax	;@42F32
	push	dx	;@42F33
	push	ax	;@42F34
	push	dx	;@42F35
	push	ax	;@42F36
	push	dx	;@42F37
	push	ds	;@42F38
	mov	ax, 69BAh	;@42F39
	push	ax	;@42F3C
	call	far ptr PM_07A9B	;@42F3D
	test	byte ptr ds:[1782h], 1	;@42F42
	jne	@@1	;@42F47
	push	ds	;@42F49
	mov	ax, 69BAh	;@42F4A
	push	ax	;@42F4D
	push	ds	;@42F4E
	mov	ax, 1F34h	;@42F4F
	push	ax	;@42F52
	call	far ptr PM_0A70A	;@42F53
	or	ax, ax	;@42F58
	jne	@@2	;@42F5A
@@1:	mov	di, 1	;@42F5C
	jmp	short @@3	;@42F5F
@@2:	xor	di, di	;@42F61
@@3:	call	far ptr PM_00603	;@42F63
	call	far ptr PM_02F11	;@42F68
	cbw	;@42F6D
	mov	word ptr ds:[7A42h], ax	;@42F6E
	mov	ax, 83BAh	;@42F71
	push	ds	;@42F74
	push	ax	;@42F75
	mov	ax, 170Eh	;@42F76
	push	ds	;@42F79
	push	ax	;@42F7A
	mov	cx, 90h	;@42F7B
	call	far ptr PM_BCC_RUNTIME_COPY	;@42F7E
	mov	al, byte ptr ds:[1796h]	;@42F83
	or	byte ptr ds:[1732h], al	;@42F86
	call	far ptr PM_02F02	;@42F8A
	mov	ah, 0	;@42F8F
	mov	word ptr [bp-2], ax	;@42F91
	push	ds	;@42F94
	mov	ax, 7AAAh	;@42F95
	push	ax	;@42F98
	call	far ptr PM_05202	;@42F99
	mov	si, ax	;@42F9E
	or	si, si	;@42FA0
	jne	@@4	;@42FA2
	jmp	@@15	;@42FA4
@@4:	cmp	word ptr ds:[84A0h], 0	;@42FA7
	je	@@6	;@42FAC
@@5:	mov	ax, 1	;@42FAE
	push	ax	;@42FB1
	call	far ptr PM_0B714	;@42FB2
	or	ax, ax	;@42FB7
	jne	@@5	;@42FB9
@@6:	cmp	si, 2	;@42FBB
	je	@@7	;@42FBE
	cmp	si, 4	;@42FC0
	jne	@@10	;@42FC3
@@7:	mov	ax, 1	;@42FC5
	push	ax	;@42FC8
	call	dword ptr ds:[82F8h]	;@42FC9
	call	far ptr PM_0060E	;@42FCD
	cmp	si, 2	;@42FD2
	jne	@@9	;@42FD5
@@8:	mov	si, 2	;@42FD7
	jmp	@@25	;@42FDA
@@9:	mov	si, 3	;@42FDD
	jmp	@@25	;@42FE0
@@10:	mov	ax, 1	;@42FE3
	push	ax	;@42FE6
	call	dword ptr ds:[82F8h]	;@42FE7
	mov	al, 1	;@42FEB
	mov	byte ptr ds:[1735h], al	;@42FED
	mov	byte ptr ds:[1734h], al	;@42FF0
	or	di, di	;@42FF3
	je	@@11	;@42FF5
	push	word ptr [bp+8]	;@42FF7
	push	word ptr [bp+6]	;@42FFA
	call	far ptr PM_0B250_2B8	;@42FFD
	jmp	short @@12	;@43002
@@11:	push	word ptr [bp+8]	;@43004
	push	word ptr [bp+6]	;@43007
	call	far ptr PM_0BFB0	;@4300A
@@12:	cmp	word ptr ds:[8860h], 0	;@4300F
	jne	@@13	;@43014
	call	dword ptr ds:[831Ch]	;@43016
	push	ss	;@4301A
	lea	ax, [bp-52h]	;@4301B
	push	ax	;@4301E
	push	word ptr ds:[7A62h]	;@4301F
	push	word ptr ds:[8862h]	;@43023
	call	far ptr PM_0AAA4	;@43027
@@13:	push	word ptr ds:[8860h]	;@4302C
	call	dword ptr ds:[82F8h]	;@43030
	cmp	word ptr ds:[8860h], 0	;@43034
	je	@@14	;@43039
	jmp	@@8	;@4303B
@@14:	xor	si, si	;@4303D
	push	ss	;@4303F
	lea	ax, [bp-52h]	;@43040
	push	ax	;@43043
	mov	ax, 1	;@43044
	push	ax	;@43047
	xor	ax, ax	;@43048
	push	ax	;@4304A
	call	far ptr PM_0B705_368	;@4304B
	jmp	@@25	;@43050
@@15:	cmp	byte ptr ds:[1797h], 0	;@43053
	jne	@@17	;@43058
	mov	ax, 1	;@4305A
	mov	dx, 86A0h	;@4305D
	push	ax	;@43060
	push	dx	;@43061
	call	far ptr PM_02200	;@43062
	cmp	dx, 1	;@43067
	ja	@@17	;@4306A
	jb	@@16	;@4306C
	cmp	ax, 86A0h	;@4306E
	jae	@@17	;@43071
@@16:	mov	ax, 6	;@43073
	push	ax	;@43076
	call	far ptr PM_005D6	;@43077
	pop	cx	;@4307C
@@17:	call	far ptr PM_0235D	;@4307D
	mov	bx, 1	;@43082
	mov	cx, 86A0h	;@43085
	sub	cx, ax	;@43088
	sbb	bx, dx	;@4308A
	mov	word ptr ds:[7A40h], bx	;@4308C
	mov	word ptr ds:[7A3Eh], cx	;@43090
	mov	ax, word ptr ds:[69B6h]	;@43094
	inc	word ptr ds:[69B6h]	;@43097
	or	ax, ax	;@4309B
	jne	@@20	;@4309D
	or	di, di	;@4309F
	je	@@18	;@430A1
	mov	ax, 450h	;@430A3
	push	ax	;@430A6
	mov	ax, 520h	;@430A7
	jmp	short @@19	;@430AA
@@18:	mov	ax, 3E8h	;@430AC
	push	ax	;@430AF
	mov	ax, 518h	;@430B0
@@19:	push	ax	;@430B3
	call	far ptr PM_02B85	;@430B4
@@20:	or	di, di	;@430B9
	je	@@21	;@430BB
	push	word ptr [bp+8]	;@430BD
	push	word ptr [bp+6]	;@430C0
	call	far ptr PM_0B250_2B8	;@430C3
	jmp	short @@22	;@430C8
@@21:	push	word ptr [bp+8]	;@430CA
	push	word ptr [bp+6]	;@430CD
	call	far ptr PM_0BFB0	;@430D0
@@22:	cmp	word ptr ds:[8860h], 0	;@430D5
	jne	@@23	;@430DA
	call	dword ptr ds:[831Ch]	;@430DC
	push	ss	;@430E0
	lea	ax, [bp-52h]	;@430E1
	push	ax	;@430E4
	push	word ptr ds:[7A62h]	;@430E5
	push	word ptr ds:[8862h]	;@430E9
	call	far ptr PM_0AAA4	;@430ED
@@23:	push	word ptr ds:[8860h]	;@430F2
	call	dword ptr ds:[82F8h]	;@430F6
	cmp	word ptr ds:[8860h], 0	;@430FA
	je	@@24	;@430FF
	jmp	@@8	;@43101
@@24:	xor	si, si	;@43104
	cmp	byte ptr ds:[1735h], 0	;@43106
	je	@@25	;@4310B
	push	ss	;@4310D
	lea	ax, [bp-52h]	;@4310E
	push	ax	;@43111
	mov	ax, 1	;@43112
	push	ax	;@43115
	xor	ax, ax	;@43116
	push	ax	;@43118
	call	far ptr PM_0B705_368	;@43119
@@25:	mov	word ptr ds:[1504h], 0	;@4311E
	mov	ax, 170Eh	;@43124
	push	ds	;@43127
	push	ax	;@43128
	mov	ax, 83BAh	;@43129
	push	ds	;@4312C
	push	ax	;@4312D
	mov	cx, 90h	;@4312E
	call	far ptr PM_BCC_RUNTIME_COPY	;@43131
	mov	word ptr ds:[68E0h], 0	;@43136
	mov	word ptr ds:[79EFh], 0	;@4313C
	mov	al, byte ptr [bp-2]	;@43142
	push	ax	;@43145
	call	far ptr PM_02EEE	;@43146
	mov	ax, si	;@4314B
	pop	di	;@4314D
	pop	si	;@4314E
	mov	sp, bp	;@4314F
	pop	bp	;@43151
	retf	4	;@43152
MODE_FALLBACK_O103:	push	bp	;@43155
	mov	bp, sp	;@43156
	push	ds	;@43158
	mov	ax, 7AAAh	;@43159
	push	ax	;@4315C
	push	word ptr [bp+6]	;@4315D
	call	far ptr PM_05229	;@43160
	pop	bp	;@43165
	retf	2	;@43166
RECORD_SOURCE_NAME_O103:	push	bp	;@43169
	mov	bp, sp	;@4316A
	push	si	;@4316C
	push	di	;@4316D
	call	far ptr PM_0C52A	;@4316E
	cmp	word ptr ds:[1504h], 2	;@43173
	jne	@@1	;@43178
	push	ds	;@4317A
	mov	ax, 616Ch	;@4317B
	push	ax	;@4317E
	push	word ptr ds:[7A62h]	;@4317F
	push	word ptr ds:[68E0h]	;@43183
	call	far ptr PM_0AAA4	;@43187
	push	ds	;@4318C
	mov	ax, 616Ch	;@4318D
	push	ax	;@43190
	call	dword ptr ds:[89E8h]	;@43191
	jmp	short @@5	;@43195
@@1:	push	ds	;@43197
	mov	ax, 7A62h	;@43198
	push	ax	;@4319B
	push	word ptr ds:[7A62h]	;@4319C
	push	word ptr ds:[68E0h]	;@431A0
	call	far ptr PM_0A764	;@431A4
	add	ax, 3	;@431A9
	push	ax	;@431AC
	call	far ptr PM_0BF8F	;@431AD
	mov	di, ax	;@431B2
	mov	es, word ptr ds:[7A62h]	;@431B4
	mov	word ptr es:[di], 0	;@431B8
	push	word ptr ds:[7A62h]	;@431BD
	inc	ax	;@431C1
	inc	ax	;@431C2
	push	ax	;@431C3
	push	word ptr ds:[7A62h]	;@431C4
	push	word ptr ds:[68E0h]	;@431C8
	call	far ptr PM_0AAA4	;@431CC
	cmp	word ptr ds:[844Ah], 0	;@431D1
	jne	@@2	;@431D6
	mov	word ptr ds:[844Ah], di	;@431D8
	jmp	short @@5	;@431DC
@@2:	mov	si, word ptr ds:[844Ah]	;@431DE
	jmp	short @@4	;@431E2
@@3:	mov	es, word ptr ds:[7A62h]	;@431E4
	mov	si, word ptr es:[si]	;@431E8
@@4:	mov	es, word ptr ds:[7A62h]	;@431EB
	cmp	word ptr es:[si], 0	;@431EF
	jne	@@3	;@431F3
	mov	word ptr es:[si], di	;@431F5
@@5:	pop	di	;@431F8
	pop	si	;@431F9
	pop	bp	;@431FA
	retf	;@431FB
RESET_WARNINGS_TO_DEFAULT_O103:	push	bp	;@431FC
	mov	bp, sp	;@431FD
	push	si	;@431FF
	xor	si, si	;@43200
	jmp	short @@2	;@43202
@@1:	mov	bx, si	;@43204
	shl	bx, 1	;@43206
	shl	bx, 1	;@43208
	mov	al, byte ptr [bx+8DCh]	;@4320A
	mov	byte ptr [si+6656h], al	;@4320E
	inc	si	;@43212
@@2:	cmp	si, 3Bh	;@43213
	jle	@@1	;@43216
	pop	si	;@43218
	pop	bp	;@43219
	retf	;@4321A
SAVE_WARNINGS_AS_DEFAULT_O103:	push	bp	;@4321B
	mov	bp, sp	;@4321C
	push	si	;@4321E
	xor	si, si	;@4321F
	jmp	short @@2	;@43221
@@1:	mov	bx, si	;@43223
	shl	bx, 1	;@43225
	shl	bx, 1	;@43227
	mov	al, byte ptr [si+6656h]	;@43229
	mov	byte ptr [bx+8DCh], al	;@4322D
	inc	si	;@43231
@@2:	cmp	si, 3Bh	;@43232
	jle	@@1	;@43235
	pop	si	;@43237
	pop	bp	;@43238
	retf	;@43239
APPLY_OPTION_O103:	push	bp	;@4323A
	mov	bp, sp	;@4323B
	push	si	;@4323D
	mov	si, word ptr [bp+6]	;@4323E
	les	bx, dword ptr [bp+8]	;@43241
	cmp	byte ptr es:[bx], 49h	;@43244
	je	@@1	;@43248
	cmp	byte ptr es:[bx], 4Ch	;@4324A
	jne	@@3	;@4324E
@@1:	or	si, si	;@43250
	jne	@@4	;@43252
@@2:	mov	ax, 1	;@43254
	jmp	short @@5	;@43257
@@3:	cmp	si, -1	;@43259
	jne	@@4	;@4325C
	jmp	@@2	;@4325E
@@4:	mov	ax, 179Eh	;@43260
	push	ax	;@43263
	push	word ptr [bp+0Ah]	;@43264
	push	word ptr [bp+8]	;@43267
	call	DISPATCH_OPTION_TABLE	;@4326A
@@5:	pop	si	;@4326D
	pop	bp	;@4326E
	retf	6	;@4326F
DISPATCH_OPTION_TABLE:	inc	bp	;@43272
	push	bp	;@43273
	mov	bp, sp	;@43274
	push	si	;@43276
	push	di	;@43277
	mov	si, word ptr [bp+8]	;@43278
	xor	di, di	;@4327B
	jmp	short @@4	;@4327D
@@1:	mov	al, byte ptr [si]	;@4327F
	les	bx, dword ptr [bp+4]	;@43281
	cmp	al, byte ptr es:[bx]	;@43284
	jne	@@3	;@43287
	mov	al, byte ptr [si+1]	;@43289
	cbw	;@4328C
	cmp	ax, word ptr ds:[1504h]	;@4328D
	jl	@@3	;@43291
	push	si	;@43293
	mov	ax, word ptr [bp+4]	;@43294
	inc	ax	;@43297
	push	word ptr [bp+6]	;@43298
	push	ax	;@4329B
	call	word ptr [si+2]	;@4329C
	or	ax, ax	;@4329F
	jne	@@2	;@432A1
	xor	ax, ax	;@432A3
	jmp	short @@5	;@432A5
@@2:	mov	di, 1	;@432A7
@@3:	add	si, 8	;@432AA
@@4:	cmp	word ptr [si+2], 0	;@432AD
	jne	@@1	;@432B1
	mov	ax, di	;@432B3
@@5:	pop	di	;@432B5
	pop	si	;@432B6
	pop	bp	;@432B7
	dec	bp	;@432B8
	ret	6	;@432B9
HANDLE_FLAG_OPTION:	inc	bp	;@432BC
	push	bp	;@432BD
	mov	bp, sp	;@432BE
	dec	sp	;@432C0
	dec	sp	;@432C1
	push	si	;@432C2
	push	di	;@432C3
	mov	si, word ptr [bp+8]	;@432C4
	les	bx, dword ptr [bp+4]	;@432C7
	mov	al, byte ptr es:[bx]	;@432CA
	cbw	;@432CD
	mov	word ptr [bp-2], ax	;@432CE
	mov	cx, 4	;@432D1
	mov	bx, 405h	;@432D4
@@1:	mov	ax, word ptr cs:[bx]	;@432D7
	cmp	ax, word ptr [bp-2]	;@432DA
	je	@@2	;@432DD
	inc	bx	;@432DF
	inc	bx	;@432E0
	loop	@@1	;@432E1
	jmp	short @@4	;@432E3
@@2:	jmp	word ptr cs:[bx+8]	;@432E5
	db	8Bh, 5Ch, 4, 0C6h, 7, 0, 0EBh, 28h, 8Bh, 5Ch, 4, 0C6h, 7, 1, 0EBh	;@432E9
	db	20h, 83h, 3Eh, 4, 15h, 0, 75h, 4
@@3:	xor	ax, ax	;@43300
	jmp	short @@5	;@43302
	db	8Bh, 44h, 4, 2Dh, 0Eh, 17h, 8Bh, 0F8h, 8Bh, 5Ch, 4, 8Ah, 7, 88h	;@43304
	db	85h, 0BAh, 83h, 0EBh, 2
@@4:	jmp	@@3	;@43317
	db	0B8h, 1, 0	;@43319
@@5:	pop	di	;@4331C
	pop	si	;@4331D
	mov	sp, bp	;@4331E
	pop	bp	;@43320
	dec	bp	;@43321
	ret	6	;@43322
	db	0, 0, 2Bh, 0, 2Dh, 0, 2Eh, 0, 0D1h, 3, 0D1h, 3, 0C9h, 3, 0D9h	;@43325
	db	3, 45h, 55h, 8Bh, 0ECh, 56h, 8Bh, 76h, 8, 0C4h, 5Eh, 4, 26h, 8Ah
	db	7, 98h, 0Bh, 0C0h, 74h, 14h, 3Dh, 2Bh, 0, 74h, 0Fh, 3Dh, 2Dh, 0
	db	74h, 2, 0EBh, 10h, 8Bh, 5Ch, 4, 0C6h, 7, 1, 0EBh, 0Ch, 8Bh, 5Ch
	db	4, 0C6h, 7, 0, 0EBh, 4, 33h, 0C0h, 0EBh, 3, 0B8h, 1, 0, '^]M'
	db	0C2h, 6, 0
HANDLE_WARNING_OPTION:	inc	bp	;@43371
	push	bp	;@43372
	mov	bp, sp	;@43373
	sub	sp, 8	;@43375
	push	si	;@43378
	les	bx, dword ptr [bp+4]	;@43379
	mov	al, byte ptr es:[bx]	;@4337C
	mov	byte ptr [bp-7], al	;@4337F
	cmp	byte ptr es:[bx], 2Dh	;@43382
	jne	@@2	;@43386
	mov	word ptr [bp-6], 0	;@43388
@@1:	inc	word ptr [bp+4]	;@4338D
	jmp	short @@6	;@43390
@@2:	les	bx, dword ptr [bp+4]	;@43392
	cmp	byte ptr es:[bx], 2Eh	;@43395
	jne	@@4	;@43399
	cmp	word ptr ds:[1504h], 0	;@4339B
	jne	@@3	;@433A0
	xor	ax, ax	;@433A2
	jmp	@@17	;@433A4
@@3:	jmp	@@1	;@433A7
@@4:	les	bx, dword ptr [bp+4]	;@433A9
	cmp	byte ptr es:[bx], 2Bh	;@433AC
	jne	@@5	;@433B0
	inc	word ptr [bp+4]	;@433B2
@@5:	mov	word ptr [bp-6], 1	;@433B5
@@6:	les	bx, dword ptr [bp+4]	;@433BA
	cmp	byte ptr es:[bx], 0	;@433BD
	jne	@@10	;@433C1
	cmp	byte ptr [bp-7], 2Eh	;@433C3
	jne	@@7	;@433C7
	push	cs	;@433C9
	call	RESET_WARNINGS_TO_DEFAULT_O103	;@433CA
	jmp	short @@16	;@433CD
@@7:	xor	si, si	;@433CF
	mov	word ptr [bp-2], ds	;@433D1
	mov	word ptr [bp-4], 8D9h	;@433D4
	jmp	short @@9	;@433D9
@@8:	mov	al, byte ptr [bp-6]	;@433DB
	mov	byte ptr [si+6656h], al	;@433DE
	add	word ptr [bp-4], 4	;@433E2
	inc	si	;@433E6
@@9:	les	bx, dword ptr [bp-4]	;@433E7
	cmp	byte ptr es:[bx], 0	;@433EA
	jne	@@8	;@433EE
	jmp	short @@16	;@433F0
@@10:	xor	si, si	;@433F2
	mov	word ptr [bp-2], ds	;@433F4
	mov	word ptr [bp-4], 8D9h	;@433F7
	jmp	short @@15	;@433FC
@@11:	les	bx, dword ptr [bp+4]	;@433FE
	mov	al, byte ptr es:[bx]	;@43401
	les	bx, dword ptr [bp-4]	;@43404
	cmp	al, byte ptr es:[bx]	;@43407
	jne	@@14	;@4340A
	les	bx, dword ptr [bp+4]	;@4340C
	mov	al, byte ptr es:[bx+1]	;@4340F
	les	bx, dword ptr [bp-4]	;@43413
	cmp	al, byte ptr es:[bx+1]	;@43416
	jne	@@14	;@4341A
	les	bx, dword ptr [bp+4]	;@4341C
	mov	al, byte ptr es:[bx+2]	;@4341F
	les	bx, dword ptr [bp-4]	;@43423
	cmp	al, byte ptr es:[bx+2]	;@43426
	jne	@@14	;@4342A
	cmp	byte ptr [bp-7], 2Eh	;@4342C
	jne	@@12	;@43430
	mov	al, byte ptr es:[bx+3]	;@43432
	jmp	short @@13	;@43436
@@12:	mov	al, byte ptr [bp-6]	;@43438
@@13:	mov	byte ptr [si+6656h], al	;@4343B
@@14:	add	word ptr [bp-4], 4	;@4343F
	inc	si	;@43443
@@15:	les	bx, dword ptr [bp-4]	;@43444
	cmp	byte ptr es:[bx], 0	;@43447
	jne	@@11	;@4344B
@@16:	mov	ax, 1	;@4344D
@@17:	pop	si	;@43450
	mov	sp, bp	;@43451
	pop	bp	;@43453
	dec	bp	;@43454
	ret	6	;@43455
RESTORE_OPTION_DEFAULT:	inc	bp	;@43458
	push	bp	;@43459
	mov	bp, sp	;@4345A
	push	si	;@4345C
	push	di	;@4345D
	mov	si, word ptr [bp+8]	;@4345E
	cmp	word ptr ds:[1504h], 0	;@43461
	jne	@@1	;@43466
	xor	ax, ax	;@43468
	jmp	short @@2	;@4346A
@@1:	mov	ax, word ptr [si+4]	;@4346C
	sub	ax, 170Eh	;@4346F
	mov	di, ax	;@43472
	mov	bx, word ptr [si+4]	;@43474
	mov	al, byte ptr [bx]	;@43477
	mov	byte ptr [di-7C46h], al	;@43479
	mov	ax, 1	;@4347D
@@2:	pop	di	;@43480
	pop	si	;@43481
	pop	bp	;@43482
	dec	bp	;@43483
	ret	6	;@43484
HANDLE_SUBTABLE_OPTION:	inc	bp	;@43487
	push	bp	;@43488
	mov	bp, sp	;@43489
	push	si	;@4348B
	mov	si, word ptr [bp+8]	;@4348C
	push	word ptr [si+4]	;@4348F
	push	word ptr [bp+6]	;@43492
	push	word ptr [bp+4]	;@43495
	call	DISPATCH_OPTION_TABLE	;@43498
	pop	si	;@4349B
	pop	bp	;@4349C
	dec	bp	;@4349D
	ret	6	;@4349E
SET_OPTION_VALUE:	inc	bp	;@434A1
	push	bp	;@434A2
	mov	bp, sp	;@434A3
	push	si	;@434A5
	mov	si, word ptr [bp+8]	;@434A6
	mov	al, byte ptr [si+6]	;@434A9
	mov	bx, word ptr [si+4]	;@434AC
	mov	byte ptr [bx], al	;@434AF
	mov	ax, 1	;@434B1
	pop	si	;@434B4
	pop	bp	;@434B5
	dec	bp	;@434B6
	ret	6	;@434B7
IGNORE_OPTION:	inc	bp	;@434BA
	push	bp	;@434BB
	mov	bp, sp	;@434BC
	mov	ax, 1	;@434BE
	pop	bp	;@434C1
	dec	bp	;@434C2
	ret	6	;@434C3
SET_STRING_OPTION:	inc	bp	;@434C6
	push	bp	;@434C7
	mov	bp, sp	;@434C8
	sub	sp, 4	;@434CA
	push	si	;@434CD
	mov	si, word ptr [bp+8]	;@434CE
	push	word ptr [bp+6]	;@434D1
	push	word ptr [bp+4]	;@434D4
	call	far ptr PM_0A764	;@434D7
	inc	ax	;@434DC
	push	ax	;@434DD
	call	far ptr PM_0061F	;@434DE
	mov	word ptr [bp-2], dx	;@434E3
	mov	word ptr [bp-4], ax	;@434E6
	push	word ptr [bp-2]	;@434E9
	push	word ptr [bp-4]	;@434EC
	push	word ptr [bp+6]	;@434EF
	push	word ptr [bp+4]	;@434F2
	call	far ptr PM_0AAA4	;@434F5
	mov	bx, word ptr [si+4]	;@434FA
	mov	ax, word ptr [bp-2]	;@434FD
	mov	dx, word ptr [bp-4]	;@43500
	mov	word ptr [bx+2], ax	;@43503
	mov	word ptr [bx], dx	;@43506
	mov	ax, 1	;@43508
	pop	si	;@4350B
	mov	sp, bp	;@4350C
	pop	bp	;@4350E
	dec	bp	;@4350F
	ret	6	;@43510
SET_BYTE_NUMBER_OPTION:	inc	bp	;@43513
	push	bp	;@43514
	mov	bp, sp	;@43515
	dec	sp	;@43517
	dec	sp	;@43518
	push	si	;@43519
	mov	si, word ptr [bp+8]	;@4351A
	les	bx, dword ptr [bp+4]	;@4351D
	mov	al, byte ptr es:[bx]	;@43520
	cbw	;@43523
	mov	bx, ax	;@43524
	mov	al, byte ptr [bx+5BA1h]	;@43526
	cbw	;@4352A
	test	ax, 2	;@4352B
	jne	@@2	;@4352E
@@1:	xor	ax, ax	;@43530
	jmp	short @@4	;@43532
@@2:	push	word ptr [bp+6]	;@43534
	push	word ptr [bp+4]	;@43537
	call	far ptr PM_0613B	;@4353A
	mov	word ptr [bp-2], ax	;@4353F
	mov	ax, word ptr [si+6]	;@43542
	cmp	ax, word ptr [bp-2]	;@43545
	jae	@@3	;@43548
	jmp	@@1	;@4354A
@@3:	push	word ptr [bp+6]	;@4354C
	push	word ptr [bp+4]	;@4354F
	call	far ptr PM_0613B	;@43552
	mov	bx, word ptr [si+4]	;@43557
	mov	byte ptr [bx], al	;@4355A
	mov	ax, 1	;@4355C
@@4:	pop	si	;@4355F
	mov	sp, bp	;@43560
	pop	bp	;@43562
	dec	bp	;@43563
	ret	6	;@43564
SET_INT_NUMBER_OPTION:	inc	bp	;@43567
	push	bp	;@43568
	mov	bp, sp	;@43569
	dec	sp	;@4356B
	dec	sp	;@4356C
	push	si	;@4356D
	mov	si, word ptr [bp+8]	;@4356E
	les	bx, dword ptr [bp+4]	;@43571
	mov	al, byte ptr es:[bx]	;@43574
	cbw	;@43577
	mov	bx, ax	;@43578
	mov	al, byte ptr [bx+5BA1h]	;@4357A
	cbw	;@4357E
	test	ax, 2	;@4357F
	jne	@@2	;@43582
@@1:	xor	ax, ax	;@43584
	jmp	short @@4	;@43586
@@2:	push	word ptr [bp+6]	;@43588
	push	word ptr [bp+4]	;@4358B
	call	far ptr PM_0613B	;@4358E
	mov	word ptr [bp-2], ax	;@43593
	mov	ax, word ptr [si+6]	;@43596
	cmp	ax, word ptr [bp-2]	;@43599
	jae	@@3	;@4359C
	jmp	@@1	;@4359E
@@3:	push	word ptr [bp+6]	;@435A0
	push	word ptr [bp+4]	;@435A3
	call	far ptr PM_0613B	;@435A6
	mov	bx, word ptr [si+4]	;@435AB
	mov	word ptr [bx], ax	;@435AE
	mov	ax, 1	;@435B0
@@4:	pop	si	;@435B3
	mov	sp, bp	;@435B4
	pop	bp	;@435B6
	dec	bp	;@435B7
	ret	6	;@435B8
ADD_NAME_LIST_OPTION:	inc	bp	;@435BB
	push	bp	;@435BC
	mov	bp, sp	;@435BD
	sub	sp, 4	;@435BF
	les	bx, dword ptr [bp+4]	;@435C2
	cmp	byte ptr es:[bx], 2Dh	;@435C5
	jne	@@1	;@435C9
	cmp	byte ptr es:[bx+1], 0	;@435CB
	jne	@@1	;@435D0
	mov	word ptr ds:[2476h], 0	;@435D2
	mov	word ptr ds:[2474h], 0	;@435D8
	jmp	short @@4	;@435DE
@@1:	push	word ptr [bp+6]	;@435E0
	push	word ptr [bp+4]	;@435E3
	call	far ptr PM_0A764	;@435E6
	add	ax, 5	;@435EB
	push	ax	;@435EE
	call	far ptr PM_0061F	;@435EF
	mov	word ptr [bp-2], dx	;@435F4
	mov	word ptr [bp-4], ax	;@435F7
	mov	ax, word ptr ds:[2474h]	;@435FA
	or	ax, word ptr ds:[2476h]	;@435FD
	je	@@2	;@43601
	les	bx, dword ptr ds:[2478h]	;@43603
	mov	ax, word ptr [bp-2]	;@43607
	mov	dx, word ptr [bp-4]	;@4360A
	mov	word ptr es:[bx+2], ax	;@4360D
	mov	word ptr es:[bx], dx	;@43611
	jmp	short @@3	;@43614
@@2:	mov	ax, word ptr [bp-2]	;@43616
	mov	dx, word ptr [bp-4]	;@43619
	mov	word ptr ds:[2476h], ax	;@4361C
	mov	word ptr ds:[2474h], dx	;@4361F
@@3:	mov	ax, word ptr [bp-2]	;@43623
	mov	dx, word ptr [bp-4]	;@43626
	mov	word ptr ds:[247Ah], ax	;@43629
	mov	word ptr ds:[2478h], dx	;@4362C
	les	bx, dword ptr [bp-4]	;@43630
	mov	word ptr es:[bx+2], 0	;@43633
	mov	word ptr es:[bx], 0	;@43639
	mov	ax, word ptr [bp-4]	;@4363E
	add	ax, 4	;@43641
	push	word ptr [bp-2]	;@43644
	push	ax	;@43647
	push	word ptr [bp+6]	;@43648
	push	word ptr [bp+4]	;@4364B
	call	far ptr PM_0AAA4	;@4364E
@@4:	mov	ax, 1	;@43653
	mov	sp, bp	;@43656
	pop	bp	;@43658
	dec	bp	;@43659
	ret	6	;@4365A
HANDLE_CPP_EXT_OPTION:	inc	bp	;@4365D
	push	bp	;@4365E
	mov	bp, sp	;@4365F
	push	si	;@43661
	mov	byte ptr ds:[1782h], 1	;@43662
	push	ds	;@43667
	mov	ax, 1519h	;@43668
	push	ax	;@4366B
	push	ds	;@4366C
	mov	ax, 1F34h	;@4366D
	push	ax	;@43670
	call	far ptr PM_0AAA4	;@43671
	les	bx, dword ptr [bp+4]	;@43676
	cmp	byte ptr es:[bx], 0	;@43679
	jne	@@1	;@4367D
	jmp	short @@8	;@4367F
@@1:	les	bx, dword ptr [bp+4]	;@43681
	cmp	byte ptr es:[bx], 2Dh	;@43684
	jne	@@2	;@43688
	mov	byte ptr ds:[1782h], 0	;@4368A
	inc	word ptr [bp+4]	;@4368F
	les	bx, dword ptr [bp+4]	;@43692
	cmp	byte ptr es:[bx], 0	;@43695
	jne	@@2	;@43699
	jmp	short @@8	;@4369B
@@2:	les	bx, dword ptr [bp+4]	;@4369D
	cmp	byte ptr es:[bx], 2Eh	;@436A0
	jne	@@3	;@436A4
	inc	word ptr [bp+4]	;@436A6
@@3:	mov	si, 151Ah	;@436A9
	jmp	short @@6	;@436AC
@@4:	cmp	si, 151Dh	;@436AE
	jae	@@5	;@436B2
	les	bx, dword ptr [bp+4]	;@436B4
	mov	al, byte ptr es:[bx]	;@436B7
	mov	byte ptr [si], al	;@436BA
	inc	si	;@436BC
@@5:	inc	word ptr [bp+4]	;@436BD
@@6:	les	bx, dword ptr [bp+4]	;@436C0
	cmp	byte ptr es:[bx], 0	;@436C3
	jne	@@4	;@436C7
	mov	ax, ds	;@436C9
	mov	dx, ds	;@436CB
	cmp	ax, dx	;@436CD
	jne	@@7	;@436CF
	cmp	si, 151Ah	;@436D1
	jne	@@7	;@436D5
	dec	si	;@436D7
@@7:	mov	byte ptr [si], 0	;@436D8
@@8:	mov	ax, 1	;@436DB
	pop	si	;@436DE
	pop	bp	;@436DF
	dec	bp	;@436E0
	ret	6	;@436E1
BCC_SET_OPTION_LIBRARY:	inc	bp	;@436E4
	push	bp	;@436E5
	mov	bp, sp	;@436E6
	dec	sp	;@436E8
	dec	sp	;@436E9
	push	si	;@436EA
	les	bx, dword ptr [bp+4]	;@436EB
	cmp	byte ptr es:[bx], 2Dh	;@436EE
	je	@@1	;@436F2
	jmp	@@17	;@436F4
@@1:	cmp	byte ptr es:[bx+1], 0	;@436F7
	je	@@2	;@436FC
	jmp	@@17	;@436FE
@@2:	push	ds	;@43701
	mov	ax, 24E4h	;@43702
	push	ax	;@43705
	xor	ax, ax	;@43706
	push	ax	;@43708
	mov	ax, 3Eh	;@43709
	push	ax	;@4370C
	call	far ptr PM_0AA35	;@4370D
	push	ds	;@43712
	mov	ax, 84C0h	;@43713
	push	ax	;@43716
	xor	ax, ax	;@43717
	push	ax	;@43719
	mov	ax, 1Ah	;@4371A
	push	ax	;@4371D
	call	far ptr PM_0AA35	;@4371E
	push	ds	;@43723
	mov	ax, 84DAh	;@43724
	push	ax	;@43727
	xor	ax, ax	;@43728
	push	ax	;@4372A
	mov	ax, 1Ah	;@4372B
	push	ax	;@4372E
	call	far ptr PM_0AA35	;@4372F
	jmp	@@18	;@43734
@@3:	mov	word ptr [bp-2], 1	;@43737
	les	bx, dword ptr [bp+4]	;@4373C
	cmp	byte ptr es:[bx], 2Dh	;@4373F
	jne	@@4	;@43743
	mov	word ptr [bp-2], 0	;@43745
	inc	word ptr [bp+4]	;@4374A
@@4:	les	bx, dword ptr [bp+4]	;@4374D
	mov	al, byte ptr es:[bx]	;@43750
	cbw	;@43753
	mov	bx, ax	;@43754
	mov	al, byte ptr [bx+5BA1h]	;@43756
	cbw	;@4375A
	test	ax, 0Eh	;@4375B
	jne	@@5	;@4375E
	xor	ax, ax	;@43760
	jmp	@@19	;@43762
@@5:	les	bx, dword ptr [bp+4]	;@43765
	mov	al, byte ptr es:[bx]	;@43768
	cbw	;@4376B
	mov	bx, ax	;@4376C
	test	byte ptr [bx+5BA1h], 0Ch	;@4376E
	jne	@@6	;@43773
	jmp	@@13	;@43775
@@6:	mov	bx, word ptr [bp+4]	;@43778
	cmp	byte ptr es:[bx], 79h	;@4377B
	jne	@@8	;@4377F
	inc	word ptr [bp+4]	;@43781
	les	bx, dword ptr [bp+4]	;@43784
	mov	al, byte ptr es:[bx]	;@43787
	cbw	;@4378A
	mov	bx, ax	;@4378B
	test	byte ptr [bx+5BA1h], 0Ch	;@4378D
	je	@@7	;@43792
	mov	bx, word ptr [bp+4]	;@43794
	mov	al, byte ptr es:[bx]	;@43797
	cbw	;@4379A
	push	ax	;@4379B
	call	far ptr PM_0A76F	;@4379C
	mov	dl, byte ptr [bp-2]	;@437A1
	mov	bx, ax	;@437A4
	mov	byte ptr [bx-7BA1h], dl	;@437A6
	jmp	@@16	;@437AA
@@7:	jmp	@@16	;@437AD
@@8:	les	bx, dword ptr [bp+4]	;@437B0
	cmp	byte ptr es:[bx], 54h	;@437B3
	jne	@@10	;@437B7
	inc	word ptr [bp+4]	;@437B9
	les	bx, dword ptr [bp+4]	;@437BC
	mov	al, byte ptr es:[bx]	;@437BF
	cbw	;@437C2
	mov	bx, ax	;@437C3
	test	byte ptr [bx+5BA1h], 0Ch	;@437C5
	je	@@9	;@437CA
	mov	bx, word ptr [bp+4]	;@437CC
	mov	al, byte ptr es:[bx]	;@437CF
	cbw	;@437D2
	push	ax	;@437D3
	call	far ptr PM_0A76F	;@437D4
	mov	dl, byte ptr [bp-2]	;@437D9
	mov	bx, ax	;@437DC
	mov	byte ptr [bx-7B87h], dl	;@437DE
@@9:	jmp	short @@16	;@437E2
@@10:	les	bx, dword ptr [bp+4]	;@437E4
	mov	al, byte ptr es:[bx]	;@437E7
	cbw	;@437EA
	mov	bx, ax	;@437EB
	test	byte ptr [bx+5BA1h], 8	;@437ED
	je	@@11	;@437F2
	mov	ax, 61h	;@437F4
	jmp	short @@12	;@437F7
@@11:	mov	ax, 27h	;@437F9
@@12:	les	bx, dword ptr [bp+4]	;@437FC
	push	ax	;@437FF
	mov	al, byte ptr es:[bx]	;@43800
	cbw	;@43803
	pop	dx	;@43804
	sub	ax, dx	;@43805
	jmp	short @@14	;@43807
@@13:	les	bx, dword ptr [bp+4]	;@43809
	mov	al, byte ptr es:[bx]	;@4380C
	cbw	;@4380F
	add	ax, 4	;@43810
@@14:	mov	si, ax	;@43813
	mov	al, byte ptr [bp-2]	;@43815
	mov	byte ptr [si+24E4h], al	;@43818
	cmp	byte ptr ds:[24F0h], 0	;@4381C
	jne	@@15	;@43821
	cmp	byte ptr ds:[24F6h], 0	;@43823
	je	@@16	;@43828
@@15:	mov	byte ptr ds:[24FBh], 0	;@4382A
@@16:	inc	word ptr [bp+4]	;@4382F
@@17:	les	bx, dword ptr [bp+4]	;@43832
	cmp	byte ptr es:[bx], 0	;@43835
	je	@@18	;@43839
	jmp	@@3	;@4383B
@@18:	mov	ax, 1	;@4383E
@@19:	pop	si	;@43841
	mov	sp, bp	;@43842
	pop	bp	;@43844
	dec	bp	;@43845
	ret	6	;@43846
DEFINE_MACROS_OPTION:	inc	bp	;@43849
	push	bp	;@4384A
	mov	bp, sp	;@4384B
	sub	sp, 0Ch	;@4384D
	mov	ax, word ptr [bp+6]	;@43850
	mov	dx, word ptr [bp+4]	;@43853
	mov	word ptr [bp-0Ah], ax	;@43856
	mov	word ptr [bp-0Ch], dx	;@43859
	jmp	@@10	;@4385C
@@1:	les	bx, dword ptr [bp-0Ch]	;@4385F
	cmp	byte ptr es:[bx], 3Bh	;@43862
	jne	@@2	;@43866
	mov	byte ptr es:[bx], 0	;@43868
	inc	word ptr [bp-0Ch]	;@4386C
	jmp	short @@5	;@4386F
@@2:	les	bx, dword ptr [bp-0Ch]	;@43871
	cmp	byte ptr es:[bx], 5Ch	;@43874
	jne	@@3	;@43878
	cmp	byte ptr es:[bx+1], 0	;@4387A
	je	@@3	;@4387F
	add	word ptr [bp-0Ch], 2	;@43881
	jmp	short @@4	;@43885
@@3:	inc	word ptr [bp-0Ch]	;@43887
@@4:	les	bx, dword ptr [bp-0Ch]	;@4388A
	cmp	byte ptr es:[bx], 0	;@4388D
	jne	@@1	;@43891
@@5:	mov	word ptr [bp-6], ds	;@43893
	mov	word ptr [bp-8], 1D20h	;@43896
	mov	ax, word ptr [bp+6]	;@4389B
	mov	dx, word ptr [bp+4]	;@4389E
	mov	word ptr [bp-2], ax	;@438A1
	mov	word ptr [bp-4], dx	;@438A4
	jmp	short @@8	;@438A7
@@6:	les	bx, dword ptr [bp+4]	;@438A9
	cmp	byte ptr es:[bx], 3Dh	;@438AC
	jne	@@7	;@438B0
	mov	byte ptr es:[bx], 0	;@438B2
	inc	word ptr [bp+4]	;@438B6
	mov	ax, word ptr [bp+6]	;@438B9
	mov	dx, word ptr [bp+4]	;@438BC
	mov	word ptr [bp-6], ax	;@438BF
	mov	word ptr [bp-8], dx	;@438C2
	jmp	short @@9	;@438C5
@@7:	inc	word ptr [bp+4]	;@438C7
@@8:	les	bx, dword ptr [bp+4]	;@438CA
	cmp	byte ptr es:[bx], 0	;@438CD
	jne	@@6	;@438D1
@@9:	push	word ptr [bp-2]	;@438D3
	push	word ptr [bp-4]	;@438D6
	push	word ptr [bp-6]	;@438D9
	push	word ptr [bp-8]	;@438DC
	nop	;@438DF
	push	cs	;@438E0
	call	ADD_COMMAND_LINE_MACRO_O103	;@438E1
	mov	ax, word ptr [bp-0Ah]	;@438E4
	mov	dx, word ptr [bp-0Ch]	;@438E7
	mov	word ptr [bp+6], ax	;@438EA
	mov	word ptr [bp+4], dx	;@438ED
@@10:	les	bx, dword ptr [bp-0Ch]	;@438F0
	cmp	byte ptr es:[bx], 0	;@438F3
	je	@@11	;@438F7
	jmp	@@1	;@438F9
@@11:	mov	ax, 1	;@438FC
	mov	sp, bp	;@438FF
	pop	bp	;@43901
	dec	bp	;@43902
	ret	6	;@43903
UNDEFINE_MACRO_OPTION:	inc	bp	;@43906
	push	bp	;@43907
	mov	bp, sp	;@43908
	push	word ptr [bp+6]	;@4390A
	push	word ptr [bp+4]	;@4390D
	nop	;@43910
	push	cs	;@43911
	call	REMOVE_COMMAND_LINE_MACRO_O103	;@43912
	mov	ax, 1	;@43915
	pop	bp	;@43918
	dec	bp	;@43919
	ret	6	;@4391A
BCC_SET_OPTION_INCLUDE:	inc	bp	;@4391D
	push	bp	;@4391E
	mov	bp, sp	;@4391F
	push	word ptr [bp+6]	;@43921
	push	word ptr [bp+4]	;@43924
	push	ds	;@43927
	mov	ax, 8394h	;@43928
	push	ax	;@4392B
	call	BCC_ADD_PATHS	;@4392C
	mov	word ptr ds:[1778h], ds	;@4392F
	mov	word ptr ds:[1776h], 1DF5h	;@43933
	mov	ax, 1	;@43939
	pop	bp	;@4393C
	dec	bp	;@4393D
	ret	6	;@4393E
BCC_SET_OPTION_LIBRARY_PATH:	inc	bp	;@43941
	push	bp	;@43942
	mov	bp, sp	;@43943
	push	word ptr [bp+6]	;@43945
	push	word ptr [bp+4]	;@43948
	push	ds	;@4394B
	mov	ax, 7A5Eh	;@4394C
	push	ax	;@4394F
	call	BCC_ADD_PATHS	;@43950
	mov	ax, 1	;@43953
	pop	bp	;@43956
	dec	bp	;@43957
	ret	6	;@43958
BCC_ADD_PATHS:	inc	bp	;@4395B
	push	bp	;@4395C
	mov	bp, sp	;@4395D
	sub	sp, 8	;@4395F
	mov	ax, word ptr [bp+0Ah]	;@43962
	mov	dx, word ptr [bp+8]	;@43965
	mov	word ptr [bp-6], ax	;@43968
	mov	word ptr [bp-8], dx	;@4396B
	jmp	short @@5	;@4396E
@@1:	inc	word ptr [bp-8]	;@43970
@@2:	les	bx, dword ptr [bp-8]	;@43973
	cmp	byte ptr es:[bx], 0	;@43976
	je	@@3	;@4397A
	cmp	byte ptr es:[bx], 3Bh	;@4397C
	jne	@@1	;@43980
@@3:	les	bx, dword ptr [bp-8]	;@43982
	cmp	byte ptr es:[bx], 0	;@43985
	je	@@4	;@43989
	mov	byte ptr es:[bx], 0	;@4398B
	inc	word ptr [bp-8]	;@4398F
@@4:	mov	ax, 0Ah	;@43992
	push	ax	;@43995
	call	far ptr PM_0061F	;@43996
	mov	word ptr [bp-2], dx	;@4399B
	mov	word ptr [bp-4], ax	;@4399E
	push	word ptr [bp+0Ah]	;@439A1
	push	word ptr [bp+8]	;@439A4
	call	BCC_COPY_PATH	;@439A7
	les	bx, dword ptr [bp-4]	;@439AA
	mov	word ptr es:[bx+8], dx	;@439AD
	mov	word ptr es:[bx+6], ax	;@439B1
	les	bx, dword ptr [bp+4]	;@439B5
	mov	ax, word ptr es:[bx+2]	;@439B8
	mov	dx, word ptr es:[bx]	;@439BC
	les	bx, dword ptr [bp-4]	;@439BF
	mov	word ptr es:[bx+4], ax	;@439C2
	mov	word ptr es:[bx+2], dx	;@439C6
	les	bx, dword ptr [bp+4]	;@439CA
	mov	ax, word ptr [bp-2]	;@439CD
	mov	dx, word ptr [bp-4]	;@439D0
	mov	word ptr es:[bx+2], ax	;@439D3
	mov	word ptr es:[bx], dx	;@439D7
	mov	ax, word ptr [bp-6]	;@439DA
	mov	dx, word ptr [bp-8]	;@439DD
	mov	word ptr [bp+0Ah], ax	;@439E0
	mov	word ptr [bp+8], dx	;@439E3
@@5:	les	bx, dword ptr [bp+8]	;@439E6
	cmp	byte ptr es:[bx], 0	;@439E9
	jne	@@2	;@439ED
	mov	sp, bp	;@439EF
	pop	bp	;@439F1
	dec	bp	;@439F2
	ret	8	;@439F3
ADD_COMMAND_LINE_MACRO_O103:	push	bp	;@439F6
	mov	bp, sp	;@439F7
	sub	sp, 0Ch	;@439F9
	mov	ax, word ptr ds:[8392h]	;@439FC
	mov	dx, word ptr ds:[8390h]	;@439FF
	jmp	@@6	;@43A03
@@1:	push	word ptr [bp+0Ch]	;@43A06
	push	word ptr [bp+0Ah]	;@43A09
	mov	ax, word ptr [bp-4]	;@43A0C
	add	ax, 4	;@43A0F
	push	word ptr [bp-2]	;@43A12
	push	ax	;@43A15
	call	far ptr PM_0A709	;@43A16
	or	ax, ax	;@43A1B
	jne	@@5	;@43A1D
	mov	ax, word ptr [bp-2]	;@43A1F
	mov	dx, word ptr [bp-4]	;@43A22
	add	dx, 4	;@43A25
	mov	word ptr [bp-6], ax	;@43A28
	mov	word ptr [bp-8], dx	;@43A2B
	push	word ptr [bp-6]	;@43A2E
	push	word ptr [bp-8]	;@43A31
	call	far ptr PM_0A764	;@43A34
	inc	ax	;@43A39
	add	word ptr [bp-8], ax	;@43A3A
	mov	ax, word ptr [bp+8]	;@43A3D
	mov	dx, word ptr [bp+6]	;@43A40
	mov	word ptr [bp-0Ah], ax	;@43A43
	mov	word ptr [bp-0Ch], dx	;@43A46
	jmp	short @@3	;@43A49
@@2:	inc	word ptr [bp-8]	;@43A4B
	inc	word ptr [bp-0Ch]	;@43A4E
@@3:	les	bx, dword ptr [bp-8]	;@43A51
	mov	al, byte ptr es:[bx]	;@43A54
	les	bx, dword ptr [bp-0Ch]	;@43A57
	cmp	al, byte ptr es:[bx]	;@43A5A
	je	@@2	;@43A5D
	les	bx, dword ptr [bp-8]	;@43A5F
	cmp	byte ptr es:[bx], 0FBh	;@43A62
	jne	@@4	;@43A66
	cmp	byte ptr es:[bx+1], 0	;@43A68
	jne	@@4	;@43A6D
	les	bx, dword ptr [bp-0Ch]	;@43A6F
	cmp	byte ptr es:[bx], 0	;@43A72
	jne	@@4	;@43A76
	jmp	@@10	;@43A78
@@4:	push	word ptr [bp+0Ch]	;@43A7B
	push	word ptr [bp+0Ah]	;@43A7E
	mov	ax, 16Dh	;@43A81
	push	ax	;@43A84
	call	far ptr PM_0067F	;@43A85
	add	sp, 6	;@43A8A
	jmp	@@10	;@43A8D
@@5:	les	bx, dword ptr [bp-4]	;@43A90
	mov	ax, word ptr es:[bx+2]	;@43A93
	mov	dx, word ptr es:[bx]	;@43A97
@@6:	mov	word ptr [bp-2], ax	;@43A9A
	mov	word ptr [bp-4], dx	;@43A9D
	mov	ax, word ptr [bp-4]	;@43AA0
	or	ax, word ptr [bp-2]	;@43AA3
	je	@@7	;@43AA6
	jmp	@@1	;@43AA8
@@7:	push	word ptr [bp+0Ch]	;@43AAB
	push	word ptr [bp+0Ah]	;@43AAE
	call	far ptr PM_0A764	;@43AB1
	push	ax	;@43AB6
	push	word ptr [bp+8]	;@43AB7
	push	word ptr [bp+6]	;@43ABA
	call	far ptr PM_0A764	;@43ABD
	pop	dx	;@43AC2
	add	dx, ax	;@43AC3
	add	dx, 7	;@43AC5
	push	dx	;@43AC8
	call	far ptr PM_0061F	;@43AC9
	mov	word ptr [bp-2], dx	;@43ACE
	mov	word ptr [bp-4], ax	;@43AD1
	mov	ax, word ptr [bp-2]	;@43AD4
	mov	dx, word ptr [bp-4]	;@43AD7
	add	dx, 4	;@43ADA
	mov	word ptr [bp-6], ax	;@43ADD
	mov	word ptr [bp-8], dx	;@43AE0
	push	word ptr [bp-6]	;@43AE3
	push	word ptr [bp-8]	;@43AE6
	push	word ptr [bp+0Ch]	;@43AE9
	push	word ptr [bp+0Ah]	;@43AEC
	call	far ptr PM_0AAA4	;@43AEF
	push	word ptr [bp-6]	;@43AF4
	push	word ptr [bp-8]	;@43AF7
	call	far ptr PM_0A764	;@43AFA
	inc	ax	;@43AFF
	add	word ptr [bp-8], ax	;@43B00
	push	word ptr [bp-6]	;@43B03
	push	word ptr [bp-8]	;@43B06
	push	word ptr [bp+8]	;@43B09
	push	word ptr [bp+6]	;@43B0C
	call	far ptr PM_0AAA4	;@43B0F
	push	word ptr [bp-6]	;@43B14
	push	word ptr [bp-8]	;@43B17
	call	far ptr PM_0A764	;@43B1A
	add	word ptr [bp-8], ax	;@43B1F
	les	bx, dword ptr [bp-8]	;@43B22
	mov	byte ptr es:[bx], 0FBh	;@43B25
	inc	word ptr [bp-8]	;@43B29
	les	bx, dword ptr [bp-8]	;@43B2C
	mov	byte ptr es:[bx], 0	;@43B2F
	mov	ax, word ptr ds:[8390h]	;@43B33
	or	ax, word ptr ds:[8392h]	;@43B36
	je	@@8	;@43B3A
	les	bx, dword ptr ds:[838Ch]	;@43B3C
	mov	ax, word ptr [bp-2]	;@43B40
	mov	dx, word ptr [bp-4]	;@43B43
	mov	word ptr es:[bx+2], ax	;@43B46
	mov	word ptr es:[bx], dx	;@43B4A
	jmp	short @@9	;@43B4D
@@8:	mov	ax, word ptr [bp-2]	;@43B4F
	mov	dx, word ptr [bp-4]	;@43B52
	mov	word ptr ds:[8392h], ax	;@43B55
	mov	word ptr ds:[8390h], dx	;@43B58
@@9:	mov	ax, word ptr [bp-2]	;@43B5C
	mov	dx, word ptr [bp-4]	;@43B5F
	mov	word ptr ds:[838Eh], ax	;@43B62
	mov	word ptr ds:[838Ch], dx	;@43B65
	les	bx, dword ptr [bp-4]	;@43B69
	mov	word ptr es:[bx+2], 0	;@43B6C
	mov	word ptr es:[bx], 0	;@43B72
@@10:	mov	sp, bp	;@43B77
	pop	bp	;@43B79
	retf	8	;@43B7A
REMOVE_COMMAND_LINE_MACRO_O103:	push	bp	;@43B7D
	mov	bp, sp	;@43B7E
	sub	sp, 8	;@43B80
	mov	word ptr [bp-6], 0	;@43B83
	mov	word ptr [bp-8], 0	;@43B88
	mov	ax, word ptr ds:[8392h]	;@43B8D
	mov	dx, word ptr ds:[8390h]	;@43B90
	jmp	short @@4	;@43B94
@@1:	push	word ptr [bp+8]	;@43B96
	push	word ptr [bp+6]	;@43B99
	mov	ax, word ptr [bp-4]	;@43B9C
	add	ax, 4	;@43B9F
	push	word ptr [bp-2]	;@43BA2
	push	ax	;@43BA5
	call	far ptr PM_0A709	;@43BA6
	or	ax, ax	;@43BAB
	jne	@@3	;@43BAD
	mov	ax, word ptr [bp-8]	;@43BAF
	or	ax, word ptr [bp-6]	;@43BB2
	je	@@2	;@43BB5
	les	bx, dword ptr [bp-4]	;@43BB7
	mov	ax, word ptr es:[bx+2]	;@43BBA
	mov	dx, word ptr es:[bx]	;@43BBE
	les	bx, dword ptr [bp-8]	;@43BC1
	mov	word ptr es:[bx+2], ax	;@43BC4
	mov	word ptr es:[bx], dx	;@43BC8
	jmp	short @@5	;@43BCB
@@2:	les	bx, dword ptr [bp-4]	;@43BCD
	mov	ax, word ptr es:[bx+2]	;@43BD0
	mov	dx, word ptr es:[bx]	;@43BD4
	mov	word ptr ds:[8392h], ax	;@43BD7
	mov	word ptr ds:[8390h], dx	;@43BDA
	jmp	short @@5	;@43BDE
@@3:	mov	ax, word ptr [bp-2]	;@43BE0
	mov	dx, word ptr [bp-4]	;@43BE3
	mov	word ptr [bp-6], ax	;@43BE6
	mov	word ptr [bp-8], dx	;@43BE9
	les	bx, dword ptr [bp-4]	;@43BEC
	mov	ax, word ptr es:[bx+2]	;@43BEF
	mov	dx, word ptr es:[bx]	;@43BF3
@@4:	mov	word ptr [bp-2], ax	;@43BF6
	mov	word ptr [bp-4], dx	;@43BF9
	mov	ax, word ptr [bp-4]	;@43BFC
	or	ax, word ptr [bp-2]	;@43BFF
	jne	@@1	;@43C02
@@5:	mov	sp, bp	;@43C04
	pop	bp	;@43C06
	retf	4	;@43C07
BCC_REVERSE_PATHS_O103:	push	bp	;@43C0A
	mov	bp, sp	;@43C0B
	sub	sp, 8	;@43C0D
	mov	ax, word ptr ds:[8396h]	;@43C10
	mov	dx, word ptr ds:[8394h]	;@43C13
	mov	word ptr [bp-2], ax	;@43C17
	mov	word ptr [bp-4], dx	;@43C1A
	mov	word ptr ds:[8396h], 0	;@43C1D
	mov	word ptr ds:[8394h], 0	;@43C23
	jmp	short @@2	;@43C29
@@1:	les	bx, dword ptr [bp-4]	;@43C2B
	mov	ax, word ptr es:[bx+4]	;@43C2E
	mov	dx, word ptr es:[bx+2]	;@43C32
	mov	word ptr [bp-6], ax	;@43C36
	mov	word ptr [bp-8], dx	;@43C39
	mov	ax, word ptr ds:[8396h]	;@43C3C
	mov	dx, word ptr ds:[8394h]	;@43C3F
	mov	word ptr es:[bx+4], ax	;@43C43
	mov	word ptr es:[bx+2], dx	;@43C47
	mov	ax, word ptr [bp-2]	;@43C4B
	mov	dx, word ptr [bp-4]	;@43C4E
	mov	word ptr ds:[8396h], ax	;@43C51
	mov	word ptr ds:[8394h], dx	;@43C54
	mov	ax, word ptr [bp-6]	;@43C58
	mov	dx, word ptr [bp-8]	;@43C5B
	mov	word ptr [bp-2], ax	;@43C5E
	mov	word ptr [bp-4], dx	;@43C61
@@2:	mov	ax, word ptr [bp-4]	;@43C64
	or	ax, word ptr [bp-2]	;@43C67
	jne	@@1	;@43C6A
	mov	ax, word ptr ds:[7A60h]	;@43C6C
	mov	dx, word ptr ds:[7A5Eh]	;@43C6F
	mov	word ptr [bp-2], ax	;@43C73
	mov	word ptr [bp-4], dx	;@43C76
	mov	word ptr ds:[7A60h], 0	;@43C79
	mov	word ptr ds:[7A5Eh], 0	;@43C7F
	jmp	short @@4	;@43C85
@@3:	les	bx, dword ptr [bp-4]	;@43C87
	mov	ax, word ptr es:[bx+4]	;@43C8A
	mov	dx, word ptr es:[bx+2]	;@43C8E
	mov	word ptr [bp-6], ax	;@43C92
	mov	word ptr [bp-8], dx	;@43C95
	mov	ax, word ptr ds:[7A60h]	;@43C98
	mov	dx, word ptr ds:[7A5Eh]	;@43C9B
	mov	word ptr es:[bx+4], ax	;@43C9F
	mov	word ptr es:[bx+2], dx	;@43CA3
	mov	ax, word ptr [bp-2]	;@43CA7
	mov	dx, word ptr [bp-4]	;@43CAA
	mov	word ptr ds:[7A60h], ax	;@43CAD
	mov	word ptr ds:[7A5Eh], dx	;@43CB0
	mov	ax, word ptr [bp-6]	;@43CB4
	mov	dx, word ptr [bp-8]	;@43CB7
	mov	word ptr [bp-2], ax	;@43CBA
	mov	word ptr [bp-4], dx	;@43CBD
@@4:	mov	ax, word ptr [bp-4]	;@43CC0
	or	ax, word ptr [bp-2]	;@43CC3
	jne	@@3	;@43CC6
	mov	sp, bp	;@43CC8
	pop	bp	;@43CCA
	retf	;@43CCB
BCC_COPY_PATH:	inc	bp	;@43CCC
	push	bp	;@43CCD
	mov	bp, sp	;@43CCE
	sub	sp, 4	;@43CD0
	push	si	;@43CD3
	push	word ptr [bp+6]	;@43CD4
	push	word ptr [bp+4]	;@43CD7
	call	far ptr PM_0A764	;@43CDA
	mov	dx, word ptr [bp+6]	;@43CDF
	mov	bx, word ptr [bp+4]	;@43CE2
	add	bx, ax	;@43CE5
	mov	word ptr [bp-2], dx	;@43CE7
	mov	word ptr [bp-4], bx	;@43CEA
	mov	ax, word ptr [bp-2]	;@43CED
	mov	dx, word ptr [bp-4]	;@43CF0
	cmp	ax, word ptr [bp+6]	;@43CF3
	jne	@@1	;@43CF6
	cmp	dx, word ptr [bp+4]	;@43CF8
	je	@@2	;@43CFB
@@1:	les	bx, dword ptr [bp-4]	;@43CFD
	cmp	byte ptr es:[bx-1], 2Fh	;@43D00
	je	@@2	;@43D05
	cmp	byte ptr es:[bx-1], 5Ch	;@43D07
	je	@@2	;@43D0C
	cmp	byte ptr es:[bx-1], 3Ah	;@43D0E
	jne	@@3	;@43D13
@@2:	xor	si, si	;@43D15
	jmp	short @@4	;@43D17
@@3:	mov	si, 1	;@43D19
@@4:	push	word ptr [bp+6]	;@43D1C
	push	word ptr [bp+4]	;@43D1F
	call	far ptr PM_0A764	;@43D22
	add	ax, si	;@43D27
	inc	ax	;@43D29
	push	ax	;@43D2A
	call	far ptr PM_0061F	;@43D2B
	mov	word ptr [bp-2], dx	;@43D30
	mov	word ptr [bp-4], ax	;@43D33
	push	word ptr [bp-2]	;@43D36
	push	word ptr [bp-4]	;@43D39
	push	word ptr [bp+6]	;@43D3C
	push	word ptr [bp+4]	;@43D3F
	call	far ptr PM_0AAA4	;@43D42
	or	si, si	;@43D47
	je	@@5	;@43D49
	push	word ptr [bp-2]	;@43D4B
	push	word ptr [bp-4]	;@43D4E
	push	ds	;@43D51
	mov	ax, 1F39h	;@43D52
	push	ax	;@43D55
	call	far ptr PM_0AAD8	;@43D56
@@5:	mov	dx, word ptr [bp-2]	;@43D5B
	mov	ax, word ptr [bp-4]	;@43D5E
	pop	si	;@43D61
	mov	sp, bp	;@43D62
	pop	bp	;@43D64
	dec	bp	;@43D65
	ret	4	;@43D66
OPEN_INCLUDE_FILE_O103:	push	bp	;@43D69
	mov	bp, sp	;@43D6A
	sub	sp, 4	;@43D6C
	mov	ax, word ptr ds:[8396h]	;@43D6F
	mov	dx, word ptr ds:[8394h]	;@43D72
	jmp	short @@3	;@43D76
@@1:	push	ds	;@43D78
	mov	ax, 69BAh	;@43D79
	push	ax	;@43D7C
	les	bx, dword ptr [bp-4]	;@43D7D
	push	word ptr es:[bx+8]	;@43D80
	push	word ptr es:[bx+6]	;@43D84
	call	far ptr PM_0AAA4	;@43D88
	push	ds	;@43D8D
	mov	ax, 69BAh	;@43D8E
	push	ax	;@43D91
	push	word ptr [bp+8]	;@43D92
	push	word ptr [bp+6]	;@43D95
	call	far ptr PM_0AAD8	;@43D98
	push	ds	;@43D9D
	mov	ax, 69BAh	;@43D9E
	push	ax	;@43DA1
	call	far ptr PM_0B723	;@43DA2
	or	ax, ax	;@43DA7
	je	@@2	;@43DA9
	mov	ax, 1	;@43DAB
	jmp	short @@4	;@43DAE
@@2:	les	bx, dword ptr [bp-4]	;@43DB0
	mov	ax, word ptr es:[bx+4]	;@43DB3
	mov	dx, word ptr es:[bx+2]	;@43DB7
@@3:	mov	word ptr [bp-2], ax	;@43DBB
	mov	word ptr [bp-4], dx	;@43DBE
	mov	ax, word ptr [bp-4]	;@43DC1
	or	ax, word ptr [bp-2]	;@43DC4
	jne	@@1	;@43DC7
	xor	ax, ax	;@43DC9
@@4:	mov	sp, bp	;@43DCB
	pop	bp	;@43DCD
	retf	4	;@43DCE
DEFINE_COMMAND_LINE_MACROS_O103:	push	bp	;@43DD1
	mov	bp, sp	;@43DD2
	sub	sp, 8	;@43DD4
	mov	ax, word ptr ds:[8392h]	;@43DD7
	mov	dx, word ptr ds:[8390h]	;@43DDA
	jmp	short @@2	;@43DDE
@@1:	mov	ax, word ptr [bp-2]	;@43DE0
	mov	dx, word ptr [bp-4]	;@43DE3
	add	dx, 4	;@43DE6
	mov	word ptr [bp-6], ax	;@43DE9
	mov	word ptr [bp-8], dx	;@43DEC
	push	word ptr [bp-6]	;@43DEF
	push	word ptr [bp-8]	;@43DF2
	push	word ptr [bp-6]	;@43DF5
	push	word ptr [bp-8]	;@43DF8
	call	far ptr PM_0A764	;@43DFB
	mov	dx, word ptr [bp-8]	;@43E00
	add	dx, ax	;@43E03
	inc	dx	;@43E05
	push	word ptr [bp-6]	;@43E06
	push	dx	;@43E09
	mov	al, 0FFh	;@43E0A
	push	ax	;@43E0C
	xor	ax, ax	;@43E0D
	push	ax	;@43E0F
	call	far ptr PM_0B70A	;@43E10
	les	bx, dword ptr [bp-4]	;@43E15
	mov	ax, word ptr es:[bx+2]	;@43E18
	mov	dx, word ptr es:[bx]	;@43E1C
@@2:	mov	word ptr [bp-2], ax	;@43E1F
	mov	word ptr [bp-4], dx	;@43E22
	mov	ax, word ptr [bp-4]	;@43E25
	or	ax, word ptr [bp-2]	;@43E28
	jne	@@1	;@43E2B
	mov	sp, bp	;@43E2D
	pop	bp	;@43E2F
	retf	;@43E30
HANDLE_EMS_OPTION:	inc	bp	;@43E31
	push	bp	;@43E32
	mov	bp, sp	;@43E33
	sub	sp, 4	;@43E35
	les	bx, dword ptr [bp+4]	;@43E38
	mov	al, byte ptr es:[bx]	;@43E3B
	cbw	;@43E3E
	or	ax, ax	;@43E3F
	je	@@2	;@43E41
	cmp	ax, 2Dh	;@43E43
	je	@@1	;@43E46
	cmp	ax, 3Dh	;@43E48
	je	@@3	;@43E4B
	jmp	short @@6	;@43E4D
@@1:	mov	word ptr ds:[178Ah], 0FFFFh	;@43E4F
	jmp	short @@7	;@43E55
@@2:	mov	word ptr ds:[178Ah], 0	;@43E57
	jmp	short @@7	;@43E5D
@@3:	inc	word ptr [bp+4]	;@43E5F
	les	bx, dword ptr [bp+4]	;@43E62
	mov	al, byte ptr es:[bx]	;@43E65
	cbw	;@43E68
	mov	bx, ax	;@43E69
	test	byte ptr [bx+5BA1h], 2	;@43E6B
	je	@@5	;@43E70
	push	word ptr [bp+6]	;@43E72
	push	word ptr [bp+4]	;@43E75
	call	far ptr PM_0613B	;@43E78
	mov	word ptr [bp-2], dx	;@43E7D
	mov	word ptr [bp-4], ax	;@43E80
	or	ax, word ptr [bp-2]	;@43E83
	je	@@4	;@43E86
	xor	ax, ax	;@43E88
	mov	dx, 10h	;@43E8A
	push	ax	;@43E8D
	push	dx	;@43E8E
	mov	ax, word ptr [bp-2]	;@43E8F
	mov	dx, word ptr [bp-4]	;@43E92
	add	dx, 0Fh	;@43E95
	adc	ax, 0	;@43E98
	push	ax	;@43E9B
	push	dx	;@43E9C
	call	far ptr PM_002C9	;@43E9D
	mov	word ptr ds:[178Ah], ax	;@43EA2
	jmp	short @@7	;@43EA5
@@4:	mov	word ptr ds:[178Ah], 0FFFFh	;@43EA7
	jmp	short @@7	;@43EAD
@@5:	xor	ax, ax	;@43EAF
	jmp	short @@8	;@43EB1
@@6:	jmp	@@5	;@43EB3
@@7:	mov	ax, 1	;@43EB5
@@8:	mov	sp, bp	;@43EB8
	pop	bp	;@43EBA
	dec	bp	;@43EBB
	ret	6	;@43EBC
HANDLE_EXT_MEMORY_OPTION:	inc	bp	;@43EBF
	push	bp	;@43EC0
	mov	bp, sp	;@43EC1
	les	bx, dword ptr [bp+4]	;@43EC3
	mov	al, byte ptr es:[bx]	;@43EC6
	cbw	;@43EC9
	or	ax, ax	;@43ECA
	jne	@@1	;@43ECC
	jmp	@@13	;@43ECE
@@1:	cmp	ax, 2Dh	;@43ED1
	jne	@@2	;@43ED4
	jmp	@@12	;@43ED6
@@2:	cmp	ax, 3Dh	;@43ED9
	je	@@3	;@43EDC
	jmp	@@14	;@43EDE
@@3:	inc	word ptr [bp+4]	;@43EE1
	les	bx, dword ptr [bp+4]	;@43EE4
	mov	al, byte ptr es:[bx]	;@43EE7
	cbw	;@43EEA
	mov	bx, ax	;@43EEB
	test	byte ptr [bx+5BA1h], 2	;@43EED
	je	@@6	;@43EF2
	push	word ptr [bp+6]	;@43EF4
	push	word ptr [bp+4]	;@43EF7
	call	far ptr PM_0613B	;@43EFA
	add	ax, 400h	;@43EFF
	adc	dx, 0	;@43F02
	mov	cl, 0Ah	;@43F05
	call	far ptr PM_0036C	;@43F07
	mov	word ptr ds:[178Eh], dx	;@43F0C
	mov	word ptr ds:[178Ch], ax	;@43F10
	mov	word ptr ds:[1792h], 0FFFFh	;@43F13
	mov	word ptr ds:[1790h], 0FFFFh	;@43F19
	jmp	short @@5	;@43F1F
@@4:	inc	word ptr [bp+4]	;@43F21
@@5:	les	bx, dword ptr [bp+4]	;@43F24
	mov	al, byte ptr es:[bx]	;@43F27
	cbw	;@43F2A
	mov	bx, ax	;@43F2B
	mov	al, byte ptr [bx+5BA1h]	;@43F2D
	cbw	;@43F31
	test	ax, 2	;@43F32
	jne	@@4	;@43F35
	mov	bx, word ptr [bp+4]	;@43F37
	cmp	byte ptr es:[bx], 0	;@43F3A
	jne	@@6	;@43F3E
	jmp	@@15	;@43F40
@@6:	les	bx, dword ptr [bp+4]	;@43F43
	cmp	byte ptr es:[bx], 2Ch	;@43F46
	jne	@@11	;@43F4A
	inc	word ptr [bp+4]	;@43F4C
	les	bx, dword ptr [bp+4]	;@43F4F
	mov	al, byte ptr es:[bx]	;@43F52
	cbw	;@43F55
	mov	bx, ax	;@43F56
	mov	al, byte ptr [bx+5BA1h]	;@43F58
	cbw	;@43F5C
	test	ax, 2	;@43F5D
	jne	@@8	;@43F60
@@7:	xor	ax, ax	;@43F62
	jmp	short @@16	;@43F64
@@8:	push	word ptr [bp+6]	;@43F66
	push	word ptr [bp+4]	;@43F69
	call	far ptr PM_0613B	;@43F6C
	mov	cl, 0Ah	;@43F71
	call	far ptr PM_0036C	;@43F73
	mov	word ptr ds:[1792h], dx	;@43F78
	mov	word ptr ds:[1790h], ax	;@43F7C
	cmp	word ptr ds:[178Eh], -1	;@43F7F
	jne	@@10	;@43F84
	cmp	word ptr ds:[178Ch], -1	;@43F86
	jne	@@10	;@43F8B
	mov	word ptr ds:[178Eh], 10h	;@43F8D
	mov	word ptr ds:[178Ch], 0	;@43F93
	jmp	short @@10	;@43F99
@@9:	inc	word ptr [bp+4]	;@43F9B
@@10:	les	bx, dword ptr [bp+4]	;@43F9E
	mov	al, byte ptr es:[bx]	;@43FA1
	cbw	;@43FA4
	mov	bx, ax	;@43FA5
	mov	al, byte ptr [bx+5BA1h]	;@43FA7
	cbw	;@43FAB
	test	ax, 2	;@43FAC
	jne	@@9	;@43FAF
	jmp	short @@15	;@43FB1
@@11:	jmp	@@7	;@43FB3
@@12:	mov	word ptr ds:[178Eh], 0FFFFh	;@43FB5
	mov	word ptr ds:[178Ch], 0FFFFh	;@43FBB
	jmp	short @@15	;@43FC1
@@13:	mov	word ptr ds:[178Eh], 0	;@43FC3
	mov	word ptr ds:[178Ch], 0	;@43FC9
	mov	word ptr ds:[1792h], 0	;@43FCF
	mov	word ptr ds:[1790h], 0	;@43FD5
	jmp	short @@15	;@43FDB
@@14:	jmp	@@7	;@43FDD
@@15:	mov	ax, 1	;@43FDF
@@16:	pop	bp	;@43FE2
	dec	bp	;@43FE3
	ret	6	;@43FE4
O103	ends

G43FE7	segment byte public 'CODE'
	db	0AFh, 2, 90h, 2, 87h, 2, 6Ah, 2, 51h, 2, 43h, 2, 29h, 2, 14h, 2	;@43FE7
	db	0FCh, 1, 0D0h, 1, 0B3h, 1, 0A6h, 1, 97h, 1, 91h, 1, 8Dh, 1, 88h
	db	1, 84h, 1, 60h, 1, 5Ah, 1, 45h, 1, 2Eh, 1, 0Ah, 1, 0EDh, 0, 0E0h
	db	0, 0B0h, 0, 95h, 0, 7Ch, 0, 6Dh, 0, 61h, 0, 4Bh, 0, 46h, 0, 36h
	db	0, 20h, 0, 0F0h, 7, 54h, 7, 31h, 7, 0D2h, 6, 0C9h, 6, 89h, 6, 71h
	db	6, 35h, 6, 1Dh, 6, 0D8h, 5, 0C1h, 5, 0BAh, 5, 0FDh, 0Bh, 0F2h
	db	0Bh, 0DDh, 0Bh, 0D2h, 0Bh, 0ACh, 0Bh, 0A0h, 0Bh, 94h, 0Bh, 68h
	db	0Bh, 17h, 0Bh, 0F9h, 0Ah, 79h, 0Ah, 0B7h, 8, 7Fh, 8, 12h, 8, 1
	db	8, 0EAh, 0Fh, 0DDh, 0Fh, 80h, 0Fh, 5Bh, 0Fh, 0F3h, 0Eh, 0DEh, 0Eh
	db	85h, 0Eh, 7Bh, 0Eh, 6Bh, 0Eh, 39h, 0Eh, 25h, 0Eh, 0Eh, 0Eh, 5
	db	0Eh, 0BDh, 0Dh, 89h, 0Ch, 56h, 10h, 4Fh, 10h, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0
G43FE7	ends

O104	segment para public 'CODE'
	assume	cs:O104
COPY_NAME_TO_BANK:	inc	bp	;@44090
	push	bp	;@44091
	mov	bp, sp	;@44092
	dec	sp	;@44094
	dec	sp	;@44095
	push	si	;@44096
	push	di	;@44097
	mov	ax, word ptr ds:[844Ch]	;@44098
	shl	ax, 1	;@4409B
	shl	ax, 1	;@4409D
	shl	ax, 1	;@4409F
	add	ax, 7A6Ah	;@440A1
	mov	word ptr [bp-2], ax	;@440A4
	mov	bx, word ptr [bp-2]	;@440A7
	mov	ax, word ptr [bx+4]	;@440AA
	add	ax, word ptr [bp+4]	;@440AD
	cmp	ax, 0FF00h	;@440B0
	jb	@@1	;@440B3
	inc	word ptr ds:[844Ch]	;@440B5
	add	word ptr [bp-2], 8	;@440B9
	mov	bx, word ptr [bp-2]	;@440BD
	mov	ax, 1	;@440C0
	mov	word ptr [bx+2], ax	;@440C3
	mov	word ptr [bx+4], ax	;@440C6
	mov	word ptr [bx+6], 0	;@440C9
	push	ds	;@440CE
	push	word ptr [bp-2]	;@440CF
	mov	ax, 1	;@440D2
	push	ax	;@440D5
	call	far ptr PM_01E7B	;@440D6
@@1:	push	ds	;@440DB
	push	word ptr [bp-2]	;@440DC
	push	word ptr [bp+4]	;@440DF
	call	far ptr PM_0BF8F	;@440E2
	mov	di, ax	;@440E7
	mov	bx, word ptr [bp-2]	;@440E9
	mov	dx, bx	;@440EC
	mov	es, word ptr [bx]	;@440EE
	mov	cx, word ptr [bp+4]	;@440F0
	push	ds	;@440F3
	lds	si, dword ptr [bp+6]	;@440F4
	shr	cx, 1	;@440F7
	rep movsw	;@440F9
	adc	cx, cx	;@440FB
	rep movsb	;@440FD
	pop	ds	;@440FF
	pop	di	;@44100
	pop	si	;@44101
	mov	sp, bp	;@44102
	pop	bp	;@44104
	dec	bp	;@44105
	ret	6	;@44106
BCC_SYMBOL_CREATE_O104:	push	bp	;@44109
	mov	bp, sp	;@4410A
	sub	sp, 8	;@4410C
	push	si	;@4410F
	push	di	;@44110
	cld	;@44111
	les	di, dword ptr [bp+8]	;@44112
	mov	cx, 0FFFFh	;@44115
	xor	al, al	;@44118
	repne scasb	;@4411A
	not	cx	;@4411C
	mov	word ptr [bp-6], cx	;@4411E
	cmp	word ptr [bp-6], 2	;@44121
	jbe	@@1	;@44125
	mov	ax, word ptr [bp-6]	;@44127
	mov	cl, 6	;@4412A
	shl	ax, cl	;@4412C
	les	bx, dword ptr [bp+8]	;@4412E
	add	ax, word ptr es:[bx]	;@44131
	mov	dx, word ptr [bp-6]	;@44134
	sub	dx, 3	;@44137
	add	bx, dx	;@4413A
	mov	dx, word ptr es:[bx]	;@4413C
	shl	dx, 1	;@4413F
	shl	dx, 1	;@44141
	shl	dx, 1	;@44143
	add	ax, dx	;@44145
	and	ax, 3FFh	;@44147
	jmp	short @@2	;@4414A
@@1:	les	bx, dword ptr [bp+8]	;@4414C
	mov	al, byte ptr es:[bx]	;@4414F
	cbw	;@44152
@@2:	mov	word ptr [bp-8], ax	;@44153
	mov	bx, word ptr [bp-8]	;@44156
	shl	bx, 1	;@44159
	cmp	word ptr [bx+7AC8h], 0	;@4415B
	jne	@@3	;@44160
	push	ds	;@44162
	mov	ax, 7A4Eh	;@44163
	push	ax	;@44166
	mov	ax, 6	;@44167
	push	ax	;@4416A
	call	far ptr PM_0BF8F	;@4416B
	mov	word ptr [bp-2], ax	;@44170
	push	ds	;@44173
	mov	ax, 7A56h	;@44174
	push	ax	;@44177
	mov	ax, 6	;@44178
	push	ax	;@4417B
	call	far ptr PM_0BF8F	;@4417C
	mov	bx, word ptr [bp-8]	;@44181
	shl	bx, 1	;@44184
	mov	ax, word ptr [bp-2]	;@44186
	mov	word ptr [bx+7AC8h], ax	;@44189
	mov	es, word ptr ds:[7A56h]	;@4418D
	mov	bx, word ptr [bp-2]	;@44191
	mov	word ptr es:[bx], 0	;@44194
	mov	es, word ptr ds:[7A4Eh]	;@44199
	mov	word ptr es:[bx], 0	;@4419D
	mov	es, word ptr ds:[7A56h]	;@441A2
	mov	word ptr es:[bx+2], 0	;@441A6
	mov	ax, word ptr [bp+6]	;@441AC
	mov	word ptr es:[bx+4], ax	;@441AF
	push	word ptr [bp+0Ah]	;@441B3
	push	word ptr [bp+8]	;@441B6
	push	word ptr [bp-6]	;@441B9
	call	COPY_NAME_TO_BANK	;@441BC
	mov	bx, word ptr [bp-2]	;@441BF
	mov	es, word ptr ds:[7A4Eh]	;@441C2
	mov	word ptr es:[bx+4], dx	;@441C6
	mov	word ptr es:[bx+2], ax	;@441CA
	mov	ax, word ptr [bp-2]	;@441CE
	jmp	@@6	;@441D1
@@3:	mov	bx, word ptr [bp-8]	;@441D4
	shl	bx, 1	;@441D7
	mov	bx, word ptr [bx+7AC8h]	;@441D9
	mov	ax, word ptr [bp-6]	;@441DD
@@4:	mov	es, word ptr ds:[7A4Eh]	;@441E0
	mov	si, word ptr es:[bx+4]	;@441E4
	mov	di, word ptr es:[bx+2]	;@441E8
	mov	es, word ptr [si]	;@441EC
	push	ds	;@441EE
	lds	si, dword ptr [bp+8]	;@441EF
	mov	cx, ax	;@441F2
	repe cmpsb	;@441F4
	pop	ds	;@441F6
	jne	@@5	;@441F7
	mov	ax, bx	;@441F9
	jmp	@@6	;@441FB
@@5:	mov	es, word ptr ds:[7A56h]	;@441FE
	mov	dx, bx	;@44202
	mov	bx, word ptr es:[bx]	;@44204
	or	bx, bx	;@44207
	jne	@@4	;@44209
	mov	word ptr [bp-2], dx	;@4420B
	push	ds	;@4420E
	mov	ax, 7A4Eh	;@4420F
	push	ax	;@44212
	mov	ax, 6	;@44213
	push	ax	;@44216
	call	far ptr PM_0BF8F	;@44217
	mov	word ptr [bp-4], ax	;@4421C
	push	ds	;@4421F
	mov	ax, 7A56h	;@44220
	push	ax	;@44223
	mov	ax, 6	;@44224
	push	ax	;@44227
	call	far ptr PM_0BF8F	;@44228
	mov	es, word ptr ds:[7A56h]	;@4422D
	mov	bx, word ptr [bp-2]	;@44231
	mov	ax, word ptr [bp-4]	;@44234
	mov	word ptr es:[bx], ax	;@44237
	mov	bx, word ptr [bp-4]	;@4423A
	mov	word ptr es:[bx], 0	;@4423D
	mov	es, word ptr ds:[7A4Eh]	;@44242
	mov	word ptr es:[bx], 0	;@44246
	mov	es, word ptr ds:[7A56h]	;@4424B
	mov	word ptr es:[bx+2], 0	;@4424F
	mov	ax, word ptr [bp+6]	;@44255
	mov	word ptr es:[bx+4], ax	;@44258
	push	word ptr [bp+0Ah]	;@4425C
	push	word ptr [bp+8]	;@4425F
	push	word ptr [bp-6]	;@44262
	call	COPY_NAME_TO_BANK	;@44265
	mov	bx, word ptr [bp-4]	;@44268
	mov	es, word ptr ds:[7A4Eh]	;@4426B
	mov	word ptr es:[bx+4], dx	;@4426F
	mov	word ptr es:[bx+2], ax	;@44273
	mov	ax, word ptr [bp-4]	;@44277
@@6:	pop	di	;@4427A
	pop	si	;@4427B
	mov	sp, bp	;@4427C
	pop	bp	;@4427E
	retf	6	;@4427F
O104	ends

G44282	segment byte public 'CODE'
	db	49h, 0, 55h, 0, 0DEh, 0, 0EFh, 0, 8Ah, 1, 9Bh, 1, 0, 0	;@44282
G44282	ends
	end
