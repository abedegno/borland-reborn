	.286p
	locals

G3CF79	segment byte public 'CODE'
	db	0EFh, 1, 0E0h, 1, 0DAh, 1, 95h, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@3CF79
	db	0, 0, 0, 0, 0
G3CF79	ends

O097	segment para public 'CODE'
	assume	cs:O097
IS_STANDARD_CONVERSION:	push	bp	;@3CF90
	mov	bp, sp	;@3CF91
	push	si	;@3CF93
	push	di	;@3CF94
	mov	si, word ptr [bp+0Ch]	;@3CF95
	mov	di, word ptr [bp+0Ah]	;@3CF98
	mov	es, word ptr ds:[65B6h]	;@3CF9B
	mov	bx, word ptr es:[si]	;@3CF9F
	test	byte ptr [bx+9EAh], 3	;@3CFA2
	je	@@2	;@3CFA7
	mov	bx, word ptr es:[di]	;@3CFA9
	test	byte ptr [bx+9EAh], 3	;@3CFAC
	je	@@2	;@3CFB1
@@1:	mov	al, 1	;@3CFB3
	jmp	@@12	;@3CFB5
@@2:	mov	es, word ptr ds:[65B6h]	;@3CFB8
	mov	bx, word ptr es:[si]	;@3CFBC
	test	byte ptr [bx+9EAh], 14h	;@3CFBF
	je	@@5	;@3CFC4
	test	byte ptr es:[si+2], 20h	;@3CFC6
	je	@@5	;@3CFCB
	push	word ptr es:[si+7]	;@3CFCD
	push	di	;@3CFD1
	mov	al, 0	;@3CFD2
	push	ax	;@3CFD4
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@3CFD5
	or	al, al	;@3CFDA
	je	@@3	;@3CFDC
	jmp	@@1	;@3CFDE
@@3:	mov	es, word ptr ds:[65B6h]	;@3CFE0
	mov	bx, word ptr es:[di]	;@3CFE4
	test	byte ptr [bx+9EAh], 40h	;@3CFE7
	je	@@4	;@3CFEC
	push	word ptr es:[si+7]	;@3CFEE
	push	di	;@3CFF2
	jmp	short @@10	;@3CFF3
@@4:	jmp	@@11	;@3CFF5
@@5:	cmp	byte ptr [bp+8], 0	;@3CFF8
	je	@@6	;@3CFFC
	mov	es, word ptr ds:[65B6h]	;@3CFFE
	mov	bx, word ptr es:[si]	;@3D002
	test	byte ptr [bx+9EAh], 14h	;@3D005
	je	@@6	;@3D00A
	jmp	@@1	;@3D00C
@@6:	mov	es, word ptr ds:[65B6h]	;@3D00E
	mov	bx, word ptr es:[si]	;@3D012
	test	byte ptr [bx+9EAh], 14h	;@3D015
	je	@@11	;@3D01A
	mov	bx, word ptr es:[di]	;@3D01C
	test	byte ptr [bx+9EAh], 14h	;@3D01F
	je	@@11	;@3D024
	mov	bx, word ptr es:[si]	;@3D026
	test	byte ptr [bx+9EAh], 14h	;@3D029
	je	@@7	;@3D02E
	mov	bx, word ptr es:[si+7]	;@3D030
	cmp	word ptr es:[bx], 0Ch	;@3D034
	je	@@8	;@3D038
@@7:	mov	es, word ptr ds:[65B6h]	;@3D03A
	mov	bx, word ptr es:[di]	;@3D03E
	test	byte ptr [bx+9EAh], 14h	;@3D041
	je	@@9	;@3D046
	mov	bx, word ptr es:[di+7]	;@3D048
	cmp	word ptr es:[bx], 0Ch	;@3D04C
	jne	@@9	;@3D050
	mov	al, byte ptr ds:[64BCh]	;@3D052
	mov	ah, 0	;@3D055
	or	ax, ax	;@3D057
	jne	@@9	;@3D059
@@8:	jmp	@@1	;@3D05B
@@9:	mov	es, word ptr ds:[65B6h]	;@3D05E
	push	word ptr es:[si+7]	;@3D062
	push	word ptr es:[di+7]	;@3D066
@@10:	mov	al, byte ptr [bp+6]	;@3D06A
	mov	ah, 0	;@3D06D
	neg	ax	;@3D06F
	sbb	ax, ax	;@3D071
	inc	ax	;@3D073
	push	ax	;@3D074
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@3D075
	jmp	short @@12	;@3D07A
@@11:	mov	al, 0	;@3D07C
@@12:	pop	di	;@3D07E
	pop	si	;@3D07F
	pop	bp	;@3D080
	retf	8	;@3D081
IS_PROMOTION:	inc	bp	;@3D084
	push	bp	;@3D085
	mov	bp, sp	;@3D086
	push	si	;@3D088
	push	di	;@3D089
	mov	di, word ptr [bp+4]	;@3D08A
	mov	es, word ptr ds:[65B6h]	;@3D08D
	cmp	word ptr es:[di], 15h	;@3D091
	jne	@@1	;@3D095
	mov	bx, word ptr es:[di+5]	;@3D097
	mov	es, word ptr ds:[615Ah]	;@3D09B
	mov	di, word ptr es:[bx+4]	;@3D09F
@@1:	mov	es, word ptr ds:[65B6h]	;@3D0A3
	mov	bx, word ptr [bp+6]	;@3D0A7
	mov	si, word ptr es:[bx]	;@3D0AA
	mov	ax, word ptr es:[di]	;@3D0AD
	mov	dx, ax	;@3D0B0
	test	byte ptr [si+9EAh], 1	;@3D0B2
	je	@@4	;@3D0B7
	cmp	si, dx	;@3D0B9
	je	@@3	;@3D0BB
	cmp	si, 5	;@3D0BD
	jne	@@2	;@3D0C0
	cmp	dx, 4	;@3D0C2
	jl	@@3	;@3D0C5
@@2:	cmp	si, 6	;@3D0C7
	jne	@@5	;@3D0CA
	cmp	dx, 4	;@3D0CC
	jne	@@5	;@3D0CF
@@3:	mov	al, 1	;@3D0D1
	jmp	short @@6	;@3D0D3
@@4:	test	byte ptr [si+9EAh], 2	;@3D0D5
	je	@@5	;@3D0DA
	mov	bx, dx	;@3D0DC
	test	byte ptr [bx+9EAh], 2	;@3D0DE
	je	@@5	;@3D0E3
	cmp	si, 0Bh	;@3D0E5
	je	@@5	;@3D0E8
	cmp	dx, si	;@3D0EA
	jge	@@5	;@3D0EC
	jmp	@@3	;@3D0EE
@@5:	mov	al, 0	;@3D0F0
@@6:	pop	di	;@3D0F2
	pop	si	;@3D0F3
	pop	bp	;@3D0F4
	dec	bp	;@3D0F5
	ret	4	;@3D0F6
MATCH_RANK:	inc	bp	;@3D0F9
	push	bp	;@3D0FA
	mov	bp, sp	;@3D0FB
	dec	sp	;@3D0FD
	dec	sp	;@3D0FE
	push	si	;@3D0FF
	push	di	;@3D100
	mov	si, word ptr [bp+8]	;@3D101
	mov	di, word ptr [bp+6]	;@3D104
	mov	byte ptr [bp-1], 0	;@3D107
	mov	es, word ptr ds:[65B6h]	;@3D10B
	mov	bx, word ptr es:[si]	;@3D10F
	test	byte ptr [bx+9EAh], 14h	;@3D112
	je	@@2	;@3D117
	test	byte ptr es:[si+2], 20h	;@3D119
	je	@@2	;@3D11E
	mov	bx, word ptr es:[di]	;@3D120
	test	byte ptr [bx+9EAh], 14h	;@3D123
	je	@@1	;@3D128
	test	byte ptr es:[di+2], 20h	;@3D12A
	jne	@@2	;@3D12F
@@1:	mov	byte ptr [bp-1], 1	;@3D131
	mov	es, word ptr ds:[65B6h]	;@3D135
	mov	si, word ptr es:[si+7]	;@3D139
	jmp	short @@6	;@3D13D
@@2:	mov	es, word ptr ds:[65B6h]	;@3D13F
	mov	bx, word ptr es:[di]	;@3D143
	test	byte ptr [bx+9EAh], 14h	;@3D146
	je	@@4	;@3D14B
	test	byte ptr es:[di+2], 20h	;@3D14D
	je	@@4	;@3D152
	mov	bx, word ptr es:[si]	;@3D154
	test	byte ptr [bx+9EAh], 14h	;@3D157
	je	@@3	;@3D15C
	test	byte ptr es:[si+2], 20h	;@3D15E
	jne	@@4	;@3D163
@@3:	jmp	short @@5	;@3D165
@@4:	mov	es, word ptr ds:[65B6h]	;@3D167
	mov	bx, word ptr es:[si]	;@3D16B
	test	byte ptr [bx+9EAh], 14h	;@3D16E
	je	@@6	;@3D173
	mov	bx, word ptr es:[di]	;@3D175
	test	byte ptr [bx+9EAh], 14h	;@3D178
	je	@@6	;@3D17D
	mov	byte ptr [bp-1], 1	;@3D17F
	mov	si, word ptr es:[si+7]	;@3D183
@@5:	mov	es, word ptr ds:[65B6h]	;@3D187
	mov	di, word ptr es:[di+7]	;@3D18B
@@6:	cmp	byte ptr [bp-1], 0	;@3D18F
	je	@@11	;@3D193
	push	si	;@3D195
	push	di	;@3D196
	mov	ax, 1	;@3D197
	push	ax	;@3D19A
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@3D19B
	or	al, al	;@3D1A0
	je	@@10	;@3D1A2
	mov	es, word ptr ds:[65B6h]	;@3D1A4
	mov	al, byte ptr es:[si+2]	;@3D1A8
	mov	ah, 0	;@3D1AC
	and	ax, 3	;@3D1AE
	mov	bx, ax	;@3D1B1
	mov	al, byte ptr es:[di+2]	;@3D1B3
	mov	ah, 0	;@3D1B7
	and	ax, 3	;@3D1B9
	mov	cx, ax	;@3D1BC
	mov	ax, bx	;@3D1BE
	cmp	ax, cx	;@3D1C0
	jne	@@7	;@3D1C2
	mov	ax, 7	;@3D1C4
	jmp	short @@13	;@3D1C7
@@7:	cmp	byte ptr [bp+4], 0	;@3D1C9
	jne	@@8	;@3D1CD
	mov	ax, cx	;@3D1CF
	not	ax	;@3D1D1
	mov	dx, bx	;@3D1D3
	and	dx, ax	;@3D1D5
	cmp	dx, bx	;@3D1D7
	jne	@@9	;@3D1D9
@@8:	mov	ax, 6	;@3D1DB
	jmp	short @@13	;@3D1DE
@@9:	jmp	short @@10	;@3D1E0
@@10:	xor	ax, ax	;@3D1E2
	jmp	short @@13	;@3D1E4
@@11:	push	si	;@3D1E6
	push	di	;@3D1E7
	mov	ax, 1	;@3D1E8
	push	ax	;@3D1EB
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@3D1EC
	or	al, al	;@3D1F1
	je	@@12	;@3D1F3
	mov	ax, 7	;@3D1F5
	jmp	short @@13	;@3D1F8
@@12:	xor	ax, ax	;@3D1FA
@@13:	pop	di	;@3D1FC
	pop	si	;@3D1FD
	mov	sp, bp	;@3D1FE
	pop	bp	;@3D200
	dec	bp	;@3D201
	ret	6	;@3D202
NEEDS_REFERENCE_TEMP:	inc	bp	;@3D205
	push	bp	;@3D206
	mov	bp, sp	;@3D207
	push	si	;@3D209
	push	di	;@3D20A
	mov	es, word ptr ds:[65B6h]	;@3D20B
	mov	bx, word ptr [bp+4]	;@3D20F
	mov	bx, word ptr es:[bx]	;@3D212
	test	byte ptr [bx+9EAh], 14h	;@3D215
	je	@@1	;@3D21A
	mov	bx, word ptr [bp+4]	;@3D21C
	test	byte ptr es:[bx+2], 20h	;@3D21F
	je	@@1	;@3D224
	push	word ptr [bp+4]	;@3D226
	mov	bx, word ptr [bp+6]	;@3D229
	mov	es, word ptr ds:[83A2h]	;@3D22C
	push	word ptr es:[bx+8]	;@3D230
	mov	al, 0	;@3D234
	push	ax	;@3D236
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@3D237
	or	al, al	;@3D23C
	je	@@2	;@3D23E
@@1:	mov	al, 0	;@3D240
	db	0E9h, 0A3h, 0	; jmp @@8	;@3D242
@@2:	push	word ptr [bp+6]	;@3D245
	db	9Ah, 0CAh, 0, 0D8h, 2	; lcall 0x2d8, 0xca	;@3D248
	or	al, al	;@3D24D
	jne	@@3	;@3D24F
	push	word ptr [bp+6]	;@3D251
	db	9Ah, 4Dh, 0, 30h, 5	; lcall 0x530, 0x4d	;@3D254
	or	al, al	;@3D259
	jne	@@3	;@3D25B
	db	0E9h, 86h, 0	; jmp @@7	;@3D25D
@@3:	mov	bx, word ptr [bp+4]	;@3D260
	mov	es, word ptr ds:[65B6h]	;@3D263
	mov	si, word ptr es:[bx+7]	;@3D267
	mov	bx, word ptr [bp+6]	;@3D26B
	mov	es, word ptr ds:[83A2h]	;@3D26E
	mov	di, word ptr es:[bx+8]	;@3D272
	mov	es, word ptr ds:[65B6h]	;@3D276
	mov	al, byte ptr es:[si+2]	;@3D27A
	mov	ah, 0	;@3D27E
	and	ax, 1	;@3D280
	mov	dl, byte ptr es:[di+2]	;@3D283
	mov	dh, 0	;@3D287
	db	81h, 0E2h, 1, 0	; and dx, 1	;@3D289
	db	3Bh, 0C2h	; cmp ax, dx	;@3D28D
	db	7Ch, 17h	; jl @@4	;@3D28F
	mov	al, byte ptr es:[si+2]	;@3D291
	mov	ah, 0	;@3D295
	and	ax, 2	;@3D297
	mov	dl, byte ptr es:[di+2]	;@3D29A
	mov	dh, 0	;@3D29E
	db	81h, 0E2h, 2, 0	; and dx, 2	;@3D2A0
	db	3Bh, 0C2h	; cmp ax, dx	;@3D2A4
	jge	@@5	;@3D2A6
@@4:	jmp	short @@7	;@3D2A8
@@5:	push	si	;@3D2AA
	push	di	;@3D2AB
	mov	ax, 1	;@3D2AC
	push	ax	;@3D2AF
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@3D2B0
	or	al, al	;@3D2B5
	je	@@6	;@3D2B7
	jmp	@@1	;@3D2B9
@@6:	mov	es, word ptr ds:[65B6h]	;@3D2BB
	mov	bx, word ptr es:[si]	;@3D2BF
	test	byte ptr [bx+9EAh], 40h	;@3D2C2
	je	@@7	;@3D2C7
	mov	bx, word ptr es:[di]	;@3D2C9
	test	byte ptr [bx+9EAh], 40h	;@3D2CC
	je	@@7	;@3D2D1
	push	si	;@3D2D3
	push	di	;@3D2D4
	mov	al, 1	;@3D2D5
	push	ax	;@3D2D7
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@3D2D8
	mov	ah, 0	;@3D2DD
	neg	ax	;@3D2DF
	sbb	ax, ax	;@3D2E1
	inc	ax	;@3D2E3
	jmp	short @@8	;@3D2E4
@@7:	mov	al, 1	;@3D2E6
@@8:	pop	di	;@3D2E8
	pop	si	;@3D2E9
	pop	bp	;@3D2EA
	dec	bp	;@3D2EB
	ret	4	;@3D2EC
L3D2EF:	push	bp	;@3D2EF
	mov	bp, sp	;@3D2F0
	push	si	;@3D2F2
	push	di	;@3D2F3
	mov	di, word ptr [bp+8]	;@3D2F4
	mov	si, word ptr [bp+6]	;@3D2F7
	mov	es, word ptr ds:[65B6h]	;@3D2FA
	mov	bx, word ptr es:[si]	;@3D2FE
	test	byte ptr [bx+9EAh], 14h	;@3D301
	je	@@1	;@3D306
	mov	si, word ptr es:[si+7]	;@3D308
@@1:	mov	es, word ptr ds:[662Ch]	;@3D30C
	mov	word ptr es:[4], si	;@3D310
	jmp	short @@3	;@3D315
@@2:	mov	es, word ptr ds:[662Ch]	;@3D317
	mov	di, word ptr es:[di+13h]	;@3D31B
@@3:	mov	es, word ptr ds:[662Ch]	;@3D31F
	push	word ptr es:[di+4]	;@3D323
	push	si	;@3D327
	mov	ax, 2	;@3D328
	push	ax	;@3D32B
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@3D32C
	mov	ah, 0	;@3D331
	or	ax, ax	;@3D333
	je	@@2	;@3D335
	mov	ax, di	;@3D337
	pop	di	;@3D339
	pop	si	;@3D33A
	pop	bp	;@3D33B
	retf	4	;@3D33C
RANK_CONVERSION:	inc	bp	;@3D33F
	push	bp	;@3D340
	mov	bp, sp	;@3D341
	sub	sp, 6	;@3D343
	push	si	;@3D346
	push	di	;@3D347
	mov	si, word ptr [bp+0Ah]	;@3D348
	mov	di, word ptr [bp+8]	;@3D34B
	mov	es, word ptr ds:[83A2h]	;@3D34E
	mov	ax, word ptr es:[di+8]	;@3D352
	mov	word ptr [bp-2], ax	;@3D356
	push	si	;@3D359
	push	word ptr [bp-2]	;@3D35A
	mov	al, byte ptr [bp+4]	;@3D35D
	push	ax	;@3D360
	call	MATCH_RANK	;@3D361
	mov	word ptr [bp-4], ax	;@3D364
	cmp	word ptr [bp-4], 0	;@3D367
	je	@@1	;@3D36B
	jmp	@@14	;@3D36D
@@1:	mov	es, word ptr ds:[65B6h]	;@3D370
	mov	bx, word ptr es:[si]	;@3D374
	test	byte ptr [bx+9EAh], 14h	;@3D377
	je	@@4	;@3D37C
	mov	bx, word ptr es:[si+7]	;@3D37E
	cmp	word ptr es:[bx], 12h	;@3D382
	jne	@@4	;@3D386
	mov	es, word ptr ds:[83A2h]	;@3D388
	cmp	word ptr es:[di], 32h	;@3D38C
	jne	@@2	;@3D390
	mov	ax, word ptr es:[di+0Ah]	;@3D392
	jmp	short @@3	;@3D396
@@2:	mov	ax, di	;@3D398
@@3:	mov	word ptr [bp-6], ax	;@3D39A
	mov	es, word ptr ds:[83A2h]	;@3D39D
	mov	bx, word ptr [bp-6]	;@3D3A1
	cmp	word ptr es:[bx], 1	;@3D3A4
	jne	@@4	;@3D3A8
	mov	bx, word ptr es:[bx+8]	;@3D3AA
	mov	es, word ptr ds:[65B6h]	;@3D3AE
	cmp	word ptr es:[bx], 12h	;@3D3B2
	jne	@@4	;@3D3B6
	mov	bx, word ptr [bp-6]	;@3D3B8
	mov	es, word ptr ds:[83A2h]	;@3D3BB
	push	word ptr es:[bx+0Ah]	;@3D3BF
	push	si	;@3D3C3
	push	cs	;@3D3C4
	call	L3D2EF	;@3D3C5
	or	ax, ax	;@3D3C8
	je	@@4	;@3D3CA
	mov	ax, 6	;@3D3CC
	jmp	@@14	;@3D3CF
@@4:	push	si	;@3D3D2
	push	word ptr [bp-2]	;@3D3D3
	call	IS_PROMOTION	;@3D3D6
	or	al, al	;@3D3D9
	je	@@5	;@3D3DB
	mov	ax, 5	;@3D3DD
	jmp	short @@14	;@3D3E0
@@5:	push	si	;@3D3E2
	push	word ptr [bp-2]	;@3D3E3
	mov	es, word ptr ds:[83A2h]	;@3D3E6
	cmp	word ptr es:[di], 2	;@3D3EA
	jne	@@6	;@3D3EE
	mov	ax, word ptr es:[di+0Ah]	;@3D3F0
	or	ax, word ptr es:[di+0Ch]	;@3D3F4
	jne	@@6	;@3D3F8
	mov	ax, 1	;@3D3FA
	jmp	short @@7	;@3D3FD
@@6:	xor	ax, ax	;@3D3FF
@@7:	push	ax	;@3D401
	mov	al, byte ptr [bp+4]	;@3D402
	push	ax	;@3D405
	push	cs	;@3D406
	call	IS_STANDARD_CONVERSION	;@3D407
	or	al, al	;@3D40A
	je	@@10	;@3D40C
	push	di	;@3D40E
	push	si	;@3D40F
	call	NEEDS_REFERENCE_TEMP	;@3D410
	or	al, al	;@3D413
	je	@@8	;@3D415
	mov	ax, 3	;@3D417
	jmp	short @@9	;@3D41A
@@8:	mov	ax, 4	;@3D41C
@@9:	jmp	short @@14	;@3D41F
@@10:	mov	al, byte ptr [bp+6]	;@3D421
	mov	ah, 0	;@3D424
	or	ax, ax	;@3D426
	jne	@@11	;@3D428
	jmp	short @@13	;@3D42A
@@11:	mov	es, word ptr ds:[65B6h]	;@3D42C
	mov	bx, word ptr es:[si]	;@3D430
	test	byte ptr [bx+9EAh], 14h	;@3D433
	je	@@12	;@3D438
	test	byte ptr es:[si+2], 20h	;@3D43A
	je	@@12	;@3D43F
	mov	si, word ptr es:[si+7]	;@3D441
@@12:	push	si	;@3D445
	push	word ptr [bp-2]	;@3D446
	mov	al, 0	;@3D449
	push	ax	;@3D44B
	xor	ax, ax	;@3D44C
	push	ax	;@3D44E
	push	ax	;@3D44F
	nop	;@3D450
	push	cs	;@3D451
	call	L3DE94	;@3D452
	or	ax, ax	;@3D455
	je	@@13	;@3D457
	mov	ax, 2	;@3D459
	jmp	short @@14	;@3D45C
@@13:	xor	ax, ax	;@3D45E
@@14:	pop	di	;@3D460
	pop	si	;@3D461
	mov	sp, bp	;@3D462
	pop	bp	;@3D464
	dec	bp	;@3D465
	ret	8	;@3D466
COMPARE_CONVERSIONS:	inc	bp	;@3D469
	push	bp	;@3D46A
	mov	bp, sp	;@3D46B
	sub	sp, 10h	;@3D46D
	push	si	;@3D470
	push	di	;@3D471
	mov	si, word ptr [bp+0Ah]	;@3D472
	mov	di, word ptr [bp+8]	;@3D475
	push	si	;@3D478
	push	word ptr [bp+6]	;@3D479
	mov	al, byte ptr [bp+4]	;@3D47C
	push	ax	;@3D47F
	mov	al, 1	;@3D480
	push	ax	;@3D482
	call	RANK_CONVERSION	;@3D483
	mov	word ptr [bp-2], ax	;@3D486
	push	di	;@3D489
	push	word ptr [bp+6]	;@3D48A
	mov	al, byte ptr [bp+4]	;@3D48D
	push	ax	;@3D490
	mov	al, 1	;@3D491
	push	ax	;@3D493
	call	RANK_CONVERSION	;@3D494
	mov	word ptr [bp-4], ax	;@3D497
	mov	ax, word ptr [bp-2]	;@3D49A
	cmp	ax, word ptr [bp-4]	;@3D49D
	je	@@4	;@3D4A0
	cmp	ax, word ptr [bp-4]	;@3D4A2
	jle	@@2	;@3D4A5
@@1:	mov	ax, 1	;@3D4A7
	jmp	@@41	;@3D4AA
@@2:	mov	ax, 2	;@3D4AD
@@3:	jmp	@@48	;@3D4B0
@@4:	mov	es, word ptr ds:[65B6h]	;@3D4B3
	mov	bx, word ptr es:[si]	;@3D4B7
	test	byte ptr [bx+9EAh], 14h	;@3D4BA
	je	@@5	;@3D4BF
	mov	bx, word ptr es:[di]	;@3D4C1
	test	byte ptr [bx+9EAh], 14h	;@3D4C4
	jne	@@6	;@3D4C9
