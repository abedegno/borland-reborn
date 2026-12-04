	.286p
	locals

G2A199	segment byte public 'CODE'
	db	86h, 3, 0DCh, 0, 0BBh, 0, 59h, 4, 50h, 9, 40h, 9, 0, 0, 0, 0, 0	;@2A199
	db	0, 0, 0, 0, 0, 0
G2A199	ends

O071	segment para public 'CODE'
	assume	cs:O071
L2A1B0:	push	bp	;@2A1B0
	mov	bp, sp	;@2A1B1
	dec	sp	;@2A1B3
	dec	sp	;@2A1B4
	push	si	;@2A1B5
	mov	si, word ptr [bp+6]	;@2A1B6
	jmp	short @@2	;@2A1B9
@@1:	mov	word ptr [bp-2], si	;@2A1BB
	mov	es, word ptr ds:[6624h]	;@2A1BE
	mov	si, word ptr es:[si]	;@2A1C2
	push	ds	;@2A1C5
	mov	ax, 6624h	;@2A1C6
	push	ax	;@2A1C9
	push	word ptr [bp-2]	;@2A1CA
	db	9Ah, 34h, 0, 0E0h, 3	; lcall 0x3e0, 0x34	;@2A1CD
@@2:	or	si, si	;@2A1D2
	jne	@@1	;@2A1D4
	pop	si	;@2A1D6
	mov	sp, bp	;@2A1D7
	pop	bp	;@2A1D9
	retf	2	;@2A1DA
	push	bp	;@2A1DD
	mov	bp, sp	;@2A1DE
	push	si	;@2A1E0
	push	di	;@2A1E1
	mov	di, word ptr [bp+8]	;@2A1E2
	mov	si, word ptr [bp+6]	;@2A1E5
	or	si, si	;@2A1E8
	jne	@@3	;@2A1EA
	mov	al, 0	;@2A1EC
	jmp	short @@7	;@2A1EE
@@3:	mov	es, word ptr ds:[6606h]	;@2A1F0
	mov	word ptr es:[2], di	;@2A1F4
	jmp	short @@5	;@2A1F9
@@4:	mov	es, word ptr ds:[6606h]	;@2A1FB
	mov	si, word ptr es:[si]	;@2A1FF
@@5:	mov	es, word ptr ds:[6606h]	;@2A202
	cmp	word ptr es:[si+2], di	;@2A206
	jne	@@4	;@2A20A
	or	si, si	;@2A20C
	je	@@6	;@2A20E
	mov	ax, 1	;@2A210
	jmp	short @@7	;@2A213
@@6:	xor	ax, ax	;@2A215
@@7:	pop	di	;@2A217
	pop	si	;@2A218
	pop	bp	;@2A219
	retf	4	;@2A21A
	push	bp	;@2A21D
	mov	bp, sp	;@2A21E
	sub	sp, 4	;@2A220
	push	si	;@2A223
	push	di	;@2A224
	mov	si, word ptr [bp+6]	;@2A225
	mov	al, byte ptr ds:[65CAh]	;@2A228
	mov	ah, 0	;@2A22B
	or	ax, ax	;@2A22D
	jne	@@8	;@2A22F
	db	0E9h, 0C0h, 0	; jmp @@14	;@2A231
@@8:	mov	es, word ptr ds:[662Ch]	;@2A234
	mov	al, byte ptr es:[si+0Ch]	;@2A238
	mov	ah, 0	;@2A23C
	and	ax, 3	;@2A23E
	cmp	ax, 1	;@2A241
	je	@@9	;@2A244
	mov	al, byte ptr es:[si+0Ch]	;@2A246
	mov	ah, 0	;@2A24A
	and	ax, 3	;@2A24C
	cmp	ax, 2	;@2A24F
	je	@@9	;@2A252
	db	0E9h, 9Dh, 0	; jmp @@14	;@2A254
@@9:	mov	es, word ptr ds:[662Ch]	;@2A257
	test	word ptr es:[si+0Ah], 2	;@2A25B
	je	@@10	;@2A261
	db	0E9h, 8Eh, 0	; jmp @@14	;@2A263
@@10:	cmp	byte ptr ds:[1783h], 3	;@2A266
	jne	@@13	;@2A26B
	mov	al, byte ptr ds:[79EDh]	;@2A26D
	cbw	;@2A270
	or	ax, ax	;@2A271
	je	@@11	;@2A273
	test	byte ptr es:[si+6], 90h	;@2A275
	je	@@13	;@2A27A
@@11:	mov	ax, word ptr ds:[889Ah]	;@2A27C
	mov	word ptr [bp-4], ax	;@2A27F
	mov	es, word ptr ds:[662Ch]	;@2A282
	test	byte ptr es:[si+6], 80h	;@2A286
	je	@@12	;@2A28B
	or	word ptr [bp-4], 8000h	;@2A28D
@@12:	mov	ax, word ptr ds:[2ABEh]	;@2A292
	add	ax, 4000h	;@2A295
	push	ax	;@2A298
	push	word ptr [bp-4]	;@2A299
	mov	ax, 2	;@2A29C
	push	ax	;@2A29F
	push	si	;@2A2A0
	db	9Ah, 2Ah, 0, 30h, 2	; lcall 0x230, 0x2a	;@2A2A1
	push	dx	;@2A2A6
	push	ax	;@2A2A7
	db	9Ah, 43h, 0, 70h, 3	; lcall 0x370, 0x43	;@2A2A8
	push	ax	;@2A2AD
	db	9Ah, 25h, 0, 88h, 4	; lcall 0x488, 0x25	;@2A2AE
	mov	word ptr [bp-2], ax	;@2A2B3
	push	si	;@2A2B6
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@2A2B7
	mov	di, ax	;@2A2BC
	push	di	;@2A2BE
	push	word ptr [bp-2]	;@2A2BF
	call	dword ptr ds:[835Ch]	;@2A2C2
	push	di	;@2A2C6
	mov	ax, word ptr ds:[2ABEh]	;@2A2C7
	inc	word ptr ds:[2ABEh]	;@2A2CA
	push	ax	;@2A2CE
	call	dword ptr ds:[8358h]	;@2A2CF
	push	di	;@2A2D3
	mov	ax, 100h	;@2A2D4
	push	ax	;@2A2D7
	db	9Ah, 84h, 0, 28h, 3	; lcall 0x328, 0x84	;@2A2D8
@@13:	mov	es, word ptr ds:[662Ch]	;@2A2DD
	db	26h, 81h, 4Ch, 0Ah, 2, 0	; or word ptr es:[si+0Ah], 2	;@2A2E1
	db	0FFh, 36h, 72h, 63h	; push word ptr ds:[6372h]	;@2A2E7
	push	si	;@2A2EB
	db	9Ah, 0CFh, 0, 28h, 3	; lcall 0x328, 0xcf	;@2A2EC
	mov	word ptr ds:[6372h], ax	;@2A2F1
@@14:	pop	di	;@2A2F4
	pop	si	;@2A2F5
	mov	sp, bp	;@2A2F6
	pop	bp	;@2A2F8
	retf	2	;@2A2F9
	push	bp	;@2A2FC
	mov	bp, sp	;@2A2FD
	dec	sp	;@2A2FF
	dec	sp	;@2A300
	push	si	;@2A301
	push	di	;@2A302
	mov	di, word ptr [bp+8]	;@2A303
	mov	si, word ptr [bp+6]	;@2A306
	push	di	;@2A309
	push	si	;@2A30A
	mov	al, 0	;@2A30B
	push	ax	;@2A30D
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@2A30E
	or	al, al	;@2A313
	jne	@@15	;@2A315
	mov	es, word ptr ds:[65B6h]	;@2A317
	mov	bx, word ptr es:[di]	;@2A31B
	test	byte ptr [bx+9EAh], 14h	;@2A31E
	je	@@16	;@2A323
	test	byte ptr es:[di+2], 20h	;@2A325
	je	@@16	;@2A32A
	push	word ptr es:[di+7]	;@2A32C
	push	si	;@2A330
	mov	al, 0	;@2A331
	push	ax	;@2A333
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@2A334
	or	al, al	;@2A339
	je	@@16	;@2A33B
@@15:	mov	al, 0	;@2A33D
	jmp	short @@19	;@2A33F
@@16:	mov	es, word ptr ds:[65B6h]	;@2A341
	mov	bx, word ptr es:[si]	;@2A345
	test	byte ptr [bx+9EAh], 14h	;@2A348
	je	@@17	;@2A34D
	test	byte ptr es:[si+2], 20h	;@2A34F
	je	@@17	;@2A354
	mov	si, word ptr es:[si+7]	;@2A356
@@17:	push	di	;@2A35A
	push	si	;@2A35B
	mov	al, 0	;@2A35C
	push	ax	;@2A35E
	xor	ax, ax	;@2A35F
	push	ax	;@2A361
	push	ax	;@2A362
	db	9Ah, 25h, 0, 8, 3	; lcall 0x308, 0x25	;@2A363
	mov	word ptr [bp-2], ax	;@2A368
	cmp	word ptr [bp-2], 0	;@2A36B
	jne	@@18	;@2A36F
	mov	ax, 1	;@2A371
	jmp	short @@19	;@2A374
@@18:	xor	ax, ax	;@2A376
@@19:	pop	di	;@2A378
	pop	si	;@2A379
	mov	sp, bp	;@2A37A
	pop	bp	;@2A37C
	retf	4	;@2A37D
L2A380:	push	bp	;@2A380
	mov	bp, sp	;@2A381
	dec	sp	;@2A383
	dec	sp	;@2A384
	push	si	;@2A385
	push	di	;@2A386
	push	word ptr [bp+6]	;@2A387
	xor	ax, ax	;@2A38A
	push	ax	;@2A38C
	mov	al, 0	;@2A38D
	push	ax	;@2A38F
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@2A390
	mov	di, ax	;@2A395
	push	word ptr ds:[65B2h]	;@2A397
	mov	es, word ptr ds:[65B6h]	;@2A39B
	push	word ptr es:[di]	;@2A39F
	mov	al, 0	;@2A3A2
	push	ax	;@2A3A4
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@2A3A5
	mov	word ptr [bp-2], ax	;@2A3AA
	push	word ptr [bp-2]	;@2A3AD
	mov	ax, 1Dh	;@2A3B0
	push	ax	;@2A3B3
	push	word ptr [bp+0Ah]	;@2A3B4
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@2A3B7
	push	ax	;@2A3BC
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@2A3BD
	mov	si, ax	;@2A3C2
	mov	ax, 16h	;@2A3C4
	push	ax	;@2A3C7
	push	si	;@2A3C8
	push	word ptr ds:[60E4h]	;@2A3C9
	mov	ax, word ptr [bp+8]	;@2A3CD
	cwd	;@2A3D0
	push	dx	;@2A3D1
	push	ax	;@2A3D2
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2A3D3
	push	ax	;@2A3D8
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2A3D9
	mov	si, ax	;@2A3DE
	mov	ax, 18h	;@2A3E0
	push	ax	;@2A3E3
	push	di	;@2A3E4
	push	si	;@2A3E5
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@2A3E6
	push	ax	;@2A3EB
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@2A3EC
	pop	di	;@2A3F1
	pop	si	;@2A3F2
	mov	sp, bp	;@2A3F3
	pop	bp	;@2A3F5
	retf	6	;@2A3F6
L2A3F9:	push	bp	;@2A3F9
	mov	bp, sp	;@2A3FA
	dec	sp	;@2A3FC
	dec	sp	;@2A3FD
	push	si	;@2A3FE
	push	word ptr ds:[6618h]	;@2A3FF
	mov	ax, 1Dh	;@2A403
	push	ax	;@2A406
	push	word ptr [bp+0Ah]	;@2A407
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@2A40A
	push	ax	;@2A40F
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@2A410
	mov	si, ax	;@2A415
	mov	ax, 16h	;@2A417
	push	ax	;@2A41A
	push	si	;@2A41B
	push	word ptr ds:[60E4h]	;@2A41C
	mov	ax, word ptr [bp+8]	;@2A420
	cwd	;@2A423
	push	dx	;@2A424
	push	ax	;@2A425
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2A426
	push	ax	;@2A42B
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2A42C
	mov	si, ax	;@2A431
	push	word ptr [bp+6]	;@2A433
	xor	ax, ax	;@2A436
	push	ax	;@2A438
	mov	al, 0	;@2A439
	push	ax	;@2A43B
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@2A43C
	mov	word ptr [bp-2], ax	;@2A441
	mov	ax, 18h	;@2A444
	push	ax	;@2A447
	push	word ptr [bp-2]	;@2A448
	xor	ax, ax	;@2A44B
	push	ax	;@2A44D
	mov	al, 0	;@2A44E
	push	ax	;@2A450
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@2A451
	push	ax	;@2A456
	push	si	;@2A457
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@2A458
	push	ax	;@2A45D
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@2A45E
	pop	si	;@2A463
	mov	sp, bp	;@2A464
	pop	bp	;@2A466
	retf	6	;@2A467
BUILD_SINGLE_DTOR_CALL:	push	bp	;@2A46A
	mov	bp, sp	;@2A46B
	dec	sp	;@2A46D
	dec	sp	;@2A46E
	push	si	;@2A46F
	push	di	;@2A470
	mov	di, word ptr [bp+6]	;@2A471
	push	word ptr ds:[60E4h]	;@2A474
	mov	ax, di	;@2A478
	cwd	;@2A47A
	push	dx	;@2A47B
	push	ax	;@2A47C
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2A47D
	push	ax	;@2A482
	xor	ax, ax	;@2A483
	push	ax	;@2A485
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@2A486
	mov	word ptr [bp-2], ax	;@2A48B
	mov	ax, 6	;@2A48E
	push	ax	;@2A491
	push	word ptr [bp+0Ah]	;@2A492
	push	word ptr [bp-2]	;@2A495
	nop	;@2A498
	push	cs	;@2A499
	db	0E8h, 7Bh, 9	; call L2AE18	;@2A49A
	mov	si, ax	;@2A49D
	test	di, 2	;@2A49F
	jne	@@1	;@2A4A3
	mov	es, word ptr ds:[83A2h]	;@2A4A5
	mov	bx, word ptr es:[si+0Ah]	;@2A4A9
	mov	bx, word ptr es:[bx+0Ch]	;@2A4AD
	mov	ax, word ptr [bp+8]	;@2A4B1
	mov	word ptr es:[bx+0Ch], ax	;@2A4B4
@@1:	mov	ax, si	;@2A4B8
	pop	di	;@2A4BA
	pop	si	;@2A4BB
	mov	sp, bp	;@2A4BC
	pop	bp	;@2A4BE
	retf	6	;@2A4BF
L2A4C2:	push	bp	;@2A4C2
	mov	bp, sp	;@2A4C3
	sub	sp, 8	;@2A4C5
	push	si	;@2A4C8
	push	di	;@2A4C9
	mov	di, word ptr [bp+0Ah]	;@2A4CA
	mov	si, word ptr [bp+8]	;@2A4CD
	mov	word ptr [bp-2], 0	;@2A4D0
	mov	word ptr [bp-4], 1	;@2A4D5
	mov	es, word ptr ds:[65B6h]	;@2A4DA
	test	byte ptr es:[di+2], 8	;@2A4DE
	jne	@@1	;@2A4E3
	jmp	@@11	;@2A4E5
@@1:	jmp	short @@3	;@2A4E8
@@2:	mov	es, word ptr ds:[65B6h]	;@2A4EA
	mov	cx, word ptr es:[di+0Bh]	;@2A4EE
	mov	bx, word ptr es:[di+9]	;@2A4F2
	mov	dx, word ptr [bp-2]	;@2A4F6
	mov	ax, word ptr [bp-4]	;@2A4F9
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@2A4FC
	mov	word ptr [bp-2], dx	;@2A501
	mov	word ptr [bp-4], ax	;@2A504
	mov	ax, 18h	;@2A507
	push	ax	;@2A50A
	push	word ptr [bp+0Ch]	;@2A50B
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@2A50E
	mov	word ptr [bp+0Ch], ax	;@2A513
	mov	es, word ptr ds:[65B6h]	;@2A516
	mov	di, word ptr es:[di+7]	;@2A51A
@@3:	mov	es, word ptr ds:[65B6h]	;@2A51E
	cmp	word ptr es:[di], 11h	;@2A522
	je	@@2	;@2A526
	push	si	;@2A528
	db	9Ah, 4Dh, 0, 0D8h, 2	; lcall 0x2d8, 0x4d	;@2A529
	or	al, al	;@2A52E
	je	@@4	;@2A530
	or	si, si	;@2A532
	je	@@4	;@2A534
	push	si	;@2A536
	push	word ptr ds:[60E4h]	;@2A537
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@2A53B
	push	ax	;@2A540
	mov	al, 0	;@2A541
	push	ax	;@2A543
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@2A544
	mov	si, ax	;@2A549
	mov	es, word ptr ds:[83A2h]	;@2A54B
	cmp	word ptr es:[si], 2	;@2A54F
	jne	@@4	;@2A553
	mov	ax, word ptr es:[si+0Ah]	;@2A555
	cwd	;@2A559
	push	ax	;@2A55A
	push	dx	;@2A55B
	mov	dx, word ptr [bp-2]	;@2A55C
	mov	ax, word ptr [bp-4]	;@2A55F
	pop	cx	;@2A562
	pop	bx	;@2A563
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@2A564
	mov	word ptr [bp-2], dx	;@2A569
	mov	word ptr [bp-4], ax	;@2A56C
	push	si	;@2A56F
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@2A570
	xor	si, si	;@2A575
@@4:	or	si, si	;@2A577
	jne	@@7	;@2A579
	cmp	word ptr [bp-2], 0	;@2A57B
	jne	@@5	;@2A57F
	cmp	word ptr [bp-4], 1	;@2A581
	jne	@@5	;@2A585
	mov	ax, 1	;@2A587
	jmp	short @@6	;@2A58A
@@5:	xor	ax, ax	;@2A58C
@@6:	mov	byte ptr [bp-7], al	;@2A58E
	mov	ah, 0	;@2A591
	or	ax, ax	;@2A593
	jne	@@8	;@2A595
	push	word ptr ds:[60E4h]	;@2A597
	push	word ptr [bp-2]	;@2A59B
	push	word ptr [bp-4]	;@2A59E
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2A5A1
	mov	si, ax	;@2A5A6
	jmp	short @@8	;@2A5A8
@@7:	mov	byte ptr [bp-7], 0	;@2A5AA
	mov	ax, 18h	;@2A5AE
	push	ax	;@2A5B1
	push	si	;@2A5B2
	push	word ptr ds:[60E4h]	;@2A5B3
	push	word ptr [bp-2]	;@2A5B7
	push	word ptr [bp-4]	;@2A5BA
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2A5BD
	push	ax	;@2A5C2
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2A5C3
	mov	si, ax	;@2A5C8
@@8:	push	word ptr ds:[63AAh]	;@2A5CA
	push	di	;@2A5CE
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@2A5CF
	mov	word ptr [bp-6], ax	;@2A5D4
	push	word ptr [bp-6]	;@2A5D7
	push	word ptr ds:[6654h]	;@2A5DA
	db	9Ah, 34h, 0, 40h, 5	; lcall 0x540, 0x34	;@2A5DE
	mov	ah, 0	;@2A5E3
	or	ax, ax	;@2A5E5
	jne	@@9	;@2A5E7
	mov	ax, 0A6h	;@2A5E9
	push	ax	;@2A5EC
	mov	es, word ptr ds:[65B6h]	;@2A5ED
	mov	bx, word ptr es:[di+5]	;@2A5F1
	mov	es, word ptr ds:[615Ah]	;@2A5F5
	push	word ptr es:[bx+6]	;@2A5F9
	db	9Ah, 4Dh, 0, 88h, 2	; lcall 0x288, 0x4d	;@2A5FD
	push	dx	;@2A602
	push	ax	;@2A603
	xor	ax, ax	;@2A604
	xor	dx, dx	;@2A606
	push	ax	;@2A608
	push	dx	;@2A609
	db	9Ah, 43h, 0, 88h, 2	; lcall 0x288, 0x43	;@2A60A
	push	word ptr [bp+0Ch]	;@2A60F
	jmp	@@12	;@2A612
@@9:	cmp	byte ptr [bp-7], 0	;@2A615
	je	@@10	;@2A619
	push	word ptr [bp+0Ch]	;@2A61B
	push	di	;@2A61E
	push	word ptr [bp+6]	;@2A61F
	push	cs	;@2A622
	call	BUILD_SINGLE_DTOR_CALL	;@2A623
	jmp	@@13	;@2A626
@@10:	push	word ptr ds:[6398h]	;@2A629
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2A62D
	push	ax	;@2A632
	push	word ptr ds:[64B4h]	;@2A633
	mov	ax, 1Dh	;@2A637
	push	ax	;@2A63A
	push	word ptr [bp+0Ch]	;@2A63B
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@2A63E
	push	ax	;@2A643
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@2A644
	push	ax	;@2A649
	push	word ptr ds:[66B4h]	;@2A64A
	push	di	;@2A64E
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@2A64F
	push	dx	;@2A654
	push	ax	;@2A655
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2A656
	push	ax	;@2A65B
	push	si	;@2A65C
	push	word ptr ds:[60E4h]	;@2A65D
	push	di	;@2A661
	mov	bx, word ptr [bp-6]	;@2A662
	mov	es, word ptr ds:[7AC0h]	;@2A665
	push	word ptr es:[bx+6]	;@2A669
	nop	;@2A66D
	push	cs	;@2A66E
	db	0E8h, 0D7h, 2	; call L2A949	;@2A66F
	push	ax	;@2A672
	mov	ax, word ptr [bp+6]	;@2A673
	and	ax, 1	;@2A676
	shl	ax, 1	;@2A679
	shl	ax, 1	;@2A67B
	shl	ax, 1	;@2A67D
	pop	dx	;@2A67F
	or	ax, dx	;@2A680
	cwd	;@2A682
	push	dx	;@2A683
	push	ax	;@2A684
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2A685
	push	ax	;@2A68A
	mov	ax, 1Dh	;@2A68B
	push	ax	;@2A68E
	mov	bx, word ptr [bp-6]	;@2A68F
	mov	es, word ptr ds:[7AC0h]	;@2A692
	push	word ptr es:[bx+6]	;@2A696
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2A69A
	push	ax	;@2A69F
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@2A6A0
	push	ax	;@2A6A5
	db	9Ah, 8Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x8e	;@2A6A6
	jmp	short @@13	;@2A6AB
@@11:	push	word ptr [bp+0Ch]	;@2A6AD
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@2A6B0
	push	si	;@2A6B5
@@12:	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@2A6B6
	xor	ax, ax	;@2A6BB
@@13:	pop	di	;@2A6BD
	pop	si	;@2A6BE
	mov	sp, bp	;@2A6BF
	pop	bp	;@2A6C1
	retf	8	;@2A6C2
BUILD_SUBOBJECT_DTORS:	push	bp	;@2A6C5
	mov	bp, sp	;@2A6C6
	sub	sp, 4	;@2A6C8
	push	si	;@2A6CB
	push	di	;@2A6CC
	xor	si, si	;@2A6CD
	mov	bx, word ptr [bp+6]	;@2A6CF
	mov	es, word ptr ds:[65B6h]	;@2A6D2
	mov	bx, word ptr es:[bx+5]	;@2A6D6
	mov	es, word ptr ds:[615Ah]	;@2A6DA
	mov	ax, word ptr es:[bx+0Ch]	;@2A6DE
	jmp	short @@3	;@2A6E2
@@1:	mov	bx, word ptr [bp-2]	;@2A6E4
	mov	es, word ptr ds:[6624h]	;@2A6E7
	mov	al, byte ptr es:[bx+7]	;@2A6EB
	mov	ah, 0	;@2A6EF
	or	ax, ax	;@2A6F1
	jne	@@2	;@2A6F3
	mov	bx, word ptr es:[bx+2]	;@2A6F5
	mov	es, word ptr ds:[65B6h]	;@2A6F9
	test	byte ptr es:[bx+2], 8	;@2A6FD
	je	@@2	;@2A702
	push	word ptr [bp+8]	;@2A704
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@2A707
	push	ax	;@2A70C
	mov	bx, word ptr [bp-2]	;@2A70D
	mov	es, word ptr ds:[6624h]	;@2A710
	push	word ptr es:[bx+2]	;@2A714
	xor	ax, ax	;@2A718
	push	ax	;@2A71A
	push	cs	;@2A71B
	call	BUILD_SINGLE_DTOR_CALL	;@2A71C
	mov	di, ax	;@2A71F
	push	di	;@2A721
	push	si	;@2A722
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2A723
	mov	si, ax	;@2A728
@@2:	mov	es, word ptr ds:[6624h]	;@2A72A
	mov	bx, word ptr [bp-2]	;@2A72E
	mov	ax, word ptr es:[bx]	;@2A731
@@3:	mov	word ptr [bp-2], ax	;@2A734
	cmp	word ptr [bp-2], 0	;@2A737
	jne	@@1	;@2A73B
	mov	bx, word ptr [bp+6]	;@2A73D
	mov	es, word ptr ds:[65B6h]	;@2A740
	mov	bx, word ptr es:[bx+5]	;@2A744
	mov	es, word ptr ds:[615Ah]	;@2A748
	mov	ax, word ptr es:[bx+2]	;@2A74C
	jmp	short @@6	;@2A750
@@4:	mov	bx, word ptr [bp-4]	;@2A752
	mov	es, word ptr ds:[7AC0h]	;@2A755
	test	byte ptr es:[bx+4], 3	;@2A759
	jne	@@5	;@2A75E
	mov	bx, word ptr es:[bx+8]	;@2A760
	mov	es, word ptr ds:[65B6h]	;@2A764
	test	byte ptr es:[bx+2], 8	;@2A768
	je	@@5	;@2A76D
	mov	ax, 2Fh	;@2A76F
	push	ax	;@2A772
	push	word ptr [bp+8]	;@2A773
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@2A776
	push	ax	;@2A77B
	push	word ptr [bp-4]	;@2A77C
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@2A77F
	push	ax	;@2A784
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2A785
	mov	di, ax	;@2A78A
	push	di	;@2A78C
	mov	bx, word ptr [bp-4]	;@2A78D
	mov	es, word ptr ds:[7AC0h]	;@2A790
	push	word ptr es:[bx+8]	;@2A794
	xor	ax, ax	;@2A798
	push	ax	;@2A79A
	mov	ax, 2	;@2A79B
	push	ax	;@2A79E
	push	cs	;@2A79F
	call	L2A4C2	;@2A7A0
	push	ax	;@2A7A3
	push	si	;@2A7A4
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2A7A5
	mov	si, ax	;@2A7AA
@@5:	mov	es, word ptr ds:[7AC0h]	;@2A7AC
	mov	bx, word ptr [bp-4]	;@2A7B0
	mov	ax, word ptr es:[bx]	;@2A7B3
@@6:	mov	word ptr [bp-4], ax	;@2A7B6
	cmp	word ptr [bp-4], 0	;@2A7B9
	jne	@@4	;@2A7BD
	push	word ptr [bp+8]	;@2A7BF
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@2A7C2
	mov	ax, si	;@2A7C7
	pop	di	;@2A7C9
	pop	si	;@2A7CA
	mov	sp, bp	;@2A7CB
	pop	bp	;@2A7CD
	retf	4	;@2A7CE
@@7:	push	bp	;@2A7D1
	mov	bp, sp	;@2A7D2
	dec	sp	;@2A7D4
	dec	sp	;@2A7D5
	push	ds	;@2A7D6
	mov	ax, 65C2h	;@2A7D7
	push	ax	;@2A7DA
	mov	ax, 6	;@2A7DB
	push	ax	;@2A7DE
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@2A7DF
	mov	word ptr [bp-2], ax	;@2A7E4
	mov	sp, bp	;@2A7E7
	pop	bp	;@2A7E9
	retf	;@2A7EA
	push	bp	;@2A7EB
	mov	bp, sp	;@2A7EC
	push	ds	;@2A7EE
	mov	ax, 65C2h	;@2A7EF
	push	ax	;@2A7F2
	push	word ptr [bp+6]	;@2A7F3
	db	9Ah, 34h, 0, 0E0h, 3	; lcall 0x3e0, 0x34	;@2A7F6
	pop	bp	;@2A7FB
	retf	2	;@2A7FC
	push	bp	;@2A7FF
	mov	bp, sp	;@2A800
	push	si	;@2A802
	push	di	;@2A803
	push	word ptr [bp+0Ah]	;@2A804
	push	word ptr [bp+8]	;@2A807
	xor	ax, ax	;@2A80A
	push	ax	;@2A80C
	mov	ax, 2	;@2A80D
	push	ax	;@2A810
	push	cs	;@2A811
	call	L2A4C2	;@2A812
	mov	di, ax	;@2A815
	or	di, di	;@2A817
	jne	@@8	;@2A819
	mov	ax, word ptr [bp+6]	;@2A81B
	db	0E9h, 0A3h, 0	; jmp @@12	;@2A81E
@@8:	cmp	word ptr ds:[65D8h], 0	;@2A821
	je	@@9	;@2A826
	mov	ax, 129h	;@2A828
	push	ax	;@2A82B
	mov	bx, word ptr [bp+8]	;@2A82C
	mov	es, word ptr ds:[65B6h]	;@2A82F
	mov	bx, word ptr es:[bx+5]	;@2A833
	mov	es, word ptr ds:[615Ah]	;@2A837
	mov	bx, word ptr es:[bx+6]	;@2A83B
	mov	es, word ptr ds:[662Ch]	;@2A83F
	push	word ptr es:[bx+2]	;@2A843
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@2A847
@@9:	cmp	word ptr ds:[64CAh], 0	;@2A84C
	db	74h, 22h	; je @@10	;@2A851
	mov	ax, 159h	;@2A853
	push	ax	;@2A856
	push	ds	;@2A857
	mov	ax, 0F90h	;@2A858
	push	ax	;@2A85B
	xor	ax, ax	;@2A85C
	xor	dx, dx	;@2A85E
	push	ax	;@2A860
	push	dx	;@2A861
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@2A862
	mov	bx, word ptr ds:[60F8h]	;@2A867
	mov	es, word ptr ds:[662Ch]	;@2A86B
	db	26h, 81h, 67h, 0Ah, 0FBh, 0FFh	; and word ptr es:[bx+0Ah], 0FFFBh	;@2A86F
@@10:	db	0FFh, 6, 0A6h, 66h	; inc word ptr ds:[66A6h]	;@2A875
	push	cs	;@2A879
	call	@@7	;@2A87A
	mov	si, ax	;@2A87D
	mov	es, word ptr ds:[65C2h]	;@2A87F
	mov	ax, word ptr [bp+6]	;@2A883
	mov	word ptr es:[si], ax	;@2A886
	mov	ax, word ptr ds:[66A6h]	;@2A889
	mov	word ptr es:[si+2], ax	;@2A88C
	mov	ax, word ptr ds:[65B4h]	;@2A890
	cmp	ax, word ptr ds:[65DCh]	;@2A893
	je	@@11	;@2A897
	push	di	;@2A899
	push	word ptr ds:[64BAh]	;@2A89A
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@2A89E
	push	ax	;@2A8A3
	mov	al, 1	;@2A8A4
	push	ax	;@2A8A6
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@2A8A7
	mov	di, ax	;@2A8AC
@@11:	push	di	;@2A8AE
	db	9Ah, 2Fh, 0, 20h, 3	; lcall 0x320, 0x2f	;@2A8AF
	mov	es, word ptr ds:[65C2h]	;@2A8B4
	mov	word ptr es:[si+4], ax	;@2A8B8
	push	di	;@2A8BC
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@2A8BD
	mov	ax, si	;@2A8C2
@@12:	pop	di	;@2A8C4
	pop	si	;@2A8C5
	pop	bp	;@2A8C6
	retf	6	;@2A8C7
	push	bp	;@2A8CA
	mov	bp, sp	;@2A8CB
	push	si	;@2A8CD
	push	di	;@2A8CE
	mov	di, word ptr [bp+8]	;@2A8CF
	xor	si, si	;@2A8D2
	jmp	short @@14	;@2A8D4
@@13:	mov	es, word ptr ds:[65C2h]	;@2A8D6
	mov	bx, word ptr [bp+6]	;@2A8DA
	mov	ax, word ptr es:[bx]	;@2A8DD
	mov	word ptr [bp+6], ax	;@2A8E0
@@14:	mov	bx, word ptr [bp+6]	;@2A8E3
	mov	es, word ptr ds:[65C2h]	;@2A8E6
	mov	ax, word ptr es:[bx+2]	;@2A8EA
	cmp	ax, word ptr es:[di+2]	;@2A8EE
	ja	@@13	;@2A8F2
	jmp	short @@16	;@2A8F4
@@15:	push	si	;@2A8F6
	mov	es, word ptr ds:[65C2h]	;@2A8F7
	push	word ptr es:[di+4]	;@2A8FB
	db	9Ah, 2Ah, 0, 20h, 3	; lcall 0x320, 0x2a	;@2A8FF
	push	ax	;@2A904
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2A905
	mov	si, ax	;@2A90A
	mov	es, word ptr ds:[65C2h]	;@2A90C
	mov	di, word ptr es:[di]	;@2A910
@@16:	mov	es, word ptr ds:[65C2h]	;@2A913
	mov	ax, word ptr es:[di+2]	;@2A917
	mov	bx, word ptr [bp+6]	;@2A91B
	cmp	ax, word ptr es:[bx+2]	;@2A91E
	ja	@@15	;@2A922
	or	si, si	;@2A924
	je	@@17	;@2A926
	mov	es, word ptr ds:[83A2h]	;@2A928
	mov	ax, word ptr ds:[65A1h]	;@2A92C
	mov	word ptr es:[si+14h], ax	;@2A92F
	mov	ax, word ptr ds:[65A3h]	;@2A933
	mov	word ptr es:[si+16h], ax	;@2A936
	mov	ax, word ptr ds:[65A5h]	;@2A93A
	mov	word ptr es:[si+18h], ax	;@2A93D
@@17:	mov	ax, si	;@2A941
	pop	di	;@2A943
	pop	si	;@2A944
	pop	bp	;@2A945
	retf	4	;@2A946
L2A949:	push	bp	;@2A949
	mov	bp, sp	;@2A94A
	push	si	;@2A94C
	push	di	;@2A94D
	mov	di, word ptr [bp+6]	;@2A94E
	xor	si, si	;@2A951
	mov	es, word ptr ds:[662Ch]	;@2A953
	mov	bx, word ptr es:[di+4]	;@2A957
	mov	es, word ptr ds:[65B6h]	;@2A95B
	test	byte ptr es:[bx+0Ch], 1	;@2A95F
	je	@@1	;@2A964
	mov	si, 1	;@2A966
@@1:	mov	es, word ptr ds:[662Ch]	;@2A969
	mov	bx, word ptr es:[di+4]	;@2A96D
	mov	es, word ptr ds:[65B6h]	;@2A971
	cmp	byte ptr es:[bx+0Bh], 2	;@2A975
	db	75h, 4	; jne @@2	;@2A97A
	db	81h, 0CEh, 2, 0	; or si, 2	;@2A97C
@@2:	db	8Bh, 5Eh, 8	; mov bx, word ptr [bp+8]	;@2A980
	mov	es, word ptr ds:[65B6h]	;@2A983
	mov	bx, word ptr es:[bx+5]	;@2A987
	mov	es, word ptr ds:[615Ah]	;@2A98B
	test	word ptr es:[bx+18h], 108h	;@2A98F
	db	74h, 4	; je @@3	;@2A995
	db	81h, 0CEh, 4, 0	; or si, 4	;@2A997
@@3:	db	8Bh, 0C6h	; mov ax, si	;@2A99B
	pop	di	;@2A99D
	pop	si	;@2A99E
	pop	bp	;@2A99F
	retf	4	;@2A9A0
@@4:	push	bp	;@2A9A3
	mov	bp, sp	;@2A9A4
	sub	sp, 6	;@2A9A6
	push	si	;@2A9A9
	push	di	;@2A9AA
	mov	si, word ptr [bp+6]	;@2A9AB
	push	word ptr ds:[66B4h]	;@2A9AE
	push	si	;@2A9B2
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@2A9B3
	push	dx	;@2A9B8
	push	ax	;@2A9B9
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2A9BA
	mov	word ptr [bp-2], ax	;@2A9BF
	push	word ptr ds:[6476h]	;@2A9C2
	push	si	;@2A9C6
	db	9Ah, 25h, 0, 40h, 5	; lcall 0x540, 0x25	;@2A9C7
	mov	word ptr [bp-4], ax	;@2A9CC
	cmp	word ptr [bp-4], 0	;@2A9CF
	jne	@@5	;@2A9D3
	push	word ptr ds:[65EEh]	;@2A9D5
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2A9D9
	push	ax	;@2A9DE
	jmp	short @@6	;@2A9DF
@@5:	mov	bx, word ptr [bp-4]	;@2A9E1
	mov	es, word ptr ds:[7AC0h]	;@2A9E4
	push	word ptr es:[bx+6]	;@2A9E8
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2A9EC
	mov	word ptr [bp-6], ax	;@2A9F1
	mov	bx, word ptr [bp-6]	;@2A9F4
	mov	es, word ptr ds:[83A2h]	;@2A9F7
	mov	word ptr es:[bx+0Eh], si	;@2A9FB
	push	word ptr [bp-6]	;@2A9FF
@@6:	push	word ptr [bp-2]	;@2AA02
	xor	ax, ax	;@2AA05
	push	ax	;@2AA07
	push	ax	;@2AA08
	push	ax	;@2AA09
	push	ax	;@2AA0A
	db	9Ah, 8Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x8e	;@2AA0B
	mov	di, ax	;@2AA10
	push	si	;@2AA12
	xor	ax, ax	;@2AA13
	push	ax	;@2AA15
	mov	al, 0	;@2AA16
	push	ax	;@2AA18
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@2AA19
	push	ax	;@2AA1E
	push	di	;@2AA1F
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@2AA20
	mov	di, ax	;@2AA25
	mov	ax, 0Bh	;@2AA27
	push	ax	;@2AA2A
	push	word ptr [bp+8]	;@2AA2B
	nop	;@2AA2E
	push	cs	;@2AA2F
	call	L2ACE3	;@2AA30
	push	ax	;@2AA33
	push	di	;@2AA34
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2AA35
	pop	di	;@2AA3A
	pop	si	;@2AA3B
	mov	sp, bp	;@2AA3C
	pop	bp	;@2AA3E
	retf	4	;@2AA3F
	push	bp	;@2AA42
	mov	bp, sp	;@2AA43
	dec	sp	;@2AA45
	dec	sp	;@2AA46
	push	si	;@2AA47
	push	word ptr ds:[612Eh]	;@2AA48
	push	word ptr [bp+6]	;@2AA4C
	push	cs	;@2AA4F
	call	@@4	;@2AA50
	mov	si, ax	;@2AA53
	push	word ptr [bp+8]	;@2AA55
	nop	;@2AA58
	push	cs	;@2AA59
	call	L2ACE3	;@2AA5A
	mov	word ptr [bp-2], ax	;@2AA5D
	mov	ax, 6Bh	;@2AA60
	push	ax	;@2AA63
	push	word ptr [bp-2]	;@2AA64
	push	word ptr ds:[60E4h]	;@2AA67
	xor	ax, ax	;@2AA6B
	xor	dx, dx	;@2AA6D
	push	ax	;@2AA6F
	push	dx	;@2AA70
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2AA71
	push	ax	;@2AA76
	push	si	;@2AA77
	db	9Ah, 39h, 0, 0D8h, 2	; lcall 0x2d8, 0x39	;@2AA78
	mov	si, ax	;@2AA7D
	pop	si	;@2AA7F
	mov	sp, bp	;@2AA80
	pop	bp	;@2AA82
	retf	4	;@2AA83
@@7:	push	bp	;@2AA86
	mov	bp, sp	;@2AA87
	sub	sp, 4	;@2AA89
	push	si	;@2AA8C
	push	di	;@2AA8D
	mov	word ptr [bp-2], 0	;@2AA8E
	push	word ptr [bp+8]	;@2AA93
	nop	;@2AA96
	push	cs	;@2AA97
	db	0E8h, 26h, 0Eh	; call L2B8C1	;@2AA98
	mov	si, ax	;@2AA9B
	mov	di, ax	;@2AA9D
	jmp	short @@10	;@2AA9F
@@8:	mov	es, word ptr ds:[6624h]	;@2AAA1
	mov	bx, word ptr es:[si+2]	;@2AAA5
	mov	es, word ptr ds:[65B6h]	;@2AAA9
	test	byte ptr es:[bx+2], 8	;@2AAAD
	je	@@9	;@2AAB2
	push	word ptr [bp+6]	;@2AAB4
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2AAB7
	push	ax	;@2AABC
	mov	es, word ptr ds:[6624h]	;@2AABD
	push	word ptr es:[si+4]	;@2AAC1
	push	word ptr es:[si+2]	;@2AAC5
	push	cs	;@2AAC9
	call	L2A380	;@2AACA
	mov	word ptr [bp-4], ax	;@2AACD
	push	word ptr [bp-4]	;@2AAD0
	mov	es, word ptr ds:[6624h]	;@2AAD3
	push	word ptr es:[si+2]	;@2AAD7
	xor	ax, ax	;@2AADB
	push	ax	;@2AADD
	push	ax	;@2AADE
	push	cs	;@2AADF
	call	L2A4C2	;@2AAE0
	push	ax	;@2AAE3
	push	word ptr [bp-2]	;@2AAE4
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2AAE7
	mov	word ptr [bp-2], ax	;@2AAEC
@@9:	mov	es, word ptr ds:[6624h]	;@2AAEF
	mov	si, word ptr es:[si]	;@2AAF3
@@10:	or	si, si	;@2AAF6
	jne	@@8	;@2AAF8
	push	di	;@2AAFA
	push	cs	;@2AAFB
	call	L2A1B0	;@2AAFC
	mov	ax, word ptr [bp-2]	;@2AAFF
	pop	di	;@2AB02
	pop	si	;@2AB03
	mov	sp, bp	;@2AB04
	pop	bp	;@2AB06
	retf	4	;@2AB07
	push	bp	;@2AB0A
	mov	bp, sp	;@2AB0B
	sub	sp, 0Ah	;@2AB0D
	push	si	;@2AB10
	push	di	;@2AB11
	push	word ptr [bp+0Ah]	;@2AB12
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2AB15
	push	ax	;@2AB1A
	push	word ptr [bp+0Ch]	;@2AB1B
	push	cs	;@2AB1E
	call	BUILD_SUBOBJECT_DTORS	;@2AB1F
	mov	word ptr [bp-4], ax	;@2AB22
	push	word ptr [bp+0Ch]	;@2AB25
	push	word ptr [bp+0Ah]	;@2AB28
	push	cs	;@2AB2B
	call	@@7	;@2AB2C
	mov	di, ax	;@2AB2F
	or	di, di	;@2AB31
	je	@@11	;@2AB33
	mov	ax, 1Bh	;@2AB35
	push	ax	;@2AB38
	push	word ptr [bp+6]	;@2AB39
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2AB3C
	push	ax	;@2AB41
	push	word ptr ds:[60E4h]	;@2AB42
	xor	ax, ax	;@2AB46
	mov	dx, 2	;@2AB48
	push	ax	;@2AB4B
	push	dx	;@2AB4C
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2AB4D
	push	ax	;@2AB52
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2AB53
	mov	word ptr [bp-6], ax	;@2AB58
	mov	ax, 6Bh	;@2AB5B
	push	ax	;@2AB5E
	push	word ptr [bp-6]	;@2AB5F
	push	di	;@2AB62
	push	word ptr ds:[60E4h]	;@2AB63
	xor	ax, ax	;@2AB67
	xor	dx, dx	;@2AB69
	push	ax	;@2AB6B
	push	dx	;@2AB6C
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2AB6D
	push	ax	;@2AB72
	db	9Ah, 39h, 0, 0D8h, 2	; lcall 0x2d8, 0x39	;@2AB73
	mov	di, ax	;@2AB78
	push	word ptr [bp-4]	;@2AB7A
	push	di	;@2AB7D
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2AB7E
	mov	word ptr [bp-4], ax	;@2AB83
@@11:	push	word ptr ds:[6470h]	;@2AB86
	push	word ptr [bp+0Ch]	;@2AB8A
	db	9Ah, 39h, 0, 40h, 5	; lcall 0x540, 0x39	;@2AB8D
	mov	word ptr [bp-2], ax	;@2AB92
	cmp	word ptr [bp-2], 0	;@2AB95
	jne	@@12	;@2AB99
	push	word ptr ds:[66A8h]	;@2AB9B
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2AB9F
	push	ax	;@2ABA4
	push	word ptr [bp+0Ah]	;@2ABA5
	nop	;@2ABA8
	push	cs	;@2ABA9
	call	L2ACE3	;@2ABAA
	push	ax	;@2ABAD
	xor	ax, ax	;@2ABAE
	jmp	@@15	;@2ABB0
@@12:	mov	bx, word ptr [bp-2]	;@2ABB3
	mov	es, word ptr ds:[7AC0h]	;@2ABB6
	mov	si, word ptr es:[bx+6]	;@2ABBA
	mov	es, word ptr ds:[662Ch]	;@2ABBE
	cmp	word ptr es:[si+13h], 0	;@2ABC2
	je	@@13	;@2ABC7
	mov	bx, word ptr es:[si+4]	;@2ABC9
	mov	es, word ptr ds:[65B6h]	;@2ABCD
	mov	bx, word ptr es:[bx+9]	;@2ABD1
	mov	es, word ptr ds:[6644h]	;@2ABD5
	cmp	word ptr es:[bx], 0	;@2ABD9
	jne	@@13	;@2ABDD
	mov	es, word ptr ds:[662Ch]	;@2ABDF
	mov	si, word ptr es:[si+13h]	;@2ABE3
@@13:	push	si	;@2ABE7
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2ABE8
	mov	di, ax	;@2ABED
	mov	es, word ptr ds:[83A2h]	;@2ABEF
	mov	ax, word ptr [bp+0Ch]	;@2ABF3
	mov	word ptr es:[di+0Eh], ax	;@2ABF6
	push	di	;@2ABFA
	push	word ptr [bp+0Ah]	;@2ABFB
	nop	;@2ABFE
	push	cs	;@2ABFF
	call	L2ACE3	;@2AC00
	push	ax	;@2AC03
	mov	es, word ptr ds:[662Ch]	;@2AC04
	mov	bx, word ptr es:[si+4]	;@2AC08
	mov	es, word ptr ds:[65B6h]	;@2AC0C
	mov	bx, word ptr es:[bx+9]	;@2AC10
	mov	es, word ptr ds:[6644h]	;@2AC14
	cmp	word ptr es:[bx], 0	;@2AC18
	je	@@14	;@2AC1C
	push	word ptr ds:[66B4h]	;@2AC1E
	push	word ptr [bp+0Ch]	;@2AC22
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@2AC25
	push	dx	;@2AC2A
	push	ax	;@2AC2B
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2AC2C
	jmp	short @@15	;@2AC31
@@14:	xor	ax, ax	;@2AC33
@@15:	push	ax	;@2AC35
	xor	ax, ax	;@2AC36
	push	ax	;@2AC38
	push	ax	;@2AC39
	push	ax	;@2AC3A
	db	9Ah, 8Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x8e	;@2AC3B
	mov	word ptr [bp-8], ax	;@2AC40
	mov	ax, 1Bh	;@2AC43
	push	ax	;@2AC46
	push	word ptr [bp+6]	;@2AC47
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2AC4A
	push	ax	;@2AC4F
	push	word ptr ds:[60E4h]	;@2AC50
	xor	ax, ax	;@2AC54
	mov	dx, 1	;@2AC56
	push	ax	;@2AC59
	push	dx	;@2AC5A
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2AC5B
	push	ax	;@2AC60
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2AC61
	mov	word ptr [bp-6], ax	;@2AC66
	mov	ax, 6Bh	;@2AC69
	push	ax	;@2AC6C
	push	word ptr [bp-6]	;@2AC6D
	push	word ptr [bp-8]	;@2AC70
	push	word ptr ds:[60E4h]	;@2AC73
	xor	ax, ax	;@2AC77
	xor	dx, dx	;@2AC79
	push	ax	;@2AC7B
	push	dx	;@2AC7C
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2AC7D
	push	ax	;@2AC82
	db	9Ah, 39h, 0, 0D8h, 2	; lcall 0x2d8, 0x39	;@2AC83
	mov	word ptr [bp-0Ah], ax	;@2AC88
	push	word ptr [bp-4]	;@2AC8B
	push	word ptr [bp-0Ah]	;@2AC8E
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2AC91
	mov	word ptr [bp-4], ax	;@2AC96
	cmp	byte ptr [bp+8], 0	;@2AC99
	je	@@16	;@2AC9D
	push	word ptr [bp+0Ah]	;@2AC9F
	nop	;@2ACA2
	push	cs	;@2ACA3
	call	L2ACE3	;@2ACA4
	jmp	short @@17	;@2ACA7
@@16:	push	word ptr ds:[60E4h]	;@2ACA9
	xor	ax, ax	;@2ACAD
	mov	dx, 1	;@2ACAF
	push	ax	;@2ACB2
	push	dx	;@2ACB3
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2ACB4
@@17:	mov	word ptr [bp-6], ax	;@2ACB9
	mov	ax, 6Bh	;@2ACBC
	push	ax	;@2ACBF
	push	word ptr [bp-6]	;@2ACC0
	push	word ptr [bp-4]	;@2ACC3
	push	word ptr ds:[60E4h]	;@2ACC6
	xor	ax, ax	;@2ACCA
	xor	dx, dx	;@2ACCC
	push	ax	;@2ACCE
	push	dx	;@2ACCF
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2ACD0
	push	ax	;@2ACD5
	db	9Ah, 39h, 0, 0D8h, 2	; lcall 0x2d8, 0x39	;@2ACD6
	pop	di	;@2ACDB
	pop	si	;@2ACDC
	mov	sp, bp	;@2ACDD
	pop	bp	;@2ACDF
	retf	8	;@2ACE0
L2ACE3:	push	bp	;@2ACE3
	mov	bp, sp	;@2ACE4
	push	si	;@2ACE6
	push	di	;@2ACE7
	mov	di, word ptr [bp+6]	;@2ACE8
	push	di	;@2ACEB
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2ACEC
	mov	si, ax	;@2ACF1
	mov	es, word ptr ds:[662Ch]	;@2ACF3
	mov	bx, word ptr es:[di+4]	;@2ACF7
	mov	es, word ptr ds:[65B6h]	;@2ACFB
	push	word ptr es:[bx+7]	;@2ACFF
	mov	es, word ptr ds:[662Ch]	;@2AD03
	mov	bx, word ptr es:[di+4]	;@2AD07
	mov	es, word ptr ds:[65B6h]	;@2AD0B
	push	word ptr es:[bx]	;@2AD0F
	mov	al, 0	;@2AD12
	push	ax	;@2AD14
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@2AD15
	mov	es, word ptr ds:[83A2h]	;@2AD1A
	mov	word ptr es:[si+8], ax	;@2AD1E
	mov	es, word ptr ds:[662Ch]	;@2AD22
	mov	bx, word ptr es:[di+4]	;@2AD26
	mov	es, word ptr ds:[65B6h]	;@2AD2A
	test	byte ptr es:[bx+2], 1	;@2AD2E
	je	@@1	;@2AD33
	mov	es, word ptr ds:[83A2h]	;@2AD35
	push	word ptr es:[si+8]	;@2AD39
	mov	al, 0	;@2AD3D
	push	ax	;@2AD3F
	mov	al, 1	;@2AD40
	push	ax	;@2AD42
	db	9Ah, 39h, 0, 40h, 2	; lcall 0x240, 0x39	;@2AD43
	mov	es, word ptr ds:[83A2h]	;@2AD48
	mov	word ptr es:[si+8], ax	;@2AD4C
@@1:	mov	es, word ptr ds:[83A2h]	;@2AD50
	mov	byte ptr es:[si+6], 1	;@2AD54
	mov	ax, si	;@2AD59
	pop	di	;@2AD5B
	pop	si	;@2AD5C
	pop	bp	;@2AD5D
	retf	2	;@2AD5E
L2AD61:	push	bp	;@2AD61
	mov	bp, sp	;@2AD62
	push	si	;@2AD64
	push	di	;@2AD65
	mov	si, word ptr [bp+6]	;@2AD66
	xor	di, di	;@2AD69
	mov	es, word ptr ds:[65B6h]	;@2AD6B
	mov	bx, word ptr es:[si+5]	;@2AD6F
	mov	es, word ptr ds:[615Ah]	;@2AD73
	cmp	word ptr es:[bx+10h], 0	;@2AD77
	ja	@@2	;@2AD7C
	mov	es, word ptr ds:[65B6h]	;@2AD7E
	mov	bx, word ptr es:[si+5]	;@2AD82
	mov	es, word ptr ds:[615Ah]	;@2AD86
	test	word ptr es:[bx+18h], 800h	;@2AD8A
	je	@@3	;@2AD90
	jmp	short @@2	;@2AD92
@@1:	push	word ptr ds:[6484h]	;@2AD94
	push	si	;@2AD98
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@2AD99
	mov	di, ax	;@2AD9E
	or	di, di	;@2ADA0
	jne	@@2	;@2ADA2
	mov	es, word ptr ds:[65B6h]	;@2ADA4
	mov	bx, word ptr es:[si+5]	;@2ADA8
	mov	es, word ptr ds:[615Ah]	;@2ADAC
	mov	bx, word ptr es:[bx+0Ch]	;@2ADB0
	mov	es, word ptr ds:[6624h]	;@2ADB4
	mov	si, word ptr es:[bx+2]	;@2ADB8
@@2:	or	di, di	;@2ADBC
	je	@@1	;@2ADBE
@@3:	mov	ax, di	;@2ADC0
	pop	di	;@2ADC2
	pop	si	;@2ADC3
	pop	bp	;@2ADC4
	retf	2	;@2ADC5
	push	bp	;@2ADC8
	mov	bp, sp	;@2ADC9
	push	si	;@2ADCB
	xor	ax, ax	;@2ADCC
	push	ax	;@2ADCE
	db	9Ah, 3Eh, 0, 28h, 3	; lcall 0x328, 0x3e	;@2ADCF
	mov	si, ax	;@2ADD4
	push	word ptr ds:[7AC0h]	;@2ADD6
	push	si	;@2ADDA
	push	word ptr ds:[7AC0h]	;@2ADDB
	push	word ptr [bp+0Ch]	;@2ADDF
	mov	cx, 0Ch	;@2ADE2
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2ADE5
	mov	es, word ptr ds:[7AC0h]	;@2ADEA
	mov	ax, word ptr [bp+8]	;@2ADEE
	mov	word ptr es:[si], ax	;@2ADF1
	mov	al, byte ptr es:[si+4]	;@2ADF4
	and	al, 0E3h	;@2ADF8
	mov	dl, byte ptr [bp+6]	;@2ADFA
	and	dl, 7	;@2ADFD
	shl	dl, 1	;@2AE00
	shl	dl, 1	;@2AE02
	or	al, dl	;@2AE04
	mov	byte ptr es:[si+4], al	;@2AE06
	mov	ax, word ptr [bp+0Ah]	;@2AE0A
	mov	word ptr es:[si+6], ax	;@2AE0D
	mov	ax, si	;@2AE11
	pop	si	;@2AE13
	pop	bp	;@2AE14
	retf	8	;@2AE15
L2AE18:	push	bp	;@2AE18
	mov	bp, sp	;@2AE19
	dec	sp	;@2AE1B
	dec	sp	;@2AE1C
	push	si	;@2AE1D
	push	di	;@2AE1E
	mov	si, word ptr [bp+0Ah]	;@2AE1F
	mov	ax, 2Fh	;@2AE22
	push	ax	;@2AE25
	push	word ptr [bp+8]	;@2AE26
	mov	bx, si	;@2AE29
	shl	bx, 1	;@2AE2B
	push	word ptr [bx+639Eh]	;@2AE2D
	cmp	si, 5	;@2AE31
	jne	@@1	;@2AE34
	mov	ax, 3	;@2AE36
	jmp	short @@3	;@2AE39
@@1:	cmp	si, 6	;@2AE3B
	jne	@@2	;@2AE3E
	mov	ax, 4	;@2AE40
	jmp	short @@3	;@2AE43
@@2:	mov	ax, 1	;@2AE45
@@3:	push	ax	;@2AE48
	db	9Ah, 7Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x7a	;@2AE49
	push	ax	;@2AE4E
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2AE4F
	mov	word ptr [bp-2], ax	;@2AE54
	push	word ptr [bp-2]	;@2AE57
	xor	ax, ax	;@2AE5A
	push	ax	;@2AE5C
	push	ax	;@2AE5D
	push	ax	;@2AE5E
	push	ax	;@2AE5F
	push	ax	;@2AE60
	db	9Ah, 8Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x8e	;@2AE61
	mov	di, ax	;@2AE66
	mov	es, word ptr ds:[83A2h]	;@2AE68
	mov	ax, word ptr [bp+6]	;@2AE6C
	mov	word ptr es:[di+0Ch], ax	;@2AE6F
	mov	ax, di	;@2AE73
	pop	di	;@2AE75
	pop	si	;@2AE76
	mov	sp, bp	;@2AE77
	pop	bp	;@2AE79
	retf	6	;@2AE7A
L2AE7D:	push	bp	;@2AE7D
	mov	bp, sp	;@2AE7E
	push	si	;@2AE80
	push	di	;@2AE81
	mov	di, word ptr [bp+8]	;@2AE82
	mov	si, word ptr [bp+6]	;@2AE85
	mov	es, word ptr ds:[65B6h]	;@2AE88
	mov	bx, word ptr es:[di+5]	;@2AE8C
	mov	es, word ptr ds:[615Ah]	;@2AE90
	test	word ptr es:[bx+18h], 4	;@2AE94
	je	@@1	;@2AE9A
	push	word ptr ds:[60E4h]	;@2AE9C
	xor	ax, ax	;@2AEA0
	xor	dx, dx	;@2AEA2
	push	ax	;@2AEA4
	push	dx	;@2AEA5
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2AEA6
	push	ax	;@2AEAB
	push	si	;@2AEAC
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@2AEAD
	mov	si, ax	;@2AEB2
@@1:	mov	ax, 5	;@2AEB4
	push	ax	;@2AEB7
	push	word ptr [bp+0Ah]	;@2AEB8
	push	si	;@2AEBB
	push	cs	;@2AEBC
	call	L2AE18	;@2AEBD
	pop	di	;@2AEC0
	pop	si	;@2AEC1
	pop	bp	;@2AEC2
	retf	6	;@2AEC3
L2AEC6:	push	bp	;@2AEC6
	mov	bp, sp	;@2AEC7
	dec	sp	;@2AEC9
	dec	sp	;@2AECA
	push	si	;@2AECB
	push	di	;@2AECC
	mov	si, word ptr [bp+8]	;@2AECD
	mov	di, word ptr [bp+6]	;@2AED0
	mov	es, word ptr ds:[65B6h]	;@2AED3
	mov	bx, word ptr es:[si+5]	;@2AED7
	mov	es, word ptr ds:[615Ah]	;@2AEDB
	test	word ptr es:[bx+18h], 4	;@2AEDF
	je	@@1	;@2AEE5
	push	word ptr ds:[60E4h]	;@2AEE7
	xor	ax, ax	;@2AEEB
	mov	dx, 1	;@2AEED
	push	ax	;@2AEF0
	push	dx	;@2AEF1
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2AEF2
	push	ax	;@2AEF7
	push	di	;@2AEF8
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@2AEF9
	mov	di, ax	;@2AEFE
@@1:	mov	ax, 5	;@2AF00
	push	ax	;@2AF03
	push	word ptr [bp+0Ah]	;@2AF04
	push	di	;@2AF07
	push	cs	;@2AF08
	call	L2AE18	;@2AF09
	mov	word ptr [bp-2], ax	;@2AF0C
	mov	bx, word ptr [bp-2]	;@2AF0F
	mov	es, word ptr ds:[83A2h]	;@2AF12
	mov	bx, word ptr es:[bx+0Ah]	;@2AF16
	mov	bx, word ptr es:[bx+0Ch]	;@2AF1A
	mov	word ptr es:[bx+0Ch], si	;@2AF1E
	pop	di	;@2AF22
	pop	si	;@2AF23
	mov	sp, bp	;@2AF24
	pop	bp	;@2AF26
	retf	6	;@2AF27
	push	bp	;@2AF2A
	mov	bp, sp	;@2AF2B
	dec	sp	;@2AF2D
	dec	sp	;@2AF2E
	push	si	;@2AF2F
	push	di	;@2AF30
	mov	di, word ptr [bp+0Ah]	;@2AF31
	cmp	byte ptr [bp+8], 0	;@2AF34
	jne	@@2	;@2AF38
	mov	es, word ptr ds:[65B6h]	;@2AF3A
	mov	bx, word ptr [bp+0Ch]	;@2AF3E
	mov	bx, word ptr es:[bx]	;@2AF41
	test	byte ptr [bx+9EAh], 40h	;@2AF44
	je	@@5	;@2AF49
	mov	bx, word ptr [bp+0Ch]	;@2AF4B
	test	byte ptr es:[bx+2], 4	;@2AF4E
	je	@@5	;@2AF53
@@2:	cmp	byte ptr [bp+6], 0	;@2AF55
	je	@@4	;@2AF59
	push	word ptr [bp+0Eh]	;@2AF5B
	push	word ptr [bp+0Ch]	;@2AF5E
	push	di	;@2AF61
	push	cs	;@2AF62
	call	L2AEC6	;@2AF63
@@3:	mov	word ptr [bp-2], ax	;@2AF66
	jmp	@@9	;@2AF69
@@4:	push	word ptr [bp+0Eh]	;@2AF6C
	push	word ptr [bp+0Ch]	;@2AF6F
	push	di	;@2AF72
	push	cs	;@2AF73
	call	L2AE7D	;@2AF74
	mov	word ptr [bp-2], ax	;@2AF77
	jmp	short @@9	;@2AF7A
@@5:	or	di, di	;@2AF7C
	jne	@@6	;@2AF7E
	mov	ax, 87h	;@2AF80
	push	ax	;@2AF83
	push	word ptr [bp+0Eh]	;@2AF84
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@2AF87
	jmp	@@3	;@2AF8C
@@6:	mov	ax, 5	;@2AF8E
	push	ax	;@2AF91
	push	word ptr [bp+0Eh]	;@2AF92
	mov	es, word ptr ds:[83A2h]	;@2AF95
	push	word ptr es:[di+0Ch]	;@2AF99
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2AF9D
	mov	word ptr [bp-2], ax	;@2AFA2
	mov	es, word ptr ds:[83A2h]	;@2AFA5
	mov	si, word ptr es:[di+0Ah]	;@2AFA9
	push	di	;@2AFAD
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@2AFAE
	or	si, si	;@2AFB3
	je	@@8	;@2AFB5
	mov	ax, 87h	;@2AFB7
	push	ax	;@2AFBA
	xor	ax, ax	;@2AFBB
	xor	dx, dx	;@2AFBD
	push	ax	;@2AFBF
	push	dx	;@2AFC0
	push	ax	;@2AFC1
	push	dx	;@2AFC2
	mov	es, word ptr ds:[83A2h]	;@2AFC3
	mov	bx, word ptr es:[si+0Ch]	;@2AFC7
	push	word ptr es:[bx+16h]	;@2AFCB
	push	ax	;@2AFCF
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@2AFD0
	jmp	short @@8	;@2AFD5
@@7:	mov	es, word ptr ds:[83A2h]	;@2AFD7
	push	word ptr es:[si+0Ch]	;@2AFDB
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@2AFDF
	mov	di, si	;@2AFE4
	mov	es, word ptr ds:[83A2h]	;@2AFE6
	mov	si, word ptr es:[si+0Ah]	;@2AFEA
	push	di	;@2AFEE
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@2AFEF
@@8:	or	si, si	;@2AFF4
	jne	@@7	;@2AFF6
@@9:	mov	ax, word ptr [bp-2]	;@2AFF8
	pop	di	;@2AFFB
	pop	si	;@2AFFC
	mov	sp, bp	;@2AFFD
	pop	bp	;@2AFFF
	retf	0Ah	;@2B000
COUNT_BASE_PATHS:	inc	bp	;@2B003
	push	bp	;@2B004
	mov	bp, sp	;@2B005
	sub	sp, 4	;@2B007
	push	si	;@2B00A
	push	di	;@2B00B
	mov	di, word ptr [bp+0Eh]	;@2B00C
	mov	bx, word ptr [bp+0Ch]	;@2B00F
	mov	es, word ptr ds:[65B6h]	;@2B012
	mov	bx, word ptr es:[bx+5]	;@2B016
	mov	es, word ptr ds:[615Ah]	;@2B01A
	mov	si, word ptr es:[bx+0Ch]	;@2B01E
	les	bx, dword ptr [bp+4]	;@2B022
	mov	word ptr es:[bx], 0	;@2B025
	les	bx, dword ptr [bp+8]	;@2B02A
	mov	byte ptr es:[bx], 0	;@2B02D
	jmp	@@9	;@2B031
@@1:	mov	es, word ptr ds:[6624h]	;@2B034
	mov	bx, word ptr es:[si+2]	;@2B038
	mov	es, word ptr ds:[65B6h]	;@2B03C
	mov	ax, word ptr es:[bx+5]	;@2B040
	cmp	ax, word ptr es:[di+5]	;@2B044
	jne	@@2	;@2B048
	mov	word ptr [bp-2], 1	;@2B04A
	mov	es, word ptr ds:[6624h]	;@2B04F
	mov	al, byte ptr es:[si+7]	;@2B053
	jmp	short @@5	;@2B057
@@2:	push	di	;@2B059
	mov	es, word ptr ds:[6624h]	;@2B05A
	push	word ptr es:[si+2]	;@2B05E
	push	ss	;@2B062
	lea	ax, [bp-3]	;@2B063
	push	ax	;@2B066
	push	ss	;@2B067
	lea	ax, [bp-2]	;@2B068
	push	ax	;@2B06B
	call	COUNT_BASE_PATHS	;@2B06C
	cmp	word ptr [bp-2], 0	;@2B06F
	jbe	@@6	;@2B073
	cmp	byte ptr [bp-3], 0	;@2B075
	jne	@@3	;@2B079
	mov	es, word ptr ds:[6624h]	;@2B07B
	cmp	byte ptr es:[si+7], 0	;@2B07F
	je	@@4	;@2B084
@@3:	mov	ax, 1	;@2B086
	jmp	short @@5	;@2B089
@@4:	xor	ax, ax	;@2B08B
@@5:	mov	byte ptr [bp-3], al	;@2B08D
@@6:	les	bx, dword ptr [bp+4]	;@2B090
	cmp	word ptr es:[bx], 1	;@2B093
	jne	@@7	;@2B097
	cmp	word ptr [bp-2], 1	;@2B099
	jne	@@7	;@2B09D
	les	bx, dword ptr [bp+8]	;@2B09F
	cmp	byte ptr es:[bx], 0	;@2B0A2
	je	@@7	;@2B0A6
	cmp	byte ptr [bp-3], 0	;@2B0A8
	jne	@@8	;@2B0AC
@@7:	les	bx, dword ptr [bp+4]	;@2B0AE
	mov	ax, word ptr [bp-2]	;@2B0B1
	add	word ptr es:[bx], ax	;@2B0B4
	cmp	word ptr [bp-2], 0	;@2B0B7
	jbe	@@8	;@2B0BB
	les	bx, dword ptr [bp+8]	;@2B0BD
	mov	al, byte ptr [bp-3]	;@2B0C0
	mov	byte ptr es:[bx], al	;@2B0C3
@@8:	mov	es, word ptr ds:[6624h]	;@2B0C6
	mov	si, word ptr es:[si]	;@2B0CA
@@9:	or	si, si	;@2B0CD
	je	@@10	;@2B0CF
	jmp	@@1	;@2B0D1
@@10:	pop	di	;@2B0D4
	pop	si	;@2B0D5
	mov	sp, bp	;@2B0D6
	pop	bp	;@2B0D8
	dec	bp	;@2B0D9
	ret	0Ch	;@2B0DA
	push	bp	;@2B0DD
	mov	bp, sp	;@2B0DE
	sub	sp, 6	;@2B0E0
	push	si	;@2B0E3
	push	di	;@2B0E4
	mov	si, word ptr [bp+0Ah]	;@2B0E5
	mov	di, word ptr [bp+8]	;@2B0E8
	mov	es, word ptr ds:[65B6h]	;@2B0EB
	mov	bx, word ptr es:[di]	;@2B0EF
	mov	al, byte ptr [bx+9EAh]	;@2B0F2
	mov	ah, 0	;@2B0F6
	test	ax, 40h	;@2B0F8
	je	@@11	;@2B0FB
	mov	bx, word ptr es:[si]	;@2B0FD
	mov	al, byte ptr [bx+9EAh]	;@2B100
	mov	ah, 0	;@2B104
	test	ax, 40h	;@2B106
	jne	@@12	;@2B109
@@11:	mov	al, 0	;@2B10B
	jmp	@@23	;@2B10D
@@12:	mov	es, word ptr ds:[65B6h]	;@2B110
	mov	ax, word ptr es:[di+5]	;@2B114
	cmp	ax, word ptr es:[si+5]	;@2B118
	jne	@@13	;@2B11C
	jmp	short @@15	;@2B11E
@@13:	push	si	;@2B120
	push	di	;@2B121
	push	ss	;@2B122
	lea	ax, [bp-3]	;@2B123
	push	ax	;@2B126
	push	ss	;@2B127
	lea	ax, [bp-2]	;@2B128
	push	ax	;@2B12B
	call	COUNT_BASE_PATHS	;@2B12C
	cmp	byte ptr [bp+6], 0	;@2B12F
	je	@@21	;@2B133
	cmp	word ptr [bp-2], 1	;@2B135
	je	@@14	;@2B139
	jmp	@@11	;@2B13B
@@14:	xor	ax, ax	;@2B13D
	push	ax	;@2B13F
	push	ax	;@2B140
	push	si	;@2B141
	push	di	;@2B142
	db	9Ah, 3Eh, 0, 40h, 5	; lcall 0x540, 0x3e	;@2B143
	mov	word ptr [bp-6], ax	;@2B148
	mov	es, word ptr ds:[65B6h]	;@2B14B
	mov	bx, word ptr es:[si+5]	;@2B14F
	mov	es, word ptr ds:[615Ah]	;@2B153
	push	word ptr es:[bx+6]	;@2B157
	db	9Ah, 20h, 0, 40h, 5	; lcall 0x540, 0x20	;@2B15B
	or	al, al	;@2B160
	jne	@@15	;@2B162
	cmp	word ptr [bp-6], 0	;@2B164
	jne	@@16	;@2B168
@@15:	mov	al, 1	;@2B16A
	jmp	short @@23	;@2B16C
@@16:	mov	bx, word ptr ds:[6654h]	;@2B16E
	mov	es, word ptr ds:[65B6h]	;@2B172
	mov	ax, word ptr es:[bx+5]	;@2B176
	cmp	ax, word ptr es:[di+5]	;@2B17A
	je	@@17	;@2B17E
	mov	ax, word ptr es:[bx+5]	;@2B180
	cmp	ax, word ptr es:[si+5]	;@2B184
	je	@@17	;@2B188
	mov	bx, word ptr es:[di+5]	;@2B18A
	mov	es, word ptr ds:[615Ah]	;@2B18E
	push	word ptr es:[bx+6]	;@2B192
	db	9Ah, 20h, 0, 40h, 5	; lcall 0x540, 0x20	;@2B196
	or	al, al	;@2B19B
	je	@@20	;@2B19D
@@17:	cmp	word ptr [bp-6], 3	;@2B19F
	je	@@19	;@2B1A3
@@18:	mov	ax, 1	;@2B1A5
	jmp	short @@23	;@2B1A8
@@19:	jmp	short @@22	;@2B1AA
	db	0EBh, 0Dh	;@2B1AC
@@20:	jmp	@@11	;@2B1AE
@@21:	cmp	word ptr [bp-2], 0	;@2B1B1
	jbe	@@22	;@2B1B5
	jmp	@@18	;@2B1B7
@@22:	xor	ax, ax	;@2B1B9
@@23:	pop	di	;@2B1BB
	pop	si	;@2B1BC
	mov	sp, bp	;@2B1BD
	pop	bp	;@2B1BF
	retf	6	;@2B1C0
	push	bp	;@2B1C3
	mov	bp, sp	;@2B1C4
	sub	sp, 4	;@2B1C6
	push	si	;@2B1C9
	push	di	;@2B1CA
	mov	si, word ptr [bp+8]	;@2B1CB
	mov	di, word ptr [bp+6]	;@2B1CE
	mov	es, word ptr ds:[65B6h]	;@2B1D1
	mov	bx, word ptr es:[di]	;@2B1D5
	mov	al, byte ptr [bx+9EAh]	;@2B1D8
	mov	ah, 0	;@2B1DC
	test	ax, 40h	;@2B1DE
	je	@@24	;@2B1E1
	mov	bx, word ptr es:[si]	;@2B1E3
	mov	al, byte ptr [bx+9EAh]	;@2B1E6
	mov	ah, 0	;@2B1EA
	test	ax, 40h	;@2B1EC
	jne	@@25	;@2B1EF
@@24:	mov	al, 0	;@2B1F1
	jmp	short @@28	;@2B1F3
@@25:	mov	es, word ptr ds:[65B6h]	;@2B1F5
	mov	ax, word ptr es:[di+5]	;@2B1F9
	cmp	ax, word ptr es:[si+5]	;@2B1FD
	jne	@@26	;@2B201
	mov	al, 1	;@2B203
	jmp	short @@28	;@2B205
@@26:	push	si	;@2B207
	push	di	;@2B208
	push	ss	;@2B209
	lea	ax, [bp-3]	;@2B20A
	push	ax	;@2B20D
	push	ss	;@2B20E
	lea	ax, [bp-2]	;@2B20F
	push	ax	;@2B212
	call	COUNT_BASE_PATHS	;@2B213
	cmp	word ptr [bp-2], 1	;@2B216
	jne	@@27	;@2B21A
	mov	al, byte ptr [bp-3]	;@2B21C
	mov	ah, 0	;@2B21F
	or	ax, ax	;@2B221
	jne	@@27	;@2B223
	mov	ax, 1	;@2B225
	jmp	short @@28	;@2B228
@@27:	xor	ax, ax	;@2B22A
@@28:	pop	di	;@2B22C
	pop	si	;@2B22D
	mov	sp, bp	;@2B22E
	pop	bp	;@2B230
	retf	4	;@2B231
	push	bp	;@2B234
	mov	bp, sp	;@2B235
	sub	sp, 4	;@2B237
	push	si	;@2B23A
	push	di	;@2B23B
	mov	si, word ptr [bp+8]	;@2B23C
	mov	di, word ptr [bp+6]	;@2B23F
	mov	es, word ptr ds:[65B6h]	;@2B242
	mov	bx, word ptr es:[di]	;@2B246
	mov	al, byte ptr [bx+9EAh]	;@2B249
	mov	ah, 0	;@2B24D
	test	ax, 40h	;@2B24F
	je	@@29	;@2B252
	mov	bx, word ptr es:[si]	;@2B254
	mov	al, byte ptr [bx+9EAh]	;@2B257
	mov	ah, 0	;@2B25B
	test	ax, 40h	;@2B25D
	jne	@@30	;@2B260
@@29:	mov	al, 0	;@2B262
	jmp	short @@33	;@2B264
@@30:	mov	es, word ptr ds:[65B6h]	;@2B266
	mov	ax, word ptr es:[di+5]	;@2B26A
	cmp	ax, word ptr es:[si+5]	;@2B26E
	jne	@@31	;@2B272
	mov	al, 1	;@2B274
	jmp	short @@33	;@2B276
@@31:	push	si	;@2B278
	push	di	;@2B279
	push	ss	;@2B27A
	lea	ax, [bp-3]	;@2B27B
	push	ax	;@2B27E
	push	ss	;@2B27F
	lea	ax, [bp-2]	;@2B280
	push	ax	;@2B283
	call	COUNT_BASE_PATHS	;@2B284
	cmp	word ptr [bp-2], 1	;@2B287
	jne	@@32	;@2B28B
	mov	ax, 1	;@2B28D
	jmp	short @@33	;@2B290
@@32:	xor	ax, ax	;@2B292
@@33:	pop	di	;@2B294
	pop	si	;@2B295
	mov	sp, bp	;@2B296
	pop	bp	;@2B298
	retf	4	;@2B299
L2B29C:	push	bp	;@2B29C
	mov	bp, sp	;@2B29D
	dec	sp	;@2B29F
	dec	sp	;@2B2A0
	push	si	;@2B2A1
	push	di	;@2B2A2
	push	word ptr ds:[63A8h]	;@2B2A3
	push	word ptr [bp+8]	;@2B2A7
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@2B2AA
	mov	word ptr [bp-2], ax	;@2B2AF
	cmp	word ptr [bp-2], 0	;@2B2B2
	jne	@@1	;@2B2B6
	jmp	short @@7	;@2B2B8
@@1:	mov	bx, word ptr [bp-2]	;@2B2BA
	mov	es, word ptr ds:[7AC0h]	;@2B2BD
	mov	di, word ptr es:[bx+6]	;@2B2C1
	jmp	short @@6	;@2B2C5
@@2:	mov	es, word ptr ds:[662Ch]	;@2B2C7
	mov	bx, word ptr es:[di+4]	;@2B2CB
	mov	es, word ptr ds:[65B6h]	;@2B2CF
	mov	si, word ptr es:[bx+9]	;@2B2D3
	mov	bx, word ptr [bp+8]	;@2B2D7
	mov	bx, word ptr es:[bx+5]	;@2B2DA
	mov	es, word ptr ds:[615Ah]	;@2B2DE
	test	word ptr es:[bx+18h], 4	;@2B2E2
	je	@@3	;@2B2E8
	mov	es, word ptr ds:[6644h]	;@2B2EA
	mov	si, word ptr es:[si]	;@2B2EE
@@3:	mov	es, word ptr ds:[6644h]	;@2B2F1
	cmp	word ptr es:[si], 0	;@2B2F5
	je	@@4	;@2B2F9
	mov	bx, word ptr es:[si]	;@2B2FB
	cmp	word ptr es:[bx+8], 0	;@2B2FE
	je	@@5	;@2B303
	mov	al, byte ptr [bp+6]	;@2B305
	mov	ah, 0	;@2B308
	or	ax, ax	;@2B30A
	jne	@@5	;@2B30C
@@4:	mov	ax, di	;@2B30E
	jmp	short @@8	;@2B310
@@5:	mov	es, word ptr ds:[662Ch]	;@2B312
	mov	di, word ptr es:[di+13h]	;@2B316
@@6:	or	di, di	;@2B31A
	jne	@@2	;@2B31C
@@7:	xor	ax, ax	;@2B31E
@@8:	pop	di	;@2B320
	pop	si	;@2B321
	mov	sp, bp	;@2B322
	pop	bp	;@2B324
	retf	4	;@2B325
FIND_COPY_MEMBER:	push	bp	;@2B328
	mov	bp, sp	;@2B329
	sub	sp, 4	;@2B32B
	push	si	;@2B32E
	push	di	;@2B32F
	push	word ptr [bp+8]	;@2B330
	xor	ax, ax	;@2B333
	push	ax	;@2B335
	mov	al, 1	;@2B336
	push	ax	;@2B338
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@2B339
	mov	word ptr [bp-4], ax	;@2B33E
	mov	bx, word ptr [bp+0Ah]	;@2B341
	shl	bx, 1	;@2B344
	push	word ptr [bx+639Eh]	;@2B346
	push	word ptr [bp+8]	;@2B34A
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@2B34D
	mov	word ptr [bp-2], ax	;@2B352
	cmp	word ptr [bp-2], 0	;@2B355
	jne	@@1	;@2B359
	jmp	@@7	;@2B35B
@@1:	mov	bx, word ptr [bp-2]	;@2B35E
	mov	es, word ptr ds:[7AC0h]	;@2B361
	mov	di, word ptr es:[bx+6]	;@2B365
	jmp	short @@6	;@2B369
@@2:	mov	es, word ptr ds:[662Ch]	;@2B36B
	mov	bx, word ptr es:[di+4]	;@2B36F
	mov	es, word ptr ds:[65B6h]	;@2B373
	mov	si, word ptr es:[bx+9]	;@2B377
	cmp	word ptr [bp+0Ah], 5	;@2B37B
	jne	@@3	;@2B37F
	mov	bx, word ptr [bp+8]	;@2B381
	mov	bx, word ptr es:[bx+5]	;@2B384
	mov	es, word ptr ds:[615Ah]	;@2B388
	test	word ptr es:[bx+18h], 4	;@2B38C
	je	@@3	;@2B392
	mov	es, word ptr ds:[6644h]	;@2B394
	mov	si, word ptr es:[si]	;@2B398
@@3:	mov	es, word ptr ds:[6644h]	;@2B39B
	mov	si, word ptr es:[si]	;@2B39F
	or	si, si	;@2B3A2
	je	@@5	;@2B3A4
	mov	es, word ptr ds:[6644h]	;@2B3A6
	push	word ptr es:[si+2]	;@2B3AA
	push	word ptr [bp-4]	;@2B3AE
	mov	ax, 2	;@2B3B1
	push	ax	;@2B3B4
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@2B3B5
	mov	ah, 0	;@2B3BA
	or	ax, ax	;@2B3BC
	je	@@5	;@2B3BE
	mov	es, word ptr ds:[6644h]	;@2B3C0
	mov	si, word ptr es:[si]	;@2B3C4
	or	si, si	;@2B3C7
	je	@@4	;@2B3C9
	cmp	word ptr es:[si+8], 0	;@2B3CB
	je	@@5	;@2B3D0
	mov	al, byte ptr [bp+6]	;@2B3D2
	mov	ah, 0	;@2B3D5
	or	ax, ax	;@2B3D7
	jne	@@5	;@2B3D9
@@4:	mov	ax, di	;@2B3DB
	jmp	short @@8	;@2B3DD
@@5:	mov	es, word ptr ds:[662Ch]	;@2B3DF
	mov	di, word ptr es:[di+13h]	;@2B3E3
@@6:	or	di, di	;@2B3E7
	jne	@@2	;@2B3E9
@@7:	xor	ax, ax	;@2B3EB
@@8:	pop	di	;@2B3ED
	pop	si	;@2B3EE
	mov	sp, bp	;@2B3EF
	pop	bp	;@2B3F1
	retf	6	;@2B3F2
	push	bp	;@2B3F5
	mov	bp, sp	;@2B3F6
	mov	ax, 5	;@2B3F8
	push	ax	;@2B3FB
	push	word ptr [bp+8]	;@2B3FC
	mov	al, byte ptr [bp+6]	;@2B3FF
	push	ax	;@2B402
	push	cs	;@2B403
	call	FIND_COPY_MEMBER	;@2B404
	pop	bp	;@2B407
	retf	4	;@2B408
	push	bp	;@2B40B
	mov	bp, sp	;@2B40C
	mov	ax, 0Bh	;@2B40E
	push	ax	;@2B411
	push	word ptr [bp+8]	;@2B412
	mov	al, byte ptr [bp+6]	;@2B415
	push	ax	;@2B418
	push	cs	;@2B419
	call	FIND_COPY_MEMBER	;@2B41A
	pop	bp	;@2B41D
	retf	4	;@2B41E
	push	bp	;@2B421
	mov	bp, sp	;@2B422
	dec	sp	;@2B424
	dec	sp	;@2B425
	push	si	;@2B426
	push	di	;@2B427
	mov	di, word ptr [bp+6]	;@2B428
	mov	byte ptr [bp-1], 0	;@2B42B
	jmp	short @@10	;@2B42F
@@9:	mov	byte ptr [bp-1], 1	;@2B431
	mov	es, word ptr ds:[65B6h]	;@2B435
	mov	di, word ptr es:[di+7]	;@2B439
@@10:	mov	es, word ptr ds:[65B6h]	;@2B43D
	cmp	word ptr es:[di], 11h	;@2B441
	je	@@9	;@2B445
	push	word ptr [bp+8]	;@2B447
	push	di	;@2B44A
	mov	al, byte ptr [bp-1]	;@2B44B
	push	ax	;@2B44E
	push	cs	;@2B44F
	call	FIND_COPY_MEMBER	;@2B450
	mov	es, word ptr ds:[662Ch]	;@2B453
	mov	bx, ax	;@2B457
	mov	bx, word ptr es:[bx+4]	;@2B459
	mov	es, word ptr ds:[65B6h]	;@2B45D
	mov	si, word ptr es:[bx+9]	;@2B461
	mov	es, word ptr ds:[6644h]	;@2B465
	mov	si, word ptr es:[si]	;@2B469
	cmp	word ptr [bp+8], 5	;@2B46C
	jne	@@11	;@2B470
	mov	es, word ptr ds:[65B6h]	;@2B472
	mov	bx, word ptr es:[di+5]	;@2B476
	mov	es, word ptr ds:[615Ah]	;@2B47A
	test	word ptr es:[bx+18h], 4	;@2B47E
	je	@@11	;@2B484
	mov	es, word ptr ds:[6644h]	;@2B486
	mov	si, word ptr es:[si]	;@2B48A
@@11:	mov	es, word ptr ds:[6644h]	;@2B48D
	mov	bx, word ptr es:[si+2]	;@2B491
	mov	es, word ptr ds:[65B6h]	;@2B495
	mov	bx, word ptr es:[bx+7]	;@2B499
	mov	al, byte ptr es:[bx+2]	;@2B49D
	mov	ah, 0	;@2B4A1
	pop	di	;@2B4A3
	pop	si	;@2B4A4
	mov	sp, bp	;@2B4A5
	pop	bp	;@2B4A7
	retf	4	;@2B4A8
@@12:	push	bp	;@2B4AB
	mov	bp, sp	;@2B4AC
	dec	sp	;@2B4AE
	dec	sp	;@2B4AF
	push	si	;@2B4B0
	push	di	;@2B4B1
	mov	di, word ptr [bp+0Ah]	;@2B4B2
	db	9Ah, 0DEh, 0, 28h, 3	; lcall 0x328, 0xde	;@2B4B5
	mov	si, ax	;@2B4BA
	mov	es, word ptr ds:[6644h]	;@2B4BC
	mov	word ptr es:[si], 0	;@2B4C0
	cmp	word ptr [bp+8], 0	;@2B4C5
	je	@@15	;@2B4C9
	push	di	;@2B4CB
	test	word ptr [bp+8], 2	;@2B4CC
	je	@@13	;@2B4D1
	mov	ax, 1	;@2B4D3
	jmp	short @@14	;@2B4D6
@@13:	xor	ax, ax	;@2B4D8
@@14:	push	ax	;@2B4DA
	mov	al, byte ptr [bp+8]	;@2B4DB
	and	al, 1	;@2B4DE
	push	ax	;@2B4E0
	db	9Ah, 39h, 0, 40h, 2	; lcall 0x240, 0x39	;@2B4E1
	mov	word ptr [bp-2], ax	;@2B4E6
	push	word ptr [bp-2]	;@2B4E9
	mov	es, word ptr ds:[65B6h]	;@2B4EC
	mov	bx, word ptr es:[di+5]	;@2B4F0
	mov	es, word ptr ds:[615Ah]	;@2B4F4
	mov	bx, word ptr es:[bx+14h]	;@2B4F8
	mov	es, word ptr ds:[65B6h]	;@2B4FC
	push	word ptr es:[bx]	;@2B500
	mov	al, 1	;@2B503
	push	ax	;@2B505
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@2B506
	mov	word ptr [bp-2], ax	;@2B50B
	mov	es, word ptr ds:[65B6h]	;@2B50E
	mov	bx, word ptr es:[di+5]	;@2B512
	mov	es, word ptr ds:[615Ah]	;@2B516
	mov	bx, word ptr es:[bx+14h]	;@2B51A
	mov	es, word ptr ds:[65B6h]	;@2B51E
	mov	al, byte ptr es:[bx+2]	;@2B522
	and	al, 3	;@2B526
	mov	bx, word ptr [bp-2]	;@2B528
	or	byte ptr es:[bx+2], al	;@2B52B
	mov	es, word ptr ds:[6644h]	;@2B52F
	mov	ax, word ptr [bp-2]	;@2B533
	mov	word ptr es:[si+2], ax	;@2B536
	jmp	short @@16	;@2B53A
@@15:	mov	es, word ptr ds:[65B6h]	;@2B53C
	mov	bx, word ptr es:[di+5]	;@2B540
	mov	es, word ptr ds:[615Ah]	;@2B544
	mov	ax, word ptr es:[bx+14h]	;@2B548
	mov	es, word ptr ds:[6644h]	;@2B54C
	mov	word ptr es:[si+2], ax	;@2B550
@@16:	mov	bx, word ptr [bp+6]	;@2B554
	shl	bx, 1	;@2B557
	mov	ax, word ptr [bx+639Eh]	;@2B559
	mov	es, word ptr ds:[6644h]	;@2B55D
	mov	word ptr es:[si+4], ax	;@2B561
	mov	byte ptr es:[si+6], 0	;@2B565
	mov	word ptr es:[si+8], 0	;@2B56A
	mov	ax, si	;@2B570
	pop	di	;@2B572
	pop	si	;@2B573
	mov	sp, bp	;@2B574
	pop	bp	;@2B576
	retf	6	;@2B577
	push	bp	;@2B57A
	mov	bp, sp	;@2B57B
	push	si	;@2B57D
	push	di	;@2B57E
	mov	si, word ptr [bp+6]	;@2B57F
	push	word ptr [bp+8]	;@2B582
	mov	es, word ptr ds:[65B6h]	;@2B585
	mov	al, byte ptr es:[si+2]	;@2B589
	mov	ah, 0	;@2B58D
	and	ax, 3	;@2B58F
	push	ax	;@2B592
	mov	ax, 72h	;@2B593
	push	ax	;@2B596
	push	cs	;@2B597
	call	@@12	;@2B598
	mov	di, ax	;@2B59B
	mov	es, word ptr ds:[65B6h]	;@2B59D
	mov	ax, word ptr es:[si+9]	;@2B5A1
	mov	es, word ptr ds:[6644h]	;@2B5A5
	mov	word ptr es:[di], ax	;@2B5A9
	mov	byte ptr es:[di+7], 1	;@2B5AC
	mov	es, word ptr ds:[65B6h]	;@2B5B1
	mov	word ptr es:[si+9], di	;@2B5B5
	mov	ax, word ptr [bp+8]	;@2B5B9
	mov	word ptr es:[si+3], ax	;@2B5BC
	pop	di	;@2B5C0
	pop	si	;@2B5C1
	pop	bp	;@2B5C2
	retf	4	;@2B5C3
	push	bp	;@2B5C6
	mov	bp, sp	;@2B5C7
	dec	sp	;@2B5C9
	dec	sp	;@2B5CA
	push	si	;@2B5CB
	push	di	;@2B5CC
	mov	si, word ptr [bp+8]	;@2B5CD
	mov	di, word ptr [bp+6]	;@2B5D0
	mov	es, word ptr ds:[65B6h]	;@2B5D3
	cmp	word ptr es:[si], 11h	;@2B5D7
	jne	@@17	;@2B5DB
	push	word ptr es:[si+7]	;@2B5DD
	xor	ax, ax	;@2B5E1
	push	ax	;@2B5E3
	mov	al, 0	;@2B5E4
	push	ax	;@2B5E6
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@2B5E7
	mov	si, ax	;@2B5EC
@@17:	push	si	;@2B5EE
	push	di	;@2B5EF
	xor	ax, ax	;@2B5F0
	push	ax	;@2B5F2
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@2B5F3
	mov	byte ptr [bp-1], al	;@2B5F8
	mov	ah, 0	;@2B5FB
	or	ax, ax	;@2B5FD
	jne	@@19	;@2B5FF
	mov	es, word ptr ds:[65B6h]	;@2B601
	mov	bx, word ptr es:[si]	;@2B605
	test	byte ptr [bx+9EAh], 14h	;@2B608
	je	@@18	;@2B60D
	test	byte ptr es:[si+2], 20h	;@2B60F
	je	@@18	;@2B614
	push	word ptr es:[si+7]	;@2B616
	push	di	;@2B61A
	xor	ax, ax	;@2B61B
	push	ax	;@2B61D
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@2B61E
	mov	byte ptr [bp-1], al	;@2B623
@@18:	mov	al, byte ptr [bp-1]	;@2B626
	mov	ah, 0	;@2B629
	or	ax, ax	;@2B62B
	jne	@@19	;@2B62D
	mov	es, word ptr ds:[65B6h]	;@2B62F
	mov	bx, word ptr es:[di]	;@2B633
	test	byte ptr [bx+9EAh], 14h	;@2B636
	je	@@19	;@2B63B
	test	byte ptr es:[di+2], 20h	;@2B63D
	je	@@19	;@2B642
	push	si	;@2B644
	push	word ptr es:[di+7]	;@2B645
	xor	ax, ax	;@2B649
	push	ax	;@2B64B
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@2B64C
	mov	byte ptr [bp-1], al	;@2B651
@@19:	mov	al, byte ptr [bp-1]	;@2B654
	pop	di	;@2B657
	pop	si	;@2B658
	mov	sp, bp	;@2B659
	pop	bp	;@2B65B
	retf	4	;@2B65C
	push	bp	;@2B65F
	mov	bp, sp	;@2B660
	sub	sp, 6	;@2B662
	push	si	;@2B665
	push	di	;@2B666
	mov	byte ptr [bp-5], 0	;@2B667
	mov	bx, word ptr [bp+8]	;@2B66B
	mov	es, word ptr ds:[65B6h]	;@2B66E
	mov	al, byte ptr es:[bx+0Ch]	;@2B672
	mov	bx, word ptr [bp+6]	;@2B676
	or	al, byte ptr es:[bx+0Ch]	;@2B679
	test	al, 8	;@2B67D
	je	@@20	;@2B67F
	mov	byte ptr [bp-5], 1	;@2B681
	db	0E9h, 0B6h, 0	; jmp @@27	;@2B685
@@20:	mov	bx, word ptr [bp+8]	;@2B688
	mov	es, word ptr ds:[65B6h]	;@2B68B
	mov	al, byte ptr es:[bx+0Ch]	;@2B68F
	mov	ah, 0	;@2B693
	and	ax, 4	;@2B695
	mov	bx, word ptr [bp+6]	;@2B698
	mov	dl, byte ptr es:[bx+0Ch]	;@2B69B
	mov	dh, 0	;@2B69F
	db	81h, 0E2h, 4, 0	; and dx, 4	;@2B6A1
	db	3Bh, 0C2h	; cmp ax, dx	;@2B6A5
	je	@@21	;@2B6A7
	db	0E9h, 92h, 0	; jmp @@27	;@2B6A9
@@21:	mov	bx, word ptr [bp+8]	;@2B6AC
	mov	al, byte ptr es:[bx+2]	;@2B6AF
	mov	ah, 0	;@2B6B3
	and	ax, 3	;@2B6B5
	mov	bx, word ptr [bp+6]	;@2B6B8
	mov	dl, byte ptr es:[bx+2]	;@2B6BB
	mov	dh, 0	;@2B6BF
	db	81h, 0E2h, 3, 0	; and dx, 3	;@2B6C1
	db	3Bh, 0C2h	; cmp ax, dx	;@2B6C5
	jne	@@27	;@2B6C7
	mov	bx, word ptr [bp+8]	;@2B6C9
	mov	bx, word ptr es:[bx+9]	;@2B6CC
	mov	es, word ptr ds:[6644h]	;@2B6D0
	mov	si, word ptr es:[bx]	;@2B6D4
	mov	bx, word ptr [bp+6]	;@2B6D7
	mov	es, word ptr ds:[65B6h]	;@2B6DA
	mov	bx, word ptr es:[bx+9]	;@2B6DE
	mov	es, word ptr ds:[6644h]	;@2B6E2
	mov	di, word ptr es:[bx]	;@2B6E6
	mov	byte ptr [bp-5], 1	;@2B6E9
	jmp	short @@23	;@2B6ED
@@22:	mov	es, word ptr ds:[6644h]	;@2B6EF
	mov	ax, word ptr es:[si+2]	;@2B6F3
	mov	word ptr [bp-2], ax	;@2B6F7
	mov	ax, word ptr es:[di+2]	;@2B6FA
	mov	word ptr [bp-4], ax	;@2B6FE
	push	word ptr [bp-2]	;@2B701
	push	word ptr [bp-4]	;@2B704
	xor	ax, ax	;@2B707
	push	ax	;@2B709
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@2B70A
	mov	byte ptr [bp-5], al	;@2B70F
	mov	es, word ptr ds:[6644h]	;@2B712
	mov	si, word ptr es:[si]	;@2B716
	mov	di, word ptr es:[di]	;@2B719
@@23:	or	si, si	;@2B71C
	je	@@24	;@2B71E
	or	di, di	;@2B720
	je	@@24	;@2B722
	cmp	byte ptr [bp-5], 0	;@2B724
	jne	@@22	;@2B728
@@24:	cmp	byte ptr [bp-5], 0	;@2B72A
	je	@@25	;@2B72E
	cmp	si, di	;@2B730
	jne	@@25	;@2B732
	mov	ax, 1	;@2B734
	jmp	short @@26	;@2B737
@@25:	xor	ax, ax	;@2B739
@@26:	mov	byte ptr [bp-5], al	;@2B73B
@@27:	mov	al, byte ptr [bp-5]	;@2B73E
	pop	di	;@2B741
	pop	si	;@2B742
	mov	sp, bp	;@2B743
	pop	bp	;@2B745
	retf	4	;@2B746
MERGE_VBASE_LIST:	push	bp	;@2B749
	mov	bp, sp	;@2B74A
	dec	sp	;@2B74C
	dec	sp	;@2B74D
	push	si	;@2B74E
	push	di	;@2B74F
	mov	si, word ptr [bp+6]	;@2B750
	jmp	@@8	;@2B753
@@1:	mov	es, word ptr ds:[6624h]	;@2B756
	mov	ax, word ptr es:[si]	;@2B75A
	mov	word ptr [bp-2], ax	;@2B75D
	cmp	word ptr [bp+8], 0	;@2B760
	jne	@@2	;@2B764
	mov	word ptr [bp+8], si	;@2B766
	mov	word ptr es:[si], 0	;@2B769
	mov	word ptr es:[si+4], 0	;@2B76E
	jmp	@@7	;@2B774
@@2:	mov	di, word ptr [bp+8]	;@2B777
	jmp	short @@4	;@2B77A
@@3:	mov	es, word ptr ds:[6624h]	;@2B77C
	mov	di, word ptr es:[di]	;@2B780
@@4:	mov	es, word ptr ds:[6624h]	;@2B783
	cmp	word ptr es:[di], 0	;@2B787
	je	@@5	;@2B78B
	mov	bx, word ptr es:[di+2]	;@2B78D
	mov	es, word ptr ds:[65B6h]	;@2B791
	mov	ax, word ptr es:[bx+5]	;@2B795
	mov	es, word ptr ds:[6624h]	;@2B799
	mov	bx, word ptr es:[si+2]	;@2B79D
	mov	es, word ptr ds:[65B6h]	;@2B7A1
	cmp	ax, word ptr es:[bx+5]	;@2B7A5
	jne	@@3	;@2B7A9
@@5:	mov	es, word ptr ds:[6624h]	;@2B7AB
	mov	bx, word ptr es:[di+2]	;@2B7AF
	mov	es, word ptr ds:[65B6h]	;@2B7B3
	mov	ax, word ptr es:[bx+5]	;@2B7B7
	mov	es, word ptr ds:[6624h]	;@2B7BB
	mov	bx, word ptr es:[si+2]	;@2B7BF
	mov	es, word ptr ds:[65B6h]	;@2B7C3
	cmp	ax, word ptr es:[bx+5]	;@2B7C7
	jne	@@6	;@2B7CB
	push	ds	;@2B7CD
	mov	ax, 6624h	;@2B7CE
	push	ax	;@2B7D1
	push	si	;@2B7D2
	db	9Ah, 34h, 0, 0E0h, 3	; lcall 0x3e0, 0x34	;@2B7D3
	jmp	short @@7	;@2B7D8
@@6:	mov	es, word ptr ds:[6624h]	;@2B7DA
	mov	word ptr es:[si], 0	;@2B7DE
	mov	ax, word ptr es:[di+4]	;@2B7E3
	mov	bx, word ptr es:[di+2]	;@2B7E7
	mov	es, word ptr ds:[65B6h]	;@2B7EB
	mov	bx, word ptr es:[bx+5]	;@2B7EF
	mov	es, word ptr ds:[615Ah]	;@2B7F3
	add	ax, word ptr es:[bx+16h]	;@2B7F7
	mov	es, word ptr ds:[6624h]	;@2B7FB
	mov	word ptr es:[si+4], ax	;@2B7FF
	mov	word ptr es:[di], si	;@2B803
@@7:	mov	si, word ptr [bp-2]	;@2B806
@@8:	or	si, si	;@2B809
	je	@@9	;@2B80B
	jmp	@@1	;@2B80D
@@9:	mov	ax, word ptr [bp+8]	;@2B810
	pop	di	;@2B813
	pop	si	;@2B814
	mov	sp, bp	;@2B815
	pop	bp	;@2B817
	retf	4	;@2B818
COLLECT_VBASES_REC:	push	bp	;@2B81B
	mov	bp, sp	;@2B81C
	dec	sp	;@2B81E
	dec	sp	;@2B81F
	push	si	;@2B820
	push	di	;@2B821
	mov	word ptr [bp-2], 0	;@2B822
	mov	bx, word ptr [bp+6]	;@2B827
	mov	es, word ptr ds:[65B6h]	;@2B82A
	mov	bx, word ptr es:[bx+5]	;@2B82E
	mov	es, word ptr ds:[615Ah]	;@2B832
	test	word ptr es:[bx+18h], 4	;@2B836
	je	@@4	;@2B83C
	mov	bx, word ptr [bp+6]	;@2B83E
	mov	es, word ptr ds:[65B6h]	;@2B841
	mov	bx, word ptr es:[bx+5]	;@2B845
	mov	es, word ptr ds:[615Ah]	;@2B849
	mov	si, word ptr es:[bx+0Ch]	;@2B84D
	jmp	short @@3	;@2B851
@@1:	push	word ptr [bp-2]	;@2B853
	mov	es, word ptr ds:[6624h]	;@2B856
	push	word ptr es:[si+2]	;@2B85A
	push	cs	;@2B85E
	call	COLLECT_VBASES_REC	;@2B85F
	push	ax	;@2B862
	push	cs	;@2B863
	call	MERGE_VBASE_LIST	;@2B864
	mov	word ptr [bp-2], ax	;@2B867
	mov	es, word ptr ds:[6624h]	;@2B86A
	cmp	byte ptr es:[si+7], 0	;@2B86E
	je	@@2	;@2B873
	push	ds	;@2B875
	mov	ax, 6624h	;@2B876
	push	ax	;@2B879
	mov	ax, 9	;@2B87A
	push	ax	;@2B87D
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@2B87E
	mov	di, ax	;@2B883
	push	word ptr ds:[6624h]	;@2B885
	push	di	;@2B889
	push	word ptr ds:[6624h]	;@2B88A
	push	si	;@2B88E
	mov	cx, 9	;@2B88F
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2B892
	mov	es, word ptr ds:[6624h]	;@2B897
	mov	word ptr es:[di], 0	;@2B89B
	push	word ptr [bp-2]	;@2B8A0
	push	di	;@2B8A3
	push	cs	;@2B8A4
	call	MERGE_VBASE_LIST	;@2B8A5
	mov	word ptr [bp-2], ax	;@2B8A8
@@2:	mov	es, word ptr ds:[6624h]	;@2B8AB
	mov	si, word ptr es:[si]	;@2B8AF
@@3:	or	si, si	;@2B8B2
	jne	@@1	;@2B8B4
@@4:	mov	ax, word ptr [bp-2]	;@2B8B6
	pop	di	;@2B8B9
	pop	si	;@2B8BA
	mov	sp, bp	;@2B8BB
	pop	bp	;@2B8BD
	retf	2	;@2B8BE
L2B8C1:	push	bp	;@2B8C1
	mov	bp, sp	;@2B8C2
	dec	sp	;@2B8C4
	dec	sp	;@2B8C5
	push	si	;@2B8C6
	push	di	;@2B8C7
	mov	di, word ptr [bp+6]	;@2B8C8
	push	di	;@2B8CB
	push	cs	;@2B8CC
	call	COLLECT_VBASES_REC	;@2B8CD
	mov	word ptr [bp-2], ax	;@2B8D0
	mov	si, word ptr [bp-2]	;@2B8D3
	jmp	short @@2	;@2B8D6
@@1:	mov	es, word ptr ds:[6624h]	;@2B8D8
	mov	ax, word ptr es:[si+4]	;@2B8DC
	mov	es, word ptr ds:[65B6h]	;@2B8E0
	mov	bx, word ptr es:[di+5]	;@2B8E4
	mov	es, word ptr ds:[615Ah]	;@2B8E8
	add	ax, word ptr es:[bx+16h]	;@2B8EC
	mov	es, word ptr ds:[6624h]	;@2B8F0
	mov	word ptr es:[si+4], ax	;@2B8F4
	mov	si, word ptr es:[si]	;@2B8F8
@@2:	or	si, si	;@2B8FB
	jne	@@1	;@2B8FD
	mov	ax, word ptr [bp-2]	;@2B8FF
	pop	di	;@2B902
	pop	si	;@2B903
	mov	sp, bp	;@2B904
	pop	bp	;@2B906
	retf	2	;@2B907
FIND_INIT_BY_MEMBER:	inc	bp	;@2B90A
	push	bp	;@2B90B
	mov	bp, sp	;@2B90C
	push	si	;@2B90E
	mov	si, word ptr [bp+4]	;@2B90F
	jmp	short @@3	;@2B912
@@1:	mov	es, word ptr ds:[6162h]	;@2B914
	mov	ax, word ptr es:[si+2]	;@2B918
	cmp	ax, word ptr [bp+6]	;@2B91C
	jne	@@2	;@2B91F
	mov	ax, si	;@2B921
	jmp	short @@4	;@2B923
@@2:	mov	es, word ptr ds:[6162h]	;@2B925
	mov	si, word ptr es:[si]	;@2B929
@@3:	or	si, si	;@2B92C
	jne	@@1	;@2B92E
	xor	ax, ax	;@2B930
@@4:	pop	si	;@2B932
	pop	bp	;@2B933
	dec	bp	;@2B934
	ret	4	;@2B935
	push	bp	;@2B938
	mov	bp, sp	;@2B939
	sub	sp, 4	;@2B93B
	push	si	;@2B93E
	push	di	;@2B93F
	xor	di, di	;@2B940
	mov	bx, word ptr ds:[6654h]	;@2B942
	mov	es, word ptr ds:[65B6h]	;@2B946
	mov	bx, word ptr es:[bx+5]	;@2B94A
	mov	es, word ptr ds:[615Ah]	;@2B94E
	mov	si, word ptr es:[bx+2]	;@2B952
	jmp	@@15	;@2B956
@@5:	mov	es, word ptr ds:[7AC0h]	;@2B959
	test	byte ptr es:[si+4], 3	;@2B95D
	je	@@6	;@2B962
	jmp	@@14	;@2B964
@@6:	push	si	;@2B967
	push	word ptr [bp+6]	;@2B968
	call	FIND_INIT_BY_MEMBER	;@2B96B
	mov	word ptr [bp-4], ax	;@2B96E
	cmp	word ptr [bp-4], 0	;@2B971
	je	@@7	;@2B975
	push	di	;@2B977
	mov	bx, word ptr [bp-4]	;@2B978
	mov	es, word ptr ds:[6162h]	;@2B97B
	push	word ptr es:[bx+4]	;@2B97F
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2B983
	mov	di, ax	;@2B988
	jmp	@@14	;@2B98A
@@7:	mov	es, word ptr ds:[7AC0h]	;@2B98D
	mov	bx, word ptr es:[si+8]	;@2B991
	mov	es, word ptr ds:[65B6h]	;@2B995
	test	byte ptr es:[bx+2], 4	;@2B999
	jne	@@8	;@2B99E
	jmp	@@11	;@2B9A0
@@8:	mov	es, word ptr ds:[7AC0h]	;@2B9A3
	mov	bx, word ptr es:[si+8]	;@2B9A7
	mov	es, word ptr ds:[65B6h]	;@2B9AB
	cmp	word ptr es:[bx], 11h	;@2B9AF
	jne	@@9	;@2B9B3
	mov	ax, 2Fh	;@2B9B5
	push	ax	;@2B9B8
	push	word ptr ds:[612Eh]	;@2B9B9
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2B9BD
	push	ax	;@2B9C2
	push	si	;@2B9C3
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@2B9C4
	push	ax	;@2B9C9
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2B9CA
	mov	word ptr [bp-2], ax	;@2B9CF
	push	di	;@2B9D2
	push	word ptr [bp-2]	;@2B9D3
	mov	es, word ptr ds:[7AC0h]	;@2B9D6
	push	word ptr es:[si+8]	;@2B9DA
	db	9Ah, 20h, 0, 38h, 5	; lcall 0x538, 0x20	;@2B9DE
	push	ax	;@2B9E3
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2B9E4
	mov	di, ax	;@2B9E9
	jmp	@@14	;@2B9EB
@@9:	mov	es, word ptr ds:[7AC0h]	;@2B9EE
	push	word ptr es:[si+8]	;@2B9F2
	mov	al, 0	;@2B9F6
	push	ax	;@2B9F8
	push	cs	;@2B9F9
	call	L2B29C	;@2B9FA
	or	ax, ax	;@2B9FD
	je	@@10	;@2B9FF
	mov	ax, 2Fh	;@2BA01
	push	ax	;@2BA04
	push	word ptr ds:[612Eh]	;@2BA05
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2BA09
	push	ax	;@2BA0E
	push	si	;@2BA0F
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@2BA10
	push	ax	;@2BA15
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2BA16
	mov	word ptr [bp-2], ax	;@2BA1B
	push	di	;@2BA1E
	push	word ptr [bp-2]	;@2BA1F
	mov	es, word ptr ds:[7AC0h]	;@2BA22
	push	word ptr es:[si+8]	;@2BA26
	xor	ax, ax	;@2BA2A
	push	ax	;@2BA2C
	push	cs	;@2BA2D
	call	L2AE7D	;@2BA2E
	push	ax	;@2BA31
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2BA32
	mov	di, ax	;@2BA37
	jmp	short @@14	;@2BA39
@@10:	mov	ax, 0E0h	;@2BA3B
	push	ax	;@2BA3E
	mov	ax, 5	;@2BA3F
	push	ax	;@2BA42
	xor	ax, ax	;@2BA43
	push	ax	;@2BA45
	mov	es, word ptr ds:[7AC0h]	;@2BA46
	push	word ptr es:[si+8]	;@2BA4A
	db	9Ah, 20h, 0, 0C8h, 2	; lcall 0x2c8, 0x20	;@2BA4E
	push	dx	;@2BA53
	push	ax	;@2BA54
	push	si	;@2BA55
	db	9Ah, 48h, 0, 88h, 2	; lcall 0x288, 0x48	;@2BA56
	push	dx	;@2BA5B
	push	ax	;@2BA5C
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@2BA5D
	jmp	short @@14	;@2BA62
@@11:	mov	es, word ptr ds:[7AC0h]	;@2BA64
	mov	bx, word ptr es:[si+8]	;@2BA68
	mov	es, word ptr ds:[65B6h]	;@2BA6C
	mov	bx, word ptr es:[bx]	;@2BA70
	test	byte ptr [bx+9EAh], 14h	;@2BA73
	je	@@12	;@2BA78
	mov	es, word ptr ds:[7AC0h]	;@2BA7A
	mov	bx, word ptr es:[si+8]	;@2BA7E
	mov	es, word ptr ds:[65B6h]	;@2BA82
	test	byte ptr es:[bx+2], 20h	;@2BA86
	je	@@12	;@2BA8B
	mov	ax, 0DBh	;@2BA8D
	jmp	short @@13	;@2BA90
@@12:	mov	es, word ptr ds:[7AC0h]	;@2BA92
	mov	bx, word ptr es:[si+8]	;@2BA96
	mov	es, word ptr ds:[65B6h]	;@2BA9A
	test	byte ptr es:[bx+2], 1	;@2BA9E
	je	@@14	;@2BAA3
	mov	ax, 158h	;@2BAA5
@@13:	push	ax	;@2BAA8
	mov	es, word ptr ds:[7AC0h]	;@2BAA9
	push	word ptr es:[si+2]	;@2BAAD
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@2BAB1
@@14:	mov	es, word ptr ds:[7AC0h]	;@2BAB6
	mov	si, word ptr es:[si]	;@2BABA
@@15:	or	si, si	;@2BABD
	je	@@16	;@2BABF
	jmp	@@5	;@2BAC1
@@16:	mov	ax, di	;@2BAC4
	pop	di	;@2BAC6
	pop	si	;@2BAC7
	mov	sp, bp	;@2BAC8
	pop	bp	;@2BACA
	retf	2	;@2BACB
	push	bp	;@2BACE
	mov	bp, sp	;@2BACF
	push	si	;@2BAD1
	push	ds	;@2BAD2
	mov	ax, 6162h	;@2BAD3
	push	ax	;@2BAD6
	mov	ax, 6	;@2BAD7
	push	ax	;@2BADA
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@2BADB
	mov	si, ax	;@2BAE0
	push	word ptr ds:[6162h]	;@2BAE2
	push	si	;@2BAE6
	xor	ax, ax	;@2BAE7
	push	ax	;@2BAE9
	mov	ax, 6	;@2BAEA
	push	ax	;@2BAED
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@2BAEE
	mov	es, word ptr ds:[6162h]	;@2BAF3
	mov	ax, word ptr [bp+6]	;@2BAF7
	mov	word ptr es:[si], ax	;@2BAFA
	mov	ax, si	;@2BAFD
	pop	si	;@2BAFF
	pop	bp	;@2BB00
	retf	2	;@2BB01
FREE_INIT_LIST:	inc	bp	;@2BB04
	push	bp	;@2BB05
	mov	bp, sp	;@2BB06
	dec	sp	;@2BB08
	dec	sp	;@2BB09
	push	si	;@2BB0A
	mov	si, word ptr [bp+4]	;@2BB0B
	jmp	short @@2	;@2BB0E
@@1:	mov	word ptr [bp-2], si	;@2BB10
	mov	es, word ptr ds:[6162h]	;@2BB13
	mov	si, word ptr es:[si]	;@2BB17
	push	ds	;@2BB1A
	mov	ax, 6162h	;@2BB1B
	push	ax	;@2BB1E
	push	word ptr [bp-2]	;@2BB1F
	db	9Ah, 34h, 0, 0E0h, 3	; lcall 0x3e0, 0x34	;@2BB22
@@2:	or	si, si	;@2BB27
	jne	@@1	;@2BB29
	pop	si	;@2BB2B
	mov	sp, bp	;@2BB2C
	pop	bp	;@2BB2E
	dec	bp	;@2BB2F
	ret	2	;@2BB30
FIND_INIT_BY_BASE:	inc	bp	;@2BB33
	push	bp	;@2BB34
	mov	bp, sp	;@2BB35
	push	si	;@2BB37
	mov	si, word ptr [bp+4]	;@2BB38
	jmp	short @@3	;@2BB3B
@@1:	mov	es, word ptr ds:[6162h]	;@2BB3D
	mov	ax, word ptr es:[si+2]	;@2BB41
	cmp	ax, word ptr [bp+6]	;@2BB45
	jne	@@2	;@2BB48
	mov	ax, si	;@2BB4A
	jmp	short @@4	;@2BB4C
@@2:	mov	es, word ptr ds:[6162h]	;@2BB4E
	mov	si, word ptr es:[si]	;@2BB52
@@3:	or	si, si	;@2BB55
	jne	@@1	;@2BB57
	xor	ax, ax	;@2BB59
@@4:	pop	si	;@2BB5B
	pop	bp	;@2BB5C
	dec	bp	;@2BB5D
	ret	4	;@2BB5E
	push	bp	;@2BB61
	mov	bp, sp	;@2BB62
	sub	sp, 6	;@2BB64
	push	si	;@2BB67
	push	di	;@2BB68
	xor	di, di	;@2BB69
	mov	bx, word ptr ds:[6654h]	;@2BB6B
	mov	es, word ptr ds:[65B6h]	;@2BB6F
	mov	bx, word ptr es:[bx+5]	;@2BB73
	mov	es, word ptr ds:[615Ah]	;@2BB77
	mov	si, word ptr es:[bx+0Ch]	;@2BB7B
	jmp	@@15	;@2BB7F
@@5:	mov	es, word ptr ds:[6624h]	;@2BB82
	cmp	byte ptr es:[si+7], 0	;@2BB86
	je	@@6	;@2BB8B
	jmp	@@14	;@2BB8D
@@6:	mov	es, word ptr ds:[6624h]	;@2BB90
	push	word ptr es:[si+2]	;@2BB94
	push	word ptr [bp+6]	;@2BB98
	call	FIND_INIT_BY_BASE	;@2BB9B
	mov	word ptr [bp-6], ax	;@2BB9E
	cmp	word ptr [bp-6], 0	;@2BBA1
	je	@@8	;@2BBA5
	push	di	;@2BBA7
	mov	bx, word ptr [bp-6]	;@2BBA8
	mov	es, word ptr ds:[6162h]	;@2BBAB
	push	word ptr es:[bx+4]	;@2BBAF
@@7:	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2BBB3
	mov	di, ax	;@2BBB8
	jmp	@@14	;@2BBBA
@@8:	mov	es, word ptr ds:[6624h]	;@2BBBD
	push	word ptr es:[si+2]	;@2BBC1
	mov	al, 0	;@2BBC5
	push	ax	;@2BBC7
	push	cs	;@2BBC8
	call	L2B29C	;@2BBC9
	mov	word ptr [bp-4], ax	;@2BBCC
	cmp	word ptr [bp-4], 0	;@2BBCF
	jne	@@9	;@2BBD3
	jmp	@@12	;@2BBD5
@@9:	push	word ptr [bp-4]	;@2BBD8
	push	word ptr ds:[6654h]	;@2BBDB
	db	9Ah, 2Fh, 0, 40h, 5	; lcall 0x540, 0x2f	;@2BBDF
	mov	ah, 0	;@2BBE4
	or	ax, ax	;@2BBE6
	jne	@@10	;@2BBE8
	mov	ax, 0B6h	;@2BBEA
	push	ax	;@2BBED
	push	word ptr [bp-4]	;@2BBEE
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@2BBF1
	jmp	@@13	;@2BBF6
@@10:	push	word ptr ds:[612Eh]	;@2BBF9
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2BBFD
	push	ax	;@2BC02
	mov	es, word ptr ds:[6624h]	;@2BC03
	push	word ptr es:[si+2]	;@2BC07
	xor	ax, ax	;@2BC0B
	push	ax	;@2BC0D
	push	cs	;@2BC0E
	call	L2AEC6	;@2BC0F
	mov	word ptr [bp-2], ax	;@2BC12
	cmp	byte ptr [bp+8], 0	;@2BC15
	je	@@11	;@2BC19
	mov	bx, word ptr [bp-4]	;@2BC1B
	mov	es, word ptr ds:[662Ch]	;@2BC1E
	test	word ptr es:[bx+0Ah], 10h	;@2BC22
	je	@@11	;@2BC28
	push	word ptr ds:[6654h]	;@2BC2A
	xor	ax, ax	;@2BC2E
	push	ax	;@2BC30
	mov	al, 0	;@2BC31
	push	ax	;@2BC33
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@2BC34
	push	ax	;@2BC39
	push	word ptr [bp-2]	;@2BC3A
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@2BC3D
	mov	word ptr [bp-2], ax	;@2BC42
	mov	ax, 0Bh	;@2BC45
	push	ax	;@2BC48
	push	word ptr ds:[612Eh]	;@2BC49
	push	cs	;@2BC4D
	call	L2ACE3	;@2BC4E
	push	ax	;@2BC51
	push	word ptr [bp-2]	;@2BC52
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2BC55
	mov	word ptr [bp-2], ax	;@2BC5A
@@11:	push	di	;@2BC5D
	push	word ptr [bp-2]	;@2BC5E
	jmp	@@7	;@2BC61
@@12:	mov	es, word ptr ds:[6624h]	;@2BC64
	mov	bx, word ptr es:[si+2]	;@2BC68
	mov	es, word ptr ds:[65B6h]	;@2BC6C
	test	byte ptr es:[bx+2], 4	;@2BC70
	je	@@14	;@2BC75
	mov	ax, 0DFh	;@2BC77
	push	ax	;@2BC7A
	mov	ax, 5	;@2BC7B
	push	ax	;@2BC7E
	xor	ax, ax	;@2BC7F
	push	ax	;@2BC81
	mov	es, word ptr ds:[6624h]	;@2BC82
	push	word ptr es:[si+2]	;@2BC86
	db	9Ah, 20h, 0, 0C8h, 2	; lcall 0x2c8, 0x20	;@2BC8A
@@13:	push	dx	;@2BC8F
	push	ax	;@2BC90
	xor	ax, ax	;@2BC91
	xor	dx, dx	;@2BC93
	push	ax	;@2BC95
	push	dx	;@2BC96
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@2BC97
@@14:	mov	es, word ptr ds:[6624h]	;@2BC9C
	mov	si, word ptr es:[si]	;@2BCA0
@@15:	or	si, si	;@2BCA3
	je	@@16	;@2BCA5
	jmp	@@5	;@2BCA7
@@16:	push	word ptr [bp+6]	;@2BCAA
	call	FREE_INIT_LIST	;@2BCAD
	mov	ax, di	;@2BCB0
	pop	di	;@2BCB2
	pop	si	;@2BCB3
	mov	sp, bp	;@2BCB4
	pop	bp	;@2BCB6
	retf	4	;@2BCB7
BUILD_VBASE_POINTER_INITS:	push	bp	;@2BCBA
	mov	bp, sp	;@2BCBB
	sub	sp, 0Ch	;@2BCBD
	push	si	;@2BCC0
	push	di	;@2BCC1
	mov	di, word ptr [bp+6]	;@2BCC2
	mov	word ptr [bp-2], 0	;@2BCC5
	mov	bx, word ptr [bp+0Eh]	;@2BCCA
	mov	es, word ptr ds:[65B6h]	;@2BCCD
	mov	bx, word ptr es:[bx+5]	;@2BCD1
	mov	es, word ptr ds:[615Ah]	;@2BCD5
	mov	si, word ptr es:[bx+0Ch]	;@2BCD9
	jmp	@@8	;@2BCDD
@@1:	mov	es, word ptr ds:[6624h]	;@2BCE0
	cmp	byte ptr es:[si+7], 0	;@2BCE4
	jne	@@2	;@2BCE9
	jmp	@@3	;@2BCEB
@@2:	mov	bx, word ptr es:[si+2]	;@2BCEE
	mov	es, word ptr ds:[65B6h]	;@2BCF2
	mov	ax, word ptr es:[bx+5]	;@2BCF6
	mov	es, word ptr ds:[6624h]	;@2BCFA
	mov	bx, word ptr es:[di+2]	;@2BCFE
	mov	es, word ptr ds:[65B6h]	;@2BD02
	cmp	ax, word ptr es:[bx+5]	;@2BD06
	jne	@@3	;@2BD0A
	push	word ptr [bp+0Ch]	;@2BD0C
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2BD0F
	push	ax	;@2BD14
	mov	es, word ptr ds:[6624h]	;@2BD15
	mov	ax, word ptr [bp+8]	;@2BD19
	add	ax, word ptr es:[si+4]	;@2BD1C
	push	ax	;@2BD20
	push	word ptr es:[si+2]	;@2BD21
	push	cs	;@2BD25
	call	L2A3F9	;@2BD26
	mov	word ptr [bp-6], ax	;@2BD29
	push	word ptr [bp+0Ch]	;@2BD2C
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2BD2F
	push	ax	;@2BD34
	mov	es, word ptr ds:[6624h]	;@2BD35
	push	word ptr es:[di+4]	;@2BD39
	push	word ptr es:[di+2]	;@2BD3D
	push	cs	;@2BD41
	call	L2A380	;@2BD42
	mov	word ptr [bp-8], ax	;@2BD45
	push	word ptr [bp-2]	;@2BD48
	mov	ax, 5	;@2BD4B
	push	ax	;@2BD4E
	push	word ptr [bp-6]	;@2BD4F
	mov	ax, 1Dh	;@2BD52
	push	ax	;@2BD55
	push	word ptr [bp-8]	;@2BD56
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@2BD59
	push	ax	;@2BD5E
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2BD5F
	push	ax	;@2BD64
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2BD65
	mov	word ptr [bp-2], ax	;@2BD6A
@@3:	mov	es, word ptr ds:[6624h]	;@2BD6D
	cmp	byte ptr es:[si+7], 0	;@2BD71
	je	@@6	;@2BD76
	mov	ax, word ptr [bp+0Ah]	;@2BD78
@@4:	mov	word ptr [bp-0Ah], ax	;@2BD7B
	mov	bx, word ptr [bp-0Ah]	;@2BD7E
	mov	es, word ptr ds:[6624h]	;@2BD81
	mov	bx, word ptr es:[bx+2]	;@2BD85
	mov	es, word ptr ds:[65B6h]	;@2BD89
	mov	ax, word ptr es:[bx+5]	;@2BD8D
	mov	es, word ptr ds:[6624h]	;@2BD91
	mov	bx, word ptr es:[si+2]	;@2BD95
	mov	es, word ptr ds:[65B6h]	;@2BD99
	cmp	ax, word ptr es:[bx+5]	;@2BD9D
	jne	@@5	;@2BDA1
	mov	bx, word ptr [bp-0Ah]	;@2BDA3
	mov	es, word ptr ds:[6624h]	;@2BDA6
	mov	ax, word ptr es:[bx+4]	;@2BDAA
	jmp	short @@7	;@2BDAE
@@5:	mov	es, word ptr ds:[6624h]	;@2BDB0
	mov	bx, word ptr [bp-0Ah]	;@2BDB4
	mov	ax, word ptr es:[bx]	;@2BDB7
	jmp	@@4	;@2BDBA
@@6:	mov	es, word ptr ds:[6624h]	;@2BDBC
	mov	ax, word ptr [bp+8]	;@2BDC0
	add	ax, word ptr es:[si+4]	;@2BDC3
@@7:	mov	word ptr [bp-0Ch], ax	;@2BDC7
	mov	es, word ptr ds:[6624h]	;@2BDCA
	push	word ptr es:[si+2]	;@2BDCE
	push	word ptr [bp+0Ch]	;@2BDD2
	push	word ptr [bp+0Ah]	;@2BDD5
	push	word ptr [bp-0Ch]	;@2BDD8
	push	di	;@2BDDB
	push	cs	;@2BDDC
	call	BUILD_VBASE_POINTER_INITS	;@2BDDD
	mov	word ptr [bp-4], ax	;@2BDE0
	push	word ptr [bp-2]	;@2BDE3
	push	word ptr [bp-4]	;@2BDE6
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2BDE9
	mov	word ptr [bp-2], ax	;@2BDEE
	mov	es, word ptr ds:[6624h]	;@2BDF1
	mov	si, word ptr es:[si]	;@2BDF5
@@8:	or	si, si	;@2BDF8
	je	@@9	;@2BDFA
	jmp	@@1	;@2BDFC
@@9:	mov	ax, word ptr [bp-2]	;@2BDFF
	pop	di	;@2BE02
	pop	si	;@2BE03
	mov	sp, bp	;@2BE04
	pop	bp	;@2BE06
	retf	0Ah	;@2BE07
	push	bp	;@2BE0A
	mov	bp, sp	;@2BE0B
	sub	sp, 8	;@2BE0D
	push	si	;@2BE10
	push	di	;@2BE11
	xor	di, di	;@2BE12
	push	word ptr ds:[6654h]	;@2BE14
	push	cs	;@2BE18
	call	L2B8C1	;@2BE19
	mov	si, ax	;@2BE1C
	mov	word ptr [bp-4], ax	;@2BE1E
	jmp	@@16	;@2BE21
@@10:	mov	es, word ptr ds:[6624h]	;@2BE24
	push	word ptr es:[si+2]	;@2BE28
	push	word ptr [bp+6]	;@2BE2C
	call	FIND_INIT_BY_BASE	;@2BE2F
	mov	word ptr [bp-8], ax	;@2BE32
	cmp	word ptr [bp-8], 0	;@2BE35
	je	@@11	;@2BE39
	push	di	;@2BE3B
	mov	bx, word ptr [bp-8]	;@2BE3C
	mov	es, word ptr ds:[6162h]	;@2BE3F
	push	word ptr es:[bx+4]	;@2BE43
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2BE47
	mov	di, ax	;@2BE4C
	jmp	@@15	;@2BE4E
@@11:	mov	es, word ptr ds:[6624h]	;@2BE51
	push	word ptr es:[si+2]	;@2BE55
	mov	al, 0	;@2BE59
	push	ax	;@2BE5B
	push	cs	;@2BE5C
	call	L2B29C	;@2BE5D
	mov	word ptr [bp-6], ax	;@2BE60
	cmp	word ptr [bp-6], 0	;@2BE63
	je	@@13	;@2BE67
	push	word ptr [bp-6]	;@2BE69
	push	word ptr ds:[6654h]	;@2BE6C
	db	9Ah, 2Fh, 0, 40h, 5	; lcall 0x540, 0x2f	;@2BE70
	mov	ah, 0	;@2BE75
	or	ax, ax	;@2BE77
	jne	@@12	;@2BE79
	mov	ax, 0B6h	;@2BE7B
	push	ax	;@2BE7E
	push	word ptr [bp-6]	;@2BE7F
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@2BE82
	jmp	short @@14	;@2BE87
@@12:	push	word ptr ds:[612Eh]	;@2BE89
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2BE8D
	mov	word ptr [bp-2], ax	;@2BE92
	push	word ptr [bp-2]	;@2BE95
	mov	es, word ptr ds:[6624h]	;@2BE98
	push	word ptr es:[si+2]	;@2BE9C
	xor	ax, ax	;@2BEA0
	push	ax	;@2BEA2
	push	cs	;@2BEA3
	call	L2AEC6	;@2BEA4
	mov	word ptr [bp-2], ax	;@2BEA7
	push	di	;@2BEAA
	push	word ptr [bp-2]	;@2BEAB
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2BEAE
	mov	di, ax	;@2BEB3
	jmp	short @@15	;@2BEB5
@@13:	mov	es, word ptr ds:[6624h]	;@2BEB7
	mov	bx, word ptr es:[si+2]	;@2BEBB
	mov	es, word ptr ds:[65B6h]	;@2BEBF
	test	byte ptr es:[bx+2], 4	;@2BEC3
	je	@@15	;@2BEC8
	mov	ax, 0DFh	;@2BECA
	push	ax	;@2BECD
	mov	ax, 5	;@2BECE
	push	ax	;@2BED1
	xor	ax, ax	;@2BED2
	push	ax	;@2BED4
	mov	es, word ptr ds:[6624h]	;@2BED5
	push	word ptr es:[si+2]	;@2BED9
	db	9Ah, 20h, 0, 0C8h, 2	; lcall 0x2c8, 0x20	;@2BEDD
@@14:	push	dx	;@2BEE2
	push	ax	;@2BEE3
	xor	ax, ax	;@2BEE4
	xor	dx, dx	;@2BEE6
	push	ax	;@2BEE8
	push	dx	;@2BEE9
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@2BEEA
@@15:	push	word ptr ds:[6654h]	;@2BEEF
	push	word ptr ds:[612Eh]	;@2BEF3
	push	word ptr [bp-4]	;@2BEF7
	xor	ax, ax	;@2BEFA
	push	ax	;@2BEFC
	push	si	;@2BEFD
	push	cs	;@2BEFE
	call	BUILD_VBASE_POINTER_INITS	;@2BEFF
	push	ax	;@2BF02
	push	di	;@2BF03
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2BF04
	mov	di, ax	;@2BF09
	mov	es, word ptr ds:[6624h]	;@2BF0B
	mov	si, word ptr es:[si]	;@2BF0F
@@16:	or	si, si	;@2BF12
	je	@@17	;@2BF14
	jmp	@@10	;@2BF16
@@17:	or	di, di	;@2BF19
	je	@@18	;@2BF1B
	mov	ax, 20h	;@2BF1D
	push	ax	;@2BF20
	push	word ptr [bp+8]	;@2BF21
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2BF24
	push	ax	;@2BF29
	push	word ptr ds:[60E4h]	;@2BF2A
	xor	ax, ax	;@2BF2E
	xor	dx, dx	;@2BF30
	push	ax	;@2BF32
	push	dx	;@2BF33
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2BF34
	push	ax	;@2BF39
	push	di	;@2BF3A
	db	9Ah, 39h, 0, 0D8h, 2	; lcall 0x2d8, 0x39	;@2BF3B
	mov	di, ax	;@2BF40
@@18:	push	word ptr [bp-4]	;@2BF42
	push	cs	;@2BF45
	call	L2A1B0	;@2BF46
	push	word ptr [bp+6]	;@2BF49
	call	FREE_INIT_LIST	;@2BF4C
	mov	ax, di	;@2BF4F
	pop	di	;@2BF51
	pop	si	;@2BF52
	mov	sp, bp	;@2BF53
	pop	bp	;@2BF55
	retf	4	;@2BF56
BUILD_VPTR_INITS_REC:	push	bp	;@2BF59
	mov	bp, sp	;@2BF5A
	sub	sp, 8	;@2BF5C
	push	si	;@2BF5F
	push	di	;@2BF60
	mov	di, word ptr [bp+12h]	;@2BF61
	mov	word ptr [bp-2], 0	;@2BF64
	mov	es, word ptr ds:[65B6h]	;@2BF69
	mov	bx, word ptr es:[di+5]	;@2BF6D
	mov	es, word ptr ds:[615Ah]	;@2BF71
	cmp	word ptr es:[bx+10h], 0	;@2BF75
	ja	@@1	;@2BF7A
	mov	es, word ptr ds:[65B6h]	;@2BF7C
	mov	bx, word ptr es:[di+5]	;@2BF80
	mov	es, word ptr ds:[615Ah]	;@2BF84
	test	word ptr es:[bx+18h], 800h	;@2BF88
	jne	@@1	;@2BF8E
	jmp	@@4	;@2BF90
@@1:	mov	al, byte ptr [bp+6]	;@2BF93
	mov	ah, 0	;@2BF96
	or	ax, ax	;@2BF98
	je	@@2	;@2BF9A
	jmp	@@4	;@2BF9C
@@2:	mov	es, word ptr ds:[65B6h]	;@2BF9F
	mov	bx, word ptr es:[di+5]	;@2BFA3
	mov	es, word ptr ds:[615Ah]	;@2BFA7
	mov	ax, word ptr es:[bx+10h]	;@2BFAB
	mov	word ptr [bp-6], ax	;@2BFAF
	push	di	;@2BFB2
	push	cs	;@2BFB3
	call	L2AD61	;@2BFB4
	mov	word ptr [bp-8], ax	;@2BFB7
	mov	es, word ptr ds:[65B6h]	;@2BFBA
	mov	bx, word ptr es:[di+5]	;@2BFBE
	mov	es, word ptr ds:[615Ah]	;@2BFC2
	test	word ptr es:[bx+18h], 800h	;@2BFC6
	je	@@3	;@2BFCC
	push	word ptr ds:[64B4h]	;@2BFCE
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@2BFD2
	push	ax	;@2BFD7
	push	word ptr ds:[65CCh]	;@2BFD8
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@2BFDC
	mov	dx, ax	;@2BFE1
	pop	ax	;@2BFE3
	add	ax, dx	;@2BFE4
	mov	es, word ptr ds:[65B6h]	;@2BFE6
	mov	bx, word ptr es:[di+5]	;@2BFEA
	mov	es, word ptr ds:[615Ah]	;@2BFEE
	imul	word ptr es:[bx+1Ah]	;@2BFF2
	push	ax	;@2BFF6
	push	word ptr ds:[65CCh]	;@2BFF7
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@2BFFB
	push	ax	;@2C000
	mov	bx, word ptr [bp-8]	;@2C001
	mov	es, word ptr ds:[7AC0h]	;@2C004
	push	word ptr es:[bx+8]	;@2C008
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@2C00C
	pop	dx	;@2C011
	add	dx, ax	;@2C012
	pop	ax	;@2C014
	add	ax, dx	;@2C015
	les	bx, dword ptr [bp+8]	;@2C017
	add	ax, word ptr es:[bx]	;@2C01A
	mov	word ptr es:[bx], ax	;@2C01D
@@3:	push	word ptr [bp+10h]	;@2C020
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@2C023
	push	ax	;@2C028
	push	word ptr [bp+0Eh]	;@2C029
	push	di	;@2C02C
	push	cs	;@2C02D
	call	L2A380	;@2C02E
	mov	word ptr [bp-2], ax	;@2C031
	mov	ax, 2Fh	;@2C034
	push	ax	;@2C037
	push	word ptr [bp-2]	;@2C038
	push	word ptr [bp-8]	;@2C03B
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@2C03E
	push	ax	;@2C043
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2C044
	mov	word ptr [bp-2], ax	;@2C049
	mov	ax, 1Dh	;@2C04C
	push	ax	;@2C04F
	mov	ax, 3	;@2C050
	push	ax	;@2C053
	push	word ptr [bp+0Ch]	;@2C054
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2C057
	push	ax	;@2C05C
	push	word ptr ds:[60E4h]	;@2C05D
	les	bx, dword ptr [bp+8]	;@2C061
	mov	ax, word ptr es:[bx]	;@2C064
	cwd	;@2C067
	push	dx	;@2C068
	push	ax	;@2C069
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2C06A
	push	ax	;@2C06F
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2C070
	push	ax	;@2C075
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@2C076
	mov	word ptr [bp-4], ax	;@2C07B
	mov	ax, 0Bh	;@2C07E
	push	ax	;@2C081
	push	word ptr [bp-2]	;@2C082
	push	word ptr [bp-4]	;@2C085
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2C088
	mov	word ptr [bp-2], ax	;@2C08D
	les	bx, dword ptr [bp+8]	;@2C090
	mov	ax, word ptr [bp-6]	;@2C093
	add	word ptr es:[bx], ax	;@2C096
@@4:	mov	es, word ptr ds:[65B6h]	;@2C099
	mov	bx, word ptr es:[di+5]	;@2C09D
	mov	es, word ptr ds:[615Ah]	;@2C0A1
	mov	si, word ptr es:[bx+0Ch]	;@2C0A5
	jmp	short @@7	;@2C0A9
@@5:	mov	es, word ptr ds:[6624h]	;@2C0AB
	mov	al, byte ptr es:[si+7]	;@2C0AF
	mov	ah, 0	;@2C0B3
	or	ax, ax	;@2C0B5
	jne	@@6	;@2C0B7
	push	word ptr es:[si+2]	;@2C0B9
	push	word ptr [bp+10h]	;@2C0BD
	mov	ax, word ptr es:[si+4]	;@2C0C0
	add	ax, word ptr [bp+0Eh]	;@2C0C4
	push	ax	;@2C0C7
	push	word ptr [bp+0Ch]	;@2C0C8
	push	word ptr [bp+0Ah]	;@2C0CB
	push	word ptr [bp+8]	;@2C0CE
	mov	al, byte ptr es:[si+8]	;@2C0D1
	push	ax	;@2C0D5
	push	cs	;@2C0D6
	call	BUILD_VPTR_INITS_REC	;@2C0D7
	mov	word ptr [bp-4], ax	;@2C0DA
	push	word ptr [bp-2]	;@2C0DD
	push	word ptr [bp-4]	;@2C0E0
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2C0E3
	mov	word ptr [bp-2], ax	;@2C0E8
@@6:	mov	es, word ptr ds:[6624h]	;@2C0EB
	mov	si, word ptr es:[si]	;@2C0EF
@@7:	or	si, si	;@2C0F2
	jne	@@5	;@2C0F4
	mov	ax, word ptr [bp-2]	;@2C0F6
	pop	di	;@2C0F9
	pop	si	;@2C0FA
	mov	sp, bp	;@2C0FB
	pop	bp	;@2C0FD
	retf	0Eh	;@2C0FE
	push	bp	;@2C101
	mov	bp, sp	;@2C102
	sub	sp, 0Ch	;@2C104
	push	si	;@2C107
	push	di	;@2C108
	mov	bx, word ptr [bp+6]	;@2C109
	mov	es, word ptr ds:[65B6h]	;@2C10C
	mov	bx, word ptr es:[bx+5]	;@2C110
	mov	es, word ptr ds:[615Ah]	;@2C114
	mov	ax, word ptr es:[bx+12h]	;@2C118
	mov	word ptr [bp-0Ah], ax	;@2C11C
	mov	word ptr [bp-0Ch], 0	;@2C11F
	push	word ptr [bp+8]	;@2C124
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2C127
	mov	word ptr [bp-6], ax	;@2C12C
	push	word ptr [bp+6]	;@2C12F
	push	word ptr [bp-6]	;@2C132
	xor	ax, ax	;@2C135
	push	ax	;@2C137
	push	word ptr [bp-0Ah]	;@2C138
	push	ss	;@2C13B
	lea	ax, [bp-0Ch]	;@2C13C
	push	ax	;@2C13F
	mov	al, 0	;@2C140
	push	ax	;@2C142
	push	cs	;@2C143
	call	BUILD_VPTR_INITS_REC	;@2C144
	mov	word ptr [bp-2], ax	;@2C147
	mov	bx, word ptr [bp+6]	;@2C14A
	mov	es, word ptr ds:[65B6h]	;@2C14D
	mov	bx, word ptr es:[bx+5]	;@2C151
	mov	es, word ptr ds:[615Ah]	;@2C155
	test	word ptr es:[bx+18h], 4	;@2C159
	jne	@@8	;@2C15F
	jmp	@@11	;@2C161
@@8:	push	word ptr [bp+6]	;@2C164
	push	cs	;@2C167
	call	L2B8C1	;@2C168
	mov	si, ax	;@2C16B
	mov	word ptr [bp-8], 0	;@2C16D
	push	word ptr [bp-6]	;@2C172
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@2C175
	push	word ptr [bp+8]	;@2C17A
	push	cs	;@2C17D
	call	L2ACE3	;@2C17E
	mov	word ptr [bp-6], ax	;@2C181
	jmp	short @@10	;@2C184
@@9:	push	word ptr [bp-6]	;@2C186
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@2C189
	push	ax	;@2C18E
	push	word ptr [bp+6]	;@2C18F
	xor	ax, ax	;@2C192
	push	ax	;@2C194
	mov	es, word ptr ds:[6624h]	;@2C195
	push	word ptr es:[si+2]	;@2C199
	mov	al, 1	;@2C19D
	push	ax	;@2C19F
	mov	al, 0	;@2C1A0
	push	ax	;@2C1A2
	db	9Ah, 25h, 0, 30h, 5	; lcall 0x530, 0x25	;@2C1A3
	mov	word ptr [bp-4], ax	;@2C1A8
	mov	es, word ptr ds:[6624h]	;@2C1AB
	push	word ptr es:[si+2]	;@2C1AF
	push	word ptr [bp-4]	;@2C1B3
	xor	ax, ax	;@2C1B6
	push	ax	;@2C1B8
	push	word ptr [bp-0Ah]	;@2C1B9
	push	ss	;@2C1BC
	lea	ax, [bp-0Ch]	;@2C1BD
	push	ax	;@2C1C0
	mov	al, 0	;@2C1C1
	push	ax	;@2C1C3
	push	cs	;@2C1C4
	call	BUILD_VPTR_INITS_REC	;@2C1C5
	mov	word ptr [bp-4], ax	;@2C1C8
	push	word ptr [bp-8]	;@2C1CB
	push	word ptr [bp-4]	;@2C1CE
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2C1D1
	mov	word ptr [bp-8], ax	;@2C1D6
	mov	di, si	;@2C1D9
	mov	es, word ptr ds:[6624h]	;@2C1DB
	mov	si, word ptr es:[si]	;@2C1DF
	push	ds	;@2C1E2
	mov	ax, 6624h	;@2C1E3
	push	ax	;@2C1E6
	push	di	;@2C1E7
	db	9Ah, 34h, 0, 0E0h, 3	; lcall 0x3e0, 0x34	;@2C1E8
@@10:	or	si, si	;@2C1ED
	jne	@@9	;@2C1EF
	push	word ptr [bp-2]	;@2C1F1
	push	word ptr [bp-8]	;@2C1F4
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2C1F7
	mov	word ptr [bp-2], ax	;@2C1FC
@@11:	push	word ptr [bp-6]	;@2C1FF
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@2C202
	mov	ax, word ptr [bp-2]	;@2C207
	pop	di	;@2C20A
	pop	si	;@2C20B
	mov	sp, bp	;@2C20C
	pop	bp	;@2C20E
	retf	4	;@2C20F
	push	bp	;@2C212
	mov	bp, sp	;@2C213
	push	si	;@2C215
	les	bx, dword ptr [bp+14h]	;@2C216
	mov	si, word ptr es:[bx]	;@2C219
	mov	es, word ptr ds:[6624h]	;@2C21C
	mov	ax, word ptr [bp+0Ch]	;@2C220
	mov	word ptr es:[2], ax	;@2C223
	jmp	short @@13	;@2C227
@@12:	mov	es, word ptr ds:[6624h]	;@2C229
	mov	si, word ptr es:[si]	;@2C22D
@@13:	mov	es, word ptr ds:[6624h]	;@2C230
	mov	bx, word ptr es:[si+2]	;@2C234
	mov	es, word ptr ds:[65B6h]	;@2C238
	mov	ax, word ptr es:[bx+5]	;@2C23C
	mov	bx, word ptr [bp+0Ch]	;@2C240
	cmp	ax, word ptr es:[bx+5]	;@2C243
	jne	@@12	;@2C247
	or	si, si	;@2C249
	je	@@14	;@2C24B
	les	bx, dword ptr [bp+6]	;@2C24D
	mov	byte ptr es:[bx], 1	;@2C250
	jmp	short @@15	;@2C254
@@14:	push	ds	;@2C256
	mov	ax, 6624h	;@2C257
	push	ax	;@2C25A
	mov	ax, 9	;@2C25B
	push	ax	;@2C25E
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@2C25F
	mov	si, ax	;@2C264
	push	word ptr ds:[6624h]	;@2C266
	push	si	;@2C26A
	lea	ax, [bp+0Ah]	;@2C26B
	push	ss	;@2C26E
	push	ax	;@2C26F
	mov	cx, 9	;@2C270
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2C273
	mov	es, word ptr ds:[6624h]	;@2C278
	push	es	;@2C27C
	les	bx, dword ptr [bp+14h]	;@2C27D
	mov	ax, word ptr es:[bx]	;@2C280
	pop	es	;@2C283
	mov	word ptr es:[si], ax	;@2C284
	mov	es, word ptr [bp+16h]	;@2C287
	mov	word ptr es:[bx], si	;@2C28A
	les	bx, dword ptr [bp+6]	;@2C28D
	mov	byte ptr es:[bx], 0	;@2C290
@@15:	pop	si	;@2C294
	pop	bp	;@2C295
	retf	12h	;@2C296
	push	bp	;@2C299
	mov	bp, sp	;@2C29A
	push	ds	;@2C29C
	mov	ax, 6624h	;@2C29D
	push	ax	;@2C2A0
	push	word ptr [bp+6]	;@2C2A1
	db	9Ah, 34h, 0, 0E0h, 3	; lcall 0x3e0, 0x34	;@2C2A4
	pop	bp	;@2C2A9
	retf	2	;@2C2AA
	push	bp	;@2C2AD
	mov	bp, sp	;@2C2AE
	push	si	;@2C2B0
	push	di	;@2C2B1
	mov	di, word ptr [bp+8]	;@2C2B2
	db	9Ah, 0DEh, 0, 28h, 3	; lcall 0x328, 0xde	;@2C2B5
	mov	si, ax	;@2C2BA
	mov	es, word ptr ds:[6644h]	;@2C2BC
	mov	ax, word ptr ds:[60E4h]	;@2C2C0
	mov	word ptr es:[si+2], ax	;@2C2C3
	mov	bx, word ptr [bp+6]	;@2C2C7
	shl	bx, 1	;@2C2CA
	mov	ax, word ptr [bx+639Eh]	;@2C2CC
	mov	word ptr es:[si+4], ax	;@2C2D0
	mov	byte ptr es:[si+6], 0	;@2C2D4
	mov	word ptr es:[si+8], 0	;@2C2D9
	mov	es, word ptr ds:[65B6h]	;@2C2DF
	mov	ax, word ptr es:[di+9]	;@2C2E3
	mov	es, word ptr ds:[6644h]	;@2C2E7
	mov	word ptr es:[si], ax	;@2C2EB
	mov	byte ptr es:[si+7], 1	;@2C2EE
	mov	es, word ptr ds:[65B6h]	;@2C2F3
	mov	word ptr es:[di+9], si	;@2C2F7
	pop	di	;@2C2FB
	pop	si	;@2C2FC
	pop	bp	;@2C2FD
	retf	4	;@2C2FE
O071	ends

G2C301	segment byte public 'CODE'
	db	0F4h, 3, 0C3h, 3, 0B7h, 3, 97h, 3, 8Eh, 3, 7Ch, 3, 61h, 3, 4Fh	;@2C301
	db	3, 0D9h, 2, 0D0h, 2, 0B1h, 2, 0ABh, 2, 0A4h, 2, 8Fh, 2, 7Fh, 2
	db	79h, 2, 63h, 2, 5Dh, 2, 3Fh, 2, 39h, 2, 2Ch, 2, 26h, 2, 10h, 2
	db	0Ah, 2, 0F8h, 1, 0E3h, 1, 0B6h, 1, 87h, 1, 61h, 1, 3Fh, 1, 2Bh
	db	1, 0Ah, 1, 1, 1, 0FBh, 0, 0F4h, 0, 20h, 0, 58h, 7, 52h, 7, 10h
	db	7, 2, 7, 0FAh, 6, 0F1h, 6, 0B5h, 6, 9Ah, 6, 49h, 6, 32h, 6, 15h
	db	6, 0F8h, 5, 0D8h, 5, 0D2h, 5, 0C9h, 5, 76h, 5, 5Ah, 5, 9, 5, 3
	db	5, 0F9h, 4, 0F3h, 4, 0EDh, 4, 0D8h, 4, 0A9h, 4, 0A2h, 4, 97h, 4
	db	91h, 4, 80h, 4, 5Dh, 4, 50h, 4, 31h, 4, 22h, 4, 16h, 4, 10h, 4
	db	0ECh, 0Bh, 96h, 0Bh, 68h, 0Bh, 3Fh, 0Bh, 29h, 0Bh, 23h, 0Bh, 7
	db	0Bh, 0E4h, 0Ah, 0D6h, 0Ah, 0D0h, 0Ah, 0B4h, 0Ah, 0AEh, 0Ah, 9Dh
	db	0Ah, 8Eh, 0Ah, 7Fh, 0Ah, 78h, 0Ah, 3Bh, 0Ah, 0F2h, 9, 0E0h, 9
	db	0D1h, 9, 0C6h, 9, 0C0h, 9, 0A6h, 9, 0A0h, 9, 8Fh, 9, 68h, 9, 3Ah
	db	9, 0Ah, 9, 0CBh, 8, 0C4h, 8, 88h, 8, 73h, 8, 6Ch, 8, 5Eh, 8, 3Fh
	db	8, 2Ch, 8, 1Ah, 8, 0Dh, 8, 6, 8, 0E9h, 0Fh, 0AEh, 0Fh, 96h, 0Fh
	db	42h, 0Eh, 32h, 0Eh, 23h, 0Eh, 1, 0Eh, 0F0h, 0Dh, 0DAh, 0Dh, 4Ch
	db	0Dh, 45h, 0Dh, 0, 0Dh, 0F9h, 0Ch, 0B4h, 0Ch, 0A2h, 0Ch, 9Ch, 0Ch
	db	38h, 0Ch, 22h, 0Ch, 59h, 13h, 34h, 13h, 8, 13h, 8, 12h, 0A0h, 11h
	db	8Ch, 11h, 0FDh, 10h, 0D6h, 17h, 0E5h, 16h, 0D1h, 16h, 26h, 16h
	db	5Dh, 15h, 9Fh, 14h, 71h, 14h, 46h, 14h, 3Ah, 14h, 0B8h, 1Bh, 0B2h
	db	1Bh, 0ACh, 1Bh, 82h, 1Bh, 62h, 1Bh, 0EAh, 1Ah, 0DDh, 1Ah, 0A8h
	db	1Ah, 90h, 1Ah, 87h, 1Ah, 50h, 1Ah, 44h, 1Ah, 32h, 1Ah, 6, 1Ah
	db	75h, 19h, 41h, 19h, 2Eh, 19h, 4, 19h, 0B0h, 18h, 0A9h, 18h, 0A1h
	db	18h, 85h, 18h, 69h, 18h, 63h, 18h, 5Ch, 18h, 37h, 18h, 31h, 18h
	db	1Dh, 18h, 17h, 18h, 10h, 18h, 0F6h, 1Fh, 0DCh, 1Fh, 0C8h, 1Fh
	db	7Ah, 1Fh, 36h, 1Fh, 0DBh, 1Eh, 0C9h, 1Eh, 0C3h, 1Eh, 0BDh, 1Eh
	db	0AAh, 1Eh, 97h, 1Eh, 91h, 1Eh, 76h, 1Eh, 5Fh, 1Eh, 4Eh, 1Eh, 2Fh
	db	1Eh, 25h, 1Eh, 8Eh, 1Dh, 87h, 1Dh, 77h, 1Dh, 57h, 1Dh, 3Dh, 1Dh
	db	30h, 1Dh, 1, 1Dh, 0E0h, 1Ch, 0D5h, 1Ch, 0C3h, 1Ch, 9Ah, 1Ch, 3Ch
	db	1Ch, 8, 21h, 0F7h, 20h, 0C6h, 20h, 0B2h, ' U J ; $ ', 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0
G2C301	ends

O072	segment para public 'CODE'
	assume	cs:O072
PARSE_OLD_STYLE_PARAMS:	inc	bp	;@2C4C0
	push	bp	;@2C4C1
	mov	bp, sp	;@2C4C2
	sub	sp, 4	;@2C4C4
	push	si	;@2C4C7
	push	di	;@2C4C8
	mov	word ptr [bp-2], 0	;@2C4C9
	mov	word ptr [bp-4], 0	;@2C4CE
	jmp	@@11	;@2C4D3
@@1:	db	9Ah, 0DEh, 0, 28h, 3	; lcall 0x328, 0xde	;@2C4D6
	mov	di, ax	;@2C4DB
	mov	es, word ptr ds:[6644h]	;@2C4DD
	mov	ax, word ptr ds:[65A7h]	;@2C4E1
	mov	word ptr es:[di+4], ax	;@2C4E4
	cmp	word ptr [bp-2], 0	;@2C4E8
	jne	@@2	;@2C4EC
	mov	word ptr [bp-4], di	;@2C4EE
	jmp	short @@3	;@2C4F1
@@2:	mov	es, word ptr ds:[6644h]	;@2C4F3
	mov	bx, word ptr [bp-2]	;@2C4F7
	mov	word ptr es:[bx], di	;@2C4FA
@@3:	mov	word ptr [bp-2], di	;@2C4FD
	mov	si, word ptr [bp-4]	;@2C500
	jmp	short @@5	;@2C503
@@4:	mov	es, word ptr ds:[6644h]	;@2C505
	mov	si, word ptr es:[si]	;@2C509
@@5:	mov	es, word ptr ds:[6644h]	;@2C50C
	mov	ax, word ptr es:[si+4]	;@2C510
	cmp	ax, word ptr ds:[65A7h]	;@2C514
	jne	@@4	;@2C518
	cmp	si, word ptr [bp-2]	;@2C51A
	je	@@6	;@2C51D
	mov	ax, 0ADh	;@2C51F
	push	ax	;@2C522
	push	word ptr es:[si+4]	;@2C523
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@2C527
	push	dx	;@2C52C
	push	ax	;@2C52D
	xor	ax, ax	;@2C52E
	xor	dx, dx	;@2C530
	push	ax	;@2C532
	push	dx	;@2C533
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@2C534
@@6:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2C539
	cmp	word ptr ds:[60DEh], 2	;@2C53E
	je	@@11	;@2C543
	cmp	word ptr ds:[60DEh], 8	;@2C545
	jne	@@10	;@2C54A
	jmp	short @@9	;@2C54C
@@7:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2C54E
	cmp	word ptr ds:[60DEh], 2	;@2C553
	je	@@8	;@2C558
	cmp	word ptr ds:[60DEh], 8	;@2C55A
	jne	@@9	;@2C55F
@@8:	mov	ax, 0D4h	;@2C561
	push	ax	;@2C564
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2C565
@@9:	cmp	word ptr ds:[60DEh], 8	;@2C56A
	je	@@7	;@2C56F
	jmp	short @@11	;@2C571
@@10:	mov	ax, 0CAh	;@2C573
	push	ax	;@2C576
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2C577
	mov	byte ptr ds:[6694h], 1	;@2C57C
@@11:	cmp	word ptr ds:[60DEh], 31h	;@2C581
	jne	@@12	;@2C586
	jmp	@@1	;@2C588
@@12:	cmp	word ptr ds:[60DEh], 2	;@2C58B
	je	@@13	;@2C590
	mov	ax, 0E9h	;@2C592
	push	ax	;@2C595
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2C596
	mov	byte ptr ds:[6694h], 1	;@2C59B
	mov	ax, 2	;@2C5A0
	push	ax	;@2C5A3
	db	9Ah, 20h, 0, 88h, 2	; lcall 0x288, 0x20	;@2C5A4
@@13:	cmp	word ptr ds:[60DEh], 2	;@2C5A9
	jne	@@14	;@2C5AE
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2C5B0
@@14:	mov	ax, word ptr [bp-4]	;@2C5B5
	pop	di	;@2C5B8
	pop	si	;@2C5B9
	mov	sp, bp	;@2C5BA
	pop	bp	;@2C5BC
	dec	bp	;@2C5BD
	ret	;@2C5BE
IS_VOID_PARAM_LIST:	inc	bp	;@2C5BF
	push	bp	;@2C5C0
	mov	bp, sp	;@2C5C1
	cmp	word ptr ds:[60DEh], 45h	;@2C5C3
	je	@@1	;@2C5C8
	cmp	word ptr ds:[60DEh], 31h	;@2C5CA
	jne	@@2	;@2C5CF
	push	word ptr ds:[65A7h]	;@2C5D1
	db	9Ah, 2Ah, 0, 0B0h, 3	; lcall 0x3b0, 0x2a	;@2C5D5
	mov	es, word ptr ds:[65B6h]	;@2C5DA
	mov	bx, ax	;@2C5DE
	cmp	word ptr es:[bx], 0Ch	;@2C5E0
	jne	@@2	;@2C5E4
@@1:	mov	ax, 1	;@2C5E6
	jmp	short @@3	;@2C5E9
@@2:	xor	ax, ax	;@2C5EB
@@3:	pop	bp	;@2C5ED
	dec	bp	;@2C5EE
	ret	;@2C5EF
PARSE_PARAM_LIST:	inc	bp	;@2C5F0
	push	bp	;@2C5F1
	mov	bp, sp	;@2C5F2
	sub	sp, 1Eh	;@2C5F4
	push	si	;@2C5F7
	push	di	;@2C5F8
	mov	ax, word ptr ds:[7A4Ah]	;@2C5F9
	mov	word ptr [bp-1Ch], ax	;@2C5FC
	db	9Ah, 43h, 0, 28h, 3	; lcall 0x328, 0x43	;@2C5FF
	mov	word ptr [bp-1Eh], ax	;@2C604
	mov	es, word ptr ds:[7A46h]	;@2C607
	mov	bx, word ptr [bp-1Eh]	;@2C60B
	mov	ax, word ptr ds:[65B4h]	;@2C60E
	mov	word ptr es:[bx], ax	;@2C611
	mov	ax, word ptr [bp-1Eh]	;@2C614
	mov	word ptr ds:[65B4h], ax	;@2C617
	inc	word ptr ds:[614Ah]	;@2C61A
	les	bx, dword ptr [bp+4]	;@2C61E
	mov	byte ptr es:[bx], 0	;@2C621
	les	bx, dword ptr [bp+8]	;@2C625
	mov	word ptr es:[bx], 0	;@2C628
	mov	word ptr [bp-2], 0	;@2C62D
	call	IS_VOID_PARAM_LIST	;@2C632
	or	al, al	;@2C635
	jne	@@1	;@2C637
	jmp	@@28	;@2C639
@@1:	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@2C63C
	cmp	word ptr ds:[847Ch], 2	;@2C641
	je	@@2	;@2C646
	jmp	@@28	;@2C648
@@2:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2C64B
	jmp	@@30	;@2C650
@@3:	db	9Ah, 0DEh, 0, 28h, 3	; lcall 0x328, 0xde	;@2C653
	mov	si, ax	;@2C658
	mov	ax, word ptr ds:[60E4h]	;@2C65A
	mov	word ptr [bp-6], ax	;@2C65D
	xor	ax, ax	;@2C660
	push	ax	;@2C662
	push	ss	;@2C663
	lea	ax, [bp-4]	;@2C664
	push	ax	;@2C667
	push	ss	;@2C668
	lea	ax, [bp-18h]	;@2C669
	push	ax	;@2C66C
	push	ss	;@2C66D
	lea	ax, [bp-19h]	;@2C66E
	push	ax	;@2C671
	push	ss	;@2C672
	lea	ax, [bp-6]	;@2C673
	push	ax	;@2C676
	push	ss	;@2C677
	lea	ax, [bp-12h]	;@2C678
	push	ax	;@2C67B
	push	ss	;@2C67C
	lea	ax, [bp-17h]	;@2C67D
	push	ax	;@2C680
	nop	;@2C681
	push	cs	;@2C682
	db	0E8h, 0A1h, 1Bh	; call L2E227	;@2C683
	cmp	word ptr [bp-4], 82h	;@2C686
	je	@@4	;@2C68B
	cmp	word ptr [bp-4], 38h	;@2C68D
	jne	@@5	;@2C691
@@4:	cmp	byte ptr [bp-18h], 0	;@2C693
	jne	@@5	;@2C697
	cmp	byte ptr [bp-19h], 0	;@2C699
	je	@@6	;@2C69D
@@5:	mov	ax, 0FEh	;@2C69F
	push	ax	;@2C6A2
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2C6A3
@@6:	push	word ptr [bp-6]	;@2C6A8
	mov	ax, 1	;@2C6AB
	push	ax	;@2C6AE
	push	ss	;@2C6AF
	lea	ax, [bp-6]	;@2C6B0
	push	ax	;@2C6B3
	push	ss	;@2C6B4
	lea	ax, [bp-8]	;@2C6B5
	push	ax	;@2C6B8
	push	ss	;@2C6B9
	lea	ax, [bp-0Ch]	;@2C6BA
	push	ax	;@2C6BD
	push	ss	;@2C6BE
	lea	ax, [bp-0Eh]	;@2C6BF
	push	ax	;@2C6C2
	push	ss	;@2C6C3
	lea	ax, [bp-12h]	;@2C6C4
	push	ax	;@2C6C7
	push	ss	;@2C6C8
	lea	ax, [bp-16h]	;@2C6C9
	push	ax	;@2C6CC
	nop	;@2C6CD
	push	cs	;@2C6CE
	db	0E8h, 37h, 0Ch	; call L2D309	;@2C6CF
	mov	es, word ptr ds:[65B6h]	;@2C6D2
	mov	bx, word ptr [bp-6]	;@2C6D6
	cmp	word ptr es:[bx], 12h	;@2C6D9
	jne	@@7	;@2C6DD
	push	word ptr [bp-6]	;@2C6DF
	xor	ax, ax	;@2C6E2
	jmp	short @@9	;@2C6E4
@@7:	mov	es, word ptr ds:[65B6h]	;@2C6E6
	mov	bx, word ptr [bp-6]	;@2C6EA
	cmp	word ptr es:[bx], 11h	;@2C6ED
	jne	@@10	;@2C6F1
	push	word ptr es:[bx+7]	;@2C6F3
	test	byte ptr es:[bx+2], 40h	;@2C6F7
	je	@@8	;@2C6FC
	mov	ax, 10h	;@2C6FE
	jmp	short @@9	;@2C701
@@8:	xor	ax, ax	;@2C703
@@9:	push	ax	;@2C705
	mov	al, 0	;@2C706
	push	ax	;@2C708
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@2C709
	mov	word ptr [bp-6], ax	;@2C70E
@@10:	cmp	byte ptr ds:[64BCh], 0	;@2C711
	je	@@11	;@2C716
	mov	es, word ptr ds:[65B6h]	;@2C718
	mov	bx, word ptr [bp-6]	;@2C71C
	mov	bx, word ptr es:[bx]	;@2C71F
	test	byte ptr [bx+9EAh], 40h	;@2C722
	je	@@11	;@2C727
	mov	bx, word ptr [bp-6]	;@2C729
	mov	bx, word ptr es:[bx+5]	;@2C72C
	mov	es, word ptr ds:[615Ah]	;@2C730
	test	word ptr es:[bx+18h], 80h	;@2C734
	je	@@11	;@2C73A
	mov	ax, 11Ah	;@2C73C
	push	ax	;@2C73F
	push	word ptr [bp-6]	;@2C740
	db	9Ah, 48h, 0, 0C8h, 2	; lcall 0x2c8, 0x48	;@2C743
	push	dx	;@2C748
	push	ax	;@2C749
	xor	ax, ax	;@2C74A
	xor	dx, dx	;@2C74C
	push	ax	;@2C74E
	push	dx	;@2C74F
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@2C750
@@11:	mov	es, word ptr ds:[6644h]	;@2C755
	mov	ax, word ptr [bp-6]	;@2C759
	mov	word ptr es:[si+2], ax	;@2C75C
	mov	ax, word ptr [bp-8]	;@2C760
	mov	word ptr es:[si+4], ax	;@2C763
	cmp	word ptr [bp-8], 0	;@2C767
	je	@@13	;@2C76B
	cmp	word ptr [bp-0Ch], 0	;@2C76D
	je	@@12	;@2C771
	mov	ax, 79h	;@2C773
	push	ax	;@2C776
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2C777
@@12:	cmp	word ptr [bp-0Eh], 0	;@2C77C
	je	@@13	;@2C780
	mov	ax, 0FDh	;@2C782
	push	ax	;@2C785
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2C786
@@13:	cmp	byte ptr ds:[64BCh], 0	;@2C78B
	jne	@@14	;@2C790
	jmp	@@17	;@2C792
@@14:	cmp	word ptr ds:[60DEh], 0Bh	;@2C795
	je	@@15	;@2C79A
	jmp	@@17	;@2C79C
@@15:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2C79F
	mov	ax, 2	;@2C7A4
	push	ax	;@2C7A7
	db	9Ah, 25h, 0, 0D0h, 2	; lcall 0x2d0, 0x25	;@2C7A8
	mov	word ptr [bp-0Ah], ax	;@2C7AD
	push	word ptr [bp-0Ah]	;@2C7B0
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@2C7B3
	push	ax	;@2C7B8
	push	word ptr [bp-6]	;@2C7B9
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@2C7BC
	mov	di, ax	;@2C7C1
	push	word ptr [bp-6]	;@2C7C3
	push	di	;@2C7C6
	db	9Ah, 0D4h, 0, 0D8h, 2	; lcall 0x2d8, 0xd4	;@2C7C7
	mov	di, ax	;@2C7CC
	push	word ptr [bp-6]	;@2C7CE
	mov	es, word ptr ds:[83A2h]	;@2C7D1
	push	word ptr es:[di+8]	;@2C7D5
	db	9Ah, 0E3h, 0, 38h, 2	; lcall 0x238, 0xe3	;@2C7D9
	or	al, al	;@2C7DE
	je	@@16	;@2C7E0
	mov	ax, 88h	;@2C7E2
	push	ax	;@2C7E5
	push	word ptr [bp-6]	;@2C7E6
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@2C7E9
	push	dx	;@2C7EE
	push	ax	;@2C7EF
	mov	es, word ptr ds:[83A2h]	;@2C7F0
	push	word ptr es:[di+8]	;@2C7F4
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@2C7F8
	push	dx	;@2C7FD
	push	ax	;@2C7FE
	push	di	;@2C7FF
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@2C800
	mov	di, ax	;@2C805
@@16:	push	di	;@2C807
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@2C808
	push	word ptr [bp-0Ah]	;@2C80D
	db	9Ah, 2Fh, 0, 20h, 3	; lcall 0x320, 0x2f	;@2C810
	mov	es, word ptr ds:[6644h]	;@2C815
	mov	word ptr es:[si+8], ax	;@2C819
	push	word ptr [bp-0Ah]	;@2C81D
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@2C820
@@17:	mov	es, word ptr ds:[6644h]	;@2C825
	push	es	;@2C829
	cmp	word ptr [bp-4], 38h	;@2C82A
	jne	@@18	;@2C82E
	mov	ax, 1	;@2C830
	jmp	short @@19	;@2C833
@@18:	xor	ax, ax	;@2C835
@@19:	pop	es	;@2C837
	mov	byte ptr es:[si+6], al	;@2C838
	mov	es, word ptr ds:[6644h]	;@2C83C
	mov	word ptr es:[si], 0	;@2C840
	cmp	word ptr [bp-2], 0	;@2C845
	jne	@@20	;@2C849
	les	bx, dword ptr [bp+8]	;@2C84B
	jmp	short @@21	;@2C84E
@@20:	mov	es, word ptr ds:[6644h]	;@2C850
	mov	bx, word ptr [bp-2]	;@2C854
@@21:	mov	word ptr es:[bx], si	;@2C857
	mov	word ptr [bp-2], si	;@2C85A
	mov	es, word ptr ds:[6644h]	;@2C85D
	cmp	word ptr es:[si+4], 0	;@2C861
	je	@@24	;@2C866
	les	bx, dword ptr [bp+8]	;@2C868
	mov	si, word ptr es:[bx]	;@2C86B
	jmp	short @@23	;@2C86E
@@22:	mov	es, word ptr ds:[6644h]	;@2C870
	mov	si, word ptr es:[si]	;@2C874
@@23:	mov	es, word ptr ds:[6644h]	;@2C877
	mov	ax, word ptr es:[si+4]	;@2C87B
	cmp	ax, word ptr [bp-8]	;@2C87F
	jne	@@22	;@2C882
	cmp	si, word ptr [bp-2]	;@2C884
	je	@@24	;@2C887
	mov	ax, 0ADh	;@2C889
	push	ax	;@2C88C
	push	word ptr [bp-8]	;@2C88D
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@2C890
@@24:	cmp	word ptr ds:[60DEh], 2	;@2C895
	je	@@28	;@2C89A
	cmp	word ptr ds:[60DEh], 9	;@2C89C
	jne	@@25	;@2C8A1
	mov	al, byte ptr ds:[64BCh]	;@2C8A3
	mov	ah, 0	;@2C8A6
	or	ax, ax	;@2C8A8
	jne	@@28	;@2C8AA
@@25:	cmp	word ptr ds:[60DEh], 8	;@2C8AC
	jne	@@26	;@2C8B1
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2C8B3
	cmp	word ptr ds:[60DEh], 2	;@2C8B8
	jne	@@28	;@2C8BD
	mov	ax, 0CDh	;@2C8BF
	push	ax	;@2C8C2
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2C8C3
	jmp	short @@28	;@2C8C8
@@26:	push	ds	;@2C8CA
	mov	ax, 659Eh	;@2C8CB
	push	ax	;@2C8CE
	db	9Ah, 25h, 0, 0B0h, 3	; lcall 0x3b0, 0x25	;@2C8CF
	or	al, al	;@2C8D4
	je	@@27	;@2C8D6
	mov	ax, 0CAh	;@2C8D8
	push	ax	;@2C8DB
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2C8DC
	jmp	short @@28	;@2C8E1
@@27:	cmp	word ptr ds:[60DEh], 9	;@2C8E3
	je	@@28	;@2C8E8
	mov	ax, 0E9h	;@2C8EA
	push	ax	;@2C8ED
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2C8EE
	mov	byte ptr ds:[6694h], 1	;@2C8F3
	mov	ax, 2	;@2C8F8
	push	ax	;@2C8FB
	db	9Ah, 20h, 0, 88h, 2	; lcall 0x288, 0x20	;@2C8FC
@@28:	push	ds	;@2C901
	mov	ax, 659Eh	;@2C902
	push	ax	;@2C905
	db	9Ah, 25h, 0, 0B0h, 3	; lcall 0x3b0, 0x25	;@2C906
	or	al, al	;@2C90B
	je	@@29	;@2C90D
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@2C90F
	cmp	word ptr ds:[847Ch], 67h	;@2C914
	je	@@29	;@2C919
	jmp	@@3	;@2C91B
@@29:	mov	es, word ptr ds:[6644h]	;@2C91E
	mov	bx, word ptr [bp-2]	;@2C922
	mov	word ptr es:[bx], 0	;@2C925
@@30:	cmp	word ptr ds:[60DEh], 9	;@2C92A
	jne	@@31	;@2C92F
	les	bx, dword ptr [bp+4]	;@2C931
	mov	byte ptr es:[bx], 1	;@2C934
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2C938
@@31:	cmp	word ptr ds:[60DEh], 2	;@2C93D
	je	@@32	;@2C942
	mov	ax, 0E9h	;@2C944
	push	ax	;@2C947
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2C948
	mov	byte ptr ds:[6694h], 1	;@2C94D
	mov	ax, 2	;@2C952
	push	ax	;@2C955
	db	9Ah, 20h, 0, 88h, 2	; lcall 0x288, 0x20	;@2C956
@@32:	cmp	word ptr ds:[60DEh], 2	;@2C95B
	jne	@@33	;@2C960
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2C962
@@33:	dec	word ptr ds:[614Ah]	;@2C967
	mov	es, word ptr ds:[7A46h]	;@2C96B
	mov	bx, word ptr ds:[65B4h]	;@2C96F
	mov	ax, word ptr es:[bx]	;@2C973
	mov	word ptr ds:[65B4h], ax	;@2C976
	mov	word ptr ds:[7A4Ch], 0	;@2C979
	mov	ax, word ptr [bp-1Ch]	;@2C97F
	mov	word ptr ds:[7A4Ah], ax	;@2C982
	pop	di	;@2C985
	pop	si	;@2C986
	mov	sp, bp	;@2C987
	pop	bp	;@2C989
	dec	bp	;@2C98A
	ret	8	;@2C98B
L2C98E:	push	bp	;@2C98E
	mov	bp, sp	;@2C98F
	sub	sp, 8	;@2C991
	push	si	;@2C994
	push	di	;@2C995
	mov	di, word ptr [bp+0Ah]	;@2C996
	mov	byte ptr [bp-5], 0	;@2C999
	mov	es, word ptr ds:[65B6h]	;@2C99D
	mov	bx, word ptr es:[di]	;@2C9A1
	test	byte ptr [bx+9EAh], 14h	;@2C9A4
	je	@@1	;@2C9A9
	test	byte ptr es:[di+0Dh], 80h	;@2C9AB
	je	@@1	;@2C9B0
	push	di	;@2C9B2
	db	9Ah, 0BBh, 0, 28h, 3	; lcall 0x328, 0xbb	;@2C9B3
	mov	di, ax	;@2C9B8
@@1:	mov	es, word ptr ds:[65B6h]	;@2C9BA
	cmp	word ptr es:[di], 12h	;@2C9BE
	jne	@@2	;@2C9C2
	mov	ax, 2	;@2C9C4
	jmp	short @@3	;@2C9C7
@@2:	mov	ax, 4	;@2C9C9
@@3:	mov	word ptr [bp-4], ax	;@2C9CC
	mov	al, byte ptr [bp+7]	;@2C9CF
	cbw	;@2C9D2
	mov	bx, ax	;@2C9D3
	cmp	bx, 0Bh	;@2C9D5
	jbe	@@4	;@2C9D8
	jmp	@@12	;@2C9DA
@@4:	shl	bx, 1	;@2C9DD
	jmp	word ptr cs:[bx+6C5h]	;@2C9DF
	mov	al, byte ptr [bp+7]	;@2C9E4
	cbw	;@2C9E7
	mov	word ptr [bp-4], ax	;@2C9E8
@@5:	mov	word ptr [bp-2], 0Dh	;@2C9EB
	jmp	short @@12	;@2C9F0
	mov	byte ptr [bp-5], 1	;@2C9F2
	mov	word ptr [bp-4], 0	;@2C9F6
	mov	word ptr [bp-2], 0Fh	;@2C9FB
	jmp	short @@12	;@2CA00
	mov	word ptr [bp-4], 0	;@2CA02
	mov	word ptr [bp-2], 0Eh	;@2CA07
	jmp	short @@12	;@2CA0C
	mov	byte ptr [bp-5], 1	;@2CA0E
	mov	word ptr [bp-4], 0	;@2CA12
	mov	word ptr [bp-2], 10h	;@2CA17
	jmp	short @@12	;@2CA1C
	mov	byte ptr [bp-5], 1	;@2CA1E
	jmp	@@5	;@2CA22
	mov	es, word ptr ds:[65B6h]	;@2CA24
	cmp	word ptr es:[di], 12h	;@2CA28
	jne	@@9	;@2CA2C
	mov	al, byte ptr es:[di+0Ch]	;@2CA2E
	mov	ah, 0	;@2CA32
	mov	word ptr [bp-8], ax	;@2CA34
	cmp	byte ptr ds:[79EDh], 0	;@2CA37
	jne	@@6	;@2CA3C
	test	word ptr [bp-8], 1	;@2CA3E
	je	@@7	;@2CA43
@@6:	mov	ax, 0Fh	;@2CA45
	jmp	short @@8	;@2CA48
@@7:	mov	ax, 0Dh	;@2CA4A
@@8:	mov	word ptr [bp-2], ax	;@2CA4D
	jmp	short @@12	;@2CA50
@@9:	cmp	byte ptr ds:[79EEh], 0	;@2CA52
	je	@@10	;@2CA57
	mov	ax, 0Fh	;@2CA59
	jmp	short @@11	;@2CA5C
@@10:	mov	ax, 0Dh	;@2CA5E
@@11:	mov	word ptr [bp-2], ax	;@2CA61
@@12:	push	word ptr [bp-2]	;@2CA64
	db	9Ah, 2Fh, 0, 28h, 3	; lcall 0x328, 0x2f	;@2CA67
	mov	si, ax	;@2CA6C
	mov	es, word ptr ds:[65B6h]	;@2CA6E
	mov	bx, word ptr es:[di]	;@2CA72
	test	byte ptr [bx+9EAh], 14h	;@2CA75
	je	@@13	;@2CA7A
	test	byte ptr es:[di+2], 20h	;@2CA7C
	je	@@13	;@2CA81
	mov	ax, 124h	;@2CA83
	push	ax	;@2CA86
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2CA87
@@13:	cmp	word ptr ds:[60DEh], 1Bh	;@2CA8C
	jne	@@15	;@2CA91
	mov	al, byte ptr ds:[64BCh]	;@2CA93
	mov	ah, 0	;@2CA96
	or	ax, ax	;@2CA98
	jne	@@14	;@2CA9A
	mov	ax, 0F2h	;@2CA9C
	push	ax	;@2CA9F
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2CAA0
	jmp	short @@15	;@2CAA5
@@14:	mov	es, word ptr ds:[65B6h]	;@2CAA7
	or	byte ptr es:[si+2], 20h	;@2CAAB
	cmp	word ptr es:[di], 0Ch	;@2CAB0
	jne	@@15	;@2CAB4
	mov	ax, 126h	;@2CAB6
	push	ax	;@2CAB9
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@2CABA
	pop	cx	;@2CABF
@@15:	cmp	byte ptr [bp-5], 0	;@2CAC0
	je	@@16	;@2CAC4
	mov	es, word ptr ds:[65B6h]	;@2CAC6
	or	byte ptr es:[si+2], 80h	;@2CACA
@@16:	mov	es, word ptr ds:[65B6h]	;@2CACF
	mov	word ptr es:[si+7], di	;@2CAD3
	mov	word ptr es:[si+9], 0	;@2CAD7
	mov	al, byte ptr [bp-4]	;@2CADD
	or	al, 80h	;@2CAE0
	mov	byte ptr es:[si+0Dh], al	;@2CAE2
	mov	word ptr es:[si+0Bh], 0	;@2CAE6
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2CAEC
	cmp	word ptr ds:[60DEh], 34h	;@2CAF1
	jne	@@18	;@2CAF6
	cmp	word ptr [bp-2], 0Dh	;@2CAF8
	jne	@@17	;@2CAFC
	db	9Ah, 25h, 0, 50h, 3	; lcall 0x350, 0x25	;@2CAFE
	mov	es, word ptr ds:[65B6h]	;@2CB03
	mov	word ptr es:[si+9], ax	;@2CB07
	mov	byte ptr ds:[637Ch], 0	;@2CB0B
@@17:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2CB10
@@18:	cmp	word ptr ds:[60DEh], 4Ah	;@2CB15
	je	@@24	;@2CB1A
	cmp	word ptr ds:[60DEh], 4Bh	;@2CB1C
	jne	@@25	;@2CB21
	jmp	short @@24	;@2CB23
@@19:	cmp	word ptr ds:[60DEh], 4Ah	;@2CB25
	jne	@@21	;@2CB2A
	mov	es, word ptr ds:[65B6h]	;@2CB2C
	test	byte ptr es:[si+2], 1	;@2CB30
	je	@@20	;@2CB35
	mov	ax, 0AFh	;@2CB37
	push	ax	;@2CB3A
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2CB3B
@@20:	mov	es, word ptr ds:[65B6h]	;@2CB40
	or	byte ptr es:[si+2], 1	;@2CB44
	jmp	short @@23	;@2CB49
@@21:	mov	es, word ptr ds:[65B6h]	;@2CB4B
	test	byte ptr es:[si+2], 2	;@2CB4F
	je	@@22	;@2CB54
	mov	ax, 0AFh	;@2CB56
	push	ax	;@2CB59
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2CB5A
@@22:	mov	es, word ptr ds:[65B6h]	;@2CB5F
	or	byte ptr es:[si+2], 2	;@2CB63
@@23:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2CB68
@@24:	cmp	word ptr ds:[60DEh], 4Ah	;@2CB6D
	je	@@19	;@2CB72
	cmp	word ptr ds:[60DEh], 4Bh	;@2CB74
	je	@@19	;@2CB79
@@25:	mov	ax, si	;@2CB7B
	pop	di	;@2CB7D
	pop	si	;@2CB7E
	mov	sp, bp	;@2CB7F
	pop	bp	;@2CB81
	retf	6	;@2CB82
	db	64h, 5, 24h, 5, 24h, 5, 24h, 5, 24h, 5, 24h, 5, 24h, 5, 42h, 5	;@2CB85
	db	5Eh, 5, 32h, 5, 4Eh, 5, 24h, 5
PARSE_ARRAY_DECLARATOR:	inc	bp	;@2CB9D
	push	bp	;@2CB9E
	mov	bp, sp	;@2CB9F
	sub	sp, 8	;@2CBA1
	push	si	;@2CBA4
	push	di	;@2CBA5
	mov	si, word ptr [bp+8]	;@2CBA6
	mov	es, word ptr ds:[65B6h]	;@2CBA9
	mov	bx, word ptr es:[si]	;@2CBAD
	test	byte ptr [bx+9EAh], 14h	;@2CBB0
	je	@@1	;@2CBB5
	test	byte ptr es:[si+2], 20h	;@2CBB7
	je	@@1	;@2CBBC
	mov	ax, 125h	;@2CBBE
	push	ax	;@2CBC1
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2CBC2
@@1:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2CBC7
	mov	byte ptr [bp-5], 0	;@2CBCC
	cmp	word ptr ds:[60DEh], 4	;@2CBD0
	jne	@@2	;@2CBD5
	mov	word ptr [bp-2], 0	;@2CBD7
	mov	word ptr [bp-4], 0	;@2CBDC
	jmp	short @@6	;@2CBE1
@@2:	cmp	byte ptr [bp+0Ah], 0	;@2CBE3
	je	@@3	;@2CBE7
	mov	ax, 4	;@2CBE9
	push	ax	;@2CBEC
	db	9Ah, 25h, 0, 0D0h, 2	; lcall 0x2d0, 0x25	;@2CBED
	mov	word ptr [bp-8], ax	;@2CBF2
	mov	byte ptr [bp-5], 1	;@2CBF5
	jmp	short @@6	;@2CBF9
@@3:	mov	ax, 4	;@2CBFB
	push	ax	;@2CBFE
	push	ss	;@2CBFF
	lea	ax, [bp-4]	;@2CC00
	push	ax	;@2CC03
	db	9Ah, 2Fh, 0, 0B0h, 3	; lcall 0x3b0, 0x2f	;@2CC04
	cmp	word ptr [bp-2], 0	;@2CC09
	jl	@@5	;@2CC0D
	jne	@@4	;@2CC0F
	cmp	word ptr [bp-4], 0	;@2CC11
	jb	@@5	;@2CC15
@@4:	mov	ax, word ptr [bp-4]	;@2CC17
	or	ax, word ptr [bp-2]	;@2CC1A
	jne	@@6	;@2CC1D
	cmp	byte ptr ds:[64BCh], 0	;@2CC1F
	je	@@6	;@2CC24
@@5:	mov	ax, 6Bh	;@2CC26
	push	ax	;@2CC29
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2CC2A
	mov	word ptr [bp-2], 0	;@2CC2F
	mov	word ptr [bp-4], 1	;@2CC34
@@6:	cmp	word ptr ds:[60DEh], 4	;@2CC39
	jne	@@7	;@2CC3E
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2CC40
	jmp	short @@8	;@2CC45
@@7:	mov	ax, 0E5h	;@2CC47
	push	ax	;@2CC4A
	push	ds	;@2CC4B
	mov	ax, 0FA2h	;@2CC4C
	push	ax	;@2CC4F
	xor	ax, ax	;@2CC50
	xor	dx, dx	;@2CC52
	push	ax	;@2CC54
	push	dx	;@2CC55
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@2CC56
@@8:	cmp	word ptr ds:[60DEh], 3	;@2CC5B
	jne	@@9	;@2CC60
	mov	al, 0	;@2CC62
	push	ax	;@2CC64
	push	si	;@2CC65
	lea	ax, [bp+4]	;@2CC66
	mov	dx, ss	;@2CC69
	mov	cx, 4	;@2CC6B
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@2CC6E
	call	PARSE_ARRAY_DECLARATOR	;@2CC73
	jmp	short @@10	;@2CC76
@@9:	cmp	word ptr ds:[60DEh], 1	;@2CC78
	jne	@@11	;@2CC7D
	mov	al, byte ptr [bp+0Ah]	;@2CC7F
	mov	ah, 0	;@2CC82
	or	ax, ax	;@2CC84
	jne	@@11	;@2CC86
	push	si	;@2CC88
	lea	ax, [bp+4]	;@2CC89
	mov	dx, ss	;@2CC8C
	mov	cx, 4	;@2CC8E
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@2CC91
	nop	;@2CC96
	push	cs	;@2CC97
	call	L2CD1C	;@2CC98
@@10:	mov	si, ax	;@2CC9B
@@11:	mov	ax, 11h	;@2CC9D
	push	ax	;@2CCA0
	db	9Ah, 2Fh, 0, 28h, 3	; lcall 0x328, 0x2f	;@2CCA1
	mov	di, ax	;@2CCA6
	mov	es, word ptr ds:[65B6h]	;@2CCA8
	mov	word ptr es:[di+7], si	;@2CCAC
	cmp	byte ptr [bp-5], 0	;@2CCB0
	je	@@12	;@2CCB4
	or	byte ptr es:[di+2], 20h	;@2CCB6
	mov	ax, word ptr [bp-8]	;@2CCBB
	mov	word ptr es:[di+0Dh], ax	;@2CCBE
	mov	word ptr es:[di+0Bh], 0	;@2CCC2
	mov	word ptr es:[di+9], 0	;@2CCC8
	jmp	short @@13	;@2CCCE
@@12:	mov	es, word ptr ds:[65B6h]	;@2CCD0
	mov	ax, word ptr [bp-2]	;@2CCD4
	mov	dx, word ptr [bp-4]	;@2CCD7
	mov	word ptr es:[di+0Bh], ax	;@2CCDA
	mov	word ptr es:[di+9], dx	;@2CCDE
@@13:	cmp	byte ptr [bp+5], 0Ah	;@2CCE2
	jne	@@14	;@2CCE6
	mov	es, word ptr ds:[65B6h]	;@2CCE8
	or	byte ptr es:[di+2], 40h	;@2CCEC
@@14:	mov	es, word ptr ds:[65B6h]	;@2CCF1
	test	byte ptr es:[si+2], 4	;@2CCF5
	je	@@15	;@2CCFA
	or	byte ptr es:[di+2], 4	;@2CCFC
@@15:	mov	es, word ptr ds:[65B6h]	;@2CD01
	test	byte ptr es:[si+2], 8	;@2CD05
	je	@@16	;@2CD0A
	or	byte ptr es:[di+2], 8	;@2CD0C
@@16:	mov	ax, di	;@2CD11
	pop	di	;@2CD13
	pop	si	;@2CD14
	mov	sp, bp	;@2CD15
	pop	bp	;@2CD17
	dec	bp	;@2CD18
	ret	8	;@2CD19
L2CD1C:	push	bp	;@2CD1C
	mov	bp, sp	;@2CD1D
	sub	sp, 8	;@2CD1F
	push	si	;@2CD22
	push	di	;@2CD23
	mov	di, word ptr [bp+0Ah]	;@2CD24
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2CD27
	mov	word ptr [bp-2], 0	;@2CD2C
	mov	byte ptr [bp-3], 0	;@2CD31
	mov	byte ptr [bp-4], 0	;@2CD35
	mov	byte ptr [bp-5], 0	;@2CD39
	cmp	byte ptr ds:[64BCh], 0	;@2CD3D
	je	@@1	;@2CD42
	cmp	word ptr ds:[60DEh], 9	;@2CD44
	jne	@@1	;@2CD49
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@2CD4B
	cmp	word ptr ds:[847Ch], 2	;@2CD50
	jne	@@1	;@2CD55
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2CD57
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2CD5C
	mov	byte ptr [bp-3], 1	;@2CD61
	jmp	short @@5	;@2CD65
@@1:	mov	al, byte ptr ds:[64BCh]	;@2CD67
	mov	ah, 0	;@2CD6A
	or	ax, ax	;@2CD6C
	jne	@@2	;@2CD6E
	cmp	word ptr ds:[60DEh], 2	;@2CD70
	jne	@@2	;@2CD75
	mov	byte ptr [bp-4], 1	;@2CD77
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2CD7B
	jmp	short @@5	;@2CD80
@@2:	cmp	word ptr ds:[60DEh], 31h	;@2CD82
	jne	@@4	;@2CD87
	push	word ptr ds:[65A7h]	;@2CD89
	db	9Ah, 2Ah, 0, 0B0h, 3	; lcall 0x3b0, 0x2a	;@2CD8D
	or	ax, ax	;@2CD92
	jne	@@4	;@2CD94
	cmp	byte ptr ds:[64BCh], 0	;@2CD96
	je	@@3	;@2CD9B
	mov	ax, 15Bh	;@2CD9D
	push	ax	;@2CDA0
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2CDA1
@@3:	call	PARSE_OLD_STYLE_PARAMS	;@2CDA6
	mov	word ptr [bp-2], ax	;@2CDA9
	mov	byte ptr [bp-5], 1	;@2CDAC
	jmp	short @@5	;@2CDB0
@@4:	push	ss	;@2CDB2
	lea	ax, [bp-2]	;@2CDB3
	push	ax	;@2CDB6
	push	ss	;@2CDB7
	lea	ax, [bp-3]	;@2CDB8
	push	ax	;@2CDBB
	call	PARSE_PARAM_LIST	;@2CDBC
@@5:	cmp	word ptr ds:[60DEh], 3	;@2CDBF
	jne	@@6	;@2CDC4
	mov	al, 0	;@2CDC6
	push	ax	;@2CDC8
	push	di	;@2CDC9
	lea	ax, [bp+6]	;@2CDCA
	mov	dx, ss	;@2CDCD
	mov	cx, 4	;@2CDCF
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@2CDD2
	call	PARSE_ARRAY_DECLARATOR	;@2CDD7
	jmp	short @@7	;@2CDDA
@@6:	cmp	word ptr ds:[60DEh], 1	;@2CDDC
	jne	@@8	;@2CDE1
	push	di	;@2CDE3
	lea	ax, [bp+6]	;@2CDE4
	mov	dx, ss	;@2CDE7
	mov	cx, 4	;@2CDE9
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@2CDEC
	push	cs	;@2CDF1
	call	L2CD1C	;@2CDF2
@@7:	mov	di, ax	;@2CDF5
@@8:	mov	ax, 12h	;@2CDF7
	push	ax	;@2CDFA
	db	9Ah, 2Fh, 0, 28h, 3	; lcall 0x328, 0x2f	;@2CDFB
	mov	si, ax	;@2CE00
	mov	es, word ptr ds:[65B6h]	;@2CE02
	mov	word ptr es:[si+7], di	;@2CE06
	mov	ax, word ptr [bp-2]	;@2CE0A
	mov	word ptr es:[si+9], ax	;@2CE0D
	mov	al, byte ptr [bp+8]	;@2CE11
	cbw	;@2CE14
	mov	word ptr [bp-8], ax	;@2CE15
	mov	al, byte ptr [bp+7]	;@2CE18
	cbw	;@2CE1B
	mov	bx, ax	;@2CE1C
	cmp	bx, 0Bh	;@2CE1E
	db	77h, 45h	; ja @@13	;@2CE21
	shl	bx, 1	;@2CE23
	jmp	word ptr cs:[bx+0A39h]	;@2CE25
	cmp	byte ptr ds:[170Fh], 5	;@2CE2A
	db	75h, 7	; jne @@9	;@2CE2F
	db	81h, 4Eh, 0F8h, 3, 0	; or word ptr [bp-8], 3	;@2CE31
	db	0EBh, 30h	; jmp short @@13	;@2CE36
@@9:	cmp	byte ptr ds:[79EDh], 0	;@2CE38
	je	@@10	;@2CE3D
	mov	ax, 1	;@2CE3F
	jmp	short @@11	;@2CE42
@@10:	mov	ax, 40h	;@2CE44
@@11:	or	word ptr [bp-8], ax	;@2CE47
	db	0EBh, 1Ch	; jmp short @@13	;@2CE4A
	db	81h, 4Eh, 0F8h, 40h, 0	; or word ptr [bp-8], 40h	;@2CE4C
	db	0EBh, 0Ch	; jmp short @@12	;@2CE51
	db	81h, 4Eh, 0F8h, 1, 0	; or word ptr [bp-8], 1	;@2CE53
	db	0EBh, 5	; jmp short @@12	;@2CE58
	db	81h, 4Eh, 0F8h, 3, 0	; or word ptr [bp-8], 3	;@2CE5A
@@12:	db	8Eh, 6, 0B6h, 65h	; mov es, word ptr ds:[65B6h]	;@2CE5F
	or	byte ptr es:[si+2], 80h	;@2CE63
@@13:	cmp	byte ptr [bp+6], 0	;@2CE68
	je	@@14	;@2CE6C
	mov	al, byte ptr [bp+6]	;@2CE6E
	jmp	short @@15	;@2CE71
@@14:	mov	al, byte ptr ds:[60D8h]	;@2CE73
@@15:	mov	es, word ptr ds:[65B6h]	;@2CE76
	mov	byte ptr es:[si+0Bh], al	;@2CE7A
	cmp	byte ptr [bp+6], 4	;@2CE7E
	db	75h, 0Ah	; jne @@16	;@2CE82
	db	81h, 66h, 0F8h, 0BFh, 0FFh	; and word ptr [bp-8], 0FFBFh	;@2CE84
	db	81h, 4Eh, 0F8h, 3, 0	; or word ptr [bp-8], 3	;@2CE89
@@16:	cmp	byte ptr [bp-4], 0	;@2CE8E
	db	74h, 5	; je @@17	;@2CE92
	db	81h, 4Eh, 0F8h, 8, 0	; or word ptr [bp-8], 8	;@2CE94
@@17:	db	80h, 7Eh, 0FBh, 0	; cmp byte ptr [bp-5], 0	;@2CE99
	je	@@18	;@2CE9D
	mov	es, word ptr ds:[65B6h]	;@2CE9F
	or	byte ptr es:[si+2], 40h	;@2CEA3
@@18:	cmp	byte ptr [bp-3], 0	;@2CEA8
	db	74h, 5	; je @@19	;@2CEAC
	db	81h, 4Eh, 0F8h, 4, 0	; or word ptr [bp-8], 4	;@2CEAE
@@19:	db	80h, 3Eh, 0BCh, 64h, 0	; cmp byte ptr ds:[64BCh], 0	;@2CEB3
	je	@@24	;@2CEB8
	jmp	short @@23	;@2CEBA
@@20:	cmp	word ptr ds:[60DEh], 4Ah	;@2CEBC
	jne	@@21	;@2CEC1
	mov	al, 1	;@2CEC3
	jmp	short @@22	;@2CEC5
@@21:	mov	al, 2	;@2CEC7
@@22:	mov	es, word ptr ds:[65B6h]	;@2CEC9
	or	byte ptr es:[si+2], al	;@2CECD
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2CED1
@@23:	cmp	word ptr ds:[60DEh], 4Ah	;@2CED6
	je	@@20	;@2CEDB
	cmp	word ptr ds:[60DEh], 4Bh	;@2CEDD
	je	@@20	;@2CEE2
@@24:	mov	es, word ptr ds:[65B6h]	;@2CEE4
	mov	al, byte ptr [bp-8]	;@2CEE8
	mov	byte ptr es:[si+0Ch], al	;@2CEEB
	mov	ax, si	;@2CEEF
	pop	di	;@2CEF1
	pop	si	;@2CEF2
	mov	sp, bp	;@2CEF3
	pop	bp	;@2CEF5
	retf	6	;@2CEF6
	db	6Ah, 9, 0A8h, 9, 0A8h, 9, 0A8h, 9, 0A8h, 9, 0A8h, 9, 0A8h, 9, 0A8h	;@2CEF9
	db	9, 8Ch, 9, 93h, 9, 9Ah, 9, 6Ah, 9
ATTACH_DECLARATOR_BASE:	inc	bp	;@2CF11
	push	bp	;@2CF12
	mov	bp, sp	;@2CF13
	sub	sp, 4	;@2CF15
	push	si	;@2CF18
	push	di	;@2CF19
	mov	di, word ptr [bp+6]	;@2CF1A
	mov	si, word ptr [bp+4]	;@2CF1D
	or	di, di	;@2CF20
	jne	@@1	;@2CF22
	mov	ax, si	;@2CF24
	jmp	@@26	;@2CF26
@@1:	push	si	;@2CF29
	db	9Ah, 0BBh, 0, 28h, 3	; lcall 0x328, 0xbb	;@2CF2A
	mov	si, ax	;@2CF2F
	mov	word ptr [bp-4], di	;@2CF31
@@2:	mov	es, word ptr ds:[65B6h]	;@2CF34
	mov	bx, word ptr es:[di]	;@2CF38
	sub	bx, 0Dh	;@2CF3B
	cmp	bx, 5	;@2CF3E
	ja	@@4	;@2CF41
	shl	bx, 1	;@2CF43
	jmp	word ptr cs:[bx+0CDCh]	;@2CF45
	mov	es, word ptr ds:[65B6h]	;@2CF4A
	mov	ax, word ptr es:[di+7]	;@2CF4E
	mov	word ptr [bp-2], ax	;@2CF52
	and	byte ptr es:[di+0Dh], 7Fh	;@2CF55
	jmp	short @@5	;@2CF5A
	jmp	short @@3	;@2CF5C
@@3:	mov	es, word ptr ds:[65B6h]	;@2CF5E
	mov	ax, word ptr es:[di+7]	;@2CF62
	mov	word ptr [bp-2], ax	;@2CF66
	jmp	short @@5	;@2CF69
@@4:	mov	word ptr [bp-2], 0	;@2CF6B
@@5:	cmp	word ptr [bp-2], 0	;@2CF70
	je	@@6	;@2CF74
	mov	di, word ptr [bp-2]	;@2CF76
@@6:	cmp	word ptr [bp-2], 0	;@2CF79
	jne	@@2	;@2CF7D
	mov	es, word ptr ds:[65B6h]	;@2CF7F
	mov	bx, word ptr es:[di]	;@2CF83
	sub	bx, 0Dh	;@2CF86
	cmp	bx, 5	;@2CF89
	jbe	@@7	;@2CF8C
	jmp	@@25	;@2CF8E
@@7:	shl	bx, 1	;@2CF91
	jmp	word ptr cs:[bx+0CD0h]	;@2CF93
	mov	es, word ptr ds:[65B6h]	;@2CF98
	mov	word ptr es:[di+7], si	;@2CF9C
	cmp	byte ptr ds:[64BCh], 0	;@2CFA0
	je	@@8	;@2CFA5
	cmp	word ptr es:[si+3], 0	;@2CFA7
	jne	@@9	;@2CFAC
@@8:	mov	es, word ptr ds:[65B6h]	;@2CFAE
	cmp	word ptr es:[si], 12h	;@2CFB2
	je	@@9	;@2CFB6
	jmp	@@25	;@2CFB8
@@9:	mov	ax, 31h	;@2CFBB
	push	ax	;@2CFBE
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2CFBF
	jmp	@@25	;@2CFC4
	mov	es, word ptr ds:[65B6h]	;@2CFC7
	mov	word ptr es:[di+7], si	;@2CFCB
	mov	bx, word ptr es:[si]	;@2CFCF
	test	byte ptr [bx+9EAh], 14h	;@2CFD2
	je	@@10	;@2CFD7
	test	byte ptr es:[si+2], 20h	;@2CFD9
	je	@@10	;@2CFDE
	mov	ax, 124h	;@2CFE0
	push	ax	;@2CFE3
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2CFE4
@@10:	cmp	byte ptr ds:[64BCh], 0	;@2CFE9
	je	@@12	;@2CFEE
	mov	es, word ptr ds:[65B6h]	;@2CFF0
	cmp	word ptr es:[di+0Bh], 0	;@2CFF4
	je	@@12	;@2CFF9
	cmp	word ptr es:[si+3], 0	;@2CFFB
	jne	@@11	;@2D000
	push	si	;@2D002
	db	9Ah, 5Ch, 0, 28h, 3	; lcall 0x328, 0x5c	;@2D003
	mov	si, ax	;@2D008
	mov	es, word ptr ds:[65B6h]	;@2D00A
	mov	word ptr es:[di+7], si	;@2D00E
	mov	ax, word ptr es:[di+0Bh]	;@2D012
	mov	word ptr es:[si+3], ax	;@2D016
	cmp	word ptr es:[si], 12h	;@2D01A
	jne	@@12	;@2D01E
	push	word ptr es:[di+0Bh]	;@2D020
	push	si	;@2D024
	db	9Ah, 8Eh, 0, 38h, 2	; lcall 0x238, 0x8e	;@2D025
	jmp	short @@12	;@2D02A
@@11:	mov	ax, 0BEh	;@2D02C
	push	ax	;@2D02F
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2D030
@@12:	cmp	byte ptr ds:[64BCh], 0	;@2D035
	je	@@13	;@2D03A
	mov	es, word ptr ds:[65B6h]	;@2D03C
	cmp	word ptr es:[si+3], 0	;@2D040
	je	@@13	;@2D045
	mov	byte ptr es:[di+0Dh], 0Bh	;@2D047
	jmp	@@25	;@2D04C
@@13:	mov	es, word ptr ds:[65B6h]	;@2D04F
	cmp	word ptr es:[si], 12h	;@2D053
	je	@@14	;@2D057
	jmp	@@25	;@2D059
@@14:	mov	byte ptr es:[di+0Dh], 2	;@2D05C
	test	byte ptr es:[di+2], 80h	;@2D061
	je	@@16	;@2D066
	mov	al, byte ptr es:[si+2]	;@2D068
	mov	ah, 0	;@2D06C
	test	ax, 80h	;@2D06E
	je	@@15	;@2D071
	jmp	@@25	;@2D073
@@15:	and	byte ptr es:[si+0Ch], 0FEh	;@2D076
	or	byte ptr es:[si+0Ch], 40h	;@2D07B
	jmp	@@25	;@2D080
@@16:	mov	es, word ptr ds:[65B6h]	;@2D083
	test	byte ptr es:[si+0Ch], 1	;@2D087
	jne	@@17	;@2D08C
	jmp	@@25	;@2D08E
@@17:	mov	word ptr es:[di], 0Fh	;@2D091
	jmp	@@25	;@2D096
	mov	es, word ptr ds:[65B6h]	;@2D099
	mov	word ptr es:[di+7], si	;@2D09D
	mov	bx, word ptr es:[si]	;@2D0A1
	test	byte ptr [bx+9EAh], 14h	;@2D0A4
	je	@@18	;@2D0A9
	test	byte ptr es:[si+2], 20h	;@2D0AB
	je	@@18	;@2D0B0
	mov	ax, 124h	;@2D0B2
	push	ax	;@2D0B5
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2D0B6
@@18:	cmp	byte ptr ds:[64BCh], 0	;@2D0BB
	je	@@20	;@2D0C0
	mov	es, word ptr ds:[65B6h]	;@2D0C2
	cmp	word ptr es:[si+3], 0	;@2D0C6
	je	@@20	;@2D0CB
	test	byte ptr es:[di+2], 80h	;@2D0CD
	je	@@19	;@2D0D2
	mov	ax, 31h	;@2D0D4
	push	ax	;@2D0D7
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2D0D8
@@19:	mov	es, word ptr ds:[65B6h]	;@2D0DD
	mov	byte ptr es:[di+0Dh], 0Bh	;@2D0E1
	mov	word ptr es:[di], 0Dh	;@2D0E6
	jmp	@@25	;@2D0EB
@@20:	mov	es, word ptr ds:[65B6h]	;@2D0EE
	cmp	word ptr es:[si], 12h	;@2D0F2
	je	@@21	;@2D0F6
	jmp	@@25	;@2D0F8
@@21:	test	byte ptr es:[di+2], 80h	;@2D0FB
	je	@@22	;@2D100
	mov	al, byte ptr es:[si+2]	;@2D102
	mov	ah, 0	;@2D106
	test	ax, 80h	;@2D108
	jne	@@25	;@2D10B
	and	byte ptr es:[si+0Ch], 0BFh	;@2D10D
	or	byte ptr es:[si+0Ch], 1	;@2D112
	jmp	short @@25	;@2D117
@@22:	mov	es, word ptr ds:[65B6h]	;@2D119
	test	byte ptr es:[si+0Ch], 40h	;@2D11D
	je	@@25	;@2D122
	mov	word ptr es:[di], 0Dh	;@2D124
	mov	byte ptr es:[di+0Dh], 2	;@2D129
	jmp	short @@25	;@2D12E
	mov	es, word ptr ds:[65B6h]	;@2D130
	mov	word ptr es:[di+7], si	;@2D134
	mov	bx, word ptr es:[si]	;@2D138
	test	byte ptr [bx+9EAh], 14h	;@2D13B
	je	@@23	;@2D140
	test	byte ptr es:[si+2], 20h	;@2D142
	je	@@23	;@2D147
	mov	ax, 125h	;@2D149
	push	ax	;@2D14C
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2D14D
@@23:	mov	es, word ptr ds:[65B6h]	;@2D152
	mov	al, byte ptr es:[si+2]	;@2D156
	and	al, 0Ch	;@2D15A
	or	byte ptr es:[di+2], al	;@2D15C
	push	di	;@2D160
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@2D161
	or	dx, dx	;@2D166
	jl	@@25	;@2D168
	jg	@@24	;@2D16A
	cmp	ax, 0FFFFh	;@2D16C
	jbe	@@25	;@2D16F
@@24:	mov	es, word ptr ds:[65B6h]	;@2D171
	or	byte ptr es:[di+2], 40h	;@2D175
	jmp	short @@25	;@2D17A
	mov	es, word ptr ds:[65B6h]	;@2D17C
	mov	word ptr es:[di+7], si	;@2D180
@@25:	mov	ax, word ptr [bp-4]	;@2D184
@@26:	pop	di	;@2D187
	pop	si	;@2D188
	mov	sp, bp	;@2D189
	pop	bp	;@2D18B
	dec	bp	;@2D18C
	ret	4	;@2D18D
	db	7, 0Bh, 0D8h, 0Ah, 0D9h, 0Bh, 0D9h, 0Bh, 70h, 0Ch, 0BCh, 0Ch	;@2D190
	db	8Ah, 0Ah, 8Ah, 0Ah, 8Ah, 0Ah, 8Ah, 0Ah, 9Ch, 0Ah, 9Eh, 0Ah	;@2D19C
L2D1A8:	push	bp	;@2D1A8
	mov	bp, sp	;@2D1A9
	sub	sp, 0Ah	;@2D1AB
	lea	ax, [bp-4]	;@2D1AE
	push	ss	;@2D1B1
	push	ax	;@2D1B2
	lea	ax, [bp+6]	;@2D1B3
	push	ss	;@2D1B6
	push	ax	;@2D1B7
	mov	cx, 3	;@2D1B8
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2D1BB
@@1:	xor	ax, ax	;@2D1C0
	mov	word ptr [bp-6], ax	;@2D1C2
	mov	word ptr [bp-8], ax	;@2D1C5
	mov	word ptr [bp-0Ah], ax	;@2D1C8
	mov	bx, word ptr ds:[60DEh]	;@2D1CB
	sub	bx, 46h	;@2D1CF
	cmp	bx, 10h	;@2D1D2
	ja	@@2	;@2D1D5
	shl	bx, 1	;@2D1D7
	jmp	word ptr cs:[bx+0E27h]	;@2D1D9
	mov	word ptr [bp-8], 1	;@2D1DE
	jmp	@@4	;@2D1E3
	mov	word ptr [bp-8], 2	;@2D1E6
	jmp	@@4	;@2D1EB
	mov	word ptr [bp-8], 4	;@2D1EE
	jmp	@@4	;@2D1F3
	mov	word ptr [bp-0Ah], 2	;@2D1F6
	jmp	short @@4	;@2D1FB
	mov	word ptr [bp-0Ah], 80h	;@2D1FD
	jmp	short @@4	;@2D202
	mov	word ptr [bp-0Ah], 10h	;@2D204
	jmp	short @@4	;@2D209
	mov	word ptr [bp-6], 2	;@2D20B
	jmp	short @@4	;@2D210
	mov	word ptr [bp-6], 4	;@2D212
	jmp	short @@4	;@2D217
	mov	word ptr [bp-6], 1	;@2D219
	jmp	short @@4	;@2D21E
	mov	word ptr [bp-6], 3	;@2D220
	jmp	short @@4	;@2D225
	mov	word ptr [bp-6], 7	;@2D227
	jmp	short @@4	;@2D22C
	mov	word ptr [bp-6], 8	;@2D22E
	jmp	short @@4	;@2D233
	mov	word ptr [bp-6], 9	;@2D235
	jmp	short @@4	;@2D23A
	mov	word ptr [bp-6], 0Ah	;@2D23C
	jmp	short @@4	;@2D241
@@2:	cmp	byte ptr [bp-4], 0	;@2D243
	je	@@3	;@2D247
	cmp	byte ptr [bp-3], 3	;@2D249
	jg	@@3	;@2D24D
	cmp	byte ptr [bp-3], 2	;@2D24F
	jl	@@3	;@2D253
	mov	ax, 31h	;@2D255
	push	ax	;@2D258
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2D259
@@3:	push	word ptr [bp+0Ch]	;@2D25E
	push	word ptr [bp+0Ah]	;@2D261
	lea	ax, [bp-4]	;@2D264
	push	ss	;@2D267
	push	ax	;@2D268
	mov	cx, 3	;@2D269
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2D26C
	mov	ax, word ptr [bp+0Ah]	;@2D271
	jmp	short @@11	;@2D274
@@4:	mov	al, byte ptr [bp-2]	;@2D276
	cbw	;@2D279
	test	word ptr [bp-0Ah], ax	;@2D27A
	je	@@5	;@2D27D
	mov	ax, 31h	;@2D27F
	push	ax	;@2D282
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2D283
@@5:	mov	al, byte ptr [bp-0Ah]	;@2D288
	or	byte ptr [bp-2], al	;@2D28B
	cmp	word ptr [bp-8], 0	;@2D28E
	je	@@8	;@2D292
	cmp	byte ptr [bp-4], 0	;@2D294
	je	@@6	;@2D298
	mov	ax, 31h	;@2D29A
	push	ax	;@2D29D
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2D29E
@@6:	cmp	word ptr [bp-8], 4	;@2D2A3
	jne	@@7	;@2D2A7
	cmp	byte ptr [bp-3], 8	;@2D2A9
	jne	@@7	;@2D2AD
	mov	ax, 31h	;@2D2AF
	push	ax	;@2D2B2
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2D2B3
@@7:	mov	al, byte ptr [bp-8]	;@2D2B8
	mov	byte ptr [bp-4], al	;@2D2BB
@@8:	cmp	word ptr [bp-6], 0	;@2D2BE
	je	@@10	;@2D2C2
	cmp	byte ptr [bp-3], 0	;@2D2C4
	je	@@9	;@2D2C8
	mov	ax, 31h	;@2D2CA
	push	ax	;@2D2CD
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2D2CE
@@9:	mov	al, byte ptr [bp-6]	;@2D2D3
	mov	byte ptr [bp-3], al	;@2D2D6
@@10:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2D2D9
	jmp	@@1	;@2D2DE
@@11:	mov	sp, bp	;@2D2E1
	pop	bp	;@2D2E3
	retf	8	;@2D2E4
	db	2Eh, 0Dh, 26h, 0Dh, 1Eh, 0Dh, 83h, 0Dh, 83h, 0Dh, 83h, 0Dh, 36h	;@2D2E7
	db	0Dh, 44h, 0Dh, 3Dh, 0Dh, 6Eh, 0Dh, 75h, 0Dh, 4Bh, 0Dh, 52h, 0Dh
	db	59h, 0Dh, 60h, 0Dh, 67h, 0Dh, 7Ch, 0Dh
L2D309:	push	bp	;@2D309
	mov	bp, sp	;@2D30A
	sub	sp, 1Ch	;@2D30C
	push	si	;@2D30F
	push	di	;@2D310
	mov	di, word ptr [bp+1Eh]	;@2D311
	mov	si, word ptr [bp+20h]	;@2D314
	les	bx, dword ptr [bp+12h]	;@2D317
	mov	word ptr es:[bx], 0	;@2D31A
	mov	word ptr [bp-2], 0	;@2D31F
	les	bx, dword ptr [bp+0Eh]	;@2D324
	mov	word ptr es:[bx], 0	;@2D327
	les	bx, dword ptr [bp+16h]	;@2D32C
	mov	word ptr es:[bx], 0	;@2D32F
	lea	ax, [bp-8]	;@2D334
	push	ss	;@2D337
	push	ax	;@2D338
	push	word ptr [bp+0Ch]	;@2D339
	push	word ptr [bp+0Ah]	;@2D33C
	mov	cx, 3	;@2D33F
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2D342
	lea	ax, [bp-10h]	;@2D347
	push	ss	;@2D34A
	push	ax	;@2D34B
	mov	ax, 65EAh	;@2D34C
	push	ds	;@2D34F
	push	ax	;@2D350
	mov	cx, 3	;@2D351
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2D354
	cmp	byte ptr ds:[64BCh], 0	;@2D359
	je	@@2	;@2D35E
	push	si	;@2D360
	push	di	;@2D361
	push	word ptr [bp+10h]	;@2D362
	push	word ptr [bp+0Eh]	;@2D365
	push	ss	;@2D368
	lea	ax, [bp-8]	;@2D369
	push	ax	;@2D36C
	push	word ptr [bp+8]	;@2D36D
	push	word ptr [bp+6]	;@2D370
	db	9Ah, 48h, 0, 0C0h, 3	; lcall 0x3c0, 0x48	;@2D373
	mov	si, ax	;@2D378
	cmp	di, 6	;@2D37A
	je	@@1	;@2D37D
	jmp	@@5	;@2D37F
@@1:	push	si	;@2D382
	db	9Ah, 0BBh, 0, 28h, 3	; lcall 0x328, 0xbb	;@2D383
	les	bx, dword ptr [bp+1Ah]	;@2D388
	mov	word ptr es:[bx], ax	;@2D38B
	push	word ptr [bp+0Ch]	;@2D38E
	push	word ptr [bp+0Ah]	;@2D391
	lea	ax, [bp-8]	;@2D394
	push	ss	;@2D397
	push	ax	;@2D398
	mov	cx, 3	;@2D399
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2D39C
	jmp	@@41	;@2D3A1
@@2:	lea	ax, [bp-8]	;@2D3A4
	push	ss	;@2D3A7
	push	ax	;@2D3A8
	push	ss	;@2D3A9
	lea	ax, [bp-18h]	;@2D3AA
	push	ax	;@2D3AD
	lea	ax, [bp-8]	;@2D3AE
	mov	dx, ss	;@2D3B1
	mov	cx, 4	;@2D3B3
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@2D3B6
	push	cs	;@2D3BB
	call	L2D1A8	;@2D3BC
	lea	ax, [bp-18h]	;@2D3BF
	push	ss	;@2D3C2
	push	ax	;@2D3C3
	mov	cx, 3	;@2D3C4
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2D3C7
	lea	ax, [bp-14h]	;@2D3CC
	push	ss	;@2D3CF
	push	ax	;@2D3D0
	lea	ax, [bp-8]	;@2D3D1
	jmp	short @@4	;@2D3D4
@@3:	push	si	;@2D3D6
	lea	ax, [bp-14h]	;@2D3D7
	mov	dx, ss	;@2D3DA
	mov	cx, 4	;@2D3DC
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@2D3DF
	push	cs	;@2D3E4
	call	L2C98E	;@2D3E5
	mov	si, ax	;@2D3E8
	lea	ax, [bp-14h]	;@2D3EA
	push	ss	;@2D3ED
	push	ax	;@2D3EE
	push	ss	;@2D3EF
	lea	ax, [bp-1Ch]	;@2D3F0
	push	ax	;@2D3F3
	mov	ax, 65EAh	;@2D3F4
	mov	dx, ds	;@2D3F7
	mov	cx, 4	;@2D3F9
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@2D3FC
	push	cs	;@2D401
	call	L2D1A8	;@2D402
	lea	ax, [bp-1Ch]	;@2D405
@@4:	push	ss	;@2D408
	push	ax	;@2D409
	mov	cx, 3	;@2D40A
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2D40D
	cmp	word ptr ds:[60DEh], 18h	;@2D412
	je	@@3	;@2D417
	cmp	word ptr ds:[60DEh], 1Bh	;@2D419
	je	@@3	;@2D41E
@@5:	lea	ax, [bp-0Ch]	;@2D420
	push	ss	;@2D423
	push	ax	;@2D424
	lea	ax, [bp-8]	;@2D425
	push	ss	;@2D428
	push	ax	;@2D429
	mov	cx, 3	;@2D42A
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2D42D
	lea	ax, [bp-10h]	;@2D432
	push	ss	;@2D435
	push	ax	;@2D436
	lea	ax, [bp-8]	;@2D437
	push	ss	;@2D43A
	push	ax	;@2D43B
	mov	cx, 3	;@2D43C
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2D43F
	cmp	word ptr ds:[60DEh], 31h	;@2D444
	jne	@@8	;@2D449
	or	di, di	;@2D44B
	je	@@6	;@2D44D
	cmp	di, 2	;@2D44F
	je	@@6	;@2D452
	cmp	di, 1	;@2D454
	jne	@@8	;@2D457
@@6:	les	bx, dword ptr [bp+16h]	;@2D459
	mov	ax, word ptr ds:[65A7h]	;@2D45C
	mov	word ptr es:[bx], ax	;@2D45F
	les	bx, dword ptr [bp+12h]	;@2D462
	mov	word ptr es:[bx], 0	;@2D465
@@7:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2D46A
	jmp	@@21	;@2D46F
@@8:	cmp	byte ptr ds:[64BCh], 0	;@2D472
	je	@@10	;@2D477
	cmp	word ptr ds:[60DEh], 6Dh	;@2D479
	je	@@9	;@2D47E
	cmp	word ptr ds:[60DEh], 2Bh	;@2D480
	jne	@@10	;@2D485
@@9:	push	si	;@2D487
	db	9Ah, 0BBh, 0, 28h, 3	; lcall 0x328, 0xbb	;@2D488
	push	ax	;@2D48D
	les	bx, dword ptr [bp+0Eh]	;@2D48E
	push	word ptr es:[bx]	;@2D491
	push	word ptr [bp+18h]	;@2D494
	push	word ptr [bp+16h]	;@2D497
	push	word ptr [bp+14h]	;@2D49A
	push	word ptr [bp+12h]	;@2D49D
	db	9Ah, 57h, 0, 0C0h, 3	; lcall 0x3c0, 0x57	;@2D4A0
	mov	si, ax	;@2D4A5
	jmp	@@21	;@2D4A7
@@10:	cmp	word ptr ds:[60DEh], 1	;@2D4AA
	je	@@11	;@2D4AF
	jmp	@@21	;@2D4B1
@@11:	cmp	di, 4	;@2D4B4
	jne	@@12	;@2D4B7
	jmp	@@21	;@2D4B9
@@12:	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@2D4BC
	mov	bx, word ptr ds:[847Ch]	;@2D4C1
	shl	bx, 1	;@2D4C5
	test	word ptr [bx+7D3h], 10h	;@2D4C7
	jne	@@13	;@2D4CD
	jmp	@@21	;@2D4CF
@@13:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2D4D2
	xor	ax, ax	;@2D4D7
	push	ax	;@2D4D9
	push	di	;@2D4DA
	push	ss	;@2D4DB
	lea	ax, [bp-2]	;@2D4DC
	push	ax	;@2D4DF
	push	word ptr [bp+18h]	;@2D4E0
	push	word ptr [bp+16h]	;@2D4E3
	push	word ptr [bp+14h]	;@2D4E6
	push	word ptr [bp+12h]	;@2D4E9
	push	word ptr [bp+10h]	;@2D4EC
	push	word ptr [bp+0Eh]	;@2D4EF
	push	ss	;@2D4F2
	lea	ax, [bp-0Ch]	;@2D4F3
	push	ax	;@2D4F6
	push	ss	;@2D4F7
	lea	ax, [bp-10h]	;@2D4F8
	push	ax	;@2D4FB
	push	cs	;@2D4FC
	call	L2D309	;@2D4FD
	cmp	word ptr [bp-2], 0	;@2D500
	jne	@@19	;@2D504
	cmp	byte ptr [bp-0Bh], 0	;@2D506
	je	@@15	;@2D50A
	cmp	byte ptr [bp-7], 0	;@2D50C
	je	@@14	;@2D510
	mov	al, byte ptr [bp-7]	;@2D512
	cmp	al, byte ptr [bp-0Bh]	;@2D515
	je	@@14	;@2D518
	mov	ax, 31h	;@2D51A
	push	ax	;@2D51D
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2D51E
	jmp	short @@15	;@2D523
@@14:	mov	al, byte ptr [bp-0Bh]	;@2D525
	mov	byte ptr [bp-7], al	;@2D528
@@15:	cmp	byte ptr [bp-0Ch], 0	;@2D52B
	je	@@17	;@2D52F
	cmp	byte ptr [bp-8], 0	;@2D531
	je	@@16	;@2D535
	mov	al, byte ptr [bp-8]	;@2D537
	cmp	al, byte ptr [bp-0Ch]	;@2D53A
	je	@@16	;@2D53D
	mov	ax, 31h	;@2D53F
	push	ax	;@2D542
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2D543
	jmp	short @@17	;@2D548
@@16:	mov	al, byte ptr [bp-0Ch]	;@2D54A
	mov	byte ptr [bp-8], al	;@2D54D
@@17:	cmp	byte ptr [bp-0Ah], 0	;@2D550
	je	@@19	;@2D554
	cmp	byte ptr [bp-6], 0	;@2D556
	je	@@18	;@2D55A
	mov	al, byte ptr [bp-0Ah]	;@2D55C
	cmp	al, byte ptr [bp-6]	;@2D55F
	je	@@18	;@2D562
	mov	ax, 31h	;@2D564
	push	ax	;@2D567
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2D568
	jmp	short @@19	;@2D56D
@@18:	mov	al, byte ptr [bp-0Ah]	;@2D56F
	mov	byte ptr [bp-6], al	;@2D572
@@19:	cmp	word ptr ds:[60DEh], 2	;@2D575
	jne	@@20	;@2D57A
	jmp	@@7	;@2D57C
@@20:	mov	ax, 0E9h	;@2D57F
	push	ax	;@2D582
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2D583
	mov	byte ptr ds:[6694h], 1	;@2D588
	mov	ax, 2	;@2D58D
	push	ax	;@2D590
	db	9Ah, 20h, 0, 88h, 2	; lcall 0x288, 0x20	;@2D591
@@21:	cmp	word ptr ds:[60DEh], 3	;@2D596
	jne	@@26	;@2D59B
	cmp	di, 4	;@2D59D
	je	@@22	;@2D5A0
	cmp	di, 5	;@2D5A2
	jne	@@23	;@2D5A5
@@22:	mov	ax, 1	;@2D5A7
	jmp	short @@24	;@2D5AA
@@23:	xor	ax, ax	;@2D5AC
@@24:	push	ax	;@2D5AE
	push	si	;@2D5AF
	db	9Ah, 0BBh, 0, 28h, 3	; lcall 0x328, 0xbb	;@2D5B0
	push	ax	;@2D5B5
	lea	ax, [bp-8]	;@2D5B6
	mov	dx, ss	;@2D5B9
	mov	cx, 4	;@2D5BB
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@2D5BE
	call	PARSE_ARRAY_DECLARATOR	;@2D5C3
	mov	word ptr [bp-4], ax	;@2D5C6
	cmp	byte ptr [bp-7], 0Ah	;@2D5C9
	je	@@25	;@2D5CD
	jmp	@@37	;@2D5CF
@@25:	mov	byte ptr [bp-0Bh], 0	;@2D5D2
	jmp	@@37	;@2D5D6
@@26:	cmp	word ptr ds:[60DEh], 1	;@2D5D9
	je	@@27	;@2D5DE
	jmp	@@36	;@2D5E0
@@27:	mov	byte ptr [bp-5], 0	;@2D5E3
	cmp	byte ptr ds:[64BCh], 0	;@2D5E7
	je	@@35	;@2D5EC
	cmp	di, 4	;@2D5EE
	jne	@@28	;@2D5F1
	mov	ax, 1	;@2D5F3
	jmp	short @@29	;@2D5F6
@@28:	xor	ax, ax	;@2D5F8
@@29:	mov	byte ptr [bp-5], al	;@2D5FA
	or	di, di	;@2D5FD
	jne	@@32	;@2D5FF
	mov	es, word ptr ds:[65B6h]	;@2D601
	mov	bx, word ptr [bp+20h]	;@2D605
	mov	bx, word ptr es:[bx]	;@2D608
	test	byte ptr [bx+9EAh], 40h	;@2D60B
	je	@@32	;@2D610
	les	bx, dword ptr [bp+16h]	;@2D612
	cmp	word ptr es:[bx], 0	;@2D615
	je	@@30	;@2D619
	les	bx, dword ptr [bp+12h]	;@2D61B
	cmp	word ptr es:[bx], 0	;@2D61E
	jne	@@30	;@2D622
	db	9Ah, 4Dh, 0, 0C0h, 3	; lcall 0x3c0, 0x4d	;@2D624
	mov	ah, 0	;@2D629
	or	ax, ax	;@2D62B
	jne	@@30	;@2D62D
	mov	ax, 1	;@2D62F
	jmp	short @@31	;@2D632
@@30:	xor	ax, ax	;@2D634
@@31:	mov	byte ptr [bp-5], al	;@2D636
@@32:	cmp	byte ptr [bp-5], 0	;@2D639
	je	@@33	;@2D63D
	mov	ax, si	;@2D63F
	jmp	short @@34	;@2D641
@@33:	push	si	;@2D643
	db	9Ah, 0BBh, 0, 28h, 3	; lcall 0x328, 0xbb	;@2D644
	push	ax	;@2D649
	lea	ax, [bp-10h]	;@2D64A
	mov	dx, ss	;@2D64D
	mov	cx, 4	;@2D64F
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@2D652
	push	cs	;@2D657
	call	L2CD1C	;@2D658
@@34:	mov	word ptr [bp-4], ax	;@2D65B
	jmp	short @@37	;@2D65E
@@35:	push	si	;@2D660
	lea	ax, [bp-10h]	;@2D661
	mov	dx, ss	;@2D664
	mov	cx, 4	;@2D666
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@2D669
	push	cs	;@2D66E
	call	L2CD1C	;@2D66F
	mov	word ptr [bp-4], ax	;@2D672
	jmp	short @@37	;@2D675
@@36:	mov	word ptr [bp-4], si	;@2D677
@@37:	push	word ptr [bp-2]	;@2D67A
	push	word ptr [bp-4]	;@2D67D
	call	ATTACH_DECLARATOR_BASE	;@2D680
	push	ax	;@2D683
	db	9Ah, 0BBh, 0, 28h, 3	; lcall 0x328, 0xbb	;@2D684
	les	bx, dword ptr [bp+1Ah]	;@2D689
	mov	word ptr es:[bx], ax	;@2D68C
	push	word ptr [bp+0Ch]	;@2D68F
	push	word ptr [bp+0Ah]	;@2D692
	lea	ax, [bp-8]	;@2D695
	push	ss	;@2D698
	push	ax	;@2D699
	mov	cx, 3	;@2D69A
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2D69D
	les	bx, dword ptr [bp+1Ah]	;@2D6A2
	mov	bx, word ptr es:[bx]	;@2D6A5
	mov	es, word ptr ds:[65B6h]	;@2D6A8
	cmp	word ptr es:[bx], 11h	;@2D6AC
	jne	@@41	;@2D6B0
	les	bx, dword ptr [bp+1Ah]	;@2D6B2
	mov	ax, word ptr es:[bx]	;@2D6B5
	cmp	ax, word ptr [bp+20h]	;@2D6B8
	je	@@41	;@2D6BB
	mov	bx, word ptr es:[bx]	;@2D6BD
	mov	es, word ptr ds:[65B6h]	;@2D6C0
	test	byte ptr es:[bx+2], 40h	;@2D6C4
	je	@@39	;@2D6C9
	les	bx, dword ptr [bp+1Ah]	;@2D6CB
	push	word ptr es:[bx]	;@2D6CE
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@2D6D1
	cmp	dx, 0FFh	;@2D6D6
	jl	@@41	;@2D6DA
	jg	@@38	;@2D6DC
	cmp	ax, 0FFFFh	;@2D6DE
	jbe	@@41	;@2D6E1
@@38:	mov	ax, 0Ch	;@2D6E3
	push	ax	;@2D6E6
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2D6E7
	jmp	short @@41	;@2D6EC
@@39:	les	bx, dword ptr [bp+1Ah]	;@2D6EE
	push	word ptr es:[bx]	;@2D6F1
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@2D6F4
	or	dx, dx	;@2D6F9
	jl	@@41	;@2D6FB
	jg	@@40	;@2D6FD
	cmp	ax, 0FFFFh	;@2D6FF
	jbe	@@41	;@2D702
@@40:	mov	ax, 0Ch	;@2D704
	push	ax	;@2D707
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2D708
@@41:	pop	di	;@2D70D
	pop	si	;@2D70E
	mov	sp, bp	;@2D70F
	pop	bp	;@2D711
	retf	1Ch	;@2D712
L2D715:	push	bp	;@2D715
	mov	bp, sp	;@2D716
	push	si	;@2D718
	push	di	;@2D719
	mov	di, word ptr [bp+6]	;@2D71A
	cmp	word ptr [bp+8], 43h	;@2D71D
	jne	@@1	;@2D721
	mov	ax, 14h	;@2D723
	jmp	short @@2	;@2D726
@@1:	mov	ax, 13h	;@2D728
@@2:	push	ax	;@2D72B
	db	9Ah, 2Fh, 0, 28h, 3	; lcall 0x328, 0x2f	;@2D72C
	mov	si, ax	;@2D731
	cmp	byte ptr ds:[64BCh], 0	;@2D733
	db	74h, 61h	; je @@6	;@2D738
	cmp	word ptr [bp+8], 68h	;@2D73A
	db	75h, 12h	; jne @@3	;@2D73E
	mov	es, word ptr ds:[65B6h]	;@2D740
	mov	bx, word ptr es:[si+5]	;@2D744
	mov	es, word ptr ds:[615Ah]	;@2D748
	db	26h, 81h, 4Fh, 18h, 20h, 0	; or word ptr es:[bx+18h], 20h	;@2D74C
@@3:	db	83h, 0FFh, 4Fh	; cmp di, 4Fh	;@2D752
	db	75h, 14h	; jne @@4	;@2D755
	mov	es, word ptr ds:[65B6h]	;@2D757
	mov	bx, word ptr es:[si+5]	;@2D75B
	mov	es, word ptr ds:[615Ah]	;@2D75F
	db	26h, 81h, 4Fh, 18h, 10h, 0	; or word ptr es:[bx+18h], 10h	;@2D763
	db	0EBh, 30h	; jmp short @@6	;@2D769
@@4:	cmp	di, 50h	;@2D76B
	db	75h, 14h	; jne @@5	;@2D76E
	mov	es, word ptr ds:[65B6h]	;@2D770
	mov	bx, word ptr es:[si+5]	;@2D774
	mov	es, word ptr ds:[615Ah]	;@2D778
	db	26h, 81h, 4Fh, 18h, 8, 0	; or word ptr es:[bx+18h], 8	;@2D77C
	db	0EBh, 17h	; jmp short @@6	;@2D782
@@5:	cmp	di, 56h	;@2D784
	jne	@@6	;@2D787
	mov	es, word ptr ds:[65B6h]	;@2D789
	mov	bx, word ptr es:[si+5]	;@2D78D
	mov	es, word ptr ds:[615Ah]	;@2D791
	or	word ptr es:[bx+18h], 100h	;@2D795
@@6:	cmp	word ptr ds:[614Ah], 0	;@2D79B
	je	@@7	;@2D7A0
	mov	ax, 182h	;@2D7A2
	push	ax	;@2D7A5
	push	si	;@2D7A6
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@2D7A7
	push	dx	;@2D7AC
	push	ax	;@2D7AD
	xor	ax, ax	;@2D7AE
	xor	dx, dx	;@2D7B0
	push	ax	;@2D7B2
	push	dx	;@2D7B3
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@2D7B4
@@7:	mov	ax, si	;@2D7B9
	pop	di	;@2D7BB
	pop	si	;@2D7BC
	pop	bp	;@2D7BD
	retf	4	;@2D7BE
DECLARE_TAG_SYMBOL:	inc	bp	;@2D7C1
	push	bp	;@2D7C2
	mov	bp, sp	;@2D7C3
	dec	sp	;@2D7C5
	dec	sp	;@2D7C6
	push	si	;@2D7C7
	push	di	;@2D7C8
	mov	di, word ptr [bp+6]	;@2D7C9
	push	word ptr [bp+4]	;@2D7CC
	mov	ax, 1	;@2D7CF
	push	ax	;@2D7D2
	db	9Ah, 0B6h, 0, 28h, 3	; lcall 0x328, 0xb6	;@2D7D3
	mov	si, ax	;@2D7D8
	mov	es, word ptr ds:[662Ch]	;@2D7DA
	mov	word ptr es:[si+4], di	;@2D7DE
	or	di, di	;@2D7E2
	je	@@1	;@2D7E4
	mov	es, word ptr ds:[65B6h]	;@2D7E6
	mov	bx, word ptr es:[di+5]	;@2D7EA
	mov	es, word ptr ds:[615Ah]	;@2D7EE
	mov	word ptr es:[bx+6], si	;@2D7F2
@@1:	mov	es, word ptr ds:[662Ch]	;@2D7F6
	mov	al, byte ptr es:[si+7]	;@2D7FA
	and	al, 7	;@2D7FE
	or	al, 40h	;@2D800
	mov	byte ptr es:[si+7], al	;@2D802
	mov	al, byte ptr es:[si+7]	;@2D806
	and	al, 0F8h	;@2D80A
	or	al, 2	;@2D80C
	mov	byte ptr es:[si+7], al	;@2D80E
	mov	ax, word ptr ds:[6422h]	;@2D812
	mov	word ptr [bp-2], ax	;@2D815
	mov	es, word ptr ds:[7A4Eh]	;@2D818
	mov	bx, word ptr [bp-2]	;@2D81C
	mov	ax, word ptr es:[bx]	;@2D81F
	mov	es, word ptr ds:[662Ch]	;@2D822
	mov	word ptr es:[si], ax	;@2D826
	mov	es, word ptr ds:[7A4Eh]	;@2D829
	mov	word ptr es:[bx], si	;@2D82D
	mov	al, 1	;@2D830
	push	ax	;@2D832
	db	9Ah, 0D4h, 0, 28h, 3	; lcall 0x328, 0xd4	;@2D833
	mov	ax, si	;@2D838
	pop	di	;@2D83A
	pop	si	;@2D83B
	mov	sp, bp	;@2D83C
	pop	bp	;@2D83E
	dec	bp	;@2D83F
	ret	4	;@2D840
LOOKUP_OR_DECLARE_TAG:	inc	bp	;@2D843
	push	bp	;@2D844
	mov	bp, sp	;@2D845
	sub	sp, 4	;@2D847
	push	si	;@2D84A
	push	di	;@2D84B
	xor	di, di	;@2D84C
	mov	word ptr [bp-2], 0	;@2D84E
	les	bx, dword ptr [bp+4]	;@2D853
	mov	byte ptr es:[bx], 1	;@2D856
	cmp	word ptr ds:[60DEh], 31h	;@2D85A
	jne	@@1	;@2D85F
	mov	ax, word ptr ds:[65A7h]	;@2D861
	mov	word ptr [bp-2], ax	;@2D864
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2D867
@@1:	cmp	word ptr [bp-2], 0	;@2D86C
	je	@@4	;@2D870
	cmp	byte ptr [bp+8], 0	;@2D872
	je	@@2	;@2D876
	push	word ptr [bp-2]	;@2D878
	mov	bx, word ptr ds:[65B4h]	;@2D87B
	mov	es, word ptr ds:[7A46h]	;@2D87F
	push	word ptr es:[bx+6]	;@2D883
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@2D887
	jmp	short @@3	;@2D88C
@@2:	push	word ptr [bp-2]	;@2D88E
	db	9Ah, 39h, 0, 28h, 3	; lcall 0x328, 0x39	;@2D891
@@3:	mov	di, ax	;@2D896
@@4:	or	di, di	;@2D898
	jne	@@5	;@2D89A
	db	0E9h, 0F4h, 0	; jmp @@15	;@2D89C
@@5:	mov	es, word ptr ds:[662Ch]	;@2D89F
	mov	si, word ptr es:[di+4]	;@2D8A3
	mov	es, word ptr ds:[65B6h]	;@2D8A7
	mov	bx, word ptr es:[si]	;@2D8AB
	mov	al, byte ptr [bx+9EAh]	;@2D8AE
	mov	ah, 0	;@2D8B2
	test	ax, 40h	;@2D8B4
	jne	@@7	;@2D8B7
	mov	ax, 0F0h	;@2D8B9
	push	ax	;@2D8BC
	push	word ptr [bp-2]	;@2D8BD
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@2D8C0
@@6:	push	word ptr [bp+0Ch]	;@2D8C5
	push	word ptr [bp+0Ah]	;@2D8C8
	push	cs	;@2D8CB
	call	L2D715	;@2D8CC
	push	ax	;@2D8CF
	push	word ptr [bp-2]	;@2D8D0
	call	DECLARE_TAG_SYMBOL	;@2D8D3
	db	0E9h, 5Ch, 1	; jmp @@19	;@2D8D6
@@7:	mov	es, word ptr ds:[65B6h]	;@2D8D9
	mov	bx, word ptr es:[si+5]	;@2D8DD
	mov	es, word ptr ds:[615Ah]	;@2D8E1
	cmp	word ptr es:[bx+4], 0	;@2D8E5
	je	@@9	;@2D8EA
	cmp	byte ptr [bp+8], 0	;@2D8EC
	je	@@9	;@2D8F0
	mov	al, byte ptr ds:[64BCh]	;@2D8F2
	mov	ah, 0	;@2D8F5
	or	ax, ax	;@2D8F7
	je	@@8	;@2D8F9
	cmp	word ptr ds:[60DEh], 7	;@2D8FB
	je	@@9	;@2D900
@@8:	mov	ax, 0ADh	;@2D902
	push	ax	;@2D905
	push	word ptr [bp-2]	;@2D906
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@2D909
	les	bx, dword ptr [bp+4]	;@2D90E
	mov	byte ptr es:[bx], 0	;@2D911
	jmp	@@6	;@2D915
@@9:	cmp	byte ptr ds:[64BCh], 0	;@2D917
	db	74h, 72h	; je @@14	;@2D91C
	cmp	word ptr [bp+0Ch], 68h	;@2D91E
	db	75h, 12h	; jne @@10	;@2D922
	mov	es, word ptr ds:[65B6h]	;@2D924
	mov	bx, word ptr es:[si+5]	;@2D928
	mov	es, word ptr ds:[615Ah]	;@2D92C
	db	26h, 81h, 4Fh, 18h, 20h, 0	; or word ptr es:[bx+18h], 20h	;@2D930
@@10:	db	83h, 7Eh, 0Ah, 4Fh	; cmp word ptr [bp+0Ah], 4Fh	;@2D936
	jne	@@11	;@2D93A
	mov	es, word ptr ds:[65B6h]	;@2D93C
	mov	bx, word ptr es:[si+5]	;@2D940
	mov	es, word ptr ds:[615Ah]	;@2D944
	test	word ptr es:[bx+18h], 108h	;@2D948
	jne	@@13	;@2D94E
@@11:	cmp	word ptr [bp+0Ah], 50h	;@2D950
	jne	@@12	;@2D954
	mov	es, word ptr ds:[65B6h]	;@2D956
	mov	bx, word ptr es:[si+5]	;@2D95A
	mov	es, word ptr ds:[615Ah]	;@2D95E
	test	word ptr es:[bx+18h], 110h	;@2D962
	jne	@@13	;@2D968
@@12:	cmp	word ptr [bp+0Ah], 56h	;@2D96A
	jne	@@14	;@2D96E
	mov	es, word ptr ds:[65B6h]	;@2D970
	mov	bx, word ptr es:[si+5]	;@2D974
	mov	es, word ptr ds:[615Ah]	;@2D978
	test	word ptr es:[bx+18h], 18h	;@2D97C
	je	@@14	;@2D982
@@13:	mov	ax, 31h	;@2D984
	push	ax	;@2D987
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2D988
	jmp	@@18	;@2D98D
@@14:	jmp	@@18	;@2D990
@@15:	push	word ptr [bp+0Ch]	;@2D993
	push	word ptr [bp+0Ah]	;@2D996
	push	cs	;@2D999
	call	L2D715	;@2D99A
	mov	si, ax	;@2D99D
	cmp	word ptr [bp-2], 0	;@2D99F
	je	@@16	;@2D9A3
	push	word ptr [bp-2]	;@2D9A5
	db	9Ah, 98h, 0, 28h, 3	; lcall 0x328, 0x98	;@2D9A8
	mov	di, ax	;@2D9AD
	mov	es, word ptr ds:[662Ch]	;@2D9AF
	mov	al, byte ptr es:[di+7]	;@2D9B3
	and	al, 7	;@2D9B7
	or	al, 58h	;@2D9B9
	mov	byte ptr es:[di+7], al	;@2D9BB
	mov	word ptr es:[di+4], si	;@2D9BF
	mov	es, word ptr ds:[65B6h]	;@2D9C3
	mov	bx, word ptr es:[si+5]	;@2D9C7
	mov	es, word ptr ds:[615Ah]	;@2D9CB
	mov	word ptr es:[bx+6], di	;@2D9CF
	jmp	short @@17	;@2D9D3
@@16:	push	si	;@2D9D5
	xor	ax, ax	;@2D9D6
	push	ax	;@2D9D8
	call	DECLARE_TAG_SYMBOL	;@2D9D9
	mov	di, ax	;@2D9DC
@@17:	cmp	byte ptr ds:[64BCh], 0	;@2D9DE
	je	@@18	;@2D9E3
	cmp	word ptr [bp-2], 0	;@2D9E5
	je	@@18	;@2D9E9
	push	word ptr [bp-2]	;@2D9EB
	mov	bx, word ptr ds:[65B4h]	;@2D9EE
	mov	es, word ptr ds:[7A46h]	;@2D9F2
	push	word ptr es:[bx+4]	;@2D9F6
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@2D9FA
	mov	word ptr [bp-4], ax	;@2D9FF
	cmp	word ptr [bp-4], 0	;@2DA02
	je	@@18	;@2DA06
	mov	bx, word ptr [bp-4]	;@2DA08
	mov	es, word ptr ds:[662Ch]	;@2DA0B
	mov	al, byte ptr es:[bx+7]	;@2DA0F
	mov	ah, 0	;@2DA13
	sar	ax, 1	;@2DA15
	sar	ax, 1	;@2DA17
	sar	ax, 1	;@2DA19
	cmp	ax, 8	;@2DA1B
	jne	@@18	;@2DA1E
	cmp	word ptr es:[bx+4], si	;@2DA20
	je	@@18	;@2DA24
	mov	ax, 151h	;@2DA26
	push	ax	;@2DA29
	push	word ptr es:[bx+2]	;@2DA2A
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@2DA2E
@@18:	mov	ax, di	;@2DA33
@@19:	pop	di	;@2DA35
	pop	si	;@2DA36
	mov	sp, bp	;@2DA37
	pop	bp	;@2DA39
	dec	bp	;@2DA3A
	ret	0Ah	;@2DA3B
PARSE_RECORD_SPECIFIER:	inc	bp	;@2DA3E
	push	bp	;@2DA3F
	mov	bp, sp	;@2DA40
	sub	sp, 3Ah	;@2DA42
	push	si	;@2DA45
	push	di	;@2DA46
	mov	di, 82h	;@2DA47
	mov	byte ptr [bp-7], 0	;@2DA4A
	mov	ax, word ptr ds:[8860h]	;@2DA4E
	mov	word ptr [bp-0Eh], ax	;@2DA51
	jmp	short @@6	;@2DA54
@@1:	cmp	word ptr ds:[60DEh], 4Fh	;@2DA56
	je	@@2	;@2DA5B
	cmp	word ptr ds:[60DEh], 50h	;@2DA5D
	je	@@2	;@2DA62
	cmp	word ptr ds:[60DEh], 56h	;@2DA64
	jne	@@3	;@2DA69
@@2:	mov	di, word ptr ds:[60DEh]	;@2DA6B
	jmp	short @@4	;@2DA6F
@@3:	mov	byte ptr [bp-7], 1	;@2DA71
	mov	di, 56h	;@2DA75
@@4:	mov	al, byte ptr ds:[64BCh]	;@2DA78
	mov	ah, 0	;@2DA7B
	or	ax, ax	;@2DA7D
	jne	@@5	;@2DA7F
	mov	ax, 31h	;@2DA81
	push	ax	;@2DA84
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2DA85
@@5:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2DA8A
@@6:	cmp	word ptr ds:[60DEh], 4Fh	;@2DA8F
	je	@@1	;@2DA94
	cmp	word ptr ds:[60DEh], 50h	;@2DA96
	je	@@1	;@2DA9B
	cmp	word ptr ds:[60DEh], 56h	;@2DA9D
	je	@@1	;@2DAA2
	cmp	word ptr ds:[60DEh], 4Eh	;@2DAA4
	je	@@1	;@2DAA9
	cmp	word ptr ds:[60DEh], 31h	;@2DAAB
	jne	@@7	;@2DAB0
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@2DAB2
	mov	ax, word ptr ds:[847Ch]	;@2DAB7
	jmp	short @@8	;@2DABA
@@7:	mov	ax, word ptr ds:[60DEh]	;@2DABC
@@8:	mov	word ptr [bp-2], ax	;@2DABF
	cmp	word ptr [bp-2], 5	;@2DAC2
	je	@@9	;@2DAC6
	cmp	byte ptr ds:[64BCh], 0	;@2DAC8
	je	@@10	;@2DACD
	cmp	word ptr [bp-2], 21h	;@2DACF
	jne	@@10	;@2DAD3
@@9:	mov	ax, 1	;@2DAD5
	jmp	short @@11	;@2DAD8
@@10:	xor	ax, ax	;@2DADA
@@11:	mov	byte ptr [bp-3], al	;@2DADC
	push	word ptr [bp+6]	;@2DADF
	push	di	;@2DAE2
	cmp	byte ptr [bp-3], 0	;@2DAE3
	jne	@@12	;@2DAE7
	cmp	word ptr [bp-2], 7	;@2DAE9
	jne	@@13	;@2DAED
	cmp	byte ptr [bp+4], 0	;@2DAEF
	je	@@13	;@2DAF3
@@12:	mov	ax, 1	;@2DAF5
	jmp	short @@14	;@2DAF8
@@13:	xor	ax, ax	;@2DAFA
@@14:	push	ax	;@2DAFC
	push	ss	;@2DAFD
	lea	ax, [bp-4]	;@2DAFE
	push	ax	;@2DB01
	call	LOOKUP_OR_DECLARE_TAG	;@2DB02
	mov	si, ax	;@2DB05
	mov	al, byte ptr [bp-3]	;@2DB07
	mov	ah, 0	;@2DB0A
	or	ax, ax	;@2DB0C
	jne	@@15	;@2DB0E
	mov	es, word ptr ds:[662Ch]	;@2DB10
	mov	ax, word ptr es:[si+4]	;@2DB14
	jmp	@@24	;@2DB18
@@15:	mov	ax, word ptr ds:[60F8h]	;@2DB1B
	mov	word ptr [bp-0Ch], ax	;@2DB1E
	mov	word ptr ds:[60F8h], 0	;@2DB21
	mov	ax, word ptr ds:[60F6h]	;@2DB27
	inc	word ptr ds:[60F6h]	;@2DB2A
	or	ax, ax	;@2DB2E
	je	@@16	;@2DB30
	lea	ax, [bp-3Ah]	;@2DB32
	push	ss	;@2DB35
	push	ax	;@2DB36
	mov	ax, 6504h	;@2DB37
	push	ds	;@2DB3A
	push	ax	;@2DB3B
	mov	cx, 2Ch	;@2DB3C
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2DB3F
@@16:	mov	word ptr ds:[6506h], si	;@2DB44
	mov	es, word ptr ds:[662Ch]	;@2DB48
	mov	ax, word ptr es:[si+4]	;@2DB4C
	mov	word ptr ds:[6504h], ax	;@2DB50
	mov	ax, word ptr ds:[6654h]	;@2DB53
	mov	word ptr [bp-0Ah], ax	;@2DB56
	mov	ax, word ptr ds:[6504h]	;@2DB59
	mov	word ptr ds:[6654h], ax	;@2DB5C
	mov	ax, word ptr [bp+6]	;@2DB5F
	mov	word ptr ds:[650Eh], ax	;@2DB62
	mov	word ptr ds:[6529h], di	;@2DB65
	mov	word ptr ds:[650Ah], 0	;@2DB69
	mov	word ptr ds:[6508h], 0	;@2DB6F
	mov	word ptr ds:[650Ch], 0	;@2DB75
	mov	al, byte ptr [bp-7]	;@2DB7B
	mov	byte ptr ds:[652Fh], al	;@2DB7E
	cmp	byte ptr ds:[64BCh], 0	;@2DB81
	je	@@17	;@2DB86
	db	9Ah, 75h, 0, 0C0h, 3	; lcall 0x3c0, 0x75	;@2DB88
@@17:	cmp	word ptr ds:[60DEh], 5	;@2DB8D
	je	@@18	;@2DB92
	mov	ax, word ptr ds:[6504h]	;@2DB94
	jmp	@@24	;@2DB97
@@18:	mov	al, byte ptr [bp-4]	;@2DB9A
	mov	ah, 0	;@2DB9D
	or	ax, ax	;@2DB9F
	jne	@@19	;@2DBA1
	db	9Ah, 25h, 0, 88h, 2	; lcall 0x288, 0x25	;@2DBA3
	mov	byte ptr ds:[6694h], 0	;@2DBA8
	jmp	short @@21	;@2DBAD
@@19:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2DBAF
	mov	al, byte ptr ds:[64BCh]	;@2DBB4
	mov	ah, 0	;@2DBB7
	or	ax, ax	;@2DBB9
	jne	@@20	;@2DBBB
	mov	al, byte ptr ds:[60E8h]	;@2DBBD
	mov	ah, 0	;@2DBC0
	or	ax, ax	;@2DBC2
	jne	@@20	;@2DBC4
	cmp	word ptr ds:[60DEh], 6	;@2DBC6
	jne	@@20	;@2DBCB
	mov	ax, 0CDh	;@2DBCD
	push	ax	;@2DBD0
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2DBD1
@@20:	db	9Ah, 20h, 0, 0C8h, 3	; lcall 0x3c8, 0x20	;@2DBD6
	cmp	byte ptr ds:[64BCh], 0	;@2DBDB
	je	@@21	;@2DBE0
	mov	ax, word ptr [bp-0Eh]	;@2DBE2
	cmp	ax, word ptr ds:[8860h]	;@2DBE5
	jne	@@21	;@2DBE9
	db	9Ah, 20h, 0, 20h, 2	; lcall 0x220, 0x20	;@2DBEB
@@21:	mov	ax, word ptr ds:[6504h]	;@2DBF0
	mov	word ptr [bp-6], ax	;@2DBF3
	mov	ax, word ptr [bp-0Eh]	;@2DBF6
	cmp	ax, word ptr ds:[8860h]	;@2DBF9
	je	@@22	;@2DBFD
	mov	bx, word ptr [bp-6]	;@2DBFF
	mov	es, word ptr ds:[65B6h]	;@2DC02
	mov	bx, word ptr es:[bx+5]	;@2DC06
	mov	es, word ptr ds:[615Ah]	;@2DC0A
	or	word ptr es:[bx+18h], 200h	;@2DC0E
@@22:	dec	word ptr ds:[60F6h]	;@2DC14
	mov	ax, word ptr ds:[60F6h]	;@2DC18
	or	ax, ax	;@2DC1B
	je	@@23	;@2DC1D
	mov	ax, 6504h	;@2DC1F
	push	ds	;@2DC22
	push	ax	;@2DC23
	lea	ax, [bp-3Ah]	;@2DC24
	push	ss	;@2DC27
	push	ax	;@2DC28
	mov	cx, 2Ch	;@2DC29
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2DC2C
@@23:	mov	ax, word ptr [bp-0Ah]	;@2DC31
	mov	word ptr ds:[6654h], ax	;@2DC34
	mov	ax, word ptr [bp-0Ch]	;@2DC37
	mov	word ptr ds:[60F8h], ax	;@2DC3A
	mov	ax, word ptr [bp-6]	;@2DC3D
@@24:	pop	di	;@2DC40
	pop	si	;@2DC41
	mov	sp, bp	;@2DC42
	pop	bp	;@2DC44
	dec	bp	;@2DC45
	ret	4	;@2DC46
PARSE_ENUM_SPECIFIER:	inc	bp	;@2DC49
	push	bp	;@2DC4A
	mov	bp, sp	;@2DC4B
	sub	sp, 16h	;@2DC4D
	push	si	;@2DC50
	push	di	;@2DC51
	mov	byte ptr [bp-1], 0	;@2DC52
	cmp	word ptr ds:[60DEh], 31h	;@2DC56
	jne	@@1	;@2DC5B
	lea	ax, [bp-16h]	;@2DC5D
	push	ss	;@2DC60
	push	ax	;@2DC61
	mov	ax, 659Eh	;@2DC62
	push	ds	;@2DC65
	push	ax	;@2DC66
	mov	cx, 13h	;@2DC67
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2DC6A
	mov	byte ptr [bp-1], 1	;@2DC6F
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2DC73
@@1:	cmp	word ptr ds:[60DEh], 5	;@2DC78
	jne	@@3	;@2DC7D
	mov	al, byte ptr ds:[60F6h]	;@2DC7F
	mov	byte ptr ds:[661Ch], al	;@2DC82
	push	ss	;@2DC85
	lea	ax, [bp-16h]	;@2DC86
	push	ax	;@2DC89
	mov	al, byte ptr [bp-1]	;@2DC8A
	push	ax	;@2DC8D
	db	9Ah, 25h, 0, 0C8h, 3	; lcall 0x3c8, 0x25	;@2DC8E
	mov	di, ax	;@2DC93
	cmp	word ptr ds:[614Ah], 0	;@2DC95
	je	@@2	;@2DC9A
	mov	ax, 182h	;@2DC9C
	push	ax	;@2DC9F
	push	di	;@2DCA0
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@2DCA1
	push	dx	;@2DCA6
	push	ax	;@2DCA7
	xor	ax, ax	;@2DCA8
	xor	dx, dx	;@2DCAA
	push	ax	;@2DCAC
	push	dx	;@2DCAD
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@2DCAE
@@2:	mov	ax, di	;@2DCB3
	jmp	short @@9	;@2DCB5
@@3:	cmp	byte ptr [bp-1], 0	;@2DCB7
	je	@@7	;@2DCBB
	push	word ptr [bp-0Dh]	;@2DCBD
	db	9Ah, 39h, 0, 28h, 3	; lcall 0x328, 0x39	;@2DCC0
	mov	si, ax	;@2DCC5
	or	si, si	;@2DCC7
	jne	@@5	;@2DCC9
	push	ss	;@2DCCB
	lea	ax, [bp-16h]	;@2DCCC
	push	ax	;@2DCCF
	mov	ax, 5Ah	;@2DCD0
@@4:	push	ax	;@2DCD3
	db	9Ah, 34h, 0, 88h, 2	; lcall 0x288, 0x34	;@2DCD4
	jmp	short @@8	;@2DCD9
@@5:	mov	es, word ptr ds:[662Ch]	;@2DCDB
	mov	bx, word ptr es:[si+4]	;@2DCDF
	mov	es, word ptr ds:[65B6h]	;@2DCE3
	cmp	word ptr es:[bx], 15h	;@2DCE7
	jne	@@6	;@2DCEB
	mov	es, word ptr ds:[662Ch]	;@2DCED
	mov	ax, word ptr es:[si+4]	;@2DCF1
	jmp	short @@9	;@2DCF5
@@6:	push	ss	;@2DCF7
	lea	ax, [bp-16h]	;@2DCF8
	push	ax	;@2DCFB
	mov	ax, 0CEh	;@2DCFC
	jmp	@@4	;@2DCFF
@@7:	mov	ax, 0D4h	;@2DD01
	push	ax	;@2DD04
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2DD05
@@8:	xor	ax, ax	;@2DD0A
@@9:	pop	di	;@2DD0C
	pop	si	;@2DD0D
	mov	sp, bp	;@2DD0E
	pop	bp	;@2DD10
	dec	bp	;@2DD11
	ret	;@2DD12
L2DD13:	push	bp	;@2DD13
	mov	bp, sp	;@2DD14
	sub	sp, 4	;@2DD16
	push	si	;@2DD19
	push	di	;@2DD1A
	mov	si, word ptr [bp+0Ah]	;@2DD1B
	mov	es, word ptr ds:[65B6h]	;@2DD1E
	mov	al, byte ptr es:[si+2]	;@2DD22
	mov	ah, 0	;@2DD26
	and	ax, 3	;@2DD28
	mov	di, ax	;@2DD2B
	cmp	byte ptr [bp+8], 0	;@2DD2D
	db	74h, 4	; je @@1	;@2DD31
	db	81h, 0CFh, 2, 0	; or di, 2	;@2DD33
@@1:	db	80h, 7Eh, 6, 0	; cmp byte ptr [bp+6], 0	;@2DD37
	db	74h, 4	; je @@2	;@2DD3B
	db	81h, 0CFh, 1, 0	; or di, 1	;@2DD3D
@@2:	db	8Eh, 6, 0B6h, 65h	; mov es, word ptr ds:[65B6h]	;@2DD41
	mov	al, byte ptr es:[si+2]	;@2DD45
	mov	ah, 0	;@2DD49
	and	ax, 3	;@2DD4B
	cmp	ax, di	;@2DD4E
	jne	@@3	;@2DD50
	mov	ax, si	;@2DD52
	jmp	short @@9	;@2DD54
@@3:	mov	es, word ptr ds:[65B6h]	;@2DD56
	cmp	word ptr es:[si], 0Ch	;@2DD5A
	jg	@@8	;@2DD5E
	test	di, 2	;@2DD60
	je	@@4	;@2DD64
	xor	ax, ax	;@2DD66
	jmp	short @@5	;@2DD68
@@4:	mov	ax, 1	;@2DD6A
@@5:	mov	word ptr [bp-2], ax	;@2DD6D
	test	di, 1	;@2DD70
	je	@@6	;@2DD74
	xor	ax, ax	;@2DD76
	jmp	short @@7	;@2DD78
@@6:	mov	ax, 1	;@2DD7A
@@7:	mov	word ptr [bp-4], ax	;@2DD7D
	mov	ax, word ptr [bp-2]	;@2DD80
	mov	dx, 34h	;@2DD83
	imul	dx	;@2DD86
	push	ax	;@2DD88
	mov	ax, word ptr [bp-4]	;@2DD89
	mov	dx, 1Ah	;@2DD8C
	imul	dx	;@2DD8F
	pop	bx	;@2DD91
	add	bx, ax	;@2DD92
	mov	es, word ptr ds:[65B6h]	;@2DD94
	mov	ax, word ptr es:[si]	;@2DD98
	shl	ax, 1	;@2DD9B
	add	bx, ax	;@2DD9D
	mov	ax, word ptr [bx+6530h]	;@2DD9F
	jmp	short @@9	;@2DDA3
@@8:	push	si	;@2DDA5
	push	di	;@2DDA6
	db	9Ah, 0C0h, 0, 28h, 3	; lcall 0x328, 0xc0	;@2DDA7
@@9:	pop	di	;@2DDAC
	pop	si	;@2DDAD
	mov	sp, bp	;@2DDAE
	pop	bp	;@2DDB0
	retf	6	;@2DDB1
	push	bp	;@2DDB4
	mov	bp, sp	;@2DDB5
	push	si	;@2DDB7
	mov	si, word ptr [bp+6]	;@2DDB8
	mov	es, word ptr ds:[65B6h]	;@2DDBB
	mov	al, byte ptr es:[si+2]	;@2DDBF
	mov	ah, 0	;@2DDC3
	test	ax, 3	;@2DDC5
	jne	@@10	;@2DDC8
	mov	ax, si	;@2DDCA
	jmp	short @@12	;@2DDCC
@@10:	mov	es, word ptr ds:[65B6h]	;@2DDCE
	cmp	word ptr es:[si], 0Ch	;@2DDD2
	jg	@@11	;@2DDD6
	mov	bx, word ptr es:[si]	;@2DDD8
	shl	bx, 1	;@2DDDB
	mov	ax, word ptr [bx+657Eh]	;@2DDDD
	jmp	short @@12	;@2DDE1
@@11:	push	si	;@2DDE3
	xor	ax, ax	;@2DDE4
	push	ax	;@2DDE6
	db	9Ah, 0C0h, 0, 28h, 3	; lcall 0x328, 0xc0	;@2DDE7
@@12:	pop	si	;@2DDEC
	pop	bp	;@2DDED
	retf	2	;@2DDEE
ACCEPT_TYPE_WORD:	inc	bp	;@2DDF1
	push	bp	;@2DDF2
	mov	bp, sp	;@2DDF3
	dec	sp	;@2DDF5
	dec	sp	;@2DDF6
	les	bx, dword ptr [bp+8]	;@2DDF7
	mov	ax, word ptr es:[bx]	;@2DDFA
	cmp	ax, word ptr ds:[60DEh]	;@2DDFD
	je	@@1	;@2DE01
	mov	ax, word ptr es:[bx+2]	;@2DE03
	cmp	ax, word ptr ds:[60DEh]	;@2DE07
	je	@@1	;@2DE0B
	mov	ax, word ptr es:[bx+4]	;@2DE0D
	cmp	ax, word ptr ds:[60DEh]	;@2DE11
	jne	@@3	;@2DE15
@@1:	cmp	word ptr ds:[60DEh], 42h	;@2DE17
	je	@@2	;@2DE1C
	cmp	word ptr ds:[60DEh], 43h	;@2DE1E
	je	@@2	;@2DE23
	cmp	word ptr ds:[60DEh], 68h	;@2DE25
	je	@@2	;@2DE2A
	cmp	word ptr ds:[60DEh], 44h	;@2DE2C
	je	@@2	;@2DE31
	mov	ax, 0AFh	;@2DE33
	push	ax	;@2DE36
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2DE37
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2DE3C
@@2:	mov	al, 1	;@2DE41
	jmp	@@7	;@2DE43
@@3:	mov	ax, word ptr ds:[60DEh]	;@2DE46
	mov	word ptr [bp-2], ax	;@2DE49
	mov	cx, 0Fh	;@2DE4C
	mov	bx, 1B9Ah	;@2DE4F
@@4:	mov	ax, word ptr cs:[bx]	;@2DE52
	cmp	ax, word ptr [bp-2]	;@2DE55
	je	@@5	;@2DE58
	inc	bx	;@2DE5A
	inc	bx	;@2DE5B
	loop	@@4	;@2DE5C
	jmp	@@6	;@2DE5E
@@5:	jmp	word ptr cs:[bx+1Eh]	;@2DE61
	db	0C4h, 5Eh, 8, 26h, 81h, 3Fh, 82h, 0, 75h, 10h, 26h, 81h, 7Fh, 2	;@2DE65
	db	82h, 0, 75h, 8, 26h, 81h, 7Fh, 4, 82h, 0, 74h, 2, 0EBh, 0C0h, 0C4h
	db	5Eh, 8, 26h, 0C7h, 7, 45h, 0, 9Ah, 25h, 0, 30h, 3, 0E9h, 0C0h
	db	1, 0C4h, 5Eh, 8, 26h, 81h, 3Fh, 82h, 0, 75h, 8, 26h, 81h, 7Fh
	db	4, 82h, 0, 74h, 2, 0EBh, 9Ch, 0C4h, 5Eh, 8, 26h, 0C7h, 7, 3Ah
	db	0, 0EBh, 0DAh, 0C4h, 5Eh, 8, 26h, 81h, 3Fh, 82h, 0, 74h, 2, 0EBh
	db	86h, 0C4h, 5Eh, 8, 26h, 0C7h, 7, 3Ch, 0, 0EBh, 0C4h, 0C4h, 5Eh
	db	8, 26h, 81h, 3Fh, 82h, 0, 75h, 1Dh, 26h, 81h, 7Fh, 2, 82h, 0, 75h
	db	15h, 26h, 83h, 7Fh, 4, 3Bh, 74h, 0Eh, 83h, 3Eh, 0DEh, '`@u', 0Ah
	db	26h, 83h, 7Fh, 4, 3Fh, 75h, 3, 0E9h, 52h, 0FFh, 0C4h, 5Eh, 8, 0A1h
	db	0DEh, 60h, 26h, 89h, 7, 0EBh, 8Fh, 0C4h, 5Eh, 8, 26h, 81h, 3Fh
	db	82h, 0, 74h, 6, 26h, 83h, '?<u', 0Bh, 0C4h, 5Eh, 8, 26h, 81h, 7Fh
	db	4, 82h, 0, 74h, 3, 0E9h, 29h, 0FFh, 0C4h, 5Eh, 8, 26h, 0C7h, 47h
	db	4, 3Bh, 0, 0E9h, 65h, 0FFh, 0C4h, 5Eh, 8, 26h, 81h, 3Fh, 82h, 0
	db	74h, 0Ch, 26h, 83h, '?<t', 6, 26h, 83h, '?Au', 0Bh, 0C4h, 5Eh
	db	8, 26h, 81h, 7Fh, 4, 82h, 0, 74h, 3, 0E9h, 0F9h, 0FEh, 0C4h, 5Eh
	db	8, 26h, 0C7h, 47h, 4, 3Fh, 0, 0E9h, 35h, 0FFh, 0C4h, 5Eh, 8, 26h
	db	81h, 3Fh, 82h, 0, 74h, 0Ch, 26h, 83h, '?:t', 6, 26h, 83h, '?<u'
	db	0Bh, 0C4h, 5Eh, 8, 26h, 81h, 7Fh, 2, 82h, 0, 74h, 3, 0E9h, 0C9h
	db	0FEh, 0C4h, 5Eh, 8, 0A1h, 0DEh, 60h, 26h, 89h, 47h, 2, 0E9h, 4
	db	0FFh, 0C4h, 5Eh, 4, 26h, 83h, 3Fh, 0, 74h, 24h, 0C4h, 5Eh, 8, 26h
	db	80h, 7Fh, 6, 0, 75h, 11h, 0C4h, 5Eh, 4, 26h, 8Bh, 1Fh, 8Eh, 6
	db	0B6h, 65h, 26h, 0F6h, 47h, 2, 1, 74h, 9, 0B8h, 0AFh, 0, 50h, 9Ah
	db	39h, 0, 88h, 2, 0C4h, 5Eh, 8, 26h, 0C6h, 47h, 6, 1, 0E9h, 0CCh
	db	0FEh, 0C4h, 5Eh, 4, 26h, 83h, 3Fh, 0, 74h, 24h, 0C4h, 5Eh, 8, 26h
	db	80h, 7Fh, 7, 0, 75h, 11h, 0C4h, 5Eh, 4, 26h, 8Bh, 1Fh, 8Eh, 6
	db	0B6h, 65h, 26h, 0F6h, 47h, 2, 2, 74h, 9, 0B8h, 0AFh, 0, 50h, 9Ah
	db	39h, 0, 88h, 2, 0C4h, 5Eh, 8, 26h, 0C6h, 47h, 7, 1, 0E9h, 94h
	db	0FEh, 0C4h, 5Eh, 8, 26h, 81h, 3Fh, 82h, 0, 75h, 10h, 26h, 81h
	db	7Fh, 2, 82h, 0, 75h, 8, 26h, 81h, 7Fh, 4, 82h, 0, 74h, 3, 0E9h
	db	2Fh, 0FEh, 0C4h, 5Eh, 8, 0A1h, 0DEh, 60h, 26h, 89h, 7, 9Ah, 25h
	db	0, 30h, 3, 0C4h, 5Eh, 8, 26h, 83h, '?Du', 0Bh, 0E8h, 1Dh, 0FCh
	db	0C4h, 5Eh, 4, 26h, 89h, 7, 0EBh, 1Dh, 0C4h, 5Eh, 8, 26h, 0FFh
	db	37h, 83h, 7Eh, 0Ch, 0, 75h, 5, 0B8h, 1, 0, 0EBh, 2, 33h, 0C0h
	db	50h, 0E8h, 0F3h, 0F9h, 0C4h, 5Eh, 4, 26h, 89h, 7
@@6:	mov	al, 0	;@2E051
@@7:	mov	sp, bp	;@2E053
	pop	bp	;@2E055
	dec	bp	;@2E056
	ret	0Ah	;@2E057
	db	3Ah, 0, 3Bh, 0, 3Ch, 0, 3Dh, 0, 3Eh, 0, 3Fh, 0, 40h, 0, 41h, 0	;@2E05A
	db	42h, 0, 43h, 0, 44h, 0, 45h, 0, 4Ah, 0, 4Bh, 0, 68h, 0, 0D1h, 19h
	db	3Ah, 1Ah, 0EFh, 19h, 94h, 1Ah, 94h, 1Ah, 64h, 1Ah, 5, 1Ah, 5, 1Ah
	db	35h, 1Bh, 35h, 1Bh, 35h, 1Bh, 0A5h, 19h, 0C5h, 1Ah, 0FDh, 1Ah
	db	35h, 1Bh
BUILD_BASIC_TYPE:	inc	bp	;@2E096
	push	bp	;@2E097
	mov	bp, sp	;@2E098
	push	si	;@2E09A
	push	di	;@2E09B
	xor	si, si	;@2E09C
	mov	al, byte ptr [bp+6]	;@2E09E
	mov	ah, 0	;@2E0A1
	or	ax, ax	;@2E0A3
	jne	@@4	;@2E0A5
	cmp	word ptr [bp+8], 45h	;@2E0A7
	je	@@3	;@2E0AB
	cmp	word ptr [bp+8], 3Ah	;@2E0AD
	je	@@3	;@2E0B1
	cmp	word ptr [bp+8], 3Ch	;@2E0B3
	je	@@3	;@2E0B7
	cmp	word ptr [bp+8], 40h	;@2E0B9
	je	@@3	;@2E0BD
	cmp	word ptr [bp+8], 41h	;@2E0BF
	je	@@3	;@2E0C3
	cmp	byte ptr [bp+0Eh], 0	;@2E0C5
	jne	@@1	;@2E0C9
	cmp	byte ptr [bp+0Fh], 0	;@2E0CB
	je	@@2	;@2E0CF
@@1:	cmp	word ptr [bp+8], 82h	;@2E0D1
	je	@@3	;@2E0D6
@@2:	cmp	word ptr [bp+0Ah], 82h	;@2E0D8
	jne	@@3	;@2E0DD
	cmp	word ptr [bp+0Ch], 82h	;@2E0DF
	je	@@4	;@2E0E4
@@3:	xor	di, di	;@2E0E6
	jmp	short @@6	;@2E0E8
@@4:	cmp	word ptr [bp+4], 0	;@2E0EA
	jne	@@5	;@2E0EE
	xor	ax, ax	;@2E0F0
	jmp	@@22	;@2E0F2
@@5:	mov	di, word ptr [bp+4]	;@2E0F5
@@6:	or	di, di	;@2E0F8
	je	@@7	;@2E0FA
	jmp	@@21	;@2E0FC
@@7:	cmp	word ptr [bp+8], 40h	;@2E0FF
	je	@@8	;@2E103
	cmp	word ptr [bp+8], 41h	;@2E105
	jne	@@11	;@2E109
@@8:	cmp	word ptr [bp+0Ch], 3Fh	;@2E10B
	jne	@@9	;@2E10F
	mov	si, 0Bh	;@2E111
	jmp	short @@20	;@2E114
@@9:	cmp	word ptr [bp+8], 41h	;@2E116
	jne	@@10	;@2E11A
	mov	si, 0Ah	;@2E11C
	jmp	short @@20	;@2E11F
@@10:	mov	si, 9	;@2E121
	jmp	short @@20	;@2E124
@@11:	cmp	word ptr [bp+8], 3Ah	;@2E126
	jne	@@14	;@2E12A
	cmp	word ptr [bp+0Ah], 3Eh	;@2E12C
	jne	@@12	;@2E130
	mov	si, 1	;@2E132
	jmp	short @@20	;@2E135
@@12:	cmp	word ptr [bp+0Ah], 3Dh	;@2E137
	jne	@@13	;@2E13B
	mov	si, 2	;@2E13D
	jmp	short @@20	;@2E140
@@13:	mov	si, word ptr ds:[661Eh]	;@2E142
	jmp	short @@20	;@2E146
@@14:	cmp	word ptr [bp+8], 82h	;@2E148
	jne	@@15	;@2E14D
	cmp	word ptr [bp+0Ah], 82h	;@2E14F
	jne	@@15	;@2E154
	cmp	byte ptr [bp+0Eh], 0	;@2E156
	jne	@@15	;@2E15A
	cmp	byte ptr [bp+0Fh], 0	;@2E15C
	jne	@@15	;@2E160
	cmp	word ptr [bp+0Ch], 82h	;@2E162
	je	@@20	;@2E167
@@15:	cmp	word ptr [bp+8], 45h	;@2E169
	jne	@@16	;@2E16D
	mov	si, 0Ch	;@2E16F
	jmp	short @@19	;@2E172
@@16:	cmp	word ptr [bp+0Ch], 3Bh	;@2E174
	jne	@@17	;@2E178
	mov	si, 3	;@2E17A
	jmp	short @@19	;@2E17D
@@17:	cmp	word ptr [bp+0Ch], 3Fh	;@2E17F
	jne	@@18	;@2E183
	mov	si, 7	;@2E185
	jmp	short @@19	;@2E188
@@18:	mov	si, 5	;@2E18A
@@19:	cmp	word ptr [bp+0Ah], 3Dh	;@2E18D
	jne	@@20	;@2E191
	inc	si	;@2E193
@@20:	mov	ax, si	;@2E194
	shl	ax, 1	;@2E196
	les	bx, dword ptr ds:[6638h]	;@2E198
	add	bx, ax	;@2E19C
	mov	di, word ptr es:[bx]	;@2E19E
@@21:	push	di	;@2E1A1
	mov	al, byte ptr [bp+0Fh]	;@2E1A2
	push	ax	;@2E1A5
	mov	al, byte ptr [bp+0Eh]	;@2E1A6
	push	ax	;@2E1A9
	push	cs	;@2E1AA
	call	L2DD13	;@2E1AB
@@22:	pop	di	;@2E1AE
	pop	si	;@2E1AF
	pop	bp	;@2E1B0
	dec	bp	;@2E1B1
	ret	0Ch	;@2E1B2
MORE_TYPE_WORDS:	inc	bp	;@2E1B5
	push	bp	;@2E1B6
	mov	bp, sp	;@2E1B7
	push	si	;@2E1B9
	mov	si, word ptr [bp+4]	;@2E1BA
	push	ds	;@2E1BD
	mov	ax, 659Eh	;@2E1BE
	push	ax	;@2E1C1
	db	9Ah, 25h, 0, 0B0h, 3	; lcall 0x3b0, 0x25	;@2E1C2
	or	al, al	;@2E1C7
	je	@@3	;@2E1C9
	cmp	word ptr ds:[60DEh], 2Bh	;@2E1CB
	je	@@3	;@2E1D0
	cmp	word ptr ds:[60DEh], 31h	;@2E1D2
	jne	@@1	;@2E1D7
	cmp	si, 82h	;@2E1D9
	jne	@@3	;@2E1DD
@@1:	mov	al, byte ptr ds:[64BCh]	;@2E1DF
	mov	ah, 0	;@2E1E2
	or	ax, ax	;@2E1E4
	je	@@2	;@2E1E6
	cmp	word ptr ds:[60DEh], 31h	;@2E1E8
	jne	@@2	;@2E1ED
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@2E1EF
	cmp	word ptr ds:[847Ch], 67h	;@2E1F4
	je	@@3	;@2E1F9
	cmp	si, 82h	;@2E1FB
	je	@@2	;@2E1FF
	cmp	si, 45h	;@2E201
	je	@@2	;@2E204
	cmp	si, 3Ah	;@2E206
	je	@@2	;@2E209
	cmp	si, 3Ch	;@2E20B
	je	@@2	;@2E20E
	cmp	si, 40h	;@2E210
	je	@@2	;@2E213
	cmp	si, 41h	;@2E215
	jne	@@3	;@2E218
@@2:	mov	ax, 1	;@2E21A
	jmp	short @@4	;@2E21D
@@3:	xor	ax, ax	;@2E21F
@@4:	pop	si	;@2E221
	pop	bp	;@2E222
	dec	bp	;@2E223
	ret	2	;@2E224
L2E227:	push	bp	;@2E227
	mov	bp, sp	;@2E228
	sub	sp, 0Ah	;@2E22A
	les	bx, dword ptr [bp+0Eh]	;@2E22D
	mov	ax, word ptr es:[bx]	;@2E230
	mov	word ptr [bp-0Ah], ax	;@2E233
	les	bx, dword ptr [bp+0Ah]	;@2E236
	mov	byte ptr es:[bx], 0	;@2E239
	mov	byte ptr es:[bx+1], 0	;@2E23D
	mov	byte ptr es:[bx+2], 0	;@2E242
	mov	word ptr [bp-8], 82h	;@2E247
	mov	word ptr [bp-6], 82h	;@2E24C
	mov	word ptr [bp-4], 82h	;@2E251
	mov	byte ptr [bp-2], 0	;@2E256
	mov	byte ptr [bp-1], 0	;@2E25A
	les	bx, dword ptr [bp+6]	;@2E25E
	mov	byte ptr es:[bx], 0	;@2E261
	les	bx, dword ptr [bp+1Ah]	;@2E265
	mov	word ptr es:[bx], 82h	;@2E268
	les	bx, dword ptr [bp+16h]	;@2E26D
	mov	byte ptr es:[bx], 0	;@2E270
	les	bx, dword ptr [bp+12h]	;@2E274
	mov	byte ptr es:[bx], 0	;@2E277
	mov	byte ptr ds:[661Ch], 0	;@2E27B
	jmp	@@23	;@2E280
@@1:	mov	bx, word ptr ds:[60DEh]	;@2E283
	shl	bx, 1	;@2E287
	test	word ptr [bx+7D3h], 1	;@2E289
	jne	@@2	;@2E28F
	jmp	@@14	;@2E291
@@2:	cmp	word ptr ds:[60DEh], 6Eh	;@2E294
	jne	@@4	;@2E299
	mov	ax, 15Ch	;@2E29B
	push	ax	;@2E29E
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2E29F
	les	bx, dword ptr [bp+1Ah]	;@2E2A4
	cmp	word ptr es:[bx], 82h	;@2E2A7
	je	@@3	;@2E2AC
	jmp	@@13	;@2E2AE
@@3:	mov	ax, word ptr ds:[60DEh]	;@2E2B1
	mov	word ptr es:[bx], ax	;@2E2B4
	jmp	@@20	;@2E2B7
@@4:	cmp	word ptr ds:[60DEh], 6Ah	;@2E2BA
	jne	@@6	;@2E2BF
	les	bx, dword ptr [bp+16h]	;@2E2C1
	cmp	byte ptr es:[bx], 0	;@2E2C4
	je	@@5	;@2E2C8
	mov	ax, 0AFh	;@2E2CA
	push	ax	;@2E2CD
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2E2CE
@@5:	les	bx, dword ptr [bp+16h]	;@2E2D3
	jmp	short @@8	;@2E2D6
@@6:	cmp	word ptr ds:[60DEh], 73h	;@2E2D8
	jne	@@9	;@2E2DD
	les	bx, dword ptr [bp+12h]	;@2E2DF
	cmp	byte ptr es:[bx], 0	;@2E2E2
	je	@@7	;@2E2E6
	mov	ax, 0AFh	;@2E2E8
	push	ax	;@2E2EB
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2E2EC
@@7:	les	bx, dword ptr [bp+12h]	;@2E2F1
@@8:	mov	byte ptr es:[bx], 1	;@2E2F4
	jmp	@@20	;@2E2F8
@@9:	cmp	word ptr ds:[60DEh], 6Bh	;@2E2FB
	jne	@@10	;@2E300
	les	bx, dword ptr [bp+1Ah]	;@2E302
	cmp	word ptr es:[bx], 35h	;@2E305
	jne	@@10	;@2E309
	jmp	short @@12	;@2E30B
@@10:	cmp	word ptr ds:[60DEh], 35h	;@2E30D
	jne	@@11	;@2E312
	les	bx, dword ptr [bp+1Ah]	;@2E314
	cmp	word ptr es:[bx], 6Bh	;@2E317
	je	@@13	;@2E31B
@@11:	les	bx, dword ptr [bp+1Ah]	;@2E31D
	cmp	word ptr es:[bx], 82h	;@2E320
	je	@@12	;@2E325
	cmp	word ptr es:[bx], 6Eh	;@2E327
	je	@@12	;@2E32B
	mov	ax, 23h	;@2E32D
	push	ax	;@2E330
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2E331
	jmp	@@20	;@2E336
@@12:	les	bx, dword ptr [bp+1Ah]	;@2E339
	mov	ax, word ptr ds:[60DEh]	;@2E33C
	mov	word ptr es:[bx], ax	;@2E33F
	jmp	@@20	;@2E342
@@13:	jmp	@@20	;@2E345
@@14:	mov	bx, word ptr ds:[60DEh]	;@2E348
	shl	bx, 1	;@2E34C
	test	word ptr [bx+7D3h], 2	;@2E34E
	je	@@16	;@2E354
	push	word ptr [bp+1Eh]	;@2E356
	push	ss	;@2E359
	lea	ax, [bp-8]	;@2E35A
	push	ax	;@2E35D
	push	ss	;@2E35E
	lea	ax, [bp-0Ah]	;@2E35F
	push	ax	;@2E362
	call	ACCEPT_TYPE_WORD	;@2E363
	or	al, al	;@2E366
	jne	@@15	;@2E368
	jmp	@@23	;@2E36A
@@15:	jmp	@@24	;@2E36D
@@16:	cmp	word ptr ds:[60DEh], 31h	;@2E370
	je	@@17	;@2E375
	jmp	@@22	;@2E377
@@17:	push	word ptr ds:[65A7h]	;@2E37A
	db	9Ah, 2Ah, 0, 0B0h, 3	; lcall 0x3b0, 0x2a	;@2E37E
	mov	word ptr [bp-0Ah], ax	;@2E383
	cmp	word ptr [bp-8], 82h	;@2E386
	jne	@@21	;@2E38B
	cmp	word ptr [bp-6], 82h	;@2E38D
	jne	@@21	;@2E392
	cmp	word ptr [bp-4], 82h	;@2E394
	jne	@@21	;@2E399
	mov	word ptr [bp-8], 31h	;@2E39B
	les	bx, dword ptr [bp+6]	;@2E3A0
	mov	byte ptr es:[bx], 1	;@2E3A3
	push	word ptr [bp+0Ch]	;@2E3A7
	push	word ptr [bp+0Ah]	;@2E3AA
	push	word ptr ds:[65A7h]	;@2E3AD
	db	9Ah, 0CAh, 0, 28h, 3	; lcall 0x328, 0xca	;@2E3B1
	add	ax, 8	;@2E3B6
	push	word ptr ds:[662Ch]	;@2E3B9
	push	ax	;@2E3BD
	mov	cx, 3	;@2E3BE
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2E3C1
	cmp	word ptr [bp-0Ah], 0	;@2E3C6
	je	@@20	;@2E3CA
	cmp	byte ptr [bp-2], 0	;@2E3CC
	je	@@18	;@2E3D0
	mov	bx, word ptr [bp-0Ah]	;@2E3D2
	mov	es, word ptr ds:[65B6h]	;@2E3D5
	test	byte ptr es:[bx+2], 1	;@2E3D9
	jne	@@19	;@2E3DE
@@18:	cmp	byte ptr [bp-1], 0	;@2E3E0
	je	@@20	;@2E3E4
	mov	bx, word ptr [bp-0Ah]	;@2E3E6
	mov	es, word ptr ds:[65B6h]	;@2E3E9
	test	byte ptr es:[bx+2], 2	;@2E3ED
	je	@@20	;@2E3F2
@@19:	mov	ax, 0AFh	;@2E3F4
	push	ax	;@2E3F7
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2E3F8
@@20:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2E3FD
	jmp	short @@23	;@2E402
@@21:	mov	word ptr [bp-0Ah], 0	;@2E404
	jmp	short @@24	;@2E409
@@22:	mov	ax, 9Bh	;@2E40B
	push	ax	;@2E40E
	mov	bx, word ptr ds:[60DEh]	;@2E40F
	shl	bx, 1	;@2E413
	push	word ptr [bx+639Eh]	;@2E415
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@2E419
	push	dx	;@2E41E
	push	ax	;@2E41F
	xor	ax, ax	;@2E420
	xor	dx, dx	;@2E422
	push	ax	;@2E424
	push	dx	;@2E425
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@2E426
@@23:	push	word ptr [bp-8]	;@2E42B
	call	MORE_TYPE_WORDS	;@2E42E
	or	al, al	;@2E431
	je	@@24	;@2E433
	jmp	@@1	;@2E435
@@24:	lea	ax, [bp-8]	;@2E438
	mov	dx, ss	;@2E43B
	mov	cx, 8	;@2E43D
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@2E440
	les	bx, dword ptr [bp+6]	;@2E445
	mov	al, byte ptr es:[bx]	;@2E448
	push	ax	;@2E44B
	push	word ptr [bp-0Ah]	;@2E44C
	call	BUILD_BASIC_TYPE	;@2E44F
	les	bx, dword ptr [bp+0Eh]	;@2E452
	mov	word ptr es:[bx], ax	;@2E455
	mov	sp, bp	;@2E458
	pop	bp	;@2E45A
	retf	1Ah	;@2E45B
O072	ends

G2E45E	segment byte public 'CODE'
	db	0F6h, 3, 0D3h, 3, 63h, 3, 53h, 3, 4Bh, 3, 43h, 3, 3Bh, 3, 2Ch	;@2E45E
	db	3, 1Ch, 3, 0Ah, 3, 0FFh, 2, 0F6h, 2, 0EBh, 2, 0E2h, 2, 0C9h, 2
	db	0BAh, 2, 93h, 2, 86h, 2, 4Ch, 2, 0E6h, 1, 96h, 1, 8Eh, 1, 7Fh
	db	1, 42h, 1, 18h, 1, 0F3h, 0, 0E7h, 0, 0D9h, 0, 0BAh, 0, 0A8h, 0
	db	91h, 0, 7Ch, 0, 77h, 0, 6Ah, 0, 19h, 0, 0E4h, 7, 0D4h, 7, 0B1h
	db	7, 99h, 7, 83h, 7, 6Dh, 7, 47h, 7, 30h, 7, 0Ah, 7, 5, 7, 0ABh
	db	6, 9Dh, 6, 7Eh, 6, 53h, 6, 41h, 6, 2Fh, 6, 0FDh, 5, 0E3h, 5, 0CAh
	db	5, 0AAh, 5, 0F6h, 4, 0A5h, 4, 99h, 4, 8Bh, 4, 7Bh, 4, 52h, 4, 49h
	db	4, 3Fh, 4, 31h, 4, 1Fh, 4, 12h, 4, 6, 4, 0F9h, 0Bh, 73h, 0Bh, 68h
	db	0Bh, 46h, 0Bh, 27h, 0Bh, 2, 0Bh, 6Dh, 0Ah, 14h, 0Ah, 3Eh, 9, 2Fh
	db	9, 15h, 9, 0E4h, 8, 0D0h, 8, 0BEh, 8, 9Fh, 8, 9Ah, 8, 8Eh, 8, 6Ah
	db	8, 0E3h, 0Fh, 0CBh, 0Fh, 0ADh, 0Fh, 82h, 0Fh, 70h, 0Fh, 50h, 0Fh
	db	3Fh, 0Fh, 22h, 0Fh, 0Ah, 0Fh, 0F9h, 0Eh, 0DFh, 0Eh, 0C6h, 0Eh
	db	0B6h, 0Eh, 97h, 0Eh, 85h, 0Eh, 1Ch, 0Eh, 11h, 0Eh, 0F6h, 0Dh, 0E1h
	db	0Dh, 0C6h, 0Dh, 0AFh, 0Dh, 9Ch, 0Dh, 0FEh, 0Ch, 0A4h, 0Ch, 90h
	db	0Ch, 1Bh, 0Ch, 0D4h, 13h, 0CAh, 13h, 0AAh, 13h, 76h, 13h, 16h
	db	13h, 0F7h, 12h, 0EAh, 12h, 6Fh, 12h, 4Bh, 12h, 37h, 12h, 2Ah, 12h
	db	14h, 12h, 0E0h, 11h, 0C7h, 11h, 0ACh, 11h, 95h, 11h, 87h, 11h
	db	67h, 11h, 1, 11h, 0F3h, 10h, 0D4h, 10h, 0C6h, 10h, 0ABh, 10h, 86h
	db	10h, 61h, 10h, 15h, 10h, 0FFh, 0Fh, 0F1h, 17h, 0E4h, 17h, 0D1h
	db	17h, 0B6h, 17h, 0ADh, 17h, 6Fh, 17h, 2Eh, 17h, 19h, 17h, 14h, 17h
	db	0F2h, 16h, 0E6h, 16h, 0CBh, 16h, 82h, 16h, 0F5h, 15h, 0CDh, 15h
	db	0C8h, 15h, 71h, 15h, 3Dh, 15h, 0EBh, 14h, 0CBh, 14h, 4Ch, 14h
	db	3, 14h, 5Eh, 1Bh, 28h, 1Bh, 0F0h, 1Ah, 0CCh, 19h, 7Fh, 19h, 7Ah
	db	19h, 2Ah, 19h, 0EAh, 18h, 48h, 18h, 17h, 18h, 3, 18h, 83h, 1Fh
	db	69h, 1Fh, 5Ch, 1Fh, 40h, 1Fh, 3Bh, 1Fh, 4, 1Fh, 0F4h, 1Eh, 0C1h
	db	1Eh, 74h, 1Eh, 2Fh, 1Eh, 11h, 1Eh, 0E2h, 1Dh, 32h, 1Dh, 5, 1Dh
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G2E45E	ends

O073	segment para public 'CODE'
	assume	cs:O073
C17MEASURE:	push	bp	;@2E5E0
	mov	bp, sp	;@2E5E1
	sub	sp, 0Ch	;@2E5E3
	push	si	;@2E5E6
	mov	si, word ptr [bp+0Ah]	;@2E5E7
	mov	word ptr [bp-6], 0	;@2E5EA
	mov	word ptr [bp-8], 1	;@2E5EF
	jmp	short @@2	;@2E5F4
@@1:	mov	es, word ptr ds:[65B6h]	;@2E5F6
	mov	cx, word ptr es:[si+0Bh]	;@2E5FA
	mov	bx, word ptr es:[si+9]	;@2E5FE
	mov	dx, word ptr [bp-6]	;@2E602
	mov	ax, word ptr [bp-8]	;@2E605
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@2E608
	mov	word ptr [bp-6], dx	;@2E60D
	mov	word ptr [bp-8], ax	;@2E610
	mov	es, word ptr ds:[65B6h]	;@2E613
	mov	si, word ptr es:[si+7]	;@2E617
@@2:	mov	es, word ptr ds:[65B6h]	;@2E61B
	cmp	word ptr es:[si], 11h	;@2E61F
	je	@@1	;@2E623
	push	si	;@2E625
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@2E626
	mov	word ptr [bp-2], dx	;@2E62B
	mov	word ptr [bp-4], ax	;@2E62E
	mov	cx, word ptr [bp-2]	;@2E631
	mov	bx, word ptr [bp-4]	;@2E634
	mov	dx, word ptr [bp-6]	;@2E637
	mov	ax, word ptr [bp-8]	;@2E63A
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@2E63D
	mov	word ptr [bp-6], dx	;@2E642
	mov	word ptr [bp-8], ax	;@2E645
	les	bx, dword ptr [bp+6]	;@2E648
	mov	word ptr es:[bx], 0	;@2E64B
	cmp	word ptr [bp-6], 1	;@2E650
	jg	@@4	;@2E654
	jne	@@3	;@2E656
	cmp	word ptr [bp-8], 0	;@2E658
	ja	@@4	;@2E65C
@@3:	jmp	short @@8	;@2E65E
@@4:	push	word ptr [bp-2]	;@2E660
	push	word ptr [bp-4]	;@2E663
	db	9Ah, 20h, 0, 10h, 4	; lcall 0x410, 0x20	;@2E666
	cwd	;@2E66B
	mov	word ptr [bp-0Ah], dx	;@2E66C
	mov	word ptr [bp-0Ch], ax	;@2E66F
	cmp	word ptr [bp-0Ah], 0	;@2E672
	jg	@@8	;@2E676
	jl	@@5	;@2E678
	cmp	word ptr [bp-0Ch], 0	;@2E67A
	jae	@@8	;@2E67E
@@5:	push	word ptr [bp-2]	;@2E680
	push	word ptr [bp-4]	;@2E683
	mov	ax, 1	;@2E686
	xor	dx, dx	;@2E689
	push	ax	;@2E68B
	push	dx	;@2E68C
	db	9Ah, 0D2h, 2, 0, 0	; lcall 0, 0x2d2	;@2E68D
	mov	word ptr [bp-0Ah], dx	;@2E692
	mov	word ptr [bp-0Ch], ax	;@2E695
	mov	ax, word ptr [bp-6]	;@2E698
	mov	dx, word ptr [bp-8]	;@2E69B
	add	dx, word ptr [bp-0Ch]	;@2E69E
	adc	ax, word ptr [bp-0Ah]	;@2E6A1
	cmp	ax, 2	;@2E6A4
	jl	@@7	;@2E6A7
	jg	@@6	;@2E6A9
	or	dx, dx	;@2E6AB
	jbe	@@7	;@2E6AD
@@6:	mov	ax, 0Ch	;@2E6AF
	push	ax	;@2E6B2
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2E6B3
@@7:	mov	ax, word ptr [bp-0Ah]	;@2E6B8
	mov	dx, word ptr [bp-0Ch]	;@2E6BB
	add	word ptr [bp-8], dx	;@2E6BE
	adc	word ptr [bp-6], ax	;@2E6C1
	les	bx, dword ptr [bp+6]	;@2E6C4
	mov	ax, word ptr [bp-0Ch]	;@2E6C7
	mov	word ptr es:[bx], ax	;@2E6CA
@@8:	mov	dx, word ptr [bp-6]	;@2E6CD
	mov	ax, word ptr [bp-8]	;@2E6D0
	pop	si	;@2E6D3
	mov	sp, bp	;@2E6D4
	pop	bp	;@2E6D6
	retf	6	;@2E6D7
@@9:	push	bp	;@2E6DA
	mov	bp, sp	;@2E6DB
	sub	sp, 6	;@2E6DD
	push	word ptr [bp+6]	;@2E6E0
	push	ss	;@2E6E3
	lea	ax, [bp-6]	;@2E6E4
	push	ax	;@2E6E7
	push	cs	;@2E6E8
	call	C17MEASURE	;@2E6E9
	mov	word ptr [bp-2], dx	;@2E6EC
	mov	word ptr [bp-4], ax	;@2E6EF
	db	9Ah, 2Ah, 0, 70h, 3	; lcall 0x370, 0x2a	;@2E6F2
	mov	word ptr [bp-6], ax	;@2E6F7
	jmp	short @@11	;@2E6FA
@@10:	db	9Ah, 2Ah, 0, 70h, 3	; lcall 0x370, 0x2a	;@2E6FC
	sub	word ptr [bp-4], 0	;@2E701
	sbb	word ptr [bp-2], 1	;@2E705
@@11:	cmp	word ptr [bp-2], 1	;@2E709
	jg	@@10	;@2E70D
	jne	@@12	;@2E70F
	cmp	word ptr [bp-4], 0	;@2E711
	ja	@@10	;@2E715
@@12:	mov	ax, word ptr [bp-6]	;@2E717
	mov	sp, bp	;@2E71A
	pop	bp	;@2E71C
	retf	2	;@2E71D
	push	bp	;@2E720
	mov	bp, sp	;@2E721
	sub	sp, 0Ch	;@2E723
	push	si	;@2E726
	push	di	;@2E727
	mov	si, word ptr [bp+6]	;@2E728
	mov	al, byte ptr ds:[65CAh]	;@2E72B
	mov	ah, 0	;@2E72E
	or	ax, ax	;@2E730
	jne	@@13	;@2E732
	jmp	@@22	;@2E734
@@13:	push	si	;@2E737
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@2E738
	mov	word ptr [bp-0Ch], ax	;@2E73D
	push	word ptr [bp-0Ch]	;@2E740
	call	dword ptr ds:[8350h]	;@2E743
	push	ax	;@2E747
	call	dword ptr ds:[89F4h]	;@2E748
	mov	es, word ptr ds:[662Ch]	;@2E74C
	push	word ptr es:[si+4]	;@2E750
	push	ss	;@2E754
	lea	ax, [bp-6]	;@2E755
	push	ax	;@2E758
	push	cs	;@2E759
	call	C17MEASURE	;@2E75A
	mov	word ptr [bp-2], dx	;@2E75D
	mov	word ptr [bp-4], ax	;@2E760
	cmp	word ptr [bp-6], 0	;@2E763
	je	@@14	;@2E767
	push	word ptr [bp-6]	;@2E769
	call	dword ptr ds:[89F8h]	;@2E76C
	mov	ax, 1	;@2E770
	xor	dx, dx	;@2E773
	sub	dx, word ptr [bp-6]	;@2E775
	sbb	ax, 0	;@2E778
	mov	word ptr [bp-8], ax	;@2E77B
	mov	word ptr [bp-0Ah], dx	;@2E77E
	mov	ax, word ptr [bp-6]	;@2E781
	sub	word ptr [bp-4], ax	;@2E784
	sbb	word ptr [bp-2], 0	;@2E787
	jmp	short @@15	;@2E78B
@@14:	mov	word ptr [bp-8], 1	;@2E78D
	mov	word ptr [bp-0Ah], 0	;@2E792
@@15:	push	word ptr [bp-0Ch]	;@2E797
	call	dword ptr ds:[89ECh]	;@2E79A
	push	word ptr [bp-0Ch]	;@2E79E
	call	dword ptr ds:[8350h]	;@2E7A1
	mov	di, ax	;@2E7A5
	jmp	short @@21	;@2E7A7
@@16:	push	di	;@2E7A9
	call	dword ptr ds:[89F4h]	;@2E7AA
	mov	ax, word ptr [bp-8]	;@2E7AE
	mov	dx, word ptr [bp-0Ah]	;@2E7B1
	cmp	ax, word ptr [bp-2]	;@2E7B4
	jl	@@18	;@2E7B7
	jg	@@17	;@2E7B9
	cmp	dx, word ptr [bp-4]	;@2E7BB
	jbe	@@18	;@2E7BE
@@17:	mov	ax, word ptr [bp-2]	;@2E7C0
	mov	dx, word ptr [bp-4]	;@2E7C3
	mov	word ptr [bp-8], ax	;@2E7C6
	mov	word ptr [bp-0Ah], dx	;@2E7C9
@@18:	cmp	word ptr [bp-8], 1	;@2E7CC
	jne	@@19	;@2E7D0
	cmp	word ptr [bp-0Ah], 0	;@2E7D2
	jne	@@19	;@2E7D6
	mov	ax, 8000h	;@2E7D8
	push	ax	;@2E7DB
	call	dword ptr ds:[89F8h]	;@2E7DC
	mov	ax, 8000h	;@2E7E0
	push	ax	;@2E7E3
	jmp	short @@20	;@2E7E4
@@19:	push	word ptr [bp-0Ah]	;@2E7E6
@@20:	call	dword ptr ds:[89F8h]	;@2E7E9
	mov	ax, word ptr [bp-8]	;@2E7ED
	mov	dx, word ptr [bp-0Ah]	;@2E7F0
	sub	word ptr [bp-4], dx	;@2E7F3
	sbb	word ptr [bp-2], ax	;@2E7F6
	mov	word ptr [bp-8], 1	;@2E7F9
	mov	word ptr [bp-0Ah], 0	;@2E7FE
	inc	di	;@2E803
@@21:	mov	ax, word ptr [bp-4]	;@2E804
	or	ax, word ptr [bp-2]	;@2E807
	jne	@@16	;@2E80A
@@22:	pop	di	;@2E80C
	pop	si	;@2E80D
	mov	sp, bp	;@2E80E
	pop	bp	;@2E810
	retf	2	;@2E811
	push	bp	;@2E814
	mov	bp, sp	;@2E815
	sub	sp, 6	;@2E817
	push	si	;@2E81A
	push	di	;@2E81B
	mov	si, word ptr [bp+6]	;@2E81C
	mov	al, byte ptr ds:[65CAh]	;@2E81F
	mov	ah, 0	;@2E822
	or	ax, ax	;@2E824
	jne	@@23	;@2E826
	xor	ax, ax	;@2E828
	jmp	short @@26	;@2E82A
@@23:	push	si	;@2E82C
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@2E82D
	mov	di, ax	;@2E832
	push	di	;@2E834
	call	dword ptr ds:[8350h]	;@2E835
	cmp	ax, 0FFFFh	;@2E839
	jne	@@24	;@2E83C
	push	di	;@2E83E
	mov	es, word ptr ds:[662Ch]	;@2E83F
	push	word ptr es:[si+4]	;@2E843
	push	cs	;@2E847
	call	@@9	;@2E848
	push	ax	;@2E84B
	call	dword ptr ds:[835Ch]	;@2E84C
@@24:	push	di	;@2E850
	call	dword ptr ds:[8350h]	;@2E851
	push	ax	;@2E855
	call	dword ptr ds:[89F4h]	;@2E856
	mov	word ptr [bp-2], ax	;@2E85A
	push	di	;@2E85D
	call	dword ptr ds:[89ECh]	;@2E85E
	mov	es, word ptr ds:[662Ch]	;@2E862
	mov	bx, word ptr es:[si+4]	;@2E866
	mov	es, word ptr ds:[65B6h]	;@2E86A
	push	word ptr es:[bx+7]	;@2E86E
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@2E872
	mov	word ptr [bp-4], dx	;@2E877
	mov	word ptr [bp-6], ax	;@2E87A
	push	word ptr [bp-4]	;@2E87D
	push	word ptr [bp-6]	;@2E880
	db	9Ah, 20h, 0, 10h, 4	; lcall 0x410, 0x20	;@2E883
	or	ax, ax	;@2E888
	jge	@@25	;@2E88A
	push	word ptr [bp-4]	;@2E88C
	push	word ptr [bp-6]	;@2E88F
	mov	ax, 1	;@2E892
	xor	dx, dx	;@2E895
	push	ax	;@2E897
	push	dx	;@2E898
	db	9Ah, 0D2h, 2, 0, 0	; lcall 0, 0x2d2	;@2E899
	push	ax	;@2E89E
	call	dword ptr ds:[89F8h]	;@2E89F
@@25:	mov	ax, word ptr [bp-2]	;@2E8A3
@@26:	pop	di	;@2E8A6
	pop	si	;@2E8A7
	mov	sp, bp	;@2E8A8
	pop	bp	;@2E8AA
	retf	2	;@2E8AB
@@27:	push	bp	;@2E8AE
	mov	bp, sp	;@2E8AF
	dec	sp	;@2E8B1
	dec	sp	;@2E8B2
	db	9Ah, 5Ch, 0, 88h, 4	; lcall 0x488, 0x5c	;@2E8B3
	cmp	dx, 1	;@2E8B8
	jne	@@30	;@2E8BB
	or	ax, ax	;@2E8BD
	jne	@@30	;@2E8BF
	cmp	byte ptr [bp+6], 0	;@2E8C1
	je	@@28	;@2E8C5
	db	9Ah, 2Ah, 0, 70h, 3	; lcall 0x370, 0x2a	;@2E8C7
	jmp	short @@29	;@2E8CC
@@28:	xor	ax, ax	;@2E8CE
	push	ax	;@2E8D0
	call	dword ptr ds:[89F4h]	;@2E8D1
	mov	word ptr [bp-2], ax	;@2E8D5
	inc	ax	;@2E8D8
@@29:	push	ax	;@2E8D9
	call	dword ptr ds:[89F4h]	;@2E8DA
@@30:	mov	sp, bp	;@2E8DE
	pop	bp	;@2E8E0
	retf	2	;@2E8E1
	push	bp	;@2E8E4
	mov	bp, sp	;@2E8E5
	sub	sp, 4	;@2E8E7
	mov	al, byte ptr ds:[65CAh]	;@2E8EA
	mov	ah, 0	;@2E8ED
	or	ax, ax	;@2E8EF
	je	@@36	;@2E8F1
	db	9Ah, 5Ch, 0, 88h, 4	; lcall 0x488, 0x5c	;@2E8F3
	mov	bx, 1	;@2E8F8
	xor	cx, cx	;@2E8FB
	sub	cx, ax	;@2E8FD
	sbb	bx, dx	;@2E8FF
	mov	word ptr [bp-2], bx	;@2E901
	mov	word ptr [bp-4], cx	;@2E904
@@31:	mov	ax, word ptr [bp-2]	;@2E907
	mov	dx, word ptr [bp-4]	;@2E90A
	cmp	ax, word ptr [bp+0Ah]	;@2E90D
	jl	@@33	;@2E910
	jg	@@32	;@2E912
	cmp	dx, word ptr [bp+8]	;@2E914
	jbe	@@33	;@2E917
@@32:	mov	ax, word ptr [bp+0Ah]	;@2E919
	mov	dx, word ptr [bp+8]	;@2E91C
	mov	word ptr [bp-2], ax	;@2E91F
	mov	word ptr [bp-4], dx	;@2E922
@@33:	cmp	word ptr [bp-2], 1	;@2E925
	jne	@@34	;@2E929
	cmp	word ptr [bp-4], 0	;@2E92B
	jne	@@34	;@2E92F
	mov	ax, 8000h	;@2E931
	push	ax	;@2E934
	call	dword ptr ds:[89F8h]	;@2E935
	mov	ax, 8000h	;@2E939
	push	ax	;@2E93C
	jmp	short @@35	;@2E93D
@@34:	push	word ptr [bp-4]	;@2E93F
@@35:	call	dword ptr ds:[89F8h]	;@2E942
	mov	ax, word ptr [bp-2]	;@2E946
	mov	dx, word ptr [bp-4]	;@2E949
	sub	word ptr [bp+8], dx	;@2E94C
	sbb	word ptr [bp+0Ah], ax	;@2E94F
	mov	ax, word ptr [bp+8]	;@2E952
	or	ax, word ptr [bp+0Ah]	;@2E955
	je	@@36	;@2E958
	mov	word ptr [bp-2], 1	;@2E95A
	mov	word ptr [bp-4], 0	;@2E95F
	mov	al, byte ptr [bp+6]	;@2E964
	push	ax	;@2E967
	push	cs	;@2E968
	call	@@27	;@2E969
	jmp	@@31	;@2E96C
@@36:	mov	sp, bp	;@2E96E
	pop	bp	;@2E970
	retf	6	;@2E971
O073	ends

G2E974	segment byte public 'CODE'
	db	16h, 3, 0EAh, 2, 0D6h, 2, 0BCh, 2, 0A6h, 2, 95h, 2, 50h, 2, 5Bh	;@2E974
	db	1, 1Fh, 1, 15h, 1, 0D6h, 0, 0B0h, 0, 89h, 0, 60h, 0, 49h, 0, 2Bh
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G2E974	ends

O074	segment para public 'CODE'
	assume	cs:O074
ADJUST_THIS_ARGUMENT:	inc	bp	;@2E9A0
	push	bp	;@2E9A1
	mov	bp, sp	;@2E9A2
	sub	sp, 8	;@2E9A4
	push	si	;@2E9A7
	push	di	;@2E9A8
	mov	di, word ptr [bp+6]	;@2E9A9
	mov	es, word ptr ds:[83A2h]	;@2E9AC
	mov	si, word ptr es:[di+0Ah]	;@2E9B0
	mov	es, word ptr ds:[65B6h]	;@2E9B4
	mov	bx, word ptr [bp+4]	;@2E9B8
	mov	bx, word ptr es:[bx]	;@2E9BB
	mov	al, byte ptr [bx+9EAh]	;@2E9BE
	mov	ah, 0	;@2E9C2
	test	ax, 40h	;@2E9C4
	je	@@2	;@2E9C7
	mov	es, word ptr ds:[83A2h]	;@2E9C9
	cmp	word ptr es:[si], 1	;@2E9CD
	jne	@@2	;@2E9D1
	mov	bx, word ptr es:[si+8]	;@2E9D3
	mov	es, word ptr ds:[65B6h]	;@2E9D7
	cmp	word ptr es:[bx], 12h	;@2E9DB
	jne	@@2	;@2E9DF
	mov	es, word ptr ds:[83A2h]	;@2E9E1
	mov	bx, word ptr es:[si+0Ah]	;@2E9E5
	mov	es, word ptr ds:[662Ch]	;@2E9E9
	test	word ptr es:[bx+0Ah], 40h	;@2E9ED
	je	@@1	;@2E9F3
	mov	es, word ptr ds:[83A2h]	;@2E9F5
	mov	bx, word ptr es:[di+0Ch]	;@2E9F9
	mov	al, byte ptr es:[bx+6]	;@2E9FD
	mov	ah, 0	;@2EA01
	test	ax, 40h	;@2EA03
	je	@@2	;@2EA06
@@1:	mov	es, word ptr ds:[83A2h]	;@2EA08
	mov	bx, word ptr es:[si+0Ah]	;@2EA0C
	mov	es, word ptr ds:[662Ch]	;@2EA10
	mov	al, byte ptr es:[bx+6]	;@2EA14
	mov	ah, 0	;@2EA18
	test	ax, 10h	;@2EA1A
	jne	@@3	;@2EA1D
@@2:	mov	ax, 1	;@2EA1F
	jmp	short @@4	;@2EA22
@@3:	xor	ax, ax	;@2EA24
@@4:	mov	byte ptr [bp-5], al	;@2EA26
	cmp	byte ptr [bp-5], 0	;@2EA29
	je	@@5	;@2EA2D
	mov	ax, word ptr ds:[6654h]	;@2EA2F
	jmp	short @@6	;@2EA32
@@5:	mov	es, word ptr ds:[83A2h]	;@2EA34
	mov	bx, word ptr es:[di+0Ch]	;@2EA38
	mov	bx, word ptr es:[bx+0Ch]	;@2EA3C
	mov	ax, word ptr es:[bx+8]	;@2EA40
@@6:	mov	word ptr [bp-8], ax	;@2EA44
	mov	es, word ptr ds:[83A2h]	;@2EA47
	cmp	word ptr es:[si], 1	;@2EA4B
	jne	@@7	;@2EA4F
	mov	bx, word ptr es:[si+8]	;@2EA51
	mov	es, word ptr ds:[65B6h]	;@2EA55
	cmp	word ptr es:[bx], 12h	;@2EA59
	jne	@@7	;@2EA5D
	mov	es, word ptr ds:[83A2h]	;@2EA5F
	mov	bx, word ptr es:[si+0Ah]	;@2EA63
	mov	es, word ptr ds:[662Ch]	;@2EA67
	test	byte ptr es:[bx+6], 10h	;@2EA6B
	je	@@7	;@2EA70
	mov	es, word ptr ds:[83A2h]	;@2EA72
	push	word ptr es:[si+0Ah]	;@2EA76
	push	word ptr [bp-8]	;@2EA7A
	db	9Ah, 2Fh, 0, 40h, 5	; lcall 0x540, 0x2f	;@2EA7D
	mov	ah, 0	;@2EA82
	or	ax, ax	;@2EA84
	jne	@@7	;@2EA86
	mov	ax, 0B6h	;@2EA88
	push	ax	;@2EA8B
	mov	es, word ptr ds:[83A2h]	;@2EA8C
	push	word ptr es:[si+0Ah]	;@2EA90
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@2EA94
	push	dx	;@2EA99
	push	ax	;@2EA9A
	xor	ax, ax	;@2EA9B
	xor	dx, dx	;@2EA9D
	push	ax	;@2EA9F
	push	dx	;@2EAA0
	push	di	;@2EAA1
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@2EAA2
	jmp	@@11	;@2EAA7
@@7:	cmp	byte ptr [bp-5], 0	;@2EAAA
	je	@@8	;@2EAAE
	jmp	@@10	;@2EAB0
@@8:	mov	es, word ptr ds:[83A2h]	;@2EAB3
	mov	bx, word ptr es:[si+0Ah]	;@2EAB7
	mov	es, word ptr ds:[662Ch]	;@2EABB
	mov	bx, word ptr es:[bx]	;@2EABF
	mov	ax, word ptr es:[bx+4]	;@2EAC2
	mov	word ptr [bp-2], ax	;@2EAC6
	push	word ptr [bp-8]	;@2EAC9
	push	word ptr [bp-2]	;@2EACC
	mov	ax, 1	;@2EACF
	push	ax	;@2EAD2
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@2EAD3
	mov	ah, 0	;@2EAD8
	or	ax, ax	;@2EADA
	jne	@@9	;@2EADC
	mov	es, word ptr ds:[83A2h]	;@2EADE
	mov	bx, word ptr es:[di+0Ch]	;@2EAE2
	push	word ptr es:[bx+0Ch]	;@2EAE6
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@2EAEA
	mov	word ptr [bp-4], ax	;@2EAEF
	push	word ptr [bp-4]	;@2EAF2
	push	word ptr [bp+4]	;@2EAF5
	mov	es, word ptr ds:[83A2h]	;@2EAF8
	push	word ptr es:[si+0Eh]	;@2EAFC
	push	word ptr [bp-2]	;@2EB00
	mov	al, 0	;@2EB03
	push	ax	;@2EB05
	push	ax	;@2EB06
	db	9Ah, 25h, 0, 30h, 5	; lcall 0x530, 0x25	;@2EB07
	mov	word ptr [bp-4], ax	;@2EB0C
	push	word ptr [bp-4]	;@2EB0F
	db	9Ah, 3Eh, 0, 0F8h, 1	; lcall 0x1f8, 0x3e	;@2EB12
	mov	es, word ptr ds:[83A2h]	;@2EB17
	mov	bx, word ptr es:[di+0Ch]	;@2EB1B
	mov	word ptr es:[bx+0Ch], ax	;@2EB1F
@@9:	mov	es, word ptr ds:[83A2h]	;@2EB23
	mov	bx, word ptr es:[si+0Ah]	;@2EB27
	mov	es, word ptr ds:[662Ch]	;@2EB2B
	test	word ptr es:[bx+0Ah], 40h	;@2EB2F
	je	@@10	;@2EB35
	mov	es, word ptr ds:[83A2h]	;@2EB37
	mov	bx, word ptr es:[di+0Ch]	;@2EB3B
	test	byte ptr es:[bx+6], 40h	;@2EB3F
	je	@@10	;@2EB44
	mov	ax, word ptr es:[di+0Ch]	;@2EB46
	mov	word ptr [bp-4], ax	;@2EB4A
	mov	bx, word ptr [bp-4]	;@2EB4D
	mov	ax, word ptr es:[bx+0Ah]	;@2EB50
	mov	word ptr es:[di+0Ch], ax	;@2EB54
	mov	word ptr es:[bx+0Ah], 0	;@2EB58
	push	word ptr [bp-4]	;@2EB5E
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@2EB61
@@10:	mov	ax, di	;@2EB66
@@11:	pop	di	;@2EB68
	pop	si	;@2EB69
	mov	sp, bp	;@2EB6A
	pop	bp	;@2EB6C
	dec	bp	;@2EB6D
	ret	4	;@2EB6E
L2EB71:	push	bp	;@2EB71
	mov	bp, sp	;@2EB72
	sub	sp, 0Ch	;@2EB74
	push	si	;@2EB77
	push	di	;@2EB78
	mov	di, word ptr [bp+8]	;@2EB79
	mov	es, word ptr ds:[83A2h]	;@2EB7C
	mov	si, word ptr es:[di+0Ah]	;@2EB80
	cmp	word ptr es:[si], 1	;@2EB84
	jne	@@1	;@2EB88
	mov	bx, word ptr es:[si+8]	;@2EB8A
	mov	es, word ptr ds:[65B6h]	;@2EB8E
	cmp	word ptr es:[bx], 12h	;@2EB92
	jne	@@1	;@2EB96
	mov	es, word ptr ds:[83A2h]	;@2EB98
	mov	bx, word ptr es:[si+0Ah]	;@2EB9C
	mov	es, word ptr ds:[662Ch]	;@2EBA0
	cmp	word ptr es:[bx+13h], 0	;@2EBA4
	je	@@1	;@2EBA9
	mov	es, word ptr ds:[83A2h]	;@2EBAB
	mov	bx, word ptr es:[si+0Ah]	;@2EBAF
	mov	es, word ptr ds:[662Ch]	;@2EBB3
	cmp	word ptr es:[bx+0Fh], 2	;@2EBB7
	jne	@@2	;@2EBBC
@@1:	jmp	@@6	;@2EBBE
@@2:	mov	es, word ptr ds:[83A2h]	;@2EBC1
	mov	ax, word ptr es:[di+0Ch]	;@2EBC5
	jmp	short @@4	;@2EBC9
@@3:	lea	ax, [bp-0Ah]	;@2EBCB
	push	ss	;@2EBCE
	push	ax	;@2EBCF
	mov	bx, word ptr [bp-2]	;@2EBD0
	mov	es, word ptr ds:[83A2h]	;@2EBD3
	mov	ax, word ptr es:[bx+0Ch]	;@2EBD7
	add	ax, 14h	;@2EBDB
	push	word ptr ds:[83A2h]	;@2EBDE
	push	ax	;@2EBE2
	mov	cx, 6	;@2EBE3
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2EBE6
	mov	bx, word ptr [bp-2]	;@2EBEB
	mov	es, word ptr ds:[83A2h]	;@2EBEE
	push	word ptr es:[bx+0Ch]	;@2EBF2
	xor	ax, ax	;@2EBF6
	push	ax	;@2EBF8
	push	ax	;@2EBF9
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2EBFA
	push	ax	;@2EBFF
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@2EC00
	push	ax	;@2EC05
	push	ss	;@2EC06
	lea	ax, [bp-0Bh]	;@2EC07
	push	ax	;@2EC0A
	db	9Ah, 75h, 0, 0D8h, 2	; lcall 0x2d8, 0x75	;@2EC0B
	mov	bx, word ptr [bp-2]	;@2EC10
	mov	es, word ptr ds:[83A2h]	;@2EC13
	mov	word ptr es:[bx+0Ch], ax	;@2EC17
	mov	ax, word ptr es:[bx+0Ch]	;@2EC1B
	add	ax, 14h	;@2EC1F
	push	word ptr ds:[83A2h]	;@2EC22
	push	ax	;@2EC26
	lea	ax, [bp-0Ah]	;@2EC27
	push	ss	;@2EC2A
	push	ax	;@2EC2B
	mov	cx, 6	;@2EC2C
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2EC2F
	mov	bx, word ptr [bp-2]	;@2EC34
	mov	es, word ptr ds:[83A2h]	;@2EC37
	mov	ax, word ptr es:[bx+0Ah]	;@2EC3B
@@4:	mov	word ptr [bp-2], ax	;@2EC3F
	cmp	word ptr [bp-2], 0	;@2EC42
	jne	@@3	;@2EC46
	push	di	;@2EC48
	mov	es, word ptr ds:[83A2h]	;@2EC49
	push	word ptr es:[si+0Ah]	;@2EC4D
	xor	ax, ax	;@2EC51
	push	ax	;@2EC53
	push	ax	;@2EC54
	db	9Ah, 2Fh, 0, 8, 3	; lcall 0x308, 0x2f	;@2EC55
	mov	word ptr [bp-4], ax	;@2EC5A
	cmp	word ptr [bp-4], 0	;@2EC5D
	jne	@@5	;@2EC61
	mov	ax, 0DCh	;@2EC63
	push	ax	;@2EC66
	push	di	;@2EC67
	push	word ptr [bp+6]	;@2EC68
	db	9Ah, 34h, 0, 0C8h, 2	; lcall 0x2c8, 0x34	;@2EC6B
	push	dx	;@2EC70
	push	ax	;@2EC71
	xor	ax, ax	;@2EC72
	xor	dx, dx	;@2EC74
	push	ax	;@2EC76
	push	dx	;@2EC77
	push	di	;@2EC78
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@2EC79
	jmp	short @@7	;@2EC7E
@@5:	mov	es, word ptr ds:[83A2h]	;@2EC80
	mov	ax, word ptr [bp-4]	;@2EC84
	mov	word ptr es:[si+0Ah], ax	;@2EC87
	and	byte ptr es:[si+6], 0FEh	;@2EC8B
	push	si	;@2EC90
	xor	ax, ax	;@2EC91
	push	ax	;@2EC93
	db	9Ah, 25h, 0, 0D8h, 1	; lcall 0x1d8, 0x25	;@2EC94
	mov	es, word ptr ds:[83A2h]	;@2EC99
	mov	word ptr es:[di+0Ah], ax	;@2EC9D
@@6:	mov	ax, di	;@2ECA1
@@7:	pop	di	;@2ECA3
	pop	si	;@2ECA4
	mov	sp, bp	;@2ECA5
	pop	bp	;@2ECA7
	retf	4	;@2ECA8
@@8:	push	bp	;@2ECAB
	mov	bp, sp	;@2ECAC
	dec	sp	;@2ECAE
	dec	sp	;@2ECAF
	push	si	;@2ECB0
	push	di	;@2ECB1
	mov	di, word ptr [bp+8]	;@2ECB2
	push	di	;@2ECB5
	db	9Ah, 20h, 0, 38h, 2	; lcall 0x238, 0x20	;@2ECB6
	mov	word ptr [bp-2], ax	;@2ECBB
	mov	ax, 30h	;@2ECBE
	push	ax	;@2ECC1
	push	word ptr [bp+6]	;@2ECC2
	push	word ptr [bp-2]	;@2ECC5
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@2ECC8
	push	ax	;@2ECCD
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2ECCE
	mov	si, ax	;@2ECD3
	mov	es, word ptr ds:[65B6h]	;@2ECD5
	mov	bx, word ptr es:[di+5]	;@2ECD9
	mov	es, word ptr ds:[615Ah]	;@2ECDD
	test	word ptr es:[bx+18h], 100h	;@2ECE1
	je	@@9	;@2ECE7
	mov	ax, word ptr ds:[64B6h]	;@2ECE9
	jmp	short @@10	;@2ECEC
@@9:	mov	ax, word ptr ds:[636Eh]	;@2ECEE
@@10:	push	ax	;@2ECF1
	mov	ax, 16h	;@2ECF2
	push	ax	;@2ECF5
	push	si	;@2ECF6
	push	word ptr [bp+0Ah]	;@2ECF7
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2ECFA
	push	ax	;@2ECFF
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@2ED00
	mov	si, ax	;@2ED05
	mov	ax, 18h	;@2ED07
	push	ax	;@2ED0A
	push	si	;@2ED0B
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@2ED0C
	mov	si, ax	;@2ED11
	push	si	;@2ED13
	xor	ax, ax	;@2ED14
	push	ax	;@2ED16
	push	ax	;@2ED17
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2ED18
	mov	si, ax	;@2ED1D
	pop	di	;@2ED1F
	pop	si	;@2ED20
	mov	sp, bp	;@2ED21
	pop	bp	;@2ED23
	retf	6	;@2ED24
	push	bp	;@2ED27
	mov	bp, sp	;@2ED28
	sub	sp, 0Eh	;@2ED2A
	push	si	;@2ED2D
	push	di	;@2ED2E
	mov	di, word ptr [bp+0Ah]	;@2ED2F
	mov	es, word ptr ds:[83A2h]	;@2ED32
	mov	si, word ptr es:[di+0Ah]	;@2ED36
	mov	word ptr [bp-2], 0	;@2ED3A
	cmp	word ptr es:[si+0Eh], 0	;@2ED3F
	jne	@@12	;@2ED44
	mov	bx, word ptr es:[si+0Ah]	;@2ED46
	mov	es, word ptr ds:[662Ch]	;@2ED4A
	mov	bx, word ptr es:[bx+4]	;@2ED4E
	mov	es, word ptr ds:[65B6h]	;@2ED52
	cmp	word ptr es:[bx], 12h	;@2ED56
	jne	@@12	;@2ED5A
	mov	es, word ptr ds:[83A2h]	;@2ED5C
	mov	bx, word ptr es:[si+0Ah]	;@2ED60
	mov	es, word ptr ds:[662Ch]	;@2ED64
	test	word ptr es:[bx+0Ah], 100h	;@2ED68
	je	@@11	;@2ED6E
	mov	ax, 13Ch	;@2ED70
	push	ax	;@2ED73
	mov	es, word ptr ds:[83A2h]	;@2ED74
	push	word ptr es:[si+0Ah]	;@2ED78
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@2ED7C
	push	dx	;@2ED81
	push	ax	;@2ED82
	xor	ax, ax	;@2ED83
	xor	dx, dx	;@2ED85
	push	ax	;@2ED87
	push	dx	;@2ED88
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@2ED89
	jmp	short @@12	;@2ED8E
@@11:	mov	es, word ptr ds:[83A2h]	;@2ED90
	mov	bx, word ptr es:[si+0Ah]	;@2ED94
	mov	es, word ptr ds:[662Ch]	;@2ED98
	mov	ax, word ptr es:[bx+15h]	;@2ED9C
	mov	word ptr [bp-2], ax	;@2EDA0
@@12:	cmp	word ptr [bp-2], 0	;@2EDA3
	ja	@@13	;@2EDA7
	jmp	@@22	;@2EDA9
@@13:	mov	es, word ptr ds:[83A2h]	;@2EDAC
	mov	ax, word ptr es:[si+8]	;@2EDB0
	mov	word ptr [bp-6], ax	;@2EDB4
	mov	es, word ptr ds:[65B6h]	;@2EDB7
	mov	bx, word ptr [bp-6]	;@2EDBB
	mov	bx, word ptr es:[bx]	;@2EDBE
	mov	al, byte ptr [bx+9EAh]	;@2EDC1
	mov	ah, 0	;@2EDC5
	test	ax, 14h	;@2EDC7
	jne	@@16	;@2EDCA
	mov	bx, word ptr [bp-6]	;@2EDCC
	test	byte ptr es:[bx+0Ch], 1	;@2EDCF
	je	@@14	;@2EDD4
	mov	ax, 1	;@2EDD6
	jmp	short @@15	;@2EDD9
@@14:	xor	ax, ax	;@2EDDB
@@15:	mov	byte ptr [bp-0Dh], al	;@2EDDD
	push	word ptr [bp-6]	;@2EDE0
	xor	ax, ax	;@2EDE3
	push	ax	;@2EDE5
	mov	al, 0	;@2EDE6
	push	ax	;@2EDE8
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@2EDE9
	mov	word ptr [bp-6], ax	;@2EDEE
	jmp	short @@19	;@2EDF1
@@16:	mov	es, word ptr ds:[65B6h]	;@2EDF3
	mov	bx, word ptr [bp-6]	;@2EDF7
	cmp	word ptr es:[bx], 0Fh	;@2EDFA
	jne	@@17	;@2EDFE
	mov	ax, 1	;@2EE00
	jmp	short @@18	;@2EE03
@@17:	xor	ax, ax	;@2EE05
@@18:	mov	byte ptr [bp-0Dh], al	;@2EE07
@@19:	mov	es, word ptr ds:[83A2h]	;@2EE0A
	mov	bx, word ptr es:[di+0Ch]	;@2EE0E
	push	word ptr es:[bx+0Ch]	;@2EE12
	xor	ax, ax	;@2EE16
	push	ax	;@2EE18
	push	ax	;@2EE19
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2EE1A
	push	ax	;@2EE1F
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@2EE20
	mov	es, word ptr ds:[83A2h]	;@2EE25
	mov	bx, word ptr es:[di+0Ch]	;@2EE29
	mov	word ptr es:[bx+0Ch], ax	;@2EE2D
	mov	bx, word ptr es:[di+0Ch]	;@2EE31
	mov	bx, word ptr es:[bx+0Ch]	;@2EE35
	mov	ax, word ptr es:[bx+8]	;@2EE39
	mov	word ptr [bp-8], ax	;@2EE3D
	push	si	;@2EE40
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@2EE41
	mov	es, word ptr ds:[83A2h]	;@2EE46
	mov	bx, word ptr es:[di+0Ch]	;@2EE4A
	push	word ptr es:[bx+0Ch]	;@2EE4E
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@2EE52
	mov	word ptr [bp-0Ah], ax	;@2EE57
	push	ss	;@2EE5A
	lea	ax, [bp-0Ah]	;@2EE5B
	push	ax	;@2EE5E
	push	word ptr [bp+8]	;@2EE5F
	push	word ptr [bp+6]	;@2EE62
	db	9Ah, 61h, 0, 0D8h, 2	; lcall 0x2d8, 0x61	;@2EE65
	push	word ptr [bp-0Ah]	;@2EE6A
	xor	ax, ax	;@2EE6D
	push	ax	;@2EE6F
	push	ax	;@2EE70
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2EE71
	mov	word ptr [bp-0Ah], ax	;@2EE76
	push	word ptr ds:[60E4h]	;@2EE79
	mov	ax, word ptr [bp-2]	;@2EE7D
	dec	ax	;@2EE80
	xor	dx, dx	;@2EE81
	push	dx	;@2EE83
	push	ax	;@2EE84
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2EE85
	push	ax	;@2EE8A
	push	word ptr [bp-8]	;@2EE8B
	push	word ptr [bp-0Ah]	;@2EE8E
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@2EE91
	push	ax	;@2EE96
	push	cs	;@2EE97
	call	@@8	;@2EE98
	mov	word ptr [bp-4], ax	;@2EE9B
	mov	ax, 2Fh	;@2EE9E
	push	ax	;@2EEA1
	push	word ptr [bp-4]	;@2EEA2
	cmp	byte ptr [bp-0Dh], 0	;@2EEA5
	je	@@20	;@2EEA9
	mov	ax, word ptr ds:[6382h]	;@2EEAB
	jmp	short @@21	;@2EEAE
@@20:	mov	ax, word ptr ds:[6380h]	;@2EEB0
@@21:	push	ax	;@2EEB3
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@2EEB4
	push	ax	;@2EEB9
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2EEBA
	mov	word ptr [bp-0Ch], ax	;@2EEBF
	mov	ax, 18h	;@2EEC2
	push	ax	;@2EEC5
	push	word ptr [bp-6]	;@2EEC6
	push	word ptr [bp-0Ch]	;@2EEC9
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@2EECC
	push	ax	;@2EED1
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@2EED2
	mov	word ptr [bp-0Ch], ax	;@2EED7
	push	word ptr [bp-0Ah]	;@2EEDA
	xor	ax, ax	;@2EEDD
	push	ax	;@2EEDF
	push	ax	;@2EEE0
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2EEE1
	push	ax	;@2EEE6
	db	9Ah, 3Eh, 0, 0F8h, 1	; lcall 0x1f8, 0x3e	;@2EEE7
	mov	es, word ptr ds:[83A2h]	;@2EEEC
	mov	bx, word ptr es:[di+0Ch]	;@2EEF0
	mov	word ptr es:[bx+0Ch], ax	;@2EEF4
	push	word ptr [bp-0Ch]	;@2EEF8
	push	word ptr [bp-6]	;@2EEFB
	xor	ax, ax	;@2EEFE
	push	ax	;@2EF00
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2EF01
	push	ax	;@2EF06
	db	9Ah, 52h, 0, 0F8h, 1	; lcall 0x1f8, 0x52	;@2EF07
	mov	es, word ptr ds:[83A2h]	;@2EF0C
	mov	word ptr es:[di+0Ah], ax	;@2EF10
@@22:	pop	di	;@2EF14
	pop	si	;@2EF15
	mov	sp, bp	;@2EF16
	pop	bp	;@2EF18
	retf	6	;@2EF19
CHECK_CONST_THIS:	inc	bp	;@2EF1C
	push	bp	;@2EF1D
	mov	bp, sp	;@2EF1E
	push	si	;@2EF20
	push	di	;@2EF21
	mov	di, word ptr [bp+6]	;@2EF22
	mov	si, word ptr [bp+4]	;@2EF25
	mov	es, word ptr ds:[83A2h]	;@2EF28
	mov	bx, word ptr es:[si+8]	;@2EF2C
	mov	es, word ptr ds:[65B6h]	;@2EF30
	test	byte ptr es:[bx+2], 1	;@2EF34
	je	@@2	;@2EF39
	mov	es, word ptr ds:[662Ch]	;@2EF3B
	mov	bx, word ptr es:[di+4]	;@2EF3F
	mov	es, word ptr ds:[65B6h]	;@2EF43
	mov	al, byte ptr es:[bx+2]	;@2EF47
	mov	ah, 0	;@2EF4B
	test	ax, 1	;@2EF4D
	jne	@@2	;@2EF50
	mov	es, word ptr ds:[662Ch]	;@2EF52
	cmp	word ptr es:[di+0Fh], 3	;@2EF56
	je	@@1	;@2EF5B
	cmp	word ptr es:[di+0Fh], 4	;@2EF5D
	je	@@1	;@2EF62
	mov	ax, 186h	;@2EF64
	push	ax	;@2EF67
	push	di	;@2EF68
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@2EF69
	push	dx	;@2EF6E
	push	ax	;@2EF6F
	xor	ax, ax	;@2EF70
	xor	dx, dx	;@2EF72
	push	ax	;@2EF74
	push	dx	;@2EF75
	mov	es, word ptr ds:[83A2h]	;@2EF76
	push	word ptr es:[si+16h]	;@2EF7A
	push	word ptr es:[si+18h]	;@2EF7E
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@2EF82
@@1:	mov	es, word ptr ds:[83A2h]	;@2EF87
	push	word ptr es:[si+8]	;@2EF8B
	db	9Ah, 2Ah, 0, 40h, 2	; lcall 0x240, 0x2a	;@2EF8F
	mov	es, word ptr ds:[83A2h]	;@2EF94
	mov	word ptr es:[si+8], ax	;@2EF98
@@2:	pop	di	;@2EF9C
	pop	si	;@2EF9D
	pop	bp	;@2EF9E
	dec	bp	;@2EF9F
	ret	4	;@2EFA0
	push	bp	;@2EFA3
	mov	bp, sp	;@2EFA4
	sub	sp, 0Eh	;@2EFA6
	push	si	;@2EFA9
	push	di	;@2EFAA
	les	bx, dword ptr [bp+0Ah]	;@2EFAB
	mov	si, word ptr es:[bx]	;@2EFAE
	mov	es, word ptr ds:[83A2h]	;@2EFB1
	mov	bx, word ptr es:[si+0Ah]	;@2EFB5
	mov	ax, word ptr es:[bx+8]	;@2EFB9
	mov	word ptr [bp-0Ah], ax	;@2EFBD
	mov	al, byte ptr es:[si+6]	;@2EFC0
	mov	ah, 0	;@2EFC4
	test	ax, 20h	;@2EFC6
	je	@@3	;@2EFC9
	mov	es, word ptr ds:[65B6h]	;@2EFCB
	mov	bx, word ptr [bp-0Ah]	;@2EFCF
	mov	bx, word ptr es:[bx]	;@2EFD2
	mov	al, byte ptr [bx+9EAh]	;@2EFD5
	mov	ah, 0	;@2EFD9
	test	ax, 40h	;@2EFDB
	jne	@@4	;@2EFDE
@@3:	mov	al, 0	;@2EFE0
	jmp	@@11	;@2EFE2
@@4:	mov	es, word ptr ds:[83A2h]	;@2EFE5
	push	word ptr es:[si+0Ah]	;@2EFE9
	push	ss	;@2EFED
	lea	ax, [bp-7]	;@2EFEE
	push	ax	;@2EFF1
	db	9Ah, 75h, 0, 0D8h, 2	; lcall 0x2d8, 0x75	;@2EFF2
	mov	es, word ptr ds:[83A2h]	;@2EFF7
	mov	word ptr es:[si+0Ah], ax	;@2EFFB
	push	word ptr es:[si+0Ah]	;@2EFFF
	xor	ax, ax	;@2F003
	push	ax	;@2F005
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@2F006
	mov	word ptr [bp-2], ax	;@2F00B
	mov	bx, word ptr [bp-2]	;@2F00E
	mov	es, word ptr ds:[83A2h]	;@2F011
	or	byte ptr es:[bx+6], 40h	;@2F015
	add	ax, 14h	;@2F01A
	push	word ptr ds:[83A2h]	;@2F01D
	push	ax	;@2F021
	mov	ax, si	;@2F022
	add	ax, 14h	;@2F024
	push	word ptr ds:[83A2h]	;@2F027
	push	ax	;@2F02B
	mov	cx, 6	;@2F02C
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2F02F
	mov	es, word ptr ds:[83A2h]	;@2F034
	mov	bx, word ptr es:[si]	;@2F038
	mov	al, byte ptr [bx+0BF5h]	;@2F03B
	mov	ah, 0	;@2F03F
	shl	ax, 1	;@2F041
	mov	bx, ax	;@2F043
	mov	ax, word ptr [bx+639Eh]	;@2F045
	mov	word ptr [bp-6], ax	;@2F049
	cmp	word ptr [bp-0Ah], 0	;@2F04C
	jne	@@5	;@2F050
	xor	ax, ax	;@2F052
	jmp	short @@6	;@2F054
@@5:	push	word ptr [bp-6]	;@2F056
	push	word ptr [bp-0Ah]	;@2F059
	db	9Ah, 25h, 0, 40h, 5	; lcall 0x540, 0x25	;@2F05C
@@6:	mov	word ptr [bp-0Ch], ax	;@2F061
	cmp	word ptr [bp-0Ch], 0	;@2F064
	jne	@@7	;@2F068
	xor	ax, ax	;@2F06A
	jmp	short @@8	;@2F06C
@@7:	mov	bx, word ptr [bp-0Ch]	;@2F06E
	mov	es, word ptr ds:[7AC0h]	;@2F071
	mov	ax, word ptr es:[bx+6]	;@2F075
@@8:	mov	word ptr [bp-0Eh], ax	;@2F079
	mov	ax, 1	;@2F07C
	push	ax	;@2F07F
	xor	ax, ax	;@2F080
	push	ax	;@2F082
	push	word ptr [bp-2]	;@2F083
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2F086
	mov	di, ax	;@2F08B
	add	ax, 14h	;@2F08D
	push	word ptr ds:[83A2h]	;@2F090
	push	ax	;@2F094
	mov	ax, si	;@2F095
	add	ax, 14h	;@2F097
	push	word ptr ds:[83A2h]	;@2F09A
	push	ax	;@2F09E
	mov	cx, 6	;@2F09F
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2F0A2
	push	di	;@2F0A7
	push	word ptr [bp-6]	;@2F0A8
	db	9Ah, 0CAh, 0, 28h, 3	; lcall 0x328, 0xca	;@2F0AB
	push	ax	;@2F0B0
	push	word ptr [bp-0Eh]	;@2F0B1
	push	word ptr [bp+8]	;@2F0B4
	db	9Ah, 2Fh, 0, 8, 3	; lcall 0x308, 0x2f	;@2F0B7
	mov	word ptr [bp-4], ax	;@2F0BC
	cmp	word ptr [bp-4], 0	;@2F0BF
	jne	@@9	;@2F0C3
	push	word ptr [bp-2]	;@2F0C5
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@2F0C8
	push	di	;@2F0CD
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@2F0CE
	jmp	@@3	;@2F0D3
@@9:	push	word ptr [bp-4]	;@2F0D6
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2F0D9
	push	ax	;@2F0DE
	xor	ax, ax	;@2F0DF
	push	ax	;@2F0E1
	db	9Ah, 25h, 0, 0D8h, 1	; lcall 0x1d8, 0x25	;@2F0E2
	mov	es, word ptr ds:[83A2h]	;@2F0E7
	mov	word ptr es:[di+0Ah], ax	;@2F0EB
	mov	ax, word ptr es:[di+0Ah]	;@2F0EF
	add	ax, 14h	;@2F0F3
	push	word ptr ds:[83A2h]	;@2F0F6
	push	ax	;@2F0FA
	mov	ax, si	;@2F0FB
	add	ax, 14h	;@2F0FD
	push	word ptr ds:[83A2h]	;@2F100
	push	ax	;@2F104
	mov	cx, 6	;@2F105
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2F108
	mov	bx, word ptr [bp-4]	;@2F10D
	mov	es, word ptr ds:[662Ch]	;@2F110
	test	byte ptr es:[bx+6], 10h	;@2F114
	je	@@10	;@2F119
	push	word ptr [bp-4]	;@2F11B
	mov	bx, word ptr [bp-2]	;@2F11E
	mov	es, word ptr ds:[83A2h]	;@2F121
	push	word ptr es:[bx+0Ch]	;@2F125
	call	CHECK_CONST_THIS	;@2F129
@@10:	push	di	;@2F12C
	push	word ptr [bp-0Ah]	;@2F12D
	call	ADJUST_THIS_ARGUMENT	;@2F130
	mov	di, ax	;@2F133
	push	si	;@2F135
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@2F136
	push	di	;@2F13B
	push	word ptr [bp+6]	;@2F13C
	db	9Ah, 20h, 0, 0E8h, 1	; lcall 0x1e8, 0x20	;@2F13F
	les	bx, dword ptr [bp+0Ah]	;@2F144
	mov	word ptr es:[bx], ax	;@2F147
	mov	al, 1	;@2F14A
@@11:	pop	di	;@2F14C
	pop	si	;@2F14D
	mov	sp, bp	;@2F14E
	pop	bp	;@2F150
	retf	8	;@2F151
	push	bp	;@2F154
	mov	bp, sp	;@2F155
	sub	sp, 10h	;@2F157
	push	si	;@2F15A
	push	di	;@2F15B
	les	bx, dword ptr [bp+0Ah]	;@2F15C
	mov	si, word ptr es:[bx]	;@2F15F
	mov	es, word ptr ds:[83A2h]	;@2F162
	mov	bx, word ptr es:[si+0Ah]	;@2F166
	mov	ax, word ptr es:[bx+8]	;@2F16A
	mov	word ptr [bp-2], ax	;@2F16E
	mov	al, byte ptr es:[si+6]	;@2F171
	mov	ah, 0	;@2F175
	test	ax, 20h	;@2F177
	je	@@12	;@2F17A
	mov	es, word ptr ds:[65B6h]	;@2F17C
	mov	bx, word ptr [bp-2]	;@2F180
	mov	bx, word ptr es:[bx]	;@2F183
	mov	al, byte ptr [bx+9EAh]	;@2F186
	mov	ah, 0	;@2F18A
	test	ax, 40h	;@2F18C
	jne	@@13	;@2F18F
	mov	es, word ptr ds:[83A2h]	;@2F191
	mov	bx, word ptr es:[si+0Ch]	;@2F195
	mov	bx, word ptr es:[bx+8]	;@2F199
	mov	es, word ptr ds:[65B6h]	;@2F19D
	mov	bx, word ptr es:[bx]	;@2F1A1
	mov	al, byte ptr [bx+9EAh]	;@2F1A4
	mov	ah, 0	;@2F1A8
	test	ax, 40h	;@2F1AA
	jne	@@13	;@2F1AD
@@12:	mov	al, 0	;@2F1AF
	jmp	@@28	;@2F1B1
@@13:	mov	es, word ptr ds:[83A2h]	;@2F1B4
	push	word ptr es:[si+0Ah]	;@2F1B8
	push	ss	;@2F1BC
	lea	ax, [bp-5]	;@2F1BD
	push	ax	;@2F1C0
	db	9Ah, 75h, 0, 0D8h, 2	; lcall 0x2d8, 0x75	;@2F1C1
	mov	es, word ptr ds:[83A2h]	;@2F1C6
	mov	word ptr es:[si+0Ah], ax	;@2F1CA
	push	word ptr es:[si+0Ch]	;@2F1CE
	push	ss	;@2F1D2
	lea	ax, [bp-5]	;@2F1D3
	push	ax	;@2F1D6
	db	9Ah, 75h, 0, 0D8h, 2	; lcall 0x2d8, 0x75	;@2F1D7
	mov	es, word ptr ds:[83A2h]	;@2F1DC
	mov	word ptr es:[si+0Ch], ax	;@2F1E0
	push	word ptr es:[si+0Ch]	;@2F1E4
	xor	ax, ax	;@2F1E8
	push	ax	;@2F1EA
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@2F1EB
	mov	di, ax	;@2F1F0
	mov	byte ptr [bp-6], 0	;@2F1F2
	mov	es, word ptr ds:[83A2h]	;@2F1F6
	cmp	word ptr es:[si], 47h	;@2F1FA
	jne	@@16	;@2F1FE
	mov	es, word ptr ds:[65B6h]	;@2F200
	mov	bx, word ptr [bp-2]	;@2F204
	mov	bx, word ptr es:[bx]	;@2F207
	test	byte ptr [bx+9EAh], 40h	;@2F20A
	je	@@16	;@2F20F
	mov	bx, word ptr [bp-2]	;@2F211
	mov	bx, word ptr es:[bx+5]	;@2F214
	mov	es, word ptr ds:[615Ah]	;@2F218
	test	word ptr es:[bx+18h], 4	;@2F21C
	je	@@14	;@2F222
	mov	ax, 1	;@2F224
	jmp	short @@15	;@2F227
@@14:	xor	ax, ax	;@2F229
@@15:	mov	byte ptr [bp-6], al	;@2F22B
@@16:	mov	es, word ptr ds:[65B6h]	;@2F22E
	mov	bx, word ptr [bp-2]	;@2F232
	mov	bx, word ptr es:[bx]	;@2F235
	mov	al, byte ptr [bx+9EAh]	;@2F238
	mov	ah, 0	;@2F23C
	test	ax, 40h	;@2F23E
	jne	@@17	;@2F241
	mov	word ptr [bp-2], 0	;@2F243
@@17:	cmp	byte ptr [bp-6], 0	;@2F248
	je	@@18	;@2F24C
	push	word ptr ds:[60E4h]	;@2F24E
	xor	ax, ax	;@2F252
	xor	dx, dx	;@2F254
	push	ax	;@2F256
	push	dx	;@2F257
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2F258
	push	ax	;@2F25D
	push	di	;@2F25E
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@2F25F
	mov	di, ax	;@2F264
@@18:	mov	es, word ptr ds:[83A2h]	;@2F266
	push	word ptr es:[si+0Ah]	;@2F26A
	push	di	;@2F26E
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@2F26F
	mov	di, ax	;@2F274
	mov	es, word ptr ds:[83A2h]	;@2F276
	or	byte ptr es:[di+6], 40h	;@2F27A
	mov	bx, word ptr es:[si]	;@2F27F
	mov	al, byte ptr [bx+0BF5h]	;@2F282
	mov	ah, 0	;@2F286
	shl	ax, 1	;@2F288
	mov	bx, ax	;@2F28A
	mov	ax, word ptr [bx+639Eh]	;@2F28C
	mov	word ptr [bp-0Ah], ax	;@2F290
	cmp	word ptr [bp-2], 0	;@2F293
	jne	@@19	;@2F297
	xor	ax, ax	;@2F299
	jmp	short @@20	;@2F29B
@@19:	push	word ptr [bp-0Ah]	;@2F29D
	push	word ptr [bp-2]	;@2F2A0
	db	9Ah, 25h, 0, 40h, 5	; lcall 0x540, 0x25	;@2F2A3
@@20:	mov	word ptr [bp-0Ch], ax	;@2F2A8
	cmp	word ptr [bp-0Ch], 0	;@2F2AB
	jne	@@21	;@2F2AF
	xor	ax, ax	;@2F2B1
	jmp	short @@22	;@2F2B3
@@21:	mov	bx, word ptr [bp-0Ch]	;@2F2B5
	mov	es, word ptr ds:[7AC0h]	;@2F2B8
	mov	ax, word ptr es:[bx+6]	;@2F2BC
@@22:	mov	word ptr [bp-0Eh], ax	;@2F2C0
	mov	ax, 1	;@2F2C3
	push	ax	;@2F2C6
	xor	ax, ax	;@2F2C7
	push	ax	;@2F2C9
	push	di	;@2F2CA
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2F2CB
	mov	word ptr [bp-8], ax	;@2F2D0
	add	ax, 14h	;@2F2D3
	push	word ptr ds:[83A2h]	;@2F2D6
	push	ax	;@2F2DA
	mov	ax, si	;@2F2DB
	add	ax, 14h	;@2F2DD
	push	word ptr ds:[83A2h]	;@2F2E0
	push	ax	;@2F2E4
	mov	cx, 6	;@2F2E5
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2F2E8
	push	word ptr [bp-8]	;@2F2ED
	push	word ptr [bp-0Ah]	;@2F2F0
	db	9Ah, 0CAh, 0, 28h, 3	; lcall 0x328, 0xca	;@2F2F3
	push	ax	;@2F2F8
	push	word ptr [bp-0Eh]	;@2F2F9
	push	word ptr [bp+8]	;@2F2FC
	db	9Ah, 2Fh, 0, 8, 3	; lcall 0x308, 0x2f	;@2F2FF
	mov	word ptr [bp-4], ax	;@2F304
	cmp	word ptr [bp-4], 0	;@2F307
	jne	@@26	;@2F30B
	cmp	byte ptr [bp-6], 0	;@2F30D
	je	@@25	;@2F311
	mov	es, word ptr ds:[83A2h]	;@2F313
	mov	bx, word ptr es:[di+0Ah]	;@2F317
	push	word ptr es:[bx+0Ch]	;@2F31B
	jmp	short @@24	;@2F31F
@@23:	mov	word ptr [bp-10h], di	;@2F321
	mov	es, word ptr ds:[83A2h]	;@2F324
	mov	di, word ptr es:[di+0Ah]	;@2F328
	push	word ptr [bp-10h]	;@2F32C
@@24:	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@2F32F
@@25:	or	di, di	;@2F334
	jne	@@23	;@2F336
	push	word ptr [bp-8]	;@2F338
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@2F33B
	jmp	@@12	;@2F340
@@26:	push	word ptr [bp-4]	;@2F343
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2F346
	push	ax	;@2F34B
	xor	ax, ax	;@2F34C
	push	ax	;@2F34E
	db	9Ah, 25h, 0, 0D8h, 1	; lcall 0x1d8, 0x25	;@2F34F
	mov	bx, word ptr [bp-8]	;@2F354
	mov	es, word ptr ds:[83A2h]	;@2F357
	mov	word ptr es:[bx+0Ah], ax	;@2F35B
	mov	ax, word ptr es:[bx+0Ah]	;@2F35F
	add	ax, 14h	;@2F363
	push	word ptr ds:[83A2h]	;@2F366
	push	ax	;@2F36A
	mov	ax, si	;@2F36B
	add	ax, 14h	;@2F36D
	push	word ptr ds:[83A2h]	;@2F370
	push	ax	;@2F374
	mov	cx, 6	;@2F375
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2F378
	mov	bx, word ptr [bp-4]	;@2F37D
	mov	es, word ptr ds:[662Ch]	;@2F380
	test	byte ptr es:[bx+6], 10h	;@2F384
	je	@@27	;@2F389
	push	word ptr [bp-4]	;@2F38B
	mov	es, word ptr ds:[83A2h]	;@2F38E
	push	word ptr es:[di+0Ch]	;@2F392
	call	CHECK_CONST_THIS	;@2F396
@@27:	push	word ptr [bp-8]	;@2F399
	push	word ptr [bp-2]	;@2F39C
	call	ADJUST_THIS_ARGUMENT	;@2F39F
	mov	word ptr [bp-8], ax	;@2F3A2
	push	si	;@2F3A5
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@2F3A6
	push	word ptr [bp-8]	;@2F3AB
	push	word ptr [bp+6]	;@2F3AE
	db	9Ah, 20h, 0, 0E8h, 1	; lcall 0x1e8, 0x20	;@2F3B1
	les	bx, dword ptr [bp+0Ah]	;@2F3B6
	mov	word ptr es:[bx], ax	;@2F3B9
	mov	al, 1	;@2F3BC
@@28:	pop	di	;@2F3BE
	pop	si	;@2F3BF
	mov	sp, bp	;@2F3C0
	pop	bp	;@2F3C2
	retf	8	;@2F3C3
LOWER_MEMBER_POINTER_CALL:	inc	bp	;@2F3C6
	push	bp	;@2F3C7
	mov	bp, sp	;@2F3C8
	sub	sp, 0Eh	;@2F3CA
	push	si	;@2F3CD
	push	di	;@2F3CE
	les	bx, dword ptr [bp+0Ch]	;@2F3CF
	mov	bx, word ptr es:[bx]	;@2F3D2
	mov	es, word ptr ds:[83A2h]	;@2F3D5
	mov	ax, word ptr es:[bx+8]	;@2F3D9
	mov	word ptr [bp-2], ax	;@2F3DD
	mov	bx, word ptr [bp-2]	;@2F3E0
	mov	es, word ptr ds:[65B6h]	;@2F3E3
	mov	bx, word ptr es:[bx+7]	;@2F3E7
	test	byte ptr es:[bx+0Ch], 1	;@2F3EB
	je	@@1	;@2F3F0
	mov	ax, 1	;@2F3F2
	jmp	short @@2	;@2F3F5
@@1:	xor	ax, ax	;@2F3F7
@@2:	mov	byte ptr [bp-0Dh], al	;@2F3F9
	les	bx, dword ptr [bp+8]	;@2F3FC
	mov	bx, word ptr es:[bx]	;@2F3FF
	mov	es, word ptr ds:[83A2h]	;@2F402
	mov	bx, word ptr es:[bx+8]	;@2F406
	mov	es, word ptr ds:[65B6h]	;@2F40A
	mov	bx, word ptr es:[bx+5]	;@2F40E
	mov	es, word ptr ds:[615Ah]	;@2F412
	test	word ptr es:[bx+18h], 100h	;@2F416
	je	@@3	;@2F41C
	mov	ax, 1	;@2F41E
	jmp	short @@4	;@2F421
@@3:	xor	ax, ax	;@2F423
@@4:	mov	byte ptr [bp-0Eh], al	;@2F425
	les	bx, dword ptr [bp+0Ch]	;@2F428
	mov	bx, word ptr es:[bx]	;@2F42B
	mov	es, word ptr ds:[83A2h]	;@2F42E
	mov	ax, word ptr ds:[6378h]	;@2F432
	mov	word ptr es:[bx+8], ax	;@2F435
	les	bx, dword ptr [bp+0Ch]	;@2F439
	mov	bx, word ptr es:[bx]	;@2F43C
	mov	es, word ptr ds:[83A2h]	;@2F43F
	or	byte ptr es:[bx+6], 1	;@2F443
	push	word ptr [bp+0Eh]	;@2F448
	push	word ptr [bp+0Ch]	;@2F44B
	push	ss	;@2F44E
	lea	ax, [bp-4]	;@2F44F
	push	ax	;@2F452
	db	9Ah, 61h, 0, 0D8h, 2	; lcall 0x2d8, 0x61	;@2F453
	les	bx, dword ptr [bp+4]	;@2F458
	push	word ptr es:[bx]	;@2F45B
	push	word ptr [bp-4]	;@2F45E
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2F461
	push	ax	;@2F466
	xor	ax, ax	;@2F467
	push	ax	;@2F469
	push	ax	;@2F46A
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2F46B
	les	bx, dword ptr [bp+4]	;@2F470
	mov	word ptr es:[bx], ax	;@2F473
	push	word ptr ds:[6618h]	;@2F476
	mov	ax, 1Dh	;@2F47A
	push	ax	;@2F47D
	les	bx, dword ptr [bp+8]	;@2F47E
	push	word ptr es:[bx]	;@2F481
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@2F484
	push	ax	;@2F489
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@2F48A
	mov	word ptr [bp-6], ax	;@2F48F
	mov	ax, 2Fh	;@2F492
	push	ax	;@2F495
	les	bx, dword ptr [bp+0Ch]	;@2F496
	push	word ptr es:[bx]	;@2F499
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@2F49C
	push	ax	;@2F4A1
	push	word ptr ds:[64A4h]	;@2F4A2
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@2F4A6
	push	ax	;@2F4AB
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2F4AC
	mov	si, ax	;@2F4B1
	mov	ax, 16h	;@2F4B3
	push	ax	;@2F4B6
	push	word ptr [bp-6]	;@2F4B7
	push	si	;@2F4BA
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2F4BB
	mov	word ptr [bp-6], ax	;@2F4C0
	mov	ax, 2Fh	;@2F4C3
	push	ax	;@2F4C6
	les	bx, dword ptr [bp+0Ch]	;@2F4C7
	push	word ptr es:[bx]	;@2F4CA
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@2F4CD
	push	ax	;@2F4D2
	push	word ptr ds:[6390h]	;@2F4D3
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@2F4D7
	push	ax	;@2F4DC
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2F4DD
	mov	word ptr [bp-0Ah], ax	;@2F4E2
	mov	ax, 2Fh	;@2F4E5
	push	ax	;@2F4E8
	les	bx, dword ptr [bp+0Ch]	;@2F4E9
	push	word ptr es:[bx]	;@2F4EC
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@2F4EF
	push	ax	;@2F4F4
	push	word ptr ds:[638Eh]	;@2F4F5
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@2F4F9
	push	ax	;@2F4FE
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2F4FF
	mov	si, ax	;@2F504
	mov	ax, 16h	;@2F506
	push	ax	;@2F509
	push	word ptr [bp-6]	;@2F50A
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@2F50D
	push	ax	;@2F512
	push	si	;@2F513
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2F514
	mov	word ptr [bp-8], ax	;@2F519
	cmp	byte ptr [bp-0Eh], 0	;@2F51C
	je	@@5	;@2F520
	mov	ax, word ptr ds:[6148h]	;@2F522
	jmp	short @@6	;@2F525
@@5:	mov	ax, word ptr ds:[661Ah]	;@2F527
@@6:	push	ax	;@2F52A
	xor	ax, ax	;@2F52B
	push	ax	;@2F52D
	mov	al, 0	;@2F52E
	push	ax	;@2F530
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@2F531
	push	ax	;@2F536
	push	word ptr [bp-8]	;@2F537
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@2F53A
	mov	word ptr [bp-8], ax	;@2F53F
	mov	ax, 18h	;@2F542
	push	ax	;@2F545
	push	word ptr [bp-8]	;@2F546
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@2F549
	mov	di, ax	;@2F54E
	mov	ax, 17h	;@2F550
	push	ax	;@2F553
	push	word ptr [bp-0Ah]	;@2F554
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@2F557
	push	ax	;@2F55C
	push	word ptr ds:[60E4h]	;@2F55D
	xor	ax, ax	;@2F561
	mov	dx, 1	;@2F563
	push	ax	;@2F566
	push	dx	;@2F567
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2F568
	push	ax	;@2F56D
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2F56E
	mov	si, ax	;@2F573
	mov	ax, 16h	;@2F575
	push	ax	;@2F578
	push	di	;@2F579
	push	si	;@2F57A
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2F57B
	mov	di, ax	;@2F580
	cmp	byte ptr [bp-0Dh], 0	;@2F582
	je	@@7	;@2F586
	mov	ax, word ptr ds:[6698h]	;@2F588
	jmp	short @@8	;@2F58B
@@7:	mov	ax, word ptr ds:[6696h]	;@2F58D
@@8:	push	ax	;@2F590
	cmp	byte ptr [bp-0Eh], 0	;@2F591
	je	@@9	;@2F595
	mov	ax, 0Fh	;@2F597
	jmp	short @@10	;@2F59A
@@9:	mov	ax, 0Dh	;@2F59C
@@10:	push	ax	;@2F59F
	mov	al, 0	;@2F5A0
	push	ax	;@2F5A2
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@2F5A3
	push	ax	;@2F5A8
	push	di	;@2F5A9
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@2F5AA
	mov	di, ax	;@2F5AF
	mov	ax, 18h	;@2F5B1
	push	ax	;@2F5B4
	push	di	;@2F5B5
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@2F5B6
	mov	di, ax	;@2F5BB
	mov	ax, 2Fh	;@2F5BD
	push	ax	;@2F5C0
	les	bx, dword ptr [bp+0Ch]	;@2F5C1
	push	word ptr es:[bx]	;@2F5C4
	cmp	byte ptr [bp-0Dh], 0	;@2F5C7
	je	@@11	;@2F5CB
	mov	ax, word ptr ds:[6394h]	;@2F5CD
	jmp	short @@12	;@2F5D0
@@11:	mov	ax, word ptr ds:[6392h]	;@2F5D2
@@12:	push	ax	;@2F5D5
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@2F5D6
	push	ax	;@2F5DB
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2F5DC
	mov	word ptr [bp-0Ch], ax	;@2F5E1
	mov	bx, word ptr [bp-2]	;@2F5E4
	mov	es, word ptr ds:[65B6h]	;@2F5E7
	push	word ptr es:[bx+7]	;@2F5EB
	xor	ax, ax	;@2F5EF
	push	ax	;@2F5F1
	mov	al, 0	;@2F5F2
	push	ax	;@2F5F4
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@2F5F5
	push	ax	;@2F5FA
	mov	ax, 20h	;@2F5FB
	push	ax	;@2F5FE
	push	word ptr [bp-0Ah]	;@2F5FF
	push	di	;@2F602
	push	word ptr [bp-0Ch]	;@2F603
	db	9Ah, 39h, 0, 0D8h, 2	; lcall 0x2d8, 0x39	;@2F606
	push	ax	;@2F60B
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@2F60C
	les	bx, dword ptr [bp+0Ch]	;@2F611
	mov	word ptr es:[bx], ax	;@2F614
	push	word ptr es:[bx]	;@2F617
	xor	ax, ax	;@2F61A
	push	ax	;@2F61C
	push	ax	;@2F61D
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2F61E
	les	bx, dword ptr [bp+0Ch]	;@2F623
	mov	word ptr es:[bx], ax	;@2F626
	les	bx, dword ptr [bp+8]	;@2F629
	mov	bx, word ptr es:[bx]	;@2F62C
	mov	es, word ptr ds:[83A2h]	;@2F62F
	push	word ptr es:[bx+8]	;@2F633
	xor	ax, ax	;@2F637
	push	ax	;@2F639
	mov	al, 0	;@2F63A
	push	ax	;@2F63C
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@2F63D
	push	ax	;@2F642
	push	word ptr [bp-6]	;@2F643
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@2F646
	mov	si, ax	;@2F64B
	mov	ax, 18h	;@2F64D
	push	ax	;@2F650
	push	si	;@2F651
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@2F652
	mov	si, ax	;@2F657
	push	si	;@2F659
	xor	ax, ax	;@2F65A
	push	ax	;@2F65C
	push	ax	;@2F65D
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2F65E
	les	bx, dword ptr [bp+8]	;@2F663
	mov	word ptr es:[bx], ax	;@2F666
	pop	di	;@2F669
	pop	si	;@2F66A
	mov	sp, bp	;@2F66B
	pop	bp	;@2F66D
	dec	bp	;@2F66E
	ret	0Ch	;@2F66F
REWRITE_MEMBER_CALL:	inc	bp	;@2F672
	push	bp	;@2F673
	mov	bp, sp	;@2F674
	sub	sp, 6	;@2F676
	push	si	;@2F679
	mov	si, word ptr [bp+0Ch]	;@2F67A
	les	bx, dword ptr [bp+8]	;@2F67D
	mov	word ptr es:[bx], 0	;@2F680
	mov	es, word ptr ds:[83A2h]	;@2F685
	mov	bx, word ptr es:[si+0Ah]	;@2F689
	push	word ptr es:[bx+0Ah]	;@2F68D
	xor	ax, ax	;@2F691
	push	ax	;@2F693
	push	ax	;@2F694
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2F695
	mov	word ptr [bp-2], ax	;@2F69A
	mov	es, word ptr ds:[83A2h]	;@2F69D
	mov	bx, word ptr es:[si+0Ah]	;@2F6A1
	cmp	word ptr es:[bx], 3Ch	;@2F6A5
	jne	@@1	;@2F6A9
	mov	ax, 1	;@2F6AB
	jmp	short @@2	;@2F6AE
@@1:	xor	ax, ax	;@2F6B0
@@2:	mov	byte ptr [bp-5], al	;@2F6B2
	mov	es, word ptr ds:[83A2h]	;@2F6B5
	mov	bx, word ptr es:[si+0Ah]	;@2F6B9
	mov	ax, word ptr es:[bx+0Ch]	;@2F6BD
	mov	word ptr [bp-4], ax	;@2F6C1
	mov	al, byte ptr [bp-5]	;@2F6C4
	mov	ah, 0	;@2F6C7
	or	ax, ax	;@2F6C9
	je	@@3	;@2F6CB
	jmp	@@7	;@2F6CD
@@3:	mov	bx, word ptr [bp-4]	;@2F6D0
	cmp	word ptr es:[bx], 1	;@2F6D3
	je	@@4	;@2F6D7
	jmp	@@7	;@2F6D9
@@4:	mov	bx, word ptr [bp-2]	;@2F6DC
	cmp	word ptr es:[bx], 1	;@2F6DF
	jne	@@5	;@2F6E3
	mov	bx, word ptr [bp-4]	;@2F6E5
	cmp	word ptr es:[bx+0Eh], 0	;@2F6E8
	jne	@@5	;@2F6ED
	mov	bx, word ptr [bp-2]	;@2F6EF
	mov	bx, word ptr es:[bx+0Ah]	;@2F6F2
	mov	es, word ptr ds:[662Ch]	;@2F6F6
	mov	ax, word ptr es:[bx+4]	;@2F6FA
	mov	bx, word ptr [bp-4]	;@2F6FE
	mov	es, word ptr ds:[83A2h]	;@2F701
	mov	bx, word ptr es:[bx+0Ah]	;@2F705
	mov	es, word ptr ds:[662Ch]	;@2F709
	mov	bx, word ptr es:[bx]	;@2F70D
	cmp	ax, word ptr es:[bx+4]	;@2F710
	jne	@@5	;@2F714
	mov	bx, word ptr [bp-2]	;@2F716
	mov	es, word ptr ds:[83A2h]	;@2F719
	mov	bx, word ptr es:[bx+0Ah]	;@2F71D
	mov	es, word ptr ds:[662Ch]	;@2F721
	mov	ax, word ptr es:[bx+4]	;@2F725
	mov	bx, word ptr [bp-4]	;@2F729
	mov	es, word ptr ds:[83A2h]	;@2F72C
	mov	word ptr es:[bx+0Eh], ax	;@2F730
@@5:	mov	bx, word ptr [bp-4]	;@2F734
	mov	es, word ptr ds:[83A2h]	;@2F737
	mov	bx, word ptr es:[bx+0Ah]	;@2F73B
	mov	es, word ptr ds:[662Ch]	;@2F73F
	cmp	word ptr es:[bx+0Fh], 3	;@2F743
	je	@@6	;@2F748
	mov	bx, word ptr [bp-4]	;@2F74A
	mov	es, word ptr ds:[83A2h]	;@2F74D
	mov	bx, word ptr es:[bx+0Ah]	;@2F751
	mov	es, word ptr ds:[662Ch]	;@2F755
	cmp	word ptr es:[bx+0Fh], 4	;@2F759
	jne	@@7	;@2F75E
@@6:	mov	bx, word ptr [bp-2]	;@2F760
	mov	es, word ptr ds:[83A2h]	;@2F763
	push	word ptr es:[bx+8]	;@2F767
	db	9Ah, 2Ah, 0, 40h, 2	; lcall 0x240, 0x2a	;@2F76B
	mov	bx, word ptr [bp-2]	;@2F770
	mov	es, word ptr ds:[83A2h]	;@2F773
	mov	word ptr es:[bx+8], ax	;@2F777
@@7:	mov	bx, word ptr [bp-2]	;@2F77B
	mov	es, word ptr ds:[83A2h]	;@2F77E
	mov	ax, word ptr es:[bx+8]	;@2F782
	les	bx, dword ptr [bp+4]	;@2F786
	mov	word ptr es:[bx], ax	;@2F789
	mov	es, word ptr ds:[83A2h]	;@2F78C
	push	word ptr es:[si+0Ah]	;@2F790
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@2F794
	cmp	byte ptr [bp-5], 0	;@2F799
	je	@@8	;@2F79D
	push	ss	;@2F79F
	lea	ax, [bp-4]	;@2F7A0
	push	ax	;@2F7A3
	push	ss	;@2F7A4
	lea	ax, [bp-2]	;@2F7A5
	push	ax	;@2F7A8
	push	word ptr [bp+0Ah]	;@2F7A9
	push	word ptr [bp+8]	;@2F7AC
	call	LOWER_MEMBER_POINTER_CALL	;@2F7AF
	jmp	short @@9	;@2F7B2
@@8:	mov	bx, word ptr [bp-4]	;@2F7B4
	mov	es, word ptr ds:[83A2h]	;@2F7B7
	mov	bx, word ptr es:[bx+0Ah]	;@2F7BB
	mov	es, word ptr ds:[662Ch]	;@2F7BF
	cmp	word ptr es:[bx+0Fh], 4	;@2F7C3
	jne	@@9	;@2F7C8
	mov	es, word ptr ds:[83A2h]	;@2F7CA
	cmp	word ptr es:[si+0Ch], 0	;@2F7CE
	jne	@@9	;@2F7D3
	push	word ptr ds:[60E4h]	;@2F7D5
	xor	ax, ax	;@2F7D9
	mov	dx, 2	;@2F7DB
	push	ax	;@2F7DE
	push	dx	;@2F7DF
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2F7E0
	push	ax	;@2F7E5
	xor	ax, ax	;@2F7E6
	push	ax	;@2F7E8
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@2F7E9
	mov	es, word ptr ds:[83A2h]	;@2F7EE
	mov	word ptr es:[si+0Ch], ax	;@2F7F2
@@9:	push	word ptr [bp-4]	;@2F7F6
	xor	ax, ax	;@2F7F9
	push	ax	;@2F7FB
	push	ax	;@2F7FC
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2F7FD
	mov	es, word ptr ds:[83A2h]	;@2F802
	mov	word ptr es:[si+0Ah], ax	;@2F806
	push	word ptr [bp-2]	;@2F80A
	push	word ptr es:[si+0Ch]	;@2F80D
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@2F811
	mov	es, word ptr ds:[83A2h]	;@2F816
	mov	word ptr es:[si+0Ch], ax	;@2F81A
	mov	bx, word ptr es:[si+0Ch]	;@2F81E
	or	byte ptr es:[bx+6], 40h	;@2F822
	pop	si	;@2F827
	mov	sp, bp	;@2F828
	pop	bp	;@2F82A
	dec	bp	;@2F82B
	ret	0Ah	;@2F82C
FIND_CALL_OPERATOR:	inc	bp	;@2F82F
	push	bp	;@2F830
	mov	bp, sp	;@2F831
	push	si	;@2F833
	push	di	;@2F834
	mov	si, word ptr [bp+4]	;@2F835
	push	word ptr ds:[63A0h]	;@2F838
	mov	es, word ptr ds:[83A2h]	;@2F83C
	push	word ptr es:[si+8]	;@2F840
	db	9Ah, 25h, 0, 40h, 5	; lcall 0x540, 0x25	;@2F844
	mov	di, ax	;@2F849
	or	di, di	;@2F84B
	je	@@1	;@2F84D
	mov	ax, 2Fh	;@2F84F
	push	ax	;@2F852
	push	si	;@2F853
	push	di	;@2F854
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@2F855
	push	ax	;@2F85A
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2F85B
	push	ax	;@2F860
	xor	ax, ax	;@2F861
	push	ax	;@2F863
	push	ax	;@2F864
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2F865
	mov	si, ax	;@2F86A
	add	ax, 14h	;@2F86C
	push	word ptr ds:[83A2h]	;@2F86F
	push	ax	;@2F873
	mov	es, word ptr ds:[83A2h]	;@2F874
	mov	ax, word ptr es:[si+0Ah]	;@2F878
	add	ax, 14h	;@2F87C
	push	word ptr ds:[83A2h]	;@2F87F
	push	ax	;@2F883
	mov	cx, 6	;@2F884
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2F887
@@1:	mov	ax, si	;@2F88C
	pop	di	;@2F88E
	pop	si	;@2F88F
	pop	bp	;@2F890
	dec	bp	;@2F891
	ret	2	;@2F892
	push	bp	;@2F895
	mov	bp, sp	;@2F896
	dec	sp	;@2F898
	dec	sp	;@2F899
	push	si	;@2F89A
	push	di	;@2F89B
	mov	si, word ptr [bp+0Ah]	;@2F89C
	les	bx, dword ptr [bp+6]	;@2F89F
	mov	word ptr es:[bx], 0	;@2F8A2
	mov	word ptr [bp-2], 0	;@2F8A7
	mov	es, word ptr ds:[83A2h]	;@2F8AC
	push	word ptr es:[si+0Ah]	;@2F8B0
	db	9Ah, 48h, 0, 30h, 5	; lcall 0x530, 0x48	;@2F8B4
	mov	es, word ptr ds:[83A2h]	;@2F8B9
	mov	word ptr es:[si+0Ah], ax	;@2F8BD
	mov	bx, word ptr es:[si+0Ah]	;@2F8C1
	mov	bx, word ptr es:[bx+8]	;@2F8C5
	mov	es, word ptr ds:[65B6h]	;@2F8C9
	mov	bx, word ptr es:[bx]	;@2F8CD
	test	byte ptr [bx+9EAh], 40h	;@2F8D0
	je	@@2	;@2F8D5
	mov	es, word ptr ds:[83A2h]	;@2F8D7
	push	word ptr es:[si+0Ah]	;@2F8DB
	call	FIND_CALL_OPERATOR	;@2F8DF
	mov	es, word ptr ds:[83A2h]	;@2F8E2
	mov	word ptr es:[si+0Ah], ax	;@2F8E6
@@2:	mov	es, word ptr ds:[83A2h]	;@2F8EA
	mov	di, word ptr es:[si+0Ah]	;@2F8EE
	cmp	word ptr es:[di], 1	;@2F8F2
	jne	@@3	;@2F8F6
	mov	bx, word ptr es:[di+0Ah]	;@2F8F8
	mov	es, word ptr ds:[662Ch]	;@2F8FC
	mov	ax, word ptr es:[bx+2]	;@2F900
	cmp	ax, word ptr ds:[65D6h]	;@2F904
	jne	@@3	;@2F908
	mov	ax, 116h	;@2F90A
	push	ax	;@2F90D
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2F90E
@@3:	mov	es, word ptr ds:[83A2h]	;@2F913
	cmp	word ptr es:[di], 3Bh	;@2F917
	je	@@4	;@2F91B
	cmp	word ptr es:[di], 3Ch	;@2F91D
	jne	@@6	;@2F921
@@4:	mov	es, word ptr ds:[83A2h]	;@2F923
	mov	bx, word ptr es:[di+0Ch]	;@2F927
	mov	bx, word ptr es:[bx+8]	;@2F92B
	mov	es, word ptr ds:[65B6h]	;@2F92F
	cmp	word ptr es:[bx], 12h	;@2F933
	je	@@5	;@2F937
	mov	es, word ptr ds:[83A2h]	;@2F939
	mov	bx, word ptr es:[di+0Ch]	;@2F93D
	mov	bx, word ptr es:[bx+8]	;@2F941
	mov	es, word ptr ds:[65B6h]	;@2F945
	mov	bx, word ptr es:[bx]	;@2F949
	test	byte ptr [bx+9EAh], 14h	;@2F94C
	je	@@6	;@2F951
	mov	es, word ptr ds:[83A2h]	;@2F953
	mov	bx, word ptr es:[di+0Ch]	;@2F957
	mov	bx, word ptr es:[bx+8]	;@2F95B
	mov	es, word ptr ds:[65B6h]	;@2F95F
	mov	bx, word ptr es:[bx+7]	;@2F963
	cmp	word ptr es:[bx], 12h	;@2F967
	jne	@@6	;@2F96B
@@5:	mov	es, word ptr ds:[83A2h]	;@2F96D
	mov	bx, word ptr es:[di+0Ch]	;@2F971
	cmp	word ptr es:[bx], 39h	;@2F975
	je	@@6	;@2F979
	push	si	;@2F97B
	push	word ptr [bp+8]	;@2F97C
	push	word ptr [bp+6]	;@2F97F
	push	ss	;@2F982
	lea	ax, [bp-2]	;@2F983
	push	ax	;@2F986
	call	REWRITE_MEMBER_CALL	;@2F987
	jmp	short @@9	;@2F98A
@@6:	mov	es, word ptr ds:[83A2h]	;@2F98C
	mov	bx, word ptr es:[di+8]	;@2F990
	mov	es, word ptr ds:[65B6h]	;@2F994
	cmp	word ptr es:[bx], 12h	;@2F998
	jne	@@9	;@2F99C
	mov	es, word ptr ds:[83A2h]	;@2F99E
	mov	bx, word ptr es:[di+8]	;@2F9A2
	mov	es, word ptr ds:[65B6h]	;@2F9A6
	cmp	word ptr es:[bx+3], 0	;@2F9AA
	je	@@9	;@2F9AF
	mov	ax, 0E3h	;@2F9B1
	push	ax	;@2F9B4
	mov	es, word ptr ds:[83A2h]	;@2F9B5
	cmp	word ptr es:[di], 1	;@2F9B9
	jne	@@7	;@2F9BD
	push	si	;@2F9BF
	mov	bx, word ptr es:[di+8]	;@2F9C0
	mov	es, word ptr ds:[65B6h]	;@2F9C4
	push	word ptr es:[bx+3]	;@2F9C8
	db	9Ah, 34h, 0, 0C8h, 2	; lcall 0x2c8, 0x34	;@2F9CC
	jmp	short @@8	;@2F9D1
@@7:	mov	dx, ds	;@2F9D3
	mov	ax, 0FB0h	;@2F9D5
@@8:	push	dx	;@2F9D8
	push	ax	;@2F9D9
	xor	ax, ax	;@2F9DA
	xor	dx, dx	;@2F9DC
	push	ax	;@2F9DE
	push	dx	;@2F9DF
	push	si	;@2F9E0
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@2F9E1
	jmp	short @@10	;@2F9E6
@@9:	push	si	;@2F9E8
	push	word ptr [bp-2]	;@2F9E9
	push	cs	;@2F9EC
	call	L2EB71	;@2F9ED
	mov	si, ax	;@2F9F0
	push	si	;@2F9F2
	push	word ptr [bp-2]	;@2F9F3
	call	ADJUST_THIS_ARGUMENT	;@2F9F6
	mov	si, ax	;@2F9F9
@@10:	pop	di	;@2F9FB
	pop	si	;@2F9FC
	mov	sp, bp	;@2F9FD
	pop	bp	;@2F9FF
	retf	6	;@2FA00
	push	bp	;@2FA03
	mov	bp, sp	;@2FA04
	sub	sp, 0Ch	;@2FA06
	push	si	;@2FA09
	push	di	;@2FA0A
	mov	di, word ptr [bp+0Ch]	;@2FA0B
	mov	bx, word ptr [bp+0Ah]	;@2FA0E
	mov	es, word ptr ds:[6644h]	;@2FA11
	mov	si, word ptr es:[bx+2]	;@2FA15
	lea	ax, [bp-0Ch]	;@2FA19
	push	ss	;@2FA1C
	push	ax	;@2FA1D
	mov	ax, di	;@2FA1E
	add	ax, 14h	;@2FA20
	push	word ptr ds:[83A2h]	;@2FA23
	push	ax	;@2FA27
	mov	cx, 6	;@2FA28
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2FA2B
	mov	es, word ptr ds:[65B6h]	;@2FA30
	mov	bx, word ptr es:[si]	;@2FA34
	test	byte ptr [bx+9EAh], 14h	;@2FA37
	je	@@12	;@2FA3C
	mov	bx, word ptr es:[si+7]	;@2FA3E
	cmp	word ptr es:[bx], 12h	;@2FA42
	jne	@@12	;@2FA46
	mov	es, word ptr ds:[83A2h]	;@2FA48
	cmp	word ptr es:[di], 1	;@2FA4C
	je	@@11	;@2FA50
	cmp	word ptr es:[di], 32h	;@2FA52
	jne	@@12	;@2FA56
@@11:	mov	es, word ptr ds:[83A2h]	;@2FA58
	and	byte ptr es:[di+6], 0FEh	;@2FA5C
	jmp	@@31	;@2FA61
@@12:	mov	es, word ptr ds:[65B6h]	;@2FA64
	mov	bx, word ptr es:[si]	;@2FA68
	test	byte ptr [bx+9EAh], 40h	;@2FA6B
	jne	@@13	;@2FA70
	jmp	@@19	;@2FA72
@@13:	test	byte ptr es:[si+2], 4	;@2FA75
	jne	@@14	;@2FA7A
	jmp	@@19	;@2FA7C
@@14:	push	di	;@2FA7F
	push	si	;@2FA80
	xor	ax, ax	;@2FA81
	push	ax	;@2FA83
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2FA84
	push	ax	;@2FA89
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@2FA8A
	mov	di, ax	;@2FA8F
	add	ax, 14h	;@2FA91
	push	word ptr ds:[83A2h]	;@2FA94
	push	ax	;@2FA98
	lea	ax, [bp-0Ch]	;@2FA99
	push	ss	;@2FA9C
	push	ax	;@2FA9D
	mov	cx, 6	;@2FA9E
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2FAA1
	mov	es, word ptr ds:[65B6h]	;@2FAA6
	test	byte ptr es:[si+2], 1	;@2FAAA
	je	@@15	;@2FAAF
	push	di	;@2FAB1
	db	9Ah, 20h, 0, 30h, 5	; lcall 0x530, 0x20	;@2FAB2
	mov	di, ax	;@2FAB7
@@15:	mov	es, word ptr ds:[83A2h]	;@2FAB9
	push	word ptr es:[di+8]	;@2FABD
	push	si	;@2FAC1
	mov	ax, 2	;@2FAC2
	push	ax	;@2FAC5
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@2FAC6
	or	al, al	;@2FACB
	je	@@17	;@2FACD
	push	di	;@2FACF
	db	9Ah, 0A7h, 0, 0D8h, 2	; lcall 0x2d8, 0xa7	;@2FAD0
	or	al, al	;@2FAD5
	jne	@@16	;@2FAD7
	push	di	;@2FAD9
	db	9Ah, 0CAh, 0, 0D8h, 2	; lcall 0x2d8, 0xca	;@2FADA
	or	al, al	;@2FADF
	je	@@17	;@2FAE1
	mov	es, word ptr ds:[65B6h]	;@2FAE3
	test	byte ptr es:[si+2], 1	;@2FAE7
	je	@@17	;@2FAEC
@@16:	push	di	;@2FAEE
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@2FAEF
	jmp	@@18	;@2FAF4
@@17:	push	si	;@2FAF7
	db	9Ah, 0C0h, 0, 0D8h, 2	; lcall 0x2d8, 0xc0	;@2FAF8
	mov	word ptr [bp-4], ax	;@2FAFD
	push	word ptr [bp-4]	;@2FB00
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2FB03
	push	ax	;@2FB08
	push	si	;@2FB09
	mov	bx, word ptr ds:[65B4h]	;@2FB0A
	mov	es, word ptr ds:[7A46h]	;@2FB0E
	push	word ptr es:[bx+10h]	;@2FB12
	db	9Ah, 84h, 0, 38h, 2	; lcall 0x238, 0x84	;@2FB16
	mov	bx, word ptr ds:[65B4h]	;@2FB1B
	mov	es, word ptr ds:[7A46h]	;@2FB1F
	mov	word ptr es:[bx+10h], ax	;@2FB23
	mov	ax, 5	;@2FB27
	push	ax	;@2FB2A
	push	word ptr [bp-4]	;@2FB2B
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2FB2E
	push	ax	;@2FB33
	push	di	;@2FB34
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2FB35
	mov	di, ax	;@2FB3A
	add	ax, 14h	;@2FB3C
	push	word ptr ds:[83A2h]	;@2FB3F
	push	ax	;@2FB43
	mov	es, word ptr ds:[83A2h]	;@2FB44
	mov	ax, word ptr es:[di+0Ch]	;@2FB48
	add	ax, 14h	;@2FB4C
	push	word ptr ds:[83A2h]	;@2FB4F
	push	ax	;@2FB53
	mov	cx, 6	;@2FB54
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2FB57
	push	di	;@2FB5C
	mov	ax, 1Dh	;@2FB5D
	push	ax	;@2FB60
	push	word ptr [bp-4]	;@2FB61
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2FB64
	push	ax	;@2FB69
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@2FB6A
	push	ax	;@2FB6F
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2FB70
	push	ax	;@2FB75
	push	si	;@2FB76
	xor	ax, ax	;@2FB77
	push	ax	;@2FB79
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2FB7A
@@18:	mov	di, ax	;@2FB7F
	push	si	;@2FB81
	xor	ax, ax	;@2FB82
	push	ax	;@2FB84
	mov	al, 0	;@2FB85
	push	ax	;@2FB87
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@2FB88
	mov	si, ax	;@2FB8D
	jmp	@@31	;@2FB8F
@@19:	mov	es, word ptr ds:[65B6h]	;@2FB92
	mov	bx, word ptr es:[si]	;@2FB96
	test	byte ptr [bx+9EAh], 14h	;@2FB99
	jne	@@20	;@2FB9E
	jmp	@@31	;@2FBA0
@@20:	test	byte ptr es:[si+2], 20h	;@2FBA3
	jne	@@21	;@2FBA8
	jmp	@@31	;@2FBAA
@@21:	push	di	;@2FBAD
	push	si	;@2FBAE
	xor	ax, ax	;@2FBAF
	push	ax	;@2FBB1
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2FBB2
	push	ax	;@2FBB7
	db	9Ah, 48h, 0, 30h, 5	; lcall 0x530, 0x48	;@2FBB8
	mov	di, ax	;@2FBBD
	push	si	;@2FBBF
	mov	es, word ptr ds:[83A2h]	;@2FBC0
	push	word ptr es:[di+8]	;@2FBC4
	mov	al, 1	;@2FBC8
	push	ax	;@2FBCA
	xor	ax, ax	;@2FBCB
	push	ax	;@2FBCD
	push	ax	;@2FBCE
	db	9Ah, 25h, 0, 8, 3	; lcall 0x308, 0x25	;@2FBCF
	or	ax, ax	;@2FBD4
	je	@@22	;@2FBD6
	push	si	;@2FBD8
	push	di	;@2FBD9
	xor	ax, ax	;@2FBDA
	push	ax	;@2FBDC
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@2FBDD
	mov	di, ax	;@2FBE2
@@22:	mov	ax, di	;@2FBE4
	add	ax, 14h	;@2FBE6
	push	word ptr ds:[83A2h]	;@2FBE9
	push	ax	;@2FBED
	lea	ax, [bp-0Ch]	;@2FBEE
	push	ss	;@2FBF1
	push	ax	;@2FBF2
	mov	cx, 6	;@2FBF3
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2FBF6
	push	di	;@2FBFB
	db	9Ah, 20h, 0, 30h, 5	; lcall 0x530, 0x20	;@2FBFC
	mov	di, ax	;@2FC01
	push	si	;@2FC03
	mov	es, word ptr ds:[83A2h]	;@2FC04
	push	word ptr es:[di+8]	;@2FC08
	mov	al, 0	;@2FC0C
	push	ax	;@2FC0E
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@2FC0F
	mov	ah, 0	;@2FC14
	or	ax, ax	;@2FC16
	je	@@23	;@2FC18
	jmp	@@31	;@2FC1A
@@23:	push	di	;@2FC1D
	db	9Ah, 48h, 0, 30h, 5	; lcall 0x530, 0x48	;@2FC1E
	mov	di, ax	;@2FC23
	push	di	;@2FC25
	db	9Ah, 0CAh, 0, 0D8h, 2	; lcall 0x2d8, 0xca	;@2FC26
	mov	byte ptr [bp-5], al	;@2FC2B
	mov	es, word ptr ds:[83A2h]	;@2FC2E
	push	word ptr es:[di+8]	;@2FC32
	xor	ax, ax	;@2FC36
	push	ax	;@2FC38
	mov	al, 1	;@2FC39
	push	ax	;@2FC3B
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@2FC3C
	mov	word ptr [bp-2], ax	;@2FC41
	cmp	byte ptr [bp-5], 0	;@2FC44
	jne	@@24	;@2FC48
	push	di	;@2FC4A
	db	9Ah, 0A7h, 0, 0D8h, 2	; lcall 0x2d8, 0xa7	;@2FC4B
	or	al, al	;@2FC50
	je	@@25	;@2FC52
@@24:	push	di	;@2FC54
	db	9Ah, 39h, 0, 0F8h, 1	; lcall 0x1f8, 0x39	;@2FC55
	mov	ah, 0	;@2FC5A
	or	ax, ax	;@2FC5C
	jne	@@25	;@2FC5E
	push	si	;@2FC60
	push	word ptr [bp-2]	;@2FC61
	mov	al, 0	;@2FC64
	push	ax	;@2FC66
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@2FC67
	or	al, al	;@2FC6C
	je	@@25	;@2FC6E
	push	di	;@2FC70
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@2FC71
	mov	di, ax	;@2FC76
	mov	es, word ptr ds:[83A2h]	;@2FC78
	mov	ax, word ptr [bp-2]	;@2FC7C
	mov	word ptr es:[di+8], ax	;@2FC7F
	jmp	@@31	;@2FC83
@@25:	cmp	byte ptr [bp-5], 0	;@2FC86
	je	@@26	;@2FC8A
	push	di	;@2FC8C
	db	9Ah, 4Dh, 0, 0D8h, 2	; lcall 0x2d8, 0x4d	;@2FC8D
	mov	ah, 0	;@2FC92
	or	ax, ax	;@2FC94
	jne	@@26	;@2FC96
	mov	es, word ptr ds:[65B6h]	;@2FC98
	mov	bx, word ptr es:[si+7]	;@2FC9C
	mov	al, byte ptr es:[bx+2]	;@2FCA0
	mov	ah, 0	;@2FCA4
	test	ax, 1	;@2FCA6
	jne	@@26	;@2FCA9
	mov	ax, 152h	;@2FCAB
	push	ax	;@2FCAE
	push	si	;@2FCAF
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@2FCB0
	push	dx	;@2FCB5
	push	ax	;@2FCB6
	xor	ax, ax	;@2FCB7
	xor	dx, dx	;@2FCB9
	push	ax	;@2FCBB
	push	dx	;@2FCBC
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@2FCBD
	mov	es, word ptr ds:[83A2h]	;@2FCC2
	push	word ptr es:[di+8]	;@2FCC6
	db	9Ah, 2Ah, 0, 40h, 2	; lcall 0x240, 0x2a	;@2FCCA
	mov	es, word ptr ds:[83A2h]	;@2FCCF
	mov	word ptr es:[di+8], ax	;@2FCD3
@@26:	mov	es, word ptr ds:[65B6h]	;@2FCD7
	push	word ptr es:[si+7]	;@2FCDB
	mov	es, word ptr ds:[83A2h]	;@2FCDF
	push	word ptr es:[di+8]	;@2FCE3
	db	9Ah, 0E3h, 0, 38h, 2	; lcall 0x238, 0xe3	;@2FCE7
	or	al, al	;@2FCEC
	jne	@@27	;@2FCEE
	mov	es, word ptr ds:[83A2h]	;@2FCF0
	mov	bx, word ptr es:[di+8]	;@2FCF4
	mov	es, word ptr ds:[65B6h]	;@2FCF8
	cmp	word ptr es:[bx], 11h	;@2FCFC
	jne	@@28	;@2FD00
	mov	bx, word ptr es:[si+7]	;@2FD02
	cmp	word ptr es:[bx], 11h	;@2FD06
	jne	@@28	;@2FD0A
	push	si	;@2FD0C
	push	word ptr [bp-2]	;@2FD0D
	mov	al, 0	;@2FD10
	push	ax	;@2FD12
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@2FD13
	mov	ah, 0	;@2FD18
	or	ax, ax	;@2FD1A
	jne	@@28	;@2FD1C
@@27:	jmp	@@37	;@2FD1E
@@28:	mov	es, word ptr ds:[65B6h]	;@2FD21
	push	word ptr es:[si+7]	;@2FD25
	mov	es, word ptr ds:[83A2h]	;@2FD29
	push	word ptr es:[di+8]	;@2FD2D
	mov	al, 1	;@2FD31
	push	ax	;@2FD33
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@2FD34
	or	al, al	;@2FD39
	je	@@29	;@2FD3B
	mov	es, word ptr ds:[83A2h]	;@2FD3D
	push	word ptr es:[di+8]	;@2FD41
	db	9Ah, 0C0h, 0, 0D8h, 2	; lcall 0x2d8, 0xc0	;@2FD45
	mov	word ptr [bp-4], ax	;@2FD4A
	mov	es, word ptr ds:[83A2h]	;@2FD4D
	push	word ptr es:[di+8]	;@2FD51
	db	9Ah, 2Ah, 0, 40h, 2	; lcall 0x240, 0x2a	;@2FD55
	mov	es, word ptr ds:[83A2h]	;@2FD5A
	mov	word ptr es:[di+8], ax	;@2FD5E
	jmp	short @@30	;@2FD62
@@29:	mov	es, word ptr ds:[65B6h]	;@2FD64
	push	word ptr es:[si+7]	;@2FD68
	db	9Ah, 0C0h, 0, 0D8h, 2	; lcall 0x2d8, 0xc0	;@2FD6C
	mov	word ptr [bp-4], ax	;@2FD71
@@30:	push	word ptr [bp-4]	;@2FD74
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2FD77
	push	ax	;@2FD7C
	mov	bx, word ptr [bp-4]	;@2FD7D
	mov	es, word ptr ds:[662Ch]	;@2FD80
	push	word ptr es:[bx+4]	;@2FD84
	mov	bx, word ptr ds:[65B4h]	;@2FD88
	mov	es, word ptr ds:[7A46h]	;@2FD8C
	push	word ptr es:[bx+10h]	;@2FD90
	db	9Ah, 84h, 0, 38h, 2	; lcall 0x238, 0x84	;@2FD94
	mov	bx, word ptr ds:[65B4h]	;@2FD99
	mov	es, word ptr ds:[7A46h]	;@2FD9D
	mov	word ptr es:[bx+10h], ax	;@2FDA1
	mov	ax, 5	;@2FDA5
	push	ax	;@2FDA8
	push	word ptr [bp-4]	;@2FDA9
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2FDAC
	push	ax	;@2FDB1
	push	di	;@2FDB2
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@2FDB3
	mov	di, ax	;@2FDB8
	add	ax, 14h	;@2FDBA
	push	word ptr ds:[83A2h]	;@2FDBD
	push	ax	;@2FDC1
	mov	es, word ptr ds:[83A2h]	;@2FDC2
	mov	ax, word ptr es:[di+0Ch]	;@2FDC6
	add	ax, 14h	;@2FDCA
	push	word ptr ds:[83A2h]	;@2FDCD
	push	ax	;@2FDD1
	mov	cx, 6	;@2FDD2
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2FDD5
	push	di	;@2FDDA
	mov	ax, 1Dh	;@2FDDB
	push	ax	;@2FDDE
	push	word ptr [bp-4]	;@2FDDF
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2FDE2
	push	ax	;@2FDE7
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@2FDE8
	push	ax	;@2FDED
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@2FDEE
	push	ax	;@2FDF3
	push	si	;@2FDF4
	xor	ax, ax	;@2FDF5
	push	ax	;@2FDF7
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2FDF8
	mov	di, ax	;@2FDFD
	mov	es, word ptr ds:[83A2h]	;@2FDFF
	mov	word ptr es:[di+8], si	;@2FE03
@@31:	mov	es, word ptr ds:[65B6h]	;@2FE07
	mov	bx, word ptr es:[si]	;@2FE0B
	test	byte ptr [bx+9EAh], 14h	;@2FE0E
	je	@@32	;@2FE13
	test	byte ptr es:[si+2], 20h	;@2FE15
	jne	@@33	;@2FE1A
@@32:	push	di	;@2FE1C
	push	si	;@2FE1D
	xor	ax, ax	;@2FE1E
	push	ax	;@2FE20
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2FE21
	push	ax	;@2FE26
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@2FE27
	mov	di, ax	;@2FE2C
	add	ax, 14h	;@2FE2E
	push	word ptr ds:[83A2h]	;@2FE31
	push	ax	;@2FE35
	lea	ax, [bp-0Ch]	;@2FE36
	push	ss	;@2FE39
	push	ax	;@2FE3A
	mov	cx, 6	;@2FE3B
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2FE3E
@@33:	mov	es, word ptr ds:[83A2h]	;@2FE43
	mov	bx, word ptr es:[di+8]	;@2FE47
	mov	es, word ptr ds:[65B6h]	;@2FE4B
	cmp	word ptr es:[bx], 0Ch	;@2FE4F
	jne	@@34	;@2FE53
	mov	ax, 0FAh	;@2FE55
	jmp	@@38	;@2FE58
@@34:	push	si	;@2FE5B
	push	di	;@2FE5C
	db	9Ah, 0D4h, 0, 0D8h, 2	; lcall 0x2d8, 0xd4	;@2FE5D
	mov	di, ax	;@2FE62
	mov	es, word ptr ds:[65B6h]	;@2FE64
	mov	bx, word ptr es:[si]	;@2FE68
	test	byte ptr [bx+9EAh], 40h	;@2FE6B
	jne	@@35	;@2FE70
	mov	es, word ptr ds:[83A2h]	;@2FE72
	mov	bx, word ptr es:[di+8]	;@2FE76
	mov	es, word ptr ds:[65B6h]	;@2FE7A
	mov	bx, word ptr es:[bx]	;@2FE7E
	test	byte ptr [bx+9EAh], 40h	;@2FE81
	jne	@@35	;@2FE86
	push	si	;@2FE88
	mov	es, word ptr ds:[83A2h]	;@2FE89
	push	word ptr es:[di+8]	;@2FE8D
	mov	al, 0	;@2FE91
	push	ax	;@2FE93
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@2FE94
	or	al, al	;@2FE99
	je	@@37	;@2FE9B
@@35:	mov	es, word ptr ds:[65B6h]	;@2FE9D
	cmp	word ptr es:[si], 15h	;@2FEA1
	jne	@@36	;@2FEA5
	push	si	;@2FEA7
	mov	es, word ptr ds:[83A2h]	;@2FEA8
	push	word ptr es:[di+8]	;@2FEAC
	mov	ax, 1	;@2FEB0
	push	ax	;@2FEB3
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@2FEB4
	mov	ah, 0	;@2FEB9
	or	ax, ax	;@2FEBB
	jne	@@36	;@2FEBD
	mov	ax, 184h	;@2FEBF
	push	ax	;@2FEC2
	mov	es, word ptr ds:[83A2h]	;@2FEC3
	push	word ptr es:[di+8]	;@2FEC7
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@2FECB
	push	dx	;@2FED0
	push	ax	;@2FED1
	push	si	;@2FED2
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@2FED3
	push	dx	;@2FED8
	push	ax	;@2FED9
	mov	es, word ptr ds:[83A2h]	;@2FEDA
	push	word ptr es:[di+16h]	;@2FEDE
	xor	ax, ax	;@2FEE2
	push	ax	;@2FEE4
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@2FEE5
@@36:	push	si	;@2FEEA
	push	di	;@2FEEB
	db	9Ah, 5Ch, 0, 0F8h, 1	; lcall 0x1f8, 0x5c	;@2FEEC
	push	ax	;@2FEF1
	xor	ax, ax	;@2FEF2
	push	ax	;@2FEF4
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@2FEF5
	jmp	short @@39	;@2FEFA
@@37:	push	di	;@2FEFC
	push	word ptr [bp+0Ah]	;@2FEFD
	push	word ptr [bp+8]	;@2FF00
	push	word ptr [bp+6]	;@2FF03
	mov	ax, 4Dh	;@2FF06
	push	ax	;@2FF09
	db	9Ah, 2Ah, 0, 0E8h, 1	; lcall 0x1e8, 0x2a	;@2FF0A
	xor	ax, ax	;@2FF0F
@@38:	push	ax	;@2FF11
	push	di	;@2FF12
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@2FF13
@@39:	pop	di	;@2FF18
	pop	si	;@2FF19
	mov	sp, bp	;@2FF1A
	pop	bp	;@2FF1C
	retf	8	;@2FF1D
	push	bp	;@2FF20
	mov	bp, sp	;@2FF21
	push	si	;@2FF23
	mov	si, word ptr [bp+6]	;@2FF24
	or	si, si	;@2FF27
	je	@@40	;@2FF29
	mov	es, word ptr ds:[6644h]	;@2FF2B
	cmp	word ptr es:[si+8], 0	;@2FF2F
	je	@@40	;@2FF34
	push	word ptr es:[si+8]	;@2FF36
	db	9Ah, 2Ah, 0, 20h, 3	; lcall 0x320, 0x2a	;@2FF3A
	push	ax	;@2FF3F
	xor	ax, ax	;@2FF40
	push	ax	;@2FF42
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@2FF43
	jmp	short @@41	;@2FF48
@@40:	xor	ax, ax	;@2FF4A
@@41:	pop	si	;@2FF4C
	pop	bp	;@2FF4D
	retf	2	;@2FF4E
O074	ends

G2FF51	segment byte public 'CODE'
	db	0ECh, 3, 0DFh, 3, 7Bh, 3, 6Fh, 3, 63h, 3, 5Dh, 3, 31h, 3, 2Bh	;@2FF51
	db	3, 19h, 3, 0F7h, 2, 0DCh, 2, 0CEh, 2, 0B8h, 2, 92h, 2, 6Eh, 2
	db	63h, 2, 5Dh, 2, 49h, 2, 0C4h, 1, 75h, 1, 6Ah, 1, 4Dh, 1, 36h, 1
	db	5, 1, 0F7h, 0, 0E0h, 0, 0A2h, 7, 99h, 7, 6Bh, 7, 45h, 7, 3Ch, 7
	db	31h, 7, 2Bh, 7, 1Ah, 7, 0Eh, 7, 5, 7, 0E9h, 6, 0BFh, 6, 92h, 6
	db	69h, 6, 55h, 6, 0F2h, 5, 0E5h, 5, 0CCh, 5, 6Ah, 5, 64h, 5, 4Ah
	db	5, 44h, 5, 35h, 5, 2Fh, 5, 1Dh, 5, 17h, 5, 0F4h, 4, 0E8h, 4, 0D4h
	db	4, 0C8h, 4, 0B5h, 4, 0A4h, 4, 83h, 4, 7Dh, 4, 4Ch, 4, 0DEh, 0Bh
	db	0D1h, 0Bh, 0CBh, 0Bh, 0BAh, 0Bh, 0ACh, 0Bh, 9Dh, 0Bh, 94h, 0Bh
	db	77h, 0Bh, 70h, 0Bh, 62h, 0Bh, 5Ch, 0Bh, 52h, 0Bh, 40h, 0Bh, 3Ah
	db	0Bh, 30h, 0Bh, 1Eh, 0Bh, 0Fh, 0Bh, 9, 0Bh, 0FFh, 0Ah, 0EDh, 0Ah
	db	0E7h, 0Ah, 0CEh, 0Ah, 0C4h, 0Ah, 0B6h, 0Ah, 14h, 0Ah, 9, 0Ah, 0DBh
	db	9, 0B2h, 9, 0A9h, 9, 9Eh, 9, 92h, 9, 62h, 9, 56h, 9, 4Bh, 9, 2Eh
	db	9, 6, 9, 0D2h, 8, 0C2h, 8, 0BBh, 8, 4Eh, 8, 3Ah, 8, 24h, 8, 71h
	db	0Fh, 17h, 0Fh, 0EAh, 0Eh, 0C8h, 0Eh, 0BEh, 0Eh, 0B8h, 0Eh, 0A7h
	db	0Eh, 74h, 0Eh, 60h, 0Eh, 4Ch, 0Eh, 43h, 0Eh, 0F7h, 0Dh, 0CEh, 0Dh
	db	0F8h, 0Ch, 0C1h, 0Ch, 0B5h, 0Ch, 0A9h, 0Ch, 0A0h, 0Ch, 81h, 0Ch
	db	6Fh, 0Ch, 69h, 0Ch, 58h, 0Ch, 3Fh, 0Ch, 39h, 0Ch, 19h, 0Ch, 0Dh
	db	0Ch, 6, 0Ch, 0F7h, 13h, 0DAh, 13h, 0CFh, 13h, 0B8h, 13h, 0A8h
	db	13h, 97h, 13h, 76h, 13h, 4Ah, 13h, 2Dh, 13h, 20h, 13h, 13h, 13h
	db	0F0h, 12h, 0D4h, 12h, 0CAh, 12h, 0B8h, 12h, 0AEh, 12h, 9Fh, 12h
	db	89h, 12h, 81h, 12h, 72h, 12h, 5Fh, 12h, 59h, 12h, 40h, 12h, 32h
	db	12h, 1Bh, 12h, 15h, 12h, 0EBh, 11h, 0DDh, 11h, 0D3h, 11h, 0CDh
	db	11h, 0C7h, 11h, 0BAh, 11h, 98h, 11h, 91h, 11h, 79h, 11h, 66h, 11h
	db	5Bh, 11h, 52h, 11h, 3Dh, 11h, 33h, 11h, 29h, 11h, 15h, 11h, 4
	db	11h, 0EDh, 10h, 0E7h, 10h, 8Eh, 10h, 44h, 10h, 2Fh, 10h, 0A6h
	db	15h, 9Dh, 15h, 76h, 15h, 6Dh, 15h, 58h, 15h, 4Fh, 15h, 48h, 15h
	db	36h, 15h, 2Eh, 15h, 17h, 15h, 0F7h, 14h, 0C0h, 14h, 0A1h, 14h
	db	8Ah, 14h, 84h, 14h, 5Bh, 14h, 51h, 14h, 4Bh, 14h, 45h, 14h, 38h
	db	14h, 16h, 14h, 0Fh, 14h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0
G2FF51	ends

O075	segment para public 'CODE'
	assume	cs:O075
PARSE_MEMBER_SELECTOR:	push	bp	;@300F0
	mov	bp, sp	;@300F1
	sub	sp, 18h	;@300F3
	push	si	;@300F6
	push	di	;@300F7
	mov	byte ptr [bp-3], 0	;@300F8
	mov	word ptr [bp-2], 0	;@300FC
	cmp	word ptr ds:[60DEh], 31h	;@30101
	jne	@@1	;@30106
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@30108
	cmp	word ptr ds:[847Ch], 67h	;@3010D
	jne	@@1	;@30112
	db	9Ah, 61h, 0, 0C0h, 3	; lcall 0x3c0, 0x61	;@30114
	mov	word ptr [bp-2], ax	;@30119
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3011C
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@30121
@@1:	cmp	word ptr [bp-2], 0	;@30126
	jne	@@2	;@3012A
	jmp	@@10	;@3012C
@@2:	cmp	word ptr ds:[60DEh], 2Bh	;@3012F
	je	@@3	;@30134
	jmp	@@10	;@30136
@@3:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@30139
	cmp	word ptr ds:[60DEh], 31h	;@3013E
	je	@@5	;@30143
	mov	ax, 2Bh	;@30145
@@4:	push	ax	;@30148
	xor	ax, ax	;@30149
	push	ax	;@3014B
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@3014C
	jmp	@@29	;@30151
@@5:	push	word ptr ds:[65A7h]	;@30154
	db	9Ah, 39h, 0, 28h, 3	; lcall 0x328, 0x39	;@30158
	mov	di, ax	;@3015D
	or	di, di	;@3015F
	jne	@@6	;@30161
	push	word ptr ds:[65A7h]	;@30163
	db	9Ah, 39h, 0, 28h, 3	; lcall 0x328, 0x39	;@30167
	mov	di, ax	;@3016C
@@6:	or	di, di	;@3016E
	je	@@8	;@30170
	mov	es, word ptr ds:[662Ch]	;@30172
	mov	al, byte ptr es:[di+7]	;@30176
	mov	ah, 0	;@3017A
	sar	ax, 1	;@3017C
	sar	ax, 1	;@3017E
	sar	ax, 1	;@30180
	cmp	ax, 0Bh	;@30182
	je	@@7	;@30185
	mov	al, byte ptr es:[di+7]	;@30187
	mov	ah, 0	;@3018B
	sar	ax, 1	;@3018D
	sar	ax, 1	;@3018F
	sar	ax, 1	;@30191
	cmp	ax, 8	;@30193
	jne	@@8	;@30196
@@7:	mov	es, word ptr ds:[662Ch]	;@30198
	push	word ptr es:[di+4]	;@3019C
	push	word ptr [bp-2]	;@301A0
	mov	ax, 1	;@301A3
	push	ax	;@301A6
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@301A7
	mov	ah, 0	;@301AC
	or	ax, ax	;@301AE
	jne	@@9	;@301B0
@@8:	mov	ax, 7Dh	;@301B2
	jmp	@@4	;@301B5
@@9:	push	word ptr ds:[63AAh]	;@301B7
	mov	ax, 4	;@301BB
	push	ax	;@301BE
	db	9Ah, 7Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x7a	;@301BF
	mov	si, ax	;@301C4
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@301C6
	jmp	@@28	;@301CB
@@10:	cmp	word ptr ds:[60DEh], 31h	;@301CE
	je	@@11	;@301D3
	cmp	word ptr ds:[60DEh], 6Dh	;@301D5
	je	@@11	;@301DA
	jmp	@@26	;@301DC
@@11:	cmp	word ptr ds:[60DEh], 31h	;@301DF
	jne	@@12	;@301E4
	push	word ptr ds:[65A7h]	;@301E6
	xor	ax, ax	;@301EA
	push	ax	;@301EC
	db	9Ah, 7Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x7a	;@301ED
	mov	si, ax	;@301F2
	jmp	@@23	;@301F4
@@12:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@301F7
	push	ds	;@301FC
	mov	ax, 659Eh	;@301FD
	push	ax	;@30200
	db	9Ah, 25h, 0, 0B0h, 3	; lcall 0x3b0, 0x25	;@30201
	or	al, al	;@30206
	jne	@@13	;@30208
	jmp	@@20	;@3020A
@@13:	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@3020D
	cmp	word ptr ds:[847Ch], 67h	;@30212
	jne	@@14	;@30217
	jmp	@@20	;@30219
@@14:	mov	ax, word ptr ds:[60E4h]	;@3021C
	mov	word ptr [bp-6], ax	;@3021F
	mov	ax, 6	;@30222
	push	ax	;@30225
	push	ss	;@30226
	lea	ax, [bp-0Ah]	;@30227
	push	ax	;@3022A
	push	ss	;@3022B
	lea	ax, [bp-15h]	;@3022C
	push	ax	;@3022F
	push	ss	;@30230
	lea	ax, [bp-16h]	;@30231
	push	ax	;@30234
	push	ss	;@30235
	lea	ax, [bp-6]	;@30236
	push	ax	;@30239
	push	ss	;@3023A
	lea	ax, [bp-14h]	;@3023B
	push	ax	;@3023E
	push	ss	;@3023F
	lea	ax, [bp-17h]	;@30240
	push	ax	;@30243
	db	9Ah, 34h, 0, 40h, 2	; lcall 0x240, 0x34	;@30244
	cmp	word ptr [bp-0Ah], 82h	;@30249
	jne	@@15	;@3024E
	cmp	byte ptr [bp-15h], 0	;@30250
	jne	@@15	;@30254
	cmp	byte ptr [bp-16h], 0	;@30256
	je	@@19	;@3025A
@@15:	mov	ax, 102h	;@3025C
	push	ax	;@3025F
	cmp	byte ptr [bp-15h], 0	;@30260
	je	@@16	;@30264
	mov	dx, ds	;@30266
	mov	ax, 0FC2h	;@30268
	jmp	short @@18	;@3026B
@@16:	cmp	byte ptr [bp-16h], 0	;@3026D
	je	@@17	;@30271
	mov	dx, ds	;@30273
	mov	ax, 0FC9h	;@30275
	jmp	short @@18	;@30278
@@17:	mov	bx, word ptr [bp-0Ah]	;@3027A
	shl	bx, 1	;@3027D
	push	word ptr [bx+639Eh]	;@3027F
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@30283
@@18:	push	dx	;@30288
	push	ax	;@30289
	xor	ax, ax	;@3028A
	xor	dx, dx	;@3028C
	push	ax	;@3028E
	push	dx	;@3028F
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@30290
@@19:	push	word ptr [bp-6]	;@30295
	mov	ax, 6	;@30298
	push	ax	;@3029B
	push	ss	;@3029C
	lea	ax, [bp-8]	;@3029D
	push	ax	;@302A0
	push	ss	;@302A1
	lea	ax, [bp-0Ch]	;@302A2
	push	ax	;@302A5
	push	ss	;@302A6
	lea	ax, [bp-0Eh]	;@302A7
	push	ax	;@302AA
	push	ss	;@302AB
	lea	ax, [bp-10h]	;@302AC
	push	ax	;@302AF
	push	ss	;@302B0
	lea	ax, [bp-14h]	;@302B1
	push	ax	;@302B4
	push	ss	;@302B5
	push	ax	;@302B6
	db	9Ah, 3Eh, 0, 40h, 2	; lcall 0x240, 0x3e	;@302B7
	push	word ptr ds:[640Ch]	;@302BC
	mov	ax, 2	;@302C0
	push	ax	;@302C3
	db	9Ah, 7Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x7a	;@302C4
	mov	si, ax	;@302C9
	mov	es, word ptr ds:[83A2h]	;@302CB
	mov	ax, word ptr [bp-8]	;@302CF
	mov	word ptr es:[si+0Eh], ax	;@302D2
	jmp	short @@24	;@302D6
@@20:	mov	bx, word ptr ds:[659Eh]	;@302D8
	shl	bx, 1	;@302DC
	push	word ptr [bx+639Eh]	;@302DE
	mov	ax, 1	;@302E2
	push	ax	;@302E5
	db	9Ah, 7Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x7a	;@302E6
	mov	si, ax	;@302EB
	cmp	word ptr ds:[60DEh], 1	;@302ED
	jne	@@21	;@302F2
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@302F4
	cmp	word ptr ds:[60DEh], 2	;@302F9
	je	@@23	;@302FE
	mov	ax, 0E9h	;@30300
	push	ax	;@30303
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@30304
	jmp	short @@23	;@30309
@@21:	cmp	word ptr ds:[60DEh], 3	;@3030B
	jne	@@22	;@30310
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@30312
	cmp	word ptr ds:[60DEh], 4	;@30317
	je	@@23	;@3031C
	mov	ax, 0E5h	;@3031E
	push	ax	;@30321
	push	ds	;@30322
	mov	ax, 0FD1h	;@30323
	push	ax	;@30326
	xor	ax, ax	;@30327
	xor	dx, dx	;@30329
	push	ax	;@3032B
	push	dx	;@3032C
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@3032D
	jmp	short @@23	;@30332
@@22:	mov	bx, word ptr ds:[60DEh]	;@30334
	shl	bx, 1	;@30338
	test	word ptr [bx+7D3h], 400h	;@3033A
	jne	@@23	;@30340
	mov	ax, 9Fh	;@30342
	push	ax	;@30345
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@30346
	mov	byte ptr [bp-3], 1	;@3034B
@@23:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3034F
@@24:	cmp	byte ptr [bp-3], 0	;@30354
	je	@@25	;@30358
	xor	ax, ax	;@3035A
	push	ax	;@3035C
	push	si	;@3035D
	jmp	short @@27	;@3035E
@@25:	mov	es, word ptr ds:[83A2h]	;@30360
	mov	ax, word ptr [bp-2]	;@30364
	mov	word ptr es:[si+0Ch], ax	;@30367
	jmp	short @@28	;@3036B
@@26:	mov	ax, 0D0h	;@3036D
	push	ax	;@30370
	xor	ax, ax	;@30371
	push	ax	;@30373
@@27:	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@30374
	mov	si, ax	;@30379
@@28:	mov	bx, word ptr [bp+6]	;@3037B
	mov	es, word ptr ds:[83A2h]	;@3037E
	mov	word ptr es:[bx+0Ch], si	;@30382
	mov	ax, word ptr [bp+6]	;@30386
@@29:	pop	di	;@30389
	pop	si	;@3038A
	mov	sp, bp	;@3038B
	pop	bp	;@3038D
	retf	2	;@3038E
	push	bp	;@30391
	mov	bp, sp	;@30392
	sub	sp, 3Ah	;@30394
	push	si	;@30397
	push	di	;@30398
	mov	byte ptr [bp-0Bh], 0	;@30399
	mov	word ptr [bp-4], 0	;@3039D
	mov	word ptr [bp-0Eh], 0	;@303A2
	mov	word ptr [bp-8], 0	;@303A7
	cmp	word ptr ds:[60DEh], 31h	;@303AC
	jne	@@30	;@303B1
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@303B3
	cmp	word ptr ds:[847Ch], 67h	;@303B8
	jne	@@30	;@303BD
	db	9Ah, 61h, 0, 0C0h, 3	; lcall 0x3c0, 0x61	;@303BF
	mov	word ptr [bp-4], ax	;@303C4
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@303C7
@@30:	mov	byte ptr [bp-1], 0	;@303CC
	cmp	word ptr ds:[60DEh], 67h	;@303D0
	jne	@@31	;@303D5
	mov	byte ptr [bp-1], 1	;@303D7
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@303DB
@@31:	mov	word ptr [bp-6], 0	;@303E0
	cmp	word ptr ds:[60DEh], 6Dh	;@303E5
	je	@@32	;@303EA
	jmp	@@47	;@303EC
@@32:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@303EF
	push	ds	;@303F4
	mov	ax, 659Eh	;@303F5
	push	ax	;@303F8
	db	9Ah, 25h, 0, 0B0h, 3	; lcall 0x3b0, 0x25	;@303F9
	or	al, al	;@303FE
	jne	@@33	;@30400
	jmp	@@40	;@30402
@@33:	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@30405
	cmp	word ptr ds:[847Ch], 67h	;@3040A
	jne	@@34	;@3040F
	jmp	@@40	;@30411
@@34:	mov	word ptr [bp-8], 2	;@30414
	lea	ax, [bp-3Ah]	;@30419
	push	ss	;@3041C
	push	ax	;@3041D
	mov	ax, 659Eh	;@3041E
	push	ds	;@30421
	push	ax	;@30422
	mov	cx, 13h	;@30423
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@30426
	mov	ax, word ptr ds:[65A1h]	;@3042B
	mov	word ptr [bp-14h], ax	;@3042E
	mov	ax, word ptr ds:[65A3h]	;@30431
	mov	word ptr [bp-12h], ax	;@30434
	mov	ax, word ptr ds:[65A5h]	;@30437
	mov	word ptr [bp-10h], ax	;@3043A
	mov	word ptr [bp-3Ah], 37h	;@3043D
	mov	ax, word ptr ds:[640Ch]	;@30442
	mov	word ptr [bp-6], ax	;@30445
	mov	ax, word ptr ds:[60E4h]	;@30448
	mov	word ptr [bp-16h], ax	;@3044B
	mov	ax, 6	;@3044E
	push	ax	;@30451
	push	ss	;@30452
	lea	ax, [bp-18h]	;@30453
	push	ax	;@30456
	push	ss	;@30457
	lea	ax, [bp-23h]	;@30458
	push	ax	;@3045B
	push	ss	;@3045C
	lea	ax, [bp-24h]	;@3045D
	push	ax	;@30460
	push	ss	;@30461
	lea	ax, [bp-16h]	;@30462
	push	ax	;@30465
	push	ss	;@30466
	lea	ax, [bp-22h]	;@30467
	push	ax	;@3046A
	push	ss	;@3046B
	lea	ax, [bp-25h]	;@3046C
	push	ax	;@3046F
	db	9Ah, 34h, 0, 40h, 2	; lcall 0x240, 0x34	;@30470
	cmp	word ptr [bp-18h], 82h	;@30475
	jne	@@35	;@3047A
	cmp	byte ptr [bp-23h], 0	;@3047C
	jne	@@35	;@30480
	cmp	byte ptr [bp-24h], 0	;@30482
	je	@@39	;@30486
@@35:	mov	ax, 102h	;@30488
	push	ax	;@3048B
	cmp	byte ptr [bp-23h], 0	;@3048C
	je	@@36	;@30490
	mov	dx, ds	;@30492
	mov	ax, 0FC2h	;@30494
	jmp	short @@38	;@30497
@@36:	cmp	byte ptr [bp-24h], 0	;@30499
	je	@@37	;@3049D
	mov	dx, ds	;@3049F
	mov	ax, 0FC9h	;@304A1
	jmp	short @@38	;@304A4
@@37:	mov	bx, word ptr [bp-18h]	;@304A6
	shl	bx, 1	;@304A9
	push	word ptr [bx+639Eh]	;@304AB
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@304AF
@@38:	push	dx	;@304B4
	push	ax	;@304B5
	xor	ax, ax	;@304B6
	xor	dx, dx	;@304B8
	push	ax	;@304BA
	push	dx	;@304BB
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@304BC
@@39:	push	word ptr [bp-16h]	;@304C1
	mov	ax, 6	;@304C4
	push	ax	;@304C7
	push	ss	;@304C8
	lea	ax, [bp-0Eh]	;@304C9
	push	ax	;@304CC
	push	ss	;@304CD
	lea	ax, [bp-1Ah]	;@304CE
	push	ax	;@304D1
	push	ss	;@304D2
	lea	ax, [bp-1Ch]	;@304D3
	push	ax	;@304D6
	push	ss	;@304D7
	lea	ax, [bp-1Eh]	;@304D8
	push	ax	;@304DB
	push	ss	;@304DC
	lea	ax, [bp-22h]	;@304DD
	push	ax	;@304E0
	push	ss	;@304E1
	push	ax	;@304E2
	db	9Ah, 3Eh, 0, 40h, 2	; lcall 0x240, 0x3e	;@304E3
	jmp	@@49	;@304E8
@@40:	mov	word ptr [bp-8], 1	;@304EB
	mov	bx, word ptr ds:[659Eh]	;@304F0
	shl	bx, 1	;@304F4
	mov	ax, word ptr [bx+639Eh]	;@304F6
	mov	word ptr [bp-6], ax	;@304FA
	lea	ax, [bp-3Ah]	;@304FD
	push	ss	;@30500
	push	ax	;@30501
	mov	ax, 659Eh	;@30502
	push	ds	;@30505
	push	ax	;@30506
	mov	cx, 13h	;@30507
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@3050A
	mov	ax, word ptr ds:[65A1h]	;@3050F
	mov	word ptr [bp-14h], ax	;@30512
	mov	ax, word ptr ds:[65A3h]	;@30515
	mov	word ptr [bp-12h], ax	;@30518
	mov	ax, word ptr ds:[65A5h]	;@3051B
	mov	word ptr [bp-10h], ax	;@3051E
	mov	bx, word ptr ds:[60DEh]	;@30521
	shl	bx, 1	;@30525
	test	word ptr [bx+7D3h], 400h	;@30527
	jne	@@42	;@3052D
	mov	ax, 9Fh	;@3052F
@@41:	push	ax	;@30532
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@30533
	jmp	short @@46	;@30538
@@42:	cmp	word ptr ds:[60DEh], 3	;@3053A
	je	@@43	;@3053F
	cmp	word ptr ds:[60DEh], 1	;@30541
	jne	@@46	;@30546
@@43:	cmp	word ptr ds:[60DEh], 3	;@30548
	jne	@@44	;@3054D
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@3054F
	cmp	word ptr ds:[847Ch], 4	;@30554
	je	@@44	;@30559
	mov	ax, 0E5h	;@3055B
	push	ax	;@3055E
	push	ds	;@3055F
	mov	ax, 0FDDh	;@30560
	push	ax	;@30563
	xor	ax, ax	;@30564
	xor	dx, dx	;@30566
	push	ax	;@30568
	push	dx	;@30569
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@3056A
	jmp	short @@46	;@3056F
@@44:	cmp	word ptr ds:[60DEh], 1	;@30571
	jne	@@45	;@30576
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@30578
	cmp	word ptr ds:[847Ch], 2	;@3057D
	je	@@45	;@30582
	mov	ax, 0E9h	;@30584
	jmp	@@41	;@30587
@@45:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@30589
@@46:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3058E
	jmp	short @@49	;@30593
@@47:	cmp	word ptr ds:[60DEh], 31h	;@30595
	jne	@@48	;@3059A
	mov	ax, word ptr ds:[65A7h]	;@3059C
	mov	word ptr [bp-6], ax	;@3059F
	lea	ax, [bp-3Ah]	;@305A2
	push	ss	;@305A5
	push	ax	;@305A6
	mov	ax, 659Eh	;@305A7
	push	ds	;@305AA
	push	ax	;@305AB
	mov	cx, 13h	;@305AC
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@305AF
	mov	ax, word ptr ds:[65A1h]	;@305B4
	mov	word ptr [bp-14h], ax	;@305B7
	mov	ax, word ptr ds:[65A3h]	;@305BA
	mov	word ptr [bp-12h], ax	;@305BD
	mov	ax, word ptr ds:[65A5h]	;@305C0
	mov	word ptr [bp-10h], ax	;@305C3
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@305C6
	jmp	short @@49	;@305CB
@@48:	mov	ax, 0D4h	;@305CD
	push	ax	;@305D0
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@305D1
@@49:	xor	di, di	;@305D6
	xor	si, si	;@305D8
	cmp	word ptr [bp-6], 0	;@305DA
	jne	@@51	;@305DE
@@50:	xor	ax, ax	;@305E0
	push	ax	;@305E2
	push	ax	;@305E3
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@305E4
	jmp	@@79	;@305E9
@@51:	cmp	byte ptr [bp-1], 0	;@305EC
	je	@@53	;@305F0
	cmp	word ptr [bp-4], 0	;@305F2
	jne	@@52	;@305F6
	jmp	short @@57	;@305F8
@@52:	push	word ptr [bp-6]	;@305FA
	push	word ptr [bp-4]	;@305FD
	db	9Ah, 25h, 0, 40h, 5	; lcall 0x540, 0x25	;@30600
	mov	si, ax	;@30605
	cmp	word ptr ds:[6654h], 0	;@30607
	je	@@58	;@3060C
	push	word ptr [bp-4]	;@3060E
	push	word ptr ds:[6654h]	;@30611
	mov	al, 0	;@30615
	push	ax	;@30617
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@30618
	mov	byte ptr [bp-0Bh], al	;@3061D
	jmp	short @@58	;@30620
@@53:	push	word ptr [bp-6]	;@30622
	db	9Ah, 0B1h, 0, 28h, 3	; lcall 0x328, 0xb1	;@30625
	mov	di, ax	;@3062A
	or	di, di	;@3062C
	jne	@@56	;@3062E
	cmp	word ptr ds:[6654h], 0	;@30630
	je	@@56	;@30635
	push	word ptr [bp-6]	;@30637
	push	word ptr ds:[6654h]	;@3063A
	db	9Ah, 25h, 0, 40h, 5	; lcall 0x540, 0x25	;@3063E
	mov	si, ax	;@30643
	or	si, si	;@30645
	je	@@54	;@30647
	mov	ax, 1	;@30649
	jmp	short @@55	;@3064C
@@54:	xor	ax, ax	;@3064E
@@55:	mov	byte ptr [bp-0Bh], al	;@30650
@@56:	or	di, di	;@30653
	jne	@@58	;@30655
	mov	al, byte ptr [bp-0Bh]	;@30657
	mov	ah, 0	;@3065A
	or	ax, ax	;@3065C
	jne	@@58	;@3065E
@@57:	push	word ptr [bp-6]	;@30660
	mov	bx, word ptr ds:[65DCh]	;@30663
	mov	es, word ptr ds:[7A46h]	;@30667
	push	word ptr es:[bx+4]	;@3066B
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@3066F
	mov	di, ax	;@30674
@@58:	cmp	byte ptr ds:[79ECh], 0	;@30676
	je	@@59	;@3067B
	cmp	byte ptr ds:[1715h], 0	;@3067D
	je	@@59	;@30682
	xor	di, di	;@30684
@@59:	or	si, si	;@30686
	jne	@@60	;@30688
	cmp	word ptr [bp-4], 0	;@3068A
	jne	@@60	;@3068E
	push	di	;@30690
	push	ss	;@30691
	lea	ax, [bp-3Ah]	;@30692
	push	ax	;@30695
	lea	ax, [bp-14h]	;@30696
	mov	dx, ss	;@30699
	mov	cx, 6	;@3069B
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@3069E
	db	9Ah, 34h, 0, 0D0h, 2	; lcall 0x2d0, 0x34	;@306A3
	jmp	@@79	;@306A8
@@60:	or	si, si	;@306AB
	jne	@@62	;@306AD
	mov	ax, 5Ah	;@306AF
	push	ax	;@306B2
	push	word ptr [bp-6]	;@306B3
	push	word ptr [bp-8]	;@306B6
	push	word ptr [bp-4]	;@306B9
	push	word ptr [bp-0Eh]	;@306BC
	db	9Ah, 2Fh, 0, 0C8h, 2	; lcall 0x2c8, 0x2f	;@306BF
	push	dx	;@306C4
	push	ax	;@306C5
	xor	ax, ax	;@306C6
	xor	dx, dx	;@306C8
	push	ax	;@306CA
	push	dx	;@306CB
@@61:	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@306CC
	jmp	@@50	;@306D1
@@62:	cmp	word ptr [bp-0Eh], 0	;@306D4
	jne	@@63	;@306D8
	jmp	@@71	;@306DA
@@63:	mov	es, word ptr ds:[7AC0h]	;@306DD
	mov	di, word ptr es:[si+6]	;@306E1
	jmp	short @@65	;@306E5
@@64:	mov	es, word ptr ds:[662Ch]	;@306E7
	mov	di, word ptr es:[di+13h]	;@306EB
@@65:	or	di, di	;@306EF
	je	@@66	;@306F1
	mov	es, word ptr ds:[662Ch]	;@306F3
	mov	bx, word ptr es:[di+4]	;@306F7
	mov	es, word ptr ds:[65B6h]	;@306FB
	mov	ax, word ptr es:[bx+7]	;@306FF
	cmp	ax, word ptr [bp-0Eh]	;@30703
	jne	@@64	;@30706
@@66:	or	di, di	;@30708
	jne	@@69	;@3070A
	cmp	word ptr [bp-4], 0	;@3070C
	jne	@@67	;@30710
	mov	ax, word ptr ds:[6654h]	;@30712
	jmp	short @@68	;@30715
@@67:	mov	ax, word ptr [bp-4]	;@30717
@@68:	mov	word ptr [bp-16h], ax	;@3071A
	mov	ax, 12h	;@3071D
	push	ax	;@30720
	db	9Ah, 2Fh, 0, 28h, 3	; lcall 0x328, 0x2f	;@30721
	mov	word ptr [bp-18h], ax	;@30726
	mov	bx, word ptr [bp-18h]	;@30729
	mov	es, word ptr ds:[65B6h]	;@3072C
	mov	ax, word ptr [bp-0Eh]	;@30730
	mov	word ptr es:[bx+7], ax	;@30733
	mov	ax, 0D1h	;@30737
	push	ax	;@3073A
	mov	es, word ptr ds:[7AC0h]	;@3073B
	push	word ptr es:[si+2]	;@3073F
	mov	ax, 2	;@30743
	push	ax	;@30746
	push	word ptr [bp-18h]	;@30747
	push	word ptr [bp-16h]	;@3074A
	db	9Ah, 2Fh, 0, 0C8h, 2	; lcall 0x2c8, 0x2f	;@3074D
	push	dx	;@30752
	push	ax	;@30753
	push	word ptr [bp-16h]	;@30754
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@30757
	push	dx	;@3075C
	push	ax	;@3075D
	jmp	@@61	;@3075E
@@69:	xor	si, si	;@30761
	push	di	;@30763
@@70:	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@30764
	mov	word ptr [bp-0Ah], ax	;@30769
	mov	bx, word ptr [bp-0Ah]	;@3076C
	mov	es, word ptr ds:[83A2h]	;@3076F
	mov	ax, word ptr [bp-4]	;@30773
	mov	word ptr es:[bx+0Eh], ax	;@30776
	jmp	@@77	;@3077A
@@71:	mov	es, word ptr ds:[7AC0h]	;@3077D
	mov	al, byte ptr es:[si+4]	;@30781
	mov	ah, 0	;@30785
	and	ax, 3	;@30787
	mov	bx, ax	;@3078A
	cmp	bx, 3	;@3078C
	jbe	@@72	;@3078F
	jmp	@@77	;@30791
@@72:	shl	bx, 1	;@30794
	jmp	word ptr cs:[bx+7DEh]	;@30796
	cmp	word ptr ds:[612Eh], 0	;@3079B
	jne	@@73	;@307A0
	cmp	word ptr ds:[60F8h], 0	;@307A2
	je	@@73	;@307A7
	cmp	byte ptr [bp-0Bh], 0	;@307A9
	je	@@73	;@307AD
	mov	ax, 0F9h	;@307AF
	push	ax	;@307B2
	mov	es, word ptr ds:[7AC0h]	;@307B3
	push	word ptr es:[si+2]	;@307B7
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@307BB
	jmp	@@50	;@307C0
@@73:	push	si	;@307C3
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@307C4
	mov	word ptr [bp-0Ah], ax	;@307C9
	mov	bx, word ptr [bp-0Ah]	;@307CC
	mov	es, word ptr ds:[83A2h]	;@307CF
	mov	ax, word ptr [bp-4]	;@307D3
	mov	word ptr es:[bx+0Ch], ax	;@307D6
	jmp	@@77	;@307DA
	mov	es, word ptr ds:[7AC0h]	;@307DD
	push	word ptr es:[si+8]	;@307E1
	mov	ax, word ptr es:[si+6]	;@307E5
	cwd	;@307E9
	push	dx	;@307EA
	push	ax	;@307EB
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@307EC
	mov	word ptr [bp-0Ah], ax	;@307F1
	mov	byte ptr [bp-0Bh], 0	;@307F4
	push	si	;@307F8
	push	word ptr ds:[6654h]	;@307F9
	db	9Ah, 34h, 0, 40h, 5	; lcall 0x540, 0x34	;@307FD
	mov	ah, 0	;@30802
	or	ax, ax	;@30804
	je	@@74	;@30806
	jmp	@@77	;@30808
@@74:	mov	ax, 0B6h	;@3080B
	push	ax	;@3080E
	push	si	;@3080F
	db	9Ah, 3Eh, 0, 0C8h, 2	; lcall 0x2c8, 0x3e	;@30810
	push	dx	;@30815
	push	ax	;@30816
	xor	ax, ax	;@30817
	xor	dx, dx	;@30819
	push	ax	;@3081B
	push	dx	;@3081C
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@3081D
	jmp	short @@77	;@30822
	mov	byte ptr [bp-0Bh], 0	;@30824
	mov	es, word ptr ds:[7AC0h]	;@30828
	push	word ptr es:[si+6]	;@3082C
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@30830
	mov	word ptr [bp-0Ah], ax	;@30835
	push	si	;@30838
	push	word ptr ds:[6654h]	;@30839
	db	9Ah, 34h, 0, 40h, 5	; lcall 0x540, 0x34	;@3083D
	mov	ah, 0	;@30842
	or	ax, ax	;@30844
	jne	@@77	;@30846
	mov	ax, 0B6h	;@30848
	push	ax	;@3084B
	push	si	;@3084C
	db	9Ah, 3Eh, 0, 0C8h, 2	; lcall 0x2c8, 0x3e	;@3084D
	push	dx	;@30852
	push	ax	;@30853
	xor	ax, ax	;@30854
	xor	dx, dx	;@30856
	push	ax	;@30858
	push	dx	;@30859
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@3085A
	jmp	short @@77	;@3085F
	cmp	word ptr ds:[612Eh], 0	;@30861
	je	@@75	;@30866
	mov	al, byte ptr [bp-0Bh]	;@30868
	mov	ah, 0	;@3086B
	or	ax, ax	;@3086D
	jne	@@76	;@3086F
@@75:	mov	es, word ptr ds:[7AC0h]	;@30871
	push	word ptr es:[si+6]	;@30875
	jmp	@@70	;@30879
@@76:	push	si	;@3087C
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@3087D
	mov	word ptr [bp-0Ah], ax	;@30882
	mov	bx, word ptr [bp-0Ah]	;@30885
	mov	es, word ptr ds:[83A2h]	;@30888
	mov	ax, word ptr [bp-4]	;@3088C
	mov	word ptr es:[bx+0Ch], ax	;@3088F
@@77:	cmp	byte ptr [bp-0Bh], 0	;@30893
	je	@@78	;@30897
	cmp	word ptr ds:[612Eh], 0	;@30899
	je	@@78	;@3089E
	mov	ax, 2Fh	;@308A0
	push	ax	;@308A3
	push	word ptr ds:[612Eh]	;@308A4
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@308A8
	push	ax	;@308AD
	push	word ptr [bp-0Ah]	;@308AE
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@308B1
	mov	word ptr [bp-0Ah], ax	;@308B6
	mov	bx, word ptr [bp-0Ah]	;@308B9
	mov	es, word ptr ds:[83A2h]	;@308BC
	or	byte ptr es:[bx+6], 2	;@308C0
@@78:	mov	ax, word ptr [bp-0Ah]	;@308C5
@@79:	pop	di	;@308C8
	pop	si	;@308C9
	mov	sp, bp	;@308CA
	pop	bp	;@308CC
	retf	;@308CD
	db	0ABh, 6, 0EDh, 6, 34h, 7, 71h, 7	;@308CE
	push	bp	;@308D6
	mov	bp, sp	;@308D7
	sub	sp, 0Ch	;@308D9
	push	si	;@308DC
	push	di	;@308DD
	mov	ax, word ptr ds:[60E4h]	;@308DE
	mov	word ptr [bp-4], ax	;@308E1
	mov	ax, 3	;@308E4
	push	ax	;@308E7
	push	ss	;@308E8
	lea	ax, [bp-2]	;@308E9
	push	ax	;@308EC
	push	ss	;@308ED
	lea	ax, [bp-9]	;@308EE
	push	ax	;@308F1
	push	ss	;@308F2
	lea	ax, [bp-0Ah]	;@308F3
	push	ax	;@308F6
	push	ss	;@308F7
	lea	ax, [bp-4]	;@308F8
	push	ax	;@308FB
	push	ss	;@308FC
	lea	ax, [bp-8]	;@308FD
	push	ax	;@30900
	push	ss	;@30901
	lea	ax, [bp-0Bh]	;@30902
	push	ax	;@30905
	db	9Ah, 34h, 0, 40h, 2	; lcall 0x240, 0x34	;@30906
	cmp	word ptr [bp-2], 82h	;@3090B
	jne	@@80	;@30910
	cmp	byte ptr [bp-9], 0	;@30912
	jne	@@80	;@30916
	cmp	byte ptr [bp-0Ah], 0	;@30918
	je	@@84	;@3091C
@@80:	mov	ax, 102h	;@3091E
	push	ax	;@30921
	cmp	byte ptr [bp-9], 0	;@30922
	je	@@81	;@30926
	mov	dx, ds	;@30928
	mov	ax, 0FC2h	;@3092A
	jmp	short @@83	;@3092D
@@81:	cmp	byte ptr [bp-0Ah], 0	;@3092F
	je	@@82	;@30933
	mov	dx, ds	;@30935
	mov	ax, 0FC9h	;@30937
	jmp	short @@83	;@3093A
@@82:	mov	bx, word ptr [bp-2]	;@3093C
	shl	bx, 1	;@3093F
	push	word ptr [bx+639Eh]	;@30941
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@30945
@@83:	push	dx	;@3094A
	push	ax	;@3094B
	xor	ax, ax	;@3094C
	xor	dx, dx	;@3094E
	push	ax	;@30950
	push	dx	;@30951
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@30952
@@84:	xor	ax, ax	;@30957
	push	ax	;@30959
	db	9Ah, 2Ah, 0, 0D0h, 2	; lcall 0x2d0, 0x2a	;@3095A
	mov	di, ax	;@3095F
	mov	ax, 1	;@30961
	push	ax	;@30964
	xor	ax, ax	;@30965
	push	ax	;@30967
	push	di	;@30968
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@30969
	mov	si, ax	;@3096E
	mov	es, word ptr ds:[83A2h]	;@30970
	mov	word ptr es:[si], 37h	;@30974
	mov	ax, word ptr [bp-4]	;@30979
	mov	word ptr es:[si+8], ax	;@3097C
	or	di, di	;@30980
	je	@@85	;@30982
	cmp	word ptr es:[di+0Ah], 0	;@30984
	jne	@@85	;@30989
	mov	word ptr es:[si], 35h	;@3098B
	mov	ax, word ptr es:[di+0Ch]	;@30990
	mov	word ptr es:[si+0Ah], ax	;@30994
	mov	word ptr es:[si+0Ch], 0	;@30998
	push	di	;@3099E
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3099F
@@85:	mov	ax, si	;@309A4
	pop	di	;@309A6
	pop	si	;@309A7
	mov	sp, bp	;@309A8
	pop	bp	;@309AA
	retf	;@309AB
	push	bp	;@309AC
	mov	bp, sp	;@309AD
	dec	sp	;@309AF
	dec	sp	;@309B0
	push	si	;@309B1
	push	di	;@309B2
	mov	ax, 6Ch	;@309B3
	push	ax	;@309B6
	xor	ax, ax	;@309B7
	push	ax	;@309B9
	push	ax	;@309BA
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@309BB
	mov	word ptr [bp-2], ax	;@309C0
	mov	ax, 6Ch	;@309C3
	push	ax	;@309C6
	xor	ax, ax	;@309C7
	push	ax	;@309C9
	push	word ptr [bp-2]	;@309CA
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@309CD
	mov	di, ax	;@309D2
	cmp	word ptr ds:[60DEh], 67h	;@309D4
	jne	@@86	;@309D9
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@309DB
	mov	es, word ptr ds:[83A2h]	;@309E0
	and	byte ptr es:[di+6], 0DFh	;@309E4
@@86:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@309E9
	cmp	word ptr ds:[60DEh], 1	;@309EE
	jne	@@87	;@309F3
	mov	ax, 4	;@309F5
	push	ax	;@309F8
	db	9Ah, 20h, 0, 0B0h, 2	; lcall 0x2b0, 0x20	;@309F9
	mov	ah, 0	;@309FE
	or	ax, ax	;@30A00
	jne	@@87	;@30A02
	xor	ax, ax	;@30A04
	push	ax	;@30A06
	db	9Ah, 2Ah, 0, 0D0h, 2	; lcall 0x2d0, 0x2a	;@30A07
	mov	bx, word ptr [bp-2]	;@30A0C
	mov	es, word ptr ds:[83A2h]	;@30A0F
	mov	word ptr es:[bx+0Ah], ax	;@30A13
@@87:	cmp	word ptr ds:[60DEh], 1	;@30A17
	jne	@@88	;@30A1C
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@30A1E
	mov	ax, 5	;@30A23
	push	ax	;@30A26
	db	9Ah, 39h, 0, 0D0h, 2	; lcall 0x2d0, 0x39	;@30A27
	mov	si, ax	;@30A2C
	mov	ax, 2	;@30A2E
	push	ax	;@30A31
	mov	ax, 0E9h	;@30A32
	push	ax	;@30A35
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@30A36
	jmp	short @@89	;@30A3B
@@88:	mov	ax, 4	;@30A3D
	push	ax	;@30A40
	db	9Ah, 39h, 0, 0D0h, 2	; lcall 0x2d0, 0x39	;@30A41
	mov	si, ax	;@30A46
@@89:	mov	es, word ptr ds:[65B6h]	;@30A48
	cmp	word ptr es:[si], 11h	;@30A4C
	jne	@@92	;@30A50
	test	byte ptr es:[si+2], 20h	;@30A52
	je	@@90	;@30A57
	mov	ax, word ptr es:[si+0Dh]	;@30A59
	jmp	short @@91	;@30A5D
@@90:	push	word ptr ds:[60E4h]	;@30A5F
	mov	es, word ptr ds:[65B6h]	;@30A63
	push	word ptr es:[si+0Bh]	;@30A67
	push	word ptr es:[si+9]	;@30A6B
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@30A6F
@@91:	mov	es, word ptr ds:[83A2h]	;@30A74
	mov	word ptr es:[di+0Ah], ax	;@30A78
	mov	es, word ptr ds:[65B6h]	;@30A7C
	mov	si, word ptr es:[si+7]	;@30A80
	jmp	short @@93	;@30A84
@@92:	mov	es, word ptr ds:[83A2h]	;@30A86
	mov	word ptr es:[di+0Ah], 0	;@30A8A
@@93:	mov	es, word ptr ds:[83A2h]	;@30A90
	mov	word ptr es:[di+8], si	;@30A94
	cmp	word ptr ds:[60DEh], 1	;@30A98
	jne	@@94	;@30A9D
	xor	ax, ax	;@30A9F
	push	ax	;@30AA1
	db	9Ah, 2Ah, 0, 0D0h, 2	; lcall 0x2d0, 0x2a	;@30AA2
	jmp	short @@95	;@30AA7
@@94:	xor	ax, ax	;@30AA9
@@95:	mov	bx, word ptr [bp-2]	;@30AAB
	mov	es, word ptr ds:[83A2h]	;@30AAE
	mov	word ptr es:[bx+0Ch], ax	;@30AB2
	mov	ax, di	;@30AB6
	pop	di	;@30AB8
	pop	si	;@30AB9
	mov	sp, bp	;@30ABA
	pop	bp	;@30ABC
	retf	;@30ABD
O075	ends

G30ABE	segment byte public 'CODE'
	db	0F6h, 3, 0CFh, 3, 0C2h, 3, 83h, 3, 39h, 3, 18h, 3, 0Ch, 3, 2, 3	;@30ABE
	db	0EEh, 2, 0DAh, 2, 0D2h, 2, 0C6h, 2, 87h, 2, 62h, 2, 59h, 2, 40h
	db	2, 25h, 2, 17h, 2, 7, 2, 0F9h, 1, 0D7h, 1, 0CAh, 1, 0A3h, 1, 96h
	db	1, 57h, 1, 20h, 1, 14h, 1, 0Ah, 1, 0, 1, 0D9h, 0, 0D2h, 0, 0BAh
	db	0, 7Ah, 0, 6Bh, 0, 5Fh, 0, 4Ch, 0, 34h, 0, 2Fh, 0, 27h, 0, 1Bh
	db	0, 0C4h, 7, 0BBh, 7, 90h, 7, 6Dh, 7, 60h, 7, 50h, 7, 43h, 7, 30h
	db	7, 23h, 7, 10h, 7, 0FFh, 6, 0D7h, 6, 0CEh, 6, 77h, 6, 6Ah, 6, 60h
	db	6, 34h, 6, 0DFh, 5, 0D2h, 5, 0B6h, 5, 0B1h, 5, 82h, 5, 51h, 5
	db	38h, 5, 2Bh, 5, 13h, 5, 0F7h, 4, 0E4h, 4, 0D9h, 4, 0C2h, 4, 0A1h
	db	4, 9Ch, 4, 8Bh, 4, 7Dh, 4, 62h, 4, 46h, 4, 1Dh, 4, 0B5h, 9, 82h
	db	9, 54h, 9, 49h, 9, 3Ah, 9, 31h, 9, 1Ah, 9, 0Ch, 9, 0FCh, 8, 0EEh
	db	8, 0E0h, 8, 0CEh, 8, 0B2h, 8, 7Ch, 8, 6Dh, 8, 65h, 8, 58h, 8, 19h
	db	8, 0, 0, 0, 0
G30ABE	ends

O076	segment para public 'CODE'
	assume	cs:O076
RESOLVE_SYMBOL_NODE:	push	bp	;@30B80
	mov	bp, sp	;@30B81
	sub	sp, 0Ch	;@30B83
	push	si	;@30B86
	push	di	;@30B87
	mov	si, word ptr [bp+8]	;@30B88
	mov	es, word ptr ds:[83A2h]	;@30B8B
	mov	di, word ptr es:[si+0Ah]	;@30B8F
	mov	es, word ptr ds:[662Ch]	;@30B93
	mov	ax, word ptr es:[di+4]	;@30B97
	mov	word ptr [bp-2], ax	;@30B9B
	mov	al, byte ptr es:[di+7]	;@30B9E
	mov	ah, 0	;@30BA2
	sar	ax, 1	;@30BA4
	sar	ax, 1	;@30BA6
	sar	ax, 1	;@30BA8
	dec	ax	;@30BAA
	mov	bx, ax	;@30BAB
	cmp	bx, 0Eh	;@30BAD
	jbe	@@1	;@30BB0
	jmp	@@14	;@30BB2
@@1:	shl	bx, 1	;@30BB5
	jmp	word ptr cs:[bx+1F1h]	;@30BB7
	mov	es, word ptr ds:[65B6h]	;@30BBC
	mov	bx, word ptr [bp-2]	;@30BC0
	mov	bx, word ptr es:[bx]	;@30BC3
	test	byte ptr [bx+9EAh], 40h	;@30BC6
	jne	@@2	;@30BCB
	jmp	@@14	;@30BCD
@@2:	mov	bx, word ptr [bp-2]	;@30BD0
	test	byte ptr es:[bx+2], 4	;@30BD3
	jne	@@3	;@30BD8
	jmp	@@14	;@30BDA
@@3:	push	word ptr [bp-2]	;@30BDD
	xor	ax, ax	;@30BE0
	push	ax	;@30BE2
	mov	al, 1	;@30BE3
	push	ax	;@30BE5
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@30BE6
	mov	es, word ptr ds:[83A2h]	;@30BEB
	mov	word ptr es:[si+8], ax	;@30BEF
	jmp	@@14	;@30BF3
	push	word ptr [bp-2]	;@30BF6
	mov	es, word ptr ds:[662Ch]	;@30BF9
	mov	ax, word ptr es:[di+8]	;@30BFD
	cwd	;@30C01
	push	dx	;@30C02
	push	ax	;@30C03
@@4:	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@30C04
	jmp	@@11	;@30C09
	push	si	;@30C0C
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@30C0D
	mov	es, word ptr ds:[65B6h]	;@30C12
	mov	bx, word ptr [bp-2]	;@30C16
	mov	bx, word ptr es:[bx]	;@30C19
	test	byte ptr [bx+9EAh], 1	;@30C1C
	je	@@5	;@30C21
	push	word ptr [bp-2]	;@30C23
	mov	es, word ptr ds:[662Ch]	;@30C26
	push	word ptr es:[di+0Ah]	;@30C2A
	push	word ptr es:[di+8]	;@30C2E
	jmp	@@4	;@30C32
@@5:	push	ss	;@30C34
	lea	ax, [bp-0Ch]	;@30C35
	push	ax	;@30C38
	push	word ptr ds:[662Ch]	;@30C39
	mov	ax, di	;@30C3D
	add	ax, 8	;@30C3F
	push	ax	;@30C42
	mov	ax, 0Ah	;@30C43
	push	ax	;@30C46
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@30C47
	push	word ptr [bp-2]	;@30C4C
	push	ss	;@30C4F
	lea	ax, [bp-0Ch]	;@30C50
	push	ax	;@30C53
	db	9Ah, 98h, 0, 0D8h, 2	; lcall 0x2d8, 0x98	;@30C54
	mov	si, ax	;@30C59
	jmp	@@14	;@30C5B
	mov	es, word ptr ds:[662Ch]	;@30C5E
	mov	bx, word ptr es:[di+4]	;@30C62
	mov	es, word ptr ds:[65B6h]	;@30C66
	cmp	word ptr es:[bx], 12h	;@30C6A
	je	@@6	;@30C6E
	jmp	@@14	;@30C70
@@6:	mov	es, word ptr ds:[662Ch]	;@30C73
	cmp	word ptr es:[di+13h], 0	;@30C77
	jne	@@7	;@30C7C
	jmp	@@14	;@30C7E
@@7:	cmp	word ptr [bp+6], 0	;@30C81
	jne	@@8	;@30C85
	jmp	@@14	;@30C87
@@8:	mov	es, word ptr ds:[65B6h]	;@30C8A
	mov	bx, word ptr [bp+6]	;@30C8E
	mov	bx, word ptr es:[bx]	;@30C91
	test	byte ptr [bx+9EAh], 14h	;@30C94
	je	@@9	;@30C99
	mov	bx, word ptr [bp+6]	;@30C9B
	mov	bx, word ptr es:[bx+7]	;@30C9E
	cmp	word ptr es:[bx], 12h	;@30CA2
	je	@@10	;@30CA6
@@9:	mov	es, word ptr ds:[65B6h]	;@30CA8
	mov	bx, word ptr [bp+6]	;@30CAC
	cmp	word ptr es:[bx], 12h	;@30CAF
	jne	@@13	;@30CB3
@@10:	mov	es, word ptr ds:[83A2h]	;@30CB5
	push	word ptr es:[si+0Ah]	;@30CB9
	push	word ptr [bp+6]	;@30CBD
	db	9Ah, 2Ah, 0, 8, 3	; lcall 0x308, 0x2a	;@30CC0
	mov	di, ax	;@30CC5
	or	di, di	;@30CC7
	jne	@@12	;@30CC9
	mov	ax, 0DCh	;@30CCB
	push	ax	;@30CCE
	push	word ptr [bp+6]	;@30CCF
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@30CD2
	push	dx	;@30CD7
	push	ax	;@30CD8
	xor	ax, ax	;@30CD9
	xor	dx, dx	;@30CDB
	push	ax	;@30CDD
	push	dx	;@30CDE
	push	si	;@30CDF
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@30CE0
@@11:	mov	si, ax	;@30CE5
	jmp	short @@14	;@30CE7
@@12:	mov	es, word ptr ds:[83A2h]	;@30CE9
	mov	word ptr es:[si+0Ah], di	;@30CED
	mov	es, word ptr ds:[662Ch]	;@30CF1
	mov	ax, word ptr es:[di+4]	;@30CF5
	mov	es, word ptr ds:[83A2h]	;@30CF9
	mov	word ptr es:[si+8], ax	;@30CFD
	jmp	short @@14	;@30D01
@@13:	mov	ax, 0BCh	;@30D03
	push	ax	;@30D06
	push	di	;@30D07
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@30D08
	push	dx	;@30D0D
	push	ax	;@30D0E
	mov	es, word ptr ds:[662Ch]	;@30D0F
	push	word ptr es:[di+13h]	;@30D13
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@30D17
	push	dx	;@30D1C
	push	ax	;@30D1D
	push	si	;@30D1E
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@30D1F
	mov	si, ax	;@30D24
	jmp	short @@14	;@30D26
	mov	es, word ptr ds:[662Ch]	;@30D28
	mov	ax, word ptr es:[di+0Ah]	;@30D2C
	mov	es, word ptr ds:[83A2h]	;@30D30
	mov	word ptr es:[si+0Ah], ax	;@30D34
	mov	ax, 2Fh	;@30D38
	push	ax	;@30D3B
	push	si	;@30D3C
	mov	es, word ptr ds:[662Ch]	;@30D3D
	push	word ptr es:[di+8]	;@30D41
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@30D45
	push	ax	;@30D4A
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@30D4B
	mov	si, ax	;@30D50
	push	si	;@30D52
	xor	ax, ax	;@30D53
	push	ax	;@30D55
	push	ax	;@30D56
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@30D57
	jmp	short @@15	;@30D5C
@@14:	mov	es, word ptr ds:[83A2h]	;@30D5E
	or	byte ptr es:[si+6], 1	;@30D62
	mov	ax, si	;@30D67
@@15:	pop	di	;@30D69
	pop	si	;@30D6A
	mov	sp, bp	;@30D6B
	pop	bp	;@30D6D
	retf	4	;@30D6E
	db	0DEh, 0, 0DEh, 0, 0DEh, 0, 0DEh, 0, 0DEh, 0, 3Ch, 0, 0DEh, 1, 0DEh	;@30D71
	db	1, 8Ch, 0, 0DEh, 1, 0DEh, 1, 0DEh, 1, 0DEh, 1, 0A8h, 1, 76h, 0
	push	bp	;@30D8F
	mov	bp, sp	;@30D90
	dec	sp	;@30D92
	dec	sp	;@30D93
	push	si	;@30D94
	mov	si, word ptr [bp+8]	;@30D95
	mov	es, word ptr ds:[83A2h]	;@30D98
	push	word ptr es:[si+8]	;@30D9C
	push	word ptr es:[si+0Ch]	;@30DA0
	push	word ptr [bp+6]	;@30DA4
	db	9Ah, 34h, 0, 30h, 5	; lcall 0x530, 0x34	;@30DA7
	mov	word ptr [bp-2], ax	;@30DAC
	push	si	;@30DAF
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@30DB0
	mov	ax, word ptr [bp-2]	;@30DB5
	pop	si	;@30DB8
	mov	sp, bp	;@30DB9
	pop	bp	;@30DBB
	retf	4	;@30DBC
	push	bp	;@30DBF
	mov	bp, sp	;@30DC0
	sub	sp, 12h	;@30DC2
	push	si	;@30DC5
	push	di	;@30DC6
	mov	si, word ptr [bp+8]	;@30DC7
	mov	es, word ptr ds:[83A2h]	;@30DCA
	mov	di, word ptr es:[si+8]	;@30DCE
	mov	es, word ptr ds:[65B6h]	;@30DD2
	mov	bx, word ptr es:[di]	;@30DD6
	test	byte ptr [bx+9EAh], 14h	;@30DD9
	je	@@16	;@30DDE
	test	byte ptr es:[di+2], 20h	;@30DE0
	je	@@16	;@30DE5
	mov	ax, 1	;@30DE7
	jmp	short @@17	;@30DEA
@@16:	xor	ax, ax	;@30DEC
@@17:	mov	byte ptr [bp-9], al	;@30DEE
	mov	byte ptr [bp-10h], 0	;@30DF1
	cmp	byte ptr [bp-9], 0	;@30DF5
	je	@@20	;@30DF9
	mov	es, word ptr ds:[83A2h]	;@30DFB
	cmp	word ptr es:[si+0Ah], 0	;@30DFF
	je	@@20	;@30E04
	mov	bx, word ptr es:[si+0Ah]	;@30E06
	cmp	word ptr es:[bx], 1	;@30E0A
	jne	@@20	;@30E0E
	mov	bx, word ptr es:[si+0Ah]	;@30E10
	mov	bx, word ptr es:[bx+0Ah]	;@30E14
	mov	es, word ptr ds:[662Ch]	;@30E18
	mov	al, byte ptr es:[bx+7]	;@30E1C
	mov	ah, 0	;@30E20
	sar	ax, 1	;@30E22
	sar	ax, 1	;@30E24
	sar	ax, 1	;@30E26
	cmp	ax, 9	;@30E28
	jne	@@18	;@30E2B
	mov	ax, 1	;@30E2D
	jmp	short @@19	;@30E30
@@18:	xor	ax, ax	;@30E32
@@19:	mov	byte ptr [bp-10h], al	;@30E34
@@20:	mov	es, word ptr ds:[83A2h]	;@30E37
	push	word ptr es:[si+0Ah]	;@30E3B
	push	di	;@30E3F
	xor	ax, ax	;@30E40
	push	ax	;@30E42
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@30E43
	mov	es, word ptr ds:[83A2h]	;@30E48
	mov	word ptr es:[si+0Ah], ax	;@30E4C
	mov	al, byte ptr [bp-9]	;@30E50
	mov	ah, 0	;@30E53
	or	ax, ax	;@30E55
	je	@@21	;@30E57
	mov	bx, word ptr es:[si+0Ah]	;@30E59
	mov	bx, word ptr es:[bx+8]	;@30E5D
	mov	es, word ptr ds:[65B6h]	;@30E61
	mov	bx, word ptr es:[bx]	;@30E65
	test	byte ptr [bx+9EAh], 14h	;@30E68
	je	@@21	;@30E6D
	mov	es, word ptr ds:[83A2h]	;@30E6F
	mov	bx, word ptr es:[si+0Ah]	;@30E73
	mov	bx, word ptr es:[bx+8]	;@30E77
	mov	es, word ptr ds:[65B6h]	;@30E7B
	test	byte ptr es:[bx+2], 20h	;@30E7F
	jne	@@22	;@30E84
@@21:	mov	es, word ptr ds:[83A2h]	;@30E86
	push	word ptr es:[si+0Ah]	;@30E8A
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@30E8E
	mov	es, word ptr ds:[83A2h]	;@30E93
	mov	word ptr es:[si+0Ah], ax	;@30E97
@@22:	mov	es, word ptr ds:[83A2h]	;@30E9B
	mov	bx, word ptr es:[si+0Ah]	;@30E9F
	mov	ax, word ptr es:[bx+8]	;@30EA3
	mov	word ptr [bp-2], ax	;@30EA7
	or	byte ptr es:[si+6], 1	;@30EAA
	push	word ptr [bp-2]	;@30EAF
	push	di	;@30EB2
	mov	ax, 2	;@30EB3
	push	ax	;@30EB6
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@30EB7
	or	al, al	;@30EBC
	je	@@23	;@30EBE
	mov	es, word ptr ds:[83A2h]	;@30EC0
	mov	bx, word ptr es:[si+0Ah]	;@30EC4
	mov	word ptr es:[bx+8], di	;@30EC8
	mov	ax, word ptr es:[si+0Ah]	;@30ECC
	jmp	@@67	;@30ED0
@@23:	mov	word ptr [bp-8], 0	;@30ED3
	push	di	;@30ED8
	push	word ptr [bp-2]	;@30ED9
	mov	al, 1	;@30EDC
	push	ax	;@30EDE
	mov	es, word ptr ds:[83A2h]	;@30EDF
	push	word ptr es:[si+16h]	;@30EE3
	push	word ptr es:[si+18h]	;@30EE7
	db	9Ah, 25h, 0, 8, 3	; lcall 0x308, 0x25	;@30EEB
	mov	word ptr [bp-8], ax	;@30EF0
	cmp	word ptr [bp-8], 0	;@30EF3
	jne	@@24	;@30EF7
	mov	es, word ptr ds:[65B6h]	;@30EF9
	mov	bx, word ptr es:[di]	;@30EFD
	test	byte ptr [bx+9EAh], 40h	;@30F00
	je	@@24	;@30F05
	test	byte ptr es:[di+2], 4	;@30F07
	je	@@24	;@30F0C
	push	word ptr ds:[63A8h]	;@30F0E
	push	di	;@30F12
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@30F13
	mov	word ptr [bp-12h], ax	;@30F18
	cmp	word ptr [bp-12h], 0	;@30F1B
	je	@@24	;@30F1F
	mov	bx, word ptr [bp-12h]	;@30F21
	mov	es, word ptr ds:[7AC0h]	;@30F24
	mov	ax, word ptr es:[bx+6]	;@30F28
	mov	word ptr [bp-8], ax	;@30F2C
@@24:	cmp	word ptr [bp-8], 0	;@30F2F
	je	@@25	;@30F33
	jmp	@@65	;@30F35
@@25:	cmp	byte ptr [bp-9], 0	;@30F38
	jne	@@26	;@30F3C
	jmp	@@31	;@30F3E
@@26:	mov	es, word ptr ds:[65B6h]	;@30F41
	mov	bx, word ptr [bp-2]	;@30F45
	mov	bx, word ptr es:[bx]	;@30F48
	test	byte ptr [bx+9EAh], 14h	;@30F4B
	je	@@27	;@30F50
	mov	bx, word ptr [bp-2]	;@30F52
	test	byte ptr es:[bx+2], 20h	;@30F55
	jne	@@31	;@30F5A
@@27:	mov	es, word ptr ds:[83A2h]	;@30F5C
	mov	ax, word ptr es:[si+0Ah]	;@30F60
	mov	word ptr [bp-12h], ax	;@30F64
	cmp	byte ptr [bp-10h], 0	;@30F67
	je	@@28	;@30F6B
	push	word ptr [bp-12h]	;@30F6D
	db	9Ah, 25h, 0, 78h, 2	; lcall 0x278, 0x25	;@30F70
	mov	word ptr [bp-12h], ax	;@30F75
@@28:	push	word ptr [bp-12h]	;@30F78
	db	9Ah, 0CAh, 0, 0D8h, 2	; lcall 0x2d8, 0xca	;@30F7B
	mov	ah, 0	;@30F80
	or	ax, ax	;@30F82
	jne	@@29	;@30F84
	push	word ptr [bp-12h]	;@30F86
	db	9Ah, 20h, 0, 30h, 5	; lcall 0x530, 0x20	;@30F89
	mov	word ptr [bp-12h], ax	;@30F8E
@@29:	push	word ptr [bp-12h]	;@30F91
	db	9Ah, 0CAh, 0, 0D8h, 2	; lcall 0x2d8, 0xca	;@30F94
	or	al, al	;@30F99
	je	@@30	;@30F9B
	mov	ax, 1Dh	;@30F9D
	push	ax	;@30FA0
	push	word ptr [bp-12h]	;@30FA1
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@30FA4
	push	ax	;@30FA9
	xor	ax, ax	;@30FAA
	push	ax	;@30FAC
	push	ax	;@30FAD
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@30FAE
	push	ax	;@30FB3
	db	9Ah, 39h, 0, 30h, 5	; lcall 0x530, 0x39	;@30FB4
	mov	es, word ptr ds:[83A2h]	;@30FB9
	mov	word ptr es:[si+0Ah], ax	;@30FBD
	mov	bx, word ptr es:[si+0Ah]	;@30FC1
	mov	ax, word ptr es:[bx+8]	;@30FC5
	mov	word ptr [bp-2], ax	;@30FC9
	jmp	short @@31	;@30FCC
@@30:	mov	es, word ptr ds:[83A2h]	;@30FCE
	mov	ax, word ptr [bp-12h]	;@30FD2
	mov	word ptr es:[si+0Ah], ax	;@30FD5
@@31:	mov	es, word ptr ds:[65B6h]	;@30FD9
	mov	bx, word ptr [bp-2]	;@30FDD
	mov	bx, word ptr es:[bx]	;@30FE0
	mov	al, byte ptr [bx+9EAh]	;@30FE3
	mov	ah, 0	;@30FE7
	test	ax, 14h	;@30FE9
	je	@@32	;@30FEC
	jmp	@@36	;@30FEE
@@32:	cmp	word ptr es:[di], 0Dh	;@30FF1
	jne	@@33	;@30FF5
	cmp	byte ptr es:[di+0Dh], 0Bh	;@30FF7
	jne	@@33	;@30FFC
	mov	bx, word ptr es:[di]	;@30FFE
	test	byte ptr [bx+9EAh], 14h	;@31001
	je	@@33	;@31006
	mov	bx, word ptr es:[di+7]	;@31008
	cmp	word ptr es:[bx], 12h	;@3100C
	je	@@34	;@31010
@@33:	xor	ax, ax	;@31012
	jmp	@@69	;@31014
@@34:	mov	es, word ptr ds:[83A2h]	;@31017
	push	word ptr es:[si+0Ah]	;@3101B
	push	ss	;@3101F
	lea	ax, [bp-0Fh]	;@31020
	push	ax	;@31023
	db	9Ah, 75h, 0, 0D8h, 2	; lcall 0x2d8, 0x75	;@31024
	mov	es, word ptr ds:[83A2h]	;@31029
	mov	word ptr es:[si+0Ah], ax	;@3102D
	mov	al, byte ptr [bp-0Fh]	;@31031
	mov	ah, 0	;@31034
	or	ax, ax	;@31036
	jne	@@35	;@31038
	jmp	@@61	;@3103A
@@35:	mov	es, word ptr ds:[83A2h]	;@3103D
	mov	ax, word ptr es:[si+0Ah]	;@31041
	mov	word ptr [bp-0Ch], ax	;@31045
	mov	bx, word ptr [bp-0Ch]	;@31048
	mov	word ptr es:[bx], 48h	;@3104B
	mov	ax, word ptr es:[si+8]	;@31050
	mov	word ptr es:[bx+8], ax	;@31054
	mov	word ptr es:[bx+0Eh], 0	;@31058
	mov	word ptr es:[bx+0Ah], 0	;@3105E
	mov	word ptr es:[bx+0Ch], 0	;@31064
	or	byte ptr es:[bx+6], 1	;@3106A
	push	si	;@3106F
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@31070
	mov	ax, word ptr [bp-0Ch]	;@31075
	jmp	@@69	;@31078
@@36:	mov	bx, word ptr [bp-2]	;@3107B
	mov	es, word ptr ds:[65B6h]	;@3107E
	mov	ax, word ptr es:[bx+7]	;@31082
	mov	word ptr [bp-6], ax	;@31086
	cmp	word ptr es:[bx], 0Dh	;@31089
	je	@@37	;@3108D
	jmp	@@53	;@3108F
@@37:	cmp	byte ptr es:[bx+0Dh], 0Bh	;@31092
	je	@@38	;@31097
	jmp	@@53	;@31099
@@38:	mov	bx, word ptr es:[di]	;@3109C
	test	byte ptr [bx+9EAh], 1	;@3109F
	je	@@40	;@310A4
	mov	bx, word ptr [bp-6]	;@310A6
	cmp	word ptr es:[bx], 12h	;@310A9
	jne	@@39	;@310AD
	jmp	@@52	;@310AF
@@39:	jmp	@@48	;@310B2
@@40:	mov	es, word ptr ds:[65B6h]	;@310B5
	cmp	word ptr es:[di], 0Dh	;@310B9
	je	@@41	;@310BD
	jmp	@@52	;@310BF
@@41:	cmp	byte ptr es:[di+0Dh], 0Bh	;@310C2
	je	@@42	;@310C7
	jmp	@@52	;@310C9
@@42:	mov	bx, word ptr es:[di]	;@310CC
	test	byte ptr [bx+9EAh], 14h	;@310CF
	je	@@43	;@310D4
	mov	bx, word ptr es:[di+7]	;@310D6
	cmp	word ptr es:[bx], 12h	;@310DA
	jne	@@43	;@310DE
	mov	ax, 1	;@310E0
	jmp	short @@44	;@310E3
@@43:	xor	ax, ax	;@310E5
@@44:	push	ax	;@310E7
	mov	es, word ptr ds:[65B6h]	;@310E8
	mov	bx, word ptr [bp-2]	;@310EC
	mov	bx, word ptr es:[bx]	;@310EF
	test	byte ptr [bx+9EAh], 14h	;@310F2
	je	@@45	;@310F7
	mov	bx, word ptr [bp-2]	;@310F9
	mov	bx, word ptr es:[bx+7]	;@310FC
	cmp	word ptr es:[bx], 12h	;@31100
	jne	@@45	;@31104
	mov	ax, 1	;@31106
	jmp	short @@46	;@31109
@@45:	xor	ax, ax	;@3110B
@@46:	pop	dx	;@3110D
	cmp	dx, ax	;@3110E
	je	@@47	;@31110
	jmp	@@52	;@31112
@@47:	mov	es, word ptr ds:[65B6h]	;@31115
	mov	ax, word ptr es:[di+7]	;@31119
	mov	word ptr [bp-4], ax	;@3111D
	mov	bx, word ptr [bp-6]	;@31120
	push	word ptr es:[bx+3]	;@31123
	mov	bx, word ptr [bp-4]	;@31127
	push	word ptr es:[bx+3]	;@3112A
	mov	ax, 1	;@3112E
	push	ax	;@31131
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@31132
	or	al, al	;@31137
	je	@@49	;@31139
@@48:	mov	ax, si	;@3113B
	jmp	@@69	;@3113D
@@49:	mov	bx, word ptr [bp-6]	;@31140
	mov	es, word ptr ds:[65B6h]	;@31143
	push	word ptr es:[bx+3]	;@31147
	mov	bx, word ptr [bp-4]	;@3114B
	push	word ptr es:[bx+3]	;@3114E
	mov	al, 0	;@31152
	push	ax	;@31154
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@31155
	or	al, al	;@3115A
	jne	@@50	;@3115C
	mov	bx, word ptr [bp-4]	;@3115E
	mov	es, word ptr ds:[65B6h]	;@31161
	push	word ptr es:[bx+3]	;@31165
	mov	bx, word ptr [bp-6]	;@31169
	push	word ptr es:[bx+3]	;@3116C
	mov	al, 0	;@31170
	push	ax	;@31172
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@31173
	or	al, al	;@31178
	je	@@52	;@3117A
@@50:	mov	es, word ptr ds:[65B6h]	;@3117C
	mov	bx, word ptr [bp-4]	;@31180
	cmp	word ptr es:[bx], 12h	;@31183
	jne	@@51	;@31187
	push	si	;@31189
	mov	bx, word ptr [bp-6]	;@3118A
	push	word ptr es:[bx+3]	;@3118D
	mov	bx, word ptr [bp-4]	;@31191
	push	word ptr es:[bx+3]	;@31194
	push	word ptr [bp+6]	;@31198
	db	9Ah, 3Eh, 0, 30h, 5	; lcall 0x530, 0x3e	;@3119B
	jmp	@@69	;@311A0
@@51:	push	si	;@311A3
	mov	bx, word ptr [bp-6]	;@311A4
	mov	es, word ptr ds:[65B6h]	;@311A7
	push	word ptr es:[bx+3]	;@311AB
	mov	bx, word ptr [bp-4]	;@311AF
	push	word ptr es:[bx+3]	;@311B2
	db	9Ah, 43h, 0, 30h, 5	; lcall 0x530, 0x43	;@311B6
	jmp	@@69	;@311BB
@@52:	jmp	@@61	;@311BE
@@53:	mov	es, word ptr ds:[65B6h]	;@311C1
	mov	bx, word ptr es:[di]	;@311C5
	mov	al, byte ptr [bx+9EAh]	;@311C8
	mov	ah, 0	;@311CC
	test	ax, 14h	;@311CE
	jne	@@54	;@311D1
	jmp	@@33	;@311D3
@@54:	mov	es, word ptr ds:[65B6h]	;@311D6
	mov	ax, word ptr es:[di+7]	;@311DA
	mov	word ptr [bp-4], ax	;@311DE
	push	word ptr [bp-4]	;@311E1
	push	word ptr [bp-6]	;@311E4
	mov	ax, 1	;@311E7
	push	ax	;@311EA
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@311EB
	or	al, al	;@311F0
	je	@@55	;@311F2
	jmp	@@33	;@311F4
@@55:	push	word ptr [bp-4]	;@311F7
	push	word ptr [bp-6]	;@311FA
	mov	al, 0	;@311FD
	push	ax	;@311FF
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@31200
	or	al, al	;@31205
	je	@@58	;@31207
	push	word ptr [bp-4]	;@31209
	push	word ptr [bp-6]	;@3120C
	db	9Ah, 66h, 0, 38h, 2	; lcall 0x238, 0x66	;@3120F
	mov	ah, 0	;@31214
	or	ax, ax	;@31216
	jne	@@56	;@31218
	jmp	@@61	;@3121A
@@56:	mov	es, word ptr ds:[83A2h]	;@3121D
	mov	ax, word ptr es:[si+0Ah]	;@31221
	mov	word ptr [bp-0Ch], ax	;@31225
	push	word ptr [bp-0Ch]	;@31228
	push	word ptr [bp-6]	;@3122B
	xor	ax, ax	;@3122E
	push	ax	;@31230
	push	word ptr [bp-4]	;@31231
	mov	al, byte ptr [bp-9]	;@31234
	push	ax	;@31237
	mov	al, 1	;@31238
	push	ax	;@3123A
	db	9Ah, 25h, 0, 30h, 5	; lcall 0x530, 0x25	;@3123B
	mov	word ptr [bp-0Eh], ax	;@31240
	push	word ptr [bp-0Eh]	;@31243
	xor	ax, ax	;@31246
	push	ax	;@31248
	push	ax	;@31249
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@3124A
	mov	word ptr [bp-0Eh], ax	;@3124F
	mov	es, word ptr ds:[65B6h]	;@31252
	mov	ax, word ptr es:[di]	;@31256
	mov	bx, word ptr [bp-2]	;@31259
	cmp	ax, word ptr es:[bx]	;@3125C
	je	@@57	;@3125F
	jmp	short @@59	;@31261
@@57:	jmp	@@68	;@31263
@@58:	push	word ptr [bp-6]	;@31266
	push	word ptr [bp-4]	;@31269
	mov	al, 0	;@3126C
	push	ax	;@3126E
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@3126F
	or	al, al	;@31274
	je	@@62	;@31276
	push	word ptr [bp-6]	;@31278
	push	word ptr [bp-4]	;@3127B
	db	9Ah, 0A7h, 0, 38h, 2	; lcall 0x238, 0xa7	;@3127E
	or	al, al	;@31283
	je	@@61	;@31285
	mov	es, word ptr ds:[83A2h]	;@31287
	push	word ptr es:[si+0Ah]	;@3128B
	push	word ptr [bp-6]	;@3128F
	push	word ptr [bp-4]	;@31292
	mov	al, byte ptr [bp-9]	;@31295
	push	ax	;@31298
	db	9Ah, 2Fh, 0, 30h, 5	; lcall 0x530, 0x2f	;@31299
	mov	word ptr [bp-0Eh], ax	;@3129E
	push	word ptr [bp-0Eh]	;@312A1
	xor	ax, ax	;@312A4
	push	ax	;@312A6
	push	ax	;@312A7
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@312A8
	mov	word ptr [bp-0Eh], ax	;@312AD
	mov	es, word ptr ds:[65B6h]	;@312B0
	mov	ax, word ptr es:[di]	;@312B4
	mov	bx, word ptr [bp-2]	;@312B7
	cmp	ax, word ptr es:[bx]	;@312BA
	je	@@60	;@312BD
@@59:	mov	es, word ptr ds:[83A2h]	;@312BF
	mov	ax, word ptr [bp-0Eh]	;@312C3
	mov	word ptr es:[si+0Ah], ax	;@312C6
	push	si	;@312CA
	db	9Ah, 25h, 0, 0F8h, 1	; lcall 0x1f8, 0x25	;@312CB
	jmp	@@69	;@312D0
@@60:	jmp	@@68	;@312D3
@@61:	mov	ax, 73h	;@312D6
	push	ax	;@312D9
	push	word ptr [bp-2]	;@312DA
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@312DD
	push	dx	;@312E2
	push	ax	;@312E3
	push	di	;@312E4
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@312E5
	push	dx	;@312EA
	push	ax	;@312EB
	push	si	;@312EC
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@312ED
	jmp	@@69	;@312F2
@@62:	cmp	byte ptr [bp-9], 0	;@312F5
	je	@@63	;@312F9
	mov	ax, si	;@312FB
	jmp	short @@64	;@312FD
@@63:	xor	ax, ax	;@312FF
@@64:	jmp	short @@69	;@31301
@@65:	mov	bx, word ptr [bp-8]	;@31303
	mov	es, word ptr ds:[662Ch]	;@31306
	cmp	word ptr es:[bx+0Fh], 3	;@3130A
	jne	@@66	;@3130F
	mov	es, word ptr ds:[83A2h]	;@31311
	push	word ptr es:[si+8]	;@31315
	push	word ptr es:[si+0Ah]	;@31319
	xor	ax, ax	;@3131D
	push	ax	;@3131F
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@31320
	push	ax	;@31325
	push	word ptr [bp+6]	;@31326
	db	9Ah, 34h, 0, 30h, 5	; lcall 0x530, 0x34	;@31329
	jmp	short @@67	;@3132E
@@66:	mov	ax, 2Fh	;@31330
	push	ax	;@31333
	mov	es, word ptr ds:[83A2h]	;@31334
	push	word ptr es:[si+0Ah]	;@31338
	push	word ptr [bp-8]	;@3133C
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@3133F
	push	ax	;@31344
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@31345
	mov	word ptr [bp-0Ch], ax	;@3134A
	push	word ptr [bp-0Ch]	;@3134D
	xor	ax, ax	;@31350
	push	ax	;@31352
	push	ax	;@31353
	push	ax	;@31354
	push	ax	;@31355
	push	ax	;@31356
	db	9Ah, 8Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x8e	;@31357
	mov	word ptr [bp-0Ch], ax	;@3135C
	push	word ptr [bp-0Ch]	;@3135F
	push	di	;@31362
	xor	ax, ax	;@31363
	push	ax	;@31365
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@31366
@@67:	mov	word ptr [bp-0Eh], ax	;@3136B
@@68:	push	si	;@3136E
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3136F
	mov	ax, word ptr [bp-0Eh]	;@31374
@@69:	pop	di	;@31377
	pop	si	;@31378
	mov	sp, bp	;@31379
	pop	bp	;@3137B
	retf	4	;@3137C
	push	bp	;@3137F
	mov	bp, sp	;@31380
	push	si	;@31382
	mov	si, word ptr [bp+6]	;@31383
	push	si	;@31386
	push	word ptr ds:[60E4h]	;@31387
	xor	ax, ax	;@3138B
	push	ax	;@3138D
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@3138E
	push	ax	;@31393
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@31394
	mov	si, ax	;@31399
	cmp	byte ptr ds:[64BCh], 0	;@3139B
	je	@@70	;@313A0
	mov	es, word ptr ds:[83A2h]	;@313A2
	mov	bx, word ptr es:[si+8]	;@313A6
	mov	es, word ptr ds:[65B6h]	;@313AA
	mov	bx, word ptr es:[bx]	;@313AE
	test	byte ptr [bx+9EAh], 40h	;@313B1
	je	@@70	;@313B6
	push	si	;@313B8
	mov	ax, 1	;@313B9
	push	ax	;@313BC
	xor	ax, ax	;@313BD
	push	ax	;@313BF
	db	9Ah, 20h, 0, 8, 3	; lcall 0x308, 0x20	;@313C0
	mov	si, ax	;@313C5
@@70:	mov	ax, si	;@313C7
	pop	si	;@313C9
	pop	bp	;@313CA
	retf	2	;@313CB
	push	bp	;@313CE
	mov	bp, sp	;@313CF
	dec	sp	;@313D1
	dec	sp	;@313D2
	push	si	;@313D3
	push	di	;@313D4
	push	word ptr [bp+6]	;@313D5
	xor	ax, ax	;@313D8
	push	ax	;@313DA
	push	ax	;@313DB
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@313DC
	push	ax	;@313E1
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@313E2
	mov	word ptr [bp+6], ax	;@313E7
	cmp	byte ptr ds:[64BCh], 0	;@313EA
	jne	@@71	;@313EF
	jmp	@@76	;@313F1
@@71:	mov	bx, word ptr [bp+6]	;@313F4
	mov	es, word ptr ds:[83A2h]	;@313F7
	mov	bx, word ptr es:[bx+8]	;@313FB
	mov	es, word ptr ds:[65B6h]	;@313FF
	mov	bx, word ptr es:[bx]	;@31403
	test	byte ptr [bx+9EAh], 40h	;@31406
	je	@@72	;@3140B
	push	word ptr [bp+6]	;@3140D
	mov	ax, 7	;@31410
	push	ax	;@31413
	xor	ax, ax	;@31414
	push	ax	;@31416
	db	9Ah, 20h, 0, 8, 3	; lcall 0x308, 0x20	;@31417
	jmp	@@75	;@3141C
@@72:	mov	bx, word ptr [bp+6]	;@3141F
	mov	es, word ptr ds:[83A2h]	;@31422
	mov	bx, word ptr es:[bx+8]	;@31426
	mov	es, word ptr ds:[65B6h]	;@3142A
	cmp	word ptr es:[bx], 0Dh	;@3142E
	je	@@73	;@31432
	jmp	@@76	;@31434
@@73:	mov	bx, word ptr [bp+6]	;@31437
	mov	es, word ptr ds:[83A2h]	;@3143A
	mov	bx, word ptr es:[bx+8]	;@3143E
	mov	es, word ptr ds:[65B6h]	;@31442
	cmp	byte ptr es:[bx+0Dh], 0Bh	;@31446
	je	@@74	;@3144B
	jmp	@@76	;@3144D
@@74:	push	ss	;@31450
	lea	ax, [bp+6]	;@31451
	push	ax	;@31454
	push	ss	;@31455
	lea	ax, [bp-2]	;@31456
	push	ax	;@31459
	db	9Ah, 61h, 0, 0D8h, 2	; lcall 0x2d8, 0x61	;@3145A
	mov	bx, word ptr [bp+6]	;@3145F
	mov	es, word ptr ds:[83A2h]	;@31462
	mov	ax, word ptr ds:[6378h]	;@31466
	mov	word ptr es:[bx+8], ax	;@31469
	mov	ax, 2Fh	;@3146D
	push	ax	;@31470
	push	word ptr [bp+6]	;@31471
	push	word ptr ds:[64A4h]	;@31474
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@31478
	push	ax	;@3147D
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@3147E
	mov	si, ax	;@31483
	mov	ax, 2Fh	;@31485
	push	ax	;@31488
	push	word ptr [bp+6]	;@31489
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@3148C
	push	ax	;@31491
	push	word ptr ds:[6390h]	;@31492
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@31496
	push	ax	;@3149B
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@3149C
	mov	di, ax	;@314A1
	mov	ax, 1Ch	;@314A3
	push	ax	;@314A6
	push	si	;@314A7
	push	di	;@314A8
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@314A9
	mov	si, ax	;@314AE
	mov	ax, 2Fh	;@314B0
	push	ax	;@314B3
	push	word ptr [bp+6]	;@314B4
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@314B7
	push	ax	;@314BC
	push	word ptr ds:[638Eh]	;@314BD
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@314C1
	push	ax	;@314C6
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@314C7
	mov	di, ax	;@314CC
	mov	ax, 1Ch	;@314CE
	push	ax	;@314D1
	push	si	;@314D2
	push	di	;@314D3
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@314D4
	mov	si, ax	;@314D9
	mov	ax, 2Fh	;@314DB
	push	ax	;@314DE
	push	word ptr [bp+6]	;@314DF
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@314E2
	push	ax	;@314E7
	push	word ptr ds:[66B6h]	;@314E8
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@314EC
	push	ax	;@314F1
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@314F2
	mov	di, ax	;@314F7
	mov	ax, 1Ch	;@314F9
	push	ax	;@314FC
	push	si	;@314FD
	push	di	;@314FE
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@314FF
	mov	si, ax	;@31504
	push	word ptr [bp-2]	;@31506
	push	si	;@31509
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@3150A
	push	ax	;@3150F
	xor	ax, ax	;@31510
	push	ax	;@31512
	push	ax	;@31513
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@31514
@@75:	mov	word ptr [bp+6], ax	;@31519
@@76:	mov	ax, word ptr [bp+6]	;@3151C
	pop	di	;@3151F
	pop	si	;@31520
	mov	sp, bp	;@31521
	pop	bp	;@31523
	retf	2	;@31524
O076	ends
	end
