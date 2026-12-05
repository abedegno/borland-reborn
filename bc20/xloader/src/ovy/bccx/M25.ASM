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
	org	3C2h
PM_BCC_RUNTIME_BUILD	label	far
	org	3E3h
PM_003E3	label	far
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
S0048	segment at 48h
	org	231h
PM_05EE1	label	far
	org	24Bh
PM_05EFB	label	far
	org	265h
PM_05F15	label	far
	org	450h
PM_06100	label	far
S0048	ends
S0050	segment at 50h
	org	6
PM_05D96	label	far
S0050	ends
S0058	segment at 58h
	org	8
PM_05D98	label	far
	org	0D7h
PM_05E67	label	far
S0058	ends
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
S0110	segment at 110h
	org	9
PM_0A709	label	far
S0110	ends
S0150	segment at 150h
	org	5
PM_0AA35	label	far
S0150	ends
S0168	segment at 168h
	org	3
PM_0AAA3	label	far
S0168	ends
S0288	segment at 288h
	org	2Ah
PM_0AECA	label	far
S0288	ends
S0340	segment at 340h
	org	20h
PM_0B6F0	label	far
S0340	ends
S0350	segment at 350h
	org	25h
PM_0B705	label	far
	org	3Eh
PM_0B71E_350	label	far
	org	66h
PM_0B746	label	far
S0350	ends
S0368	segment at 368h
	org	20h
PM_0B700_368	label	far
S0368	ends
S03A8	segment at 3A8h
	org	2Fh
PM_0BDAF	label	far
S03A8	ends
S03E0	segment at 3E0h
	org	25h
PM_0BF85	label	far
	org	2Fh
PM_0BF8F	label	far
	org	34h
PM_0BF94	label	far
S03E0	ends
S03F8	segment at 3F8h
	org	20h
PM_0BFB0_3F8	label	far
	org	25h
PM_0BFB5	label	far
	org	2Ah
PM_0BFBA	label	far
	org	34h
PM_0BFC4	label	far
	org	48h
PM_0BFD8	label	far
	org	4Dh
PM_0BFDD	label	far
S03F8	ends
S0400	segment at 400h
	org	25h
PM_0BFF5	label	far
	org	2Ah
PM_0BFFA	label	far
	org	2Fh
PM_0BFFF	label	far
	org	4Dh
PM_0C01D	label	far
	org	52h
PM_0C022	label	far
	org	5Ch
PM_0C02C	label	far
S0400	ends
S0410	segment at 410h
	org	2Fh
PM_0C06F	label	far
	org	34h
PM_0C074_410	label	far
S0410	ends
S0418	segment at 418h
	org	2Ah
PM_0C06A	label	far
	org	3Eh
PM_0C07E	label	far
	org	7Ah
PM_0C0BA	label	far
	org	84h
PM_0C0C4	label	far
	org	89h
PM_0C0C9	label	far
S0418	ends
S0428	segment at 428h
	org	34h
PM_MANGLE_PLAIN_NAME	label	far
	org	3Eh
PM_0C0BE	label	far
	org	61h
PM_0C0E1	label	far
S0428	ends
S0438	segment at 438h
	org	20h
PM_0C0D0_438	label	far
S0438	ends
S0440	segment at 440h
	org	20h
PM_0C110	label	far
	org	2Ah
PM_0C11A	label	far
	org	3Eh
PM_0C12E	label	far
	org	66h
PM_0C156	label	far
S0440	ends
S0490	segment at 490h
	org	25h
PM_0C2E5	label	far
	org	34h
PM_0C2F4	label	far
	org	39h
PM_0C2F9	label	far
	org	43h
PM_0C303	label	far
	org	48h
PM_0C308	label	far
	org	52h
PM_0C312	label	far
	org	5Ch
PM_0C31C	label	far
	org	66h
PM_0C326	label	far
	org	6Bh
PM_0C32B	label	far
	org	70h
PM_0C330	label	far
	org	75h
PM_0C335	label	far
	org	7Ah
PM_0C33A	label	far
S0490	ends

O130	segment para public 'CODE'
	assume	cs:O130
FOLD_STATEMENT_EXPR:	push	bp	;@5A1F0
	mov	bp, sp	;@5A1F1
	cmp	word ptr [bp+6], 0	;@5A1F3
	je	@@1	;@5A1F7
	mov	bx, word ptr [bp+6]	;@5A1F9
	mov	es, word ptr ds:[83A2h]	;@5A1FC
	cmp	word ptr es:[bx+2], 0	;@5A200
	jne	@@2	;@5A205
@@1:	mov	ax, word ptr [bp+6]	;@5A207
	jmp	short @@3	;@5A20A
@@2:	push	ss	;@5A20C
	lea	ax, [bp+6]	;@5A20D
	push	ax	;@5A210
	push	ss	;@5A211
	push	ax	;@5A212
	push	word ptr [bp+6]	;@5A213
	mov	ax, 3	;@5A216
	push	ax	;@5A219
	call	HOIST_SIDE_EFFECTS	;@5A21A
	push	word ptr [bp+6]	;@5A21D
	nop	;@5A220
	push	cs	;@5A221
	call	FOLD_EXPRESSION_O130	;@5A222
@@3:	pop	bp	;@5A225
	retf	2	;@5A226
HOIST_SIDE_EFFECTS:	inc	bp	;@5A229
	push	bp	;@5A22A
	mov	bp, sp	;@5A22B
	sub	sp, 4	;@5A22D
	push	si	;@5A230
	push	di	;@5A231
	mov	si, word ptr [bp+6]	;@5A232
	mov	di, word ptr [bp+4]	;@5A235
	mov	es, word ptr ds:[83A2h]	;@5A238
	mov	ax, word ptr es:[si+0Ah]	;@5A23C
	mov	word ptr [bp-2], ax	;@5A240
	mov	bx, word ptr es:[si]	;@5A243
	cmp	bx, 14h	;@5A246
	je	@@4	;@5A249
	jg	@@2	;@5A24B
	dec	bx	;@5A24D
	cmp	bx, 12h	;@5A24E
	jbe	@@1	;@5A251
	jmp	@@12	;@5A253
@@1:	shl	bx, 1	;@5A256
	jmp	word ptr cs:[bx+2BCh]	;@5A258
@@2:	sub	bx, 23h	;@5A25D
	cmp	bx, 13h	;@5A260
	jbe	@@3	;@5A263
	jmp	@@12	;@5A265
@@3:	shl	bx, 1	;@5A268
	jmp	word ptr cs:[bx+294h]	;@5A26A
@@4:	les	bx, dword ptr [bp+0Ch]	;@5A26F
	cmp	word ptr es:[bx], si	;@5A272
	jne	@@5	;@5A275
	jmp	@@12	;@5A277
@@5:	test	di, 1	;@5A27A
	jne	@@6	;@5A27E
	jmp	@@12	;@5A280
@@6:	mov	es, word ptr ds:[83A2h]	;@5A283
	mov	bx, word ptr [bp-2]	;@5A287
	cmp	word ptr es:[bx], 7	;@5A28A
	jle	@@7	;@5A28E
	jmp	@@12	;@5A290
@@7:	mov	es, word ptr ds:[83A2h]	;@5A293
	push	word ptr es:[si]	;@5A297
	push	word ptr es:[si+8]	;@5A29A
	push	word ptr [bp-2]	;@5A29E
	push	word ptr es:[si+0Ch]	;@5A2A1
	call	dword ptr ds:[82D4h]	;@5A2A5
	mov	word ptr [bp-4], ax	;@5A2A9
	push	ds	;@5A2AC
	mov	ax, 83A2h	;@5A2AD
	push	ax	;@5A2B0
	mov	ax, 14h	;@5A2B1
	push	ax	;@5A2B4
	call	far ptr PM_0BF8F	;@5A2B5
	les	bx, dword ptr [bp+8]	;@5A2BA
	mov	word ptr es:[bx], ax	;@5A2BD
	push	word ptr ds:[83A2h]	;@5A2C0
	push	word ptr es:[bx]	;@5A2C4
	push	word ptr ds:[83A2h]	;@5A2C7
	push	word ptr [bp-2]	;@5A2CB
	mov	cx, 14h	;@5A2CE
	call	far ptr PM_BCC_RUNTIME_COPY	;@5A2D1
	mov	ax, 2Ah	;@5A2D6
	push	ax	;@5A2D9
	les	bx, dword ptr [bp+0Ch]	;@5A2DA
	mov	bx, word ptr es:[bx]	;@5A2DD
	mov	es, word ptr ds:[83A2h]	;@5A2E0
	push	word ptr es:[bx+8]	;@5A2E4
	push	word ptr [bp-4]	;@5A2E8
	les	bx, dword ptr [bp+0Ch]	;@5A2EB
	push	word ptr es:[bx]	;@5A2EE
	call	dword ptr ds:[82D4h]	;@5A2F1
	les	bx, dword ptr [bp+0Ch]	;@5A2F5
	mov	word ptr es:[bx], ax	;@5A2F8
	jmp	@@14	;@5A2FB
	les	bx, dword ptr [bp+0Ch]	;@5A2FE
	cmp	word ptr es:[bx], si	;@5A301
	jne	@@8	;@5A304
	jmp	@@12	;@5A306
@@8:	test	di, 2	;@5A309
	jne	@@9	;@5A30D
	jmp	@@12	;@5A30F
@@9:	mov	es, word ptr ds:[83A2h]	;@5A312
	mov	bx, word ptr [bp-2]	;@5A316
	cmp	word ptr es:[bx], 7	;@5A319
	jle	@@10	;@5A31D
	jmp	@@12	;@5A31F
@@10:	mov	es, word ptr ds:[83A2h]	;@5A322
	mov	bx, word ptr es:[si]	;@5A326
	mov	al, byte ptr [bx+35D9h]	;@5A329
	cbw	;@5A32D
	push	ax	;@5A32E
	push	word ptr es:[si+8]	;@5A32F
	push	word ptr [bp-2]	;@5A333
	push	word ptr es:[si+0Ch]	;@5A336
	call	dword ptr ds:[82D4h]	;@5A33A
	mov	word ptr [bp-4], ax	;@5A33E
	push	ds	;@5A341
	mov	ax, 83A2h	;@5A342
	push	ax	;@5A345
	mov	ax, 14h	;@5A346
	push	ax	;@5A349
	call	far ptr PM_0BF8F	;@5A34A
	les	bx, dword ptr [bp+8]	;@5A34F
	mov	word ptr es:[bx], ax	;@5A352
	push	word ptr ds:[83A2h]	;@5A355
	push	word ptr es:[bx]	;@5A359
	push	word ptr ds:[83A2h]	;@5A35C
	push	word ptr [bp-2]	;@5A360
	mov	cx, 14h	;@5A363
	call	far ptr PM_BCC_RUNTIME_COPY	;@5A366
	mov	ax, 29h	;@5A36B
	push	ax	;@5A36E
	les	bx, dword ptr [bp+0Ch]	;@5A36F
	mov	bx, word ptr es:[bx]	;@5A372
	mov	es, word ptr ds:[83A2h]	;@5A375
	push	word ptr es:[bx+8]	;@5A379
	les	bx, dword ptr [bp+0Ch]	;@5A37D
	push	word ptr es:[bx]	;@5A380
	push	word ptr [bp-4]	;@5A383
	call	dword ptr ds:[82D4h]	;@5A386
	les	bx, dword ptr [bp+0Ch]	;@5A38A
	mov	word ptr es:[bx], ax	;@5A38D
	jmp	@@14	;@5A390
	mov	es, word ptr ds:[83A2h]	;@5A393
	mov	ax, word ptr es:[si+0Ah]	;@5A397
	mov	word ptr [bp-2], ax	;@5A39B
	push	word ptr [bp+0Eh]	;@5A39E
	push	word ptr [bp+0Ch]	;@5A3A1
	push	ss	;@5A3A4
	lea	ax, [bp-2]	;@5A3A5
	push	ax	;@5A3A8
	push	word ptr es:[si+0Ah]	;@5A3A9
	push	di	;@5A3AD
	call	HOIST_SIDE_EFFECTS	;@5A3AE
	mov	es, word ptr ds:[83A2h]	;@5A3B1
	mov	ax, word ptr [bp-2]	;@5A3B5
	mov	word ptr es:[si+0Ah], ax	;@5A3B8
	jmp	@@14	;@5A3BC
	test	di, 2	;@5A3BF
	je	@@11	;@5A3C3
	mov	es, word ptr ds:[83A2h]	;@5A3C5
	mov	ax, word ptr es:[si+0Ch]	;@5A3C9
	mov	word ptr [bp-2], ax	;@5A3CD
	push	word ptr [bp+0Eh]	;@5A3D0
	push	word ptr [bp+0Ch]	;@5A3D3
	push	ss	;@5A3D6
	lea	ax, [bp-2]	;@5A3D7
	push	ax	;@5A3DA
	push	word ptr es:[si+0Ch]	;@5A3DB
	mov	ax, 2	;@5A3DF
	push	ax	;@5A3E2
	call	HOIST_SIDE_EFFECTS	;@5A3E3
	mov	es, word ptr ds:[83A2h]	;@5A3E6
	mov	ax, word ptr [bp-2]	;@5A3EA
	mov	word ptr es:[si+0Ch], ax	;@5A3ED
@@11:	mov	es, word ptr ds:[83A2h]	;@5A3F1
	mov	ax, word ptr es:[si+0Ah]	;@5A3F5
	mov	word ptr [bp-2], ax	;@5A3F9
	push	ss	;@5A3FC
	lea	ax, [bp-2]	;@5A3FD
	push	ax	;@5A400
	push	ss	;@5A401
	push	ax	;@5A402
	push	word ptr es:[si+0Ah]	;@5A403
	mov	ax, 3	;@5A407
	push	ax	;@5A40A
	call	HOIST_SIDE_EFFECTS	;@5A40B
	mov	es, word ptr ds:[83A2h]	;@5A40E
	mov	ax, word ptr [bp-2]	;@5A412
	mov	word ptr es:[si+0Ah], ax	;@5A415
	jmp	short @@14	;@5A419
@@12:	mov	es, word ptr ds:[83A2h]	;@5A41B
	cmp	word ptr es:[si+0Ch], 0	;@5A41F
	je	@@13	;@5A424
	mov	ax, word ptr es:[si+0Ch]	;@5A426
	mov	word ptr [bp-2], ax	;@5A42A
	push	word ptr [bp+0Eh]	;@5A42D
	push	word ptr [bp+0Ch]	;@5A430
	push	ss	;@5A433
	lea	ax, [bp-2]	;@5A434
	push	ax	;@5A437
	push	word ptr es:[si+0Ch]	;@5A438
	push	di	;@5A43C
	call	HOIST_SIDE_EFFECTS	;@5A43D
	mov	es, word ptr ds:[83A2h]	;@5A440
	mov	ax, word ptr [bp-2]	;@5A444
	mov	word ptr es:[si+0Ch], ax	;@5A447
@@13:	mov	es, word ptr ds:[83A2h]	;@5A44B
	cmp	word ptr es:[si+0Ah], 0	;@5A44F
	je	@@14	;@5A454
	mov	ax, word ptr es:[si+0Ah]	;@5A456
	mov	word ptr [bp-2], ax	;@5A45A
	push	word ptr [bp+0Eh]	;@5A45D
	push	word ptr [bp+0Ch]	;@5A460
	push	ss	;@5A463
	lea	ax, [bp-2]	;@5A464
	push	ax	;@5A467
	push	word ptr es:[si+0Ah]	;@5A468
	push	di	;@5A46C
	call	HOIST_SIDE_EFFECTS	;@5A46D
	mov	es, word ptr ds:[83A2h]	;@5A470
	mov	ax, word ptr [bp-2]	;@5A474
	mov	word ptr es:[si+0Ah], ax	;@5A477
@@14:	pop	di	;@5A47B
	pop	si	;@5A47C
	mov	sp, bp	;@5A47D
	pop	bp	;@5A47F
	dec	bp	;@5A480
	ret	0Ch	;@5A481
	db	0Eh, 1, 0Eh, 1, 8Bh, 2, 2Bh, 2, 8Bh, 2, 8Bh, 2, 2Bh, 2, 0CFh, 1	;@5A484
	db	2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2
	db	0A3h, 1, 2Bh, 2, 2Bh, 2, 8Bh, 2
	db	8Bh, 2, 8Bh, 2, 8Bh, 2, 8Bh, 2, 8Bh, 2, 8Bh, 2, 8Bh, 2, 2Bh, 2	;@5A4AC
	db	2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2
	db	2Bh, 2, 2Bh, 2, 7Fh, 0
FOLD_EXPRESSION_O130:	push	bp	;@5A4D2
	mov	bp, sp	;@5A4D3
	sub	sp, 0Ah	;@5A4D5
	push	si	;@5A4D8
	push	di	;@5A4D9
	mov	si, word ptr [bp+6]	;@5A4DA
	cmp	sp, 912Ch	;@5A4DD
	jae	@@1	;@5A4E1
	mov	ax, 6	;@5A4E3
	push	ax	;@5A4E6
	call	far ptr PM_005D6	;@5A4E7
	inc	sp	;@5A4EC
	inc	sp	;@5A4ED
@@1:	or	si, si	;@5A4EE
	je	@@2	;@5A4F0
	mov	es, word ptr ds:[83A2h]	;@5A4F2
	cmp	word ptr es:[si+2], 0	;@5A4F6
	je	@@2	;@5A4FB
	cmp	word ptr es:[si], 35h	;@5A4FD
	jne	@@3	;@5A501
@@2:	mov	ax, si	;@5A503
	jmp	@@67	;@5A505
@@3:	mov	es, word ptr ds:[83A2h]	;@5A508
	cmp	word ptr es:[si+2], 15h	;@5A50C
	jne	@@6	;@5A511
	mov	ax, word ptr es:[si+8]	;@5A513
	mov	word ptr [bp-8], ax	;@5A517
	mov	bx, word ptr [bp-8]	;@5A51A
	mov	es, word ptr ds:[65B6h]	;@5A51D
	cmp	word ptr es:[bx+3], 1	;@5A521
	jne	@@4	;@5A526
	mov	ax, 1	;@5A528
	push	ax	;@5A52B
	call	dword ptr ds:[8324h]	;@5A52C
	mov	es, word ptr ds:[83A2h]	;@5A530
	jmp	short @@5	;@5A534
@@4:	mov	es, word ptr ds:[83A2h]	;@5A536
	mov	ax, word ptr ds:[79FEh]	;@5A53A
@@5:	mov	word ptr es:[si+8], ax	;@5A53D
	mov	es, word ptr ds:[83A2h]	;@5A541
	mov	bx, word ptr es:[si+8]	;@5A545
	mov	es, word ptr ds:[65B6h]	;@5A549
	mov	al, byte ptr es:[bx]	;@5A54D
	mov	ah, 0	;@5A550
	mov	es, word ptr ds:[83A2h]	;@5A552
	mov	word ptr es:[si+2], ax	;@5A556
@@6:	mov	es, word ptr ds:[83A2h]	;@5A55A
	cmp	word ptr es:[si], 7	;@5A55E
	jg	@@7	;@5A562
	mov	ax, si	;@5A564
	jmp	@@67	;@5A566
@@7:	mov	es, word ptr ds:[83A2h]	;@5A569
	push	word ptr es:[si+0Ah]	;@5A56D
	push	cs	;@5A571
	call	FOLD_EXPRESSION_O130	;@5A572
	mov	es, word ptr ds:[83A2h]	;@5A575
	mov	word ptr es:[si+0Ah], ax	;@5A579
	mov	di, ax	;@5A57D
	cmp	word ptr es:[si], 33h	;@5A57F
	jne	@@8	;@5A583
	mov	ax, si	;@5A585
	jmp	@@67	;@5A587
@@8:	mov	es, word ptr ds:[83A2h]	;@5A58A
	push	word ptr es:[si+0Ch]	;@5A58E
	push	cs	;@5A592
	call	FOLD_EXPRESSION_O130	;@5A593
	mov	es, word ptr ds:[83A2h]	;@5A596
	mov	word ptr es:[si+0Ch], ax	;@5A59A
	mov	word ptr [bp-4], ax	;@5A59E
	mov	bx, word ptr es:[si]	;@5A5A1
	sub	bx, 8	;@5A5A4
	cmp	bx, 2Ah	;@5A5A7
	jbe	@@9	;@5A5AA
	jmp	@@66	;@5A5AC
@@9:	shl	bx, 1	;@5A5AF
	jmp	word ptr cs:[bx+9D0h]	;@5A5B1
	mov	es, word ptr ds:[83A2h]	;@5A5B6
	mov	ax, word ptr es:[di]	;@5A5BA
	cmp	ax, word ptr es:[si]	;@5A5BD
	jne	@@10	;@5A5C0
	push	si	;@5A5C2
	push	di	;@5A5C3
	push	word ptr [bp-4]	;@5A5C4
	call	BCC_EXPR_6CC3	;@5A5C7
	mov	si, ax	;@5A5CA
	jmp	short @@12	;@5A5CC
@@10:	mov	es, word ptr ds:[83A2h]	;@5A5CE
	mov	bx, word ptr [bp-4]	;@5A5D2
	mov	ax, word ptr es:[bx]	;@5A5D5
	cmp	ax, word ptr es:[si]	;@5A5D8
	jne	@@11	;@5A5DB
	push	si	;@5A5DD
	push	word ptr [bp-4]	;@5A5DE
	push	di	;@5A5E1
	call	BCC_EXPR_6CC3	;@5A5E2
	mov	si, ax	;@5A5E5
	jmp	short @@12	;@5A5E7
@@11:	mov	es, word ptr ds:[83A2h]	;@5A5E9
	cmp	word ptr es:[di], 2	;@5A5ED
	jne	@@12	;@5A5F1
	mov	ax, word ptr [bp-4]	;@5A5F3
	mov	word ptr es:[si+0Ah], ax	;@5A5F6
	mov	word ptr es:[si+0Ch], di	;@5A5FA
@@12:	mov	es, word ptr ds:[83A2h]	;@5A5FE
	mov	ax, word ptr es:[si+0Ch]	;@5A602
	mov	word ptr [bp-4], ax	;@5A606
	mov	di, word ptr es:[si+0Ah]	;@5A609
	mov	bx, word ptr [bp-4]	;@5A60D
	cmp	word ptr es:[bx], 2	;@5A610
	je	@@13	;@5A614
	jmp	@@66	;@5A616
@@13:	cmp	word ptr es:[bx+0Ch], 0	;@5A619
	jl	@@17	;@5A61E
	jg	@@14	;@5A620
	cmp	word ptr es:[bx+0Ah], 0	;@5A622
	jbe	@@17	;@5A627
@@14:	mov	bx, word ptr [bp-4]	;@5A629
	mov	es, word ptr ds:[83A2h]	;@5A62C
	push	word ptr es:[bx+0Ch]	;@5A630
	push	word ptr es:[bx+0Ah]	;@5A634
	nop	;@5A638
	push	cs	;@5A639
	call	LOG2_POWER_OF_TWO_O130	;@5A63A
	mov	word ptr [bp-2], ax	;@5A63D
	cmp	word ptr [bp-2], 0	;@5A640
	jne	@@15	;@5A644
	mov	ax, di	;@5A646
	jmp	@@67	;@5A648
@@15:	cmp	word ptr [bp-2], 0	;@5A64B
	jg	@@16	;@5A64F
	jmp	@@66	;@5A651
@@16:	mov	ax, word ptr [bp-2]	;@5A654
	cwd	;@5A657
	mov	bx, word ptr [bp-4]	;@5A658
	mov	es, word ptr ds:[83A2h]	;@5A65B
	mov	word ptr es:[bx+0Ch], dx	;@5A65F
	mov	word ptr es:[bx+0Ah], ax	;@5A663
	mov	word ptr es:[bx+2], 2	;@5A667
	mov	word ptr es:[si], 0Dh	;@5A66D
	jmp	@@66	;@5A672
@@17:	mov	bx, word ptr [bp-4]	;@5A675
	mov	es, word ptr ds:[83A2h]	;@5A678
	mov	ax, word ptr es:[bx+0Ah]	;@5A67C
	or	ax, word ptr es:[bx+0Ch]	;@5A680
	je	@@18	;@5A684
	jmp	@@66	;@5A686
@@18:	cmp	word ptr es:[di], 2	;@5A689
	jne	@@19	;@5A68D
	jmp	@@66	;@5A68F
@@19:	mov	word ptr es:[si], 2Ah	;@5A692
	mov	ax, si	;@5A697
	jmp	@@67	;@5A699
	mov	es, word ptr ds:[83A2h]	;@5A69C
	mov	bx, word ptr [bp-4]	;@5A6A0
	cmp	word ptr es:[bx], 2	;@5A6A3
	je	@@20	;@5A6A7
	jmp	@@66	;@5A6A9
@@20:	cmp	word ptr es:[bx+0Ch], 0	;@5A6AC
	jge	@@21	;@5A6B1
	jmp	@@66	;@5A6B3
@@21:	jg	@@22	;@5A6B6
	cmp	word ptr es:[bx+0Ah], 0	;@5A6B8
	ja	@@22	;@5A6BD
	jmp	@@66	;@5A6BF
@@22:	mov	bx, word ptr [bp-4]	;@5A6C2
	mov	es, word ptr ds:[83A2h]	;@5A6C5
	push	word ptr es:[bx+0Ch]	;@5A6C9
	push	word ptr es:[bx+0Ah]	;@5A6CD
	nop	;@5A6D1
	push	cs	;@5A6D2
	call	LOG2_POWER_OF_TWO_O130	;@5A6D3
	mov	word ptr [bp-2], ax	;@5A6D6
	cmp	word ptr [bp-2], 0	;@5A6D9
	jne	@@23	;@5A6DD
	mov	ax, di	;@5A6DF
	jmp	@@67	;@5A6E1
@@23:	cmp	word ptr [bp-2], 0	;@5A6E4
	jg	@@24	;@5A6E8
	jmp	@@66	;@5A6EA
@@24:	mov	es, word ptr ds:[83A2h]	;@5A6ED
	mov	bx, word ptr es:[si+2]	;@5A6F1
	test	byte ptr [bx+9EAh], 20h	;@5A6F5
	jne	@@25	;@5A6FA
	jmp	@@66	;@5A6FC
@@25:	mov	ax, word ptr [bp-2]	;@5A6FF
	cwd	;@5A702
	mov	bx, word ptr [bp-4]	;@5A703
	mov	word ptr es:[bx+0Ch], dx	;@5A706
	mov	word ptr es:[bx+0Ah], ax	;@5A70A
	mov	word ptr es:[bx+2], 2	;@5A70E
	mov	word ptr es:[si], 0Eh	;@5A714
	jmp	@@66	;@5A719
	mov	es, word ptr ds:[83A2h]	;@5A71C
	mov	bx, word ptr [bp-4]	;@5A720
	cmp	word ptr es:[bx], 2	;@5A723
	je	@@26	;@5A727
	jmp	@@66	;@5A729
@@26:	cmp	word ptr es:[bx+0Ch], 0	;@5A72C
	jge	@@27	;@5A731
	jmp	@@66	;@5A733
@@27:	jg	@@28	;@5A736
	cmp	word ptr es:[bx+0Ah], 0	;@5A738
	ja	@@28	;@5A73D
	jmp	@@66	;@5A73F
@@28:	mov	bx, word ptr [bp-4]	;@5A742
	mov	es, word ptr ds:[83A2h]	;@5A745
	push	word ptr es:[bx+0Ch]	;@5A749
	push	word ptr es:[bx+0Ah]	;@5A74D
	nop	;@5A751
	push	cs	;@5A752
	call	LOG2_POWER_OF_TWO_O130	;@5A753
	mov	word ptr [bp-2], ax	;@5A756
	cmp	word ptr [bp-2], 0	;@5A759
	jne	@@29	;@5A75D
	mov	bx, word ptr [bp-4]	;@5A75F
	mov	es, word ptr ds:[83A2h]	;@5A762
	mov	word ptr es:[bx+0Ch], 0	;@5A766
	mov	word ptr es:[bx+0Ah], 0	;@5A76C
	mov	ax, word ptr [bp-4]	;@5A772
	jmp	@@67	;@5A775
@@29:	cmp	word ptr [bp-2], 0	;@5A778
	jg	@@30	;@5A77C
	jmp	@@66	;@5A77E
@@30:	mov	es, word ptr ds:[83A2h]	;@5A781
	mov	bx, word ptr es:[si+2]	;@5A785
	test	byte ptr [bx+9EAh], 20h	;@5A789
	jne	@@31	;@5A78E
	jmp	@@66	;@5A790
@@31:	mov	bx, word ptr [bp-4]	;@5A793
	sub	word ptr es:[bx+0Ah], 1	;@5A796
	sbb	word ptr es:[bx+0Ch], 0	;@5A79B
	mov	word ptr es:[si], 0Fh	;@5A7A0
	jmp	@@66	;@5A7A5
	push	di	;@5A7A8
	nop	;@5A7A9
	push	cs	;@5A7AA
	call	NARROW_FAR_POINTER_O130	;@5A7AB
	mov	di, ax	;@5A7AE
	mov	es, word ptr ds:[83A2h]	;@5A7B0
	cmp	word ptr es:[di], 32h	;@5A7B4
	jne	@@32	;@5A7B8
	push	word ptr es:[di+0Ah]	;@5A7BA
	call	far ptr PM_0C0BE	;@5A7BE
	or	ax, ax	;@5A7C3
	je	@@32	;@5A7C5
	mov	es, word ptr ds:[83A2h]	;@5A7C7
	mov	di, word ptr es:[di+0Ah]	;@5A7CB
	mov	ax, word ptr es:[si+8]	;@5A7CF
	mov	word ptr es:[di+8], ax	;@5A7D3
	mov	ax, word ptr es:[si+2]	;@5A7D7
	mov	word ptr es:[di+2], ax	;@5A7DB
	mov	ax, di	;@5A7DF
	jmp	@@67	;@5A7E1
@@32:	mov	es, word ptr ds:[83A2h]	;@5A7E4
	mov	word ptr es:[si+0Ah], di	;@5A7E8
	mov	ax, si	;@5A7EC
	jmp	@@67	;@5A7EE
	mov	es, word ptr ds:[83A2h]	;@5A7F1
	cmp	word ptr es:[di], 31h	;@5A7F5
	jne	@@33	;@5A7F9
	push	word ptr es:[di+0Ah]	;@5A7FB
	push	word ptr es:[si+8]	;@5A7FF
	call	far ptr PM_0C0E1	;@5A803
	jmp	@@67	;@5A808
@@33:	mov	ax, si	;@5A80B
	jmp	@@67	;@5A80D
	mov	es, word ptr ds:[83A2h]	;@5A810
	mov	ax, word ptr es:[si+8]	;@5A814
	mov	word ptr [bp-8], ax	;@5A818
	mov	bx, word ptr [bp-4]	;@5A81B
	cmp	word ptr es:[bx], 2	;@5A81E
	jne	@@34	;@5A822
	mov	ax, word ptr es:[bx+0Ah]	;@5A824
	or	ax, word ptr es:[bx+0Ch]	;@5A828
	jne	@@34	;@5A82C
	push	di	;@5A82E
	push	word ptr [bp-8]	;@5A82F
	call	far ptr PM_0C0E1	;@5A832
	jmp	@@67	;@5A837
@@34:	mov	es, word ptr ds:[83A2h]	;@5A83A
	cmp	word ptr es:[di], 32h	;@5A83E
	jne	@@37	;@5A842
	mov	bx, word ptr [bp-4]	;@5A844
	cmp	word ptr es:[bx], 2	;@5A847
	jne	@@36	;@5A84B
	mov	bx, word ptr es:[di+0Ah]	;@5A84D
	cmp	word ptr es:[bx], 1	;@5A851
	je	@@35	;@5A855
	mov	bx, word ptr es:[di+0Ah]	;@5A857
	cmp	word ptr es:[bx], 5	;@5A85B
	je	@@35	;@5A85F
	jmp	@@66	;@5A861
@@35:	mov	es, word ptr ds:[83A2h]	;@5A864
	mov	ax, word ptr es:[di+0Ah]	;@5A868
	mov	word ptr [bp-6], ax	;@5A86C
	mov	bx, word ptr [bp-4]	;@5A86F
	mov	ax, word ptr es:[bx+0Ah]	;@5A872
	mov	bx, word ptr [bp-6]	;@5A876
	add	word ptr es:[bx+0Ch], ax	;@5A879
	mov	ax, di	;@5A87D
	jmp	@@67	;@5A87F
@@36:	push	di	;@5A882
	push	word ptr [bp-4]	;@5A883
	jmp	short @@38	;@5A886
@@37:	mov	es, word ptr ds:[83A2h]	;@5A888
	mov	bx, word ptr [bp-4]	;@5A88C
	cmp	word ptr es:[bx], 32h	;@5A88F
	jne	@@39	;@5A893
	push	word ptr [bp-4]	;@5A895
	push	di	;@5A898
@@38:	call	FOLD_ADDRESS_OFFSET	;@5A899
@@39:	mov	es, word ptr ds:[83A2h]	;@5A89C
	cmp	word ptr es:[di], 2	;@5A8A0
	je	@@40	;@5A8A4
	cmp	word ptr es:[di], 32h	;@5A8A6
	jne	@@41	;@5A8AA
@@40:	mov	ax, word ptr [bp-4]	;@5A8AC
	mov	word ptr [bp-6], ax	;@5A8AF
	mov	word ptr [bp-4], di	;@5A8B2
	mov	di, word ptr [bp-6]	;@5A8B5
@@41:	mov	es, word ptr ds:[83A2h]	;@5A8B8
	mov	ax, word ptr [bp-4]	;@5A8BC
	mov	word ptr es:[si+0Ch], ax	;@5A8BF
	mov	word ptr es:[si+0Ah], di	;@5A8C3
	mov	ax, word ptr es:[di]	;@5A8C7
	cmp	ax, word ptr es:[si]	;@5A8CA
	jne	@@42	;@5A8CD
	push	si	;@5A8CF
	push	di	;@5A8D0
	push	word ptr [bp-4]	;@5A8D1
	call	BCC_EXPR_6CC3	;@5A8D4
	jmp	@@67	;@5A8D7
@@42:	mov	es, word ptr ds:[83A2h]	;@5A8DA
	mov	bx, word ptr [bp-4]	;@5A8DE
	mov	ax, word ptr es:[bx]	;@5A8E1
	cmp	ax, word ptr es:[si]	;@5A8E4
	jne	@@43	;@5A8E7
	push	si	;@5A8E9
	push	word ptr [bp-4]	;@5A8EA
	push	di	;@5A8ED
	call	BCC_EXPR_6CC3	;@5A8EE
	jmp	@@67	;@5A8F1
@@43:	mov	es, word ptr ds:[83A2h]	;@5A8F4
	mov	bx, word ptr [bp-4]	;@5A8F8
	cmp	word ptr es:[bx], 2	;@5A8FB
	je	@@44	;@5A8FF
	jmp	@@66	;@5A901
@@44:	mov	ax, word ptr es:[bx+0Ah]	;@5A904
	or	ax, word ptr es:[bx+0Ch]	;@5A908
	je	@@45	;@5A90C
	jmp	@@66	;@5A90E
@@45:	mov	ax, word ptr es:[di+2]	;@5A911
	cmp	ax, word ptr es:[si+2]	;@5A915
	je	@@46	;@5A919
	push	di	;@5A91B
	push	word ptr es:[si+8]	;@5A91C
	call	far ptr PM_0C0E1	;@5A920
	mov	di, ax	;@5A925
@@46:	mov	ax, di	;@5A927
	jmp	@@67	;@5A929
	mov	es, word ptr ds:[83A2h]	;@5A92C
	mov	ax, word ptr es:[di]	;@5A930
	cmp	ax, word ptr es:[si]	;@5A933
	jne	@@47	;@5A936
	push	si	;@5A938
	push	di	;@5A939
	push	word ptr [bp-4]	;@5A93A
	call	BCC_EXPR_6CC3	;@5A93D
	jmp	@@67	;@5A940
@@47:	mov	es, word ptr ds:[83A2h]	;@5A943
	mov	bx, word ptr [bp-4]	;@5A947
	mov	ax, word ptr es:[bx]	;@5A94A
	cmp	ax, word ptr es:[si]	;@5A94D
	je	@@48	;@5A950
	jmp	@@66	;@5A952
@@48:	push	si	;@5A955
	push	word ptr [bp-4]	;@5A956
	push	di	;@5A959
	call	BCC_EXPR_6CC3	;@5A95A
	jmp	@@67	;@5A95D
	mov	es, word ptr ds:[83A2h]	;@5A960
	mov	ax, word ptr es:[di]	;@5A964
	cmp	ax, word ptr es:[si]	;@5A967
	jne	@@49	;@5A96A
	push	si	;@5A96C
	push	di	;@5A96D
	push	word ptr [bp-4]	;@5A96E
	call	BCC_EXPR_6CC3	;@5A971
	jmp	@@67	;@5A974
@@49:	mov	es, word ptr ds:[83A2h]	;@5A977
	mov	bx, word ptr [bp-4]	;@5A97B
	mov	ax, word ptr es:[bx]	;@5A97E
	cmp	ax, word ptr es:[si]	;@5A981
	jne	@@50	;@5A984
	push	si	;@5A986
	push	word ptr [bp-4]	;@5A987
	push	di	;@5A98A
	call	BCC_EXPR_6CC3	;@5A98B
	jmp	@@67	;@5A98E
@@50:	mov	es, word ptr ds:[83A2h]	;@5A991
	mov	bx, word ptr [bp-4]	;@5A995
	cmp	word ptr es:[bx], 2	;@5A998
	je	@@51	;@5A99C
	jmp	@@66	;@5A99E
@@51:	mov	ax, word ptr es:[bx+0Ah]	;@5A9A1
	or	ax, word ptr es:[bx+0Ch]	;@5A9A5
	je	@@52	;@5A9A9
	jmp	@@66	;@5A9AB
@@52:	mov	ax, di	;@5A9AE
	jmp	@@67	;@5A9B0
	mov	es, word ptr ds:[83A2h]	;@5A9B3
	mov	bx, word ptr [bp-4]	;@5A9B7
	cmp	word ptr es:[bx], 2	;@5A9BA
	je	@@53	;@5A9BE
	jmp	@@66	;@5A9C0
@@53:	mov	ax, word ptr es:[bx+0Ah]	;@5A9C3
	or	ax, word ptr es:[bx+0Ch]	;@5A9C7
	je	@@54	;@5A9CB
	jmp	@@66	;@5A9CD
@@54:	mov	ax, word ptr es:[si+2]	;@5A9D0
	mov	word ptr es:[di+2], ax	;@5A9D4
	mov	ax, word ptr es:[si+8]	;@5A9D8
	mov	word ptr es:[di+8], ax	;@5A9DC
	mov	ax, di	;@5A9E0
	jmp	@@67	;@5A9E2
	mov	es, word ptr ds:[83A2h]	;@5A9E5
	mov	bx, word ptr [bp-4]	;@5A9E9
	cmp	word ptr es:[bx], 2	;@5A9EC
	je	@@55	;@5A9F0
	jmp	@@66	;@5A9F2
@@55:	mov	bx, word ptr [bp-4]	;@5A9F5
	mov	es, word ptr ds:[83A2h]	;@5A9F8
	mov	ax, word ptr es:[bx+0Ah]	;@5A9FC
	or	ax, word ptr es:[bx+0Ch]	;@5AA00
	jne	@@56	;@5AA04
	mov	ax, di	;@5AA06
	jmp	@@67	;@5AA08
@@56:	mov	es, word ptr ds:[83A2h]	;@5AA0B
	cmp	word ptr es:[di], 32h	;@5AA0F
	jne	@@58	;@5AA13
	mov	bx, word ptr es:[di+0Ah]	;@5AA15
	cmp	word ptr es:[bx], 1	;@5AA19
	je	@@57	;@5AA1D
	mov	bx, word ptr es:[di+0Ah]	;@5AA1F
	cmp	word ptr es:[bx], 5	;@5AA23
	jne	@@58	;@5AA27
@@57:	mov	es, word ptr ds:[83A2h]	;@5AA29
	mov	si, word ptr es:[di+0Ah]	;@5AA2D
	mov	bx, word ptr [bp-4]	;@5AA31
	mov	ax, word ptr es:[bx+0Ah]	;@5AA34
	sub	word ptr es:[si+0Ch], ax	;@5AA38
	mov	ax, di	;@5AA3C
	jmp	@@67	;@5AA3E
@@58:	mov	es, word ptr ds:[83A2h]	;@5AA41
	mov	bx, word ptr es:[si+2]	;@5AA45
	test	byte ptr [bx+9EAh], 20h	;@5AA49
	je	@@59	;@5AA4E
	jmp	@@66	;@5AA50
@@59:	mov	bx, word ptr [bp-4]	;@5AA53
	mov	es, word ptr ds:[83A2h]	;@5AA56
	mov	ax, word ptr es:[bx+0Ch]	;@5AA5A
	mov	dx, word ptr es:[bx+0Ah]	;@5AA5E
	neg	ax	;@5AA62
	neg	dx	;@5AA64
	sbb	ax, 0	;@5AA66
	mov	word ptr es:[bx+0Ch], ax	;@5AA69
	mov	word ptr es:[bx+0Ah], dx	;@5AA6D
	mov	word ptr es:[si], 8	;@5AA71
	cmp	word ptr es:[di], 8	;@5AA76
	je	@@60	;@5AA7A
	jmp	@@66	;@5AA7C
@@60:	push	si	;@5AA7F
	push	di	;@5AA80
	push	word ptr [bp-4]	;@5AA81
	call	BCC_EXPR_6CC3	;@5AA84
	jmp	@@67	;@5AA87
	mov	es, word ptr ds:[83A2h]	;@5AA8A
	cmp	word ptr es:[di], 2	;@5AA8E
	jne	@@62	;@5AA92
	mov	ax, word ptr es:[di+0Ah]	;@5AA94
	or	ax, word ptr es:[di+0Ch]	;@5AA98
	je	@@61	;@5AA9C
	mov	bx, word ptr [bp-4]	;@5AA9E
	mov	ax, word ptr es:[bx+0Ah]	;@5AAA1
	jmp	@@67	;@5AAA5
@@61:	mov	bx, word ptr [bp-4]	;@5AAA8
	mov	es, word ptr ds:[83A2h]	;@5AAAB
	mov	ax, word ptr es:[bx+0Ch]	;@5AAAF
	jmp	@@67	;@5AAB3
@@62:	mov	ax, si	;@5AAB6
	jmp	@@67	;@5AAB8
	mov	es, word ptr ds:[83A2h]	;@5AABB
	mov	bx, word ptr es:[si+0Ah]	;@5AABF
	mov	bx, word ptr es:[bx]	;@5AAC3
	sub	bx, 1Dh	;@5AAC6
	cmp	bx, 5	;@5AAC9
	jbe	@@63	;@5AACC
	jmp	@@66	;@5AACE
@@63:	shl	bx, 1	;@5AAD1
	jmp	word ptr cs:[bx+9C4h]	;@5AAD3
	mov	es, word ptr ds:[83A2h]	;@5AAD8
	mov	si, word ptr es:[si+0Ah]	;@5AADC
	push	word ptr es:[si]	;@5AAE0
	call	far ptr PM_0C2E5	;@5AAE3
	mov	es, word ptr ds:[83A2h]	;@5AAE8
	mov	word ptr es:[si], ax	;@5AAEC
	mov	ax, si	;@5AAEF
	jmp	@@67	;@5AAF1
	mov	es, word ptr ds:[83A2h]	;@5AAF4
	cmp	word ptr es:[di+2], 0Fh	;@5AAF8
	je	@@64	;@5AAFD
	jmp	@@66	;@5AAFF
@@64:	mov	ax, 6	;@5AB02
	push	ax	;@5AB05
	call	dword ptr ds:[8324h]	;@5AB06
	mov	word ptr [bp-0Ah], ax	;@5AB0A
	push	di	;@5AB0D
	push	word ptr [bp-0Ah]	;@5AB0E
	call	far ptr PM_0C0E1	;@5AB11
	mov	es, word ptr ds:[83A2h]	;@5AB16
	mov	word ptr es:[si+0Ah], ax	;@5AB1A
	push	word ptr [bp-4]	;@5AB1E
	push	word ptr [bp-0Ah]	;@5AB21
	call	far ptr PM_0C0E1	;@5AB24
	mov	es, word ptr ds:[83A2h]	;@5AB29
	mov	word ptr es:[si+0Ch], ax	;@5AB2D
	mov	ax, word ptr [bp-0Ah]	;@5AB31
	mov	word ptr es:[si+8], ax	;@5AB34
	mov	word ptr es:[si+2], 6	;@5AB38
	jmp	short @@66	;@5AB3E
	mov	es, word ptr ds:[83A2h]	;@5AB40
	mov	bx, word ptr [bp-4]	;@5AB44
	cmp	word ptr es:[bx], 2	;@5AB47
	jne	@@65	;@5AB4B
	mov	ax, word ptr es:[bx+0Ah]	;@5AB4D
	or	ax, word ptr es:[bx+0Ch]	;@5AB51
	jne	@@65	;@5AB55
	push	di	;@5AB57
	call	far ptr PM_MANGLE_PLAIN_NAME	;@5AB58
	mov	di, ax	;@5AB5D
	mov	es, word ptr ds:[83A2h]	;@5AB5F
	mov	word ptr es:[si+0Ah], ax	;@5AB63
	mov	ax, word ptr es:[di+2]	;@5AB67
	mov	bx, word ptr [bp-4]	;@5AB6B
	mov	word ptr es:[bx+2], ax	;@5AB6E
	jmp	short @@66	;@5AB72
@@65:	mov	es, word ptr ds:[83A2h]	;@5AB74
	cmp	word ptr es:[di], 2	;@5AB78
	jne	@@66	;@5AB7C
	mov	ax, word ptr es:[di+0Ah]	;@5AB7E
	or	ax, word ptr es:[di+0Ch]	;@5AB82
	jne	@@66	;@5AB86
	push	word ptr [bp-4]	;@5AB88
	call	far ptr PM_MANGLE_PLAIN_NAME	;@5AB8B
	mov	word ptr [bp-4], ax	;@5AB90
	mov	es, word ptr ds:[83A2h]	;@5AB93
	mov	word ptr es:[si+0Ch], ax	;@5AB97
	mov	bx, word ptr [bp-4]	;@5AB9B
	mov	ax, word ptr es:[bx+2]	;@5AB9E
	mov	word ptr es:[di+2], ax	;@5ABA2
@@66:	push	si	;@5ABA6
	nop	;@5ABA7
	push	cs	;@5ABA8
	call	FOLD_CONSTANT_NODE_O130	;@5ABA9
@@67:	pop	di	;@5ABAC
	pop	si	;@5ABAD
	mov	sp, bp	;@5ABAE
	pop	bp	;@5ABB0
	retf	2	;@5ABB1
	db	0E8h, 8, 0E8h, 8, 0E8h, 8, 0E8h, 8, 0E8h, 8, 0E8h, 8	;@5ABB4
	db	20h, 6, 0F5h, 7, 0C6h, 3, 0ACh, 4, 2Ch, 5, 0B6h, 9, 0B6h, 9, 3Ch	;@5ABC0
	db	7, 70h, 7, 70h, 7, 0B6h, 9, 0B6h, 9, 0B6h, 9, 0B6h, 9, 0B6h, 9
	db	0B6h, 9, 0B6h, 9, 0B6h, 9, 0B6h, 9, 0B6h, 9, 0B6h, 9, 50h, 9, 50h
	db	9, 4, 9, 4, 9, 4, 9, 4, 9, 0B6h, 9, 0B6h, 9, 9Ah, 8, 0B6h, 9, 0B6h
	db	9, 0B6h, 9, 0B6h, 9, 0B6h, 9, 0B6h, 9, 0C3h, 7, 0B6h, 9, 0B6h
	db	9, 0B6h, 9, 0CBh, 8, 0B8h, 5, 1, 6
FOLD_CONSTANT_NODE_O130:	push	bp	;@5AC16
	mov	bp, sp	;@5AC17
	sub	sp, 20h	;@5AC19
	push	si	;@5AC1C
	push	di	;@5AC1D
	mov	si, word ptr [bp+6]	;@5AC1E
	mov	es, word ptr ds:[83A2h]	;@5AC21
	mov	di, word ptr es:[si+0Ah]	;@5AC25
	mov	ax, word ptr es:[si+0Ch]	;@5AC29
	mov	word ptr [bp-2], ax	;@5AC2D
	cmp	word ptr es:[di], 3	;@5AC30
	je	@@1	;@5AC34
	jmp	@@26	;@5AC36
@@1:	cmp	word ptr [bp-2], 0	;@5AC39
	je	@@2	;@5AC3D
	mov	bx, word ptr [bp-2]	;@5AC3F
	cmp	word ptr es:[bx], 3	;@5AC42
	je	@@2	;@5AC46
	jmp	@@26	;@5AC48
@@2:	push	ss	;@5AC4B
	lea	ax, [bp-16h]	;@5AC4C
	push	ax	;@5AC4F
	push	word ptr ds:[83A2h]	;@5AC50
	mov	ax, di	;@5AC54
	add	ax, 0Ah	;@5AC56
	push	ax	;@5AC59
	mov	ax, 0Ah	;@5AC5A
	push	ax	;@5AC5D
	call	far ptr PM_0AAA3	;@5AC5E
	cmp	word ptr [bp-2], 0	;@5AC63
	je	@@3	;@5AC67
	push	ss	;@5AC69
	lea	ax, [bp-20h]	;@5AC6A
	push	ax	;@5AC6D
	push	word ptr ds:[83A2h]	;@5AC6E
	mov	ax, word ptr [bp-2]	;@5AC72
	add	ax, 0Ah	;@5AC75
	push	ax	;@5AC78
	mov	ax, 0Ah	;@5AC79
	push	ax	;@5AC7C
	call	far ptr PM_0AAA3	;@5AC7D
@@3:	mov	es, word ptr ds:[83A2h]	;@5AC82
	mov	bx, word ptr es:[si]	;@5AC86
	cmp	bx, 1Eh	;@5AC89
	je	@@11	;@5AC8C
	jg	@@9	;@5AC8E
	cmp	bx, 0Ah	;@5AC90
	jne	@@4	;@5AC93
	jmp	@@22	;@5AC95
@@4:	jg	@@7	;@5AC98
	cmp	bx, 8	;@5AC9A
	jne	@@5	;@5AC9D
	jmp	@@20	;@5AC9F
@@5:	cmp	bx, 9	;@5ACA2
	jne	@@6	;@5ACA5
	jmp	@@21	;@5ACA7
@@6:	jmp	@@24	;@5ACAA
@@7:	cmp	bx, 0Bh	;@5ACAD
	jne	@@8	;@5ACB0
	jmp	@@23	;@5ACB2
@@8:	cmp	bx, 1Dh	;@5ACB5
	je	@@11	;@5ACB8
	jmp	@@24	;@5ACBA
@@9:	sub	bx, 1Fh	;@5ACBD
	cmp	bx, 0Fh	;@5ACC0
	jbe	@@10	;@5ACC3
	jmp	@@24	;@5ACC5
@@10:	shl	bx, 1	;@5ACC8
	jmp	word ptr cs:[bx+1187h]	;@5ACCA
@@11:	push	ss	;@5ACCF
	lea	ax, [bp-16h]	;@5ACD0
	push	ax	;@5ACD3
	push	ss	;@5ACD4
	lea	ax, [bp-20h]	;@5ACD5
	push	ax	;@5ACD8
	call	far ptr PM_05D96	;@5ACD9
	mov	word ptr [bp-8], ax	;@5ACDE
	mov	es, word ptr ds:[83A2h]	;@5ACE1
	mov	bx, word ptr es:[si]	;@5ACE5
	sub	bx, 1Dh	;@5ACE8
	cmp	bx, 5	;@5ACEB
	ja	@@19	;@5ACEE
	shl	bx, 1	;@5ACF0
	jmp	word ptr cs:[bx+117Bh]	;@5ACF2
	cmp	word ptr [bp-8], 0	;@5ACF7
	jne	@@12	;@5ACFB
	mov	ax, 1	;@5ACFD
	jmp	short @@18	;@5AD00
@@12:	jmp	short @@17	;@5AD02
	db	0EBh, 49h	;@5AD04
	cmp	word ptr [bp-8], 0	;@5AD06
	je	@@13	;@5AD0A
	mov	ax, 1	;@5AD0C
	jmp	short @@18	;@5AD0F
@@13:	jmp	short @@17	;@5AD11
	db	0EBh, 3Ah	;@5AD13
	cmp	word ptr [bp-8], 0	;@5AD15
	jle	@@14	;@5AD19
	mov	ax, 1	;@5AD1B
	jmp	short @@18	;@5AD1E
@@14:	jmp	short @@17	;@5AD20
	db	0EBh, 2Bh	;@5AD22
	cmp	word ptr [bp-8], 0	;@5AD24
	jge	@@15	;@5AD28
	mov	ax, 1	;@5AD2A
	jmp	short @@18	;@5AD2D
@@15:	jmp	short @@17	;@5AD2F
	db	0EBh, 1Ch	;@5AD31
	cmp	word ptr [bp-8], 0	;@5AD33
	jl	@@16	;@5AD37
	mov	ax, 1	;@5AD39
	jmp	short @@18	;@5AD3C
@@16:	jmp	short @@17	;@5AD3E
	db	0EBh, 0Dh	;@5AD40
	cmp	word ptr [bp-8], 0	;@5AD42
	jg	@@17	;@5AD46
	mov	ax, 1	;@5AD48
	jmp	short @@18	;@5AD4B
@@17:	xor	ax, ax	;@5AD4D
@@18:	mov	word ptr [bp-8], ax	;@5AD4F
@@19:	mov	ax, 5	;@5AD52
	push	ax	;@5AD55
	call	dword ptr ds:[8324h]	;@5AD56
	push	ax	;@5AD5A
	mov	ax, word ptr [bp-8]	;@5AD5B
	cwd	;@5AD5E
	push	dx	;@5AD5F
	push	ax	;@5AD60
	call	dword ptr ds:[82D0h]	;@5AD61
	mov	di, ax	;@5AD65
	jmp	@@85	;@5AD67
@@20:	push	ss	;@5AD6A
	lea	ax, [bp-16h]	;@5AD6B
	push	ax	;@5AD6E
	push	ss	;@5AD6F
	lea	ax, [bp-20h]	;@5AD70
	push	ax	;@5AD73
	call	far ptr PM_05EE1	;@5AD74
	jmp	short @@25	;@5AD79
@@21:	push	ss	;@5AD7B
	lea	ax, [bp-16h]	;@5AD7C
	push	ax	;@5AD7F
	push	ss	;@5AD80
	lea	ax, [bp-20h]	;@5AD81
	push	ax	;@5AD84
	call	far ptr PM_05EFB	;@5AD85
	jmp	short @@25	;@5AD8A
@@22:	push	ss	;@5AD8C
	lea	ax, [bp-16h]	;@5AD8D
	push	ax	;@5AD90
	push	ss	;@5AD91
	lea	ax, [bp-20h]	;@5AD92
	push	ax	;@5AD95
	call	far ptr PM_05F15	;@5AD96
	jmp	short @@25	;@5AD9B
@@23:	push	ss	;@5AD9D
	lea	ax, [bp-16h]	;@5AD9E
	push	ax	;@5ADA1
	push	ss	;@5ADA2
	lea	ax, [bp-20h]	;@5ADA3
	push	ax	;@5ADA6
	call	far ptr PM_06100	;@5ADA7
	jmp	short @@25	;@5ADAC
	xor	word ptr [bp-0Eh], 8000h	;@5ADAE
	jmp	short @@25	;@5ADB3
@@24:	mov	ax, si	;@5ADB5
	jmp	@@86	;@5ADB7
@@25:	push	word ptr ds:[83A2h]	;@5ADBA
	mov	ax, di	;@5ADBE
	add	ax, 0Ah	;@5ADC0
	push	ax	;@5ADC3
	push	ss	;@5ADC4
	lea	ax, [bp-16h]	;@5ADC5
	push	ax	;@5ADC8
	mov	ax, 0Ah	;@5ADC9
	push	ax	;@5ADCC
	call	far ptr PM_0AAA3	;@5ADCD
	jmp	@@85	;@5ADD2
@@26:	mov	es, word ptr ds:[83A2h]	;@5ADD5
	cmp	word ptr es:[di], 2	;@5ADD9
	jne	@@27	;@5ADDD
	cmp	word ptr [bp-2], 0	;@5ADDF
	je	@@28	;@5ADE3
	mov	bx, word ptr [bp-2]	;@5ADE5
	cmp	word ptr es:[bx], 2	;@5ADE8
	je	@@28	;@5ADEC
@@27:	mov	ax, si	;@5ADEE
	jmp	@@86	;@5ADF0
@@28:	mov	es, word ptr ds:[83A2h]	;@5ADF3
	mov	ax, word ptr es:[di+0Ch]	;@5ADF7
	mov	dx, word ptr es:[di+0Ah]	;@5ADFB
	mov	word ptr [bp-4], ax	;@5ADFF
	mov	word ptr [bp-6], dx	;@5AE02
	cmp	word ptr [bp-2], 0	;@5AE05
	je	@@29	;@5AE09
	mov	bx, word ptr [bp-2]	;@5AE0B
	mov	ax, word ptr es:[bx+0Ch]	;@5AE0E
	mov	dx, word ptr es:[bx+0Ah]	;@5AE12
	mov	word ptr [bp-0Ah], ax	;@5AE16
	mov	word ptr [bp-0Ch], dx	;@5AE19
@@29:	mov	es, word ptr ds:[83A2h]	;@5AE1C
	mov	bx, word ptr es:[si]	;@5AE20
	sub	bx, 8	;@5AE23
	cmp	bx, 28h	;@5AE26
	jbe	@@30	;@5AE29
	jmp	@@83	;@5AE2B
@@30:	shl	bx, 1	;@5AE2E
	jmp	word ptr cs:[bx+1129h]	;@5AE30
	mov	ax, word ptr [bp-0Ah]	;@5AE35
	mov	dx, word ptr [bp-0Ch]	;@5AE38
	add	word ptr [bp-6], dx	;@5AE3B
	adc	word ptr [bp-4], ax	;@5AE3E
	jo	@@31	;@5AE41
	jmp	@@84	;@5AE43
@@31:	mov	es, word ptr ds:[83A2h]	;@5AE46
	mov	bx, word ptr es:[si+2]	;@5AE4A
	mov	al, byte ptr [bx+9EAh]	;@5AE4E
	mov	ah, 0	;@5AE52
	test	ax, 20h	;@5AE54
	je	@@32	;@5AE57
	jmp	@@84	;@5AE59
@@32:	call	REPORT_CONSTANT_TOO_LARGE	;@5AE5C
	mov	word ptr [bp-4], 0	;@5AE5F
	mov	word ptr [bp-6], 1	;@5AE64
	jmp	@@84	;@5AE69
	mov	es, word ptr ds:[83A2h]	;@5AE6C
	cmp	word ptr es:[di+2], 0Eh	;@5AE70
	jne	@@33	;@5AE75
	mov	ax, word ptr [bp-6]	;@5AE77
	xor	dx, dx	;@5AE7A
	add	dx, word ptr [bp-0Ch]	;@5AE7C
	adc	ax, word ptr [bp-0Ah]	;@5AE7F
	mov	word ptr [bp-4], ax	;@5AE82
	mov	word ptr [bp-6], dx	;@5AE85
	jmp	@@84	;@5AE88
@@33:	mov	ax, word ptr [bp-0Ch]	;@5AE8B
	xor	dx, dx	;@5AE8E
	add	dx, word ptr [bp-6]	;@5AE90
	adc	ax, word ptr [bp-4]	;@5AE93
	mov	word ptr [bp-4], ax	;@5AE96
	mov	word ptr [bp-6], dx	;@5AE99
	jmp	@@84	;@5AE9C
	mov	ax, word ptr [bp-0Ah]	;@5AE9F
	mov	dx, word ptr [bp-0Ch]	;@5AEA2
	sub	word ptr [bp-6], dx	;@5AEA5
	sbb	word ptr [bp-4], ax	;@5AEA8
	jo	@@34	;@5AEAB
	jmp	@@84	;@5AEAD
@@34:	mov	es, word ptr ds:[83A2h]	;@5AEB0
	mov	bx, word ptr es:[si+2]	;@5AEB4
	mov	al, byte ptr [bx+9EAh]	;@5AEB8
	mov	ah, 0	;@5AEBC
	test	ax, 20h	;@5AEBE
	je	@@35	;@5AEC1
	jmp	@@84	;@5AEC3
@@35:	call	REPORT_CONSTANT_TOO_LARGE	;@5AEC6
	mov	word ptr [bp-4], 0	;@5AEC9
	mov	word ptr [bp-6], 1	;@5AECE
	jmp	@@84	;@5AED3
	mov	es, word ptr ds:[83A2h]	;@5AED6
	mov	bx, word ptr es:[si+2]	;@5AEDA
	mov	al, byte ptr [bx+9EAh]	;@5AEDE
	mov	ah, 0	;@5AEE2
	test	ax, 20h	;@5AEE4
	jne	@@37	;@5AEE7
	push	word ptr [bp-4]	;@5AEE9
	push	word ptr [bp-6]	;@5AEEC
	push	word ptr [bp-0Ah]	;@5AEEF
	push	word ptr [bp-0Ch]	;@5AEF2
	call	far ptr PM_0C0D0_438	;@5AEF5
	mov	word ptr [bp-4], dx	;@5AEFA
	mov	word ptr [bp-6], ax	;@5AEFD
	jo	@@36	;@5AF00
	jmp	@@84	;@5AF02
@@36:	call	REPORT_CONSTANT_TOO_LARGE	;@5AF05
	mov	word ptr [bp-4], 0	;@5AF08
	mov	word ptr [bp-6], 1	;@5AF0D
	jmp	@@84	;@5AF12
@@37:	mov	cx, word ptr [bp-0Ah]	;@5AF15
	mov	bx, word ptr [bp-0Ch]	;@5AF18
	mov	dx, word ptr [bp-4]	;@5AF1B
	mov	ax, word ptr [bp-6]	;@5AF1E
	call	far ptr PM_003A9	;@5AF21
	mov	word ptr [bp-4], dx	;@5AF26
	mov	word ptr [bp-6], ax	;@5AF29
	jmp	@@84	;@5AF2C
	mov	ax, word ptr [bp-0Ch]	;@5AF2F
	or	ax, word ptr [bp-0Ah]	;@5AF32
	jne	@@38	;@5AF35
	mov	ax, 17Dh	;@5AF37
	push	ax	;@5AF3A
	call	far ptr PM_0067F	;@5AF3B
	inc	sp	;@5AF40
	inc	sp	;@5AF41
	jmp	@@84	;@5AF42
@@38:	mov	es, word ptr ds:[83A2h]	;@5AF45
	mov	bx, word ptr es:[si+2]	;@5AF49
	test	byte ptr [bx+9EAh], 20h	;@5AF4D
	je	@@39	;@5AF52
	push	word ptr [bp-0Ah]	;@5AF54
	push	word ptr [bp-0Ch]	;@5AF57
	push	word ptr [bp-4]	;@5AF5A
	push	word ptr [bp-6]	;@5AF5D
	call	far ptr PM_002CD	;@5AF60
	mov	word ptr [bp-4], dx	;@5AF65
	mov	word ptr [bp-6], ax	;@5AF68
	jmp	@@84	;@5AF6B
@@39:	push	word ptr [bp-0Ah]	;@5AF6E
	push	word ptr [bp-0Ch]	;@5AF71
	push	word ptr [bp-4]	;@5AF74
	push	word ptr [bp-6]	;@5AF77
	call	far ptr PM_002C9	;@5AF7A
	mov	word ptr [bp-4], dx	;@5AF7F
	mov	word ptr [bp-6], ax	;@5AF82
	jmp	@@84	;@5AF85
	mov	ax, word ptr [bp-0Ch]	;@5AF88
	or	ax, word ptr [bp-0Ah]	;@5AF8B
	jne	@@40	;@5AF8E
	mov	ax, 17Dh	;@5AF90
	push	ax	;@5AF93
	call	far ptr PM_0067F	;@5AF94
	inc	sp	;@5AF99
	inc	sp	;@5AF9A
	jmp	@@84	;@5AF9B
@@40:	mov	es, word ptr ds:[83A2h]	;@5AF9E
	mov	bx, word ptr es:[si+2]	;@5AFA2
	test	byte ptr [bx+9EAh], 20h	;@5AFA6
	je	@@41	;@5AFAB
	push	word ptr [bp-0Ah]	;@5AFAD
	push	word ptr [bp-0Ch]	;@5AFB0
	push	word ptr [bp-4]	;@5AFB3
	push	word ptr [bp-6]	;@5AFB6
	call	far ptr PM_002D7	;@5AFB9
	mov	word ptr [bp-4], dx	;@5AFBE
	mov	word ptr [bp-6], ax	;@5AFC1
	jmp	@@84	;@5AFC4
@@41:	push	word ptr [bp-0Ah]	;@5AFC7
	push	word ptr [bp-0Ch]	;@5AFCA
	push	word ptr [bp-4]	;@5AFCD
	push	word ptr [bp-6]	;@5AFD0
	call	far ptr PM_002D2	;@5AFD3
	mov	word ptr [bp-4], dx	;@5AFD8
	mov	word ptr [bp-6], ax	;@5AFDB
	jmp	@@84	;@5AFDE
	mov	cl, byte ptr [bp-0Ch]	;@5AFE1
	mov	dx, word ptr [bp-4]	;@5AFE4
	mov	ax, word ptr [bp-6]	;@5AFE7
	call	far ptr PM_0036C	;@5AFEA
	mov	word ptr [bp-4], dx	;@5AFEF
	mov	word ptr [bp-6], ax	;@5AFF2
	jmp	@@84	;@5AFF5
	mov	es, word ptr ds:[83A2h]	;@5AFF8
	mov	bx, word ptr es:[si+2]	;@5AFFC
	test	byte ptr [bx+9EAh], 20h	;@5B000
	je	@@42	;@5B005
	mov	dx, word ptr [bp-4]	;@5B007
	mov	ax, word ptr [bp-6]	;@5B00A
	mov	cl, byte ptr [bp-0Ch]	;@5B00D
	call	far ptr PM_003E3	;@5B010
	mov	word ptr [bp-4], dx	;@5B015
	mov	word ptr [bp-6], ax	;@5B018
	jmp	@@84	;@5B01B
@@42:	mov	cl, byte ptr [bp-0Ch]	;@5B01E
	mov	dx, word ptr [bp-4]	;@5B021
	mov	ax, word ptr [bp-6]	;@5B024
	call	far ptr PM_0038B	;@5B027
	mov	word ptr [bp-4], dx	;@5B02C
	mov	word ptr [bp-6], ax	;@5B02F
	jmp	@@84	;@5B032
	mov	ax, word ptr [bp-0Ah]	;@5B035
	mov	dx, word ptr [bp-0Ch]	;@5B038
	and	word ptr [bp-6], dx	;@5B03B
	and	word ptr [bp-4], ax	;@5B03E
	jmp	@@84	;@5B041
	mov	ax, word ptr [bp-0Ah]	;@5B044
	mov	dx, word ptr [bp-0Ch]	;@5B047
	or	word ptr [bp-6], dx	;@5B04A
	or	word ptr [bp-4], ax	;@5B04D
	jmp	@@84	;@5B050
	mov	ax, word ptr [bp-0Ah]	;@5B053
	mov	dx, word ptr [bp-0Ch]	;@5B056
	xor	word ptr [bp-6], dx	;@5B059
	xor	word ptr [bp-4], ax	;@5B05C
	jmp	@@84	;@5B05F
	mov	ax, word ptr [bp-6]	;@5B062
	neg	ax	;@5B065
	sbb	ax, ax	;@5B067
	inc	ax	;@5B069
	cwd	;@5B06A
	mov	word ptr [bp-4], dx	;@5B06B
	mov	word ptr [bp-6], ax	;@5B06E
	jmp	@@84	;@5B071
	mov	ax, word ptr [bp-4]	;@5B074
	mov	dx, word ptr [bp-6]	;@5B077
	neg	ax	;@5B07A
	neg	dx	;@5B07C
	sbb	ax, 0	;@5B07E
	mov	word ptr [bp-4], ax	;@5B081
	mov	word ptr [bp-6], dx	;@5B084
	jmp	@@84	;@5B087
	mov	ax, word ptr [bp-4]	;@5B08A
	mov	dx, word ptr [bp-6]	;@5B08D
	not	dx	;@5B090
	not	ax	;@5B092
	mov	word ptr [bp-4], ax	;@5B094
	mov	word ptr [bp-6], dx	;@5B097
	jmp	@@84	;@5B09A
	mov	ax, word ptr [bp-4]	;@5B09D
	mov	dx, word ptr [bp-6]	;@5B0A0
	cmp	ax, word ptr [bp-0Ah]	;@5B0A3
	jne	@@43	;@5B0A6
	cmp	dx, word ptr [bp-0Ch]	;@5B0A8
	jne	@@43	;@5B0AB
	mov	ax, 1	;@5B0AD
	jmp	short @@44	;@5B0B0
@@43:	xor	ax, ax	;@5B0B2
@@44:	cwd	;@5B0B4
	mov	word ptr [bp-4], dx	;@5B0B5
	mov	word ptr [bp-6], ax	;@5B0B8
	jmp	@@84	;@5B0BB
	mov	ax, word ptr [bp-4]	;@5B0BE
	mov	dx, word ptr [bp-6]	;@5B0C1
	cmp	ax, word ptr [bp-0Ah]	;@5B0C4
	jne	@@45	;@5B0C7
	cmp	dx, word ptr [bp-0Ch]	;@5B0C9
	je	@@46	;@5B0CC
@@45:	mov	ax, 1	;@5B0CE
	jmp	short @@47	;@5B0D1
@@46:	xor	ax, ax	;@5B0D3
@@47:	cwd	;@5B0D5
	mov	word ptr [bp-4], dx	;@5B0D6
	mov	word ptr [bp-6], ax	;@5B0D9
	jmp	@@84	;@5B0DC
	mov	es, word ptr ds:[83A2h]	;@5B0DF
	mov	bx, word ptr es:[di+2]	;@5B0E3
	test	byte ptr [bx+9EAh], 20h	;@5B0E7
	je	@@51	;@5B0EC
	mov	ax, word ptr [bp-4]	;@5B0EE
	mov	dx, word ptr [bp-6]	;@5B0F1
	cmp	ax, word ptr [bp-0Ah]	;@5B0F4
	ja	@@49	;@5B0F7
	jb	@@48	;@5B0F9
	cmp	dx, word ptr [bp-0Ch]	;@5B0FB
	jae	@@49	;@5B0FE
@@48:	mov	ax, 1	;@5B100
	jmp	short @@50	;@5B103
@@49:	xor	ax, ax	;@5B105
@@50:	cwd	;@5B107
	mov	word ptr [bp-4], dx	;@5B108
	mov	word ptr [bp-6], ax	;@5B10B
	jmp	@@84	;@5B10E
@@51:	mov	ax, word ptr [bp-4]	;@5B111
	mov	dx, word ptr [bp-6]	;@5B114
	cmp	ax, word ptr [bp-0Ah]	;@5B117
	jg	@@53	;@5B11A
	jl	@@52	;@5B11C
	cmp	dx, word ptr [bp-0Ch]	;@5B11E
	jae	@@53	;@5B121
@@52:	mov	ax, 1	;@5B123
	jmp	short @@54	;@5B126
@@53:	xor	ax, ax	;@5B128
@@54:	cwd	;@5B12A
	mov	word ptr [bp-4], dx	;@5B12B
	mov	word ptr [bp-6], ax	;@5B12E
	jmp	@@84	;@5B131
	mov	es, word ptr ds:[83A2h]	;@5B134
	mov	bx, word ptr es:[di+2]	;@5B138
	test	byte ptr [bx+9EAh], 20h	;@5B13C
	je	@@58	;@5B141
	mov	ax, word ptr [bp-4]	;@5B143
	mov	dx, word ptr [bp-6]	;@5B146
	cmp	ax, word ptr [bp-0Ah]	;@5B149
	jb	@@56	;@5B14C
	ja	@@55	;@5B14E
	cmp	dx, word ptr [bp-0Ch]	;@5B150
	jbe	@@56	;@5B153
@@55:	mov	ax, 1	;@5B155
	jmp	short @@57	;@5B158
@@56:	xor	ax, ax	;@5B15A
@@57:	cwd	;@5B15C
	mov	word ptr [bp-4], dx	;@5B15D
	mov	word ptr [bp-6], ax	;@5B160
	jmp	@@84	;@5B163
@@58:	mov	ax, word ptr [bp-4]	;@5B166
	mov	dx, word ptr [bp-6]	;@5B169
	cmp	ax, word ptr [bp-0Ah]	;@5B16C
	jl	@@60	;@5B16F
	jg	@@59	;@5B171
	cmp	dx, word ptr [bp-0Ch]	;@5B173
	jbe	@@60	;@5B176
@@59:	mov	ax, 1	;@5B178
	jmp	short @@61	;@5B17B
@@60:	xor	ax, ax	;@5B17D
@@61:	cwd	;@5B17F
	mov	word ptr [bp-4], dx	;@5B180
	mov	word ptr [bp-6], ax	;@5B183
	jmp	@@84	;@5B186
	mov	es, word ptr ds:[83A2h]	;@5B189
	mov	bx, word ptr es:[di+2]	;@5B18D
	test	byte ptr [bx+9EAh], 20h	;@5B191
	je	@@65	;@5B196
	mov	ax, word ptr [bp-4]	;@5B198
	mov	dx, word ptr [bp-6]	;@5B19B
	cmp	ax, word ptr [bp-0Ah]	;@5B19E
	ja	@@63	;@5B1A1
	jne	@@62	;@5B1A3
	cmp	dx, word ptr [bp-0Ch]	;@5B1A5
	ja	@@63	;@5B1A8
@@62:	mov	ax, 1	;@5B1AA
	jmp	short @@64	;@5B1AD
@@63:	xor	ax, ax	;@5B1AF
@@64:	cwd	;@5B1B1
	mov	word ptr [bp-4], dx	;@5B1B2
	mov	word ptr [bp-6], ax	;@5B1B5
	jmp	@@84	;@5B1B8
@@65:	mov	ax, word ptr [bp-4]	;@5B1BB
	mov	dx, word ptr [bp-6]	;@5B1BE
	cmp	ax, word ptr [bp-0Ah]	;@5B1C1
	jg	@@67	;@5B1C4
	jne	@@66	;@5B1C6
	cmp	dx, word ptr [bp-0Ch]	;@5B1C8
	ja	@@67	;@5B1CB
@@66:	mov	ax, 1	;@5B1CD
	jmp	short @@68	;@5B1D0
@@67:	xor	ax, ax	;@5B1D2
@@68:	cwd	;@5B1D4
	mov	word ptr [bp-4], dx	;@5B1D5
	mov	word ptr [bp-6], ax	;@5B1D8
	jmp	@@84	;@5B1DB
	mov	es, word ptr ds:[83A2h]	;@5B1DE
	mov	bx, word ptr es:[di+2]	;@5B1E2
	test	byte ptr [bx+9EAh], 20h	;@5B1E6
	je	@@72	;@5B1EB
	mov	ax, word ptr [bp-4]	;@5B1ED
	mov	dx, word ptr [bp-6]	;@5B1F0
	cmp	ax, word ptr [bp-0Ah]	;@5B1F3
	jb	@@70	;@5B1F6
	jne	@@69	;@5B1F8
	cmp	dx, word ptr [bp-0Ch]	;@5B1FA
	jb	@@70	;@5B1FD
@@69:	mov	ax, 1	;@5B1FF
	jmp	short @@71	;@5B202
@@70:	xor	ax, ax	;@5B204
@@71:	cwd	;@5B206
	mov	word ptr [bp-4], dx	;@5B207
	mov	word ptr [bp-6], ax	;@5B20A
	jmp	@@84	;@5B20D
@@72:	mov	ax, word ptr [bp-4]	;@5B210
	mov	dx, word ptr [bp-6]	;@5B213
	cmp	ax, word ptr [bp-0Ah]	;@5B216
	jl	@@74	;@5B219
	jne	@@73	;@5B21B
	cmp	dx, word ptr [bp-0Ch]	;@5B21D
	jb	@@74	;@5B220
@@73:	mov	ax, 1	;@5B222
	jmp	short @@75	;@5B225
@@74:	xor	ax, ax	;@5B227
@@75:	cwd	;@5B229
	mov	word ptr [bp-4], dx	;@5B22A
	mov	word ptr [bp-6], ax	;@5B22D
	jmp	@@84	;@5B230
	cmp	word ptr [bp-6], 0	;@5B233
	je	@@76	;@5B237
	cmp	word ptr [bp-0Ch], 0	;@5B239
	je	@@76	;@5B23D
	mov	ax, 1	;@5B23F
	jmp	short @@77	;@5B242
@@76:	xor	ax, ax	;@5B244
@@77:	cwd	;@5B246
	mov	word ptr [bp-4], dx	;@5B247
	mov	word ptr [bp-6], ax	;@5B24A
	jmp	@@84	;@5B24D
	cmp	word ptr [bp-6], 0	;@5B250
	jne	@@78	;@5B254
	cmp	word ptr [bp-0Ch], 0	;@5B256
	je	@@79	;@5B25A
@@78:	mov	ax, 1	;@5B25C
	jmp	short @@80	;@5B25F
@@79:	xor	ax, ax	;@5B261
@@80:	cwd	;@5B263
	mov	word ptr [bp-4], dx	;@5B264
	mov	word ptr [bp-6], ax	;@5B267
	jmp	short @@84	;@5B26A
	mov	es, word ptr ds:[83A2h]	;@5B26C
	cmp	word ptr es:[si+2], 0Dh	;@5B270
	jne	@@81	;@5B275
	mov	ax, word ptr [bp-6]	;@5B277
	sub	ax, word ptr [bp-0Ch]	;@5B27A
	cwd	;@5B27D
	mov	word ptr [bp-4], dx	;@5B27E
	mov	word ptr [bp-6], ax	;@5B281
	jmp	short @@84	;@5B284
@@81:	mov	es, word ptr ds:[83A2h]	;@5B286
	cmp	word ptr es:[si+2], 10h	;@5B28A
	jne	@@82	;@5B28F
	mov	ax, word ptr [bp-4]	;@5B291
	mov	cl, 0Ch	;@5B294
	shl	ax, cl	;@5B296
	add	ax, word ptr [bp-6]	;@5B298
	mov	word ptr [bp-4], 0	;@5B29B
	mov	word ptr [bp-6], ax	;@5B2A0
	mov	ax, word ptr [bp-0Ah]	;@5B2A3
	shl	ax, cl	;@5B2A6
	add	ax, word ptr [bp-0Ch]	;@5B2A8
	mov	word ptr [bp-0Ah], 0	;@5B2AB
	mov	word ptr [bp-0Ch], ax	;@5B2B0
	mov	ax, word ptr [bp-0Ah]	;@5B2B3
	mov	dx, word ptr [bp-0Ch]	;@5B2B6
	sub	word ptr [bp-6], dx	;@5B2B9
	sbb	word ptr [bp-4], ax	;@5B2BC
	jmp	short @@84	;@5B2BF
@@82:	mov	ax, word ptr [bp-6]	;@5B2C1
	and	ax, 0FFFFh	;@5B2C4
	xor	dx, dx	;@5B2C7
	mov	bx, word ptr [bp-0Ch]	;@5B2C9
	db	81h, 0E3h, 0FFh, 0FFh	; and bx, 0FFFFh	;@5B2CC
	db	2Bh, 0C3h	; sub ax, bx	;@5B2D0
	sbb	dx, 0	;@5B2D2
	mov	word ptr [bp-4], dx	;@5B2D5
	mov	word ptr [bp-6], ax	;@5B2D8
	jmp	short @@84	;@5B2DB
@@83:	mov	ax, si	;@5B2DD
	jmp	short @@86	;@5B2DF
@@84:	mov	es, word ptr ds:[83A2h]	;@5B2E1
	mov	ax, word ptr es:[si+2]	;@5B2E5
	mov	word ptr es:[di+2], ax	;@5B2E9
	mov	ax, word ptr es:[si+8]	;@5B2ED
	mov	word ptr es:[di+8], ax	;@5B2F1
	push	word ptr [bp-4]	;@5B2F5
	push	word ptr [bp-6]	;@5B2F8
	push	word ptr es:[di+2]	;@5B2FB
	call	dword ptr ds:[830Ch]	;@5B2FF
	mov	es, word ptr ds:[83A2h]	;@5B303
	mov	word ptr es:[di+0Ch], dx	;@5B307
	mov	word ptr es:[di+0Ah], ax	;@5B30B
@@85:	mov	ax, di	;@5B30F
@@86:	pop	di	;@5B311
	pop	si	;@5B312
	mov	sp, bp	;@5B313
	pop	bp	;@5B315
	retf	2	;@5B316
	db	45h, 0Ch, 0AFh, 0Ch, 0E6h, 0Ch, 3Fh, 0Dh, 98h, 0Dh, 0F1h, 0Dh	;@5B319
	db	8, 0Eh, 45h, 0Eh, 54h, 0Eh, 63h, 0Eh, 0EDh, 10h, 0EDh, 10h, 0EDh
	db	10h, 0EDh, 10h, 0EDh, 10h, 0EDh, 10h, 0EDh, 10h, 0EDh, 10h, 0EDh
	db	10h, 0EDh, 10h, 0EDh, 10h, 0ADh, 0Eh, 0CEh, 0Eh, 44h, 0Fh, 0EFh
	db	0Eh, 0EEh, 0Fh, 99h, 0Fh, 0EDh, 10h, 0EDh, 10h, 0EDh, 10h, 0EDh
	db	10h, 43h, 10h, 60h, 10h, 0EDh, 10h, 0EDh, 10h, 0EDh, 10h, 7Ch
	db	10h, 7Ch, 0Ch, 84h, 0Eh, 9Ah, 0Eh, 72h, 0Eh
	db	7, 0Bh, 16h, 0Bh, 25h, 0Bh, 34h, 0Bh, 43h, 0Bh, 52h, 0Bh	;@5B36B
	db	0DFh, 0Ah, 0DFh, 0Ah, 0DFh, 0Ah, 0DFh, 0Ah, 0C5h, 0Bh, 0C5h, 0Bh	;@5B377
	db	0C5h, 0Bh, 0C5h, 0Bh, 0C5h, 0Bh, 0C5h, 0Bh, 0C5h, 0Bh, 0C5h, 0Bh
	db	0C5h, 0Bh, 0C5h, 0Bh, 0C5h, 0Bh, 0BEh, 0Bh
REPORT_CONSTANT_TOO_LARGE:	mov	ax, 4Bh	;@5B397
	push	ax	;@5B39A
	call	far ptr PM_0061D	;@5B39B
	inc	sp	;@5B3A0
	inc	sp	;@5B3A1
	ret	;@5B3A2
BCC_EXPR_6CC3:	inc	bp	;@5B3A3
	push	bp	;@5B3A4
	mov	bp, sp	;@5B3A5
	sub	sp, 8	;@5B3A7
	push	si	;@5B3AA
	push	di	;@5B3AB
	mov	si, word ptr [bp+8]	;@5B3AC
	mov	di, word ptr [bp+6]	;@5B3AF
	mov	es, word ptr ds:[83A2h]	;@5B3B2
	mov	ax, word ptr es:[si]	;@5B3B6
	mov	word ptr [bp-8], ax	;@5B3B9
	mov	word ptr es:[si+0Ah], di	;@5B3BC
	mov	ax, word ptr [bp+4]	;@5B3C0
	mov	word ptr es:[si+0Ch], ax	;@5B3C3
	mov	ax, word ptr es:[di+0Ch]	;@5B3C7
	mov	word ptr [bp-2], ax	;@5B3CB
	mov	bx, word ptr [bp-2]	;@5B3CE
	cmp	word ptr es:[bx], 2	;@5B3D1
	jne	@@1	;@5B3D5
	jmp	@@6	;@5B3D7
@@1:	cmp	word ptr es:[bx], 32h	;@5B3DA
	jne	@@2	;@5B3DE
	jmp	@@6	;@5B3E0
@@2:	mov	bx, word ptr [bp+4]	;@5B3E3
	mov	ax, word ptr es:[bx]	;@5B3E6
	cmp	ax, word ptr [bp-8]	;@5B3E9
	jne	@@5	;@5B3EC
	mov	es, word ptr ds:[83A2h]	;@5B3EE
	mov	bx, word ptr es:[si+2]	;@5B3F2
	test	byte ptr [bx+9EAh], 15h	;@5B3F6
	je	@@5	;@5B3FB
	mov	bx, word ptr [bp+4]	;@5B3FD
	mov	ax, word ptr es:[bx+0Ah]	;@5B400
	mov	word ptr [bp-4], ax	;@5B404
	mov	ax, word ptr es:[bx+0Ch]	;@5B407
	mov	word ptr [bp-6], ax	;@5B40B
	mov	bx, word ptr es:[di+2]	;@5B40E
	test	byte ptr [bx+9EAh], 14h	;@5B412
	jne	@@3	;@5B417
	mov	bx, word ptr [bp-6]	;@5B419
	mov	bx, word ptr es:[bx+2]	;@5B41C
	test	byte ptr [bx+9EAh], 14h	;@5B420
	je	@@4	;@5B425
@@3:	mov	es, word ptr ds:[83A2h]	;@5B427
	mov	ax, word ptr es:[di+2]	;@5B42B
	mov	bx, word ptr [bp+4]	;@5B42F
	mov	word ptr es:[bx+2], ax	;@5B432
	mov	ax, word ptr es:[di+8]	;@5B436
	mov	word ptr es:[bx+8], ax	;@5B43A
@@4:	mov	es, word ptr ds:[83A2h]	;@5B43E
	mov	ax, word ptr [bp-6]	;@5B442
	mov	word ptr es:[si+0Ch], ax	;@5B445
	mov	ax, word ptr [bp+4]	;@5B449
	mov	word ptr es:[si+0Ah], ax	;@5B44C
	mov	bx, word ptr [bp+4]	;@5B450
	mov	ax, word ptr [bp-4]	;@5B453
	mov	word ptr es:[bx+0Ch], ax	;@5B456
	mov	word ptr es:[bx+0Ah], di	;@5B45A
	jmp	@@21	;@5B45E
@@5:	jmp	@@21	;@5B461
@@6:	mov	es, word ptr ds:[83A2h]	;@5B464
	mov	bx, word ptr [bp+4]	;@5B468
	cmp	word ptr es:[bx], 2	;@5B46B
	jne	@@8	;@5B46F
	mov	ax, word ptr es:[si+2]	;@5B471
	mov	word ptr es:[di+2], ax	;@5B475
	mov	ax, word ptr es:[si+8]	;@5B479
	mov	word ptr es:[di+8], ax	;@5B47D
	mov	bx, word ptr es:[bx+2]	;@5B481
	mov	al, byte ptr [bx+9EAh]	;@5B485
	mov	ah, 0	;@5B489
	test	ax, 14h	;@5B48B
	jne	@@7	;@5B48E
	mov	bx, word ptr [bp-2]	;@5B490
	mov	ax, word ptr es:[bx+2]	;@5B493
	mov	word ptr es:[si+2], ax	;@5B497
	mov	ax, word ptr es:[bx+8]	;@5B49B
	mov	word ptr es:[si+8], ax	;@5B49F
@@7:	mov	es, word ptr ds:[83A2h]	;@5B4A3
	mov	ax, word ptr [bp-2]	;@5B4A7
	mov	word ptr es:[si+0Ah], ax	;@5B4AA
	push	si	;@5B4AE
	push	cs	;@5B4AF
	call	FOLD_EXPRESSION_O130	;@5B4B0
	mov	si, ax	;@5B4B3
	mov	es, word ptr ds:[83A2h]	;@5B4B5
	mov	word ptr es:[di+0Ch], si	;@5B4B9
	push	word ptr es:[di+0Ch]	;@5B4BD
	push	word ptr es:[di+0Ah]	;@5B4C1
	call	FOLD_ADDRESS_OFFSET	;@5B4C5
	mov	ax, di	;@5B4C8
	jmp	@@22	;@5B4CA
@@8:	mov	es, word ptr ds:[83A2h]	;@5B4CD
	mov	bx, word ptr [bp+4]	;@5B4D1
	cmp	word ptr es:[bx], 32h	;@5B4D4
	jne	@@10	;@5B4D8
	mov	bx, word ptr [bp-2]	;@5B4DA
	cmp	word ptr es:[bx], 2	;@5B4DD
	jne	@@9	;@5B4E1
	mov	ax, word ptr [bp-2]	;@5B4E3
	mov	word ptr es:[si+0Ch], ax	;@5B4E6
	mov	ax, word ptr [bp+4]	;@5B4EA
	mov	word ptr es:[si+0Ah], ax	;@5B4ED
	push	si	;@5B4F1
	push	cs	;@5B4F2
	call	FOLD_EXPRESSION_O130	;@5B4F3
	mov	es, word ptr ds:[83A2h]	;@5B4F6
	mov	word ptr es:[di+0Ch], ax	;@5B4FA
	mov	ax, word ptr es:[si+2]	;@5B4FE
	mov	word ptr es:[di+2], ax	;@5B502
	mov	ax, word ptr es:[si+8]	;@5B506
	mov	word ptr es:[di+8], ax	;@5B50A
	push	word ptr es:[di+0Ch]	;@5B50E
	push	word ptr es:[di+0Ah]	;@5B512
	call	FOLD_ADDRESS_OFFSET	;@5B516
	mov	ax, di	;@5B519
	jmp	@@22	;@5B51B
@@9:	mov	es, word ptr ds:[83A2h]	;@5B51E
	push	word ptr es:[si+0Ch]	;@5B522
	push	word ptr es:[si+0Ah]	;@5B526
	call	FOLD_ADDRESS_OFFSET	;@5B52A
	jmp	@@21	;@5B52D
@@10:	mov	es, word ptr ds:[83A2h]	;@5B530
	mov	bx, word ptr [bp+4]	;@5B534
	mov	ax, word ptr es:[bx]	;@5B537
	cmp	ax, word ptr [bp-8]	;@5B53A
	je	@@13	;@5B53D
	mov	bx, word ptr [bp-2]	;@5B53F
	mov	bx, word ptr es:[bx+2]	;@5B542
	test	byte ptr [bx+9EAh], 14h	;@5B546
	jne	@@11	;@5B54B
	mov	bx, word ptr [bp+4]	;@5B54D
	mov	bx, word ptr es:[bx+2]	;@5B550
	test	byte ptr [bx+9EAh], 14h	;@5B554
	je	@@12	;@5B559
@@11:	mov	bx, word ptr [bp+4]	;@5B55B
	mov	es, word ptr ds:[83A2h]	;@5B55E
	mov	ax, word ptr es:[bx+2]	;@5B562
	mov	word ptr es:[di+2], ax	;@5B566
	mov	ax, word ptr es:[bx+8]	;@5B56A
	mov	word ptr es:[di+8], ax	;@5B56E
@@12:	mov	es, word ptr ds:[83A2h]	;@5B572
	mov	ax, word ptr [bp+4]	;@5B576
	mov	word ptr es:[di+0Ch], ax	;@5B579
	mov	ax, word ptr [bp-2]	;@5B57D
	mov	word ptr es:[si+0Ch], ax	;@5B580
	push	word ptr es:[si+0Ch]	;@5B584
	push	word ptr es:[si+0Ah]	;@5B588
	call	FOLD_ADDRESS_OFFSET	;@5B58C
	jmp	@@21	;@5B58F
@@13:	mov	bx, word ptr [bp+4]	;@5B592
	mov	es, word ptr ds:[83A2h]	;@5B595
	mov	ax, word ptr es:[bx+0Ah]	;@5B599
	mov	word ptr [bp-4], ax	;@5B59D
	mov	ax, word ptr es:[bx+0Ch]	;@5B5A0
	mov	word ptr [bp-6], ax	;@5B5A4
	mov	bx, word ptr [bp-6]	;@5B5A7
	cmp	word ptr es:[bx], 2	;@5B5AA
	jne	@@14	;@5B5AE
	jmp	@@17	;@5B5B0
@@14:	cmp	word ptr es:[bx], 32h	;@5B5B3
	je	@@17	;@5B5B7
	mov	bx, word ptr [bp-2]	;@5B5B9
	mov	bx, word ptr es:[bx+2]	;@5B5BC
	test	byte ptr [bx+9EAh], 14h	;@5B5C0
	je	@@15	;@5B5C5
	mov	bx, word ptr [bp-4]	;@5B5C7
	mov	ax, word ptr es:[bx+2]	;@5B5CA
	mov	word ptr es:[di+2], ax	;@5B5CE
	mov	ax, word ptr es:[bx+8]	;@5B5D2
	mov	word ptr es:[di+8], ax	;@5B5D6
	jmp	short @@16	;@5B5DA
@@15:	mov	es, word ptr ds:[83A2h]	;@5B5DC
	mov	bx, word ptr es:[di+2]	;@5B5E0
	test	byte ptr [bx+9EAh], 14h	;@5B5E4
	je	@@16	;@5B5E9
	mov	ax, word ptr es:[di+2]	;@5B5EB
	mov	bx, word ptr [bp+4]	;@5B5EF
	mov	word ptr es:[bx+2], ax	;@5B5F2
	mov	ax, word ptr es:[di+8]	;@5B5F6
	mov	word ptr es:[bx+8], ax	;@5B5FA
@@16:	mov	bx, word ptr [bp+4]	;@5B5FE
	mov	es, word ptr ds:[83A2h]	;@5B601
	mov	word ptr es:[bx+0Ah], di	;@5B605
	mov	ax, word ptr [bp-4]	;@5B609
	mov	word ptr es:[di+0Ch], ax	;@5B60C
	mov	ax, word ptr [bp-6]	;@5B610
	mov	word ptr es:[bx+0Ch], ax	;@5B613
	mov	ax, word ptr [bp+4]	;@5B617
	mov	word ptr es:[si+0Ah], ax	;@5B61A
	mov	ax, word ptr [bp-2]	;@5B61E
	mov	word ptr es:[si+0Ch], ax	;@5B621
	push	word ptr es:[si+0Ch]	;@5B625
	push	word ptr es:[si+0Ah]	;@5B629
	call	FOLD_ADDRESS_OFFSET	;@5B62D
	jmp	@@21	;@5B630
@@17:	mov	es, word ptr ds:[83A2h]	;@5B633
	mov	bx, word ptr [bp-6]	;@5B637
	cmp	word ptr es:[bx], 2	;@5B63A
	jne	@@20	;@5B63E
	mov	bx, word ptr es:[di+2]	;@5B640
	mov	al, byte ptr [bx+9EAh]	;@5B644
	mov	ah, 0	;@5B648
	test	ax, 14h	;@5B64A
	je	@@18	;@5B64D
	mov	bx, word ptr [bp-2]	;@5B64F
	mov	bx, word ptr es:[bx+2]	;@5B652
	test	byte ptr [bx+9EAh], 14h	;@5B656
	je	@@19	;@5B65B
@@18:	mov	bx, word ptr [bp-4]	;@5B65D
	mov	es, word ptr ds:[83A2h]	;@5B660
	mov	ax, word ptr es:[bx+2]	;@5B664
	mov	word ptr es:[di+2], ax	;@5B668
	mov	ax, word ptr es:[bx+8]	;@5B66C
	mov	word ptr es:[di+8], ax	;@5B670
@@19:	mov	bx, word ptr [bp+4]	;@5B674
	mov	es, word ptr ds:[83A2h]	;@5B677
	mov	ax, word ptr [bp-2]	;@5B67B
	mov	word ptr es:[bx+0Ah], ax	;@5B67E
	push	word ptr [bp+4]	;@5B682
	push	cs	;@5B685
	call	FOLD_EXPRESSION_O130	;@5B686
	mov	es, word ptr ds:[83A2h]	;@5B689
	mov	word ptr es:[si+0Ch], ax	;@5B68D
	mov	ax, word ptr [bp-4]	;@5B691
	mov	word ptr es:[di+0Ch], ax	;@5B694
	push	word ptr es:[si+0Ch]	;@5B698
	push	word ptr es:[si+0Ah]	;@5B69C
	call	FOLD_ADDRESS_OFFSET	;@5B6A0
	jmp	short @@21	;@5B6A3
@@20:	mov	es, word ptr ds:[83A2h]	;@5B6A5
	mov	bx, word ptr [bp-2]	;@5B6A9
	cmp	word ptr es:[bx], 2	;@5B6AC
	jne	@@21	;@5B6B0
	mov	bx, word ptr [bp+4]	;@5B6B2
	mov	ax, word ptr [bp-6]	;@5B6B5
	mov	word ptr es:[bx+0Ah], ax	;@5B6B8
	mov	ax, word ptr [bp-2]	;@5B6BC
	mov	word ptr es:[bx+0Ch], ax	;@5B6BF
	push	word ptr [bp+4]	;@5B6C3
	push	cs	;@5B6C6
	call	FOLD_EXPRESSION_O130	;@5B6C7
	mov	es, word ptr ds:[83A2h]	;@5B6CA
	mov	word ptr es:[si+0Ch], ax	;@5B6CE
	mov	ax, word ptr [bp-4]	;@5B6D2
	mov	word ptr es:[di+0Ch], ax	;@5B6D5
	push	word ptr es:[si+0Ch]	;@5B6D9
	push	word ptr es:[si+0Ah]	;@5B6DD
	call	FOLD_ADDRESS_OFFSET	;@5B6E1
	jmp	short @@21	;@5B6E4
@@21:	mov	ax, si	;@5B6E6
@@22:	pop	di	;@5B6E8
	pop	si	;@5B6E9
	mov	sp, bp	;@5B6EA
	pop	bp	;@5B6EC
	dec	bp	;@5B6ED
	ret	6	;@5B6EE
FOLD_ADDRESS_OFFSET:	inc	bp	;@5B6F1
	push	bp	;@5B6F2
	mov	bp, sp	;@5B6F3
	sub	sp, 6	;@5B6F5
	push	si	;@5B6F8
	push	di	;@5B6F9
	mov	di, word ptr [bp+6]	;@5B6FA
	mov	si, word ptr [bp+4]	;@5B6FD
	mov	es, word ptr ds:[83A2h]	;@5B700
	cmp	word ptr es:[di], 32h	;@5B704
	je	@@1	;@5B708
	jmp	@@10	;@5B70A
@@1:	mov	es, word ptr ds:[83A2h]	;@5B70D
	mov	bx, word ptr es:[di+0Ah]	;@5B711
	cmp	word ptr es:[bx], 1	;@5B715
	je	@@2	;@5B719
	mov	bx, word ptr es:[di+0Ah]	;@5B71B
	cmp	word ptr es:[bx], 5	;@5B71F
	je	@@2	;@5B723
	jmp	@@10	;@5B725
@@2:	mov	es, word ptr ds:[83A2h]	;@5B728
	mov	ax, word ptr es:[si]	;@5B72C
	cmp	ax, 8	;@5B72F
	je	@@3	;@5B732
	cmp	ax, 0Ah	;@5B734
	je	@@4	;@5B737
	cmp	ax, 0Dh	;@5B739
	je	@@8	;@5B73C
	jmp	@@10	;@5B73E
@@3:	push	di	;@5B741
	mov	es, word ptr ds:[83A2h]	;@5B742
	push	word ptr es:[si+0Ah]	;@5B746
	call	FOLD_ADDRESS_OFFSET	;@5B74A
	push	di	;@5B74D
	mov	es, word ptr ds:[83A2h]	;@5B74E
	push	word ptr es:[si+0Ch]	;@5B752
	call	FOLD_ADDRESS_OFFSET	;@5B756
	jmp	@@10	;@5B759
@@4:	mov	es, word ptr ds:[83A2h]	;@5B75C
	mov	bx, word ptr es:[si+0Ch]	;@5B760
	cmp	word ptr es:[bx], 2	;@5B764
	je	@@5	;@5B768
	jmp	@@10	;@5B76A
@@5:	mov	es, word ptr ds:[83A2h]	;@5B76D
	mov	bx, word ptr es:[si+0Ch]	;@5B771
	mov	ax, word ptr es:[bx+0Ch]	;@5B775
	mov	dx, word ptr es:[bx+0Ah]	;@5B779
	mov	word ptr [bp-2], ax	;@5B77D
	mov	word ptr [bp-4], dx	;@5B780
	mov	ax, word ptr es:[si+0Ah]	;@5B783
	mov	word ptr [bp-6], ax	;@5B787
	mov	bx, word ptr [bp-6]	;@5B78A
	cmp	word ptr es:[bx], 8	;@5B78D
	je	@@6	;@5B791
	jmp	@@10	;@5B793
@@6:	mov	bx, word ptr [bp-6]	;@5B796
	mov	es, word ptr ds:[83A2h]	;@5B799
	mov	bx, word ptr es:[bx+0Ch]	;@5B79D
	cmp	word ptr es:[bx], 2	;@5B7A1
	je	@@7	;@5B7A5
	jmp	@@10	;@5B7A7
@@7:	jmp	short @@9	;@5B7AA
@@8:	mov	es, word ptr ds:[83A2h]	;@5B7AC
	mov	bx, word ptr es:[si+0Ch]	;@5B7B0
	cmp	word ptr es:[bx], 2	;@5B7B4
	jne	@@10	;@5B7B8
	mov	es, word ptr ds:[83A2h]	;@5B7BA
	mov	bx, word ptr es:[si+0Ch]	;@5B7BE
	mov	cl, byte ptr es:[bx+0Ah]	;@5B7C2
	mov	ax, 1	;@5B7C6
	shl	ax, cl	;@5B7C9
	cwd	;@5B7CB
	mov	word ptr [bp-2], dx	;@5B7CC
	mov	word ptr [bp-4], ax	;@5B7CF
	mov	ax, word ptr es:[si+0Ah]	;@5B7D2
	mov	word ptr [bp-6], ax	;@5B7D6
	mov	bx, word ptr [bp-6]	;@5B7D9
	cmp	word ptr es:[bx], 8	;@5B7DC
	jne	@@10	;@5B7E0
	mov	bx, word ptr [bp-6]	;@5B7E2
	mov	es, word ptr ds:[83A2h]	;@5B7E5
	mov	bx, word ptr es:[bx+0Ch]	;@5B7E9
	cmp	word ptr es:[bx], 2	;@5B7ED
	jne	@@10	;@5B7F1
@@9:	mov	bx, word ptr [bp-6]	;@5B7F3
	mov	es, word ptr ds:[83A2h]	;@5B7F6
	mov	bx, word ptr es:[bx+0Ch]	;@5B7FA
	mov	cx, word ptr es:[bx+0Ch]	;@5B7FE
	mov	bx, word ptr es:[bx+0Ah]	;@5B802
	mov	dx, word ptr [bp-2]	;@5B806
	mov	ax, word ptr [bp-4]	;@5B809
	call	far ptr PM_003A9	;@5B80C
	mov	es, word ptr ds:[83A2h]	;@5B811
	mov	bx, word ptr es:[di+0Ah]	;@5B815
	mov	dx, word ptr es:[bx+0Ch]	;@5B819
	add	dx, ax	;@5B81D
	mov	bx, word ptr es:[di+0Ah]	;@5B81F
	mov	word ptr es:[bx+0Ch], dx	;@5B823
	mov	bx, word ptr [bp-6]	;@5B827
	mov	ax, word ptr es:[bx+0Ah]	;@5B82A
	mov	word ptr es:[si+0Ah], ax	;@5B82E
@@10:	pop	di	;@5B832
	pop	si	;@5B833
	mov	sp, bp	;@5B834
	pop	bp	;@5B836
	dec	bp	;@5B837
	ret	4	;@5B838
LOG2_POWER_OF_TWO_O130:	push	bp	;@5B83B
	mov	bp, sp	;@5B83C
	push	si	;@5B83E
	mov	ax, word ptr [bp+6]	;@5B83F
	or	ax, word ptr [bp+8]	;@5B842
	jne	@@1	;@5B845
	mov	ax, 0FFFFh	;@5B847
	jmp	short @@5	;@5B84A
@@1:	xor	si, si	;@5B84C
	jmp	short @@3	;@5B84E
@@2:	mov	ax, word ptr [bp+8]	;@5B850
	mov	dx, word ptr [bp+6]	;@5B853
	shr	ax, 1	;@5B856
	rcr	dx, 1	;@5B858
	mov	word ptr [bp+8], ax	;@5B85A
	mov	word ptr [bp+6], dx	;@5B85D
	inc	si	;@5B860
@@3:	mov	ax, word ptr [bp+6]	;@5B861
	and	ax, 1	;@5B864
	or	ax, 0	;@5B867
	je	@@2	;@5B86A
	mov	ax, word ptr [bp+8]	;@5B86C
	mov	dx, word ptr [bp+6]	;@5B86F
	shr	ax, 1	;@5B872
	rcr	dx, 1	;@5B874
	mov	word ptr [bp+8], ax	;@5B876
	mov	word ptr [bp+6], dx	;@5B879
	mov	ax, word ptr [bp+6]	;@5B87C
	or	ax, word ptr [bp+8]	;@5B87F
	je	@@4	;@5B882
	mov	ax, 0FFFFh	;@5B884
	jmp	short @@5	;@5B887
@@4:	mov	ax, si	;@5B889
@@5:	pop	si	;@5B88B
	pop	bp	;@5B88C
	retf	4	;@5B88D
NARROW_FAR_POINTER_O130:	push	bp	;@5B890
	mov	bp, sp	;@5B891
	dec	sp	;@5B893
	dec	sp	;@5B894
	push	si	;@5B895
	mov	si, word ptr [bp+6]	;@5B896
	cmp	word ptr ds:[8502h], 0	;@5B899
	je	@@1	;@5B89E
	jmp	short @@2	;@5B8A0
@@1:	push	si	;@5B8A2
	call	FAR_POINTER_NARROW_MASK	;@5B8A3
	mov	word ptr [bp-2], ax	;@5B8A6
	or	ax, ax	;@5B8A9
	je	@@2	;@5B8AB
	push	si	;@5B8AD
	mov	es, word ptr ds:[83A2h]	;@5B8AE
	mov	bx, word ptr es:[si+8]	;@5B8B2
	mov	es, word ptr ds:[65B6h]	;@5B8B6
	push	word ptr es:[bx+3]	;@5B8BA
	mov	al, 0Dh	;@5B8BE
	push	ax	;@5B8C0
	xor	ax, ax	;@5B8C1
	push	ax	;@5B8C3
	push	ax	;@5B8C4
	push	word ptr [bp-2]	;@5B8C5
	call	far ptr PM_0C11A	;@5B8C8
	push	ax	;@5B8CD
	call	RETYPE_POINTER_TREE	;@5B8CE
	push	si	;@5B8D1
	push	cs	;@5B8D2
	call	FOLD_EXPRESSION_O130	;@5B8D3
	mov	si, ax	;@5B8D6
@@2:	mov	ax, si	;@5B8D8
	pop	si	;@5B8DA
	mov	sp, bp	;@5B8DB
	pop	bp	;@5B8DD
	retf	2	;@5B8DE
RETYPE_POINTER_TREE:	inc	bp	;@5B8E1
	push	bp	;@5B8E2
	mov	bp, sp	;@5B8E3
	push	si	;@5B8E5
	push	di	;@5B8E6
	mov	si, word ptr [bp+6]	;@5B8E7
	mov	di, word ptr [bp+4]	;@5B8EA
	or	si, si	;@5B8ED
	jne	@@1	;@5B8EF
	jmp	@@6	;@5B8F1
@@1:	mov	es, word ptr ds:[83A2h]	;@5B8F4
	cmp	word ptr es:[si+2], 0Fh	;@5B8F8
	je	@@2	;@5B8FD
	jmp	@@6	;@5B8FF
@@2:	mov	es, word ptr ds:[83A2h]	;@5B902
	mov	word ptr es:[si+8], di	;@5B906
	mov	es, word ptr ds:[65B6h]	;@5B90A
	mov	al, byte ptr es:[di]	;@5B90E
	mov	ah, 0	;@5B911
	mov	es, word ptr ds:[83A2h]	;@5B913
	mov	word ptr es:[si+2], ax	;@5B917
	mov	bx, word ptr es:[si]	;@5B91B
	cmp	bx, 7	;@5B91E
	je	@@6	;@5B921
	jg	@@3	;@5B923
	dec	bx	;@5B925
	cmp	bx, 5	;@5B926
	ja	@@4	;@5B929
	shl	bx, 1	;@5B92B
	jmp	word ptr cs:[bx+17B8h]	;@5B92D
@@3:	sub	bx, 2Ah	;@5B932
	cmp	bx, 0Bh	;@5B935
	ja	@@4	;@5B938
	shl	bx, 1	;@5B93A
	jmp	word ptr cs:[bx+17A0h]	;@5B93C
	mov	es, word ptr ds:[83A2h]	;@5B941
	mov	bx, word ptr es:[si+0Ah]	;@5B945
	cmp	word ptr es:[bx+2], 0Dh	;@5B949
	jne	@@6	;@5B94E
	push	word ptr ds:[83A2h]	;@5B950
	push	si	;@5B954
	push	word ptr ds:[83A2h]	;@5B955
	push	word ptr es:[si+0Ah]	;@5B959
	mov	cx, 14h	;@5B95D
	call	far ptr PM_BCC_RUNTIME_COPY	;@5B960
	mov	es, word ptr ds:[83A2h]	;@5B965
	mov	word ptr es:[si+8], di	;@5B969
	jmp	short @@6	;@5B96D
@@4:	mov	es, word ptr ds:[83A2h]	;@5B96F
	push	word ptr es:[si+0Ah]	;@5B973
	push	di	;@5B977
	call	RETYPE_POINTER_TREE	;@5B978
	jmp	short @@5	;@5B97B
@@5:	mov	es, word ptr ds:[83A2h]	;@5B97D
	push	word ptr es:[si+0Ch]	;@5B981
	push	di	;@5B985
	call	RETYPE_POINTER_TREE	;@5B986
@@6:	pop	di	;@5B989
	pop	si	;@5B98A
	pop	bp	;@5B98B
	dec	bp	;@5B98C
	ret	4	;@5B98D
	db	8Dh, 17h, 7Fh, 17h, 7Fh, 17h, 7Fh, 17h, 7Fh, 17h, 7Fh, 17h, 7Fh	;@5B990
	db	17h, 99h, 17h, 99h, 17h, 99h, 17h, 7Fh, 17h, 51h, 17h
	db	99h, 17h, 99h, 17h, 99h, 17h, 99h, 17h, 99h, 17h, 99h, 17h	;@5B9A8
FAR_POINTER_NARROW_MASK:	inc	bp	;@5B9B4
	push	bp	;@5B9B5
	mov	bp, sp	;@5B9B6
	push	si	;@5B9B8
	push	di	;@5B9B9
	mov	si, word ptr [bp+4]	;@5B9BA
	or	si, si	;@5B9BD
	je	@@1	;@5B9BF
	mov	es, word ptr ds:[83A2h]	;@5B9C1
	cmp	word ptr es:[si+2], 0Fh	;@5B9C5
	je	@@2	;@5B9CA
@@1:	xor	ax, ax	;@5B9CC
	jmp	@@15	;@5B9CE
@@2:	mov	es, word ptr ds:[83A2h]	;@5B9D1
	mov	bx, word ptr es:[si]	;@5B9D5
	dec	bx	;@5B9D8
	cmp	bx, 35h	;@5B9D9
	jbe	@@3	;@5B9DC
	jmp	@@13	;@5B9DE
@@3:	shl	bx, 1	;@5B9E1
	jmp	word ptr cs:[bx+18DEh]	;@5B9E3
	xor	ax, ax	;@5B9E8
	jmp	@@15	;@5B9EA
	mov	es, word ptr ds:[83A2h]	;@5B9ED
	mov	bx, word ptr es:[si+0Ah]	;@5B9F1
	cmp	word ptr es:[bx+2], 0Dh	;@5B9F5
	jne	@@4	;@5B9FA
	mov	bx, word ptr es:[si+0Ah]	;@5B9FC
	mov	bx, word ptr es:[bx+8]	;@5BA00
	mov	es, word ptr ds:[65B6h]	;@5BA04
	mov	al, byte ptr es:[bx+8]	;@5BA08
	cbw	;@5BA0C
	jmp	@@15	;@5BA0D
@@4:	xor	ax, ax	;@5BA10
	jmp	@@15	;@5BA12
	mov	es, word ptr ds:[83A2h]	;@5BA15
	mov	bx, word ptr es:[si+0Ah]	;@5BA19
	cmp	word ptr es:[bx], 1	;@5BA1D
	jne	@@7	;@5BA21
	push	word ptr es:[si+0Ah]	;@5BA23
	call	far ptr PM_0BFFF	;@5BA27
	or	ax, ax	;@5BA2C
	jne	@@6	;@5BA2E
	mov	es, word ptr ds:[83A2h]	;@5BA30
	mov	bx, word ptr es:[si+0Ah]	;@5BA34
	cmp	word ptr es:[bx+2], 12h	;@5BA38
	jne	@@5	;@5BA3D
	mov	ax, 2	;@5BA3F
	jmp	@@15	;@5BA42
@@5:	mov	ax, 4	;@5BA45
	jmp	short @@15	;@5BA48
@@6:	xor	ax, ax	;@5BA4A
	jmp	short @@15	;@5BA4C
@@7:	mov	es, word ptr ds:[83A2h]	;@5BA4E
	mov	bx, word ptr es:[si+0Ah]	;@5BA52
	cmp	word ptr es:[bx], 36h	;@5BA56
	je	@@8	;@5BA5A
	mov	bx, word ptr es:[si+0Ah]	;@5BA5C
	cmp	word ptr es:[bx], 31h	;@5BA60
	jne	@@9	;@5BA64
@@8:	xor	ax, ax	;@5BA66
	jmp	short @@15	;@5BA68
@@9:	cmp	byte ptr ds:[179Ah], 0	;@5BA6A
	je	@@10	;@5BA6F
	mov	ax, 4	;@5BA71
	jmp	short @@15	;@5BA74
@@10:	mov	ax, 3	;@5BA76
	jmp	short @@15	;@5BA79
	jmp	short @@14	;@5BA7B
	mov	es, word ptr ds:[83A2h]	;@5BA7D
	push	word ptr es:[si+0Ah]	;@5BA81
	call	FAR_POINTER_NARROW_MASK	;@5BA85
	mov	di, ax	;@5BA88
	or	di, di	;@5BA8A
	jne	@@11	;@5BA8C
	xor	ax, ax	;@5BA8E
	jmp	short @@15	;@5BA90
@@11:	mov	es, word ptr ds:[83A2h]	;@5BA92
	push	word ptr es:[si+0Ch]	;@5BA96
	call	FAR_POINTER_NARROW_MASK	;@5BA9A
	cmp	ax, di	;@5BA9D
	je	@@12	;@5BA9F
	xor	ax, ax	;@5BAA1
	jmp	short @@15	;@5BAA3
@@12:	mov	ax, di	;@5BAA5
	jmp	short @@15	;@5BAA7
@@13:	mov	es, word ptr ds:[83A2h]	;@5BAA9
	push	word ptr es:[si+0Ah]	;@5BAAD
	call	FAR_POINTER_NARROW_MASK	;@5BAB1
	mov	di, ax	;@5BAB4
	or	di, di	;@5BAB6
	je	@@14	;@5BAB8
	jmp	short @@15	;@5BABA
@@14:	mov	es, word ptr ds:[83A2h]	;@5BABC
	push	word ptr es:[si+0Ch]	;@5BAC0
	call	FAR_POINTER_NARROW_MASK	;@5BAC4
@@15:	pop	di	;@5BAC7
	pop	si	;@5BAC8
	pop	bp	;@5BAC9
	dec	bp	;@5BACA
	ret	2	;@5BACB
	db	0F8h, 17h, 0F8h, 17h, 0F8h, 17h, 0F8h, 17h, 0F8h, 17h, 0F8h, 17h	;@5BACE
	db	0F8h, 17h, 0B9h, 18h, 0B9h, 18h, 0B9h, 18h, 0B9h, 18h, 0B9h, 18h
	db	0B9h, 18h, 0B9h, 18h, 0B9h, 18h, 0B9h, 18h, 0B9h, 18h, 0F8h, 17h
	db	0F8h, 17h, 0F8h, 17h, 0B9h, 18h, 0B9h, 18h, 0B9h, 18h, 0B9h, 18h
	db	0B9h, 18h, 0B9h, 18h, 0B9h, 18h, 0B9h, 18h, 0B9h, 18h, 0B9h, 18h
	db	0B9h, 18h, 0B9h, 18h, 0B9h, 18h, 0B9h, 18h, 0B9h, 18h, 0B9h, 18h
	db	0B9h, 18h, 8Dh, 18h, 0B9h, 18h, 0B9h, 18h, 0F8h, 17h, 8Bh, 18h
	db	0B9h, 18h, 0B9h, 18h, 0B9h, 18h, 0B9h, 18h, 0B9h, 18h, 0B9h, 18h
	db	0F8h, 17h, 25h, 18h, 0F8h, 17h, 0B9h, 18h, 0FDh, 17h, 0F8h, 17h
O130	ends

G5BB3A	segment byte public 'CODE'
	db	0FAh, 2, 79h, 1, 5Dh, 1, 0E4h, 0, 0C8h, 0, 33h, 7, 45h, 6, 16h	;@5BB3A
	db	6, 0D1h, 5, 0E0h, 0Bh, 0BAh, 0Bh, 0A9h, 0Bh, 98h, 0Bh, 87h, 0Bh
	db	0ECh, 0Ah, 90h, 0Ah, 71h, 0Ah, 9Eh, 9, 6Bh, 9, 37h, 9, 24h, 9
	db	0F6h, 8, 3Ah, 0Eh, 23h, 0Eh, 0FDh, 0Dh, 0E6h, 0Dh, 0CCh, 0Dh, 0A7h
	db	0Dh, 8Dh, 0Dh, 73h, 0Dh, 4Eh, 0Dh, 34h, 0Dh, 8, 0Dh, 0AEh, 11h
	db	73h, 17h, 0DBh, 16h, 1Fh, 16h, 3Ah, 18h, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G5BB3A	ends

O131	segment para public 'CODE'
	assume	cs:O131
CREATE_SCOPE_O131:	push	bp	;@5BBA0
	mov	bp, sp	;@5BBA1
	push	si	;@5BBA3
	push	di	;@5BBA4
	mov	di, word ptr [bp+6]	;@5BBA5
	push	ds	;@5BBA8
	mov	ax, 7A46h	;@5BBA9
	push	ax	;@5BBAC
	mov	ax, 8	;@5BBAD
	push	ax	;@5BBB0
	call	far ptr PM_0BF85	;@5BBB1
	mov	si, ax	;@5BBB6
	push	word ptr ds:[7A46h]	;@5BBB8
	push	si	;@5BBBC
	xor	ax, ax	;@5BBBD
	push	ax	;@5BBBF
	mov	ax, 8	;@5BBC0
	push	ax	;@5BBC3
	call	far ptr PM_0AA35	;@5BBC4
	mov	es, word ptr ds:[7A46h]	;@5BBC9
	mov	word ptr es:[si+4], di	;@5BBCD
	mov	ax, word ptr es:[di]	;@5BBD1
	mov	word ptr es:[si+2], ax	;@5BBD4
	mov	word ptr es:[di], si	;@5BBD8
	mov	ax, si	;@5BBDB
	pop	di	;@5BBDD
	pop	si	;@5BBDE
	pop	bp	;@5BBDF
	retf	2	;@5BBE0
LOOKUP_SYMBOL_O131:	push	bp	;@5BBE3
	mov	bp, sp	;@5BBE4
	push	si	;@5BBE6
	push	di	;@5BBE7
	mov	dx, word ptr [bp+0Ah]	;@5BBE8
	mov	cl, byte ptr [bp+6]	;@5BBEB
	mov	di, word ptr [bp+8]	;@5BBEE
	jmp	short @@6	;@5BBF1
@@1:	mov	es, word ptr ds:[7A46h]	;@5BBF3
	mov	si, word ptr es:[di+6]	;@5BBF7
	jmp	short @@5	;@5BBFB
@@2:	mov	es, word ptr ds:[65DEh]	;@5BBFD
	mov	ax, word ptr es:[si+2]	;@5BC01
	cmp	ax, dx	;@5BC05
	jne	@@4	;@5BC07
	mov	al, byte ptr es:[si+4]	;@5BC09
	cmp	al, cl	;@5BC0D
	jne	@@4	;@5BC0F
	cmp	byte ptr es:[si+5], 2	;@5BC11
	jne	@@3	;@5BC16
	mov	ax, word ptr es:[si+8]	;@5BC18
	jmp	short @@12	;@5BC1C
@@3:	mov	ax, si	;@5BC1E
	jmp	short @@12	;@5BC20
@@4:	mov	es, word ptr ds:[65DEh]	;@5BC22
	mov	si, word ptr es:[si]	;@5BC26
@@5:	or	si, si	;@5BC29
	jne	@@2	;@5BC2B
	mov	es, word ptr ds:[7A46h]	;@5BC2D
	mov	di, word ptr es:[di+4]	;@5BC31
@@6:	or	di, di	;@5BC35
	je	@@7	;@5BC37
	cmp	di, word ptr ds:[8810h]	;@5BC39
	jne	@@1	;@5BC3D
@@7:	mov	es, word ptr ds:[7A4Eh]	;@5BC3F
	mov	bx, dx	;@5BC43
	mov	si, word ptr es:[bx]	;@5BC45
	jmp	short @@9	;@5BC48
@@8:	mov	es, word ptr ds:[65DEh]	;@5BC4A
	mov	si, word ptr es:[si]	;@5BC4E
@@9:	or	si, si	;@5BC51
	je	@@10	;@5BC53
	mov	es, word ptr ds:[65DEh]	;@5BC55
	mov	al, byte ptr es:[si+4]	;@5BC59
	cmp	al, cl	;@5BC5D
	jne	@@8	;@5BC5F
@@10:	or	si, si	;@5BC61
	je	@@11	;@5BC63
	mov	es, word ptr ds:[65DEh]	;@5BC65
	test	word ptr es:[si+6], 200h	;@5BC69
	je	@@11	;@5BC6F
	mov	ax, si	;@5BC71
	jmp	short @@12	;@5BC73
@@11:	xor	ax, ax	;@5BC75
@@12:	pop	di	;@5BC77
	pop	si	;@5BC78
	pop	bp	;@5BC79
	retf	6	;@5BC7A
BCC_STMT_FIND2_O131:	push	bp	;@5BC7D
	mov	bp, sp	;@5BC7E
	push	si	;@5BC80
	push	di	;@5BC81
	mov	di, word ptr [bp+0Ah]	;@5BC82
	mov	cx, word ptr [bp+8]	;@5BC85
	mov	dl, byte ptr [bp+6]	;@5BC88
	mov	ax, cx	;@5BC8B
	cmp	ax, word ptr ds:[8810h]	;@5BC8D
	je	@@5	;@5BC91
	mov	bx, cx	;@5BC93
	mov	es, word ptr ds:[7A46h]	;@5BC95
	mov	si, word ptr es:[bx+6]	;@5BC99
	jmp	short @@4	;@5BC9D
@@1:	mov	es, word ptr ds:[65DEh]	;@5BC9F
	cmp	word ptr es:[si+2], di	;@5BCA3
	jne	@@3	;@5BCA7
	mov	al, byte ptr es:[si+4]	;@5BCA9
	cmp	al, dl	;@5BCAD
	jne	@@3	;@5BCAF
	cmp	byte ptr es:[si+5], 2	;@5BCB1
	jne	@@2	;@5BCB6
	mov	ax, word ptr es:[si+8]	;@5BCB8
	jmp	short @@10	;@5BCBC
@@2:	mov	ax, si	;@5BCBE
	jmp	short @@10	;@5BCC0
@@3:	mov	es, word ptr ds:[65DEh]	;@5BCC2
	mov	si, word ptr es:[si]	;@5BCC6
@@4:	or	si, si	;@5BCC9
	jne	@@1	;@5BCCB
	jmp	short @@9	;@5BCCD
@@5:	mov	es, word ptr ds:[7A4Eh]	;@5BCCF
	mov	si, word ptr es:[di]	;@5BCD3
	jmp	short @@7	;@5BCD6
@@6:	mov	es, word ptr ds:[65DEh]	;@5BCD8
	mov	si, word ptr es:[si]	;@5BCDC
@@7:	or	si, si	;@5BCDF
	je	@@8	;@5BCE1
	mov	es, word ptr ds:[65DEh]	;@5BCE3
	mov	al, byte ptr es:[si+4]	;@5BCE7
	cmp	al, dl	;@5BCEB
	jne	@@6	;@5BCED
@@8:	or	si, si	;@5BCEF
	je	@@9	;@5BCF1
	mov	es, word ptr ds:[65DEh]	;@5BCF3
	test	word ptr es:[si+6], 200h	;@5BCF7
	je	@@9	;@5BCFD
	mov	ax, si	;@5BCFF
	jmp	short @@10	;@5BD01
@@9:	xor	ax, ax	;@5BD03
@@10:	pop	di	;@5BD05
	pop	si	;@5BD06
	pop	bp	;@5BD07
	retf	6	;@5BD08
DECLARE_SYMBOL_O131:	push	bp	;@5BD0B
	mov	bp, sp	;@5BD0C
	sub	sp, 4	;@5BD0E
	push	si	;@5BD11
	push	di	;@5BD12
	mov	di, word ptr [bp+12h]	;@5BD13
	mov	ax, word ptr [bp+6]	;@5BD16
	and	ax, 10h	;@5BD19
	mov	word ptr [bp-4], ax	;@5BD1C
	or	di, di	;@5BD1F
	jne	@@1	;@5BD21
	jmp	@@31	;@5BD23
@@1:	mov	ax, word ptr [bp+10h]	;@5BD26
	cmp	ax, word ptr ds:[8810h]	;@5BD29
	je	@@2	;@5BD2D
	jmp	@@20	;@5BD2F
@@2:	mov	es, word ptr ds:[7A4Eh]	;@5BD32
	mov	si, word ptr es:[di]	;@5BD36
	jmp	short @@5	;@5BD39
@@3:	mov	es, word ptr ds:[65DEh]	;@5BD3B
	mov	al, byte ptr es:[si+4]	;@5BD3F
	cmp	al, byte ptr [bp+0Eh]	;@5BD43
	jne	@@4	;@5BD46
	cmp	word ptr [bp+0Ch], 8	;@5BD48
	jne	@@6	;@5BD4C
	mov	es, word ptr ds:[65DEh]	;@5BD4E
	test	word ptr es:[si+6], 200h	;@5BD52
	jne	@@6	;@5BD58
@@4:	mov	es, word ptr ds:[65DEh]	;@5BD5A
	mov	si, word ptr es:[si]	;@5BD5E
@@5:	or	si, si	;@5BD61
	jne	@@3	;@5BD63
@@6:	or	si, si	;@5BD65
	jne	@@7	;@5BD67
	jmp	@@31	;@5BD69
@@7:	mov	es, word ptr ds:[65DEh]	;@5BD6C
	test	word ptr es:[si+6], 20h	;@5BD70
	je	@@8	;@5BD76
	test	word ptr [bp+6], 20h	;@5BD78
	je	@@8	;@5BD7D
	push	di	;@5BD7F
	call	REPORT_MULTIPLE_DECLARATION	;@5BD80
	jmp	@@41	;@5BD83
@@8:	mov	ax, word ptr [bp+0Ch]	;@5BD86
	cmp	ax, 1	;@5BD89
	je	@@13	;@5BD8C
	cmp	ax, 2	;@5BD8E
	je	@@9	;@5BD91
	cmp	ax, 3	;@5BD93
	je	@@13	;@5BD96
	jmp	@@16	;@5BD98
@@9:	mov	es, word ptr ds:[65DEh]	;@5BD9B
	cmp	byte ptr es:[si+5], 0Ah	;@5BD9F
	jne	@@11	;@5BDA4
	cmp	word ptr es:[si+8], 0	;@5BDA6
	je	@@10	;@5BDAB
	jmp	@@17	;@5BDAD
@@10:	mov	ax, word ptr [bp+0Ah]	;@5BDB0
	mov	word ptr es:[si+8], ax	;@5BDB3
	jmp	@@41	;@5BDB7
@@11:	mov	es, word ptr ds:[65DEh]	;@5BDBA
	cmp	byte ptr es:[si+5], 2	;@5BDBE
	je	@@12	;@5BDC3
	cmp	byte ptr es:[si+5], 3	;@5BDC5
	je	@@12	;@5BDCA
	cmp	byte ptr es:[si+5], 1	;@5BDCC
	je	@@12	;@5BDD1
	jmp	short @@16	;@5BDD3
@@12:	cmp	word ptr [bp-4], 0	;@5BDD5
	je	@@17	;@5BDD9
	mov	es, word ptr ds:[65DEh]	;@5BDDB
	cmp	byte ptr es:[si+5], 2	;@5BDDF
	jne	@@17	;@5BDE4
	cmp	word ptr es:[si+0Ch], -1	;@5BDE6
	je	@@17	;@5BDEB
	push	di	;@5BDED
	call	REPORT_MULTIPLE_DECLARATION	;@5BDEE
	jmp	short @@17	;@5BDF1
@@13:	mov	es, word ptr ds:[65DEh]	;@5BDF3
	cmp	byte ptr es:[si+5], 2	;@5BDF7
	je	@@14	;@5BDFC
	cmp	byte ptr es:[si+5], 1	;@5BDFE
	je	@@14	;@5BE03
	cmp	byte ptr es:[si+5], 3	;@5BE05
	je	@@14	;@5BE0A
	push	di	;@5BE0C
	call	REPORT_MULTIPLE_DECLARATION	;@5BE0D
	jmp	short @@15	;@5BE10
@@14:	mov	es, word ptr ds:[65DEh]	;@5BE12
	cmp	byte ptr es:[si+5], 3	;@5BE16
	je	@@15	;@5BE1B
	mov	al, byte ptr [bp+0Ch]	;@5BE1D
	mov	byte ptr es:[si+5], al	;@5BE20
	db	26h, 81h, 4Ch, 6, 40h, 0	; or word ptr es:[si+6], 40h	;@5BE24
	db	83h, 7Eh, 0Ch, 1	; cmp word ptr [bp+0Ch], 1	;@5BE2A
	jne	@@15	;@5BE2E
	or	word ptr es:[si+6], 80h	;@5BE30
@@15:	test	word ptr [bp+6], 20h	;@5BE36
	je	@@17	;@5BE3B
	mov	es, word ptr ds:[65DEh]	;@5BE3D
	mov	ax, word ptr [bp+8]	;@5BE41
	mov	word ptr es:[si+0Ch], ax	;@5BE44
	jmp	short @@17	;@5BE48
@@16:	push	di	;@5BE4A
	call	REPORT_MULTIPLE_DECLARATION	;@5BE4B
@@17:	mov	es, word ptr ds:[65DEh]	;@5BE4E
	mov	ax, 200h	;@5BE52
	or	ax, word ptr [bp+6]	;@5BE55
	or	word ptr es:[si+6], ax	;@5BE58
	push	word ptr es:[si+8]	;@5BE5C
	push	word ptr [bp+0Ah]	;@5BE60
	mov	al, 0	;@5BE63
	push	ax	;@5BE65
	call	far ptr PM_0C156	;@5BE66
	or	ax, ax	;@5BE6B
	jne	@@18	;@5BE6D
	mov	word ptr ds:[616Ah], 0	;@5BE6F
	push	di	;@5BE75
	call	far ptr PM_0AECA	;@5BE76
	push	dx	;@5BE7B
	push	ax	;@5BE7C
	mov	ax, 41h	;@5BE7D
	push	ax	;@5BE80
	call	far ptr PM_0061D	;@5BE81
	add	sp, 6	;@5BE86
	jmp	short @@19	;@5BE89
@@18:	push	word ptr [bp+0Ah]	;@5BE8B
	mov	es, word ptr ds:[65DEh]	;@5BE8E
	push	word ptr es:[si+8]	;@5BE92
	call	MERGE_DECLARED_TYPES	;@5BE96
	mov	es, word ptr ds:[65DEh]	;@5BE99
	mov	word ptr es:[si+8], ax	;@5BE9D
@@19:	jmp	@@41	;@5BEA1
@@20:	mov	bx, word ptr [bp+10h]	;@5BEA4
	mov	es, word ptr ds:[7A46h]	;@5BEA7
	mov	si, word ptr es:[bx+6]	;@5BEAB
	jmp	short @@23	;@5BEAF
@@21:	mov	es, word ptr ds:[65DEh]	;@5BEB1
	cmp	word ptr es:[si+2], di	;@5BEB5
	jne	@@22	;@5BEB9
	mov	al, byte ptr es:[si+4]	;@5BEBB
	cmp	al, byte ptr [bp+0Eh]	;@5BEBF
	je	@@24	;@5BEC2
@@22:	mov	es, word ptr ds:[65DEh]	;@5BEC4
	mov	si, word ptr es:[si]	;@5BEC8
@@23:	or	si, si	;@5BECB
	jne	@@21	;@5BECD
@@24:	cmp	word ptr [bp+0Ch], 2	;@5BECF
	je	@@25	;@5BED3
	jmp	@@30	;@5BED5
@@25:	or	si, si	;@5BED8
	je	@@28	;@5BEDA
	mov	es, word ptr ds:[65DEh]	;@5BEDC
	cmp	byte ptr es:[si+5], 2	;@5BEE0
	je	@@26	;@5BEE5
	push	di	;@5BEE7
	call	REPORT_MULTIPLE_DECLARATION	;@5BEE8
@@26:	mov	es, word ptr ds:[65DEh]	;@5BEEB
	mov	si, word ptr es:[si+8]	;@5BEEF
	push	word ptr es:[si+8]	;@5BEF3
	push	word ptr [bp+0Ah]	;@5BEF7
	mov	al, 0	;@5BEFA
	push	ax	;@5BEFC
	call	far ptr PM_0C156	;@5BEFD
	or	ax, ax	;@5BF02
	jne	@@27	;@5BF04
	mov	word ptr ds:[616Ah], 0	;@5BF06
	push	di	;@5BF0C
	call	far ptr PM_0AECA	;@5BF0D
	push	dx	;@5BF12
	push	ax	;@5BF13
	mov	ax, 41h	;@5BF14
	push	ax	;@5BF17
	call	far ptr PM_0061D	;@5BF18
	add	sp, 6	;@5BF1D
	jmp	@@29	;@5BF20
@@27:	push	word ptr [bp+0Ah]	;@5BF23
	mov	es, word ptr ds:[65DEh]	;@5BF26
	push	word ptr es:[si+8]	;@5BF2A
	call	MERGE_DECLARED_TYPES	;@5BF2E
	mov	es, word ptr ds:[65DEh]	;@5BF31
	mov	word ptr es:[si+8], ax	;@5BF35
	jmp	short @@29	;@5BF39
@@28:	push	di	;@5BF3B
	push	word ptr ds:[8810h]	;@5BF3C
	mov	al, byte ptr [bp+0Eh]	;@5BF40
	push	ax	;@5BF43
	push	word ptr [bp+0Ch]	;@5BF44
	push	word ptr [bp+0Ah]	;@5BF47
	push	word ptr [bp+8]	;@5BF4A
	push	word ptr [bp+6]	;@5BF4D
	call	DECLARE_GLOBAL_VARIABLE	;@5BF50
	mov	si, ax	;@5BF53
	push	ds	;@5BF55
	mov	ax, 65DEh	;@5BF56
	push	ax	;@5BF59
	mov	ax, 10h	;@5BF5A
	push	ax	;@5BF5D
	call	far ptr PM_0BF85	;@5BF5E
	mov	word ptr [bp-2], ax	;@5BF63
	push	word ptr ds:[65DEh]	;@5BF66
	push	word ptr [bp-2]	;@5BF6A
	xor	ax, ax	;@5BF6D
	push	ax	;@5BF6F
	mov	ax, 10h	;@5BF70
	push	ax	;@5BF73
	call	far ptr PM_0AA35	;@5BF74
	mov	bx, word ptr [bp-2]	;@5BF79
	mov	es, word ptr ds:[65DEh]	;@5BF7C
	mov	word ptr es:[bx+8], si	;@5BF80
	mov	byte ptr es:[bx+5], 2	;@5BF84
	mov	word ptr es:[bx+2], di	;@5BF89
	mov	ax, word ptr es:[si+6]	;@5BF8D
	mov	word ptr es:[bx+6], ax	;@5BF91
	mov	bx, word ptr [bp+10h]	;@5BF95
	mov	es, word ptr ds:[7A46h]	;@5BF98
	mov	ax, word ptr es:[bx+6]	;@5BF9C
	mov	es, word ptr ds:[65DEh]	;@5BFA0
	mov	bx, word ptr [bp-2]	;@5BFA4
	mov	word ptr es:[bx], ax	;@5BFA7
	mov	bx, word ptr [bp+10h]	;@5BFAA
	mov	es, word ptr ds:[7A46h]	;@5BFAD
	mov	ax, word ptr [bp-2]	;@5BFB1
	mov	word ptr es:[bx+6], ax	;@5BFB4
@@29:	jmp	@@41	;@5BFB8
@@30:	or	si, si	;@5BFBB
	je	@@31	;@5BFBD
	push	di	;@5BFBF
	call	REPORT_MULTIPLE_DECLARATION	;@5BFC0
	jmp	@@41	;@5BFC3
@@31:	mov	ax, word ptr [bp+10h]	;@5BFC6
	cmp	ax, word ptr ds:[8810h]	;@5BFC9
	je	@@32	;@5BFCD
	jmp	@@38	;@5BFCF
@@32:	push	ds	;@5BFD2
	mov	ax, 65DEh	;@5BFD3
	push	ax	;@5BFD6
	mov	ax, 10h	;@5BFD7
	push	ax	;@5BFDA
	call	far ptr PM_0BF85	;@5BFDB
	mov	si, ax	;@5BFE0
	push	word ptr ds:[65DEh]	;@5BFE2
	push	si	;@5BFE6
	xor	ax, ax	;@5BFE7
	push	ax	;@5BFE9
	mov	ax, 10h	;@5BFEA
	push	ax	;@5BFED
	call	far ptr PM_0AA35	;@5BFEE
	or	di, di	;@5BFF3
	je	@@33	;@5BFF5
	mov	es, word ptr ds:[7A4Eh]	;@5BFF7
	mov	ax, word ptr es:[di]	;@5BFFB
	mov	es, word ptr ds:[65DEh]	;@5BFFE
	mov	word ptr es:[si], ax	;@5C002
	mov	es, word ptr ds:[7A4Eh]	;@5C005
	mov	word ptr es:[di], si	;@5C009
	jmp	short @@34	;@5C00C
@@33:	mov	es, word ptr ds:[65DEh]	;@5C00E
	mov	ax, word ptr ds:[880Eh]	;@5C012
	mov	word ptr es:[si], ax	;@5C015
	mov	word ptr ds:[880Eh], si	;@5C018
@@34:	mov	es, word ptr ds:[65DEh]	;@5C01C
	mov	al, byte ptr [bp+0Ch]	;@5C020
	mov	byte ptr es:[si+5], al	;@5C023
	mov	ax, word ptr [bp+0Ah]	;@5C027
	mov	word ptr es:[si+8], ax	;@5C02A
	mov	word ptr es:[si+2], di	;@5C02E
	mov	al, byte ptr [bp+0Eh]	;@5C032
	mov	byte ptr es:[si+4], al	;@5C035
	mov	ax, word ptr [bp+8]	;@5C039
	mov	word ptr es:[si+0Ch], ax	;@5C03C
	mov	ax, 200h	;@5C040
	or	ax, word ptr [bp+6]	;@5C043
	mov	word ptr es:[si+6], ax	;@5C046
	cmp	word ptr [bp-4], 0	;@5C04A
	jne	@@35	;@5C04E
	mov	bx, word ptr es:[si+8]	;@5C050
	mov	es, word ptr ds:[65B6h]	;@5C054
	cmp	byte ptr es:[bx], 12h	;@5C058
	jne	@@35	;@5C05C
	mov	es, word ptr ds:[65DEh]	;@5C05E
	mov	ax, word ptr ds:[8880h]	;@5C062
	mov	word ptr es:[si+0Ch], ax	;@5C065
@@35:	mov	bx, word ptr [bp+0Ch]	;@5C069
	dec	bx	;@5C06C
	cmp	bx, 9	;@5C06D
	ja	@@37	;@5C070
	shl	bx, 1	;@5C072
	jmp	word ptr cs:[bx+5A3h]	;@5C074
	mov	es, word ptr ds:[65DEh]	;@5C079
	db	26h, 81h, 4Ch, 6, 40h, 0	; or word ptr es:[si+6], 40h	;@5C07D
	jmp	@@41	;@5C083
	jmp	short @@36	;@5C086
	cmp	word ptr [bp-4], 0	;@5C088
	je	@@37	;@5C08C
	mov	es, word ptr ds:[65DEh]	;@5C08E
	mov	word ptr es:[si+0Ch], 0FFFFh	;@5C092
	jmp	@@41	;@5C098
@@36:	mov	es, word ptr ds:[65DEh]	;@5C09B
	or	word ptr es:[si+6], 0C0h	;@5C09F
	jmp	@@41	;@5C0A5
@@37:	jmp	@@41	;@5C0A8
@@38:	push	ds	;@5C0AB
	mov	ax, 65DEh	;@5C0AC
	push	ax	;@5C0AF
	mov	ax, 10h	;@5C0B0
	push	ax	;@5C0B3
	call	far ptr PM_0BF85	;@5C0B4
	mov	si, ax	;@5C0B9
	push	word ptr ds:[65DEh]	;@5C0BB
	push	si	;@5C0BF
	xor	ax, ax	;@5C0C0
	push	ax	;@5C0C2
	mov	ax, 10h	;@5C0C3
	push	ax	;@5C0C6
	call	far ptr PM_0AA35	;@5C0C7
	mov	bx, word ptr [bp+10h]	;@5C0CC
	mov	es, word ptr ds:[7A46h]	;@5C0CF
	mov	ax, word ptr es:[bx+6]	;@5C0D3
	mov	es, word ptr ds:[65DEh]	;@5C0D7
	mov	word ptr es:[si], ax	;@5C0DB
	mov	es, word ptr ds:[7A46h]	;@5C0DE
	mov	word ptr es:[bx+6], si	;@5C0E2
	mov	es, word ptr ds:[65DEh]	;@5C0E6
	mov	al, byte ptr [bp+0Ch]	;@5C0EA
	mov	byte ptr es:[si+5], al	;@5C0ED
	mov	ax, word ptr [bp+0Ah]	;@5C0F1
	mov	word ptr es:[si+8], ax	;@5C0F4
	mov	word ptr es:[si+2], di	;@5C0F8
	mov	ax, word ptr [bp+8]	;@5C0FC
	mov	word ptr es:[si+0Ch], ax	;@5C0FF
	mov	ax, word ptr [bp+6]	;@5C103
	mov	word ptr es:[si+6], ax	;@5C106
	mov	al, byte ptr [bp+0Eh]	;@5C10A
	mov	byte ptr es:[si+4], al	;@5C10D
	mov	ax, word ptr [bp+0Ch]	;@5C111
	cmp	ax, 4	;@5C114
	je	@@40	;@5C117
	cmp	ax, 8	;@5C119
	je	@@39	;@5C11C
	cmp	ax, 9	;@5C11E
	je	@@39	;@5C121
	jmp	short @@41	;@5C123
@@39:	mov	es, word ptr ds:[65DEh]	;@5C125
	or	word ptr es:[si+6], 80h	;@5C129
@@40:	mov	es, word ptr ds:[65DEh]	;@5C12F
	db	26h, 81h, 4Ch, 6, 40h, 0	; or word ptr es:[si+6], 40h	;@5C133
@@41:	db	8Bh, 0C6h	; mov ax, si	;@5C139
	pop	di	;@5C13B
	pop	si	;@5C13C
	mov	sp, bp	;@5C13D
	pop	bp	;@5C13F
	retf	0Eh	;@5C140
	db	0FBh, 4, 0E8h, 4, 0D9h, 4, 8, 5, 8, 5, 8, 5, 0E6h, 4, 0FBh, 4	;@5C143
	db	0FBh, 4, 0E6h, 4
DECLARE_GLOBAL_VARIABLE:	inc	bp	;@5C157
	push	bp	;@5C158
	mov	bp, sp	;@5C159
	sub	sp, 4	;@5C15B
	push	si	;@5C15E
	push	di	;@5C15F
	mov	di, word ptr [bp+10h]	;@5C160
	mov	ax, word ptr [bp+4]	;@5C163
	and	ax, 10h	;@5C166
	mov	word ptr [bp-4], ax	;@5C169
	mov	word ptr [bp-2], 0	;@5C16C
	mov	es, word ptr ds:[7A4Eh]	;@5C171
	mov	si, word ptr es:[di]	;@5C175
	jmp	short @@3	;@5C178
@@1:	mov	es, word ptr ds:[65DEh]	;@5C17A
	mov	al, byte ptr es:[si+4]	;@5C17E
	cmp	al, byte ptr [bp+0Ch]	;@5C182
	jne	@@2	;@5C185
	mov	es, word ptr ds:[65DEh]	;@5C187
	cmp	byte ptr es:[si+5], 8	;@5C18B
	jne	@@4	;@5C190
@@2:	mov	word ptr [bp-2], si	;@5C192
	mov	es, word ptr ds:[65DEh]	;@5C195
	mov	si, word ptr es:[si]	;@5C199
@@3:	or	si, si	;@5C19C
	jne	@@1	;@5C19E
@@4:	or	si, si	;@5C1A0
	jne	@@5	;@5C1A2
	jmp	@@11	;@5C1A4
@@5:	mov	es, word ptr ds:[65DEh]	;@5C1A7
	cmp	byte ptr es:[si+5], 0Ah	;@5C1AB
	jne	@@6	;@5C1B0
	cmp	word ptr es:[si+8], 0	;@5C1B2
	jne	@@9	;@5C1B7
	mov	ax, word ptr [bp+8]	;@5C1B9
	mov	word ptr es:[si+8], ax	;@5C1BC
	jmp	@@17	;@5C1C0
@@6:	mov	es, word ptr ds:[65DEh]	;@5C1C3
	cmp	byte ptr es:[si+5], 2	;@5C1C7
	je	@@7	;@5C1CC
	cmp	byte ptr es:[si+5], 3	;@5C1CE
	je	@@7	;@5C1D3
	cmp	byte ptr es:[si+5], 1	;@5C1D5
	je	@@7	;@5C1DA
	jmp	short @@8	;@5C1DC
@@7:	cmp	word ptr [bp-4], 0	;@5C1DE
	je	@@9	;@5C1E2
	mov	es, word ptr ds:[65DEh]	;@5C1E4
	cmp	byte ptr es:[si+5], 2	;@5C1E8
	jne	@@9	;@5C1ED
	cmp	word ptr es:[si+0Ch], -1	;@5C1EF
	je	@@9	;@5C1F4
@@8:	push	di	;@5C1F6
	call	REPORT_MULTIPLE_DECLARATION	;@5C1F7
@@9:	mov	es, word ptr ds:[65DEh]	;@5C1FA
	mov	ax, word ptr [bp+4]	;@5C1FE
	or	word ptr es:[si+6], ax	;@5C201
	push	word ptr es:[si+8]	;@5C205
	push	word ptr [bp+8]	;@5C209
	mov	al, 0	;@5C20C
	push	ax	;@5C20E
	call	far ptr PM_0C156	;@5C20F
	or	ax, ax	;@5C214
	jne	@@10	;@5C216
	mov	word ptr ds:[616Ah], 0	;@5C218
	push	di	;@5C21E
	call	far ptr PM_0AECA	;@5C21F
	push	dx	;@5C224
	push	ax	;@5C225
	mov	ax, 41h	;@5C226
	push	ax	;@5C229
	call	far ptr PM_0061D	;@5C22A
	add	sp, 6	;@5C22F
	jmp	@@17	;@5C232
@@10:	push	word ptr [bp+8]	;@5C235
	mov	es, word ptr ds:[65DEh]	;@5C238
	push	word ptr es:[si+8]	;@5C23C
	call	MERGE_DECLARED_TYPES	;@5C240
	mov	es, word ptr ds:[65DEh]	;@5C243
	mov	word ptr es:[si+8], ax	;@5C247
	jmp	@@17	;@5C24B
	db	0E9h, 90h, 0	;@5C24E
@@11:	push	ds	;@5C251
	mov	ax, 65DEh	;@5C252
	push	ax	;@5C255
	mov	ax, 10h	;@5C256
	push	ax	;@5C259
	call	far ptr PM_0BF85	;@5C25A
	mov	si, ax	;@5C25F
	push	word ptr ds:[65DEh]	;@5C261
	push	si	;@5C265
	xor	ax, ax	;@5C266
	push	ax	;@5C268
	mov	ax, 10h	;@5C269
	push	ax	;@5C26C
	call	far ptr PM_0AA35	;@5C26D
	cmp	word ptr [bp-2], 0	;@5C272
	jne	@@12	;@5C276
	mov	es, word ptr ds:[7A4Eh]	;@5C278
	mov	word ptr es:[di], si	;@5C27C
	jmp	short @@13	;@5C27F
@@12:	mov	es, word ptr ds:[65DEh]	;@5C281
	mov	bx, word ptr [bp-2]	;@5C285
	mov	word ptr es:[bx], si	;@5C288
@@13:	mov	es, word ptr ds:[65DEh]	;@5C28B
	mov	byte ptr es:[si+5], 2	;@5C28F
	mov	ax, word ptr [bp+8]	;@5C294
	mov	word ptr es:[si+8], ax	;@5C297
	mov	word ptr es:[si+2], di	;@5C29B
	mov	al, byte ptr [bp+0Ch]	;@5C29F
	mov	byte ptr es:[si+4], al	;@5C2A2
	mov	ax, word ptr [bp+4]	;@5C2A6
	mov	word ptr es:[si+6], ax	;@5C2A9
	cmp	word ptr [bp-4], 0	;@5C2AD
	je	@@14	;@5C2B1
	mov	word ptr es:[si+0Ch], 0FFFFh	;@5C2B3
	jmp	short @@17	;@5C2B9
@@14:	mov	es, word ptr ds:[65DEh]	;@5C2BB
	mov	bx, word ptr es:[si+8]	;@5C2BF
	mov	es, word ptr ds:[65B6h]	;@5C2C3
	cmp	byte ptr es:[bx], 12h	;@5C2C7
	jne	@@15	;@5C2CB
	mov	es, word ptr ds:[65DEh]	;@5C2CD
	mov	ax, word ptr ds:[8880h]	;@5C2D1
	jmp	short @@16	;@5C2D4
@@15:	mov	es, word ptr ds:[65DEh]	;@5C2D6
	mov	ax, word ptr [bp+6]	;@5C2DA
@@16:	mov	word ptr es:[si+0Ch], ax	;@5C2DD
@@17:	mov	ax, si	;@5C2E1
	pop	di	;@5C2E3
	pop	si	;@5C2E4
	mov	sp, bp	;@5C2E5
	pop	bp	;@5C2E7
	dec	bp	;@5C2E8
	ret	0Eh	;@5C2E9
REPORT_MULTIPLE_DECLARATION:	inc	bp	;@5C2EC
	push	bp	;@5C2ED
	mov	bp, sp	;@5C2EE
	mov	word ptr ds:[616Ah], 0	;@5C2F0
	push	word ptr [bp+4]	;@5C2F6
	call	far ptr PM_0AECA	;@5C2F9
	push	dx	;@5C2FE
	push	ax	;@5C2FF
	mov	ax, 0ADh	;@5C300
	push	ax	;@5C303
	call	far ptr PM_0061D	;@5C304
	add	sp, 6	;@5C309
	pop	bp	;@5C30C
	dec	bp	;@5C30D
	ret	2	;@5C30E
WARN_UNUSED_SYMBOLS_O131:	push	bp	;@5C311
	mov	bp, sp	;@5C312
	push	si	;@5C314
	push	di	;@5C315
	mov	di, word ptr [bp+6]	;@5C316
	mov	es, word ptr ds:[7A46h]	;@5C319
	mov	si, word ptr es:[di+6]	;@5C31D
	jmp	@@11	;@5C321
@@1:	mov	es, word ptr ds:[65DEh]	;@5C324
	cmp	word ptr es:[si+2], 0	;@5C328
	jne	@@2	;@5C32D
	jmp	@@10	;@5C32F
@@2:	mov	es, word ptr ds:[65DEh]	;@5C332
	cmp	byte ptr es:[si+5], 0Bh	;@5C336
	jne	@@5	;@5C33B
	mov	bx, word ptr es:[si+8]	;@5C33D
	mov	es, word ptr ds:[65B6h]	;@5C341
	cmp	byte ptr es:[bx], 15h	;@5C345
	jne	@@3	;@5C349
	jmp	@@10	;@5C34B
@@3:	mov	es, word ptr ds:[65DEh]	;@5C34E
	mov	bx, word ptr es:[si+8]	;@5C352
	mov	es, word ptr ds:[65B6h]	;@5C356
	cmp	word ptr es:[bx+3], 0	;@5C35A
	je	@@4	;@5C35F
	jmp	@@10	;@5C361
@@4:	mov	word ptr ds:[616Ah], 0	;@5C364
	mov	es, word ptr ds:[65DEh]	;@5C36A
	push	word ptr es:[si+2]	;@5C36E
	call	far ptr PM_0AECA	;@5C372
	push	dx	;@5C377
	push	ax	;@5C378
	mov	ax, 17Fh	;@5C379
	push	ax	;@5C37C
	call	far ptr PM_0067F	;@5C37D
	add	sp, 6	;@5C382
	jmp	@@10	;@5C385
@@5:	mov	es, word ptr ds:[65DEh]	;@5C388
	cmp	byte ptr es:[si+5], 2	;@5C38C
	jne	@@6	;@5C391
	jmp	@@10	;@5C393
@@6:	cmp	word ptr es:[si+2], 0	;@5C396
	jne	@@7	;@5C39B
	jmp	@@10	;@5C39D
@@7:	mov	ax, word ptr es:[si+6]	;@5C3A0
	and	ax, 0C0h	;@5C3A4
	cmp	ax, 40h	;@5C3A7
	jne	@@9	;@5C3AA
	cmp	byte ptr es:[si+5], 6	;@5C3AC
	jne	@@8	;@5C3B1
	mov	al, byte ptr ds:[79FBh]	;@5C3B3
	cbw	;@5C3B6
	or	ax, ax	;@5C3B7
	jne	@@10	;@5C3B9
	mov	word ptr ds:[616Ah], 0	;@5C3BB
	push	word ptr es:[si+2]	;@5C3C1
	call	far ptr PM_0AECA	;@5C3C5
	push	dx	;@5C3CA
	push	ax	;@5C3CB
	mov	ax, 163h	;@5C3CC
	push	ax	;@5C3CF
	call	far ptr PM_0067F	;@5C3D0
	add	sp, 6	;@5C3D5
	jmp	short @@10	;@5C3D8
@@8:	mov	es, word ptr ds:[65DEh]	;@5C3DA
	cmp	byte ptr es:[si+4], 1	;@5C3DE
	je	@@10	;@5C3E3
	mov	word ptr ds:[616Ah], 0	;@5C3E5
	push	word ptr es:[si+2]	;@5C3EB
	call	far ptr PM_0AECA	;@5C3EF
	push	dx	;@5C3F4
	push	ax	;@5C3F5
	mov	ax, 173h	;@5C3F6
	push	ax	;@5C3F9
	call	far ptr PM_0067F	;@5C3FA
	add	sp, 6	;@5C3FF
	jmp	short @@10	;@5C402
@@9:	mov	es, word ptr ds:[65DEh]	;@5C404
	test	word ptr es:[si+6], 0C0h	;@5C408
	jne	@@10	;@5C40E
	mov	word ptr ds:[616Ah], 0	;@5C410
	push	word ptr es:[si+2]	;@5C416
	call	far ptr PM_0AECA	;@5C41A
	push	dx	;@5C41F
	push	ax	;@5C420
	mov	ax, 17Ch	;@5C421
	push	ax	;@5C424
	call	far ptr PM_0067F	;@5C425
	add	sp, 6	;@5C42A
@@10:	mov	es, word ptr ds:[65DEh]	;@5C42D
	mov	si, word ptr es:[si]	;@5C431
@@11:	or	si, si	;@5C434
	je	@@12	;@5C436
	jmp	@@1	;@5C438
@@12:	pop	di	;@5C43B
	pop	si	;@5C43C
	pop	bp	;@5C43D
	retf	2	;@5C43E
MERGE_DECLARED_TYPES:	inc	bp	;@5C441
	push	bp	;@5C442
	mov	bp, sp	;@5C443
	push	si	;@5C445
	push	di	;@5C446
	mov	si, word ptr [bp+6]	;@5C447
	mov	di, word ptr [bp+4]	;@5C44A
	mov	es, word ptr ds:[65B6h]	;@5C44D
	cmp	byte ptr es:[si], 12h	;@5C451
	jne	@@3	;@5C455
	cmp	word ptr es:[si+5], 0	;@5C457
	jne	@@2	;@5C45C
	cmp	word ptr es:[di+5], 0	;@5C45E
	jne	@@1	;@5C463
	test	byte ptr es:[di+8], 8	;@5C465
	jne	@@2	;@5C46A
@@1:	mov	ax, di	;@5C46C
	jmp	short @@6	;@5C46E
@@2:	jmp	short @@5	;@5C470
@@3:	mov	es, word ptr ds:[65B6h]	;@5C472
	cmp	byte ptr es:[si], 11h	;@5C476
	jne	@@5	;@5C47A
	mov	ax, word ptr es:[si+3]	;@5C47C
	or	ax, word ptr es:[si+5]	;@5C480
	jne	@@4	;@5C484
	mov	ax, di	;@5C486
	jmp	short @@6	;@5C488
@@4:	jmp	short @@5	;@5C48A
@@5:	mov	ax, si	;@5C48C
@@6:	pop	di	;@5C48E
	pop	si	;@5C48F
	pop	bp	;@5C490
	dec	bp	;@5C491
	ret	4	;@5C492
LOOKUP_MEMBER_O131:	push	bp	;@5C495
	mov	bp, sp	;@5C496
	dec	sp	;@5C498
	dec	sp	;@5C499
	push	si	;@5C49A
	push	di	;@5C49B
	cmp	word ptr [bp+6], 0	;@5C49C
	je	@@4	;@5C4A0
	mov	bx, word ptr [bp+6]	;@5C4A2
	mov	es, word ptr ds:[65B6h]	;@5C4A5
	mov	si, word ptr es:[bx+5]	;@5C4A9
	jmp	short @@2	;@5C4AD
@@1:	mov	es, word ptr ds:[7AC0h]	;@5C4AF
	mov	ax, word ptr es:[si+2]	;@5C4B3
	cmp	ax, word ptr [bp+0Ah]	;@5C4B7
	je	@@3	;@5C4BA
	mov	es, word ptr ds:[7AC0h]	;@5C4BC
	mov	si, word ptr es:[si]	;@5C4C0
@@2:	or	si, si	;@5C4C3
	jne	@@1	;@5C4C5
@@3:	mov	ax, si	;@5C4C7
	jmp	short @@9	;@5C4C9
@@4:	mov	word ptr [bp-2], 0	;@5C4CB
	mov	di, word ptr [bp+8]	;@5C4D0
	jmp	short @@7	;@5C4D3
@@5:	push	di	;@5C4D5
	push	word ptr [bp+0Ah]	;@5C4D6
	push	ss	;@5C4D9
	lea	ax, [bp-2]	;@5C4DA
	push	ax	;@5C4DD
	call	FIND_MEMBER_IN_SCOPE	;@5C4DE
	or	ax, ax	;@5C4E1
	jne	@@6	;@5C4E3
	jmp	short @@8	;@5C4E5
@@6:	mov	es, word ptr ds:[7A46h]	;@5C4E7
	mov	di, word ptr es:[di+4]	;@5C4EB
@@7:	or	di, di	;@5C4EF
	jne	@@5	;@5C4F1
	push	word ptr ds:[8810h]	;@5C4F3
	push	word ptr [bp+0Ah]	;@5C4F7
	push	ss	;@5C4FA
	lea	ax, [bp-2]	;@5C4FB
	push	ax	;@5C4FE
	call	FIND_MEMBER_IN_SCOPE	;@5C4FF
	or	ax, ax	;@5C502
	jne	@@8	;@5C504
	jmp	short @@8	;@5C506
@@8:	mov	ax, word ptr [bp-2]	;@5C508
@@9:	pop	di	;@5C50B
	pop	si	;@5C50C
	mov	sp, bp	;@5C50D
	pop	bp	;@5C50F
	retf	6	;@5C510
FIND_MEMBER_IN_STRUCT:	inc	bp	;@5C513
	push	bp	;@5C514
	mov	bp, sp	;@5C515
	push	si	;@5C517
	push	di	;@5C518
	mov	di, word ptr [bp+8]	;@5C519
	mov	bx, word ptr [bp+0Ah]	;@5C51C
	mov	es, word ptr ds:[65DEh]	;@5C51F
	mov	bx, word ptr es:[bx+8]	;@5C523
	mov	es, word ptr ds:[65B6h]	;@5C527
	mov	si, word ptr es:[bx+5]	;@5C52B
	jmp	short @@5	;@5C52F
@@1:	mov	es, word ptr ds:[7AC0h]	;@5C531
	cmp	word ptr es:[si+2], di	;@5C535
	jne	@@4	;@5C539
	les	bx, dword ptr [bp+4]	;@5C53B
	cmp	word ptr es:[bx], 0	;@5C53E
	jne	@@2	;@5C542
	mov	word ptr es:[bx], si	;@5C544
	jmp	short @@6	;@5C547
@@2:	les	bx, dword ptr [bp+4]	;@5C549
	mov	bx, word ptr es:[bx]	;@5C54C
	mov	es, word ptr ds:[7AC0h]	;@5C54F
	mov	ax, word ptr es:[bx+4]	;@5C553
	cmp	ax, word ptr es:[si+4]	;@5C557
	jne	@@3	;@5C55B
	les	bx, dword ptr [bp+4]	;@5C55D
	mov	bx, word ptr es:[bx]	;@5C560
	mov	es, word ptr ds:[7AC0h]	;@5C563
	push	word ptr es:[bx+9]	;@5C567
	push	word ptr es:[si+9]	;@5C56B
	mov	al, 0	;@5C56F
	push	ax	;@5C571
	call	far ptr PM_0C156	;@5C572
	or	ax, ax	;@5C577
	jne	@@4	;@5C579
@@3:	xor	ax, ax	;@5C57B
	jmp	short @@7	;@5C57D
@@4:	mov	es, word ptr ds:[7AC0h]	;@5C57F
	mov	si, word ptr es:[si]	;@5C583
@@5:	or	si, si	;@5C586
	jne	@@1	;@5C588
@@6:	mov	ax, 1	;@5C58A
@@7:	pop	di	;@5C58D
	pop	si	;@5C58E
	pop	bp	;@5C58F
	dec	bp	;@5C590
	ret	8	;@5C591
FIND_MEMBER_IN_SCOPE:	inc	bp	;@5C594
	push	bp	;@5C595
	mov	bp, sp	;@5C596
	sub	sp, 4	;@5C598
	push	si	;@5C59B
	push	di	;@5C59C
	mov	ax, word ptr [bp+0Ah]	;@5C59D
	cmp	ax, word ptr ds:[8810h]	;@5C5A0
	je	@@1	;@5C5A4
	jmp	@@12	;@5C5A6
@@1:	mov	word ptr [bp-4], 0	;@5C5A9
	jmp	short @@8	;@5C5AE
@@2:	mov	bx, word ptr [bp-4]	;@5C5B0
	shl	bx, 1	;@5C5B3
	mov	di, word ptr [bx+7AC8h]	;@5C5B5
	jmp	short @@7	;@5C5B9
@@3:	mov	es, word ptr ds:[7A4Eh]	;@5C5BB
	mov	si, word ptr es:[di]	;@5C5BF
	jmp	short @@6	;@5C5C2
@@4:	mov	es, word ptr ds:[65DEh]	;@5C5C4
	cmp	byte ptr es:[si+5], 0Bh	;@5C5C8
	jne	@@5	;@5C5CD
	push	si	;@5C5CF
	push	word ptr [bp+8]	;@5C5D0
	push	word ptr [bp+6]	;@5C5D3
	push	word ptr [bp+4]	;@5C5D6
	call	FIND_MEMBER_IN_STRUCT	;@5C5D9
	or	ax, ax	;@5C5DC
	jne	@@5	;@5C5DE
	xor	ax, ax	;@5C5E0
	jmp	@@17	;@5C5E2
@@5:	mov	es, word ptr ds:[65DEh]	;@5C5E5
	mov	si, word ptr es:[si]	;@5C5E9
@@6:	or	si, si	;@5C5EC
	jne	@@4	;@5C5EE
	mov	es, word ptr ds:[7A56h]	;@5C5F0
	mov	di, word ptr es:[di]	;@5C5F4
@@7:	or	di, di	;@5C5F7
	jne	@@3	;@5C5F9
	inc	word ptr [bp-4]	;@5C5FB
@@8:	cmp	word ptr [bp-4], 400h	;@5C5FE
	jl	@@2	;@5C603
	mov	ax, word ptr ds:[880Eh]	;@5C605
	jmp	short @@11	;@5C608
@@9:	mov	bx, word ptr [bp-2]	;@5C60A
	mov	es, word ptr ds:[65DEh]	;@5C60D
	cmp	byte ptr es:[bx+5], 0Bh	;@5C611
	jne	@@10	;@5C616
	push	word ptr [bp-2]	;@5C618
	push	word ptr [bp+8]	;@5C61B
	push	word ptr [bp+6]	;@5C61E
	push	word ptr [bp+4]	;@5C621
	call	FIND_MEMBER_IN_STRUCT	;@5C624
	or	ax, ax	;@5C627
	jne	@@10	;@5C629
	xor	ax, ax	;@5C62B
	jmp	short @@17	;@5C62D
@@10:	mov	es, word ptr ds:[65DEh]	;@5C62F
	mov	bx, word ptr [bp-2]	;@5C633
	mov	ax, word ptr es:[bx]	;@5C636
@@11:	mov	word ptr [bp-2], ax	;@5C639
	cmp	word ptr [bp-2], 0	;@5C63C
	jne	@@9	;@5C640
	jmp	short @@16	;@5C642
@@12:	mov	bx, word ptr [bp+0Ah]	;@5C644
	mov	es, word ptr ds:[7A46h]	;@5C647
	mov	ax, word ptr es:[bx+6]	;@5C64B
	jmp	short @@15	;@5C64F
@@13:	mov	bx, word ptr [bp-2]	;@5C651
	mov	es, word ptr ds:[65DEh]	;@5C654
	cmp	byte ptr es:[bx+5], 0Bh	;@5C658
	jne	@@14	;@5C65D
	push	word ptr [bp-2]	;@5C65F
	push	word ptr [bp+8]	;@5C662
	push	word ptr [bp+6]	;@5C665
	push	word ptr [bp+4]	;@5C668
	call	FIND_MEMBER_IN_STRUCT	;@5C66B
	or	ax, ax	;@5C66E
	jne	@@14	;@5C670
	xor	ax, ax	;@5C672
	jmp	short @@17	;@5C674
@@14:	mov	es, word ptr ds:[65DEh]	;@5C676
	mov	bx, word ptr [bp-2]	;@5C67A
	mov	ax, word ptr es:[bx]	;@5C67D
@@15:	mov	word ptr [bp-2], ax	;@5C680
	cmp	word ptr [bp-2], 0	;@5C683
	jne	@@13	;@5C687
@@16:	mov	ax, 1	;@5C689
@@17:	pop	di	;@5C68C
	pop	si	;@5C68D
	mov	sp, bp	;@5C68E
	pop	bp	;@5C690
	dec	bp	;@5C691
	ret	8	;@5C692
ADD_STRUCT_MEMBER_O131:	push	bp	;@5C695
	mov	bp, sp	;@5C696
	push	si	;@5C698
	push	di	;@5C699
	mov	si, word ptr [bp+10h]	;@5C69A
	or	si, si	;@5C69D
	je	@@3	;@5C69F
@@1:	mov	es, word ptr ds:[7AC0h]	;@5C6A1
	mov	ax, word ptr es:[si+2]	;@5C6A5
	cmp	ax, word ptr [bp+12h]	;@5C6A9
	jne	@@2	;@5C6AC
	push	word ptr [bp+12h]	;@5C6AE
	call	REPORT_MULTIPLE_DECLARATION	;@5C6B1
	mov	ax, si	;@5C6B4
	jmp	short @@6	;@5C6B6
@@2:	mov	es, word ptr ds:[7AC0h]	;@5C6B8
	cmp	word ptr es:[si], 0	;@5C6BC
	je	@@3	;@5C6C0
	mov	es, word ptr ds:[7AC0h]	;@5C6C2
	mov	si, word ptr es:[si]	;@5C6C6
	jmp	@@1	;@5C6C9
@@3:	push	ds	;@5C6CB
	mov	ax, 7AC0h	;@5C6CC
	push	ax	;@5C6CF
	mov	ax, 0Bh	;@5C6D0
	push	ax	;@5C6D3
	call	far ptr PM_0BF85	;@5C6D4
	mov	di, ax	;@5C6D9
	or	si, si	;@5C6DB
	je	@@4	;@5C6DD
	mov	es, word ptr ds:[7AC0h]	;@5C6DF
	mov	word ptr es:[si], di	;@5C6E3
	jmp	short @@5	;@5C6E6
@@4:	mov	word ptr [bp+10h], di	;@5C6E8
@@5:	mov	es, word ptr ds:[7AC0h]	;@5C6EB
	mov	word ptr es:[di], 0	;@5C6EF
	mov	ax, word ptr [bp+12h]	;@5C6F4
	mov	word ptr es:[di+2], ax	;@5C6F7
	mov	ax, word ptr [bp+0Ch]	;@5C6FB
	mov	word ptr es:[di+4], ax	;@5C6FE
	mov	al, byte ptr [bp+0Ah]	;@5C702
	mov	byte ptr es:[di+6], al	;@5C705
	mov	al, byte ptr [bp+8]	;@5C709
	mov	byte ptr es:[di+7], al	;@5C70C
	mov	ax, word ptr [bp+0Eh]	;@5C710
	mov	word ptr es:[di+9], ax	;@5C713
	mov	al, byte ptr [bp+6]	;@5C717
	mov	byte ptr es:[di+8], al	;@5C71A
	mov	ax, word ptr [bp+10h]	;@5C71E
@@6:	pop	di	;@5C721
	pop	si	;@5C722
	pop	bp	;@5C723
	retf	0Eh	;@5C724
BUILD_SYMBOL_OPERAND_O131:	push	bp	;@5C727
	mov	bp, sp	;@5C728
	dec	sp	;@5C72A
	dec	sp	;@5C72B
	push	si	;@5C72C
	push	di	;@5C72D
	push	word ptr [bp+0Ah]	;@5C72E
	push	word ptr [bp+8]	;@5C731
	mov	al, byte ptr [bp+6]	;@5C734
	push	ax	;@5C737
	push	cs	;@5C738
	call	LOOKUP_SYMBOL_O131	;@5C739
	mov	si, ax	;@5C73C
	or	si, si	;@5C73E
	jne	@@1	;@5C740
	xor	ax, ax	;@5C742
	jmp	@@6	;@5C744
@@1:	mov	es, word ptr ds:[65DEh]	;@5C747
	mov	ax, word ptr es:[si+8]	;@5C74B
	mov	word ptr [bp-2], ax	;@5C74F
	mov	al, byte ptr es:[si+5]	;@5C752
	mov	ah, 0	;@5C756
	dec	ax	;@5C758
	mov	bx, ax	;@5C759
	cmp	bx, 9	;@5C75B
	jbe	@@2	;@5C75E
	jmp	@@4	;@5C760
@@2:	shl	bx, 1	;@5C763
	jmp	word ptr cs:[bx+0C70h]	;@5C765
	mov	ax, 4	;@5C76A
	push	ax	;@5C76D
	push	word ptr [bp-2]	;@5C76E
	push	si	;@5C771
	mov	es, word ptr ds:[65DEh]	;@5C772
	push	word ptr es:[si+0Eh]	;@5C776
	push	word ptr es:[si+6]	;@5C77A
	call	dword ptr ds:[82D8h]	;@5C77E
	mov	di, ax	;@5C782
	jmp	@@5	;@5C784
	mov	es, word ptr ds:[65DEh]	;@5C787
	cmp	word ptr es:[si+8], 0	;@5C78B
	jne	@@3	;@5C790
	mov	ax, 3	;@5C792
	push	ax	;@5C795
	call	far ptr PM_005D6	;@5C796
	inc	sp	;@5C79B
	inc	sp	;@5C79C
@@3:	mov	ax, 1	;@5C79D
	push	ax	;@5C7A0
	push	word ptr [bp-2]	;@5C7A1
	push	si	;@5C7A4
	xor	ax, ax	;@5C7A5
	push	ax	;@5C7A7
	mov	es, word ptr ds:[65DEh]	;@5C7A8
	push	word ptr es:[si+6]	;@5C7AC
	call	dword ptr ds:[82D8h]	;@5C7B0
	mov	di, ax	;@5C7B4
	jmp	short @@5	;@5C7B6
	mov	ax, 5	;@5C7B8
	push	ax	;@5C7BB
	push	word ptr [bp-2]	;@5C7BC
	push	si	;@5C7BF
	xor	ax, ax	;@5C7C0
	push	ax	;@5C7C2
	mov	es, word ptr ds:[65DEh]	;@5C7C3
	push	word ptr es:[si+6]	;@5C7C7
	call	dword ptr ds:[82D8h]	;@5C7CB
	mov	di, ax	;@5C7CF
	jmp	short @@5	;@5C7D1
	mov	ax, 5	;@5C7D3
	push	ax	;@5C7D6
	call	dword ptr ds:[8324h]	;@5C7D7
	push	ax	;@5C7DB
	mov	es, word ptr ds:[65DEh]	;@5C7DC
	mov	ax, word ptr es:[si+0Eh]	;@5C7E0
	cwd	;@5C7E4
	push	dx	;@5C7E5
	push	ax	;@5C7E6
	call	dword ptr ds:[82D0h]	;@5C7E7
	mov	di, ax	;@5C7EB
	jmp	short @@5	;@5C7ED
@@4:	mov	ax, 10h	;@5C7EF
	push	ax	;@5C7F2
	call	far ptr PM_0061D	;@5C7F3
	inc	sp	;@5C7F8
	inc	sp	;@5C7F9
	xor	ax, ax	;@5C7FA
	push	ax	;@5C7FC
	push	ax	;@5C7FD
	push	ax	;@5C7FE
	push	ax	;@5C7FF
	call	dword ptr ds:[82D4h]	;@5C800
	jmp	short @@6	;@5C804
@@5:	mov	ax, di	;@5C806
@@6:	pop	di	;@5C808
	pop	si	;@5C809
	mov	sp, bp	;@5C80A
	pop	bp	;@5C80C
	retf	6	;@5C80D
	db	0FDh, 0Bh, 0FDh, 0Bh, 0FDh, 0Bh, 0FDh, 0Bh, 18h, 0Ch, 18h, 0Ch	;@5C810
	db	0CAh, 0Bh, 4Fh, 0Ch, 33h, 0Ch, 0E7h, 0Bh
DECLARE_NAMED_GLOBAL_O131:	push	bp	;@5C824
	mov	bp, sp	;@5C825
	sub	sp, 4	;@5C827
	push	si	;@5C82A
	push	di	;@5C82B
	push	ds	;@5C82C
	push	word ptr [bp+8]	;@5C82D
	xor	ax, ax	;@5C830
	push	ax	;@5C832
	call	far ptr PM_0B6F0	;@5C833
	mov	word ptr [bp-2], ax	;@5C838
	push	word ptr [bp-2]	;@5C83B
	push	word ptr ds:[8810h]	;@5C83E
	mov	al, 0	;@5C842
	push	ax	;@5C844
	push	cs	;@5C845
	call	LOOKUP_SYMBOL_O131	;@5C846
	mov	si, ax	;@5C849
	or	si, si	;@5C84B
	je	@@1	;@5C84D
	mov	es, word ptr ds:[65DEh]	;@5C84F
	or	word ptr es:[si+6], 80h	;@5C853
	jmp	short @@6	;@5C859
@@1:	mov	di, 80h	;@5C85B
	mov	al, byte ptr ds:[1711h]	;@5C85E
	cbw	;@5C861
	or	ax, ax	;@5C862
	jne	@@2	;@5C864
	db	81h, 0CFh, 10h, 0	; or di, 10h	;@5C866
@@2:	db	83h, 7Eh, 6, 0	; cmp word ptr [bp+6], 0	;@5C86A
	je	@@3	;@5C86E
	or	di, 400h	;@5C870
@@3:	push	ds	;@5C874
	push	word ptr [bp+8]	;@5C875
	push	ds	;@5C878
	mov	ax, 35FEh	;@5C879
	push	ax	;@5C87C
	call	far ptr PM_0A709	;@5C87D
	or	ax, ax	;@5C882
	je	@@4	;@5C884
	mov	ax, word ptr ds:[7A04h]	;@5C886
	jmp	short @@5	;@5C889
@@4:	mov	ax, 6	;@5C88B
	push	ax	;@5C88E
	call	dword ptr ds:[8324h]	;@5C88F
@@5:	mov	word ptr [bp-4], ax	;@5C893
	push	word ptr [bp-2]	;@5C896
	push	word ptr ds:[8810h]	;@5C899
	mov	al, 0	;@5C89D
	push	ax	;@5C89F
	mov	ax, 2	;@5C8A0
	push	ax	;@5C8A3
	push	word ptr [bp-4]	;@5C8A4
	xor	ax, ax	;@5C8A7
	push	ax	;@5C8A9
	push	di	;@5C8AA
	push	cs	;@5C8AB
	call	DECLARE_SYMBOL_O131	;@5C8AC
	mov	si, ax	;@5C8AF
@@6:	mov	ax, si	;@5C8B1
	pop	di	;@5C8B3
	pop	si	;@5C8B4
	mov	sp, bp	;@5C8B5
	pop	bp	;@5C8B7
	retf	4	;@5C8B8
DECLARE_UNNAMED_SYMBOL_O131:	push	bp	;@5C8BB
	mov	bp, sp	;@5C8BC
	xor	ax, ax	;@5C8BE
	push	ax	;@5C8C0
	push	word ptr ds:[69B8h]	;@5C8C1
	mov	al, 0	;@5C8C5
	push	ax	;@5C8C7
	mov	ax, 5	;@5C8C8
	push	ax	;@5C8CB
	push	word ptr [bp+6]	;@5C8CC
	xor	ax, ax	;@5C8CF
	push	ax	;@5C8D1
	push	ax	;@5C8D2
	push	cs	;@5C8D3
	call	DECLARE_SYMBOL_O131	;@5C8D4
	pop	bp	;@5C8D7
	retf	2	;@5C8D8
WARN_USE_BEFORE_ASSIGN_O131:	push	bp	;@5C8DB
	mov	bp, sp	;@5C8DC
	push	si	;@5C8DE
	mov	si, word ptr [bp+6]	;@5C8DF
	mov	word ptr ds:[616Ah], 0	;@5C8E2
	mov	es, word ptr ds:[65DEh]	;@5C8E8
	push	word ptr es:[si+2]	;@5C8EC
	call	far ptr PM_0AECA	;@5C8F0
	push	dx	;@5C8F5
	push	ax	;@5C8F6
	mov	ax, 16Bh	;@5C8F7
	push	ax	;@5C8FA
	call	far ptr PM_0067F	;@5C8FB
	add	sp, 6	;@5C900
	pop	si	;@5C903
	pop	bp	;@5C904
	retf	2	;@5C905
SYMBOL_ELEMENT_KIND_O131:	push	bp	;@5C908
	mov	bp, sp	;@5C909
	push	si	;@5C90B
	push	di	;@5C90C
	mov	di, word ptr [bp+6]	;@5C90D
	mov	es, word ptr ds:[65DEh]	;@5C910
	mov	si, word ptr es:[di+8]	;@5C914
	jmp	short @@2	;@5C918
@@1:	mov	es, word ptr ds:[65B6h]	;@5C91A
	mov	si, word ptr es:[si+7]	;@5C91E
@@2:	mov	es, word ptr ds:[65B6h]	;@5C922
	cmp	byte ptr es:[si], 11h	;@5C926
	je	@@1	;@5C92A
	mov	al, byte ptr es:[si]	;@5C92C
	pop	di	;@5C92F
	pop	si	;@5C930
	pop	bp	;@5C931
	retf	2	;@5C932
SET_SYMBOL_FLAG_20_O131:	push	bp	;@5C935
	mov	bp, sp	;@5C936
	push	si	;@5C938
	mov	si, word ptr [bp+6]	;@5C939
	mov	es, word ptr ds:[65DEh]	;@5C93C
	db	26h, 81h, 4Ch, 6, 20h, 0	; or word ptr es:[si+6], 20h	;@5C940
	pop	si	;@5C946
	pop	bp	;@5C947
	retf	2	;@5C948
GET_SYMBOL_OFFSET_O131:	push	bp	;@5C94B
	mov	bp, sp	;@5C94C
	push	si	;@5C94E
	mov	si, word ptr [bp+6]	;@5C94F
	mov	es, word ptr ds:[65DEh]	;@5C952
	mov	ax, word ptr es:[si+0Eh]	;@5C956
	pop	si	;@5C95A
	pop	bp	;@5C95B
	retf	2	;@5C95C
GET_SYMBOL_SEGMENT_O131:	push	bp	;@5C95F
	mov	bp, sp	;@5C960
	push	si	;@5C962
	mov	si, word ptr [bp+6]	;@5C963
	mov	es, word ptr ds:[65DEh]	;@5C966
	mov	ax, word ptr es:[si+0Ch]	;@5C96A
	pop	si	;@5C96E
	pop	bp	;@5C96F
	retf	2	;@5C970
SET_SYMBOL_OFFSET_O131:	push	bp	;@5C973
	mov	bp, sp	;@5C974
	push	si	;@5C976
	mov	si, word ptr [bp+8]	;@5C977
	mov	es, word ptr ds:[65DEh]	;@5C97A
	mov	ax, word ptr [bp+6]	;@5C97E
	mov	word ptr es:[si+0Eh], ax	;@5C981
	pop	si	;@5C985
	pop	bp	;@5C986
	retf	4	;@5C987
SET_SYMBOL_SEGMENT_O131:	push	bp	;@5C98A
	mov	bp, sp	;@5C98B
	push	si	;@5C98D
	mov	si, word ptr [bp+8]	;@5C98E
	mov	es, word ptr ds:[65DEh]	;@5C991
	mov	ax, word ptr [bp+6]	;@5C995
	mov	word ptr es:[si+0Ch], ax	;@5C998
	pop	si	;@5C99C
	pop	bp	;@5C99D
	retf	4	;@5C99E
SET_SYMBOL_WORD_10_O131:	push	bp	;@5C9A1
	mov	bp, sp	;@5C9A2
	push	si	;@5C9A4
	mov	si, word ptr [bp+8]	;@5C9A5
	mov	es, word ptr ds:[65DEh]	;@5C9A8
	mov	ax, word ptr [bp+6]	;@5C9AC
	mov	word ptr es:[si+0Ah], ax	;@5C9AF
	pop	si	;@5C9B3
	pop	bp	;@5C9B4
	retf	4	;@5C9B5
GET_SYMBOL_KIND_O131:	push	bp	;@5C9B8
	mov	bp, sp	;@5C9B9
	push	si	;@5C9BB
	mov	si, word ptr [bp+6]	;@5C9BC
	mov	es, word ptr ds:[65DEh]	;@5C9BF
	mov	al, byte ptr es:[si+5]	;@5C9C3
	mov	ah, 0	;@5C9C7
	pop	si	;@5C9C9
	pop	bp	;@5C9CA
	retf	2	;@5C9CB
GET_SYMBOL_TYPE_O131:	push	bp	;@5C9CE
	mov	bp, sp	;@5C9CF
	push	si	;@5C9D1
	mov	si, word ptr [bp+6]	;@5C9D2
	mov	es, word ptr ds:[65DEh]	;@5C9D5
	mov	ax, word ptr es:[si+8]	;@5C9D9
	pop	si	;@5C9DD
	pop	bp	;@5C9DE
	retf	2	;@5C9DF
GET_SYMBOL_WORD_10_O131:	push	bp	;@5C9E2
	mov	bp, sp	;@5C9E3
	push	si	;@5C9E5
	mov	si, word ptr [bp+6]	;@5C9E6
	mov	es, word ptr ds:[65DEh]	;@5C9E9
	mov	ax, word ptr es:[si+0Ah]	;@5C9ED
	pop	si	;@5C9F1
	pop	bp	;@5C9F2
	retf	2	;@5C9F3
SET_SYMBOL_SEGMENT_FLAGGED_O131:	push	bp	;@5C9F6
	mov	bp, sp	;@5C9F7
	push	si	;@5C9F9
	mov	si, word ptr [bp+8]	;@5C9FA
	mov	es, word ptr ds:[65DEh]	;@5C9FD
	mov	ax, word ptr [bp+6]	;@5CA01
	mov	word ptr es:[si+0Ch], ax	;@5CA04
	or	word ptr es:[si+6], 1000h	;@5CA08
	pop	si	;@5CA0E
	pop	bp	;@5CA0F
	retf	4	;@5CA10
GET_STRING_LITERAL_SYMBOL_O131:	push	bp	;@5CA13
	mov	bp, sp	;@5CA14
	mov	ax, word ptr ds:[7A3Bh]	;@5CA16
	pop	bp	;@5CA19
	retf	;@5CA1A
O131	ends

G5CA1B	segment byte public 'CODE'
	db	0D7h, 3, 0C1h, 3, 7Bh, 3, 70h, 3, 60h, 3, 0E4h, 2, 0D9h, 2, 0C9h	;@5CA1B
	db	2, 27h, 0, 14h, 0, 0E0h, 7, 0D5h, 7, 67h, 7, 5Ch, 7, 0D0h, 6, 0BDh
	db	6, 8Dh, 6, 82h, 6, 72h, 6, 2Ah, 5, 17h, 5, 51h, 4, 3Eh, 4, 0F9h
	db	0Bh, 37h, 0Bh, 0D5h, 9, 88h, 8, 7Dh, 8, 5Dh, 8, 52h, 8, 33h, 8
	db	28h, 8, 5Eh, 0Dh, 53h, 0Dh, 0E0h, 0Ch, 96h, 0Ch, 56h, 0Ch, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0
G5CA1B	ends

O132	segment para public 'CODE'
	assume	cs:O132
PARSE_BLOCK_BODY_O132:	push	bp	;@5CA70
	mov	bp, sp	;@5CA71
	dec	sp	;@5CA73
	dec	sp	;@5CA74
	push	si	;@5CA75
	push	di	;@5CA76
	mov	di, word ptr ds:[69B8h]	;@5CA77
	xor	si, si	;@5CA7B
	mov	ax, word ptr ds:[60FDh]	;@5CA7D
	mov	word ptr [bp-2], ax	;@5CA80
	cmp	byte ptr ds:[7A19h], 0	;@5CA83
	je	@@1	;@5CA88
	mov	byte ptr ds:[7A19h], 0	;@5CA8A
	mov	ax, word ptr ds:[847Ch]	;@5CA8F
	jmp	short @@2	;@5CA92
@@1:	call	far ptr PM_0B746	;@5CA94
@@2:	push	ax	;@5CA99
	call	far ptr PM_0BFB0_3F8	;@5CA9A
	or	ax, ax	;@5CA9F
	je	@@7	;@5CAA1
	cmp	word ptr [bp+8], 0	;@5CAA3
	jne	@@3	;@5CAA7
	push	word ptr ds:[69B8h]	;@5CAA9
	call	far ptr PM_0C0C4	;@5CAAD
	mov	word ptr ds:[69B8h], ax	;@5CAB2
	mov	word ptr ds:[65B4h], ax	;@5CAB5
	mov	di, ax	;@5CAB8
	mov	word ptr [bp+8], 1	;@5CABA
	push	word ptr ds:[69B8h]	;@5CABF
	push	word ptr ds:[60FDh]	;@5CAC3
	call	far ptr PM_0C33A	;@5CAC7
	mov	si, ax	;@5CACC
	mov	word ptr ds:[60FDh], si	;@5CACE
	push	word ptr ds:[60F8h]	;@5CAD2
	push	si	;@5CAD6
	push	word ptr ds:[7A08h]	;@5CAD7
	call	far ptr PM_0C303	;@5CADB
@@3:	call	far ptr PM_0BFBA	;@5CAE0
	cmp	word ptr ds:[847Ch], 7	;@5CAE5
	je	@@4	;@5CAEA
	xor	ax, ax	;@5CAEC
	xor	dx, dx	;@5CAEE
	push	ax	;@5CAF0
	push	dx	;@5CAF1
	mov	ax, 1Fh	;@5CAF2
	push	ax	;@5CAF5
	call	far ptr PM_0BFD8	;@5CAF6
	add	sp, 6	;@5CAFB
@@4:	cmp	byte ptr ds:[7A19h], 0	;@5CAFE
	je	@@5	;@5CB03
	mov	byte ptr ds:[7A19h], 0	;@5CB05
	mov	ax, word ptr ds:[847Ch]	;@5CB0A
	jmp	short @@6	;@5CB0D
@@5:	call	far ptr PM_0B746	;@5CB0F
@@6:	push	ax	;@5CB14
	call	far ptr PM_0BFB0_3F8	;@5CB15
	or	ax, ax	;@5CB1A
	jne	@@3	;@5CB1C
@@7:	mov	ax, word ptr ds:[65BAh]	;@5CB1E
	mov	word ptr ds:[79F9h], ax	;@5CB21
	jmp	short @@10	;@5CB24
@@8:	mov	byte ptr ds:[7A19h], 1	;@5CB26
	push	ss	;@5CB2B
	lea	ax, [bp+6]	;@5CB2C
	push	ax	;@5CB2F
	call	PARSE_STATEMENT_C	;@5CB30
	mov	word ptr ds:[65BCh], 0	;@5CB33
	mov	ax, word ptr ds:[79F9h]	;@5CB39
	mov	word ptr ds:[65BAh], ax	;@5CB3C
	cmp	byte ptr ds:[7A19h], 0	;@5CB3F
	je	@@9	;@5CB44
	mov	byte ptr ds:[7A19h], 0	;@5CB46
	mov	ax, word ptr ds:[847Ch]	;@5CB4B
	jmp	short @@10	;@5CB4E
@@9:	call	far ptr PM_0B746	;@5CB50
@@10:	cmp	word ptr ds:[847Ch], 6	;@5CB55
	je	@@11	;@5CB5A
	cmp	word ptr ds:[847Ch], 0	;@5CB5C
	jne	@@8	;@5CB61
@@11:	mov	ax, word ptr ds:[79EFh]	;@5CB63
	mov	word ptr ds:[68DAh], ax	;@5CB66
	cmp	word ptr ds:[847Ch], 6	;@5CB69
	je	@@12	;@5CB6E
	mov	ax, 1Dh	;@5CB70
	push	ax	;@5CB73
	call	far ptr PM_0061D	;@5CB74
	inc	sp	;@5CB79
	inc	sp	;@5CB7A
@@12:	cmp	word ptr [bp+8], 0	;@5CB7B
	je	@@14	;@5CB7F
	mov	es, word ptr ds:[7A46h]	;@5CB81
	mov	ax, word ptr es:[di+4]	;@5CB85
	mov	word ptr ds:[69B8h], ax	;@5CB89
	mov	word ptr ds:[65B4h], ax	;@5CB8C
	push	di	;@5CB8F
	call	far ptr PM_0C07E	;@5CB90
	or	si, si	;@5CB95
	je	@@13	;@5CB97
	push	word ptr ds:[60F8h]	;@5CB99
	push	si	;@5CB9D
	call	far ptr PM_0C32B	;@5CB9E
	push	ax	;@5CBA3
	push	word ptr ds:[7A08h]	;@5CBA4
	call	far ptr PM_0C303	;@5CBA8
@@13:	mov	ax, word ptr [bp-2]	;@5CBAD
	mov	word ptr ds:[60FDh], ax	;@5CBB0
@@14:	mov	ax, word ptr [bp+6]	;@5CBB3
	pop	di	;@5CBB6
	pop	si	;@5CBB7
	mov	sp, bp	;@5CBB8
	pop	bp	;@5CBBA
	retf	4	;@5CBBB
ENTER_LOOP_WEIGHT:	cmp	byte ptr ds:[1722h], 0	;@5CBBE
	je	@@1	;@5CBC3
	cmp	word ptr ds:[7A08h], 1FFFh	;@5CBC5
	jg	@@1	;@5CBCB
	mov	dx, 3	;@5CBCD
	mov	ax, word ptr ds:[7A08h]	;@5CBD0
	imul	dx	;@5CBD3
	mov	word ptr ds:[7A08h], ax	;@5CBD5
@@1:	ret	;@5CBD8
LEAVE_LOOP_WEIGHT:	cmp	word ptr ds:[7A08h], 1	;@5CBD9
	jle	@@1	;@5CBDE
	mov	bx, 3	;@5CBE0
	mov	ax, word ptr ds:[7A08h]	;@5CBE3
	cwd	;@5CBE6
	idiv	bx	;@5CBE7
	mov	word ptr ds:[7A08h], ax	;@5CBE9
@@1:	ret	;@5CBEC
WARN_IF_UNREACHABLE:	inc	bp	;@5CBED
	push	bp	;@5CBEE
	mov	bp, sp	;@5CBEF
	les	bx, dword ptr [bp+4]	;@5CBF1
	cmp	word ptr es:[bx], 0	;@5CBF4
	jne	@@1	;@5CBF8
	mov	ax, 176h	;@5CBFA
	push	ax	;@5CBFD
	call	far ptr PM_0067F	;@5CBFE
	inc	sp	;@5CC03
	inc	sp	;@5CC04
@@1:	pop	bp	;@5CC05
	dec	bp	;@5CC06
	ret	4	;@5CC07
PARSE_STATEMENT_C:	inc	bp	;@5CC0A
	push	bp	;@5CC0B
	mov	bp, sp	;@5CC0C
	sub	sp, 40h	;@5CC0E
	push	si	;@5CC11
	push	di	;@5CC12
@@1:	call	far ptr PM_0B700_368	;@5CC13
	mov	word ptr [bp-0Eh], 0	;@5CC18
	cmp	byte ptr ds:[7A19h], 0	;@5CC1D
	je	@@2	;@5CC22
	mov	byte ptr ds:[7A19h], 0	;@5CC24
	mov	ax, word ptr ds:[847Ch]	;@5CC29
	jmp	short @@3	;@5CC2C
@@2:	call	far ptr PM_0B746	;@5CC2E
@@3:	mov	ax, word ptr ds:[79EFh]	;@5CC33
	mov	word ptr ds:[68DAh], ax	;@5CC36
	mov	ax, word ptr ds:[847Fh]	;@5CC39
	mov	word ptr [bp-22h], ax	;@5CC3C
	mov	ax, word ptr ds:[8481h]	;@5CC3F
	mov	word ptr [bp-24h], ax	;@5CC42
	mov	ax, word ptr ds:[7A12h]	;@5CC45
	mov	word ptr [bp-12h], ax	;@5CC48
	mov	ax, word ptr ds:[7A16h]	;@5CC4B
	mov	word ptr [bp-1Ah], ax	;@5CC4E
	mov	ax, word ptr ds:[7A14h]	;@5CC51
	mov	word ptr [bp-16h], ax	;@5CC54
	mov	bx, word ptr ds:[847Ch]	;@5CC57
	cmp	bx, 5Bh	;@5CC5B
	jne	@@4	;@5CC5E
	jmp	@@45	;@5CC60
@@4:	jg	@@9	;@5CC63
	cmp	bx, 31h	;@5CC65
	jne	@@5	;@5CC68
	jmp	@@157	;@5CC6A
@@5:	jg	@@7	;@5CC6D
	cmp	bx, 7	;@5CC6F
	jbe	@@6	;@5CC72
	jmp	@@164	;@5CC74
@@6:	shl	bx, 1	;@5CC77
	jmp	word ptr cs:[bx+1333h]	;@5CC79
@@7:	sub	bx, 57h	;@5CC7E
	cmp	bx, 3	;@5CC81
	jbe	@@8	;@5CC84
	jmp	@@164	;@5CC86
@@8:	shl	bx, 1	;@5CC89
	jmp	word ptr cs:[bx+132Bh]	;@5CC8B
@@9:	sub	bx, 5Ch	;@5CC90
	cmp	bx, 7	;@5CC93
	jbe	@@10	;@5CC96
	jmp	@@164	;@5CC98
@@10:	shl	bx, 1	;@5CC9B
	jmp	word ptr cs:[bx+131Bh]	;@5CC9D
	les	bx, dword ptr [bp+4]	;@5CCA2
	mov	word ptr es:[bx], 1	;@5CCA5
	cmp	byte ptr ds:[7A19h], 0	;@5CCAA
	je	@@11	;@5CCAF
	mov	byte ptr ds:[7A19h], 0	;@5CCB1
	mov	ax, word ptr ds:[847Ch]	;@5CCB6
	jmp	short @@12	;@5CCB9
@@11:	call	far ptr PM_0B746	;@5CCBB
@@12:	mov	ax, 3	;@5CCC0
	push	ax	;@5CCC3
	call	far ptr PM_0BFF5	;@5CCC4
	or	ax, ax	;@5CCC9
	jne	@@13	;@5CCCB
	jmp	@@166	;@5CCCD
@@13:	mov	ax, word ptr ds:[7A0Eh]	;@5CCD0
	or	ax, word ptr ds:[7A10h]	;@5CCD3
	jne	@@14	;@5CCD7
	mov	ax, 0F5h	;@5CCD9
	push	ax	;@5CCDC
	call	far ptr PM_0061D	;@5CCDD
	inc	sp	;@5CCE2
	inc	sp	;@5CCE3
	jmp	@@1	;@5CCE4
@@14:	mov	word ptr [bp-10h], 0	;@5CCE7
	mov	di, word ptr ds:[7A12h]	;@5CCEC
	jmp	short @@19	;@5CCF0
@@15:	mov	es, word ptr ds:[88A4h]	;@5CCF2
	mov	ax, word ptr es:[di+4]	;@5CCF6
	mov	dx, word ptr es:[di+2]	;@5CCFA
	cmp	ax, word ptr ds:[8487h]	;@5CCFE
	jne	@@16	;@5CD02
	cmp	dx, word ptr ds:[8485h]	;@5CD04
	jne	@@16	;@5CD08
	mov	ax, 0ABh	;@5CD0A
	push	ax	;@5CD0D
	call	far ptr PM_0061D	;@5CD0E
	inc	sp	;@5CD13
	inc	sp	;@5CD14
	jmp	short @@20	;@5CD15
@@16:	mov	es, word ptr ds:[88A4h]	;@5CD17
	mov	ax, word ptr es:[di+4]	;@5CD1B
	mov	dx, word ptr es:[di+2]	;@5CD1F
	cmp	ax, word ptr ds:[8487h]	;@5CD23
	jl	@@18	;@5CD27
	jg	@@17	;@5CD29
	cmp	dx, word ptr ds:[8485h]	;@5CD2B
	jbe	@@18	;@5CD2F
@@17:	xor	di, di	;@5CD31
	jmp	short @@20	;@5CD33
@@18:	mov	word ptr [bp-10h], di	;@5CD35
	mov	es, word ptr ds:[88A4h]	;@5CD38
	mov	di, word ptr es:[di]	;@5CD3C
@@19:	or	di, di	;@5CD3F
	jne	@@15	;@5CD41
@@20:	or	di, di	;@5CD43
	je	@@21	;@5CD45
	jmp	@@1	;@5CD47
@@21:	call	far ptr PM_0C2F9	;@5CD4A
	mov	word ptr [bp-4], ax	;@5CD4F
	push	ds	;@5CD52
	mov	ax, 88A4h	;@5CD53
	push	ax	;@5CD56
	mov	ax, 8	;@5CD57
	push	ax	;@5CD5A
	call	far ptr PM_0BF85	;@5CD5B
	mov	di, ax	;@5CD60
	cmp	word ptr [bp-10h], 0	;@5CD62
	jne	@@22	;@5CD66
	mov	es, word ptr ds:[88A4h]	;@5CD68
	mov	ax, word ptr ds:[7A12h]	;@5CD6C
	mov	word ptr es:[di], ax	;@5CD6F
	mov	word ptr ds:[7A12h], di	;@5CD72
	jmp	short @@23	;@5CD76
@@22:	mov	es, word ptr ds:[88A4h]	;@5CD78
	mov	bx, word ptr [bp-10h]	;@5CD7C
	mov	ax, word ptr es:[bx]	;@5CD7F
	mov	word ptr es:[di], ax	;@5CD82
	mov	word ptr es:[bx], di	;@5CD85
@@23:	mov	es, word ptr ds:[88A4h]	;@5CD88
	mov	ax, word ptr [bp-4]	;@5CD8C
	mov	word ptr es:[di+6], ax	;@5CD8F
	mov	ax, word ptr ds:[8487h]	;@5CD93
	mov	dx, word ptr ds:[8485h]	;@5CD96
	mov	word ptr es:[di+4], ax	;@5CD9A
	mov	word ptr es:[di+2], dx	;@5CD9E
	push	word ptr ds:[60F8h]	;@5CDA2
	push	word ptr [bp-4]	;@5CDA6
	push	word ptr ds:[7A08h]	;@5CDA9
	call	far ptr PM_0C303	;@5CDAD
	jmp	@@1	;@5CDB2
	les	bx, dword ptr [bp+4]	;@5CDB5
	mov	word ptr es:[bx], 1	;@5CDB8
	cmp	byte ptr ds:[7A19h], 0	;@5CDBD
	je	@@24	;@5CDC2
	mov	byte ptr ds:[7A19h], 0	;@5CDC4
	mov	ax, word ptr ds:[847Ch]	;@5CDC9
	jmp	short @@25	;@5CDCC
@@24:	call	far ptr PM_0B746	;@5CDCE
@@25:	cmp	ax, 21h	;@5CDD3
	je	@@26	;@5CDD6
	mov	ax, 17h	;@5CDD8
	push	ax	;@5CDDB
	call	far ptr PM_0061D	;@5CDDC
	inc	sp	;@5CDE1
	inc	sp	;@5CDE2
	mov	byte ptr ds:[7A19h], 1	;@5CDE3
	jmp	@@1	;@5CDE8
@@26:	mov	ax, word ptr ds:[7A0Eh]	;@5CDEB
	or	ax, word ptr ds:[7A10h]	;@5CDEE
	jne	@@27	;@5CDF2
	mov	ax, 42h	;@5CDF4
	push	ax	;@5CDF7
	call	far ptr PM_0061D	;@5CDF8
	inc	sp	;@5CDFD
	inc	sp	;@5CDFE
	jmp	@@1	;@5CDFF
@@27:	cmp	word ptr ds:[7A14h], 0	;@5CE02
	je	@@28	;@5CE07
	mov	ax, 0A8h	;@5CE09
	push	ax	;@5CE0C
	call	far ptr PM_0061D	;@5CE0D
	inc	sp	;@5CE12
	inc	sp	;@5CE13
	jmp	@@1	;@5CE14
@@28:	call	far ptr PM_0C2F9	;@5CE17
	mov	word ptr ds:[7A14h], ax	;@5CE1C
	push	word ptr ds:[60F8h]	;@5CE1F
	push	word ptr ds:[7A14h]	;@5CE23
	push	word ptr ds:[7A08h]	;@5CE27
	call	far ptr PM_0C303	;@5CE2B
	jmp	@@1	;@5CE30
	mov	byte ptr ds:[7A19h], 1	;@5CE33
	mov	ax, 0EAh	;@5CE38
	push	ax	;@5CE3B
	call	far ptr PM_0061D	;@5CE3C
	inc	sp	;@5CE41
	inc	sp	;@5CE42
	jmp	@@166	;@5CE43
	push	word ptr [bp+6]	;@5CE46
	push	word ptr [bp+4]	;@5CE49
	call	WARN_IF_UNREACHABLE	;@5CE4C
	call	far ptr PM_0BDAF	;@5CE4F
	jmp	@@166	;@5CE54
	mov	ax, 7Fh	;@5CE57
	push	ax	;@5CE5A
	call	far ptr PM_0061D	;@5CE5B
	inc	sp	;@5CE60
	inc	sp	;@5CE61
	jmp	@@1	;@5CE62
	push	word ptr [bp+6]	;@5CE65
	push	word ptr [bp+4]	;@5CE68
	call	WARN_IF_UNREACHABLE	;@5CE6B
	mov	word ptr [bp-1Ch], ds	;@5CE6E
	mov	word ptr [bp-1Eh], 363Dh	;@5CE71
	cmp	byte ptr ds:[7A19h], 0	;@5CE76
	je	@@29	;@5CE7B
	mov	byte ptr ds:[7A19h], 0	;@5CE7D
	mov	ax, word ptr ds:[847Ch]	;@5CE82
	jmp	short @@30	;@5CE85
@@29:	call	far ptr PM_0B746	;@5CE87
@@30:	cmp	ax, 1	;@5CE8C
	je	@@31	;@5CE8F
	push	word ptr [bp-1Ch]	;@5CE91
	push	word ptr [bp-1Eh]	;@5CE94
	mov	ax, 3Eh	;@5CE97
	push	ax	;@5CE9A
	call	far ptr PM_0BFD8	;@5CE9B
	add	sp, 6	;@5CEA0
	jmp	@@166	;@5CEA3
@@31:	cmp	byte ptr ds:[7A19h], 0	;@5CEA6
	je	@@32	;@5CEAB
	mov	byte ptr ds:[7A19h], 0	;@5CEAD
	mov	ax, word ptr ds:[847Ch]	;@5CEB2
	jmp	short @@33	;@5CEB5
@@32:	call	far ptr PM_0B746	;@5CEB7
@@33:	call	far ptr PM_0C2F9	;@5CEBC
	mov	word ptr [bp-4], ax	;@5CEC1
	xor	ax, ax	;@5CEC4
	push	ax	;@5CEC6
	push	ax	;@5CEC7
	call	far ptr PM_0BFFA	;@5CEC8
	mov	si, ax	;@5CECD
	or	si, si	;@5CECF
	jne	@@34	;@5CED1
	jmp	@@166	;@5CED3
@@34:	push	si	;@5CED6
	call	far ptr PM_0C06F	;@5CED7
	mov	si, ax	;@5CEDC
	push	si	;@5CEDE
	nop	;@5CEDF
	push	cs	;@5CEE0
	call	MARK_SYMBOLS_REFERENCED_O132	;@5CEE1
	push	si	;@5CEE4
	push	word ptr [bp-4]	;@5CEE5
	push	word ptr [bp-22h]	;@5CEE8
	push	word ptr [bp-24h]	;@5CEEB
	push	word ptr ds:[847Fh]	;@5CEEE
	push	word ptr ds:[8481h]	;@5CEF2
	call	BRANCH_IF_FALSE	;@5CEF6
	mov	word ptr [bp-2Eh], ax	;@5CEF9
	cmp	word ptr [bp-2Eh], 0	;@5CEFC
	jl	@@35	;@5CF00
	mov	ax, 1	;@5CF02
	jmp	short @@36	;@5CF05
@@35:	xor	ax, ax	;@5CF07
@@36:	les	bx, dword ptr [bp+4]	;@5CF09
	mov	word ptr es:[bx], ax	;@5CF0C
	cmp	word ptr ds:[847Ch], 2	;@5CF0F
	je	@@37	;@5CF14
	push	word ptr [bp-1Ch]	;@5CF16
	push	word ptr [bp-1Eh]	;@5CF19
	mov	ax, 3Fh	;@5CF1C
	push	ax	;@5CF1F
	call	far ptr PM_0BFD8	;@5CF20
	add	sp, 6	;@5CF25
	jmp	@@166	;@5CF28
@@37:	push	word ptr [bp+6]	;@5CF2B
	push	word ptr [bp+4]	;@5CF2E
	call	PARSE_STATEMENT_C	;@5CF31
	mov	ax, word ptr ds:[847Fh]	;@5CF34
	mov	word ptr [bp-22h], ax	;@5CF37
	mov	ax, word ptr ds:[8481h]	;@5CF3A
	mov	word ptr [bp-24h], ax	;@5CF3D
	cmp	byte ptr ds:[7A19h], 0	;@5CF40
	je	@@38	;@5CF45
	mov	byte ptr ds:[7A19h], 0	;@5CF47
	mov	ax, word ptr ds:[847Ch]	;@5CF4C
	jmp	short @@39	;@5CF4F
@@38:	call	far ptr PM_0B746	;@5CF51
@@39:	cmp	ax, 5Ah	;@5CF56
	jne	@@43	;@5CF59
	les	bx, dword ptr [bp+4]	;@5CF5B
	mov	ax, word ptr es:[bx]	;@5CF5E
	mov	word ptr [bp-30h], ax	;@5CF61
	cmp	word ptr [bp-2Eh], 0	;@5CF64
	jle	@@40	;@5CF68
	mov	word ptr es:[bx], 0	;@5CF6A
	jmp	short @@41	;@5CF6F
@@40:	les	bx, dword ptr [bp+4]	;@5CF71
	mov	word ptr es:[bx], 1	;@5CF74
@@41:	call	far ptr PM_0C2F9	;@5CF79
	mov	word ptr [bp-6], ax	;@5CF7E
	push	word ptr [bp-6]	;@5CF81
	push	word ptr [bp-22h]	;@5CF84
	push	word ptr [bp-24h]	;@5CF87
	xor	ax, ax	;@5CF8A
	push	ax	;@5CF8C
	push	ax	;@5CF8D
	call	EMIT_JUMP	;@5CF8E
	push	word ptr ds:[60F8h]	;@5CF91
	push	word ptr [bp-4]	;@5CF95
	push	word ptr ds:[7A08h]	;@5CF98
	call	far ptr PM_0C303	;@5CF9C
	push	word ptr [bp+6]	;@5CFA1
	push	word ptr [bp+4]	;@5CFA4
	call	PARSE_STATEMENT_C	;@5CFA7
	push	word ptr ds:[60F8h]	;@5CFAA
	push	word ptr [bp-6]	;@5CFAE
	push	word ptr ds:[7A08h]	;@5CFB1
	call	far ptr PM_0C303	;@5CFB5
	cmp	word ptr [bp-2Eh], 0	;@5CFBA
	jle	@@42	;@5CFBE
	les	bx, dword ptr [bp+4]	;@5CFC0
	mov	ax, word ptr [bp-30h]	;@5CFC3
	mov	word ptr es:[bx], ax	;@5CFC6
	jmp	@@166	;@5CFC9
@@42:	les	bx, dword ptr [bp+4]	;@5CFCC
	mov	ax, word ptr [bp-30h]	;@5CFCF
	or	word ptr es:[bx], ax	;@5CFD2
	jmp	@@166	;@5CFD5
@@43:	cmp	word ptr [bp-2Eh], 0	;@5CFD8
	jg	@@44	;@5CFDC
	les	bx, dword ptr [bp+4]	;@5CFDE
	mov	word ptr es:[bx], 1	;@5CFE1
@@44:	mov	byte ptr ds:[7A19h], 1	;@5CFE6
	push	word ptr ds:[60F8h]	;@5CFEB
	push	word ptr [bp-4]	;@5CFEF
	push	word ptr ds:[7A08h]	;@5CFF2
	call	far ptr PM_0C303	;@5CFF6
	jmp	@@166	;@5CFFB
@@45:	push	word ptr [bp+6]	;@5CFFE
	push	word ptr [bp+4]	;@5D001
	call	WARN_IF_UNREACHABLE	;@5D004
	mov	word ptr [bp-1Ch], ds	;@5D007
	mov	word ptr [bp-1Eh], 3640h	;@5D00A
	mov	ax, word ptr ds:[7A0Ch]	;@5D00F
	mov	dx, word ptr ds:[7A0Ah]	;@5D012
	mov	word ptr [bp-3Eh], ax	;@5D016
	mov	word ptr [bp-40h], dx	;@5D019
	call	far ptr PM_0C2F9	;@5D01C
	mov	word ptr [bp-38h], ax	;@5D021
	call	far ptr PM_0C2F9	;@5D024
	mov	word ptr [bp-36h], ax	;@5D029
	mov	byte ptr [bp-34h], 5Bh	;@5D02C
	mov	byte ptr [bp-33h], 0	;@5D030
	call	far ptr PM_0C2F9	;@5D034
	mov	word ptr [bp-6], ax	;@5D039
	cmp	byte ptr ds:[7A19h], 0	;@5D03C
	je	@@46	;@5D041
	mov	byte ptr ds:[7A19h], 0	;@5D043
	mov	ax, word ptr ds:[847Ch]	;@5D048
	jmp	short @@47	;@5D04B
@@46:	call	far ptr PM_0B746	;@5D04D
@@47:	cmp	ax, 1	;@5D052
	je	@@48	;@5D055
	push	word ptr [bp-1Ch]	;@5D057
	push	word ptr [bp-1Eh]	;@5D05A
	mov	ax, 3Eh	;@5D05D
	push	ax	;@5D060
	call	far ptr PM_0BFD8	;@5D061
	add	sp, 6	;@5D066
	jmp	@@166	;@5D069
@@48:	cmp	byte ptr ds:[7A19h], 0	;@5D06C
	je	@@49	;@5D071
	mov	byte ptr ds:[7A19h], 0	;@5D073
	mov	ax, word ptr ds:[847Ch]	;@5D078
	jmp	short @@50	;@5D07B
@@49:	call	far ptr PM_0B746	;@5D07D
@@50:	cmp	ax, 7	;@5D082
	je	@@52	;@5D085
	xor	ax, ax	;@5D087
	push	ax	;@5D089
	push	ax	;@5D08A
	call	far ptr PM_0BFFA	;@5D08B
	mov	si, ax	;@5D090
	or	si, si	;@5D092
	jne	@@51	;@5D094
	jmp	@@166	;@5D096
@@51:	push	si	;@5D099
	nop	;@5D09A
	push	cs	;@5D09B
	call	CHECK_EXPRESSION_EFFECT_O132	;@5D09C
	push	si	;@5D09F
	call	far ptr PM_0C074_410	;@5D0A0
	mov	si, ax	;@5D0A5
	push	si	;@5D0A7
	push	word ptr [bp-22h]	;@5D0A8
	push	word ptr [bp-24h]	;@5D0AB
	push	word ptr ds:[847Fh]	;@5D0AE
	push	word ptr ds:[8481h]	;@5D0B2
	call	far ptr PM_0C335	;@5D0B6
	mov	word ptr [bp-4], ax	;@5D0BB
	push	word ptr ds:[60F8h]	;@5D0BE
	push	word ptr [bp-4]	;@5D0C2
	push	word ptr ds:[7A08h]	;@5D0C5
	call	far ptr PM_0C303	;@5D0C9
	mov	ax, word ptr ds:[847Fh]	;@5D0CE
	mov	word ptr [bp-22h], ax	;@5D0D1
	mov	ax, word ptr ds:[8481h]	;@5D0D4
	mov	word ptr [bp-24h], ax	;@5D0D7
	cmp	word ptr ds:[847Ch], 7	;@5D0DA
	je	@@53	;@5D0DF
	push	word ptr [bp-1Ch]	;@5D0E1
	push	word ptr [bp-1Eh]	;@5D0E4
	mov	ax, 40h	;@5D0E7
	push	ax	;@5D0EA
	call	far ptr PM_0BFD8	;@5D0EB
	add	sp, 6	;@5D0F0
	jmp	@@166	;@5D0F3
@@52:	mov	word ptr [bp-22h], 0	;@5D0F6
@@53:	call	ENTER_LOOP_WEIGHT	;@5D0FB
	cmp	byte ptr ds:[7A19h], 0	;@5D0FE
	je	@@54	;@5D103
	mov	byte ptr ds:[7A19h], 0	;@5D105
	mov	ax, word ptr ds:[847Ch]	;@5D10A
	jmp	short @@55	;@5D10D
@@54:	call	far ptr PM_0B746	;@5D10F
@@55:	cmp	ax, 7	;@5D114
	jne	@@56	;@5D117
	jmp	@@63	;@5D119
@@56:	mov	ax, word ptr ds:[847Fh]	;@5D11C
	mov	word ptr [bp-26h], ax	;@5D11F
	mov	ax, word ptr ds:[8481h]	;@5D122
	mov	word ptr [bp-28h], ax	;@5D125
	mov	ax, word ptr [bp-24h]	;@5D128
	cmp	ax, word ptr [bp-28h]	;@5D12B
	jne	@@57	;@5D12E
	mov	ax, word ptr [bp-22h]	;@5D130
	cmp	ax, word ptr [bp-26h]	;@5D133
	jne	@@57	;@5D136
	mov	word ptr [bp-26h], 0	;@5D138
@@57:	xor	ax, ax	;@5D13D
	push	ax	;@5D13F
	push	ax	;@5D140
	call	far ptr PM_0BFFA	;@5D141
	mov	si, ax	;@5D146
	or	si, si	;@5D148
	jne	@@58	;@5D14A
	jmp	@@166	;@5D14C
@@58:	cmp	word ptr ds:[847Ch], 7	;@5D14F
	je	@@59	;@5D154
	push	word ptr [bp-1Ch]	;@5D156
	push	word ptr [bp-1Eh]	;@5D159
	mov	ax, 40h	;@5D15C
	push	ax	;@5D15F
	call	far ptr PM_0BFD8	;@5D160
	add	sp, 6	;@5D165
	jmp	@@166	;@5D168
@@59:	cmp	word ptr [bp-26h], 0	;@5D16B
	je	@@60	;@5D16F
	mov	ax, word ptr ds:[847Fh]	;@5D171
	mov	word ptr [bp-2Ah], ax	;@5D174
	mov	ax, word ptr ds:[8481h]	;@5D177
	mov	word ptr [bp-2Ch], ax	;@5D17A
	jmp	short @@61	;@5D17D
@@60:	mov	word ptr [bp-2Ah], 0	;@5D17F
@@61:	push	si	;@5D184
	call	far ptr PM_0C06F	;@5D185
	mov	si, ax	;@5D18A
	push	si	;@5D18C
	call	CLASSIFY_CONDITION	;@5D18D
	mov	word ptr [bp-2], ax	;@5D190
	push	si	;@5D193
	nop	;@5D194
	push	cs	;@5D195
	call	MARK_SYMBOLS_REFERENCED_O132	;@5D196
	cmp	word ptr [bp-2], 0	;@5D199
	jne	@@62	;@5D19D
	mov	ax, 1	;@5D19F
	push	ax	;@5D1A2
	push	si	;@5D1A3
	push	word ptr [bp-6]	;@5D1A4
	push	word ptr [bp-26h]	;@5D1A7
	push	word ptr [bp-28h]	;@5D1AA
	push	word ptr [bp-2Ah]	;@5D1AD
	push	word ptr [bp-2Ch]	;@5D1B0
	call	far ptr PM_0C308	;@5D1B3
	mov	word ptr [bp-8], ax	;@5D1B8
	jmp	short @@64	;@5D1BB
@@62:	mov	word ptr [bp-8], 0	;@5D1BD
	jmp	short @@64	;@5D1C2
@@63:	mov	word ptr [bp-2], 1	;@5D1C4
	mov	word ptr [bp-8], 0	;@5D1C9
@@64:	cmp	byte ptr ds:[7A19h], 0	;@5D1CE
	je	@@65	;@5D1D3
	mov	byte ptr ds:[7A19h], 0	;@5D1D5
	mov	ax, word ptr ds:[847Ch]	;@5D1DA
	jmp	short @@66	;@5D1DD
@@65:	call	far ptr PM_0B746	;@5D1DF
@@66:	cmp	ax, 2	;@5D1E4
	jne	@@67	;@5D1E7
	jmp	@@73	;@5D1E9
@@67:	mov	ax, word ptr [bp-24h]	;@5D1EC
	cmp	ax, word ptr ds:[8481h]	;@5D1EF
	jne	@@68	;@5D1F3
	mov	ax, word ptr [bp-22h]	;@5D1F5
	cmp	ax, word ptr ds:[847Fh]	;@5D1F8
	je	@@69	;@5D1FC
@@68:	mov	ax, word ptr ds:[847Fh]	;@5D1FE
	mov	word ptr [bp-22h], ax	;@5D201
	mov	ax, word ptr ds:[8481h]	;@5D204
	mov	word ptr [bp-24h], ax	;@5D207
	jmp	short @@70	;@5D20A
@@69:	mov	word ptr [bp-22h], 0	;@5D20C
@@70:	xor	ax, ax	;@5D211
	push	ax	;@5D213
	push	ax	;@5D214
	call	far ptr PM_0BFFA	;@5D215
	mov	word ptr [bp-0Ch], ax	;@5D21A
	cmp	word ptr [bp-0Ch], 0	;@5D21D
	jne	@@71	;@5D221
	jmp	@@166	;@5D223
@@71:	cmp	word ptr ds:[847Ch], 2	;@5D226
	je	@@72	;@5D22B
	push	word ptr [bp-1Ch]	;@5D22D
	push	word ptr [bp-1Eh]	;@5D230
	mov	ax, 3Fh	;@5D233
	push	ax	;@5D236
	call	far ptr PM_0BFD8	;@5D237
	add	sp, 6	;@5D23C
	jmp	@@166	;@5D23F
@@72:	push	word ptr [bp-0Ch]	;@5D242
	call	far ptr PM_0C06F	;@5D245
	mov	word ptr [bp-0Ch], ax	;@5D24A
	mov	al, byte ptr ds:[6674h]	;@5D24D
	cbw	;@5D250
	mov	word ptr [bp-32h], ax	;@5D251
	mov	byte ptr ds:[6674h], 0	;@5D254
	push	word ptr [bp-0Ch]	;@5D259
	nop	;@5D25C
	push	cs	;@5D25D
	call	CHECK_EXPRESSION_EFFECT_O132	;@5D25E
	mov	al, byte ptr [bp-32h]	;@5D261
	mov	byte ptr ds:[6674h], al	;@5D264
	push	word ptr [bp-0Ch]	;@5D267
	push	word ptr [bp-22h]	;@5D26A
	push	word ptr [bp-24h]	;@5D26D
	push	word ptr ds:[847Fh]	;@5D270
	push	word ptr ds:[8481h]	;@5D274
	call	far ptr PM_0C335	;@5D278
	mov	word ptr [bp-0Ah], ax	;@5D27D
	jmp	short @@74	;@5D280
@@73:	mov	word ptr [bp-0Ah], 0	;@5D282
@@74:	lea	ax, [bp-40h]	;@5D287
	mov	word ptr ds:[7A0Ch], ss	;@5D28A
	mov	word ptr ds:[7A0Ah], ax	;@5D28E
	cmp	word ptr [bp-2], 0	;@5D291
	jge	@@75	;@5D295
	les	bx, dword ptr [bp+4]	;@5D297
	mov	word ptr es:[bx], 0	;@5D29A
	jmp	short @@77	;@5D29F
@@75:	cmp	word ptr [bp-2], 0	;@5D2A1
	jne	@@76	;@5D2A5
	call	far ptr PM_0C2F9	;@5D2A7
	mov	word ptr [bp-4], ax	;@5D2AC
	push	word ptr [bp-4]	;@5D2AF
	xor	ax, ax	;@5D2B2
	push	ax	;@5D2B4
	push	ax	;@5D2B5
	push	ax	;@5D2B6
	push	ax	;@5D2B7
	call	EMIT_JUMP	;@5D2B8
@@76:	push	word ptr ds:[60F8h]	;@5D2BB
	push	word ptr [bp-6]	;@5D2BF
	push	word ptr ds:[7A08h]	;@5D2C2
	call	far ptr PM_0C303	;@5D2C6
@@77:	mov	word ptr ds:[7A16h], 0	;@5D2CB
	push	word ptr [bp+6]	;@5D2D1
	push	word ptr [bp+4]	;@5D2D4
	call	PARSE_STATEMENT_C	;@5D2D7
	cmp	word ptr [bp-2], 0	;@5D2DA
	jl	@@78	;@5D2DE
	mov	ax, word ptr [bp-12h]	;@5D2E0
	cmp	ax, word ptr ds:[7A12h]	;@5D2E3
	jne	@@78	;@5D2E7
	cmp	word ptr ds:[7A16h], 0	;@5D2E9
	jne	@@78	;@5D2EE
	mov	ax, word ptr [bp-16h]	;@5D2F0
	cmp	ax, word ptr ds:[7A14h]	;@5D2F3
	jne	@@78	;@5D2F7
	push	word ptr [bp-6]	;@5D2F9
	call	far ptr PM_0C312	;@5D2FC
@@78:	mov	ax, word ptr [bp-1Ah]	;@5D301
	or	word ptr ds:[7A16h], ax	;@5D304
	push	word ptr ds:[60F8h]	;@5D308
	push	word ptr [bp-36h]	;@5D30C
	push	word ptr ds:[7A08h]	;@5D30F
	call	far ptr PM_0C303	;@5D313
	cmp	word ptr [bp-0Ah], 0	;@5D318
	je	@@79	;@5D31C
	push	word ptr ds:[60F8h]	;@5D31E
	push	word ptr [bp-0Ah]	;@5D322
	push	word ptr ds:[7A08h]	;@5D325
	call	far ptr PM_0C303	;@5D329
@@79:	cmp	word ptr [bp-2], 0	;@5D32E
	jne	@@80	;@5D332
	push	word ptr ds:[60F8h]	;@5D334
	push	word ptr [bp-4]	;@5D338
	push	word ptr ds:[7A08h]	;@5D33B
	call	far ptr PM_0C303	;@5D33F
	push	word ptr ds:[60F8h]	;@5D344
	push	word ptr [bp-8]	;@5D348
	push	word ptr ds:[7A08h]	;@5D34B
	call	far ptr PM_0C303	;@5D34F
	jmp	short @@81	;@5D354
@@80:	cmp	word ptr [bp-2], 0	;@5D356
	jle	@@81	;@5D35A
	push	word ptr [bp-6]	;@5D35C
	xor	ax, ax	;@5D35F
	push	ax	;@5D361
	push	ax	;@5D362
	push	ax	;@5D363
	push	ax	;@5D364
	call	EMIT_JUMP	;@5D365
	jmp	short @@82	;@5D368
@@81:	mov	byte ptr [bp-33h], 1	;@5D36A
@@82:	call	LEAVE_LOOP_WEIGHT	;@5D36E
	mov	al, byte ptr [bp-33h]	;@5D371
	cbw	;@5D374
	les	bx, dword ptr [bp+4]	;@5D375
	mov	word ptr es:[bx], ax	;@5D378
	mov	ax, word ptr [bp-3Eh]	;@5D37B
	mov	dx, word ptr [bp-40h]	;@5D37E
	mov	word ptr ds:[7A0Ch], ax	;@5D381
	mov	word ptr ds:[7A0Ah], dx	;@5D384
	push	word ptr ds:[60F8h]	;@5D388
	push	word ptr [bp-38h]	;@5D38C
	push	word ptr ds:[7A08h]	;@5D38F
	call	far ptr PM_0C303	;@5D393
	jmp	@@166	;@5D398
	push	word ptr [bp+6]	;@5D39B
	push	word ptr [bp+4]	;@5D39E
	call	WARN_IF_UNREACHABLE	;@5D3A1
	mov	word ptr [bp-1Ch], ds	;@5D3A4
	mov	word ptr [bp-1Eh], 3644h	;@5D3A7
	mov	ax, word ptr ds:[7A0Ch]	;@5D3AC
	mov	dx, word ptr ds:[7A0Ah]	;@5D3AF
	mov	word ptr [bp-3Eh], ax	;@5D3B3
	mov	word ptr [bp-40h], dx	;@5D3B6
	mov	byte ptr [bp-34h], 5Dh	;@5D3B9
	lea	ax, [bp-40h]	;@5D3BD
	mov	word ptr ds:[7A0Ch], ss	;@5D3C0
	mov	word ptr ds:[7A0Ah], ax	;@5D3C4
	call	far ptr PM_0C2F9	;@5D3C7
	mov	word ptr [bp-36h], ax	;@5D3CC
	call	far ptr PM_0C2F9	;@5D3CF
	mov	word ptr [bp-38h], ax	;@5D3D4
	mov	byte ptr [bp-33h], 0	;@5D3D7
	call	far ptr PM_0C2F9	;@5D3DB
	mov	word ptr [bp-4], ax	;@5D3E0
	push	word ptr ds:[60F8h]	;@5D3E3
	push	word ptr [bp-4]	;@5D3E7
	push	word ptr ds:[7A08h]	;@5D3EA
	call	far ptr PM_0C303	;@5D3EE
	call	ENTER_LOOP_WEIGHT	;@5D3F3
	les	bx, dword ptr [bp+4]	;@5D3F6
	mov	word ptr es:[bx], 1	;@5D3F9
	mov	word ptr ds:[7A16h], 0	;@5D3FE
	push	word ptr [bp+6]	;@5D404
	push	word ptr [bp+4]	;@5D407
	call	PARSE_STATEMENT_C	;@5D40A
	mov	ax, word ptr [bp-12h]	;@5D40D
	cmp	ax, word ptr ds:[7A12h]	;@5D410
	jne	@@83	;@5D414
	cmp	word ptr ds:[7A16h], 0	;@5D416
	jne	@@83	;@5D41B
	mov	ax, word ptr [bp-16h]	;@5D41D
	cmp	ax, word ptr ds:[7A14h]	;@5D420
	jne	@@83	;@5D424
	push	word ptr [bp-4]	;@5D426
	call	far ptr PM_0C312	;@5D429
@@83:	mov	ax, word ptr [bp-1Ah]	;@5D42E
	or	word ptr ds:[7A16h], ax	;@5D431
	cmp	byte ptr ds:[7A19h], 0	;@5D435
	je	@@84	;@5D43A
	mov	byte ptr ds:[7A19h], 0	;@5D43C
	mov	ax, word ptr ds:[847Ch]	;@5D441
	jmp	short @@85	;@5D444
@@84:	call	far ptr PM_0B746	;@5D446
@@85:	cmp	ax, 5Ch	;@5D44B
	je	@@86	;@5D44E
	xor	ax, ax	;@5D450
	xor	dx, dx	;@5D452
	push	ax	;@5D454
	push	dx	;@5D455
	mov	ax, 0FBh	;@5D456
	push	ax	;@5D459
	call	far ptr PM_0BFD8	;@5D45A
	add	sp, 6	;@5D45F
	jmp	@@166	;@5D462
@@86:	mov	ax, word ptr ds:[847Fh]	;@5D465
	mov	word ptr [bp-22h], ax	;@5D468
	mov	ax, word ptr ds:[8481h]	;@5D46B
	mov	word ptr [bp-24h], ax	;@5D46E
	cmp	byte ptr ds:[7A19h], 0	;@5D471
	je	@@87	;@5D476
	mov	byte ptr ds:[7A19h], 0	;@5D478
	mov	ax, word ptr ds:[847Ch]	;@5D47D
	jmp	short @@88	;@5D480
@@87:	call	far ptr PM_0B746	;@5D482
@@88:	cmp	ax, 1	;@5D487
	je	@@89	;@5D48A
	push	word ptr [bp-1Ch]	;@5D48C
	push	word ptr [bp-1Eh]	;@5D48F
	mov	ax, 3Eh	;@5D492
	push	ax	;@5D495
	call	far ptr PM_0BFD8	;@5D496
	add	sp, 6	;@5D49B
	jmp	@@166	;@5D49E
@@89:	cmp	byte ptr ds:[7A19h], 0	;@5D4A1
	je	@@90	;@5D4A6
	mov	byte ptr ds:[7A19h], 0	;@5D4A8
	mov	ax, word ptr ds:[847Ch]	;@5D4AD
	jmp	short @@91	;@5D4B0
@@90:	call	far ptr PM_0B746	;@5D4B2
@@91:	mov	ax, word ptr [bp-3Eh]	;@5D4B7
	mov	dx, word ptr [bp-40h]	;@5D4BA
	mov	word ptr ds:[7A0Ch], ax	;@5D4BD
	mov	word ptr ds:[7A0Ah], dx	;@5D4C0
	push	word ptr ds:[60F8h]	;@5D4C4
	push	word ptr [bp-36h]	;@5D4C8
	push	word ptr ds:[7A08h]	;@5D4CB
	call	far ptr PM_0C303	;@5D4CF
	xor	ax, ax	;@5D4D4
	push	ax	;@5D4D6
	push	ax	;@5D4D7
	call	far ptr PM_0BFFA	;@5D4D8
	mov	si, ax	;@5D4DD
	or	si, si	;@5D4DF
	jne	@@92	;@5D4E1
	jmp	@@166	;@5D4E3
@@92:	push	si	;@5D4E6
	call	far ptr PM_0C06F	;@5D4E7
	mov	si, ax	;@5D4EC
	push	si	;@5D4EE
	nop	;@5D4EF
	push	cs	;@5D4F0
	call	MARK_SYMBOLS_REFERENCED_O132	;@5D4F1
	push	si	;@5D4F4
	push	word ptr [bp-4]	;@5D4F5
	push	word ptr [bp-22h]	;@5D4F8
	push	word ptr [bp-24h]	;@5D4FB
	push	word ptr ds:[847Fh]	;@5D4FE
	push	word ptr ds:[8481h]	;@5D502
	call	BRANCH_IF_TRUE	;@5D506
	or	ax, ax	;@5D509
	jg	@@93	;@5D50B
	mov	byte ptr [bp-33h], 1	;@5D50D
@@93:	call	LEAVE_LOOP_WEIGHT	;@5D511
	mov	al, byte ptr [bp-33h]	;@5D514
	cbw	;@5D517
	les	bx, dword ptr [bp+4]	;@5D518
	mov	word ptr es:[bx], ax	;@5D51B
	push	word ptr ds:[60F8h]	;@5D51E
	push	word ptr [bp-38h]	;@5D522
	push	word ptr ds:[7A08h]	;@5D525
	call	far ptr PM_0C303	;@5D529
	cmp	word ptr ds:[847Ch], 2	;@5D52E
	je	@@94	;@5D533
	push	word ptr [bp-1Ch]	;@5D535
	push	word ptr [bp-1Eh]	;@5D538
	mov	ax, 3Fh	;@5D53B
	push	ax	;@5D53E
	call	far ptr PM_0BFD8	;@5D53F
	add	sp, 6	;@5D544
	jmp	@@166	;@5D547
@@94:	cmp	byte ptr ds:[7A19h], 0	;@5D54A
	je	@@95	;@5D54F
	mov	byte ptr ds:[7A19h], 0	;@5D551
	mov	ax, word ptr ds:[847Ch]	;@5D556
	jmp	short @@96	;@5D559
@@95:	call	far ptr PM_0B746	;@5D55B
@@96:	cmp	ax, 7	;@5D560
	jne	@@97	;@5D563
	jmp	@@166	;@5D565
@@97:	push	word ptr [bp-1Ch]	;@5D568
	push	word ptr [bp-1Eh]	;@5D56B
	mov	ax, 40h	;@5D56E
	push	ax	;@5D571
	call	far ptr PM_0BFD8	;@5D572
	add	sp, 6	;@5D577
	jmp	@@166	;@5D57A
	push	word ptr [bp+6]	;@5D57D
	push	word ptr [bp+4]	;@5D580
	call	WARN_IF_UNREACHABLE	;@5D583
	mov	word ptr [bp-1Ch], ds	;@5D586
	mov	word ptr [bp-1Eh], 364Dh	;@5D589
	cmp	byte ptr ds:[7A19h], 0	;@5D58E
	je	@@98	;@5D593
	mov	byte ptr ds:[7A19h], 0	;@5D595
	mov	ax, word ptr ds:[847Ch]	;@5D59A
	jmp	short @@99	;@5D59D
@@98:	call	far ptr PM_0B746	;@5D59F
@@99:	cmp	ax, 1	;@5D5A4
	je	@@100	;@5D5A7
	push	word ptr [bp-1Ch]	;@5D5A9
	push	word ptr [bp-1Eh]	;@5D5AC
	mov	ax, 3Eh	;@5D5AF
	push	ax	;@5D5B2
	call	far ptr PM_0BFD8	;@5D5B3
	add	sp, 6	;@5D5B8
	jmp	@@166	;@5D5BB
@@100:	cmp	byte ptr ds:[7A19h], 0	;@5D5BE
	je	@@101	;@5D5C3
	mov	byte ptr ds:[7A19h], 0	;@5D5C5
	mov	ax, word ptr ds:[847Ch]	;@5D5CA
	jmp	short @@102	;@5D5CD
@@101:	call	far ptr PM_0B746	;@5D5CF
@@102:	mov	ax, word ptr ds:[7A0Ch]	;@5D5D4
	mov	dx, word ptr ds:[7A0Ah]	;@5D5D7
	mov	word ptr [bp-3Eh], ax	;@5D5DB
	mov	word ptr [bp-40h], dx	;@5D5DE
	mov	byte ptr [bp-34h], 5Ch	;@5D5E1
	lea	ax, [bp-40h]	;@5D5E5
	mov	word ptr ds:[7A0Ch], ss	;@5D5E8
	mov	word ptr ds:[7A0Ah], ax	;@5D5EC
	call	far ptr PM_0C2F9	;@5D5EF
	mov	word ptr [bp-36h], ax	;@5D5F4
	call	far ptr PM_0C2F9	;@5D5F7
	mov	word ptr [bp-38h], ax	;@5D5FC
	mov	byte ptr [bp-33h], 0	;@5D5FF
	les	bx, dword ptr [bp+4]	;@5D603
	mov	word ptr es:[bx], 1	;@5D606
	xor	ax, ax	;@5D60B
	push	ax	;@5D60D
	push	ax	;@5D60E
	call	far ptr PM_0BFFA	;@5D60F
	mov	si, ax	;@5D614
	or	si, si	;@5D616
	jne	@@103	;@5D618
	jmp	@@166	;@5D61A
@@103:	cmp	word ptr ds:[847Ch], 2	;@5D61D
	je	@@104	;@5D622
	push	word ptr [bp-1Ch]	;@5D624
	push	word ptr [bp-1Eh]	;@5D627
	mov	ax, 3Fh	;@5D62A
	push	ax	;@5D62D
	call	far ptr PM_0BFD8	;@5D62E
	add	sp, 6	;@5D633
	jmp	@@166	;@5D636
@@104:	call	ENTER_LOOP_WEIGHT	;@5D639
	push	si	;@5D63C
	call	far ptr PM_0C06F	;@5D63D
	mov	si, ax	;@5D642
	push	si	;@5D644
	call	CLASSIFY_CONDITION	;@5D645
	mov	word ptr [bp-2], ax	;@5D648
	cmp	word ptr [bp-2], 0	;@5D64B
	jg	@@105	;@5D64F
	push	word ptr [bp-36h]	;@5D651
	xor	ax, ax	;@5D654
	push	ax	;@5D656
	push	ax	;@5D657
	push	ax	;@5D658
	push	ax	;@5D659
	call	EMIT_JUMP	;@5D65A
@@105:	cmp	word ptr [bp-2], 0	;@5D65D
	jl	@@106	;@5D661
	call	far ptr PM_0C2F9	;@5D663
	mov	word ptr [bp-4], ax	;@5D668
	push	word ptr ds:[60F8h]	;@5D66B
	push	word ptr [bp-4]	;@5D66F
	push	word ptr ds:[7A08h]	;@5D672
	call	far ptr PM_0C303	;@5D676
@@106:	push	si	;@5D67B
	nop	;@5D67C
	push	cs	;@5D67D
	call	MARK_SYMBOLS_REFERENCED_O132	;@5D67E
	cmp	word ptr [bp-2], 0	;@5D681
	jne	@@107	;@5D685
	mov	ax, 1	;@5D687
	push	ax	;@5D68A
	push	si	;@5D68B
	push	word ptr [bp-4]	;@5D68C
	push	word ptr [bp-22h]	;@5D68F
	push	word ptr [bp-24h]	;@5D692
	push	word ptr ds:[847Fh]	;@5D695
	push	word ptr ds:[8481h]	;@5D699
	call	far ptr PM_0C308	;@5D69D
	mov	word ptr [bp-8], ax	;@5D6A2
	jmp	short @@108	;@5D6A5
@@107:	mov	word ptr [bp-8], 0	;@5D6A7
@@108:	cmp	word ptr [bp-2], 0	;@5D6AC
	jge	@@109	;@5D6B0
	les	bx, dword ptr [bp+4]	;@5D6B2
	mov	word ptr es:[bx], 0	;@5D6B5
	mov	byte ptr [bp-33h], 1	;@5D6BA
@@109:	mov	word ptr ds:[7A16h], 0	;@5D6BE
	push	word ptr [bp+6]	;@5D6C4
	push	word ptr [bp+4]	;@5D6C7
	call	PARSE_STATEMENT_C	;@5D6CA
	mov	ax, word ptr [bp-12h]	;@5D6CD
	cmp	ax, word ptr ds:[7A12h]	;@5D6D0
	jne	@@110	;@5D6D4
	cmp	word ptr ds:[7A16h], 0	;@5D6D6
	jne	@@110	;@5D6DB
	mov	ax, word ptr [bp-16h]	;@5D6DD
	cmp	ax, word ptr ds:[7A14h]	;@5D6E0
	jne	@@110	;@5D6E4
	push	word ptr [bp-36h]	;@5D6E6
	call	far ptr PM_0C312	;@5D6E9
@@110:	mov	ax, word ptr [bp-1Ah]	;@5D6EE
	or	word ptr ds:[7A16h], ax	;@5D6F1
	call	LEAVE_LOOP_WEIGHT	;@5D6F5
	mov	ax, word ptr [bp-3Eh]	;@5D6F8
	mov	dx, word ptr [bp-40h]	;@5D6FB
	mov	word ptr ds:[7A0Ch], ax	;@5D6FE
	mov	word ptr ds:[7A0Ah], dx	;@5D701
	push	word ptr ds:[60F8h]	;@5D705
	push	word ptr [bp-36h]	;@5D709
	push	word ptr ds:[7A08h]	;@5D70C
	call	far ptr PM_0C303	;@5D710
	cmp	word ptr [bp-2], 0	;@5D715
	jne	@@111	;@5D719
	push	word ptr ds:[60F8h]	;@5D71B
	push	word ptr [bp-8]	;@5D71F
	push	word ptr ds:[7A08h]	;@5D722
	call	far ptr PM_0C303	;@5D726
	mov	byte ptr [bp-33h], 1	;@5D72B
	jmp	short @@112	;@5D72F
@@111:	cmp	word ptr [bp-2], 0	;@5D731
	jle	@@112	;@5D735
	push	word ptr [bp-4]	;@5D737
	xor	ax, ax	;@5D73A
	push	ax	;@5D73C
	push	ax	;@5D73D
	push	ax	;@5D73E
	push	ax	;@5D73F
	call	EMIT_JUMP	;@5D740
@@112:	mov	al, byte ptr [bp-33h]	;@5D743
	cbw	;@5D746
	les	bx, dword ptr [bp+4]	;@5D747
	mov	word ptr es:[bx], ax	;@5D74A
	push	word ptr ds:[60F8h]	;@5D74D
	push	word ptr [bp-38h]	;@5D751
	push	word ptr ds:[7A08h]	;@5D754
	call	far ptr PM_0C303	;@5D758
	jmp	@@166	;@5D75D
	push	word ptr [bp+6]	;@5D760
	push	word ptr [bp+4]	;@5D763
	call	WARN_IF_UNREACHABLE	;@5D766
	mov	word ptr [bp-1Ch], ds	;@5D769
	mov	word ptr [bp-1Eh], 3653h	;@5D76C
	cmp	byte ptr ds:[7A19h], 0	;@5D771
	je	@@113	;@5D776
	mov	byte ptr ds:[7A19h], 0	;@5D778
	mov	ax, word ptr ds:[847Ch]	;@5D77D
	jmp	short @@114	;@5D780
@@113:	call	far ptr PM_0B746	;@5D782
@@114:	cmp	ax, 1	;@5D787
	je	@@115	;@5D78A
	push	word ptr [bp-1Ch]	;@5D78C
	push	word ptr [bp-1Eh]	;@5D78F
	mov	ax, 3Eh	;@5D792
	push	ax	;@5D795
	call	far ptr PM_0BFD8	;@5D796
	add	sp, 6	;@5D79B
	jmp	@@166	;@5D79E
@@115:	cmp	byte ptr ds:[7A19h], 0	;@5D7A1
	je	@@116	;@5D7A6
	mov	byte ptr ds:[7A19h], 0	;@5D7A8
	mov	ax, word ptr ds:[847Ch]	;@5D7AD
	jmp	short @@117	;@5D7B0
@@116:	call	far ptr PM_0B746	;@5D7B2
@@117:	xor	ax, ax	;@5D7B7
	push	ax	;@5D7B9
	push	ax	;@5D7BA
	call	far ptr PM_0BFFA	;@5D7BB
	mov	si, ax	;@5D7C0
	or	si, si	;@5D7C2
	jne	@@118	;@5D7C4
	jmp	@@166	;@5D7C6
@@118:	mov	es, word ptr ds:[83A2h]	;@5D7C9
	cmp	word ptr es:[si+2], 7	;@5D7CD
	je	@@119	;@5D7D2
	cmp	word ptr es:[si+2], 8	;@5D7D4
	je	@@119	;@5D7D9
	cmp	word ptr es:[si+2], 6	;@5D7DB
	je	@@119	;@5D7E0
	push	si	;@5D7E2
	push	word ptr ds:[79FEh]	;@5D7E3
	call	far ptr PM_0C022	;@5D7E7
	mov	si, ax	;@5D7EC
@@119:	mov	ax, word ptr ds:[7A12h]	;@5D7EE
	mov	word ptr [bp-14h], ax	;@5D7F1
	mov	ax, word ptr ds:[7A14h]	;@5D7F4
	mov	word ptr [bp-18h], ax	;@5D7F7
	mov	word ptr ds:[7A14h], 0	;@5D7FA
	mov	word ptr ds:[7A12h], 0	;@5D800
	push	si	;@5D806
	nop	;@5D807
	push	cs	;@5D808
	call	MARK_SYMBOLS_REFERENCED_O132	;@5D809
	push	si	;@5D80C
	call	far ptr PM_0C06F	;@5D80D
	mov	si, ax	;@5D812
	push	si	;@5D814
	push	word ptr [bp-22h]	;@5D815
	push	word ptr [bp-24h]	;@5D818
	push	word ptr ds:[847Fh]	;@5D81B
	push	word ptr ds:[8481h]	;@5D81F
	call	far ptr PM_0C330	;@5D823
	mov	word ptr [bp-4], ax	;@5D828
	push	word ptr ds:[60F8h]	;@5D82B
	push	word ptr [bp-4]	;@5D82F
	push	word ptr ds:[7A08h]	;@5D832
	call	far ptr PM_0C303	;@5D836
	cmp	word ptr ds:[847Ch], 2	;@5D83B
	je	@@120	;@5D840
	push	word ptr [bp-1Ch]	;@5D842
	push	word ptr [bp-1Eh]	;@5D845
	mov	ax, 3Fh	;@5D848
	push	ax	;@5D84B
	call	far ptr PM_0BFD8	;@5D84C
	add	sp, 6	;@5D851
	jmp	@@166	;@5D854
@@120:	call	far ptr PM_0C2F9	;@5D857
	mov	word ptr [bp-38h], ax	;@5D85C
	mov	ax, word ptr ds:[7A0Ah]	;@5D85F
	or	ax, word ptr ds:[7A0Ch]	;@5D862
	je	@@121	;@5D866
	les	bx, dword ptr ds:[7A0Ah]	;@5D868
	mov	ax, word ptr es:[bx+0Ah]	;@5D86C
	mov	word ptr [bp-36h], ax	;@5D870
	jmp	short @@122	;@5D873
@@121:	mov	word ptr [bp-36h], 0	;@5D875
@@122:	mov	ax, word ptr ds:[7A0Ch]	;@5D87A
	mov	dx, word ptr ds:[7A0Ah]	;@5D87D
	mov	word ptr [bp-3Eh], ax	;@5D881
	mov	word ptr [bp-40h], dx	;@5D884
	mov	ax, word ptr ds:[7A10h]	;@5D887
	mov	dx, word ptr ds:[7A0Eh]	;@5D88A
	mov	word ptr [bp-3Ah], ax	;@5D88E
	mov	word ptr [bp-3Ch], dx	;@5D891
	mov	byte ptr [bp-34h], 5Eh	;@5D894
	mov	byte ptr [bp-33h], 0	;@5D898
	lea	ax, [bp-40h]	;@5D89C
	mov	word ptr ds:[7A0Ch], ss	;@5D89F
	mov	word ptr ds:[7A0Ah], ax	;@5D8A3
	lea	ax, [bp-40h]	;@5D8A6
	mov	word ptr ds:[7A10h], ss	;@5D8A9
	mov	word ptr ds:[7A0Eh], ax	;@5D8AD
	les	bx, dword ptr [bp+4]	;@5D8B0
	mov	word ptr es:[bx], 0	;@5D8B3
	push	word ptr [bp+6]	;@5D8B8
	push	word ptr [bp+4]	;@5D8BB
	call	PARSE_STATEMENT_C	;@5D8BE
	cmp	word ptr ds:[7A14h], 0	;@5D8C1
	jne	@@123	;@5D8C6
	call	far ptr PM_0C2F9	;@5D8C8
	mov	word ptr ds:[7A14h], ax	;@5D8CD
	push	word ptr ds:[60F8h]	;@5D8D0
	push	word ptr ds:[7A14h]	;@5D8D4
	push	word ptr ds:[7A08h]	;@5D8D8
	call	far ptr PM_0C303	;@5D8DC
	jmp	short @@124	;@5D8E1
@@123:	cmp	byte ptr [bp-33h], 0	;@5D8E3
	je	@@125	;@5D8E7
@@124:	les	bx, dword ptr [bp+4]	;@5D8E9
	mov	word ptr es:[bx], 1	;@5D8EC
@@125:	push	word ptr [bp-4]	;@5D8F1
	push	word ptr ds:[7A14h]	;@5D8F4
	push	word ptr ds:[7A12h]	;@5D8F8
	call	far ptr PM_0C326	;@5D8FC
	mov	ax, word ptr [bp-14h]	;@5D901
	mov	word ptr ds:[7A12h], ax	;@5D904
	mov	ax, word ptr [bp-18h]	;@5D907
	mov	word ptr ds:[7A14h], ax	;@5D90A
	push	word ptr ds:[60F8h]	;@5D90D
	push	word ptr [bp-38h]	;@5D911
	push	word ptr ds:[7A08h]	;@5D914
	call	far ptr PM_0C303	;@5D918
	mov	ax, word ptr [bp-3Eh]	;@5D91D
	mov	dx, word ptr [bp-40h]	;@5D920
	mov	word ptr ds:[7A0Ch], ax	;@5D923
	mov	word ptr ds:[7A0Ah], dx	;@5D926
	mov	ax, word ptr [bp-3Ah]	;@5D92A
	mov	dx, word ptr [bp-3Ch]	;@5D92D
	mov	word ptr ds:[7A10h], ax	;@5D930
	mov	word ptr ds:[7A0Eh], dx	;@5D933
	jmp	@@166	;@5D937
	push	word ptr [bp+6]	;@5D93A
	push	word ptr [bp+4]	;@5D93D
	call	WARN_IF_UNREACHABLE	;@5D940
	cmp	byte ptr ds:[7A19h], 0	;@5D943
	je	@@126	;@5D948
	mov	byte ptr ds:[7A19h], 0	;@5D94A
	mov	ax, word ptr ds:[847Ch]	;@5D94F
	jmp	short @@127	;@5D952
@@126:	call	far ptr PM_0B746	;@5D954
@@127:	cmp	ax, 7	;@5D959
	je	@@128	;@5D95C
	push	ds	;@5D95E
	mov	ax, 365Ah	;@5D95F
	push	ax	;@5D962
	mov	ax, 40h	;@5D963
	push	ax	;@5D966
	call	far ptr PM_0BFD8	;@5D967
	add	sp, 6	;@5D96C
	jmp	@@166	;@5D96F
@@128:	mov	ax, word ptr ds:[7A0Ah]	;@5D972
	or	ax, word ptr ds:[7A0Ch]	;@5D975
	je	@@129	;@5D979
	les	bx, dword ptr ds:[7A0Ah]	;@5D97B
	cmp	word ptr es:[bx+8], 0	;@5D97F
	jne	@@130	;@5D984
@@129:	mov	ax, 71h	;@5D986
	push	ax	;@5D989
	call	far ptr PM_0061D	;@5D98A
	inc	sp	;@5D98F
	inc	sp	;@5D990
	jmp	short @@131	;@5D991
@@130:	les	bx, dword ptr ds:[7A0Ah]	;@5D993
	push	word ptr es:[bx+8]	;@5D997
	push	word ptr [bp-22h]	;@5D99B
	push	word ptr [bp-24h]	;@5D99E
	push	word ptr ds:[847Fh]	;@5D9A1
	push	word ptr ds:[8481h]	;@5D9A5
	call	EMIT_JUMP	;@5D9A9
	les	bx, dword ptr ds:[7A0Ah]	;@5D9AC
	mov	byte ptr es:[bx+0Dh], 1	;@5D9B0
@@131:	les	bx, dword ptr [bp+4]	;@5D9B5
	mov	word ptr es:[bx], 0	;@5D9B8
	jmp	@@166	;@5D9BD
	push	word ptr [bp+6]	;@5D9C0
	push	word ptr [bp+4]	;@5D9C3
	call	WARN_IF_UNREACHABLE	;@5D9C6
	cmp	byte ptr ds:[7A19h], 0	;@5D9C9
	je	@@132	;@5D9CE
	mov	byte ptr ds:[7A19h], 0	;@5D9D0
	mov	ax, word ptr ds:[847Ch]	;@5D9D5
	jmp	short @@133	;@5D9D8
@@132:	call	far ptr PM_0B746	;@5D9DA
@@133:	cmp	ax, 7	;@5D9DF
	je	@@134	;@5D9E2
	push	ds	;@5D9E4
	mov	ax, 3660h	;@5D9E5
	push	ax	;@5D9E8
	mov	ax, 40h	;@5D9E9
	push	ax	;@5D9EC
	call	far ptr PM_0BFD8	;@5D9ED
	add	sp, 6	;@5D9F2
	jmp	@@166	;@5D9F5
@@134:	mov	ax, word ptr ds:[7A0Ah]	;@5D9F8
	or	ax, word ptr ds:[7A0Ch]	;@5D9FB
	je	@@135	;@5D9FF
	les	bx, dword ptr ds:[7A0Ah]	;@5DA01
	cmp	word ptr es:[bx+0Ah], 0	;@5DA05
	jne	@@136	;@5DA0A
@@135:	mov	ax, 77h	;@5DA0C
	push	ax	;@5DA0F
	call	far ptr PM_0061D	;@5DA10
	inc	sp	;@5DA15
	inc	sp	;@5DA16
	jmp	short @@137	;@5DA17
@@136:	les	bx, dword ptr ds:[7A0Ah]	;@5DA19
	push	word ptr es:[bx+0Ah]	;@5DA1D
	push	word ptr [bp-22h]	;@5DA21
	push	word ptr [bp-24h]	;@5DA24
	push	word ptr ds:[847Fh]	;@5DA27
	push	word ptr ds:[8481h]	;@5DA2B
	call	EMIT_JUMP	;@5DA2F
@@137:	les	bx, dword ptr [bp+4]	;@5DA32
	mov	word ptr es:[bx], 0	;@5DA35
	jmp	@@166	;@5DA3A
	push	word ptr [bp+6]	;@5DA3D
	push	word ptr [bp+4]	;@5DA40
	call	WARN_IF_UNREACHABLE	;@5DA43
	les	bx, dword ptr [bp+4]	;@5DA46
	mov	word ptr es:[bx], 0	;@5DA49
	cmp	byte ptr ds:[7A19h], 0	;@5DA4E
	je	@@138	;@5DA53
	mov	byte ptr ds:[7A19h], 0	;@5DA55
	mov	ax, word ptr ds:[847Ch]	;@5DA5A
	jmp	short @@139	;@5DA5D
@@138:	call	far ptr PM_0B746	;@5DA5F
@@139:	cmp	ax, 7	;@5DA64
	je	@@144	;@5DA67
	xor	ax, ax	;@5DA69
	push	ax	;@5DA6B
	push	ax	;@5DA6C
	call	far ptr PM_0BFFA	;@5DA6D
	mov	si, ax	;@5DA72
	or	si, si	;@5DA74
	jne	@@140	;@5DA76
	jmp	@@166	;@5DA78
@@140:	mov	es, word ptr ds:[65B6h]	;@5DA7B
	mov	bx, word ptr ds:[60FAh]	;@5DA7F
	cmp	byte ptr es:[bx], 0Ch	;@5DA83
	jne	@@141	;@5DA87
	mov	ax, 179h	;@5DA89
	push	ax	;@5DA8C
	call	far ptr PM_0067F	;@5DA8D
	inc	sp	;@5DA92
	inc	sp	;@5DA93
	jmp	short @@142	;@5DA94
@@141:	push	si	;@5DA96
	push	word ptr ds:[60FAh]	;@5DA97
	call	far ptr PM_0C022	;@5DA9B
	mov	si, ax	;@5DAA0
@@142:	cmp	byte ptr ds:[60FCh], 1	;@5DAA2
	jne	@@143	;@5DAA7
	mov	ax, 157h	;@5DAA9
	push	ax	;@5DAAC
	call	far ptr PM_0067F	;@5DAAD
	inc	sp	;@5DAB2
	inc	sp	;@5DAB3
@@143:	mov	byte ptr ds:[60FCh], 2	;@5DAB4
	cmp	word ptr ds:[847Ch], 7	;@5DAB9
	je	@@148	;@5DABE
	push	ds	;@5DAC0
	mov	ax, 3669h	;@5DAC1
	push	ax	;@5DAC4
	mov	ax, 40h	;@5DAC5
	push	ax	;@5DAC8
	call	far ptr PM_0BFD8	;@5DAC9
	add	sp, 6	;@5DACE
	jmp	short @@148	;@5DAD1
@@144:	mov	ax, word ptr ds:[60FAh]	;@5DAD3
	cmp	ax, word ptr ds:[79FEh]	;@5DAD6
	je	@@145	;@5DADA
	mov	es, word ptr ds:[65B6h]	;@5DADC
	mov	bx, word ptr ds:[60FAh]	;@5DAE0
	cmp	byte ptr es:[bx], 0Ch	;@5DAE4
	je	@@145	;@5DAE8
	mov	ax, 16Fh	;@5DAEA
	jmp	short @@146	;@5DAED
@@145:	cmp	byte ptr ds:[60FCh], 2	;@5DAEF
	jne	@@147	;@5DAF4
	mov	ax, 157h	;@5DAF6
@@146:	push	ax	;@5DAF9
	call	far ptr PM_0067F	;@5DAFA
	inc	sp	;@5DAFF
	inc	sp	;@5DB00
@@147:	mov	byte ptr ds:[60FCh], 1	;@5DB01
	xor	si, si	;@5DB06
@@148:	push	si	;@5DB08
	nop	;@5DB09
	push	cs	;@5DB0A
	call	MARK_SYMBOLS_REFERENCED_O132	;@5DB0B
	push	si	;@5DB0E
	call	far ptr PM_0C06F	;@5DB0F
	mov	si, ax	;@5DB14
	mov	es, word ptr ds:[65B6h]	;@5DB16
	mov	bx, word ptr ds:[60FAh]	;@5DB1A
	cmp	byte ptr es:[bx], 13h	;@5DB1E
	jne	@@149	;@5DB22
	push	si	;@5DB24
	call	COPY_STRUCT_RETURN	;@5DB25
	mov	si, ax	;@5DB28
@@149:	push	si	;@5DB2A
	push	word ptr [bp-22h]	;@5DB2B
	push	word ptr [bp-24h]	;@5DB2E
	push	word ptr ds:[847Fh]	;@5DB31
	push	word ptr ds:[8481h]	;@5DB35
	call	far ptr PM_0C31C	;@5DB39
	mov	word ptr [bp-4], ax	;@5DB3E
	push	word ptr ds:[60F8h]	;@5DB41
	push	word ptr [bp-4]	;@5DB45
	push	word ptr ds:[7A08h]	;@5DB48
	call	far ptr PM_0C303	;@5DB4C
	jmp	@@166	;@5DB51
	xor	ax, ax	;@5DB54
	push	ax	;@5DB56
	les	bx, dword ptr [bp+4]	;@5DB57
	push	word ptr es:[bx]	;@5DB5A
	push	cs	;@5DB5D
	call	PARSE_BLOCK_BODY_O132	;@5DB5E
	les	bx, dword ptr [bp+4]	;@5DB61
	mov	word ptr es:[bx], ax	;@5DB64
	jmp	@@166	;@5DB67
	push	word ptr [bp+6]	;@5DB6A
	push	word ptr [bp+4]	;@5DB6D
	call	WARN_IF_UNREACHABLE	;@5DB70
	cmp	byte ptr ds:[7A19h], 0	;@5DB73
	je	@@150	;@5DB78
	mov	byte ptr ds:[7A19h], 0	;@5DB7A
	mov	ax, word ptr ds:[847Ch]	;@5DB7F
	jmp	short @@151	;@5DB82
@@150:	call	far ptr PM_0B746	;@5DB84
@@151:	cmp	ax, 31h	;@5DB89
	je	@@152	;@5DB8C
	xor	ax, ax	;@5DB8E
	xor	dx, dx	;@5DB90
	push	ax	;@5DB92
	push	dx	;@5DB93
	mov	ax, 33h	;@5DB94
	push	ax	;@5DB97
	call	far ptr PM_0BFD8	;@5DB98
	add	sp, 6	;@5DB9D
	jmp	@@166	;@5DBA0
@@152:	push	word ptr ds:[8485h]	;@5DBA3
	push	word ptr ds:[8834h]	;@5DBA7
	mov	al, 1	;@5DBAB
	push	ax	;@5DBAD
	call	far ptr PM_0C06A	;@5DBAE
	mov	word ptr [bp-20h], ax	;@5DBB3
	cmp	word ptr [bp-20h], 0	;@5DBB6
	jne	@@153	;@5DBBA
	push	word ptr ds:[8485h]	;@5DBBC
	push	word ptr ds:[8834h]	;@5DBC0
	mov	al, 1	;@5DBC4
	push	ax	;@5DBC6
	mov	ax, 3	;@5DBC7
	push	ax	;@5DBCA
	xor	ax, ax	;@5DBCB
	push	ax	;@5DBCD
	push	ax	;@5DBCE
	push	ax	;@5DBCF
	call	far ptr PM_0C0BA	;@5DBD0
	mov	word ptr [bp-20h], ax	;@5DBD5
	call	far ptr PM_0C2F9	;@5DBD8
	mov	bx, word ptr [bp-20h]	;@5DBDD
	mov	es, word ptr ds:[65DEh]	;@5DBE0
	mov	word ptr es:[bx+0Eh], ax	;@5DBE4
@@153:	mov	bx, word ptr [bp-20h]	;@5DBE8
	mov	es, word ptr ds:[65DEh]	;@5DBEB
	or	word ptr es:[bx+6], 80h	;@5DBEF
	push	word ptr es:[bx+0Eh]	;@5DBF5
	push	word ptr [bp-22h]	;@5DBF9
	push	word ptr [bp-24h]	;@5DBFC
	push	word ptr ds:[847Fh]	;@5DBFF
	push	word ptr ds:[8481h]	;@5DC03
	call	EMIT_JUMP	;@5DC07
	cmp	byte ptr ds:[7A19h], 0	;@5DC0A
	je	@@154	;@5DC0F
	mov	byte ptr ds:[7A19h], 0	;@5DC11
	mov	ax, word ptr ds:[847Ch]	;@5DC16
	jmp	short @@155	;@5DC19
@@154:	call	far ptr PM_0B746	;@5DC1B
@@155:	cmp	ax, 7	;@5DC20
	je	@@156	;@5DC23
	push	ds	;@5DC25
	mov	ax, 3670h	;@5DC26
	push	ax	;@5DC29
	mov	ax, 40h	;@5DC2A
	push	ax	;@5DC2D
	call	far ptr PM_0BFD8	;@5DC2E
	add	sp, 6	;@5DC33
@@156:	les	bx, dword ptr [bp+4]	;@5DC36
	mov	word ptr es:[bx], 0	;@5DC39
	jmp	@@166	;@5DC3E
@@157:	mov	ax, word ptr ds:[8485h]	;@5DC41
	mov	word ptr [bp-0Eh], ax	;@5DC44
	cmp	byte ptr ds:[7A19h], 0	;@5DC47
	je	@@158	;@5DC4C
	mov	byte ptr ds:[7A19h], 0	;@5DC4E
	mov	ax, word ptr ds:[847Ch]	;@5DC53
	jmp	short @@159	;@5DC56
@@158:	call	far ptr PM_0B746	;@5DC58
@@159:	cmp	ax, 21h	;@5DC5D
	je	@@160	;@5DC60
	jmp	@@164	;@5DC62
@@160:	push	word ptr [bp-0Eh]	;@5DC65
	push	word ptr ds:[8834h]	;@5DC68
	mov	al, 1	;@5DC6C
	push	ax	;@5DC6E
	call	far ptr PM_0C06A	;@5DC6F
	mov	word ptr [bp-20h], ax	;@5DC74
	les	bx, dword ptr [bp+4]	;@5DC77
	mov	word ptr es:[bx], 1	;@5DC7A
	mov	word ptr ds:[7A16h], 1	;@5DC7F
	cmp	word ptr [bp-20h], 0	;@5DC85
	jne	@@161	;@5DC89
	push	word ptr [bp-0Eh]	;@5DC8B
	push	word ptr ds:[8834h]	;@5DC8E
	mov	al, 1	;@5DC92
	push	ax	;@5DC94
	mov	ax, 3	;@5DC95
	push	ax	;@5DC98
	xor	ax, ax	;@5DC99
	push	ax	;@5DC9B
	push	ax	;@5DC9C
	mov	ax, 40h	;@5DC9D
	push	ax	;@5DCA0
	call	far ptr PM_0C0BA	;@5DCA1
	mov	word ptr [bp-20h], ax	;@5DCA6
	call	far ptr PM_0C2F9	;@5DCA9
	mov	bx, word ptr [bp-20h]	;@5DCAE
	mov	es, word ptr ds:[65DEh]	;@5DCB1
	mov	word ptr es:[bx+0Eh], ax	;@5DCB5
	jmp	short @@163	;@5DCB9
@@161:	mov	bx, word ptr [bp-20h]	;@5DCBB
	mov	es, word ptr ds:[65DEh]	;@5DCBE
	test	word ptr es:[bx+6], 40h	;@5DCC2
	je	@@162	;@5DCC8
	mov	word ptr ds:[616Ah], 0	;@5DCCA
	push	word ptr es:[bx+2]	;@5DCD0
	call	far ptr PM_0AECA	;@5DCD4
	push	dx	;@5DCD9
	push	ax	;@5DCDA
	mov	ax, 0ADh	;@5DCDB
	push	ax	;@5DCDE
	call	far ptr PM_0061D	;@5DCDF
	add	sp, 6	;@5DCE4
	jmp	@@1	;@5DCE7
@@162:	mov	bx, word ptr [bp-20h]	;@5DCEA
	mov	es, word ptr ds:[65DEh]	;@5DCED
	db	26h, 81h, 4Fh, 6, 40h, 0	; or word ptr es:[bx+6], 40h	;@5DCF1
@@163:	db	0FFh, 36h, 0F8h, 60h	; push word ptr ds:[60F8h]	;@5DCF7
	mov	bx, word ptr [bp-20h]	;@5DCFB
	mov	es, word ptr ds:[65DEh]	;@5DCFE
	push	word ptr es:[bx+0Eh]	;@5DD02
	push	word ptr ds:[7A08h]	;@5DD06
	call	far ptr PM_0C303	;@5DD0A
	jmp	@@1	;@5DD0F
@@164:	push	word ptr [bp+6]	;@5DD12
	push	word ptr [bp+4]	;@5DD15
	call	WARN_IF_UNREACHABLE	;@5DD18
	push	word ptr [bp-0Eh]	;@5DD1B
	xor	ax, ax	;@5DD1E
	push	ax	;@5DD20
	call	far ptr PM_0BFFA	;@5DD21
	mov	si, ax	;@5DD26
	or	si, si	;@5DD28
	je	@@166	;@5DD2A
	push	si	;@5DD2C
	nop	;@5DD2D
	push	cs	;@5DD2E
	call	CHECK_EXPRESSION_EFFECT_O132	;@5DD2F
	push	si	;@5DD32
	call	far ptr PM_0C074_410	;@5DD33
	mov	si, ax	;@5DD38
	push	si	;@5DD3A
	push	word ptr [bp-22h]	;@5DD3B
	push	word ptr [bp-24h]	;@5DD3E
	push	word ptr ds:[847Fh]	;@5DD41
	push	word ptr ds:[8481h]	;@5DD45
	call	far ptr PM_0C335	;@5DD49
	mov	word ptr [bp-4], ax	;@5DD4E
	push	word ptr ds:[60F8h]	;@5DD51
	push	word ptr [bp-4]	;@5DD55
	push	word ptr ds:[7A08h]	;@5DD58
	call	far ptr PM_0C303	;@5DD5C
	cmp	word ptr ds:[847Ch], 7	;@5DD61
	je	@@165	;@5DD66
	xor	ax, ax	;@5DD68
	xor	dx, dx	;@5DD6A
	push	ax	;@5DD6C
	push	dx	;@5DD6D
	mov	ax, 0EAh	;@5DD6E
	push	ax	;@5DD71
	call	far ptr PM_0BFD8	;@5DD72
	add	sp, 6	;@5DD77
@@165:	les	bx, dword ptr [bp+4]	;@5DD7A
	mov	word ptr es:[bx], 1	;@5DD7D
@@166:	pop	di	;@5DD82
	pop	si	;@5DD83
	mov	sp, bp	;@5DD84
	pop	bp	;@5DD86
	dec	bp	;@5DD87
	ret	4	;@5DD88
	db	0Dh, 0Bh, 2Bh, 9, 0F0h, 0Ch, 0CDh, 0Fh, 0CAh, 0Eh, 50h, 0Fh, 45h	;@5DD8B
	db	3, 32h, 2
	db	0D6h, 3, 0FAh, 10h, 0F5h, 3, 0E7h, 3	;@5DD9B
	db	0C8h, 3, 0A2h, 12h, 0A2h, 12h, 0A2h, 12h, 0A2h, 12h, 0E4h, 10h	;@5DDA3
	db	0C3h, 3, 12h, 13h
CLASSIFY_CONDITION:	inc	bp	;@5DDB3
	push	bp	;@5DDB4
	mov	bp, sp	;@5DDB5
	push	si	;@5DDB7
	mov	si, word ptr [bp+4]	;@5DDB8
	mov	es, word ptr ds:[83A2h]	;@5DDBB
	cmp	word ptr es:[si+2], 13h	;@5DDBF
	jne	@@1	;@5DDC4
	mov	ax, 54h	;@5DDC6
	push	ax	;@5DDC9
	call	far ptr PM_0061D	;@5DDCA
	inc	sp	;@5DDCF
	inc	sp	;@5DDD0
@@1:	mov	es, word ptr ds:[83A2h]	;@5DDD1
	mov	ax, word ptr es:[si]	;@5DDD5
	cmp	ax, 2	;@5DDD8
	je	@@2	;@5DDDB
	cmp	ax, 12h	;@5DDDD
	je	@@5	;@5DDE0
	cmp	ax, 32h	;@5DDE2
	je	@@4	;@5DDE5
	jmp	short @@6	;@5DDE7
@@2:	mov	es, word ptr ds:[83A2h]	;@5DDE9
	mov	ax, word ptr es:[si+0Ah]	;@5DDED
	or	ax, word ptr es:[si+0Ch]	;@5DDF1
	jne	@@3	;@5DDF5
	mov	ax, 0FFFFh	;@5DDF7
	jmp	short @@7	;@5DDFA
@@3:	mov	ax, 1	;@5DDFC
	jmp	short @@7	;@5DDFF
@@4:	mov	ax, 1	;@5DE01
	jmp	short @@7	;@5DE04
@@5:	mov	ax, 16Eh	;@5DE06
	push	ax	;@5DE09
	call	far ptr PM_0067F	;@5DE0A
	inc	sp	;@5DE0F
	inc	sp	;@5DE10
	jmp	short @@6	;@5DE11
@@6:	xor	ax, ax	;@5DE13
@@7:	pop	si	;@5DE15
	pop	bp	;@5DE16
	dec	bp	;@5DE17
	ret	2	;@5DE18
BRANCH_IF_FALSE:	inc	bp	;@5DE1B
	push	bp	;@5DE1C
	mov	bp, sp	;@5DE1D
	dec	sp	;@5DE1F
	dec	sp	;@5DE20
	push	si	;@5DE21
	push	di	;@5DE22
	mov	si, word ptr [bp+0Eh]	;@5DE23
	push	si	;@5DE26
	call	far ptr PM_0C02C	;@5DE27
	mov	si, ax	;@5DE2C
	push	si	;@5DE2E
	call	far ptr PM_0C06F	;@5DE2F
	mov	si, ax	;@5DE34
	push	si	;@5DE36
	call	CLASSIFY_CONDITION	;@5DE37
	mov	di, ax	;@5DE3A
	push	si	;@5DE3C
	nop	;@5DE3D
	push	cs	;@5DE3E
	call	MARK_SYMBOLS_REFERENCED_O132	;@5DE3F
	or	di, di	;@5DE42
	jge	@@1	;@5DE44
	push	word ptr [bp+0Ch]	;@5DE46
	push	word ptr [bp+0Ah]	;@5DE49
	push	word ptr [bp+8]	;@5DE4C
	push	word ptr [bp+6]	;@5DE4F
	push	word ptr [bp+4]	;@5DE52
	call	EMIT_JUMP	;@5DE55
	jmp	short @@2	;@5DE58
@@1:	or	di, di	;@5DE5A
	jne	@@2	;@5DE5C
	xor	ax, ax	;@5DE5E
	push	ax	;@5DE60
	push	si	;@5DE61
	push	word ptr [bp+0Ch]	;@5DE62
	push	word ptr [bp+0Ah]	;@5DE65
	push	word ptr [bp+8]	;@5DE68
	push	word ptr [bp+6]	;@5DE6B
	push	word ptr [bp+4]	;@5DE6E
	call	far ptr PM_0C308	;@5DE71
	mov	word ptr [bp-2], ax	;@5DE76
	push	word ptr ds:[60F8h]	;@5DE79
	push	word ptr [bp-2]	;@5DE7D
	push	word ptr ds:[7A08h]	;@5DE80
	call	far ptr PM_0C303	;@5DE84
@@2:	mov	ax, di	;@5DE89
	pop	di	;@5DE8B
	pop	si	;@5DE8C
	mov	sp, bp	;@5DE8D
	pop	bp	;@5DE8F
	dec	bp	;@5DE90
	ret	0Ch	;@5DE91
BRANCH_IF_TRUE:	inc	bp	;@5DE94
	push	bp	;@5DE95
	mov	bp, sp	;@5DE96
	dec	sp	;@5DE98
	dec	sp	;@5DE99
	push	si	;@5DE9A
	push	di	;@5DE9B
	mov	si, word ptr [bp+0Eh]	;@5DE9C
	push	si	;@5DE9F
	call	far ptr PM_0C02C	;@5DEA0
	mov	si, ax	;@5DEA5
	push	si	;@5DEA7
	call	far ptr PM_0C06F	;@5DEA8
	mov	si, ax	;@5DEAD
	push	si	;@5DEAF
	call	CLASSIFY_CONDITION	;@5DEB0
	mov	di, ax	;@5DEB3
	or	di, di	;@5DEB5
	jle	@@1	;@5DEB7
	push	word ptr [bp+0Ch]	;@5DEB9
	push	word ptr [bp+0Ah]	;@5DEBC
	push	word ptr [bp+8]	;@5DEBF
	push	word ptr [bp+6]	;@5DEC2
	push	word ptr [bp+4]	;@5DEC5
	call	EMIT_JUMP	;@5DEC8
	jmp	short @@2	;@5DECB
@@1:	or	di, di	;@5DECD
	jne	@@2	;@5DECF
	mov	ax, 1	;@5DED1
	push	ax	;@5DED4
	push	si	;@5DED5
	push	word ptr [bp+0Ch]	;@5DED6
	push	word ptr [bp+0Ah]	;@5DED9
	push	word ptr [bp+8]	;@5DEDC
	push	word ptr [bp+6]	;@5DEDF
	push	word ptr [bp+4]	;@5DEE2
	call	far ptr PM_0C308	;@5DEE5
	mov	word ptr [bp-2], ax	;@5DEEA
	push	word ptr ds:[60F8h]	;@5DEED
	push	word ptr [bp-2]	;@5DEF1
	push	word ptr ds:[7A08h]	;@5DEF4
	call	far ptr PM_0C303	;@5DEF8
@@2:	mov	ax, di	;@5DEFD
	pop	di	;@5DEFF
	pop	si	;@5DF00
	mov	sp, bp	;@5DF01
	pop	bp	;@5DF03
	dec	bp	;@5DF04
	ret	0Ch	;@5DF05
EMIT_JUMP:	inc	bp	;@5DF08
	push	bp	;@5DF09
	mov	bp, sp	;@5DF0A
	push	word ptr ds:[60F8h]	;@5DF0C
	push	word ptr [bp+0Ch]	;@5DF10
	push	word ptr [bp+0Ah]	;@5DF13
	push	word ptr [bp+8]	;@5DF16
	push	word ptr [bp+6]	;@5DF19
	push	word ptr [bp+4]	;@5DF1C
	call	far ptr PM_0C2F4	;@5DF1F
	push	ax	;@5DF24
	push	word ptr ds:[7A08h]	;@5DF25
	call	far ptr PM_0C303	;@5DF29
	pop	bp	;@5DF2E
	dec	bp	;@5DF2F
	ret	0Ah	;@5DF30
CHECK_EXPRESSION_EFFECT_O132:	push	bp	;@5DF33
	mov	bp, sp	;@5DF34
	push	si	;@5DF36
	push	di	;@5DF37
	mov	si, word ptr [bp+6]	;@5DF38
	or	si, si	;@5DF3B
	jne	@@1	;@5DF3D
	jmp	@@13	;@5DF3F
@@1:	mov	es, word ptr ds:[83A2h]	;@5DF42
	cmp	word ptr es:[si+2], 0	;@5DF46
	jne	@@2	;@5DF4B
	jmp	@@13	;@5DF4D
@@2:	mov	es, word ptr ds:[83A2h]	;@5DF50
	cmp	word ptr es:[si], 2Ah	;@5DF54
	jne	@@3	;@5DF58
	push	word ptr es:[si+0Ah]	;@5DF5A
	push	cs	;@5DF5E
	call	CHECK_EXPRESSION_EFFECT_O132	;@5DF5F
	mov	es, word ptr ds:[83A2h]	;@5DF62
	push	word ptr es:[si+0Ch]	;@5DF66
	push	cs	;@5DF6A
	call	CHECK_EXPRESSION_EFFECT_O132	;@5DF6B
	jmp	@@13	;@5DF6E
@@3:	mov	es, word ptr ds:[83A2h]	;@5DF71
	cmp	word ptr es:[si], 25h	;@5DF75
	jne	@@7	;@5DF79
	cmp	word ptr es:[si+0Ch], 0	;@5DF7B
	jne	@@4	;@5DF80
	jmp	@@13	;@5DF82
@@4:	mov	es, word ptr ds:[83A2h]	;@5DF85
	mov	bx, word ptr es:[si+0Ch]	;@5DF89
	mov	di, word ptr es:[bx+0Ah]	;@5DF8D
	cmp	word ptr es:[di], 35h	;@5DF91
	jne	@@5	;@5DF95
	cmp	word ptr es:[di+2], 0Ch	;@5DF97
	je	@@5	;@5DF9C
	mov	di, word ptr es:[di+0Ah]	;@5DF9E
@@5:	push	di	;@5DFA2
	push	cs	;@5DFA3
	call	CHECK_EXPRESSION_EFFECT_O132	;@5DFA4
	mov	es, word ptr ds:[83A2h]	;@5DFA7
	mov	bx, word ptr es:[si+0Ch]	;@5DFAB
	mov	di, word ptr es:[bx+0Ch]	;@5DFAF
	cmp	word ptr es:[di], 35h	;@5DFB3
	jne	@@6	;@5DFB7
	cmp	word ptr es:[di+2], 0Ch	;@5DFB9
	je	@@6	;@5DFBE
	mov	di, word ptr es:[di+0Ah]	;@5DFC0
@@6:	push	di	;@5DFC4
	push	cs	;@5DFC5
	call	CHECK_EXPRESSION_EFFECT_O132	;@5DFC6
	mov	es, word ptr ds:[83A2h]	;@5DFC9
	push	word ptr es:[si+0Ah]	;@5DFCD
	jmp	short @@12	;@5DFD1
@@7:	mov	es, word ptr ds:[83A2h]	;@5DFD3
	cmp	word ptr es:[si], 23h	;@5DFD7
	jne	@@8	;@5DFDB
	mov	word ptr es:[si], 13h	;@5DFDD
	jmp	short @@11	;@5DFE2
@@8:	mov	es, word ptr ds:[83A2h]	;@5DFE4
	cmp	word ptr es:[si], 24h	;@5DFE8
	jne	@@9	;@5DFEC
	mov	word ptr es:[si], 14h	;@5DFEE
	jmp	short @@11	;@5DFF3
@@9:	mov	es, word ptr ds:[83A2h]	;@5DFF5
	cmp	word ptr es:[si], 5	;@5DFF9
	jne	@@10	;@5DFFD
	mov	bx, word ptr es:[si+0Ah]	;@5DFFF
	mov	es, word ptr ds:[65DEh]	;@5E003
	cmp	word ptr es:[bx+2], 0	;@5E007
	je	@@13	;@5E00C
@@10:	mov	es, word ptr ds:[83A2h]	;@5E00E
	cmp	word ptr es:[si+2], 0Ch	;@5E012
	je	@@11	;@5E017
	mov	bx, word ptr es:[si]	;@5E019
	mov	al, byte ptr [bx+3606h]	;@5E01C
	cbw	;@5E020
	or	ax, ax	;@5E021
	jne	@@11	;@5E023
	mov	ax, 172h	;@5E025
	push	ax	;@5E028
	call	far ptr PM_0067F	;@5E029
	inc	sp	;@5E02E
	inc	sp	;@5E02F
@@11:	push	si	;@5E030
@@12:	nop	;@5E031
	push	cs	;@5E032
	call	MARK_SYMBOLS_REFERENCED_O132	;@5E033
@@13:	pop	di	;@5E036
	pop	si	;@5E037
	pop	bp	;@5E038
	retf	2	;@5E039
MARK_SYMBOLS_REFERENCED_O132:	push	bp	;@5E03C
	mov	bp, sp	;@5E03D
	push	si	;@5E03F
	push	di	;@5E040
	mov	di, word ptr [bp+6]	;@5E041
@@1:	or	di, di	;@5E044
	jne	@@2	;@5E046
	jmp	@@26	;@5E048
@@2:	mov	es, word ptr ds:[83A2h]	;@5E04B
	cmp	word ptr es:[di+2], 0	;@5E04F
	jne	@@3	;@5E054
	jmp	@@26	;@5E056
@@3:	mov	es, word ptr ds:[83A2h]	;@5E059
	mov	bx, word ptr es:[di]	;@5E05D
	cmp	bx, 6	;@5E060
	je	@@11	;@5E063
	jg	@@5	;@5E065
	dec	bx	;@5E067
	cmp	bx, 4	;@5E068
	jbe	@@4	;@5E06B
	jmp	@@24	;@5E06D
@@4:	shl	bx, 1	;@5E070
	jmp	word ptr cs:[bx+177Ah]	;@5E072
@@5:	cmp	bx, 2Ah	;@5E077
	jne	@@6	;@5E07A
	jmp	@@19	;@5E07C
@@6:	jg	@@8	;@5E07F
	cmp	bx, 7	;@5E081
	jne	@@7	;@5E084
	jmp	@@26	;@5E086
@@7:	cmp	bx, 12h	;@5E089
	je	@@13	;@5E08C
	jmp	@@24	;@5E08E
@@8:	cmp	bx, 32h	;@5E091
	jne	@@9	;@5E094
	jmp	@@21	;@5E096
@@9:	cmp	bx, 33h	;@5E099
	jne	@@10	;@5E09C
	jmp	@@20	;@5E09E
@@10:	jmp	@@24	;@5E0A1
@@11:	mov	es, word ptr ds:[83A2h]	;@5E0A4
	mov	bx, word ptr es:[di+0Ah]	;@5E0A8
	mov	es, word ptr ds:[65DEh]	;@5E0AC
	test	word ptr es:[bx+6], 40h	;@5E0B0
	jne	@@12	;@5E0B6
	mov	es, word ptr ds:[83A2h]	;@5E0B8
	push	word ptr es:[di+0Ah]	;@5E0BC
	call	far ptr PM_0C0C9	;@5E0C0
@@12:	mov	es, word ptr ds:[83A2h]	;@5E0C5
	mov	bx, word ptr es:[di+0Ah]	;@5E0C9
	mov	es, word ptr ds:[65DEh]	;@5E0CD
	or	word ptr es:[bx+6], 80h	;@5E0D1
	jmp	@@26	;@5E0D7
@@13:	mov	es, word ptr ds:[83A2h]	;@5E0DA
	cmp	word ptr es:[di+0Ch], 0	;@5E0DE
	je	@@14	;@5E0E3
	push	word ptr es:[di+0Ch]	;@5E0E5
	push	cs	;@5E0E9
	call	MARK_SYMBOLS_REFERENCED_O132	;@5E0EA
@@14:	mov	es, word ptr ds:[83A2h]	;@5E0ED
	mov	si, word ptr es:[di+0Ah]	;@5E0F1
	cmp	word ptr es:[si], 33h	;@5E0F5
	jne	@@15	;@5E0F9
	mov	si, word ptr es:[si+0Ah]	;@5E0FB
@@15:	mov	es, word ptr ds:[83A2h]	;@5E0FF
	cmp	word ptr es:[si], 1	;@5E103
	jne	@@16	;@5E107
	mov	bx, word ptr es:[si+0Ah]	;@5E109
	mov	es, word ptr ds:[65DEh]	;@5E10D
	or	word ptr es:[bx+6], 0C0h	;@5E111
	jmp	@@26	;@5E117
@@16:	mov	es, word ptr ds:[83A2h]	;@5E11A
	cmp	word ptr es:[si], 6	;@5E11E
	je	@@17	;@5E122
	cmp	word ptr es:[si], 5	;@5E124
	jne	@@18	;@5E128
@@17:	mov	es, word ptr ds:[83A2h]	;@5E12A
	mov	bx, word ptr es:[si+0Ah]	;@5E12E
	mov	es, word ptr ds:[65DEh]	;@5E132
	db	26h, 81h, 4Fh, 6, 40h, 0	; or word ptr es:[bx+6], 40h	;@5E136
	jmp	@@26	;@5E13C
@@18:	mov	di, si	;@5E13F
	jmp	@@1	;@5E141
@@19:	mov	es, word ptr ds:[83A2h]	;@5E144
	push	word ptr es:[di+0Ah]	;@5E148
	push	cs	;@5E14C
	call	CHECK_EXPRESSION_EFFECT_O132	;@5E14D
	mov	es, word ptr ds:[83A2h]	;@5E150
	mov	di, word ptr es:[di+0Ch]	;@5E154
	jmp	@@1	;@5E158
@@20:	mov	es, word ptr ds:[83A2h]	;@5E15B
	mov	di, word ptr es:[di+0Ah]	;@5E15F
	jmp	@@1	;@5E163
@@21:	mov	es, word ptr ds:[83A2h]	;@5E166
	mov	si, word ptr es:[di+0Ah]	;@5E16A
	cmp	word ptr es:[si], 1	;@5E16E
	je	@@22	;@5E172
	cmp	word ptr es:[si], 6	;@5E174
	je	@@22	;@5E178
	cmp	word ptr es:[si], 5	;@5E17A
	jne	@@23	;@5E17E
@@22:	mov	es, word ptr ds:[83A2h]	;@5E180
	mov	bx, word ptr es:[si+0Ah]	;@5E184
	mov	es, word ptr ds:[65DEh]	;@5E188
	or	word ptr es:[bx+6], 1C0h	;@5E18C
@@23:	mov	es, word ptr ds:[83A2h]	;@5E192
	cmp	word ptr es:[si+2], 11h	;@5E196
	jne	@@24	;@5E19B
	mov	bx, word ptr es:[si+8]	;@5E19D
	mov	es, word ptr ds:[65B6h]	;@5E1A1
	mov	ax, word ptr es:[bx+7]	;@5E1A5
	mov	es, word ptr ds:[83A2h]	;@5E1A9
	mov	word ptr es:[si+8], ax	;@5E1AD
	mov	bx, word ptr es:[si+8]	;@5E1B1
	mov	es, word ptr ds:[65B6h]	;@5E1B5
	mov	al, byte ptr es:[bx]	;@5E1B9
	mov	ah, 0	;@5E1BC
	mov	es, word ptr ds:[83A2h]	;@5E1BE
	mov	word ptr es:[si+2], ax	;@5E1C2
@@24:	mov	es, word ptr ds:[83A2h]	;@5E1C6
	cmp	word ptr es:[di+0Ah], 0	;@5E1CA
	je	@@25	;@5E1CF
	push	word ptr es:[di+0Ah]	;@5E1D1
	push	cs	;@5E1D5
	call	MARK_SYMBOLS_REFERENCED_O132	;@5E1D6
@@25:	mov	es, word ptr ds:[83A2h]	;@5E1D9
	mov	di, word ptr es:[di+0Ch]	;@5E1DD
	jmp	@@1	;@5E1E1
@@26:	pop	di	;@5E1E4
	pop	si	;@5E1E5
	pop	bp	;@5E1E6
	retf	2	;@5E1E7
	db	55h, 16h, 74h, 17h, 74h, 17h, 74h, 17h, 34h, 16h	;@5E1EA
COPY_STRUCT_RETURN:	inc	bp	;@5E1F4
	push	bp	;@5E1F5
	mov	bp, sp	;@5E1F6
	dec	sp	;@5E1F8
	dec	sp	;@5E1F9
	push	si	;@5E1FA
	push	di	;@5E1FB
	mov	si, word ptr [bp+4]	;@5E1FC
	or	si, si	;@5E1FF
	je	@@1	;@5E201
	mov	es, word ptr ds:[83A2h]	;@5E203
	cmp	word ptr es:[si], 0	;@5E207
	jne	@@2	;@5E20B
@@1:	jmp	@@5	;@5E20D
@@2:	mov	bx, word ptr ds:[60FAh]	;@5E210
	mov	es, word ptr ds:[65B6h]	;@5E214
	mov	ax, word ptr es:[bx+3]	;@5E218
	mov	word ptr [bp-2], ax	;@5E21C
	cmp	word ptr [bp-2], 1	;@5E21F
	je	@@3	;@5E223
	cmp	word ptr [bp-2], 2	;@5E225
	je	@@3	;@5E229
	cmp	word ptr [bp-2], 4	;@5E22B
	jne	@@4	;@5E22F
@@3:	jmp	@@5	;@5E231
@@4:	mov	ax, 5	;@5E234
	push	ax	;@5E237
	mov	bx, word ptr ds:[60FFh]	;@5E238
	mov	es, word ptr ds:[65DEh]	;@5E23C
	push	word ptr es:[bx+8]	;@5E240
	push	word ptr ds:[60FFh]	;@5E244
	xor	ax, ax	;@5E248
	push	ax	;@5E24A
	push	ax	;@5E24B
	call	dword ptr ds:[82D8h]	;@5E24C
	mov	di, ax	;@5E250
	mov	ax, 31h	;@5E252
	push	ax	;@5E255
	push	word ptr ds:[60FAh]	;@5E256
	push	di	;@5E25A
	xor	ax, ax	;@5E25B
	push	ax	;@5E25D
	call	dword ptr ds:[82D4h]	;@5E25E
	mov	di, ax	;@5E262
	mov	ax, 12h	;@5E264
	push	ax	;@5E267
	push	word ptr ds:[60FAh]	;@5E268
	push	di	;@5E26C
	push	si	;@5E26D
	call	dword ptr ds:[82D4h]	;@5E26E
	mov	si, ax	;@5E272
	mov	ax, 5	;@5E274
	push	ax	;@5E277
	mov	bx, word ptr ds:[60FFh]	;@5E278
	mov	es, word ptr ds:[65DEh]	;@5E27C
	push	word ptr es:[bx+8]	;@5E280
	push	word ptr ds:[60FFh]	;@5E284
	xor	ax, ax	;@5E288
	push	ax	;@5E28A
	push	ax	;@5E28B
	call	dword ptr ds:[82D8h]	;@5E28C
	mov	di, ax	;@5E290
	mov	ax, 31h	;@5E292
	push	ax	;@5E295
	push	word ptr ds:[60FAh]	;@5E296
	push	di	;@5E29A
	xor	ax, ax	;@5E29B
	push	ax	;@5E29D
	call	dword ptr ds:[82D4h]	;@5E29E
	mov	di, ax	;@5E2A2
	mov	ax, 2Ah	;@5E2A4
	push	ax	;@5E2A7
	push	word ptr ds:[60FAh]	;@5E2A8
	push	si	;@5E2AC
	push	di	;@5E2AD
	call	dword ptr ds:[82D4h]	;@5E2AE
	mov	si, ax	;@5E2B2
@@5:	mov	ax, si	;@5E2B4
	pop	di	;@5E2B6
	pop	si	;@5E2B7
	mov	sp, bp	;@5E2B8
	pop	bp	;@5E2BA
	dec	bp	;@5E2BB
	ret	2	;@5E2BC
O132	ends

G5E2BF	segment byte public 'CODE'
	db	0EEh, 3, 0E2h, 3, 0CFh, 3, 0BEh, 3, 0AAh, 3, 0A0h, 3, 8Bh, 3, 6Fh	;@5E2BF
	db	3, 61h, 3, 40h, 3, 0EEh, 2, 0DDh, 2, 0A1h, 2, 70h, 2, 57h, 2, 4Eh
	db	2, 0C1h, 1, 0A6h, 1, 91h, 1, 3Bh, 1, 31h, 1, 23h, 1, 7, 1, 0E3h
	db	0, 0A8h, 0, 0A2h, 0, 89h, 0, 73h, 0, 6Eh, 0, 5Ah, 0, 40h, 0, 2Dh
	db	0, 27h, 0, 0D8h, 7, 0CAh, 7, 0A8h, 7, 72h, 7, 46h, 7, 18h, 7, 0F3h
	db	6, 0D4h, 6, 0A2h, 6, 7Eh, 6, 5Ch, 6, 49h, 6, 33h, 6, 1Eh, 6, 10h
	db	6, 0F4h, 5, 0E0h, 5, 0C7h, 5, 0B7h, 5, 0AFh, 5, 89h, 5, 48h, 5
	db	2Fh, 5, 0Ch, 5, 0E4h, 4, 0B3h, 4, 6Ah, 4, 5Bh, 4, 4Fh, 4, 4Ah
	db	4, 2Eh, 4, 1Ah, 4, 0F6h, 0Bh, 0D0h, 0Bh, 0C1h, 0Bh, 0A2h, 0Bh
	db	8Ah, 0Bh, 82h, 0Bh, 62h, 0Bh, 46h, 0Bh, 32h, 0Bh, 5, 0Bh, 0EEh
	db	0Ah, 0D2h, 0Ah, 0BCh, 0Ah, 7Ah, 0Ah, 6Bh, 0Ah, 62h, 0Ah, 45h, 0Ah
	db	29h, 0Ah, 15h, 0Ah, 0EDh, 9, 0D9h, 9, 0BCh, 9, 81h, 9, 6Eh, 9
	db	62h, 9, 5Ah, 9, 26h, 9, 0E2h, 8, 0D2h, 8, 0BCh, 8, 0A6h, 8, 8Fh
	db	8, 59h, 8, 3Ah, 8, 0Bh, 8, 0F2h, 0Fh, 0A3h, 0Fh, 80h, 0Fh, 6Dh
	db	0Fh, 1Dh, 0Fh, 0FAh, 0Eh, 0E7h, 0Eh, 0ABh, 0Eh, 8Fh, 0Eh, 6Fh
	db	0Eh, 5Bh, 0Eh, 0EAh, 0Dh, 0DFh, 0Dh, 0C9h, 0Dh, 0B6h, 0Dh, 0A0h
	db	0Dh, 7Ah, 0Dh, 4Eh, 0Dh, 45h, 0Dh, 29h, 0Dh, 15h, 0Dh, 0EBh, 0Ch
	db	0B9h, 0Ch, 0A3h, 0Ch, 7Ch, 0Ch, 30h, 0Ch, 9, 0Ch, 0C2h, 13h, 0BAh
	db	13h, 9Dh, 13h, 5Dh, 13h, 5, 13h, 0EFh, 12h, 0DCh, 12h, 0C6h, 12h
	db	0B4h, 12h, 9Dh, 12h, 72h, 12h, 67h, 12h, 3Ch, 12h, 34h, 12h, 2
	db	12h, 0EBh, 11h, 0C1h, 11h, 0AEh, 11h, 6Bh, 11h, 63h, 11h, 41h
	db	11h, 2Bh, 11h, 17h, 11h, 0DFh, 10h, 0CCh, 10h, 0A2h, 10h, 8Dh
	db	10h, 5Ch, 10h, 40h, 10h, 2Eh, 10h, 20h, 10h, 0, 10h, 53h, 16h
	db	0BCh, 15h, 0BCh, 14h, 0B2h, 14h, 8Bh, 14h, 78h, 14h, 3Bh, 14h
	db	33h, 14h, 17h, 14h, 4, 14h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G5E2BF	ends

O133	segment para public 'CODE'
	assume	cs:O133
EXPR_POOL_IS_RESET_O133:	push	bp	;@5E430
	mov	bp, sp	;@5E431
	cmp	word ptr ds:[83A6h], 2	;@5E433
	jbe	@@1	;@5E438
	xor	ax, ax	;@5E43A
	jmp	short @@2	;@5E43C
@@1:	mov	ax, 1	;@5E43E
@@2:	pop	bp	;@5E441
	retf	;@5E442
RESET_EXPR_POOL_O133:	push	bp	;@5E443
	mov	bp, sp	;@5E444
	mov	word ptr ds:[83A8h], 0	;@5E446
	mov	word ptr ds:[83A6h], 2	;@5E44C
	pop	bp	;@5E452
	retf	;@5E453
NEW_EXPR_NODE_O133:	push	bp	;@5E454
	mov	bp, sp	;@5E455
	push	si	;@5E457
	push	di	;@5E458
	mov	di, word ptr [bp+0Ah]	;@5E459
	push	ds	;@5E45C
	mov	ax, 83A2h	;@5E45D
	push	ax	;@5E460
	mov	ax, 14h	;@5E461
	push	ax	;@5E464
	call	far ptr PM_0BF8F	;@5E465
	mov	si, ax	;@5E46A
	mov	es, word ptr ds:[83A2h]	;@5E46C
	mov	word ptr es:[si+8], di	;@5E470
	mov	al, byte ptr [bp+0Ch]	;@5E474
	cbw	;@5E477
	mov	word ptr es:[si], ax	;@5E478
	mov	word ptr es:[si+4], 0	;@5E47B
	mov	byte ptr es:[si+6], 0	;@5E481
	mov	byte ptr es:[si+7], 0	;@5E486
	or	di, di	;@5E48B
	je	@@1	;@5E48D
	push	di	;@5E48F
	call	dword ptr ds:[8378h]	;@5E490
	mov	ah, 0	;@5E494
	mov	es, word ptr ds:[83A2h]	;@5E496
	mov	word ptr es:[si+2], ax	;@5E49A
	jmp	short @@2	;@5E49E
@@1:	mov	es, word ptr ds:[83A2h]	;@5E4A0
	mov	word ptr es:[si+2], 0	;@5E4A4
@@2:	mov	es, word ptr ds:[83A2h]	;@5E4AA
	mov	ax, word ptr [bp+8]	;@5E4AE
	mov	word ptr es:[si+0Ah], ax	;@5E4B1
	mov	ax, word ptr [bp+6]	;@5E4B5
	mov	word ptr es:[si+0Ch], ax	;@5E4B8
	mov	ax, si	;@5E4BC
	pop	di	;@5E4BE
	pop	si	;@5E4BF
	pop	bp	;@5E4C0
	retf	8	;@5E4C1
NEW_EXPR_LEAF_O133:	push	bp	;@5E4C4
	mov	bp, sp	;@5E4C5
	push	si	;@5E4C7
	push	di	;@5E4C8
	mov	di, word ptr [bp+8]	;@5E4C9
	push	ds	;@5E4CC
	mov	ax, 83A2h	;@5E4CD
	push	ax	;@5E4D0
	mov	ax, 14h	;@5E4D1
	push	ax	;@5E4D4
	call	far ptr PM_0BF8F	;@5E4D5
	mov	si, ax	;@5E4DA
	mov	es, word ptr ds:[83A2h]	;@5E4DC
	mov	word ptr es:[si+8], di	;@5E4E0
	mov	al, byte ptr [bp+0Ah]	;@5E4E4
	cbw	;@5E4E7
	mov	word ptr es:[si], ax	;@5E4E8
	mov	word ptr es:[si+4], 0	;@5E4EB
	mov	byte ptr es:[si+6], 0	;@5E4F1
	mov	byte ptr es:[si+7], 0	;@5E4F6
	or	di, di	;@5E4FB
	je	@@1	;@5E4FD
	push	di	;@5E4FF
	call	dword ptr ds:[8378h]	;@5E500
	mov	ah, 0	;@5E504
	mov	es, word ptr ds:[83A2h]	;@5E506
	mov	word ptr es:[si+2], ax	;@5E50A
	jmp	short @@2	;@5E50E
@@1:	mov	es, word ptr ds:[83A2h]	;@5E510
	mov	word ptr es:[si+2], 0	;@5E514
@@2:	mov	es, word ptr ds:[83A2h]	;@5E51A
	mov	ax, word ptr [bp+6]	;@5E51E
	mov	word ptr es:[si+0Ch], ax	;@5E521
	mov	word ptr es:[si+0Ah], 0	;@5E525
	mov	ax, si	;@5E52B
	pop	di	;@5E52D
	pop	si	;@5E52E
	pop	bp	;@5E52F
	retf	6	;@5E530
NEW_EXPR_NODE_MODE_O133:	push	bp	;@5E533
	mov	bp, sp	;@5E534
	push	si	;@5E536
	push	di	;@5E537
	mov	di, word ptr [bp+0Ch]	;@5E538
	push	ds	;@5E53B
	mov	ax, 83A2h	;@5E53C
	push	ax	;@5E53F
	mov	ax, 14h	;@5E540
	push	ax	;@5E543
	call	far ptr PM_0BF8F	;@5E544
	mov	si, ax	;@5E549
	mov	es, word ptr ds:[83A2h]	;@5E54B
	mov	word ptr es:[si+8], di	;@5E54F
	mov	al, byte ptr [bp+0Eh]	;@5E553
	cbw	;@5E556
	mov	word ptr es:[si], ax	;@5E557
	mov	al, byte ptr [bp+6]	;@5E55A
	cbw	;@5E55D
	mov	word ptr es:[si+4], ax	;@5E55E
	mov	byte ptr es:[si+6], 0	;@5E562
	mov	byte ptr es:[si+7], 0	;@5E567
	or	di, di	;@5E56C
	je	@@1	;@5E56E
	push	di	;@5E570
	call	dword ptr ds:[8378h]	;@5E571
	mov	ah, 0	;@5E575
	mov	es, word ptr ds:[83A2h]	;@5E577
	mov	word ptr es:[si+2], ax	;@5E57B
	jmp	short @@2	;@5E57F
@@1:	mov	es, word ptr ds:[83A2h]	;@5E581
	mov	word ptr es:[si+2], 0	;@5E585
@@2:	mov	es, word ptr ds:[83A2h]	;@5E58B
	mov	ax, word ptr [bp+0Ah]	;@5E58F
	mov	word ptr es:[si+0Ah], ax	;@5E592
	mov	ax, word ptr [bp+8]	;@5E596
	mov	word ptr es:[si+0Ch], ax	;@5E599
	mov	ax, si	;@5E59D
	pop	di	;@5E59F
	pop	si	;@5E5A0
	pop	bp	;@5E5A1
	retf	0Ah	;@5E5A2
NEW_CONSTANT_EXPR_O133:	push	bp	;@5E5A5
	mov	bp, sp	;@5E5A6
	push	si	;@5E5A8
	push	di	;@5E5A9
	mov	di, word ptr [bp+0Ah]	;@5E5AA
	push	ds	;@5E5AD
	mov	ax, 83A2h	;@5E5AE
	push	ax	;@5E5B1
	mov	ax, 14h	;@5E5B2
	push	ax	;@5E5B5
	call	far ptr PM_0BF8F	;@5E5B6
	mov	si, ax	;@5E5BB
	mov	es, word ptr ds:[83A2h]	;@5E5BD
	mov	word ptr es:[si+8], di	;@5E5C1
	mov	word ptr es:[si], 2	;@5E5C5
	mov	word ptr es:[si+4], 0	;@5E5CA
	mov	byte ptr es:[si+6], 0	;@5E5D0
	mov	byte ptr es:[si+7], 0	;@5E5D5
	or	di, di	;@5E5DA
	je	@@1	;@5E5DC
	push	di	;@5E5DE
	call	dword ptr ds:[8378h]	;@5E5DF
	mov	ah, 0	;@5E5E3
	mov	es, word ptr ds:[83A2h]	;@5E5E5
	mov	word ptr es:[si+2], ax	;@5E5E9
	jmp	short @@2	;@5E5ED
@@1:	mov	es, word ptr ds:[83A2h]	;@5E5EF
	mov	word ptr es:[si+2], 0	;@5E5F3
@@2:	mov	es, word ptr ds:[83A2h]	;@5E5F9
	mov	ax, word ptr [bp+8]	;@5E5FD
	mov	dx, word ptr [bp+6]	;@5E600
	mov	word ptr es:[si+0Ch], ax	;@5E603
	mov	word ptr es:[si+0Ah], dx	;@5E607
	mov	ax, si	;@5E60B
	pop	di	;@5E60D
	pop	si	;@5E60E
	pop	bp	;@5E60F
	retf	6	;@5E610
NEW_REAL_CONSTANT_NODE_O133:	push	bp	;@5E613
	mov	bp, sp	;@5E614
	push	si	;@5E616
	push	di	;@5E617
	mov	di, word ptr [bp+6]	;@5E618
	push	ds	;@5E61B
	mov	ax, 83A2h	;@5E61C
	push	ax	;@5E61F
	mov	ax, 14h	;@5E620
	push	ax	;@5E623
	call	far ptr PM_0BF8F	;@5E624
	mov	si, ax	;@5E629
	mov	es, word ptr ds:[83A2h]	;@5E62B
	mov	word ptr es:[si+8], di	;@5E62F
	mov	word ptr es:[si], 3	;@5E633
	push	di	;@5E638
	call	dword ptr ds:[8378h]	;@5E639
	mov	ah, 0	;@5E63D
	mov	es, word ptr ds:[83A2h]	;@5E63F
	mov	word ptr es:[si+2], ax	;@5E643
	mov	word ptr es:[si+4], 0	;@5E647
	mov	byte ptr es:[si+6], 0	;@5E64D
	mov	byte ptr es:[si+7], 0	;@5E652
	push	word ptr ds:[83A2h]	;@5E657
	mov	ax, si	;@5E65B
	add	ax, 0Ah	;@5E65D
	push	ax	;@5E660
	push	word ptr [bp+0Ah]	;@5E661
	push	word ptr [bp+8]	;@5E664
	mov	ax, 0Ah	;@5E667
	push	ax	;@5E66A
	call	far ptr PM_0AAA3	;@5E66B
	mov	ax, si	;@5E670
	pop	di	;@5E672
	pop	si	;@5E673
	pop	bp	;@5E674
	retf	6	;@5E675
NEW_BITFIELD_NODE_O133:	push	bp	;@5E678
	mov	bp, sp	;@5E679
	push	si	;@5E67B
	push	di	;@5E67C
	mov	di, word ptr [bp+0Ah]	;@5E67D
	push	ds	;@5E680
	mov	ax, 83A2h	;@5E681
	push	ax	;@5E684
	mov	ax, 14h	;@5E685
	push	ax	;@5E688
	call	far ptr PM_0BF8F	;@5E689
	mov	si, ax	;@5E68E
	mov	es, word ptr ds:[83A2h]	;@5E690
	mov	word ptr es:[si+8], di	;@5E694
	mov	word ptr es:[si], 33h	;@5E698
	push	di	;@5E69D
	call	dword ptr ds:[8378h]	;@5E69E
	mov	ah, 0	;@5E6A2
	mov	es, word ptr ds:[83A2h]	;@5E6A4
	mov	word ptr es:[si+2], ax	;@5E6A8
	mov	word ptr es:[si+4], 0	;@5E6AC
	mov	byte ptr es:[si+6], 0	;@5E6B2
	mov	byte ptr es:[si+7], 0	;@5E6B7
	mov	ax, word ptr [bp+0Ch]	;@5E6BC
	mov	word ptr es:[si+0Ah], ax	;@5E6BF
	mov	al, byte ptr [bp+8]	;@5E6C3
	mov	byte ptr es:[si+0Ch], al	;@5E6C6
	mov	al, byte ptr [bp+6]	;@5E6CA
	mov	byte ptr es:[si+0Dh], al	;@5E6CD
	mov	ax, si	;@5E6D1
	pop	di	;@5E6D3
	pop	si	;@5E6D4
	pop	bp	;@5E6D5
	retf	8	;@5E6D6
CONVERT_EXPRESSION_TYPE_O133:	push	bp	;@5E6D9
	mov	bp, sp	;@5E6DA
	sub	sp, 10h	;@5E6DC
	push	si	;@5E6DF
	push	di	;@5E6E0
	mov	si, word ptr [bp+8]	;@5E6E1
	mov	es, word ptr ds:[83A2h]	;@5E6E4
	cmp	word ptr es:[si], 0	;@5E6E8
	jne	@@1	;@5E6EC
	mov	ax, si	;@5E6EE
	jmp	@@36	;@5E6F0
@@1:	push	si	;@5E6F3
	call	far ptr PM_0C06F	;@5E6F4
	mov	si, ax	;@5E6F9
	mov	es, word ptr ds:[65B6h]	;@5E6FB
	mov	bx, word ptr [bp+6]	;@5E6FF
	cmp	byte ptr es:[bx], 15h	;@5E702
	jne	@@4	;@5E706
	cmp	word ptr es:[bx+3], 1	;@5E708
	jne	@@2	;@5E70D
	mov	ax, 1	;@5E70F
	push	ax	;@5E712
	call	dword ptr ds:[8324h]	;@5E713
	jmp	short @@3	;@5E717
@@2:	mov	ax, word ptr ds:[79FEh]	;@5E719
@@3:	mov	word ptr [bp+6], ax	;@5E71C
@@4:	mov	es, word ptr ds:[83A2h]	;@5E71F
	mov	ax, word ptr es:[si+8]	;@5E723
	cmp	ax, word ptr [bp+6]	;@5E727
	jne	@@5	;@5E72A
	mov	ax, si	;@5E72C
	jmp	@@36	;@5E72E
@@5:	mov	es, word ptr ds:[83A2h]	;@5E731
	mov	ax, word ptr es:[si+2]	;@5E735
	mov	word ptr [bp-2], ax	;@5E739
	push	word ptr [bp+6]	;@5E73C
	call	dword ptr ds:[8378h]	;@5E73F
	mov	ah, 0	;@5E743
	mov	di, ax	;@5E745
	mov	bx, di	;@5E747
	sub	bx, 0Ch	;@5E749
	cmp	bx, 8	;@5E74C
	ja	@@6	;@5E74F
	shl	bx, 1	;@5E751
	jmp	word ptr cs:[bx+733h]	;@5E753
	jmp	@@35	;@5E758
	xor	ax, ax	;@5E75B
	jmp	@@36	;@5E75D
	mov	es, word ptr ds:[83A2h]	;@5E760
	cmp	word ptr es:[si], 32h	;@5E764
	jne	@@6	;@5E768
	cmp	word ptr [bp-2], di	;@5E76A
	jne	@@6	;@5E76D
	push	word ptr es:[si+8]	;@5E76F
	push	word ptr [bp+6]	;@5E773
	mov	al, 1	;@5E776
	push	ax	;@5E778
	call	far ptr PM_0C156	;@5E779
	or	ax, ax	;@5E77E
	je	@@6	;@5E780
	mov	es, word ptr ds:[83A2h]	;@5E782
	mov	ax, word ptr [bp+6]	;@5E786
	mov	word ptr es:[si+8], ax	;@5E789
	mov	ax, si	;@5E78D
	jmp	@@36	;@5E78F
@@6:	mov	bx, word ptr [bp-2]	;@5E792
	sub	bx, 9	;@5E795
	cmp	bx, 0Bh	;@5E798
	jbe	@@7	;@5E79B
	jmp	@@11	;@5E79D
@@7:	shl	bx, 1	;@5E7A0
	jmp	word ptr cs:[bx+71Bh]	;@5E7A2
	test	byte ptr [di+9EAh], 2	;@5E7A7
	je	@@8	;@5E7AC
	xor	ax, ax	;@5E7AE
	jmp	@@36	;@5E7B0
@@8:	mov	es, word ptr ds:[83A2h]	;@5E7B3
	push	word ptr es:[si+8]	;@5E7B7
	call	dword ptr ds:[8310h]	;@5E7BB
	or	ax, ax	;@5E7BF
	je	@@9	;@5E7C1
	cmp	di, 0Fh	;@5E7C3
	jne	@@9	;@5E7C6
	push	si	;@5E7C8
	call	far ptr PM_0C01D	;@5E7C9
	mov	si, ax	;@5E7CE
@@9:	mov	es, word ptr ds:[83A2h]	;@5E7D0
	cmp	word ptr es:[si], 2	;@5E7D4
	jne	@@10	;@5E7D8
	cmp	di, 0Fh	;@5E7DA
	jne	@@10	;@5E7DD
	cmp	word ptr [bp-2], 0Fh	;@5E7DF
	je	@@10	;@5E7E3
	jmp	@@35	;@5E7E5
@@10:	cmp	byte ptr ds:[1715h], 1	;@5E7E8
	je	@@11	;@5E7ED
	cmp	di, word ptr [bp-2]	;@5E7EF
	jne	@@11	;@5E7F2
	mov	es, word ptr ds:[83A2h]	;@5E7F4
	push	word ptr es:[si+8]	;@5E7F8
	call	dword ptr ds:[8320h]	;@5E7FC
	push	ax	;@5E800
	push	word ptr [bp+6]	;@5E801
	call	dword ptr ds:[8320h]	;@5E804
	pop	dx	;@5E808
	cmp	dx, ax	;@5E809
	jne	@@11	;@5E80B
	mov	es, word ptr ds:[83A2h]	;@5E80D
	mov	ax, word ptr [bp+6]	;@5E811
	mov	word ptr es:[si+8], ax	;@5E814
	mov	ax, si	;@5E818
	jmp	@@36	;@5E81A
	test	byte ptr [di+9EAh], 14h	;@5E81D
	je	@@11	;@5E822
	xor	ax, ax	;@5E824
	jmp	@@36	;@5E826
	xor	ax, ax	;@5E829
	jmp	@@36	;@5E82B
@@11:	cmp	byte ptr ds:[1715h], 1	;@5E82E
	je	@@13	;@5E833
	push	si	;@5E835
	nop	;@5E836
	push	cs	;@5E837
	call	IS_ADDRESSABLE_NODE_O133	;@5E838
	or	ax, ax	;@5E83B
	je	@@13	;@5E83D
	mov	bx, word ptr [bp-2]	;@5E83F
	mov	al, byte ptr [bx+9EAh]	;@5E842
	mov	ah, 0	;@5E846
	test	ax, 2	;@5E848
	jne	@@13	;@5E84B
	mov	al, byte ptr [di+9EAh]	;@5E84D
	mov	ah, 0	;@5E851
	test	ax, 2	;@5E853
	jne	@@13	;@5E856
	push	word ptr [bp+6]	;@5E858
	call	dword ptr ds:[8380h]	;@5E85B
	mov	word ptr [bp-4], ax	;@5E85F
	mov	es, word ptr ds:[83A2h]	;@5E862
	push	word ptr es:[si+8]	;@5E866
	call	dword ptr ds:[8380h]	;@5E86A
	mov	word ptr [bp-6], ax	;@5E86E
	mov	ax, word ptr [bp-4]	;@5E871
	cmp	ax, word ptr [bp-6]	;@5E874
	jbe	@@12	;@5E877
	jmp	@@35	;@5E879
@@12:	push	si	;@5E87C
	push	word ptr [bp-2]	;@5E87D
	push	di	;@5E880
	nop	;@5E881
	push	cs	;@5E882
	call	SEG_PTR_FROM_FAR_ADJUST_O133	;@5E883
	mov	es, word ptr ds:[83A2h]	;@5E886
	mov	word ptr es:[si+2], di	;@5E88A
	mov	ax, word ptr [bp+6]	;@5E88E
	mov	word ptr es:[si+8], ax	;@5E891
	mov	ax, si	;@5E895
	jmp	@@36	;@5E897
@@13:	mov	es, word ptr ds:[83A2h]	;@5E89A
	cmp	word ptr es:[si], 32h	;@5E89E
	jne	@@14	;@5E8A2
	test	byte ptr [di+9EAh], 14h	;@5E8A4
	je	@@14	;@5E8A9
	mov	word ptr es:[si+2], di	;@5E8AB
	mov	ax, word ptr [bp+6]	;@5E8AF
	mov	word ptr es:[si+8], ax	;@5E8B2
	mov	ax, si	;@5E8B6
	jmp	@@36	;@5E8B8
@@14:	cmp	byte ptr ds:[1715h], 1	;@5E8BB
	je	@@15	;@5E8C0
	mov	bx, word ptr [bp-2]	;@5E8C2
	shl	bx, 1	;@5E8C5
	shl	bx, 1	;@5E8C7
	mov	al, byte ptr [bx+3948h]	;@5E8C9
	mov	bx, di	;@5E8CD
	shl	bx, 1	;@5E8CF
	shl	bx, 1	;@5E8D1
	cmp	al, byte ptr [bx+3948h]	;@5E8D3
	jne	@@15	;@5E8D7
	mov	es, word ptr ds:[83A2h]	;@5E8D9
	mov	word ptr es:[si+2], di	;@5E8DD
	mov	ax, word ptr [bp+6]	;@5E8E1
	mov	word ptr es:[si+8], ax	;@5E8E4
	mov	ax, si	;@5E8E8
	jmp	@@36	;@5E8EA
@@15:	mov	es, word ptr ds:[83A2h]	;@5E8ED
	cmp	word ptr es:[si], 2	;@5E8F1
	je	@@16	;@5E8F5
	jmp	@@25	;@5E8F7
@@16:	mov	bx, di	;@5E8FA
	sub	bx, 9	;@5E8FC
	cmp	bx, 5	;@5E8FF
	jbe	@@17	;@5E902
	jmp	@@24	;@5E904
@@17:	shl	bx, 1	;@5E907
	jmp	word ptr cs:[bx+70Fh]	;@5E909
	mov	bx, word ptr [bp-2]	;@5E90E
	test	byte ptr [bx+9EAh], 20h	;@5E911
	je	@@18	;@5E916
	mov	es, word ptr ds:[83A2h]	;@5E918
	push	word ptr es:[si+0Ch]	;@5E91C
	push	word ptr es:[si+0Ah]	;@5E920
	push	ss	;@5E924
	lea	ax, [bp-10h]	;@5E925
	push	ax	;@5E928
	call	far ptr PM_060FF	;@5E929
	jmp	short @@19	;@5E92E
@@18:	mov	es, word ptr ds:[83A2h]	;@5E930
	push	word ptr es:[si+0Ch]	;@5E934
	push	word ptr es:[si+0Ah]	;@5E938
	push	ss	;@5E93C
	lea	ax, [bp-10h]	;@5E93D
	push	ax	;@5E940
	call	far ptr PM_060D1	;@5E941
@@19:	cmp	di, 9	;@5E946
	jne	@@20	;@5E949
	push	ss	;@5E94B
	lea	ax, [bp-10h]	;@5E94C
	push	ax	;@5E94F
	call	far ptr PM_05D98	;@5E950
	jmp	short @@21	;@5E955
@@20:	cmp	di, 0Ah	;@5E957
	jne	@@21	;@5E95A
	push	ss	;@5E95C
	lea	ax, [bp-10h]	;@5E95D
	push	ax	;@5E960
	call	far ptr PM_05E67	;@5E961
@@21:	cmp	byte ptr ds:[1715h], 1	;@5E966
	jne	@@22	;@5E96B
	push	ss	;@5E96D
	lea	ax, [bp-10h]	;@5E96E
	push	ax	;@5E971
	call	far ptr PM_0B71E_350	;@5E972
	or	ax, ax	;@5E977
	je	@@22	;@5E979
	mov	ax, 4Bh	;@5E97B
	push	ax	;@5E97E
	call	far ptr PM_0061D	;@5E97F
	inc	sp	;@5E984
	inc	sp	;@5E985
@@22:	push	ss	;@5E986
	lea	ax, [bp-10h]	;@5E987
	push	ax	;@5E98A
	push	word ptr [bp+6]	;@5E98B
	push	cs	;@5E98E
	call	NEW_REAL_CONSTANT_NODE_O133	;@5E98F
	jmp	@@36	;@5E992
	cmp	word ptr [bp-2], 0Fh	;@5E995
	je	@@23	;@5E999
	cmp	word ptr [bp-2], 10h	;@5E99B
	je	@@23	;@5E99F
	cmp	word ptr [bp-2], 8	;@5E9A1
	je	@@23	;@5E9A5
	cmp	word ptr [bp-2], 7	;@5E9A7
	jne	@@24	;@5E9AB
@@23:	mov	es, word ptr ds:[83A2h]	;@5E9AD
	mov	ax, word ptr es:[si+0Ch]	;@5E9B1
	mov	word ptr es:[si+0Ch], 0	;@5E9B5
	mov	word ptr es:[si+0Ah], ax	;@5E9BB
@@24:	mov	es, word ptr ds:[83A2h]	;@5E9BF
	push	word ptr es:[si+0Ch]	;@5E9C3
	push	word ptr es:[si+0Ah]	;@5E9C7
	push	di	;@5E9CB
	call	dword ptr ds:[830Ch]	;@5E9CC
	mov	es, word ptr ds:[83A2h]	;@5E9D0
	mov	word ptr es:[si+0Ch], dx	;@5E9D4
	mov	word ptr es:[si+0Ah], ax	;@5E9D8
	mov	word ptr es:[si+2], di	;@5E9DC
	mov	ax, word ptr [bp+6]	;@5E9E0
	mov	word ptr es:[si+8], ax	;@5E9E3
	mov	ax, si	;@5E9E7
	jmp	@@36	;@5E9E9
@@25:	mov	es, word ptr ds:[83A2h]	;@5E9EC
	cmp	word ptr es:[si], 3	;@5E9F0
	je	@@26	;@5E9F4
	jmp	@@32	;@5E9F6
@@26:	push	ss	;@5E9F9
	lea	ax, [bp-10h]	;@5E9FA
	push	ax	;@5E9FD
	push	word ptr ds:[83A2h]	;@5E9FE
	mov	ax, si	;@5EA02
	add	ax, 0Ah	;@5EA04
	push	ax	;@5EA07
	mov	ax, 0Ah	;@5EA08
	push	ax	;@5EA0B
	call	far ptr PM_0AAA3	;@5EA0C
	cmp	di, 9	;@5EA11
	jne	@@27	;@5EA14
	push	ss	;@5EA16
	lea	ax, [bp-10h]	;@5EA17
	push	ax	;@5EA1A
	call	far ptr PM_05D98	;@5EA1B
	push	word ptr ds:[83A2h]	;@5EA20
	mov	ax, si	;@5EA24
	add	ax, 0Ah	;@5EA26
	push	ax	;@5EA29
	push	ss	;@5EA2A
	lea	ax, [bp-10h]	;@5EA2B
	push	ax	;@5EA2E
	mov	ax, 0Ah	;@5EA2F
	push	ax	;@5EA32
	call	far ptr PM_0AAA3	;@5EA33
	jmp	short @@31	;@5EA38
@@27:	cmp	di, 0Ah	;@5EA3A
	jne	@@28	;@5EA3D
	push	ss	;@5EA3F
	lea	ax, [bp-10h]	;@5EA40
	push	ax	;@5EA43
	call	far ptr PM_05E67	;@5EA44
	push	word ptr ds:[83A2h]	;@5EA49
	mov	ax, si	;@5EA4D
	add	ax, 0Ah	;@5EA4F
	push	ax	;@5EA52
	push	ss	;@5EA53
	lea	ax, [bp-10h]	;@5EA54
	push	ax	;@5EA57
	mov	ax, 0Ah	;@5EA58
	push	ax	;@5EA5B
	call	far ptr PM_0AAA3	;@5EA5C
	jmp	short @@31	;@5EA61
@@28:	cmp	di, 0Bh	;@5EA63
	je	@@31	;@5EA66
	test	byte ptr [di+9EAh], 20h	;@5EA68
	je	@@29	;@5EA6D
	push	ss	;@5EA6F
	lea	ax, [bp-10h]	;@5EA70
	push	ax	;@5EA73
	call	far ptr PM_060A3	;@5EA74
	jmp	short @@30	;@5EA79
@@29:	push	ss	;@5EA7B
	lea	ax, [bp-10h]	;@5EA7C
	push	ax	;@5EA7F
	call	far ptr PM_0606F	;@5EA80
@@30:	mov	es, word ptr ds:[83A2h]	;@5EA85
	mov	word ptr es:[si+0Ch], dx	;@5EA89
	mov	word ptr es:[si+0Ah], ax	;@5EA8D
	mov	es, word ptr ds:[83A2h]	;@5EA91
	mov	word ptr es:[si], 2	;@5EA95
@@31:	mov	es, word ptr ds:[83A2h]	;@5EA9A
	mov	word ptr es:[si+2], di	;@5EA9E
	mov	ax, word ptr [bp+6]	;@5EAA2
	mov	word ptr es:[si+8], ax	;@5EAA5
	mov	ax, si	;@5EAA9
	jmp	@@36	;@5EAAB
@@32:	cmp	byte ptr ds:[1715h], 1	;@5EAAE
	je	@@34	;@5EAB3
	test	byte ptr [di+9EAh], 1	;@5EAB5
	je	@@34	;@5EABA
	mov	bx, word ptr [bp-2]	;@5EABC
	test	byte ptr [bx+9EAh], 1	;@5EABF
	je	@@34	;@5EAC4
	mov	bx, di	;@5EAC6
	shl	bx, 1	;@5EAC8
	shl	bx, 1	;@5EACA
	mov	al, byte ptr [bx+3949h]	;@5EACC
	mov	bx, word ptr [bp-2]	;@5EAD0
	shl	bx, 1	;@5EAD3
	shl	bx, 1	;@5EAD5
	cmp	al, byte ptr [bx+3949h]	;@5EAD7
	jge	@@34	;@5EADB
	mov	es, word ptr ds:[83A2h]	;@5EADD
	mov	bx, word ptr es:[si]	;@5EAE1
	cmp	byte ptr [bx+38AAh], 0	;@5EAE4
	jne	@@33	;@5EAE9
	jmp	short @@35	;@5EAEB
@@33:	push	si	;@5EAED
	push	word ptr [bp+6]	;@5EAEE
	call	dword ptr ds:[8378h]	;@5EAF1
	push	ax	;@5EAF5
	call	RETYPE_EXPR_TREE	;@5EAF6
	jmp	short @@36	;@5EAF9
@@34:	cmp	byte ptr ds:[1715h], 1	;@5EAFB
	je	@@35	;@5EB00
	cmp	di, 9	;@5EB02
	jne	@@35	;@5EB05
	cmp	word ptr [bp-2], 0Ah	;@5EB07
	jne	@@35	;@5EB0B
	mov	es, word ptr ds:[83A2h]	;@5EB0D
	cmp	word ptr es:[si], 35h	;@5EB11
	jne	@@35	;@5EB15
	mov	bx, word ptr es:[si+0Ah]	;@5EB17
	cmp	word ptr es:[bx+2], 9	;@5EB1B
	jne	@@35	;@5EB20
	mov	ax, word ptr es:[si+0Ah]	;@5EB22
	jmp	short @@36	;@5EB26
@@35:	mov	ax, 35h	;@5EB28
	push	ax	;@5EB2B
	push	word ptr [bp+6]	;@5EB2C
	push	si	;@5EB2F
	xor	ax, ax	;@5EB30
	push	ax	;@5EB32
	call	dword ptr ds:[82D4h]	;@5EB33
@@36:	pop	di	;@5EB37
	pop	si	;@5EB38
	mov	sp, bp	;@5EB39
	pop	bp	;@5EB3B
	retf	4	;@5EB3C
	db	0DEh, 4, 0DEh, 4, 0DEh, 4, 8Fh, 5, 8Fh, 5, 65h, 5	;@5EB3F
	db	0EDh, 3, 0EDh, 3, 0FEh, 3, 0F9h, 3, 77h, 3, 77h, 3, 77h, 3, 77h	;@5EB4B
	db	3, 0FEh, 3, 0FEh, 3, 0F9h, 3, 0F9h, 3
	db	28h, 3, 30h, 3, 30h, 3, 30h, 3, 30h, 3, 2Bh, 3, 2Bh, 3, 2Bh, 3	;@5EB63
	db	2Bh, 3
RETYPE_EXPR_TREE:	inc	bp	;@5EB75
	push	bp	;@5EB76
	mov	bp, sp	;@5EB77
	sub	sp, 4	;@5EB79
	push	si	;@5EB7C
	push	di	;@5EB7D
	mov	si, word ptr [bp+6]	;@5EB7E
	or	si, si	;@5EB81
	je	@@1	;@5EB83
	mov	es, word ptr ds:[83A2h]	;@5EB85
	cmp	word ptr es:[si], 0	;@5EB89
	jne	@@2	;@5EB8D
@@1:	xor	ax, ax	;@5EB8F
	jmp	@@9	;@5EB91
@@2:	mov	al, byte ptr [bp+4]	;@5EB94
	mov	ah, 0	;@5EB97
	push	ax	;@5EB99
	call	dword ptr ds:[8324h]	;@5EB9A
	mov	di, ax	;@5EB9E
	mov	es, word ptr ds:[83A2h]	;@5EBA0
	mov	bx, word ptr es:[si]	;@5EBA4
	mov	al, byte ptr [bx+38AAh]	;@5EBA7
	mov	byte ptr [bp-3], al	;@5EBAB
	cbw	;@5EBAE
	mov	bx, ax	;@5EBAF
	cmp	bx, 3	;@5EBB1
	jbe	@@3	;@5EBB4
	jmp	@@6	;@5EBB6
@@3:	shl	bx, 1	;@5EBB9
	jmp	word ptr cs:[bx+871h]	;@5EBBB
	push	si	;@5EBC0
	push	di	;@5EBC1
	push	cs	;@5EBC2
	call	CONVERT_EXPRESSION_TYPE_O133	;@5EBC3
	jmp	@@9	;@5EBC6
	push	si	;@5EBC9
	mov	es, word ptr ds:[83A2h]	;@5EBCA
	push	word ptr es:[si+2]	;@5EBCE
	mov	al, byte ptr [bp+4]	;@5EBD2
	mov	ah, 0	;@5EBD5
	push	ax	;@5EBD7
	nop	;@5EBD8
	push	cs	;@5EBD9
	call	SEG_PTR_FROM_FAR_ADJUST_O133	;@5EBDA
	jmp	@@8	;@5EBDD
	mov	es, word ptr ds:[83A2h]	;@5EBE0
	push	word ptr es:[si+0Ch]	;@5EBE4
	push	word ptr es:[si+0Ah]	;@5EBE8
	mov	al, byte ptr [bp+4]	;@5EBEC
	mov	ah, 0	;@5EBEF
	push	ax	;@5EBF1
	call	dword ptr ds:[830Ch]	;@5EBF2
	mov	es, word ptr ds:[83A2h]	;@5EBF6
	mov	word ptr es:[si+0Ch], dx	;@5EBFA
	mov	word ptr es:[si+0Ah], ax	;@5EBFE
	jmp	@@8	;@5EC02
	mov	es, word ptr ds:[83A2h]	;@5EC05
	mov	bx, word ptr es:[si+0Ah]	;@5EC09
	mov	ax, word ptr es:[bx+2]	;@5EC0D
	mov	word ptr [bp-2], ax	;@5EC11
	cmp	word ptr [bp-2], 8	;@5EC14
	jle	@@4	;@5EC18
	jmp	short @@8	;@5EC1A
@@4:	mov	al, byte ptr [bp+4]	;@5EC1C
	mov	ah, 0	;@5EC1F
	shl	ax, 1	;@5EC21
	shl	ax, 1	;@5EC23
	mov	bx, ax	;@5EC25
	mov	al, byte ptr [bx+3949h]	;@5EC27
	mov	bx, word ptr [bp-2]	;@5EC2B
	shl	bx, 1	;@5EC2E
	shl	bx, 1	;@5EC30
	cmp	al, byte ptr [bx+3949h]	;@5EC32
	jle	@@5	;@5EC36
	jmp	short @@8	;@5EC38
@@5:	mov	es, word ptr ds:[83A2h]	;@5EC3A
	push	word ptr es:[si+0Ah]	;@5EC3E
	mov	al, byte ptr [bp+4]	;@5EC42
	push	ax	;@5EC45
	call	RETYPE_EXPR_TREE	;@5EC46
	jmp	short @@9	;@5EC49
@@6:	test	byte ptr [bp-3], 10h	;@5EC4B
	je	@@7	;@5EC4F
	mov	es, word ptr ds:[83A2h]	;@5EC51
	push	word ptr es:[si+0Ah]	;@5EC55
	mov	al, byte ptr [bp+4]	;@5EC59
	push	ax	;@5EC5C
	call	RETYPE_EXPR_TREE	;@5EC5D
	mov	es, word ptr ds:[83A2h]	;@5EC60
	mov	word ptr es:[si+0Ah], ax	;@5EC64
@@7:	test	byte ptr [bp-3], 20h	;@5EC68
	je	@@8	;@5EC6C
	mov	es, word ptr ds:[83A2h]	;@5EC6E
	push	word ptr es:[si+0Ch]	;@5EC72
	mov	al, byte ptr [bp+4]	;@5EC76
	push	ax	;@5EC79
	call	RETYPE_EXPR_TREE	;@5EC7A
	mov	es, word ptr ds:[83A2h]	;@5EC7D
	mov	word ptr es:[si+0Ch], ax	;@5EC81
@@8:	mov	es, word ptr ds:[83A2h]	;@5EC85
	mov	al, byte ptr [bp+4]	;@5EC89
	mov	ah, 0	;@5EC8C
	mov	word ptr es:[si+2], ax	;@5EC8E
	mov	word ptr es:[si+8], di	;@5EC92
	mov	ax, si	;@5EC96
@@9:	pop	di	;@5EC98
	pop	si	;@5EC99
	mov	sp, bp	;@5EC9A
	pop	bp	;@5EC9C
	dec	bp	;@5EC9D
	ret	4	;@5EC9E
	db	90h, 7, 99h, 7, 0D5h, 7, 0B0h, 7	;@5ECA1
NARROWEST_EXPR_KIND:	inc	bp	;@5ECA9
	push	bp	;@5ECAA
	mov	bp, sp	;@5ECAB
	sub	sp, 0Ah	;@5ECAD
	push	si	;@5ECB0
	push	di	;@5ECB1
	mov	si, word ptr [bp+4]	;@5ECB2
	or	si, si	;@5ECB5
	jne	@@1	;@5ECB7
	mov	al, 0	;@5ECB9
	jmp	@@36	;@5ECBB
@@1:	mov	es, word ptr ds:[83A2h]	;@5ECBE
	mov	bx, word ptr es:[si]	;@5ECC2
	mov	al, byte ptr [bx+38E1h]	;@5ECC5
	cbw	;@5ECC9
	mov	di, ax	;@5ECCA
	or	ax, ax	;@5ECCC
	je	@@3	;@5ECCE
	cmp	ax, 2	;@5ECD0
	jne	@@2	;@5ECD3
	jmp	@@25	;@5ECD5
@@2:	cmp	ax, 3	;@5ECD8
	je	@@4	;@5ECDB
	jmp	@@28	;@5ECDD
@@3:	mov	es, word ptr ds:[83A2h]	;@5ECE0
	mov	al, byte ptr es:[si+2]	;@5ECE4
	jmp	@@36	;@5ECE8
@@4:	mov	es, word ptr ds:[83A2h]	;@5ECEB
	mov	ax, word ptr es:[si+0Ch]	;@5ECEF
	mov	dx, word ptr es:[si+0Ah]	;@5ECF3
	mov	word ptr [bp-8], ax	;@5ECF7
	mov	word ptr [bp-0Ah], dx	;@5ECFA
	mov	ax, word ptr [bp-8]	;@5ECFD
	cmp	ax, word ptr ds:[39A2h]	;@5ED00
	jl	@@7	;@5ED04
	jne	@@5	;@5ED06
	cmp	dx, word ptr ds:[39A0h]	;@5ED08
	jb	@@7	;@5ED0C
@@5:	mov	ax, word ptr [bp-8]	;@5ED0E
	mov	dx, word ptr [bp-0Ah]	;@5ED11
	cmp	ax, word ptr ds:[39A6h]	;@5ED14
	jg	@@7	;@5ED18
	jne	@@6	;@5ED1A
	cmp	dx, word ptr ds:[39A4h]	;@5ED1C
	ja	@@7	;@5ED20
@@6:	mov	word ptr [bp-4], 1	;@5ED22
	jmp	@@23	;@5ED27
@@7:	cmp	word ptr [bp-8], 0	;@5ED2A
	jl	@@10	;@5ED2E
	jne	@@8	;@5ED30
	cmp	word ptr [bp-0Ah], 0	;@5ED32
	jb	@@10	;@5ED36
@@8:	mov	ax, word ptr [bp-8]	;@5ED38
	mov	dx, word ptr [bp-0Ah]	;@5ED3B
	cmp	ax, word ptr ds:[39AEh]	;@5ED3E
	jg	@@10	;@5ED42
	jne	@@9	;@5ED44
	cmp	dx, word ptr ds:[39ACh]	;@5ED46
	ja	@@10	;@5ED4A
@@9:	mov	word ptr [bp-4], 2	;@5ED4C
	jmp	@@23	;@5ED51
@@10:	mov	ax, word ptr [bp-8]	;@5ED54
	mov	dx, word ptr [bp-0Ah]	;@5ED57
	cmp	ax, word ptr ds:[39B2h]	;@5ED5A
	jl	@@13	;@5ED5E
	jne	@@11	;@5ED60
	cmp	dx, word ptr ds:[39B0h]	;@5ED62
	jb	@@13	;@5ED66
@@11:	mov	ax, word ptr [bp-8]	;@5ED68
	mov	dx, word ptr [bp-0Ah]	;@5ED6B
	cmp	ax, word ptr ds:[39B6h]	;@5ED6E
	jg	@@13	;@5ED72
	jne	@@12	;@5ED74
	cmp	dx, word ptr ds:[39B4h]	;@5ED76
	ja	@@13	;@5ED7A
@@12:	mov	word ptr [bp-4], 3	;@5ED7C
	jmp	@@23	;@5ED81
@@13:	cmp	word ptr [bp-8], 0	;@5ED84
	jl	@@16	;@5ED88
	jne	@@14	;@5ED8A
	cmp	word ptr [bp-0Ah], 0	;@5ED8C
	jb	@@16	;@5ED90
@@14:	mov	ax, word ptr [bp-8]	;@5ED92
	mov	dx, word ptr [bp-0Ah]	;@5ED95
	cmp	ax, word ptr ds:[39BEh]	;@5ED98
	jg	@@16	;@5ED9C
	jne	@@15	;@5ED9E
	cmp	dx, word ptr ds:[39BCh]	;@5EDA0
	ja	@@16	;@5EDA4
@@15:	mov	word ptr [bp-4], 4	;@5EDA6
	jmp	short @@23	;@5EDAB
@@16:	mov	ax, word ptr [bp-8]	;@5EDAD
	mov	dx, word ptr [bp-0Ah]	;@5EDB0
	cmp	ax, word ptr ds:[39C2h]	;@5EDB3
	jl	@@19	;@5EDB7
	jne	@@17	;@5EDB9
	cmp	dx, word ptr ds:[39C0h]	;@5EDBB
	jb	@@19	;@5EDBF
@@17:	mov	ax, word ptr [bp-8]	;@5EDC1
	mov	dx, word ptr [bp-0Ah]	;@5EDC4
	cmp	ax, word ptr ds:[39C6h]	;@5EDC7
	jg	@@19	;@5EDCB
	jne	@@18	;@5EDCD
	cmp	dx, word ptr ds:[39C4h]	;@5EDCF
	ja	@@19	;@5EDD3
@@18:	mov	word ptr [bp-4], 5	;@5EDD5
	jmp	short @@23	;@5EDDA
@@19:	cmp	word ptr [bp-8], 0	;@5EDDC
	jl	@@22	;@5EDE0
	jne	@@20	;@5EDE2
	cmp	word ptr [bp-0Ah], 0	;@5EDE4
	jb	@@22	;@5EDE8
@@20:	mov	ax, word ptr [bp-8]	;@5EDEA
	mov	dx, word ptr [bp-0Ah]	;@5EDED
	cmp	ax, word ptr ds:[39CEh]	;@5EDF0
	jg	@@22	;@5EDF4
	jne	@@21	;@5EDF6
	cmp	dx, word ptr ds:[39CCh]	;@5EDF8
	ja	@@22	;@5EDFC
@@21:	mov	word ptr [bp-4], 6	;@5EDFE
	jmp	short @@23	;@5EE03
@@22:	mov	es, word ptr ds:[83A2h]	;@5EE05
	mov	al, byte ptr es:[si+2]	;@5EE09
	jmp	@@36	;@5EE0D
@@23:	mov	es, word ptr ds:[83A2h]	;@5EE10
	mov	ax, word ptr es:[si+2]	;@5EE14
	cmp	ax, word ptr [bp-4]	;@5EE18
	jle	@@24	;@5EE1B
	mov	al, byte ptr [bp-4]	;@5EE1D
	jmp	@@36	;@5EE20
@@24:	mov	es, word ptr ds:[83A2h]	;@5EE23
	mov	al, byte ptr es:[si+2]	;@5EE27
	jmp	@@36	;@5EE2B
@@25:	mov	es, word ptr ds:[83A2h]	;@5EE2E
	mov	ax, word ptr es:[si+2]	;@5EE32
	mov	word ptr [bp-2], ax	;@5EE36
	mov	bx, word ptr es:[si+0Ah]	;@5EE39
	mov	ax, word ptr es:[bx+2]	;@5EE3D
	mov	word ptr [bp-4], ax	;@5EE41
	cmp	word ptr [bp-4], 8	;@5EE44
	jg	@@26	;@5EE48
	mov	bx, word ptr [bp-2]	;@5EE4A
	shl	bx, 1	;@5EE4D
	shl	bx, 1	;@5EE4F
	mov	al, byte ptr [bx+3949h]	;@5EE51
	mov	bx, word ptr [bp-4]	;@5EE55
	shl	bx, 1	;@5EE58
	shl	bx, 1	;@5EE5A
	cmp	al, byte ptr [bx+3949h]	;@5EE5C
	jg	@@27	;@5EE60
@@26:	mov	es, word ptr ds:[83A2h]	;@5EE62
	mov	al, byte ptr es:[si+2]	;@5EE66
	jmp	short @@36	;@5EE6A
@@27:	mov	es, word ptr ds:[83A2h]	;@5EE6C
	push	word ptr es:[si+0Ah]	;@5EE70
	call	NARROWEST_EXPR_KIND	;@5EE74
	jmp	short @@36	;@5EE77
@@28:	test	di, 40h	;@5EE79
	je	@@29	;@5EE7D
	mov	es, word ptr ds:[83A2h]	;@5EE7F
	push	word ptr es:[si+0Ah]	;@5EE83
	call	NARROWEST_EXPR_KIND	;@5EE87
	mov	byte ptr [bp-5], al	;@5EE8A
	jmp	short @@30	;@5EE8D
@@29:	mov	byte ptr [bp-5], 0	;@5EE8F
@@30:	test	di, 80h	;@5EE93
	je	@@31	;@5EE97
	mov	es, word ptr ds:[83A2h]	;@5EE99
	push	word ptr es:[si+0Ch]	;@5EE9D
	call	NARROWEST_EXPR_KIND	;@5EEA1
	mov	byte ptr [bp-6], al	;@5EEA4
	jmp	short @@32	;@5EEA7
@@31:	mov	byte ptr [bp-6], 0	;@5EEA9
@@32:	cmp	byte ptr [bp-5], 0	;@5EEAD
	jne	@@33	;@5EEB1
	jmp	short @@35	;@5EEB3
@@33:	cmp	byte ptr [bp-6], 0	;@5EEB5
	je	@@34	;@5EEB9
	mov	al, byte ptr [bp-5]	;@5EEBB
	cmp	al, byte ptr [bp-6]	;@5EEBE
	jbe	@@35	;@5EEC1
@@34:	mov	al, byte ptr [bp-5]	;@5EEC3
	jmp	short @@36	;@5EEC6
@@35:	mov	al, byte ptr [bp-6]	;@5EEC8
@@36:	pop	di	;@5EECB
	pop	si	;@5EECC
	mov	sp, bp	;@5EECD
	pop	bp	;@5EECF
	dec	bp	;@5EED0
	ret	2	;@5EED1
NARROW_INTEGER_EXPR_O133:	push	bp	;@5EED4
	mov	bp, sp	;@5EED5
	dec	sp	;@5EED7
	dec	sp	;@5EED8
	push	si	;@5EED9
	mov	si, word ptr [bp+6]	;@5EEDA
	or	si, si	;@5EEDD
	jne	@@1	;@5EEDF
	mov	ax, si	;@5EEE1
	jmp	short @@5	;@5EEE3
@@1:	mov	es, word ptr ds:[83A2h]	;@5EEE5
	cmp	word ptr es:[si+2], 2	;@5EEE9
	jle	@@2	;@5EEEE
	cmp	word ptr es:[si+2], 8	;@5EEF0
	jg	@@2	;@5EEF5
	mov	bx, word ptr es:[si]	;@5EEF7
	cmp	byte ptr [bx+38E1h], 0	;@5EEFA
	jne	@@3	;@5EEFF
@@2:	mov	ax, si	;@5EF01
	jmp	short @@5	;@5EF03
@@3:	push	si	;@5EF05
	call	NARROWEST_EXPR_KIND	;@5EF06
	mov	byte ptr [bp-1], al	;@5EF09
	mov	es, word ptr ds:[83A2h]	;@5EF0C
	mov	ah, 0	;@5EF10
	cmp	word ptr es:[si+2], ax	;@5EF12
	jne	@@4	;@5EF16
	mov	ax, si	;@5EF18
	jmp	short @@5	;@5EF1A
@@4:	push	si	;@5EF1C
	mov	al, byte ptr [bp-1]	;@5EF1D
	push	ax	;@5EF20
	call	RETYPE_EXPR_TREE	;@5EF21
@@5:	pop	si	;@5EF24
	mov	sp, bp	;@5EF25
	pop	bp	;@5EF27
	retf	2	;@5EF28
IS_ADDRESSABLE_NODE_O133:	push	bp	;@5EF2B
	mov	bp, sp	;@5EF2C
	push	si	;@5EF2E
	mov	si, word ptr [bp+6]	;@5EF2F
	mov	es, word ptr ds:[83A2h]	;@5EF32
	cmp	word ptr es:[si], 4	;@5EF36
	je	@@1	;@5EF3A
	cmp	word ptr es:[si], 6	;@5EF3C
	je	@@1	;@5EF40
	cmp	word ptr es:[si], 5	;@5EF42
	je	@@1	;@5EF46
	cmp	word ptr es:[si], 1	;@5EF48
	je	@@1	;@5EF4C
	cmp	word ptr es:[si], 31h	;@5EF4E
	jne	@@2	;@5EF52
@@1:	mov	ax, 1	;@5EF54
	jmp	short @@3	;@5EF57
@@2:	xor	ax, ax	;@5EF59
@@3:	pop	si	;@5EF5B
	pop	bp	;@5EF5C
	retf	2	;@5EF5D
EXPAND_COMPOUND_ASSIGN_O133:	push	bp	;@5EF60
	mov	bp, sp	;@5EF61
	push	si	;@5EF63
	push	di	;@5EF64
	mov	si, word ptr [bp+6]	;@5EF65
	mov	es, word ptr ds:[83A2h]	;@5EF68
	mov	di, word ptr es:[si+0Ah]	;@5EF6C
	add	word ptr es:[si], -0Bh	;@5EF70
	push	di	;@5EF74
	call	EXPR_CONTAINS_CALL	;@5EF75
	or	ax, ax	;@5EF78
	je	@@1	;@5EF7A
	push	di	;@5EF7C
	call	HOIST_LVALUE_ADDR_TO_TEMP	;@5EF7D
	mov	es, word ptr ds:[83A2h]	;@5EF80
	mov	word ptr es:[si+0Ah], ax	;@5EF84
	jmp	short @@2	;@5EF88
@@1:	push	di	;@5EF8A
	call	COPY_TREE_SKIP_POSTINC	;@5EF8B
	mov	es, word ptr ds:[83A2h]	;@5EF8E
	mov	word ptr es:[si+0Ah], ax	;@5EF92
	push	di	;@5EF96
	call	COPY_TREE_SKIP_ASSIGNS	;@5EF97
	mov	di, ax	;@5EF9A
@@2:	mov	ax, 12h	;@5EF9C
	push	ax	;@5EF9F
	mov	es, word ptr ds:[83A2h]	;@5EFA0
	push	word ptr es:[si+8]	;@5EFA4
	push	di	;@5EFA8
	call	COPY_TREE_SKIP_ASSIGNS	;@5EFA9
	push	ax	;@5EFAC
	push	si	;@5EFAD
	call	dword ptr ds:[82D4h]	;@5EFAE
	pop	di	;@5EFB2
	pop	si	;@5EFB3
	pop	bp	;@5EFB4
	retf	2	;@5EFB5
EXPAND_POST_INC_DEC_O133:	push	bp	;@5EFB8
	mov	bp, sp	;@5EFB9
	sub	sp, 4	;@5EFBB
	push	si	;@5EFBE
	push	di	;@5EFBF
	mov	si, word ptr [bp+6]	;@5EFC0
	mov	es, word ptr ds:[83A2h]	;@5EFC3
	mov	di, word ptr es:[si+0Ah]	;@5EFC7
	add	word ptr es:[si], -10h	;@5EFCB
	push	di	;@5EFCF
	call	EXPR_CONTAINS_CALL	;@5EFD0
	or	ax, ax	;@5EFD3
	je	@@1	;@5EFD5
	push	di	;@5EFD7
	call	HOIST_LVALUE_ADDR_TO_TEMP	;@5EFD8
	mov	word ptr [bp-4], ax	;@5EFDB
	jmp	short @@2	;@5EFDE
@@1:	push	di	;@5EFE0
	call	COPY_TREE_SKIP_POSTINC	;@5EFE1
	mov	word ptr [bp-4], ax	;@5EFE4
	push	di	;@5EFE7
	call	COPY_TREE_SKIP_ASSIGNS	;@5EFE8
	mov	es, word ptr ds:[83A2h]	;@5EFEB
	mov	word ptr es:[si+0Ah], ax	;@5EFEF
@@2:	mov	ax, 29h	;@5EFF3
	push	ax	;@5EFF6
	mov	es, word ptr ds:[83A2h]	;@5EFF7
	push	word ptr es:[si+8]	;@5EFFB
	push	word ptr [bp-4]	;@5EFFF
	push	si	;@5F002
	call	dword ptr ds:[82D4h]	;@5F003
	mov	word ptr [bp-2], ax	;@5F007
	pop	di	;@5F00A
	pop	si	;@5F00B
	mov	sp, bp	;@5F00C
	pop	bp	;@5F00E
	retf	2	;@5F00F
EXPR_CONTAINS_CALL:	inc	bp	;@5F012
	push	bp	;@5F013
	mov	bp, sp	;@5F014
	push	si	;@5F016
	mov	si, word ptr [bp+4]	;@5F017
	or	si, si	;@5F01A
	jne	@@1	;@5F01C
	xor	ax, ax	;@5F01E
	jmp	short @@7	;@5F020
@@1:	mov	es, word ptr ds:[83A2h]	;@5F022
	cmp	word ptr es:[si], 7	;@5F026
	jg	@@2	;@5F02A
	xor	ax, ax	;@5F02C
	jmp	short @@7	;@5F02E
@@2:	mov	es, word ptr ds:[83A2h]	;@5F030
	cmp	word ptr es:[si], 33h	;@5F034
	jne	@@3	;@5F038
	push	word ptr es:[si+0Ah]	;@5F03A
	call	EXPR_CONTAINS_CALL	;@5F03E
	jmp	short @@7	;@5F041
@@3:	mov	es, word ptr ds:[83A2h]	;@5F043
	cmp	word ptr es:[si], 36h	;@5F047
	jne	@@4	;@5F04B
	mov	ax, 1	;@5F04D
	jmp	short @@7	;@5F050
@@4:	mov	es, word ptr ds:[83A2h]	;@5F052
	push	word ptr es:[si+0Ah]	;@5F056
	call	EXPR_CONTAINS_CALL	;@5F05A
	or	ax, ax	;@5F05D
	jne	@@5	;@5F05F
	mov	es, word ptr ds:[83A2h]	;@5F061
	push	word ptr es:[si+0Ch]	;@5F065
	call	EXPR_CONTAINS_CALL	;@5F069
	or	ax, ax	;@5F06C
	je	@@6	;@5F06E
@@5:	mov	ax, 1	;@5F070
	jmp	short @@7	;@5F073
@@6:	xor	ax, ax	;@5F075
@@7:	pop	si	;@5F077
	pop	bp	;@5F078
	dec	bp	;@5F079
	ret	2	;@5F07A
COPY_TREE_SKIP_POSTINC:	inc	bp	;@5F07D
	push	bp	;@5F07E
	mov	bp, sp	;@5F07F
	push	si	;@5F081
	mov	si, word ptr [bp+4]	;@5F082
	or	si, si	;@5F085
	jne	@@1	;@5F087
	xor	ax, ax	;@5F089
	jmp	short @@8	;@5F08B
@@1:	push	si	;@5F08D
	call	DUPLICATE_EXPR_NODE	;@5F08E
	mov	si, ax	;@5F091
	mov	es, word ptr ds:[83A2h]	;@5F093
	cmp	word ptr es:[si], 7	;@5F097
	jg	@@2	;@5F09B
	jmp	short @@7	;@5F09D
@@2:	mov	es, word ptr ds:[83A2h]	;@5F09F
	cmp	word ptr es:[si], 33h	;@5F0A3
	jne	@@3	;@5F0A7
	jmp	short @@6	;@5F0A9
@@3:	mov	es, word ptr ds:[83A2h]	;@5F0AB
	cmp	word ptr es:[si], 23h	;@5F0AF
	je	@@4	;@5F0B3
	cmp	word ptr es:[si], 24h	;@5F0B5
	jne	@@5	;@5F0B9
@@4:	mov	es, word ptr ds:[83A2h]	;@5F0BB
	push	word ptr es:[si+0Ah]	;@5F0BF
	call	COPY_TREE_SKIP_POSTINC	;@5F0C3
	jmp	short @@8	;@5F0C6
@@5:	mov	es, word ptr ds:[83A2h]	;@5F0C8
	push	word ptr es:[si+0Ch]	;@5F0CC
	call	COPY_TREE_SKIP_POSTINC	;@5F0D0
	mov	es, word ptr ds:[83A2h]	;@5F0D3
	mov	word ptr es:[si+0Ch], ax	;@5F0D7
@@6:	mov	es, word ptr ds:[83A2h]	;@5F0DB
	push	word ptr es:[si+0Ah]	;@5F0DF
	call	COPY_TREE_SKIP_POSTINC	;@5F0E3
	mov	es, word ptr ds:[83A2h]	;@5F0E6
	mov	word ptr es:[si+0Ah], ax	;@5F0EA
@@7:	mov	ax, si	;@5F0EE
@@8:	pop	si	;@5F0F0
	pop	bp	;@5F0F1
	dec	bp	;@5F0F2
	ret	2	;@5F0F3
COPY_TREE_SKIP_ASSIGNS:	inc	bp	;@5F0F6
	push	bp	;@5F0F7
	mov	bp, sp	;@5F0F8
	push	si	;@5F0FA
	mov	si, word ptr [bp+4]	;@5F0FB
	or	si, si	;@5F0FE
	jne	@@1	;@5F100
	xor	ax, ax	;@5F102
	jmp	short @@7	;@5F104
@@1:	push	si	;@5F106
	call	DUPLICATE_EXPR_NODE	;@5F107
	mov	si, ax	;@5F10A
	mov	es, word ptr ds:[83A2h]	;@5F10C
	cmp	word ptr es:[si], 7	;@5F110
	jg	@@2	;@5F114
	jmp	short @@6	;@5F116
@@2:	mov	es, word ptr ds:[83A2h]	;@5F118
	cmp	word ptr es:[si], 33h	;@5F11C
	jne	@@3	;@5F120
	jmp	short @@5	;@5F122
@@3:	mov	es, word ptr ds:[83A2h]	;@5F124
	cmp	word ptr es:[si], 12h	;@5F128
	jl	@@4	;@5F12C
	cmp	word ptr es:[si], 1Ch	;@5F12E
	jg	@@4	;@5F132
	push	word ptr es:[si+0Ah]	;@5F134
	call	COPY_TREE_SKIP_ASSIGNS	;@5F138
	jmp	short @@7	;@5F13B
@@4:	mov	es, word ptr ds:[83A2h]	;@5F13D
	push	word ptr es:[si+0Ch]	;@5F141
	call	COPY_TREE_SKIP_ASSIGNS	;@5F145
	mov	es, word ptr ds:[83A2h]	;@5F148
	mov	word ptr es:[si+0Ch], ax	;@5F14C
@@5:	mov	es, word ptr ds:[83A2h]	;@5F150
	push	word ptr es:[si+0Ah]	;@5F154
	call	COPY_TREE_SKIP_ASSIGNS	;@5F158
	mov	es, word ptr ds:[83A2h]	;@5F15B
	mov	word ptr es:[si+0Ah], ax	;@5F15F
@@6:	mov	ax, si	;@5F163
@@7:	pop	si	;@5F165
	pop	bp	;@5F166
	dec	bp	;@5F167
	ret	2	;@5F168
DUPLICATE_EXPR_NODE:	inc	bp	;@5F16B
	push	bp	;@5F16C
	mov	bp, sp	;@5F16D
	push	si	;@5F16F
	push	ds	;@5F170
	mov	ax, 83A2h	;@5F171
	push	ax	;@5F174
	mov	ax, 14h	;@5F175
	push	ax	;@5F178
	call	far ptr PM_0BF8F	;@5F179
	mov	si, ax	;@5F17E
	push	word ptr ds:[83A2h]	;@5F180
	push	si	;@5F184
	push	word ptr ds:[83A2h]	;@5F185
	push	word ptr [bp+4]	;@5F189
	mov	cx, 14h	;@5F18C
	call	far ptr PM_BCC_RUNTIME_COPY	;@5F18F
	mov	ax, si	;@5F194
	pop	si	;@5F196
	pop	bp	;@5F197
	dec	bp	;@5F198
	ret	2	;@5F199
HOIST_LVALUE_ADDR_TO_TEMP:	inc	bp	;@5F19C
	push	bp	;@5F19D
	mov	bp, sp	;@5F19E
	sub	sp, 0Ah	;@5F1A0
	push	si	;@5F1A3
	push	di	;@5F1A4
	mov	si, word ptr [bp+4]	;@5F1A5
	mov	es, word ptr ds:[83A2h]	;@5F1A8
	cmp	word ptr es:[si], 33h	;@5F1AC
	jne	@@1	;@5F1B0
	mov	ax, word ptr es:[si+0Ah]	;@5F1B2
	mov	word ptr [bp-2], ax	;@5F1B6
	jmp	short @@2	;@5F1B9
@@1:	mov	word ptr [bp-2], si	;@5F1BB
@@2:	mov	bx, word ptr [bp-2]	;@5F1BE
	mov	es, word ptr ds:[83A2h]	;@5F1C1
	mov	di, word ptr es:[bx+0Ah]	;@5F1C5
	push	word ptr es:[di+8]	;@5F1C9
	call	dword ptr ds:[82E0h]	;@5F1CD
	mov	word ptr [bp-0Ah], ax	;@5F1D1
	mov	ax, 5	;@5F1D4
	push	ax	;@5F1D7
	mov	es, word ptr ds:[83A2h]	;@5F1D8
	push	word ptr es:[di+8]	;@5F1DC
	push	word ptr [bp-0Ah]	;@5F1E0
	xor	ax, ax	;@5F1E3
	push	ax	;@5F1E5
	push	ax	;@5F1E6
	call	dword ptr ds:[82D8h]	;@5F1E7
	mov	word ptr [bp-4], ax	;@5F1EB
	mov	ax, 5	;@5F1EE
	push	ax	;@5F1F1
	mov	es, word ptr ds:[83A2h]	;@5F1F2
	push	word ptr es:[di+8]	;@5F1F6
	push	word ptr [bp-0Ah]	;@5F1FA
	xor	ax, ax	;@5F1FD
	push	ax	;@5F1FF
	push	ax	;@5F200
	call	dword ptr ds:[82D8h]	;@5F201
	mov	bx, word ptr [bp-2]	;@5F205
	mov	es, word ptr ds:[83A2h]	;@5F208
	mov	word ptr es:[bx+0Ah], ax	;@5F20C
	mov	ax, 12h	;@5F210
	push	ax	;@5F213
	push	word ptr es:[di+8]	;@5F214
	push	word ptr [bp-4]	;@5F218
	push	di	;@5F21B
	call	dword ptr ds:[82D4h]	;@5F21C
	mov	word ptr [bp-6], ax	;@5F220
	mov	ax, 31h	;@5F223
	push	ax	;@5F226
	mov	bx, word ptr [bp-2]	;@5F227
	mov	es, word ptr ds:[83A2h]	;@5F22A
	push	word ptr es:[bx+8]	;@5F22E
	push	word ptr [bp-6]	;@5F232
	xor	ax, ax	;@5F235
	push	ax	;@5F237
	call	dword ptr ds:[82D4h]	;@5F238
	mov	word ptr [bp-8], ax	;@5F23C
	mov	es, word ptr ds:[83A2h]	;@5F23F
	cmp	word ptr es:[si], 33h	;@5F243
	jne	@@3	;@5F247
	push	word ptr [bp-8]	;@5F249
	push	word ptr es:[si+8]	;@5F24C
	mov	al, byte ptr es:[si+0Ch]	;@5F250
	push	ax	;@5F254
	mov	al, byte ptr es:[si+0Dh]	;@5F255
	push	ax	;@5F259
	call	dword ptr ds:[82CCh]	;@5F25A
	mov	word ptr [bp-8], ax	;@5F25E
@@3:	mov	ax, word ptr [bp-8]	;@5F261
	pop	di	;@5F264
	pop	si	;@5F265
	mov	sp, bp	;@5F266
	pop	bp	;@5F268
	dec	bp	;@5F269
	ret	2	;@5F26A
TREE_HAS_SIDE_EFFECTS_O133:	push	bp	;@5F26D
	mov	bp, sp	;@5F26E
	push	si	;@5F270
	mov	si, word ptr [bp+6]	;@5F271
	jmp	short @@4	;@5F274
@@1:	mov	es, word ptr ds:[83A2h]	;@5F276
	mov	bx, word ptr es:[si]	;@5F27A
	dec	bx	;@5F27D
	cmp	bx, 35h	;@5F27E
	ja	@@2	;@5F281
	shl	bx, 1	;@5F283
	jmp	word ptr cs:[bx+0E92h]	;@5F285
	jmp	short @@5	;@5F28A
	mov	ax, 1	;@5F28C
	jmp	short @@6	;@5F28F
	jmp	short @@3	;@5F291
@@2:	mov	es, word ptr ds:[83A2h]	;@5F293
	cmp	word ptr es:[si+0Ch], 0	;@5F297
	je	@@3	;@5F29C
	push	word ptr es:[si+0Ch]	;@5F29E
	call	dword ptr ds:[8304h]	;@5F2A2
	or	ax, ax	;@5F2A6
	je	@@3	;@5F2A8
	mov	ax, 1	;@5F2AA
	jmp	short @@6	;@5F2AD
@@3:	mov	es, word ptr ds:[83A2h]	;@5F2AF
	mov	si, word ptr es:[si+0Ah]	;@5F2B3
@@4:	or	si, si	;@5F2B7
	jne	@@1	;@5F2B9
@@5:	xor	ax, ax	;@5F2BB
@@6:	pop	si	;@5F2BD
	pop	bp	;@5F2BE
	retf	2	;@5F2BF
	db	5Ah, 0Eh, 5Ah, 0Eh, 5Ah, 0Eh, 5Ah, 0Eh, 5Ah, 0Eh, 5Ah, 0Eh, 5Ah	;@5F2C2
	db	0Eh, 63h, 0Eh, 63h, 0Eh, 63h, 0Eh, 63h, 0Eh, 63h, 0Eh, 63h, 0Eh
	db	63h, 0Eh, 63h, 0Eh, 63h, 0Eh, 63h, 0Eh, 5Ch, 0Eh, 5Ch, 0Eh, 5Ch
	db	0Eh, 5Ch, 0Eh, 5Ch, 0Eh, 5Ch, 0Eh, 5Ch, 0Eh, 5Ch, 0Eh, 5Ch, 0Eh
	db	5Ch, 0Eh, 5Ch, 0Eh, 63h, 0Eh, 63h, 0Eh, 63h, 0Eh, 63h, 0Eh, 63h
	db	0Eh, 63h, 0Eh, 5Ch, 0Eh, 5Ch, 0Eh, 63h, 0Eh, 63h, 0Eh, 63h, 0Eh
	db	63h, 0Eh, 63h, 0Eh, 63h, 0Eh, 63h, 0Eh, 63h, 0Eh, 63h, 0Eh, 63h
	db	0Eh, 63h, 0Eh, 63h, 0Eh, 63h, 0Eh, 63h, 0Eh, 61h, 0Eh, 63h, 0Eh
	db	63h, 0Eh, 5Ch, 0Eh
SEG_PTR_FROM_FAR_ADJUST_O133:	push	bp	;@5F32E
	mov	bp, sp	;@5F32F
	push	si	;@5F331
	push	di	;@5F332
	mov	si, word ptr [bp+0Ah]	;@5F333
	cmp	word ptr [bp+6], 0Eh	;@5F336
	jne	@@5	;@5F33A
	cmp	word ptr [bp+8], 0Fh	;@5F33C
	je	@@1	;@5F340
	cmp	word ptr [bp+8], 10h	;@5F342
	jne	@@5	;@5F346
@@1:	mov	es, word ptr ds:[83A2h]	;@5F348
	mov	ax, word ptr es:[si]	;@5F34C
	cmp	ax, 6	;@5F34F
	je	@@3	;@5F352
	jg	@@2	;@5F354
	cmp	ax, 1	;@5F356
	je	@@3	;@5F359
	cmp	ax, 5	;@5F35B
	je	@@3	;@5F35E
	jmp	short @@5	;@5F360
@@2:	cmp	ax, 31h	;@5F362
	je	@@4	;@5F365
	jmp	short @@5	;@5F367
@@3:	mov	es, word ptr ds:[83A2h]	;@5F369
	add	word ptr es:[si+0Ch], 2	;@5F36D
	jmp	short @@5	;@5F372
@@4:	mov	ax, 5	;@5F374
	push	ax	;@5F377
	call	dword ptr ds:[8324h]	;@5F378
	push	ax	;@5F37C
	xor	ax, ax	;@5F37D
	mov	dx, 2	;@5F37F
	push	ax	;@5F382
	push	dx	;@5F383
	call	dword ptr ds:[82D0h]	;@5F384
	mov	di, ax	;@5F388
	mov	ax, 8	;@5F38A
	push	ax	;@5F38D
	mov	es, word ptr ds:[83A2h]	;@5F38E
	mov	bx, word ptr es:[si+0Ah]	;@5F392
	push	word ptr es:[bx+8]	;@5F396
	push	word ptr es:[si+0Ah]	;@5F39A
	push	di	;@5F39E
	call	dword ptr ds:[82D4h]	;@5F39F
	mov	di, ax	;@5F3A3
	push	di	;@5F3A5
	call	far ptr PM_0C06F	;@5F3A6
	mov	es, word ptr ds:[83A2h]	;@5F3AB
	mov	word ptr es:[si+0Ah], ax	;@5F3AF
@@5:	pop	di	;@5F3B3
	pop	si	;@5F3B4
	pop	bp	;@5F3B5
	retf	6	;@5F3B6
O133	ends

G5F3B9	segment byte public 'CODE'
	db	9Ch, 3, 4Ch, 3, 0C7h, 2, 5Ch, 2, 3Eh, 2, 0F7h, 1, 89h, 1, 17h	;@5F3B9
	db	1, 0A8h, 0, 38h, 0, 53h, 6, 47h, 6, 2Fh, 6, 17h, 6, 6, 6, 0EEh
	db	5, 0DFh, 5, 52h, 5, 45h, 5, 34h, 5, 23h, 5, 14h, 5, 0FCh, 4, 79h
	db	0Fh, 62h, 0Dh, 4Ch, 0Dh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0
G5F3B9	ends

O134	segment para public 'CODE'
	assume	cs:O134
BCC_STMT_DECL_NEW_O134:	push	bp	;@5F400
	mov	bp, sp	;@5F401
	push	si	;@5F403
	push	word ptr [bp+6]	;@5F404
	mov	ax, 1	;@5F407
	push	ax	;@5F40A
	call	PARSE_DECLARATOR_TREE	;@5F40B
	mov	si, ax	;@5F40E
	or	si, si	;@5F410
	jne	@@1	;@5F412
	xor	ax, ax	;@5F414
	jmp	short @@2	;@5F416
@@1:	mov	ax, word ptr ds:[8854h]	;@5F418
	mov	word ptr ds:[883Eh], ax	;@5F41B
	mov	ax, word ptr ds:[8858h]	;@5F41E
	mov	word ptr ds:[8842h], ax	;@5F421
	mov	ax, word ptr ds:[884Eh]	;@5F424
	mov	word ptr ds:[884Ch], ax	;@5F427
	mov	ax, si	;@5F42A
@@2:	pop	si	;@5F42C
	pop	bp	;@5F42D
	retf	2	;@5F42E
PARSE_PARAM_DECLARATOR_O134:	push	bp	;@5F431
	mov	bp, sp	;@5F432
	push	si	;@5F434
	xor	ax, ax	;@5F435
	push	ax	;@5F437
	push	ax	;@5F438
	call	PARSE_DECLARATOR_TREE	;@5F439
	mov	si, ax	;@5F43C
	or	si, si	;@5F43E
	jne	@@1	;@5F440
	xor	ax, ax	;@5F442
	jmp	short @@2	;@5F444
@@1:	mov	ax, word ptr ds:[8854h]	;@5F446
	mov	word ptr ds:[8838h], ax	;@5F449
	mov	ax, si	;@5F44C
@@2:	pop	si	;@5F44E
	pop	bp	;@5F44F
	retf	;@5F450
PARSE_ABSTRACT_DECLARATOR_O134:	push	bp	;@5F451
	mov	bp, sp	;@5F452
	xor	ax, ax	;@5F454
	push	ax	;@5F456
	mov	ax, 0FFFFh	;@5F457
	push	ax	;@5F45A
	call	PARSE_DECLARATOR_TREE	;@5F45B
	pop	bp	;@5F45E
	retf	;@5F45F
BCC_STMT_BEGIN_O134:	push	bp	;@5F460
	mov	bp, sp	;@5F461
	sub	sp, 6	;@5F463
@@1:	xor	ax, ax	;@5F466
	mov	word ptr [bp-2], ax	;@5F468
	mov	word ptr [bp-4], ax	;@5F46B
	mov	word ptr [bp-6], ax	;@5F46E
	mov	bx, word ptr ds:[847Ch]	;@5F471
	sub	bx, 46h	;@5F475
	cmp	bx, 10h	;@5F478
	ja	@@2	;@5F47B
	shl	bx, 1	;@5F47D
	jmp	word ptr cs:[bx+1C0h]	;@5F47F
	mov	word ptr [bp-4], 1	;@5F484
	jmp	@@4	;@5F489
	mov	word ptr [bp-4], 2	;@5F48C
	jmp	@@4	;@5F491
	mov	word ptr [bp-4], 4	;@5F494
	jmp	@@4	;@5F499
	mov	word ptr [bp-4], 3	;@5F49C
	jmp	@@4	;@5F4A1
	mov	word ptr [bp-6], 2	;@5F4A4
	jmp	@@4	;@5F4A9
	mov	word ptr [bp-6], 80h	;@5F4AC
	jmp	short @@4	;@5F4B1
	mov	word ptr [bp-6], 10h	;@5F4B3
	jmp	short @@4	;@5F4B8
	mov	word ptr [bp-2], 2	;@5F4BA
	jmp	short @@4	;@5F4BF
	mov	word ptr [bp-2], 4	;@5F4C1
	jmp	short @@4	;@5F4C6
	mov	word ptr [bp-2], 1	;@5F4C8
	jmp	short @@4	;@5F4CD
	mov	word ptr [bp-2], 3	;@5F4CF
	jmp	short @@4	;@5F4D4
	mov	word ptr [bp-2], 7	;@5F4D6
	jmp	short @@4	;@5F4DB
	mov	word ptr [bp-2], 8	;@5F4DD
	jmp	short @@4	;@5F4E2
	mov	word ptr [bp-2], 9	;@5F4E4
	jmp	short @@4	;@5F4E9
	mov	word ptr [bp-2], 0Ah	;@5F4EB
	jmp	short @@4	;@5F4F0
@@2:	cmp	byte ptr [bp+6], 0	;@5F4F2
	je	@@3	;@5F4F6
	cmp	byte ptr [bp+7], 3	;@5F4F8
	jg	@@3	;@5F4FC
	cmp	byte ptr [bp+7], 2	;@5F4FE
	jl	@@3	;@5F502
	mov	byte ptr [bp+7], 0	;@5F504
	mov	ax, 31h	;@5F508
	push	ax	;@5F50B
	call	far ptr PM_0061D	;@5F50C
	inc	sp	;@5F511
	inc	sp	;@5F512
@@3:	push	word ptr [bp+0Ch]	;@5F513
	push	word ptr [bp+0Ah]	;@5F516
	lea	ax, [bp+6]	;@5F519
	push	ss	;@5F51C
	push	ax	;@5F51D
	mov	cx, 3	;@5F51E
	call	far ptr PM_BCC_RUNTIME_COPY	;@5F521
	mov	ax, word ptr [bp+0Ah]	;@5F526
	jmp	@@13	;@5F529
@@4:	mov	al, byte ptr [bp+8]	;@5F52C
	cbw	;@5F52F
	test	word ptr [bp-6], ax	;@5F530
	je	@@5	;@5F533
	mov	ax, 31h	;@5F535
	push	ax	;@5F538
	call	far ptr PM_0061D	;@5F539
	inc	sp	;@5F53E
	inc	sp	;@5F53F
@@5:	mov	al, byte ptr [bp-6]	;@5F540
	or	byte ptr [bp+8], al	;@5F543
	cmp	word ptr [bp-4], 0	;@5F546
	je	@@7	;@5F54A
	cmp	byte ptr [bp+6], 0	;@5F54C
	je	@@6	;@5F550
	mov	ax, 31h	;@5F552
	push	ax	;@5F555
	call	far ptr PM_0061D	;@5F556
	inc	sp	;@5F55B
	inc	sp	;@5F55C
@@6:	mov	al, byte ptr [bp-4]	;@5F55D
	mov	byte ptr [bp+6], al	;@5F560
@@7:	cmp	word ptr [bp-2], 0	;@5F563
	je	@@9	;@5F567
	cmp	byte ptr [bp+7], 0	;@5F569
	je	@@8	;@5F56D
	mov	ax, 31h	;@5F56F
	push	ax	;@5F572
	call	far ptr PM_0061D	;@5F573
	inc	sp	;@5F578
	inc	sp	;@5F579
@@8:	mov	al, byte ptr [bp-2]	;@5F57A
	mov	byte ptr [bp+7], al	;@5F57D
@@9:	cmp	byte ptr [bp+7], 8	;@5F580
	jne	@@10	;@5F584
	cmp	byte ptr [bp+6], 4	;@5F586
	jne	@@10	;@5F58A
	mov	ax, 31h	;@5F58C
	push	ax	;@5F58F
	call	far ptr PM_0061D	;@5F590
	inc	sp	;@5F595
	inc	sp	;@5F596
	mov	byte ptr [bp+7], 0	;@5F597
@@10:	cmp	byte ptr ds:[7A19h], 0	;@5F59B
	je	@@11	;@5F5A0
	mov	byte ptr ds:[7A19h], 0	;@5F5A2
	mov	ax, word ptr ds:[847Ch]	;@5F5A7
	jmp	short @@12	;@5F5AA
@@11:	call	far ptr PM_0B746	;@5F5AC
@@12:	mov	ax, word ptr ds:[79EFh]	;@5F5B1
	mov	word ptr ds:[68DAh], ax	;@5F5B4
	jmp	@@1	;@5F5B7
@@13:	mov	sp, bp	;@5F5BA
	pop	bp	;@5F5BC
	retf	8	;@5F5BD
	db	94h, 0, 8Ch, 0, 84h, 0, 9Ch, 0, 0F2h, 0, 0F2h, 0, 0A4h, 0, 0B3h	;@5F5C0
	db	0, 0ACh, 0, 0DDh, 0, 0E4h, 0, 0BAh, 0, 0C1h, 0, 0C8h, 0, 0CFh
	db	0, 0D6h, 0, 0EBh, 0
PARSE_DECLARATOR_TREE:	inc	bp	;@5F5E2
	push	bp	;@5F5E3
	mov	bp, sp	;@5F5E4
	sub	sp, 16h	;@5F5E6
	push	si	;@5F5E9
	push	di	;@5F5EA
	mov	di, word ptr [bp+6]	;@5F5EB
	cmp	sp, 912Ch	;@5F5EE
	jae	@@1	;@5F5F2
	mov	ax, 6	;@5F5F4
	push	ax	;@5F5F7
	call	far ptr PM_005D6	;@5F5F8
	inc	sp	;@5F5FD
	inc	sp	;@5F5FE
@@1:	lea	ax, [bp-8]	;@5F5FF
	push	ss	;@5F602
	push	ax	;@5F603
	push	ss	;@5F604
	lea	ax, [bp-0Eh]	;@5F605
	push	ax	;@5F608
	mov	ax, 8850h	;@5F609
	mov	dx, ds	;@5F60C
	mov	cx, 4	;@5F60E
	call	far ptr PM_BCC_RUNTIME_BUILD	;@5F611
	push	cs	;@5F616
	call	BCC_STMT_BEGIN_O134	;@5F617
	lea	ax, [bp-0Eh]	;@5F61A
	push	ss	;@5F61D
	push	ax	;@5F61E
	mov	cx, 3	;@5F61F
	call	far ptr PM_BCC_RUNTIME_COPY	;@5F622
	mov	byte ptr ds:[8851h], 0	;@5F627
	mov	byte ptr ds:[8850h], 0	;@5F62C
	mov	byte ptr ds:[8852h], 0	;@5F631
	cmp	word ptr ds:[847Ch], 18h	;@5F636
	je	@@2	;@5F63B
	jmp	@@10	;@5F63D
@@2:	cmp	byte ptr ds:[7A19h], 0	;@5F640
	je	@@3	;@5F645
	mov	byte ptr ds:[7A19h], 0	;@5F647
	mov	ax, word ptr ds:[847Ch]	;@5F64C
	jmp	short @@4	;@5F64F
@@3:	call	far ptr PM_0B746	;@5F651
@@4:	call	PARSE_CV_QUALIFIERS	;@5F656
	mov	word ptr [bp-2], ax	;@5F659
	cmp	word ptr ds:[847Ch], 34h	;@5F65C
	jne	@@7	;@5F661
	call	far ptr PM_0B705	;@5F663
	mov	word ptr [bp-0Ah], ax	;@5F668
	cmp	byte ptr ds:[7A19h], 0	;@5F66B
	je	@@5	;@5F670
	mov	byte ptr ds:[7A19h], 0	;@5F672
	mov	ax, word ptr ds:[847Ch]	;@5F677
	jmp	short @@6	;@5F67A
@@5:	call	far ptr PM_0B746	;@5F67C
@@6:	jmp	short @@8	;@5F681
@@7:	mov	word ptr [bp-0Ah], 0	;@5F683
@@8:	push	di	;@5F688
	push	word ptr [bp+4]	;@5F689
	call	PARSE_DECLARATOR_TREE	;@5F68C
	mov	si, ax	;@5F68F
	or	si, si	;@5F691
	jne	@@9	;@5F693
	xor	ax, ax	;@5F695
	jmp	@@49	;@5F697
@@9:	mov	ax, 0Dh	;@5F69A
	push	ax	;@5F69D
	xor	ax, ax	;@5F69E
	xor	dx, dx	;@5F6A0
	push	ax	;@5F6A2
	push	dx	;@5F6A3
	push	si	;@5F6A4
	push	word ptr [bp-0Ah]	;@5F6A5
	mov	al, byte ptr [bp-2]	;@5F6A8
	push	ax	;@5F6AB
	lea	ax, [bp-8]	;@5F6AC
	mov	dx, ss	;@5F6AF
	mov	cx, 4	;@5F6B1
	call	far ptr PM_BCC_RUNTIME_BUILD	;@5F6B4
	call	NEW_DECLARATOR_NODE	;@5F6B9
	jmp	@@49	;@5F6BC
@@10:	mov	word ptr ds:[8854h], 0	;@5F6BF
	cmp	word ptr ds:[847Ch], 1	;@5F6C5
	je	@@11	;@5F6CA
	jmp	@@19	;@5F6CC
@@11:	cmp	byte ptr ds:[7A19h], 0	;@5F6CF
	je	@@12	;@5F6D4
	mov	byte ptr ds:[7A19h], 0	;@5F6D6
	mov	ax, word ptr ds:[847Ch]	;@5F6DB
	jmp	short @@13	;@5F6DE
@@12:	call	far ptr PM_0B746	;@5F6E0
@@13:	cmp	word ptr ds:[847Ch], 2	;@5F6E5
	je	@@14	;@5F6EA
	push	di	;@5F6EC
	push	word ptr [bp+4]	;@5F6ED
	call	PARSE_DECLARATOR_TREE	;@5F6F0
	mov	si, ax	;@5F6F3
	or	si, si	;@5F6F5
	jne	@@16	;@5F6F7
	xor	ax, ax	;@5F6F9
	jmp	@@49	;@5F6FB
@@14:	cmp	word ptr [bp+4], 0	;@5F6FE
	jg	@@15	;@5F702
	mov	ax, 12h	;@5F704
	push	ax	;@5F707
	xor	ax, ax	;@5F708
	xor	dx, dx	;@5F70A
	push	ax	;@5F70C
	push	dx	;@5F70D
	push	ax	;@5F70E
	push	ax	;@5F70F
	mov	al, 0	;@5F710
	push	ax	;@5F712
	lea	ax, [bp-8]	;@5F713
	mov	dx, ss	;@5F716
	mov	cx, 4	;@5F718
	call	far ptr PM_BCC_RUNTIME_BUILD	;@5F71B
	call	NEW_DECLARATOR_NODE	;@5F720
	mov	si, ax	;@5F723
	mov	byte ptr [bp-8], 0	;@5F725
	mov	byte ptr [bp-7], 0	;@5F729
	jmp	short @@16	;@5F72D
@@15:	xor	ax, ax	;@5F72F
	xor	dx, dx	;@5F731
	push	ax	;@5F733
	push	dx	;@5F734
	mov	ax, 79h	;@5F735
	push	ax	;@5F738
	call	far ptr PM_0BFD8	;@5F739
	add	sp, 6	;@5F73E
	xor	ax, ax	;@5F741
	jmp	@@49	;@5F743
@@16:	cmp	byte ptr ds:[7A19h], 0	;@5F746
	je	@@17	;@5F74B
	mov	byte ptr ds:[7A19h], 0	;@5F74D
	mov	ax, word ptr ds:[847Ch]	;@5F752
	jmp	short @@18	;@5F755
@@17:	call	far ptr PM_0B746	;@5F757
@@18:	jmp	short @@24	;@5F75C
@@19:	cmp	word ptr ds:[847Ch], 31h	;@5F75E
	jne	@@22	;@5F763
	cmp	word ptr [bp+4], 0	;@5F765
	jl	@@22	;@5F769
	mov	ax, word ptr ds:[8485h]	;@5F76B
	mov	word ptr ds:[8854h], ax	;@5F76E
	mov	ax, word ptr ds:[8481h]	;@5F771
	mov	word ptr ds:[8858h], ax	;@5F774
	mov	ax, word ptr ds:[847Fh]	;@5F777
	mov	word ptr ds:[884Eh], ax	;@5F77A
	cmp	byte ptr ds:[7A19h], 0	;@5F77D
	je	@@20	;@5F782
	mov	byte ptr ds:[7A19h], 0	;@5F784
	mov	ax, word ptr ds:[847Ch]	;@5F789
	jmp	short @@21	;@5F78C
@@20:	call	far ptr PM_0B746	;@5F78E
@@21:	jmp	short @@23	;@5F793
@@22:	cmp	word ptr [bp+4], 0	;@5F795
	jle	@@23	;@5F799
	xor	ax, ax	;@5F79B
	xor	dx, dx	;@5F79D
	push	ax	;@5F79F
	push	dx	;@5F7A0
	mov	ax, 79h	;@5F7A1
	push	ax	;@5F7A4
	call	far ptr PM_0BFD8	;@5F7A5
	add	sp, 6	;@5F7AA
	xor	ax, ax	;@5F7AD
	jmp	@@49	;@5F7AF
@@23:	xor	ax, ax	;@5F7B2
	push	ax	;@5F7B4
	xor	dx, dx	;@5F7B5
	push	ax	;@5F7B7
	push	dx	;@5F7B8
	push	ax	;@5F7B9
	push	ax	;@5F7BA
	mov	al, 0	;@5F7BB
	push	ax	;@5F7BD
	lea	ax, [bp-8]	;@5F7BE
	mov	dx, ss	;@5F7C1
	mov	cx, 4	;@5F7C3
	call	far ptr PM_BCC_RUNTIME_BUILD	;@5F7C6
	call	NEW_DECLARATOR_NODE	;@5F7CB
	mov	si, ax	;@5F7CE
@@24:	mov	ax, word ptr ds:[79EFh]	;@5F7D0
	mov	word ptr ds:[68DAh], ax	;@5F7D3
	cmp	word ptr ds:[847Ch], 1	;@5F7D6
	je	@@25	;@5F7DB
	cmp	word ptr ds:[847Ch], 3	;@5F7DD
	je	@@25	;@5F7E2
	cmp	byte ptr [bp-7], 0	;@5F7E4
	je	@@25	;@5F7E8
	cmp	byte ptr [bp-7], 8	;@5F7EA
	je	@@25	;@5F7EE
	cmp	byte ptr [bp-7], 0Ah	;@5F7F0
	je	@@25	;@5F7F4
	cmp	byte ptr [bp-7], 9	;@5F7F6
	je	@@25	;@5F7FA
	mov	ax, 31h	;@5F7FC
	push	ax	;@5F7FF
	call	far ptr PM_0061D	;@5F800
	inc	sp	;@5F805
	inc	sp	;@5F806
@@25:	mov	word ptr [bp-4], 0	;@5F807
	jmp	@@46	;@5F80C
@@26:	cmp	word ptr ds:[847Ch], 3	;@5F80F
	jne	@@27	;@5F814
	jmp	@@34	;@5F816
@@27:	cmp	byte ptr ds:[7A19h], 0	;@5F819
	je	@@28	;@5F81E
	mov	byte ptr ds:[7A19h], 0	;@5F820
	mov	ax, word ptr ds:[847Ch]	;@5F825
	jmp	short @@29	;@5F828
@@28:	call	far ptr PM_0B746	;@5F82A
@@29:	mov	ax, word ptr ds:[8854h]	;@5F82F
	mov	word ptr [bp-10h], ax	;@5F832
	mov	ax, word ptr ds:[8858h]	;@5F835
	mov	word ptr [bp-12h], ax	;@5F838
	mov	ax, word ptr ds:[884Eh]	;@5F83B
	mov	word ptr [bp-14h], ax	;@5F83E
	push	di	;@5F841
	nop	;@5F842
	push	cs	;@5F843
	call	PARSE_PARAMETER_LIST_O134	;@5F844
	mov	word ptr [bp-16h], ax	;@5F847
	mov	ax, word ptr [bp-10h]	;@5F84A
	mov	word ptr ds:[8854h], ax	;@5F84D
	mov	ax, word ptr [bp-12h]	;@5F850
	mov	word ptr ds:[8858h], ax	;@5F853
	mov	ax, word ptr [bp-14h]	;@5F856
	mov	word ptr ds:[884Eh], ax	;@5F859
	cmp	byte ptr ds:[8856h], 0	;@5F85C
	jne	@@30	;@5F861
	xor	ax, ax	;@5F863
	jmp	@@49	;@5F865
@@30:	mov	word ptr [bp-2], 0	;@5F868
	cmp	byte ptr ds:[8856h], 2	;@5F86D
	jne	@@31	;@5F872
	xor	di, di	;@5F874
	mov	word ptr [bp-16h], 0	;@5F876
	mov	word ptr [bp-2], 8	;@5F87B
	jmp	short @@33	;@5F880
@@31:	cmp	byte ptr ds:[8856h], 3	;@5F882
	jne	@@33	;@5F887
	cmp	byte ptr [bp-8], 1	;@5F889
	je	@@32	;@5F88D
	cmp	byte ptr [bp-8], 0	;@5F88F
	je	@@32	;@5F893
	mov	ax, 31h	;@5F895
	push	ax	;@5F898
	call	far ptr PM_0061D	;@5F899
	inc	sp	;@5F89E
	inc	sp	;@5F89F
@@32:	mov	word ptr [bp-2], 4	;@5F8A0
@@33:	mov	ax, 12h	;@5F8A5
	push	ax	;@5F8A8
	xor	ax, ax	;@5F8A9
	xor	dx, dx	;@5F8AB
	push	ax	;@5F8AD
	push	dx	;@5F8AE
	push	si	;@5F8AF
	push	word ptr [bp-16h]	;@5F8B0
	mov	al, byte ptr [bp-2]	;@5F8B3
	push	ax	;@5F8B6
	lea	ax, [bp-8]	;@5F8B7
	mov	dx, ss	;@5F8BA
	mov	cx, 4	;@5F8BC
	call	far ptr PM_BCC_RUNTIME_BUILD	;@5F8BF
	call	NEW_DECLARATOR_NODE	;@5F8C4
	mov	si, ax	;@5F8C7
	jmp	@@43	;@5F8C9
@@34:	cmp	byte ptr [bp-7], 0Ah	;@5F8CC
	jne	@@35	;@5F8D0
	mov	byte ptr [bp-7], 9	;@5F8D2
	mov	word ptr [bp-4], 1	;@5F8D6
	jmp	short @@36	;@5F8DB
@@35:	cmp	byte ptr [bp-7], 0	;@5F8DD
	je	@@36	;@5F8E1
	cmp	byte ptr [bp-7], 8	;@5F8E3
	je	@@36	;@5F8E7
	cmp	byte ptr [bp-7], 9	;@5F8E9
	je	@@36	;@5F8ED
	mov	ax, 31h	;@5F8EF
	push	ax	;@5F8F2
	call	far ptr PM_0061D	;@5F8F3
	inc	sp	;@5F8F8
	inc	sp	;@5F8F9
@@36:	cmp	byte ptr ds:[7A19h], 0	;@5F8FA
	je	@@37	;@5F8FF
	mov	byte ptr ds:[7A19h], 0	;@5F901
	mov	ax, word ptr ds:[847Ch]	;@5F906
	jmp	short @@38	;@5F909
@@37:	call	far ptr PM_0B746	;@5F90B
@@38:	cmp	word ptr ds:[847Ch], 4	;@5F910
	je	@@42	;@5F915
	mov	ax, word ptr ds:[8854h]	;@5F917
	mov	word ptr [bp-10h], ax	;@5F91A
	mov	ax, 1	;@5F91D
	push	ax	;@5F920
	call	far ptr PM_0BFF5	;@5F921
	or	ax, ax	;@5F926
	jne	@@39	;@5F928
	xor	ax, ax	;@5F92A
	jmp	@@49	;@5F92C
@@39:	mov	ax, word ptr [bp-10h]	;@5F92F
	mov	word ptr ds:[8854h], ax	;@5F932
	cmp	word ptr ds:[8487h], 0	;@5F935
	jg	@@41	;@5F93A
	jne	@@40	;@5F93C
	cmp	word ptr ds:[8485h], 0	;@5F93E
	ja	@@41	;@5F943
@@40:	mov	ax, 6Bh	;@5F945
	push	ax	;@5F948
	call	far ptr PM_0061D	;@5F949
	inc	sp	;@5F94E
	inc	sp	;@5F94F
	mov	word ptr ds:[8487h], 0	;@5F950
	mov	word ptr ds:[8485h], 1	;@5F956
@@41:	mov	ax, 11h	;@5F95C
	push	ax	;@5F95F
	push	word ptr ds:[8487h]	;@5F960
	push	word ptr ds:[8485h]	;@5F964
	push	si	;@5F968
	xor	ax, ax	;@5F969
	push	ax	;@5F96B
	mov	al, byte ptr [bp-4]	;@5F96C
	push	ax	;@5F96F
	lea	ax, [bp-8]	;@5F970
	mov	dx, ss	;@5F973
	mov	cx, 4	;@5F975
	call	far ptr PM_BCC_RUNTIME_BUILD	;@5F978
	call	NEW_DECLARATOR_NODE	;@5F97D
	mov	si, ax	;@5F980
	mov	byte ptr ds:[7A19h], 1	;@5F982
	jmp	short @@43	;@5F987
@@42:	mov	ax, 11h	;@5F989
	push	ax	;@5F98C
	xor	ax, ax	;@5F98D
	xor	dx, dx	;@5F98F
	push	ax	;@5F991
	push	dx	;@5F992
	push	si	;@5F993
	push	ax	;@5F994
	mov	al, byte ptr [bp-4]	;@5F995
	push	ax	;@5F998
	lea	ax, [bp-8]	;@5F999
	mov	dx, ss	;@5F99C
	mov	cx, 4	;@5F99E
	call	far ptr PM_BCC_RUNTIME_BUILD	;@5F9A1
	call	NEW_DECLARATOR_NODE	;@5F9A6
	mov	si, ax	;@5F9A9
@@43:	cmp	byte ptr ds:[7A19h], 0	;@5F9AB
	je	@@44	;@5F9B0
	mov	byte ptr ds:[7A19h], 0	;@5F9B2
	mov	ax, word ptr ds:[847Ch]	;@5F9B7
	jmp	short @@45	;@5F9BA
@@44:	call	far ptr PM_0B746	;@5F9BC
@@45:	mov	ax, word ptr ds:[79EFh]	;@5F9C1
	mov	word ptr ds:[68DAh], ax	;@5F9C4
@@46:	cmp	word ptr ds:[847Ch], 1	;@5F9C7
	jne	@@47	;@5F9CC
	jmp	@@26	;@5F9CE
@@47:	cmp	word ptr ds:[847Ch], 3	;@5F9D1
	jne	@@48	;@5F9D6
	jmp	@@26	;@5F9D8
@@48:	mov	ax, si	;@5F9DB
@@49:	pop	di	;@5F9DD
	pop	si	;@5F9DE
	mov	sp, bp	;@5F9DF
	pop	bp	;@5F9E1
	dec	bp	;@5F9E2
	ret	4	;@5F9E3
PARSE_PARAMETER_LIST_O134:	push	bp	;@5F9E6
	mov	bp, sp	;@5F9E7
	sub	sp, 8	;@5F9E9
	push	si	;@5F9EC
	push	di	;@5F9ED
	mov	ax, word ptr ds:[884Ah]	;@5F9EE
	mov	word ptr [bp-4], ax	;@5F9F1
	cmp	word ptr ds:[847Ch], 2	;@5F9F4
	jne	@@1	;@5F9F9
	jmp	@@38	;@5F9FB
@@1:	push	word ptr ds:[847Ch]	;@5F9FE
	call	far ptr PM_0BFB0_3F8	;@5FA02
	or	ax, ax	;@5FA07
	jne	@@2	;@5FA09
	jmp	@@28	;@5FA0B
@@2:	cmp	byte ptr ds:[1715h], 1	;@5FA0E
	jne	@@3	;@5FA13
	mov	ax, word ptr ds:[69B8h]	;@5FA15
	mov	word ptr [bp-8], ax	;@5FA18
	push	word ptr ds:[69B8h]	;@5FA1B
	call	far ptr PM_0C0C4	;@5FA1F
	mov	word ptr [bp-6], ax	;@5FA24
	mov	word ptr ds:[69B8h], ax	;@5FA27
@@3:	xor	si, si	;@5FA2A
@@4:	call	far ptr PM_0BFC4	;@5FA2C
	mov	di, ax	;@5FA31
	or	di, di	;@5FA33
	jne	@@6	;@5FA35
	cmp	byte ptr ds:[1715h], 1	;@5FA37
	jne	@@5	;@5FA3C
	mov	ax, word ptr [bp-8]	;@5FA3E
	mov	word ptr ds:[69B8h], ax	;@5FA41
	mov	word ptr ds:[7A4Ch], 0	;@5FA44
	mov	ax, word ptr [bp-6]	;@5FA4A
	mov	word ptr ds:[7A4Ah], ax	;@5FA4D
@@5:	mov	byte ptr ds:[8856h], 0	;@5FA50
	jmp	@@39	;@5FA55
@@6:	cmp	word ptr ds:[8840h], 0	;@5FA58
	jne	@@7	;@5FA5D
	jmp	short @@8	;@5FA5F
@@7:	cmp	word ptr ds:[8840h], 0Dh	;@5FA61
	je	@@9	;@5FA66
	push	ds	;@5FA68
	mov	bx, word ptr ds:[8840h]	;@5FA69
	shl	bx, 1	;@5FA6D
	push	word ptr [bx+37FAh]	;@5FA6F
	mov	ax, 102h	;@5FA73
	push	ax	;@5FA76
	call	far ptr PM_0061D	;@5FA77
	add	sp, 6	;@5FA7C
@@8:	mov	word ptr ds:[8840h], 6	;@5FA7F
@@9:	cmp	word ptr ds:[847Ch], 8	;@5FA85
	je	@@12	;@5FA8A
	cmp	word ptr ds:[847Ch], 2	;@5FA8C
	je	@@12	;@5FA91
	push	cs	;@5FA93
	call	PARSE_PARAM_DECLARATOR_O134	;@5FA94
	mov	word ptr [bp-2], ax	;@5FA97
	cmp	word ptr [bp-2], 0	;@5FA9A
	jne	@@11	;@5FA9E
	mov	ax, word ptr [bp-4]	;@5FAA0
	mov	word ptr ds:[884Ah], ax	;@5FAA3
	cmp	byte ptr ds:[1715h], 1	;@5FAA6
	jne	@@10	;@5FAAB
	mov	ax, word ptr [bp-8]	;@5FAAD
	mov	word ptr ds:[69B8h], ax	;@5FAB0
	mov	word ptr ds:[7A4Ch], 0	;@5FAB3
	mov	ax, word ptr [bp-6]	;@5FAB9
	mov	word ptr ds:[7A4Ah], ax	;@5FABC
@@10:	mov	byte ptr ds:[8856h], 0	;@5FABF
	jmp	@@39	;@5FAC4
@@11:	push	word ptr [bp-2]	;@5FAC7
	push	di	;@5FACA
	nop	;@5FACB
	push	cs	;@5FACC
	call	BCC_STMT_BIND_TYPE_O134	;@5FACD
	mov	di, ax	;@5FAD0
	jmp	short @@13	;@5FAD2
@@12:	mov	word ptr ds:[8838h], 0	;@5FAD4
@@13:	mov	ax, word ptr [bp-4]	;@5FADA
	mov	word ptr ds:[884Ah], ax	;@5FADD
	push	si	;@5FAE0
	push	word ptr ds:[8838h]	;@5FAE1
	push	di	;@5FAE5
	push	word ptr ds:[8840h]	;@5FAE6
	call	far ptr PM_0BFDD	;@5FAEA
	mov	si, ax	;@5FAEF
	cmp	word ptr ds:[847Ch], 8	;@5FAF1
	je	@@14	;@5FAF6
	mov	byte ptr ds:[8856h], 1	;@5FAF8
	jmp	@@24	;@5FAFD
@@14:	cmp	byte ptr ds:[7A19h], 0	;@5FB00
	je	@@15	;@5FB05
	mov	byte ptr ds:[7A19h], 0	;@5FB07
	mov	ax, word ptr ds:[847Ch]	;@5FB0C
	jmp	short @@16	;@5FB0F
@@15:	call	far ptr PM_0B746	;@5FB11
@@16:	cmp	word ptr ds:[847Ch], 9	;@5FB16
	jne	@@19	;@5FB1B
	cmp	byte ptr ds:[7A19h], 0	;@5FB1D
	je	@@17	;@5FB22
	mov	byte ptr ds:[7A19h], 0	;@5FB24
	mov	ax, word ptr ds:[847Ch]	;@5FB29
	jmp	short @@18	;@5FB2C
@@17:	call	far ptr PM_0B746	;@5FB2E
@@18:	mov	byte ptr ds:[8856h], 3	;@5FB33
	jmp	short @@24	;@5FB38
@@19:	push	word ptr ds:[847Ch]	;@5FB3A
	call	far ptr PM_0BFB0_3F8	;@5FB3E
	or	ax, ax	;@5FB43
	je	@@20	;@5FB45
	jmp	@@4	;@5FB47
@@20:	xor	ax, ax	;@5FB4A
	xor	dx, dx	;@5FB4C
	push	ax	;@5FB4E
	push	dx	;@5FB4F
	cmp	word ptr ds:[847Ch], 2	;@5FB50
	jne	@@21	;@5FB55
	mov	ax, 0CDh	;@5FB57
	jmp	short @@22	;@5FB5A
@@21:	mov	ax, 0E9h	;@5FB5C
@@22:	push	ax	;@5FB5F
	call	far ptr PM_0BFD8	;@5FB60
	add	sp, 6	;@5FB65
	cmp	byte ptr ds:[1715h], 1	;@5FB68
	jne	@@23	;@5FB6D
	mov	ax, word ptr [bp-8]	;@5FB6F
	mov	word ptr ds:[69B8h], ax	;@5FB72
	mov	word ptr ds:[7A4Ch], 0	;@5FB75
	mov	ax, word ptr [bp-6]	;@5FB7B
	mov	word ptr ds:[7A4Ah], ax	;@5FB7E
@@23:	mov	byte ptr ds:[8856h], 0	;@5FB81
	jmp	@@39	;@5FB86
@@24:	cmp	byte ptr ds:[1715h], 1	;@5FB89
	jne	@@25	;@5FB8E
	mov	ax, word ptr [bp-8]	;@5FB90
	mov	word ptr ds:[69B8h], ax	;@5FB93
	mov	word ptr ds:[7A4Ch], 0	;@5FB96
	mov	ax, word ptr [bp-6]	;@5FB9C
	mov	word ptr ds:[7A4Ah], ax	;@5FB9F
@@25:	cmp	word ptr ds:[847Ch], 2	;@5FBA2
	je	@@26	;@5FBA7
	xor	ax, ax	;@5FBA9
	xor	dx, dx	;@5FBAB
	push	ax	;@5FBAD
	push	dx	;@5FBAE
	mov	ax, 0E9h	;@5FBAF
	push	ax	;@5FBB2
	call	far ptr PM_0BFD8	;@5FBB3
	add	sp, 6	;@5FBB8
	mov	byte ptr ds:[8856h], 0	;@5FBBB
	jmp	@@39	;@5FBC0
@@26:	or	si, si	;@5FBC3
	je	@@27	;@5FBC5
	mov	es, word ptr ds:[83B2h]	;@5FBC7
	mov	bx, word ptr es:[si+2]	;@5FBCB
	mov	es, word ptr ds:[65B6h]	;@5FBCF
	cmp	byte ptr es:[bx], 0Ch	;@5FBD3
	jne	@@27	;@5FBD7
	mov	es, word ptr ds:[83B2h]	;@5FBD9
	cmp	word ptr es:[si+6], 0	;@5FBDD
	jne	@@27	;@5FBE2
	cmp	word ptr es:[si+4], 0	;@5FBE4
	jne	@@27	;@5FBE9
	xor	si, si	;@5FBEB
@@27:	mov	ax, si	;@5FBED
	jmp	@@40	;@5FBEF
@@28:	cmp	word ptr [bp+6], 0	;@5FBF2
	jne	@@29	;@5FBF6
	xor	ax, ax	;@5FBF8
	xor	dx, dx	;@5FBFA
	push	ax	;@5FBFC
	push	dx	;@5FBFD
	mov	ax, 86h	;@5FBFE
	push	ax	;@5FC01
	call	far ptr PM_0BFD8	;@5FC02
	add	sp, 6	;@5FC07
	mov	byte ptr ds:[8856h], 0	;@5FC0A
	jmp	@@39	;@5FC0F
@@29:	mov	ax, word ptr ds:[69B8h]	;@5FC12
	mov	word ptr [bp-6], ax	;@5FC15
	call	far ptr PM_0BFB5	;@5FC18
	xor	si, si	;@5FC1D
@@30:	cmp	word ptr ds:[847Ch], 31h	;@5FC1F
	je	@@31	;@5FC24
	xor	ax, ax	;@5FC26
	xor	dx, dx	;@5FC28
	push	ax	;@5FC2A
	push	dx	;@5FC2B
	mov	ax, 0E9h	;@5FC2C
	push	ax	;@5FC2F
	call	far ptr PM_0BFD8	;@5FC30
	add	sp, 6	;@5FC35
	mov	ax, word ptr [bp-6]	;@5FC38
	mov	word ptr ds:[69B8h], ax	;@5FC3B
	mov	byte ptr ds:[8856h], 0	;@5FC3E
	jmp	short @@39	;@5FC43
@@31:	push	si	;@5FC45
	push	word ptr ds:[8485h]	;@5FC46
	xor	ax, ax	;@5FC4A
	push	ax	;@5FC4C
	push	ax	;@5FC4D
	call	far ptr PM_0BFDD	;@5FC4E
	mov	si, ax	;@5FC53
	cmp	byte ptr ds:[7A19h], 0	;@5FC55
	je	@@32	;@5FC5A
	mov	byte ptr ds:[7A19h], 0	;@5FC5C
	mov	ax, word ptr ds:[847Ch]	;@5FC61
	jmp	short @@33	;@5FC64
@@32:	call	far ptr PM_0B746	;@5FC66
@@33:	cmp	word ptr ds:[847Ch], 2	;@5FC6B
	je	@@37	;@5FC70
	cmp	word ptr ds:[847Ch], 8	;@5FC72
	je	@@34	;@5FC77
	xor	ax, ax	;@5FC79
	xor	dx, dx	;@5FC7B
	push	ax	;@5FC7D
	push	dx	;@5FC7E
	mov	ax, 0CAh	;@5FC7F
	push	ax	;@5FC82
	call	far ptr PM_0BFD8	;@5FC83
	add	sp, 6	;@5FC88
	mov	ax, word ptr [bp-6]	;@5FC8B
	mov	word ptr ds:[69B8h], ax	;@5FC8E
	mov	byte ptr ds:[8856h], 0	;@5FC91
	jmp	short @@39	;@5FC96
@@34:	cmp	byte ptr ds:[7A19h], 0	;@5FC98
	je	@@35	;@5FC9D
	mov	byte ptr ds:[7A19h], 0	;@5FC9F
	mov	ax, word ptr ds:[847Ch]	;@5FCA4
	jmp	short @@36	;@5FCA7
@@35:	call	far ptr PM_0B746	;@5FCA9
@@36:	jmp	@@30	;@5FCAE
@@37:	mov	word ptr ds:[8836h], si	;@5FCB1
@@38:	mov	byte ptr ds:[8856h], 2	;@5FCB5
@@39:	xor	ax, ax	;@5FCBA
@@40:	pop	di	;@5FCBC
	pop	si	;@5FCBD
	mov	sp, bp	;@5FCBE
	pop	bp	;@5FCC0
	retf	2	;@5FCC1
PARSE_CV_QUALIFIERS:	push	si	;@5FCC4
	xor	si, si	;@5FCC5
@@1:	mov	ax, word ptr ds:[847Ch]	;@5FCC7
	cmp	ax, 4Ah	;@5FCCA
	je	@@2	;@5FCCD
	cmp	ax, 4Bh	;@5FCCF
	je	@@4	;@5FCD2
	jmp	short @@6	;@5FCD4
@@2:	test	si, 1	;@5FCD6
	je	@@3	;@5FCDA
	mov	ax, 31h	;@5FCDC
	push	ax	;@5FCDF
	call	far ptr PM_0061D	;@5FCE0
	inc	sp	;@5FCE5
	inc	sp	;@5FCE6
@@3:	db	81h, 0CEh, 1, 0	; or si, 1	;@5FCE7
	jmp	short @@7	;@5FCEB
@@4:	test	si, 2	;@5FCED
	je	@@5	;@5FCF1
	mov	ax, 31h	;@5FCF3
	push	ax	;@5FCF6
	call	far ptr PM_0061D	;@5FCF7
	inc	sp	;@5FCFC
	inc	sp	;@5FCFD
@@5:	db	81h, 0CEh, 2, 0	; or si, 2	;@5FCFE
	jmp	short @@7	;@5FD02
@@6:	mov	ax, si	;@5FD04
	jmp	short @@10	;@5FD06
@@7:	cmp	byte ptr ds:[7A19h], 0	;@5FD08
	je	@@8	;@5FD0D
	mov	byte ptr ds:[7A19h], 0	;@5FD0F
	mov	ax, word ptr ds:[847Ch]	;@5FD14
	jmp	short @@9	;@5FD17
@@8:	call	far ptr PM_0B746	;@5FD19
@@9:	jmp	@@1	;@5FD1E
@@10:	pop	si	;@5FD20
	ret	;@5FD21
NEW_DECLARATOR_NODE:	inc	bp	;@5FD22
	push	bp	;@5FD23
	mov	bp, sp	;@5FD24
	push	si	;@5FD26
	push	ds	;@5FD27
	mov	ax, 839Ah	;@5FD28
	push	ax	;@5FD2B
	mov	ax, 0Dh	;@5FD2C
	push	ax	;@5FD2F
	call	far ptr PM_0BF85	;@5FD30
	mov	si, ax	;@5FD35
	mov	es, word ptr ds:[839Ah]	;@5FD37
	mov	al, byte ptr [bp+12h]	;@5FD3B
	mov	byte ptr es:[si], al	;@5FD3E
	mov	ax, word ptr [bp+0Ah]	;@5FD41
	mov	word ptr es:[si+9], ax	;@5FD44
	mov	ax, word ptr [bp+10h]	;@5FD48
	mov	dx, word ptr [bp+0Eh]	;@5FD4B
	mov	word ptr es:[si+4], ax	;@5FD4E
	mov	word ptr es:[si+2], dx	;@5FD52
	mov	al, byte ptr [bp+8]	;@5FD56
	mov	byte ptr es:[si+1], al	;@5FD59
	mov	ax, word ptr [bp+0Ch]	;@5FD5D
	mov	word ptr es:[si+0Bh], ax	;@5FD60
	mov	ax, si	;@5FD64
	add	ax, 6	;@5FD66
	push	word ptr ds:[839Ah]	;@5FD69
	push	ax	;@5FD6D
	lea	ax, [bp+4]	;@5FD6E
	push	ss	;@5FD71
	push	ax	;@5FD72
	mov	cx, 3	;@5FD73
	call	far ptr PM_BCC_RUNTIME_COPY	;@5FD76
	mov	ax, si	;@5FD7B
	pop	si	;@5FD7D
	pop	bp	;@5FD7E
	dec	bp	;@5FD7F
	ret	10h	;@5FD80
BCC_STMT_BIND_TYPE_O134:	push	bp	;@5FD83
	mov	bp, sp	;@5FD84
	sub	sp, 8	;@5FD86
	push	si	;@5FD89
	push	di	;@5FD8A
	mov	si, word ptr [bp+8]	;@5FD8B
	mov	word ptr ds:[883Ah], 0	;@5FD8E
	mov	word ptr ds:[883Ch], 0	;@5FD94
	jmp	@@26	;@5FD9A
@@1:	mov	es, word ptr ds:[839Ah]	;@5FD9D
	mov	di, word ptr es:[si+0Bh]	;@5FDA1
	cmp	byte ptr es:[si], 11h	;@5FDA5
	jne	@@5	;@5FDA9
	mov	es, word ptr ds:[65B6h]	;@5FDAB
	mov	bx, word ptr [bp+6]	;@5FDAF
	cmp	byte ptr es:[bx], 12h	;@5FDB2
	je	@@2	;@5FDB6
	cmp	byte ptr es:[bx], 0Ch	;@5FDB8
	jne	@@3	;@5FDBC
@@2:	call	REPORT_TYPE_NOT_ALLOWED	;@5FDBE
@@3:	mov	es, word ptr ds:[65B6h]	;@5FDC1
	mov	bx, word ptr [bp+6]	;@5FDC5
	cmp	byte ptr es:[bx], 11h	;@5FDC8
	jne	@@4	;@5FDCC
	cmp	byte ptr es:[bx+9], 0	;@5FDCE
	je	@@4	;@5FDD3
	mov	es, word ptr ds:[839Ah]	;@5FDD5
	mov	byte ptr es:[si+1], 1	;@5FDD9
@@4:	mov	es, word ptr ds:[839Ah]	;@5FDDE
	push	word ptr es:[si+4]	;@5FDE2
	push	word ptr es:[si+2]	;@5FDE6
	push	word ptr [bp+6]	;@5FDEA
	mov	al, byte ptr es:[si+1]	;@5FDED
	cbw	;@5FDF1
	push	ax	;@5FDF2
	call	far ptr PM_0C110	;@5FDF3
	mov	word ptr [bp+6], ax	;@5FDF8
	jmp	@@25	;@5FDFB
@@5:	mov	es, word ptr ds:[839Ah]	;@5FDFE
	cmp	byte ptr es:[si], 12h	;@5FE02
	je	@@6	;@5FE06
	jmp	@@18	;@5FE08
@@6:	mov	al, byte ptr es:[si+7]	;@5FE0B
	cbw	;@5FE0F
	mov	word ptr [bp-2], ax	;@5FE10
	mov	al, byte ptr es:[si+6]	;@5FE13
	cbw	;@5FE17
	mov	word ptr [bp-6], ax	;@5FE18
	or	di, di	;@5FE1B
	je	@@13	;@5FE1D
	cmp	word ptr [bp-2], 0	;@5FE1F
	jne	@@7	;@5FE23
	mov	al, byte ptr es:[di+7]	;@5FE25
	cbw	;@5FE29
	mov	word ptr [bp-2], ax	;@5FE2A
@@7:	mov	es, word ptr ds:[839Ah]	;@5FE2D
	cmp	byte ptr es:[si+8], 0	;@5FE31
	jne	@@8	;@5FE36
	mov	al, byte ptr es:[di+8]	;@5FE38
	mov	byte ptr es:[si+8], al	;@5FE3C
	mov	byte ptr es:[di+8], 0	;@5FE40
@@8:	mov	es, word ptr ds:[839Ah]	;@5FE45
	cmp	byte ptr es:[di], 0Dh	;@5FE49
	jne	@@9	;@5FE4D
	cmp	byte ptr es:[di+7], 0	;@5FE4F
	jne	@@11	;@5FE54
	mov	al, byte ptr [bp-2]	;@5FE56
	mov	byte ptr es:[di+7], al	;@5FE59
	jmp	short @@11	;@5FE5D
@@9:	mov	es, word ptr ds:[839Ah]	;@5FE5F
	mov	al, byte ptr es:[di+7]	;@5FE63
	cbw	;@5FE67
	cmp	ax, word ptr [bp-2]	;@5FE68
	je	@@10	;@5FE6B
	mov	ax, 31h	;@5FE6D
	push	ax	;@5FE70
	call	far ptr PM_0061D	;@5FE71
	inc	sp	;@5FE76
	inc	sp	;@5FE77
@@10:	mov	es, word ptr ds:[839Ah]	;@5FE78
	mov	byte ptr es:[di+7], 0	;@5FE7C
@@11:	cmp	word ptr [bp-6], 0	;@5FE81
	jne	@@12	;@5FE85
	mov	es, word ptr ds:[839Ah]	;@5FE87
	mov	al, byte ptr es:[di+6]	;@5FE8B
	cbw	;@5FE8F
	mov	word ptr [bp-6], ax	;@5FE90
@@12:	mov	es, word ptr ds:[839Ah]	;@5FE93
	mov	byte ptr es:[di+6], 0	;@5FE97
@@13:	mov	es, word ptr ds:[839Ah]	;@5FE9C
	mov	al, byte ptr es:[si+1]	;@5FEA0
	or	al, byte ptr es:[si+8]	;@5FEA4
	cbw	;@5FEA8
	mov	word ptr [bp-4], ax	;@5FEA9
	mov	ax, word ptr [bp-2]	;@5FEAC
	cmp	ax, 8	;@5FEAF
	je	@@14	;@5FEB2
	cmp	ax, 9	;@5FEB4
	je	@@15	;@5FEB7
	cmp	ax, 0Ah	;@5FEB9
	je	@@16	;@5FEBC
	jmp	short @@17	;@5FEBE
@@14:	db	81h, 4Eh, 0FCh, 40h, 0	; or word ptr [bp-4], 40h	;@5FEC0
	jmp	short @@17	;@5FEC5
@@15:	db	81h, 4Eh, 0FCh, 1, 0	; or word ptr [bp-4], 1	;@5FEC7
	jmp	short @@17	;@5FECC
@@16:	db	81h, 4Eh, 0FCh, 3, 0	; or word ptr [bp-4], 3	;@5FECE
@@17:	db	0FFh, 76h, 6	; push word ptr [bp+6]	;@5FED3
	mov	es, word ptr ds:[839Ah]	;@5FED6
	push	word ptr es:[si+9]	;@5FEDA
	mov	al, byte ptr [bp-6]	;@5FEDE
	push	ax	;@5FEE1
	mov	al, byte ptr [bp-4]	;@5FEE2
	push	ax	;@5FEE5
	nop	;@5FEE6
	push	cs	;@5FEE7
	call	BUILD_FUNCTION_TYPE_O134	;@5FEE8
	mov	word ptr [bp+6], ax	;@5FEEB
	mov	word ptr ds:[884Ah], 0	;@5FEEE
	jmp	@@25	;@5FEF4
@@18:	mov	es, word ptr ds:[839Ah]	;@5FEF7
	cmp	byte ptr es:[si], 0Dh	;@5FEFB
	jne	@@22	;@5FEFF
	or	di, di	;@5FF01
	je	@@19	;@5FF03
	cmp	byte ptr es:[di], 0	;@5FF05
	jne	@@19	;@5FF09
	cmp	byte ptr es:[di+6], 0	;@5FF0B
	jne	@@19	;@5FF10
	mov	al, byte ptr es:[si+6]	;@5FF12
	mov	byte ptr es:[di+6], al	;@5FF16
	mov	byte ptr es:[si+6], 0	;@5FF1A
@@19:	mov	es, word ptr ds:[839Ah]	;@5FF1F
	cmp	byte ptr es:[si+6], 0	;@5FF23
	jne	@@20	;@5FF28
	cmp	byte ptr es:[si+8], 0	;@5FF2A
	je	@@21	;@5FF2F
@@20:	mov	ax, 31h	;@5FF31
	push	ax	;@5FF34
	call	far ptr PM_0061D	;@5FF35
	inc	sp	;@5FF3A
	inc	sp	;@5FF3B
@@21:	mov	es, word ptr ds:[839Ah]	;@5FF3C
	mov	al, byte ptr es:[si+1]	;@5FF40
	cbw	;@5FF44
	mov	word ptr [bp-2], ax	;@5FF45
	mov	ax, word ptr ds:[884Ah]	;@5FF48
	mov	word ptr [bp-8], ax	;@5FF4B
	push	word ptr [bp+6]	;@5FF4E
	mov	al, byte ptr [bp-8]	;@5FF51
	push	ax	;@5FF54
	push	word ptr es:[si+9]	;@5FF55
	mov	al, byte ptr es:[si+7]	;@5FF59
	push	ax	;@5FF5D
	nop	;@5FF5E
	push	cs	;@5FF5F
	call	PTR_TYPE_FOR_MODIFIER_O134	;@5FF60
	mov	word ptr [bp+6], ax	;@5FF63
	mov	ax, word ptr [bp-2]	;@5FF66
	mov	word ptr ds:[884Ah], ax	;@5FF69
	jmp	short @@25	;@5FF6C
@@22:	mov	es, word ptr ds:[839Ah]	;@5FF6E
	mov	al, byte ptr es:[si+6]	;@5FF72
	cbw	;@5FF76
	mov	word ptr ds:[883Ah], ax	;@5FF77
	cmp	byte ptr es:[si+7], 9	;@5FF7A
	je	@@23	;@5FF7F
	cmp	byte ptr es:[si+7], 0Ah	;@5FF81
	jne	@@24	;@5FF86
@@23:	mov	word ptr ds:[883Ch], 9	;@5FF88
	jmp	short @@25	;@5FF8E
@@24:	mov	es, word ptr ds:[839Ah]	;@5FF90
	cmp	byte ptr es:[si+7], 8	;@5FF94
	jne	@@25	;@5FF99
	mov	word ptr ds:[883Ch], 8	;@5FF9B
@@25:	push	ds	;@5FFA1
	mov	ax, 839Ah	;@5FFA2
	push	ax	;@5FFA5
	push	si	;@5FFA6
	call	far ptr PM_0BF94	;@5FFA7
	mov	si, di	;@5FFAC
@@26:	or	si, si	;@5FFAE
	je	@@27	;@5FFB0
	jmp	@@1	;@5FFB2
@@27:	mov	ax, word ptr [bp+6]	;@5FFB5
	pop	di	;@5FFB8
	pop	si	;@5FFB9
	mov	sp, bp	;@5FFBA
	pop	bp	;@5FFBC
	retf	4	;@5FFBD
REPORT_TYPE_NOT_ALLOWED:	mov	ax, 14h	;@5FFC0
	push	ax	;@5FFC3
	call	far ptr PM_0061D	;@5FFC4
	inc	sp	;@5FFC9
	inc	sp	;@5FFCA
	ret	;@5FFCB
IS_BARE_DECLARATOR_O134:	push	bp	;@5FFCC
	mov	bp, sp	;@5FFCD
	push	si	;@5FFCF
	mov	si, word ptr [bp+6]	;@5FFD0
	mov	es, word ptr ds:[839Ah]	;@5FFD3
	cmp	byte ptr es:[si], 0	;@5FFD7
	jne	@@1	;@5FFDB
	mov	ax, 1	;@5FFDD
	jmp	short @@2	;@5FFE0
@@1:	xor	ax, ax	;@5FFE2
@@2:	pop	si	;@5FFE4
	pop	bp	;@5FFE5
	retf	2	;@5FFE6
BUILD_FUNCTION_TYPE_O134:	push	bp	;@5FFE9
	mov	bp, sp	;@5FFEA
	push	si	;@5FFEC
	mov	si, word ptr [bp+0Ch]	;@5FFED
	cmp	byte ptr [bp+8], 4	;@5FFF0
	jne	@@1	;@5FFF4
	or	byte ptr [bp+6], 3	;@5FFF6
	jmp	short @@8	;@5FFFA
@@1:	cmp	byte ptr [bp+8], 0	;@5FFFC
	jne	@@5	;@60000
	mov	al, byte ptr ds:[1725h]	;@60002
	cbw	;@60005
	or	ax, ax	;@60006
	je	@@2	;@60008
	cmp	ax, 1	;@6000A
	je	@@3	;@6000D
	cmp	ax, 2	;@6000F
	je	@@4	;@60012
	jmp	short @@5	;@60014
@@2:	mov	byte ptr [bp+8], 1	;@60016
	jmp	short @@5	;@6001A
@@3:	mov	byte ptr [bp+8], 2	;@6001C
	jmp	short @@5	;@60020
@@4:	mov	byte ptr [bp+8], 3	;@60022
@@5:	test	byte ptr [bp+6], 43h	;@60026
	jne	@@8	;@6002A
	cmp	byte ptr ds:[170Fh], 5	;@6002C
	jne	@@6	;@60031
	or	byte ptr [bp+6], 3	;@60033
	jmp	short @@8	;@60037
@@6:	cmp	byte ptr ds:[79EDh], 0	;@60039
	je	@@7	;@6003E
	or	byte ptr [bp+6], 1	;@60040
	jmp	short @@8	;@60044
@@7:	or	byte ptr [bp+6], 40h	;@60046
@@8:	mov	es, word ptr ds:[65B6h]	;@6004A
	mov	al, byte ptr es:[si]	;@6004E
	mov	ah, 0	;@60051
	cmp	ax, 11h	;@60053
	je	@@9	;@60056
	cmp	ax, 12h	;@60058
	je	@@9	;@6005B
	jmp	short @@10	;@6005D
@@9:	call	REPORT_TYPE_NOT_ALLOWED	;@6005F
@@10:	push	si	;@60062
	push	word ptr [bp+0Ah]	;@60063
	mov	al, byte ptr [bp+8]	;@60066
	push	ax	;@60069
	mov	al, byte ptr [bp+6]	;@6006A
	cbw	;@6006D
	push	ax	;@6006E
	call	far ptr PM_0C12E	;@6006F
	pop	si	;@60074
	pop	bp	;@60075
	retf	8	;@60076
PTR_TYPE_FOR_MODIFIER_O134:	push	bp	;@60079
	mov	bp, sp	;@6007A
	sub	sp, 4	;@6007C
	push	si	;@6007F
	push	di	;@60080
	mov	si, word ptr [bp+0Ch]	;@60081
	xor	di, di	;@60084
	mov	al, byte ptr [bp+6]	;@60086
	cbw	;@60089
	mov	bx, ax	;@6008A
	cmp	bx, 0Ah	;@6008C
	jbe	@@1	;@6008F
	jmp	@@8	;@60091
@@1:	shl	bx, 1	;@60094
	jmp	word ptr cs:[bx+0D30h]	;@60096
	mov	al, byte ptr [bp+6]	;@6009B
	cbw	;@6009E
	mov	di, ax	;@6009F
	jmp	short @@7	;@600A1
	mov	word ptr [bp-2], 0Fh	;@600A3
	jmp	short @@8	;@600A8
	mov	word ptr [bp-2], 0Eh	;@600AA
	jmp	short @@8	;@600AF
	mov	word ptr [bp-2], 10h	;@600B1
	jmp	short @@8	;@600B6
	mov	es, word ptr ds:[65B6h]	;@600B8
	cmp	byte ptr es:[si], 12h	;@600BC
	jne	@@2	;@600C0
	mov	di, 2	;@600C2
	jmp	short @@7	;@600C5
@@2:	mov	di, 4	;@600C7
	jmp	short @@7	;@600CA
	db	0EBh, 42h	;@600CC
	mov	es, word ptr ds:[65B6h]	;@600CE
	cmp	byte ptr es:[si], 12h	;@600D2
	jne	@@5	;@600D6
	mov	al, byte ptr es:[si+8]	;@600D8
	cbw	;@600DC
	mov	word ptr [bp-4], ax	;@600DD
	cmp	byte ptr ds:[79EDh], 0	;@600E0
	jne	@@3	;@600E5
	test	word ptr [bp-4], 1	;@600E7
	je	@@4	;@600EC
@@3:	mov	word ptr [bp-2], 0Fh	;@600EE
	jmp	short @@8	;@600F3
@@4:	mov	di, 2	;@600F5
	mov	word ptr [bp-2], 0Dh	;@600F8
	jmp	short @@8	;@600FD
@@5:	cmp	byte ptr ds:[79EEh], 0	;@600FF
	je	@@6	;@60104
	mov	word ptr [bp-2], 0Fh	;@60106
	jmp	short @@8	;@6010B
@@6:	mov	di, 4	;@6010D
@@7:	mov	word ptr [bp-2], 0Dh	;@60110
@@8:	push	si	;@60115
	mov	al, byte ptr [bp-2]	;@60116
	push	ax	;@60119
	mov	al, byte ptr [bp+0Ah]	;@6011A
	cbw	;@6011D
	push	ax	;@6011E
	push	word ptr [bp+8]	;@6011F
	push	di	;@60122
	call	far ptr PM_0C11A	;@60123
	pop	di	;@60128
	pop	si	;@60129
	mov	sp, bp	;@6012A
	pop	bp	;@6012C
	retf	8	;@6012D
	db	0CEh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh	;@60130
	db	0Ch, 0AAh, 0Ch, 0B8h, 0Ch, 0A3h, 0Ch, 0B1h, 0Ch
O134	ends

G60146	segment byte public 'CODE'
	db	0C9h, 3, 0A8h, 3, 91h, 3, 5Ah, 3, 3Ch, 3, 1Eh, 3, 0E3h, 2, 0B7h	;@60146
	db	2, 7Fh, 2, 66h, 2, 54h, 2, 25h, 2, 14h, 2, 0FBh, 1, 0AFh, 1, 93h
	db	1, 76h, 1, 59h, 1, 3Ch, 1, 24h, 1, 0Fh, 1, 0B6h, 7, 63h, 7, 41h
	db	7, 31h, 7, 14h, 7, 0EDh, 6, 7Ah, 6, 2Fh, 6, 22h, 6, 5, 6, 0BFh
	db	5, 0A4h, 5, 7Bh, 5, 4Ch, 5, 24h, 5, 0Eh, 5, 0F6h, 4, 0C2h, 4, 9Ch
	db	4, 2Dh, 4, 3, 4, 0C7h, 0Bh, 0AAh, 0Bh, 38h, 0Bh, 74h, 0Ah, 0F6h
	db	9, 79h, 9, 33h, 9, 1Ch, 9, 0FAh, 8, 0E3h, 8, 0ACh, 8, 86h, 8, 69h
	db	8, 51h, 8, 33h, 8, 1Bh, 8, 5, 8, 26h, 0Dh, 72h, 0Ch, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G60146	ends

O135	segment para public 'CODE'
	assume	cs:O135
LMUL_WITH_OVERFLOW:	push	bp	;@601D0
	mov	bp, sp	;@601D1
	push	si	;@601D3
	mov	ax, word ptr [bp+0Ch]	;@601D4
	mov	bx, word ptr [bp+6]	;@601D7
	test	ax, ax	;@601DA
	je	@@1	;@601DC
	imul	bx	;@601DE
	jo	@@3	;@601E0
@@1:	mov	cx, word ptr [bp+8]	;@601E2
	xchg	ax, cx	;@601E5
	mov	si, word ptr [bp+0Ah]	;@601E6
	test	ax, ax	;@601E9
	je	@@2	;@601EB
	imul	si	;@601ED
	jo	@@3	;@601EF
	add	cx, ax	;@601F1
	jo	@@3	;@601F3
@@2:	mov	ax, si	;@601F5
	mul	bx	;@601F7
	add	dx, cx	;@601F9
@@3:	pop	si	;@601FB
	pop	bp	;@601FC
	retf	8	;@601FD
O135	ends

G60200	segment byte public 'CODE'
	db	10h dup (0)	;@60200
G60200	ends
	end