@@5:	jmp	@@47	;@3D4CB
@@6:	mov	es, word ptr ds:[65B6h]	;@3D4CE
	mov	si, word ptr es:[si+7]	;@3D4D2
	mov	di, word ptr es:[di+7]	;@3D4D6
	mov	es, word ptr ds:[83A2h]	;@3D4DA
	mov	bx, word ptr [bp+6]	;@3D4DE
	cmp	word ptr es:[bx], 2	;@3D4E1
	jne	@@7	;@3D4E5
	mov	ax, word ptr es:[bx+0Ah]	;@3D4E7
	or	ax, word ptr es:[bx+0Ch]	;@3D4EB
	jne	@@7	;@3D4EF
	mov	ax, 1	;@3D4F1
	jmp	short @@8	;@3D4F4
@@7:	xor	ax, ax	;@3D4F6
@@8:	mov	byte ptr [bp-5], al	;@3D4F8
	mov	bx, word ptr [bp+6]	;@3D4FB
	mov	es, word ptr ds:[83A2h]	;@3D4FE
	mov	ax, word ptr es:[bx+8]	;@3D502
	mov	word ptr [bp-8], ax	;@3D506
	mov	es, word ptr ds:[65B6h]	;@3D509
	mov	bx, word ptr [bp-8]	;@3D50D
	mov	bx, word ptr es:[bx]	;@3D510
	test	byte ptr [bx+9EAh], 14h	;@3D513
	je	@@9	;@3D518
	mov	bx, word ptr [bp-8]	;@3D51A
	mov	ax, word ptr es:[bx+7]	;@3D51D
	mov	word ptr [bp-8], ax	;@3D521
@@9:	push	si	;@3D524
	push	di	;@3D525
	xor	ax, ax	;@3D526
	push	ax	;@3D528
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@3D529
	or	al, al	;@3D52E
	je	@@10	;@3D530
	jmp	@@47	;@3D532
@@10:	push	si	;@3D535
	push	di	;@3D536
	mov	ax, 1	;@3D537
	push	ax	;@3D53A
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@3D53B
	or	al, al	;@3D540
	jne	@@11	;@3D542
	jmp	@@37	;@3D544
@@11:	mov	es, word ptr ds:[65B6h]	;@3D547
	test	byte ptr es:[si+2], 1	;@3D54B
	je	@@12	;@3D550
	mov	ax, 1	;@3D552
	jmp	short @@13	;@3D555
@@12:	xor	ax, ax	;@3D557
@@13:	mov	dx, ax	;@3D559
	mov	es, word ptr ds:[65B6h]	;@3D55B
	test	byte ptr es:[di+2], 1	;@3D55F
	je	@@14	;@3D564
	mov	ax, 1	;@3D566
	jmp	short @@15	;@3D569
@@14:	xor	ax, ax	;@3D56B
@@15:	mov	cx, ax	;@3D56D
	mov	bx, word ptr [bp-8]	;@3D56F
	mov	es, word ptr ds:[65B6h]	;@3D572
	test	byte ptr es:[bx+2], 1	;@3D576
	je	@@16	;@3D57B
	mov	ax, 1	;@3D57D
	jmp	short @@17	;@3D580
@@16:	xor	ax, ax	;@3D582
@@17:	mov	word ptr [bp-0Ah], ax	;@3D584
	mov	es, word ptr ds:[65B6h]	;@3D587
	test	byte ptr es:[si+2], 2	;@3D58B
	je	@@18	;@3D590
	mov	ax, 1	;@3D592
	jmp	short @@19	;@3D595
@@18:	xor	ax, ax	;@3D597
@@19:	mov	word ptr [bp-0Ch], ax	;@3D599
	mov	es, word ptr ds:[65B6h]	;@3D59C
	test	byte ptr es:[di+2], 2	;@3D5A0
	je	@@20	;@3D5A5
	mov	ax, 1	;@3D5A7
	jmp	short @@21	;@3D5AA
@@20:	xor	ax, ax	;@3D5AC
@@21:	mov	word ptr [bp-0Eh], ax	;@3D5AE
	mov	bx, word ptr [bp-8]	;@3D5B1
	mov	es, word ptr ds:[65B6h]	;@3D5B4
	test	byte ptr es:[bx+2], 2	;@3D5B8
	je	@@22	;@3D5BD
	mov	ax, 1	;@3D5BF
	jmp	short @@23	;@3D5C2
@@22:	xor	ax, ax	;@3D5C4
@@23:	mov	word ptr [bp-10h], ax	;@3D5C6
	mov	ax, word ptr [bp-0Ah]	;@3D5C9
	cmp	ax, word ptr [bp-10h]	;@3D5CC
	jne	@@28	;@3D5CF
	mov	ax, word ptr [bp-0Ch]	;@3D5D1
	add	dx, ax	;@3D5D4
	mov	ax, word ptr [bp-0Eh]	;@3D5D6
	add	cx, ax	;@3D5D9
	mov	ax, dx	;@3D5DB
	cmp	ax, cx	;@3D5DD
	jne	@@24	;@3D5DF
	jmp	@@47	;@3D5E1
@@24:	mov	ax, dx	;@3D5E4
	cmp	ax, cx	;@3D5E6
	jbe	@@25	;@3D5E8
	mov	ax, 1	;@3D5EA
	jmp	short @@26	;@3D5ED
@@25:	xor	ax, ax	;@3D5EF
@@26:	cmp	ax, word ptr [bp-0Ah]	;@3D5F1
	jne	@@27	;@3D5F4
	jmp	@@1	;@3D5F6
@@27:	jmp	@@2	;@3D5F9
	db	0E9h, 0B1h, 0FEh	;@3D5FC
@@28:	cmp	word ptr [bp-0Ah], 0	;@3D5FF
	je	@@32	;@3D603
	or	dx, dx	;@3D605
	je	@@29	;@3D607
	or	cx, cx	;@3D609
	jne	@@29	;@3D60B
	jmp	@@46	;@3D60D
@@29:	or	cx, cx	;@3D610
	je	@@30	;@3D612
	or	dx, dx	;@3D614
	jne	@@30	;@3D616
	jmp	short @@44	;@3D618
@@30:	cmp	word ptr [bp-0Ch], 0	;@3D61A
	je	@@31	;@3D61E
	jmp	short @@35	;@3D620
@@31:	jmp	short @@42	;@3D622
	db	0E9h, 89h, 0FEh	;@3D624
@@32:	cmp	word ptr [bp-0Ch], 0	;@3D627
	je	@@33	;@3D62B
	cmp	word ptr [bp-0Eh], 0	;@3D62D
	jne	@@33	;@3D631
	jmp	short @@46	;@3D633
@@33:	cmp	word ptr [bp-0Eh], 0	;@3D635
	je	@@34	;@3D639
	cmp	word ptr [bp-0Ch], 0	;@3D63B
	jne	@@34	;@3D63F
	jmp	short @@44	;@3D641
@@34:	or	dx, dx	;@3D643
	je	@@36	;@3D645
@@35:	mov	ax, 2	;@3D647
	jmp	short @@41	;@3D64A
@@36:	jmp	short @@42	;@3D64C
	db	0E9h, 5Fh, 0FEh	;@3D64E
@@37:	mov	es, word ptr ds:[65B6h]	;@3D651
	cmp	word ptr es:[si], 0Ch	;@3D655
	jne	@@39	;@3D659
	cmp	byte ptr [bp-5], 0	;@3D65B
	je	@@38	;@3D65F
	jmp	short @@40	;@3D661
@@38:	jmp	@@2	;@3D663
	db	0E9h, 47h, 0FEh	;@3D666
@@39:	mov	es, word ptr ds:[65B6h]	;@3D669
	cmp	word ptr es:[di], 0Ch	;@3D66D
	jne	@@43	;@3D671
	cmp	byte ptr [bp-5], 0	;@3D673
	je	@@42	;@3D677
@@40:	xor	ax, ax	;@3D679
@@41:	jmp	@@3	;@3D67B
@@42:	mov	ax, 1	;@3D67E
	jmp	@@3	;@3D681
	db	0E9h, 29h, 0FEh	;@3D684
@@43:	push	si	;@3D687
	push	di	;@3D688
	mov	al, 1	;@3D689
	push	ax	;@3D68B
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@3D68C
	or	al, al	;@3D691
	je	@@45	;@3D693
@@44:	mov	ax, 2	;@3D695
	jmp	short @@48	;@3D698
@@45:	push	di	;@3D69A
	push	si	;@3D69B
	mov	al, 1	;@3D69C
	push	ax	;@3D69E
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@3D69F
	or	al, al	;@3D6A4
	je	@@47	;@3D6A6
@@46:	mov	ax, 1	;@3D6A8
	jmp	short @@48	;@3D6AB
@@47:	xor	ax, ax	;@3D6AD
@@48:	pop	di	;@3D6AF
	pop	si	;@3D6B0
	mov	sp, bp	;@3D6B1
	pop	bp	;@3D6B3
	dec	bp	;@3D6B4
	ret	8	;@3D6B5
PREFER_CANDIDATE:	inc	bp	;@3D6B8
	push	bp	;@3D6B9
	mov	bp, sp	;@3D6BA
	sub	sp, 6	;@3D6BC
	push	si	;@3D6BF
	push	di	;@3D6C0
	mov	di, word ptr [bp+0Ah]	;@3D6C1
	xor	si, si	;@3D6C4
	mov	bx, word ptr [bp+6]	;@3D6C6
	mov	es, word ptr ds:[662Ch]	;@3D6C9
	mov	bx, word ptr es:[bx+4]	;@3D6CD
	mov	es, word ptr ds:[65B6h]	;@3D6D1
	mov	ax, word ptr es:[bx+9]	;@3D6D5
	mov	word ptr [bp-2], ax	;@3D6D9
	mov	bx, word ptr [bp+4]	;@3D6DC
	mov	es, word ptr ds:[662Ch]	;@3D6DF
	mov	bx, word ptr es:[bx+4]	;@3D6E3
	mov	es, word ptr ds:[65B6h]	;@3D6E7
	mov	ax, word ptr es:[bx+9]	;@3D6EB
	mov	word ptr [bp-4], ax	;@3D6EF
	or	di, di	;@3D6F2
	jne	@@1	;@3D6F4
	jmp	@@11	;@3D6F6
@@1:	mov	bx, word ptr [bp+6]	;@3D6F9
	mov	es, word ptr ds:[662Ch]	;@3D6FC
	mov	ax, word ptr es:[bx+0Ah]	;@3D700
	mov	bx, word ptr [bp+4]	;@3D704
	or	ax, word ptr es:[bx+0Ah]	;@3D707
	test	ax, 40h	;@3D70B
	jne	@@2	;@3D70E
	jmp	@@11	;@3D710
@@2:	mov	es, word ptr ds:[83A2h]	;@3D713
	test	byte ptr es:[di+6], 40h	;@3D717
	jne	@@3	;@3D71C
	jmp	@@11	;@3D71E
@@3:	mov	bx, word ptr [bp+6]	;@3D721
	mov	es, word ptr ds:[662Ch]	;@3D724
	test	word ptr es:[bx+0Ah], 40h	;@3D728
	je	@@5	;@3D72E
	mov	bx, word ptr [bp+4]	;@3D730
	test	word ptr es:[bx+0Ah], 40h	;@3D733
	jne	@@7	;@3D739
	mov	bx, word ptr [bp-4]	;@3D73B
	mov	es, word ptr ds:[6644h]	;@3D73E
	push	word ptr es:[bx+2]	;@3D742
	mov	es, word ptr ds:[83A2h]	;@3D746
	push	word ptr es:[di+0Ch]	;@3D74A
	mov	al, byte ptr [bp+8]	;@3D74E
	push	ax	;@3D751
	mov	al, 1	;@3D752
	push	ax	;@3D754
	call	RANK_CONVERSION	;@3D755
	cmp	ax, 7	;@3D758
	je	@@4	;@3D75B
	mov	si, 1	;@3D75D
@@4:	mov	es, word ptr ds:[6644h]	;@3D760
	mov	bx, word ptr [bp-4]	;@3D764
	mov	ax, word ptr es:[bx]	;@3D767
	mov	word ptr [bp-4], ax	;@3D76A
	jmp	short @@7	;@3D76D
@@5:	mov	bx, word ptr [bp-2]	;@3D76F
	mov	es, word ptr ds:[6644h]	;@3D772
	push	word ptr es:[bx+2]	;@3D776
	mov	es, word ptr ds:[83A2h]	;@3D77A
	push	word ptr es:[di+0Ch]	;@3D77E
	mov	al, byte ptr [bp+8]	;@3D782
	push	ax	;@3D785
	mov	al, 1	;@3D786
	push	ax	;@3D788
	call	RANK_CONVERSION	;@3D789
	cmp	ax, 7	;@3D78C
	je	@@6	;@3D78F
	mov	si, 2	;@3D791
@@6:	mov	es, word ptr ds:[6644h]	;@3D794
	mov	bx, word ptr [bp-2]	;@3D798
	mov	ax, word ptr es:[bx]	;@3D79B
	mov	word ptr [bp-2], ax	;@3D79E
@@7:	mov	es, word ptr ds:[83A2h]	;@3D7A1
	mov	di, word ptr es:[di+0Ah]	;@3D7A5
	jmp	short @@11	;@3D7A9
@@8:	mov	bx, word ptr [bp-2]	;@3D7AB
	mov	es, word ptr ds:[6644h]	;@3D7AE
	push	word ptr es:[bx+2]	;@3D7B2
	mov	bx, word ptr [bp-4]	;@3D7B6
	push	word ptr es:[bx+2]	;@3D7B9
	mov	es, word ptr ds:[83A2h]	;@3D7BD
	push	word ptr es:[di+0Ch]	;@3D7C1
	mov	al, byte ptr [bp+8]	;@3D7C5
	push	ax	;@3D7C8
	call	COMPARE_CONVERSIONS	;@3D7C9
	mov	word ptr [bp-6], ax	;@3D7CC
	or	si, si	;@3D7CF
	jne	@@9	;@3D7D1
	mov	si, word ptr [bp-6]	;@3D7D3
	jmp	short @@10	;@3D7D6
@@9:	cmp	word ptr [bp-6], 0	;@3D7D8
	je	@@10	;@3D7DC
	cmp	si, word ptr [bp-6]	;@3D7DE
	je	@@10	;@3D7E1
	mov	si, 3	;@3D7E3
@@10:	mov	es, word ptr ds:[83A2h]	;@3D7E6
	mov	di, word ptr es:[di+0Ah]	;@3D7EA
	mov	es, word ptr ds:[6644h]	;@3D7EE
	mov	bx, word ptr [bp-2]	;@3D7F2
	mov	ax, word ptr es:[bx]	;@3D7F5
	mov	word ptr [bp-2], ax	;@3D7F8
	mov	bx, word ptr [bp-4]	;@3D7FB
	mov	ax, word ptr es:[bx]	;@3D7FE
	mov	word ptr [bp-4], ax	;@3D801
@@11:	or	di, di	;@3D804
	je	@@12	;@3D806
	cmp	word ptr [bp-2], 0	;@3D808
	je	@@12	;@3D80C
	cmp	word ptr [bp-4], 0	;@3D80E
	je	@@12	;@3D812
	cmp	si, 3	;@3D814
	jne	@@8	;@3D817
@@12:	or	di, di	;@3D819
	je	@@17	;@3D81B
	cmp	si, 3	;@3D81D
	je	@@17	;@3D820
	mov	ax, word ptr [bp-2]	;@3D822
	cmp	ax, word ptr [bp-4]	;@3D825
	je	@@17	;@3D828
	cmp	word ptr [bp-2], 0	;@3D82A
	jne	@@15	;@3D82E
	cmp	si, 1	;@3D830
	jne	@@14	;@3D833
@@13:	mov	si, 3	;@3D835
	jmp	short @@17	;@3D838
@@14:	mov	si, 2	;@3D83A
	jmp	short @@17	;@3D83D
@@15:	cmp	si, 2	;@3D83F
	jne	@@16	;@3D842
	jmp	@@13	;@3D844
@@16:	mov	si, 1	;@3D846
@@17:	mov	ax, si	;@3D849
	cmp	ax, 1	;@3D84B
	je	@@18	;@3D84E
	cmp	ax, 2	;@3D850
	je	@@19	;@3D853
	jmp	short @@20	;@3D855
@@18:	mov	ax, word ptr [bp+6]	;@3D857
	jmp	short @@21	;@3D85A
@@19:	mov	ax, word ptr [bp+4]	;@3D85C
	jmp	short @@21	;@3D85F
@@20:	xor	ax, ax	;@3D861
@@21:	pop	di	;@3D863
	pop	si	;@3D864
	mov	sp, bp	;@3D865
	pop	bp	;@3D867
	dec	bp	;@3D868
	ret	8	;@3D869
ARGS_CONVERT_FOR_CANDIDATE:	inc	bp	;@3D86C
	push	bp	;@3D86D
	mov	bp, sp	;@3D86E
	sub	sp, 6	;@3D870
	push	si	;@3D873
	push	di	;@3D874
	mov	si, word ptr [bp+8]	;@3D875
	mov	bx, word ptr [bp+6]	;@3D878
	mov	es, word ptr ds:[662Ch]	;@3D87B
	test	byte ptr es:[bx+6], 10h	;@3D87F
	je	@@1	;@3D884
	mov	al, 0	;@3D886
	jmp	@@9	;@3D888
@@1:	mov	bx, word ptr [bp+6]	;@3D88B
	mov	es, word ptr ds:[662Ch]	;@3D88E
	mov	bx, word ptr es:[bx+4]	;@3D892
	mov	es, word ptr ds:[65B6h]	;@3D896
	mov	di, word ptr es:[bx+9]	;@3D89A
	mov	byte ptr [bp-5], 1	;@3D89E
	jmp	@@7	;@3D8A2
@@2:	mov	es, word ptr ds:[6644h]	;@3D8A5
	mov	ax, word ptr es:[di+2]	;@3D8A9
	mov	word ptr [bp-2], ax	;@3D8AD
	mov	es, word ptr ds:[83A2h]	;@3D8B0
	mov	bx, word ptr es:[si+0Ch]	;@3D8B4
	mov	ax, word ptr es:[bx+8]	;@3D8B8
	mov	word ptr [bp-4], ax	;@3D8BC
	push	word ptr [bp-2]	;@3D8BF
	push	word ptr es:[si+0Ch]	;@3D8C2
	mov	al, 1	;@3D8C6
	push	ax	;@3D8C8
	mov	al, 0	;@3D8C9
	push	ax	;@3D8CB
	call	RANK_CONVERSION	;@3D8CC
	cmp	ax, 2	;@3D8CF
	jg	@@6	;@3D8D2
	mov	es, word ptr ds:[65B6h]	;@3D8D4
	mov	bx, word ptr [bp-4]	;@3D8D8
	mov	bx, word ptr es:[bx]	;@3D8DB
	mov	al, byte ptr [bx+9EAh]	;@3D8DE
	mov	ah, 0	;@3D8E2
	test	word ptr [bp+4], ax	;@3D8E4
	jne	@@3	;@3D8E7
	xor	ax, ax	;@3D8E9
	push	ax	;@3D8EB
	push	word ptr [bp-4]	;@3D8EC
	mov	al, 0	;@3D8EF
	push	ax	;@3D8F1
	push	word ptr [bp+4]	;@3D8F2
	xor	ax, ax	;@3D8F5
	push	ax	;@3D8F7
	push	ax	;@3D8F8
	push	ss	;@3D8F9
	lea	ax, [bp-6]	;@3D8FA
	push	ax	;@3D8FD
	call	FIND_CONVERSION_FUNCTION	;@3D8FE
	or	ax, ax	;@3D901
	je	@@4	;@3D903
@@3:	mov	ax, 1	;@3D905
	jmp	short @@5	;@3D908
@@4:	xor	ax, ax	;@3D90A
@@5:	mov	byte ptr [bp-5], al	;@3D90C
	mov	es, word ptr ds:[83A2h]	;@3D90F
	mov	si, word ptr es:[si+0Ah]	;@3D913
	mov	es, word ptr ds:[6644h]	;@3D917
	mov	di, word ptr es:[di]	;@3D91B
	jmp	short @@7	;@3D91E
@@6:	mov	byte ptr [bp-5], 0	;@3D920
@@7:	or	si, si	;@3D924
	je	@@8	;@3D926
	cmp	byte ptr [bp-5], 0	;@3D928
	je	@@8	;@3D92C
	jmp	@@2	;@3D92E
@@8:	mov	al, byte ptr [bp-5]	;@3D931
@@9:	pop	di	;@3D934
	pop	si	;@3D935
	mov	sp, bp	;@3D936
	pop	bp	;@3D938
	dec	bp	;@3D939
	ret	6	;@3D93A
PICK_BEST_CANDIDATE:	inc	bp	;@3D93D
	push	bp	;@3D93E
	mov	bp, sp	;@3D93F
	sub	sp, 14h	;@3D941
	push	si	;@3D944
	push	di	;@3D945
	mov	word ptr [bp-6], 0	;@3D946
	mov	word ptr [bp-14h], 0	;@3D94B
	mov	byte ptr [bp-1], 0	;@3D950
	cmp	word ptr [bp+0Ah], 0	;@3D954
	jne	@@1	;@3D958
	mov	ax, word ptr [bp+8]	;@3D95A
	mov	word ptr [bp+0Ah], ax	;@3D95D
	mov	word ptr [bp+8], 0	;@3D960
@@1:	mov	si, word ptr [bp+0Ah]	;@3D965
	jmp	@@23	;@3D968
@@2:	mov	word ptr [bp-10h], 7	;@3D96B
	mov	es, word ptr ds:[662Ch]	;@3D970
	mov	ax, word ptr es:[si+4]	;@3D974
	mov	word ptr [bp-0Ch], ax	;@3D978
	test	byte ptr es:[si+6], 10h	;@3D97B
	je	@@3	;@3D980
	mov	ax, 1	;@3D982
	jmp	short @@4	;@3D985
@@3:	xor	ax, ax	;@3D987
@@4:	mov	byte ptr [bp-1], al	;@3D989
	mov	bx, word ptr [bp-0Ch]	;@3D98C
	mov	es, word ptr ds:[65B6h]	;@3D98F
	test	byte ptr es:[bx+0Ch], 4	;@3D993
	je	@@5	;@3D998
	mov	ax, 1	;@3D99A
	jmp	short @@6	;@3D99D
@@5:	xor	ax, ax	;@3D99F
@@6:	mov	byte ptr [bp-11h], al	;@3D9A1
	mov	bx, word ptr [bp-0Ch]	;@3D9A4
	mov	es, word ptr ds:[65B6h]	;@3D9A7
	mov	ax, word ptr es:[bx+9]	;@3D9AB
	mov	word ptr [bp-4], ax	;@3D9AF
	mov	bx, word ptr [bp+0Ch]	;@3D9B2
	mov	es, word ptr ds:[83A2h]	;@3D9B5
	mov	di, word ptr es:[bx+0Ch]	;@3D9B9
	cmp	byte ptr [bp-1], 0	;@3D9BD
	je	@@7	;@3D9C1
	test	byte ptr es:[di+6], 40h	;@3D9C3
	je	@@7	;@3D9C8
	mov	ax, 1	;@3D9CA
	jmp	short @@8	;@3D9CD
@@7:	xor	ax, ax	;@3D9CF
@@8:	mov	byte ptr [bp-12h], al	;@3D9D1
	cmp	byte ptr [bp-12h], 0	;@3D9D4
	je	@@9	;@3D9D8
	mov	es, word ptr ds:[662Ch]	;@3D9DA
	test	word ptr es:[si+0Ah], 40h	;@3D9DE
	je	@@9	;@3D9E4
	mov	es, word ptr ds:[83A2h]	;@3D9E6
	mov	di, word ptr es:[di+0Ah]	;@3D9EA
	mov	byte ptr [bp-12h], 0	;@3D9EE
@@9:	cmp	byte ptr [bp-1], 0	;@3D9F2
	je	@@16	;@3D9F6
	mov	al, byte ptr [bp-12h]	;@3D9F8
	mov	ah, 0	;@3D9FB
	or	ax, ax	;@3D9FD
	jne	@@16	;@3D9FF
	mov	es, word ptr ds:[662Ch]	;@3DA01
	test	word ptr es:[si+0Ah], 40h	;@3DA05
	jne	@@16	;@3DA0B
	jmp	short @@18	;@3DA0D
@@10:	cmp	word ptr [bp-4], 0	;@3DA0F
	jne	@@13	;@3DA13
	cmp	byte ptr [bp-11h], 0	;@3DA15
	je	@@11	;@3DA19
	cmp	byte ptr [bp+4], 0	;@3DA1B
	je	@@11	;@3DA1F
	mov	ax, 1	;@3DA21
	jmp	short @@12	;@3DA24
@@11:	xor	ax, ax	;@3DA26
@@12:	mov	word ptr [bp-10h], ax	;@3DA28
	jmp	short @@15	;@3DA2B
@@13:	mov	bx, word ptr [bp-4]	;@3DA2D
	mov	es, word ptr ds:[6644h]	;@3DA30
	push	word ptr es:[bx+2]	;@3DA34
	mov	es, word ptr ds:[83A2h]	;@3DA38
	push	word ptr es:[di+0Ch]	;@3DA3C
	mov	al, byte ptr [bp+4]	;@3DA40
	push	ax	;@3DA43
	mov	al, byte ptr [bp-12h]	;@3DA44
	push	ax	;@3DA47
	call	RANK_CONVERSION	;@3DA48
	mov	word ptr [bp-0Eh], ax	;@3DA4B
	cmp	ax, word ptr [bp-10h]	;@3DA4E
	jge	@@14	;@3DA51
	mov	word ptr [bp-10h], ax	;@3DA53
@@14:	mov	es, word ptr ds:[6644h]	;@3DA56
	mov	bx, word ptr [bp-4]	;@3DA5A
	mov	ax, word ptr es:[bx]	;@3DA5D
	mov	word ptr [bp-4], ax	;@3DA60
@@15:	mov	es, word ptr ds:[83A2h]	;@3DA63
	mov	di, word ptr es:[di+0Ah]	;@3DA67
	mov	byte ptr [bp-12h], 0	;@3DA6B
@@16:	cmp	word ptr [bp-10h], 1	;@3DA6F
	jle	@@17	;@3DA73
	or	di, di	;@3DA75
	jne	@@10	;@3DA77
@@17:	cmp	word ptr [bp-4], 0	;@3DA79
	je	@@19	;@3DA7D
	mov	bx, word ptr [bp-4]	;@3DA7F
	mov	es, word ptr ds:[6644h]	;@3DA82
	cmp	word ptr es:[bx+8], 0	;@3DA86
	jne	@@19	;@3DA8B
@@18:	mov	word ptr [bp-10h], 0	;@3DA8D
@@19:	cmp	word ptr [bp-10h], 0	;@3DA92
	jle	@@22	;@3DA96
	inc	word ptr [bp-14h]	;@3DA98
	cmp	word ptr [bp-6], 0	;@3DA9B
	jne	@@20	;@3DA9F
	mov	word ptr [bp-6], si	;@3DAA1
	jmp	short @@22	;@3DAA4
@@20:	mov	bx, word ptr [bp+0Ch]	;@3DAA6
	mov	es, word ptr ds:[83A2h]	;@3DAA9
	push	word ptr es:[bx+0Ch]	;@3DAAD
	mov	al, byte ptr [bp+4]	;@3DAB1
	push	ax	;@3DAB4
	push	si	;@3DAB5
	push	word ptr [bp-6]	;@3DAB6
	call	PREFER_CANDIDATE	;@3DAB9
	mov	word ptr [bp-0Ah], ax	;@3DABC
	cmp	word ptr [bp-0Ah], 0	;@3DABF
	jne	@@21	;@3DAC3
	mov	word ptr [bp-8], si	;@3DAC5
	jmp	short @@22	;@3DAC8
@@21:	mov	ax, word ptr [bp-0Ah]	;@3DACA
	mov	word ptr [bp-6], ax	;@3DACD
	mov	word ptr [bp-14h], 1	;@3DAD0
@@22:	mov	es, word ptr ds:[662Ch]	;@3DAD5
	mov	si, word ptr es:[si+13h]	;@3DAD9
	or	si, si	;@3DADD
	jne	@@23	;@3DADF
	mov	si, word ptr [bp+8]	;@3DAE1
	mov	word ptr [bp+8], 0	;@3DAE4
@@23:	or	si, si	;@3DAE9
	je	@@24	;@3DAEB
	jmp	@@2	;@3DAED
@@24:	mov	bx, word ptr [bp+0Ch]	;@3DAF0
	mov	es, word ptr ds:[83A2h]	;@3DAF3
	cmp	word ptr es:[bx+16h], 0	;@3DAF7
	je	@@28	;@3DAFC
	cmp	word ptr [bp-14h], 1	;@3DAFE
	ja	@@25	;@3DB02
	cmp	word ptr [bp-14h], 1	;@3DB04
	jne	@@28	;@3DB08
	cmp	word ptr [bp+6], 0	;@3DB0A
	je	@@28	;@3DB0E
	cmp	byte ptr [bp+4], 0	;@3DB10
	je	@@28	;@3DB14
	push	word ptr es:[bx+0Ch]	;@3DB16
	push	word ptr [bp-6]	;@3DB1A
	push	word ptr [bp+6]	;@3DB1D
	call	ARGS_CONVERT_FOR_CANDIDATE	;@3DB20
	or	al, al	;@3DB23
	je	@@28	;@3DB25
@@25:	mov	ax, 0BCh	;@3DB27
	push	ax	;@3DB2A
	cmp	word ptr [bp-14h], 1	;@3DB2B
	jne	@@26	;@3DB2F
	mov	bx, word ptr [bp-6]	;@3DB31
	mov	es, word ptr ds:[662Ch]	;@3DB34
	push	word ptr es:[bx+2]	;@3DB38
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@3DB3C
	jmp	short @@27	;@3DB41
@@26:	push	word ptr [bp-8]	;@3DB43
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@3DB46
@@27:	push	dx	;@3DB4B
	push	ax	;@3DB4C
	push	word ptr [bp-6]	;@3DB4D
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@3DB50
	push	dx	;@3DB55
	push	ax	;@3DB56
	mov	bx, word ptr [bp+0Ch]	;@3DB57
	mov	es, word ptr ds:[83A2h]	;@3DB5A
	push	word ptr es:[bx+16h]	;@3DB5E
	push	word ptr es:[bx+18h]	;@3DB62
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@3DB66
@@28:	mov	ax, word ptr [bp-6]	;@3DB6B
	pop	di	;@3DB6E
	pop	si	;@3DB6F
	mov	sp, bp	;@3DB70
	pop	bp	;@3DB72
	dec	bp	;@3DB73
	ret	0Ah	;@3DB74
	push	bp	;@3DB77
	mov	bp, sp	;@3DB78
	dec	sp	;@3DB7A
	dec	sp	;@3DB7B
	push	si	;@3DB7C
	push	di	;@3DB7D
	mov	si, word ptr [bp+0Ch]	;@3DB7E
	mov	di, word ptr [bp+0Ah]	;@3DB81
	push	si	;@3DB84
	push	di	;@3DB85
	push	word ptr [bp+8]	;@3DB86
	xor	ax, ax	;@3DB89
	push	ax	;@3DB8B
	mov	al, 0	;@3DB8C
	push	ax	;@3DB8E
	call	PICK_BEST_CANDIDATE	;@3DB8F
	mov	word ptr [bp-2], ax	;@3DB92
	cmp	word ptr [bp-2], 0	;@3DB95
	je	@@29	;@3DB99
	jmp	short @@30	;@3DB9B
@@29:	push	si	;@3DB9D
	push	di	;@3DB9E
	push	word ptr [bp+8]	;@3DB9F
	push	word ptr [bp+6]	;@3DBA2
	mov	al, 1	;@3DBA5
	push	ax	;@3DBA7
	call	PICK_BEST_CANDIDATE	;@3DBA8
@@30:	pop	di	;@3DBAB
	pop	si	;@3DBAC
	mov	sp, bp	;@3DBAD
	pop	bp	;@3DBAF
	retf	8	;@3DBB0
FIND_CONVERSION_FUNCTION:	inc	bp	;@3DBB3
	push	bp	;@3DBB4
	mov	bp, sp	;@3DBB5
	sub	sp, 10h	;@3DBB7
	push	si	;@3DBBA
	push	di	;@3DBBB
	les	bx, dword ptr [bp+4]	;@3DBBC
	mov	byte ptr es:[bx], 0	;@3DBBF
	mov	word ptr [bp-8], 0	;@3DBC3
	mov	byte ptr [bp-0Dh], 0	;@3DBC8
	mov	word ptr [bp-4], 0	;@3DBCC
	mov	word ptr [bp-2], 0	;@3DBD1
	push	word ptr ds:[640Ch]	;@3DBD6
	push	word ptr [bp+10h]	;@3DBDA
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@3DBDD
	mov	word ptr [bp-6], ax	;@3DBE2
	cmp	word ptr [bp-6], 0	;@3DBE5
	jne	@@1	;@3DBE9
	xor	ax, ax	;@3DBEB
	jmp	short @@2	;@3DBED
@@1:	mov	bx, word ptr [bp-6]	;@3DBEF
	mov	es, word ptr ds:[7AC0h]	;@3DBF2
	mov	ax, word ptr es:[bx+6]	;@3DBF6
@@2:	mov	di, ax	;@3DBFA
	jmp	@@27	;@3DBFC
@@3:	mov	es, word ptr ds:[662Ch]	;@3DBFF
	mov	bx, word ptr es:[di+4]	;@3DC03
	mov	es, word ptr ds:[65B6h]	;@3DC07
	mov	si, word ptr es:[bx+7]	;@3DC0B
	cmp	byte ptr [bp+0Eh], 0	;@3DC0F
	je	@@5	;@3DC13
	push	word ptr [bp+12h]	;@3DC15
	push	si	;@3DC18
	mov	ax, 2	;@3DC19
	push	ax	;@3DC1C
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@3DC1D
@@4:	mov	byte ptr [bp-9], al	;@3DC22
	jmp	@@24	;@3DC25
@@5:	cmp	word ptr [bp+0Ch], 0	;@3DC28
	jne	@@6	;@3DC2C
	jmp	@@22	;@3DC2E
@@6:	cmp	word ptr [bp+12h], 0	;@3DC31
	je	@@8	;@3DC35
	push	word ptr [bp+12h]	;@3DC37
	push	si	;@3DC3A
	mov	ax, 2	;@3DC3B
	push	ax	;@3DC3E
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@3DC3F
	or	al, al	;@3DC44
	je	@@8	;@3DC46
@@7:	mov	word ptr [bp-8], 1	;@3DC48
	mov	byte ptr [bp-0Dh], 1	;@3DC4D
	mov	word ptr [bp-4], di	;@3DC51
	jmp	@@28	;@3DC54
@@8:	cmp	word ptr [bp+0Ch], 80h	;@3DC57
	jne	@@15	;@3DC5C
	mov	es, word ptr ds:[65B6h]	;@3DC5E
	mov	bx, word ptr es:[si]	;@3DC62
	test	byte ptr [bx+9EAh], 14h	;@3DC65
	je	@@9	;@3DC6A
	test	byte ptr es:[si+2], 20h	;@3DC6C
	je	@@9	;@3DC71
	mov	ax, word ptr es:[si+7]	;@3DC73
	jmp	short @@10	;@3DC77
@@9:	mov	ax, si	;@3DC79
@@10:	mov	es, word ptr ds:[65B6h]	;@3DC7B
	mov	bx, ax	;@3DC7F
	cmp	word ptr es:[bx], 0Dh	;@3DC81
	jne	@@13	;@3DC85
	mov	bx, word ptr es:[si]	;@3DC87
	test	byte ptr [bx+9EAh], 14h	;@3DC8A
	je	@@11	;@3DC8F
	test	byte ptr es:[si+2], 20h	;@3DC91
	je	@@11	;@3DC96
	mov	ax, word ptr es:[si+7]	;@3DC98
	jmp	short @@12	;@3DC9C
@@11:	mov	ax, si	;@3DC9E
@@12:	mov	es, word ptr ds:[65B6h]	;@3DCA0
	mov	bx, ax	;@3DCA4
	cmp	byte ptr es:[bx+0Dh], 0Bh	;@3DCA6
	jne	@@13	;@3DCAB
	mov	ax, 1	;@3DCAD
	jmp	short @@14	;@3DCB0
@@13:	xor	ax, ax	;@3DCB2
@@14:	jmp	short @@18	;@3DCB4
@@15:	mov	es, word ptr ds:[65B6h]	;@3DCB6
	mov	bx, word ptr es:[si]	;@3DCBA
	test	byte ptr [bx+9EAh], 14h	;@3DCBD
	je	@@16	;@3DCC2
	test	byte ptr es:[si+2], 20h	;@3DCC4
	je	@@16	;@3DCC9
	mov	bx, word ptr es:[si+7]	;@3DCCB
	mov	ax, word ptr es:[bx]	;@3DCCF
	jmp	short @@17	;@3DCD2
@@16:	mov	es, word ptr ds:[65B6h]	;@3DCD4
	mov	ax, word ptr es:[si]	;@3DCD8
	dec	ax	;@3DCDB
@@17:	mov	bx, ax	;@3DCDC
	mov	al, byte ptr [bx+9EBh]	;@3DCDE
	and	al, byte ptr [bp+0Ch]	;@3DCE2
@@18:	mov	byte ptr [bp-9], al	;@3DCE5
	cmp	byte ptr [bp-9], 0	;@3DCE8
	je	@@20	;@3DCEC
	cmp	word ptr [bp+12h], 0	;@3DCEE
	je	@@19	;@3DCF2
	push	word ptr [bp+12h]	;@3DCF4
	push	si	;@3DCF7
	mov	al, 0	;@3DCF8
	push	ax	;@3DCFA
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@3DCFB
	or	al, al	;@3DD00
	je	@@20	;@3DD02
@@19:	mov	ax, 1	;@3DD04
	jmp	short @@21	;@3DD07
@@20:	xor	ax, ax	;@3DD09
@@21:	jmp	@@4	;@3DD0B
@@22:	push	word ptr [bp+12h]	;@3DD0E
	push	si	;@3DD11
	mov	al, 0	;@3DD12
	push	ax	;@3DD14
	call	MATCH_RANK	;@3DD15
	mov	word ptr [bp-10h], ax	;@3DD18
	cmp	word ptr [bp-10h], 0	;@3DD1B
	jne	@@23	;@3DD1F
	push	word ptr [bp+12h]	;@3DD21
	push	si	;@3DD24
	mov	al, 0	;@3DD25
	push	ax	;@3DD27
	mov	al, 1	;@3DD28
	push	ax	;@3DD2A
	push	cs	;@3DD2B
	call	IS_STANDARD_CONVERSION	;@3DD2C
	jmp	@@4	;@3DD2F
@@23:	jmp	@@7	;@3DD32
@@24:	cmp	byte ptr [bp-9], 0	;@3DD35
	je	@@26	;@3DD39
	inc	word ptr [bp-8]	;@3DD3B
	cmp	word ptr [bp-8], 1	;@3DD3E
	jne	@@25	;@3DD42
	mov	word ptr [bp-4], di	;@3DD44
	jmp	short @@26	;@3DD47
@@25:	mov	word ptr [bp-2], di	;@3DD49
@@26:	mov	es, word ptr ds:[662Ch]	;@3DD4C
	mov	di, word ptr es:[di+13h]	;@3DD50
@@27:	or	di, di	;@3DD54
	je	@@28	;@3DD56
	jmp	@@3	;@3DD58
@@28:	cmp	word ptr [bp-8], 0	;@3DD5B
	je	@@29	;@3DD5F
	jmp	@@36	;@3DD61
@@29:	mov	bx, word ptr [bp+10h]	;@3DD64
	mov	es, word ptr ds:[65B6h]	;@3DD67
	mov	bx, word ptr es:[bx+5]	;@3DD6B
	mov	es, word ptr ds:[615Ah]	;@3DD6F
	mov	ax, word ptr es:[bx+0Ch]	;@3DD73
	jmp	short @@35	;@3DD77
@@30:	push	word ptr [bp+12h]	;@3DD79
	mov	bx, word ptr [bp-0Ch]	;@3DD7C
	mov	es, word ptr ds:[6624h]	;@3DD7F
	push	word ptr es:[bx+2]	;@3DD83
	mov	al, byte ptr [bp+0Eh]	;@3DD87
	push	ax	;@3DD8A
	push	word ptr [bp+0Ch]	;@3DD8B
	push	word ptr [bp+0Ah]	;@3DD8E
	push	word ptr [bp+8]	;@3DD91
	push	word ptr [bp+6]	;@3DD94
	push	word ptr [bp+4]	;@3DD97
	call	FIND_CONVERSION_FUNCTION	;@3DD9A
	mov	di, ax	;@3DD9D
	or	di, di	;@3DD9F
	je	@@34	;@3DDA1
	cmp	di, word ptr [bp-4]	;@3DDA3
	je	@@34	;@3DDA6
	inc	word ptr [bp-8]	;@3DDA8
	push	word ptr [bp+12h]	;@3DDAB
	mov	es, word ptr ds:[662Ch]	;@3DDAE
	mov	bx, word ptr es:[di+4]	;@3DDB2
	mov	es, word ptr ds:[65B6h]	;@3DDB6
	push	word ptr es:[bx+7]	;@3DDBA
	mov	al, 0	;@3DDBE
	push	ax	;@3DDC0
	call	MATCH_RANK	;@3DDC1
	or	ax, ax	;@3DDC4
	je	@@32	;@3DDC6
	mov	al, byte ptr [bp-0Dh]	;@3DDC8
	mov	ah, 0	;@3DDCB
	or	ax, ax	;@3DDCD
	jne	@@31	;@3DDCF
	mov	word ptr [bp-8], 1	;@3DDD1
@@31:	mov	byte ptr [bp-0Dh], 1	;@3DDD6
@@32:	cmp	word ptr [bp-8], 1	;@3DDDA
	jne	@@33	;@3DDDE
	mov	word ptr [bp-4], di	;@3DDE0
	jmp	short @@34	;@3DDE3
@@33:	mov	word ptr [bp-2], di	;@3DDE5
@@34:	mov	es, word ptr ds:[6624h]	;@3DDE8
	mov	bx, word ptr [bp-0Ch]	;@3DDEC
	mov	ax, word ptr es:[bx]	;@3DDEF
@@35:	mov	word ptr [bp-0Ch], ax	;@3DDF2
	cmp	word ptr [bp-0Ch], 0	;@3DDF5
	je	@@36	;@3DDF9
	jmp	@@30	;@3DDFB
@@36:	cmp	word ptr [bp-8], 1	;@3DDFE
	ja	@@37	;@3DE02
	cmp	word ptr [bp-8], 1	;@3DE04
	jne	@@42	;@3DE08
	mov	es, word ptr ds:[65B6h]	;@3DE0A
	mov	bx, word ptr [bp+12h]	;@3DE0E
	mov	bx, word ptr es:[bx]	;@3DE11
	test	byte ptr [bx+9EAh], 14h	;@3DE14
	je	@@42	;@3DE19
	mov	bx, word ptr [bp+12h]	;@3DE1B
	test	byte ptr es:[bx+2], 20h	;@3DE1E
	je	@@42	;@3DE23
	push	word ptr es:[bx+7]	;@3DE25
	push	word ptr [bp+10h]	;@3DE29
	mov	al, 1	;@3DE2C
	push	ax	;@3DE2E
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@3DE2F
	or	al, al	;@3DE34
	je	@@42	;@3DE36
@@37:	cmp	word ptr [bp+0Ah], 0	;@3DE38
	jne	@@38	;@3DE3C
	mov	word ptr [bp-4], 0	;@3DE3E
	jmp	short @@41	;@3DE43
@@38:	les	bx, dword ptr [bp+4]	;@3DE45
	mov	al, byte ptr es:[bx]	;@3DE48
	mov	ah, 0	;@3DE4B
	or	ax, ax	;@3DE4D
	jne	@@41	;@3DE4F
	mov	ax, 0BCh	;@3DE51
	push	ax	;@3DE54
	push	word ptr [bp-4]	;@3DE55
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@3DE58
	push	dx	;@3DE5D
	push	ax	;@3DE5E
	cmp	word ptr [bp-8], 1	;@3DE5F
	jbe	@@39	;@3DE63
	push	word ptr [bp-2]	;@3DE65
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@3DE68
	jmp	short @@40	;@3DE6D
@@39:	mov	dx, ds	;@3DE6F
	mov	ax, 1464h	;@3DE71
@@40:	push	dx	;@3DE74
	push	ax	;@3DE75
	push	word ptr [bp+0Ah]	;@3DE76
	push	word ptr [bp+8]	;@3DE79
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@3DE7C
@@41:	les	bx, dword ptr [bp+4]	;@3DE81
	mov	byte ptr es:[bx], 1	;@3DE84
@@42:	mov	ax, word ptr [bp-4]	;@3DE88
	pop	di	;@3DE8B
	pop	si	;@3DE8C
	mov	sp, bp	;@3DE8D
	pop	bp	;@3DE8F
	dec	bp	;@3DE90
	ret	10h	;@3DE91
L3DE94:	push	bp	;@3DE94
	mov	bp, sp	;@3DE95
	sub	sp, 0Ah	;@3DE97
	push	si	;@3DE9A
	push	di	;@3DE9B
	mov	di, word ptr [bp+0Eh]	;@3DE9C
	or	di, di	;@3DE9F
	je	@@1	;@3DEA1
	cmp	word ptr [bp+0Ch], 0	;@3DEA3
	jne	@@2	;@3DEA7
@@1:	xor	ax, ax	;@3DEA9
	jmp	@@12	;@3DEAB
@@2:	mov	word ptr [bp-2], 0	;@3DEAE
	mov	byte ptr [bp-3], 0	;@3DEB3
	mov	es, word ptr ds:[65B6h]	;@3DEB7
	mov	bx, word ptr [bp+0Ch]	;@3DEBB
	mov	bx, word ptr es:[bx]	;@3DEBE
	test	byte ptr [bx+9EAh], 40h	;@3DEC1
	je	@@3	;@3DEC6
	push	di	;@3DEC8
	push	word ptr [bp+0Ch]	;@3DEC9
	mov	al, byte ptr [bp+0Ah]	;@3DECC
	push	ax	;@3DECF
	xor	ax, ax	;@3DED0
	push	ax	;@3DED2
	push	word ptr [bp+8]	;@3DED3
	push	word ptr [bp+6]	;@3DED6
	push	ss	;@3DED9
	lea	ax, [bp-3]	;@3DEDA
	push	ax	;@3DEDD
	call	FIND_CONVERSION_FUNCTION	;@3DEDE
	mov	word ptr [bp-2], ax	;@3DEE1
@@3:	mov	al, byte ptr [bp-3]	;@3DEE4
	mov	ah, 0	;@3DEE7
	or	ax, ax	;@3DEE9
	je	@@4	;@3DEEB
	jmp	@@11	;@3DEED
@@4:	mov	es, word ptr ds:[65B6h]	;@3DEF0
	mov	bx, word ptr es:[di]	;@3DEF4
	test	byte ptr [bx+9EAh], 40h	;@3DEF7
	jne	@@5	;@3DEFC
	jmp	@@11	;@3DEFE
@@5:	push	word ptr [bp+0Ch]	;@3DF01
	xor	ax, ax	;@3DF04
	mov	dx, 1	;@3DF06
	push	ax	;@3DF09
	push	dx	;@3DF0A
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3DF0B
	push	ax	;@3DF10
	xor	ax, ax	;@3DF11
	push	ax	;@3DF13
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@3DF14
	mov	si, ax	;@3DF19
	mov	es, word ptr ds:[65B6h]	;@3DF1B
	mov	bx, word ptr es:[di+5]	;@3DF1F
	mov	es, word ptr ds:[615Ah]	;@3DF23
	test	word ptr es:[bx+18h], 4	;@3DF27
	je	@@6	;@3DF2D
	push	word ptr ds:[60E4h]	;@3DF2F
	xor	ax, ax	;@3DF33
	xor	dx, dx	;@3DF35
	push	ax	;@3DF37
	push	dx	;@3DF38
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3DF39
	push	ax	;@3DF3E
	push	si	;@3DF3F
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@3DF40
	mov	si, ax	;@3DF45
@@6:	push	di	;@3DF47
	xor	ax, ax	;@3DF48
	mov	dx, 1	;@3DF4A
	push	ax	;@3DF4D
	push	dx	;@3DF4E
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3DF4F
	push	ax	;@3DF54
	push	si	;@3DF55
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@3DF56
	mov	si, ax	;@3DF5B
	mov	es, word ptr ds:[83A2h]	;@3DF5D
	or	byte ptr es:[si+6], 40h	;@3DF61
	mov	ax, 1	;@3DF66
	push	ax	;@3DF69
	xor	ax, ax	;@3DF6A
	push	ax	;@3DF6C
	push	si	;@3DF6D
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@3DF6E
	mov	si, ax	;@3DF73
	mov	es, word ptr ds:[83A2h]	;@3DF75
	mov	ax, word ptr [bp+8]	;@3DF79
	mov	word ptr es:[si+16h], ax	;@3DF7C
	mov	ax, word ptr [bp+6]	;@3DF80
	mov	word ptr es:[si+18h], ax	;@3DF83
	push	word ptr ds:[63A8h]	;@3DF87
	push	di	;@3DF8B
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@3DF8C
	mov	word ptr [bp-6], ax	;@3DF91
	cmp	word ptr [bp-6], 0	;@3DF94
	jne	@@7	;@3DF98
	xor	ax, ax	;@3DF9A
	jmp	short @@8	;@3DF9C
@@7:	mov	bx, word ptr [bp-6]	;@3DF9E
	mov	es, word ptr ds:[7AC0h]	;@3DFA1
	mov	ax, word ptr es:[bx+6]	;@3DFA5
@@8:	mov	word ptr [bp-8], ax	;@3DFA9
	push	si	;@3DFAC
	push	word ptr [bp-8]	;@3DFAD
	xor	ax, ax	;@3DFB0
	push	ax	;@3DFB2
	push	ax	;@3DFB3
	mov	al, 0	;@3DFB4
	push	ax	;@3DFB6
	call	PICK_BEST_CANDIDATE	;@3DFB7
	mov	word ptr [bp-0Ah], ax	;@3DFBA
	push	si	;@3DFBD
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@3DFBE
	cmp	word ptr [bp-0Ah], 0	;@3DFC3
	je	@@11	;@3DFC7
	cmp	word ptr [bp-2], 0	;@3DFC9
	je	@@10	;@3DFCD
	push	di	;@3DFCF
	mov	bx, word ptr [bp-2]	;@3DFD0
	mov	es, word ptr ds:[662Ch]	;@3DFD3
	mov	bx, word ptr es:[bx+4]	;@3DFD7
	mov	es, word ptr ds:[65B6h]	;@3DFDB
	push	word ptr es:[bx+7]	;@3DFDF
	mov	al, 0	;@3DFE3
	push	ax	;@3DFE5
	call	MATCH_RANK	;@3DFE6
	or	ax, ax	;@3DFE9
	je	@@10	;@3DFEB
	cmp	word ptr [bp+8], 0	;@3DFED
	jne	@@9	;@3DFF1
	mov	word ptr [bp-0Ah], 0	;@3DFF3
	jmp	short @@10	;@3DFF8
@@9:	mov	ax, 0BCh	;@3DFFA
	push	ax	;@3DFFD
	push	word ptr [bp-2]	;@3DFFE
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@3E001
	push	dx	;@3E006
	push	ax	;@3E007
	push	word ptr [bp-0Ah]	;@3E008
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@3E00B
	push	dx	;@3E010
	push	ax	;@3E011
	push	word ptr [bp+8]	;@3E012
	push	word ptr [bp+6]	;@3E015
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@3E018
@@10:	mov	ax, word ptr [bp-0Ah]	;@3E01D
	mov	word ptr [bp-2], ax	;@3E020
@@11:	mov	ax, word ptr [bp-2]	;@3E023
@@12:	pop	di	;@3E026
	pop	si	;@3E027
	mov	sp, bp	;@3E028
	pop	bp	;@3E02A
	retf	0Ah	;@3E02B
	push	bp	;@3E02E
	mov	bp, sp	;@3E02F
	sub	sp, 4	;@3E031
	push	si	;@3E034
	push	di	;@3E035
	mov	si, word ptr [bp+0Ah]	;@3E036
	mov	es, word ptr ds:[83A2h]	;@3E039
	mov	bx, word ptr es:[si+8]	;@3E03D
	mov	es, word ptr ds:[65B6h]	;@3E041
	mov	bx, word ptr es:[bx]	;@3E045
	mov	al, byte ptr [bx+9EAh]	;@3E048
	mov	ah, 0	;@3E04C
	test	ax, 40h	;@3E04E
	je	@@13	;@3E051
	cmp	word ptr [bp+6], 0	;@3E053
	jne	@@14	;@3E057
	cmp	word ptr [bp+8], 0	;@3E059
	jne	@@14	;@3E05D
@@13:	jmp	short @@16	;@3E05F
@@14:	push	word ptr [bp+6]	;@3E061
	mov	es, word ptr ds:[83A2h]	;@3E064
	push	word ptr es:[si+8]	;@3E068
	mov	al, 0	;@3E06C
	push	ax	;@3E06E
	push	word ptr [bp+8]	;@3E06F
	push	word ptr es:[si+16h]	;@3E072
	push	word ptr es:[si+18h]	;@3E076
	push	ss	;@3E07A
	lea	ax, [bp-3]	;@3E07B
	push	ax	;@3E07E
	call	FIND_CONVERSION_FUNCTION	;@3E07F
	mov	di, ax	;@3E082
	or	di, di	;@3E084
	je	@@16	;@3E086
	push	di	;@3E088
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@3E089
	mov	word ptr [bp-2], ax	;@3E08E
	mov	es, word ptr ds:[662Ch]	;@3E091
	cmp	word ptr es:[di+0Fh], 2	;@3E095
	je	@@15	;@3E09A
	mov	bx, word ptr es:[di]	;@3E09C
	mov	ax, word ptr es:[bx+4]	;@3E09F
	mov	bx, word ptr [bp-2]	;@3E0A3
	mov	es, word ptr ds:[83A2h]	;@3E0A6
	mov	word ptr es:[bx+0Eh], ax	;@3E0AA
@@15:	mov	ax, 2Fh	;@3E0AE
	push	ax	;@3E0B1
	push	si	;@3E0B2
	push	word ptr [bp-2]	;@3E0B3
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@3E0B6
	push	ax	;@3E0BB
	xor	ax, ax	;@3E0BC
	push	ax	;@3E0BE
	push	ax	;@3E0BF
	push	ax	;@3E0C0
	push	ax	;@3E0C1
	push	ax	;@3E0C2
	db	9Ah, 8Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x8e	;@3E0C3
	mov	si, ax	;@3E0C8
	push	si	;@3E0CA
	xor	ax, ax	;@3E0CB
	push	ax	;@3E0CD
	push	ax	;@3E0CE
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@3E0CF
	mov	si, ax	;@3E0D4
@@16:	mov	ax, si	;@3E0D6
	pop	di	;@3E0D8
	pop	si	;@3E0D9
	mov	sp, bp	;@3E0DA
	pop	bp	;@3E0DC
	retf	6	;@3E0DD
O097	ends

G3E0E0	segment byte public 'CODE'
	db	9Fh, 3, 4Bh, 3, 23h, 3, 0C7h, 2, 0BBh, 2, 0AAh, 2, 5Fh, 2, 0Eh	;@3E0E0
	db	2, 0E8h, 0, 48h, 0, 12h, 7, 0FFh, 6, 0AEh, 5, 9Ch, 5, 0D9h, 0Bh
	db	0C3h, 0Bh, 0B9h, 0Bh, 0AFh, 0Bh, 0E1h, 0Fh, 0C9h, 0Fh, 0C2h, 0Fh
	db	0B3h, 0Fh, 0ACh, 0Fh, 87h, 0Fh, 7Eh, 0Fh, 0EFh, 0Eh, 0DBh, 0Eh
	db	0CBh, 0Eh, 0A2h, 0Eh, 6Eh, 0Dh, 0B2h, 0Ch, 90h, 0Ch, 50h, 0Ch
	db	42h, 11h, 36h, 11h, 29h, 11h, 0FCh, 10h, 8Bh, 10h, 7Eh, 10h, 74h
	db	10h, 31h, 10h, 0FFh, 0Fh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G3E0E0	ends

O098	segment para public 'CODE'
	assume	cs:O098
LOWER_OP48_TO_TEMP_SYMBOL:	push	bp	;@3E140
	mov	bp, sp	;@3E141
	sub	sp, 6	;@3E143
	push	si	;@3E146
	push	di	;@3E147
	mov	di, word ptr [bp+6]	;@3E148
	push	ds	;@3E14B
	mov	ax, 6162h	;@3E14C
	push	ax	;@3E14F
	mov	ax, 6	;@3E150
	push	ax	;@3E153
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@3E154
	mov	word ptr [bp-2], ax	;@3E159
	mov	es, word ptr ds:[6162h]	;@3E15C
	mov	bx, word ptr [bp-2]	;@3E160
	mov	ax, word ptr ds:[6374h]	;@3E163
	mov	word ptr es:[bx], ax	;@3E166
	mov	ax, word ptr [bp-2]	;@3E169
	mov	word ptr ds:[6374h], ax	;@3E16C
	push	word ptr ds:[6378h]	;@3E16F
	mov	al, 1	;@3E173
	push	ax	;@3E175
	db	9Ah, 34h, 0, 0D8h, 2	; lcall 0x2d8, 0x34	;@3E176
	mov	bx, word ptr [bp-2]	;@3E17B
	mov	es, word ptr ds:[6162h]	;@3E17E
	mov	word ptr es:[bx+2], ax	;@3E182
	mov	bx, word ptr es:[bx+2]	;@3E186
	mov	es, word ptr ds:[662Ch]	;@3E18A
	mov	al, byte ptr es:[bx+7]	;@3E18E
	and	al, 7	;@3E192
	or	al, 20h	;@3E194
	mov	bx, word ptr [bp-2]	;@3E196
	mov	es, word ptr ds:[6162h]	;@3E199
	mov	bx, word ptr es:[bx+2]	;@3E19D
	mov	es, word ptr ds:[662Ch]	;@3E1A1
	mov	byte ptr es:[bx+7], al	;@3E1A5
	xor	si, si	;@3E1A9
	mov	es, word ptr ds:[83A2h]	;@3E1AB
	mov	ax, word ptr es:[di+0Eh]	;@3E1AF
	mov	word ptr [bp-4], ax	;@3E1B3
	mov	bx, word ptr [bp-4]	;@3E1B6
	mov	es, word ptr ds:[662Ch]	;@3E1B9
	mov	ax, word ptr es:[bx+4]	;@3E1BD
	mov	word ptr [bp-6], ax	;@3E1C1
	cmp	word ptr [bp-4], 0	;@3E1C4
	jne	@@1	;@3E1C8
	push	word ptr ds:[64B8h]	;@3E1CA
	xor	ax, ax	;@3E1CE
	xor	dx, dx	;@3E1D0
	push	ax	;@3E1D2
	push	dx	;@3E1D3
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3E1D4
	push	ax	;@3E1D9
	push	si	;@3E1DA
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@3E1DB
	mov	si, ax	;@3E1E0
	mov	es, word ptr ds:[83A2h]	;@3E1E2
	or	byte ptr es:[si+6], 1	;@3E1E6
	push	word ptr ds:[64B8h]	;@3E1EB
	xor	ax, ax	;@3E1EF
	xor	dx, dx	;@3E1F1
	push	ax	;@3E1F3
	push	dx	;@3E1F4
	jmp	@@5	;@3E1F5
@@1:	mov	bx, word ptr [bp-4]	;@3E1F8
	mov	es, word ptr ds:[662Ch]	;@3E1FB
	cmp	word ptr es:[bx+15h], 0	;@3E1FF
	je	@@2	;@3E204
	push	word ptr ds:[60E4h]	;@3E206
	xor	ax, ax	;@3E20A
	xor	dx, dx	;@3E20C
	push	ax	;@3E20E
	push	dx	;@3E20F
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3E210
	push	ax	;@3E215
	push	si	;@3E216
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@3E217
	mov	si, ax	;@3E21C
	mov	es, word ptr ds:[83A2h]	;@3E21E
	or	byte ptr es:[si+6], 1	;@3E222
	push	word ptr ds:[60E4h]	;@3E227
	mov	ax, word ptr es:[di+0Ch]	;@3E22B
	cwd	;@3E22F
	push	dx	;@3E230
	push	ax	;@3E231
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3E232
	jmp	short @@4	;@3E237
@@2:	mov	bx, word ptr [bp-6]	;@3E239
	mov	es, word ptr ds:[65B6h]	;@3E23C
	test	byte ptr es:[bx+0Ch], 40h	;@3E240
	je	@@3	;@3E245
	push	word ptr ds:[60E4h]	;@3E247
	xor	ax, ax	;@3E24B
	xor	dx, dx	;@3E24D
	push	ax	;@3E24F
	push	dx	;@3E250
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3E251
	push	ax	;@3E256
	push	si	;@3E257
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@3E258
	mov	si, ax	;@3E25D
	mov	es, word ptr ds:[83A2h]	;@3E25F
	or	byte ptr es:[si+6], 1	;@3E263
@@3:	push	word ptr [bp-4]	;@3E268
	db	9Ah, 9Dh, 0, 0D8h, 2	; lcall 0x2d8, 0x9d	;@3E26B
@@4:	push	ax	;@3E270
	push	si	;@3E271
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@3E272
	mov	si, ax	;@3E277
	mov	es, word ptr ds:[83A2h]	;@3E279
	or	byte ptr es:[si+6], 1	;@3E27D
	push	word ptr ds:[60E4h]	;@3E282
	mov	bx, word ptr [bp-4]	;@3E286
	mov	es, word ptr ds:[662Ch]	;@3E289
	xor	ax, ax	;@3E28D
	push	ax	;@3E28F
	push	word ptr es:[bx+15h]	;@3E290
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3E294
	push	ax	;@3E299
	push	si	;@3E29A
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@3E29B
	mov	si, ax	;@3E2A0
	mov	es, word ptr ds:[83A2h]	;@3E2A2
	or	byte ptr es:[si+6], 1	;@3E2A6
	push	word ptr ds:[60E4h]	;@3E2AB
	mov	ax, word ptr es:[di+0Ah]	;@3E2AF
	cwd	;@3E2B3
	push	dx	;@3E2B4
	push	ax	;@3E2B5
@@5:	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3E2B6
	push	ax	;@3E2BB
	push	si	;@3E2BC
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@3E2BD
	mov	si, ax	;@3E2C2
	mov	es, word ptr ds:[83A2h]	;@3E2C4
	or	byte ptr es:[si+6], 1	;@3E2C8
	mov	es, word ptr ds:[83A2h]	;@3E2CD
	mov	word ptr es:[di], 1	;@3E2D1
	mov	bx, word ptr [bp-2]	;@3E2D6
	mov	es, word ptr ds:[6162h]	;@3E2D9
	mov	ax, word ptr es:[bx+2]	;@3E2DD
	mov	es, word ptr ds:[83A2h]	;@3E2E1
	mov	word ptr es:[di+0Ah], ax	;@3E2E5
	mov	word ptr es:[di+0Eh], 0	;@3E2E9
	mov	word ptr es:[di+0Ch], 0	;@3E2EF
	mov	ax, word ptr ds:[6378h]	;@3E2F5
	mov	word ptr es:[di+8], ax	;@3E2F8
	push	si	;@3E2FC
	db	9Ah, 2Fh, 0, 20h, 3	; lcall 0x320, 0x2f	;@3E2FD
	mov	bx, word ptr [bp-2]	;@3E302
	mov	es, word ptr ds:[6162h]	;@3E305
	mov	word ptr es:[bx+4], ax	;@3E309
	mov	al, 1	;@3E30D
	push	ax	;@3E30F
	db	9Ah, 0D4h, 0, 28h, 3	; lcall 0x328, 0xd4	;@3E310
	pop	di	;@3E315
	pop	si	;@3E316
	mov	sp, bp	;@3E317
	pop	bp	;@3E319
	retf	2	;@3E31A
MAKE_STEP_CONSTANT:	push	bp	;@3E31D
	mov	bp, sp	;@3E31E
	push	si	;@3E320
	mov	si, word ptr [bp+6]	;@3E321
	mov	es, word ptr ds:[65B6h]	;@3E324
	mov	bx, word ptr es:[si]	;@3E328
	test	byte ptr [bx+9EAh], 2	;@3E32B
	je	@@1	;@3E330
	push	si	;@3E332
	push	ds	;@3E333
	mov	ax, 9D7h	;@3E334
	push	ax	;@3E337
	db	9Ah, 98h, 0, 0D8h, 2	; lcall 0x2d8, 0x98	;@3E338
	jmp	short @@6	;@3E33D
@@1:	mov	es, word ptr ds:[65B6h]	;@3E33F
	mov	bx, word ptr es:[si]	;@3E343
	test	byte ptr [bx+9EAh], 14h	;@3E346
	je	@@4	;@3E34B
	cmp	word ptr es:[si], 10h	;@3E34D
	jne	@@2	;@3E351
	mov	ax, word ptr ds:[64B8h]	;@3E353
	jmp	short @@3	;@3E356
@@2:	mov	ax, word ptr ds:[60E4h]	;@3E358
@@3:	push	ax	;@3E35B
	mov	es, word ptr ds:[65B6h]	;@3E35C
	push	word ptr es:[si+7]	;@3E360
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3E364
	push	dx	;@3E369
	push	ax	;@3E36A
	jmp	short @@5	;@3E36B
@@4:	push	si	;@3E36D
	xor	ax, ax	;@3E36E
	mov	dx, 1	;@3E370
	push	ax	;@3E373
	push	dx	;@3E374
@@5:	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3E375
@@6:	pop	si	;@3E37A
	pop	bp	;@3E37B
	retf	2	;@3E37C
LOWER_EXPR_TREE:	push	bp	;@3E37F
	mov	bp, sp	;@3E380
	sub	sp, 0Ch	;@3E382
	push	si	;@3E385
	push	di	;@3E386
	mov	di, word ptr [bp+6]	;@3E387
	mov	si, di	;@3E38A
	cmp	sp, 912Ch	;@3E38C
	jae	@@1	;@3E390
	mov	ax, 6	;@3E392
	push	ax	;@3E395
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@3E396
	pop	cx	;@3E39B
@@1:	or	si, si	;@3E39C
	jne	@@2	;@3E39E
	jmp	@@9	;@3E3A0
@@2:	mov	es, word ptr ds:[83A2h]	;@3E3A3
	mov	word ptr es:[si+4], 0	;@3E3A7
	mov	bx, word ptr es:[si+8]	;@3E3AD
	mov	es, word ptr ds:[65B6h]	;@3E3B1
	cmp	word ptr es:[bx], 15h	;@3E3B5
	jne	@@3	;@3E3B9
	mov	es, word ptr ds:[83A2h]	;@3E3BB
	mov	bx, word ptr es:[si+8]	;@3E3BF
	mov	es, word ptr ds:[65B6h]	;@3E3C3
	mov	bx, word ptr es:[bx+5]	;@3E3C7
	mov	es, word ptr ds:[615Ah]	;@3E3CB
	mov	ax, word ptr es:[bx+4]	;@3E3CF
	mov	es, word ptr ds:[83A2h]	;@3E3D3
	jmp	short @@4	;@3E3D7
@@3:	mov	es, word ptr ds:[83A2h]	;@3E3D9
	mov	bx, word ptr es:[si+8]	;@3E3DD
	mov	es, word ptr ds:[65B6h]	;@3E3E1
	cmp	word ptr es:[bx], 0Dh	;@3E3E5
	jne	@@5	;@3E3E9
	mov	es, word ptr ds:[83A2h]	;@3E3EB
	mov	bx, word ptr es:[si+8]	;@3E3EF
	mov	es, word ptr ds:[65B6h]	;@3E3F3
	cmp	byte ptr es:[bx+0Dh], 0Bh	;@3E3F7
	jne	@@5	;@3E3FC
	mov	es, word ptr ds:[83A2h]	;@3E3FE
	mov	bx, word ptr es:[si+8]	;@3E402
	mov	es, word ptr ds:[65B6h]	;@3E406
	mov	bx, word ptr es:[bx+7]	;@3E40A
	cmp	word ptr es:[bx], 12h	;@3E40E
	jne	@@5	;@3E412
	mov	es, word ptr ds:[83A2h]	;@3E414
	mov	ax, word ptr ds:[6378h]	;@3E418
@@4:	mov	word ptr es:[si+8], ax	;@3E41B
@@5:	mov	es, word ptr ds:[83A2h]	;@3E41F
	mov	ax, word ptr es:[si]	;@3E423
	mov	word ptr [bp-8], ax	;@3E426
	mov	cx, 11h	;@3E429
	mov	bx, 5F0h	;@3E42C
@@6:	mov	ax, word ptr cs:[bx]	;@3E42F
	cmp	ax, word ptr [bp-8]	;@3E432
	je	@@7	;@3E435
	inc	bx	;@3E437
	inc	bx	;@3E438
	loop	@@6	;@3E439
	jmp	@@8	;@3E43B
@@7:	jmp	word ptr cs:[bx+22h]	;@3E43E
	db	8Eh, 6, 0A2h, 83h, 26h, 0C7h, 4, 31h, 0, 0E9h, 8Fh, 2, 8Eh, 6	;@3E442
	db	0A2h, 83h, 26h, 8Bh, 45h, 0Ch, 89h, 46h, 0F4h, 8Bh, 5Eh, 0F4h
	db	26h, 8Ah, 47h, 0Ch, 88h, 46h, 0F6h, 26h, 8Ah, 47h, 0Dh, 88h, 46h
	db	0F7h, 0FFh, 76h, 0F4h, 9Ah, 6Bh, 0, 0D8h, 2, 8Eh, 6, 0A2h, 83h
	db	26h, 0C7h, 4, 33h, 0, 26h, 0FFh, 75h, 0Ah, 90h, 0Eh, 0E8h, 0F0h
	db	2, 8Eh, 6, 0A2h, 83h, 26h, 89h, 44h, 0Ah, 8Ah, 46h, 0F7h, 26h
	db	88h, 44h, 0Ch, 8Ah, 46h, 0F6h, 26h, 88h, 44h, 0Dh, 0E9h, 54h, 2
	db	57h, 0Eh, 0E8h, 9Eh, 0FCh, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Dh, 0Ah
	db	8Eh, 6, ',f&', 8Ah, 47h, 7, 0B4h, 0, 0D1h, 0F8h, 0D1h, 0F8h, 0D1h
	db	0F8h, 48h, 8Bh, 0D8h, 83h, 0FBh, 6, 77h, 44h, 0D1h, 0E3h, 2Eh
	db	0FFh, 0A7h, 0E2h, 5, 8Eh, 6, 0A2h, 83h, 26h, 0C7h, 4, 5, 0, 0EBh
	db	32h, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Dh, 0Ah, 8Eh, 6, ',f&', 80h
	db	4Fh, 6, 4, 0EBh, 1Fh, 8Eh, 6, 0A2h, 83h, 26h, 0C7h, 4, 4, 0, 26h
	db	0FFh, 75h, 0Ah, 9Ah, 66h, 0, 28h, 3, 50h, 0FFh, 1Eh, 50h, 83h
	db	8Eh, 6, 0A2h, 83h, 26h, 89h, 44h, 0Ch, 8Eh, 6, 0A2h, 83h, 26h
	db	0FFh, 75h, 0Ah, 9Ah, 66h, 0, 28h, 3, 8Eh, 6, 0A2h, 83h, 26h, 89h
	db	44h, 0Ah, 26h, 0FFh, 74h, 0Ah, 9Ah, 89h, 0, 28h, 3, 8Eh, 6, 0A2h
	db	83h, 26h, 89h, 44h, 4, 0E9h, 0C2h, 1, 8Eh, 6, 0A2h, 83h, 26h, 0FFh
	db	75h, 0Ah, 0Eh, 0E8h, 44h, 0FEh, 8Eh, 6, 0A2h, 83h, 26h, 89h, 44h
	db	0Ah, 26h, 0FFh, 75h, 0Ch, 0Eh, 0E8h, 34h, 0FEh, 8Eh, 6, 0A2h, 83h
	db	26h, 89h, 44h, 0Ch, 26h, 83h, 7Ch, 0Ch, 0, 75h, 3, 0E9h, 94h, 1
	db	8Eh, 6, 0A2h, 83h, 26h, 8Bh, 44h, 0Ch, 89h, 46h, 0FEh, 8Bh, 5Eh
	db	0FEh, 26h, 8Bh, 47h, 0Ah, 89h, 46h, 0FCh, 83h, 7Eh, 0FCh, 0, 75h
	db	7, 26h, 8Bh, 47h, 0Ch, 0E9h, 1, 1, 8Bh, 5Eh, 0FCh, 8Eh, 6, 0A2h
	db	83h, 26h, 8Bh, 47h, 0Ah, 89h, 46h, 0FAh, 8Bh, 5Eh, 0FEh, 26h, 8Bh
	db	47h, 0Ch, 8Bh, 5Eh, 0FCh, 0EBh, 17h, 8Bh, 46h, 0FAh, 89h, 46h
	db	0FCh, 8Bh, 5Eh, 0FCh, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 47h, 0Ah, 89h
	db	46h, 0FAh, 8Bh, 46h, 0FEh, 26h, 89h, 47h, 0Ah, 8Bh, 46h, 0FCh
	db	89h, 46h, 0FEh, 83h, 7Eh, 0FAh, 0, 75h, 0D9h, 8Eh, 6, 0A2h, 83h
	db	8Bh, 46h, 0FEh, 26h, 89h, 44h, 0Ch, 0E9h, 23h, 1, 8Eh, 6, 0A2h
	db	83h, 26h, 0FFh, 75h, 0Ch, 0Eh, 0E8h, 0A5h, 0FDh, 8Eh, 6, 0A2h
	db	83h, 26h, 89h, 44h, 0Ch, 26h, 0FFh, 75h, 0Ah, 0Eh, 0E8h, 95h, 0FDh
	db	8Eh, 6, 0A2h, 83h, 26h, 89h, 44h, 0Ah, 26h, 8Bh, 5Ch, 8, 8Eh, 6
	db	0B6h, 65h, 26h, 83h, 3Fh, 11h, 74h, 3, 0E9h, 0EEh, 0, 8Eh, 6, 0A2h
	db	83h, 26h, 0C7h, 44h, 2, 13h, 0, 26h, 8Bh, 5Ch, 0Ch, 26h, 0C7h
	db	47h, 2, 13h, 0, 26h, 8Bh, 5Ch, 0Ah, 26h, 0C7h, 47h, 2, 13h, 0
	db	26h, 0C6h, 44h, 6, 0, 26h, 0C6h, 44h, 7, 0, 0E9h, 0EAh, 0, 8Eh
	db	6, 0A2h, 83h, 26h, 0F6h, 45h, 6, 2, 74h, 5, 0B8h, 23h, 0, 0EBh
	db	1Ah, 0B8h, 13h, 0, 0EBh, 15h, 0EBh, 13h, 8Eh, 6, 0A2h, 83h, 26h
	db	0F6h, 45h, 6, 2, 74h, 5, 0B8h, 24h, 0, 0EBh, 0E7h, 0B8h, 14h, 0
	db	8Eh, 6, 0A2h, 83h, 26h, 89h, 4, 26h, 0FFh, 75h, 0Ah, 0Eh, 0E8h
	db	18h, 0FDh, 8Eh, 6, 0A2h, 83h, 26h, 89h, 44h, 0Ah, 26h, 8Bh, 5Dh
	db	0Ah, 26h, 0FFh, 77h, 8, 0Eh, 0E8h, 0A2h, 0FCh, 50h, 0Eh, 0E8h
	db	0FFh, 0FCh, 8Eh, 6, 0A2h, 83h, 26h, 89h, 44h, 0Ch, 0EBh, 67h, 0EBh
	db	51h, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Dh, 0Ah, 26h, 8Bh, 5Fh, 8, 8Eh
	db	6, 0B6h, 65h, 26h, 8Bh, 1Fh, 0F6h, 87h, 0EAh, 9, 14h, 74h, 23h
	db	8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Dh, 0Ch, 26h, 8Bh, 5Fh, 8, 8Eh, 6
	db	0B6h, 65h, 26h, 8Bh, 1Fh, 0F6h, 87h, 0EAh, 9, 14h, 74h, 9, 8Eh
	db	6, 0A2h, 83h, 26h, 0C7h, 4, 2Ch, 0
@@8:	mov	es, word ptr ds:[83A2h]	;@3E6C9
	push	word ptr es:[di+0Ch]	;@3E6CD
	push	cs	;@3E6D1
	call	LOWER_EXPR_TREE	;@3E6D2
	mov	es, word ptr ds:[83A2h]	;@3E6D5
	mov	word ptr es:[si+0Ch], ax	;@3E6D9
	mov	es, word ptr ds:[83A2h]	;@3E6DD
	push	word ptr es:[di+0Ah]	;@3E6E1
	push	cs	;@3E6E5
	call	LOWER_EXPR_TREE	;@3E6E6
	mov	es, word ptr ds:[83A2h]	;@3E6E9
	mov	word ptr es:[si+0Ah], ax	;@3E6ED
	mov	es, word ptr ds:[83A2h]	;@3E6F1
	mov	byte ptr es:[si+6], 0	;@3E6F5
	mov	byte ptr es:[si+7], 0	;@3E6FA
	cmp	word ptr es:[si], 0	;@3E6FF
	je	@@9	;@3E703
	mov	bx, word ptr es:[si+8]	;@3E705
	mov	es, word ptr ds:[65B6h]	;@3E709
	mov	ax, word ptr es:[bx]	;@3E70D
	mov	es, word ptr ds:[83A2h]	;@3E710
	mov	word ptr es:[si+2], ax	;@3E714
@@9:	mov	ax, si	;@3E718
	pop	di	;@3E71A
	pop	si	;@3E71B
	mov	sp, bp	;@3E71C
	pop	bp	;@3E71E
	retf	2	;@3E71F
	db	94h, 3, 94h, 3, 94h, 3, 0C6h, 3, 89h, 3, 89h, 3, 0A7h, 3, 0, 0	;@3E722
	db	1, 0, 2, 0, 3, 0, 5, 0, 7, 0, 9, 0, 12h, 0, 33h, 0, 35h, 0, 36h
	db	0, 39h, 0, 3Bh, 0, 3Fh, 0, 40h, 0, 42h, 0, 48h, 0, 0B1h, 5, 62h
	db	3, 0B1h, 5, 0B1h, 5, 0B1h, 5, 0B1h, 5, 4Ch, 5, 8Eh, 4, 0B1h, 5
	db	4Ah, 5, 0EFh, 3, 0B1h, 5, 0Eh, 3, 0EEh, 4, 5, 5, 2, 3, 5Dh, 3
	push	bp	;@3E774
	mov	bp, sp	;@3E775
	dec	sp	;@3E777
	dec	sp	;@3E778
	push	word ptr [bp+6]	;@3E779
	push	cs	;@3E77C
	call	LOWER_EXPR_TREE	;@3E77D
	mov	word ptr [bp-2], ax	;@3E780
	mov	sp, bp	;@3E783
	pop	bp	;@3E785
	retf	2	;@3E786
O098	ends

G3E789	segment byte public 'CODE'
	db	0E2h, 3, 0D1h, 3, 0B7h, 3, 30h, 3, 59h, 2, 38h, 2, 27h, 2, 0FBh	;@3E789
	db	1, 0D3h, 1, 0C0h, 1, 80h, 1, 79h, 1, 5Eh, 1, 57h, 1, 35h, 1, 2Eh
	db	1, 1Bh, 1, 14h, 1, 0F5h, 0, 0DAh, 0, 0D3h, 0, 9Eh, 0, 97h, 0, 39h
	db	0, 17h, 0, 0, 0, 0, 0, 0
G3E789	ends

O099	segment para public 'CODE'
	assume	cs:O099
L3E7C0:	push	bp	;@3E7C0
	mov	bp, sp	;@3E7C1
	mov	dx, word ptr [bp+0Ch]	;@3E7C3
	mov	ax, word ptr [bp+0Ah]	;@3E7C6
	add	ax, word ptr [bp+6]	;@3E7C9
	adc	dx, word ptr [bp+8]	;@3E7CC
	pop	bp	;@3E7CF
	retf	8	;@3E7D0
	push	bp	;@3E7D3
	mov	bp, sp	;@3E7D4
	mov	dx, word ptr [bp+0Ch]	;@3E7D6
	mov	ax, word ptr [bp+0Ah]	;@3E7D9
	add	ax, word ptr [bp+6]	;@3E7DC
	adc	dx, word ptr [bp+8]	;@3E7DF
	pop	bp	;@3E7E2
	retf	8	;@3E7E3
	push	bp	;@3E7E6
	mov	bp, sp	;@3E7E7
	mov	dx, word ptr [bp+0Ch]	;@3E7E9
	mov	ax, word ptr [bp+0Ah]	;@3E7EC
	sub	ax, word ptr [bp+6]	;@3E7EF
	sbb	dx, word ptr [bp+8]	;@3E7F2
	pop	bp	;@3E7F5
	retf	8	;@3E7F6
	push	bp	;@3E7F9
	mov	bp, sp	;@3E7FA
	mov	dx, word ptr [bp+0Ch]	;@3E7FC
	mov	ax, word ptr [bp+0Ah]	;@3E7FF
	sub	ax, word ptr [bp+6]	;@3E802
	sbb	dx, word ptr [bp+8]	;@3E805
	pop	bp	;@3E808
	retf	8	;@3E809
L3E80C:	push	bp	;@3E80C
	mov	bp, sp	;@3E80D
	mov	cx, word ptr [bp+0Ch]	;@3E80F
	mov	bx, word ptr [bp+0Ah]	;@3E812
	mov	dx, word ptr [bp+8]	;@3E815
	mov	ax, word ptr [bp+6]	;@3E818
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@3E81B
	pop	bp	;@3E820
	retf	8	;@3E821
L3E824:	push	bp	;@3E824
	mov	bp, sp	;@3E825
	mov	cx, word ptr [bp+0Ch]	;@3E827
	mov	bx, word ptr [bp+0Ah]	;@3E82A
	mov	dx, word ptr [bp+8]	;@3E82D
	mov	ax, word ptr [bp+6]	;@3E830
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@3E833
	pop	bp	;@3E838
	retf	8	;@3E839
	push	bp	;@3E83C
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
	db	9Ah, 0C9h, 2, 0, 0	; lcall 0, 0x2c9	;@3E85B
@@2:	pop	bp	;@3E860
	retf	8	;@3E861
	push	bp	;@3E864
	mov	bp, sp	;@3E865
	mov	ax, word ptr [bp+6]	;@3E867
	or	ax, word ptr [bp+8]	;@3E86A
	jne	@@3	;@3E86D
	mov	dx, word ptr [bp+0Ch]	;@3E86F
	mov	ax, word ptr [bp+0Ah]	;@3E872
	jmp	short @@4	;@3E875
@@3:	push	word ptr [bp+8]	;@3E877
	push	word ptr [bp+6]	;@3E87A
	push	word ptr [bp+0Ch]	;@3E87D
	push	word ptr [bp+0Ah]	;@3E880
	db	9Ah, 0CDh, 2, 0, 0	; lcall 0, 0x2cd	;@3E883
@@4:	pop	bp	;@3E888
	retf	8	;@3E889
	push	bp	;@3E88C
	mov	bp, sp	;@3E88D
	push	word ptr [bp+8]	;@3E88F
	push	word ptr [bp+6]	;@3E892
	push	word ptr [bp+0Ch]	;@3E895
	push	word ptr [bp+0Ah]	;@3E898
	db	9Ah, 0D2h, 2, 0, 0	; lcall 0, 0x2d2	;@3E89B
	pop	bp	;@3E8A0
	retf	8	;@3E8A1
	push	bp	;@3E8A4
	mov	bp, sp	;@3E8A5
	mov	ax, word ptr [bp+6]	;@3E8A7
	or	ax, word ptr [bp+8]	;@3E8AA
	jne	@@5	;@3E8AD
	xor	dx, dx	;@3E8AF
	xor	ax, ax	;@3E8B1
	jmp	short @@6	;@3E8B3
@@5:	push	word ptr [bp+8]	;@3E8B5
	push	word ptr [bp+6]	;@3E8B8
	push	word ptr [bp+0Ch]	;@3E8BB
	push	word ptr [bp+0Ah]	;@3E8BE
	db	9Ah, 0D7h, 2, 0, 0	; lcall 0, 0x2d7	;@3E8C1
@@6:	pop	bp	;@3E8C6
	retf	8	;@3E8C7
	push	bp	;@3E8CA
	mov	bp, sp	;@3E8CB
	mov	dx, word ptr [bp+0Ch]	;@3E8CD
	mov	ax, word ptr [bp+0Ah]	;@3E8D0
	and	ax, word ptr [bp+6]	;@3E8D3
	and	dx, word ptr [bp+8]	;@3E8D6
	pop	bp	;@3E8D9
	retf	8	;@3E8DA
	push	bp	;@3E8DD
	mov	bp, sp	;@3E8DE
	mov	dx, word ptr [bp+0Ch]	;@3E8E0
	mov	ax, word ptr [bp+0Ah]	;@3E8E3
	or	ax, word ptr [bp+6]	;@3E8E6
	or	dx, word ptr [bp+8]	;@3E8E9
	pop	bp	;@3E8EC
	retf	8	;@3E8ED
	push	bp	;@3E8F0
	mov	bp, sp	;@3E8F1
	mov	dx, word ptr [bp+0Ch]	;@3E8F3
	mov	ax, word ptr [bp+0Ah]	;@3E8F6
	xor	ax, word ptr [bp+6]	;@3E8F9
	xor	dx, word ptr [bp+8]	;@3E8FC
	pop	bp	;@3E8FF
	retf	8	;@3E900
	push	bp	;@3E903
	mov	bp, sp	;@3E904
	cmp	word ptr [bp+8], 0	;@3E906
	jg	@@8	;@3E90A
	jl	@@7	;@3E90C
	cmp	word ptr [bp+6], 0	;@3E90E
	jae	@@8	;@3E912
@@7:	mov	cl, byte ptr [bp+6]	;@3E914
	neg	cl	;@3E917
	mov	dx, word ptr [bp+0Ch]	;@3E919
	mov	ax, word ptr [bp+0Ah]	;@3E91C
	db	9Ah, 8Bh, 3, 0, 0	; lcall 0, 0x38b	;@3E91F
	jmp	short @@9	;@3E924
@@8:	mov	dx, word ptr [bp+0Ch]	;@3E926
	mov	ax, word ptr [bp+0Ah]	;@3E929
	mov	cl, byte ptr [bp+6]	;@3E92C
	db	9Ah, 6Ch, 3, 0, 0	; lcall 0, 0x36c	;@3E92F
@@9:	pop	bp	;@3E934
	retf	8	;@3E935
	push	bp	;@3E938
	mov	bp, sp	;@3E939
	cmp	word ptr [bp+8], 0	;@3E93B
	jg	@@11	;@3E93F
	jl	@@10	;@3E941
	cmp	word ptr [bp+6], 0	;@3E943
	jae	@@11	;@3E947
@@10:	mov	cl, byte ptr [bp+6]	;@3E949
	neg	cl	;@3E94C
	mov	dx, word ptr [bp+0Ch]	;@3E94E
	mov	ax, word ptr [bp+0Ah]	;@3E951
	db	9Ah, 0E3h, 3, 0, 0	; lcall 0, 0x3e3	;@3E954
	jmp	short @@12	;@3E959
@@11:	mov	dx, word ptr [bp+0Ch]	;@3E95B
	mov	ax, word ptr [bp+0Ah]	;@3E95E
	mov	cl, byte ptr [bp+6]	;@3E961
	db	9Ah, 6Ch, 3, 0, 0	; lcall 0, 0x36c	;@3E964
@@12:	pop	bp	;@3E969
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
	push	bp	;@3E9D7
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
L3EA36:	push	bp	;@3EA36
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
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@3EA7B
	push	ss	;@3EA80
	lea	ax, [bp-0Ah]	;@3EA81
	push	ax	;@3EA84
	push	ds	;@3EA85
	mov	ax, 9CDh	;@3EA86
	push	ax	;@3EA89
	db	9Ah, 6, 0, 50h, 0	; lcall 0x50, 6	;@3EA8A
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
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3EACA
	mov	word ptr [bp-2], ax	;@3EACF
	push	word ptr [bp+4]	;@3EAD2
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@3EAD5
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
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3EAFC
	mov	word ptr [bp-2], ax	;@3EB01
	push	si	;@3EB04
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@3EB05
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
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@3EB2E
	push	si	;@3EB33
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3EB34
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
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@3EBA4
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
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@3EBC1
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
	db	9Ah, 0A2h, 0, 0D8h, 2	; lcall 0x2d8, 0xa2	;@3EBD7
	mov	si, ax	;@3EBDC
	push	word ptr ds:[83A2h]	;@3EBDE
	push	si	;@3EBE2
	push	word ptr ds:[83A2h]	;@3EBE3
	push	di	;@3EBE7
	mov	cx, 1Ah	;@3EBE8
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@3EBEB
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
	db	0E8h, 44h, 28h	; call SIMPLIFY_NODE	;@3EC28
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
	db	0E8h, 0Bh, 28h	; call SIMPLIFY_NODE	;@3EC61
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
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@3ECA6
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
	db	0E8h, 98h, 27h	; call SIMPLIFY_NODE	;@3ECD4
	mov	es, word ptr ds:[83A2h]	;@3ECD7
	mov	word ptr es:[si+0Ah], ax	;@3ECDB
	cmp	word ptr es:[si+0Ah], 0	;@3ECDF
	jne	@@1	;@3ECE4
	push	si	;@3ECE6
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3ECE7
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
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@3EDB8
	mov	es, word ptr ds:[83A2h]	;@3EDBD
	mov	bx, word ptr es:[si+8]	;@3EDC1
	mov	es, word ptr ds:[65B6h]	;@3EDC5
	mov	bx, word ptr es:[bx]	;@3EDC9
	test	byte ptr [bx+9EAh], 20h	;@3EDCC
	je	@@10	;@3EDD1
	push	ss	;@3EDD3
	lea	ax, [bp-0Eh]	;@3EDD4
	push	ax	;@3EDD7
	db	9Ah, 43h, 1, 60h, 0	; lcall 0x60, 0x143	;@3EDD8
	jmp	short @@11	;@3EDDD
@@10:	push	ss	;@3EDDF
	lea	ax, [bp-0Eh]	;@3EDE0
	push	ax	;@3EDE3
	db	9Ah, 0Fh, 1, 60h, 0	; lcall 0x60, 0x10f	;@3EDE4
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
	db	9Ah, 9Fh, 1, 60h, 0	; lcall 0x60, 0x19f	;@3EE59
	jmp	short @@15	;@3EE5E
@@14:	mov	es, word ptr ds:[83A2h]	;@3EE60
	push	word ptr es:[si+0Ch]	;@3EE64
	push	word ptr es:[si+0Ah]	;@3EE68
	push	ss	;@3EE6C
	lea	ax, [bp-0Eh]	;@3EE6D
	push	ax	;@3EE70
	db	9Ah, 71h, 1, 60h, 0	; lcall 0x60, 0x171	;@3EE71
@@15:	push	word ptr ds:[83A2h]	;@3EE76
	mov	ax, si	;@3EE7A
	add	ax, 0Ah	;@3EE7C
	push	ax	;@3EE7F
	push	ss	;@3EE80
	lea	ax, [bp-0Eh]	;@3EE81
	push	ax	;@3EE84
	mov	ax, 0Ah	;@3EE85
	push	ax	;@3EE88
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@3EE89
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
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3EEAF
	push	ax	;@3EEB4
	push	dx	;@3EEB5
	mov	es, word ptr ds:[83A2h]	;@3EEB6
	mov	bx, word ptr es:[si+0Ah]	;@3EEBA
	push	word ptr es:[bx+8]	;@3EEBE
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3EEC2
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
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3EF4C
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
	call	L3EA36	;@3EF71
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
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3EFE9
	push	si	;@3EFEE
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3EFEF
	jmp	short @@6	;@3EFF4
@@5:	push	di	;@3EFF6
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3EFF7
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
	db	0E8h, 0A7h, 23h	; call SIMPLIFY_NODE	;@3F0C5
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
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3F248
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
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3F2F1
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
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@3F30B
	push	ss	;@3F310
	lea	ax, [bp-18h]	;@3F311
	push	ax	;@3F314
	push	word ptr ds:[83A2h]	;@3F315
	mov	ax, di	;@3F319
	add	ax, 0Ah	;@3F31B
	push	ax	;@3F31E
	mov	ax, 0Ah	;@3F31F
	push	ax	;@3F322
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@3F323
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
	db	9Ah, 98h, 0, 0D8h, 2	; lcall 0x2d8, 0x98	;@3F33D
@@4:	mov	word ptr [bp-1Ah], ax	;@3F342
	push	di	;@3F345
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3F346
	push	si	;@3F34B
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3F34C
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
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3F3A8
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
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@3F3E2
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
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@3F48C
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
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3F4C1
	push	ax	;@3F4C6
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@3F4C7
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
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@3F4FC
	mov	es, word ptr ds:[83A2h]	;@3F501
	mov	word ptr es:[di+8], ax	;@3F505
@@14:	mov	es, word ptr ds:[83A2h]	;@3F509
	mov	byte ptr es:[di+6], 1	;@3F50D
	push	di	;@3F512
	db	9Ah, 3Eh, 0, 0F8h, 1	; lcall 0x1f8, 0x3e	;@3F513
	push	ax	;@3F518
	cmp	word ptr [bp+4], 0	;@3F519
	jne	@@15	;@3F51D
	xor	ax, ax	;@3F51F
	jmp	short @@16	;@3F521
@@15:	mov	ax, 4	;@3F523
@@16:	push	ax	;@3F526
	push	word ptr [bp+4]	;@3F527
	db	0E8h, 42h, 1Fh	; call SIMPLIFY_NODE	;@3F52A
	mov	si, ax	;@3F52D
	jmp	short @@18	;@3F52F
@@17:	push	di	;@3F531
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@3F532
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
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3F56D
	push	word ptr [bp+6]	;@3F572
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3F575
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
	db	9Ah, 48h, 0, 0D8h, 2	; lcall 0x2d8, 0x48	;@3F5AE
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
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@3F632
	push	ss	;@3F637
	lea	ax, [bp-1Ah]	;@3F638
	push	ax	;@3F63B
	push	ds	;@3F63C
	mov	ax, 9CDh	;@3F63D
	push	ax	;@3F640
	db	9Ah, 6, 0, 50h, 0	; lcall 0x50, 6	;@3F641
	or	ax, ax	;@3F646
	jne	@@7	;@3F648
	mov	es, word ptr ds:[83A2h]	;@3F64A
	push	word ptr es:[si+8]	;@3F64E
	push	ds	;@3F652
	mov	ax, 9CDh	;@3F653
	push	ax	;@3F656
	db	9Ah, 98h, 0, 0D8h, 2	; lcall 0x2d8, 0x98	;@3F657
	mov	word ptr [bp-0Eh], ax	;@3F65C
	push	si	;@3F65F
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@3F660
	mov	si, word ptr [bp-0Eh]	;@3F665
	jmp	@@28	;@3F668
@@7:	push	ss	;@3F66B
	lea	ax, [bp-1Ah]	;@3F66C
	push	ax	;@3F66F
	push	ds	;@3F670
	mov	ax, 9D7h	;@3F671
	push	ax	;@3F674
	db	9Ah, 6, 0, 50h, 0	; lcall 0x50, 6	;@3F675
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
	db	9Ah, 6, 0, 50h, 0	; lcall 0x50, 6	;@3F68F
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
	call	L3E824	;@3F742
	jmp	short @@17	;@3F745
@@16:	push	word ptr [bp-4]	;@3F747
	push	word ptr [bp-6]	;@3F74A
	mov	es, word ptr ds:[83A2h]	;@3F74D
	push	word ptr es:[di+0Ch]	;@3F751
	push	word ptr es:[di+0Ah]	;@3F755
	push	cs	;@3F759
	call	L3E80C	;@3F75A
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
	call	L3EA36	;@3F898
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
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@3F8BE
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
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@3F91B
	push	ss	;@3F920
	lea	ax, [bp-0Eh]	;@3F921
	push	ax	;@3F924
	push	ds	;@3F925
	mov	ax, 9D7h	;@3F926
	push	ax	;@3F929
	db	9Ah, 6, 0, 50h, 0	; lcall 0x50, 6	;@3F92A
	or	ax, ax	;@3F92F
	jne	@@6	;@3F931
	jmp	short @@9	;@3F933
@@6:	push	ss	;@3F935
	lea	ax, [bp-0Eh]	;@3F936
	push	ax	;@3F939
	push	ds	;@3F93A
	mov	ax, 9E1h	;@3F93B
	push	ax	;@3F93E
	db	9Ah, 6, 0, 50h, 0	; lcall 0x50, 6	;@3F93F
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
	call	L3EA36	;@3FA20
	or	ax, ax	;@3FA23
	jne	@@3	;@3FA25
	mov	ax, 0A7h	;@3FA27
	push	ax	;@3FA2A
	push	si	;@3FA2B
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@3FA2C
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
	db	9Ah, 48h, 0, 0D8h, 2	; lcall 0x2d8, 0x48	;@3FB47
	mov	word ptr [bp+4], ax	;@3FB4C
@@2:	mov	bx, word ptr [bp+4]	;@3FB4F
	mov	es, word ptr ds:[83A2h]	;@3FB52
	mov	si, word ptr es:[bx+0Ah]	;@3FB56
	mov	di, word ptr es:[bx+0Ch]	;@3FB5A
	mov	ax, word ptr es:[bx+8]	;@3FB5E
	mov	word ptr [bp-8], ax	;@3FB62
	push	word ptr [bp-8]	;@3FB65
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3FB68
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
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3FBD0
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
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3FC27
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
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3FC7C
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
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3FCD3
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
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3FCF0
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
	call	L3EA36	;@3FD2D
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
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3FD91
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
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3FDE1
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
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3FE15
	push	di	;@3FE1A
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3FE1B
	mov	word ptr [bp+4], si	;@3FE20
	jmp	@@47	;@3FE23
@@30:	mov	al, byte ptr [bp-5]	;@3FE26
	cmp	al, byte ptr [bp-6]	;@3FE29
	je	@@33	;@3FE2C
	cmp	byte ptr [bp-6], 0	;@3FE2E
	je	@@31	;@3FE32
	push	word ptr [bp+4]	;@3FE34
	db	9Ah, 48h, 0, 0D8h, 2	; lcall 0x2d8, 0x48	;@3FE37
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
	db	9Ah, 20h, 0, 0D8h, 2	; lcall 0x2d8, 0x20	;@3FF04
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
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3FF4C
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
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3FFA5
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
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@4005D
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
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@400FF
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
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@40156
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
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@401AB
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
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@40202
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
	db	9Ah, 48h, 0, 0D8h, 2	; lcall 0x2d8, 0x48	;@40271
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
	db	0E8h, 0D9h, 11h	; call SIMPLIFY_NODE	;@40293
	mov	bx, word ptr [bp+4]	;@40296
	mov	es, word ptr ds:[83A2h]	;@40299
	mov	word ptr es:[bx+0Ch], ax	;@4029D
	mov	ax, word ptr [bp-0Ah]	;@402A1
	mov	word ptr es:[bx+0Ah], ax	;@402A4
	push	word ptr [bp+4]	;@402A8
	db	9Ah, 48h, 0, 0D8h, 2	; lcall 0x2d8, 0x48	;@402AB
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
	db	9Ah, 48h, 0, 0D8h, 2	; lcall 0x2d8, 0x48	;@402E4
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
	db	9Ah, 20h, 0, 0D8h, 2	; lcall 0x2d8, 0x20	;@403AB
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
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@403D8
	mov	es, word ptr ds:[83A2h]	;@403DD
	mov	bx, word ptr [bp+4]	;@403E1
	cmp	word ptr es:[bx], 8	;@403E4
	je	@@43	;@403E8
	jmp	@@60	;@403EA
@@43:	push	word ptr [bp+4]	;@403ED
	db	9Ah, 48h, 0, 0D8h, 2	; lcall 0x2d8, 0x48	;@403F0
	mov	word ptr [bp+4], ax	;@403F5
	jmp	@@60	;@403F8
@@44:	push	di	;@403FB
	push	cs	;@403FC
	call	L3EA36	;@403FD
	or	ax, ax	;@40400
	je	@@45	;@40402
	jmp	@@60	;@40404
@@45:	push	di	;@40407
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@40408
	push	word ptr [bp+4]	;@4040D
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@40410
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
	db	9Ah, 20h, 0, 0D8h, 2	; lcall 0x2d8, 0x20	;@40493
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
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@404DE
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
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@40527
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
	db	9Ah, 48h, 0, 0D8h, 2	; lcall 0x2d8, 0x48	;@40567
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
	db	9Ah, 48h, 0, 0D8h, 2	; lcall 0x2d8, 0x48	;@40611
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
	db	9Ah, 48h, 0, 0D8h, 2	; lcall 0x2d8, 0x48	;@406BD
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
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@407A8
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
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@4083B
	mov	cl, 3	;@40840
	db	9Ah, 6Ch, 3, 0, 0	; lcall 0, 0x36c	;@40842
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
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@40860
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
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@4098A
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
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@40A1F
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
	db	9Ah, 0B1h, 0, 0D8h, 2	; lcall 0x2d8, 0xb1	;@40A5C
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
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@40B10
	push	ss	;@40B15
	lea	ax, [bp-16h]	;@40B16
	push	ax	;@40B19
	push	word ptr ds:[83A2h]	;@40B1A
	mov	ax, di	;@40B1E
	add	ax, 0Ah	;@40B20
	push	ax	;@40B23
	mov	ax, 0Ah	;@40B24
	push	ax	;@40B27
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@40B28
	push	ss	;@40B2D
	lea	ax, [bp-0Ch]	;@40B2E
	push	ax	;@40B31
	push	ss	;@40B32
	lea	ax, [bp-16h]	;@40B33
	push	ax	;@40B36
	db	9Ah, 6, 0, 50h, 0	; lcall 0x50, 6	;@40B37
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
	db	0E8h, 0B5h, 8	; call SIMPLIFY_NODE	;@40BB7
	mov	es, word ptr ds:[83A2h]	;@40BBA
	mov	word ptr es:[si+0Ah], ax	;@40BBE
	cmp	word ptr es:[si+0Ah], 0	;@40BC2
	je	@@4	;@40BC7
	mov	bx, word ptr es:[si+0Ah]	;@40BC9
	cmp	word ptr es:[bx], 0	;@40BCD
	jne	@@4	;@40BD1
	mov	di, word ptr es:[si+0Ah]	;@40BD3
	push	word ptr es:[si+0Ch]	;@40BD7
@@3:	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@40BDB
	push	si	;@40BE0
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@40BE1
	mov	ax, di	;@40BE6
	jmp	@@14	;@40BE8
@@4:	mov	es, word ptr ds:[83A2h]	;@40BEB
	push	word ptr es:[si+0Ah]	;@40BEF
	push	cs	;@40BF3
	call	L3EA36	;@40BF4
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
	db	0E8h, 56h, 8	; call SIMPLIFY_NODE	;@40C16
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
	call	L3EA36	;@40C45
	cmp	ax, 1	;@40C48
	je	@@7	;@40C4B
	cmp	ax, 2	;@40C4D
	je	@@11	;@40C50
	jmp	short @@13	;@40C52
@@7:	mov	es, word ptr ds:[83A2h]	;@40C54
	push	word ptr es:[si+0Ch]	;@40C58
	push	cs	;@40C5C
	call	L3EA36	;@40C5D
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
	call	L3EA36	;@40C89
	or	ax, ax	;@40C8C
	jne	@@13	;@40C8E
	mov	es, word ptr ds:[83A2h]	;@40C90
	push	word ptr es:[si+0Ah]	;@40C94
	db	9Ah, 0ACh, 0, 0D8h, 2	; lcall 0x2d8, 0xac	;@40C98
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
	db	0E8h, 76h, 7	; call SIMPLIFY_NODE	;@40CF6
	mov	es, word ptr ds:[83A2h]	;@40CF9
	mov	word ptr es:[si+0Ah], ax	;@40CFD
	cmp	word ptr es:[si+0Ah], 0	;@40D01
	je	@@4	;@40D06
	mov	bx, word ptr es:[si+0Ah]	;@40D08
	cmp	word ptr es:[bx], 0	;@40D0C
	jne	@@4	;@40D10
	mov	di, word ptr es:[si+0Ah]	;@40D12
	push	word ptr es:[si+0Ch]	;@40D16
@@3:	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@40D1A
	push	si	;@40D1F
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@40D20
	mov	ax, di	;@40D25
	jmp	@@16	;@40D27
@@4:	mov	es, word ptr ds:[83A2h]	;@40D2A
	push	word ptr es:[si+0Ah]	;@40D2E
	push	cs	;@40D32
	call	L3EA36	;@40D33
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
	db	0E8h, 15h, 7	; call SIMPLIFY_NODE	;@40D57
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
	call	L3EA36	;@40D86
	or	ax, ax	;@40D89
	je	@@7	;@40D8B
	cmp	ax, 2	;@40D8D
	je	@@11	;@40D90
	jmp	short @@15	;@40D92
@@7:	mov	es, word ptr ds:[83A2h]	;@40D94
	push	word ptr es:[si+0Ch]	;@40D98
	push	cs	;@40D9C
	call	L3EA36	;@40D9D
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
	call	L3EA36	;@40DC4
	or	ax, ax	;@40DC7
	je	@@15	;@40DC9
	cmp	ax, 1	;@40DCB
	je	@@12	;@40DCE
	cmp	ax, 2	;@40DD0
	je	@@15	;@40DD3
	jmp	short @@15	;@40DD5
@@12:	mov	es, word ptr ds:[83A2h]	;@40DD7
	push	word ptr es:[si+0Ah]	;@40DDB
	db	9Ah, 0ACh, 0, 0D8h, 2	; lcall 0x2d8, 0xac	;@40DDF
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
	db	9Ah, 0B1h, 0, 0D8h, 2	; lcall 0x2d8, 0xb1	;@40E33
	or	al, al	;@40E38
	je	@@1	;@40E3A
	mov	di, si	;@40E3C
	mov	es, word ptr ds:[83A2h]	;@40E3E
	mov	si, word ptr es:[di+0Ah]	;@40E42
	mov	word ptr es:[di+0Ah], 0	;@40E46
	push	di	;@40E4C
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@40E4D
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
	db	0E8h, 0BCh, 5	; call SIMPLIFY_NODE	;@40EB0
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
	db	0E8h, 60h, 5	; call SIMPLIFY_NODE	;@40F0C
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
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@40F4D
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
	db	75h, 7	; jne @@6	;@4100B
	db	81h, 4Eh, 6, 2, 0	; or word ptr [bp+6], 2	;@4100D
	db	0EBh, 1Dh	; jmp short @@8	;@41012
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
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@41097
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
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@410C1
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
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@41172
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
L411EA:	inc	bp	;@411EA
	push	bp	;@411EB
	mov	bp, sp	;@411EC
	push	word ptr ds:[64BAh]	;@411EE
	push	word ptr ds:[60E4h]	;@411F2
	xor	ax, ax	;@411F6
	xor	dx, dx	;@411F8
	push	ax	;@411FA
	push	dx	;@411FB
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@411FC
	push	ax	;@41201
	xor	ax, ax	;@41202
	push	ax	;@41204
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@41205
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
	call	L3EA36	;@41261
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
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@4129D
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
	call	L411EA	;@41386
	mov	es, word ptr ds:[83A2h]	;@41389
	mov	bx, word ptr es:[si+0Ch]	;@4138D
	mov	word ptr es:[bx+0Ah], ax	;@41391
@@17:	mov	es, word ptr ds:[83A2h]	;@41395
	mov	bx, word ptr es:[si+0Ch]	;@41399
	cmp	word ptr es:[bx+0Ch], 0	;@4139D
	jne	@@18	;@413A2
	call	L411EA	;@413A4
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
	db	9Ah, 0B1h, 0, 0D8h, 2	; lcall 0x2d8, 0xb1	;@413CA
	or	al, al	;@413CF
	je	@@19	;@413D1
	mov	es, word ptr ds:[83A2h]	;@413D3
	mov	di, word ptr es:[si+0Ch]	;@413D7
	mov	ax, word ptr es:[di+0Ch]	;@413DB
	mov	word ptr es:[si+0Ch], ax	;@413DF
	mov	word ptr es:[di+0Ch], 0	;@413E3
	mov	word ptr es:[si], 2Ah	;@413E9
	push	di	;@413EE
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@413EF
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
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@4141B
	mov	es, word ptr ds:[83A2h]	;@41420
	mov	bx, word ptr es:[si+0Ch]	;@41424
	mov	word ptr es:[bx+0Ah], ax	;@41428
	push	word ptr ds:[64BAh]	;@4142C
	mov	bx, word ptr es:[si+0Ch]	;@41430
	push	word ptr es:[bx+0Ch]	;@41434
	xor	ax, ax	;@41438
	push	ax	;@4143A
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@4143B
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
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@4145D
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
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@41485
	pop	cx	;@4148A
@@1:	or	si, si	;@4148B
	jne	@@2	;@4148D
	db	0E9h, 0Dh, 1	; jmp @@9	;@4148F
@@2:	mov	es, word ptr ds:[83A2h]	;@41492
	mov	bx, word ptr es:[si]	;@41496
	dec	bx	;@41499
	cmp	bx, 48h	;@4149A
	jbe	@@3	;@4149D
	db	0E9h, 0FDh, 0	; jmp @@9	;@4149F
@@3:	shl	bx, 1	;@414A2
	jmp	word ptr cs:[bx+2E12h]	;@414A4
	push	si	;@414A9
	call	SIMPLIFY_CALL	;@414AA
@@4:	mov	si, ax	;@414AD
	db	0E9h, 0EDh, 0	; jmp @@9	;@414AF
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
	db	75h, 5	; jne @@8	;@41523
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
	db	9Ah, 4Dh, 0, 88h, 2	; lcall 0x288, 0x4d	;@4156E
	push	dx	;@41573
	push	ax	;@41574
	xor	ax, ax	;@41575
	xor	dx, dx	;@41577
	push	ax	;@41579
	push	dx	;@4157A
	mov	es, word ptr ds:[83A2h]	;@4157B
	push	word ptr es:[si+16h]	;@4157F
	push	word ptr es:[si+18h]	;@41583
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@41587
	mov	es, word ptr ds:[83A2h]	;@4158C
	mov	bx, word ptr es:[si+0Ah]	;@41590
	mov	es, word ptr ds:[662Ch]	;@41594
	or	byte ptr es:[bx+6], 2	;@41598
	jmp	short @@9	;@4159D
@@9:	or	di, di	;@4159F
	jne	@@10	;@415A1
	push	si	;@415A3
	db	9Ah, 0ACh, 0, 0D8h, 2	; lcall 0x2d8, 0xac	;@415A4
	or	al, al	;@415A9
	je	@@10	;@415AB
	push	si	;@415AD
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@415AE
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
	push	bp	;@41664
	mov	bp, sp	;@41665
	push	si	;@41667
	push	di	;@41668
	mov	si, word ptr [bp+8]	;@41669
	cmp	byte ptr [bp+6], 0	;@4166C
	je	@@11	;@41670
	xor	di, di	;@41672
	jmp	short @@12	;@41674
@@11:	mov	di, 1	;@41676
@@12:	push	si	;@41679
	cmp	byte ptr [bp+6], 0	;@4167A
	je	@@13	;@4167E
	xor	ax, ax	;@41680
	jmp	short @@14	;@41682
@@13:	mov	ax, 4	;@41684
@@14:	push	ax	;@41687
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
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@41997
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
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@41A0B
	mov	ax, si	;@41A10
@@6:	pop	di	;@41A12
	pop	si	;@41A13
	mov	sp, bp	;@41A14
	pop	bp	;@41A16
	retf	2	;@41A17
	db	1, 0, 2, 0, 3, 0, 7, 0, 38h, 0, 39h, 0, 48h, 0, 4Ah, 0, 0DCh, 0	;@41A1A
	db	40h, 0, 6Bh, 0, 0DCh, 0, 1Fh, 1, 9Ch, 1, 99h, 0, 72h, 1
@@7:	push	bp	;@41A3A
	mov	bp, sp	;@41A3B
	dec	sp	;@41A3D
	dec	sp	;@41A3E
	push	si	;@41A3F
	push	di	;@41A40
	mov	si, word ptr [bp+6]	;@41A41
	or	si, si	;@41A44
	jne	@@8	;@41A46
	xor	ax, ax	;@41A48
	jmp	@@12	;@41A4A
@@8:	db	9Ah, 0A2h, 0, 0D8h, 2	; lcall 0x2d8, 0xa2	;@41A4D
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
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@41A9B
	mov	es, word ptr ds:[664Ch]	;@41AA0
	mov	al, byte ptr es:[si]	;@41AA4
	mov	ah, 0	;@41AA7
	mov	word ptr [bp-2], ax	;@41AA9
	mov	cx, 8	;@41AAC
	mov	bx, 476h	;@41AAF
@@9:	mov	ax, word ptr cs:[bx]	;@41AB2
	cmp	ax, word ptr [bp-2]	;@41AB5
	je	@@10	;@41AB8
	inc	bx	;@41ABA
	inc	bx	;@41ABB
	loop	@@9	;@41ABC
	jmp	@@11	;@41ABE
@@10:	jmp	word ptr cs:[bx+10h]	;@41AC1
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
@@11:	mov	es, word ptr ds:[664Ch]	;@41BF4
	push	word ptr es:[si+0Ah]	;@41BF8
	push	cs	;@41BFC
	call	@@7	;@41BFD
	mov	es, word ptr ds:[83A2h]	;@41C00
	mov	word ptr es:[di+0Ah], ax	;@41C04
	mov	es, word ptr ds:[664Ch]	;@41C08
	push	word ptr es:[si+0Ch]	;@41C0C
	push	cs	;@41C10
	call	@@7	;@41C11
	mov	es, word ptr ds:[83A2h]	;@41C14
	mov	word ptr es:[di+0Ch], ax	;@41C18
	mov	ax, di	;@41C1C
@@12:	pop	di	;@41C1E
	pop	si	;@41C1F
	mov	sp, bp	;@41C20
	pop	bp	;@41C22
	retf	2	;@41C23
	db	1, 0, 2, 0, 3, 0, 7, 0, 38h, 0, 39h, 0, 48h, 0, 4Ah, 0, 83h, 3	;@41C26
	db	15h, 3, 30h, 3, 83h, 3, 0B6h, 3, 12h, 4, 50h, 3, 0F8h, 3
	push	bp	;@41C46
	mov	bp, sp	;@41C47
	mov	ax, word ptr ds:[6650h]	;@41C49
	pop	bp	;@41C4C
	retf	;@41C4D
	push	bp	;@41C4E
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
L41C80:	push	bp	;@41C80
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
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@41C93
	mov	di, ax	;@41C98
	push	word ptr ds:[7AC0h]	;@41C9A
	push	di	;@41C9E
	xor	ax, ax	;@41C9F
	push	ax	;@41CA1
	mov	al, byte ptr [si+14ECh]	;@41CA2
	cbw	;@41CA6
	push	ax	;@41CA7
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@41CA8
	mov	ax, di	;@41CAD
	pop	di	;@41CAF
	pop	si	;@41CB0
	pop	bp	;@41CB1
	retf	2	;@41CB2
@@1:	push	bp	;@41CB5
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
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@41CCF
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
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@41CED
	mov	ax, di	;@41CF2
	pop	di	;@41CF4
	pop	si	;@41CF5
	pop	bp	;@41CF6
	retf	2	;@41CF7
	push	bp	;@41CFA
	mov	bp, sp	;@41CFB
	push	si	;@41CFD
	push	di	;@41CFE
	mov	ax, word ptr [bp+6]	;@41CFF
	or	ax, ax	;@41D02
	je	@@2	;@41D04
	mov	es, word ptr ds:[65B6h]	;@41D06
	mov	di, ax	;@41D0A
	mov	bl, byte ptr es:[di]	;@41D0C
	mov	bh, 0	;@41D0F
	test	byte ptr [bx+9EAh], 14h	;@41D11
	je	@@2	;@41D16
	and	word ptr es:[di+0Dh], 0FF7Fh	;@41D18
	cmp	word ptr ds:[60DCh], 0	;@41D1E
	je	@@3	;@41D23
@@2:	jmp	@@9	;@41D25
@@3:	push	ds	;@41D28
	mov	ds, word ptr ds:[65B6h]	;@41D29
	mov	ah, 0	;@41D2D
	mov	cl, bl	;@41D2F
	mov	ch, byte ptr [di+2]	;@41D31
	mov	dx, word ptr [di+7]	;@41D34
	mov	si, 0Fh	;@41D37
@@4:	mov	bl, byte ptr [si]	;@41D3A
	cmp	bl, cl	;@41D3C
	jne	@@5	;@41D3E
	cmp	dx, word ptr [si+7]	;@41D40
	je	@@8	;@41D43
@@5:	mov	al, byte ptr ss:[bx+14D6h]	;@41D45
	add	si, ax	;@41D4A
	cmp	si, word ptr ss:[65BAh]	;@41D4C
	jb	@@4	;@41D51
@@6:	pop	ds	;@41D53
	mov	ax, word ptr [bp+6]	;@41D54
	jmp	short @@9	;@41D57
@@7:	mov	ah, 0	;@41D59
	jmp	@@5	;@41D5B
@@8:	mov	al, byte ptr [si+0Dh]	;@41D5D
	cmp	al, byte ptr [di+0Dh]	;@41D60
	jne	@@5	;@41D63
	cmp	ch, byte ptr [si+2]	;@41D65
	jne	@@5	;@41D68
	mov	ax, word ptr [si+3]	;@41D6A
	cmp	ax, word ptr [di+3]	;@41D6D
	jne	@@7	;@41D70
	mov	ax, word ptr [di+7]	;@41D72
	cmp	ax, word ptr [si+7]	;@41D75
	jne	@@7	;@41D78
	cmp	si, di	;@41D7A
	je	@@6	;@41D7C
	or	word ptr [di+0Dh], 80h	;@41D7E
	pop	ds	;@41D83
	mov	ax, word ptr ds:[14F0h]	;@41D84
	mov	word ptr es:[di+3], ax	;@41D87
	mov	word ptr ds:[14F0h], di	;@41D8B
	mov	ax, si	;@41D8F
@@9:	pop	di	;@41D91
	pop	si	;@41D92
	pop	bp	;@41D93
	retf	2	;@41D94
	push	bp	;@41D97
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
	jmp	@@17	;@41DBF
@@10:	mov	ax, word ptr [bp-2]	;@41DC2
	mov	cx, ax	;@41DC5
	mov	es, si	;@41DC7
	mov	bx, cx	;@41DC9
	mov	ax, word ptr es:[bx]	;@41DCB
	mov	word ptr [bp-6], ax	;@41DCE
	cmp	ax, word ptr [bp-4]	;@41DD1
	je	@@11	;@41DD4
	jmp	@@16	;@41DD6
@@11:	mov	al, byte ptr es:[bx+2]	;@41DD9
	mov	ah, 0	;@41DDD
	cmp	ax, word ptr [bp+6]	;@41DDF
	je	@@12	;@41DE2
	jmp	@@16	;@41DE4
@@12:	mov	ax, word ptr es:[bx+3]	;@41DE7
	cmp	ax, word ptr es:[di+3]	;@41DEB
	je	@@13	;@41DEF
	jmp	@@16	;@41DF1
@@13:	mov	bx, word ptr [bp-4]	;@41DF4
	sub	bx, 11h	;@41DF7
	cmp	bx, 4	;@41DFA
	ja	@@15	;@41DFD
	shl	bx, 1	;@41DFF
	jmp	word ptr cs:[bx+254h]	;@41E01
	mov	bx, cx	;@41E06
	mov	es, si	;@41E08
	mov	ax, word ptr es:[bx+5]	;@41E0A
	cmp	ax, word ptr es:[di+5]	;@41E0E
	je	@@14	;@41E12
	jmp	@@16	;@41E14
@@14:	mov	ax, word ptr [bp-2]	;@41E17
	jmp	@@19	;@41E1A
	mov	bx, cx	;@41E1D
	mov	es, si	;@41E1F
	mov	ax, word ptr es:[bx+7]	;@41E21
	cmp	ax, word ptr es:[di+7]	;@41E25
	jne	@@16	;@41E29
	mov	ax, word ptr es:[bx+9]	;@41E2B
	cmp	ax, word ptr es:[di+9]	;@41E2F
	jne	@@16	;@41E33
	jmp	@@14	;@41E35
	mov	bx, cx	;@41E37
	mov	es, si	;@41E39
	mov	ax, word ptr es:[bx+5]	;@41E3B
	cmp	ax, word ptr es:[di+5]	;@41E3F
	jne	@@16	;@41E43
	jmp	@@14	;@41E45
	mov	bx, cx	;@41E47
	mov	es, si	;@41E49
	mov	ax, word ptr es:[bx+7]	;@41E4B
	cmp	ax, word ptr es:[di+7]	;@41E4F
	jne	@@16	;@41E53
	mov	ax, word ptr es:[bx+0Bh]	;@41E55
	mov	dx, word ptr es:[bx+9]	;@41E59
	cmp	ax, word ptr es:[di+0Bh]	;@41E5D
	jne	@@16	;@41E61
	cmp	dx, word ptr es:[di+9]	;@41E63
	jne	@@16	;@41E67
	jmp	@@14	;@41E69
@@15:	mov	bx, cx	;@41E6B
	mov	es, si	;@41E6D
	mov	ax, word ptr es:[bx+7]	;@41E6F
	cmp	ax, word ptr es:[di+7]	;@41E73
	jne	@@16	;@41E77
	mov	al, byte ptr es:[bx+0Dh]	;@41E79
	cmp	al, byte ptr es:[di+0Dh]	;@41E7D
	jne	@@16	;@41E81
	mov	ax, word ptr es:[bx+9]	;@41E83
	cmp	ax, word ptr es:[di+9]	;@41E87
	jne	@@16	;@41E8B
	mov	ax, word ptr es:[bx+0Bh]	;@41E8D
	cmp	ax, word ptr es:[di+0Bh]	;@41E91
	jne	@@16	;@41E95
	jmp	@@14	;@41E97
@@16:	mov	bx, word ptr [bp-6]	;@41E9A
	mov	al, byte ptr [bx+14D6h]	;@41E9D
	cbw	;@41EA1
	add	word ptr [bp-2], ax	;@41EA2
@@17:	mov	ax, word ptr [bp-2]	;@41EA5
	cmp	ax, word ptr ds:[65BAh]	;@41EA8
	jae	@@18	;@41EAC
	jmp	@@10	;@41EAE
@@18:	push	word ptr [bp+8]	;@41EB1
	push	cs	;@41EB4
	call	@@1	;@41EB5
	mov	word ptr [bp+8], ax	;@41EB8
	mov	bx, word ptr [bp+8]	;@41EBB
	mov	es, word ptr ds:[65B6h]	;@41EBE
	mov	al, byte ptr [bp+6]	;@41EC2
	mov	byte ptr es:[bx+2], al	;@41EC5
	mov	ax, word ptr [bp+8]	;@41EC9
@@19:	pop	di	;@41ECC
	pop	si	;@41ECD
	mov	sp, bp	;@41ECE
	pop	bp	;@41ED0
	retf	4	;@41ED1
	db	0C7h, 1, 9Dh, 1, 86h, 1, 86h, 1, 0B7h, 1	;@41ED4
	push	bp	;@41EDE
	mov	bp, sp	;@41EDF
	sub	sp, 4	;@41EE1
	push	si	;@41EE4
	mov	si, word ptr [bp+6]	;@41EE5
	mov	word ptr ds:[0A00h], si	;@41EE8
	mov	ax, word ptr ds:[0BBAh]	;@41EEC
	mov	dx, word ptr ds:[0BB8h]	;@41EEF
	mov	word ptr [bp-2], ax	;@41EF3
	mov	word ptr [bp-4], dx	;@41EF6
	jmp	short @@21	;@41EF9
@@20:	sub	word ptr [bp-4], 4	;@41EFB
@@21:	les	bx, dword ptr [bp-4]	;@41EFF
	cmp	word ptr es:[bx], si	;@41F02
	jne	@@20	;@41F05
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
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@41F4C
	mov	di, ax	;@41F51
@@2:	push	word ptr ds:[65B6h]	;@41F53
	push	di	;@41F57
	xor	ax, ax	;@41F58
	push	ax	;@41F5A
	mov	al, byte ptr [si+14D6h]	;@41F5B
	cbw	;@41F5F
	push	ax	;@41F60
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@41F61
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
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@41F84
	mov	si, ax	;@41F89
	push	word ptr ds:[615Ah]	;@41F8B
	push	si	;@41F8F
	xor	ax, ax	;@41F90
	push	ax	;@41F92
	mov	ax, 8	;@41F93
	push	ax	;@41F96
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@41F97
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
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@41FBF
	mov	di, ax	;@41FC4
	push	word ptr ds:[615Ah]	;@41FC6
	push	di	;@41FCA
	xor	ax, ax	;@41FCB
	push	ax	;@41FCD
	push	si	;@41FCE
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@41FCF
	mov	ax, di	;@41FD4
	pop	di	;@41FD6
	pop	si	;@41FD7
	pop	bp	;@41FD8
	dec	bp	;@41FD9
	ret	;@41FDA
	push	bp	;@41FDB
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
	jne	@@3	;@41FF3
	call	ALLOC_ENUM_LINK	;@41FF5
	jmp	short @@5	;@41FF8
@@3:	cmp	di, 13h	;@41FFA
	je	@@4	;@41FFD
	cmp	di, 14h	;@41FFF
	jne	@@6	;@42002
@@4:	call	ALLOC_STRUCT_LINK	;@42004
@@5:	mov	es, word ptr ds:[65B6h]	;@42007
	mov	word ptr es:[si+5], ax	;@4200B
@@6:	mov	ax, si	;@4200F
	pop	di	;@42011
	pop	si	;@42012
	pop	bp	;@42013
	retf	2	;@42014
	push	bp	;@42017
	mov	bp, sp	;@42018
	push	si	;@4201A
	mov	si, word ptr [bp+6]	;@4201B
	mov	es, word ptr ds:[65B6h]	;@4201E
	mov	bx, word ptr es:[si]	;@42022
	sub	bx, 0Dh	;@42025
	cmp	bx, 8	;@42028
	ja	@@8	;@4202B
	shl	bx, 1	;@4202D
	jmp	word ptr cs:[bx+3DAh]	;@4202F
	jmp	short @@8	;@42034
	jmp	short @@8	;@42036
	jmp	short @@8	;@42038
@@7:	mov	es, word ptr ds:[65B6h]	;@4203A
	mov	bx, word ptr es:[si+5]	;@4203E
	mov	es, word ptr ds:[615Ah]	;@42042
	mov	ax, word ptr es:[bx]	;@42046
	jmp	short @@9	;@42049
	jmp	@@7	;@4204B
@@8:	mov	es, word ptr ds:[65B6h]	;@4204D
	mov	ax, word ptr es:[si+5]	;@42051
@@9:	pop	si	;@42055
	pop	bp	;@42056
	retf	2	;@42057
	db	0B4h, 3, 0B4h, 3, 0CDh, 3, 0B4h, 3, 0B6h, 3, 0B8h, 3, 0BAh, 3	;@4205A
	db	0BAh, 3, 0CBh, 3
	push	bp	;@4206C
	mov	bp, sp	;@4206D
	push	si	;@4206F
	push	di	;@42070
	mov	si, word ptr [bp+8]	;@42071
	mov	di, word ptr [bp+6]	;@42074
	mov	es, word ptr ds:[65B6h]	;@42077
	mov	bx, word ptr es:[si]	;@4207B
	sub	bx, 0Dh	;@4207E
	cmp	bx, 8	;@42081
	ja	@@11	;@42084
	shl	bx, 1	;@42086
	jmp	word ptr cs:[bx+434h]	;@42088
	jmp	short @@11	;@4208D
	jmp	short @@11	;@4208F
	jmp	short @@11	;@42091
@@10:	mov	es, word ptr ds:[65B6h]	;@42093
	mov	bx, word ptr es:[si+5]	;@42097
	mov	es, word ptr ds:[615Ah]	;@4209B
	mov	word ptr es:[bx], di	;@4209F
	jmp	short @@12	;@420A2
	jmp	@@10	;@420A4
@@11:	mov	es, word ptr ds:[65B6h]	;@420A6
	mov	word ptr es:[si+5], di	;@420AA
@@12:	pop	di	;@420AE
	pop	si	;@420AF
	pop	bp	;@420B0
	retf	4	;@420B1
	db	0Dh, 4, 0Dh, 4, 26h, 4, 0Dh, 4, 0Fh, 4, 11h, 4, 13h, 4, 13h, 4	;@420B4
	db	24h, 4
@@13:	push	bp	;@420C6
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
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@420E4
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
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@42104
	mov	es, word ptr ds:[662Ch]	;@42109
	mov	ax, word ptr [bp+8]	;@4210D
	mov	word ptr es:[si+2], ax	;@42110
	mov	ax, si	;@42114
	pop	di	;@42116
	pop	si	;@42117
	pop	bp	;@42118
	retf	4	;@42119
@@14:	push	bp	;@4211C
	mov	bp, sp	;@4211D
	dec	sp	;@4211F
	dec	sp	;@42120
	push	si	;@42121
	push	di	;@42122
	mov	di, word ptr [bp+8]	;@42123
	push	di	;@42126
	push	word ptr [bp+6]	;@42127
	push	cs	;@4212A
	call	@@13	;@4212B
	mov	si, ax	;@4212E
	mov	bx, word ptr ds:[65B4h]	;@42130
	mov	es, word ptr ds:[7A46h]	;@42134
	mov	ax, word ptr es:[bx+4]	;@42138
	mov	word ptr [bp-2], ax	;@4213C
	or	di, di	;@4213F
	je	@@15	;@42141
	push	di	;@42143
	push	word ptr [bp-2]	;@42144
	nop	;@42147
	push	cs	;@42148
	call	@@25	;@42149
	or	ax, ax	;@4214C
	je	@@15	;@4214E
	mov	ax, 0ADh	;@42150
	push	ax	;@42153
	push	di	;@42154
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@42155
@@15:	mov	ax, word ptr [bp-2]	;@4215A
	cmp	ax, word ptr ds:[65F8h]	;@4215D
	jne	@@16	;@42161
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
	jmp	short @@17	;@42194
@@16:	mov	es, word ptr ds:[662Ch]	;@42196
	mov	ax, word ptr [bp-2]	;@4219A
	mov	word ptr es:[si], ax	;@4219D
	mov	bx, word ptr ds:[65B4h]	;@421A0
	mov	es, word ptr ds:[7A46h]	;@421A4
	mov	word ptr es:[bx+4], si	;@421A8
@@17:	mov	ax, si	;@421AC
	pop	di	;@421AE
	pop	si	;@421AF
	mov	sp, bp	;@421B0
	pop	bp	;@421B2
	retf	4	;@421B3
	push	bp	;@421B6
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
	call	@@13	;@421C6
	mov	si, ax	;@421C9
	mov	bx, word ptr ds:[65B4h]	;@421CB
	mov	es, word ptr ds:[7A46h]	;@421CF
	mov	ax, word ptr es:[bx+6]	;@421D3
	mov	word ptr [bp-2], ax	;@421D7
	push	di	;@421DA
	push	word ptr [bp-2]	;@421DB
	nop	;@421DE
	push	cs	;@421DF
	call	@@25	;@421E0
	or	ax, ax	;@421E3
	je	@@18	;@421E5
	mov	ax, 0ADh	;@421E7
	push	ax	;@421EA
	push	di	;@421EB
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@421EC
@@18:	mov	ax, word ptr [bp-2]	;@421F1
	cmp	ax, word ptr ds:[60E2h]	;@421F4
	jne	@@19	;@421F8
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
	jmp	short @@20	;@4222B
@@19:	mov	es, word ptr ds:[662Ch]	;@4222D
	mov	ax, word ptr [bp-2]	;@42231
	mov	word ptr es:[si], ax	;@42234
	mov	bx, word ptr ds:[65B4h]	;@42237
	mov	es, word ptr ds:[7A46h]	;@4223B
	mov	word ptr es:[bx+6], si	;@4223F
@@20:	mov	ax, si	;@42243
	pop	di	;@42245
	pop	si	;@42246
	mov	sp, bp	;@42247
	pop	bp	;@42249
	retf	2	;@4224A
	push	bp	;@4224D
	mov	bp, sp	;@4224E
	push	si	;@42250
	push	di	;@42251
	mov	di, word ptr [bp+8]	;@42252
	mov	es, word ptr ds:[7AC0h]	;@42255
	push	word ptr es:[di+2]	;@42259
	mov	ax, 8	;@4225D
	push	ax	;@42260
	push	cs	;@42261
	call	@@14	;@42262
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
@@21:	push	bp	;@42298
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
	jne	@@22	;@422B9
	jmp	short @@24	;@422BB
@@22:	mov	es, word ptr ds:[662Ch]	;@422BD
	mov	si, word ptr es:[si]	;@422C1
	mov	al, byte ptr es:[si+7]	;@422C4
	mov	ah, 0	;@422C8
	and	ax, 7	;@422CA
	cmp	ax, dx	;@422CD
	jne	@@23	;@422CF
	jmp	short @@24	;@422D1
@@23:	mov	es, word ptr ds:[662Ch]	;@422D3
	mov	si, word ptr es:[si]	;@422D7
@@24:	mov	ax, si	;@422DA
	pop	di	;@422DC
	pop	si	;@422DD
	pop	bp	;@422DE
	retf	4	;@422DF
@@25:	push	bp	;@422E2
	mov	bp, sp	;@422E3
	push	si	;@422E5
	push	di	;@422E6
	mov	di, word ptr [bp+8]	;@422E7
	mov	si, word ptr [bp+6]	;@422EA
	cmp	si, word ptr ds:[65F8h]	;@422ED
	jne	@@27	;@422F1
	push	di	;@422F3
	mov	ax, 1	;@422F4
@@26:	push	ax	;@422F7
	push	cs	;@422F8
	call	@@21	;@422F9
	jmp	short @@31	;@422FC
@@27:	cmp	si, word ptr ds:[60E2h]	;@422FE
	jne	@@28	;@42302
	push	di	;@42304
	mov	ax, 2	;@42305
	jmp	@@26	;@42308
@@28:	mov	es, word ptr ds:[662Ch]	;@4230A
	mov	word ptr es:[2], di	;@4230E
	jmp	short @@30	;@42313
@@29:	mov	es, word ptr ds:[662Ch]	;@42315
	mov	si, word ptr es:[si]	;@42319
@@30:	mov	es, word ptr ds:[662Ch]	;@4231C
	cmp	word ptr es:[si+2], di	;@42320
	jne	@@29	;@42324
	mov	ax, si	;@42326
@@31:	pop	di	;@42328
	pop	si	;@42329
	pop	bp	;@4232A
	retf	4	;@4232B
@@32:	push	bp	;@4232E
	mov	bp, sp	;@4232F
	push	si	;@42331
	push	di	;@42332
	xor	di, di	;@42333
	mov	si, word ptr ds:[65B4h]	;@42335
	jmp	short @@36	;@42339
@@33:	push	word ptr [bp+6]	;@4233B
	mov	es, word ptr ds:[7A46h]	;@4233E
	push	word ptr es:[si+4]	;@42342
	push	cs	;@42346
	call	@@25	;@42347
	mov	di, ax	;@4234A
	cmp	byte ptr ds:[64BCh], 0	;@4234C
	je	@@34	;@42351
	or	di, di	;@42353
	jne	@@34	;@42355
	push	word ptr [bp+6]	;@42357
	mov	es, word ptr ds:[7A46h]	;@4235A
	push	word ptr es:[si+6]	;@4235E
	push	cs	;@42362
	call	@@25	;@42363
	mov	di, ax	;@42366
@@34:	or	di, di	;@42368
	jne	@@37	;@4236A
	cmp	byte ptr ds:[64BCh], 0	;@4236C
	je	@@35	;@42371
	mov	es, word ptr ds:[7A46h]	;@42373
	cmp	byte ptr es:[si+14h], 0	;@42377
	jne	@@37	;@4237C
@@35:	mov	es, word ptr ds:[7A46h]	;@4237E
	mov	si, word ptr es:[si]	;@42382
@@36:	cmp	si, word ptr ds:[65DCh]	;@42385
	jne	@@33	;@42389
@@37:	mov	ax, di	;@4238B
	pop	di	;@4238D
	pop	si	;@4238E
	pop	bp	;@4238F
	retf	2	;@42390
	push	bp	;@42393
	mov	bp, sp	;@42394
	push	si	;@42396
	push	di	;@42397
	mov	di, word ptr [bp+6]	;@42398
	push	di	;@4239B
	push	cs	;@4239C
	call	@@32	;@4239D
	mov	si, ax	;@423A0
	or	si, si	;@423A2
	jne	@@38	;@423A4
	push	di	;@423A6
	push	word ptr ds:[65F8h]	;@423A7
	push	cs	;@423AB
	call	@@25	;@423AC
	mov	si, ax	;@423AF
@@38:	cmp	byte ptr ds:[64BCh], 0	;@423B1
	je	@@39	;@423B6
	or	si, si	;@423B8
	jne	@@39	;@423BA
	push	di	;@423BC
	push	word ptr ds:[60E2h]	;@423BD
	push	cs	;@423C1
	call	@@25	;@423C2
	mov	si, ax	;@423C5
@@39:	mov	ax, si	;@423C7
	pop	di	;@423C9
	pop	si	;@423CA
	pop	bp	;@423CB
	retf	2	;@423CC
	push	bp	;@423CF
	mov	bp, sp	;@423D0
	sub	sp, 0Ch	;@423D2
	mov	word ptr [bp-2], ds	;@423D5
	mov	word ptr [bp-4], 68F6h	;@423D8
	mov	word ptr [bp-6], ds	;@423DD
	mov	word ptr [bp-8], 6936h	;@423E0
	mov	word ptr [bp-0Ah], ds	;@423E5
	mov	word ptr [bp-0Ch], 6976h	;@423E8
	jmp	short @@41	;@423ED
@@40:	les	bx, dword ptr [bp-0Ch]	;@423EF
	xor	ax, ax	;@423F2
	mov	word ptr es:[bx], ax	;@423F4
	les	bx, dword ptr [bp-8]	;@423F7
	mov	word ptr es:[bx], ax	;@423FA
	les	bx, dword ptr [bp-4]	;@423FD
	mov	word ptr es:[bx], ax	;@42400
	add	word ptr [bp-4], 2	;@42403
	add	word ptr [bp-8], 2	;@42407
	add	word ptr [bp-0Ch], 2	;@4240B
@@41:	cmp	word ptr [bp-4], 6936h	;@4240F
	jb	@@40	;@42414
	mov	sp, bp	;@42416
	pop	bp	;@42418
	retf	;@42419
@@42:	push	bp	;@4241A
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
@@43:	push	bp	;@42461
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
	jne	@@44	;@42481
	cmp	si, word ptr [bx+68F6h]	;@42483
	jne	@@44	;@42487
	mov	ax, word ptr [bx+6976h]	;@42489
	jmp	short @@47	;@4248D
@@44:	mov	word ptr [bx+6936h], di	;@4248F
	mov	word ptr [bx+68F6h], si	;@42493
	xchg	bx, si	;@42497
	mov	es, word ptr ds:[65B6h]	;@42499
	mov	bx, word ptr es:[bx+5]	;@4249D
	mov	es, word ptr ds:[615Ah]	;@424A1
	mov	bx, word ptr es:[bx+2]	;@424A5
	mov	es, word ptr ds:[7AC0h]	;@424A9
	mov	word ptr es:[2], di	;@424AD
	jmp	short @@46	;@424B2
@@45:	mov	bx, word ptr es:[bx]	;@424B4
@@46:	cmp	di, word ptr es:[bx+2]	;@424B7
	jne	@@45	;@424BB
	mov	ax, bx	;@424BD
	mov	word ptr [si+6976h], ax	;@424BF
@@47:	pop	di	;@424C3
	pop	si	;@424C4
	pop	bp	;@424C5
	retf	4	;@424C6
	push	bp	;@424C9
	mov	bp, sp	;@424CA
	push	si	;@424CC
	push	di	;@424CD
	mov	di, word ptr ds:[65B4h]	;@424CE
	jmp	short @@50	;@424D2
@@48:	push	word ptr [bp+6]	;@424D4
	mov	es, word ptr ds:[7A46h]	;@424D7
	push	word ptr es:[di+6]	;@424DB
	push	cs	;@424DF
	call	@@25	;@424E0
	mov	si, ax	;@424E3
	or	si, si	;@424E5
	je	@@49	;@424E7
	jmp	short @@53	;@424E9
@@49:	mov	es, word ptr ds:[7A46h]	;@424EB
	mov	di, word ptr es:[di]	;@424EF
@@50:	cmp	di, word ptr ds:[65DCh]	;@424F2
	jne	@@48	;@424F6
	mov	es, word ptr ds:[662Ch]	;@424F8
	mov	al, byte ptr es:[7]	;@424FC
	and	al, 0F8h	;@42500
	or	al, 2	;@42502
	mov	byte ptr es:[7], al	;@42504
	mov	es, word ptr ds:[7A4Eh]	;@42508
	mov	bx, word ptr [bp+6]	;@4250C
	mov	si, word ptr es:[bx]	;@4250F
	jmp	short @@52	;@42512
@@51:	mov	es, word ptr ds:[662Ch]	;@42514
	mov	si, word ptr es:[si]	;@42518
@@52:	mov	es, word ptr ds:[662Ch]	;@4251B
	mov	al, byte ptr es:[si+7]	;@4251F
	mov	ah, 0	;@42523
	and	ax, 7	;@42525
	cmp	ax, 2	;@42528
	jne	@@51	;@4252B
@@53:	mov	ax, si	;@4252D
	pop	di	;@4252F
	pop	si	;@42530
	pop	bp	;@42531
	retf	2	;@42532
	push	bp	;@42535
	mov	bp, sp	;@42536
	push	si	;@42538
	push	di	;@42539
	mov	di, word ptr [bp+8]	;@4253A
	push	di	;@4253D
	push	word ptr ds:[6504h]	;@4253E
	push	cs	;@42542
	call	@@43	;@42543
	mov	si, ax	;@42546
	or	si, si	;@42548
	je	@@54	;@4254A
	mov	es, word ptr ds:[7AC0h]	;@4254C
	mov	al, byte ptr es:[si+4]	;@42550
	mov	ah, 0	;@42554
	test	ax, 80h	;@42556
	jne	@@54	;@42559
	mov	ax, 0ADh	;@4255B
	push	ax	;@4255E
	push	di	;@4255F
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@42560
@@54:	push	word ptr [bp+6]	;@42565
	push	cs	;@42568
	call	L41C80	;@42569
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
	call	@@42	;@425AC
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
	push	bp	;@425E4
	mov	bp, sp	;@425E5
	push	si	;@425E7
	push	word ptr [bp+0Eh]	;@425E8
	push	word ptr [bp+0Ch]	;@425EB
	xor	ax, ax	;@425EE
	push	ax	;@425F0
	db	9Ah, 20h, 0, 40h, 3	; lcall 0x340, 0x20	;@425F1
	push	ax	;@425F6
	mov	ax, 6	;@425F7
	push	ax	;@425FA
	push	cs	;@425FB
	call	@@13	;@425FC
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
	je	@@55	;@42657
	mov	ax, word ptr [bp+6]	;@42659
	mov	word ptr es:[si+0Fh], ax	;@4265C
	mov	word ptr es:[si+11h], 1	;@42660
	mov	al, byte ptr es:[si+0Ch]	;@42666
	and	al, 0FCh	;@4266A
	mov	byte ptr es:[si+0Ch], al	;@4266C
@@55:	mov	ax, si	;@42670
	pop	si	;@42672
	pop	bp	;@42673
	retf	0Ah	;@42674
@@56:	push	bp	;@42677
	mov	bp, sp	;@42678
	push	si	;@4267A
	push	ds	;@4267B
	mov	ax, 7A46h	;@4267C
	push	ax	;@4267F
	mov	ax, 15h	;@42680
	push	ax	;@42683
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@42684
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
	push	bp	;@426D8
	mov	bp, sp	;@426D9
	push	si	;@426DB
	push	cs	;@426DC
	call	@@56	;@426DD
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
	push	bp	;@42708
	mov	bp, sp	;@42709
	sub	sp, 0Ah	;@4270B
	push	si	;@4270E
	push	di	;@4270F
	mov	di, word ptr ds:[65B4h]	;@42710
	cmp	di, word ptr ds:[60FEh]	;@42714
	je	@@57	;@42718
	cmp	byte ptr ds:[64BCh], 0	;@4271A
	je	@@58	;@4271F
	mov	es, word ptr ds:[7A46h]	;@42721
	cmp	byte ptr es:[di+14h], 0	;@42725
	je	@@58	;@4272A
@@57:	mov	ax, 1	;@4272C
	jmp	short @@59	;@4272F
@@58:	xor	ax, ax	;@42731
@@59:	mov	byte ptr [bp-5], al	;@42733
	mov	al, byte ptr [bp+6]	;@42736
	mov	ah, 0	;@42739
	or	ax, ax	;@4273B
	je	@@60	;@4273D
	jmp	@@71	;@4273F
@@60:	mov	es, word ptr ds:[7A46h]	;@42742
	mov	si, word ptr es:[di+4]	;@42746
	jmp	@@70	;@4274A
@@61:	mov	es, word ptr ds:[662Ch]	;@4274D
	cmp	word ptr es:[si+2], 0	;@42751
	jne	@@62	;@42756
	jmp	@@69	;@42758
@@62:	mov	word ptr [bp-0Ah], 0	;@4275B
	mov	al, byte ptr es:[si+7]	;@42760
	mov	ah, 0	;@42764
	sar	ax, 1	;@42766
	sar	ax, 1	;@42768
	sar	ax, 1	;@4276A
	cmp	ax, 4	;@4276C
	je	@@64	;@4276F
	cmp	ax, 5	;@42771
	je	@@64	;@42774
	cmp	ax, 6	;@42776
	je	@@63	;@42779
	jmp	short @@68	;@4277B
@@63:	mov	es, word ptr ds:[662Ch]	;@4277D
	mov	al, byte ptr es:[si+6]	;@42781
	mov	ah, 0	;@42785
	test	ax, 4	;@42787
	jne	@@68	;@4278A
	mov	word ptr [bp-0Ah], 163h	;@4278C
	jmp	short @@68	;@42791
@@64:	mov	es, word ptr ds:[662Ch]	;@42793
	mov	al, byte ptr es:[si+6]	;@42797
	mov	ah, 0	;@4279B
	test	ax, 7	;@4279D
	jne	@@65	;@427A0
	mov	word ptr [bp-0Ah], 17Ch	;@427A2
	jmp	short @@68	;@427A7
@@65:	mov	es, word ptr ds:[662Ch]	;@427A9
	mov	al, byte ptr es:[si+6]	;@427AD
	mov	ah, 0	;@427B1
	test	ax, 4	;@427B3
	jne	@@68	;@427B6
	mov	bx, word ptr es:[si+4]	;@427B8
	mov	es, word ptr ds:[65B6h]	;@427BC
	mov	bx, word ptr es:[bx]	;@427C0
	test	byte ptr [bx+9EAh], 14h	;@427C3
	je	@@66	;@427C8
	mov	es, word ptr ds:[662Ch]	;@427CA
	mov	bx, word ptr es:[si+4]	;@427CE
	mov	es, word ptr ds:[65B6h]	;@427D2
	test	byte ptr es:[bx+2], 20h	;@427D6
	je	@@66	;@427DB
	mov	ax, 17Ch	;@427DD
	jmp	short @@67	;@427E0
@@66:	mov	ax, 173h	;@427E2
@@67:	mov	word ptr [bp-0Ah], ax	;@427E5
@@68:	cmp	word ptr [bp-0Ah], 0	;@427E8
	je	@@69	;@427EC
	push	word ptr [bp-0Ah]	;@427EE
	mov	es, word ptr ds:[662Ch]	;@427F1
	push	word ptr es:[si+2]	;@427F5
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@427F9
	push	dx	;@427FE
	push	ax	;@427FF
	xor	ax, ax	;@42800
	xor	dx, dx	;@42802
	push	ax	;@42804
	push	dx	;@42805
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@42806
@@69:	mov	es, word ptr ds:[662Ch]	;@4280B
	mov	si, word ptr es:[si]	;@4280F
@@70:	or	si, si	;@42812
	je	@@71	;@42814
	jmp	@@61	;@42816
@@71:	mov	ax, word ptr ds:[6124h]	;@42819
	jmp	@@80	;@4281C
@@72:	cmp	byte ptr [bp-5], 0	;@4281F
	je	@@76	;@42823
	mov	al, byte ptr [bp+6]	;@42825
	mov	ah, 0	;@42828
	or	ax, ax	;@4282A
	jne	@@76	;@4282C
	cmp	byte ptr ds:[64BCh], 0	;@4282E
	jne	@@73	;@42833
	jmp	@@79	;@42835
@@73:	jmp	short @@75	;@42838
@@74:	mov	bx, word ptr [bp-4]	;@4283A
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
	db	9Ah, 0F2h, 0, 38h, 2	; lcall 0x238, 0xf2	;@42860
@@75:	mov	bx, word ptr [bp-4]	;@42865
	mov	es, word ptr ds:[65CEh]	;@42868
	cmp	word ptr es:[bx+0Bh], 0	;@4286C
	jne	@@74	;@42871
	jmp	short @@79	;@42873
@@76:	mov	bx, word ptr [bp-4]	;@42875
	mov	es, word ptr ds:[65CEh]	;@42878
	mov	ax, word ptr es:[bx+8]	;@4287C
	mov	es, word ptr ds:[7A46h]	;@42880
	cmp	ax, word ptr es:[di+12h]	;@42884
	jle	@@77	;@42888
	mov	es, word ptr ds:[65CEh]	;@4288A
	mov	ax, word ptr es:[bx+8]	;@4288E
	cmp	ax, word ptr ds:[6128h]	;@42892
	jle	@@78	;@42896
@@77:	mov	bx, word ptr [bp-4]	;@42898
	mov	es, word ptr ds:[65CEh]	;@4289B
	mov	ax, word ptr es:[bx+6]	;@4289F
	mov	es, word ptr ds:[7A46h]	;@428A3
	cmp	ax, word ptr es:[di+12h]	;@428A7
	jle	@@79	;@428AB
	mov	es, word ptr ds:[65CEh]	;@428AD
	mov	ax, word ptr es:[bx+6]	;@428B1
	cmp	ax, word ptr ds:[6128h]	;@428B5
	jg	@@79	;@428B9
@@78:	mov	es, word ptr ds:[7A46h]	;@428BB
	mov	ax, word ptr es:[di+12h]	;@428BF
	mov	bx, word ptr [bp-4]	;@428C3
	mov	es, word ptr ds:[65CEh]	;@428C6
	mov	word ptr es:[bx+8], ax	;@428CA
@@79:	mov	es, word ptr ds:[65CEh]	;@428CE
	mov	bx, word ptr [bp-4]	;@428D2
	mov	ax, word ptr es:[bx]	;@428D5
@@80:	mov	word ptr [bp-4], ax	;@428D8
	cmp	word ptr [bp-4], 0	;@428DB
	je	@@81	;@428DF
	jmp	@@72	;@428E1
@@81:	mov	es, word ptr ds:[7A46h]	;@428E4
	mov	ax, word ptr es:[di+12h]	;@428E8
	mov	word ptr ds:[6128h], ax	;@428EC
	mov	ax, word ptr es:[di]	;@428EF
	mov	word ptr ds:[65B4h], ax	;@428F2
	cmp	byte ptr [bp+6], 0	;@428F5
	je	@@82	;@428F9
	mov	ax, word ptr es:[di+10h]	;@428FB
	mov	bx, word ptr ds:[65B4h]	;@428FF
	mov	word ptr es:[bx+10h], ax	;@42903
	jmp	short @@86	;@42907
@@82:	mov	es, word ptr ds:[7A46h]	;@42909
	mov	si, word ptr es:[di+4]	;@4290D
	jmp	short @@85	;@42911
@@83:	mov	es, word ptr ds:[662Ch]	;@42913
	mov	ax, word ptr es:[si]	;@42917
	mov	word ptr [bp-8], ax	;@4291A
	mov	al, byte ptr es:[si+7]	;@4291D
	mov	ah, 0	;@42921
	sar	ax, 1	;@42923
	sar	ax, 1	;@42925
	sar	ax, 1	;@42927
	cmp	ax, 2	;@42929
	jne	@@84	;@4292C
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
@@84:	mov	si, word ptr [bp-8]	;@42955
@@85:	or	si, si	;@42958
	jne	@@83	;@4295A
@@86:	cmp	byte ptr [bp-5], 0	;@4295C
	je	@@87	;@42960
	mov	al, byte ptr [bp+6]	;@42962
	mov	ah, 0	;@42965
	or	ax, ax	;@42967
	jne	@@87	;@42969
	mov	word ptr ds:[6632h], 0	;@4296B
	mov	es, word ptr ds:[7A46h]	;@42971
	mov	ax, word ptr es:[di+0Ah]	;@42975
	mov	word ptr ds:[6630h], ax	;@42979
	mov	word ptr ds:[65BCh], 0	;@4297C
	mov	ax, word ptr es:[di+0Ch]	;@42982
	mov	word ptr ds:[65BAh], ax	;@42986
@@87:	pop	di	;@42989
	pop	si	;@4298A
	mov	sp, bp	;@4298B
	pop	bp	;@4298D
	retf	2	;@4298E
	push	bp	;@42991
	mov	bp, sp	;@42992
	push	si	;@42994
	push	ds	;@42995
	mov	ax, 65CEh	;@42996
	push	ax	;@42999
	mov	ax, 0Dh	;@4299A
	push	ax	;@4299D
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@4299E
	mov	si, ax	;@429A3
	push	word ptr ds:[65CEh]	;@429A5
	push	si	;@429A9
	xor	ax, ax	;@429AA
	push	ax	;@429AC
	mov	ax, 0Dh	;@429AD
	push	ax	;@429B0
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@429B1
	mov	es, word ptr ds:[65CEh]	;@429B6
	mov	ax, word ptr ds:[6124h]	;@429BA
	mov	word ptr es:[si], ax	;@429BD
	mov	word ptr ds:[6124h], si	;@429C0
	mov	word ptr es:[si+8], 7FFFh	;@429C4
	mov	ax, si	;@429CA
	pop	si	;@429CC
	pop	bp	;@429CD
	retf	;@429CE
	push	bp	;@429CF
	mov	bp, sp	;@429D0
	push	si	;@429D2
	push	ds	;@429D3
	mov	ax, 65CEh	;@429D4
	push	ax	;@429D7
	mov	ax, 0Ah	;@429D8
	push	ax	;@429DB
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@429DC
	mov	si, ax	;@429E1
	push	word ptr ds:[65CEh]	;@429E3
	push	si	;@429E7
	xor	ax, ax	;@429E8
	push	ax	;@429EA
	mov	ax, 0Ah	;@429EB
	push	ax	;@429EE
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@429EF
	mov	es, word ptr ds:[65CEh]	;@429F4
	mov	ax, word ptr ds:[6122h]	;@429F8
	mov	word ptr es:[si], ax	;@429FB
	mov	word ptr ds:[6122h], si	;@429FE
	mov	ax, si	;@42A02
	pop	si	;@42A04
	pop	bp	;@42A05
	retf	;@42A06
@@88:	push	bp	;@42A07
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
	jne	@@89	;@42A25
	push	word ptr es:[si+0Ah]	;@42A27
	push	cs	;@42A2B
	call	@@88	;@42A2C
	jmp	@@112	;@42A2F
@@89:	mov	es, word ptr ds:[662Ch]	;@42A32
	cmp	word ptr es:[si+8], 0	;@42A36
	je	@@90	;@42A3B
	jmp	@@111	;@42A3D
@@90:	mov	es, word ptr ds:[662Ch]	;@42A40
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
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@42A6A
	mov	es, word ptr ds:[65B6h]	;@42A6F
	cmp	word ptr es:[di], 12h	;@42A73
	jne	@@93	;@42A77
	test	byte ptr [bp-1], 80h	;@42A79
	je	@@91	;@42A7D
	mov	ax, 0FFFFh	;@42A7F
	jmp	short @@92	;@42A82
@@91:	mov	ax, word ptr ds:[8880h]	;@42A84
@@92:	jmp	short @@101	;@42A87
@@93:	mov	bx, word ptr [bp-4]	;@42A89
	dec	bx	;@42A8C
	cmp	bx, 3	;@42A8D
	ja	@@100	;@42A90
	shl	bx, 1	;@42A92
	jmp	word ptr cs:[bx+0F5Ah]	;@42A94
	test	byte ptr [bp-1], 80h	;@42A99
	jne	@@94	;@42A9D
	cmp	word ptr ds:[8502h], 0	;@42A9F
	je	@@95	;@42AA4
@@94:	mov	word ptr [bp-0Ch], 0FFFFh	;@42AA6
	jmp	short @@102	;@42AAB
@@95:	mov	es, word ptr ds:[65B6h]	;@42AAD
	cmp	word ptr es:[di], 11h	;@42AB1
	jne	@@96	;@42AB5
	test	byte ptr es:[di+2], 40h	;@42AB7
	je	@@96	;@42ABC
	jmp	@@94	;@42ABE
@@96:	test	byte ptr [bp-1], 80h	;@42AC0
	je	@@97	;@42AC4
	db	9Ah, 2Ah, 0, 70h, 3	; lcall 0x370, 0x2a	;@42AC6
	jmp	short @@101	;@42ACB
@@97:	test	byte ptr [bp-1], 1	;@42ACD
	je	@@98	;@42AD1
	mov	ax, word ptr ds:[88E4h]	;@42AD3
	jmp	short @@99	;@42AD6
@@98:	mov	ax, word ptr ds:[886Eh]	;@42AD8
@@99:	mov	word ptr [bp-0Ch], ax	;@42ADB
	jmp	short @@102	;@42ADE
@@100:	mov	ax, word ptr ds:[886Eh]	;@42AE0
@@101:	mov	word ptr [bp-0Ch], ax	;@42AE3
@@102:	mov	es, word ptr ds:[65B6h]	;@42AE6
	cmp	word ptr es:[di], 12h	;@42AEA
	jne	@@103	;@42AEE
	mov	es, word ptr ds:[662Ch]	;@42AF0
	mov	al, byte ptr es:[si+0Ch]	;@42AF4
	mov	ah, 0	;@42AF8
	and	ax, 3	;@42AFA
	cmp	ax, 3	;@42AFD
	jne	@@103	;@42B00
	mov	ax, word ptr es:[si+0Dh]	;@42B02
	mov	word ptr [bp-0Ah], ax	;@42B06
@@103:	mov	word ptr [bp-8], si	;@42B09
	test	byte ptr [bp-1], 80h	;@42B0C
	je	@@104	;@42B10
	mov	ax, 10h	;@42B12
	jmp	short @@105	;@42B15
@@104:	mov	ax, 4	;@42B17
@@105:	mov	dl, byte ptr [bp-1]	;@42B1A
	mov	dh, 0	;@42B1D
	and	dx, 40h	;@42B1F
	or	dx, ax	;@42B22
	mov	word ptr [bp-6], dx	;@42B24
	mov	es, word ptr ds:[65B6h]	;@42B27
	test	byte ptr es:[di+2], 1	;@42B2B
	je	@@106	;@42B30
	or	word ptr [bp-6], 1	;@42B32
@@106:	mov	es, word ptr ds:[65B6h]	;@42B36
	test	byte ptr es:[di+2], 2	;@42B3A
	je	@@107	;@42B3F
	or	word ptr [bp-6], 2	;@42B41
@@107:	mov	es, word ptr ds:[65B6h]	;@42B45
	cmp	word ptr es:[di], 12h	;@42B49
	jne	@@108	;@42B4D
	test	byte ptr es:[di+0Ch], 80h	;@42B4F
	je	@@108	;@42B54
	or	word ptr [bp-6], 200h	;@42B56
@@108:	cmp	word ptr [bp-4], 5	;@42B5B
	je	@@109	;@42B5F
	cmp	word ptr [bp-4], 6	;@42B61
	jne	@@110	;@42B65
@@109:	push	ds	;@42B67
	mov	ax, 64A6h	;@42B68
	push	ax	;@42B6B
	mov	ax, 0Ah	;@42B6C
	push	ax	;@42B6F
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@42B70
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
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@42B92
	jmp	short @@111	;@42B97
@@110:	push	ds	;@42B99
	mov	ax, 65DEh	;@42B9A
	push	ax	;@42B9D
	mov	ax, 0Ah	;@42B9E
	push	ax	;@42BA1
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@42BA2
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
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@42BC5
@@111:	mov	es, word ptr ds:[662Ch]	;@42BCA
	mov	ax, word ptr es:[si+8]	;@42BCE
@@112:	pop	di	;@42BD2
	pop	si	;@42BD3
	mov	sp, bp	;@42BD4
	pop	bp	;@42BD6
	retf	2	;@42BD7
	db	2Dh, 0Eh, 19h, 0Eh, 2Dh, 0Eh, 2Dh, 0Eh	;@42BDA
	push	bp	;@42BE2
	mov	bp, sp	;@42BE3
	push	si	;@42BE5
	mov	si, word ptr [bp+6]	;@42BE6
	test	si, 1	;@42BE9
	je	@@113	;@42BED
	mov	bx, si	;@42BEF
	and	bx, -2	;@42BF1
	mov	es, word ptr ds:[64A6h]	;@42BF4
	mov	ax, word ptr es:[bx+8]	;@42BF8
	jmp	short @@114	;@42BFC
@@113:	mov	es, word ptr ds:[65DEh]	;@42BFE
	mov	ax, word ptr es:[si+8]	;@42C02
@@114:	pop	si	;@42C06
	pop	bp	;@42C07
	retf	2	;@42C08
	push	bp	;@42C0B
	mov	bp, sp	;@42C0C
	push	si	;@42C0E
	push	di	;@42C0F
	mov	si, word ptr [bp+8]	;@42C10
	mov	di, word ptr [bp+6]	;@42C13
	test	si, 1	;@42C16
	je	@@115	;@42C1A
	mov	bx, si	;@42C1C
	and	bx, -2	;@42C1E
	mov	es, word ptr ds:[64A6h]	;@42C21
	or	word ptr es:[bx+8], di	;@42C25
	jmp	short @@116	;@42C29
@@115:	mov	es, word ptr ds:[65DEh]	;@42C2B
	or	word ptr es:[si+8], di	;@42C2F
@@116:	pop	di	;@42C33
	pop	si	;@42C34
	pop	bp	;@42C35
	retf	4	;@42C36
@@117:	push	bp	;@42C39
	mov	bp, sp	;@42C3A
	push	si	;@42C3C
	mov	si, word ptr [bp+6]	;@42C3D
	test	si, 1	;@42C40
	je	@@118	;@42C44
	mov	bx, si	;@42C46
	and	bx, -2	;@42C48
	mov	es, word ptr ds:[64A6h]	;@42C4B
	mov	ax, word ptr es:[bx+6]	;@42C4F
	jmp	short @@119	;@42C53
@@118:	mov	es, word ptr ds:[65DEh]	;@42C55
	mov	ax, word ptr es:[si+6]	;@42C59
@@119:	pop	si	;@42C5D
	pop	bp	;@42C5E
	retf	2	;@42C5F
	push	bp	;@42C62
	mov	bp, sp	;@42C63
	push	si	;@42C65
	push	di	;@42C66
	mov	si, word ptr [bp+8]	;@42C67
	mov	di, word ptr [bp+6]	;@42C6A
	test	si, 1	;@42C6D
	je	@@120	;@42C71
	mov	bx, si	;@42C73
	and	bx, -2	;@42C75
	mov	es, word ptr ds:[64A6h]	;@42C78
	mov	ax, di	;@42C7C
	not	ax	;@42C7E
	and	word ptr es:[bx+8], ax	;@42C80
	jmp	short @@121	;@42C84
@@120:	mov	es, word ptr ds:[65DEh]	;@42C86
	mov	ax, di	;@42C8A
	not	ax	;@42C8C
	and	word ptr es:[si+8], ax	;@42C8E
@@121:	pop	di	;@42C92
	pop	si	;@42C93
	pop	bp	;@42C94
	retf	4	;@42C95
	push	bp	;@42C98
	mov	bp, sp	;@42C99
	push	word ptr [bp+8]	;@42C9B
	push	cs	;@42C9E
	call	@@117	;@42C9F
	mov	es, word ptr ds:[662Ch]	;@42CA2
	mov	dl, byte ptr [bp+6]	;@42CA6
	mov	bx, ax	;@42CA9
	or	byte ptr es:[bx+6], dl	;@42CAB
	pop	bp	;@42CAF
	retf	4	;@42CB0
	push	bp	;@42CB3
	mov	bp, sp	;@42CB4
	push	word ptr [bp+6]	;@42CB6
	push	cs	;@42CB9
	call	@@117	;@42CBA
	mov	es, word ptr ds:[662Ch]	;@42CBD
	mov	bx, ax	;@42CC1
	mov	al, byte ptr es:[bx+6]	;@42CC3
	mov	ah, 0	;@42CC7
	pop	bp	;@42CC9
	retf	2	;@42CCA
	push	bp	;@42CCD
	mov	bp, sp	;@42CCE
	push	si	;@42CD0
	push	ds	;@42CD1
	mov	ax, 6606h	;@42CD2
	push	ax	;@42CD5
	mov	ax, 4	;@42CD6
	push	ax	;@42CD9
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@42CDA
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
	push	bp	;@42CF9
	mov	bp, sp	;@42CFA
	push	ds	;@42CFC
	mov	ax, 6606h	;@42CFD
	push	ax	;@42D00
	push	word ptr [bp+6]	;@42D01
	db	9Ah, 34h, 0, 0E0h, 3	; lcall 0x3e0, 0x34	;@42D04
	pop	bp	;@42D09
	retf	2	;@42D0A
	push	bp	;@42D0D
	mov	bp, sp	;@42D0E
	push	si	;@42D10
	push	ds	;@42D11
	mov	ax, 65FEh	;@42D12
	push	ax	;@42D15
	mov	ax, 4	;@42D16
	push	ax	;@42D19
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@42D1A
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
	push	bp	;@42D39
	mov	bp, sp	;@42D3A
	push	si	;@42D3C
	mov	si, word ptr ds:[65B4h]	;@42D3D
	jmp	short @@124	;@42D41
@@122:	mov	es, word ptr ds:[7A46h]	;@42D43
	mov	ax, word ptr ds:[6630h]	;@42D47
	mov	word ptr es:[si+0Ah], ax	;@42D4A
	cmp	byte ptr [bp+6], 0	;@42D4E
	je	@@123	;@42D52
	mov	ax, word ptr ds:[65BAh]	;@42D54
	mov	word ptr es:[si+0Ch], ax	;@42D57
@@123:	mov	es, word ptr ds:[7A46h]	;@42D5B
	mov	si, word ptr es:[si]	;@42D5F
@@124:	cmp	si, word ptr ds:[65DCh]	;@42D62
	jne	@@122	;@42D66
	pop	si	;@42D68
	pop	bp	;@42D69
	retf	2	;@42D6A
	push	bp	;@42D6D
	mov	bp, sp	;@42D6E
	push	si	;@42D70
	push	ds	;@42D71
	mov	ax, 6644h	;@42D72
	push	ax	;@42D75
	mov	ax, 0Ah	;@42D76
	push	ax	;@42D79
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@42D7A
	mov	si, ax	;@42D7F
	push	word ptr ds:[6644h]	;@42D81
	push	si	;@42D85
	xor	ax, ax	;@42D86
	push	ax	;@42D88
	mov	ax, 0Ah	;@42D89
	push	ax	;@42D8C
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@42D8D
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
L42DF0:	push	bp	;@42DF0
	mov	bp, sp	;@42DF1
	push	si	;@42DF3
	cmp	word ptr ds:[60C8h], 0	;@42DF4
	jbe	@@1	;@42DF9
	db	9Ah, 25h, 0, 0A0h, 2	; lcall 0x2a0, 0x25	;@42DFB
	jmp	short @@2	;@42E00
@@1:	push	word ptr [bp+6]	;@42E02
	db	9Ah, 43h, 0, 50h, 3	; lcall 0x350, 0x43	;@42E05
@@2:	mov	si, ax	;@42E0A
	cmp	si, -1	;@42E0C
	jne	@@3	;@42E0F
	mov	byte ptr ds:[637Ch], 0	;@42E11
@@3:	mov	ax, si	;@42E16
	pop	si	;@42E18
	pop	bp	;@42E19
	retf	2	;@42E1A
@@4:	push	bp	;@42E1D
	mov	bp, sp	;@42E1E
	cmp	word ptr ds:[847Ch], 82h	;@42E20
	jne	@@11	;@42E26
	cmp	word ptr ds:[60C8h], 0	;@42E28
	jbe	@@8	;@42E2D
	jmp	short @@6	;@42E2F
@@5:	dec	word ptr ds:[60C8h]	;@42E31
	mov	ax, word ptr ds:[60C8h]	;@42E35
	or	ax, ax	;@42E38
	je	@@7	;@42E3A
@@6:	mov	bx, word ptr ds:[60C8h]	;@42E3C
	dec	bx	;@42E40
	shl	bx, 1	;@42E41
	push	word ptr [bx+614Ch]	;@42E43
	push	ds	;@42E47
	mov	ax, 847Ch	;@42E48
	push	ax	;@42E4B
	db	9Ah, 20h, 0, 0A0h, 2	; lcall 0x2a0, 0x20	;@42E4C
	cmp	word ptr ds:[847Ch], 82h	;@42E51
	je	@@5	;@42E57
@@7:	cmp	word ptr ds:[847Ch], 82h	;@42E59
	jne	@@10	;@42E5F
	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@42E61
	jmp	short @@10	;@42E66
@@8:	cmp	byte ptr ds:[64B2h], 0	;@42E68
	je	@@9	;@42E6D
	mov	word ptr ds:[847Ch], 0	;@42E6F
	jmp	short @@10	;@42E75
@@9:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@42E77
@@10:	cmp	byte ptr ds:[6156h], 0	;@42E7C
	je	@@11	;@42E81
	push	word ptr ds:[6384h]	;@42E83
	push	ds	;@42E87
	mov	ax, 847Ch	;@42E88
	push	ax	;@42E8B
	db	9Ah, 4Dh, 0, 0A0h, 2	; lcall 0x2a0, 0x4d	;@42E8C
@@11:	pop	bp	;@42E91
	retf	;@42E92
	push	bp	;@42E93
	mov	bp, sp	;@42E94
	push	si	;@42E96
	cmp	byte ptr ds:[637Ch], 0	;@42E97
	je	@@13	;@42E9C
	xor	si, si	;@42E9E
	cmp	byte ptr ds:[6156h], 0	;@42EA0
	je	@@12	;@42EA5
	db	9Ah, 48h, 0, 0A0h, 2	; lcall 0x2a0, 0x48	;@42EA7
	jmp	short @@13	;@42EAC
@@12:	mov	ax, si	;@42EAE
	inc	si	;@42EB0
	push	ax	;@42EB1
	push	cs	;@42EB2
	call	L42DF0	;@42EB3
	cmp	ax, 0FFFFh	;@42EB6
	jne	@@12	;@42EB9
@@13:	cmp	word ptr ds:[60DEh], 0	;@42EBB
	jne	@@14	;@42EC0
	mov	al, byte ptr ds:[64B2h]	;@42EC2
	mov	ah, 0	;@42EC5
	or	ax, ax	;@42EC7
	jne	@@14	;@42EC9
	mov	byte ptr ds:[64B2h], 1	;@42ECB
@@14:	push	cs	;@42ED0
	call	@@4	;@42ED1
	mov	ax, 659Eh	;@42ED4
	push	ds	;@42ED7
	push	ax	;@42ED8
	mov	ax, 847Ch	;@42ED9
	push	ds	;@42EDC
	push	ax	;@42EDD
	mov	cx, 13h	;@42EDE
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@42EE1
	mov	word ptr ds:[847Ch], 82h	;@42EE6
	mov	ax, word ptr ds:[659Eh]	;@42EEC
	mov	word ptr ds:[60DEh], ax	;@42EEF
	cmp	word ptr ds:[60DEh], 34h	;@42EF2
	jne	@@15	;@42EF7
	mov	ax, 1	;@42EF9
	jmp	short @@16	;@42EFC
@@15:	xor	ax, ax	;@42EFE
@@16:	mov	byte ptr ds:[637Ch], al	;@42F00
	pop	si	;@42F03
	pop	bp	;@42F04
	retf	;@42F05
O102	ends
	end
